const GRID = 12

function getWindow(appName) {
  if (appName) {
    const app = hs.application.matchingName(appName)
    return app ? app.mainWindow : null
  }
  return hs.window.focusedWindow()
}

function place(start, width, appName) {
  const win = getWindow(appName)
  if (!win) return
  const screen = win.screen.frame
  win.frame = new HSRect(
    screen.x + (screen.w * start) / GRID,
    screen.y,
    (screen.w * width) / GRID,
    screen.h
  )
}

function leftHalf(appName) {
  place(0, 6, appName)
}
function rightHalf(appName) {
  place(6, 6, appName)
}
function leftThird(appName) {
  place(0, 4, appName)
}
function centerThird(appName) {
  place(4, 4, appName)
}
function rightThird(appName) {
  place(8, 4, appName)
}
function leftTwoThirds(appName) {
  place(0, 8, appName)
}
function rightTwoThirds(appName) {
  place(4, 8, appName)
}

function maximize(appName) {
  const win = getWindow(appName)
  if (!win) return
  hs.window.maximize(win)
}

function center(appName) {
  const win = getWindow(appName)
  if (!win) return
  win.centerOnScreen()
}

function topHalf(appName) {
  const win = getWindow(appName)
  if (!win) return
  const screen = win.screen.frame
  win.frame = new HSRect(screen.x, screen.y, screen.w, screen.h / 2)
}

function bottomHalf(appName) {
  const win = getWindow(appName)
  if (!win) return
  const screen = win.screen.frame
  win.frame = new HSRect(screen.x, screen.y + screen.h / 2, screen.w, screen.h / 2)
}

const positions = {
  left: leftHalf,
  right: rightHalf,
  top: topHalf,
  bottom: bottomHalf,
  maximize,
  center,
  leftThird,
  centerThird,
  rightThird,
  leftTwoThirds,
  rightTwoThirds,
}

function applyLayout(layout) {
  for (const item of layout) {
    const appName = item[0]
    const position = item[1]
    if (Array.isArray(position)) {
      place(position[0], position[1], appName)
    } else {
      const fn = positions[position]
      if (fn) fn(appName)
    }
  }
}

module.exports = {
  place,
  leftHalf,
  rightHalf,
  leftThird,
  centerThird,
  rightThird,
  leftTwoThirds,
  rightTwoThirds,
  maximize,
  center,
  topHalf,
  bottomHalf,
  applyLayout,
}
