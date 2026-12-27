-- The fight screen's words (QA test of b822ee5, 12/11): « SōSHūHA » and
-- « GōRIKI SENPū » (string.upper leaves the long vowels small), « KNOCK
-- AWAY • E TO CHASE » and « E / SPACE – CHASE » at once, « BUSY — STILL IN
-- YOUR MOVE » mid-screen in autopilot, « NARUTO UZUMAKI RENDAN » small on two
-- lines on Naruto's card 4. Headless: the words and the rules that pick
-- them; their size on screen is a Studio check.
local H=require("./Harness")
local fs=require("@lune/fs")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local Text=H.load("Shared/Text")
local Fighters=H.load("Shared/Fighters")
local BetaRoster=H.load("Shared/BetaRoster")
local SealJutsu=H.load("Shared/SealJutsu")

test("capitals keep the long vowels and the accents",function()
	assert(Text.upper("Sōshūha")=="SŌSHŪHA",Text.upper("Sōshūha"))
	assert(Text.upper("Gōriki Senpū")=="GŌRIKI SENPŪ",Text.upper("Gōriki Senpū"))
	assert(Text.upper("Ōtsutsuki ā ē ī")=="ŌTSUTSUKI Ā Ē Ī")
	assert(Text.upper("Chûnin à l'école")=="CHÛNIN À L'ÉCOLE",Text.upper("Chûnin à l'école"))
	assert(Text.upper("12 ÷ 3")=="12 ÷ 3","the division sign changed")
	assert(Text.upper(nil)=="")
	-- (26/11, seen in the game: « GENIN TUNIC ¤� NAVY ») a player's locale
	-- turned the first byte of « • » into another: the punctuation stays whole,
	-- and string.upper (locale-dependent on a player's machine) is not used
	assert(Text.upper("Genin tunic • navy — wait…")=="GENIN TUNIC • NAVY — WAIT…",Text.upper("Genin tunic • navy — wait…"))
	local fs=require("@lune/fs")
	assert(not string.find(fs.readFile("src/Shared/Text.luau"),"string.upper(",1,true),"Text.upper calls string.upper again")
end)

test("no name on the beta's screen keeps a small long vowel once in capitals",function()
	local function check(name)
		local up=Text.upper(name)
		for lower in Text.LONG do assert(not string.find(up,lower,1,true),name.." stays "..up) end
	end
	for _,id in BetaRoster do
		local def=Fighters[id]
		check(def.Name);check(def.FullName or "");check(def.Title or "")
		for _,spec in def.Techniques do check(spec.Name) end
		for _,spec in def.SealJutsu or {} do check(spec.Name) end
	end
	for _,list in SealJutsu do if type(list)=="table" then for _,spec in list do if type(spec)=="table" and spec.Name then check(spec.Name) end end end end
end)

-- (26/11, seen in the forest) the coach's keycap holds a key with its moment
test("the coach's keycap widens for a key with its moment",function()
	local UI=H.load("Client/UI")
	assert(UI.coachCapWidth("Q")==UI.COACH_CAP[1] and UI.coachCapWidth("SPACE")==UI.COACH_CAP[1],"a key alone")
	assert(UI.coachCapWidth("Q as his blow lands")==UI.COACH_CAP[3],"a key with its moment")
	assert(UI.coachCapWidth("hold C + 1-5")==UI.COACH_CAP[2],"a held key")
	assert(620-(UI.COACH_CAP[3]+42)>=260,"the title keeps room")
end)

test("the screen's capitals go through Text.upper",function()
	-- (26/11, passe 2) every screen of the client, not four of them
	local paths={}
	for _,name in fs.readDir("src/Client") do if string.sub(name,-5)==".luau" then table.insert(paths,"src/Client/"..name) end end
	assert(#paths>40,"the client's files were not read")
	for _,path in paths do
		local src=fs.readFile(path)
		local n=0
		for line in string.gmatch(src,"[^\n]+") do
			-- (the private code box and a one-letter initial stay ASCII)
			if string.find(line,"string.upper(",1,true) and not string.find(line,"codeBox.Text",1,true) and not string.find(line,"widget.initial",1,true) then
				n+=1;print("  "..path..": "..line)
			end
		end
		assert(n==0,path.." still writes "..n.." name(s) with string.upper")
	end
end)

test("a jutsu card names it short enough for its card: Naruto's card 4 reads UZUMAKI RENDAN",function()
	local rendan
	for _,spec in Fighters.Legion.Techniques do if spec.Id=="NarutoRendan" then rendan=spec end end
	assert(rendan and Text.upper(rendan.CardName or rendan.Name)=="UZUMAKI RENDAN","Naruto's card 4 is "..tostring(rendan and (rendan.CardName or rendan.Name)))
	for _,id in BetaRoster do
		for _,spec in Fighters[id].Techniques do
			local card=spec.CardName or spec.Name
			assert(#card<=20,id.." card « "..card.." » is "..#card.." letters (two small lines on its card)")
		end
	end
	local src=fs.readFile("src/Server/Matches.luau")
	assert(string.find(src,"card=spec.CardName",1,true),"the snapshot does not send the short name")
	assert(string.find(fs.readFile("src/Client/UI.luau"),"Text.upper(tech.card or tech.name)",1,true),"the card does not take the short name")
end)

test("the chase is said once: the hint stays quiet while the cue says it",function()
	local UI=H.load("Client/UI")
	assert(UI.cueNamesChase("KNOCK AWAY • E TO CHASE"))
	assert(UI.cueNamesChase("BLADE • E TO PURSUE"))
	assert(UI.cueNamesChase("THROWN • × TO CHASE"),"the pad's cue")
	assert(not UI.cueNamesChase("PARRY") and not UI.cueNamesChase("") and not UI.cueNamesChase(nil))
	assert(string.find(fs.readFile("src/Client/UI.luau"),"h.pursuit>0 and not UI.cueNamesChase(self.cue.Text)",1,true),"the chase hint ignores the cue")
end)

test("no quiet reason for a fighter the player does not drive (autopilot, a watched match)",function()
	H.workspace.GetServerTimeNow=function() return 4000 end
	local World=H.load("Server/World")
	World.arena=function() end
	World.rig=function(parent,def,cf,name) return H.buildRig(parent,def,cf,name) end
	local Matches=H.load("Server/Matches")
	local m=Matches.new({FireClient=function() end})
	local player={UserId=91,Name="P91",DisplayName="P91",Parent=H.Players}
	m:selection(player)
	assert(m:start(player,"Lion","Sand"))
	local s=m.sessions[player]
	s.combat:quiet(s.human,"BUSY")
	assert(m:view(s,s,s.human,s.bot).human.quiet=="BUSY","the player's own refused press says nothing")
	s.autopilot=true
	assert(m:view(s,s,s.human,s.bot).human.quiet==nil,"autopilot: BUSY on screen")
	s.autopilot=nil;s.spectate=true
	assert(m:view(s,s,s.human,s.bot).human.quiet==nil,"a watched match: BUSY on screen")
end)

-- (26/11, the CM's Banter) the result's last word from the other side
test("the result gives the other side's last word: the bandit, a rogue, the inspiration who dared him",function()
	local UI=H.load("Client/UI")
	assert(UI.lastWord(nil)==nil and UI.lastWord({mastery=5})==nil,"a word from nobody")
	assert(UI.lastWord({forest={won=true,say={who="FOREST BANDIT",line="Fine! Take the road!"}}})=="FOREST BANDIT: “Fine! Take the road!”","the bandit's word")
	assert(UI.lastWord({challenge={say={who="",line="Predictable."}}})=="“Predictable.”","a word without a name")
	assert(UI.lastWord({thug={say={line=""}}})==nil,"an empty word")
end)

-- (OUTILLEUR 27/11) a lost final does not say « ADVANCES »; the keys are
-- shown with the player's own keyboard (AZERTY: ZQSD, dodge A)
test("the final's winner wins it, and the controls speak the player's keyboard",function()
	local UI=H.load("Client/UI")
	assert(UI.resultLine({cup={next={round=1}}},"X")=="X  ADVANCES","a quarter-final")
	assert(UI.resultLine({cup={next={round=3}}},"X")=="X  WINS THE TOURNAMENT","the final")
	assert(UI.resultLine({cup={out=true,eliminatedIn="FINAL"}},"X")=="X  WINS THE TOURNAMENT","a lost final")
	assert(UI.resultLine({},"X")=="X  WINS","a duel")
	assert(UI.resultLine({},"X","THE AVENGER")=="VS  THE AVENGER" and UI.resultLine({cup={next={round=1}}},"X","Y")=="YOU BEAT  Y","whom he beat")
	assert(UI.resultLine({cup={next={round=3}}},"X","Y")=="X  WINS THE TOURNAMENT","the final keeps its words")
	local Controls=H.load("Shared/Controls")
	local azerty={W="Z",A="Q",S="S",D="D",Q="A",Z="W"}
	assert(Controls.localize("WASD",azerty)=="ZQSD" and Controls.localize("Q",azerty)=="A","AZERTY keys")
end)

-- (23/12, the playtest F106, F207, F208) the ultimate's black bars cut the
-- portraits and the scrolls, and its name was written twice
test("under an ultimate's bars the HUD steps aside, and one name is enough",function()
	local UI=H.load("Client/UI")
	assert(UI.hudShown("Duel",false,false,false) and not UI.hudShown("Duel",true,false,false) and not UI.hudShown("Result",false,false,false))
	assert(not UI.hudShown("Duel",false,true,false),"the HUD is cut by the bars")
	assert(UI.hudShown("Duel",false,true,true),"no K.O. on screen")
	local U=H.load("Client/UltimateFX")
	assert(U.saidBy("HIDDEN LOTUS","HIDDEN LOTUS") and U.saidBy("CHIDORI: RAIKIRI","RAIKIRI") and U.saidBy("CHIDORI: LION'S STRIKE","CHIDORI"),"said twice")
	assert(not U.saidBy("CHIDORI: LION'S STRIKE","LION COMBO") and not U.saidBy("64 PALMS OF THE EIGHT","U") and not U.saidBy("NARUTO RENDAN","U"),"another word was lost")
end)

-- (23/12, the playtest F50, F69, F171) « des mots trop compliqués »
test("a fight speaks plainly: the key to press or one short thing, no engine word",function()
	local UI=H.load("Client/UI")
	local Words=H.load("Client/FightWords")
	local Controls=H.load("Shared/Controls")
	local P=Controls.PadLabel
	assert(UI.fightWord("WALL SPLAT • E PURSUE • HEAVY BOUNCE",true,false)=="E TO CHASE")
	assert(UI.fightWord("WALL SPLAT • E PURSUE • HEAVY BOUNCE",true,true)==P.Pursuit.." TO CHASE")
	-- its key is on the hint line as long as the window is open (UI.conversion)
	assert(UI.fightWord("SHADOW OF THE DANCING LEAF • HEAVY = PRIMARY LOTUS",true,false)=="DANCING LEAF!")
	assert(UI.fightWord("HIT • Q TO ESCAPE",true,true)==P.Dodge.." TO ESCAPE")
	assert(UI.fightWord("RUPTURE • READ",true,false)=="" and UI.fightWord("COMBO LIMIT",true,false)=="" and UI.fightWord("FLOW",true,false)=="")
	assert(UI.fightWord("FLOW ×3",true,false)=="PERFECT TIMING ×3")
	assert(UI.fightWord("GUARDED",false,false)=="","a routine word speaks")
	-- the server's own files: whatever they name, no engine word reaches the player
	local hard={"RUPTURE","SPLAT","TECH","PURSUE","EXPOSED","DISPELLED","FLOW","READ","TRACK","PUNISH","DETACH","REBOUND","NETWORK","LIMIT"}
	local seen=0
	for _,name in fs.readDir("src/Server") do
		if string.sub(name,-5)==".luau" then
			for cue in string.gmatch(fs.readFile("src/Server/"..name),'[:%.]cue%([^,]+,"([^"]+)"') do
				seen+=1
				local plain=Words.plain(cue)
				-- (the filter of UI:render lets these through)
				if string.find(cue,"READ") or string.find(cue,"WALL ") or string.find(cue,"FLOW") or string.find(cue,"GENJUTSU") or string.find(cue,"CLASH") or string.find(cue,"PUNISH")
					or string.find(cue,"GUARD BREAK") or string.find(cue,"SUBSTITUTION •") or string.find(cue,"THROW BREAK") or string.find(cue,"KNOCK AWAY") then
					for _,word in hard do assert(not string.find(" "..plain.." "," "..word.." ",1,true),name..": « "..cue.." » still says "..word.." (« "..plain.." »)") end
				end
			end
		end
	end
	assert(seen>120,"the server's words were not read: "..seen)
end)

-- (27/12, DEV) three frames for the face-cam are sold for Ryō, and nothing drew them
test("the frame he bought is round his face-cam's case, in its colour; the plain ink adds nothing",function()
	local UI=H.load("Client/UI")
	local Style=H.load("Shared/CatalogStyle")
	local widget={rimStroke={Thickness=0}}
	UI.framed(widget,{looks={frame="FrameVermilion"}});assert(widget.rimStroke.Thickness==UI.RIM and widget.rimStroke.Color==Style.frame({frame="FrameVermilion"}) and widget.rimStroke.Color~=nil)
	UI.framed(widget,{looks={frame="FrameLeaf"}});assert(widget.rimStroke.Color==Style.frame({frame="FrameLeaf"}))
	UI.framed(widget,{looks={frame="FramePlain"}});assert(widget.rimStroke.Thickness==0)
	UI.framed(widget,{looks={frame="FrameLeaf"}});UI.framed(widget,{});assert(widget.rimStroke.Thickness==0);UI.framed({},nil)
end)

-- (23/12, the playtest F134, F192) the bar was empty past 300: it is his level's now
test("the card's bar runs from what he had to what he has, through the level he gains",function()
	local UI=H.load("Client/UI")
	local function near(a,b) return math.abs(a-b)<1e-6 end
	local run=UI.levelRun(90,90);assert(#run==1 and run[1].level==1 and near(run[1].from,0) and near(run[1].to,.9),"the first duel")
	run=UI.levelRun(180,90);assert(#run==2 and run[1].level==1 and near(run[1].from,.9) and near(run[1].to,1) and run[2].level==2 and near(run[2].from,0) and near(run[2].to,.8),"a level gained")
	run=UI.levelRun(1010,110);assert(#run==2 and run[2].level==11 and near(run[2].to,.1),"past every tier")
	run=UI.levelRun(1730,0);assert(#run==1 and near(run[1].from,run[1].to) and near(run[1].to,.3),"nothing gained, nothing in red")
	assert(UI.levelRun(nil,nil)[1].level==1)
	assert(UI.wishLine(nil,50)==nil and UI.wishLine({state="loading"},50)==nil,"no profile, no promise")
end)

-- (23/12, the playtest F02 F164 F32: his bar and his two substitutions under ROUND,
-- the lesson's line over the ultimate's scroll)
test("both bars whole on each side of ROUND, the lesson's line clear of the scrolls and of the thumbs",function()
	local UI=H.load("Client/UI")
	for _,case in {{1500,197,"a window"},{1500,20,"no buttons of Roblox's"},{1536,150,"a full screen"},{1362,203,"a phone"},{1870,190,"a long phone"},{1500,300,"a small window"}} do
		local width,left=case[1],case[2]
		local span,middle=UI.bars(width,left)
		local leftEnd,rightStart=left+span,width-20-span
		assert(leftEnd<=middle-UI.ROUND_W/2 and rightStart>=middle+UI.ROUND_W/2,case[3]..": ROUND over a bar")
		assert(math.abs((middle-leftEnd)-(rightStart-middle))<.01,case[3]..": ROUND not between the two")
		assert(span-UI.PORTRAIT-24>=160,case[3]..": a bar too short to be read "..span)
	end
	assert(UI.bars(1536,20)==UI.PLATE,"a plate longer than its best")
	for shown=0,5 do
		local at=UI.coachAt(1500,shown,false)
		local cards=if shown>0 then 1500-(UI.TAG.margin+shown*UI.TAG.step+UI.TAG.ultW) else 1500
		assert(at.x+at.w/2<=cards and at.x-at.w/2>=200,"the lesson's line over the scrolls or the keys, with "..shown)
	end
	assert(UI.coachAt(1500,0,false).x==750,"alone, it is in the middle")
	local phone=UI.coachAt(1362,4,true)
	assert(phone.top and phone.y-30>=60 and phone.x-phone.w/2>280 and phone.x+phone.w/2<1362-280,"a phone's lesson under the thumbs or the plates")
end)

-- (23/12, the playtest F126)
test("a challenger's words leave his face alone, on every screen",function()
	local UI=H.load("Client/UI")
	for _,v in {{1292,853},{1000,660},{749,388},{1920,1080},{844,390},{1024,768}} do
		local view={X=v[1],Y=v[2]}
		local f=UI.hudFit(view)
		local w,h=560*f,150*f
		for _,top in {.18,.26,.34,.41,.5} do for _,x in {.35,.5,.62} do
			local hx,hy=view.X*x,view.Y*top
			local at=UI.bubbleAt(view,hx,hy,w,h,f)
			local L,R,T,B=at.x-w/2,at.x+w/2,at.foot-h,at.foot
			assert(L>=10 and R<=view.X-10 and T>=view.Y*.13 and B<=view.Y,string.format("%dx%d out of the screen",v[1],v[2]))
			-- his face: 45 px (at scale 1) each side, from its top down
			local face=45*f
			assert(B<=hy or R<=hx-face or L>=hx+face,string.format("%dx%d the bubble on his face (head at %.2f %.2f)",v[1],v[2],x,top))
		end end
	end
end)

-- (23/12, drawn with Roblox's own buttons, tools/ui) they stand in front of every page
test("a text's largest size follows its page, never under what is read; a phone's bar names him without THE",function()
	local Fit,UI=H.load("Client/TextFit"),H.load("Client/UI")
	assert(Fit.cap(24,1.5)==36,"a wide screen: the title grows with the page")
	assert(Fit.cap(34,.5)==17,"a small window: it shrinks with it")
	assert(Fit.cap(16,.5)==Fit.READ and Fit.cap(10,.5)==10,"never under the floor, nor over its own largest")
	assert(UI.plateName("THE PERFECT BROTHER",true)=="PERFECT BROTHER" and UI.plateName("THE PERFECT BROTHER",false)=="THE PERFECT BROTHER")
	assert(UI.plateName("FOREST BANDIT",true)=="FOREST BANDIT" and UI.plateName("THEO",true)=="THEO")
end)

test("on a phone: why a button did nothing is read, K.O. stands under the bodies",function()
	local UI=H.load("Client/UI")
	for _,v in {{749,388},{667,375},{978,651},{1920,1080}} do
		local scale=UI.hudFit(H.envBase.Vector2.new(v[1],v[2]))
		assert(UI.whisper(scale)*scale>=11.9,string.format("%d x %d: %.1f px",v[1],v[2],UI.whisper(scale)*scale))
	end
	assert(UI.whisper(1)==18 and UI.KO_AT>=.7 and UI.KO_PHONE>UI.KO_AT)
	-- (23/12, seen in Studio on a phone: « CLONES 6 » in 5 px) under the bars too, beside the
	-- rounds' dots there, clear of the awakening's own line (101 to 129)
	for _,s in {.55,.65,.78,.8,1,1.25} do
		local x,y,size=UI.statusAt(s,false)
		local _,low=UI.statusAt(s,true)
		assert(size*s>=11,string.format("scale %.2f: the status in %.1f px",s,size*s))
		assert(if y>=100 then x>=UI.PORTRAIT+70 and low>=129 else y+size<=100 and low==y,"the status over the dots or the awakening at "..s)
	end
end)

test("a page's title stands clear of Roblox's own buttons, a phone gives a page its window",function()
	local UI=H.load("Client/UI")
	-- the eight's page on a phone: its corner at 5,16 px, scale .68, the title at 28,10
	local x=UI.clearOf(104,58,5,16,.68,28,10)
	assert(5+x*.68>=104+4,"the title under the buttons")
	assert(UI.clearOf(104,58,300,16,.68,28,10)==28,"a page far enough right keeps its title")
	assert(UI.clearOf(104,58,5,60,.68,28,10)==28,"a page under the bar keeps its title")
	assert(UI.clearOf(0,0,5,16,.68,28,10)==28,"no buttons, nothing moved")
	local phone=UI.pageFit(H.envBase.Vector2.new(749,388),1080,520)
	assert(1080*phone<=749 and 520*phone<=388 and phone>.66,"the whole window for the page: "..phone)
	local desk=UI.pageFit(H.envBase.Vector2.new(1292,860),1080,520)
	assert(520*desk<=860-58 and desk>1,"a large window keeps the bar's room: "..desk)
	-- the wide pages on a small laptop's window: under the buttons, still whole
	local s,down=UI.underOf(162,58,H.envBase.Vector2.new(1366,768),1500,800,1366/1560)
	local top=(768-800*s)/2+down
	assert(top>=58 and top+800*s<=768 and s>.85,string.format("the page from %d to %d at %.3f",top,top+800*s,s))
	local same,still=UI.underOf(162,58,H.envBase.Vector2.new(1292,860),1500,800,1292/1560)
	assert(same==1292/1560 and still==0,"a page low enough stays where it was")
	-- the wardrobe's two layouts: three pieces a row, the bands' column in the page
	local W=H.load("Client/Wardrobe")
	for _,phoned in {true,false} do
		W.use(phoned)
		local G=W.GRID
		assert(3*G.cw+2*10+4+8<=G.w and 4*G.cw+3*10>G.w,"three pieces a row fill the grid")
		assert(G.x+G.w<=W.W-8 and W.LIST.x+W.LIST.w<=G.x and W.CASE.x+W.CASE.w<=W.LIST.x,"the columns side by side")
		assert(W.CASE.y+W.LIST_H<=W.H-10 and W.CLOSE.x+W.CLOSE.w<=W.W and W.CLOSE.y+W.CLOSE.h<=W.CASE.y,"in the page")
		assert(G.draw+13+42+34<=G.ch+2,"a piece's picture, its name and its tag one under the other")
	end
	W.use(false)
	-- a look's colours: what it is known by first, the same order each time
	local keys=W.colourKeys({Tie={1,1,1},Hair={2,2,2},Aglet={3,3,3}})
	assert(keys[1]=="Hair" and keys[2]=="Aglet" and keys[3]=="Tie" and #W.colourKeys(nil)==0)
end)

-- (25/12, François: « les attaques 1, 2, 3, 4 ne marchent pas toutes ») a technique not learned
-- yet says what opens it, and the second page of the cards its own names
test("a closed technique says what opens it: the level of its tree's floor, then his tree",function()
	local UI=H.load("Client/UI")
	local SkillTrees=H.load("Shared/SkillTrees")
	local closed=0
	for _,kit in H.load("Shared/BetaRoster") do
		for _,node in SkillTrees[kit].Nodes do
			for _,w in node.Without or {} do
				local id=string.match(tostring(w[1]),"^tech%.(.+)%.Locked$")
				if id then
					closed+=1
					local young,grown=UI.lockWord(kit,id,0),UI.lockWord(kit,id,99999)
					assert(grown=="ON YOUR TREE",kit.." "..id..": "..grown)
					assert(young=="ON YOUR TREE" or string.match(young,"^LEVEL %d+$"),kit.." "..id..": "..young)
				end
			end
		end
	end
	assert(closed>=8,"no technique to learn: "..closed)
	assert(UI.lockWord("Lion","Nothing",0)=="ON YOUR TREE","an unknown technique")
	assert(UI.pageName("Fire Release: Great Fireball")=="GREAT FIREBALL" and UI.pageName("Chidori")=="CHIDORI","the second page's names")
end)
print(string.format("NinjaDuel fight screen words (QA 12/11): %d PASS",passed))
