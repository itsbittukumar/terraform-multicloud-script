import http.server, os, socket, urllib.request
NAME = os.environ.get("TIER_NAME", "web")
PORT = int(os.environ.get("TIER_PORT", "8080"))
UPSTREAM = os.environ.get("UPSTREAM", "")
DB_HOST = os.environ.get("DB_HOST", "")
DB_PORT = int(os.environ.get("DB_PORT", "5432"))

class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = ""
        if self.path != "/health":
            body = "%s tier OK (%s)\n" % (NAME, socket.gethostname())
            if UPSTREAM:
                try:
                    body += urllib.request.urlopen(UPSTREAM, timeout=15).read().decode()
                except Exception as e:
                    body += "next tier not reachable: %s\n" % e
            if DB_HOST:
                try:
                    socket.create_connection((DB_HOST, DB_PORT), timeout=5).close()
                    body += "db tier OK (PostgreSQL port %d reachable)\n" % DB_PORT
                except Exception as e:
                    body += "db tier not reachable: %s\n" % e
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.end_headers()
        self.wfile.write((body or "healthy\n").encode())

http.server.ThreadingHTTPServer(("0.0.0.0", PORT), H).serve_forever()
