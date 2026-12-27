-- (DEV 27/12, the DESIGN's V8: ECRANS.md « Boutique en Robux ») What Roblox asks for a thing of the shop. « Le prix se lit chez
-- Roblox, jamais écrit en dur »: it is asked once for each thing, and what is shown is what he will be asked to pay.
--   R.of(id,pass)      a number of Robux; nil while nobody knows it
--   R.words(id,pass)   « 120 Robux », « … », or « In Robux » when Roblox has not answered (asked again AGAIN s later)
--   R.count            one more each time an answer comes
-- Presentation only: the server prompts, Roblox sells.
local R={known={},asked={},missed={},count=0}
R.AGAIN=12
local function key(id:number,pass:boolean?):string return (if pass then "pass" else "product")..id end
function R.of(id:number?,pass:boolean?):number?
	if type(id)~="number" or id<=0 then return nil end
	local k=key(id,pass)
	if R.known[k]==nil and os.clock()-(R.asked[k] or -math.huge)>R.AGAIN then
		R.asked[k]=os.clock()
		task.spawn(function()
			local ok,info=pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(id,if pass then Enum.InfoType.GamePass else Enum.InfoType.Product) end)
			local n=if ok and type(info)=="table" then tonumber(info.PriceInRobux) else nil
			R.known[k]=n;R.missed[k]=n==nil
			R.count+=1
		end)
	end
	return R.known[k]
end
function R.words(id:number?,pass:boolean?):string
	local n=R.of(id,pass)
	if n then return require(script.Parent.MarketInk).amount(n).." Robux" end
	return if R.missed[key(id or 0,pass)] then "In Robux" else "…"
end
return R
