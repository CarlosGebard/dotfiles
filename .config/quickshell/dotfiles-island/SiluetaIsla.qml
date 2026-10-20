// Adapted from rhythmcreative/hyprland (GPL-3.0-or-later).
// Source: https://github.com/rhythmcreative/hyprland

import QtQuick
import QtQuick.Shapes

Shape {
    id: silhouette

    property real wing: 16
    property real cornerRadius: 16
    property color fill: "#16181d"

    antialiasing: true
    layer.enabled: true
    layer.samples: 8

    ShapePath {
        id: path
        fillColor: silhouette.fill
        strokeWidth: 0

        readonly property real wingSize: Math.max(0, Math.min(silhouette.wing, silhouette.height / 2, silhouette.width / 6))
        readonly property real radius: Math.max(0, Math.min(silhouette.cornerRadius, silhouette.height / 2, silhouette.width / 3 - wingSize))

        startX: 0
        startY: 0

        PathArc {
            x: path.wingSize
            y: path.wingSize
            radiusX: path.wingSize
            radiusY: path.wingSize
            direction: PathArc.Clockwise
        }

        PathLine { x: path.wingSize; y: silhouette.height - path.radius }
        PathArc {
            x: path.wingSize + path.radius
            y: silhouette.height
            radiusX: path.radius
            radiusY: path.radius
            direction: PathArc.Counterclockwise
        }

        PathLine { x: silhouette.width - path.wingSize - path.radius; y: silhouette.height }
        PathArc {
            x: silhouette.width - path.wingSize
            y: silhouette.height - path.radius
            radiusX: path.radius
            radiusY: path.radius
            direction: PathArc.Counterclockwise
        }

        PathLine { x: silhouette.width - path.wingSize; y: path.wingSize }
        PathArc {
            x: silhouette.width
            y: 0
            radiusX: path.wingSize
            radiusY: path.wingSize
            direction: PathArc.Clockwise
        }
        PathLine { x: 0; y: 0 }
    }
}
