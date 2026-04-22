-----------------------------------------------------------------------------------------
--
-- main.lua
--
-----------------------------------------------------------------------------------------

-- Your code here

_G.W = display.contentWidth;
_G.H = display.contentHeight;

function _G.newGroup(p) -- Now we can use newGroup(p) in one line, instead of doing it in two.
	local mc=display.newGroup();
	if p and p.insert then
		p:insert(mc)
	end
	return mc;
end
function _G.cleanGroup(p) -- simple method to clean up the Group
	if(p.numChildren)then
		while(p.numChildren>0) do
			p[1]:removeSelf();
		end
	end
end
_G.rnd = math.random; -- shortcut

display.returnMiddleXY = function()
	return W/2, H/2;
end

function _G.createBtn(parent, label, loc, act)
	local mc = newGroup(parent);
	local buttonWidth = math.max(180, math.min(W * 0.32, 320));
	local buttonHeight = math.max(44, math.min(H * 0.07, 64));
	local fontSize = math.max(18, math.min(buttonHeight * 0.42, 30));

	function mc:updateXY()
		buttonWidth = math.max(180, math.min(W * 0.32, 320));
		buttonHeight = math.max(44, math.min(H * 0.07, 64));
		fontSize = math.max(18, math.min(buttonHeight * 0.42, 30));
		mc.x, mc.y = loc();
		if mc._bg then
			mc._bg.width = buttonWidth;
			mc._bg.height = buttonHeight;
		end
		if mc._label then
			mc._label.size = fontSize;
		end
	end
	mc:updateXY();
	
	local r = display.newRoundedRect(mc, 0, 0, buttonWidth, buttonHeight, 12);
	r.alpha = 0.2;
	mc._bg = r;
	
	local btn = display.newText(mc, label, 0, 0, nil, fontSize);
	mc._label = btn;
	
	mc:addEventListener('tap', act);
	
	return mc;
end

local composer = require("composer");
composer.gotoScene("pageMenu");

-- Called when the app's view has been resized
local function onResize( event )
	-- Keep the shared layout size in sync with the current window.
	W = display.contentWidth;
	H = display.contentHeight;
	
	local currentSceneName = composer.getSceneName("current");
	local currentScene = composer.getScene(currentSceneName);
	_G.W = display.contentWidth;
	_G.H = display.contentHeight;
	
	if currentScene and currentScene.resize then
		currentScene:resize(event);
	end
end

_G.checkResize = function()
	onResize({});
end
 
-- Add the "resize" event listener
Runtime:addEventListener( "resize", onResize )
