import Quickshell

ShellRoot {
	Variants {
		model: Quickshell.screens

		Wallpaper {
			required property var modelData
			screen: modelData
		}
	}

	Variants {
		model: Quickshell.screens

		Clock {
			required property var modelData
			screen: modelData
		}
	}

	Menu {}
}
