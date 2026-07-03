-- License-gated Loader (LocalScript)
-- Put into StarterPlayerScripts. Shows key-entry first, then executes your hub if key valid.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ===== НАСТРОЙКА: СПИСОК РАЗРЕШЁННЫХ КЛЮЧЕЙ =====
local allowedKeys = {
    ["A7F3-1B2C-9D0E"] = true,
    ["X4K8-M2Q1-Z9L7"] = true,
    ["R2N6-5T8Y-3U1P"] = true,
    ["H9J2-4V6B-0C3D"] = true,
    ["P0L1-8K7M-2Q3W"] = true,
    ["Z3X9-C5V2-B1N8"] = true,
    ["M6T4-R8Y1-Q2W7"] = true,
    ["F1G9-H3J6-K4L2"] = true,
    ["S8D2-7F5G-1H0J"] = true,
    ["V3B7-N2M6-T1R4"] = true,
    ["C9X1-L8K3-Z5Q2"] = true,
    ["Y4T6-R2E8-W0Q3"] = true,
    ["N1M5-B7V2-C9X4"] = true,
    ["K8J3-H2G6-F1D9"] = true,
    ["Q2W4-E6R8-T0Y1"] = true,
    ["L7P3-O9I2-U6Y4"] = true,
    ["B5N2-V8C1-X3Z9"] = true,
    ["D4F7-G1H3-J9K2"] = true,
    ["E8R6-T2Y1-U4I3"] = true,
    ["O3P9-L2K6-M7N1"] = true,
    ["Z1X4-C6V8-B2N7"] = true,
    ["R5T2-Y8U1-I3O4"] = true,
    ["M9K7-J2H4-G6F1"] = true,
    ["S2D8-F5G1-H3J9"] = true,
    ["P4L6-K1M8-Q2W9"] = true
}

-- ===== НАСТРОЙКА: ССЫЛКА НА ТВОЙ ХАБ =====
local HUB_URL = "https://raw.githubusercontent.com/ccdushii/zzzzzzzzz/refs/heads/main/ssssssssss"

-- ===== ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ =====
local function makeCorner(inst, r)
    local c = Instance.new("UICorner", inst)
    c.CornerRadius = UDim.new(0, r or 10)
    return c
end

local function tween(inst, props, info)
    info = info or TweenInfo.new(0.26, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    pcall(function() TweenService:Create(inst, info, props):Play() end)
end

-- ===== ПРОВЕРКА КЛЮЧА =====
local function validateKey(key)
    if not key then return false end
    return allowedKeys[key:gsub("^%s*(.-)%s*$", "%1")] == true
end

-- ===== GUI ВВОДА КЛЮЧА =====
local LOGIN_GUI_NAME = "MenuLoginGui_v1"
local attempts = 0
local maxAttempts = 5
local keyValid = false

local function createLoginGui()
    -- удаляем старый логин если был
    local old = playerGui:FindFirstChild(LOGIN_GUI_NAME)
    if old then pcall(function() old:Destroy() end) end

    local screen = Instance.new("ScreenGui", playerGui)
    screen.Name = LOGIN_GUI_NAME
    screen.ResetOnSpawn = false

    local frame = Instance.new("Frame", screen)
    frame.Size = UDim2.new(0, 420, 0, 180)
    frame.Position = UDim2.new(0.5, 0, 0.5, 0)
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.BackgroundColor3 = Color3.fromRGB(24, 24, 26)
    makeCorner(frame, 12)

    local title = Instance.new("TextLabel", frame)
    title.Size = UDim2.new(1, -40, 0, 48)
    title.Position = UDim2.new(0, 20, 0, 12)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 20
    title.TextColor3 = Color3.fromRGB(245, 245, 245)
    title.Text = "Enter License Key"

    local desc = Instance.new("TextLabel", frame)
    desc.Size = UDim2.new(1, -40, 0, 28)
    desc.Position = UDim2.new(0, 20, 0, 56)
    desc.BackgroundTransparency = 1
    desc.Font = Enum.Font.Gotham
    desc.TextSize = 13
    desc.TextColor3 = Color3.fromRGB(200, 200, 205)
    desc.Text = "Please enter your license key to unlock the menu."
    desc.TextXAlignment = Enum.TextXAlignment.Left

    local input = Instance.new("TextBox", frame)
    input.Size = UDim2.new(1, -40, 0, 36)
    input.Position = UDim2.new(0, 20, 0, 90)
    input.BackgroundColor3 = Color3.fromRGB(32, 32, 36)
    input.TextColor3 = Color3.fromRGB(235, 235, 235)
    input.Font = Enum.Font.Gotham
    input.TextSize = 16
    input.Text = ""
    input.ClearTextOnFocus = false
    makeCorner(input, 8)

    local status = Instance.new("TextLabel", frame)
    status.Size = UDim2.new(1, -40, 0, 20)
    status.Position = UDim2.new(0, 20, 0, 132)
    status.BackgroundTransparency = 1
    status.Font = Enum.Font.Gotham
    status.TextSize = 13
    status.TextColor3 = Color3.fromRGB(220, 100, 100)
    status.Text = ""

    local submit = Instance.new("TextButton", frame)
    submit.Size = UDim2.new(0, 120, 0, 36)
    submit.Position = UDim2.new(1, -140, 0, 86)
    submit.BackgroundColor3 = Color3.fromRGB(64, 48, 104)
    submit.Font = Enum.Font.GothamBold
    submit.TextSize = 15
    submit.TextColor3 = Color3.fromRGB(245, 245, 245)
    submit.Text = "Submit"
    makeCorner(submit, 8)

    local function setStatus(msg, color)
        status.Text = msg or ""
        if color then status.TextColor3 = color end
    end

    local function onSuccess()
        setStatus("Key accepted. Loading hub...", Color3.fromRGB(100, 220, 140))
        keyValid = true
        pcall(function() screen:Destroy() end)
        -- ===== ЗАПУСК ТВОЕГО ХАБА =====
        loadstring(game:HttpGet(HUB_URL))()
    end

    local function onFail(err)
        attempts = attempts + 1
        if attempts >= maxAttempts then
            setStatus("Too many incorrect attempts. Locked.", Color3.fromRGB(220, 100, 100))
            submit.Active = false
            submit.AutoButtonColor = false
            input.Active = false
        else
            setStatus("Invalid key. Attempts: " .. attempts .. "/" .. maxAttempts, Color3.fromRGB(220, 100, 100))
        end
    end

    submit.MouseButton1Click:Connect(function()
        local key = input.Text or ""
        if key == "" then
            setStatus("Enter a key first.", Color3.fromRGB(220, 100, 100))
            return
        end
        setStatus("Checking...", Color3.fromRGB(200, 200, 200))
        if validateKey(key) then
            onSuccess()
        else
            onFail()
        end
    end)

    input.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            submit:CaptureFocus()
            submit:MouseButton1Click()
        end
    end)

    return screen
end

-- ===== ЗАПУСК =====
createLoginGui()

-- ===== ГОРЯЧАЯ КЛАВИША K ДЛЯ ПОВТОРНОГО ОТКРЫТИЯ ОКНА =====
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.K then
        if not keyValid and not playerGui:FindFirstChild(LOGIN_GUI_NAME) then
            createLoginGui()
        end
    end
end)

-- ===== ОЧИСТКА ПРИ ВЫХОДЕ =====
player:BindToClose(function()
    local old = playerGui:FindFirstChild(LOGIN_GUI_NAME)
    if old then pcall(function() old:Destroy() end) end
end)
