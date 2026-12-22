import QtQuick
import Quickshell
import Quickshell.Wayland

// Painted on the wallpaper, in the empty space she is looking towards
PanelWindow {
	anchors.right: true
	margins.right: 110
	implicitWidth: 200
	implicitHeight: 340

	color: "transparent"
	exclusionMode: ExclusionMode.Ignore
	mask: Region {}

	WlrLayershell.layer: WlrLayer.Bottom
	WlrLayershell.namespace: "clock"

	SystemClock {
		id: clock
		precision: SystemClock.Minutes
	}

	Item {
		id: face
		anchors.fill: parent

		Rectangle {
			id: line
			anchors.right: parent.right
			anchors.verticalCenter: parent.verticalCenter
			width: 1
			height: 280
			color: Theme.accent
		}

		Column {
			anchors.right: line.left
			anchors.rightMargin: 22
			anchors.verticalCenter: parent.verticalCenter

			Repeater {
				model: ["HH", "mm"]

				Text {
					required property string modelData
					anchors.right: parent.right
					text: Qt.formatDateTime(clock.date, modelData)
					color: Theme.clock
					font.family: Theme.font
					font.pixelSize: 116
					font.weight: Font.ExtraLight
					lineHeight: 0.85
				}
			}

			Text {
				anchors.right: parent.right
				topPadding: 14
				text: Qt.formatDateTime(clock.date, "dddd d MMMM").toLowerCase()
				color: Theme.clock
				font.family: Theme.font
				font.pixelSize: 13
			}
		}
	}
}
