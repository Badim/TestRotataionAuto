local composer = require("composer")
local rotatableScrollView = require("Libs.rotatableScrollView")

local scene = composer.newScene()

local gameGroup
local rotatingSquares = {}
local scrollView
local currentMode = "portrait"

local function clearLayout()
	if gameGroup then
		display.remove(gameGroup)
		gameGroup = nil
	end
	rotatingSquares = {}
	scrollView = nil
end

local function addRotatingSquare(parent, size, color, speed)
	local square = display.newRect(parent, 0, 0, size, size)
	square:setFillColor(unpack(color))
	square.strokeWidth = math.max(2, size * 0.08)
	square:setStrokeColor(1, 1, 1, 0.24)
	square._spinSpeed = speed
	rotatingSquares[#rotatingSquares + 1] = square
	return square
end

local function onEnterFrame()
	for i = 1, #rotatingSquares do
		local square = rotatingSquares[i]
		if square and square.removeSelf then
			square.rotation = (square.rotation + square._spinSpeed) % 360
		end
	end
end

local function buildLayout(sceneGroup)
	clearLayout()
	gameGroup = newGroup(sceneGroup)

	local sceneW = display.contentWidth
	local sceneH = display.contentHeight
	local shortSide = math.min(sceneW, sceneH)
	local titleSize = math.max(24, math.min(shortSide * 0.07, 44))
	local bodySize = math.max(15, math.min(shortSide * 0.034, 21))
	local panelWidth = sceneW * 0.88
	local panelHeight = sceneH * 0.78
	local squareBase = math.max(34, math.min(shortSide * 0.07, 68))
	local scrollWidth = panelWidth * 0.78
	local scrollHeight = panelHeight * 0.24
	local cardSize = math.max(42, math.min(shortSide * 0.08, 70))
	local modeLabel = currentMode == "landscape" and "Landscape" or "Portrait"
	local nextMode = currentMode == "landscape" and "portrait" or "landscape"

	local background = display.newRect(gameGroup, 0, 0, sceneW, sceneH)
	background.anchorX, background.anchorY = 0, 0
	background:setFillColor(0.08, 0.1, 0.14)

	local panel = display.newRoundedRect(gameGroup, sceneW * 0.5, sceneH * 0.54, panelWidth, panelHeight, shortSide * 0.03)
	panel:setFillColor(0.13, 0.2, 0.38)

	local title = display.newText({
		parent = gameGroup,
		text = modeLabel .. " Forced Orientation",
		x = sceneW * 0.5,
		y = sceneH * 0.11,
		font = native.systemFontBold,
		fontSize = titleSize,
	})
	title:setFillColor(0.98, 0.94, 0.8)

	local info = display.newText({
		parent = gameGroup,
		text = "This exact same scene keeps animated squares and scrolling alive while only the plugin call changes the orientation.",
		x = sceneW * 0.5,
		y = sceneH * 0.18,
		width = sceneW * 0.78,
		font = native.systemFont,
		fontSize = bodySize,
		align = "center",
	})
	info:setFillColor(0.82, 0.92, 0.98)

	local modeBadge = display.newText({
		parent = gameGroup,
		text = "plugin.orientation.set(\"" .. currentMode .. "\")",
		x = sceneW * 0.5,
		y = sceneH * 0.25,
		font = native.systemFontBold,
		fontSize = math.max(14, bodySize - 1),
	})
	modeBadge:setFillColor(0.98, 0.88, 0.54)

	local heroGroup = newGroup(gameGroup)
	heroGroup.x, heroGroup.y = sceneW * 0.31, sceneH * 0.46

	for i = 1, 5 do
		local size = squareBase + i * shortSide * 0.012
		local square = addRotatingSquare(heroGroup, size, { 0.24 + i * 0.1, 0.46, 0.88 - i * 0.08 }, 0.35 + i * 0.25)
		square.x = (i - 3) * (shortSide * 0.045)
		square.y = ((i % 2) * 2 - 1) * (shortSide * 0.03)
	end

	scrollView = rotatableScrollView.newScrollView({
		width = scrollWidth,
		height = scrollHeight,
		scrollWidth = math.max(scrollWidth * 2.2, 900),
		scrollHeight = scrollHeight,
		verticalScrollDisabled = true,
		friction = 0.95,
		debugDraw = false,
	})
	scrollView.x, scrollView.y = sceneW * 0.64, sceneH * 0.49
	gameGroup:insert(scrollView)

	for i = 1, 10 do
		local card = newGroup(scrollView)
		card.x, card.y = shortSide * 0.11 + (i - 1) * (shortSide * 0.14), 0

		local block = addRotatingSquare(card, cardSize, { 0.95, 0.74 - i * 0.04, 0.2 + i * 0.05 }, 0.18 + i * 0.04)
		block.y = -shortSide * 0.025

		local label = display.newText({
			parent = card,
			text = currentMode == "landscape" and ("L" .. i) or ("P" .. i),
			x = 0,
			y = cardSize * 0.95,
			font = native.systemFontBold,
			fontSize = bodySize + 2,
		})
		label:setFillColor(1, 1, 1)
	end

	local notes = display.newText({
		parent = gameGroup,
		text = "A regular scene with scroll and angled objects. Only the orientation call changes before the scene opens.",
		x = sceneW * 0.5,
		y = sceneH * 0.72,
		width = sceneW * 0.72,
		font = native.systemFont,
		fontSize = math.max(14, bodySize - 1),
		align = "center",
	})
	notes:setFillColor(0.76, 0.84, 0.92)

	createBtn(gameGroup, "menu", function()
		return sceneW * 0.33, sceneH * 0.86
	end, function()
		composer.gotoScene("pageMenu")
	end)

	createBtn(gameGroup, "switch to " .. nextMode, function()
		return sceneW * 0.67, sceneH * 0.86
	end, function()
		composer.removeScene("pageDemo")
		composer.gotoScene("pageDemo", { params = { mode = nextMode } })
	end)
end

function scene:create(event)
	currentMode = (event.params and event.params.mode) or "portrait"
	buildLayout(self.view)
end

function scene:show(event)
	if event.phase == "will" and event.params and event.params.mode then
		currentMode = event.params.mode
	end

	if event.phase == "did" then
		Runtime:addEventListener("enterFrame", onEnterFrame)
	end
end

function scene:hide(event)
	if event.phase == "will" then
		Runtime:removeEventListener("enterFrame", onEnterFrame)
	end
end

function scene:destroy(event)
	clearLayout()
end

scene:addEventListener("create", scene)
scene:addEventListener("show", scene)
scene:addEventListener("hide", scene)
scene:addEventListener("destroy", scene)

return scene
