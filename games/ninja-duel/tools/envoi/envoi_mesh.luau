-- The packed meshes drawn and published from Studio alone (22/12, « studio sans contrôle »): no FBX read by the
-- assistant, no window touched. Studio in Edit, on a PUBLISHED place of François (« Expérience sans titre »,
-- never saved), tools/envoi/mesh_rbxm.luau's file imported in ServerStorage. Run it with execute_luau, then:
--   _G.NDMesh.show("NDMesh_bandit01")       draws them (nothing published), to look at them first
--   _G.NDMesh.start("NDMesh_bandit01")      publishes each one as a Mesh, in the background, once
--   _G.NDMesh.state("NDMesh_bandit01")      how far it is, and what failed
--   _G.NDMesh.ids("NDMesh_bandit01")        {"<model>__<piece>": "rbxassetid://…"} for plan01_village.py ids
-- What is published is kept on its folder (attribute « id »): a second start never sends it again.
local A = game:GetService("AssetService")
local E = game:GetService("EncodingService")
local Http = game:GetService("HttpService")
local S = game:GetService("ServerStorage")
local M = {}

function M.bytes(f)
	local t = {}
	for i = 1, #f:GetChildren() do
		t[i] = (f:FindFirstChild(tostring(i)) :: StringValue).Value
	end
	local b = E:DecompressBuffer(E:Base64Decode(buffer.fromstring(table.concat(t))), Enum.CompressionAlgorithm.Zstd)
	assert(buffer.len(b) == f:GetAttribute("size"), f.Name .. ": cut on the way")
	return b
end

function M.draw(b)
	assert(buffer.readstring(b, 0, 3) == "ND1", "not a packed mesh")
	local nv, nn, nc, nt = buffer.readu32(b, 4), buffer.readu32(b, 8), buffer.readu32(b, 12), buffer.readu32(b, 16)
	local o = 20
	local em = A:CreateEditableMesh()
	local V, N, C = table.create(nv), table.create(nn), table.create(nc)
	for i = 1, nv do
		V[i] = em:AddVertex(Vector3.new(buffer.readf32(b, o), buffer.readf32(b, o + 4), buffer.readf32(b, o + 8)))
		o += 12
	end
	for i = 1, nn do
		N[i] = em:AddNormal(Vector3.new(buffer.readi8(b, o), buffer.readi8(b, o + 1), buffer.readi8(b, o + 2)).Unit)
		o += 3
	end
	for i = 1, nc do
		C[i] = em:AddColor(Color3.fromRGB(buffer.readu8(b, o), buffer.readu8(b, o + 1), buffer.readu8(b, o + 2)), 1)
		o += 3
	end
	o += -o % 4
	local n, c = o + nt * 12, o + nt * 24
	local lost = 0
	for i = 0, nt - 1 do
		local k = i * 12
		local ok, f = pcall(em.AddTriangle, em, V[buffer.readu32(b, o + k) + 1], V[buffer.readu32(b, o + k + 4) + 1], V[buffer.readu32(b, o + k + 8) + 1])
		if ok and f then
			em:SetFaceNormals(f, { N[buffer.readu32(b, n + k) + 1], N[buffer.readu32(b, n + k + 4) + 1], N[buffer.readu32(b, n + k + 8) + 1] })
			em:SetFaceColors(f, { C[buffer.readu32(b, c + k) + 1], C[buffer.readu32(b, c + k + 4) + 1], C[buffer.readu32(b, c + k + 8) + 1] })
		else
			lost += 1
		end
	end
	em:RemoveUnused()
	return em, lost, nt
end

local function folder(name)
	return assert(S:FindFirstChild(name), name .. " is not in ServerStorage")
end

local function sorted(name)
	local l = folder(name):GetChildren()
	table.sort(l, function(a, b)
		return a.Name < b.Name
	end)
	return l
end

-- drawn, side by side, nothing published (only: a list of names, else all)
function M.show(name, only, at)
	local out = Instance.new("Folder")
	out.Name = "NDMeshShow"
	local x, said = 0, {}
	for _, f in sorted(name) do
		if not only or table.find(only, f.Name) then
			local em, lost, nt = M.draw(M.bytes(f))
			local p = A:CreateMeshPartAsync(Content.fromObject(em))
			p.Name, p.Anchored, p.CanCollide = f.Name, true, false
			x += p.Size.X / 2
			p.CFrame = (at or CFrame.new(0, 40, 0)) * CFrame.new(x, 0, 0)
			x += p.Size.X / 2 + 1
			p.Parent = out
			table.insert(said, string.format("%s %.2f %.2f %.2f lost %d/%d", f.Name, p.Size.X, p.Size.Y, p.Size.Z, lost, nt))
		end
	end
	out.Parent = workspace
	return table.concat(said, "\n")
end

M.run = {}

function M.one(f)
	local em, lost = M.draw(M.bytes(f))
	f:SetAttribute("lost", lost)
	local ok, r = pcall(function()
		return A:CreatePlatformContentAsync(em, Enum.AssetType.Mesh, { Name = "ND_" .. f.Name, Description = "Ninja Duel, our own model (Blender)" })
	end)
	em:Destroy()
	if ok then
		local id = string.match((r :: Content).Uri :: string, "^rbxassetid://(%d+)")
		if id then
			f:SetAttribute("id", id)
			f:SetAttribute("err", nil)
			return true
		end
		f:SetAttribute("err", "no number in " .. tostring((r :: Content).Uri))
		return false
	end
	if type(r) == "table" then
		f:SetAttribute("err", tostring(r.Code) .. ": " .. tostring(r.Message) .. (if r.Reason then " (" .. tostring(r.Reason) .. ")" else ""))
		-- sent and maybe received: never again by itself (it would be a second asset)
		if r.Code == "UploadFailed" and r.Retryable == false then
			f:SetAttribute("doubt", true)
		end
		return false, r.Code, tonumber(r.RetryAfter)
	end
	f:SetAttribute("err", tostring(r))
	return false
end

function M.start(name, most)
	if M.run[name] then
		return "already running"
	end
	M.run[name] = true
	task.spawn(function()
		local sent = 0
		for _, f in sorted(name) do
			if not M.run[name] or (most and sent >= most) then
				break
			end
			if not f:GetAttribute("id") and not f:GetAttribute("doubt") then
				for _ = 1, 6 do
					local ok, done, code, after = pcall(M.one, f)
					if not ok then
						f:SetAttribute("err", tostring(done))
						break
					end
					if done then
						sent += 1
						break
					end
					if code ~= "RateLimited" then
						break
					end
					task.wait((after or 20) + 1)
				end
				task.wait()
			end
		end
		M.run[name] = nil
	end)
	return "started"
end

function M.stop(name)
	M.run[name] = nil
end

function M.state(name)
	local n, id, err, lost = 0, 0, {}, 0
	for _, f in sorted(name) do
		n += 1
		if f:GetAttribute("id") then
			id += 1
		elseif f:GetAttribute("err") then
			table.insert(err, f.Name .. ": " .. f:GetAttribute("err"))
		end
		lost += f:GetAttribute("lost") or 0
	end
	return string.format("%s: %d of %d published%s, %d faces refused, %d errors\n%s", name, id, n, if M.run[name] then " (running)" else "", lost, #err, table.concat(err, "\n", 1, math.min(#err, 6)))
end

function M.ids(name)
	local out = {}
	for _, f in sorted(name) do
		if f:GetAttribute("id") then
			out[f.Name] = "rbxassetid://" .. f:GetAttribute("id")
		end
	end
	return Http:JSONEncode(out)
end

_G.NDMesh = M
return "NDMesh ready"
