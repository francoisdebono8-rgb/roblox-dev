-- What is written over the village is not seen through a page (01/01/2027, François, in the wardrobe: « ça aussi on voit les écrits
-- derrière »): the masters' names, the rivals', the players', the rogues', what passers-by say, whoever made them and whenever
-- (Client/WorldWords), as long as something is over the village (Client/HubClient, Hub:covered). Headless; the picture is a Studio check.
local H=require("./Harness")
local fs=require("@lune/fs")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local instance=H.stubScene()
H.envBase.task={spawn=function(f,...) f(...) end,wait=function() return 0 end,defer=function(f,...) f(...) end,delay=function() end}
local function new(class,name,parent)
	local o=instance(class);o.Name=name or class
	rawset(o,"FindFirstAncestor",function(self,n) local up=self.Parent;while up do if up.Name==n then return up end;up=up.Parent end;return nil end)
	if class=="BillboardGui" then o.StudsOffsetWorldSpace=H.V.new(0,0,0);o.Enabled=true end
	o.Parent=parent
	return o
end
local W=H.load("Client/WorldWords")
local screen,world=new("PlayerGui","PlayerGui"),new("Workspace","Workspace")
local heard={}
local left={}
for _,root in {screen,world} do
	rawset(root,"DescendantAdded",{Connect=function(_,fn) heard[root]=fn end})
	rawset(root,"DescendantRemoving",{Connect=function(_,fn) left[root]=fn end})
end
local function away(gui) return gui.StudsOffsetWorldSpace.Y<-9e4 end

test("under a page no word of the village, those there and those to come; each back where it was",function()
	local hub=new("Folder","NinjaDuelHub",world)
	local name=new("BillboardGui","NinjaHubMarker",screen)
	local tag=new("BillboardGui","ThugTag",new("Part","Root",hub))
	local talk=new("BillboardGui","TalkTag",screen);talk.StudsOffsetWorldSpace=H.V.new(0,3.1,0)
	W.start({screen,world})
	W.cover(false)
	assert(not away(name) and not away(tag) and not away(talk),"gone while he walks")
	W.cover(true)
	assert(away(name) and away(tag) and away(talk),"seen under the page")
	-- its own rule goes on meanwhile: what it asks stands, and is not seen either
	name.Enabled=false;tag.Enabled=true
	local late=new("BillboardGui","Say",new("Part","Head",hub));heard[world](late)
	assert(away(late),"said under the page, and seen")
	W.cover(true)
	W.cover(false)
	assert(not away(name) and not away(tag) and not away(late),"still gone after the page")
	assert(name.Enabled==false and tag.Enabled==true,"its own rule was changed")
	assert(math.abs(talk.StudsOffsetWorldSpace.Y-3.1)<1e-6,"not back over his head")
	-- (02/01/2027) none is forgotten while it is there: neither list lets go of a label nobody else names
	assert(getmetatable(W.list)==nil and getmetatable(W.was)==nil,"its memory lets go of them")
	-- one that leaves, for good or to hang elsewhere: back where it was, and no more in the lists
	W.cover(true);left[screen](talk)
	assert(W.list[talk]==nil and W.was[talk]==nil and math.abs(talk.StudsOffsetWorldSpace.Y-3.1)<1e-6,"kept after it has gone")
	heard[world](talk);assert(away(talk),"hung elsewhere under the page, and seen")
	W.cover(false);assert(math.abs(talk.StudsOffsetWorldSpace.Y-3.1)<1e-6)
end)
-- (02/01/2027, counted in Studio: every tree of the forest laid five times at its place; four labels of sixteen forgotten) Luau drops from a
-- weak table an instance no script names any more, though it is still in the world. What must not be done twice, or must be put back, is held.
test("what a screen or the server must remember of a thing in the world is not in a weak table",function()
	for file,names in {["Client/HubDress"]={"copiesOf=","local done=","local watched="},["Client/WorldWords"]={"W.list=","was="},["Client/LightBudgetFX"]={"local tracked=","local off="},
		["Client/HubBody"]={"Body.crowd="},["Server/WorldReaction"]={"parts="}} do
		local src=fs.readFile("src/"..file..".luau")
		for _,name in names do
			local at=string.find(src,name.."{",1,true)
			assert(at,file..": "..name.." is not held")
		end
	end
end)

test("what is written in a fight is the fight's, an effect an effect, and what a page writes over its ninja the page's",function()
	local duel=new("Folder","Duel_1",new("Folder","NinjaDuels",world))
	local hit=new("BillboardGui","Hit",new("Part","Head",duel));heard[world](hit)
	local fx=new("BillboardGui","Number",new("Folder","NinjaDuelFX",world));heard[world](fx)
	local spark=new("BillboardGui","FXSprite",new("Folder","NinjaDuelSprites",screen));heard[screen](spark)
	local title=new("BillboardGui","DressingTitle",new("Model","PageNinja",new("Folder","Dressing",world)));heard[world](title)
	W.cover(true)
	assert(not away(hit) and not away(fx),"a blow's number is gone")
	assert(not away(spark) and not away(title),"a page lost its own")
	W.cover(false)
end)

test("when something is over the village: a page, the menu, somebody who speaks, a thief, the end of a duel; never the walk nor a fight",function()
	local Hub=H.load("Client/HubClient")
	local function hub(o)
		local self={active=true,board=false,menuOpen=false,ink={menu4={}},phase="Selection",panel=false,bar=false,lens=false}
		for k,v in o do self[k]=v end
		self.anyPanel=function(s) return s.panel end;self.barred=function(s) return s.bar end;self.menuHolds=function(s) return s.lens end
		return Hub.covered(self)
	end
	assert(hub({})==false,"covered while he walks")
	for what,o in {page={panel=true},menu={menuOpen=true},someone={lens=true},thief={bar=true},roster={board=true},result={active=false,phase="Result"},choice={active=false,phase="Pick"}} do
		assert(hub(o)==true,what..": the village's words are seen over it")
	end
	assert(hub({active=false,phase="Duel"})==false,"a fight hides what is said in it")
	-- asked on every frame, before the village stops for a duel
	local src=fs.readFile("src/Client/HubClient.luau")
	local step=string.match(src,"function Hub:step%(dt%).-\nend\n")
	assert(string.find(step,"WorldWords.cover(self:covered())",1,true)<string.find(step,"if not self.active then return end",1,true),"not asked in a duel")
end)

test("nobody else moves those labels in the world (they would come back under a page)",function()
	for _,file in fs.readDir("src/Client") do
		if file=="WorldWords.luau" or file=="VfxKit.luau" then continue end -- (an effect's sprites: W.OTHERS)
		-- (said as it is made, on the line that makes it)
		for line in string.gmatch(fs.readFile("src/Client/"..file),"[^\n]+") do
			if string.find(line,"StudsOffsetWorldSpace",1,true) then assert(string.find(line,"BillboardGui",1,true),file.." moves a label after it is made") end
		end
	end
end)
print("WorldWords: "..passed.." passed")
