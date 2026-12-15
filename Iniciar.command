#!/bin/zsh
cd "${0:A:h}" || exit 1
[[ -f index.html ]] || { echo "Coloca index.html junto a este lanzador."; exit 1; }
python3 - <<'PY'
from http.server import ThreadingHTTPServer,SimpleHTTPRequestHandler
import webbrowser,os
from urllib.parse import unquote,urlsplit
class Pages(SimpleHTTPRequestHandler):
 def send_head(self):
  name=unquote(urlsplit(self.path).path)[1:] or 'index.html'
  if '/' in name or not name.lower().endswith('.html') or os.path.islink(name):
   self.send_error(404)
   return
  self.path='/'+name
  return super().send_head()
 def end_headers(self):
  self.send_header('Cache-Control','no-store')
  super().end_headers()
with ThreadingHTTPServer(('127.0.0.1',8814),Pages) as server:
 print('http://127.0.0.1:8814/ · Ctrl+C para detener')
 webbrowser.open('http://127.0.0.1:8814/')
 try: server.serve_forever()
 except KeyboardInterrupt: pass
PY
