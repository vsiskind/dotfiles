"""Answers the few questions the shell asks Hyprland, so the shell can be tested without it."""
import json, os, socket, sys, threading, time

sig = os.environ["HYPRLAND_INSTANCE_SIGNATURE"]
base = f"{os.environ['XDG_RUNTIME_DIR']}/hypr/{sig}"
os.makedirs(base, exist_ok=True)
ws = {"id": 1, "name": "1"}
win = lambda n, cls, x, y, w, h, wid: {"address": f"0x{n:x}", "mapped": True, "hidden": False, "at": [x, y], "size": [w, h], "workspace": {"id": wid, "name": str(wid)}, "floating": False, "monitor": 0, "class": cls, "title": cls, "initialClass": cls, "initialTitle": cls, "pid": 1, "xwayland": False, "pinned": False, "fullscreen": 0, "fullscreenClient": 0, "grouped": [], "tags": [], "swallowing": "0x0", "focusHistoryID": n}
clients = [win(1, "helium", 8, 48, 750, 712, 1), win(2, "zapfast", 766, 48, 592, 712, 1), win(3, "spotifast", 8, 48, 1350, 712, 2), win(4, "org.gnome.Nautilus", 8, 48, 750, 712, 3), win(5, "foot", 766, 48, 592, 352, 3), win(6, "code", 766, 408, 592, 352, 3)]
workspace = lambda i: {"id": i, "name": str(i), "monitor": "HEADLESS-1", "monitorID": 0, "windows": sum(c["workspace"]["id"] == i for c in clients), "hasfullscreen": False, "lastwindow": "0x1", "lastwindowtitle": "", "ispersistent": False}
monitor = {"id": 0, "name": "HEADLESS-1", "description": "test", "make": "", "model": "", "serial": "", "width": 1366, "height": 768, "refreshRate": 60.0, "x": 0, "y": 0, "activeWorkspace": ws, "specialWorkspace": {"id": 0, "name": ""}, "reserved": [0, 40, 0, 0], "scale": 1.0, "transform": 0, "focused": True, "dpmsStatus": True, "vrr": False, "disabled": False, "availableModes": []}
answers = {"monitors": [monitor], "workspaces": [workspace(i) for i in (1, 2, 3)], "clients": clients, "activeworkspace": workspace(1), "activewindow": clients[0], "version": {"tag": "v0.57.2", "version": "0.57.2", "branch": "v0.57.2"}, "status": {"configProvider": "lua"}, "devices": {"keyboards": []}}


def serve(conn):
    req = conn.recv(8192).decode(errors="replace")
    print("ask:", req, file=sys.stderr, flush=True)
    key = req.split("/")[-1].strip()
    conn.sendall((json.dumps(answers[key]) if key in answers else "ok").encode())
    conn.close()


def listen(name, handler):
    s = socket.socket(socket.AF_UNIX)
    s.bind(f"{base}/{name}")
    s.listen(16)
    while True:
        c, _ = s.accept()
        threading.Thread(target=handler, args=(c,), daemon=True).start()


threading.Thread(target=listen, args=(".socket2.sock", lambda c: time.sleep(1e6)), daemon=True).start()
listen(".socket.sock", serve)
