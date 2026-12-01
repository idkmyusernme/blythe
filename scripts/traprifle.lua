local fortnite = (getgenv and getgenv()) or shared
local bytexfesettings = fortnite.neptunian or {}
if type(bytexfesettings) ~= "table" then bytexfesettings = {} end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local Mouse = Player:GetMouse()
local Camera = workspace.CurrentCamera

local chara, Humanoid, Torso, Head, RootPart, RootJoint
local LeftArm, RightArm, LeftLeg, RightLeg
local RW, LW, RH, LH

local attack = false
local Anim = "Idle"
local zhold = false
local sine = 0
local change = 1

local EffectsFolder = Instance.new("Folder")

local Create = function(class)
	return function(props)
		local inst = Instance.new(class)
		for k, v in pairs(props) do
			if k ~= "Parent" then inst[k] = v end
		end
		if props and props.Parent then inst.Parent = props.Parent end
		return inst
	end
end

local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude

local function rayCast(pos, dir, range, ignore)
	rp.FilterDescendantsInstances = ignore and {ignore} or {}
	local hit = workspace:Raycast(pos, dir.Unit * (range or 999.999), rp)
	if hit then return hit.Instance, hit.Position end
	return nil, nil
end

local function so(id, par, pit, vol)
	local sou = Instance.new("Sound")
	sou.Parent = par or workspace
	sou.Volume = vol or 1
	sou.Pitch = pit or 1
	sou.SoundId = "rbxassetid://"..id
	sou.PlayOnRemove = true
	sou:Destroy()
end

local function newMotor(part0, part1, c0, c1)
	return Create("Motor6D"){
		Parent = part0,
		Part0 = part0,
		Part1 = part1,
		C0 = c0,
		C1 = c1,
	}
end

local function clerp(a, b, t)
	return a:Lerp(b, t)
end

local rarmc1, larmc1, rlegc1, llegc1

local function PlayAnimationFromTable(tbl, speed)
	RootJoint.C0 = clerp(RootJoint.C0, tbl[1], speed)
	Torso.Neck.C0 = clerp(Torso.Neck.C0, tbl[2], speed)
	RW.C0 = clerp(RW.C0, tbl[3], speed)
	LW.C0 = clerp(LW.C0, tbl[4], speed)
	RH.C0 = clerp(RH.C0, tbl[5], speed)
	LH.C0 = clerp(LH.C0, tbl[6], speed)
end

local ArtificialHB = Instance.new("BindableEvent")
local frame = 1/30
local tf = 0

RunService.Heartbeat:Connect(function(s)
	tf = tf + s
	if tf >= frame then
		for _ = 1, math.floor(tf/frame) do ArtificialHB:Fire() end
		tf = tf - frame*math.floor(tf/frame)
	end
end)

local function swait(num)
	if num == 0 or num == nil then
		ArtificialHB.Event:Wait()
	else
		for _ = 1, num do ArtificialHB.Event:Wait() end
	end
end

local function RemoveOutlines(part)
	part.TopSurface, part.BottomSurface, part.LeftSurface, part.RightSurface, part.FrontSurface, part.BackSurface = 10,10,10,10,10,10
end

local function GetDudesTorso(c)
	return c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso")
end

local function BodyVel(part, faws)
	local bv = Instance.new("BodyVelocity")
	bv.P = 10000000
	bv.MaxForce = Vector3.new(1e7,1e7,1e7)
	bv.Velocity = faws
	bv.Parent = part
	Debris:AddItem(bv, 0.2)
end

local function Dmg(dude, amount)
	if not dude then return end
	local hum = dude:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then hum:TakeDamage(amount or 5) end
end

local function MagnitudeDmg(par, magni, dmg)
	for _, c in pairs(workspace:GetDescendants()) do
		local hum = c:FindFirstChildOfClass("Humanoid")
		if hum and c ~= chara then
			local torso = GetDudesTorso(c)
			if torso then
				if magni >= (torso.Position - par.Position).Magnitude then
					hum:TakeDamage(dmg or 5)
				end
			end
		end
	end
end

local Effects = {}

local function makeEffect(defaultTransparency, partProps, meshMaker, loopBody, lifetime, factor)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	for k, v in pairs(partProps) do p[k] = v end
	p.Transparency = defaultTransparency
	p.Parent = EffectsFolder
	local m = meshMaker and meshMaker(p) or nil
	coroutine.wrap(function()
		for i = 0, 1, factor do
			swait()
			if loopBody then loopBody(p, m, i) end
		end
		if p and p.Parent then p:Destroy() end
	end)()
	return p
end

Effects.Block = function(cf, partsize, meshstart, meshadd, matr, colour, spin, inverse, factor)
	return makeEffect(inverse and 1 or 0, {
		BrickColor = BrickColor.new(colour),
		Size = partsize,
		Material = matr,
		CFrame = cf,
	}, function(p)
		local m = Instance.new("BlockMesh", p)
		m.Scale = meshstart
		return m
	end, function(p, m, i)
		p.Transparency = inverse and (1 - i) or i
		m.Scale = m.Scale + meshadd
		if spin then p.CFrame = p.CFrame * CFrame.Angles(math.random(-50,50), math.random(-50,50), math.random(-50,50)) end
	end, nil, factor)
end

Effects.Sphere = function(cf, partsize, meshstart, meshadd, matr, colour, inverse, factor)
	return makeEffect(inverse and 1 or 0, {
		BrickColor = BrickColor.new(colour),
		Size = partsize,
		Material = matr,
		CFrame = cf,
	}, function(p)
		local m = Instance.new("SpecialMesh", p)
		m.MeshType = "Sphere"
		m.Scale = meshstart
		return m
	end, function(p, m, i)
		p.Transparency = inverse and (1 - i) or i
		m.Scale = m.Scale + meshadd
	end, nil, factor)
end

Effects.Cylinder = function(cf, partsize, meshstart, meshadd, matr, colour, inverse, factor)
	return makeEffect(inverse and 1 or 0, {
		BrickColor = BrickColor.new(colour),
		Size = partsize,
		Material = matr,
		CFrame = cf,
	}, function(p)
		local m = Instance.new("CylinderMesh", p)
		m.Scale = meshstart
		return m
	end, function(p, m, i)
		p.Transparency = inverse and (1 - i) or i
		m.Scale = m.Scale + meshadd
	end, nil, factor)
end

Effects.Wave = function(cf, meshstart, meshadd, colour, spin, inverse, factor)
	return makeEffect(inverse and 1 or 0, {
		BrickColor = BrickColor.new(colour),
		Size = Vector3.new(),
		CFrame = cf,
	}, function(p)
		local m = Instance.new("SpecialMesh", p)
		m.MeshId = "rbxassetid://20329976"
		m.Scale = meshstart
		return m
	end, function(p, m, i)
		p.Transparency = inverse and (1 - i) or i
		m.Scale = m.Scale + meshadd
		p.CFrame = p.CFrame * CFrame.Angles(0, math.rad(spin), 0)
	end, nil, factor)
end

Effects.Ring = function(cf, meshstart, meshadd, colour, inverse, factor)
	return makeEffect(inverse and 1 or 0, {
		BrickColor = BrickColor.new(colour),
		Size = Vector3.new(),
		CFrame = cf,
	}, function(p)
		local m = Instance.new("SpecialMesh", p)
		m.MeshId = "rbxassetid://3270017"
		m.Scale = meshstart
		return m
	end, function(p, m, i)
		p.Transparency = inverse and (1 - i) or i
		m.Scale = m.Scale + meshadd
	end, nil, factor)
end

Effects.Meshed = function(cf, meshstart, meshadd, colour, meshid, textid, spin, inverse, factor)
	return makeEffect(inverse and 1 or 0, {
		BrickColor = BrickColor.new(colour),
		Size = Vector3.new(),
		CFrame = cf,
	}, function(p)
		local m = Instance.new("SpecialMesh", p)
		m.MeshId = meshid
		m.TextureId = textid
		m.Scale = meshstart
		return m
	end, function(p, m, i)
		p.Transparency = inverse and (1 - i) or i
		m.Scale = m.Scale + meshadd
		p.CFrame = p.CFrame * CFrame.Angles(0, math.rad(spin), 0)
	end, nil, factor)
end

Effects.Explode = function(cf, partsize, meshstart, meshadd, matr, colour, move, inverse, factor)
	return makeEffect(inverse and 1 or 0, {
		BrickColor = BrickColor.new(colour),
		Size = partsize,
		Material = matr,
		CFrame = cf * CFrame.Angles(math.rad(math.random(-360,360)), math.rad(math.random(-360,360)), math.rad(math.random(-360,360))),
	}, function(p)
		local m = Instance.new("SpecialMesh", p)
		m.MeshType = "Sphere"
		m.Scale = meshstart
		return m
	end, function(p, m, i)
		p.Transparency = inverse and (1 - i) or i
		m.Scale = m.Scale + meshadd
		p.CFrame = p.CFrame * CFrame.new(0, move, 0)
	end, nil, factor)
end

local LuvGun

local function buildGun()
	LuvGun = Instance.new("Model")
	LuvGun.Name = "LuvGun"
	LuvGun.Parent = chara

	local Handle = Create("Part"){
		Parent = LuvGun, Name = "Handaru",
		BrickColor = BrickColor.new("Carnation pink"),
		Material = Enum.Material.SmoothPlastic,
		Size = Vector3.new(0.2,1.1,0.5),
		CFrame = CFrame.new(0,0,0),
		CanCollide = false,
		Color = Color3.new(1,0.596078,0.862745),
	}
	RemoveOutlines(Handle)
	Create("ManualWeld"){
		Parent = Handle, Name = "HWeld",
		Part0 = Handle, Part1 = RightArm,
		C0 = CFrame.new(0,0,0,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849),
		C1 = CFrame.new(-0.164215088,-1.07379532,0.339058399,-1,0,0,0,0,-1,-0,-1,-0),
	}

	local function gunPart(props, meshProps)
		local p = Create("Part"){
			Parent = LuvGun, Name = "Part",
			BrickColor = props.bc or BrickColor.new("Pink"),
			Material = Enum.Material.SmoothPlastic,
			Size = props.size,
			CFrame = CFrame.new(0,0,0),
			CanCollide = false,
			Color = props.color or Color3.new(1,0.4,0.8),
		}
		RemoveOutlines(p)
		if meshProps then
			local m = Instance.new(meshProps.class, p)
			if meshProps.scale then m.Scale = meshProps.scale end
			if meshProps.type then m.MeshType = meshProps.type end
		end
		Create("ManualWeld"){
			Parent = p, Name = "Weld",
			Part0 = p, Part1 = Handle,
			C0 = props.c0 or CFrame.new(),
			C1 = props.c1 or CFrame.new(),
		}
		return p
	end

	gunPart({size = Vector3.new(0.3,0.2,0.1), bc = BrickColor.new("Pink"), c1 = CFrame.new(0,1.56618547,1.17111206,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "BlockMesh", scale = Vector3.new(0.8,0.5,0.8)})
	gunPart({size = Vector3.new(0.3,0.2,0.1), bc = BrickColor.new("Pink"), c1 = CFrame.new(0,1.60091519,1.36807442,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "BlockMesh", scale = Vector3.new(0.8,0.5,0.8)})
	gunPart({size = Vector3.new(0.1,0.6,0.6), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(0,-0.577195883,1.39673233,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Cylinder})
	gunPart({size = Vector3.new(0.1,0.7,0.2), bc = BrickColor.new("Pink"), c1 = CFrame.new(0.0999946594,1.49102044,0.168943405,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Wedge})
	gunPart({size = Vector3.new(0.1,0.1,0.8), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(-0.0499954224,1.82368135,3.20732307,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Wedge})
	gunPart({size = Vector3.new(0.1,0.1,0.2), bc = BrickColor.new("Pink"), c1 = CFrame.new(0,1.43892598,-0.126499176,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", scale = Vector3.new(0.2,1,1), type = Enum.MeshType.Wedge})
	gunPart({size = Vector3.new(0.4,0.4,0.1), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(-0.149993896,0.949253559,1.12756157,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", scale = Vector3.new(1.2,1,1.2), type = Enum.MeshType.Cylinder})
	gunPart({size = Vector3.new(0.6,0.8,0.6), bc = BrickColor.new("Lily white"), c1 = CFrame.new(1.14440918e-05,-0.134031534,1.31858826,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "CylinderMesh"})
	gunPart({size = Vector3.new(0.1,0.1,0.8), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(0.0500030518,1.82368135,3.20732307,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Wedge})
	gunPart({size = Vector3.new(0.1,0.7,0.2), bc = BrickColor.new("Pink"), c1 = CFrame.new(-0.0999984741,1.49102044,0.168943405,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Wedge})
	gunPart({size = Vector3.new(0.2,0.4,0.6), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(1.14440918e-05,0.456851482,1.21440125,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Cylinder})
	gunPart({size = Vector3.new(0.1,0.1,1.7), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(0.150001526,0.474580526,-1.27651405,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)})
	gunPart({size = Vector3.new(3.9,0.4,0.4), bc = BrickColor.new("Pink"), c1 = CFrame.new(0,1.01003361,1.47226334,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Cylinder})
	gunPart({size = Vector3.new(1.9,0.1,0.1), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(0.200000763,0.723151445,2.43672752,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Wedge})
	gunPart({size = Vector3.new(0.1,0.1,0.1), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(-0.149993896,0.318296194,-2.16284752,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Wedge})
	gunPart({size = Vector3.new(0.3,0.1,1.9), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(0,0.723151445,2.43672752,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)})
	gunPart({size = Vector3.new(0.1,0.5,0.1), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(-0.149993896,0.022854805,-2.11075401,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)})
	gunPart({size = Vector3.new(0.1,0.6,0.6), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(1.14440918e-05,0.309133291,1.240448,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Cylinder})
	gunPart({size = Vector3.new(0.1,0.1,0.1), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(-0.149993896,-0.272586584,-2.0586586,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Wedge})
	gunPart({size = Vector3.new(0.1,0.1,0.1), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(0.150001526,-0.272586584,-2.0586586,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Wedge})
	gunPart({size = Vector3.new(0.4,0.3,0.4), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(0,1.38622999,3.893713,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", scale = Vector3.new(1,1.2,1), type = Enum.MeshType.Cylinder})
	gunPart({size = Vector3.new(0.3,0.3,0.4), bc = BrickColor.new("Pink"), c1 = CFrame.new(0,1.3254528,3.5490303,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Cylinder})
	gunPart({size = Vector3.new(0.1,0.5,0.1), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(0.150001526,0.022854805,-2.11075401,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)})
	gunPart({size = Vector3.new(0.1,0.4,0.1), bc = BrickColor.new("Carnation pink"), c0 = CFrame.new(0,0,0,1,0,0,0,0.939692736,-0.342019916,0,0.342019886,0.939692736), c1 = CFrame.new(0,0.349468231,0.64012146,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)})
	gunPart({size = Vector3.new(0.1,0.3,0.4), bc = BrickColor.new("Really black"), color = Color3.new(0.0666667,0.0666667,0.0666667), c1 = CFrame.new(0,1.41227698,4.04143715,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", scale = Vector3.new(1.1,1,1), type = Enum.MeshType.Cylinder})
	gunPart({size = Vector3.new(0.1,0.5,0.1), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(0,0.170215845,0.452602386,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)})
	gunPart({size = Vector3.new(0.4,0.4,3.9), bc = BrickColor.new("Pink"), c1 = CFrame.new(0,0.81307435,1.50698853,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)})
	gunPart({size = Vector3.new(0.2,0.1,0.1), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(0,-0.272586584,-2.0586586,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)})
	gunPart({size = Vector3.new(0.1,0.1,0.1), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(0.150001526,0.318296194,-2.16284752,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Wedge})
	gunPart({size = Vector3.new(0.2,0.2,0.4), bc = BrickColor.new("Pink"), c1 = CFrame.new(0,1.07056713,3.54320145,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Cylinder})
	gunPart({size = Vector3.new(0.1,0.1,1.7), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(-0.149997711,0.474580288,-1.27651405,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)})
	gunPart({size = Vector3.new(0.5,0.3,1.9), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(0,0.920113564,2.40199661,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)})
	gunPart({size = Vector3.new(0.3,0.5,0.2), bc = BrickColor.new("Pink"), c0 = CFrame.new(0,0,0,1,0,0,0,0.939692736,-0.342019916,0,0.342019886,0.939692736), c1 = CFrame.new(0,1.36407137,1.95359993,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)})
	gunPart({size = Vector3.new(0.3,0.2,2.1), bc = BrickColor.new("Pink"), c1 = CFrame.new(0,1.41561127,0.893039703,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)})
	gunPart({size = Vector3.new(0.3,0.3,0.2), bc = BrickColor.new("Pink"), c1 = CFrame.new(0,1.00444555,0.00087928772,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)})
	gunPart({size = Vector3.new(0.3,0.2,0.1), bc = BrickColor.new("Pink"), c1 = CFrame.new(0,1.67037416,1.76199532,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "BlockMesh", scale = Vector3.new(0.8,0.5,0.8)})
	gunPart({size = Vector3.new(0.3,0.2,0.1), bc = BrickColor.new("Pink"), c1 = CFrame.new(0,1.63564491,1.56503677,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "BlockMesh", scale = Vector3.new(0.8,0.5,0.8)})
	gunPart({size = Vector3.new(0.3,0.2,0.1), bc = BrickColor.new("Pink"), c1 = CFrame.new(0,1.53145647,0.974153519,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "BlockMesh", scale = Vector3.new(0.8,0.5,0.8)})
	gunPart({size = Vector3.new(0.3,0.2,0.1), bc = BrickColor.new("Pink"), c1 = CFrame.new(0,1.49672723,0.777194977,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "BlockMesh", scale = Vector3.new(0.8,0.5,0.8)})
	gunPart({size = Vector3.new(0.3,0.2,0.1), bc = BrickColor.new("Pink"), c1 = CFrame.new(0,1.46199775,0.58023262,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "BlockMesh", scale = Vector3.new(0.8,0.5,0.8)})
	gunPart({size = Vector3.new(1.9,0.1,0.1), bc = BrickColor.new("Carnation pink"), c1 = CFrame.new(-0.199993134,0.723151445,2.43672752,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849)}, {class = "SpecialMesh", type = Enum.MeshType.Wedge})

	local shotPt = Create("Part"){
		Parent = LuvGun, Name = "ShotPt",
		Transparency = 1,
		Material = Enum.Material.SmoothPlastic,
		Size = Vector3.new(0.1,0.1,0.1),
		CFrame = CFrame.new(0,0,0),
		CanCollide = false,
	}
	RemoveOutlines(shotPt)
	Create("ManualWeld"){
		Parent = shotPt, Name = "Weld",
		Part0 = shotPt, Part1 = Handle,
		C0 = CFrame.new(),
		C1 = CFrame.new(3.81469727e-06,1.42964172,4.13991356,1,0,0,0,0.984807849,0.173647985,0,-0.173647985,0.984807849),
	}

	return LuvGun, Handle, shotPt
end

local musicSound

local function bindCharacter(c)
	chara = c
	Humanoid = c:WaitForChild("Humanoid")
	Torso = c:WaitForChild("Torso")
	Head = c:WaitForChild("Head")
	RootPart = c:WaitForChild("HumanoidRootPart")
	LeftArm = c:WaitForChild("Left Arm")
	RightArm = c:WaitForChild("Right Arm")
	LeftLeg = c:WaitForChild("Left Leg")
	RightLeg = c:WaitForChild("Right Leg")
	RootJoint = RootPart:WaitForChild("RootJoint")

	Humanoid.Animator.Parent = nil
	if c:FindFirstChild("Animate") then c.Animate.Parent = nil end

	Humanoid.WalkSpeed = 16

	RootJoint.C1 = CFrame.new(0,0,0)
	RootJoint.C0 = CFrame.new(0,0,0)
	Torso.Neck.C1 = CFrame.new(0,0,0)
	Torso.Neck.C0 = CFrame.new(0,1.5,0)

	RW = newMotor(Torso, RightArm, CFrame.new(1.5,0,0), CFrame.new(0,0,0))
	LW = newMotor(Torso, LeftArm, CFrame.new(-1.5,0,0), CFrame.new(0,0,0))
	RH = newMotor(Torso, RightLeg, CFrame.new(0.5,-2,0), CFrame.new(0,0,0))
	LH = newMotor(Torso, LeftLeg, CFrame.new(-0.5,-2,0), CFrame.new(0,0,0))

	rarmc1, larmc1 = RW.C1, LW.C1
	rlegc1, llegc1 = RH.C