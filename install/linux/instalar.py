"""Instalador nativo do Etiquetas para Debian e Ubuntu."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import zipfile

VERSION = "0.41"
PACKAGES = [
    "zeosdbo/packages/lazarus/" + name for name in
    ("zcore", "zparsesql", "zplain", "zdbc", "zcomponent", "zcomponentdesign")
] + ["lnet/lazaruspackage/lnetbase", "lnet/lazaruspackage/lnetvisual",
     "fortes/Packages/fortes324forlaz", "barcodes/packages/lazbarcodes_runtimeonly",
     "barcodes/packages/lazbarcodes"]


def build(root, arch, dest):
    def run(*args):
        subprocess.run(args, cwd=root, check=True)

    laz = ["lazbuild", "--pcp=" + str(root / "config"), "--ws=gtk2"]
    (root / "config").mkdir()
    for pkg in PACKAGES:
        run(*laz, "--add-package-link", str(root / (pkg + ".lpk")))
    run(*laz, "Etiquetas/src/etiquetas.lpi")
    exe = root / "Etiquetas/src/etiquetas"
    with exe.open("rb") as stream:
        hdr = stream.read(20)
    if (hdr[:4] != b"\x7fELF" or hdr[5] != 1 or
            int.from_bytes(hdr[18:20], "little") != {"amd64": 62, "arm64": 183, "armhf": 40}[arch]):
        sys.exit("Arquitetura inesperada no executável gerado.")
    run("strip", "--strip-debug", exe)
    stage = root / "deb"
    app = stage / "usr/lib/etiquetas"
    app.mkdir(parents=True)
    shutil.copy2(exe, app / "etiquetas")
    for name in ("lang", "db", "csv", "background"):
        shutil.copytree(root / "Etiquetas" / name, app / name)
    launcher = stage / "usr/bin/etiquetas"
    launcher.parent.mkdir()
    launcher.write_text('#!/bin/sh\ncd /usr/lib/etiquetas || exit 1\nexec ./etiquetas "$@"\n')
    launcher.chmod(0o755)
    desktop = stage / "usr/share/applications/etiquetas.desktop"
    desktop.parent.mkdir(parents=True)
    desktop.write_text("[Desktop Entry]\nType=Application\nName=Etiquetas\nExec=/usr/bin/etiquetas\n"
                       "Icon=printer\nCategories=Office;\nTerminal=false\n")
    control = stage / "DEBIAN/control"
    control.parent.mkdir()
    control.write_text(f"Package: etiquetas\nVersion: {VERSION}\nArchitecture: {arch}\n"
                       "Maintainer: Maurinsoft <marcelomaurin@users.noreply.github.com>\n"
                       "Depends: libgtk2.0-0 | libgtk2.0-0t64, libsqlite3-0, libcups2 | libcups2t64, libssl-dev\n"
                       "Description: Etiquetas e impressao Maurinsoft\n")
    run("dpkg-deb", "--root-owner-group", "--build", stage, dest)
    run("dpkg-deb", "--info", dest)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--check", action="store_true", help="verificar o arquivo sem instalar")
    cli.add_argument("--deb", action="store_true", help="somente gerar o pacote local")
    args = cli.parse_args()
    with zipfile.ZipFile(sys.argv[0]) as z, tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp).resolve()
        arch = z.read("arch").decode().strip()
        required = [s + ".lpk" for s in PACKAGES] + ["Etiquetas/src/etiquetas.lpi",
            "Etiquetas/db/etiqueta.db", "CHATGPT/pacote/AI Output/aiposprinter.pas"]
        if z.testzip() or set(required).difference(z.namelist()):
            sys.exit("Arquivo incompleto ou corrompido.")
        print("Etiquetas", VERSION, arch, len(z.namelist()), "arquivos OK", flush=True)
        if args.check:
            return
        if sys.platform != "linux" or not shutil.which("dpkg"):
            sys.exit("Requer Linux Debian ou Ubuntu.")
        if subprocess.check_output(["dpkg", "--print-architecture"], text=True).strip() != arch:
            sys.exit("Baixe o instalador correspondente à arquitetura deste sistema.")
        if os.getuid() == 0:
            sys.exit("Execute como usuário comum. O sudo será usado apenas pelo apt.")
        dest = Path.cwd() / f"etiquetas_{VERSION}_{arch}.deb"
        if dest.exists() or dest.is_symlink():
            sys.exit(f"O pacote {dest} já existe. Use outro diretório.")
        z.extractall(root)
        if not args.deb:
            subprocess.run(["sudo", "apt-get", "install", "lazarus", "lcl-gtk2", "fpc",
                            "libgtk2.0-dev", "libsqlite3-dev", "libcups2-dev", "libssl-dev",
                            "binutils", "build-essential"], check=True)
        build(root, arch, root / dest.name)
        shutil.copy2(root / dest.name, dest)
        if not args.deb:
            subprocess.run(["sudo", "apt-get", "install", str(dest)], check=True)
        print(dest)


if __name__ == "__main__":
    main()
