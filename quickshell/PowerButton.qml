import QtQuick

Rectangle {
	id: button

	property string icon
	property bool selected: false
	property bool active: false // a toggle that is on, or an action waiting for confirmation

	signal hovered
	signal clicked

	height: 44
	radius: 8
	color: selected ? Theme.selection : "transparent"

	Text {
		anchors.centerIn: parent
		text: button.icon
		color: button.active ? Theme.accent : button.selected ? Theme.text : Theme.dim
		font.family: Theme.iconFont
		font.pixelSize: 20
	}

	HoverHandler {
		onHoveredChanged: if (hovered) button.hovered()
	}

	TapHandler {
		onTapped: button.clicked()
	}
}
