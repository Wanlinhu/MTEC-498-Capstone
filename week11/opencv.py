#!/usr/bin/env python3
"""
opencv.py — 用 OpenCV 从玻璃桌下方读沙盘，通过 OSC 发给 Max。

读三样东西:
  1. 沙具（教过的）: 按颜色 + 轮廓 + 大小认出是哪个沙具 → 名字、位置、大小
     比背景亮或暗都能认（--polarity both，默认）；只要暗的用 dark，只要亮的用 light
  2. 沙子: 和"背景"比，哪里被推开/堆起来了 → 每个格子的变化量
  3. 沙具颜色（可选，加 --colors 才开）: 底座颜色 → 位置

怎么教沙具:
  1. 拿走所有东西（手也拿开），把沙抹平，按 b 拍背景
  2. 只放一个沙具，等它在画面上出现灰色轮廓，按 t
  3. 到终端里输入名字（英文，比如 tree），回车
  4. 同一个沙具转几个角度、换几个位置多教几次，认得更稳
  人和物: 所有人物都教成同一个名字 person。其他东西不用教——
  凡是看到了、静止 1 秒、又不是 person 的，都算"物"(thing)。
  教过的存在脚本旁边的 objects.json，下次打开还在。按 u 撤销最近一次教的。
  按键要在预览窗口里按（先点一下窗口），在编辑器里按会把字母打进代码。

残影: 拍背景时画面里有东西、后来拿走了，空出来的地方看起来就像一个同样形状的沙具。
  现在会自动发现并把那块背景补掉（终端打印 [背景] 发现残影…）。不想要就加 --no-heal。

发出的 OSC（默认 127.0.0.1:7400，Max 里用 [udpreceive 7400] 接）:
  /object/<名字>/on     f f      这个沙具刚放上去（x y）—— 用来触发音符
  /object/<名字>/off             这个沙具刚拿走
  /object/<名字>/count  i        现在有几个
  /object/<名字>/together i      1 = 有两个同名的靠在一起（比如两棵 tree → 森林），0 = 没有
  /object/<名字>        i f f f  第 i 个: x y（0-1，左上为 0 0）和大小（占画面比例）
  /person/on   i f f             有个"人"放上了: 编号 x y（编号 1-4，拿走前一直是它的）
  /person/off  i                 这个编号的人拿走了
  /person      i f f f           连续: 编号 x y 大小
  /thing/on, /thing/off, /thing  同上，给"物"用（编号 1-8）
  /person/count i, /thing/count i   现在有几个
  /sand/total           f        整盘沙被改变的比例 0-1
  /sand/motion          f        此刻沙在动的程度 0-1（数值通常很小，在 Max 里用 [scale] 放大）
  /sand/grid            f f ...  每个格子的变化量 0-1（默认 4x4 = 16 个数，从左上开始逐行）
  /figure/<颜色>/count, /figure/<颜色>   颜色识别（只有加 --colors 才发）

用法:
  python opencv.py --list                    # 看看有哪些相机编号
  python opencv.py --camera 1 --mirror       # 打开 1 号相机，左右镜像

按键也可以在终端里打: 输入字母再按回车，比如  t  回车。
教的时候可以一步到位:  t person  回车（教成 person），不用再等它问名字。

预览窗口里的按键（或终端里输入 + 回车）:
  t  教: 把画面里的沙具记下来（名字在终端里输入）
  u  撤销最近一次教的
  x  全部忘掉，重新教
  b  重新拍背景（先把沙抹平、拿走沙具和手再按）
  m  左右镜像
  g  显示/隐藏沙子变化的蓝色叠加
  q  退出
  鼠标左键点画面  在终端打印那一点的 HSV 颜色（调颜色用）

画面上:
  青色轮廓 + 名字   认出来了
  灰色轮廓 + "?"    看到了东西但不认识（后面的数字是和最像的那个差多少，越小越像）
"""

import argparse
import json
import math
import os
import queue
import re
import socket
import struct
import sys
import threading
import time

import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))

# 颜色识别（--colors 才用）的 HSV 范围。OpenCV 的 H 是 0-179，S/V 是 0-255。
COLORS = {
    "green":  [((40, 70, 50), (85, 255, 255))],
    "blue":   [((95, 80, 50), (130, 255, 255))],
    "yellow": [((20, 100, 100), (35, 255, 255))],
    "red":    [((0, 100, 70), (10, 255, 255)), ((170, 100, 70), (179, 255, 255))],
}
DRAW_BGR = {"green": (0, 200, 0), "blue": (255, 120, 0),
            "yellow": (0, 220, 255), "red": (0, 0, 255)}
THING_BGR = (0, 165, 255)    # 物: 橙色
OBJ_BGR = (255, 255, 0)      # 认出来的沙具: 青色
UNKNOWN_BGR = (170, 170, 170)  # 不认识的: 灰色
SAND_BGR = (255, 140, 0)     # 沙子变化叠加: 蓝色


# ---------- OSC：自己打包，不需要额外装 python-osc ----------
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


class OSCSender:
    def __init__(self, host, port):
        self.sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        self.addr = (host, port)

    def send(self, address, *args):
        try:
            self.sock.sendto(osc_message(address, *args), self.addr)
        except OSError as e:
            print(f"[osc] 发送失败: {e}", file=sys.stderr)


# ---------- 轮廓比对 ----------
def shape_signature(contour, n=64):
    """轮廓上均匀取 n 个点到中心的距离（除以平均值），和大小、位置无关。"""
    pts = contour.reshape(-1, 2).astype(np.float64)
    pts = np.vstack([pts, pts[:1]])
    seg = np.sqrt((np.diff(pts, axis=0) ** 2).sum(1))
    s = np.concatenate([[0.0], np.cumsum(seg)])
    t = np.linspace(0, s[-1], n, endpoint=False)
    x = np.interp(t, s, pts[:, 0])
    y = np.interp(t, s, pts[:, 1])
    m = cv2.moments(contour)
    if m["m00"] == 0:
        cx, cy = x.mean(), y.mean()
    else:
        cx, cy = m["m10"] / m["m00"], m["m01"] / m["m00"]
    r = np.hypot(x - cx, y - cy)
    return r / max(r.mean(), 1e-6)


def _shift_matrix(sig):
    n = len(sig)
    idx = (np.arange(n)[:, None] + np.arange(n)[None, :]) % n
    return np.concatenate([sig[idx], sig[::-1][idx]])   # 所有旋转 + 镜像


def signature_distance(sig, shifted_template):
    return float(np.sqrt(((shifted_template - sig) ** 2).mean(1)).min())


def color_signature(hsv, contour):
    """轮廓里面的颜色分布: 12 格色相（有颜色的像素）+ 3 格明暗（灰/白/黑的像素），加起来等于 1。
    形状会因为毛边、角度变来变去，颜色稳定得多，所以用它来帮忙分辨沙具。"""
    x, y, w, h = cv2.boundingRect(contour)
    mask = np.zeros((h, w), np.uint8)
    cv2.drawContours(mask, [contour], -1, 255, -1, offset=(-x, -y))
    px = hsv[y:y + h, x:x + w][mask > 0]
    if len(px) == 0:
        return np.full(15, 1 / 15)
    hh, ss, vv = px[:, 0].astype(int), px[:, 1], px[:, 2]
    colored = (ss > 60) & (vv > 50)
    hue = np.bincount(hh[colored] * 12 // 180, minlength=12)[:12].astype(np.float64)
    hue = 0.5 * hue + 0.25 * np.roll(hue, 1) + 0.25 * np.roll(hue, -1)   # 相邻色相算相近
    gray = np.bincount(np.minimum(vv[~colored].astype(int) * 3 // 256, 2), minlength=3).astype(np.float64)
    sig = np.concatenate([hue, gray])
    return sig / max(sig.sum(), 1e-9)


class ObjectLibrary:
    """教过的沙具。每次教存一个样本，同名的可以有很多个样本。"""

    def __init__(self, path, match_thresh=0.2, size_weight=0.15, shape_weight=0.5, color_weight=0.3):
        self.path = path
        self.match_thresh = match_thresh
        self.size_weight = size_weight
        self.shape_weight = shape_weight
        self.color_weight = color_weight
        self.items = []
        self.load()

    def _add(self, name, contour, area, color=None):
        self.items.append({"name": name, "area": float(area), "contour": contour,
                           "color": None if color is None else np.asarray(color, np.float64),
                           "shifted": _shift_matrix(shape_signature(contour))})

    def load(self):
        if not os.path.exists(self.path):
            return
        try:
            with open(self.path, encoding="utf-8") as f:
                data = json.load(f)
            for it in data:
                c = np.array(it["contour"], np.int32).reshape(-1, 1, 2)
                self._add(it["name"], c, it["area"], it.get("color"))
        except (OSError, ValueError, KeyError) as e:
            print(f"[教] 读不了 {self.path}: {e}", file=sys.stderr)

    def save(self):
        data = [{"name": it["name"], "area": it["area"],
                 "contour": it["contour"].reshape(-1, 2).tolist(),
                 "color": None if it["color"] is None else [round(float(v), 4) for v in it["color"]]}
                for it in self.items]
        with open(self.path, "w", encoding="utf-8") as f:
            json.dump(data, f)

    def names(self):
        return sorted({it["name"] for it in self.items})

    def count(self, name):
        return sum(1 for it in self.items if it["name"] == name)

    def teach(self, name, contour, area, color=None):
        c = cv2.approxPolyDP(contour, 1.0, True)
        self._add(name, c, area, color)
        self.save()

    def clear(self):
        n = len(self.items)
        self.items = []
        self.save()
        return n

    def undo(self):
        if not self.items:
            return None
        it = self.items.pop()
        self.save()
        return it["name"]

    def match(self, contour, area, color=None):
        """返回 (名字或 None, 最像的名字, 差距)。差距越小越像。"""
        if not self.items:
            return None, None, None
        sig = shape_signature(contour)
        best_name, best = None, float("inf")
        for it in self.items:
            d = self.shape_weight * signature_distance(sig, it["shifted"])
            d += self.size_weight * abs(math.log(max(area, 1e-9) / it["area"]))
            if color is not None:    # 颜色差 0（一样）到 1（完全不同）；旧样本没存颜色，按"不太像"算
                cd = 0.5 if it["color"] is None else 0.5 * float(np.abs(color - it["color"]).sum())
                d += self.color_weight * cd
            if d < best:
                best, best_name = d, it["name"]
        return (best_name if best <= self.match_thresh else None), best_name, best


# ---------- 防闪烁: 数量要连续几帧都一样才算数 ----------
class Stabilizer:
    def __init__(self, hold=5):
        self.hold = hold
        self.stable = {}
        self.pending = {}

    def update(self, key, n):
        old = self.stable.get(key, 0)
        if n == old:
            self.pending.pop(key, None)
            return old, old
        cand, frames = self.pending.get(key, (n, 0))
        if cand != n:
            cand, frames = n, 0
        frames += 1
        if frames >= self.hold:
            self.stable[key] = n
            self.pending.pop(key, None)
            return old, n
        self.pending[key] = (cand, frames)
        return old, old


# ---------- 编号: 每个放上的东西拿到一个固定编号，拿走时知道是哪一个 ----------
class Tracker:
    def __init__(self, person_names=("person",), max_people=4, max_things=8,
                 settle_person=0.5, settle_thing=1.0, gone=0.6, still=0.03, join=0.08,
                 all_people=False):
        self.all_people = all_people   # True: 看到的每个东西都算"人"，不用教
        self.person_names = set(person_names)
        self.limits = {"person": max_people, "thing": max_things}
        self.settle = {"person": settle_person, "thing": settle_thing}
        self.gone = gone      # 连续多少秒没看到才算拿走
        self.still = still    # 位置变化小于这个（占画面比例）才算静止
        self.join = join      # 两帧之间离多近算同一个东西
        self.tracks = []

    def confirmed(self, kind=None):
        return sorted((t for t in self.tracks if t["slot"] and kind in (None, t["kind"])),
                      key=lambda t: (t["kind"], t["slot"]))

    def _free_slot(self, kind):
        used = {t["slot"] for t in self.tracks if t["slot"] and t["kind"] == kind}
        for i in range(1, self.limits[kind] + 1):
            if i not in used:
                return i
        return None

    def update(self, candidates, now):
        """返回这一帧的事件列表: (kind, "on"/"off", track)。"""
        events = []
        unused = list(self.tracks)
        for c in candidates:
            c["track"] = None
        todo = [c for c in candidates
                if self.all_people or not c.get("name") or c["name"] in self.person_names]
        # 先把"看到的东西"和"已有的编号"配对: 离得最近的先配。
        # 已经有编号的只认大小差不多的，免得旁边的碎沙块把拿走的东西"顶替"住。
        pairs = []
        for c in todo:
            for t in self.tracks:
                d = math.hypot(c["x"] - t["x"], c["y"] - t["y"])
                if d >= self.join:
                    continue
                if t["slot"] and not (0.4 < c["area"] / max(t["area"], 1e-9) < 2.5):
                    continue
                pairs.append((d, id(c), id(t), c, t))
        paired = {}
        for d, _, _, c, t in sorted(pairs, key=lambda p: p[0]):
            if id(c) in paired or t not in unused:
                continue
            paired[id(c)] = t
            unused.remove(t)
        for c in sorted(todo, key=lambda c: c["area"], reverse=True):
            best = paired.get(id(c))
            if best is None:
                best = {"kind": None, "slot": None, "x": c["x"], "y": c["y"], "area": c["area"],
                        "ax": c["x"], "ay": c["y"], "at": now, "seen": now,
                        "votes": {"person": 0, "thing": 0}}
                self.tracks.append(best)
            t = best
            t.update(x=c["x"], y=c["y"], area=c["area"], seen=now)
            c["track"] = t
            if t["slot"]:
                # 已经有编号的东西: 如果连续半秒都被认成另一类（比如刚教完），就换过去
                now_kind = "person" if self.all_people or c.get("name") in self.person_names else "thing"
                if now_kind == t["kind"]:
                    t["switch_at"] = None
                elif t.get("switch_at") is None:
                    t["switch_at"] = now
                elif now - t["switch_at"] >= 0.5:
                    slot = self._free_slot(now_kind)
                    if slot:
                        events.append((t["kind"], "off", dict(t)))
                        t.update(kind=now_kind, slot=slot, switch_at=None)
                        events.append((now_kind, "on", t))
                continue
            if math.hypot(t["x"] - t["ax"], t["y"] - t["ay"]) > self.still:   # 还在动: 重新计时
                t.update(ax=t["x"], ay=t["y"], at=now, votes={"person": 0, "thing": 0})
            t["votes"]["person" if self.all_people or c.get("name") in self.person_names else "thing"] += 1
            kind = "person" if t["votes"]["person"] > t["votes"]["thing"] else "thing"
            if now - t["at"] >= self.settle[kind]:
                slot = self._free_slot(kind)
                if slot:
                    t.update(kind=kind, slot=slot)
                    events.append((kind, "on", t))
        for t in unused:
            if t["slot"]:
                if now - t["seen"] >= self.gone:
                    self.tracks.remove(t)
                    events.append((t["kind"], "off", t))
            elif now - t["seen"] > 0.2:
                self.tracks.remove(t)
        return events


# ---------- 图像处理 ----------
class SandReader:
    def __init__(self, grid=4, diff_thresh=25, obj_thresh=35, min_obj=0.002, max_obj=0.2,
                 keep_edge=False, smooth=0.6, width=640, polarity="both", heal=True):
        self.grid = grid
        self.diff_thresh = diff_thresh   # 沙子变化的灵敏度
        self.obj_thresh = obj_thresh     # 和背景差多少（亮度）才算沙具
        self.polarity = polarity         # dark: 只认比背景暗的; light: 只认更亮的; both: 都认
        self.min_obj = min_obj           # 沙具最小（占画面比例），更小的当噪点
        self.max_obj = max_obj           # 沙具最大，更大的（比如手臂）不算
        self.keep_edge = keep_edge       # False: 碰到画面边的东西不算（手都是从边上伸进来的）
        self.smooth = smooth
        self.width = width
        self.background = None
        self.prev_gray = None
        self.grid_vals = np.zeros(grid * grid, np.float32)
        self.total = 0.0
        self.motion = 0.0
        self.kernel = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5))
        self.rejected = []               # 上一帧看到了但没算成沙具的块（教不到时用来解释原因）
        self.background_color = None     # 彩色的背景（用来发现颜色不同、亮度相近的东西）
        self.cur_color = None
        self.heal = heal                 # 自动修补"残影"（拍背景时在、后来拿走了的东西）
        self.bg_edges = None
        self._last_heal_msg = 0.0

    def prepare(self, frame, mirror):
        h, w = frame.shape[:2]
        if w != self.width:
            frame = cv2.resize(frame, (self.width, int(h * self.width / w)))
        if mirror:
            frame = cv2.flip(frame, 1)
        return frame

    @staticmethod
    def to_gray(frame):
        g = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
        return cv2.GaussianBlur(g, (7, 7), 0)

    @staticmethod
    def edges(gray):
        gx = cv2.Sobel(gray, cv2.CV_32F, 1, 0, ksize=3)
        gy = cv2.Sobel(gray, cv2.CV_32F, 0, 1, ksize=3)
        return cv2.magnitude(gx, gy)

    @staticmethod
    def to_color(frame):
        return cv2.GaussianBlur(frame, (7, 7), 0)

    def set_background(self, frame):
        self.background = self.to_gray(frame)
        self.background_color = self.to_color(frame)
        self.bg_edges = self.edges(self.background)
        self.prev_gray = None

    def flip_state(self):
        if self.background is not None:
            self.background = cv2.flip(self.background, 1)
            if self.background_color is not None:
                self.background_color = cv2.flip(self.background_color, 1)
            self.bg_edges = self.edges(self.background)
        self.prev_gray = None

    def is_ghost(self, contour, cur_edges):
        """残影 = 轮廓那一圈在"背景"里有清楚的边，现在画面里却没有。
        也就是说东西在拍背景时在，现在已经拿走了。真的沙具正好相反：现在有边，背景里没有。"""
        x, y, bw, bh = cv2.boundingRect(contour)
        h, w = cur_edges.shape
        x0, y0 = max(x - 4, 0), max(y - 4, 0)
        x1, y1 = min(x + bw + 4, w), min(y + bh + 4, h)
        band = np.zeros((y1 - y0, x1 - x0), np.uint8)
        cv2.drawContours(band, [contour], -1, 255, 5, offset=(-x0, -y0))
        m = band > 0
        if not m.any():
            return False
        cur = float(cur_edges[y0:y1, x0:x1][m].mean())
        bg = float(self.bg_edges[y0:y1, x0:x1][m].mean())
        return bg > 2.0 * cur

    def heal_background(self, contour, gray):
        """把残影那块的背景换成现在的画面。"""
        m = np.zeros(gray.shape, np.uint8)
        cv2.drawContours(m, [contour], -1, 255, -1)
        m = cv2.dilate(m, self.kernel, iterations=3) > 0
        self.background[m] = gray[m]
        if self.cur_color is not None and self.background_color is not None:
            self.background_color[m] = self.cur_color[m]
        self.bg_edges = self.edges(self.background)
        now = time.time()
        if now - self._last_heal_msg > 1.0:
            print("[背景] 发现残影（拍背景时在、后来拿走的东西），已自动补好")
            self._last_heal_msg = now

    def object_mask(self, gray):
        """和背景比亮度差很多的地方。原来只认"比背景暗"，比背景亮的沙具会被当成沙子。"""
        if self.polarity == "dark":
            diff = cv2.subtract(self.background, gray)
        elif self.polarity == "light":
            diff = cv2.subtract(gray, self.background)
        else:
            diff = cv2.absdiff(gray, self.background)
            if self.cur_color is not None and self.background_color is not None:
                # 亮度和背景差不多、但颜色不一样的东西（比如棕色桌面上的红色底座）也要看到
                diff = np.maximum(diff, cv2.absdiff(self.cur_color, self.background_color).max(axis=2))
        _, mask = cv2.threshold(diff, self.obj_thresh, 255, cv2.THRESH_BINARY)
        mask = cv2.morphologyEx(mask, cv2.MORPH_OPEN, self.kernel)
        mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, self.kernel, iterations=2)
        return mask

    def find_candidates(self, gray):
        """和背景差很多的一块块 = 可能是沙具。没算上的记在 self.rejected 里，附上原因。"""
        mask = self.object_mask(gray)
        contours, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
        h, w = gray.shape
        self.n_contours = len(contours)
        out, rejected = [], []
        cur_edges = self.edges(gray) if contours and self.heal else None
        for c in contours:
            area = cv2.contourArea(c) / (w * h)
            if cur_edges is not None and area >= self.min_obj and self.is_ghost(c, cur_edges):
                self.heal_background(c, gray)
                continue
            x, y, bw, bh = cv2.boundingRect(c)
            m = cv2.moments(c)
            if m["m00"] == 0:
                continue
            cx, cy = m["m10"] / m["m00"] / w, m["m01"] / m["m00"] / h
            reason = None
            if area < self.min_obj:
                reason = f"太小（小于 --min-obj {self.min_obj}）"
            elif area > self.max_obj:
                reason = f"太大（超过 --max-obj {self.max_obj}）"
            elif not self.keep_edge and (x <= 1 or y <= 1 or x + bw >= w - 1 or y + bh >= h - 1):
                reason = "碰到画面边（加 --keep-edge 就算上）"
            if reason:
                rejected.append({"area": area, "x": cx, "y": cy, "reason": reason})
                continue
            out.append({"contour": c, "area": area, "x": cx, "y": cy})
        self.rejected = sorted(rejected, key=lambda r: r["area"], reverse=True)
        return out

    def find_figures(self, hsv):
        h, w = hsv.shape[:2]
        found = {}
        all_mask = np.zeros((h, w), np.uint8)
        for name, ranges in COLORS.items():
            mask = np.zeros((h, w), np.uint8)
            for lo, hi in ranges:
                mask |= cv2.inRange(hsv, np.array(lo, np.uint8), np.array(hi, np.uint8))
            mask = cv2.morphologyEx(mask, cv2.MORPH_OPEN, self.kernel)
            mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, self.kernel)
            contours, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
            blobs = []
            for c in contours:
                area = cv2.contourArea(c) / (w * h)
                if area < self.min_obj or area > self.max_obj:
                    continue
                m = cv2.moments(c)
                if m["m00"] == 0:
                    continue
                blobs.append({"x": m["m10"] / m["m00"] / w, "y": m["m01"] / m["m00"] / h,
                              "area": area, "contour": c})
            blobs.sort(key=lambda b: b["x"])
            found[name] = blobs
            all_mask |= mask
        return found, all_mask

    def read_sand(self, gray, exclude):
        diff = cv2.absdiff(gray, self.background)
        _, changed = cv2.threshold(diff, self.diff_thresh, 255, cv2.THRESH_BINARY)
        changed[exclude > 0] = 0
        changed = cv2.morphologyEx(changed, cv2.MORPH_OPEN, self.kernel)

        h, w = changed.shape
        g = self.grid
        vals = np.empty(g * g, np.float32)
        for r in range(g):
            for c in range(g):
                cell = changed[r * h // g:(r + 1) * h // g, c * w // g:(c + 1) * w // g]
                vals[r * g + c] = np.count_nonzero(cell) / cell.size
        total = np.count_nonzero(changed) / changed.size

        motion = 0.0
        if self.prev_gray is not None and self.prev_gray.shape == gray.shape:
            md = cv2.absdiff(gray, self.prev_gray)
            motion = np.count_nonzero(md > self.diff_thresh) / md.size
        self.prev_gray = gray

        s = self.smooth
        self.grid_vals = s * self.grid_vals + (1 - s) * vals
        self.total = s * self.total + (1 - s) * total
        self.motion = s * self.motion + (1 - s) * motion
        return changed

    def process(self, frame, library, use_colors, tracker=None, now=None):
        gray = self.to_gray(frame)
        self.cur_color = self.to_color(frame)
        if self.background is None or self.background.shape != gray.shape:
            self.background = gray.copy()
            self.background_color = self.cur_color.copy()
            self.bg_edges = self.edges(self.background)
        hsv = cv2.cvtColor(frame, cv2.COLOR_BGR2HSV)
        exclude = np.zeros(gray.shape, np.uint8)

        figures = {}
        if use_colors:
            figures, fig_mask = self.find_figures(hsv)
            exclude |= fig_mask

        candidates = self.find_candidates(gray)
        objects = {}
        for c in candidates:
            c["color"] = color_signature(hsv, c["contour"])
            c["name"], c["closest"], c["score"] = library.match(c["contour"], c["area"], c["color"])
            if c["name"]:
                objects.setdefault(c["name"], []).append(c)
                cv2.drawContours(exclude, [c["contour"]], -1, 255, -1)
        for blobs in objects.values():
            blobs.sort(key=lambda b: b["x"])
        self.track_events = []
        if tracker is not None:
            self.track_events = tracker.update(candidates, time.time() if now is None else now)
            for c in candidates:      # 已经算成"物"的东西不再算进沙子
                if c["track"] and c["track"]["slot"] and not c["name"]:
                    cv2.drawContours(exclude, [c["contour"]], -1, 255, -1)

        exclude = cv2.dilate(exclude, self.kernel, iterations=3)
        changed = self.read_sand(gray, exclude)
        return hsv, figures, candidates, objects, changed


# ---------- 发 OSC ----------
class Messenger:
    def __init__(self, osc, hold, web=None, together=0.3):
        self.osc = osc
        self.together = together   # 同名的两个沙具离多近算"放在一起"（占画面比例）
        self.web = web          # 可选: 把 /person/* 同时直接发给 Lyria 网页的 server.js
        self.stab = Stabilizer(hold)
        self.last_pos = {}

    def _send(self, kind, address, *args):
        self.osc.send(address, *args)
        if self.web is not None and kind == "person":
            self.web.send(address, *args)

    def track_events(self, events, tracker):
        """人/物 放上、拿走: 立刻发，带编号。"""
        for kind, what, t in events:
            label = "人" if kind == "person" else "物"
            if what == "on":
                self._send(kind, f"/{kind}/on", t["slot"], t["x"], t["y"])
                print(f"[{label}] {t['slot']} 号放上了  x={t['x']:.2f} y={t['y']:.2f}")
            else:
                self._send(kind, f"/{kind}/off", t["slot"])
                print(f"[{label}] {t['slot']} 号拿走了")
        for kind in {e[0] for e in events}:
            self._send(kind, f"/{kind}/count", len(tracker.confirmed(kind)))

    def track_stream(self, tracker):
        for t in tracker.confirmed():
            self.osc.send(f"/{t['kind']}", t["slot"], t["x"], t["y"], t["area"])

    def events(self, objects, names, figures):
        """每一帧都调用: 放上/拿走 的事件立刻发。"""
        for name in sorted(set(names) | set(objects)):
            blobs = objects.get(name, [])
            old, new = self.stab.update("obj/" + name, len(blobs))
            if new != old:
                self.osc.send(f"/object/{name}/count", new)
                if new > old and blobs:
                    prev = self.last_pos.get(name, [])
                    b = max(blobs, key=lambda b: min([math.hypot(b["x"] - px, b["y"] - py)
                                                      for px, py in prev] or [1.0]))
                    self.osc.send(f"/object/{name}/on", b["x"], b["y"])
                    print(f"[沙具] {name} 放上了  x={b['x']:.2f} y={b['y']:.2f}")
                elif new < old:
                    self.osc.send(f"/object/{name}/off")
                    print(f"[沙具] {name} 拿走了")
            if new == len(blobs):
                self.last_pos[name] = [(b["x"], b["y"]) for b in blobs]
            near = int(any(math.hypot(a["x"] - b["x"], a["y"] - b["y"]) < self.together
                           for i, a in enumerate(blobs) for b in blobs[i + 1:]))
            old_t, new_t = self.stab.update("together/" + name, near)
            if new_t != old_t:
                self.osc.send(f"/object/{name}/together", new_t)
                print(f"[沙具] {name} " + ("放在一起了" if new_t else "分开了"))
        for name, blobs in figures.items():
            old, new = self.stab.update("fig/" + name, len(blobs))
            if new != old:
                self.osc.send(f"/figure/{name}/count", new)
                print(f"[颜色] {name}: {new}")

    def stream(self, reader, objects, figures):
        """连续的数据，按 --rate 限速发。"""
        self.osc.send("/sand/total", reader.total)
        self.osc.send("/sand/motion", reader.motion)
        self.osc.send("/sand/grid", *[float(v) for v in reader.grid_vals])
        for name, blobs in objects.items():
            for i, b in enumerate(blobs):
                self.osc.send(f"/object/{name}", i, b["x"], b["y"], b["area"])
        for name, blobs in figures.items():
            for i, b in enumerate(blobs):
                self.osc.send(f"/figure/{name}", i, b["x"], b["y"], b["area"])


# ---------- 画面 ----------
def put_label(img, text, org, color):
    (tw, th), _ = cv2.getTextSize(text, cv2.FONT_HERSHEY_SIMPLEX, 0.5, 1)
    x, y = org
    cv2.rectangle(img, (x - 2, y - th - 4), (x + tw + 2, y + 4), (0, 0, 0), -1)
    cv2.putText(img, text, (x, y), cv2.FONT_HERSHEY_SIMPLEX, 0.5, color, 1, cv2.LINE_AA)


def draw(frame, reader, candidates, figures, changed, show_sand, status, highlight=None):
    vis = frame.copy()
    if show_sand:
        m = changed > 0
        tint = np.zeros_like(vis)
        tint[:, :] = SAND_BGR
        vis[m] = (vis[m] * 0.5 + tint[m] * 0.5).astype(np.uint8)
    h, w = vis.shape[:2]
    g = reader.grid
    for i in range(1, g):
        cv2.line(vis, (i * w // g, 0), (i * w // g, h), (200, 200, 200), 1)
        cv2.line(vis, (0, i * h // g), (w, i * h // g), (200, 200, 200), 1)
    for r in range(g):
        for c in range(g):
            v = reader.grid_vals[r * g + c]
            cv2.putText(vis, f"{v:.2f}", (c * w // g + 4, r * h // g + 16),
                        cv2.FONT_HERSHEY_SIMPLEX, 0.45, (255, 255, 255), 1, cv2.LINE_AA)
    for c in candidates:
        p = (int(c["x"] * w), int(c["y"] * h))
        t = c.get("track")
        if t and t["slot"]:
            color = OBJ_BGR if t["kind"] == "person" else THING_BGR
            cv2.drawContours(vis, [c["contour"]], -1, color, 2)
            put_label(vis, f"{t['kind']} {t['slot']}", (p[0] + 6, p[1]), color)
        elif c.get("name"):
            cv2.drawContours(vis, [c["contour"]], -1, OBJ_BGR, 2)
            put_label(vis, c["name"], (p[0] + 6, p[1]), OBJ_BGR)
        else:
            cv2.drawContours(vis, [c["contour"]], -1, UNKNOWN_BGR, 1)
            label = "?" if c.get("score") is None else f"? {c['closest']} {c['score']:.2f}"
            put_label(vis, label, (p[0] + 6, p[1]), UNKNOWN_BGR)
    for name, blobs in figures.items():
        for i, b in enumerate(blobs):
            cv2.drawContours(vis, [b["contour"]], -1, DRAW_BGR[name], 2)
            p = (int(b["x"] * w), int(b["y"] * h))
            put_label(vis, f"{name} {i}", (p[0] + 6, p[1] - 10), DRAW_BGR[name])
    if highlight is not None:
        cv2.drawContours(vis, [highlight["contour"]], -1, (255, 255, 255), 3)
    cv2.putText(vis, status, (8, h - 10), cv2.FONT_HERSHEY_SIMPLEX, 0.45,
                (255, 255, 255), 1, cv2.LINE_AA)
    return vis


def camera_backend():
    return cv2.CAP_AVFOUNDATION if sys.platform == "darwin" else cv2.CAP_ANY


def list_cameras(max_index=6):
    print("正在找相机……")
    for i in range(max_index):
        cap = cv2.VideoCapture(i, camera_backend())
        ok, frame = cap.read() if cap.isOpened() else (False, None)
        if ok:
            print(f"  相机 {i}: {frame.shape[1]}x{frame.shape[0]}")
        cap.release()
    print("用 --camera <编号> 打开。iPhone（连续互通相机）通常不是 0。")


def explain_nothing(reader):
    """教不到时，说清楚是哪一步把东西挡掉了。"""
    print("[教] 没看到能教的东西。")
    seen = [r for r in reader.rejected if r["area"] >= reader.min_obj * 0.25][:3]
    if seen:
        for r in seen:
            print(f"  - x={r['x']:.2f} y={r['y']:.2f} 有一块（大小 {r['area']:.4f}），没算: {r['reason']}")
    else:
        mode = {"dark": "比背景暗", "light": "比背景亮", "both": "和背景亮度差"}[reader.polarity]
        print(f"  - 画面里没有{mode}超过 {reader.obj_thresh} 的地方。")
        print("    可能是拍背景时它已经在上面了（拿走 → 在预览窗口按 b → 再放上），"
              "或者它和背景太像（试试 --obj-thresh 20）。")
    print("  按键要在预览窗口里按，别在编辑器里按。")


def teach(library, candidates, show, reader, ask=input, name=None):
    if not candidates:
        explain_nothing(reader)
        return
    c = max(candidates, key=lambda c: c["area"])
    if len(candidates) > 1:
        print(f"[教] 画面里有 {len(candidates)} 个东西，教的是最大的那个（白色粗框）。")
    show(c)
    raw = name or ask("[教] 这是什么？人物请输入 person，回车（直接回车 = 取消）: ").strip()
    if not raw:
        print("[教] 取消了")
        return
    name = re.sub(r"[^A-Za-z0-9_-]", "", raw.replace(" ", "_"))
    if not name:
        print("[教] 名字请用英文字母或数字（要放进 OSC 地址里），没记。")
        return
    library.teach(name, c["contour"], c["area"], c.get("color"))
    print(f"[教] 记住了: {name}（{name} 现在有 {library.count(name)} 个样本）。回到预览窗口继续。")


def main():
    ap = argparse.ArgumentParser(description="OpenCV 读沙盘 → OSC → Max")
    ap.add_argument("--camera", type=int, default=0, help="相机编号（先用 --list 看）")
    ap.add_argument("--list", action="store_true", help="列出能打开的相机")
    ap.add_argument("--image", help="用一张图片代替相机（测试用）")
    ap.add_argument("--background", help="配合 --image：背景图")
    ap.add_argument("--host", default="127.0.0.1", help="Max 所在电脑的 IP")
    ap.add_argument("--port", type=int, default=7400, help="Max 里 udpreceive 的端口")
    ap.add_argument("--objects-file", default=os.path.join(HERE, "objects.json"),
                    help="教过的沙具存在哪")
    ap.add_argument("--match", type=float, default=0.2,
                    help="认沙具的严格程度: 越小越严（认错少但可能认不出），越大越松")
    ap.add_argument("--obj-thresh", type=int, default=35, help="和背景差多少才算沙具，越小越灵敏")
    ap.add_argument("--polarity", choices=["both", "dark", "light"], default="both",
                    help="沙具比背景暗(dark)、亮(light)还是都认(both，默认)。"
                         "推沙子也被当成沙具时，改成只认沙具那一种")
    ap.add_argument("--min-obj", type=float, default=0.002, help="沙具最小（占画面比例），更小的当噪点")
    ap.add_argument("--max-obj", type=float, default=0.2, help="沙具最大（占画面比例），更大的不算")
    ap.add_argument("--keep-edge", action="store_true", help="碰到画面边的东西也算（默认不算，过滤手）")
    ap.add_argument("--no-heal", action="store_true",
                    help="关掉残影自动修补（默认开: 拍背景时在、后来拿走的东西会自动从背景里补掉）")
    ap.add_argument("--person-names", default="person,human",
                    help="哪些教过的名字算人（逗号分开）。其他看到的东西都算物")
    ap.add_argument("--all-people", action="store_true",
                    help="看到的每个东西都算人（不用教，认不认得出都一样）")
    ap.add_argument("--max-people", type=int, default=4, help="最多同时几个人（= Lyria 的人物轨道数）")
    ap.add_argument("--max-things", type=int, default=8, help="最多同时几个物")
    ap.add_argument("--settle", type=float, default=1.0,
                    help="物要静止几秒才算放上（防止推沙子时的沙堆被当成物）")
    ap.add_argument("--together", type=float, default=0.3,
                    help="同名的两个沙具离多近算放在一起（占画面比例，0.3 约三分之一个画面）")
    ap.add_argument("--web-port", type=int, default=0,
                    help="把 /person/* 同时直接发到这个端口（server.js 收 OSC 的端口），不用经过 Max")
    ap.add_argument("--colors", action="store_true", help="同时开颜色识别")
    ap.add_argument("--grid", type=int, default=4, help="沙盘分成 N x N 格")
    ap.add_argument("--thresh", type=int, default=25, help="沙子变化的灵敏度，越小越灵敏")
    ap.add_argument("--smooth", type=float, default=0.6, help="平滑 0-0.95")
    ap.add_argument("--hold", type=int, default=5, help="连续几帧都看到才算放上/拿走（防闪）")
    ap.add_argument("--rate", type=float, default=30, help="连续数据每秒最多发几次")
    ap.add_argument("--mirror", action="store_true", help="一开始就左右镜像")
    ap.add_argument("--no-window", action="store_true", help="不开预览窗口")
    args = ap.parse_args()

    if args.list:
        list_cameras()
        return

    library = ObjectLibrary(args.objects_file, match_thresh=args.match)
    if library.items:
        print(f"[教] 已经教过: " + ", ".join(f"{n}({library.count(n)})" for n in library.names()))
    else:
        print("[教] 还没教过沙具。放一个上去按 t 开始教。")

    osc = OSCSender(args.host, args.port)
    web = OSCSender(args.host, args.web_port) if args.web_port else None
    messenger = Messenger(osc, args.hold, web, args.together)
    tracker = Tracker(person_names=[n.strip() for n in args.person_names.split(",") if n.strip()],
                      max_people=args.max_people, max_things=args.max_things,
                      settle_thing=args.settle, settle_person=args.settle if args.all_people else 0.5,
                      all_people=args.all_people)
    reader = SandReader(grid=args.grid, diff_thresh=args.thresh, obj_thresh=args.obj_thresh,
                        min_obj=args.min_obj, max_obj=args.max_obj, keep_edge=args.keep_edge,
                        smooth=args.smooth, polarity=args.polarity, heal=not args.no_heal)
    mirror, show_sand = args.mirror, True

    still = cap = None
    if args.image:
        still = cv2.imread(args.image)
        if still is None:
            sys.exit(f"读不了图片: {args.image}")
        bg = cv2.imread(args.background) if args.background else still
        if bg is None:
            sys.exit(f"读不了背景图: {args.background}")
        reader.smooth = 0.0
        reader.set_background(reader.prepare(bg, mirror))
    else:
        cap = cv2.VideoCapture(args.camera, camera_backend())
        if not cap.isOpened():
            sys.exit(f"打不开相机 {args.camera}。先试 --list 看编号；Mac 上还要在 "
                     "系统设置 → 隐私与安全性 → 相机 里允许你用的终端/编辑器。")

    if still is not None and args.no_window:   # 测试用: 处理一张图就退出
        frame = reader.prepare(still, mirror)
        _, figures, cands, objects, _ = reader.process(frame, library, args.colors)
        messenger.stream(reader, objects, figures)
        print(f"sand total={reader.total:.3f}  grid={[round(float(v), 2) for v in reader.grid_vals]}")
        for c in cands:
            sc = "-" if c["score"] is None else f"{c['score']:.3f}"
            print(f"  candidate x={c['x']:.2f} y={c['y']:.2f} size={c['area']:.4f} "
                  f"-> {c['name'] or '?'} (closest {c['closest']}, score {sc})")
        if not cands:
            explain_nothing(reader)
        return

    win = "sandplay-cv"
    click = {"pt": None}
    if not args.no_window:
        cv2.namedWindow(win)
        cv2.setMouseCallback(win, lambda e, x, y, f, p: p.update(pt=(x, y))
                             if e == cv2.EVENT_LBUTTONDOWN else None, click)

    print(f"OSC → {args.host}:{args.port}   t 教, u 撤销, x 全部忘掉, b 重拍背景, m 镜像, g 叠加, q 退出")
    print("这些键可以在预览窗口里按，也可以在这个终端里输入再回车（比如: t person 回车）。")

    # 终端输入: 后台一行一行读，主循环里取出来当按键用
    typed = queue.Queue()

    def read_terminal():
        for line in sys.stdin:
            typed.put(line.strip())
    threading.Thread(target=read_terminal, daemon=True).start()

    def ask(prompt):
        print(prompt, end="", flush=True)
        return typed.get()
    frame_count, last_send, fps, t_prev = 0, 0.0, 0.0, time.time()
    warmup = 30 if cap is not None else 0
    last_slow = 0.0

    while True:
        if cap is not None:
            ok, raw = cap.read()
            if not ok:
                print("读不到画面了（相机断开？或者没给相机权限）", file=sys.stderr)
                break
        else:
            raw = still
        frame = reader.prepare(raw, mirror)
        frame_count += 1

        if frame_count == warmup:   # 相机刚打开时曝光不稳，等一下再自动拍背景
            reader.set_background(frame)
            print("[背景] 已自动拍好。如果拍的时候画面里有东西，拿走后按 b 重拍。")

        t_frame = time.time()
        hsv, figures, cands, objects, changed = reader.process(frame, library, args.colors, tracker)
        took = time.time() - t_frame
        if took > 0.2 and t_frame - last_slow > 2:      # 卡的时候说一声，方便找原因
            last_slow = t_frame
            print(f"[慢] 这一帧算了 {took:.2f} 秒（画面里有 {getattr(reader, 'n_contours', 0)} 块东西，"
                  f"其中 {len(cands)} 块算沙具）")
        messenger.events(objects, library.names(), figures)
        messenger.track_events(reader.track_events, tracker)

        now = time.time()
        fps = 0.9 * fps + 0.1 * (1.0 / max(now - t_prev, 1e-6))
        t_prev = now
        if now - last_send >= 1.0 / args.rate:
            messenger.stream(reader, objects, figures)
            messenger.track_stream(tracker)
            last_send = now

        if click["pt"] is not None:
            x, y = click["pt"]
            patch = hsv[max(y - 2, 0):y + 3, max(x - 2, 0):x + 3].reshape(-1, 3)
            hh, ss, vv = patch.mean(axis=0).astype(int)
            print(f"[HSV] ({x},{y}) H={hh} S={ss} V={vv}")
            click["pt"] = None

        if args.no_window:
            continue
        status = (f"OSC {args.host}:{args.port} | mirror {'on' if mirror else 'off'} | "
                  f"obj {reader.polarity} | taught {len(library.names())} | {fps:.0f} fps")
        cv2.imshow(win, draw(frame, reader, cands, figures, changed, show_sand, status))
        key = cv2.waitKey(1) & 0xFF
        teach_name = None
        if key == 255 and not typed.empty():      # 没按键 → 看终端里有没有输入
            words = typed.get().split()
            if words and words[0].lower() in ("t", "u", "x", "b", "m", "g", "q"):
                key = ord(words[0].lower())
                teach_name = words[1] if len(words) > 1 else None
            elif words:
                print("没看懂。可以输入: t（教）, t 名字, u, x, b, m, g, q")
        if key in (ord("q"), 27):
            break
        elif key == ord("t"):
            def show(c):
                cv2.imshow(win, draw(frame, reader, cands, figures, changed, show_sand,
                                     "TEACHING - type the name in the terminal", highlight=c))
                cv2.waitKey(1)
            teach(library, cands, show, reader, ask, teach_name)
        elif key == ord("x"):
            print(f"[教] 全部忘掉了（{library.clear()} 个样本）。现在可以重新教。")
        elif key == ord("u"):
            name = library.undo()
            print(f"[教] 撤销了一个 {name} 的样本" if name else "[教] 没有可以撤销的")
        elif key == ord("b"):
            reader.set_background(frame)
            print("[背景] 已重拍")
        elif key == ord("m"):
            mirror = not mirror
            reader.flip_state()
            print(f"[镜像] {'开' if mirror else '关'}")
        elif key == ord("g"):
            show_sand = not show_sand

    if cap is not None:
        cap.release()
    cv2.destroyAllWindows()


if __name__ == "__main__":
    main()