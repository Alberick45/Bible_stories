"""Makes the downloadable narration packs for French, Spanish and Brazilian Portuguese with Kokoro-82M.

Needs: pip install kokoro-onnx; ffmpeg on the PATH; kokoro.onnx and voices.bin (kokoro-onnx "model-files-v1.0" release)
in <models>. Run from the repo root:
    python tools/voice_packs.py <models> <work>
Writes <work>/voices-<lang>.zip (attach these to the GitHub release "voices-v1") and godot/data/voicepacks.json,
which the game uses to check what it downloads. Recordings already in <work>/<lang>/ are not made again, so a stopped
run can simply be started again.
"""
import hashlib, json, os, subprocess, sys, time, zipfile
from multiprocessing import Pool

VOICES = {  # language: (woman, man, espeak code). French has only one Kokoro voice.
    "fr": ("ff_siwis", "ff_siwis", "fr-fr"),
    "es": ("ef_dora", "em_alex", "es"),
    "pt": ("pf_dora", "pm_alex", "pt-br"),
}
K = None


def jobs(work):
    story = json.load(open("godot/data/story.json", encoding="utf-8"))
    for lang, (woman, man, code) in VOICES.items():
        said = json.load(open(f"godot/data/lang/{lang}.json", encoding="utf-8"))
        os.makedirs(os.path.join(work, lang), exist_ok=True)
        seen = set()
        for chapter in story["order"]:
            for b in story["chapters"].get(chapter, []):
                if b["type"] != "narrative" or b["text"] not in said or b["file"] in seen:
                    continue
                seen.add(b["file"])
                # the English voice of the speaker says whether a woman or a man reads it
                voice = woman if b.get("voice", "af_")[1] == "f" else man
                yield {"path": os.path.join(work, lang, os.path.splitext(b["file"])[0] + ".ogg"), "text": said[b["text"]],
                       "voice": voice, "speed": b.get("speed", 1), "code": code}


def start(models):
    global K
    import onnxruntime as ort
    from kokoro_onnx import Kokoro
    options = ort.SessionOptions()
    options.intra_op_num_threads = 2
    session = ort.InferenceSession(models + "/kokoro.onnx", options, providers=["CPUExecutionProvider"])
    K = Kokoro.from_session(session, models + "/voices.bin")


def make(job):
    path = job["path"]
    if os.path.exists(path):
        return ""
    try:
        audio, rate = K.create(job["text"], voice=job["voice"], speed=job["speed"], lang=job["code"])
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "f32le", "-ar", str(rate), "-ac", "1", "-i", "-",
                        "-c:a", "libvorbis", "-q:a", "3", "-f", "ogg", path + ".part"],
                       input=audio.astype("float32").tobytes(), check=True)
        os.replace(path + ".part", path)
        return ""
    except Exception as e:  # report and carry on: one bad line must not stop thousands
        return f"{path}: {str(e)[:150]}"


def main():
    models, work = sys.argv[1:3]
    todo = list(jobs(work))
    began, bad = time.time(), 0
    with Pool(max(1, (os.cpu_count() or 2) // 2), start, (models,)) as pool:
        for n, error in enumerate(pool.imap_unordered(make, todo), 1):
            if error:
                bad += 1
                print("FAILED", error, flush=True)
            if n % 250 == 0 or n == len(todo):
                print(f"{n}/{len(todo)} after {(time.time() - began) / 60:.0f} min, failed {bad}", flush=True)
    manifest = {}
    for lang in VOICES:
        pack = os.path.join(work, f"voices-{lang}.zip")
        wanted = [j["path"] for j in todo if os.path.basename(os.path.dirname(j["path"])) == lang]
        with zipfile.ZipFile(pack, "w", zipfile.ZIP_STORED) as z:  # ogg does not shrink further
            for path in sorted(wanted):
                if os.path.exists(path):
                    z.write(path, os.path.basename(path))
        digest = hashlib.sha256()
        with open(pack, "rb") as f:
            for block in iter(lambda: f.read(1 << 20), b""):
                digest.update(block)
        manifest[lang] = {"size": os.path.getsize(pack), "sha256": digest.hexdigest()}
        print(lang, f"{manifest[lang]['size'] / 1e6:.0f} MB", flush=True)
    with open("godot/data/voicepacks.json", "w", encoding="utf-8", newline="\n") as f:
        json.dump(manifest, f, indent=1)
        f.write("\n")


if __name__ == "__main__":
    main()
