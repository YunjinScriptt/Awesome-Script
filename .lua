--// Services
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Remove old GUI if exists
if PlayerGui:FindFirstChild("DeltaWarningGUI") then
    PlayerGui:FindFirstChild("DeltaWarningGUI"):Destroy()
end
if PlayerGui:FindFirstChild("AwesomeScriptX") then
    PlayerGui:FindFirstChild("AwesomeScriptX"):Destroy()
end

-- === Function to run AwesomeScriptX GUI ===
local function runAwesomeScriptX()
    -- Kill old instance if re-executed
    if _G.DiamlaHub_Cleanup then
        _G.DiamlaHub_Cleanup()
    end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "AwesomeScriptX"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = PlayerGui

    -- Global control
    _G.DiamlaHub_Threads = {}
    _G.DiamlaHub_Active = true

    local function cleanupAll()
        _G.DiamlaHub_Active = false
        for _, thread in ipairs(_G.DiamlaHub_Threads) do
            if typeof(thread) == "RBXScriptConnection" then
                pcall(function() thread:Disconnect() end)
            elseif typeof(thread) == "Instance" and thread.Destroy then
                pcall(function() thread:Destroy() end)
            elseif typeof(thread) == "function" then
                pcall(function() thread() end)
            end
        end
        table.clear(_G.DiamlaHub_Threads)
        if screenGui and screenGui.Parent then
            screenGui:Destroy()
        end
    end
    _G.DiamlaHub_Cleanup = cleanupAll

    -- === Loading Screen ===
    local loadingFrame = Instance.new("Frame")
    loadingFrame.Size = UDim2.new(0, 300, 0, 150)
    loadingFrame.Position = UDim2.new(0.5, -150, 0.5, -75)
    loadingFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    loadingFrame.BorderSizePixel = 0
    loadingFrame.Parent = screenGui
    Instance.new("UICorner", loadingFrame).CornerRadius = UDim.new(0, 12)

    local loadingLabel = Instance.new("TextLabel", loadingFrame)
    loadingLabel.Size = UDim2.new(1, 0, 0.4, 0)
    loadingLabel.Position = UDim2.new(0, 0, 0, 10)
    loadingLabel.BackgroundTransparency = 1
    loadingLabel.Text = "Loading GrowAGarden"
    loadingLabel.Font = Enum.Font.GothamBold
    loadingLabel.TextSize = 22
    loadingLabel.TextColor3 = Color3.fromRGB(255, 255, 255)

    local loadingBarBg = Instance.new("Frame", loadingFrame)
    loadingBarBg.Size = UDim2.new(0.9, 0, 0, 20)
    loadingBarBg.Position = UDim2.new(0.05, 0, 0.7, 0)
    loadingBarBg.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    Instance.new("UICorner", loadingBarBg).CornerRadius = UDim.new(0, 10)

    local loadingBar = Instance.new("Frame", loadingBarBg)
    loadingBar.Size = UDim2.new(0, 0, 1, 0)
    loadingBar.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    loadingBar.BorderSizePixel = 0
    Instance.new("UICorner", loadingBar).CornerRadius = UDim.new(0, 10)

    local TweenService = game:GetService("TweenService")
    local tween = TweenService:Create(loadingBar, TweenInfo.new(10, Enum.EasingStyle.Linear), { Size = UDim2.new(1, 0, 1, 0) })
    tween:Play()

    -- After 10 seconds → show main UI
    task.delay(10, function()
        loadingFrame:Destroy()

        -- === Main Frame ===
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 300, 0, 270)
        frame.Position = UDim2.new(0.5, -150, 0.5, -135)
        frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        frame.Parent = screenGui
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 15)

        local stroke = Instance.new("UIStroke", frame)
        stroke.Thickness = 2
        stroke.Color = Color3.fromRGB(255, 255, 255)

        local title = Instance.new("TextLabel", frame)
        title.Size = UDim2.new(1, -40, 0, 40)
        title.Position = UDim2.new(0, 10, 0, 0)
        title.BackgroundTransparency = 1
        title.Text = "Awesomescript X"
        title.Font = Enum.Font.GothamBold
        title.TextSize = 24
        title.TextColor3 = Color3.fromRGB(255, 255, 255)
        title.TextXAlignment = Enum.TextXAlignment.Left

        -- Close Button
        local closeBtn = Instance.new("TextButton", frame)
        closeBtn.Size = UDim2.new(0, 30, 0, 30)
        closeBtn.Position = UDim2.new(1, -35, 0, 5)
        closeBtn.Text = "X"
        closeBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
        closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        closeBtn.Font = Enum.Font.GothamBold
        closeBtn.TextSize = 18
        Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

        closeBtn.MouseButton1Click:Connect(cleanupAll)

        -- Footer
        local footer = Instance.new("TextLabel", frame)
        footer.Size = UDim2.new(1, 0, 0, 25)
        footer.Position = UDim2.new(0, 0, 1, -25)
        footer.BackgroundTransparency = 1
        footer.Text = "Made by AwesomeScriptX"
        footer.Font = Enum.Font.Gotham
        footer.TextSize = 14
        footer.TextColor3 = Color3.fromRGB(255, 255, 255)

        -- Dragging
        local dragging, dragStart, startPos
        local userInput = game:GetService("UserInputService")

        frame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                dragStart = input.Position
                startPos = frame.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)

        userInput.InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                local delta = input.Position - dragStart
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)

        -- Function to create buttons
        local function createButton(text, yOffset, scriptCode)
            local btn = Instance.new("TextButton", frame)
            btn.Size = UDim2.new(0, 200, 0, 40)
            btn.Position = UDim2.new(0.5, -100, 0, yOffset)
            btn.Text = text
            btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.Font = Enum.Font.GothamBold
            btn.TextSize = 18
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)

            btn.MouseButton1Click:Connect(function()
                if not _G.DiamlaHub_Active then return end
                local success, result = pcall(function()
                    return loadstring(scriptCode)()
                end)
                if success and result then
                    if typeof(result) == "RBXScriptConnection" or typeof(result) == "Instance" or typeof(result) == "function" then
                        table.insert(_G.DiamlaHub_Threads, result)
                    end
                else
                    warn("Error loading script: " .. tostring(result))
                end
            end)
        end

        -- Buttons
        local buttonNames = {
            "Trade Scam",
            "Dupe Panel",
            "ESP EGG & RANDOMIZER",
            "THANHUB"
        }

        local scripts = {
            'loadstring(game:HttpGet("https://raw.githubusercontent.com/YunjinScriptt/FREEZE-TRADE/refs/heads/main/lua"))()',
            'loadstring(game:HttpGet("https://raw.githubusercontent.com/YunjinScriptt/Dupe-panel-script/refs/heads/main/lua"))()',
            'loadstring(game:HttpGet("https://raw.githubusercontent.com/YunjinScriptt/Egg-Esp/refs/heads/main/loader.lua"))()',
            'loadstring(game:HttpGet("https://raw.githubusercontent.com/thantzy/thanhub/refs/heads/main/thanv1"))()'
        }

        for i, code in ipairs(scripts) do
            createButton(buttonNames[i], 40 + (i - 1) * 45, code)
        end
    end)
end

-- === Warning GUI ===
local warningGui = Instance.new("ScreenGui")
warningGui.Name = "DeltaWarningGUI"
warningGui.ResetOnSpawn = false
warningGui.Parent = PlayerGui

local mainFrame = Instance.new("Frame", warningGui)
mainFrame.Size = UDim2.new(0, 400, 0, 220)
mainFrame.Position = UDim2.new(0.5, -200, 0.5, -110)
mainFrame.BackgroundColor3 = Color3.fromRGB(20,20,20)
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel", mainFrame)
title.Size = UDim2.new(1, -16, 0, 40)
title.Position = UDim2.new(0, 8, 0, 8)
title.BackgroundTransparency = 1
title.Text = "⚠ Turn off all on Delta settings ⚠"
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextColor3 = Color3.fromRGB(255, 85, 85)

local info = Instance.new("TextLabel", mainFrame)
info.Size = UDim2.new(1, -16, 0, 120)
info.Position = UDim2.new(0, 8, 0, 50)
info.BackgroundTransparency = 1
info.Text = "1. Disable Anti-AFK\n2. Disable Verify Teleport\n3. Disable Anti-Scam\n\n✅ After disabling, press OK to continue."
info.TextColor3 = Color3.fromRGB(220,220,220)
info.TextXAlignment = Enum.TextXAlignment.Left
info.TextYAlignment = Enum.TextYAlignment.Top
info.TextSize = 16
info.Font = Enum.Font.Gotham

local okBtn = Instance.new("TextButton", mainFrame)
okBtn.Size = UDim2.new(0, 160, 0, 40)
okBtn.Position = UDim2.new(0.5, -80, 1, -55)
okBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 85)
okBtn.Text = "Okay"
okBtn.TextColor3 = Color3.fromRGB(255,255,255)
okBtn.TextSize = 18
okBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", okBtn).CornerRadius = UDim.new(0, 10)

-- OK Button → Close warning → Run AwesomeScriptX
okBtn.MouseButton1Click:Connect(function()
    warningGui:Destroy()
    runAwesomeScriptX()
end)
