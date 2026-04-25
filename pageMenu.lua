module(..., package.seeall);
local composer = require("composer");
local scene = composer.newScene();

local orientation = require("plugin.orientation");
 
-- -----------------------------------------------------------------------------------
-- Code outside of the scene event functions below will only be executed ONCE unless
-- the scene is removed entirely (not recycled) via "composer.removeScene()"
-- -----------------------------------------------------------------------------------
scene.orientation = nil;

-- local logo;
-- local btn1, btn2;

local gameGroup;
local UIs = {};
local itxt;

function scene:create( event )
    local sceneGroup = self.view
    -- Code here runs when the scene is first created but has not yet appeared on screen
	
	gameGroup = newGroup(sceneGroup);
	local logo = display.newImage(gameGroup, "logo.png");
	function logo:updateXY()
		logo.x, logo.y = W/2, 100;
	end
	logo:updateXY();
	table.insert(UIs, logo);
	
	local btn1 = createBtn(gameGroup, "goto: pageV", display.returnMiddleXY, function(e)
		composer.gotoScene("pageV");
	end);
	table.insert(UIs, btn1);
	
	local btn2 = createBtn(gameGroup, "goto: pageH", function()
		return W/2, H/2 + 60;
	end, function(e)
		composer.gotoScene("pageH");
	end);
	table.insert(UIs, btn2);
	
	local btn2 = createBtn(gameGroup, "lock: portrait", function()
		return W/2, H/2 + 120;
	end, function(e)
		-- composer.gotoScene("pageH");
		orientation.lock("portrait")
	end);
	table.insert(UIs, btn2);
	
	local btn2 = createBtn(gameGroup, "lock: landscape", function()
		return W/2, H/2 + 180;
	end, function(e)
		-- composer.gotoScene("pageH");
		orientation.lock("landscape")
	end);
	table.insert(UIs, btn2);
	
	local btn2 = createBtn(gameGroup, "unlock screen", function()
		return W/2, H/2 + 240;
	end, function(e)
		-- composer.gotoScene("pageH");
		orientation.unlock()
	end);
	table.insert(UIs, btn2);
	
	-- orientation.lock("portrait")
	-- orientation.lock("portraitUpsideDown")
	-- orientation.lock("landscape")
	-- orientation.lock("landscapeLeft")
	-- orientation.lock("landscapeRight")
	-- orientation.lock("all")
	
	-- orientation.lock("landscape")
	-- orientation.unlock()
	
	-- local dtxt = display.newText(gameGroup, "Nunito-Black.ttf\rNunito-Black.ttf", 0, 0, 'Nunito-Black', 30);
	-- function dtxt:updateXY()
		-- dtxt.x, dtxt.y = 200, 190;
	-- end
	-- dtxt:updateXY();
	-- table.insert(UIs, dtxt);
	
	-- local dtxt = display.newText(gameGroup, "Nunito-Black.ttf\r\nNunito-Black.ttf", 0, 0, 'Nunito-Black', 30);
	-- function dtxt:updateXY()
		-- dtxt.x, dtxt.y = W-200, 190;
	-- end
	-- dtxt:updateXY();
	-- table.insert(UIs, dtxt);
	
	-- local metrics = graphics.getFontMetrics('Nunito-Black', 20);
	-- local text = "Nunito Black ttf";

	-- text = text.. ", ASCENT:" ..math.round(metrics.ascent);
	-- text = text.. ", DESCENT:".. math.round(metrics.descent);
	-- text = text..  ", LEADING:".. math.round(metrics.leading);
	-- text = text..  ", HEIGHT:".. math.round(metrics.height);
	
	-- local dtxt = display.newText({
		-- parent = gameGroup, 
		-- width = 200,
		-- text = text,
		-- font = 'Nunito-Black',
		-- fontSize = 20,
		-- align  = 'center',
		-- x = W/2,
		-- y = 190
	-- });
	
	-- function dtxt:updateXY()
		-- dtxt.x, dtxt.y = W/2, 600;
	-- end
	-- dtxt:updateXY();
	-- table.insert(UIs, dtxt);
end

function scene:resize( event )
	print('scene: resize');
    -- Use display.contentCenterX and display.contentCenterY for centering
	for i=1,#UIs do -- clean up nil pointers!
		local mc = UIs[i];
		if mc and mc.updateXY then
			mc:updateXY();
		end
		if mc and mc.updateWH then
			mc:updateWH();
		end
	end
	
	-- display.remove(itxt);
	
	-- timer.performWithDelay(100, function()
		-- itxt = native.newTextField(W/2, H*0.28, 200, 30);
	-- end)
end

function scene:show( event )
    local sceneGroup = self.view
    local phase = event.phase
 
    if ( phase == "will" ) then
        -- Code here runs when the scene is still off screen (but is about to come on screen)
 
    elseif ( phase == "did" ) then
        -- Code here runs when the scene is entirely on screen
		checkResize();
		
		itxt = native.newTextField(W/2, 260, 200, 30);
		function itxt:updateXY()
			self.x, self.y = W/2, 260;
		end
		table.insert(UIs, itxt);
    end
end

function scene:hide( event )
    local sceneGroup = self.view
    local phase = event.phase
 
    if ( phase == "will" ) then
        -- Code here runs when the scene is on screen (but is about to go off screen)
		display.remove(itxt);
		itxt = nil;
    elseif ( phase == "did" ) then
        -- Code here runs immediately after the scene goes entirely off screen
		
    end
end
 
function scene:destroy( event )
    local sceneGroup = self.view
    -- Code here runs prior to the removal of scene's view
 
end
 
 
-- -----------------------------------------------------------------------------------
-- Scene event function listeners
-- -----------------------------------------------------------------------------------
scene:addEventListener( "create", scene )
scene:addEventListener( "show", scene )
scene:addEventListener( "hide", scene )
scene:addEventListener( "resize", scene )
scene:addEventListener( "destroy", scene )
-- -----------------------------------------------------------------------------------
 
return scene