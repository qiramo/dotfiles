#!/usr/bin/env python3
# Turns ~/.config/theme.conf into kitty settings. Run by geninclude in kitty.conf.
import os
import re

theme = {}


def read(path):
    with open(os.path.expanduser(path)) as f:
        for line in f:
            if m := re.match(r"\s*\$(\w+)\s*=\s*(.*?)\s*$", line):
                theme[m[1]] = m[2]
            elif m := re.match(r"\s*source\s*=\s*(.*?)\s*$", line):
                read(m[1])


read("~/.config/theme.conf")

colors = {
    "background": "background",
    "foreground": "text",
    "selection_background": "highlight",
    "selection_foreground": "text",
    "cursor": "paper",
    "cursor_text_color": "background",
    "url_color": "blue",
    "active_tab_background": "background",
    "active_tab_foreground": "text",
    "inactive_tab_background": "background",
    "inactive_tab_foreground": "faint",
}

names = ["black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"]
for i, name in enumerate(names):
    colors[f"color{i}"] = name
    colors[f"color{i + 8}"] = f"bright_{name}"

print("font_family", theme["font"])
for setting, name in colors.items():
    print(setting, "#" + theme[name])


# Tabs read "1 nvim", or "2 project" at a shell prompt. Only color marks the
# active one, so tabs keep their width when you switch.
def fg(name):
    return "{fmt.fg._" + theme[name] + "}"


home = os.path.expanduser("~")
folder = "('~' if tab.active_wd == '" + home + "' else tab.active_wd.rsplit('/', 1)[-1])"
label = "{" + folder + " if tab.active_exe.lstrip('-') in ('', 'bash', 'fish') else tab.active_exe}"

print("active_tab_font_style normal")
print("inactive_tab_font_style normal")
print(f'tab_title_template "{{fmt.bg.default}}{fg("faint")}{{index}} {label}"')
print(f'active_tab_title_template "{{fmt.bg.default}}{fg("accent")}{{index}} {fg("text")}{label}"')
