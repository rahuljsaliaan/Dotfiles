#!/usr/bin/env bash
#
# Restore the Omarchy setup onto a fresh Omarchy install.
#
# Unlike zorin/install.sh this COPIES rather than symlinks: Omarchy's own tools
# write into these folders (`omarchy plugin clone`, `omarchy refresh`, theme
# switches, the shell saving shell.json), and a symlink would carry those writes
# straight into the repo. Re-run it after pulling, and copy changes made on the
# machine back by hand.
#
# Anything already at a destination is kept as <file>.bak.<timestamp>.
#
#   omarchy/install.sh             # configs + settings
#   omarchy/install.sh --titlebars # also build the patched titlebar plugin
#
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"

copy() {
  local src="$REPO/$1" dest="$2"
  if [[ -e $dest || -L $dest ]]; then
    if diff -rq "$src" "$dest" >/dev/null 2>&1; then
      printf '  ok       %s\n' "$dest"
      return
    fi
    mv "$dest" "$dest.bak.$STAMP"
    printf '  backup   %s -> %s.bak.%s\n' "$dest" "$dest" "$STAMP"
  fi
  mkdir -p "$(dirname "$dest")"
  cp -a "$src" "$dest"
  printf '  copied   %s\n' "$dest"
}

printf 'Restoring Omarchy setup from %s\n' "$REPO"

# Hyprland: only the files that differ from Omarchy's defaults.
copy hypr/hyprland.lua   "$HOME/.config/hypr/hyprland.lua"
copy hypr/looknfeel.lua  "$HOME/.config/hypr/looknfeel.lua"
copy hypr/monitors.lua   "$HOME/.config/hypr/monitors.lua"
copy hypr/bindings.lua   "$HOME/.config/hypr/bindings.lua"
copy hypr/windows.lua    "$HOME/.config/hypr/windows.lua"
copy avatar/face.png     "$HOME/.face"
copy hypr/gestures.lua   "$HOME/.config/hypr/gestures.lua"
copy hypr/keep-layout.lua "$HOME/.config/hypr/keep-layout.lua"
copy hypr/user-tiled.lua  "$HOME/.config/hypr/user-tiled.lua"
copy hypr/hover-scroll.lua "$HOME/.config/hypr/hover-scroll.lua"
# Replaced by keep-layout.lua (2026-11-16); hyprland.lua no longer loads it.
rm -f "$HOME/.config/hypr/keep-fullscreen.lua"

# Omarchy shell: settings, menu, cloned plugins, theme overlay, branding, hooks.
copy omarchy/shell.json                          "$HOME/.config/omarchy/shell.json"
copy omarchy/extensions/omarchy-menu.jsonc       "$HOME/.config/omarchy/extensions/omarchy-menu.jsonc"
for plugin in lock glasslock bar dock idle notifications notification-bell divider net-speed reminders focus-sign desk-map; do
  copy "omarchy/plugins/rahulj.$plugin"          "$HOME/.config/omarchy/plugins/rahulj.$plugin"
done
copy omarchy/themes/tokyo-night/shell.toml       "$HOME/.config/omarchy/themes/tokyo-night/shell.toml"
copy omarchy/themes/tokyo-night/shell.lock.toml  "$HOME/.config/omarchy/themes/tokyo-night/shell.lock.toml"
copy omarchy/themes/tokyo-night/icons.theme      "$HOME/.config/omarchy/themes/tokyo-night/icons.theme"
copy omarchy/themes/shinkai                      "$HOME/.config/omarchy/themes/shinkai"
copy omarchy/defaults/agent                       "$HOME/.config/omarchy/defaults/agent"
copy omarchy/last-session.ini                     "$HOME/.config/omarchy/last-session.ini"
copy omarchy/backgrounds/tokyo-night/code-brackets.png "$HOME/.config/omarchy/backgrounds/tokyo-night/code-brackets.png"
copy omarchy/backgrounds/tokyo-night/pixel-led.png "$HOME/.config/omarchy/backgrounds/tokyo-night/pixel-led.png"
copy omarchy/backgrounds/tokyo-night/omarchy-mark.png "$HOME/.config/omarchy/backgrounds/tokyo-night/omarchy-mark.png"
copy omarchy/backgrounds/tokyo-night/intros/pixel-led.mp4 "$HOME/.config/omarchy/backgrounds/tokyo-night/intros/pixel-led.mp4"
copy omarchy/backgrounds/shinkai                 "$HOME/.config/omarchy/backgrounds/shinkai"
copy omarchy/branding/focus-sign/pixel-led-off.png "$HOME/.config/omarchy/branding/focus-sign/pixel-led-off.png"
for scene in neon-code shinkai-sign eclipse first-light data-gate abyss; do
  copy "omarchy/branding/focus-sign/shinkai-$scene-off.png" "$HOME/.config/omarchy/branding/focus-sign/shinkai-$scene-off.png"
done
copy omarchy/branding/screensaver-sources/code-brackets.png "$HOME/.config/omarchy/branding/screensaver-sources/code-brackets.png"
copy omarchy/screensaver/foot.ini                "$HOME/.config/omarchy/screensaver/foot.ini"
copy omarchy/branding/screensaver.txt            "$HOME/.config/omarchy/branding/screensaver.txt"
copy omarchy/hooks/theme-set.d/screensaver-art   "$HOME/.config/omarchy/hooks/theme-set.d/screensaver-art"
copy omarchy/hooks/theme-set.d/glassy-terminals  "$HOME/.config/omarchy/hooks/theme-set.d/glassy-terminals"
copy omarchy/hooks/theme-set.d/tmux-colors       "$HOME/.config/omarchy/hooks/theme-set.d/tmux-colors"
copy omarchy/hooks/theme-set.d/keep-wallpaper    "$HOME/.config/omarchy/hooks/theme-set.d/keep-wallpaper"
copy omarchy/hooks/post-update.d/custom-check   "$HOME/.config/omarchy/hooks/post-update.d/custom-check"
copy omarchy/hooks/post-boot.d/custom-check     "$HOME/.config/omarchy/hooks/post-boot.d/custom-check"
copy omarchy/hooks/post-boot.d/qrg-hyprland-guide "$HOME/.config/omarchy/hooks/post-boot.d/qrg-hyprland-guide"
copy omarchy/clone-baselines                     "$HOME/.config/omarchy/clone-baselines"

# Screensaver scripts, the floating tmux prompt, browser-here, the update check, and the crew deck.
for script in omarchy-launch-screensaver-main omarchy-screensaver-tokyo screensaver-art-from-wallpaper tmux-prompt browser-here omarchy-custom-check hyprpin-toggle qrg-hyprland-guide qrg-herdr-guide omarchy-lock-screens waveform-theme-sync waveform14-themed omapop-ask crew-deck; do
  copy "bin/$script" "$HOME/.local/bin/$script"
done

# Omapop's "Ask agent" button: selected text goes to a coding agent. The script
# keeps the agents in their own tmux server (config + default model here); the
# extension is the button. Enable it once in the Omapop panel after restoring.
copy omapop-ask/tmux.conf "$HOME/.config/omapop-ask/tmux.conf"
copy omapop-ask/models    "$HOME/.config/omapop-ask/models"
copy "omapop/extensions/Ask Agent.popclipext" "$HOME/.config/omapop/extensions/Ask Agent.popclipext"

# Teams for Linux launcher, run natively on Wayland (see the file's comment).
copy applications/teams-for-linux.desktop "$HOME/.local/share/applications/teams-for-linux.desktop"
copy teams-for-linux/config.json         "$HOME/.config/teams-for-linux/config.json"

# Tracktion Waveform launcher that starts it in the current theme's colours.
copy applications/waveform14.desktop "$HOME/.local/share/applications/waveform14.desktop"

# Open/Save dialogs in Nautilus instead of the plain GTK chooser.
copy xdg-desktop-portal/hyprland-portals.conf  "$HOME/.config/xdg-desktop-portal/hyprland-portals.conf"
copy xdg-desktop-portal/portals/nautilus.portal "$HOME/.local/share/xdg-desktop-portal/portals/nautilus.portal"
copy systemd/xdg-desktop-portal.service.d/nautilus-filechooser.conf "$HOME/.config/systemd/user/xdg-desktop-portal.service.d/nautilus-filechooser.conf"

# Prompt, terminal multiplexer and editor.
copy omarchy/themed/starship.toml.tpl "$HOME/.config/omarchy/themed/starship.toml.tpl"
copy tmux/tmux.conf         "$HOME/.config/tmux/tmux.conf"
copy tmux/theme-colors.sh   "$HOME/.config/tmux/theme-colors.sh"
copy herdr/config.toml      "$HOME/.config/herdr/config.toml"
copy task/taskrc            "$HOME/.config/task/taskrc"
copy qrg/guides/tmux.txt    "$HOME/.config/qrg/guides/tmux.txt"
copy qrg/guides/nvim.txt    "$HOME/.config/qrg/guides/nvim.txt"
copy qrg/guides/taskwarrior.txt "$HOME/.config/qrg/guides/taskwarrior.txt"
copy bash/.bashrc           "$HOME/.bashrc"
copy bash/ble-history-menu.bash "$HOME/.config/bash/ble-history-menu.bash"
copy foot/foot.ini          "$HOME/.config/foot/foot.ini"
copy fcitx5/config            "$HOME/.config/fcitx5/config"
copy fcitx5/conf/keyboard.conf "$HOME/.config/fcitx5/conf/keyboard.conf"
copy fcitx5/conf/punctuation.conf "$HOME/.config/fcitx5/conf/punctuation.conf"
copy fcitx5/conf/chttrans.conf "$HOME/.config/fcitx5/conf/chttrans.conf"
copy mise/config.toml       "$HOME/.config/mise/config.toml"
copy nvim                   "$HOME/.config/nvim"

# Claude Code (file by file; never the whole ~/.claude).
copy claude/CLAUDE.md               "$HOME/.claude/CLAUDE.md"
copy claude/skills/lavish/SKILL.md  "$HOME/.claude/skills/lavish/SKILL.md"
copy claude/skills/flipbook-explainer "$HOME/.claude/skills/flipbook-explainer"
copy claude/skills/init-agent-framework "$HOME/.claude/skills/init-agent-framework"
copy claude/statusline.sh           "$HOME/.claude/statusline.sh"
if [[ -f $HOME/.claude/settings.json ]] && command -v jq >/dev/null; then
  # Merge the tracked keys instead of replacing a file Claude Code keeps writing.
  tmp="$(mktemp)"
  jq -s '.[0] * .[1]' "$HOME/.claude/settings.json" "$REPO/claude/settings.json" > "$tmp" && mv "$tmp" "$HOME/.claude/settings.json"
  printf '  merged   %s\n' "$HOME/.claude/settings.json"
else
  copy claude/settings.json "$HOME/.claude/settings.json"
fi

printf '\nApplying settings that are not files\n'

# The Starship prompt follows the theme: omarchy theme set renders
# omarchy/themed/starship.toml.tpl into the current theme, and
# ~/.config/starship.toml links to that copy. Re-applying the theme renders it
# for the first time.
starship_theme="$HOME/.local/state/omarchy/current/theme/starship.toml"
if [[ $(readlink "$HOME/.config/starship.toml" 2>/dev/null) == "$starship_theme" ]]; then
  printf '  ok       %s\n' "$HOME/.config/starship.toml"
else
  [[ -e $HOME/.config/starship.toml || -L $HOME/.config/starship.toml ]] && mv "$HOME/.config/starship.toml" "$HOME/.config/starship.toml.bak.$STAMP"
  ln -s "$starship_theme" "$HOME/.config/starship.toml"
  printf '  linked   %s -> %s\n' "$HOME/.config/starship.toml" "$starship_theme"
fi
if [[ ! -f $starship_theme ]] && command -v omarchy >/dev/null; then
  omarchy theme set "$(omarchy theme current)" >/dev/null 2>&1 && printf '  rendered %s\n' "$starship_theme"
fi

# Restart the portal service so the Nautilus file chooser takes effect.
systemctl --user daemon-reload && systemctl --user restart xdg-desktop-portal && printf '  restarted xdg-desktop-portal (Nautilus file chooser)\n'

# The focus sign watches the wallpaper link with inotifywait, so it steps
# aside the moment a theme intro starts.
if command -v inotifywait >/dev/null; then
  printf '  ok       inotify-tools\n'
elif command -v omarchy >/dev/null; then
  omarchy pkg add inotify-tools >/dev/null 2>&1 && printf '  installed inotify-tools\n'
fi

# Taskwarrior and its terminal UI: the local to-do list (Super + Shift + T).
if command -v task >/dev/null && command -v taskwarrior-tui >/dev/null; then
  printf '  ok       taskwarrior\n'
elif command -v omarchy >/dev/null; then
  omarchy pkg add task taskwarrior-tui >/dev/null 2>&1 && printf '  installed taskwarrior\n'
fi

# Tools from mise/config.toml (pnpm), next to Omarchy's own mise tools.
mise install >/dev/null 2>&1 && printf '  ok       mise tools (pnpm)\n'

# graphify: turns a codebase or docs into a knowledge graph Claude Code can
# query (/graphify). `graphify install` writes its skill to ~/.claude/skills/
# and is idempotent: the CLAUDE.md copied above already carries its section.
if command -v uv >/dev/null; then
  uv tool install graphifyy >/dev/null 2>&1 && graphify install >/dev/null 2>&1 \
    && printf '  ok       graphify (CLI + Claude Code skill)\n'
fi

# claude-md-optimizer: a third-party Claude Code skill that shrinks an
# oversized CLAUDE.md / AGENTS.md with progressive disclosure. Cloned rather
# than tracked here, pinned to the reviewed commit; `git pull` in its folder
# updates it.
CMO="$HOME/.claude/skills/claude-md-optimizer"
if [[ -d $CMO/.git ]]; then
  printf '  ok       claude-md-optimizer skill\n'
elif git clone -q https://github.com/wrsmith108/claude-md-optimizer.git "$CMO" \
    && git -C "$CMO" checkout -q 3fa06b3a51bca80df4e653d17ade516eb3757b03; then
  printf '  installed claude-md-optimizer skill\n'
fi

# Microsoft Teams as a desktop app (teams-for-linux, prebuilt from the
# project's GitHub releases) instead of the Chromium web app: it keeps running
# in the tray when its window is closed, so notifications still arrive.
if omarchy pkg aur add teams-for-linux-bin >/dev/null; then
  printf '  ok       teams-for-linux-bin\n'
fi
if [[ -f "$HOME/.local/share/applications/Microsoft Teams.desktop" ]]; then
  omarchy-webapp-remove "Microsoft Teams" >/dev/null && printf '  removed  Microsoft Teams web app\n'
fi

# ble.sh, the bash line editor behind the grey history suggestion shown while
# typing (the zsh-autosuggestions of the Zorin setup). ~/.bashrc loads it.
if omarchy pkg aur add blesh-git >/dev/null; then
  printf '  ok       blesh-git\n'
fi

# Web apps pinned in the dock (shell.json dock.pinned names them by launcher).
for entry in "Gmail|https://mail.google.com/|gmail" \
             "YouTube Music|https://music.youtube.com/|youtube-music"; do
  IFS='|' read -r name url icon <<<"$entry"
  if [[ -f "$HOME/.local/share/applications/$name.desktop" ]]; then
    printf '  ok       %s web app\n' "$name"
  else
    omarchy-webapp-install "$name" "$url" "https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/png/$icon.png" >/dev/null &&
      printf '  added    %s web app\n' "$name"
  fi
done

# Community bar widgets, from their own repos (reviewed before adding):
#   Pulse: CPU, memory, disk and network activity in one widget
#   AI Usage: Claude subscription session and weekly limits
#   Quick Reference Guide: searchable cheat sheets (Neovim, git, Docker, zsh)
#   NittyGriddy: window overview grid (Super+E, three-finger swipes)
#   Hyprpin: keep chosen windows (a Teams call) visible across workspaces
#   Last Session: reopen the windows that were open, after a reboot
#   Agent Skills Manager: what skills and MCP servers coding agents load
#   Omapop: a small action bar beside selected text
for entry in io.github.sanchokusika.pulse=https://github.com/SanchoKusika/omarchy-pulse.git \
             jim.aiusage=https://github.com/whitecliffs/omarchy-aiusage.git \
             jcmarin.qrg=https://github.com/jcmarinn/Omarchy-QRG.git \
             timsonner.nitty-griddy=https://github.com/timsonner/nitty-griddy.git \
             io.github.jondkinney.hyprpin=https://github.com/jondkinney/hyprpin.git \
             io.github.asmyshlyaev177.last-session=https://github.com/asmyshlyaev177/omarchy-last-session.git \
             oliwier.agent-skills-manager=https://github.com/oliwier-xiao/agent-skills-manager.git \
             io.github.jondkinney.omapop=https://github.com/jondkinney/omapop.git; do
  id="${entry%%=*}" url="${entry#*=}"
  if [[ -d $HOME/.config/omarchy/plugins/$id ]]; then
    printf '  ok       %s\n' "$id"
  else
    omarchy plugin add "$url" --enable --yes >/dev/null && printf '  added    %s\n' "$id"
  fi
done

# The originals of two copies, installed but left off: rahulj.glasslock and
# rahulj.net-speed are made from them, and omarchy-custom-check compares the
# copies' baselines against them.
for entry in io.github.rocanrolpsycho.glasslock=https://github.com/rocanrolpsycho/glasslock.git \
             brightwalker25.net-speed=https://github.com/brightwalker25/omarchy-net-speed.git; do
  id="${entry%%=*}" url="${entry#*=}"
  if [[ -d $HOME/.config/omarchy/plugins/$id ]]; then
    printf '  ok       %s\n' "$id"
  else
    omarchy plugin add "$url" --yes >/dev/null && printf '  added    %s (off)\n' "$id"
  fi
done

# Quick Reference Guide: `omarchy-shell qrg toggleGuide <id|all>` opens the panel
# on one guide: Super + / the Hyprland guide, Super + Alt + / tmux, Super + Ctrl + /
# herdr, Super + Ctrl + G the All tab. Applied once; like the
# edits below, `git -C <plugin> checkout .` drops it before a plugin update.
qrg_dir="$HOME/.config/omarchy/plugins/jcmarin.qrg"
if [[ -d $qrg_dir ]]; then
  if grep -q toggleGuide "$qrg_dir/Panel.qml" 2>/dev/null; then
    printf '  ok       qrg toggleGuide patch\n'
  elif patch -d "$qrg_dir" -p1 --forward -s <"$REPO/patches/qrg-toggle-guide.patch"; then
    printf '  patched  qrg toggleGuide\n'
  else
    printf '  FAILED   qrg toggleGuide patch (plugin changed upstream?)\n' >&2
  fi
fi

# Small fixes to community plugins, kept as in-place edits: their lists' hint
# lines were centred (every list here is left-aligned), and Hyprpin's panel
# ignored Esc. `omarchy plugin
# update` refuses an update that touches the same file ("local changes");
# drop the edit with `git -C <plugin> checkout .`, update, and re-run this.
python3 - <<'PY'
import os
plugins = os.path.expanduser("~/.config/omarchy/plugins/")
tweaks = [
    ("jim.aiusage/BarWidget.qml",
     "        font.pixelSize: Style.font.caption\n        horizontalAlignment: Text.AlignHCenter\n      }",
     "        font.pixelSize: Style.font.caption\n        horizontalAlignment: Text.AlignLeft\n      }"),
    ("io.github.jondkinney.hyprpin/HyprpinPanel.qml",
     "        open: root.opened\n        contentWidth: panel.fittedContentWidth(Style.space(420))",
     "        open: root.opened\n        // Esc closes it, as in the stock panels.\n        focusTarget: keyCatcher\n        contentWidth: panel.fittedContentWidth(Style.space(420))"),
    ("io.github.jondkinney.hyprpin/HyprpinPanel.qml",
     "        Flickable {\n            id: scroller",
     "        PanelKeyCatcher { id: keyCatcher; anchors.fill: parent; onCloseRequested: root.close()\n            // j / k (or Down / Up) scroll, as in the stock panels.\n            onMoveRequested: function(dx, dy) { if (dy !== 0) scroller.contentY = Math.max(0, Math.min(Math.max(0, scroller.contentHeight - scroller.height), scroller.contentY + dy * Style.space(48))) } }\n\n        Flickable {\n            id: scroller"),
    # Omapop: its bar icon was sized from a loader with no size yet and drew nothing.
    ("io.github.jondkinney.omapop/BarWidget.qml",
     "            BarIcon {\n                anchors.fill: parent\n                color: button.foreground",
     "            BarIcon {\n                width: Style.bar.iconCanvas\n                height: width\n                color: button.foreground"),
    # Hyprpin: icon bright whenever it is on (it was dim until a rule existed).
    ("io.github.jondkinney.hyprpin/HyprpinPanel.qml",
     "        foreground: root.enabled && root.rules.length > 0\n            ? root.barForeground : Qt.darker(root.barForeground, 1.55)",
     "        foreground: root.enabled ? root.barForeground : Qt.darker(root.barForeground, 1.55)"),
    # Hyprpin: a new rule starts as a corner on the window's own display, not
    # filling the last display listed (the main screen here).
    ("io.github.jondkinney.hyprpin/HyprpinPanel.qml",
     "            monitor: hasSpare ? root.monitorNames[root.monitorNames.length - 1] : \"\",\n            placement: hasSpare ? \"fill\" : \"bottom-right\",",
     "            monitor: \"\",\n            placement: \"bottom-right\","),
    # Agent Skills Manager: Claude's synced-skills folder is a container, not a broken skill.
    ("oliwier.agent-skills-manager/bin/agent-skills",
     "            findings.append({\"what\": tilde(dir_path),\n                             \"detail\": \"broken symlink\" if is_link and not os.path.exists(real)\n                             else \"directory without SKILL.md\"})",
     "            nested = 0\n            if os.path.isdir(dir_path):\n                for _sub, _dirs, _files in os.walk(dir_path):\n                    if _sub[len(dir_path):].count(os.sep) >= 2:\n                        _dirs[:] = []\n                    nested += \"SKILL.md\" in _files\n            findings.append({\"what\": tilde(dir_path),\n                             \"detail\": \"broken symlink\" if is_link and not os.path.exists(real)\n                             else f\"holds {nested} skills in subfolders, not counted here\" if nested\n                             else \"directory without SKILL.md\"})"),
    ("oliwier.agent-skills-manager/Panel.qml",
     "          width: parent.width\n          horizontalAlignment: Text.AlignHCenter\n          textFormat: Text.PlainText\n          text: {\n            var typing",
     "          width: parent.width\n          horizontalAlignment: Text.AlignLeft\n          textFormat: Text.PlainText\n          text: {\n            var typing"),
]
for rel, old, new in tweaks:
    path = plugins + rel
    if not os.path.isfile(path):
        continue
    text = open(path).read()
    if text.count(old) == 1:
        open(path, "w").write(text.replace(old, new))
        print("  tweaked  " + rel)
PY

# Use the cloned plugins in place of Omarchy's own.
for plugin in glasslock bar dock idle notifications notification-bell divider net-speed reminders focus-sign desk-map; do
  omarchy plugin enable "rahulj.$plugin" >/dev/null && printf '  enabled  rahulj.%s\n' "$plugin"
done
# Exactly one lock screen: Glasslock. rahulj.lock stays installed as a fallback
# (omarchy plugin enable rahulj.lock), and disabling it restores omarchy.lock,
# so both are switched off after it.
for plugin in rahulj.lock omarchy.lock; do
  omarchy plugin disable "$plugin" >/dev/null 2>&1 && printf '  disabled %s\n' "$plugin"
done

# The Hyprland search guide, built from the live bindings (also at every login).
"$HOME/.local/bin/qrg-hyprland-guide" && printf '  guide    hyprland search guide\n'
"$HOME/.local/bin/qrg-herdr-guide" && printf '  guide    herdr search guide\n'

# Foot as the terminal (Super + Return); it is in Omarchy's base packages.
omarchy-default-terminal foot >/dev/null && printf '  terminal foot\n'

# Frosted windows and top bar.
omarchy hyprland window transparency glassy >/dev/null && printf '  glassy   windows\n'
# Omarchy 4.6's version of that toggle fades every window whole, text included.
# Keep 4.5's: terminals get a see-through background (hooks/theme-set.d/
# glassy-terminals) with crisp text, and only Nautilus fades.
install -Dm644 "$REPO/omarchy/toggles/window-glassy.lua" "$HOME/.local/state/omarchy/toggles/hypr/window-glassy.lua"
omarchy bar background glassy >/dev/null && printf '  glassy   top bar\n'
omarchy dock background glassy >/dev/null && printf '  glassy   dock\n'

# GTK/libadwaita apps: no buttons in their own header bars (Hyprland draws them).
gsettings set org.gnome.desktop.wm.preferences button-layout 'appmenu:' && printf '  gtk      header-bar buttons off\n'

# Theme: Shinkai, which opens on its Abyss pixel wallpaper (the screensaver art
# is regenerated by the theme hook's script, and again below). Tokyo Night stays
# set up and, picked from the theme menu, starts on its stock wallpaper.
omarchy theme set shinkai >/dev/null && printf '  theme    shinkai\n'
"$HOME/.local/bin/screensaver-art-from-wallpaper" && printf '  screensaver art regenerated\n'

if [[ ${1:-} == "--titlebars" ]]; then
  printf '\nBuilding the patched titlebar plugin\n'
  "$REPO/titlebars/build.sh"
fi

printf '\nDone. Run `omarchy restart shell`, or log out and back in.\n'
printf 'Chromium and its web apps: right-click the tab bar and tick "Use system title bar and borders".\n'
