--!strict
-- (DEV 27/12) Where a line of the village's goes when a page is there, or the card of a duel's end (Client/Say): where nothing is
-- read and nothing is pressed. It had one place, at the foot on the left: that is where every page has « Back » and its second
-- word, and a duel's end what he won.
--   Place.busy(home,own)      what is read or pressed on the screen now, but for `own` (names of ScreenGuis): {x,y,w,h}, px
--   Place.find(size,view,…)   (pure) the first place that touches none of it; when there is none, the one that touches the least
-- Asked once for each line, and again when the page turns. Presentation only.
local P={}
export type Box={x:number,y:number,w:number,h:number}
P.WALL=.55 -- a button larger than that share of the screen, both ways, is a page's own ground: nothing is read on it
P.CLEAR=4  -- (px of the mock-ups) left between the line and what is beside it

function P.touches(a:Box,b:Box):boolean return a.x<b.x+b.w and b.x<a.x+a.w and a.y<b.y+b.h and b.y<a.y+a.h end
-- `size`: the line's words, its sign and what it offers; `u`: its scale; `bar`: where Roblox's own buttons end, at the top.
-- On a computer: the top, beside those buttons, which is where the village says things too; then the foot; then between. On a
-- phone the top is the page's title: the foot first. In each, from the left.
function P.find(size:Vector2,view:Vector2,u:number,bar:number,phone:boolean,busy:{Box}):(Vector2,number)
	local gap=P.CLEAR*u
	local w,h=size.X+gap*2,size.Y+gap*2
	local top,foot={},{}
	for y=6,72,6 do table.insert(top,y*u) end
	for y=8,200,8 do table.insert(foot,view.Y-h-y*u) end
	local middle={}
	for y=view.Y*.2,view.Y*.7,14*u do table.insert(middle,y) end
	local best,least=Vector2.new(16*u,view.Y-h-8*u),math.huge
	for _,rows in if phone then {foot,top,middle} else {top,foot,middle} do
		for _,y in rows do
			if y<4 or y+h>view.Y-2 then continue end
			for x=if y<60 then bar+14*u else 16*u,view.X-w-12,24*u do
				local at:Box={x=x,y=y,w=w,h=h}
				local n=0
				for _,b in busy do if P.touches(at,b) then n+=1;if n>=least then break end end end
				if n<least then best,least=Vector2.new(x+gap,y+gap),n;if n==0 then return best,0 end end
			end
		end
	end
	return best,least
end

local TEXT={TextLabel=true,TextButton=true,TextBox=true}
local PRESS={TextButton=true,ImageButton=true,TextBox=true}
-- The words are measured, not their boxes; what a list hides is not there.
function P.busy(home:any,own:{[string]:boolean},glass:any):{Box}
	local out:{Box}={}
	local from,view=glass.AbsolutePosition,glass.AbsoluteSize
	local function add(x:number,y:number,w:number,h:number,clip:Box?)
		local right,low=x+w,y+h
		if clip then x,y,right,low=math.max(x,clip.x),math.max(y,clip.y),math.min(right,clip.x+clip.w),math.min(low,clip.y+clip.h) end
		x,y,right,low=math.max(x,0),math.max(y,0),math.min(right,view.X),math.min(low,view.Y)
		if right-x>1 and low-y>1 then table.insert(out,{x=x,y=y,w=right-x,h=low-y}) end
	end
	local function go(o:any,clip:Box?)
		for _,c in o:GetChildren() do
			if not c:IsA("GuiObject") or not c.Visible then continue end
			local class=c.ClassName
			local p,z=c.AbsolutePosition-from,c.AbsoluteSize
			if TEXT[class] and c.Text~="" and c.TextTransparency<.8 then
				local t=c.TextBounds
				local side,down=c.TextXAlignment.Name,c.TextYAlignment.Name
				local x=if side=="Left" then p.X elseif side=="Right" then p.X+z.X-t.X else p.X+(z.X-t.X)/2
				local y=if down=="Top" then p.Y elseif down=="Bottom" then p.Y+z.Y-t.Y else p.Y+(z.Y-t.Y)/2
				add(x,y,t.X,t.Y,clip)
			end
			if PRESS[class] and not (z.X>view.X*P.WALL and z.Y>view.Y*P.WALL) then add(p.X,p.Y,z.X,z.Y,clip) end
			local inside=clip
			if c.ClipsDescendants then
				local x,y=math.max(p.X,if clip then clip.x else -math.huge),math.max(p.Y,if clip then clip.y else -math.huge)
				local right=math.min(p.X+z.X,if clip then clip.x+clip.w else math.huge)
				local low=math.min(p.Y+z.Y,if clip then clip.y+clip.h else math.huge)
				if right<=x or low<=y then continue end
				inside={x=x,y=y,w=right-x,h=low-y}
			end
			go(c,inside)
		end
	end
	for _,g in home:GetChildren() do if g:IsA("ScreenGui") and g.Enabled and not own[g.Name] then go(g,nil) end end
	return out
end
return P
