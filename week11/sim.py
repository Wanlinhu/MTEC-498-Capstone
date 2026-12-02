#!/usr/bin/env python3
"""
sim.py — 没有桌子时的"假沙盘"。发出和 opencv.py 一样的 OSC，用来在 Max / 网页里调声音。

用法:
  python sim.py                      # 发到 127.0.0.1:7400（Max 的 [udpreceive 7400]）
  python sim.py --web-port 9000      # /person/* 同时直接发给 server.js（端口换成它收 OSC 的端口）

窗口里（先点一下窗口）:
  按数字键选择接下来点击放什么（窗口右上角会显示）:
      1 人 person   2 没教过的物 thing   3 树 tree   4 房子 house   5 白熊 animal
      6 豹子 animal2   7 大象 animal3   8 鸭子 duck   9 桥 bridge   0 井 well
  点一下空白处        放一个；再点它 = 拿走。两棵树靠近 = "放在一起"
  按住鼠标拖动        推沙子（拖得越快 /sand/motion 越大）
  c                   全部清空（沙子也抹平）
  q                   退出

发出的 OSC: /person/on|off|count, /person, /thing/on|off|count, /thing,
            /sand/motion, /sand/total, /sand/grid（和 opencv.py 相同）
"""

import argparse
import math
import socket
import struct
import time

import numpy as np

W, H, GRID = 640, 360, 4
NAMED = ["tree", "house", "animal", "animal2", "animal3", "duck", "bridge", "well"]   # 走 /object/<名字>/...
KEYS = dict(zip("1234567890", ["person", "thing", "tree", "house", "animal", "animal2", "animal3",
                               "duck", "bridge", "well"]))
LIMITS = {"person": 4, "thing": 8, **{n: 6 for n in NAMED}}
COLORS = {"person": (255, 255, 0), "thing": (0, 165, 255), **{n: (80, 200, 80) for n in NAMED}}
TOGETHER = 0.3


def _osc_str(s):
    b = s.encode("utf-8") + b"\x00"
    return b + b"\x00" * (-len(b) % 4)


def osc_message(address, *args):
    tags, data = ",", b""
    for a in args:
        if isinstance(a, (int, np.integer)) and not isinstance(a, bool):
            tags += "i"
            data += struct.pack(">i", int(a))
        else:
            tags += "f"
            data += struct.pack(">f", float(a))
    return _osc_str(address) + _osc_str(tags) + data


class Sim:
    def __init__(self, host, port, web_port=0):
        self.sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        self.main = (host, port)
        self.web = (host, web_port) if web_port else None
        self.items = []                      # {"kind", "slot", "x", "y"}
        self.grid = np.zeros(GRID * GRID, np.float32)
        self.motion = 0.0
        self.down = None                     # 按下时的位置
        self.last = None
        self.dragged = False
        self.mode = "person"                 # 点击放什么
        self.near = {}

    def send(self, address, *args, person=False):
        msg = osc_message(address, *args)
        self.sock.sendto(msg, self.main)
        if self.web and person:
            self.sock.sendto(msg, self.web)

    def count(self, kind):
        return sum(1 for it in self.items if it["kind"] == kind)

    def named_changed(self, name, event, x=0.0, y=0.0):
        """有名字的沙具走 opencv.py 里"教过的沙具"那套消息: /object/<名字>/..."""
        same = [it for it in self.items if it["kind"] == name]
        self.send(f"/object/{name}/count", len(same))
        if event == "on":
            self.send(f"/object/{name}/on", x, y)
        else:
            self.send(f"/object/{name}/off")
        near = int(any(math.hypot(a["x"] - b["x"], a["y"] - b["y"]) < TOGETHER
                       for i, a in enumerate(same) for b in same[i + 1:]))
        if near != self.near.get(name, 0):
            self.near[name] = near
            self.send(f"/object/{name}/together", near)
            print(f"[{name}] together" if near else f"[{name}] apart")

    def toggle(self, x, y, kind):
        """点到已有的 = 拿走；点空白 = 放一个 kind。"""
        for it in self.items:
            if math.hypot(it["x"] - x, it["y"] - y) < 0.05:
                self.items.remove(it)
                k = it["kind"]
                if k in NAMED:
                    print(f"[{k}] off")
                    self.named_changed(k, "off")
                    return
                self.send(f"/{k}/off", it["slot"], person=k == "person")
                self.send(f"/{k}/count", self.count(k), person=k == "person")
                print(f"[{k}] {it['slot']} off")
                return
        used = {it["slot"] for it in self.items if it["kind"] == kind}
        slot = next((i for i in range(1, LIMITS[kind] + 1) if i not in used), None)
        if slot is None:
            print(f"[{kind}] 已经放满了（最多 {LIMITS[kind]} 个）")
            return
        self.items.append({"kind": kind, "slot": slot, "x": x, "y": y})
        if kind in NAMED:
            print(f"[{kind}] on  x={x:.2f} y={y:.2f}")
            self.named_changed(kind, "on", x, y)
            return
        self.send(f"/{kind}/on", slot, x, y, person=kind == "person")
        self.send(f"/{kind}/count", self.count(kind), person=kind == "person")
        print(f"[{kind}] {slot} on  x={x:.2f} y={y:.2f}")

    def press(self, x, y):
        self.down = self.last = (x, y)
        self.dragged = False

    def move(self, x, y):
        if self.down is None:
            return
        d = math.hypot(x - self.last[0], y - self.last[1])
        if math.hypot(x - self.down[0], y - self.down[1]) > 0.015:
            self.dragged = True
        if self.dragged:
            self.motion = min(1.0, self.motion + d * 0.6)
            cell = min(int(y * GRID), GRID - 1) * GRID + min(int(x * GRID), GRID - 1)
            self.grid[cell] = min(1.0, self.grid[cell] + d * 1.5)
        self.last = (x, y)

    def release(self, x, y, shift, alt=False):
        if self.down is not None and not self.dragged:
            self.toggle(x, y, self.mode)
        self.down = None

    def clear(self):
        for it in list(self.items):
            self.toggle(it["x"], it["y"], it["kind"])
        self.grid[:] = 0
        self.motion = 0.0

    def tick(self):
        """每帧调用: 发连续数据，motion 慢慢回落。"""
        self.motion *= 0.85
        self.send("/sand/motion", self.motion)
        self.send("/sand/total", float(self.grid.mean()))
        self.send("/sand/grid", *[float(v) for v in self.grid])
        for name in NAMED:
            same = sorted((it for it in self.items if it["kind"] == name), key=lambda it: it["x"])
            for i, it in enumerate(same):
                self.send(f"/object/{name}", i, it["x"], it["y"], 0.02)
        for it in self.items:
            if it["kind"] not in NAMED:
                self.send(f"/{it['kind']}", it["slot"], it["x"], it["y"], 0.02)


def main():
    import cv2

    ap = argparse.ArgumentParser(description="假沙盘 → OSC")
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=7400)
    ap.add_argument("--web-port", type=int, default=0)
    args = ap.parse_args()
    sim = Sim(args.host, args.port, args.web_port)

    def on_mouse(event, px, py, flags, _):
        x, y = px / W, py / H
        if event == cv2.EVENT_LBUTTONDOWN:
            sim.press(x, y)
        elif event == cv2.EVENT_MOUSEMOVE:
            sim.move(x, y)
        elif event == cv2.EVENT_LBUTTONUP:
            sim.release(x, y, bool(flags & cv2.EVENT_FLAG_SHIFTKEY), bool(flags & cv2.EVENT_FLAG_ALTKEY))

    win = "sandplay-sim"
    cv2.namedWindow(win)
    cv2.setMouseCallback(win, on_mouse)
    print(f"OSC -> {args.host}:{args.port}   number keys = choose what to place, click = place/remove, drag = sand, c = clear, q = quit")
    while True:
        sim.tick()
        img = np.full((H, W, 3), (60, 85, 120), np.uint8)
        for r in range(GRID):
            for c in range(GRID):
                v = float(sim.grid[r * GRID + c])
                x0, y0 = c * W // GRID, r * H // GRID
                if v > 0:
                    cell = img[y0:y0 + H // GRID, x0:x0 + W // GRID]
                    cell[:] = (cell * (1 - 0.5 * v) + np.array((255, 140, 0)) * 0.5 * v).astype(np.uint8)
                cv2.rectangle(img, (x0, y0), (x0 + W // GRID, y0 + H // GRID), (200, 200, 200), 1)
                cv2.putText(img, f"{v:.2f}", (x0 + 4, y0 + 16), cv2.FONT_HERSHEY_SIMPLEX, 0.45,
                            (255, 255, 255), 1, cv2.LINE_AA)
        for it in sim.items:
            p = (int(it["x"] * W), int(it["y"] * H))
            cv2.circle(img, p, 14, COLORS[it["kind"]], -1 if it["kind"] == "person" else 3)
            cv2.putText(img, it["kind"] if it["kind"] in NAMED else f"{it['kind']} {it['slot']}", (p[0] + 18, p[1] + 5),
                        cv2.FONT_HERSHEY_SIMPLEX, 0.5, COLORS[it["kind"]], 1, cv2.LINE_AA)
        cv2.rectangle(img, (W - 180, 4), (W - 4, 30), (0, 0, 0), -1)
        cv2.putText(img, f"click = {sim.mode}", (W - 174, 23), cv2.FONT_HERSHEY_SIMPLEX, 0.55,
                    COLORS[sim.mode], 1, cv2.LINE_AA)
        cv2.putText(img, "1 person 2 thing 3 tree 4 house 5 animal 6 animal2 7 animal3 8 duck 9 bridge 0 well",
                    (8, H - 28), cv2.FONT_HERSHEY_SIMPLEX, 0.38, (255, 255, 255), 1, cv2.LINE_AA)
        cv2.putText(img, f"motion {sim.motion:.2f} | click = place / remove | drag = sand | c clear | q quit",
                    (8, H - 10), cv2.FONT_HERSHEY_SIMPLEX, 0.42, (255, 255, 255), 1, cv2.LINE_AA)
        cv2.imshow(win, img)
        key = cv2.waitKey(33) & 0xFF
        if key in (ord("q"), 27):
            break
        if key == ord("c"):
            sim.clear()
        if chr(key) in KEYS:
            sim.mode = KEYS[chr(key)]
            print(f"[mode] click = {sim.mode}")
    cv2.destroyAllWindows()


if __name__ == "__main__":
    main()
