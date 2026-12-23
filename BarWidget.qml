import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "io.github.zmata535-dev.dim-it-omarchy"

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  readonly property string configPath: Quickshell.env("HOME") + "/.config/omarchy/dim-it.json"
  readonly property string shellConfigPath: Quickshell.env("HOME") + "/.config/omarchy/shell.json"
  readonly property string workspaceClockConfigPath: Quickshell.env("HOME") + "/.config/zm-desktop-clock/config.json"
  readonly property string themeColorsPath: Quickshell.env("HOME") + "/.local/state/omarchy/current/theme/colors.toml"
  readonly property string stayAwakePath: Quickshell.env("HOME") + "/.local/state/omarchy/indicators/stay-awake"
  property var workspaceClockThemeColors: ({
    accent: "#677cb0", muted: "#575a60", background: "#00000b",
    darkBackground: "#000008", foreground: "#a9abaa",
    lightForeground: "#b6b8b7", brightForeground: "#bfc0bf"
  })
  property string workspaceClockColorMode: "default"
  property var workspaceClockSettings: ({})
  property bool workspaceClockConfigLoaded: false
  property string workspaceClockColorError: ""
  property int displayDimSeconds: 60
  property int barDimSeconds: 60
  property int monitorOffSeconds: 0
  property int screensaverSeconds: 150
  property int lockSeconds: 300
  property int dimItScreensaverSeconds: 150
  property int dimItLockSeconds: 300
  property bool dimItLockSettingLoaded: false
  property int nativeScreensaverSeconds: 150
  property int nativeLockSeconds: 300
  property bool nativeIdleConfigLoaded: false
  property int dimPercentage: 25
  property bool barColorDuringPlayback: false
  property bool hideBarEnabled: false
  property string foregroundMode: "very-dark"
  property bool blinkClockEnabled: false
  property int blinkClockMode: 7
  property int blinkClockPhaseSeconds: 1
  property bool enabled: true
  property bool stayAwake: false
  property bool popupOpen: false
  property bool barGrayTestActive: false
  property bool settingsLoaded: false
  property bool settingsDirty: false
  property bool nativeConfigDirty: false
  property bool saveError: false
  property bool foregroundSyncPending: false
  property bool idleCycleActive: false
  property int latestServiceStatusRevision: -1
  property bool idleStatusLoaded: false
  property bool omarchyIdleEnabled: false
  property bool omarchyIdleStatusLoaded: false
  property bool omarchyIdleTogglePending: false
  property string omarchyIdleToggleError: ""
  readonly property bool opened: popupOpen
  readonly property bool isIdle: idleCycleActive
  readonly property bool stayAwakeActive: stayAwake && omarchyIdleEnabled
  readonly property bool indicatorDimmed: root.isIdle || root.barGrayTestActive
  readonly property bool anyPopupCardOpen: !!(root.bar && root.bar.activePopout !== null)
  readonly property color themeForeground: root.bar ? root.bar.barForeground : Commons.Color.bar.text
  readonly property color themeActiveColor: root.bar ? root.bar.urgent : Commons.Color.urgent
  readonly property string foregroundScript: Quickshell.env("HOME") + "/.config/omarchy/plugins/io.github.zmata535-dev.dim-it-omarchy/bar-foreground.py"
  readonly property var workspaceClockColorPreview: {
    var settings = root.workspaceClockSettings || ({})
    var generated = settings.emptyWorkspaceClockColorMode === "generated"
    var colors = settings.emptyWorkspaceClockColors || ({})
    if (generated) {
      var sharedAccent = colors.hourGlow || colors.minuteGlow || colors.dateGlow
        || colors.dateOutline || workspaceClockThemeColors.accent
      return [
        { label: "H", text: colors.hourText || workspaceClockThemeColors.lightForeground, outline: sharedAccent },
        { label: "M", text: colors.minuteText || workspaceClockThemeColors.accent, outline: sharedAccent },
        { label: "D", text: colors.dateText || workspaceClockThemeColors.foreground, outline: sharedAccent }
      ]
    }
    var mode = String(settings.colorMode || "theme")
    var hour = mode === "dark" ? "#6c6d7e" : mode === "custom" ? settings.hourColor || workspaceClockThemeColors.lightForeground : workspaceClockThemeColors.lightForeground
    var minute = mode === "dark" ? "#ffffff" : mode === "custom" ? settings.minuteColor || workspaceClockThemeColors.accent : workspaceClockThemeColors.accent
    var date = mode === "custom" ? settings.dateColor || workspaceClockThemeColors.foreground
      : mode === "theme" ? workspaceClockThemeColors.foreground : minute
    var minuteGlow = mode === "theme" ? workspaceClockThemeColors.darkBackground : "#66000000"
    return [
      { label: "H", text: hour, glow: "#000000" },
      { label: "M", text: minute, glow: minuteGlow },
      { label: "D", text: date, outline: workspaceClockThemeColors.darkBackground, glow: "#000000" }
    ]
  }
  readonly property var workspaceClockPositionPercent: {
    var settings = root.workspaceClockSettings || ({})
    var x = Number(settings.xRatio !== undefined ? settings.xRatio : 0.5)
    var y = Number(settings.yRatio !== undefined ? settings.yRatio : 0.38)
    if (isNaN(x)) x = 0.5
    if (isNaN(y)) y = 0.38
    return ({ x: Math.max(0, Math.min(100, Math.round(x * 100))),
      y: Math.max(0, Math.min(100, Math.round(y * 100))) })
  }
  readonly property int workspaceClockMaxTextPixels: {
    var screens = Quickshell.screens || []
    var limit = 0
    for (var i = 0; i < screens.length; i++) {
      var screen = screens[i]
      if (!screen || Number(screen.width) <= 0 || Number(screen.height) <= 0) continue
      var dimension = Math.min(Number(screen.width), Number(screen.height))
      limit = limit > 0 ? Math.min(limit, dimension) : dimension
    }
    return limit > 0 ? Math.floor(limit) : 1080
  }
  readonly property int workspaceClockSizePixels: {
    var settings = root.workspaceClockSettings || ({})
    var fontScale = Number(settings.fontScale !== undefined ? settings.fontScale : 1)
    var sizeScale = Number(settings.fontSizeScale !== undefined ? settings.fontSizeScale : 1)
    if (isNaN(fontScale) || fontScale <= 0) fontScale = 1
    if (isNaN(sizeScale) || sizeScale <= 0) sizeScale = 1
    return Math.max(32, Math.min(root.workspaceClockMaxTextPixels,
      Math.round(152 * fontScale * sizeScale)))
  }

  function open() {
    syncBarVisibility()
    popupOpen = true
  }
  function close() { popupOpen = false }
  function toggle() {
    if (!popupOpen) syncBarVisibility()
    popupOpen = !popupOpen
  }
  function syncBarVisibility() {
    if (!barVisibilityProbe.running) barVisibilityProbe.running = true
  }
  function syncPopupCardState() {
    Quickshell.execDetached([
      "omarchy-shell", "dim-it.service", "setPopupCardOpen",
      root.anyPopupCardOpen ? "true" : "false"
    ])
  }
  function applyDimItServiceStatus(raw) {
    if (!raw || String(raw).length > 8192) return
    var status = null
    try { status = JSON.parse(String(raw)) } catch (e) { status = null }
    if (!status || typeof status !== "object") return
    if (typeof status.statusRevision === "number") {
      if (status.statusRevision < root.latestServiceStatusRevision) return
      root.latestServiceStatusRevision = status.statusRevision
    }
    idleCycleActive = status.isIdle === true || status.barColorIdle === true
    if (typeof status.barGrayTestActive === "boolean") barGrayTestActive = status.barGrayTestActive
    if (typeof status.omarchyIdleEnabled === "boolean") {
      omarchyIdleEnabled = status.omarchyIdleEnabled
      omarchyIdleStatusLoaded = status.omarchyIdleStatusLoaded === true
      syncIdleDelayValues()
    }
    idleStatusLoaded = true
  }
  function setOmarchyIdlePluginEnabled(value) {
    if (!omarchyIdleStatusLoaded || omarchyIdleTogglePending) return
    omarchyIdleTogglePending = true
    omarchyIdleToggleError = ""
    idlePluginToggleProcess.command = ["omarchy-shell", "shell", "setPluginEnabled", "omarchy.idle", value ? "true" : "false"]
    idlePluginToggleProcess.running = true
  }
  function applyWorkspaceClockThemeColors(raw) {
    var values = {}
    var lines = String(raw || "").split("\n")
    var keys = ["accent", "muted", "background", "dark_background", "foreground",
      "light_foreground", "bright_foreground"]
    for (var i = 0; i < lines.length; i++) {
      var match = lines[i].match(/^\s*([a-z_]+)\s*=\s*["']?(#[0-9a-fA-F]{6}(?:[0-9a-fA-F]{2})?)["']?\s*$/)
      if (match && keys.indexOf(match[1]) >= 0) values[match[1]] = match[2]
    }
    if (Object.keys(values).length) {
      workspaceClockThemeColors = {
        accent: values.accent || workspaceClockThemeColors.accent,
        muted: values.muted || workspaceClockThemeColors.muted,
        background: values.background || workspaceClockThemeColors.background,
        darkBackground: values.dark_background || workspaceClockThemeColors.darkBackground,
        foreground: values.foreground || workspaceClockThemeColors.foreground,
        lightForeground: values.light_foreground || workspaceClockThemeColors.lightForeground,
        brightForeground: values.bright_foreground || workspaceClockThemeColors.brightForeground
      }
    }
  }
  function clockColorLuminance(colorValue) {
    var color = Qt.color(colorValue)
    function linear(channel) {
      return channel <= 0.04045 ? channel / 12.92 : Math.pow((channel + 0.055) / 1.055, 2.4)
    }
    return 0.2126 * linear(color.r) + 0.7152 * linear(color.g) + 0.0722 * linear(color.b)
  }
  function uniqueClockColors(colors) {
    var unique = []
    for (var i = 0; i < colors.length; i++) {
      var normalized = String(Qt.color(colors[i]))
      if (unique.indexOf(normalized) < 0) unique.push(normalized)
    }
    return unique
  }
  function randomThemeClockColor(candidates, excluded, previous) {
    var unique = root.uniqueClockColors(candidates)
    var available = []
    for (var i = 0; i < unique.length; i++) {
      if (excluded.indexOf(unique[i]) >= 0 || unique[i] === previous) continue
      available.push(unique[i])
    }
    if (available.length === 0) {
      for (var j = 0; j < unique.length; j++)
        if (excluded.indexOf(unique[j]) < 0) available.push(unique[j])
    }
    if (available.length === 0) available = unique
    return available[Math.floor(Math.random() * available.length)]
  }
  function randomContrastingClockColor(candidates, background, excluded, previous) {
    var unique = root.uniqueClockColors(candidates)
    var scores = []
    var maxScore = 0
    for (var i = 0; i < unique.length; i++) {
      var luminance = root.clockColorLuminance(unique[i])
      var backgroundLuminance = root.clockColorLuminance(background)
      var score = (Math.max(luminance, backgroundLuminance) + 0.05)
        / (Math.min(luminance, backgroundLuminance) + 0.05)
      scores.push(score)
      if (score > maxScore) maxScore = score
    }

    var eligible = []
    for (var j = 0; j < unique.length; j++) {
      if (scores[j] >= 4.5) eligible.push(unique[j])
    }
    if (eligible.length === 0) {
      for (var k = 0; k < unique.length; k++)
        if (scores[k] >= maxScore - 0.25) eligible.push(unique[k])
    }
    var available = []
    for (var n = 0; n < eligible.length; n++) {
      if (excluded.indexOf(eligible[n]) >= 0 || eligible[n] === previous) continue
      available.push(eligible[n])
    }
    if (available.length === 0) {
      for (var m = 0; m < eligible.length; m++)
        if (excluded.indexOf(eligible[m]) < 0) available.push(eligible[m])
    }
    if (available.length === 0) available = eligible
    return available[Math.floor(Math.random() * available.length)]
  }
  function applyWorkspaceClockColorPreset(mode) {
    if (!root.workspaceClockConfigLoaded) {
      root.workspaceClockColorError = strings.t("panel.clock_colors_not_ready")
      return
    }
    var config = ({})
    try {
      var raw = String(workspaceClockConfigFile.text() || "").trim()
      if (raw) config = JSON.parse(raw)
      if (!config || typeof config !== "object" || Array.isArray(config)) throw new Error("invalid clock settings")
    } catch (error) {
      root.workspaceClockColorError = strings.t("panel.clock_colors_error")
      return
    }

    config.emptyWorkspaceClockColorMode = mode === "generate" ? "generated" : "default"
    if (mode === "generate") {
      var theme = root.workspaceClockThemeColors
      var old = config.emptyWorkspaceClockColors || ({})
      var candidates = root.uniqueClockColors([theme.lightForeground, theme.brightForeground, theme.foreground, theme.accent])
      var themePalette = root.uniqueClockColors([theme.accent, theme.muted, theme.background,
        theme.darkBackground, theme.foreground, theme.lightForeground, theme.brightForeground])
      var nextPalette = null
      for (var attempt = 0; attempt < 8; attempt++) {
        var hourText = root.randomContrastingClockColor(candidates, theme.darkBackground, [], old.hourText || "")
        var minuteText = root.randomContrastingClockColor(candidates, theme.darkBackground,
          [hourText], old.minuteText || "")
        var dateText = root.randomContrastingClockColor(candidates, theme.darkBackground,
          [hourText, minuteText], old.dateText || "")
        var sharedAccent = root.randomThemeClockColor(themePalette, [], old.hourGlow || old.minuteGlow
          || old.dateGlow || old.dateOutline || "")
        nextPalette = {
          hourText: hourText, hourGlow: sharedAccent,
          minuteText: minuteText, minuteGlow: sharedAccent,
          dateText: dateText, dateOutline: sharedAccent, dateGlow: sharedAccent
        }
        if (JSON.stringify(nextPalette) !== JSON.stringify(old)) break
      }
      // Random retries are unlikely to collide, but guarantee a visible change
      // when the theme provides at least one alternate color.
      if (JSON.stringify(nextPalette) === JSON.stringify(old) && themePalette.length > 1) {
        var alternateAccent = themePalette.filter(function(color) {
          return color !== old.hourGlow && color !== old.minuteGlow
            && color !== old.dateGlow && color !== old.dateOutline
        })
        if (alternateAccent.length === 0)
          alternateAccent = themePalette.filter(function(color) { return color !== old.hourGlow })
        if (alternateAccent.length > 0) {
          var color = alternateAccent[Math.floor(Math.random() * alternateAccent.length)]
          nextPalette.hourGlow = color
          nextPalette.minuteGlow = color
          nextPalette.dateOutline = color
          nextPalette.dateGlow = color
        }
      }
      config.emptyWorkspaceClockColors = nextPalette
    } else {
      config.emptyWorkspaceClockColors = ({})
    }
    root.workspaceClockColorMode = config.emptyWorkspaceClockColorMode
    root.workspaceClockSettings = config
    workspaceClockColorError = ""
    workspaceClockConfigFile.setText(JSON.stringify(config, null, 2) + "\n")
  }
  function setWorkspaceClockSetting(key, value) {
    if (!root.workspaceClockConfigLoaded) return
    var config = {}
    for (var k in root.workspaceClockSettings) config[k] = root.workspaceClockSettings[k]
    config[key] = value
    root.workspaceClockSettings = config
    workspaceClockConfigFile.setText(JSON.stringify(config, null, 2) + "\n")
  }
  function setWorkspaceClockOnlyOnEmpty(value) {
    setWorkspaceClockSetting("onlyOnEmptyWorkspace", value === true)
  }
  function setWorkspaceClock24Hours(value) {
    setWorkspaceClockSetting("is12Hour", !(value === true))
  }
  function setWorkspaceClockMinutesInFront(value) {
    setWorkspaceClockSetting("minutesInFront", value === true)
  }
  function setWorkspaceClockPosition(axis, percentage) {
    if (!root.workspaceClockConfigLoaded) return
    var config = {}
    for (var key in root.workspaceClockSettings) config[key] = root.workspaceClockSettings[key]
    var numericValue = Number(percentage)
    if (axis === "x") {
      config.xRatio = Math.max(0, Math.min(100, numericValue)) / 100
      config.xOffset = 0
    } else if (axis === "y") {
      config.yRatio = Math.max(0, Math.min(100, numericValue)) / 100
      config.xOffset = 0
    } else if (axis === "size") {
      var fontScale = Number(config.fontScale !== undefined ? config.fontScale : 1)
      if (isNaN(fontScale) || fontScale <= 0) fontScale = 1
      var textPixels = Math.max(32, Math.min(root.workspaceClockMaxTextPixels, numericValue))
      config.fontSizeScale = textPixels / (152 * fontScale)
    }
    root.workspaceClockSettings = config
    workspaceClockConfigFile.setText(JSON.stringify(config, null, 2) + "\n")
  }
  function centerWorkspaceClock() {
    if (!root.workspaceClockConfigLoaded) return
    var config = {}
    for (var key in root.workspaceClockSettings) config[key] = root.workspaceClockSettings[key]
    config.xRatio = 0.5
    config.yRatio = 0.5
    config.xOffset = 0
    root.workspaceClockSettings = config
    workspaceClockConfigFile.setText(JSON.stringify(config, null, 2) + "\n")
  }
  function toggleBarGrayTest() {
    if (root.barGrayTestActive) {
      Quickshell.execDetached(["omarchy-shell", "dim-it.service", "stopBarGrayTest"])
    } else {
      Quickshell.execDetached(["omarchy-shell", "dim-it.service", "startBarGrayTest",
        String(root.blinkClockMode)])
    }
  }
  onBlinkClockModeChanged: if (barGrayTestActive)
    Quickshell.execDetached(["omarchy-shell", "dim-it.service", "setBarGrayTestMode", String(blinkClockMode)])
  onBlinkClockPhaseSecondsChanged: if (barGrayTestActive)
    Quickshell.execDetached(["omarchy-shell", "dim-it.service", "setBarGrayTestDuration", String(blinkClockPhaseSeconds)])
  onAnyPopupCardOpenChanged: syncPopupCardState()
  Component.onCompleted: {
    syncPopupCardState()
    syncBarVisibility()
    dimItServiceStatusProcess.running = true
  }
  function syncBarForeground() {
    if (!root.settingsLoaded) return
    if (foregroundSync.running) {
      foregroundSyncPending = true
      return
    }
    if (root.indicatorDimmed && root.bar) {
      foregroundSync.command = ["python3", root.foregroundScript, "apply", root.foregroundMode,
        String(root.themeForeground), String(root.themeActiveColor)]
    } else {
      foregroundSync.command = ["python3", root.foregroundScript, "restore"]
    }
    foregroundSync.running = true
  }
  onIndicatorDimmedChanged: syncBarForeground()
  onBarDimSecondsChanged: syncBarForeground()
  onForegroundModeChanged: if (indicatorDimmed) syncBarForeground()
  onThemeForegroundChanged: if (indicatorDimmed) syncBarForeground()
  onThemeActiveColorChanged: if (indicatorDimmed) syncBarForeground()
  onEnabledChanged: {
    if (!enabled) {
      idleCycleActive = false
      barGrayTestActive = false
      popupOpen = false
      syncBarForeground()
    }
  }
  function formatSeconds(seconds) {
    if (seconds < 60) return strings.t("time.seconds").arg(seconds)
    var minutes = Math.floor(seconds / 60)
    var remainder = seconds % 60
    return remainder ? strings.t("time.minute_seconds").arg(minutes).arg(remainder) : strings.t(minutes === 1 ? "time.minute" : "time.minutes").arg(minutes)
  }
  function formatTimeout(seconds) {
    return seconds <= 0 ? strings.t("time.off") : formatSeconds(seconds)
  }
  function clampTimeout(seconds, maximum) {
    return Math.max(0, Math.min(maximum, Math.round(Number(seconds) || 0)))
  }
  function syncIdleDelayValues() {
    if (omarchyIdleStatusLoaded && omarchyIdleEnabled && nativeIdleConfigLoaded) {
      screensaverSeconds = nativeScreensaverSeconds
      lockSeconds = nativeLockSeconds
    } else {
      screensaverSeconds = dimItScreensaverSeconds
      lockSeconds = dimItLockSeconds
    }
  }
  function applyConfig(raw) {
    if (settingsDirty) return
    var parsed = null
    try { parsed = JSON.parse(String(raw || "")) } catch (e) { parsed = null }
    if (!parsed || typeof parsed !== "object") return
    var legacySeconds = typeof parsed.dimSeconds === "number" && parsed.dimSeconds >= 1 && parsed.dimSeconds <= 3600
      ? Math.round(parsed.dimSeconds) : 60
    displayDimSeconds = typeof parsed.displayDimSeconds === "number" && parsed.displayDimSeconds >= 5 && parsed.displayDimSeconds <= 18000
      ? Math.round(parsed.displayDimSeconds) : legacySeconds
    barDimSeconds = typeof parsed.barDimSeconds === "number" && parsed.barDimSeconds >= 1 && parsed.barDimSeconds <= 18000
      ? Math.round(parsed.barDimSeconds) : legacySeconds
    monitorOffSeconds = typeof parsed.monitorOffSeconds === "number" && parsed.monitorOffSeconds >= 0
      ? clampTimeout(parsed.monitorOffSeconds, 3600) : 0
    if (typeof parsed.dimPercentage === "number" && parsed.dimPercentage >= 1 && parsed.dimPercentage <= 100) dimPercentage = Math.round(parsed.dimPercentage)
    if (typeof parsed.barColorDuringPlayback === "boolean") barColorDuringPlayback = parsed.barColorDuringPlayback
    else if (typeof parsed.playbackTimerEnabled === "boolean") barColorDuringPlayback = parsed.playbackTimerEnabled
    if (typeof parsed.hideBarEnabled === "boolean") {
      hideBarEnabled = parsed.hideBarEnabled
    }
    if (typeof parsed.screensaverSeconds === "number" && parsed.screensaverSeconds >= 0) {
      dimItScreensaverSeconds = clampTimeout(parsed.screensaverSeconds, 1800)
    }
    dimItLockSettingLoaded = typeof parsed.lockSeconds === "number" && parsed.lockSeconds >= 0
    if (dimItLockSettingLoaded) dimItLockSeconds = clampTimeout(parsed.lockSeconds, 10800)
    foregroundMode = ["very-dark", "black"].indexOf(parsed.foregroundMode) >= 0
      ? parsed.foregroundMode : "very-dark"
    if (typeof parsed.blinkClockEnabled === "boolean") blinkClockEnabled = parsed.blinkClockEnabled
    if (typeof parsed.blinkClockMode === "number" && parsed.blinkClockMode >= 1 && parsed.blinkClockMode <= 15)
      blinkClockMode = Math.round(parsed.blinkClockMode)
    if (typeof parsed.blinkClockPhaseSeconds === "number" && parsed.blinkClockPhaseSeconds >= 1 && parsed.blinkClockPhaseSeconds <= 10)
      blinkClockPhaseSeconds = Math.round(parsed.blinkClockPhaseSeconds)
    if (typeof parsed.enabled === "boolean") enabled = parsed.enabled
    settingsDirty = false
    syncIdleDelayValues()
  }
  function applyNativeConfig(raw) {
    if (nativeConfigDirty || !String(raw || "").trim()) return
    try {
      var parsed = JSON.parse(String(raw || ""))
      var idle = parsed && parsed.idle && typeof parsed.idle === "object" ? parsed.idle : ({})
      nativeScreensaverSeconds = typeof idle.screensaver === "number" && idle.screensaver >= 0
        ? clampTimeout(idle.screensaver, 1800) : 150
      nativeLockSeconds = typeof idle.lock === "number" && idle.lock >= 0
        ? clampTimeout(idle.lock, 10800) : 300
      nativeIdleConfigLoaded = true
      if (!dimItLockSettingLoaded) dimItLockSeconds = nativeLockSeconds
      syncIdleDelayValues()
      saveError = false
    } catch (e) {
      saveError = true
    }
  }
  function saveConfig() {
    var data = { displayDimSeconds: displayDimSeconds, barDimSeconds: barDimSeconds,
      screensaverSeconds: dimItScreensaverSeconds, lockSeconds: dimItLockSeconds, monitorOffSeconds: monitorOffSeconds,
      dimPercentage: dimPercentage, foregroundMode: foregroundMode,
      blinkClockEnabled: blinkClockEnabled, blinkClockMode: blinkClockMode,
      blinkClockPhaseSeconds: blinkClockPhaseSeconds,
      barColorDuringPlayback: barColorDuringPlayback,
      hideBarEnabled: hideBarEnabled,
      enabled: enabled }
    var output = JSON.stringify(data, null, 2) + "\n"
    if (configFile && typeof configFile.setText === "function") configFile.setText(output)
    settingsDirty = false
  }
  function saveNativeConfig() {
    try {
      var source = shellConfigFile.text()
      if (!String(source || "").trim()) throw new Error("Shell config is not loaded")
      var parsed = JSON.parse(source)
      if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) throw new Error("Invalid shell config")
      if (!parsed.idle || typeof parsed.idle !== "object" || Array.isArray(parsed.idle)) parsed.idle = ({})
      parsed.idle.screensaver = nativeScreensaverSeconds
      parsed.idle.lock = nativeLockSeconds
      nativeConfigDirty = true
      shellConfigFile.setText(JSON.stringify(parsed, null, 2) + "\n")
      saveError = false
    } catch (e) {
      saveError = true
    }
  }
  function selectDisplayTimeout(seconds) { displayDimSeconds = seconds; settingsDirty = true }
  function selectBarTimeout(seconds) { barDimSeconds = seconds; settingsDirty = true }
  function selectBlinkClockMode(mode) {
    if (mode === 0) {
      blinkClockEnabled = false
    } else {
      blinkClockEnabled = true
      blinkClockMode = mode
    }
    settingsDirty = true
  }
  function selectBlinkClockPhase(seconds) {
    blinkClockPhaseSeconds = Math.max(1, Math.min(10, Math.round(Number(seconds) || 1)))
    settingsDirty = true
  }
  function blinkModeColor(mode, phase) {
    var theme = root.themeForeground
    var modes = [
      ["transparent", "transparent"],
      ["#000000", theme], ["#404040", theme],
      ["#000000", "#404040"], ["#000000", "#B0B0B0"],
      ["#808080", "#404040"], ["#B0B0B0", "#404040"],
      ["#808080", "#000000"], ["transparent", "#808080"],
      ["transparent", theme], ["transparent", "#000000"],
      ["transparent", "#B0B0B0"], ["transparent", "#404040"],
      ["transparent", "#FFFFFF"], [theme, "#FFFFFF"],
      ["#808080", "#000000"]
    ]
    return mode >= 1 && mode <= 15 ? modes[mode][phase] : "transparent"
  }
  function blinkModePattern(mode, phase) {
    if (mode === 13) return phase === 0 ? "checker" : "rainbow"
    if (mode === 14) return phase === 0 ? "native" : "rainbow"
    if (mode === 15) return phase === 0 ? "rainbow" : "rainbow-reverse"
    return "solid"
  }
  function selectMonitorOffTimeout(seconds) { monitorOffSeconds = clampTimeout(seconds, 3600); settingsDirty = true }
  function selectScreensaverTimeout(seconds) {
    screensaverSeconds = clampTimeout(seconds, 1800)
    if (omarchyIdleStatusLoaded && omarchyIdleEnabled) {
      nativeScreensaverSeconds = screensaverSeconds
      nativeConfigDirty = true
    } else {
      dimItScreensaverSeconds = screensaverSeconds
      settingsDirty = true
    }
  }
  function selectLockTimeout(seconds) {
    lockSeconds = clampTimeout(seconds, 10800)
    if (omarchyIdleStatusLoaded && omarchyIdleEnabled) {
      nativeLockSeconds = lockSeconds
      nativeConfigDirty = true
    } else {
      dimItLockSeconds = lockSeconds
      settingsDirty = true
    }
  }
  function selectLevel(percent) { dimPercentage = percent; settingsDirty = true }
  function selectHideBar(value) {
    hideBarEnabled = value === true
    settingsDirty = true
    saveConfig()
    applyHideBarState()
  }
  function applyHideBarState() {
    var floatMode = hideBarEnabled ? "on" : "off"
    var barMode = hideBarEnabled ? "on" : "off"
    Quickshell.execDetached(["omarchy-shell", "io.github.zmata535-dev.clock", "setFloatMode", floatMode])
    barVisibilityAction.command = ["omarchy-toggle-bar", barMode]
    barVisibilityAction.running = true
  }
  function saveSettings() { saveConfig(); if (nativeConfigDirty) saveNativeConfig() }
  function restartShell() { Quickshell.execDetached(["omarchy", "restart", "shell"]) }

  property FileView configFile: FileView {
    path: root.configPath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onSaved: {
      root.settingsDirty = false
      Quickshell.execDetached(["omarchy-shell", "dim-it.service", "reloadSettings"])
    }
    onLoaded: {
      root.applyConfig(text())
      if (!root.settingsLoaded) {
        root.settingsLoaded = true
        root.syncBarForeground()
      }
    }
    onLoadFailed: {
      if (!root.settingsLoaded) {
        root.settingsLoaded = true
        root.syncBarForeground()
      }
    }
  }
  FileView {
    id: shellConfigFile
    path: root.shellConfigPath
    watchChanges: true
    atomicWrites: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.applyNativeConfig(text())
    onLoadFailed: root.saveError = true
    onSaved: {
      root.nativeConfigDirty = false
      root.saveError = false
      Quickshell.execDetached(["omarchy-shell", "shell", "reloadConfig"])
    }
  }
  FileView {
    id: themeColorsFile
    path: root.themeColorsPath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.applyWorkspaceClockThemeColors(text())
  }
  FileView {
    id: workspaceClockConfigFile
    path: root.workspaceClockConfigPath
    watchChanges: true
    atomicWrites: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      root.workspaceClockConfigLoaded = true
      try {
        var parsed = JSON.parse(String(text() || "{}"))
        root.workspaceClockSettings = parsed
        root.workspaceClockColorMode = parsed.emptyWorkspaceClockColorMode === "generated" ? "generated" : "default"
        root.workspaceClockColorError = ""
      } catch (error) {
        root.workspaceClockColorError = strings.t("panel.clock_colors_error")
      }
    }
    onLoadFailed: {
      root.workspaceClockConfigLoaded = true
      root.workspaceClockSettings = ({})
      root.workspaceClockColorMode = "default"
    }
  }
  Process {
    id: barVisibilityProbe
    command: ["bash", "-c", "if [[ -f $HOME/.local/state/omarchy/toggles/bar-off ]]; then echo hidden; else echo visible; fi"]
    stdout: SplitParser {
      onRead: function(line) {
        var state = String(line).trim()
        if (state === "hidden") root.hideBarEnabled = true
        else if (state === "visible") root.hideBarEnabled = false
      }
    }
  }
  Process {
    id: barVisibilityAction
    command: []
    onExited: root.syncBarVisibility()
  }
  Process {
    id: foregroundSync
    command: []
    onExited: {
      if (root.foregroundSyncPending) {
        root.foregroundSyncPending = false
        root.syncBarForeground()
      }
    }
  }
  FileView {
    id: stayAwakeFile
    path: root.stayAwakePath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.stayAwake = true
    onLoadFailed: root.stayAwake = false
  }
  Process {
    id: dimItServiceStatusProcess
    command: ["omarchy-shell", "dim-it.service", "status"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyDimItServiceStatus(String(text || ""))
    }
    onExited: function(exitCode) {
      if (exitCode !== 0) {
        root.idleCycleActive = false
        root.idleStatusLoaded = false
      }
    }
  }
  onStayAwakeChanged: {
    if (stayAwakeActive) idleCycleActive = false
  }
  onOmarchyIdleEnabledChanged: {
    if (stayAwakeActive) idleCycleActive = false
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰃞"
    slotSize: Style.bar.iconSlot
    active: root.indicatorDimmed
    useActiveColor: false
    foreground: root.enabled ? root.themeForeground : Commons.Color.muted
    tooltipText: root.omarchyIdleStatusLoaded && !root.omarchyIdleEnabled
      ? (root.enabled
        ? strings.t("tooltip.switch_on").arg(root.barDimSeconds)
        : strings.t("tooltip.switch_off"))
      : root.omarchyIdleEnabled ? strings.t("tooltip.omarchy_idle")
      : strings.t("tooltip.checking_idle")
    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) {
        if (!root.omarchyIdleStatusLoaded || root.omarchyIdleEnabled) return
        root.enabled = !root.enabled
        root.saveConfig()
      }
      else root.toggle()
    }
  }

  Process {
    id: idlePluginToggleProcess
    command: []
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var response = String(text || "").trim()
        if (response !== "ok") root.omarchyIdleToggleError = response || strings.t("panel.idle_toggle_error")
      }
    }
    onExited: function(exitCode) {
      if (exitCode !== 0 && !root.omarchyIdleToggleError)
        root.omarchyIdleToggleError = strings.t("panel.idle_toggle_error")
      root.omarchyIdleTogglePending = false
      Quickshell.execDetached(["omarchy-shell", "dim-it.service", "checkOmarchyIdle"])
    }
  }

  IpcHandler {
    target: root.moduleName
    function setServiceStatus(status: string): void { root.applyDimItServiceStatus(status) }
    function open(): void { root.broadcast("open") }
    function close(): void { root.broadcast("close") }
    function toggle(): void { root.broadcast("toggle") }
    function status(): string {
      return JSON.stringify({ isIdle: root.isIdle, barGrayTestActive: root.barGrayTestActive,
        foregroundMode: root.foregroundMode, displayDimSeconds: root.displayDimSeconds,
        barDimSeconds: root.barDimSeconds, monitorOffSeconds: root.monitorOffSeconds,
        lockSeconds: root.lockSeconds, screensaverSeconds: root.screensaverSeconds, themeForeground: String(root.themeForeground),
        barActive: root.bar ? String(root.bar.urgent) : "",
        idleCycleActive: root.idleCycleActive,
        idleStatusLoaded: root.idleStatusLoaded,
        omarchyIdleEnabled: root.omarchyIdleEnabled,
        omarchyIdleStatusLoaded: root.omarchyIdleStatusLoaded })
    }
  }

  PopupCard {
    id: popup
    anchorItem: button
    bar: root.bar
    owner: root
    open: root.popupOpen
    triggerMode: "click"
    onOpenChanged: {
      if (root.popupOpen !== open) root.popupOpen = open
      if (!open) Quickshell.execDetached(["omarchy-shell", "dim-it.service", "stopBarGrayTest"])
    }
    contentWidth: popup.fittedContentWidth(Style.space(360))
    contentHeight: popup.fittedContentHeight(contentColumn.implicitHeight)

    Column {
      id: contentColumn
      width: parent.width
      spacing: Style.space(4)

      RowLayout {
        width: parent.width
        spacing: Style.space(10)
        Text {
          text: "󰃞"
          color: Commons.Color.accent
          font.family: root.bar ? root.bar.fontFamily : Style.font.family
          font.pixelSize: Style.font.title
          Layout.alignment: Qt.AlignVCenter
        }
        Column {
          Layout.fillWidth: true
          Layout.alignment: Qt.AlignVCenter
          spacing: Style.space(2)
          Text {
            textFormat: Text.PlainText
            text: strings.t("panel.title")
            color: Commons.Color.popups.text
            font.family: root.bar ? root.bar.fontFamily : Style.font.family
            font.pixelSize: Style.font.subtitle
            font.bold: true
          }
          Text {
            visible: !root.enabled || root.stayAwakeActive
            textFormat: Text.PlainText
            text: !root.enabled ? strings.t("panel.paused")
              : root.stayAwakeActive ? strings.t("panel.stay_awake")
              : strings.t("panel.after_enabled")
                .arg(root.formatTimeout(root.displayDimSeconds))
                .arg(root.formatTimeout(root.barDimSeconds))
            color: Commons.Color.popups.text
            font.family: root.bar ? root.bar.fontFamily : Style.font.family
            font.pixelSize: Style.font.caption
            wrapMode: Text.WordWrap
          }
        }
        ToggleSwitch {
          id: enabledSwitch
          Layout.alignment: Qt.AlignVCenter
          checked: root.enabled
          interactive: true
          foreground: Commons.Color.popups.text
          accent: Commons.Color.accent
          onToggled: { root.enabled = !root.enabled; root.saveConfig() }
        }
      }

      PanelSeparator { width: parent.width; foreground: Commons.Color.popups.text }

      RowLayout {
        width: parent.width
        spacing: Style.space(8)
        Column {
          Layout.fillWidth: true
          Layout.alignment: Qt.AlignVCenter
          spacing: Style.space(1)
          Text {
            textFormat: Text.PlainText
            text: strings.t("panel.omarchy_idle")
            color: Commons.Color.popups.text
            font.family: root.bar ? root.bar.fontFamily : Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: true
          }
          Text {
            visible: root.omarchyIdleEnabled || !!root.omarchyIdleToggleError || !root.omarchyIdleStatusLoaded
            textFormat: Text.PlainText
            text: root.omarchyIdleToggleError ? root.omarchyIdleToggleError
              : !root.omarchyIdleStatusLoaded ? strings.t("panel.idle_status_loading")
              : strings.t("panel.idle_enabled_hint")
            color: Commons.Color.popups.text
            font.family: root.bar ? root.bar.fontFamily : Style.font.family
            font.pixelSize: Style.font.caption
            wrapMode: Text.WordWrap
          }
        }
        ToggleSwitch {
          id: idlePluginSwitch
          Layout.alignment: Qt.AlignVCenter
          checked: root.omarchyIdleEnabled
          interactive: root.omarchyIdleStatusLoaded && !root.omarchyIdleTogglePending
          busy: root.omarchyIdleTogglePending
          onToggled: root.setOmarchyIdlePluginEnabled(!root.omarchyIdleEnabled)
        }
      }

      PanelSeparator { width: parent.width; foreground: Commons.Color.popups.text }

      RowLayout {
        width: parent.width
        spacing: Style.space(8)
        TimerSetting {
          bar: root.bar
          settingWidth: parent.width - barColorButtons.implicitWidth - Style.space(8)
          label: strings.t("panel.bar_timer")
          displayValue: root.formatTimeout(root.barDimSeconds)
          value: root.barDimSeconds
          minimum: 1
          maximum: 45
          step: 1
          onSettingChanged: function(nextValue) { root.selectBarTimeout(nextValue) }
        }
        Row {
          id: barColorButtons
          spacing: Style.space(4)
          Layout.alignment: Qt.AlignVCenter
          Button {
            text: strings.t("panel.dark_gray")
            selected: root.foregroundMode === "very-dark"
            active: selected
            bordered: true
            foreground: Commons.Color.popups.text
            onClicked: { root.foregroundMode = "very-dark"; root.settingsDirty = true }
          }
          Button {
            text: strings.t("panel.black")
            selected: root.foregroundMode === "black"
            active: selected
            bordered: true
            foreground: Commons.Color.popups.text
            onClicked: { root.foregroundMode = "black"; root.settingsDirty = true }
          }
        }
      }

      RowLayout {
        width: parent.width
        Text {
          Layout.fillWidth: true
          textFormat: Text.PlainText
          text: strings.t("panel.bar_playback")
          color: Commons.Color.popups.text
          font.family: root.bar ? root.bar.fontFamily : Style.font.family
          font.pixelSize: Style.font.caption
          font.bold: true
        }
        ToggleSwitch {
          checked: root.barColorDuringPlayback
          onToggled: { root.barColorDuringPlayback = !root.barColorDuringPlayback; root.settingsDirty = true }
        }
        Text {
          Layout.fillWidth: true
          textFormat: Text.PlainText
          text: strings.t("panel.hide_bar")
          color: Commons.Color.popups.text
          font.family: root.bar ? root.bar.fontFamily : Style.font.family
          font.pixelSize: Style.font.caption
          font.bold: true
        }
        ToggleSwitch {
          checked: root.hideBarEnabled
          onToggled: root.selectHideBar(!root.hideBarEnabled)
        }
      }

      Column {
        width: parent.width
        spacing: Style.space(3)
        Text {
          textFormat: Text.PlainText
          text: strings.t("panel.blink_clock")
          color: Commons.Color.popups.text
          font.family: root.bar ? root.bar.fontFamily : Style.font.family
          font.pixelSize: Style.font.caption
          font.bold: true
        }
        GridLayout {
          width: parent.width
          columns: 8
          rowSpacing: Style.space(3)
          columnSpacing: Style.space(3)
          Repeater {
            model: 16
            delegate: BlinkModeSwatch {
              required property int index
              Layout.alignment: Qt.AlignLeft
              mode: index
              selected: index === 0 ? !root.blinkClockEnabled
                : root.blinkClockEnabled && root.blinkClockMode === index
              firstColor: root.blinkModeColor(index, 0)
              secondColor: root.blinkModeColor(index, 1)
              firstPattern: root.blinkModePattern(index, 0)
              secondPattern: root.blinkModePattern(index, 1)
              tooltipText: index === 0 ? strings.t("panel.clock_mode_off")
                : strings.t("panel.mode").arg(index).arg(strings.t("panel.clock_mode_" + index))
              onClicked: root.selectBlinkClockMode(index)
            }
          }
        }
        TimerSetting {
          visible: root.blinkClockEnabled
          bar: root.bar
          label: strings.t("panel.blink_phase_duration")
          displayValue: strings.t("time.seconds").arg(root.blinkClockPhaseSeconds)
          value: root.blinkClockPhaseSeconds
          minimum: 1
          maximum: 10
          step: 1
          onSettingChanged: function(nextValue) { root.selectBlinkClockPhase(nextValue) }
        }
      }

      Column {
        width: parent.width
        spacing: Style.space(3)
        Text {
          textFormat: Text.PlainText
          text: strings.t("panel.empty_workspace_clock")
          color: Commons.Color.popups.text
          font.family: root.bar ? root.bar.fontFamily : Style.font.family
          font.pixelSize: Style.font.caption
          font.bold: true
        }
        RowLayout {
          width: parent.width
          spacing: Style.space(6)
          Column {
            Layout.fillWidth: true
            Layout.minimumWidth: Style.space(70)
            Layout.preferredWidth: 1
            spacing: Style.space(1)
            RowLayout {
              width: parent.width
              Text {
                Layout.fillWidth: true
                textFormat: Text.PlainText
                text: strings.t("panel.clock_x")
                color: Commons.Color.popups.text
                font.family: root.bar ? root.bar.fontFamily : Style.font.family
                font.pixelSize: Style.font.caption
                font.bold: true
              }
              Text {
                textFormat: Text.PlainText
                text: root.workspaceClockPositionPercent.x + "%"
                color: Commons.Color.popups.text
                font.family: root.bar ? root.bar.fontFamily : Style.font.family
                font.pixelSize: Style.font.caption
              }
            }
            PanelSlider {
              bar: root.bar
              width: parent.width
              Layout.fillWidth: true
              height: Style.space(18)
              knobSize: Style.space(12)
              minimum: 0
              maximum: 100
              step: 1
              integer: true
              value: root.workspaceClockPositionPercent.x
              onMoved: function(value) { root.setWorkspaceClockPosition("x", value) }
            }
          }
          Column {
            Layout.fillWidth: true
            Layout.minimumWidth: Style.space(70)
            Layout.preferredWidth: 1
            spacing: Style.space(1)
            RowLayout {
              width: parent.width
              Text {
                Layout.fillWidth: true
                textFormat: Text.PlainText
                text: strings.t("panel.clock_y")
                color: Commons.Color.popups.text
                font.family: root.bar ? root.bar.fontFamily : Style.font.family
                font.pixelSize: Style.font.caption
                font.bold: true
              }
              Text {
                textFormat: Text.PlainText
                text: root.workspaceClockPositionPercent.y + "%"
                color: Commons.Color.popups.text
                font.family: root.bar ? root.bar.fontFamily : Style.font.family
                font.pixelSize: Style.font.caption
              }
            }
            PanelSlider {
              bar: root.bar
              width: parent.width
              Layout.fillWidth: true
              height: Style.space(18)
              knobSize: Style.space(12)
              minimum: 0
              maximum: 100
              step: 1
              integer: true
              value: root.workspaceClockPositionPercent.y
              onMoved: function(value) { root.setWorkspaceClockPosition("y", value) }
            }
          }
          Button {
            Layout.alignment: Qt.AlignVCenter
            text: strings.t("panel.center")
            bordered: true
            foreground: Commons.Color.popups.text
            onClicked: root.centerWorkspaceClock()
          }
        }
        RowLayout {
          width: parent.width
          spacing: Style.space(6)
          Column {
            Layout.fillWidth: true
            Layout.minimumWidth: Style.space(110)
            spacing: Style.space(1)
            RowLayout {
              width: parent.width
              Text {
                Layout.fillWidth: true
                textFormat: Text.PlainText
                text: strings.t("panel.clock_size")
                color: Commons.Color.popups.text
                font.family: root.bar ? root.bar.fontFamily : Style.font.family
                font.pixelSize: Style.font.caption
                font.bold: true
              }
              Text {
                textFormat: Text.PlainText
                text: root.workspaceClockSizePixels + " px"
                color: Commons.Color.popups.text
                font.family: root.bar ? root.bar.fontFamily : Style.font.family
                font.pixelSize: Style.font.caption
              }
            }
            PanelSlider {
              bar: root.bar
              width: parent.width
              height: Style.space(18)
              knobSize: Style.space(12)
              minimum: 32
              maximum: root.workspaceClockMaxTextPixels
              step: 1
              integer: true
              value: root.workspaceClockSizePixels
              onMoved: function(value) { root.setWorkspaceClockPosition("size", value) }
            }
          }
          RowLayout {
            Layout.alignment: Qt.AlignVCenter
            spacing: Style.space(2)
            Text {
              Layout.maximumWidth: Style.space(78)
              textFormat: Text.PlainText
              text: strings.t("panel.minutes_in_front")
              color: Commons.Color.popups.text
              font.family: root.bar ? root.bar.fontFamily : Style.font.family
              font.pixelSize: Style.font.caption
              font.bold: true
              wrapMode: Text.WordWrap
            }
            ToggleSwitch {
              checked: root.workspaceClockSettings.minutesInFront !== false
              interactive: root.workspaceClockConfigLoaded
              onToggled: root.setWorkspaceClockMinutesInFront(!(root.workspaceClockSettings.minutesInFront !== false))
            }
          }
        }
        RowLayout {
          width: parent.width
          spacing: Style.space(6)
          Text {
            Layout.fillWidth: true
            textFormat: Text.PlainText
            text: strings.t("panel.only_empty_workspace")
            color: Commons.Color.popups.text
            font.family: root.bar ? root.bar.fontFamily : Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: true
            wrapMode: Text.WordWrap
          }
          ToggleSwitch {
            checked: root.workspaceClockSettings.onlyOnEmptyWorkspace === true
            interactive: root.workspaceClockConfigLoaded
            onToggled: root.setWorkspaceClockOnlyOnEmpty(!root.workspaceClockSettings.onlyOnEmptyWorkspace)
          }
          Text {
            textFormat: Text.PlainText
            text: strings.t("panel.twenty_four_hours")
            color: Commons.Color.popups.text
            font.family: root.bar ? root.bar.fontFamily : Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: true
          }
          ToggleSwitch {
            checked: root.workspaceClockSettings.is12Hour === false
            interactive: root.workspaceClockConfigLoaded
            onToggled: root.setWorkspaceClock24Hours(!(root.workspaceClockSettings.is12Hour === false))
          }
        }
        RowLayout {
          width: parent.width
          spacing: Style.space(4)
          Text {
            textFormat: Text.PlainText
            text: strings.t("panel.color")
            color: Commons.Color.popups.text
            font.family: root.bar ? root.bar.fontFamily : Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: true
            elide: Text.ElideRight
          }
          Button {
            text: strings.t("panel.default")
            selected: root.workspaceClockColorMode === "default"
            active: selected
            bordered: true
            foreground: Commons.Color.popups.text
            onClicked: root.applyWorkspaceClockColorPreset("default")
          }
          Button {
            text: strings.t("panel.generate")
            selected: root.workspaceClockColorMode === "generated"
            active: selected
            bordered: true
            foreground: Commons.Color.popups.text
            onClicked: root.applyWorkspaceClockColorPreset("generate")
          }
          Repeater {
            model: root.workspaceClockColorPreview
            delegate: RowLayout {
              required property var modelData
              Layout.fillWidth: true
              spacing: Style.space(2)
              Text {
                textFormat: Text.PlainText
                text: modelData.label
                color: Commons.Color.popups.text
                font.family: root.bar ? root.bar.fontFamily : Style.font.family
                font.pixelSize: Style.font.caption
                font.bold: true
              }
              Rectangle {
                width: Style.space(12)
                height: Style.space(10)
                color: modelData.text
                border.width: Style.normalBorderWidth
                border.color: modelData.outline !== undefined ? modelData.outline : Commons.Color.popups.text
              }
              Rectangle {
                visible: root.workspaceClockColorMode !== "generated"
                width: Style.space(12)
                height: Style.space(10)
                color: modelData.glow || "transparent"
                border.width: Style.normalBorderWidth
                border.color: Commons.Color.popups.text
              }
            }
          }
          Rectangle {
            visible: root.workspaceClockColorMode === "generated"
            width: Style.space(12)
            height: Style.space(10)
            color: {
              var colors = root.workspaceClockSettings.emptyWorkspaceClockColors || ({})
              return colors.hourGlow || colors.minuteGlow || colors.dateGlow
                || colors.dateOutline || root.workspaceClockThemeColors.accent
            }
            border.width: Style.normalBorderWidth
            border.color: Commons.Color.popups.text
          }
        }
        Text {
          visible: root.workspaceClockColorError !== ""
          width: parent.width
          textFormat: Text.PlainText
          text: root.workspaceClockColorError
          color: Commons.Color.popups.text
          font.family: root.bar ? root.bar.fontFamily : Style.font.family
          font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
        }
      }

      Row {
        width: parent.width
        spacing: Style.space(8)
        TimerSetting {
          bar: root.bar
          settingWidth: (parent.width - Style.space(8)) / 2
          label: strings.t("panel.display_timer")
          displayValue: root.formatTimeout(root.displayDimSeconds)
          value: root.displayDimSeconds
          minimum: 5
          maximum: 300
          step: 5
          onSettingChanged: function(nextValue) { root.selectDisplayTimeout(nextValue) }
        }
        TimerSetting {
          bar: root.bar
          settingWidth: (parent.width - Style.space(8)) / 2
          label: strings.t("panel.brightness")
          displayValue: root.dimPercentage + "%"
          value: root.dimPercentage
          minimum: 1
          maximum: 100
          step: 1
          onSettingChanged: function(nextValue) { root.selectLevel(nextValue) }
        }
      }

      Row {
        width: parent.width
        spacing: Style.space(8)
        TimerSetting {
          bar: root.bar
          settingWidth: (parent.width - Style.space(8)) / 2
          label: strings.t("panel.screensaver_timer")
          displayValue: root.formatTimeout(root.screensaverSeconds)
          value: root.screensaverSeconds
          minimum: 0
          maximum: 1800
          step: 15
          onSettingChanged: function(nextValue) { root.selectScreensaverTimeout(nextValue) }
        }
        TimerSetting {
          bar: root.bar
          settingWidth: (parent.width - Style.space(8)) / 2
          label: strings.t("panel.monitor_off_timer")
          displayValue: root.formatTimeout(root.monitorOffSeconds)
          value: root.monitorOffSeconds
          minimum: 0
          maximum: 3600
          step: 15
          onSettingChanged: function(nextValue) { root.selectMonitorOffTimeout(nextValue) }
        }
      }

      TimerSetting {
        bar: root.bar
        label: strings.t("panel.omarchy_lock_timer")
        displayValue: root.formatTimeout(root.lockSeconds)
        value: root.lockSeconds
        minimum: 0
        maximum: 10800
        step: 30
        onSettingChanged: function(nextValue) { root.selectLockTimeout(nextValue) }
      }

      Text {
        width: parent.width
        visible: root.stayAwakeActive || root.saveError
        textFormat: Text.PlainText
        text: root.stayAwakeActive
          ? strings.t("panel.stay_awake")
          : strings.t("panel.save_error")
        color: Commons.Color.popups.text
        font.family: root.bar ? root.bar.fontFamily : Style.font.family
        font.pixelSize: Style.font.caption
        wrapMode: Text.WordWrap
      }

      RowLayout {
        width: parent.width
        spacing: Style.space(8)
        Button {
          iconText: "󰆓"
          tooltipText: strings.t("panel.save")
          Layout.minimumWidth: Style.space(34)
          Layout.preferredWidth: Style.space(34)
          Layout.maximumWidth: Style.space(34)
          bordered: true
          foreground: Commons.Color.popups.text
          onClicked: root.saveSettings()
        }
        Button {
          iconText: "󰑐"
          tooltipText: strings.t("panel.restart_shell")
          Layout.minimumWidth: Style.space(34)
          Layout.preferredWidth: Style.space(34)
          Layout.maximumWidth: Style.space(34)
          bordered: true
          foreground: Commons.Color.popups.text
          onClicked: root.restartShell()
        }
        Button {
          iconText: root.barGrayTestActive ? "󰓛" : "󰐊"
          tooltipText: strings.t(root.barGrayTestActive ? "panel.stop_preview" : "panel.test")
          Layout.minimumWidth: Style.space(34)
          Layout.preferredWidth: Style.space(34)
          Layout.maximumWidth: Style.space(34)
          bordered: true
          foreground: Commons.Color.popups.text
          onClicked: root.toggleBarGrayTest()
        }
        Item { Layout.fillWidth: true }
        Button {
          iconText: "×"
          tooltipText: strings.t("panel.close")
          Layout.minimumWidth: Style.space(34)
          Layout.preferredWidth: Style.space(34)
          Layout.maximumWidth: Style.space(34)
          bordered: true
          foreground: Commons.Color.popups.text
          onClicked: root.close()
        }
      }
    }
  }

  Component.onDestruction: {
    Quickshell.execDetached(["python3", root.foregroundScript, "restore"])
  }
}
