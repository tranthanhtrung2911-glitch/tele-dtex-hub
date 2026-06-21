local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ==========================================
-- 1. TẠO GIAO DIỆN (UI) BẰNG SCRIPT
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DtexTeleportSystem"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- Nút mở/đóng Menu chính
local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 120, 0, 40)
openBtn.Position = UDim2.new(0, 30, 0.5, -20)
openBtn.Text = "Mở Menu"
openBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
openBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
openBtn.Font = Enum.Font.GothamBold
openBtn.TextSize = 14
openBtn.Parent = screenGui

-- Bo góc và Viền cho nút Mở
local openCorner = Instance.new("UICorner", openBtn)
openCorner.CornerRadius = UDim.new(0, 8)
local openStroke = Instance.new("UIStroke", openBtn)
openStroke.Color = Color3.fromRGB(80, 80, 80)
openStroke.Thickness = 1.5

-- Khung Menu chính
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 0, 0, 0) -- Mặc định bằng 0 để làm animation phóng to
mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
-- Đổi màu nền tối cao cấp cho Menu
mainFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
mainFrame.ClipsDescendants = true -- Ẩn mọi thứ bên trong khi menu thu nhỏ
mainFrame.Parent = screenGui

-- Bo góc và Viền Neon cho Menu
local frameCorner = Instance.new("UICorner", mainFrame)
frameCorner.CornerRadius = UDim.new(0, 12)
local frameStroke = Instance.new("UIStroke", mainFrame)
frameStroke.Color = Color3.fromRGB(0, 170, 255) -- Màu xanh Neon
frameStroke.Thickness = 2

-- Chữ Tiêu Đề "dtex Teleport"
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 45)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "dtex Teleport"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 18
titleLabel.Parent = mainFrame

-- Nút Bật/Tắt Teleport (ON/OFF)
local teleBtn = Instance.new("TextButton")
teleBtn.Size = UDim2.new(0.85, 0, 0, 45)
teleBtn.Position = UDim2.new(0.075, 0, 0.5, 0)
teleBtn.Text = "Teleport: OFF"
teleBtn.BackgroundColor3 = Color3.fromRGB(210, 50, 50) -- Màu đỏ ban đầu
teleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
teleBtn.Font = Enum.Font.GothamBold
teleBtn.TextSize = 15
teleBtn.Parent = mainFrame

-- Bo góc cho nút Teleport
local teleCorner = Instance.new("UICorner", teleBtn)
teleCorner.CornerRadius = UDim.new(0, 8)

-- ==========================================
-- 2. ANIMATION ĐÓNG/MỞ & HOVER
-- ==========================================
local isMenuOpen = false
local actualSize = UDim2.new(0, 240, 0, 130) -- Kích thước thực tế khi mở ra

openBtn.MouseButton1Click:Connect(function()
	isMenuOpen = not isMenuOpen
	
	-- Hiệu ứng nảy (Back) tạo cảm giác cực mượt khi mở ra
	local tweenInfo = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local targetProps = {}
	
	if isMenuOpen then
		targetProps.Size = actualSize
		openBtn.Text = "Đóng Menu"
	else
		targetProps.Size = UDim2.new(0, 0, 0, 0)
		openBtn.Text = "Mở Menu"
	end
	
	TweenService:Create(mainFrame, tweenInfo, targetProps):Play()
end)

-- Hiệu ứng đổi màu nhẹ khi di chuột qua nút (Hover Effect)
local function setHover(button, normalColor, hoverColor)
	button.MouseEnter:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.2), {BackgroundColor3 = hoverColor}):Play()
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.2), {BackgroundColor3 = normalColor}):Play()
	end)
end

setHover(openBtn, Color3.fromRGB(35, 35, 35), Color3.fromRGB(55, 55, 55))

-- ==========================================
-- 3. LOGIC FAKE TELEPORT (GHOST)
-- ==========================================
local isTeleportOn = false
local ghostChar = nil
local renderConnection = nil

teleBtn.MouseButton1Click:Connect(function()
	local character = player.Character
	if not character or not character:FindFirstChild("HumanoidRootPart") then return end
	
	local rootPart = character.HumanoidRootPart
	local humanoid = character:FindFirstChild("Humanoid")
	
	isTeleportOn = not isTeleportOn
	
	if isTeleportOn then
		-- >>> BẬT CHẾ ĐỘ TELEPORT <<<
		teleBtn.Text = "Teleport: ON"
		teleBtn.BackgroundColor3 = Color3.fromRGB(45, 190, 45) -- Chuyển sang xanh lá
		
		-- Đóng băng nhân vật thật trên Server (Người khác sẽ thấy bạn đứng im tại chỗ)
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0
		
		-- Tạo bóng ma (Ghost) để chạy đi thám thính
		character.Archivable = true
		ghostChar = character:Clone()
		character.Archivable = false
		
		-- Làm mờ bóng ma và tắt va chạm vật lý để không bị kẹt địa hình
		for _, part in pairs(ghostChar:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Transparency = 0.5
				part.CanCollide = false
			end
		end
		
		ghostChar.Parent = workspace
		-- Gắn camera di chuyển theo bóng ma
		workspace.CurrentCamera.CameraSubject = ghostChar:FindFirstChild("Humanoid")
		
		-- Lắng nghe nút di chuyển từ bàn phím để áp dụng lên Bóng ma
		renderConnection = RunService.RenderStepped:Connect(function()
			if ghostChar and ghostChar:FindFirstChild("Humanoid") then
				ghostChar.Humanoid:Move(humanoid.MoveDirection, true)
			end
		end)
	else
		-- >>> TẮT CHẾ ĐỘ TELEPORT <<<
		teleBtn.Text = "Teleport: OFF"
		teleBtn.BackgroundColor3 = Color3.fromRGB(210, 50, 50) -- Trở lại màu đỏ
		
		-- Di chuyển tức thời nhân vật thật đến vị trí cuối cùng của bóng ma
		if ghostChar and ghostChar:FindFirstChild("HumanoidRootPart") then
			rootPart.CFrame = ghostChar.HumanoidRootPart.CFrame
		end
		
		-- Dọn dẹp bộ nhớ và kết nối camera
		if renderConnection then renderConnection:Disconnect() end
		if ghostChar then ghostChar:Destroy() end
		ghostChar = nil
		
		-- Trả lại cử động bình thường cho bạn
		humanoid.WalkSpeed = 16
		humanoid.JumpPower = 50
		workspace.CurrentCamera.CameraSubject = humanoid
	end
end)
