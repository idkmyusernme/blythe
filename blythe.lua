local Blythe = {
    R6FakeLimb = 63690008,
    GiveHatPrefix = "-gh",
    UseHats = true,
    ExtraHats = true,
}

local REPO_SCRIPTS = "https://raw.githubusercontent.com/krystalists/Blythe/refs/heads/main/scripts/"

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local InsertService = game:GetService("InsertService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local localPlayer = Players.LocalPlayer

-- MULTI-LAYERED HTTP FETCHER
local function getURL(url)
    local ok, res = pcall(function() return game:HttpGet(url) end)
    if ok and res and res ~= "" then return res end
    local ok2, res2 = pcall(function() return HttpService:GetAsync(url) end)
    if ok2 and res2 and res2 ~= "" then return res2 end
    if request then
        local ok3, res3 = pcall(function() return request({Url = url, Method = "GET"}).Body end)
        if ok3 and res3 and res3 ~= "" then return res3 end
    end
    if syn and syn.request then
        local ok4, res4 = pcall(function() return syn.request({Url = url, Method = "GET"}).Body end)
        if ok4 and res4 and res4 ~= "" then return res4 end
    end
    if http_request then
        local ok5, res5 = pcall(function() return http_request({Url = url, Method = "GET"}).Body end)
        if ok5 and res5 and res5 ~= "" then return res5 end
    end
    return nil
end

getgenv().safeHttpGet = function(url) return getURL(url) or "" end
getgenv().safeGetObjects = function(id)
    local num = tonumber(tostring(id):match("%d+"))
    if not num then return nil end
    local ok, model = pcall(function() return InsertService:LoadAsset(num) end)
    if ok and model then return {model} end
    local dummy = Instance.new("Model")
    dummy.Name = "UnknownHat"
    return {dummy}
end

local function loadRemote(url)
    local body = getURL(url)
    if not body or body == "" then return end
    body = body:gsub("game:HttpGet", "getgenv().safeHttpGet")
    body = body:gsub("game:GetObjects", "getgenv().safeGetObjects")
    local loadFunc = loadstring or getgenv().loadstring or load
    if not loadFunc then return end
    local loadOk, func = pcall(loadFunc, body)
    if not loadOk or not func then return end
    coroutine.resume(coroutine.create(func))
end

-- REANIMATION CORE EMBEDDED
local function runReanimation()
    local Vector3_101 = Vector3.new(1, 0, 1)
    local netless_Y = Vector3.new(0, 25.1, 0)
    local function getNetlessVelocity(realPartVelocity)
        local mag = realPartVelocity.Magnitude
        if (mag > 1) and (mag < 100) then
            local unit = realPartVelocity.Unit
            if (unit.Y > 0.25) or (unit.Y < -0.75) then
                return realPartVelocity * (25.1 / realPartVelocity.Y)
            end
            realPartVelocity = unit * 125
        end
        return (realPartVelocity * Vector3_101) + netless_Y
    end
    local simradius = "shp"
    local healthHide = true
    local noclipAllParts = false
    local antiragdoll = true
    local newanimate = true
    local discharscripts = true
    local R15toR6 = true
    local hatcollide = false
    local humState16 = true
    local addtools = false
    local hedafterneck = true
    local loadtime = game:GetService("Players").RespawnTime + 0.5
    local method = 3
    local alignmode = 4
    local flingpart = "HumanoidRootPart"

    local lp = game:GetService("Players").LocalPlayer
    local rs = game:GetService("RunService")
    local stepped = rs.Stepped
    local heartbeat = rs.Heartbeat
    local renderstepped = rs.RenderStepped
    local sg = game:GetService("StarterGui")
    local ws = game:GetService("Workspace")
    local cf = CFrame.new
    local v3 = Vector3.new
    local v3_0 = v3(0, 0, 0)
    local inf = math.huge

    local c = lp.Character
    if not (c and c.Parent) then return end
    c:GetPropertyChangedSignal("Parent"):Connect(function()
        if not (c and c.Parent) then c = nil end
    end)

    local function gp(parent, name, className)
        if typeof(parent) == "Instance" then
            for i, v in pairs(parent:GetChildren()) do
                if (v.Name == name) and v:IsA(className) then return v end
            end
        end
        return nil
    end

    if type(getNetlessVelocity) ~= "function" then getNetlessVelocity = nil end

    local fenv = getfenv()
    local shp = fenv.sethiddenproperty or fenv.set_hidden_property or fenv.set_hidden_prop or fenv.sethiddenprop
    local ssr = fenv.setsimulationradius or fenv.set_simulation_radius or fenv.set_sim_radius or fenv.setsimradius or fenv.set_simulation_rad or fenv.setsimulationrad
    local ino = fenv.isnetworkowner or fenv.is_network_owner or fenv.isnetowner or fenv.is_net_owner

    if (alignmode == 4) and (not ino) then alignmode = 2 end

    local physp = PhysicalProperties.new(0.01, 0, 1, 0, 0)
    local function align(Part0, Part1)
        local att0 = Instance.new("Attachment")
        att0.Orientation = v3_0
        att0.Position = v3_0
        att0.Name = "att0_" .. Part0.Name
        local att1 = Instance.new("Attachment")
        att1.Orientation = v3_0
        att1.Position = v3_0
        att1.Name = "att1_" .. Part1.Name
        
        if alignmode == 4 then
            local con = nil
            local rot, angles = math.rad(0.05), CFrame.Angles
            con1 = heartbeat:Connect(function()
                if Part0 and Part1 and att1 then
                    if ino(Part0) then
                        Part0.CFrame = Part1.CFrame * att1.CFrame * angles(0, 0, rot)
                        rot = -rot
                    end
                else
                    con:Disconnect()
                end
            end)
        else
            Part0.CustomPhysicalProperties = physp
            if (alignmode == 1) or (alignmode == 2) then
                local ape = Instance.new("AlignPosition", att0)
                ape.ApplyAtCenterOfMass = false
                ape.MaxForce = inf
                ape.MaxVelocity = inf
                ape.ReactionForceEnabled = false
                ape.Responsiveness = 200
                ape.Attachment1 = att1
                ape.Attachment0 = att0
                ape.Name = "AlignPositionRtrue"
                ape.RigidityEnabled = true
            end
            if (alignmode == 2) or (alignmode == 3) then
                local apd = Instance.new("AlignPosition", att0)
                apd.ApplyAtCenterOfMass = false
                apd.MaxForce = inf
                apd.MaxVelocity = inf
                apd.ReactionForceEnabled = false
                apd.Responsiveness = 200
                apd.Attachment1 = att1
                apd.Attachment0 = att0
                apd.Name = "AlignPositionRfalse"
                apd.RigidityEnabled = false
            end
            local ao = Instance.new("AlignOrientation", att0)
            ao.MaxAngularVelocity = inf
            ao.MaxTorque = inf
            ao.PrimaryAxisOnly = false
            ao.ReactionTorqueEnabled = false
            ao.Responsiveness = 200
            ao.Attachment1 = att1
            ao.Attachment0 = att0
            ao.RigidityEnabled = false
        end

        if getNetlessVelocity then
            local vel = Part0.Velocity
            local con0, con1 = nil, nil
            if alignmode == 4 then
                con0 = stepped:Connect(function(_, delta)
                    if not (Part0 and Part1) then return con0:Disconnect() and con1:Disconnect() end
                    Part0.RotVelocity = Part1.RotVelocity
                end)
                con1 = heartbeat:Connect(function()
                    if not (Part0 and Part1) then return con0:Disconnect() and con1:Disconnect() end
                    Part0.Velocity = getNetlessVelocity(Part1.Velocity)
                end)
            else
                con0 = renderstepped:Connect(function()
                    if not (Part0 and Part1) then return con0:Disconnect() and con1:Disconnect() end
                    Part0.Velocity = vel
                end)
                con1 = heartbeat:Connect(function()
                    if not (Part0 and Part1) then return con0:Disconnect() and con1:Disconnect() end
                    vel = Part0.Velocity
                    Part0.Velocity = getNetlessVelocity(Part1.Velocity)
                end)
            end
        end
        
        att0:GetPropertyChangedSignal("Parent"):Connect(function()
            Part0 = att0.Parent
            if not Part0:IsA("BasePart") then
                att0 = nil
                Part0 = nil
            end
        end)
        att0.Parent = Part0
        att1:GetPropertyChangedSignal("Parent"):Connect(function()
            Part1 = att1.Parent
            if not Part1:IsA("BasePart") then
                att1 = nil
                Part1 = nil
            end
        end)
        att1.Parent = Part1
    end

    local function respawnrequest()
        local ccfr = ws.CurrentCamera.CFrame
        local c = lp.Character
        lp.Character = nil
        lp.Character = c
        local con = nil
        con = ws.CurrentCamera.Changed:Connect(function(prop)
            if (prop ~= "Parent") and (prop ~= "CFrame") then return end
            ws.CurrentCamera.CFrame = ccfr
            con:Disconnect()
        end)
    end

    local destroyhum = (method == 4) or (method == 5)
    local breakjoints = (method == 0) or (method == 4)
    local antirespawn = (method == 0) or (method == 2) or (method == 3)
    hatcollide = hatcollide and (method == 0)
    addtools = addtools and gp(lp, "Backpack", "Backpack")

    if shp and (simradius == "shp") then
        spawn(function()
            while c and heartbeat:Wait() do shp(lp, "SimulationRadius", inf) end
        end)
    elseif ssr and (simradius == "ssr") then
        spawn(function()
            while c and heartbeat:Wait() do ssr(inf) end
        end)
    end

    antiragdoll = antiragdoll and function(v)
        if v:IsA("HingeConstraint") or v:IsA("BallSocketConstraint") then v.Parent = nil end
    end
    if antiragdoll then
        for i, v in pairs(c:GetDescendants()) do antiragdoll(v) end
        c.DescendantAdded:Connect(antiragdoll)
    end
    if antirespawn then respawnrequest() end
    if method == 0 then
        wait(loadtime)
        if not c then return end
    end
    if discharscripts then
        for i, v in pairs(c:GetChildren()) do
            if v:IsA("LocalScript") then v.Disabled = true end
        end
    elseif newanimate then
        local animate = gp(c, "Animate", "LocalScript")
        if animate and (not animate.Disabled) then animate.Disabled = true
        else newanimate = false end
    end
    if addtools then
        for i, v in pairs(addtools:GetChildren()) do
            if v:IsA("Tool") then v.Parent = c end
        end
    end
    pcall(function()
        settings().Physics.AllowSleep = false
        settings().Physics.PhysicsEnvironmentalThrottle = Enum.EnviromentalPhysicsThrottle.Disabled
    end)

    local OLDscripts = {}
    for i, v in pairs(c:GetDescendants()) do
        if v.ClassName == "Script" then table.insert(OLDscripts, v) end
    end
    local scriptNames = {}
    for i, v in pairs(c:GetDescendants()) do
        if v:IsA("BasePart") then
            local newName = tostring(i)
            local exists = true
            while exists do
                exists = false
                for i, v in pairs(OLDscripts) do
                    if v.Name == newName then exists = true end
                end
                if exists then newName = newName .. "_" end
            end
            table.insert(scriptNames, newName)
            Instance.new("Script", v).Name = newName
        end
    end

    c.Archivable = true
    local hum = c:FindFirstChildOfClass("Humanoid")
    if hum then
        for i, v in pairs(hum:GetPlayingAnimationTracks()) do v:Stop() end
    end
    local cl = c:Clone()
    if hum and humState16 then
        hum:ChangeState(Enum.HumanoidStateType.Physics)
        if destroyhum then wait(1.6) end
    end
    if hum and hum.Parent and destroyhum then hum:Destroy() end
    if not c then return end

    local head = gp(c, "Head", "BasePart")
    local torso = gp(c, "Torso", "BasePart") or gp(c, "UpperTorso", "BasePart")
    local root = gp(c, "HumanoidRootPart", "BasePart")
    if hatcollide and c:FindFirstChildOfClass("Accessory") then
        local anything = c:FindFirstChildOfClass("BodyColors") or gp(c, "Health", "Script")
        if not (torso and root and anything) then return end
        torso:Destroy()
        root:Destroy()
        anything:Destroy()
    end

    local model = Instance.new("Model", c)
    model:GetPropertyChangedSignal("Parent"):Connect(function()
        if not (model and model.Parent) then model = nil end
    end)

    for i, v in pairs(c:GetChildren()) do
        if v ~= model then
            if addtools and v:IsA("Tool") then
                for i1, v1 in pairs(v:GetDescendants()) do
                    if v1 and v1.Parent and v1:IsA("BasePart") then
                        local bv = Instance.new("BodyVelocity", v1)
                        bv.Velocity = v3_0
                        bv.MaxForce = v3(1000, 1000, 1000)
                        bv.P = 1250
                        bv.Name = "bv_" .. v.Name
                    end
                end
            end
            v.Parent = model
        end
    end

    if breakjoints then
        model:BreakJoints()
    else
        if head and torso then
            for i, v in pairs(model:GetDescendants()) do
                if v:IsA("JointInstance") then
                    local save = false
                    if (v.Part0 == torso) and (v.Part1 == head) then save = true end
                    if (v.Part0 == head) and (v.Part1 == torso) then save = true end
                    if save then
                        if hedafterneck then hedafterneck = v end
                    else
                        v:Destroy()
                    end
                end
            end
        end
        if method == 3 then
            task.delay(loadtime, pcall, model.BreakJoints, model)
        end
    end

    for i, v in pairs(cl:GetChildren()) do v.Parent = c end
    cl:Destroy()

    local uncollide, noclipcon = nil, nil
    if noclipAllParts then
        uncollide = function()
            if c then
                for i, v in pairs(c:GetDescendants()) do
                    if v:IsA("BasePart") then v.CanCollide = false end
                end
            else
                noclipcon:Disconnect()
            end
        end
    else
        uncollide = function()
            if model then
                for i, v in pairs(model:GetDescendants()) do
                    if v:IsA("BasePart") then v.CanCollide = false end
                end
            else
                noclipcon:Disconnect()
            end
        end
    end
    noclipcon = stepped:Connect(uncollide)
    uncollide()

    for i, scr in pairs(model:GetDescendants()) do
        if (scr.ClassName == "Script") and table.find(scriptNames, scr.Name) then
            local Part0 = scr.Parent
            if Part0:IsA("BasePart") then
                for i1, scr1 in pairs(c:GetDescendants()) do
                    if (scr1.ClassName == "Script") and (scr1.Name == scr.Name) and (not scr1:IsDescendantOf(model)) then
                        local Part1 = scr1.Parent
                        if (Part1.ClassName == Part0.ClassName) and (Part1.Name == Part0.Name) then
                            align(Part0, Part1)
                            scr:Destroy()
                            scr1:Destroy()
                            break
                        end
                    end
                end
            end
        end
    end

    for i, v in pairs(c:GetDescendants()) do
        if v and v.Parent and (not v:IsDescendantOf(model)) then
            if v:IsA("Decal") then v.Transparency = 1
            elseif v:IsA("BasePart") then
                v.Transparency = 1
                v.Anchored = false
            elseif v:IsA("ForceField") then v.Visible = false
            elseif v:IsA("Sound") then v.Playing = false
            elseif v:IsA("BillboardGui") or v:IsA("SurfaceGui") or v:IsA("ParticleEmitter") or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") then v.Enabled = false end
        end
    end

    if newanimate then
        local animate = gp(c, "Animate", "LocalScript")
        if animate then animate.Disabled = false end
    end
    if addtools then
        for i, v in pairs(c:GetChildren()) do
            if v:IsA("Tool") then v.Parent = addtools end
        end
    end

    local hum0, hum1 = model:FindFirstChildOfClass("Humanoid"), c:FindFirstChildOfClass("Humanoid")
    if hum0 then
        hum0:GetPropertyChangedSignal("Parent"):Connect(function()
            if not (hum0 and hum0.Parent) then hum0 = nil end
        end)
    end
    if hum1 then
        hum1:GetPropertyChangedSignal("Parent"):Connect(function()
            if not (hum1 and hum1.Parent) then hum1 = nil end
        end)
        ws.CurrentCamera.CameraSubject = hum1
        local camSubCon = nil
        local function camSubFunc()
            camSubCon:Disconnect()
            if c and hum1 then ws.CurrentCamera.CameraSubject = hum1 end
        end
        camSubCon = renderstepped:Connect(camSubFunc)
        if hum0 then
            hum0:GetPropertyChangedSignal("Jump"):Connect(function()
                if hum1 then hum1.Jump = hum0.Jump end
            end)
        else
            respawnrequest()
        end
    end

    local rb = Instance.new("BindableEvent", c)
    rb.Event:Connect(function()
        rb:Destroy()
        sg:SetCore("ResetButtonCallback", true)
        if destroyhum then
            if c then c:BreakJoints() end
            return
        end
        if model and hum0 and (hum0.Health > 0) then
            model:BreakJoints()
            hum0.Health = 0
        end
        if antirespawn then respawnrequest() end
    end)
    sg:SetCore("ResetButtonCallback", rb)

    spawn(function()
        while wait() and c do
            if hum0 and hum1 then hum1.Jump = hum0.Jump end
        end
        sg:SetCore("ResetButtonCallback", true)
    end)

    R15toR6 = R15toR6 and hum1 and (hum1.RigType == Enum.HumanoidRigType.R15)
    if R15toR6 then
        local part = gp(c, "HumanoidRootPart", "BasePart") or gp(c, "UpperTorso", "BasePart") or gp(c, "LowerTorso", "BasePart") or gp(c, "Head", "BasePart") or c:FindFirstChildWhichIsA("BasePart")
        if part then
            local cfr = part.CFrame
            local R6parts = { 
                head = { Name = "Head", Size = v3(2, 1, 1), R15 = { Head = 0 } },
                torso = { Name = "Torso", Size = v3(2, 2, 1), R15 = { UpperTorso = 0.2, LowerTorso = -0.8 } },
                root = { Name = "HumanoidRootPart", Size = v3(2, 2, 1), R15 = { HumanoidRootPart = 0 } },
                leftArm = { Name = "Left Arm", Size = v3(1, 2, 1), R15 = { LeftHand = -0.849, LeftLowerArm = -0.174, LeftUpperArm = 0.415 } },
                rightArm = { Name = "Right Arm", Size = v3(1, 2, 1), R15 = { RightHand = -0.849, RightLowerArm = -0.174, RightUpperArm = 0.415 } },
                leftLeg = { Name = "Left Leg", Size = v3(1, 2, 1), R15 = { LeftFoot = -0.85, LeftLowerLeg = -0.29, LeftUpperLeg = 0.49 } },
                rightLeg = { Name = "Right Leg", Size = v3(1, 2, 1), R15 = { RightFoot = -0.85, RightLowerLeg = -0.29, RightUpperLeg = 0.49 } }
            }
            for i, v in pairs(c:GetChildren()) do
                if v:IsA("BasePart") then
                    for i1, v1 in pairs(v:GetChildren()) do
                        if v1:IsA("Motor6D") then v1.Part0 = nil end
                    end
                end
            end
            part.Archivable = true
            for i, v in pairs(R6parts) do
                local part = part:Clone()
                part:ClearAllChildren()
                part.Name = v.Name
                part.Size = v.Size
                part.CFrame = cfr
                part.Anchored = false
                part.Transparency = 1
                part.CanCollide = false
                for i1, v1 in pairs(v.R15) do
                    local R15part = gp(c, i1, "BasePart")
                    local att = gp(R15part, "att1_" .. i1, "Attachment")
                    if R15part then
                        local weld = Instance.new("Weld", R15part)
                        weld.Name = "Weld_" .. i1
                        weld.Part0 = part
                        weld.Part1 = R15part
                        weld.C0 = cf(0, v1, 0)
                        weld.C1 = cf(0, 0, 0)
                        R15part.Massless = true
                        R15part.Name = "R15_" .. i1
                        R15part.Parent = part
                        if att then
                            att.Parent = part
                            att.Position = v3(0, v1, 0)
                        end
                    end
                end
                part.Parent = c
                R6parts[i] = part
            end
            local R6joints = {
                neck = { Parent = R6parts.torso, Name = "Neck", Part0 = R6parts.torso, Part1 = R6parts.head, C0 = cf(0, 1, 0, -1, 0, 0, 0, 0, 1, 0, 1, -0), C1 = cf(0, -0.5, 0, -1, 0, 0, 0, 0, 1, 0, 1, -0) },
                rootJoint = { Parent = R6parts.root, Name = "RootJoint", Part0 = R6parts.root, Part1 = R6parts.torso, C0 = cf(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, -0), C1 = cf(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, -0) },
                rightShoulder = { Parent = R6parts.torso, Name = "Right Shoulder", Part0 = R6parts.torso, Part1 = R6parts.rightArm, C0 = cf(1, 0.5, 0, 0, 0, 1, 0, 1, -0, -1, 0, 0), C1 = cf(-0.5, 0.5, 0, 0, 0, 1, 0, 1, -0, -1, 0, 0) },
                leftShoulder = { Parent = R6parts.torso, Name = "Left Shoulder", Part0 = R6parts.torso, Part1 = R6parts.leftArm, C0 = cf(-1, 0.5, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0), C1 = cf(0.5, 0.5, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0) },
                rightHip = { Parent = R6parts.torso, Name = "Right Hip", Part0 = R6parts.torso, Part1 = R6parts.rightLeg, C0 = cf(1, -1, 0, 0, 0, 1, 0, 1, -0, -1, 0, 0), C1 = cf(0.5, 1, 0, 0, 0, 1, 0, 1, -0, -1, 0, 0) },
                leftHip = { Parent = R6parts.torso, Name = "Left Hip", Part0 = R6parts.torso, Part1 = R6parts.leftLeg, C0 = cf(-1, -1, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0), C1 = cf(-0.5, 1, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0) }
            }
            for i, v in pairs(R6joints) do
                local joint = Instance.new("Motor6D")
                for prop, val in pairs(v) do joint[prop] = val end
                R6joints[i] = joint
            end
            if hum1 then
                hum1.RigType = Enum.HumanoidRigType.R6
                hum1.HipHeight = 0
            end
        end
    end

    local torso1 = torso
    torso = gp(c, "Torso", "BasePart") or ((not R15toR6) and gp(c, torso.Name, "BasePart"))
    if (typeof(hedafterneck) == "Instance") and head and torso and torso1 then
        local conNeck = nil
        local conTorso = nil
        local contorso1 = nil
        local aligns = {}
        local function enableAligns()
            conNeck:Disconnect()
            conTorso:Disconnect()
            conTorso1:Disconnect()
            for i, v in pairs(aligns) do v.Enabled = true end
        end
        conNeck = hedafterneck.Changed:Connect(function(prop)
            if table.find({"Part0", "Part1", "Parent"}, prop) then enableAligns() end
        end)
        conTorso = torso:GetPropertyChangedSignal("Parent"):Connect(enableAligns)
        conTorso1 = torso1:GetPropertyChangedSignal("Parent"):Connect(enableAligns)
        for i, v in pairs(head:GetDescendants()) do
            if v:IsA("AlignPosition") or v:IsA("AlignOrientation") then
                i = tostring(i)
                aligns[i] = v
                v:GetPropertyChangedSignal("Parent"):Connect(function() aligns[i] = nil end)
                v.Enabled = false
            end
        end
    end

    local flingpart0 = gp(model, flingpart, "BasePart") or gp(gp(model, flingpart, "Accessory"), "Handle", "BasePart")
    local flingpart1 = gp(c, flingpart, "BasePart") or gp(gp(c, flingpart, "Accessory"), "Handle", "BasePart")

    local fling = function() end
    if flingpart0 and flingpart1 then
        flingpart0:GetPropertyChangedSignal("Parent"):Connect(function()
            if not (flingpart0 and flingpart0.Parent) then
                flingpart0 = nil
                fling = function() end
            end
        end)
        flingpart0.Archivable = true
        flingpart1:GetPropertyChangedSignal("Parent"):Connect(function()
            if not (flingpart1 and flingpart1.Parent) then
                flingpart1 = nil
                fling = function() end
            end
        end)
        local att0 = gp(flingpart0, "att0_" .. flingpart0.Name, "Attachment")
        local att1 = gp(flingpart1, "att1_" .. flingpart1.Name, "Attachment")
        if att0 and att1 then
            att0:GetPropertyChangedSignal("Parent"):Connect(function()
                if not (att0 and att0.Parent) then
                    att0 = nil
                    fling = function() end
                end
            end)
            att1:GetPropertyChangedSignal("Parent"):Connect(function()
                if not (att1 and att1.Parent) then
                    att1 = nil
                    fling = function() end
                end
            end)
            local lastfling = nil
            local mouse = lp:GetMouse()
            fling = function(target, duration, rotVelocity)
                if typeof(target) == "Instance" then
                    if target:IsA("BasePart") then target = target.Position
                    elseif target:IsA("Model") then
                        target = gp(target, "HumanoidRootPart", "BasePart") or gp(target, "Torso", "BasePart") or gp(target, "UpperTorso", "BasePart") or target:FindFirstChildWhichIsA("BasePart")
                        if target then target = target.Position else return end
                    elseif target:IsA("Humanoid") then
                        target = target.Parent
                        if not (target and target:IsA("Model")) then return end
                        target = gp(target, "HumanoidRootPart", "BasePart") or gp(target, "Torso", "BasePart") or gp(target, "UpperTorso", "BasePart") or target:FindFirstChildWhichIsA("BasePart")
                        if target then target = target.Position else return end
                    else return end
                elseif typeof(target) == "CFrame" then target = target.Position
                elseif typeof(target) ~= "Vector3" then
                    target = mouse.Hit
                    if target then target = target.Position else return end
                end
                if target.Y < ws.FallenPartsDestroyHeight + 5 then target = v3(target.X, ws.FallenPartsDestroyHeight + 5, target.Z) end
                lastfling = target
                if type(duration) ~= "number" then duration = tonumber(duration) or 0.5 end
                if typeof(rotVelocity) ~= "Vector3" then rotVelocity = v3(20000, 20000, 20000) end
                if not (target and flingpart0 and flingpart1 and att0 and att1) then return end
                local flingpart = flingpart0:Clone()
                flingpart.Transparency = 1
                flingpart.CanCollide = false
                flingpart.Name = "flingpart_" .. flingpart0.Name
                flingpart.Anchored = true
                flingpart.Velocity = v3_0
                flingpart.RotVelocity = v3_0
                flingpart.Position = target
                flingpart:GetPropertyChangedSignal("Parent"):Connect(function()
                    if not (flingpart and flingpart.Parent) then flingpart = nil end
                end)
                flingpart.Parent = flingpart1
                if flingpart0.Transparency > 0.5 then flingpart0.Transparency = 0.5 end
                att1.Parent = flingpart
                local con = nil
                local rotchg = v3(0, rotVelocity.Unit.Y * -1000, 0)
                con = heartbeat:Connect(function(delta)
                    if target and (lastfling == target) and flingpart and flingpart0 and flingpart1 and att0 and att1 then
                        flingpart.Orientation += rotchg * delta
                        flingpart0.RotVelocity = rotVelocity
                    else
                        con:Disconnect()
                    end
                end)
                if alignmode ~= 4 then
                    local con = nil
                    con = renderstepped:Connect(function()
                        if flingpart0 and target then flingpart0.RotVelocity = v3_0
                        else con:Disconnect() end
                    end)
                end
                wait(duration)
                if lastfling ~= target then
                    if flingpart then
                        if att1 and (att1.Parent == flingpart) then att1.Parent = flingpart1 end
                        flingpart:Destroy()
                    end
                    return
                end
                target = nil
                if not (flingpart and flingpart0 and flingpart1 and att0 and att1) then return end
                flingpart0.RotVelocity = v3_0
                att1.Parent = flingpart1
                if flingpart then flingpart:Destroy() end
            end
        end
        _G.Fling = fling
    end
end

-- SAFE ASSET NAME RESOLVER
local function getObjects(id)
    local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(id)) end)
    if ok and objs and objs[1] then return objs end
    local ok2, model = pcall(function() return InsertService:LoadAsset(tonumber(id)) end)
    if ok2 and model then return {model} end
    return nil
end

local _assetNameCache = {}
local function resolveAssetName(id)
    id = tonumber(id) or id
    if _assetNameCache[id] then return _assetNameCache[id] end
    local objs = getObjects(id)
    if objs and objs[1] then
        local name = objs[1].Name
        objs[1]:Destroy()
        _assetNameCache[id] = name
        return name
    end
    _assetNameCache[id] = tostring(id)
    return tostring(id)
end

local function getEquippedAccessory(character, hatId)
    local idStr = tostring(hatId)
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Accessory") or child:IsA("Hat") then
            for _, desc in ipairs(child:GetDescendants()) do
                if desc:IsA("MeshPart") then
                    if tostring(desc.MeshId):find(idStr, 1, true) then return child end
                elseif desc:IsA("SpecialMesh") then
                    if tostring(desc.MeshId):find(idStr, 1, true) or tostring(desc.TextureId):find(idStr, 1, true) then return child end
                elseif desc:IsA("Decal") or desc:IsA("Texture") then
                    if tostring(desc.Texture):find(idStr, 1, true) then return child end
                end
            end
        end
    end
    local targetName = resolveAssetName(hatId)
    if targetName ~= tostring(hatId) then
        for _, child in ipairs(character:GetChildren()) do
            if (child:IsA("Accessory") or child:IsA("Hat")) and child.Name == targetName then return child end
        end
    end
    return nil
end

-- GUI SETUP
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BlytheHub"
ScreenGui.Parent = localPlayer:WaitForChild("PlayerGui")
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999

local isMobile = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
local SIDEBAR_WIDTH = isMobile and 130 or 160
local PANEL_WIDTH = isMobile and 200 or 260
local GAP = 16
local BTN_SIZE = 44

local Backdrop = Instance.new("TextButton")
Backdrop.Name = "Backdrop"
Backdrop.Parent = ScreenGui
Backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Backdrop.BackgroundTransparency = 1
Backdrop.BorderSizePixel = 0
Backdrop.Size = UDim2.new(1, 0, 1, 0)
Backdrop.Position = UDim2.new(0, 0, 0, 0)
Backdrop.ZIndex = 1
Backdrop.Text = ""
Backdrop.AutoButtonColor = false
Backdrop.Visible = false

local Toggle = Instance.new("ImageButton")
Toggle.Name = "Toggle"
Toggle.Parent = ScreenGui
Toggle.AnchorPoint = Vector2.new(0, 0.5)
Toggle.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
Toggle.BorderSizePixel = 0
Toggle.Position = UDim2.new(0, 15, 0.5, 0)
Toggle.Size = UDim2.new(0, BTN_SIZE, 0, BTN_SIZE)
Toggle.ZIndex = 50
Toggle.Image = "rbxassetid://130512053838858"
Toggle.ImageColor3 = Color3.fromRGB(255, 255, 255)
Toggle.Visible = true
Toggle.ClipsDescendants = true

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 8)
toggleCorner.Parent = Toggle
local toggleStroke = Instance.new("UIStroke")
toggleStroke.Color = Color3.fromRGB(60, 60, 70)
toggleStroke.Thickness = 1
toggleStroke.Parent = Toggle

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Parent = ScreenGui
Main.AnchorPoint = Vector2.new(0, 0.5)
Main.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
Main.BorderColor3 = Color3.fromRGB(0, 0, 0)
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Position = UDim2.new(0, 15 + BTN_SIZE + GAP, 0.5, 0)
Main.Size = UDim2.new(0, 0, 0.85, 0)
Main.ZIndex = 3
Main.Visible = false

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = Main
local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(50, 50, 60)
mainStroke.Thickness = 1
mainStroke.Parent = Main

local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Parent = Main
Sidebar.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
Sidebar.BorderSizePixel = 0
Sidebar.Position = UDim2.new(0, 0, 0, 0)
Sidebar.Size = UDim2.new(0, SIDEBAR_WIDTH, 1, 0)
Sidebar.ZIndex = 4

local sidebarCorner = Instance.new("UICorner")
sidebarCorner.CornerRadius = UDim.new(0, 10)
sidebarCorner.Parent = Sidebar

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Parent = Sidebar
SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Padding = UDim.new(0, 8)

local SidebarPad = Instance.new("UIPadding")
SidebarPad.Parent = Sidebar
SidebarPad.PaddingTop = UDim.new(0, 16)

local SidebarTitle = Instance.new("TextLabel")
SidebarTitle.Name = "SidebarTitle"
SidebarTitle.Parent = Sidebar
SidebarTitle.BackgroundTransparency = 1
SidebarTitle.LayoutOrder = 0
SidebarTitle.Size = UDim2.new(1, -12, 0, 32)
SidebarTitle.Font = Enum.Font.GothamBold
SidebarTitle.Text = "Blythe"
SidebarTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
SidebarTitle.TextSize = isMobile and 18 or 22
SidebarTitle.TextXAlignment = Enum.TextXAlignment.Left
local titlePad = Instance.new("UIPadding")
titlePad.Parent = SidebarTitle
titlePad.PaddingLeft = UDim.new(0, 10)

local function createSidebarButton(name, order, text)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Parent = Sidebar
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
    btn.BorderSizePixel = 0
    btn.LayoutOrder = order
    btn.Size = UDim2.new(1, -16, 0, isMobile and 38 or 42)
    btn.ZIndex = 4
    btn.Font = Enum.Font.SourceSansBold
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = isMobile and 14 or 16
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.ClipsDescendants = true
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn
    local pad = Instance.new("UIPadding")
    pad.Parent = btn
    pad.PaddingLeft = UDim.new(0, 12)
    return btn
end

local ScriptsBtn = createSidebarButton("Scripts", 1, "Scripts")
local SettingsBtn = createSidebarButton("Settings", 2, "Settings")

local Content = Instance.new("Frame")
Content.Name = "Content"
Content.Parent = Main
Content.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
Content.BorderSizePixel = 0
Content.Position = UDim2.new(0, SIDEBAR_WIDTH, 0, 0)
Content.Size = UDim2.new(0, PANEL_WIDTH, 1, 0)
Content.ZIndex = 3
Content.ClipsDescendants = true

local contentCorner = Instance.new("UICorner")
contentCorner.CornerRadius = UDim.new(0, 10)
contentCorner.Parent = Content

local Holder = Instance.new("ScrollingFrame")
Holder.Name = "Holder"
Holder.Parent = Content
Holder.BackgroundTransparency = 1
Holder.BorderSizePixel = 0
Holder.Size = UDim2.new(1, 0, 1, 0)
Holder.CanvasSize = UDim2.new(0, 0, 0, 0)
Holder.AutomaticCanvasSize = Enum.AutomaticSize.Y
Holder.ScrollBarThickness = 4
Holder.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100)
Holder.ScrollBarImageTransparency = 0.5
Holder.ScrollingDirection = Enum.ScrollingDirection.Y
Holder.ElasticBehavior = Enum.ElasticBehavior.Never
Holder.ClipsDescendants = true

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = Holder
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 6)

local UIPadding = Instance.new("UIPadding")
UIPadding.Parent = Holder
UIPadding.PaddingBottom = UDim.new(0, 8)
UIPadding.PaddingLeft = UDim.new(0, 8)
UIPadding.PaddingRight = UDim.new(0, 8)
UIPadding.PaddingTop = UDim.new(0, 8)

local SettingsPage = Instance.new("Frame")
SettingsPage.Name = "SettingsPage"
SettingsPage.Parent = Content
SettingsPage.BackgroundTransparency = 1
SettingsPage.BorderSizePixel = 0
SettingsPage.Size = UDim2.new(1, 0, 1, 0)
SettingsPage.Visible = false
SettingsPage.ZIndex = 3
SettingsPage.ClipsDescendants = true

local SettingsScroll = Instance.new("ScrollingFrame")
SettingsScroll.Name = "SettingsScroll"
SettingsScroll.Parent = SettingsPage
SettingsScroll.BackgroundTransparency = 1
SettingsScroll.BorderSizePixel = 0
SettingsScroll.Size = UDim2.new(1, 0, 1, 0)
SettingsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
SettingsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
SettingsScroll.ScrollBarThickness = 4
SettingsScroll.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100)
SettingsScroll.ScrollBarImageTransparency = 0.5
SettingsScroll.ScrollingDirection = Enum.ScrollingDirection.Y
SettingsScroll.ElasticBehavior = Enum.ElasticBehavior.Never
SettingsScroll.ClipsDescendants = true

local SettingsLayout = Instance.new("UIListLayout")
SettingsLayout.Parent = SettingsScroll
SettingsLayout.SortOrder = Enum.SortOrder.LayoutOrder
SettingsLayout.Padding = UDim.new(0, 6)

local SettingsPadding = Instance.new("UIPadding")
SettingsPadding.Parent = SettingsScroll
SettingsPadding.PaddingBottom = UDim.new(0, 8)
SettingsPadding.PaddingLeft = UDim.new(0, 8)
SettingsPadding.PaddingRight = UDim.new(0, 8)
SettingsPadding.PaddingTop = UDim.new(0, 8)

local themes = {
    Dark = { main = Color3.fromRGB(40, 40, 46), sidebar = Color3.fromRGB(24, 24, 30), button = Color3.fromRGB(45, 45, 52), text = Color3.fromRGB(255, 255, 255) },
    Light = { main = Color3.fromRGB(235, 235, 240), sidebar = Color3.fromRGB(215, 215, 222), button = Color3.fromRGB(200, 200, 210), text = Color3.fromRGB(30, 30, 36) },
    Purple = { main = Color3.fromRGB(46, 34, 68), sidebar = Color3.fromRGB(34, 24, 52), button = Color3.fromRGB(58, 42, 86), text = Color3.fromRGB(240, 235, 255) },
}

local accents = {
    Blue = Color3.fromRGB(88, 101, 242),
    Green = Color3.fromRGB(67, 181, 129),
    Red = Color3.fromRGB(237, 66, 69),
    Orange = Color3.fromRGB(255, 145, 40),
}

local currentTheme = "Dark"
local currentAccent = "Blue"
local activePage = nil

local function applyTheme()
    local t = themes[currentTheme]
    Main.BackgroundColor3 = t.main
    Sidebar.BackgroundColor3 = t.sidebar
    Content.BackgroundColor3 = t.main
    Holder.BackgroundColor3 = t.main
    SettingsPage.BackgroundColor3 = t.main
    SidebarTitle.TextColor3 = t.text
    ScriptsBtn.TextColor3 = t.text
    SettingsBtn.TextColor3 = t.text
    ScriptsBtn.BackgroundColor3 = (activePage == "Scripts") and accents[currentAccent] or t.button
    SettingsBtn.BackgroundColor3 = (activePage == "Settings") and accents[currentAccent] or t.button
end

local open = false
local slideInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local backdropInfo = TweenInfo.new(0.2, Enum.EasingStyle.Linear)
local tween

local function applySidebar(v)
    open = v
    if tween then tween:Cancel() end
    if v then
        Backdrop.Visible = true
        TweenService:Create(Backdrop, backdropInfo, {BackgroundTransparency = 0.5}):Play()
        Main.Visible = true
        Main.Size = UDim2.new(0, 0, 0.85, 0)
        tween = TweenService:Create(Main, slideInfo, { Size = UDim2.new(0, SIDEBAR_WIDTH, 0.85, 0) })
        tween:Play()
        activePage = nil
        Holder.Visible = false
        SettingsPage.Visible = false
    else
        TweenService:Create(Backdrop, backdropInfo, {BackgroundTransparency = 1}):Play()
        task.delay(0.2, function()
            if not open then Backdrop.Visible = false end
        end)
        tween = TweenService:Create(Main, slideInfo, { Size = UDim2.new(0, 0, 0.85, 0) })
        tween:Play()
        tween.Completed:Connect(function()
            if not open then Main.Visible = false end
        end)
        activePage = nil
    end
    applyTheme()
end

local function selectPage(name)
    if activePage == name then
        activePage = nil
        Holder.Visible = false
        SettingsPage.Visible = false
        TweenService:Create(Main, slideInfo, { Size = UDim2.new(0, SIDEBAR_WIDTH, 0.85, 0) }):Play()
    else
        activePage = name
        Holder.Visible = (name == "Scripts")
        SettingsPage.Visible = (name == "Settings")
        TweenService:Create(Main, slideInfo, { Size = UDim2.new(0, SIDEBAR_WIDTH + PANEL_WIDTH, 0.85, 0) }):Play()
    end
    applyTheme()
end

ScriptsBtn.MouseButton1Click:Connect(function() selectPage("Scripts") end)
SettingsBtn.MouseButton1Click:Connect(function() selectPage("Settings") end)

Toggle.MouseButton1Click:Connect(function() applySidebar(not open) end)
Backdrop.MouseButton1Click:Connect(function() if open then applySidebar(false) end end)

local dragging = false
local dragStart, startPos
Toggle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Toggle.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
Toggle.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        if dragging then
            local delta = input.Position - dragStart
            local newX = startPos.X.Offset + delta.X
            local newY = startPos.Y.Offset + delta.Y
            Toggle.Position = UDim2.new(startPos.X.Scale, newX, startPos.Y.Scale, newY)
            Main.Position = UDim2.new(startPos.X.Scale, newX + BTN_SIZE + GAP, startPos.Y.Scale, newY)
        end
    end
end)

local function sendMessage(message)
    local TextChatService = game:GetService("TextChatService")
    if TextChatService and TextChatService.TextChannels.RBXGeneral then
        TextChatService.TextChannels.RBXGeneral:SendAsync(message)
    elseif game:GetService("Chat") then
        game:GetService("Chat"):Chat(localPlayer.Character, message)
    end
end

local r6fakelimbplaceholderwoooo = Blythe.R6FakeLimb
Blythe.R6FakeLimb = resolveAssetName(Blythe.R6FakeLimb)

local function Reanimate(BlytheConvert_HatID, BlytheConvert_HatCFrame, BlytheConvert_HatLimbWeld, isMeleeScript, MeleeOffsetZ, MeleeOffsetX, ExtraHatIDs)
    local Global = (getgenv and getgenv()) or shared
    Global.GelatekReanimateConfig = {
        ["AnimationsDisabled"] = false, ["R15ToR6"] = true, ["DontBreakHairWelds"] = false,
        ["PermanentDeath"] = false, ["Headless"] = false, ["TeleportBackWhenVoided"] = false,
        ["AlignReanimate"] = true, ["FullForceAlign"] = false, ["FasterHeartbeat"] = true,
        ["DynamicalVelocity"] = false, ["DisableTweaks"] = true, ["OptimizeGame"] = false,
        ["LoadLibrary"] = true, ["DetailedCredits"] = false, ["TorsoFling"] = false,
        ["R6FlingPart"] = "Left Arm", ["R15FlingPart"] = "LeftFoot", ["R6FakeLimb"] = Blythe.R6FakeLimb,
        ["FlingPartRestingOffset"] = -10, ["BulletEnabled"] = false,
        ["MeleeScript"] = isMeleeScript or false, ["MeleeOffsetZ"] = MeleeOffsetZ or -2.5,
        ["MeleeOffsetX"] = MeleeOffsetX or 0,
        ["BulletConfig"] = { ["RunAfterReanimate"] = false, ["LockBulletOnTorso"] = true }
    }
    if Blythe.UseHats then
        local Character = localPlayer.Character
        local accessory = getEquippedAccessory(Character, BlytheConvert_HatID)
        if not accessory then
            warn("Blythe: hat not equipped")
            task.wait(0.5)
            if Blythe.ExtraHats and ExtraHatIDs ~= nil then
                sendMessage("/e "..Blythe.GiveHatPrefix.." "..tostring(BlytheConvert_HatID)..", "..ExtraHatIDs)
            else
                sendMessage("/e "..Blythe.GiveHatPrefix.." "..tostring(BlytheConvert_HatID))
            end
            return
        end
    end
    runReanimation()
    task.wait(0.5)
    if Blythe.UseHats then
        local Character = localPlayer.Character
        local RightArm = Character:WaitForChild(BlytheConvert_HatLimbWeld)
        local accessory = getEquippedAccessory(Character, BlytheConvert_HatID)
        if accessory then
            local handle = accessory:FindFirstChild("Handle")
            if handle then
                for _, v in ipairs(handle:GetChildren()) do
                    if v:IsA("Weld") or v:IsA("Motor6D") or v:IsA("WeldConstraint") then v:Destroy() end
                end
                local grip = Instance.new("Part")
                grip.Name = "AccessoryGrip"; grip.Size = Vector3.new(0.2,0.2,0.2); grip.Transparency = 1
                grip.CanCollide = false; grip.Anchored = false; grip.Parent = Character
                local gripWeld = Instance.new("Motor6D")
                gripWeld.Name = "GripWeld"; gripWeld.Part0 = RightArm; gripWeld.Part1 = grip
                gripWeld.C0 = BlytheConvert_HatCFrame; gripWeld.Parent = grip
                local alignPos = Instance.new("AlignPosition")
                alignPos.Attachment0 = Instance.new("Attachment", handle)
                alignPos.Attachment1 = Instance.new("Attachment", grip)
                alignPos.RigidityEnabled = false; alignPos.Responsiveness = 200
                alignPos.MaxForce = 100000; alignPos.Parent = handle
                local alignOri = Instance.new("AlignOrientation")
                alignOri.Attachment0 = alignPos.Attachment0
                alignOri.Attachment1 = alignPos.Attachment1
                alignOri.MaxTorque = 100000; alignOri.Responsiveness = 200; alignOri.Parent = handle
                handle.Parent = workspace; task.wait(); handle.Parent = accessory
                warn("Blythe: reanimated")
            end
        end
    end
end

local function Reanimate2(BlytheConvert_HatID, BlytheConvert_HatCFrame, isMeleeScript, MeleeOffsetZ, MeleeOffsetX)
    local Global = (getgenv and getgenv()) or shared
    Global.GelatekReanimateConfig = {
        ["AnimationsDisabled"] = false, ["R15ToR6"] = true, ["DontBreakHairWelds"] = true,
        ["PermanentDeath"] = false, ["Headless"] = false, ["TeleportBackWhenVoided"] = false,
        ["AlignReanimate"] = true, ["FullForceAlign"] = false, ["FasterHeartbeat"] = true,
        ["DynamicalVelocity"] = false, ["DisableTweaks"] = true, ["OptimizeGame"] = false,
        ["LoadLibrary"] = false, ["DetailedCredits"] = false, ["TorsoFling"] = false,
        ["R6FlingPart"] = "Left Arm", ["R15FlingPart"] = "LeftFoot", ["R6FakeLimb"] = Blythe.R6FakeLimb,
        ["FlingPartRestingOffset"] = -10, ["BulletEnabled"] = false,
        ["MeleeScript"] = isMeleeScript or false, ["MeleeOffsetZ"] = MeleeOffsetZ or -2.5,
        ["MeleeOffsetX"] = MeleeOffsetX or 0,
        ["BulletConfig"] = { ["RunAfterReanimate"] = false, ["LockBulletOnTorso"] = true }
    }
    if Blythe.UseHats then
        local Character = localPlayer.Character
        local accessory = getEquippedAccessory(Character, BlytheConvert_HatID)
        if not accessory then
            warn("Blythe: hat not equipped")
            task.wait(0.5)
            sendMessage("/e "..Blythe.GiveHatPrefix.." "..tostring(BlytheConvert_HatID))
            return
        end
    end
    runReanimation()
    task.wait(0.5)
    warn("Blythe: reanimated")
end

local function runScript(scr)
    loadRemote(REPO_SCRIPTS..scr..".lua")
end

local function runScript2(scr, id, cframe, id2, cframe2, id3, cframe3)
    local fortnite = (getgenv and getgenv()) or shared
    fortnite.neptunian = { usinghats = Blythe.UseHats, bhatid = id, bcframele = cframe, bhatid2 = id2, bcframele2 = cframe2, bhatid3 = id3, bcframele3 = cframe3 }
    loadRemote(REPO_SCRIPTS..scr..".lua")
end

local function addSettingsLabel(text, order)
    local label = Instance.new("TextLabel")
    label.Name = "Label_" .. text:gsub("%s+", "")
    label.BackgroundTransparency = 1
    label.LayoutOrder = order
    label.Size = UDim2.new(1, 0, 0, 18)
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = Color3.fromRGB(120, 120, 130)
    label.TextSize = 11
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = SettingsScroll
    return label
end

local function addSettingsButton(name, order, callback)
    local btn = Instance.new("TextButton")
    btn.Name = name:gsub("%s+", "")
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
    btn.BorderSizePixel = 0
    btn.LayoutOrder = order
    btn.Size = UDim2.new(1, 0, 0, isMobile and 32 or 36)
    btn.Font = Enum.Font.SourceSans
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = isMobile and 12 or 14
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = SettingsScroll
    btn.ClipsDescendants = true
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn
    local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 10); pad.Parent = btn
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function addSettingsToggle(name, order, getState, setState)
    local btn = Instance.new("TextButton")
    btn.Name = name:gsub("%s+", "")
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
    btn.BorderSizePixel = 0
    btn.LayoutOrder = order
    btn.Size = UDim2.new(1, 0, 0, isMobile and 32 or 36)
    btn.Font = Enum.Font.SourceSans
    btn.Text = name .. "  [" .. (getState() and "ON" or "OFF") .. "]"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = isMobile and 12 or 14
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = SettingsScroll
    btn.ClipsDescendants = true
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn
    local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 10); pad.Parent = btn
    btn.MouseButton1Click:Connect(function()
        setState(not getState())
        btn.Text = name .. "  [" .. (getState() and "ON" or "OFF") .. "]"
    end)
    return btn
end

local ThemeLabel = addSettingsLabel("THEME", 1)
local ThemeRow = Instance.new("Frame")
ThemeRow.Name = "ThemeRow"; ThemeRow.Parent = SettingsScroll
ThemeRow.BackgroundTransparency = 1; ThemeRow.LayoutOrder = 2
ThemeRow.Size = UDim2.new(1, 0, 0, isMobile and 30 or 32)
local ThemeRowLayout = Instance.new("UIListLayout")
ThemeRowLayout.Parent = ThemeRow; ThemeRowLayout.FillDirection = Enum.FillDirection.Horizontal
ThemeRowLayout.Padding = UDim.new(0, 4)

local function makeChoiceBtn(parent, name, order)
    local btn = Instance.new("TextButton")
    btn.Name = name; btn.Parent = parent
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 52); btn.BorderSizePixel = 0
    btn.LayoutOrder = order; btn.Size = UDim2.new(0, isMobile and 56 or 60, 1, 0)
    btn.Font = Enum.Font.SourceSans; btn.Text = name
    btn.TextColor3 = Color3.fromRGB(255, 255, 255); btn.TextSize = isMobile and 11 or 12
    btn.TextXAlignment = Enum.TextXAlignment.Center
    btn.ClipsDescendants = true
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = btn
    return btn
end

for i, name in ipairs({"Dark", "Light", "Purple"}) do
    local b = makeChoiceBtn(ThemeRow, name, i)
    b.MouseButton1Click:Connect(function() currentTheme = name; applyTheme() end)
end

local AccentLabel = addSettingsLabel("ACCENT", 3)
local AccentRow = Instance.new("Frame")
AccentRow.Name = "AccentRow"; AccentRow.Parent = SettingsScroll
AccentRow.BackgroundTransparency = 1; AccentRow.LayoutOrder = 4
AccentRow.Size = UDim2.new(1, 0, 0, isMobile and 30 or 32)
local AccentRowLayout = Instance.new("UIListLayout")
AccentRowLayout.Parent = AccentRow; AccentRowLayout.FillDirection = Enum.FillDirection.Horizontal
AccentRowLayout.Padding = UDim.new(0, 4)

for i, name in ipairs({"Blue", "Green", "Red", "Orange"}) do
    local b = makeChoiceBtn(AccentRow, name, i)
    b.MouseButton1Click:Connect(function() currentAccent = name; applyTheme() end)
end

addSettingsLabel("REANIMATION", 5)

addSettingsButton("Respawn", 6, function()
    local character = localPlayer.Character
    if character then
        local hrp = character:WaitForChild("HumanoidRootPart").CFrame
        sendMessage("/e -rs")
        localPlayer.CharacterAdded:Wait()
        character = localPlayer.Character
        character:WaitForChild("Humanoid").Health = 0
        localPlayer.CharacterAdded:Wait()
        character = localPlayer.Character
        character:WaitForChild("HumanoidRootPart"):MoveTo(hrp.Position)
    end
end)

addSettingsToggle("Use Hats", 7, function() return Blythe.UseHats end, function(v) Blythe.UseHats = v end)
addSettingsToggle("Use Extra Hats", 8, function() return Blythe.ExtraHats end, function(v) Blythe.ExtraHats = v end)

addSettingsLabel("R6 FAKE LIMB", 9)
local r6FakeBtn = addSettingsButton("R6 Fake Limb Hat ID: " .. r6fakelimbplaceholderwoooo, 10, function()
    Blythe.R6FakeLimb = resolveAssetName(63690008)
    r6FakeBtn.Text = "R6 Fake Limb Hat ID: 63690008"
end)

addSettingsLabel("GIVE HAT", 11)
local prefixBtn = addSettingsButton("Give Hat Prefix: " .. Blythe.GiveHatPrefix, 12, function()
    Blythe.GiveHatPrefix = "-gh"
    prefixBtn.Text = "Give Hat Prefix: -gh"
end)

local function addScriptButton(name, callback)
    local btn = Instance.new("TextButton")
    btn.Name = name:gsub("%s+", "")
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
    btn.BorderSizePixel = 0
    btn.Size = UDim2.new(1, 0, 0, isMobile and 32 or 36)
    btn.Font = Enum.Font.SourceSans
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = isMobile and 12 or 14
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = Holder
    btn.ClipsDescendants = true
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn
    local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 10); pad.Parent = btn
    btn.MouseButton1Click:Connect(callback)
    return btn
end

addScriptButton("Sniper", function()
    Reanimate(133000590731897, CFrame.new(0, -1.5, -0.6) * CFrame.Angles(math.rad(-90), math.rad(90), 0), "Right Arm")
    runScript('sniper')
end)
addScriptButton("Trap Rifle", function()
    Reanimate(97794328990149, CFrame.new(0, -1.5, -0.6) * CFrame.Angles(math.rad(-50), math.rad(90), 0), "Right Arm")
    runScript('traprifle')
end)
addScriptButton("Minigun", function()
    Reanimate(18577802391, CFrame.new(0.4, -1.2, -1) * CFrame.Angles(math.rad(50), math.rad(90), 0), "Right Arm", false, nil, nil, "17115017000, 17688184206, 17688170079, 17688167550")
    runScript('minigun')
end)
addScriptButton("Shotgun", function()
    Reanimate(95395812026004, CFrame.new(0, -1.9, -0.4) * CFrame.Angles(math.rad(-33), math.rad(-90), 0), "Right Arm")
    runScript('shotgun')
end)
addScriptButton("Flamethrower", function()
    Reanimate(6201702979, CFrame.new(-1.2, -1.8, -0.9) * CFrame.Angles(math.rad(-45), math.rad(-90), 0), "Right Arm", true, -3.4, 1.2)
    runScript('flamethrower')
end)
addScriptButton("Raygun", function()
    Reanimate(18492888971, CFrame.new(0, -1.2, -0.55) * CFrame.Angles(math.rad(0), math.rad(0), math.rad(90)), "Right Arm")
    runScript('raygun')
end)
addScriptButton("Lightning Cannon", function()
    Reanimate(4623059912, CFrame.new(0, -1.2, -0.55) * CFrame.Angles(math.rad(-45), math.rad(90), math.rad(0)), "Right Arm")
    runScript('lightningcannon')
end)
addScriptButton("Abyss Eye", function()
    local id = 16638328893
    local cf = CFrame.new(0, 0, 0) * CFrame.Angles(math.rad(-70), math.rad(-90), math.rad(0))
    Reanimate2(id, cf, true)
    runScript2('abysseye', id, cf)
end)
addScriptButton("Neptunian V", function()
    local id = 112934510372081
    local cf = CFrame.new(0, -0.8, 0) * CFrame.Angles(math.rad(-70), math.rad(-90), math.rad(0))
    Reanimate2(id, cf, true)
    runScript2('neptunian', id, cf)
end)
addScriptButton("Goner", function()
    Reanimate(17835236579, CFrame.new(0, -0.5, 1.7) * CFrame.Angles(math.rad(-40), math.rad(-90), math.rad(0)), "Right Arm", true, -3.15, nil, "17770317484, 17822722698, 17822749561, 17772174303")
    runScript('goner')
end)
addScriptButton("Minecraft Sword", function()
    Reanimate(76150994705890, CFrame.new(0, -0.6, -1.3) * CFrame.Angles(math.rad(135), math.rad(-90), math.rad(0)), "Right Arm", true)
    runScript('minecraftsword')
end)
addScriptButton("Hammer", function()
    Reanimate(17582812822, CFrame.new(0, -0.6, -1.3) * CFrame.Angles(math.rad(-90), math.rad(-90), math.rad(0)), "Right Arm", true)
    runScript('hammer')
end)
addScriptButton("Gale Fighter", function()
    Reanimate(121629329212819, CFrame.new(0, -0.5, 1.7) * CFrame.Angles(math.rad(-40), math.rad(-90), math.rad(0)), "Right Arm", true, -3.15, nil, "78327599218076")
    runScript('goner')
end)
addScriptButton("Knife", function()
    Reanimate(76987834134194, CFrame.new(0, -1, -0.5) * CFrame.Angles(math.rad(0), math.rad(0), math.rad(0)), "Right Arm", true)
    runScript('knife')
end)
addScriptButton("Rocket Launcher", function()
    Reanimate(86195639625389, CFrame.new(0, -1.5, -0.7) * CFrame.Angles(math.rad(90), math.rad(90), math.rad(0)), "Right Arm", true)
    runScript('Rocket')
end)
addScriptButton("John Doe", function()
    Reanimate(122293866267553, CFrame.new(0.3, -0.5, -0) * CFrame.Angles(math.rad(0), math.rad(0), 0), "Right Arm", false, nil, nil, "88189987572253, 102093976550242, 18196403126")
    runScript('Johny')
end)
addScriptButton("Lua Hammer", function()
    Reanimate(93248624842643, CFrame.new(0, -0.6, -1.3) * CFrame.Angles(math.rad(-90), math.rad(-90), math.rad(0)), "Right Arm", true)
    runScript('LuaHammer')
end)
addScriptButton("HyperLaser", function()
    Reanimate(132075823905007, CFrame.new(0, -1.2, -0.5) * CFrame.Angles(math.rad(0), math.rad(90), math.rad(-90)), "Right Arm", true)
    runScript('HyperLaser')
end)
addScriptButton("AnimationMan", function()
    Reanimate(376524487, CFrame.new(0, 0, 0) * CFrame.Angles(math.rad(0), math.rad(0), math.rad(0)), "Right Arm", true)
    runScript('AnimationMan')
end)
addScriptButton("DubStep", function()
    Reanimate(137063455124987, CFrame.new(0.5, 0.3, -1) * CFrame.Angles(math.rad(-120), math.rad(90), math.rad(0)), "Right Arm", true)
    runScript('DubStep')
end)

applyTheme()

warn("Blythe loaded")

if game.GameId ~= 123974602339071 then
    warn("Blythe: type -net before using scripts")
end
