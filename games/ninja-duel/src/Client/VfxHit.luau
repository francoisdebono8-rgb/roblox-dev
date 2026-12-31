--!strict
-- VfxHit : coups qui touchent, style « animé moderne » (06/11/2026).
--
-- Choix de François (14 h 05) : le modèle est l'animé moderne de Roblox
-- (Jujutsu Shenanigans, The Strongest Battlegrounds). Un impact se lit en
-- mouvement : la cible flashe, un éclair rond, une sphère de traits
-- de vent qui tourne, un cône de souffle qui traverse la cible dans le sens
-- du coup, des étincelles projetées vers l'arrière, et au sol un anneau de
-- poussière et un cratère de dalles. Pas d'étoile, pas de Neon uni.
-- L'arrêt sur image et la secousse restent dans Feedback / Camera.
-- Formes : VfxMesh (modèle Blender 131130332204867). Présentation seule.

local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local VfxMesh = require(script.Parent.VfxMesh)
local Kit = require(script.Parent.VfxKit)
local K = VfxMesh._k

local VfxHit = {}

-- (31/12, DEV) Le coup ne dépend plus d'un envoi. Dans Studio (23/12, 31/12)
-- Roblox ne servait pas quatre de ces images, et l'ancien rendu restait :
-- l'étoile et les traits blancs que François a refusés le 06/11.
--  - les deux bandes que portent les formes sont dans le jeu (Client/VfxAtlas,
--    les mêmes images) ; l'image envoyée ne sert que si Roblox refuse les nôtres ;
--  - l'éclair et les étincelles prennent la lueur ronde de Roblox, toujours là
--    (étirée le long de sa course, une lueur est un trait effilé) ;
--  - la fumée garde son image, sinon celle de Roblox.
local GLOW = "rbxasset://textures/particles/forcefield_glow_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local TEX = {
	streak = "rbxassetid://114052840081545",
	glow = GLOW,
	ringband = "rbxassetid://103142974880636",
	spark = GLOW,
	smoke = "rbxassetid://74803998450943",
}
local BAND: { [string]: string } = { streak = "windband", ringband = "groundband" }
local WHITE = Color3.new(1, 1, 1)
-- Coup sans chakra : blanc chaud ; avec chakra, la couleur de la nature.
VfxHit.NeutralTint = Color3.fromRGB(255, 200, 130)

-- -------------------------------------------------------------- particules
local pool: { [string]: ParticleEmitter } = {}

local function emitter(key: string, build: (ParticleEmitter) -> ()): ParticleEmitter
	local pe = pool[key]
	if pe and pe.Parent then
		return pe
	end
	local att = Instance.new("Attachment")
	att.Name = "VfxHit"
	att.Parent = Workspace.Terrain
	local n = Instance.new("ParticleEmitter")
	n.Enabled = false
	n.LightInfluence = 0
	build(n)
	n.Parent = att
	pool[key] = n
	return n
end

local function fireAt(pe: ParticleEmitter, cf: CFrame, count: number)
	local att = pe.Parent :: Attachment
	att.WorldCFrame = cf
	-- (31/12) « Calm screen » : moins de particules, comme les autres effets
	do local ndCount=math.max(1,math.floor(count*(Kit.amount or 1)+.5));pe:Emit(ndCount);pcall(pe.SetAttribute,pe,"NDEmitCount",ndCount);pcall(pe.SetAttribute,pe,"NDEmit",os.clock()) end
end

-- Repère dont l'axe +Y suit la direction du coup (les émetteurs tirent vers « Top »).
local function along(at: Vector3, dir: Vector3): CFrame
	return CFrame.lookAt(at, at + dir) * CFrame.Angles(-math.pi / 2, 0, 0)
end

local function glow(at: Vector3, tint: Color3, s: number)
	local key = string.format("glow|%.2f|%s", s, tostring(tint))
	local pe = emitter(key, function(e)
		e.Texture = TEX.glow
		e.Lifetime = NumberRange.new(0.09)
		e.Speed = NumberRange.new(0)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 4.2 * s), NumberSequenceKeypoint.new(0.4, 5.6 * s), NumberSequenceKeypoint.new(1, 6 * s) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.15), NumberSequenceKeypoint.new(1, 1) })
		e.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(1, tint) })
		e.LightEmission = 1
		e.ZOffset = 2
	end)
	fireAt(pe, CFrame.new(at), 1)
end

local function sparks(at: Vector3, dir: Vector3, tint: Color3, s: number, count: number)
	local key = string.format("spark|%.2f|%s", s, tostring(tint))
	local pe = emitter(key, function(e)
		e.Texture = TEX.spark
		e.Lifetime = NumberRange.new(0.12, 0.22)
		e.Speed = NumberRange.new(55 * s, 85 * s)
		e.Drag = 9
		e.SpreadAngle = Vector2.new(32, 32)
		e.Orientation = Enum.ParticleOrientation.VelocityParallel
		e.Squash = NumberSequence.new(1.6)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2 * s), NumberSequenceKeypoint.new(0.5, 0.95 * s), NumberSequenceKeypoint.new(1, 0) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0), NumberSequenceKeypoint.new(1, 1) })
		e.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, WHITE), ColorSequenceKeypoint.new(1, tint) })
		e.LightEmission = 1
		e.ZOffset = 1.5
	end)
	fireAt(pe, along(at, dir), count)
end

local function dust(ground: Vector3, dir: Vector3, groundColor: Color3, s: number, count: number)
	local c = groundColor:Lerp(WHITE, 0.3)
	local key = string.format("dust|%.2f|%s", s, tostring(c))
	local pe = emitter(key, function(e)
		if VfxHit.missing and VfxHit.missing[TEX.smoke] then
			e.Texture = SMOKE
		else
			e.Texture = TEX.smoke
			e.FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4
			e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
		end
		e.Lifetime = NumberRange.new(0.5, 0.75)
		e.Speed = NumberRange.new(9 * s, 15 * s)
		e.Drag = 4
		e.SpreadAngle = Vector2.new(35, 35)
		e.Acceleration = Vector3.new(0, 3, 0)
		e.Rotation = NumberRange.new(0, 360)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2 * s, 0.5 * s), NumberSequenceKeypoint.new(0.4, 3.6 * s, 0.8 * s), NumberSequenceKeypoint.new(1, 4.2 * s, 0.8 * s) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.75, 0), NumberSequenceKeypoint.new(1, 0.6) })
		e.Color = ColorSequence.new(c)
		e.ZOffset = -1
	end)
	-- vers l'arrière de la cible, à ras du sol
	local flat = Vector3.new(dir.X, 0, dir.Z)
	local d = if flat.Magnitude > 0.05 then flat.Unit else Vector3.new(1, 0, 0)
	fireAt(pe, along(ground + Vector3.new(0, 0.6, 0), (d + Vector3.new(0, 0.35, 0)).Unit), count)
end

-- -------------------------------------------------------------- formes
-- L'image d'une forme : la nôtre, sinon celle envoyée si Roblox la sert. Sans
-- aucune des deux, la forme serait une boule unie : elle ne se montre pas.
local function dress(p: MeshPart, name: string): boolean
	if Kit.has(BAND[name]) then
		p.TextureContent = Kit.content(BAND[name])
		return true
	end
	local id = (TEX :: { [string]: string })[name]
	if VfxHit.missing and VfxHit.missing[id] then
		p:Destroy()
		return false
	end
	p.TextureID = id
	return true
end

local function shockSphere(at: Vector3, dir: Vector3, tint: Color3, s: number, life: number)
	local p = K.spawn("ND_ShockSphere")
	if not p or not dress(p, "streak") then
		return
	end
	p.Material = Enum.Material.Neon
	p.Color = WHITE:Lerp(tint, 0.25)
	p.Transparency = 0.02
	local cf = along(at, dir)
	p.Size = Vector3.one * 1.2 * s
	p.CFrame = cf
	K.play(p, TweenInfo.new(life, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = Vector3.one * 7 * s, CFrame = cf * CFrame.Angles(0, math.rad(150), 0) })
	K.play(p, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 })
	K.expire(p, life + 0.05)
end

local function windCone(at: Vector3, dir: Vector3, tint: Color3, s: number, life: number)
	local p = K.spawn("ND_WindCone")
	if not p or not dress(p, "streak") then
		return
	end
	p.Material = Enum.Material.Neon
	p.Color = WHITE:Lerp(tint, 0.15)
	p.Transparency = 0.02
	local cf = along(at - dir * 0.4, dir)
	local function place(diameter: number, length: number): (Vector3, CFrame)
		return Vector3.new(diameter, length, diameter), cf * CFrame.new(0, length / 2, 0)
	end
	local s0, c0 = place(1.4 * s, 1 * s)
	p.Size = s0
	p.CFrame = c0
	local s1, c1 = place(5.5 * s, 10 * s)
	K.play(p, TweenInfo.new(life, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = s1, CFrame = c1 * CFrame.Angles(0, math.rad(200), 0) })
	K.play(p, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 })
	K.expire(p, life + 0.05)
end

local function groundRing(ground: Vector3, groundColor: Color3, s: number, life: number)
	-- (23/11) sans sa texture l'anneau serait une bague unie : la poussière suffit
	local p = K.spawn("ND_RingFlat")
	if not p or not dress(p, "ringband") then
		return
	end
	p.Material = Enum.Material.Neon
	p.Color = groundColor:Lerp(WHITE, 0.55)
	p.Transparency = 0.15
	local cf = CFrame.new(ground + Vector3.new(0, 0.08, 0)) * CFrame.Angles(0, math.random() * 6.28, 0)
	p.Size = Vector3.new(2 * s, 0.01, 2 * s)
	p.CFrame = cf
	K.play(p, TweenInfo.new(life, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = Vector3.new(13 * s, 0.01, 13 * s), CFrame = cf * CFrame.Angles(0, 0.6, 0) })
	K.play(p, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 })
	K.expire(p, life + 0.05)
end

-- La cible flashe à la couleur du coup. (31/12) Par le même geste que les autres
-- coups (Kit.tint) : tout blanc, « le perso touché devient un fantôme » (CM, 14/11).
function VfxHit.flash(model: Instance?, tint: Color3)
	Kit.tint(model, tint, 0.1, 0.3)
end

-- Lumière d'impact : éclaire les deux corps une fraction de seconde.
local function light(at: Vector3, tint: Color3, s: number)
	local a = Instance.new("Attachment")
	a.WorldPosition = at
	a.Parent = Workspace.Terrain
	local l = Instance.new("PointLight")
	l.Color = WHITE:Lerp(tint, 0.5)
	l.Brightness = 5 * s
	l.Range = 12 * s
	l.Shadows = false
	l.Parent = a
	TweenService:Create(l, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 }):Play()
	task.delay(0.2, function()
		a:Destroy()
	end)
end

export type HitOpts = { dir: Vector3?, tint: Color3?, victim: Instance?, ignore: { Instance }? }

local WEIGHT: { [string]: { s: number, sparks: number, cone: boolean, ground: boolean, crater: boolean } } = {
	light = { s = 0.55, sparks = 4, cone = false, ground = false, crater = false },
	medium = { s = 0.78, sparks = 7, cone = true, ground = false, crater = false },
	heavy = { s = 1, sparks = 10, cone = true, ground = true, crater = false },
	slam = { s = 1.1, sparks = 12, cone = true, ground = true, crater = true },
	ko = { s = 1.35, sparks = 14, cone = true, ground = true, crater = true },
}

-- Interrupteur général : false garde l'ancien rendu partout (une ligne à
-- changer si l'image n'en veut pas).
VfxHit.WANTED = true
-- (23/11, DEV, à l'intégration) Éteint jusqu'à ce que ses formes et ses images
-- soient là (VfxHit.check, au démarrage) : un coup sans elles serait une boule unie.
VfxHit.enabled = false
VfxHit.TEX = TEX
VfxHit.checked = nil :: string?
VfxHit.missing = nil :: { [string]: boolean }?
-- Le coup lui-même : sans ces deux formes, pas de rendu « animé moderne ». Les
-- autres (anneau, dalles, éclats) se sautent une à une.
VfxHit.CORE = { "ND_ShockSphere", "ND_WindCone" }
function VfxHit.check(provider: ContentProvider?)
	local cp = provider or game:GetService("ContentProvider")
	-- ce qui vient encore de Roblox : la fumée, et les bandes si les nôtres sont refusées
	local list = { TEX.smoke }
	for name, band in BAND do
		if not Kit.has(band) then
			table.insert(list, (TEX :: { [string]: string })[name])
		end
	end
	table.sort(list)
	local failed: { string } = {}
	local ok = pcall(function()
		cp:PreloadAsync(list, function(id, status)
			if status ~= Enum.AssetFetchStatus.Success then
				table.insert(failed, id)
			end
		end)
	end)
	if not ok then
		failed = list
	elseif #failed > 0 then
		-- une seconde fois pour celles que Roblox est encore en train de générer
		task.wait(3)
		local still: { string } = {}
		pcall(function()
			cp:PreloadAsync(failed, function(id, status)
				if status ~= Enum.AssetFetchStatus.Success then
					table.insert(still, id)
				end
			end)
		end)
		failed = still
	end
	VfxHit.missing = {}
	for _, id in failed do
		VfxHit.missing[id] = true
	end
	-- les formes (VfxMesh) : chargées au démarrage, attendues 8 s au plus
	local function shaped(): boolean
		for _, name in VfxHit.CORE do
			if not VfxMesh.built[name] then
				return false
			end
		end
		return true
	end
	local want, have = 0, 0
	for _ in VfxMesh.MESH do
		want += 1
	end
	local t0 = os.clock()
	repeat
		have = 0
		for _ in VfxMesh.built do
			have += 1
		end
		if have >= want then
			break
		end
		task.wait(0.25)
	until os.clock() - t0 > 8
	local worn = Kit.has(BAND.streak) or not VfxHit.missing[TEX.streak]
	VfxHit.enabled = VfxHit.WANTED and worn and shaped()
	VfxHit.checked = if VfxHit.enabled
		then "ok"
		else string.format("off: %d images not served (%s), %d/%d shapes", #failed, table.concat(failed, " "), have, want)
	if VfxHit.WANTED and not VfxHit.enabled then
		warn("[VfxHit] coups « animé moderne » éteints, l'ancien rendu reste : " .. VfxHit.checked)
	end
	return VfxHit.enabled
end
-- Styles de contact du serveur (Combat:pushImpact) repris par ce module, et leur poids.
-- La garde (block / parry) garde son propre rendu.
VfxHit.STYLE = { light = "light", air = "light", flow = "light", launcher = "medium", finisher = "heavy", slam = "slam" } :: { [string]: string }
function VfxHit.handles(style: string?): boolean
	return VfxHit.enabled and style ~= nil and VfxHit.STYLE[style] ~= nil
end

function VfxHit.hit(weight: string, at: Vector3, opts: HitOpts?)
	local w = WEIGHT[weight] or WEIGHT.medium
	local o: HitOpts = opts or {}
	local tint = o.tint or VfxHit.NeutralTint
	local dir = o.dir or Vector3.new(1, 0, 0)
	dir = if dir.Magnitude > 0.01 then dir.Unit else Vector3.new(1, 0, 0)
	local s = w.s
	VfxHit.flash(o.victim, tint)
	glow(at, tint, s)
	light(at, tint, s)
	sparks(at, dir, tint, s, w.sparks)
	shockSphere(at, dir, tint, s, 0.16 + 0.08 * s)
	if w.cone then
		windCone(at, dir, tint, s, 0.2 + 0.08 * s)
	end
	if w.ground then
		local ground, groundColor = K.groundBelow(at, o.ignore)
		if (at - ground).Magnitude < 9 then
			groundRing(ground, groundColor, s, 0.34)
			dust(ground, dir, groundColor, s, if weight == "ko" then 5 else 3)
			if w.crater then
				VfxMesh.crater(ground, groundColor, 2.6 * s, if weight == "ko" then 9 else 6, 2.2 * s, if weight == "ko" then 7 else 4)
				VfxMesh.chunks(ground, groundColor, if weight == "ko" then 7 else 4, 0.6 * s, 30 * s)
			end
		end
	end
end

function VfxHit.freeze(on: boolean)
	for _, pe in pool do
		pe.TimeScale = if on then 0 else 1
	end
	VfxMesh.freeze(on)
end

function VfxHit.clear()
	for _, pe in pool do
		pe:Clear()
	end
	VfxMesh.clear()
end

return VfxHit
