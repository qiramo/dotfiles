import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
	anchors {
		top: true
		bottom: true
		left: true
		right: true
	}

	color: Theme.background
	exclusionMode: ExclusionMode.Ignore
	mask: Region {}

	WlrLayershell.layer: WlrLayer.Background
	WlrLayershell.namespace: "wallpaper"

	Image {
		anchors.fill: parent
		source: "file://" + Quickshell.env("HOME") + "/.config/wallpaper.png"
		fillMode: Image.PreserveAspectCrop
		cache: false
		onStatusChanged: if (status === Image.Error) console.error("could not load the wallpaper")
	}
}
