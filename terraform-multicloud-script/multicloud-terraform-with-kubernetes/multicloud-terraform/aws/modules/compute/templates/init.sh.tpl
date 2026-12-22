#!/bin/bash
cat > /opt/tier.py <<'EOF'
import http.server, socket, urllib.request
NAME, PORT, UPSTREAM, DB_HOST = "${name}", ${port}, "${upstream}", "${db_host}"
DB_PORT = ${db_port}

class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = ""
        if self.path != "/health":
            body = "%s tier OK (%s)\n" % (NAME, socket.gethostname())
            if UPSTREAM:
                try:
                    body += urllib.request.urlopen(UPSTREAM, timeout=8).read().decode()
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
EOF

cat > /etc/systemd/system/tier.service <<'EOF'
[Unit]
After=network.target
[Service]
ExecStart=/usr/bin/python3 /opt/tier.py
Restart=always
[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable tier
systemctl restart tier
