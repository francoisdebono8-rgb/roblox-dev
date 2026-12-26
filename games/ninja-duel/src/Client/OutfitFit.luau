-- (18/12, François : « vêtements mal fixés au personnage, pièces rigides, flottantes ou
-- traversant les membres » ; JOUEUR-003 ; his note 05 : « la veste suit les épaules, la
-- ceinture reste en place ») The outfits fitted to the body that wears them.
--
-- A piece is modelled round the standard R15 box of its part (outfit_models.REF). Scaled to
-- an avatar's box (Client/OutfitDress.place) it keeps that box's shape, but a body is not
-- a box: François's torso (bundle 86500008) is broad at the chest and narrow at the waist,
-- the arms are round. Seen 18/12 in the game: the tunic stood off his waist, the skin came
-- through at the chest, the sash floated round the hips, the sleeves stood off as plates.
--
-- Here the body part's own mesh is read (AssetService:CreateEditableMeshAsync) and
-- measured: how far its surface is from its axis at each height and angle (a profile). A
-- piece's vertex at that height and angle is moved by the difference between that surface
-- and the box's surface there: what was 0.05 off the box is 0.05 off the body, its
-- thickness, its folds and what hangs from it (tails, knots) keep their shape. Each piece
-- is built once per body shape (the cache key: the part's mesh and size).
local OutfitFit={profiles={},pieces={},building={},reading={}}
OutfitFit.Y_BINS=14
OutfitFit.A_BINS=24
OutfitFit.MIN_GAP=.035    -- an outer cloth vertex stays this far off the skin
OutfitFit.MAX_PULL=.45
OutfitFit.SHOULDER_OUT=.9   -- how far out of its box an upper arm's cloth may follow the shoulder (fraction of the half width)
-- (MAX_PULL: nor further in than this fraction of its distance to the axis)
-- The parts fitted (the head, the hands and the feet keep the box: their pieces are placed
-- from their ends, Client/OutfitDress.ENDS)
OutfitFit.PARTS={UpperTorso=true,LowerTorso=true,LeftUpperArm=true,RightUpperArm=true,LeftLowerArm=true,RightLowerArm=true,
	LeftUpperLeg=true,RightUpperLeg=true,LeftLowerLeg=true,RightLowerLeg=true}
OutfitFit.enabled=true

local function key(body)
	local okId,mesh=pcall(function() return body.MeshId end)
	if not okId or not mesh or mesh=="" then return nil end
	local s=body.Size
	return string.format("%s|%.2f|%.2f|%.2f",tostring(mesh),s.X,s.Y,s.Z)
end
OutfitFit.key=key

-- The body part's surface as a table r[yBin][aBin] (studs, in the part's space), or nil.
function OutfitFit.profile(body)
	if not (body and body:IsA("MeshPart")) then return nil end
	local k=key(body)
	if not k then return nil end
	-- (seen in the game: the first dress asked every piece at once; they all found the
	-- profile "being read", took it for a failure and kept the box) wait for the reading
	while OutfitFit.reading[k] do task.wait() end
	local have=OutfitFit.profiles[k]
	if have~=nil then return have or nil end
	OutfitFit.reading[k]=true
	local AssetService=game:GetService("AssetService")
	local ok,em
	for try=1,3 do
		ok,em=pcall(function() return AssetService:CreateEditableMeshAsync(Content.fromUri(body.MeshId)) end)
		if ok and em then break end
		task.wait(.5*try)
	end
	OutfitFit.reading[k]=nil
	if not ok or not em then OutfitFit.lastError=tostring(em);OutfitFit.profiles[k]=false;return nil end
	local verts={}
	local lo,hi=Vector3.new(math.huge,math.huge,math.huge),Vector3.new(-math.huge,-math.huge,-math.huge)
	pcall(function()
		for _,v in em:GetVertices() do
			local q=em:GetPosition(v)
			table.insert(verts,q);lo=lo:Min(q);hi=hi:Max(q)
		end
	end)
	pcall(function() em:Destroy() end)
	if #verts<12 then OutfitFit.profiles[k]=false;return nil end
	-- mesh units to the part's studs (a MeshPart's mesh is fitted to its Size)
	local span=hi-lo
	local scale=Vector3.new(body.Size.X/math.max(span.X,1e-4),body.Size.Y/math.max(span.Y,1e-4),body.Size.Z/math.max(span.Z,1e-4))
	local mid=(lo+hi)/2
	local YB,AB=OutfitFit.Y_BINS,OutfitFit.A_BINS
	local r={}
	for i=1,YB do r[i]={} end
	local half=body.Size.Y/2
	for _,q in verts do
		local p=(q-mid)*scale
		local yi=math.clamp(math.floor((p.Y+half)/body.Size.Y*YB)+1,1,YB)
		local a=math.atan2(p.Z,p.X)
		local ai=math.clamp(math.floor((a+math.pi)/(2*math.pi)*AB)+1,1,AB)
		local d=math.sqrt(p.X*p.X+p.Z*p.Z)
		if not r[yi][ai] or d>r[yi][ai] then r[yi][ai]=d end
	end
	-- the empty bins: from their neighbours round the ring, then from the rows above and below
	for i=1,YB do
		for _=1,AB do
			local filled=true
			for j=1,AB do
				if not r[i][j] then
					local a,b=r[i][(j-2)%AB+1],r[i][j%AB+1]
					if a and b then r[i][j]=(a+b)/2 elseif a or b then r[i][j]=a or b else filled=false end
				end
			end
			if filled then break end
		end
	end
	for i=1,YB do
		for j=1,AB do
			if not r[i][j] then
				for d=1,YB do
					local up=r[i-d] and r[i-d][j];local down=r[i+d] and r[i+d][j]
					if up or down then r[i][j]=up or down;break end
				end
			end
			r[i][j]=r[i][j] or math.min(body.Size.X,body.Size.Z)/2
		end
	end
	-- (seen in the game: a raw maximum per bin is noisy, a lone vertex of a shoulder made a
	-- spike in the cloth) the caps take the row next to them, then the profile is smoothed
	-- round each ring and between rows
	if YB>=4 then
		for j=1,AB do r[1][j]=math.max(r[1][j],r[2][j]*.92);r[YB][j]=math.max(r[YB][j],r[YB-1][j]*.92) end
	end
	-- (seen in the game: averaged, the surface fell under the body's real bumps and the skin
	-- came through the cloth in slivers) a closing: the largest of each bin's neighbours first
	-- (no surface under the real one), then the average of those (no spike)
	do
		local nr={}
		for i=1,YB do
			nr[i]={}
			for j=1,AB do
				local m=r[i][j]
				for di=-1,1 do
					local row=r[i+di]
					if row then for dj=-1,1 do m=math.max(m,row[(j+dj-1)%AB+1]) end end
				end
				nr[i][j]=m
			end
		end
		r=nr
	end
	for _=1,1 do
		local nr={}
		for i=1,YB do
			nr[i]={}
			for j=1,AB do
				local sum,w=0,0
				for di=-1,1 do
					local row=r[i+di]
					if row then
						for dj=-1,1 do
							local wt=(if di==0 then 2 else 1)*(if dj==0 then 2 else 1)
							sum+=row[(j+dj-1)%AB+1]*wt;w+=wt
						end
					end
				end
				nr[i][j]=sum/w
			end
		end
		r=nr
	end
	local prof={r=r,size=body.Size}
	OutfitFit.profiles[k]=prof
	return prof
end

-- The body's surface at (y, angle), interpolated (studs from the axis).
function OutfitFit.surface(prof,y,a)
	local YB,AB=OutfitFit.Y_BINS,OutfitFit.A_BINS
	local fy=math.clamp((y+prof.size.Y/2)/prof.size.Y*YB+.5,1,YB)
	local fa=(a+math.pi)/(2*math.pi)*AB+.5
	local y0=math.floor(fy);local y1=math.min(y0+1,YB);local ty=fy-y0
	local a0=math.floor(fa);local ta=fa-a0
	local j0=(a0-1)%AB+1;local j1=a0%AB+1
	local r=prof.r
	local v0=r[y0][j0]*(1-ta)+r[y0][j1]*ta
	local v1=r[y1][j0]*(1-ta)+r[y1][j1]*ta
	return v0*(1-ty)+v1*ty
end

-- The box's surface at an angle (studs from the axis): half extents ax, az.
local function boxSurface(ax,az,a)
	local c,s=math.abs(math.cos(a)),math.abs(math.sin(a))
	local rx=if c>1e-4 then ax/c else math.huge
	local rz=if s>1e-4 then az/s else math.huge
	return math.min(rx,rz)
end

-- A piece of `model` (its pack `spec`, its offset `o` in standard units) fitted on `body`
-- (Ref: the standard box of the part): a MeshPart template and its CFrame offset in the
-- body part's space, cached per body shape; nil when the body cannot be read.
-- (seen in the game, his back: pulled in to the torso's own surface at the shoulders, the
-- jacket opened a gap where his arm's mesh rises over the torso's box) The torso's top keeps
-- the box: the pull inward grows from a quarter of its height down to its waist.
local function inwardAllowed(partName,y,h)
	if partName~="UpperTorso" then return 1 end
	local f=(h/2-y)/h      -- 0 at the top, 1 at the bottom
	return math.clamp((f-.2)/.3,0,1)
end
-- what is worn over the cloth (a belt, a sash, its ties) stays a little further out
OutfitFit.OVER={Belt=.07,Sash=.07,Tie=.04,Band=.015,Trim=.03,Collar=.03}
-- the torso's hem: its lowest HEM_BAND of height drops WAIST_DROP studs, HEM_OUT outward
OutfitFit.HEM_BAND=.15
OutfitFit.WAIST_DROP=.3
OutfitFit.HEM_OUT=.05

-- onlyCached: what is already built, without a wait (nil otherwise)
-- (seen on HIGH COLLAR, 18/12) a collar stands round the neck, above the torso: the body
-- has no surface there to fit it to (the profile's top row is the shoulders, which spread it
-- into a flat ring); it keeps its modelled ring
OutfitFit.KEEP_BOX={Collar=true}
function OutfitFit.piece(spec,o,body,ref,cacheName,onlyCached)
	-- (DESIGN 26/12) a cloth made for the box of the body, of one sheet (Client/Cloth), keeps its folds
	if spec.both then return nil end
	if not OutfitFit.enabled or not OutfitFit.PARTS[body.Name] or OutfitFit.KEEP_BOX[spec.slot or ""] then return nil end
	local bk=key(body)
	if not bk then return nil end
	local id=(cacheName or spec.name or "?").."|"..bk
	local have=OutfitFit.pieces[id]
	if have~=nil then return have or nil end
	if onlyCached then return nil end
	local prof=OutfitFit.profile(body)
	if not prof then return nil end
	local k=Vector3.new(body.Size.X/ref.X,body.Size.Y/ref.Y,body.Size.Z/ref.Z)
	while OutfitFit.building[id] do task.wait() end
	if OutfitFit.pieces[id]~=nil then return OutfitFit.pieces[id] or nil end
	OutfitFit.building[id]=true
	local ax,az=body.Size.X/2,body.Size.Z/2
	local MeshKit=require(script.Parent.MeshKit)
	local ok,part,centre,moved=pcall(MeshKit.buildWarped,spec,function(q)
		local p=Vector3.new((o.X+q.X)*k.X,(o.Y+q.Y)*k.Y,(o.Z+q.Z)*k.Z)
		local d=math.sqrt(p.X*p.X+p.Z*p.Z)
		if d<1e-4 then return p end
		local a=math.atan2(p.Z,p.X)
		local box=boxSurface(ax,az,a)
		-- the move is bounded: a body is not far from its box, a larger gap is a bad reading
		-- (25/12, his avatar: the round shoulder stands well off the arm's box, further than a
		-- quarter of it; held to a quarter, the sleeve's top half stayed under the skin and the
		-- sleeve read as starting at mid-arm) an upper arm's cloth may go out as far as its shoulder
		local outMax=(if body.Name:find("UpperArm") then OutfitFit.SHOULDER_OUT else .25)*math.min(ax,az)
		local delta=math.clamp(OutfitFit.surface(prof,p.Y,a)-box,-.4*math.min(ax,az),outMax)
		if delta<0 then delta*=inwardAllowed(body.Name,p.Y,body.Size.Y) end
		delta+=OutfitFit.OVER[spec.slot or ""] or 0
		-- (25/12, his avatar in THE AVENGER: the round shoulder came out over an open sleeve) a
		-- sleeve's shoulder dome stands above the arm's top: the body has no ring there, the dome
		-- keeps its shape, scaled as a whole to the widest of the arm's top rows, plus the gap
		if body.Name:find("UpperArm") and p.Y>body.Size.Y/2 then
			local h=body.Size.Y
			local wide=math.max(OutfitFit.surface(prof,h/2,a),OutfitFit.surface(prof,h/2-h/OutfitFit.Y_BINS,a),OutfitFit.surface(prof,h/2-2*h/OutfitFit.Y_BINS,a))
			local f=math.max(1,(wide+OutfitFit.MIN_GAP)/box)
			return Vector3.new(p.X*f,p.Y+math.max(0,wide-box)*.6,p.Z*f)
		end
		-- a vertex on or off the box keeps its distance from the surface
		local nd=math.max(d+delta,d*(1-OutfitFit.MAX_PULL))
		-- and none goes under the skin (the cloth's inner face may touch it)
		local skin=OutfitFit.surface(prof,p.Y,a)
		if d>=box-.06 and nd<skin+OutfitFit.MIN_GAP then nd=skin+OutfitFit.MIN_GAP end
		local f=nd/d
		-- (seen in a duel, his back bent forward: the waist joint opened a skin band between
		-- the torso's cloth and the hips') the torso's lowest cloth hangs over the hips like a
		-- real hem, a little outside their cloth
		local y=p.Y
		if body.Name=="UpperTorso" then
			local h=body.Size.Y
			local t=math.clamp((-h/2+OutfitFit.HEM_BAND*h-p.Y)/(OutfitFit.HEM_BAND*h),0,1)
			if t>0 then
				y-=OutfitFit.WAIST_DROP*t
				f=(nd+OutfitFit.HEM_OUT*t)/d
			end
		end
		return Vector3.new(p.X*f,y,p.Z*f)
	end)
	OutfitFit.building[id]=nil
	if not ok or not part then OutfitFit.pieces[id]=false;return nil end
	local made={part=part,offset=CFrame.new(centre),pos=moved}
	OutfitFit.pieces[id]=made
	return made
end

return OutfitFit
