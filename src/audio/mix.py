"""Final MP4: picture + voices + music + effects + captions, 1080x1920, 30 fps, H.264 and AAC.

    PY src/audio/mix.py VIDEO --shots A-B -o renders/out.mp4
    PY src/audio/mix.py       --shots A-B -o renders/out.mp4     plain background instead of a video

VIDEO must start on the first frame of shot A; its own sound is dropped, and if it is short its last
frame is held. The whole soundtrack is mastered every time and a section is cut out of it, so sections
made alone match each other in level and music.
"""
import argparse, json, math, re, subprocess, urllib.parse, urllib.request, wave
from array import array
from pathlib import Path

import captions, sounds
from voices import AUDIO, EPISODE, FPS, OUT, ROOT, SR, load, read_wav, write_wav

LUFS = -15       # master target
DUCK = -8        # music under speech, dB, on top of the level below
FX_DUCK = 0      # the same for effects
FADE = 0.25      # seconds for the music to dip and come back

# Kevin MacLeod, incompetech.com, CC BY 4.0: free for commercial use, but docs/CREDITS.md must go in the video's description
TRACK_URL = "https://incompetech.com/music/royalty-free/mp3-royaltyfree/"
TRACKS = AUDIO / "tracks"  # shared by every episode
# first shot, last shot, track, where in the track to start (s), dB. Every track is brought to the same loudness first.
MUSIC = [
    (1, 9, "Marty Gots a Plan", 0, -6),
    (10, 16, "Sneaky Snitch", 0, -7),
    (17, 22, "Heartbreaking", 0, -7),
    (23, 29, "Stay the Course", 0, -6),
    # shot 30, the reveal, has no music
    (31, 35, "Reign Supreme", 42.5, -3),  # its swell peaks at 59.5-60.5 s: time that to the Seamstress's last word
]
# shot, seconds from its start, effect, dB
CUES = [
    (3, 0.35, "balloon", -9),
    (4, 0.25, "snip", -15),
    (4, 0.62, "snip", -17),
    (5, 0.7, "balloon", -11),
    (6, 0.75, "balloon", -14),
    (10, -0.22, "whoosh", -13),
    (13, 0.3, "balloon", -13),
    (14, 0.45, "snip", -5),
    (14, 0.95, "whoosh", -19),
    (16, 3.85, "snip", -7),
    (17, -0.22, "whoosh", -15),
    (19, -0.22, "whoosh", -17),
    (20, -0.22, "whoosh", -17),
    (23, -0.22, "whoosh", -13),
    (23, 0.0, "murmur", -19),
    (25, 1.1, "whoosh", -14),
    (26, 0.05, "gasp", -9),
    (26, 0.35, "murmur", -15),
    (30, 0.3, "balloon", -8),
    (30, 0.6, "boom", -5),
    (30, 1.5, "heartbeat", -8),
    (30, 2.3, "heartbeat", -8),
    (32, 0.1, "murmur", -18),
    (32, 0.5, "heartbeat", -11),
    (32, 1.5, "heartbeat", -11),
    (33, 1.9, "heartbeat", -10),
    (34, 0.1, "heartbeat", -9),
    (34, 1.95, "heartbeat", -8),
    (34, 4.25, "heartbeat", -7),
    (35, 0.1, "snip", -7),
    (35, 3.15, "snip", -4),
    (35, 3.25, "boom", -3),
]

BEDS = []  # like MUSIC, but runs on underneath it and is never turned down for speech; also takes sounds005.py's loops

if EPISODE == "005":
    DUCK, FX_DUCK = -4, -4
    MUSIC = [
        (1, 3, "Darkest Child", 0, -3),
        # shot 4, the page cut in half, has no music
        (5, 12, "Relent", 0, -5),
        (13, 18, "Ghost Processional", 18, -4),
        (19, 24, "Unseen Horrors", 148.3, -1),          # its hit, at 151.5 s, lands on shot 20, the full window
        (25, 30, "Promising Relationship", 3, -5),
        (31, 32, "Long Note Two", 30, -2),
        (33, 34, "Promising Relationship", 27, -4),
        (35, 44, "Hush", 75.8, -1),                     # its hit, at 94.3 s, lands on shot 43, everyone's balloons
        # 45 and 80-83, Clara changing, are in parts.py; shot 46, the Seamstress standing in the silence, has no music
        (47, 49, "Dark Standoff", 0, -3),
        (50, 55, "Lost Time", 3, -3),
        (56, 58, "Long Note Two", 120.7, -1),           # its hit, at 126 s, lands on shot 58, the river
        (59, 64, "Wounded", 72, -2),
        (65, 69, "Past the Edge", 19, -4),
        (84, 86, "Long Note Two", 121.0, 0),            # the same hit, as the shears come for us
        (71, 77, "Seventh Seal", 29.5, 1),              # its peak, from 43.5 s, lands on shot 77, Juno changing; then it stops dead
    ]
    BEDS = [
        (1, 3, "amb_night", 0, -12),
        (5, 18, "amb_shop", 0, -17), (5, 18, "Deep Noise", 0, -16),
        (19, 24, "amb_night", 0, -9), (19, 24, "amb_dread", 0, -12),
        (25, 30, "amb_shop", 0, -17), (25, 30, "Deep Noise", 20, -15),
        (31, 32, "amb_night", 8, -9), (31, 32, "amb_dread", 9, -11),
        (33, 42, "Deep Noise", 30, -12), (38, 43, "amb_dread", 4, -12),
        (43, 44, "amb_storm", 0, -7), (80, 81, "amb_dread", 3, -20), (84, 86, "amb_storm", 6, -13), (84, 86, "amb_dread", 9, -10),
        (87, 87, "amb_night", 2, -12), (88, 88, "amb_night", 9, -11), (88, 88, "amb_dread", 20, -12),
        (47, 49, "Deep Noise", 60, -12),
        (50, 55, "amb_night", 3, -10), (50, 55, "Deep Noise", 70, -13),
        (56, 61, "amb_river", 0, -11), (56, 61, "amb_dread", 2, -12),
        (62, 62, "amb_dread", 11, -7),
        (63, 77, "amb_night", 5, -13), (63, 77, "amb_dread", 0, -13),
        (78, 78, "amb_night", 12, -6), (78, 79, "amb_dread", 15, -10),
    ]
    beats = lambda n, level, *at: [(n, x, "heartbeat", level) for x in at]
    CUES = [
        # the storybook
        (1, 0.0, "hit", -12), (1, 0.1, "bell", -12), (2, 0.0, "creak", -9), (2, 0.3, "swell", -15), (3, 0.3, "snip", -9), (3, 0.45, "balloon", -10),
        (3, 1.15, "stitch", -6), (3, 1.75, "stitch", -6), (4, -2.7, "riser", -10), (4, 0.3, "snip", -1), (4, 0.3, "hit", -6), (4, 0.45, "whoosh", -12),
        # the shop
        (8, 0.9, "creak", -18), (9, 0.0, "door", -8), (9, 0.5, "steps", -12), (10, 0.3, "rubber", -19), (11, 0.9, "breath", -18),
        (12, 0.25, "snip", -4), (12, 0.4, "balloon", -9), (12, -0.4, "swell", -14), (13, 0.0, "murmur", -14), (13, 1.2, "rubber", -15),
        (14, 0.3, "balloon", -10), (14, 1.3, "snip", -7), (15, 0.3, "balloon", -10), (15, 1.25, "snip", -7), (16, 1.0, "creak", -18),
        (17, 0.1, "door", -14), (18, 0.2, "swell", -8),
        # the first night
        (19, 0.0, "hit", -10), (19, 0.6, "rubber", -10), (19, 2.0, "rubber", -8), (20, -3.0, "riser", -10), (20, 0.0, "hit", -2), (20, 0.0, "sting", -6),
        *beats(21, -6, 0.4, 1.5, 2.6), (21, 1.2, "creak", -11), (22, 0.3, "stitch", -4), (22, 1.3, "stitch", -4), *beats(22, -6, 0.5, 1.5),
        (23, 0.9, "stitch", -6), (23, 2.3, "stitch", -4), *beats(23, -6, 0.1, 1.2, 2.2), (24, 1.0, "breath", -11), (24, 0.3, "swell", -15),
        (25, 0.9, "crack", -2), (25, 1.0, "sting", -11), (25, 2.5, "crack", -7),
        # Edmund
        (26, 0.0, "door", -7), (26, 0.4, "steps", -10), (29, 1.0, "crack", -13), (30, 1.4, "swell", -9),
        (31, 0.0, "hit", -7), (31, 0.5, "rubber", -14), (31, 2.9, "rubber", -7), (32, 0.3, "stitch", -5), (32, 1.4, "stitch", -5), *beats(32, -7, 0.2, 1.3, 2.2),
        # the wedding
        (33, 0.0, "bell", -5), (33, 0.0, "murmur", -14), (34, 0.3, "bell", -12), (35, 0.4, "balloon", -3), (35, 0.4, "hit", -6), (35, 0.45, "sting", -9),
        *beats(36, -5, 0.1, 1.1), *beats(37, -6, 0.0, 1.0, 2.0), (37, 0.4, "stitch", -7), (37, 1.1, "stitch", -7), (37, 1.8, "stitch", -7),
        (38, -0.22, "whoosh", -10), (38, 1.0, "snip", -3), (38, 0.9, "swell", -8), (39, 0.0, "hit", -7), (39, 1.2, "gasp", -4),
        (40, 0.0, "murmur", -13), (40, 1.4, "murmur", -14), *beats(41, -4, 0.1, 0.9), (42, 0.63, "swell", -5),
        (43, 0.0, "hit", -2), (43, 0.35, "balloon", -6), (43, 0.51, "balloon", -7), (43, 0.67, "balloon", -8), (43, 0.83, "balloon", -8), (43, 0.5, "gasp", -4),
        (43, 0.7, "rubber", -6), (44, 0.0, "lies", -8), (44, 0.1, "thunder", -11), *beats(44, -5, 0.5, 1.4, 2.2, 2.9, 3.5, 4.0),
        # Clara changes: a hush, the needle, the storm, and the hit on the reveal
        *beats(80, -9, 0.2, 1.5), (80, 0.5, "crack", -5), (80, 0.95, "crack", -9), (80, 1.3, "breath", -11),
        *((81, 0.4 + i * 0.3, "stitch", -3) for i in range(7)), *beats(81, -5, 0.3, 1.2, 2.0, 2.7),
        (45, -0.2, "whoosh", -5), (45, 0.2, "thunder", -4), (45, 0.35, "whoosh", -6), (45, 0.9, "whoosh", -5), (45, 0.9, "hit", -6),
        (45, 0.5, "stitch", -4), (45, 1.1, "stitch", -4), (45, 1.6, "stitch", -4), (45, 1.45, "whoosh", -5), (45, 1.9, "crack", -4), (45, 2.0, "whoosh", -5), (45, 2.55, "whoosh", -5),
        (82, 0.45, "heartbeat", -4), (82, 0.9, "heartbeat", -3), (82, 0.9, "crack", -9), (83, -3.3, "riser", -9),  # a held breath before the hit
        (83, 0.0, "hit", 6), (83, 0.0, "thunder", 3), (83, 0.05, "sting", 0), (83, 0.25, "gasp", -2), (83, 0.8, "thunder", 0), (83, 0.9, "hit", -1), (83, 1.7, "whoosh", -4),
        *beats(46, -7, 0.9, 2.2), (46, 1.7, "bell", -12),
        *beats(84, -6, 0.1, 1.0, 1.8), (84, 0.0, "steps", -14), *beats(85, -6, 0.2, 1.4), (85, 0.1, "creak", -12),
        (86, -1.3, "riser", -6), (86, 1.7, "snip", 3), (86, 1.7, "hit", 0), (87, 0.9, "heartbeat", -8), (88, 0.0, "hit", -9), (88, 0.1, "creak", -12),
        # thirty years
        (48, 0.3, "creak", -14), (49, 2.0, "snip", -4), (49, 2.0, "hit", -9), (50, 0.2, "rubber", -14), (51, 0.9, "creak", -9),
        (52, -1.1, "steps", -6), (52, 1.1, "creak", -6), (53, 1.3, "breath", -14), (54, 0.9, "heartbeat", -8), (55, 1.9, "stitch", -12),
        # the river
        (56, 0.6, "clink", -8), (57, 0.0, "sting", -12), (57, 0.8, "steps", -11), (58, -3.0, "riser", -7), (58, 0.0, "hit", -2), (58, 0.25, "splash", -1), (58, 0.9, "clink", -10),
        *beats(59, -6, 0.3, 1.7), *beats(60, -7, 0.4, 2.0), *beats(61, -9, 1.0), (61, 0.8, "swell", -7),
        (62, 0.0, "hit", -7), *((62, x, "stitch", -3) for x in (0.2, 0.95, 1.7, 2.45, 3.2)), *beats(62, -4, 0.5, 1.4, 2.2, 2.9, 3.6), (62, 2.8, "swell", -6),
        (63, 0.0, "breath", -5), (63, 0.3, "balloon", -7), (64, 0.9, "sting", -14),
        # now
        (65, 1.6, "creak", -15), (66, 0.0, "swell", -12), (66, 0.1, "creak", -7), (67, 0.3, "heartbeat", -6), (68, 1.5, "crack", -11),
        (69, 0.2, "swell", -4), (70, 0.35, "crack", -1), (70, 0.4, "hit", -3), (70, 0.4, "sting", -5), (71, 1.5, "crack", -6), *beats(71, -6, 0.6, 1.6, 2.6),
        *((72, x, "snap", -5) for x in (0.8, 1.25, 1.7, 2.1, 2.45, 2.75, 3.1)), (72, 1.5, "creak", -8), *beats(72, -5, 0.3, 1.2, 2.0, 2.8),
        (73, 0.3, "clink", -6), *beats(73, -4, 0.2, 0.9), (74, 0.5, "crack", -7), *beats(74, -4, 0.1, 0.8, 1.5), *beats(75, -3, 0.0, 0.6, 1.2),
        (76, 0.0, "breath", -9), *beats(76, -3, 0.1, 0.65, 1.15, 1.6), (76, 1.4, "stitch", -1), (77, -1.0, "riser", -2), (77, 0.0, "hit", -4), (77, 0.4, "balloon", -6),
        *beats(77, -2, 0.3, 0.75, 1.15, 1.5, 1.8), (77, 1.35, "crack", -2), (77, 2.0, "hit", 0), (77, 2.0, "sting", -3),
        (78, 0.2, "bell", -9), *beats(78, -7, 1.0, 2.4),
        # two pairs of eyes open in the dark, the shears close, and Juno says it
        (79, 0.0, "hit", -7), (79, 0.75, "heartbeat", -3), (79, 1.15, "sting", -4), (79, 1.15, "hit", -3), (79, -0.1, "riser", -8),
        (79, 2.9, "snip", 0), (79, 2.92, "hit", -3), (79, 3.55, "whisper_hold", 4),
    ]

if EPISODE == "101":
    DUCK, FX_DUCK = -5, -3
    # Nearly all of it is in C, like the notes in sounds101.py. Simple Duet belongs to the two of them, Investigations to his father.
    MUSIC = [
        (1, 5, "Monkeys Spinning Monkeys", 0, -3),
        (6, 8, "Memory Lane", 0.95, -5),                # his grey world: one tired piano
        (9, 18, "Crinoline Dreams", 0, -2),             # she writes, and there is a band
        (19, 22, "Simple Duet", 0, -2),
        (23, 25, "Rainbows", 0, -2),
        (26, 27, "Simple Duet", 72.45, -2),
        (28, 29, "Investigations", 0, -3),
        (30, 31, "Avec Soin", 0.5, -6),
        # shot 32, his father's no, has no music
        (33, 37, "Promises to Keep", 0.45, -5),
        (38, 41, "Autumn Day", 0, 0),
        (42, 43, "Investigations", 15.4, -5),
        (44, 47, "Autumn Day", 159.97, 1),             # the same tune, now with everybody playing
        # shot 48, just before midnight, has no music
        (49, 52, "Reunited", 40.47, 1),                # a downbeat of its big part, on the first firework; about 10.5 s later it is home in C
    ]
    BEDS = [
        (1, 2, "amb_rain_street", 0, -12), (3, 5, "amb_rain_window", 0, -15), (3, 5, "amb_cosy", 0, -19),
        (6, 7, "amb_hall", 0, -10), (8, 8, "amb_sea", 0, -14),
        (9, 10, "amb_rain_window", 6, -14), (9, 10, "amb_cosy", 6, -19), (11, 12, "amb_sea_evening", 6, -13),
        (13, 13, "amb_rain_window", 3, -13), (14, 14, "amb_rain_street", 8, -12), (15, 16, "amb_rain_window", 10, -14), (15, 16, "amb_cosy", 10, -19),
        (17, 17, "amb_sea", 12, -13), (18, 18, "amb_hall", 9, -13),
        (19, 20, "amb_both", 0, -10), (21, 22, "amb_rain_window", 15, -13), (21, 22, "amb_cosy", 15, -18),
        (23, 23, "amb_rain_street", 3, -11), (24, 24, "amb_rain_window", 2, -14), (25, 25, "amb_sea", 2, -13),
        (26, 27, "amb_both", 8, -10), (28, 29, "amb_sea_evening", 0, -12),
        (30, 32, "amb_kitchen", 0, -10), (30, 32, "amb_sea", 9, -19),
        (33, 37, "amb_sea", 0, -8), (36, 36, "amb_rain_window", 5, -14),   # the sea stays between them
        (38, 41, "amb_both", 3, -11), (42, 44, "amb_sea_evening", 9, -11),
        (45, 46, "amb_party", 0, -10), (47, 47, "amb_sea_evening", 1, -8), (48, 48, "amb_sea_evening", 15, -11), (48, 48, "amb_party", 8, -20),
        (49, 52, "amb_fireworks", 0, -8), (49, 52, "amb_sea", 0, -13),
    ]
    spoken = {s["n"]: [w["start"] - s["start"] for w in s["words"]] for s in load()[0]} if (OUT / "timeline.json").exists() else {}
    word = lambda n, i, name, level: (n, spoken[n][i] if n in spoken else 0, name, level, "voice")   # on the i-th word of the line, from 0
    last = lambda n, before, name, level: (n + 1, -before, name, level)                      # that many seconds before the end of shot n
    CUES = [
        # 1 the potato
        (1, 0.0, "umbrella", -9), (1, 0.3, "whoosh", -15), (1, 0.5, "puddle", -16), last(1, 0.8, "potato", -6),
        last(2, 2.7, "bus", -6), last(2, 1.35, "bus_splash", -4), last(2, 0.6, "drips", -12),
        (3, 0.0, "run_wood", -10), (3, 1.0, "springs", -5), last(3, 0.7, "gullmail", -8), last(3, 0.4, "gull_small", -15),
        *((4, 0.05 + i * 0.36, "swipe", -8) for i in range(4)),
        (5, 0.0, "swipe_stop", -4), word(5, 3, "potato", -4), last(5, 0.6, "gliss_up", -13),
        (6, 0.0, "whoosh", -14), (6, 0.1, "pen", -9), (6, 1.0, "pen", -13), last(6, 0.95, "pen_down", -6), last(6, 0.5, "glasses", -10),
        *((7, 0.1 + i * 0.42, "medal", -8 - i) for i in range(4)), (7, 0.2, "applause", -10), last(7, 1.0, "steps_soft", -13),
        word(8, 0, "book_slam", -6), word(8, 0, "page", -11), word(8, 1, "flop", -6), word(8, 2, "book_slam", -6), word(8, 3, "page", -12), last(8, 0.5, "pen", -14),
        (9, 0.1, "knuckles", -8), last(9, 1.15, "type_slow", -6),
        (10, 0.1, "send", -7), (10, 0.8, "whoosh", -14), (10, 1.15, "flop", -7), last(10, 1.3, "rustle", -9), last(10, 0.9, "flop", -8), last(10, 0.5, "rustle", -12),
        (11, 0.0, "gullmail", -4), (11, 0.25, "shimmer", -8), last(11, 0.9, "typing", -13),
        last(12, 1.0, "gliss_up", -13),
        (13, 0.0, "clock_spin", -11), *((13, 0.1 + i * 0.6, "whoosh", -12) for i in range(3)),
        (14, 0.0, "bus", -17), (14, 0.2, "tap", -7), (14, 1.0, "whoosh", -16), (14, 1.1, "puddle", -11), (14, 1.3, "tap", -7),
        last(14, 1.6, "run_wet", -14), last(14, 0.75, "bonk", -3), last(14, 0.25, "gull_small", -17),
        # 2 closer
        *((15, x, "swipe", -9) for x in (0.54, 0.96, 1.6)), last(15, 0.8, "potato", -6),
        *((16, x, "send", -11) for x in (0.05, 0.4, 0.68, 0.9, 1.08, 1.22)), last(16, 1.0, "rustle", -7), last(16, 0.65, "flop", -9),
        (17, 0.25, "books_fall", -3), (17, 1.5, "page", -13), last(17, 1.0, "tap", -12), last(17, 0.6, "gulls", -20),
        (18, 0.0, "shimmer", -8), (18, 0.2, "page", -10), last(18, 1.1, "gasp_small", -6), last(18, 0.7, "potato", -8),
        (19, 0.0, "whoosh", -15), last(19, 0.55, "flop", -5), last(19, 0.35, "rustle", -14),
        (20, 0.05, "typing", -11), last(20, 1.05, "send", -9), last(20, 0.75, "gullmail", -6), last(20, 0.75, "shimmer", -13),
        (21, 0.05, "voicenote", -6), (21, 0.65, "tumble", -3),
        (22, 0.0, "tap", -8), (22, 0.3, "rustle", -16), last(22, 0.6, "gliss_up", -15),
        *((23, i * 0.545, "puddle", -7 - i % 2 * 2) for i in range(4)), (23, 0.3, "umbrella", -14), (23, 1.15, "puddle", -11), (23, 1.5, "puddle", -11),
        (24, 0.0, "gullmail", -8), (24, 0.25, "photo_load", -6), last(24, 1.0, "gliss_up", -10), last(24, 0.9, "heartbeat", -8),
        (25, 0.0, "gullmail", -8), (25, 0.7, "chair_fall", -4), (25, 1.2, "lamp_fall", -6), last(25, 2.0, "dominoes", -3),
        (26, 0.0, "ring", -13), (26, 0.45, "connect", -6), (26, 1.0, "rustle", -14), last(26, 0.7, "rustle", -15),
        (27, 0.4, "clock_spin", -8), last(27, 0.9, "flop", -14), last(27, 0.8, "rustle", -15),
        (28, 0.0, "buzz", -8), (28, 0.1, "ring", -10), (28, 1.1, "steps_soft", -10), last(28, 0.7, "book_slam", -2), last(28, 0.4, "flop", -6),
        (29, 0.1, "door_soft", -15), (29, 0.6, "rustle", -14), last(29, 1.75, "tiptoe", -8),
        # 3 the hard part
        (30, 0.0, "gulls", -20), *((30, 0.2 + i * 0.45, "tick_right", -18) for i in range(4)), last(30, 0.65, "pen_down", -10),
        last(31, 2.15, "spoons", -6), last(31, 2.2, "family", -12), last(31, 0.35, "spoon_stop", -5),
        *((32, 0.5 + i, "tick_right", -11) for i in range(3)), last(32, 0.7, "spoon_stop", -15),
        (33, 0.3, "piggy", -3), (33, 0.65, "coins_roll", -7), last(33, 1.6, "big_wave", -2),
        (34, 0.1, "typing", -9), (34, 0.95, "deleting", -8), (34, 1.75, "typing", -10), last(34, 0.95, "deleting", -9),
        (35, 0.4, "rustle", -18), last(35, 1.2, "rustle", -17),
        (36, 0.1, "rustle", -17), last(36, 0.7, "gliss_up", -17),
        (37, 0.1, "glasses", -9), (37, 0.45, "sniff", -10), (37, 0.8, "rustle", -14), last(37, 1.1, "shimmer", -11),
        # 4 every tomorrow
        (38, 0.0, "pages", -9), (38, 0.0, "coins_jar", -12),
        (39, 0.0, "slurp", -3), (39, 0.05, "spoon_stop", -18), (39, 0.45, "steam", -9), (39, 0.8, "flop", -7),
        (40, 0.05, "snip_small", -4), (40, 0.45, "gliss_down", -8), (40, 0.62, "page", -7),
        (41, 0.0, "rustle", -13), (41, 0.05, "door_soft", -7), (41, 0.45, "light_switch", -4), (41, 1.4, "light_switch", -4),
        (42, 0.0, "door_burst", -7), (42, 0.5, "run_wood", -12), last(42, 1.7, "tumble", -5), last(42, 1.52, "phone_slide", -3),
        (43, 0.0, "rustle", -12), (43, 0.15, "spoon_stop", -16), last(43, 0.5, "glasses", -12),
        (44, 0.0, "steps_soft", -9), (44, 0.9, "door_soft", -14), last(44, 0.55, "gliss_up", -6), last(44, 0.6, "shimmer", -12),
        # 5 New Year's Eve
        (45, 0.0, "run_wet", -9), (45, 0.1, "sparkler", -9), (45, 0.4, "party_horn", -17), (45, 1.1, "cheer", -16), last(45, 0.6, "sparkler", -13),
        (46, -0.3, "run_wood", -8), (46, 0.15, "door_burst", -3), (46, 0.7, "whoosh", -11), (46, 0.8, "cheer", -18),
        (47, 0.0, "run_wood", -8), (47, 0.75, "run_sand", -6), last(47, 1.6, "big_wave", -7),
        # her clock and his come together and stop, and for half a second there is nothing at all
        *((49, -0.6 - i * 0.36 - 0.045 * i, "tick_left", -6) for i in range(4)), *((49, -0.6 - i * 0.36, "tick_right", -6) for i in range(4)),
        (49, 0.0, "fw_burst", 1), (49, 0.0, "chimes", -9), (49, 0.3, "fw_crackle", -7), (49, 0.35, "cheer", -14), (49, 0.3, "fw_launch", -12), (49, 1.1, "fw_burst", -6), (49, 1.5, "fw_crackle", -11),
        (50, 0.3, "fw_far", -6), (50, 0.7, "fw_crackle", -14), last(50, 1.0, "fw_far", -8), last(50, 0.7, "shimmer", -13),
        (51, 0.3, "fw_far", -8), (51, 1.0, "fw_crackle", -14), last(51, 1.1, "fw_far", -6),
        (52, 0.0, "fw_burst", -2), (52, 0.35, "fw_crackle", -7), (52, 0.5, "cheer", -16), (52, 0.8, "fw_burst", -6), (52, 1.3, "fw_burst", -4), (52, 1.6, "fw_crackle", -8),
        (52, 1.9, "gullmail", -7),                      # and the app's two notes have the last word
    ]


def stretch(shot):
    """Episode 101: the stage stretches a shot from the `len` it was staged for to its real length, so its sounds move along."""
    if EPISODE != "101":
        return 1
    m = re.search(rf"^scene\[{shot['n']}\] = .*?\blen = ([\d.]+)", (ROOT / "src/studio/scene101.luau").read_text("utf-8"), re.M | re.S)
    return (shot["end"] - shot["start"]) / float(m[1])


def db(x):
    return 10 ** (x / 20)


def ffmpeg(*args, **kw):
    run = subprocess.run(["ffmpeg", "-hide_banner", "-y", *map(str, args)], capture_output=True, text=True, **kw)
    if run.returncode:
        raise SystemExit(run.stderr[-2000:])
    return run.stderr


def loudness(path):
    """(integrated LUFS, true peak dB)"""
    log = ffmpeg("-i", path, "-map", "0:a", "-af", "ebur128=peak=true", "-f", "null", "-").rsplit("Summary:", 1)[1]
    return float(re.search(r"I:\s*(\S+) LUFS", log)[1]), float(re.search(r"Peak:\s*(\S+) dBFS", log)[1])


def track(name, start, seconds):
    """That part of the track at -20 LUFS, as stereo samples. Downloads the track the first time."""
    mp3 = TRACKS / f"{name}.mp3"
    if (sounds.DIR / f"{name}.wav").exists():
        mp3 = sounds.DIR / f"{name}.wav"
    elif not mp3.exists():
        TRACKS.mkdir(parents=True, exist_ok=True)
        data = urllib.request.urlopen(TRACK_URL + urllib.parse.quote(mp3.name), timeout=60).read()
        mp3.write_bytes(data)
    cut = TRACKS / "cut.wav"
    ffmpeg("-stream_loop", -1, "-ss", start, "-t", seconds, "-i", mp3, "-ar", SR, "-ac", 2, cut)
    gain = db(-20 - loudness(cut)[0])
    return [s * gain for s in read_wav(cut)]


def stems(shots):
    """voice.wav, music.wav and effects.wav for the whole video."""
    frames = round(shots[-1]["end"] * SR)
    voice = array("h", bytes(2 * frames))
    for s in shots:
        if s["clip"]:
            clip, at = read_wav(ROOT / s["clip"]), round(s["clip_start"] * SR)
            voice[at:at + len(clip)] = clip
    write_wav(OUT / "voice.wav", voice)

    # music level every 10 ms: 0 dB, or DUCK from just before speech until just after it
    talk = [(s["clip_start"], s["clip_end"]) for s in shots if s["clip"]]
    under = [max(0.0, max(1 - max(a - t / 100, t / 100 - b, 0) / FADE for a, b in talk)) for t in range(frames // (SR // 100) + 2)]
    music = array("d", bytes(16 * frames))
    for first, last, name, begin, level, duck, fade_in, fade_out in [(*m, DUCK, 0.15, 0.3) for m in MUSIC] + [(*b, 0, 0.5, 0.8) for b in BEDS]:
        a, b = round(shots[first - 1]["start"] * SR), round(shots[last - 1]["end"] * SR)
        loop = track(name, begin, (b - a) / SR + 0.1)
        for i in range(a, b):
            if (i - a) % 480 == 0:
                gain = db(level + duck * under[i // 480]) * min(1, (i - a + 480) / SR / fade_in, (b - i) / SR / fade_out)
            j = (i - a) * 2 % len(loop)
            music[2 * i] += loop[j] * gain
            music[2 * i + 1] += loop[j + 1] * gain
    write_wav(OUT / "music.wav", music, 2)

    fx = array("d", bytes(16 * frames))
    dips = [db(FX_DUCK * u) for u in under]
    for n, offset, name, level, *voice in CUES:
        if not voice:
            offset *= stretch(shots[n - 1 if offset >= 0 else n - 2])
        at, gain = round((shots[n - 1]["start"] + offset) * SR), db(level)
        with wave.open(str(sounds.DIR / f"{name}.wav")) as w:
            wide = w.getnchannels()
        x = read_wav(sounds.DIR / f"{name}.wav")
        for i in range(max(0, -at), min(len(x) // wide, frames - at)):
            dip = gain * dips[(at + i) // 480]
            fx[2 * (at + i)] += x[i * wide] * dip
            fx[2 * (at + i) + 1] += x[i * wide + wide - 1] * dip
    write_wav(OUT / "effects.wav", fx, 2)


def soundtrack(shots):
    """renders/audio/soundtrack.wav, mastered with one fixed gain and a limiter."""
    if any(not (sounds.DIR / f"{n}.wav").exists() for n in sounds.EFFECTS):
        sounds.build()
    stems(shots)
    room = "aecho=0.9:0.9:31|47|71:0.22|0.16|0.1"   # a little space, so the synths are less dry than the voice
    ffmpeg("-i", OUT / "voice.wav", "-i", OUT / "music.wav", "-i", OUT / "effects.wav", "-filter_complex",
           f"[0]pan=stereo|c0=c0|c1=c0[v];[1]{room}[m];[2]{room}[e];"
           "[v][m][e]amix=3:normalize=0:duration=first", "-c:a", "pcm_f32le", OUT / "premaster.wav")
    gain, out = LUFS - loudness(OUT / "premaster.wav")[0], OUT / "soundtrack.wav"
    for _ in range(3):   # the limiter takes a little loudness back, so correct for it
        ffmpeg("-i", OUT / "premaster.wav", "-af", f"volume={gain}dB,aresample=192000,"
               "alimiter=limit=-2.5dB:attack=3:release=60:level=disabled,aresample=48000,"
               f"afade=out:st={shots[-1]['end'] - 0.5}:d=0.5", "-c:a", "pcm_s16le", out)
        gain += LUFS - loudness(out)[0]
    return out


def mix(video, shots, out):
    audio = soundtrack(load()[0])
    _, start, end = load(shots)
    length = end - start
    captions.write(shots, OUT / "captions.ass")
    if video:
        have = float(json.loads(subprocess.run(
            ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "json", str(video)],
            capture_output=True, text=True, check=True).stdout)["format"]["duration"])
        if have < length - 0.1:
            print(f"warning: {video} is {have:.2f}s but the shots last {length:.2f}s; holding its last frame")
        source = ["-i", Path(video).resolve()]
    else:
        source = ["-f", "lavfi", "-i", f"color=0x6f8fa8:s=1080x1920:r={FPS}"]
    out = Path(out).resolve()
    out.parent.mkdir(parents=True, exist_ok=True)
    # run inside OUT so the ass filter gets a bare file name: C: would need escaping
    ffmpeg(*source, "-ss", f"{start:.3f}", "-i", audio, "-filter_complex",
           "[0:v]scale=1080:1920:force_original_aspect_ratio=increase:flags=lanczos,crop=1080:1920,setsar=1,"
           f"fps={FPS},tpad=stop=-1:stop_mode=clone,ass=captions.ass[v]",
           "-map", "[v]", "-map", "1:a", "-frames:v", round(length * FPS), "-t", f"{length:.3f}",
           "-c:v", "libx264", "-threads", "4", "-preset", "medium", "-crf", "18", "-pix_fmt", "yuv420p",
           "-c:a", "aac", "-b:a", "192k", "-ar", SR, "-movflags", "+faststart", out, cwd=OUT)
    lufs, peak = loudness(out)
    print(f"{out}  {length:.2f}s  {lufs} LUFS  true peak {peak} dB")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("video", nargs="?")
    ap.add_argument("--shots", help="A-B; default all")
    ap.add_argument("-o", "--out", default=OUT / "mix.mp4")
    a = ap.parse_args()
    mix(a.video, a.shots, a.out)
