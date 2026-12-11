#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Assistente de Jogos - Escavadeira (Roblox Studio + Blender)
Servidor local que roda no SEU notebook (Windows).
Zero dependencias: usa apenas a biblioteca padrao do Python.

Rode:  python server.py   (ou duplo clique em iniciar.bat)
Abra:  http://localhost:5000
"""
import json
import os
import threading
import time
import urllib.parse
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT = 5000
BASE = os.path.dirname(os.path.abspath(__file__))
STATIC = os.path.join(BASE, "static")

# ---------- estado global ----------
state = {
    "roblox_online": False,
    "roblox_last_seen": 0,
    "blender_online": False,
    "blender_last_seen": 0,
    "log": [],          # lista de {t, msg, tipo}
    "queue_roblox": [], # comandos pendentes p/ plugin Roblox
    "queue_blender": [],# comandos pendentes p/ addon Blender
    "jogo_criado": False,
}

lock = threading.Lock()

def log(msg, tipo="info"):
    with lock:
        state["log"].append({"t": time.strftime("%H:%M:%S"), "msg": msg, "tipo": tipo})
        if len(state["log"]) > 200:
            state["log"] = state["log"][-200:]
    print(f"[{tipo}] {msg}", flush=True)

def enqueue(destino, cmd):
    with lock:
        state[destino].append(cmd)
    log(f"Comando enviado -> {destino.replace('queue_','').upper()}: {cmd.get('acao')}", "cmd")

# ---------- comandos inteligentes (entende texto livre) ----------
def interpretar(texto):
    t = texto.lower()
    cmds = []
    if "escavadeira" in t or "maquina" in t or "máquina" in t:
        cor = "amarelo"
        if "azul" in t: cor = "azul"
        elif "vermelh" in t: cor = "vermelho"
        elif "verde" in t: cor = "verde"
        elif "laranja" in t: cor = "laranja"
        cmds.append({"acao": "criar_escavadeira", "cor": cor})
    if "terreno" in t or "terra" in t or "mapa" in t or "mundo" in t:
        cmds.append({"acao": "criar_terreno"})
    if "caminhao" in t or "caminhão" in t or "cacamba" in t or "caçamba" in t:
        cmds.append({"acao": "criar_caminhao"})
    if "blender" in t or "modelo 3d" in t or "modelo" in t:
        cmds.append({"acao": "criar_modelo_blender"})
    if "jogo completo" in t or "jogo todo" in t or "completo" in t:
        cmds = [
            {"acao": "criar_terreno"},
            {"acao": "criar_escavadeira", "cor": "amarelo"},
            {"acao": "criar_caminhao"},
            {"acao": "criar_cenario"},
            {"acao": "ativar_sistema_escavacao"},
        ]
    if not cmds:
        cmds.append({"acao": "criar_escavadeira", "cor": "amarelo"})
    return cmds

# ---------- HTTP ----------
MIME = {".html": "text/html; charset=utf-8", ".js": "text/javascript; charset=utf-8",
        ".css": "text/css; charset=utf-8", ".json": "application/json; charset=utf-8"}

class Handler(BaseHTTPRequestHandler):
    def log_message(self, *a):  # silencia log padrao
        pass

    def _json(self, obj, code=200):
        body = json.dumps(obj, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _file(self, path):
        if not os.path.isfile(path):
            self.send_response(404); self.end_headers(); return
        ext = os.path.splitext(path)[1]
        with open(path, "rb") as f:
            body = f.read()
        self.send_response(200)
        self.send_header("Content-Type", MIME.get(ext, "application/octet-stream"))
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_OPTIONS(self):
        self.send_response(204)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET,POST,OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.end_headers()

    def do_GET(self):
        u = urllib.parse.urlparse(self.path)
        p = u.path
        if p == "/" or p == "/index.html":
            return self._file(os.path.join(STATIC, "index.html"))
        if p.startswith("/static/"):
            return self._file(os.path.join(BASE, p.lstrip("/")))
        if p == "/api/status":
            with lock:
                now = time.time()
                return self._json({
                    "roblox_online": now - state["roblox_last_seen"] < 8,
                    "blender_online": now - state["blender_last_seen"] < 8,
                    "jogo_criado": state["jogo_criado"],
                    "log": state["log"][-60:],
                    "fila_roblox": len(state["queue_roblox"]),
                    "fila_blender": len(state["queue_blender"]),
                })
        if p == "/api/roblox/poll":
            with lock:
                state["roblox_last_seen"] = time.time()
                cmds = state["queue_roblox"][:]
                state["queue_roblox"] = []
            return self._json({"comandos": cmds})
        if p == "/api/blender/poll":
            with lock:
                state["blender_last_seen"] = time.time()
                cmds = state["queue_blender"][:]
                state["queue_blender"] = []
            return self._json({"comandos": cmds})
        self.send_response(404); self.end_headers()

    def do_POST(self):
        u = urllib.parse.urlparse(self.path)
        p = u.path
        length = int(self.headers.get("Content-Length", 0) or 0)
        raw = self.rfile.read(length) if length else b"{}"
        try:
            data = json.loads(raw.decode("utf-8") or "{}")
        except Exception:
            data = {}

        if p == "/api/comando":
            texto = str(data.get("texto", "")).strip()
            if not texto:
                return self._json({"ok": False, "erro": "texto vazio"}, 400)
            log(f"Você pediu: {texto}")
            cmds = interpretar(texto)
            for c in cmds:
                if c["acao"] == "criar_modelo_blender":
                    enqueue("queue_blender", c)
                else:
                    enqueue("queue_roblox", c)
            with lock:
                state["jogo_criado"] = True
            return self._json({"ok": True, "comandos": cmds})

        if p == "/api/roblox/ack":
            log(f"Roblox Studio: {data.get('msg','ok')}", "ok")
            return self._json({"ok": True})
        if p == "/api/blender/ack":
            log(f"Blender: {data.get('msg','ok')}", "ok")
            return self._json({"ok": True})
        if p == "/api/log":
            log(str(data.get("msg", "")), data.get("tipo", "info"))
            return self._json({"ok": True})
        return self._json({"ok": False}, 404)


if __name__ == "__main__":
    log("Assistente Escavadeira iniciado!")
    log("Abra http://localhost:5000 no navegador")
    log("Depois abra o Roblox Studio com o plugin instalado (pasta roblox/)")
    server = ThreadingHTTPServer(("0.0.0.0", PORT), Handler)
    print(f"\n  ASSISTENTE ONLINE -> http://localhost:{PORT}\n")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nAssistente encerrado.")
