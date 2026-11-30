local M = {}

local GRID = 12

-- 指定アプリのウィンドウを取得（nilならフォーカス中のウィンドウ）
local function getWindow(appName)
    if appName then
        local app = hs.application.get(appName)
        if app then
            return app:mainWindow()
        end
        return nil
    end
    return hs.window.focusedWindow()
end

-- 20分割グリッドでウィンドウを配置
-- start: 開始位置 (0-19), width: 幅 (1-20)
function M.place(start, width, appName)
    local win = getWindow(appName)
    if not win then return end
    local screen = win:screen():frame()
    win:setFrame({
        x = screen.x + screen.w * start / GRID,
        y = screen.y,
        w = screen.w * width / GRID,
        h = screen.h
    })
end

-- 便利関数（既存互換）
function M.leftHalf(appName)    M.place(0, 6, appName) end
function M.rightHalf(appName)   M.place(6, 6, appName) end
function M.leftThird(appName)   M.place(0, 4, appName) end
function M.centerThird(appName) M.place(4, 4, appName) end
function M.rightThird(appName)  M.place(8, 4, appName) end
function M.leftTwoThirds(appName)  M.place(0, 8, appName) end
function M.rightTwoThirds(appName) M.place(4, 8, appName) end

function M.maximize(appName)
    local win = getWindow(appName)
    if not win then return end
    win:maximize()
end

function M.center(appName)
    local win = getWindow(appName)
    if not win then return end
    win:centerOnScreen()
end

function M.topHalf(appName)
    local win = getWindow(appName)
    if not win then return end
    local screen = win:screen():frame()
    win:setFrame({
        x = screen.x,
        y = screen.y,
        w = screen.w,
        h = screen.h / 2
    })
end

function M.bottomHalf(appName)
    local win = getWindow(appName)
    if not win then return end
    local screen = win:screen():frame()
    win:setFrame({
        x = screen.x,
        y = screen.y + screen.h / 2,
        w = screen.w,
        h = screen.h / 2
    })
end

-- 複数アプリを一括配置するレイアウト
-- layout: { {appName, position}, ... }
-- position: 文字列キー or {start, width} テーブル
function M.applyLayout(layout)
    local positions = {
        left = M.leftHalf,
        right = M.rightHalf,
        top = M.topHalf,
        bottom = M.bottomHalf,
        maximize = M.maximize,
        center = M.center,
        leftThird = M.leftThird,
        centerThird = M.centerThird,
        rightThird = M.rightThird,
        leftTwoThirds = M.leftTwoThirds,
        rightTwoThirds = M.rightTwoThirds,
    }
    for _, item in ipairs(layout) do
        local appName, position = item[1], item[2]
        if type(position) == "table" then
            -- {start, width} で直接指定
            M.place(position[1], position[2], appName)
        else
            local fn = positions[position]
            if fn then
                fn(appName)
            end
        end
    end
end

return M
