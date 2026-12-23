-- (DESIGN 18/12) The ink skin's rules (Client/InkSkin): a paper card becomes
-- a wash of ink, a red button takes the chakra, an ink button keeps its ink,
-- small pieces and the game's own colours stay; text turns cream on the ink,
-- ink on the chakra.
local H=require("./Harness")
local roblox=require("@lune/roblox")
H.envBase.Font=setmetatable({new=function() return {} end},{})
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local S=H.load("Client/InkSkin")
local C=roblox.Color3.fromRGB
local wind=C(111,227,193)
test("paper cards become ink, small pieces stay",function()
	local c,a,m=S.background(C(234,225,207),0,"frame",400,300,wind)
	assert(c==S.INK and a>=S.WASH and m=="paper")
	assert(S.background(C(234,225,207),0,"frame",300,24,wind)==nil,"a bar stays")
	local _,page=S.background(C(234,225,207),0,"frame",1500,800,wind)
	assert(page<=.05 and a>=.2,"a page does not show the screen behind it, a card a little")
	assert(S.background(C(234,225,207),.8,"frame",300,300,wind)==nil,"a veil stays")
end)
test("buttons: red takes the chakra, ink a touch of it, others stay",function()
	local c,_,m=S.background(C(195,18,29),0,"button",140,60,wind)
	assert(c==wind and m=="action")
	c,_,m=S.background(C(20,16,17),0,"button",140,60,wind)
	assert(m=="ink" and c==S.INK)
	assert(select(3,S.background(C(234,225,207),0,"button",250,27,wind))=="paper" and S.background(C(234,225,207),0,"button",27,27,wind)==nil,"a low wide button is a button, a keycap is not")
	assert(S.background(C(195,18,29),0,"frame",400,40,wind)==nil,"a red frame (damage, the opponent) stays")
	assert(S.background(C(82,177,244),0,"button",140,60,wind)==nil)
end)
test("text: cream on the ink, ink on the chakra",function()
	assert(S.text(C(20,16,17))==S.CREAM)
	assert(S.text(C(94,79,67))==S.SOFT)
	assert(S.text(C(195,18,29))==S.RED_TEXT)
	assert(S.text(C(242,237,228))==nil)
	assert(S.text(C(242,237,228),true)==S.INK)
end)
-- (23/12, the playtest) a page paints every word it holds
test("the names written on the drawn village keep their ink, even when their page is painted",function()
	local village={Name="Village"}
	local function label(under) return {TextColor3=C(20,16,17),BackgroundTransparency=1,Font=0,IsA=function(_,c) return c=="TextLabel" or c=="GuiObject" end,
		FindFirstAncestor=function(_,n) return if under and n=="Village" then village else nil end,FindFirstAncestorWhichIsA=function() return nil end,Name="TextLabel"} end
	local skin=setmetatable({done={},grounds={},sized={},actions={},inks={}},{__index=S})
	skin.groundOf=function() return "dark" end
	local name,word=label(true),label(false)
	skin:paintText(name);skin:paintText(word)
	assert(name.TextColor3==C(20,16,17),"the map's name turned cream on cream")
	assert(word.TextColor3==S.CREAM,"a card's word stayed in ink on the ink")
end)
test("the gamepad's ring shows with a gamepad only, and waits meanwhile",function()
	local F=H.load("Client/PadFocus")
	assert(F.isPad("Gamepad1") and not F.isPad("Keyboard") and not F.isPad("MouseButton1") and not F.isPad("Touch"))
	local a,b={},{}
	local yes=function() return true end
	local no=function() return false end
	local show,keep=F.settle(a,nil,false,yes);assert(show==nil and keep==a,"shown with the keyboard")
	show,keep=F.settle(nil,a,true,yes);assert(show==a and keep==nil,"not given back to the pad")
	show,keep=F.settle(nil,a,true,no);assert(show==nil and keep==nil,"a closed screen's button given back")
	show,keep=F.settle(b,a,true,yes);assert(show==b,"the screen's own choice lost")
	show,keep=F.settle(nil,a,false,yes);assert(show==nil and keep==a,"forgotten while the keyboard speaks")
end)
test("a page is known by its size: a window's, and a phone's",function()
	S.view=nil
	assert(S.isPage(1200,640) and not S.isPage(500,380) and not S.isPage(740,353),"a window: 420 tall at least")
	S.view=388
	assert(S.isPage(740,353) and not S.isPage(392,304),"a phone: most of its height")
	S.view=nil
end)
print(string.format("InkSkin: %d passed",passed))
