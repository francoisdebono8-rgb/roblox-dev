-- (19/12, CM, series « YOUR AVATAR CAN DO THIS », docs/reports/cm-serie-avatar-2026-12-19)
-- Server command bar, Studio Play, common place. One take of one clip of the
-- series: its written scene (Server/DevSceneFilm through NDDev) and its shot
-- list for NDCM_SHOTS (workspace NDShots). Order: run NDCM_SHOTS on the client
-- once; per take: video_capture start, set CLIP and TAKE here and run it,
-- wait for the scene (about 10 s), workspace NDRec nil, video_capture stop,
-- then {"args":["sceneFilmResult"]} (stalls 0; the K.O. where planned).
-- The keys shown in the edit come from Shared/Controls and the kits
-- (Fighters, SealJutsu, ChakraMoves), drawn by tools/marketing/video/
-- series_edit.py: Legion 3 (pad R1 + ○) = Multi Shadow Clone; Clone Ambush =
-- the signs 1 then 2 (C + 1 > 2, pad L2 + R1 + □ > △); Copycat's chakra dash
-- (Z + Q, pad L2 + ○) = Headhunter; Doton Headhunter = 2 then 3; Lion 2 (pad
-- R1 + △) = Chidori; the substitution is Q (pad ○) while hit or bound.
-- The last line's lens looks at the head + 1.9 so the bubble sits under the
-- edit's call to play.
local CLIP = "floor" -- "floor" | "sand" | "find"
local TAKE = 1
local HS = game:GetService("HttpService")

local CLIPS = {
	-- 1. « WATCH THE FLOOR »: Neji sees everything... except the floor. The
	-- avatar with Naruto's kit; the exam hall. From DevSceneFilm's NejiGround
	-- (crowd out, Kaiten, the clone from the floor kicks him up), every beat
	-- 0.5 s later for Neji's line.
	floor = {
		spec = { street = "Hall", avatar = { kit = "Legion" }, foe = { kit = "GentleFist" }, gap = 10,
			koAt = 3.4, koHold = 5.4,
			beats = {
				{ t = 0.1, who = "foe", act = "say", line = "I see everything.", hold = 1.9 },
				{ t = 0.2, who = "foe", act = "ByakuganSight" },
				{ t = 1.4, who = "avatar", act = "MassShadowClone" }, -- keys 3 / R1 + ○
				{ t = 2.16, who = "foe", act = "Rotation" },
				{ t = 2.5, who = "avatar", act = "CloneAmbush" }, -- keys C + 1 / L2 + R1 + □
				{ t = 6.3, who = "avatar", act = "say", line = "Except the floor.", hold = 2.6 },
			} },
		shots = {
			{ name = "S1_line", from = 0, to = 1.4, kind = "front", who = "foe", d = 10.9, off = 4.2, h = -0.4, lh = 1.2, fov = 64 },
			{ name = "S2_crowd", from = 1.4, to = 2.12, kind = "two", side = 0, d = 15, h = 4.5, lh = 0, fov = 62, lock = true },
			{ name = "S3_kaiten", from = 2.12, to = 2.5, kind = "front", who = "foe", d = 13, off = 3, h = 1.5, lh = -0.5, fov = 66, lock = true },
			{ name = "S4_floor", from = 2.5, to = 3.7, kind = "front", who = "foe", d = 9, off = 3, h = -2.4, lh = 0.5, fov = 70, lock = true },
			{ name = "S5_fly", from = 3.7, to = 6.2, kind = "two", side = 0, d = 16, h = 2.5, lh = 1.5, fov = 64, rate = 5 },
			{ name = "S6_line", from = 6.2, to = 9.2, kind = "front", who = "avatar", d = 10.9, off = 3.6, h = -0.4, lh = 1.9, fov = 64, rate = 4 },
		},
	},
	-- 2. « WATCH THE SAND »: Gaara's Sand Coffin binds the avatar; Q: a log is
	-- left in the sand; the avatar's Chidori (Sasuke's kit) answers. The
	-- market street. To try first: the swap out of the coffin (BOUND • Q TO
	-- ESCAPE is the game's own cue) and the Chidori against Gaara's sand.
	sand = {
		spec = { street = "MarketLane", avatar = { kit = "Lion" }, foe = { kit = "Sand" }, gap = 10,
			koAtEnd = true, koAt = 3.15, koHold = 5,
			beats = {
				{ t = 0.1, who = "foe", act = "say", line = "You can't run.", hold = 1.8 },
				{ t = 1.2, who = "foe", act = "SandCoffin" },
				{ t = 1.75, who = "avatar", act = "substitute" }, -- keys Q / ○ (while bound)
				{ t = 2.4, who = "avatar", act = "Chidori" }, -- keys 2 / R1 + △
				{ t = 3.1, who = "avatar", act = "light" }, -- the Chidori released
				{ t = 5.0, who = "avatar", act = "say", line = "Didn't need to.", hold = 2.6 },
			} },
		shots = {
			{ name = "S1_line", from = 0, to = 1.2, kind = "front", who = "foe", d = 10.9, off = -4.2, h = -0.4, lh = 1.2, fov = 64 },
			{ name = "S2_wave", from = 1.2, to = 1.75, kind = "two", side = 0, d = 14, h = 2, lh = -0.5, fov = 62, lock = true },
			{ name = "S3_log", from = 1.75, to = 2.4, kind = "front", who = "avatar", d = 7, off = 2.5, h = -0.6, lh = -0.6, fov = 58, lock = true },
			{ name = "S4_chidori", from = 2.4, to = 3.1, kind = "front", who = "avatar", d = 6, off = 2.2, h = -0.6, lh = -0.4, fov = 55, rate = 6 },
			{ name = "S5_thrust", from = 3.1, to = 4.9, kind = "two", side = 0, d = 12, h = 1.5, lh = 0.5, fov = 60, rate = 7 },
			{ name = "S6_line", from = 4.9, to = 8.0, kind = "front", who = "avatar", d = 10.9, off = 3.6, h = -0.4, lh = 1.9, fov = 64, rate = 4 },
		},
	},
	-- 3. « FIND HIM »: Sasuke's Great Fireball hits an empty place; the avatar
	-- (Kakashi's kit) went under the ground, comes out behind him, and the
	-- earth hand holds his feet. The training ground. From DevSceneFilm's
	-- Bells, every beat 0.7 s later for Sasuke's line.
	find = {
		spec = { street = "Training", avatar = { kit = "Copycat" }, foe = { kit = "Lion" }, gap = 9,
			koAtEnd = false, tail = 3,
			beats = {
				{ t = 0.1, who = "foe", act = "say", line = "Too slow.", hold = 1.3 },
				{ t = 1.1, who = "foe", act = "FireBloom" },
				{ t = 1.3, who = "avatar", act = "Headhunter" }, -- keys Z + Q / L2 + ○
				{ t = 1.8, who = "avatar", act = "EarthHeadhunter" }, -- keys C + 2 / L2 + R1 + △
				{ t = 3.0, who = "avatar", act = "say", line = "Too slow.", hold = 2.4 },
			} },
		shots = {
			{ name = "S1_both", from = 0, to = 1.1, kind = "two", side = 0, d = 13, h = 0.5, lh = 1.6, fov = 64 },
			{ name = "S2_gone", from = 1.1, to = 1.75, kind = "two", side = 0, d = 14, h = 1.5, lh = 0, fov = 62, lock = true },
			{ name = "S3_behind", from = 1.75, to = 3.0, kind = "front", who = "foe", d = 8, off = 2, h = -1.5, lh = -0.8, fov = 62, rate = 5 },
			{ name = "S4_line", from = 3.0, to = 6.0, kind = "front", who = "avatar", d = 10.9, off = 3.6, h = -0.4, lh = 1.9, fov = 64, rate = 4 },
		},
	},
}

local clip = CLIPS[CLIP]
assert(clip, "CLIP: floor, sand or find")
clip.spec.take = 400 + TAKE
workspace:SetAttribute("NDShots", HS:JSONEncode(clip.shots))
workspace:SetAttribute("NDRec", string.upper(CLIP) .. "_" .. TAKE)
workspace:SetAttribute("NDDevResult", "ready")
workspace:SetAttribute("NDDev", HS:JSONEncode({ args = { "sceneFilm", clip.spec } }))
local t = os.clock()
while os.clock() - t < 6 do
	local r = workspace:GetAttribute("NDDevResult")
	if r and r ~= "ready" and r ~= "" then
		local ok, d = pcall(HS.JSONDecode, HS, r)
		if ok and d.startedAt then
			local t0 = d.startedAt + (d.startsIn or 0.6)
			workspace:SetAttribute("NDCamT0", t0)
			workspace:SetAttribute("NDSceneT0", t0)
		end
		return r
	end
	task.wait(0.05)
end
return "no answer"
