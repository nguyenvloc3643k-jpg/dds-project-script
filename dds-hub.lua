--==================================================
-- DDS HUB V2.3 - FULL FUNCTION
-- BLACK & GOLD
-- 23 CHECKPOINTS
-- AUTO RACE
-- VEHICLE CONTROLLER
-- BOOST HOLD BUTTON
-- BOOST POWER ADJUSTABLE
-- WEEKLY BRAINROT
-- BRAINROT RED DOT
-- IMMORTAL
-- ANTI RAGDOLL
-- AUTO SIT
-- SPEED 10-1000
-- WAIT TIME EDITABLE
-- RPValue MONEY
-- FULL MONEY FORMAT
-- STATISTICS
-- SETTINGS
-- + CINEMATIC (MINI VEHICLE SCANNER - REFACTORED)
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--==================================================
-- CLEAN OLD GUI
--==================================================

for _,name in ipairs({
	"DDS_HUB_V20",
	"DDS_HUB_V21",
	"DDS_HUB_V22",
	"DDS_HUB_V23",
	"AutoRaceV23",
	"DDS_BrainrotRedDot",
	"VehicleScannerTest",
	"DDS_VehicleScanner",
	"FreecamCinematicStandalone"
}) do
	pcall(function()
		local old = PlayerGui:FindFirstChild(name)
		if old then old:Destroy() end
	end)
end

--==================================================
-- COLORS
--==================================================

local C = {
	BG = Color3.fromRGB(13,13,13),
	PANEL = Color3.fromRGB(22,22,22),
	CARD = Color3.fromRGB(31,31,31),
	GOLD = Color3.fromRGB(255,190,35),
	GOLD2 = Color3.fromRGB(190,130,20),
	WHITE = Color3.fromRGB(240,240,240),
	GRAY = Color3.fromRGB(145,145,145),
	GREEN = Color3.fromRGB(40,175,85),
	RED = Color3.fromRGB(200,60,60)
}

--==================================================
-- CONFIG
--==================================================

local WAIT_POSITION = Vector3.new(-397.470, 6.623, -1617.007)
local FLY_HEIGHT = 6.5

local SPEED = 500
local MIN_SPEED = 10
local MAX_SPEED = 1000

local WAIT_TIME = 32
local AFTER_REWARD_WAIT = 1
local FINAL_SEGMENT_SPEED = 50

local ARRIVE_DISTANCE = 4
local TURN_SPEED = 2.5

local ACCELERATION_TIME = 2
local DECELERATION_TIME = 2

local AUTO_SIT_SEARCH_DISTANCE = 50
local AUTO_SIT_MOVE_DISTANCE = 8
local AUTO_SIT_CHECK_INTERVAL = 0.25

-- BOOST CONFIG
local BOOST_POWER = 180
local MIN_BOOST = 10
local MAX_BOOST = 1000
local BOOST_STEP = 20
local BOOST_ACCELERATION = 90

--==================================================
-- BRAINROT CONFIG
--==================================================

local ANOMALY_SCAN_INTERVAL = 1

--==================================================
-- CHECKPOINTS
--==================================================

local Checkpoints = {
	[1] = Vector3.new(1354.018, 5.196, -1610.839),
	[2] = Vector3.new(1409.411, 5.198, -1244.700),
	[3] = Vector3.new(1326.083, 5.191, -879.854),
	[4] = Vector3.new(947.526, 5.195, -690.536),
	[5] = Vector3.new(900.147, 5.176, -400.752),
	[6] = Vector3.new(1208.585, 5.195, 142.419),
	[7] = Vector3.new(1053.696, 5.190, 792.159),
	[8] = Vector3.new(488.106, 5.170, 1208.662),
	[9] = Vector3.new(-155.060, 5.180, 1256.232),
	[10] = Vector3.new(-615.926, 5.181, 1522.459),
	[11] = Vector3.new(-1754.433, 5.173, 1822.249),
	[12] = Vector3.new(-1536.627, 5.180, 879.208),
	[13] = Vector3.new(-804.644, 5.192, 675.503),
	[14] = Vector3.new(-579.046, 5.193, -424.864),
	[15] = Vector3.new(-1169.951, 5.187, -851.052),
	[16] = Vector3.new(-1471.652, 5.198, -1792.950),
	[17] = Vector3.new(-1252.805, 5.223, -2254.494),
	[18] = Vector3.new(-1123.502, 5.186, -2194.548),
	[19] = Vector3.new(-1116.742, 5.197, -1937.708),
	[20] = Vector3.new(-1202.803, 5.191, -1710.053),
	[21] = Vector3.new(-1115.582, 5.192, -1620.919),
	[22] = Vector3.new(-262.898, 6.625, -1615.175),
	[23] = Vector3.new(-191.271, 5.207, -1611.967)
}

local TOTAL_CP = #Checkpoints

--==================================================
-- STATE
--==================================================

local Running = false
local Closed = false

local SessionStartTime = tick()

local Immortal = true
local AntiRagdoll = true
local AutoSit = false

local ShowNotifications = true
local ShowStatus = true

local CurrentCP = 0
local TotalLaps = 0

local SessionEarned = 0
local LastMoney = nil
local MoneyObject = nil
local MoneyConnection = nil

local TotalRaceSeconds = 0
local LastLapTime = 0

local Character
local Humanoid
local Root

local LastSeat = nil

local ImmortalConnections = {}
local AntiRagdollConnections = {}

--==================================================
-- BOOST STATE
--==================================================

local BoostHeld = false
local BoostButtonVisible = false
local ExternalBoostSwitchEnabled = false
local ActiveBoostInput = nil

local BoostButton
local ExternalBoostSwitch

local GetVehicle

--==================================================
-- BRAINROT STATE
--==================================================

local AnomalyTarget = nil
local AnomalyMarkerEnabled = false
local AnomalyLastScan = 0

local BrainrotStatusText
local BrainrotTargetText
local BrainrotDistanceText

--==================================================
-- HELPERS
--==================================================

local function Corner(obj, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = obj
	return c
end

local function Stroke(obj, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	s.Parent = obj
	return s
end

local function Label(parent, text, size, pos, font, color)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextSize = size or 14
	l.Font = font or Enum.Font.Gotham
	l.TextColor3 = color or C.WHITE
	l.Position = pos or UDim2.new()
	l.Size = UDim2.new(1,0,0,24)
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = parent
	return l
end

local function Button(parent, text, size, pos)
	local b = Instance.new("TextButton")
	b.BackgroundColor3 = C.CARD
	b.Text = text
	b.TextColor3 = C.WHITE
	b.TextSize = 13
	b.Font = Enum.Font.GothamBold
	b.Size = size
	b.Position = pos
	b.AutoButtonColor = false
	b.Parent = parent
	Corner(b,8)
	Stroke(b,Color3.fromRGB(55,55,55),1)
	b.MouseEnter:Connect(function()
		b.BackgroundColor3 = Color3.fromRGB(42,42,42)
	end)
	b.MouseLeave:Connect(function()
		b.BackgroundColor3 = C.CARD
	end)
	return b
end

local function Card(parent, title, value, pos, size)
	local f = Instance.new("Frame")
	f.BackgroundColor3 = C.CARD
	f.Size = size or UDim2.new(1,0,0,75)
	f.Position = pos
	f.Parent = parent
	Corner(f,9)
	Stroke(f,Color3.fromRGB(48,48,48),1)
	Label(
		f,
		title,
		11,
		UDim2.new(0,12,0,8),
		Enum.Font.GothamMedium,
		C.GRAY
	)
	local v = Label(
		f,
		value,
		18,
		UDim2.new(0,12,0,31),
		Enum.Font.GothamBold,
		C.WHITE
	)
	return v
end

local function MakeToggle(parent,title,pos,callback,default)
	local b = Button(
		parent,
		"",
		UDim2.new(1,-20,0,42),
		pos
	)
	local txt = Label(
		b,
		title,
		13,
		UDim2.new(0,12,0,9),
		Enum.Font.GothamMedium,
		C.WHITE
	)
	txt.Size = UDim2.new(0.7,0,0,24)
	local state = Label(
		b,
		"OFF",
		12,
		UDim2.new(1,-65,0,9),
		Enum.Font.GothamBold,
		C.GRAY
	)
	state.Size = UDim2.new(0,50,0,24)
	state.TextXAlignment = Enum.TextXAlignment.Right
	local enabled = default == true
	local function SetState(value)
		enabled = value
		if enabled then
			state.Text = "ON"
			state.TextColor3 = C.GREEN
		else
			state.Text = "OFF"
			state.TextColor3 = C.GRAY
		end
	end
	SetState(enabled)
	b.MouseButton1Click:Connect(function()
		SetState(not enabled)
		if callback then
			callback(enabled)
		end
	end)
	if callback then
		callback(enabled)
	end
	return {
		Button = b,
		Set = SetState,
		Get = function()
			return enabled
		end
	}
end

--==================================================
-- GUI
--==================================================

local GUI = Instance.new("ScreenGui")
GUI.Name = "DDS_HUB_V23"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.DisplayOrder = 999999
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Global
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0,620,0,390)
Main.Position = UDim2.new(0.5,-310,0.5,-195)
Main.BackgroundColor3 = C.BG
Main.Parent = GUI

Corner(Main,12)
Stroke(Main,C.GOLD,1.5)

--==================================================
-- TOP BAR
--==================================================

local Top = Instance.new("Frame")
Top.Size = UDim2.new(1,0,0,42)
Top.BackgroundColor3 = C.PANEL
Top.Parent = Main

Corner(Top,12)

local TopFix = Instance.new("Frame")
TopFix.Size = UDim2.new(1,0,0,12)
TopFix.Position = UDim2.new(0,0,1,-12)
TopFix.BackgroundColor3 = C.PANEL
TopFix.BorderSizePixel = 0
TopFix.Parent = Top

local Title = Label(
	Top,
	"DDS HUB",
	17,
	UDim2.new(0,15,0,9),
	Enum.Font.GothamBold,
	C.GOLD
)

Title.Size = UDim2.new(0,200,0,25)

local Version = Label(
	Top,
	"V2.3",
	10,
	UDim2.new(0,92,0,13),
	Enum.Font.GothamBold,
	C.GRAY
)

Version.Size = UDim2.new(0,50,0,20)

local Minimize = Button(
	Top,
	"—",
	UDim2.new(0,36,0,28),
	UDim2.new(1,-83,0,7)
)

local Close = Button(
	Top,
	"×",
	UDim2.new(0,36,0,28),
	UDim2.new(1,-42,0,7)
)

Close.TextColor3 = C.RED

--==================================================
-- SIDEBAR / PAGES  (SCROLLABLE)
--==================================================

local Side = Instance.new("ScrollingFrame")
Side.Size = UDim2.new(0,145,1,-42)
Side.Position = UDim2.new(0,0,0,42)
Side.BackgroundColor3 = C.PANEL
Side.BorderSizePixel = 0
Side.ScrollBarThickness = 4
Side.ScrollBarImageColor3 = C.GOLD
Side.CanvasSize = UDim2.new(0,0,0,0)
Side.ScrollingDirection = Enum.ScrollingDirection.Y
Side.AutomaticCanvasSize = Enum.AutomaticSize.Y
Side.Parent = Main

local SideLayout = Instance.new("UIListLayout")
SideLayout.Padding = UDim.new(0,4)
SideLayout.SortOrder = Enum.SortOrder.LayoutOrder
SideLayout.Parent = Side

local SidePadding = Instance.new("UIPadding")
SidePadding.PaddingTop = UDim.new(0,8)
SidePadding.PaddingBottom = UDim.new(0,8)
SidePadding.PaddingLeft = UDim.new(0,8)
SidePadding.PaddingRight = UDim.new(0,8)
SidePadding.Parent = Side

local Pages = {
	"⌂  Trang chủ",
	"⚡  Auto Race",
	"🚗  Vehicle Controller",
	"🧠  Tìm Brainrot",
	"♙  Người chơi",
	"🎬  Cinematic",
	"▣  Thống kê",
	"⚙  Cài đặt",
	"ⓘ  Thông tin"
}

local PageButtons = {}
local PageFrames = {}

for i,name in ipairs(Pages) do

	local b = Button(
		Side,
		name,
		UDim2.new(1,0,0,38),
		UDim2.new(0,0,0,0)
	)
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.TextSize = 11
	b.LayoutOrder = i
	PageButtons[i] = b

	local page = Instance.new("Frame")
	page.BackgroundTransparency = 1
	page.Size = UDim2.new(1,-145,1,-42)
	page.Position = UDim2.new(0,145,0,42)
	page.Visible = false
	page.Parent = Main
	PageFrames[i] = page

	b.MouseButton1Click:Connect(function()
		for j,p in ipairs(PageFrames) do
			p.Visible = j == i
		end
		for j,bb in ipairs(PageButtons) do
			if j == i then
				bb.BackgroundColor3 = Color3.fromRGB(55,43,20)
				bb.TextColor3 = C.GOLD
			else
				bb.BackgroundColor3 = C.CARD
				bb.TextColor3 = C.WHITE
			end
		end
	end)
end

-- Riêng trang Cinematic dùng ScrollingFrame để vuốt/cuộn lên xuống.
-- Các trang khác vẫn giữ Frame bình thường, không bị thay đổi.
do
	local oldCinematicPage = PageFrames[6]
	local cinematicScroll = Instance.new("ScrollingFrame")
	cinematicScroll.Name = "CinematicVerticalScroll"
	cinematicScroll.Size = oldCinematicPage.Size
	cinematicScroll.Position = oldCinematicPage.Position
	cinematicScroll.BackgroundTransparency = 1
	cinematicScroll.BorderSizePixel = 0
	cinematicScroll.ScrollBarThickness = 4
	cinematicScroll.ScrollBarImageColor3 = C.GOLD
	cinematicScroll.ScrollingDirection = Enum.ScrollingDirection.Y
	cinematicScroll.ScrollingEnabled = true
	cinematicScroll.Active = true
	cinematicScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
	cinematicScroll.CanvasSize = UDim2.new(0,0,0,620)

	cinematicScroll.ClipsDescendants = true
	cinematicScroll.Visible = oldCinematicPage.Visible
	cinematicScroll.Parent = Main

	for _, child in ipairs(oldCinematicPage:GetChildren()) do
		child.Parent = cinematicScroll
	end

	oldCinematicPage:Destroy()
	PageFrames[6] = cinematicScroll
end

PageFrames[1].Visible = true
PageButtons[1].BackgroundColor3 = Color3.fromRGB(55,43,20)
PageButtons[1].TextColor3 = C.GOLD

--==================================================
-- HOME
--==================================================

local Home = PageFrames[1]

local HomeMoney = Card(
	Home,
	"SỐ TIỀN HIỆN CÓ",
	"ĐANG TÌM...",
	UDim2.new(0,15,0,15),
	UDim2.new(0,210,0,75)
)

local HomeLaps = Card(
	Home,
	"TỔNG SỐ VÒNG ĐUA",
	"0",
	UDim2.new(0,235,0,15),
	UDim2.new(0,210,0,75)
)

local HomeTime = Card(
	Home,
	"TỔNG THỜI GIAN",
	"00:00:00",
	UDim2.new(0,15,0,105),
	UDim2.new(0,210,0,75)
)

local HomeStatus = Card(
	Home,
	"TRẠNG THÁI HIỆN TẠI",
	"SẴN SÀNG",
	UDim2.new(0,235,0,105),
	UDim2.new(0,210,0,75)
)

local HomeEarned = Card(
	Home,
	"TIỀN KIẾM ĐƯỢC TRONG PHIÊN",
	"0",
	UDim2.new(0,15,0,195),
	UDim2.new(0,430,0,75)
)

--==================================================
-- AUTO RACE
--==================================================

local RacePage = PageFrames[2]

local StatusText = Card(
	RacePage,
	"TRẠNG THÁI",
	"SẴN SÀNG",
	UDim2.new(0,15,0,15),
	UDim2.new(0,210,0,70)
)

local CPText = Card(
	RacePage,
	"CHECKPOINT",
	"0 / 23",
	UDim2.new(0,235,0,15),
	UDim2.new(0,210,0,70)
)

-- SPEED

local SpeedCard = Instance.new("Frame")
SpeedCard.BackgroundColor3 = C.CARD
SpeedCard.Size = UDim2.new(0,430,0,85)
SpeedCard.Position = UDim2.new(0,15,0,95)
SpeedCard.Parent = RacePage

Corner(SpeedCard,9)
Stroke(SpeedCard,Color3.fromRGB(48,48,48),1)

Label(
	SpeedCard,
	"TỐC ĐỘ",
	11,
	UDim2.new(0,12,0,8),
	Enum.Font.GothamMedium,
	C.GRAY
)

local SpeedInput = Instance.new("TextBox")
SpeedInput.BackgroundColor3 = C.PANEL
SpeedInput.TextColor3 = C.WHITE
SpeedInput.Text = tostring(SPEED)
SpeedInput.TextSize = 13
SpeedInput.Font = Enum.Font.GothamBold
SpeedInput.Size = UDim2.new(0,80,0,30)
SpeedInput.Position = UDim2.new(1,-92,0,7)
SpeedInput.ClearTextOnFocus = false
SpeedInput.Parent = SpeedCard

Corner(SpeedInput,6)
Stroke(SpeedInput,C.GOLD2,1)

local SpeedSliderBG = Instance.new("Frame")
SpeedSliderBG.BackgroundColor3 = Color3.fromRGB(55,55,55)
SpeedSliderBG.Size = UDim2.new(1,-24,0,7)
SpeedSliderBG.Position = UDim2.new(0,12,0,51)
SpeedSliderBG.Parent = SpeedCard

Corner(SpeedSliderBG,4)

local SpeedSliderFill = Instance.new("Frame")
SpeedSliderFill.BackgroundColor3 = C.GOLD
SpeedSliderFill.Size = UDim2.new(
	(SPEED-MIN_SPEED)/(MAX_SPEED-MIN_SPEED),
	0,
	1,
	0
)
SpeedSliderFill.Parent = SpeedSliderBG

Corner(SpeedSliderFill,4)

local SpeedDragging = false

local function SetSpeed(value)
	value = tonumber(value) or SPEED
	value = math.clamp(math.floor(value),MIN_SPEED,MAX_SPEED)
	SPEED = value
	SpeedInput.Text = tostring(value)
	local percent =
		(value-MIN_SPEED)/(MAX_SPEED-MIN_SPEED)
	SpeedSliderFill.Size =
		UDim2.new(percent,0,1,0)
end

SpeedInput.FocusLost:Connect(function()
	SetSpeed(SpeedInput.Text)
end)

SpeedSliderBG.InputBegan:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		SpeedDragging = true
		local percent = math.clamp(
			(input.Position.X-SpeedSliderBG.AbsolutePosition.X)
			/SpeedSliderBG.AbsoluteSize.X,
			0,
			1
		)
		SetSpeed(
			MIN_SPEED+percent*(MAX_SPEED-MIN_SPEED)
		)
	end
end)

UIS.InputChanged:Connect(function(input)

	if not SpeedDragging then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
		local percent = math.clamp(
			(input.Position.X-SpeedSliderBG.AbsolutePosition.X)
			/SpeedSliderBG.AbsoluteSize.X,
			0,
			1
		)
		SetSpeed(
			MIN_SPEED+percent*(MAX_SPEED-MIN_SPEED)
		)
	end
end)

UIS.InputEnded:Connect(function(input)

	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		SpeedDragging = false
	end
end)

-- WAIT TIME

local WaitCard = Instance.new("Frame")
WaitCard.BackgroundColor3 = C.CARD
WaitCard.Size = UDim2.new(0,430,0,58)
WaitCard.Position = UDim2.new(0,15,0,190)
WaitCard.Parent = RacePage

Corner(WaitCard,9)
Stroke(WaitCard,Color3.fromRGB(48,48,48),1)

Label(
	WaitCard,
	"THỜI GIAN CHỜ",
	12,
	UDim2.new(0,12,0,17),
	Enum.Font.GothamBold,
	C.WHITE
)

local WaitInput = Instance.new("TextBox")
WaitInput.BackgroundColor3 = C.PANEL
WaitInput.TextColor3 = C.WHITE
WaitInput.Text = tostring(WAIT_TIME)
WaitInput.TextSize = 13
WaitInput.Font = Enum.Font.GothamBold
WaitInput.Size = UDim2.new(0,90,0,32)
WaitInput.Position = UDim2.new(1,-103,0,13)
WaitInput.ClearTextOnFocus = false
WaitInput.Parent = WaitCard

Corner(WaitInput,6)
Stroke(WaitInput,C.GOLD2,1)

local function GetWaitTime()

	local value =
		tonumber(WaitInput.Text)
		or WAIT_TIME
	value = math.max(
		0,
		math.floor(value)
	)
	WAIT_TIME = value
	WaitInput.Text = tostring(value)
	return value
end

WaitInput.FocusLost:Connect(function()
	GetWaitTime()
end)

-- START / STOP

local StartButton = Button(
	RacePage,
	"▶  BẮT ĐẦU",
	UDim2.new(0,205,0,43),
	UDim2.new(0,15,0,258)
)

StartButton.BackgroundColor3 =
	Color3.fromRGB(25,100,50)

local StopButton = Button(
	RacePage,
	"■  DỪNG",
	UDim2.new(0,205,0,43),
	UDim2.new(0,240,0,258)
)

StopButton.BackgroundColor3 =
	Color3.fromRGB(100,30,30)

--==================================================
-- VEHICLE CONTROLLER
--==================================================

local VehiclePage = PageFrames[3]

local BoostStatusText = Card(
	VehiclePage,
	"TRẠNG THÁI BOOST",
	"SẴN SÀNG",
	UDim2.new(0,15,0,15),
	UDim2.new(0,430,0,65)
)

local BoostCard = Instance.new("Frame")
BoostCard.BackgroundColor3 = C.CARD
BoostCard.Size = UDim2.new(0,430,0,105)
BoostCard.Position = UDim2.new(0,15,0,95)
BoostCard.Parent = VehiclePage

Corner(BoostCard,9)
Stroke(BoostCard,Color3.fromRGB(48,48,48),1)

Label(
	BoostCard,
	"BOOST POWER",
	12,
	UDim2.new(0,12,0,10),
	Enum.Font.GothamBold,
	C.GOLD
)

local BoostInput = Instance.new("TextBox")
BoostInput.BackgroundColor3 = C.PANEL
BoostInput.TextColor3 = C.WHITE
BoostInput.Text = tostring(BOOST_POWER)
BoostInput.TextSize = 14
BoostInput.Font = Enum.Font.GothamBold
BoostInput.Size = UDim2.new(0,100,0,34)
BoostInput.Position = UDim2.new(0,12,0,42)
BoostInput.ClearTextOnFocus = false
BoostInput.Parent = BoostCard

Corner(BoostInput,6)
Stroke(BoostInput,C.GOLD2,1)

local BoostMinus = Button(
	BoostCard,
	"−",
	UDim2.new(0,55,0,34),
	UDim2.new(0,125,0,42)
)

local BoostPlus = Button(
	BoostCard,
	"+",
	UDim2.new(0,55,0,34),
	UDim2.new(0,190,0,42)
)

local BoostRange = Label(
	BoostCard,
	"10 - 1000",
	11,
	UDim2.new(0,270,0,47),
	Enum.Font.GothamMedium,
	C.GRAY
)

BoostRange.Size = UDim2.new(0,120,0,24)

local function SetBoostPower(value)

	value =
		tonumber(value)
		or BOOST_POWER
	value =
		math.clamp(
			math.floor(value),
			MIN_BOOST,
			MAX_BOOST
		)
	BOOST_POWER = value
	BoostInput.Text = tostring(value)
end

BoostInput.FocusLost:Connect(function()
	SetBoostPower(BoostInput.Text)
end)

BoostMinus.MouseButton1Click:Connect(function()
	SetBoostPower(BOOST_POWER-BOOST_STEP)
end)

BoostPlus.MouseButton1Click:Connect(function()
	SetBoostPower(BOOST_POWER+BOOST_STEP)
end)

--==================================================
-- FLOATING BOOST BUTTON
--==================================================

BoostButton = Instance.new("TextButton")
BoostButton.Name = "DDS_BOOST_BUTTON"
BoostButton.Size = UDim2.new(0,105,0,105)
BoostButton.Position = UDim2.new(1,-15,1,-15)
BoostButton.AnchorPoint = Vector2.new(1,1)
BoostButton.BackgroundColor3 = Color3.fromRGB(30,25,12)
BoostButton.Text = "BOOST"
BoostButton.TextColor3 = C.GOLD
BoostButton.TextSize = 19
BoostButton.Font = Enum.Font.GothamBlack
BoostButton.AutoButtonColor = false
BoostButton.Visible = false
BoostButton.ZIndex = 100
BoostButton.Parent = GUI

Corner(BoostButton,100)
Stroke(BoostButton,C.GOLD,2)

local BoostButtonSub = Instance.new("TextLabel")
BoostButtonSub.BackgroundTransparency = 1
BoostButtonSub.Size = UDim2.new(1,0,0,20)
BoostButtonSub.Position = UDim2.new(0,0,0.62,0)
BoostButtonSub.Text = "HOLD"
BoostButtonSub.TextColor3 = C.WHITE
BoostButtonSub.TextSize = 10
BoostButtonSub.Font = Enum.Font.GothamBold
BoostButtonSub.ZIndex = 101
BoostButtonSub.Parent = BoostButton

--==================================================
-- EXTERNAL BOOST SWITCH
--==================================================

ExternalBoostSwitch = Button(
	GUI,
	"HIỆN BOOST",
	UDim2.new(0,125,0,42),
	UDim2.new(1,-140,0.5,-21)
)

ExternalBoostSwitch.Name =
	"DDS_EXTERNAL_BOOST_SWITCH"

ExternalBoostSwitch.BackgroundColor3 =
	Color3.fromRGB(30,25,12)

ExternalBoostSwitch.TextColor3 =
	C.GOLD

ExternalBoostSwitch.TextSize = 12
ExternalBoostSwitch.Visible = false
ExternalBoostSwitch.ZIndex = 200

Stroke(
	ExternalBoostSwitch,
	C.GOLD,
	1.5
)

local function StopBoost()

	BoostHeld = false
	ActiveBoostInput = nil
	if BoostButton and BoostButton.Parent then
		BoostButton.BackgroundColor3 =
			Color3.fromRGB(30,25,12)
		BoostButton.TextColor3 =
			C.GOLD
	end
	if BoostStatusText and BoostStatusText.Parent then
		BoostStatusText.Text =
			"SẴN SÀNG"
	end
end

local function SetBoostButtonVisible(enabled)

	BoostButtonVisible = enabled
	if BoostButton then
		BoostButton.Visible = enabled
	end
	if not enabled then
		StopBoost()
		BoostStatusText.Text =
			"ĐANG ẨN NÚT BOOST"
	else
		BoostStatusText.Text =
			"SẴN SÀNG"
	end
	if ExternalBoostSwitch then
		ExternalBoostSwitch.Text =
			enabled and "ẨN BOOST" or "HIỆN BOOST"
	end
end

ExternalBoostSwitch.MouseButton1Click:Connect(function()

	if not ExternalBoostSwitchEnabled then
		return
	end
	SetBoostButtonVisible(
		not BoostButtonVisible
	)
end)

local ShowBoostToggle = MakeToggle(
	VehiclePage,
	"Bật công tắc BOOST bên ngoài",
	UDim2.new(0,15,0,215),
	function(enabled)
		ExternalBoostSwitchEnabled =
			enabled
		ExternalBoostSwitch.Visible =
			enabled
		if not enabled then
			SetBoostButtonVisible(false)
		end
	end,
	false
)

local BoostInfo = Label(
	VehiclePage,
	"Bật công tắc để tạo nút điều khiển bên ngoài. Bấm nút bên ngoài để hiện/ẩn BOOST.",
	11,
	UDim2.new(0,18,0,275),
	Enum.Font.Gotham,
	C.GRAY
)

BoostInfo.Size =
	UDim2.new(0,420,0,35)

--==================================================
-- BOOST INPUT
--==================================================

local function StartBoost(input)

	if not BoostButtonVisible
		or Closed then
		return
	end
	BoostHeld = true
	ActiveBoostInput = input
	BoostButton.BackgroundColor3 =
		Color3.fromRGB(90,60,10)
	BoostButton.TextColor3 =
		C.WHITE
	BoostStatusText.Text =
		"ĐANG BOOST"
end

BoostButton.InputBegan:Connect(function(input)

	if input.UserInputType ==
		Enum.UserInputType.MouseButton1
		or input.UserInputType ==
		Enum.UserInputType.Touch then
		StartBoost(input)
	end
end)

UIS.InputEnded:Connect(function(input)

	if ActiveBoostInput
		and input == ActiveBoostInput then
		StopBoost()
	elseif input.UserInputType ==
		Enum.UserInputType.MouseButton1 then
		StopBoost()
	end
end)

--==================================================
-- BRAINROT PAGE
--==================================================

local BrainrotPage = PageFrames[4]

local BrainrotStatusValue = Card(
	BrainrotPage,
	"TRẠNG THÁI",
	"BRAINROT KHÔNG Ở MAP NÀY",
	UDim2.new(0,15,0,15),
	UDim2.new(0,430,0,65)
)

BrainrotStatusText = BrainrotStatusValue
BrainrotStatusText.TextSize = 15

local BrainrotTargetValue = Card(
	BrainrotPage,
	"BRAINROT",
	"--",
	UDim2.new(0,15,0,90),
	UDim2.new(0,430,0,65)
)

BrainrotTargetText = BrainrotTargetValue
BrainrotTargetText.TextSize = 14

local BrainrotDistanceValue = Card(
	BrainrotPage,
	"KHOẢNG CÁCH",
	"--",
	UDim2.new(0,15,0,165),
	UDim2.new(0,430,0,65)
)

BrainrotDistanceText = BrainrotDistanceValue

local BrainrotMarkerToggle

BrainrotMarkerToggle = MakeToggle(
	BrainrotPage,
	"Hiện chấm đỏ chỉ hướng",
	UDim2.new(0,15,0,240),
	function(enabled)
		AnomalyMarkerEnabled = enabled
	end,
	false
)

local BrainrotInfo = Label(
	BrainrotPage,
	"Chấm đỏ sẽ chỉ hướng tới Brainrot. Không dịch chuyển nhân vật.",
	11,
	UDim2.new(0,18,0,292),
	Enum.Font.Gotham,
	C.GRAY
)

BrainrotInfo.Size =
	UDim2.new(0,420,0,35)

--==================================================
-- BRAINROT MARKER
--==================================================

local BrainrotMarkerOutline = Instance.new("Frame")
BrainrotMarkerOutline.Name = "BrainrotMarkerOutline"
BrainrotMarkerOutline.Size = UDim2.fromOffset(18,18)
BrainrotMarkerOutline.AnchorPoint = Vector2.new(0.5,0.5)
BrainrotMarkerOutline.BackgroundColor3 =
	Color3.fromRGB(0,0,0)
BrainrotMarkerOutline.BorderSizePixel = 0
BrainrotMarkerOutline.Visible = false
BrainrotMarkerOutline.ZIndex = 300
BrainrotMarkerOutline.Parent = GUI

Corner(BrainrotMarkerOutline,9)

local BrainrotMarker = Instance.new("Frame")
BrainrotMarker.Name = "BrainrotRedDot"
BrainrotMarker.Size = UDim2.fromOffset(12,12)
BrainrotMarker.Position = UDim2.fromOffset(3,3)
BrainrotMarker.BackgroundColor3 =
	Color3.fromRGB(255,0,0)
BrainrotMarker.BorderSizePixel = 0
BrainrotMarker.ZIndex = 301
BrainrotMarker.Parent = BrainrotMarkerOutline

Corner(BrainrotMarker,6)

local BrainrotDistanceLabel = Instance.new("TextLabel")
BrainrotDistanceLabel.Name = "BrainrotDistance"
BrainrotDistanceLabel.Size = UDim2.fromOffset(150,25)
BrainrotDistanceLabel.AnchorPoint = Vector2.new(0.5,0)
BrainrotDistanceLabel.BackgroundTransparency = 1
BrainrotDistanceLabel.Text = ""
BrainrotDistanceLabel.TextColor3 = C.WHITE
BrainrotDistanceLabel.TextStrokeColor3 = Color3.fromRGB(0,0,0)
BrainrotDistanceLabel.TextStrokeTransparency = 0
BrainrotDistanceLabel.Font = Enum.Font.GothamBold
BrainrotDistanceLabel.TextSize = 12
BrainrotDistanceLabel.Visible = false
BrainrotDistanceLabel.ZIndex = 302
BrainrotDistanceLabel.Parent = GUI

--==================================================
-- PLAYER
--==================================================

local PlayerPage = PageFrames[5]

local ImmortalToggle
local AntiRagdollToggle
local AutoSitToggle

ImmortalToggle = MakeToggle(
	PlayerPage,
	"Bất tử",
	UDim2.new(0,15,0,15),
	function(enabled)
		Immortal = enabled
	end,
	true
)

AntiRagdollToggle = MakeToggle(
	PlayerPage,
	"Chống ngã",
	UDim2.new(0,15,0,65),
	function(enabled)
		AntiRagdoll = enabled
	end,
	true
)

AutoSitToggle = MakeToggle(
	PlayerPage,
	"Tự động lên xe",
	UDim2.new(0,15,0,115),
	function(enabled)
		AutoSit = enabled
	end,
	false
)

--==================================================
-- CINEMATIC PAGE  (MINI VEHICLE SCANNER - TABLE REFACTOR)
--==================================================

local CinematicPage = PageFrames[6]

-- All scanner state & functions live inside this single table
-- to stay well under Luau's 200 local limit.
local VS = {}

-- Independent ScreenGui for Tháo Áo (Vehicle Scanner) so it is not affected by main HUB minimize/close
local ScannerGUI = Instance.new("ScreenGui")
ScannerGUI.Name = "DDS_VehicleScanner"
ScannerGUI.ResetOnSpawn = false
ScannerGUI.IgnoreGuiInset = true
ScannerGUI.DisplayOrder = 999998
ScannerGUI.ZIndexBehavior = Enum.ZIndexBehavior.Global
ScannerGUI.Parent = PlayerGui

VS.BLACK = Color3.fromRGB(8, 8, 8)
VS.DARK = Color3.fromRGB(14, 14, 14)
VS.CARD = Color3.fromRGB(22, 22, 22)
VS.GOLD = Color3.fromRGB(255, 190, 35)
VS.GOLD_BRIGHT = Color3.fromRGB(255, 215, 75)
VS.WHITE = Color3.fromRGB(240, 240, 240)
VS.GRAY = Color3.fromRGB(145, 145, 145)
VS.RED = Color3.fromRGB(220, 65, 65)

VS.Categories = {"BODY", "PAINT", "LIVERY", "LIGHTS", "CHASSIS", "OTHER"}
VS.SelectedCategory = "BODY"
VS.CategoryButtons = {}
VS.Vehicles = {}
VS.SelectedVehicle = nil
VS.SelectedPlayer = nil
VS.SelectedPart = nil
VS.SelectedGroup = nil
VS.Parts = {}
VS.PartIndex = 0
VS.Original = {}
VS.HiddenObjects = {}
VS.CurrentMarker = nil
VS.MarkerFolder = nil
VS.HiddenRecords = {}
VS.FloatingDragging = false
VS.FloatingDragStart = nil
VS.FloatingStartPosition = nil
VS.FloatingMoved = false
VS.Dragging = false
VS.DragStart = nil
VS.StartPosition = nil

function VS.Corner(obj, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = obj
	return c
end

function VS.Stroke(obj, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	s.Parent = obj
	return s
end

function VS.MakeButton(parent, text, size, position)
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = position
	b.BackgroundColor3 = VS.CARD
	b.BorderSizePixel = 0
	b.Text = text
	b.TextColor3 = VS.WHITE
	b.TextSize = 9
	b.Font = Enum.Font.GothamBold
	b.AutoButtonColor = false
	b.Parent = parent
	VS.Corner(b, 7)
	VS.Stroke(b, Color3.fromRGB(45, 45, 45), 1)
	return b
end

-- Main panel
VS.Main = Instance.new("Frame")
VS.Main.Name = "ScannerPanel"
VS.Main.Size = UDim2.fromOffset(286, 322)
VS.Main.Position = UDim2.new(0.5, -143, 0.5, -161)
VS.Main.BackgroundColor3 = VS.BLACK
VS.Main.BorderSizePixel = 0
VS.Main.Parent = ScannerGUI
VS.Main.Visible = false
VS.Corner(VS.Main, 12)
VS.Stroke(VS.Main, VS.GOLD, 1.4)

-- Header
VS.Header = Instance.new("Frame")
VS.Header.Size = UDim2.new(1, 0, 0, 36)
VS.Header.BackgroundColor3 = VS.DARK
VS.Header.BorderSizePixel = 0
VS.Header.Parent = VS.Main
VS.Corner(VS.Header, 12)

VS.HeaderBottom = Instance.new("Frame")
VS.HeaderBottom.Size = UDim2.new(1, 0, 0, 10)
VS.HeaderBottom.Position = UDim2.new(0, 0, 1, -10)
VS.HeaderBottom.BackgroundColor3 = VS.DARK
VS.HeaderBottom.BorderSizePixel = 0
VS.HeaderBottom.Parent = VS.Header

VS.Title = Instance.new("TextLabel")
VS.Title.Size = UDim2.new(1, -82, 0, 28)
VS.Title.Position = UDim2.fromOffset(12, 4)
VS.Title.BackgroundTransparency = 1
VS.Title.Text = "🚗  QUẢN LÝ DÀN ÁO"
VS.Title.TextColor3 = VS.GOLD
VS.Title.Font = Enum.Font.GothamBold
VS.Title.TextSize = 12
VS.Title.TextXAlignment = Enum.TextXAlignment.Left
VS.Title.Parent = VS.Header

VS.Minimize = VS.MakeButton(VS.Header, "−", UDim2.fromOffset(27, 25), UDim2.new(1, -66, 0, 5))
VS.Minimize.TextColor3 = VS.GOLD
VS.Minimize.TextSize = 15

VS.CloseBtn = VS.MakeButton(VS.Header, "×", UDim2.fromOffset(27, 25), UDim2.new(1, -34, 0, 5))
VS.CloseBtn.TextColor3 = VS.RED
VS.CloseBtn.TextSize = 15

VS.ScanButton = VS.MakeButton(VS.Main, "🔍  QUÉT XE NGƯỜI CHƠI", UDim2.new(1, -16, 0, 27), UDim2.fromOffset(8, 43))
VS.ScanButton.BackgroundColor3 = Color3.fromRGB(37, 31, 18)
VS.ScanButton.TextColor3 = VS.GOLD
VS.Stroke(VS.ScanButton, VS.GOLD, 1)

VS.Info = Instance.new("TextLabel")
VS.Info.Size = UDim2.new(1, -16, 0, 34)
VS.Info.Position = UDim2.fromOffset(8, 75)
VS.Info.BackgroundColor3 = VS.CARD
VS.Info.BorderSizePixel = 0
VS.Info.Text = "Xe: Chưa chọn\nPart: Chưa chọn"
VS.Info.TextColor3 = VS.WHITE
VS.Info.TextSize = 8
VS.Info.Font = Enum.Font.Gotham
VS.Info.TextXAlignment = Enum.TextXAlignment.Left
VS.Info.TextYAlignment = Enum.TextYAlignment.Center
VS.Info.Parent = VS.Main
VS.Corner(VS.Info, 7)

-- Tabs
VS.TabFrame = Instance.new("Frame")
VS.TabFrame.Size = UDim2.new(1, -16, 0, 21)
VS.TabFrame.Position = UDim2.fromOffset(8, 114)
VS.TabFrame.BackgroundTransparency = 1
VS.TabFrame.Parent = VS.Main

VS.TabLayout = Instance.new("UIListLayout")
VS.TabLayout.FillDirection = Enum.FillDirection.Horizontal
VS.TabLayout.Padding = UDim.new(0, 3)
VS.TabLayout.Parent = VS.TabFrame

VS.Widths = {42, 42, 46, 42, 50, 38}

for i, category in ipairs(VS.Categories) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(VS.Widths[i], 21)
	b.BackgroundColor3 = VS.CARD
	b.BorderSizePixel = 0
	b.Text = category
	b.TextColor3 = VS.GRAY
	b.TextSize = 7
	b.Font = Enum.Font.GothamBold
	b.AutoButtonColor = false
	b.Parent = VS.TabFrame
	VS.Corner(b, 5)
	local s = VS.Stroke(b, VS.GOLD, 1)
	s.Transparency = 1
	VS.CategoryButtons[category] = {Button = b, Stroke = s}
end

-- List
VS.List = Instance.new("ScrollingFrame")
VS.List.Size = UDim2.new(1, -16, 0, 73)
VS.List.Position = UDim2.fromOffset(8, 140)
VS.List.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
VS.List.BorderSizePixel = 0
VS.List.ScrollBarThickness = 3
VS.List.ScrollBarImageColor3 = VS.GOLD
VS.List.CanvasSize = UDim2.new()
VS.List.Parent = VS.Main
VS.Corner(VS.List, 7)
VS.Stroke(VS.List, Color3.fromRGB(38, 38, 38), 1)

VS.Layout = Instance.new("UIListLayout")
VS.Layout.Padding = UDim.new(0, 3)
VS.Layout.Parent = VS.List

VS.Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	VS.List.CanvasSize = UDim2.fromOffset(0, VS.Layout.AbsoluteContentSize.Y + 6)
end)

-- Core functions
function VS.ClearList()
	for _, child in ipairs(VS.List:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
end

function VS.IsValidPartName(obj)
	if not obj then return false end
	local name = tostring(obj.Name)
	local clean = name:gsub("%s+", "")
	if clean == "" or #clean <= 1 then return false end
	local upper = clean:upper()
	local shortNames = {LN=true, XY=true, YZ=true, ZX=true, XX=true, YY=true, ZZ=true}
	if shortNames[upper] then return false end
	return true
end

function VS.AddItem(text, callback, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -6, 0, 21)
	b.BackgroundColor3 = color or VS.CARD
	b.BorderSizePixel = 0
	b.Text = text
	b.TextColor3 = VS.WHITE
	b.TextSize = 8
	b.Font = Enum.Font.Gotham
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.AutoButtonColor = false
	b.Parent = VS.List
	VS.Corner(b, 5)
	b.Activated:Connect(callback)
	return b
end

function VS.GetCategory(obj)
	local name = obj.Name:lower()
	if name:find("kaca",1,true) or name:find("mica",1,true) or name:find("windshield",1,true)
		or name:find("windscreen",1,true) or name:find("visor",1,true) or name:find("screen",1,true)
		or name:find("fairing",1,true) or name:find("body",1,true) or name:find("cover",1,true)
		or name:find("fender",1,true) or name:find("panel",1,true) then
		return "BODY"
	end
	if name:find("paint",1,true) then return "PAINT" end
	if name:find("livery",1,true) or name:find("decal",1,true) or name:find("sticker",1,true)
		or name:find("vinyl",1,true) or name:find("wrap",1,true) then
		return "LIVERY"
	end
	if name:find("light",1,true) or name:find("lamp",1,true) or name:find("headlight",1,true)
		or name:find("taillight",1,true) or name:find("signal",1,true) or name:find("indicator",1,true) then
		return "LIGHTS"
	end
	if name:find("chassis",1,true) or name:find("frame",1,true) or name:find("swingarm",1,true)
		or name:find("fork",1,true) or name:find("suspension",1,true) then
		return "CHASSIS"
	end
	return "OTHER"
end

function VS.GetPartPriority(obj)
	if not obj then return 999 end
	local name = obj.Name:lower()
	if name == "kaca" then return 1 end
	if name == "mica" then return 2 end
	if name:find("kaca",1,true) then return 3 end
	if name:find("mica",1,true) then return 4 end
	if name:find("windshield",1,true) then return 5 end
	if name:find("windscreen",1,true) then return 6 end
	if name:find("visor",1,true) then return 7 end
	return 100
end

function VS.GetBasePart(obj)
	if not obj then return nil end
	if obj:IsA("BasePart") then return obj end
	if obj:IsA("Model") then
		if obj.PrimaryPart and obj.PrimaryPart.Parent then return obj.PrimaryPart end
		for _, child in ipairs(obj:GetDescendants()) do
			if child:IsA("BasePart") then return child end
		end
	end
	if obj:IsA("Decal") or obj:IsA("Texture") then
		return obj:FindFirstAncestorWhichIsA("BasePart")
	end
	return nil
end

function VS.EnsureMarkerFolder()
	if VS.MarkerFolder and VS.MarkerFolder.Parent then return VS.MarkerFolder end
	VS.MarkerFolder = Instance.new("Folder")
	VS.MarkerFolder.Name = "VehicleScannerMarkers"
	VS.MarkerFolder.Parent = workspace
	return VS.MarkerFolder
end

function VS.ClearMarker()
	if VS.CurrentMarker then
		pcall(function() VS.CurrentMarker:Destroy() end)
		VS.CurrentMarker = nil
	end
end

function VS.CreateFallbackMarker(basePart)
	if not basePart or not basePart.Parent then return nil end
	local folder = VS.EnsureMarkerFolder()
	local box = Instance.new("BoxHandleAdornment")
	box.Name = "VehiclePartFallback"
	box.Adornee = basePart
	box.AlwaysOnTop = true
	box.ZIndex = 10
	box.Size = basePart.Size
	box.Color3 = VS.GOLD
	box.Transparency = 0.25
	box.Parent = folder
	return box
end

function VS.MarkSelected(part)
	VS.ClearMarker()
	if not part or not part.Parent then return end
	local adornee = VS.GetBasePart(part)
	if not adornee then return end
	local success, highlight = pcall(function()
		local h = Instance.new("Highlight")
		h.Name = "VehiclePartMarker"
		h.Adornee = adornee
		h.FillColor = VS.GOLD
		h.OutlineColor = VS.GOLD_BRIGHT
		h.FillTransparency = 0.18
		h.OutlineTransparency = 0
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.Parent = VS.EnsureMarkerFolder()
		return h
	end)
	if success and highlight and highlight.Adornee then
		VS.CurrentMarker = highlight
		return
	end
	VS.CurrentMarker = VS.CreateFallbackMarker(adornee)
end

function VS.GetVehicleFromSeat(seat)
	if not seat then return nil end
	local model = seat:FindFirstAncestorOfClass("Model")
	if not model then return nil end
	local current = model
	while current.Parent do
		local parent = current.Parent:FindFirstAncestorOfClass("Model")
		if not parent then break end
		local containsSeat = false
		for _, obj in ipairs(parent:GetDescendants()) do
			if obj:IsA("VehicleSeat") or obj:IsA("Seat") then
				containsSeat = true
				break
			end
		end
		if containsSeat then
			current = parent
		else
			break
		end
	end
	return current
end

function VS.MakeRelativePath(root, object)
	if not root or not object then return nil end
	local path = {}
	local current = object
	while current and current ~= root do
		local parent = current.Parent
		if not parent then return nil end
		local sameIndex = 0
		for _, child in ipairs(parent:GetChildren()) do
			if child.Name == current.Name and child.ClassName == current.ClassName then
				sameIndex += 1
				if child == current then break end
			end
		end
		if sameIndex == 0 then return nil end
		table.insert(path, 1, {Name = current.Name, ClassName = current.ClassName, Index = sameIndex})
		current = parent
	end
	if current ~= root then return nil end
	return path
end

function VS.MakePathKey(path)
	if not path then return "" end
	local result = {}
	for _, node in ipairs(path) do
		table.insert(result, node.ClassName .. "|" .. node.Name .. "|" .. tostring(node.Index))
	end
	return table.concat(result, "/")
end

function VS.ResolveRelativePath(root, path)
	if not root or not path then return nil end
	local current = root
	for _, node in ipairs(path) do
		local count = 0
		local found = nil
		for _, child in ipairs(current:GetChildren()) do
			if child.Name == node.Name and child.ClassName == node.ClassName then
				count += 1
				if count == node.Index then
					found = child
					break
				end
			end
		end
		if not found then return nil end
		current = found
	end
	return current
end

function VS.RememberHiddenObject(obj)
	if not VS.SelectedVehicle or not obj then return end
	if not obj:IsDescendantOf(VS.SelectedVehicle) then return end
	local path = VS.MakeRelativePath(VS.SelectedVehicle, obj)
	if not path then return end
	local key = VS.MakePathKey(path)
	for _, record in ipairs(VS.HiddenRecords) do
		if record.Vehicle == VS.SelectedVehicle and record.Key == key then return end
	end
	local originalValue
	if obj:IsA("BasePart") then
		originalValue = obj.LocalTransparencyModifier
	elseif obj:IsA("Decal") or obj:IsA("Texture") then
		originalValue = obj.Transparency
	end
	if originalValue == nil then return end
	table.insert(VS.HiddenRecords, {
		Vehicle = VS.SelectedVehicle,
		Path = path,
		Key = key,
		ClassName = obj.ClassName,
		Name = obj.Name,
		Original = originalValue
	})
end

function VS.EnforceHiddenObjects()
	for _, record in ipairs(VS.HiddenRecords) do
		local vehicle = record.Vehicle
		if vehicle and vehicle.Parent then
			local obj = VS.ResolveRelativePath(vehicle, record.Path)
			if obj and obj.ClassName == record.ClassName then
				if obj:IsA("BasePart") then
					obj.LocalTransparencyModifier = 1
					VS.HiddenObjects[obj] = true
				elseif obj:IsA("Decal") or obj:IsA("Texture") then
					obj.Transparency = 1
					VS.HiddenObjects[obj] = true
				end
			end
		end
	end
end

function VS.RestoreObject(obj)
	if not obj then return end
	local oldValue = VS.Original[obj]
	if oldValue == nil then return end
	if obj:IsA("BasePart") then
		obj.LocalTransparencyModifier = oldValue
	elseif obj:IsA("Decal") or obj:IsA("Texture") then
		obj.Transparency = oldValue
	end
	VS.Original[obj] = nil
	VS.HiddenObjects[obj] = nil
end

function VS.RestorePersistentObjects()
	for i = #VS.HiddenRecords, 1, -1 do
		local record = VS.HiddenRecords[i]
		local vehicle = record.Vehicle
		local obj
		if vehicle and vehicle.Parent then
			obj = VS.ResolveRelativePath(vehicle, record.Path)
		end
		if obj then
			if obj:IsA("BasePart") then
				obj.LocalTransparencyModifier = record.Original
			elseif obj:IsA("Decal") or obj:IsA("Texture") then
				obj.Transparency = record.Original
			end
			VS.Original[obj] = nil
			VS.HiddenObjects[obj] = nil
		end
		table.remove(VS.HiddenRecords, i)
	end
end

function VS.HideObject(obj)
	if not obj or not obj.Parent then return end
	VS.RememberHiddenObject(obj)
	if obj:IsA("BasePart") then
		if VS.Original[obj] == nil then
			VS.Original[obj] = obj.LocalTransparencyModifier
		end
		obj.LocalTransparencyModifier = 1
	elseif obj:IsA("Decal") or obj:IsA("Texture") then
		if VS.Original[obj] == nil then
			VS.Original[obj] = obj.Transparency
		end
		obj.Transparency = 1
	else
		return
	end
	VS.HiddenObjects[obj] = true
end

function VS.RemovePartFromList(obj)
	for i = #VS.Parts, 1, -1 do
		if VS.Parts[i] == obj then
			table.remove(VS.Parts, i)
			if i < VS.PartIndex then VS.PartIndex -= 1 end
		end
	end
	if VS.PartIndex < 0 then VS.PartIndex = 0 end
end

function VS.RemoveGroupFromList(group)
	for i = #VS.Parts, 1, -1 do
		local obj = VS.Parts[i]
		if obj == group or obj:IsDescendantOf(group) then
			table.remove(VS.Parts, i)
			if i < VS.PartIndex then VS.PartIndex -= 1 end
		end
	end
	if VS.PartIndex < 0 then VS.PartIndex = 0 end
end

function VS.RenderCategory(keepIndex)
	VS.ClearList()
	VS.ClearMarker()
	VS.SelectedPart = nil
	VS.SelectedGroup = nil
	if keepIndex == nil then
		VS.PartIndex = 0
	else
		VS.PartIndex = keepIndex
	end

	for category, data in pairs(VS.CategoryButtons) do
		local active = category == VS.SelectedCategory
		data.Button.BackgroundColor3 = active and Color3.fromRGB(52, 40, 18) or VS.CARD
		data.Button.TextColor3 = active and VS.GOLD or VS.GRAY
		data.Stroke.Transparency = active and 0 or 1
	end

	if not VS.SelectedVehicle then
		VS.Info.Text = "Xe: Chưa chọn\nPart: Chưa chọn"
		return
	end

	local filtered = {}
	for _, part in ipairs(VS.Parts) do
		if part and part.Parent and VS.IsValidPartName(part) and VS.GetCategory(part) == VS.SelectedCategory then
			table.insert(filtered, part)
		end
	end

	if VS.SelectedCategory == "BODY" then
		table.sort(filtered, function(a, b)
			local pa = VS.GetPartPriority(a)
			local pb = VS.GetPartPriority(b)
			if pa ~= pb then return pa < pb end
			return a.Name:lower() < b.Name:lower()
		end)
	end

	if #filtered == 0 then
		VS.PartIndex = 0
		VS.Info.Text = "Xe: " .. VS.SelectedPlayer.Name .. "\n" .. VS.SelectedCategory .. ": Không có Part"
		VS.AddItem("  Không có Part trong danh mục này", function() end, VS.CARD)
		return
	end

	if VS.PartIndex > #filtered then VS.PartIndex = #filtered end

	for index, part in ipairs(filtered) do
		local itemColor = VS.CARD
		if VS.SelectedCategory == "BODY" then itemColor = Color3.fromRGB(40, 34, 22)
		elseif VS.SelectedCategory == "PAINT" then itemColor = Color3.fromRGB(42, 37, 24)
		elseif VS.SelectedCategory == "LIVERY" then itemColor = Color3.fromRGB(38, 34, 42)
		elseif VS.SelectedCategory == "LIGHTS" then itemColor = Color3.fromRGB(45, 40, 24)
		elseif VS.SelectedCategory == "CHASSIS" then itemColor = Color3.fromRGB(31, 34, 38)
		end

		VS.AddItem("  " .. tostring(part.Name), function()
			if not part.Parent then
				VS.RemovePartFromList(part)
				VS.RenderCategory(VS.PartIndex)
				return
			end
			VS.SelectedPart = part
			VS.SelectedGroup = nil
			local parent = part.Parent
			while parent and parent ~= VS.SelectedVehicle do
				if parent:IsA("Model") then
					VS.SelectedGroup = parent
					break
				end
				parent = parent.Parent
			end
			VS.PartIndex = index
			VS.MarkSelected(VS.SelectedPart)
			VS.Info.Text = "Xe: " .. VS.SelectedPlayer.Name .. "\n" ..
				VS.SelectedCategory .. " | " .. index .. "/" .. #filtered .. " | " .. VS.SelectedPart.Name
		end, itemColor)
	end

	if keepIndex ~= nil and #filtered > 0 then
		local newIndex = math.clamp(VS.PartIndex, 1, #filtered)
		local newPart = filtered[newIndex]
		VS.PartIndex = newIndex
		VS.SelectedPart = newPart
		VS.SelectedGroup = nil
		local parent = newPart.Parent
		while parent and parent ~= VS.SelectedVehicle do
			if parent:IsA("Model") then
				VS.SelectedGroup = parent
				break
			end
			parent = parent.Parent
		end
		VS.MarkSelected(VS.SelectedPart)
		VS.Info.Text = "Xe: " .. VS.SelectedPlayer.Name .. "\n" ..
			VS.SelectedCategory .. " | " .. newIndex .. "/" .. #filtered .. " | " .. VS.SelectedPart.Name
	else
		VS.Info.Text = "Xe: " .. VS.SelectedPlayer.Name .. "\n" ..
			VS.SelectedCategory .. " | " .. #filtered .. " Part"
	end
end

for category, data in pairs(VS.CategoryButtons) do
	data.Button.Activated:Connect(function()
		VS.SelectedCategory = category
		VS.RenderCategory()
	end)
end

function VS.ScanParts()
	VS.Parts = {}
	VS.PartIndex = 0
	VS.ClearMarker()
	if not VS.SelectedVehicle then return end
	for _, obj in ipairs(VS.SelectedVehicle:GetDescendants()) do
		if obj:IsA("BasePart") or obj:IsA("Decal") or obj:IsA("Texture") then
			table.insert(VS.Parts, obj)
		end
	end
	VS.SelectedCategory = "BODY"
	VS.RenderCategory()
end

function VS.ScanVehicles()
	VS.ClearList()
	VS.ClearMarker()
	VS.Vehicles = {}
	VS.SelectedVehicle = nil
	VS.SelectedPlayer = nil
	VS.SelectedPart = nil
	VS.SelectedGroup = nil
	VS.Parts = {}
	VS.PartIndex = 0

	local found = {}
	local seatCount = 0

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("VehicleSeat") or obj:IsA("Seat") then
			seatCount += 1
			local occupant = obj.Occupant
			if occupant then
				local character = occupant.Parent
				local player = Players:GetPlayerFromCharacter(character)
				if player then
					local vehicle = VS.GetVehicleFromSeat(obj)
					if vehicle and vehicle.Parent and not found[vehicle] then
						found[vehicle] = true
						table.insert(VS.Vehicles, {model = vehicle, player = player})
					end
				end
			end
		end
	end

	if #VS.Vehicles == 0 then
		VS.Info.Text = "Xe: Không tìm thấy\nSeat đã quét: " .. tostring(seatCount)
		VS.AddItem("  Không tìm thấy xe đang có người lái", function() end, VS.CARD)
		return
	end

	for _, data in ipairs(VS.Vehicles) do
		local count = 0
		for _, obj in ipairs(data.model:GetDescendants()) do
			if obj:IsA("BasePart") then count += 1 end
		end
		VS.AddItem("🚗 " .. data.player.Name .. " | " .. data.model.Name .. " [" .. count .. "]", function()
			if not data.model or not data.model.Parent then
				VS.Info.Text = "Xe không còn tồn tại!"
				return
			end
			VS.SelectedVehicle = data.model
			VS.SelectedPlayer = data.player
			VS.SelectedPart = nil
			VS.SelectedGroup = nil
			VS.ScanParts()
		end, Color3.fromRGB(43, 35, 19))
	end

	VS.Info.Text = "Tìm thấy " .. #VS.Vehicles .. " xe có người lái"
end

function VS.SelectIndex(index)
	if not VS.SelectedVehicle then return end

	local filtered = {}
	for i = #VS.Parts, 1, -1 do
		if not VS.Parts[i] or not VS.Parts[i].Parent then
			table.remove(VS.Parts, i)
		end
	end

	for _, part in ipairs(VS.Parts) do
		if part and part.Parent and VS.IsValidPartName(part) and VS.GetCategory(part) == VS.SelectedCategory then
			table.insert(filtered, part)
		end
	end

	if VS.SelectedCategory == "BODY" then
		table.sort(filtered, function(a, b)
			local pa = VS.GetPartPriority(a)
			local pb = VS.GetPartPriority(b)
			if pa ~= pb then return pa < pb end
			return a.Name:lower() < b.Name:lower()
		end)
	end

	if #filtered == 0 then
		VS.SelectedPart = nil
		VS.SelectedGroup = nil
		VS.PartIndex = 0
		VS.ClearMarker()
		VS.Info.Text = "Không còn Part"
		VS.RenderCategory()
		return
	end

	VS.PartIndex = ((index - 1) % #filtered) + 1
	local part = filtered[VS.PartIndex]
	if not part or not part.Parent then
		VS.RenderCategory()
		return
	end

	VS.SelectedPart = part
	VS.SelectedGroup = nil
	local parent = part.Parent
	while parent and parent ~= VS.SelectedVehicle do
		if parent:IsA("Model") then
			VS.SelectedGroup = parent
			break
		end
		parent = parent.Parent
	end

	VS.MarkSelected(VS.SelectedPart)
	VS.Info.Text = "Xe: " .. VS.SelectedPlayer.Name .. "\n" ..
		VS.SelectedCategory .. " | " .. VS.PartIndex .. "/" .. #filtered .. " | " .. VS.SelectedPart.Name
end

-- Action buttons
VS.HidePart = VS.MakeButton(VS.Main, "THÁO PART", UDim2.fromOffset(132, 24), UDim2.fromOffset(8, 221))
VS.HidePart.TextColor3 = VS.GOLD

VS.HideGroup = VS.MakeButton(VS.Main, "THÁO CẢ CỤM", UDim2.fromOffset(132, 24), UDim2.fromOffset(146, 221))
VS.HideGroup.TextColor3 = VS.GOLD

VS.HidePart.Activated:Connect(function()
	if not VS.SelectedPart then
		VS.Info.Text = "Chưa chọn Part!"
		return
	end
	local oldIndex = VS.PartIndex
	local target = VS.SelectedPart
	VS.HideObject(target)
	VS.RemovePartFromList(target)
	VS.SelectedPart = nil
	VS.SelectedGroup = nil
	VS.ClearMarker()
	VS.RenderCategory(oldIndex)
end)

VS.HideGroup.Activated:Connect(function()
	if not VS.SelectedGroup then
		VS.Info.Text = "Không tìm thấy cụm!"
		return
	end
	local oldIndex = VS.PartIndex
	local group = VS.SelectedGroup
	for _, obj in ipairs(group:GetDescendants()) do
		if obj:IsA("BasePart") or obj:IsA("Decal") or obj:IsA("Texture") then
			VS.HideObject(obj)
		end
	end
	VS.RemoveGroupFromList(group)
	VS.SelectedPart = nil
	VS.SelectedGroup = nil
	VS.ClearMarker()
	VS.RenderCategory(oldIndex)
end)

VS.Previous = VS.MakeButton(VS.Main, "‹  MẢNH", UDim2.fromOffset(85, 23), UDim2.fromOffset(8, 250))
VS.Previous.TextColor3 = VS.GOLD

VS.NextPart = VS.MakeButton(VS.Main, "MẢNH  ›", UDim2.fromOffset(85, 23), UDim2.fromOffset(99, 250))
VS.NextPart.TextColor3 = VS.GOLD

VS.Deselect = VS.MakeButton(VS.Main, "BỎ CHỌN", UDim2.fromOffset(85, 23), UDim2.fromOffset(190, 250))

VS.Restore = VS.MakeButton(VS.Main, "KHÔI PHỤC", UDim2.fromOffset(132, 23), UDim2.fromOffset(146, 279))
VS.Restore.TextColor3 = VS.RED

VS.Previous.Activated:Connect(function() VS.SelectIndex(VS.PartIndex - 1) end)
VS.NextPart.Activated:Connect(function() VS.SelectIndex(VS.PartIndex + 1) end)

VS.Deselect.Activated:Connect(function()
	VS.SelectedPart = nil
	VS.SelectedGroup = nil
	VS.PartIndex = 0
	VS.ClearMarker()
	VS.Info.Text = "Đã bỏ chọn Part"
end)

VS.Restore.Activated:Connect(function()
	for obj in pairs(VS.HiddenObjects) do
		VS.RestoreObject(obj)
	end
	VS.RestorePersistentObjects()
	if VS.SelectedVehicle and VS.SelectedVehicle.Parent then
		VS.ScanParts()
	else
		VS.Info.Text = "Đã khôi phục toàn bộ!"
	end
end)

VS.ScanButton.Activated:Connect(VS.ScanVehicles)

-- Persistent hide loop (independent of main HUB)
task.spawn(function()
	while ScannerGUI and ScannerGUI.Parent do
		task.wait(0.1)
		pcall(function() VS.EnforceHiddenObjects() end)
	end
end)

-- Floating button
VS.Floating = Instance.new("TextButton")
VS.Floating.Name = "FloatingVehicleButton"
VS.Floating.Size = UDim2.fromOffset(66, 66)
VS.Floating.Position = UDim2.new(1, -88, 1, -130)
VS.Floating.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
VS.Floating.BorderSizePixel = 0
VS.Floating.Text = "🚗"
VS.Floating.TextSize = 37
VS.Floating.TextColor3 = VS.GOLD
VS.Floating.Font = Enum.Font.GothamBold
VS.Floating.AutoButtonColor = false
VS.Floating.ZIndex = 20
VS.Floating.Parent = ScannerGUI
VS.Corner(VS.Floating, 23)
VS.Stroke(VS.Floating, VS.GOLD, 2)
VS.Floating.Visible = false -- mặc định ẩn, chỉ hiện khi bật công tắc trong Cinematic

VS.Inner = Instance.new("Frame")
VS.Inner.Size = UDim2.new(1, -8, 1, -8)
VS.Inner.Position = UDim2.fromOffset(4, 4)
VS.Inner.BackgroundColor3 = Color3.fromRGB(28, 23, 13)
VS.Inner.BackgroundTransparency = 0.25
VS.Inner.BorderSizePixel = 0
VS.Inner.Active = false
VS.Inner.Selectable = false
VS.Inner.ZIndex = 19
VS.Inner.Parent = VS.Floating
VS.Corner(VS.Inner, 20)
VS.Floating.Text = "🚗"

VS.Floating.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		VS.FloatingDragging = true
		VS.FloatingMoved = false
		VS.FloatingDragStart = input.Position
		VS.FloatingStartPosition = VS.Floating.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				VS.FloatingDragging = false
			end
		end)
	end
end)

UIS.InputChanged:Connect(function(input)
	if not VS.FloatingDragging then return end
	if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
	local delta = input.Position - VS.FloatingDragStart
	if delta.Magnitude > 7 then VS.FloatingMoved = true end
	VS.Floating.Position = UDim2.new(
		VS.FloatingStartPosition.X.Scale,
		VS.FloatingStartPosition.X.Offset + delta.X,
		VS.FloatingStartPosition.Y.Scale,
		VS.FloatingStartPosition.Y.Offset + delta.Y
	)
end)

VS.Floating.Activated:Connect(function()
	if VS.FloatingMoved then return end
	VS.Main.Visible = not VS.Main.Visible
end)

VS.Minimize.Activated:Connect(function()
	VS.Main.Visible = false
end)

VS.CloseBtn.Activated:Connect(function()
	VS.ClearMarker()
	for obj in pairs(VS.HiddenObjects) do
		VS.RestoreObject(obj)
	end
	VS.RestorePersistentObjects()
	if VS.MarkerFolder then
		pcall(function() VS.MarkerFolder:Destroy() end)
		VS.MarkerFolder = nil
	end
	VS.Main.Visible = false
end)

VS.Title.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		VS.Dragging = true
		VS.DragStart = input.Position
		VS.StartPosition = VS.Main.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				VS.Dragging = false
			end
		end)
	end
end)

UIS.InputChanged:Connect(function(input)
	if not VS.Dragging then return end
	if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
	local delta = input.Position - VS.DragStart
	VS.Main.Position = UDim2.new(
		VS.StartPosition.X.Scale,
		VS.StartPosition.X.Offset + delta.X,
		VS.StartPosition.Y.Scale,
		VS.StartPosition.Y.Offset + delta.Y
	)
end)

print("MINI VEHICLE SCANNER FINAL BLACK & GOLD LOADED (CINEMATIC - TABLE REFACTOR)")

--==================================================
-- CINEMATIC PAGE UI (thiết kế lại - V2.3)
--==================================================

-- Khung Tháo Áo (compact, không chiếm toàn bộ trang)
local ThaoAoFrame = Instance.new("Frame")
ThaoAoFrame.Name = "ThaoAoFrame"
ThaoAoFrame.BackgroundColor3 = C.CARD
ThaoAoFrame.Size = UDim2.new(0,430,0,155)
ThaoAoFrame.Position = UDim2.new(0,15,0,15)
ThaoAoFrame.Parent = CinematicPage
Corner(ThaoAoFrame,9)
Stroke(ThaoAoFrame,Color3.fromRGB(48,48,48),1)

Label(
	ThaoAoFrame,
	"THÁO ÁO / VEHICLE SCANNER",
	12,
	UDim2.new(0,12,0,8),
	Enum.Font.GothamBold,
	C.GOLD
)

-- Công tắc Hiện nút nổi (chuyển từ Cài đặt sang đây)
local FloatingVehicleToggle = MakeToggle(
	ThaoAoFrame,
	"Hiện nút nổi Tháo Áo 🚗",
	UDim2.new(0,10,0,38),
	function(enabled)
		if VS and VS.Floating then
			VS.Floating.Visible = enabled
		end
	end,
	false
)
-- Điều chỉnh size nút toggle cho vừa khung
FloatingVehicleToggle.Button.Size = UDim2.new(1,-20,0,42)

-- Khung FREE CAM (giữ nguyên khung cũ, đã mở rộng để chứa trí Freecam V2.2)
local FreeCamFrame = Instance.new("Frame")
FreeCamFrame.Name = "FreeCamFrame"
FreeCamFrame.BackgroundColor3 = C.CARD
FreeCamFrame.Size = UDim2.new(0,430,0,175)
FreeCamFrame.Position = UDim2.new(0,15,0,185)
FreeCamFrame.Parent = CinematicPage
Corner(FreeCamFrame,9)
Stroke(FreeCamFrame,Color3.fromRGB(48,48,48),1)

Label(
	FreeCamFrame,
	"FREE CAM",
	12,
	UDim2.new(0,12,0,8),
	Enum.Font.GothamBold,
	C.GOLD
)

-- Công tắc Hiện nút nổi 📷 (Freecam)
-- FC_Float sẽ được gán sau khi khởi tạo Freecam
local FC_Float = nil
local FC_SetFreecam = nil

local FloatingCameraToggle = MakeToggle(
	FreeCamFrame,
	"Hiện nút nổi 📷",
	UDim2.new(0,10,0,38),
	function(enabled)
		if FC_Float then
			FC_Float.Visible = enabled
		end
		if not enabled and FC_SetFreecam then
			pcall(function() FC_SetFreecam(false) end)
		end
	end,
	false
)
FloatingCameraToggle.Button.Size = UDim2.new(1,-20,0,42)

-- Hướng dẫn sử dụng (đúng 3 dòng theo yêu cầu)
local FreeCamGuide = Label(
	FreeCamFrame,
	"• Bật công tắc để hiện nút nổi 📷\n• Bấm nút nổi để bật/tắt Freecam và mở bảng chỉnh.\n• Điều chỉnh camera theo ý muốn.",
	11,
	UDim2.new(0,12,0,90),
	Enum.Font.Gotham,
	C.GRAY
)
FreeCamGuide.Size = UDim2.new(1,-24,0,70)
FreeCamGuide.TextYAlignment = Enum.TextYAlignment.Top
FreeCamGuide.TextWrapped = true

-- Hướng dẫn ngắn gọn: đặt bên trong khung Tháo Áo
local CinematicGuide = Label(
	ThaoAoFrame,
	"• Bật công tắc để hiện nút nổi 🚗 → bấm nút nổi để mở/ẩn bảng Tháo Áo\n• Bảng Tháo Áo độc lập với DDS HUB (ẩn HUB không ảnh hưởng)\n• Quét xe → chọn Part → Tháo Part / Tháo Cụm / Khôi phục",
	11,
	UDim2.new(0,12,0,86),
	Enum.Font.Gotham,
	C.GRAY
)
CinematicGuide.Size = UDim2.new(1,-24,0,60)
CinematicGuide.TextYAlignment = Enum.TextYAlignment.Top
CinematicGuide.TextWrapped = true

--==================================================
-- FREECAM CINEMATIC V2.2  (INTEGRATED INTO FREE CAM FRAME)
-- Independent ScreenGui - does not depend on HUB minimize/close
--==================================================

do
	local FC_Players = game:GetService("Players")
	local FC_UIS = game:GetService("UserInputService")
	local FC_RunService = game:GetService("RunService")

	local FC_Player = FC_Players.LocalPlayer
	local FC_PlayerGui = FC_Player:WaitForChild("PlayerGui")
	local FC_Camera = workspace.CurrentCamera

	local CONFIG = {
		MoveSpeed = 25,
		RotateSpeed = 1.00,
		RollSpeed = 1.00,
		LookSmoothness = 16,
		MoveSmoothness = 9,
		ZoomSmoothness = 8,
		TiltSmoothness = 8,
		MinMoveSpeed = 1,
		MaxMoveSpeed = 150,
		MinRotateSpeed = 0.10,
		MaxRotateSpeed = 5.00,
		MinRollSpeed = 0.10,
		MaxRollSpeed = 5.00,
		MoveStep = 5,
		RotateStep = 0.10,
		RollStep = 0.10,
	}

	local State = {
		PanelOpen = false,
		Enabled = false,
		MoveVector = Vector3.zero,
		RollDirection = 0,
		LookDelta = Vector2.zero,
		SmoothedLook = Vector2.zero,
		SmoothedMove = Vector3.zero,
		SmoothedZoom = 0,
		SmoothedTilt = 0,
		TouchLookActive = false,
		TouchLookInput = nil,
		LastTouchPosition = nil,
		CameraCFrame = nil,
		Yaw = 0,
		Pitch = 0,
		Roll = 0,
		ZoomDirection = 0,
		SavedFieldOfView = nil,
		SavedCameraType = nil,
		SavedCameraSubject = nil,
		SavedCameraCFrame = nil,
		SavedCameraFocus = nil,
	}

	local function getCharacter()
		local character = FC_Player.Character
		if not character then return nil, nil, nil end
		return character, character:FindFirstChildOfClass("Humanoid"), character:FindFirstChild("HumanoidRootPart")
	end

	-- Independent ScreenGui
	local Gui = Instance.new("ScreenGui")
	Gui.Name = "FreecamCinematicStandalone"
	Gui.ResetOnSpawn = false
	Gui.IgnoreGuiInset = true
	Gui.DisplayOrder = 999990
	Gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
	Gui.Parent = FC_PlayerGui

	local function corner(obj, radius)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius or 12)
		c.Parent = obj
		return c
	end

	local function stroke(obj, color, thickness, transparency)
		local s = Instance.new("UIStroke")
		s.Color = color or Color3.fromRGB(65, 65, 75)
		s.Thickness = thickness or 1
		s.Transparency = transparency or 0
		s.Parent = obj
		return s
	end

	local function makeText(parent, text, size, color, font)
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Text = text
		label.TextSize = size or 14
		label.TextColor3 = color or Color3.fromRGB(235,235,240)
		label.Font = font or Enum.Font.Gotham
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Parent = parent
		return label
	end

	local Gold = Color3.fromRGB(255, 190, 45)
	local Dark = Color3.fromRGB(24, 23, 31)
	local ButtonDark = Color3.fromRGB(48, 45, 60)
	local TextColor = Color3.fromRGB(238, 238, 244)
	local Muted = Color3.fromRGB(160, 158, 170)
	local Green = Color3.fromRGB(45, 210, 105)

	-- Floating button (default hidden, controlled by FreeCamFrame toggle)
	local Float = Instance.new("TextButton")
	Float.Name = "FloatingCameraButton"
	Float.Size = UDim2.fromOffset(58, 58)
	Float.Position = UDim2.new(1, -82, 0.5, -29) -- Middle of right edge
	Float.ZIndex = 1000
	Float.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
	Float.Text = "📷"
	Float.TextSize = 27
	Float.Font = Enum.Font.GothamBold
	Float.TextColor3 = TextColor
	Float.AutoButtonColor = true
	Float.Visible = false
	Float.Parent = Gui
	corner(Float, 18)
	stroke(Float, Gold, 2, 0.1)

	-- Expose to outer scope
	FC_Float = Float

	-- Main panel
	local Panel = Instance.new("Frame")
	Panel.Name = "FreecamPanel"
	Panel.Size = UDim2.fromOffset(330, 280)
	Panel.Position = UDim2.new(0.5, -165, 0.5, -140)
	Panel.BackgroundColor3 = Dark
	Panel.Visible = false
	Panel.Parent = Gui
	corner(Panel, 16)
	stroke(Panel, Color3.fromRGB(75, 70, 95), 1.5, 0.1)

	local Header = Instance.new("Frame")
	Header.Size = UDim2.new(1, 0, 0, 44)
	Header.BackgroundColor3 = Color3.fromRGB(38, 35, 48)
	Header.Parent = Panel
	corner(Header, 15)

	local HeaderCover = Instance.new("Frame")
	HeaderCover.Size = UDim2.new(1, 0, 0, 15)
	HeaderCover.Position = UDim2.new(0,0,1,-15)
	HeaderCover.BackgroundColor3 = Header.BackgroundColor3
	HeaderCover.BorderSizePixel = 0
	HeaderCover.Parent = Header

	local Title = makeText(Header, "Freecam Cinematic", 15, TextColor, Enum.Font.GothamBold)
	Title.Position = UDim2.fromOffset(14, 0)
	Title.Size = UDim2.new(1, -55, 1, 0)

	local Close = Instance.new("TextButton")
	Close.Size = UDim2.fromOffset(34, 30)
	Close.Position = UDim2.new(1, -40, 0, 7)
	Close.BackgroundColor3 = ButtonDark
	Close.Text = "×"
	Close.TextSize = 22
	Close.TextColor3 = TextColor
	Close.Font = Enum.Font.GothamBold
	Close.Parent = Header
	corner(Close, 9)

	local Content = Instance.new("Frame")
	Content.BackgroundTransparency = 1
	Content.Position = UDim2.fromOffset(12, 54)
	Content.Size = UDim2.new(1, -24, 1, -64)
	Content.Parent = Panel

	local function makeToggle(y, labelText, initial)
		local button = Instance.new("TextButton")
		button.Size = UDim2.new(1, 0, 0, 38)
		button.Position = UDim2.fromOffset(0, y)
		button.BackgroundColor3 = ButtonDark
		button.Text = ""
		button.Parent = Content
		corner(button, 9)

		local label = makeText(button, labelText, 13, TextColor, Enum.Font.GothamSemibold)
		label.Position = UDim2.fromOffset(12, 0)
		label.Size = UDim2.new(1, -95, 1, 0)

		local status = makeText(button, initial and "ON" or "OFF", 13,
			initial and Green or Muted, Enum.Font.GothamBold)
		status.TextXAlignment = Enum.TextXAlignment.Right
		status.Position = UDim2.new(1, -65, 0, 0)
		status.Size = UDim2.fromOffset(52, 38)

		return button, status
	end

	local FreecamToggle, FreecamStatus = makeToggle(0, "Freecam", false)

	local function makeAdjuster(y, titleText, valueText)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 42)
		row.Position = UDim2.fromOffset(0, y)
		row.BackgroundTransparency = 1
		row.Parent = Content

		local title = makeText(row, titleText, 11, Muted, Enum.Font.Gotham)
		title.Position = UDim2.fromOffset(2, 0)
		title.Size = UDim2.new(1, -115, 1, 0)

		local value = makeText(row, valueText, 12, TextColor, Enum.Font.GothamBold)
		value.TextXAlignment = Enum.TextXAlignment.Right
		value.Position = UDim2.new(1, -112, 0, 0)
		value.Size = UDim2.fromOffset(46, 42)

		local minus = Instance.new("TextButton")
		minus.Size = UDim2.fromOffset(30, 30)
		minus.Position = UDim2.new(1, -62, 0, 6)
		minus.BackgroundColor3 = ButtonDark
		minus.Text = "−"
		minus.TextSize = 18
		minus.TextColor3 = TextColor
		minus.Font = Enum.Font.GothamBold
		minus.Parent = row
		corner(minus, 8)

		local plus = Instance.new("TextButton")
		plus.Size = UDim2.fromOffset(30, 30)
		plus.Position = UDim2.new(1, -30, 0, 6)
		plus.BackgroundColor3 = ButtonDark
		plus.Text = "+"
		plus.TextSize = 18
		plus.TextColor3 = TextColor
		plus.Font = Enum.Font.GothamBold
		plus.Parent = row
		corner(plus, 8)

		return value, minus, plus
	end

	local MoveValue, MoveMinus, MovePlus = makeAdjuster(48, "Tốc độ di chuyển", "25.0")
	local RotateValue, RotateMinus, RotatePlus = makeAdjuster(93, "Tốc độ xoay", "1.00x")
	local RollValue, RollMinus, RollPlus = makeAdjuster(138, "Tốc độ nghiêng", "1.00x")

	local Hint = makeText(Content,
		"Vuốt màn hình để xoay • Dùng cụm nút nổi khi bật Freecam",
		10, Muted, Enum.Font.Gotham)
	Hint.Position = UDim2.fromOffset(2, 184)
	Hint.Size = UDim2.new(1, -4, 0, 24)
	Hint.TextWrapped = true

	-- Touch controls
	local Controls = Instance.new("Frame")
	Controls.Name = "TouchControls"
	Controls.Size = UDim2.fromOffset(330, 202)
	Controls.Position = UDim2.new(1, -344, 1, -216)
	Controls.BackgroundTransparency = 1
	Controls.Visible = false
	Controls.Parent = Gui

	local MovementControls = Instance.new("Frame")
	MovementControls.Name = "MovementControls"
	MovementControls.Size = UDim2.fromOffset(142, 166)
	MovementControls.Position = UDim2.new(0, 14, 1, -180)
	MovementControls.BackgroundTransparency = 1
	MovementControls.Visible = false
	MovementControls.Parent = Gui

	local function makeControlGroup(name, titleText, pos, size, parentFrame)
		local group = Instance.new("Frame")
		group.Name = name
		group.Position = pos
		group.Size = size
		group.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
		group.BackgroundTransparency = 0.08
		group.Parent = parentFrame or Controls
		corner(group, 14)
		stroke(group, Color3.fromRGB(100, 91, 70), 1, 0.25)

		local title = makeText(group, titleText, 9, Gold, Enum.Font.GothamBold)
		title.Position = UDim2.fromOffset(0, 5)
		title.Size = UDim2.new(1, 0, 0, 14)
		title.TextXAlignment = Enum.TextXAlignment.Center
		return group
	end

	local function holdButton(parent, name, text, pos, size, onBegin, onEnd)
		local b = Instance.new("TextButton")
		b.Name = name
		b.Position = pos
		b.Size = size
		b.BackgroundColor3 = Color3.fromRGB(43, 42, 53)
		b.Text = text
		b.TextColor3 = TextColor
		b.TextSize = 17
		b.Font = Enum.Font.GothamBold
		b.AutoButtonColor = true
		b.Parent = parent
		corner(b, 9)
		stroke(b, Color3.fromRGB(115, 108, 130), 1, 0.45)

		b.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1 then
				onBegin()
			end
		end)
		b.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1 then
				onEnd()
			end
		end)
		return b
	end

	local DirectionGroup = makeControlGroup(
		"DirectionGroup", "DI CHUYỂN",
		UDim2.fromOffset(0, 0), UDim2.fromOffset(142, 166), MovementControls
	)

	local moveX, moveZ = 0, 0
	local function refreshMoveVector()
		State.MoveVector = Vector3.new(moveX, State.MoveVector.Y, moveZ)
	end

	holdButton(DirectionGroup, "Forward", "▲", UDim2.fromOffset(49, 23), UDim2.fromOffset(44, 40),
		function() moveZ = -1; refreshMoveVector() end,
		function() moveZ = 0; refreshMoveVector() end)
	holdButton(DirectionGroup, "Backward", "▼", UDim2.fromOffset(49, 113), UDim2.fromOffset(44, 40),
		function() moveZ = 1; refreshMoveVector() end,
		function() moveZ = 0; refreshMoveVector() end)
	holdButton(DirectionGroup, "Left", "◀", UDim2.fromOffset(4, 68), UDim2.fromOffset(40, 40),
		function() moveX = -1; refreshMoveVector() end,
		function() moveX = 0; refreshMoveVector() end)
	holdButton(DirectionGroup, "Right", "▶", UDim2.fromOffset(98, 68), UDim2.fromOffset(40, 40),
		function() moveX = 1; refreshMoveVector() end,
		function() moveX = 0; refreshMoveVector() end)

	local TiltGroup = makeControlGroup(
		"TiltGroup", "NGHIÊNG",
		UDim2.fromOffset(166, 0), UDim2.fromOffset(150, 62)
	)
	holdButton(TiltGroup, "TiltLeft", "↶", UDim2.fromOffset(15, 21), UDim2.fromOffset(52, 34),
		function() State.RollDirection = 1 end,
		function() if State.RollDirection == 1 then State.RollDirection = 0 end end)
	holdButton(TiltGroup, "TiltRight", "↷", UDim2.fromOffset(83, 21), UDim2.fromOffset(52, 34),
		function() State.RollDirection = -1 end,
		function() if State.RollDirection == -1 then State.RollDirection = 0 end end)

	local HeightGroup = makeControlGroup(
		"HeightGroup", "ĐỘ CAO",
		UDim2.fromOffset(166, 68), UDim2.fromOffset(72, 126)
	)
	holdButton(HeightGroup, "HeightUp", "↑", UDim2.fromOffset(12, 22), UDim2.fromOffset(48, 44),
		function() State.MoveVector = Vector3.new(State.MoveVector.X, 1, State.MoveVector.Z) end,
		function() State.MoveVector = Vector3.new(State.MoveVector.X, 0, State.MoveVector.Z) end)
	holdButton(HeightGroup, "HeightDown", "↓", UDim2.fromOffset(12, 74), UDim2.fromOffset(48, 44),
		function() State.MoveVector = Vector3.new(State.MoveVector.X, -1, State.MoveVector.Z) end,
		function() State.MoveVector = Vector3.new(State.MoveVector.X, 0, State.MoveVector.Z) end)

	local ZoomGroup = makeControlGroup(
		"ZoomGroup", "THU PHÓNG",
		UDim2.fromOffset(244, 68), UDim2.fromOffset(76, 126)
	)
	local function makeZoomHold(name, label, pos, direction)
		local b = Instance.new("TextButton")
		b.Name = name
		b.Position = pos
		b.Size = UDim2.fromOffset(52, 48)
		b.BackgroundColor3 = Color3.fromRGB(43, 42, 53)
		b.Text = label
		b.TextColor3 = TextColor
		b.TextSize = 20
		b.Font = Enum.Font.GothamBold
		b.AutoButtonColor = true
		b.Parent = ZoomGroup
		corner(b, 9)
		stroke(b, Color3.fromRGB(115, 108, 130), 1, 0.45)

		local activeZoomInput = nil

		local function beginZoom(input)
			if input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1 then
				activeZoomInput = input
				State.ZoomDirection = direction
			end
		end

		local function endZoom(input)
			-- Chỉ kết thúc khi đúng ngón tay/chuột đã bắt đầu giữ nút zoom được thả.
			-- Chạm nút di chuyển bằng ngón khác sẽ không làm zoom dừng.
			if activeZoomInput and input == activeZoomInput then
				activeZoomInput = nil
				if State.ZoomDirection == direction then
					State.ZoomDirection = 0
				end
			end
		end

		b.InputBegan:Connect(beginZoom)
		b.InputEnded:Connect(endZoom)
		FC_UIS.InputEnded:Connect(endZoom)
		return b
	end
	makeZoomHold("ZoomInHold", "+", UDim2.fromOffset(12, 22), 1)
	makeZoomHold("ZoomOutHold", "−", UDim2.fromOffset(12, 74), -1)

	-- Drag
	local function makeDraggable(target, handle)
		local dragging = false
		local dragInput, startPos, startTarget

		handle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				startPos = input.Position
				startTarget = target.Position
				dragInput = input
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then dragging = false end
				end)
			end
		end)

		FC_UIS.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - startPos
				target.Position = UDim2.new(
					startTarget.X.Scale, startTarget.X.Offset + delta.X,
					startTarget.Y.Scale, startTarget.Y.Offset + delta.Y
				)
			end
		end)
	end

	makeDraggable(Float, Float)
	makeDraggable(Panel, Header)

	-- Speed display / adjust
	local function refreshValues()
		MoveValue.Text = string.format("%.1f", CONFIG.MoveSpeed)
		RotateValue.Text = string.format("%.2fx", CONFIG.RotateSpeed)
		RollValue.Text = string.format("%.2fx", CONFIG.RollSpeed)
	end

	local function changeValue(key, amount, minValue, maxValue)
		CONFIG[key] = math.clamp(CONFIG[key] + amount, minValue, maxValue)
		refreshValues()
	end

	MoveMinus.Activated:Connect(function()
		changeValue("MoveSpeed", -CONFIG.MoveStep, CONFIG.MinMoveSpeed, CONFIG.MaxMoveSpeed)
	end)
	MovePlus.Activated:Connect(function()
		changeValue("MoveSpeed", CONFIG.MoveStep, CONFIG.MinMoveSpeed, CONFIG.MaxMoveSpeed)
	end)
	RotateMinus.Activated:Connect(function()
		changeValue("RotateSpeed", -CONFIG.RotateStep, CONFIG.MinRotateSpeed, CONFIG.MaxRotateSpeed)
	end)
	RotatePlus.Activated:Connect(function()
		changeValue("RotateSpeed", CONFIG.RotateStep, CONFIG.MinRotateSpeed, CONFIG.MaxRotateSpeed)
	end)
	RollMinus.Activated:Connect(function()
		changeValue("RollSpeed", -CONFIG.RollStep, CONFIG.MinRollSpeed, CONFIG.MaxRollSpeed)
	end)
	RollPlus.Activated:Connect(function()
		changeValue("RollSpeed", CONFIG.RollStep, CONFIG.MinRollSpeed, CONFIG.MaxRollSpeed)
	end)

	-- Freecam core
	local function setFreecam(enabled)
		if enabled == State.Enabled then return end
		FC_Camera = workspace.CurrentCamera

		if enabled then
			State.SavedCameraType = FC_Camera.CameraType
			State.SavedCameraSubject = FC_Camera.CameraSubject
			State.SavedCameraCFrame = FC_Camera.CFrame
			State.SavedCameraFocus = FC_Camera.Focus
			State.SavedFieldOfView = FC_Camera.FieldOfView
			State.CameraCFrame = FC_Camera.CFrame
			State.SmoothedLook = Vector2.zero
			State.SmoothedMove = Vector3.zero
			State.SmoothedZoom = 0
			State.SmoothedTilt = 0
			local initialPitch, initialYaw, initialRoll = FC_Camera.CFrame:ToOrientation()
			State.Yaw = initialYaw
			State.Pitch = initialPitch
			State.Roll = 0

			FC_Camera.CameraType = Enum.CameraType.Scriptable
			State.Enabled = true
			Float.Visible = true
			Controls.Visible = true
			MovementControls.Visible = true
			FreecamStatus.Text = "ON"
			FreecamStatus.TextColor3 = Green
		else
			State.Enabled = false
			-- Keep Float visible if toggle is on; only hide controls
			Controls.Visible = false
			MovementControls.Visible = false
			State.MoveVector = Vector3.zero
			State.ZoomDirection = 0
			State.RollDirection = 0
			moveX, moveZ = 0, 0
			State.LookDelta = Vector2.zero
			State.SmoothedLook = Vector2.zero
			State.SmoothedMove = Vector3.zero
			State.SmoothedZoom = 0
			State.SmoothedTilt = 0
			State.TouchLookActive = false
			State.TouchLookInput = nil
			State.LastTouchPosition = nil
			State.RollDirection = 0
			FC_Camera.CameraType = State.SavedCameraType or Enum.CameraType.Custom

			local _, humanoid = getCharacter()
			FC_Camera.CameraSubject = State.SavedCameraSubject or humanoid
			if State.SavedCameraCFrame then
				FC_Camera.CFrame = State.SavedCameraCFrame
			end
			if State.SavedCameraFocus then
				FC_Camera.Focus = State.SavedCameraFocus
			end
			if State.SavedFieldOfView then
				FC_Camera.FieldOfView = State.SavedFieldOfView
			end

			FreecamStatus.Text = "OFF"
			FreecamStatus.TextColor3 = Muted
		end
	end

	FC_SetFreecam = setFreecam

	FreecamToggle.Activated:Connect(function()
		setFreecam(not State.Enabled)
		if State.Enabled then
			State.PanelOpen = false
			Panel.Visible = false
		end
	end)

	Float.Activated:Connect(function()
		-- Nút nổi chỉ mở/đóng bảng điều khiển, KHÔNG bật/tắt Freecam
		State.PanelOpen = not State.PanelOpen
		Panel.Visible = State.PanelOpen
	end)

	Close.Activated:Connect(function()
		State.PanelOpen = false
		Panel.Visible = false
	end)

	-- Keyboard
	local keyMap = {
		[Enum.KeyCode.W] = Vector3.new(0,0,-1),
		[Enum.KeyCode.S] = Vector3.new(0,0,1),
		[Enum.KeyCode.A] = Vector3.new(-1,0,0),
		[Enum.KeyCode.D] = Vector3.new(1,0,0),
		[Enum.KeyCode.E] = Vector3.new(0,1,0),
		[Enum.KeyCode.Q] = Vector3.new(0,-1,0),
	}

	FC_UIS.InputBegan:Connect(function(input, processed)
		if processed then return end
		if not State.Enabled then return end

		if keyMap[input.KeyCode] then
			State.MoveVector += keyMap[input.KeyCode]
		elseif input.KeyCode == Enum.KeyCode.Z then
			State.RollDirection = 1
		elseif input.KeyCode == Enum.KeyCode.C then
			State.RollDirection = -1
		end
	end)

	FC_UIS.InputEnded:Connect(function(input)
		if keyMap[input.KeyCode] then
			State.MoveVector -= keyMap[input.KeyCode]
		elseif input.KeyCode == Enum.KeyCode.Z or input.KeyCode == Enum.KeyCode.C then
			State.RollDirection = 0
		end
	end)

	-- Mouse / touch look
	FC_UIS.InputChanged:Connect(function(input)
		if not State.Enabled then return end

		if input.UserInputType == Enum.UserInputType.MouseMovement
			and FC_UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			State.LookDelta += Vector2.new(input.Delta.X, input.Delta.Y)
		elseif input.UserInputType == Enum.UserInputType.Touch then
			if State.TouchLookActive and State.TouchLookInput == input
				and State.LastTouchPosition then
				local delta = input.Position - State.LastTouchPosition
				State.LookDelta += Vector2.new(delta.X, delta.Y)
				State.LastTouchPosition = input.Position
			end
		end
	end)

	FC_UIS.InputBegan:Connect(function(input)
		if not State.Enabled or input.UserInputType ~= Enum.UserInputType.Touch then return end

		local p = input.Position

		local function pointInside(guiObject)
			if not guiObject or not guiObject.Visible then return false end
			local pos, size = guiObject.AbsolutePosition, guiObject.AbsoluteSize
			return p.X >= pos.X and p.X <= pos.X + size.X
				and p.Y >= pos.Y and p.Y <= pos.Y + size.Y
		end

		local overControls = (Controls.Visible and (
			pointInside(TiltGroup) or pointInside(HeightGroup) or pointInside(ZoomGroup)
		)) or (MovementControls.Visible and pointInside(DirectionGroup))
		local overPanel = Panel.Visible and pointInside(Panel)
		local overFloat = pointInside(Float)

		if not overControls and not overPanel and not overFloat
			and not State.TouchLookActive then
			State.TouchLookActive = true
			State.TouchLookInput = input
			State.LastTouchPosition = p
		end
	end)

	FC_UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch
			and State.TouchLookInput == input then
			State.TouchLookActive = false
			State.TouchLookInput = nil
			State.LastTouchPosition = nil
		end
	end)

	-- Camera update
	FC_RunService:BindToRenderStep("FreecamCinematicStandalone_Update", Enum.RenderPriority.Camera.Value + 1, function(dt)
		if not State.Enabled then return end

		FC_Camera = workspace.CurrentCamera
		if not FC_Camera then return end

		local look = State.LookDelta
		State.LookDelta = Vector2.zero

		local lookAlpha = 1 - math.exp(-CONFIG.LookSmoothness * dt)
		local moveAlpha = 1 - math.exp(-CONFIG.MoveSmoothness * dt)
		local zoomAlpha = 1 - math.exp(-CONFIG.ZoomSmoothness * dt)
		local tiltAlpha = 1 - math.exp(-CONFIG.TiltSmoothness * dt)

		local targetLookDelta = Vector2.new(
			-look.X * 0.0035 * CONFIG.RotateSpeed,
			-look.Y * 0.0035 * CONFIG.RotateSpeed
		)
		State.SmoothedLook = State.SmoothedLook:Lerp(targetLookDelta, lookAlpha)

		local targetMove = State.MoveVector
		if targetMove.Magnitude > 1 then targetMove = targetMove.Unit end
		State.SmoothedMove = State.SmoothedMove:Lerp(targetMove, moveAlpha)

		State.SmoothedZoom += (State.ZoomDirection - State.SmoothedZoom) * zoomAlpha
		State.SmoothedTilt += (State.RollDirection - State.SmoothedTilt) * tiltAlpha

		-- Zoom mượt theo thời gian thực; giới hạn FOV để tránh giật ở hai đầu.
		local zoomStep = State.SmoothedZoom * 54 * math.min(dt, 1 / 30)
		FC_Camera.FieldOfView = math.clamp(
			FC_Camera.FieldOfView - zoomStep,
			1, 170
		)

		State.Yaw += State.SmoothedLook.X
		State.Pitch = math.clamp(
			State.Pitch + State.SmoothedLook.Y,
			math.rad(-85), math.rad(85)
		)
		State.Roll += math.rad(55) * CONFIG.RollSpeed * State.SmoothedTilt * dt

		local rotation = CFrame.fromOrientation(State.Pitch, State.Yaw, State.Roll)
		local cf = State.CameraCFrame or FC_Camera.CFrame

		local move = State.SmoothedMove
		local flatForward = Vector3.new(-math.sin(State.Yaw), 0, -math.cos(State.Yaw))
		local flatRight = Vector3.new(math.cos(State.Yaw), 0, -math.sin(State.Yaw))
		local moveWorld = flatRight * move.X + flatForward * (-move.Z)
			+ Vector3.yAxis * move.Y
		local position = cf.Position + moveWorld * CONFIG.MoveSpeed * dt
		cf = CFrame.new(position) * rotation

		State.CameraCFrame = cf
		FC_Camera.CFrame = cf
		FC_Camera.Focus = cf + cf.LookVector * 20
	end)

	-- Respawn / cleanup
	FC_Player.CharacterAdded:Connect(function()
		task.wait(0.25)
		if State.Enabled then
			setFreecam(false)
		end
	end)

	Gui.Destroying:Connect(function()
		pcall(function()
			FC_RunService:UnbindFromRenderStep("FreecamCinematicStandalone_Update")
		end)
		if State.Enabled then
			setFreecam(false)
		end
	end)

	refreshValues()
	print("[Freecam Cinematic] Standalone V2.2 integrated into DDS HUB FREE CAM frame")
end


--==================================================
-- STATISTICS
--==================================================

local StatsPage = PageFrames[7]

local StatLaps = Card(
	StatsPage,
	"VÒNG ĐUA",
	"0",
	UDim2.new(0,15,0,15),
	UDim2.new(0,210,0,60)
)

local StatMoney = Card(
	StatsPage,
	"TIỀN",
	"ĐANG TÌM...",
	UDim2.new(0,235,0,15),
	UDim2.new(0,210,0,60)
)

local StatEarned = Card(
	StatsPage,
	"TIỀN KIẾM ĐƯỢC",
	"0",
	UDim2.new(0,15,0,85),
	UDim2.new(0,210,0,60)
)

local StatLapTime = Card(
	StatsPage,
	"THỜI GIAN VÒNG ĐUA",
	"--",
	UDim2.new(0,235,0,85),
	UDim2.new(0,210,0,60)
)

local StatTotalTime = Card(
	StatsPage,
	"TỔNG THỜI GIAN",
	"00:00:00",
	UDim2.new(0,15,0,155),
	UDim2.new(0,210,0,60)
)

local StatStatus = Card(
	StatsPage,
	"TRẠNG THÁI",
	"SẴN SÀNG",
	UDim2.new(0,235,0,155),
	UDim2.new(0,210,0,60)
)

--==================================================
-- SETTINGS
--==================================================

local SettingsPage = PageFrames[8]

local NotifyToggle = MakeToggle(
	SettingsPage,
	"Hiện thông báo",
	UDim2.new(0,15,0,15),
	function(enabled)
		ShowNotifications = enabled
	end,
	true
)

local StatusToggle = MakeToggle(
	SettingsPage,
	"Hiện trạng thái",
	UDim2.new(0,15,0,65),
	function(enabled)
		ShowStatus = enabled
	end,
	true
)

-- (Đã chuyển công tắc "Hiện nút nổi Tháo Áo" sang trang Cinematic)

--==================================================
-- INFO
--==================================================

local InfoPage = PageFrames[9]

local InfoTitle = Label(
	InfoPage,
	"DDS HUB",
	25,
	UDim2.new(0,25,0,35),
	Enum.Font.GothamBold,
	C.GOLD
)

InfoTitle.Size = UDim2.new(0,400,0,35)

Label(
	InfoPage,
	"VERSION 2.3",
	13,
	UDim2.new(0,27,0,75),
	Enum.Font.GothamBold,
	C.WHITE
)

Label(
	InfoPage,
	"TEAM  JDM DRAG RACING | JDR",
	12,
	UDim2.new(0,27,0,110),
	Enum.Font.GothamMedium,
	C.GRAY
)

Label(
	InfoPage,
	"CREATOR  mamaguy9713 | bananaX",
	12,
	UDim2.new(0,27,0,140),
	Enum.Font.GothamMedium,
	C.GRAY
)

--==================================================
-- CROWN
--==================================================

local Crown = Instance.new("TextButton")
Crown.Name = "DDS_Main_Floating_Button"
Crown.Size = UDim2.new(0,60,0,60)
Crown.Position = UDim2.new(0,8,0.20,0) -- 20% tu tren xuong, dat cao hon
Crown.BackgroundColor3 = C.PANEL
Crown.Text = "👑"
Crown.TextSize = 29
Crown.AutoButtonColor = false
Crown.Visible = false
Crown.ZIndex = 300
Crown.Parent = GUI

Corner(Crown,15)
Stroke(Crown,C.GOLD,1.5)

-- KEO THA NUT NOI CHINH
local CrownDragging = false
local CrownMoved = false
local CrownDragStart = nil
local CrownStartPosition = nil

Crown.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1 then
		CrownDragging = true
		CrownMoved = false
		CrownDragStart = input.Position
		CrownStartPosition = Crown.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				CrownDragging = false
			end
		end)
	end
end)

UIS.InputChanged:Connect(function(input)
	if not CrownDragging then return end
	if input.UserInputType ~= Enum.UserInputType.Touch
		and input.UserInputType ~= Enum.UserInputType.MouseMovement then
		return
	end

	local delta = input.Position - CrownDragStart
	if delta.Magnitude > 7 then
		CrownMoved = true
	end

	Crown.Position = UDim2.new(
		CrownStartPosition.X.Scale,
		CrownStartPosition.X.Offset + delta.X,
		CrownStartPosition.Y.Scale,
		CrownStartPosition.Y.Offset + delta.Y
	)
end)

--==================================================
-- DRAG
--==================================================

local function MakeDraggable(object,handle)
	local dragging = false
	local dragStart
	local startPos
	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = object.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch then
			local delta = input.Position - dragStart
			object.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

MakeDraggable(Main, Top)

--==================================================
-- MINIMIZE
--==================================================

Minimize.MouseButton1Click:Connect(function()
	Main.Visible = false
	Crown.Visible = true
end)

Crown.Activated:Connect(function()
	if CrownMoved then
		CrownMoved = false
		return
	end
	Main.Visible = not Main.Visible
	Crown.Visible = not Main.Visible
end)

--==================================================
-- CHARACTER
--==================================================

local function UpdateCharacter()
	Character = Player.Character
	if Character then
		Humanoid = Character:FindFirstChildOfClass("Humanoid")
		Root = Character:FindFirstChild("HumanoidRootPart")
	end
end

UpdateCharacter()

Player.CharacterAdded:Connect(function()
	task.wait(0.5)
	UpdateCharacter()
	AnomalyTarget = nil
	AnomalyLastScan = 0
	BrainrotMarkerOutline.Visible = false
	BrainrotDistanceLabel.Visible = false
	if BrainrotStatusText then
		BrainrotStatusText.Text = "BRAINROT KHÔNG Ở MAP NÀY"
		BrainrotStatusText.TextColor3 = C.RED
	end
	if BrainrotTargetText then BrainrotTargetText.Text = "--" end
	if BrainrotDistanceText then BrainrotDistanceText.Text = "--" end
	if Immortal then
		pcall(function()
			Humanoid.MaxHealth = math.huge
			Humanoid.Health = math.huge
		end)
	end
end)

--==================================================
-- BRAINROT FUNCTIONS
--==================================================

local function GetCharacterPosition()
	local char = Player.Character
	if not char then return nil end
	local root = char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("Torso")
	if root and root:IsA("BasePart") then
		return root.Position
	end
	return nil
end

local function GetObjectPosition(Object)
	if not Object then return nil end
	if Object:IsA("BasePart") then return Object.Position end
	if Object:IsA("Model") then
		local Success, Pivot = pcall(function() return Object:GetPivot() end)
		if Success and Pivot then return Pivot.Position end
	end
	return nil
end

local function IsWeeklyBrainrot(Object)
	if not Object:IsA("Model") then return false end
	if Object:GetAttribute("DDS_AnomalyWeekStart") ~= nil then return true end
	if Object:GetAttribute("WeekStartUnix") ~= nil then return true end
	return false
end

local function FindBrainrot()
	local CharacterPosition = GetCharacterPosition()
	if not CharacterPosition then return nil end
	local BestTarget = nil
	local BestDistance = math.huge
	for _, Object in ipairs(Workspace:GetDescendants()) do
		if IsWeeklyBrainrot(Object) then
			local Position = GetObjectPosition(Object)
			if Position then
				local Distance = (Position - CharacterPosition).Magnitude
				if Distance < BestDistance then
					BestDistance = Distance
					BestTarget = Object
				end
			end
		end
	end
	return BestTarget
end

local function FormatDistance(Distance)
	if Distance >= 1000 then
		return string.format("%.1fK studs", Distance / 1000)
	end
	return string.format("%.0f studs", Distance)
end

--==================================================
-- BRAINROT BACKGROUND SCANNER
--==================================================

task.spawn(function()
	while not Closed do
		local now = tick()
		if now - AnomalyLastScan >= ANOMALY_SCAN_INTERVAL then
			AnomalyLastScan = now
			local Target = FindBrainrot()
			AnomalyTarget = Target
			if Target then
				BrainrotStatusText.Text = "ĐÃ TÌM THẤY BRAINROT"
				BrainrotStatusText.TextColor3 = C.GREEN
				BrainrotTargetText.Text = Target.Name
				local CharacterPosition = GetCharacterPosition()
				local TargetPosition = GetObjectPosition(Target)
				if CharacterPosition and TargetPosition then
					local Distance = (TargetPosition - CharacterPosition).Magnitude
					BrainrotDistanceText.Text = FormatDistance(Distance)
				else
					BrainrotDistanceText.Text = "--"
				end
			else
				BrainrotStatusText.Text = "BRAINROT KHÔNG Ở MAP NÀY"
				BrainrotStatusText.TextColor3 = C.RED
				BrainrotTargetText.Text = "--"
				BrainrotDistanceText.Text = "--"
			end
		end
		task.wait(0.1)
	end
end)

--==================================================
-- BRAINROT MARKER RENDER
--==================================================

RunService.RenderStepped:Connect(function()
	if Closed then return end
	if not AnomalyMarkerEnabled then
		BrainrotMarkerOutline.Visible = false
		BrainrotDistanceLabel.Visible = false
		return
	end
	local CharacterPosition = GetCharacterPosition()
	if not CharacterPosition then
		BrainrotMarkerOutline.Visible = false
		BrainrotDistanceLabel.Visible = false
		return
	end
	if not AnomalyTarget or not AnomalyTarget.Parent then
		BrainrotMarkerOutline.Visible = false
		BrainrotDistanceLabel.Visible = false
		return
	end
	local TargetPosition = GetObjectPosition(AnomalyTarget)
	if not TargetPosition then
		BrainrotMarkerOutline.Visible = false
		BrainrotDistanceLabel.Visible = false
		return
	end
	local Distance = (TargetPosition - CharacterPosition).Magnitude
	BrainrotDistanceLabel.Text = FormatDistance(Distance)
	local Camera = Workspace.CurrentCamera
	if not Camera then return end
	local ScreenPosition, OnScreen = Camera:WorldToViewportPoint(TargetPosition)
	local ScreenSize = Camera.ViewportSize
	if OnScreen and ScreenPosition.Z > 0 then
		BrainrotMarkerOutline.Visible = true
		BrainrotDistanceLabel.Visible = true
		BrainrotMarkerOutline.Position = UDim2.fromOffset(ScreenPosition.X, ScreenPosition.Y)
		BrainrotDistanceLabel.Position = UDim2.fromOffset(ScreenPosition.X, ScreenPosition.Y + 12)
	else
		local CenterX = ScreenSize.X / 2
		local CenterY = ScreenSize.Y / 2
		local X = ScreenPosition.X
		local Y = ScreenPosition.Y
		if ScreenPosition.Z < 0 then
			X = ScreenSize.X - X
			Y = ScreenSize.Y - Y
		end
		local DX = X - CenterX
		local DY = Y - CenterY
		if math.abs(DX) < 0.01 then DX = 0.01 end
		if math.abs(DY) < 0.01 then DY = 0.01 end
		local ScaleX = (ScreenSize.X / 2 - 25) / math.abs(DX)
		local ScaleY = (ScreenSize.Y / 2 - 25) / math.abs(DY)
		local Scale = math.min(ScaleX, ScaleY)
		local EdgeX = CenterX + DX * Scale
		local EdgeY = CenterY + DY * Scale
		BrainrotMarkerOutline.Visible = true
		BrainrotDistanceLabel.Visible = true
		BrainrotMarkerOutline.Position = UDim2.fromOffset(EdgeX, EdgeY)
		BrainrotDistanceLabel.Position = UDim2.fromOffset(EdgeX, EdgeY + 12)
	end
end)

--==================================================
-- IMMORTAL
--==================================================

local function ClearImmortalConnections()
	for _, connection in ipairs(ImmortalConnections) do
		pcall(function() connection:Disconnect() end)
	end
	table.clear(ImmortalConnections)
end

local function ApplyImmortal()
	ClearImmortalConnections()
	if not Immortal then return end
	UpdateCharacter()
	if not Humanoid then return end
	pcall(function()
		Humanoid.MaxHealth = math.huge
		Humanoid.Health = math.huge
	end)
	table.insert(ImmortalConnections, Humanoid.HealthChanged:Connect(function()
		if Immortal and Humanoid and Humanoid.Health < Humanoid.MaxHealth then
			pcall(function() Humanoid.Health = Humanoid.MaxHealth end)
		end
	end))
end

task.spawn(function()
	local LastImmortal = false
	while not Closed do
		if Immortal ~= LastImmortal then
			LastImmortal = Immortal
			if Immortal then
				ApplyImmortal()
			else
				ClearImmortalConnections()
			end
		end
		task.wait(0.2)
	end
end)

--==================================================
-- ANTI RAGDOLL
--==================================================

local function ClearAntiRagdollConnections()
	for _, connection in ipairs(AntiRagdollConnections) do
		pcall(function() connection:Disconnect() end)
	end
	table.clear(AntiRagdollConnections)
end

local AntiRagdollBoundHumanoid = nil

local function ApplyAntiRagdoll()
	ClearAntiRagdollConnections()
	AntiRagdollBoundHumanoid = nil
	if not AntiRagdoll then return end

	UpdateCharacter()
	local targetHumanoid = Humanoid
	if not targetHumanoid or not targetHumanoid.Parent then return end

	AntiRagdollBoundHumanoid = targetHumanoid

	local function EnforceAntiRagdoll()
		if not AntiRagdoll or targetHumanoid ~= Humanoid or not targetHumanoid.Parent then
			return
		end
		pcall(function()
			targetHumanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
			targetHumanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
			targetHumanoid:SetStateEnabled(Enum.HumanoidStateType.Physics, false)
		end)
	end

	EnforceAntiRagdoll()

	table.insert(AntiRagdollConnections, targetHumanoid.StateChanged:Connect(function(_, newState)
		if not AntiRagdoll or targetHumanoid ~= Humanoid then return end
		if newState == Enum.HumanoidStateType.Ragdoll
			or newState == Enum.HumanoidStateType.FallingDown
			or newState == Enum.HumanoidStateType.Physics then
			EnforceAntiRagdoll()
			pcall(function()
				targetHumanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
			end)
		end
	end))

	-- Re-apply state restrictions in case another local system re-enables them.
	table.insert(AntiRagdollConnections, targetHumanoid:GetPropertyChangedSignal("Parent"):Connect(function()
		if targetHumanoid.Parent then
			EnforceAntiRagdoll()
		end
	end))
end

task.spawn(function()
	local LastAnti = false
	local LastBoundHumanoid = nil

	while not Closed do
		UpdateCharacter()

		if not AntiRagdoll then
			if LastAnti or AntiRagdollBoundHumanoid then
				ClearAntiRagdollConnections()
				AntiRagdollBoundHumanoid = nil
			end
			LastAnti = false
			LastBoundHumanoid = nil
		elseif not LastAnti or Humanoid ~= LastBoundHumanoid or AntiRagdollBoundHumanoid ~= Humanoid then
			LastAnti = true
			LastBoundHumanoid = Humanoid
			ApplyAntiRagdoll()
		end

		task.wait(0.35)
	end
end)

--==================================================
-- AUTO SIT
--==================================================

local function IsSeat(obj)
	return obj and (obj:IsA("Seat") or obj:IsA("VehicleSeat"))
end

local function IsSeatValid(seat)
	return seat and seat.Parent and seat:IsDescendantOf(workspace)
end

local function FindSeatPrompt(seat)
	if not seat then return nil end
	return seat:FindFirstChildWhichIsA("ProximityPrompt", true)
end

local function FindNearestSeat()
	UpdateCharacter()
	if not Root then return nil end
	local nearest = nil
	local nearestDistance = AUTO_SIT_SEARCH_DISTANCE
	for _, obj in ipairs(workspace:GetDescendants()) do
		if IsSeat(obj) then
			local distance = (obj.Position - Root.Position).Magnitude
			if distance <= nearestDistance then
				nearest = obj
				nearestDistance = distance
			end
		end
	end
	return nearest
end

task.spawn(function()
	while not Closed do
		if AutoSit then
			UpdateCharacter()
			if Humanoid and Root then
				if Humanoid.SeatPart then
					LastSeat = Humanoid.SeatPart
				else
					local seat
					if IsSeatValid(LastSeat) then
						seat = LastSeat
					else
						seat = FindNearestSeat()
					end
					if seat then
						local distance = (seat.Position - Root.Position).Magnitude
						if distance > AUTO_SIT_MOVE_DISTANCE then
							pcall(function()
								Root.CFrame = CFrame.new(seat.Position + Vector3.new(0, 2.5, 0))
							end)
						else
							pcall(function() seat:Sit(Humanoid) end)
							local prompt = FindSeatPrompt(seat)
							if prompt and typeof(fireproximityprompt) == "function" then
								pcall(function() fireproximityprompt(prompt) end)
							end
							LastSeat = seat
						end
					end
				end
			end
		end
		task.wait(AUTO_SIT_CHECK_INTERVAL)
	end
end)

--==================================================
-- VEHICLE
--==================================================

GetVehicle = function()
	UpdateCharacter()
	if not Humanoid then return nil end
	local seat = Humanoid.SeatPart
	if not seat then return nil end
	local vehicle = seat:FindFirstAncestorOfClass("Model")
	if not vehicle then return nil end
	if not vehicle.PrimaryPart then
		local primary = vehicle:FindFirstChildWhichIsA("BasePart", true)
		if primary then
			pcall(function() vehicle.PrimaryPart = primary end)
		end
	end
	return vehicle
end

--==================================================
-- BOOST ROOT DETECTION
--==================================================

local function GetVehicleRoot(vehicle)
	if not vehicle then return nil end
	local root = vehicle.PrimaryPart
	if not root then
		local names = {"Chassis", "Body", "Main", "Root", "VehicleBody", "Base", "Drive"}
		for _, name in ipairs(names) do
			local found = vehicle:FindFirstChild(name, true)
			if found and found:IsA("BasePart") then
				root = found
				break
			end
		end
	end
	if not root then
		local biggest
		local biggestSize = 0
		for _, obj in ipairs(vehicle:GetDescendants()) do
			if obj:IsA("BasePart") then
				local size = obj.Size.X * obj.Size.Y * obj.Size.Z
				if size > biggestSize then
					biggest = obj
					biggestSize = size
				end
			end
		end
		root = biggest
	end
	if root then
		return root.AssemblyRootPart or root
	end
	return nil
end

--==================================================
-- BOOST ENGINE
--==================================================

RunService.Heartbeat:Connect(function(dt)
	if Closed or not BoostHeld then return end
	local vehicle = GetVehicle()
	if not vehicle then
		BoostStatusText.Text = "KHÔNG TÌM THẤY XE"
		return
	end
	local root = GetVehicleRoot(vehicle)
	if not root then
		BoostStatusText.Text = "KHÔNG TÌM THẤY ROOT"
		return
	end
	local velocity = root.AssemblyLinearVelocity

	-- BOOST theo huong dau xe; van cho phep re va giam nhe quan tinh ngang.
	local look = root.CFrame.LookVector
	local direction = Vector3.new(look.X, 0, look.Z)
	if direction.Magnitude < 0.01 then return end
	direction = direction.Unit

	local horizontal = Vector3.new(velocity.X, 0, velocity.Z)
	local forwardSpeed = horizontal:Dot(direction)
	local lateralVelocity = horizontal - direction * forwardSpeed

	-- Chi chan van toc lui. Giam quan tinh ngang nhe theo thoi gian,
	-- khong ep xe chay thang va khong khoa kha nang danh lai.
	forwardSpeed = math.max(0, forwardSpeed)
	local lateralRetention = math.exp(-0.35 * math.max(dt, 0))
	local newForwardSpeed = math.min(
		forwardSpeed + BOOST_ACCELERATION * dt,
		BOOST_POWER
	)
	local newHorizontal = direction * newForwardSpeed
		+ lateralVelocity * lateralRetention
	root.AssemblyLinearVelocity = Vector3.new(
		newHorizontal.X,
		velocity.Y,
		newHorizontal.Z
	)
end)

--==================================================
-- WAIT AREA
--==================================================

local function TeleportToWaitArea()
	local vehicle = GetVehicle()
	if not vehicle then return false end
	local pivot = vehicle:GetPivot()
	local rotation = pivot - pivot.Position
	local target = Vector3.new(WAIT_POSITION.X, FLY_HEIGHT, WAIT_POSITION.Z)
	pcall(function()
		vehicle:PivotTo(CFrame.new(target) * rotation)
		if vehicle.PrimaryPart then
			vehicle.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
			vehicle.PrimaryPart.AssemblyAngularVelocity = Vector3.zero
		end
	end)
	return true
end

--==================================================
-- PROGRESS
--==================================================

local function SetStatus(text)
	if ShowStatus then
		StatusText.Text = text
	else
		StatusText.Text = ""
	end
	HomeStatus.Text = ShowStatus and text or "ẨN"
	StatStatus.Text = ShowStatus and text or "ẨN"
end

local function UpdateProgress()
	CPText.Text = tostring(CurrentCP) .. " / " .. tostring(TOTAL_CP)
end

--==================================================
-- NOTIFICATION
--==================================================

local NotificationHolder = Instance.new("Frame")
NotificationHolder.Name = "Notifications"
NotificationHolder.BackgroundTransparency = 1
NotificationHolder.Size = UDim2.new(0, 300, 1, -20)
NotificationHolder.Position = UDim2.new(1, -315, 0, 10)
NotificationHolder.Parent = GUI

local NotificationLayout = Instance.new("UIListLayout")
NotificationLayout.Padding = UDim.new(0, 8)
NotificationLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotificationLayout.VerticalAlignment = Enum.VerticalAlignment.Top
NotificationLayout.Parent = NotificationHolder

local function Notify(text)
	if not ShowNotifications then return end
	local box = Instance.new("Frame")
	box.BackgroundColor3 = C.PANEL
	box.Size = UDim2.new(1, 0, 0, 42)
	box.Parent = NotificationHolder
	Corner(box, 8)
	Stroke(box, C.GOLD, 1)
	local label = Label(box, text, 12, UDim2.new(0, 12, 0, 9), Enum.Font.GothamBold, C.WHITE)
	label.Size = UDim2.new(1, -24, 0, 24)
	task.delay(3, function()
		if box and box.Parent then box:Destroy() end
	end)
end

--==================================================
-- COUNTDOWN
--==================================================

local function WaitCountdown(duration, prefix)
	duration = math.max(0, tonumber(duration) or 0)
	local start = tick()
	while Running and not Closed do
		local elapsed = tick() - start
		local remaining = math.max(0, duration - elapsed)
		if remaining <= 0 then break end
		SetStatus(prefix .. "  " .. string.format("%.1f", remaining) .. "s")
		task.wait(0.05)
	end
end

--==================================================
-- FLY
--==================================================

local function GetTargetYaw(direction)
	return math.atan2(-direction.X, -direction.Z)
end

local function FlyTo(target, speedLimit)
	local vehicle = GetVehicle()
	if not vehicle then return false end
	speedLimit = math.max(MIN_SPEED, tonumber(speedLimit) or SPEED)
	local startTime = tick()
	while Running and not Closed do
		vehicle = GetVehicle()
		if not vehicle then return false end
		local pivot = vehicle:GetPivot()
		local position = pivot.Position
		local targetPosition = Vector3.new(target.X, FLY_HEIGHT, target.Z)
		local flat = Vector3.new(targetPosition.X - position.X, 0, targetPosition.Z - position.Z)
		local distance = flat.Magnitude
		if distance <= ARRIVE_DISTANCE then
			pcall(function()
				vehicle:PivotTo(CFrame.new(targetPosition))
				if vehicle.PrimaryPart then
					vehicle.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
					vehicle.PrimaryPart.AssemblyAngularVelocity = Vector3.zero
				end
			end)
			return true
		end
		local direction = flat.Unit
		local elapsed = tick() - startTime
		local acceleration = math.clamp(elapsed / ACCELERATION_TIME, 0, 1)
		local currentSpeed = speedLimit * acceleration
		local brakingDistance = (currentSpeed * currentSpeed) / (2 * math.max(speedLimit / DECELERATION_TIME, 1))
		if distance <= brakingDistance + 15 then
			local factor = math.clamp(distance / math.max(brakingDistance + 15, 1), 0.1, 1)
			currentSpeed = speedLimit * factor
		end
		currentSpeed = math.max(currentSpeed, MIN_SPEED)
		local dt = RunService.Heartbeat:Wait()
		local moveDistance = math.min(currentSpeed * dt, distance)
		local newPosition = position + direction * moveDistance
		newPosition = Vector3.new(newPosition.X, FLY_HEIGHT, newPosition.Z)
		local yaw = GetTargetYaw(direction)
		pcall(function()
			vehicle:PivotTo(CFrame.new(newPosition) * CFrame.Angles(0, yaw, 0))
			if vehicle.PrimaryPart then
				vehicle.PrimaryPart.AssemblyLinearVelocity = Vector3.zero
				vehicle.PrimaryPart.AssemblyAngularVelocity = Vector3.zero
			end
		end)
	end
	return false
end

--==================================================
-- MONEY
--==================================================

local function FormatMoney(value)
	value = math.floor(tonumber(value) or 0)
	local negative = value < 0
	if negative then value = math.abs(value) end
	local str = tostring(value)
	while true do
		local newStr, count = str:gsub("^(%d+)(%d%d%d)", "%1.%2")
		str = newStr
		if count == 0 then break end
	end
	if negative then str = "-" .. str end
	return str
end

local function FindRPValue()
	local pg = Player:FindFirstChild("PlayerGui")
	if pg then
		for _, obj in ipairs(pg:GetDescendants()) do
			if obj.Name == "RPValue" then
				if obj:IsA("NumberValue") or obj:IsA("IntValue") then
					return obj
				end
			end
		end
	end
	for _, obj in ipairs(Player:GetDescendants()) do
		if obj.Name == "RPValue" then
			if obj:IsA("NumberValue") or obj:IsA("IntValue") then
				return obj
			end
		end
	end
	return nil
end

local function DisconnectMoney()
	if MoneyConnection then
		pcall(function() MoneyConnection:Disconnect() end)
		MoneyConnection = nil
	end
end

local function UpdateMoneyUI()
	if not MoneyObject or not MoneyObject.Parent then return end
	local money = tonumber(MoneyObject.Value) or 0
	local formatted = FormatMoney(money)
	HomeMoney.Text = formatted
	StatMoney.Text = formatted
	HomeEarned.Text = FormatMoney(SessionEarned)
	StatEarned.Text = FormatMoney(SessionEarned)
end

local function ConnectMoney()
	if MoneyObject and MoneyObject.Parent then return true end
	MoneyObject = FindRPValue()
	if not MoneyObject then
		HomeMoney.Text = "ĐANG TÌM..."
		StatMoney.Text = "ĐANG TÌM..."
		return false
	end
	print("[DDS MONEY] FOUND:", MoneyObject:GetFullName())
	print("[DDS MONEY] VALUE:", MoneyObject.Value)
	LastMoney = tonumber(MoneyObject.Value) or 0
	UpdateMoneyUI()
	DisconnectMoney()
	MoneyConnection = MoneyObject:GetPropertyChangedSignal("Value"):Connect(function()
		local current = tonumber(MoneyObject.Value) or 0
		if LastMoney ~= nil then
			local difference = current - LastMoney
			if difference > 0 then
				SessionEarned += difference
			end
		end
		LastMoney = current
		UpdateMoneyUI()
	end)
	return true
end

task.spawn(function()
	while not Closed do
		if not MoneyObject or not MoneyObject.Parent then
			DisconnectMoney()
			MoneyObject = nil
			LastMoney = nil
			ConnectMoney()
		end
		UpdateMoneyUI()
		task.wait(0.25)
	end
end)

task.spawn(function()
	for i = 1, 120 do
		if Closed then break end
		if ConnectMoney() then
			print("[DDS MONEY] CONNECTED")
			break
		end
		task.wait(0.5)
	end
end)

--==================================================
-- TIME
--==================================================

local function FormatTime(seconds)
	seconds = math.max(0, math.floor(seconds))
	local h = math.floor(seconds / 3600)
	local m = math.floor((seconds % 3600) / 60)
	local s = seconds % 60
	return string.format("%02d:%02d:%02d", h, m, s)
end

task.spawn(function()
	while not Closed do
		local elapsed = tick() - SessionStartTime
		HomeTime.Text = FormatTime(elapsed)
		StatTotalTime.Text = FormatTime(elapsed)
		task.wait(0.25)
	end
end)

--==================================================
-- STATS UPDATE
--==================================================

task.spawn(function()
	while not Closed do
		HomeLaps.Text = tostring(TotalLaps)
		StatLaps.Text = tostring(TotalLaps)
		UpdateProgress()
		task.wait(0.1)
	end
end)

--==================================================
-- RACE LOOP
--==================================================

local function RaceLoop()
	while Running and not Closed do
		CurrentCP = 0
		UpdateProgress()
		SetStatus("ĐANG VỀ KHU CHỜ")
		if not TeleportToWaitArea() then
			SetStatus("KHÔNG TÌM THẤY XE")
			Notify("Không tìm thấy xe")
			task.wait(2)
			continue
		end
		local currentWait = GetWaitTime()
		if currentWait > 0 then
			WaitCountdown(currentWait, "CHỜ")
		end
		if not Running then break end
		SetStatus("BẮT ĐẦU ĐUA")
		Notify("Bắt đầu vòng đua")
		local lapStart = tick()
		for i = 1, TOTAL_CP do
			if not Running or Closed then break end
			CurrentCP = i
			UpdateProgress()
			local segmentSpeed = SPEED
			if i == TOTAL_CP then
				segmentSpeed = FINAL_SEGMENT_SPEED
			end
			SetStatus("ĐANG ĐUA  •  CP " .. i)
			local success = FlyTo(Checkpoints[i], segmentSpeed)
			if not success then break end
		end
		if Running and CurrentCP >= TOTAL_CP then
			LastLapTime = tick() - lapStart
			StatLapTime.Text = string.format("%.1fs", LastLapTime)
			TotalLaps += 1
			SetStatus("LAP COMPLETED")
			Notify("Hoàn thành vòng " .. TotalLaps)
			task.wait(AFTER_REWARD_WAIT)
			if Running then
				TeleportToWaitArea()
			end
		end
	end
end

--==================================================
-- START / STOP
--==================================================

StartButton.MouseButton1Click:Connect(function()
	if Running then return end
	GetWaitTime()
	SetSpeed(SpeedInput.Text)
	Running = true
	CurrentCP = 0
	SetStatus("ĐANG KHỞI ĐỘNG")
	StartButton.Text = "●  ĐANG CHẠY"
	StartButton.BackgroundColor3 = Color3.fromRGB(70, 70, 25)
	Notify("Auto Race đã bật")
	task.spawn(RaceLoop)
end)

StopButton.MouseButton1Click:Connect(function()
	Running = false
	CurrentCP = 0
	SetStatus("ĐÃ DỪNG")
	StartButton.Text = "▶  BẮT ĐẦU"
	StartButton.BackgroundColor3 = Color3.fromRGB(25, 100, 50)
	Notify("Auto Race đã dừng")
end)

--==================================================
-- CLOSE
--==================================================

Close.MouseButton1Click:Connect(function()
	Closed = true
	Running = false
	StopBoost()
	DisconnectMoney()
	ClearImmortalConnections()
	ClearAntiRagdollConnections()

	-- Scanner is independent - do not destroy or clean it here
	GUI:Destroy()
end)

--==================================================
-- FINAL
--==================================================

print("DDS HUB V2.3 FULL LOADED + CINEMATIC SCANNER + FREECAM V2.2")
print("[DDS MONEY] SEARCHING RPValue...")
print("[DDS] DEFAULT SPEED: 500")
print("[DDS] IMMORTAL: ON")
print("[DDS] ANTI RAGDOLL: ON")
print("[DDS] VEHICLE CONTROLLER: READY")
print("[DDS] BOOST POWER:", BOOST_POWER)
print("[DDS] BRAINROT DETECTOR: READY")
print("[DDS] BRAINROT MODE: NO TELEPORT")
print("[DDS] SESSION TIMER STARTED")
print("[DDS] CINEMATIC (VEHICLE SCANNER) INTEGRATED - LOCAL LIMIT FIXED")
print("[DDS] FREECAM V2.2 INTEGRATED INTO EXISTING FREE CAM FRAME")
print("[DDS] V2.3 - FreeCamFrame expanded, floating 📷 toggle + full freecam controls")
