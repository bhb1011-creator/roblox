"""Sprachaufnahmen mit ElevenLabs erzeugen (Modell Eleven v3, mit Emotions-Tags).

Der Schlüssel steht in .elevenlabs_key im Projektordner (nicht auf GitHub).

  python3 tools/elevenlabs_voices.py liste                # Guthaben und Stimmen anzeigen (kostet nichts)
  python3 tools/elevenlabs_voices.py stimmen              # eigene Stimmen auflisten und sichern (docs/stimmen_elevenlabs.md)
  python3 tools/elevenlabs_voices.py sarp <voice_id>      # alle Sarp-Sätze erzeugen
  python3 tools/elevenlabs_voices.py erzaehler <voice_id> # alle Erzähler-/Spieler-Sätze erzeugen
  python3 tools/elevenlabs_voices.py sarp <voice_id> sarp_01_evening sarp2_stay   # nur einzelne
  python3 tools/elevenlabs_voices.py erzaehler <voice_id> --fehlende              # nur die, die noch fehlen

Ergebnis: assets/voice/raw_v3/<name>.mp3 (so wie von ElevenLabs) und assets/voice/v3/<name>.ogg.
Sarp als Monster (sarp2_*) wird danach etwas tiefer gesetzt.
"""
import json, os, subprocess, sys, time, urllib.request, urllib.error

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..")
KEY_FILE = os.path.join(ROOT, ".elevenlabs_key")
RAW = os.path.join(ROOT, "assets", "voice", "raw_v3")
OUT = os.path.join(ROOT, "assets", "voice", "v3")
DOC = os.path.join(ROOT, "docs", "stimmen_elevenlabs.md")
API = "https://api.elevenlabs.io"
MODEL = "eleven_v3"

SARP = [
    ("sarp_01_evening", "[calm, friendly] Evening."),
    ("sarp_02_shouldnt_stop", "[quiet, serious] You shouldn't stop here. [pause] Not on this road."),
    ("sarp_03_the_wagners", "[thoughtful, slow] The Wagners..."),
    ("sarp_04_told_me", "[calm, faint smile] Yes. They told me you would come."),
    ("sarp_05_im_sarp", "[friendly, calm] I'm Sarp. I live close to them."),
    ("sarp_06_who_am_i", "[slightly amused, slow] Who am I?"),
    ("sarp_07_my_name", "[calm, friendly] My name is Sarp. I'm a neighbor of the Wagners."),
    ("sarp_08_waiting_solo", "[quiet, a little too warm] I've been waiting for you."),
    ("sarp_08_waiting_duo", "[quiet, a little too warm] I've been waiting for you two."),
    ("sarp_09_campsite_solo", "[curious, calm] You're the one from the campsite, aren't you?"),
    ("sarp_09_campsite_duo", "[curious, calm] You're the two from the campsite, aren't you?"),
    ("sarp_10_small_place", "[casual, slight smile] Small place. Word gets around."),
    ("sarp_11_watched_you", "[calm, matter-of-fact] I know. I watched you pack up your tent this afternoon."),
    ("sarp_12_house_up_path", "[warm, inviting] The house is just up that path. The beds are made. There's warm food."),
    ("sarp_13_come", "[calm, gentle] Come. I'll take you."),
    ("sarp_14_no_road", "[flat, quiet] There is no road to the house."),
    ("sarp_15_ill_be_waiting", "[calm, faint smile] But go ahead. [pause] I'll be waiting."),
    ("sarp_16_long_way", "[calm, knowing] You took the long way."),
    ("sarp_17_stay_close", "[serious, quiet] Good. Stay close. [pause] And don't look into the trees."),
    ("sarp_18_leave_you", "[calm, quiet] This is where I leave you."),
    ("sarp_19_sleep_well", "[friendly, then serious] Sleep well. [pause] And lock your door."),
    # Sarp als Monster (Kapitel 2 und 3)
    ("sarp2_whisper_here", "[whispers, menacing] I know you're here."),
    ("sarp2_whisper_heart", "[whispers, slow] I can hear your heart."),
    ("sarp2_whisper_come_out", "[whispers, teasing] Come out... [pause] come out..."),
    ("sarp2_whisper_cant_hide", "[whispers, cold] You can't hide from me."),
    ("sarp2_not_yet", "[low, raspy] ...Not yet. [pause] Soon."),
    ("sarp2_who_opened", "[angry, low] Who opened my door?"),
    ("sarp2_smell_you", "[sniffs] [low, menacing] I smell you."),
    ("sarp2_little_thieves", "[low, mocking] Little thieves..."),
    ("sarp2_opened_my_door", "[low, cold] You opened my door."),
    ("sarp2_nobody_leaves", "[low, menacing] Nobody leaves this house."),
    ("sarp2_stay", "[low growl] Stay."),
]

ERZAEHLER = [
    ("erzaehler_01", "[quiet, tired] October 14th. [pause] 11:52 PM."),
    ("erzaehler_02", "[calm, a little tired] The camping trip was over. One more night with a host family, the Wagners. [sighs softly] Then I could finally go home."),
    ("erzaehler_03", "[calm, a little tired] The camping trip was over. One more night with a host family, the Wagners. [sighs softly] Then we could finally go home."),
    ("erzaehler_04", "[thoughtful, slightly uneasy] Mrs. Wagner's directions were strange. Take the old forest road. Don't stop. [quieter] No matter what you see."),
    ("erzaehler_05", "[growing uneasy] Then the radio lost its signal. And the navigation lost the road. [pause] I had to stop."),
    ("erzaehler_06", "[growing uneasy] Then the radio lost its signal. And the navigation lost the road. [pause] We had to stop."),
    ("erzaehler_07", "[tense, quiet] That's when I saw him. A man, walking out of the forest. [slower] Straight towards me."),
    ("erzaehler_08", "[tense, quiet] That's when we saw him. A man, walking out of the forest. [slower] Straight towards us."),
    ("erzaehler_09", "[uneasy] I drove on. In the mirror, he just stood there. [quieter] Watching me go."),
    ("erzaehler_10", "[uneasy] We drove on. In the mirror, he just stood there. [quieter] Watching us go."),
    ("erzaehler_11", "[confused, uneasy] The road turned all the way around, back through the forest. [quietly] As if it didn't want to let me leave."),
    ("erzaehler_12", "[confused, uneasy] The road turned all the way around, back through the forest. [quietly] As if it didn't want to let us leave."),
    ("erzaehler_13", "[tense, quiet] The house was dark. Not a single light. Nobody was waiting for me. [pause] [whispers] Nobody but him."),
    ("erzaehler_14", "[tense, quiet] The house was dark. Not a single light. Nobody was waiting for us. [pause] [whispers] Nobody but him."),
    ("erzaehler_15", "[slightly out of breath] He walked fast. He never once looked back."),
    ("erzaehler_16", "[nervous, quiet] Something moved between the trees. Something that kept pace with me."),
    ("erzaehler_17", "[nervous, quiet] Something moved between the trees. Something that kept pace with us."),
    ("erzaehler_18", "[quiet, uneasy] The path climbed up the hill. With every step, the forest got quieter."),
    ("erzaehler_19", "[tense, quiet] The house was dark. Not a single light. [pause] And I never heard him walk away."),
    ("erzaehler_20", "[tense, quiet] The house was dark. Not a single light. [pause] And we never heard him walk away."),
    ("erzaehler_21", "[unsure, polite] I'm looking for the Wagners' house."),
    ("erzaehler_22", "[unsure, polite] We're looking for the Wagners' house."),
    ("erzaehler_23", "[cautious] Who are you?"),
    ("erzaehler_24", "[suspicious] How do you know that?"),
    ("erzaehler_25", "[hesitant] ...Yes."),
    ("erzaehler_26", "[firm, a little nervous] I'll drive there myself."),
    ("erzaehler_27", "[firm, a little nervous] We'll drive there ourselves."),
    ("erzaehler_28", "[hesitant, giving in] ...Okay. Show me the way."),
    ("erzaehler_29", "[hesitant, giving in] ...Okay. Show us the way."),
    ("k2_got_chemicals", "[quiet, focused] Chemicals. This should do it."),
    ("k2_got_powder", "[careful, quiet] Black powder. Careful with that."),
    ("k2_carry_one", "[strained] My hands are full. The other one has to carry that."),
    ("k2_lit", "[urgent, scared] It is lit. Hide! Now!"),
    ("k2_candle_lost", "[scared, quiet] My candle... [pause] it's gone. I can barely see anything."),
    ("k2_he_heard", "[panicked whisper] He heard that. He's coming up here!"),
    ("k2_after_search", "[shaky, relieved] He's gone. [pause] Red candles... somebody lit a path. Downstairs."),
    ("k2_take_key", "[whispers, tense] The key. Now follow the candles. And keep quiet."),
    ("k2_sneak_hint", "[whispers] If I walk slowly, he won't hear me."),
    ("k2_shelf_locked", "[quiet, thinking] There's a keyhole behind this shelf. I need the key from the safe."),
    ("k2_shelf_open", "[relieved, quiet] It fits. There's a passage behind the shelf."),
    ("k2_hurt", "[scared, shouting] Get away from me!"),
    ("k3_tunnel", "[urgent, shouting] The tunnel! Go! Now!"),
    ("k3_cabin_light", "[out of breath, hopeful] A cabin... [pause] There's light inside!"),
    ("k3_sarps_cabin", "[slowly realizing, scared] Wait... that jacket. The name on the mailbox... [pause] This is Sarp's cabin."),
    ("k3_phone_solo", "[urgent] There's a phone. I have to call the police!"),
    ("k3_phone_duo", "[urgent] There's a phone. We have to call the police!"),
    ("k3_call_01_solo", "[panicked, breathless] Please, you have to help me! I'm in a cabin by the old forest road. Something is hunting me!"),
    ("k3_call_01_duo", "[panicked, breathless] Please, you have to help us! We're in a cabin by the old forest road. Something is hunting us!"),
    ("k3_call_02", "[shaky, quiet] Please... hurry."),
    ("k3_coming_out_solo", "[relieved, calling out] I'm here! I'm coming out!"),
    ("k3_coming_out_duo", "[relieved, calling out] We're here! We're coming out!"),
]

MRS_WAGNER = [
    ("mrs_01", "[warm, a little too sweet] Oh... There you are."),
    ("mrs_02", "[soft, smiling] We were starting to think you got lost."),
    ("mrs_03", "[gentle, slightly odd] Late? No... You're right on time."),
    ("mrs_04", "[calm, smiling] The power goes out a lot up here. We're used to the dark."),
    ("mrs_05", "[curious, sweet] You met Sarp on the way, didn't you?"),
    ("mrs_06", "[warm, knowing] He always finds our guests first."),
    ("mrs_07", "[quiet, warning] ...Richard."),
    ("mrs_08", "[sweet, calm] A good neighbor. He takes care of things."),
    ("mrs_09", "[sharp but quiet] Richard."),
    ("mrs_10", "[inviting, soft] Come in. Don't let the cold in."),
    ("mrs_11", "[gentle] The children are already asleep. You'll see them at breakfast."),
    ("mrs_12_solo", "[kind] Here. Take this candle."),
    ("mrs_12_duo", "[kind] Here. Take these candles."),
    ("mrs_13", "[softly, slightly ominous] The house gets very dark at night."),
    ("mrs_14", "[sweet, smiling] Good night. Sleep well."),
    ("mrs_15", "[mildly surprised, sweet] Oh. You're awake."),
    ("mrs_16", "[innocent, calm] Scream? I didn't hear anything."),
    ("mrs_17", "[cheerful, a little odd] Time for dinner, of course."),
    ("mrs_18", "[warm] Come downstairs. Dinner is ready."),
    ("mrs_19", "[quiet] Richard is waiting."),
    ("mrs_20", "[warm, eager] Sit, sit. You must be starving."),
    ("mrs_21", "[proud, sweet] Sarp sends them to us. He always does."),
    ("mrs_22", "[slow, puzzled smile] ...Are they?"),
    ("mrs_23", "[quiet, tense] ...He's early."),
    ("mrs_24", "[soft, insistent] Please. Come inside."),
    ("mrs_25", "[sweet but cold] You're not leaving, dear."),
    ("mrs_26", "[sweet, threatening] Where do you think you're going?"),
    ("mrs_27", "[cold, calm] Dinner isn't over."),
    ("mrs_28", "[whispers, sweet] Dinner is getting cold, dear..."),
    ("mrs_29", "[whispers, searching] Where did you go?"),
]

MR_WAGNER = [
    ("mr_01", "[low, tense] He shouldn't have."),
    ("mr_02", "[tired, quiet] ...Welcome. You must be tired."),
    ("mr_03", "[flat, serious] Yes. He is."),
    ("mr_04", "[quiet, tired] Your room is upstairs. Second door on the left."),
    ("mr_05", "[serious, low] Not the first one."),
    ("mr_06", "[quiet, hesitant] And whatever you hear tonight..."),
    ("mr_07", "[low, tired] ...it's just the house."),
    ("mr_08", "[tired, flat] We don't get many guests anymore."),
    ("mr_09", "[firm, low] Margaret. Not now."),
    ("mr_10", "[quiet, serious] Because that's when it's safe."),
    ("mr_11", "[urgent, tense] Hide. Now!"),
    ("mr_12", "[urgent whisper] And whatever you hear... don't make a sound."),
    ("mr_13", "[relieved, out of breath] It's safe. He's gone... for now."),
    ("mr_14", "[urgent, quiet] Listen to me. There's an axe in the cellar."),
    ("mr_15", "[urgent, serious] Take it upstairs. Break open the first door. The one we nailed shut."),
    ("mr_16", "[low, grim] The reason you are here."),
    ("mr_17", "[tired, determined] Because I'm the only one left who still fights him."),
    ("mr_18", "[whispers, urgent] Hurry. Before Margaret comes back."),
    ("mr_19", "[relieved, tired] You made it in. Good."),
    ("mr_20", "[tired, firm] Don't ask me what this room is. Not tonight."),
    ("mr_21", "[serious, quiet] That safe holds a key. It opens the way out of this house."),
    ("mr_22", "[determined] Only Margaret knows the combination. So we open it another way."),
    ("mr_23", "[serious] Somewhere in this house there are chemicals. And black powder."),
    ("mr_24", "[firm] Find both. Bring them to this desk."),
    ("mr_25", "[quiet, regretful] Because somebody should have done this a long time ago."),
    ("mr_26", "[low, guarded] That is not your story. Not yet."),
    ("mr_27", "[quiet, kind] Take this. It's the only light I can give you."),
    ("mr_28", "[serious, warning] And stay away from my family. They won't let you leave anymore."),
    ("mr_29", "[urgent, low] They will hurt you. Go. I'll wait here."),
    ("mr_30", "[urgent] There are two of you. Split up. It's faster."),
    ("mr_31", "[tense, approving] Good. Now the other one."),
    ("mr_32", "[focused] That's everything. Put it together, here on the desk."),
    ("mr_33", "[focused, tense] Now put it on the safe door."),
    ("mr_34", "[urgent, serious] Good. I will keep the others away. Light the fuse when I am gone, then hide."),
]


def key():
    if not os.path.exists(KEY_FILE):
        raise SystemExit("Datei .elevenlabs_key fehlt.")
    # die letzte nicht leere Zeile gilt (darüber darf ein alter Schlüssel stehen)
    lines = [line.strip() for line in open(KEY_FILE, encoding="utf-8").read().splitlines() if line.strip()]
    if not lines:
        raise SystemExit("Datei .elevenlabs_key ist leer.")
    return lines[-1]


def request(method, path, body=None, raw=False):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(API + path, data=data, method=method)
    req.add_header("xi-api-key", key())
    if data is not None:
        req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(req, timeout=180) as response:
            payload = response.read()
    except urllib.error.HTTPError as error:
        detail = error.read().decode(errors="replace")[:400]
        raise SystemExit(f"ElevenLabs-Fehler {error.code}: {detail}")
    return payload if raw else json.loads(payload)


def voices():
    """Eigene Stimmen auflisten und ihre Beschreibung sichern (für einen anderen Account)"""
    result = request("GET", "/v1/voices")
    lines = ["# ElevenLabs-Stimmen (gesichert)", "",
             "Automatisch gesichert von `tools/elevenlabs_voices.py stimmen`. Damit kann man die Stimmen",
             "auf einem anderen Account nachbauen (Voice Design: Beschreibung einfügen).", ""]
    own = []
    for voice in result.get("voices", []):
        if voice.get("category") in ("premade",):
            continue
        own.append(voice)
        try:
            settings = request("GET", f"/v1/voices/{voice['voice_id']}/settings")
        except SystemExit as problem:
            settings = {"fehler": str(problem)}
        lines += [
            f"## {voice.get('name')}",
            f"- voice_id: `{voice.get('voice_id')}`",
            f"- Art: {voice.get('category')}",
            f"- Merkmale: {json.dumps(voice.get('labels') or {}, ensure_ascii=False)}",
            f"- Einstellungen: {json.dumps(settings, ensure_ascii=False)}",
            "- Beschreibung:", "", "```", (voice.get("description") or "(keine)").strip(), "```", "",
        ]
    open(DOC, "w", encoding="utf-8").write("\n".join(lines) + "\n")
    for voice in own:
        print(f"{voice.get('voice_id')}  {voice.get('category'):10}  {voice.get('name')}")
    print(f"gesichert: {os.path.relpath(DOC, ROOT)} ({len(own)} eigene Stimmen)")


def generate(table, voice_id, only):
    os.makedirs(RAW, exist_ok=True)
    os.makedirs(OUT, exist_ok=True)
    chars = 0
    missing_only = "--fehlende" in only
    only = {name for name in only if name != "--fehlende"}
    for name, text in table:
        if only and name not in only:
            continue
        if missing_only and os.path.exists(os.path.join(OUT, name + ".ogg")):
            continue
        mp3 = os.path.join(RAW, name + ".mp3")
        audio = request("POST", f"/v1/text-to-speech/{voice_id}?output_format=mp3_44100_128",
                        {"text": text, "model_id": MODEL, "voice_settings": {"stability": 0.5}}, raw=True)
        open(mp3, "wb").write(audio)
        chars += len(text)
        # Monster-Sarp etwas tiefer (gleiche Länge)
        effect = ["-af", "asetrate=44100*0.88,aresample=44100,atempo=1.1364"] if name.startswith("sarp2_") else []
        ogg = os.path.join(OUT, name + ".ogg")
        subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", mp3, *effect, "-ac", "2", "-c:a", "vorbis", "-strict", "-2", ogg], check=True)
        length = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", ogg],
                                      capture_output=True, text=True).stdout or 0)
        print(f"{name}  {length:.2f}s")
        time.sleep(0.3)
    print(f"fertig, {chars} Zeichen")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    command = sys.argv[1]
    if command == "stimmen":
        voices()
    elif command == "liste":
        # nur anzeigen (kostet nichts, überschreibt nichts): Guthaben und eigene Stimmen
        sub = request("GET", "/v1/user/subscription")
        print(f"Guthaben: {sub.get('character_count')} von {sub.get('character_limit')} verbraucht")
        for voice in request("GET", "/v1/voices").get("voices", []):
            if voice.get("category") != "premade":
                print(f"{voice.get('voice_id')}  {voice.get('category'):10}  {voice.get('name')}")
    elif command in ("sarp", "erzaehler", "mrs", "mr"):
        if len(sys.argv) < 3:
            raise SystemExit("voice_id fehlt (siehe: liste)")
        table = {"sarp": SARP, "erzaehler": ERZAEHLER, "mrs": MRS_WAGNER, "mr": MR_WAGNER}[command]
        generate(table, sys.argv[2], set(sys.argv[3:]))
    else:
        raise SystemExit(__doc__)
