-- XEXFUNERAL | The Legendary Swords RPG: Restored  (v4, Obsidian UI)
-- v4: Obsidian UI, hop-limited target picking (no long jumps between mobs),
--     rewritten Kill Aura (cached mob list + hit verification), fixed string.format
--     crashes in travel/retreat status, same glide/ground-safe movement as v3.
-- STATUS: UNTESTED in-game. Run on an alt first.

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local genv = (getgenv and getgenv()) or _G
if genv.XEXFUNERAL_UNLOAD then
    pcall(genv.XEXFUNERAL_UNLOAD)
    task.wait(0.6)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")

local plr = Players.LocalPlayer
local connections = {}
local unloaded = false

local function connect(signal, fn)
    local c = signal:Connect(fn)
    connections[#connections + 1] = c
    return c
end

----------------------------------------------------------------------
-- State
----------------------------------------------------------------------

local state = {
    -- aura
    killAura = false,
    auraRange = 12,
    auraMaxTargets = 3,
    -- weapon
    autoSwing = true,
    hitInterval = 0.12,
    autoEquipBest = true,
    -- farm
    autoFarm = false,
    farmMode = "Boss First",                -- "Boss First" | "Boss Only" | "Best Mob"
    farmArea = "Auto (Best Unlocked)",      -- "Auto (Best Unlocked)" | "Auto (Nearest)" | area name
    bossRank = "XP",                        -- "XP" | "Gold" | "Max HP"
    ignoreLvlGate = false,
    ignoreDanger = false,
    dangerRatio = 0.9,
    skipUnkillable = true,
    standDist = 5,
    antiHit = false,
    glideSpeed = 70,
    maxHop = 100,       -- max studs to a normal mob target (when any are in reach)
    bossHop = 250,      -- max studs to a boss target (when any are in reach)
    targetTimeLimit = 90,
    stuckTimeout = 8,
    retreatPct = 35,
    resumePct = 80,
    mobFilter = "",
    -- stats
    autoRebirth = false,
    rebirthCooldown = 3,
    autoUpgrade = false,
    upgradeStatName = "PHYSUP",
    -- visuals / player
    mobEsp = false,
    playerEsp = false,
    fullbright = false,
    noFog = false,
    disableRender = false,
    speedEnabled = false,
    walkSpeed = 50,
    jumpEnabled = false,
    jumpPower = 80,
    infJump = false,
    noclip = false,
    antiAfk = true,
}

local farm = {
    model = nil, hum = nil, hrp = nil, isBoss = false,
    startedAt = 0, hpMark = 0, hpAt = 0,
    lastScan = 0,
    lockedArea = nil,
    bestFolder = nil, bestAt = 0,
    toolAt = 0, swordAvg = 0,
    retreating = false, retreatAt = 0, safePos = nil,
    lastAreaTravel = 0,
    areaName = nil,
}

local travel = nil          -- { goal, t0, label, settleAt }
local lastSafe = nil
local lastSafeAt = 0
local blacklist = setmetatable({}, { __mode = "k" })
local auraBlacklist = setmetatable({}, { __mode = "k" })
local auraTrack = setmetatable({}, { __mode = "k" })
local lastHit = setmetatable({}, { __mode = "k" })
local lastSwingAt = 0
local statusLabel = nil
local lastStatusText, lastStatusAt = "", 0

local PLACEHOLDER = Vector3.new(0, 30, 0)
local AREA_PROGRESSION = {
    { area = "Outer Cave",              lvl = 0,    rb = 0,  pos = Vector3.new(-42, 35, 111) },
    { area = "Caves",                   lvl = 5,    rb = 0,  pos = Vector3.new(-125, 34, 117) },
    { area = "Assassins Hideout",       lvl = 5,    rb = 1,  pos = PLACEHOLDER },
    { area = "Mountain",                lvl = 20,   rb = 0,  pos = Vector3.new(-3, 28, 123) },
    { area = "Forest",                  lvl = 45,   rb = 0,  pos = PLACEHOLDER },
    { area = "Verdant Den",             lvl = 45,   rb = 3,  pos = PLACEHOLDER },
    { area = "Maxos Temple",            lvl = 100,  rb = 0,  pos = Vector3.new(53, 37, 44) },
    { area = "Mines",                   lvl = 175,  rb = 0,  pos = Vector3.new(123, 29, 270) },
    { area = "Sky Temple",              lvl = 250,  rb = 0,  pos = PLACEHOLDER },
    { area = "Dungeon",                 lvl = 270,  rb = 5,  pos = Vector3.new(338, 21, 58) },
    { area = "Black Hole",              lvl = 325,  rb = 0,  pos = Vector3.new(-12, 26, 28) },
    { area = "Legendary Tower",         lvl = 370,  rb = 0,  pos = Vector3.new(35, 28, -7) },
    { area = "Metal Facility",          lvl = 400,  rb = 10, pos = Vector3.new(-349, 30, 9508) },
    { area = "Legendary Tomb",          lvl = 440,  rb = 9,  pos = Vector3.new(-5875, 49, -1271) },
    { area = "Azure Room",              lvl = 450,  rb = 18, pos = Vector3.new(6763, -37, -390) },
    { area = "Deeper Dungeon",          lvl = 525,  rb = 5,  pos = Vector3.new(378, -2, 35) },
    { area = "Azure Library",           lvl = 560,  rb = 18, pos = Vector3.new(6763, -37, -753) },
    { area = "Azure Attic",             lvl = 645,  rb = 18, pos = Vector3.new(6798, -3, -477) },
    { area = "Azurewrath's Lair",       lvl = 720,  rb = 18, pos = Vector3.new(6940, -37, -606) },
    { area = "Slate Forest",            lvl = 880,  rb = 20, pos = Vector3.new(8071, 13, -585) },
    { area = "Chapel of Eternity",      lvl = 1050, rb = 20, pos = Vector3.new(8166, 16, -495) },
    { area = "Rebel Hideout",           lvl = 1250, rb = 20, pos = Vector3.new(8060, 12, -455) },
    { area = "Belly of the Underworld", lvl = 1410, rb = 22, pos = Vector3.new(7107, -41, -2568) },
}

local function knownAreaPos(name)
    for _, info in ipairs(AREA_PROGRESSION) do
        if info.area == name and info.pos ~= PLACEHOLDER then
            return info.pos
        end
    end
    return nil
end

----------------------------------------------------------------------
-- Remotes / world refs
----------------------------------------------------------------------

local rebirthRemote = ReplicatedStorage:FindFirstChild("Rebirth")
local upgStatFullRemote = ReplicatedStorage:FindFirstChild("upgStatFull")
local sellAllRemote = ReplicatedStorage:FindFirstChild("SellAll")
local sellAllArcaneRemote = ReplicatedStorage:FindFirstChild("SellAllArcane")
local saveDataRemote = ReplicatedStorage:FindFirstChild("SaveData")
local walkspeedRemote = ReplicatedStorage:FindFirstChild("Walkspeed")
local trueDmgRemote = ReplicatedStorage:FindFirstChild("TrueDmg")
local bossDropsRemote = ReplicatedStorage:FindFirstChild("BD")
local particlesRemote = ReplicatedStorage:FindFirstChild("Particles")
local questRemotes = ReplicatedStorage:FindFirstChild("QuestRemotes")
local questSyncRemote = questRemotes and questRemotes:FindFirstChild("QuestSync")
local mobsFolder = workspace:FindFirstChild("Mobs ")

local origLighting = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd,
    GlobalShadows = Lighting.GlobalShadows,
}

----------------------------------------------------------------------
-- Character / raycast helpers
----------------------------------------------------------------------

local function getChar()
    local c = plr.Character
    if not (c and c.Parent) then return nil end
    local h = c:FindFirstChildOfClass("Humanoid")
    local r = c:FindFirstChild("HumanoidRootPart")
    if h and r and h.Health > 0 then
        return c, h, r
    end
    return nil
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true
rayParams.RespectCanCollide = true

local function updateRayFilter()
    local list = {}
    if plr.Character then list[#list + 1] = plr.Character end
    if mobsFolder then list[#list + 1] = mobsFolder end
    rayParams.FilterDescendantsInstances = list
end
updateRayFilter()

local function groundAt(x, y, z)
    local res = workspace:Raycast(Vector3.new(x, y + 3, z), Vector3.new(0, -45, 0), rayParams)
    return res and res.Position.Y or nil
end

-- capped-speed move toward goal; never snaps. returns studs remaining.
local function stepToward(hrp, goal, dt, speed)
    local pos = hrp.Position
    local delta = goal - pos
    local mag = delta.Magnitude
    if mag < 0.05 then return 0 end
    local step = math.min(mag, speed * math.clamp(dt, 1 / 120, 0.05))
    local newPos = pos + delta.Unit * step
    hrp.CFrame = hrp.CFrame - pos + newPos
    return mag - step
end

local function setStatus(text)
    local now = os.clock()
    if text == lastStatusText or (now - lastStatusAt) < 0.3 then return end
    lastStatusText, lastStatusAt = text, now
    if statusLabel then
        pcall(function() statusLabel:SetText(text) end)
    end
end

----------------------------------------------------------------------
-- Mob helpers
----------------------------------------------------------------------

local function isDummy(model, hum)
    if hum.MaxHealth >= 1e12 then return true end
    local n = model.Name:lower()
    return n == "guy" or n == "guy1" or n == "guy2" or n:find("dummy", 1, true) ~= nil
end

local function isBossOrRare(name)
    local u = name:upper()
    return u:find("%[BOSS%]") or u:find("%[ULTRA%]") or u:find("%[LEGENDARY%]")
        or u:find("%[MYTHICAL%]") or u:find("%[GOD%]") or u:find("%[OMEGA%]")
        or u:find("%[ETERNAL%]")
end

local function hasMobFilter()
    return state.mobFilter ~= nil and not state.mobFilter:match("^%s*$")
end

local function matchesFilter(mobName)
    if not hasMobFilter() then return true end
    local lowerName = mobName:lower()
    for token in state.mobFilter:gmatch("[^,]+") do
        local t = token:match("^%s*(.-)%s*$"):lower()
        if t ~= "" and lowerName:find(t, 1, true) then return true end
    end
    return false
end

local function settingNum(model, key)
    local s = model:FindFirstChild("Settings")
    local v = s and s:FindFirstChild(key)
    if v and v:IsA("ValueBase") then
        return tonumber(v.Value) or 0
    end
    return 0
end

local function isBlacklisted(model)
    local t = blacklist[model]
    if not t then return false end
    if os.clock() > t then
        blacklist[model] = nil
        return false
    end
    return true
end

local function getLvlRb()
    local ls = plr:FindFirstChild("leaderstats")
    local lvl = ls and ls:FindFirstChild("Lvl") and ls.Lvl.Value or 0
    local rbObj = plr:FindFirstChild("Rebirth")
    local rb = rbObj and rbObj.Value or 0
    return lvl, rb
end

local function swordAvgDmg(tool)
    if not tool then return 0 end
    local mx = tool:FindFirstChild("MaxDmg", true)
    local mn = tool:FindFirstChild("MinDmg", true)
    return (((mn and mn.Value) or 0) + ((mx and mx.Value) or 0)) / 2
end

-- best sword; re-evaluated every 2s to avoid equip churn
local function getSword(char, hum)
    local now = os.clock()
    local cur = char:FindFirstChildOfClass("Tool")
    if cur and cur:FindFirstChild("Handle") and (now - farm.toolAt) < 2 then
        return cur
    end
    farm.toolAt = now

    if not state.autoEquipBest and cur and cur:FindFirstChild("Handle") then
        farm.swordAvg = swordAvgDmg(cur)
        return cur
    end

    local best, bestDmg = nil, -1
    if cur and cur:FindFirstChild("Handle") then
        best = cur
        local m = cur:FindFirstChild("MaxDmg", true)
        bestDmg = m and m.Value or 0
    end
    local bp = plr:FindFirstChild("Backpack")
    if bp then
        for _, item in ipairs(bp:GetChildren()) do
            if item:IsA("Tool") and item:FindFirstChild("Handle") then
                local m = item:FindFirstChild("MaxDmg", true)
                local d = m and m.Value or 0
                if d > bestDmg then best, bestDmg = item, d end
            end
        end
    end
    if best and best.Parent ~= char then
        hum:EquipTool(best)
    end
    farm.swordAvg = swordAvgDmg(best)
    return best
end

local function hitMob(handle, model)
    local now = os.clock()
    if lastHit[model] and (now - lastHit[model]) < state.hitInterval then
        return false
    end
    local part = model:FindFirstChild("HumanoidRootPart")
    if not part then return false end
    lastHit[model] = now
    pcall(function()
        firetouchinterest(handle, part, 0)
        firetouchinterest(handle, part, 1)
    end)
    return true
end

local function swing(tool)
    if not state.autoSwing then return end
    local now = os.clock()
    if (now - lastSwingAt) < 0.4 then return end
    lastSwingAt = now
    pcall(function() tool:Activate() end)
end

-- cached list of every mob model (re-walked at most every 0.4s)
local mobCache, mobCacheAt = {}, 0
local function allMobModels()
    local now = os.clock()
    if now - mobCacheAt < 0.4 then return mobCache end
    mobCacheAt = now
    local list = {}
    if mobsFolder then
        local function walk(inst)
            for _, ch in ipairs(inst:GetChildren()) do
                if ch:IsA("Model") then
                    if ch:FindFirstChildOfClass("Humanoid") then
                        list[#list + 1] = ch
                    else
                        walk(ch)
                    end
                elseif ch:IsA("Folder") then
                    walk(ch)
                end
            end
        end
        walk(mobsFolder)
    end
    mobCache = list
    return list
end

----------------------------------------------------------------------
-- Target collection
----------------------------------------------------------------------

local function validTarget(model, filtered, ctx)
    if not model.Parent then return nil end
    if Players:GetPlayerFromCharacter(model) then return nil end
    local hum = model:FindFirstChildOfClass("Humanoid")
    local hrp = model:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 then return nil end
    if isBlacklisted(model) then return nil end

    if filtered then
        if not matchesFilter(model.Name) then return nil end
        return hum, hrp
    end

    if isDummy(model, hum) then return nil end
    if not state.ignoreLvlGate and settingNum(model, "Lvl") > ctx.lvl then return nil end
    if not state.ignoreDanger and settingNum(model, "MaxDmg") >= ctx.maxHp * state.dangerRatio then
        return nil
    end
    if state.skipUnkillable and ctx.swordAvg > 0 then
        local ttk = hum.Health / (ctx.swordAvg / math.max(state.hitInterval, 0.05))
        if ttk > state.targetTimeLimit * 3 then return nil end
    end
    return hum, hrp
end

local function collect(root, origin, ctx, filtered, out)
    local function consider(model)
        local hum, hrp = validTarget(model, filtered, ctx)
        if hum then
            out[#out + 1] = {
                model = model, hum = hum, hrp = hrp,
                dist = (hrp.Position - origin).Magnitude,
                boss = isBossOrRare(model.Name) ~= nil,
                score = 0,
            }
        end
    end
    local function walk(inst)
        for _, ch in ipairs(inst:GetChildren()) do
            if ch:IsA("Model") then
                if ch:FindFirstChildOfClass("Humanoid") then
                    consider(ch)
                else
                    walk(ch)
                end
            elseif ch:IsA("Folder") then
                walk(ch)
            end
        end
    end
    walk(root)
    return out
end

local function areaOf(model)
    local cur = model
    while cur and cur.Parent and cur.Parent ~= mobsFolder do
        cur = cur.Parent
    end
    if cur and cur.Parent == mobsFolder then return cur end
    return nil
end

local function beginTravel(goal, label)
    travel = { goal = goal, t0 = os.clock(), label = label, settleAt = nil }
    task.spawn(function()
        pcall(function() plr:RequestStreamAroundAsync(goal, 4) end)
    end)
end

local function requestAreaTravel(name, hrpPos)
    local now = os.clock()
    if now - farm.lastAreaTravel < 6 then return end
    local pos = knownAreaPos(name)
    if not pos then return end
    local goal = pos + Vector3.new(0, 5, 0)
    if (goal - hrpPos).Magnitude < 40 then return end
    farm.lastAreaTravel = now
    beginTravel(goal, name)
end

local function pickCandidates(origin, ctx)
    local list = {}
    if not mobsFolder then return list, "no Mobs folder" end

    if hasMobFilter() then
        collect(mobsFolder, origin, ctx, true, list)
        return list, "Filter"
    end

    local sel = state.farmArea

    if sel == "Auto (Best Unlocked)" then
        local now = os.clock()
        local f = farm.bestFolder
        if f and f.Parent and (now - farm.bestAt) < 6 then
            collect(f, origin, ctx, false, list)
            if #list > 0 then return list, f.Name end
        end
        farm.bestFolder = nil
        list = {}
        -- highest unlocked area that still has a safe, killable target
        for i = #AREA_PROGRESSION, 1, -1 do
            local info = AREA_PROGRESSION[i]
            if ctx.lvl >= info.lvl and ctx.rb >= info.rb then
                local folder = mobsFolder:FindFirstChild(info.area)
                if folder then
                    local tmp = collect(folder, origin, ctx, false, {})
                    if #tmp > 0 then
                        farm.bestFolder, farm.bestAt = folder, now
                        return tmp, folder.Name
                    end
                end
            end
        end
        sel = "Auto (Nearest)"
    end

    if sel ~= "Auto (Nearest)" then
        local f = mobsFolder:FindFirstChild(sel)
        if f then
            collect(f, origin, ctx, false, list)
            if #list == 0 then requestAreaTravel(sel, origin) end
        end
        return list, sel
    end

    -- Auto (Nearest): lock to one area so we never bounce between overlapping areas
    local locked = farm.lockedArea
    if locked and locked.Parent then
        collect(locked, origin, ctx, false, list)
        if #list > 0 then
            local nearest = math.huge
            for _, c in ipairs(list) do nearest = math.min(nearest, c.dist) end
            if nearest <= 350 then return list, locked.Name end
        end
        list = {}
    end

    local all = {}
    for _, area in ipairs(mobsFolder:GetChildren()) do
        if area.Name ~= "Spawn" then
            collect(area, origin, ctx, false, all)
        end
    end
    local nearest, nearestArea
    for _, c in ipairs(all) do
        local a = areaOf(c.model)
        if a and (not nearest or c.dist < nearest.dist) then
            nearest, nearestArea = c, a
        end
    end
    if not nearestArea then
        farm.lockedArea = nil
        return list, "none"
    end
    farm.lockedArea = nearestArea
    collect(nearestArea, origin, ctx, false, list)
    return list, nearestArea.Name
end

local function scoreOf(c)
    local s
    if state.bossRank == "Gold" then
        s = settingNum(c.model, "Gold")
    elseif state.bossRank == "Max HP" then
        s = c.hum.MaxHealth
    else
        s = settingNum(c.model, "XP")
    end
    if s <= 0 then s = c.hum.MaxHealth end
    return s
end

local function isBetter(c, cur)
    return not cur or c.score > cur.score or (c.score == cur.score and c.dist < cur.dist)
end

-- keep hops short: only consider targets within reach; if none, approach the single nearest
local function narrowByHop(list)
    local out = {}
    for _, c in ipairs(list) do
        local limit = c.boss and state.bossHop or state.maxHop
        if c.dist <= limit then out[#out + 1] = c end
    end
    if #out > 0 then return out end
    local nearest
    for _, c in ipairs(list) do
        if not nearest or c.dist < nearest.dist then nearest = c end
    end
    return nearest and { nearest } or list
end

local function chooseTarget(list)
    local bestBoss, bestMob
    for _, c in ipairs(list) do
        c.score = scoreOf(c)
        if c.boss then
            if isBetter(c, bestBoss) then bestBoss = c end
        else
            if isBetter(c, bestMob) then bestMob = c end
        end
    end
    local mode = state.farmMode
    if mode == "Boss Only" then
        return bestBoss
    elseif mode == "Best Mob" then
        if bestBoss and bestMob then
            return (bestBoss.score >= bestMob.score) and bestBoss or bestMob
        end
        return bestBoss or bestMob
    end
    return bestBoss or bestMob
end

local function clearTarget()
    farm.model, farm.hum, farm.hrp = nil, nil, nil
    farm.isBoss = false
end

local function resetFarm()
    clearTarget()
    farm.lockedArea = nil
    farm.bestFolder = nil
    farm.retreating = false
end

local function setTarget(c, now)
    farm.model, farm.hum, farm.hrp = c.model, c.hum, c.hrp
    farm.isBoss = c.boss
    farm.startedAt = now
    farm.hpMark = c.hum.Health
    farm.hpAt = now
end

local function targetValid()
    local m = farm.model
    return m ~= nil and m.Parent ~= nil
        and farm.hum ~= nil and farm.hum.Parent ~= nil and farm.hum.Health > 0
        and farm.hrp ~= nil and farm.hrp.Parent ~= nil
        and not isBlacklisted(m)
end

local function standPoint(mobHrp)
    local mp = mobHrp.Position
    if state.antiHit then
        return Vector3.new(mp.X, mp.Y + 7, mp.Z)
    end
    local look = mobHrp.CFrame.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    if flat.Magnitude < 0.1 then flat = Vector3.new(0, 0, -1) end
    local xz = mp - flat.Unit * state.standDist
    local g = groundAt(xz.X, mp.Y, xz.Z)
    local y = g and math.max(g + 3, mp.Y - 2) or mp.Y
    return Vector3.new(xz.X, y, xz.Z)
end

----------------------------------------------------------------------
-- Per-frame logic
----------------------------------------------------------------------

local function travelStep(dt, hrp)
    local now = os.clock()
    if now - travel.t0 > 150 then travel = nil return end
    hrp.AssemblyLinearVelocity = Vector3.zero

    local remaining = stepToward(hrp, travel.goal, dt, state.glideSpeed)
    if remaining > 1 then
        setStatus(string.format("Travel: %s (%d studs left)", tostring(travel.label or "?"), math.floor(remaining)))
        return
    end

    -- arrived: hold still until ground exists under us (stream-in), then release
    travel.settleAt = travel.settleAt or now
    local p = hrp.Position
    if groundAt(p.X, p.Y, p.Z) or (now - travel.settleAt) > 5 then
        travel = nil
    end
end

local function farmStep(dt, char, hum, hrp)
    local now = os.clock()
    local hpPct = hum.Health / math.max(hum.MaxHealth, 1) * 100

    -- low-HP retreat
    if farm.retreating then
        if hpPct >= state.resumePct or (now - farm.retreatAt) > 30 then
            farm.retreating = false
        else
            hrp.AssemblyLinearVelocity = Vector3.zero
            if farm.safePos then stepToward(hrp, farm.safePos, dt, state.glideSpeed) end
            setStatus(string.format("Recovering HP: %d%%", math.floor(hpPct)))
            return
        end
    elseif hpPct <= state.retreatPct and farm.model and farm.hrp and farm.hrp.Parent then
        local away = hrp.Position - farm.hrp.Position
        away = Vector3.new(away.X, 0, away.Z)
        if away.Magnitude < 0.5 then away = Vector3.new(1, 0, 0) end
        local p = hrp.Position + away.Unit * 45
        local g = groundAt(p.X, hrp.Position.Y, p.Z)
        farm.safePos = Vector3.new(p.X, g and (g + 3) or hrp.Position.Y, p.Z)
        blacklist[farm.model] = now + 60
        farm.retreating, farm.retreatAt = true, now
        clearTarget()
        return
    end

    local valid = targetValid()
    local rescan = false
    if not valid then
        if farm.model then clearTarget() end
        rescan = (now - farm.lastScan) >= 0.5
    elseif state.farmMode == "Boss First" and not farm.isBoss and (now - farm.lastScan) >= 1 then
        rescan = true
    end

    if rescan then
        farm.lastScan = now
        local lvl, rb = getLvlRb()
        local ctx = { lvl = lvl, rb = rb, maxHp = hum.MaxHealth, swordAvg = farm.swordAvg }
        local list, areaName = pickCandidates(hrp.Position, ctx)
        farm.areaName = areaName
        local pick = chooseTarget(narrowByHop(list))
        if pick and (not valid or pick.boss) then
            setTarget(pick, now)
            valid = true
        elseif not valid then
            if travel then return end
            if state.farmMode == "Boss Only" then
                setStatus(string.format("%s | waiting for boss", tostring(areaName)))
            else
                setStatus(string.format("%s | no safe targets (danger/level gates)", tostring(areaName)))
            end
            return
        end
    end
    if not valid then return end

    local tool = getSword(char, hum)
    local handle = tool and tool:FindFirstChild("Handle")
    if not handle then return end

    -- glide to a ground-checked point behind the mob
    local standPos = standPoint(farm.hrp)
    local toStand = (standPos - hrp.Position).Magnitude
    local speed = state.glideSpeed
    if toStand < 16 then speed = math.min(state.glideSpeed * 1.6, 150) end

    hrp.AssemblyLinearVelocity = Vector3.zero
    if toStand > 0.4 then
        stepToward(hrp, standPos, dt, speed)
    end
    local p, tp = hrp.Position, farm.hrp.Position
    local faceAt = Vector3.new(tp.X, p.Y, tp.Z)
    if (faceAt - p).Magnitude > 0.1 then
        hrp.CFrame = CFrame.lookAt(p, faceAt)
    end

    local reach = state.antiHit and 11 or (state.standDist + 6)
    local inRange = (hrp.Position - tp).Magnitude <= reach

    -- stuck / time-limit protection (only counts while in range)
    local th = farm.hum.Health
    if not inRange then
        farm.hpAt = now
    elseif th < farm.hpMark - 0.5 then
        farm.hpMark, farm.hpAt = th, now
    elseif (now - farm.hpAt) > state.stuckTimeout then
        blacklist[farm.model] = now + 20
        clearTarget()
        return
    end
    if (now - farm.startedAt) > state.targetTimeLimit then
        blacklist[farm.model] = now + 30
        clearTarget()
        return
    end

    if inRange and tool.Parent == char then
        if hitMob(handle, farm.model) then swing(tool) end
    end

    local pct = math.floor(100 * th / math.max(farm.hum.MaxHealth, 1))
    setStatus(string.format("%s | %s%s | %d%% HP%s",
        tostring(farm.areaName or "?"), farm.isBoss and "BOSS: " or "", farm.model.Name, pct,
        inRange and "" or " | approaching"))
end

local auraRing = Instance.new("Part")
auraRing.Name = "XEXFUNERAL_AuraRing"
auraRing.Shape = Enum.PartType.Cylinder
auraRing.Anchored = true
auraRing.CanCollide = false
auraRing.CanQuery = false
auraRing.CanTouch = false
auraRing.Material = Enum.Material.ForceField
auraRing.Color = Color3.fromRGB(220, 45, 70)
auraRing.Transparency = 0.65
auraRing.Size = Vector3.new(0.2, state.auraRange * 2, state.auraRange * 2)

local function onHeartbeat(dt)
    local char, hum, hrp = getChar()
    if not char then
        clearTarget()
        return
    end
    local now = os.clock()

    -- void recovery (hard safety net)
    if hrp.Position.Y < -300 and lastSafe then
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.CFrame = lastSafe + Vector3.new(0, 3, 0)
        travel = nil
        clearTarget()
        return
    end
    if (now - lastSafeAt) > 0.5 and hum.FloorMaterial ~= Enum.Material.Air and hrp.Position.Y > -250 then
        lastSafe, lastSafeAt = hrp.CFrame, now
    end

    if state.killAura then
        if auraRing.Parent ~= workspace then auraRing.Parent = workspace end
        auraRing.CFrame = CFrame.new(hrp.Position - Vector3.new(0, 2.5, 0)) * CFrame.Angles(0, 0, math.rad(90))
    elseif auraRing.Parent then
        auraRing.Parent = nil
    end

    if travel then
        travelStep(dt, hrp)
        return
    end

    if state.autoFarm then
        farmStep(dt, char, hum, hrp)
        return
    end

    if state.speedEnabled and hum.MoveDirection.Magnitude > 0 then
        local extra = math.max(state.walkSpeed - hum.WalkSpeed, 0)
        if extra > 0 then
            hrp.CFrame = hrp.CFrame + (hum.MoveDirection * extra * math.min(dt, 0.05))
        end
    end
end

connect(RunService.Heartbeat, function(dt)
    if unloaded then return end
    local ok, err = pcall(onHeartbeat, dt)
    if not ok then warn("[XEXFUNERAL] heartbeat error: " .. tostring(err)) end
end)

connect(RunService.Stepped, function()
    if unloaded or not state.noclip then return end
    local c = plr.Character
    if c then
        for _, part in ipairs(c:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)

connect(plr.CharacterAdded, function(char)
    clearTarget()
    travel = nil
    farm.toolAt = 0
    farm.retreating = false
    updateRayFilter()
    local h = char:WaitForChild("Humanoid", 10)
    if h then connect(h.Died, function() clearTarget() travel = nil end) end
end)

connect(plr.Idled, function()
    if state.antiAfk then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end)

connect(UserInputService.JumpRequest, function()
    pcall(function()
        local _, hum, hrp = getChar()
        if not hum then return end
        if state.infJump then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        if state.jumpEnabled and (state.infJump or hum.FloorMaterial ~= Enum.Material.Air) then
            task.defer(function()
                if hrp and hrp.Parent then
                    local v = hrp.AssemblyLinearVelocity
                    hrp.AssemblyLinearVelocity = Vector3.new(v.X, state.jumpPower, v.Z)
                end
            end)
        end
    end)
end)

----------------------------------------------------------------------
-- Kill Aura (cached mob list, distance check, hit verification)
----------------------------------------------------------------------

task.spawn(function()
    while not unloaded do
        task.wait(0.1)
        if state.killAura and mobsFolder then
            local ok, err = pcall(function()
                local char, hum, hrp = getChar()
                if not char then return end
                local tool = getSword(char, hum)
                local handle = tool and tool:FindFirstChild("Handle")
                if not handle or tool.Parent ~= char then
                    setStatus("Aura: waiting for sword to equip")
                    return
                end

                local now = os.clock()
                local targets = {}
                for _, m in ipairs(allMobModels()) do
                    local mh = m:FindFirstChildOfClass("Humanoid")
                    local mr = m:FindFirstChild("HumanoidRootPart")
                    if mh and mr and m.Parent and mh.Health > 0
                        and not Players:GetPlayerFromCharacter(m)
                        and not (auraBlacklist[m] and auraBlacklist[m] > now) then
                        local pass
                        if hasMobFilter() then
                            pass = matchesFilter(m.Name)
                        else
                            pass = not isDummy(m, mh)
                        end
                        if pass then
                            local d = (mr.Position - hrp.Position).Magnitude
                            if d <= state.auraRange then
                                targets[#targets + 1] = { m = m, h = mh, d = d }
                            end
                        end
                    end
                end
                table.sort(targets, function(a, b) return a.d < b.d end)

                local fired = 0
                for i = 1, math.min(#targets, state.auraMaxTargets) do
                    local t = targets[i]
                    if hitMob(handle, t.m) then
                        fired += 1
                        -- verify the hits are landing; skip mobs that never take damage
                        local tr = auraTrack[t.m]
                        if not tr then
                            tr = { hp = t.h.Health, n = 0 }
                            auraTrack[t.m] = tr
                        end
                        if t.h.Health < tr.hp - 0.01 then
                            tr.hp, tr.n = t.h.Health, 0
                        else
                            tr.n += 1
                            if tr.n >= 25 then
                                auraBlacklist[t.m] = now + 15
                                tr.n = 0
                            end
                        end
                    end
                end
                if fired > 0 then swing(tool) end
                if not state.autoFarm then
                    if #targets > 0 then
                        setStatus(string.format("Aura: %d mob(s) in range (%d studs)", #targets, state.auraRange))
                    else
                        setStatus(string.format("Aura: no mobs within %d studs", state.auraRange))
                    end
                end
            end)
            if not ok then warn("[XEXFUNERAL] aura error: " .. tostring(err)) end
        end
    end
end)

task.spawn(function()
    while not unloaded do
        if state.autoRebirth and rebirthRemote then
            pcall(function() rebirthRemote:FireServer() end)
            task.wait(math.max(state.rebirthCooldown, 0.5))
        else
            task.wait(0.5)
        end
    end
end)

task.spawn(function()
    while not unloaded do
        if state.autoUpgrade and upgStatFullRemote then
            pcall(function()
                local sp = plr:FindFirstChild("StatPoints")
                if sp and sp.Value <= 0 then return end
                local pg = plr:FindFirstChild("PlayerGui")
                local ui = pg and pg:FindFirstChild("UI")
                local menu = ui and ui:FindFirstChild("MenuGUI")
                local board = menu and menu:FindFirstChild("UpgradeStatsBoard")
                local tb = board and board:FindFirstChild("TextButton")
                local statObj = tb and tb:FindFirstChild(state.upgradeStatName, true)
                if statObj then upgStatFullRemote:FireServer(statObj) end
            end)
        end
        task.wait(0.5)
    end
end)

task.spawn(function()
    while not unloaded do
        if state.fullbright then
            pcall(function()
                Lighting.Brightness = 2
                Lighting.ClockTime = 14
                Lighting.GlobalShadows = false
            end)
        end
        if state.noFog then
            pcall(function() Lighting.FogEnd = 1e6 end)
        end
        task.wait(0.5)
    end
end)

-- ESP: reuse Highlights, nearest 30 only (Roblox draws max 31)
local espMap = {}
local function espClear()
    for model, hl in pairs(espMap) do
        pcall(function() hl:Destroy() end)
        espMap[model] = nil
    end
end

task.spawn(function()
    while not unloaded do
        if (state.mobEsp and mobsFolder) or state.playerEsp then
            pcall(function()
                local _, _, hrp = getChar()
                local origin = hrp and hrp.Position or Vector3.zero
                local cands = {}
                if state.mobEsp and mobsFolder then
                    for _, m in ipairs(allMobModels()) do
                        local d = m:FindFirstChildOfClass("Humanoid")
                        local r = m:FindFirstChild("HumanoidRootPart")
                        if d and r and d.Health > 0 and not isDummy(m, d) then
                            cands[#cands + 1] = {
                                model = m, d = (r.Position - origin).Magnitude,
                                color = isBossOrRare(m.Name) and Color3.fromRGB(255, 85, 85) or Color3.fromRGB(85, 170, 255),
                            }
                        end
                    end
                end
                if state.playerEsp then
                    for _, p in ipairs(Players:GetPlayers()) do
                        local r = p ~= plr and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                        if r then
                            cands[#cands + 1] = {
                                model = p.Character, d = (r.Position - origin).Magnitude,
                                color = Color3.fromRGB(80, 230, 120),
                            }
                        end
                    end
                end
                table.sort(cands, function(a, b) return a.d < b.d end)

                local keep = {}
                for i = 1, math.min(#cands, 30) do
                    local c = cands[i]
                    keep[c.model] = true
                    local hl = espMap[c.model]
                    if not hl or not hl.Parent then
                        hl = Instance.new("Highlight")
                        hl.FillTransparency = 0.7
                        hl.OutlineTransparency = 0.2
                        hl.Adornee = c.model
                        hl.Parent = c.model
                        espMap[c.model] = hl
                    end
                    hl.FillColor = c.color
                end
                for model, hl in pairs(espMap) do
                    if not keep[model] then
                        pcall(function() hl:Destroy() end)
                        espMap[model] = nil
                    end
                end
            end)
            task.wait(1)
        else
            if next(espMap) then espClear() end
            task.wait(0.5)
        end
    end
end)

----------------------------------------------------------------------
-- Cleanup (runs from Library:OnUnload)
----------------------------------------------------------------------

local function cleanup()
    if unloaded then return end
    unloaded = true
    for k, v in pairs(state) do
        if type(v) == "boolean" then state[k] = false end
    end
    travel = nil
    pcall(function() RunService:Set3dRenderingEnabled(true) end)
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    table.clear(connections)
    espClear()
    pcall(function() auraRing:Destroy() end)
    pcall(function()
        Lighting.Brightness = origLighting.Brightness
        Lighting.ClockTime = origLighting.ClockTime
        Lighting.FogEnd = origLighting.FogEnd
        Lighting.GlobalShadows = origLighting.GlobalShadows
    end)
    genv.XEXFUNERAL_UNLOAD = nil
    print("[XEXFUNERAL] Unloaded cleanly.")
end

----------------------------------------------------------------------
-- Obsidian UI
----------------------------------------------------------------------

local okLib, Library = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/Library.lua"))()
end)
if not okLib or not Library then
    warn("[XEXFUNERAL] Failed to load Obsidian: " .. tostring(Library))
    cleanup()
    return
end

local Window = Library:CreateWindow({
    Title = "XEXFUNERAL",
    Footer = "Legendary Swords RPG | v4",
    NotifySide = "Right",
    ShowCustomCursor = false,
    ToggleKeybind = Enum.KeyCode.RightShift,
    Center = true,
    AutoShow = true,
})

local Tabs = {
    Combat = Window:AddTab("Combat", "sword"),
    Stats = Window:AddTab("Stats", "trending-up"),
    Travel = Window:AddTab("Travel", "map-pin"),
    Player = Window:AddTab("Player", "user"),
    Misc = Window:AddTab("Misc", "settings"),
}

local function box(tab, side, name)
    return tab:AddGroupbox({ Side = side, Name = name })
end

-- helpers: every control writes into `state` and also runs an optional hook.
-- state is pre-seeded with the same default, so a callback firing (or not) on
-- creation can never desync the UI from the script.
local function addToggle(group, key, text, tooltip, onChange)
    group:AddToggle("T_" .. key, {
        Text = text,
        Default = state[key],
        Tooltip = tooltip,
        Callback = function(v)
            state[key] = v and true or false
            if onChange then
                local ok, err = pcall(onChange, state[key])
                if not ok then warn("[XEXFUNERAL] toggle " .. key .. ": " .. tostring(err)) end
            end
        end,
    })
end

local function addSlider(group, key, text, min, max, rounding, suffix, onChange)
    group:AddSlider("S_" .. key, {
        Text = text,
        Default = state[key],
        Min = min,
        Max = max,
        Rounding = rounding,
        Suffix = suffix or "",
        Callback = function(v)
            state[key] = v
            if onChange then pcall(onChange, v) end
        end,
    })
end

local function addDropdown(group, key, text, values, onChange)
    group:AddDropdown("D_" .. key, {
        Text = text,
        Values = values,
        Default = state[key],
        Multi = false,
        Callback = function(v)
            if type(v) == "string" then
                state[key] = v
                if onChange then pcall(onChange, v) end
            end
        end,
    })
end

-- area lists
local areaNames = {}
if mobsFolder then
    for _, folder in ipairs(mobsFolder:GetChildren()) do
        areaNames[#areaNames + 1] = folder.Name
    end
    table.sort(areaNames)
else
    for _, info in ipairs(AREA_PROGRESSION) do areaNames[#areaNames + 1] = info.area end
end
local farmAreaOptions = { "Auto (Best Unlocked)", "Auto (Nearest)" }
for _, n in ipairs(areaNames) do
    if n ~= "Spawn" then farmAreaOptions[#farmAreaOptions + 1] = n end
end

-- ===== Combat tab =====
local auraBox = box(Tabs.Combat, "Left", "Kill Aura")
addToggle(auraBox, "killAura", "Kill Aura", "Hits the nearest mobs in range. Does not move you.")
addSlider(auraBox, "auraRange", "Aura Range", 5, 30, 0, " studs", function(v)
    auraRing.Size = Vector3.new(0.2, v * 2, v * 2)
end)
addSlider(auraBox, "auraMaxTargets", "Max Targets Per Pass", 1, 8, 0, "")

local weaponBox = box(Tabs.Combat, "Left", "Weapon")
addToggle(weaponBox, "autoSwing", "Swing Animation (Tool:Activate)")
addToggle(weaponBox, "autoEquipBest", "Auto Equip Best Sword")
addSlider(weaponBox, "hitInterval", "Hit Interval (per mob)", 0.05, 0.5, 2, "s")

local farmBox = box(Tabs.Combat, "Right", "Auto Farm")
addToggle(farmBox, "autoFarm", "Auto Farm", "Goes to the best safe mob in your best unlocked area.", function(v)
    if v then travel = nil else clearTarget() farm.retreating = false end
end)
addDropdown(farmBox, "farmMode", "Farm Mode", { "Boss First", "Boss Only", "Best Mob" }, function() clearTarget() end)
addDropdown(farmBox, "farmArea", "Farm Area", farmAreaOptions, function() resetFarm() end)
addDropdown(farmBox, "bossRank", "Best Target By", { "XP", "Gold", "Max HP" }, function() clearTarget() end)
farmBox:AddInput("MobFilter", {
    Text = "Mob Filter (optional)",
    Default = "",
    Placeholder = "comma-separated names, blank = auto",
    Finished = true,
    ClearTextOnFocus = false,
    AllowEmpty = true,
    Callback = function(v)
        state.mobFilter = v or ""
        clearTarget()
    end,
})
statusLabel = farmBox:AddLabel("Auto Farm: idle", true)

local safeBox = box(Tabs.Combat, "Right", "Farm Safety")
addToggle(safeBox, "ignoreLvlGate", "Ignore Mob Level Requirement", nil, function() clearTarget() end)
addToggle(safeBox, "ignoreDanger", "Ignore Danger Check", "Allow mobs that can one-shot you.", function() clearTarget() end)
addToggle(safeBox, "skipUnkillable", "Skip Mobs Too Tanky To Kill", nil, function() clearTarget() end)
addSlider(safeBox, "retreatPct", "Retreat Below HP", 10, 70, 0, "%")
addSlider(safeBox, "resumePct", "Resume Above HP", 50, 100, 0, "%")

local moveBox = box(Tabs.Combat, "Right", "Farm Movement")
addToggle(moveBox, "antiHit", "Anti-Hit (hover 7 studs above)")
addSlider(moveBox, "standDist", "Stand Distance Behind Mob", 3, 10, 1, " studs")
addSlider(moveBox, "glideSpeed", "Glide Speed", 20, 150, 0, " studs/s")
addSlider(moveBox, "maxHop", "Max Hop To Next Mob", 30, 400, 0, " studs")
addSlider(moveBox, "bossHop", "Max Hop To Boss", 30, 600, 0, " studs")
addSlider(moveBox, "targetTimeLimit", "Give Up On Target After", 15, 300, 0, "s")

-- ===== Stats tab =====
local rbBox = box(Tabs.Stats, "Left", "Auto Rebirth")
addToggle(rbBox, "autoRebirth", "Auto Rebirth")
addSlider(rbBox, "rebirthCooldown", "Rebirth Cooldown", 0.5, 10, 1, "s")

local upBox = box(Tabs.Stats, "Left", "Auto Upgrade Stats")
addDropdown(upBox, "upgradeStatName", "Stat to Upgrade", { "PHYSUP", "GOLDUP", "HPUP", "DEFUP" })
addToggle(upBox, "autoUpgrade", "Auto Spend Stat Points")

local actBox = box(Tabs.Stats, "Right", "Quick Actions")
actBox:AddButton({ Text = "Sell All Swords", Func = function()
    if sellAllRemote then pcall(function() sellAllRemote:FireServer() end) end
end })
actBox:AddButton({ Text = "Sell All Arcane", Func = function()
    if sellAllArcaneRemote then pcall(function() sellAllArcaneRemote:FireServer() end) end
end })
actBox:AddButton({ Text = "Save Data Now", Func = function()
    if saveDataRemote then pcall(function() saveDataRemote:FireServer() end) end
end })
actBox:AddButton({ Text = "Enable Game Boosts", Tooltip = "TrueDmg + BossDrops + RbWS + Particles", Func = function()
    pcall(function()
        if trueDmgRemote then trueDmgRemote:FireServer(true) end
        if bossDropsRemote then bossDropsRemote:FireServer(true) end
        if walkspeedRemote then walkspeedRemote:FireServer(true) end
        if particlesRemote then particlesRemote:FireServer("All") end
    end)
end })
actBox:AddButton({ Text = "Sync Quests", Func = function()
    if questSyncRemote then pcall(function() questSyncRemote:FireServer() end) end
end })

-- ===== Travel tab =====
local chosenArea = areaNames[1] or "Outer Cave"
local travelBox = box(Tabs.Travel, "Left", "Area Travel (glide)")
travelBox:AddDropdown("TravelArea", {
    Text = "Destination",
    Values = areaNames,
    Default = chosenArea,
    Multi = false,
    Searchable = true,
    Callback = function(v)
        if type(v) == "string" then chosenArea = v end
    end,
})
travelBox:AddButton({ Text = "Travel To Destination", Func = function()
    pcall(function()
        local _, _, hrp = getChar()
        if not hrp then return end
        local goal
        local folder = mobsFolder and mobsFolder:FindFirstChild(chosenArea)
        if folder then
            for _, m in ipairs(allMobModels()) do
                if m:IsDescendantOf(folder) then
                    local mh = m:FindFirstChildOfClass("Humanoid")
                    local r = m:FindFirstChild("HumanoidRootPart")
                    if mh and r and mh.Health > 0 then
                        local g = groundAt(r.Position.X, r.Position.Y, r.Position.Z)
                        goal = Vector3.new(r.Position.X, (g and g + 3 or r.Position.Y) + 2, r.Position.Z + 8)
                        break
                    end
                end
            end
        end
        if not goal then
            local k = knownAreaPos(chosenArea)
            if k then goal = k + Vector3.new(0, 5, 0) end
        end
        if not goal then
            Library:Notify({ Title = "Travel", Description = "No known position for " .. tostring(chosenArea) .. " (area not streamed in).", Time = 4 })
            return
        end
        state.autoFarm = false
        if Library.Toggles and Library.Toggles.T_autoFarm then Library.Toggles.T_autoFarm:SetValue(false) end
        beginTravel(goal, chosenArea)
    end)
end })
travelBox:AddButton({ Text = "Stop Travel", Func = function() travel = nil end })

local mapBox = box(Tabs.Travel, "Right", "Map")
mapBox:AddButton({ Text = "Unlock Level Doors (Client)", Func = function()
    pcall(function()
        local doors = workspace:FindFirstChild("LevelDoors")
        if doors then
            for _, d in ipairs(doors:GetDescendants()) do
                if d:IsA("BasePart") then
                    d.CanCollide = false
                    d.CanTouch = false
                    d.Transparency = 0.7
                end
            end
        end
    end)
end })
mapBox:AddButton({ Text = "Collect Xmas Waterfall & Lamps", Func = function()
    if not fireclickdetector then return end
    pcall(function()
        local xmas = workspace:FindFirstChild("XmasMap")
        if xmas then
            for _, d in ipairs(xmas:GetDescendants()) do
                if d:IsA("ClickDetector") then fireclickdetector(d) end
            end
        end
    end)
end })

-- ===== Player tab =====
local visBox = box(Tabs.Player, "Left", "Visuals")
addToggle(visBox, "mobEsp", "Mob ESP")
addToggle(visBox, "playerEsp", "Player ESP")
addToggle(visBox, "disableRender", "Disable 3D Rendering (AFK Saver)", nil, function(v)
    pcall(function() RunService:Set3dRenderingEnabled(not v) end)
end)
addToggle(visBox, "fullbright", "Fullbright", nil, function(v)
    if not v then
        Lighting.Brightness = origLighting.Brightness
        Lighting.ClockTime = origLighting.ClockTime
        Lighting.GlobalShadows = origLighting.GlobalShadows
    end
end)
addToggle(visBox, "noFog", "No Fog", nil, function(v)
    if not v then Lighting.FogEnd = origLighting.FogEnd end
end)

local mvBox = box(Tabs.Player, "Right", "Movement")
addToggle(mvBox, "speedEnabled", "Custom WalkSpeed (CFrame)")
addSlider(mvBox, "walkSpeed", "WalkSpeed", 16, 150, 0, "")
addToggle(mvBox, "jumpEnabled", "Custom JumpPower (Velocity)")
addSlider(mvBox, "jumpPower", "JumpPower", 50, 200, 0, "")
addToggle(mvBox, "infJump", "Infinite Jump")
addToggle(mvBox, "noclip", "Noclip")
addToggle(mvBox, "antiAfk", "Anti-AFK")

-- ===== Misc tab =====
local sessBox = box(Tabs.Misc, "Left", "Session")
sessBox:AddButton({ Text = "Rejoin Current Server", Func = function()
    pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, plr) end)
end })

local function unload()
    pcall(function() Library:Unload() end)
    cleanup() -- no-op if OnUnload already ran it
end
sessBox:AddButton({ Text = "Unload XEXFUNERAL", Func = unload })

local uiBox = box(Tabs.Misc, "Right", "Menu")
uiBox:AddLabel("Toggle menu: Right Shift", true)

Library:OnUnload(cleanup)
genv.XEXFUNERAL_UNLOAD = unload

Library:Notify({ Title = "XEXFUNERAL", Description = "v4 loaded. Right Shift toggles the menu.", Time = 4 })
print("[XEXFUNERAL] v4 (Obsidian) loaded | The Legendary Swords RPG: Restored")
