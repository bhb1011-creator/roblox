"""Packt alle neuen Sprachaufnahmen (assets/voice/v3/*.ogg) in Sammeldateien:
stimmen_1.mp3 = Sarp (auch als Monster), stimmen_2.mp3 = Erzähler/Spieler, stimmen_3.mp3 = Wagners (Eltern). Höchstens 6,5 Minuten pro Datei.
Das Spiel spielt per PlaybackRegion nur den passenden Satz (Config.VOICE_BANKS + VoicePieces.lua).

Aufruf:  python3 tools/make_voice_banks.py
Ergebnis: assets/audio/banks/stimmen_1.mp3 (…) und src/shared/VoicePieces.lua
"""
import glob, os, subprocess, wave

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..")
SOURCE = os.path.join(ROOT, "assets", "voice", "v3")
OUT_DIR = os.path.join(ROOT, "assets", "audio", "banks")
PIECES = os.path.join(ROOT, "src", "shared", "VoicePieces.lua")
SR = 44100
GAP = 0.5
MAX_SECONDS = 390


def decode(path):
    return subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(SR), "-f", "s16le", "-"],
                          capture_output=True, check=True).stdout


def write_bank(number, data):
    wav = os.path.join(OUT_DIR, f"stimmen_{number}.wav")
    with wave.open(wav, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(bytes(data))
    mp3 = os.path.join(OUT_DIR, f"stimmen_{number}.mp3")
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", wav, "-c:a", "libmp3lame", "-b:a", "128k", mp3], check=True)
    os.remove(wav)
    print(f"stimmen_{number}.mp3  {len(data) / 2 / SR:6.1f} s  {os.path.getsize(mp3) / 1e6:4.1f} MB")


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    gap = b"\x00\x00" * int(GAP * SR)
    pieces = []
    paths = sorted(glob.glob(os.path.join(SOURCE, "*.ogg")))
    # Datei 1 = Sarp, Datei 2 = Erzähler/Spieler, Datei 3 = Mr. und Mrs. Wagner
    # (neue Figuren bekommen eine neue Datei, damit hochgeladene Dateien gültig bleiben)
    def group_of(path):
        name = os.path.basename(path)
        if name.startswith("sarp"):
            return 0
        if name.startswith("mr_") or name.startswith("mrs_"):
            return 2
        return 1
    groups = [[], [], []]
    for path in paths:
        groups[group_of(path)].append(path)
    for number, group in enumerate(groups, 1):
        data = bytearray(gap)
        for path in group:
            name = os.path.splitext(os.path.basename(path))[0]
            raw = decode(path)
            pieces.append((name, number, len(data) / 2 / SR, len(raw) / 2 / SR))
            data += raw + gap
        if len(data) / 2 / SR > MAX_SECONDS:
            raise SystemExit(f"stimmen_{number}.mp3 wäre zu lang für Roblox ({len(data) / 2 / SR:.0f} s)")
        write_bank(number, data)

    lines = [
        "-- AUTOMATISCH ERZEUGT von tools/make_voice_banks.py – nicht von Hand ändern.",
        "-- Wo jede Sprachaufnahme in den Sammeldateien liegt (Sekunden). Die IDs der hochgeladenen",
        "-- Dateien stehen in Config.VOICE_BANKS (1 = stimmen_1.mp3 usw.).",
        "return {",
    ]
    for name, bank, start, length in pieces:
        lines.append(f"\t{name} = {{ bank = {bank}, start = {start:.4f}, length = {length:.4f} }},")
    lines.append("}")
    open(PIECES, "w", encoding="utf-8").write("\n".join(lines) + "\n")
    print(f"{len(pieces)} Aufnahmen -> {os.path.relpath(PIECES, ROOT)}")


if __name__ == "__main__":
    main()
