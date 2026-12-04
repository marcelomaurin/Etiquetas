#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Acrescenta os modelos extras do Gerador de Recibos A4 (certificado de curso,
convites, crachá, vale-presente, carta de recomendação, menção honrosa e
ficha de cliente) nos bancos já existentes, no idioma de cada banco:

  db/etiqueta.db        -> pt
  db/etiqueta_<xx>.db   -> xx

Modelos que já existem (mesmo nome) são mantidos como estão; nenhum dado
existente é alterado ou apagado.
"""

import os
import sqlite3
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from modelos_extras import EXTRAS, LANGS  # noqa: E402

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB_DIR = os.path.join(BASE_DIR, "db")
DTCAD = "2026-12-04 08:00:00"


def inserir_modelos(conn: sqlite3.Connection, lang: str) -> int:
    cur = conn.cursor()
    novos = 0
    for nome, html, rotulos, valores in EXTRAS[lang]:
        if cur.execute("SELECT COUNT(*) FROM nota WHERE nome = ?", (nome,)).fetchone()[0]:
            continue
        r_cols = ", ".join(f"rotulo{i:02d}" for i in range(1, len(rotulos) + 1))
        r_qs = ", ".join("?" for _ in rotulos)
        cur.execute(
            f"INSERT INTO nota (nome, texto, {r_cols}, dtcad) VALUES (?, ?, {r_qs}, ?)",
            [nome, html] + rotulos + [DTCAD],
        )
        nota_id = cur.lastrowid
        c_cols = ", ".join(f"coluna{i:02d}" for i in range(1, len(valores) + 1))
        c_qs = ", ".join("?" for _ in valores)
        cur.execute(
            f"INSERT INTO nota_dados (nota_id, {c_cols}, dtcad) VALUES (?, {c_qs}, ?)",
            [nota_id] + valores + [DTCAD],
        )
        novos += 1
    conn.commit()
    return novos


def main() -> None:
    alvos = [("etiqueta.db", "pt")] + [(f"etiqueta_{l}.db", l) for l in LANGS]
    for arq, lang in alvos:
        caminho = os.path.join(DB_DIR, arq)
        if not os.path.exists(caminho):
            print(f"{arq}: não encontrado, ignorado")
            continue
        conn = sqlite3.connect(caminho)
        try:
            n = inserir_modelos(conn, lang)
        finally:
            conn.close()
        print(f"{arq}: {n} modelo(s) novo(s)")


if __name__ == "__main__":
    main()
