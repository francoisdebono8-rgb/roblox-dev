-- CM 20/12 21 h 15, « COPY THAT » v8 (take FIGHT_2): the scene, for the server
-- command bar of the work place in Play (DevSceneFilm through NDDev). François:
-- « montre-le plus large, la vidéo doit réellement faire 12 s ; ils se battent
-- un peu au début, j'envoie ma boule de feu, il la copie puis l'esquive, me la
-- renvoie, je me la prends, quand je me relève je lui lance direct le fil
-- enflammé ». The wire is thrown while Kakashi is beyond his eye's reach
-- (Server/Copy.REACH, 36 studs): no copy of it, no red beam over the wire.
-- Takes: restart Play each time; client side, NinjaLookDepth off and
-- settings().Rendering.QualityLevel = Level12 keep Studio at 60 i/s.
-- Use: workspace NDDev = {"args":["sceneFilm", _G.NDFightSpec(2)]}
_G.NDFightSpec = function(n, T)
	T = T or {}
	local F = T.fire0 or 3.4 -- the avatar's Great Fireball
	local wire = F + 2.42 -- he gets up from the copy's hit and throws at once
	local fire = wire + (T.fireAfter or 0.85)
	return {
		street = "Legion", intro = false, gap = T.gap or 13, take = 600 + n,
		avatar = { kit = "Lion", nodes = { "LearnWireTrap" } }, foe = { kit = "Copycat" },
		koAt = fire - 0.2, koHold = 4.5,
		beats = {
			{ t = 0.7, who = "avatar", act = "run", toward = "foe", hold = 0.4 },
			{ t = 1.0, who = "foe", act = "guard" },
			{ t = 1.15, who = "avatar", act = "light" },
			{ t = 1.4, who = "avatar", act = "light" },
			{ t = 1.55, who = "foe", act = "unguard" },
			{ t = 1.58, who = "avatar", act = "guard" },
			{ t = 1.65, who = "foe", act = "light" },
			{ t = 2.05, who = "avatar", act = "guard" },
			{ t = 2.25, who = "foe", act = "heavy" },
			{ t = 2.7, who = "avatar", act = "unguard" },
			{ t = 2.95, who = "avatar", act = "dash", toward = "away" },
			{ t = F, who = "avatar", act = "FireBloom" },
			{ t = F + 0.15, who = "foe", act = "dash", toward = "left" },
			{ t = F + 1.0, who = "foe", act = "WaterDragon" },
			{ t = F + 1.05, who = "foe", act = "say", line = "Thanks for the jutsu.", hold = 1.4 },
			{ t = wire - 0.02, who = "foe", act = "run", toward = "foe", hold = 0.6 },
			{ t = wire, who = "avatar", act = "WireTrap" },
			{ t = fire, who = "avatar", act = "PhoenixFlower" },
			{ t = fire + (T.lineAfter or 2.2), who = "avatar", act = "say", line = "Copy that.", hold = 3.2 },
		},
	}
end
return "NDFightSpec ready"
