-- Not a test: the rhythm of each kit's string, in the hand (24/12 and 25/12, DEC-070: a blow
-- one can read, that holds until the next one, the last wound up longer). The button
-- hammered against a body that stands there, then against one that guards as soon as it may.
-- lune run tests/Rhythm.sim.luau [kit ...]
local H=require("./Harness")
local V=H.V
local Brawler=H.load("Server/Brawler")
local Config=H.load("Shared/Config")
Config.DamageScale=H.GameDamageScale
local args=require("@lune/process").args
local kits=if #args>0 then args else {"Lion","Leaf","Flashstep","Mirage","GentleFist","Sand","Copycat","Legion"}
local function hammer(kit,guards,foe)
	H.clearWalls()
	local c,a,b=H.duel(kit,foe or (if kit=="Leaf" then "Lion" else "Leaf"))
	c:relocate(a,V.new(0,3,2.2));c:relocate(b,V.new(0,3,-2.2))
	a.root.CFrame=H.C.lookAt(a.root.Position,b.root.Position)
	for _=1,10 do H.step(c,.02) end
	local t0,health,press=c.now,b.health,0
	local hits={}
	while c.now-t0<2 do
		if c.now-t0>=press then c:request(a,"Attack",a.root.CFrame.LookVector);press+=.06 end
		if guards and Brawler.recoverable(c,b) then c:request(b,"Guard",b.root.CFrame.LookVector) end
		H.step(c,1/60)
		if b.health<health-.01 then table.insert(hits,{at=c.now-t0,move=a.attackName,lost=health-b.health});health=b.health end
	end
	return hits
end
local function line(hits)
	local out,total={},0
	for i,h in hits do
		if i>5 then break end
		table.insert(out,string.format("%.2f %s %.1f",h.at,h.move or "?",h.lost));total+=h.lost
	end
	return table.concat(out,"  |  ")..string.format("   = %.1f",total)
end
for _,kit in kits do
	print(string.format("%-11s free   %s",kit,line(hammer(kit,false))))
	print(string.format("%-11s guards %s","",line(hammer(kit,true))))
end
