from http.server import BaseHTTPRequestHandler, HTTPServer
from threading import Thread
from pathlib import Path
import subprocess

calls = []
class Check(BaseHTTPRequestHandler):
    def do_GET(self):
        assert not any(self.headers.get(h) for h in ('Authorization','x-goog-api-key','x-key'))
        calls.append(self.path)
        self.send_response(200)
        self.send_header('Content-Type','application/json')
        self.end_headers()
        self.wfile.write(b'{}')

with HTTPServer(('127.0.0.1',0),Check) as server:
    Thread(target=server.serve_forever, daemon=True).start()
    try:
        subprocess.run([str(Path('work/testar_conexao.exe').resolve()),str(server.server_port)],check=True)
    finally:
        server.shutdown()
assert sorted(calls)==sorted(['/v1/models','/system_stats','/sdapi/v1/sd-models'])
