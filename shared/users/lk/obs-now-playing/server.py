"""Now-playing server for the OBS overlay.

Polls MPRIS via playerctl (the same source the DMS media widget uses), picks the
player worth showing and pushes its state to the overlay over Server-Sent Events.

Endpoints:
  /            overlay page (web/index.html)
  /events      SSE stream of state JSON
  /state       current state JSON
  /art         current cover art, same-origin so the page can read its colours
  /fonts/text  /fonts/icons   bundled variable fonts
"""

import json
import mimetypes
import os
import subprocess
import threading
import time
import urllib.parse
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HOST = os.environ.get("NP_HOST", "127.0.0.1")
PORT = int(os.environ.get("NP_PORT", "8765"))
WEB_DIR = os.environ.get("NP_WEB_DIR", os.path.join(os.path.dirname(__file__), "web"))
PLAYERCTL = os.environ.get("NP_PLAYERCTL", "playerctl")
IGNORE = {p.strip() for p in os.environ.get("NP_IGNORE", "").split(",") if p.strip()}
FONTS = {
    "text": os.environ.get("NP_FONT_TEXT"),
    "icons": os.environ.get("NP_FONT_ICONS"),
}
POLL = 0.5

SEP = "\x1f"
FIELDS = [
    ("player", "{{playerName}}"),
    ("status", "{{status}}"),
    ("title", "{{xesam:title}}"),
    ("artist", "{{artist}}"),
    ("album", "{{xesam:album}}"),
    ("artUrl", "{{mpris:artUrl}}"),
    ("length", "{{mpris:length}}"),
    ("position", "{{position}}"),
]
FORMAT = SEP.join(f for _, f in FIELDS)


def read_players():
    try:
        out = subprocess.run(
            [PLAYERCTL, "-a", "metadata", "--format", FORMAT],
            capture_output=True, text=True, timeout=3,
        ).stdout
    except (OSError, subprocess.TimeoutExpired):
        return []
    players = []
    for line in out.splitlines():
        parts = line.split(SEP)
        if len(parts) != len(FIELDS):
            continue
        p = dict(zip((k for k, _ in FIELDS), parts))
        if p["player"].split(".")[0] in IGNORE or not p["title"]:
            continue
        for k in ("length", "position"):
            try:
                p[k] = int(p[k]) / 1e6  # µs -> s
            except ValueError:
                p[k] = 0
        players.append(p)
    return players


class State:
    def __init__(self):
        self.cond = threading.Condition()
        self.current = {"active": False}
        self.version = 0
        self.art_url = ""
        self.last_player = None

    def pick(self, players):
        playing = [p for p in players if p["status"] == "Playing"]
        if playing:
            # stay on the player we already show if it is still playing
            for p in playing:
                if p["player"] == self.last_player:
                    return p
            return playing[0]
        for p in players:
            if p["player"] == self.last_player:
                return p
        return players[0] if players else None

    def update(self):
        p = self.pick(read_players())
        if p is None:
            new = {"active": False}
        else:
            self.last_player = p["player"]
            art = p["artUrl"]
            new = {
                "active": True,
                "player": p["player"].split(".")[0],
                "status": p["status"],
                "title": p["title"],
                "artist": p["artist"],
                "album": p["album"],
                "length": p["length"],
                "position": p["position"],
                # cache-buster so the page refetches when the cover changes
                "art": "/art?v=" + urllib.parse.quote(art, safe="") if art else "",
            }
            self.art_url = art
        # don't wake clients for position ticks alone; they interpolate

        def key(s):
            return {k: v for k, v in s.items() if k != "position"}
        old = self.current
        drift = abs(new.get("position", 0) - self.expected_position(old)) > 1.5
        if key(new) != key(old) or drift:
            new["sentAt"] = time.time()
            with self.cond:
                self.current = new
                self.version += 1
                self.cond.notify_all()

    @staticmethod
    def expected_position(s):
        if not s.get("active"):
            return 0
        pos = s.get("position", 0)
        if s.get("status") == "Playing":
            pos += time.time() - s.get("sentAt", time.time())
        return pos

    def loop(self):
        while True:
            self.update()
            time.sleep(POLL)


STATE = State()
ART_CACHE = {"url": None, "data": None, "type": None}


def load_art(url):
    if ART_CACHE["url"] == url:
        return ART_CACHE["data"], ART_CACHE["type"]
    data, ctype = None, None
    if url.startswith("file://"):
        path = urllib.parse.unquote(urllib.parse.urlparse(url).path)
        try:
            with open(path, "rb") as f:
                data = f.read()
            ctype = mimetypes.guess_type(path)[0] or "image/jpeg"
        except OSError:
            pass
    elif url.startswith(("http://", "https://")):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "obs-now-playing"})
            with urllib.request.urlopen(req, timeout=5) as r:
                data = r.read()
                ctype = r.headers.get_content_type()
        except OSError:
            pass
    ART_CACHE.update(url=url, data=data, type=ctype)
    return data, ctype


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def send_bytes(self, data, ctype, cache="no-store"):
        self.send_response(200)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", cache)
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        path = urllib.parse.urlparse(self.path).path
        if path in ("/", "/index.html"):
            with open(os.path.join(WEB_DIR, "index.html"), "rb") as f:
                self.send_bytes(f.read(), "text/html; charset=utf-8")
        elif path == "/state":
            self.send_bytes(json.dumps(STATE.current).encode(), "application/json")
        elif path == "/art":
            data, ctype = load_art(STATE.art_url) if STATE.art_url else (None, None)
            if data:
                self.send_bytes(data, ctype, cache="max-age=3600")
            else:
                self.send_error(404)
        elif path.startswith("/fonts/"):
            font = FONTS.get(path.rsplit("/", 1)[-1])
            if font and os.path.exists(font):
                with open(font, "rb") as f:
                    self.send_bytes(f.read(), "font/ttf", cache="max-age=86400")
            else:
                self.send_error(404)
        elif path == "/events":
            self.events()
        else:
            self.send_error(404)

    def events(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/event-stream")
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        seen = -1
        try:
            while True:
                with STATE.cond:
                    if STATE.version == seen:
                        STATE.cond.wait(timeout=15)
                    version, state = STATE.version, STATE.current
                if version == seen:
                    self.wfile.write(b": ping\n\n")  # keepalive
                else:
                    seen = version
                    self.wfile.write(f"data: {json.dumps(state)}\n\n".encode())
                self.wfile.flush()
        except (BrokenPipeError, ConnectionResetError):
            pass


def main():
    threading.Thread(target=STATE.loop, daemon=True).start()
    server = ThreadingHTTPServer((HOST, PORT), Handler)
    server.daemon_threads = True
    print(f"obs-now-playing on http://{HOST}:{PORT}", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
