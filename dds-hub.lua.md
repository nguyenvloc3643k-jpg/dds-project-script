  
  
**--==================================================**  
**-- DDS HUB V2.2 - FULL FUNCTION**  
**-- BLACK & GOLD**  
**-- 23 CHECKPOINTS**  
**-- AUTO RACE**  
**-- VEHICLE CONTROLLER**  
**-- BOOST HOLD BUTTON**  
**-- BOOST POWER ADJUSTABLE**  
**-- WEEKLY BRAINROT**  
**-- BRAINROT RED DOT**  
**-- IMMORTAL**  
**-- ANTI RAGDOLL**  
**-- AUTO SIT**  
**-- SPEED 10-1000**  
**-- WAIT TIME EDITABLE**  
**-- RPValue MONEY**  
**-- FULL MONEY FORMAT**  
**-- STATISTICS**  
**-- SETTINGS**  
**--==================================================**  
  
**local Players = game:GetService("Players")**  
**local RunService = game:GetService("RunService")**  
**local UIS = game:GetService("UserInputService")**  
**local Workspace = game:GetService("Workspace")**  
  
**local Player = Players.LocalPlayer**  
**local PlayerGui = Player:WaitForChild("PlayerGui")**  
  
**--==================================================**  
**-- CLEAN OLD GUI**  
**--==================================================**  
  
**for _,name in ipairs({**  
**	"DDS_HUB_V20",**  
**	"DDS_HUB_V21",**  
**	"DDS_HUB_V22",**  
**	"AutoRaceV23",**  
**	"DDS_BrainrotRedDot"**  
**}) do**  
**	pcall(function()**  
**		local old = PlayerGui:FindFirstChild(name)**  
**		if old then old:Destroy() end**  
**	end)**  
**end**  
  
**--==================================================**  
**-- COLORS**  
**--==================================================**  
  
**local C = {**  
**	BG = Color3.fromRGB(13,13,13),**  
**	PANEL = Color3.fromRGB(22,22,22),**  
**	CARD = Color3.fromRGB(31,31,31),**  
**	GOLD = Color3.fromRGB(255,190,35),**  
**	GOLD2 = Color3.fromRGB(190,130,20),**  
**	WHITE = Color3.fromRGB(240,240,240),**  
**	GRAY = Color3.fromRGB(145,145,145),**  
**	GREEN = Color3.fromRGB(40,175,85),**  
**	RED = Color3.fromRGB(200,60,60)**  
**}**  
  
**--==================================================**  
**-- CONFIG**  
**--==================================================**  
  
**local WAIT_POSITION = Vector3.new(-397.470, 6.623, -1617.007)**  
**local FLY_HEIGHT = 6.5**  
  
**local SPEED = 500**  
**local MIN_SPEED = 10**  
**local MAX_SPEED = 1000**  
  
**local WAIT_TIME = 32**  
**local AFTER_REWARD_WAIT = 1**  
**local FINAL_SEGMENT_SPEED = 50**  
  
**local ARRIVE_DISTANCE = 4**  
**local TURN_SPEED = 2.5**  
  
**local ACCELERATION_TIME = 2**  
**local DECELERATION_TIME = 2**  
  
**local AUTO_SIT_SEARCH_DISTANCE = 50**  
**local AUTO_SIT_MOVE_DISTANCE = 8**  
**local AUTO_SIT_CHECK_INTERVAL = 0.25**  
  
**-- BOOST CONFIG**  
  
**local BOOST_POWER = 180**  
**local MIN_BOOST = 10**  
**local MAX_BOOST = 1000**  
**local BOOST_STEP = 20**  
**local BOOST_ACCELERATION = 90**  
  
**--==================================================**  
**-- BRAINROT CONFIG**  
**--==================================================**  
  
**local ANOMALY_SCAN_INTERVAL = 1**  
  
**--==================================================**  
**-- CHECKPOINTS**  
**--==================================================**  
  
**local Checkpoints = {**  
**	[1] = Vector3.new(1354.018, 5.196, -1610.839),**  
**	[2] = Vector3.new(1409.411, 5.198, -1244.700),**  
**	[3] = Vector3.new(1326.083, 5.191, -879.854),**  
**	[4] = Vector3.new(947.526, 5.195, -690.536),**  
**	[5] = Vector3.new(900.147, 5.176, -400.752),**  
**	[6] = Vector3.new(1208.585, 5.195, 142.419),**  
**	[7] = Vector3.new(1053.696, 5.190, 792.159),**  
**	[8] = Vector3.new(488.106, 5.170, 1208.662),**  
**	[9] = Vector3.new(-155.060, 5.180, 1256.232),**  
**	[10] = Vector3.new(-615.926, 5.181, 1522.459),**  
**	[11] = Vector3.new(-1754.433, 5.173, 1822.249),**  
**	[12] = Vector3.new(-1536.627, 5.180, 879.208),**  
**	[13] = Vector3.new(-804.644, 5.192, 675.503),**  
**	[14] = Vector3.new(-579.046, 5.193, -424.864),**  
**	[15] = Vector3.new(-1169.951, 5.187, -851.052),**  
**	[16] = Vector3.new(-1471.652, 5.198, -1792.950),**  
**	[17] = Vector3.new(-1252.805, 5.223, -2254.494),**  
**	[18] = Vector3.new(-1123.502, 5.186, -2194.548),**  
**	[19] = Vector3.new(-1116.742, 5.197, -1937.708),**  
**	[20] = Vector3.new(-1202.803, 5.191, -1710.053),**  
**	[21] = Vector3.new(-1115.582, 5.192, -1620.919),**  
**	[22] = Vector3.new(-262.898, 6.625, -1615.175),**  
**	[23] = Vector3.new(-191.271, 5.207, -1611.967)**  
**}**  
  
**local TOTAL_CP = #Checkpoints**  
  
**--==================================================**  
**-- STATE**  
**--==================================================**  
  
**local Running = false**  
**local Closed = false**  
  
**local SessionStartTime = tick()**  
  
**local Immortal = true**  
**local AntiRagdoll = true**  
**local AutoSit = false**  
  
**local ShowNotifications = true**  
**local ShowStatus = true**  
  
**local CurrentCP = 0**  
**local TotalLaps = 0**  
  
**local SessionEarned = 0**  
**local LastMoney = nil**  
**local MoneyObject = nil**  
**local MoneyConnection = nil**  
  
**local TotalRaceSeconds = 0**  
**local LastLapTime = 0**  
  
**local Character**  
**local Humanoid**  
**local Root**  
  
**local LastSeat = nil**  
  
**local ImmortalConnections = {}**  
**local AntiRagdollConnections = {}**  
  
**--==================================================**  
**-- BOOST STATE**  
**--==================================================**  
  
**local BoostHeld = false**  
**local BoostButtonVisible = false**  
**local ExternalBoostSwitchEnabled = false**  
**local ActiveBoostInput = nil**  
  
**local BoostButton**  
**local ExternalBoostSwitch**  
  
**local GetVehicle**  
  
**--==================================================**  
**-- BRAINROT STATE**  
**--==================================================**  
  
**local AnomalyTarget = nil**  
**local AnomalyMarkerEnabled = false**  
**local AnomalyLastScan = 0**  
  
**local BrainrotStatusText**  
**local BrainrotTargetText**  
**local BrainrotDistanceText**  
  
**--==================================================**  
**-- HELPERS**  
**--==================================================**  
  
**local function Corner(obj, radius)**  
**	local c = Instance.new("UICorner")**  
**	c.CornerRadius = UDim.new(0, radius or 8)**  
**	c.Parent = obj**  
**	return c**  
**end**  
  
**local function Stroke(obj, color, thickness)**  
**	local s = Instance.new("UIStroke")**  
**	s.Color = color**  
**	s.Thickness = thickness or 1**  
**	s.Parent = obj**  
**	return s**  
**end**  
  
**local function Label(parent, text, size, pos, font, color)**  
**	local l = Instance.new("TextLabel")**  
**	l.BackgroundTransparency = 1**  
**	l.Text = text**  
**	l.TextSize = size or 14**  
**	l.Font = font or Enum.Font.Gotham**  
**	l.TextColor3 = color or C.WHITE**  
**	l.Position = pos or UDim2.new()**  
**	l.Size = UDim2.new(1,0,0,24)**  
**	l.TextXAlignment = Enum.TextXAlignment.Left**  
**	l.Parent = parent**  
**	return l**  
**end**  
  
**local function Button(parent, text, size, pos)**  
**	local b = Instance.new("TextButton")**  
**	b.BackgroundColor3 = C.CARD**  
**	b.Text = text**  
**	b.TextColor3 = C.WHITE**  
**	b.TextSize = 13**  
**	b.Font = Enum.Font.GothamBold**  
**	b.Size = size**  
**	b.Position = pos**  
**	b.AutoButtonColor = false**  
**	b.Parent = parent**  
**	Corner(b,8)**  
**	Stroke(b,Color3.fromRGB(55,55,55),1)**  
**	b.MouseEnter:Connect(function()**  
**		b.BackgroundColor3 = Color3.fromRGB(42,42,42)**  
**	end)**  
**	b.MouseLeave:Connect(function()**  
**		b.BackgroundColor3 = C.CARD**  
**	end)**  
**	return b**  
**end**  
  
**local function Card(parent, title, value, pos, size)**  
**	local f = Instance.new("Frame")**  
**	f.BackgroundColor3 = C.CARD**  
**	f.Size = size or UDim2.new(1,0,0,75)**  
**	f.Position = pos**  
**	f.Parent = parent**  
**	Corner(f,9)**  
**	Stroke(f,Color3.fromRGB(48,48,48),1)**  
**	Label(**  
**		f,**  
**		title,**  
**		11,**  
**		UDim2.new(0,12,0,8),**  
**		Enum.Font.GothamMedium,**  
**		C.GRAY**  
**	)**  
**	local v = Label(**  
**		f,**  
**		value,**  
**		18,**  
**		UDim2.new(0,12,0,31),**  
**		Enum.Font.GothamBold,**  
**		C.WHITE**  
**	)**  
**	return f,nil,v**  
**end**  
  
**local function MakeToggle(parent,title,pos,callback,default)**  
**	local b = Button(**  
**		parent,**  
**		"",**  
**		UDim2.new(1,-20,0,42),**  
**		pos**  
**	)**  
**	local txt = Label(**  
**		b,**  
**		title,**  
**		13,**  
**		UDim2.new(0,12,0,9),**  
**		Enum.Font.GothamMedium,**  
**		C.WHITE**  
**	)**  
**	txt.Size = UDim2.new(0.7,0,0,24)**  
**	local state = Label(**  
**		b,**  
**		"OFF",**  
**		12,**  
**		UDim2.new(1,-65,0,9),**  
**		Enum.Font.GothamBold,**  
**		C.GRAY**  
**	)**  
**	state.Size = UDim2.new(0,50,0,24)**  
**	state.TextXAlignment = Enum.TextXAlignment.Right**  
**	local enabled = default == true**  
**	local function SetState(value)**  
**		enabled = value**  
**		if enabled then**  
**			state.Text = "ON"**  
**			state.TextColor3 = C.GREEN**  
**		else**  
**			state.Text = "OFF"**  
**			state.TextColor3 = C.GRAY**  
**		end**  
**	end**  
**	SetState(enabled)**  
**	b.MouseButton1Click:Connect(function()**  
**		SetState(not enabled)**  
**		if callback then**  
**			callback(enabled)**  
**		end**  
**	end)**  
**	if callback then**  
**		callback(enabled)**  
**	end**  
**	return {**  
**		Button = b,**  
**		Set = SetState,**  
**		Get = function()**  
**			return enabled**  
**		end**  
**	}**  
**end**  
  
**--==================================================**  
**-- GUI**  
**--==================================================**  
  
**local GUI = Instance.new("ScreenGui")**  
**GUI.Name = "DDS_HUB_V22"**  
**GUI.ResetOnSpawn = false**  
**GUI.IgnoreGuiInset = true**  
**GUI.DisplayOrder = 999999**  
**GUI.ZIndexBehavior = Enum.ZIndexBehavior.Global**  
**GUI.Parent = PlayerGui**  
  
**local Main = Instance.new("Frame")**  
**Main.Name = "Main"**  
**Main.Size = UDim2.new(0,620,0,390)**  
**Main.Position = UDim2.new(0.5,-310,0.5,-195)**  
**Main.BackgroundColor3 = C.BG**  
**Main.Parent = GUI**  
  
**Corner(Main,12)**  
**Stroke(Main,C.GOLD,1.5)**  
  
**--==================================================**  
**-- TOP BAR**  
**--==================================================**  
  
**local Top = Instance.new("Frame")**  
**Top.Size = UDim2.new(1,0,0,42)**  
**Top.BackgroundColor3 = C.PANEL**  
**Top.Parent = Main**  
  
**Corner(Top,12)**  
  
**local TopFix = Instance.new("Frame")**  
**TopFix.Size = UDim2.new(1,0,0,12)**  
**TopFix.Position = UDim2.new(0,0,1,-12)**  
**TopFix.BackgroundColor3 = C.PANEL**  
**TopFix.BorderSizePixel = 0**  
**TopFix.Parent = Top**  
  
**local Title = Label(**  
**	Top,**  
**	"DDS HUB",**  
**	17,**  
**	UDim2.new(0,15,0,9),**  
**	Enum.Font.GothamBold,**  
**	C.GOLD**  
**)**  
  
**Title.Size = UDim2.new(0,200,0,25)**  
  
**local Version = Label(**  
**	Top,**  
**	"V2.2",**  
**	10,**  
**	UDim2.new(0,92,0,13),**  
**	Enum.Font.GothamBold,**  
**	C.GRAY**  
**)**  
  
**Version.Size = UDim2.new(0,50,0,20)**  
  
**local Minimize = Button(**  
**	Top,**  
**	"—",**  
**	UDim2.new(0,36,0,28),**  
**	UDim2.new(1,-83,0,7)**  
**)**  
  
**local Close = Button(**  
**	Top,**  
**	"×",**  
**	UDim2.new(0,36,0,28),**  
**	UDim2.new(1,-42,0,7)**  
**)**  
  
**Close.TextColor3 = C.RED**  
  
**--==================================================**  
**-- SIDEBAR / PAGES**  
**--==================================================**  
  
**local Side = Instance.new("Frame")**  
**Side.Size = UDim2.new(0,145,1,-42)**  
**Side.Position = UDim2.new(0,0,0,42)**  
**Side.BackgroundColor3 = C.PANEL**  
**Side.BorderSizePixel = 0**  
**Side.Parent = Main**  
  
**local Pages = {**  
**	"⌂  Trang chủ",**  
**	"**⚡**  Auto Race",**  
**	"**🚗**  Vehicle Controller",**  
**	"**🧠**  Tìm Brainrot",**  
**	"♙  Người chơi",**  
**	"▣  Thống kê",**  
**	"**⚙**  Cài đặt",**  
**	"ⓘ  Thông tin"**  
**}**  
  
**local PageButtons = {}**  
**local PageFrames = {}**  
  
**for i,name in ipairs(Pages) do**  
  
**	local b = Button(**  
**		Side,**  
**		name,**  
**		UDim2.new(1,-16,0,38),**  
**		UDim2.new(0,8,0,10+(i-1)*42)**  
**	)**  
**	b.TextXAlignment = Enum.TextXAlignment.Left**  
**	b.TextSize = 11**  
**	PageButtons[i] = b**  
**	local page = Instance.new("Frame")**  
**	page.BackgroundTransparency = 1**  
**	page.Size = UDim2.new(1,-145,1,-42)**  
**	page.Position = UDim2.new(0,145,0,42)**  
**	page.Visible = false**  
**	page.Parent = Main**  
**	PageFrames[i] = page**  
**	b.MouseButton1Click:Connect(function()**  
**		for j,p in ipairs(PageFrames) do**  
**			p.Visible = j == i**  
**		end**  
**		for j,bb in ipairs(PageButtons) do**  
**			if j == i then**  
**				bb.BackgroundColor3 = Color3.fromRGB(55,43,20)**  
**				bb.TextColor3 = C.GOLD**  
**			else**  
**				bb.BackgroundColor3 = C.CARD**  
**				bb.TextColor3 = C.WHITE**  
**			end**  
**		end**  
**	end)**  
**end**  
  
**PageFrames[1].Visible = true**  
**PageButtons[1].BackgroundColor3 = Color3.fromRGB(55,43,20)**  
**PageButtons[1].TextColor3 = C.GOLD**  
  
**--==================================================**  
**-- HOME**  
**--==================================================**  
  
**local Home = PageFrames[1]**  
  
**local _,_,HomeMoney = Card(**  
**	Home,**  
**	"SỐ TIỀN HIỆN CÓ",**  
**	"ĐANG TÌM...",**  
**	UDim2.new(0,15,0,15),**  
**	UDim2.new(0,210,0,75)**  
**)**  
  
**local _,_,HomeLaps = Card(**  
**	Home,**  
**	"TỔNG SỐ VÒNG ĐUA",**  
**	"0",**  
**	UDim2.new(0,235,0,15),**  
**	UDim2.new(0,210,0,75)**  
**)**  
  
**local _,_,HomeTime = Card(**  
**	Home,**  
**	"TỔNG THỜI GIAN",**  
**	"00:00:00",**  
**	UDim2.new(0,15,0,105),**  
**	UDim2.new(0,210,0,75)**  
**)**  
  
**local _,_,HomeStatus = Card(**  
**	Home,**  
**	"TRẠNG THÁI HIỆN TẠI",**  
**	"SẴN SÀNG",**  
**	UDim2.new(0,235,0,105),**  
**	UDim2.new(0,210,0,75)**  
**)**  
  
**local _,_,HomeEarned = Card(**  
**	Home,**  
**	"TIỀN KIẾM ĐƯỢC TRONG PHIÊN",**  
**	"0",**  
**	UDim2.new(0,15,0,195),**  
**	UDim2.new(0,430,0,75)**  
**)**  
  
**--==================================================**  
**-- AUTO RACE**  
**--==================================================**  
  
**local RacePage = PageFrames[2]**  
  
**local _,_,StatusText = Card(**  
**	RacePage,**  
**	"TRẠNG THÁI",**  
**	"SẴN SÀNG",**  
**	UDim2.new(0,15,0,15),**  
**	UDim2.new(0,210,0,70)**  
**)**  
  
**local _,_,CPText = Card(**  
**	RacePage,**  
**	"CHECKPOINT",**  
**	"0 / 23",**  
**	UDim2.new(0,235,0,15),**  
**	UDim2.new(0,210,0,70)**  
**)**  
  
**-- SPEED**  
  
**local SpeedCard = Instance.new("Frame")**  
**SpeedCard.BackgroundColor3 = C.CARD**  
**SpeedCard.Size = UDim2.new(0,430,0,85)**  
**SpeedCard.Position = UDim2.new(0,15,0,95)**  
**SpeedCard.Parent = RacePage**  
  
**Corner(SpeedCard,9)**  
**Stroke(SpeedCard,Color3.fromRGB(48,48,48),1)**  
  
**Label(**  
**	SpeedCard,**  
**	"TỐC ĐỘ",**  
**	11,**  
**	UDim2.new(0,12,0,8),**  
**	Enum.Font.GothamMedium,**  
**	C.GRAY**  
**)**  
  
**local SpeedInput = Instance.new("TextBox")**  
**SpeedInput.BackgroundColor3 = C.PANEL**  
**SpeedInput.TextColor3 = C.WHITE**  
**SpeedInput.Text = tostring(SPEED)**  
**SpeedInput.TextSize = 13**  
**SpeedInput.Font = Enum.Font.GothamBold**  
**SpeedInput.Size = UDim2.new(0,80,0,30)**  
**SpeedInput.Position = UDim2.new(1,-92,0,7)**  
**SpeedInput.ClearTextOnFocus = false**  
**SpeedInput.Parent = SpeedCard**  
  
**Corner(SpeedInput,6)**  
**Stroke(SpeedInput,C.GOLD2,1)**  
  
**local SpeedSliderBG = Instance.new("Frame")**  
**SpeedSliderBG.BackgroundColor3 = Color3.fromRGB(55,55,55)**  
**SpeedSliderBG.Size = UDim2.new(1,-24,0,7)**  
**SpeedSliderBG.Position = UDim2.new(0,12,0,51)**  
**SpeedSliderBG.Parent = SpeedCard**  
  
**Corner(SpeedSliderBG,4)**  
  
**local SpeedSliderFill = Instance.new("Frame")**  
**SpeedSliderFill.BackgroundColor3 = C.GOLD**  
**SpeedSliderFill.Size = UDim2.new(**  
**	(SPEED-MIN_SPEED)/(MAX_SPEED-MIN_SPEED),**  
**	0,**  
**	1,**  
**	0**  
**)**  
**SpeedSliderFill.Parent = SpeedSliderBG**  
  
**Corner(SpeedSliderFill,4)**  
  
**local SpeedDragging = false**  
  
**local function SetSpeed(value)**  
**	value = tonumber(value) or SPEED**  
**	value = math.clamp(math.floor(value),MIN_SPEED,MAX_SPEED)**  
**	SPEED = value**  
**	SpeedInput.Text = tostring(value)**  
**	local percent =**  
**		(value-MIN_SPEED)/(MAX_SPEED-MIN_SPEED)**  
**	SpeedSliderFill.Size =**  
**		UDim2.new(percent,0,1,0)**  
**end**  
  
**SpeedInput.FocusLost:Connect(function()**  
**	SetSpeed(SpeedInput.Text)**  
**end)**  
  
**SpeedSliderBG.InputBegan:Connect(function(input)**  
  
**	if input.UserInputType == Enum.UserInputType.MouseButton1**  
**		or input.UserInputType == Enum.UserInputType.Touch then**  
**		SpeedDragging = true**  
**		local percent = math.clamp(**  
**			(input.Position.X-SpeedSliderBG.AbsolutePosition.X)**  
**			/SpeedSliderBG.AbsoluteSize.X,**  
**			0,**  
**			1**  
**		)**  
**		SetSpeed(**  
**			MIN_SPEED+percent*(MAX_SPEED-MIN_SPEED)**  
**		)**  
**	end**  
**end)**  
  
**UIS.InputChanged:Connect(function(input)**  
  
**	if not SpeedDragging then return end**  
**	if input.UserInputType == Enum.UserInputType.MouseMovement**  
**		or input.UserInputType == Enum.UserInputType.Touch then**  
**		local percent = math.clamp(**  
**			(input.Position.X-SpeedSliderBG.AbsolutePosition.X)**  
**			/SpeedSliderBG.AbsoluteSize.X,**  
**			0,**  
**			1**  
**		)**  
**		SetSpeed(**  
**			MIN_SPEED+percent*(MAX_SPEED-MIN_SPEED)**  
**		)**  
**	end**  
**end)**  
  
**UIS.InputEnded:Connect(function(input)**  
  
**	if input.UserInputType == Enum.UserInputType.MouseButton1**  
**		or input.UserInputType == Enum.UserInputType.Touch then**  
**		SpeedDragging = false**  
**	end**  
**end)**  
  
**-- WAIT TIME**  
  
**local WaitCard = Instance.new("Frame")**  
**WaitCard.BackgroundColor3 = C.CARD**  
**WaitCard.Size = UDim2.new(0,430,0,58)**  
**WaitCard.Position = UDim2.new(0,15,0,190)**  
**WaitCard.Parent = RacePage**  
  
**Corner(WaitCard,9)**  
**Stroke(WaitCard,Color3.fromRGB(48,48,48),1)**  
  
**Label(**  
**	WaitCard,**  
**	"THỜI GIAN CHỜ",**  
**	12,**  
**	UDim2.new(0,12,0,17),**  
**	Enum.Font.GothamBold,**  
**	C.WHITE**  
**)**  
  
**local WaitInput = Instance.new("TextBox")**  
**WaitInput.BackgroundColor3 = C.PANEL**  
**WaitInput.TextColor3 = C.WHITE**  
**WaitInput.Text = tostring(WAIT_TIME)**  
**WaitInput.TextSize = 13**  
**WaitInput.Font = Enum.Font.GothamBold**  
**WaitInput.Size = UDim2.new(0,90,0,32)**  
**WaitInput.Position = UDim2.new(1,-103,0,13)**  
**WaitInput.ClearTextOnFocus = false**  
**WaitInput.Parent = WaitCard**  
  
**Corner(WaitInput,6)**  
**Stroke(WaitInput,C.GOLD2,1)**  
  
**local function GetWaitTime()**  
  
**	local value =**  
**		tonumber(WaitInput.Text)**  
**		or WAIT_TIME**  
**	value = math.max(**  
**		0,**  
**		math.floor(value)**  
**	)**  
**	WAIT_TIME = value**  
**	WaitInput.Text = tostring(value)**  
**	return value**  
**end**  
  
**WaitInput.FocusLost:Connect(function()**  
**	GetWaitTime()**  
**end)**  
  
**-- START / STOP**  
  
**local StartButton = Button(**  
**	RacePage,**  
**	"▶  BẮT ĐẦU",**  
**	UDim2.new(0,205,0,43),**  
**	UDim2.new(0,15,0,258)**  
**)**  
  
**StartButton.BackgroundColor3 =**  
**	Color3.fromRGB(25,100,50)**  
  
**local StopButton = Button(**  
**	RacePage,**  
**	"■  DỪNG",**  
**	UDim2.new(0,205,0,43),**  
**	UDim2.new(0,240,0,258)**  
**)**  
  
**StopButton.BackgroundColor3 =**  
**	Color3.fromRGB(100,30,30)**  
  
**--==================================================**  
**-- VEHICLE CONTROLLER**  
**--==================================================**  
  
**local VehiclePage = PageFrames[3]**  
  
**local _,_,BoostStatusText = Card(**  
**	VehiclePage,**  
**	"TRẠNG THÁI BOOST",**  
**	"SẴN SÀNG",**  
**	UDim2.new(0,15,0,15),**  
**	UDim2.new(0,430,0,65)**  
**)**  
  
**local BoostCard = Instance.new("Frame")**  
**BoostCard.BackgroundColor3 = C.CARD**  
**BoostCard.Size = UDim2.new(0,430,0,105)**  
**BoostCard.Position = UDim2.new(0,15,0,95)**  
**BoostCard.Parent = VehiclePage**  
  
**Corner(BoostCard,9)**  
**Stroke(BoostCard,Color3.fromRGB(48,48,48),1)**  
  
**Label(**  
**	BoostCard,**  
**	"BOOST POWER",**  
**	12,**  
**	UDim2.new(0,12,0,10),**  
**	Enum.Font.GothamBold,**  
**	C.GOLD**  
**)**  
  
**local BoostInput = Instance.new("TextBox")**  
**BoostInput.BackgroundColor3 = C.PANEL**  
**BoostInput.TextColor3 = C.WHITE**  
**BoostInput.Text = tostring(BOOST_POWER)**  
**BoostInput.TextSize = 14**  
**BoostInput.Font = Enum.Font.GothamBold**  
**BoostInput.Size = UDim2.new(0,100,0,34)**  
**BoostInput.Position = UDim2.new(0,12,0,42)**  
**BoostInput.ClearTextOnFocus = false**  
**BoostInput.Parent = BoostCard**  
  
**Corner(BoostInput,6)**  
**Stroke(BoostInput,C.GOLD2,1)**  
  
**local BoostMinus = Button(**  
**	BoostCard,**  
**	"−",**  
**	UDim2.new(0,55,0,34),**  
**	UDim2.new(0,125,0,42)**  
**)**  
  
**local BoostPlus = Button(**  
**	BoostCard,**  
**	"+",**  
**	UDim2.new(0,55,0,34),**  
**	UDim2.new(0,190,0,42)**  
**)**  
  
**local BoostRange = Label(**  
**	BoostCard,**  
**	"10 - 1000",**  
**	11,**  
**	UDim2.new(0,270,0,47),**  
**	Enum.Font.GothamMedium,**  
**	C.GRAY**  
**)**  
  
**BoostRange.Size = UDim2.new(0,120,0,24)**  
  
**local function SetBoostPower(value)**  
  
**	value =**  
**		tonumber(value)**  
**		or BOOST_POWER**  
**	value =**  
**		math.clamp(**  
**			math.floor(value),**  
**			MIN_BOOST,**  
**			MAX_BOOST**  
**		)**  
**	BOOST_POWER = value**  
**	BoostInput.Text = tostring(value)**  
**end**  
  
**BoostInput.FocusLost:Connect(function()**  
**	SetBoostPower(BoostInput.Text)**  
**end)**  
  
**BoostMinus.MouseButton1Click:Connect(function()**  
**	SetBoostPower(BOOST_POWER-BOOST_STEP)**  
**end)**  
  
**BoostPlus.MouseButton1Click:Connect(function()**  
**	SetBoostPower(BOOST_POWER+BOOST_STEP)**  
**end)**  
  
**--==================================================**  
**-- FLOATING BOOST BUTTON**  
**--==================================================**  
  
**BoostButton = Instance.new("TextButton")**  
**BoostButton.Name = "DDS_BOOST_BUTTON"**  
**BoostButton.Size = UDim2.new(0,105,0,105)**  
**BoostButton.Position = UDim2.new(1,-15,1,-15)**  
**BoostButton.AnchorPoint = Vector2.new(1,1)**  
**BoostButton.BackgroundColor3 = Color3.fromRGB(30,25,12)**  
**BoostButton.Text = "BOOST"**  
**BoostButton.TextColor3 = C.GOLD**  
**BoostButton.TextSize = 19**  
**BoostButton.Font = Enum.Font.GothamBlack**  
**BoostButton.AutoButtonColor = false**  
**BoostButton.Visible = false**  
**BoostButton.ZIndex = 100**  
**BoostButton.Parent = GUI**  
  
**Corner(BoostButton,100)**  
**Stroke(BoostButton,C.GOLD,2)**  
  
**local BoostButtonSub = Instance.new("TextLabel")**  
**BoostButtonSub.BackgroundTransparency = 1**  
**BoostButtonSub.Size = UDim2.new(1,0,0,20)**  
**BoostButtonSub.Position = UDim2.new(0,0,0.62,0)**  
**BoostButtonSub.Text = "HOLD"**  
**BoostButtonSub.TextColor3 = C.WHITE**  
**BoostButtonSub.TextSize = 10**  
**BoostButtonSub.Font = Enum.Font.GothamBold**  
**BoostButtonSub.ZIndex = 101**  
**BoostButtonSub.Parent = BoostButton**  
  
**--==================================================**  
**-- EXTERNAL BOOST SWITCH**  
**--==================================================**  
  
**ExternalBoostSwitch = Button(**  
**	GUI,**  
**	"HIỆN BOOST",**  
**	UDim2.new(0,125,0,42),**  
**	UDim2.new(1,-140,0.5,-21)**  
**)**  
  
**ExternalBoostSwitch.Name =**  
**	"DDS_EXTERNAL_BOOST_SWITCH"**  
  
**ExternalBoostSwitch.BackgroundColor3 =**  
**	Color3.fromRGB(30,25,12)**  
  
**ExternalBoostSwitch.TextColor3 =**  
**	C.GOLD**  
  
**ExternalBoostSwitch.TextSize = 12**  
**ExternalBoostSwitch.Visible = false**  
**ExternalBoostSwitch.ZIndex = 200**  
  
**Stroke(**  
**	ExternalBoostSwitch,**  
**	C.GOLD,**  
**	1.5**  
**)**  
  
**local function StopBoost()**  
  
**	BoostHeld = false**  
**	ActiveBoostInput = nil**  
**	if BoostButton and BoostButton.Parent then**  
**		BoostButton.BackgroundColor3 =**  
**			Color3.fromRGB(30,25,12)**  
**		BoostButton.TextColor3 =**  
**			C.GOLD**  
**	end**  
**	if BoostStatusText and BoostStatusText.Parent then**  
**		BoostStatusText.Text =**  
**			"SẴN SÀNG"**  
**	end**  
**end**  
  
**local function SetBoostButtonVisible(enabled)**  
  
**	BoostButtonVisible = enabled**  
**	if BoostButton then**  
**		BoostButton.Visible = enabled**  
**	end**  
**	if not enabled then**  
**		StopBoost()**  
**		BoostStatusText.Text =**  
**			"ĐANG ẨN NÚT BOOST"**  
**	else**  
**		BoostStatusText.Text =**  
**			"SẴN SÀNG"**  
**	end**  
**	if ExternalBoostSwitch then**  
**		ExternalBoostSwitch.Text =**  
**			enabled and "ẨN BOOST" or "HIỆN BOOST"**  
**	end**  
**end**  
  
**ExternalBoostSwitch.MouseButton1Click:Connect(function()**  
  
**	if not ExternalBoostSwitchEnabled then**  
**		return**  
**	end**  
**	SetBoostButtonVisible(**  
**		not BoostButtonVisible**  
**	)**  
**end)**  
  
**local ShowBoostToggle = MakeToggle(**  
**	VehiclePage,**  
**	"Bật công tắc BOOST bên ngoài",**  
**	UDim2.new(0,15,0,215),**  
**	function(enabled)**  
**		ExternalBoostSwitchEnabled =**  
**			enabled**  
**		ExternalBoostSwitch.Visible =**  
**			enabled**  
**		if not enabled then**  
**			SetBoostButtonVisible(false)**  
**		end**  
**	end,**  
**	false**  
**)**  
  
**local BoostInfo = Label(**  
**	VehiclePage,**  
**	"Bật công tắc để tạo nút điều khiển bên ngoài. Bấm nút bên ngoài để hiện/ẩn BOOST.",**  
**	11,**  
**	UDim2.new(0,18,0,275),**  
**	Enum.Font.Gotham,**  
**	C.GRAY**  
**)**  
  
**BoostInfo.Size =**  
**	UDim2.new(0,420,0,35)**  
  
**--==================================================**  
**-- BOOST INPUT**  
**--==================================================**  
  
**local function StartBoost(input)**  
  
**	if not BoostButtonVisible**  
**		or Closed then**  
**		return**  
**	end**  
**	BoostHeld = true**  
**	ActiveBoostInput = input**  
**	BoostButton.BackgroundColor3 =**  
**		Color3.fromRGB(90,60,10)**  
**	BoostButton.TextColor3 =**  
**		C.WHITE**  
**	BoostStatusText.Text =**  
**		"ĐANG BOOST"**  
**end**  
  
**BoostButton.InputBegan:Connect(function(input)**  
  
**	if input.UserInputType ==**  
**		Enum.UserInputType.MouseButton1**  
**		or input.UserInputType ==**  
**		Enum.UserInputType.Touch then**  
**		StartBoost(input)**  
**	end**  
**end)**  
  
**UIS.InputEnded:Connect(function(input)**  
  
**	if ActiveBoostInput**  
**		and input == ActiveBoostInput then**  
**		StopBoost()**  
**	elseif input.UserInputType ==**  
**		Enum.UserInputType.MouseButton1 then**  
**		StopBoost()**  
**	end**  
**end)**  
  
**--==================================================**  
**-- BRAINROT PAGE**  
**--==================================================**  
  
**local BrainrotPage = PageFrames[4]**  
  
**local _,_,BrainrotStatusValue = Card(**  
**	BrainrotPage,**  
**	"TRẠNG THÁI",**  
**	"BRAINROT KHÔNG Ở MAP NÀY",**  
**	UDim2.new(0,15,0,15),**  
**	UDim2.new(0,430,0,65)**  
**)**  
  
**BrainrotStatusText = BrainrotStatusValue**  
**BrainrotStatusText.TextSize = 15**  
  
**local _,_,BrainrotTargetValue = Card(**  
**	BrainrotPage,**  
**	"BRAINROT",**  
**	"--",**  
**	UDim2.new(0,15,0,90),**  
**	UDim2.new(0,430,0,65)**  
**)**  
  
**BrainrotTargetText = BrainrotTargetValue**  
**BrainrotTargetText.TextSize = 14**  
  
**local _,_,BrainrotDistanceValue = Card(**  
**	BrainrotPage,**  
**	"KHOẢNG CÁCH",**  
**	"--",**  
**	UDim2.new(0,15,0,165),**  
**	UDim2.new(0,430,0,65)**  
**)**  
  
**BrainrotDistanceText = BrainrotDistanceValue**  
  
**local BrainrotMarkerToggle**  
  
**BrainrotMarkerToggle = MakeToggle(**  
**	BrainrotPage,**  
**	"Hiện chấm đỏ chỉ hướng",**  
**	UDim2.new(0,15,0,240),**  
**	function(enabled)**  
**		AnomalyMarkerEnabled = enabled**  
**	end,**  
**	false**  
**)**  
  
**local BrainrotInfo = Label(**  
**	BrainrotPage,**  
**	"Chấm đỏ sẽ chỉ hướng tới Brainrot. Không dịch chuyển nhân vật.",**  
**	11,**  
**	UDim2.new(0,18,0,292),**  
**	Enum.Font.Gotham,**  
**	C.GRAY**  
**)**  
  
**BrainrotInfo.Size =**  
**	UDim2.new(0,420,0,35)**  
  
**--==================================================**  
**-- BRAINROT MARKER**  
**--==================================================**  
  
**local BrainrotMarkerOutline = Instance.new("Frame")**  
**BrainrotMarkerOutline.Name = "BrainrotMarkerOutline"**  
**BrainrotMarkerOutline.Size = UDim2.fromOffset(18,18)**  
**BrainrotMarkerOutline.AnchorPoint = Vector2.new(0.5,0.5)**  
**BrainrotMarkerOutline.BackgroundColor3 =**  
**	Color3.fromRGB(0,0,0)**  
**BrainrotMarkerOutline.BorderSizePixel = 0**  
**BrainrotMarkerOutline.Visible = false**  
**BrainrotMarkerOutline.ZIndex = 300**  
**BrainrotMarkerOutline.Parent = GUI**  
  
**Corner(BrainrotMarkerOutline,9)**  
  
**local BrainrotMarker = Instance.new("Frame")**  
**BrainrotMarker.Name = "BrainrotRedDot"**  
**BrainrotMarker.Size = UDim2.fromOffset(12,12)**  
**BrainrotMarker.Position = UDim2.fromOffset(3,3)**  
**BrainrotMarker.BackgroundColor3 =**  
**	Color3.fromRGB(255,0,0)**  
**BrainrotMarker.BorderSizePixel = 0**  
**BrainrotMarker.ZIndex = 301**  
**BrainrotMarker.Parent = BrainrotMarkerOutline**  
  
**Corner(BrainrotMarker,6)**  
  
**local BrainrotDistanceLabel = Instance.new("TextLabel")**  
**BrainrotDistanceLabel.Name = "BrainrotDistance"**  
**BrainrotDistanceLabel.Size = UDim2.fromOffset(150,25)**  
**BrainrotDistanceLabel.AnchorPoint = Vector2.new(0.5,0)**  
**BrainrotDistanceLabel.BackgroundTransparency = 1**  
**BrainrotDistanceLabel.Text = ""**  
**BrainrotDistanceLabel.TextColor3 = C.WHITE**  
**BrainrotDistanceLabel.TextStrokeColor3 = Color3.fromRGB(0,0,0)**  
**BrainrotDistanceLabel.TextStrokeTransparency = 0**  
**BrainrotDistanceLabel.Font = Enum.Font.GothamBold**  
**BrainrotDistanceLabel.TextSize = 12**  
**BrainrotDistanceLabel.Visible = false**  
**BrainrotDistanceLabel.ZIndex = 302**  
**BrainrotDistanceLabel.Parent = GUI**  
  
**--==================================================**  
**-- PLAYER**  
**--==================================================**  
  
**local PlayerPage = PageFrames[5]**  
  
**local ImmortalToggle**  
**local AntiRagdollToggle**  
**local AutoSitToggle**  
  
**ImmortalToggle = MakeToggle(**  
**	PlayerPage,**  
**	"Bất tử",**  
**	UDim2.new(0,15,0,15),**  
**	function(enabled)**  
**		Immortal = enabled**  
**	end,**  
**	true**  
**)**  
  
**AntiRagdollToggle = MakeToggle(**  
**	PlayerPage,**  
**	"Chống ngã",**  
**	UDim2.new(0,15,0,65),**  
**	function(enabled)**  
**		AntiRagdoll = enabled**  
**	end,**  
**	true**  
**)**  
  
**AutoSitToggle = MakeToggle(**  
**	PlayerPage,**  
**	"Tự động lên xe",**  
**	UDim2.new(0,15,0,115),**  
**	function(enabled)**  
**		AutoSit = enabled**  
**	end,**  
**	false**  
**)**  
  
**--==================================================**  
**-- STATISTICS**  
**--==================================================**  
  
**local StatsPage = PageFrames[6]**  
  
**local _,_,StatLaps = Card(**  
**	StatsPage,**  
**	"VÒNG ĐUA",**  
**	"0",**  
**	UDim2.new(0,15,0,15),**  
**	UDim2.new(0,210,0,60)**  
**)**  
  
**local _,_,StatMoney = Card(**  
**	StatsPage,**  
**	"TIỀN",**  
**	"ĐANG TÌM...",**  
**	UDim2.new(0,235,0,15),**  
**	UDim2.new(0,210,0,60)**  
**)**  
  
**local _,_,StatEarned = Card(**  
**	StatsPage,**  
**	"TIỀN KIẾM ĐƯỢC",**  
**	"0",**  
**	UDim2.new(0,15,0,85),**  
**	UDim2.new(0,210,0,60)**  
**)**  
  
**local _,_,StatLapTime = Card(**  
**	StatsPage,**  
**	"THỜI GIAN VÒNG ĐUA",**  
**	"--",**  
**	UDim2.new(0,235,0,85),**  
**	UDim2.new(0,210,0,60)**  
**)**  
  
**local _,_,StatTotalTime = Card(**  
**	StatsPage,**  
**	"TỔNG THỜI GIAN",**  
**	"00:00:00",**  
**	UDim2.new(0,15,0,155),**  
**	UDim2.new(0,210,0,60)**  
**)**  
  
**local _,_,StatStatus = Card(**  
**	StatsPage,**  
**	"TRẠNG THÁI",**  
**	"SẴN SÀNG",**  
**	UDim2.new(0,235,0,155),**  
**	UDim2.new(0,210,0,60)**  
**)**  
  
**--==================================================**  
**-- SETTINGS**  
**--==================================================**  
  
**local SettingsPage = PageFrames[7]**  
  
**local NotifyToggle = MakeToggle(**  
**	SettingsPage,**  
**	"Hiện thông báo",**  
**	UDim2.new(0,15,0,15),**  
**	function(enabled)**  
**		ShowNotifications = enabled**  
**	end,**  
**	true**  
**)**  
  
**local StatusToggle = MakeToggle(**  
**	SettingsPage,**  
**	"Hiện trạng thái",**  
**	UDim2.new(0,15,0,65),**  
**	function(enabled)**  
**		ShowStatus = enabled**  
**	end,**  
**	true**  
**)**  
  
**--==================================================**  
**-- INFO**  
**--==================================================**  
  
**local InfoPage = PageFrames[8]**  
  
**local InfoTitle = Label(**  
**	InfoPage,**  
**	"DDS HUB",**  
**	25,**  
**	UDim2.new(0,25,0,35),**  
**	Enum.Font.GothamBold,**  
**	C.GOLD**  
**)**  
  
**InfoTitle.Size =**  
**	UDim2.new(0,400,0,35)**  
  
**Label(**  
**	InfoPage,**  
**	"VERSION 2.2",**  
**	13,**  
**	UDim2.new(0,27,0,75),**  
**	Enum.Font.GothamBold,**  
**	C.WHITE**  
**)**  
  
**Label(**  
**	InfoPage,**  
**	"TEAM  JDM DRAG RACING | JDR",**  
**	12,**  
**	UDim2.new(0,27,0,110),**  
**	Enum.Font.GothamMedium,**  
**	C.GRAY**  
**)**  
  
**Label(**  
**	InfoPage,**  
**	"CREATOR  mamaguy9713 | bananaX",**  
**	12,**  
**	UDim2.new(0,27,0,140),**  
**	Enum.Font.GothamMedium,**  
**	C.GRAY**  
**)**  
  
**--==================================================**  
**-- CROWN**  
**--==================================================**  
  
**local Crown = Instance.new("TextButton")**  
**Crown.Size = UDim2.new(0,60,0,60)**  
**Crown.Position = UDim2.new(1,-75,1,-75)**  
**Crown.BackgroundColor3 = C.PANEL**  
**Crown.Text = "**👑**"**  
**Crown.TextSize = 29**  
**Crown.Visible = false**  
**Crown.Parent = GUI**  
  
**Corner(Crown,15)**  
**Stroke(Crown,C.GOLD,1.5)**  
  
**--==================================================**  
**-- DRAG**  
**--==================================================**  
  
**local function MakeDraggable(object,handle)**  
  
**	local dragging = false**  
**	local dragStart**  
**	local startPos**  
**	handle.InputBegan:Connect(function(input)**  
**		if input.UserInputType ==**  
**			Enum.UserInputType.MouseButton1**  
**			or input.UserInputType ==**  
**			Enum.UserInputType.Touch then**  
**			dragging = true**  
**			dragStart = input.Position**  
**			startPos = object.Position**  
**			input.Changed:Connect(function()**  
**				if input.UserInputState ==**  
**					Enum.UserInputState.End then**  
**					dragging = false**  
**				end**  
**			end)**  
**		end**  
**	end)**  
**	UIS.InputChanged:Connect(function(input)**  
**		if not dragging then return end**  
**		if input.UserInputType ==**  
**			Enum.UserInputType.MouseMovement**  
**			or input.UserInputType ==**  
**			Enum.UserInputType.Touch then**  
**			local delta =**  
**				input.Position-dragStart**  
**			object.Position =**  
**				UDim2.new(**  
**					startPos.X.Scale,**  
**					startPos.X.Offset+delta.X,**  
**					startPos.Y.Scale,**  
**					startPos.Y.Offset+delta.Y**  
**				)**  
**		end**  
**	end)**  
**end**  
  
**MakeDraggable(Main,Top)**  
  
**--==================================================**  
**-- MINIMIZE**  
**--==================================================**  
  
**Minimize.MouseButton1Click:Connect(function()**  
  
**	Main.Visible = false**  
**	Crown.Visible = true**  
**end)**  
  
**Crown.MouseButton1Click:Connect(function()**  
  
**	Main.Visible = true**  
**	Crown.Visible = false**  
**end)**  
  
**--==================================================**  
**-- CHARACTER**  
**--==================================================**  
  
**local function UpdateCharacter()**  
  
**	Character =**  
**		Player.Character**  
**	if Character then**  
**		Humanoid =**  
**			Character:FindFirstChildOfClass(**  
**				"Humanoid"**  
**			)**  
**		Root =**  
**			Character:FindFirstChild(**  
**				"HumanoidRootPart"**  
**			)**  
**	end**  
**end**  
  
**UpdateCharacter()**  
  
**Player.CharacterAdded:Connect(function()**  
  
**	task.wait(0.5)**  
**	UpdateCharacter()**  
**	AnomalyTarget = nil**  
**	AnomalyLastScan = 0**  
**	BrainrotMarkerOutline.Visible = false**  
**	BrainrotDistanceLabel.Visible = false**  
**	if BrainrotStatusText then**  
**		BrainrotStatusText.Text =**  
**			"BRAINROT KHÔNG Ở MAP NÀY"**  
**		BrainrotStatusText.TextColor3 =**  
**			C.RED**  
**	end**  
**	if BrainrotTargetText then**  
**		BrainrotTargetText.Text = "--"**  
**	end**  
**	if BrainrotDistanceText then**  
**		BrainrotDistanceText.Text = "--"**  
**	end**  
**	if Immortal then**  
**		pcall(function()**  
**			Humanoid.MaxHealth =**  
**				math.huge**  
**			Humanoid.Health =**  
**				math.huge**  
**		end)**  
**	end**  
**end)**  
  
**--==================================================**  
**-- BRAINROT FUNCTIONS**  
**--==================================================**  
  
**local function GetCharacterPosition()**  
  
**	local char =**  
**		Player.Character**  
**	if not char then**  
**		return nil**  
**	end**  
**	local root =**  
**		char:FindFirstChild(**  
**			"HumanoidRootPart"**  
**		)**  
**		or char:FindFirstChild(**  
**			"UpperTorso"**  
**		)**  
**		or char:FindFirstChild(**  
**			"Torso"**  
**		)**  
**	if root**  
**		and root:IsA("BasePart") then**  
**		return root.Position**  
**	end**  
**	return nil**  
**end**  
  
**local function GetObjectPosition(Object)**  
  
**	if not Object then**  
**		return nil**  
**	end**  
**	if Object:IsA("BasePart") then**  
**		return Object.Position**  
**	end**  
**	if Object:IsA("Model") then**  
**		local Success, Pivot =**  
**			pcall(function()**  
**				return Object:GetPivot()**  
**			end)**  
**		if Success and Pivot then**  
**			return Pivot.Position**  
**		end**  
**	end**  
**	return nil**  
**end**  
  
**local function IsWeeklyBrainrot(Object)**  
  
**	if not Object:IsA("Model") then**  
**		return false**  
**	end**  
**	if Object:GetAttribute(**  
**		"DDS_AnomalyWeekStart"**  
**	) ~= nil then**  
**		return true**  
**	end**  
**	if Object:GetAttribute(**  
**		"WeekStartUnix"**  
**	) ~= nil then**  
**		return true**  
**	end**  
**	return false**  
**end**  
  
**local function FindBrainrot()**  
  
**	local CharacterPosition =**  
**		GetCharacterPosition()**  
**	if not CharacterPosition then**  
**		return nil**  
**	end**  
**	local BestTarget = nil**  
**	local BestDistance = math.huge**  
**	for _,Object in ipairs(**  
**		Workspace:GetDescendants()**  
**	) do**  
**		if IsWeeklyBrainrot(Object) then**  
**			local Position =**  
**				GetObjectPosition(Object)**  
**			if Position then**  
**				local Distance =**  
**					(**  
**						Position**  
**						-CharacterPosition**  
**					).Magnitude**  
**				if Distance <**  
**					BestDistance then**  
**					BestDistance =**  
**						Distance**  
**					BestTarget =**  
**						Object**  
**				end**  
**			end**  
**		end**  
**	end**  
**	return BestTarget**  
**end**  
  
**local function FormatDistance(Distance)**  
  
**	if Distance >= 1000 then**  
**		return string.format(**  
**			"%.1fK studs",**  
**			Distance/1000**  
**		)**  
**	end**  
**	return string.format(**  
**		"%.0f studs",**  
**		Distance**  
**	)**  
**end**  
  
**--==================================================**  
**-- BRAINROT BACKGROUND SCANNER**  
**--==================================================**  
  
**task.spawn(function()**  
  
**	while not Closed do**  
**		local now = tick()**  
**		if now-AnomalyLastScan**  
**			>= ANOMALY_SCAN_INTERVAL then**  
**			AnomalyLastScan = now**  
**			local Target =**  
**				FindBrainrot()**  
**			AnomalyTarget =**  
**				Target**  
**			if Target then**  
**				BrainrotStatusText.Text =**  
**					"ĐÃ TÌM THẤY BRAINROT"**  
**				BrainrotStatusText.TextColor3 =**  
**					C.GREEN**  
**				BrainrotTargetText.Text =**  
**					Target.Name**  
**				local CharacterPosition =**  
**					GetCharacterPosition()**  
**				local TargetPosition =**  
**					GetObjectPosition(Target)**  
**				if CharacterPosition**  
**					and TargetPosition then**  
**					local Distance =**  
**						(**  
**							TargetPosition**  
**							-CharacterPosition**  
**						).Magnitude**  
**					BrainrotDistanceText.Text =**  
**						FormatDistance(Distance)**  
**				else**  
**					BrainrotDistanceText.Text =**  
**						"--"**  
**				end**  
**			else**  
**				BrainrotStatusText.Text =**  
**					"BRAINROT KHÔNG Ở MAP NÀY"**  
**				BrainrotStatusText.TextColor3 =**  
**					C.RED**  
**				BrainrotTargetText.Text =**  
**					"--"**  
**				BrainrotDistanceText.Text =**  
**					"--"**  
**			end**  
**		end**  
**		task.wait(0.1)**  
**	end**  
**end)**  
  
**--==================================================**  
**-- BRAINROT MARKER RENDER**  
**--==================================================**  
  
**RunService.RenderStepped:Connect(function()**  
  
**	if Closed then**  
**		return**  
**	end**  
**	if not AnomalyMarkerEnabled then**  
**		BrainrotMarkerOutline.Visible =**  
**			false**  
**		BrainrotDistanceLabel.Visible =**  
**			false**  
**		return**  
**	end**  
**	local CharacterPosition =**  
**		GetCharacterPosition()**  
**	if not CharacterPosition then**  
**		BrainrotMarkerOutline.Visible =**  
**			false**  
**		BrainrotDistanceLabel.Visible =**  
**			false**  
**		return**  
**	end**  
**	if not AnomalyTarget**  
**		or not AnomalyTarget.Parent then**  
**		BrainrotMarkerOutline.Visible =**  
**			false**  
**		BrainrotDistanceLabel.Visible =**  
**			false**  
**		return**  
**	end**  
**	local TargetPosition =**  
**		GetObjectPosition(**  
**			AnomalyTarget**  
**		)**  
**	if not TargetPosition then**  
**		BrainrotMarkerOutline.Visible =**  
**			false**  
**		BrainrotDistanceLabel.Visible =**  
**			false**  
**		return**  
**	end**  
**	local Distance =**  
**		(**  
**			TargetPosition**  
**			-CharacterPosition**  
**		).Magnitude**  
**	BrainrotDistanceLabel.Text =**  
**		FormatDistance(Distance)**  
**	local Camera =**  
**		Workspace.CurrentCamera**  
**	if not Camera then**  
**		return**  
**	end**  
**	local ScreenPosition,**  
**		OnScreen =**  
**		Camera:WorldToViewportPoint(**  
**			TargetPosition**  
**		)**  
**	local ScreenSize =**  
**		Camera.ViewportSize**  
**	if OnScreen**  
**		and ScreenPosition.Z > 0 then**  
**		BrainrotMarkerOutline.Visible =**  
**			true**  
**		BrainrotDistanceLabel.Visible =**  
**			true**  
**		BrainrotMarkerOutline.Position =**  
**			UDim2.fromOffset(**  
**				ScreenPosition.X,**  
**				ScreenPosition.Y**  
**			)**  
**		BrainrotDistanceLabel.Position =**  
**			UDim2.fromOffset(**  
**				ScreenPosition.X,**  
**				ScreenPosition.Y+12**  
**			)**  
**	else**  
**		local CenterX =**  
**			ScreenSize.X/2**  
**		local CenterY =**  
**			ScreenSize.Y/2**  
**		local X =**  
**			ScreenPosition.X**  
**		local Y =**  
**			ScreenPosition.Y**  
**		if ScreenPosition.Z < 0 then**  
**			X =**  
**				ScreenSize.X-X**  
**			Y =**  
**				ScreenSize.Y-Y**  
**		end**  
**		local DX =**  
**			X-CenterX**  
**		local DY =**  
**			Y-CenterY**  
**		if math.abs(DX) < 0.01 then**  
**			DX = 0.01**  
**		end**  
**		if math.abs(DY) < 0.01 then**  
**			DY = 0.01**  
**		end**  
**		local ScaleX =**  
**			(ScreenSize.X/2-25)**  
**			/math.abs(DX)**  
**		local ScaleY =**  
**			(ScreenSize.Y/2-25)**  
**			/math.abs(DY)**  
**		local Scale =**  
**			math.min(**  
**				ScaleX,**  
**				ScaleY**  
**			)**  
**		local EdgeX =**  
**			CenterX+DX*Scale**  
**		local EdgeY =**  
**			CenterY+DY*Scale**  
**		BrainrotMarkerOutline.Visible =**  
**			true**  
**		BrainrotDistanceLabel.Visible =**  
**			true**  
**		BrainrotMarkerOutline.Position =**  
**			UDim2.fromOffset(**  
**				EdgeX,**  
**				EdgeY**  
**			)**  
**		BrainrotDistanceLabel.Position =**  
**			UDim2.fromOffset(**  
**				EdgeX,**  
**				EdgeY+12**  
**			)**  
**	end**  
**end)**  
  
**--==================================================**  
**-- IMMORTAL**  
**--==================================================**  
  
**local function ClearImmortalConnections()**  
  
**	for _,connection in ipairs(**  
**		ImmortalConnections**  
**	) do**  
**		pcall(function()**  
**			connection:Disconnect()**  
**		end)**  
**	end**  
**	table.clear(**  
**		ImmortalConnections**  
**	)**  
**end**  
  
**local function ApplyImmortal()**  
  
**	ClearImmortalConnections()**  
**	if not Immortal then**  
**		return**  
**	end**  
**	UpdateCharacter()**  
**	if not Humanoid then**  
**		return**  
**	end**  
**	pcall(function()**  
**		Humanoid.MaxHealth =**  
**			math.huge**  
**		Humanoid.Health =**  
**			math.huge**  
**	end)**  
**	table.insert(**  
**		ImmortalConnections,**  
**		Humanoid.HealthChanged:Connect(**  
**			function()**  
**				if Immortal**  
**					and Humanoid**  
**					and Humanoid.Health <**  
**						Humanoid.MaxHealth then**  
**					pcall(function()**  
**						Humanoid.Health =**  
**							Humanoid.MaxHealth**  
**					end)**  
**				end**  
**			end**  
**		)**  
**	)**  
**end**  
  
**task.spawn(function()**  
  
**	local LastImmortal = false**  
**	while not Closed do**  
**		if Immortal**  
**			~= LastImmortal then**  
**			LastImmortal =**  
**				Immortal**  
**			if Immortal then**  
**				ApplyImmortal()**  
**			else**  
**				ClearImmortalConnections()**  
**			end**  
**		end**  
**		task.wait(0.2)**  
**	end**  
**end)**  
  
**--==================================================**  
**-- ANTI RAGDOLL**  
**--==================================================**  
  
**local function ClearAntiRagdollConnections()**  
  
**	for _,connection in ipairs(**  
**		AntiRagdollConnections**  
**	) do**  
**		pcall(function()**  
**			connection:Disconnect()**  
**		end)**  
**	end**  
**	table.clear(**  
**		AntiRagdollConnections**  
**	)**  
**end**  
  
**local function ApplyAntiRagdoll()**  
  
**	ClearAntiRagdollConnections()**  
**	if not AntiRagdoll then**  
**		return**  
**	end**  
**	UpdateCharacter()**  
**	if not Humanoid then**  
**		return**  
**	end**  
**	pcall(function()**  
**		Humanoid:SetStateEnabled(**  
**			Enum.HumanoidStateType.Ragdoll,**  
**			false**  
**		)**  
**		Humanoid:SetStateEnabled(**  
**			Enum.HumanoidStateType.FallingDown,**  
**			false**  
**		)**  
**		Humanoid:SetStateEnabled(**  
**			Enum.HumanoidStateType.Physics,**  
**			false**  
**		)**  
**	end)**  
**	table.insert(**  
**		AntiRagdollConnections,**  
**		Humanoid.StateChanged:Connect(**  
**			function(_,newState)**  
**				if not AntiRagdoll then**  
**					return**  
**				end**  
**				if newState ==**  
**					Enum.HumanoidStateType.Ragdoll**  
**					or newState ==**  
**					Enum.HumanoidStateType.FallingDown**  
**					or newState ==**  
**					Enum.HumanoidStateType.Physics then**  
**					pcall(function()**  
**						Humanoid:ChangeState(**  
**							Enum.HumanoidStateType.GettingUp**  
**						)**  
**					end)**  
**				end**  
**			end**  
**		)**  
**	)**  
**end**  
  
**task.spawn(function()**  
  
**	local LastAnti = false**  
**	while not Closed do**  
**		if AntiRagdoll**  
**			~= LastAnti then**  
**			LastAnti =**  
**				AntiRagdoll**  
**			if AntiRagdoll then**  
**				ApplyAntiRagdoll()**  
**			else**  
**				ClearAntiRagdollConnections()**  
**			end**  
**		end**  
**		task.wait(0.25)**  
**	end**  
**end)**  
  
**--==================================================**  
**-- AUTO SIT**  
**--==================================================**  
  
**local function IsSeat(obj)**  
  
**	return obj**  
**		and (**  
**			obj:IsA("Seat")**  
**			or obj:IsA("VehicleSeat")**  
**		)**  
**end**  
  
**local function IsSeatValid(seat)**  
  
**	return seat**  
**		and seat.Parent**  
**		and seat:IsDescendantOf(**  
**			workspace**  
**		)**  
**end**  
  
**local function FindSeatPrompt(seat)**  
  
**	if not seat then**  
**		return nil**  
**	end**  
**	return seat:FindFirstChildWhichIsA(**  
**		"ProximityPrompt",**  
**		true**  
**	)**  
**end**  
  
**local function FindNearestSeat()**  
  
**	UpdateCharacter()**  
**	if not Root then**  
**		return nil**  
**	end**  
**	local nearest = nil**  
**	local nearestDistance =**  
**		AUTO_SIT_SEARCH_DISTANCE**  
**	for _,obj in ipairs(**  
**		workspace:GetDescendants()**  
**	) do**  
**		if IsSeat(obj) then**  
**			local distance =**  
**				(**  
**					obj.Position**  
**					-Root.Position**  
**				).Magnitude**  
**			if distance <=**  
**				nearestDistance then**  
**				nearest =**  
**					obj**  
**				nearestDistance =**  
**					distance**  
**			end**  
**		end**  
**	end**  
**	return nearest**  
**end**  
  
**task.spawn(function()**  
  
**	while not Closed do**  
**		if AutoSit then**  
**			UpdateCharacter()**  
**			if Humanoid**  
**				and Root then**  
**				if Humanoid.SeatPart then**  
**					LastSeat =**  
**						Humanoid.SeatPart**  
**				else**  
**					local seat**  
**					if IsSeatValid(**  
**						LastSeat**  
**					) then**  
**						seat =**  
**							LastSeat**  
**					else**  
**						seat =**  
**							FindNearestSeat()**  
**					end**  
**					if seat then**  
**						local distance =**  
**							(**  
**								seat.Position**  
**								-Root.Position**  
**							).Magnitude**  
**						if distance >**  
**							AUTO_SIT_MOVE_DISTANCE then**  
**							pcall(function()**  
**								Root.CFrame =**  
**									CFrame.new(**  
**										seat.Position**  
**										+Vector3.new(**  
**											0,**  
**											2.5,**  
**											0**  
**										)**  
**									)**  
**							end)**  
**						else**  
**							pcall(function()**  
**								seat:Sit(**  
**									Humanoid**  
**								)**  
**							end)**  
**							local prompt =**  
**								FindSeatPrompt(**  
**									seat**  
**								)**  
**							if prompt**  
**								and typeof(**  
**									fireproximityprompt**  
**								) == "function" then**  
**								pcall(function()**  
**									fireproximityprompt(**  
**										prompt**  
**									)**  
**								end)**  
**							end**  
**							LastSeat =**  
**								seat**  
**						end**  
**					end**  
**				end**  
**			end**  
**		end**  
**		task.wait(**  
**			AUTO_SIT_CHECK_INTERVAL**  
**		)**  
**	end**  
**end)**  
  
**--==================================================**  
**-- VEHICLE**  
**--==================================================**  
  
**GetVehicle = function()**  
  
**	UpdateCharacter()**  
**	if not Humanoid then**  
**		return nil**  
**	end**  
**	local seat =**  
**		Humanoid.SeatPart**  
**	if not seat then**  
**		return nil**  
**	end**  
**	local vehicle =**  
**		seat:FindFirstAncestorOfClass(**  
**			"Model"**  
**		)**  
**	if not vehicle then**  
**		return nil**  
**	end**  
**	if not vehicle.PrimaryPart then**  
**		local primary =**  
**			vehicle:FindFirstChildWhichIsA(**  
**				"BasePart",**  
**				true**  
**			)**  
**		if primary then**  
**			pcall(function()**  
**				vehicle.PrimaryPart =**  
**					primary**  
**			end)**  
**		end**  
**	end**  
**	return vehicle**  
**end**  
  
**--==================================================**  
**-- BOOST ROOT DETECTION**  
**--==================================================**  
  
**local function GetVehicleRoot(vehicle)**  
  
**	if not vehicle then**  
**		return nil**  
**	end**  
**	local root =**  
**		vehicle.PrimaryPart**  
**	if not root then**  
**		local names = {**  
**			"Chassis",**  
**			"Body",**  
**			"Main",**  
**			"Root",**  
**			"VehicleBody",**  
**			"Base",**  
**			"Drive"**  
**		}**  
**		for _,name in ipairs(**  
**			names**  
**		) do**  
**			local found =**  
**				vehicle:FindFirstChild(**  
**					name,**  
**					true**  
**				)**  
**			if found**  
**				and found:IsA(**  
**					"BasePart"**  
**				) then**  
**				root =**  
**					found**  
**				break**  
**			end**  
**		end**  
**	end**  
**	if not root then**  
**		local biggest**  
**		local biggestSize = 0**  
**		for _,obj in ipairs(**  
**			vehicle:GetDescendants()**  
**		) do**  
**			if obj:IsA("BasePart") then**  
**				local size =**  
**					obj.Size.X**  
**					*obj.Size.Y**  
**					*obj.Size.Z**  
**				if size >**  
**					biggestSize then**  
**					biggest =**  
**						obj**  
**					biggestSize =**  
**						size**  
**				end**  
**			end**  
**		end**  
**		root =**  
**			biggest**  
**	end**  
**	if root then**  
**		return root.AssemblyRootPart**  
**			or root**  
**	end**  
**	return nil**  
**end**  
  
**--==================================================**  
**-- BOOST ENGINE**  
**--==================================================**  
  
**RunService.Heartbeat:Connect(function(dt)**  
  
**	if Closed**  
**		or not BoostHeld then**  
**		return**  
**	end**  
**	local vehicle =**  
**		GetVehicle()**  
**	if not vehicle then**  
**		BoostStatusText.Text =**  
**			"KHÔNG TÌM THẤY XE"**  
**		return**  
**	end**  
**	local root =**  
**		GetVehicleRoot(**  
**			vehicle**  
**		)**  
**	if not root then**  
**		BoostStatusText.Text =**  
**			"KHÔNG TÌM THẤY ROOT"**  
**		return**  
**	end**  
**	local velocity =**  
**		root.AssemblyLinearVelocity**  
**	local horizontal =**  
**		Vector3.new(**  
**			velocity.X,**  
**			0,**  
**			velocity.Z**  
**		)**  
**	local direction**  
**	if horizontal.Magnitude > 1 then**  
**		direction =**  
**			horizontal.Unit**  
**	else**  
**		local look =**  
**			root.CFrame.LookVector**  
**		direction =**  
**			Vector3.new(**  
**				look.X,**  
**				0,**  
**				look.Z**  
**			)**  
**		if direction.Magnitude**  
**			< 0.01 then**  
**			return**  
**		end**  
**		direction =**  
**			direction.Unit**  
**	end**  
**	local currentSpeed =**  
**		horizontal.Magnitude**  
**	local newSpeed =**  
**		math.min(**  
**			currentSpeed**  
**			+BOOST_ACCELERATION*dt,**  
**			BOOST_POWER**  
**		)**  
**	local newVelocity =**  
**		direction*newSpeed**  
**	root.AssemblyLinearVelocity =**  
**		Vector3.new(**  
**			newVelocity.X,**  
**			velocity.Y,**  
**			newVelocity.Z**  
**		)**  
**end)**  
  
**--==================================================**  
**-- WAIT AREA**  
**--==================================================**  
  
**local function TeleportToWaitArea()**  
  
**	local vehicle =**  
**		GetVehicle()**  
**	if not vehicle then**  
**		return false**  
**	end**  
**	local pivot =**  
**		vehicle:GetPivot()**  
**	local rotation =**  
**		pivot-pivot.Position**  
**	local target =**  
**		Vector3.new(**  
**			WAIT_POSITION.X,**  
**			FLY_HEIGHT,**  
**			WAIT_POSITION.Z**  
**		)**  
**	pcall(function()**  
**		vehicle:PivotTo(**  
**			CFrame.new(target)**  
**			*rotation**  
**		)**  
**		if vehicle.PrimaryPart then**  
**			vehicle.PrimaryPart.AssemblyLinearVelocity =**  
**				Vector3.zero**  
**			vehicle.PrimaryPart.AssemblyAngularVelocity =**  
**				Vector3.zero**  
**		end**  
**	end)**  
**	return true**  
**end**  
  
**--==================================================**  
**-- PROGRESS**  
**--==================================================**  
  
**local function SetStatus(text)**  
  
**	if ShowStatus then**  
**		StatusText.Text =**  
**			text**  
**	else**  
**		StatusText.Text =**  
**			""**  
**	end**  
**	HomeStatus.Text =**  
**		ShowStatus**  
**		and text**  
**		or "ẨN"**  
**	StatStatus.Text =**  
**		ShowStatus**  
**		and text**  
**		or "ẨN"**  
**end**  
  
**local function UpdateProgress()**  
  
**	CPText.Text =**  
**		tostring(CurrentCP)**  
**		.." / "**  
**		..tostring(TOTAL_CP)**  
**end**  
  
**--==================================================**  
**-- NOTIFICATION**  
**--==================================================**  
  
**local NotificationHolder =**  
**	Instance.new("Frame")**  
  
**NotificationHolder.Name =**  
**	"Notifications"**  
  
**NotificationHolder.BackgroundTransparency =**  
**	1**  
  
**NotificationHolder.Size =**  
**	UDim2.new(0,300,1,-20)**  
  
**NotificationHolder.Position =**  
**	UDim2.new(1,-315,0,10)**  
  
**NotificationHolder.Parent =**  
**	GUI**  
  
**local NotificationLayout =**  
**	Instance.new("UIListLayout")**  
  
**NotificationLayout.Padding =**  
**	UDim.new(0,8)**  
  
**NotificationLayout.HorizontalAlignment =**  
**	Enum.HorizontalAlignment.Right**  
  
**NotificationLayout.VerticalAlignment =**  
**	Enum.VerticalAlignment.Top**  
  
**NotificationLayout.Parent =**  
**	NotificationHolder**  
  
**local function Notify(text)**  
  
**	if not ShowNotifications then**  
**		return**  
**	end**  
**	local box =**  
**		Instance.new("Frame")**  
**	box.BackgroundColor3 =**  
**		C.PANEL**  
**	box.Size =**  
**		UDim2.new(1,0,0,42)**  
**	box.Parent =**  
**		NotificationHolder**  
**	Corner(box,8)**  
**	Stroke(box,C.GOLD,1)**  
**	local label =**  
**		Label(**  
**			box,**  
**			text,**  
**			12,**  
**			UDim2.new(0,12,0,9),**  
**			Enum.Font.GothamBold,**  
**			C.WHITE**  
**		)**  
**	label.Size =**  
**		UDim2.new(1,-24,0,24)**  
**	task.delay(3,function()**  
**		if box**  
**			and box.Parent then**  
**			box:Destroy()**  
**		end**  
**	end)**  
**end**  
  
**--==================================================**  
**-- COUNTDOWN**  
**--==================================================**  
  
**local function WaitCountdown(**  
**	duration,**  
**	prefix**  
**)**  
  
**	duration =**  
**		math.max(**  
**			0,**  
**			tonumber(duration)**  
**			or 0**  
**		)**  
**	local start =**  
**		tick()**  
**	while Running**  
**		and not Closed do**  
**		local elapsed =**  
**			tick()-start**  
**		local remaining =**  
**			math.max(**  
**				0,**  
**				duration-elapsed**  
**			)**  
**		if remaining <= 0 then**  
**			break**  
**		end**  
**		SetStatus(**  
**			prefix**  
**			.."  "**  
**			..string.format(**  
**				"%.1f",**  
**				remaining**  
**			)**  
**			.."s"**  
**		)**  
**		task.wait(0.05)**  
**	end**  
**end**  
  
**--==================================================**  
**-- FLY**  
**--==================================================**  
  
**local function GetTargetYaw(**  
**	direction**  
**)**  
  
**	return math.atan2(**  
**		-direction.X,**  
**		-direction.Z**  
**	)**  
**end**  
  
**local function FlyTo(**  
**	target,**  
**	speedLimit**  
**)**  
  
**	local vehicle =**  
**		GetVehicle()**  
**	if not vehicle then**  
**		return false**  
**	end**  
**	speedLimit =**  
**		math.max(**  
**			MIN_SPEED,**  
**			tonumber(speedLimit)**  
**			or SPEED**  
**		)**  
**	local startTime =**  
**		tick()**  
**	while Running**  
**		and not Closed do**  
**		vehicle =**  
**			GetVehicle()**  
**		if not vehicle then**  
**			return false**  
**		end**  
**		local pivot =**  
**			vehicle:GetPivot()**  
**		local position =**  
**			pivot.Position**  
**		local targetPosition =**  
**			Vector3.new(**  
**				target.X,**  
**				FLY_HEIGHT,**  
**				target.Z**  
**			)**  
**		local flat =**  
**			Vector3.new(**  
**				targetPosition.X**  
**				-position.X,**  
**				0,**  
**				targetPosition.Z**  
**				-position.Z**  
**			)**  
**		local distance =**  
**			flat.Magnitude**  
**		if distance <=**  
**			ARRIVE_DISTANCE then**  
**			pcall(function()**  
**				vehicle:PivotTo(**  
**					CFrame.new(**  
**						targetPosition**  
**					)**  
**				)**  
**				if vehicle.PrimaryPart then**  
**					vehicle.PrimaryPart.AssemblyLinearVelocity =**  
**						Vector3.zero**  
**					vehicle.PrimaryPart.AssemblyAngularVelocity =**  
**						Vector3.zero**  
**				end**  
**			end)**  
**			return true**  
**		end**  
**		local direction =**  
**			flat.Unit**  
**		local elapsed =**  
**			tick()-startTime**  
**		local acceleration =**  
**			math.clamp(**  
**				elapsed/**  
**					ACCELERATION_TIME,**  
**				0,**  
**				1**  
**			)**  
**		local currentSpeed =**  
**			speedLimit***  
**			acceleration**  
**		local brakingDistance =**  
**			(currentSpeed***  
**				currentSpeed)**  
**			/**  
**			(**  
**				2***  
**				math.max(**  
**					speedLimit/**  
**						DECELERATION_TIME,**  
**					1**  
**				)**  
**			)**  
**		if distance <=**  
**			brakingDistance+15 then**  
**			local factor =**  
**				math.clamp(**  
**					distance/**  
**						math.max(**  
**							brakingDistance+15,**  
**							1**  
**						),**  
**					0.1,**  
**					1**  
**				)**  
**			currentSpeed =**  
**				speedLimit***  
**				factor**  
**		end**  
**		currentSpeed =**  
**			math.max(**  
**				currentSpeed,**  
**				MIN_SPEED**  
**			)**  
**		local dt =**  
**			RunService.Heartbeat:Wait()**  
**		local moveDistance =**  
**			math.min(**  
**				currentSpeed*dt,**  
**				distance**  
**			)**  
**		local newPosition =**  
**			position**  
**			+direction***  
**				moveDistance**  
**		newPosition =**  
**			Vector3.new(**  
**				newPosition.X,**  
**				FLY_HEIGHT,**  
**				newPosition.Z**  
**			)**  
**		local yaw =**  
**			GetTargetYaw(**  
**				direction**  
**			)**  
**		pcall(function()**  
**			vehicle:PivotTo(**  
**				CFrame.new(**  
**					newPosition**  
**				)**  
**				*CFrame.Angles(**  
**					0,**  
**					yaw,**  
**					0**  
**				)**  
**			)**  
**			if vehicle.PrimaryPart then**  
**				vehicle.PrimaryPart.AssemblyLinearVelocity =**  
**					Vector3.zero**  
**				vehicle.PrimaryPart.AssemblyAngularVelocity =**  
**					Vector3.zero**  
**			end**  
**		end)**  
**	end**  
**	return false**  
**end**  
  
**--==================================================**  
**-- MONEY**  
**--==================================================**  
  
**local function FormatMoney(value)**  
  
**	value =**  
**		math.floor(**  
**			tonumber(value)**  
**			or 0**  
**		)**  
**	local negative =**  
**		value < 0**  
**	if negative then**  
**		value =**  
**			math.abs(value)**  
**	end**  
**	local str =**  
**		tostring(value)**  
**	while true do**  
**		local newStr,count =**  
**			str:gsub(**  
**				"^(%d+)(%d%d%d)",**  
**				"%1.%2"**  
**			)**  
**		str =**  
**			newStr**  
**		if count == 0 then**  
**			break**  
**		end**  
**	end**  
**	if negative then**  
**		str =**  
**			"-"**  
**			..str**  
**	end**  
**	return str**  
**end**  
  
**--==================================================**  
**-- FIND RPValue**  
**--==================================================**  
  
**local function FindRPValue()**  
  
**	local pg =**  
**		Player:FindFirstChild(**  
**			"PlayerGui"**  
**		)**  
**	if pg then**  
**		for _,obj in ipairs(**  
**			pg:GetDescendants()**  
**		) do**  
**			if obj.Name ==**  
**				"RPValue" then**  
**				if obj:IsA(**  
**					"NumberValue"**  
**				)**  
**				or obj:IsA(**  
**					"IntValue"**  
**				) then**  
**					return obj**  
**				end**  
**			end**  
**		end**  
**	end**  
**	for _,obj in ipairs(**  
**		Player:GetDescendants()**  
**	) do**  
**		if obj.Name ==**  
**			"RPValue" then**  
**			if obj:IsA(**  
**				"NumberValue"**  
**			)**  
**			or obj:IsA(**  
**				"IntValue"**  
**			) then**  
**				return obj**  
**			end**  
**		end**  
**	end**  
**	return nil**  
**end**  
  
**--==================================================**  
**-- MONEY CONNECTION**  
**--==================================================**  
  
**local function DisconnectMoney()**  
  
**	if MoneyConnection then**  
**		pcall(function()**  
**			MoneyConnection:Disconnect()**  
**		end)**  
**		MoneyConnection =**  
**			nil**  
**	end**  
**end**  
  
**local function UpdateMoneyUI()**  
  
**	if not MoneyObject**  
**		or not MoneyObject.Parent then**  
**		return**  
**	end**  
**	local money =**  
**		tonumber(**  
**			MoneyObject.Value**  
**		)**  
**		or 0**  
**	local formatted =**  
**		FormatMoney(money)**  
**	HomeMoney.Text =**  
**		formatted**  
**	StatMoney.Text =**  
**		formatted**  
**	HomeEarned.Text =**  
**		FormatMoney(**  
**			SessionEarned**  
**		)**  
**	StatEarned.Text =**  
**		FormatMoney(**  
**			SessionEarned**  
**		)**  
**end**  
  
**local function ConnectMoney()**  
  
**	if MoneyObject**  
**		and MoneyObject.Parent then**  
**		return true**  
**	end**  
**	MoneyObject =**  
**		FindRPValue()**  
**	if not MoneyObject then**  
**		HomeMoney.Text =**  
**			"ĐANG TÌM..."**  
**		StatMoney.Text =**  
**			"ĐANG TÌM..."**  
**		return false**  
**	end**  
**	print(**  
**		"[DDS MONEY] FOUND:",**  
**		MoneyObject:GetFullName()**  
**	)**  
**	print(**  
**		"[DDS MONEY] VALUE:",**  
**		MoneyObject.Value**  
**	)**  
**	LastMoney =**  
**		tonumber(**  
**			MoneyObject.Value**  
**		)**  
**		or 0**  
**	UpdateMoneyUI()**  
**	DisconnectMoney()**  
**	MoneyConnection =**  
**		MoneyObject:GetPropertyChangedSignal(**  
**			"Value"**  
**		):Connect(function()**  
**			local current =**  
**				tonumber(**  
**					MoneyObject.Value**  
**				)**  
**				or 0**  
**			if LastMoney ~= nil then**  
**				local difference =**  
**					current-LastMoney**  
**				if difference > 0 then**  
**					SessionEarned +=**  
**						difference**  
**				end**  
**			end**  
**			LastMoney =**  
**				current**  
**			UpdateMoneyUI()**  
**		end)**  
**	return true**  
**end**  
  
**--==================================================**  
**-- MONEY AUTO REFRESH**  
**--==================================================**  
  
**task.spawn(function()**  
  
**	while not Closed do**  
**		if not MoneyObject**  
**			or not MoneyObject.Parent then**  
**			DisconnectMoney()**  
**			MoneyObject =**  
**				nil**  
**			LastMoney =**  
**				nil**  
**			ConnectMoney()**  
**		end**  
**		UpdateMoneyUI()**  
**		task.wait(0.25)**  
**	end**  
**end)**  
  
**--==================================================**  
**-- INITIAL MONEY SEARCH**  
**--==================================================**  
  
**task.spawn(function()**  
  
**	for i = 1,120 do**  
**		if Closed then**  
**			break**  
**		end**  
**		if ConnectMoney() then**  
**			print(**  
**				"[DDS MONEY] CONNECTED"**  
**			)**  
**			break**  
**		end**  
**		task.wait(0.5)**  
**	end**  
**end)**  
  
**--==================================================**  
**-- TIME**  
**--==================================================**  
  
**local function FormatTime(seconds)**  
  
**	seconds =**  
**		math.max(**  
**			0,**  
**			math.floor(**  
**				seconds**  
**			)**  
**		)**  
**	local h =**  
**		math.floor(**  
**			seconds/3600**  
**		)**  
**	local m =**  
**		math.floor(**  
**			(seconds%3600)/60**  
**		)**  
**	local s =**  
**		seconds%60**  
**	return string.format(**  
**		"%02d:%02d:%02d",**  
**		h,**  
**		m,**  
**		s**  
**	)**  
**end**  
  
**task.spawn(function()**  
  
**	while not Closed do**  
**		local elapsed =**  
**			tick()**  
**			-SessionStartTime**  
**		HomeTime.Text =**  
**			FormatTime(**  
**				elapsed**  
**			)**  
**		StatTotalTime.Text =**  
**			FormatTime(**  
**				elapsed**  
**			)**  
**		task.wait(0.25)**  
**	end**  
**end)**  
  
**--==================================================**  
**-- STATS UPDATE**  
**--==================================================**  
  
**task.spawn(function()**  
  
**	while not Closed do**  
**		HomeLaps.Text =**  
**			tostring(**  
**				TotalLaps**  
**			)**  
**		StatLaps.Text =**  
**			tostring(**  
**				TotalLaps**  
**			)**  
**		UpdateProgress()**  
**		task.wait(0.1)**  
**	end**  
**end)**  
  
**--==================================================**  
**-- RACE LOOP**  
**--==================================================**  
  
**local function RaceLoop()**  
  
**	while Running**  
**		and not Closed do**  
**		CurrentCP = 0**  
**		UpdateProgress()**  
**		SetStatus(**  
**			"ĐANG VỀ KHU CHỜ"**  
**		)**  
**		if not TeleportToWaitArea() then**  
**			SetStatus(**  
**				"KHÔNG TÌM THẤY XE"**  
**			)**  
**			Notify(**  
**				"Không tìm thấy xe"**  
**			)**  
**			task.wait(2)**  
**			continue**  
**		end**  
**		local currentWait =**  
**			GetWaitTime()**  
**		if currentWait > 0 then**  
**			WaitCountdown(**  
**				currentWait,**  
**				"CHỜ"**  
**			)**  
**		end**  
**		if not Running then**  
**			break**  
**		end**  
**		SetStatus(**  
**			"BẮT ĐẦU ĐUA"**  
**		)**  
**		Notify(**  
**			"Bắt đầu vòng đua"**  
**		)**  
**		local lapStart =**  
**			tick()**  
**		for i = 1,TOTAL_CP do**  
**			if not Running**  
**				or Closed then**  
**				break**  
**			end**  
**			CurrentCP =**  
**				i**  
**			UpdateProgress()**  
**			local segmentSpeed =**  
**				SPEED**  
**			if i ==**  
**				TOTAL_CP then**  
**				segmentSpeed =**  
**					FINAL_SEGMENT_SPEED**  
**			end**  
**			SetStatus(**  
**				"ĐANG ĐUA  •  CP "**  
**				..i**  
**			)**  
**			local success =**  
**				FlyTo(**  
**					Checkpoints[i],**  
**					segmentSpeed**  
**				)**  
**			if not success then**  
**				break**  
**			end**  
**		end**  
**		if Running**  
**			and CurrentCP >=**  
**				TOTAL_CP then**  
**			LastLapTime =**  
**				tick()**  
**				-lapStart**  
**			StatLapTime.Text =**  
**				string.format(**  
**					"%.1fs",**  
**					LastLapTime**  
**				)**  
**			TotalLaps +=**  
**				1**  
**			SetStatus(**  
**				"LAP COMPLETED"**  
**			)**  
**			Notify(**  
**				"Hoàn thành vòng "**  
**				..TotalLaps**  
**			)**  
**			task.wait(**  
**				AFTER_REWARD_WAIT**  
**			)**  
**			if Running then**  
**				TeleportToWaitArea()**  
**			end**  
**		end**  
**	end**  
**end**  
  
**--==================================================**  
**-- START**  
**--==================================================**  
  
**StartButton.MouseButton1Click:Connect(function()**  
  
**	if Running then**  
**		return**  
**	end**  
**	GetWaitTime()**  
**	SetSpeed(**  
**		SpeedInput.Text**  
**	)**  
**	Running =**  
**		true**  
**	CurrentCP =**  
**		0**  
**	SetStatus(**  
**		"ĐANG KHỞI ĐỘNG"**  
**	)**  
**	StartButton.Text =**  
**		"●  ĐANG CHẠY"**  
**	StartButton.BackgroundColor3 =**  
**		Color3.fromRGB(**  
**			70,70,25**  
**		)**  
**	Notify(**  
**		"Auto Race đã bật"**  
**	)**  
**	task.spawn(**  
**		RaceLoop**  
**	)**  
**end)**  
  
**--==================================================**  
**-- STOP**  
**--==================================================**  
  
**StopButton.MouseButton1Click:Connect(function()**  
  
**	Running =**  
**		false**  
**	CurrentCP =**  
**		0**  
**	SetStatus(**  
**		"ĐÃ DỪNG"**  
**	)**  
**	StartButton.Text =**  
**		"▶  BẮT ĐẦU"**  
**	StartButton.BackgroundColor3 =**  
**		Color3.fromRGB(**  
**			25,100,50**  
**		)**  
**	Notify(**  
**		"Auto Race đã dừng"**  
**	)**  
**end)**  
  
**--==================================================**  
**-- CLOSE**  
**--==================================================**  
  
**Close.MouseButton1Click:Connect(function()**  
  
**	Closed =**  
**		true**  
**	Running =**  
**		false**  
**	StopBoost()**  
**	DisconnectMoney()**  
**	ClearImmortalConnections()**  
**	ClearAntiRagdollConnections()**  
**	GUI:Destroy()**  
**end)**  
  
**--==================================================**  
**-- FINAL**  
**--==================================================**  
  
**print("DDS HUB V2.2 FULL LOADED")**  
**print("[DDS MONEY] SEARCHING RPValue...")**  
**print("[DDS] DEFAULT SPEED: 500")**  
**print("[DDS] IMMORTAL: ON")**  
**print("[DDS] ANTI RAGDOLL: ON")**  
**print("[DDS] VEHICLE CONTROLLER: READY")**  
**print("[DDS] BOOST POWER:",BOOST_POWER)**  
**print("[DDS] BRAINROT DETECTOR: READY")**  
**print("[DDS] BRAINROT MODE: NO TELEPORT")**  
**print("[DDS] SESSION TIMER STARTED")**  
