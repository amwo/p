local window = require("modules.window")

-- Window management (ctrl+shift+.)
local windowModal = hs.hotkey.modal.new({"ctrl", "shift"}, ".")

windowModal:bind("", "escape", function() windowModal:exit() end)
windowModal:bind("", "h", function() window.leftHalf(); windowModal:exit() end)
windowModal:bind("", "l", function() window.rightHalf(); windowModal:exit() end)
windowModal:bind("", "k", function() window.topHalf(); windowModal:exit() end)
windowModal:bind("", "j", function() window.bottomHalf(); windowModal:exit() end)
windowModal:bind("", "m", function() window.maximize(); windowModal:exit() end)
windowModal:bind("", "c", function() window.center(); windowModal:exit() end)

-- プリセットレイアウト
-- 1: Google Chrome左5/12, Ghostty右7/12
windowModal:bind("", "1", function()
  local f = hs.screen.mainScreen():frame()

  local function set(app, x, y, w, h)
    local a = hs.application.find(app)
    local win = a and a:mainWindow()
    if win then
      win:setFrame({
        x = f.x + f.w * x,
        y = f.y + f.h * y,
        w = f.w * w,
        h = f.h * h
      })
    end
  end

  -- 左：Chrome
  set("Google Chrome", 0,      0, 4.6/12, 1)

  -- 右上：Alacritty 60%
  set("Alacritty",     4.6/12, 0,   7.4/12, 0.6)

  -- 右下：Codex / Claude 40%
  set("Codex",         4.6/12, 0.6, 3.7/12, 0.4)
  set("Claude",        8.3/12, 0.6, 3.7/12, 0.4)

  windowModal:exit()
end)

-- 1: Google Chrome左5/12, Ghostty右7/12
windowModal:bind("", "2", function()
  local f = hs.screen.mainScreen():frame()

  local function set(app, x, y, w, h)
    local a = hs.application.find(app)
    local win = a and a:mainWindow()
    if win then
      win:setFrame({
        x = f.x + f.w * x,
        y = f.y + f.h * y,
        w = f.w * w,
        h = f.h * h
      })
    end
  end

  -- 左：Chrome
  set("Google Chrome", 0,      0, 4.6/12, 1)

  -- 右上：Alacritty 60%
  set("Alacritty",     4.6/12, 0,   7.4/12, 0.5)

  -- 右下：Codex / Claude 40%
  set("Ghostty",         4.6/12, 0.5, 7.4/12, 0.5)

  windowModal:exit()
end)

function windowModal:entered()
    hs.alert.show("Window: h/l/j/k/m/c | Layout: 1", 1)
end

hs.hotkey.bind({"ctrl"}, ";", function()
    hs.application.launchOrFocus("Google Chrome")
end)

hs.hotkey.bind({"ctrl"}, "i", function()
    hs.keycodes.currentSourceID("com.google.inputmethod.Japanese.Roman")
    hs.application.launchOrFocus("Alacritty")
end)

hs.hotkey.bind({"ctrl","shift"}, "i", function()
    hs.keycodes.currentSourceID("com.google.inputmethod.Japanese.Roman")
    hs.application.launchOrFocus("Ghostty")
end)


local maxToggleFrames = {}
hs.hotkey.bind({"cmd"}, "m", function()
    local win = hs.window.focusedWindow()
    if not win then return end
    local id = win:id()
    local sf = win:screen():frame()        -- 現在のウィンドウがある画面（マルチモニタ対応）
    local cur = win:frame()
    local function near(a, b) return math.abs(a - b) < 5 end
    local isMax = near(cur.x, sf.x) and near(cur.y, sf.y)
        and near(cur.w, sf.w) and near(cur.h, sf.h)
    if isMax and maxToggleFrames[id] then
        win:setFrame(maxToggleFrames[id])  -- 元に戻す
        maxToggleFrames[id] = nil
    else
        maxToggleFrames[id] = cur          -- 今のサイズを保存して最大化
        win:setFrame(sf)
    end
end)