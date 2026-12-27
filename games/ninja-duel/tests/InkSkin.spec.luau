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
-- (26/12) each of the DESIGN's new screens keeps its own colours: its root is known here, by the name its module gives it
test("every page made with the DESIGN's kit keeps its colours, whatever its size: none is forgotten",function()
	local fs=require("@lune/fs")
	local skin=setmetatable({},{__index=S})
	local function piece(class,parent) return {Name="Key",Parent=parent,IsA=function(_,c) return c==class end,FindFirstAncestor=function() return nil end,FindFirstAncestorWhichIsA=function() return nil end} end
	local seen,files={},0
	local function top(name,file) assert(S.OWN[name],file..": « "..name.." » is painted over (Client/InkSkin, S.OWN)");seen[name]=true;assert(skin:skipped(piece("Frame",{Name="Row",Parent={Name=name}}))==true and skin:skipped({Name=name})==true) end
	for _,file in fs.readDir("src/Client") do
		local src=if string.sub(file,-5)==".luau" then fs.readFile("src/Client/"..file) else ""
		if not string.find(src,"require(script.Parent.Ink)",1,true) then continue end
		files+=1
		-- its own screen, else each frame it lays on the HUD or on the glass
		local own=false
		for name in string.gmatch(src,'%w+%.Name="(NinjaDuel%w+)"') do if name~="NinjaDuelDressingRoom" then own=true;top(name,file) end end
		for class,parent,name in string.gmatch(src,'K%.make%("(%a+)",([%w%. ]+),{Name="(%w+)"') do
			local last=string.match(parent,"(%a+)$")
			-- (a sheet that hangs in the world is marked piece by piece: Client/TalkTag)
			if not own and class~="BillboardGui" and (last=="gui" or last=="glass" or last=="layer") then top(name,file) end
		end
		-- (27/12) the pages made on Client/DuelPage: their name, their ground's
		for name in string.gmatch(src,'%.SPEC={name="(%w+)"') do top(name,file);top(name.."Ground",file) end
	end
	assert(files>=14,"only "..files.." files")
	for _,name in {"DuelPage","DuelPageGround","MarketPage","MarketPageGround","CreatorPage","CreatorGround","RankPath","FightPoster","NinjaDuelSay","PageMenu","Dressing4"} do assert(seen[name],name.." was not looked at") end
	-- (the ones whose sheets are made by Client/Glass)
	for _,name in {"NinjaDuelAskGlass","NinjaDuelCurtain","NinjaDuelCurtainGlass","NinjaDuelTalkGlass"} do assert(S.OWN[name],name) end
	assert(not skin:skipped(piece("Frame",{Name="Shop",Parent={Name="NinjaDuelHUD"}})),"everything is left alone")
	-- what would happen to an ivory key on a large screen
	assert(S.background(roblox.Color3.fromHex("#F3EAD8"),0,"frame",34,34,roblox.Color3.new())~=nil,"the trap is gone: this test with it")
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
-- (24/12, DEC-070; François will try it on a PlayStation)
test("a pad on a page: the page on top, its first button, the nearest once it is drawn again",function()
	local F=H.load("Client/PadFocus")
	local low,high={root={ZIndex=40}},{root={ZIndex=70}}
	assert(F.top({low,high})==high and F.top({high,low})==high and F.top({})==nil,"the page on top")
	local buttons={{x=300,y=40,w=80,h=40,button="tab2"},{x=100,y=44,w=80,h=40,button="tab1"},{x=100,y=300,w=200,h=60,button="fight"},{x=0,y=0,w=0,h=0,button="nothing"}}
	assert(F.first(buttons)=="tab1","from the top, then the left")
	assert(F.nearest(buttons,210,320)=="fight" and F.nearest(buttons,330,60)=="tab2","where he was")
	assert(F.first({})==nil and F.nearest({},1,1)==nil,"an empty page")
end)
test("a pad's own names: a PlayStation's as written, an Xbox's letters",function()
	local C=H.load("Shared/Controls")
	local label,first=C.PadLabel.Grab,C.TechniquePad[1]
	assert(C.face("A")=="×" and C.face("X")=="□" and C.padText("L3 RUN  •  × TWICE")=="L3 RUN  •  × TWICE","a PlayStation's")
	assert(C.usePad(function() return "ButtonCross" end)=="ps" and C.PadLabel.Grab==label,"a PlayStation's pad")
	assert(C.usePad(function() return "ButtonA" end)=="xbox","an Xbox's pad")
	assert(C.PadLabel.Grab=="LB + X" and C.TechniquePad[1]=="RB + X" and C.PadFace[4]=="A" and C.face("A")=="A","its letters: "..C.PadLabel.Grab)
	assert(C.padText("L3 RUN  •  × TWICE: LEAP  •  □ TALK  •  R1 JUTSU")=="LS RUN  •  A TWICE: LEAP  •  X TALK  •  RB JUTSU","a line: "..C.padText("L3 RUN  •  × TWICE: LEAP  •  □ TALK  •  R1 JUTSU"))
	assert(C.usePad(function() return "ButtonCross" end)=="ps" and C.PadLabel.Grab==label and C.TechniquePad[1]==first,"back to a PlayStation's")
end)
test("the pad in the street: the duel's buttons, one meaning each",function()
	local Fight=H.load("Client/HubFightClient")
	local K=H.envBase.Enum.KeyCode
	assert(Fight.padAct(K.ButtonX,false,false)=="Light" and Fight.padAct(K.ButtonY,false,false)=="Heavy" and Fight.padAct(K.ButtonB,false,false)=="Dodge","the blows")
	assert(Fight.padAct(K.ButtonX,false,true)=="talk","a blow in the face of whoever he talks to")
	for key,i in {ButtonX=1,ButtonY=2,ButtonB=3,ButtonA=4} do
		local act,n=Fight.padAct(K[key],true,true)
		assert(act=="tech" and n==i,"R1 + "..key)
	end
	assert(Fight.padAct(K.ButtonA,false,false)==nil and Fight.padAct(K.ButtonR1,true,false)==nil,"the jump and R1 alone are not ours")
end)
test("a page is known by its size: a window's, and a phone's",function()
	S.view=nil
	assert(S.isPage(1200,640) and not S.isPage(500,380) and not S.isPage(740,353),"a window: 420 tall at least")
	S.view=388
	assert(S.isPage(740,353) and not S.isPage(392,304),"a phone: most of its height")
	S.view=nil
end)
print(string.format("InkSkin: %d passed",passed))
