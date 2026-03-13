local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local hrp = character:WaitForChild("HumanoidRootPart")

player.CharacterAdded:Connect(function(char)
	character = char
	humanoid = char:WaitForChild("Humanoid")
	hrp = char:WaitForChild("HumanoidRootPart")
end)

local DEFAULT_WALK_SPEED = 16
local DEFAULT_JUMP_POWER = 50

local flyEnabled = false
local noclipEnabled = false
local speedEnabled = false
local jumpEnabled = false

local flyConnection = nil
local noclipConnection = nil
local bodyVelocity = nil
local bodyGyro = nil

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ErrorLuaMenu"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainMenu"
mainFrame.Size = UDim2.new(0, 420, 0, 420)
mainFrame.Position = UDim2.new(0.5, -210, 0.5, -210)
mainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = mainFrame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(35, 35, 35)
stroke.Thickness = 2
stroke.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, 0, 0, 40)
title.Position = UDim2.new(0, 0, 0, 8)
title.BackgroundTransparency = 1
title.Text = "Error.Lua"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

local container = Instance.new("Frame")
container.Name = "ButtonsContainer"
container.Size = UDim2.new(1, -20, 1, -60)
container.Position = UDim2.new(0, 10, 0, 50)
container.BackgroundTransparency = 1
container.Parent = mainFrame

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.new(0, 190, 0, 48)
grid.CellPadding = UDim2.new(0, 10, 0, 10)
grid.FillDirectionMaxCells = 2
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = container

local toggleButton = Instance.new("TextButton")
toggleButton.Name = "EButton"
toggleButton.Size = UDim2.new(0, 90, 0, 90)
toggleButton.Position = UDim2.new(1, -120, 0.28, 0)
toggleButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
toggleButton.BorderSizePixel = 0
toggleButton.Text = "E"
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.TextScaled = true
toggleButton.Font = Enum.Font.GothamBlack
toggleButton.Parent = screenGui

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 12)
toggleCorner.Parent = toggleButton

local toggleStroke = Instance.new("UIStroke")
toggleStroke.Color = Color3.fromRGB(35, 35, 35)
toggleStroke.Thickness = 2
toggleStroke.Parent = toggleButton

local dragging = false
local dragInput
local dragStart
local startPos

local function updateDrag(input)
	local delta = input.Position - dragStart
	mainFrame.Position = UDim2.new(
		startPos.X.Scale,
		startPos.X.Offset + delta.X,
		startPos.Y.Scale,
		startPos.Y.Offset + delta.Y
	)
end

title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

title.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		updateDrag(input)
	end
end)

local function notify(text)
	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = "Error.Lua",
			Text = text,
			Duration = 2
		})
	end)
end

local function createButton(text, order, callback)
	local btn = Instance.new("TextButton")
	btn.Name = text
	btn.LayoutOrder = order
	btn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	btn.BorderSizePixel = 0
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextScaled = true
	btn.Font = Enum.Font.GothamBold
	btn.Parent = container

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = btn

	local st = Instance.new("UIStroke")
	st.Color = Color3.fromRGB(45, 45, 45)
	st.Thickness = 1.5
	st.Parent = btn

	btn.MouseButton1Click:Connect(callback)

	return btn
end

local function getCharacter()
	character = player.Character or player.CharacterAdded:Wait()
	humanoid = character:WaitForChild("Humanoid")
	hrp = character:WaitForChild("HumanoidRootPart")
	return character, humanoid, hrp
end

local function disableFly()
	flyEnabled = false

	if flyConnection then
		flyConnection:Disconnect()
		flyConnection = nil
	end

	if bodyVelocity then
		bodyVelocity:Destroy()
		bodyVelocity = nil
	end

	if bodyGyro then
		bodyGyro:Destroy()
		bodyGyro = nil
	end

	notify("Fly OFF")
end

local function enableFly()
	local char, hum, root = getCharacter()

	flyEnabled = true
	hum.PlatformStand = false

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
	bodyVelocity.Velocity = Vector3.new(0, 0, 0)
	bodyVelocity.Parent = root

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
	bodyGyro.P = 1e4
	bodyGyro.CFrame = workspace.CurrentCamera.CFrame
	bodyGyro.Parent = root

	flyConnection = RunService.RenderStepped:Connect(function()
		if not flyEnabled or not character or not character.Parent then return end
		if not root or not root.Parent then return end

		local cam = workspace.CurrentCamera
		local moveDir = Vector3.zero

		if UserInputService:IsKeyDown(Enum.KeyCode.W) then
			moveDir += cam.CFrame.LookVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then
			moveDir -= cam.CFrame.LookVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then
			moveDir -= cam.CFrame.RightVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then
			moveDir += cam.CFrame.RightVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			moveDir += Vector3.new(0, 1, 0)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
			moveDir -= Vector3.new(0, 1, 0)
		end

		if moveDir.Magnitude > 0 then
			moveDir = moveDir.Unit * 70
		end

		bodyVelocity.Velocity = moveDir
		bodyGyro.CFrame = cam.CFrame
	end)

	notify("Fly ON")
end

local function toggleFly()
	if flyEnabled then
		disableFly()
	else
		enableFly()
	end
end

local function giveTeleportTool()
	local backpack = player:WaitForChild("Backpack")

	if backpack:FindFirstChild("Teleport Tool") or character:FindFirstChild("Teleport Tool") then
		notify("Teleport Tool already exists")
		return
	end

	local tool = Instance.new("Tool")
	tool.Name = "Teleport Tool"
	tool.RequiresHandle = false
	tool.CanBeDropped = false
	tool.Parent = backpack

	tool.Activated:Connect(function()
		local mouse = player:GetMouse()
		local target = mouse.Hit

		if target and hrp then
			hrp.CFrame = CFrame.new(target.Position + Vector3.new(0, 3, 0))
		end
	end)

	notify("Teleport Tool added")
end

local function giveF3XLikeTool()
	local backpack = player:WaitForChild("Backpack")

	if backpack:FindFirstChild("F3X Tool") or character:FindFirstChild("F3X Tool") then
		notify("F3X Tool already exists")
		return
	end

	local tool = Instance.new("Tool")
	tool.Name = "F3X Tool"
	tool.RequiresHandle = false
	tool.CanBeDropped = false
	tool.Parent = backpack

	tool.Activated:Connect(function()
		local mouse = player:GetMouse()
		local target = mouse.Target

		if target and target:IsA("BasePart") then
			target.Anchored = not target.Anchored
			notify("Toggled Anchor: " .. target.Name)
		end
	end)

	notify("F3X Tool added")
end

local function killAllNPC()
	local killed = 0

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("Humanoid") then
			local model = obj.Parent
			if model and model ~= character then
				local ownerPlayer = Players:GetPlayerFromCharacter(model)
				if not ownerPlayer then
					obj.Health = 0
					killed += 1
				end
			end
		end
	end

	notify("NPC killed: " .. tostring(killed))
end

local function toggleSpeed()
	local _, hum = getCharacter()

	speedEnabled = not speedEnabled

	if speedEnabled then
		hum.WalkSpeed = DEFAULT_WALK_SPEED * 2
		notify("x2 Speed ON")
	else
		hum.WalkSpeed = DEFAULT_WALK_SPEED
		notify("x2 Speed OFF")
	end
end

local function toggleJump()
	local _, hum = getCharacter()

	jumpEnabled = not jumpEnabled

	if hum.UseJumpPower == false then
		hum.UseJumpPower = true
	end

	if jumpEnabled then
		hum.JumpPower = DEFAULT_JUMP_POWER * 2
		notify("x2 Jump Power ON")
	else
		hum.JumpPower = DEFAULT_JUMP_POWER
		notify("x2 Jump Power OFF")
	end
end

local function resetCharacter()
	local _, hum = getCharacter()
	hum.Health = 0
end

local function disableNoclip()
	noclipEnabled = false

	if noclipConnection then
		noclipConnection:Disconnect()
		noclipConnection = nil
	end

	notify("Noclip OFF")
end

local function enableNoclip()
	noclipEnabled = true

	noclipConnection = RunService.Stepped:Connect(function()
		if noclipEnabled and character then
			for _, part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
				end
			end
		end
	end)

	notify("Noclip ON")
end

local function toggleNoclip()
	if noclipEnabled then
		disableNoclip()
	else
		enableNoclip()
	end
end

local menuVisible = true

local function toggleMenu()
	menuVisible = not menuVisible
	mainFrame.Visible = menuVisible
end

toggleButton.MouseButton1Click:Connect(toggleMenu)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.E then
		toggleMenu()
	end
end)

createButton("1. Fly", 1, toggleFly)
createButton("2. Get Teleport Tool", 2, giveTeleportTool)
createButton("3. Get F3X", 3, giveF3XLikeTool)
createButton("4. Kill All NPC", 4, killAllNPC)
createButton("5. Get x2 Speed", 5, toggleSpeed)
createButton("6. Get x2 Jump Power", 6, toggleJump)
createButton("7. Reset", 7, resetCharacter)
createButton("8. Noclip", 8, toggleNoclip)

player.CharacterAdded:Connect(function()
	task.wait(0.5)

	if speedEnabled and humanoid then
		humanoid.WalkSpeed = DEFAULT_WALK_SPEED * 2
	end

	if jumpEnabled and humanoid then
		humanoid.UseJumpPower = true
		humanoid.JumpPower = DEFAULT_JUMP_POWER * 2
	end

	if flyEnabled then
		disableFly()
	end

	if noclipEnabled then
		enableNoclip()
	end
end)
