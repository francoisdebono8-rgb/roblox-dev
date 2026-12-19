-- (19/12, CM, pilot « WATCH THE WALL », docs/reports/cm-pilote-ruelle-2026-12-18)
-- Server command bar, Studio Play, common place. One take of the pilot: the
-- written scene (Server/DevSceneFilm through NDDev) and the scene's clock for
-- NDCM_PILOT_WALL_CAM. Order: arm the camera (client), video_capture start,
-- this, wait 11 s, workspace NDRec nil, video_capture stop, then
-- {"args":["sceneFilmResult"]} (stalls must be 0; ThroughWall about 5.5).
-- The final cut (v5) came from take PILOT_14 (scene 0 = video about 1.1 s).
local H=game:GetService("HttpService")
local TAKE=15 -- the take's number (NDTake); change it each take
workspace:SetAttribute("NDRec","PILOT_"..TAKE)
workspace:SetAttribute("NDDevResult","ready")
local spec={street="BackAlley",avatar={kit="Leaf",at={0,0,-6.5}},foe={kit="Legion",at={0,0,3}},
	koAtEnd=true,koAt=4.7,koHold=5,take=300+TAKE,
	beats={
		{t=0.1,who="foe",act="say",line="You're in my way.",hold=2.1},
		{t=1.7,who="foe",act="CloneRasengan"},
		{t=2.6,who="foe",act="light"},             -- the Rasengan released: he charges
		{t=2.62,who="avatar",act="AfterImage"},     -- 0.02 s after, or the blow lands
		{t=4.75,who="avatar",act="DynamicEntry",toward={0,0,-1}}, -- K.O. into the -z wall (with foe at z +3; at +5 it misses the wall)
		{t=5.6,who="avatar",act="walk",toward={0,0,1},hold=0.45}, -- he steps back out of the dust
		{t=7.1,who="avatar",act="say",line="Not anymore.",hold=2.4},
	}}
workspace:SetAttribute("NDDev",H:JSONEncode({args={"sceneFilm",spec}}))
local t=os.clock()
while os.clock()-t<6 do
	local r=workspace:GetAttribute("NDDevResult")
	if r and r~="ready" and r~="" then
		local ok,d=pcall(H.JSONDecode,H,r)
		if ok and d.startedAt then
			local t0=d.startedAt+(d.startsIn or 0.6)
			workspace:SetAttribute("NDCamT0",t0); workspace:SetAttribute("NDSceneT0",t0)
		end
		return r
	end
	task.wait(0.05)
end
return "no answer"
