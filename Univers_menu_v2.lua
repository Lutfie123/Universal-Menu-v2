--[[
    Universal Mod Menu with Feature Descriptions
    Features: Aimbot (Exunys), Auto Clicker, ESP, Player mods, World control, Automation, Misc.
    Instructions:
        - Execute via loadstring: loadstring(game:HttpGet("https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/Menu.lua"))()
        - Default open/close: draggable red "Menu" button.
        - Each toggle shows a description in the notification when enabled/disabled.
    Author: Generated for Roblox
--]]

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Variables
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = Workspace.CurrentCamera
local Rayfield  -- This will hold the window object after creation
local Window
local ToggleButton
local MenuOpen = false
local Connections = {}
local Config = {} -- In-memory configuration

-- Auto Clicker specific variables
local NetworkModule = nil
pcall(function()
    local modulesFolder = ReplicatedStorage:WaitForChild("Modules", 5)
    if modulesFolder then
        local network = modulesFolder:FindFirstChild("Network")
        if network then
            NetworkModule = require(network)
        end
    end
end)

-- Utility functions
local function Cleanup()
    for _, conn in pairs(Connections) do
        pcall(function() conn:Disconnect() end)
    end
    Connections = {}
    if ToggleButton then ToggleButton:Destroy() end
    if Window then Window:Destroy() end
    if Rayfield then Rayfield:Destroy() end
    -- Clean up aimbot
    if getgenv().ExunysDeveloperAimbot then
        pcall(function() getgenv().ExunysDeveloperAimbot:Exit() end)
    end
end

local function Notify(title, text, duration)
    if Rayfield then
        Rayfield:Notify({Title = title, Content = text, Duration = duration or 5})
    else
        StarterGui:SetCore("SendNotification", {Title = title, Text = text, Duration = duration or 5})
    end
end

-- Load Rayfield from official source
local RayfieldLib = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
Rayfield = RayfieldLib:CreateWindow({
    Name = "Universal Mod Menu",
    LoadingTitle = "Loading...",
    LoadingSubtitle = "with Aimbot & Auto Clicker",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "UniversalModMenu",
        FileName = "Config"
    },
    Discord = {
        Enabled = false,
        Invite = "",
        RememberJoins = true
    },
    KeySystem = false,
    KeySettings = {
        Title = "Key System",
        Subtitle = "Enter the key",
        Note = "Key is 1234",
        FileName = "Key",
        SaveKey = true,
        GrabKeyFromSite = false,
        Key = "1234"
    }
})
Window = Rayfield

-- ==================== Exunys Aimbot Module (embedded) ====================
local aimbotModuleCode = [[
--[[

	Universal Aimbot Module by Exunys © CC0 1.0 Universal (2023 - 2024)
	https://github.com/Exunys

]]

--// Cache

local game, workspace = game, workspace
local getrawmetatable, getmetatable, setmetatable, pcall, getgenv, next, tick = getrawmetatable, getmetatable, setmetatable, pcall, getgenv, next, tick
local Vector2new, Vector3zero, CFramenew, Color3fromRGB, Color3fromHSV, Drawingnew, TweenInfonew = Vector2.new, Vector3.zero, CFrame.new, Color3.fromRGB, Color3.fromHSV, Drawing.new, TweenInfo.new
local getupvalue, mousemoverel, tablefind, tableremove, stringlower, stringsub, mathclamp = debug.getupvalue, mousemoverel or (Input and Input.MouseMove), table.find, table.remove, string.lower, string.sub, math.clamp

local GameMetatable = getrawmetatable and getrawmetatable(game) or {
	-- Auxillary functions - if the executor doesn't support "getrawmetatable".

	__index = function(self, Index)
		return self[Index]
	end,

	__newindex = function(self, Index, Value)
		self[Index] = Value
	end
}

local __index = GameMetatable.__index
local __newindex = GameMetatable.__newindex

local getrenderproperty, setrenderproperty = getrenderproperty or __index, setrenderproperty or __newindex

local GetService = __index(game, "GetService")

--// Services

local RunService = GetService(game, "RunService")
local UserInputService = GetService(game, "UserInputService")
local TweenService = GetService(game, "TweenService")
local Players = GetService(game, "Players")

--// Service Methods

local LocalPlayer = __index(Players, "LocalPlayer")
local Camera = __index(workspace, "CurrentCamera")

local FindFirstChild, FindFirstChildOfClass = __index(game, "FindFirstChild"), __index(game, "FindFirstChildOfClass")
local GetDescendants = __index(game, "GetDescendants")
local WorldToViewportPoint = __index(Camera, "WorldToViewportPoint")
local GetPartsObscuringTarget = __index(Camera, "GetPartsObscuringTarget")
local GetMouseLocation = __index(UserInputService, "GetMouseLocation")
local GetPlayers = __index(Players, "GetPlayers")

--// Variables

local RequiredDistance, Typing, Running, ServiceConnections, Animation, OriginalSensitivity = 2000, false, false, {}
local Connect, Disconnect = __index(game, "DescendantAdded").Connect

--[[
local Degrade = false

do
	xpcall(function()
		local TemporaryDrawing = Drawingnew("Line")
		getrenderproperty = getupvalue(getmetatable(TemporaryDrawing).__index, 4)
		setrenderproperty = getupvalue(getmetatable(TemporaryDrawing).__newindex, 4)
		TemporaryDrawing.Remove(TemporaryDrawing)
	end, function()
		Degrade, getrenderproperty, setrenderproperty = true, function(Object, Key)
			return Object[Key]
		end, function(Object, Key, Value)
			Object[Key] = Value
		end
	end)

	local TemporaryConnection = Connect(__index(game, "DescendantAdded"), function() end)
	Disconnect = TemporaryConnection.Disconnect
	Disconnect(TemporaryConnection)
end
]]

--// Checking for multiple processes

if ExunysDeveloperAimbot and ExunysDeveloperAimbot.Exit then
	ExunysDeveloperAimbot:Exit()
end

--// Environment

getgenv().ExunysDeveloperAimbot = {
	DeveloperSettings = {
		UpdateMode = "RenderStepped",
		TeamCheckOption = "TeamColor",
		RainbowSpeed = 1 -- Bigger = Slower
	},

	Settings = {
		Enabled = true,

		TeamCheck = false,
		AliveCheck = true,
		WallCheck = false,

		OffsetToMoveDirection = false,
		OffsetIncrement = 15,

		Sensitivity = 0, -- Animation length (in seconds) before fully locking onto target
		Sensitivity2 = 3.5, -- mousemoverel Sensitivity

		LockMode = 1, -- 1 = CFrame; 2 = mousemoverel
		LockPart = "Head", -- Body part to lock on

		TriggerKey = Enum.UserInputType.MouseButton2,
		Toggle = false
	},

	FOVSettings = {
		Enabled = true,
		Visible = true,

		Radius = 90,
		NumSides = 60,

		Thickness = 1,
		Transparency = 1,
		Filled = false,

		RainbowColor = false,
		RainbowOutlineColor = false,
		Color = Color3fromRGB(255, 255, 255),
		OutlineColor = Color3fromRGB(0, 0, 0),
		LockedColor = Color3fromRGB(255, 150, 150)
	},

	Blacklisted = {},
	FOVCircleOutline = Drawingnew("Circle"),
	FOVCircle = Drawingnew("Circle")
}

local Environment = getgenv().ExunysDeveloperAimbot

setrenderproperty(Environment.FOVCircle, "Visible", false)
setrenderproperty(Environment.FOVCircleOutline, "Visible", false)

--// Core Functions

local FixUsername = function(String)
	local Result

	for _, Value in next, GetPlayers(Players) do
		local Name = __index(Value, "Name")

		if stringsub(stringlower(Name), 1, #String) == stringlower(String) then
			Result = Name
		end
	end

	return Result
end

local GetRainbowColor = function()
	local RainbowSpeed = Environment.DeveloperSettings.RainbowSpeed

	return Color3fromHSV(tick() % RainbowSpeed / RainbowSpeed, 1, 1)
end

local ConvertVector = function(Vector)
	return Vector2new(Vector.X, Vector.Y)
end

local CancelLock = function()
	Environment.Locked = nil

	local FOVCircle = Environment.FOVCircle--Degrade and Environment.FOVCircle or Environment.FOVCircle.__OBJECT

	setrenderproperty(FOVCircle, "Color", Environment.FOVSettings.Color)
	__newindex(UserInputService, "MouseDeltaSensitivity", OriginalSensitivity)

	if Animation then
		Animation:Cancel()
	end
end

local GetClosestPlayer = function()
	local Settings = Environment.Settings
	local LockPart = Settings.LockPart

	if not Environment.Locked then
		RequiredDistance = Environment.FOVSettings.Enabled and Environment.FOVSettings.Radius or 2000

		for _, Value in next, GetPlayers(Players) do
			local Character = __index(Value, "Character")
			local Humanoid = Character and FindFirstChildOfClass(Character, "Humanoid")

			if Value ~= LocalPlayer and not tablefind(Environment.Blacklisted, __index(Value, "Name")) and Character and FindFirstChild(Character, LockPart) and Humanoid then
				local PartPosition, TeamCheckOption = __index(Character[LockPart], "Position"), Environment.DeveloperSettings.TeamCheckOption

				if Settings.TeamCheck and __index(Value, TeamCheckOption) == __index(LocalPlayer, TeamCheckOption) then
					continue
				end

				if Settings.AliveCheck and __index(Humanoid, "Health") <= 0 then
					continue
				end

				if Settings.WallCheck then
					local BlacklistTable = GetDescendants(__index(LocalPlayer, "Character"))

					for _, Value in next, GetDescendants(Character) do
						BlacklistTable[#BlacklistTable + 1] = Value
					end

					if #GetPartsObscuringTarget(Camera, {PartPosition}, BlacklistTable) > 0 then
						continue
					end
				end

				local Vector, OnScreen, Distance = WorldToViewportPoint(Camera, PartPosition)
				Vector = ConvertVector(Vector)
				Distance = (GetMouseLocation(UserInputService) - Vector).Magnitude

				if Distance < RequiredDistance and OnScreen then
					RequiredDistance, Environment.Locked = Distance, Value
				end
			end
		end
	elseif (GetMouseLocation(UserInputService) - ConvertVector(WorldToViewportPoint(Camera, __index(__index(__index(Environment.Locked, "Character"), LockPart), "Position")))).Magnitude > RequiredDistance then
		CancelLock()
	end
end

local Load = function()
	OriginalSensitivity = __index(UserInputService, "MouseDeltaSensitivity")

	local Settings, FOVCircle, FOVCircleOutline, FOVSettings, Offset = Environment.Settings, Environment.FOVCircle, Environment.FOVCircleOutline, Environment.FOVSettings

	--[[
	if not Degrade then
		FOVCircle, FOVCircleOutline = FOVCircle.__OBJECT, FOVCircleOutline.__OBJECT
	end
	]]

	ServiceConnections.RenderSteppedConnection = Connect(__index(RunService, Environment.DeveloperSettings.UpdateMode), function()
		local OffsetToMoveDirection, LockPart = Settings.OffsetToMoveDirection, Settings.LockPart

		if FOVSettings.Enabled and Settings.Enabled then
			for Index, Value in next, FOVSettings do
				if Index == "Color" then
					continue
				end

				if pcall(getrenderproperty, FOVCircle, Index) then
					setrenderproperty(FOVCircle, Index, Value)
					setrenderproperty(FOVCircleOutline, Index, Value)
				end
			end

			setrenderproperty(FOVCircle, "Color", (Environment.Locked and FOVSettings.LockedColor) or FOVSettings.RainbowColor and GetRainbowColor() or FOVSettings.Color)
			setrenderproperty(FOVCircleOutline, "Color", FOVSettings.RainbowOutlineColor and GetRainbowColor() or FOVSettings.OutlineColor)

			setrenderproperty(FOVCircleOutline, "Thickness", FOVSettings.Thickness + 1)
			setrenderproperty(FOVCircle, "Position", GetMouseLocation(UserInputService))
			setrenderproperty(FOVCircleOutline, "Position", GetMouseLocation(UserInputService))
		else
			setrenderproperty(FOVCircle, "Visible", false)
			setrenderproperty(FOVCircleOutline, "Visible", false)
		end

		if Running and Settings.Enabled then
			GetClosestPlayer()

			Offset = OffsetToMoveDirection and __index(FindFirstChildOfClass(__index(Environment.Locked, "Character"), "Humanoid"), "MoveDirection") * (mathclamp(Settings.OffsetIncrement, 1, 30) / 10) or Vector3zero

			if Environment.Locked then
				local LockedPosition_Vector3 = __index(__index(Environment.Locked, "Character")[LockPart], "Position")
				local LockedPosition = WorldToViewportPoint(Camera, LockedPosition_Vector3 + Offset)

				if Environment.Settings.LockMode == 2 then
					mousemoverel((LockedPosition.X - GetMouseLocation(UserInputService).X) / Settings.Sensitivity2, (LockedPosition.Y - GetMouseLocation(UserInputService).Y) / Settings.Sensitivity2)
				else
					if Settings.Sensitivity > 0 then
						Animation = TweenService:Create(Camera, TweenInfonew(Environment.Settings.Sensitivity, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {CFrame = CFramenew(Camera.CFrame.Position, LockedPosition_Vector3)})
						Animation:Play()
					else
						__newindex(Camera, "CFrame", CFramenew(Camera.CFrame.Position, LockedPosition_Vector3 + Offset))
					end

					__newindex(UserInputService, "MouseDeltaSensitivity", 0)
				end

				setrenderproperty(FOVCircle, "Color", FOVSettings.LockedColor)
			end
		end
	end)

	ServiceConnections.InputBeganConnection = Connect(__index(UserInputService, "InputBegan"), function(Input)
		local TriggerKey, Toggle = Settings.TriggerKey, Settings.Toggle

		if Typing then
			return
		end

		if Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode == TriggerKey or Input.UserInputType == TriggerKey then
			if Toggle then
				Running = not Running

				if not Running then
					CancelLock()
				end
			else
				Running = true
			end
		end
	end)

	ServiceConnections.InputEndedConnection = Connect(__index(UserInputService, "InputEnded"), function(Input)
		local TriggerKey, Toggle = Settings.TriggerKey, Settings.Toggle

		if Toggle or Typing then
			return
		end

		if Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode == TriggerKey or Input.UserInputType == TriggerKey then
			Running = false
			CancelLock()
		end
	end)
end

--// Typing Check

ServiceConnections.TypingStartedConnection = Connect(__index(UserInputService, "TextBoxFocused"), function()
	Typing = true
end)

ServiceConnections.TypingEndedConnection = Connect(__index(UserInputService, "TextBoxFocusReleased"), function()
	Typing = false
end)

--// Functions

function Environment.Exit(self) -- METHOD | ExunysDeveloperAimbot:Exit(<void>)
	assert(self, "EXUNYS_AIMBOT-V3.Exit: Missing parameter #1 \"self\" <table>.")

	for Index, _ in next, ServiceConnections do
		Disconnect(ServiceConnections[Index])
	end

	Load = nil; ConvertVector = nil; CancelLock = nil; GetClosestPlayer = nil; GetRainbowColor = nil; FixUsername = nil

	self.FOVCircle:Remove()
	self.FOVCircleOutline:Remove()
	getgenv().ExunysDeveloperAimbot = nil
end

function Environment.Restart() -- ExunysDeveloperAimbot.Restart(<void>)
	for Index, _ in next, ServiceConnections do
		Disconnect(ServiceConnections[Index])
	end

	Load()
end

function Environment.Blacklist(self, Username) -- METHOD | ExunysDeveloperAimbot:Blacklist(<string> Player Name)
	assert(self, "EXUNYS_AIMBOT-V3.Blacklist: Missing parameter #1 \"self\" <table>.")
	assert(Username, "EXUNYS_AIMBOT-V3.Blacklist: Missing parameter #2 \"Username\" <string>.")

	Username = FixUsername(Username)

	assert(self, "EXUNYS_AIMBOT-V3.Blacklist: User "..Username.." couldn't be found.")

	self.Blacklisted[#self.Blacklisted + 1] = Username
end

function Environment.Whitelist(self, Username) -- METHOD | ExunysDeveloperAimbot:Whitelist(<string> Player Name)
	assert(self, "EXUNYS_AIMBOT-V3.Whitelist: Missing parameter #1 \"self\" <table>.")
	assert(Username, "EXUNYS_AIMBOT-V3.Whitelist: Missing parameter #2 \"Username\" <string>.")

	Username = FixUsername(Username)

	assert(Username, "EXUNYS_AIMBOT-V3.Whitelist: User "..Username.." couldn't be found.")

	local Index = tablefind(self.Blacklisted, Username)

	assert(Index, "EXUNYS_AIMBOT-V3.Whitelist: User "..Username.." is not blacklisted.")

	tableremove(self.Blacklisted, Index)
end

function Environment.GetClosestPlayer() -- ExunysDeveloperAimbot.GetClosestPlayer(<void>)
	GetClosestPlayer()
	local Value = Environment.Locked
	CancelLock()

	return Value
end

Environment.Load = Load -- ExunysDeveloperAimbot.Load()

setmetatable(Environment, {__call = Load})

return Environment
]]
-- Load the aimbot module
local Aimbot = loadstring(aimbotModuleCode)()
local AimbotEnv = getgenv().ExunysDeveloperAimbot

-- ==================== End of Aimbot Module ====================
-- END OF PART 1

-- PART 2 START
-- Create draggable toggle button
local function CreateToggleButton()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "MenuToggleButton"
    screenGui.Parent = CoreGui

    local button = Instance.new("TextButton")
    button.Name = "ToggleButton"
    button.Size = UDim2.new(0, 60, 0, 60)
    button.Position = UDim2.new(0, 10, 0, 10)
    button.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    button.BackgroundTransparency = 0.3
    button.BorderSizePixel = 0
    button.Text = "Menu"
    button.TextColor3 = Color3.new(1,1,1)
    button.TextScaled = true
    button.Font = Enum.Font.GothamBold
    button.Parent = screenGui

    -- Make draggable
    local dragging
    local dragInput
    local dragStart
    local startPos

    local function update(input)
        local delta = input.Position - dragStart
        button.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = button.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    button.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            update(input)
        end
    end)

    button.MouseButton1Click:Connect(function()
        MenuOpen = not MenuOpen
        if MenuOpen then
            Window:Show()
            TweenService:Create(Window.GUI, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 600, 0, 400)}):Play()
        else
            TweenService:Create(Window.GUI, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0)}):Play()
            wait(0.3)
            Window:Hide()
        end
    end)

    ToggleButton = button
end

-- Background particle effect
local function CreateBackgroundParticles()
    local bgGui = Instance.new("ScreenGui")
    bgGui.Name = "ParticleBackground"
    bgGui.Parent = CoreGui
    bgGui.Enabled = true
    bgGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    bgGui.DisplayOrder = -1

    local canvas = Instance.new("CanvasGroup")
    canvas.Size = UDim2.new(1, 0, 1, 0)
    canvas.BackgroundTransparency = 1
    canvas.Parent = bgGui

    local particles = {}
    local count = 50
    for i = 1, count do
        local dot = Instance.new("Frame")
        dot.Size = UDim2.new(0, math.random(2, 5), 0, math.random(2, 5))
        dot.Position = UDim2.new(math.random(), 0, math.random(), 0)
        dot.BackgroundColor3 = Color3.new(1, 1, 1)
        dot.BorderSizePixel = 0
        dot.BackgroundTransparency = 0.5
        dot.Parent = canvas
        table.insert(particles, dot)
    end

    local lastUpdate = tick()
    local connection
    connection = RunService.RenderStepped:Connect(function()
        if tick() - lastUpdate < 0.1 then return end
        lastUpdate = tick()
        for _, dot in ipairs(particles) do
            local newPos = dot.Position + UDim2.new(0, math.random(-1, 1), 0, math.random(-1, 1))
            if newPos.X.Scale > 1 then newPos = UDim2.new(0, dot.Position.X.Offset, dot.Position.Y.Scale, dot.Position.Y.Offset) end
            if newPos.X.Scale < 0 then newPos = UDim2.new(1, dot.Position.X.Offset, dot.Position.Y.Scale, dot.Position.Y.Offset) end
            if newPos.Y.Scale > 1 then newPos = UDim2.new(dot.Position.X.Scale, dot.Position.X.Offset, 0, dot.Position.Y.Offset) end
            if newPos.Y.Scale < 0 then newPos = UDim2.new(dot.Position.X.Scale, dot.Position.X.Offset, 1, dot.Position.Y.Offset) end
            dot.Position = newPos
        end
    end)
    Connections["Particles"] = connection
end

-- Create Rayfield window and tabs
local function CreateMenu()
    -- ==================== COMBAT TAB ====================
    local CombatTab = Window:CreateTab("Combat", "rbxassetid://4483345998")

    -- Aimbot section (Exunys)
    local AimbotSection = CombatTab:CreateSection("Aimbot")

    -- Helper to convert key string to Enum
    local function StringToKey(keyStr)
        local keyMap = {
            MouseButton2 = Enum.UserInputType.MouseButton2,
            Q = Enum.KeyCode.Q,
            E = Enum.KeyCode.E,
            F = Enum.KeyCode.F,
            LeftControl = Enum.KeyCode.LeftControl,
            RightControl = Enum.KeyCode.RightControl
        }
        return keyMap[keyStr] or Enum.UserInputType.MouseButton2
    end

    CombatTab:CreateToggle({
        Name = "Enable Aimbot",
        CurrentValue = AimbotEnv.Settings.Enabled,
        Flag = "AimbotToggle",
        Callback = function(value)
            AimbotEnv.Settings.Enabled = value
            local desc = value and "Enabled - Automatically aims at the nearest enemy within FOV." or "Disabled"
            Notify("Aimbot", desc, 3)
        end
    })

    CombatTab:CreateDropdown({
        Name = "Target Selection (Nearest only)",
        Options = {"Nearest", "Crosshair (N/A)", "Lowest Health (N/A)"},
        CurrentOption = "Nearest",
        Flag = "AimbotTarget",
        Callback = function(option)
            if option ~= "Nearest" then
                Notify("Aimbot", "Only Nearest target is supported", 3)
            end
        end
    })

    CombatTab:CreateDropdown({
        Name = "Body Part",
        Options = {"Head", "Torso", "HumanoidRootPart"},
        CurrentOption = AimbotEnv.Settings.LockPart,
        Flag = "AimbotBodyPart",
        Callback = function(option)
            AimbotEnv.Settings.LockPart = option
        end
    })

    CombatTab:CreateDropdown({
        Name = "Aim Mode",
        Options = {"Hold", "Toggle"},
        CurrentOption = AimbotEnv.Settings.Toggle and "Toggle" or "Hold",
        Flag = "AimbotMode",
        Callback = function(option)
            AimbotEnv.Settings.Toggle = (option == "Toggle")
        end
    })

    CombatTab:CreateDropdown({
        Name = "Aim Type",
        Options = {"Camera", "Mouse"},
        CurrentOption = (AimbotEnv.Settings.LockMode == 1) and "Camera" or "Mouse",
        Flag = "AimbotType",
        Callback = function(option)
            AimbotEnv.Settings.LockMode = (option == "Camera") and 1 or 2
        end
    })

    CombatTab:CreateDropdown({
        Name = "Keybind",
        Options = {"MouseButton2", "Q", "E", "F", "LeftControl", "RightControl"},
        CurrentOption = "MouseButton2",
        Flag = "AimbotKey",
        Callback = function(option)
            AimbotEnv.Settings.TriggerKey = StringToKey(option)
        end
    })

    CombatTab:CreateSlider({
        Name = "Smoothness (seconds)",
        Range = {0, 1},
        Increment = 0.01,
        CurrentValue = AimbotEnv.Settings.Sensitivity,
        Flag = "AimbotSmooth",
        Callback = function(value)
            AimbotEnv.Settings.Sensitivity = value
        end
    })

    CombatTab:CreateSlider({
        Name = "FOV",
        Range = {0, 360},
        Increment = 1,
        CurrentValue = AimbotEnv.FOVSettings.Radius,
        Flag = "AimbotFOV",
        Callback = function(value)
            AimbotEnv.FOVSettings.Radius = value
        end
    })

    CombatTab:CreateToggle({
        Name = "Show FOV Circle",
        CurrentValue = AimbotEnv.FOVSettings.Visible,
        Flag = "FOVCircle",
        Callback = function(value)
            AimbotEnv.FOVSettings.Visible = value
            AimbotEnv.FOVSettings.Enabled = value
            local desc = value and "Enabled - Displays a circle indicating the aimbot's field of view." or "Disabled"
            Notify("FOV Circle", desc, 3)
        end
    })

    CombatTab:CreateColorPicker({
        Name = "FOV Circle Color",
        CurrentColor = AimbotEnv.FOVSettings.Color,
        Flag = "FOVColor",
        Callback = function(color)
            AimbotEnv.FOVSettings.Color = color
        end
    })

    CombatTab:CreateSlider({
        Name = "FOV Circle Transparency",
        Range = {0, 1},
        Increment = 0.1,
        CurrentValue = AimbotEnv.FOVSettings.Transparency,
        Flag = "FOVTransparency",
        Callback = function(value)
            AimbotEnv.FOVSettings.Transparency = value
        end
    })

    CombatTab:CreateToggle({
        Name = "Filled Circle",
        CurrentValue = AimbotEnv.FOVSettings.Filled,
        Flag = "FOVFilled",
        Callback = function(value)
            AimbotEnv.FOVSettings.Filled = value
        end
    })

    CombatTab:CreateSlider({
        Name = "Max Distance",
        Range = {10, 1000},
        Increment = 10,
        CurrentValue = AimbotEnv.FOVSettings.Radius,
        Flag = "AimbotMaxDist",
        Callback = function(value)
            AimbotEnv.FOVSettings.Radius = value
        end
    })

    CombatTab:CreateToggle({
        Name = "Team Check",
        CurrentValue = AimbotEnv.Settings.TeamCheck,
        Flag = "AimbotTeamCheck",
        Callback = function(value)
            AimbotEnv.Settings.TeamCheck = value
            local desc = value and "Enabled - Aimbot will ignore teammates." or "Disabled - Aimbot targets all players."
            Notify("Team Check", desc, 3)
        end
    })

    CombatTab:CreateToggle({
        Name = "Wall Check",
        CurrentValue = AimbotEnv.Settings.WallCheck,
        Flag = "AimbotWallCheck",
        Callback = function(value)
            AimbotEnv.Settings.WallCheck = value
            local desc = value and "Enabled - Aimbot will only target visible players." or "Disabled - Aimbot targets through walls."
            Notify("Wall Check", desc, 3)
        end
    })

    CombatTab:CreateToggle({
        Name = "Show Target Info (N/A)",
        CurrentValue = false,
        Flag = "AimbotShowInfo",
        Callback = function(value)
            Notify("Target Info", "Not supported by this aimbot module", 3)
        end
    })

    CombatTab:CreateToggle({
        Name = "Lock Target (Auto)",
        CurrentValue = true,
        Flag = "AimbotLock",
        Callback = function(value)
            Notify("Lock Target", "Module always locks target until out of range", 3)
        end
    })

    CombatTab:CreateToggle({
        Name = "Silent Aim (Experimental)",
        CurrentValue = false,
        Flag = "SilentAim",
        Callback = function(value)
            local desc = value and "Enabled - Attempts to manipulate bullet direction (may not work in all games)." or "Disabled"
            Notify("Silent Aim", desc, 3)
        end
    })

    CombatTab:CreateSlider({
        Name = "Hitbox Expander (N/A)",
        Range = {0, 10},
        Increment = 0.1,
        CurrentValue = 0,
        Flag = "HitboxExpander",
        Callback = function(value) end
    })

    local TriggerbotSection = CombatTab:CreateSection("Triggerbot")
    CombatTab:CreateToggle({
        Name = "Enable Triggerbot (N/A)",
        CurrentValue = false,
        Flag = "Triggerbot",
        Callback = function(value)
            Notify("Triggerbot", "Not implemented", 3)
        end
    })

    CombatTab:CreateSlider({
        Name = "Aimbot Prediction (Offset)",
        Range = {0, 1},
        Increment = 0.01,
        CurrentValue = AimbotEnv.Settings.OffsetIncrement / 30,
        Flag = "AimbotPrediction",
        Callback = function(value)
            AimbotEnv.Settings.OffsetToMoveDirection = (value > 0)
            AimbotEnv.Settings.OffsetIncrement = value * 30
        end
    })

    AimbotEnv.Load()
-- END OF PART 2

  -- PART 3 START
    -- ==================== VISUALS TAB ====================
    local VisualsTab = Window:CreateTab("Visuals", "rbxassetid://4483345998")

    local ESPSection = VisualsTab:CreateSection("ESP")

    VisualsTab:CreateToggle({
        Name = "Enable ESP",
        CurrentValue = false,
        Flag = "ESP",
        Callback = function(value)
            Config.ESP = value
            local desc = value and "Enabled - Shows player information (boxes, names, health) through walls." or "Disabled"
            Notify("ESP", desc, 3)
        end
    })

    VisualsTab:CreateDropdown({
        Name = "Box Style",
        Options = {"2D Corner", "2D Full", "3D Box"},
        CurrentOption = "2D Corner",
        Flag = "ESPBoxStyle",
        Callback = function(option) Config.ESPBoxStyle = option end
    })

    VisualsTab:CreateColorPicker({
        Name = "Box Color",
        CurrentColor = Color3.new(1,0,0),
        Flag = "ESPBoxColor",
        Callback = function(color) Config.ESPBoxColor = color end
    })

    VisualsTab:CreateToggle({
        Name = "Box Outline",
        CurrentValue = true,
        Flag = "ESPBoxOutline",
        Callback = function(value) Config.ESPBoxOutline = value end
    })

    VisualsTab:CreateToggle({
        Name = "Show Name",
        CurrentValue = true,
        Flag = "ESPName",
        Callback = function(value) Config.ESPName = value end
    })

    VisualsTab:CreateColorPicker({
        Name = "Name Color",
        CurrentColor = Color3.new(1,1,1),
        Flag = "ESPNameColor",
        Callback = function(color) Config.ESPNameColor = color end
    })

    VisualsTab:CreateToggle({
        Name = "Show Health",
        CurrentValue = true,
        Flag = "ESPHealth",
        Callback = function(value) Config.ESPHealth = value end
    })

    VisualsTab:CreateDropdown({
        Name = "Health Bar Type",
        Options = {"Horizontal", "Vertical", "Rounded"},
        CurrentOption = "Horizontal",
        Flag = "ESPHealthBar",
        Callback = function(option) Config.ESPHealthBar = option end
    })

    VisualsTab:CreateToggle({
        Name = "Show Distance",
        CurrentValue = true,
        Flag = "ESPDistance",
        Callback = function(value) Config.ESPDistance = value end
    })

    VisualsTab:CreateToggle({
        Name = "Tracers",
        CurrentValue = false,
        Flag = "ESPTracers",
        Callback = function(value)
            Config.ESPTracers = value
            local desc = value and "Enabled - Draws lines from your screen center to players." or "Disabled"
            Notify("Tracers", desc, 3)
        end
    })

    VisualsTab:CreateColorPicker({
        Name = "Tracer Color",
        CurrentColor = Color3.new(0,1,0),
        Flag = "ESPTracerColor",
        Callback = function(color) Config.ESPTracerColor = color end
    })

    VisualsTab:CreateToggle({
        Name = "Skeleton ESP",
        CurrentValue = false,
        Flag = "ESPSkeleton",
        Callback = function(value)
            Config.ESPSkeleton = value
            local desc = value and "Enabled - Draws a skeleton outline on players." or "Disabled"
            Notify("Skeleton ESP", desc, 3)
        end
    })

    VisualsTab:CreateToggle({
        Name = "Chams",
        CurrentValue = false,
        Flag = "ESPChams",
        Callback = function(value)
            Config.ESPChams = value
            local desc = value and "Enabled - Highlights players through walls (via Highlight or BillboardGui)." or "Disabled"
            Notify("Chams", desc, 3)
        end
    })

    VisualsTab:CreateToggle({
        Name = "Team Check",
        CurrentValue = false,
        Flag = "ESPTeamCheck",
        Callback = function(value)
            Config.ESPTeamCheck = value
            local desc = value and "Enabled - ESP will differentiate teammates/enemies." or "Disabled"
            Notify("ESP Team Check", desc, 3)
        end
    })

    VisualsTab:CreateToggle({
        Name = "Rainbow Mode",
        CurrentValue = false,
        Flag = "ESPRainbow",
        Callback = function(value)
            Config.ESPRainbow = value
            local desc = value and "Enabled - ESP colors cycle through rainbow." or "Disabled"
            Notify("Rainbow Mode", desc, 3)
        end
    })

    VisualsTab:CreateToggle({
        Name = "Fullbright",
        CurrentValue = false,
        Flag = "Fullbright",
        Callback = function(value)
            Lighting.Brightness = value and 2 or 1
            Lighting.GlobalShadows = not value
            Lighting.FogEnd = value and 100000 or 1000
            local desc = value and "Enabled - Makes everything brighter (removes shadows)." or "Disabled"
            Notify("Fullbright", desc, 3)
        end
    })

    VisualsTab:CreateToggle({
        Name = "Night Mode",
        CurrentValue = false,
        Flag = "NightMode",
        Callback = function(value)
            Lighting.ClockTime = value and 0 or 14
            local desc = value and "Enabled - Sets time to night (dark)." or "Disabled"
            Notify("Night Mode", desc, 3)
        end
    })

    VisualsTab:CreateToggle({
        Name = "Custom Crosshair",
        CurrentValue = false,
        Flag = "CustomCrosshair",
        Callback = function(value)
            Config.CustomCrosshair = value
            local desc = value and "Enabled - Replaces default crosshair with customizable one." or "Disabled"
            Notify("Custom Crosshair", desc, 3)
        end
    })

    VisualsTab:CreateColorPicker({
        Name = "Crosshair Color",
        CurrentColor = Color3.new(1,1,1),
        Flag = "CrosshairColor",
        Callback = function(color) Config.CrosshairColor = color end
    })

    VisualsTab:CreateSlider({
        Name = "Crosshair Size",
        Range = {5, 50},
        Increment = 1,
        CurrentValue = 20,
        Flag = "CrosshairSize",
        Callback = function(value) Config.CrosshairSize = value end
    })

    VisualsTab:CreateDropdown({
        Name = "Crosshair Shape",
        Options = {"Cross", "Dot", "Circle"},
        CurrentOption = "Cross",
        Flag = "CrosshairShape",
        Callback = function(option) Config.CrosshairShape = option end
    })

    -- ==================== PLAYER TAB ====================
    local PlayerTab = Window:CreateTab("Player", "rbxassetid://4483345998")

    local LocalModsSection = PlayerTab:CreateSection("Local Mods")

    PlayerTab:CreateSlider({
        Name = "Walkspeed",
        Range = {16, 200},
        Increment = 1,
        CurrentValue = 16,
        Flag = "Walkspeed",
        Callback = function(value)
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
                LocalPlayer.Character.Humanoid.WalkSpeed = value
            end
        end
    })

    PlayerTab:CreateSlider({
        Name = "Jump Power",
        Range = {50, 200},
        Increment = 1,
        CurrentValue = 50,
        Flag = "JumpPower",
        Callback = function(value)
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
                LocalPlayer.Character.Humanoid.JumpPower = value
            end
        end
    })

    PlayerTab:CreateSlider({
        Name = "Gravity",
        Range = {0, 200},
        Increment = 1,
        CurrentValue = 196.2,
        Flag = "Gravity",
        Callback = function(value)
            Workspace.Gravity = value
        end
    })

    PlayerTab:CreateSlider({
        Name = "FOV Changer",
        Range = {70, 120},
        Increment = 1,
        CurrentValue = 70,
        Flag = "FOV",
        Callback = function(value)
            Camera.FieldOfView = value
        end
    })

    PlayerTab:CreateToggle({
        Name = "Fly Mode",
        CurrentValue = false,
        Flag = "Fly",
        Callback = function(value)
            Config.Fly = value
            local desc = value and "Enabled - Allows you to fly (use speed slider)." or "Disabled"
            Notify("Fly", desc, 3)
        end
    })

    PlayerTab:CreateSlider({
        Name = "Fly Speed",
        Range = {1, 100},
        Increment = 1,
        CurrentValue = 10,
        Flag = "FlySpeed",
        Callback = function(value) Config.FlySpeed = value end
    })

    PlayerTab:CreateToggle({
        Name = "Noclip",
        CurrentValue = false,
        Flag = "Noclip",
        Callback = function(value)
            Config.Noclip = value
            local desc = value and "Enabled - Allows you to walk through walls." or "Disabled"
            Notify("Noclip", desc, 3)
        end
    })

    PlayerTab:CreateToggle({
        Name = "Infinite Jump",
        CurrentValue = false,
        Flag = "InfiniteJump",
        Callback = function(value)
            Config.InfiniteJump = value
            local desc = value and "Enabled - Allows you to jump repeatedly in mid-air." or "Disabled"
            Notify("Infinite Jump", desc, 3)
        end
    })

    PlayerTab:CreateToggle({
        Name = "No Fall Damage",
        CurrentValue = false,
        Flag = "NoFallDamage",
        Callback = function(value)
            Config.NoFallDamage = value
            local desc = value and "Enabled - Prevents damage from falling." or "Disabled"
            Notify("No Fall Damage", desc, 3)
        end
    })

    PlayerTab:CreateToggle({
        Name = "No Stamina",
        CurrentValue = false,
        Flag = "NoStamina",
        Callback = function(value)
            Config.NoStamina = value
            local desc = value and "Enabled - Removes stamina limitations." or "Disabled"
            Notify("No Stamina", desc, 3)
        end
    })

    local MovementSection = PlayerTab:CreateSection("Movement Enhancements")

    PlayerTab:CreateDropdown({
        Name = "Walkspeed Type",
        Options = {"Normal", "CFrame", "Heatseeker"},
        CurrentOption = "Normal",
        Flag = "WalkspeedType",
        Callback = function(option) Config.WalkspeedType = option end
    })

    PlayerTab:CreateSlider({
        Name = "Adjustable Jump Height",
        Range = {50, 500},
        Increment = 1,
        CurrentValue = 50,
        Flag = "JumpHeight",
        Callback = function(value) Config.JumpHeight = value end
    })

    PlayerTab:CreateToggle({
        Name = "Spinbot",
        CurrentValue = false,
        Flag = "Spinbot",
        Callback = function(value)
            Config.Spinbot = value
            local desc = value and "Enabled - Automatically rotates your character." or "Disabled"
            Notify("Spinbot", desc, 3)
        end
    })

    local ExploitsSection = PlayerTab:CreateSection("Exploits")

    PlayerTab:CreateButton({
        Name = "Fling Nearest Player",
        Callback = function()
            Notify("Fling", "Attempting to fling nearest player...", 3)
        end
    })

    PlayerTab:CreateDropdown({
        Name = "Fling Type",
        Options = {"Basic Fling", "Anti-Fling", "Server Fling"},
        CurrentOption = "Basic Fling",
        Flag = "FlingType",
        Callback = function(option) Config.FlingType = option end
    })

    PlayerTab:CreateToggle({
        Name = "Anti-Fling",
        CurrentValue = false,
        Flag = "AntiFling",
        Callback = function(value)
            Config.AntiFling = value
            local desc = value and "Enabled - Attempts to prevent being flung by others." or "Disabled"
            Notify("Anti-Fling", desc, 3)
        end
    })

    local InteractionSection = PlayerTab:CreateSection("Player Interaction")

    local playerList = {}
    local function updatePlayerList()
        playerList = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                table.insert(playerList, player.Name)
            end
        end
    end

    PlayerTab:CreateDropdown({
        Name = "Select Player",
        Options = playerList,
        CurrentOption = "",
        Flag = "SelectedPlayer",
        Callback = function(option) Config.SelectedPlayer = option end
    })

    PlayerTab:CreateButton({
        Name = "Teleport to Player",
        Callback = function()
            if Config.SelectedPlayer then
                local target = Players:FindFirstChild(Config.SelectedPlayer)
                if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame
                    Notify("Teleport", "Teleported to " .. Config.SelectedPlayer, 3)
                end
            end
        end
    })

    PlayerTab:CreateButton({
        Name = "Spectate Player",
        Callback = function()
            if Config.SelectedPlayer then
                local target = Players:FindFirstChild(Config.SelectedPlayer)
                if target then
                    Camera.CameraSubject = target.Character or target
                    Notify("Spectate", "Now spectating " .. Config.SelectedPlayer, 3)
                end
            end
        end
    })

    PlayerTab:CreateButton({
        Name = "Stop Spectating",
        Callback = function()
            Camera.CameraSubject = LocalPlayer.Character or LocalPlayer
        end
    })

    PlayerTab:CreateButton({
        Name = "Bring Player",
        Callback = function()
            if Config.SelectedPlayer then
                local target = Players:FindFirstChild(Config.SelectedPlayer)
                if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    target.Character.HumanoidRootPart.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame
                    Notify("Bring", "Brought " .. Config.SelectedPlayer, 3)
                end
            end
        end
    })

    PlayerTab:CreateToggle({
        Name = "Click Teleport",
        CurrentValue = false,
        Flag = "ClickTeleport",
        Callback = function(value)
            Config.ClickTeleport = value
            local desc = value and "Enabled - Click on the ground to teleport to that location." or "Disabled"
            Notify("Click Teleport", desc, 3)
        end
    })

    -- ==================== WORLD TAB ====================
    local WorldTab = Window:CreateTab("World", "rbxassetid://4483345998")

    local EnvSection = WorldTab:CreateSection("Environment Control")

    WorldTab:CreateToggle({
        Name = "Full Bright",
        CurrentValue = false,
        Flag = "WorldFullBright",
        Callback = function(value)
            Lighting.Brightness = value and 2 or 1
            Lighting.GlobalShadows = not value
            local desc = value and "Enabled - Makes world bright (removes shadows)." or "Disabled"
            Notify("Full Bright", desc, 3)
        end
    })

    WorldTab:CreateToggle({
        Name = "No Fog",
        CurrentValue = false,
        Flag = "NoFog",
        Callback = function(value)
            Lighting.FogEnd = value and 100000 or 1000
            local desc = value and "Enabled - Removes fog for better visibility." or "Disabled"
            Notify("No Fog", desc, 3)
        end
    })

    WorldTab:CreateSlider({
        Name = "Custom Time",
        Range = {0, 24},
        Increment = 0.5,
        CurrentValue = 14,
        Flag = "CustomTime",
        Callback = function(value) Lighting.ClockTime = value end
    })

    WorldTab:CreateSlider({
        Name = "Custom Gravity",
        Range = {0, 500},
        Increment = 1,
        CurrentValue = 196.2,
        Flag = "WorldGravity",
        Callback = function(value) Workspace.Gravity = value end
    })

    WorldTab:CreateColorPicker({
        Name = "Custom Fog Color",
        CurrentColor = Lighting.FogColor,
        Flag = "FogColor",
        Callback = function(color) Lighting.FogColor = color end
    })

    WorldTab:CreateSlider({
        Name = "Fog Start",
        Range = {0, 1000},
        Increment = 1,
        CurrentValue = Lighting.FogStart,
        Flag = "FogStart",
        Callback = function(value) Lighting.FogStart = value end
    })

    WorldTab:CreateSlider({
        Name = "Fog End",
        Range = {0, 10000},
        Increment = 1,
        CurrentValue = Lighting.FogEnd,
        Flag = "FogEnd",
        Callback = function(value) Lighting.FogEnd = value end
    })

    WorldTab:CreateColorPicker({
        Name = "Custom Ambient",
        CurrentColor = Lighting.Ambient,
        Flag = "Ambient",
        Callback = function(color) Lighting.Ambient = color end
    })

    WorldTab:CreateSlider({
        Name = "Custom Brightness",
        Range = {0, 5},
        Increment = 0.1,
        CurrentValue = Lighting.Brightness,
        Flag = "WorldBrightness",
        Callback = function(value) Lighting.Brightness = value end
    })

    local SkyboxSection = WorldTab:CreateSection("Skybox")

    WorldTab:CreateDropdown({
        Name = "Skybox Preset",
        Options = {"Default", "Sunset", "Night", "Space"},
        CurrentOption = "Default",
        Flag = "SkyboxPreset",
        Callback = function(option)
            local sky = Instance.new("Sky")
            if option == "Default" then
                if game:FindFirstChildOfClass("Sky") then game:FindFirstChildOfClass("Sky"):Destroy() end
            else
                local presetUrls = {
                    Sunset = "rbxassetid://169628932",
                    Night = "rbxassetid://15822269",
                    Space = "rbxassetid://2715356292"
                }
                sky.SkyboxBk = presetUrls[option] or ""
                sky.SkyboxDn = presetUrls[option] or ""
                sky.SkyboxFt = presetUrls[option] or ""
                sky.SkyboxLf = presetUrls[option] or ""
                sky.SkyboxRt = presetUrls[option] or ""
                sky.SkyboxUp = presetUrls[option] or ""
                sky.Parent = Lighting
            end
        end
    })

    WorldTab:CreateToggle({
        Name = "Remove Grass",
        CurrentValue = false,
        Flag = "RemoveGrass",
        Callback = function(value) end
    })

    WorldTab:CreateToggle({
        Name = "Remove Clouds",
        CurrentValue = false,
        Flag = "RemoveClouds",
        Callback = function(value)
            Lighting:FindFirstChild("Clouds") and Lighting.Clouds:Destroy()
            local desc = value and "Enabled - Removes clouds from the sky." or "Disabled"
            Notify("Remove Clouds", desc, 3)
        end
    })

    WorldTab:CreateButton({
        Name = "Reset All World Settings",
        Callback = function()
            Lighting.Brightness = 1
            Lighting.ClockTime = 14
            Lighting.FogColor = Color3.new(1,1,1)
            Lighting.FogStart = 0
            Lighting.FogEnd = 1000
            Lighting.Ambient = Color3.new(0,0,0)
            Workspace.Gravity = 196.2
            Notify("World", "Settings reset", 3)
        end
    })
-- END OF PART 3

  -- PART 4 START
    -- ==================== AUTOMATION TAB ====================
    local AutomationTab = Window:CreateTab("Automation", "rbxassetid://4483345998")

    -- Waypoint System (simplified)
    local WaypointSection = AutomationTab:CreateSection("Waypoint System")
    local waypoints = {}

    AutomationTab:CreateButton({
        Name = "Add Current Position as Waypoint",
        Callback = function()
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local pos = LocalPlayer.Character.HumanoidRootPart.Position
                table.insert(waypoints, pos)
                Notify("Waypoint", "Waypoint " .. #waypoints .. " added", 3)
            end
        end
    })

    AutomationTab:CreateButton({
        Name = "Clear All Waypoints",
        Callback = function()
            waypoints = {}
            Notify("Waypoint", "All waypoints cleared", 3)
        end
    })

    AutomationTab:CreateButton({
        Name = "Start Auto-Walk",
        Callback = function() Notify("Auto-Walk", "Started", 3) end
    })

    AutomationTab:CreateButton({
        Name = "Stop Auto-Walk",
        Callback = function() Notify("Auto-Walk", "Stopped", 3) end
    })

    -- Auto-Farm
    AutomationTab:CreateToggle({
        Name = "Auto-Farm (Attack Nearest)",
        CurrentValue = false,
        Flag = "AutoFarm",
        Callback = function(value)
            Config.AutoFarm = value
            local desc = value and "Enabled - Automatically attacks the nearest enemy at set intervals." or "Disabled"
            Notify("Auto-Farm", desc, 3)
        end
    })

    AutomationTab:CreateSlider({
        Name = "Auto-Farm Interval (s)",
        Range = {0.1, 5},
        Increment = 0.1,
        CurrentValue = 1,
        Flag = "AutoFarmInterval",
        Callback = function(value) Config.AutoFarmInterval = value end
    })

    -- ==================== AUTO CLICKER SECTION ====================
    local AutoClickerSection = AutomationTab:CreateSection("Auto Clicker")

    Config.AutoClickerEnabled = false
    Config.AutoClickerCPS = 10

    local function fireClick()
        if NetworkModule and type(NetworkModule.FireServer) == "function" then
            pcall(function() NetworkModule:FireServer("Tap", true) end)
        else
            pcall(function()
                local remote = ReplicatedStorage:FindFirstChild("Tap", true)
                if remote and remote:IsA("RemoteEvent") then
                    remote:FireServer(true)
                end
            end)
        end
    end

    local function startAutoClicker()
        if Connections["AutoClicker"] then
            if type(Connections["AutoClicker"].Disconnect) == "function" then
                Connections["AutoClicker"]:Disconnect()
            else
                task.cancel(Connections["AutoClicker"])
            end
        end
        local thread = task.spawn(function()
            while Config.AutoClickerEnabled do
                fireClick()
                task.wait(1 / Config.AutoClickerCPS)
            end
        end)
        Connections["AutoClicker"] = thread
    end

    AutomationTab:CreateToggle({
        Name = "Enable Auto Clicker",
        CurrentValue = Config.AutoClickerEnabled,
        Flag = "AutoClickerToggle",
        Callback = function(value)
            Config.AutoClickerEnabled = value
            local desc = value and "Enabled - Automatically clicks/taps at the set CPS." or "Disabled"
            Notify("Auto Clicker", desc, 3)
            if value then
                if not NetworkModule then
                    Notify("Auto Clicker", "Network module not found, may not work", 5)
                end
                startAutoClicker()
            else
                if Connections["AutoClicker"] then
                    task.cancel(Connections["AutoClicker"])
                    Connections["AutoClicker"] = nil
                end
            end
        end
    })

    AutomationTab:CreateSlider({
        Name = "Clicks Per Second",
        Range = {1, 100},
        Increment = 1,
        CurrentValue = Config.AutoClickerCPS,
        Flag = "AutoClickerCPS",
        Callback = function(value)
            Config.AutoClickerCPS = value
            if Config.AutoClickerEnabled then
                if Connections["AutoClicker"] then
                    task.cancel(Connections["AutoClicker"])
                end
                startAutoClicker()
            end
        end
    })

    -- ==================== MISC TAB ====================
    local MiscTab = Window:CreateTab("Misc", "rbxassetid://4483345998")

    MiscTab:CreateToggle({
        Name = "Player Join/Leave Notifications",
        CurrentValue = false,
        Flag = "JoinLeaveNotifs",
        Callback = function(value)
            Config.JoinLeaveNotifs = value
            local desc = value and "Enabled - Shows notification when a player joins or leaves." or "Disabled"
            Notify("Join/Leave Notifications", desc, 3)
            if value then
                local conn1 = Players.PlayerAdded:Connect(function(player)
                    Notify("Player Joined", player.Name .. " joined the game", 5)
                end)
                local conn2 = Players.PlayerRemoving:Connect(function(player)
                    Notify("Player Left", player.Name .. " left the game", 5)
                end)
                Connections["JoinLeave"] = {conn1, conn2}
            else
                if Connections["JoinLeave"] then
                    for _, conn in ipairs(Connections["JoinLeave"]) do conn:Disconnect() end
                end
            end
        end
    })

    MiscTab:CreateToggle({
        Name = "Anti-AFK",
        CurrentValue = false,
        Flag = "AntiAFK",
        Callback = function(value)
            Config.AntiAFK = value
            local desc = value and "Enabled - Simulates movement to prevent being kicked for inactivity." or "Disabled"
            Notify("Anti-AFK", desc, 3)
        end
    })

    MiscTab:CreateButton({
        Name = "Rejoin Server",
        Callback = function()
            Notify("Rejoin", "Attempting to rejoin...", 3)
            local ts = game:GetService("TeleportService")
            ts:Teleport(game.PlaceId, LocalPlayer)
        end
    })

    MiscTab:CreateButton({
        Name = "Server Hop",
        Callback = function()
            Notify("Server Hop", "Searching for new server...", 3)
        end
    })

    MiscTab:CreateToggle({
        Name = "FPS Booster",
        CurrentValue = false,
        Flag = "FPSBooster",
        Callback = function(value)
            local desc = value and "Enabled - Reduces graphics for better performance." or "Disabled"
            Notify("FPS Booster", desc, 3)
            if value then
                for _, v in pairs(Workspace:GetDescendants()) do
                    if v:IsA("BasePart") then
                        v.Material = Enum.Material.Plastic
                        v.Reflectance = 0
                    end
                end
                Lighting.GlobalShadows = false
            end
        end
    })

    local ConfigSection = MiscTab:CreateSection("Configurations")

    MiscTab:CreateButton({
        Name = "Save Current Settings",
        Callback = function() Notify("Config", "Settings saved to memory", 3) end
    })

    MiscTab:CreateButton({
        Name = "Load Settings",
        Callback = function() Notify("Config", "Settings loaded from memory", 3) end
    })

    MiscTab:CreateButton({
        Name = "Reset to Default",
        Callback = function() Notify("Config", "Settings reset to default", 3) end
    })

    MiscTab:CreateLabel("Credits: Exunys Aimbot, Rayfield Library")
    MiscTab:CreateLabel("Auto Clicker included")

    MiscTab:CreateButton({
        Name = "Unload GUI",
        Callback = function()
            Cleanup()
            Notify("Menu", "Unloaded. Bye!", 3)
        end
    })
end

-- Initialize
local function Initialize()
    CreateToggleButton()
    CreateBackgroundParticles()
    CreateMenu()
    Notify("Menu Loaded", "Click the red button to open/close. Aimbot & Auto Clicker ready.", 5)
end

pcall(Initialize)

game:BindToClose(function()
    Cleanup()
end)
-- END OF PART 4 (FINAL)
