# ElevenLabs-Stimmen (gesichert)

Automatisch gesichert von `tools/elevenlabs_voices.py stimmen`. Damit kann man die Stimmen
auf einem anderen Account nachbauen (Voice Design: Beschreibung einfügen).

## Spieler(Guesthouse
- voice_id: `8VtXgmiX3boSyZjQvsTX`
- Art: generated
- Merkmale: {"language": "en"}
- Einstellungen: {"stability": 0.5, "use_speaker_boost": true, "similarity_boost": 0.75, "style": 0.0, "speed": 1.0}
- Beschreibung:

```
Young adult in their early 20s, slightly bright voice. Telling a true story about a night they barely survived. Quiet, personal and tense, sometimes a little shaky, as if the memory still scares them. Natural and close to the mic, not a polished audiobook narrator.
```

## Sarp (Guesthouse)
- voice_id: `go0uLgQhb2vymcgvcYvx`
- Art: generated
- Merkmale: {"language": "en"}
- Einstellungen: {"stability": 0.5, "use_speaker_boost": true, "similarity_boost": 0.75, "style": 0.0, "speed": 1.0}
- Beschreibung:

```
Real man in his 40s talking face to face through a car window, not a narrator. Conversational, natural and full of energy, with sudden shifts: friendly and eager one moment, then tense and intense the next. Something is wrong with him: his voice is slightly unstable, with a rough gravelly edge, wet heavy breaths, small cracks and an occasional deep, strained growl underneath, as if something inside him is trying to break out. Restless and unpredictable, a bit too excited, unsettling and dangerou
```
(ElevenLabs schneidet die Beschreibung hier ab. Sinngemäß endet sie mit „…unsettling and dangerous.“)

## Für einen anderen Account
- Modell für die Sätze: **Eleven v3** (nur damit gehen die Emotions-Tags wie `[whispers]`).
- Stimme nachbauen: Voice Design → Beschreibung oben einfügen → Vorschau wählen, die am besten passt.
- Einstellungen wie oben (Stability 0.5 = „Natural“).
- Sarp als Monster (`sarp2_*`): dieselbe Sarp-Stimme, danach im Programm tiefer gesetzt
  (ffmpeg `asetrate=44100*0.88,aresample=44100,atempo=1.1364`).
- Alle Sätze mit Tags stehen in `tools/elevenlabs_voices.py` (SARP und ERZAEHLER).


## Zweitaccount (ab 29.11.2026)
- Stimme „Erzähler“, voice_id `s6iIXZmfkgcA2brlLSCG`, per Voice Design aus der Spieler-Beschreibung oben nachgebaut.
- Damit erzeugt: die 16 Spieler-Sätze `k2_he_heard` … `k3_coming_out_duo`. (`k2_hurt` wird im Spiel nicht benutzt, nicht erzeugt.)
- Stimme „Ms Wagner“, voice_id `gv7HdUFvBtLRCDwq5K6G` (30 Sätze `mrs_*`), „MR Wagner“, voice_id `hdmeKGRPwTFWVMVfpLHR` (34 Sätze `mr_*`).
  Prompts (Voice Design):

```
Mrs. Wagner: Real woman in her mid 40s from the rural American countryside, speaking softly to a guest at her front door at night, not a narrator. Warm, slow and very polite, always sounding like she is smiling, but a little too sweet and too calm, as if every word is rehearsed. Slightly breathy, gentle mid-low voice with a faint tremble she hides well. Pleasant on the surface, quietly unsettling underneath. Natural and close to the mic.
```
```
Mr. Wagner: Real man around 50 from the rural American countryside, worn out and exhausted, not a narrator. Deep, low and slightly hoarse voice, speaks quietly in short sentences and often hesitates before he talks. Sounds like he hasn't slept in weeks and is afraid of being overheard. Serious, tired and tense, sometimes urgent but never shouting for long. Natural, rough and close to the mic.
```
- Leise nachgeregelt: mrs_07 +5 dB, mrs_22 +5 dB, mrs_23 +13 dB (ElevenLabs hat „quiet“ zu wörtlich genommen).
