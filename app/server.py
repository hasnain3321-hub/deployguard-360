import json
import os

from pathlib import Path
from http.server import BaseHTTPRequestHandler
from http.server import ThreadingHTTPServer


def health_payload():

    healthy = os.getenv(
        "APP_HEALTH", "healthy"
    ) == "healthy"

    return (
        200 if healthy else 503,
        {
            "service": "DeployGuard 360",
            "status": "healthy" if healthy else "unhealthy",
            "version": os.getenv("APP_VERSION", "1.0.0")
        }
    )


class Handler(BaseHTTPRequestHandler):

    def respond(self, status, content, content_type):

        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(content)))
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(content)

    def do_GET(self):

        if self.path == "/health":

            status, payload = health_payload()

            self.respond(
                status,
                json.dumps(payload).encode(),
                "application/json"
            )

        elif self.path == "/":

            content = Path(__file__).with_name(
                "index.html"
            ).read_bytes()

            self.respond(
                200,
                content,
                "text/html; charset=utf-8"
            )

        else:

            self.respond(
                404,
                b'{"error":"Not found"}',
                "application/json"
            )


if __name__ == "__main__":

    server = ThreadingHTTPServer(
        ("0.0.0.0", 8080),
        Handler
    )

    print("DeployGuard 360 running", flush=True)

    server.serve_forever()
