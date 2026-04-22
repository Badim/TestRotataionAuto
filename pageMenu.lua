module(..., package.seeall);
local composer = require("composer");
local scene = composer.newScene();
local orientation = require("plugin.orientation")

local gameGroup
local UIs = {}

local function addCenteredLabel(parent, text, yRatio, size, width)
	local label = display.newText({
		parent = parent,
		text = text,
		x = W * 0.5,
		y = H * yRatio,
		width = width,
		font = native.systemFontBold,
		fontSize = size,
		align = "center",
	})

	function label:updateXY()
		self.x = W * 0.5
		self.y = H * yRatio
		if width then
			self.width = width
		end
	end

	table.insert(UIs, label)
	return label
end

function scene:create(event)
	local sceneGroup = self.view
	gameGroup = newGroup(sceneGroup)
	local shortSide = math.min(W, H)
	local titleSize = math.max(24, math.min(shortSide * 0.085, 54))
	local bodySize = math.max(15, math.min(shortSide * 0.05, 28))

	local background = display.newRect(gameGroup, 0, 0, W, H)
	background.anchorX, background.anchorY = 0, 0
	background:setFillColor(0.08, 0.1, 0.14)
	function background:updateWH()
		self.width = W
		self.height = H
	end
	table.insert(UIs, background)

	local title = addCenteredLabel(gameGroup, "Orientation Plugin Demo", 0.16, titleSize, W * 0.78)
	title:setFillColor(0.98, 0.94, 0.8)

	local subtitle = addCenteredLabel(
		gameGroup,
		"These scenes keep scrolling and rotating content, while the Android plugin forces the activity orientation.",
		0.28,
		bodySize,
		W * 0.76
	)
	subtitle:setFillColor(0.82, 0.9, 0.98)

	local portraitButton = createBtn(gameGroup, "Open Portrait Demo", function()
		return W * 0.5, H * 0.5
	end, function()
		orientation.set("portrait")
		composer.gotoScene("pageDemo", { params = { mode = "portrait" } })
	end)
	table.insert(UIs, portraitButton)

	local landscapeButton = createBtn(gameGroup, "Open Landscape Demo", function()
		return W * 0.5, H * 0.5 + 70
	end, function()
		orientation.set("landscape")
		composer.gotoScene("pageDemo", { params = { mode = "landscape" } })
	end)
	table.insert(UIs, landscapeButton)

	local footer = addCenteredLabel(
		gameGroup,
		"Simulator uses a Lua stub. Real forced orientation is visible on Android emulator or device builds.",
		0.8,
		math.max(14, bodySize - 1),
		W * 0.78
	)
	footer:setFillColor(0.7, 0.76, 0.84)
end

function scene:resize(event)
	for i = 1, #UIs do
		local mc = UIs[i]
		if mc and mc.updateXY then
			mc:updateXY()
		end
		if mc and mc.updateWH then
			mc:updateWH()
		end
	end
end

function scene:show(event)
	if event.phase == "did" then
		checkResize()
	end
end

scene:addEventListener("create", scene)
scene:addEventListener("show", scene)
scene:addEventListener("resize", scene)

return scene
