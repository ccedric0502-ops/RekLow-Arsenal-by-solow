-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")

-- --- CONFIGURATION VARIABLES ---
local Settings = {
    -- Main
    Aimbot = true,
    SilentAim = false,
    MagicBullet = false, -- Wallbang
    Smoothness = 5,
    AimPart = "Head",
    TeamCheck = true,
    FOV = 150,
    -- Visual
    ESPBox = false,
    NameESP = false,
    -- Player
    Fly = false,
    FlySpeed = 50,
    -- Colors (RGB 0-255)
    ColorR = 255,
    ColorG = 100,
    ColorB = 0
}

-- --- UI SETUP ---
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "OwlHub_V4_Fly"
if gethui then ScreenGui.Parent = gethui() else ScreenGui.Parent = CoreGui end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 450, 0, 400)
MainFrame.Position = UDim2.new(0.5, -225, 0.5, -200)
MainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

-- Titre
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Title.Text = " RekLow Arsenal By Solow V.1.0"
Title.TextColor3 = Color3.fromRGB(255, 100, 0)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 20
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainFrame

-- Container Onglets
local TabContainer = Instance.new("Frame")
TabContainer.Position = UDim2.new(0, 0, 0, 40)
TabContainer.Size = UDim2.new(0, 110, 1, -40)
TabContainer.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
TabContainer.BorderSizePixel = 0
TabContainer.Parent = MainFrame

local TabListLayout = Instance.new("UIListLayout")
TabListLayout.Parent = TabContainer
TabListLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- Container Pages
local PageContainer = Instance.new("Frame")
PageContainer.Position = UDim2.new(0, 120, 0, 50)
PageContainer.Size = UDim2.new(1, -130, 1, -60)
PageContainer.BackgroundTransparency = 1
PageContainer.Parent = MainFrame

-- Pages Frames
local MainPage = Instance.new("ScrollingFrame")
MainPage.Visible = true
local VisualPage = Instance.new("ScrollingFrame")
VisualPage.Visible = false
local PlayerPage = Instance.new("ScrollingFrame")
PlayerPage.Visible = false

for _, page in pairs({MainPage, VisualPage, PlayerPage}) do
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 2
    page.Parent = PageContainer
    local layout = Instance.new("UIListLayout")
    layout.Parent = page
    layout.Padding = UDim.new(0, 5)
end

-- --- HELPER FUNCTIONS ---
local function GetAccentColor()
    return Color3.fromRGB(Settings.ColorR, Settings.ColorG, Settings.ColorB)
end

local function CreateTab(name, pageToShow)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, 0, 0, 40)
    Button.BackgroundTransparency = 1
    Button.Text = name
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.Font = Enum.Font.GothamSemibold
    Button.TextSize = 16
    Button.Parent = TabContainer
    
    local Line = Instance.new("Frame")
    Line.Size = UDim2.new(0, 4, 1, 0)
    Line.BackgroundColor3 = GetAccentColor()
    Line.Visible = false
    Line.Parent = Button

    Button.MouseButton1Click:Connect(function()
        for _, child in pairs(TabContainer:GetChildren()) do
            if child:IsA("TextButton") then
                child.TextColor3 = Color3.fromRGB(255, 255, 255)
                if child:FindFirstChild("Frame") then child.Frame.Visible = false end
            end
        end
        Button.TextColor3 = GetAccentColor()
        Line.Visible = true
        Line.BackgroundColor3 = GetAccentColor()
        MainPage.Visible = false
        VisualPage.Visible = false
        PlayerPage.Visible = false
        pageToShow.Visible = true
    end)
    if name == "Main" then Button.TextColor3 = GetAccentColor() Line.Visible = true end
end

local function CreateToggle(text, key, parent)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 30)
    Frame.BackgroundTransparency = 1
    Frame.Parent = parent
    
    local Label = Instance.new("TextLabel")
    Label.Text = text
    Label.Size = UDim2.new(0.7, 0, 1, 0)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextSize = 14
    Label.Parent = Frame
    
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(0, 20, 0, 20)
    Button.Position = UDim2.new(1, -30, 0, 5)
    Button.BackgroundColor3 = Settings[key] and GetAccentColor() or Color3.fromRGB(25, 25, 25)
    Button.BorderSizePixel = 0
    Button.Text = ""
    Button.Parent = Frame
    
    Button.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]
        Button.BackgroundColor3 = Settings[key] and GetAccentColor() or Color3.fromRGB(25, 25, 25)
    end)
end

local function CreateSlider(text, key, parent, maxVal)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 0, 50)
    Frame.BackgroundTransparency = 1
    Frame.Parent = parent
    
    local Label = Instance.new("TextLabel")
    Label.Text = text .. ": " .. Settings[key]
    Label.Size = UDim2.new(1, 0, 0, 20)
    Label.Position = UDim2.new(0, 10, 0, 0)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextSize = 14
    Label.Parent = Frame
    
    local SlideBg = Instance.new("TextButton")
    SlideBg.Size = UDim2.new(1, -20, 0, 6)
    SlideBg.Position = UDim2.new(0, 10, 0, 30)
    SlideBg.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    SlideBg.Text = ""
    SlideBg.AutoButtonColor = false
    SlideBg.Parent = Frame
    
    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new(Settings[key]/maxVal, 0, 1, 0)
    Fill.BackgroundColor3 = GetAccentColor()
    Fill.BorderSizePixel = 0
    Fill.Parent = SlideBg
    
    local dragging = false
    SlideBg.MouseButton1Down:Connect(function() dragging = true end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
    
    RunService.RenderStepped:Connect(function()
        if dragging then
            local mouseX = UserInputService:GetMouseLocation().X
            local relX = mouseX - SlideBg.AbsolutePosition.X
            local p = math.clamp(relX / SlideBg.AbsoluteSize.X, 0, 1)
            Settings[key] = math.floor(p * maxVal)
            Fill.Size = UDim2.new(p, 0, 1, 0)
            Fill.BackgroundColor3 = GetAccentColor()
            Label.Text = text .. ": " .. Settings[key]
            Title.TextColor3 = GetAccentColor()
        end
    end)
end

-- --- CREATION MENU ---
CreateTab("Main", MainPage)
CreateTab("Visual", VisualPage)
CreateTab("Player", PlayerPage)

-- Main
CreateToggle("Aimbot Enabled", "Aimbot", MainPage)
CreateToggle("Silent Aim", "SilentAim", MainPage)
CreateToggle("Magic Bullet (Wallbang)", "MagicBullet", MainPage)
CreateToggle("Team Check", "TeamCheck", MainPage)
CreateSlider("Smoothness", "Smoothness", MainPage, 10)

-- Visual
CreateToggle("ESP Box", "ESPBox", VisualPage)
CreateToggle("Name ESP", "NameESP", VisualPage)
CreateSlider("Color Red", "ColorR", VisualPage, 255)
CreateSlider("Color Green", "ColorG", VisualPage, 255)
CreateSlider("Color Blue", "ColorB", VisualPage, 255)

-- Player
CreateToggle("Enable Fly", "Fly", PlayerPage)
CreateSlider("Fly Speed", "FlySpeed", PlayerPage, 200)

-- --- FLY LOGIC ---
local BodyGyro, BodyVelocity
RunService.RenderStepped:Connect(function()
    if Settings.Fly and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local HRP = LocalPlayer.Character.HumanoidRootPart
        
        if not BodyGyro then
            BodyGyro = Instance.new("BodyGyro", HRP)
            BodyGyro.P = 9e4
            BodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
            BodyGyro.cframe = HRP.CFrame
            
            BodyVelocity = Instance.new("BodyVelocity", HRP)
            BodyVelocity.velocity = Vector3.new(0, 0, 0)
            BodyVelocity.maxForce = Vector3.new(9e9, 9e9, 9e9)
        end
        
        BodyGyro.cframe = Camera.CFrame
        
        local speed = Settings.FlySpeed
        local vel = Vector3.new(0, 0, 0)
        
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then vel = vel + Camera.CFrame.LookVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then vel = vel - Camera.CFrame.LookVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then vel = vel - Camera.CFrame.RightVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then vel = vel + Camera.CFrame.RightVector * speed end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0, speed, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - Vector3.new(0, speed, 0) end
        
        BodyVelocity.velocity = vel
    else
        if BodyGyro then BodyGyro:Destroy() BodyGyro = nil end
        if BodyVelocity then BodyVelocity:Destroy() BodyVelocity = nil end
    end
end)

-- --- MAIN LOOP ---
RunService.RenderStepped:Connect(function()
    local CurrentColor = GetAccentColor()

    -- 1. AIMBOT & MAGIC BULLET
    if Settings.Aimbot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local Closest = nil
        local MinDist = Settings.FOV
        local Mouse = UserInputService:GetMouseLocation()
        
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
                if not Settings.TeamCheck or p.Team ~= LocalPlayer.Team then
                    local Part = p.Character:FindFirstChild(Settings.AimPart)
                    if Part then
                        local Pos, OnScreen = Camera:WorldToViewportPoint(Part.Position)
                        
                        -- Magic Bullet: On s'en fout si c'est "OnScreen" ou pas si c'est activé, mais pour l'aimbot classique on check
                        local visible = OnScreen
                        if Settings.MagicBullet then visible = true end -- Hack simple pour viser à travers murs
                        
                        if visible then
                            local Dist = (Vector2.new(Pos.X, Pos.Y) - Mouse).Magnitude
                            if Dist < MinDist then
                                MinDist = Dist
                                Closest = Part
                            end
                        end
                    end
                end
            end
        end
        
        if Closest then
            local TargetPos = Closest.Position
            
            -- MAGIC BULLET LOGIC (Silent Aim Force)
            if Settings.MagicBullet then
                -- On force la caméra ou le raycast du jeu à croire qu'on regarde le mec
                -- C'est une version basique, certains jeux patch ça
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, TargetPos)
            elseif Settings.SilentAim then
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, TargetPos)
            else
                local Cur = Camera.CFrame.LookVector
                local Tgt = (TargetPos - Camera.CFrame.Position).Unit
                local Alpha = Settings.Smoothness / 10
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + Cur:Lerp(Tgt, Alpha))
            end
        end
    end

    -- 2. VISUALS
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") and p.Character:FindFirstChild("HumanoidRootPart") then
            local Head = p.Character.Head
            local HRP = p.Character.HumanoidRootPart
            local Char = p.Character
            local Hum = Char:FindFirstChild("Humanoid")

            local shouldShow = Hum and Hum.Health > 0 and (not Settings.TeamCheck or p.Team ~= LocalPlayer.Team)

            if shouldShow then
                -- A) BOX ESP
                if Settings.ESPBox then
                    if not HRP:FindFirstChild("BoxESP") then
                        local box = Instance.new("BoxHandleAdornment")
                        box.Name = "BoxESP"
                        box.Adornee = HRP
                        box.Size = Char:GetExtentsSize()
                        box.AlwaysOnTop = true
                        box.Transparency = 0.6
                        box.ZIndex = 5
                        box.Parent = HRP
                    end
                    HRP.BoxESP.Color3 = CurrentColor
                    HRP.BoxESP.Size = Char:GetExtentsSize()
                else
                    if HRP:FindFirstChild("BoxESP") then HRP.BoxESP:Destroy() end
                end

                -- B) NAME ESP
                if Settings.NameESP then
                    if not Head:FindFirstChild("NameESP") then
                        local bg = Instance.new("BillboardGui")
                        bg.Name = "NameESP"
                        bg.Adornee = Head
                        bg.Size = UDim2.new(0, 200, 0, 50)
                        bg.StudsOffset = Vector3.new(0, 3, 0)
                        bg.AlwaysOnTop = true
                        
                        local nameLbl = Instance.new("TextLabel")
                        nameLbl.Name = "Label"
                        nameLbl.BackgroundTransparency = 1
                        nameLbl.Size = UDim2.new(1, 0, 1, 0)
                        nameLbl.Font = Enum.Font.GothamBold
                        nameLbl.TextSize = 14
                        nameLbl.TextStrokeTransparency = 0.5
                        nameLbl.TextColor3 = Color3.new(1, 1, 1)
                        nameLbl.Parent = bg
                        
                        bg.Parent = Head
                    end
                    
                    Head.NameESP.Label.Text = p.Name
                    Head.NameESP.Label.TextColor3 = CurrentColor
                else
                    if Head:FindFirstChild("NameESP") then Head.NameESP:Destroy() end
                end

            else
                -- Si le joueur est mort ou caché, on nettoie tout
                if HRP and HRP:FindFirstChild("BoxESP") then HRP.BoxESP:Destroy() end
                if Head and Head:FindFirstChild("NameESP") then Head.NameESP:Destroy() end
            end
        end
    end
end)

-- Toggle Menu Key (Right Shift)
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end
end)
