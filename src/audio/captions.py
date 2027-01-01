"""Captions as an ASS file, from renders/audio/timeline.json. mix.py burns them in.

    PY src/audio/captions.py [--shots A-B]   -> renders/audio/captions.ass, starting at 0 for shot A
"""
import argparse

from voices import OUT, load

FONT, SIZE = "Segoe UI Black", 88   # seguibl.ttf, part of Windows; the closest match to the reference
X, Y = 540, 1335                    # centred, 69.5% down; longest phrase stays left of TikTok's buttons

HEADER = f"""[Script Info]
ScriptType: v4.00+
PlayResX: 1080
PlayResY: 1920
ScaledBorderAndShadow: yes
WrapStyle: 2

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Text,{FONT},{SIZE},&H00FFFFFF,&H00FFFFFF,&H00101010,&H00000000,0,0,0,0,100,100,1.5,0,1,8,0,5,0,0,0,1
Style: Shadow,{FONT},{SIZE},&H70000000,&H70000000,&H70000000,&H00000000,0,0,0,0,100,100,1.5,0,1,9,0,5,0,0,0,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
POP = r"\fscx78\fscy78\t(0,70,\fscx106\fscy106)\t(70,130,\fscx100\fscy100)"


def stamp(t):
    cs = max(0, round(t * 100))
    return f"{cs // 360000}:{cs // 6000 % 60:02}:{cs // 100 % 60:02}.{cs % 100:02}"


def write(shots=None, path=OUT / "captions.ass"):
    picked, start, _ = load(shots)
    events = []
    for c in (c for s in picked for c in s["captions"]):
        when = f"{stamp(c['start'] - start)},{stamp(c['end'] - start)}"
        events.append(f"Dialogue: 0,{when},Shadow,,0,0,0,,{{\\pos({X + 3},{Y + 7})\\blur6{POP}}}{c['text']}")
        events.append(f"Dialogue: 1,{when},Text,,0,0,0,,{{\\pos({X},{Y}){POP}}}{c['text']}")
    path.write_text(HEADER + "\n".join(events) + "\n", "utf-8")
    return path


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--shots")
    print(write(ap.parse_args().shots))
