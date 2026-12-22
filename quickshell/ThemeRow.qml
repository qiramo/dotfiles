import QtQuick

// Shows the current theme. A click opens the list of themes.
Rectangle {
	id: row

	property bool selected: false
	property bool open: false

	signal hovered
	signal clicked

	height: 48
	radius: 8
	color: selected ? Theme.selection : "transparent"

	HoverHandler {
		onHoveredChanged: if (hovered) row.hovered()
	}

	TapHandler {
		onTapped: row.clicked()
	}

	Text {
		id: iconText
		anchors.verticalCenter: parent.verticalCenter
		x: 14
		width: 24
		text: String.fromCodePoint(0xf03d8)
		color: row.selected ? Theme.accent : Theme.dim
		font.family: Theme.iconFont
		font.pixelSize: 20
	}

	Text {
		anchors.left: iconText.right
		anchors.leftMargin: 12
		anchors.verticalCenter: parent.verticalCenter
		text: Theme.name
		color: Theme.text
		font.family: Theme.font
		font.pixelSize: 13
	}

	ThemeDots {
		anchors.right: arrow.left
		anchors.rightMargin: 12
		anchors.verticalCenter: parent.verticalCenter
		values: Theme.values
	}

	Text {
		id: arrow
		anchors.right: parent.right
		anchors.rightMargin: 12
		anchors.verticalCenter: parent.verticalCenter
		text: String.fromCodePoint(row.open ? 0xf0143 : 0xf0140)
		color: row.selected ? Theme.text : Theme.dim
		font.family: Theme.iconFont
		font.pixelSize: 16
	}
}
