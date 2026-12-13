cmake_minimum_required(VERSION 3.10)
project(ocr_engine)

# onnxruntime C API：直接链接 jniLibs 里的 libonnxruntime.so（规避 Java JNI 层崩溃）
add_library(ocr_engine SHARED ocr_engine.cpp)
target_include_directories(ocr_engine PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
target_link_libraries(ocr_engine
        log
        ${CMAKE_CURRENT_SOURCE_DIR}/../jniLibs/${ANDROID_ABI}/libonnxruntime.so)
