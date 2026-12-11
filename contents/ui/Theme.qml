// SPDX-FileCopyrightText: 2026 anugrandy
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import org.kde.kirigami as Kirigami

QtObject {
    id: theme

    // ===== User settings (edit, then upgrade the package) =====
    // transparentMode: true = transparent, false = nearly solid
    // bgOpacity:       0.0 - 1.0 (transparent mode only)
    // accentMode:      "app" = per-app colors, "fixed" = fixedAccent, "plasma" = Plasma accent color
    // mouseHover / mouseWheel / mouseClick: choose how the mouse works
    // idleOpacity (further down): how dim the unselected icons are
    property bool transparentMode: true
    property real bgOpacity: 0.58
    readonly property string accentMode: "app"
    readonly property color fixedAccent: "#2b9af3"

    readonly property bool mouseClick: true
    readonly property bool mouseHover: false
    readonly property bool mouseWheel: false
    readonly property bool handleKeys: true
    readonly property bool curveRenderer: true

    readonly property var iconOverrides: [
    ]
    function iconOverride(title, iconName) {
        var t = String(title || "").toLowerCase();
        var n = String(iconName || "").toLowerCase();
        for (var i = 0; i < iconOverrides.length; ++i) {
            var m = String(iconOverrides[i].match || "").toLowerCase();
            if (m !== "" && (t.indexOf(m) >= 0 || n === m))
                return iconOverrides[i].icon;
        }
        return "";
    }

    readonly property real sizeGridUnits: 34
    readonly property real maxScreenWidth: 0.5
    readonly property real maxScreenHeight: 0.62
    readonly property real hoverArmDistance: 6
    readonly property real minIconFit: 0.45

    readonly property real canvasW: 620
    readonly property real canvasH: 570
    readonly property real side: 540
    readonly property real topY: 34
    readonly property real triH: side * Math.sqrt(3) / 2
    readonly property real inR: triH / 3
    readonly property real cx: 310
    readonly property real cy: topY + inR
    readonly property real innerScale: 0.5
    readonly property real outerRound: 16
    readonly property real innerRound: 10
    readonly property int cornerSteps: 14
    readonly property real edgeWidth: 1.2

    readonly property real iconSize: 44
    readonly property real iconClearance: 26    // min distance from icon center to the ring edges
    readonly property real selectedScale: 1.14
    readonly property real selectedLift: 2
    readonly property real haloFactor: 1.8
    readonly property real badgeSize: 19
    readonly property real badgeFont: 12

    readonly property real thumbW: 144
    readonly property real thumbRadius: 8
    readonly property real thumbBar: 3
    readonly property real thumbTopGap: 16
    readonly property real nameGap: 10
    readonly property real nameWidth: 130
    readonly property real nameFont: 15
    readonly property real titleGap: 22
    readonly property real titleWidth: 360
    readonly property real titleFont: 13
    readonly property real titlePadV: 7
    readonly property real titlePadH: 16
    readonly property real titleRadius: 18
    readonly property real shiftY: 6

    readonly property color defaultAccent: Kirigami.Theme.highlightColor
    readonly property color bodyBase: Qt.rgba(16 / 255, 19 / 255, 28 / 255, 1)
    readonly property color bodyColor: Qt.rgba(bodyBase.r, bodyBase.g, bodyBase.b, transparentMode ? Math.max(0, Math.min(1, bgOpacity)) : 0.94)
    readonly property real frostStrength: transparentMode ? 1 : 0.5
    readonly property color dividerColor: "#12ffffff"
    // Selected cell: soft gradient fill (inner -> outer edge) with a thin accent outline
    readonly property real cellAlphaInner: 0.06
    readonly property real cellAlphaOuter: 0.24
    readonly property real cellGradientRadius: 300
    readonly property real cellStrokeAlpha: 0.5
    readonly property real cellStrokeWidth: 1.25
    // Unselected icons are dimmed so the selected one stands out without extra glow
    readonly property real idleOpacity: 0.66
    readonly property var frostAlphas: [0.10, 0.02, 0.05]
    readonly property real auraAlpha: 0.09
    readonly property real auraRadius: 175
    readonly property real edgeStartAlpha: 0.30   // neutral white edge, top
    readonly property real edgeEndAlpha: 0.07     // neutral white edge, bottom
    readonly property real haloAlpha: 0.16
    readonly property color badgeBg: "#ffffff"
    readonly property color badgeText: "#111111"
    readonly property color nameColor: "#e7ebf4"
    readonly property color titleColor: "#b9c2d6"
    readonly property color thumbBg: "#14171f"
    readonly property color thumbBorder: "#1affffff"
    readonly property color pillBg: "#800e1119"
    readonly property color pillBorder: "#14ffffff"

    readonly property real animFactor: Math.max(0, Math.min(1.5, Kirigami.Units.longDuration / 200))
    readonly property int showDuration: Math.round(300 * animFactor)
    readonly property int colorDuration: Math.round(550 * animFactor)
    readonly property int cellDuration: Math.round(350 * animFactor)
    readonly property int zoomDuration: Math.round(350 * animFactor)
    readonly property int fadeDuration: Math.round(300 * animFactor)
    readonly property int rapidThresholdMs: 300
    readonly property var showCurve: [0.2, 0.9, 0.3, 1.0, 1.0, 1.0]
    readonly property var zoomCurve: [0.3, 1.6, 0.4, 1.0, 1.0, 1.0]
    readonly property real showStartScale: 0.93

    readonly property var outerPoly: rounded(1, outerRound, 0)
    readonly property var innerPoly: rounded(innerScale, innerRound, 0)
    readonly property string outerPath: pathOf(outerPoly)
    readonly property string ringPath: outerPath + " " + pathOf(innerPoly)
    readonly property string edgePath: band(1, outerRound, 0, edgeWidth) + " " + band(innerScale, innerRound, 0, edgeWidth)

    function verts(f) {
        var v = [[cx + side / 2, topY], [cx, topY + triH], [cx - side / 2, topY]];
        return v.map(p => [cx + (p[0] - cx) * f, cy + (p[1] - cy) * f]);
    }
    function normalAngle(a, b) {
        var mx = (a[0] + b[0]) / 2, my = (a[1] + b[1]) / 2;
        var nx = b[1] - a[1], ny = -(b[0] - a[0]);
        if (nx * (mx - cx) + ny * (my - cy) < 0) {
            nx = -nx;
            ny = -ny;
        }
        return Math.atan2(ny, nx);
    }
    function rounded(f, r, extra) {
        var R = inR * f;
        var core = verts(f).map(p => [cx + (p[0] - cx) * (R - r) / R, cy + (p[1] - cy) * (R - r) / R]);
        var rr = Math.max(0, r + extra), out = [];
        for (var i = 0; i < 3; ++i) {
            var p = core[(i + 2) % 3], v = core[i], q = core[(i + 1) % 3];
            var a1 = normalAngle(p, v), d = normalAngle(v, q) - a1;
            while (d > Math.PI) d -= 2 * Math.PI;
            while (d < -Math.PI) d += 2 * Math.PI;
            for (var k = 0; k <= cornerSteps; ++k) {
                var t = a1 + d * k / cornerSteps;
                out.push([v[0] + rr * Math.cos(t), v[1] + rr * Math.sin(t)]);
            }
        }
        return out;
    }
    function pathOf(poly) {
        var s = "";
        for (var i = 0; i < poly.length; ++i)
            s += (i === 0 ? "M " : " L ") + poly[i][0].toFixed(2) + " " + poly[i][1].toFixed(2);
        return s + " Z";
    }
    function band(f, r, from, to) {
        return pathOf(rounded(f, r, to)) + " " + pathOf(rounded(f, r, from));
    }
    function circleAt(x, y, r) {
        return "M " + (x - r) + " " + y
            + " A " + r + " " + r + " 0 1 1 " + (x + r) + " " + y
            + " A " + r + " " + r + " 0 1 1 " + (x - r) + " " + y + " Z";
    }
    function angleOf(x, y) {
        var g = Math.atan2(x - cx, -(y - cy)) * 180 / Math.PI;
        return g < 0 ? g + 360 : g;
    }
    function rayHit(poly, deg) {
        var t = deg * Math.PI / 180, dx = Math.sin(t), dy = -Math.cos(t), best = -1, hit = [cx, cy];
        for (var i = 0; i < poly.length; ++i) {
            var p = poly[i], q = poly[(i + 1) % poly.length];
            var ex = q[0] - p[0], ey = q[1] - p[1], px = p[0] - cx, py = p[1] - cy;
            var den = dx * ey - dy * ex;
            if (Math.abs(den) < 1e-9)
                continue;
            var tt = (px * ey - py * ex) / den, u = (px * dy - py * dx) / den;
            if (tt > 0 && u >= -1e-6 && u <= 1 + 1e-6 && (best < 0 || tt < best)) {
                best = tt;
                hit = [cx + dx * tt, cy + dy * tt];
            }
        }
        return hit;
    }
    function between(poly, a, span) {
        var list = [];
        for (var i = 0; i < poly.length; ++i) {
            var r = (angleOf(poly[i][0], poly[i][1]) - a + 720) % 360;
            if (r > 1e-6 && r < span - 1e-6)
                list.push({ r: r, p: poly[i] });
        }
        list.sort((m, n) => m.r - n.r);
        return list.map(m => m.p);
    }
    function inPoly(poly, x, y) {
        var c = false;
        for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
            var a = poly[i], b = poly[j];
            if ((a[1] > y) !== (b[1] > y) && x < (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]) + a[0])
                c = !c;
        }
        return c;
    }
    function inRing(x, y) {
        return inPoly(outerPoly, x, y) && !inPoly(innerPoly, x, y);
    }
    function centroid(poly) {
        var A = 0, x = 0, y = 0;
        for (var i = 0; i < poly.length; ++i) {
            var p = poly[i], q = poly[(i + 1) % poly.length], c = p[0] * q[1] - q[0] * p[1];
            A += c;
            x += (p[0] + q[0]) * c;
            y += (p[1] + q[1]) * c;
        }
        if (Math.abs(A) < 1e-6)
            return null;
        return [x / (3 * A), y / (3 * A)];
    }
    // Distance from a point to the closest edge of a closed polygon
    function edgeDistance(poly, x, y) {
        var best = 1e9;
        for (var i = 0; i < poly.length; ++i) {
            var a = poly[i], b = poly[(i + 1) % poly.length];
            var dx = b[0] - a[0], dy = b[1] - a[1];
            var len2 = dx * dx + dy * dy;
            var t = len2 > 0 ? ((x - a[0]) * dx + (y - a[1]) * dy) / len2 : 0;
            t = Math.max(0, Math.min(1, t));
            var ex = x - a[0] - t * dx, ey = y - a[1] - t * dy;
            var d = Math.sqrt(ex * ex + ey * ey);
            if (d < best)
                best = d;
        }
        return best;
    }
    // How far a point is from both edges of the ring (larger = more room for an icon)
    function clearance(x, y) {
        return Math.min(edgeDistance(outerPoly, x, y), edgeDistance(innerPoly, x, y));
    }
    function build(n) {
        var step = 360 / n, cells = [], div = "";
        for (var i = 0; i < n; ++i) {
            var a = ((n - 1 + i) % n) * step;
            var outer = [rayHit(outerPoly, a)].concat(between(outerPoly, a, step), [rayHit(outerPoly, a + step)]);
            var inner = [rayHit(innerPoly, a)].concat(between(innerPoly, a, step), [rayHit(innerPoly, a + step)]).reverse();
            var poly = outer.concat(inner);
            var c = centroid(poly);
            // Wide cells (few windows) have a centroid that sits too close to the inner edge.
            // In that case put the icon on the cell's middle ray, where the ring has the most room.
            if (!c || !inRing(c[0], c[1]) || clearance(c[0], c[1]) < iconClearance) {
                var o = rayHit(outerPoly, a + step / 2), q = rayHit(innerPoly, a + step / 2);
                var best = [(o[0] + q[0]) / 2, (o[1] + q[1]) / 2];
                var bestClear = clearance(best[0], best[1]);
                for (var m = 3; m <= 7; ++m) {
                    var f = m / 10;
                    var px = q[0] + (o[0] - q[0]) * f, py = q[1] + (o[1] - q[1]) * f;
                    var cl = clearance(px, py);
                    if (cl > bestClear) {
                        bestClear = cl;
                        best = [px, py];
                    }
                }
                if (!c || !inRing(c[0], c[1]) || bestClear > clearance(c[0], c[1]))
                    c = best;
            }
            cells.push({ path: pathOf(poly), cx: c[0], cy: c[1] });
        }
        if (n >= 2) {
            for (var k = 0; k < n; ++k) {
                var h = rayHit(outerPoly, k * step), g = rayHit(innerPoly, k * step);
                div += "M " + g[0].toFixed(2) + " " + g[1].toFixed(2) + " L " + h[0].toFixed(2) + " " + h[1].toFixed(2) + " ";
            }
        }
        return { cells: cells, dividers: div === "" ? "M 0 0" : div };
    }
    function cellAt(x, y, n) {
        if (n < 1 || !inPoly(outerPoly, x, y))
            return -2;
        if (inPoly(innerPoly, x, y))
            return -1;
        return (Math.floor(angleOf(x, y) / (360 / n)) + 1) % n;
    }
}
