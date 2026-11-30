const window = require("./modules/window.js")

const APP_BUNDLES = {
  "Google Chrome": "com.google.Chrome",
  Alacritty: "org.alacritty",
  Ghostty: "com.mitchellh.ghostty",
  Claude: "com.anthropic.claudefordesktop",
  Codex: "com.openai.codex",
  ChatGPT: "com.openai.codex",
}

function launchOrFocus(name) {
  const bundleID = APP_BUNDLES[name]
  if (bundleID) {
    hs.application.launchOrFocus(bundleID)
    return
  }
  const app = hs.application.matchingName(name)
  if (app) app.activate()
}

function setAppFrame(appName, f, x, y, w, h) {
  const app =
    hs.application.matchingName(appName) ||
    (APP_BUNDLES[appName]
      ? hs.application.matchingBundleID(APP_BUNDLES[appName])
      : null)
  const win = app && app.mainWindow
  if (!win) return
  win.frame = new HSRect(f.x + f.w * x, f.y + f.h * y, f.w * w, f.h * h)
}

const windowModal = hs.hotkey.createModal(["ctrl", "shift"], ".")

windowModal.bind([], "escape", () => windowModal.exit())
windowModal.bind([], "h", () => {
  window.leftHalf()
  windowModal.exit()
})
windowModal.bind([], "l", () => {
  window.rightHalf()
  windowModal.exit()
})
windowModal.bind([], "k", () => {
  window.topHalf()
  windowModal.exit()
})
windowModal.bind([], "j", () => {
  window.bottomHalf()
  windowModal.exit()
})
windowModal.bind([], "m", () => {
  window.maximize()
  windowModal.exit()
})
windowModal.bind([], "c", () => {
  window.center()
  windowModal.exit()
})

// 1: Chrome左 / Alacritty右上 / Codex・Claude右下
windowModal.bind([], "1", () => {
  const f = hs.screen.main().frame
  setAppFrame("Google Chrome", f, 0, 0, 4.6 / 12, 1)
  setAppFrame("Alacritty", f, 4.6 / 12, 0, 7.4 / 12, 0.6)
  setAppFrame("Codex", f, 4.6 / 12, 0.6, 3.7 / 12, 0.4)
  setAppFrame("Claude", f, 8.3 / 12, 0.6, 3.7 / 12, 0.4)
  windowModal.exit()
})

// 2: Chrome左 / Alacritty右上 / Ghostty右下
windowModal.bind([], "2", () => {
  const f = hs.screen.main().frame
  setAppFrame("Google Chrome", f, 0, 0, 4.6 / 12, 1)
  setAppFrame("Alacritty", f, 4.6 / 12, 0, 7.4 / 12, 0.5)
  setAppFrame("Ghostty", f, 4.6 / 12, 0.5, 7.4 / 12, 0.5)
  windowModal.exit()
})

windowModal.onEnter = () => {
  hs.ui.alert("Window: h/l/j/k/m/c | Layout: 1").duration(1).show()
}

hs.hotkey.bind(["ctrl"], ";", () => {
  launchOrFocus("Google Chrome")
})

hs.hotkey.bind(["ctrl"], "i", () => {
  hs.keycodes.setSourceID("com.google.inputmethod.Japanese.Roman")
  launchOrFocus("Alacritty")
})

hs.hotkey.bind(["ctrl", "shift"], "i", () => {
  hs.keycodes.setSourceID("com.google.inputmethod.Japanese.Roman")
  launchOrFocus("Ghostty")
})

const maxToggleFrames = {}
hs.hotkey.bind(["cmd"], "m", () => {
  const win = hs.window.focusedWindow()
  if (!win) return
  const id = win.id
  const sf = win.screen.frame
  const cur = win.frame
  const near = (a, b) => Math.abs(a - b) < 5
  const isMax =
    near(cur.x, sf.x) &&
    near(cur.y, sf.y) &&
    near(cur.w, sf.w) &&
    near(cur.h, sf.h)
  if (isMax && maxToggleFrames[id]) {
    win.frame = maxToggleFrames[id]
    delete maxToggleFrames[id]
  } else {
    maxToggleFrames[id] = new HSRect(cur.x, cur.y, cur.w, cur.h)
    win.frame = new HSRect(sf.x, sf.y, sf.w, sf.h)
  }
})
