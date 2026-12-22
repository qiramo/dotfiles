import QtQuick

// A preview of a theme's colors
Row {
	id: dots

	property var values: ({})

	spacing: 6

	Repeater {
		model: ["red", "yellow", "green", "blue", "magenta"]

		Rectangle {
			required property string modelData
			width: 10
			height: 10
			radius: 5
			color: "#" + (dots.values[modelData] ?? "808080")
		}
	}
}
