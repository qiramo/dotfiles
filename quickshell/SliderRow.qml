import QtQuick

Rectangle {
	id: row

	property string icon
	property string label
	property real value: 0 // percent
	property real minimum: 0
	property bool off: false
	property bool selected: false
	readonly property bool dragging: mouse.pressed

	signal changed(real value)
	signal hovered
	signal iconClicked

	function nudge(step) {
		changed(Math.max(minimum, Math.min(100, Math.round(value) + step)));
	}

	height: 48
	radius: 8
	color: selected ? Theme.selection : "transparent"

	HoverHandler {
		onHoveredChanged: if (hovered) row.hovered()
	}

	WheelHandler {
		acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
		onWheel: event => {
			if (event.angleDelta.y !== 0)
				row.nudge(event.angleDelta.y > 0 ? 2 : -2);
		}
	}

	Text {
		id: iconText
		anchors.verticalCenter: parent.verticalCenter
		x: 14
		width: 24
		text: row.icon
		color: row.off ? Theme.faint : row.selected ? Theme.accent : Theme.dim
		font.family: Theme.iconFont
		font.pixelSize: 20

		TapHandler {
			onTapped: row.iconClicked()
		}
	}

	Item {
		id: track
		anchors.left: iconText.right
		anchors.leftMargin: 12
		anchors.right: valueText.left
		anchors.rightMargin: 12
		height: parent.height

		readonly property real fraction: Math.max(0, Math.min(1, row.value / 100))

		Rectangle {
			anchors.verticalCenter: parent.verticalCenter
			width: parent.width
			height: 4
			radius: 2
			color: Theme.track
		}

		Rectangle {
			anchors.verticalCenter: parent.verticalCenter
			width: parent.width * track.fraction
			height: 4
			radius: 2
			color: row.off ? Theme.faint : Theme.accent
		}

		Rectangle {
			anchors.verticalCenter: parent.verticalCenter
			x: (parent.width - width) * track.fraction
			width: 12
			height: 12
			radius: 6
			color: row.off ? Theme.faint : Theme.text
		}

		MouseArea {
			id: mouse
			anchors.fill: parent
			preventStealing: true

			function apply(x) {
				const percent = Math.round(x / width * 100);
				row.changed(Math.max(row.minimum, Math.min(100, percent)));
			}

			onPressed: event => apply(event.x)
			onPositionChanged: event => apply(event.x)
		}
	}

	Text {
		id: valueText
		anchors.verticalCenter: parent.verticalCenter
		anchors.right: parent.right
		anchors.rightMargin: 14
		width: 48
		horizontalAlignment: Text.AlignRight
		text: row.label
		color: row.off ? Theme.faint : Theme.text
		font.family: Theme.font
		font.pixelSize: 13
	}
}
