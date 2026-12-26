-- The eye's other half (server, in Play, never in the game): two fighters where they are wanted, the other one still.
--   local S=require(game.ReplicatedStorage.NDEye.EyeS)
--   S.duel("Lion","GentleFist",4.6)      -- a duel, both placed 4.6 studs apart, the rival frozen
--   S.place(6)                            -- again; S.wake() lets him fight
local S={}
local function player() return game:GetService("Players"):GetPlayers()[1] end
function S.matches() return require(game:GetService("ServerScriptService").NinjaDuelServer.Thieves).matches end
function S.session() return S.matches().sessions[player()] end
function S.place(d,opts)
	opts=opts or {}
	local s=S.session();if not s then return {none=true} end
	s.botFrozen=true;s.introUntil=nil
	s.bot.move=Vector3.zero;s.bot.sprinting=false;s.bot.guarding=opts.guard==true
	local o=s.origin
	s.combat:relocate(s.human,o+Vector3.new(0,3,d/2));s.combat:relocate(s.bot,o+Vector3.new(0,3,-d/2))
	s.bot.health=opts.health or 100000;s.human.health=1000;s.human.chakra=100;s.human.locked=true;s.bot.locked=true
	if s.human.cooldowns then table.clear(s.human.cooldowns) end
	return {dist=(s.human.root.Position-s.bot.root.Position).Magnitude,phase=s.phase,round=s.round,me=s.human.fighterId,foe=s.bot.fighterId}
end
function S.duel(kit,foe,d,opts)
	local M=S.matches();local P=player()
	M:selection(P);task.wait(.6);M:start(P,kit,foe or "Leaf",false,{})
	local t=os.clock();while not (M.sessions[P] and M.sessions[P].phase=="Duel") and os.clock()-t<12 do task.wait(.1) end
	task.wait(.3);return S.place(d or 4.6,opts)
end
function S.wake() local s=S.session();s.botFrozen=false end
return S
