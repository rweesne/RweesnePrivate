--[[
	Rweesne Private (v2)
	Тип: LocalScript
	Куда положить: StarterPlayer > StarterPlayerScripts
	При запуске показывается окно ключа (ключ задаётся в ACCESS_KEY).

	Функции те же: подсветка игроков через стены (Highlight + AlwaysOnTop),
	имена, дистанция, фильтр союзников, цвет команды, радуга, дальность,
	прозрачность, цвета заливки и контура.
	По умолчанию RightShift скрывает / показывает меню.
	Клавишу можно сменить на любую во вкладке Settings.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--------------------------------------------------------------------
-- ВХОД ПО КЛЮЧУ
-- Маленькое окно: вводите ключ и нажимаете Unlock. Пока ключ не введён,
-- остальной код ниже не выполняется.
--------------------------------------------------------------------
local KEY_REQUIRED = true -- false = запуск без окна ключа
local ACCESS_KEY = "1705" -- ваш ключ, поменяйте на любой другой

local function runKeyGate()
	local K = {
		Window = Color3.fromRGB(13, 13, 15),
		Item = Color3.fromRGB(27, 27, 31),
		Stroke = Color3.fromRGB(40, 40, 46),
		Text = Color3.fromRGB(240, 240, 245),
		Sub = Color3.fromRGB(125, 125, 138),
		Blue = Color3.fromRGB(10, 115, 245),
		Green = Color3.fromRGB(46, 204, 113),
		Red = Color3.fromRGB(235, 87, 87),
		White = Color3.new(1, 1, 1),
	}

	local function new(class, props, parent)
		local instance = Instance.new(class)
		for key, value in pairs(props) do
			instance[key] = value
		end
		if parent then
			instance.Parent = parent
		end
		return instance
	end

	local function rounded(parent, radius)
		return new("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
	end

	local function outline(parent, color, thickness, transparency)
		return new("UIStroke", {
			Color = color,
			Thickness = thickness or 1,
			Transparency = transparency or 0,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, parent)
	end

	local gate = new("ScreenGui", {
		Name = "RweesneKeyGate",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 100,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, PlayerGui)

	-- невидимая Modal-кнопка освобождает курсор, даже если игра его запирает
	new("TextButton", {
		Name = "MouseUnlock",
		Size = UDim2.fromOffset(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Modal = true,
	}, gate)

	local backdrop = new("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Active = true,
	}, gate)

	local card = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(300, 200),
		BackgroundColor3 = K.Window,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, backdrop)
	rounded(card, 14)
	local cardStroke = outline(card, K.Stroke, 1, 1)
	local cardScale = new("UIScale", { Scale = 0.9 }, card)

	local content = new("CanvasGroup", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		GroupTransparency = 1,
	}, card)
	rounded(content, 14)

	local accent = new("Frame", {
		Position = UDim2.fromOffset(22, 22),
		Size = UDim2.fromOffset(3, 16),
		BackgroundColor3 = K.White,
		BorderSizePixel = 0,
	}, content)
	rounded(accent, 2)

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(34, 16),
		Size = UDim2.new(1, -56, 0, 28),
		Text = "Rweesne Private",
		TextColor3 = K.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, content)

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(22, 46),
		Size = UDim2.new(1, -44, 0, 16),
		Text = "Enter your key to unlock",
		TextColor3 = K.Sub,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, content)

	local boxFrame = new("Frame", {
		Position = UDim2.fromOffset(22, 76),
		Size = UDim2.new(1, -44, 0, 40),
		BackgroundColor3 = K.Item,
		BorderSizePixel = 0,
	}, content)
	rounded(boxFrame, 10)
	local boxStroke = outline(boxFrame, K.Stroke, 1)

	local box = new("TextBox", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -28, 1, 0),
		Text = "",
		PlaceholderText = "Key",
		PlaceholderColor3 = K.Sub,
		TextColor3 = K.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
	}, boxFrame)

	local button = new("TextButton", {
		Position = UDim2.fromOffset(22, 126),
		Size = UDim2.new(1, -44, 0, 40),
		BackgroundColor3 = K.White,
		Text = "Unlock",
		TextColor3 = Color3.fromRGB(15, 15, 18),
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		AutoButtonColor = false,
		BorderSizePixel = 0,
	}, content)
	rounded(button, 10)

	local status = new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(22, 172),
		Size = UDim2.new(1, -44, 0, 16),
		Text = "",
		TextColor3 = K.Sub,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, content)

	local unlocked = false
	local finished = false
	local wrongAttempts = 0
	local lockedUntil = 0

	local function setStatus(text, color)
		status.Text = tostring(text)
		status.TextColor3 = color or K.Sub
	end

	local function shake()
		for _, offset in ipairs({ 10, -10, 7, -7, 3, 0 }) do
			local tween = TweenService:Create(card, TweenInfo.new(0.05), {
				Position = UDim2.new(0.5, offset, 0.5, 0),
			})
			tween:Play()
			tween.Completed:Wait()
		end
	end

	local function flashError()
		boxStroke.Color = K.Red
		task.delay(0.8, function()
			if not unlocked then
				TweenService:Create(boxStroke, TweenInfo.new(0.25), { Color = K.Stroke }):Play()
			end
		end)
		task.spawn(shake)
	end

	local function outro()
		local info = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(content, info, { GroupTransparency = 1 }):Play()
		TweenService:Create(card, info, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(cardStroke, info, { Transparency = 1 }):Play()
		TweenService:Create(cardScale, info, { Scale = 1.08 }):Play()
		TweenService:Create(backdrop, info, { BackgroundTransparency = 1 }):Play()
		task.delay(0.4, function()
			gate:Destroy()
			finished = true
		end)
	end

	local function submit()
		if unlocked then
			return
		end

		local now = os.clock()
		if now < lockedUntil then
			setStatus(string.format("Too many attempts. Wait %ds", math.ceil(lockedUntil - now)), K.Red)
			task.spawn(shake)
			return
		end

		local entered = string.upper((string.gsub(box.Text, "%s", "")))
		if entered == "" then
			setStatus("Enter the key first", K.Red)
			flashError()
			return
		end

		if entered == string.upper(ACCESS_KEY) then
			unlocked = true
			setStatus("Unlocked", K.Green)
			button.Text = "Unlocked"
			button.TextColor3 = K.White
			boxStroke.Color = K.Green
			TweenService:Create(button, TweenInfo.new(0.25), { BackgroundColor3 = K.Green }):Play()
			task.delay(0.7, outro)
		else
			wrongAttempts += 1
			if wrongAttempts >= 5 then
				wrongAttempts = 0
				lockedUntil = now + 10
				setStatus("Too many attempts. Wait 10s", K.Red)
			else
				setStatus("Wrong key", K.Red)
			end
			flashError()
		end
	end

	box.Focused:Connect(function()
		if not unlocked then
			TweenService:Create(boxStroke, TweenInfo.new(0.15), { Color = K.Blue }):Play()
		end
	end)
	box.FocusLost:Connect(function(enterPressed)
		if not unlocked then
			TweenService:Create(boxStroke, TweenInfo.new(0.15), { Color = K.Stroke }):Play()
		end
		if enterPressed then
			submit()
		end
	end)

	button.MouseButton1Click:Connect(submit)
	button.MouseEnter:Connect(function()
		if not unlocked then
			TweenService:Create(button, TweenInfo.new(0.12), {
				BackgroundColor3 = Color3.fromRGB(220, 220, 230),
			}):Play()
		end
	end)
	button.MouseLeave:Connect(function()
		if not unlocked then
			TweenService:Create(button, TweenInfo.new(0.12), { BackgroundColor3 = K.White }):Play()
		end
	end)

	-- появление окна
	local appear = TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(backdrop, appear, { BackgroundTransparency = 0.45 }):Play()
	TweenService:Create(card, appear, { BackgroundTransparency = 0 }):Play()
	TweenService:Create(cardStroke, appear, { Transparency = 0 }):Play()
	TweenService:Create(content, appear, { GroupTransparency = 0 }):Play()
	TweenService:Create(cardScale, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = 1,
	}):Play()

	-- ждём, пока ключ не будет введён и окно не исчезнет
	while not finished do
		task.wait(0.1)
	end
end

if KEY_REQUIRED then
	runKeyGate()
end

--------------------------------------------------------------------
-- НАСТРОЙКИ (меню меняет их на лету)
--------------------------------------------------------------------
local Settings = {
	Enabled = true,
	Names = true,
	Distance = true,
	TeamCheck = false, -- скрывать подсветку союзников
	UseTeamColor = false, -- красить по цвету команды
	Rainbow = false,
	HealthBar = true, -- полоска здоровья под именем
	HealthColor = false, -- заливка меняется от зелёного к красному по здоровью
	Weapon = true, -- название предмета в руках
	Tracers = false, -- линии от низа экрана к игрокам
	Arrows = true, -- стрелки к игрокам за пределами экрана
	MenuKey = Enum.KeyCode.RightShift, -- клавиша открытия / закрытия меню
	FreeMouse = true, -- разблокировать курсор, пока меню открыто
	Notifications = true, -- уведомления при включении / выключении функций
	MaxDistance = 500,
	FillTransparency = 0.5,
	OutlineTransparency = 0,
	FillColor = Color3.fromRGB(255, 70, 70),
	OutlineColor = Color3.fromRGB(255, 255, 255),
}

-- Статистика для панели Monitor в меню
local Stats = {
	Fps = 60,
	Tracked = 0,
	Visible = 0,
	Nearest = nil,
}

--------------------------------------------------------------------
-- СОЕДИНЕНИЯ (нужны, чтобы кнопка Unload могла всё отключить)
--------------------------------------------------------------------
local connections = {}
local unloaded = false

local function make(class, props, parent)
	local instance = Instance.new(class)
	for key, value in pairs(props) do
		instance[key] = value
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end

-- Экран для 2D-элементов (боксы, трейсеры, стрелки). Лежит ПОД меню.
local overlayGui = make("ScreenGui", {
	Name = "ESPOverlay",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = -1,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)

local function connect(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(connections, connection)
	return connection
end

--------------------------------------------------------------------
-- ПОДСВЕТКА ИГРОКОВ
--------------------------------------------------------------------
local espFolder = Instance.new("Folder")
espFolder.Name = "ESPFolder"
espFolder.Parent = PlayerGui

local tracked = {} -- [Player] = {Highlight, Billboard, Label, Character}

local function removeESP(player)
	local data = tracked[player]
	if data then
		if data.Highlight then
			data.Highlight:Destroy()
		end
		if data.Billboard then
			data.Billboard:Destroy()
		end
		for _, key in ipairs({ "Tracer", "Arrow" }) do
			if data[key] then
				data[key]:Destroy()
			end
		end
		tracked[player] = nil
	end
end

local function createESP(player, character)
	if player == LocalPlayer then
		return
	end
	removeESP(player)

	local head = character:WaitForChild("Head", 5)
	local root = character:WaitForChild("HumanoidRootPart", 5)
	if unloaded or not root or player.Character ~= character or not character.Parent then
		return
	end

	local highlight = Instance.new("Highlight")
	highlight.Name = "PlayerHighlight"
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Adornee = character
	highlight.Parent = character

	-- Инфо-панель (имя, дистанция, здоровье, оружие) - обычный 2D-элемент над боксом.
	-- Раньше был BillboardGui, но он пропадал при смене персонажей и телепортах.
	local billboard = make("Frame", {
		Name = "Info_" .. player.Name,
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(220, 54),
		Visible = false,
	}, overlayGui)

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.new(1, 0, 0, 20)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 14
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	label.Text = ""
	label.Parent = billboard

	-- полоска здоровья под именем
	local barBack = Instance.new("Frame")
	barBack.Name = "HealthBar"
	barBack.AnchorPoint = Vector2.new(0.5, 0)
	barBack.Position = UDim2.new(0.5, 0, 0, 24)
	barBack.Size = UDim2.fromOffset(90, 6)
	barBack.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
	barBack.BackgroundTransparency = 0.2
	barBack.BorderSizePixel = 0
	barBack.Parent = billboard

	local barCorner = Instance.new("UICorner")
	barCorner.CornerRadius = UDim.new(0, 3)
	barCorner.Parent = barBack

	local barStroke = Instance.new("UIStroke")
	barStroke.Color = Color3.new(0, 0, 0)
	barStroke.Thickness = 1
	barStroke.Transparency = 0.3
	barStroke.Parent = barBack

	local barFill = Instance.new("Frame")
	barFill.Name = "Fill"
	barFill.Size = UDim2.fromScale(1, 1)
	barFill.BackgroundColor3 = Color3.fromRGB(70, 230, 100)
	barFill.BorderSizePixel = 0
	barFill.Parent = barBack

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 3)
	fillCorner.Parent = barFill

	-- название оружия (предмета в руках)
	local weaponLabel = make("TextLabel", {
		Name = "Weapon",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 33),
		Size = UDim2.new(1, 0, 0, 14),
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextColor3 = Color3.fromRGB(255, 220, 120),
		TextStrokeTransparency = 0.4,
		Text = "",
	}, billboard)

	-- трейсер: линия от низа экрана
	local tracer = make("Frame", {
		Name = "Tracer_" .. player.Name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		Size = UDim2.fromOffset(0, 2),
		Visible = false,
	}, overlayGui)

	-- стрелка за экраном: шеврон ">" из двух линий + дистанция
	local arrow = make("Frame", {
		Name = "Arrow_" .. player.Name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(40, 40),
		Visible = false,
	}, overlayGui)
	local arrowRotor = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(40, 40),
		BackgroundTransparency = 1,
	}, arrow)
	local arrowBars = {}
	for _, sign in ipairs({ -1, 1 }) do
		local bar = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(24.6, 20 + sign * 4.5),
			Size = UDim2.fromOffset(14, 3),
			Rotation = -sign * 40,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
		}, arrowRotor)
		make("UICorner", { CornerRadius = UDim.new(0, 2) }, bar)
		table.insert(arrowBars, bar)
	end
	local arrowLabel = make("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 1, 0),
		Size = UDim2.fromOffset(70, 14),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextStrokeTransparency = 0.4,
		Text = "",
	}, arrow)

	tracked[player] = {
		Highlight = highlight,
		Billboard = billboard,
		Label = label,
		BarBack = barBack,
		BarFill = barFill,
		WeaponLabel = weaponLabel,
		Tracer = tracer,
		Arrow = arrow,
		ArrowRotor = arrowRotor,
		ArrowBars = arrowBars,
		ArrowLabel = arrowLabel,
		Character = character,
	}
end

local pending = {}

local function requestESP(player, character)
	if pending[player] or unloaded then
		return
	end
	pending[player] = true
	task.spawn(function()
		local ok, err = pcall(createESP, player, character)
		pending[player] = nil
		if not ok then
			warn("[PlayerHighlight] " .. tostring(err))
		end
	end)
end

local function onPlayerAdded(player)
	if player == LocalPlayer then
		return
	end
	connect(player.CharacterAdded, function(character)
		requestESP(player, character)
	end)
	connect(player.CharacterRemoving, function()
		removeESP(player)
	end)
	if player.Character then
		requestESP(player, player.Character)
	end
end

for _, player in ipairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end
connect(Players.PlayerAdded, onPlayerAdded)
connect(Players.PlayerRemoving, removeESP)

local function hideOverlay(data)
	data.Billboard.Visible = false
	data.Tracer.Visible = false
	data.Arrow.Visible = false
end

local function updateOverlay(data, root, color, distance, camera)
	local viewport = camera.ViewportSize
	local screenCenter = viewport / 2
	local position = root.Position

	local center3 = camera:WorldToViewportPoint(position)
	local top3 = camera:WorldToViewportPoint(position + Vector3.new(0, 2.9, 0))
	local bottom3 = camera:WorldToViewportPoint(position - Vector3.new(0, 3.1, 0))

	local inFront = center3.Z > 0
	local onScreen = inFront
		and center3.X >= 0
		and center3.X <= viewport.X
		and center3.Y >= 0
		and center3.Y <= viewport.Y

	-- инфо-панель над головой: имя, дистанция, здоровье, оружие
	local infoVisible = top3.Z > 0
		and (Settings.Names or Settings.Distance or Settings.HealthBar or Settings.Weapon)
	data.Billboard.Visible = infoVisible
	if infoVisible then
		data.Billboard.Position = UDim2.fromOffset(math.floor(top3.X), math.floor(top3.Y) - 6)
	end

	-- трейсер (от низа экрана к ногам игрока)
	local tracerVisible = Settings.Tracers and bottom3.Z > 0
	data.Tracer.Visible = tracerVisible
	if tracerVisible then
		local origin = Vector2.new(screenCenter.X, viewport.Y)
		local target = Vector2.new(bottom3.X, bottom3.Y)
		local delta = target - origin
		data.Tracer.Position = UDim2.fromOffset((origin.X + target.X) / 2, (origin.Y + target.Y) / 2)
		data.Tracer.Size = UDim2.fromOffset(delta.Magnitude, 2)
		data.Tracer.Rotation = math.deg(math.atan2(delta.Y, delta.X))
		data.Tracer.BackgroundColor3 = color
	end

	-- стрелка к игроку за пределами экрана
	local arrowVisible = Settings.Arrows and not onScreen
	data.Arrow.Visible = arrowVisible
	if arrowVisible then
		local direction = Vector2.new(center3.X, center3.Y) - screenCenter
		if not inFront then
			direction = -direction -- за спиной координаты зеркальные
		end
		if direction.Magnitude < 1 then
			direction = Vector2.new(0, 1)
		end
		direction = direction.Unit

		local limitX = viewport.X / 2 - 46
		local limitY = viewport.Y / 2 - 56
		local scale = math.min(
			limitX / math.max(math.abs(direction.X), 1e-4),
			limitY / math.max(math.abs(direction.Y), 1e-4)
		)
		local arrowPosition = screenCenter + direction * scale

		data.Arrow.Position = UDim2.fromOffset(arrowPosition.X, arrowPosition.Y)
		data.ArrowRotor.Rotation = math.deg(math.atan2(direction.Y, direction.X))
		for _, bar in ipairs(data.ArrowBars) do
			bar.BackgroundColor3 = color
		end
		data.ArrowLabel.Visible = Settings.Distance
		data.ArrowLabel.Text = string.format("%d m", distance)
		data.ArrowLabel.TextColor3 = color
	end
end

local reconcileTimer = 0

connect(RunService.RenderStepped, function(dt)
	Stats.Fps = Stats.Fps + (1 / math.max(dt, 0.001) - Stats.Fps) * 0.1

	-- Самовосстановление: если персонаж пересоздан, голова заменена или подсветка
	-- пропала (стриминг, телепорт в тренировку, респавн), ESP создаётся заново.
	reconcileTimer += dt
	if reconcileTimer >= 0.5 then
		reconcileTimer = 0
		for _, otherPlayer in ipairs(Players:GetPlayers()) do
			if otherPlayer ~= LocalPlayer then
				local otherCharacter = otherPlayer.Character
				if otherCharacter and otherCharacter.Parent then
					local info = tracked[otherPlayer]
					if
						info == nil
						or info.Character ~= otherCharacter
						or info.Highlight.Parent ~= otherCharacter
						or info.Billboard.Parent == nil
					then
						requestESP(otherPlayer, otherCharacter)
					end
				end
			end
		end
	end

	local myCharacter = LocalPlayer.Character
	local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
	local rainbow = Color3.fromHSV((os.clock() * 0.2) % 1, 1, 1)

	local camera = workspace.CurrentCamera
	local trackedCount, visibleCount, nearest = 0, 0, nil

	for player, data in pairs(tracked) do
		trackedCount += 1

		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")

		local visible = Settings.Enabled and root ~= nil and humanoid ~= nil and humanoid.Health > 0
		local distance = 0

		if visible and myRoot then
			distance = (root.Position - myRoot.Position).Magnitude
			if distance > Settings.MaxDistance then
				visible = false
			end
		end

		if visible and Settings.TeamCheck and player.Team ~= nil and player.Team == LocalPlayer.Team then
			visible = false
		end

		data.Highlight.Enabled = visible
		if visible then
			visibleCount += 1
			if myRoot and (nearest == nil or distance < nearest) then
				nearest = distance
			end

			local healthRatio = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
			local healthColor = Color3.fromHSV(healthRatio * 0.33, 0.85, 1) -- красный -> зелёный

			local fill = Settings.FillColor
			local outline = Settings.OutlineColor

			if Settings.Rainbow then
				fill, outline = rainbow, rainbow
			elseif Settings.HealthColor then
				fill = healthColor
			elseif Settings.UseTeamColor and player.Team then
				fill = player.TeamColor.Color
			end

			data.Highlight.FillColor = fill
			data.Highlight.OutlineColor = outline
			data.Highlight.FillTransparency = Settings.FillTransparency
			data.Highlight.OutlineTransparency = Settings.OutlineTransparency

			local text = ""
			if Settings.Names then
				text = player.DisplayName
			end
			if Settings.Distance and myRoot then
				text = text .. (text ~= "" and "  " or "") .. string.format("[%d m]", distance)
			end
			data.Label.Text = text

			data.BarBack.Visible = Settings.HealthBar
			data.BarFill.Size = UDim2.fromScale(healthRatio, 1)
			data.BarFill.BackgroundColor3 = healthColor

			-- оружие: предмет (Tool) в руках
			local tool = character:FindFirstChildOfClass("Tool")
			data.WeaponLabel.Visible = Settings.Weapon
			data.WeaponLabel.Text = tool and tool.Name or "Unarmed"
			data.WeaponLabel.TextColor3 = tool and Color3.fromRGB(255, 220, 120) or Color3.fromRGB(165, 165, 178)
			data.WeaponLabel.Position = UDim2.fromOffset(0, Settings.HealthBar and 33 or 22)

			-- боксы, трейсеры, стрелки
			if camera then
				updateOverlay(data, root, fill, distance, camera)
			else
				hideOverlay(data)
			end
		else
			hideOverlay(data)
		end
	end

	Stats.Tracked = trackedCount
	Stats.Visible = visibleCount
	Stats.Nearest = nearest
end)

--------------------------------------------------------------------
-- СТИЛЬ МЕНЮ
--------------------------------------------------------------------
local C = {
	Window = Color3.fromRGB(13, 13, 15),
	Card = Color3.fromRGB(20, 20, 23),
	Item = Color3.fromRGB(27, 27, 31),
	Stroke = Color3.fromRGB(40, 40, 46),
	Text = Color3.fromRGB(240, 240, 245),
	Sub = Color3.fromRGB(125, 125, 138),
	Blue = Color3.fromRGB(10, 115, 245),
	Green = Color3.fromRGB(46, 204, 113),
	Track = Color3.fromRGB(38, 38, 44),
	Fill = Color3.fromRGB(95, 95, 110),
	White = Color3.new(1, 1, 1),
}

local Palette = {
	Color3.fromRGB(255, 70, 70),
	Color3.fromRGB(255, 150, 50),
	Color3.fromRGB(255, 230, 60),
	Color3.fromRGB(70, 230, 100),
	Color3.fromRGB(60, 220, 230),
	Color3.fromRGB(70, 120, 255),
	Color3.fromRGB(160, 90, 255),
	Color3.fromRGB(255, 100, 200),
	Color3.fromRGB(255, 255, 255),
}

local function create(class, props, parent)
	local inst = Instance.new(class)
	for key, value in pairs(props) do
		inst[key] = value
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function corner(parent, radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function stroke(parent, color, thickness, transparency)
	return create("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local order = 0
local function nextOrder()
	order += 1
	return order
end

--------------------------------------------------------------------
-- ОКНО
--------------------------------------------------------------------
local gui = create("ScreenGui", {
	Name = "HighlightMenu",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)

local camera = workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
local WIDTH = math.clamp(viewport.X - 24, 420, 720)
local HEIGHT = math.clamp(viewport.Y - 24, 300, 520)
local TITLE_H, FOOTER_H, SIDEBAR_W = 44, 26, 170

local main = create("Frame", {
	Name = "Main",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(WIDTH, HEIGHT),
	BackgroundColor3 = C.Window,
	BorderSizePixel = 0,
	ClipsDescendants = true,
}, gui)
corner(main, 12)
local mainStroke = stroke(main, C.Stroke, 1)

-- Заголовок -------------------------------------------------------
local titleBar = create("Frame", {
	Name = "TitleBar",
	Size = UDim2.new(1, 0, 0, TITLE_H),
	BackgroundTransparency = 1,
}, main)
create("Frame", {
	Position = UDim2.new(0, 0, 1, -1),
	Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = C.Stroke,
	BorderSizePixel = 0,
}, titleBar)

local function trafficLight(x, color)
	local button = create("TextButton", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, x, 0.5, 0),
		Size = UDim2.fromOffset(13, 13),
		BackgroundColor3 = color,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
	}, titleBar)
	corner(button, 7)
	return button
end

local closeDot = trafficLight(16, Color3.fromRGB(255, 95, 86))
local minimizeDot = trafficLight(37, Color3.fromRGB(255, 189, 46))
local centerDot = trafficLight(58, Color3.fromRGB(39, 201, 63))

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(88, 0),
	Size = UDim2.new(1, -100, 1, 0),
	Text = "Rweesne Private",
	TextColor3 = C.Sub,
	Font = Enum.Font.GothamMedium,
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
}, titleBar)

-- Тело ------------------------------------------------------------
local body = create("Frame", {
	Name = "Body",
	Position = UDim2.fromOffset(0, TITLE_H),
	Size = UDim2.new(1, 0, 1, -(TITLE_H + FOOTER_H)),
	BackgroundTransparency = 1,
}, main)

local sidebar = create("Frame", {
	Name = "Sidebar",
	Size = UDim2.new(0, SIDEBAR_W, 1, 0),
	BackgroundTransparency = 1,
}, body)

create("Frame", {
	Position = UDim2.fromOffset(SIDEBAR_W, 0),
	Size = UDim2.new(0, 1, 1, 0),
	BackgroundColor3 = C.Stroke,
	BorderSizePixel = 0,
}, body)

local content = create("Frame", {
	Name = "Content",
	Position = UDim2.fromOffset(SIDEBAR_W + 1, 0),
	Size = UDim2.new(1, -(SIDEBAR_W + 1), 1, 0),
	BackgroundTransparency = 1,
	ClipsDescendants = true,
}, body)

-- Подвал ----------------------------------------------------------
local footer = create("Frame", {
	Name = "Footer",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.fromScale(0, 1),
	Size = UDim2.new(1, 0, 0, FOOTER_H),
	BackgroundTransparency = 1,
}, main)
create("Frame", {
	Size = UDim2.new(1, 0, 0, 1),
	BackgroundColor3 = C.Stroke,
	BorderSizePixel = 0,
}, footer)

local footerDot = create("Frame", {
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 16, 0.5, 0),
	Size = UDim2.fromOffset(6, 6),
	BackgroundColor3 = C.Green,
	BorderSizePixel = 0,
}, footer)
corner(footerDot, 3)

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(30, 0),
	Size = UDim2.new(0.5, -30, 1, 0),
	Text = "READY      V2.0",
	TextColor3 = C.Sub,
	Font = Enum.Font.GothamMedium,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
}, footer)

create("TextLabel", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -16, 0, 0),
	Size = UDim2.new(0.5, -16, 1, 0),
	Name = "KeyHint",
	Text = "RIGHTSHIFT   |   TOGGLE MENU",
	TextColor3 = C.Sub,
	Font = Enum.Font.GothamMedium,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Right,
}, footer)

--------------------------------------------------------------------
-- КОМПОНЕНТЫ
--------------------------------------------------------------------
--------------------------------------------------------------------
-- УВЕДОМЛЕНИЯ (всплывающие карточки в правом нижнем углу)
--------------------------------------------------------------------
local menuApi = {}

local TOAST_W, TOAST_H, TOAST_TIME, TOAST_MAX = 270, 54, 2.4, 4
local OFF_COLOR = Color3.fromRGB(235, 87, 87)

local toastArea = create("Frame", {
	Name = "Toasts",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -18, 1, -24),
	Size = UDim2.fromOffset(TOAST_W, 420),
	BackgroundTransparency = 1,
	ZIndex = 5,
}, gui)
create("UIListLayout", {
	Padding = UDim.new(0, 8),
	SortOrder = Enum.SortOrder.LayoutOrder,
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
}, toastArea)

local toastList = {}
local toastByKey = {}
local toastCounter = 0

local function toastStyle(state)
	if state == true then
		return C.Green, "ON", "Enabled"
	elseif state == false then
		return OFF_COLOR, "OFF", "Disabled"
	end
	return C.Blue, "", ""
end

-- state: true = включено, false = выключено, nil = обычное сообщение
function menuApi.notify(key, title, state, text)
	if not Settings.Notifications or menuApi.unloading then
		return
	end

	-- то же уведомление уже на экране: обновляем его, а не плодим новые
	local existing = toastByKey[key]
	if existing and existing.alive then
		existing.show(title, state, text)
		return
	end

	toastCounter += 1
	local toast = { alive = true, token = 0 }
	toastByKey[key] = toast
	table.insert(toastList, toast)

	local holder = create("Frame", {
		Name = "ToastHolder",
		Size = UDim2.fromOffset(TOAST_W, 0),
		BackgroundTransparency = 1,
		LayoutOrder = toastCounter,
	}, toastArea)

	local card = create("Frame", {
		Name = "Card",
		Position = UDim2.fromOffset(TOAST_W + 40, 0),
		Size = UDim2.fromOffset(TOAST_W, TOAST_H),
		BackgroundColor3 = C.Card,
		BorderSizePixel = 0,
	}, holder)
	corner(card, 10)
	stroke(card, C.Stroke, 1)

	local ring = create("Frame", {
		Position = UDim2.fromOffset(14, 13),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = C.Blue,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
	}, card)
	corner(ring, 14)
	local ringStroke = stroke(ring, C.Blue, 1.5)

	local dot = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(10, 10),
		BackgroundColor3 = C.Blue,
		BorderSizePixel = 0,
	}, ring)
	corner(dot, 5)
	local dotScale = create("UIScale", { Scale = 1 }, dot)

	local titleLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(54, 9),
		Size = UDim2.new(1, -120, 0, 18),
		Text = "",
		TextColor3 = C.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, card)

	local subLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(54, 28),
		Size = UDim2.new(1, -66, 0, 14),
		Text = "",
		TextColor3 = C.Sub,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, card)

	local pill = create("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -14, 0.5, 0),
		Size = UDim2.fromOffset(40, 22),
		BackgroundColor3 = C.Blue,
		BackgroundTransparency = 0.8,
		BorderSizePixel = 0,
	}, card)
	corner(pill, 11)
	local pillLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextColor3 = C.Blue,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
	}, pill)

	local progress = create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 14, 1, -4),
		Size = UDim2.new(1, -28, 0, 2),
		BackgroundColor3 = C.Blue,
		BorderSizePixel = 0,
	}, card)
	corner(progress, 1)

	function toast.dismiss()
		if not toast.alive then
			return
		end
		toast.alive = false
		if toastByKey[key] == toast then
			toastByKey[key] = nil
		end
		local index = table.find(toastList, toast)
		if index then
			table.remove(toastList, index)
		end

		TweenService:Create(card, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = UDim2.fromOffset(TOAST_W + 40, 0),
		}):Play()
		task.delay(0.24, function()
			TweenService:Create(holder, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(TOAST_W, 0),
			}):Play()
			task.delay(0.26, function()
				holder:Destroy()
			end)
		end)
	end

	function toast.show(newTitle, newState, newText)
		local color, pillText, defaultText = toastStyle(newState)

		titleLabel.Text = newTitle
		subLabel.Text = newText or defaultText
		pill.Visible = pillText ~= ""
		pillLabel.Text = pillText
		pillLabel.TextColor3 = color
		pill.BackgroundColor3 = color
		ring.BackgroundColor3 = color
		ringStroke.Color = color
		dot.BackgroundColor3 = color
		progress.BackgroundColor3 = color

		-- точка "выпрыгивает", полоска времени запускается заново
		dotScale.Scale = 0.3
		TweenService:Create(dotScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1,
		}):Play()
		progress.Size = UDim2.new(1, -28, 0, 2)
		TweenService:Create(progress, TweenInfo.new(TOAST_TIME, Enum.EasingStyle.Linear), {
			Size = UDim2.new(0, 0, 0, 2),
		}):Play()

		toast.token += 1
		local myToken = toast.token
		task.delay(TOAST_TIME, function()
			if toast.alive and toast.token == myToken then
				toast.dismiss()
			end
		end)
	end

	toast.show(title, state, text)

	-- появление: карточка выезжает справа, остальные плавно раздвигаются
	TweenService:Create(holder, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(TOAST_W, TOAST_H),
	}):Play()
	TweenService:Create(card, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.fromOffset(0, 0),
	}):Play()

	if #toastList > TOAST_MAX then
		toastList[1].dismiss()
	end
end

local sliderDragging = nil -- функция активного слайдера

-- Выбор клавиши меню
local waitingForKey = false
local keyDisplays = {} -- функции, обновляющие текст с названием клавиши

local function refreshKeyDisplays()
	for _, update in ipairs(keyDisplays) do
		update()
	end
end

local function newColumn(page, xScale, xOffset)
	local column = create("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.new(xScale, xOffset, 0, 8),
		Size = UDim2.new(0.5, -24, 1, -8),
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = C.Fill,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, page)
	create("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, column)
	-- отступы по краям: рамка (UIStroke) рисуется наружу и иначе обрезается ScrollingFrame
	create("UIPadding", {
		PaddingTop = UDim.new(0, 3),
		PaddingBottom = UDim.new(0, 12),
		PaddingLeft = UDim.new(0, 3),
		PaddingRight = UDim.new(0, 5),
	}, column)
	return column
end

local function addSection(parent, text)
	local header = create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
	}, parent)
	local bar = create("Frame", {
		Position = UDim2.fromOffset(0, 9),
		Size = UDim2.fromOffset(3, 12),
		BackgroundColor3 = C.White,
		BorderSizePixel = 0,
	}, header)
	corner(bar, 2)
	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -12, 1, 0),
		Text = string.upper(text),
		TextColor3 = Color3.fromRGB(170, 170, 182),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, header)
end

local function addCheckbox(parent, title, subtitle, key)
	local row = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = nextOrder(),
	}, parent)

	local box = create("Frame", {
		Position = UDim2.fromOffset(0, 11),
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = Settings[key] and C.Blue or C.White,
		BorderSizePixel = 0,
	}, row)
	corner(box, 5)
	local boxScale = create("UIScale", { Scale = 1 }, box)

	local check = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = Settings[key],
	}, box)
	create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(7, 12),
		Size = UDim2.fromOffset(2, 6),
		Rotation = -41,
		BackgroundColor3 = C.White,
		BorderSizePixel = 0,
	}, check)
	create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(12, 10),
		Size = UDim2.fromOffset(2, 11),
		Rotation = 39,
		BackgroundColor3 = C.White,
		BorderSizePixel = 0,
	}, check)

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(32, 4),
		Size = UDim2.new(1, -32, 0, 18),
		Text = title,
		TextColor3 = C.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)
	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(32, 22),
		Size = UDim2.new(1, -32, 0, 14),
		Text = subtitle,
		TextColor3 = C.Sub,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)

	row.MouseButton1Click:Connect(function()
		Settings[key] = not Settings[key]
		local state = Settings[key]
		check.Visible = state
		boxScale.Scale = 0.7
		TweenService:Create(boxScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1,
		}):Play()
		menuApi.notify(key, title, state)
		TweenService:Create(box, TweenInfo.new(0.12), {
			BackgroundColor3 = state and C.Blue or C.White,
		}):Play()
	end)
end

local function addSlider(parent, text, key, min, max, step, format)
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
	}, parent)

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.new(0.65, 0, 0, 18),
		Text = text,
		TextColor3 = C.Sub,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)

	local valueLabel = create("TextLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 2),
		Size = UDim2.new(0.35, 0, 0, 18),
		Text = "",
		TextColor3 = C.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, row)

	local hit = create("TextButton", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(7, 24),
		Size = UDim2.new(1, -14, 0, 20),
		Text = "",
		AutoButtonColor = false,
	}, row)

	local track = create("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.new(1, 0, 0, 4),
		BackgroundColor3 = C.Track,
		BorderSizePixel = 0,
	}, hit)
	corner(track, 2)

	local fill = create("Frame", {
		Size = UDim2.fromScale(0, 1),
		BackgroundColor3 = C.Fill,
		BorderSizePixel = 0,
	}, track)
	corner(fill, 2)

	local knob = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		BackgroundColor3 = C.White,
		BorderSizePixel = 0,
	}, track)
	corner(knob, 7)

	local function setValue(value)
		value = math.clamp(value, min, max)
		Settings[key] = value
		local rel = (value - min) / (max - min)
		fill.Size = UDim2.fromScale(rel, 1)
		knob.Position = UDim2.fromScale(rel, 0.5)
		valueLabel.Text = format(value)
	end

	local function updateFromX(x)
		local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		local value = min + (max - min) * rel
		value = math.floor(value / step + 0.5) * step
		setValue(value)
	end

	hit.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			sliderDragging = updateFromX
			updateFromX(input.Position.X)
		end
	end)

	setValue(Settings[key])
end

local function addSwatches(parent, key)
	local holder = create("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
	}, parent)
	create("UIGridLayout", {
		CellSize = UDim2.fromOffset(24, 24),
		CellPadding = UDim2.fromOffset(6, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, holder)
	create("UIPadding", {
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 6),
		PaddingLeft = UDim.new(0, 2),
	}, holder)

	local items = {}
	local function refresh()
		for _, item in ipairs(items) do
			item.Stroke.Transparency = (item.Color == Settings[key]) and 0 or 1
		end
	end

	for index, color in ipairs(Palette) do
		local swatch = create("TextButton", {
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = index,
		}, holder)
		corner(swatch, 12)
		local swatchStroke = create("UIStroke", {
			Color = C.Blue,
			Thickness = 2,
			Transparency = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, swatch)
		table.insert(items, { Color = color, Stroke = swatchStroke })

		swatch.MouseButton1Click:Connect(function()
			Settings[key] = color
			refresh()
		end)
	end

	refresh()
end

local function addButtons(parent, leftText, rightText, onLeft, onRight)
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
	}, parent)

	local left = create("TextButton", {
		Size = UDim2.new(0.5, -4, 0, 40),
		BackgroundColor3 = C.White,
		Text = leftText,
		TextColor3 = Color3.fromRGB(15, 15, 18),
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		AutoButtonColor = true,
		BorderSizePixel = 0,
	}, row)
	corner(left, 10)

	local right = create("TextButton", {
		Position = UDim2.new(0.5, 4, 0, 0),
		Size = UDim2.new(0.5, -4, 0, 40),
		BackgroundColor3 = C.Item,
		Text = rightText,
		TextColor3 = C.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		AutoButtonColor = true,
		BorderSizePixel = 0,
	}, row)
	corner(right, 10)
	stroke(right, C.Stroke, 1)

	left.MouseButton1Click:Connect(onLeft)
	right.MouseButton1Click:Connect(onRight)
end

local function addKeybind(parent, text)
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
	}, parent)

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 2),
		Size = UDim2.new(1, 0, 0, 18),
		Text = text,
		TextColor3 = C.Sub,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)

	local button = create("TextButton", {
		Position = UDim2.fromOffset(0, 22),
		Size = UDim2.new(1, 0, 0, 38),
		BackgroundColor3 = C.Item,
		Text = "",
		TextColor3 = C.Text,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		AutoButtonColor = false,
		BorderSizePixel = 0,
	}, row)
	corner(button, 10)
	local buttonStroke = stroke(button, C.Stroke, 1)

	local function update()
		if waitingForKey then
			button.Text = "Press any key...  (Esc = cancel)"
			button.TextColor3 = C.Blue
			buttonStroke.Color = C.Blue
		else
			button.Text = Settings.MenuKey.Name
			button.TextColor3 = C.Text
			buttonStroke.Color = C.Stroke
		end
	end
	table.insert(keyDisplays, update)

	button.MouseButton1Click:Connect(function()
		waitingForKey = true
		refreshKeyDisplays()
	end)

	update()
end

local function addDangerButton(parent, text, onConfirm)
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, 46),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
	}, parent)

	local idleColor = Color3.fromRGB(46, 20, 24)
	local armedColor = Color3.fromRGB(130, 38, 46)
	local idleText = Color3.fromRGB(255, 110, 110)

	local button = create("TextButton", {
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundColor3 = idleColor,
		Text = text,
		TextColor3 = idleText,
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		AutoButtonColor = false,
		BorderSizePixel = 0,
	}, row)
	corner(button, 10)
	stroke(button, Color3.fromRGB(110, 40, 48), 1)

	local armed = false
	local token = 0

	local function disarm()
		armed = false
		button.Text = text
		TweenService:Create(button, TweenInfo.new(0.15), {
			BackgroundColor3 = idleColor,
			TextColor3 = idleText,
		}):Play()
	end

	button.MouseButton1Click:Connect(function()
		if not armed then
			-- первое нажатие: просим подтвердить, через 3 секунды отмена
			armed = true
			token += 1
			local myToken = token
			button.Text = "Click again to confirm"
			TweenService:Create(button, TweenInfo.new(0.15), {
				BackgroundColor3 = armedColor,
				TextColor3 = C.White,
			}):Play()
			task.delay(3, function()
				if armed and token == myToken then
					disarm()
				end
			end)
		else
			armed = false
			onConfirm()
		end
	end)

	button.MouseEnter:Connect(function()
		if not armed then
			TweenService:Create(button, TweenInfo.new(0.12), {
				BackgroundColor3 = Color3.fromRGB(58, 24, 29),
			}):Play()
		end
	end)
	button.MouseLeave:Connect(function()
		if not armed then
			TweenService:Create(button, TweenInfo.new(0.12), { BackgroundColor3 = idleColor }):Play()
		end
	end)
end

local function addStatCard(parent, label, iconKind)
	local card = create("Frame", {
		Size = UDim2.new(1, 0, 0, 62),
		BackgroundColor3 = C.Card,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(),
	}, parent)
	corner(card, 10)
	stroke(card, C.Stroke, 1)

	local iconBox = create("Frame", {
		Position = UDim2.fromOffset(14, 14),
		Size = UDim2.fromOffset(34, 34),
		BackgroundColor3 = C.Item,
		BorderSizePixel = 0,
	}, card)
	corner(iconBox, 8)
	stroke(iconBox, C.Stroke, 1)

	if iconKind == "term" then
		create("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Text = ">_",
			TextColor3 = C.Sub,
			Font = Enum.Font.Code,
			TextSize = 14,
		}, iconBox)
	else
		local shape = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(14, 14),
			BackgroundTransparency = 1,
		}, iconBox)
		corner(shape, iconKind == "circle" and 7 or 3)
		stroke(shape, C.Sub, 2)
	end

	create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(60, 12),
		Size = UDim2.new(1, -70, 0, 14),
		Text = string.upper(label),
		TextColor3 = C.Sub,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, card)

	return create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(60, 28),
		Size = UDim2.new(1, -70, 0, 22),
		Text = "-",
		TextColor3 = C.Text,
		Font = Enum.Font.GothamMedium,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, card)
end

--------------------------------------------------------------------
-- СТРАНИЦЫ
--------------------------------------------------------------------
local pages = {}

local function newPage(name)
	local page = create("CanvasGroup", {
		Name = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
	}, content)
	pages[name] = page
	return newColumn(page, 0, 16), newColumn(page, 0.5, 8)
end

local function percent(value)
	return string.format("%d%%", math.floor(value * 100 + 0.5))
end

local function meters(value)
	return string.format("%d m", math.floor(value + 0.5))
end

local statLabels = {}
local previewBox, previewStroke

-- Visuals ---------------------------------------------------------
do
	local left, right = newPage("Visuals")

	addSection(left, "Module activation")
	addCheckbox(left, "Enable Highlight", "Toggle all visual overlays", "Enabled")
	addCheckbox(left, "Show Names", "Display names above players", "Names")
	addCheckbox(left, "Show Distance", "Display distance in meters", "Distance")
	addCheckbox(left, "Show Health Bar", "Health bar under the name", "HealthBar")
	addCheckbox(left, "Show Weapon", "Item held in hand", "Weapon")
	addCheckbox(left, "Tracers", "Lines from the screen bottom", "Tracers")
	addCheckbox(left, "Offscreen Arrows", "Point to players out of view", "Arrows")

	addSection(right, "Monitor")
	statLabels.Tracked = addStatCard(right, "Tracked players", "circle")
	statLabels.Visible = addStatCard(right, "Highlighted now", "square")
	statLabels.Nearest = addStatCard(right, "Nearest player", "term")

	addSection(right, "Rendering style")
	addSlider(right, "Fill Transparency", "FillTransparency", 0, 1, 0.05, percent)
	addSlider(right, "Outline Transparency", "OutlineTransparency", 0, 1, 0.05, percent)
end

-- Colors ----------------------------------------------------------
do
	local left, right = newPage("Colors")

	addSection(left, "Color mode")
	addCheckbox(left, "Rainbow Mode", "Cycle through all colors", "Rainbow")
	addCheckbox(left, "Team Colors", "Use each player's team color", "UseTeamColor")
	addCheckbox(left, "Health Colors", "Fill goes from green to red", "HealthColor")

	addSection(left, "Fill color")
	addSwatches(left, "FillColor")

	addSection(left, "Outline color")
	addSwatches(left, "OutlineColor")

	addSection(right, "Preview")
	local card = create("Frame", {
		Size = UDim2.new(1, 0, 0, 140),
		BackgroundColor3 = C.Card,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(),
	}, right)
	corner(card, 10)
	stroke(card, C.Stroke, 1)

	previewBox = create("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -12),
		Size = UDim2.fromOffset(96, 66),
		BackgroundColor3 = Settings.FillColor,
		BorderSizePixel = 0,
	}, card)
	corner(previewBox, 10)
	previewStroke = stroke(previewBox, Settings.OutlineColor, 2)

	create("TextLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 14, 1, -10),
		Size = UDim2.new(1, -28, 0, 14),
		Text = "LIVE PREVIEW",
		TextColor3 = C.Sub,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, card)
end

-- Settings --------------------------------------------------------
do
	local left, right = newPage("Settings")

	addSection(left, "Filters")
	addCheckbox(left, "Hide Teammates", "Skip players on your team", "TeamCheck")

	addSection(left, "Range")
	addSlider(left, "Max Distance", "MaxDistance", 50, 2000, 10, meters)

	addSection(left, "Keybind")
	addKeybind(left, "Toggle Menu Key")

	addSection(left, "Interface")
	addCheckbox(left, "Free Mouse", "Unlock cursor while menu is open", "FreeMouse")
	addCheckbox(left, "Notifications", "Show a toast when a feature changes", "Notifications")
	addButtons(left, "Hide Menu", "Center Window", function()
		menuApi.setVisible(false)
	end, function()
		main.Position = UDim2.fromScale(0.5, 0.5)
	end)

	addSection(left, "Danger zone")
	addDangerButton(left, "Unload Script", function()
		menuApi.unload()
	end)

	addSection(right, "Information")
	local keyValue = addStatCard(right, "Menu key", "term")
	table.insert(keyDisplays, function()
		keyValue.Text = Settings.MenuKey.Name
	end)
	local modeValue = addStatCard(right, "Render mode", "square")
	modeValue.Text = "AlwaysOnTop"
end

--------------------------------------------------------------------
-- САЙДБАР: вкладки + FPS + статус
--------------------------------------------------------------------
local tabButtons = {}
local tabSelector -- движущаяся подсветка активной вкладки
local currentTab = nil
local TAB_NAMES = { "Visuals", "Colors", "Settings" }
local TAB_HEIGHT, TAB_GAP, TAB_TOP = 38, 4, 12

local function selectTab(name)
	if currentTab == name then
		return
	end
	local firstTime = (currentTab == nil)
	currentTab = name

	local index = table.find(TAB_NAMES, name) or 1
	local selectorPosition = UDim2.fromOffset(10, TAB_TOP + (index - 1) * (TAB_HEIGHT + TAB_GAP))

	-- подсветка плавно "переезжает" на новую вкладку
	if firstTime then
		tabSelector.Position = selectorPosition
	else
		TweenService:Create(tabSelector, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = selectorPosition,
		}):Play()
	end

	-- цвет текста и стрелка
	for tabName, tab in pairs(tabButtons) do
		local selected = (tabName == name)
		TweenService:Create(tab.Label, TweenInfo.new(0.2), {
			TextColor3 = selected and C.Text or C.Sub,
		}):Play()
		TweenService:Create(tab.Chevron, TweenInfo.new(0.25), {
			TextTransparency = selected and 0 or 1,
		}):Play()
	end

	-- старая страница прячется, новая выезжает снизу и проявляется
	for pageName, otherPage in pairs(pages) do
		if pageName ~= name then
			otherPage.Visible = false
		end
	end

	local page = pages[name]
	if firstTime then
		page.Visible = true
	else
		page.Position = UDim2.fromOffset(0, 16)
		page.GroupTransparency = 1
		page.Visible = true
		TweenService:Create(page, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = UDim2.fromOffset(0, 0),
		}):Play()
		TweenService:Create(page, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			GroupTransparency = 0,
		}):Play()
	end
end

tabSelector = create("Frame", {
	Name = "TabSelector",
	Position = UDim2.fromOffset(10, TAB_TOP),
	Size = UDim2.new(1, -20, 0, TAB_HEIGHT),
	BackgroundColor3 = C.Item,
	BorderSizePixel = 0,
	ZIndex = 1,
}, sidebar)
corner(tabSelector, 9)
stroke(tabSelector, C.Stroke, 1)

local tabList = create("Frame", {
	Position = UDim2.fromOffset(10, TAB_TOP),
	Size = UDim2.new(1, -20, 0, 130),
	BackgroundTransparency = 1,
	ZIndex = 2,
}, sidebar)
create("UIListLayout", {
	Padding = UDim.new(0, TAB_GAP),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, tabList)

for index, name in ipairs(TAB_NAMES) do
	local button = create("TextButton", {
		Size = UDim2.new(1, 0, 0, TAB_HEIGHT),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = index,
	}, tabList)

	local label = create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 0),
		Size = UDim2.new(1, -40, 1, 0),
		Text = name,
		TextColor3 = C.Sub,
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, button)

	local chevron = create("TextLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 0),
		Size = UDim2.fromOffset(12, TAB_HEIGHT),
		Text = ">",
		TextColor3 = C.Sub,
		Font = Enum.Font.GothamMedium,
		TextSize = 12,
		TextTransparency = 1,
	}, button)

	tabButtons[name] = { Label = label, Chevron = chevron }

	-- лёгкая подсветка текста при наведении
	button.MouseEnter:Connect(function()
		if currentTab ~= name then
			TweenService:Create(label, TweenInfo.new(0.15), {
				TextColor3 = Color3.fromRGB(200, 200, 212),
			}):Play()
		end
	end)
	button.MouseLeave:Connect(function()
		if currentTab ~= name then
			TweenService:Create(label, TweenInfo.new(0.15), { TextColor3 = C.Sub }):Play()
		end
	end)

	button.MouseButton1Click:Connect(function()
		selectTab(name)
	end)
end

-- FPS-карточка внизу
local fpsCard = create("Frame", {
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 10, 1, -44),
	Size = UDim2.new(1, -20, 0, 54),
	BackgroundColor3 = C.Card,
	BorderSizePixel = 0,
}, sidebar)
corner(fpsCard, 10)
stroke(fpsCard, C.Stroke, 1)

create("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.fromOffset(14, 10),
	Size = UDim2.new(0.5, 0, 0, 14),
	Text = "FPS",
	TextColor3 = C.Sub,
	Font = Enum.Font.GothamBold,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Left,
}, fpsCard)

local fpsValue = create("TextLabel", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -14, 0, 10),
	Size = UDim2.new(0.5, 0, 0, 14),
	Text = "60",
	TextColor3 = C.Text,
	Font = Enum.Font.GothamBold,
	TextSize = 10,
	TextXAlignment = Enum.TextXAlignment.Right,
}, fpsCard)

local fpsTrack = create("Frame", {
	Position = UDim2.new(0, 14, 0, 34),
	Size = UDim2.new(1, -28, 0, 4),
	BackgroundColor3 = C.Track,
	BorderSizePixel = 0,
}, fpsCard)
corner(fpsTrack, 2)

local fpsFill = create("Frame", {
	Size = UDim2.fromScale(0.5, 1),
	BackgroundColor3 = C.Fill,
	BorderSizePixel = 0,
}, fpsTrack)
corner(fpsFill, 2)

-- Статус
local statusDot = create("Frame", {
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 18, 1, -17),
	Size = UDim2.fromOffset(8, 8),
	BackgroundColor3 = C.Green,
	BorderSizePixel = 0,
}, sidebar)
corner(statusDot, 4)

local statusLabel = create("TextLabel", {
	BackgroundTransparency = 1,
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 36, 1, -12),
	Size = UDim2.new(1, -46, 0, 18),
	Text = "ACTIVE",
	TextColor3 = Color3.fromRGB(170, 170, 182),
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	TextXAlignment = Enum.TextXAlignment.Left,
}, sidebar)

--------------------------------------------------------------------
-- ЖИВЫЕ ДАННЫЕ (монитор, превью, статус)
--------------------------------------------------------------------
local accumulator = 0
connect(RunService.RenderStepped, function(dt)
	-- превью обновляем каждый кадр (радуга)
	if previewBox then
		local fillColor, outlineColor = Settings.FillColor, Settings.OutlineColor
		if Settings.Rainbow then
			local rainbow = Color3.fromHSV((os.clock() * 0.2) % 1, 1, 1)
			fillColor, outlineColor = rainbow, rainbow
		end
		previewBox.BackgroundColor3 = fillColor
		previewBox.BackgroundTransparency = Settings.FillTransparency
		previewStroke.Color = outlineColor
		previewStroke.Transparency = Settings.OutlineTransparency
	end

	accumulator += dt
	if accumulator < 0.1 then
		return
	end
	accumulator = 0

	fpsValue.Text = tostring(math.floor(Stats.Fps + 0.5))
	fpsFill.Size = UDim2.fromScale(math.clamp(Stats.Fps / 120, 0, 1), 1)

	statusLabel.Text = Settings.Enabled and "ACTIVE" or "DISABLED"
	statusDot.BackgroundColor3 = Settings.Enabled and C.Green or C.Sub

	statLabels.Tracked.Text = tostring(Stats.Tracked)
	statLabels.Visible.Text = tostring(Stats.Visible)
	statLabels.Nearest.Text = Stats.Nearest and string.format("%d m", Stats.Nearest) or "-"
end)

--------------------------------------------------------------------
-- УПРАВЛЕНИЕ ОКНОМ
--------------------------------------------------------------------
local openPill = create("TextButton", {
	Name = "OpenMenu",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 8),
	Size = UDim2.fromOffset(112, 28),
	BackgroundColor3 = C.Window,
	Text = "OPEN MENU",
	TextColor3 = C.Text,
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	AutoButtonColor = true,
	Visible = false,
	BorderSizePixel = 0,
}, gui)
corner(openPill, 14)
stroke(openPill, C.Stroke, 1)

-- Всё содержимое окна переносим в CanvasGroup, чтобы плавно растворять его целиком
local canvas = create("CanvasGroup", {
	Name = "Canvas",
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, main)
corner(canvas, 12)
for _, child in ipairs(main:GetChildren()) do
	if child ~= canvas and child:IsA("GuiObject") then
		child.Parent = canvas
	end
end

local mainScale = create("UIScale", { Scale = 1 }, main)
local pillScale = create("UIScale", { Scale = 1 }, openPill)
local animToken = 0

function menuApi.setVisible(visible)
	menuApi.open = visible
	animToken += 1
	local token = animToken

	if visible then
		openPill.Visible = false

		-- стартовое состояние, если окно было полностью скрыто
		if not main.Visible then
			main.Visible = true
			mainScale.Scale = 0.88
			canvas.GroupTransparency = 1
			main.BackgroundTransparency = 1
			mainStroke.Transparency = 1
		end

		local fade = TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(mainScale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1,
		}):Play()
		TweenService:Create(canvas, fade, { GroupTransparency = 0 }):Play()
		TweenService:Create(main, fade, { BackgroundTransparency = 0 }):Play()
		TweenService:Create(mainStroke, fade, { Transparency = 0 }):Play()
	else
		menuApi.notify("menu", "Menu hidden", nil, "Press " .. Settings.MenuKey.Name .. " to open")

		local fade = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(mainScale, fade, { Scale = 0.92 }):Play()
		TweenService:Create(main, fade, { BackgroundTransparency = 1 }):Play()
		TweenService:Create(mainStroke, fade, { Transparency = 1 }):Play()

		local hide = TweenService:Create(canvas, fade, { GroupTransparency = 1 })
		hide.Completed:Connect(function()
			-- если за это время меню снова открыли, ничего не прячем
			if token ~= animToken then
				return
			end
			main.Visible = false
			pillScale.Scale = 0.6
			openPill.Visible = true
			TweenService:Create(pillScale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Scale = 1,
			}):Play()
		end)
		hide:Play()
	end
end

openPill.MouseButton1Click:Connect(function()
	menuApi.setVisible(true)
end)
closeDot.MouseButton1Click:Connect(function()
	menuApi.setVisible(false)
end)
centerDot.MouseButton1Click:Connect(function()
	main.Position = UDim2.fromScale(0.5, 0.5)
end)

-- Свободная мышь: пока меню открыто, курсор разблокирован (в том числе от 1-го лица).
-- Невидимая Modal-кнопка снимает блокировку курсора, а привязка к кадру
-- дополнительно возвращает обычный режим мыши, если игра снова её запирает.
local mouseUnlockButton = create("TextButton", {
	Name = "MouseUnlock",
	BackgroundTransparency = 1,
	Text = "",
	Size = UDim2.fromOffset(1, 1),
	Modal = false,
	Visible = false,
}, gui)

local mouseFreed = false
local savedIconEnabled = true

local function releaseMouse()
	if mouseFreed then
		mouseFreed = false
		mouseUnlockButton.Modal = false
		mouseUnlockButton.Visible = false
		UserInputService.MouseIconEnabled = savedIconEnabled
	end
end

RunService:BindToRenderStep("HighlightMenuMouse", Enum.RenderPriority.Last.Value, function()
	local wantFree = menuApi.open and Settings.FreeMouse and not menuApi.unloading
	if wantFree then
		if not mouseFreed then
			mouseFreed = true
			savedIconEnabled = UserInputService.MouseIconEnabled
			mouseUnlockButton.Visible = true
			mouseUnlockButton.Modal = true
		end
		if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
		UserInputService.MouseIconEnabled = true
	else
		releaseMouse()
	end
end)

-- Полная выгрузка: отключаем все события, убираем подсветку и закрываем меню
function menuApi.unload()
	if menuApi.unloading then
		return
	end
	menuApi.unloading = true
	unloaded = true
	RunService:UnbindFromRenderStep("HighlightMenuMouse")
	releaseMouse()

	for _, connection in ipairs(connections) do
		connection:Disconnect()
	end
	table.clear(connections)

	for player in pairs(tracked) do
		removeESP(player)
	end
	espFolder:Destroy()
	overlayGui:Destroy()

	-- красивое исчезновение окна, затем удаляем интерфейс и скрипт
	openPill.Visible = false
	local fade = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	TweenService:Create(mainScale, fade, { Scale = 0.9 }):Play()
	TweenService:Create(canvas, fade, { GroupTransparency = 1 }):Play()
	TweenService:Create(main, fade, { BackgroundTransparency = 1 }):Play()
	TweenService:Create(mainStroke, fade, { Transparency = 1 }):Play()

	task.delay(0.35, function()
		gui:Destroy()
		pcall(function()
			script:Destroy()
		end)
	end)
end

local minimized = false
minimizeDot.MouseButton1Click:Connect(function()
	minimized = not minimized
	TweenService:Create(main, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
		Size = UDim2.fromOffset(WIDTH, minimized and TITLE_H or HEIGHT),
	}):Play()
end)

-- перетаскивание за заголовок
local draggingWindow = false
local dragStart, startPos

titleBar.InputBegan:Connect(function(input)
	if
		input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
	then
		draggingWindow = true
		dragStart = input.Position
		startPos = main.Position
	end
end)

connect(UserInputService.InputChanged, function(input)
	local isMove = input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
	if not isMove then
		return
	end

	if draggingWindow then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	elseif sliderDragging then
		sliderDragging(input.Position.X)
	end
end)

connect(UserInputService.InputEnded, function(input)
	if
		input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
	then
		draggingWindow = false
		sliderDragging = nil
	end
end)

-- подсказка в футере тоже следует за выбранной клавишей
local keyHint = footer:FindFirstChild("KeyHint")
table.insert(keyDisplays, function()
	if keyHint then
		keyHint.Text = string.upper(Settings.MenuKey.Name) .. "   |   TOGGLE MENU"
	end
end)

connect(UserInputService.InputBegan, function(input, gameProcessed)
	-- режим выбора новой клавиши
	if waitingForKey then
		if input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode == Enum.KeyCode.Escape then
				-- отмена, клавиша остаётся прежней
			elseif input.KeyCode ~= Enum.KeyCode.Unknown then
				Settings.MenuKey = input.KeyCode
				menuApi.notify("menukey", "Menu key changed", nil, "Now: " .. input.KeyCode.Name)
			end
			waitingForKey = false
			refreshKeyDisplays()
		end
		return
	end

	if gameProcessed then
		return
	end
	if input.KeyCode == Settings.MenuKey then
		menuApi.setVisible(not menuApi.open)
	end
end)

refreshKeyDisplays()

-- Запуск: окно скрыто, вкладка выбрана, затем плавное появление со звуком
main.Visible = false
selectTab("Visuals")
menuApi.setVisible(true)

task.delay(0.7, function()
	menuApi.notify("startup", "Rweesne Private", nil, "Loaded. " .. Settings.MenuKey.Name .. " toggles the menu")
end)