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
print(string.format("InkSkin: %d passed",passed))
