from threading import Thread
from queue import Queue
import pyttsx3
import wave
from json import load, loads
from os import name, system, path, remove
from vosk import Model, SetLogLevel, KaldiRecognizer
from speech_recognition import Recognizer, Microphone
from random import choice
from tools.jokes import joke

with open("data.json", "r") as file:
    data = load(file)

cmd = "cls" if name == "nt" else "clear"

def clear(): pass  # for shuting up vs code
exec(f"def clear(): system('{cmd}')")

_original_del = None
_safe_del = None

def lite_works():
    global _original_del, _safe_del, clear
    _original_del = Model.__del__
    def _safe_del(self):
        if hasattr(self, "_handle"):
            _original_del(self)
    Model.__del__ = _safe_del

class System:
    def __tts_start(self):
        """Start the TTS worker thread (non-blocking)."""
        if not self.data["init-push"]:
            self._tts_worker_thread = Thread(
                target=self.__tts_worker, daemon=True
            )
            self._tts_worker_thread.start()

    def __tts_worker(self):
        """All pyttsx3 calls happen ONLY inside this thread."""
        try:
            self._run = pyttsx3.init()
            self._run.setProperty("rate", self.data["speech-rate"])
            self._run.setProperty("volume", self.data["speech-volume"])
        except Exception as e:
            print(f"TTS init error: {e}")
            while True:
                self._tts_queue.get()
                self._tts_queue.task_done()

        while True:
            text = self._tts_queue.get()
            if text is None:
                self._tts_queue.task_done()
                break
            try:
                self._run.say(text)
                self._run.runAndWait()
            except Exception as e:
                print(f"TTS speak error: {e}")
            finally:
                self._tts_queue.task_done()

    def __vosk_start(self):
        SetLogLevel(-1)
        self._model = Model(path.abspath(self.data["model"]))

    def __init__(self):
        self.data = data
        self._tts_queue = Queue()

        t2 = Thread(target=lite_works, daemon=True)
        t2.start()
        t2.join()

        t3 = Thread(target=self.__vosk_start, daemon=True)
        t3.start()
        self.__tts_start()

        t3.join()

    def hear(self):
        r = Recognizer()
        print("recording...")
        with Microphone() as source:
            audio = r.listen(source)
        with open("audio_user.wav", "wb") as wav_get:
            wav_get.write(audio.get_wav_data())
        wf = wave.open(path.abspath("audio_user.wav"), "rb")
        rec = KaldiRecognizer(self._model, wf.getframerate())
        result_text = []
        while True:
            data = wf.readframes(4000)
            if len(data) == 0:
                break
            if rec.AcceptWaveform(data):
                result = loads(rec.Result())
                result_text.append(result.get("text", ""))
        final_result = loads(rec.FinalResult())
        result_text.append(final_result.get("text", ""))
        full_transcript = " ".join(result_text).strip()
        try:
            remove(path.abspath("audio_user.wav"))
        except PermissionError:
            pass
        if full_transcript.replace(" ", "") == "":
            print("...")
        else:
            print(full_transcript)
        return full_transcript

    def speak(self, text):
        print(text)
        if self.data["init-push"] == False:
            self._tts_queue.put(text)
            self._tts_queue.join()
        else:
            pyttsx3.speak(text)