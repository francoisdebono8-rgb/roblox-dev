-- CM capture helper (18/12). LOCAL STUDIO SERVER ONLY, never ship in game.
-- Run in the SERVER command bar (or execute_luau Server) of the common place in Play, after
-- NDCM_SCENEFILM_CAM.client.luau and after starting the OBS recording (Studio in front, mouse parked).
-- Starts the DEV's sceneFilm and gives the client camera its clock (workspace.NDCamT0).
-- The full event list of the take, for the edit: {"args":["sceneFilmResult"]} through NDDev
-- (events[].since = seconds from NDCamT0; on 18/12 the rush showed the camera's cuts 1.05-1.17 s later than
-- scene time, measured from the first cut at 5.4).
local PRESET="LeeWeights" -- LeeWeights | NejiGround | Bells
local TAKE=1
local H=game:GetService("HttpService")
workspace:SetAttribute("NDDevResult","ready")
workspace:SetAttribute("NDDev",H:JSONEncode({args={"sceneFilm",{preset=PRESET,avatar={look="default"},take=TAKE}}}))
local t=os.clock()
while os.clock()-t<6 do
	local r=workspace:GetAttribute("NDDevResult")
	if r and r~="ready" and r~="" then
		local ok,d=pcall(H.JSONDecode,H,r)
		if ok and d.startedAt then
			workspace:SetAttribute("NDCamT0",d.startedAt+(d.startsIn or 0.6))
			print("[NDCM] take",TAKE,PRESET,"startedAt",d.startedAt)
		else
			warn("[NDCM] sceneFilm refused: "..tostring(r))
		end
		return
	end
	task.wait(0.05)
end
warn("[NDCM] no answer from sceneFilm (NDDev)")
