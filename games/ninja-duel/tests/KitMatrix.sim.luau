-- Not a test: one kit against the seven others, the computer at the same strength on
-- both sides (24/12: François, with THE HARD WORKER, lost 0-2 to an « easy » YELLOW
-- FLASH who kept all his health): what the kit alone changes.
-- lune run tests/KitMatrix.sim.luau <kit|all> [strength] [seeds]
-- lune run tests/KitMatrix.sim.luau pairs [strength] [seeds] [part] [parts]: raw counts, a
-- share of the pairs, for tests/kit_matrix.py (every core at work, then the table)
local H=require("./Harness")
local V=H.V
H.envBase.Random={new=function(seed)
 local state=(seed or 1)*2654435761%4294967296
 local function roll() state=(1103515245*state+12345)%2147483648;return state/2147483648 end
 return {NextNumber=function(_,a,b) local r=roll();if a and b then return a+(b-a)*r end return r end,
  NextInteger=function(_,a,b) return math.floor(a+(b-a+1)*roll()) end}
end}
local AI=H.load("Server/AI")
local Config=H.load("Shared/Config")
Config.DamageScale=H.GameDamageScale
local args=require("@lune/process").args
local kits={"Leaf","Lion","Flashstep","Mirage","GentleFist","Sand","Copycat","Legion"}
local which=args[1] or "Leaf"
local x=tonumber(args[2]) or 1
local seeds=tonumber(args[3]) or 6
local function round(ka,kb,seed,side)
	H.clearWalls()
	local c,a,b,match=H.duel(if side==1 then ka else kb,if side==1 then kb else ka)
	a.locked=true;b.locked=true -- (26/12) as every match starts (Matches): unlocked, nothing turned them towards each other here
	c:relocate(a,V.new(0,3,14));c:relocate(b,V.new(0,3,-14))
	local one,two=AI.new(c,a,seed*7+side,AI.between(x)):withStrategy(),AI.new(c,b,seed*13+side,AI.between(x)):withStrategy()
	local t=0
	while match.phase=="Duel" and t<120 do one:update(c.now);two:update(c.now);H.step(c,.02);t+=.02 end
	local fa,fb=math.max(0,a.health)/a.def.Health,math.max(0,b.health)/b.def.Health
	local mine,his=if side==1 then fa else fb,if side==1 then fb else fa
	return mine>his,mine,his,t
end
if which=="pairs" then
	local part,parts=tonumber(args[4]) or 0,tonumber(args[5]) or 1
	local at=0
	for i,ka in kits do for j=i+1,#kits do
		at+=1
		if at%parts~=part then continue end
		local kb,w,time,n=kits[j],0,0,0
		for seed=1,seeds do for side=1,2 do
			local won,_,_,t=round(ka,kb,seed,side)
			if won then w+=1 end
			time+=t;n+=1
		end end
		print(string.format("%s %s %d %d %.1f",ka,kb,w,n,time))
	end end
	return
end
-- "all": each pair once, then the share of its rounds each kit wins over the seven others
if which=="all" then
	local won,n,rows={},{},{}
	for _,k in kits do won[k]=0;n[k]=0;rows[k]={} end
	for i,ka in kits do for j=i+1,#kits do
		local kb=kits[j]
		local w=0
		for seed=1,seeds do for side=1,2 do if round(ka,kb,seed,side) then w+=1 end end end
		local all=seeds*2
		won[ka]+=w;won[kb]+=all-w;n[ka]+=all;n[kb]+=all
		rows[ka][kb]=w/all*100;rows[kb][ka]=(all-w)/all*100
	end end
	print("force "..x.." : part des manches gagnées par la ligne contre la colonne")
	local head={string.format("%-11s","")}
	for _,k in kits do table.insert(head,string.format("%6s",string.sub(k,1,6))) end
	print(table.concat(head," ").."  TOTAL")
	for _,k in kits do
		local line={string.format("%-11s",k)}
		for _,o in kits do table.insert(line,if o==k then "     -" else string.format("%5.0f%%",rows[k][o])) end
		print(table.concat(line," ")..string.format("  %3.0f%%",won[k]/n[k]*100))
	end
	return
end
do
	local ka=which
	local won,n,line=0,0,{}
	for _,kb in kits do
		if kb==ka then continue end
		local w,left,time=0,0,0
		for seed=1,seeds do for side=1,2 do
			local ok,mine,his,t=round(ka,kb,seed,side)
			if ok then w+=1 end
			left+=mine-his;time+=t
		end end
		won+=w;n+=seeds*2
		table.insert(line,string.format("%s %d%% (%+.0f%% de vie, %.0f s)",kb,w/(seeds*2)*100,left/(seeds*2)*100,time/(seeds*2)))
	end
	print(string.format("%-10s à force %.1f : %d%% des manches | %s",ka,x,won/n*100,table.concat(line,"  ")))
end
