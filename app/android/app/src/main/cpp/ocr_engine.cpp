// PP-OCR (RapidOCR) 原生引擎 —— 基于 onnxruntime C API
// v1.0.23：Android 15 (HyperOS 2) 上 onnxruntime Java JNI 层（OrtSession.run 输出转换）必崩，
// 故绕开 Java API，直接 C API + CMake 链接 libonnxruntime.so，全流程 C++ 推理。
// 管线：det（DB 文本检测）→ 连通域 → rec（CTC 解码），参数照 RapidOCR 标准。

#include <jni.h>
#include <android/log.h>
#include <string>
#include <vector>
#include <cstring>
#include <cmath>
#include <algorithm>
#include <functional>
#include <memory>
#include "onnxruntime_c_api.h"

#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, "MoneyKeep", __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, "MoneyKeep", __VA_ARGS__)

static const float DET_MEAN[3] = {0.485f, 0.456f, 0.406f};
static const float DET_STD[3] = {0.229f, 0.224f, 0.225f};
static const int DET_LIMIT = 736;   // 检测长边（960→736：手机上 CPU 推理提速明显，支付页文字够用）
static const int REC_H = 48;        // PP-OCRv5 rec 输入高固定 48（[Dynamic,3,48,Dynamic]），32 会报 invalid dimensions
static const int REC_MAX_W = 480;
static const float PROB_THRESH = 0.3f;
static const int BOX_PAD = 6;
static const float MIN_BOX_AREA = 120.0f;

struct OcrCtx {
    const OrtApi* ort = nullptr;
    OrtEnv* env = nullptr;
    OrtSession* det = nullptr;
    OrtSession* rec = nullptr;
    OrtAllocator* alloc = nullptr;
    OrtMemoryInfo* mem = nullptr;
    char* detInName = nullptr;
    char* detOutName = nullptr;
    char* recInName = nullptr;
    char* recOutName = nullptr;
    std::vector<std::string> keys;
};

static void checkOrt(const OrtApi* ort, OrtStatus* st, const char* where) {
    if (st) {
        const char* msg = ort->GetErrorMessage(st);
        LOGE("[ppocr] %s: %s", where, msg ? msg : "?");
        ort->ReleaseStatus(st);
    }
}

// ---------------- 图像预处理 ----------------

// ARGB pixels → RGB float，缩放（双线性）到 (tw, th)，归一化
static void preprocess(const uint32_t* px, int sw, int sh,
                       int tw, int th,
                       const float* mean, const float* std,
                       std::vector<float>& out) {
    out.assign((size_t)3 * th * tw, 0.f);
    for (int y = 0; y < th; y++) {
        float sy = ((float)y + 0.5f) * sh / th - 0.5f;
        int y0 = (int)floorf(sy);
        if (y0 < 0) y0 = 0;
        int y1 = y0 + 1;
        if (y1 > sh - 1) y1 = sh - 1;
        float fy = sy - y0;
        if (fy < 0) fy = 0;
        for (int x = 0; x < tw; x++) {
            float sx = ((float)x + 0.5f) * sw / tw - 0.5f;
            int x0 = (int)floorf(sx);
            if (x0 < 0) x0 = 0;
            int x1 = x0 + 1;
            if (x1 > sw - 1) x1 = sw - 1;
            float fx = sx - x0;
            if (fx < 0) fx = 0;
            uint32_t p00 = px[(size_t)y0 * sw + x0];
            uint32_t p01 = px[(size_t)y0 * sw + x1];
            uint32_t p10 = px[(size_t)y1 * sw + x0];
            uint32_t p11 = px[(size_t)y1 * sw + x1];
            for (int c = 0; c < 3; c++) {
                int shift = 16 - 8 * c;
                float v00 = (float)((p00 >> shift) & 0xFF);
                float v01 = (float)((p01 >> shift) & 0xFF);
                float v10 = (float)((p10 >> shift) & 0xFF);
                float v11 = (float)((p11 >> shift) & 0xFF);
                float v = v00 * (1 - fx) * (1 - fy) + v01 * fx * (1 - fy) +
                          v10 * (1 - fx) * fy + v11 * fx * fy;
                v = v / 255.f;
                out[(size_t)c * th * tw + (size_t)y * tw + x] = (v - mean[c]) / std[c];
            }
        }
    }
}

// ---------------- 连通域（并查集）→ bbox ----------------

struct Box { int l, t, r, b; };

static void connectedComponents(const uint8_t* bw, int w, int h, std::vector<Box>& out) {
    std::vector<int> parent((size_t)w * h);
    for (size_t i = 0; i < parent.size(); i++) parent[i] = (int)i;

    std::function<int(int)> find = [&](int x) -> int {
        int r = x;
        while (parent[r] != r) r = parent[r];
        int c = x;
        while (parent[c] != c) { int n = parent[c]; parent[c] = r; c = n; }
        return r;
    };
    auto unionFn = [&](int a, int b) {
        int ra = find(a), rb = find(b);
        if (ra != rb) parent[ra] = rb;
    };

    for (int y = 0; y < h; y++) {
        for (int x = 0; x < w; x++) {
            if (!bw[(size_t)y * w + x]) continue;
            int idx = y * w + x;
            if (x > 0 && bw[idx - 1]) unionFn(idx, idx - 1);
            if (y > 0 && bw[idx - w]) unionFn(idx, idx - w);
        }
    }
    std::vector<int> minX(parent.size(), INT32_MAX), minY(parent.size(), INT32_MAX);
    std::vector<int> maxX(parent.size(), -1), maxY(parent.size(), -1);
    std::vector<int> rootOf((size_t)w * h, -1);
    for (int y = 0; y < h; y++) {
        for (int x = 0; x < w; x++) {
            if (!bw[(size_t)y * w + x]) continue;
            int root = find(y * w + x);
            rootOf[(size_t)y * w + x] = root;
            if (x < minX[root]) minX[root] = x;
            if (y < minY[root]) minY[root] = y;
            if (x > maxX[root]) maxX[root] = x;
            if (y > maxY[root]) maxY[root] = y;
        }
    }
    for (int i = 0; i < (int)parent.size(); i++) {
        if (minX[i] <= maxX[i] && minY[i] <= maxY[i]) {
            out.push_back({minX[i], minY[i], maxX[i] + 1, maxY[i] + 1});
        }
    }
}

// ---------------- 推理 ----------------

static bool runModel(const OcrCtx& ctx, OrtSession* sess,
                     const float* data, const int64_t* shape, int ndim,
                     char* inName, char* outName,
                     std::vector<float>& result, std::vector<int64_t>& outShape) {
    OrtValue* input = nullptr;
    size_t dataLen = 1;
    for (int i = 0; i < ndim; i++) dataLen *= (size_t)shape[i];
    OrtStatus* st = ctx.ort->CreateTensorWithDataAsOrtValue(
        ctx.mem, (void*)data, dataLen * sizeof(float), shape, ndim,
        ONNX_TENSOR_ELEMENT_DATA_TYPE_FLOAT, &input);
    checkOrt(ctx.ort, st, "CreateTensor");
    if (st) return false;

    OrtValue* output = nullptr;
    st = ctx.ort->Run(sess, nullptr, &inName, &input, 1, &outName, 1, &output);
    if (st) {
        // 诊断：打印输入名 + shape + 完整错误（定位 rec invalid dimensions）
        const char* msg = ctx.ort->GetErrorMessage(st);
        LOGE("[ppocr] Run err in=%s shape=[%lld,%lld,%lld,%lld] msg=%s",
             inName ? inName : "?", (long long)shape[0], (long long)shape[1],
             (long long)shape[2], (long long)shape[3], msg ? msg : "?");
        ctx.ort->ReleaseStatus(st);
    }
    checkOrt(ctx.ort, st, "Run");
    ctx.ort->ReleaseValue(input);
    if (st || !output) return false;

    OrtTensorTypeAndShapeInfo* info = nullptr;
    st = ctx.ort->GetTensorTypeAndShape(output, &info);
    checkOrt(ctx.ort, st, "GetTypeAndShape");
    if (st || !info) { ctx.ort->ReleaseValue(output); return false; }

    size_t nDims = 0;
    ctx.ort->GetDimensionsCount(info, &nDims);
    outShape.resize(nDims);
    ctx.ort->GetDimensions(info, outShape.data(), nDims);

    size_t count = 0;
    ctx.ort->GetTensorShapeElementCount(info, &count);
    float* outData = nullptr;
    ctx.ort->GetTensorMutableData(output, (void**)&outData);
    result.assign(outData, outData + count);

    ctx.ort->ReleaseTensorTypeAndShapeInfo(info);
    ctx.ort->ReleaseValue(output);
    return true;
}

// ---------------- CTC 解码 ----------------

static std::string ctcDecode(const std::vector<float>& logits, int T, int C,
                             const std::vector<std::string>& keys) {
    std::string s;
    s.reserve(32);
    int last = -1;
    for (int t = 0; t < T; t++) {
        int best = 0;
        float bv = -1e30f;
        const float* row = logits.data() + (size_t)t * C;
        for (int c = 0; c < C; c++) {
            if (row[c] > bv) { bv = row[c]; best = c; }
        }
        if (best == 0) { last = -1; continue; }  // blank
        if (best != last && best < (int)keys.size()) {
            s += keys[best];
        }
        last = best;
    }
    return s;
}

// ---------------- 整页识别 ----------------

static std::string recognize(const OcrCtx& ctx, const uint32_t* px, int sw, int sh) {
    // ---- det ----
    int maxSide = std::max(sw, sh);
    float scale = maxSide > DET_LIMIT ? (float)DET_LIMIT / maxSide : 1.0f;
    int tw = (int)(sw * scale);
    int th = (int)(sh * scale);
    tw = ((tw + 31) / 32) * 32;
    th = ((th + 31) / 32) * 32;
    float ratioW = (float)sw / tw;
    float ratioH = (float)sh / th;

    std::vector<float> detIn;
    preprocess(px, sw, sh, tw, th, DET_MEAN, DET_STD, detIn);
    int64_t detShape[4] = {1, 3, th, tw};
    std::vector<float> prob;
    std::vector<int64_t> detOutShape;
    if (!runModel(ctx, ctx.det, detIn.data(), detShape, 4,
                  ctx.detInName, ctx.detOutName, prob, detOutShape)) {
        return "";
    }
    // prob 形状 [1,1,H,W] 或 [1,H,W]，取最后两维
    int pw = 0, ph = 0;
    if (detOutShape.size() >= 4) { ph = (int)detOutShape[2]; pw = (int)detOutShape[3]; }
    else if (detOutShape.size() >= 3) { ph = (int)detOutShape[1]; pw = (int)detOutShape[2]; }
    if (pw <= 0 || ph <= 0) return "";
    // 阈值二值化
    std::vector<uint8_t> bw((size_t)ph * pw);
    for (size_t i = 0; i < bw.size() && i < prob.size(); i++) {
        bw[i] = prob[i] > PROB_THRESH ? 1 : 0;
    }
    std::vector<Box> boxes;
    connectedComponents(bw.data(), pw, ph, boxes);
    // 映射回原图 + 面积过滤
    std::vector<Box> scaled;
    for (auto& b : boxes) {
        int l = (int)(b.l * ratioW);
        int t = (int)(b.t * ratioH);
        int r = (int)(b.r * ratioW);
        int bb = (int)(b.b * ratioH);
        if ((r - l) * (bb - t) >= MIN_BOX_AREA) scaled.push_back({l, t, r, bb});
    }
    if (scaled.empty()) return "";
    // 按 y 排序（同行 x 排序）
    std::stable_sort(scaled.begin(), scaled.end(), [](const Box& a, const Box& b) {
        if (a.t / 10 != b.t / 10) return a.t < b.t;  // 10px 行容差
        return a.l < b.l;
    });

    // ---- rec ----
    std::string all;
    for (auto& b : scaled) {
        int l = std::max(0, b.l - BOX_PAD);
        int t = std::max(0, b.t - BOX_PAD);
        int r = std::min(sw, b.r + BOX_PAD);
        int bb = std::min(sh, b.b + BOX_PAD);
        int bw_ = r - l, bh_ = bb - t;
        if (bw_ <= 0 || bh_ <= 0) continue;
        // 裁框放大 2x
        int rw = bw_ * 2, rh = bh_ * 2;
        std::vector<uint32_t> crop((size_t)rw * rh);
        for (int y = 0; y < rh; y++) {
            int sy = t + (int)((float)y / rh * bh_);
            if (sy > bb - 1) sy = bb - 1;
            for (int x = 0; x < rw; x++) {
                int sx = l + (int)((float)x / rw * bw_);
                if (sx > r - 1) sx = r - 1;
                crop[(size_t)y * rw + x] = px[(size_t)sy * sw + sx];
            }
        }
        // rec 输入：高 32，宽等比（上限 REC_MAX_W；PP-OCRv5 rec 要求输入宽 8 对齐，
        // 非对齐宽会报 "invalid dimensions for input: x"）
        int recW = (int)((float)rw / rh * REC_H);
        if (recW > REC_MAX_W) recW = REC_MAX_W;
        recW = ((recW + 7) / 8) * 8;
        if (recW < 8) recW = 8;
        if (recW > REC_MAX_W) recW = REC_MAX_W;
        std::vector<float> recIn;
        float mean3[3] = {0.5f, 0.5f, 0.5f};
        float std3[3] = {0.5f, 0.5f, 0.5f};
        preprocess(crop.data(), rw, rh, recW, REC_H, mean3, std3, recIn);
        int64_t recShape[4] = {1, 3, REC_H, recW};
        std::vector<float> recOut;
        std::vector<int64_t> recOutShape;
        if (!runModel(ctx, ctx.rec, recIn.data(), recShape, 4,
                      ctx.recInName, ctx.recOutName, recOut, recOutShape)) {
            continue;
        }
        // 输出 [1, T, C]
        int T = 0, C = 0;
        if (recOutShape.size() >= 3) { T = (int)recOutShape[1]; C = (int)recOutShape[2]; }
        if (T <= 0 || C <= 0) continue;
        std::string line = ctcDecode(recOut, T, C, ctx.keys);
        // 去除无意义尾巴（CTC 空白已由 blank 处理）
        if (!line.empty()) { all += line; all += ' '; }
    }
    // 去尾空格
    while (!all.empty() && all.back() == ' ') all.pop_back();
    return all;
}

// ---------------- JNI ----------------

extern "C" JNIEXPORT jlong JNICALL
Java_com_moneykeep_moneykeep_PaddleOcrEngine_nativeInit(
    JNIEnv* env, jobject, jbyteArray detBytes, jbyteArray recBytes, jbyteArray keysBytes) {
    OcrCtx* ctx = new OcrCtx();
    ctx->ort = OrtGetApiBase()->GetApi(ORT_API_VERSION);
    if (!ctx->ort) { delete ctx; return 0; }
    OrtStatus* st = ctx->ort->CreateEnv(ORT_LOGGING_LEVEL_WARNING, "ppocr", &ctx->env);
    checkOrt(ctx->ort, st, "CreateEnv");
    if (st) { delete ctx; return 0; }

    OrtSessionOptions* opts = nullptr;
    st = ctx->ort->CreateSessionOptions(&opts);
    checkOrt(ctx->ort, st, "CreateSessionOptions");
    if (st || !opts) { delete ctx; return 0; }
    // 加速：图优化全开 + 4 线程（红米 8 核，4 线程吞吐/功耗均衡）
    ctx->ort->SetSessionGraphOptimizationLevel(opts, ORT_ENABLE_ALL);
    ctx->ort->SetIntraOpNumThreads(opts, 4);

    jsize detLen = env->GetArrayLength(detBytes);
    jbyte* detBuf = env->GetByteArrayElements(detBytes, nullptr);
    st = ctx->ort->CreateSessionFromArray(ctx->env, detBuf, detLen, opts, &ctx->det);
    env->ReleaseByteArrayElements(detBytes, detBuf, JNI_ABORT);
    checkOrt(ctx->ort, st, "CreateSession(det)");
    if (st || !ctx->det) { ctx->ort->ReleaseSessionOptions(opts); delete ctx; return 0; }

    jsize recLen = env->GetArrayLength(recBytes);
    jbyte* recBuf = env->GetByteArrayElements(recBytes, nullptr);
    st = ctx->ort->CreateSessionFromArray(ctx->env, recBuf, recLen, opts, &ctx->rec);
    env->ReleaseByteArrayElements(recBytes, recBuf, JNI_ABORT);
    ctx->ort->ReleaseSessionOptions(opts);
    checkOrt(ctx->ort, st, "CreateSession(rec)");
    if (st || !ctx->rec) { delete ctx; return 0; }

    st = ctx->ort->GetAllocatorWithDefaultOptions(&ctx->alloc);
    checkOrt(ctx->ort, st, "GetAllocator");
    st = ctx->ort->CreateCpuMemoryInfo(OrtArenaAllocator, OrtMemTypeDefault, &ctx->mem);
    checkOrt(ctx->ort, st, "CreateCpuMemoryInfo");

    // 输入/输出名
    ctx->ort->SessionGetInputName(ctx->det, 0, ctx->alloc, &ctx->detInName);
    ctx->ort->SessionGetOutputName(ctx->det, 0, ctx->alloc, &ctx->detOutName);
    ctx->ort->SessionGetInputName(ctx->rec, 0, ctx->alloc, &ctx->recInName);
    ctx->ort->SessionGetOutputName(ctx->rec, 0, ctx->alloc, &ctx->recOutName);

    // keys：按行分割；首行为空视为 blank
    jsize keyLen = env->GetArrayLength(keysBytes);
    jbyte* keyBuf = env->GetByteArrayElements(keysBytes, nullptr);
    std::string ks((char*)keyBuf, keyLen);
    env->ReleaseByteArrayElements(keysBytes, keyBuf, JNI_ABORT);
    size_t start = 0;
    for (size_t i = 0; i <= ks.size(); i++) {
        if (i == ks.size() || ks[i] == '\n') {
            std::string line = ks.substr(start, i - start);
            if (!line.empty() && line.back() == '\r') line.pop_back();
            ctx->keys.push_back(line);
            start = i + 1;
        }
    }
    // 首行若非空（无 blank 占位），则补 blank 头
    if (!ctx->keys.empty() && !ctx->keys[0].empty()) {
        ctx->keys.insert(ctx->keys.begin(), "");
    }

    LOGI("[ppocr] native init ok keys=%zu det=%s rec=%s", ctx->keys.size(),
         ctx->detInName ? ctx->detInName : "?", ctx->recInName ? ctx->recInName : "?");
    return (jlong)ctx;
}

extern "C" JNIEXPORT jstring JNICALL
Java_com_moneykeep_moneykeep_PaddleOcrEngine_nativeRecognize(
    JNIEnv* env, jobject, jlong handle, jintArray pixels, jint w, jint h) {
    OcrCtx* ctx = (OcrCtx*)handle;
    if (!ctx || !ctx->det || !ctx->rec) return env->NewStringUTF("");
    jsize len = env->GetArrayLength(pixels);
    jint* buf = env->GetIntArrayElements(pixels, nullptr);
    if (!buf) return env->NewStringUTF("");
    std::string result;
    try {
        result = recognize(*ctx, (const uint32_t*)buf, w, h);
    } catch (const std::exception& e) {
        LOGE("[ppocr] recognize ex %s", e.what());
    } catch (...) {
        LOGE("[ppocr] recognize unknown ex");
    }
    env->ReleaseIntArrayElements(pixels, buf, JNI_ABORT);
    return env->NewStringUTF(result.c_str());
}

extern "C" JNIEXPORT void JNICALL
Java_com_moneykeep_moneykeep_PaddleOcrEngine_nativeClose(JNIEnv*, jobject, jlong handle) {
    OcrCtx* ctx = (OcrCtx*)handle;
    if (!ctx) return;
    if (ctx->ort) {
        if (ctx->detInName) ctx->ort->AllocatorFree(ctx->alloc, ctx->detInName);
        if (ctx->detOutName) ctx->ort->AllocatorFree(ctx->alloc, ctx->detOutName);
        if (ctx->recInName) ctx->ort->AllocatorFree(ctx->alloc, ctx->recInName);
        if (ctx->recOutName) ctx->ort->AllocatorFree(ctx->alloc, ctx->recOutName);
        if (ctx->mem) ctx->ort->ReleaseMemoryInfo(ctx->mem);
        if (ctx->det) ctx->ort->ReleaseSession(ctx->det);
        if (ctx->rec) ctx->ort->ReleaseSession(ctx->rec);
        if (ctx->env) ctx->ort->ReleaseEnv(ctx->env);
    }
    delete ctx;
}
