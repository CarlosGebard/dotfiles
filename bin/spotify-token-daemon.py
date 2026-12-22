#!/usr/bin/env python3
import base64, hashlib, json, os, secrets, subprocess, sys, time, urllib.parse, urllib.request, webbrowser
from http.server import BaseHTTPRequestHandler, HTTPServer

client_id = os.environ["SPOTIFY_CLIENT_ID"]
runtime = os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
token_file = f"{runtime}/spotify-island-token.json"

def token(form):
    request = urllib.request.Request("https://accounts.spotify.com/api/token", urllib.parse.urlencode(form).encode(), {"Content-Type": "application/x-www-form-urlencoded"})
    return json.load(urllib.request.urlopen(request, timeout=20))

def refresh_token():
    result = subprocess.run(["secret-tool", "lookup", "service", "spotify-island"], capture_output=True, text=True)
    return result.stdout.strip()

def save_refresh(value):
    subprocess.run(["secret-tool", "store", "--label=Spotify Island refresh token", "service", "spotify-island"], input=value, text=True, check=True)

def authorize():
    verifier, state = secrets.token_urlsafe(64), secrets.token_urlsafe(24)
    challenge = base64.urlsafe_b64encode(hashlib.sha256(verifier.encode()).digest()).decode().rstrip("=")
    args = {"client_id":client_id,"response_type":"code","redirect_uri":"http://127.0.0.1:8888/callback","scope":"playlist-read-private playlist-read-collaborative user-library-read user-library-modify user-top-read user-read-recently-played","show_dialog":"true","state":state,"code_challenge_method":"S256","code_challenge":challenge}
    answer = {"code":""}
    class Callback(BaseHTTPRequestHandler):
        def do_GET(self):
            query = urllib.parse.parse_qs(urllib.parse.urlparse(self.path).query)
            answer["code"] = query.get("code", [""])[0] if query.get("state", [""])[0] == state else ""
            self.send_response(200 if answer["code"] else 400); self.end_headers(); self.wfile.write(b"Spotify connected. Return to Soloist Island.")
        def log_message(self, *_): pass
    server = HTTPServer(("127.0.0.1", 8888), Callback)
    authorization_url = "https://accounts.spotify.com/authorize?" + urllib.parse.urlencode(args)
    print("Open Spotify authorization URL: " + authorization_url, flush=True)
    webbrowser.open(authorization_url)
    while not answer["code"]: server.handle_request()
    return token({"grant_type":"authorization_code","code":answer["code"],"redirect_uri":"http://127.0.0.1:8888/callback","client_id":client_id,"code_verifier":verifier})

force_authorize = "--authorize" in sys.argv
exit_after_success = "--once" in sys.argv
refresh = "" if force_authorize else refresh_token()
if "--refresh-only" in sys.argv and not refresh:
    print("Spotify token daemon needs an initial authorization; run spotify-token-daemon --authorize.", file=sys.stderr)
    sys.exit(1)
while True:
    try:
        response = token({"grant_type":"refresh_token","refresh_token":refresh,"client_id":client_id}) if refresh else authorize()
        refresh = response.get("refresh_token", refresh); save_refresh(refresh)
        temporary = token_file + ".tmp"
        with open(temporary, "w") as output:
            os.chmod(temporary, 0o600); json.dump({"access_token":response["access_token"], "scope":response.get("scope", "")}, output)
        os.replace(temporary, token_file)
        if exit_after_success:
            break
        force_authorize = False
        # Spotify access tokens normally last an hour. Keep a conservative
        # ceiling so a malformed or unexpectedly large expires_in value never
        # leaves the UI with an expired token for hours.
        try:
            expires_in = int(response.get("expires_in", 3600))
        except (TypeError, ValueError):
            expires_in = 3600
        time.sleep(max(60, min(expires_in - 60, 2700)))
    except Exception as error:
        print("Spotify token daemon error: " + repr(error), flush=True)
        time.sleep(15)
