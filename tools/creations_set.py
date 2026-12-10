"""Make Astroneer Reloaded's Creations set (PC, Xbox and PlayStation) from a released build.

PC voice files (.wem, Wwise Vorbis) play silent on Xbox and PlayStation. The Creation
Kit's own Wwise project (Tools\\wwise\\Starfield) converts voice with its "Voice
Conversion" setting, which is Vorbis for Windows and WEM Opus for the XboxCreation and
PS5Creation platforms. This tool does the same from the command line:

1. It unpacks the PC Main archive with Archive2 and proves that the unpacked files pack
   back into the same archive byte for byte (so the console archives hold exactly the
   released files).
2. It decodes each PC voice .wem to WAV with vgmstream and converts the WAVs with
   WwiseConsole convert-external-source ("Voice Conversion") for XboxCreation and
   PS5Creation, using a copy of the Creation Kit's Wwise project.
3. It checks every console .wem is WEM Opus (format tag 0x3041) and plays as long as
   its PC file (within 0.1 s).
4. It builds the set in <work>\\set and, only when every check passes, copies it into --out (which may hold only an
   earlier set, never the inputs or other files): the plugin and the PC Main as they are, plus
   "<Base> - Main_xbox.ba2" and "<Base> - Main_ps.ba2", packed from the unpacked files
   with each voice .wem swapped for its console copy (-compression=None, like the PC
   Main; the lip files and scripts are the PC ones). It unpacks each console archive
   again and checks that only the .wem files differ from the PC set.

Usage:
    python -I tools\\creations_set.py --plugin <AstroneerReloaded.esm> --main "<AstroneerReloaded - Main.ba2>"
        --out <folder> --work <scratch folder> --vgmstream <vgmstream-cli.exe>
        [--wwise <WwiseConsole.exe>] [--game <Starfield folder>]
Needs the Starfield Creation Kit (Archive2 and Tools\\wwise), Audiokinetic Wwise 2021.1
and vgmstream. Prints a RESULT line; exit 0 means OK.
"""
import argparse
import hashlib
import json
import shutil
import struct
import subprocess
import sys
from pathlib import Path
from xml.sax.saxutils import quoteattr

PLATFORMS = {"xbox": "XboxCreation", "ps": "PS5Creation"}
FMT_OPUS_WEM = 0x3041
WORK_MARKER = "creations_set-work.txt"
DEFAULT_GAME = Path(r"C:\Program Files (x86)\Steam\steamapps\common\Starfield")
DEFAULT_WWISE = Path(r"C:\Audiokinetic\Wwise2021.1.14.8108\Authoring\x64\Release\bin\WwiseConsole.exe")


def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


def fmt_tag(path):
    """Format tag of a RIFF/WAVE .wem's fmt chunk, or None."""
    data = Path(path).read_bytes()[:4096]
    if data[:4] not in (b"RIFF", b"RIFX") or data[8:12] != b"WAVE":
        return None
    pos = 12
    while pos + 8 <= len(data):
        cid, size = data[pos:pos + 4], struct.unpack("<I", data[pos + 4:pos + 8])[0]
        if cid == b"fmt ":
            return struct.unpack("<H", data[pos + 8:pos + 10])[0]
        pos += 8 + size + (size & 1)
    return None


def run(cmd, log):
    with open(log, "a", encoding="utf-8") as fh:
        fh.write("> " + " ".join(f'"{c}"' if " " in str(c) else str(c) for c in cmd) + "\n")
        r = subprocess.run([str(c) for c in cmd], stdout=fh, stderr=subprocess.STDOUT)
    return r.returncode


def archive2(exe, src, dest, log, *flags):
    if dest.exists():
        dest.unlink()
    if run([exe, src, f"-c={dest}", f"-r={src}", *flags, "-q"], log) != 0 or not dest.exists():
        sys.exit(f"ERROR: Archive2 could not pack {dest.name} (see {log})")


def unpack(exe, ba2, dest, log):
    shutil.rmtree(dest, ignore_errors=True)
    dest.mkdir(parents=True)
    if run([exe, ba2, f"-e={dest}", "-q"], log) != 0:
        sys.exit(f"ERROR: Archive2 could not unpack {ba2} (see {log})")


def duration(vgm, wem, log):
    """Length in seconds from vgmstream's metadata, or None."""
    r = subprocess.run([str(vgm), "-m", "-I", str(wem)], capture_output=True, text=True)
    try:
        info = json.loads(r.stdout.strip().splitlines()[-1])
        return info["numberOfSamples"] / info["sampleRate"]
    except (ValueError, KeyError, IndexError, ZeroDivisionError):
        with open(log, "a", encoding="utf-8") as fh:
            fh.write(f"vgmstream -m -I {wem}: {r.stdout}{r.stderr}\n")
        return None


def files_of(root):
    return {p.relative_to(root).as_posix().lower(): p for p in root.rglob("*") if p.is_file()}


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--plugin", required=True, type=Path)
    ap.add_argument("--main", required=True, type=Path, help="the PC Main archive")
    ap.add_argument("--out", required=True, type=Path)
    ap.add_argument("--work", required=True, type=Path)
    ap.add_argument("--vgmstream", required=True, type=Path)
    ap.add_argument("--wwise", type=Path, default=DEFAULT_WWISE)
    ap.add_argument("--game", type=Path, default=DEFAULT_GAME)
    args = ap.parse_args()

    a2 = args.game / "Tools" / "Archive2" / "Archive2.exe"
    ck_wwise = args.game / "Tools" / "wwise" / "Starfield"
    for p in (args.plugin, args.main, args.vgmstream, args.wwise, a2, ck_wwise / "Starfield.wproj"):
        if not p.exists():
            sys.exit(f"ERROR: missing {p}")
    base = args.main.name[:-len(" - Main.ba2")] if args.main.name.endswith(" - Main.ba2") else None
    if not base:
        sys.exit("ERROR: --main must be named '<Base> - Main.ba2'")
    # The set is built in <work>\set and copied into --out only when every check passes. --out may hold only the four
    # files this tool writes (an earlier set), and never the inputs, so a mistyped --out can't lose anything.
    set_names = {args.plugin.name, args.main.name} | {f"{base} - Main_{s}.ba2" for s in PLATFORMS}
    out = args.out.resolve()
    if out in (args.plugin.resolve().parent, args.main.resolve().parent):
        sys.exit(f"ERROR: --out {args.out} holds --plugin or --main; give an empty or new folder")
    if out.exists():
        if not out.is_dir():
            sys.exit(f"ERROR: --out {args.out} is a file")
        others = sorted(p.name for p in out.iterdir() if not (p.is_file() and p.name in set_names))
        if others:
            sys.exit(f"ERROR: --out {args.out} holds files this tool didn't make ({', '.join(others[:5])}); "
                     "give an empty or new folder")
    # --work: this tool clears its own subfolders there on every run (set, pc, wav, wwise, stage-*, check-*), so it
    # must be a new or empty folder, or one this tool used before (it holds WORK_MARKER). It may not hold the inputs
    # or the output, nor sit inside the output.
    work = args.work.resolve()

    def within(path, folder):
        return path == folder or folder in path.parents

    for flag, path in (("--plugin", args.plugin), ("--main", args.main)):
        if within(path.resolve(), work):
            sys.exit(f"ERROR: {flag} {path} is inside --work {args.work}, which this tool clears; copy it elsewhere first")
    if within(out, work):
        sys.exit(f"ERROR: --out {args.out} is --work or inside it; give two separate folders")
    if within(work, out):
        sys.exit(f"ERROR: --work {args.work} is --out or inside it; give two separate folders")
    if work.exists():
        if not work.is_dir():
            sys.exit(f"ERROR: --work {args.work} is a file")
        if any(work.iterdir()) and not (work / WORK_MARKER).is_file():
            sys.exit(f"ERROR: --work {args.work} holds files this tool didn't make (no {WORK_MARKER}); "
                     "give an empty or new folder")
    work.mkdir(parents=True, exist_ok=True)
    (work / WORK_MARKER).write_text("Work folder of AstroneerReloaded tools\\creations_set.py. "
                                    "Each run clears its own subfolders here.\n", encoding="utf-8")
    log = work / "creations_set.log"
    log.write_text("", encoding="utf-8")
    problems = []

    # 1. Unpack the PC Main and prove the files pack back to it byte for byte.
    pc = work / "pc"
    unpack(a2, args.main, pc, log)
    repack = work / "pc-repack" / args.main.name
    repack.parent.mkdir(exist_ok=True)
    archive2(a2, pc, repack, log, "-compression=None")
    if sha(repack) != sha(args.main):
        sys.exit("ERROR: the unpacked PC Main doesn't pack back to the same bytes; stopping")
    print(f"pc       unpacked {len(files_of(pc))} files; they pack back to {args.main.name} byte for byte")

    wems = sorted(p for p in pc.rglob("*.wem"))
    if not wems:
        sys.exit("ERROR: no .wem files in the PC Main")
    # The WAVs and the converted files are named by stem, so two voice files with the same name in different
    # voice-type folders would share one console copy. Stop instead.
    stems = {}
    for w in wems:
        stems.setdefault(w.stem.upper(), []).append(w.relative_to(pc).as_posix())
    shared = {k: v for k, v in stems.items() if len(v) > 1}
    if shared:
        k, v = next(iter(shared.items()))
        sys.exit(f"ERROR: {len(shared)} voice file name(s) appear in more than one folder (e.g. {k}: {', '.join(v)}); "
                 "this tool names converted files by file name only")

    # 2. Decode to WAV, then convert with the Creation Kit's Wwise project (a copy).
    wavdir = work / "wav"
    shutil.rmtree(wavdir, ignore_errors=True)
    wavdir.mkdir()
    for wem in wems:
        dst = wavdir / f"{wem.stem.upper()}.wav"
        if run([args.vgmstream, "-o", dst, wem], log) != 0 or not dst.exists():
            sys.exit(f"ERROR: vgmstream could not decode {wem} (see {log})")
    print(f"wav      {len(wems)} PC voice files decoded with vgmstream")

    wproj_dir = work / "wwise" / "Starfield"
    shutil.rmtree(wproj_dir.parent, ignore_errors=True)
    shutil.copytree(ck_wwise, wproj_dir)
    wsources = work / "convert.wsources"
    lines = ['<?xml version="1.0" encoding="UTF-8"?>',
             f'<ExternalSourcesList SchemaVersion="1" Root={quoteattr(str(wavdir))}>']
    lines += [f'  <Source Path={quoteattr(w.stem.upper() + ".wav")} Conversion="Voice Conversion" '
              f'Destination={quoteattr(w.stem.upper() + ".wem")}/>' for w in wems]
    lines.append("</ExternalSourcesList>")
    wsources.write_text("\n".join(lines) + "\n", encoding="utf-8")

    pc_len = {w.stem.upper(): duration(args.vgmstream, w, log) for w in wems}
    setdir = work / "set"
    shutil.rmtree(setdir, ignore_errors=True)
    setdir.mkdir()
    shutil.copy2(args.plugin, setdir / args.plugin.name)
    shutil.copy2(args.main, setdir / args.main.name)

    pc_files = files_of(pc)
    for suffix, plat in PLATFORMS.items():
        conv = work / "wwise-out" / plat
        shutil.rmtree(conv, ignore_errors=True)
        code = run([args.wwise, "convert-external-source", wproj_dir / "Starfield.wproj", "--platform", plat,
                    "--source-file", wsources, "--output", conv], log)
        if code != 0:
            sys.exit(f"ERROR: WwiseConsole failed for {plat} (exit {code}; see {log})")
        made = {p.stem.upper(): p for p in conv.rglob("*.wem")}

        stage = work / f"stage-{suffix}"
        shutil.rmtree(stage, ignore_errors=True)
        shutil.copytree(pc, stage)
        swapped, worst = 0, 0.0
        for wem in stage.rglob("*.wem"):
            name = wem.stem.upper()
            c = made.get(name)
            if c is None:
                problems.append(f"{plat}: no console copy of {wem.name}")
                continue
            if fmt_tag(c) != FMT_OPUS_WEM:
                problems.append(f"{plat}: {c.name} has format tag {fmt_tag(c)!r}, not Opus 0x3041")
            d = duration(args.vgmstream, c, log)
            if d is None or pc_len.get(name) is None:
                problems.append(f"{plat}: could not read the length of {wem.name}")
            else:
                worst = max(worst, abs(d - pc_len[name]))
                if abs(d - pc_len[name]) > 0.1:
                    problems.append(f"{plat}: {wem.name} lasts {d:.3f} s, the PC file {pc_len[name]:.3f} s")
            shutil.copy2(c, wem)
            swapped += 1
        dest = setdir / f"{base} - Main_{suffix}.ba2"
        archive2(a2, stage, dest, log, "-compression=None")

        # Unpack the console archive again: only the .wem files may differ from the PC set.
        back = work / f"check-{suffix}"
        unpack(a2, dest, back, log)
        got = files_of(back)
        if set(got) != set(pc_files):
            problems.append(f"{plat}: {dest.name} lists different paths from the PC Main")
        same = differ = 0
        for rel, p in got.items():
            if rel not in pc_files:
                continue
            if rel.endswith(".wem"):
                if fmt_tag(p) != FMT_OPUS_WEM:
                    problems.append(f"{plat}: {rel} in {dest.name} is not Opus")
                differ += 1
            elif sha(p) == sha(pc_files[rel]):
                same += 1
            else:
                problems.append(f"{plat}: {rel} in {dest.name} differs from the PC file")
        print(f"{suffix:<9}{dest.name}: {swapped} of {len(wems)} voice files are {plat} Opus "
              f"(longest length gap {worst:.3f} s); {same} other files identical to PC")

    xs, ps = (sha(setdir / f"{base} - Main_{s}.ba2") for s in PLATFORMS)
    print(f"compare  Main_xbox and Main_ps are {'byte-identical' if xs == ps else 'different files'}")
    for p in sorted(setdir.iterdir()):
        print(f"file     {p.name}  {p.stat().st_size:,} bytes  sha256 {sha(p)}")
    if problems:
        for p in problems[:20]:
            print("PROBLEM  " + p)
        print(f"RESULT: FAIL, {len(problems)} problem(s); {args.out} left as it was, the set is in {setdir}; log {log}")
        return 1
    out.mkdir(parents=True, exist_ok=True)
    for p in setdir.iterdir():
        shutil.copy2(p, out / p.name)
    print(f"RESULT: OK, Creations set in {args.out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
