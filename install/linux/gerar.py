"""Empacota fontes de produção e recursos para compilação nativa."""
import argparse
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import shutil
import subprocess
import sys
import tempfile

base = Path(__file__).resolve().parents[2]
cli = argparse.ArgumentParser(description=__doc__)
for key in ("chatgpt", "fortes", "lnet", "zeosdbo", "barcodes"):
    cli.add_argument("--" + key, required=True, type=Path)
args = cli.parse_args()
sources = {
    "Etiquetas": (base, ["src", "db", "lang", "background", "csv"]),
    "CHATGPT/pacote": (args.chatgpt / "pacote", ["AI", "AI Output", "AI Image",
        "AI Input/AISerial", "AI Hardware", "AI Voice", "AI Video"]),
    "fortes": (args.fortes, ["Source", "Packages"]),
    "lnet": (args.lnet, ["lib", "lazaruspackage"]),
    "zeosdbo": (args.zeosdbo, ["src", "packages/lazarus"]),
    "barcodes": (args.barcodes, ["src", "packages", "images"]),
}
extensions = set(".pas .pp .lfm .lpr .lpi .lpk .inc .lrs .res .ico .dfm .dcr .rc .bmp .png .xpm .po .mo .xml".split())
tracked = set(subprocess.check_output(["git", "ls-files", "-z"], cwd=base).decode().split(chr(0)))
with tempfile.TemporaryDirectory() as tmp:
    payload = Path(tmp) / "base.zip"
    with ZipFile(payload, "w", ZIP_DEFLATED) as z:
        z.write(Path(__file__).with_name("instalar.py"), "__main__.py")
        for name, (folder, dirs) in sources.items():
            for doc in folder.iterdir():
                if doc.is_file() and doc.name.lower().startswith(("license", "copying", "readme")):
                    z.write(doc, name + "/" + doc.name)
            for sub in dirs:
                path = folder / sub
                if not path.is_dir():
                    raise FileNotFoundError(path)
                for p in sorted(path.rglob("*")):
                    if not p.is_file() or p.is_symlink():
                        continue
                    rel = p.relative_to(folder).as_posix()
                    if name == "Etiquetas" and sub != "src":
                        if p.suffix.lower() != {"db": ".db", "csv": ".csv", "lang": ".lang",
                                                "background": ".png"}[sub]:
                            continue
                        if rel not in tracked:
                            continue
                    elif p.suffix.lower() not in extensions:
                        continue
                    if (sub == "src" and name == "Etiquetas" or name.startswith("CHATGPT")) and p.parent != path:
                        continue
                    if name != "Etiquetas" and p.suffix.lower() in (".lpr", ".lpi"):
                        continue
                    z.write(p, name + "/" + rel)
    for arch in ("amd64", "arm64", "armhf"):
        out = Path(f"etiquetas_0142_linux_{arch}.pyz")
        shutil.copyfile(payload, out)
        with ZipFile(out, "a") as z:
            z.writestr("arch", arch)
        subprocess.run([sys.executable, str(out), "--check"], check=True)
