// SPDX-FileCopyrightText: 2026 anugrandy
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Shapes

Shape {
    id: band

    property string path: "M 0 0"
    property color tone: "transparent"
    property bool curve: true

    preferredRendererType: curve ? Shape.CurveRenderer : Shape.GeometryRenderer

    ShapePath {
        strokeColor: "transparent"
        fillColor: band.tone
        fillRule: ShapePath.OddEvenFill
        PathSvg { path: band.path }
    }
}
