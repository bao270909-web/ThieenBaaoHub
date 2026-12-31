-- THIENBAOHUB UI Module (thay thế hàm fn20 trong script gốc của bạn)
-- Giữ nguyên toàn bộ binding: Task1, Task2, DebugLine, Currencies, Melees, LiveTime, SetText, SyncRuntimeUI, ToggleUI
-- Lưu ý: File ithquu.txt bạn gửi bị cắt ở dòng `CombatController.IsCakeMirrorOpen = function()`.
-- Gửi phần đuôi file còn lại nếu bạn muốn mình ghép thành 1 file .lua chạy full ngay!

local function fn20(arg)
  arg = arg or {}
  local startTime = arg.StartTime or os.time()
  local oldSessionTime = arg.OldSessionTime or 0
  local localPlayer3 = game:GetService("Players").LocalPlayer
  local playerGui = (type(gethui) == "function" and gethui())
    or (pcall(function() return game:GetService("CoreGui") end) and game:GetService("CoreGui"))
    or localPlayer3:WaitForChild("PlayerGui")
  local TweenService = game:GetService("TweenService")
  local UserInputService = game:GetService("UserInputService")
  local Lighting_ = game:GetService("Lighting")
  local Workspace = game:GetService("Workspace")
  local currentCamera = Workspace.CurrentCamera or Workspace:FindFirstChildOfClass("Camera")
  local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

  local Icons = {
    Target = "rbxassetid://10734977012",
    Shield = "rbxassetid://10734951847",
    Cpu = "rbxassetid://10709813383",
    Crown = "rbxassetid://10709818626",
    Coins = "rbxassetid://10709811110",
    Gem = "rbxassetid://10723396000",
    Swords = "rbxassetid://10734975692",
    ChevronDown = "rbxassetid://10709790948",
    Minus = "rbxassetid://10734896206"
  }

  local Theme = {
    IslandBg = Color3.fromRGB(13, 19, 32),
    DashboardBg = Color3.fromRGB(13, 19, 32),
    DeckBg = Color3.fromRGB(255, 255, 255),
    BorderGlass = Color3.fromRGB(165, 195, 235),
    ChampagneGold = Color3.fromRGB(255, 214, 102),
    EmeraldMint = Color3.fromRGB(72, 235, 168),
    AmberGold = Color3.fromRGB(255, 204, 77),
    VividPurple = Color3.fromRGB(192, 148, 255),
    CrystalCyan = Color3.fromRGB(96, 224, 255),
    TextPure = Color3.fromRGB(248, 251, 255),
    TextSub = Color3.fromRGB(220, 230, 244),
    ErrorRed = Color3.fromRGB(255, 102, 128),
    FontTitle = Enum.Font.GothamBold,
    FontBody = Enum.Font.GothamMedium,
    FontNumbers = Enum.Font.GothamBold,
    SpringExpand = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    SpringCollapse = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut),
    SpringBouncy = TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
    Quick = TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
  }

  local state = {
    IsOpen = false,
    ActiveTweens = setmetatable({}, {__mode = "k"}),
    Labels = {},
    CurrentIslandTask = "",
    IslandTransitionId = 0,
    LastIslandTransitionAt = 0
  }
  local api = {Instances = {}}

  local function tween(obj, props, info)
    if state.ActiveTweens[obj] then
      state.ActiveTweens[obj]:Cancel()
    end
    local t = TweenService:Create(obj, info or Theme.Quick, props)
    state.ActiveTweens[obj] = t
    t:Play()
    return t
  end

  local function cancelTween(obj)
    local t = state.ActiveTweens[obj]
    if t then
      state.ActiveTweens[obj] = nil
      t:Cancel()
    end
  end

  local function onDone(tw, expectedId, cb)
    task.spawn(function()
      local st = tw.Completed:Wait()
      if type(setthreadidentity) == "function" then
        pcall(setthreadidentity, 8)
      end
      if st == Enum.PlaybackState.Completed then
        if not expectedId or expectedId == state.IslandTransitionId then
          cb()
        end
      end
    end)
  end

  local function make(className, props)
    local inst = Instance.new(className)
    for k, v in pairs(props) do
      if type(k) ~= "number" then
        inst[k] = v
      else
        v.Parent = inst
      end
    end
    return inst
  end

  for _, root in ipairs({game:GetService("CoreGui"), playerGui}) do
    pcall(function()
      local old = root:FindFirstChild("ThienBaoHub_HUD") or root:FindFirstChild("KsHub_HUD")
      if old then old:Destroy() end
    end)
  end
  for _, name in ipairs({"ThienBaoHubBlur", "KsHubBlur"}) do
    local b = Lighting_:FindFirstChild(name)
    if b then b:Destroy() end
  end

  local ScreenGui = make("ScreenGui", {
    Name = "ThienBaoHub_HUD",
    Parent = playerGui,
    DisplayOrder = 999999,
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
  })
  if genv2 and type(genv2.KsHub) == "table" then
    genv2.KsHub.HUD = ScreenGui
  end

  local BlurEffect = make("BlurEffect", {Name = "ThienBaoHubBlur", Parent = Lighting_, Size = 0})

  local function applyStroke(target, thickness, accent)
    local stroke = make("UIStroke", {
      Name = "Stroke",
      Parent = target,
      Color = Color3.new(1, 1, 1),
      Thickness = thickness or 1.2,
      ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    })
    make("UIGradient", {
      Parent = stroke,
      Rotation = 45,
      Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.CrystalCyan),
        ColorSequenceKeypoint.new(0.5, accent or Theme.BorderGlass),
        ColorSequenceKeypoint.new(1, Theme.ChampagneGold)
      }),
      Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.18),
        NumberSequenceKeypoint.new(0.5, 0.62),
        NumberSequenceKeypoint.new(1, 0.28)
      })
    })
    return stroke
  end

  local islW, islH = (isMobile and 320 or 372), (isMobile and 34 or 36)
  local islSize = UDim2.fromOffset(islW, islH)
  local islClosedPos = UDim2.new(0.5, 0, 0, isMobile and 24 or 28)
  local dashOpenPos = UDim2.new(0.5, 0, 0.5, 0)

  local IslandBtn = make("TextButton", {
    Name = "DynamicIsland",
    Parent = ScreenGui,
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, isMobile and 8 or 10),
    Size = islSize,
    BackgroundColor3 = Theme.IslandBg,
    BackgroundTransparency = 0.22,
    Text = "",
    AutoButtonColor = false,
    ZIndex = 80,
    make("UICorner", {CornerRadius = UDim.new(1, 0)})
  })
  local islStroke = applyStroke(IslandBtn, 1.4, Theme.CrystalCyan)
  local islGrad = islStroke:FindFirstChildOfClass("UIGradient")

  local PulseRing = make("Frame", {
    Parent = IslandBtn,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0, 17, 0.5, 0),
    Size = UDim2.new(0, 9, 0, 9),
    BackgroundColor3 = Theme.EmeraldMint,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 79,
    make("UICorner", {CornerRadius = UDim.new(1, 0)})
  })
  local StatusDot = make("Frame", {
    Parent = IslandBtn,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0, 17, 0.5, 0),
    Size = UDim2.new(0, 8, 0, 8),
    BackgroundColor3 = Theme.EmeraldMint,
    BorderSizePixel = 0,
    ZIndex = 81,
    make("UICorner", {CornerRadius = UDim.new(1, 0)})
  })

  make("TextLabel", {
    Parent = IslandBtn,
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 30, 0.5, 0),
    Size = UDim2.new(0, 108, 0, 22),
    BackgroundTransparency = 1,
    Font = Theme.FontTitle,
    Text = "THIENBAOHUB",
    TextColor3 = Theme.ChampagneGold,
    TextSize = isMobile and 10.5 or 11.5,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 81
  })
  make("Frame", {
    Parent = IslandBtn,
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 142, 0.5, 0),
    Size = UDim2.new(0, 1, 0, 14),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 0.78,
    BorderSizePixel = 0,
    ZIndex = 81
  })
  local TaskClip = make("Frame", {
    Parent = IslandBtn,
    Position = UDim2.new(0, 150, 0, 0),
    Size = UDim2.new(1, -176, 1, 0),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    ZIndex = 81
  })
  local CompactTaskLabel = make("TextLabel", {
    Name = "CompactTaskLabel",
    Parent = TaskClip,
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 0, 0.5, 0),
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Font = Theme.FontBody,
    Text = "LevelFarm • Active",
    TextColor3 = Theme.TextPure,
    TextSize = isMobile and 10.5 or 11.5,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 82
  })
  local Chevron = make("ImageLabel", {
    Parent = IslandBtn,
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.new(0, 13, 0, 13),
    BackgroundTransparency = 1,
    Image = Icons.ChevronDown,
    ImageColor3 = Theme.TextSub,
    ZIndex = 82
  })

  local function pulse(col)
    PulseRing.BackgroundColor3 = col or StatusDot.BackgroundColor3
    PulseRing.Size = UDim2.new(0, 9, 0, 9)
    PulseRing.BackgroundTransparency = 0.35
    tween(PulseRing, {Size = UDim2.new(0, 26, 0, 26), BackgroundTransparency = 1}, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
  end

  local function spinBorder()
    if not islGrad then return end
    islGrad.Rotation = 45
    tween(islGrad, {Rotation = 225}, TweenInfo.new(0.6, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
  end

  local function setIslandTask(text, color)
    local t = tostring(text or "Active")
    if state.CurrentIslandTask == t then return end
    state.CurrentIslandTask = t
    state.IslandTransitionId += 1
    local id = state.IslandTransitionId
    local now = os.clock()
    if state.LastIslandTransitionAt > 0 and (now - state.LastIslandTransitionAt) < 0.65 then
      cancelTween(CompactTaskLabel)
      CompactTaskLabel.Text = t
      CompactTaskLabel.Position = UDim2.new(0, 0, 0.5, 0)
      CompactTaskLabel.TextTransparency = 0
      StatusDot.BackgroundColor3 = color or Theme.EmeraldMint
      return
    end
    state.LastIslandTransitionAt = now
    onDone(tween(CompactTaskLabel, {Position = UDim2.new(0, 0, 0.5, -16), TextTransparency = 1}, Theme.Quick), id, function()
      CompactTaskLabel.Text = t
      CompactTaskLabel.Position = UDim2.new(0, 0, 0.5, 16)
      tween(CompactTaskLabel, {Position = UDim2.new(0, 0, 0.5, 0), TextTransparency = 0}, Theme.SpringBouncy)
    end)
    pulse(color)
    spinBorder()
    if color then
      StatusDot.BackgroundColor3 = color
    end
  end

  local Dashboard = make("Frame", {
    Name = "Dashboard",
    Parent = ScreenGui,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = dashOpenPos,
    Size = UDim2.new(0, 620, 0, 448),
    BackgroundTransparency = 1,
    Visible = true,
    ZIndex = 48
  })
  local DashScale = make("UIScale", {Parent = Dashboard, Scale = 1})
  local function updateScale()
    if not ScreenGui.Parent then return end
    local vp = (currentCamera and currentCamera.ViewportSize) or Vector2.new(1280, 720)
    local sc = 1
    if isMobile or vp.X < 750 or vp.Y < 500 then
      sc = math.clamp(math.min(vp.X / 700, vp.Y / 500), 0.58, 0.84)
    end
    DashScale.Scale = sc
  end
  if currentCamera then
    currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
    updateScale()
  end

  local GlassBody = make("Frame", {
    Name = "GlassBody",
    Parent = Dashboard,
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = Theme.DashboardBg,
    BackgroundTransparency = 0.28,
    ClipsDescendants = true,
    ZIndex = 50,
    make("UICorner", {CornerRadius = UDim.new(0, 24)})
  })
  applyStroke(GlassBody, 1.5, Theme.CrystalCyan)

  local Header = make("Frame", {
    Parent = GlassBody,
    Size = UDim2.new(1, 0, 0, 46),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 0.93,
    BorderSizePixel = 0,
    ZIndex = 52,
    make("UICorner", {CornerRadius = UDim.new(0, 24)})
  })
  make("TextLabel", {
    Parent = Header,
    Position = UDim2.new(0, 18, 0, 0),
    Size = UDim2.new(0, 155, 1, 0),
    BackgroundTransparency = 1,
    Font = Theme.FontTitle,
    Text = "THIENBAOHUB",
    TextColor3 = Theme.ChampagneGold,
    TextSize = 16.5,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 53
  })
  local Badge = make("Frame", {
    Parent = Header,
    Position = UDim2.new(0, 174, 0.5, -11),
    Size = UDim2.new(0, 74, 0, 22),
    BackgroundColor3 = Theme.EmeraldMint,
    BackgroundTransparency = 0.84,
    ZIndex = 53,
    make("UICorner", {CornerRadius = UDim.new(1, 0)}),
    make("UIStroke", {Color = Theme.EmeraldMint, Thickness = 1, Transparency = 0.45})
  })
  make("TextLabel", {
    Parent = Badge,
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Font = Theme.FontTitle,
    Text = "ACTIVE",
    TextColor3 = Theme.EmeraldMint,
    TextSize = 10,
    ZIndex = 54
  })
  local MinimizeBtn = make("TextButton", {
    Parent = Header,
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.new(0, 28, 0, 28),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 0.86,
    Text = "",
    AutoButtonColor = false,
    ZIndex = 54,
    make("UICorner", {CornerRadius = UDim.new(1, 0)}),
    make("ImageLabel", {
      AnchorPoint = Vector2.new(0.5, 0.5),
      Position = UDim2.new(0.5, 0, 0.5, 0),
      Size = UDim2.new(0, 12, 0, 12),
      BackgroundTransparency = 1,
      Image = Icons.Minus,
      ImageColor3 = Theme.TextPure,
      ZIndex = 55
    })
  })

  local dragging, dragStart, startPos = false, nil, nil
  Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
      dragging, dragStart, startPos = true, input.Position, Dashboard.Position
      input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then dragging = false end
      end)
    end
  end)
  UserInputService.InputChanged:Connect(function(input)
    if dragging and state.IsOpen and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
      local d = input.Position - dragStart
      Dashboard.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
  end)

  local function card(parent, pos, size, accent)
    local c = make("Frame", {
      Parent = parent,
      Position = pos,
      Size = size,
      BackgroundColor3 = Theme.DeckBg,
      BackgroundTransparency = 0.91,
      ClipsDescendants = true,
      ZIndex = 52,
      make("UICorner", {CornerRadius = UDim.new(0, 14)})
    })
    applyStroke(c, 1.1, accent)
    return c
  end

  local ProfileCard = card(GlassBody, UDim2.new(0, 14, 0, 54), UDim2.new(1, -28, 0, 40), Theme.BorderGlass)
  make("ImageLabel", {
    Parent = ProfileCard,
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 8, 0.5, 0),
    Size = UDim2.new(0, 28, 0, 28),
    BackgroundTransparency = 1,
    Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(localPlayer3.UserId) .. "&w=150&h=150",
    ZIndex = 53,
    make("UICorner", {CornerRadius = UDim.new(1, 0)})
  })
  make("TextLabel", {
    Parent = ProfileCard,
    Position = UDim2.new(0, 44, 0, 0),
    Size = UDim2.new(0.42, -46, 1, 0),
    BackgroundTransparency = 1,
    Font = Theme.FontTitle,
    Text = tostring(localPlayer3.DisplayName) .. " (@" .. tostring(localPlayer3.Name) .. ")",
    TextColor3 = Theme.TextPure,
    TextSize = 12.5,
    TextTruncate = Enum.TextTruncate.AtEnd,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 53
  })
  local LiveTimeLbl = make("TextLabel", {
    Parent = ProfileCard,
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.new(0.56, -12, 1, 0),
    BackgroundTransparency = 1,
    Font = Theme.FontBody,
    Text = "Session: 0s | Total: 0s",
    TextColor3 = Theme.ChampagneGold,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Right,
    ZIndex = 53
  })

  local MissionCard = card(GlassBody, UDim2.new(0, 14, 0, 102), UDim2.new(0, 368, 0, 140), Theme.ChampagneGold)
  make("TextLabel", {Parent = MissionCard, Position = UDim2.new(0, 12, 0, 10), Size = UDim2.new(1, -24, 0, 20), BackgroundTransparency = 1, Font = Theme.FontTitle, Text = "MISSION CONTROL", TextColor3 = Theme.ChampagneGold, TextSize = 10.5, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
  local Task1Lbl = make("TextLabel", {Parent = MissionCard, Position = UDim2.new(0, 12, 0, 36), Size = UDim2.new(1, -24, 0, 96), BackgroundTransparency = 1, Font = Theme.FontBody, Text = "...", TextColor3 = Theme.TextPure, TextSize = 13.5, TextWrapped = true, RichText = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 53})

  local SideCol = make("Frame", {Parent = GlassBody, Position = UDim2.new(0, 390, 0, 102), Size = UDim2.new(0, 216, 0, 140), BackgroundTransparency = 1, ZIndex = 52})
  local AuxCard = card(SideCol, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 66), Theme.CrystalCyan)
  make("TextLabel", {Parent = AuxCard, Position = UDim2.new(0, 10, 0, 7), Size = UDim2.new(1, -20, 0, 14), BackgroundTransparency = 1, Font = Theme.FontTitle, Text = "AUXILIARY TASK", TextColor3 = Theme.CrystalCyan, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
  local Task2Lbl = make("TextLabel", {Parent = AuxCard, Position = UDim2.new(0, 10, 0, 24), Size = UDim2.new(1, -20, 0, 38), BackgroundTransparency = 1, Font = Theme.FontBody, Text = "None", TextColor3 = Theme.TextSub, TextSize = 11.5, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 53})

  local EngineCard = card(SideCol, UDim2.new(0, 0, 0, 74), UDim2.new(1, 0, 0, 66), Theme.EmeraldMint)
  make("TextLabel", {Parent = EngineCard, Position = UDim2.new(0, 10, 0, 7), Size = UDim2.new(1, -20, 0, 14), BackgroundTransparency = 1, Font = Theme.FontTitle, Text = "ENGINE CONTROLLER", TextColor3 = Theme.EmeraldMint, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
  local DebugLbl = make("TextLabel", {Parent = EngineCard, Position = UDim2.new(0, 10, 0, 24), Size = UDim2.new(1, -20, 0, 38), BackgroundTransparency = 1, Font = Theme.FontBody, Text = "Idle", TextColor3 = Theme.TextSub, TextSize = 12, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 53})

  local StatsRow = make("Frame", {Parent = GlassBody, Position = UDim2.new(0, 14, 0, 250), Size = UDim2.new(1, -28, 0, 72), BackgroundTransparency = 1, ZIndex = 52})
  local function statBox(x, color, icon, title, defVal)
    local box = card(StatsRow, UDim2.new(0, x, 0, 0), UDim2.new(0, 190, 1, 0), color)
    make("ImageLabel", {Parent = box, Position = UDim2.new(0, 10, 0, 9), Size = UDim2.new(0, 14, 0, 14), BackgroundTransparency = 1, Image = icon, ImageColor3 = color, ZIndex = 53})
    make("TextLabel", {Parent = box, Position = UDim2.new(0, 30, 0, 9), Size = UDim2.new(1, -38, 0, 15), BackgroundTransparency = 1, Font = Theme.FontTitle, Text = title, TextColor3 = color, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
    local val = make("TextLabel", {Parent = box, Position = UDim2.new(0, 12, 0, 32), Size = UDim2.new(1, -24, 0, 32), BackgroundTransparency = 1, Font = Theme.FontNumbers, Text = defVal, TextColor3 = Theme.TextPure, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
    return val, box
  end
  local playerLevel = statBox(0, Theme.EmeraldMint, Icons.Crown, "PLAYER LEVEL", "0")
  local beliWealth  = statBox(201, Theme.AmberGold, Icons.Coins, "BELI WEALTH", "$ 0")
  local fragments   = statBox(402, Theme.VividPurple, Icons.Gem, "FRAGMENTS", "0")

  local ArsenalCard = card(GlassBody, UDim2.new(0, 14, 0, 330), UDim2.new(1, -28, 0, 104), Theme.VividPurple)
  make("TextLabel", {Parent = ArsenalCard, Position = UDim2.new(0, 14, 0, 9), Size = UDim2.new(1, -28, 0, 14), BackgroundTransparency = 1, Font = Theme.FontTitle, Text = "COMBAT MASTERY / ARSENAL", TextColor3 = Theme.VividPurple, TextSize = 10.5, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 53})
  local MeleesLbl = make("TextLabel", {Parent = ArsenalCard, Position = UDim2.new(0, 14, 0, 28), Size = UDim2.new(1, -28, 0, 68), BackgroundTransparency = 1, Font = Theme.FontBody, Text = "Scanning melee data...", TextColor3 = Theme.TextPure, TextSize = 13, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 53})

  state.Labels.Task1 = {Lbl = Task1Lbl, Card = MissionCard}
  state.Labels.MainTextLabel = state.Labels.Task1
  state.Labels.Task2 = {Lbl = Task2Lbl, Card = AuxCard}
  state.Labels.DebugLine = {Lbl = DebugLbl, Card = EngineCard}
  state.Labels.Currencies = {Lbl = playerLevel, Card = StatsRow}
  state.Labels.Melees = {Lbl = MeleesLbl, Card = ArsenalCard}
  state.Labels.LiveTime = {Lbl = LiveTimeLbl, Card = ProfileCard}
  api.Instances = {Task1 = Task1Lbl, MainTextLabel = Task1Lbl, Task2 = Task2Lbl, DebugLine = DebugLbl, Currencies = playerLevel, Melees = MeleesLbl, LiveTime = LiveTimeLbl}

  local function setOpen(open)
    state.IsOpen = (open == true)
    if state.IsOpen then
      Dashboard.Visible = true
      Dashboard.Position = islClosedPos
      Dashboard.Size = islSize
      tween(Chevron, {Rotation = 180}, Theme.SpringBouncy)
      tween(Dashboard, {Position = dashOpenPos, Size = UDim2.new(0, 620, 0, 448)}, Theme.SpringExpand)
      tween(BlurEffect, {Size = 16}, Theme.Quick)
      pulse(Theme.ChampagneGold)
    else
      tween(Chevron, {Rotation = 0}, Theme.SpringBouncy)
      local t = tween(Dashboard, {Position = islClosedPos, Size = islSize}, Theme.SpringCollapse)
      tween(BlurEffect, {Size = 0}, Theme.Quick)
      onDone(t, nil, function()
        if not state.IsOpen then Dashboard.Visible = false end
      end)
      pulse(Theme.EmeraldMint)
    end
    spinBorder()
  end

  local function toggleUI(v) setOpen(v == nil and (not state.IsOpen) or v) end
  IslandBtn.MouseButton1Click:Connect(function() toggleUI() end)
  MinimizeBtn.MouseButton1Click:Connect(function() setOpen(false) end)
  UserInputService.InputBegan:Connect(function(input, gp)
    if ScreenGui.Parent and not gp and (input.KeyCode == Enum.KeyCode.RightControl or input.KeyCode == Enum.KeyCode.Insert) then
      toggleUI()
    end
  end)

  local function getData(name)
    local ok, val = pcall(function()
      local d = localPlayer3 and localPlayer3:FindFirstChild("Data")
      return d and d:FindFirstChild(name) and d[name].Value
    end)
    return ok and val or (ScriptStorage and ScriptStorage.PlayerData and ScriptStorage.PlayerData[name])
  end

  local lastSave = 0
  local function syncRuntimeUI()
    local sess = math.max(0, os.time() - startTime)
    local tot = sess + oldSessionTime
    if (os.time() - lastSave) >= 10 then
      lastSave = os.time()
      pcall(function() writefile("ThienBaoHub/.tdif-" .. localPlayer3.Name, tostring(tot)) end)
    end
    local sTxt = (type(DispTime) == "function" and DispTime(sess, true)) or (sess .. "s")
    local tTxt = (type(DispTime) == "function" and DispTime(tot, true)) or (tot .. "s")
    LiveTimeLbl.Text = "Session: " .. sTxt .. " | Total: " .. tTxt
    playerLevel.Text = fn19(getData("Level") or 0)
    beliWealth.Text = "$ " .. fn19(getData("Beli") or 0)
    fragments.Text = fn19(getData("Fragments") or 0)

    if ScriptStorage and ScriptStorage.Task then
      local tk = ScriptStorage.Task
      local mainTxt = tostring(tk.MainTask or "Idle")
      if tk.QuestDebug and tk.QuestDebug ~= "" then
        mainTxt ..= '\n<font color="#7DD3FC">' .. tostring(tk.QuestDebug) .. "</font>"
      end
      Task1Lbl.Text = mainTxt
      Task2Lbl.Text = tostring(tk.SideTask or "None")
      local low = tostring(tk.MainTask or "Active"):lower()
      local col = (low:find("error") or low:find("loi") or low:find("fail")) and Theme.ErrorRed
        or ((low:find("raid") or low:find("boss") or low:find("mirage") or low:find("kitsune") or low:find("v4")) and Theme.VividPurple)
        or ((low:find("hop") or low:find("wait") or low:find("server") or low:find("loading")) and Theme.AmberGold)
        or Theme.EmeraldMint
      setIslandTask(tostring(tk.MainTask or "Active"), col)
      pcall(function()
        if type(RefreshMelees) == "function" then
          local m = RefreshMelees(true)
          if m and m ~= "" then MeleesLbl.Text = tostring(m) end
        end
      end)
    end
  end

  local function setText(key, val)
    if val and val ~= "" and val ~= "n/a" then
      if api.Instances[key] then api.Instances[key].Text = tostring(val) end
      if key == "Task1" or key == "MainTextLabel" then
        setIslandTask(tostring(val):gsub("<[^>]+>", ""):match("^[^\n]+") or tostring(val), Theme.EmeraldMint)
      end
    else
      syncRuntimeUI()
    end
  end

  setOpen(true)
  api.SetText = setText
  api.SyncRuntimeUI = syncRuntimeUI
  api.ToggleUI = toggleUI
  api.ToggleInterface = toggleUI
  api.BlurManager = {}
  api.State = state
  api.GUI = ScreenGui
  return api
end
