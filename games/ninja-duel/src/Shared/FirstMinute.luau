-- The first minute (B1 lot 2, DEC-034; Codex's audit 26f8623 §3: a first
-- input in under 15 s, a first spectacular action in under 45 s, a first duel
-- within 3 minutes, few buttons at first, the full tutorial kept but not
-- imposed). From the roster's PLAY: four prompts on the field with a partner
-- who waits (move, strike, dodge, the fighter's signature), then straight into
-- a real duel against the easy AI. The full tutorial stays as TRAINING.
--
-- Shared: the server runs the steps (Server/Tutorial.firstPlan), the client
-- names them and keeps the HUD to these few controls in the first duel.
local FirstMinute={}

-- Each prodigy's signature is his second jutsu (one key: 2, □ + R1's second
-- glyph on the pad, the second jutsu button on a phone).
FirstMinute.SignatureSlot=2
-- His partner and first opponent: the story's pair of the tournament's
-- quarter-finals (Server/Tournament.Seats).
FirstMinute.Rival={
	Lion="Sand",Sand="Lion",Legion="GentleFist",GentleFist="Legion",
	Leaf="Flashstep",Flashstep="Leaf",Mirage="Copycat",Copycat="Mirage",
}
-- What a touch player presses (the TouchControls buttons). The first
-- combat's lines are the CM's (Shared/PlayTexts.Coach, 21/11).
local PlayTexts=require(script.Parent.PlayTexts)
FirstMinute.Touch={
	move="Drag on the left of the screen",
	string="Tap ATTACK three times",
	dodge="Hold a direction, tap DODGE",
	signature="Tap the second jutsu button",
}
-- (21/11, DEC-047) the first combat's coach (Server/Coach)
for id,words in PlayTexts.Coach do FirstMinute.Touch[id]=words.touch end
-- (26/12) The button of Client/TouchControls each thing asked is done with: the coach's, a kit's training's.
FirstMinute.Button={strike="Attack",string="Attack",air="Attack",runStrike="Attack",interrupt="Attack",heavy="Heavy",launch="Heavy",airFinish="Heavy",routeDown="Heavy",
	guard="Guard",escape="Dodge",dodge="Dodge",evade="Dodge",substitute="Dodge",routeSide="Dodge",grab="Grab",throwBreak="Grab",tool="Tool",jump="Jump",wall="Jump",chase="Jump",
	lock="Lock",awaken="Awaken",ultimate="Ultimate",sealPage="Seals"}
-- (its name, or the number of a technique; nothing once it is done)
function FirstMinute.asked(tut:any?,slot:number?):(string?,number?)
	if type(tut)~="table" or tut.done then return nil,nil end
	return FirstMinute.Button[tut.id or ""],if tut.id=="signature" then slot else tonumber(string.match(tostring(tut.id),"^jutsu(%d)$"))
end
function FirstMinute.signature(def)
	return def and def.Techniques and def.Techniques[FirstMinute.SignatureSlot]
end
function FirstMinute.rival(fighterId)
	return FirstMinute.Rival[fighterId]
end
return FirstMinute
