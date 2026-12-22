import QtQuick

// The dropdown under the theme row
Rectangle {
	id: list

	property real maximumHeight: 400
	property alias index: view.currentIndex

	signal picked

	function show() {
		index = Theme.available.findIndex(entry => entry.id === Theme.current);
		view.positionViewAtIndex(index, ListView.Contain);
		visible = true;
	}

	function move(step) {
		index = Math.max(0, Math.min(view.count - 1, index + step));
	}

	function pick() {
		const entry = Theme.available[index];
		if (entry)
			Theme.use(entry.id);
		picked();
	}

	visible: false
	height: Math.min(view.contentHeight + 12, maximumHeight)
	radius: 8
	color: Theme.get("background")
	border.color: Theme.border
	border.width: 1

	ListView {
		id: view
		anchors.fill: parent
		anchors.margins: 6
		clip: true
		boundsBehavior: Flickable.StopAtBounds
		highlightMoveDuration: 0
		model: Theme.available

		delegate: Rectangle {
			id: entry

			required property int index
			required property var modelData
			readonly property bool current: modelData.id === Theme.current

			width: view.width
			height: 30
			radius: 6
			color: ListView.isCurrentItem ? Theme.selection : "transparent"

			Text {
				x: 40
				anchors.verticalCenter: parent.verticalCenter
				text: entry.modelData.values.name ?? entry.modelData.id
				color: entry.current ? Theme.accent : Theme.text
				font.family: Theme.font
				font.pixelSize: 13
			}

			ThemeDots {
				anchors.right: parent.right
				anchors.rightMargin: 34
				anchors.verticalCenter: parent.verticalCenter
				values: entry.modelData.values
			}

			// Follows the mouse only when it moves, not when the keys scroll the list
			MouseArea {
				anchors.fill: parent
				hoverEnabled: true
				onPositionChanged: view.currentIndex = entry.index
				onClicked: {
					view.currentIndex = entry.index;
					list.pick();
				}
			}
		}
	}
}
