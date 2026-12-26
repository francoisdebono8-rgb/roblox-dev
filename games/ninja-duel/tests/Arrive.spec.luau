-- (26/12, seen in Studio image by image while trying the third-party tools, lab/outils-tiers/essais-dev) What comes out of a rush
-- was heard before he was seen there: a fight as the server sends it, thirty times a second, some hundredths late, its two bodies
-- placed as the client places them (tools/syphodev/net_view.luau: Presentation.impacts, arrive, smoothStep).
local View=require("../tools/syphodev/net_view")
local Presentation=View.Presentation
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn)
	if ok then passed+=1;print("PASS "..name) else print("FAIL "..name..": "..tostring(err));error(name..": "..tostring(err),0) end
end
local fights={}
local function fight(kit,plan) local k=kit.." "..plan;fights[k]=fights[k] or View.server(kit,plan);return fights[k] end
local LINES={{60,.03},{60,.08},{30,.05}}      -- images a second, seconds from the server
-- the blows of his own body (a double's has no name, a blade is not a body)
local OWN={light=true,finisher=true,launcher=true,palm=true,slam=true,air=true}

test("on the image his blow is heard he is drawn where it lands, out of a dash or a run as in a string, him or the other one",function()
	local n,worst,who=0,0,nil
	for _,kit in {"Lion","Leaf","Flashstep","GentleFist","Copycat"} do
		for _,plan in {"string","dash","run","jump.light"} do
			for _,foe in {false,true} do
				for _,line in LINES do
					for _,b in View.blows(fight(kit,plan),line[1],line[2],{foe=foe}) do
						if not OWN[b.style] or b.name==b.style then continue end
						n+=1
						local off=b.drawn-b.server
						if off>worst then worst=off;who=string.format("%s, %s, %s, %d images, %.0f ms",kit,b.name,if foe then "the other one" else "him",line[1],line[2]*1000) end
					end
				end
			end
		end
	end
	assert(n>200,n.." blows heard")
	assert(worst<1.1,string.format("heard with him %.1f studs short of it (%s)",worst,tostring(who)))
	-- (what it was: a dash heard from more than two studs away)
	local late=Presentation.ARRIVE.late
	Presentation.ARRIVE.late=1e9
	local was=0;for _,b in View.blows(fight("Lion","dash"),60,.05,{foe=true}) do was=math.max(was,b.drawn-b.server) end
	Presentation.ARRIVE.late=late
	assert(was>2,string.format("%.1f studs without it: this looks at nothing",was))
end)

test("taken down in his arms, he is on the floor when the floor is heard, and stays there while the screen stops",function()
	for _,foe in {false,true} do
		for _,line in LINES do
			local list,out=View.blows(fight("Leaf","air.finisher"),line[1],line[2],{foe=foe})
			local last=list[#list]
			assert(last and last.name=="Slam","the slam is not the last thing heard")
			for i=last.index,math.min(#out,last.index+math.floor(line[1]*.12)) do
				local o=out[i]
				assert(o.b.Y<3.3 and o.b.Y>1.5,string.format("held %.1f studs over the floor (%d images, %.0f ms)",o.b.Y-3,line[1],line[2]*1000))
				assert(o.a.Y<4.2 and o.a.Y>2.6,string.format("the one who holds him is at %.1f: over the floor, or in it",o.a.Y))
			end
		end
	end
end)

test("moved for a blow of his body only: not for a double's, not from afar, not for less than a stud",function()
	local V=require("./Harness").V
	local function at(px,dx,py,dy) return setmetatable({smooth={human={drawnCF={Position=V.new(0,3,dx)}},bot={drawnCF={Position=V.new(0,3,dy)}}}},{__index=Presentation}),{human={position=V.new(0,3,px)},bot={position=V.new(0,3,py)}} end
	local p,d=at(4,8,0,0);local moved=p:arrive("human",d)
	assert(moved and math.abs(moved.Z+4)<.01 and p.arriving.human and not p.arriving.bot,"four studs late: he is not moved")
	p,d=at(4,4.6,0,0);assert(p:arrive("human",d)==nil and p.arriving==nil,"moved for half a stud")
	p,d=at(14,18,0,0);assert(p:arrive("human",d)==nil and p.arriving==nil,"moved for a blow from afar")
	p,d=at(4,4,0,3);assert(p:arrive("human",d)==nil and p.arriving.bot,"the one who is struck stays behind")
	p,d=at(4,40,0,0);assert(p:arrive("human",d)==nil and p.arriving==nil,"moved across the arena")
end)

print(string.format("NinjaDuel he is there when it is heard (26/12): %d PASS",passed))
