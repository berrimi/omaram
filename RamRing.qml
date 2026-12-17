import QtQuick
import QtQuick.Shapes
import qs.Commons as Commons
import qs.Commons

Item {
  id: ring

  property real value: 0            // 0..100
  property color color: Commons.Color.foreground
  property bool critical: false
  property real lineWidth: Style.spacing.xs
  property color trackColor: Qt.rgba(color.r, color.g, color.b, 0.25)

  implicitWidth: Style.bar.iconSize
  implicitHeight: Style.bar.iconSize

  property real shown: value
  Behavior on shown { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
  Behavior on color { ColorAnimation { duration: 250 } }

  // BarIconContent already fits these bounds to Style.bar.iconSize; keep the
  // ring's own geometry at that target so the stroke stays additive.
  property real diameter: Math.min(width, height)
  readonly property real r: Math.max(0, (diameter - lineWidth) / 2)

  Shape {
    anchors.fill: parent
    preferredRendererType: Shape.CurveRenderer
    visible: !ring.critical

    // track
    ShapePath {
      fillColor: "transparent"
      strokeColor: ring.trackColor
      strokeWidth: ring.lineWidth
      PathAngleArc {
        centerX: ring.width / 2; centerY: ring.height / 2
        radiusX: ring.r; radiusY: ring.r
        startAngle: 0; sweepAngle: 360
      }
    }

    // value arc, starts at 12 o'clock
    ShapePath {
      fillColor: "transparent"
      strokeColor: ring.shown > 0.5 ? ring.color : "transparent"
      strokeWidth: ring.lineWidth
      capStyle: ShapePath.RoundCap
      PathAngleArc {
        centerX: ring.width / 2; centerY: ring.height / 2
        radiusX: ring.r; radiusY: ring.r
        startAngle: -90
        sweepAngle: 360 * ring.shown / 100
      }
    }
  }

  // critical: shape change, not just color
  Rectangle {
    anchors.centerIn: parent
    width: ring.diameter
    height: width
    radius: width / 2
    color: ring.color
    visible: ring.critical

    SequentialAnimation on opacity {
      running: ring.critical
      loops: Animation.Infinite
      NumberAnimation { to: 0.45; duration: 700 }
      NumberAnimation { to: 1.0; duration: 700 }
    }
  }
}
