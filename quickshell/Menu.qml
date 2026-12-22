import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Wayland

PanelWindow {
	id: menu

	property int row: 0 // 0 volume, 1 mic, 2 brightness, 3 theme, 4 power
	property int powerIndex: 0
	property string confirming: ""

	readonly property var sink: Pipewire.defaultAudioSink
	readonly property var audio: sink ? sink.audio : null
	readonly property real volume: audio ? audio.volume * 100 : 0
	readonly property bool muted: audio ? audio.muted : true

	readonly property var source: Pipewire.defaultAudioSource
	readonly property var micAudio: source ? source.audio : null
	readonly property real mic: micAudio ? micAudio.volume * 100 : 0
	readonly property bool micMuted: micAudio ? micAudio.muted : true

	property real brightness: 0
	property string wifi: ""
	property int battery: 0
	property string batteryState: ""
	property string batteryTime: ""
	property bool awake: false

	readonly property var actions: [
		{ name: "awake", icon: 0xf0176, label: awake ? "staying awake" : "stay awake" },
		{ name: "lock", icon: 0xf033e, label: "lock" },
		{ name: "sleep", icon: 0xf04b2, label: "sleep" },
		{ name: "restart", icon: 0xf0709, label: "restart", confirm: true },
		{ name: "shutdown", icon: 0xf0425, label: "shut down", confirm: true }
	]

	function glyph(code) {
		return String.fromCodePoint(code);
	}

	function timeLeft(state, [now, full, power]) {
		const energy = state === "Discharging" ? now : state === "Charging" ? full - now : 0;
		if (!(energy > 0 && power > 0))
			return "";
		const minutes = Math.round(energy / power * 60);
		return Math.floor(minutes / 60) + "h " + String(minutes % 60).padStart(2, "0") + "m";
	}

	function toggle() {
		if (!visible) {
			row = 0;
			powerIndex = 0;
			status.running = true;
			Theme.refresh();
		}
		visible = !visible;
	}

	function setLevel(target, value) {
		if (!target)
			return;
		target.muted = false;
		target.volume = value / 100;
	}

	function toggleMute(target) {
		if (target)
			target.muted = !target.muted;
	}

	function activate(index) {
		const action = actions[index];

		if (action.name === "awake") {
			awake = !awake;
		} else if (action.confirm && confirming !== action.name) {
			confirming = action.name;
		} else {
			visible = false;
			Quickshell.execDetached([Quickshell.env("HOME") + "/.config/hypr/power.sh", action.name]);
		}
	}

	function setBrightness(value) {
		brightness = value;
		brightnessWrite.start();
	}

	visible: false
	color: "transparent"
	exclusionMode: ExclusionMode.Ignore

	anchors {
		top: true
		bottom: true
		left: true
		right: true
	}

	WlrLayershell.layer: WlrLayer.Overlay
	WlrLayershell.namespace: "menu"
	WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

	onVisibleChanged: {
		confirming = "";
		themeList.visible = false;
		if (visible)
			keys.forceActiveFocus();
	}
	onRowChanged: confirming = ""
	onPowerIndexChanged: confirming = ""

	PwObjectTracker {
		objects: [menu.sink, menu.source]
	}

	// hypridle won't dim, lock or sleep while this runs
	Process {
		running: menu.awake
		command: ["systemd-inhibit", "--what=idle", "--who=menu", "--why=Stay awake", "sleep", "infinity"]
	}

	// Limits how often dragging sets the brightness
	Timer {
		id: brightnessWrite
		interval: 40
		onTriggered: Quickshell.execDetached([Quickshell.env("HOME") + "/.config/hypr/brightness.sh", "set", Math.round(menu.brightness)])
	}

	Timer {
		id: poll
		interval: 1000
		repeat: true
		running: menu.visible
		onTriggered: status.running = true
	}

	Process {
		id: status
		command: ["sh", "-c", `
			~/.config/hypr/brightness.sh get
			cat /sys/class/power_supply/BAT0/capacity
			cat /sys/class/power_supply/BAT0/status
			cd /sys/class/power_supply/BAT0
			echo "$(cat energy_now) $(cat energy_full) $(cat power_now)"
			iwctl station wlan0 show | sed -n 's/.*Connected network *//p' | sed 's/ *$//'
		`]
		stdout: StdioCollector {
			onStreamFinished: {
				const lines = text.split("\n");
				if (!brightnessRow.dragging && !brightnessWrite.running)
					menu.brightness = Number(lines[0]);
				menu.battery = Number(lines[1]);
				menu.batteryState = lines[2];
				menu.batteryTime = menu.timeLeft(lines[2], lines[3].split(" ").map(Number));
				menu.wifi = lines[4] ?? "";
			}
		}
	}

	IpcHandler {
		target: "menu"

		function toggle(): void {
			menu.toggle();
		}

		function status(): string {
			return JSON.stringify({
				open: menu.visible,
				volume: Math.round(menu.volume),
				muted: menu.muted,
				mic: Math.round(menu.mic),
				micMuted: menu.micMuted,
				brightness: menu.brightness,
				battery: menu.battery,
				batteryState: menu.batteryState,
				batteryTime: menu.batteryTime,
				wifi: menu.wifi,
				row: menu.row,
				theme: Theme.current,
				themesOpen: themeList.visible,
				themes: Theme.available.length,
				powerIndex: menu.powerIndex,
				confirming: menu.confirming,
				awake: menu.awake
			});
		}
	}

	MouseArea {
		anchors.fill: parent
		onClicked: menu.visible = false
	}

	Item {
		id: keys
		focus: true

		Keys.onPressed: event => {
			const slider = [volumeRow, micRow, brightnessRow][menu.row];
			const move = step => {
				if (slider)
					slider.nudge(step * 5);
				else if (menu.row === 3)
					Theme.step(step);
				else
					menu.powerIndex = Math.max(0, Math.min(menu.actions.length - 1, menu.powerIndex + step));
			};

			if (themeList.visible) {
				switch (event.key) {
				case Qt.Key_J:
				case Qt.Key_Down:
					themeList.move(1);
					break;
				case Qt.Key_K:
				case Qt.Key_Up:
					themeList.move(-1);
					break;
				case Qt.Key_Return:
				case Qt.Key_Enter:
					if (!event.isAutoRepeat)
						themeList.pick();
					break;
				case Qt.Key_Escape:
					themeList.visible = false;
					break;
				}
				event.accepted = true;
				return;
			}

			switch (event.key) {
			case Qt.Key_Escape:
				menu.visible = false;
				break;
			case Qt.Key_J:
			case Qt.Key_Down:
				menu.row = Math.min(4, menu.row + 1);
				break;
			case Qt.Key_K:
			case Qt.Key_Up:
				menu.row = Math.max(0, menu.row - 1);
				break;
			case Qt.Key_H:
			case Qt.Key_Left:
				move(-1);
				break;
			case Qt.Key_L:
			case Qt.Key_Right:
				move(1);
				break;
			case Qt.Key_M:
				menu.toggleMute(menu.row === 1 ? menu.micAudio : menu.audio);
				break;
			case Qt.Key_Return:
			case Qt.Key_Enter:
				if (event.isAutoRepeat)
					break;
				if (menu.row === 3)
					themeList.show();
				else if (menu.row === 4)
					menu.activate(menu.powerIndex);
				break;
			default:
				return;
			}
			event.accepted = true;
		}
	}

	SystemClock {
		id: clock
		precision: SystemClock.Minutes
	}

	Rectangle {
		id: panel
		anchors.centerIn: parent
		width: 380
		height: content.height + 24
		radius: 12
		color: Theme.background
		border.color: Theme.border
		border.width: 1

		// Keeps clicks on the panel from closing it
		MouseArea {
			anchors.fill: parent
		}

		Column {
			id: content
			x: 12
			y: 12
			width: parent.width - 24
			spacing: 4

			Item {
				width: parent.width
				height: 70

				Text {
					x: 14
					anchors.verticalCenter: parent.verticalCenter
					text: Qt.formatDateTime(clock.date, "HH:mm")
					color: Theme.clock
					font.family: Theme.font
					font.pixelSize: 44
					font.weight: Font.ExtraLight
				}

				Text {
					anchors.right: parent.right
					anchors.rightMargin: 14
					anchors.verticalCenter: parent.verticalCenter
					horizontalAlignment: Text.AlignRight
					text: Qt.formatDateTime(clock.date, "dddd\nd MMMM").toLowerCase()
					color: Theme.dim
					font.family: Theme.font
					font.pixelSize: 12
					lineHeight: 1.3
				}
			}

			SliderRow {
				id: volumeRow
				width: parent.width
				icon: menu.glyph(menu.muted ? 0xf0581 : menu.volume < 34 ? 0xf057f : menu.volume < 67 ? 0xf0580 : 0xf057e)
				label: menu.muted ? "muted" : Math.round(menu.volume) + "%"
				value: menu.volume
				off: menu.muted
				selected: menu.row === 0
				onChanged: value => menu.setLevel(menu.audio, value)
				onHovered: menu.row = 0
				onIconClicked: menu.toggleMute(menu.audio)
			}

			SliderRow {
				id: micRow
				width: parent.width
				icon: menu.glyph(menu.micMuted ? 0xf036d : 0xf036c)
				label: menu.micMuted ? "muted" : Math.round(menu.mic) + "%"
				value: menu.mic
				off: menu.micMuted
				selected: menu.row === 1
				onChanged: value => menu.setLevel(menu.micAudio, value)
				onHovered: menu.row = 1
				onIconClicked: menu.toggleMute(menu.micAudio)
			}

			SliderRow {
				id: brightnessRow
				width: parent.width
				icon: menu.glyph(menu.brightness < 34 ? 0xf00de : menu.brightness < 67 ? 0xf00df : 0xf00e0)
				label: Math.round(menu.brightness) + "%"
				value: menu.brightness
				minimum: 5
				selected: menu.row === 2
				onChanged: value => menu.setBrightness(value)
				onHovered: menu.row = 2
			}

			ThemeRow {
				id: themeRow
				width: parent.width
				selected: menu.row === 3
				open: themeList.visible
				onHovered: menu.row = 3
				onClicked: themeList.show()
			}

			Row {
				width: parent.width
				topPadding: 4

				Repeater {
					model: menu.actions.length

					PowerButton {
						required property int index
						readonly property var action: menu.actions[index]

						width: content.width / menu.actions.length
						icon: menu.glyph(action.icon)
						selected: menu.row === 4 && menu.powerIndex === index
						active: action.name === "awake" ? menu.awake : menu.confirming === action.name
						onHovered: {
							menu.row = 4;
							menu.powerIndex = index;
						}
						onClicked: menu.activate(index)
					}
				}
			}

			Item {
				width: parent.width
				height: 34

				// Names the selected button in place of the wifi and battery
				Text {
					anchors.centerIn: parent
					visible: menu.row === 4
					text: {
						const action = menu.actions[menu.powerIndex];
						return action ? menu.confirming === action.name ? action.label + "? press again" : action.label : "";
					}
					color: menu.confirming ? Theme.accent : Theme.dim
					font.family: Theme.font
					font.pixelSize: 12
				}

				Row {
					visible: menu.row !== 4
					x: 14
					anchors.verticalCenter: parent.verticalCenter
					spacing: 8

					Text {
						anchors.verticalCenter: parent.verticalCenter
						text: menu.glyph(menu.wifi ? 0xf0928 : 0xf092e)
						color: Theme.faint
						font.family: Theme.iconFont
						font.pixelSize: 15
					}

					Text {
						anchors.verticalCenter: parent.verticalCenter
						width: Math.min(implicitWidth, 170)
						elide: Text.ElideRight
						textFormat: Text.PlainText
						text: menu.wifi || "offline"
						color: Theme.dim
						font.family: Theme.font
						font.pixelSize: 12
					}
				}

				Row {
					visible: menu.row !== 4
					anchors.right: parent.right
					anchors.rightMargin: 14
					anchors.verticalCenter: parent.verticalCenter
					spacing: 8

					Text {
						anchors.verticalCenter: parent.verticalCenter
						text: menu.glyph(menu.batteryState === "Charging" ? 0xf0084 : menu.batteryState !== "Discharging" ? 0xf06a5 : menu.battery >= 95 ? 0xf0079 : 0xf007a + Math.max(0, Math.min(8, Math.floor(menu.battery / 10) - 1)))
						color: menu.batteryState === "Discharging" && menu.battery <= 15 ? Theme.accent : Theme.faint
						font.family: Theme.iconFont
						font.pixelSize: 15
					}

					Text {
						anchors.verticalCenter: parent.verticalCenter
						text: menu.battery + "%" + (menu.batteryTime ? " · " + menu.batteryTime : menu.batteryState !== "Discharging" ? " plugged in" : "")
						color: Theme.dim
						font.family: Theme.font
						font.pixelSize: 12
					}
				}
			}
		}
	}

	// While the list is open, a click anywhere else only closes the list
	MouseArea {
		anchors.fill: parent
		visible: themeList.visible
		hoverEnabled: true
		onClicked: themeList.visible = false
		onWheel: event => event.accepted = true
	}

	ThemeList {
		id: themeList
		x: panel.x + content.x
		y: panel.y + content.y + themeRow.y + themeRow.height + 4
		width: content.width
		maximumHeight: menu.height - y - 12
		onPicked: visible = false
	}
}
