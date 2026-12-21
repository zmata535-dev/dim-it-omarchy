# Dim It Omarchy

Dim It is a standalone Omarchy shell plugin. It is **not a fork of a stock Omarchy plugin**. It integrates with Omarchy's shell, bar, theme, lock, and idle behavior. The upstream reference is [Omarchy](https://github.com/omacom/omarchy), especially its [shell bar](https://github.com/omacom/omarchy/tree/master/shell/plugins/bar) and [native idle service](https://github.com/omacom/omarchy/tree/master/shell/plugins/services/idle). Dim It does not copy or modify Omarchy's stock files.

Dim It Omarchy is licensed under the [MIT License](LICENSE).

## Install

```sh
omarchy plugin add https://github.com/zmata535-dev/dim-it-omarchy.git --enable
```

To install without enabling it immediately, omit `--enable`; Omarchy will ask
whether to enable the plugin after copying it. Review the source before
enabling it: plugins run inside the desktop shell with the access of your user
account.

The plugin's settings are saved in `~/.config/omarchy/dim-it.json`. Its temporary bar foreground override is applied through the user-owned `~/.config/omarchy/shell.toml`; no stock Omarchy files are changed.

## Update

Update Dim It Omarchy with Omarchy's plugin manager:

```sh
omarchy plugin update io.github.zmata535-dev.dim-it-omarchy
```

Review the changes shown by the updater before confirming.

## Behavior

### Idle actions and display dimming

Dim It uses Quickshell `IdleMonitor` events for the independent display-dim, bar-color, monitor-off, screensaver, and lock deadlines. It does not use QML `Timer` components or a ticking countdown. Optional bar-clock blinking is delegated to the separate `io.github.zmata535-dev.clock` plugin described below. Display dimming saves the current brightness and applies the selected percentage with `omarchy-brightness-display`; activity restores the saved brightness. Monitor-off uses Hyprland DPMS dispatch and is re-enabled on activity. Screensaver and lock are managed by Dim It only while Omarchy Idle is disabled.

At the start of each idle cycle, Dim It records the focused Hyprland window and a pointer position inside it. On activity, after re-enabling a monitor if needed, it returns the pointer and keyboard focus to that window when it is still available.

`Bar Color During Playback` is a separate option for the bar-color deadline only. When enabled and an MPRIS player is playing, a second Quickshell idle monitor ignores inhibitors and can still gray the bar. It does not make display dimming, screensaver, monitor-off, or lock ignore inhibitors.

### Temporary bar foreground

When the bar-color deadline is reached, Dim It temporarily overrides the shared bar text and active foreground through the user's `shell.toml`, and sets the bar background to fully transparent. Choose **Gray** or **Black**. Gray is calculated from the current theme's bar foreground; Black uses black. On activity, manual restore, disable, or service unload, Dim It reads the currently active theme and restores its `[bar] text` and `[bar] active` colors, along with the saved bar background. The helper avoids restoring a stale foreground from before a theme change.

#### Bar clock override

Dim It's optional **BLINK BAR CLOCK** controls use [`io.github.zmata535-dev.clock` (Omarchy Clock Overrider)](https://github.com/zmata535-dev/omarchy-clock-overrider#blink-modes), a standalone plugin based on Omarchy's built-in clock. It replaces the built-in clock widget; do not enable both widgets at once. Select one of its 15 blink modes and a phase duration from 1 to 10 seconds. When bar graying starts, Dim It calls `setBlinkModeWithDuration` through Omarchy shell IPC to apply that mode and duration. If an older `io.github.zmata535-dev.clock` does not support the duration command, Dim It falls back to its one-second `setBlinkMode` command. When the bar restores on activity, Dim It stops the blink with mode `0`, returning the clock to its normal theme foreground. The **Test** button previews the selected bar color and blink mode without closing the card; press it again or close the card to stop the preview. If `io.github.zmata535-dev.clock` is unavailable, bar color dimming still works without clock blinking.

#### Desktop clock

The **DESKTOP CLOCK** controls configure [`zm.workspace-clock` (Desktop Clock)](https://github.com/zmata535-dev/empty-workspace-clock), a separate Quickshell overlay plugin. It must be installed and enabled for these settings to have a visible effect. Dim It reads and writes `~/.config/zm-desktop-clock/config.json`, which the overlay watches and applies immediately. The **X POSITION** and **Y POSITION** sliders place the clock at percentages of the screen; **Center** sets both to 50%. **Size** scales the hour, minute, and date together in pixels, capped at the smallest screen dimension. The **24 HOUR** setting selects 24-hour time, and **MINUTES IN FRONT** controls which time text is drawn on top. **Default** restores the clock's normal theme colors. Each **Generate** click picks contrasting text colors and one shared theme color for all clock glows and the date outline; the preview shows each text color and the shared accent. **Only on empty workspace** hides the overlay while the focused Hyprland workspace contains a window.

The **HIDE BAR** setting is saved in `dim-it.json`; Dim It applies the selected bar visibility and floating-clock state when the saved setting loads and whenever it changes. This lets the bar and `io.github.zmata535-dev.clock` stay in the same visibility mode after a shell restart.

The helper is `bar-foreground.py`; it edits only the two `[bar]` foreground values in `~/.config/omarchy/shell.toml`, preserving unrelated configuration. The background transparency is saved and restored along with the temporary foreground override.

Omarchy watches `shell.toml` and `shell.json` and reloads their shared color/style and bar settings when their contents change; it does not expose a reload-complete signal to plugins. Dim It's restore helper compares the current values with the requested theme values and skips writes when they already match. This avoids redundant file reloads, such as when both the bar widget and service request restoration on wake. A write is still required when the temporary foreground or transparent background needs to be restored.

### Omarchy Idle override

Dim It checks whether the `omarchy.idle` plugin is enabled. When enabled, Omarchy owns the screensaver and lock actions. Dim It's screensaver and lock controls read and write `idle.screensaver` and `idle.lock` in `~/.config/omarchy/shell.json`, so those settings stay in sync with Omarchy. Dim It does not launch duplicate screensaver or lock actions in this mode. Display dim, bar color, and monitor-off remain managed by Dim It's Quickshell idle monitors.

When Omarchy Idle is disabled, Dim It uses its own saved screensaver and lock values from `dim-it.json`, launches `omarchy-launch-screensaver`, and calls Omarchy's native lock command (`omarchy-system-lock`). If the `omarchy.idle` plugin cannot be found or its state cannot be read, the settings UI reports that it is still checking; it does not assume Omarchy Idle is off and write native idle values.

## Dependencies and fallbacks

| Dependency | Use | Fallback or recovery |
|---|---|---|
| Omarchy shell and plugin IPC (`omarchy-shell`) | Loads the service/widget, reports plugin state, reloads settings, and provides the native lock status/action. | Check `omarchy-shell dim-it.service status`; reload the shell with `omarchy restart shell`. |
| Hyprland `hyprctl` and Omarchy's `hl.dsp` dispatchers | DPMS for monitor-off/on. | Monitor power needs the Omarchy Hyprland dispatchers; disable monitor-off in settings if unavailable. |
| `omarchy-brightness-display` | Applies and restores display brightness. | Use the display's brightness controls and manually restore the foreground below if necessary. |
| Python 3.11+ standard library | `bar-foreground.py` uses `tomllib` to read active theme colors and safely update the user's TOML configuration. | Run the helper with the system `python3`; no third-party Python packages are required. |
| Quickshell MPRIS and Wayland idle-monitor APIs | Detect media playback and idle/inhibitor state. | Without MPRIS playback information, the playback-only bar-color override cannot activate. Normal inhibitor-respecting idle actions remain available. |
| [`io.github.zmata535-dev.clock` (Omarchy Clock Overrider)](https://github.com/zmata535-dev/omarchy-clock-overrider) | Optional bar clock blink; `setBlinkModeWithDuration` applies the selected duration to both phases. | Older versions use one-second phases; if the plugin is unavailable, bar color dimming continues without clock blinking. |
| [`zm.workspace-clock` (Desktop Clock)](https://github.com/zmata535-dev/empty-workspace-clock) | Desktop Clock position, size, visibility, and theme-color controls. | If it is not installed and enabled, Dim It can still save the config, but no overlay will display the changes. |

## Remove

Disable and remove the plugin with:

```sh
omarchy plugin remove io.github.zmata535-dev.dim-it-omarchy
```

This removes the plugin managed by Omarchy. Dim It's settings remain in
`~/.config/omarchy/dim-it.json`; remove that file yourself if you also want to
delete your saved settings. If the bar foreground was left overridden after an
unexpected shell exit, restore the current theme colors with the recovery
command below before removing the plugin.

Dim-It's service IPC commands are:

```sh
omarchy-shell dim-it.service status
omarchy-shell dim-it.service startBarGrayTest
omarchy-shell dim-it.service stopBarGrayTest
omarchy-shell dim-it.service reloadSettings
```

If the bar foreground needs manual recovery, restore the active theme colors and saved bar background with:

```sh
python3 ~/.config/omarchy/plugins/io.github.zmata535-dev.dim-it-omarchy/bar-foreground.py restore
```

To inspect the temporary bar setting, see `[bar]` in `~/.config/omarchy/shell.toml`; the helper's saved restore state is under `~/.local/state/omarchy/plugins/dim-it/`.
