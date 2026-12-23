--!strict
-- (23/12, seen in Studio and written in Roblox's own forum: « UITextSizeConstraints
-- will apply after a UIScale ») A text that fits its box (TextScaled) has a largest
-- size, and Roblox reads it in the screen's pixels, after the page's own scale. On a
-- wide screen, where a page is drawn larger, its names and titles stayed at their
-- small size beside words that had grown; in a small window they filled their box,
-- each name its own size, one over a face (« THE PERFECT BROTHER » in the shop).
-- Here that largest size follows the page, never under what is read at a glance.
-- The smallest size stays what it is: a floor for the eye.
local Fit={}
Fit.READ=13 -- px

-- (pure) The largest size of a text in a page drawn at `scale`.
function Fit.cap(most:number,scale:number):number
	return math.max(most*scale,math.min(most,Fit.READ))
end
-- The UIScales over a piece of the interface, up to `root`.
function Fit.scalesOver(piece:any,root:any):{any}
	local out={}
	local p=piece.Parent
	while p and p~=root do
		local u=p:FindFirstChildOfClass("UIScale")
		if u then table.insert(out,u) end
		p=p.Parent
	end
	return out
end
function Fit.product(scales:{any}):number
	local s=1
	for _,u in scales do s*=u.Scale end
	return s
end

-- Every text of the interface, now and as pages are drawn.
function Fit.start()
	local root=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	local known:{[any]:{most:number,scales:{any}}}={}
	local under:{[any]:{[any]:boolean}}={}
	local function apply(limit)
		local it=known[limit]
		if not it then return end
		local size=Fit.cap(it.most,Fit.product(it.scales))
		if math.abs(limit.MaxTextSize-size)>.25 then limit.MaxTextSize=size end
	end
	local function learn(limit)
		local it=known[limit]
		if not it then
			it={most=limit.MaxTextSize,scales={}}
			known[limit]=it
			limit.Destroying:Connect(function()
				for _,u in it.scales do if under[u] then under[u][limit]=nil end end
				known[limit]=nil
			end)
		end
		it.scales=Fit.scalesOver(limit,root)
		for _,u in it.scales do
			local set=under[u]
			if not set then
				set={}
				under[u]=set
				local all=set
				u:GetPropertyChangedSignal("Scale"):Connect(function() for l in all do apply(l) end end)
				u.Destroying:Connect(function() under[u]=nil end)
			end
			set[limit]=true
		end
		apply(limit)
	end
	local function visit(d)
		if d:IsA("UITextSizeConstraint") then learn(d)
		elseif d:IsA("UIScale") and d.Parent then
			-- (a page given its scale after its texts)
			local over=d.Parent
			for l in known do if l:IsDescendantOf(over) then learn(l) end end
		end
	end
	for _,d in root:GetDescendants() do visit(d) end
	root.DescendantAdded:Connect(visit)
end

return Fit
