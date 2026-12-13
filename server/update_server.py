# -*- coding: utf-8 -*-
"""MoneyKeep APK 更新服务（9036）：提供 update.json 与 moneykeep.apk 下载，带 CORS，含下载统计 /api/stats。

用法：python update_server.py
局域网：手机填 http://<本机IP>:9036
内网穿透：cloudflared tunnel --url http://127.0.0.1:9036 后填 https://xxxx.trycloudflare.com
"""
import http.server
import socketserver
import socket
import os
import json
import time
import threading
import urllib.parse

PORT = 9036
ROOT = os.path.dirname(os.path.abspath(__file__))
os.chdir(ROOT)

_stats_lock = threading.Lock()
_update_checks = 0
_apk_downloads = 0
_last_time = ""
_last_ip = ""


def read_update():
    p = os.path.join(ROOT, "update.json")
    try:
        with open(p, encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return {}


def apk_info():
    p = os.path.join(ROOT, "moneykeep.apk")
    try:
        st = os.stat(p)
        return {"exists": True, "size": st.st_size,
                "mtime": time.strftime("%Y-%m-%d %H:%M:%S", time.localtime(st.st_mtime))}
    except Exception:
        return {"exists": False}


_DL_PAGE = """<!DOCTYPE html>
<html lang="zh">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>MoneyKeep - 下载</title>
<style>
body{margin:0;font-family:system-ui,"Microsoft YaHei",sans-serif;background:#f2f7f2;color:#1f2a1f;min-height:100vh;display:flex;align-items:center;justify-content:center}
.card{background:#fff;border:1px solid #d9e6d9;border-radius:16px;padding:36px 32px;max-width:340px;width:88%;text-align:center;box-shadow:0 4px 20px rgba(46,125,50,.08)}
h1{margin:0 0 6px;font-size:26px;color:#2e7d32}
.ver{color:#6b7a6b;font-size:13px;margin-bottom:14px}
.note{color:#4a5a4a;font-size:14px;line-height:1.6;margin-bottom:22px;white-space:pre-wrap}
.btn{display:block;background:#2e7d32;color:#fff;text-decoration:none;font-size:17px;font-weight:600;padding:14px 0;border-radius:12px;margin-bottom:10px}
.copy{display:block;width:100%;background:transparent;border:1px solid #2e7d32;color:#2e7d32;font-size:14px;font-weight:600;padding:10px 0;border-radius:12px;margin-bottom:10px;cursor:pointer}
.meta{color:#7a8a7a;font-size:12px;word-break:break-all}
</style>
</head>
<body>
<div class="card">
<h1>MoneyKeep</h1>
<div class="ver">版本 __VER__（code __CODE__）</div>
<div class="note">__NOTE__</div>
<a class="btn" href="/moneykeep.apk">下载 APK（__SIZE__）</a>
<button class="copy" onclick="copyUrl()">复制更新地址</button>
<div class="meta" id="copyTip">在 App「我的-在线更新」填入本页地址即可检查更新</div>
</div>
<script>
function copyUrl(){
  var tip = document.getElementById("copyTip");
  var u = location.origin + "/";
  function ok(){ tip.textContent = "已复制：" + u; setTimeout(function(){ tip.textContent = "在 App「我的-在线更新」填入本页地址即可检查更新"; }, 2500); }
  function fail(){ tip.textContent = "复制失败，请手动复制：" + u; }
  if(navigator.clipboard && navigator.clipboard.writeText){ navigator.clipboard.writeText(u).then(ok, fail); }
  else { fail(); }
}
</script>
</body>
</html>"""


class H(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def log_message(self, *a):
        pass

    def do_GET(self):
        global _update_checks, _apk_downloads, _last_time, _last_ip
        path = urllib.parse.urlparse(self.path).path
        if path == "/api/stats":
            with _stats_lock:
                body = json.dumps({
                    "update_checks": _update_checks,
                    "apk_downloads": _apk_downloads,
                    "last_download_time": _last_time,
                    "last_download_ip": _last_ip,
                    "apk": apk_info(),
                    "version": read_update(),
                }, ensure_ascii=False).encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
            return
        if path == "/update.json":
            with _stats_lock:
                _update_checks += 1
            p = os.path.join(ROOT, "update.json")
            try:
                body = open(p, "rb").read()
                self.send_response(200)
                self.send_header("Content-Type", "application/json; charset=utf-8")
                self.send_header("Content-Length", str(len(body)))
                self.end_headers()
                self.wfile.write(body)
            except Exception:
                self.send_response(404)
                self.end_headers()
            return
        if path in ("/", "/index.html"):
            u = read_update()
            ver = u.get("versionName", "?")
            code = u.get("versionCode", "?")
            note = (u.get("note") or "").replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
            apk = apk_info()
            size_txt = ("%.1f MB" % (apk["size"] / 1048576)) if apk.get("exists") else "（APK 文件缺失）"
            html = (_DL_PAGE
                    .replace("__VER__", ver)
                    .replace("__CODE__", str(code))
                    .replace("__NOTE__", note)
                    .replace("__SIZE__", size_txt))
            body = html.encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
            return
        elif path.endswith(".apk"):
            with _stats_lock:
                _apk_downloads += 1
                _last_time = time.strftime("%Y-%m-%d %H:%M:%S")
                _last_ip = self.client_address[0] if self.client_address else ""
        super().do_GET()


def local_ip():
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("8.8.8.8", 80))
        return s.getsockname()[0]
    except Exception:
        return "127.0.0.1"
    finally:
        s.close()


if __name__ == "__main__":
    ip = local_ip()
    print("MoneyKeep 更新服务已启动（端口 %d）" % PORT)
    print("局域网地址: http://%s:%d/update.json" % (ip, PORT))
    print("APK 下载:   http://%s:%d/moneykeep.apk" % (ip, PORT))
    print("统计:       http://%s:%d/api/stats" % (ip, PORT))
    print("手机端在「我的-在线更新」填地址（局域网优先；跨网用 cloudflared 穿透地址）")
    with socketserver.ThreadingTCPServer(("0.0.0.0", PORT), H) as httpd:
        httpd.serve_forever()
