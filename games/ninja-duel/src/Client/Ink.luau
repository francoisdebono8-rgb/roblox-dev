--!native
--!optimize 2
-- (DESIGN 26/12, V4 validated by François) Everything drawn of the interface: the « Lame » letters,
-- the icons, the stroke (the one red), the Porte. Drawn by tools/design/atelier_v5/ink_export.py
-- into Client/InkData; one picture in memory, tinted where it is used. Nothing uploaded.
--   Ink.ready()                          builds the picture (yields; ask in the background, ahead)
--   Ink.word(parent,cap,color,props)     a line in Lame, `cap` px a capital: {gui,set(text),width}
--   Ink.icon(parent,key,size,color,p)    an icon on its grid of 24
--   Ink.shape(parent,key,color,props)    "trait" (the button), "ligne" (the cursor), "porte", "bulle", "mark"
--   Ink.picture(name)                    a colour picture as Content: his faces, the drawings on linen
--   Ink.art(name) / Ink.draw(parent,name,color,props)
--                                        the drawings of the menu and the village (Client/InkArt): a
--                                        wash, a stroke, a drawing, the painted village
--   Ink.sign(parent,key,size,color,p)    a pictogram of the menu, the village, the duel
-- The words that are read (prices, states) are in Inter: Ink.FONT.
local AssetService=game:GetService("AssetService")
local Encoding=game:GetService("EncodingService")
local Data=require(script.Parent.InkData)
local I={}
I.C={night=Color3.fromHex("#141A30"),ivory=Color3.fromHex("#F3EAD8"),blue=Color3.fromHex("#4A66B8"),far=Color3.fromHex("#6F8BD2"),haze=Color3.fromHex("#C9D3F0"),porcelain=Color3.fromHex("#F7F7F5"),ink=Color3.fromHex("#17181C"),red=Color3.fromHex("#E84B3C"),indigo=Color3.fromHex("#2E427E"),wood=Color3.fromHex("#6E4028"),soft=Color3.fromHex("#3A332D"),pale=Color3.fromHex("#E6EAF6"),linen=Color3.fromHex("#EEE4CE")}
local function inter(w) return Font.new("rbxassetid://12187365364",w) end
I.FONT={body=inter(Enum.FontWeight.Medium),strong=inter(Enum.FontWeight.Bold),half=inter(Enum.FontWeight.SemiBold)}
-- (DEV 27/12) (pure) How long a line is in one of those, in parts of its size: what a label measures is true a frame after it
-- is written; this is known before. A sign that is not in the table counts as a wide one.
local widths:any={}
function I.wide(t:string,weight:string?):number
	local kind=weight or "body"
	local w=widths[kind]
	if not w then
		w={};widths[kind]=w
		local data=require(script.Parent.InkWidths)[kind]
		for i=1,#data//4 do w[31+i]=(tonumber(string.sub(data,i*4-3,i*4))::number)/1000 end
	end
	local n=0
	for _,c in utf8.codes(t) do n+=w[c] or .72 end
	return n
end

local function unpacked(d) return Encoding:DecompressBuffer(Encoding:Base64Decode(buffer.fromstring(d)),Enum.CompressionAlgorithm.Zstd) end
-- A picture made in memory, frozen into plain content, its editable freed. (26/12, read in Studio: « Failed
-- to create EditableMesh … memory budget » : every live EditableImage takes from the budget the village's
-- meshes are built with; ours, kept alive, were 45 MB of it.) Kept alive only where it cannot be frozen.
local function frozen(im)
	local ok,result,content=pcall(function() return AssetService:CreateDataModelContentAsync(Content.fromObject(im)) end)
	if ok and result==Enum.CreateContentResult.Success and content then
		pcall(function() im:Destroy() end)
		I.baked=(I.baked or 0)+1
		return content
	end
	I.live=(I.live or 0)+1
	return Content.fromObject(im)
end
-- (31/12) Roblox gives these a small room of their own, by device (« nil when the device-specific budget is spent »), and the
-- village's meshes and the clothes ask for it at the same moment: on a phone, a page opened then kept a hole where its picture
-- or its words were. A refusal passes (Client/MeshKit): a few pictures at a time, a refused one asked for again. Only a refusal
-- for want of room waits: where pictures cannot be made at all, it says so at once (Client/PageKit.draws).
I.SLOTS=4
I.RETRY={.3,.8,1.6,3}
local busy=0
local function printed(w:number,h:number,px:buffer)
	while busy>=I.SLOTS do task.wait() end
	busy+=1
	local ok,made=pcall(function()
		local im
		for i=0,#I.RETRY do
			local good,got=pcall(function() return AssetService:CreateEditableImage({Size=Vector2.new(w,h)}) end)
			if good and got then im=got;break end
			local why=string.lower(tostring(got))
			if not good and not string.find(why,"budget",1,true) and not string.find(why,"memory",1,true) then error(got,0) end
			I.refused=(I.refused or 0)+1
			if I.RETRY[i+1] then task.wait(I.RETRY[i+1]) end
		end
		if not im then error("no room for a picture of "..w.." x "..h,0) end
		im:WritePixelsBuffer(Vector2.zero,im.Size,px)
		return frozen(im)
	end)
	busy-=1
	if not ok then error(made,0) end
	return made
end
local sheet,building
function I.ready()
	if sheet then return true end
	if building then while building do task.wait() end;return sheet~=nil end
	building=true
	local ok,err=pcall(function()
		local w,h=Data.size[1],Data.size[2]
		local a=unpacked(Data.d)
		local px=buffer.create(w*h*4)
		buffer.fill(px,0,255)
		for y=0,h-1 do
			local at=y*w
			for x=at,at+w-1 do buffer.writeu8(px,x*4+3,buffer.readu8(a,x)) end
			if y%256==255 then task.wait() end
		end
		sheet=printed(w,h,px)
	end)
	if not ok then warn("[Ink] ",err) end
	building=nil
	return ok
end
local function cut(parent,key,color,props)
	local r=Data.at[key]
	local g=Instance.new("ImageLabel")
	g.Name=key;g.BackgroundTransparency=1;g.BorderSizePixel=0;g.ImageColor3=color or I.C.ink
	if r then g.ImageRectOffset=Vector2.new(r[1],r[2]);g.ImageRectSize=Vector2.new(r[3],r[4]) end
	if sheet then g.ImageContent=sheet else task.spawn(function() if I.ready() and sheet then g.ImageContent=sheet end end) end
	for k,v in props or {} do (g::any)[k]=v end
	g.Parent=parent
	return g
end
I.shape=cut
function I.icon(parent,key,size,color,props)
	local g=cut(parent,if Data.at["i_"..key] then "i_"..key else "i_"..key,color,props)
	g.Size=UDim2.fromOffset(size,size)
	return g
end
-- The cut capitals are the plain alphabet's: a long vowel or an accent gives its letter, « Ryō » RYO.
local plain:{[number]:string}={[0x100]="A",[0x101]="A",[0x112]="E",[0x113]="E",[0x12A]="I",[0x12B]="I",[0x14C]="O",[0x14D]="O",[0x16A]="U",[0x16B]="U",[0xFF]="Y",[0x2019]="'"}
for i=1,32 do local c=string.sub("AAAAAA_CEEEEIIII_NOOOOO_OUUUUY__",i,i);if c~="_" then plain[0xBF+i]=c;plain[0xDF+i]=c end end
-- (pure) A player's own name as it can be cut: its capitals, a space for what parts two words (« Mimi_Lune »); nil when one of
-- its letters is of another alphabet, or there is none: it is written in Inter then, never in question marks.
function I.spell(text:string):string?
	if not utf8.len(text) then return nil end
	local out={}
	for _,code in utf8.codes(text) do
		local c=plain[code] or (if code>=97 and code<=122 then string.char(code-32) elseif code<128 then string.char(code) else nil)
		if not c then return nil end
		table.insert(out,if string.find(c,"^[%w!%?'%-%.,]$") then c else " ")
	end
	local s=string.gsub(string.gsub(string.gsub(table.concat(out),"%s+"," "),"^ ","")," $","")
	return if s~="" then s else nil
end
-- (pure) Where each letter of a line goes: {letter, x} in heights of a capital, and the line's width.
function I.line(text,at,kern)
	local out,x,before={},0,nil
	for _,code in utf8.codes(text) do
		local c=plain[code] or (if code>=97 and code<=122 then string.char(code-32) elseif code<128 then string.char(code) else "?")
		if c==" " then x+=.243;before=nil;continue end
		local r=at["g"..c]
		if r then
			if before then x+=kern[before..c] or 0 end
			table.insert(out,{"g"..c,x});x+=r[7]+.039;before=c
		end
	end
	return out,math.max(0,x-.039)
end
-- The line is cut by one blow, its lower half slides (« La coupe »): each letter is two pieces.
local SLOPE,CUT,GAP,SHIFT=-.26,.57,.030,.055
-- `cut` (DEV 26/12, the verdict at the end of a fight): a wider blow, {gap=,shift=} in heights of a capital.
function I.word(parent,cap,color,props,cut_)
	local f=Instance.new("Frame");f.Name="Lame";f.BackgroundTransparency=1;f.Size=UDim2.fromOffset(10,cap)
	for k,v in props or {} do (f::any)[k]=v end
	f.Parent=parent
	local w={gui=f,width=0,text=nil,cap=cap,color=color}
	function w.set(text,blow)
		if w.text==text then return end
		w.text=text;f:ClearAllChildren()
		local list,wide=I.line(text,Data.at,Data.kern)
		w.width=wide*cap;f.Size=UDim2.fromOffset(w.width,cap)
		local k=cap/Data.cap
		for _,e in list do
			local r=Data.at[e[1]]
			local x,y=(e[2]+r[5])*cap,r[6]*cap
			if blow==false then
				cut(f,e[1],w.color,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(r[3]*k,r[4]*k),ZIndex=f.ZIndex})
			else
				-- the blade crosses this letter here (in the picture's own pixels)
				local mid=(e[2]+r[7]/2-wide/2)/math.max(wide,2)*SLOPE+CUT
				local at=math.clamp(math.floor((mid-r[6])*Data.cap+.5),6,r[4]-6)
				local g=math.max(1,math.floor((cut_ and cut_.gap or GAP)*Data.cap/2))
				local a=cut(f,e[1],w.color,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(r[3]*k,(at-g)*k),ZIndex=f.ZIndex});a.ImageRectSize=Vector2.new(r[3],at-g)
				local b=cut(f,e[1],w.color,{Position=UDim2.fromOffset(x+(cut_ and cut_.shift or SHIFT)*cap,y+(at+g)*k),Size=UDim2.fromOffset(r[3]*k,(r[4]-at-g)*k),ZIndex=f.ZIndex});b.ImageRectOffset=Vector2.new(r[1],r[2]+at+g);b.ImageRectSize=Vector2.new(r[3],r[4]-at-g)
			end
		end
	end
	return w
end
-- A line in Inter.
function I.text(parent,words,size,weight,color,props)
	local t=Instance.new("TextLabel")
	t.BackgroundTransparency=1;t.Text=words or "";t.TextSize=size;t.FontFace=I.FONT[weight or "body"];t.TextColor3=color or I.C.ink
	t.TextXAlignment=Enum.TextXAlignment.Left;t.TextYAlignment=Enum.TextYAlignment.Center;t.AutomaticSize=Enum.AutomaticSize.X;t.Size=UDim2.fromOffset(0,math.ceil(size*1.35))
	for k,v in props or {} do (t::any)[k]=v end
	t.Parent=parent
	return t
end
local pictures={}
-- A room's picture (Client/InkRoom): the light at full size, the colour at a quarter; each value was
-- kept as what differs from its neighbours on the left and above. (pure: the undoing)
function I.undo(b,from,w,h)
	for y=0,h-1 do
		local at=from+y*w
		for x=0,w-1 do
			local l=if x>0 then buffer.readu8(b,at+x-1) else 0
			local u=if y>0 then buffer.readu8(b,at+x-w) else 0
			buffer.writeu8(b,at+x,(buffer.readu8(b,at+x)+(l+u)//2)%256)
		end
	end
end
local function room(name)
	local p=require(script.Parent.InkRoom)[name]
	if not p then return nil end
	local n,q=p[1],p[1]//4
	local s=unpacked(p[2])
	I.undo(s,0,n,n);task.wait();I.undo(s,n*n,q,q);I.undo(s,n*n+q*q,q,q);task.wait()
	local px=buffer.create(n*n*4)
	local cr,cb=n*n,n*n+q*q
	for y=0,n-1 do
		-- the colour between four of its points
		local v=math.clamp((y+.5)/4-.5,0,q-1.001);local v0=v//1;local fv=v-v0
		for x=0,n-1 do
			local u=math.clamp((x+.5)/4-.5,0,q-1.001);local u0=u//1;local fu=u-u0
			local i=v0*q+u0
			local a,b,c,d=(1-fu)*(1-fv),fu*(1-fv),(1-fu)*fv,fu*fv
			local r=a*buffer.readu8(s,cr+i)+b*buffer.readu8(s,cr+i+1)+c*buffer.readu8(s,cr+i+q)+d*buffer.readu8(s,cr+i+q+1)-128
			local e=a*buffer.readu8(s,cb+i)+b*buffer.readu8(s,cb+i+1)+c*buffer.readu8(s,cb+i+q)+d*buffer.readu8(s,cb+i+q+1)-128
			local l=buffer.readu8(s,y*n+x)*2
			buffer.writeu32(px,(y*n+x)*4,bit32.bor(math.clamp(l+1.403*r,0,255)//1,bit32.lshift(math.clamp(l-.714*r-.344*e,0,255)//1,8),bit32.lshift(math.clamp(l+1.773*e,0,255)//1,16),0xFF000000))
		end
		if y%128==127 then task.wait() end
	end
	return printed(n,n,px)
end
function I.picture(name)
	while pictures[name]==false do task.wait() end
	if pictures[name] then return pictures[name] end
	pictures[name]=false
	if string.sub(name,1,5)=="room_" then
		local ok,made=pcall(room,name)
		if not ok then warn("[Ink] ",name,made) end
		pictures[name]=ok and made or nil
		return pictures[name]
	end
	local ok,err=pcall(function()
		-- (the auras on linen are their own module: only their rail opens it)
		local p=(if string.sub(name,1,4)=="Aura" then require(script.Parent.InkAura) elseif string.sub(name,1,5)=="Flare" then require(script.Parent.InkFlare) else require(script.Parent.InkPictures))[name]
		if not p then return end
		local w,h,n=p[1],p[2],p[1]*p[2]
		local s=unpacked(p[3])
		local px=buffer.create(n*4)
		for i=0,n-1 do
			local a,b=buffer.readu8(s,i),buffer.readu8(s,n+i)
			buffer.writeu32(px,i*4,bit32.bor(bit32.band(a,15)*17,bit32.lshift(bit32.rshift(a,4)*17,8),bit32.lshift(bit32.band(b,15)*17,16),bit32.lshift(bit32.rshift(b,4)*17,24)))
		end
		pictures[name]=printed(w,h,px)
	end)
	if not ok then warn("[Ink] ",name,err) end
	if pictures[name]==false then pictures[name]=nil end
	return pictures[name]
end
-- ------------------------------------------------------------------ the drawings (Client/InkArt)
local arts={}
-- (pure) A mask's point: `v` of its `levels`, as an alpha.
function I.level(v,levels) return math.floor(v*255/(levels-1)+.5) end
-- (`name` with « # » after it, DEV 26/12: the shape alone, to be tinted: what is not his yet)
local function unfold(name)
	local shape=string.sub(name,-1)=="#"
	if shape then name=string.sub(name,1,-2) end
	local Art=require(script.Parent.InkArt)
	-- (the techniques' drawings are a pack of their own, opened by the page that shows them)
	if not Art.at[name] and string.sub(name,1,5)=="tech_" then Art=require(script.Parent.InkTech) end
	-- (DEV 26/12) the life's brush stroke, the one drawing the duel's screen adds (Client/FightHud)
	if not Art.at[name] and string.sub(name,1,5)=="duel_" then Art=require(script.Parent.InkDuel) end
	local a=Art.at[name]
	if not a then return nil end
	local w,h,n=a[2],a[3],a[2]*a[3]
	local s=unpacked(Art.data(name))
	local px=buffer.create(n*4)
	if a[1]=="m" then
		local of={}
		for v=0,15 do of[v]=bit32.bor(0xFFFFFF,bit32.lshift(math.min(255,I.level(v,a[4])),24)) end
		for i=0,n-1 do
			local b=buffer.readu8(s,i//2)
			buffer.writeu32(px,i*4,of[if i%2==0 then bit32.band(b,15) else bit32.rshift(b,4)])
			if i%200000==199999 then task.wait() end
		end
	else
		local k=a[4]
		local of={}
		for v=0,k-1 do of[v]=buffer.readu32(s,v*4);if shape then of[v]=bit32.bor(of[v],0xFFFFFF) end end
		for i=0,n-1 do
			buffer.writeu32(px,i*4,of[buffer.readu8(s,k*4+i)])
			if i%200000==199999 then task.wait() end
		end
	end
	return printed(w,h,px)
end
-- (DEV 27/12) The halftone at the head of the pages of night, by the DESIGN's own rule (tools/design/atelier_v6/screens8.py,
-- `nightpage`): staggered rows, each dot larger towards the right and the top. A picture of dots cannot be stretched: it is
-- worked out here, for a computer and for a phone. {columns, rows, points of the picture for one of the mock-up's, its page}
I.BANDS={band={96,14,.5,1600},band_small={51,8,1,844}}
I.BANDED={17,.86,5.4,8} -- the step between two, between two rows (parts of it), the largest, the air around them
-- (pure) {x, y, radius} of each, in the mock-up's points.
function I.dotted(columns:number,rows:number):{{number}}
	local q=I.BANDED
	local out={}
	for j=0,rows-1 do for i=0,columns-1 do
		local r=q[3]*(1-j/rows)*(.25+.75*i/columns)
		if r>.7 then table.insert(out,{i*q[1]+(j%2)*q[1]/2,j*q[1]*q[2],r}) end
	end end
	return out
end
-- (pure) How large the picture is, in the mock-up's points; its corner is `q[4]` up and left of the page's.
function I.banded(name:string):(number,number)
	local b,q=I.BANDS[name],I.BANDED
	return b[1]*q[1]+2*q[4],b[2]*q[1]*q[2]+q[4]
end
local function band(name)
	local b,q=I.BANDS[name],I.BANDED
	local wide,tall=I.banded(name)
	local k=b[3]
	local w,h=math.ceil(wide*k),math.ceil(tall*k)
	local px=buffer.create(w*h*4)
	for _,d in I.dotted(b[1],b[2]) do
		local x,y,r=(d[1]+q[4])*k,(d[2]+q[4])*k,d[3]*k
		for yy=math.max(0,(y-r-1)//1),math.min(h-1,(y+r+1)//1) do
			for xx=math.max(0,(x-r-1)//1),math.min(w-1,(x+r+1)//1) do
				local dx,dy=xx+.5-x,yy+.5-y
				local a=math.clamp(r+.5-math.sqrt(dx*dx+dy*dy),0,1)
				if a>0 then buffer.writeu32(px,(yy*w+xx)*4,bit32.bor(0xFFFFFF,bit32.lshift((a*255)//1,24))) end
			end
		end
	end
	return printed(w,h,px)
end
-- (DEV 27/12) A stroke along a way, worked out here too: the way is the page's own, no picture is stretched along it. The DESIGN's
-- flat brush (tools/design/v4/lang.py, `stroke`): heavy where it goes up, lighter where it goes level.
--   I.brushed(name,{w,h,k,way={Vector2…},thick,a,b})   w, h: its picture, in the mock-up's points; k: how many points of the
--                                                     picture for one of them; a, b: how it lands, how it leaves (parts of `thick`)
I.STROKES={}
function I.brushed(name:string,q) I.STROKES[name]=q end
-- (pure) {x, y, radius} along the way, one every `gap` of the mock-up's points: a curve through all its points.
function I.along(q,gap:number):{{number}}
	local at,n=q.way,#q.way
	local fine={}
	for i=1,n-1 do
		local a,b,c,d=at[i-1] or at[1]*2-at[2],at[i],at[i+1],at[i+2] or at[n]*2-at[n-1]
		for s=0,23 do
			local t=s/24
			table.insert(fine,(b*2+(c-a)*t+(a*2-b*5+c*4-d)*(t*t)+(b*3-a-c*3+d)*(t*t*t))*.5)
		end
	end
	table.insert(fine,at[n])
	local from,long={0},0
	for i=2,#fine do long+=(fine[i]-fine[i-1]).Magnitude;from[i]=long end
	local out,i={},1
	for s=0,long,gap do
		while i<#fine-1 and from[i+1]<s do i+=1 end
		local step=fine[i+1]-fine[i]
		local far=math.max(step.Magnitude,1e-6)
		local p=fine[i]+step*math.clamp((s-from[i])/far,0,1)
		local level=math.abs(step.X/far*.990+step.Y/far*.139)
		table.insert(out,{p.X,p.Y,q.thick/2*(q.a+(q.b-q.a)*(s/long)^1.35)*(1.05-.40*level)})
	end
	return out
end
-- (pure) The picture's size.
function I.strokeSize(q):(number,number) return math.ceil(q.w*q.k),math.ceil(q.h*q.k) end
local function stroke(name)
	local q=I.STROKES[name]
	local k=q.k
	local w,h=I.strokeSize(q)
	local seen=buffer.create(w*h)
	for i,d in I.along(q,.6/k) do
		local x,y,r=d[1]*k,d[2]*k,d[3]*k
		for yy=math.max(0,(y-r-1)//1),math.min(h-1,(y+r+1)//1) do
			for xx=math.max(0,(x-r-1)//1),math.min(w-1,(x+r+1)//1) do
				local dx,dy=xx+.5-x,yy+.5-y
				local a=(math.clamp(r+.5-math.sqrt(dx*dx+dy*dy),0,1)*255)//1
				local at=yy*w+xx
				if a>buffer.readu8(seen,at) then buffer.writeu8(seen,at,a) end
			end
		end
		if i%400==0 then task.wait() end
	end
	local px=buffer.create(w*h*4)
	for i=0,w*h-1 do buffer.writeu32(px,i*4,bit32.bor(0xFFFFFF,bit32.lshift(buffer.readu8(seen,i),24))) end
	return printed(w,h,px)
end
-- (it yields the first time; nil when it cannot be made)
function I.art(name)
	while arts[name]==false do task.wait() end
	if arts[name] then return arts[name] end
	arts[name]=false
	local ok,made=pcall(if I.BANDS[name] then band elseif I.STROKES[name] then stroke else unfold,name)
	if not ok then warn("[Ink] ",name,made) end
	arts[name]=ok and made or nil
	return arts[name]
end
-- A drawing on the screen at once; its picture comes when it is made.
function I.draw(parent,name,color,props)
	local g=Instance.new("ImageLabel")
	g.Name=name;g.BackgroundTransparency=1;g.BorderSizePixel=0;g.ImageColor3=color or Color3.new(1,1,1)
	for k,v in props or {} do (g::any)[k]=v end
	g.Parent=parent
	I.show(g,name)
	return g
end
-- That halftone on a ground of `wide` px, at the page's scale: held by the right edge, where its dots are the largest.
function I.band(g,phone:boolean,u:number,wide:number)
	local name=if phone then "band_small" else "band"
	local w,h=I.banded(name)
	local a=I.BANDED[4]
	if g:GetAttribute("Art")~=name then I.show(g,name) end
	g.Size=UDim2.fromOffset(w*u,h*u);g.Position=UDim2.fromOffset(wide-(I.BANDS[name][4]+a)*u,-a*u)
end
function I.show(g,name)
	g:SetAttribute("Art",name)
	local now=arts[name]
	if now then g.ImageContent=now;return end
	task.spawn(function() local c=I.art(name);if c and g:GetAttribute("Art")==name then g.ImageContent=c end end)
end
function I.sign(parent,key,size,color,props)
	local S=require(script.Parent.InkArt).signs
	local at=S[key] or S.pin
	local g=I.draw(parent,"signs",color or I.C.ivory,props)
	g.Name=key;g.Size=UDim2.fromOffset(size,size)
	g.ImageRectOffset=Vector2.new(at[1],at[2]);g.ImageRectSize=Vector2.new(S.cell,S.cell)
	return g
end
return I
