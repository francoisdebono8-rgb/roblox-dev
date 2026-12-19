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
		-- (19/12, 14 h 18, the pilot's stats at 47 min: 88,4 % swiped, the worst
		-- entry of the channel; the best ever, 41 %, opened on a clone wave) The
		-- clip opens on its strongest image: the ten clones popping round Neji.
		-- The edit starts at scene 0.45, when the first clones appear.
		spec = { street = "Hall", avatar = { kit = "Legion" }, foe = { kit = "GentleFist" }, gap = 10,
			koAt = 2.9, koHold = 6.5, -- (FLOOR_18) the duel ended at 8.0, before the call to play's end
			beats = {
				{ t = 0.1, who = "avatar", act = "MassShadowClone" }, -- keys 3 / R1 + ○ (in the description: frame 0 holds the hook)
				-- (FLOOR_10) Byakugan later than 0.5: the clones reached Neji before his
				-- Rotation and stayed in every later shot; his line shows from S1 on
				{ t = 0.5, who = "foe", act = "ByakuganSight" },
				-- (FLOOR_11) his line at 1.0, on his shot: at 0.6 the empty top of his
				-- bubble showed over the avatar's shot
				{ t = 0.85, who = "foe", act = "say", line = "I see everything.", hold = 0.95 }, -- (FLOOR_16) gone before his Rotation's dome hides it (from 1.8)
				{ t = 1.6, who = "foe", act = "Rotation" },
				{ t = 1.95, who = "avatar", act = "CloneAmbush" }, -- keys C + 1 > 2 / L2 + R1 + □ > △
				{ t = 5.95, who = "avatar", act = "say", line = "Except the floor.", hold = 1.3 }, -- (v2) gone before the call to play takes its place
			} },
		shots = {
			-- the avatar from the front, high enough to see the clones pop round him
			-- (19/12 16 h 59, François: « au début on voit pas bien nos personnages ») the
			-- avatar from the front, over the clones' heads (at h 1.2 one popped in the lens)
			{ name = "S0_avatar", from = 0, to = 0.85, kind = "front", who = "avatar", d = 8, off = 3, h = 5, lh = -2, fov = 62, lock = true }, -- d 8: at 9.5 the lens stood by Neji, his arm in the corner
			-- (FLOOR_5/6) Neji from the front, high: the clones run under the lens
			{ name = "S1_neji", from = 0.85, to = 2.4, kind = "front", who = "foe", d = 11, off = 3, h = 6, lh = 0.5, fov = 66, lock = true },
			-- (FLOOR_11) from 2.4: his Rotation spins on to about 2.3 and showed his back
			{ name = "S3_floor", from = 2.4, to = 3.3, kind = "anchor", eye = { -5, 2.5, 0 }, look = { 0, 5.4, 5.5 }, fov = 70 }, -- (FLOOR_14) off the clone's path: at { -3, 2.2, -4 } it rose by the lens
			-- (FLOOR_3) a fixed lens low on Neji's side looking up: he goes 16 studs up
			-- at line 8 and lands at 12 (the two-shot lost him over the frame)
			{ name = "S4_fly", from = 3.3, to = 5.9, kind = "anchor", eye = { -15, 2, 7 }, look = { 0, 9.5, 9 }, fov = 74 },
			-- (François: « le cadrage des bulles est à retravailler ») the line from the
			-- ground behind Neji K.O. (he lands near line 12): Neji in the foreground,
			-- the avatar facing us with his bubble
			{ name = "S5_line", from = 5.9, to = 9.3, kind = "anchor", eye = { 2.5, 1.6, 24 }, look = { 0, 5.2, -5 }, fov = 26, fov2 = 21.5 }, -- (v6) a slow push-in: his idle alone read as a freeze under the call to play
		},
		-- (19/12) the base Genin tunic's sleeves (UpperArm_Cloth/Trim) stand out like
		-- fins over the arms (sent to the ANIMATEUR): the avatar wears the top
		-- François chose in Konoha, the sleeveless one
		outfit = { top = "TopSleeveless", bottom = "BottomPantsDark", feet = "FeetSandals", headband = "HeadbandBlue" },
	},
	-- 2. « WATCH THE SAND »: Gaara's Sand Coffin binds the avatar; Q: a log is
	-- left in the sand; the avatar's Chidori (Sasuke's kit) answers. The
	-- market street. (19/12 evening, the stats: on every Short most viewers
	-- leave at 0:02, so the clip opens with the sand already on its way and
	-- the log is seen before 2 s: every beat 1.1 s earlier than the first
	-- plan, Gaara's opening line dropped, the two-shot first so both fighters
	-- are seen from image 0.) To check in Studio before the takes: the swap
	-- out of the coffin (BOUND • Q TO ESCAPE is the game's own cue) and the
	-- Chidori against Gaara's sand.
	sand = {
		spec = { street = "MarketLane", avatar = { kit = "Lion" }, foe = { kit = "Sand" }, gap = 10,
			koAtEnd = true, koAt = 2.05, koHold = 5,
			beats = {
				{ t = 0.1, who = "foe", act = "SandCoffin" },
				{ t = 0.65, who = "avatar", act = "substitute" }, -- keys Q / ○ (while bound)
				{ t = 1.3, who = "avatar", act = "Chidori" }, -- keys 2 / R1 + △
				{ t = 2.0, who = "avatar", act = "light" }, -- the Chidori released
				{ t = 3.9, who = "avatar", act = "say", line = "Wrong guy.", hold = 1.3 }, -- gone before the end card (as FLOOR v2)
			} },
		shots = {
			{ name = "S1_wave", from = 0, to = 0.65, kind = "two", side = 0, d = 14, h = 2, lh = -0.5, fov = 62, lock = true },
			{ name = "S2_log", from = 0.65, to = 1.3, kind = "front", who = "avatar", d = 7, off = 2.5, h = -0.6, lh = -0.6, fov = 58, lock = true },
			{ name = "S3_chidori", from = 1.3, to = 2.0, kind = "front", who = "avatar", d = 6, off = 2.2, h = -0.6, lh = -0.4, fov = 55, rate = 6 },
			{ name = "S4_thrust", from = 2.0, to = 3.8, kind = "two", side = 0, d = 12, h = 1.5, lh = 0.5, fov = 60, rate = 7 },
			{ name = "S5_line", from = 3.8, to = 7.3, kind = "front", who = "avatar", d = 10.9, off = 3.6, h = -0.4, lh = 1.9, fov = 64, rate = 4 },
		},
		-- the same outfit as clip 1: the series' face stays the same from clip to clip
		outfit = { top = "TopSleeveless", bottom = "BottomPantsDark", feet = "FeetSandals", headband = "HeadbandBlue" },
	},
	-- 3. « WATCH HIS FEET » (was « FIND HIM »: the « find the real Naruto » hook
	-- kept 16.9 % of viewers, « watch Kakashi's eye » 27.4 %): Sasuke's Great
	-- Fireball hits an empty place; the avatar (Kakashi's kit) went under the
	-- ground and the earth hand pulls Sasuke in up to the neck. The training
	-- ground. From DevSceneFilm's Bells, every beat 0.3 s later (1 s earlier
	-- than the first plan): the fire on image 0, the hand before 2 s.
	find = {
		spec = { street = "Training", avatar = { kit = "Copycat" }, foe = { kit = "Lion" }, gap = 9,
			koAtEnd = false, tail = 3.5,
			beats = {
				{ t = 0.1, who = "foe", act = "FireBloom" },
				{ t = 0.3, who = "avatar", act = "Headhunter" }, -- keys Z + Q / L2 + ○
				{ t = 0.8, who = "avatar", act = "EarthHeadhunter" }, -- keys C + 2 / L2 + R1 + △
				{ t = 2.0, who = "avatar", act = "say", line = "Too slow.", hold = 1.3 },
			} },
		shots = {
			{ name = "S1_fire", from = 0, to = 0.75, kind = "two", side = 0, d = 14, h = 1.5, lh = 0, fov = 62, lock = true },
			{ name = "S2_feet", from = 0.75, to = 2.0, kind = "front", who = "foe", d = 8, off = 2, h = -1.5, lh = -0.8, fov = 62, rate = 5 },
			{ name = "S3_line", from = 2.0, to = 5.4, kind = "front", who = "avatar", d = 10.9, off = 3.6, h = -0.4, lh = 1.9, fov = 64, rate = 4 },
		},
		outfit = { top = "TopSleeveless", bottom = "BottomPantsDark", feet = "FeetSandals", headband = "HeadbandBlue" },
	},
}

local clip = CLIPS[CLIP]
assert(clip, "CLIP: floor, sand or find")
clip.spec.take = 400 + TAKE
workspace:SetAttribute("NDShots", HS:JSONEncode(clip.shots))
workspace:SetAttribute("NDRec", string.upper(CLIP) .. "_" .. TAKE)
workspace:SetAttribute("NDDevResult", "ready")
workspace:SetAttribute("NDDev", HS:JSONEncode({ args = { "sceneFilm", clip.spec } }))
if clip.outfit then
	-- the duel body comes with the base outfit (Progression off in Studio): his own,
	-- as soon as the body stands, before the first beat (the clones copy it)
	task.spawn(function()
		local Outfit = require(game.ServerScriptService.NinjaDuelServer.Outfit)
		local want = table.concat(Outfit.items(clip.outfit), ",")
		local t1 = os.clock()
		while os.clock() - t1 < 3 do -- the body may be the last take's, then a new one
			local nd = workspace:FindFirstChild("NinjaDuels")
			local pf = nd and nd:FindFirstChild("PlayerFighter", true)
			local worn = pf and pf:FindFirstChild("NinjaOutfit")
			if pf and not (worn and worn:GetAttribute("NinjaOutfit") == want) then Outfit.wear(pf, clip.outfit) end
			task.wait()
		end
	end)
end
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
