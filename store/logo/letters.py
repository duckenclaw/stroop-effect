"""Ultra-heavy block letters, 100 units high: solid tiles with thin slits instead of counters."""
import math
from shapely.geometry import Polygon, Point, box
from shapely.ops import unary_union, transform
from shapely import affinity, segmentize
W, H, G = 88, 100, 9  # tile width, height, slit
def rbox(x0, y0, x1, y1, r):
    return box(x0 + r, y0 + r, x1 - r, y1 - r).buffer(r, 24)
def slit(x0, y0, x1, y1):  # round ended slot
    m = (y0 + y1) / 2
    from shapely.geometry import LineString
    return LineString([(x0, m), (x1, m)]).buffer((y1 - y0) / 2, 16)
def vslit(x, y0, y1, w=G):
    from shapely.geometry import LineString
    return LineString([(x, y0), (x, y1)]).buffer(w / 2, 16)
R = 20
def hs(y, a, b): return slit(a, y - G / 2, b, y + G / 2)
def S():
    return rbox(0, 0, W, H, 26).difference(unary_union([hs(34, 36, W + 20), hs(66, -20, W - 36)]))
def T():
    return unary_union([rbox(0, 0, W, 42, 12), rbox(W/2 - 22, 0, W/2 + 22, H, 8)])
def Rr():
    body = unary_union([rbox(0, 0, W, 66, 26), box(0, 0, 40, 60), rbox(0, 0, 46, H, 6),
                        Polygon([(30, 50), (62, 50), (W + 2, H), (44, H)]).buffer(2)])
    return body.difference(unary_union([hs(33, 38, 54), Polygon([(38, H + 5), (46, 72), (56, H + 5)])]))
def P():
    return unary_union([rbox(0, 0, W, 68, 28), box(0, 0, 40, 60), rbox(0, 0, 44, H, 6)]).difference(hs(34, 40, 56))
def O():
    return affinity.scale(Point(W/2, H/2).buffer(50, 48), W/100, 1).difference(affinity.scale(Point(W/2, H/2).buffer(12, 32), .7, 1.3))
def E():
    return rbox(0, 0, W, H, 8).difference(unary_union([hs(33, 40, W + 20), hs(67, 40, W + 20)]))
def F():
    return rbox(0, 0, W, H, 8).difference(unary_union([hs(33, 40, W + 20), rbox(46, 67, W + 40, H + 40, 6)]))
def C():
    return affinity.scale(Point(W/2, H/2).buffer(50, 48), W/100, 1).difference(hs(50, 42, W + 20))
GL = dict(S=S, T=T, R=Rr, O=O, P=P, E=E, F=F, C=C)
def layout(gap=5, lead=6):
    """[(row, col, char, polygon)] in y-down units."""
    out = []
    for row, word in enumerate(("STROOP", "EFFECT")):
        for col, ch in enumerate(word):
            out.append((row, col, ch, affinity.translate(GL[ch](), col * (W + gap), row * (H + lead))))
    return out
def warp(g, f, step=2.5):
    return transform(lambda x, y: tuple(zip(*[f(a, b) for a, b in zip(x, y)])) if hasattr(x, '__len__') else f(x, y), segmentize(g, step)).buffer(0)
