from pathlib import Path
import base64
import json
import subprocess
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer
from threading import Thread

root = Path(__file__).resolve().parent
exe = root / ("testar_inicio.exe" if sys.platform == "win32" else "testar_inicio")
amostra = next((root.parent / "background" / "qrcode").glob("*.png")).read_bytes()
saida = root / "output" / "ia-local.png"
pedidos = []


class Servidor(BaseHTTPRequestHandler):
    def do_POST(self):
        assert self.path == "/v1/images/generations"
        assert not self.headers.get("Authorization")
        pedido = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        assert pedido["prompt"] == "teste local"
        assert pedido["model"] == "stablediffusion" and pedido["size"] == "512x512"
        pedidos.append(pedido)
        resposta = json.dumps({"data": [{"b64_json": base64.b64encode(amostra).decode()}]}).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(resposta)))
        self.end_headers()
        self.wfile.write(resposta)


with HTTPServer(("127.0.0.1", 0), Servidor) as servidor:
    Thread(target=servidor.serve_forever, daemon=True).start()
    try:
        subprocess.run([str(exe), "--teste-ia-local", str(servidor.server_port)],
                       cwd=root, check=True, timeout=60)
    finally:
        servidor.shutdown()
assert len(pedidos) == 1 and saida.read_bytes() == amostra
print("LocalAI simulado OK")
