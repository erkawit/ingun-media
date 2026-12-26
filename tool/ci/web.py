"""Songs with https addresses: one from a server that can prove who it is, one from a server that cannot.

web.py serve FILE         offers FILE at https://localhost:8443/pretender.mp3 with a certificate nobody has signed
web.py check MEDIA_JSON   fails unless the app played the first and refused the second"""
import http.server
import json
import os
import ssl
import subprocess
import sys
import tempfile

what, path = sys.argv[1:]
if what == "check":
    about = json.load(open(path, encoding="utf-8"))["about"]
    ms = {name: max([v[3] or 0 for k, v in about.items() if k.endswith(name)], default=0) for name in ("/play.mp3", "/pretender.mp3")}
    print("https:", ms)
    if ms["/play.mp3"] < 1000:
        sys.exit("::error::A song from the web did not play")
    if ms["/pretender.mp3"]:
        sys.exit("::error::A server that did not prove who it is was believed")
    sys.exit()

song = open(path, "rb").read()
d = tempfile.mkdtemp()
key, cert = os.path.join(d, "key.pem"), os.path.join(d, "cert.pem")
subprocess.run(["openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "2", "-subj", "/CN=localhost", "-keyout", key, "-out", cert], check=True, capture_output=True)


class Song(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "audio/mpeg")
        self.send_header("Content-Length", str(len(song)))
        self.end_headers()
        self.wfile.write(song)


server = http.server.ThreadingHTTPServer(("0.0.0.0", 8443), Song)
context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
context.load_cert_chain(cert, key)
server.socket = context.wrap_socket(server.socket, server_side=True)
server.serve_forever()
