"""Ứng dụng mẫu để kiểm tra đường truy cập, log và cảnh báo."""
import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlsplit
from uuid import uuid4


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        route = urlsplit(self.path).path
        status, content = {
            "/": (200, "terraform-platform-lab"),
            "/healthz": (200, "ok"),
            "/demo-error": (503, "synthetic failure"),
        }.get(route, (404, "missing"))
        request_id = uuid4().hex
        print(json.dumps({
            "severity": "ERROR" if status >= 500 else "INFO",
            "message": "http_request",
            "route": route if status != 404 else "unknown",
            "status": status,
            "request_id": request_id,
        }), flush=True)
        body = json.dumps({"message": content, "request_id": request_id}).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, format, *args):
        # Dùng một bản ghi JSON cho mỗi yêu cầu.
        return


if __name__ == "__main__":
    with ThreadingHTTPServer(("0.0.0.0", 8080), Handler) as server:
        server.serve_forever()
