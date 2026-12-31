"""Confere os QR Codes renderizados pelo teste Lazarus (requer opencv-python)."""
from pathlib import Path

import cv2

detector = cv2.QRCodeDetector()
files = sorted((Path(__file__).parent / "output").glob("qr-*.png"))
assert len(files) >= 20, "Execute testar_inicio antes desta verificação."
for path in files:
    value, _, _ = detector.detectAndDecode(cv2.imread(str(path)))
    assert value == "https://example.com/manual?produto=123", (path.name, value)
print(f"PASSOU: {len(files)} QR Codes decodificados com o conteúdo original.")

for arquivo, esperado in [
    ("wifi-padrao.png", "WIFI:T:WPA;S:MinhaRede;P:12345678;;"),
    ("wifi-especial.png", r'WIFI:T:WPA;S:Loja\;A\:B;P:a\,b\\c\"d ;;'),
]:
    caminho = Path(__file__).parent / "output" / arquivo
    valor, _, _ = detector.detectAndDecode(cv2.imread(str(caminho)))
    assert valor == esperado, arquivo
print("Wi-Fi WPA e caracteres especiais OK")

from binascii import crc_hqx
from urllib.parse import quote
for arquivo, esperado in {
    "whats": "https://wa.me/5516999990000?text=" + quote("Olá & oi"),
    "contato": "BEGIN:VCARD\r\nVERSION:3.0\r\nN:Loja ABC;;;;\r\nFN:Loja ABC\r\nTEL;TYPE=CELL:+5516999990000\r\nEND:VCARD\r\n",
    "avaliacao": "https://example.com/avaliar?id=123",
    "pix-fixo": "540526.90",
    "pix-livre": "",
}.items():
    caminho = Path(__file__).parent / "output" / (arquivo + ".png")
    valor, _, _ = detector.detectAndDecode(cv2.imread(str(caminho)))
    if arquivo.startswith("pix-"):
        base = ("00020126580014br.gov.bcb.pix0136123e4567-e12b-12d1-a456-426655440000"
                "520400005303986" + esperado + "5802BR5913Fulano de Tal6008BRASILIA62070503***6304")
        esperado = base + f"{crc_hqx(base.encode(), 65535):04X}"
    assert valor == esperado, (arquivo, repr(valor))
print("WhatsApp, vCard, avaliação e Pix fixo/livre OK")
