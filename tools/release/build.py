"""Web- und Desktop-Pakete aus dem aktuellen Commit bauen. Desktop benötigt macOS und Go."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[2]


def run(*args, **kwargs):
    return subprocess.run(list(map(str, args)), check=True, **kwargs)


def export_web(work, out, version, notice):
    project = work / "godot"
    folder = work / "web"
    folder.mkdir()
    run("godot", "--headless", "--path", project, "--export-release", "Web", folder/"index.html")
    required = ("index.html", "index.js", "index.wasm", "index.pck", "index.png",
                "index.audio.worklet.js", "index.audio.position.worklet.js")
    for name in required:
        if not (folder/name).is_file() or not (folder/name).stat().st_size:
            raise RuntimeError(f"Webexport fehlt oder ist leer: {name}")
    with (folder/"index.wasm").open("rb") as wasm:
        if wasm.read(4) != b"\0asm":
            raise RuntimeError("Ungültiges WebAssembly-Modul")
    dest = out / f"Rallye3D-{version}-web.zip"
    with zipfile.ZipFile(dest, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=7) as z:
        for file in sorted(folder.rglob("*")):
            if file.is_symlink():
                raise RuntimeError(f"Unerwarteter Link: {file}")
            if file.is_file():
                z.write(file, file.relative_to(folder))
        z.write(notice, "HINWEISE.txt")
        z.write(work/"tools/release/web_start.txt", "START.txt")
    with zipfile.ZipFile(dest) as z:
        if z.testzip() is not None:
            raise RuntimeError("Fehlerhaftes Browserpaket")
    print(dest.name, hashlib.sha256(dest.read_bytes()).hexdigest(), flush=True)
    return dest


def publish(channel, commit, notes, packages):
    repo = channel["repository"]
    tag = "v" + channel["version"]
    target = subprocess.check_output(
        ["gh", "api", f"repos/{repo}/commits/{tag}", "--jq", ".sha"], text=True).strip()
    if target != commit:
        raise RuntimeError(f"GitHub-Tag {tag} stimmt nicht mit dem exportierten Commit überein.")
    run("gh", "release", "create", tag, "--repo", repo, "--verify-tag",
        "--title", "Rallye 3D " + channel["version"], "--notes-file", notes, *packages)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--web-only", action="store_true", help="Nur das Browserpaket bauen")
    mode.add_argument("--publish", type=Path, metavar="NOTIZEN", help="Alle drei Pakete mit Release-Text veröffentlichen")
    args = parser.parse_args()
    out = args.out.resolve()
    commit = subprocess.check_output(["git", "-C", ROOT, "rev-parse", "HEAD"], text=True).strip()
    out.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="rallye-build-") as work:
        work = Path(work)
        # Nur eingecheckte Quelldateien exportieren, unabhängig von lokalen Editoroptionen.
        snapshot = work / "source.zip"
        run("git", "-C", ROOT, "archive", "--format=zip", "-o", snapshot, commit,
            "godot", "tools/release", "README.md", "docs/streckenbau.md")
        with zipfile.ZipFile(snapshot) as z:
            z.extractall(work)
        project = work / "godot"
        channel = json.loads((project / "release/channel.json").read_text())
        version = channel["version"]
        if not subprocess.check_output(["godot", "--version"], text=True).startswith("4.7.2.stable."):
            raise RuntimeError("Godot 4.7.2 und die passenden Desktop-Exportvorlagen werden benötigt.")
        config = project / "project.godot"
        config.write_text(config.read_text().replace("[rendering]",
            '[rendering]\ntextures/vram_compression/import_etc2_astc=true\nrendering_device/driver.windows="vulkan"').replace("[application]", f'[application]\nconfig/version="{version}"'))
        notice = project / "release/HINWEISE.txt"
        run("godot","--headless","--path",project,"--script",work/"tools/release/notices.gd","--",notice)
        with notice.open("a") as f:
            f.write("\n"+(work/"README.md").read_text()+"\n"+(work/"docs/streckenbau.md").read_text())
        run("godot","--headless","--path",project,"--import")
        packages = [export_web(work, out, version, notice)]
        if args.web_only:
            return

        presets = project / "export_presets.cfg"
        shared = ('runnable=false\ncustom_features="desktop_release"\nexport_filter="all_resources"\n'
                  'exclude_filter="workshop/gi_backszene.tscn"\n')
        presets.write_text('[preset.0]\nname="Mac"\nplatform="macOS"\n' + shared +
            'include_filter="release/HINWEISE.txt"\n[preset.0.options]\nbinary_format/architecture="universal"\n'
            'application/bundle_identifier="io.github.turboturke.rallye3d"\ncodesign/codesign=0\n'
            f'application/short_version="{version}"\napplication/version="{version}"\n'
            '[preset.1]\nname="Win"\nplatform="Windows Desktop"\n' + shared +
            'include_filter="release/windows-helper.bin,release/HINWEISE.txt"\n[preset.1.options]\n'
            'binary_format/embed_pck=true\nbinary_format/architecture="x86_64"\n'
            'debug/export_console_wrapper=0\napplication/export_angle=2\napplication/export_d3d12=2\n'
            'application/modify_resources=false\n')
        go = shutil.which("go")
        license_file = Path(subprocess.check_output([go, "env", "GOROOT"], text=True).strip()) / "LICENSE"
        def helper(os_name, arch, dest):
            flags = "-s -w -X main.repository=" + channel["repository"]
            if os_name == "windows":
                flags += " -H=windowsgui"
            run(go, "build", "-trimpath", "-ldflags", flags, "-o", dest, ".",
                cwd=work/"tools/release/updater", env={**os.environ, "GOOS":os_name, "GOARCH":arch, "CGO_ENABLED":"0"})
        helper("windows", "amd64", project/"release/windows-helper.bin")
        helper("darwin", "arm64", work/"helper-arm64")
        helper("darwin", "amd64", work/"helper-amd64")
        with notice.open("a") as f:
            f.write("\nGo-Laufzeitbibliothek\n"+license_file.read_text())
        for preset, suffix, name in [("Win","windows-x86_64","Rallye3D.exe"),("Mac","macos-universal","Rallye3D.app")]:
            folder = work / suffix
            folder.mkdir()
            product = folder / name
            run("godot","--headless","--path",project,"--export-release",preset,product)
            if set(folder.iterdir()) != {product}:
                raise RuntimeError(f"Unerwartete zusätzliche Exportdateien in {folder}: {list(folder.iterdir())}")
            if preset == "Mac":
                helpers = product/"Contents/Helpers"
                helpers.mkdir(exist_ok=True)
                installer = helpers/"rallye-update"
                run("lipo","-create",work/"helper-arm64",work/"helper-amd64","-output",installer)
                run("codesign","--force","--sign","-",installer)
                run("codesign","--force","--sign","-",product)
                run("codesign","--verify","--deep","--strict",product)
            dest = out / f"Rallye3D-{version}-{suffix}.zip"
            with zipfile.ZipFile(dest,"w",compression=zipfile.ZIP_DEFLATED,compresslevel=7) as z:
                for file in sorted(folder.rglob("*")):
                    if file.is_symlink(): raise RuntimeError(f"Unerwarteter Link: {file}")
                    if file.is_file():
                        z.write(file,file.relative_to(folder))
                z.write(notice,"HINWEISE.txt")
            packages.append(dest)
            print(dest.name, hashlib.sha256(dest.read_bytes()).hexdigest(), flush=True)
        if args.publish:
            publish(channel, commit, args.publish, packages)


if __name__ == "__main__":
    main()
