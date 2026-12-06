#!/usr/bin/env python3
"""Publicacao de releases do Full Dive Tech (lado do Muse).

Monta o pacote enxuto do jogo (exe + pck + launchers + docs), calcula
SHA-256/tamanho e gera o manifest.json do canal de atualizacao.

Exemplo:
  python3 publish_release.py --version 0.7.0 --label "v7 personagem" \
      --notes-file notas.md --download-url https://.../FullDive-0.7.0.zip

Sem --download-url, o manifest sai com downloadUrl vazio (rascunho):
o gerenciador se recusa a baixar assim, de proposito.
"""
import argparse
import datetime
import hashlib
import json
import pathlib
import zipfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
WORKSPACE = ROOT.parent
GAME = WORKSPACE / "full-dive-character"

LEAN_FILES = [
    (GAME / "build-windows" / "PrototipoImersaoQuarto.exe", "PrototipoImersaoQuarto.exe"),
    (GAME / "build-windows" / "PrototipoImersaoQuarto.pck", "PrototipoImersaoQuarto.pck"),
    (GAME / "packaging" / "JOGAR.bat", "JOGAR.bat"),
    (GAME / "packaging" / "JOGAR-modo-compatibilidade.bat", "JOGAR-modo-compatibilidade.bat"),
    (GAME / "packaging" / "VERSAO.txt", "VERSAO.txt"),
    (GAME / "README.md", "README.md"),
    (GAME / "CREDITS.md", "CREDITS.md"),
]


def sha256_of(path: pathlib.Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def build_package(version: str, out_dir: pathlib.Path) -> pathlib.Path:
    missing = [str(src) for src, _ in LEAN_FILES if not src.exists()]
    if missing:
        raise SystemExit("Arquivos faltando para o pacote:\n" + "\n".join(missing))
    out_dir.mkdir(parents=True, exist_ok=True)
    package = out_dir / f"FullDive-{version}.zip"
    with zipfile.ZipFile(package, "w", zipfile.ZIP_DEFLATED, compresslevel=6) as z:
        for src, arcname in LEAN_FILES:
            z.write(src, arcname)
    return package


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--version", required=True, help="ex.: 0.7.0")
    ap.add_argument("--label", required=True, help="ex.: v7 personagem")
    ap.add_argument("--notes", default="")
    ap.add_argument("--notes-file", type=pathlib.Path)
    ap.add_argument("--download-url", default="")
    ap.add_argument("--channel", default="stable")
    ap.add_argument("--out-dir", type=pathlib.Path, default=ROOT / "releases")
    ap.add_argument("--manifest", type=pathlib.Path, default=ROOT / "channel" / "manifest.json")
    args = ap.parse_args()

    if args.download_url and not args.download_url.startswith("https://"):
        raise SystemExit("download-url precisa ser HTTPS.")

    notes = args.notes
    if args.notes_file:
        notes = args.notes_file.read_text(encoding="utf-8")

    package = build_package(args.version, args.out_dir)
    manifest = {
        "schema": 1,
        "app": "Full Dive Tech",
        "channel": args.channel,
        "latest": {
            "version": args.version,
            "label": args.label,
            "date": datetime.date.today().isoformat(),
            "notes": notes,
            "downloadUrl": args.download_url,
            "sha256": sha256_of(package),
            "sizeBytes": package.stat().st_size,
            "exe": "PrototipoImersaoQuarto.exe",
        },
    }
    args.manifest.parent.mkdir(parents=True, exist_ok=True)
    args.manifest.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Pacote:   {package} ({package.stat().st_size / 1e6:.1f} MB)")
    print(f"SHA-256:  {manifest['latest']['sha256']}")
    print(f"Manifest: {args.manifest}")
    if not args.download_url:
        print("AVISO: manifest sem downloadUrl (rascunho). Publique o pacote e rode de novo com --download-url.")


if __name__ == "__main__":
    main()
