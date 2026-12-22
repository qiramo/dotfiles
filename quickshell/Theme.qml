pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Reads ~/.config/theme.conf, and tells the other programs when it changes
Singleton {
	id: theme

	readonly property string home: Quickshell.env("HOME")

	// The theme file named by the source line, then anything set in theme.conf
	readonly property string current: (main.text().match(/^\s*source\s*=.*\/(.+)\.conf\s*$/m) ?? ["", ""])[1]
	readonly property var values: Object.assign({}, parse(palette.text()), parse(main.text()))

	property var available: [] // [{ id: "rosepine", values: { name: "Rosé Pine", red: "eb6f92", ... } }]
	readonly property string name: values.name ?? current

	readonly property string font: values.font ?? "monospace"
	readonly property string iconFont: values.icons ?? "Symbols Nerd Font Mono"

	readonly property color background: get("background", "e6")
	readonly property color border: get("border")
	readonly property color selection: get("selection")
	readonly property color track: get("border")
	readonly property color text: get("text")
	readonly property color dim: get("dim")
	readonly property color faint: get("faint")
	readonly property color accent: get("accent")
	readonly property color clock: get("paper")

	function parse(text) {
		const result = {};
		for (const line of text.split("\n")) {
			const match = line.match(/^\s*\$(\w+)\s*=\s*(.*?)\s*$/);
			if (match)
				result[match[1]] = match[2];
		}
		return result;
	}

	function get(name, alpha = "ff") {
		return "#" + alpha + (values[name] ?? "808080");
	}

	function use(id) {
		if (id === current || !available.some(entry => entry.id === id))
			return;
		main.setText(main.text().replace(/^\s*source\s*=.*$/m, "source = ~/.config/themes/" + id + ".conf"));
		main.reload();
		apply.restart();
	}

	function step(direction) {
		const index = available.findIndex(entry => entry.id === current);
		if (available.length > 0)
			use(available[(index + direction + available.length) % available.length].id);
	}

	function refresh() {
		list.running = true;
	}

	FileView {
		id: main
		path: theme.home + "/.config/theme.conf"
		blockLoading: true
		blockWrites: true
		watchChanges: true
		onFileChanged: {
			reload();
			apply.restart();
		}
	}

	FileView {
		id: palette
		path: theme.current ? theme.home + "/.config/themes/" + theme.current + ".conf" : ""
		blockLoading: true
		watchChanges: true
		onFileChanged: {
			reload();
			apply.restart();
		}
	}

	Process {
		id: list
		running: true
		command: ["sh", "-c", 'cd ~/.config/themes && for file in *.conf; do echo "@${file%.conf}"; cat "$file"; done']
		stdout: StdioCollector {
			onStreamFinished: theme.available = text.split(/^@/m).slice(1).map(file => {
				return { id: file.split("\n", 1)[0], values: theme.parse(file) };
			})
		}
	}

	Timer {
		id: apply
		interval: 200
		onTriggered: Quickshell.execDetached(["sh", "-c", "hyprctl reload; pkill -USR1 -x kitty; pkill -USR1 -x nvim"])
	}
}
