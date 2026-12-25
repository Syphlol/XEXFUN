--[[
Copyright (C) 2026 Chris12089
SPDX-License-Identifier: AGPL-3.0-only
Licensed strictly under GNU AGPL version 3 (no later version).
Provided without warranty; see LICENSE.
]]
local __DARKLUA_BUNDLE_MODULES={cache={}}do do local function __modImpl()
































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































const function gs(s)
	const service = game:GetService(s)
	return if cloneref then cloneref(service) else service
end

const Players = (gs"Players")
const RunService = (gs"RunService")

const function WaitWhile(predicate, timeout)	
const limit = timeout or 2
	const end_time = os.clock() + limit

	while predicate() do
		
		if os.clock() >= end_time then return false end
		RunService.Heartbeat:Wait()
	end

	return true
end

return {
	WaitWhile = WaitWhile,
	Players = Players,
	RunService = RunService,

	LocalPlayer = (Players.LocalPlayer ) ,
	ReplicatedStorage = (gs"ReplicatedStorage"),
	ReplicatedFirst = (gs"ReplicatedFirst"),

	CoreGui = (gs"CoreGui"),
	TweenService = (gs"TweenService"),
	TextService = (gs"TextService"),

	StarterGui = (gs"StarterGui"),
	GuiService = (gs"GuiService"),

	VirtualUser = (gs"VirtualUser"),
	UserInputService = (gs"UserInputService"),
	HttpService = (gs"HttpService"),
	TeleportService = (gs"TeleportService"),
	Lighting = (gs"Lighting"),
}
end __DARKLUA_BUNDLE_MODULES.a=function()local v=__DARKLUA_BUNDLE_MODULES.cache.a if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.a=v end return v.c end end do local function __modImpl()















































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































































return true end __DARKLUA_BUNDLE_MODULES.b=function()local v=__DARKLUA_BUNDLE_MODULES.cache.b if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.b=v end return v.c end end do local function __modImpl()




const LAYERS = 2
const lines= {
	"return function(__renv, __func, ...)",
	"\tsetfenv(0, __renv)",
	`\tlocal function l{LAYERS}(...) return __func(...) end`,
}
for count = LAYERS - 1, 1, -1 do
	lines[#lines + 1] = `\tlocal function l{count}(...) return l{count + 1}(...) end`
end
lines[#lines + 1] = "\treturn l1(...)"
lines[#lines + 1] = "end"

const TEMPLATE = table.concat(lines, "\n")
local cache = setmetatable({}, { __mode = "k" })

local function buildArtifacts(mask, renv)
	local path = mask:GetFullName()
	local ok, env= pcall(getsenv, mask)

	if not ok or type(env) ~= "table" then
		env = setmetatable({ script = mask }, { __index = renv, __newindex = renv })
	end

	local loader, err = loadstring(TEMPLATE, `={path}`)
	if not loader then
		error(`synthetic sentinel build failed: {err}`, 2)
	end

	setfenv(loader, env)
	return (loader )()
end

return function(func, mask, ...)local _=
type(func) == "function", `invalid argument #1 to 'secure_call' (function expected, got {typeof(func)})`local _=		

debug.info(func, "s") ~= "[C]"local _=		



typeof(mask) == "Instance" and mask:IsA"LuaSourceContainer", 		
`invalid argument #2 to 'secure_call' (LuaSourceContainer expected, got {typeof(mask)})`

	
local level= getthreadidentity()
	local renv= getrenv()
	local cached = cache[mask]

	if not cached then
		cached = buildArtifacts(mask, renv)
		cache[mask] = cached
	end

	local sentinel = cached
	local snapshot= debug.getupvalues(func)

	for index = 1, #snapshot do
		local value = snapshot[index]
		if typeof(value) == "Instance" and value:IsA"LuaSourceContainer"then
			debug.setupvalue(func, index, mask)
		end
	end

	local haveSavedEnv, savedThreadEnv = pcall(getfenv, 0)
	setthreadidentity(2)

	local args = table.pack(...)
	local response = table.pack(pcall(sentinel, renv, func, table.unpack(args, 1, args.n)))
	setthreadidentity(level)

	if haveSavedEnv then
		pcall(setfenv, 0, savedThreadEnv)
	end

	for index = 1, #snapshot do
		debug.setupvalue(func, index, snapshot[index])
	end

	if not response[1] then
		error(response[2], 2)
	end
	return table.unpack(response, 2, response.n)
end
end __DARKLUA_BUNDLE_MODULES.c=function()local v=__DARKLUA_BUNDLE_MODULES.cache.c if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.c=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const SecureCall = __DARKLUA_BUNDLE_MODULES.c()

const ReplicatedStorage = game:GetService"ReplicatedStorage"
const Activatables = ReplicatedStorage.Activatables

const Events = ReplicatedStorage.Events
const ClientCall = require(Events).ClientCall

const ClientStatCache = require(ReplicatedStorage.ClientStatCache)
const StatTools2 = require(ReplicatedStorage.StatTools)

const BuffTile = require(ReplicatedStorage.Gui.TileDisplay.BuffTile)
const ClientMonsterTools = require(ReplicatedStorage.ClientMonsterTools)
const LocalPlanters = require(ReplicatedStorage.LocalPlanters).CheckForNearbyHarvestablePlanters
const IsBeesmas = Services.ReplicatedFirst.IsBeesmas.Value

const CameraTools = require(ReplicatedStorage.CameraTools)
const LocalFlyingEntity = require(ReplicatedStorage.LocalFlyingEntity).new

const Quests = require(ReplicatedStorage.Quests)

const activatables_fns = {
	Hives = require(Activatables.Hives),
	NPCs = require(Activatables.NPCs),
	Shops = require(Activatables.Shops),
	Toys = require(Activatables.Toys),
}

const Button= function(kind, text, ...)	
const action = if text then "ButtonText" else "ButtonEffect"
	return SecureCall(activatables_fns[kind][action], Activatables, ...)
end 

const function Cache()	
return debug.getupvalue(ClientStatCache.Get, 1)
end

const StatTools= (setmetatable({}, {
	__index = function(_, name)
		return function(data, ...)			
const fn = (StatTools2 )[name]
			return SecureCall(fn, ReplicatedStorage.ClientStatCache, data or Cache(), ...)
		end
	end,
}) )

const Event= (setmetatable({}, {
	__index = function(_, name)
		return function(...)			
return SecureCall(ClientCall, ReplicatedStorage.ClientStatTools, name, ...)
		end
	end,
}) )

const buffs = debug.getupvalue(BuffTile.GetBuffTile, 1).TilesByTag
const buffs_permanent = debug.getupvalue(BuffTile.GetBuffTile, 2).TilesByTag

const function GetBuffInfo(name, permanent)	
if permanent then
		const tile = buffs_permanent[name]
		if tile then
			return tile.TimerStart, tile.Combo
		end
	else
		const tile = buffs[name]
		if tile then
			return tile.TimerStart, tile.Combo
		end
	end
	return nil, nil
end

const function GetBuffTile(name)	
return buffs[name]
end

const function IsPlayerFrozen()	
return CameraTools.PlayerFrozen
end

const function IsMobReady(mob)	
const cooldown = SecureCall(
		ClientMonsterTools.GetSpawnerCooldown,
		ReplicatedStorage.ClientScripts.Listeners.MonsterListener,
		mob
	)

	if not cooldown then
		return false
	end

	const last = Cache().MonsterTimes[mob]
	const now = workspace:GetServerTimeNow()
	return type(last) ~= "number" or now - last > cooldown
end

const function QuestProgress(
	tasks,
	data,
	start_values,
	name
)	
return SecureCall(
		Quests.GetProgression,
		ReplicatedStorage.Quests,
		Quests.GetProgression,
		tasks,
		data,
		start_values,
		name
	)
end

const function CreateLocalFlyingEntity(
	id,
	pos,
	facing,
	data
)	
return SecureCall(LocalFlyingEntity, ReplicatedStorage.LocalFlyingEntity, id, pos, facing, data)
end

return {
	SecureCall = SecureCall,
	IsBeesmas = IsBeesmas,
	Events = Events,

	Button = Button,
	Cache = Cache,
	StatTools = StatTools,
	Event = Event,

	GetBuffInfo = GetBuffInfo,
	GetBuffTile = GetBuffTile,

	IsPlayerFrozen = IsPlayerFrozen,
	IsMobReady = IsMobReady,

	
	LocalAnimation = ReplicatedStorage.LocalAnimation,
	CreateLocalFlyingEntity = CreateLocalFlyingEntity,
	FlyingEntitiesByID = debug.getupvalue(require(ReplicatedStorage.LocalFlyingEntity).new, 1),

	
	LocalPlanters = LocalPlanters,

	
	ClickManager = ReplicatedStorage.ClickManager,
	LocalCollect = require(ReplicatedStorage.Collectors.LocalCollect),

	
	CameraTools = require(ReplicatedStorage.CameraTools),

	
	CameraCutScenes = require(ReplicatedStorage.CameraTools.CameraCutScenes).ZoomDisplay,

	
	MemoryMatchManager = require(ReplicatedStorage.MemoryMatchManager).SetActiveGame,
	MemoryMatchGameTypes = require(ReplicatedStorage.MemoryMatchGameTypes),

	
	StickerTypes = (debug.getupvalue(require(ReplicatedStorage.Stickers.StickerTypes).GetTypes, 1) ),

	
	Collectors = (debug.getupvalue(require(ReplicatedStorage.Collectors).SyncStats, 1) ),
	NPCData = (debug.getupvalue(require(ReplicatedStorage.NPCs).Get, 1) ),
	QuestData = (debug.getupvalue(Quests.Get, 1) ),
	QuestProgress = QuestProgress,
}
end __DARKLUA_BUNDLE_MODULES.d=function()local v=__DARKLUA_BUNDLE_MODULES.cache.d if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.d=v end return v.c end end do local function __modImpl()
const list= {}

const function Add(name, listener)
	const old = list[name]
	list[name] = listener

	if old then
		pcall(old.Disconnect, old)
	end
end

const function Get(name)	
return list[name]
end

const function Disconnect(name)
	const listener = list[name]
	if listener then
		pcall(listener.Disconnect, listener)
		list[name] = nil
	end
end

const function DisconnectAll()
	for name in list do
		Disconnect(name)
	end
end

return {
	Add = Add,
	Get = Get,
	Disconnect = Disconnect,
	DisconnectAll = DisconnectAll,
}
end __DARKLUA_BUNDLE_MODULES.e=function()local v=__DARKLUA_BUNDLE_MODULES.cache.e if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.e=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Player = __DARKLUA_BUNDLE_MODULES.a()
.LocalPlayer
const Listeners = __DARKLUA_BUNDLE_MODULES.e()



















































































































const character = Player.Character or (Player.CharacterAdded:Wait() )
const humanoid = (character:WaitForChild"Humanoid")
const root = (character:WaitForChild"HumanoidRootPart")

const State= {
	Context = {},
	Active = true,
	Bees = 0,

	Character = character,
	Humanoid = humanoid,
	Root = root,

	ActiveConfig = "default",
	SelectedConfig = "default",
	SelectedProfile = {
		UserId = tostring(Player.UserId),
		Username = Player.Name,
		Autoload = "default",
	},
}

const function died()
	State.SprinklersField = nil
	State.Context.Cancelled = true
end

const function set_state(character)
	const humanoid = (character:WaitForChild"Humanoid")	
const root = (character:WaitForChild"HumanoidRootPart")	
Listeners.Add("died", humanoid.Died:Connect(died))

	State.Character = character
	State.Humanoid = humanoid
	State.Root = root
end

Listeners.Add("died", humanoid.Died:Connect(died))
Listeners.Add("character", Player.CharacterAdded:Connect(set_state))
return State
end __DARKLUA_BUNDLE_MODULES.f=function()local v=__DARKLUA_BUNDLE_MODULES.cache.f if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.f=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const State = __DARKLUA_BUNDLE_MODULES.f()
const Context = State.Context








const Queue= {}
const Fallback= {}
const EnabledTasks= {}

const Priorities= {}
local last_priority = 0

const function find_priority_index(list, target_prio, high, inclusive)	
local low = 1

	while low <= high do
		const mid = bit32.rshift(low + high, 1)
		const mid_prio = list[mid].Priority

		if mid_prio < target_prio or (inclusive and mid_prio == target_prio) then
			low = mid + 1
		else
			high = mid - 1
		end
	end

	return low
end

const function Add(
	name,
	fn,
	fallback,
	skip_conditions,
	priority
)
	const target_queue = if fallback then Fallback else Queue
	const next_prio = priority or (last_priority + 2)

	Priorities[name] = next_prio
	last_priority = next_prio

	const entry = {
		Name = name,
		SkipConditions = skip_conditions,
		Priority = next_prio,
		FN = fn,
	}

	const count = #target_queue
	if count == 0 or target_queue[count].Priority <= next_prio then
		target_queue[count + 1] = entry
		return
	end

	const index = find_priority_index(target_queue, next_prio, count - 1, true)
	table.insert(target_queue, index, entry)
end

const function Remove(name, fallback)
	
	const prio = Priorities[name]
	if not prio then return end
	

	Priorities[name] = nil
	const target_queue= if fallback then Fallback else Queue
	const start_index = find_priority_index(target_queue, prio, #target_queue, false)

	for i = start_index, #target_queue do
		const entry = target_queue[i]
		if entry.Priority ~= prio then
			break
		end

		if entry.Name == name then
			table.remove(target_queue, i)
			break
		end
	end
end

const function Cancel(name, bool, task, cancel_key, set_value)
	if set_value then
		EnabledTasks[name] = bool or nil
	end

	if not task or Context[cancel_key] then
		return
	end

	local cancel	
if bool then
		const prio = Priorities[name]
		cancel = if prio then prio <= task.Priority else nil
	else
		cancel = task.Name == name and Priorities[name] == task.Priority
	end

	if cancel then
		Context[cancel_key] = true
	end
end

const function CancelTask1(name)
	const t1 = State.Task1
	const prio = Priorities[name]

	if t1 and prio and prio < t1.Priority then
		Context.Cancelled = true
	end
end

const function CancelTask2(name)
	const t2 = State.Task2
	const prio = Priorities[name]

	if t2 and prio and not Context.Avoid and prio < (Context.Priority or t2.Priority) then
		Context.Cancelled2 = true
	end
end

return {
	Queue = Queue,
	Fallback = Fallback,
	EnabledTasks = EnabledTasks,
	Priorities = Priorities,

	Add = Add,
	Remove = Remove,
	Cancel = Cancel,
	CancelTask1 = CancelTask1,
	CancelTask2 = CancelTask2,
}
end __DARKLUA_BUNDLE_MODULES.g=function()local v=__DARKLUA_BUNDLE_MODULES.cache.g if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.g=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const State = __DARKLUA_BUNDLE_MODULES.f()
const HttpService = __DARKLUA_BUNDLE_MODULES.a()
.HttpService









const StateConfig= {}
const Defaults= {}
const Sliders= {}
const Actions= {}
const Events= {}

const function values_equal(a, b)	
if a == b then
		return true
	end

	if type(a) ~= "table" or type(b) ~= "table" then
		return false
	end

	for key, value in a do
		if b[key] ~= value then
			return false
		end
	end

	for key in b do
		if a[key] == nil then
			return false
		end
	end
	return true
end

const function GetSliderValue(value, min, max, step)	
const clamped = math.clamp(value, min, max)
	const rounded = if step then math.floor(clamped / step + 0.5) * step else math.floor(clamped)
	return math.clamp(rounded, min, max)
end

const function GenerateDefaults(schema)
	for _, tab in schema do
		const folders= {}

		for _, child in tab.Children do
			if child.Kind == "navbar" then
				for _, folder in child.Children do
					table.insert(folders, folder)
				end
			else
				table.insert(folders, child)
			end
		end

		for _, folder in folders do
			if not folder.Children then
				continue
			end

			for _, item in folder.Children do
				local id				
local default
				
if item.Kind == "slider" then
					id = item.ID
					Sliders[id] = item

					const val = item.Default or item.Min
					const step = if item.Options then item.Options.Step else nil
					default = GetSliderValue(val, item.Min, item.Max, step)
				elseif item.Kind == "dropdown" then
					id = item.ID
					default = item.Default

					if default == nil and item.Options and (item.Options.Multiple or item.Options.Blacklist) then
						default = {}
					end
				elseif item.Kind == "switch" or item.Kind == "textbox" or item.Kind == "colorpicker" then
					id = item.ID
					default = item.Default
				else
					continue
				end

				if default ~= nil then
local _=Defaults[id] == nil					
StateConfig[id] = default
					Defaults[id] = default
				end
			end
		end
	end
end

const function Export()
	const config = {}

	for id, default in Defaults do
		const current = StateConfig[id]

		if not values_equal(current, default) then
			config[id] = current
		end
	end

	return HttpService:JSONEncode(config)
end

const function WriteConfig(name, contents)	
const ok, err = pcall(function()
		
		if not isfolder"atlas"then makefolder"atlas"end
		writefile(`atlas/{name}.json`, contents or Export())
	end)

	return ok, if ok then nil else tostring(err)
end

local pending_save
local changed = false

const function SaveConfig(now, force)	
if pending_save then
		task.cancel(pending_save)
		pending_save = nil
	end

	if now then
		
		changed = changed or force == true
		if not changed then return true, nil end

		const ok, err = WriteConfig(State.ActiveConfig)
		if not ok then return false, err end
		changed = false
	else
		changed = true
		pending_save = task.delay(1, function()
			pending_save = nil
			const ok, err = SaveConfig(true)

			if not ok and err then
				const notify = State.Notify
				if notify then
					notify("Failed to save config", err, { Type = "error" })
				else
					warn(`Failed to save config: {err}`)
				end
			end
		end)
	end

	return true, nil
end

const function RunAction(id, value, old)
	
	const action = Actions[id]
	if not action then return end
	

	const ok, err = pcall(action, value, old)

	if not ok then
		const notify = State.Notify
		if notify then
			notify(`Action Failed: {id}`, tostring(err), { Type = "error" })
		else
			warn(`Config action failed for {id}: {err}`)
		end
	end
end


const function Set(id, value, silent)	
const old = StateConfig[id]
	if values_equal(old, value) then
		return false
	end

	StateConfig[id] = value
	const events_map = Events[id]

	if events_map then
		
		const update = events_map.Update
		if update then update(value) end
		

		for _, listener in events_map.Listeners do
			listener(value)
		end
	end

	if not silent then
		RunAction(id, value, old)

		if Defaults[id] ~= nil then
			SaveConfig()
		end
	end
	return true
end

const function GetUpdateEvent(id)	
const events_map = Events[id]
	return events_map and events_map.Update
end

const function GetEvents(id)	
local events_map = Events[id]
	if events_map then
		return events_map
	else
		const new= { Listeners = {} }
		Events[id] = new
		return new
	end
end

const function BindUpdate(instance, id, update)
	const events = GetEvents(id)
	events.Update = update

	instance.Destroying:Once(function()
		events.Update = nil
	end)
end

const function OnChange(id, fn)
	Actions[id] = fn
end

const function Subscribe(id, fn)
	const listeners = GetEvents(id).Listeners
	table.insert(listeners, fn)

	return function()
		const index = table.find(listeners, fn)
		if index then
			table.remove(listeners, index)
		end
	end
end

return {
	State = StateConfig ,
	Values = StateConfig,
	Defaults = Defaults,
	Sliders = Sliders,
	Events = Events,

	GenerateDefaults = GenerateDefaults,
	GetSliderValue = GetSliderValue,
	SaveConfig = SaveConfig,
	WriteConfig = WriteConfig,
	Export = Export,

	RunAction = RunAction,
	Set = Set,

	GetUpdateEvent = GetUpdateEvent,
	GetEvents = GetEvents,
	BindUpdate = BindUpdate,
	OnChange = OnChange,
	Subscribe = Subscribe,
}
end __DARKLUA_BUNDLE_MODULES.h=function()local v=__DARKLUA_BUNDLE_MODULES.cache.h if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.h=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const Remotes = __DARKLUA_BUNDLE_MODULES.d()

const flower_zones = workspace.FlowerZones 
const FieldNames= {}

const FieldSearch





= {}

const AllFields= {}
const BlueFields= {}
const RedFields= {}
const WhiteFields= {}

const DEFAULT_SIZE_OFFSET = Vector3.new(-5, 0, -5)
const SIZE_OFFSETS= {
	["Ant Field"] = Vector3.new(1, 0, 9),
	["Bamboo Field"] = Vector3.new(-11, 0, -13),
	["Clover Field"] = Vector3.new(-10, 0, -10),
	["Coconut Field"] = Vector3.new(-10, 0, -10),
	["Dandelion Field"] = Vector3.new(-10, 0, -10),
	["Mountain Top Field"] = Vector3.new(-10, 0, -10),
	["Mushroom Field"] = Vector3.new(-10, 0, -10),
	["Pine Tree Forest"] = Vector3.new(-10, 0, -10),
	["Pineapple Patch"] = Vector3.new(-10, 0, -10),
	["Pumpkin Patch"] = Vector3.new(-10, 0, -10),
	["Rose Field"] = Vector3.new(-10, 0, -10),
	["Spider Field"] = Vector3.new(-10, 0, -10),
	["Strawberry Field"] = Vector3.new(-10, 0, -10),
	["Stump Field"] = Vector3.new(-25, 0, -25),
	["Sunflower Field"] = Vector3.new(-10, 0, -10),
}

const DEFAULT_HALF = Vector3.new(5, 100, 5)
const HALF= {
	["Clover Field"] = Vector3.new(0, 100, 5),
	["Blue Flower Field"] = Vector3.new(5, 100, 0),
	["Stump Field"] = Vector3.new(-5, 100, -5),
	["Pepper Patch"] = Vector3.new(5, 100, 15),
}

const SKIP_COLOR_GROUP= {
	["Clover Field"] = true,
	["Cactus Field"] = true,
	["Mountain Top Field"] = true,
}


const BEE_ZONES = {
	{ req = 0, fields = { "Blue Flower Field", "Clover Field", "Dandelion Field", "Sunflower Field", "Mushroom Field" } },
	{ req = 5, fields = { "Bamboo Field", "Spider Field", "Strawberry Field" } },
	{ req = 10, fields = { "Pineapple Patch", "Stump Field" } },
	{ req = 15, fields = { "Pine Tree Forest", "Rose Field", "Cactus Field", "Pumpkin Patch" } },
	{ req = 25, fields = { "Mountain Top Field" } },
	{ req = 35, fields = { "Coconut Field", "Pepper Patch" } },
}

const function Set(name, farming, follow)
	const offset = SIZE_OFFSETS[name] or DEFAULT_SIZE_OFFSET
	const field = flower_zones[name]
	const size = field.Size

	State.Field = field
	State.FieldPosition = field.Position
	State.FieldName = name
	State.FieldSize = Vector3.new(size.X + offset.X, 0, size.Z + offset.Z)

	if farming then
		State.FarmingField = field
		State.FarmingFieldName = name
	end
end

const function Find(pos)	
const px, py, pz = pos.X, pos.Y, pos.Z
	for _, f in FieldSearch do
		const min, max = f.min, f.max
		if px >= min.X and px <= max.X and py >= min.Y and py <= max.Y and pz >= min.Z and pz <= max.Z then
			return f.name
		end
	end
	return nil
end

const function Load()
	table.clear(FieldSearch)
	table.clear(AllFields)

	table.clear(BlueFields)
	table.clear(RedFields)
	table.clear(WhiteFields)

	const bees = Remotes.StatTools.CountBees() or 0
	State.Bees = bees

	for _, zone in BEE_ZONES do
		table.move(zone.fields, 1, #zone.fields, #AllFields + 1, AllFields)
		const req = zone.req

		if bees < req then
			break
		end

		for _, name in zone.fields do
			FieldNames[name] = true

			if not SKIP_COLOR_GROUP[name] then
				const color= flower_zones[name]:FindFirstChild"ColorGroup"				
const group = if color then color.Value else nil

				if group == "Blue" then
					table.insert(BlueFields, name)
				elseif group == "Red" then
					table.insert(RedFields, name)
				else
					table.insert(WhiteFields, name)
				end
			end
		end
	end

	for name in FieldNames do
		const field = flower_zones[name]
		const half = field.Size * 0.5 + (HALF[name] or DEFAULT_HALF)
		const pos = field.Position

		
		table.insert(FieldSearch, {
			name = name,
			min = pos - half,
			max = pos + half,
		})
	end
end

return {
	FieldSearch = FieldSearch,
	FieldNames = FieldNames,
	AllFields = AllFields,

	Set = Set,
	Find = Find,
	Load = Load,

	
	List = function() return FieldNames end,
	ListBlue = function() return BlueFields end,
	ListRed = function() return RedFields end,
	ListWhite = function() return WhiteFields end,
}
end __DARKLUA_BUNDLE_MODULES.i=function()local v=__DARKLUA_BUNDLE_MODULES.cache.i if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.i=v end return v.c end end do local function __modImpl()





return nil
end __DARKLUA_BUNDLE_MODULES.j=function()local v=__DARKLUA_BUNDLE_MODULES.cache.j if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.j=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()











return function(items)
	items.Balloon = {}
end
end __DARKLUA_BUNDLE_MODULES.k=function()local v=__DARKLUA_BUNDLE_MODULES.cache.k if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.k=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()
















return function(items)
	items.Bloom = {}
end
end __DARKLUA_BUNDLE_MODULES.l=function()local v=__DARKLUA_BUNDLE_MODULES.cache.l if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.l=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()











return function(items)
	items.Cloud = {}
end
end __DARKLUA_BUNDLE_MODULES.m=function()local v=__DARKLUA_BUNDLE_MODULES.cache.m if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.m=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()
































return function(items)
	items.DupedIdMap = {}
	items.DupedTokens = {}
	items.DupedBear = {}
	items.DupedSmiley = {}
end
end __DARKLUA_BUNDLE_MODULES.n=function()local v=__DARKLUA_BUNDLE_MODULES.cache.n if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.n=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()












return function(items)
	items.Leaves = {}
	items.Sparkles = {}
	items.AntFire = {}
end
end __DARKLUA_BUNDLE_MODULES.o=function()local v=__DARKLUA_BUNDLE_MODULES.cache.o if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.o=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()






























return function(items)
	items.Mark = {}
	items.PreciseMark = {}
end
end __DARKLUA_BUNDLE_MODULES.p=function()local v=__DARKLUA_BUNDLE_MODULES.cache.p if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.p=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()














































return function(items)
	items.KillTime = {}
	items.Mob = {}

	items.Aphid = {}
	items.StickBug = {}
	items.Snowbear = {}
	items.WindyMob = {}
	items.Commando = {}
end
end __DARKLUA_BUNDLE_MODULES.q=function()local v=__DARKLUA_BUNDLE_MODULES.cache.q if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.q=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()



































































































































return function(items)
	items.Avoid = {}

	
	items.Shower = {}
	items.Bubble = {}
	items.CogSaw = {}
	items.Flame = {}

	items.CrabCoconut = {}
	items.ComboCoconut = {}
	items.Coconut = {}

	items.Precise = {}
	items.PreciseGroup = {}
	items.PreciseCollected = {}

	
	items.Guiding = {}
	items.Fuzzbomb = {}
end
end __DARKLUA_BUNDLE_MODULES.r=function()local v=__DARKLUA_BUNDLE_MODULES.cache.r if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.r=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()




























const function weak_values()	
return (setmetatable({}, { __mode = "v" }) )
end

return function(items)
	items.RbcMobsIdToBucket = weak_values()
	items.GoldCog = weak_values()

	items.Cog = weak_values()
	items.CogTurret = weak_values()
	items.Mech = weak_values()
	items.MegaMech = weak_values()

	items.PartyCog = weak_values()
	items.PartyCogTurret = weak_values()
	items.PartyMech = weak_values()
	items.PartyMegaMech = weak_values()
end
end __DARKLUA_BUNDLE_MODULES.s=function()local v=__DARKLUA_BUNDLE_MODULES.cache.s if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.s=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()
















return function(items)
	items.Sprout = {}
end
end __DARKLUA_BUNDLE_MODULES.t=function()local v=__DARKLUA_BUNDLE_MODULES.cache.t if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.t=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()










































const function create_field_bucket()	
return {
		Token = {},
		PriorityToken = {},
		PriorityTokenLoot = {},
		TreatToken = {},
		TokenLink = {},

		BuffToken = {},
		Petal = {},
	}
end

return function(items)
	const fields = { None = create_field_bucket() }
	for _, field in workspace.FlowerZones:GetChildren() do
		fields[field.Name] = create_field_bucket()
	end

	items.Field = fields
	items.TokensIdMap = {}
	items.Rare = {}
end
end __DARKLUA_BUNDLE_MODULES.u=function()local v=__DARKLUA_BUNDLE_MODULES.cache.u if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.u=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Hooks= (setmetatable({}, { __mode = "k" }) )
















const Items= {} 


const list = {
__DARKLUA_BUNDLE_MODULES.j(),
__DARKLUA_BUNDLE_MODULES.k(),
__DARKLUA_BUNDLE_MODULES.l(),
__DARKLUA_BUNDLE_MODULES.m(),
__DARKLUA_BUNDLE_MODULES.n(),
__DARKLUA_BUNDLE_MODULES.o(),
__DARKLUA_BUNDLE_MODULES.p(),
__DARKLUA_BUNDLE_MODULES.q(),
__DARKLUA_BUNDLE_MODULES.r(),
__DARKLUA_BUNDLE_MODULES.s(),
__DARKLUA_BUNDLE_MODULES.t(),
__DARKLUA_BUNDLE_MODULES.u(),
}

for _, fn in list do
	fn(Items)
end

return {
	Items = Items,
	List = Hooks,
}
end __DARKLUA_BUNDLE_MODULES.v=function()local v=__DARKLUA_BUNDLE_MODULES.cache.v if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.v=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const FieldNames = __DARKLUA_BUNDLE_MODULES.i().FieldNames
const Items = __DARKLUA_BUNDLE_MODULES.v().Items

const SecureCall = __DARKLUA_BUNDLE_MODULES.c()
const ReplicatedStorage = __DARKLUA_BUNDLE_MODULES.a()
.ReplicatedStorage

const Remotes = __DARKLUA_BUNDLE_MODULES.d()
const Cache = Remotes.Cache



























const StateQuests= {
	List = {},
	Priority = {},
	Planters = {},
	Puffshrooms = {},
}

const function npc_enabled(npc, repeatable)
	return npc == "Black Bear" and not repeatable and StateConfig.quest_blackbear
		or npc == "Mother Bear" and StateConfig.quest_motherbear
		or npc == "Panda Bear" and StateConfig.quest_pandabear
		or npc == "Science Bear" and StateConfig.quest_sciencebear
		or npc == "Dapper Bear" and StateConfig.quest_dapperbear
		or npc == "Onett" and StateConfig.quest_onett
		or npc == "Spirit Bear" and StateConfig.quest_spiritbear
		or npc == "Black Bear" and repeatable and StateConfig.quest_blackbear2
		or npc == "Brown Bear" and StateConfig.quest_brownbear
		or npc == "Bucko Bee" and StateConfig.quest_buckobee
		or npc == "Riley Bee" and StateConfig.quest_rileybee
		or npc == "Honey Bee" and StateConfig.quest_honeybee
		or npc == "Polar Bear" and StateConfig.quest_polarbear
		
		or string.find(npc, "Gummy Bear", 1, true) and StateConfig.quest_gummybear
		or string.find(npc, "Bee Bear", 1, true) and StateConfig.quest_beebear
end

const function get_quest_type(task_info)	
if task_info.Type == "Collect Pollen" then
		if task_info.Zone == "Ant Field" then
			return StateConfig.quest_ants and "Ant" or nil
		else
			return if StateConfig.quest_pollen then "Farm" else nil
		end
	elseif task_info.Type == "Collect Goo" then
		if task_info.Zone == "Ant Field" then
			return StateConfig.quest_ants and "Ant" or nil
		else
			return if StateConfig.quest_goo then "Goo" else nil
		end
	elseif task_info.Type == "Defeat Monsters" then
		if string.find(task_info.MonsterType, "Ant", 1, true) then
			return StateConfig.quest_ants and "Ant" or nil
		else
			return if StateConfig.quest_mobs then "Mob" else nil
		end
	elseif task_info.Type == "Collect Tokens" then
		if StateConfig.quest_duped_tokens and task_info.Tag == "Duped Ability" then
			return "Duped"
		elseif StateConfig.quest_rage_tokens and task_info.Tag == "Rage" then
			return "Rage"
		elseif StateConfig.quest_planters and string.find(task_info.Tag, "Planter", 1, true) then
			return "Planter Tokens"
		end
	elseif task_info.Type == "Use Toy" then
		return if StateConfig.quest_toys then "Toy" else nil
	elseif task_info.Type == "Match Pairs" then
		return if StateConfig.quest_memory_match then "Match" else nil
	elseif task_info.Type == "Donate To Wind Shrine" then
		return if StateConfig.quest_windshrine then "Donate" else nil
	elseif task_info.Type == "Craft Ingredients" then
		return if StateConfig.quest_craft then "Craft" else nil
	elseif task_info.Type == "Share Jelly Beans" then
		return if StateConfig.quest_share_beans then "Share" else nil
	elseif task_info.Type == "Defeat Puffshrooms" then
		return if StateConfig.quest_puffs then "Puffshrooms" else nil
	elseif task_info.Type == "Have Total" then
		const tag = task_info.Tag
		if StateConfig.quest_near_blooms and type(tag) == "table" and tag[1] == "Petals" then
			return "Blooms"
		end
	elseif task_info.Type == "Use Items" then
		if task_info.Item == "RoyalJelly" then
			return if StateConfig.quest_rj then "RJ" else nil
		else
			return if StateConfig.quest_items then "Items" else nil
		end
	elseif task_info.Type == "Have Bees" then
		return if StateConfig.quest_level_bees and task_info.Level then "Level" else nil
	elseif task_info.Type == "Collect Items" then
		return if StateConfig.quest_planters and task_info.Source == "Planter" then "Planter Items" else nil
	elseif task_info.Type == "Collect Nectar" then
		return if StateConfig.quest_planters and task_info.NectarType then "Planter Nectar" else nil
	end

	return nil
end

const function Refresh()
	const data = Cache()
	const list, priority = StateQuests.List, StateQuests.Priority
	const planters, puffshrooms = StateQuests.Planters, StateQuests.Puffshrooms

	table.clear(list)
	table.clear(priority)
	table.clear(planters)
	table.clear(puffshrooms)

	for _, v in data.Quests.Active do
		const quest_data = Remotes.QuestData[v.Name]

		if
			quest_data
			and quest_data.NPC
			and not quest_data.Hidden
			and (StateConfig.quest_xmas and quest_data.Theme == "Xmas" or quest_data.Theme ~= "Xmas")
			and npc_enabled(quest_data.NPC, quest_data.Repeatable)
		then
			local tasks = quest_data.Tasks
			const progress = Remotes.QuestProgress(tasks, data, v.StartValues, quest_data.Name)

			if type(tasks) == "function" then
				tasks = SecureCall(tasks, ReplicatedStorage.Quests, data)
			end

			if type(tasks) == "table" then
				for i, task_prog in progress do
					if task_prog[1] >= 1 then
						continue
					end

					const task_info = tasks[i]
					const quest_type = get_quest_type(task_info)

					if not quest_type then
						continue
					end

					local description = task_info.Description
					if type(description) ~= "string" then
						description = SecureCall(description, ReplicatedStorage.Gui.QuestMenu.QuestMenuData, data)
					end
					if type(description) ~= "string" then
						continue
					end

					local display_name = quest_data.DisplayName
					if display_name then
						if type(display_name) ~= "string" then
							display_name = SecureCall(display_name, ReplicatedStorage.Gui.QuestMenu.QuestMenuData, data)
						end
						if type(display_name) ~= "string" then
							continue
						end
					end

					const quest= {
						Type = quest_type,
						Title = display_name or quest_data.Name,
						Description = description,
						Theme = quest_data.Theme,
					}

					if quest_type == "Farm" or quest_type == "Goo" then
						if StateConfig.quest_tools and task_info.Tag then
							const collector = Remotes.Collectors[task_info.Tag]
							if not collector or collector.Restricted then
								continue
							end

							quest.Type = "Tool"
							quest.Tool = task_info.Tag
							table.insert(priority, quest)
							continue
						end

						const is_zone = task_info.Zone and FieldNames[task_info.Zone] ~= nil
						const color = task_info.Color

						if not is_zone and not color then
							continue
						end

						local amount = task_info.Amount
						if type(amount) == "function" then
							amount = SecureCall(amount, ReplicatedStorage.Quests, data)
						end
						if type(amount) ~= "number" then
							continue
						end

						quest.Amount = amount
						quest.NPC = quest_data.NPC

						if is_zone then
							quest.Type2 = "Field"
							quest.Field = task_info.Zone
						elseif color then
							quest.Type2 = "Color"
							quest.Color = color
						end

						table.insert(list, quest)
					elseif quest_type == "Duped" then
						const field = Items.CorruptedField
						if not field then
							continue
						end

						quest.NPC = quest_data.NPC
						quest.Field = field
						table.insert(list, quest)
					elseif quest_type == "Blooms" then
						const field = if (task_info.Tag[3] == "InByColor" or task_info.Tag[3] == "In")
							then task_info.Tag[4]
							else nil

						const color = if field then task_info.Tag[5] else task_info.Tag[3]

						if field and FieldNames[field] then
							quest.Field = field
							quest.NPC = quest_data.NPC
							table.insert(list, quest)
						elseif not field and color then
							quest.Color = color
							quest.NPC = quest_data.NPC
							table.insert(list, quest)
						end
					elseif quest_type == "Items" and string.find(quest.Description, "Feed", 1, true) then
						quest.Type = "Feed"
						quest.Progress = task_prog
						table.insert(priority, quest)
					elseif
						quest_type == "Craft"
						or quest_type == "Share"
						or quest_type == "RJ"
						or quest_type == "Donate"
					then
						quest.Progress = task_prog
						table.insert(priority, quest)
					elseif quest_type == "Puffshrooms" then
						quest.Field = task_info.Zone
						table.insert(puffshrooms, quest)
					elseif quest_type == "Ant" or quest_type == "Rage" or quest_type == "Match" then
						table.insert(priority, quest)
					elseif quest_type == "Mob" then
						quest.MonsterType = task_info.MonsterType
						table.insert(priority, quest)
					elseif quest_type == "Toy" then
						quest.Toy = task_info.Toy
						table.insert(priority, quest)
					elseif quest_type == "Planter Tokens" then
						const field, count = string.gsub(task_info.Tag, "Planter In ", "")
						if FieldNames[field] then
							quest.Field = field
						elseif count == 0 then
							quest.Planter = task_info.Tag
						end

						if quest.Field or quest.Planter then
							table.insert(planters, quest)
						end
					elseif quest_type == "Planter Items" then
						quest.Item = task_info.Item
						table.insert(planters, quest)
					elseif quest_type == "Planter Nectar" then
						quest.NectarType = task_info.NectarType
						quest.Progress = task_prog
						table.insert(planters, quest)
					end
				end
			end
		end
	end
end

return {
	State = StateQuests,
	Refresh = Refresh,
}
end __DARKLUA_BUNDLE_MODULES.w=function()local v=__DARKLUA_BUNDLE_MODULES.cache.w if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.w=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().Values

const State = __DARKLUA_BUNDLE_MODULES.f()
const Context = State.Context

const Services = __DARKLUA_BUNDLE_MODULES.a()
const WaitWhile = Services.WaitWhile

const Remotes = __DARKLUA_BUNDLE_MODULES.d()
const SecureCall = __DARKLUA_BUNDLE_MODULES.c()
const Mask = Services.ReplicatedStorage.Gui.MemoryMatchGui.MemoryMatchGuiTile

const map = {
	Basic = "Memory Match",
	BadgeGuild = "Mega Memory Match",
	Night = "Night Memory Match",
	["35Zone"] = "Extreme Memory Match",
	Winter = "Winter Memory Match",
}





const function get_matches(active_game)	
const slots = active_game.Grid.SlotArray
	const matched = active_game.MatchedTiles
	const revealed = active_game.RevealedTiles

	for i, slot1 in slots do
		if matched[i] then
			continue
		end

		const reward1 = revealed[i]
		if not reward1 then
			continue
		end

		const config = StateConfig[`memorymatch_bl_{active_game.GameType.Name}`]
local _=type(config) == "table"
		
if config[reward1] then
			continue
		end

		for i2, slot2 in slots do
			if i == i2 or matched[i2] then
				continue
			end

			const reward2 = revealed[i2]
			if not reward2 then
				continue
			end

			if reward1 == reward2 then
				const matches = (table.create(2) )
				
if slot1.Tile.Flipped then
					table.insert(matches, slot1)
				elseif slot2.Tile.Flipped then
					table.insert(matches, slot2)
				end

				return matches
			end
		end
	end

	return nil
end

return function()	
const console = State.Console	
const active_game = (debug.getupvalue(Remotes.MemoryMatchManager, 2) )	
const grid = if active_game then active_game.Grid else nil

	if not active_game or not grid then
		console.Error"No active memory match game found"		
return false
	end

	console.Status(true, `Doing {map[active_game.GameType.Name]}: {active_game.Chances} chances remaining`)

	WaitWhile(function()
		return not Context.Cancelled and not grid.InputActive
	end, 4)

	if Context.Cancelled then
		return false
	end

	const num_tiles = active_game.NumTiles
	const slots = grid.SlotArray

	while not Context.Cancelled and active_game.Chances > 0 and grid.Alive do
		console.Status(true, `Doing {map[active_game.GameType.Name]}: {active_game.Chances} chances remaining`)
		const matches = get_matches(active_game)

		if matches then
			for _, slot in matches do
				const button = slot.Tile.Button

				if not button:IsA"ImageButton"then
					console.Error"Invalid slot button"					
return false
				end

				const conns = getconnections(button.Activated)
				for _, conn in conns do
					const fn = conn.Function
					if fn then
						SecureCall(fn, Mask)
					end
				end

				WaitWhile(function()
					return not Context.Cancelled and not grid.InputActive and not active_game.Finished
				end, 4)

				if Context.Cancelled then
					return false
				end

				task.wait(0.15)
			end
		else
			const matched = active_game.MatchedTiles
			const revealed = active_game.RevealedTiles
			local index = math.random(num_tiles)

			while matched[index] or revealed[index] do
				index = math.random(num_tiles)
			end

			const slot = slots[index]
			const button = slot.Tile.Button

			if not button:IsA"ImageButton"then
				console.Error"Invalid slot button"				
return false
			end

			const conns = getconnections(button.Activated)
			for _, conn in conns do
				const fn = conn.Function
				if fn then
					SecureCall(fn, Mask)
				end
			end

			WaitWhile(function()
				return not Context.Cancelled and not grid.InputActive and not active_game.Finished
			end, 4)

			if Context.Cancelled then
				return false
			end

			task.wait(0.15)
		end
	end

	if Context.Cancelled then
		return false
	end

	const rewards = {}
	const rewards_list = table.create(#active_game.MatchedTiles / 2)

	for i in active_game.MatchedTiles do
		const reward = active_game.RevealedTiles[i]
		rewards[reward] = true
	end

	for reward in rewards do
		table.insert(rewards_list, reward)
	end

	console.Status(true, `{map[active_game.GameType.Name]} Rewards: {table.concat(rewards_list, ", ")}`)
	return true
end
end __DARKLUA_BUNDLE_MODULES.x=function()local v=__DARKLUA_BUNDLE_MODULES.cache.x if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.x=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Manager = __DARKLUA_BUNDLE_MODULES.g()
local _=__DARKLUA_BUNDLE_MODULES.h().State
local _=__DARKLUA_BUNDLE_MODULES.w().State
__DARKLUA_BUNDLE_MODULES.i()

const State = __DARKLUA_BUNDLE_MODULES.f()
const Context = State.Context

const Services = __DARKLUA_BUNDLE_MODULES.a()
const RunService = Services.RunService
const Player = Services.LocalPlayer

const MemoryMatch = __DARKLUA_BUNDLE_MODULES.x()
const MinigameLayer = Player.PlayerGui.ScreenGui.MinigameLayer

const Dialog = Player.PlayerGui.ScreenGui.NPC
const Options = Dialog.OptionFrame

const SecureCall = __DARKLUA_BUNDLE_MODULES.c()
const Mask = Player.PlayerGui.Camera.Controllers.NPC

const function DoDialog()	
	
const rbc = false 
	local cancel = not rbc
	local first = rbc

	

	







while Dialog.Visible and RunService.Heartbeat:Wait() do
		if Context.Cancelled then
			return false
		end

		if Options.Visible then
			local option = Options.Option1
			local found_cancel = false

			if cancel then
				for _, v in Options:GetChildren() do
					if v:IsA"TextButton"and v.Visible and string.find(v.Text, "Cancel", 1, true) then
						found_cancel = true
						option = v
						break
					end
				end
			elseif first and string.find(option.Text, "Present", 1, true) and Options.Option2.Visible then
				option = Options.Option2
			end

			if not first or not found_cancel then
				const new_option = if Options.Option3.Visible
					then Options.Option3
					elseif Options.Option2.Visible then Options.Option2
					else nil

				if new_option then
					option = new_option
				end
			end

			const conns = getconnections(option.MouseButton1Click)
			for _, conn in conns do
				const fn = conn.Function
				if fn then
					SecureCall(fn, Mask)
				end
			end
		else
			const conns = getconnections(Dialog.ButtonOverlay.MouseButton1Click)
			for _, conn in conns do
				const fn = conn.Function
				if fn then
					SecureCall(fn, Mask)
				end
			end
		end
	end

	return true
end

Manager.Add("menus", function(context)
	

	












if Dialog.Visible then
		
		

		const ok = DoDialog()
		task.wait(0.25)

		if not ok then
			return false
		end
	end

	if MinigameLayer.Visible then
		for _, match_game in MinigameLayer:GetChildren() do
			if not match_game:IsA"ImageLabel"then
				continue
			end

			const grids = match_game:FindFirstChild"GuiGrid"			
const chances = match_game:FindFirstChild"ChancesFrame"			
const chances_label = if chances then chances:FindFirstChild"CountLabel"else nil

			if
				grids
				and chances_label
				and match_game.Position.Y.Scale ~= 1
				and chances_label:IsA"TextLabel"				
and chances_label.Text ~= "0"
			then
				for _, grid in ipairs(grids:GetChildren()) do
					if grid:FindFirstChild"MemoryMatchGuiSlot"then
						MemoryMatch()

						
						return false
					end
				end
			end
		end
	end

	return true
end)
Manager.EnabledTasks.menus = true

return {
	Dialog = Dialog,
	DoDialog = DoDialog,
}
end __DARKLUA_BUNDLE_MODULES.y=function()local v=__DARKLUA_BUNDLE_MODULES.cache.y if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.y=v end return v.c end end do local function __modImpl()
const Remotes = __DARKLUA_BUNDLE_MODULES.d()
const StarterGui = __DARKLUA_BUNDLE_MODULES.a()
.StarterGui
const Dialog = __DARKLUA_BUNDLE_MODULES.y().Dialog

return function()	if
		not Remotes.Cache()
		or type(debug.getupvalue(Remotes.LocalPlanters, 1)) ~= "table"
		or not getconnections(Dialog.ButtonOverlay.MouseButton1Click)[1].Function
	then
		StarterGui:SetCore("SendNotification", {
			Title = "Warning",
			Text = "Your executor is not supported.",
			Duration = 10,
		})
		return false
	end

	return true
end
end __DARKLUA_BUNDLE_MODULES.z=function()local v=__DARKLUA_BUNDLE_MODULES.cache.z if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.z=v end return v.c end end do local function __modImpl()
const OnChange = __DARKLUA_BUNDLE_MODULES.h().OnChange
const State = __DARKLUA_BUNDLE_MODULES.f()

OnChange("copy_discord", function()
	const notify = State.Notify	
notify("Discord", "Copied the invite! (discord.gg/KevBAZ3SE9)")
	setclipboard"discord.gg/KevBAZ3SE9"
end)

return nil
end __DARKLUA_BUNDLE_MODULES.A=function()local v=__DARKLUA_BUNDLE_MODULES.cache.A if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.A=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const list= {}

const function Cancel(name)
	const t = list[name]
	if t then
		pcall(task.cancel, t)
		list[name] = nil
	end
end

const function Add(name, fn)
	Cancel(name)

	const t = coroutine.create(function()
		const ok, err = pcall(function()
			fn()
			return nil
		end)

		if list[name] == coroutine.running() then
			list[name] = nil
		end

		if not ok then
			const notify = State.Notify			
notify(`Task Failed`, `{name}: {err}`, { Type = "error" })
		end
	end)

	list[name] = t
	task.spawn(t)
end

const function Get(name)	
return list[name]
end

const function CancelAll()
	for name in list do
		Cancel(name)
	end
end

return {
	Add = Add,
	Get = Get,
	Cancel = Cancel,
	CancelAll = CancelAll,
}
end __DARKLUA_BUNDLE_MODULES.B=function()local v=__DARKLUA_BUNDLE_MODULES.cache.B if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.B=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const Context = State.Context

const Services = __DARKLUA_BUNDLE_MODULES.a()
const UserInputService = Services.UserInputService
const Heartbeat = Services.RunService.Heartbeat
const PreRender = Services.RunService.PreRender

const function InAir(character, humanoid)	
if humanoid.Jump then
		return true
	end

	const state = humanoid:GetState()
	return state == Enum.HumanoidStateType.Freefall
		or state == Enum.HumanoidStateType.Landed
		or character:FindFirstChild"Glider"~= nil
end

const function HorizontalDistanceSquared(from, to)	
const dx, dz = to.X - from.X, to.Z - from.Z
	return dx * dx + dz * dz
end

const function Stopped(humanoid)	
return humanoid.Health == 0 or Context.Cancelled == true
end

const function Jump()
	const disabled= {}
	for _, v in getconnections(UserInputService.JumpRequest) do
		table.insert(disabled, v)
		v:Disable()
	end

	
	State.Humanoid.Jump = true
	for _, v in disabled do v:Enable() end
end

const function WaitUntilLanded(character, humanoid)	
const end_time = os.clock() + 4

	while not Stopped(humanoid) and os.clock() < end_time do
		if not InAir(character, humanoid) then
			return true
		end

		Heartbeat:Wait()
	end

	return false
end

const function MoveTowardFor(humanoid, root, target, duration)	
const x, z = target.X, target.Z

	while not Stopped(humanoid) do
		const pos = root.Position
		const dx, dz = x - pos.X, z - pos.Z

		if dx * dx + dz * dz < 16 or duration <= 0 then
			return true
		end

		humanoid:Move(Vector3.new(dx, 0, dz).Unit, false)
		duration -= PreRender:Wait()
	end

	return false
end

const function WalkTo(
	humanoid,
	root,
	target,
	radius,
	spatial,
	next_target,
	route_start_y,
	farm_path
)	
const limit = radius * radius
	const bounded = not route_start_y and not farm_path
	const x, y, z = target.X, target.Y, target.Z
	local elapsed, stuck = 0, 0
	local last = root.Position
	local pos = last

	while not Stopped(humanoid) and not (farm_path and Context.Cancelled2) do
		const dx, dz = x - pos.X, z - pos.Z
		const dy = if spatial then y - pos.Y else 0
		const horizontal = dx * dx + dz * dz

		if horizontal + dy * dy < limit then
			return true
		end

		if next_target and route_start_y and route_start_y > pos.Y + 2 then
			if horizontal > HorizontalDistanceSquared(pos, next_target) then
				return true
			end
		end

		if (bounded and elapsed >= 6) or stuck > 0.1 or horizontal == 0 then
			break
		end

		humanoid:Move(Vector3.new(dx, 0, dz).Unit, false)
		const dt = PreRender:Wait()
		elapsed += dt

		pos = root.Position
		if elapsed > 0.2 and (pos - last).Magnitude < 0.1 then
			stuck += dt
			if not bounded and stuck > 0.1 then
				break
			end
		else
			last = pos
			stuck = 0
		end
	end

	return false
end

return {
	InAir = InAir,
	HorizontalDistanceSquared = HorizontalDistanceSquared,
	Stopped = Stopped,
	Jump = Jump,
	WaitUntilLanded = WaitUntilLanded,

	MoveTowardFor = MoveTowardFor,
	WalkTo = WalkTo,
}
end __DARKLUA_BUNDLE_MODULES.C=function()local v=__DARKLUA_BUNDLE_MODULES.cache.C if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.C=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const Stopped = __DARKLUA_BUNDLE_MODULES.C().Stopped

const Services = __DARKLUA_BUNDLE_MODULES.a()
const UserInputService = Services.UserInputService
const Heartbeat = Services.RunService.Heartbeat
const Player = Services.LocalPlayer

const function is_enabled()	
return UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
end

const function lock_button()	
const gui = Player.PlayerGui
	
	

	for _, name in { "ShiftLockButton", "BottomLeftControl" } do
		const container = gui:FindFirstChild(name)

		if container then
			
			const button = container:FindFirstChild"ShiftLockButton"			
if button and button:IsA"GuiButton"then return button end
		end
	end

	return nil
end

const function ShiftLock(enabled)	
if enabled == is_enabled() then
		return true
	end

	const humanoid = State.Humanoid
	local button = lock_button()

	if not button then
		UserSettings().GameSettings.ControlMode = Enum.ControlMode.MouseLockSwitch
		const end_time = os.clock() + 1

		while not button and os.clock() < end_time and Heartbeat:Wait() do
			if Stopped(humanoid) then
				return false
			end

			button = lock_button()
		end
	end

	if button then
		firesignal(button.MouseButton1Click)
	end

	return false
end

return {
	ShiftLock = ShiftLock,
}
end __DARKLUA_BUNDLE_MODULES.D=function()local v=__DARKLUA_BUNDLE_MODULES.cache.D if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.D=v end return v.c end end do local function __modImpl()
const FindField = __DARKLUA_BUNDLE_MODULES.i().Find

return function(pos, data, bucket, id)	
if data.Field then
		return data.Field
	end

	const field = FindField(pos)

	if not field then

		


bucket[id] = nil
	end

	data.Field = field
	return field
end
end __DARKLUA_BUNDLE_MODULES.E=function()local v=__DARKLUA_BUNDLE_MODULES.cache.E if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.E=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const State = __DARKLUA_BUNDLE_MODULES.f()
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

const Tasks = __DARKLUA_BUNDLE_MODULES.B()
const RunService = __DARKLUA_BUNDLE_MODULES.a()
.RunService

const ShiftLock = __DARKLUA_BUNDLE_MODULES.D().ShiftLock
const GetBuffInfo = __DARKLUA_BUNDLE_MODULES.d()
.GetBuffInfo
const GetField = __DARKLUA_BUNDLE_MODULES.E()

const Items = __DARKLUA_BUNDLE_MODULES.v().Items
const Bubbles = Items.Bubble
const Balloons = Items.Balloon
const Blooms = Items.Bloom
const Flames = Items.Flame

const function face()
	while RunService.Heartbeat:Wait() do
		if State.Status == "farm" then
			const field = State.FieldName
			const field_pos = State.FieldPosition

			if not field or not field_pos then
				continue
			end

			const root = State.Root
			const start_pos = root.Position
			local nearest, nearestd

			const bubbles = StateConfig.face_bubbles
			const gbubbles = StateConfig.face_gbubbles

			if bubbles or gbubbles then
				for i, data in Bubbles do
					if not bubbles and not data.Gold then
						continue
					end

					const pos = data.Position

					if GetField(pos, data, Bubbles, i) ~= field then
						continue
					end

					const dx = pos.X - start_pos.X
					const dz = pos.Z - start_pos.Z
					const distance = dx * dx + dz * dz

					if distance > 36 and not (nearestd and distance <= nearestd) then
						nearest = pos
						nearestd = distance
					end
				end
			end

			const balloons = StateConfig.face_balloons
			const gballoons = StateConfig.face_gballoons

			if (balloons or gballoons) and GetBuffInfo"Tidal Surge"then
				for i, data in Balloons do
					if not balloons and data.Body.BrickColor.Name ~= "Gold" then
						continue
					end

					const pos = data.Body.Position

					if GetField(pos, data, Balloons, i) ~= field then
						continue
					end

					const dx = pos.X - start_pos.X
					const dz = pos.Z - start_pos.Z
					const distance = dx * dx + dz * dz

					if distance > 25 and not (nearestd and distance <= nearestd) then
						nearest = pos
						nearestd = distance
					end
				end
			end

			if StateConfig.face_blooms then
				for i, data in Blooms do
					const pos = data.Position

					if GetField(pos, data, Blooms, i) ~= field then
						continue
					end

					const dx = pos.X - start_pos.X
					const dz = pos.Z - start_pos.Z
					const distance = dx * dx + dz * dz

					if distance > 36 and not (nearestd and distance <= nearestd) then
						nearest = pos
						nearestd = distance
					end
				end
			end

			if StateConfig.face_fires then
				if StateConfig.face_refresh then
					local dont_refresh = false
					local flame

					for pos, data in Flames do
						if not data.Active or data.Dark or GetField(pos, data, Flames, pos) ~= field then
							continue
						end

						const timeleft = data.End - os.clock()
						const dx = pos.X - start_pos.X
						const dz = pos.Z - start_pos.Z
						const distance = dx * dx + dz * dz

						if timeleft > 3 and distance < 900 then
							dont_refresh = true
						end

						if distance > 25 then
							if
								timeleft < 3
								and distance < 900								and (not nearestd or not flame or distance < nearestd)
							then
								flame = true
								nearest = pos
								nearestd = distance
							elseif not nearestd or not flame and distance < nearestd then
								flame = nil
								nearest = pos
								nearestd = distance
							end
						end
					end

					if nearest and flame then
						State.StopDig = nil
					else
						State.StopDig = dont_refresh
					end
				else
					for pos, data in Flames do
						if not data.Active or data.Dark or GetField(pos, data, Flames, pos) ~= field then
							continue
						end

						const dx = pos.X - start_pos.X
						const dz = pos.Z - start_pos.Z
						const distance = dx * dx + dz * dz

						if distance > 25 and not (nearestd and distance <= nearestd) then
							nearest = pos
							nearestd = distance
						end
					end
				end
			end

			if not nearest and StateConfig.face_center then
				const dx = field_pos.X - start_pos.X
				const dz = field_pos.Z - start_pos.Z
				const distance = dx * dx + dz * dz

				if distance > 36 then
					nearest = field_pos
				end
			end

			if StateConfig.face_method == "BodyGyro" then
				local gyro = State.Gyro
				if not gyro or not gyro.Parent then
					gyro = Instance.new"BodyGyro"					State.Gyro = gyro

					gyro.D = 0
					gyro.P = 5000
					gyro.Parent = root
				end

				
if nearest then
					gyro.MaxTorque = Vector3.new(0, math.huge, 0)
					gyro.CFrame = CFrame.new(start_pos, nearest)
				else
					gyro.MaxTorque = Vector3.new(0, 0, 0)
				end
			elseif nearest then
				ShiftLock(true)
				const camera = workspace.CurrentCamera

				camera.CFrame = CFrame.lookAt(
					camera.CFrame.Position,
					Vector3.new(nearest.X, camera.CFrame.Position.Y - 30, nearest.Z)
				)
			end
		else
			const gyro = State.Gyro

			if gyro then
				gyro:Destroy()
				State.Gyro = nil
			else
				State.StopDig = nil
				ShiftLock(false)
			end
		end
	end
end

return function(enabled)
	if enabled and not Tasks.Get"face"then
		Tasks.Add("face", face)
	elseif
		not enabled
		and not StateConfig.face_balloons
		and not StateConfig.face_blooms
		and not StateConfig.face_bubbles
		and not StateConfig.face_center
		and not StateConfig.face_fires
		and not StateConfig.face_gballoons
		and not StateConfig.face_gbubbles
	then
		Tasks.Cancel"face"		
ShiftLock(false)

		State.StopDig = false
		const gyro = State.Gyro

		if gyro then
			gyro:Destroy()
			State.Gyro = nil
		end
	end
end
end __DARKLUA_BUNDLE_MODULES.F=function()local v=__DARKLUA_BUNDLE_MODULES.cache.F if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.F=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const State = __DARKLUA_BUNDLE_MODULES.f()
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

const Listeners = __DARKLUA_BUNDLE_MODULES.e()
const PlayerName = __DARKLUA_BUNDLE_MODULES.a()
.LocalPlayer.Name

const Items = __DARKLUA_BUNDLE_MODULES.v().Items
const Balloons = Items.Balloon

const function added(instance)
	
	const name = instance:WaitForChild("PlayerName", 2)
	if not name or not name:IsA"StringValue"or name.Value ~= PlayerName or not State.Active then return end

	const body = instance:WaitForChild("BalloonBody", 2)
	if not body or not body:IsA"Part"or not State.Active then return end
	

	Balloons[instance] = {
		Body = body,
	}
end

const function removed(instance)
	Balloons[instance] = nil
end

return function(enabled)
	if enabled and not Listeners.Get"balloons1"then
		const balloons = workspace.Balloons:FindFirstChild"FieldBalloons"
		if balloons then
			Listeners.Add("balloons1", balloons.ChildAdded:Connect(added))
			Listeners.Add("balloons2", balloons.ChildRemoved:Connect(removed))
		end
	elseif
		not enabled
		and not StateConfig.balloons
		and not StateConfig.face_balloons
		and not StateConfig.face_gballoons
		and not StateConfig.hide_balloons
	then
		Listeners.Disconnect"balloons1"		
Listeners.Disconnect"balloons2"	
end
end
end __DARKLUA_BUNDLE_MODULES.G=function()local v=__DARKLUA_BUNDLE_MODULES.cache.G if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.G=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Manager = __DARKLUA_BUNDLE_MODULES.g()
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

const StateHooks = __DARKLUA_BUNDLE_MODULES.v()
const Hooks = StateHooks.List
const Blooms = StateHooks.Items.Bloom

const Events = __DARKLUA_BUNDLE_MODULES.d()
.Events
const func_spawn = getconnections(Events.PoppablePlant_Spawn.OnClientEvent)[1].Function
const func_update = getconnections(Events.PoppablePlant_Update.OnClientEvent)[1].Function
const func_remove = getconnections(Events.PoppablePlant_Remove.OnClientEvent)[1].Function

local orig_spawn local orig_update
local orig_remove

const function on_spawn(data, ...)	
const farm = StateConfig.blooms or StateConfig.quest_near_blooms

	if farm or StateConfig.face_blooms then
		Blooms[data.ID] = {
			Position = data.Position,
		}

		if farm then
			Manager.EnabledTasks.blooms = true
			Manager.CancelTask2"blooms"		
end
	end

	if not StateConfig.hide_blooms then
		return orig_spawn(data, ...)
	end
end

const function on_update(...)	
if not StateConfig.hide_blooms then
		return orig_update(...)
	end
end

const function on_remove(id, ...)	
Blooms[id] = nil
	return orig_remove(id, ...)
end

return function(enabled)
	if func_spawn and func_update and func_remove then
		const hooked = isfunctionhooked(func_spawn)

		if not enabled and not StateConfig.face_blooms then
			if hooked then
				for _, func in { func_spawn, func_update, func_remove } do
					restorefunction(func)
					Hooks[func] = nil
				end
			end

			table.clear(Blooms)
		elseif not hooked then
			orig_spawn = hookfunction(func_spawn, newcclosure(on_spawn))
			Hooks[func_spawn] = true

			orig_update = hookfunction(func_update, newcclosure(on_update))
			Hooks[func_update] = true

			orig_remove = hookfunction(func_remove, newcclosure(on_remove))
			Hooks[func_remove] = true
		end
	end
end
end __DARKLUA_BUNDLE_MODULES.H=function()local v=__DARKLUA_BUNDLE_MODULES.cache.H if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.H=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()


const Config = __DARKLUA_BUNDLE_MODULES.h()
const OnChange = Config.OnChange
const StateConfig = Config.State

const State = __DARKLUA_BUNDLE_MODULES.f()
const Context = State.Context

const Manager = __DARKLUA_BUNDLE_MODULES.g()
const EnabledTasks = Manager.EnabledTasks

const FaceToggle = __DARKLUA_BUNDLE_MODULES.F()
const BalloonsToggle = __DARKLUA_BUNDLE_MODULES.G()
const BloomsToggle = __DARKLUA_BUNDLE_MODULES.H()

do 
	OnChange("field", function(value)
		const t1 = State.Task1

		if value and t1 and t1.Name == "setfield" then
			Context.Cancelled = true
		end
	end)

	do 
		const balloons = function(value)
			BalloonsToggle(value)
			FaceToggle(value)
		end

		for _, name in { "face_balloons", "face_gballoons" } do
			OnChange(name, balloons)
		end

		for _, name in { "face_bubbles", "face_gbubbles", "face_center", "face_fires" } do
			OnChange(name, FaceToggle)
		end

		OnChange("face_blooms", function(value)
			BloomsToggle(value)
			FaceToggle(value)
		end)
	end
end

do 
	const simple_tasks = {
		"fuzzbombs",
		"combo",
		"coconuts",
		"showers",
	}

	for _, name in simple_tasks do
		OnChange(name, function(value)
			if not value then
				EnabledTasks[name] = nil
			end
		end)
	end

	const bubbles = function(value)
		if not StateConfig.bubbles and not StateConfig.pop_star then
			EnabledTasks.bubbles = nil
		end
	end

	OnChange("bubbles", bubbles)
	OnChange("pop_star", bubbles)
end

return true
end __DARKLUA_BUNDLE_MODULES.I=function()local v=__DARKLUA_BUNDLE_MODULES.cache.I if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.I=v end return v.c end end do local function __modImpl()
return true
end __DARKLUA_BUNDLE_MODULES.J=function()local v=__DARKLUA_BUNDLE_MODULES.cache.J if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.J=v end return v.c end end do local function __modImpl()
return true
end __DARKLUA_BUNDLE_MODULES.K=function()local v=__DARKLUA_BUNDLE_MODULES.cache.K if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.K=v end return v.c end end do local function __modImpl()
return true
end __DARKLUA_BUNDLE_MODULES.L=function()local v=__DARKLUA_BUNDLE_MODULES.cache.L if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.L=v end return v.c end end do local function __modImpl()
return true
end __DARKLUA_BUNDLE_MODULES.M=function()local v=__DARKLUA_BUNDLE_MODULES.cache.M if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.M=v end return v.c end end do local function __modImpl()
return true
end __DARKLUA_BUNDLE_MODULES.N=function()local v=__DARKLUA_BUNDLE_MODULES.cache.N if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.N=v end return v.c end end do local function __modImpl()
return true
end __DARKLUA_BUNDLE_MODULES.O=function()local v=__DARKLUA_BUNDLE_MODULES.cache.O if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.O=v end return v.c end end do local function __modImpl()
const INDICATOR = "https://www.roblox.com/Thumbs/Asset.ashx?width=420&height=420&assetId=4731371541"
const SETTINGS_ICON = "rbxassetid://10734950309"
const INDENT_ICON = "rbxassetid://10709812485"

local MAIN_COLOR = Color3.fromRGB(41, 74, 122)
const ORIGINAL_COLOR = MAIN_COLOR

const BACKGROUND_COLOR = Color3.fromRGB(21, 22, 23)
const MODAL_BACKGROUND_COLOR = Color3.fromRGB(27, 27, 29)
const TABS_BACK_COLOR = Color3.fromRGB(30, 30, 30)
const MODAL_TABS_BACK_COLOR = Color3.fromRGB(33, 33, 33)
const FOLDER_COLOR = Color3.fromRGB(42, 42, 42)
const OBJECT_COLOR = Color3.fromRGB(52, 53, 56)
const OBJECT_LIGHT_COLOR = Color3.fromRGB(65, 67, 71)

const function AddCorner(parent, radius)
	const corner = Instance.new"UICorner"	
corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
	return corner
end

const function AddListLayout(parent, padding)
	const layout = Instance.new"UIListLayout"	
layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, padding)
	layout.Parent = parent
	return layout
end










const function AddPadding(parent, values)
	const padding = Instance.new"UIPadding"	
if values.Top then    padding.PaddingTop = UDim.new(0, values.Top) end
	if values.Bottom then padding.PaddingBottom = UDim.new(0, values.Bottom) end
	if values.Left then   padding.PaddingLeft = UDim.new(0, values.Left) end
	if values.Right then  padding.PaddingRight = UDim.new(0, values.Right) end
	padding.Parent = parent
	return padding
end


const function CenteredPosition(viewport, size)	
return UDim2.fromOffset(
		math.max(8, (viewport.X - size.X) / 2),
		math.max(8, (viewport.Y - size.Y) / 2)
	)
end

const accent_backgrounds

= setmetatable({}, { __mode = "k" })

const function BindMainColor(instance)
	instance.BackgroundColor3 = MAIN_COLOR
	accent_backgrounds[instance] = true

	instance.Destroying:Once(function()
		accent_backgrounds[instance] = nil
	end)
end

const function SetMainColor(color)
	if color ~= MAIN_COLOR then
		MAIN_COLOR = color

		for instance in accent_backgrounds do
			instance.BackgroundColor3 = color
		end
	end
end

return {
	Indicator = INDICATOR,
	SettingsIcon = SETTINGS_ICON,
	IndentIcon = INDENT_ICON,

	OriginalColor = ORIGINAL_COLOR,
	BackgroundColor = BACKGROUND_COLOR,
	ModalBackgroundColor = MODAL_BACKGROUND_COLOR,
	TabsBackColor = TABS_BACK_COLOR,
	ModalTabsBackColor = MODAL_TABS_BACK_COLOR,
	FolderColor = FOLDER_COLOR,
	ObjectColor = OBJECT_COLOR,
	ObjectLightColor = OBJECT_LIGHT_COLOR,

	MainColor = function()
		return MAIN_COLOR
	end,

	SetMainColor = SetMainColor,
	BindMainColor = BindMainColor,

	AddCorner = AddCorner,
	AddListLayout = AddListLayout,
	AddPadding = AddPadding,
	CenteredPosition = CenteredPosition,

	Tween08 = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Tween10 = TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Tween12 = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	Tween16 = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	LayoutTween = TweenInfo.new(0.08, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
}
end __DARKLUA_BUNDLE_MODULES.P=function()local v=__DARKLUA_BUNDLE_MODULES.cache.P if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.P=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const Field = __DARKLUA_BUNDLE_MODULES.i()

const StateFollow



= {}

Manager.Add("follow", function(context)
	if not StateFollow.Field or not StateFollow.Following then
		const player = workspace:FindFirstChild(StateConfig.follow)
		const root = if player then player:FindFirstChild"HumanoidRootPart"else nil
		const field = if root and root:IsA"BasePart"then Field.Find(root.Position) else nil

		if field and field ~= StateFollow.Field and not StateConfig.follow_fields_bl[field] then
			StateFollow.Field = field
		end
	end

	const field = StateFollow.Field
	if field then
		if not StateConfig.follow_sprinkler_only or State.SprinklersField ~= field then
			if field ~= State.FieldName then
				Field.Set(field, true)
			end

			const console = State.Console			
console.Status(true, "Following player in", field)

			return "farm"
		elseif StateConfig.follow_sprinkler_only then
			context.IgnoreSprinklers = true
		end
	end

	return true
end)

return StateFollow
end __DARKLUA_BUNDLE_MODULES.Q=function()local v=__DARKLUA_BUNDLE_MODULES.cache.Q if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.Q=v end return v.c end end do local function __modImpl()
const function GetUrl(subdomain, t)	
if subdomain == "rewrite.lua" or subdomain == "hivehub.lua" then
		return `https://raw.githubusercontent.com/Chris12089/atlasbss/main/{subdomain}`
	elseif t == "dashboard" then
		return `https://gumtune.net/{subdomain}`
	elseif t == "dashboard_api" then
		return `https://api.gumtune.net/{subdomain}`
	elseif t == "dashboard_websocket" then
		return `wss://api.gumtune.net/websocket/{subdomain}`
	elseif t == "websocket" then
		return `ws://88.99.190.15:8080/{subdomain}`
	else
		return `https://chris12089.github.io/atlas/{subdomain}`
	end
end

const request_fn = request or http_request
const State = __DARKLUA_BUNDLE_MODULES.f()

const function HttpRequest(data, message)	
if not State.Active then
		return nil, nil
	end

	const ok, req = pcall(request_fn, data)
	if not ok or not req then
		const console = State.Console		
console.Error(message, req)
		return nil, nil
	end

	if not req.Success or (req.StatusCode ~= 200 and req.StatusCode ~= 204) then
		const console = State.Console		
console.Error(message, req.StatusCode)

		
		const content_type= if req.Headers then req.Headers["Content-Type"] else nil

		if not content_type or not content_type:find("text/html", 1, true) then
			warn(req.Body or req.StatusMessage)
		end

		return nil, nil
	end

	return req.Body, req.StatusCode
end

return {
	GetUrl = GetUrl,
	Req = HttpRequest,
}
end __DARKLUA_BUNDLE_MODULES.R=function()local v=__DARKLUA_BUNDLE_MODULES.cache.R if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.R=v end return v.c end end do local function __modImpl()
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const StateFollow = __DARKLUA_BUNDLE_MODULES.Q()

const Tasks = __DARKLUA_BUNDLE_MODULES.B()
const FieldNames = __DARKLUA_BUNDLE_MODULES.i().FieldNames

const Integrations = __DARKLUA_BUNDLE_MODULES.R()
const HttpRequest = Integrations.Req
const GetUrl = Integrations.GetUrl

const State = __DARKLUA_BUNDLE_MODULES.f()
const Context = State.Context

const Services = __DARKLUA_BUNDLE_MODULES.a()
const Players = Services.Players
const Player = Services.LocalPlayer
const HttpService = Services.HttpService

local closing
local socket

const function connect()
	const start = os.clock()
	const s, r = pcall(WebSocket.connect, GetUrl(tostring(Player.UserId), "websocket"))

	if not State.Active then
		return false
	end

	const console = State.Console	
if s then
		console.Log("Connected to websocket in", math.floor((os.clock() - start) * 100) / 100, "seconds")
		socket = r
	else
		console.Error("Failed to connect to websocket:", r)
		task.wait(15)

		connect()
		return false
	end

	socket.OnMessage:Connect(function(message)
		
		if not State.Active then return end
		const char = string.sub(message, 1, 1)

		if char == "{" then

			


const ok, content = pcall(HttpService.JSONDecode, HttpService, message)
			if not ok or not content.type then
				return
			end

			if content.type == "farm_field" then
				StateFollow.Following = true

				const t1 = State.Task1
				if t1 and t1.Name == "setfield" then
					Context.Cancelled = true
				end

				if FieldNames[content.field] and StateConfig.follow_fields_bl[content.field] then
					StateFollow.Field = content.field
				end
			elseif content.type == "follow_stop" then
				StateFollow.Following = nil
			elseif content.type == "followed" then
				StateFollow.Followed = content.value
			elseif content.type == "planter_times" then
				
			end

			if socket then
				socket:Send(HttpService:JSONEncode{
					_id = content._id,
					type = "ack",
				})
			end
		elseif char == "g" then
			const json = HttpService:JSONEncode{
				username = "Atlas BSS",
				avatar_url = GetUrl"icon.png",
				embeds = {
					{
						author = {
							name = `{if string.sub(message, 2, 2) == "t" then "Webhook Test" else "Atlas BSS"} - {identifyexecutor()}`,
							icon_url = GetUrl"icon.png",
						},
						image = {
							url = "attachment://image.png",
						},
					},
				},
			}
			
const formData = '--boundary\nContent-Disposition: form-data; name="payload_json"\n\n'
				.. json
				.. "\n"
				.. '--boundary\nContent-Disposition: form-data; name="file[0]"; filename="image.png"\n'
				.. "Content-Type: image/png\n\n"
				.. string.sub(message, 3)
				.. "\n--boundary--"

			HttpRequest({
				Method = "POST",
				Url = StateConfig.webhook_graph_url,
				Headers = { ["Content-Type"] = "multipart/form-data; boundary=boundary" },
				Body = formData,
			}, "Failed to send graph:")
		end
	end)

	socket.OnClose:Connect(function()
		
		socket = nil
		if not State.Active then return end
		console.Warn"Connection to websocket closed"		

		
StateFollow.Field = nil
		StateFollow.Following = nil
		StateFollow.Followed = nil

		const t1 = State.Task1
		if t1 and t1.Name == "setfield" then
			Context.Cancelled = true
		end

		if closing then
			closing = nil
			return
		end

		task.wait(15)
		connect()
	end)

	const saved = StateConfig.follow
	const player = if saved ~= "None" then Players:FindFirstChild(saved) else nil

	const msg = HttpService:JSONEncode{
		type = "follow",
		data = if saved ~= "None" and player and player:IsA"Player"then player.UserId else nil,
	}
	




socket:Send(msg)
	return true
end

const function close()
	if socket then
		closing = true
		socket:Close()
		socket = nil
	end
end

return function(enabled)
	if not enabled then
		Tasks.Cancel"websocket"		
close()
		return
	end

	close()
	Tasks.Cancel"websocket"	
Tasks.Add("websocket", connect)
end
end __DARKLUA_BUNDLE_MODULES.S=function()local v=__DARKLUA_BUNDLE_MODULES.cache.S if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.S=v end return v.c end end do local function __modImpl()
const Utils = __DARKLUA_BUNDLE_MODULES.P()
const OnChange = __DARKLUA_BUNDLE_MODULES.h().OnChange
const Websocket = __DARKLUA_BUNDLE_MODULES.S()

OnChange("enable_websocket", function(value)
	if type(value) == "boolean" then
		Websocket(value)
	end
end)

OnChange("color", function(value)
	if type(value) == "string" then
		Utils.SetMainColor(Color3.fromHex(value))
	end
end)

return true
end __DARKLUA_BUNDLE_MODULES.T=function()local v=__DARKLUA_BUNDLE_MODULES.cache.T if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.T=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const Config = __DARKLUA_BUNDLE_MODULES.h()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const Player = Services.LocalPlayer
const HttpService = Services.HttpService

const DEFAULT = "default"
const AUTOLOAD_PATH = "atlas/_autoload.json"
const OWN_ID = tostring(Player.UserId)


if not isfile(`atlas/{DEFAULT}.json`) then
	const ok, err = Config.WriteConfig(DEFAULT, "{}")
	if not ok then warn(`Failed to create default config: {err}`) end
end


local autoload_map= {}

if isfile(AUTOLOAD_PATH) then
	const ok, raw = pcall(readfile, AUTOLOAD_PATH)

	if ok then
		const ok2, map = pcall(HttpService.JSONDecode, HttpService, raw)
		if ok2 and type(map) == "table" then
			for key, entry in map do
				if type(key) == "string" and key ~= "" and type(entry) == "table" then
					const config, username = entry[1], entry[2]
					if type(config) == "string" and config ~= "" and type(username) == "string" and username ~= "" then
						autoload_map[key] = { config, username }
					end
				end
			end
		end
	end
end

const own_entry = autoload_map[OWN_ID]
const alias = autoload_map[Player.Name]

const function save_autoload_file(map)	
const ok, err = pcall(function()
		writefile(AUTOLOAD_PATH, HttpService:JSONEncode(map))
	end)

	return ok, if ok then nil else tostring(err)
end

if not own_entry or own_entry[2] ~= Player.Name or alias then
	const old = own_entry or alias

	autoload_map[OWN_ID] = {
		if old then old[1] else DEFAULT,
		Player.Name,
	}

	if alias then
		autoload_map[Player.Name] = nil
	end

	
	const ok, err = save_autoload_file(autoload_map)
	if not ok then warn(`Failed to save autoload map: {err}`) end
end

const function GetMap()	
const t = {}
	for _, data in autoload_map do
		table.insert(t, data[2])
	end
	return t
end

const function save_autoload(map)	
const ok, err = save_autoload_file(map)
	if ok then
		autoload_map = map
	end
	return ok, err
end

const function set_autoload_entry(index, entry)	
const map = table.clone(autoload_map)
	map[index] = entry
	return save_autoload(map)
end

const function Add(username)	
if username == "" then
		return false, "Username cannot be empty"
	elseif username == Player.Name then
		return false, "Cannot add your own username"
	elseif autoload_map[username] then
		return false, "Username already added"
	else
		for _, data in autoload_map do
			if data[2] == username then
				return false, "Username already added"
			end
		end
	end

	
	const config = State.SelectedConfig
	const ok, err = set_autoload_entry(username, { config, username })
	if not ok then return false, err end
	

	State.SelectedProfile = {
		UserId = nil,
		Username = username,
		Autoload = config,
	}

	return true, nil
end

const function Delete()	
const selected_profile = State.SelectedProfile
	const index = selected_profile.UserId or selected_profile.Username

	if index == OWN_ID then
		return false, "Cannot delete your own autoload profile"
	end

	
	const ok, err = set_autoload_entry(index, nil)
	if not ok then return false, err end
	

	const own_entry = autoload_map[OWN_ID]
	State.SelectedProfile = {
		UserId = OWN_ID,
		Username = Player.Name,
		Autoload = if own_entry then own_entry[1] else State.ActiveConfig,
	}

	return true, nil
end

const function Select(username)	
for user_id, data in autoload_map do
		if data[2] == username then
			State.SelectedProfile = {
				UserId = user_id,
				Username = username,
				Autoload = data[1],
			}
			return true, nil
		end
	end

	return false, `Autoload not found for {username}`
end

const function Set()	
const config = State.SelectedConfig
	const selected_profile = State.SelectedProfile
	const index = selected_profile.UserId or selected_profile.Username

	
	const ok, err = set_autoload_entry(index, { config, selected_profile.Username })
	if not ok then return false, err end
	

	selected_profile.Autoload = config
	return true, nil
end

const function LoadPlayerConfig(load_config)
	
	const autoload = autoload_map[OWN_ID]
	if not autoload then return end
	

	const config = autoload[1]
	const ok, err = load_config(config)
	if ok then
		State.SelectedProfile.Autoload = config
		State.SelectedConfig = config
		return
	else
		warn(`Failed to load autoload config: {err}`)
	end

	
	const ok2, err2 = load_config(DEFAULT)
	if not ok2 then warn(`Failed to load default config: {err2}`) end
end

const function Redirect(name, replacement)	
const old_map = autoload_map
	local updated
	
for index, entry in old_map do
		if entry and entry[1] == name then
			const map = updated or table.clone(old_map)
			map[index] = { replacement, entry[2] }
			updated = map
		end
	end

	if updated then
		if not isfile(`atlas/{replacement}.json`) then
			return false, "Cannot redirect to a missing config"
		end

		
		const ok, err = save_autoload(updated)
		if not ok then return false, err end
	end

	const selected = State.SelectedProfile
	const ok, err = pcall(delfile, `atlas/{name}.json`)

	if not ok and updated then
		const ok2, err2 = save_autoload(old_map)
		if not ok2 then
			if selected.Autoload == name then
				selected.Autoload = replacement
			end

			return false, `{err}\n{err2}`
		end
	elseif ok and updated and selected.Autoload == name then
		selected.Autoload = replacement
	end

	return ok, if ok then nil else `Failed to delete config file: {err}`
end

return {
	GetMap = GetMap,
	Add = Add,
	Delete = Delete,

	Select = Select,
	Set = Set,

	LoadPlayerConfig = LoadPlayerConfig,
	Redirect = Redirect,
}
end __DARKLUA_BUNDLE_MODULES.U=function()local v=__DARKLUA_BUNDLE_MODULES.cache.U if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.U=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const Config = __DARKLUA_BUNDLE_MODULES.h()

const Autoload = __DARKLUA_BUNDLE_MODULES.U()
const FieldNames = __DARKLUA_BUNDLE_MODULES.i().FieldNames
const HttpService = __DARKLUA_BUNDLE_MODULES.a()
.HttpService

const StateConfig = Config.Values
const Defaults = Config.Defaults
const Sliders = Config.Sliders

const WriteConfig = Config.WriteConfig
const DEFAULT = "default"

const function ListConfigs()	if not isfolder"atlas"then
		return { DEFAULT }
	end

	
	const ok, files = pcall(listfiles, "atlas")
	if not ok or type(files) ~= "table" then return { DEFAULT } end
	

	const names = {}
	for _, path in files do
		const name = path:match"([^/\\]+)%.json$"		
if name and name:sub(1, 1) ~= "_" then
			table.insert(names, name)
		end
	end

	if #names == 0 then
		table.insert(names, DEFAULT)
	end

	return names
end

const function validate_name(name)	
if name:sub(1, 1) == "_" then
		return false, "Config name cannot start with an underscore"
	elseif name:match"[/\\]"then
		return false, "Config name cannot contain slashes"
	elseif name:match"%.json$"then
		return false, "Config name cannot end with .json"
	elseif name == "" then
		return false, "Config name cannot be empty"
	end

	return true, nil
end

const function CreateConfig(name)	
if isfile(`atlas/{name}.json`) then
		return false, "Config already exists"
	end

	
	const ok, err = validate_name(name)
	if not ok then return false, err end

	const ok2, err2 = WriteConfig(name, "{}")
	if not ok2 then return false, err2 end

	State.SelectedConfig = name
	return true, nil
end

const function DeleteConfig(name)	
if name == State.ActiveConfig then
		return false, "Cannot delete the active config"
	end

	
	const path = `atlas/{name}.json`
	if not isfile(path) then return false, "Config file not found" end

	const ok, err = Autoload.Redirect(name, State.ActiveConfig)
	if not ok then return false, err end

	State.SelectedConfig = State.ActiveConfig
	return true, nil
end

const function read_config(name, save)	
	
const path = `atlas/{name}.json`
	if not isfile(path) then return nil, "Config file not found" end
	

	if save then
		
		const saved, err = Config.SaveConfig(true)
		if not saved then return nil, err end
	end

	
	const ok, raw = pcall(readfile, path)
	if not ok then return nil, `Failed to read config file: {raw}` end
	

	return raw, nil
end

const function copy_config(name, new_name)	
const raw, err = read_config(name, name == State.ActiveConfig)

	if raw == nil then
		return false, err
	end

	return WriteConfig(new_name, raw)
end

const function DuplicateConfig(name)	
local new_name = `{name}_copy`
	while isfile(`atlas/{new_name}.json`) do
		new_name = `{new_name}_copy`
	end

	
	const ok, err = copy_config(name, new_name)
	if not ok then return false, err end

	State.SelectedConfig = new_name
	return true, nil
end

const function RenameConfig(old_name, new_name)	
if isfile(`atlas/{new_name}.json`) then
		return false, "Config already exists"
	end

	
	const ok, err = validate_name(new_name)
	if not ok then return false, err end

	const ok2, err2 = copy_config(old_name, new_name)
	if not ok2 then return false, err2 end

	const ok3, err3 = Autoload.Redirect(old_name, new_name)
	if not ok3 then return false, err3 end

	if State.ActiveConfig == old_name then
		State.ActiveConfig = new_name
	end

	State.SelectedConfig = new_name
	return true, nil
end

const function SaveToConfig(name)	
if not isfile(`atlas/{name}.json`) then
		return false, "Config file not found"
	end

	return WriteConfig(name)
end



const function ImportJSON(json_string, loaded_name)	
	
const ok, content = pcall(HttpService.JSONDecode, HttpService, json_string)
	if not ok or type(content) ~= "table" then return false, `Failed to decode JSON: {content}` end
	

	if loaded_name then
		State.ActiveConfig = loaded_name
	end

	const changed





= {}

	for id, default in Defaults do
		const old = StateConfig[id]
		const import= content[id]
		local new = default

		if type(import) == "table" and type(default) == "table" then
			const selected= {}

			for key, value in import do
				if type(key) == "string" and value == true then
					selected[key] = true
				end
			end

			new = selected
		elseif type(import) == "number" and type(default) == "number" and import == import then
			const slider = Sliders[id]
			if slider then
				const step = if slider.Options then slider.Options.Step else nil
				new = Config.GetSliderValue(import, slider.Min, slider.Max, step)
			else
				new = import
			end
		elseif type(import) == "string" and type(default) == "string" then
			if id == "field1" or id == "field2" or id == "field3" then
				if FieldNames[import] then
					new = import
				end
			elseif id ~= "color" or pcall(Color3.fromHex, import) then
				new = import
			end
		elseif type(import) == "boolean" and type(default) == "boolean" then
			new = import
		end

		if Config.Set(id, new, true) then
			table.insert(changed, {
				Id = id,
				Value = new,
				Old = old,
			})
		end
	end

	for _, change in changed do
		task.spawn(Config.RunAction, change.Id, change.Value, change.Old)
	end

	if not loaded_name then
		return Config.SaveConfig(true, true)
	end

	return true, nil
end

const function LoadConfig(name)	
const raw, err = read_config(name, true)

	if raw == nil then
		return false, err
	end

	return ImportJSON(raw, name)
end

return {
	ListConfigs = ListConfigs,
	CreateConfig = CreateConfig,
	DeleteConfig = DeleteConfig,

	DuplicateConfig = DuplicateConfig,
	RenameConfig = RenameConfig,

	SaveToConfig = SaveToConfig,
	ImportJSON = ImportJSON,
	LoadConfig = LoadConfig,
}
end __DARKLUA_BUNDLE_MODULES.V=function()local v=__DARKLUA_BUNDLE_MODULES.cache.V if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.V=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const Config = __DARKLUA_BUNDLE_MODULES.h()
const GetUpdateEvent = Config.GetUpdateEvent
const OnChange = Config.OnChange

const Autoload = __DARKLUA_BUNDLE_MODULES.U()
const Utils = __DARKLUA_BUNDLE_MODULES.V()

const function update_config_labels()
	Config.Set("config_select", State.SelectedConfig, true)
	Config.Set("profile_select", State.SelectedProfile.Username, true)

	const loaded = GetUpdateEvent"config_loaded"	
const profile_current = GetUpdateEvent"profile_current"
	
if loaded and profile_current then
		loaded(`Loaded config: {State.ActiveConfig}`)
		profile_current(`Autoload profile: {State.SelectedProfile.Autoload}`)
	end
end







const function handle_action_result(title, ok, err, options)
	const notify = State.Notify	
if not ok then
		notify("Error", err or "Config action failed", { Type = "error" })
		return
	end

	if options then
		const dropdown_id = options.CloseDropdown
		if dropdown_id then
			const event = Config.Events[dropdown_id]
			const close = if event then event.DropdownClose else nil

			if close then
				close()
			end
		end

		const message = options.Message
		if message then
			notify(title, if type(message) == "string" then message else message(), {
				Type = "success",
			})
		end
	end

	if not (options and options.SkipRefresh) then
		update_config_labels()
	end
end

const function register_action(id, title, action, options)
	OnChange(id, function()
		const ok, err = action()
		handle_action_result(title, ok, err, options)
	end)
end

const function register_input_action(
	id,
	title,
	action,
	options
)
	OnChange(id, function(value)
		if type(value) == "string" then
			const ok, err = action(value)
			handle_action_result(title, ok, err, options)
		end
	end)
end

OnChange("config_select", function(value)
	if type(value) == "string" then
		State.SelectedConfig = value
		update_config_labels()
	end
end)

register_action("config_load", "Config Loaded", function()
	return Utils.LoadConfig(State.SelectedConfig)
end, {
	Message = function()
		return `Loaded config: {State.ActiveConfig}`
	end,
})

register_action("config_duplicate", "Config Duplicated", function()
	return Utils.DuplicateConfig(State.SelectedConfig)
end, { CloseDropdown = "config_select" })

register_action("config_save", "Config Saved", function()
	return Utils.SaveToConfig(State.SelectedConfig)
end, {
	Message = function()
		return `Saved to config: {State.SelectedConfig}`
	end,
})

register_action("config_delete", "Config Deleted", function()
	return Utils.DeleteConfig(State.SelectedConfig)
end, { Message = "Deleted config", CloseDropdown = "config_select" })

register_input_action("config_create", "Config Created", Utils.CreateConfig, { CloseDropdown = "config_select" })

register_input_action("config_rename", "Config Renamed", function(value)
	return Utils.RenameConfig(State.SelectedConfig, value)
end, { CloseDropdown = "config_select" })

register_action("config_export", "Config Exported", function()
	setclipboard(Config.Export())
	return true, nil
end, { Message = "Copied config to clipboard", SkipRefresh = true })

register_input_action("config_import", "Config Imported", function(value)
	return Utils.ImportJSON(value)
end, {
	Message = "Imported config from JSON",
	SkipRefresh = true,
})

register_input_action("profile_select", "Profile Selected", Autoload.Select)
register_input_action("profile_add", "Profile Added", Autoload.Add, { CloseDropdown = "profile_select" })
register_action("profile_set", "Profile Set", Autoload.Set, { Message = "Set config for profile" })

register_action(
	"profile_delete",
	"Profile Deleted",
	Autoload.Delete,
	{ Message = "Deleted autoload profile", CloseDropdown = "profile_select" }
)

return update_config_labels
end __DARKLUA_BUNDLE_MODULES.W=function()local v=__DARKLUA_BUNDLE_MODULES.cache.W if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.W=v end return v.c end end do local function __modImpl()
const Utils = __DARKLUA_BUNDLE_MODULES.P()
const AddCorner = Utils.AddCorner

const TweenService = __DARKLUA_BUNDLE_MODULES.a()
.TweenService
local bar_instance







const function clone_bar()
	if bar_instance then
		return bar_instance:Clone()
	end

	const bar = (Instance.new"Frame")	
bar.Name = "Bar"
	bar.Active = true
	bar.BorderSizePixel = 0
	bar.ClipsDescendants = true
	const corner = AddCorner(bar, 4)
	corner.BottomLeftRadius = UDim.new(0, 0)
	corner.BottomRightRadius = UDim.new(0, 0)
	bar.Size = UDim2.new(1, 0, 0, 25)

	const title = Instance.new"TextLabel"	
title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextColor3 = Color3.new(1, 1, 1)
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Position = UDim2.fromOffset(10, -1.5)
	title.Size = UDim2.new(1, -45, 1, 0)
	title.Parent = bar

	const indicator = Instance.new"ImageButton"	
indicator.BackgroundTransparency = 1
	indicator.Image = Utils.Indicator
	indicator.Rotation = 90
	indicator.Position = UDim2.new(1, -25, 0, 2.5)
	indicator.Size = UDim2.fromOffset(20, 20)
	indicator.Parent = bar

	bar_instance = bar
	return bar:Clone()
end

return function(parent, title, on_toggle, preview_screen)
	const Bar = clone_bar()
	Utils.BindMainColor(Bar)

	const title_label = Bar.TextLabel
	title_label.Text = title

	do 
		const drag = Instance.new"UIDragDetector"		
drag.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
		drag.Parent = Bar

		local drag_start, position_start
		local preview
		
const function clear_drag()
			drag_start = nil
			position_start = nil

			if preview then
				preview:Destroy()
				preview = nil
			end
		end

		if preview_screen then
			parent:GetPropertyChangedSignal"Visible":Connect(function()
				if not parent.Visible then
					clear_drag()
				end
			end)

			preview_screen:GetPropertyChangedSignal"Enabled":Connect(function()
				if not preview_screen.Enabled then
					clear_drag()
				end
			end)

			Bar.Destroying:Once(clear_drag)
		end

		const function get_position(position)			
if drag_start and position_start then
				const delta = position - drag_start
				return position_start + UDim2.fromOffset(delta.X, delta.Y)
			end
			return nil
		end

		drag.DragStart:Connect(function(position)
			clear_drag()
			drag_start = position
			position_start = parent.Position

			if preview_screen then
				const outline = Instance.new"Frame"				
outline.BackgroundTransparency = 1
				outline.AnchorPoint = parent.AnchorPoint
				outline.Position = parent.Position
				outline.Size = parent.Size
				AddCorner(outline, 5)

				const stroke = Instance.new"UIStroke"				
stroke.Color = Color3.fromRGB(170, 195, 235)
				stroke.Thickness = 2
				stroke.Parent = outline

				outline.Parent = preview_screen
				preview = outline
			end
		end)

		drag.DragContinue:Connect(function(position)
			const next_position = get_position(position)
			const target = preview or parent

			if next_position and target.Position ~= next_position then
				target.Position = next_position
			end
		end)

		drag.DragEnd:Connect(function(position)
			const next_position = get_position(position)
			clear_drag()

			if next_position then
				parent.Position = next_position
			end
		end)
	end

	local collapsed = false
	const ui_corner = Bar.UICorner
	const indicator = Bar.ImageButton

	const function SetCollapsed(value)
		
		if collapsed == value then return end
		collapsed = value
		

		TweenService:Create(indicator, Utils.Tween12, {
			Rotation = if collapsed then 180 else 90,
		}):Play()

		ui_corner.BottomLeftRadius = UDim.new(0, if collapsed then 4 else 0)
		ui_corner.BottomRightRadius = UDim.new(0, if collapsed then 4 else 0)
		on_toggle(collapsed)
	end

	indicator.Activated:Connect(function()
		SetCollapsed(not collapsed)
	end)

	Bar.Parent = parent
	return Bar, SetCollapsed
end
end __DARKLUA_BUNDLE_MODULES.X=function()local v=__DARKLUA_BUNDLE_MODULES.cache.X if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.X=v end return v.c end end do local function __modImpl()
const TweenService = __DARKLUA_BUNDLE_MODULES.a()
.TweenService
const CreateBar = __DARKLUA_BUNDLE_MODULES.X()
const Utils = __DARKLUA_BUNDLE_MODULES.P()

const function clamp_size(viewport, minimum_size, size)	const max_width = math.max(120, viewport.X - 16)
	const max_height = math.max(120, viewport.Y - 16)
	const min_width = math.min(minimum_size.X, max_width)
	const min_height = math.min(minimum_size.Y, max_height)

	
	return Vector2.new(
		math.clamp(size.X, min_width, max_width),
		math.clamp(size.Y, min_height, max_height)
	)
end






return function(
	window,
	title,
	viewport,
	initial_size,
	minimum_size,
	options
)
	local expanded_size = clamp_size(viewport.AbsoluteSize, minimum_size, initial_size)
	local collapsed = false

	const function window_size()		
return UDim2.fromOffset(expanded_size.X, if collapsed then 25 else expanded_size.Y)
	end

	const on_size_changed = if options then options.OnSizeChanged else nil
	window.Size = window_size()

	const resize = Instance.new"Frame"	
resize.AnchorPoint = Vector2.new(1, 1)
	resize.BackgroundTransparency = 1
	resize.Position = UDim2.fromScale(1, 1)
	resize.Size = UDim2.fromOffset(20, 20)
	resize.Parent = window

	const Bar, SetCollapsed = CreateBar(window, title, function(is_collapsed)
		collapsed = is_collapsed
		resize.Visible = not collapsed

		const tween = TweenService:Create(window, Utils.Tween10, {
			Size = window_size(),
		})

		tween:Play()
		return tween
	end, if options and options.PreviewDrag then viewport else nil)

	const function SetSize(width, height)		
expanded_size = clamp_size(viewport.AbsoluteSize, minimum_size, Vector2.new(width, height))
		window.Size = window_size()

		
		if on_size_changed then on_size_changed(expanded_size) end
		return expanded_size
	end

	const drag = Instance.new"UIDragDetector"	
drag.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
	drag.Parent = resize

	local drag_start	
local size_start
	
drag.DragStart:Connect(function(position)
		drag_start = position
		size_start = window.AbsoluteSize
	end)

	drag.DragContinue:Connect(function(position)
		const size = size_start + (position - drag_start)
		SetSize(size.X, size.Y)
	end)

	const function GetExpandedSize()		
return expanded_size
	end

	return {
		Bar = Bar,
		SetCollapsed = SetCollapsed,

		SetSize = SetSize,
		GetExpandedSize = GetExpandedSize,
	}
end
end __DARKLUA_BUNDLE_MODULES.Y=function()local v=__DARKLUA_BUNDLE_MODULES.cache.Y if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.Y=v end return v.c end end do local function __modImpl()
const Utils = __DARKLUA_BUNDLE_MODULES.P()
local button_instance

return function(parent, text, position)
	if not button_instance then
		const button = Instance.new"TextButton"		
button_instance = button

		button.AutoButtonColor = true
		button.BackgroundColor3 = Utils.ObjectColor
		button.BackgroundTransparency = 0.35
		button.BorderSizePixel = 0
		button.Font = Enum.Font.GothamBold
		button.TextColor3 = Color3.new(1, 1, 1)
		button.TextSize = 12
		button.Size = UDim2.new(0, 60, 0.8, 0)
		Utils.AddCorner(button, 4)
	end

	const button = button_instance:Clone()
	button.Text = text
	button.Position = position
	button.Parent = parent
	return button
end
end __DARKLUA_BUNDLE_MODULES.Z=function()local v=__DARKLUA_BUNDLE_MODULES.cache.Z if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.Z=v end return v.c end end do local function __modImpl()
const Services = __DARKLUA_BUNDLE_MODULES.a()
const GuiService = Services.GuiService

const Utils = __DARKLUA_BUNDLE_MODULES.P()
const AddCorner = Utils.AddCorner
const AddPadding = Utils.AddPadding
const AddListLayout = Utils.AddListLayout

const SetupWindow = __DARKLUA_BUNDLE_MODULES.Y()
const CreateBarButton = __DARKLUA_BUNDLE_MODULES.Z()

const GAP = 8
local modal_instance

const function clone_modal()
	if not modal_instance then
		const frame = Instance.new"Frame"		
frame.Name = "Modal"
		frame.Active = true
		frame.BackgroundColor3 = Utils.ModalBackgroundColor
		frame.BorderSizePixel = 0
		frame.ClipsDescendants = true
		AddCorner(frame, 4)

		const box = Instance.new"ScrollingFrame"		
box.AutomaticCanvasSize = Enum.AutomaticSize.Y
		box.BackgroundTransparency = 1
		box.BorderSizePixel = 0
		box.CanvasSize = UDim2.new()
		box.ScrollBarThickness = 6
		box.ScrollingDirection = Enum.ScrollingDirection.Y
		box.Size = UDim2.fromScale(1, 1)

		const layout = AddListLayout(box, 4)
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center

		AddPadding(box, { Left = 10, Right = 10, Top = 35, Bottom = 10 })
		box.Parent = frame

		const search = Instance.new"TextBox"		
search.BackgroundColor3 = Utils.ObjectColor
		search.BorderSizePixel = 0
		search.ClearTextOnFocus = true
		search.Font = Enum.Font.GothamBold
		search.TextColor3 = Color3.new(1, 1, 1)
		search.TextSize = 13
		search.PlaceholderText = "Search"
		search.Text = ""
		search.Size = UDim2.fromOffset(150, 20)
		AddCorner(search, 4)
		AddPadding(search, { Bottom = 4 })
		search.Parent = box

		modal_instance = frame
	end

	return (modal_instance 






):Clone()
end


return function(parent, main_window, title, min_size)
	const main = clone_modal()
	const box = main.ScrollingFrame

	const size = Vector2.new(300, if main_window then main_window.AbsoluteSize.Y else 520)
	const window = SetupWindow(main, title, parent, size, min_size or Vector2.new(300, 200))
	const width = window.GetExpandedSize().X

	
	const viewport = parent.AbsoluteSize
	local x = if main_window then main_window.AbsolutePosition.X + main_window.AbsoluteSize.X + GAP else GAP

	if x + width > viewport.X then
		x = math.max(8, viewport.X - width - GAP)
	end

	const y = if main_window then main_window.AbsolutePosition.Y + GuiService:GetGuiInset().Y else GAP
	main.Position = UDim2.fromOffset(x, y)
	main.Parent = parent

	const close_btn = CreateBarButton(window.Bar, "Close", UDim2.new(1, -90, 0, 3.5))
	close_btn.Activated:Once(function()
		main:Destroy()
	end)

	return {
		Instance = main,
		Box = box,
		Bar = window.Bar,
	}
end
end __DARKLUA_BUNDLE_MODULES._=function()local v=__DARKLUA_BUNDLE_MODULES.cache._ if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache._=v end return v.c end end do local function __modImpl()
return {
	{
		Version = "v1.3.0",
		Changes = {
			"Initial release - basically all features are missing",
		},
	},
}
end __DARKLUA_BUNDLE_MODULES.aa=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aa if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aa=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const CreateModal = __DARKLUA_BUNDLE_MODULES._()
const Releases = __DARKLUA_BUNDLE_MODULES.aa()

const function add_row(box, text, heading)
	const label = Instance.new"TextLabel"	
label.AutomaticSize = Enum.AutomaticSize.Y
	label.BackgroundTransparency = 1
	label.Font = if heading then Enum.Font.GothamBold else Enum.Font.GothamMedium
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextSize = if heading then 14 else 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextWrapped = true
	label.Text = text
	label.Size = UDim2.new(1, 0, 0, if heading then 22 else 17)
	label.Parent = box
end

local modal_instance

return function(library)
	if modal_instance then
		modal_instance:Destroy()
		modal_instance = nil
		return
	end

	const modal = CreateModal(library.Screen, library.Main, "Changelogs")
	modal_instance = modal.Instance

	const box = modal.Box
	box.TextBox:Destroy()

	for _, release in Releases do
		add_row(box, release.Version, true)

		for _, change in release.Changes do
			add_row(box, `• {change}`, false)
		end
	end
end
end __DARKLUA_BUNDLE_MODULES.ab=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ab if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ab=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const State = __DARKLUA_BUNDLE_MODULES.f()



return function(title, message, mode)	
local expires_at = 0

	return function(value)		
if (mode == "Enable" and value == false) or (mode == "Disable" and value == true) then
			expires_at = 0
			return true
		end

		const text = if type(message) == "function" then message() else message
		const now = os.clock()

		if now < expires_at then
			expires_at = 0
			return true
		end

		expires_at = now + 4
		const notify = State.Notify		
notify(title, text, { Type = "warning" })
		return false
	end
end
end __DARKLUA_BUNDLE_MODULES.ac=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ac if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ac=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Config = __DARKLUA_BUNDLE_MODULES.h()
const TweenService = __DARKLUA_BUNDLE_MODULES.a()
.TweenService
const Utils = __DARKLUA_BUNDLE_MODULES.P()








const HANDLERS= setmetatable({}, { __mode = "k" })

const function SetVisible(instance, visible, animate)
	const parent = instance.Parent
	const handler = if parent then HANDLERS[parent] else nil

	if handler then
		handler(instance, visible, animate)
	else
		instance.Visible = visible
	end
end

const function Bind(instance, condition, set_visible)
	if not condition then
		return
	end

	const id = condition.Id
	const value = if condition.Value ~= nil then condition.Value else true

	const function update(visible, animate)
		if set_visible then
			set_visible(visible)
		else
			SetVisible(instance, visible, animate)
		end
	end

	if type(id) == "boolean" then
		update(id == value, false)
	else
		update(Config.Values[id] == value, false)
		instance.Destroying:Once(Config.Subscribe(id, function(new_value)
			update(new_value == value, true)
		end))
	end
end

const function Track(box, refresh_folder)
	const transitions= {}

	const function cancel_tween(transition)
		const animation = transition.Animation
		transition.Animation = nil

		if animation then
			animation.Tween:Cancel()
			animation.Tween:Destroy()
		end
	end

	const function FinishTransition(child)
		const transition = transitions[child]
		if not transition then
			return
		end

		transitions[child] = nil
		cancel_tween(transition)

		child.ClipsDescendants = transition.Clipped
		child.Size = transition.Size
		child.Visible = transition.Visible
	end

	HANDLERS[box] = function(child, visible, animate)
		const transition = transitions[child]

		if not animate then
			if transition then
				transition.Visible = visible
				FinishTransition(child)
			elseif child.Visible ~= visible then
				child.Visible = visible
			else
				return
			end
		elseif transition then
			if transition.Visible == visible then
				return
			end

			transition.Visible = visible
		elseif child.Visible ~= visible then
			transitions[child] = {
				Visible = visible,
				Size = child.Size,
				Clipped = child.ClipsDescendants,
			}
		else
			return
		end

		refresh_folder()
	end

	const function GetTargetHeight(child)		
const transition = transitions[child]

		return if transition
			then if transition.Visible then transition.Size.Y.Offset else nil
			else if child.Visible then child.Size.Y.Offset else nil
	end

	const function ApplyPending(animate)
		for child, transition in transitions do
			if not animate or child.Parent ~= box then
				FinishTransition(child)
				continue
			end

			const visible = transition.Visible
			const animation = transition.Animation
			const target = if animation then animation.Visible else child.Visible

			if target == visible then
				if not animation then
					FinishTransition(child)
				end
				continue
			end

			cancel_tween(transition)
			const collapsed = UDim2.new(transition.Size.X.Scale, transition.Size.X.Offset, 0, 0)
			child.ClipsDescendants = true

			if not child.Visible then
				child.Size = collapsed
				child.Visible = true
			end

			const tween = TweenService:Create(child, Utils.LayoutTween, {
				Size = if visible then transition.Size else collapsed,
			})

			tween.Completed:Once(function()
				const current = transition.Animation

				if current and current.Tween == tween and transition.Visible == visible then
					transition.Animation = nil
					tween:Destroy()
					FinishTransition(child)
				end
			end)

			transition.Animation = { Tween = tween, Visible = visible }
			tween:Play()
		end
	end

	box.ChildAdded:Connect(refresh_folder)
	box.ChildRemoved:Connect(function(child)
		if child:IsA"GuiObject"then
			FinishTransition(child)
		end

		refresh_folder()
	end)

	box.Destroying:Once(function()
		HANDLERS[box] = nil
		ApplyPending(false)
	end)

	return {
		GetTargetHeight = GetTargetHeight,
		ApplyPending = ApplyPending,
		FinishTransition = FinishTransition,
	}
end

return {
	Bind = Bind,
	Track = Track,
	SetVisible = SetVisible,
}
end __DARKLUA_BUNDLE_MODULES.ad=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ad if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ad=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const State = __DARKLUA_BUNDLE_MODULES.f()
const Cache = __DARKLUA_BUNDLE_MODULES.d()
.Cache
const TweenService = __DARKLUA_BUNDLE_MODULES.a()
.TweenService

const Config = __DARKLUA_BUNDLE_MODULES.h()const StateConfig = Config.State

const CreateConfirm = __DARKLUA_BUNDLE_MODULES.ac()
const ShowIf = __DARKLUA_BUNDLE_MODULES.ad()
const Utils = __DARKLUA_BUNDLE_MODULES.P()
const AddCorner = Utils.AddCorner

const GROUP_ID = 3982592
local switch_instance
const function clone_switch()
	if not switch_instance then
		const frame = Instance.new"Frame"		
switch_instance = frame

		frame.BackgroundTransparency = 1
		frame.Size = UDim2.new(1, -20, 0, 20)

		const switch = Instance.new"TextButton"		
switch.AutoButtonColor = false
		switch.BackgroundTransparency = 0.4
		switch.BorderSizePixel = 0
		switch.Font = Enum.Font.SourceSans
		switch.TextColor3 = Color3.new(1, 1, 1)
		switch.TextSize = 18
		switch.Size = UDim2.fromOffset(20, 20)
		AddCorner(switch, 4)
		switch.Parent = frame

		const label = Instance.new"TextLabel"		
label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamMedium
		label.TextColor3 = Color3.fromRGB(200, 200, 200)
		label.TextSize = 13
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Position = UDim2.fromOffset(25, 0)
		label.Size = UDim2.fromOffset(0, 20)
		label.Parent = switch
	end

	return (switch_instance 




):Clone()
end

return function(
	parent,
	title,
	id,
	initial_value,
	on_changed,
	options
)
	const instance = clone_switch()
	local enabled = initial_value == true

	const confirm_msg = if options then options.Confirm else nil
	const confirm_on = if options then options.ConfirmOn else nil
	const confirm = if confirm_msg then CreateConfirm(title, confirm_msg, confirm_on) else nil

	const text_btn = instance.TextButton
	Utils.BindMainColor(text_btn)

	const text_label = text_btn.TextLabel
	text_label.Text = title

	const indent = if options then options.Indent else nil
	const tooltip = if options then options.Tooltip else nil
	const settings_action = if options then options.Settings else nil

	if indent then
		const icon = Instance.new"ImageLabel"		
icon.BackgroundTransparency = 1
		icon.Image = Utils.IndentIcon
		icon.Position = UDim2.fromOffset(5, 4)
		icon.Size = UDim2.fromOffset(12, 12)
		icon.Parent = instance
		text_btn.Position = UDim2.fromOffset(22, 0)
	end

	if tooltip then
		const indicator = Instance.new"ImageButton"		
indicator.AutoButtonColor = false
		indicator.BackgroundTransparency = 1
		indicator.Image = "rbxassetid://10723415903"
		indicator.ImageTransparency = 0.5
		indicator.Position = UDim2.new(1, if settings_action then -39 else -15, 0, 2.5)
		indicator.Size = UDim2.fromOffset(15, 15)
		indicator.Parent = instance

		indicator.Activated:Connect(function()
			const notify = State.Notify			
notify(title, tooltip)
		end)
	end

	if settings_action then
		const label_x = if indent then 47 else 25
		const right_inset = if tooltip then 43 else 24
		text_label.Position = UDim2.fromOffset(label_x, 0)
		text_label.Size = UDim2.new(1, -label_x - right_inset, 0, 20)
		text_label.Parent = instance

		const button = Instance.new"TextButton"		
button.AutoButtonColor = false
		button.BackgroundColor3 = Utils.ObjectColor
		button.BackgroundTransparency = 0.35
		button.BorderSizePixel = 0
		button.Text = ""
		button.Position = UDim2.new(1, -13, 0, 0)
		button.Size = UDim2.fromOffset(20, 20)
		AddCorner(button, 4)
		button.Parent = instance

		const image = Instance.new"ImageLabel"		
image.BackgroundTransparency = 1
		image.Image = Utils.SettingsIcon
		image.ImageColor3 = Color3.fromRGB(200, 200, 200)
		image.Position = UDim2.fromOffset(3, 3)
		image.Size = UDim2.fromOffset(14, 14)
		image.Parent = button

		button.Activated:Connect(function()
			Config.RunAction(settings_action)
		end)

		button.MouseEnter:Connect(function()
			TweenService:Create(button, Utils.Tween16, {
				BackgroundColor3 = Utils.ObjectLightColor,
				BackgroundTransparency = 0,
			}):Play()
		end)

		button.MouseLeave:Connect(function()
			TweenService:Create(button, Utils.Tween16, {
				BackgroundColor3 = Utils.ObjectColor,
				BackgroundTransparency = 0.35,
			}):Play()
		end)
	end

	
	const function render() text_btn.Text = if enabled then utf8.char(10003) else "" end
	render()

	const function can_enable()		
if not options then
			return true
		end

		local message
		
if options.Cannon and not StateConfig.cannon then
			message = "You must enable the red cannon"
		elseif options.Bee then
			
			
		


elseif options.Group then
			local joined

			for _, group in Cache().Groups do
				if group == GROUP_ID then
					joined = true
					break
				end
			end

			if not joined then
				message = "You must join the bss group"
			end
		end

		if message then
			const notify = State.Notify			
notify(title, message, { Type = "warning" })
			return false
		end

		return true
	end

	const function set_value(value, notify)
		if enabled == value or value and notify and not can_enable() then
			return
		end

		enabled = value
		render()

		if notify and on_changed then
			on_changed(id, enabled)
		end
	end

	text_btn.Activated:Connect(function()
		const value = not enabled
		if not confirm or confirm(value) then
			set_value(value, true)
		end
	end)

	Config.BindUpdate(instance, id, function(new_value)
		if type(new_value) == "boolean" then
			set_value(new_value)
		end
	end)

	ShowIf.Bind(instance, options and options.ShowIf)
	instance.Parent = parent
	return instance
end
end __DARKLUA_BUNDLE_MODULES.ae=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ae if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ae=v end return v.c end end do local function __modImpl()
const icons= {
	
	{ Name = "Inspire", Icon = "2000457501" },
	{ Name = "Scratch", Icon = "1104415222" },
	{ Name = "Festive Mark", Icon = "6077288982" },

	
	{ Name = "Blue Boost", Icon = "1442863423" },
	{ Name = "Red Boost", Icon = "1442859163" },
	{ Name = "Haste", Icon = "65867881" },
	{ Name = "Focus", Icon = "1629649299" },
	{ Name = "Melody", Icon = "253828517" },
	{ Name = "Baby Love", Icon = "1472256444" },
	{ Name = "Inflate Balloon", Icon = "8083436978" },
	{ Name = "Surprise Party", Icon = "8083943936" },
	{ Name = "Fuzz Bombs", Icon = "4889322534" },
	{ Name = "Pollen Haze", Icon = "4889470194" },
	{ Name = "Target Practice", Icon = "8173559749" },
	{ Name = "Flame Fuel", Icon = "4528208186" },
	{ Name = "Summon Frog", Icon = "4528414666" },
	{ Name = "Pollen Mark", Icon = "2499540966" },
	{ Name = "Honey Mark", Icon = "2499514197" },
	{ Name = "Mark Surge", Icon = "4528379338" },
	{ Name = "Festive Gift", Icon = "1874564120" },
	{ Name = "Inferno", Icon = "4519549299" },
	{ Name = "Triangulate", Icon = "4519523935" },
	{ Name = "Tornado", Icon = "3582519526" },
}

return icons
end __DARKLUA_BUNDLE_MODULES.af=function()local v=__DARKLUA_BUNDLE_MODULES.cache.af if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.af=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Config = __DARKLUA_BUNDLE_MODULES.h()
const CreateModal = __DARKLUA_BUNDLE_MODULES._()
const CreateSwitch = __DARKLUA_BUNDLE_MODULES.ae()

const Tokens = __DARKLUA_BUNDLE_MODULES.af()
local modal_instance

return function(library)
	if modal_instance then
		modal_instance:Destroy()
		modal_instance = nil
		return
	end

	const saved = Config.State.duped_tokens_wl
	const modal = CreateModal(library.Screen, library.Main, "Allowed Duped Tokens")
	modal_instance = modal.Instance

	const box = modal.Box
	const search = box.TextBox

	const switches= {}
	const updates= {}

	for _, token in Tokens do
		const name = token.Name
		const id = `duped_tokens_wl_{name}`
		const enabled = type(saved) == "table" and saved[name] == true

		const switch = CreateSwitch(box, name, id, enabled, function(_id, value)
			const updated = table.clone(Config.State.duped_tokens_wl)
			updated[name] = if value then true else nil
			Config.Set("duped_tokens_wl", updated)
		end)

		updates[name] = Config.GetUpdateEvent(id)
		switches[switch] = string.lower(name)
	end

	search:GetPropertyChangedSignal"Text":Connect(function()
		const text = string.lower(search.Text)

		for switch, name in switches do
			switch.Visible = string.find(name, text, 1, true) ~= nil
		end
	end)

	const unsubscribe = Config.Subscribe("duped_tokens_wl", function(value)
		if type(value) == "table" then
			for name, update in updates do
				update(value[name] == true)
			end
		end
	end)

	modal.Instance.Destroying:Once(function()
		modal_instance = nil
		unsubscribe()
	end)
end
end __DARKLUA_BUNDLE_MODULES.ag=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ag if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ag=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const State = __DARKLUA_BUNDLE_MODULES.f()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const TweenService = Services.TweenService

const ShowIf = __DARKLUA_BUNDLE_MODULES.ad()
const Utils = __DARKLUA_BUNDLE_MODULES.P()
const AddCorner = Utils.AddCorner
const AddPadding = Utils.AddPadding
const AddListLayout = Utils.AddListLayout

local folder_instance
const function clone_folder()
	if not folder_instance then
		const folder = Instance.new"Frame"		
folder_instance = folder

		folder.BackgroundColor3 = Utils.TabsBackColor
		folder.BackgroundTransparency = 1
		folder.BorderSizePixel = 0
		folder.ClipsDescendants = true
		folder.Size = UDim2.new(1, 0, 0, 23)
		AddCorner(folder, 4)

		const header = Instance.new"TextButton"		
header.AutoButtonColor = false
		header.BackgroundColor3 = Utils.FolderColor
		header.BorderSizePixel = 0
		header.ClipsDescendants = true
		header.Size = UDim2.new(1, 0, 0, 23)
		AddCorner(header, 4)
		header.Parent = folder

		const title = Instance.new"TextLabel"		
title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBold
		title.TextColor3 = Color3.fromRGB(200, 200, 200)
		title.TextSize = 13
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Position = UDim2.fromOffset(9, 0)
		title.Size = UDim2.new(1, -38, 1, 0)
		title.Parent = header

		const indicator = Instance.new"ImageLabel"		
indicator.BackgroundTransparency = 1
		indicator.Image = Utils.Indicator
		indicator.Rotation = 180
		indicator.Position = UDim2.new(1, -25, 0, 1)
		indicator.Size = UDim2.fromOffset(20, 20)
		indicator.Parent = header

		const box = Instance.new"Frame"		
box.Name = "Box"
		box.BackgroundTransparency = 1
		box.ClipsDescendants = true
		box.Position = UDim2.fromOffset(0, 21)
		box.Size = UDim2.new(1, 0, 1, -21)
		box.Visible = false
		AddCorner(box, 4)
		AddListLayout(box, 4)
		AddPadding(box, { Top = 12, Left = 12 })
		box.Parent = folder
	end

	return (folder_instance 











):Clone()
end

return function(
	tab,
	title,
	left_parent,
	right_parent,
	options
)
	const instance = clone_folder()
	const box = instance.Box
	const padding = box.UIPadding
	const layout = box.UIListLayout

	const header = instance.TextButton
	const ui_corner = header.UICorner
	const indicator = header.ImageLabel

	const right = if options then options.Right else nil
	const enabled = if options then options.Enabled else nil
	const enabled_when_desktop = if options then options.Enabled_D else nil

	header.TextLabel.Text = title
	instance.Parent = if State.Desktop and right then right_parent else left_parent

	local is_open = false
	const pushed_heights= {}
	setmetatable(pushed_heights, { __mode = "k" })

	const function tween_size(height, closing)
		const tween = TweenService:Create(instance, Utils.LayoutTween, {
			Size = UDim2.new(1, 0, 0, height),
			BackgroundTransparency = if closing then 1 else 0,
		})

		if closing then
			tween.Completed:Once(function(state)
				if state == Enum.PlaybackState.Completed and not is_open then
					box.Visible = false
					ui_corner.BottomLeftRadius = UDim.new(0, 4)
					ui_corner.BottomRightRadius = UDim.new(0, 4)
				end
			end)
		end

		tween:Play()
	end

	local refresh_folder
	
const rows = ShowIf.Track(box, function()
		refresh_folder()
	end)

	const function get_open_height()		
local height = 31+ padding.PaddingTop.Offset + padding.PaddingBottom.Offset
		local visible_count = 0

		for _, child in box:GetChildren() do
			if child:IsA"GuiObject"then
				const target = rows.GetTargetHeight(child)
				if target ~= nil then
					height += pushed_heights[child] or target
					visible_count += 1
				end
			end
		end

		if visible_count > 1 then
			height += (visible_count - 1) * layout.Padding.Offset
		end

		return height
	end

	
	local refresh_pending = false

	refresh_folder = function()
		
		if refresh_pending then return end
		refresh_pending = true

		task.defer(function()
			refresh_pending = false

			if is_open and instance.Parent then
				const height = get_open_height()
				rows.ApplyPending(true)
				tween_size(height)
			else
				rows.ApplyPending(false)
			end
		end)
	end

	const function SetChildHeight(child, height)
		rows.FinishTransition(child)
		pushed_heights[child] = height
		refresh_folder()
	end

	const function SetLayout(desktop)
		instance.Parent = if State.Desktop and right then right_parent else left_parent
	end

	const function SetOpen(open)
		
		if is_open == open then return end
		is_open = open

		if open then
			box.Visible = true
			ui_corner.BottomLeftRadius = UDim.new(0, 0)
			ui_corner.BottomRightRadius = UDim.new(0, 0)
		end

		tween_size(if open then get_open_height() else 23, not open)

		TweenService:Create(indicator, Utils.Tween08, {
			Rotation = if open then 90 else 180,
		}):Play()
	end

	header.Activated:Connect(function()
		SetOpen(not is_open)
	end)

	if enabled or enabled_when_desktop and State.Desktop then
		SetOpen(true)
	end

	local hidden = false
	local filtered = false
	local on_availability_changed
	
const function OnAvailabilityChanged(callback)
		on_availability_changed = callback
	end

	const function IsHidden()		
return hidden
	end

	const function SetFiltered(is_filtered)
		filtered = is_filtered
		instance.Visible = not hidden and not filtered
	end

	ShowIf.Bind(instance, options and options.ShowIf, function(visible)
		const changed = hidden == visible
		hidden = not visible
		instance.Visible = not hidden and not filtered

		if changed and on_availability_changed then
			on_availability_changed()
		end
	end)

	










const Folder= {
		Instance = instance,
		Box = box,
		IsHidden = IsHidden,
		OnAvailabilityChanged = OnAvailabilityChanged,
		SetFiltered = SetFiltered,
		SetLayout = SetLayout,
		SetOpen = SetOpen,
		SetChildHeight = SetChildHeight,
	}

	if tab then
		table.insert(tab.Folders, Folder)
	end
	return Folder
end
end __DARKLUA_BUNDLE_MODULES.ah=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ah if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ah=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Config = __DARKLUA_BUNDLE_MODULES.h()
const EggTypes = __DARKLUA_BUNDLE_MODULES.a()
.ReplicatedStorage.EggTypes

const Remotes = __DARKLUA_BUNDLE_MODULES.d()
const GameTypes = Remotes.MemoryMatchGameTypes
const StickerTypes = Remotes.StickerTypes

const ShowIf = __DARKLUA_BUNDLE_MODULES.ad()
const Utils = __DARKLUA_BUNDLE_MODULES.P()
const CreateModal = __DARKLUA_BUNDLE_MODULES._()
const CreateFolder = __DARKLUA_BUNDLE_MODULES.ah()
const CreateSwitch = __DARKLUA_BUNDLE_MODULES.ae()

const map = {
	Basic = "Memory Match",
	BadgeGuild = "Mega Memory Match",
	Night = "Night Memory Match",
	["35Zone"] = "Extreme Memory Match",
	Winter = "Winter Memory Match",
}

const order = {
	"Basic",
	"BadgeGuild",
	"Night",
	"35Zone",
	"Winter",
}

local modal_instance
return function(library)
	if modal_instance then
		modal_instance:Destroy()
		modal_instance = nil
		return
	end

	const modal = CreateModal(library.Screen, library.Main, "Memory Match Items Blacklist")
	modal_instance = modal.Instance

	const box = modal.Box
	const search = box.TextBox

	const switches= {}
	const updates= {}
	const unsubscribes= {}

	for name, data in GameTypes do
		const display_name = map[name]
		if not display_name then
			continue
		end

		
		const folder = CreateFolder(
			nil,
			display_name,
			box,
			nil,
			if name == "Basic"
				then {
					Enabled = true,
				}
				else nil
		)

		const folder_box = folder.Box
		folder.Instance.BackgroundColor3 = Utils.ModalTabsBackColor
		folder.Instance.LayoutOrder = table.find(order, name) or 10

		const id = `memorymatch_bl_{name}`
		const saved = Config.Values[id]

		for _, pool in data.Pool do
			const item_name = pool.Name
			const item_id = `memorymatch_bl_{name}_{item_name}`
			const enabled = type(saved) == "table" and saved[item_name] == true

			const switch = CreateSwitch(folder_box, item_name, item_id, enabled, function(_id, value)
				const config = Config.Values[id]
local _=type(config) == "table"
				
const updated = table.clone(config)
				updated[item_name] = if value then true else nil
				Config.Set(id, updated)
			end)

			const cat = pool.Prize.Category
			const sticker_type = if cat == "Sticker" then StickerTypes[pool.Prize.Type ] else nil
			const egg_decal = if cat == "Eggs" then EggTypes:FindFirstChild(pool.Prize.Type .. "Icon") else nil

			const image = if sticker_type
				then sticker_type.Image
				elseif egg_decal and egg_decal:IsA"Decal"then egg_decal.Texture
				else nil

			if image then
				const icon = Instance.new"ImageLabel"				
icon.BackgroundTransparency = 1
				icon.Image = image
				icon.Position = UDim2.fromOffset(25, 0)
				icon.Size = UDim2.fromOffset(20, 20)
				icon.Parent = switch

				const label = switch.TextButton.TextLabel
				label.Position = UDim2.fromOffset(50, 0)
			end

			switches[switch] = string.lower(pool.Prize.Type) .. string.lower(name)
			updates[item_name] = Config.GetUpdateEvent(item_id)
		end

		const unsubscribe = Config.Subscribe(id, function(value)
			if type(value) == "table" then
				for item_name, update in updates do
					update(value[item_name] == true)
				end
			end
		end)

		table.insert(unsubscribes, unsubscribe)
	end

	search:GetPropertyChangedSignal"Text":Connect(function()
		const text = string.lower(search.Text)

		for switch, name in switches do
			ShowIf.SetVisible(switch, string.find(name, text, 1, true) ~= nil, false)
		end
	end)

	modal.Instance.Destroying:Once(function()
		modal_instance = nil
		for _, unsubscribe in unsubscribes do
			unsubscribe()
		end
	end)
end
end __DARKLUA_BUNDLE_MODULES.ai=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ai if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ai=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const State = __DARKLUA_BUNDLE_MODULES.f()
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().Values

const Remotes = __DARKLUA_BUNDLE_MODULES.d()
const GetBuffInfo = Remotes.GetBuffInfo






















const List= {
	{ Name = "Gumdrops", DefaultInterval = 2, Seconds = 2 },
	{ Name = "Stinger", DefaultInterval = 30, Seconds = 10 },
	{ Name = "Enzymes", DefaultInterval = 10 },
	{ Name = "Glue", DefaultInterval = 10 },
	{ Name = "Oil", DefaultInterval = 10 },
	{ Name = "Snowflake", DefaultInterval = 3, Seconds = 3 },
	{ Name = "Blue Extract", DefaultInterval = 10 },
	{ Name = "Red Extract", DefaultInterval = 10 },
	{ Name = "Jelly Beans", DefaultInterval = 1 },
	{ Name = "Cloud Vial", DefaultInterval = 3 },
	{ Name = "Tropical Drink", DefaultInterval = 10 },
	{ Name = "Purple Potion", DefaultInterval = 15 },
	{ Name = "Super Smoothie", DefaultInterval = 20 },
}

const function EggType(name)	
return (string.gsub(name, " ", ""))
end

const function ConfigPrefix(name)	
return "materials_" .. string.lower(EggType(name))
end

const materials = {}
for i, material in List do
	const prefix = ConfigPrefix(material.Name)

	materials[i] = {
		Name = material.Name,
		EggType = EggType(material.Name),
		Seconds = if material.Seconds then 1 else 60,
		DefaultInterval = material.DefaultInterval,

		Enabled = prefix,
		Interval = prefix .. "_interval",
		UseAfterInterval = prefix .. "_after_interval",

		StarSaw = prefix .. "_star_saw",
		Pop = prefix .. "_pop",
		Scorch = prefix .. "_scorch",
		Gummy = prefix .. "_gummy",
	}
end

const function has_item_buff(name)	
if name == "Cloud Vial" then
		return GetBuffInfo"Cloud Boost"~= nil or GetBuffInfo"Cloud Boost+"~= nil
	elseif name == "Snowflake" then
		return GetBuffInfo"Cool Breeze"~= nil
	end

	return GetBuffInfo(name) ~= nil
end










const function Run(
	_context,
	options,
	cache,
	digital
)	
const data = cache or Remotes.Cache()
	const times = data.PlayerActiveTimes

	const use_config = StateConfig.materials and not (options and options.Skip)
	const has_star_saw = data.Abilities and data.Abilities["Star Saw"] ~= nil

	const now = workspace:GetServerTimeNow()
	local pop, scorch, gummy
	
for _, material in materials do
		if (data.Eggs[material.EggType] or 0) <= 0 then
			continue
		end

		const name = material.Name
		const last = times[name]

		const elapsed = if last then now - last else math.huge
		local use = false

		if name == "Gumdrops" and elapsed > 2.5 then
			use = (options and options.Gumdrops) or GetBuffInfo"Unlimited Gumdrops"~= nil
		elseif name == "Stinger" and options then
			use = (options.Stingers and elapsed > 29) or (options.StarSaw and has_star_saw and elapsed > 10)
		elseif name == "Enzymes" and options then
			use = options.Enzymes and elapsed > 600
		elseif name == "Oil" and options then
			use = options.Oil and elapsed > 600
		end

		if not use and use_config and StateConfig[material.Enabled] then
			const saved = StateConfig[material.Interval]
			const interval = if type(saved) == "number" then saved else material.DefaultInterval

			const interval_seconds = interval * material.Seconds
			use = if StateConfig[material.UseAfterInterval] then elapsed >= interval_seconds else nil

			
			const star_saw = name == "Stinger" and has_star_saw
				and StateConfig[material.StarSaw] == true

			const when_pop = StateConfig[material.Pop] == true
			const when_scorch = StateConfig[material.Scorch] == true
			const when_gummy = StateConfig[material.Gummy] == true

			if
				not use
				and elapsed >= (if star_saw then 10 else interval_seconds)
				and (star_saw or when_pop or when_scorch or when_gummy)
			then
				if pop == nil then
					pop = GetBuffInfo"Pop Star Aura"~= nil
					scorch = GetBuffInfo"Scorching Star Aura"~= nil
					gummy = GetBuffInfo"Gummy Star Aura"~= nil
				end

				if star_saw then
					use = pop or scorch or gummy
				elseif (when_pop and pop) or (when_scorch and scorch) or (when_gummy and gummy) then
					use = not has_item_buff(name)
				end
			end
		end

		if use then
			const console = State.Console			
console.Log("Using material:", name)

			Remotes.Event.PlayerActivesCommand{ Name = name }			
times[name] = now
		end
	end

	return true
end

return {
	List = List,
	EggType = EggType,
	ConfigPrefix = ConfigPrefix,
	Run = Run,
}
end __DARKLUA_BUNDLE_MODULES.aj=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aj if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aj=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()


const function tab(
	title,
	icon,
	children
)	
return {
		Kind = "tab",
		Title = title,
		Icon = icon,
		Children = children,
	}
end

const function nav_bar(title, children)	
return {
		Kind = "navbar",
		Title = title,
		Children = children,
	}
end



const function folder(
	title,
	children,
	options
)	
return {
		Kind = "folder",
		Title = title,
		Children = children,
		Options = options,
	}
end

const function space(height)	
return {
		Kind = "space",
		Height = height,
	}
end


const function label(text, id, options)	
return {
		Kind = "label",
		Text = text,
		ID = id,
		Options = options,
	}
end



const function button(title, id, options)	
return {
		Kind = "button",
		Title = title,
		ID = id,
		Options = options,
	}
end




const function switch(title, id, default, options)	
return {
		Kind = "switch",
		Title = title,
		ID = id,
		Default = default,
		Options = options,
	}
end




const function dropdown(
	title,
	id,
	values,
	default,
	options
)	
return {
		Kind = "dropdown",
		Title = title,
		ID = id,
		Values = values,
		Default = default,
		Options = options,
	}
end



const function slider(
	title,
	id,
	min,
	max,
	default,
	options
)	
return {
		Kind = "slider",
		Title = title,
		ID = id,
		Min = min,
		Max = max,
		Default = default,
		Options = options,
	}
end


const function textbox(
	title,
	id,
	default,
	options
)	
return {
		Kind = "textbox",
		Title = title,
		ID = id,
		Default = default,
		Options = options,
	}
end


const function colorpicker(
	title,
	id,
	default,
	options
)	
return {
		Kind = "colorpicker",
		Title = title,
		ID = id,
		Default = default,
		Options = options,
	}
end

return {
	Tab = tab,
	NavBar = nav_bar,
	Folder = folder,
	Space = space,
	Label = label,
	Button = button,
	Switch = switch,
	Dropdown = dropdown,
	Slider = slider,
	TextBox = textbox,
	ColorPicker = colorpicker,
}
end __DARKLUA_BUNDLE_MODULES.ak=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ak if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ak=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const UI = __DARKLUA_BUNDLE_MODULES.ak()
const Materials = __DARKLUA_BUNDLE_MODULES.aj()

const passives = {
	{ Suffix = "pop", Name = "Pop Star" },
	{ Suffix = "scorch", Name = "Scorching Star" },
	{ Suffix = "gummy", Name = "Gummy Star" },
}

const folders= {}

for _, material in Materials.List do
	const name = material.Name
	const prefix = Materials.ConfigPrefix(name)
	const unit = if material.Seconds then "secs" else "mins"

	const controls= {
		UI.Switch(name, prefix, false),
		UI.Slider(`Interval ({unit})`, prefix .. "_interval", material.Seconds or 1, 60, material.DefaultInterval, {
			Scale = true,
		}),
		UI.Switch("Use After Interval", prefix .. "_after_interval", false),
	}

	if name == "Stinger" then
		
		table.insert(controls, UI.Switch("Auto Star Saw", prefix .. "_star_saw", false, {
			Tooltip = "Uses stingers when you have Star Saw and another SSA passive active.",
		}))
	else
		for _, passive in passives do
			table.insert(controls, UI.Switch("Use When " .. passive.Name, `{prefix}_{passive.Suffix}`, false))
		end
	end

	table.insert(folders, UI.Folder(name, controls))
end

return UI.Tab("Materials", "", folders)
end __DARKLUA_BUNDLE_MODULES.al=function()local v=__DARKLUA_BUNDLE_MODULES.cache.al if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.al=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Config = __DARKLUA_BUNDLE_MODULES.h()
const GetSliderValue = Config.GetSliderValue

const ShowIf = __DARKLUA_BUNDLE_MODULES.ad()
const Utils = __DARKLUA_BUNDLE_MODULES.P()
const AddCorner = Utils.AddCorner

const TEXT_BOX_WIDTH = 56
local slider_instance

const function clone_slider()
	if not slider_instance then
		const frame = Instance.new"Frame"		
slider_instance = frame

		frame.BackgroundColor3 = Utils.ObjectColor
		frame.BorderSizePixel = 0
		frame.Size = UDim2.new(1, -15, 0, 20)
		AddCorner(frame, 4)

		const indicator = Instance.new"Frame"		
indicator.BackgroundColor3 = Utils.ObjectLightColor
		indicator.BorderSizePixel = 0
		indicator.Size = UDim2.fromOffset(0, 20)
		AddCorner(indicator, 4)
		indicator.Parent = frame

		const title = Instance.new"TextLabel"		
title.Name = "Title"
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBold
		title.TextColor3 = Color3.fromRGB(200, 200, 200)
		title.TextSize = 13
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Position = UDim2.new(0, 0, 0.5, -10)
		title.Size = UDim2.fromOffset(0, 20)
		title.Parent = frame

		const value = title:Clone()
		value.Name = "Value"
		value.TextXAlignment = Enum.TextXAlignment.Right
		value.Text = "0"
		value.Position = UDim2.new(1, -50, 0.5, -10)
		value.Size = UDim2.fromOffset(45, 20)
		value.Parent = frame

		const drag_frame = Instance.new"Frame"		
drag_frame.Name = "Drag"
		drag_frame.BackgroundTransparency = 1
		drag_frame.Size = UDim2.fromScale(1, 1)
		drag_frame.Parent = frame

		const drag = Instance.new"UIDragDetector"		
drag.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
		drag.DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine
		drag.Parent = drag_frame

		const input = Instance.new"TextBox"		
input.BackgroundColor3 = Utils.ObjectLightColor
		input.BorderSizePixel = 0
		input.ClearTextOnFocus = false
		input.Font = title.Font
		input.TextColor3 = title.TextColor3
		input.TextSize = title.TextSize
		input.Size = UDim2.fromOffset(TEXT_BOX_WIDTH - 4, 16)
		input.Position = UDim2.new(1, -TEXT_BOX_WIDTH + 2, 0, 2)
		AddCorner(input, 4)
		input.Parent = frame
	end

	return (slider_instance 










):Clone()
end

return function(
	parent,
	title,
	id,
	min,
	max,
	initial_value,
	on_changed,
	options
)
	const instance = clone_slider()
	const indicator = instance.Frame
	const value_label = instance.Value

	const drag_frame = instance.Drag
	const text_box = instance.TextBox

	const title_label = instance.Title
	title_label.Text = `   {title}`

	const indent = if options then options.Indent else nil
	const scale = if options then options.Scale else nil
	const step = if options then options.Step else nil

	local current_value	
local current_ratio = 0

	const function apply_indicator_size()
		if scale then
			indicator.Size = UDim2.new(current_ratio, drag_frame.Size.X.Offset * current_ratio, 0, 20)
		else
			indicator.Size = UDim2.fromOffset(current_ratio * drag_frame.AbsoluteSize.X, 20)
		end
	end

	const function set_value(value, notify)
		
		const rounded = GetSliderValue(value, min, max, step)
		if rounded == current_value then return end
		

		current_value = rounded
		value_label.Text = tostring(rounded)
		text_box.Text = value_label.Text

		const ratio = if rounded == max then 1 else math.clamp((rounded - min) / (max - min), 0, 1)
		current_ratio = ratio
		apply_indicator_size()

		if notify and on_changed then
			on_changed(id, rounded)
		end
	end

	const drag = drag_frame.UIDragDetector
	local drag_start, size_start

	drag.DragStart:Connect(function()
		drag_start = drag_frame.AbsolutePosition.X
		size_start = drag_frame.AbsoluteSize.X
	end)

	drag.DragContinue:Connect(function(position)
		if drag_start and size_start and size_start > 0 then
			const progress = math.clamp((position.X - drag_start) / size_start, 0, 1)
			set_value(min + progress * (max - min), true)
		end
	end)

	text_box.FocusLost:Connect(function()
		const value = tonumber(text_box.Text)
		if value and math.abs(value) < math.huge then
			set_value(value, true)
		end
		text_box.Text = value_label.Text
	end)

	if not scale then
		drag_frame:GetPropertyChangedSignal"AbsoluteSize":Connect(apply_indicator_size)
	end
	set_value(initial_value)

	if not (options and options.NoTextBox) then
		const function update_textbox(new_value)
			const show = new_value == true
			drag_frame.Size = UDim2.new(1, if show then -TEXT_BOX_WIDTH - 2 else 0, 1, 0)

			value_label.Visible = not show
			text_box.Visible = show
			apply_indicator_size()
		end

		update_textbox(Config.State.slider_text_boxes)
		instance.Destroying:Once(Config.Subscribe("slider_text_boxes", update_textbox))
	end

	Config.BindUpdate(instance, id, function(new_value)
		if type(new_value) == "number" then
			set_value(new_value)
		end
	end)

	local row= instance
	if indent then
		row = Instance.new"Frame"		
row.BackgroundTransparency = 1
		row.Size = instance.Size

		const icon = Instance.new"ImageLabel"		
icon.BackgroundTransparency = 1
		icon.Image = Utils.IndentIcon
		icon.Position = UDim2.fromOffset(5, 4)
		icon.Size = UDim2.fromOffset(12, 12)
		icon.Parent = row

		instance.Position = UDim2.fromOffset(22, 0)
		instance.Size = UDim2.new(1, -22, 1, 0)
		instance.Parent = row
	end

	ShowIf.Bind(row, options and options.ShowIf)
	row.Parent = parent
	return row
end
end __DARKLUA_BUNDLE_MODULES.am=function()local v=__DARKLUA_BUNDLE_MODULES.cache.am if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.am=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Config = __DARKLUA_BUNDLE_MODULES.h()
const Materials = __DARKLUA_BUNDLE_MODULES.aj()
const Folders = __DARKLUA_BUNDLE_MODULES.al().Children
const EggTypes = __DARKLUA_BUNDLE_MODULES.a()
.ReplicatedStorage.EggTypes

const CreateModal = __DARKLUA_BUNDLE_MODULES._()
const CreateSlider = __DARKLUA_BUNDLE_MODULES.am()
const CreateSwitch = __DARKLUA_BUNDLE_MODULES.ae()

const Utils = __DARKLUA_BUNDLE_MODULES.P()
const AddListLayout = Utils.AddListLayout

const GAP = 4
local modal_instance
const function set_value(id, value, silent)
	Config.Set(id, value, silent)
end

return function(library)
	if modal_instance then
		modal_instance:Destroy()
		modal_instance = nil
		return
	end

	const modal = CreateModal(library.Screen, library.Main, "Materials")
	modal_instance = modal.Instance

	const box = modal.Box
	const search = box.TextBox

	const groups = {}

	for i, folder in Folders do
		const material = Materials.List[i]
		const children = folder.Children

		if not children or #children == 0 then
			continue
		end

		const divider = Instance.new"Frame"		
divider.BackgroundColor3 = Utils.ObjectColor
		divider.BorderSizePixel = 0
		divider.Size = UDim2.new(1, -20, 0, 2)
		divider.Visible = i ~= 1
		divider.Parent = box

		const group = Instance.new"Frame"		
group.BackgroundTransparency = 1
		group.Size = UDim2.new(1, -20, 0, #children * (20 + GAP) - GAP)
		AddListLayout(group, GAP)
		group.Parent = box

		table.insert(groups, {
			Name = string.lower(folder.Title),
			Divider = divider,
			Frame = group,
		})

		for i, item in children do
			const kind = item.Kind

			if kind == "switch" or kind == "slider" then
				const id = item.ID
				const saved = Config.Values[id]
				local instance
				
if kind == "switch" then
					const switch = CreateSwitch(group, item.Title, id, saved == true, set_value, item.Options)
					instance = switch

					if i == 1 then
						const egg_type = Materials.EggType(material.Name)
						const decal = EggTypes:FindFirstChild(egg_type .. "Icon")

						if decal and decal:IsA"Decal"then
							const icon = Instance.new"ImageLabel"							
icon.BackgroundTransparency = 1
							icon.Image = decal.Texture
							icon.Position = UDim2.fromOffset(25, 0)
							icon.Size = UDim2.fromOffset(20, 20)
							icon.Parent = switch

							const label = switch.TextButton.TextLabel
							label.Position = UDim2.fromOffset(50, 0)
						end
					end
				elseif kind == "slider" then
					const initial = if type(saved) == "number" then saved else item.Default or item.Min
					instance = CreateSlider(group, item.Title, id, item.Min, item.Max, initial, set_value, item.Options)
				end

				instance.Size = UDim2.new(1, 0, 0, 20)
			end
		end
	end

	search:GetPropertyChangedSignal"Text":Connect(function()
		const text = string.lower(search.Text)
		local first = true

		for _, group in groups do
			const visible = string.find(group.Name, text, 1, true) ~= nil
			group.Frame.Visible = visible
			group.Divider.Visible = visible and not first

			if visible then
				first = false
			end
		end
	end)

	modal.Instance.Destroying:Once(function()
		modal_instance = nil
	end)
end
end __DARKLUA_BUNDLE_MODULES.an=function()local v=__DARKLUA_BUNDLE_MODULES.cache.an if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.an=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Config = __DARKLUA_BUNDLE_MODULES.h()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const TweenService = Services.TweenService

const ShowIf = __DARKLUA_BUNDLE_MODULES.ad()
const Utils = __DARKLUA_BUNDLE_MODULES.P()
const AddCorner = Utils.AddCorner
const AddPadding = Utils.AddPadding
const AddListLayout = Utils.AddListLayout

local dropdown_instance
local option_instance

const SELECTED_ICON = `  {utf8.char(10003)}  `


const FIELD_TEXTURES = {
	["Dandelion Field"] = "rbxassetid://2908769047",
	["Sunflower Field"] = "rbxassetid://2908769405",
	["Mushroom Field"] = "rbxassetid://2908769124",
	["Clover Field"] = "rbxassetid://2908768973",
	["Blue Flower Field"] = "rbxassetid://2908768899",
	["Bamboo Field"] = "rbxassetid://2908768829",
	["Spider Field"] = "rbxassetid://2908769301",
	["Strawberry Field"] = "rbxassetid://2908769330",
	["Pineapple Patch"] = "rbxassetid://2908769153",
	["Stump Field"] = "rbxassetid://2908769372",
	["Cactus Field"] = "rbxassetid://2908768937",
	["Pumpkin Patch"] = "rbxassetid://2908769220",
	["Pine Tree Forest"] = "rbxassetid://2908769190",
	["Rose Field"] = "rbxassetid://2908818982",
	["Mountain Top Field"] = "rbxassetid://2908769086",
	["Coconut Field"] = "rbxassetid://2908769010",
	["Pepper Patch"] = "http://www.roblox.com/asset/?id=3835712489",
	None = "rbxassetid://10747384394",
}

const PLANTER_TEXTURES = {
	["Paper Planter"] = "rbxassetid://8310368347",
	["Ticket Planter"] = "rbxassetid://8346910600",
	["Sticker Planter"] = "rbxassetid://15742519363",
	["Festive Planter"] = "rbxassetid://8310370747",
	["Plastic Planter"] = "rbxassetid://8284642158",
	["Candy Planter"] = "rbxassetid://8284643507",
	["Red Clay Planter"] = "rbxassetid://8284644329",
	["Blue Clay Planter"] = "rbxassetid://8284645953",
	["Tacky Planter"] = "rbxassetid://8284648621",
	["Pesticide Planter"] = "rbxassetid://8284650236",
	["Petal Planter"] = "rbxassetid://8284657454",
	["Heat-Treated Planter"] = "rbxassetid://8284652694",
	["Hydroponic Planter"] = "rbxassetid://8284655951",
	["The Planter Of Plenty"] = "rbxassetid://8310373847",
	None = "rbxassetid://10747384394",
}

const DRIVES_TEXTURES = {
	Blue = "rbxassetid://11782096305",
	Red = "rbxassetid://11782094454",
	White = "rbxassetid://11782092199",
	Glitched = "rbxassetid://11782097887",
}

const function clone_dropdown()
	if not dropdown_instance then
		const frame = Instance.new"Frame"		
dropdown_instance = frame

		frame.BackgroundTransparency = 1
		frame.ClipsDescendants = false
		frame.Size = UDim2.fromOffset(200, 20)

		const button = Instance.new"TextButton"		
button.AutoButtonColor = false
		button.BackgroundColor3 = Utils.ObjectColor
		button.BorderSizePixel = 0
		button.Font = Enum.Font.GothamBold
		button.TextColor3 = Color3.fromRGB(200, 200, 200)
		button.TextSize = 13
		button.TextXAlignment = Enum.TextXAlignment.Left
		button.Size = UDim2.new(1, 0, 0, 20)
		AddCorner(button, 4)
		button.Parent = frame

		const indicator = Instance.new"ImageLabel"		
indicator.BackgroundTransparency = 1
		indicator.Image = Utils.Indicator
		indicator.Rotation = 180
		indicator.Position = UDim2.new(1, -20, 0, 3)
		indicator.Size = UDim2.fromOffset(15, 15)
		indicator.Parent = button

		const badge = Instance.new"Frame"		
badge.AnchorPoint = Vector2.new(1, 0.5)
		badge.AutomaticSize = Enum.AutomaticSize.X
		badge.BackgroundColor3 = Utils.ObjectLightColor
		badge.BorderSizePixel = 0
		badge.Position = UDim2.new(1, -25, 0.5, 0)
		badge.Size = UDim2.fromOffset(0, 14)
		badge.Visible = false
		AddCorner(badge, 4)
		AddPadding(badge, { Left = 5, Right = 5 })
		badge.Parent = button

		const badge_label = Instance.new"TextLabel"		
badge_label.AutomaticSize = Enum.AutomaticSize.X
		badge_label.BackgroundTransparency = 1
		badge_label.Font = Enum.Font.GothamBold
		badge_label.TextColor3 = Color3.fromRGB(200, 200, 200)
		badge_label.TextSize = 11
		badge_label.Text = "0/0"
		badge_label.Size = UDim2.new(1, 0, 1, 0)
		badge_label.Parent = badge

		const box = Instance.new"Frame"		
box.BackgroundColor3 = Utils.ObjectColor
		box.BorderSizePixel = 0
		box.Position = UDim2.fromOffset(0, 24)
		box.Size = UDim2.new(1, 0, 1, -20)
		AddCorner(box, 4)
		box.Parent = frame

		const search_box = Instance.new"TextBox"		
search_box.BackgroundColor3 = Utils.ObjectLightColor
		search_box.BorderSizePixel = 0
		search_box.Font = Enum.Font.GothamMedium
		search_box.PlaceholderColor3 = Color3.fromRGB(165, 165, 165)
		search_box.PlaceholderText = "Search..."
		search_box.TextColor3 = Color3.fromRGB(200, 200, 200)
		search_box.TextSize = 13
		search_box.TextXAlignment = Enum.TextXAlignment.Left
		search_box.Text = ""
		search_box.Position = UDim2.fromOffset(4, 4)
		search_box.Size = UDim2.new(1, -8, 0, 20)
		search_box.Visible = false
		AddCorner(search_box, 4)
		AddPadding(search_box, { Left = 7 })
		search_box.Parent = box

		const list = Instance.new"ScrollingFrame"		
list.BackgroundTransparency = 1
		list.BorderSizePixel = 0
		list.CanvasSize = UDim2.new()
		list.ScrollBarThickness = 6
		list.ScrollingDirection = Enum.ScrollingDirection.Y
		list.ScrollingEnabled = false
		list.Size = UDim2.fromScale(1, 1)
		list.Visible = false
		AddCorner(list, 4)
		AddListLayout(list, 0)
		list.Parent = box
	end

	return (dropdown_instance 

















):Clone()
end

const function clone_option()
	if option_instance then
		return option_instance:Clone()
	end

	const button = Instance.new"TextButton"	
button.AutoButtonColor = false
	button.BackgroundTransparency = 1
	button.BorderSizePixel = 0
	button.Font = Enum.Font.GothamBold
	button.TextColor3 = Color3.fromRGB(200, 200, 200)
	button.TextSize = 14
	button.TextXAlignment = Enum.TextXAlignment.Left
	button.Size = UDim2.new(1, 0, 0, 20)
	AddCorner(button, 4)

	option_instance = button
	return button:Clone()
end

const function get_values(values, start_value)	
const seen= {}
	const result = {}

	if type(values) == "table" then
		const is_array = #values > 0

		for key, value in values do
			const choice = if is_array then value else key
			if type(choice) == "string" and not seen[choice] then
				seen[choice] = true
				table.insert(result, choice)
			end
		end

		if not is_array then
			table.sort(result)
		end
	end

	if start_value and not seen[start_value] then
		table.insert(result, 1, start_value)
	end

	return result
end

return function(
	parent,
	title,
	id,
	values,
	initial_value,
	on_changed,
	options,
	on_height_changed
)
	const settings= options or {}
	local choices = get_values(values, settings.Start)

	if #choices == (settings.Start and 1 or 0) and settings.Values then
		choices = get_values(settings.Values(), settings.Start)
	end

	const indent = settings.Indent == true
	const multiple = settings.Multiple == true or settings.Blacklist == true
	const blacklist = settings.Blacklist == true
	const clear = settings.Clear == true

	const instance = clone_dropdown()
	ShowIf.Bind(instance, settings.ShowIf)

	const button = instance.TextButton
	const indicator = button.ImageLabel
	const badge = button.Frame
	const badge_label = badge.TextLabel

	const box = instance.Frame
	const list = box.ScrollingFrame

	const search_box = box.TextBox

	if settings.Full then
		instance.Size = UDim2.new(1, -20, 0, 20)
	elseif settings.Width then
		instance.Size = UDim2.fromOffset(settings.Width, 20)
	end

	if indent then
		const icon = Instance.new"ImageLabel"		
icon.BackgroundTransparency = 1
		icon.Image = Utils.IndentIcon
		icon.Position = UDim2.fromOffset(5, 4)
		icon.Size = UDim2.fromOffset(12, 12)
		icon.Parent = instance

		box.Position = UDim2.fromOffset(22, 24)
		button.Position = UDim2.fromOffset(22, 0)
	end

	local is_open = false
	local search_query = ""
	local current_value = if clear then nil else initial_value

	const option_buttons= {}
	const search_labels= {}

	const function is_selected(value)		
if multiple then
			const selected = type(current_value) == "table" and current_value[value] == true
			return if blacklist then not selected else selected
		end

		return current_value == value
	end

	const function render()
		if multiple then
			local count = 0
			for _, value in choices do
				if is_selected(value) then
					count += 1
				end
			end

			badge.Visible = true
			badge_label.Text = `{count}/{#choices}`
			button.Text = `   {title}`
		else
			const selected = if type(current_value) == "string" then current_value else nil
			button.Text = if selected then `   {title}: {selected}` else `   {title}`
		end

		for _, option_btn in option_buttons do
			const value = option_btn.Name
			const selected = is_selected(value)
			const icon = option_btn:FindFirstChildOfClass"ImageLabel"
			
const text = if selected then SELECTED_ICON else "      "
			const icon_padding = if icon and selected then "     " else ""
			option_btn.Text = text .. icon_padding .. value

			if icon then
				icon.Position = UDim2.new(0, if selected then 20 else 5, 0.5, -7.5)
			end
		end
	end

	local visible_count = 0
	const function apply_filter()
		visible_count = 0

		for index, option_btn in option_buttons do
			const show = search_query == "" or string.find(search_labels[index], search_query, 1, true) ~= nil
			option_btn.Visible = show

			if show then
				visible_count += 1
			end
		end
	end

	const function update_scroll(content_height, viewport_height)
		const max_scroll = math.max(0, content_height - viewport_height)
		list.CanvasSize = UDim2.fromOffset(0, content_height)
		list.ScrollingEnabled = max_scroll > 0
		list.CanvasPosition = Vector2.new(0, math.clamp(list.CanvasPosition.Y, 0, max_scroll))
	end

	const function set_open(open)
		
		if is_open == open then return end
		is_open = open

		if not open then
			search_query = ""
			search_box.Text = ""

			if search_box:IsFocused() then
				search_box:ReleaseFocus()
			end
		end

		TweenService:Create(indicator, Utils.Tween08, {
			Rotation = if open then 90 else 180,
		}):Play()

		const has_search = #choices > 8
		const content_height = if open then visible_count * 20 else 0
		const list_height = math.min(content_height, 160)
		list.Size = UDim2.new(1, 0, 0, list_height)
		update_scroll(content_height, list_height)

		list.Position = UDim2.fromOffset(0, if has_search then 28 else 0)
		search_box.Visible = open and has_search
		list.Visible = open

		const open_box_height = (if has_search then 28 else 0) + list_height
		box.Size = UDim2.new(1, 0, 0, if open then open_box_height else 0)

		
		const target_height = if open then 24 + open_box_height else 20
		if on_height_changed then on_height_changed(target_height) end
		

		const tween = TweenService:Create(instance, Utils.LayoutTween, {
			Size = UDim2.new(instance.Size.X.Scale, instance.Size.X.Offset, 0, target_height),
		})
		tween:Play()
	end

	const function set_value(value, notify)
		if current_value ~= value then
			current_value = value
			render()
		end

		if notify and on_changed then
			on_changed(id, value)
		end
	end

	const function select_option(value)
		const selected = is_selected(value)

		if multiple then
			const next_value = if type(current_value) == "table" then table.clone(current_value) else {}
			next_value[value] = if blacklist == selected then true else nil
			set_value(next_value, true)
		else
			set_open(false)

			if clear then
				if on_changed then
					on_changed(id, value)
				end
			elseif not selected then
				set_value(value, true)
			end
		end
	end

	if settings.Values or #choices > 8 then
		search_box:GetPropertyChangedSignal"Text":Connect(function()
			if is_open then
				search_query = string.lower(search_box.Text)
				apply_filter()
				update_scroll(visible_count * 20, list.Size.Y.Offset)
			end
		end)

		search_box.FocusLost:Connect(function(entered)
			if entered and is_open and not multiple then
				for index, option_btn in option_buttons do
					if option_btn.Visible then
						select_option(choices[index])
						break
					end
				end
			end
		end)
	end

	render()
	local refresh_options = true

	button.Activated:Connect(function()
		if is_open then
			set_open(false)
			return
		end

		if settings.Values then
			const values = settings.Values()
			const new_choices = get_values(values, settings.Start)

			local changed = #new_choices ~= #choices
			if not changed then
				for index, value in new_choices do
					if choices[index] ~= value then
						changed = true
						break
					end
				end
			end

			if changed then
				choices = new_choices
				refresh_options = true
			end
		end

		if refresh_options then
			const has_search = #choices > 8
			const existing= {}

			for _, option_btn in option_buttons do
				existing[option_btn.Name] = option_btn
			end

			table.clear(option_buttons)
			table.clear(search_labels)

			for index, value in choices do
				if has_search then
					search_labels[index] = string.lower(value)
				end

				const old_option_btn = existing[value]
				if old_option_btn then
					old_option_btn.LayoutOrder = index
					option_buttons[index] = old_option_btn
					existing[value] = nil
				else
					const option_btn = clone_option()
					option_buttons[index] = option_btn

					option_btn.Name = value
					Utils.BindMainColor(option_btn)
					option_btn.LayoutOrder = index
					option_btn.Parent = list

					if settings.Field or settings.Planter or settings.Drives then
						
						const image = if settings.Field then FIELD_TEXTURES[value]
							elseif settings.Planter then PLANTER_TEXTURES[value]
							else DRIVES_TEXTURES[value]

						if image then
							const icon = Instance.new"ImageLabel"							
icon.BackgroundTransparency = 1
							icon.Image = image
							icon.Position = UDim2.new(0, if is_selected(value) then 20 else 5, 0.5, -7.5)
							icon.Size = UDim2.fromOffset(15, 15)
							icon.ZIndex = 2
							icon.Parent = option_btn
						end
					end

					
					option_btn.MouseEnter:Connect(function() option_btn.BackgroundTransparency = 0 end)
					option_btn.MouseLeave:Connect(function() option_btn.BackgroundTransparency = 1 end)
					

					option_btn.Activated:Connect(function()
						select_option(value)
					end)
				end
			end

			
			for _, option_btn in existing do option_btn:Destroy() end
			refresh_options = false
			render()
		end

		if #choices > 0 then
			apply_filter()
			set_open(true)
		end
	end)

	const events_map = Config.GetEvents(id)

	events_map.Update = function(new_value)
		if not clear then
			set_value(new_value)
		end
	end
	events_map.DropdownClose = function()
		set_open(false)
	end

	instance.Parent = parent
	return instance
end
end __DARKLUA_BUNDLE_MODULES.ao=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ao if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ao=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Config = __DARKLUA_BUNDLE_MODULES.h()
const StickerTypes = __DARKLUA_BUNDLE_MODULES.d()
.StickerTypes

const Utils = __DARKLUA_BUNDLE_MODULES.P()
const CreateModal = __DARKLUA_BUNDLE_MODULES._()
const CreateDropdown = __DARKLUA_BUNDLE_MODULES.ao()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const TextService = Services.TextService
const TweenService = Services.TweenService
const GuiService = Services.GuiService

const CELL_GAP = 4
const ICON_SIZE = UDim2.fromScale(1, 1)
const HOVER_SIZE = UDim2.fromScale(1.3, 1.3)
local next_filter_id = 0










return function(library, mode)	
const stacker = mode == "stacker"
	const id = if stacker then "stacker_stickers" else "discard_stickers"

	const screen = library.Screen
	const modal = CreateModal(screen, library.Main, if stacker then "Stacker Stickers" else "Discard Stickers")

	const box = modal.Box
	const search = box.TextBox

	const names= {}
	for name, def in StickerTypes do
		if
			def.CosmeticType == "Sticker"
			and not (def.Test or def.System or def.HiddenFromIndex)
			and not string.find(name, "Star Sign", 1, true)
			and (not stacker or def.StackBuffDesc)
		then
			table.insert(names, name)
		end
	end

	table.sort(names, function(a, b)
		const first = StickerTypes[a].SortID or math.huge
		const second = StickerTypes[b].SortID or math.huge
		return if first == second then a < b else first < second
	end)

	const grid = Instance.new"Frame"	
grid.AutomaticSize = Enum.AutomaticSize.XY
	grid.BackgroundTransparency = 1
	grid.LayoutOrder = 2
	grid.Parent = box

	const layout = Instance.new"UIGridLayout"	
layout.CellSize = UDim2.fromOffset(52, 52)
	layout.CellPadding = UDim2.fromOffset(4, 4)
	layout.FillDirectionMaxCells = 20
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = grid

	const tooltip = Instance.new"TextLabel"	
tooltip.BackgroundColor3 = Color3.fromRGB(1, 1, 1)
	tooltip.BackgroundTransparency = 0.3
	tooltip.BorderSizePixel = 0
	tooltip.Font = Enum.Font.Highway
	tooltip.TextColor3 = Color3.new(1, 1, 1)
	tooltip.TextSize = 20
	tooltip.TextWrapped = true
	tooltip.Visible = false
	tooltip.ZIndex = 10
	Utils.AddCorner(tooltip, 4)
	Utils.AddPadding(tooltip, { Left = 5, Right = 5, Top = 3, Bottom = 3 })
	tooltip.Parent = screen

	const function hide_tooltip(tile)
		TweenService:Create(tile.Icon, Utils.Tween10, { Size = ICON_SIZE }):Play()
		tooltip.Visible = false
	end

	const function show_tooltip(tile)
		TweenService:Create(tile.Icon, Utils.Tween16, {
			Size = HOVER_SIZE,
		}):Play()

		const text = if tile.Buff then `{tile.Name}\n{tile.Buff}` else tile.Name
		const size = TextService:GetTextSize(text, tooltip.TextSize, tooltip.Font, Vector2.new(500, 200))
		tooltip.Size = UDim2.fromOffset(size.X + 10, size.Y + 6)

		const button = tile.Button
		const inset = GuiService:GetGuiInset()
		const position = button.AbsolutePosition + inset

		tooltip.Position = UDim2.fromOffset(
			position.X + button.AbsoluteSize.X / 2 - tooltip.Size.X.Offset / 2,
			position.Y - tooltip.Size.Y.Offset - CELL_GAP
		)

		tooltip.Text = text
		tooltip.Visible = true
	end

	const tiles= {}
	local filter = "All"

	const function update()
		const enabled = Config.Values[id]
local _=type(enabled) == "table"
		
const query = string.lower(search.Text)

		for _, tile in tiles do
			const checked = enabled[tile.Name] == true
			const matches = string.find(tile.SearchName, query, 1, true) ~= nil

			const visible = matches
				and (filter == "All" or filter == "Enabled" and checked or filter == "Disabled" and not checked)

			tile.Check.Visible = checked
			tile.Button.Visible = visible
		end
	end

	next_filter_id += 1
	const filter_id = `sticker_modal_filter_{next_filter_id}`

	CreateDropdown(box, "Filter", filter_id, { "All", "Enabled", "Disabled" }, filter, function(_, value)
		if type(value) == "string" then
			filter = value
			box.CanvasPosition = Vector2.zero
			update()
		end
	end, { Width = 150 })

	for name, data in StickerTypes do
		if
			data.CosmeticType ~= "Sticker"
			or data.Test
			or data.System
			or data.HiddenFromIndex
			or string.find(name, "Star Sign", 1, true)
		then
			continue
		end

		const button = Instance.new"ImageButton"		
button.BackgroundTransparency = 1
		button.LayoutOrder = data.SortID

		const icon = Instance.new"ImageLabel"		
icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.BackgroundTransparency = 1
		icon.Image = data.Image
		icon.Position = UDim2.fromScale(0.5, 0.5)
		icon.Size = ICON_SIZE
		icon.Parent = button

		const check = Instance.new"TextLabel"		
check.AnchorPoint = Vector2.new(1, 1)
		check.BackgroundTransparency = 1
		check.TextScaled = true
		check.Text = "✅"
		check.Position = UDim2.fromScale(1, 1)
		check.Size = UDim2.fromScale(0.3, 0.3)
		check.Parent = button
		check.ZIndex = 2

		const tile= {
			Button = button,
			Icon = icon,
			Check = check,

			Name = name,
			SearchName = string.lower(name),
			Buff = data.StackBuffDesc,
		}

		tiles[name] = tile
		button.Parent = grid

		button.MouseEnter:Connect(function()
			show_tooltip(tile)
		end)

		button.MouseLeave:Connect(function()
			hide_tooltip(tile)
		end)

		button.Activated:Connect(function()
			const enabled = Config.Values[id]
local _=type(enabled) == "table"
			
const value = table.clone(enabled)
			value[name] = not value[name] or nil
			Config.Set(id, value)
		end)
	end

	search:GetPropertyChangedSignal"Text":Connect(function()
		box.CanvasPosition = Vector2.zero
		update()
	end)

	const unsubscribe = Config.Subscribe(id, update)
	update()

	modal.Instance.Destroying:Once(function()
		unsubscribe()
		tooltip:Destroy()
	end)

	return modal.Instance
end
end __DARKLUA_BUNDLE_MODULES.ap=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ap if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ap=v end return v.c end end do local function __modImpl()





const Conditions= {
	{ title = "Bear morph", value = "morph" },
	{ title = "Baby love", value = "love" },
	{ title = "Scorching star aura", value = "scorching" },
	{ title = "Inspire", value = "inspire" },
	{ title = "Focus", value = "focus" },
	{ title = "Red boost", value = "red" },
	{ title = "Blue boost", value = "blue" },
	{ title = "Duped tokens in field", value = "duped" },
	{ title = "Marks in field", value = "marks" },
}

return Conditions
end __DARKLUA_BUNDLE_MODULES.aq=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aq if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aq=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const UI = __DARKLUA_BUNDLE_MODULES.ak()
const Smiley = __DARKLUA_BUNDLE_MODULES.aq()

const folders= {}
const prefix = "smiley_"

for _, condition in Smiley do
	const title = condition.title
	const value = condition.value

	const controls= {
		UI.Switch(title, prefix .. value, false),
	}

	if value ~= "love" and value ~= "morph" then
		const min = if value == "scorching" then 1 else 0
		const max = if value == "scorching" then 250 else 10
		const default = if value == "scorching" then 100 else 2

		
		table.insert(controls, UI.Slider("Minimum", prefix .. value .. "_min", min, max, default, {
			Scale = true,
			Indent = true,
			ShowIf = { Id = prefix .. value }
		}))
	end

	table.insert(folders, UI.Folder(title, controls))
end

return UI.Tab("Smiley Conditions", "", folders)
end __DARKLUA_BUNDLE_MODULES.ar=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ar if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ar=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Config = __DARKLUA_BUNDLE_MODULES.h()
const ShowIf = __DARKLUA_BUNDLE_MODULES.ad()
const Utils = __DARKLUA_BUNDLE_MODULES.P()

local label_instance

return function(parent, text, id, options)
	if not label_instance then
		const label = Instance.new"TextLabel"		
label_instance = label

		label.BackgroundTransparency = 1
		label.Font = Enum.Font.GothamMedium
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextSize = 13
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Size = UDim2.new(1, 0, 0, 17)
	end

	const label = label_instance:Clone()
	label.Text = text

	if id then
		Config.GetEvents(id).Update = function(new_text)
			if type(new_text) == "string" then
				label.Text = new_text
			end
		end
	end

	local frame = label
	if options and options.Indent then
		frame = Instance.new"Frame"		
frame.BackgroundTransparency = 1
		frame.Size = label.Size

		const icon = Instance.new"ImageLabel"		
icon.BackgroundTransparency = 1
		icon.Image = Utils.IndentIcon
		icon.Position = UDim2.fromOffset(5, 2.5)
		icon.Size = UDim2.fromOffset(12, 12)
		icon.Parent = frame

		label.Position = UDim2.fromOffset(22, 0)
		label.Size = UDim2.new(1, -22, 1, 0)
		label.Parent = frame
	end

	ShowIf.Bind(frame, options and options.ShowIf)
	frame.Parent = parent
	return label
end
end __DARKLUA_BUNDLE_MODULES.as=function()local v=__DARKLUA_BUNDLE_MODULES.cache.as if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.as=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Config = __DARKLUA_BUNDLE_MODULES.h()
const Folders = __DARKLUA_BUNDLE_MODULES.ar().Children

const CreateModal = __DARKLUA_BUNDLE_MODULES._()
const CreateSlider = __DARKLUA_BUNDLE_MODULES.am()
const CreateSwitch = __DARKLUA_BUNDLE_MODULES.ae()
const CreateLabel = __DARKLUA_BUNDLE_MODULES.as()

const ShowIf = __DARKLUA_BUNDLE_MODULES.ad()
const Utils = __DARKLUA_BUNDLE_MODULES.P()
const AddListLayout = Utils.AddListLayout

const GAP = 4
local modal_instance

const function set_value(id, value, silent)
	Config.Set(id, value, silent)
end

return function(library)
	if modal_instance then
		modal_instance:Destroy()
		modal_instance = nil
		return
	end

	const modal = CreateModal(library.Screen, library.Main, "Smiley Conditions")
	modal_instance = modal.Instance

	const box = modal.Box
	box.TextBox:Destroy()

	for i, folder in Folders do
		const children = folder.Children

		if not children or #children == 0 then
			continue
		end

		const group = Instance.new"Frame"		
group.AutomaticSize = Enum.AutomaticSize.Y
		group.BackgroundTransparency = 1
		group.Size = UDim2.new(1, -20, 0, 0)
		AddListLayout(group, GAP)
		group.Parent = box

		if i == 1 then
			const label = CreateLabel(group, "Will always collect if smiley expires in less than 6 seconds")
			label.AutomaticSize = Enum.AutomaticSize.Y
			label.TextWrapped = true
		end

		for _, item in children do
			const kind = item.Kind

			if kind == "switch" or kind == "slider" then
				const id = item.ID
				const saved = Config.Values[id]
				local instance
				
if kind == "switch" then
					instance = CreateSwitch(group, item.Title, id, saved == true, set_value, item.Options)
					
				elseif kind == "slider" then
					
					const initial = if type(saved) == "number" then saved else item.Default or item.Min
					instance = CreateSlider(group, item.Title, id, item.Min, item.Max, initial, set_value, item.Options)
				end

				instance.Size = UDim2.new(1, 0, 0, 20)
			end
		end

		local apply_pending		
local refresh_pending = false

		const function refresh_group()
			if refresh_pending then
				return
			end

			refresh_pending = true
			task.defer(function()
				refresh_pending = false

				if group.Parent then
					apply_pending(true)
				end
			end)
		end

		apply_pending = ShowIf.Track(group, refresh_group).ApplyPending
	end

	modal.Instance.Destroying:Once(function()
		modal_instance = nil
	end)
end
end __DARKLUA_BUNDLE_MODULES.at=function()local v=__DARKLUA_BUNDLE_MODULES.cache.at if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.at=v end return v.c end end do local function __modImpl()
const UI = __DARKLUA_BUNDLE_MODULES.ak()
const Tokens = __DARKLUA_BUNDLE_MODULES.af()

const names= {}
for _, token in Tokens do
	table.insert(names, token.Name)
end

return UI.Tab("Duped Tokens", "", {
	UI.Folder("Duped Tokens", {
		UI.Dropdown("Allowed Duped Tokens", "duped_tokens_wl", names, {
			Inspire = true,
			Scratch = true,
			["Festive Mark"] = true,
		}, {
			Multiple = true,
		}),
	}),
})
end __DARKLUA_BUNDLE_MODULES.au=function()local v=__DARKLUA_BUNDLE_MODULES.cache.au if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.au=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const UI = __DARKLUA_BUNDLE_MODULES.ak()
const GameTypes = __DARKLUA_BUNDLE_MODULES.d()
.MemoryMatchGameTypes

const folders= {}

for name, data in GameTypes do
	const folder = UI.Folder(name, {
		UI.Dropdown("Blacklisted Items", `memorymatch_bl_{name}`, {}, nil, {
			Multiple = true,
			Width = 250,
		}),
	})

	table.insert(folders, folder)
end

return UI.Tab("Memory Match Items Blacklist", "", folders)
end __DARKLUA_BUNDLE_MODULES.av=function()local v=__DARKLUA_BUNDLE_MODULES.cache.av if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.av=v end return v.c end end do local function __modImpl()const UI = __DARKLUA_BUNDLE_MODULES.ak()

return UI.Tab("Stickers", "", {
	UI.Folder("Stickers", {
		UI.Dropdown("Stacker Stickers", "stacker_stickers", {}, nil, { Multiple = true }),
		UI.Dropdown("Discard Stickers", "discard_stickers", {}, nil, { Multiple = true }),
	}),
})end __DARKLUA_BUNDLE_MODULES.aw=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aw if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aw=v end return v.c end end do local function __modImpl()
return {
	
	Changelogs = __DARKLUA_BUNDLE_MODULES.ab(),

	DupedTokens = __DARKLUA_BUNDLE_MODULES.ag(),
	MemoryMatch = __DARKLUA_BUNDLE_MODULES.ai(),
	Materials = __DARKLUA_BUNDLE_MODULES.an(),
	Stickers = __DARKLUA_BUNDLE_MODULES.ap(),
	Smiley = __DARKLUA_BUNDLE_MODULES.at(),

	Schemas = {
__DARKLUA_BUNDLE_MODULES.au(),
__DARKLUA_BUNDLE_MODULES.av(),
__DARKLUA_BUNDLE_MODULES.al(),
__DARKLUA_BUNDLE_MODULES.aw(),
__DARKLUA_BUNDLE_MODULES.ar(),
	},
}
end __DARKLUA_BUNDLE_MODULES.ax=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ax if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ax=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Modals = __DARKLUA_BUNDLE_MODULES.ax()

const Config = __DARKLUA_BUNDLE_MODULES.h()
const StateConfig = Config.State
const OnChange = Config.OnChange

return function(library)
	const function update_title(value)
		library.SetTitle(if type(value) == "string" then value else nil)
	end

	OnChange("window_title", update_title)
	update_title(StateConfig.window_title)

	OnChange("duped_tokens_open", function()
		Modals.DupedTokens(library)
	end)

	OnChange("duped_tokens_open", function()
		Modals.DupedTokens(library)
	end)

	OnChange("smiley_open", function()
		Modals.Smiley(library)
	end)

	OnChange("memorymatch_bl_open", function()
		Modals.MemoryMatch(library)
	end)

	OnChange("materials_open", function()
		Modals.Materials(library)
	end)

	OnChange("sticker_stacker_open", function()
		Modals.Stickers(library, "stacker")
	end)

	OnChange("sticker_discard_open", function()
		Modals.Stickers(library, "discard")
	end)

	OnChange("changelogs_open", function()
		Modals.Changelogs(library)
	end)
end
end __DARKLUA_BUNDLE_MODULES.ay=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ay if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ay=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.A()
__DARKLUA_BUNDLE_MODULES.I()
__DARKLUA_BUNDLE_MODULES.J()
__DARKLUA_BUNDLE_MODULES.K()
__DARKLUA_BUNDLE_MODULES.L()
__DARKLUA_BUNDLE_MODULES.M()
__DARKLUA_BUNDLE_MODULES.N()
__DARKLUA_BUNDLE_MODULES.O()
__DARKLUA_BUNDLE_MODULES.T()
__DARKLUA_BUNDLE_MODULES.W()




return __DARKLUA_BUNDLE_MODULES.ay()
end __DARKLUA_BUNDLE_MODULES.az=function()local v=__DARKLUA_BUNDLE_MODULES.cache.az if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.az=v end return v.c end end do local function __modImpl()const UI = __DARKLUA_BUNDLE_MODULES.ak()

return UI.Tab("Home", "rbxassetid://10723415903", {
	UI.Folder("Home", {
		UI.Label("Uptime: 00:00:00", "uptime"),
		UI.Label("Server Uptime: 00:00:00", "server_uptime"),
		UI.Label("Session Honey: 0?", "session_honey"),
		UI.Label("Honey Per Hour: 0?", "honey_per_hour"),
		UI.Button("Reset stats", "reset_stats"),
	}, { Enabled = true }),

	UI.Folder("Credits", {
		UI.Label"Script by chris12089",
		UI.Label"Dashboard by rosegoldisntgay",
		UI.Label"Thanks to everyone who donated!",
		UI.Button("Copy Discord", "discord_copy"),
	}, { Right = true, Enabled_D = true }),
})
end __DARKLUA_BUNDLE_MODULES.aA=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aA if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aA=v end return v.c end end do local function __modImpl()const UI = __DARKLUA_BUNDLE_MODULES.ak()
const Field = __DARKLUA_BUNDLE_MODULES.i()const IsBeesmas = __DARKLUA_BUNDLE_MODULES.d()
.IsBeesmas

return UI.Tab("Farming", "rbxassetid://10723407389", {
	UI.NavBar("Features", {
		UI.Folder("Farming", {
			UI.Dropdown("Field", "field", nil, "Dandelion Field", {
				Field = true,
				Values = Field.List,
			}),
			UI.Switch("Autofarm", "autofarm", false),
		}, { Enabled = true }),

		UI.Folder("Face Settings", {
			UI.Switch("Face Balloons During Tidal Surge", "face_balloons", false),
			UI.Switch("Face Golden Balloons During Tidal Surge", "face_gballoons", false),
			UI.Switch("Face Bubbles", "face_bubbles", false),
			UI.Switch("Face Golden Bubbles", "face_gbubbles", false),
			UI.Switch("Face Blooms", "face_blooms", false),
			UI.Switch("Face Center", "face_center", false),
			UI.Switch("Face Fires", "face_fires", false),
			UI.Switch("Refresh Flames", "face_refresh", false, { Indent = true }),
			UI.Dropdown("Face Method", "face_method", { "Shift Lock", "BodyGyro" }, "Shift Lock"),
		}, { Right = true, Enabled_D = true }),

		UI.Folder("Guiding Star Settings", {
			UI.Switch("Farm Guiding Star", "guiding", false),
			UI.Dropdown(
				"Allowed Fields",
				"guidingfieldsbl",
				Field.AllFields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true, Width = 250 }
			),
		}, { Enabled_D = true }),

		UI.Folder("Follow Player", {
			UI.Label"This will not work if both are true:", 
			UI.Label"- Hide other players is enabled",
			UI.Label"- Websocket is disabled",

			UI.Dropdown("Follow Player", "follow", nil, "None", { Start = "None" }),
			UI.Dropdown(
				"Allowed Fields",
				"follow_fields_bl",
				Field.AllFields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
			UI.Switch("Place Sprinkler Only", "follow_sprinkler_only", false),
		}),

		UI.Folder("Badges", {
			UI.Switch("Farm Badges", "badges", false),
			UI.Dropdown(
				"Allowed Badges",
				"badges_bl",
				Field.AllFields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
			UI.Dropdown("Priority", "badges_prio", {
				"Highest Level",
				"Lowest Level",
				"Lowest Pollen Needed",
			}, "Lowest Pollen Needed"),
			UI.Switch("Auto Claim Badges", "badges_claim", false),
		}),
	}),
	UI.NavBar("Tokens", {
		UI.Folder("Tokens", {
			UI.Switch("Farm Digital Smiley", "smiley", true, { Settings = "smiley_open" }),
			UI.Switch("Farm Digital Duped Tokens", "duped_tokens", false, { Settings = "duped_tokens_open" }),

			UI.Switch("Farm Honey Tokens", "honey_tokens", false),
			UI.Button("Configure Token Priority", "priority_tokens_open"),
		}, { Enabled = true }),

		UI.Folder("Farm Settings", {
			UI.Switch("Auto Gummy Star", "gummy_star", true),

			UI.Switch("Farm Blooms", "blooms", false),
			UI.Switch("Farm Petals", "petals", true),

			UI.Switch("Farm Fuzz Bombs", "fuzzbombs", false),
			UI.Switch("Farm Leaves", "leaves", false),
			UI.Switch("Farm Marks", "marks", false),

			UI.Switch("Farm Under Clouds", "clouds", true),
			UI.Switch("Farm Under Balloons", "balloons", false),
		}, { Right = true, Enabled_D = true }),

		UI.Folder("Red", {
			UI.Switch("Auto Scorching Star (0 = no limit)", "scorching", true),
			UI.Slider("Maximum Scorching Score", "scorching_score", 0, 250, 250, {
				Indent = true,
				ShowIf = { Id = "scorching" },
			}),

			UI.Switch("Auto Line Up X-Flame (When >= 18)", "xflame", false),
			UI.Slider("Minimum Scorching Tokens To Line Up", "xflame_tokens", 0, 29, 25, {
				Indent = true,
				ShowIf = { Id = "xflame" },
			}),

			UI.Switch("Farm Fires", "flames", false),
			UI.Switch("Farm Precise", "precise", true),

			UI.Switch("Farm Precise Mark", "precise_mark", true, {
				Indent = true,
				ShowIf = { Id = "precise" },
			}),
			UI.Switch("Stand In Mark To Build Scorching Boost Tokens", "precise_mark_stand", false, {
				Indent = true,
				ShowIf = { Id = "precise" },
			}),
		}, { Enabled_D = true }),

		UI.Folder("Blue", {
			UI.Switch("Auto Pop Star", "pop_star", true),
			UI.Switch("Farm Bubbles", "bubbles", false),
		}, { Enabled_D = true }),

		UI.Folder("Coconuts & Showers", {
			UI.Switch("Farm Combo Coconuts", "combo", true),
			UI.Switch("Change Field (Alt)", "combo_field", false, { Indent = true }),
			UI.Slider("Maximum Combo Amount", "combo_amount", 1, 100, 100),
			UI.Label"Set this to 100 to always farm",

			UI.Switch("Farm Coconuts", "coconuts", true),
			UI.Switch("Farm Showers", "showers", true),
		}, { Right = true, Enabled_D = true }),
	}),

	UI.NavBar("Convert", {
		UI.Folder("Convert Settings", {
			UI.Switch("Convert Honey", "convert_honey", true),
			UI.Slider("Convert Honey At", "convert_honey_at", 1, 100, 100, {
				Indent = true,
				ShowIf = { Id = "convert_honey" },
			}),

			UI.Switch("Wait Before Converting", "convert_wait", false),
			UI.Slider("Time To Wait (seconds)", "convert_wait_time", 1, 60, 15, {
				Indent = true,
				ShowIf = { Id = "convert_wait" },
			}),

			UI.Switch("Stand In Precise Crosshair", "convert_precise_stand", true),
			UI.Slider("Stand In Precise Crosshair At", "convert_precise_stand_at", 1, 100, 75, {
				Indent = true,
				ShowIf = { Id = "convert_precise_stand" },
			}),

			UI.Switch("Stand In Coconut To Convert", "convert_coconut_stand", false),
			UI.Slider("Stand In Coconut At", "convert_coconut_stand_at", 1, 100, 85, {
				Indent = true,
				ShowIf = { Id = "convert_coconut_stand" },
			}),
			UI.Switch("Use Coconuts", "convert_coconut_use", false, {
				Indent = true,
				ShowIf = { Id = "convert_coconut_stand" },
			}),
			UI.Slider("Use Coconut At", "convert_coconut_use_at", 1, 100, 85, {
				Indent = true,
				ShowIf = { Id = "convert_coconut_stand" },
			}),

			UI.Switch("Instant Convert", "convert_instant", false),
			UI.Dropdown("Instant Convert Type", "convert_allowed_instants", {
				"Honey Wreath",
				"Micro Converter",
				"Ticket Converters",
				"Whirligig",
			}, nil, { Multiple = true, Width = 250, ShowIf = { Id = "convert_instant" } }),

			UI.Switch("Collect Festive Blessing", "convert_festive_gift", false),
			UI.Switch("Convert Only When In Field", "convert_field", false),
			UI.Switch("Reset When Converting", "convert_reset", false),
		}, { Enabled = true }),

		UI.Folder("Balloon Settings", {
			UI.Switch("Convert Hive Balloon", "convert_balloon", false),
			UI.Slider("Convert Balloon At (blessing minutes)", "convert_balloon_at", 5, 55, 30),
			UI.Switch("Use Enzymes For Converting Balloon", "convert_enzymes", false),

			UI.Switch("Convert Balloon When Bag Full", "convert_balloon_bag", false),
			UI.Switch("Require Max Bubble Bloat", "convert_balloon_bloat", false, {
				Indent = true,
				ShowIf = { Id = "convert_balloon_bag" },
			}),

			UI.Switch("Auto Honey Mask For Balloon", "convert_honey_mask", false),
			UI.Switch("Auto Honey Mask For Honey Wreath", "convert_honey_mask_wreath", false, {
				ShowIf = { Id = IsBeesmas },
			}),

			
			
			UI.Dropdown("Default Mask", "convert_default_mask", {
				"Demon Mask",
				"Diamond Mask",
				"Gummy Mask",
				"Bubble Mask",
				"Fire Mask",
			}, "Diamond Mask", { Width = 250 }),
		}, { Right = true, Enabled_D = true }),

		UI.Folder("Beesmas Settings", {
			UI.Switch("Maintain Cool Breeze When Converting", "convert_cool_breeze", false),
			UI.Switch("Use Snowflake To Convert", "convert_snowflake", false),
			UI.Slider("Use Snowflake At", "convert_snowflake_at", 1, 100, 95, {
				Indent = true,
				ShowIf = { Id = "convert_snowflake" },
			}),
		}, { Right = true, Enabled_D = true, ShowIf = { Id = IsBeesmas } }),
	}),

	UI.NavBar("Sprouts & Puffs", {
		UI.Folder("Sprout Settings", {
			UI.Switch("Farm Sprouts", "sprouts_enabled", false),
			UI.Dropdown(
				"Allowed Fields",
				"sprouts_fields_bl",
				Field.AllFields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
			UI.Dropdown("Sprout Rarity", "sprouts_rarity_bl", {
				"Basic",
				"Rare",
				"Moon",
				"Gummy",
				"Epic+",
			}, nil, { Multiple = true, Blacklist = true }),

			UI.Switch("Auto Plant Sprouts", "sprouts_plant", false),
			UI.Switch("Day Only", "sprouts_plant_day", false, { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
			UI.Switch("Night Only", "sprouts_plant_night", false, { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
			UI.Switch("Collect Tokens", "sprouts_collect", true, { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
			UI.TextBox("Amount To Plant", "sprouts_amount", nil, {
				Number = true,
				Width = 178,
				Indent = true,
				ShowIf = { Id = "sprouts_plant" },
			}),
			UI.Label("Amount Left: 0?", "sprouts_left", { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
		}, { Enabled = true }),

		UI.Folder("Puffshrooms", {
			UI.Switch("Farm Puffshrooms", "puffs_enabled", false),
			UI.Switch("High Level Priority", "puffs_high_lvl_priority", false),
			UI.Switch("Maintain 100x Blessing", "puffs_maintain", false),
			UI.Slider("Minimum Level", "puffs_min_lvl", 1, 30, 1),
			UI.Slider("Maximum Level", "puffs_max_lvl", 1, 30, 15),
			UI.Slider("Minimum Time (seconds)", "puffs_min_time", 1, 60, 30),

			UI.Dropdown("Minimum Rarity", "puffs_min_rarity", {
				"Common",
				"Rare",
				"Epic",
			}, "Common"),

			UI.Dropdown(
				"Allowed Fields",
				"puffs_fields_bl",
				Field.AllFields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
			UI.Dropdown(
				"Priority Fields",
				"puffs_priority_fields",
				Field.AllFields,
				nil,
				{ Field = true, Multiple = true }
			),
		}, { Right = true, Enabled_D = true }),
	}),
})
end __DARKLUA_BUNDLE_MODULES.aB=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aB if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aB=v end return v.c end end do local function __modImpl()const UI = __DARKLUA_BUNDLE_MODULES.ak()
const IsBeesmas = __DARKLUA_BUNDLE_MODULES.d()
.IsBeesmas

return UI.Tab("Combat", "rbxassetid://10734975692", {
	UI.Folder("Combat", {
		
		

		UI.Switch("Auto Stingers", "stingers", false),
		UI.Dropdown("Stingers Whitelist", "stingers_wl", {
			"Ant Challenge",
			"Coconut Crab",
			"Commando Chick",
			"King Beetle",
			"Mondo Chick",
			"Robo Party",
			"Snowbear",
			"Stick Bug",
			"Stump Snail",
			"Tunnel Bear",
		}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "stingers" } }),

		UI.Switch("Auto Star Saw", "starsaw", false),
		UI.Dropdown("Star Saw Whitelist", "starsaw_wl", {
			"Ant Challenge",
			"Commando Chick",
			"Mondo Chick",
			"Robo Party",
			"Snowbear",
			"Stick Bug",
			"Stump Snail",
		}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "starsaw" } }),
	}, { Enabled = true }),

	UI.Folder("Boss Timers", {
		UI.Label"Commando Chick: 0?",
		UI.Label"Coconut Crab: 0?",
		UI.Label"Tunnel Bear: 0?",
		UI.Label"King Beetle: 0?",
		UI.Label"Stump Snail: 0?",
	}, { Right = true, Enabled_D = true }),

	UI.Folder("Bosses", {
		UI.Switch("Wait For Baby Love", "baby_love", false),
		UI.Switch("Farm Baby Love", "baby_love_farm", false, { Indent = true }),
		UI.Switch("Auto Kill Tunnel Bear", "tunnel_bear", false),
		UI.Switch("Auto Kill King Beetle", "king_beetle", false),
		UI.Switch("Auto King Beetle Amulet", "amulet_kb", false),
		UI.Switch("Auto Keep Old", "amulet_kb_old", false),
		UI.Button("Configure Amulet", "amulet_kb_open"),
	}),

	UI.Folder("Monsters", {
		UI.Switch("Auto Avoid Mobs", "avoid_mobs", true),
		UI.Switch("Auto Kill Aphid", "aphid", true),
		UI.Switch("Auto Kill Ladybug", "ladybug", false),
		UI.Switch("Auto Kill Rhino Beetle", "beetle", false),
		UI.Switch("Auto Kill Spider", "spider", false),
		UI.Switch("Auto Kill Mantis", "mantis", false),
		UI.Switch("Auto Kill Scorpion", "scorpion", false),
		UI.Switch("Auto Kill Werewolf", "werewolf", false),
	}),

	UI.Folder("Vicious Bee", {
		UI.Switch("Auto Kill Vicious Bee", "vicious", false),
		UI.Switch("Daily Reward Only", "vicious_daily", false, { Indent = true }),
		UI.Switch("Gifted Vicious Only", "vicious_gifted", false, { Indent = true }),
		UI.Switch("Ignore Daily If Gifted", "vicious_ignore", false, { Indent = true }),
		UI.Slider("Min Level", "vicious_min", 1, 12, 1),
		UI.Slider("Max Level", "vicious_max", 1, 12, 12),
	}),

	UI.Folder("Windy Bee", {
		UI.Label"This is not done yet",
		UI.Switch("Auto Kill Windy Bee", "windy", false),
		UI.Slider("Min Level", "windy_min", 1, 25, 1),
		UI.Slider("Max Level", "windy_max", 1, 25, 25),
		UI.Switch("Stop Farming Degraded Loot", "windy_degrade", false),
		UI.Slider("Max Daily Kills", "windy_max_kills", 1, 20, 5),
		UI.Switch("Auto Donate Cloud Vials", "vials_donate", false, { Tooltip = "Auto toys also needs to be enabled" }),
		UI.Slider("Min Amount To Donate", "vials_min", 1, 10, 5),
	}, { Right = true }),

	UI.Folder("Coconut Crab", {
		UI.Switch("Auto Kill Coconut Crab", "crab", false),
		UI.Switch("Auto Oil", "crab_oil", false),
	}),

	
	

	



UI.Folder("Mondo Chick", {
		UI.Switch("Auto Kill Mondo Chick", "mondo", false),
		UI.Switch("Collect Mondo Chick Loot", "mondo_loot", false),
		UI.Slider("Time To Kill Mondo Chick At (minutes)", "mondo_time", 1, 15, 15),
		UI.Switch("Prepare To Kill Mondo Chick", "mondo_prep", false),
		UI.Slider("Time Before Spawning (seconds)", "mondo_prep_time", 1, 60, 20),
	}),

	UI.Folder("Stump Snail", {
		UI.Switch("Train Stump Snail", "snail", false),
		UI.Switch("Auto Shell Amulet", "amulet_snail", false),
		UI.Switch("Auto Keep Old", "amulet_snail_old", false),
		UI.Button("Configure Amulet", "amulet_snail_open"),
	}, { Right = true }),

	UI.Folder("Ant Challenge", {
		UI.Switch("Auto Ant Challenge", "ant", false),
		UI.Switch("Auto Buy Ant Pass", "ant_buy_pass", false),
		UI.Switch("Auto Ant Amulet", "amulet_ant", false),
		UI.Switch("Auto Keep Old", "amulet_ant_old", false),
		UI.Button("Configure Amulet", "amulet_ant_open"),
	}, { Right = true }),

	UI.Folder("Beesmas", {
		UI.Switch("Auto Snowbear", "snowbear", false),
		UI.Switch("Auto Robo Party", "roboparty", false),
		UI.Switch("Auto Spawn Robo Party", "roboparty_spawn", false),
		UI.Dropdown("Mobs To Kill", "roboparty_mobs_bl", {
			"Party Cogmower",
			"Party Cogturret",
			"Party Mechsquito",
			"Party Mega Mechsquito",
		}, nil, { Multiple = true, Blacklist = true }),
	}, { Right = true, ShowIf = { Id = IsBeesmas } }),
})
end __DARKLUA_BUNDLE_MODULES.aC=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aC if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aC=v end return v.c end end do local function __modImpl()
const UI = __DARKLUA_BUNDLE_MODULES.ak()
const Field = __DARKLUA_BUNDLE_MODULES.i()
const IsBeesmas = __DARKLUA_BUNDLE_MODULES.d()
.IsBeesmas

return UI.Tab("Quests", "rbxassetid://10709781824", {
	UI.Folder("Quests", {
		UI.Switch("Auto Complete Quests", "quest_enabled", false),
		UI.Dropdown("Auto Claim Quests", "quest_claim", {
			"Bee Bear",
			"Black Bear",
			"Brown Bear",
			"Bucko Bee",
			"Dapper Bear",
			"Honey Bee",
			"Mother Bear",
			"Onett",
			"Panda Bear",
			"Polar Bear",
			"Riley Bee",
			"Science Bear",
			"Spirit Bear",
		}, nil, { Multiple = true }),
	}, { Enabled = true }),

	UI.Folder("Quest Settings", {
		UI.Dropdown(
			"Best Blue Field",
			"quest_best_blue_field",
			nil,
			"Auto",
			{ Field = true, Start = "Auto", Width = 250, Values = Field.ListBlue }
		),
		UI.Dropdown(
			"Best Red Field",
			"quest_best_red_field",
			nil,
			"Auto",
			{ Field = true, Start = "Auto", Width = 250, Values = Field.ListRed }
		),
		UI.Dropdown(
			"Best White Field",
			"quest_best_white_field",
			nil,
			"Auto",
			{ Field = true, Start = "Auto", Width = 250, Values = Field.ListWhite }
		),

		UI.Dropdown("Goo Method", "quest_goo_method", {
			"Passive",
			"Gumdrops",
		}, "Gumdrops"),

		UI.Switch("Do Xmas Quests", "quest_xmas", false, { ShowIf = { Id = IsBeesmas } }),
		UI.Switch("Prioritise Xmas Quests", "quest_xmas_prio", false, { ShowIf = { Id = IsBeesmas } }),
		UI.Switch("Farm Pollen", "quest_pollen", true),
		UI.Switch("Farm Goo", "quest_goo", true),
		UI.Switch("Farm Mobs", "quest_mobs", true),
		UI.Switch("Farm Ants", "quest_ants", false, { Tooltip = "This uses the settings in Combat > Ant Challenge" }),
		UI.Switch("Farm Rage Tokens", "quest_rage_tokens", true),
		UI.Switch("Farm Puffshrooms", "quest_puffs", true),
		UI.Switch("Farm Petals", "quest_petals", false),
		UI.Switch("Farm Near Blooms", "quest_near_blooms", false, { Indent = true }),
		UI.Switch("Do Duped Tokens", "quest_duped_tokens", false),
		UI.Switch("Do Wind Shrine", "quest_windshrine", false),
		UI.Switch("Do Memory Match", "quest_memory_match", true),
		UI.Switch("Share Jelly Beans", "quest_share_beans", false),
		UI.Switch("Craft Items", "quest_craft", false),
		UI.Switch("Use Items", "quest_items", false),
		UI.Switch("Use Toys", "quest_toys", false),
		UI.Switch("Use Tools", "quest_tools", false),

		UI.Switch("Plant Planters", "quest_planters", false),
		UI.Dropdown("Allowed Planters", "quest_allowed_planters", {
			"Paper Planter",
			"Plastic Planter",
			"Candy Planter",
			"Red Clay Planter",
			"Blue Clay Planter",
			"Tacky Planter",
			"Pesticide Planter",
			"Petal Planter",
			"Heat-Treated Planter",
			"Hydroponic Planter",
			"The Planter Of Plenty",
		}, nil, { Planter = true, Multiple = true, Width = 250 }),

		UI.Switch("Prioritise Bears", "quest_bear_priority", false),
		UI.Button("Configure Bear Priority", "quest_bear_priority_open"),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("Main Quest Toggles", {
		UI.Switch("Auto Bee Bear", "quest_beebear", false, { ShowIf = { Id = IsBeesmas } }),
		UI.Switch("Auto Gummy Bear", "quest_gummybear", false),
		
		
		UI.Switch("Auto Black Bear", "quest_blackbear", false),
		UI.Switch("Auto Mother Bear", "quest_motherbear", false),
		UI.Switch("Auto Panda Bear", "quest_pandabear", false),
		UI.Switch("Auto Science Bear", "quest_sciencebear", false),
		UI.Switch("Auto Dapper Bear", "quest_dapperbear", false),
		UI.Switch("Auto Onett", "quest_onett", false),
		UI.Switch("Auto Spirit Bear", "quest_spiritbear", false),
	}),

	UI.Folder("Repeatable Quest Toggles", {
		UI.Switch("Auto Black Bear", "quest_blackbear2", false),
		UI.Switch("Auto Brown Bear", "quest_brownbear", false),
		UI.Switch("Auto Bucko Bee", "quest_buckobee", false),
		UI.Switch("Auto Riley Bee", "quest_rileybee", false),
		UI.Switch("Auto Honey Bee", "quest_honeybee", false),
		UI.Switch("Auto Polar Bear", "quest_polarbear", false),
	}),

	UI.Folder("Feed Settings", {
		UI.Switch("Feed Bees", "quest_feed_bees", false),
		UI.Switch("Level Up Bees", "quest_level_bees", false),
		UI.Switch("Purchase Treats To Level Up", "quest_treats", false),
		UI.Switch("Use Royal Jelly", "quest_rj", false),

		UI.Dropdown("Allowed Bees To RJ", "quest_rj_bee_bl", {
			"BasicBee",
			"BomberBee",
			"BraveBee",
			"BumbleBee",
			"CoolBee",
			"HastyBee",
			"LookerBee",
			"RadBee",
			"RascalBee",
			"StubbornBee",
		}, nil, { Multiple = true, Blacklist = true }),
	}, { Right = true }),
})
end __DARKLUA_BUNDLE_MODULES.aD=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aD if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aD=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()
const UI = __DARKLUA_BUNDLE_MODULES.ak()
const Field = __DARKLUA_BUNDLE_MODULES.i()

const PLANTER_NAMES = {
	"Paper Planter",
	"Ticket Planter",
	"Sticker Planter",
	"Festive Planter",
	"Plastic Planter",
	"Candy Planter",
	"Red Clay Planter",
	"Blue Clay Planter",
	"Tacky Planter",
	"Pesticide Planter",
	"Petal Planter",
	"Heat-Treated Planter",
	"Hydroponic Planter",
	"The Planter Of Plenty",
}

const PLANTERS_WAX = {
	"Plastic Planter",
	"Candy Planter",
	"Red Clay Planter",
	"Blue Clay Planter",
	"Tacky Planter",
	"Pesticide Planter",
	"Heat-Treated Planter",
	"Hydroponic Planter",
	"Petal Planter",
}


const PLANTERS_WITH_NONE = { "None" }
for _, name in PLANTER_NAMES do
	table.insert(PLANTERS_WITH_NONE, name)
end

const function field_dropdown(title, id, first)
	if first then
		return UI.Dropdown(title, id, nil, "Dandelion Field", { Field = true, Width = 250, Values = Field.List })
	end

	return UI.Dropdown(title, id, nil, "None", { Field = true, Start = "None", Width = 250, Values = Field.List })
end

const function manual_planter(index)
	local prefix = `planters_manual_planter{index}_`
	local children= {
		UI.Switch("Auto Harvest", prefix .. "harvest", false),
		UI.Switch("Auto Plant", prefix .. "plant", false),
	}

	if index == 1 then
		table.insert(children, UI.Switch("Farm In Field", "planters_manual_farm_field", false))
	end

	table.insert(children, UI.Switch("Don't Harvest Smoking", prefix .. "ignore_smoking", false))
	table.insert(
		children,
		UI.Dropdown("Planter", prefix .. "planter", PLANTER_NAMES, "Plastic Planter", { Planter = true, Width = 250 })
	)

	for field_index = 1, 4 do
		table.insert(
			children,
			field_dropdown(`Field {field_index}`, prefix .. "field" .. field_index, field_index == 1)
		)
	end

	table.insert(children, UI.Switch("Harvest At Percentage", prefix .. "harvest_at_percentage", true))
	table.insert(children, UI.Slider("Harvest At", prefix .. "harvest_at", 1, 100, 100))
	table.insert(children, UI.Switch("Harvest After Time", prefix .. "harvest_after_time", false))
	table.insert(children, UI.Slider("Time To Harvest (hours)", prefix .. "time_to_harvest", 1, 16, 4))

	return UI.Folder(`Planter {index}`, children, {
		ShowIf = { Id = "planters_method", Value = "Manual" },
	})
end

const function cycle(index)
	local prefix = `planters_cycles_cycle{index}_`
	local children= {
		UI.Switch("Harvest At Percentage", prefix .. "harvest_at_percentage", true),
		UI.Slider("Harvest At", prefix .. "harvest_at", 1, 100, 100),
		UI.Switch("Harvest After Time", prefix .. "harvest_after_time", false),
		UI.Slider("Time To Harvest (hours)", prefix .. "time_to_harvest", 1, 6, 2),
		UI.Switch("Don't Harvest Smoking", prefix .. "ignore_smoking", false),
	}

	for planter_index = 1, 3 do
		table.insert(children, UI.Space(5))
		table.insert(children, UI.Label(`Planter {planter_index}`))
		table.insert(
			children,
			UI.Dropdown("Planter", prefix .. "planter" .. planter_index, PLANTERS_WITH_NONE, "None", {
				Planter = true,
				Width = 250,
			})
		)
		table.insert(children, field_dropdown("Field", prefix .. "field" .. planter_index, true))
	end

	return UI.Folder(`Cycle {index}`, children, {
		ShowIf = { Id = "planters_method", Value = "Cycles" },
	})
end

const NECTARS = {
	"Comforting",
	"Motivating",
	"Satisfying",
	"Refreshing",
	"Invigorating",
}

return UI.Tab("Planters", "rbxassetid://10747362748", {
	UI.Folder("Planters", {
		UI.Switch("Auto Planters", "planters_enabled", false),
		UI.Dropdown("Method", "planters_method", { "Manual", "Nectar", "Cycles" }, "Manual", { Width = 250 }),
	}, { Enabled = true }),

	UI.Folder("Planter Timers", {
		UI.Label"Planter 1: 0?",
		UI.Label"Planter 2: 0?",
		UI.Label"Planter 3: 0?",
	}, { Right = true, Enabled_D = true }),

	UI.Folder(
		"Nectar",
		(function()
			local children= {
				UI.Switch("Farm In Field", "planters_nectar_farm_field", false),
				UI.Switch("Don't Harvest Smoking", "planters_nectar_ignore_smoking", false),
				UI.Switch("Ignore Field Degradation", "planters_nectar_ignore_field_degradation", true),
				UI.Dropdown("Preset", "planters_nectar_preset", { "Blue", "Red", "White", "Custom" }, "Red", {
					Width = 250,
				}),
				UI.Dropdown("Allowed Planters", "planters_nectar_allowed_planters", PLANTER_NAMES, nil, {
					Multiple = true,
					Width = 250,
				}),
				UI.Dropdown("Allowed Fields", "planters_nectar_fields_bl", Field.AllFields, nil, {
					Field = true,
					Multiple = true,
					Blacklist = true,
					Width = 250,
				}),
				UI.Switch("Harvest At Percentage", "planters_nectar_harvest_atpercentage", false),
				UI.Slider("Harvest At", "planters_nectar_harvest_at", 1, 100, 100),
				UI.Switch("Harvest After Time", "planters_nectar_harvest_after_time", true),
				UI.Slider("Time To Harvest (hours)", "planters_nectar_time_to_harvest", 1, 6, 2),
			}

			for index, name in NECTARS do
				local key = string.lower(name)
				table.insert(children, UI.Switch(`Farm {name} Nectar`, `planters_nectar_{key}`, false))
				table.insert(children, UI.Slider("Priority", `planters_nectar_{key}_p`, 1, 5, index))
				table.insert(children, UI.Slider("Minimum (hours)", `planters_nectar_{key}_min`, 1, 24, 16))
			end

			table.insert(children, UI.Label"Priority 1 is more important")
			return children
		end)(),
		{
			ShowIf = { Id = "planters_method", Value = "Nectar" },
			Enabled_D = true,
		}
	),

	UI.Folder("Monthly Rewards", {
		UI.Label"This is not done yet",
		UI.Switch("Auto Monthly Rewards", "planters_rewards_enabled", false),
		UI.Switch("Farm Swirled Wax", "planters_rewards_swirled", false),
		UI.Dropdown("Swirled Wax Planters", "planters_rewards_swirled_p", PLANTERS_WAX, nil, {
			Planter = true,
			Multiple = true,
		}),
		UI.Switch("Farm Caustic Wax", "planters_rewards_caustic", false),
		UI.Dropdown("Caustic Wax Planters", "planters_rewards_caustic_p", PLANTERS_WAX, nil, {
			Planter = true,
			Multiple = true,
		}),
		UI.Button("Configure Rewards", "planters_rewards_open"),
		UI.Button("Print Timers", "planters_rewards_print_timers"),
	}, { Right = true, Enabled_D = true }),

	manual_planter(1),
	manual_planter(2),
	manual_planter(3),
	cycle(1),
	cycle(2),
	cycle(3),
	cycle(4),
	cycle(5),
})
end __DARKLUA_BUNDLE_MODULES.aE=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aE if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aE=v end return v.c end end do local function __modImpl()
const UI = __DARKLUA_BUNDLE_MODULES.ak()
const Field = __DARKLUA_BUNDLE_MODULES.i()
const IsBeesmas = __DARKLUA_BUNDLE_MODULES.d()
.IsBeesmas

return UI.Tab("Toys", "rbxassetid://10747361919", {
	UI.Folder("Toys", {
		UI.Switch("Auto Toys", "toys_enabled", false),
		UI.Switch(
			"Allow Gather Interrupt",
			"toys_interrupt",
			true,
			{ Tooltip = "If to stop farming when planters or other things are ready" }
		),
		UI.Dropdown("Gather Interrupt Whitelist", "toys_int_wl", {
			"Combat",
			"Planters",
			"Quests",
			"Toys",
		}, nil, { Multiple = true, Width = 250 }),
	}, { Enabled = true }),

	UI.Folder("Miscellaneous", {
		UI.Switch("Auto Honeystorm", "honeystorm", false),
		UI.Switch("Auto Wealth Clock", "wealth_clock", false),
		UI.Switch("Auto Sprout Summoner", "sprout_summoner", false),
		UI.Switch("Auto Meteor Shower", "meteor", false, { Cannon = true }),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("Boosters", {
		UI.Switch("Auto Boosters", "boosters_enabled", false),
		UI.Switch(
			"Require Field Booster",
			"boosters_required",
			false,
			{ Tooltip = "Requires a field booster before using any other boosters" }
		),
		UI.Dropdown(
			"Allowed Fields",
			"boosters_fields_bl",
			nil,
			{},
			{ Field = true, Multiple = true, Blacklist = true, Values = Field.List }
		),
		UI.Dropdown("Allowed Boosters", "boosters_allowed", {
			"Field Booster",
			"Blue Field Booster",
			"Red Field Booster",
			"Loaded Dice",
			"Smooth Dice",
			"Field Dice",
			"Glitter",
		}, nil, { Multiple = true }),

		UI.Slider("Minimum Field Boost To Farm", "boosters_min", 1, 4, 1),
		UI.Slider("Wanted Field Boost", "boosters_wanted", 1, 4, 1),
		UI.Slider("Min Time Left To Roll Dice", "boosters_dice_time", 0, 120, 90),
	}),

	UI.Folder("Beesmas", {
		UI.Switch("Auto Beesmas Feast", "beesmas_feast", false, { ShowIf = { Id = IsBeesmas } }),
		UI.Switch("Auto Candles", "candles", false),
		UI.Switch("Auto Gingerbread House", "gingerbread_house", false),
		UI.Switch("Auto Onett's Lid Art", "onett_lid_art", false),
		UI.Switch("Auto Samovar", "samovar", false),
		UI.Switch("Auto Stockings", "stockings", false),
		UI.Switch("Auto Snow Machine", "snow_machine", false),
		UI.Button("Check Gingerbread House", "check_gingerbread_house"),
	}, { Right = true }),

	UI.Folder("Gummy Beacon", {
		UI.Switch("Auto Gummy Beacon", "gummy_beacon", false),
		UI.Switch("Auto Activate", "gummy_beacon_activate", false),
		UI.Dropdown(
			"Allowed Fields",
			"gummy_beacon_fields_bl",
			nil,
			{},
			{ Field = true, Multiple = true, Blacklist = true, Values = Field.List }
		),
	}, { Right = true }),

	UI.Folder("Dispensers", {
		UI.Switch("Auto Blueberry Dispenser", "dispenser_blueberry", false, { Group = true }),
		UI.Switch("Auto Honey Dispenser", "dispenser_honey", false, { Group = true }),
		UI.Switch("Auto Strawberry Dispenser", "dispenser_strawberry", false, { Group = true }),
		UI.Switch("Auto Treat Dispenser", "dispenser_treat", false, { Group = true }),
		UI.Switch("Auto Coconut Dispenser", "dispenser_coconut", false),
		UI.Switch("Auto Ant Pass Dispenser", "dispenser_antpass", false),
		UI.Switch("Auto Robo Pass Dispenser", "dispenser_robopass", false),
		UI.Switch("Auto Royal Jelly Dispenser", "dispenser_royaljelly", false, { Cannon = true }),
		UI.Switch("Auto Glue Dispenser", "dispenser_glue", false),
	}),

	UI.Folder("Memory Match", {
		UI.Switch("Auto Memory Match", "memorymatch_basic", false),
		UI.Switch("Auto Mega Memory Match", "memorymatch_mega", false),
		UI.Switch("Auto Night Memory Match", "memorymatch_night", false),
		UI.Switch("Auto Extreme Memory Match", "memorymatch_extreme", false),
		UI.Switch("Auto Winter Memory Match", "memorymatch_winter", false, { ShowIf = { Id = IsBeesmas } }),
		UI.Button("Configure Item Blacklist", "memorymatch_bl_open"),
	}),

	UI.Folder("Wind Shrine", {
		UI.Switch("Auto Wind Shrine", "windshrine", false),
		UI.Switch("Farm Winds", "winds_farm", false),
		UI.Dropdown(
			"Allowed Fields",
			"winds_fields_bl",
			nil,
			{},
			{ Field = true, Multiple = true, Blacklist = true, Values = Field.List }
		),
		UI.TextBox("Item Name", "windshrine_item", "Gumdrops", { Width = 200 }),
		UI.TextBox("Amount", "windshrine_amount", 1, { Width = 200, Number = true }),
		UI.Button("Check Favour", "windshrine_check_favour"),
	}),

	UI.Folder("Materials", {
		UI.Switch("Auto Materials", "materials", false),
		UI.Button("Configure Materials", "materials_open"),
	}),

	UI.Folder("Stickers", {
		UI.Switch("Auto Sticker Stacker", "stacker", false),
		UI.Switch("Use Tickets If No Sticker", "stacker_tickets", true),
		UI.Button("Configure Stickers", "sticker_stacker_open"),

		UI.Switch("Auto Discard Stickers", "stacker_discard", false, {
			Confirm = "Permanently discard unplaced stickers selected in Configure Stickers (Discard)?",
		}),
		UI.Button("Configure Stickers", "sticker_discard_open"),

		UI.Switch("Auto Sticker Printer", "printer", false),
		UI.Dropdown("Egg Types", "printer_eggs", {
			"Basic Egg",
			"Silver Egg",
			"Gold Egg",
			"Diamond Egg",
			"Mythic Egg",
			"Star Egg",
			"Gifted Silver Egg",
			"Gifted Gold Egg",
			"Gifted Diamond Egg",
			"Gifted Mythic Egg",
		}, nil, { Multiple = true }),
	}),

	UI.Folder("Progression", {
		UI.Label"Documentation and hive features are not done yet",
		UI.Label"Default route is blue.",

		UI.Switch("Auto Progression", "prog", false),
		UI.TextBox("Import Route", "prog_import", nil, { Clear = true, Width = 200 }),
		UI.Button("Export Route", "prog_export"),
		UI.Button("Reset Route", "prog_reset"),
		UI.Space(10),

		UI.Label("Next hive slot: 0?", "prog_next_slot"),
		UI.Label("Next item: ?", "prog_next_item"),
		UI.Label("Requirements: ?", "prog_reqs"),
	}),

	UI.Folder("Dapper Bear Shop", {
		UI.Switch("Auto Buy Beequips", "dapper", false),
		UI.Slider("Allowed Slots", "dapper_slots", 1, 5, 5),
		UI.Button("Beequips To Buy", "bqs_buy_open"),

		UI.Switch("Auto Delete Beequips", "bq_del", false),
		UI.Button("Configure Delete", "bqs_del_open"),

		UI.Switch("Show Real Potential", "bq_real_pot", false),
		UI.Switch("Show Wax Predictor", "bq_wax_predictor", false),
	}, { Right = true }),

	UI.Folder("Nectar Condenser", {
		UI.Switch("Auto Nectar Condenser", "condenser", false),
		UI.Dropdown("Nectars", "condenser_nectars", {
			"Comforting",
			"Motivating",
			"Satisfying",
			"Refreshing",
			"Invigorating",
		}, nil, { Multiple = true }),
	}, { Right = true }),

	
	

	



UI.Folder("Auto Star Amulet", {
		UI.Switch(
			"Auto Star Amulet",
			"star_amulet",
			false,
			{ Cannon = true, Tooltip = "This will stop after finding an amulet to replace" }
		),
		UI.Switch("Roll Double Passive", "star_amulet_double", false),
		UI.Button("Configure Amulet (Star)", "star_amulet_open"),
		UI.Space(5),

		UI.Label("Available Rolls: 0?", "star_amulet_rolls"),
		UI.Button("Refresh Available Rolls", "star_amulet_refresh"),
	}, { Right = true }),

	UI.Folder("Hive", {
		UI.Button("Select Position (Bee)", "hive_bee_open"),
		UI.Switch("Auto Gifted Basic Bee", "hive_gifted_basic", false, { Bee = true }),
		UI.Switch("Purchase Basic Eggs", "hive_buy_eggs", true),
		UI.Slider("Amount To Purchase (Eggs)", "hive_eggs_amount", 5, 100, 10, { Step = 5 }),
		UI.Switch("Purchase Royal Jelly", "hive_buy_rj", true),
		UI.Slider("Amount To Purchase (RJ)", "hive_rj_amount", 10, 100, 100, { Step = 10 }),
		UI.Switch("Buy All At Once", "hive_buy_all", false),

		
		UI.Label"Warning: Buying all at once using custom amounts that are not possible in the game (basic eggs >1) could be detected, use at your own risk",
		UI.Space(10),

		UI.Switch("Auto Royal Jelly", "hive_rj", false, { Bee = true }),
		UI.Switch("Stop On Any Gifted", "hive_rj_stop_gifted", false),
		UI.Dropdown("Bee Types (RJ)", "hive_rj_bee_types", nil, nil, { Multiple = true }),
		UI.Dropdown("Stop On Bee Rarity", "hive_rj_rarity", {
			"Any Common",
			"Any Rare",
			"Any Epic",
			"Any Legendary",
			"Any Mythic",
		}, nil, { Multiple = true }),
		UI.Space(10),

		UI.Switch("Auto Mutations", "hive_mutations", false, { Bee = true }),
		UI.Switch("Use Neonberry", "hive_neonberry", true),
		UI.Dropdown("Feed Type", "hive_feed_type", { "Bitterberry", "Royal Jelly" }, "Bitterberry"),
		UI.Slider("Feed Amount", "hive_feed_amount", 1, 200, 50),
		UI.Dropdown("Bee Types", "hive_mutations_bee_types", nil, nil, { Multiple = true }),
		UI.Button("Configure Mutations", "hive_mutations_open"),
		UI.Space(10),

		UI.Switch("Auto Level Up Hive", "hive_lvl_up", false),
		UI.Switch("Auto Buy Treats", "hive_buy_treats", false),
		UI.Switch("Buy All At Once (Level)", "hive_lvl_up_buy_all", false),
		UI.Slider("Target Level", "hive_target_lvl", 2, 25, 10),

		UI.Label("Honey Needed: 0?", "hive_honey_needed"),
		UI.Button("Refresh Honey", "hive_refresh_honey"),
	}, { Right = true }),
})
end __DARKLUA_BUNDLE_MODULES.aF=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aF if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aF=v end return v.c end end do local function __modImpl()
const UI = __DARKLUA_BUNDLE_MODULES.ak()
const Field = __DARKLUA_BUNDLE_MODULES.i()

return UI.Tab("RBC", "rbxassetid://113324128574355", {
	UI.Folder("Robo Bear Challenge", {
		UI.Switch("Auto RBC", "rbc_enabled", false),
		UI.Dropdown("Preset", "rbc_preset", {
			"Blue",
			"Red",
			"White",
		}, "Red"),
		UI.Dropdown("Drives To Buy", "rbc_buy_drives", {
			"Blue",
			"Red",
			"White",
			"Glitched",
		}, nil, { Drives = true, Multiple = true }),
		UI.Switch("Quit When Reached Round", "rbc_quit_at_round", false),
		UI.Switch(
			"Disable RBC When Reached Round",
			"rbc_disable_at_round",
			false,
			{ Tooltip = "This is useful for when you want to do the next round manually" }
		),
		UI.Slider("Minimum Round", "rbc_disable_at_round_min", 4, 25, 15),
		UI.Switch("Auto Buy Robo Pass", "rbc_buy_pass", false),
		UI.Slider("Purchase Cooldown (mins)", "rbc_pass_cooldown", 0, 120, 0),
		UI.Switch("Maintain 10x Precision", "rbc_precise", false, { Remote = true }),
		UI.Slider("Minimum Round (Precision)", "rbc_precise_min", 1, 15, 5),
		UI.Switch("Reroll Bees For Digital", "rbc_reroll_bees", false),
		UI.Slider("Maximum Rerolls (Bees)", "rbc_reroll_bees_max", 0, 5, 2),
		UI.Switch("Kill Gold Cogmowers", "rbc_gold_cog", true),
		UI.Slider("Maximum Round (Gold Cog)", "rbc_gold_cog_max", 1, 22, 6),
		UI.Switch("Auto Use Materials", "rbc_materials", false),
		UI.Button("Configure Materials (RBC)", "rbc_materials_open"),
		UI.Button("Configure Bee Priority", "rbc_beepriority_open"),
	}, { Enabled = true }),

	UI.Folder("Toys", {
		UI.Switch("Auto Boosters", "rbc_boosters", false),
		UI.Switch("Only Use Boosters During RBC", "rbc_booster_srbc", false, { Indent = true }), 
		UI.Slider("Minimum Round (Boosters)", "rbc_boosters_round", 1, 25, 20),
		UI.Switch("Auto Sticker Stacker", "rbc_stacker", false),
		UI.Switch("Only Use Stacker During RBC", "rbc_stacker_rbc", false, { Indent = true }), 
		UI.Slider("Minimum Round (Stacker)", "rbc_stacker_round", 1, 25, 20),
	}, { Enabled_D = true }),

	UI.Folder("Quest Settings", {
		UI.Dropdown(
			"Best Blue Field",
			"rbc_best_blue_field",
			nil,
			"None",
			{ Field = true, Start = "None", Width = 250, Values = Field.ListBlue }
		),
		UI.Dropdown(
			"Best Red Field",
			"rbc_best_red_field",
			nil,
			"None",
			{ Field = true, Start = "None", Width = 250, Values = Field.ListRed }
		),
		UI.Dropdown(
			"Best White Field",
			"rbc_best_white_field",
			nil,
			"None",
			{ Field = true, Start = "None", Width = 250, Values = Field.ListWhite }
		),
		UI.Dropdown("Goo Method", "rbc_goo_method", { "Passive", "Gumdrops" }, "Gumdrops"),
		UI.Switch("Auto Homepage", "rbc_homepage", false),
		UI.Slider("Minimum Level (Homepage)", "rbc_homepage_min", 1, 10, 1),
		UI.Switch("Choose Highest Cog Quest", "rbc_highest_cog", false),
		UI.Switch("Allow Convert Quests", "rbc_cog_convert", false, { Indent = true }),
		UI.Slider("Maximum Round For Cog Quest", "rbc_cog_max_round", 1, 15, 9),

		UI.Switch("Reroll If Hive Color Not Met", "rbc_reroll_quests", false),
		UI.Slider("Minimum Round For Reroll", "rbc_reroll_quests_min", 4, 25, 10),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("Upgrade Settings", {
		UI.Switch("Buy Cog Upgrades", "rbc_cog_upgrades", true),
		UI.Switch("Reroll After Buying", "rbc_reroll_upgrades", false),
		UI.Slider("Maximum Rerolls (Upgrades)", "rbc_reroll_upgrades_max", 0, 5, 2),
		UI.Switch("Buy Custom Upgrades", "rbc_upgrades", false),
		UI.Button("Configure Upgrades", "rbc_upgrades_open"),
	}, { Right = true }),

	UI.Folder("Equipment Settings", {
		UI.Switch("Auto Equip Mask", "rbc_mask", false),
		UI.Slider("Minimum Round (Mask)", "rbc_mask_min_round", 4, 25, 5),
		UI.Dropdown(
			"Best Blue Mask",
			"rbc_blue_mask",
			{ "Diamond Mask", "Bubble Mask", "Demon Mask", "Fire Mask", "Gummy Mask", "Honey Mask" },
			"Diamond Mask",
			{ Width = 250 }
		),
		UI.Dropdown(
			"Best Red Mask",
			"rbc_red_mask",
			{ "Diamond Mask", "Bubble Mask", "Demon Mask", "Fire Mask", "Gummy Mask", "Honey Mask" },
			"Demon Mask",
			{ Width = 250 }
		),
		UI.Dropdown(
			"Best White Mask",
			"rbc_white_mask",
			{ "Diamond Mask", "Bubble Mask", "Demon Mask", "Fire Mask", "Gummy Mask", "Honey Mask" },
			"Gummy Mask",
			{ Width = 250 }
		),
		UI.Switch("Auto Equip Tool", "rbc_tool", false),
		UI.Slider("Minimum Round (Tool)", "rbc_tool_min_round", 4, 25, 4),
		UI.Dropdown(
			"Best Blue Tool",
			"rbc_blue_tool",
			{ "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" },
			"Tide Popper",
			{ Width = 250 }
		),
		UI.Dropdown(
			"Best Red Tool",
			"rbc_red_tool",
			{ "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" },
			"Dark Scythe",
			{ Width = 250 }
		),
		UI.Dropdown(
			"Best White Tool",
			"rbc_white_tool",
			{ "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" },
			"Gummyballer",
			{ Width = 250 }
		),
	}, { Right = true }),

	UI.Folder("Amulet Settings", {
		UI.Switch("Auto Cog Amulet", "amulet_cog", false),
		UI.Switch("Auto Keep Old", "amulet_cog_old", false),
		UI.Button("Configure Amulet (Cog)", "amulet_cog_open"),
	}, { Right = true }),
})
end __DARKLUA_BUNDLE_MODULES.aG=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aG if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aG=v end return v.c end end do local function __modImpl()
const UI = __DARKLUA_BUNDLE_MODULES.ak()

return UI.Tab("Webhook", "rbxassetid://10723426722", {
	UI.Folder("Webhook", {
		UI.Switch("Enable Webhook", "webhook", false),
		UI.TextBox("Webhook URL", "webhook_url", ""), 
		UI.Slider("Webhook Interval (minutes)", "webhook_interval", 1, 60, 5),
		UI.Button("Send Test", "webhook_test"),
	}, { Enabled = true }),

	UI.Folder("Webhook Settings", {
		UI.Switch("Send Balloon Pollen", "webhook_balloon", true),
		UI.Switch("Send Nectars", "webhook_nectars", true),
		UI.Switch("Send Planters", "webhook_planters", true),
		UI.Switch("Send Items", "webhook_items", true),
		UI.Switch("Send Console", "webhook_console", false),
		UI.Switch("Send Quest Done", "webhook_quest_done", false),
		UI.Switch("Send Stickers", "webhook_stickers", false),
		UI.Switch("Send Beequips", "webhook_beequips", false),
		UI.Switch("Send Digital Bee Drives", "webhook_drives", true),
		UI.Switch("Send Dapper Bear Shop", "webhook_dappershop", true),
		UI.Switch("Send Disconnect", "webhook_disconnect", false),
		UI.TextBox("Disconnect Ping ID", "webhook_disconnect_id", ""),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("Graph Settings", {
		UI.Switch("Enabled", "webhook_graph", false),
		UI.TextBox("Webhook URL", "webhook_graph_url", ""),
		UI.Button("Send Test (Graph)", "webhook_graph_test"),
	}),

	UI.Folder("Dashboard", {
		UI.Switch("Enable Dashboard", "dashboard", false),
		UI.TextBox("API Key", "dashboard_key", ""),
		UI.Button("Copy Link", "dashboard_copy"),
	}),
})
end __DARKLUA_BUNDLE_MODULES.aH=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aH if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aH=v end return v.c end end do local function __modImpl()
const UI = __DARKLUA_BUNDLE_MODULES.ak()
const Utils = __DARKLUA_BUNDLE_MODULES.P()

return UI.Tab("Settings", Utils.SettingsIcon, {
	UI.Folder("Movement", {
		UI.Switch("Use Red Cannon", "cannon", false),
		UI.Switch("Use Jump Shortcuts", "jump_shortcuts", false),
	}, { Enabled = true }),

	UI.Folder("Settings", {
		UI.Switch("Anonymous Mode", "anonymous", false, {
			Tooltip = "This hides names at hives and alerts (client side)",
		}),
		UI.Switch("Auto Rejoin", "auto_rejoin", false),
		UI.Switch("Enable Websocket", "enable_websocket", true, {
			Confirm = "This will disable graphs and live field updates when following other atlas players.",
			ConfirmOn = "Disable",
		}),
		UI.Button("Open Changelogs", "changelogs_open"),
	}, { Enabled_D = true }),

	UI.Folder("User Interface", {
		UI.Switch("Slider Text Boxes", "slider_text_boxes", false),
		UI.Switch("Mobile Toggle Button", "mobile_toggle", false),
		UI.Switch("Start Minimized", "start_minimized", false, { Indent = true, ShowIf = { Id = "mobile_toggle" } }),

		UI.TextBox("Window Title", "window_title", ""),
		UI.TextBox("Window Background", "window_background", ""),
		UI.TextBox("Window Scale", "window_scale", nil, { Number = true }),
		UI.ColorPicker("Configure Color", "color", `#{Utils.OriginalColor:ToHex()}`),
	}, { Enabled_D = true }),

	UI.Folder("Anti Lag", {
		UI.Switch("Hide Tokens", "hide_tokens", false),
		UI.Switch("Only Hide Honey Tokens", "hide_honey_tokens", false, { Indent = true }),

		UI.Switch("Hide Particles", "hide_particles", false),
		UI.Dropdown("Hidden Particles", "hide_particles_bl", {
			"Precise Targets",
			"Combo Coconuts",
			"Coconuts",
			"Bubbles",
			"Showers",
			"Star Saw",
		}, nil, { Multiple = true, Blacklist = true, Width = 250 }),

		UI.Switch("Hide Duped Tokens", "hide_duped_tokens", false),
		UI.Switch("Hide Blooms", "hide_blooms", false),
		UI.Switch("Hide Marks", "hide_marks", false),
		UI.Switch("Hide Bees", "hide_bees", false),
		UI.Switch("Hide Flowers", "hide_flowers", false),
		UI.Switch("Destroy Balloons", "hide_balloons", false),
		UI.Switch("Destroy Textures", "hide_textures", false),
		UI.Switch("Destroy Decorations", "hide_decorations", false),
		UI.Switch("Disable 3D Rendering", "hide_3d_rendering", false),
		UI.Switch("Hide Other Players", "hide_other_players", false),
		UI.Switch("Hide BSS UI", "hide_bssui", false),
		UI.Switch("Anti Lag", "hide_main", false),
	}, { Right = true, Enabled_D = true }),
})
end __DARKLUA_BUNDLE_MODULES.aI=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aI if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aI=v end return v.c end end do local function __modImpl()
const UI = __DARKLUA_BUNDLE_MODULES.ak()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Autoload = __DARKLUA_BUNDLE_MODULES.U()
const Utils = __DARKLUA_BUNDLE_MODULES.V()

return UI.Tab("Config", "rbxassetid://10747372167", {
	UI.Folder("Config", {
		UI.Label("Loaded config: ?", "config_loaded"),
		UI.Dropdown("Select config", "config_select", nil, nil, { Values = Utils.ListConfigs }),
		UI.Button("Load config", "config_load"),
		UI.Button("Duplicate config", "config_duplicate"),
		UI.Button("Save to config", "config_save", {
			Confirm = function()
				return `Press again to save to {State.SelectedConfig}`
			end,
		}),
		UI.Button("Delete config", "config_delete", {
			Confirm = function()
				return `Press again to delete {State.SelectedConfig}`
			end,
		}),
	}, { Enabled = true }),

	UI.Folder("Create & Rename", {
		UI.TextBox("Create new config", "config_create", nil, { Clear = true }),
		UI.TextBox("Rename selected config", "config_rename", nil, { Clear = true }),
	}, { Enabled = true }),

	UI.Folder("Autoload", {
		UI.Label("Autoload profile: ?", "profile_current"),
		UI.Dropdown("Select profile", "profile_select", nil, nil, { Values = Autoload.GetMap }),
		UI.TextBox("Add profile", "profile_add", nil, { Clear = true }),
		UI.Button("Set config for profile", "profile_set"),
		UI.Button("Delete profile", "profile_delete", {
			Confirm = function()
				return `Press again to delete {State.SelectedProfile.Username}`
			end,
		}),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("Import & Export", {
		UI.Label"Not saved/imported:",
		UI.Label"- Webhook URL, Dashboard API key",
		UI.Label"- Sticker discard and bq discard",
		UI.Button("Export config to clipboard", "config_export"),
		UI.Label"This will replace your loaded config",
		UI.TextBox("Import config", "config_import", nil, { Clear = true }),
	}, { Right = true, Enabled_D = true }),
})
end __DARKLUA_BUNDLE_MODULES.aJ=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aJ if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aJ=v end return v.c end end do local function __modImpl()
return {
__DARKLUA_BUNDLE_MODULES.aA(),
__DARKLUA_BUNDLE_MODULES.aB(),
__DARKLUA_BUNDLE_MODULES.aC(),
__DARKLUA_BUNDLE_MODULES.aD(),
__DARKLUA_BUNDLE_MODULES.aE(),
__DARKLUA_BUNDLE_MODULES.aF(),
__DARKLUA_BUNDLE_MODULES.aG(),
__DARKLUA_BUNDLE_MODULES.aH(),
__DARKLUA_BUNDLE_MODULES.aI(),
__DARKLUA_BUNDLE_MODULES.aJ(),
nil,
}
end __DARKLUA_BUNDLE_MODULES.aK=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aK if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aK=v end return v.c end end do local function __modImpl()
return "Atlas v1.3.0"
end __DARKLUA_BUNDLE_MODULES.aL=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aL if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aL=v end return v.c end end do local function __modImpl()
const Utils = __DARKLUA_BUNDLE_MODULES.P()

const BUTTON = Color3.fromRGB(44, 47, 61)
const GAP = 8

const function label(parent, name, font, size)	
const text = Instance.new"TextLabel"	
text.Name = name
	text.BackgroundTransparency = 1
	text.Font = font
	text.TextColor3 = Color3.new(1, 1, 1)
	text.TextSize = size
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextYAlignment = Enum.TextYAlignment.Top
	text.Text = ""
	text.Parent = parent
	return text
end

const function row(parent, name, height)	
const frame = Instance.new"Frame"	
frame.Name = name
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Size = UDim2.new(1, 0, 0, height)
	frame.Parent = parent
	return frame
end

local notification_instance
const function clone_notification()
	if not notification_instance then
		const frame = Instance.new"Frame"		
notification_instance = frame

		frame.Active = true
		frame.AutomaticSize = Enum.AutomaticSize.Y
		frame.BackgroundColor3 = Utils.BackgroundColor
		frame.BackgroundTransparency = 0.05
		frame.BorderSizePixel = 0
		frame.Size = UDim2.fromScale(1, 0)
		Utils.AddCorner(frame, 10)
		Utils.AddPadding(frame, { Top = 14, Bottom = 14, Left = 14, Right = 14 })
		Utils.AddListLayout(frame, 8)

		const message = row(frame, "Message", 0)
		message.AutomaticSize = Enum.AutomaticSize.Y
		Utils.AddListLayout(message, 3)

		const header = row(message, "Header", 18)
		header.AutomaticSize = Enum.AutomaticSize.Y

		const title = label(header, "Title", Enum.Font.GothamBold, 14)
		title.AutomaticSize = Enum.AutomaticSize.Y
		title.Size = UDim2.fromScale(1, 0)
		title.TextWrapped = true

		const countdown = label(header, "Countdown", Enum.Font.GothamMedium, 11)
		countdown.AnchorPoint = Vector2.new(1, 0)
		countdown.TextXAlignment = Enum.TextXAlignment.Right
		countdown.TextYAlignment = Enum.TextYAlignment.Center
		countdown.Position = UDim2.new(1, -20, 0, -3)
		countdown.Size = UDim2.fromOffset(56, 18)

		const close = Instance.new"ImageButton"		
close.AnchorPoint = Vector2.new(1, 0)
		close.BackgroundTransparency = 1
		close.Image = Utils.Indicator
		close.Rotation = 90
		close.Position = UDim2.fromScale(1, 0)
		close.Size = UDim2.fromOffset(16, 16)
		close.Parent = header

		const description = label(message, "Description", Enum.Font.Gotham, 12)
		description.AutomaticSize = Enum.AutomaticSize.Y
		description.Size = UDim2.fromScale(1, 0)
		description.TextWrapped = true

		const actions = row(frame, "Actions", 30)
		Utils.AddListLayout(actions, GAP).FillDirection = Enum.FillDirection.Horizontal

		const progress = row(frame, "Progress", 3)
		progress.BackgroundColor3 = BUTTON
		progress.BackgroundTransparency = 0
		Utils.AddCorner(progress, 2)

		const fill = row(progress, "Fill", 3)
		fill.BackgroundTransparency = 0
		Utils.AddCorner(fill, 2)
	end

	return (notification_instance 










):Clone()
end

const function create_action(text, order, count)	
const button = Instance.new"TextButton"	
button.AutoButtonColor = true
	button.BackgroundColor3 = if order == 1 then Utils.OriginalColor else BUTTON
	button.BorderSizePixel = 0
	button.Font = Enum.Font.GothamMedium
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextSize = 12
	button.Text = text
	button.TextTruncate = Enum.TextTruncate.AtEnd

	const total_gap = GAP * (count - 1)
	button.Size = UDim2.new(1 / count, -total_gap / count, 1, 0)
	Utils.AddCorner(button, 6)
	return button
end

return {
	CloneNotification = clone_notification,
	CreateAction = create_action,
}
end __DARKLUA_BUNDLE_MODULES.aM=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aM if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aM=v end return v.c end end do local function __modImpl()
const Prefabs = __DARKLUA_BUNDLE_MODULES.aM()
const RunService = __DARKLUA_BUNDLE_MODULES.a()
.RunService
const Utils = __DARKLUA_BUNDLE_MODULES.P()

const COLORS = {
	info = Utils.OriginalColor,
	success = Color3.fromRGB(94, 196, 139),
	warning = Color3.fromRGB(240, 177, 79),
	error = Color3.fromRGB(234, 107, 112),
}



















return function(parent)	
const container = Instance.new"Frame"	
container.AnchorPoint = Vector2.new(0, 1)
	container.BackgroundTransparency = 1
	container.Position = UDim2.new(0, 12, 1, -12)
	container.Size = UDim2.new(1, -24, 1, -24)
	container.Parent = parent

	const size_limit = Instance.new"UISizeConstraint"	
size_limit.MaxSize = Vector2.new(390, math.huge)
	size_limit.Parent = container

	const layout = Instance.new"UIListLayout"	
layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 8)
	layout.Parent = container

	
	const function notify(title, description, options)		
const notification = Prefabs.CloneNotification()
		const progress = notification.Progress
		const fill = progress.Fill

		const type_name = (options and options.Type) or "info"
		fill.BackgroundColor3 = COLORS[type_name] or COLORS.info

		const actions = if options then options.Actions else nil
		const action_count = if actions then #actions else 0
		notification.Actions.Visible = action_count > 0

		const duration = (options and options.Duration) or 4
		const timed = not (options and options.Persistent) and duration > 0 and duration < math.huge
		progress.Visible = timed

		const message = notification.Message
		message.Description.Text = description
		message.Description.Visible = description ~= ""

		const header = message.Header
		header.Title.Text = title
		header.Title.Size = UDim2.new(1, if timed then -84 else -23, 0, 18)
		header.Countdown.Visible = timed

		const function dismiss()
			if notification.Parent then
				notification:Destroy()
			end
		end

		if actions then
			for i, action in actions do
				const button = Prefabs.CreateAction(action.Text, i, action_count)
				button.Parent = notification.Actions

				button.Activated:Once(function()
					dismiss()
					const ok, err = pcall(action.Callback)

					if not ok then
						notify("Action Failed", `Notification action failed: {err}`, { Type = "error" })
					end
				end)
			end
		end

		if timed then
			const end_time = os.clock() + duration
			local seconds = math.ceil(duration)
			header.Countdown.Text = `{seconds}s`

			const timer = RunService.Heartbeat:Connect(function()
				const remaining = end_time - os.clock()
				if remaining <= 0 then
					dismiss()
					return
				end

				fill.Size = UDim2.fromScale(remaining / duration, 1)
				const next_seconds = math.ceil(remaining)

				if next_seconds ~= seconds then
					seconds = next_seconds
					header.Countdown.Text = `{seconds}s`
				end
			end)

			notification.Destroying:Once(function()
				timer:Disconnect()
			end)
		end

		header.ImageButton.Activated:Once(dismiss)
		notification.Parent = container
		return dismiss
	end

	return notify
end
end __DARKLUA_BUNDLE_MODULES.aN=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aN if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aN=v end return v.c end end do local function __modImpl()
const Utils = __DARKLUA_BUNDLE_MODULES.P()
const CreateBarButton = __DARKLUA_BUNDLE_MODULES.Z()

local log_label_instance

const function create_action_button(parent, name, x)	
const button = CreateBarButton(parent, name, UDim2.fromOffset(x, 2))
	button.Name = name .. "Button"
	button.BackgroundTransparency = 0
	button.Size = UDim2.fromOffset(60, 20)
	return button
end

const function CreateConsole()
	const main = Instance.new"Frame"	
main.Active = true
	main.BackgroundColor3 = Utils.BackgroundColor
	main.BackgroundTransparency = 0.05
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	main.Visible = false
	Utils.AddCorner(main, 5)

	const controls = Instance.new"Frame"	
controls.Name = "Controls"
	controls.BackgroundTransparency = 1
	controls.Position = UDim2.fromOffset(5, 29)
	controls.Size = UDim2.new(1, -10, 0, 24)
	controls.Parent = main

	const box = Instance.new"ScrollingFrame"	
box.AutomaticCanvasSize = Enum.AutomaticSize.XY
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.CanvasSize = UDim2.new()
	box.ElasticBehavior = Enum.ElasticBehavior.Never
	box.ScrollBarThickness = 6
	box.ScrollingDirection = Enum.ScrollingDirection.XY
	box.Position = UDim2.fromOffset(5, 58)
	box.Size = UDim2.new(1, -10, 1, -63)
	const layout = Utils.AddListLayout(box, 4)
	box.Parent = main

	return {
		Main = main,
		Box = box,
		Layout = layout,
		CopyButton = create_action_button(controls, "Copy", 0),
		ClearButton = create_action_button(controls, "Clear", 64),
	}
end

const function CloneLogLabel()	
	
const instance = log_label_instance
	if instance then return instance:Clone() end
	

	const label = Instance.new"TextLabel"	
label.AutomaticSize = Enum.AutomaticSize.X
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Ubuntu
	label.RichText = true
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Size = UDim2.fromOffset(0, 15)

	log_label_instance = label
	return label:Clone()
end

return {
	CreateConsole = CreateConsole,
	CloneLogLabel = CloneLogLabel,
}
end __DARKLUA_BUNDLE_MODULES.aO=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aO if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aO=v end return v.c end end do local function __modImpl()




local config = { spaces = 4, highlighting = true }
local clonef = clonefunction
local str = string
local gme = game
local sub = clonef(str.sub)
local format = clonef(str.format)
local rep = clonef(str.rep)
local byte = clonef(str.byte)
local match = clonef(str.match)
local getfn = clonef(gme.GetFullName)
local info = clonef(debug.getinfo)
local huge = math.huge 
local Type = clonef(typeof)
local Pairs = clonef(pairs)
local Assert = clonef(assert)
local tostring = clonef(tostring)
local concat = clonef(table.concat)
local getmet = clonef(getmetatable)
local rawget = clonef(rawget)
local rawset = clonef(rawset)
local Tab = rep(" ", config.spaces or 4)
local Serialize


local DataTypes = {
	Axes = true,
	BrickColor = true,
	CatalogSearchParams = true,
	CFrame = true,
	Color3 = true,
	ColorSequence = true,
	ColorSequenceKeypoint = true,
	DateTime = true,
	DockWidgetPluginGuiInfo = true,
	Enum = true,
	Faces = true,
	Instance = true,
	NumberRange = true,
	NumberSequence = true,
	NumberSequenceKeypoint = true,
	OverlapParams = true,
	PathWaypoint = true,
	PhysicalProperties = true,
	Random = true,
	Ray = true,
	RaycastParams = true,
	RaycastResult = true,
	Rect = true,
	Region3 = true,
	Region3int16 = true,
	TweenInfo = true,
	UDim = true,
	UDim2 = true,
	Vector2 = true,
	Vector2int16 = true,
	Vector3 = true,
	Vector3int16 = true,
}

local function Tostring(obj)
	local mt, r, b = getmet(obj)
	if not mt or Type(mt) ~= "table" then
		return tostring(obj)
	end

	b = rawget(mt, "__tostring")
	rawset(mt, "__tostring", nil)
	r = tostring(obj)
	rawset(mt, "__tostring", b)
	return r
end

local function serializeArgs(...)
	local Serialized = {} 

	for i, v in Pairs{ ... }do
		local valueType = Type(v)
		local SerializeIndex = #Serialized + 1
		if valueType == "string" then
			Serialized[SerializeIndex] = format('<font color="#00ff00">"%s"</font>', v)
		elseif valueType == "table" then
			Serialized[SerializeIndex] = Serialize(v, 0)
		else
			Serialized[SerializeIndex] = Tostring(v)
		end
	end

	return concat(Serialized, ", ")
end

local function formatFunction(func)
	if info then 
		local proto = info(func)
		local params = {}

		if proto.nparams then
			for i = 1, proto.nparams do
				params[i] = format("p%d", i)
			end
			if proto.isvararg then
				params[#params + 1] = "..."
			end
		end

		return format(
			'function (%s) --[[ Function Name: "%s" ]] end',
			concat(params, ", "),
			proto.namewhat or proto.name or ""
		)
	end
	return "function () end" 
end

local function formatString(str)
	local Pos = 1
	local String = {}
	while Pos <= #str do
		local Key = sub(str, Pos, Pos)
		if Key == "\n" then
			String[Pos] = "\\n"
		elseif Key == "\t" then
			String[Pos] = "\\t"
		elseif Key == '"' then
			String[Pos] = '\\"'
		else
			local Code = byte(Key)
			if Code < 32 or Code > 126 then
				String[Pos] = format("\\%d", Code)
			else
				String[Pos] = Key
			end
		end
		Pos = Pos + 1
	end
	return concat(String)
end


local function formatNumber(numb)
	if numb == huge then
		return "math.huge"
	elseif numb == -huge then
		return "-math.huge"
	end
	return Tostring(numb)
end

local function formatIndex(idx, scope)
	local indexType = Type(idx)
	local finishedFormat = idx

	if indexType == "string" then
		if match(idx, "[^_%a%d]+") then
			finishedFormat =
				format(config.highlighting and '<font color="#00ff00">"%s"</font>' or '"%s"', formatString(idx))
		else
			return idx
		end
	elseif indexType == "table" then
		scope = scope + 1
		finishedFormat = Serialize(idx, scope)
	elseif indexType == "number" or indexType == "boolean" then
		if config.highlighting then
			finishedFormat = format('<font color="#ffff00">%s</font>', formatNumber(idx))
		else
			finishedFormat = formatNumber(idx)
		end
	elseif indexType == "function" then
		finishedFormat = formatFunction(idx)
	elseif indexType == "Instance" then
		finishedFormat = getfn(idx)
	else
		finishedFormat = Tostring(idx)
	end

	return format("[%s]", finishedFormat)
end

Serialize = function(tbl, scope, checked)
	checked = checked or {}

	if checked[tbl] then
		return format('"%s -- recursive table"', Tostring(tbl))
	end

	checked[tbl] = true
	scope = scope or 0

	local Serialized = {} 
	local scopeTab = rep(Tab, scope)
	local scopeTab2 = rep(Tab, scope + 1)

	local tblLen = 0
	for i, v in Pairs(tbl) do
		local IndexNeeded = tblLen + 1 ~= i
		local formattedIndex = format(IndexNeeded and "%s = " or "", formatIndex(i, scope))
		local valueType = Type(v)
		local SerializeIndex = #Serialized + 1

		if valueType == "string" then 
			Serialized[SerializeIndex] = format(
				config.highlighting and '%s%s<font color="#00ff00">"%s"</font>,\n' or '%s%s"%s",\n',
				scopeTab2,
				formattedIndex,
				formatString(v)
			)
		elseif valueType == "number" or valueType == "boolean" then
			Serialized[SerializeIndex] = format(
				config.highlighting and '%s%s<font color="#ffff00">%s</font>,\n' or "%s%s%s,\n",
				scopeTab2,
				formattedIndex,
				formatNumber(v)
			)
		elseif valueType == "table" then
			Serialized[SerializeIndex] =
				format("%s%s%s,\n", scopeTab2, formattedIndex, Serialize(v, scope + 1, checked))
		elseif valueType == "userdata" then
			Serialized[SerializeIndex] = format("%s%s newproxy(),\n", scopeTab2, formattedIndex)
		elseif valueType == "function" then
			Serialized[SerializeIndex] = format("%s%s%s,\n", scopeTab2, formattedIndex, formatFunction(v))
		elseif valueType == "Instance" then
			Serialized[SerializeIndex] = format("%s%s%s,\n", scopeTab2, formattedIndex, getfn(v))
		elseif DataTypes[valueType] then
			Serialized[SerializeIndex] = format("%s%s%s.new(%s),\n", scopeTab2, formattedIndex, valueType, Tostring(v))
		else
			Serialized[SerializeIndex] = format('%s%s"%s",\n', scopeTab2, formattedIndex, Tostring(v)) 
		end

		tblLen = tblLen + 1 
	end

	
	local lastValue = Serialized[#Serialized]
	if lastValue then
		Serialized[#Serialized] = `{sub(lastValue, 0, -3)}\n`
	end

	if tblLen > 0 then
		if scope < 1 then
			return format("{\n%s}", concat(Serialized))
		else
			return format("{\n%s%s}", concat(Serialized), scopeTab)
		end
	else
		return "{}"
	end
end

local Serializer = {}

Serializer.Serialize=function(tbl)	
if Type(tbl) ~= "table" then
		error"invalid argument #1 to 'Serialize' (table expected)"	
end
	Assert(Type(tbl) == "table", "")
	return Serialize(tbl)
end

Serializer.FormatArguments=function(...)	
return serializeArgs(...)
end

Serializer.FormatString=function(str)	
if Type(str) ~= "string" then
		error"invalid argument #1 to 'FormatString' (string expected)"	
end
	return formatString(str)
end

Serializer.UpdateConfig=function(options)	
Assert(Type(options) == "table", "invalid argument #1 to 'UpdateConfig' (table expected)")
	config.spaces = options.spaces or 4
	config.highlighting = options.highlighting
	Tab = rep(" ", config.spaces or 4)
end

return Serializer
end __DARKLUA_BUNDLE_MODULES.aP=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aP if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aP=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const RunService = __DARKLUA_BUNDLE_MODULES.a()
.RunService

const Serializer = __DARKLUA_BUNDLE_MODULES.aP()
const Prefabs = __DARKLUA_BUNDLE_MODULES.aO()

const MAX_LOG_ROWS = 30
const INFO_COLOR = Color3.new(1, 1, 1)
const WARN_COLOR = Color3.fromRGB(255, 230, 30)
const ERROR_COLOR = Color3.fromRGB(255, 0, 0)
const TABLE_COLOR = Color3.fromRGB(200, 200, 255)

const function format_values(...)	
	const count = select("#", ...)
	if count == 1 then return tostring((...)) end
	

	const values = table.create(count)

	for index = 1, count do
		values[index] = tostring(select(index, ...))
	end

	return table.concat(values, " ")
end

return function(box, layout)
	const label_pool= {}
	const log_queue= {}

	local status_label	
local status_text	
local status_print = false

	const function create_label()		
return table.remove(label_pool) or Prefabs.CloneLogLabel()
	end

	local pinned = true
	local scroll_pending = false

	const function is_scrolled_to_bottom()		
return box.CanvasPosition.Y >= box.AbsoluteCanvasSize.Y - box.AbsoluteWindowSize.Y - 1
	end

	box:GetPropertyChangedSignal"CanvasPosition":Connect(function()
		pinned = is_scrolled_to_bottom()
	end)

	const function scroll_to_bottom()
		if scroll_pending then
			return
		end

		scroll_pending = true
		RunService.Heartbeat:Once(function()
			scroll_pending = false
			const bottom = math.max(0, layout.AbsoluteContentSize.Y - box.AbsoluteWindowSize.Y)
			box.CanvasPosition = Vector2.new(box.CanvasPosition.X, bottom)
			pinned = true
		end)
	end

	const function should_follow()		
return pinned or is_scrolled_to_bottom()
	end

	const function clear()
		for _, label in log_queue do
			label.Parent = nil
			table.insert(label_pool, label)
		end
		table.clear(log_queue)

		if status_label then
			status_label.Parent = nil
			table.insert(label_pool, status_label)
			status_label = nil

			status_text = nil
			status_print = false
		end
	end

	const function copy()
		const notify = State.Notify		
const lines = table.create(#log_queue)

		for i, label in log_queue do
			local text = string.gsub(label.Text, '<font color="#00ff00">', "")
			text = string.gsub(text, '<font color="#ffff00">', "")
			text = string.gsub(text, "</font>", "")
			lines[i] = text
		end

		if #lines == 0 then
			notify("Console", "There is nothing to copy", { Type = "warning" })
			return
		end

		const ok, err = pcall(setclipboard, table.concat(lines, "\n"))
		if ok then
			notify("Console", "Console output copied", { Type = "success" })
		else
			notify("Console", `Copy failed: {err}`, { Type = "error" })
		end
	end

	const function append_lines(lines, color)
		const should_scroll = should_follow()
		local next_order = if #log_queue == 0 then 1 else log_queue[#log_queue].LayoutOrder + 1

		for _, line in lines do
			const old = if #log_queue == MAX_LOG_ROWS then table.remove(log_queue, 1) else nil
			const label = old or create_label()

			label.LayoutOrder = next_order
			next_order += 1

			label.TextColor3 = color
			label.Text = line

			
			if not old then label.Parent = box end
			table.insert(log_queue, label)
		end

		if status_label then
			status_label.LayoutOrder = next_order
		end

		if should_scroll then
			scroll_to_bottom()
		end
	end

	const function print(message_type, color, ...)
		const timestamp = `[{os.date"%X"}] [{message_type}] `
		const lines = format_values(...):split"\n"		
lines[1] = timestamp .. lines[1]
		append_lines(lines, color)
	end

	const function table_print(...)
		
		const count = select("#", ...)
		if count == 0 then return end
		

		const timestamp = `[{os.date"%X"}] [Table] `
		const lines= {}

		for index = 1, count do
			const value = select(index, ...)
			const serialized = tostring(if type(value) == "table" then Serializer.Serialize(value) else value)
			const chunk = serialized:split"\n"			
chunk[1] = timestamp .. chunk[1]

			if #chunk >= MAX_LOG_ROWS then
				
				table.move(chunk, #chunk - MAX_LOG_ROWS + 1, #chunk, 1, lines)
			else
				const drop = math.max(0, #lines + #chunk - MAX_LOG_ROWS)
				const keep = #lines - drop

				if drop > 0 then
					
					table.move(lines, drop + 1, #lines, 1)
				end

				
				table.move(chunk, 1, #chunk, keep + 1, lines)
			end
		end

		append_lines(lines, TABLE_COLOR)
	end

	
	const function status(ignore, ...)
		const output = format_values(...)
		if status_label and status_text == output then
			status_print = not ignore
			return
		end

		if status_print and status_text then
			print("Info", INFO_COLOR, status_text)
		end

		const label = status_label or create_label()
		if not status_label then
			label.LayoutOrder = if #log_queue == 0 then 1 else log_queue[#log_queue].LayoutOrder + 1
			label.TextColor3 = INFO_COLOR
			status_label = label
		end

		label.Text = output
		status_print = not ignore
		status_text = output

		if not label.Parent then
			const should_scroll = should_follow()
			label.Parent = box

			if should_scroll then
				scroll_to_bottom()
			end
		end
	end

	
	return {
		Clear = clear,
		Copy = copy,
		Log = function(...) print("Info", INFO_COLOR, ...) end,
		Warn = function(...) print("Warn", WARN_COLOR, ...) end,
		Error = function(...) print("Error", ERROR_COLOR, ...) end,
		Table = table_print,
		Status = status,
	}
end
end __DARKLUA_BUNDLE_MODULES.aQ=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aQ if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aQ=v end return v.c end end do local function __modImpl()
const SetupWindow = __DARKLUA_BUNDLE_MODULES.Y()
const Prefabs = __DARKLUA_BUNDLE_MODULES.aO()
const CreateOutput = __DARKLUA_BUNDLE_MODULES.aQ()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const GuiService = Services.GuiService
const GAP = 8










return function(parent, main_window)	
const console = Prefabs.CreateConsole()
	const main = console.Main

	const size = Vector2.new(450, main_window.AbsoluteSize.Y)
	const window = SetupWindow(main, "Atlas Console", parent, size, Vector2.new(300, 180))

	const output = CreateOutput(console.Box, console.Layout)
	console.CopyButton.Activated:Connect(output.Copy)
	console.ClearButton.Activated:Connect(output.Clear)

	const function Toggle()
		if main.Visible then
			main.Visible = false
		else
			const size = window.SetSize(window.GetExpandedSize().X, main_window.AbsoluteSize.Y)
			const width = size.X

			
			const viewport = parent.AbsoluteSize
			const right = main_window.AbsolutePosition.X + main_window.AbsoluteSize.X + GAP
			const x = math.clamp(right, GAP, math.max(GAP, viewport.X - width - GAP))

			main.Position = UDim2.fromOffset(x, main_window.AbsolutePosition.Y + GuiService:GetGuiInset().Y)
			main.Visible = true
		end
	end

	const Console= {
		Toggle = Toggle,

		Log = output.Log,
		Warn = output.Warn,
		Error = output.Error,
		Table = output.Table,
		Status = output.Status,
	}

	main.Parent = parent
	return Console
end
end __DARKLUA_BUNDLE_MODULES.aR=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aR if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aR=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const State = __DARKLUA_BUNDLE_MODULES.f()
const TweenService = __DARKLUA_BUNDLE_MODULES.a()
.TweenService

const Utils = __DARKLUA_BUNDLE_MODULES.P()
const AddCorner = Utils.AddCorner
const AddPadding = Utils.AddPadding
const AddListLayout = Utils.AddListLayout

const PAGE_LEFT = 95
const PAGE_TOP = 30
const NAV_HEIGHT = 23


















local tab_btn_instance
local tab_page_instance

local nav_row_instance
local nav_button_instance

const function clone_tab_button()
	if tab_btn_instance then
		return tab_btn_instance:Clone()
	end

	const button = (Instance.new"TextButton")	
button.AutoButtonColor = false
	button.BackgroundColor3 = Color3.new(1, 1, 1)
	button.BackgroundTransparency = 0.96
	button.BorderSizePixel = 0
	button.Text = ""
	button.Size = UDim2.new(1, 0, 0, 23)
	AddCorner(button, 4)

	const icon = Instance.new"ImageLabel"	
icon.BackgroundTransparency = 1
	icon.Position = UDim2.fromOffset(6, 6)
	icon.Size = UDim2.fromOffset(12, 12)
	icon.Parent = button

	const title = Instance.new"TextLabel"	
title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextColor3 = Color3.fromRGB(237, 237, 237)
	title.TextSize = 11.5
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Position = UDim2.fromOffset(22, 0)
	title.Size = UDim2.new(1, -24, 1, 0)
	title.Parent = button

	tab_btn_instance = button
	return button:Clone()
end

const function clone_tab_page()
	if tab_page_instance then
		return tab_page_instance:Clone()
	end

	const tab = (Instance.new"ScrollingFrame")	
tab.AutomaticCanvasSize = Enum.AutomaticSize.Y
	tab.BackgroundTransparency = 1
	tab.BorderSizePixel = 0
	tab.CanvasSize = UDim2.new()
	tab.ScrollBarThickness = 5
	tab.ScrollBarImageTransparency = 1
	tab.ScrollingDirection = Enum.ScrollingDirection.Y
	tab.VerticalScrollBarInset = Enum.ScrollBarInset.None
	tab.Position = UDim2.fromOffset(PAGE_LEFT, PAGE_TOP)
	tab.Size = UDim2.new(1, -PAGE_LEFT, 1, -PAGE_TOP)
	AddPadding(tab, { Bottom = 5 })

	const box = Instance.new"Frame"	
box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	box.Size = UDim2.new(1, -5, 1, 0)
	AddListLayout(box, 5)
	box.Parent = tab

	tab_page_instance = tab
	return tab:Clone()
end

const function clone_nav_row()	
if nav_row_instance then
		return nav_row_instance:Clone()
	end

	const row = Instance.new"Frame"	
row.BackgroundTransparency = 1
	row.BorderSizePixel = 0
	row.ClipsDescendants = true
	row.Position = UDim2.fromOffset(PAGE_LEFT, PAGE_TOP)
	row.Size = UDim2.new(1, -PAGE_LEFT - 5, 0, NAV_HEIGHT)
	row.Visible = false
	AddListLayout(row, 4).FillDirection = Enum.FillDirection.Horizontal

	nav_row_instance = row
	return row:Clone()
end

const function clone_nav_button()	
if nav_button_instance then
		return nav_button_instance:Clone()
	end

	const button = Instance.new"TextButton"	
button.AutoButtonColor = false
	button.AutomaticSize = Enum.AutomaticSize.X
	button.BackgroundColor3 = Utils.FolderColor
	button.BorderSizePixel = 0
	button.Font = Enum.Font.GothamBold
	button.TextColor3 = Color3.fromRGB(237, 237, 237)
	button.TextSize = 12
	button.Size = UDim2.fromOffset(0, NAV_HEIGHT)
	AddCorner(button, 4)
	AddPadding(button, { Left = 9, Right = 9 })

	nav_button_instance = button
	return button:Clone()
end

const function tween_button(target, transparency)
	
	if not target.Parent then
		return
	end

	TweenService:Create(target, Utils.Tween16, {
		BackgroundTransparency = transparency,
	}):Play()
end

return function(ui, title, icon, use_right, use_nav_bar)
	const button = clone_tab_button()
	button.TextLabel.Text = title
	button.ImageLabel.Image = icon or ""
	button.Parent = ui.TabButtons

	const tabs = ui.Tabs
	const tab_num = #tabs + 1

	const row = if use_nav_bar then clone_nav_row() else nil
	const page_top = if row then PAGE_TOP + NAV_HEIGHT + 4 else PAGE_TOP

	if row then
		row.Parent = ui.Main
	end

	const folders= {}
	const folder_groups= {}
	const nav_groups= {}
	local selected_group
	
const left_page = clone_tab_page()
	left_page.Position = UDim2.fromOffset(PAGE_LEFT, page_top)
	left_page.Size = UDim2.new(1, -PAGE_LEFT, 1, -page_top)
	left_page.Visible = false
	left_page.Parent = ui.Main
	local right_page

	if use_right then
		right_page = clone_tab_page()
		right_page.Visible = false
		right_page.Parent = ui.Main
	end

	button.MouseEnter:Connect(function()
		const sel = State.SelectedTab
		if not sel or sel.Index ~= tab_num then
			tween_button(button, 0.9)
		end
	end)

	button.MouseLeave:Connect(function()
		const sel = State.SelectedTab
		if not sel or sel.Index ~= tab_num then
			tween_button(button, 0.96)
		end
	end)

	const function SetLayout(desktop)
		if not right_page then
			return
		end

		const use_columns = desktop == true
		const half_sidebar = PAGE_LEFT / 2
		left_page.Size = if use_columns
			then UDim2.new(0.5, -half_sidebar, 1, -page_top)
			else UDim2.new(1, -PAGE_LEFT, 1, -page_top)

		right_page.Position = UDim2.new(0.5, half_sidebar, 0, page_top)
		right_page.Size = UDim2.new(0.5, -half_sidebar, 1, -page_top)
		right_page.Visible = left_page.Visible and use_columns

		for _, folder in folders do
			folder.SetLayout(use_columns)
		end
	end

	const function select_group(group)
		
		if selected_group == group then return end
		selected_group = group
		

		for _, grp in nav_groups do
			const selected = group == grp
			grp.Button.BackgroundColor3 = if selected then Utils.ObjectLightColor else Utils.FolderColor
			grp.Button.BackgroundTransparency = 0

			for _, folder in grp.Folders do
				folder.SetFiltered(not selected)
			end
		end

		left_page.CanvasPosition = Vector2.new()
		if right_page then
			right_page.CanvasPosition = Vector2.new()
		end
	end

	const function select_first_available()
		for _, group in nav_groups do
			if group.Button.Visible then
				select_group(group)
				return
			end
		end

		select_group(nil)
	end

	const function AddNavGroup(group_title, group_folders)
		const button = clone_nav_button()
		button.Text = group_title
		button.Parent = row

		const group= { Button = button, Folders = group_folders }
		table.insert(nav_groups, group)

		button.MouseEnter:Connect(function()
			if selected_group ~= group then
				TweenService:Create(button, Utils.Tween16, {
					BackgroundColor3 = Utils.ObjectLightColor,
					BackgroundTransparency = 0.3,
				}):Play()
			end
		end)

		button.MouseLeave:Connect(function()
			if selected_group ~= group then
				TweenService:Create(button, Utils.Tween16, {
					BackgroundColor3 = Utils.FolderColor,
					BackgroundTransparency = 0,
				}):Play()
			end
		end)

		const function refresh_group()
			local available = false
			for _, folder in group_folders do
				if not folder.IsHidden() then
					available = true
					break
				end
			end

			button.Visible = available
			if (not available and selected_group == group) or (available and not selected_group) then
				select_first_available()
			end
		end

		for _, folder in group_folders do
			folder_groups[folder] = group
			folder.SetFiltered(true)
			folder.OnAvailabilityChanged(refresh_group)
		end
		refresh_group()

		button.Activated:Connect(function()
			select_group(group)
		end)
	end

	const function SelectGroup(folder)
		const group = folder_groups[folder]

		if group and not folder.IsHidden() then
			select_group(group)
		end
	end

	const function SetVisible(visible)
		if row then
			row.Visible = visible
		end

		if right_page then
			right_page.Visible = visible and State.Desktop == true
		end

		left_page.Visible = visible
		tween_button(button, if visible then 0.85 else 0.96)
	end

	const function Select()
		const sel = State.SelectedTab
		SetLayout(State.Desktop)

		if sel then
			if sel.Index ~= tab_num then
				const prev_tab = tabs[sel.Index]

				if prev_tab then
					prev_tab.SetVisible(false)
				end
			end

			sel.Name = title
			sel.Index = tab_num
		else
			State.SelectedTab = {
				Name = title,
				Index = tab_num,
			}
		end

		SetVisible(true)
	end

	
	
	if #tabs == 1 then Select() end
	button.Activated:Connect(Select)

	













const Tab= {
		Folders = folders,
		Button = button,
		Left = left_page,
		Right = right_page,

		AddNavGroup = AddNavGroup,
		SelectGroup = SelectGroup,

		SetVisible = SetVisible,
		SetLayout = SetLayout,
		Select = Select,
	}

	SetLayout(State.Desktop)
	table.insert(tabs, Tab)
	return Tab
end
end __DARKLUA_BUNDLE_MODULES.aS=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aS if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aS=v end return v.c end end do local function __modImpl()
const Utils = __DARKLUA_BUNDLE_MODULES.P()
const AddCorner = Utils.AddCorner
const AddPadding = Utils.AddPadding
local result_instance

const function CreateContents(parent)
	const text_box = Instance.new"TextBox"	
text_box.BackgroundColor3 = Utils.ObjectColor
	text_box.BorderSizePixel = 0
	text_box.ClearTextOnFocus = false
	text_box.Font = Enum.Font.GothamMedium
	text_box.PlaceholderColor3 = Color3.fromRGB(200, 200, 200)
	text_box.PlaceholderText = "Placeholder..."
	text_box.TextColor3 = Color3.fromRGB(200, 200, 200)
	text_box.TextSize = 13
	text_box.TextXAlignment = Enum.TextXAlignment.Left
	text_box.Size = UDim2.new(1, -15, 0, 30)
	AddCorner(text_box, 4)
	AddPadding(text_box, { Left = 7 })
	text_box.Parent = parent

	const result_count = Instance.new"TextLabel"	
result_count.BackgroundTransparency = 1
	result_count.Font = Enum.Font.GothamMedium
	result_count.TextColor3 = Color3.fromRGB(200, 200, 200)
	result_count.TextSize = 13
	result_count.TextXAlignment = Enum.TextXAlignment.Left
	result_count.Text = "Search settings by name or section."
	result_count.Size = UDim2.new(1, -15, 0, 16)
	result_count.Parent = parent

	return {
		TextBox = text_box,
		TextLabel = result_count,
	}
end

const function CloneResult()
	if not result_instance then
		const button = Instance.new"TextButton"		
button.AutoButtonColor = false
		button.BackgroundColor3 = Utils.FolderColor
		button.BackgroundTransparency = 0
		button.BorderSizePixel = 0
		button.Text = ""
		button.Size = UDim2.new(1, -15, 0, 48)
		AddCorner(button, 4)

		const outline = Instance.new"UIStroke"		
outline.Name = "SelectionOutline"
		outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		outline.Thickness = 2
		outline.Enabled = false
		outline.Parent = button

		const title = Instance.new"TextLabel"		
title.Name = "Title"
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamMedium
		title.TextColor3 = Color3.fromRGB(200, 200, 200)
		title.TextSize = 15
		title.TextTruncate = Enum.TextTruncate.AtEnd
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Position = UDim2.fromOffset(10, 5)
		title.Size = UDim2.new(1, -190, 0, 18)
		title.Parent = button

		const path = Instance.new"TextLabel"		
path.Name = "Path"
		path.BackgroundTransparency = 1
		path.Font = Enum.Font.Gotham
		path.TextColor3 = Color3.fromRGB(165, 165, 165)
		path.TextTransparency = 0.1
		path.TextSize = 13
		path.TextTruncate = Enum.TextTruncate.AtEnd
		path.TextXAlignment = Enum.TextXAlignment.Left
		path.Position = UDim2.fromOffset(10, 25)
		path.Size = UDim2.new(1, -190, 0, 16)
		path.Parent = button

		const value = Instance.new"TextLabel"		
value.Name = "Value"
		value.BackgroundColor3 = Utils.ObjectLightColor
		value.BorderSizePixel = 0
		value.Font = Enum.Font.GothamMedium
		value.TextColor3 = Color3.fromRGB(200, 200, 200)
		value.TextSize = 14
		value.TextTruncate = Enum.TextTruncate.AtEnd
		value.Position = UDim2.new(1, -182, 0.25, 0)
		value.Size = UDim2.new(0, 146, 0.5, 0)
		AddCorner(value, 4)
		value.Parent = button

		const arrow = Instance.new"TextButton"		
arrow.Name = "Back"
		arrow.AutoButtonColor = false
		arrow.BackgroundTransparency = 1
		arrow.Text = ""
		arrow.Position = UDim2.new(1, -26, 0.5, -8)
		arrow.Size = UDim2.fromOffset(16, 16)
		arrow.Parent = button

		for i = 1, 2 do
			const stroke = Instance.new"Frame"			
stroke.Name = "Stroke"
			stroke.AnchorPoint = Vector2.new(0.5, 0.5)
			stroke.BackgroundColor3 = Color3.fromRGB(165, 170, 178)
			stroke.BorderSizePixel = 0
			stroke.Rotation = if i == 1 then 231 else 129
			stroke.Position = UDim2.fromOffset(8, if i == 1 then 6 else 10)
			stroke.Size = UDim2.fromOffset(6, 1)
			stroke.Parent = arrow
		end

		result_instance = button
	end

	return (result_instance 





):Clone()
end

return {
	CreateContents = CreateContents,
	CloneResult = CloneResult,
}
end __DARKLUA_BUNDLE_MODULES.aT=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aT if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aT=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const State = __DARKLUA_BUNDLE_MODULES.f()
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().Values

const UserInputService = __DARKLUA_BUNDLE_MODULES.a()
.UserInputService
const Listeners = __DARKLUA_BUNDLE_MODULES.e()

const CreateTab = __DARKLUA_BUNDLE_MODULES.aS()
const CreateFolder = __DARKLUA_BUNDLE_MODULES.ah()

const Utils = __DARKLUA_BUNDLE_MODULES.P()
const Prefabs = __DARKLUA_BUNDLE_MODULES.aT()

const MAX_RESULTS = 50



















const function is_open()	
const sel = State.SelectedTab
	return sel ~= nil and sel.Name == "Search"
end

return function(ui)	
const search_tab = CreateTab(ui, "Search")
	search_tab.Button:Destroy()

	const page = search_tab.Left
	const search_folder = CreateFolder(search_tab, "Search Results", page.Frame, nil, { Enabled = true })

	const results_box = search_folder.Box
	const contents = Prefabs.CreateContents(results_box)
	const result_count = contents.TextLabel
	const text_box = contents.TextBox

	const result_buttons= {}
	const button_items= {}
	local items= {}

	local previous_tab	
local search_query, selected_slot = "", 0
	local shown = 0

	const function select_result(slot)
		const old = selected_slot
		selected_slot = slot

		if old ~= 0 then
			result_buttons[old].SelectionOutline.Enabled = false
		end

		if slot ~= 0 then
			const button = result_buttons[slot]
			button.SelectionOutline.Color = Utils.MainColor()
			button.SelectionOutline.Enabled = true

			const window_height = page.AbsoluteWindowSize.Y
			const top = button.AbsolutePosition.Y - page.AbsolutePosition.Y
			const bottom = top + button.AbsoluteSize.Y

			if top < 0 or bottom > window_height then
				const offset = if top < 0 or button.AbsoluteSize.Y >= window_height then top else bottom - window_height
				const max_y = math.max(0, page.AbsoluteCanvasSize.Y - window_height)

				const position = page.CanvasPosition
				page.CanvasPosition = Vector2.new(position.X, math.clamp(position.Y + offset, 0, max_y))
			end
		end
	end

	const function navigate_to(slot)
		const item = button_items[slot]
		if item and item.IsAvailable() then
			text_box:ReleaseFocus()
			item.NavigateTo()
		end
	end

	const function refresh()
		select_result(0)
		page.CanvasPosition = Vector2.new()

		const old_shown = shown
		shown = 0

		if search_query == "" then
			result_count.Text = "Search settings by name or section"
		else
			local total = 0
			for _, item in items do
				if not item.IsAvailable() or not item.SearchText:find(search_query, 1, true) then
					continue
				end

				total += 1
				if total > MAX_RESULTS then
					continue
				end

				shown = total
				const slot = shown
				local button = result_buttons[slot]

				if not button then
					const btn = Prefabs.CloneResult()
					button = btn

					btn.LayoutOrder = slot + 2
					btn.Parent = results_box
					result_buttons[slot] = btn

					const function activate()
						navigate_to(slot)
					end

					btn.Activated:Connect(activate)
					btn.Back.Activated:Connect(activate)

					btn.MouseEnter:Connect(function()
						btn.BackgroundTransparency = 0.4
					end)
					btn.MouseLeave:Connect(function()
						btn.BackgroundTransparency = 0
					end)
				end

				if button_items[slot] ~= item then
					button_items[slot] = item
					button.Visible = true
					button.Path.Text = item.Path
					button.Title.Text = item.Title
				end

				const id = item.ID
				const value = if id then StateConfig[id] else nil

				if value == nil then
					button.Value.Text = item.Kind
				elseif type(value) == "boolean" then
					button.Value.Text = if value then "On" else "Off"
				elseif type(value) == "table" then
					const selected = {}
					for key, enabled in value do
						if enabled then
							table.insert(selected, key)
						end
					end

					table.sort(selected)
					button.Value.Text = if #selected > 0 then table.concat(selected, ", ") else "None"
				else
					button.Value.Text = tostring(value)
				end
			end

			result_count.Text = if shown == 0
				then "No matching pages or settings"
				elseif total > shown then `{shown} of {total} result(s)`
				else `{total} result(s) across the menu`
		end

		for slot = shown + 1, old_shown do
			result_buttons[slot].Visible = false
			button_items[slot] = nil
		end
	end

	const function close()
		text_box:ReleaseFocus()
		if is_open() and previous_tab then
			const tab = previous_tab
			previous_tab = nil
			tab.Select()
		end
	end

	text_box.FocusLost:Connect(function(entered)
		const slot = if selected_slot == 0 then 1 else selected_slot
		select_result(0)

		if entered and is_open() then
			navigate_to(slot)
		end
	end)

	
	Listeners.Add("search_navigation", UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Tab and is_open() and text_box:IsFocused() then
			const count = shown

			if count > 0 then
				const back = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
					or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)

				if back then
					select_result(if selected_slot <= 1 then count else selected_slot - 1)
				else
					select_result(selected_slot % count + 1)
				end
			end
		end
	end))

	text_box:GetPropertyChangedSignal"Text":Connect(function()
		const text = text_box.Text
		const cleaned, tabs = text:gsub("\t", "")

		if tabs > 0 then
			const cursor = text_box.CursorPosition
			text_box.Text = cleaned

			if cursor > 0 then
local _, tabs_before_cursor =text:sub(1, cursor - 1):gsub("\t", "")
				text_box.CursorPosition = cursor - tabs_before_cursor
			end
		end

		const query = string.lower(cleaned:match"^%s*(.-)%s*$"or "")
		if query ~= search_query then
			search_query = query
			refresh()
		end
	end)

	const function Toggle()
		if is_open() then
			close()
		else
			const sel = State.SelectedTab
			previous_tab = if sel then ui.Tabs[sel.Index] else nil
			search_tab.Select()

			text_box.Text = ""
			text_box:CaptureFocus()
		end
	end

	const function SetItems(new_items)
		items = new_items
		refresh()
	end

	return {
		TextBox = text_box,
		IsOpen = is_open,
		Close = close,

		Toggle = Toggle,
		SetItems = SetItems,
	}
end
end __DARKLUA_BUNDLE_MODULES.aU=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aU if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aU=v end return v.c end end do local function __modImpl()
const TweenService = __DARKLUA_BUNDLE_MODULES.a()
.TweenService
const Utils = __DARKLUA_BUNDLE_MODULES.P()

return function(target)
	const stroke = Instance.new"UIStroke"	stroke.Name = "SearchHighlight"
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = Utils.MainColor()
	stroke.Thickness = 3
	stroke.Parent = target

	task.delay(0.9, function()
		if not stroke.Parent then
			return
		end

		const tween = TweenService:Create(stroke, Utils.Tween16, {
			Transparency = 1,
		})

		
		tween.Completed:Once(function() stroke:Destroy() end)
		tween:Play()
	end)
end
end __DARKLUA_BUNDLE_MODULES.aV=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aV if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aV=v end return v.c end end do local function __modImpl()
local space_instance

return function(parent, height)
	if not space_instance then
		const space = Instance.new"Frame"		
space_instance = space

		space.BackgroundTransparency = 1
		space.Size = UDim2.new(1, 0, 0, 20)
	end

	const space = space_instance:Clone()
	if height then
		space.Size = UDim2.new(1, 0, 0, height)
	end

	space.Parent = parent
	return space
end
end __DARKLUA_BUNDLE_MODULES.aW=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aW if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aW=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Config = __DARKLUA_BUNDLE_MODULES.h()

const ShowIf = __DARKLUA_BUNDLE_MODULES.ad()
const Utils = __DARKLUA_BUNDLE_MODULES.P()
const AddCorner = Utils.AddCorner
local textbox_instance

const function clone_textbox()
	if not textbox_instance then
		const frame = Instance.new"Frame"		
textbox_instance = frame

		frame.BackgroundColor3 = Utils.ObjectColor
		frame.BorderSizePixel = 0
		frame.Size = UDim2.new(1, -15, 0, 20)
		AddCorner(frame, 4)

		const textbox = Instance.new"TextBox"		
textbox.BackgroundTransparency = 1
		textbox.ClearTextOnFocus = false
		textbox.Font = Enum.Font.GothamBold
		textbox.MultiLine = false
		textbox.PlaceholderColor3 = Color3.fromRGB(200, 200, 200)
		textbox.TextColor3 = Color3.fromRGB(200, 200, 200)
		textbox.TextSize = 13
		textbox.TextXAlignment = Enum.TextXAlignment.Left
		textbox.Text = ""
		textbox.Position = UDim2.fromOffset(10, 0)
		textbox.Size = UDim2.new(1, -10, 1, 0)
		textbox.Parent = frame
	end

	return (textbox_instance 


):Clone()
end

return function(
	parent,
	placeholder,
	id,
	initial_value,
	on_changed,
	options
)
	const instance = clone_textbox()
	const textbox = instance.TextBox

	const width = if options then options.Width else nil
	const number_mode = if options then options.Number else nil
	const clear_mode = if options then options.Clear else nil

	if width then
		instance.Size = UDim2.fromOffset(width, 20)
	end

	local text = if initial_value == nil then "" else tostring(initial_value)

	const function render_text(editing)
		textbox.Text = if editing then text elseif text == "" then placeholder else `{placeholder}: {text}`
	end

	
	render_text(false)
	textbox.Focused:Connect(function() render_text(true) end)
	

	textbox.FocusLost:Connect(function()
		const value = if number_mode then tonumber(textbox.Text) else textbox.Text
		if value then
			text = tostring(value)
			if on_changed then
				on_changed(id, value)
			end
		end

		
		if clear_mode then text = "" end
		render_text(false)
	end)

	Config.BindUpdate(instance, id, function(new_value)
		if clear_mode then
			return
		end

		if new_value == nil then
			text = ""
		elseif number_mode then
			const parsed = tonumber(new_value)
			text = if parsed then tostring(parsed) else ""
		else
			text = tostring(new_value)
		end

		render_text(textbox:IsFocused())
	end)

	local frame = instance
	if options and options.Indent then
		frame = Instance.new"Frame"		
frame.BackgroundTransparency = 1
		frame.Size = if width then UDim2.fromOffset(width + 22, 20) else instance.Size

		const icon = Instance.new"ImageLabel"		
icon.BackgroundTransparency = 1
		icon.Image = Utils.IndentIcon
		icon.Position = UDim2.fromOffset(5, 4)
		icon.Size = UDim2.fromOffset(12, 12)
		icon.Parent = frame

		instance.Position = UDim2.fromOffset(22, 0)
		instance.Size = UDim2.new(1, -22, 1, 0)
		instance.Parent = frame
	end

	ShowIf.Bind(frame, options and options.ShowIf)
	frame.Parent = parent
	return frame
end
end __DARKLUA_BUNDLE_MODULES.aX=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aX if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aX=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Config = __DARKLUA_BUNDLE_MODULES.h()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const TextService = Services.TextService
const TweenService = Services.TweenService

const CreateConfirm = __DARKLUA_BUNDLE_MODULES.ac()
const ShowIf = __DARKLUA_BUNDLE_MODULES.ad()
const Utils = __DARKLUA_BUNDLE_MODULES.P()
const AddCorner = Utils.AddCorner

const CLICK_EFFECT = "rbxassetid://266543268"
local button_instance

return function(parent, title, id, options)
	if not button_instance then
		const button = Instance.new"TextButton"		
button_instance = button

		button.AutoButtonColor = false
		button.BorderSizePixel = 0
		button.ClipsDescendants = true
		button.Font = Enum.Font.GothamBold
		button.TextColor3 = Color3.new(1, 1, 1)
		button.TextSize = 13
		button.Size = UDim2.fromOffset(91, 20)
		AddCorner(button, 4)
	end

	const instance = button_instance:Clone()
	Utils.BindMainColor(instance)
	instance.Text = title

	const confirm_msg = if options then options.Confirm else nil
	const confirm = if confirm_msg then CreateConfirm(title, confirm_msg) else nil

	const label_width = TextService:GetTextSize(title, 13, Enum.Font.GothamBold, Vector2.new(300, 0)).X + 20
	instance.Size = UDim2.fromOffset(label_width, 20)

	instance.Activated:Connect(function()
		const circle = Instance.new"ImageLabel"		
circle.BackgroundTransparency = 1
		circle.ImageTransparency = 0.5
		circle.Image = CLICK_EFFECT
		circle.Parent = instance

		const mouse = Services.UserInputService:GetMouseLocation()
		circle.Position = UDim2.fromOffset(mouse.X - circle.AbsolutePosition.X, mouse.Y - circle.AbsolutePosition.Y)

		const effect_size = instance.AbsoluteSize.X * 1.5
		const tween = TweenService:Create(circle, Utils.Tween16, {
			Size = UDim2.fromOffset(effect_size, effect_size),
			Position = UDim2.new(0.5, -effect_size / 2, 0.5, -effect_size / 2),
			ImageTransparency = 1,
		})

		
		tween.Completed:Once(function() circle:Destroy() end)
		tween:Play()

		if id and (not confirm or confirm()) then
			Config.RunAction(id)
		end
	end)

	ShowIf.Bind(instance, options and options.ShowIf)
	instance.Parent = parent
	return instance
end
end __DARKLUA_BUNDLE_MODULES.aY=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aY if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aY=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Config = __DARKLUA_BUNDLE_MODULES.h()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const GuiService = Services.GuiService

const CreateBarButton = __DARKLUA_BUNDLE_MODULES.Z()
const CreateButton = __DARKLUA_BUNDLE_MODULES.aY()
const CreateModal = __DARKLUA_BUNDLE_MODULES._()
const CreateSlider = __DARKLUA_BUNDLE_MODULES.am()
const CreateSpace = __DARKLUA_BUNDLE_MODULES.aW()
const CreateTextBox = __DARKLUA_BUNDLE_MODULES.aX()

const ShowIf = __DARKLUA_BUNDLE_MODULES.ad()
const Utils = __DARKLUA_BUNDLE_MODULES.P()
const ORIGINAL = Utils.OriginalColor
local colorpicker_instance

const function format_rgb(color)	
return string.format("%d, %d, %d", math.round(color.R * 255), math.round(color.G * 255), math.round(color.B * 255))
end

const function clone_colorpicker()
	if not colorpicker_instance then
		const palette = Instance.new"Frame"		
colorpicker_instance = palette

		palette.BackgroundTransparency = 1
		palette.BorderSizePixel = 0
		palette.Size = UDim2.fromOffset(180, 180)

		const drag = Instance.new"UIDragDetector"		
drag.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
		drag.Parent = palette

		const circle = Instance.new"ImageLabel"		
circle.BackgroundTransparency = 1
		circle.Image = "rbxassetid://102199950536953"
		circle.Size = UDim2.fromScale(1, 1)
		circle.Parent = palette

		const selector = Instance.new"ImageLabel"		
selector.AnchorPoint = Vector2.new(0.5, 0.5)
		selector.BackgroundTransparency = 1
		selector.Image = "rbxassetid://93079291196574"
		selector.Size = UDim2.fromOffset(20, 20)
		selector.Parent = circle
	end

	return (colorpicker_instance 




):Clone()
end

return function(
	ui,
	parent,
	title,
	id,
	initial_value,
	on_changed,
	options
)
	const ok, parsed_color = pcall(Color3.fromHex, initial_value)
	const initial_color = if ok then parsed_color else Utils.MainColor()

	const instance = CreateButton(parent, title)
	ShowIf.Bind(instance, options and options.ShowIf)

	local update_from_hsv	
local modal_frame
	
local current_color = initial_color
	local current_h, current_s, current_v = initial_color:ToHSV()

	const brightness_id = `colorpicker:{id}:brightness`
	const hex_id = `colorpicker:{id}:hex`
	const rgb_id = `colorpicker:{id}:rgb`

	instance.Activated:Connect(function()
		if modal_frame then
			modal_frame:Destroy()
			modal_frame = nil

			update_from_hsv = nil
			return
		end

		const modal = CreateModal(ui.Screen, ui.Main, "Color Picker")
		modal_frame = modal.Instance

		modal.Box.TextBox:Destroy()
		CreateSpace(modal.Box, 10)

		modal.Instance.Destroying:Once(function()
			modal_frame = nil
			update_from_hsv = nil
		end)

		const inset = GuiService:GetGuiInset()
		local hex_update		
local rgb_update
		
const picker = clone_colorpicker()
		const pointer = picker.ImageLabel.ImageLabel
		picker.Parent = modal.Box

		const slider = CreateSlider(modal.Box, "", brightness_id, 0, 1, current_v, function(_id, value)
			if update_from_hsv then
				update_from_hsv(current_h, current_s, value, true)
			end
		end, { Step = 0.01, NoTextBox = true })

		const update_brightness = Config.GetUpdateEvent(brightness_id)
		slider.BackgroundColor3 = Color3.new(1, 1, 1)

		for _, child in slider:GetChildren() do
			if child:IsA"GuiObject"and child.Name ~= "Drag" then
				child.Visible = false
			end
		end

		CreateTextBox(modal.Box, "Hex", hex_id, "", function(_id, value)
			if update_from_hsv and type(value) == "string" then
				const ok, parsed_color = pcall(Color3.fromHex, value)

				if ok then
					const h, s, v = parsed_color:ToHSV()
					update_from_hsv(h, s, v, true)
				else
					hex_update(`#{current_color:ToHex()}`)
				end
			end
		end)

		CreateTextBox(modal.Box, "RGB", rgb_id, "", function(_id, value)
			if update_from_hsv and type(value) == "string" then
				local r, g, b = value:match"^(%d+),%s*(%d+),%s*(%d+)$"				
r, g, b = tonumber(r), tonumber(g), tonumber(b)

				if r and g and b and r <= 255 and g <= 255 and b <= 255 then
					const color = Color3.fromRGB(r, g, b)
					const h, s, v = color:ToHSV()
					update_from_hsv(h, s, v, true)
				else
					rgb_update(format_rgb(current_color))
				end
			end
		end)

		hex_update = Config.GetUpdateEvent(hex_id)		
rgb_update = Config.GetUpdateEvent(rgb_id)
		
Config.Events[brightness_id] = nil
		Config.Events[hex_id] = nil
		Config.Events[rgb_id] = nil

		const bright_pointer = Instance.new"ImageLabel"		
bright_pointer.AnchorPoint = Vector2.new(0.5, 0.5)
		bright_pointer.BackgroundTransparency = 1
		bright_pointer.Image = "rbxassetid://15702060640"
		bright_pointer.Size = UDim2.fromOffset(20, 20)
		bright_pointer.Parent = slider

		const uigradient = Instance.new"UIGradient"		
uigradient.Parent = slider

		update_from_hsv = function(h, s, v, notify)
			current_h, current_s, current_v = h, s, v
			const color = Color3.fromHSV(h, s, v)
			current_color = color

			uigradient.Color = ColorSequence.new(Color3.new(), Color3.fromHSV(h, s, 1))
			bright_pointer.Position = UDim2.fromScale(v, 0.5)

			const radius = s / 2
			const angle = h * 2 * math.pi - math.pi
			pointer.Position = UDim2.fromScale(0.5 + math.cos(angle) * radius, 0.5 - math.sin(angle) * radius)

			if update_brightness then
				update_brightness(v)
			end

			const hex = `#{color:ToHex()}`
			hex_update(hex)
			rgb_update(format_rgb(color))

			if notify and on_changed then
				on_changed(id, hex)
			end
		end

		picker.UIDragDetector.DragContinue:Connect(function(pos)
			if update_from_hsv then
				const rel = (pos - inset - picker.AbsolutePosition) / picker.AbsoluteSize - Vector2.new(0.5, 0.5)
				const v = rel * Vector2.new(1, -1)

				const h = (math.atan2(v.Y, v.X) + math.pi) / (2 * math.pi)
				const s = math.min(v.Magnitude * 2, 1)
				update_from_hsv(h, s, current_v, true)
			end
		end)

		update_from_hsv(current_h, current_s, current_v)
		const reset_btn = CreateBarButton(modal.Bar, "Reset", UDim2.new(1, -155, 0, 3.5))

		reset_btn.Activated:Connect(function()
			if update_from_hsv then
				const h, s, v = ORIGINAL:ToHSV()
				update_from_hsv(h, s, v, true)
			end
		end)
	end)

	Config.GetEvents(id).Update = function(new_value)
		if type(new_value) == "string" then
			const ok, parsed_color = pcall(Color3.fromHex, new_value)

			if ok and parsed_color:ToHex() ~= current_color:ToHex() then
				current_color = parsed_color
				current_h, current_s, current_v = parsed_color:ToHSV()

				if update_from_hsv then
					update_from_hsv(current_h, current_s, current_v)
				end
			end
		end
	end

	return instance
end
end __DARKLUA_BUNDLE_MODULES.aZ=function()local v=__DARKLUA_BUNDLE_MODULES.cache.aZ if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.aZ=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Config = __DARKLUA_BUNDLE_MODULES.h()
const Utils = __DARKLUA_BUNDLE_MODULES.P()

const Highlight = __DARKLUA_BUNDLE_MODULES.aV()
const CreateTab = __DARKLUA_BUNDLE_MODULES.aS()
const CreateFolder = __DARKLUA_BUNDLE_MODULES.ah()
const CreateSpace = __DARKLUA_BUNDLE_MODULES.aW()
const CreateLabel = __DARKLUA_BUNDLE_MODULES.as()
const CreateSwitch = __DARKLUA_BUNDLE_MODULES.ae()
const CreateDropdown = __DARKLUA_BUNDLE_MODULES.ao()
const CreateSlider = __DARKLUA_BUNDLE_MODULES.am()
const CreateTextBox = __DARKLUA_BUNDLE_MODULES.aX()
const CreateButton = __DARKLUA_BUNDLE_MODULES.aY()
const CreateColorPicker = __DARKLUA_BUNDLE_MODULES.aZ()

const function set_value(id, value, silent)
	Config.Set(id, value, silent)
end

const function create_search_item(
	title,
	path,
	kind,
	id,
	target,
	tab,
	folder
)	
const function is_available()		
return target.Visible and not folder.IsHidden()
	end

	const function navigate_to()
		tab.Select()
		tab.SelectGroup(folder)
		folder.SetOpen(true)

		task.delay(0.12, function()
			local page = target.Parent
			while page and not page:IsA"ScrollingFrame"do
				page = page.Parent
			end

			if not page or not page:IsA"ScrollingFrame"then
				return
			end

			const target_y = target.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y - 12
			const max_y = math.max(0, page.AbsoluteCanvasSize.Y - page.AbsoluteWindowSize.Y)
			page.CanvasPosition = Vector2.new(0, math.clamp(target_y, 0, max_y))
			Highlight(target)
		end)
	end

	return {
		Title = title,
		Path = path,
		Kind = kind,
		ID = id,
		SearchText = string.lower(`{title}{id or ""}`),
		IsAvailable = is_available,
		NavigateTo = navigate_to,
	}
end

return function(ui, schema)	
const search_items = {}

	for _, tab_data in schema do
		local has_nav = false
		local use_right = false

		const folders= {}
		const groups= {}

		for _, child in tab_data.Children do
			if child.Kind == "navbar" then
				has_nav = true
				groups[child] = {}

				for _, folder in child.Children do
					table.insert(folders, {
						Data = folder,
						Group = child,
					})
				end
			else
				table.insert(folders, {
					Data = child,
				})
			end
		end

		for _, entry in folders do
			const options = entry.Data.Options
			if options and options.Right then
				use_right = true
				break
			end
		end

		
		const tab = CreateTab(ui, tab_data.Title, tab_data.Icon, use_right, has_nav)

		for _, entry in folders do
			const folder_data = entry.Data
			const group = entry.Group

			const folder = CreateFolder(
				tab,
				folder_data.Title,
				tab.Left.Frame,
				if tab.Right then tab.Right.Frame else nil,
				folder_data.Options
			)

			if group then
				table.insert(groups[group], folder)
			end

			if not folder_data.Children then
				continue
			end

			const path = if group and group.Title ~= folder_data.Title
				then `{tab_data.Title} / {group.Title} / {folder_data.Title}`
				else `{tab_data.Title} / {folder_data.Title}`

			for _, item in folder_data.Children do
				local target				
local kind
				
if item.Kind == "label" then
					CreateLabel(folder.Box, item.Text, item.ID, item.Options)
					continue
				elseif item.Kind == "space" then
					CreateSpace(folder.Box, item.Height)
					continue
				elseif item.Kind == "button" then
					target = CreateButton(folder.Box, item.Title, item.ID, item.Options)
					kind = "Button"
				elseif item.Kind == "switch" then
					const saved = Config.Values[item.ID]
					const initial_value = if type(saved) == "boolean" then saved else item.Default

					target = CreateSwitch(folder.Box, item.Title, item.ID, initial_value, set_value, item.Options)
					kind = "Switch"
				elseif item.Kind == "dropdown" then
					const saved = Config.Values[item.ID]
					const initial_value = if saved ~= nil then saved else item.Default

					const options = item.Options
					const on_change = if options and options.Clear then Config.RunAction else set_value

					local dropdown					
dropdown = CreateDropdown(
						folder.Box,
						item.Title,
						item.ID,
						item.Values,
						initial_value,
						on_change,
						options,
						function(height)
							folder.SetChildHeight(dropdown, height)
						end
					)

					target = dropdown
					kind = "Dropdown"
				elseif item.Kind == "slider" then
					kind = "Slider"
					const saved = Config.Values[item.ID]

					const initial_value = if type(saved) == "number"
							and saved <= item.Max
							and saved >= item.Min
						then saved
						else (item.Default or item.Min)

					target = CreateSlider(
						folder.Box,
						item.Title,
						item.ID,
						item.Min,
						item.Max,
						initial_value,
						set_value,
						item.Options
					)
				elseif item.Kind == "textbox" then
					const saved = Config.Values[item.ID]
					const initial_value = if saved ~= nil then saved else item.Default
					const options = item.Options

					const on_change= if options and options.Clear
						then Config.RunAction
						else set_value

					target = CreateTextBox(folder.Box, item.Title, item.ID, initial_value, on_change, options)
					kind = "TextBox"
				elseif item.Kind == "colorpicker" then
					const saved = Config.Values[item.ID]

					const initial_value = if type(saved) ~= "string"
						then (item.Default or `#{Utils.OriginalColor:ToHex()}`)
						else saved

					
					target = CreateColorPicker(ui, folder.Box, item.Title, item.ID, initial_value, set_value, item.Options)
					kind = "ColorPicker"
				else
					warn(`Unknown item kind: {item.Kind}`)
					continue
				end

				table.insert(search_items, create_search_item(item.Title, path, kind, item.ID, target, tab, folder))
			end
		end

		for _, child in tab_data.Children do
			if child.Kind == "navbar" then
				tab.AddNavGroup(child.Title, groups[child])
			end
		end
	end

	return search_items
end
end __DARKLUA_BUNDLE_MODULES.a_=function()local v=__DARKLUA_BUNDLE_MODULES.cache.a_ if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.a_=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const State = __DARKLUA_BUNDLE_MODULES.f()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const CoreGui = Services.CoreGui
const UserInputService = Services.UserInputService
const WaitWhile = Services.WaitWhile

const Listeners = __DARKLUA_BUNDLE_MODULES.e()
const Tasks = __DARKLUA_BUNDLE_MODULES.B()
const Hooks = __DARKLUA_BUNDLE_MODULES.v().List

const Utils = __DARKLUA_BUNDLE_MODULES.P()
const AddCorner = Utils.AddCorner
const AddPadding = Utils.AddPadding
const AddListLayout = Utils.AddListLayout

const CreateBarButton = __DARKLUA_BUNDLE_MODULES.Z()
const CreateNotification = __DARKLUA_BUNDLE_MODULES.aN()
const CreateConsole = __DARKLUA_BUNDLE_MODULES.aR()
const CreateSearch = __DARKLUA_BUNDLE_MODULES.aU()

const SetupWindow = __DARKLUA_BUNDLE_MODULES.Y()
const RenderSchema = __DARKLUA_BUNDLE_MODULES.a_()

return function(title_text)	
if _G.atlas then
		_G.atlas:Destroy()

		WaitWhile(function()
			return _G.atlas ~= nil
		end, 3)
	end

	const screen = Instance.new"ScreenGui"	
screen.DisplayOrder = -1	
screen.ScreenInsets = Enum.ScreenInsets.None
	screen.Parent = if gethui then gethui() else CoreGui
	_G.atlas = screen

	const desktop = screen.AbsoluteSize.X >= 850 and screen.AbsoluteSize.Y >= 500
	State.Desktop = desktop

	const initial_size = if desktop then Vector2.new(750, 407) else Vector2.new(450, 280)
	const tabs= {}

	



const main = (Instance.new"Frame")	
main.Active = true
	main.BackgroundColor3 = Utils.BackgroundColor
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	AddCorner(main, 5)
	main.Parent = screen

	const tabs_frame = Instance.new"Frame"	
tabs_frame.BackgroundColor3 = Utils.TabsBackColor
	tabs_frame.BorderSizePixel = 0
	tabs_frame.Position = UDim2.fromOffset(0, 25)
	tabs_frame.Size = UDim2.new(0, 90, 1, -25)
	AddCorner(tabs_frame, 5)
	tabs_frame.Parent = main

	const tab_buttons = Instance.new"ScrollingFrame"	
tab_buttons.AutomaticCanvasSize = Enum.AutomaticSize.Y
	tab_buttons.BackgroundTransparency = 1
	tab_buttons.BorderSizePixel = 0
	tab_buttons.CanvasSize = UDim2.new()
	tab_buttons.ScrollBarThickness = 0
	tab_buttons.ScrollingDirection = Enum.ScrollingDirection.Y
	tab_buttons.Position = UDim2.fromOffset(5, 5)
	tab_buttons.Size = UDim2.new(1, -5, 1, -10)
	AddPadding(tab_buttons, { Right = 10, Bottom = 10 })
	AddListLayout(tab_buttons, 4)
	tab_buttons.Parent = tabs_frame

	const function update_layout_mode(size)
		const new_desktop = size.X >= 700 and size.Y >= 350

		if new_desktop ~= State.Desktop then
			State.Desktop = new_desktop

			const selected = State.SelectedTab
			const tab = if selected then tabs[selected.Index] else nil

			if tab then
				tab.SetLayout(new_desktop)
			end
		end
	end

	const window = SetupWindow(main, title_text, screen, initial_size, Vector2.new(450, 280), {
		OnSizeChanged = update_layout_mode,
		PreviewDrag = true,
	})

	const title_bar = window.Bar
	const title_label = title_bar.TextLabel

	const function SetTitle(value)
		
		const custom_title = if value and value:match"%S"then value else nil
		title_label.Text = custom_title or title_text
	end

	main.Position = Utils.CenteredPosition(screen.AbsoluteSize, window.GetExpandedSize())

	State.Notify = CreateNotification(screen)
	local search
	
const console = CreateConsole(screen, main)
	const console_btn = CreateBarButton(title_bar, "Console", UDim2.new(1, -90, 0.1, 0))
	console_btn.Activated:Connect(console.Toggle)
	State.Console = console

	
	Listeners.Add("keybinds", UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Semicolon then
			if UserInputService:GetFocusedTextBox() then
				return
			end

			main.Visible = not main.Visible
			return
		end

		if search then
			if input.KeyCode == Enum.KeyCode.Escape and search.IsOpen() then
				search.Close()
				return
			end

			if input.KeyCode == Enum.KeyCode.F and (
				UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
				or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
			) then
				const focused = UserInputService:GetFocusedTextBox()
				if not focused or focused == search.TextBox then
					main.Visible = true
					window.SetCollapsed(false)
					search.Toggle()
				end
			end
		end
	end))

	screen.Destroying:Connect(function()
		State.Active = false
		Listeners.DisconnectAll()
		Tasks.CancelAll()

		



const gyro = State.Gyro
		const root = State.Root

		if gyro then
			gyro:Destroy()
			State.Gyro = nil
		end

		WaitWhile(function()
			return root.AssemblyLinearVelocity.Magnitude > 0.1
		end, 2)

		for hook in Hooks do
			restorefunction(hook)
		end

		if _G.atlas == screen then
			_G.atlas = nil
		end
	end)

	








const Load= function(self, schema)
		search = CreateSearch(self)
		const search_btn = CreateBarButton(title_bar, "Search", UDim2.new(1, -155, 0.1, 0))
		search_btn.Activated:Connect(search.Toggle)

		const search_items = RenderSchema(self, schema)
		search.SetItems(search_items)
	end

	return {
		Screen = screen,
		Main = main,
		TabButtons = tab_buttons,
		Tabs = tabs,

		SetTitle = SetTitle,
		Load = Load,
	}
end
end __DARKLUA_BUNDLE_MODULES.a0=function()local v=__DARKLUA_BUNDLE_MODULES.cache.a0 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.a0=v end return v.c end end do local function __modImpl()
return {
	BlueHQ = Vector3.new(282, 5, 83),
	RedHQ = Vector3.new(-325, 21, 197),
	GummyBearShop = Vector3.new(273, 25270, -785),
	DiamondMaskShop = Vector3.new(-337, 132, -390),
	LavaShop = Vector3.new(298, 26, 272),

	["Petal Shop"] = Vector3.new(-500, 50, 450),
	EventShop = Vector3.new(-230, 16, 400),
	BasicShop = Vector3.new(77, 5, 293),
	ProShop = Vector3.new(165, 69, -155),
	Mountaintop = Vector3.new(-19, 177, -160),
	CoconutShop = Vector3.new(-140, 72, 500),
	DapperBeequipShop = Vector3.new(504, 139, -366),
	DapperPlanterShop = Vector3.new(540, 139, -325),
	BadgeBearersGuild = Vector3.new(-390, 69, -25),
	MasterRoomShop = Vector3.new(-487, 70, 1),

	DigitalBeeShop = Vector3.new(-473, 61, 111),
	RoyalJellyShop = Vector3.new(-298, 52, 68),
	BasicEggShop = Vector3.new(-140, 2, 240),
	TreatShop = Vector3.new(-230, 5, 89),
}
end __DARKLUA_BUNDLE_MODULES.a1=function()local v=__DARKLUA_BUNDLE_MODULES.cache.a1 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.a1=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()














const function comes_before(a, b)	
return a.Priority < b.Priority or (a.Priority == b.Priority and a.Serial < b.Serial)
end

const function move_up(open_set, node)
	local index = node.Index

	while index > 1 do
		const parent_index = math.floor(index / 2)
		const parent = open_set[parent_index]

		if not comes_before(node, parent) then
			break
		end

		open_set[index] = parent
		parent.Index = index
		index = parent_index
	end

	open_set[index] = node
	node.Index = index
end

const function take_next(open_set)	
const first = open_set[1]
	const last = table.remove(open_set)
	const size = #open_set

	if size > 0 and last then
		local index = 1

		while index * 2 <= size do
			local child = index * 2
			if child < size and comes_before(open_set[child + 1], open_set[child]) then
				child += 1
			end

			
			const node = open_set[child]
			if not comes_before(node, last) then break end
			

			open_set[index] = node
			node.Index = index
			index = child
		end

		open_set[index] = last
		last.Index = index
	end

	return first
end

const function build_path(
	nodes,
	waypoints,
	goal,
	destination
)	
const path= {}
	local serial = goal
	local node = nodes[serial]

	while node do
		
		const parent = node.Parent
		if not parent then break end
		

		const point = {
			Position = waypoints[serial],
			Label = node.Label,
		}

		


serial = parent
		node = nodes[serial]
		path[#path + 1] = point
	end

	const count = #path
	for i = 1, math.floor(count / 2) do
		const j = count - i + 1
		path[i], path[j] = path[j], path[i]
	end

	const point = {
		Position = destination,
		Label = "",
	}

	



path[count + 1] = point
	return path
end

return function(
	waypoints,
	connections,
	start_serial,
	goal_serial,
	start,
	destination,
	cannon_links,
	blocked
)	
const blocked_edges = if blocked then blocked.Edges else nil
	const blocked_nodes = if blocked then blocked.Nodes else nil

	if blocked_nodes and (blocked_nodes[start_serial] or blocked_nodes[goal_serial]) then
		return nil
	end

	const goal = waypoints[goal_serial]
	const discounted_links = if cannon_links
			and next(cannon_links)
			and (destination - start).Magnitude >= 300
		then cannon_links
		else nil

	const first= {
		Serial = start_serial,
		Cost = 0,
		Heuristic = 0,
		Priority = 0,
		Index = 1,
		Label = "",
	}

	const open_set = { first }
	const nodes= { [start_serial] = first }

	while #open_set > 0 do
		const current = take_next(open_set)
		const serial = current.Serial

		if serial == goal_serial then
			return build_path(nodes, waypoints, serial, destination)
		end

		current.Index = 0
		const neighbors = connections[serial]
		const blocked_neighbors = if blocked_edges then blocked_edges[serial] else nil

		if not neighbors then
			continue
		end

		const position = waypoints[serial]
		const shortcuts = if discounted_links then discounted_links[serial] else nil
		local cannon_cost
		
for neighbor, label in neighbors do
			if (blocked_neighbors and blocked_neighbors[neighbor]) or (blocked_nodes and blocked_nodes[neighbor]) then
				continue
			end

			const known = nodes[neighbor]
			const target = waypoints[neighbor]

			if (known and known.Index == 0) or not target then
				continue
			end

			local edge_cost			
if shortcuts and shortcuts[neighbor] == label then
				edge_cost = cannon_cost or (start - position).Magnitude * 0.7
				cannon_cost = edge_cost
			else
				edge_cost = (target - position).Magnitude
			end

			const cost = current.Cost + edge_cost

			if known then
				if cost >= known.Cost then
					continue
				end

				known.Cost = cost
				known.Priority = cost + known.Heuristic
				known.Parent = serial
				known.Label = label
				move_up(open_set, known)
			else
				const heuristic = if discounted_links then 0 else (target - goal).Magnitude

				const node= {
					Serial = neighbor,
					Cost = cost,
					Heuristic = heuristic,
					Priority = cost + heuristic,
					Index = #open_set + 1,
					Parent = serial,
					Label = label,
				}

				nodes[neighbor] = node
				move_up(open_set, node)
			end
		end
	end

	return nil
end
end __DARKLUA_BUNDLE_MODULES.a2=function()local v=__DARKLUA_BUNDLE_MODULES.cache.a2 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.a2=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const Config = __DARKLUA_BUNDLE_MODULES.h()


















local decorations_destroyed = Config.State.hide_decorations == true
Config.Subscribe("hide_decorations", function(value)
	if value == true then
		decorations_destroyed = true
	end
end)

const is_blocked_fns= {
	Requires35Bees = function()
		return State.Bees < 35
	end,
	DecorationsDestroyed = function()
		return decorations_destroyed or Config.State.hide_decorations == true
	end,
}

const function block_edge(blocked, from, to)
	local row = blocked[from]

	if not row then
		row = {}
		blocked[from] = row
	end

	row[to] = true
end

return function(edge_rules, node_rules)	
const blocked_edges= {}
	const blocked_nodes= {}
	const checked= {}

	const function check_condition(condition)		
const previous = checked[condition]
		if previous ~= nil then
			return previous
		end

		const is_blocked_fn = is_blocked_fns[condition]
		local blocked = true

		if is_blocked_fn then
			blocked = is_blocked_fn()
		end

		checked[condition] = blocked
		return blocked
	end

	for condition, edges in edge_rules do
		if #edges == 0 or not check_condition(condition) then
			continue
		end

		for _, edge in edges do
			block_edge(blocked_edges, edge.From, edge.To)

			if edge.BothWays then
				block_edge(blocked_edges, edge.To, edge.From)
			end
		end
	end

	for condition, nodes in node_rules do
		if #nodes > 0 and check_condition(condition) then
			for _, id in nodes do
				blocked_nodes[id] = true
			end
		end
	end

	const edges = if next(blocked_edges) then blocked_edges else nil
	const nodes = if next(blocked_nodes) then blocked_nodes else nil
	return if edges or nodes then { Edges = edges, Nodes = nodes } else nil
end
end __DARKLUA_BUNDLE_MODULES.a3=function()local v=__DARKLUA_BUNDLE_MODULES.cache.a3 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.a3=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()












const function build(entries)	
	
const count = #entries
	if count == 0 then return nil end
	

	if count == 1 then
		return { Entry = entries[1], Axis = "X" }
	end

	const first = entries[1].Position
	local min_x, min_y, min_z = first.X, first.Y, first.Z
	local max_x, max_y, max_z = min_x, min_y, min_z

	for i = 2, count do
		const point = entries[i].Position
		min_x = math.min(min_x, point.X)
		min_y = math.min(min_y, point.Y)
		min_z = math.min(min_z, point.Z)

		max_x = math.max(max_x, point.X)
		max_y = math.max(max_y, point.Y)
		max_z = math.max(max_z, point.Z)
	end

	const x, y, z = max_x - min_x, max_y - min_y, max_z - min_z
	const axis= if x >= y and x >= z then "X" elseif y >= z then "Y" else "Z"

	table.sort(entries, function(a, b)
		return a.Position[axis] < b.Position[axis]
	end)

	const middle = (count + 1) // 2
	const left= {}
	const right= {}

	table.move(entries, 1, middle - 1, 1, left)
	table.move(entries, middle + 1, count, 1, right)

	return {
		Entry = entries[middle],
		Axis = axis,
		Left = build(left),
		Right = build(right),
	}
end

const function visit(
	node,
	point,
	best,
	best_sq,
	params,
	blocked_nodes
)	
const entry, axis = node.Entry, node.Axis
	local near, far = node.Left, node.Right

	const offset= (point )[axis] - (entry ).Position[axis]
	const split_sq = offset * offset

	if offset > 0 then
		near, far = far, near
	end

	if near then
		best, best_sq = visit(near, point, best, best_sq, params, blocked_nodes)
	end

	if not (split_sq <= best_sq) then
		return best, best_sq
	end

	const delta = entry.Position - point
	const distance_sq = delta:Dot(delta)
	if
		distance_sq < best_sq
		and not (blocked_nodes and blocked_nodes[entry.Id])
		and not (params and workspace:Raycast(point, delta, params))
	then
		best, best_sq = entry.Id, distance_sq
	end

	if far and split_sq <= best_sq then
		return visit(far, point, best, best_sq, params, blocked_nodes)
	end

	return best, best_sq
end

return function(points)
	const entries= {}
	for id, position in points do
		entries[#entries + 1] = { Id = id, Position = position }
	end

	const root = build(entries)
	return function(point, limit, params, blocked)		
if not root then
			return nil
		end

		const radius = limit or math.huge
		return (visit(root, point, nil, radius * radius, params, blocked))
	end
end
end __DARKLUA_BUNDLE_MODULES.a4=function()local v=__DARKLUA_BUNDLE_MODULES.cache.a4 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.a4=v end return v.c end end do local function __modImpl()
return {
	[1] = Vector3.new(47, 30, 479),
	[2] = Vector3.new(47, 30, 492),
	[3] = Vector3.new(47, 30, 505),
	[4] = Vector3.new(47, 30, 518),
	[5] = Vector3.new(47, 30, 531),
	[6] = Vector3.new(47, 30, 544),
	[7] = Vector3.new(47, 30, 557),
	[8] = Vector3.new(60, 30, 479),
	[9] = Vector3.new(60, 30, 492),
	[10] = Vector3.new(60, 30, 505),
	[11] = Vector3.new(60, 30, 518),
	[12] = Vector3.new(60, 30, 531),
	[13] = Vector3.new(60, 30, 544),
	[14] = Vector3.new(60, 30, 557),
	[15] = Vector3.new(73, 30, 479),
	[16] = Vector3.new(73, 30, 492),
	[17] = Vector3.new(73, 30, 505),
	[18] = Vector3.new(73, 30, 518),
	[19] = Vector3.new(73, 30, 531),
	[20] = Vector3.new(73, 30, 544),
	[21] = Vector3.new(73, 30, 557),
	[22] = Vector3.new(86, 30, 479),
	[23] = Vector3.new(86, 30, 492),
	[24] = Vector3.new(86, 30, 505),
	[25] = Vector3.new(86, 30, 518),
	[26] = Vector3.new(86, 30, 531),
	[27] = Vector3.new(86, 30, 544),
	[28] = Vector3.new(86, 30, 557),
	[31] = Vector3.new(99, 30, 505),
	[32] = Vector3.new(99, 30, 518),
	[33] = Vector3.new(99, 30, 531),
	[34] = Vector3.new(99, 30, 544),
	[35] = Vector3.new(99, 30, 557),
	[38] = Vector3.new(112, 30, 505),
	[39] = Vector3.new(112, 30, 518),
	[40] = Vector3.new(112, 30, 531),
	[41] = Vector3.new(112, 30, 544),
	[42] = Vector3.new(112, 30, 557),
	[43] = Vector3.new(89, 18, -61),
	[44] = Vector3.new(89, 18, -48),
	[45] = Vector3.new(89, 18, -35),
	[46] = Vector3.new(89, 18, -22),
	[47] = Vector3.new(89, 18, -9),
	[48] = Vector3.new(89, 18, 4),
	[49] = Vector3.new(102, 18, -61),
	[50] = Vector3.new(102, 18, -48),
	[51] = Vector3.new(102, 18, -35),
	[52] = Vector3.new(102, 18, -22),
	[53] = Vector3.new(102, 18, -9),
	[54] = Vector3.new(102, 18, 4),
	[55] = Vector3.new(115, 18, -61),
	[56] = Vector3.new(115, 18, -48),
	[57] = Vector3.new(115, 18, -35),
	[58] = Vector3.new(115, 18, -22),
	[59] = Vector3.new(115, 18, -9),
	[60] = Vector3.new(115, 18, 4),
	[61] = Vector3.new(128, 18, -61),
	[62] = Vector3.new(128, 18, -48),
	[63] = Vector3.new(128, 18, -35),
	[64] = Vector3.new(128, 18, -22),
	[65] = Vector3.new(128, 18, -9),
	[66] = Vector3.new(128, 18, 4),
	[67] = Vector3.new(141, 18, -61),
	[68] = Vector3.new(141, 18, -48),
	[69] = Vector3.new(141, 18, -35),
	[70] = Vector3.new(141, 18, -22),
	[71] = Vector3.new(141, 18, -9),
	[72] = Vector3.new(141, 18, 4),
	[73] = Vector3.new(154, 18, -61),
	[74] = Vector3.new(154, 18, -48),
	[75] = Vector3.new(154, 18, -35),
	[76] = Vector3.new(154, 18, -22),
	[77] = Vector3.new(154, 18, -9),
	[78] = Vector3.new(154, 18, 4),
	[79] = Vector3.new(167, 18, -61),
	[80] = Vector3.new(167, 18, -48),
	[81] = Vector3.new(167, 18, -35),
	[82] = Vector3.new(167, 18, -22),
	[83] = Vector3.new(167, 18, -9),
	[84] = Vector3.new(167, 18, 4),
	[85] = Vector3.new(180, 18, -61),
	[86] = Vector3.new(180, 18, -48),
	[87] = Vector3.new(180, 18, -35),
	[88] = Vector3.new(180, 18, -22),
	[89] = Vector3.new(180, 18, -9),
	[90] = Vector3.new(180, 18, 4),
	[91] = Vector3.new(193, 18, -61),
	[92] = Vector3.new(193, 18, -48),
	[93] = Vector3.new(193, 18, -35),
	[94] = Vector3.new(193, 18, -22),
	[95] = Vector3.new(193, 18, -9),
	[96] = Vector3.new(193, 18, 4),
	[97] = Vector3.new(206, 18, -61),
	[98] = Vector3.new(206, 18, -48),
	[99] = Vector3.new(206, 18, -35),
	[100] = Vector3.new(206, 18, -22),
	[101] = Vector3.new(206, 18, -9),
	[102] = Vector3.new(206, 18, 4),
	[103] = Vector3.new(29, 18, -48),
	[104] = Vector3.new(29, 18, -35),
	[105] = Vector3.new(29, 18, -22),
	[106] = Vector3.new(29, 18, -9),
	[107] = Vector3.new(29, 18, 4),
	[108] = Vector3.new(29, 18, 17),
	[109] = Vector3.new(29, 18, 30),
	[110] = Vector3.new(29, 18, 43),
	[112] = Vector3.new(42, 18, -48),
	[113] = Vector3.new(42, 18, -35),
	[114] = Vector3.new(42, 18, -22),
	[115] = Vector3.new(42, 18, -9),
	[116] = Vector3.new(42, 18, 4),
	[117] = Vector3.new(42, 18, 17),
	[118] = Vector3.new(42, 18, 30),
	[119] = Vector3.new(42, 18, 43),
	[121] = Vector3.new(55, 18, -48),
	[122] = Vector3.new(55, 18, -35),
	[123] = Vector3.new(55, 18, -22),
	[124] = Vector3.new(55, 18, -9),
	[125] = Vector3.new(55, 18, 4),
	[126] = Vector3.new(55, 18, 17),
	[127] = Vector3.new(55, 18, 30),
	[128] = Vector3.new(55, 18, 43),
	[130] = Vector3.new(68, 18, -48),
	[131] = Vector3.new(68, 18, -35),
	[132] = Vector3.new(68, 18, -22),
	[133] = Vector3.new(68, 18, -9),
	[134] = Vector3.new(68, 18, 4),
	[135] = Vector3.new(68, 18, 17),
	[136] = Vector3.new(68, 18, 30),
	[137] = Vector3.new(68, 18, 43),
	[139] = Vector3.new(81, 18, -48),
	[140] = Vector3.new(81, 18, -35),
	[141] = Vector3.new(81, 18, -22),
	[142] = Vector3.new(81, 18, -9),
	[143] = Vector3.new(81, 18, 4),
	[144] = Vector3.new(81, 18, 17),
	[146] = Vector3.new(81, 18, 43),
	[147] = Vector3.new(81, 18, 56),
	[148] = Vector3.new(-132, 18, 4),
	[149] = Vector3.new(-132, 18, 17),
	[151] = Vector3.new(-132, 18, 43),
	[152] = Vector3.new(-132, 18, 56),
	[153] = Vector3.new(-119, 18, 4),
	[154] = Vector3.new(-119, 18, 17),
	[155] = Vector3.new(-119, 18, 30),
	[156] = Vector3.new(-119, 18, 43),
	[157] = Vector3.new(-119, 18, 56),
	[158] = Vector3.new(-106, 18, 4),
	[159] = Vector3.new(-106, 18, 17),
	[160] = Vector3.new(-106, 18, 30),
	[161] = Vector3.new(-106, 18, 43),
	[162] = Vector3.new(-106, 18, 56),
	[163] = Vector3.new(169, 18, 20),
	[164] = Vector3.new(169, 18, 33),
	[165] = Vector3.new(169, 18, 46),
	[166] = Vector3.new(169, 18, 59),
	[167] = Vector3.new(182, 18, 20),
	[168] = Vector3.new(182, 18, 33),
	[169] = Vector3.new(182, 18, 46),
	[171] = Vector3.new(195, 18, 20),
	[172] = Vector3.new(195, 18, 33),
	[173] = Vector3.new(195, 18, 46),
	[174] = Vector3.new(195, 18, 59),
	[176] = Vector3.new(92, 34, 36),
	[177] = Vector3.new(92, 34, 49),
	[178] = Vector3.new(92, 34, 62),
	[179] = Vector3.new(105, 34, 23),
	[180] = Vector3.new(105, 34, 36),
	[181] = Vector3.new(105, 34, 49),
	[182] = Vector3.new(105, 34, 62),
	[183] = Vector3.new(118, 34, 23),
	[184] = Vector3.new(118, 34, 36),
	[185] = Vector3.new(118, 34, 49),
	[186] = Vector3.new(118, 34, 62),
	[188] = Vector3.new(131, 34, 36),
	[189] = Vector3.new(131, 34, 49),
	[190] = Vector3.new(131, 34, 62),
	[192] = Vector3.new(144, 34, 36),
	[193] = Vector3.new(144, 34, 49),
	[194] = Vector3.new(144, 34, 62),
	[195] = Vector3.new(157, 34, 23),
	[196] = Vector3.new(157, 34, 36),
	[197] = Vector3.new(157, 34, 49),
	[198] = Vector3.new(157, 34, 62),
	[199] = Vector3.new(121, 2, 149),
	[200] = Vector3.new(121, 2, 162),
	[201] = Vector3.new(121, 2, 175),
	[202] = Vector3.new(121, 2, 188),
	[203] = Vector3.new(121, 2, 201),
	[204] = Vector3.new(121, 2, 214),
	[205] = Vector3.new(121, 2, 227),
	[206] = Vector3.new(121, 2, 240),
	[207] = Vector3.new(134, 2, 149),
	[208] = Vector3.new(134, 2, 162),
	[209] = Vector3.new(134, 2, 175),
	[210] = Vector3.new(134, 2, 188),
	[211] = Vector3.new(134, 2, 201),
	[212] = Vector3.new(134, 2, 214),
	[213] = Vector3.new(134, 2, 227),
	[214] = Vector3.new(134, 2, 240),
	[215] = Vector3.new(147, 2, 149),
	[216] = Vector3.new(147, 2, 162),
	[217] = Vector3.new(147, 2, 175),
	[218] = Vector3.new(147, 2, 188),
	[219] = Vector3.new(147, 2, 201),
	[220] = Vector3.new(147, 2, 214),
	[221] = Vector3.new(147, 2, 227),
	[222] = Vector3.new(147, 2, 240),
	[223] = Vector3.new(160, 2, 149),
	[224] = Vector3.new(160, 2, 162),
	[225] = Vector3.new(160, 2, 175),
	[226] = Vector3.new(160, 2, 188),
	[227] = Vector3.new(160, 2, 201),
	[228] = Vector3.new(160, 2, 214),
	[229] = Vector3.new(160, 2, 227),
	[230] = Vector3.new(160, 2, 240),
	[231] = Vector3.new(173, 2, 149),
	[232] = Vector3.new(173, 2, 162),
	[233] = Vector3.new(173, 2, 175),
	[234] = Vector3.new(173, 2, 188),
	[235] = Vector3.new(173, 2, 201),
	[236] = Vector3.new(173, 2, 214),
	[237] = Vector3.new(173, 2, 227),
	[238] = Vector3.new(173, 2, 240),
	[239] = Vector3.new(186, 2, 149),
	[240] = Vector3.new(186, 2, 162),
	[241] = Vector3.new(186, 2, 175),
	[242] = Vector3.new(186, 2, 188),
	[243] = Vector3.new(186, 2, 201),
	[244] = Vector3.new(186, 2, 214),
	[245] = Vector3.new(186, 2, 227),
	[246] = Vector3.new(186, 2, 240),
	[247] = Vector3.new(199, 2, 149),
	[248] = Vector3.new(199, 2, 162),
	[249] = Vector3.new(199, 2, 175),
	[250] = Vector3.new(199, 2, 188),
	[251] = Vector3.new(199, 2, 201),
	[252] = Vector3.new(199, 2, 214),
	[253] = Vector3.new(199, 2, 227),
	[254] = Vector3.new(199, 2, 240),
	[255] = Vector3.new(212, 2, 149),
	[256] = Vector3.new(212, 2, 162),
	[257] = Vector3.new(212, 2, 175),
	[258] = Vector3.new(212, 2, 188),
	[259] = Vector3.new(212, 2, 201),
	[260] = Vector3.new(212, 2, 214),
	[261] = Vector3.new(212, 2, 227),
	[262] = Vector3.new(212, 2, 240),
	[263] = Vector3.new(225, 2, 149),
	[264] = Vector3.new(225, 2, 162),
	[265] = Vector3.new(225, 2, 175),
	[266] = Vector3.new(225, 2, 188),
	[267] = Vector3.new(225, 2, 201),
	[268] = Vector3.new(225, 2, 214),
	[269] = Vector3.new(225, 2, 227),
	[270] = Vector3.new(225, 2, 240),
	[271] = Vector3.new(238, 2, 149),
	[272] = Vector3.new(238, 2, 162),
	[273] = Vector3.new(238, 2, 175),
	[274] = Vector3.new(238, 2, 188),
	[275] = Vector3.new(238, 2, 201),
	[276] = Vector3.new(238, 2, 214),
	[277] = Vector3.new(238, 2, 227),
	[278] = Vector3.new(238, 2, 240),
	[279] = Vector3.new(29, 2, 68),
	[280] = Vector3.new(29, 2, 81),
	[281] = Vector3.new(29, 2, 94),
	[282] = Vector3.new(29, 2, 107),
	[283] = Vector3.new(29, 2, 120),
	[284] = Vector3.new(42, 2, 68),
	[285] = Vector3.new(42, 2, 81),
	[286] = Vector3.new(42, 2, 94),
	[287] = Vector3.new(42, 2, 107),
	[288] = Vector3.new(42, 2, 120),
	[289] = Vector3.new(55, 2, 68),
	[290] = Vector3.new(55, 2, 81),
	[291] = Vector3.new(55, 2, 94),
	[292] = Vector3.new(55, 2, 107),
	[293] = Vector3.new(55, 2, 120),
	[294] = Vector3.new(68, 2, 68),
	[295] = Vector3.new(68, 2, 81),
	[296] = Vector3.new(68, 2, 94),
	[297] = Vector3.new(68, 2, 107),
	[298] = Vector3.new(68, 2, 120),
	[299] = Vector3.new(81, 2, 68),
	[300] = Vector3.new(81, 2, 81),
	[301] = Vector3.new(81, 2, 94),
	[302] = Vector3.new(81, 2, 107),
	[303] = Vector3.new(81, 2, 120),
	[304] = Vector3.new(94, 2, 68),
	[305] = Vector3.new(94, 2, 81),
	[306] = Vector3.new(94, 2, 94),
	[307] = Vector3.new(94, 2, 107),
	[308] = Vector3.new(94, 2, 120),
	[309] = Vector3.new(107, 2, 68),
	[310] = Vector3.new(107, 2, 81),
	[311] = Vector3.new(107, 2, 94),
	[312] = Vector3.new(107, 2, 107),
	[313] = Vector3.new(107, 2, 120),
	[314] = Vector3.new(120, 2, 68),
	[315] = Vector3.new(120, 2, 81),
	[316] = Vector3.new(120, 2, 94),
	[317] = Vector3.new(120, 2, 107),
	[318] = Vector3.new(120, 2, 120),
	[319] = Vector3.new(133, 2, 68),
	[320] = Vector3.new(133, 2, 81),
	[321] = Vector3.new(133, 2, 94),
	[322] = Vector3.new(133, 2, 107),
	[323] = Vector3.new(133, 2, 120),
	[324] = Vector3.new(146, 2, 68),
	[325] = Vector3.new(146, 2, 81),
	[326] = Vector3.new(146, 2, 94),
	[327] = Vector3.new(146, 2, 107),
	[328] = Vector3.new(146, 2, 120),
	[329] = Vector3.new(159, 2, 68),
	[330] = Vector3.new(159, 2, 81),
	[331] = Vector3.new(159, 2, 94),
	[332] = Vector3.new(159, 2, 107),
	[333] = Vector3.new(159, 2, 120),
	[334] = Vector3.new(172, 2, 68),
	[335] = Vector3.new(172, 2, 81),
	[336] = Vector3.new(172, 2, 94),
	[337] = Vector3.new(172, 2, 107),
	[338] = Vector3.new(172, 2, 120),
	[339] = Vector3.new(185, 2, 68),
	[340] = Vector3.new(185, 2, 81),
	[341] = Vector3.new(185, 2, 94),
	[342] = Vector3.new(185, 2, 107),
	[343] = Vector3.new(185, 2, 120),
	[344] = Vector3.new(198, 2, 68),
	[345] = Vector3.new(198, 2, 81),
	[346] = Vector3.new(198, 2, 94),
	[347] = Vector3.new(198, 2, 107),
	[348] = Vector3.new(198, 2, 120),
	[349] = Vector3.new(211, 2, 68),
	[350] = Vector3.new(211, 2, 81),
	[351] = Vector3.new(211, 2, 94),
	[352] = Vector3.new(211, 2, 107),
	[353] = Vector3.new(211, 2, 120),
	[354] = Vector3.new(224, 2, 68),
	[355] = Vector3.new(224, 2, 81),
	[356] = Vector3.new(224, 2, 94),
	[357] = Vector3.new(224, 2, 107),
	[358] = Vector3.new(224, 2, 120),
	[359] = Vector3.new(237, 2, 68),
	[360] = Vector3.new(237, 2, 81),
	[361] = Vector3.new(237, 2, 94),
	[362] = Vector3.new(237, 2, 107),
	[363] = Vector3.new(237, 2, 120),
	[364] = Vector3.new(272, 2, 82),
	[365] = Vector3.new(272, 2, 95),
	[366] = Vector3.new(272, 2, 108),
	[367] = Vector3.new(272, 2, 121),
	[368] = Vector3.new(285, 2, 82),
	[369] = Vector3.new(285, 2, 95),
	[370] = Vector3.new(285, 2, 108),
	[371] = Vector3.new(285, 2, 121),
	[372] = Vector3.new(298, 2, 82),
	[373] = Vector3.new(298, 2, 95),
	[374] = Vector3.new(298, 2, 108),
	[375] = Vector3.new(298, 2, 121),
	[376] = Vector3.new(311, 2, 82),
	[377] = Vector3.new(311, 2, 95),
	[378] = Vector3.new(311, 2, 108),
	[379] = Vector3.new(311, 2, 121),
	[380] = Vector3.new(324, 2, 82),
	[381] = Vector3.new(324, 2, 95),
	[382] = Vector3.new(324, 2, 108),
	[383] = Vector3.new(324, 2, 121),
	[384] = Vector3.new(337, 2, 82),
	[385] = Vector3.new(337, 2, 95),
	[386] = Vector3.new(337, 2, 108),
	[387] = Vector3.new(337, 2, 121),
	[388] = Vector3.new(287, 56, 63),
	[389] = Vector3.new(287, 56, 76),
	[390] = Vector3.new(287, 56, 89),
	[391] = Vector3.new(300, 56, 63),
	[392] = Vector3.new(300, 56, 76),
	[393] = Vector3.new(300, 56, 89),
	[394] = Vector3.new(313, 56, 63),
	[395] = Vector3.new(313, 56, 76),
	[396] = Vector3.new(313, 56, 89),
	[397] = Vector3.new(326, 56, 63),
	[398] = Vector3.new(326, 56, 76),
	[399] = Vector3.new(326, 56, 89),
	[400] = Vector3.new(-372, 66, -214),
	[401] = Vector3.new(-372, 66, -201),
	[402] = Vector3.new(-372, 66, -188),
	[403] = Vector3.new(-372, 66, -175),
	[404] = Vector3.new(-372, 66, -162),
	[405] = Vector3.new(-372, 66, -149),
	[406] = Vector3.new(-372, 66, -136),
	[407] = Vector3.new(-372, 66, -123),
	[408] = Vector3.new(-372, 66, -110),
	[409] = Vector3.new(-372, 66, -97),
	[410] = Vector3.new(-372, 66, -84),
	[411] = Vector3.new(-372, 66, -71),
	[412] = Vector3.new(-359, 66, -214),
	[413] = Vector3.new(-359, 66, -201),
	[414] = Vector3.new(-359, 66, -188),
	[415] = Vector3.new(-359, 66, -175),
	[416] = Vector3.new(-359, 66, -162),
	[417] = Vector3.new(-359, 66, -149),
	[418] = Vector3.new(-359, 66, -136),
	[419] = Vector3.new(-359, 66, -123),
	[420] = Vector3.new(-359, 66, -110),
	[421] = Vector3.new(-359, 66, -97),
	[422] = Vector3.new(-359, 66, -84),
	[423] = Vector3.new(-359, 66, -71),
	[424] = Vector3.new(-346, 66, -214),
	[425] = Vector3.new(-346, 66, -201),
	[426] = Vector3.new(-346, 66, -188),
	[427] = Vector3.new(-346, 66, -175),
	[428] = Vector3.new(-346, 66, -162),
	[429] = Vector3.new(-346, 66, -149),
	[430] = Vector3.new(-346, 66, -136),
	[431] = Vector3.new(-346, 66, -123),
	[432] = Vector3.new(-346, 66, -110),
	[433] = Vector3.new(-346, 66, -97),
	[434] = Vector3.new(-346, 66, -84),
	[435] = Vector3.new(-346, 66, -71),
	[436] = Vector3.new(-333, 66, -214),
	[437] = Vector3.new(-333, 66, -201),
	[438] = Vector3.new(-333, 66, -188),
	[439] = Vector3.new(-333, 66, -175),
	[440] = Vector3.new(-333, 66, -162),
	[441] = Vector3.new(-333, 66, -149),
	[442] = Vector3.new(-333, 66, -136),
	[443] = Vector3.new(-333, 66, -123),
	[444] = Vector3.new(-333, 66, -110),
	[445] = Vector3.new(-333, 66, -97),
	[446] = Vector3.new(-333, 66, -84),
	[447] = Vector3.new(-333, 66, -71),
	[448] = Vector3.new(-320, 66, -214),
	[449] = Vector3.new(-320, 66, -201),
	[450] = Vector3.new(-320, 66, -188),
	[451] = Vector3.new(-320, 66, -175),
	[452] = Vector3.new(-320, 66, -162),
	[453] = Vector3.new(-320, 66, -149),
	[454] = Vector3.new(-320, 66, -136),
	[455] = Vector3.new(-320, 66, -123),
	[456] = Vector3.new(-320, 66, -110),
	[457] = Vector3.new(-320, 66, -97),
	[458] = Vector3.new(-320, 66, -84),
	[459] = Vector3.new(-320, 66, -71),
	[460] = Vector3.new(-307, 66, -214),
	[461] = Vector3.new(-307, 66, -201),
	[462] = Vector3.new(-307, 66, -188),
	[463] = Vector3.new(-307, 66, -175),
	[464] = Vector3.new(-307, 66, -162),
	[465] = Vector3.new(-307, 66, -149),
	[466] = Vector3.new(-307, 66, -136),
	[467] = Vector3.new(-307, 66, -123),
	[468] = Vector3.new(-307, 66, -110),
	[469] = Vector3.new(-307, 66, -97),
	[470] = Vector3.new(-307, 66, -84),
	[471] = Vector3.new(-307, 66, -71),
	[472] = Vector3.new(-294, 66, -214),
	[473] = Vector3.new(-294, 66, -201),
	[474] = Vector3.new(-294, 66, -188),
	[475] = Vector3.new(-294, 66, -175),
	[476] = Vector3.new(-294, 66, -162),
	[477] = Vector3.new(-294, 66, -149),
	[478] = Vector3.new(-294, 66, -136),
	[479] = Vector3.new(-294, 66, -123),
	[480] = Vector3.new(-294, 66, -110),
	[481] = Vector3.new(-294, 66, -97),
	[482] = Vector3.new(-294, 66, -84),
	[483] = Vector3.new(-294, 66, -71),
	[484] = Vector3.new(-281, 66, -214),
	[485] = Vector3.new(-281, 66, -201),
	[486] = Vector3.new(-281, 66, -188),
	[487] = Vector3.new(-281, 66, -175),
	[488] = Vector3.new(-281, 66, -162),
	[489] = Vector3.new(-281, 66, -149),
	[490] = Vector3.new(-281, 66, -136),
	[491] = Vector3.new(-281, 66, -123),
	[492] = Vector3.new(-281, 66, -110),
	[493] = Vector3.new(-281, 66, -97),
	[494] = Vector3.new(-281, 66, -84),
	[495] = Vector3.new(-281, 66, -71),
	[496] = Vector3.new(-268, 66, -214),
	[497] = Vector3.new(-268, 66, -201),
	[498] = Vector3.new(-268, 66, -188),
	[499] = Vector3.new(-268, 66, -175),
	[500] = Vector3.new(-268, 66, -162),
	[501] = Vector3.new(-268, 66, -149),
	[502] = Vector3.new(-268, 66, -136),
	[503] = Vector3.new(-268, 66, -123),
	[504] = Vector3.new(-268, 66, -110),
	[505] = Vector3.new(-268, 66, -97),
	[506] = Vector3.new(-268, 66, -84),
	[507] = Vector3.new(-268, 66, -71),
	[509] = Vector3.new(-255, 66, -201),
	[510] = Vector3.new(-255, 66, -188),
	[511] = Vector3.new(-255, 66, -175),
	[512] = Vector3.new(-255, 66, -162),
	[514] = Vector3.new(-255, 66, -136),
	[515] = Vector3.new(-255, 66, -123),
	[516] = Vector3.new(-255, 66, -110),
	[517] = Vector3.new(-255, 66, -97),
	[518] = Vector3.new(-255, 66, -84),
	[519] = Vector3.new(-255, 66, -71),
	[520] = Vector3.new(-242, 66, -214),
	[521] = Vector3.new(-242, 66, -201),
	[522] = Vector3.new(-242, 66, -188),
	[523] = Vector3.new(-242, 66, -175),
	[524] = Vector3.new(-242, 66, -162),
	[525] = Vector3.new(-242, 66, -149),
	[526] = Vector3.new(-242, 66, -136),
	[527] = Vector3.new(-242, 66, -123),
	[528] = Vector3.new(-242, 66, -110),
	[529] = Vector3.new(-242, 66, -97),
	[530] = Vector3.new(-242, 66, -84),
	[531] = Vector3.new(-242, 66, -71),
	[532] = Vector3.new(-229, 66, -214),
	[533] = Vector3.new(-229, 66, -201),
	[534] = Vector3.new(-229, 66, -188),
	[535] = Vector3.new(-229, 66, -175),
	[536] = Vector3.new(-229, 66, -162),
	[537] = Vector3.new(-229, 66, -149),
	[538] = Vector3.new(-229, 66, -136),
	[539] = Vector3.new(-229, 66, -123),
	[540] = Vector3.new(-229, 66, -110),
	[541] = Vector3.new(-229, 66, -97),
	[542] = Vector3.new(-229, 66, -84),
	[543] = Vector3.new(-229, 66, -71),
	[544] = Vector3.new(-216, 66, -214),
	[545] = Vector3.new(-216, 66, -201),
	[546] = Vector3.new(-216, 66, -188),
	[547] = Vector3.new(-216, 66, -175),
	[548] = Vector3.new(-216, 66, -162),
	[549] = Vector3.new(-216, 66, -149),
	[550] = Vector3.new(-216, 66, -136),
	[551] = Vector3.new(-216, 66, -123),
	[552] = Vector3.new(-216, 66, -110),
	[553] = Vector3.new(-216, 66, -97),
	[554] = Vector3.new(-216, 66, -84),
	[555] = Vector3.new(-216, 66, -71),
	[556] = Vector3.new(-203, 66, -214),
	[557] = Vector3.new(-203, 66, -201),
	[558] = Vector3.new(-203, 66, -188),
	[559] = Vector3.new(-203, 66, -175),
	[560] = Vector3.new(-203, 66, -162),
	[561] = Vector3.new(-203, 66, -149),
	[562] = Vector3.new(-203, 66, -136),
	[563] = Vector3.new(-203, 66, -123),
	[564] = Vector3.new(-203, 66, -110),
	[565] = Vector3.new(-203, 66, -97),
	[566] = Vector3.new(-203, 66, -84),
	[568] = Vector3.new(-190, 66, -214),
	[569] = Vector3.new(-190, 66, -201),
	[570] = Vector3.new(-190, 66, -188),
	[571] = Vector3.new(-190, 66, -175),
	[572] = Vector3.new(-190, 66, -162),
	[573] = Vector3.new(-190, 66, -149),
	[574] = Vector3.new(-190, 66, -136),
	[575] = Vector3.new(-190, 66, -123),
	[576] = Vector3.new(-190, 66, -110),
	[577] = Vector3.new(-190, 66, -97),
	[578] = Vector3.new(-190, 66, -84),
	[579] = Vector3.new(-190, 66, -71),
	[580] = Vector3.new(-177, 66, -214),
	[581] = Vector3.new(-177, 66, -201),
	[582] = Vector3.new(-177, 66, -188),
	[583] = Vector3.new(-177, 66, -175),
	[584] = Vector3.new(-177, 66, -162),
	[585] = Vector3.new(-177, 66, -149),
	[586] = Vector3.new(-177, 66, -136),
	[587] = Vector3.new(-177, 66, -123),
	[588] = Vector3.new(-177, 66, -110),
	[589] = Vector3.new(-177, 66, -97),
	[590] = Vector3.new(-177, 66, -84),
	[591] = Vector3.new(-177, 66, -71),
	[592] = Vector3.new(-164, 66, -214),
	[593] = Vector3.new(-164, 66, -201),
	[594] = Vector3.new(-164, 66, -188),
	[595] = Vector3.new(-164, 66, -175),
	[596] = Vector3.new(-164, 66, -162),
	[597] = Vector3.new(-164, 66, -149),
	[598] = Vector3.new(-164, 66, -136),
	[599] = Vector3.new(-164, 66, -123),
	[600] = Vector3.new(-164, 66, -110),
	[601] = Vector3.new(-164, 66, -97),
	[602] = Vector3.new(-164, 66, -84),
	[603] = Vector3.new(-164, 66, -71),
	[604] = Vector3.new(-151, 66, -214),
	[605] = Vector3.new(-151, 66, -201),
	[606] = Vector3.new(-151, 66, -188),
	[607] = Vector3.new(-151, 66, -175),
	[608] = Vector3.new(-151, 66, -162),
	[609] = Vector3.new(-151, 66, -149),
	[610] = Vector3.new(-151, 66, -136),
	[611] = Vector3.new(-151, 66, -123),
	[612] = Vector3.new(-151, 66, -110),
	[613] = Vector3.new(-151, 66, -97),
	[614] = Vector3.new(-151, 66, -84),
	[615] = Vector3.new(-151, 66, -71),
	[616] = Vector3.new(-138, 66, -214),
	[617] = Vector3.new(-138, 66, -201),
	[618] = Vector3.new(-138, 66, -188),
	[619] = Vector3.new(-138, 66, -175),
	[620] = Vector3.new(-138, 66, -162),
	[621] = Vector3.new(-138, 66, -149),
	[622] = Vector3.new(-138, 66, -136),
	[623] = Vector3.new(-138, 66, -123),
	[624] = Vector3.new(-138, 66, -110),
	[625] = Vector3.new(-138, 66, -97),
	[626] = Vector3.new(-138, 66, -84),
	[627] = Vector3.new(-138, 66, -71),
	[628] = Vector3.new(-125, 66, -214),
	[629] = Vector3.new(-125, 66, -201),
	[630] = Vector3.new(-125, 66, -188),
	[631] = Vector3.new(-125, 66, -175),
	[632] = Vector3.new(-125, 66, -162),
	[633] = Vector3.new(-125, 66, -149),
	[634] = Vector3.new(-125, 66, -136),
	[635] = Vector3.new(-125, 66, -123),
	[637] = Vector3.new(-125, 66, -97),
	[638] = Vector3.new(-125, 66, -84),
	[640] = Vector3.new(108, 31, 137),
	[641] = Vector3.new(108, 31, 150),
	[642] = Vector3.new(108, 31, 163),
	[643] = Vector3.new(108, 31, 176),
	[644] = Vector3.new(108, 31, 189),
	[645] = Vector3.new(108, 31, 202),
	[646] = Vector3.new(108, 31, 215),
	[647] = Vector3.new(108, 31, 228),
	[648] = Vector3.new(108, 31, 241),
	[649] = Vector3.new(108, 31, 254),
	[650] = Vector3.new(121, 31, 137),
	[651] = Vector3.new(121, 31, 150),
	[652] = Vector3.new(121, 31, 163),
	[653] = Vector3.new(121, 31, 176),
	[654] = Vector3.new(121, 31, 189),
	[655] = Vector3.new(121, 31, 202),
	[656] = Vector3.new(121, 31, 215),
	[657] = Vector3.new(121, 31, 228),
	[658] = Vector3.new(121, 31, 241),
	[659] = Vector3.new(121, 31, 254),
	[660] = Vector3.new(134, 31, 137),
	[661] = Vector3.new(134, 31, 150),
	[662] = Vector3.new(134, 31, 163),
	[663] = Vector3.new(134, 31, 176),
	[664] = Vector3.new(134, 31, 189),
	[665] = Vector3.new(134, 31, 202),
	[666] = Vector3.new(134, 31, 215),
	[667] = Vector3.new(134, 31, 228),
	[668] = Vector3.new(134, 31, 241),
	[669] = Vector3.new(134, 31, 254),
	[670] = Vector3.new(147, 31, 137),
	[671] = Vector3.new(147, 31, 150),
	[672] = Vector3.new(147, 31, 163),
	[673] = Vector3.new(147, 31, 176),
	[674] = Vector3.new(147, 31, 189),
	[675] = Vector3.new(147, 31, 202),
	[676] = Vector3.new(147, 31, 215),
	[677] = Vector3.new(147, 31, 228),
	[678] = Vector3.new(147, 31, 241),
	[679] = Vector3.new(147, 31, 254),
	[680] = Vector3.new(160, 31, 137),
	[681] = Vector3.new(160, 31, 150),
	[682] = Vector3.new(160, 31, 163),
	[683] = Vector3.new(160, 31, 176),
	[684] = Vector3.new(160, 31, 189),
	[685] = Vector3.new(160, 31, 202),
	[686] = Vector3.new(160, 31, 215),
	[687] = Vector3.new(160, 31, 228),
	[688] = Vector3.new(160, 31, 241),
	[689] = Vector3.new(160, 31, 254),
	[690] = Vector3.new(173, 31, 137),
	[691] = Vector3.new(173, 31, 150),
	[692] = Vector3.new(173, 31, 163),
	[693] = Vector3.new(173, 31, 176),
	[694] = Vector3.new(173, 31, 189),
	[695] = Vector3.new(173, 31, 202),
	[696] = Vector3.new(173, 31, 215),
	[697] = Vector3.new(173, 31, 228),
	[698] = Vector3.new(173, 31, 241),
	[699] = Vector3.new(173, 31, 254),
	[700] = Vector3.new(186, 31, 137),
	[701] = Vector3.new(186, 31, 150),
	[702] = Vector3.new(186, 31, 163),
	[703] = Vector3.new(186, 31, 176),
	[704] = Vector3.new(186, 31, 189),
	[705] = Vector3.new(186, 31, 202),
	[706] = Vector3.new(186, 31, 215),
	[707] = Vector3.new(186, 31, 228),
	[708] = Vector3.new(186, 31, 241),
	[709] = Vector3.new(186, 31, 254),
	[710] = Vector3.new(199, 31, 137),
	[711] = Vector3.new(199, 31, 150),
	[712] = Vector3.new(199, 31, 163),
	[713] = Vector3.new(199, 31, 176),
	[714] = Vector3.new(199, 31, 189),
	[715] = Vector3.new(199, 31, 202),
	[716] = Vector3.new(199, 31, 215),
	[717] = Vector3.new(199, 31, 228),
	[718] = Vector3.new(199, 31, 241),
	[719] = Vector3.new(199, 31, 254),
	[720] = Vector3.new(212, 31, 137),
	[721] = Vector3.new(212, 31, 150),
	[722] = Vector3.new(212, 31, 163),
	[723] = Vector3.new(212, 31, 176),
	[724] = Vector3.new(212, 31, 189),
	[725] = Vector3.new(212, 31, 202),
	[726] = Vector3.new(212, 31, 215),
	[727] = Vector3.new(212, 31, 228),
	[728] = Vector3.new(212, 31, 241),
	[729] = Vector3.new(212, 31, 254),
	[730] = Vector3.new(225, 31, 137),
	[731] = Vector3.new(225, 31, 150),
	[732] = Vector3.new(225, 31, 163),
	[733] = Vector3.new(225, 31, 176),
	[734] = Vector3.new(225, 31, 189),
	[735] = Vector3.new(225, 31, 202),
	[736] = Vector3.new(225, 31, 215),
	[737] = Vector3.new(225, 31, 228),
	[738] = Vector3.new(225, 31, 241),
	[740] = Vector3.new(238, 31, 137),
	[741] = Vector3.new(238, 31, 150),
	[742] = Vector3.new(238, 31, 163),
	[743] = Vector3.new(238, 31, 176),
	[744] = Vector3.new(238, 31, 189),
	[745] = Vector3.new(238, 31, 202),
	[746] = Vector3.new(238, 31, 215),
	[747] = Vector3.new(238, 31, 228),
	[748] = Vector3.new(238, 31, 241),
	[750] = Vector3.new(251, 31, 137),
	[751] = Vector3.new(251, 31, 150),
	[752] = Vector3.new(251, 31, 163),
	[753] = Vector3.new(251, 31, 176),
	[754] = Vector3.new(251, 31, 189),
	[755] = Vector3.new(251, 31, 202),
	[756] = Vector3.new(251, 31, 215),
	[757] = Vector3.new(251, 31, 228),
	[758] = Vector3.new(251, 31, 241),
	[760] = Vector3.new(272, 31, 159),
	[761] = Vector3.new(272, 31, 172),
	[762] = Vector3.new(285, 31, 159),
	[763] = Vector3.new(285, 31, 172),
	[764] = Vector3.new(298, 31, 159),
	[765] = Vector3.new(298, 31, 172),
	[766] = Vector3.new(311, 31, 159),
	[767] = Vector3.new(311, 31, 172),
	[768] = Vector3.new(324, 31, 159),
	[769] = Vector3.new(324, 31, 172),
	[770] = Vector3.new(337, 31, 159),
	[771] = Vector3.new(337, 31, 172),
	[772] = Vector3.new(350, 31, 159),
	[773] = Vector3.new(350, 31, 172),
	[774] = Vector3.new(363, 31, 159),
	[775] = Vector3.new(363, 31, 172),
	[776] = Vector3.new(291, 49, 185),
	[777] = Vector3.new(291, 49, 198),
	[778] = Vector3.new(304, 49, 185),
	[779] = Vector3.new(304, 49, 198),
	[780] = Vector3.new(317, 49, 185),
	[781] = Vector3.new(317, 49, 198),
	[782] = Vector3.new(330, 49, 185),
	[783] = Vector3.new(330, 49, 198),
	[786] = Vector3.new(300, 59, 209),
	[787] = Vector3.new(300, 59, 222),
	[788] = Vector3.new(313, 59, 209),
	[789] = Vector3.new(313, 59, 222),
	[790] = Vector3.new(326, 59, 209),
	[791] = Vector3.new(326, 59, 222),
	[792] = Vector3.new(339, 59, 209),
	[793] = Vector3.new(339, 59, 222),
	[794] = Vector3.new(308, 71, 228),
	[795] = Vector3.new(308, 71, 241),
	[796] = Vector3.new(308, 71, 254),
	[797] = Vector3.new(321, 71, 228),
	[798] = Vector3.new(321, 71, 241),
	[799] = Vector3.new(321, 71, 254),
	[800] = Vector3.new(334, 71, 228),
	[802] = Vector3.new(334, 71, 254),
	[803] = Vector3.new(347, 71, 228),
	[804] = Vector3.new(347, 71, 241),
	[805] = Vector3.new(347, 71, 254),
	[806] = Vector3.new(-310, 69, 430),
	[807] = Vector3.new(-310, 69, 443),
	[808] = Vector3.new(-310, 69, 456),
	[809] = Vector3.new(-310, 69, 469),
	[810] = Vector3.new(-310, 69, 482),
	[811] = Vector3.new(-310, 69, 495),
	[812] = Vector3.new(-310, 69, 508),
	[813] = Vector3.new(-297, 69, 430),
	[814] = Vector3.new(-297, 69, 443),
	[815] = Vector3.new(-297, 69, 456),
	[816] = Vector3.new(-297, 69, 469),
	[817] = Vector3.new(-297, 69, 482),
	[818] = Vector3.new(-297, 69, 495),
	[819] = Vector3.new(-297, 69, 508),
	[820] = Vector3.new(-284, 69, 430),
	[821] = Vector3.new(-284, 69, 443),
	[822] = Vector3.new(-284, 69, 456),
	[823] = Vector3.new(-284, 69, 469),
	[824] = Vector3.new(-284, 69, 482),
	[825] = Vector3.new(-284, 69, 495),
	[826] = Vector3.new(-284, 69, 508),
	[827] = Vector3.new(-271, 69, 430),
	[828] = Vector3.new(-271, 69, 443),
	[829] = Vector3.new(-271, 69, 456),
	[830] = Vector3.new(-271, 69, 469),
	[831] = Vector3.new(-271, 69, 482),
	[832] = Vector3.new(-271, 69, 495),
	[833] = Vector3.new(-271, 69, 508),
	[834] = Vector3.new(-258, 69, 430),
	[835] = Vector3.new(-258, 69, 443),
	[836] = Vector3.new(-258, 69, 456),
	[837] = Vector3.new(-258, 69, 469),
	[838] = Vector3.new(-258, 69, 482),
	[839] = Vector3.new(-258, 69, 495),
	[840] = Vector3.new(-258, 69, 508),
	[841] = Vector3.new(-245, 69, 430),
	[842] = Vector3.new(-245, 69, 443),
	[843] = Vector3.new(-245, 69, 456),
	[844] = Vector3.new(-245, 69, 469),
	[845] = Vector3.new(-245, 69, 482),
	[846] = Vector3.new(-245, 69, 495),
	[847] = Vector3.new(-245, 69, 508),
	[848] = Vector3.new(-232, 69, 430),
	[849] = Vector3.new(-232, 69, 443),
	[850] = Vector3.new(-232, 69, 456),
	[851] = Vector3.new(-232, 69, 469),
	[852] = Vector3.new(-232, 69, 482),
	[853] = Vector3.new(-232, 69, 495),
	[854] = Vector3.new(-232, 69, 508),
	[855] = Vector3.new(-219, 69, 430),
	[856] = Vector3.new(-219, 69, 443),
	[857] = Vector3.new(-219, 69, 456),
	[858] = Vector3.new(-219, 69, 469),
	[859] = Vector3.new(-219, 69, 482),
	[860] = Vector3.new(-219, 69, 495),
	[861] = Vector3.new(-219, 69, 508),
	[862] = Vector3.new(-206, 69, 430),
	[863] = Vector3.new(-206, 69, 443),
	[864] = Vector3.new(-206, 69, 456),
	[865] = Vector3.new(-206, 69, 469),
	[866] = Vector3.new(-206, 69, 482),
	[867] = Vector3.new(-206, 69, 495),
	[868] = Vector3.new(-206, 69, 508),
	[869] = Vector3.new(-118, 2, 214),
	[870] = Vector3.new(-118, 2, 227),
	[871] = Vector3.new(-118, 2, 240),
	[872] = Vector3.new(-118, 2, 253),
	[873] = Vector3.new(-105, 2, 214),
	[874] = Vector3.new(-105, 2, 227),
	[875] = Vector3.new(-105, 2, 240),
	[876] = Vector3.new(-105, 2, 253),
	[877] = Vector3.new(-92, 2, 214),
	[878] = Vector3.new(-92, 2, 227),
	[879] = Vector3.new(-92, 2, 240),
	[880] = Vector3.new(-92, 2, 253),
	[881] = Vector3.new(-79, 2, 214),
	[882] = Vector3.new(-79, 2, 227),
	[883] = Vector3.new(-79, 2, 240),
	[884] = Vector3.new(-79, 2, 253),
	[885] = Vector3.new(-66, 2, 214),
	[886] = Vector3.new(-66, 2, 227),
	[887] = Vector3.new(-66, 2, 240),
	[888] = Vector3.new(-66, 2, 253),
	[889] = Vector3.new(-53, 2, 214),
	[890] = Vector3.new(-53, 2, 227),
	[891] = Vector3.new(-53, 2, 240),
	[892] = Vector3.new(-53, 2, 253),
	[893] = Vector3.new(-40, 2, 214),
	[894] = Vector3.new(-40, 2, 227),
	[895] = Vector3.new(-40, 2, 240),
	[896] = Vector3.new(-40, 2, 253),
	[897] = Vector3.new(-27, 2, 214),
	[898] = Vector3.new(-27, 2, 227),
	[899] = Vector3.new(-27, 2, 240),
	[900] = Vector3.new(-27, 2, 253),
	[901] = Vector3.new(-14, 2, 214),
	[902] = Vector3.new(-14, 2, 227),
	[903] = Vector3.new(-14, 2, 240),
	[904] = Vector3.new(-14, 2, 253),
	[905] = Vector3.new(-1, 2, 214),
	[906] = Vector3.new(-1, 2, 227),
	[907] = Vector3.new(-1, 2, 240),
	[908] = Vector3.new(-1, 2, 253),
	[909] = Vector3.new(12, 2, 214),
	[910] = Vector3.new(12, 2, 227),
	[911] = Vector3.new(12, 2, 240),
	[912] = Vector3.new(12, 2, 253),
	[913] = Vector3.new(25, 2, 214),
	[914] = Vector3.new(25, 2, 227),
	[915] = Vector3.new(25, 2, 240),
	[916] = Vector3.new(25, 2, 253),
	[917] = Vector3.new(38, 2, 214),
	[918] = Vector3.new(38, 2, 227),
	[919] = Vector3.new(38, 2, 240),
	[920] = Vector3.new(38, 2, 253),
	[921] = Vector3.new(51, 2, 214),
	[922] = Vector3.new(51, 2, 227),
	[923] = Vector3.new(51, 2, 240),
	[924] = Vector3.new(51, 2, 253),
	[925] = Vector3.new(20, 174, -241),
	[929] = Vector3.new(20, 174, -189),
	[930] = Vector3.new(20, 174, -176),
	[931] = Vector3.new(20, 174, -163),
	[932] = Vector3.new(20, 174, -150),
	[933] = Vector3.new(20, 174, -137),
	[934] = Vector3.new(20, 174, -124),
	[935] = Vector3.new(20, 174, -111),
	[936] = Vector3.new(33, 174, -241),
	[937] = Vector3.new(33, 174, -228),
	[938] = Vector3.new(33, 174, -215),
	[939] = Vector3.new(33, 174, -202),
	[940] = Vector3.new(33, 174, -189),
	[941] = Vector3.new(33, 174, -176),
	[942] = Vector3.new(33, 174, -163),
	[943] = Vector3.new(33, 174, -150),
	[944] = Vector3.new(33, 174, -137),
	[945] = Vector3.new(33, 174, -124),
	[946] = Vector3.new(33, 174, -111),
	[947] = Vector3.new(46, 174, -241),
	[948] = Vector3.new(46, 174, -228),
	[949] = Vector3.new(46, 174, -215),
	[950] = Vector3.new(46, 174, -202),
	[951] = Vector3.new(46, 174, -189),
	[952] = Vector3.new(46, 174, -176),
	[953] = Vector3.new(46, 174, -163),
	[954] = Vector3.new(46, 174, -150),
	[955] = Vector3.new(46, 174, -137),
	[956] = Vector3.new(46, 174, -124),
	[957] = Vector3.new(46, 174, -111),
	[958] = Vector3.new(59, 174, -241),
	[959] = Vector3.new(59, 174, -228),
	[960] = Vector3.new(59, 174, -215),
	[961] = Vector3.new(59, 174, -202),
	[962] = Vector3.new(59, 174, -189),
	[963] = Vector3.new(59, 174, -176),
	[964] = Vector3.new(59, 174, -163),
	[965] = Vector3.new(59, 174, -150),
	[966] = Vector3.new(59, 174, -137),
	[967] = Vector3.new(59, 174, -124),
	[968] = Vector3.new(59, 174, -111),
	[969] = Vector3.new(72, 174, -241),
	[970] = Vector3.new(72, 174, -228),
	[971] = Vector3.new(72, 174, -215),
	[972] = Vector3.new(72, 174, -202),
	[973] = Vector3.new(72, 174, -189),
	[974] = Vector3.new(72, 174, -176),
	[975] = Vector3.new(72, 174, -163),
	[976] = Vector3.new(72, 174, -150),
	[977] = Vector3.new(72, 174, -137),
	[978] = Vector3.new(72, 174, -124),
	[979] = Vector3.new(72, 174, -111),
	[980] = Vector3.new(85, 174, -241),
	[981] = Vector3.new(85, 174, -228),
	[982] = Vector3.new(85, 174, -215),
	[983] = Vector3.new(85, 174, -202),
	[984] = Vector3.new(85, 174, -189),
	[985] = Vector3.new(85, 174, -176),
	[986] = Vector3.new(85, 174, -163),
	[987] = Vector3.new(85, 174, -150),
	[988] = Vector3.new(85, 174, -137),
	[989] = Vector3.new(85, 174, -124),
	[990] = Vector3.new(85, 174, -111),
	[991] = Vector3.new(98, 174, -241),
	[992] = Vector3.new(98, 174, -228),
	[993] = Vector3.new(98, 174, -215),
	[994] = Vector3.new(98, 174, -202),
	[995] = Vector3.new(98, 174, -189),
	[996] = Vector3.new(98, 174, -176),
	[997] = Vector3.new(98, 174, -163),
	[998] = Vector3.new(98, 174, -150),
	[999] = Vector3.new(98, 174, -137),
	[1000] = Vector3.new(98, 174, -124),
	[1001] = Vector3.new(98, 174, -111),
	[1003] = Vector3.new(111, 174, -228),
	[1004] = Vector3.new(111, 174, -215),
	[1005] = Vector3.new(111, 174, -202),
	[1006] = Vector3.new(111, 174, -189),
	[1007] = Vector3.new(111, 174, -176),
	[1008] = Vector3.new(111, 174, -163),
	[1009] = Vector3.new(111, 174, -150),
	[1010] = Vector3.new(111, 174, -137),
	[1011] = Vector3.new(111, 174, -124),
	[1012] = Vector3.new(111, 174, -111),
	[1015] = Vector3.new(124, 174, -215),
	[1016] = Vector3.new(124, 174, -202),
	[1017] = Vector3.new(124, 174, -189),
	[1018] = Vector3.new(124, 174, -176),
	[1019] = Vector3.new(124, 174, -163),
	[1020] = Vector3.new(124, 174, -150),
	[1021] = Vector3.new(124, 174, -137),
	[1022] = Vector3.new(124, 174, -124),
	[1023] = Vector3.new(124, 174, -111),
	[1027] = Vector3.new(-44, 174, -129),
	[1028] = Vector3.new(-44, 174, -116),
	[1029] = Vector3.new(-44, 174, -103),
	[1030] = Vector3.new(-31, 174, -168),
	[1031] = Vector3.new(-31, 174, -155),
	[1032] = Vector3.new(-31, 174, -142),
	[1033] = Vector3.new(-31, 174, -129),
	[1034] = Vector3.new(-31, 174, -116),
	[1035] = Vector3.new(-31, 174, -103),
	[1036] = Vector3.new(-18, 174, -168),
	[1037] = Vector3.new(-18, 174, -155),
	[1038] = Vector3.new(-18, 174, -142),
	[1039] = Vector3.new(-18, 174, -129),
	[1040] = Vector3.new(-18, 174, -116),
	[1041] = Vector3.new(-18, 174, -103),
	[1048] = Vector3.new(-50, 230, -591),
	[1049] = Vector3.new(-50, 230, -578),
	[1050] = Vector3.new(-50, 230, -565),
	[1051] = Vector3.new(-50, 230, -552),
	[1052] = Vector3.new(-50, 230, -539),
	[1053] = Vector3.new(-50, 230, -526),
	[1054] = Vector3.new(-50, 230, -513),
	[1055] = Vector3.new(-50, 230, -500),
	[1056] = Vector3.new(-50, 230, -487),
	[1057] = Vector3.new(-50, 230, -474),
	[1058] = Vector3.new(-50, 230, -461),
	[1059] = Vector3.new(-37, 230, -591),
	[1060] = Vector3.new(-37, 230, -578),
	[1061] = Vector3.new(-37, 230, -565),
	[1062] = Vector3.new(-37, 230, -552),
	[1063] = Vector3.new(-37, 230, -539),
	[1064] = Vector3.new(-37, 230, -526),
	[1065] = Vector3.new(-37, 230, -513),
	[1066] = Vector3.new(-37, 230, -500),
	[1067] = Vector3.new(-37, 230, -487),
	[1068] = Vector3.new(-37, 230, -474),
	[1069] = Vector3.new(-37, 230, -461),
	[1070] = Vector3.new(-24, 230, -591),
	[1071] = Vector3.new(-24, 230, -578),
	[1072] = Vector3.new(-24, 230, -565),
	[1073] = Vector3.new(-24, 230, -552),
	[1074] = Vector3.new(-24, 230, -539),
	[1075] = Vector3.new(-24, 230, -526),
	[1076] = Vector3.new(-24, 230, -513),
	[1077] = Vector3.new(-24, 230, -500),
	[1078] = Vector3.new(-24, 230, -487),
	[1079] = Vector3.new(-24, 230, -474),
	[1080] = Vector3.new(-24, 230, -461),
	[1081] = Vector3.new(-11, 230, -591),
	[1082] = Vector3.new(-11, 230, -578),
	[1083] = Vector3.new(-11, 230, -565),
	[1084] = Vector3.new(-11, 230, -552),
	[1085] = Vector3.new(-11, 230, -539),
	[1086] = Vector3.new(-11, 230, -526),
	[1087] = Vector3.new(-11, 230, -513),
	[1088] = Vector3.new(-11, 230, -500),
	[1089] = Vector3.new(-11, 230, -487),
	[1090] = Vector3.new(-11, 230, -474),
	[1091] = Vector3.new(-11, 230, -461),
	[1092] = Vector3.new(2, 230, -591),
	[1093] = Vector3.new(2, 230, -578),
	[1094] = Vector3.new(2, 230, -565),
	[1095] = Vector3.new(2, 230, -552),
	[1096] = Vector3.new(2, 230, -539),
	[1097] = Vector3.new(2, 230, -526),
	[1098] = Vector3.new(2, 230, -513),
	[1099] = Vector3.new(2, 230, -500),
	[1100] = Vector3.new(2, 230, -487),
	[1101] = Vector3.new(2, 230, -474),
	[1102] = Vector3.new(2, 230, -461),
	[1110] = Vector3.new(15, 230, -500),
	[1111] = Vector3.new(15, 230, -487),
	[1112] = Vector3.new(15, 230, -474),
	[1113] = Vector3.new(15, 230, -461),
	[1121] = Vector3.new(28, 230, -500),
	[1122] = Vector3.new(28, 230, -487),
	[1123] = Vector3.new(28, 230, -474),
	[1124] = Vector3.new(28, 230, -461),
	[1132] = Vector3.new(41, 230, -500),
	[1133] = Vector3.new(41, 230, -487),
	[1134] = Vector3.new(41, 230, -474),
	[1135] = Vector3.new(41, 230, -461),
	[1143] = Vector3.new(54, 230, -500),
	[1144] = Vector3.new(54, 230, -487),
	[1145] = Vector3.new(54, 230, -474),
	[1146] = Vector3.new(54, 230, -461),
	[1147] = Vector3.new(67, 230, -591),
	[1148] = Vector3.new(67, 230, -578),
	[1149] = Vector3.new(67, 230, -565),
	[1150] = Vector3.new(67, 230, -552),
	[1151] = Vector3.new(67, 230, -539),
	[1152] = Vector3.new(67, 230, -526),
	[1153] = Vector3.new(67, 230, -513),
	[1154] = Vector3.new(67, 230, -500),
	[1155] = Vector3.new(67, 230, -487),
	[1156] = Vector3.new(67, 230, -474),
	[1157] = Vector3.new(67, 230, -461),
	[1158] = Vector3.new(80, 230, -591),
	[1159] = Vector3.new(80, 230, -578),
	[1160] = Vector3.new(80, 230, -565),
	[1161] = Vector3.new(80, 230, -552),
	[1162] = Vector3.new(80, 230, -539),
	[1163] = Vector3.new(80, 230, -526),
	[1164] = Vector3.new(80, 230, -513),
	[1165] = Vector3.new(80, 230, -500),
	[1166] = Vector3.new(80, 230, -487),
	[1167] = Vector3.new(80, 230, -474),
	[1168] = Vector3.new(80, 230, -461),
	[1169] = Vector3.new(93, 230, -591),
	[1170] = Vector3.new(93, 230, -578),
	[1171] = Vector3.new(93, 230, -565),
	[1172] = Vector3.new(93, 230, -552),
	[1173] = Vector3.new(93, 230, -539),
	[1174] = Vector3.new(93, 230, -526),
	[1175] = Vector3.new(93, 230, -513),
	[1176] = Vector3.new(93, 230, -500),
	[1177] = Vector3.new(93, 230, -487),
	[1178] = Vector3.new(93, 230, -474),
	[1179] = Vector3.new(93, 230, -461),
	[1180] = Vector3.new(106, 230, -591),
	[1181] = Vector3.new(106, 230, -578),
	[1182] = Vector3.new(106, 230, -565),
	[1183] = Vector3.new(106, 230, -552),
	[1184] = Vector3.new(106, 230, -539),
	[1185] = Vector3.new(106, 230, -526),
	[1186] = Vector3.new(106, 230, -513),
	[1187] = Vector3.new(106, 230, -500),
	[1188] = Vector3.new(106, 230, -487),
	[1189] = Vector3.new(106, 230, -474),
	[1190] = Vector3.new(106, 230, -461),
	[1191] = Vector3.new(119, 230, -591),
	[1192] = Vector3.new(119, 230, -578),
	[1193] = Vector3.new(119, 230, -565),
	[1194] = Vector3.new(119, 230, -552),
	[1195] = Vector3.new(119, 230, -539),
	[1196] = Vector3.new(119, 230, -526),
	[1197] = Vector3.new(119, 230, -513),
	[1198] = Vector3.new(119, 230, -500),
	[1199] = Vector3.new(119, 230, -487),
	[1200] = Vector3.new(119, 230, -474),
	[1201] = Vector3.new(119, 230, -461),
	[1202] = Vector3.new(-157, 1, 71),
	[1203] = Vector3.new(-157, 1, 84),
	[1204] = Vector3.new(-157, 1, 97),
	[1205] = Vector3.new(-157, 1, 110),
	[1206] = Vector3.new(-157, 1, 123),
	[1207] = Vector3.new(-157, 1, 136),
	[1208] = Vector3.new(-157, 1, 149),
	[1209] = Vector3.new(-157, 1, 162),
	[1210] = Vector3.new(-157, 1, 175),
	[1211] = Vector3.new(-157, 1, 188),
	[1213] = Vector3.new(-144, 1, 71),
	[1214] = Vector3.new(-144, 1, 84),
	[1215] = Vector3.new(-144, 1, 97),
	[1216] = Vector3.new(-144, 1, 110),
	[1217] = Vector3.new(-144, 1, 123),
	[1218] = Vector3.new(-144, 1, 136),
	[1219] = Vector3.new(-144, 1, 149),
	[1220] = Vector3.new(-144, 1, 162),
	[1221] = Vector3.new(-144, 1, 175),
	[1222] = Vector3.new(-144, 1, 188),
	[1223] = Vector3.new(-144, 1, 201),
	[1224] = Vector3.new(-131, 1, 71),
	[1225] = Vector3.new(-131, 1, 84),
	[1226] = Vector3.new(-131, 1, 97),
	[1227] = Vector3.new(-131, 1, 110),
	[1228] = Vector3.new(-131, 1, 123),
	[1231] = Vector3.new(-131, 1, 162),
	[1232] = Vector3.new(-131, 1, 175),
	[1233] = Vector3.new(-131, 1, 188),
	[1234] = Vector3.new(-131, 1, 201),
	[1235] = Vector3.new(-118, 1, 71),
	[1236] = Vector3.new(-118, 1, 84),
	[1237] = Vector3.new(-118, 1, 97),
	[1238] = Vector3.new(-118, 1, 110),
	[1239] = Vector3.new(-118, 1, 123),
	[1240] = Vector3.new(-118, 1, 136),
	[1241] = Vector3.new(-118, 1, 149),
	[1242] = Vector3.new(-118, 1, 162),
	[1243] = Vector3.new(-118, 1, 175),
	[1244] = Vector3.new(-118, 1, 188),
	[1245] = Vector3.new(-118, 1, 201),
	[1246] = Vector3.new(-105, 1, 71),
	[1247] = Vector3.new(-105, 1, 84),
	[1248] = Vector3.new(-105, 1, 97),
	[1249] = Vector3.new(-105, 1, 110),
	[1250] = Vector3.new(-105, 1, 123),
	[1251] = Vector3.new(-105, 1, 136),
	[1252] = Vector3.new(-105, 1, 149),
	[1253] = Vector3.new(-105, 1, 162),
	[1254] = Vector3.new(-105, 1, 175),
	[1255] = Vector3.new(-105, 1, 188),
	[1256] = Vector3.new(-105, 1, 201),
	[1257] = Vector3.new(-92, 1, 71),
	[1258] = Vector3.new(-92, 1, 84),
	[1259] = Vector3.new(-92, 1, 97),
	[1260] = Vector3.new(-92, 1, 110),
	[1261] = Vector3.new(-92, 1, 123),
	[1262] = Vector3.new(-92, 1, 136),
	[1263] = Vector3.new(-92, 1, 149),
	[1264] = Vector3.new(-92, 1, 162),
	[1265] = Vector3.new(-92, 1, 175),
	[1266] = Vector3.new(-92, 1, 188),
	[1267] = Vector3.new(-92, 1, 201),
	[1268] = Vector3.new(-79, 1, 71),
	[1269] = Vector3.new(-79, 1, 84),
	[1270] = Vector3.new(-79, 1, 97),
	[1271] = Vector3.new(-79, 1, 110),
	[1272] = Vector3.new(-79, 1, 123),
	[1273] = Vector3.new(-79, 1, 136),
	[1274] = Vector3.new(-79, 1, 149),
	[1275] = Vector3.new(-79, 1, 162),
	[1276] = Vector3.new(-79, 1, 175),
	[1277] = Vector3.new(-79, 1, 188),
	[1278] = Vector3.new(-79, 1, 201),
	[1279] = Vector3.new(-66, 1, 71),
	[1280] = Vector3.new(-66, 1, 84),
	[1281] = Vector3.new(-66, 1, 97),
	[1282] = Vector3.new(-66, 1, 110),
	[1283] = Vector3.new(-66, 1, 123),
	[1284] = Vector3.new(-66, 1, 136),
	[1285] = Vector3.new(-66, 1, 149),
	[1286] = Vector3.new(-66, 1, 162),
	[1287] = Vector3.new(-66, 1, 175),
	[1288] = Vector3.new(-66, 1, 188),
	[1289] = Vector3.new(-66, 1, 201),
	[1290] = Vector3.new(-53, 1, 71),
	[1291] = Vector3.new(-53, 1, 84),
	[1292] = Vector3.new(-53, 1, 97),
	[1294] = Vector3.new(-53, 1, 123),
	[1295] = Vector3.new(-53, 1, 136),
	[1296] = Vector3.new(-53, 1, 149),
	[1297] = Vector3.new(-53, 1, 162),
	[1298] = Vector3.new(-53, 1, 175),
	[1299] = Vector3.new(-53, 1, 188),
	[1300] = Vector3.new(-53, 1, 201),
	[1301] = Vector3.new(-40, 1, 71),
	[1302] = Vector3.new(-40, 1, 84),
	[1303] = Vector3.new(-40, 1, 97),
	[1304] = Vector3.new(-40, 1, 110),
	[1305] = Vector3.new(-40, 1, 123),
	[1306] = Vector3.new(-40, 1, 136),
	[1307] = Vector3.new(-40, 1, 149),
	[1308] = Vector3.new(-40, 1, 162),
	[1309] = Vector3.new(-40, 1, 175),
	[1310] = Vector3.new(-40, 1, 188),
	[1311] = Vector3.new(-40, 1, 201),
	[1312] = Vector3.new(-27, 1, 71),
	[1313] = Vector3.new(-27, 1, 84),
	[1314] = Vector3.new(-27, 1, 97),
	[1315] = Vector3.new(-27, 1, 110),
	[1316] = Vector3.new(-27, 1, 123),
	[1317] = Vector3.new(-27, 1, 136),
	[1318] = Vector3.new(-27, 1, 149),
	[1319] = Vector3.new(-27, 1, 162),
	[1320] = Vector3.new(-27, 1, 175),
	[1321] = Vector3.new(-27, 1, 188),
	[1322] = Vector3.new(-27, 1, 201),
	[1323] = Vector3.new(-535, 121, 470),
	[1324] = Vector3.new(-535, 121, 483),
	[1325] = Vector3.new(-535, 121, 496),
	[1326] = Vector3.new(-535, 121, 509),
	[1327] = Vector3.new(-535, 121, 522),
	[1328] = Vector3.new(-535, 121, 535),
	[1329] = Vector3.new(-535, 121, 548),
	[1330] = Vector3.new(-535, 121, 561),
	[1331] = Vector3.new(-535, 121, 574),
	[1332] = Vector3.new(-535, 121, 587),
	[1333] = Vector3.new(-535, 121, 600),
	[1334] = Vector3.new(-522, 121, 470),
	[1335] = Vector3.new(-522, 121, 483),
	[1336] = Vector3.new(-522, 121, 496),
	[1337] = Vector3.new(-522, 121, 509),
	[1338] = Vector3.new(-522, 121, 522),
	[1339] = Vector3.new(-522, 121, 535),
	[1340] = Vector3.new(-522, 121, 548),
	[1341] = Vector3.new(-522, 121, 561),
	[1342] = Vector3.new(-522, 121, 574),
	[1343] = Vector3.new(-522, 121, 587),
	[1344] = Vector3.new(-522, 121, 600),
	[1345] = Vector3.new(-509, 121, 470),
	[1346] = Vector3.new(-509, 121, 483),
	[1347] = Vector3.new(-509, 121, 496),
	[1348] = Vector3.new(-509, 121, 509),
	[1349] = Vector3.new(-509, 121, 522),
	[1350] = Vector3.new(-509, 121, 535),
	[1351] = Vector3.new(-509, 121, 548),
	[1352] = Vector3.new(-509, 121, 561),
	[1353] = Vector3.new(-509, 121, 574),
	[1354] = Vector3.new(-509, 121, 587),
	[1355] = Vector3.new(-509, 121, 600),
	[1356] = Vector3.new(-496, 121, 470),
	[1357] = Vector3.new(-496, 121, 483),
	[1358] = Vector3.new(-496, 121, 496),
	[1359] = Vector3.new(-496, 121, 509),
	[1360] = Vector3.new(-496, 121, 522),
	[1361] = Vector3.new(-496, 121, 535),
	[1362] = Vector3.new(-496, 121, 548),
	[1363] = Vector3.new(-496, 121, 561),
	[1364] = Vector3.new(-496, 121, 574),
	[1365] = Vector3.new(-496, 121, 587),
	[1366] = Vector3.new(-496, 121, 600),
	[1367] = Vector3.new(-483, 121, 470),
	[1368] = Vector3.new(-483, 121, 483),
	[1369] = Vector3.new(-483, 121, 496),
	[1370] = Vector3.new(-483, 121, 509),
	[1371] = Vector3.new(-483, 121, 522),
	[1372] = Vector3.new(-483, 121, 535),
	[1373] = Vector3.new(-483, 121, 548),
	[1374] = Vector3.new(-483, 121, 561),
	[1375] = Vector3.new(-483, 121, 574),
	[1376] = Vector3.new(-483, 121, 587),
	[1377] = Vector3.new(-483, 121, 600),
	[1378] = Vector3.new(-470, 121, 470),
	[1379] = Vector3.new(-470, 121, 483),
	[1380] = Vector3.new(-470, 121, 496),
	[1381] = Vector3.new(-470, 121, 509),
	[1382] = Vector3.new(-470, 121, 522),
	[1383] = Vector3.new(-470, 121, 535),
	[1384] = Vector3.new(-470, 121, 548),
	[1385] = Vector3.new(-470, 121, 561),
	[1386] = Vector3.new(-470, 121, 574),
	[1387] = Vector3.new(-470, 121, 587),
	[1388] = Vector3.new(-470, 121, 600),
	[1389] = Vector3.new(-457, 121, 470),
	[1390] = Vector3.new(-457, 121, 483),
	[1391] = Vector3.new(-457, 121, 496),
	[1392] = Vector3.new(-457, 121, 509),
	[1393] = Vector3.new(-457, 121, 522),
	[1394] = Vector3.new(-457, 121, 535),
	[1395] = Vector3.new(-457, 121, 548),
	[1396] = Vector3.new(-457, 121, 561),
	[1397] = Vector3.new(-457, 121, 574),
	[1398] = Vector3.new(-457, 121, 587),
	[1399] = Vector3.new(-457, 121, 600),
	[1400] = Vector3.new(-444, 121, 470),
	[1401] = Vector3.new(-444, 121, 483),
	[1402] = Vector3.new(-444, 121, 496),
	[1403] = Vector3.new(-444, 121, 509),
	[1404] = Vector3.new(-444, 121, 522),
	[1405] = Vector3.new(-444, 121, 535),
	[1406] = Vector3.new(-444, 121, 548),
	[1407] = Vector3.new(-444, 121, 561),
	[1408] = Vector3.new(-444, 121, 574),
	[1409] = Vector3.new(-444, 121, 587),
	[1410] = Vector3.new(-444, 121, 600),
	[1411] = Vector3.new(-544, 136, 369),
	[1412] = Vector3.new(-544, 136, 382),
	[1413] = Vector3.new(-544, 136, 395),
	[1414] = Vector3.new(-544, 136, 408),
	[1415] = Vector3.new(-544, 136, 421),
	[1416] = Vector3.new(-544, 136, 434),
	[1417] = Vector3.new(-544, 136, 447),
	[1418] = Vector3.new(-544, 136, 460),
	[1419] = Vector3.new(-531, 136, 369),
	[1420] = Vector3.new(-531, 136, 382),
	[1421] = Vector3.new(-531, 136, 395),
	[1422] = Vector3.new(-531, 136, 408),
	[1423] = Vector3.new(-531, 136, 421),
	[1424] = Vector3.new(-531, 136, 434),
	[1425] = Vector3.new(-531, 136, 447),
	[1426] = Vector3.new(-531, 136, 460),
	[1427] = Vector3.new(-518, 136, 369),
	[1428] = Vector3.new(-518, 136, 382),
	[1429] = Vector3.new(-518, 136, 395),
	[1430] = Vector3.new(-518, 136, 408),
	[1431] = Vector3.new(-518, 136, 421),
	[1432] = Vector3.new(-518, 136, 434),
	[1433] = Vector3.new(-518, 136, 447),
	[1434] = Vector3.new(-518, 136, 460),
	[1435] = Vector3.new(-505, 136, 369),
	[1437] = Vector3.new(-505, 136, 395),
	[1438] = Vector3.new(-505, 136, 408),
	[1439] = Vector3.new(-505, 136, 421),
	[1442] = Vector3.new(-505, 136, 460),
	[1443] = Vector3.new(-492, 136, 369),
	[1444] = Vector3.new(-492, 136, 382),
	[1445] = Vector3.new(-492, 136, 395),
	[1448] = Vector3.new(-492, 136, 434),
	[1449] = Vector3.new(-492, 136, 447),
	[1450] = Vector3.new(-492, 136, 460),
	[1451] = Vector3.new(-479, 136, 369),
	[1452] = Vector3.new(-479, 136, 382),
	[1453] = Vector3.new(-479, 136, 395),
	[1456] = Vector3.new(-479, 136, 434),
	[1457] = Vector3.new(-479, 136, 447),
	[1458] = Vector3.new(-479, 136, 460),
	[1459] = Vector3.new(-466, 136, 369),
	[1460] = Vector3.new(-466, 136, 382),
	[1461] = Vector3.new(-466, 136, 395),
	[1462] = Vector3.new(-466, 136, 408),
	[1463] = Vector3.new(-466, 136, 421),
	[1464] = Vector3.new(-466, 136, 434),
	[1465] = Vector3.new(-466, 136, 447),
	[1466] = Vector3.new(-466, 136, 460),
	[1467] = Vector3.new(-453, 136, 369),
	[1468] = Vector3.new(-453, 136, 382),
	[1469] = Vector3.new(-453, 136, 395),
	[1470] = Vector3.new(-453, 136, 408),
	[1471] = Vector3.new(-453, 136, 421),
	[1472] = Vector3.new(-453, 136, 434),
	[1473] = Vector3.new(-453, 136, 447),
	[1474] = Vector3.new(-453, 136, 460),
	[1475] = Vector3.new(-440, 136, 369),
	[1476] = Vector3.new(-440, 136, 382),
	[1477] = Vector3.new(-440, 136, 395),
	[1478] = Vector3.new(-440, 136, 408),
	[1479] = Vector3.new(-440, 136, 421),
	[1480] = Vector3.new(-440, 136, 434),
	[1481] = Vector3.new(-440, 136, 447),
	[1482] = Vector3.new(-440, 136, 460),
	[1483] = Vector3.new(-372, 66, -252),
	[1484] = Vector3.new(-372, 66, -239),
	[1485] = Vector3.new(-372, 66, -226),
	[1486] = Vector3.new(-359, 66, -252),
	[1487] = Vector3.new(-359, 66, -239),
	[1488] = Vector3.new(-359, 66, -226),
	[1489] = Vector3.new(-346, 66, -252),
	[1490] = Vector3.new(-346, 66, -239),
	[1491] = Vector3.new(-346, 66, -226),
	[1492] = Vector3.new(-333, 66, -252),
	[1493] = Vector3.new(-333, 66, -239),
	[1494] = Vector3.new(-333, 66, -226),
	[1495] = Vector3.new(-320, 66, -252),
	[1496] = Vector3.new(-320, 66, -239),
	[1497] = Vector3.new(-320, 66, -226),
	[1498] = Vector3.new(-307, 66, -252),
	[1499] = Vector3.new(-307, 66, -239),
	[1500] = Vector3.new(-307, 66, -226),
	[1501] = Vector3.new(-294, 66, -252),
	[1502] = Vector3.new(-294, 66, -239),
	[1503] = Vector3.new(-294, 66, -226),
	[1504] = Vector3.new(-281, 66, -252),
	[1505] = Vector3.new(-281, 66, -239),
	[1506] = Vector3.new(-281, 66, -226),
	[1507] = Vector3.new(-268, 66, -252),
	[1508] = Vector3.new(-268, 66, -239),
	[1509] = Vector3.new(-268, 66, -226),
	[1510] = Vector3.new(-255, 66, -252),
	[1511] = Vector3.new(-255, 66, -239),
	[1512] = Vector3.new(-255, 66, -226),
	[1513] = Vector3.new(-242, 66, -252),
	[1514] = Vector3.new(-242, 66, -239),
	[1515] = Vector3.new(-242, 66, -226),
	[1517] = Vector3.new(-435, 66, -48),
	[1518] = Vector3.new(-435, 66, -35),
	[1519] = Vector3.new(-435, 66, -22),
	[1520] = Vector3.new(-435, 66, -9),
	[1521] = Vector3.new(-435, 66, 4),
	[1522] = Vector3.new(-435, 66, 17),
	[1523] = Vector3.new(-435, 66, 30),
	[1526] = Vector3.new(-422, 66, -61),
	[1527] = Vector3.new(-422, 66, -48),
	[1528] = Vector3.new(-422, 66, -35),
	[1529] = Vector3.new(-422, 66, -22),
	[1530] = Vector3.new(-422, 66, -9),
	[1531] = Vector3.new(-422, 66, 4),
	[1532] = Vector3.new(-422, 66, 17),
	[1533] = Vector3.new(-422, 66, 30),
	[1534] = Vector3.new(-422, 66, 43),
	[1536] = Vector3.new(-409, 66, -61),
	[1537] = Vector3.new(-409, 66, -48),
	[1538] = Vector3.new(-409, 66, -35),
	[1539] = Vector3.new(-409, 66, -22),
	[1540] = Vector3.new(-409, 66, -9),
	[1541] = Vector3.new(-409, 66, 4),
	[1542] = Vector3.new(-409, 66, 17),
	[1543] = Vector3.new(-409, 66, 30),
	[1544] = Vector3.new(-409, 66, 43),
	[1545] = Vector3.new(-409, 66, 56),
	[1546] = Vector3.new(-396, 66, -61),
	[1547] = Vector3.new(-396, 66, -48),
	[1548] = Vector3.new(-396, 66, -35),
	[1549] = Vector3.new(-396, 66, -22),
	[1550] = Vector3.new(-396, 66, -9),
	[1551] = Vector3.new(-396, 66, 4),
	[1552] = Vector3.new(-396, 66, 17),
	[1553] = Vector3.new(-396, 66, 30),
	[1554] = Vector3.new(-396, 66, 43),
	[1555] = Vector3.new(-396, 66, 56),
	[1556] = Vector3.new(-383, 66, -61),
	[1557] = Vector3.new(-383, 66, -48),
	[1558] = Vector3.new(-383, 66, -35),
	[1559] = Vector3.new(-383, 66, -22),
	[1560] = Vector3.new(-383, 66, -9),
	[1561] = Vector3.new(-383, 66, 4),
	[1562] = Vector3.new(-383, 66, 17),
	[1563] = Vector3.new(-383, 66, 30),
	[1564] = Vector3.new(-383, 66, 43),
	[1565] = Vector3.new(-383, 66, 56),
	[1566] = Vector3.new(-474, 66, -110),
	[1567] = Vector3.new(-474, 66, -97),
	[1568] = Vector3.new(-474, 66, -84),
	[1569] = Vector3.new(-461, 66, -110),
	[1570] = Vector3.new(-461, 66, -97),
	[1571] = Vector3.new(-461, 66, -84),
	[1573] = Vector3.new(-448, 66, -97),
	[1574] = Vector3.new(-448, 66, -84),
	[1576] = Vector3.new(-435, 66, -97),
	[1577] = Vector3.new(-435, 66, -84),
	[1580] = Vector3.new(-422, 66, -84),
	[1583] = Vector3.new(-409, 66, -84),
	[1585] = Vector3.new(-396, 66, -97),
	[1586] = Vector3.new(-396, 66, -84),
	[1587] = Vector3.new(-383, 66, -110),
	[1588] = Vector3.new(-383, 66, -97),
	[1589] = Vector3.new(-383, 66, -84),
	[1590] = Vector3.new(-474, 88, -129),
	[1591] = Vector3.new(-474, 88, -116),
	[1592] = Vector3.new(-461, 88, -129),
	[1593] = Vector3.new(-461, 88, -116),
	[1594] = Vector3.new(-448, 88, -129),
	[1595] = Vector3.new(-448, 88, -116),
	[1596] = Vector3.new(-435, 88, -129),
	[1597] = Vector3.new(-435, 88, -116),
	[1598] = Vector3.new(-422, 88, -129),
	[1599] = Vector3.new(-422, 88, -116),
	[1600] = Vector3.new(-409, 88, -129),
	[1601] = Vector3.new(-409, 88, -116),
	[1602] = Vector3.new(-396, 88, -129),
	[1603] = Vector3.new(-396, 88, -116),
	[1604] = Vector3.new(-383, 88, -129),
	[1605] = Vector3.new(-383, 88, -116),
	[1606] = Vector3.new(-396, 88, -245),
	[1607] = Vector3.new(-396, 88, -232),
	[1608] = Vector3.new(-396, 88, -219),
	[1609] = Vector3.new(-396, 88, -206),
	[1610] = Vector3.new(-396, 88, -193),
	[1611] = Vector3.new(-396, 88, -180),
	[1612] = Vector3.new(-396, 88, -167),
	[1613] = Vector3.new(-396, 88, -154),
	[1614] = Vector3.new(-396, 88, -141),
	[1615] = Vector3.new(-383, 88, -245),
	[1616] = Vector3.new(-383, 88, -232),
	[1617] = Vector3.new(-383, 88, -219),
	[1618] = Vector3.new(-383, 88, -206),
	[1619] = Vector3.new(-383, 88, -193),
	[1620] = Vector3.new(-383, 88, -180),
	[1621] = Vector3.new(-383, 88, -167),
	[1622] = Vector3.new(-383, 88, -154),
	[1623] = Vector3.new(-383, 88, -141),
	[1624] = Vector3.new(-472, 102, -247),
	[1625] = Vector3.new(-472, 102, -234),
	[1626] = Vector3.new(-472, 102, -221),
	[1627] = Vector3.new(-472, 102, -208),
	[1628] = Vector3.new(-459, 102, -247),
	[1629] = Vector3.new(-459, 102, -234),
	[1630] = Vector3.new(-459, 102, -221),
	[1631] = Vector3.new(-459, 102, -208),
	[1632] = Vector3.new(-446, 102, -247),
	[1633] = Vector3.new(-446, 102, -234),
	[1634] = Vector3.new(-446, 102, -221),
	[1635] = Vector3.new(-446, 102, -208),
	[1636] = Vector3.new(-470, 109, -188),
	[1637] = Vector3.new(-470, 109, -175),
	[1638] = Vector3.new(-470, 109, -162),
	[1639] = Vector3.new(-470, 109, -149),
	[1640] = Vector3.new(-470, 109, -136),
	[1641] = Vector3.new(-457, 109, -188),
	[1644] = Vector3.new(-457, 109, -149),
	[1645] = Vector3.new(-457, 109, -136),
	[1646] = Vector3.new(-444, 109, -188),
	[1649] = Vector3.new(-444, 109, -149),
	[1650] = Vector3.new(-444, 109, -136),
	[1651] = Vector3.new(-431, 109, -188),
	[1652] = Vector3.new(-431, 109, -175),
	[1655] = Vector3.new(-431, 109, -136),
	[1656] = Vector3.new(-418, 109, -188),
	[1657] = Vector3.new(-418, 109, -175),
	[1658] = Vector3.new(-418, 109, -162),
	[1659] = Vector3.new(-418, 109, -149),
	[1660] = Vector3.new(-418, 109, -136),
	[1661] = Vector3.new(-405, 109, -188),
	[1662] = Vector3.new(-405, 109, -175),
	[1663] = Vector3.new(-405, 109, -162),
	[1664] = Vector3.new(-405, 109, -149),
	[1665] = Vector3.new(-405, 109, -136),
	[1667] = Vector3.new(-531, 66, -10),
	[1668] = Vector3.new(-531, 66, 3),
	[1669] = Vector3.new(-531, 66, 16),
	[1671] = Vector3.new(-518, 66, -23),
	[1675] = Vector3.new(-518, 66, 29),
	[1676] = Vector3.new(-505, 66, -23),
	[1680] = Vector3.new(-505, 66, 29),
	[1681] = Vector3.new(-492, 66, -23),
	[1682] = Vector3.new(-492, 66, -10),
	[1683] = Vector3.new(-492, 66, 3),
	[1684] = Vector3.new(-492, 66, 16),
	[1685] = Vector3.new(-492, 66, 29),
	[1686] = Vector3.new(-479, 66, -23),
	[1687] = Vector3.new(-479, 66, -10),
	[1688] = Vector3.new(-479, 66, 3),
	[1689] = Vector3.new(-479, 66, 16),
	[1690] = Vector3.new(-479, 66, 29),
	[1691] = Vector3.new(-466, 66, -23),
	[1692] = Vector3.new(-466, 66, -10),
	[1693] = Vector3.new(-466, 66, 3),
	[1694] = Vector3.new(-466, 66, 16),
	[1695] = Vector3.new(-466, 66, 29),
	[1696] = Vector3.new(197, 66, -247),
	[1697] = Vector3.new(197, 66, -234),
	[1698] = Vector3.new(197, 66, -221),
	[1699] = Vector3.new(197, 66, -208),
	[1700] = Vector3.new(197, 66, -195),
	[1701] = Vector3.new(197, 66, -182),
	[1702] = Vector3.new(197, 66, -169),
	[1703] = Vector3.new(210, 66, -247),
	[1704] = Vector3.new(210, 66, -234),
	[1705] = Vector3.new(210, 66, -221),
	[1706] = Vector3.new(210, 66, -208),
	[1707] = Vector3.new(210, 66, -195),
	[1708] = Vector3.new(210, 66, -182),
	[1709] = Vector3.new(210, 66, -169),
	[1710] = Vector3.new(223, 66, -247),
	[1711] = Vector3.new(223, 66, -234),
	[1712] = Vector3.new(223, 66, -221),
	[1713] = Vector3.new(223, 66, -208),
	[1714] = Vector3.new(223, 66, -195),
	[1715] = Vector3.new(223, 66, -182),
	[1716] = Vector3.new(223, 66, -169),
	[1717] = Vector3.new(236, 66, -247),
	[1718] = Vector3.new(236, 66, -234),
	[1719] = Vector3.new(236, 66, -221),
	[1720] = Vector3.new(236, 66, -208),
	[1721] = Vector3.new(236, 66, -195),
	[1722] = Vector3.new(236, 66, -182),
	[1723] = Vector3.new(236, 66, -169),
	[1724] = Vector3.new(249, 66, -247),
	[1725] = Vector3.new(249, 66, -234),
	[1726] = Vector3.new(249, 66, -221),
	[1727] = Vector3.new(249, 66, -208),
	[1728] = Vector3.new(249, 66, -195),
	[1729] = Vector3.new(249, 66, -182),
	[1730] = Vector3.new(249, 66, -169),
	[1731] = Vector3.new(262, 66, -247),
	[1732] = Vector3.new(262, 66, -234),
	[1733] = Vector3.new(262, 66, -221),
	[1734] = Vector3.new(262, 66, -208),
	[1735] = Vector3.new(262, 66, -195),
	[1736] = Vector3.new(262, 66, -182),
	[1737] = Vector3.new(262, 66, -169),
	[1738] = Vector3.new(275, 66, -247),
	[1739] = Vector3.new(275, 66, -234),
	[1740] = Vector3.new(275, 66, -221),
	[1741] = Vector3.new(275, 66, -208),
	[1742] = Vector3.new(275, 66, -195),
	[1743] = Vector3.new(275, 66, -182),
	[1744] = Vector3.new(275, 66, -169),
	[1745] = Vector3.new(288, 66, -247),
	[1746] = Vector3.new(288, 66, -234),
	[1747] = Vector3.new(288, 66, -221),
	[1748] = Vector3.new(288, 66, -208),
	[1749] = Vector3.new(288, 66, -195),
	[1750] = Vector3.new(288, 66, -182),
	[1751] = Vector3.new(288, 66, -169),
	[1752] = Vector3.new(301, 66, -247),
	[1753] = Vector3.new(301, 66, -234),
	[1754] = Vector3.new(301, 66, -221),
	[1755] = Vector3.new(301, 66, -208),
	[1756] = Vector3.new(301, 66, -195),
	[1757] = Vector3.new(301, 66, -182),
	[1758] = Vector3.new(301, 66, -169),
	[1759] = Vector3.new(314, 66, -247),
	[1760] = Vector3.new(314, 66, -234),
	[1761] = Vector3.new(314, 66, -221),
	[1762] = Vector3.new(314, 66, -208),
	[1763] = Vector3.new(314, 66, -195),
	[1764] = Vector3.new(314, 66, -182),
	[1765] = Vector3.new(314, 66, -169),
	[1766] = Vector3.new(130, 66, -139),
	[1767] = Vector3.new(130, 66, -126),
	[1768] = Vector3.new(130, 66, -113),
	[1769] = Vector3.new(130, 66, -100),
	[1770] = Vector3.new(130, 66, -87),
	[1771] = Vector3.new(143, 66, -139),
	[1772] = Vector3.new(143, 66, -126),
	[1773] = Vector3.new(143, 66, -113),
	[1774] = Vector3.new(143, 66, -100),
	[1775] = Vector3.new(143, 66, -87),
	[1776] = Vector3.new(156, 66, -139),
	[1777] = Vector3.new(156, 66, -126),
	[1778] = Vector3.new(156, 66, -113),
	[1779] = Vector3.new(156, 66, -100),
	[1780] = Vector3.new(156, 66, -87),
	[1781] = Vector3.new(169, 66, -139),
	[1782] = Vector3.new(169, 66, -126),
	[1783] = Vector3.new(169, 66, -113),
	[1784] = Vector3.new(169, 66, -100),
	[1785] = Vector3.new(169, 66, -87),
	[1786] = Vector3.new(182, 66, -139),
	[1787] = Vector3.new(182, 66, -126),
	[1788] = Vector3.new(182, 66, -113),
	[1789] = Vector3.new(182, 66, -100),
	[1790] = Vector3.new(182, 66, -87),
	[1792] = Vector3.new(195, 66, -126),
	[1793] = Vector3.new(195, 66, -113),
	[1794] = Vector3.new(195, 66, -100),
	[1795] = Vector3.new(195, 66, -87),
	[1797] = Vector3.new(208, 66, -126),
	[1798] = Vector3.new(208, 66, -113),
	[1799] = Vector3.new(208, 66, -100),
	[1800] = Vector3.new(208, 66, -87),
	[1801] = Vector3.new(221, 66, -139),
	[1802] = Vector3.new(221, 66, -126),
	[1803] = Vector3.new(221, 66, -113),
	[1804] = Vector3.new(221, 66, -100),
	[1805] = Vector3.new(221, 66, -87),
	[1806] = Vector3.new(234, 66, -139),
	[1807] = Vector3.new(234, 66, -126),
	[1808] = Vector3.new(234, 66, -113),
	[1809] = Vector3.new(234, 66, -100),
	[1810] = Vector3.new(234, 66, -87),
	[1811] = Vector3.new(247, 66, -139),
	[1812] = Vector3.new(247, 66, -126),
	[1813] = Vector3.new(247, 66, -113),
	[1814] = Vector3.new(247, 66, -100),
	[1815] = Vector3.new(247, 66, -87),
	[1816] = Vector3.new(260, 66, -139),
	[1817] = Vector3.new(260, 66, -126),
	[1818] = Vector3.new(260, 66, -113),
	[1819] = Vector3.new(260, 66, -100),
	[1820] = Vector3.new(260, 66, -87),
	[1821] = Vector3.new(273, 66, -139),
	[1822] = Vector3.new(273, 66, -126),
	[1823] = Vector3.new(273, 66, -113),
	[1824] = Vector3.new(273, 66, -100),
	[1825] = Vector3.new(273, 66, -87),
	[1826] = Vector3.new(286, 66, -139),
	[1827] = Vector3.new(286, 66, -126),
	[1828] = Vector3.new(286, 66, -113),
	[1829] = Vector3.new(286, 66, -100),
	[1830] = Vector3.new(286, 66, -87),
	[1831] = Vector3.new(-389, 18, 90),
	[1832] = Vector3.new(-389, 18, 103),
	[1833] = Vector3.new(-389, 18, 116),
	[1838] = Vector3.new(-376, 18, 90),
	[1839] = Vector3.new(-376, 18, 103),
	[1840] = Vector3.new(-376, 18, 116),
	[1841] = Vector3.new(-376, 18, 129),
	[1842] = Vector3.new(-376, 18, 142),
	[1843] = Vector3.new(-376, 18, 155),
	[1844] = Vector3.new(-376, 18, 168),
	[1845] = Vector3.new(-363, 18, 90),
	[1846] = Vector3.new(-363, 18, 103),
	[1847] = Vector3.new(-363, 18, 116),
	[1848] = Vector3.new(-363, 18, 129),
	[1849] = Vector3.new(-363, 18, 142),
	[1850] = Vector3.new(-363, 18, 155),
	[1851] = Vector3.new(-363, 18, 168),
	[1852] = Vector3.new(-350, 18, 90),
	[1853] = Vector3.new(-350, 18, 103),
	[1854] = Vector3.new(-350, 18, 116),
	[1855] = Vector3.new(-350, 18, 129),
	[1856] = Vector3.new(-350, 18, 142),
	[1857] = Vector3.new(-350, 18, 155),
	[1858] = Vector3.new(-350, 18, 168),
	[1859] = Vector3.new(-337, 18, 90),
	[1860] = Vector3.new(-337, 18, 103),
	[1861] = Vector3.new(-337, 18, 116),
	[1862] = Vector3.new(-337, 18, 129),
	[1863] = Vector3.new(-337, 18, 142),
	[1864] = Vector3.new(-337, 18, 155),
	[1865] = Vector3.new(-337, 18, 168),
	[1866] = Vector3.new(-324, 18, 90),
	[1867] = Vector3.new(-324, 18, 103),
	[1868] = Vector3.new(-324, 18, 116),
	[1869] = Vector3.new(-324, 18, 129),
	[1870] = Vector3.new(-324, 18, 142),
	[1871] = Vector3.new(-324, 18, 155),
	[1872] = Vector3.new(-324, 18, 168),
	[1873] = Vector3.new(-311, 18, 90),
	[1874] = Vector3.new(-311, 18, 103),
	[1875] = Vector3.new(-311, 18, 116),
	[1876] = Vector3.new(-311, 18, 129),
	[1877] = Vector3.new(-311, 18, 142),
	[1878] = Vector3.new(-311, 18, 155),
	[1879] = Vector3.new(-311, 18, 168),
	[1880] = Vector3.new(-298, 18, 90),
	[1881] = Vector3.new(-298, 18, 103),
	[1882] = Vector3.new(-298, 18, 116),
	[1883] = Vector3.new(-298, 18, 129),
	[1884] = Vector3.new(-298, 18, 142),
	[1885] = Vector3.new(-298, 18, 155),
	[1886] = Vector3.new(-298, 18, 168),
	[1887] = Vector3.new(-285, 18, 90),
	[1888] = Vector3.new(-285, 18, 103),
	[1889] = Vector3.new(-285, 18, 116),
	[1890] = Vector3.new(-285, 18, 129),
	[1891] = Vector3.new(-285, 18, 142),
	[1892] = Vector3.new(-285, 18, 155),
	[1893] = Vector3.new(-285, 18, 168),
	[1894] = Vector3.new(-272, 18, 90),
	[1895] = Vector3.new(-272, 18, 103),
	[1896] = Vector3.new(-272, 18, 116),
	[1897] = Vector3.new(-272, 18, 129),
	[1898] = Vector3.new(-272, 18, 142),
	[1899] = Vector3.new(-272, 18, 155),
	[1900] = Vector3.new(-272, 18, 168),
	[1906] = Vector3.new(-379, 18, 188),
	[1907] = Vector3.new(-379, 18, 201),
	[1908] = Vector3.new(-379, 18, 214),
	[1909] = Vector3.new(-379, 18, 227),
	[1910] = Vector3.new(-379, 18, 240),
	[1911] = Vector3.new(-366, 18, 188),
	[1912] = Vector3.new(-366, 18, 201),
	[1913] = Vector3.new(-366, 18, 214),
	[1914] = Vector3.new(-366, 18, 227),
	[1915] = Vector3.new(-366, 18, 240),
	[1916] = Vector3.new(-353, 18, 188),
	[1917] = Vector3.new(-353, 18, 201),
	[1918] = Vector3.new(-353, 18, 214),
	[1919] = Vector3.new(-353, 18, 227),
	[1920] = Vector3.new(-353, 18, 240),
	[1921] = Vector3.new(-340, 18, 188),
	[1922] = Vector3.new(-340, 18, 201),
	[1923] = Vector3.new(-340, 18, 214),
	[1924] = Vector3.new(-340, 18, 227),
	[1925] = Vector3.new(-340, 18, 240),
	[1926] = Vector3.new(-327, 18, 188),
	[1927] = Vector3.new(-327, 18, 201),
	[1928] = Vector3.new(-327, 18, 214),
	[1929] = Vector3.new(-327, 18, 227),
	[1930] = Vector3.new(-327, 18, 240),
	[1931] = Vector3.new(-314, 18, 188),
	[1932] = Vector3.new(-314, 18, 201),
	[1933] = Vector3.new(-314, 18, 214),
	[1934] = Vector3.new(-314, 18, 227),
	[1935] = Vector3.new(-314, 18, 240),
	[1936] = Vector3.new(-423, 44, 264),
	[1937] = Vector3.new(-423, 44, 277),
	[1938] = Vector3.new(-423, 44, 290),
	[1939] = Vector3.new(-423, 44, 303),
	[1940] = Vector3.new(-410, 44, 264),
	[1943] = Vector3.new(-410, 44, 303),
	[1944] = Vector3.new(-397, 44, 264),
	[1945] = Vector3.new(-397, 44, 277),
	[1946] = Vector3.new(-397, 44, 290),
	[1947] = Vector3.new(-397, 44, 303),
	[1948] = Vector3.new(-384, 44, 264),
	[1949] = Vector3.new(-384, 44, 277),
	[1950] = Vector3.new(-384, 44, 290),
	[1951] = Vector3.new(-384, 44, 303),
	[1952] = Vector3.new(-371, 44, 264),
	[1953] = Vector3.new(-371, 44, 277),
	[1954] = Vector3.new(-371, 44, 290),
	[1955] = Vector3.new(-371, 44, 303),
	[1956] = Vector3.new(-358, 44, 264),
	[1957] = Vector3.new(-358, 44, 277),
	[1958] = Vector3.new(-358, 44, 290),
	[1959] = Vector3.new(-358, 44, 303),
	[1961] = Vector3.new(-345, 44, 277),
	[1962] = Vector3.new(-345, 44, 290),
	[1963] = Vector3.new(-345, 44, 303),
	[1965] = Vector3.new(-332, 44, 277),
	[1966] = Vector3.new(-332, 44, 290),
	[1967] = Vector3.new(-332, 44, 303),
	[1969] = Vector3.new(-319, 44, 277),
	[1970] = Vector3.new(-319, 44, 290),
	[1971] = Vector3.new(-319, 44, 303),
	[1973] = Vector3.new(-306, 44, 277),
	[1974] = Vector3.new(-306, 44, 290),
	[1975] = Vector3.new(-306, 44, 303),
	[1977] = Vector3.new(-293, 44, 277),
	[1978] = Vector3.new(-293, 44, 290),
	[1979] = Vector3.new(-293, 44, 303),
	[1980] = Vector3.new(-385, 18, 317),
	[1981] = Vector3.new(-385, 18, 330),
	[1982] = Vector3.new(-372, 18, 317),
	[1984] = Vector3.new(-359, 18, 317),
	[1985] = Vector3.new(-359, 18, 330),
	[1986] = Vector3.new(-346, 18, 317),
	[1987] = Vector3.new(-346, 18, 330),
	[1988] = Vector3.new(-333, 18, 317),
	[1989] = Vector3.new(-333, 18, 330),
	[1990] = Vector3.new(-320, 18, 317),
	[1991] = Vector3.new(-320, 18, 330),
	[1992] = Vector3.new(-307, 18, 317),
	[1993] = Vector3.new(-307, 18, 330),
	[1994] = Vector3.new(-294, 18, 317),
	[1995] = Vector3.new(-294, 18, 330),
	[1996] = Vector3.new(-281, 18, 317),
	[1997] = Vector3.new(-281, 18, 330),
	[1998] = Vector3.new(-382, 66, 175),
	[1999] = Vector3.new(-382, 66, 188),
	[2005] = Vector3.new(-369, 66, 175),
	[2006] = Vector3.new(-369, 66, 188),
	[2010] = Vector3.new(-369, 66, 240),
	[2011] = Vector3.new(-369, 66, 253),
	[2012] = Vector3.new(-356, 66, 175),
	[2013] = Vector3.new(-356, 66, 188),
	[2017] = Vector3.new(-356, 66, 240),
	[2018] = Vector3.new(-356, 66, 253),
	[2019] = Vector3.new(-343, 66, 175),
	[2020] = Vector3.new(-343, 66, 188),
	[2021] = Vector3.new(-343, 66, 201),
	[2022] = Vector3.new(-343, 66, 214),
	[2023] = Vector3.new(-343, 66, 227),
	[2024] = Vector3.new(-343, 66, 240),
	[2026] = Vector3.new(-330, 66, 175),
	[2027] = Vector3.new(-330, 66, 188),
	[2028] = Vector3.new(-330, 66, 201),
	[2029] = Vector3.new(-330, 66, 214),
	[2030] = Vector3.new(-330, 66, 227),
	[2031] = Vector3.new(-330, 66, 240),
	[2033] = Vector3.new(-317, 66, 175),
	[2034] = Vector3.new(-317, 66, 188),
	[2035] = Vector3.new(-317, 66, 201),
	[2036] = Vector3.new(-317, 66, 214),
	[2037] = Vector3.new(-317, 66, 227),
	[2038] = Vector3.new(-317, 66, 240),
	[2039] = Vector3.new(-317, 66, 253),
	[2040] = Vector3.new(-304, 66, 175),
	[2041] = Vector3.new(-304, 66, 188),
	[2042] = Vector3.new(-304, 66, 201),
	[2043] = Vector3.new(-304, 66, 214),
	[2044] = Vector3.new(-304, 66, 227),
	[2045] = Vector3.new(-304, 66, 240),
	[2046] = Vector3.new(-304, 66, 253),
	[2047] = Vector3.new(-379, 48, 359),
	[2048] = Vector3.new(-379, 48, 372),
	[2049] = Vector3.new(-379, 48, 385),
	[2050] = Vector3.new(-379, 48, 398),
	[2051] = Vector3.new(-366, 48, 359),
	[2052] = Vector3.new(-366, 48, 372),
	[2053] = Vector3.new(-366, 48, 385),
	[2054] = Vector3.new(-366, 48, 398),
	[2055] = Vector3.new(-353, 48, 359),
	[2056] = Vector3.new(-353, 48, 372),
	[2057] = Vector3.new(-353, 48, 385),
	[2059] = Vector3.new(-340, 48, 359),
	[2060] = Vector3.new(-340, 48, 372),
	[2061] = Vector3.new(-340, 48, 385),
	[2062] = Vector3.new(-340, 48, 398),
	[2063] = Vector3.new(-327, 48, 359),
	[2064] = Vector3.new(-327, 48, 372),
	[2065] = Vector3.new(-327, 48, 385),
	[2066] = Vector3.new(-327, 48, 398),
	[2067] = Vector3.new(-314, 48, 359),
	[2068] = Vector3.new(-314, 48, 372),
	[2069] = Vector3.new(-314, 48, 385),
	[2070] = Vector3.new(-314, 48, 398),
	[2071] = Vector3.new(-301, 48, 359),
	[2072] = Vector3.new(-301, 48, 372),
	[2073] = Vector3.new(-301, 48, 385),
	[2074] = Vector3.new(-301, 48, 398),
	[2075] = Vector3.new(-523, 48, 384),
	[2076] = Vector3.new(-523, 48, 397),
	[2077] = Vector3.new(-523, 48, 410),
	[2078] = Vector3.new(-510, 48, 384),
	[2079] = Vector3.new(-510, 48, 397),
	[2080] = Vector3.new(-510, 48, 410),
	[2081] = Vector3.new(-497, 48, 384),
	[2082] = Vector3.new(-497, 48, 397),
	[2084] = Vector3.new(-484, 48, 384),
	[2085] = Vector3.new(-484, 48, 397),
	[2087] = Vector3.new(-471, 48, 384),
	[2088] = Vector3.new(-471, 48, 397),
	[2090] = Vector3.new(-458, 48, 384),
	[2091] = Vector3.new(-458, 48, 397),
	[2093] = Vector3.new(-445, 48, 384),
	[2094] = Vector3.new(-445, 48, 397),
	[2096] = Vector3.new(-432, 48, 384),
	[2097] = Vector3.new(-432, 48, 397),
	[2099] = Vector3.new(-419, 48, 384),
	[2100] = Vector3.new(-419, 48, 397),
	[2103] = Vector3.new(-406, 48, 397),
	[2105] = Vector3.new(-393, 48, 384),
	[2106] = Vector3.new(-393, 48, 397),
	[2107] = Vector3.new(-393, 48, 410),
	[2120] = Vector3.new(-496, 48, 427),
	[2121] = Vector3.new(-496, 48, 440),
	[2122] = Vector3.new(-496, 48, 453),
	[2123] = Vector3.new(-496, 48, 466),
	[2124] = Vector3.new(-496, 48, 479),
	[2125] = Vector3.new(-496, 48, 492),
	[2126] = Vector3.new(-496, 48, 505),
	[2127] = Vector3.new(-496, 48, 518),
	[2128] = Vector3.new(-496, 48, 531),
	[2129] = Vector3.new(-496, 48, 544),
	[2130] = Vector3.new(-496, 48, 557),
	[2131] = Vector3.new(-496, 48, 570),
	[2144] = Vector3.new(-432, 70, 426),
	[2145] = Vector3.new(-432, 70, 439),
	[2146] = Vector3.new(-432, 70, 452),
	[2147] = Vector3.new(-432, 70, 465),
	[2148] = Vector3.new(-419, 70, 426),
	[2149] = Vector3.new(-419, 70, 439),
	[2150] = Vector3.new(-419, 70, 452),
	[2151] = Vector3.new(-419, 70, 465),
	[2152] = Vector3.new(-406, 70, 426),
	[2153] = Vector3.new(-406, 70, 439),
	[2154] = Vector3.new(-406, 70, 452),
	[2155] = Vector3.new(-406, 70, 465),
	[2156] = Vector3.new(-393, 70, 426),
	[2157] = Vector3.new(-393, 70, 439),
	[2158] = Vector3.new(-393, 70, 452),
	[2159] = Vector3.new(-393, 70, 465),
	[2168] = Vector3.new(-358, 80, 449),
	[2169] = Vector3.new(-358, 80, 462),
	[2170] = Vector3.new(-345, 80, 436),
	[2171] = Vector3.new(-345, 80, 449),
	[2172] = Vector3.new(-345, 80, 462),
	[2173] = Vector3.new(-332, 80, 436),
	[2174] = Vector3.new(-332, 80, 449),
	[2175] = Vector3.new(-332, 80, 462),
	[2176] = Vector3.new(-319, 80, 436),
	[2177] = Vector3.new(-319, 80, 449),
	[2178] = Vector3.new(-319, 80, 462),
	[2179] = Vector3.new(-14, 2, 162),
	[2180] = Vector3.new(-14, 2, 175),
	[2181] = Vector3.new(-14, 2, 188),
	[2182] = Vector3.new(-14, 2, 201),
	[2183] = Vector3.new(-1, 2, 162),
	[2184] = Vector3.new(-1, 2, 175),
	[2185] = Vector3.new(-1, 2, 188),
	[2186] = Vector3.new(-1, 2, 201),
	[2187] = Vector3.new(12, 2, 162),
	[2188] = Vector3.new(12, 2, 175),
	[2189] = Vector3.new(12, 2, 188),
	[2190] = Vector3.new(12, 2, 201),
	[2191] = Vector3.new(25, 2, 162),
	[2192] = Vector3.new(25, 2, 175),
	[2193] = Vector3.new(25, 2, 188),
	[2194] = Vector3.new(25, 2, 201),
	[2195] = Vector3.new(38, 2, 162),
	[2196] = Vector3.new(38, 2, 175),
	[2197] = Vector3.new(38, 2, 188),
	[2198] = Vector3.new(38, 2, 201),
	[2199] = Vector3.new(51, 2, 162),
	[2200] = Vector3.new(51, 2, 175),
	[2201] = Vector3.new(51, 2, 188),
	[2202] = Vector3.new(51, 2, 201),
	[2203] = Vector3.new(-196, 2, 267),
	[2204] = Vector3.new(-196, 2, 280),
	[2205] = Vector3.new(-196, 2, 293),
	[2206] = Vector3.new(-196, 2, 306),
	[2207] = Vector3.new(-196, 2, 319),
	[2208] = Vector3.new(-196, 2, 332),
	[2210] = Vector3.new(-183, 2, 267),
	[2211] = Vector3.new(-183, 2, 280),
	[2212] = Vector3.new(-183, 2, 293),
	[2213] = Vector3.new(-183, 2, 306),
	[2214] = Vector3.new(-183, 2, 319),
	[2215] = Vector3.new(-183, 2, 332),
	[2217] = Vector3.new(-170, 2, 267),
	[2218] = Vector3.new(-170, 2, 280),
	[2219] = Vector3.new(-170, 2, 293),
	[2220] = Vector3.new(-170, 2, 306),
	[2221] = Vector3.new(-170, 2, 319),
	[2222] = Vector3.new(-170, 2, 332),
	[2224] = Vector3.new(-157, 2, 267),
	[2225] = Vector3.new(-157, 2, 280),
	[2226] = Vector3.new(-157, 2, 293),
	[2227] = Vector3.new(-157, 2, 306),
	[2228] = Vector3.new(-157, 2, 319),
	[2229] = Vector3.new(-157, 2, 332),
	[2231] = Vector3.new(-144, 2, 267),
	[2232] = Vector3.new(-144, 2, 280),
	[2233] = Vector3.new(-144, 2, 293),
	[2234] = Vector3.new(-144, 2, 306),
	[2235] = Vector3.new(-144, 2, 319),
	[2236] = Vector3.new(-144, 2, 332),
	[2238] = Vector3.new(-131, 2, 267),
	[2239] = Vector3.new(-131, 2, 280),
	[2240] = Vector3.new(-131, 2, 293),
	[2241] = Vector3.new(-131, 2, 306),
	[2242] = Vector3.new(-131, 2, 319),
	[2243] = Vector3.new(-131, 2, 332),
	[2245] = Vector3.new(-118, 2, 267),
	[2246] = Vector3.new(-118, 2, 280),
	[2247] = Vector3.new(-118, 2, 293),
	[2248] = Vector3.new(-118, 2, 306),
	[2249] = Vector3.new(-118, 2, 319),
	[2250] = Vector3.new(-118, 2, 332),
	[2252] = Vector3.new(-105, 2, 267),
	[2253] = Vector3.new(-105, 2, 280),
	[2254] = Vector3.new(-105, 2, 293),
	[2255] = Vector3.new(-105, 2, 306),
	[2256] = Vector3.new(-105, 2, 319),
	[2257] = Vector3.new(-105, 2, 332),
	[2259] = Vector3.new(-92, 2, 267),
	[2260] = Vector3.new(-92, 2, 280),
	[2261] = Vector3.new(-92, 2, 293),
	[2262] = Vector3.new(-92, 2, 306),
	[2263] = Vector3.new(-92, 2, 319),
	[2264] = Vector3.new(-92, 2, 332),
	[2267] = Vector3.new(-79, 2, 280),
	[2268] = Vector3.new(-79, 2, 293),
	[2269] = Vector3.new(-79, 2, 306),
	[2270] = Vector3.new(-79, 2, 319),
	[2271] = Vector3.new(-79, 2, 332),
	[2273] = Vector3.new(-66, 2, 267),
	[2274] = Vector3.new(-66, 2, 280),
	[2275] = Vector3.new(-66, 2, 293),
	[2276] = Vector3.new(-66, 2, 306),
	[2277] = Vector3.new(-66, 2, 319),
	[2278] = Vector3.new(-66, 2, 332),
	[2280] = Vector3.new(-53, 2, 267),
	[2282] = Vector3.new(-53, 2, 293),
	[2283] = Vector3.new(-53, 2, 306),
	[2284] = Vector3.new(-53, 2, 319),
	[2285] = Vector3.new(-53, 2, 332),
	[2287] = Vector3.new(-40, 2, 267),
	[2289] = Vector3.new(-40, 2, 293),
	[2290] = Vector3.new(-40, 2, 306),
	[2291] = Vector3.new(-40, 2, 319),
	[2292] = Vector3.new(-40, 2, 332),
	[2294] = Vector3.new(-27, 2, 267),
	[2295] = Vector3.new(-27, 2, 280),
	[2296] = Vector3.new(-27, 2, 293),
	[2297] = Vector3.new(-27, 2, 306),
	[2298] = Vector3.new(-27, 2, 319),
	[2299] = Vector3.new(-27, 2, 332),
	[2302] = Vector3.new(-14, 2, 280),
	[2303] = Vector3.new(-14, 2, 293),
	[2304] = Vector3.new(-14, 2, 306),
	[2305] = Vector3.new(-14, 2, 319),
	[2306] = Vector3.new(-14, 2, 332),
	[2309] = Vector3.new(-1, 2, 280),
	[2310] = Vector3.new(-1, 2, 293),
	[2311] = Vector3.new(-1, 2, 306),
	[2312] = Vector3.new(-1, 2, 319),
	[2313] = Vector3.new(-1, 2, 332),
	[2315] = Vector3.new(12, 2, 267),
	[2316] = Vector3.new(12, 2, 280),
	[2317] = Vector3.new(12, 2, 293),
	[2318] = Vector3.new(12, 2, 306),
	[2319] = Vector3.new(12, 2, 319),
	[2320] = Vector3.new(12, 2, 332),
	[2321] = Vector3.new(12, 2, 345),
	[2322] = Vector3.new(25, 2, 267),
	[2323] = Vector3.new(25, 2, 280),
	[2324] = Vector3.new(25, 2, 293),
	[2325] = Vector3.new(25, 2, 306),
	[2326] = Vector3.new(25, 2, 319),
	[2329] = Vector3.new(38, 2, 267),
	[2330] = Vector3.new(38, 2, 280),
	[2331] = Vector3.new(38, 2, 293),
	[2332] = Vector3.new(38, 2, 306),
	[2333] = Vector3.new(38, 2, 319),
	[2336] = Vector3.new(51, 2, 267),
	[2337] = Vector3.new(51, 2, 280),
	[2338] = Vector3.new(51, 2, 293),
	[2339] = Vector3.new(51, 2, 306),
	[2340] = Vector3.new(51, 2, 319),
	[2343] = Vector3.new(-273, 2, 288),
	[2344] = Vector3.new(-273, 2, 301),
	[2346] = Vector3.new(-260, 2, 288),
	[2347] = Vector3.new(-260, 2, 301),
	[2348] = Vector3.new(-260, 2, 314),
	[2349] = Vector3.new(-247, 2, 288),
	[2350] = Vector3.new(-247, 2, 301),
	[2351] = Vector3.new(-247, 2, 314),
	[2352] = Vector3.new(-234, 2, 288),
	[2353] = Vector3.new(-234, 2, 301),
	[2354] = Vector3.new(-234, 2, 314),
	[2355] = Vector3.new(-221, 2, 288),
	[2356] = Vector3.new(-221, 2, 301),
	[2357] = Vector3.new(-221, 2, 314),
	[2358] = Vector3.new(-208, 2, 288),
	[2359] = Vector3.new(-208, 2, 301),
	[2360] = Vector3.new(-208, 2, 314),
	[2361] = Vector3.new(25, 2, 133),
	[2362] = Vector3.new(25, 2, 146),
	[2363] = Vector3.new(38, 2, 133),
	[2364] = Vector3.new(38, 2, 146),
	[2366] = Vector3.new(51, 2, 146),
	[2367] = Vector3.new(67, 17, 167),
	[2368] = Vector3.new(67, 17, 180),
	[2369] = Vector3.new(67, 17, 193),
	[2370] = Vector3.new(67, 17, 206),
	[2371] = Vector3.new(67, 17, 219),
	[2372] = Vector3.new(67, 17, 232),
	[2373] = Vector3.new(67, 17, 245),
	[2374] = Vector3.new(80, 17, 167),
	[2375] = Vector3.new(80, 17, 180),
	[2376] = Vector3.new(80, 17, 193),
	[2377] = Vector3.new(80, 17, 206),
	[2378] = Vector3.new(80, 17, 219),
	[2379] = Vector3.new(80, 17, 232),
	[2380] = Vector3.new(80, 17, 245),
	[2381] = Vector3.new(93, 17, 167),
	[2382] = Vector3.new(93, 17, 180),
	[2383] = Vector3.new(93, 17, 193),
	[2384] = Vector3.new(93, 17, 206),
	[2385] = Vector3.new(93, 17, 219),
	[2386] = Vector3.new(93, 17, 232),
	[2388] = Vector3.new(-94, 18, -61),
	[2389] = Vector3.new(-94, 18, -48),
	[2390] = Vector3.new(-94, 18, -35),
	[2391] = Vector3.new(-94, 18, -22),
	[2392] = Vector3.new(-94, 18, -9),
	[2393] = Vector3.new(-94, 18, 4),
	[2394] = Vector3.new(-94, 18, 17),
	[2395] = Vector3.new(-94, 18, 30),
	[2396] = Vector3.new(-94, 18, 43),
	[2397] = Vector3.new(-81, 18, -61),
	[2398] = Vector3.new(-81, 18, -48),
	[2399] = Vector3.new(-81, 18, -35),
	[2400] = Vector3.new(-81, 18, -22),
	[2401] = Vector3.new(-81, 18, -9),
	[2402] = Vector3.new(-81, 18, 4),
	[2403] = Vector3.new(-81, 18, 17),
	[2404] = Vector3.new(-81, 18, 30),
	[2405] = Vector3.new(-81, 18, 43),
	[2406] = Vector3.new(-68, 18, -61),
	[2407] = Vector3.new(-68, 18, -48),
	[2408] = Vector3.new(-68, 18, -35),
	[2409] = Vector3.new(-68, 18, -22),
	[2410] = Vector3.new(-68, 18, -9),
	[2411] = Vector3.new(-68, 18, 4),
	[2412] = Vector3.new(-68, 18, 17),
	[2413] = Vector3.new(-68, 18, 30),
	[2414] = Vector3.new(-68, 18, 43),
	[2415] = Vector3.new(-55, 18, -61),
	[2416] = Vector3.new(-55, 18, -48),
	[2417] = Vector3.new(-55, 18, -35),
	[2418] = Vector3.new(-55, 18, -22),
	[2419] = Vector3.new(-55, 18, -9),
	[2420] = Vector3.new(-55, 18, 4),
	[2421] = Vector3.new(-55, 18, 17),
	[2422] = Vector3.new(-55, 18, 30),
	[2423] = Vector3.new(-55, 18, 43),
	[2424] = Vector3.new(-42, 18, -61),
	[2425] = Vector3.new(-42, 18, -48),
	[2426] = Vector3.new(-42, 18, -35),
	[2427] = Vector3.new(-42, 18, -22),
	[2428] = Vector3.new(-42, 18, -9),
	[2429] = Vector3.new(-42, 18, 4),
	[2430] = Vector3.new(-42, 18, 17),
	[2431] = Vector3.new(-42, 18, 30),
	[2432] = Vector3.new(-42, 18, 43),
	[2433] = Vector3.new(-29, 18, -61),
	[2434] = Vector3.new(-29, 18, -48),
	[2435] = Vector3.new(-29, 18, -35),
	[2436] = Vector3.new(-29, 18, -22),
	[2437] = Vector3.new(-29, 18, -9),
	[2438] = Vector3.new(-29, 18, 4),
	[2439] = Vector3.new(-29, 18, 17),
	[2440] = Vector3.new(-29, 18, 30),
	[2441] = Vector3.new(-29, 18, 43),
	[2442] = Vector3.new(-16, 18, -61),
	[2443] = Vector3.new(-16, 18, -48),
	[2444] = Vector3.new(-16, 18, -35),
	[2445] = Vector3.new(-16, 18, -22),
	[2446] = Vector3.new(-16, 18, -9),
	[2447] = Vector3.new(-16, 18, 4),
	[2448] = Vector3.new(-16, 18, 17),
	[2449] = Vector3.new(-16, 18, 30),
	[2450] = Vector3.new(-16, 18, 43),
	[2451] = Vector3.new(-3, 18, -61),
	[2452] = Vector3.new(-3, 18, -48),
	[2453] = Vector3.new(-3, 18, -35),
	[2454] = Vector3.new(-3, 18, -22),
	[2455] = Vector3.new(-3, 18, -9),
	[2456] = Vector3.new(-3, 18, 4),
	[2457] = Vector3.new(-3, 18, 17),
	[2458] = Vector3.new(-3, 18, 30),
	[2459] = Vector3.new(-3, 18, 43),
	[2460] = Vector3.new(10, 18, -61),
	[2461] = Vector3.new(10, 18, -48),
	[2462] = Vector3.new(10, 18, -35),
	[2463] = Vector3.new(10, 18, -22),
	[2464] = Vector3.new(10, 18, -9),
	[2465] = Vector3.new(10, 18, 4),
	[2466] = Vector3.new(10, 18, 17),
	[2467] = Vector3.new(10, 18, 30),
	[2468] = Vector3.new(10, 18, 43),
	[2470] = Vector3.new(64, 63, 272),
	[2471] = Vector3.new(64, 63, 285),
	[2473] = Vector3.new(64, 63, 311),
	[2474] = Vector3.new(64, 63, 324),
	[2475] = Vector3.new(77, 63, 259),
	[2476] = Vector3.new(77, 63, 272),
	[2477] = Vector3.new(77, 63, 285),
	[2478] = Vector3.new(77, 63, 298),
	[2479] = Vector3.new(77, 63, 311),
	[2480] = Vector3.new(77, 63, 324),
	[2481] = Vector3.new(90, 63, 259),
	[2482] = Vector3.new(90, 63, 272),
	[2483] = Vector3.new(90, 63, 285),
	[2484] = Vector3.new(90, 63, 298),
	[2485] = Vector3.new(90, 63, 311),
	[2486] = Vector3.new(90, 63, 324),
	[2487] = Vector3.new(103, 63, 259),
	[2488] = Vector3.new(103, 63, 272),
	[2489] = Vector3.new(103, 63, 285),
	[2490] = Vector3.new(103, 63, 298),
	[2491] = Vector3.new(103, 63, 311),
	[2493] = Vector3.new(-218, 18, -61),
	[2494] = Vector3.new(-218, 18, -48),
	[2495] = Vector3.new(-218, 18, -35),
	[2496] = Vector3.new(-218, 18, -22),
	[2497] = Vector3.new(-218, 18, -9),
	[2498] = Vector3.new(-218, 18, 4),
	[2499] = Vector3.new(-218, 18, 17),
	[2500] = Vector3.new(-218, 18, 30),
	[2501] = Vector3.new(-218, 18, 43),
	[2502] = Vector3.new(-205, 18, -61),
	[2503] = Vector3.new(-205, 18, -48),
	[2504] = Vector3.new(-205, 18, -35),
	[2505] = Vector3.new(-205, 18, -22),
	[2506] = Vector3.new(-205, 18, -9),
	[2507] = Vector3.new(-205, 18, 4),
	[2508] = Vector3.new(-205, 18, 17),
	[2509] = Vector3.new(-205, 18, 30),
	[2510] = Vector3.new(-205, 18, 43),
	[2511] = Vector3.new(-192, 18, -61),
	[2512] = Vector3.new(-192, 18, -48),
	[2513] = Vector3.new(-192, 18, -35),
	[2514] = Vector3.new(-192, 18, -22),
	[2515] = Vector3.new(-192, 18, -9),
	[2516] = Vector3.new(-192, 18, 4),
	[2517] = Vector3.new(-192, 18, 17),
	[2518] = Vector3.new(-192, 18, 30),
	[2519] = Vector3.new(-192, 18, 43),
	[2520] = Vector3.new(-179, 18, -61),
	[2521] = Vector3.new(-179, 18, -48),
	[2522] = Vector3.new(-179, 18, -35),
	[2523] = Vector3.new(-179, 18, -22),
	[2524] = Vector3.new(-179, 18, -9),
	[2525] = Vector3.new(-179, 18, 4),
	[2526] = Vector3.new(-179, 18, 17),
	[2527] = Vector3.new(-179, 18, 30),
	[2528] = Vector3.new(-179, 18, 43),
	[2529] = Vector3.new(-166, 18, -61),
	[2530] = Vector3.new(-166, 18, -48),
	[2531] = Vector3.new(-166, 18, -35),
	[2532] = Vector3.new(-166, 18, -22),
	[2533] = Vector3.new(-166, 18, -9),
	[2534] = Vector3.new(-166, 18, 4),
	[2535] = Vector3.new(-166, 18, 17),
	[2536] = Vector3.new(-166, 18, 30),
	[2537] = Vector3.new(-166, 18, 43),
	[2538] = Vector3.new(-153, 18, -61),
	[2539] = Vector3.new(-153, 18, -48),
	[2540] = Vector3.new(-153, 18, -35),
	[2541] = Vector3.new(-153, 18, -22),
	[2542] = Vector3.new(-153, 18, -9),
	[2543] = Vector3.new(-153, 18, 4),
	[2544] = Vector3.new(-153, 18, 17),
	[2545] = Vector3.new(-153, 18, 30),
	[2546] = Vector3.new(-153, 18, 43),
	[2547] = Vector3.new(-140, 18, -61),
	[2548] = Vector3.new(-140, 18, -48),
	[2549] = Vector3.new(-140, 18, -35),
	[2550] = Vector3.new(-140, 18, -22),
	[2551] = Vector3.new(-140, 18, -9),
	[2552] = Vector3.new(-140, 18, 4),
	[2553] = Vector3.new(-140, 18, 17),
	[2554] = Vector3.new(-140, 18, 30),
	[2555] = Vector3.new(-140, 18, 43),
	[2556] = Vector3.new(378, 94, -221),
	[2557] = Vector3.new(378, 94, -208),
	[2558] = Vector3.new(378, 94, -195),
	[2559] = Vector3.new(378, 94, -182),
	[2560] = Vector3.new(378, 94, -169),
	[2561] = Vector3.new(378, 94, -156),
	[2562] = Vector3.new(378, 94, -143),
	[2563] = Vector3.new(378, 94, -130),
	[2564] = Vector3.new(391, 94, -221),
	[2565] = Vector3.new(391, 94, -208),
	[2566] = Vector3.new(391, 94, -195),
	[2567] = Vector3.new(391, 94, -182),
	[2568] = Vector3.new(391, 94, -169),
	[2569] = Vector3.new(391, 94, -156),
	[2570] = Vector3.new(391, 94, -143),
	[2571] = Vector3.new(391, 94, -130),
	[2572] = Vector3.new(404, 94, -221),
	[2573] = Vector3.new(404, 94, -208),
	[2574] = Vector3.new(404, 94, -195),
	[2575] = Vector3.new(404, 94, -182),
	[2576] = Vector3.new(404, 94, -169),
	[2577] = Vector3.new(404, 94, -156),
	[2578] = Vector3.new(404, 94, -143),
	[2579] = Vector3.new(404, 94, -130),
	[2580] = Vector3.new(417, 94, -221),
	[2581] = Vector3.new(417, 94, -208),
	[2582] = Vector3.new(417, 94, -195),
	[2583] = Vector3.new(417, 94, -182),
	[2584] = Vector3.new(417, 94, -169),
	[2585] = Vector3.new(417, 94, -156),
	[2586] = Vector3.new(417, 94, -143),
	[2587] = Vector3.new(417, 94, -130),
	[2588] = Vector3.new(430, 94, -221),
	[2589] = Vector3.new(430, 94, -208),
	[2590] = Vector3.new(430, 94, -195),
	[2591] = Vector3.new(430, 94, -182),
	[2592] = Vector3.new(430, 94, -169),
	[2593] = Vector3.new(430, 94, -156),
	[2594] = Vector3.new(430, 94, -143),
	[2595] = Vector3.new(430, 94, -130),
	[2596] = Vector3.new(443, 94, -221),
	[2597] = Vector3.new(443, 94, -208),
	[2598] = Vector3.new(443, 94, -195),
	[2599] = Vector3.new(443, 94, -182),
	[2600] = Vector3.new(443, 94, -169),
	[2601] = Vector3.new(443, 94, -156),
	[2602] = Vector3.new(443, 94, -143),
	[2603] = Vector3.new(443, 94, -130),
	[2604] = Vector3.new(456, 94, -221),
	[2605] = Vector3.new(456, 94, -208),
	[2606] = Vector3.new(456, 94, -195),
	[2607] = Vector3.new(456, 94, -182),
	[2608] = Vector3.new(456, 94, -169),
	[2609] = Vector3.new(456, 94, -156),
	[2610] = Vector3.new(456, 94, -143),
	[2611] = Vector3.new(456, 94, -130),
	[2612] = Vector3.new(469, 94, -221),
	[2613] = Vector3.new(469, 94, -208),
	[2614] = Vector3.new(469, 94, -195),
	[2615] = Vector3.new(469, 94, -182),
	[2616] = Vector3.new(469, 94, -169),
	[2617] = Vector3.new(469, 94, -156),
	[2618] = Vector3.new(469, 94, -143),
	[2619] = Vector3.new(469, 94, -130),
	[2620] = Vector3.new(-246, 2, 71),
	[2621] = Vector3.new(-246, 2, 84),
	[2622] = Vector3.new(-246, 2, 97),
	[2623] = Vector3.new(-246, 2, 110),
	[2624] = Vector3.new(-246, 2, 123),
	[2625] = Vector3.new(-246, 2, 136),
	[2626] = Vector3.new(-246, 2, 149),
	[2627] = Vector3.new(-246, 2, 162),
	[2628] = Vector3.new(-246, 2, 175),
	[2629] = Vector3.new(-246, 2, 188),
	[2630] = Vector3.new(-246, 2, 201),
	[2631] = Vector3.new(-246, 2, 214),
	[2632] = Vector3.new(-246, 2, 227),
	[2633] = Vector3.new(-246, 2, 240),
	[2635] = Vector3.new(-233, 2, 71),
	[2636] = Vector3.new(-233, 2, 84),
	[2637] = Vector3.new(-233, 2, 97),
	[2638] = Vector3.new(-233, 2, 110),
	[2639] = Vector3.new(-233, 2, 123),
	[2640] = Vector3.new(-233, 2, 136),
	[2641] = Vector3.new(-233, 2, 149),
	[2642] = Vector3.new(-233, 2, 162),
	[2643] = Vector3.new(-233, 2, 175),
	[2644] = Vector3.new(-233, 2, 188),
	[2645] = Vector3.new(-233, 2, 201),
	[2646] = Vector3.new(-233, 2, 214),
	[2647] = Vector3.new(-233, 2, 227),
	[2648] = Vector3.new(-233, 2, 240),
	[2649] = Vector3.new(-233, 2, 253),
	[2650] = Vector3.new(-220, 2, 71),
	[2651] = Vector3.new(-220, 2, 84),
	[2652] = Vector3.new(-220, 2, 97),
	[2653] = Vector3.new(-220, 2, 110),
	[2654] = Vector3.new(-220, 2, 123),
	[2655] = Vector3.new(-220, 2, 136),
	[2656] = Vector3.new(-220, 2, 149),
	[2657] = Vector3.new(-220, 2, 162),
	[2658] = Vector3.new(-220, 2, 175),
	[2659] = Vector3.new(-220, 2, 188),
	[2660] = Vector3.new(-220, 2, 201),
	[2661] = Vector3.new(-220, 2, 214),
	[2662] = Vector3.new(-220, 2, 227),
	[2663] = Vector3.new(-220, 2, 240),
	[2664] = Vector3.new(-220, 2, 253),
	[2665] = Vector3.new(-207, 2, 71),
	[2666] = Vector3.new(-207, 2, 84),
	[2667] = Vector3.new(-207, 2, 97),
	[2668] = Vector3.new(-207, 2, 110),
	[2669] = Vector3.new(-207, 2, 123),
	[2670] = Vector3.new(-207, 2, 136),
	[2671] = Vector3.new(-207, 2, 149),
	[2672] = Vector3.new(-207, 2, 162),
	[2673] = Vector3.new(-207, 2, 175),
	[2674] = Vector3.new(-207, 2, 188),
	[2675] = Vector3.new(-207, 2, 201),
	[2676] = Vector3.new(-207, 2, 214),
	[2677] = Vector3.new(-207, 2, 227),
	[2678] = Vector3.new(-207, 2, 240),
	[2679] = Vector3.new(-207, 2, 253),
	[2680] = Vector3.new(-194, 2, 71),
	[2681] = Vector3.new(-194, 2, 84),
	[2682] = Vector3.new(-194, 2, 97),
	[2683] = Vector3.new(-194, 2, 110),
	[2684] = Vector3.new(-194, 2, 123),
	[2685] = Vector3.new(-194, 2, 136),
	[2686] = Vector3.new(-194, 2, 149),
	[2687] = Vector3.new(-194, 2, 162),
	[2688] = Vector3.new(-194, 2, 175),
	[2689] = Vector3.new(-194, 2, 188),
	[2690] = Vector3.new(-194, 2, 201),
	[2691] = Vector3.new(-194, 2, 214),
	[2692] = Vector3.new(-194, 2, 227),
	[2693] = Vector3.new(-194, 2, 240),
	[2694] = Vector3.new(-194, 2, 253),
	[2695] = Vector3.new(-181, 2, 71),
	[2696] = Vector3.new(-181, 2, 84),
	[2697] = Vector3.new(-181, 2, 97),
	[2698] = Vector3.new(-181, 2, 110),
	[2699] = Vector3.new(-181, 2, 123),
	[2700] = Vector3.new(-181, 2, 136),
	[2701] = Vector3.new(-181, 2, 149),
	[2702] = Vector3.new(-181, 2, 162),
	[2703] = Vector3.new(-181, 2, 175),
	[2704] = Vector3.new(-181, 2, 188),
	[2705] = Vector3.new(-181, 2, 201),
	[2706] = Vector3.new(-181, 2, 214),
	[2707] = Vector3.new(-181, 2, 227),
	[2708] = Vector3.new(-181, 2, 240),
	[2709] = Vector3.new(-181, 2, 253),
	[2710] = Vector3.new(-168, 2, 71),
	[2711] = Vector3.new(-168, 2, 84),
	[2712] = Vector3.new(-168, 2, 97),
	[2713] = Vector3.new(-168, 2, 110),
	[2714] = Vector3.new(-168, 2, 123),
	[2715] = Vector3.new(-168, 2, 136),
	[2716] = Vector3.new(-168, 2, 149),
	[2717] = Vector3.new(-168, 2, 162),
	[2718] = Vector3.new(-168, 2, 175),
	[2719] = Vector3.new(-168, 2, 188),
	[2720] = Vector3.new(-168, 2, 201),
	[2721] = Vector3.new(-168, 2, 214),
	[2722] = Vector3.new(-168, 2, 227),
	[2723] = Vector3.new(-168, 2, 240),
	[2724] = Vector3.new(-168, 2, 253),
	[2725] = Vector3.new(-283, 17, 380),
	[2726] = Vector3.new(314, 134, 20),
	[2727] = Vector3.new(219, 2, 150),
	[2728] = Vector3.new(123, 2, 140),
	[2729] = Vector3.new(34, 6, 336),
	[2730] = Vector3.new(31, 14, 350),
	[2731] = Vector3.new(18, 14, 360),
	[2732] = Vector3.new(87, 12, 332),
	[2733] = Vector3.new(69, 12, 335),
	[2734] = Vector3.new(59, 14, 343),
	[2735] = Vector3.new(61, 14, 357),
	[2736] = Vector3.new(50, 14, 373),
	[2737] = Vector3.new(27, 14, 397),
	[2738] = Vector3.new(5, 14, 406),
	[2739] = Vector3.new(29, 14, 374),
	[2740] = Vector3.new(82, 25, 348),
	[2741] = Vector3.new(74, 26, 367),
	[2742] = Vector3.new(63, 25, 384),
	[2743] = Vector3.new(40, 33, 426),
	[2744] = Vector3.new(3, 32, 418),
	[2745] = Vector3.new(52, 32, 458),
	[2746] = Vector3.new(68, 32, 452),
	[2747] = Vector3.new(226, 45, 481),
	[2748] = Vector3.new(206, 45, 464),
	[2749] = Vector3.new(186, 45, 445),
	[2750] = Vector3.new(152, 45, 443),
	[2751] = Vector3.new(169, 45, 461),
	[2752] = Vector3.new(190, 45, 484),
	[2753] = Vector3.new(169, 45, 503),
	[2754] = Vector3.new(148, 45, 480),
	[2755] = Vector3.new(131, 45, 462),
	[2756] = Vector3.new(140, 32, 405),
	[2757] = Vector3.new(151, 32, 417),
	[2758] = Vector3.new(129, 33, 437),
	[2759] = Vector3.new(114, 33, 426),
	[2760] = Vector3.new(96, 32, 440),
	[2761] = Vector3.new(107, 32, 457),
	[2762] = Vector3.new(95, 32, 468),
	[2763] = Vector3.new(96, 32, 488),
	[2764] = Vector3.new(121, 33, 495),
	[2765] = Vector3.new(137, 33, 512),
	[2766] = Vector3.new(119, 43, 468),
	[2767] = Vector3.new(81, 32, 447),
	[2768] = Vector3.new(76, 32, 466),
	[2769] = Vector3.new(165, 32, 521),
	[2770] = Vector3.new(176, 32, 545),
	[2771] = Vector3.new(170, 32, 573),
	[2772] = Vector3.new(166, 32, 706),
	[2773] = Vector3.new(107, 32, 701),
	[2774] = Vector3.new(19, 32, 692),
	[2775] = Vector3.new(16, 50, 627),
	[2776] = Vector3.new(14, 66, 554),
	[2777] = Vector3.new(14, 66, 535),
	[2778] = Vector3.new(14, 72, 515),
	[2779] = Vector3.new(14, 73, 484),
	[2780] = Vector3.new(8, 72, 461),
	[2781] = Vector3.new(-7, 63, 460),
	[2782] = Vector3.new(32, 72, 492),
	[2783] = Vector3.new(146, 32, 527),
	[2784] = Vector3.new(150, 32, 557),
	[2785] = Vector3.new(166, 32, 558),
	[2786] = Vector3.new(135, 32, 557),
	[2787] = Vector3.new(123, 32, 556),
	[2788] = Vector3.new(122, 32, 544),
	[2789] = Vector3.new(133, 32, 544),
	[2790] = Vector3.new(122, 33, 530),
	[2791] = Vector3.new(132, 32, 530),
	[2792] = Vector3.new(33, 22, 414),
	[2793] = Vector3.new(27, 11, 348),
	[2794] = Vector3.new(16, 11, 353),
	[2795] = Vector3.new(75, 5, 293),
	[2796] = Vector3.new(-213, 13, 341),
	[2797] = Vector3.new(-222, 17, 351),
	[2798] = Vector3.new(-233, 18, 349),
	[2799] = Vector3.new(-237, 18, 339),
	[2800] = Vector3.new(-247, 18, 341),
	[2801] = Vector3.new(-245, 18, 351),
	[2802] = Vector3.new(-233, 17, 365),
	[2803] = Vector3.new(-233, 18, 387),
	[2804] = Vector3.new(-261, 17, 326),
	[2805] = Vector3.new(-232, 4, 278),
	[2806] = Vector3.new(-233, 4, 265),
	[2807] = Vector3.new(-222, 4, 270),
	[2808] = Vector3.new(-209, 4, 267),
	[2809] = Vector3.new(-131, 5, 254),
	[2810] = Vector3.new(-131, 5, 239),
	[2811] = Vector3.new(-131, 5, 227),
	[2812] = Vector3.new(-144, 5, 253),
	[2813] = Vector3.new(-144, 5, 238),
	[2814] = Vector3.new(-157, 4, 253),
	[2815] = Vector3.new(-155, 5, 238),
	[2816] = Vector3.new(-152, 4, 219),
	[2817] = Vector3.new(-141, 5, 223),
	[2818] = Vector3.new(11, 8, 146),
	[2819] = Vector3.new(-1, 8, 146),
	[2820] = Vector3.new(-14, 8, 146),
	[2821] = Vector3.new(11, 11, 132),
	[2822] = Vector3.new(-1, 11, 132),
	[2823] = Vector3.new(-14, 11, 132),
	[2824] = Vector3.new(11, 14, 117),
	[2825] = Vector3.new(-1, 14, 117),
	[2826] = Vector3.new(-14, 14, 117),
	[2827] = Vector3.new(11, 17, 102),
	[2828] = Vector3.new(-1, 17, 102),
	[2829] = Vector3.new(-14, 17, 102),
	[2830] = Vector3.new(11, 20, 87),
	[2831] = Vector3.new(-1, 20, 87),
	[2832] = Vector3.new(-14, 20, 87),
	[2833] = Vector3.new(11, 20, 72),
	[2834] = Vector3.new(-1, 20, 72),
	[2835] = Vector3.new(-11, 20, 75),
	[2836] = Vector3.new(10, 20, 58),
	[2837] = Vector3.new(-2, 20, 57),
	[2838] = Vector3.new(-21, 20, 70),
	[2839] = Vector3.new(-15, 20, 57),
	[2840] = Vector3.new(-281, 17, 362),
	[2841] = Vector3.new(-290, 19, 351),
	[2842] = Vector3.new(-281, 19, 343),
	[2843] = Vector3.new(-261, 17, 364),
	[2844] = Vector3.new(-259, 17, 342),
	[2845] = Vector3.new(-238, 17, 356),
	[2846] = Vector3.new(-200, 6, 337),
	[2847] = Vector3.new(-47, 5, 287),
	[2848] = Vector3.new(-52, 5, 278),
	[2849] = Vector3.new(-42, 5, 278),
	[2850] = Vector3.new(-221, 14, 343),
	[2851] = Vector3.new(-225, 4, 319),
	[2852] = Vector3.new(-256, 17, 337),
	[2853] = Vector3.new(-265, 17, 343),
	[2854] = Vector3.new(55, 2, 128),
	[2855] = Vector3.new(-206, 5, 323),
	[2856] = Vector3.new(-202, 3, 328),
	[2857] = Vector3.new(-221, 15, 348),
	[2858] = Vector3.new(-216, 4, 319),
	[2859] = Vector3.new(56, 5, 218),
	[2860] = Vector3.new(104, 34, 180),
	[2861] = Vector3.new(78, 23, 149),
	[2862] = Vector3.new(256, 34, 156),
	[2863] = Vector3.new(259, 33, 184),
	[2864] = Vector3.new(282, 33, 183),
	[2865] = Vector3.new(261, 45, 252),
	[2866] = Vector3.new(261, 45, 240),
	[2867] = Vector3.new(261, 45, 227),
	[2868] = Vector3.new(261, 45, 215),
	[2869] = Vector3.new(261, 40, 202),
	[2870] = Vector3.new(278, 45, 252),
	[2871] = Vector3.new(278, 46, 240),
	[2872] = Vector3.new(278, 46, 227),
	[2873] = Vector3.new(282, 40, 204),
	[2874] = Vector3.new(292, 48, 219),
	[2875] = Vector3.new(102, 19, 173),
	[2876] = Vector3.new(102, 19, 186),
	[2877] = Vector3.new(60, 4, 218),
	[2878] = Vector3.new(288, 47, 202),
	[2879] = Vector3.new(247, 4, 107),
	[2880] = Vector3.new(247, 4, 94),
	[2881] = Vector3.new(262, 4, 94),
	[2882] = Vector3.new(262, 4, 107),
	[2883] = Vector3.new(279, 4, 133),
	[2884] = Vector3.new(291, 4, 133),
	[2885] = Vector3.new(304, 4, 133),
	[2886] = Vector3.new(345, 4, 77),
	[2887] = Vector3.new(331, 4, 66),
	[2888] = Vector3.new(345, 13, 101),
	[2889] = Vector3.new(344, 24, 131),
	[2890] = Vector3.new(289, 48, 132),
	[2891] = Vector3.new(266, 58, 131),
	[2892] = Vector3.new(268, 58, 118),
	[2893] = Vector3.new(319, 58, 133),
	[2894] = Vector3.new(286, 58, 112),
	[2895] = Vector3.new(304, 62, 105),
	[2896] = Vector3.new(273, 58, 85),
	[2897] = Vector3.new(256, 58, 77),
	[2898] = Vector3.new(256, 58, 91),
	[2899] = Vector3.new(256, 58, 115),
	[2900] = Vector3.new(256, 58, 131),
	[2901] = Vector3.new(247, 49, 103),
	[2902] = Vector3.new(-76, 20, 56),
	[2903] = Vector3.new(-95, 20, 56),
	[2904] = Vector3.new(167, 20, 51),
	[2905] = Vector3.new(205, 28, 6),
	[2906] = Vector3.new(206, 36, 32),
	[2907] = Vector3.new(209, 41, 51),
	[2908] = Vector3.new(217, 41, 49),
	[2909] = Vector3.new(216, 41, 55),
	[2910] = Vector3.new(234, 41, 55),
	[2911] = Vector3.new(217, 48, 27),
	[2912] = Vector3.new(217, 54, 9),
	[2913] = Vector3.new(217, 61, -14),
	[2914] = Vector3.new(217, 68, -37),
	[2915] = Vector3.new(217, 68, -60),
	[2916] = Vector3.new(236, 49, 27),
	[2917] = Vector3.new(237, 54, 8),
	[2918] = Vector3.new(238, 62, -16),
	[2919] = Vector3.new(239, 68, -38),
	[2920] = Vector3.new(241, 68, -63),
	[2921] = Vector3.new(217, 68, -81),
	[2922] = Vector3.new(250, 68, -36),
	[2923] = Vector3.new(251, 68, -15),
	[2924] = Vector3.new(251, 68, 14),
	[2925] = Vector3.new(251, 75, 24),
	[2926] = Vector3.new(251, 71, 35),
	[2927] = Vector3.new(256, 67, 52),
	[2928] = Vector3.new(250, 64, 62),
	[2929] = Vector3.new(262, 70, 66),
	[2930] = Vector3.new(275, 70, 66),
	[2931] = Vector3.new(289, 70, 66),
	[2932] = Vector3.new(303, 70, 66),
	[2933] = Vector3.new(317, 70, 66),
	[2934] = Vector3.new(317, 84, 80),
	[2935] = Vector3.new(303, 83, 80),
	[2936] = Vector3.new(289, 83, 80),
	[2937] = Vector3.new(275, 83, 80),
	[2938] = Vector3.new(262, 83, 80),
	[2939] = Vector3.new(275, 92, 93),
	[2940] = Vector3.new(289, 92, 93),
	[2941] = Vector3.new(303, 92, 93),
	[2942] = Vector3.new(317, 92, 93),
	[2943] = Vector3.new(317, 92, 116),
	[2944] = Vector3.new(303, 92, 116),
	[2945] = Vector3.new(289, 92, 116),
	[2946] = Vector3.new(275, 92, 116),
	[2947] = Vector3.new(262, 83, 128),
	[2948] = Vector3.new(275, 83, 128),
	[2949] = Vector3.new(289, 83, 128),
	[2950] = Vector3.new(303, 83, 128),
	[2951] = Vector3.new(317, 83, 128),
	[2952] = Vector3.new(317, 70, 142),
	[2953] = Vector3.new(303, 70, 142),
	[2954] = Vector3.new(289, 70, 142),
	[2955] = Vector3.new(275, 70, 142),
	[2956] = Vector3.new(251, 20, 61),
	[2957] = Vector3.new(252, 20, 49),
	[2958] = Vector3.new(254, 20, 37),
	[2959] = Vector3.new(258, 29, 36),
	[2960] = Vector3.new(266, 29, 37),
	[2961] = Vector3.new(266, 29, 49),
	[2962] = Vector3.new(279, 29, 49),
	[2963] = Vector3.new(279, 29, 37),
	[2964] = Vector3.new(294, 37, 49),
	[2965] = Vector3.new(294, 37, 37),
	[2966] = Vector3.new(314, 37, 49),
	[2967] = Vector3.new(314, 37, 37),
	[2968] = Vector3.new(-124, 20, 20),
	[2969] = Vector3.new(-106, 33, -23),
	[2970] = Vector3.new(-115, 33, -23),
	[2971] = Vector3.new(-122, 33, -23),
	[2972] = Vector3.new(-130, 33, -23),
	[2973] = Vector3.new(-129, 33, -34),
	[2974] = Vector3.new(-122, 33, -34),
	[2975] = Vector3.new(-115, 33, -34),
	[2976] = Vector3.new(-106, 33, -34),
	[2977] = Vector3.new(-129, 28, -13),
	[2978] = Vector3.new(-118, 26, -14),
	[2979] = Vector3.new(-112, 25, -13),
	[2980] = Vector3.new(-113, 20, -4),
	[2981] = Vector3.new(163, 20, 50),
	[2982] = Vector3.new(107, 22, -64),
	[2983] = Vector3.new(69, 19, 48),
	[2984] = Vector3.new(62, 19, 52),
	[2985] = Vector3.new(66, 19, 62),
	[2986] = Vector3.new(52, 19, 56),
	[2987] = Vector3.new(72, 19, 61),
	[2988] = Vector3.new(37, 19, 59),
	[2989] = Vector3.new(31, 19, 53),
	[2990] = Vector3.new(284, 66, -72),
	[2991] = Vector3.new(284, 88, -51),
	[2992] = Vector3.new(284, 88, -46),
	[2993] = Vector3.new(284, 6, -46),
	[2994] = Vector3.new(403, 6, -37),
	[2995] = Vector3.new(166, 67, -158),
	[2996] = Vector3.new(166, 66, -68),
	[2997] = Vector3.new(148, 66, -68),
	[2998] = Vector3.new(223, 66, -154),
	[2999] = Vector3.new(234, 66, -154),
	[3000] = Vector3.new(247, 66, -154),
	[3001] = Vector3.new(260, 66, -154),
	[3002] = Vector3.new(273, 66, -154),
	[3003] = Vector3.new(286, 66, -154),
	[3004] = Vector3.new(299, 66, -154),
	[3005] = Vector3.new(312, 66, -154),
	[3006] = Vector3.new(325, 66, -154),
	[3007] = Vector3.new(338, 66, -154),
	[3008] = Vector3.new(310, 66, -142),
	[3009] = Vector3.new(326, 66, -142),
	[3010] = Vector3.new(342, 66, -142),
	[3011] = Vector3.new(296, 66, -133),
	[3012] = Vector3.new(296, 66, -120),
	[3013] = Vector3.new(296, 66, -107),
	[3014] = Vector3.new(296, 66, -94),
	[3015] = Vector3.new(296, 66, -81),
	[3016] = Vector3.new(296, 66, -72),
	[3017] = Vector3.new(272, 66, -72),
	[3018] = Vector3.new(272, 66, -62),
	[3019] = Vector3.new(279, 66, -62),
	[3020] = Vector3.new(302, 66, -35),
	[3021] = Vector3.new(283, 66, -35),
	[3022] = Vector3.new(261, 66, -36),
	[3023] = Vector3.new(261, 66, -53),
	[3024] = Vector3.new(302, 66, -62),
	[3025] = Vector3.new(293, 82, -45),
	[3026] = Vector3.new(270, 82, -45),
	[3027] = Vector3.new(342, 66, -126),
	[3028] = Vector3.new(342, 66, -112),
	[3029] = Vector3.new(359, 66, -126),
	[3030] = Vector3.new(359, 66, -112),
	[3031] = Vector3.new(374, 66, -106),
	[3032] = Vector3.new(374, 66, -84),
	[3033] = Vector3.new(395, 66, -71),
	[3034] = Vector3.new(418, 66, -74),
	[3035] = Vector3.new(431, 70, -81),
	[3036] = Vector3.new(310, 74, -120),
	[3037] = Vector3.new(326, 74, -120),
	[3038] = Vector3.new(326, 79, -104),
	[3039] = Vector3.new(310, 79, -104),
	[3040] = Vector3.new(310, 84, -90),
	[3041] = Vector3.new(326, 84, -90),
	[3042] = Vector3.new(326, 89, -75),
	[3043] = Vector3.new(310, 89, -75),
	[3044] = Vector3.new(310, 94, -60),
	[3045] = Vector3.new(326, 94, -60),
	[3046] = Vector3.new(326, 99, -45),
	[3047] = Vector3.new(310, 99, -45),
	[3048] = Vector3.new(310, 103, -28),
	[3049] = Vector3.new(326, 103, -28),
	[3050] = Vector3.new(336, 91, -76),
	[3051] = Vector3.new(336, 91, -90),
	[3052] = Vector3.new(349, 92, -84),
	[3053] = Vector3.new(364, 91, -76),
	[3054] = Vector3.new(363, 92, -90),
	[3055] = Vector3.new(349, 91, -98),
	[3056] = Vector3.new(326, 103, -18),
	[3057] = Vector3.new(310, 103, -18),
	[3058] = Vector3.new(310, 103, -5),
	[3059] = Vector3.new(326, 103, -5),
	[3060] = Vector3.new(287, 103, -25),
	[3061] = Vector3.new(287, 103, -14),
	[3062] = Vector3.new(287, 103, -2),
	[3063] = Vector3.new(275, 103, 0),
	[3064] = Vector3.new(263, 103, 0),
	[3065] = Vector3.new(285, 103, 12),
	[3066] = Vector3.new(275, 103, 12),
	[3067] = Vector3.new(263, 103, 12),
	[3068] = Vector3.new(284, 103, 26),
	[3069] = Vector3.new(275, 103, 26),
	[3070] = Vector3.new(263, 103, 26),
	[3071] = Vector3.new(275, 109, -10),
	[3072] = Vector3.new(275, 110, -30),
	[3073] = Vector3.new(264, 110, -30),
	[3074] = Vector3.new(265, 109, -11),
	[3075] = Vector3.new(264, 110, -21),
	[3076] = Vector3.new(314, 133, 4),
	[3077] = Vector3.new(314, 135, 31),
	[3078] = Vector3.new(296, 122, 12),
	[3079] = Vector3.new(296, 122, 39),
	[3080] = Vector3.new(329, 69, -184),
	[3081] = Vector3.new(329, 72, -199),
	[3082] = Vector3.new(365, 93, -215),
	[3083] = Vector3.new(370, 85, -240),
	[3084] = Vector3.new(372, 88, -250),
	[3085] = Vector3.new(374, 88, -269),
	[3086] = Vector3.new(392, 88, -271),
	[3087] = Vector3.new(411, 88, -273),
	[3088] = Vector3.new(430, 88, -275),
	[3089] = Vector3.new(447, 88, -276),
	[3090] = Vector3.new(394, 88, -259),
	[3091] = Vector3.new(413, 88, -259),
	[3092] = Vector3.new(436, 88, -259),
	[3093] = Vector3.new(478, 88, -253),
	[3094] = Vector3.new(487, 88, -240),
	[3095] = Vector3.new(443, 101, -288),
	[3096] = Vector3.new(421, 101, -286),
	[3097] = Vector3.new(400, 101, -284),
	[3098] = Vector3.new(387, 101, -283),
	[3099] = Vector3.new(402, 101, -302),
	[3100] = Vector3.new(384, 101, -323),
	[3101] = Vector3.new(404, 117, -316),
	[3102] = Vector3.new(389, 116, -331),
	[3103] = Vector3.new(384, 115, -340),
	[3104] = Vector3.new(401, 116, -358),
	[3105] = Vector3.new(417, 117, -374),
	[3106] = Vector3.new(432, 117, -389),
	[3107] = Vector3.new(448, 117, -405),
	[3108] = Vector3.new(455, 123, -413),
	[3109] = Vector3.new(461, 130, -408),
	[3110] = Vector3.new(462, 130, -381),
	[3111] = Vector3.new(402, 130, -334),
	[3112] = Vector3.new(417, 130, -353),
	[3113] = Vector3.new(432, 130, -372),
	[3114] = Vector3.new(447, 130, -391),
	[3115] = Vector3.new(417, 130, -323),
	[3116] = Vector3.new(423, 131, -333),
	[3117] = Vector3.new(431, 130, -314),
	[3118] = Vector3.new(485, 130, -406),
	[3119] = Vector3.new(457, 130, -356),
	[3120] = Vector3.new(445, 133, -303),
	[3121] = Vector3.new(444, 130, -338),
	[3122] = Vector3.new(447, 130, -332),
	[3123] = Vector3.new(460, 137, -320),
	[3124] = Vector3.new(461, 137, -313),
	[3125] = Vector3.new(494, 138, -345),
	[3126] = Vector3.new(504, 138, -324),
	[3127] = Vector3.new(496, 138, -365),
	[3128] = Vector3.new(523, 138, -316),
	[3129] = Vector3.new(554, 142, -363),
	[3130] = Vector3.new(535, 138, -384),
	[3131] = Vector3.new(464, 130, -295),
	[3132] = Vector3.new(475, 130, -289),
	[3133] = Vector3.new(514, 130, -276),
	[3134] = Vector3.new(562, 130, -300),
	[3135] = Vector3.new(609, 130, -324),
	[3136] = Vector3.new(613, 123, -332),
	[3137] = Vector3.new(609, 112, -340),
	[3138] = Vector3.new(600, 104, -352),
	[3139] = Vector3.new(599, 104, -362),
	[3140] = Vector3.new(617, 104, -372),
	[3141] = Vector3.new(603, 104, -382),
	[3142] = Vector3.new(-304, 66, -65),
	[3143] = Vector3.new(-396, 66, -107),
	[3144] = Vector3.new(-402, 66, -96),
	[3145] = Vector3.new(-447, 68, -103),
	[3146] = Vector3.new(-422, 68, -91),
	[3147] = Vector3.new(-405, 79, -110),
	[3148] = Vector3.new(-411, 79, -110),
	[3149] = Vector3.new(-424, 79, -110),
	[3150] = Vector3.new(-437, 79, -110),
	[3151] = Vector3.new(-416, 79, -102),
	[3152] = Vector3.new(-407, 88, -206),
	[3153] = Vector3.new(-418, 88, -206),
	[3154] = Vector3.new(-407, 88, -219),
	[3155] = Vector3.new(-418, 88, -219),
	[3156] = Vector3.new(-428, 89, -225),
	[3157] = Vector3.new(-417, 89, -233),
	[3158] = Vector3.new(-415, 89, -246),
	[3159] = Vector3.new(-423, 96, -247),
	[3160] = Vector3.new(-424, 96, -235),
	[3161] = Vector3.new(-431, 96, -236),
	[3162] = Vector3.new(-433, 96, -245),
	[3163] = Vector3.new(-441, 103, -233),
	[3164] = Vector3.new(-436, 103, -206),
	[3165] = Vector3.new(-432, 110, -196),
	[3166] = Vector3.new(-406, 110, -196),
	[3167] = Vector3.new(-194, 87, -224),
	[3168] = Vector3.new(-141, 110, -224),
	[3169] = Vector3.new(-116, 118, -224),
	[3170] = Vector3.new(-117, 118, -186),
	[3171] = Vector3.new(-117, 118, -169),
	[3172] = Vector3.new(-95, 118, -166),
	[3173] = Vector3.new(-87, 118, -147),
	[3174] = Vector3.new(-87, 118, -95),
	[3175] = Vector3.new(-79, 118, -86),
	[3176] = Vector3.new(-103, 119, -81),
	[3177] = Vector3.new(17, 148, -83),
	[3178] = Vector3.new(84, 176, -81),
	[3179] = Vector3.new(99, 177, -71),
	[3180] = Vector3.new(45, 161, -71),
	[3181] = Vector3.new(17, 148, -71),
	[3182] = Vector3.new(-34, 125, -71),
	[3183] = Vector3.new(17, 148, -60),
	[3184] = Vector3.new(17, 88, -60),
	[3185] = Vector3.new(-88, 118, -125),
	[3186] = Vector3.new(-97, 127, -103),
	[3187] = Vector3.new(-97, 127, -122),
	[3188] = Vector3.new(-105, 128, -114),
	[3189] = Vector3.new(-118, 127, -114),
	[3190] = Vector3.new(-113, 119, -81),
	[3191] = Vector3.new(-113, 119, -71),
	[3192] = Vector3.new(-103, 119, -71),
	[3193] = Vector3.new(-454, 66, -8),
	[3194] = Vector3.new(-454, 66, 6),
	[3195] = Vector3.new(-365, 68, -66),
	[3196] = Vector3.new(-360, 68, -55),
	[3197] = Vector3.new(-358, 68, 55),
	[3198] = Vector3.new(-358, 68, 73),
	[3199] = Vector3.new(-378, 68, 70),
	[3200] = Vector3.new(-414, 63, 81),
	[3201] = Vector3.new(-327, 68, -70),
	[3202] = Vector3.new(-351, 68, -69),
	[3203] = Vector3.new(-317, 68, -65),
	[3204] = Vector3.new(-328, 54, -26),
	[3205] = Vector3.new(-328, 36, 21),
	[3206] = Vector3.new(-328, 20, 77),
	[3207] = Vector3.new(-350, 54, -26),
	[3208] = Vector3.new(-350, 36, 21),
	[3209] = Vector3.new(-350, 20, 77),
	[3210] = Vector3.new(-445, 42, 111),
	[3211] = Vector3.new(-392, 20, 111),
	[3212] = Vector3.new(-392, 20, 97),
	[3213] = Vector3.new(-419, 25, 103),
	[3214] = Vector3.new(-420, 23, 154),
	[3215] = Vector3.new(-420, 25, 140),
	[3216] = Vector3.new(-435, 41, 131),
	[3217] = Vector3.new(-436, 37, 157),
	[3218] = Vector3.new(-460, 41, 132),
	[3219] = Vector3.new(-472, 47, 130),
	[3220] = Vector3.new(-474, 60, 112),
	[3221] = Vector3.new(-449, 41, 143),
	[3222] = Vector3.new(-477, 48, 143),
	[3223] = Vector3.new(-446, 37, 160),
	[3224] = Vector3.new(-462, 37, 158),
	[3225] = Vector3.new(-483, 37, 162),
	[3226] = Vector3.new(-446, 30, 172),
	[3227] = Vector3.new(-464, 30, 168),
	[3228] = Vector3.new(-491, 30, 172),
	[3229] = Vector3.new(-456, 30, 165),
	[3230] = Vector3.new(-429, 30, 95),
	[3231] = Vector3.new(-439, 37, 91),
	[3232] = Vector3.new(-450, 37, 86),
	[3233] = Vector3.new(-464, 37, 86),
	[3234] = Vector3.new(-483, 37, 83),
	[3235] = Vector3.new(-426, 30, 85),
	[3236] = Vector3.new(-414, 26, 90),
	[3237] = Vector3.new(-407, 26, 126),
	[3238] = Vector3.new(-438, 30, 79),
	[3239] = Vector3.new(-458, 30, 81),
	[3240] = Vector3.new(-468, 30, 81),
	[3241] = Vector3.new(-263, 18, 159),
	[3242] = Vector3.new(-263, 18, 174),
	[3243] = Vector3.new(-278, 18, 174),
	[3244] = Vector3.new(-263, 18, 189),
	[3245] = Vector3.new(-278, 18, 189),
	[3246] = Vector3.new(-263, 18, 204),
	[3247] = Vector3.new(-278, 18, 204),
	[3248] = Vector3.new(-263, 18, 219),
	[3249] = Vector3.new(-278, 18, 219),
	[3250] = Vector3.new(-263, 18, 234),
	[3251] = Vector3.new(-278, 18, 234),
	[3252] = Vector3.new(-285, 18, 189),
	[3253] = Vector3.new(-285, 18, 204),
	[3254] = Vector3.new(-285, 18, 221),
	[3255] = Vector3.new(-268, 18, 247),
	[3256] = Vector3.new(-262, 18, 245),
	[3257] = Vector3.new(-268, 27, 262),
	[3258] = Vector3.new(-249, 27, 270),
	[3259] = Vector3.new(-251, 27, 253),
	[3260] = Vector3.new(-282, 20, 245),
	[3261] = Vector3.new(-263, 30, 134),
	[3262] = Vector3.new(-263, 50, 88),
	[3263] = Vector3.new(-238, 34, 77),
	[3264] = Vector3.new(-206, 34, 77),
	[3265] = Vector3.new(-194, 29, 63),
	[3266] = Vector3.new(-269, 51, 70),
	[3267] = Vector3.new(-275, 51, 58),
	[3268] = Vector3.new(-293, 51, 52),
	[3269] = Vector3.new(-312, 51, 52),
	[3270] = Vector3.new(-312, 69, 36),
	[3271] = Vector3.new(-315, 68, 5),
	[3272] = Vector3.new(-308, 68, 5),
	[3273] = Vector3.new(-280, 74, 0),
	[3274] = Vector3.new(-268, 74, 0),
	[3275] = Vector3.new(-251, 55, -1),
	[3276] = Vector3.new(-228, 55, -1),
	[3277] = Vector3.new(-260, 45, -52),
	[3278] = Vector3.new(-260, 45, -23),
	[3279] = Vector3.new(-260, 45, 3),
	[3280] = Vector3.new(-259, 45, 23),
	[3281] = Vector3.new(-267, 51, 81),
	[3282] = Vector3.new(-276, 51, 74),
	[3283] = Vector3.new(-287, 51, 73),
	[3284] = Vector3.new(-298, 51, 80),
	[3285] = Vector3.new(-311, 51, 80),
	[3286] = Vector3.new(-306, 68, -13),
	[3287] = Vector3.new(-298, 74, 4),
	[3288] = Vector3.new(-285, 74, 22),
	[3289] = Vector3.new(-317, 68, -26),
	[3290] = Vector3.new(-339, 44, 271),
	[3291] = Vector3.new(-321, 44, 271),
	[3292] = Vector3.new(-339, 66, 253),
	[3293] = Vector3.new(-397, 28, 128),
	[3294] = Vector3.new(-353, 73, 222),
	[3295] = Vector3.new(-353, 73, 213),
	[3296] = Vector3.new(-353, 73, 204),
	[3297] = Vector3.new(-184, 28, 53),
	[3298] = Vector3.new(-229, 35, 50),
	[3299] = Vector3.new(-227, 68, -54),
	[3300] = Vector3.new(-318, 51, 45),
	[3301] = Vector3.new(-307, 51, 44),
	[3302] = Vector3.new(-304, 52, 52),
	[3303] = Vector3.new(-340, 46, 256),
	[3304] = Vector3.new(-331, 46, 259),
	[3305] = Vector3.new(-350, 46, 259),
	[3306] = Vector3.new(-467, 47, 125),
	[3307] = Vector3.new(-471, 47, 125),
	[3308] = Vector3.new(-483, 47, 125),
	[3309] = Vector3.new(-483, 47, 130),
	[3310] = Vector3.new(-477, 47, 133),
	[3311] = Vector3.new(-468, 47, 134),
	[3312] = Vector3.new(-471, 116, -71),
	[3313] = Vector3.new(-456, 116, -71),
	[3314] = Vector3.new(-441, 116, -71),
	[3315] = Vector3.new(-426, 116, -71),
	[3316] = Vector3.new(-411, 116, -71),
	[3317] = Vector3.new(-396, 116, -71),
	[3320] = Vector3.new(-471, 116, -56),
	[3321] = Vector3.new(-456, 116, -56),
	[3322] = Vector3.new(-441, 116, -56),
	[3323] = Vector3.new(-426, 116, -56),
	[3324] = Vector3.new(-411, 116, -56),
	[3325] = Vector3.new(-396, 116, -56),
	[3326] = Vector3.new(-381, 116, -56),
	[3328] = Vector3.new(-471, 116, -41),
	[3329] = Vector3.new(-456, 116, -41),
	[3330] = Vector3.new(-441, 116, -41),
	[3331] = Vector3.new(-426, 116, -41),
	[3332] = Vector3.new(-411, 116, -41),
	[3333] = Vector3.new(-396, 116, -41),
	[3334] = Vector3.new(-381, 116, -41),
	[3335] = Vector3.new(-366, 116, -41),
	[3336] = Vector3.new(-471, 116, -26),
	[3337] = Vector3.new(-456, 116, -26),
	[3338] = Vector3.new(-441, 116, -26),
	[3339] = Vector3.new(-426, 116, -26),
	[3340] = Vector3.new(-411, 116, -26),
	[3341] = Vector3.new(-396, 116, -26),
	[3342] = Vector3.new(-381, 116, -26),
	[3343] = Vector3.new(-366, 116, -26),
	[3344] = Vector3.new(-471, 116, -11),
	[3345] = Vector3.new(-456, 116, -11),
	[3346] = Vector3.new(-441, 116, -11),
	[3347] = Vector3.new(-426, 116, -11),
	[3348] = Vector3.new(-411, 116, -11),
	[3349] = Vector3.new(-396, 116, -11),
	[3350] = Vector3.new(-381, 116, -11),
	[3351] = Vector3.new(-366, 116, -11),
	[3352] = Vector3.new(-471, 116, 4),
	[3353] = Vector3.new(-456, 116, 4),
	[3354] = Vector3.new(-441, 116, 4),
	[3355] = Vector3.new(-426, 116, 4),
	[3356] = Vector3.new(-411, 116, 4),
	[3357] = Vector3.new(-396, 116, 4),
	[3358] = Vector3.new(-381, 116, 4),
	[3359] = Vector3.new(-366, 116, 4),
	[3360] = Vector3.new(-471, 116, 19),
	[3361] = Vector3.new(-456, 116, 19),
	[3362] = Vector3.new(-441, 116, 19),
	[3363] = Vector3.new(-426, 116, 19),
	[3364] = Vector3.new(-411, 116, 19),
	[3365] = Vector3.new(-396, 116, 19),
	[3366] = Vector3.new(-381, 116, 19),
	[3367] = Vector3.new(-366, 116, 19),
	[3368] = Vector3.new(-471, 116, 34),
	[3370] = Vector3.new(-441, 116, 34),
	[3371] = Vector3.new(-426, 116, 34),
	[3372] = Vector3.new(-411, 116, 34),
	[3373] = Vector3.new(-396, 116, 34),
	[3374] = Vector3.new(-381, 116, 34),
	[3375] = Vector3.new(-366, 116, 34),
	[3376] = Vector3.new(-471, 116, 49),
	[3377] = Vector3.new(-456, 116, 49),
	[3378] = Vector3.new(-441, 116, 49),
	[3379] = Vector3.new(-426, 116, 49),
	[3380] = Vector3.new(-411, 116, 49),
	[3381] = Vector3.new(-396, 116, 49),
	[3382] = Vector3.new(-381, 116, 49),
	[3383] = Vector3.new(-366, 116, 49),
	[3384] = Vector3.new(-471, 116, 64),
	[3385] = Vector3.new(-456, 116, 64),
	[3386] = Vector3.new(-441, 116, 64),
	[3387] = Vector3.new(-426, 116, 64),
	[3388] = Vector3.new(-411, 116, 64),
	[3389] = Vector3.new(-396, 116, 64),
	[3390] = Vector3.new(-381, 116, 64),
	[3392] = Vector3.new(-463, 116, 40),
	[3393] = Vector3.new(-451, 116, 28),
	[3394] = Vector3.new(-457, 116, 33),
	[3395] = Vector3.new(16, 176, -88),
	[3396] = Vector3.new(-17, 176, -179),
	[3397] = Vector3.new(-39, 177, -189),
	[3398] = Vector3.new(-4, 176, -189),
	[3399] = Vector3.new(-51, 184, -210),
	[3400] = Vector3.new(-29, 184, -210),
	[3401] = Vector3.new(-2, 184, -210),
	[3402] = Vector3.new(-2, 184, -224),
	[3403] = Vector3.new(-34, 184, -227),
	[3404] = Vector3.new(-11, 184, -238),
	[3405] = Vector3.new(-39, 194, -241),
	[3406] = Vector3.new(-38, 206, -250),
	[3407] = Vector3.new(-130, 232, -250),
	[3408] = Vector3.new(-340, 134, -250),
	[3409] = Vector3.new(-340, 132, -265),
	[3410] = Vector3.new(-340, 132, -292),
	[3411] = Vector3.new(-340, 132, -301),
	[3412] = Vector3.new(-340, 132, -338),
	[3413] = Vector3.new(-340, 132, -349),
	[3414] = Vector3.new(-340, 132, -380),
	[3415] = Vector3.new(-20, 176, -188),
	[3416] = Vector3.new(-25, 176, -198),
	[3417] = Vector3.new(10, 179, -232),
	[3418] = Vector3.new(10, 179, -208),
	[3419] = Vector3.new(142, 182, -219),
	[3420] = Vector3.new(125, 182, -232),
	[3421] = Vector3.new(201, 162, -199),
	[3422] = Vector3.new(132, 170, -179),
	[3423] = Vector3.new(132, 170, -187),
	[3424] = Vector3.new(144, 169, -182),
	[3425] = Vector3.new(153, 160, -185),
	[3426] = Vector3.new(163, 160, -154),
	[3427] = Vector3.new(200, 160, -162),
	[3428] = Vector3.new(225, 160, -196),
	[3429] = Vector3.new(147, 160, -162),
	[3430] = Vector3.new(49, 229, -408),
	[3431] = Vector3.new(44, 232, -418),
	[3432] = Vector3.new(23, 229, -409),
	[3433] = Vector3.new(21, 232, -418),
	[3434] = Vector3.new(94, 229, -424),
	[3435] = Vector3.new(140, 229, -455),
	[3436] = Vector3.new(152, 231, -450),
	[3437] = Vector3.new(163, 231, -444),
	[3438] = Vector3.new(173, 241, -429),
	[3439] = Vector3.new(182, 241, -422),
	[3440] = Vector3.new(187, 248, -398),
	[3441] = Vector3.new(187, 248, -387),
	[3442] = Vector3.new(186, 256, -368),
	[3443] = Vector3.new(185, 256, -354),
	[3444] = Vector3.new(184, 263, -340),
	[3445] = Vector3.new(179, 263, -329),
	[3446] = Vector3.new(172, 273, -318),
	[3447] = Vector3.new(163, 273, -309),
	[3448] = Vector3.new(154, 279, -295),
	[3449] = Vector3.new(144, 279, -289),
	[3450] = Vector3.new(131, 285, -277),
	[3451] = Vector3.new(119, 285, -278),
	[3452] = Vector3.new(90, 310, -284),
	[3453] = Vector3.new(34, 304, -298),
	[3454] = Vector3.new(-18, 310, -283),
	[3455] = Vector3.new(-17, 313, -270),
	[3456] = Vector3.new(34, 304, -325),
	[3457] = Vector3.new(35, 199, -330),
	[3458] = Vector3.new(21, 192, -300),
	[3459] = Vector3.new(11, 195, -301),
	[3460] = Vector3.new(-46, 195, -303),
	[3461] = Vector3.new(-86, 183, -323),
	[3462] = Vector3.new(-92, 183, -296),
	[3463] = Vector3.new(-60, 183, -305),
	[3464] = Vector3.new(33, 236, -512),
	[3465] = Vector3.new(-494, 52, 410),
	[3466] = Vector3.new(-300, 17, 343),
	[3467] = Vector3.new(-324, 33, 349),
	[3468] = Vector3.new(-413, 50, 412),
	[3469] = Vector3.new(-434, 50, 407),
	[3470] = Vector3.new(-380, 72, 458),
	[3471] = Vector3.new(-381, 72, 446),
	[3472] = Vector3.new(-406, 50, 387),
	[3473] = Vector3.new(-320, 95, 471),
	[3474] = Vector3.new(-320, 95, 481),
	[3475] = Vector3.new(-320, 95, 491),
	[3476] = Vector3.new(-320, 95, 501),
	[3477] = Vector3.new(-320, 95, 511),
	[3478] = Vector3.new(-328, 95, 471),
	[3479] = Vector3.new(-328, 95, 481),
	[3480] = Vector3.new(-328, 95, 491),
	[3481] = Vector3.new(-328, 95, 501),
	[3482] = Vector3.new(-328, 95, 511),
	[3483] = Vector3.new(-328, 95, 521),
	[3484] = Vector3.new(-336, 95, 471),
	[3485] = Vector3.new(-336, 95, 481),
	[3486] = Vector3.new(-336, 95, 491),
	[3487] = Vector3.new(-336, 95, 501),
	[3488] = Vector3.new(-336, 95, 511),
	[3489] = Vector3.new(-336, 95, 521),
	[3490] = Vector3.new(-344, 95, 471),
	[3491] = Vector3.new(-344, 95, 481),
	[3492] = Vector3.new(-344, 95, 491),
	[3493] = Vector3.new(-344, 95, 501),
	[3494] = Vector3.new(-344, 95, 511),
	[3495] = Vector3.new(-344, 95, 521),
	[3496] = Vector3.new(-352, 95, 471),
	[3497] = Vector3.new(-352, 95, 481),
	[3498] = Vector3.new(-352, 95, 491),
	[3499] = Vector3.new(-352, 95, 501),
	[3500] = Vector3.new(-352, 95, 511),
	[3501] = Vector3.new(-352, 95, 521),
	[3502] = Vector3.new(-360, 95, 471),
	[3503] = Vector3.new(-360, 95, 481),
	[3504] = Vector3.new(-360, 95, 491),
	[3505] = Vector3.new(-360, 95, 501),
	[3506] = Vector3.new(-360, 95, 511),
	[3507] = Vector3.new(-360, 95, 521),
	[3508] = Vector3.new(-368, 95, 471),
	[3509] = Vector3.new(-368, 95, 481),
	[3510] = Vector3.new(-368, 95, 491),
	[3511] = Vector3.new(-368, 95, 501),
	[3512] = Vector3.new(-368, 95, 511),
	[3513] = Vector3.new(-376, 95, 471),
	[3514] = Vector3.new(-376, 95, 481),
	[3515] = Vector3.new(-376, 95, 491),
	[3516] = Vector3.new(-376, 95, 501),
	[3517] = Vector3.new(-376, 95, 511),
	[3518] = Vector3.new(-384, 95, 471),
	[3519] = Vector3.new(-384, 95, 481),
	[3520] = Vector3.new(-384, 95, 491),
	[3521] = Vector3.new(-384, 95, 501),
	[3522] = Vector3.new(-392, 95, 471),
	[3523] = Vector3.new(-392, 95, 481),
	[3524] = Vector3.new(-392, 95, 491),
	[3525] = Vector3.new(-392, 95, 501),
	[3526] = Vector3.new(-400, 95, 471),
	[3527] = Vector3.new(-400, 95, 481),
	[3528] = Vector3.new(-400, 95, 491),
	[3529] = Vector3.new(-400, 95, 501),
	[3530] = Vector3.new(-408, 95, 471),
	[3531] = Vector3.new(-408, 95, 481),
	[3532] = Vector3.new(-408, 95, 491),
	[3533] = Vector3.new(-416, 95, 471),
	[3534] = Vector3.new(-416, 95, 481),
	[3535] = Vector3.new(-416, 95, 491),
	[3536] = Vector3.new(-424, 95, 471),
	[3537] = Vector3.new(-424, 95, 481),
	[3538] = Vector3.new(-432, 95, 471),
	[3539] = Vector3.new(-432, 95, 481),
	[3540] = Vector3.new(-344, 95, 528),
	[3541] = Vector3.new(-433, 109, 604),
	[3542] = Vector3.new(-433, 109, 594),
	[3543] = Vector3.new(-433, 109, 584),
	[3544] = Vector3.new(-433, 109, 574),
	[3545] = Vector3.new(-433, 109, 564),
	[3546] = Vector3.new(-433, 109, 554),
	[3547] = Vector3.new(-433, 109, 544),
	[3548] = Vector3.new(-433, 109, 534),
	[3549] = Vector3.new(-433, 109, 524),
	[3550] = Vector3.new(-433, 109, 514),
	[3551] = Vector3.new(-433, 109, 504),
	[3552] = Vector3.new(-433, 109, 494),
	[3553] = Vector3.new(-423, 109, 604),
	[3554] = Vector3.new(-423, 109, 594),
	[3555] = Vector3.new(-423, 109, 584),
	[3556] = Vector3.new(-423, 109, 574),
	[3557] = Vector3.new(-423, 109, 564),
	[3558] = Vector3.new(-423, 109, 554),
	[3559] = Vector3.new(-423, 109, 544),
	[3560] = Vector3.new(-423, 109, 534),
	[3561] = Vector3.new(-423, 109, 524),
	[3562] = Vector3.new(-423, 109, 514),
	[3563] = Vector3.new(-423, 109, 504),
	[3564] = Vector3.new(-413, 109, 594),
	[3565] = Vector3.new(-413, 109, 584),
	[3566] = Vector3.new(-413, 109, 574),
	[3568] = Vector3.new(-413, 109, 554),
	[3569] = Vector3.new(-413, 109, 544),
	[3570] = Vector3.new(-413, 109, 534),
	[3571] = Vector3.new(-413, 109, 524),
	[3572] = Vector3.new(-413, 109, 514),
	[3573] = Vector3.new(-403, 109, 584),
	[3574] = Vector3.new(-403, 109, 574),
	[3576] = Vector3.new(-403, 109, 554),
	[3577] = Vector3.new(-403, 109, 544),
	[3578] = Vector3.new(-403, 109, 534),
	[3579] = Vector3.new(-403, 109, 524),
	[3580] = Vector3.new(-403, 109, 514),
	[3581] = Vector3.new(-393, 109, 574),
	[3583] = Vector3.new(-393, 109, 554),
	[3584] = Vector3.new(-393, 109, 544),
	[3585] = Vector3.new(-393, 109, 534),
	[3586] = Vector3.new(-393, 109, 524),
	[3587] = Vector3.new(-393, 109, 514),
	[3588] = Vector3.new(-383, 109, 564),
	[3589] = Vector3.new(-383, 109, 554),
	[3590] = Vector3.new(-383, 109, 544),
	[3591] = Vector3.new(-383, 109, 534),
	[3592] = Vector3.new(-383, 109, 524),
	[3593] = Vector3.new(-373, 109, 554),
	[3594] = Vector3.new(-373, 109, 544),
	[3595] = Vector3.new(-373, 109, 534),
	[3596] = Vector3.new(-373, 109, 524),
	[3597] = Vector3.new(-363, 109, 544),
	[3598] = Vector3.new(-363, 109, 534),
	[3599] = Vector3.new(-353, 109, 534),
	[3600] = Vector3.new(-413, 109, 504),
	[3601] = Vector3.new(-184, 72, 509),
	[3602] = Vector3.new(-138, 72, 499),
	[3603] = Vector3.new(-178, 73, 533),
	[3604] = Vector3.new(-368, 81, 459),
	[3605] = Vector3.new(-368, 81, 449),
	[3606] = Vector3.new(-483, 142, 411),
	[3607] = Vector3.new(-543, 123, 462),
	[3608] = Vector3.new(-534, 123, 462),
	[3609] = Vector3.new(-525, 123, 462),
	[3610] = Vector3.new(-516, 123, 462),
	[3611] = Vector3.new(-507, 123, 462),
	[3612] = Vector3.new(-498, 123, 462),
	[3613] = Vector3.new(-489, 123, 462),
	[3614] = Vector3.new(-480, 123, 462),
	[3615] = Vector3.new(-471, 123, 462),
	[3616] = Vector3.new(-462, 123, 462),
	[3617] = Vector3.new(-453, 123, 462),
	[3618] = Vector3.new(-444, 123, 462),
	[3619] = Vector3.new(-204, 17, 370),
	[3620] = Vector3.new(-315, 82, 415),
	[3621] = Vector3.new(-285, 79, 416),
	[3622] = Vector3.new(-370, 88, 436),
	[3623] = Vector3.new(-352, 89, 431),
	[3624] = Vector3.new(-334, 89, 423),
	[3625] = Vector3.new(-335, 88, 406),
	[3626] = Vector3.new(-350, 88, 411),
	[3627] = Vector3.new(-371, 87, 420),
	[3628] = Vector3.new(-378, 81, 410),
	[3629] = Vector3.new(-387, 81, 395),
	[3630] = Vector3.new(-393, 81, 374),
	[3631] = Vector3.new(-398, 92, 361),
	[3632] = Vector3.new(-410, 101, 349),
	[3633] = Vector3.new(-394, 91, 348),
	[3634] = Vector3.new(-394, 90, 308),
	[3635] = Vector3.new(-353, 46, 350),
	[3636] = Vector3.new(-458, 122, 347),
	[3637] = Vector3.new(131, 65, 281),
	[3638] = Vector3.new(142, 65, 270),
	[3639] = Vector3.new(114, 65, 296),
	[3640] = Vector3.new(152, 65, 259),
	[3641] = Vector3.new(121, 65, 259),
	[3642] = Vector3.new(127, 65, 311),
	[3643] = Vector3.new(146, 65, 297),
	[3644] = Vector3.new(129, 65, 335),
	[3645] = Vector3.new(173, 66, 309),
	[3646] = Vector3.new(175, 65, 329),
	[3647] = Vector3.new(157, 65, 345),
	[3648] = Vector3.new(165, 71, 353),
	[3649] = Vector3.new(182, 71, 338),
	[3650] = Vector3.new(192, 71, 351),
	[3651] = Vector3.new(177, 71, 364),
	[3652] = Vector3.new(197, 77, 357),
	[3653] = Vector3.new(183, 77, 370),
	[3654] = Vector3.new(204, 77, 391),
	[3655] = Vector3.new(216, 77, 381),
	[3656] = Vector3.new(221, 84, 387),
	[3657] = Vector3.new(209, 84, 397),
	[3658] = Vector3.new(236, 84, 407),
	[3659] = Vector3.new(228, 84, 414),
	[3660] = Vector3.new(242, 89, 414),
	[3661] = Vector3.new(234, 89, 420),
	[3662] = Vector3.new(252, 91, 435),
	[3663] = Vector3.new(158, 65, 327),
	[3664] = Vector3.new(276, 25251, -715),
	[3665] = Vector3.new(284, 25253, -723),
	[3666] = Vector3.new(277, 25255, -730),
	[3667] = Vector3.new(271, 25257, -725),
	[3668] = Vector3.new(263, 25255, -730),
	[3669] = Vector3.new(256, 25253, -723),
	[3670] = Vector3.new(264, 25251, -714),
	[3671] = Vector3.new(271, 25283, -837),
	[3672] = Vector3.new(271, 25292, -844),
	[3673] = Vector3.new(258, 25285, -846),
	[3674] = Vector3.new(263, 25292, -848),
	[3675] = Vector3.new(285, 25285, -846),
	[3676] = Vector3.new(280, 25292, -848),
	[3677] = Vector3.new(286, 25290, -866),
	[3678] = Vector3.new(258, 25290, -866),
	[3679] = Vector3.new(271, 25292, -866),
}
end __DARKLUA_BUNDLE_MODULES.a5=function()local v=__DARKLUA_BUNDLE_MODULES.cache.a5 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.a5=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const BuildNearestIndex = __DARKLUA_BUNDLE_MODULES.a4()

const Waypoints= __DARKLUA_BUNDLE_MODULES.a5()
local nearest_index

const filter= {
	workspace.Map,
	workspace.Gates,
	workspace:FindFirstChild"Leaderboards",
}

for _, v in workspace.Decorations:GetDescendants() do
	if v:IsA"Model"then
		table.insert(filter, v)
	end
end

const params = RaycastParams.new()
params.FilterDescendantsInstances = filter
params.FilterType = Enum.RaycastFilterType.Include

const START_LIMIT = 100
const START_LIMIT_SQ = START_LIMIT * START_LIMIT

const function FindNodes(
	start,
	destination,
	points,
	blocked_nodes
)	
if points == Waypoints then
		const nearest = nearest_index or BuildNearestIndex(Waypoints)
		nearest_index = nearest

		const from = nearest(start, START_LIMIT, params, blocked_nodes)
		return from, if from and destination then nearest(destination, nil, nil, blocked_nodes) else nil
	end

	local start_serial	
local start_best = START_LIMIT_SQ

	local goal_serial	
local goal_best = math.huge

	for serial, position in points do
		if blocked_nodes and blocked_nodes[serial] then
			continue
		end

		const diff = position - start
		const start_dist = diff:Dot(diff)

		if start_dist < start_best and not workspace:Raycast(start, diff, params) then
			start_serial = serial
			start_best = start_dist
		end

		if destination then
			const goal_diff = destination - position
			const goal_dist = goal_diff:Dot(goal_diff)

			if goal_dist < goal_best then
				goal_serial = serial
				goal_best = goal_dist
			end
		end
	end

	return start_serial, goal_serial
end

return FindNodes
end __DARKLUA_BUNDLE_MODULES.a6=function()local v=__DARKLUA_BUNDLE_MODULES.cache.a6 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.a6=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const Player = __DARKLUA_BUNDLE_MODULES.a()
.LocalPlayer

const Button = __DARKLUA_BUNDLE_MODULES.d()
.Button
const WalkTo = __DARKLUA_BUNDLE_MODULES.C().WalkTo

return function(name)	const humanoid = State.Humanoid
	const root = State.Root

	const toy = workspace.Toys:FindFirstChild(name)
	const platform = if toy then toy:FindFirstChild"Platform"else nil

	if not toy or not platform or not platform:IsA"BasePart"then
		return false
	end

	const target = platform.Position
	const delta = root.Position - target

	if delta:Dot(delta) > 144 and not WalkTo(humanoid, root, target, 8, true) then
		return false
	end
local _text, color =Button("Toys", true, Player, toy)
	if color == "Red" then
		return false
	end

	Button("Toys", nil, Player, toy)
	task.wait(if name == "Red Cannon" then 0.1 else 1)
	return true
end
end __DARKLUA_BUNDLE_MODULES.a7=function()local v=__DARKLUA_BUNDLE_MODULES.cache.a7 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.a7=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const WaitWhile = __DARKLUA_BUNDLE_MODULES.a()
.WaitWhile
const UseToy = __DARKLUA_BUNDLE_MODULES.a7()

const Walk = __DARKLUA_BUNDLE_MODULES.C()const DistanceSq = Walk.HorizontalDistanceSquared
const Stopped = Walk.Stopped
const MoveTowardFor = Walk.MoveTowardFor
const WaitUntilLanded = Walk.WaitUntilLanded

return function(target, delay, duration)	
if not UseToy"Red Cannon"then
		return false
	end

	const character = State.Character
	const humanoid = State.Humanoid
	const root = State.Root

	if duration == 0 then
		
		WaitWhile(function()
			return DistanceSq(root.Position, target) > 16
				and not Stopped(humanoid)
		end, delay)
	else
		task.wait(delay)

		if Stopped(humanoid) then
			return false
		end

		humanoid.Jump = true
		humanoid.Jump = false
		humanoid.Jump = true
		humanoid.Jump = false

		if not MoveTowardFor(humanoid, root, target, duration) then
			return false
		end

		humanoid.Jump = true
	end

	return WaitUntilLanded(character, humanoid)
end
end __DARKLUA_BUNDLE_MODULES.a8=function()local v=__DARKLUA_BUNDLE_MODULES.cache.a8 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.a8=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Walk = __DARKLUA_BUNDLE_MODULES.C()
const Stopped = Walk.Stopped
const WalkTo = Walk.WalkTo
const Jump = Walk.Jump

const START = Vector3.new(219, 4, 125)
const FLOWER_START = Vector3.new(227, 4, 120)
const FLOWER_EDGE = Vector3.new(219, 18, 132)

return function(target)	
const humanoid, root = State.Humanoid, State.Root
	const flower = workspace.Decorations.Misc:FindFirstChild"Blue Flower 5"
	
if not WalkTo(humanoid, root, if flower then FLOWER_START else START, 2) then
		return false
	end

	
	task.wait(0.35)
	if Stopped(humanoid) then return false end
	Jump()
	

	if flower and not WalkTo(humanoid, root, FLOWER_EDGE, 2) then
		return false
	end

	return WalkTo(humanoid, root, target, 2)
end
end __DARKLUA_BUNDLE_MODULES.a9=function()local v=__DARKLUA_BUNDLE_MODULES.cache.a9 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.a9=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const Services = __DARKLUA_BUNDLE_MODULES.a()
const Heartbeat = Services.RunService.Heartbeat

const Movement = __DARKLUA_BUNDLE_MODULES.C()
const Stopped = Movement.Stopped

const Face = __DARKLUA_BUNDLE_MODULES.D()
const ShiftLock = Face.ShiftLock

const RIGHT = Vector3.new(1, 0, 0)
const UP = Vector3.new(0, 1, -0.5)
const DOWN = Vector3.new(0, -1, -0.5)
const START = Vector3.new(-340, 132, -378)

const function glide(target, duration)	
const character, humanoid, root = State.Character, State.Humanoid, State.Root
	task.wait(0.3)

	const end_time = os.clock() + 1
	while not character:FindFirstChild"Glider"and not Stopped(humanoid) and os.clock() < end_time do
		humanoid.Jump = true
		Heartbeat:Wait()
		humanoid.Jump = false
		Heartbeat:Wait()
	end

	if character:FindFirstChild"Glider"then
		if not Movement.MoveTowardFor(humanoid, root, target, duration) then
			return false
		end

		humanoid.Jump = true
		humanoid.Jump = false
		return Movement.WaitUntilLanded(character, humanoid)
	end

	return false
end

const function aimed_glide(target, up)	
const humanoid = State.Humanoid
	const camera = workspace.CurrentCamera

	if ShiftLock(true) then
		camera.CFrame = CFrame.fromMatrix(camera.CFrame.Position, RIGHT, up)
		task.wait(0.2)

		if not Stopped(humanoid) and ShiftLock(false) then
			return glide(target, 0.8)
		end
	end

	return false
end

return {
	DiamondGlider = function(target)		
return glide(target, 2.6)
	end,
	Diamond1 = function(target)		
return aimed_glide(target, UP)
	end,
	Diamond2 = function(target)		
return Movement.WalkTo(State.Humanoid, State.Root, START, 5) and aimed_glide(target, DOWN)
	end,
	Diamond3 = function(target)		
return aimed_glide(target, DOWN)
	end,
}
end __DARKLUA_BUNDLE_MODULES.ba=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ba if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ba=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const WAIT_OFFSET = Vector3.new(0, 0, 2)

const Walk = __DARKLUA_BUNDLE_MODULES.C()
const Stopped = Walk.Stopped
const MoveTowardFor = Walk.MoveTowardFor
const Jump = Walk.Jump
const WaitUntilLanded = Walk.WaitUntilLanded

const function DropWait(_target)	
task.wait(0.5)
	return WaitUntilLanded(State.Character, State.Humanoid)
end

const function TunnelBearDrop(target)	
task.wait(0.2)
	const humanoid, root = State.Humanoid, State.Root
	return MoveTowardFor(humanoid, root, target, 0.2) and MoveTowardFor(humanoid, root, target + WAIT_OFFSET, 0.2)
end

const function Night(target)	
const character, humanoid, root = State.Character, State.Humanoid, State.Root
	task.wait(0.25)

	if Stopped(humanoid) then
		return false
	end

	Jump()
	return MoveTowardFor(humanoid, root, target, 1) and WaitUntilLanded(character, humanoid)
end

return {
	DropWait = DropWait,
	TunnelBearDrop = TunnelBearDrop,
	Night = Night,
}
end __DARKLUA_BUNDLE_MODULES.bb=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bb if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bb=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const RunService = Services.RunService
const Player = Services.LocalPlayer

const Movement = __DARKLUA_BUNDLE_MODULES.C()
const Stopped = Movement.Stopped
const Jump = Movement.Jump

const function Reset(_target)	
State.Humanoid.Health = 0
	Player.CharacterAdded:Wait()

	task.wait(1)
	return not Stopped(State.Humanoid)
end

const function jump_to(target, coconut)	
const humanoid, root = State.Humanoid, State.Root
	const x, y, z = target.X, target.Y, target.Z + (if coconut then 10 else 0)
	const end_time = os.clock() + 2

	while not Stopped(humanoid) and os.clock() < end_time do
		const pos = root.Position
		const height = math.abs(pos.Y - y)

		const dx = x - pos.X
		const dz = z - pos.Z
		const distance = dx * dx + dz * dz

		if
			coconut and height < 2 and humanoid:GetState() == Enum.HumanoidStateType.Landed
			or not coconut and distance < 16
		then
			return true
		end

		if coconut or height > 2 then
			Jump()
		end

		humanoid:Move(Vector3.new(dx, 0, dz).Unit, false)
		RunService.PreRender:Wait()
	end

	return false
end

const function MultiJump(target)	
return jump_to(target, false)
end

const function CoconutJump(target)	
return jump_to(target, true)
end

return {
	Reset = Reset,
	MultiJump = MultiJump,
	CoconutJump = CoconutJump,
}
end __DARKLUA_BUNDLE_MODULES.bc=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bc if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bc=v end return v.c end end do local function __modImpl()
const Cannon = __DARKLUA_BUNDLE_MODULES.a8()
const UseToy = __DARKLUA_BUNDLE_MODULES.a7()




const handlers= {
	KingBeetle = __DARKLUA_BUNDLE_MODULES.a9(),
}

const groups = {
__DARKLUA_BUNDLE_MODULES.ba(),
__DARKLUA_BUNDLE_MODULES.bb(),
__DARKLUA_BUNDLE_MODULES.bc(),
}

for _, group in groups do
	for label, handler in group do
		handlers[label] = handler
	end
end

const toy_names= {
	BluePortal = "Blue Portal",
	RedPortal = "Red Portal",
	BlueCannon = "Blue Cannon",
	YellowCannon = "Yellow Cannon",
	Slingshot = "Slingshot",
}

const cannon_times= {
	["20BeeGate"] = { Delay = 0.6, Duration = 5 },
	["Badge Guild"] = { Delay = 0.95, Duration = 4.7 },
	["Bamboo Field"] = { Delay = 1.25, Duration = 2 },
	["Blue Flower Field"] = { Delay = 0.7, Duration = 3.3 },
	["Blue HQ"] = { Delay = 0.4, Duration = 4.4 },
	["Brown Bear"] = { Delay = 1.4, Duration = 6 },
	["Cactus Field"] = { Delay = 0.95, Duration = 2.7 },
	["Clover Field"] = { Delay = 0.5, Duration = 4 },
	["Honey Bee"] = { Delay = 1.15, Duration = 6 },
	["Mountain Top Field"] = { Delay = 2.25, Duration = 0 },
	["Mythic Meteor Shower"] = { Delay = 0.95, Duration = 6 },
	["Pine Tree Forest"] = { Delay = 0.925, Duration = 5 },
	["Pineapple Patch"] = { Delay = 1.85, Duration = 3 },
	["Polar Bear"] = { Delay = 1.2, Duration = 1.4 },
	["Pumpkin Patch"] = { Delay = 0.95, Duration = 3.5 },
	["Rose Field"] = { Delay = 0.55, Duration = 3 },
	["Spider Field"] = { Delay = 0.9, Duration = 0.3 },
	["Star Hall"] = { Delay = 0.75, Duration = 4.15 },
	["Strawberry Field"] = { Delay = 0.7, Duration = 1.8 },
	["Stump Field"] = { Delay = 1.85, Duration = 5.4 },
	["Treat Dispenser"] = { Delay = 1.6, Duration = 2.3 },
}



return function(label, target)	
const handler = handlers[label]
	if handler then
		return handler(target)
	end

	const timing = cannon_times[label]
	if timing then
		return Cannon(target, timing.Delay, timing.Duration)
	end

	const toy = toy_names[label]
	if toy then
		return UseToy(toy)
	end

	return nil
end
end __DARKLUA_BUNDLE_MODULES.bd=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bd if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bd=v end return v.c end end do local function __modImpl()
return {
	{ [8] = "", [2] = "", [2745] = "", [9] = "" },
	{ "", [3] = "", [9] = "", [8] = "", [10] = "" },
	{ [10] = "", [2] = "", [11] = "", [9] = "", [4] = "" },
	{ [12] = "", [10] = "", [11] = "", [5] = "", [3] = "" },
	{ [6] = "", [13] = "", [11] = "", [12] = "", [4] = "" },
	{ [7] = "", [13] = "", [12] = "", [5] = "", [14] = "" },
	{ [6] = "", [14] = "", [13] = "" },
	{ "", "", [9] = "", [15] = "", [2768] = "", [2745] = "", [16] = "" },
	{ "", "", "", [17] = "", [15] = "", [8] = "", [10] = "", [16] = "" },
	{ [17] = "", [9] = "", [16] = "", [2] = "", [3] = "", [11] = "", [18] = "", [4] = "" },
	{ [10] = "", [17] = "", [5] = "", [12] = "", [19] = "", [3] = "", [18] = "", [4] = "" },
	{ [6] = "", [18] = "", [13] = "", [20] = "", [19] = "", [11] = "", [5] = "", [4] = "" },
	{ [12] = "", [19] = "", [7] = "", [14] = "", [21] = "", [20] = "", [5] = "", [6] = "" },
	{ [6] = "", [13] = "", [21] = "", [20] = "", [7] = "" },
	{ [9] = "", [23] = "", [2768] = "", [8] = "", [2745] = "", [22] = "", [16] = "" },
	{ [17] = "", [9] = "", [23] = "", [15] = "", [8] = "", [10] = "", [22] = "", [24] = "" },
	{ [10] = "", [9] = "", [23] = "", [24] = "", [25] = "", [11] = "", [18] = "", [16] = "" },
	{ [17] = "", [24] = "", [12] = "", [25] = "", [19] = "", [11] = "", [26] = "", [10] = "" },
	{ [12] = "", [20] = "", [13] = "", [25] = "", [26] = "", [11] = "", [18] = "", [27] = "" },
	{ [12] = "", [26] = "", [13] = "", [21] = "", [19] = "", [28] = "", [14] = "", [27] = "" },
	{ [28] = "", [13] = "", [20] = "", [14] = "", [27] = "" },
	{ [2763] = "", [15] = "", [2768] = "", [23] = "", [2762] = "", [16] = "" },
	{ [17] = "", [31] = "", [2763] = "", [15] = "", [24] = "", [22] = "", [16] = "" },
	{ [17] = "", [23] = "", [25] = "", [18] = "", [32] = "", [31] = "", [16] = "" },
	{ [32] = "", [31] = "", [19] = "", [24] = "", [26] = "", [33] = "", [18] = "", [17] = "" },
	{ [32] = "", [34] = "", [19] = "", [25] = "", [33] = "", [20] = "", [18] = "", [27] = "" },
	{ [28] = "", [34] = "", [33] = "", [35] = "", [26] = "", [20] = "", [21] = "", [19] = "" },
	{ [34] = "", [35] = "", [21] = "", [20] = "", [27] = "" },
	[31] = { [32] = "", [23] = "", [25] = "", [38] = "", [39] = "", [2763] = "", [24] = "" },
	[32] = { [38] = "", [40] = "", [26] = "", [24] = "", [33] = "", [39] = "", [31] = "", [25] = "" },
	[33] = { [32] = "", [40] = "", [34] = "", [25] = "", [26] = "", [39] = "", [41] = "", [27] = "" },
	[34] = { [28] = "", [42] = "", [40] = "", [35] = "", [33] = "", [26] = "", [41] = "", [27] = "" },
	[35] = { [28] = "", [42] = "", [34] = "", [41] = "", [27] = "" },
	[38] = { [2764] = "", [2765] = "", [2763] = "", [2790] = "", [32] = "", [39] = "", [31] = "", [2791] = "" },
	[39] = { [32] = "", [40] = "", [2790] = "", [33] = "", [38] = "", [2765] = "", [31] = "", [2791] = "" },
	[40] = { [32] = "", [34] = "", [2790] = "", [2788] = "", [33] = "", [39] = "", [41] = "", [2765] = "" },
	[41] = { [2790] = "", [40] = "", [2787] = "", [35] = "", [33] = "", [2788] = "", [34] = "", [42] = "" },
	[42] = { [34] = "", [2787] = "", [35] = "", [41] = "", [2788] = "" },
	[43] = { [50] = "", [49] = "", [44] = "" },
	[44] = { [45] = "", [43] = "", [51] = "", [139] = "", [130] = "", [50] = "", [140] = "" },
	[45] = { [52] = "", [44] = "", [140] = "", [139] = "", [51] = "", [130] = "", [46] = "", [141] = "", [50] = "" },
	[46] = { [45] = "", [51] = "", [53] = "", [142] = "", [47] = "", [52] = "", [141] = "", [140] = "" },
	[47] = { [143] = "", [142] = "", [53] = "", [48] = "", [52] = "", [46] = "", [141] = "", [54] = "" },
	[48] = { [53] = "", [54] = "", [47] = "", [144] = "", [143] = "", [142] = "" },
	[49] = { [43] = "", [56] = "", [2982] = "", [50] = "" },
	[50] = { [43] = "", [56] = "", [51] = "", [45] = "", [57] = "", [49] = "", [44] = "" },
	[51] = { [57] = "", [56] = "", [46] = "", [58] = "", [52] = "", [50] = "", [44] = "", [45] = "" },
	[52] = { [58] = "", [57] = "", [51] = "", [59] = "", [47] = "", [46] = "", [53] = "", [45] = "" },
	[53] = { [59] = "", [60] = "", [58] = "", [54] = "", [47] = "", [52] = "", [48] = "", [46] = "" },
	[54] = { [59] = "", [142] = "", [144] = "", [60] = "", [53] = "", [143] = "", [47] = "", [48] = "" },
	[55] = { [56] = "", [62] = "", [61] = "" },
	[56] = { [57] = "", [55] = "", [51] = "", [62] = "", [63] = "", [50] = "", [49] = "", [61] = "" },
	[57] = { [58] = "", [56] = "", [51] = "", [63] = "", [62] = "", [50] = "", [52] = "", [64] = "" },
	[58] = { [57] = "", [64] = "", [51] = "", [63] = "", [53] = "", [52] = "", [65] = "", [59] = "" },
	[59] = { [58] = "", [60] = "", [53] = "", [54] = "", [66] = "", [65] = "", [64] = "", [52] = "" },
	[60] = { [59] = "", [53] = "", [54] = "", [66] = "", [65] = "" },
	[61] = { [56] = "", [62] = "", [67] = "", [55] = "", [68] = "" },
	[62] = { [57] = "", [56] = "", [69] = "", [68] = "", [63] = "", [67] = "", [55] = "", [61] = "" },
	[63] = { [57] = "", [56] = "", [69] = "", [62] = "", [70] = "", [68] = "", [58] = "", [64] = "" },
	[64] = { [57] = "", [59] = "", [69] = "", [63] = "", [70] = "", [65] = "", [71] = "", [58] = "" },
	[65] = { [58] = "", [64] = "", [70] = "", [60] = "", [71] = "", [72] = "", [66] = "", [59] = "" },
	[66] = { [72] = "", [60] = "", [71] = "", [65] = "", [59] = "" },
	[67] = { [68] = "", [62] = "", [73] = "", [74] = "", [61] = "" },
	[68] = { [73] = "", [63] = "", [69] = "", [62] = "", [75] = "", [67] = "", [74] = "", [61] = "" },
	[69] = { [68] = "", [64] = "", [75] = "", [62] = "", [70] = "", [63] = "", [76] = "", [74] = "" },
	[70] = { [75] = "", [64] = "", [69] = "", [63] = "", [71] = "", [65] = "", [76] = "", [77] = "" },
	[71] = { [72] = "", [64] = "", [76] = "", [66] = "", [70] = "", [65] = "", [77] = "", [78] = "" },
	[72] = { [78] = "", [71] = "", [65] = "", [77] = "", [66] = "" },
	[73] = { [80] = "", [79] = "", [67] = "", [68] = "", [74] = "" },
	[74] = { [81] = "", [69] = "", [75] = "", [68] = "", [79] = "", [73] = "", [80] = "", [67] = "" },
	[75] = { [81] = "", [80] = "", [69] = "", [68] = "", [70] = "", [82] = "", [76] = "", [74] = "" },
	[76] = { [81] = "", [83] = "", [69] = "", [71] = "", [70] = "", [75] = "", [77] = "", [82] = "" },
	[77] = { [78] = "", [83] = "", [71] = "", [72] = "", [70] = "", [84] = "", [76] = "", [82] = "" },
	[78] = { [72] = "", [83] = "", [71] = "", [163] = "", [77] = "", [84] = "" },
	[79] = { [85] = "", [80] = "", [73] = "", [86] = "", [74] = "" },
	[80] = { [81] = "", [85] = "", [75] = "", [87] = "", [79] = "", [73] = "", [86] = "", [74] = "" },
	[81] = { [86] = "", [82] = "", [75] = "", [80] = "", [87] = "", [88] = "", [76] = "", [74] = "" },
	[82] = { [81] = "", [83] = "", [75] = "", [87] = "", [89] = "", [77] = "", [76] = "", [88] = "" },
	[83] = { [78] = "", [90] = "", [88] = "", [84] = "", [89] = "", [76] = "", [77] = "", [82] = "" },
	[84] = { [78] = "", [83] = "", [167] = "", [90] = "", [163] = "", [77] = "", [89] = "" },
	[85] = { [80] = "", [79] = "", [91] = "", [86] = "" },
	[86] = { [85] = "", [93] = "", [81] = "", [80] = "", [79] = "", [87] = "", [92] = "" },
	[87] = { [81] = "", [92] = "", [88] = "", [80] = "", [82] = "", [94] = "", [86] = "", [93] = "" },
	[88] = { [81] = "", [83] = "", [93] = "", [95] = "", [87] = "", [94] = "", [89] = "", [82] = "" },
	[89] = { [94] = "", [83] = "", [88] = "", [96] = "", [90] = "", [95] = "", [84] = "", [82] = "" },
	[90] = { [83] = "", [96] = "", [167] = "", [163] = "", [89] = "", [95] = "", [84] = "", [171] = "" },
	[91] = { [85] = "", [97] = "", [92] = "" },
	[92] = { [99] = "", [98] = "", [87] = "", [91] = "", [86] = "", [93] = "" },
	[93] = { [98] = "", [100] = "", [88] = "", [94] = "", [87] = "", [99] = "", [86] = "", [92] = "" },
	[94] = { [99] = "", [101] = "", [88] = "", [89] = "", [87] = "", [95] = "", [100] = "", [93] = "" },
	[95] = { [102] = "", [101] = "", [88] = "", [96] = "", [89] = "", [94] = "", [90] = "", [100] = "" },
	[96] = { [102] = "", [101] = "", [90] = "", [89] = "", [95] = "", [167] = "", [171] = "" },
	[97] = { [91] = "", [98] = "" },
	[98] = { [97] = "", [93] = "", [99] = "", [92] = "" },
	[99] = { [98] = "", [100] = "", [94] = "", [93] = "", [92] = "" },
	[100] = { [101] = "", [94] = "", [95] = "", [99] = "", [2905] = "", [93] = "" },
	[101] = { [102] = "", [96] = "", [95] = "", [94] = "", [100] = "" },
	[102] = { [96] = "", [95] = "", [101] = "", [171] = "" },
	[103] = { [2462] = "", [112] = "", [104] = "", [113] = "", [2461] = "", [2460] = "" },
	[104] = { [2462] = "", [103] = "", [2461] = "", [113] = "", [105] = "", [114] = "", [112] = "", [2463] = "" },
	[105] = { [2462] = "", [106] = "", [104] = "", [114] = "", [113] = "", [2463] = "", [2464] = "", [115] = "" },
	[106] = { [2465] = "", [114] = "", [2463] = "", [107] = "", [105] = "", [116] = "", [2464] = "", [115] = "" },
	[107] = { [2466] = "", [106] = "", [117] = "", [115] = "", [2465] = "", [116] = "", [2464] = "", [108] = "" },
	[108] = { [2467] = "", [2466] = "", [117] = "", [107] = "", [118] = "", [116] = "", [109] = "", [2465] = "" },
	[109] = { [2468] = "", [119] = "", [110] = "", [2467] = "", [118] = "", [2466] = "", [117] = "", [108] = "" },
	[110] = { [2468] = "", [119] = "", [2467] = "", [118] = "", [2989] = "", [109] = "" },
	[112] = { [122] = "", [104] = "", [113] = "", [121] = "", [103] = "" },
	[113] = { [121] = "", [112] = "", [104] = "", [114] = "", [123] = "", [105] = "", [122] = "", [103] = "" },
	[114] = { [122] = "", [106] = "", [104] = "", [113] = "", [123] = "", [124] = "", [105] = "", [115] = "" },
	[115] = { [125] = "", [106] = "", [123] = "", [114] = "", [124] = "", [116] = "", [107] = "", [105] = "" },
	[116] = { [125] = "", [106] = "", [117] = "", [107] = "", [124] = "", [108] = "", [126] = "", [115] = "" },
	[117] = { [125] = "", [126] = "", [127] = "", [107] = "", [118] = "", [116] = "", [109] = "", [108] = "" },
	[118] = { [126] = "", [119] = "", [117] = "", [110] = "", [128] = "", [127] = "", [109] = "", [108] = "" },
	[119] = { [127] = "", [110] = "", [118] = "", [128] = "", [109] = "" },
	[121] = { [112] = "", [131] = "", [113] = "", [130] = "", [122] = "" },
	[122] = { [123] = "", [112] = "", [132] = "", [113] = "", [121] = "", [114] = "", [130] = "", [131] = "" },
	[123] = { [131] = "", [122] = "", [132] = "", [113] = "", [124] = "", [114] = "", [133] = "", [115] = "" },
	[124] = { [125] = "", [134] = "", [132] = "", [114] = "", [133] = "", [116] = "", [123] = "", [115] = "" },
	[125] = { [133] = "", [126] = "", [117] = "", [134] = "", [124] = "", [116] = "", [135] = "", [115] = "" },
	[126] = { [125] = "", [135] = "", [117] = "", [134] = "", [118] = "", [116] = "", [136] = "", [127] = "" },
	[127] = { [135] = "", [126] = "", [136] = "", [119] = "", [118] = "", [128] = "", [137] = "", [117] = "" },
	[128] = { [136] = "", [119] = "", [127] = "", [118] = "", [137] = "" },
	[130] = { [139] = "", [122] = "", [45] = "", [131] = "", [121] = "", [44] = "", [140] = "" },
	[131] = { [139] = "", [122] = "", [132] = "", [123] = "", [121] = "", [141] = "", [130] = "", [140] = "" },
	[132] = { [133] = "", [122] = "", [124] = "", [131] = "", [123] = "", [142] = "", [141] = "", [140] = "" },
	[133] = { [125] = "", [134] = "", [132] = "", [142] = "", [123] = "", [143] = "", [141] = "", [124] = "" },
	[134] = { [125] = "", [135] = "", [142] = "", [143] = "", [133] = "", [144] = "", [126] = "", [124] = "" },
	[135] = { [125] = "", [126] = "", [136] = "", [134] = "", [143] = "", [144] = "", [127] = "" },
	[136] = { [135] = "", [126] = "", [127] = "", [128] = "", [144] = "", [137] = "" },
	[137] = { [127] = "", [128] = "", [136] = "" },
	[139] = { [131] = "", [45] = "", [44] = "", [130] = "", [140] = "" },
	[140] = { [139] = "", [44] = "", [132] = "", [131] = "", [45] = "", [46] = "", [130] = "", [141] = "" },
	[141] = { [45] = "", [47] = "", [132] = "", [131] = "", [133] = "", [46] = "", [142] = "", [140] = "" },
	[142] = { [132] = "", [134] = "", [133] = "", [54] = "", [143] = "", [47] = "", [46] = "", [141] = "", [48] = "" },
	[143] = { [54] = "", [135] = "", [48] = "", [134] = "", [133] = "", [144] = "", [47] = "", [142] = "" },
	[144] = { [48] = "", [135] = "", [136] = "", [134] = "", [54] = "", [143] = "" },
	[146] = { [147] = "", [2983] = "", [2987] = "" },
	[147] = { [290] = "", [295] = "", [146] = "", [2987] = "", [2983] = "", [300] = "" },
	[148] = { [2551] = "", [2553] = "", [2980] = "", [149] = "", [153] = "", [2552] = "", [154] = "" },
	[149] = { [2552] = "", [2968] = "", [2554] = "", [2553] = "", [148] = "", [153] = "", [154] = "" },
	[151] = { [152] = "", [2555] = "", [156] = "", [157] = "", [2546] = "" },
	[152] = { [3297] = "", [1224] = "", [2555] = "", [151] = "", [156] = "", [1213] = "", [157] = "", [2546] = "" },
	[153] = {
		[2552] = "",
		[2393] = "",
		[148] = "",
		[2551] = "",
		[158] = "",
		[2980] = "",
		[149] = "",
		[2553] = "",
		[159] = "",
		[154] = "",
	},
	[154] = { [155] = "", [158] = "", [2968] = "", [159] = "", [149] = "", [153] = "", [148] = "", [160] = "" },
	[155] = { [159] = "", [2968] = "", [156] = "", [161] = "", [160] = "", [154] = "" },
	[156] = { [155] = "", [162] = "", [152] = "", [151] = "", [161] = "", [157] = "", [160] = "" },
	[157] = {
		[1224] = "",
		[151] = "",
		[156] = "",
		[162] = "",
		[152] = "",
		[161] = "",
		[1246] = "",
		[2555] = "",
		[1235] = "",
	},
	[158] = { [159] = "", [2393] = "", [2980] = "", [2392] = "", [153] = "", [2394] = "", [154] = "" },
	[159] = { [155] = "", [158] = "", [2393] = "", [160] = "", [2394] = "", [153] = "", [2395] = "", [154] = "" },
	[160] = { [159] = "", [155] = "", [2396] = "", [2394] = "", [161] = "", [156] = "", [2395] = "", [154] = "" },
	[161] = {
		[155] = "",
		[2405] = "",
		[156] = "",
		[157] = "",
		[160] = "",
		[162] = "",
		[2396] = "",
		[2903] = "",
		[2395] = "",
	},
	[162] = { [2903] = "", [1257] = "", [2396] = "", [1246] = "", [161] = "", [156] = "", [157] = "", [1235] = "" },
	[163] = { [78] = "", [168] = "", [90] = "", [84] = "", [167] = "", [164] = "" },
	[164] = { [163] = "", [169] = "", [168] = "", [165] = "", [167] = "" },
	[165] = { [164] = "", [166] = "", [2904] = "", [168] = "", [169] = "" },
	[166] = {
		[334] = "",
		[169] = "",
		[340] = "",
		[339] = "",
		[335] = "",
		[2904] = "",
		[329] = "",
		[330] = "",
		[345] = "",
		[165] = "",
	},
	[167] = { [164] = "", [163] = "", [96] = "", [168] = "", [90] = "", [172] = "", [84] = "", [171] = "" },
	[168] = { [164] = "", [172] = "", [169] = "", [171] = "", [163] = "", [165] = "", [167] = "", [173] = "" },
	[169] = { [164] = "", [166] = "", [2904] = "", [168] = "", [172] = "", [165] = "", [174] = "", [173] = "" },
	[171] = { [102] = "", [172] = "", [168] = "", [90] = "", [167] = "", [96] = "" },
	[172] = { [169] = "", [168] = "", [173] = "", [167] = "", [171] = "" },
	[173] = { [172] = "", [169] = "", [168] = "", [174] = "" },
	[174] = {
		[169] = "",
		[350] = "",
		[344] = "",
		[173] = "",
		[339] = "",
		[349] = "",
		[335] = "",
		[345] = "",
		[340] = "",
	},
	[176] = { [177] = "", [135] = "", [146] = "", [180] = "", [181] = "" },
	[177] = {
		[147] = "",
		[290] = "",
		[178] = "",
		[146] = "",
		[176] = "",
		[182] = "",
		[137] = "",
		[181] = "",
		[180] = "",
	},
	[178] = { [147] = "", [310] = "", [295] = "", [300] = "", [177] = "", [305] = "", [181] = "", [182] = "" },
	[179] = { [48] = "", [54] = "", [183] = "", [180] = "", [184] = "" },
	[180] = { [177] = "", [179] = "", [176] = "", [183] = "", [185] = "", [181] = "", [184] = "" },
	[181] = { [177] = "", [184] = "", [178] = "", [182] = "", [185] = "", [176] = "", [180] = "", [186] = "" },
	[182] = { [177] = "", [310] = "", [178] = "", [315] = "", [185] = "", [305] = "", [181] = "", [186] = "" },
	[183] = { [179] = "", [188] = "", [54] = "", [66] = "", [60] = "", [180] = "", [184] = "" },
	[184] = { [179] = "", [188] = "", [183] = "", [185] = "", [181] = "", [180] = "", [189] = "" },
	[185] = { [190] = "", [182] = "", [188] = "", [186] = "", [189] = "", [180] = "", [181] = "", [184] = "" },
	[186] = { [315] = "", [310] = "", [182] = "", [189] = "", [190] = "", [185] = "", [181] = "", [320] = "" },
	[188] = { [185] = "", [193] = "", [183] = "", [189] = "", [192] = "", [184] = "" },
	[189] = { [193] = "", [194] = "", [188] = "", [186] = "", [185] = "", [190] = "", [192] = "", [184] = "" },
	[190] = { [185] = "", [194] = "", [193] = "", [320] = "", [189] = "", [325] = "", [315] = "", [186] = "" },
	[192] = { [189] = "", [188] = "", [197] = "", [193] = "", [196] = "" },
	[193] = { [198] = "", [194] = "", [188] = "", [196] = "", [189] = "", [190] = "", [192] = "", [197] = "" },
	[194] = { [198] = "", [320] = "", [193] = "", [190] = "", [189] = "", [330] = "", [197] = "", [325] = "" },
	[195] = { [72] = "", [163] = "", [90] = "", [196] = "", [164] = "", [168] = "", [165] = "", [167] = "", [78] = "" },
	[196] = {
		[163] = "",
		[195] = "",
		[90] = "",
		[164] = "",
		[169] = "",
		[197] = "",
		[168] = "",
		[167] = "",
		[165] = "",
		[192] = "",
		[193] = "",
	},
	[197] = {
		[198] = "",
		[166] = "",
		[193] = "",
		[196] = "",
		[164] = "",
		[2904] = "",
		[168] = "",
		[165] = "",
		[192] = "",
		[194] = "",
	},
	[198] = {
		[166] = "",
		[193] = "",
		[169] = "",
		[335] = "",
		[194] = "",
		[197] = "",
		[165] = "",
		[330] = "",
		[325] = "",
	},
	[199] = { [2728] = "", [200] = "", [207] = "", [208] = "" },
	[200] = { [209] = "", [201] = "", [208] = "", [199] = "", [207] = "" },
	[201] = { [202] = "", [210] = "", [200] = "", [208] = "", [209] = "" },
	[202] = { [209] = "", [210] = "", [201] = "", [211] = "", [203] = "" },
	[203] = { [202] = "", [210] = "", [204] = "", [211] = "", [212] = "" },
	[204] = { [203] = "", [213] = "", [205] = "", [212] = "", [211] = "" },
	[205] = { [214] = "", [204] = "", [212] = "", [206] = "", [213] = "" },
	[206] = { [214] = "", [213] = "", [205] = "" },
	[207] = { [215] = "", [200] = "", [2728] = "", [208] = "", [199] = "", [216] = "" },
	[208] = { [209] = "", [217] = "", [201] = "", [215] = "", [216] = "", [200] = "", [207] = "", [199] = "" },
	[209] = { [202] = "", [217] = "", [201] = "", [216] = "", [200] = "", [208] = "", [210] = "", [218] = "" },
	[210] = { [209] = "", [203] = "", [201] = "", [211] = "", [219] = "", [217] = "", [202] = "", [218] = "" },
	[211] = { [202] = "", [210] = "", [204] = "", [203] = "", [219] = "", [220] = "", [212] = "", [218] = "" },
	[212] = { [205] = "", [203] = "", [204] = "", [211] = "", [219] = "", [220] = "", [213] = "", [221] = "" },
	[213] = { [220] = "", [214] = "", [204] = "", [205] = "", [212] = "", [206] = "", [222] = "", [221] = "" },
	[214] = { [213] = "", [205] = "", [222] = "", [206] = "", [221] = "" },
	[215] = { [223] = "", [224] = "", [216] = "", [207] = "", [208] = "" },
	[216] = { [209] = "", [217] = "", [215] = "", [224] = "", [223] = "", [208] = "", [207] = "", [225] = "" },
	[217] = { [209] = "", [210] = "", [226] = "", [225] = "", [224] = "", [216] = "", [208] = "", [218] = "" },
	[218] = { [209] = "", [217] = "", [226] = "", [211] = "", [219] = "", [225] = "", [227] = "", [210] = "" },
	[219] = { [227] = "", [210] = "", [228] = "", [211] = "", [212] = "", [220] = "", [226] = "", [218] = "" },
	[220] = { [227] = "", [229] = "", [228] = "", [211] = "", [219] = "", [213] = "", [212] = "", [221] = "" },
	[221] = { [228] = "", [229] = "", [213] = "", [230] = "", [212] = "", [220] = "", [214] = "", [222] = "" },
	[222] = { [214] = "", [213] = "", [230] = "", [229] = "", [221] = "" },
	[223] = { [232] = "", [231] = "", [224] = "", [216] = "", [215] = "" },
	[224] = { [231] = "", [223] = "", [215] = "", [225] = "", [217] = "", [216] = "", [233] = "", [232] = "" },
	[225] = { [232] = "", [217] = "", [226] = "", [224] = "", [233] = "", [216] = "", [234] = "", [218] = "" },
	[226] = { [227] = "", [217] = "", [234] = "", [225] = "", [219] = "", [233] = "", [235] = "", [218] = "" },
	[227] = { [234] = "", [236] = "", [226] = "", [228] = "", [219] = "", [220] = "", [235] = "", [218] = "" },
	[228] = { [227] = "", [236] = "", [235] = "", [237] = "", [219] = "", [220] = "", [229] = "", [221] = "" },
	[229] = { [238] = "", [236] = "", [228] = "", [237] = "", [222] = "", [220] = "", [230] = "", [221] = "" },
	[230] = { [229] = "", [237] = "", [222] = "", [238] = "", [221] = "" },
	[231] = { [232] = "", [224] = "", [239] = "", [240] = "", [223] = "" },
	[232] = { [225] = "", [223] = "", [231] = "", [224] = "", [241] = "", [239] = "", [233] = "", [240] = "" },
	[233] = { [240] = "", [232] = "", [234] = "", [224] = "", [241] = "", [226] = "", [242] = "", [225] = "" },
	[234] = { [227] = "", [241] = "", [226] = "", [225] = "", [242] = "", [243] = "", [233] = "", [235] = "" },
	[235] = { [227] = "", [236] = "", [234] = "", [228] = "", [242] = "", [243] = "", [244] = "", [226] = "" },
	[236] = { [227] = "", [229] = "", [228] = "", [237] = "", [243] = "", [244] = "", [245] = "", [235] = "" },
	[237] = { [244] = "", [236] = "", [228] = "", [246] = "", [230] = "", [238] = "", [245] = "", [229] = "" },
	[238] = { [229] = "", [230] = "", [246] = "", [245] = "", [237] = "" },
	[239] = { [240] = "", [231] = "", [247] = "", [232] = "", [248] = "" },
	[240] = { [247] = "", [232] = "", [231] = "", [248] = "", [241] = "", [239] = "", [233] = "", [249] = "" },
	[241] = { [250] = "", [232] = "", [249] = "", [233] = "", [242] = "", [248] = "", [234] = "", [240] = "" },
	[242] = { [250] = "", [249] = "", [234] = "", [233] = "", [241] = "", [243] = "", [251] = "", [235] = "" },
	[243] = { [250] = "", [236] = "", [234] = "", [252] = "", [242] = "", [244] = "", [251] = "", [235] = "" },
	[244] = { [251] = "", [236] = "", [253] = "", [237] = "", [252] = "", [243] = "", [245] = "", [235] = "" },
	[245] = { [252] = "", [236] = "", [253] = "", [237] = "", [238] = "", [244] = "", [254] = "", [246] = "" },
	[246] = { [253] = "", [237] = "", [238] = "", [245] = "", [254] = "" },
	[247] = { [240] = "", [248] = "", [239] = "", [256] = "", [255] = "" },
	[248] = { [255] = "", [240] = "", [249] = "", [247] = "", [241] = "", [239] = "", [257] = "", [256] = "" },
	[249] = { [250] = "", [240] = "", [256] = "", [248] = "", [241] = "", [242] = "", [257] = "", [258] = "" },
	[250] = { [259] = "", [242] = "", [249] = "", [257] = "", [241] = "", [243] = "", [251] = "", [258] = "" },
	[251] = { [250] = "", [258] = "", [244] = "", [259] = "", [242] = "", [243] = "", [252] = "", [260] = "" },
	[252] = { [259] = "", [245] = "", [253] = "", [261] = "", [244] = "", [243] = "", [251] = "", [260] = "" },
	[253] = { [260] = "", [254] = "", [252] = "", [246] = "", [262] = "", [244] = "", [245] = "", [261] = "" },
	[254] = { [253] = "", [246] = "", [262] = "", [245] = "", [261] = "" },
	[255] = { [263] = "", [247] = "", [2727] = "", [248] = "", [264] = "", [256] = "" },
	[256] = {
		[249] = "",
		[248] = "",
		[264] = "",
		[265] = "",
		[2727] = "",
		[257] = "",
		[263] = "",
		[247] = "",
		[255] = "",
	},
	[257] = { [250] = "", [265] = "", [249] = "", [248] = "", [264] = "", [258] = "", [266] = "", [256] = "" },
	[258] = { [250] = "", [265] = "", [249] = "", [257] = "", [267] = "", [251] = "", [266] = "", [259] = "" },
	[259] = { [250] = "", [266] = "", [252] = "", [260] = "", [267] = "", [268] = "", [251] = "", [258] = "" },
	[260] = { [259] = "", [252] = "", [253] = "", [269] = "", [267] = "", [268] = "", [251] = "", [261] = "" },
	[261] = { [268] = "", [254] = "", [253] = "", [270] = "", [262] = "", [252] = "", [269] = "", [260] = "" },
	[262] = { [253] = "", [269] = "", [270] = "", [254] = "", [261] = "" },
	[263] = { [271] = "", [2727] = "", [256] = "", [272] = "", [264] = "", [255] = "" },
	[264] = {
		[263] = "",
		[271] = "",
		[265] = "",
		[2727] = "",
		[257] = "",
		[273] = "",
		[272] = "",
		[256] = "",
		[255] = "",
	},
	[265] = { [272] = "", [274] = "", [258] = "", [257] = "", [266] = "", [273] = "", [264] = "", [256] = "" },
	[266] = { [259] = "", [265] = "", [273] = "", [257] = "", [267] = "", [275] = "", [274] = "", [258] = "" },
	[267] = { [259] = "", [274] = "", [260] = "", [268] = "", [276] = "", [275] = "", [266] = "", [258] = "" },
	[268] = { [259] = "", [276] = "", [261] = "", [277] = "", [267] = "", [275] = "", [269] = "", [260] = "" },
	[269] = { [276] = "", [261] = "", [278] = "", [270] = "", [262] = "", [268] = "", [277] = "", [260] = "" },
	[270] = { [277] = "", [262] = "", [278] = "", [269] = "", [261] = "" },
	[271] = { [264] = "", [263] = "", [272] = "" },
	[272] = { [271] = "", [265] = "", [263] = "", [264] = "", [273] = "" },
	[273] = { [265] = "", [266] = "", [274] = "", [264] = "", [272] = "" },
	[274] = { [265] = "", [267] = "", [275] = "", [266] = "", [273] = "" },
	[275] = { [274] = "", [276] = "", [268] = "", [266] = "", [267] = "" },
	[276] = { [269] = "", [267] = "", [275] = "", [277] = "", [268] = "" },
	[277] = { [270] = "", [276] = "", [268] = "", [278] = "", [269] = "" },
	[278] = { [270] = "", [269] = "", [277] = "" },
	[279] = { [285] = "", [280] = "", [284] = "" },
	[280] = { [285] = "", [281] = "", [286] = "", [279] = "", [284] = "" },
	[281] = { [285] = "", [287] = "", [286] = "", [282] = "", [280] = "" },
	[282] = { [283] = "", [281] = "", [286] = "", [288] = "", [287] = "" },
	[283] = { [288] = "", [287] = "", [2363] = "", [282] = "", [2361] = "" },
	[284] = { [290] = "", [285] = "", [279] = "", [289] = "", [280] = "" },
	[285] = { [291] = "", [290] = "", [279] = "", [281] = "", [286] = "", [289] = "", [280] = "", [284] = "" },
	[286] = { [290] = "", [285] = "", [281] = "", [292] = "", [282] = "", [287] = "", [280] = "", [291] = "" },
	[287] = { [293] = "", [288] = "", [281] = "", [292] = "", [286] = "", [283] = "", [282] = "", [291] = "" },
	[288] = { [2854] = "", [283] = "", [287] = "", [292] = "", [2361] = "", [2363] = "", [293] = "", [282] = "" },
	[289] = { [290] = "", [295] = "", [294] = "", [285] = "", [284] = "" },
	[290] = { [294] = "", [285] = "", [295] = "", [296] = "", [286] = "", [289] = "", [291] = "", [284] = "" },
	[291] = { [295] = "", [290] = "", [287] = "", [292] = "", [286] = "", [297] = "", [285] = "", [296] = "" },
	[292] = { [296] = "", [297] = "", [287] = "", [288] = "", [286] = "", [298] = "", [293] = "", [291] = "" },
	[293] = { [288] = "", [287] = "", [292] = "", [2854] = "", [2363] = "", [297] = "", [298] = "" },
	[294] = { [290] = "", [295] = "", [299] = "", [289] = "", [300] = "" },
	[295] = { [299] = "", [290] = "", [289] = "", [300] = "", [296] = "", [294] = "", [301] = "", [291] = "" },
	[296] = { [300] = "", [290] = "", [295] = "", [292] = "", [302] = "", [297] = "", [301] = "", [291] = "" },
	[297] = { [301] = "", [296] = "", [298] = "", [292] = "", [302] = "", [303] = "", [293] = "", [291] = "" },
	[298] = { [297] = "", [2854] = "", [292] = "", [302] = "", [293] = "", [303] = "" },
	[299] = { [304] = "", [295] = "", [300] = "", [294] = "", [305] = "" },
	[300] = { [304] = "", [296] = "", [295] = "", [299] = "", [306] = "", [294] = "", [301] = "", [305] = "" },
	[301] = { [307] = "", [296] = "", [295] = "", [300] = "", [297] = "", [305] = "", [306] = "", [302] = "" },
	[302] = { [307] = "", [297] = "", [298] = "", [306] = "", [308] = "", [296] = "", [301] = "", [303] = "" },
	[303] = { [307] = "", [297] = "", [298] = "", [308] = "", [302] = "" },
	[304] = { [309] = "", [299] = "", [305] = "", [300] = "", [310] = "" },
	[305] = { [309] = "", [304] = "", [306] = "", [299] = "", [311] = "", [310] = "", [301] = "", [300] = "" },
	[306] = { [307] = "", [310] = "", [312] = "", [300] = "", [311] = "", [305] = "", [301] = "", [302] = "" },
	[307] = { [313] = "", [303] = "", [306] = "", [312] = "", [311] = "", [308] = "", [301] = "", [302] = "" },
	[308] = { [307] = "", [312] = "", [303] = "", [313] = "", [302] = "" },
	[309] = { [310] = "", [314] = "", [305] = "", [315] = "", [304] = "" },
	[310] = { [316] = "", [304] = "", [306] = "", [314] = "", [311] = "", [305] = "", [315] = "", [309] = "" },
	[311] = { [316] = "", [310] = "", [306] = "", [312] = "", [315] = "", [305] = "", [317] = "", [307] = "" },
	[312] = { [307] = "", [316] = "", [306] = "", [308] = "", [311] = "", [313] = "", [317] = "", [318] = "" },
	[313] = { [307] = "", [312] = "", [317] = "", [308] = "", [318] = "" },
	[314] = { [309] = "", [319] = "", [310] = "", [315] = "", [320] = "" },
	[315] = { [316] = "", [309] = "", [314] = "", [319] = "", [311] = "", [321] = "", [310] = "", [320] = "" },
	[316] = { [310] = "", [321] = "", [317] = "", [312] = "", [311] = "", [322] = "", [315] = "", [320] = "" },
	[317] = { [316] = "", [321] = "", [323] = "", [312] = "", [311] = "", [322] = "", [313] = "", [318] = "" },
	[318] = { [323] = "", [312] = "", [322] = "", [313] = "", [317] = "" },
	[319] = { [314] = "", [324] = "", [325] = "", [315] = "", [320] = "" },
	[320] = { [316] = "", [321] = "", [319] = "", [324] = "", [326] = "", [314] = "", [315] = "", [325] = "" },
	[321] = { [316] = "", [325] = "", [317] = "", [327] = "", [326] = "", [322] = "", [315] = "", [320] = "" },
	[322] = { [316] = "", [321] = "", [323] = "", [328] = "", [326] = "", [318] = "", [317] = "", [327] = "" },
	[323] = { [328] = "", [327] = "", [322] = "", [317] = "", [318] = "" },
	[324] = { [319] = "", [329] = "", [330] = "", [320] = "", [325] = "" },
	[325] = { [331] = "", [321] = "", [319] = "", [324] = "", [329] = "", [330] = "", [326] = "", [320] = "" },
	[326] = { [330] = "", [321] = "", [331] = "", [322] = "", [327] = "", [332] = "", [325] = "", [320] = "" },
	[327] = { [331] = "", [321] = "", [333] = "", [328] = "", [323] = "", [322] = "", [326] = "", [332] = "" },
	[328] = { [323] = "", [332] = "", [322] = "", [333] = "", [327] = "" },
	[329] = { [334] = "", [335] = "", [324] = "", [330] = "", [325] = "" },
	[330] = { [334] = "", [331] = "", [335] = "", [324] = "", [329] = "", [336] = "", [326] = "", [325] = "" },
	[331] = { [332] = "", [327] = "", [335] = "", [336] = "", [337] = "", [330] = "", [326] = "", [325] = "" },
	[332] = { [336] = "", [338] = "", [331] = "", [328] = "", [337] = "", [333] = "", [326] = "", [327] = "" },
	[333] = { [328] = "", [337] = "", [332] = "", [338] = "", [327] = "" },
	[334] = { [339] = "", [335] = "", [329] = "", [330] = "", [340] = "" },
	[335] = { [334] = "", [341] = "", [331] = "", [336] = "", [329] = "", [330] = "", [339] = "", [340] = "" },
	[336] = { [331] = "", [341] = "", [335] = "", [342] = "", [337] = "", [330] = "", [332] = "", [340] = "" },
	[337] = { [333] = "", [341] = "", [331] = "", [336] = "", [343] = "", [332] = "", [338] = "", [342] = "" },
	[338] = { [333] = "", [343] = "", [337] = "", [332] = "", [342] = "" },
	[339] = { [334] = "", [345] = "", [344] = "", [335] = "", [340] = "" },
	[340] = { [339] = "", [341] = "", [335] = "", [336] = "", [346] = "", [344] = "", [334] = "", [345] = "" },
	[341] = { [346] = "", [345] = "", [335] = "", [336] = "", [337] = "", [347] = "", [342] = "", [340] = "" },
	[342] = { [346] = "", [341] = "", [343] = "", [336] = "", [337] = "", [348] = "", [338] = "", [347] = "" },
	[343] = { [342] = "", [348] = "", [337] = "", [338] = "", [347] = "" },
	[344] = { [339] = "", [349] = "", [345] = "", [350] = "", [340] = "" },
	[345] = { [339] = "", [341] = "", [349] = "", [350] = "", [351] = "", [344] = "", [346] = "", [340] = "" },
	[346] = { [351] = "", [341] = "", [345] = "", [342] = "", [350] = "", [352] = "", [347] = "", [340] = "" },
	[347] = { [352] = "", [341] = "", [351] = "", [342] = "", [348] = "", [343] = "", [353] = "", [346] = "" },
	[348] = { [352] = "", [353] = "", [342] = "", [343] = "", [347] = "" },
	[349] = { [354] = "", [350] = "", [344] = "", [345] = "", [355] = "" },
	[350] = { [351] = "", [349] = "", [345] = "", [355] = "", [354] = "", [344] = "", [356] = "", [346] = "" },
	[351] = { [346] = "", [357] = "", [345] = "", [350] = "", [355] = "", [352] = "", [356] = "", [347] = "" },
	[352] = { [351] = "", [357] = "", [346] = "", [353] = "", [348] = "", [358] = "", [356] = "", [347] = "" },
	[353] = { [352] = "", [357] = "", [348] = "", [358] = "", [347] = "" },
	[354] = { [360] = "", [349] = "", [355] = "", [350] = "", [359] = "" },
	[355] = { [360] = "", [349] = "", [354] = "", [350] = "", [359] = "", [351] = "", [356] = "", [361] = "" },
	[356] = { [351] = "", [361] = "", [360] = "", [350] = "", [362] = "", [352] = "", [357] = "", [355] = "" },
	[357] = { [351] = "", [353] = "", [361] = "", [363] = "", [362] = "", [358] = "", [356] = "", [352] = "" },
	[358] = { [352] = "", [357] = "", [2727] = "KingBeetle", [362] = "", [363] = "", [353] = "" },
	[359] = { [360] = "", [354] = "", [355] = "" },
	[360] = { [359] = "", [361] = "", [354] = "", [355] = "", [356] = "", [2880] = "" },
	[361] = { [360] = "", [357] = "", [355] = "", [362] = "", [2880] = "", [356] = "", [2879] = "" },
	[362] = { [2880] = "", [361] = "", [357] = "", [363] = "", [358] = "", [356] = "", [2879] = "" },
	[363] = { [362] = "", [357] = "", [358] = "", [2879] = "" },
	[364] = { [368] = "", [369] = "", [365] = "", [2881] = "" },
	[365] = { [369] = "", [2882] = "", [2881] = "", [370] = "", [364] = "", [368] = "", [366] = "" },
	[366] = { [371] = "", [367] = "", [365] = "", [2881] = "", [370] = "", [2882] = "", [369] = "" },
	[367] = { [371] = "", [370] = "", [2883] = "", [366] = "" },
	[368] = { [372] = "", [369] = "", [373] = "", [364] = "", [365] = "" },
	[369] = { [374] = "", [372] = "", [365] = "", [373] = "", [370] = "", [364] = "", [368] = "", [366] = "" },
	[370] = { [374] = "", [369] = "", [365] = "", [373] = "", [375] = "", [367] = "", [371] = "", [366] = "" },
	[371] = { [374] = "", [367] = "", [2883] = "", [375] = "", [370] = "", [2884] = "", [366] = "" },
	[372] = { [369] = "", [373] = "", [377] = "", [376] = "", [368] = "" },
	[373] = {
		[374] = "",
		[377] = "",
		[370] = "",
		[372] = "",
		[369] = "",
		[2885] = "",
		[376] = "",
		[368] = "",
		[378] = "",
	},
	[374] = { [371] = "", [369] = "", [373] = "", [377] = "", [375] = "", [370] = "", [379] = "", [378] = "" },
	[375] = { [374] = "", [2885] = "", [2884] = "", [379] = "", [370] = "", [371] = "", [378] = "" },
	[376] = { [372] = "", [381] = "", [377] = "", [380] = "", [373] = "" },
	[377] = { [372] = "", [380] = "", [381] = "", [382] = "", [374] = "", [376] = "", [373] = "", [378] = "" },
	[378] = { [374] = "", [381] = "", [373] = "", [382] = "", [377] = "", [375] = "", [383] = "", [379] = "" },
	[379] = { [374] = "", [383] = "", [382] = "", [375] = "", [2885] = "", [378] = "" },
	[380] = { [385] = "", [381] = "", [377] = "", [384] = "", [376] = "", [2887] = "" },
	[381] = { [385] = "", [384] = "", [376] = "", [382] = "", [377] = "", [380] = "", [386] = "", [378] = "" },
	[382] = { [385] = "", [379] = "", [381] = "", [386] = "", [377] = "", [383] = "", [378] = "" },
	[383] = { [382] = "", [379] = "", [378] = "" },
	[384] = { [385] = "", [381] = "", [2886] = "", [380] = "", [2887] = "" },
	[385] = { [381] = "", [386] = "", [380] = "", [382] = "", [384] = "" },
	[386] = { [385] = "", [381] = "", [382] = "", [387] = "" },
	[387] = { [386] = "" },
	[388] = { [392] = "", [391] = "", [389] = "" },
	[389] = { [392] = "", [393] = "", [388] = "", [391] = "", [390] = "" },
	[390] = { [2892] = "", [392] = "", [2896] = "", [2895] = "Jump1", [2894] = "", [393] = "", [389] = "" },
	[391] = { [394] = "", [392] = "", [395] = "", [388] = "", [389] = "" },
	[392] = { [394] = "", [390] = "", [396] = "", [393] = "", [395] = "", [388] = "", [391] = "", [389] = "" },
	[393] = { [2895] = "Jump1", [392] = "", [395] = "", [396] = "", [390] = "", [389] = "" },
	[394] = { [392] = "", [398] = "", [395] = "", [397] = "", [391] = "" },
	[395] = { [394] = "", [392] = "", [398] = "", [397] = "", [399] = "", [396] = "", [391] = "", [393] = "" },
	[396] = { [2895] = "Jump1", [392] = "", [398] = "", [395] = "", [399] = "", [393] = "" },
	[397] = { [394] = "", [398] = "", [395] = "" },
	[398] = { [394] = "", [395] = "", [399] = "", [396] = "", [397] = "" },
	[399] = { [395] = "", [396] = "", [398] = "" },
	[400] = { [1485] = "", [401] = "", [412] = "", [413] = "", [1488] = "", [1484] = "" },
	[401] = { [1485] = "", [412] = "", [413] = "", [414] = "", [400] = "", [402] = "" },
	[402] = { [403] = "", [401] = "", [413] = "", [414] = "", [415] = "" },
	[403] = { [402] = "", [404] = "", [416] = "", [414] = "", [415] = "" },
	[404] = { [405] = "", [417] = "", [416] = "", [403] = "", [415] = "" },
	[405] = { [417] = "", [418] = "", [406] = "", [416] = "", [404] = "" },
	[406] = { [419] = "", [417] = "", [418] = "", [405] = "", [407] = "" },
	[407] = { [420] = "", [1587] = "", [418] = "", [406] = "", [408] = "", [419] = "" },
	[408] = { [419] = "", [1587] = "", [407] = "", [420] = "", [1588] = "", [409] = "", [421] = "" },
	[409] = { [422] = "", [1587] = "", [421] = "", [1588] = "", [1589] = "", [420] = "", [408] = "", [410] = "" },
	[410] = {
		[1556] = "",
		[409] = "",
		[1589] = "",
		[411] = "",
		[422] = "",
		[1588] = "",
		[421] = "",
		[423] = "",
		[1586] = "",
	},
	[411] = { [1556] = "", [410] = "", [3195] = "", [1589] = "", [423] = "", [1557] = "", [422] = "" },
	[412] = { [1485] = "", [401] = "", [425] = "", [413] = "", [1488] = "", [1491] = "", [400] = "", [424] = "" },
	[413] = { [425] = "", [401] = "", [412] = "", [402] = "", [426] = "", [414] = "", [400] = "", [424] = "" },
	[414] = { [403] = "", [401] = "", [425] = "", [402] = "", [413] = "", [427] = "", [426] = "", [415] = "" },
	[415] = { [403] = "", [426] = "", [416] = "", [402] = "", [428] = "", [427] = "", [414] = "", [404] = "" },
	[416] = { [403] = "", [417] = "", [429] = "", [405] = "", [428] = "", [427] = "", [415] = "", [404] = "" },
	[417] = { [405] = "", [428] = "", [429] = "", [418] = "", [406] = "", [416] = "", [430] = "", [404] = "" },
	[418] = { [405] = "", [417] = "", [429] = "", [419] = "", [406] = "", [431] = "", [430] = "", [407] = "" },
	[419] = { [420] = "", [430] = "", [408] = "", [418] = "", [406] = "", [432] = "", [431] = "", [407] = "" },
	[420] = { [419] = "", [409] = "", [421] = "", [431] = "", [432] = "", [433] = "", [408] = "", [407] = "" },
	[421] = { [420] = "", [409] = "", [410] = "", [432] = "", [433] = "", [434] = "", [408] = "", [422] = "" },
	[422] = { [411] = "", [409] = "", [421] = "", [435] = "", [433] = "", [434] = "", [423] = "", [410] = "" },
	[423] = {
		[1556] = "",
		[3202] = "",
		[435] = "",
		[3195] = "",
		[434] = "",
		[422] = "",
		[410] = "",
		[3196] = "",
		[411] = "",
	},
	[424] = { [436] = "", [1491] = "", [425] = "", [413] = "", [1488] = "", [1494] = "", [437] = "", [412] = "" },
	[425] = { [438] = "", [436] = "", [412] = "", [413] = "", [414] = "", [437] = "", [426] = "", [424] = "" },
	[426] = { [438] = "", [437] = "", [425] = "", [413] = "", [439] = "", [427] = "", [414] = "", [415] = "" },
	[427] = { [439] = "", [438] = "", [416] = "", [426] = "", [428] = "", [440] = "", [414] = "", [415] = "" },
	[428] = { [439] = "", [417] = "", [441] = "", [429] = "", [440] = "", [427] = "", [416] = "", [415] = "" },
	[429] = { [440] = "", [417] = "", [442] = "", [418] = "", [428] = "", [416] = "", [430] = "", [441] = "" },
	[430] = { [419] = "", [417] = "", [441] = "", [418] = "", [443] = "", [442] = "", [431] = "", [429] = "" },
	[431] = { [419] = "", [444] = "", [420] = "", [418] = "", [432] = "", [442] = "", [430] = "", [443] = "" },
	[432] = { [419] = "", [444] = "", [421] = "", [443] = "", [433] = "", [420] = "", [431] = "", [445] = "" },
	[433] = { [420] = "", [444] = "", [421] = "", [422] = "", [432] = "", [434] = "", [446] = "", [445] = "" },
	[434] = { [422] = "", [445] = "", [421] = "", [435] = "", [433] = "", [423] = "", [447] = "", [446] = "" },
	[435] = { [422] = "", [3202] = "", [423] = "", [434] = "", [447] = "", [446] = "" },
	[436] = { [448] = "", [449] = "", [437] = "", [1494] = "", [1491] = "", [425] = "", [1497] = "", [424] = "" },
	[437] = { [436] = "", [449] = "", [425] = "", [448] = "", [438] = "", [450] = "", [426] = "", [424] = "" },
	[438] = { [439] = "", [449] = "", [425] = "", [427] = "", [451] = "", [450] = "", [426] = "", [437] = "" },
	[439] = { [438] = "", [450] = "", [440] = "", [452] = "", [428] = "", [451] = "", [426] = "", [427] = "" },
	[440] = { [439] = "", [451] = "", [429] = "", [453] = "", [428] = "", [452] = "", [427] = "", [441] = "" },
	[441] = { [452] = "", [428] = "", [454] = "", [442] = "", [453] = "", [440] = "", [430] = "", [429] = "" },
	[442] = { [453] = "", [431] = "", [441] = "", [443] = "", [454] = "", [455] = "", [430] = "", [429] = "" },
	[443] = { [454] = "", [444] = "", [456] = "", [455] = "", [432] = "", [442] = "", [430] = "", [431] = "" },
	[444] = { [445] = "", [433] = "", [456] = "", [457] = "", [432] = "", [455] = "", [431] = "", [443] = "" },
	[445] = { [434] = "", [444] = "", [456] = "", [457] = "", [432] = "", [458] = "", [433] = "", [446] = "" },
	[446] = { [457] = "", [434] = "", [459] = "", [435] = "", [433] = "", [458] = "", [447] = "", [445] = "" },
	[447] = { [3201] = "", [459] = "", [435] = "", [434] = "", [458] = "", [446] = "" },
	[448] = { [436] = "", [449] = "", [461] = "", [1500] = "", [437] = "", [1494] = "", [1497] = "", [460] = "" },
	[449] = { [436] = "", [460] = "", [437] = "", [438] = "", [462] = "", [450] = "", [461] = "", [448] = "" },
	[450] = { [438] = "", [449] = "", [462] = "", [461] = "", [463] = "", [451] = "", [439] = "", [437] = "" },
	[451] = { [438] = "", [464] = "", [462] = "", [440] = "", [463] = "", [450] = "", [452] = "", [439] = "" },
	[452] = { [439] = "", [464] = "", [463] = "", [440] = "", [453] = "", [451] = "", [465] = "", [441] = "" },
	[453] = { [465] = "", [464] = "", [442] = "", [466] = "", [454] = "", [452] = "", [440] = "", [441] = "" },
	[454] = { [465] = "", [443] = "", [467] = "", [455] = "", [466] = "", [442] = "", [453] = "", [441] = "" },
	[455] = { [466] = "", [444] = "", [456] = "", [468] = "", [467] = "", [442] = "", [454] = "", [443] = "" },
	[456] = { [445] = "", [444] = "", [468] = "", [457] = "", [467] = "", [455] = "", [469] = "", [443] = "" },
	[457] = { [468] = "", [444] = "", [456] = "", [469] = "", [470] = "", [458] = "", [446] = "", [445] = "" },
	[458] = { [469] = "", [446] = "", [459] = "", [457] = "", [470] = "", [471] = "", [447] = "", [445] = "" },
	[459] = { [3201] = "", [3203] = "", [470] = "", [471] = "", [458] = "", [447] = "", [446] = "" },
	[460] = { [1500] = "", [449] = "", [472] = "", [461] = "", [1497] = "", [1503] = "", [473] = "", [448] = "" },
	[461] = { [460] = "", [449] = "", [462] = "", [472] = "", [474] = "", [450] = "", [473] = "", [448] = "" },
	[462] = { [474] = "", [449] = "", [461] = "", [451] = "", [463] = "", [450] = "", [473] = "", [475] = "" },
	[463] = { [474] = "", [464] = "", [462] = "", [452] = "", [475] = "", [451] = "", [476] = "", [450] = "" },
	[464] = { [465] = "", [476] = "", [475] = "", [453] = "", [463] = "", [452] = "", [477] = "", [451] = "" },
	[465] = { [476] = "", [464] = "", [454] = "", [478] = "", [453] = "", [477] = "", [466] = "", [452] = "" },
	[466] = { [465] = "", [479] = "", [477] = "", [455] = "", [453] = "", [478] = "", [467] = "", [454] = "" },
	[467] = { [478] = "", [479] = "", [468] = "", [456] = "", [466] = "", [455] = "", [480] = "", [454] = "" },
	[468] = { [457] = "", [479] = "", [456] = "", [469] = "", [480] = "", [455] = "", [467] = "", [481] = "" },
	[469] = { [480] = "", [458] = "", [456] = "", [457] = "", [470] = "", [482] = "", [468] = "", [481] = "" },
	[470] = { [469] = "", [459] = "", [483] = "", [457] = "", [471] = "", [458] = "", [482] = "", [481] = "" },
	[471] = { [3142] = "", [483] = "", [459] = "", [470] = "", [458] = "", [482] = "", [3203] = "" },
	[472] = { [460] = "", [461] = "", [484] = "", [1506] = "", [1500] = "", [1503] = "", [473] = "", [485] = "" },
	[473] = { [460] = "", [486] = "", [472] = "", [484] = "", [462] = "", [474] = "", [485] = "", [461] = "" },
	[474] = { [485] = "", [486] = "", [461] = "", [463] = "", [475] = "", [487] = "", [473] = "", [462] = "" },
	[475] = { [474] = "", [476] = "", [462] = "", [486] = "", [463] = "", [488] = "", [464] = "", [487] = "" },
	[476] = { [465] = "", [464] = "", [489] = "", [487] = "", [475] = "", [488] = "", [477] = "", [463] = "" },
	[477] = { [465] = "", [476] = "", [489] = "", [488] = "", [466] = "", [478] = "", [490] = "", [464] = "" },
	[478] = { [465] = "", [479] = "", [489] = "", [467] = "", [466] = "", [477] = "", [490] = "", [491] = "" },
	[479] = { [467] = "", [492] = "", [468] = "", [480] = "", [466] = "", [478] = "", [490] = "", [491] = "" },
	[480] = { [491] = "", [492] = "", [468] = "", [469] = "", [467] = "", [479] = "", [493] = "", [481] = "" },
	[481] = { [470] = "", [492] = "", [468] = "", [469] = "", [480] = "", [482] = "", [493] = "", [494] = "" },
	[482] = { [494] = "", [471] = "", [483] = "", [469] = "", [470] = "", [495] = "", [493] = "", [481] = "" },
	[483] = { [3142] = "", [494] = "", [470] = "", [482] = "", [471] = "", [495] = "" },
	[484] = { [1509] = "", [497] = "", [472] = "", [1506] = "", [473] = "", [1503] = "", [485] = "", [496] = "" },
	[485] = { [474] = "", [497] = "", [472] = "", [484] = "", [498] = "", [486] = "", [473] = "", [496] = "" },
	[486] = { [474] = "", [497] = "", [487] = "", [499] = "", [475] = "", [498] = "", [485] = "", [473] = "" },
	[487] = { [474] = "", [486] = "", [499] = "", [476] = "", [475] = "", [488] = "", [498] = "", [500] = "" },
	[488] = { [501] = "", [476] = "", [500] = "", [499] = "", [475] = "", [477] = "", [489] = "", [487] = "" },
	[489] = { [501] = "", [476] = "", [500] = "", [502] = "", [478] = "", [477] = "", [490] = "", [488] = "" },
	[490] = { [503] = "", [479] = "", [489] = "", [502] = "", [501] = "", [477] = "", [478] = "", [491] = "" },
	[491] = { [503] = "", [479] = "", [504] = "", [502] = "", [480] = "", [478] = "", [490] = "", [492] = "" },
	[492] = { [504] = "", [479] = "", [505] = "", [503] = "", [480] = "", [481] = "", [493] = "", [491] = "" },
	[493] = { [506] = "", [492] = "", [505] = "", [494] = "", [480] = "", [482] = "", [504] = "", [481] = "" },
	[494] = { [506] = "", [505] = "", [507] = "", [483] = "", [495] = "", [482] = "", [493] = "", [481] = "" },
	[495] = { [506] = "", [483] = "", [494] = "", [482] = "", [3142] = "", [507] = "" },
	[496] = { [509] = "", [497] = "", [484] = "", [1506] = "", [1512] = "", [1509] = "", [485] = "" },
	[497] = { [509] = "", [486] = "", [484] = "", [498] = "", [510] = "", [485] = "", [496] = "" },
	[498] = { [509] = "", [497] = "", [499] = "", [511] = "", [487] = "", [510] = "", [485] = "", [486] = "" },
	[499] = { [512] = "", [486] = "", [487] = "", [511] = "", [510] = "", [488] = "", [498] = "", [500] = "" },
	[500] = { [512] = "", [489] = "", [499] = "", [511] = "", [488] = "", [501] = "", [487] = "" },
	[501] = { [512] = "", [514] = "", [500] = "", [502] = "", [488] = "", [490] = "", [489] = "" },
	[502] = { [501] = "", [515] = "", [489] = "", [514] = "", [503] = "", [490] = "", [491] = "" },
	[503] = { [504] = "", [515] = "", [514] = "", [502] = "", [492] = "", [516] = "", [490] = "", [491] = "" },
	[504] = { [503] = "", [492] = "", [505] = "", [516] = "", [517] = "", [493] = "", [491] = "" },
	[505] = { [504] = "", [517] = "", [516] = "", [518] = "", [494] = "", [506] = "", [493] = "", [492] = "" },
	[506] = { [517] = "", [519] = "", [505] = "", [494] = "", [518] = "", [507] = "", [493] = "", [495] = "" },
	[507] = { [506] = "", [519] = "", [494] = "", [518] = "", [495] = "" },
	[509] = { [497] = "", [520] = "", [522] = "", [521] = "", [510] = "", [498] = "", [496] = "" },
	[510] = { [509] = "", [522] = "", [499] = "", [511] = "", [523] = "", [521] = "", [498] = "", [497] = "" },
	[511] = { [512] = "", [522] = "", [499] = "", [500] = "", [523] = "", [510] = "", [498] = "", [524] = "" },
	[512] = { [501] = "", [523] = "", [500] = "", [511] = "", [524] = "", [499] = "" },
	[514] = { [501] = "", [515] = "", [525] = "", [502] = "", [527] = "", [503] = "", [526] = "" },
	[515] = { [503] = "", [514] = "", [502] = "", [526] = "", [527] = "" },
	[516] = { [503] = "", [505] = "", [517] = "", [529] = "", [527] = "", [528] = "", [504] = "" },
	[517] = { [504] = "", [529] = "", [505] = "", [516] = "", [530] = "", [506] = "", [528] = "", [518] = "" },
	[518] = { [506] = "", [517] = "", [505] = "", [530] = "", [529] = "", [507] = "", [519] = "", [531] = "" },
	[519] = { [506] = "", [507] = "", [518] = "", [3275] = "", [530] = "", [531] = "" },
	[520] = { [533] = "", [521] = "", [532] = "", [1512] = "", [1514] = "", [1515] = "", [509] = "" },
	[521] = { [533] = "", [522] = "", [520] = "", [532] = "", [534] = "", [510] = "", [509] = "" },
	[522] = { [509] = "", [521] = "", [533] = "", [511] = "", [523] = "", [510] = "", [535] = "", [534] = "" },
	[523] = { [536] = "", [522] = "", [534] = "", [511] = "", [535] = "", [510] = "", [524] = "", [512] = "" },
	[524] = { [536] = "", [535] = "", [511] = "", [523] = "", [525] = "", [537] = "", [512] = "" },
	[525] = { [536] = "", [514] = "", [526] = "", [538] = "", [524] = "", [537] = "" },
	[526] = { [527] = "", [515] = "", [514] = "", [539] = "", [525] = "", [538] = "", [537] = "" },
	[527] = { [516] = "", [515] = "", [539] = "", [540] = "", [526] = "", [538] = "", [528] = "", [514] = "" },
	[528] = { [517] = "", [539] = "", [516] = "", [541] = "", [527] = "", [529] = "", [540] = "" },
	[529] = { [540] = "", [517] = "", [518] = "", [516] = "", [541] = "", [542] = "", [528] = "", [530] = "" },
	[530] = { [543] = "", [529] = "", [519] = "", [518] = "", [541] = "", [517] = "", [542] = "", [531] = "" },
	[531] = { [519] = "", [3275] = "", [518] = "", [3299] = "", [542] = "", [543] = "", [530] = "" },
	[532] = { [533] = "", [521] = "", [544] = "", [545] = "", [1515] = "", [520] = "" },
	[533] = { [544] = "", [521] = "", [520] = "", [545] = "", [522] = "", [546] = "", [534] = "", [532] = "" },
	[534] = { [533] = "", [522] = "", [545] = "", [546] = "", [535] = "", [523] = "", [547] = "", [521] = "" },
	[535] = { [536] = "", [534] = "", [524] = "", [546] = "", [547] = "", [523] = "", [548] = "", [522] = "" },
	[536] = { [547] = "", [549] = "", [525] = "", [537] = "", [535] = "", [523] = "", [524] = "", [548] = "" },
	[537] = { [536] = "", [549] = "", [548] = "", [526] = "", [525] = "", [538] = "", [524] = "", [550] = "" },
	[538] = { [527] = "", [549] = "", [539] = "", [526] = "", [525] = "", [551] = "", [537] = "", [550] = "" },
	[539] = { [550] = "", [527] = "", [552] = "", [540] = "", [526] = "", [538] = "", [528] = "", [551] = "" },
	[540] = { [551] = "", [529] = "", [539] = "", [552] = "", [541] = "", [527] = "", [528] = "", [553] = "" },
	[541] = { [552] = "", [529] = "", [530] = "", [540] = "", [553] = "", [554] = "", [528] = "", [542] = "" },
	[542] = { [553] = "", [554] = "", [529] = "", [530] = "", [541] = "", [555] = "", [543] = "", [531] = "" },
	[543] = { [542] = "", [3275] = "", [530] = "", [555] = "", [3299] = "", [554] = "", [531] = "" },
	[544] = { [533] = "", [556] = "", [532] = "", [545] = "", [557] = "" },
	[545] = { [533] = "", [558] = "", [544] = "", [546] = "", [556] = "", [534] = "", [557] = "", [532] = "" },
	[546] = { [533] = "", [558] = "", [557] = "", [545] = "", [547] = "", [535] = "", [559] = "", [534] = "" },
	[547] = { [536] = "", [534] = "", [558] = "", [546] = "", [559] = "", [535] = "", [548] = "", [560] = "" },
	[548] = { [536] = "", [549] = "", [559] = "", [535] = "", [547] = "", [561] = "", [537] = "", [560] = "" },
	[549] = { [536] = "", [561] = "", [537] = "", [550] = "", [562] = "", [538] = "", [548] = "", [560] = "" },
	[550] = { [561] = "", [549] = "", [539] = "", [551] = "", [563] = "", [538] = "", [537] = "", [562] = "" },
	[551] = { [562] = "", [540] = "", [539] = "", [552] = "", [563] = "", [538] = "", [550] = "", [564] = "" },
	[552] = { [563] = "", [541] = "", [539] = "", [540] = "", [553] = "", [551] = "", [565] = "", [564] = "" },
	[553] = { [564] = "", [554] = "", [565] = "", [540] = "", [541] = "", [542] = "", [566] = "", [552] = "" },
	[554] = { [542] = "", [566] = "", [565] = "", [553] = "", [543] = "", [555] = "", [541] = "" },
	[555] = { [543] = "", [566] = "", [542] = "", [554] = "" },
	[556] = { [557] = "", [545] = "", [569] = "", [568] = "", [544] = "" },
	[557] = { [568] = "", [556] = "", [544] = "", [545] = "", [569] = "", [546] = "", [570] = "", [558] = "" },
	[558] = { [569] = "", [547] = "", [557] = "", [545] = "", [559] = "", [571] = "", [570] = "", [546] = "" },
	[559] = { [570] = "", [558] = "", [547] = "", [546] = "", [571] = "", [572] = "", [548] = "", [560] = "" },
	[560] = { [571] = "", [561] = "", [549] = "", [573] = "", [559] = "", [572] = "", [548] = "", [547] = "" },
	[561] = { [572] = "", [549] = "", [550] = "", [574] = "", [562] = "", [573] = "", [548] = "", [560] = "" },
	[562] = { [573] = "", [561] = "", [574] = "", [549] = "", [563] = "", [551] = "", [550] = "", [575] = "" },
	[563] = { [552] = "", [574] = "", [576] = "", [564] = "", [562] = "", [551] = "", [550] = "", [575] = "" },
	[564] = { [576] = "", [553] = "", [565] = "", [552] = "", [563] = "", [551] = "", [577] = "", [575] = "" },
	[565] = { [576] = "", [554] = "", [566] = "", [552] = "", [577] = "", [578] = "", [553] = "", [564] = "" },
	[566] = { [554] = "", [565] = "", [577] = "", [553] = "", [578] = "", [555] = "", [579] = "" },
	[568] = { [556] = "", [581] = "", [569] = "", [580] = "", [557] = "" },
	[569] = { [580] = "", [556] = "", [581] = "", [570] = "", [568] = "", [558] = "", [582] = "", [557] = "" },
	[570] = { [581] = "", [558] = "", [557] = "", [559] = "", [569] = "", [583] = "", [582] = "", [571] = "" },
	[571] = { [584] = "", [558] = "", [559] = "", [570] = "", [583] = "", [572] = "", [582] = "", [560] = "" },
	[572] = { [585] = "", [561] = "", [583] = "", [573] = "", [571] = "", [584] = "", [559] = "", [560] = "" },
	[573] = { [585] = "", [561] = "", [584] = "", [586] = "", [574] = "", [572] = "", [562] = "", [560] = "" },
	[574] = { [585] = "", [561] = "", [587] = "", [586] = "", [563] = "", [573] = "", [562] = "", [575] = "" },
	[575] = { [586] = "", [574] = "", [564] = "", [576] = "", [563] = "", [588] = "", [562] = "", [587] = "" },
	[576] = { [587] = "", [589] = "", [565] = "", [564] = "", [588] = "", [577] = "", [563] = "", [575] = "" },
	[577] = { [588] = "", [589] = "", [565] = "", [564] = "", [590] = "", [578] = "", [566] = "", [576] = "" },
	[578] = { [579] = "", [589] = "", [565] = "", [591] = "", [590] = "", [577] = "", [566] = "" },
	[579] = { [566] = "", [591] = "", [590] = "", [578] = "" },
	[580] = { [592] = "", [581] = "", [568] = "", [569] = "", [593] = "" },
	[581] = { [582] = "", [592] = "", [594] = "", [570] = "", [568] = "", [569] = "", [580] = "", [593] = "" },
	[582] = { [583] = "", [571] = "", [581] = "", [570] = "", [569] = "", [595] = "", [594] = "", [593] = "" },
	[583] = { [594] = "", [572] = "", [596] = "", [570] = "", [595] = "", [584] = "", [582] = "", [571] = "" },
	[584] = { [585] = "", [595] = "", [573] = "", [597] = "", [583] = "", [572] = "", [596] = "", [571] = "" },
	[585] = { [596] = "", [574] = "", [572] = "", [586] = "", [597] = "", [573] = "", [598] = "", [584] = "" },
	[586] = { [585] = "", [574] = "", [599] = "", [597] = "", [575] = "", [573] = "", [598] = "", [587] = "" },
	[587] = { [600] = "", [574] = "", [599] = "", [586] = "", [588] = "", [576] = "", [598] = "", [575] = "" },
	[588] = { [577] = "", [589] = "", [599] = "", [576] = "", [601] = "", [600] = "", [587] = "", [575] = "" },
	[589] = { [600] = "", [590] = "", [602] = "", [576] = "", [588] = "", [578] = "", [577] = "", [601] = "" },
	[590] = { [579] = "", [589] = "", [601] = "", [591] = "", [602] = "", [578] = "", [603] = "", [577] = "" },
	[591] = { [579] = "", [590] = "", [603] = "", [602] = "", [578] = "" },
	[592] = { [604] = "", [581] = "", [605] = "", [580] = "", [593] = "" },
	[593] = { [604] = "", [592] = "", [581] = "", [606] = "", [582] = "", [594] = "", [580] = "", [605] = "" },
	[594] = { [607] = "", [605] = "", [581] = "", [606] = "", [595] = "", [583] = "", [582] = "", [593] = "" },
	[595] = { [607] = "", [608] = "", [596] = "", [606] = "", [583] = "", [584] = "", [594] = "", [582] = "" },
	[596] = { [585] = "", [607] = "", [609] = "", [597] = "", [595] = "", [584] = "", [583] = "", [608] = "" },
	[597] = { [585] = "", [610] = "", [609] = "", [586] = "", [608] = "", [584] = "", [596] = "", [598] = "" },
	[598] = { [585] = "", [609] = "", [599] = "", [586] = "", [611] = "", [597] = "", [610] = "", [587] = "" },
	[599] = { [610] = "", [612] = "", [611] = "", [586] = "", [588] = "", [600] = "", [598] = "", [587] = "" },
	[600] = { [611] = "", [589] = "", [599] = "", [613] = "", [588] = "", [601] = "", [612] = "", [587] = "" },
	[601] = { [602] = "", [589] = "", [590] = "", [600] = "", [588] = "", [614] = "", [612] = "", [613] = "" },
	[602] = { [613] = "", [589] = "", [591] = "", [615] = "", [601] = "", [603] = "", [590] = "", [614] = "" },
	[603] = {
		[2541] = "",
		[591] = "",
		[590] = "",
		[2551] = "",
		[2531] = "",
		[615] = "",
		[2522] = "",
		[2540] = "",
		[602] = "",
		[614] = "",
	},
	[604] = { [592] = "", [617] = "", [593] = "", [616] = "", [605] = "" },
	[605] = { [616] = "", [604] = "", [592] = "", [606] = "", [617] = "", [618] = "", [594] = "", [593] = "" },
	[606] = { [607] = "", [617] = "", [605] = "", [618] = "", [595] = "", [619] = "", [594] = "", [593] = "" },
	[607] = { [618] = "", [596] = "", [620] = "", [606] = "", [595] = "", [619] = "", [594] = "", [608] = "" },
	[608] = { [607] = "", [619] = "", [609] = "", [597] = "", [595] = "", [621] = "", [596] = "", [620] = "" },
	[609] = { [620] = "", [598] = "", [622] = "", [610] = "", [608] = "", [621] = "", [596] = "", [597] = "" },
	[610] = { [621] = "", [599] = "", [609] = "", [623] = "", [622] = "", [597] = "", [598] = "", [611] = "" },
	[611] = { [622] = "", [600] = "", [599] = "", [624] = "", [623] = "", [612] = "", [598] = "", [610] = "" },
	[612] = { [623] = "", [624] = "", [599] = "", [600] = "", [601] = "", [613] = "", [625] = "", [611] = "" },
	[613] = { [624] = "", [602] = "", [626] = "", [600] = "", [601] = "", [614] = "", [612] = "", [625] = "" },
	[614] = { [625] = "", [615] = "", [602] = "", [613] = "", [601] = "", [603] = "", [626] = "", [627] = "" },
	[615] = { [2531] = "", [602] = "", [2540] = "", [2549] = "", [614] = "", [603] = "", [626] = "", [627] = "" },
	[616] = { [604] = "", [629] = "", [617] = "", [628] = "", [605] = "" },
	[617] = { [628] = "", [604] = "", [606] = "", [618] = "", [629] = "", [630] = "", [616] = "", [605] = "" },
	[618] = { [607] = "", [630] = "", [629] = "", [606] = "", [617] = "", [619] = "", [631] = "", [605] = "" },
	[619] = { [607] = "", [630] = "", [632] = "", [606] = "", [608] = "", [631] = "", [620] = "", [618] = "" },
	[620] = { [607] = "", [609] = "", [633] = "", [631] = "", [608] = "", [619] = "", [632] = "", [621] = "" },
	[621] = { [632] = "", [610] = "", [609] = "", [634] = "", [608] = "", [622] = "", [620] = "", [633] = "" },
	[622] = { [633] = "", [611] = "", [609] = "", [623] = "", [634] = "", [621] = "", [610] = "", [635] = "" },
	[623] = { [634] = "", [612] = "", [611] = "", [624] = "", [622] = "", [610] = "", [635] = "" },
	[624] = { [623] = "", [625] = "", [611] = "", [613] = "", [637] = "", [612] = "", [635] = "" },
	[625] = { [638] = "", [626] = "", [613] = "", [614] = "", [637] = "", [612] = "", [624] = "" },
	[626] = { [638] = "", [615] = "", [613] = "", [614] = "", [637] = "", [625] = "", [627] = "" },
	[627] = { [638] = "", [2540] = "", [2549] = "", [2548] = "", [615] = "", [2531] = "", [626] = "", [614] = "" },
	[628] = { [629] = "", [616] = "", [617] = "" },
	[629] = { [630] = "", [618] = "", [617] = "", [628] = "", [616] = "" },
	[630] = { [618] = "", [629] = "", [619] = "", [617] = "", [631] = "" },
	[631] = { [630] = "", [618] = "", [619] = "", [632] = "", [620] = "" },
	[632] = { [633] = "", [631] = "", [619] = "", [620] = "", [621] = "" },
	[633] = { [622] = "", [634] = "", [621] = "", [632] = "", [620] = "" },
	[634] = { [633] = "", [622] = "", [621] = "", [623] = "", [635] = "" },
	[635] = { [624] = "", [622] = "", [623] = "", [634] = "" },
	[637] = { [638] = "", [624] = "", [625] = "", [626] = "" },
	[638] = { [627] = "", [625] = "", [637] = "", [626] = "" },
	[640] = { [318] = "", [650] = "", [313] = "", [641] = "", [308] = "", [651] = "" },
	[641] = { [642] = "", [650] = "", [652] = "", [640] = "", [651] = "" },
	[642] = { [2861] = "", [2381] = "", [641] = "", [643] = "", [651] = "", [653] = "", [652] = "" },
	[643] = { [2860] = "", [2381] = "", [642] = "", [653] = "", [2382] = "", [652] = "", [654] = "", [644] = "" },
	[644] = { [2860] = "", [655] = "", [654] = "", [653] = "", [643] = "", [2383] = "", [645] = "", [2382] = "" },
	[645] = { [655] = "", [654] = "", [646] = "", [2383] = "", [2384] = "", [656] = "", [644] = "" },
	[646] = { [655] = "", [647] = "", [657] = "", [2385] = "", [2384] = "", [656] = "", [645] = "" },
	[647] = { [646] = "", [658] = "", [657] = "", [2386] = "", [2385] = "", [656] = "", [648] = "" },
	[648] = { [659] = "", [647] = "", [657] = "", [658] = "", [649] = "", [2386] = "" },
	[649] = { [659] = "", [658] = "", [648] = "" },
	[650] = { [313] = "", [318] = "", [323] = "", [641] = "", [661] = "", [660] = "", [640] = "", [651] = "" },
	[651] = { [660] = "", [662] = "", [642] = "", [641] = "", [661] = "", [650] = "", [640] = "", [652] = "" },
	[652] = { [661] = "", [662] = "", [642] = "", [641] = "", [643] = "", [653] = "", [663] = "", [651] = "" },
	[653] = {
		[664] = "",
		[654] = "",
		[2860] = "",
		[663] = "",
		[662] = "",
		[643] = "",
		[642] = "",
		[644] = "",
		[652] = "",
	},
	[654] = {
		[664] = "",
		[655] = "",
		[653] = "",
		[645] = "",
		[665] = "",
		[643] = "",
		[2860] = "",
		[663] = "",
		[644] = "",
	},
	[655] = { [664] = "", [646] = "", [654] = "", [666] = "", [656] = "", [665] = "", [645] = "", [644] = "" },
	[656] = { [646] = "", [655] = "", [647] = "", [657] = "", [667] = "", [666] = "", [645] = "", [665] = "" },
	[657] = { [666] = "", [646] = "", [647] = "", [668] = "", [667] = "", [658] = "", [656] = "", [648] = "" },
	[658] = { [659] = "", [667] = "", [647] = "", [657] = "", [669] = "", [668] = "", [649] = "", [648] = "" },
	[659] = { [658] = "", [668] = "", [669] = "", [649] = "", [648] = "" },
	[660] = { [328] = "", [318] = "", [323] = "", [650] = "", [661] = "", [670] = "", [671] = "", [651] = "" },
	[661] = { [670] = "", [672] = "", [652] = "", [650] = "", [660] = "", [662] = "", [671] = "", [651] = "" },
	[662] = { [671] = "", [672] = "", [673] = "", [653] = "", [661] = "", [652] = "", [663] = "", [651] = "" },
	[663] = { [664] = "", [672] = "", [654] = "", [653] = "", [673] = "", [674] = "", [662] = "", [652] = "" },
	[664] = { [674] = "", [655] = "", [654] = "", [653] = "", [673] = "", [675] = "", [663] = "", [665] = "" },
	[665] = { [664] = "", [655] = "", [654] = "", [674] = "", [656] = "", [676] = "", [666] = "", [675] = "" },
	[666] = { [676] = "", [655] = "", [675] = "", [657] = "", [677] = "", [667] = "", [656] = "", [665] = "" },
	[667] = { [677] = "", [676] = "", [658] = "", [657] = "", [678] = "", [668] = "", [656] = "", [666] = "" },
	[668] = { [678] = "", [677] = "", [658] = "", [657] = "", [669] = "", [659] = "", [667] = "", [679] = "" },
	[669] = { [659] = "", [658] = "", [668] = "", [679] = "", [678] = "" },
	[670] = { [681] = "", [333] = "", [323] = "", [671] = "", [660] = "", [328] = "", [661] = "", [680] = "" },
	[671] = { [681] = "", [672] = "", [680] = "", [670] = "", [660] = "", [661] = "", [682] = "", [662] = "" },
	[672] = { [681] = "", [682] = "", [683] = "", [671] = "", [661] = "", [673] = "", [663] = "", [662] = "" },
	[673] = { [674] = "", [672] = "", [664] = "", [682] = "", [683] = "", [684] = "", [663] = "", [662] = "" },
	[674] = { [664] = "", [683] = "", [665] = "", [685] = "", [673] = "", [684] = "", [663] = "", [675] = "" },
	[675] = { [674] = "", [676] = "", [666] = "", [686] = "", [684] = "", [664] = "", [685] = "", [665] = "" },
	[676] = { [677] = "", [685] = "", [667] = "", [687] = "", [686] = "", [675] = "", [666] = "", [665] = "" },
	[677] = { [687] = "", [686] = "", [676] = "", [668] = "", [678] = "", [688] = "", [666] = "", [667] = "" },
	[678] = { [677] = "", [687] = "", [669] = "", [668] = "", [689] = "", [688] = "", [667] = "", [679] = "" },
	[679] = { [678] = "", [668] = "", [689] = "", [688] = "", [669] = "" },
	[680] = { [681] = "", [690] = "", [333] = "", [670] = "", [338] = "", [328] = "", [691] = "", [671] = "" },
	[681] = { [680] = "", [672] = "", [690] = "", [670] = "", [682] = "", [692] = "", [691] = "", [671] = "" },
	[682] = { [681] = "", [672] = "", [673] = "", [671] = "", [683] = "", [692] = "", [691] = "", [693] = "" },
	[683] = { [694] = "", [672] = "", [692] = "", [682] = "", [673] = "", [693] = "", [674] = "", [684] = "" },
	[684] = { [694] = "", [674] = "", [683] = "", [695] = "", [673] = "", [693] = "", [685] = "", [675] = "" },
	[685] = { [695] = "", [694] = "", [676] = "", [696] = "", [684] = "", [674] = "", [686] = "", [675] = "" },
	[686] = { [676] = "", [695] = "", [677] = "", [697] = "", [687] = "", [696] = "", [685] = "", [675] = "" },
	[687] = { [676] = "", [696] = "", [678] = "", [697] = "", [698] = "", [688] = "", [686] = "", [677] = "" },
	[688] = { [677] = "", [697] = "", [678] = "", [699] = "", [689] = "", [698] = "", [679] = "", [687] = "" },
	[689] = { [678] = "", [699] = "", [688] = "", [679] = "", [698] = "" },
	[690] = { [680] = "", [701] = "", [700] = "", [343] = "", [338] = "", [333] = "", [691] = "", [681] = "" },
	[691] = { [680] = "", [701] = "", [702] = "", [682] = "", [700] = "", [692] = "", [681] = "", [690] = "" },
	[692] = { [681] = "", [701] = "", [702] = "", [682] = "", [703] = "", [693] = "", [691] = "", [683] = "" },
	[693] = { [694] = "", [684] = "", [702] = "", [682] = "", [703] = "", [692] = "", [683] = "", [704] = "" },
	[694] = { [695] = "", [703] = "", [705] = "", [684] = "", [683] = "", [693] = "", [685] = "", [704] = "" },
	[695] = { [694] = "", [696] = "", [705] = "", [686] = "", [684] = "", [706] = "", [685] = "", [704] = "" },
	[696] = { [706] = "", [705] = "", [707] = "", [697] = "", [687] = "", [695] = "", [685] = "", [686] = "" },
	[697] = { [687] = "", [706] = "", [707] = "", [688] = "", [686] = "", [698] = "", [696] = "", [708] = "" },
	[698] = { [687] = "", [709] = "", [707] = "", [697] = "", [689] = "", [688] = "", [699] = "", [708] = "" },
	[699] = { [709] = "", [689] = "", [698] = "", [688] = "", [708] = "" },
	[700] = { [710] = "", [701] = "", [343] = "", [711] = "", [348] = "", [338] = "", [691] = "", [690] = "" },
	[701] = { [710] = "", [690] = "", [700] = "", [711] = "", [712] = "", [692] = "", [691] = "", [702] = "" },
	[702] = { [713] = "", [701] = "", [693] = "", [711] = "", [703] = "", [692] = "", [691] = "", [712] = "" },
	[703] = { [694] = "", [712] = "", [702] = "", [714] = "", [692] = "", [693] = "", [713] = "", [704] = "" },
	[704] = { [694] = "", [715] = "", [705] = "", [713] = "", [703] = "", [693] = "", [714] = "", [695] = "" },
	[705] = { [694] = "", [715] = "", [716] = "", [714] = "", [695] = "", [706] = "", [696] = "", [704] = "" },
	[706] = { [695] = "", [715] = "", [705] = "", [697] = "", [716] = "", [707] = "", [696] = "", [717] = "" },
	[707] = { [706] = "", [708] = "", [716] = "", [697] = "", [718] = "", [698] = "", [696] = "", [717] = "" },
	[708] = { [709] = "", [699] = "", [707] = "", [697] = "", [718] = "", [698] = "", [719] = "", [717] = "" },
	[709] = { [699] = "", [718] = "", [698] = "", [719] = "", [708] = "" },
	[710] = { [721] = "", [701] = "", [700] = "", [711] = "", [720] = "" },
	[711] = { [721] = "", [701] = "", [700] = "", [720] = "", [702] = "", [712] = "", [722] = "", [710] = "" },
	[712] = { [721] = "", [701] = "", [702] = "", [711] = "", [703] = "", [723] = "", [722] = "", [713] = "" },
	[713] = { [722] = "", [712] = "", [723] = "", [702] = "", [703] = "", [724] = "", [714] = "", [704] = "" },
	[714] = { [723] = "", [715] = "", [705] = "", [725] = "", [703] = "", [724] = "", [713] = "", [704] = "" },
	[715] = { [706] = "", [716] = "", [705] = "", [725] = "", [726] = "", [724] = "", [714] = "", [704] = "" },
	[716] = { [706] = "", [715] = "", [705] = "", [726] = "", [725] = "", [707] = "", [727] = "", [717] = "" },
	[717] = { [706] = "", [707] = "", [716] = "", [726] = "", [718] = "", [728] = "", [727] = "", [708] = "" },
	[718] = { [728] = "", [717] = "", [707] = "", [719] = "", [729] = "", [709] = "", [727] = "", [708] = "" },
	[719] = { [728] = "", [729] = "", [709] = "", [718] = "", [708] = "" },
	[720] = { [721] = "", [730] = "", [731] = "", [711] = "", [710] = "" },
	[721] = { [720] = "", [712] = "", [730] = "", [711] = "", [732] = "", [710] = "", [722] = "", [731] = "" },
	[722] = { [721] = "", [712] = "", [723] = "", [711] = "", [731] = "", [713] = "", [732] = "", [733] = "" },
	[723] = { [732] = "", [712] = "", [733] = "", [714] = "", [713] = "", [724] = "", [722] = "", [734] = "" },
	[724] = { [733] = "", [715] = "", [723] = "", [725] = "", [735] = "", [713] = "", [714] = "", [734] = "" },
	[725] = { [736] = "", [715] = "", [716] = "", [726] = "", [734] = "", [724] = "", [714] = "", [735] = "" },
	[726] = { [736] = "", [715] = "", [716] = "", [725] = "", [735] = "", [717] = "", [727] = "", [737] = "" },
	[727] = { [728] = "", [736] = "", [716] = "", [726] = "", [718] = "", [738] = "", [737] = "", [717] = "" },
	[728] = { [738] = "", [737] = "", [729] = "", [719] = "", [718] = "", [727] = "", [717] = "" },
	[729] = { [728] = "", [719] = "", [718] = "", [738] = "" },
	[730] = { [720] = "", [731] = "", [741] = "", [721] = "", [740] = "", [2879] = "" },
	[731] = { [720] = "", [740] = "", [730] = "", [742] = "", [741] = "", [722] = "", [732] = "", [721] = "" },
	[732] = { [721] = "", [723] = "", [733] = "", [731] = "", [741] = "", [743] = "", [722] = "", [742] = "" },
	[733] = { [743] = "", [744] = "", [723] = "", [742] = "", [732] = "", [724] = "", [722] = "", [734] = "" },
	[734] = { [723] = "", [744] = "", [733] = "", [725] = "", [745] = "", [724] = "", [743] = "", [735] = "" },
	[735] = { [736] = "", [745] = "", [746] = "", [725] = "", [744] = "", [724] = "", [726] = "", [734] = "" },
	[736] = { [726] = "", [745] = "", [746] = "", [725] = "", [747] = "", [737] = "", [727] = "", [735] = "" },
	[737] = { [736] = "", [746] = "", [747] = "", [726] = "", [748] = "", [728] = "", [727] = "", [738] = "" },
	[738] = { [728] = "", [729] = "", [747] = "", [748] = "", [727] = "", [737] = "" },
	[740] = {
		[352] = "",
		[357] = "",
		[363] = "",
		[2879] = "",
		[751] = "",
		[730] = "",
		[731] = "",
		[741] = "",
		[750] = "",
	},
	[741] = { [751] = "", [742] = "", [730] = "", [731] = "", [732] = "", [750] = "", [740] = "" },
	[742] = { [733] = "", [753] = "", [731] = "", [741] = "", [743] = "", [732] = "", [752] = "" },
	[743] = { [752] = "", [744] = "", [733] = "", [742] = "", [754] = "", [753] = "", [732] = "", [734] = "" },
	[744] = { [753] = "", [745] = "", [733] = "", [755] = "", [754] = "", [735] = "", [743] = "", [734] = "" },
	[745] = { [736] = "", [744] = "", [746] = "", [755] = "", [754] = "", [756] = "", [735] = "", [734] = "" },
	[746] = { [736] = "", [745] = "", [747] = "", [755] = "", [737] = "", [756] = "", [757] = "", [735] = "" },
	[747] = { [736] = "", [756] = "", [746] = "", [738] = "", [748] = "", [757] = "", [758] = "", [737] = "" },
	[748] = { [738] = "", [757] = "", [747] = "", [758] = "", [737] = "" },
	[750] = { [751] = "", [741] = "", [363] = "", [740] = "", [2879] = "" },
	[751] = { [760] = "", [2862] = "", [741] = "", [750] = "", [740] = "", [752] = "" },
	[752] = { [751] = "", [760] = "", [753] = "", [742] = "", [761] = "", [743] = "", [2862] = "" },
	[753] = { [744] = "", [761] = "", [742] = "", [754] = "", [2863] = "", [743] = "", [752] = "" },
	[754] = { [744] = "", [753] = "", [755] = "", [2863] = "", [743] = "", [745] = "" },
	[755] = { [745] = "", [746] = "", [754] = "", [756] = "", [744] = "" },
	[756] = { [745] = "", [746] = "", [755] = "", [757] = "", [747] = "" },
	[757] = { [746] = "", [748] = "", [756] = "", [758] = "", [747] = "" },
	[758] = { [747] = "", [748] = "", [757] = "" },
	[760] = { [751] = "", [761] = "", [762] = "", [2862] = "", [752] = "", [763] = "" },
	[761] = { [2864] = "", [760] = "", [753] = "", [2862] = "", [762] = "", [2863] = "", [752] = "", [763] = "" },
	[762] = { [760] = "", [765] = "", [761] = "", [763] = "", [764] = "" },
	[763] = { [761] = "", [765] = "", [762] = "", [2864] = "", [760] = "", [764] = "" },
	[764] = { [766] = "", [765] = "", [762] = "", [767] = "", [763] = "" },
	[765] = { [766] = "", [764] = "", [762] = "", [767] = "", [763] = "" },
	[766] = { [765] = "", [769] = "", [768] = "", [767] = "", [764] = "" },
	[767] = { [766] = "", [765] = "", [769] = "", [768] = "", [764] = "" },
	[768] = { [766] = "", [769] = "", [767] = "", [771] = "", [770] = "" },
	[769] = { [766] = "", [768] = "", [770] = "", [767] = "", [771] = "" },
	[770] = { [769] = "", [768] = "", [772] = "", [773] = "", [771] = "" },
	[771] = { [770] = "", [769] = "", [768] = "", [772] = "", [773] = "" },
	[772] = { [774] = "", [770] = "", [771] = "", [773] = "", [775] = "" },
	[773] = { [771] = "", [774] = "", [770] = "", [772] = "", [775] = "" },
	[774] = { [772] = "", [775] = "", [773] = "" },
	[775] = { [772] = "", [773] = "", [774] = "" },
	[776] = { [779] = "", [761] = "", [765] = "", [2863] = "", [777] = "", [778] = "", [763] = "" },
	[777] = { [776] = "", [2878] = "", [2874] = "", [778] = "", [2863] = "", [779] = "" },
	[778] = { [779] = "", [765] = "", [780] = "", [781] = "", [777] = "", [767] = "", [776] = "" },
	[779] = { [776] = "", [2878] = "", [780] = "", [781] = "", [778] = "", [777] = "" },
	[780] = { [782] = "", [769] = "", [767] = "", [781] = "", [778] = "", [783] = "", [779] = "" },
	[781] = { [779] = "", [780] = "", [782] = "", [778] = "", [783] = "" },
	[782] = { [771] = "", [769] = "", [780] = "", [781] = "", [783] = "" },
	[783] = { [782] = "", [780] = "", [781] = "" },
	[786] = { [789] = "", [779] = "", [781] = "", [777] = "", [787] = "", [788] = "" },
	[787] = { [789] = "", [786] = "", [788] = "" },
	[788] = { [779] = "", [790] = "", [781] = "", [787] = "", [783] = "", [786] = "", [791] = "", [789] = "" },
	[789] = { [790] = "", [787] = "", [788] = "", [786] = "", [791] = "" },
	[790] = { [789] = "", [781] = "", [793] = "", [788] = "", [792] = "", [791] = "", [783] = "" },
	[791] = { [789] = "", [790] = "", [793] = "", [788] = "", [792] = "" },
	[792] = { [790] = "", [783] = "", [793] = "", [791] = "" },
	[793] = { [792] = "", [790] = "", [791] = "" },
	[794] = { [798] = "", [797] = "", [786] = "", [791] = "", [789] = "", [795] = "", [787] = "", [788] = "" },
	[795] = { [798] = "", [799] = "", [796] = "", [789] = "", [787] = "", [797] = "", [794] = "" },
	[796] = { [798] = "", [795] = "", [799] = "" },
	[797] = {
		[789] = "",
		[790] = "",
		[787] = "",
		[793] = "",
		[794] = "",
		[800] = "",
		[791] = "",
		[798] = "",
		[788] = "",
		[795] = "",
	},
	[798] = { [800] = "", [797] = "", [796] = "", [802] = "", [795] = "", [799] = "", [794] = "" },
	[799] = { [798] = "", [802] = "", [796] = "", [795] = "" },
	[800] = {
		[798] = "",
		[803] = "",
		[790] = "",
		[793] = "",
		[792] = "",
		[797] = "",
		[791] = "",
		[804] = "",
		[789] = "",
	},
	[802] = { [798] = "", [805] = "", [799] = "" },
	[803] = { [804] = "", [800] = "", [791] = "", [793] = "", [792] = "" },
	[804] = { [805] = "", [803] = "", [793] = "", [800] = "" },
	[805] = { [802] = "", [804] = "" },
	[806] = { [3621] = "Jump", [807] = "", [813] = "", [2176] = "Jump1", [3620] = "Jump", [814] = "" },
	[807] = { [814] = "", [813] = "", [815] = "", [806] = "", [2177] = "Jump1", [808] = "", [2176] = "Jump1" },
	[808] = { [814] = "", [815] = "", [816] = "", [2178] = "Jump1", [2177] = "Jump1", [807] = "", [809] = "" },
	[809] = { [2178] = "Jump1", [810] = "", [808] = "", [815] = "", [816] = "", [817] = "" },
	[810] = { [809] = "", [811] = "", [816] = "", [818] = "", [817] = "" },
	[811] = { [819] = "", [812] = "", [810] = "", [818] = "", [817] = "" },
	[812] = { [811] = "", [819] = "", [818] = "" },
	[813] = { [3621] = "Jump", [814] = "", [820] = "", [806] = "", [3620] = "Jump", [821] = "", [807] = "" },
	[814] = { [822] = "", [807] = "", [813] = "", [820] = "", [806] = "", [815] = "", [821] = "", [808] = "" },
	[815] = { [822] = "", [814] = "", [808] = "", [821] = "", [823] = "", [809] = "", [816] = "", [807] = "" },
	[816] = { [822] = "", [810] = "", [808] = "", [824] = "", [823] = "", [815] = "", [809] = "", [817] = "" },
	[817] = { [825] = "", [810] = "", [809] = "", [824] = "", [811] = "", [823] = "", [816] = "", [818] = "" },
	[818] = { [825] = "", [810] = "", [812] = "", [824] = "", [811] = "", [826] = "", [819] = "", [817] = "" },
	[819] = { [825] = "", [811] = "", [826] = "", [818] = "", [812] = "" },
	[820] = { [3621] = "Jump", [814] = "", [813] = "", [827] = "", [828] = "", [821] = "" },
	[821] = { [822] = "", [814] = "", [820] = "", [827] = "", [828] = "", [815] = "", [829] = "", [813] = "" },
	[822] = { [830] = "", [814] = "", [828] = "", [816] = "", [823] = "", [815] = "", [821] = "", [829] = "" },
	[823] = { [830] = "", [829] = "", [822] = "", [824] = "", [831] = "", [815] = "", [816] = "", [817] = "" },
	[824] = { [825] = "", [832] = "", [830] = "", [818] = "", [823] = "", [831] = "", [816] = "", [817] = "" },
	[825] = { [831] = "", [832] = "", [819] = "", [824] = "", [833] = "", [826] = "", [818] = "", [817] = "" },
	[826] = { [825] = "", [819] = "", [833] = "", [818] = "", [832] = "" },
	[827] = { [2840] = "", [820] = "", [2843] = "", [828] = "", [835] = "", [821] = "", [834] = "" },
	[828] = { [822] = "", [829] = "", [820] = "", [827] = "", [834] = "", [835] = "", [821] = "", [836] = "" },
	[829] = { [822] = "", [835] = "", [823] = "", [837] = "", [828] = "", [836] = "", [821] = "", [830] = "" },
	[830] = { [822] = "", [829] = "", [836] = "", [837] = "", [823] = "", [831] = "", [824] = "", [838] = "" },
	[831] = { [830] = "", [832] = "", [839] = "", [824] = "", [838] = "", [837] = "", [825] = "", [823] = "" },
	[832] = { [825] = "", [826] = "", [839] = "", [824] = "", [838] = "", [831] = "", [840] = "", [833] = "" },
	[833] = { [840] = "", [832] = "", [839] = "", [826] = "", [825] = "" },
	[834] = { [2840] = "", [842] = "", [827] = "", [828] = "", [835] = "", [2843] = "", [841] = "" },
	[835] = { [841] = "", [829] = "", [842] = "", [827] = "", [828] = "", [834] = "", [836] = "", [843] = "" },
	[836] = { [844] = "", [829] = "", [842] = "", [837] = "", [828] = "", [835] = "", [830] = "", [843] = "" },
	[837] = { [844] = "", [829] = "", [845] = "", [830] = "", [838] = "", [836] = "", [831] = "", [843] = "" },
	[838] = { [830] = "", [832] = "", [845] = "", [837] = "", [846] = "", [831] = "", [844] = "", [839] = "" },
	[839] = { [840] = "", [832] = "", [845] = "", [833] = "", [846] = "", [831] = "", [838] = "", [847] = "" },
	[840] = { [832] = "", [839] = "", [833] = "", [846] = "", [847] = "" },
	[841] = { [2840] = "", [849] = "", [842] = "", [3619] = "", [835] = "", [834] = "", [2843] = "", [848] = "" },
	[842] = { [848] = "", [836] = "", [849] = "", [850] = "", [843] = "", [834] = "", [835] = "", [841] = "" },
	[843] = { [844] = "", [849] = "", [842] = "", [837] = "", [851] = "", [836] = "", [850] = "", [835] = "" },
	[844] = { [850] = "", [838] = "", [845] = "", [837] = "", [851] = "", [836] = "", [852] = "", [843] = "" },
	[845] = { [844] = "", [851] = "", [852] = "", [837] = "", [838] = "", [839] = "", [853] = "", [846] = "" },
	[846] = { [840] = "", [852] = "", [845] = "", [854] = "", [838] = "", [839] = "", [853] = "", [847] = "" },
	[847] = { [840] = "", [839] = "", [846] = "", [853] = "", [854] = "" },
	[848] = { [2840] = "", [849] = "", [855] = "", [3619] = "", [842] = "", [856] = "", [2843] = "", [841] = "" },
	[849] = { [855] = "", [843] = "", [842] = "", [857] = "", [850] = "", [856] = "", [848] = "", [841] = "" },
	[850] = { [858] = "", [856] = "", [842] = "", [844] = "", [851] = "", [857] = "", [849] = "", [843] = "" },
	[851] = { [858] = "", [857] = "", [850] = "", [845] = "", [859] = "", [852] = "", [844] = "", [843] = "" },
	[852] = { [844] = "", [858] = "", [845] = "", [846] = "", [851] = "", [860] = "", [853] = "", [859] = "" },
	[853] = { [859] = "", [845] = "", [852] = "", [854] = "", [860] = "", [861] = "", [846] = "", [847] = "" },
	[854] = { [860] = "", [846] = "", [861] = "", [853] = "", [847] = "" },
	[855] = { [856] = "", [863] = "", [862] = "", [3619] = "", [849] = "", [848] = "" },
	[856] = { [857] = "", [850] = "", [849] = "", [863] = "", [862] = "", [864] = "", [855] = "", [848] = "" },
	[857] = { [858] = "", [865] = "", [849] = "", [863] = "", [851] = "", [864] = "", [856] = "", [850] = "" },
	[858] = { [866] = "", [865] = "", [857] = "", [852] = "", [851] = "", [864] = "", [859] = "", [850] = "" },
	[859] = { [858] = "", [865] = "", [852] = "", [860] = "", [866] = "", [867] = "", [853] = "", [851] = "" },
	[860] = { [868] = "", [866] = "", [852] = "", [854] = "", [867] = "", [861] = "", [853] = "", [859] = "" },
	[861] = { [868] = "", [854] = "", [860] = "", [853] = "", [867] = "" },
	[862] = { [3619] = "", [856] = "", [855] = "", [863] = "" },
	[863] = { [855] = "", [862] = "", [864] = "", [857] = "", [856] = "" },
	[864] = { [858] = "", [865] = "", [857] = "", [863] = "", [856] = "" },
	[865] = { [858] = "", [3601] = "", [857] = "", [866] = "", [864] = "", [859] = "" },
	[866] = { [858] = "", [865] = "", [3602] = "", [867] = "", [3601] = "", [860] = "", [859] = "" },
	[867] = { [868] = "", [3601] = "", [3602] = "", [859] = "", [861] = "", [860] = "", [866] = "" },
	[868] = { [3602] = "", [3601] = "", [867] = "", [861] = "", [860] = "" },
	[869] = { [873] = "", [2811] = "", [1256] = "", [870] = "", [1234] = "", [874] = "", [1245] = "" },
	[870] = { [873] = "", [2810] = "", [871] = "", [2811] = "", [869] = "", [874] = "", [875] = "" },
	[871] = { [2811] = "", [2810] = "", [874] = "", [876] = "", [870] = "", [872] = "", [875] = "" },
	[872] = { [2245] = "", [2810] = "", [2252] = "", [871] = "", [876] = "", [2238] = "", [875] = "", [2809] = "" },
	[873] = { [1256] = "", [1267] = "", [1245] = "", [877] = "", [870] = "", [869] = "", [874] = "", [878] = "" },
	[874] = { [873] = "", [877] = "", [871] = "", [878] = "", [870] = "", [869] = "", [875] = "", [879] = "" },
	[875] = { [878] = "", [872] = "", [880] = "", [871] = "", [870] = "", [879] = "", [874] = "", [876] = "" },
	[876] = { [2245] = "", [880] = "", [871] = "", [2252] = "", [879] = "", [872] = "", [875] = "" },
	[877] = { [873] = "", [1278] = "", [1267] = "", [878] = "", [882] = "", [1256] = "", [881] = "", [874] = "" },
	[878] = { [873] = "", [881] = "", [875] = "", [877] = "", [882] = "", [879] = "", [874] = "", [883] = "" },
	[879] = { [882] = "", [876] = "", [874] = "", [878] = "", [883] = "", [880] = "", [875] = "", [884] = "" },
	[880] = { [883] = "", [876] = "", [879] = "", [875] = "", [884] = "" },
	[881] = { [1278] = "", [1289] = "", [1267] = "", [877] = "", [882] = "", [878] = "", [886] = "", [885] = "" },
	[882] = { [878] = "", [879] = "", [886] = "", [877] = "", [883] = "", [887] = "", [881] = "", [885] = "" },
	[883] = { [886] = "", [879] = "", [888] = "", [878] = "", [882] = "", [887] = "", [880] = "", [884] = "" },
	[884] = { [887] = "", [883] = "", [879] = "", [880] = "", [888] = "" },
	[885] = { [1300] = "", [1289] = "", [1278] = "", [890] = "", [882] = "", [886] = "", [881] = "", [889] = "" },
	[886] = { [889] = "", [883] = "", [891] = "", [890] = "", [882] = "", [887] = "", [881] = "", [885] = "" },
	[887] = { [890] = "", [884] = "", [892] = "", [888] = "", [882] = "", [883] = "", [886] = "", [891] = "" },
	[888] = { [892] = "", [883] = "", [887] = "", [891] = "", [884] = "" },
	[889] = { [1311] = "", [893] = "", [1300] = "", [1289] = "", [886] = "", [894] = "", [890] = "", [885] = "" },
	[890] = { [889] = "", [893] = "", [891] = "", [895] = "", [894] = "", [887] = "", [886] = "", [885] = "" },
	[891] = { [894] = "", [890] = "", [892] = "", [895] = "", [896] = "", [887] = "", [886] = "", [888] = "" },
	[892] = { [2287] = "", [2280] = "", [2273] = "", [895] = "", [891] = "", [887] = "", [896] = "", [888] = "" },
	[893] = { [1322] = "", [1311] = "", [1300] = "", [894] = "", [897] = "", [898] = "", [890] = "", [889] = "" },
	[894] = { [899] = "", [893] = "", [891] = "", [895] = "", [897] = "", [898] = "", [890] = "", [889] = "" },
	[895] = { [899] = "", [894] = "", [892] = "", [900] = "", [896] = "", [898] = "", [890] = "", [891] = "" },
	[896] = { [899] = "", [2280] = "", [892] = "", [895] = "", [2294] = "", [2287] = "", [900] = "", [891] = "" },
	[897] = { [2182] = "", [893] = "", [902] = "", [1322] = "", [1311] = "", [898] = "", [901] = "", [894] = "" },
	[898] = { [899] = "", [893] = "", [902] = "", [895] = "", [897] = "", [903] = "", [901] = "", [894] = "" },
	[899] = { [904] = "", [903] = "", [902] = "", [895] = "", [900] = "", [898] = "", [896] = "", [894] = "" },
	[900] = { [904] = "", [2294] = "", [895] = "", [2287] = "", [903] = "", [896] = "", [899] = "" },
	[901] = { [906] = "", [2186] = "", [902] = "", [2182] = "", [897] = "", [898] = "", [1322] = "", [905] = "" },
	[902] = { [906] = "", [905] = "", [907] = "", [899] = "", [897] = "", [898] = "", [901] = "", [903] = "" },
	[903] = { [899] = "", [906] = "", [907] = "", [900] = "", [904] = "", [898] = "", [908] = "", [902] = "" },
	[904] = { [899] = "", [907] = "", [900] = "", [903] = "", [908] = "" },
	[905] = { [906] = "", [2182] = "", [902] = "", [2190] = "", [910] = "", [2186] = "", [901] = "", [909] = "" },
	[906] = { [905] = "", [907] = "", [902] = "", [911] = "", [910] = "", [903] = "", [901] = "", [909] = "" },
	[907] = { [906] = "", [910] = "", [911] = "", [904] = "", [912] = "", [903] = "", [908] = "", [902] = "" },
	[908] = { [904] = "", [907] = "", [912] = "", [903] = "", [911] = "" },
	[909] = { [906] = "", [914] = "", [905] = "", [2190] = "", [910] = "", [2186] = "", [913] = "", [2194] = "" },
	[910] = { [906] = "", [914] = "", [911] = "", [913] = "", [905] = "", [907] = "", [915] = "", [909] = "" },
	[911] = { [906] = "", [914] = "", [907] = "", [908] = "", [910] = "", [916] = "", [915] = "", [912] = "" },
	[912] = { [916] = "", [907] = "", [915] = "", [908] = "", [911] = "" },
	[913] = { [2198] = "", [914] = "", [2194] = "", [2190] = "", [910] = "", [918] = "", [917] = "", [909] = "" },
	[914] = { [919] = "", [917] = "", [911] = "", [915] = "", [910] = "", [918] = "", [913] = "", [909] = "" },
	[915] = { [919] = "", [914] = "", [911] = "", [912] = "", [910] = "", [918] = "", [916] = "", [920] = "" },
	[916] = { [919] = "", [911] = "", [912] = "", [915] = "", [920] = "" },
	[917] = { [2202] = "", [922] = "", [2198] = "", [921] = "", [914] = "", [918] = "", [913] = "", [2194] = "" },
	[918] = { [919] = "", [914] = "", [921] = "", [915] = "", [913] = "", [922] = "", [917] = "", [923] = "" },
	[919] = { [924] = "", [914] = "", [922] = "", [916] = "", [920] = "", [918] = "", [915] = "", [923] = "" },
	[920] = { [924] = "", [916] = "", [919] = "", [915] = "", [923] = "" },
	[921] = { [2202] = "", [922] = "", [2859] = "", [2198] = "", [918] = "", [917] = "" },
	[922] = { [919] = "", [2859] = "", [921] = "", [918] = "", [917] = "", [923] = "" },
	[923] = { [924] = "", [922] = "", [918] = "", [919] = "", [920] = "" },
	[924] = { [919] = "", [923] = "", [920] = "" },
	[925] = { [3458] = "", [3457] = "", [936] = "", [3417] = "Jump", [937] = "" },
	[929] = { [939] = "", [3396] = "", [941] = "", [930] = "", [3398] = "", [940] = "" },
	[930] = { [931] = "", [3396] = "", [929] = "", [940] = "", [942] = "", [941] = "" },
	[931] = { [943] = "", [942] = "", [932] = "", [930] = "", [941] = "" },
	[932] = { [931] = "", [943] = "", [944] = "", [942] = "", [933] = "" },
	[933] = { [945] = "", [944] = "", [943] = "", [934] = "", [932] = "" },
	[934] = { [945] = "", [946] = "", [935] = "", [944] = "", [933] = "" },
	[935] = { [945] = "", [946] = "", [3395] = "", [934] = "" },
	[936] = { [3458] = "", [3457] = "", [925] = "", [937] = "", [947] = "", [948] = "" },
	[937] = { [938] = "", [936] = "", [949] = "", [925] = "", [947] = "", [948] = "" },
	[938] = { [939] = "", [3418] = "Jump", [949] = "", [950] = "", [937] = "", [948] = "" },
	[939] = { [938] = "", [3418] = "Jump", [929] = "", [949] = "", [950] = "", [951] = "", [940] = "" },
	[940] = { [950] = "", [939] = "", [930] = "", [929] = "", [951] = "", [952] = "", [941] = "" },
	[941] = { [951] = "", [931] = "", [953] = "", [929] = "", [942] = "", [952] = "", [930] = "", [940] = "" },
	[942] = { [954] = "", [931] = "", [943] = "", [952] = "", [953] = "", [932] = "", [930] = "", [941] = "" },
	[943] = { [954] = "", [931] = "", [953] = "", [933] = "", [944] = "", [932] = "", [942] = "", [955] = "" },
	[944] = { [945] = "", [954] = "", [943] = "", [956] = "", [934] = "", [932] = "", [955] = "", [933] = "" },
	[945] = { [955] = "", [944] = "", [956] = "", [935] = "", [934] = "", [957] = "", [946] = "", [933] = "" },
	[946] = { [945] = "", [956] = "", [934] = "", [957] = "", [935] = "" },
	[947] = { [3458] = "", [958] = "", [936] = "", [3430] = "", [3457] = "", [937] = "", [959] = "", [948] = "" },
	[948] = { [958] = "", [959] = "", [936] = "", [949] = "", [938] = "", [937] = "", [947] = "", [960] = "" },
	[949] = { [959] = "", [938] = "", [939] = "", [961] = "", [950] = "", [937] = "", [960] = "", [948] = "" },
	[950] = { [960] = "", [939] = "", [940] = "", [949] = "", [938] = "", [951] = "", [962] = "", [961] = "" },
	[951] = { [961] = "", [939] = "", [941] = "", [963] = "", [952] = "", [950] = "", [962] = "", [940] = "" },
	[952] = { [962] = "", [964] = "", [942] = "", [951] = "", [953] = "", [941] = "", [963] = "", [940] = "" },
	[953] = { [954] = "", [964] = "", [943] = "", [963] = "", [965] = "", [952] = "", [942] = "", [941] = "" },
	[954] = { [965] = "", [944] = "", [943] = "", [964] = "", [966] = "", [955] = "", [942] = "", [953] = "" },
	[955] = { [954] = "", [944] = "", [943] = "", [965] = "", [945] = "", [967] = "", [966] = "", [956] = "" },
	[956] = { [945] = "", [944] = "", [966] = "", [946] = "", [968] = "", [957] = "", [967] = "", [955] = "" },
	[957] = { [945] = "", [946] = "", [956] = "", [967] = "", [968] = "" },
	[958] = { [970] = "", [959] = "", [969] = "", [947] = "", [948] = "" },
	[959] = { [970] = "", [958] = "", [969] = "", [949] = "", [971] = "", [960] = "", [947] = "", [948] = "" },
	[960] = { [970] = "", [959] = "", [961] = "", [949] = "", [972] = "", [950] = "", [971] = "", [948] = "" },
	[961] = { [971] = "", [960] = "", [951] = "", [949] = "", [972] = "", [950] = "", [962] = "", [973] = "" },
	[962] = { [974] = "", [972] = "", [952] = "", [951] = "", [973] = "", [950] = "", [963] = "", [961] = "" },
	[963] = { [974] = "", [964] = "", [973] = "", [951] = "", [975] = "", [952] = "", [962] = "", [953] = "" },
	[964] = { [965] = "", [976] = "", [974] = "", [954] = "", [975] = "", [952] = "", [963] = "", [953] = "" },
	[965] = { [954] = "", [976] = "", [977] = "", [955] = "", [975] = "", [964] = "", [966] = "", [953] = "" },
	[966] = { [965] = "", [978] = "", [956] = "", [976] = "", [977] = "", [954] = "", [967] = "", [955] = "" },
	[967] = { [977] = "", [978] = "", [956] = "", [979] = "", [957] = "", [968] = "", [966] = "", [955] = "" },
	[968] = { [978] = "", [956] = "", [979] = "", [967] = "", [957] = "" },
	[969] = { [970] = "", [958] = "", [981] = "", [980] = "", [959] = "" },
	[970] = { [969] = "", [959] = "", [960] = "", [981] = "", [980] = "", [982] = "", [971] = "", [958] = "" },
	[971] = { [970] = "", [960] = "", [981] = "", [983] = "", [959] = "", [972] = "", [982] = "", [961] = "" },
	[972] = { [982] = "", [960] = "", [962] = "", [983] = "", [984] = "", [973] = "", [971] = "", [961] = "" },
	[973] = { [974] = "", [972] = "", [963] = "", [983] = "", [985] = "", [984] = "", [962] = "", [961] = "" },
	[974] = { [984] = "", [964] = "", [986] = "", [985] = "", [975] = "", [962] = "", [963] = "", [973] = "" },
	[975] = { [974] = "", [964] = "", [985] = "", [965] = "", [963] = "", [976] = "", [986] = "", [987] = "" },
	[976] = { [965] = "", [964] = "", [986] = "", [988] = "", [975] = "", [977] = "", [966] = "", [987] = "" },
	[977] = { [965] = "", [976] = "", [978] = "", [988] = "", [967] = "", [989] = "", [966] = "", [987] = "" },
	[978] = { [989] = "", [990] = "", [988] = "", [979] = "", [968] = "", [966] = "", [967] = "", [977] = "" },
	[979] = { [989] = "", [978] = "", [990] = "", [967] = "", [968] = "" },
	[980] = { [969] = "", [992] = "", [981] = "", [991] = "", [970] = "" },
	[981] = { [969] = "", [992] = "", [991] = "", [971] = "", [980] = "", [993] = "", [982] = "", [970] = "" },
	[982] = { [970] = "", [993] = "", [994] = "", [981] = "", [992] = "", [972] = "", [971] = "", [983] = "" },
	[983] = { [993] = "", [972] = "", [994] = "", [995] = "", [971] = "", [984] = "", [982] = "", [973] = "" },
	[984] = { [974] = "", [972] = "", [994] = "", [983] = "", [996] = "", [985] = "", [995] = "", [973] = "" },
	[985] = { [974] = "", [995] = "", [997] = "", [996] = "", [975] = "", [986] = "", [984] = "", [973] = "" },
	[986] = { [974] = "", [998] = "", [996] = "", [997] = "", [975] = "", [976] = "", [987] = "", [985] = "" },
	[987] = { [997] = "", [998] = "", [976] = "", [988] = "", [975] = "", [999] = "", [986] = "", [977] = "" },
	[988] = { [989] = "", [976] = "", [998] = "", [978] = "", [987] = "", [999] = "", [1000] = "", [977] = "" },
	[989] = { [990] = "", [978] = "", [979] = "", [988] = "", [1001] = "", [999] = "", [1000] = "", [977] = "" },
	[990] = { [989] = "", [978] = "", [3179] = "", [979] = "", [3178] = "", [1000] = "", [1001] = "" },
	[991] = { [1003] = "", [992] = "", [981] = "", [980] = "" },
	[992] = { [1003] = "", [993] = "", [982] = "", [981] = "", [980] = "", [1004] = "", [991] = "" },
	[993] = { [1003] = "", [992] = "", [994] = "", [981] = "", [983] = "", [1004] = "", [982] = "", [1005] = "" },
	[994] = { [995] = "", [993] = "", [1006] = "", [983] = "", [984] = "", [1004] = "", [982] = "", [1005] = "" },
	[995] = { [985] = "", [1005] = "", [994] = "", [983] = "", [1006] = "", [996] = "", [984] = "", [1007] = "" },
	[996] = { [1008] = "", [986] = "", [1006] = "", [995] = "", [997] = "", [1007] = "", [984] = "", [985] = "" },
	[997] = { [1008] = "", [998] = "", [1007] = "", [996] = "", [987] = "", [1009] = "", [986] = "", [985] = "" },
	[998] = { [1008] = "", [1009] = "", [988] = "", [997] = "", [1010] = "", [999] = "", [986] = "", [987] = "" },
	[999] = { [1011] = "", [998] = "", [1009] = "", [988] = "", [989] = "", [1010] = "", [1000] = "", [987] = "" },
	[1000] = { [1011] = "", [990] = "", [1010] = "", [988] = "", [1001] = "", [999] = "", [1012] = "", [989] = "" },
	[1001] = { [989] = "", [990] = "", [3179] = "", [3178] = "", [1011] = "", [1012] = "", [1000] = "" },
	[1003] = { [1015] = "", [992] = "", [993] = "", [1004] = "", [991] = "" },
	[1004] = { [1015] = "", [993] = "", [994] = "", [1016] = "", [1005] = "", [1003] = "", [992] = "" },
	[1005] = { [1015] = "", [993] = "", [994] = "", [1016] = "", [995] = "", [1004] = "", [1017] = "", [1006] = "" },
	[1006] = { [1016] = "", [1005] = "", [994] = "", [995] = "", [996] = "", [1018] = "", [1017] = "", [1007] = "" },
	[1007] = { [1008] = "", [1018] = "", [1006] = "", [995] = "", [997] = "", [1019] = "", [1017] = "", [996] = "" },
	[1008] = { [1019] = "", [1009] = "", [1018] = "", [996] = "", [998] = "", [1020] = "", [997] = "", [1007] = "" },
	[1009] = { [1020] = "", [998] = "", [1019] = "", [997] = "", [1021] = "", [999] = "", [1010] = "", [1008] = "" },
	[1010] = { [1021] = "", [1009] = "", [1020] = "", [1011] = "", [1022] = "", [999] = "", [1000] = "", [998] = "" },
	[1011] = { [1023] = "", [1010] = "", [1021] = "", [1001] = "", [1012] = "", [999] = "", [1000] = "", [1022] = "" },
	[1012] = { [1023] = "", [1022] = "", [3179] = "", [1001] = "", [3178] = "", [1000] = "", [1011] = "" },
	[1015] = { [1003] = "", [1016] = "", [1004] = "", [1005] = "", [3419] = "Jump" },
	[1016] = { [1015] = "", [1005] = "", [1006] = "", [3424] = "", [1004] = "", [1017] = "" },
	[1017] = { [1005] = "", [1006] = "", [1016] = "", [3424] = "", [3423] = "", [1018] = "", [1007] = "" },
	[1018] = { [1019] = "", [1006] = "", [3424] = "", [3422] = "", [1008] = "", [1017] = "", [1007] = "" },
	[1019] = { [1020] = "", [1009] = "", [1018] = "", [3429] = "", [1008] = "", [1007] = "" },
	[1020] = { [1019] = "", [1009] = "", [3429] = "", [3426] = "", [1010] = "", [1008] = "", [1021] = "" },
	[1021] = { [1020] = "", [1010] = "", [1011] = "", [1009] = "", [1022] = "" },
	[1022] = { [1021] = "", [1010] = "", [1011] = "", [1012] = "", [1023] = "" },
	[1023] = { [1011] = "", [1022] = "", [1012] = "" },
	[1027] = { [1034] = "", [1028] = "", [1033] = "", [1032] = "" },
	[1028] = { [1035] = "", [1027] = "", [1033] = "", [1034] = "", [1029] = "" },
	[1029] = { [1035] = "", [1028] = "", [1034] = "" },
	[1030] = { [1037] = "", [1036] = "", [1031] = "" },
	[1031] = { [1032] = "", [1036] = "", [1037] = "", [1038] = "", [1030] = "" },
	[1032] = { [1037] = "", [1039] = "", [1031] = "", [1027] = "", [1033] = "", [1038] = "" },
	[1033] = { [1032] = "", [1039] = "", [1038] = "", [1027] = "", [1040] = "", [1028] = "", [1034] = "" },
	[1034] = { [1035] = "", [1028] = "", [1039] = "", [1029] = "", [1027] = "", [1033] = "", [1040] = "", [1041] = "" },
	[1035] = { [1034] = "", [1028] = "", [1040] = "", [1041] = "", [1029] = "" },
	[1036] = { [3396] = "", [1031] = "", [1037] = "", [1030] = "" },
	[1037] = { [1032] = "", [1038] = "", [1031] = "", [1036] = "", [1030] = "" },
	[1038] = { [1032] = "", [1039] = "", [1031] = "", [1037] = "", [1033] = "" },
	[1039] = { [1032] = "", [1034] = "", [1038] = "", [1040] = "", [1033] = "" },
	[1040] = { [1034] = "", [1039] = "", [1041] = "", [1035] = "", [1033] = "" },
	[1041] = { [1034] = "", [1040] = "", [1035] = "" },
	[1048] = { [1049] = "", [1060] = "", [1059] = "" },
	[1049] = { [1060] = "", [1050] = "", [1059] = "", [1048] = "", [1061] = "" },
	[1050] = { [1060] = "", [1062] = "", [1051] = "", [1049] = "", [1061] = "" },
	[1051] = { [1050] = "", [1063] = "", [1062] = "", [1052] = "", [1061] = "" },
	[1052] = { [1064] = "", [1053] = "", [1063] = "", [1051] = "", [1062] = "" },
	[1053] = { [1064] = "", [1052] = "", [1063] = "", [1054] = "", [1065] = "" },
	[1054] = { [1055] = "", [1064] = "", [1053] = "", [1066] = "", [1065] = "" },
	[1055] = { [1054] = "", [1066] = "", [1067] = "", [1056] = "", [1065] = "" },
	[1056] = { [1055] = "", [1057] = "", [1066] = "", [1068] = "", [1067] = "" },
	[1057] = { [1067] = "", [1069] = "", [1068] = "", [1058] = "", [1056] = "" },
	[1058] = { [1068] = "", [1069] = "", [1057] = "" },
	[1059] = { [1070] = "", [1048] = "", [1071] = "", [1049] = "", [1060] = "" },
	[1060] = { [1070] = "", [1050] = "", [1048] = "", [1071] = "", [1072] = "", [1049] = "", [1061] = "", [1059] = "" },
	[1061] = { [1071] = "", [1051] = "", [1060] = "", [1050] = "", [1073] = "", [1049] = "", [1062] = "", [1072] = "" },
	[1062] = { [1072] = "", [1052] = "", [1073] = "", [1050] = "", [1063] = "", [1051] = "", [1074] = "", [1061] = "" },
	[1063] = { [1073] = "", [1053] = "", [1064] = "", [1052] = "", [1075] = "", [1051] = "", [1074] = "", [1062] = "" },
	[1064] = { [1074] = "", [1076] = "", [1075] = "", [1052] = "", [1063] = "", [1053] = "", [1054] = "", [1065] = "" },
	[1065] = { [1055] = "", [1076] = "", [1064] = "", [1053] = "", [1066] = "", [1077] = "", [1054] = "", [1075] = "" },
	[1066] = { [1055] = "", [1076] = "", [1056] = "", [1067] = "", [1078] = "", [1077] = "", [1054] = "", [1065] = "" },
	[1067] = { [1055] = "", [1077] = "", [1079] = "", [1057] = "", [1066] = "", [1068] = "", [1056] = "", [1078] = "" },
	[1068] = { [1067] = "", [1058] = "", [1079] = "", [1057] = "", [1078] = "", [1069] = "", [1056] = "", [1080] = "" },
	[1069] = { [1079] = "", [1057] = "", [1068] = "", [1058] = "", [1080] = "" },
	[1070] = { [1081] = "", [1071] = "", [1082] = "", [1060] = "", [1059] = "" },
	[1071] = { [1070] = "", [1081] = "", [1060] = "", [1072] = "", [1061] = "", [1082] = "", [1083] = "", [1059] = "" },
	[1072] = { [1083] = "", [1082] = "", [1060] = "", [1071] = "", [1084] = "", [1062] = "", [1073] = "", [1061] = "" },
	[1073] = { [1083] = "", [1085] = "", [1084] = "", [1072] = "", [1063] = "", [1062] = "", [1074] = "", [1061] = "" },
	[1074] = { [1084] = "", [1085] = "", [1075] = "", [1073] = "", [1063] = "", [1062] = "", [1064] = "", [1086] = "" },
	[1075] = { [1085] = "", [1076] = "", [1064] = "", [1086] = "", [1063] = "", [1087] = "", [1074] = "", [1065] = "" },
	[1076] = { [1088] = "", [1087] = "", [1064] = "", [1086] = "", [1066] = "", [1077] = "", [1075] = "", [1065] = "" },
	[1077] = { [1087] = "", [1076] = "", [1078] = "", [1089] = "", [1066] = "", [1088] = "", [1067] = "", [1065] = "" },
	[1078] = { [1088] = "", [1068] = "", [1079] = "", [1089] = "", [1066] = "", [1077] = "", [1067] = "", [1090] = "" },
	[1079] = { [1067] = "", [1069] = "", [1091] = "", [1089] = "", [1078] = "", [1068] = "", [1090] = "", [1080] = "" },
	[1080] = { [1079] = "", [1090] = "", [1068] = "", [1069] = "", [1091] = "" },
	[1081] = { [1070] = "", [1071] = "", [1082] = "", [1093] = "", [1092] = "" },
	[1082] = { [1070] = "", [1092] = "", [1081] = "", [1071] = "", [1072] = "", [1094] = "", [1083] = "", [1093] = "" },
	[1083] = { [1093] = "", [1073] = "", [1094] = "", [1071] = "", [1072] = "", [1082] = "", [1084] = "", [1095] = "" },
	[1084] = { [1083] = "", [1085] = "", [1094] = "", [1072] = "", [1096] = "", [1073] = "", [1074] = "", [1095] = "" },
	[1085] = { [1084] = "", [1097] = "", [1075] = "", [1073] = "", [1096] = "", [1086] = "", [1074] = "", [1095] = "" },
	[1086] = { [1096] = "", [1085] = "", [1075] = "", [1076] = "", [1097] = "", [1098] = "", [1074] = "", [1087] = "" },
	[1087] = { [1097] = "", [1076] = "", [1075] = "", [1086] = "", [1098] = "", [1088] = "", [1077] = "", [1099] = "" },
	[1088] = { [1098] = "", [1076] = "", [1099] = "", [1089] = "", [1078] = "", [1077] = "", [1100] = "", [1087] = "" },
	[1089] = { [1099] = "", [1079] = "", [1101] = "", [1090] = "", [1078] = "", [1088] = "", [1100] = "", [1077] = "" },
	[1090] = { [1100] = "", [1101] = "", [1079] = "", [1089] = "", [1078] = "", [1091] = "", [1102] = "", [1080] = "" },
	[1091] = { [1079] = "", [1101] = "", [1102] = "", [1090] = "", [1080] = "" },
	[1092] = { [1081] = "", [1082] = "", [1093] = "" },
	[1093] = { [1083] = "", [1081] = "", [1094] = "", [1082] = "", [1092] = "" },
	[1094] = { [1083] = "", [1084] = "", [1082] = "", [1095] = "", [1093] = "" },
	[1095] = { [1083] = "", [1085] = "", [1094] = "", [1084] = "", [1096] = "" },
	[1096] = { [1085] = "", [1086] = "", [1084] = "", [1097] = "", [1095] = "" },
	[1097] = { [1087] = "", [1086] = "", [1096] = "", [1098] = "", [1085] = "" },
	[1098] = { [1087] = "", [1099] = "", [1086] = "", [1097] = "", [1088] = "", [1110] = "" },
	[1099] = { [1087] = "", [1110] = "", [1089] = "", [1098] = "", [1088] = "", [1100] = "", [1111] = "" },
	[1100] = { [1110] = "", [1101] = "", [1099] = "", [1089] = "", [1112] = "", [1088] = "", [1090] = "", [1111] = "" },
	[1101] = { [1102] = "", [1113] = "", [1111] = "", [1089] = "", [1112] = "", [1091] = "", [1090] = "", [1100] = "" },
	[1102] = { [1113] = "", [1101] = "", [1112] = "", [1091] = "", [1090] = "", [3433] = "" },
	[1110] = { [1100] = "", [1099] = "", [1122] = "", [1098] = "", [1121] = "", [3464] = "Jump", [1111] = "" },
	[1111] = { [1122] = "", [1101] = "", [1099] = "", [1123] = "", [1112] = "", [1121] = "", [1100] = "", [1110] = "" },
	[1112] = { [1122] = "", [1113] = "", [1101] = "", [1102] = "", [1123] = "", [1124] = "", [1100] = "", [1111] = "" },
	[1113] = { [3433] = "", [1101] = "", [3431] = "", [1112] = "", [1124] = "", [1102] = "", [1123] = "" },
	[1121] = { [1133] = "", [1110] = "", [1111] = "", [1122] = "", [3464] = "Jump", [1132] = "" },
	[1122] = { [1134] = "", [1111] = "", [1110] = "", [1112] = "", [1123] = "", [1121] = "", [1133] = "", [1132] = "" },
	[1123] = { [1134] = "", [1113] = "", [1111] = "", [1135] = "", [1112] = "", [1124] = "", [1122] = "", [1133] = "" },
	[1124] = { [1134] = "", [1113] = "", [1135] = "", [1123] = "", [3431] = "", [3433] = "", [1112] = "" },
	[1132] = { [1143] = "", [1133] = "", [3464] = "Jump", [1121] = "", [1122] = "", [1144] = "" },
	[1133] = { [1134] = "", [1143] = "", [1145] = "", [1144] = "", [1123] = "", [1121] = "", [1122] = "", [1132] = "" },
	[1134] = { [1144] = "", [1145] = "", [1133] = "", [1135] = "", [1123] = "", [1124] = "", [1122] = "", [1146] = "" },
	[1135] = { [1134] = "", [1145] = "", [3433] = "", [1123] = "", [1124] = "", [3431] = "", [1146] = "" },
	[1143] = { [1154] = "", [1153] = "", [1133] = "", [3464] = "Jump", [1155] = "", [1144] = "", [1132] = "" },
	[1144] = { [1134] = "", [1143] = "", [1133] = "", [1154] = "", [1156] = "", [1155] = "", [1145] = "", [1132] = "" },
	[1145] = { [1134] = "", [1155] = "", [1133] = "", [1157] = "", [1135] = "", [1156] = "", [1144] = "", [1146] = "" },
	[1146] = { [1134] = "", [1145] = "", [1135] = "", [1156] = "", [3431] = "", [1157] = "" },
	[1147] = { [1159] = "", [1158] = "", [1148] = "" },
	[1148] = { [1147] = "", [1149] = "", [1158] = "", [1160] = "", [1159] = "" },
	[1149] = { [1150] = "", [1159] = "", [1160] = "", [1148] = "", [1161] = "" },
	[1150] = { [1161] = "", [1162] = "", [1160] = "", [1151] = "", [1149] = "" },
	[1151] = { [1150] = "", [1163] = "", [1152] = "", [1161] = "", [1162] = "" },
	[1152] = { [1163] = "", [1162] = "", [1151] = "", [1164] = "", [1153] = "" },
	[1153] = { [1164] = "", [1165] = "", [1152] = "", [1163] = "", [1143] = "", [1154] = "" },
	[1154] = { [1164] = "", [1153] = "", [1165] = "", [1143] = "", [1155] = "", [1144] = "", [1166] = "" },
	[1155] = { [1154] = "", [1143] = "", [1145] = "", [1165] = "", [1167] = "", [1156] = "", [1144] = "", [1166] = "" },
	[1156] = { [1167] = "", [1166] = "", [1145] = "", [1157] = "", [1168] = "", [1155] = "", [1144] = "", [1146] = "" },
	[1157] = { [1167] = "", [1145] = "", [1168] = "", [1156] = "", [3431] = "", [1146] = "" },
	[1158] = { [1169] = "", [1159] = "", [1170] = "", [1148] = "", [1147] = "" },
	[1159] = { [1169] = "", [1147] = "", [1149] = "", [1158] = "", [1160] = "", [1148] = "", [1171] = "", [1170] = "" },
	[1160] = { [1150] = "", [1159] = "", [1172] = "", [1170] = "", [1161] = "", [1148] = "", [1149] = "", [1171] = "" },
	[1161] = { [1171] = "", [1150] = "", [1172] = "", [1173] = "", [1160] = "", [1151] = "", [1149] = "", [1162] = "" },
	[1162] = { [1174] = "", [1161] = "", [1163] = "", [1152] = "", [1172] = "", [1151] = "", [1173] = "", [1150] = "" },
	[1163] = { [1174] = "", [1162] = "", [1175] = "", [1152] = "", [1173] = "", [1151] = "", [1153] = "", [1164] = "" },
	[1164] = { [1154] = "", [1153] = "", [1163] = "", [1152] = "", [1176] = "", [1174] = "", [1165] = "", [1175] = "" },
	[1165] = { [1154] = "", [1164] = "", [1175] = "", [1177] = "", [1176] = "", [1155] = "", [1153] = "", [1166] = "" },
	[1166] = { [1154] = "", [1178] = "", [1165] = "", [1156] = "", [1176] = "", [1155] = "", [1167] = "", [1177] = "" },
	[1167] = { [1177] = "", [1179] = "", [1178] = "", [1168] = "", [1157] = "", [1155] = "", [1156] = "", [1166] = "" },
	[1168] = { [1167] = "", [1179] = "", [1178] = "", [1157] = "", [1156] = "" },
	[1169] = { [1159] = "", [1158] = "", [1181] = "", [1170] = "", [1180] = "" },
	[1170] = { [1169] = "", [1159] = "", [1180] = "", [1158] = "", [1181] = "", [1160] = "", [1171] = "", [1182] = "" },
	[1171] = { [1181] = "", [1159] = "", [1172] = "", [1170] = "", [1160] = "", [1161] = "", [1183] = "", [1182] = "" },
	[1172] = { [1182] = "", [1161] = "", [1184] = "", [1162] = "", [1160] = "", [1173] = "", [1171] = "", [1183] = "" },
	[1173] = { [1174] = "", [1162] = "", [1172] = "", [1161] = "", [1163] = "", [1185] = "", [1184] = "", [1183] = "" },
	[1174] = { [1185] = "", [1173] = "", [1163] = "", [1184] = "", [1164] = "", [1175] = "", [1186] = "", [1162] = "" },
	[1175] = { [1174] = "", [1164] = "", [1163] = "", [1185] = "", [1176] = "", [1165] = "", [1186] = "", [1187] = "" },
	[1176] = { [1187] = "", [1164] = "", [1175] = "", [1188] = "", [1166] = "", [1165] = "", [1186] = "", [1177] = "" },
	[1177] = { [1167] = "", [1187] = "", [1165] = "", [1188] = "", [1176] = "", [1189] = "", [1178] = "", [1166] = "" },
	[1178] = { [1167] = "", [1179] = "", [1189] = "", [1168] = "", [1188] = "", [1177] = "", [1190] = "", [1166] = "" },
	[1179] = { [1167] = "", [1178] = "", [1168] = "", [1190] = "", [1189] = "" },
	[1180] = { [1169] = "", [1192] = "", [1170] = "", [1181] = "", [1191] = "" },
	[1181] = { [1169] = "", [1192] = "", [1191] = "", [1170] = "", [1193] = "", [1182] = "", [1171] = "", [1180] = "" },
	[1182] = { [1192] = "", [1194] = "", [1172] = "", [1170] = "", [1193] = "", [1181] = "", [1171] = "", [1183] = "" },
	[1183] = { [1195] = "", [1194] = "", [1172] = "", [1173] = "", [1193] = "", [1184] = "", [1171] = "", [1182] = "" },
	[1184] = { [1185] = "", [1173] = "", [1172] = "", [1194] = "", [1174] = "", [1196] = "", [1195] = "", [1183] = "" },
	[1185] = { [1196] = "", [1173] = "", [1184] = "", [1195] = "", [1197] = "", [1175] = "", [1186] = "", [1174] = "" },
	[1186] = { [1185] = "", [1196] = "", [1175] = "", [1176] = "", [1197] = "", [1198] = "", [1187] = "", [1174] = "" },
	[1187] = { [1197] = "", [1199] = "", [1175] = "", [1188] = "", [1176] = "", [1198] = "", [1186] = "", [1177] = "" },
	[1188] = { [1198] = "", [1199] = "", [1187] = "", [1178] = "", [1176] = "", [1200] = "", [1189] = "", [1177] = "" },
	[1189] = { [1199] = "", [1179] = "", [1178] = "", [1188] = "", [1201] = "", [1200] = "", [1190] = "", [1177] = "" },
	[1190] = { [1179] = "", [1189] = "", [1201] = "", [1200] = "", [1178] = "" },
	[1191] = { [1181] = "", [1192] = "", [1180] = "" },
	[1192] = { [1191] = "", [1193] = "", [1182] = "", [1181] = "", [1180] = "" },
	[1193] = { [1194] = "", [1181] = "", [1183] = "", [1192] = "", [1182] = "" },
	[1194] = { [1195] = "", [1184] = "", [1193] = "", [1183] = "", [1182] = "" },
	[1195] = { [1196] = "", [1194] = "", [1184] = "", [1185] = "", [1183] = "" },
	[1196] = { [1185] = "", [1195] = "", [1184] = "", [1197] = "", [1186] = "" },
	[1197] = { [1196] = "", [1198] = "", [1187] = "", [1186] = "", [1185] = "" },
	[1198] = { [1199] = "", [1187] = "", [1188] = "", [1197] = "", [1186] = "" },
	[1199] = { [1187] = "", [1188] = "", [1200] = "", [1189] = "", [1198] = "" },
	[1200] = { [1199] = "", [1189] = "", [1188] = "", [1201] = "", [1190] = "" },
	[1201] = { [3435] = "", [1200] = "", [1190] = "", [1189] = "" },
	[1202] = { [1214] = "", [1203] = "", [1213] = "" },
	[1203] = { [1204] = "", [1214] = "", [1213] = "", [1202] = "", [1215] = "" },
	[1204] = { [1205] = "", [1216] = "", [1214] = "", [1203] = "", [1215] = "" },
	[1205] = { [1217] = "", [1216] = "", [1206] = "", [1204] = "", [1215] = "" },
	[1206] = { [1218] = "", [1217] = "", [1205] = "", [1216] = "", [1207] = "" },
	[1207] = { [1218] = "", [1219] = "", [1217] = "", [1206] = "", [1208] = "" },
	[1208] = { [1220] = "", [1219] = "", [1209] = "", [2717] = "", [1218] = "", [2716] = "", [1207] = "" },
	[1209] = { [1220] = "", [1221] = "", [2718] = "", [1210] = "", [2717] = "", [2716] = "", [1208] = "", [1219] = "" },
	[1210] = { [1220] = "", [1221] = "", [1209] = "", [1211] = "", [2718] = "", [2717] = "", [1222] = "" },
	[1211] = { [1223] = "", [1221] = "", [1210] = "", [1222] = "" },
	[1213] = { [1225] = "", [1224] = "", [1214] = "", [1203] = "", [1202] = "" },
	[1214] = { [1225] = "", [1224] = "", [1204] = "", [1226] = "", [1203] = "", [1213] = "", [1202] = "", [1215] = "" },
	[1215] = { [1225] = "", [1205] = "", [1204] = "", [1214] = "", [1203] = "", [1216] = "", [1227] = "", [1226] = "" },
	[1216] = { [1226] = "", [1204] = "", [1205] = "", [1228] = "", [1217] = "", [1206] = "", [1227] = "", [1215] = "" },
	[1217] = { [1218] = "", [1227] = "", [1205] = "", [1216] = "", [1206] = "", [1207] = "", [1228] = "" },
	[1218] = { [1219] = "", [1217] = "", [1208] = "", [1206] = "", [1207] = "", [1228] = "" },
	[1219] = { [1218] = "", [1209] = "", [1208] = "", [1220] = "", [1207] = "", [1231] = "" },
	[1220] = { [1232] = "", [1219] = "", [1209] = "", [1210] = "", [1221] = "", [1208] = "", [1231] = "" },
	[1221] = { [1220] = "", [1231] = "", [1209] = "", [1210] = "", [1233] = "", [1211] = "", [1232] = "", [1222] = "" },
	[1222] = { [1232] = "", [1221] = "", [1211] = "", [1210] = "", [1233] = "", [1234] = "", [1223] = "" },
	[1223] = { [1211] = "", [1233] = "", [1234] = "", [1222] = "" },
	[1224] = { [1225] = "", [1236] = "", [1214] = "", [1213] = "", [1235] = "" },
	[1225] = { [1235] = "", [1224] = "", [1214] = "", [1215] = "", [1237] = "", [1213] = "", [1236] = "", [1226] = "" },
	[1226] = { [1225] = "", [1236] = "", [1214] = "", [1238] = "", [1216] = "", [1237] = "", [1227] = "", [1215] = "" },
	[1227] = { [1238] = "", [1228] = "", [1217] = "", [1226] = "", [1216] = "", [1237] = "", [1239] = "", [1215] = "" },
	[1228] = { [1218] = "", [1238] = "", [1217] = "", [1240] = "", [1216] = "", [1227] = "", [1239] = "" },
	[1231] = { [1220] = "", [1219] = "", [1232] = "", [1221] = "", [1241] = "", [1243] = "", [1242] = "" },
	[1232] = { [1220] = "", [1221] = "", [1242] = "", [1222] = "", [1243] = "", [1244] = "", [1233] = "", [1231] = "" },
	[1233] = { [1243] = "", [1221] = "", [1232] = "", [1223] = "", [1245] = "", [1244] = "", [1234] = "", [1222] = "" },
	[1234] = { [869] = "", [1223] = "", [1245] = "", [1244] = "", [1233] = "", [1222] = "" },
	[1235] = { [1225] = "", [1236] = "", [1246] = "", [1224] = "", [1247] = "" },
	[1236] = { [1225] = "", [1247] = "", [1224] = "", [1226] = "", [1246] = "", [1237] = "", [1248] = "", [1235] = "" },
	[1237] = { [1225] = "", [1236] = "", [1249] = "", [1247] = "", [1227] = "", [1238] = "", [1248] = "", [1226] = "" },
	[1238] = { [1248] = "", [1228] = "", [1249] = "", [1239] = "", [1250] = "", [1237] = "", [1227] = "", [1226] = "" },
	[1239] = { [1238] = "", [1249] = "", [1240] = "", [1250] = "", [1251] = "", [1227] = "", [1228] = "" },
	[1240] = { [1251] = "", [1250] = "", [1252] = "", [1241] = "", [1239] = "", [1228] = "" },
	[1241] = { [1253] = "", [1251] = "", [1240] = "", [1252] = "", [1242] = "", [1231] = "" },
	[1242] = { [1253] = "", [1252] = "", [1232] = "", [1243] = "", [1241] = "", [1254] = "", [1231] = "" },
	[1243] = { [1253] = "", [1233] = "", [1232] = "", [1255] = "", [1242] = "", [1244] = "", [1254] = "", [1231] = "" },
	[1244] = { [1256] = "", [1245] = "", [1232] = "", [1234] = "", [1243] = "", [1255] = "", [1254] = "", [1233] = "" },
	[1245] = { [1256] = "", [873] = "", [869] = "", [1233] = "", [1244] = "", [1255] = "", [1234] = "" },
	[1246] = { [1257] = "", [1247] = "", [1236] = "", [1258] = "", [1235] = "" },
	[1247] = { [1257] = "", [1236] = "", [1237] = "", [1259] = "", [1246] = "", [1258] = "", [1248] = "", [1235] = "" },
	[1248] = { [1238] = "", [1247] = "", [1249] = "", [1258] = "", [1236] = "", [1237] = "", [1260] = "", [1259] = "" },
	[1249] = { [1238] = "", [1248] = "", [1239] = "", [1261] = "", [1250] = "", [1237] = "", [1260] = "", [1259] = "" },
	[1250] = { [1238] = "", [1260] = "", [1249] = "", [1240] = "", [1251] = "", [1261] = "", [1239] = "", [1262] = "" },
	[1251] = { [1261] = "", [1252] = "", [1240] = "", [1263] = "", [1250] = "", [1241] = "", [1239] = "", [1262] = "" },
	[1252] = { [1251] = "", [1253] = "", [1240] = "", [1242] = "", [1263] = "", [1241] = "", [1264] = "", [1262] = "" },
	[1253] = { [1263] = "", [1243] = "", [1265] = "", [1242] = "", [1252] = "", [1264] = "", [1254] = "", [1241] = "" },
	[1254] = { [1253] = "", [1264] = "", [1244] = "", [1265] = "", [1242] = "", [1255] = "", [1243] = "", [1266] = "" },
	[1255] = { [1256] = "", [1265] = "", [1245] = "", [1267] = "", [1243] = "", [1244] = "", [1254] = "", [1266] = "" },
	[1256] = { [873] = "", [877] = "", [869] = "", [1267] = "", [1245] = "", [1255] = "", [1244] = "", [1266] = "" },
	[1257] = { [1247] = "", [1246] = "", [1258] = "", [1269] = "", [1268] = "" },
	[1258] = { [1247] = "", [1257] = "", [1248] = "", [1270] = "", [1246] = "", [1268] = "", [1269] = "", [1259] = "" },
	[1259] = { [1271] = "", [1247] = "", [1249] = "", [1270] = "", [1269] = "", [1258] = "", [1248] = "", [1260] = "" },
	[1260] = { [1271] = "", [1272] = "", [1249] = "", [1270] = "", [1250] = "", [1261] = "", [1248] = "", [1259] = "" },
	[1261] = { [1272] = "", [1271] = "", [1249] = "", [1251] = "", [1250] = "", [1273] = "", [1260] = "", [1262] = "" },
	[1262] = { [1251] = "", [1272] = "", [1252] = "", [1263] = "", [1250] = "", [1261] = "", [1274] = "", [1273] = "" },
	[1263] = { [1251] = "", [1273] = "", [1253] = "", [1275] = "", [1252] = "", [1264] = "", [1274] = "", [1262] = "" },
	[1264] = { [1253] = "", [1274] = "", [1265] = "", [1276] = "", [1252] = "", [1275] = "", [1254] = "", [1263] = "" },
	[1265] = { [1253] = "", [1277] = "", [1275] = "", [1255] = "", [1276] = "", [1264] = "", [1254] = "", [1266] = "" },
	[1266] = { [1256] = "", [1277] = "", [1276] = "", [1267] = "", [1265] = "", [1255] = "", [1254] = "", [1278] = "" },
	[1267] = { [1256] = "", [1277] = "", [873] = "", [877] = "", [1278] = "", [1255] = "", [881] = "", [1266] = "" },
	[1268] = { [1257] = "", [1280] = "", [1258] = "", [1269] = "", [1279] = "" },
	[1269] = { [1279] = "", [1257] = "", [1259] = "", [1270] = "", [1280] = "", [1258] = "", [1268] = "", [1281] = "" },
	[1270] = { [1271] = "", [1281] = "", [1260] = "", [1282] = "", [1280] = "", [1258] = "", [1269] = "", [1259] = "" },
	[1271] = { [1272] = "", [1281] = "", [1261] = "", [1270] = "", [1283] = "", [1282] = "", [1260] = "", [1259] = "" },
	[1272] = { [1271] = "", [1282] = "", [1262] = "", [1284] = "", [1260] = "", [1261] = "", [1283] = "", [1273] = "" },
	[1273] = { [1272] = "", [1285] = "", [1283] = "", [1284] = "", [1263] = "", [1261] = "", [1274] = "", [1262] = "" },
	[1274] = { [1286] = "", [1285] = "", [1264] = "", [1284] = "", [1263] = "", [1275] = "", [1273] = "", [1262] = "" },
	[1275] = { [1286] = "", [1285] = "", [1265] = "", [1287] = "", [1263] = "", [1264] = "", [1274] = "", [1276] = "" },
	[1276] = { [1286] = "", [1277] = "", [1264] = "", [1288] = "", [1265] = "", [1275] = "", [1287] = "", [1266] = "" },
	[1277] = { [1287] = "", [1289] = "", [1278] = "", [1267] = "", [1276] = "", [1265] = "", [1288] = "", [1266] = "" },
	[1278] = { [885] = "", [1277] = "", [881] = "", [1267] = "", [877] = "", [1289] = "", [1288] = "", [1266] = "" },
	[1279] = { [1291] = "", [1290] = "", [1280] = "", [1268] = "", [1269] = "" },
	[1280] = { [1291] = "", [1290] = "", [1292] = "", [1270] = "", [1281] = "", [1268] = "", [1269] = "", [1279] = "" },
	[1281] = { [1292] = "", [1291] = "", [1271] = "", [1270] = "", [1280] = "", [1282] = "", [1269] = "" },
	[1282] = { [1272] = "", [1270] = "", [1294] = "", [1271] = "", [1283] = "", [1281] = "" },
	[1283] = { [1271] = "", [1273] = "", [1284] = "", [1272] = "", [1282] = "", [1294] = "", [1295] = "" },
	[1284] = { [1272] = "", [1285] = "", [1294] = "", [1274] = "", [1296] = "", [1295] = "", [1283] = "", [1273] = "" },
	[1285] = { [1296] = "", [1295] = "", [1286] = "", [1284] = "", [1297] = "", [1275] = "", [1274] = "", [1273] = "" },
	[1286] = { [1298] = "", [1285] = "", [1296] = "", [1297] = "", [1276] = "", [1275] = "", [1274] = "", [1287] = "" },
	[1287] = { [1286] = "", [1277] = "", [1299] = "", [1297] = "", [1276] = "", [1275] = "", [1288] = "", [1298] = "" },
	[1288] = { [1298] = "", [1277] = "", [1278] = "", [1300] = "", [1276] = "", [1299] = "", [1287] = "", [1289] = "" },
	[1289] = { [889] = "", [1277] = "", [1288] = "", [881] = "", [1278] = "", [1299] = "", [1300] = "", [885] = "" },
	[1290] = { [1291] = "", [1302] = "", [1280] = "", [1301] = "", [1279] = "" },
	[1291] = { [1292] = "", [1302] = "", [1301] = "", [1290] = "", [1280] = "", [1281] = "", [1303] = "", [1279] = "" },
	[1292] = { [1291] = "", [1302] = "", [1304] = "", [1280] = "", [1303] = "", [1281] = "" },
	[1294] = { [1304] = "", [1306] = "", [1284] = "", [1283] = "", [1282] = "", [1305] = "", [1295] = "" },
	[1295] = { [1306] = "", [1285] = "", [1305] = "", [1284] = "", [1307] = "", [1296] = "", [1283] = "", [1294] = "" },
	[1296] = { [1307] = "", [1285] = "", [1306] = "", [1284] = "", [1286] = "", [1308] = "", [1297] = "", [1295] = "" },
	[1297] = { [1296] = "", [1308] = "", [1307] = "", [1286] = "", [1309] = "", [1298] = "", [1287] = "", [1285] = "" },
	[1298] = { [1286] = "", [1309] = "", [1310] = "", [1297] = "", [1308] = "", [1299] = "", [1287] = "", [1288] = "" },
	[1299] = { [1298] = "", [1289] = "", [1310] = "", [1309] = "", [1311] = "", [1300] = "", [1287] = "", [1288] = "" },
	[1300] = { [893] = "", [1289] = "", [1310] = "", [889] = "", [1311] = "", [1299] = "", [1288] = "", [885] = "" },
	[1301] = { [1291] = "", [1302] = "", [1313] = "", [1290] = "", [1312] = "" },
	[1302] = { [1291] = "", [1301] = "", [1313] = "", [1290] = "", [1314] = "", [1292] = "", [1303] = "", [1312] = "" },
	[1303] = { [1291] = "", [1302] = "", [1313] = "", [1315] = "", [1292] = "", [1314] = "", [1304] = "" },
	[1304] = { [1292] = "", [1314] = "", [1294] = "", [1315] = "", [1305] = "", [1303] = "", [1316] = "" },
	[1305] = { [1306] = "", [1317] = "", [1295] = "", [1315] = "", [1316] = "", [1294] = "", [1304] = "" },
	[1306] = { [1307] = "", [1316] = "", [1317] = "", [1296] = "", [1318] = "", [1305] = "", [1294] = "", [1295] = "" },
	[1307] = { [1306] = "", [1308] = "", [1317] = "", [1297] = "", [1318] = "", [1296] = "", [1319] = "", [1295] = "" },
	[1308] = { [1307] = "", [1309] = "", [1298] = "", [1297] = "", [1318] = "", [1320] = "", [1319] = "", [1296] = "" },
	[1309] = { [1298] = "", [1320] = "", [1310] = "", [1297] = "", [1299] = "", [1321] = "", [1319] = "", [1308] = "" },
	[1310] = { [1298] = "", [1309] = "", [1320] = "", [1300] = "", [1322] = "", [1321] = "", [1311] = "", [1299] = "" },
	[1311] = { [1321] = "", [893] = "", [1310] = "", [1322] = "", [897] = "", [1299] = "", [1300] = "", [889] = "" },
	[1312] = { [1301] = "", [1313] = "", [1302] = "" },
	[1313] = { [1301] = "", [1303] = "", [1302] = "", [1314] = "", [1312] = "" },
	[1314] = { [1302] = "", [1313] = "", [1315] = "", [1303] = "", [1304] = "" },
	[1315] = { [1305] = "", [1316] = "", [1314] = "", [1303] = "", [1304] = "" },
	[1316] = { [1306] = "", [1317] = "", [1315] = "", [1305] = "", [1304] = "" },
	[1317] = { [1306] = "", [1318] = "", [1307] = "", [1305] = "", [1316] = "" },
	[1318] = { [1306] = "", [1308] = "", [1317] = "", [1319] = "", [1307] = "" },
	[1319] = { [1307] = "", [1320] = "", [2179] = "", [1308] = "", [1318] = "", [2180] = "", [1309] = "", [2820] = "" },
	[1320] = { [2181] = "", [1309] = "", [1310] = "", [2180] = "", [2179] = "", [1321] = "", [1319] = "", [1308] = "" },
	[1321] = { [2182] = "", [1320] = "", [1310] = "", [1311] = "", [2180] = "", [2181] = "", [1322] = "", [1309] = "" },
	[1322] = { [2182] = "", [893] = "", [1310] = "", [2181] = "", [897] = "", [1321] = "", [1311] = "", [901] = "" },
	[1323] = { [1335] = "", [1334] = "", [3608] = "", [3609] = "", [3607] = "", [1324] = "" },
	[1324] = { [1335] = "", [1336] = "", [1334] = "", [1323] = "", [1325] = "" },
	[1325] = { [1324] = "", [1336] = "", [1326] = "", [1335] = "", [1337] = "" },
	[1326] = { [1336] = "", [1327] = "", [1338] = "", [1325] = "", [1337] = "" },
	[1327] = { [1339] = "", [1328] = "", [1326] = "", [1338] = "", [1337] = "" },
	[1328] = { [1329] = "", [1327] = "", [1339] = "", [1338] = "", [1340] = "" },
	[1329] = { [1339] = "", [1328] = "", [1340] = "", [1330] = "", [1341] = "" },
	[1330] = { [1331] = "", [1340] = "", [1329] = "", [1342] = "", [1341] = "" },
	[1331] = { [1330] = "", [1341] = "", [1343] = "", [1332] = "", [1342] = "" },
	[1332] = { [1331] = "", [1333] = "", [1343] = "", [1344] = "", [1342] = "" },
	[1333] = { [1343] = "", [1344] = "", [1332] = "" },
	[1334] = {
		[3608] = "",
		[1345] = "",
		[1323] = "",
		[3609] = "",
		[1346] = "",
		[1335] = "",
		[3611] = "",
		[1324] = "",
		[3610] = "",
	},
	[1335] = { [1324] = "", [1336] = "", [1334] = "", [1345] = "", [1323] = "", [1325] = "", [1346] = "", [1347] = "" },
	[1336] = { [1335] = "", [1346] = "", [1347] = "", [1348] = "", [1326] = "", [1324] = "", [1325] = "", [1337] = "" },
	[1337] = { [1347] = "", [1336] = "", [1349] = "", [1327] = "", [1326] = "", [1338] = "", [1325] = "", [1348] = "" },
	[1338] = { [1339] = "", [1328] = "", [1350] = "", [1327] = "", [1326] = "", [1348] = "", [1349] = "", [1337] = "" },
	[1339] = { [1329] = "", [1328] = "", [1350] = "", [1327] = "", [1349] = "", [1351] = "", [1338] = "", [1340] = "" },
	[1340] = { [1339] = "", [1328] = "", [1350] = "", [1330] = "", [1352] = "", [1329] = "", [1351] = "", [1341] = "" },
	[1341] = { [1329] = "", [1340] = "", [1331] = "", [1330] = "", [1352] = "", [1353] = "", [1351] = "", [1342] = "" },
	[1342] = { [1331] = "", [1352] = "", [1332] = "", [1330] = "", [1353] = "", [1343] = "", [1354] = "", [1341] = "" },
	[1343] = { [1354] = "", [1355] = "", [1333] = "", [1332] = "", [1353] = "", [1344] = "", [1331] = "", [1342] = "" },
	[1344] = { [1354] = "", [1332] = "", [1343] = "", [1333] = "", [1355] = "" },
	[1345] = {
		[3612] = "",
		[1357] = "",
		[1356] = "",
		[1442] = "Jump1",
		[1346] = "",
		[1335] = "",
		[3611] = "",
		[1334] = "",
		[3610] = "",
	},
	[1346] = { [1335] = "", [1357] = "", [1334] = "", [1356] = "", [1336] = "", [1358] = "", [1347] = "", [1345] = "" },
	[1347] = { [1335] = "", [1336] = "", [1359] = "", [1357] = "", [1337] = "", [1346] = "", [1358] = "", [1348] = "" },
	[1348] = { [1360] = "", [1336] = "", [1359] = "", [1358] = "", [1338] = "", [1349] = "", [1347] = "", [1337] = "" },
	[1349] = { [1360] = "", [1359] = "", [1350] = "", [1339] = "", [1361] = "", [1348] = "", [1338] = "", [1337] = "" },
	[1350] = { [1339] = "", [1362] = "", [1360] = "", [1340] = "", [1361] = "", [1351] = "", [1349] = "", [1338] = "" },
	[1351] = { [1339] = "", [1362] = "", [1350] = "", [1340] = "", [1352] = "", [1361] = "", [1341] = "", [1363] = "" },
	[1352] = { [1364] = "", [1362] = "", [1342] = "", [1340] = "", [1353] = "", [1363] = "", [1351] = "", [1341] = "" },
	[1353] = { [1364] = "", [1363] = "", [1354] = "", [1365] = "", [1352] = "", [1343] = "", [1342] = "", [1341] = "" },
	[1354] = { [1364] = "", [1366] = "", [1344] = "", [1365] = "", [1353] = "", [1343] = "", [1355] = "", [1342] = "" },
	[1355] = { [1354] = "", [1366] = "", [1344] = "", [1343] = "", [1365] = "" },
	[1356] = {
		[3612] = "",
		[1357] = "",
		[1368] = "",
		[1346] = "",
		[3613] = "",
		[3611] = "",
		[3614] = "",
		[1450] = "Jump1",
		[1367] = "",
		[1345] = "",
	},
	[1357] = { [1367] = "", [1345] = "", [1356] = "", [1347] = "", [1369] = "", [1368] = "", [1346] = "", [1358] = "" },
	[1358] = { [1370] = "", [1357] = "", [1359] = "", [1347] = "", [1369] = "", [1368] = "", [1346] = "", [1348] = "" },
	[1359] = { [1360] = "", [1369] = "", [1371] = "", [1349] = "", [1370] = "", [1358] = "", [1347] = "", [1348] = "" },
	[1360] = { [1370] = "", [1350] = "", [1359] = "", [1372] = "", [1361] = "", [1371] = "", [1349] = "", [1348] = "" },
	[1361] = { [1360] = "", [1362] = "", [1350] = "", [1371] = "", [1351] = "", [1373] = "", [1349] = "", [1372] = "" },
	[1362] = { [1374] = "", [1372] = "", [1350] = "", [1352] = "", [1361] = "", [1373] = "", [1351] = "", [1363] = "" },
	[1363] = { [1374] = "", [1362] = "", [1373] = "", [1375] = "", [1352] = "", [1353] = "", [1351] = "", [1364] = "" },
	[1364] = { [1354] = "", [1374] = "", [1376] = "", [1375] = "", [1352] = "", [1365] = "", [1353] = "", [1363] = "" },
	[1365] = { [1364] = "", [1366] = "", [1355] = "", [1375] = "", [1353] = "", [1377] = "", [1354] = "", [1376] = "" },
	[1366] = { [1354] = "", [1365] = "", [1377] = "", [1376] = "", [1355] = "" },
	[1367] = {
		[3612] = "",
		[1357] = "",
		[1356] = "",
		[1368] = "",
		[3613] = "",
		[1379] = "",
		[3614] = "",
		[1450] = "Jump1",
		[1458] = "Jump1",
		[3615] = "",
		[1378] = "",
	},
	[1368] = { [1367] = "", [1379] = "", [1356] = "", [1378] = "", [1369] = "", [1380] = "", [1358] = "", [1357] = "" },
	[1369] = { [1379] = "", [1357] = "", [1380] = "", [1359] = "", [1370] = "", [1368] = "", [1358] = "", [1381] = "" },
	[1370] = { [1360] = "", [1382] = "", [1359] = "", [1380] = "", [1381] = "", [1371] = "", [1358] = "", [1369] = "" },
	[1371] = { [1360] = "", [1382] = "", [1359] = "", [1381] = "", [1370] = "", [1361] = "", [1383] = "", [1372] = "" },
	[1372] = { [1360] = "", [1362] = "", [1371] = "", [1382] = "", [1383] = "", [1384] = "", [1373] = "", [1361] = "" },
	[1373] = { [1374] = "", [1362] = "", [1385] = "", [1383] = "", [1384] = "", [1363] = "", [1361] = "", [1372] = "" },
	[1374] = { [1364] = "", [1362] = "", [1385] = "", [1375] = "", [1384] = "", [1386] = "", [1373] = "", [1363] = "" },
	[1375] = { [1374] = "", [1365] = "", [1385] = "", [1387] = "", [1376] = "", [1386] = "", [1364] = "", [1363] = "" },
	[1376] = { [1364] = "", [1366] = "", [1375] = "", [1365] = "", [1377] = "", [1386] = "", [1387] = "", [1388] = "" },
	[1377] = { [1366] = "", [1365] = "", [1387] = "", [1388] = "", [1376] = "" },
	[1378] = {
		[3615] = "",
		[1389] = "",
		[1368] = "",
		[1390] = "",
		[3616] = "",
		[1379] = "",
		[3614] = "",
		[1458] = "Jump1",
		[1466] = "Jump1",
		[3617] = "",
		[1367] = "",
	},
	[1379] = { [1367] = "", [1389] = "", [1378] = "", [1380] = "", [1369] = "", [1368] = "", [1390] = "", [1391] = "" },
	[1380] = { [1381] = "", [1379] = "", [1370] = "", [1392] = "", [1369] = "", [1368] = "", [1390] = "", [1391] = "" },
	[1381] = { [1370] = "", [1392] = "", [1380] = "", [1371] = "", [1369] = "", [1393] = "", [1382] = "", [1391] = "" },
	[1382] = { [1393] = "", [1392] = "", [1371] = "", [1394] = "", [1381] = "", [1383] = "", [1370] = "", [1372] = "" },
	[1383] = { [1393] = "", [1382] = "", [1371] = "", [1384] = "", [1394] = "", [1395] = "", [1373] = "", [1372] = "" },
	[1384] = { [1374] = "", [1394] = "", [1395] = "", [1396] = "", [1383] = "", [1385] = "", [1373] = "", [1372] = "" },
	[1385] = { [1374] = "", [1397] = "", [1395] = "", [1375] = "", [1384] = "", [1386] = "", [1373] = "", [1396] = "" },
	[1386] = { [1374] = "", [1387] = "", [1385] = "", [1375] = "", [1396] = "", [1398] = "", [1397] = "", [1376] = "" },
	[1387] = { [1397] = "", [1388] = "", [1399] = "", [1375] = "", [1377] = "", [1386] = "", [1398] = "", [1376] = "" },
	[1388] = { [1387] = "", [1377] = "", [1399] = "", [1398] = "", [1376] = "" },
	[1389] = {
		[1401] = "",
		[1378] = "",
		[3618] = "",
		[1390] = "",
		[3616] = "",
		[1379] = "",
		[3617] = "",
		[1466] = "Jump1",
		[1474] = "Jump1",
		[1400] = "",
		[3615] = "",
	},
	[1390] = {
		[1401] = "",
		[1389] = "",
		[1402] = "",
		[1400] = "",
		[1379] = "",
		[3551] = "",
		[1378] = "",
		[1380] = "",
		[1391] = "",
	},
	[1391] = {
		[1401] = "",
		[1402] = "",
		[1390] = "",
		[1392] = "",
		[3551] = "",
		[1403] = "",
		[1381] = "",
		[1380] = "",
		[1379] = "",
		[3550] = "",
	},
	[1392] = {
		[1382] = "",
		[1393] = "",
		[3549] = "",
		[3551] = "",
		[3550] = "",
		[1402] = "",
		[1403] = "",
		[1381] = "",
		[1404] = "",
		[1380] = "",
		[1391] = "",
	},
	[1393] = {
		[1382] = "",
		[3547] = "",
		[3548] = "",
		[3549] = "",
		[3551] = "",
		[3550] = "",
		[1392] = "",
		[1383] = "",
		[1403] = "",
		[1394] = "",
		[1404] = "",
		[1381] = "",
		[1405] = "",
	},
	[1394] = {
		[1406] = "",
		[1382] = "",
		[1395] = "",
		[3546] = "",
		[3549] = "",
		[3547] = "",
		[3548] = "",
		[1393] = "",
		[1383] = "",
		[1404] = "",
		[1384] = "",
		[1405] = "",
	},
	[1395] = {
		[1406] = "",
		[3547] = "",
		[1385] = "",
		[3546] = "",
		[1407] = "",
		[3548] = "",
		[3545] = "",
		[1394] = "",
		[1384] = "",
		[1383] = "",
		[1396] = "",
		[1405] = "",
	},
	[1396] = {
		[1406] = "",
		[3547] = "",
		[1385] = "",
		[3544] = "",
		[1386] = "",
		[1407] = "",
		[3545] = "",
		[3546] = "",
		[1384] = "",
		[1395] = "",
		[1397] = "",
		[1408] = "",
	},
	[1397] = {
		[1385] = "",
		[1387] = "",
		[3544] = "",
		[1386] = "",
		[3543] = "",
		[1407] = "",
		[3542] = "",
		[1396] = "",
		[1409] = "",
		[1398] = "",
		[1408] = "",
	},
	[1398] = {
		[1410] = "",
		[1387] = "",
		[1386] = "",
		[1388] = "",
		[3542] = "",
		[3541] = "",
		[1408] = "",
		[1409] = "",
		[1397] = "",
		[1399] = "",
	},
	[1399] = { [1410] = "", [1387] = "", [1409] = "", [1398] = "", [1388] = "" },
	[1400] = {
		[3533] = "",
		[1389] = "",
		[3535] = "",
		[3534] = "",
		[1390] = "",
		[2152] = "",
		[2153] = "",
		[3617] = "",
		[2158] = "",
		[1401] = "",
		[3618] = "",
	},
	[1401] = {
		[3533] = "",
		[1389] = "",
		[1402] = "",
		[3535] = "",
		[3534] = "",
		[3536] = "",
		[1390] = "",
		[2152] = "",
		[1400] = "",
		[2153] = "",
		[1391] = "",
	},
	[1402] = {
		[1401] = "",
		[3536] = "",
		[1390] = "",
		[3563] = "",
		[1392] = "",
		[2153] = "",
		[1403] = "",
		[3537] = "",
		[3531] = "",
		[1391] = "",
	},
	[1403] = {
		[1393] = "",
		[3561] = "",
		[3524] = "",
		[3563] = "",
		[1392] = "",
		[3562] = "",
		[1404] = "",
		[1402] = "",
		[1391] = "",
	},
	[1404] = { [3561] = "", [1392] = "", [1393] = "", [1403] = "", [1394] = "", [3562] = "", [3560] = "", [1405] = "" },
	[1405] = { [1406] = "", [3561] = "", [1393] = "", [3560] = "", [1394] = "", [1404] = "", [1395] = "", [3559] = "" },
	[1406] = { [1407] = "", [3559] = "", [1395] = "", [3560] = "", [1394] = "", [3558] = "", [1396] = "", [1405] = "" },
	[1407] = { [1406] = "", [1395] = "", [1397] = "", [1396] = "", [3558] = "", [1408] = "", [3559] = "" },
	[1408] = { [1407] = "", [1398] = "", [3558] = "", [1396] = "", [3556] = "", [1397] = "", [1409] = "" },
	[1409] = { [3557] = "", [1410] = "", [3566] = "", [1408] = "", [1399] = "", [1397] = "", [1398] = "" },
	[1410] = { [1398] = "", [3565] = "", [3554] = "", [1399] = "", [1409] = "", [3555] = "" },
	[1411] = { [1420] = "", [1412] = "", [1419] = "" },
	[1412] = { [1421] = "", [1419] = "", [1413] = "", [1420] = "", [1411] = "" },
	[1413] = { [1414] = "", [1421] = "", [1420] = "", [1412] = "", [1422] = "" },
	[1414] = { [1422] = "", [1413] = "", [1421] = "", [1423] = "", [1415] = "" },
	[1415] = { [1414] = "", [1422] = "", [1416] = "", [1424] = "", [1423] = "" },
	[1416] = { [1425] = "", [1417] = "", [1423] = "", [1424] = "", [1415] = "" },
	[1417] = { [1425] = "", [1418] = "", [1416] = "", [1426] = "", [1424] = "" },
	[1418] = { [1323] = "", [1425] = "", [1426] = "", [1417] = "" },
	[1419] = { [1428] = "", [1412] = "", [1427] = "", [1420] = "", [1411] = "" },
	[1420] = { [1428] = "", [1412] = "", [1419] = "", [1427] = "", [1413] = "", [1421] = "", [1429] = "", [1411] = "" },
	[1421] = { [1414] = "", [1412] = "", [1428] = "", [1430] = "", [1420] = "", [1422] = "", [1429] = "", [1413] = "" },
	[1422] = { [1414] = "", [1430] = "", [1421] = "", [1415] = "", [1413] = "", [1431] = "", [1429] = "", [1423] = "" },
	[1423] = { [1414] = "", [1422] = "", [1430] = "", [1416] = "", [1432] = "", [1424] = "", [1431] = "", [1415] = "" },
	[1424] = { [1431] = "", [1425] = "", [1417] = "", [1433] = "", [1432] = "", [1416] = "", [1423] = "", [1415] = "" },
	[1425] = { [1432] = "", [1434] = "", [1418] = "", [1417] = "", [1416] = "", [1433] = "", [1426] = "", [1424] = "" },
	[1426] = { [1434] = "", [1334] = "", [1417] = "", [1418] = "", [1323] = "", [1433] = "", [1425] = "" },
	[1427] = { [1428] = "", [1419] = "", [1420] = "", [1435] = "" },
	[1428] = { [1435] = "", [1421] = "", [1427] = "", [1419] = "", [1420] = "", [1429] = "", [1437] = "" },
	[1429] = { [1428] = "", [1421] = "", [1422] = "", [1420] = "", [1438] = "", [1430] = "", [1437] = "" },
	[1430] = { [1439] = "", [1422] = "", [1437] = "", [1423] = "", [1438] = "", [1421] = "", [1429] = "", [1431] = "" },
	[1431] = { [1439] = "", [1430] = "", [1438] = "", [1424] = "", [1432] = "", [1422] = "", [1423] = "" },
	[1432] = { [1439] = "", [1425] = "", [1424] = "", [1433] = "", [1431] = "", [1423] = "" },
	[1433] = { [1425] = "", [1426] = "", [1434] = "", [1432] = "", [1442] = "", [1424] = "" },
	[1434] = { [1345] = "", [1425] = "", [1334] = "", [1433] = "", [1323] = "", [1442] = "", [1426] = "" },
	[1435] = { [1428] = "", [1427] = "", [1444] = "", [1443] = "" },
	[1437] = { [1428] = "", [1430] = "", [1444] = "", [3606] = "", [1438] = "", [1429] = "", [1445] = "" },
	[1438] = { [1439] = "", [1430] = "", [3606] = "", [1445] = "", [1431] = "", [1429] = "", [1437] = "" },
	[1439] = { [1430] = "", [3606] = "", [1438] = "", [1448] = "", [1432] = "", [1431] = "" },
	[1442] = { [1449] = "", [1434] = "", [1334] = "", [1433] = "", [1356] = "", [1345] = "", [1450] = "" },
	[1443] = { [1435] = "", [1451] = "", [1444] = "", [1452] = "" },
	[1444] = { [1435] = "", [1451] = "", [1437] = "", [1445] = "", [1453] = "", [1443] = "", [1452] = "" },
	[1445] = { [1452] = "", [1453] = "", [3606] = "", [1438] = "", [1444] = "", [1437] = "" },
	[1448] = { [1449] = "", [3606] = "", [1457] = "", [1439] = "", [1456] = "" },
	[1449] = { [1456] = "", [1450] = "", [1442] = "", [1458] = "", [1448] = "", [1457] = "" },
	[1450] = { [1449] = "", [1458] = "", [1356] = "", [1367] = "", [1345] = "", [1442] = "", [1457] = "" },
	[1451] = { [1443] = "", [1444] = "", [1460] = "", [1452] = "", [1459] = "" },
	[1452] = { [1444] = "", [1451] = "", [1443] = "", [1461] = "", [1445] = "", [1460] = "", [1453] = "", [1459] = "" },
	[1453] = { [1462] = "", [1460] = "", [1444] = "", [3606] = "", [1445] = "", [1461] = "", [1452] = "" },
	[1456] = { [1449] = "", [1465] = "", [3606] = "", [1463] = "", [1457] = "", [1464] = "", [1448] = "" },
	[1457] = { [1449] = "", [1465] = "", [1464] = "", [1450] = "", [1466] = "", [1458] = "", [1456] = "", [1448] = "" },
	[1458] = { [1449] = "", [1466] = "", [1356] = "", [1378] = "", [1367] = "", [1457] = "", [1465] = "", [1450] = "" },
	[1459] = { [1451] = "", [1468] = "", [1460] = "", [1467] = "", [1452] = "" },
	[1460] = { [1469] = "", [1451] = "", [1468] = "", [1459] = "", [1453] = "", [1461] = "", [1467] = "", [1452] = "" },
	[1461] = { [1469] = "", [1468] = "", [1453] = "", [3606] = "", [1470] = "", [1460] = "", [1462] = "", [1452] = "" },
	[1462] = { [1471] = "", [1469] = "", [1453] = "", [3606] = "", [1463] = "", [1470] = "", [1461] = "" },
	[1463] = { [1462] = "", [3606] = "", [1472] = "", [1471] = "", [1470] = "", [1464] = "", [1456] = "" },
	[1464] = { [1471] = "", [1465] = "", [1473] = "", [1472] = "", [3606] = "", [1463] = "", [1457] = "", [1456] = "" },
	[1465] = { [1474] = "", [1466] = "", [1473] = "", [1472] = "", [1458] = "", [1457] = "", [1464] = "", [1456] = "" },
	[1466] = { [1474] = "", [1458] = "", [1473] = "", [1389] = "", [1378] = "", [1457] = "", [1367] = "", [1465] = "" },
	[1467] = { [1476] = "", [1475] = "", [1460] = "", [1468] = "", [1459] = "" },
	[1468] = { [1476] = "", [1477] = "", [1461] = "", [1475] = "", [1469] = "", [1460] = "", [1467] = "", [1459] = "" },
	[1469] = { [1462] = "", [1477] = "", [1468] = "", [1476] = "", [1461] = "", [1460] = "", [1470] = "", [1478] = "" },
	[1470] = { [1469] = "", [1477] = "", [1461] = "", [1471] = "", [1479] = "", [1463] = "", [1462] = "", [1478] = "" },
	[1471] = { [1462] = "", [1478] = "", [1480] = "", [1472] = "", [1464] = "", [1470] = "", [1463] = "", [1479] = "" },
	[1472] = { [1471] = "", [1465] = "", [1480] = "", [1479] = "", [1481] = "", [1463] = "", [1473] = "", [1464] = "" },
	[1473] = { [1474] = "", [1465] = "", [1481] = "", [1472] = "", [1480] = "", [1466] = "", [1482] = "", [1464] = "" },
	[1474] = { [1482] = "", [1466] = "", [1473] = "", [1400] = "", [1389] = "", [1378] = "", [1481] = "", [1465] = "" },
	[1475] = { [1476] = "", [1468] = "", [3631] = "", [3632] = "", [1467] = "", [3472] = "" },
	[1476] = { [1469] = "", [1477] = "", [1468] = "", [2103] = "", [1475] = "", [1467] = "", [3472] = "" },
	[1477] = {
		[1469] = "",
		[1468] = "",
		[1470] = "",
		[3472] = "",
		[1476] = "",
		[2103] = "",
		[2106] = "",
		[2105] = "",
		[3468] = "",
		[1478] = "",
	},
	[1478] = {
		[1469] = "",
		[1477] = "",
		[2105] = "",
		[1470] = "",
		[3472] = "",
		[1471] = "",
		[3468] = "",
		[2107] = "",
		[2106] = "",
		[2103] = "",
		[1479] = "",
	},
	[1479] = {
		[2106] = "",
		[2105] = "",
		[1472] = "",
		[1470] = "",
		[3472] = "",
		[1471] = "",
		[2103] = "",
		[1480] = "",
		[2149] = "",
		[2148] = "",
		[2107] = "",
		[3468] = "",
		[1478] = "",
	},
	[1480] = {
		[2148] = "",
		[1481] = "",
		[2149] = "",
		[1471] = "",
		[3468] = "",
		[1473] = "",
		[2106] = "",
		[2158] = "",
		[2153] = "",
		[1472] = "",
		[1479] = "",
	},
	[1481] = {
		[2158] = "",
		[1472] = "",
		[2154] = "",
		[2152] = "",
		[1474] = "",
		[2153] = "",
		[2107] = "",
		[2156] = "",
		[1482] = "",
		[1480] = "",
		[1473] = "",
	},
	[1482] = {
		[2158] = "",
		[1389] = "",
		[2155] = "",
		[2154] = "",
		[2159] = "",
		[1400] = "",
		[1473] = "",
		[2107] = "",
		[2156] = "",
		[1474] = "",
		[1481] = "",
		[2153] = "",
	},
	[1483] = { [1486] = "", [1487] = "", [1484] = "" },
	[1484] = { [1485] = "", [1487] = "", [1488] = "", [1486] = "", [400] = "", [1483] = "" },
	[1485] = { [401] = "", [1487] = "", [1488] = "", [412] = "", [400] = "", [1484] = "" },
	[1486] = { [1487] = "", [1489] = "", [1484] = "", [1490] = "", [1483] = "" },
	[1487] = { [1486] = "", [1491] = "", [1490] = "", [1489] = "", [1488] = "", [1485] = "", [1484] = "", [1483] = "" },
	[1488] = { [1485] = "", [1491] = "", [1487] = "", [424] = "", [412] = "", [1490] = "", [400] = "", [1484] = "" },
	[1489] = { [1493] = "", [1490] = "", [1487] = "", [1486] = "", [1492] = "" },
	[1490] = { [1493] = "", [1491] = "", [1487] = "", [1489] = "", [1488] = "", [1492] = "", [1494] = "", [1486] = "" },
	[1491] = { [1493] = "", [1494] = "", [1490] = "", [436] = "", [1488] = "", [1487] = "", [412] = "", [424] = "" },
	[1492] = { [1493] = "", [1490] = "", [1489] = "", [1495] = "", [1496] = "" },
	[1493] = { [1495] = "", [1494] = "", [1490] = "", [1489] = "", [1491] = "", [1496] = "", [1497] = "", [1492] = "" },
	[1494] = { [1493] = "", [1491] = "", [1490] = "", [1496] = "", [448] = "", [436] = "", [1497] = "", [424] = "" },
	[1495] = { [1493] = "", [1498] = "", [1492] = "", [1496] = "", [1499] = "" },
	[1496] = { [1493] = "", [1494] = "", [1492] = "", [1498] = "", [1500] = "", [1497] = "", [1495] = "", [1499] = "" },
	[1497] = { [1500] = "", [1494] = "", [1499] = "", [1496] = "", [460] = "", [1493] = "", [436] = "", [448] = "" },
	[1498] = { [1501] = "", [1499] = "", [1496] = "", [1495] = "", [1502] = "" },
	[1499] = { [1500] = "", [1498] = "", [1501] = "", [1496] = "", [1497] = "", [1503] = "", [1495] = "", [1502] = "" },
	[1500] = { [460] = "", [472] = "", [1499] = "", [1496] = "", [1502] = "", [1503] = "", [1497] = "", [448] = "" },
	[1501] = { [1505] = "", [1498] = "", [1499] = "", [1504] = "", [1502] = "" },
	[1502] = { [1505] = "", [1498] = "", [1499] = "", [1506] = "", [1504] = "", [1503] = "", [1500] = "", [1501] = "" },
	[1503] = { [1500] = "", [484] = "", [1499] = "", [1506] = "", [472] = "", [460] = "", [1502] = "", [1505] = "" },
	[1504] = { [1501] = "", [1508] = "", [1507] = "", [1502] = "", [1505] = "" },
	[1505] = { [1501] = "", [1507] = "", [1508] = "", [1506] = "", [1503] = "", [1504] = "", [1502] = "", [1509] = "" },
	[1506] = { [1505] = "", [1508] = "", [1509] = "", [484] = "", [472] = "", [1503] = "", [1502] = "", [496] = "" },
	[1507] = { [1505] = "", [1508] = "", [1510] = "", [1504] = "", [1511] = "" },
	[1508] = { [1507] = "", [1510] = "", [1509] = "", [1506] = "", [1512] = "", [1511] = "", [1505] = "", [1504] = "" },
	[1509] = { [1512] = "", [1508] = "", [1506] = "", [1505] = "", [1511] = "", [484] = "", [496] = "" },
	[1510] = { [1514] = "", [1508] = "", [1511] = "", [1507] = "", [1513] = "" },
	[1511] = { [1514] = "", [1507] = "", [1508] = "", [1510] = "", [1509] = "", [1515] = "", [1512] = "", [1513] = "" },
	[1512] = { [1514] = "", [520] = "", [1508] = "", [1509] = "", [1511] = "", [1515] = "", [496] = "" },
	[1513] = { [1514] = "", [1511] = "", [1510] = "" },
	[1514] = { [1512] = "", [520] = "", [1510] = "", [3167] = "", [1511] = "", [1515] = "", [1513] = "" },
	[1515] = { [1514] = "", [520] = "", [532] = "", [1511] = "", [1512] = "", [3167] = "" },
	[1517] = { [1528] = "", [1526] = "", [1527] = "", [1518] = "" },
	[1518] = { [1517] = "", [1519] = "", [1529] = "", [1527] = "", [1528] = "" },
	[1519] = { [1528] = "", [1520] = "", [1518] = "", [1530] = "", [1529] = "" },
	[1520] = { [1531] = "", [1519] = "", [3193] = "", [1530] = "", [3194] = "", [1529] = "", [1521] = "" },
	[1521] = { [1531] = "", [1532] = "", [1520] = "", [1530] = "", [1522] = "", [3194] = "", [3193] = "" },
	[1522] = { [1531] = "", [1532] = "", [1523] = "", [1533] = "", [1521] = "" },
	[1523] = { [1534] = "", [1533] = "", [1522] = "", [1532] = "" },
	[1526] = { [1517] = "", [1527] = "", [1537] = "", [1536] = "" },
	[1527] = { [1517] = "", [1526] = "", [1518] = "", [1537] = "", [1536] = "", [1538] = "", [1528] = "" },
	[1528] = { [1517] = "", [1519] = "", [1537] = "", [1518] = "", [1538] = "", [1529] = "", [1539] = "", [1527] = "" },
	[1529] = { [1528] = "", [1519] = "", [1520] = "", [1518] = "", [1540] = "", [1538] = "", [1539] = "", [1530] = "" },
	[1530] = { [1531] = "", [1519] = "", [1520] = "", [1529] = "", [1540] = "", [1541] = "", [1539] = "", [1521] = "" },
	[1531] = { [1542] = "", [1541] = "", [1520] = "", [1530] = "", [1540] = "", [1522] = "", [1532] = "", [1521] = "" },
	[1532] = { [1531] = "", [1541] = "", [1523] = "", [1542] = "", [1533] = "", [1522] = "", [1543] = "", [1521] = "" },
	[1533] = { [1542] = "", [1532] = "", [1523] = "", [1544] = "", [1534] = "", [1522] = "", [1543] = "" },
	[1534] = { [1545] = "", [1543] = "", [1523] = "", [1533] = "", [1544] = "" },
	[1536] = { [1547] = "", [1526] = "", [1546] = "", [1537] = "", [1527] = "" },
	[1537] = { [1547] = "", [1526] = "", [1546] = "", [1527] = "", [1538] = "", [1536] = "", [1528] = "", [1548] = "" },
	[1538] = { [1528] = "", [1547] = "", [1529] = "", [1527] = "", [1537] = "", [1548] = "", [1539] = "", [1549] = "" },
	[1539] = { [1528] = "", [1550] = "", [1530] = "", [1529] = "", [1538] = "", [1548] = "", [1540] = "", [1549] = "" },
	[1540] = { [1531] = "", [1541] = "", [1549] = "", [1529] = "", [1551] = "", [1530] = "", [1539] = "", [1550] = "" },
	[1541] = { [1531] = "", [1532] = "", [1551] = "", [1530] = "", [1540] = "", [1552] = "", [1542] = "", [1550] = "" },
	[1542] = { [1531] = "", [1541] = "", [1551] = "", [1533] = "", [1552] = "", [1553] = "", [1543] = "", [1532] = "" },
	[1543] = { [1554] = "", [1532] = "", [1534] = "", [1533] = "", [1552] = "", [1544] = "", [1553] = "", [1542] = "" },
	[1544] = { [1545] = "", [1534] = "", [1553] = "", [1533] = "", [1555] = "", [1543] = "", [1554] = "" },
	[1545] = { [1534] = "", [1544] = "", [1554] = "", [1555] = "" },
	[1546] = { [1547] = "", [1536] = "", [1537] = "", [1557] = "", [1556] = "" },
	[1547] = { [1556] = "", [1538] = "", [1558] = "", [1546] = "", [1537] = "", [1557] = "", [1548] = "", [1536] = "" },
	[1548] = { [1547] = "", [1557] = "", [1538] = "", [1558] = "", [1537] = "", [1559] = "", [1539] = "", [1549] = "" },
	[1549] = { [1548] = "", [1540] = "", [1560] = "", [1558] = "", [1538] = "", [1559] = "", [1539] = "", [1550] = "" },
	[1550] = { [1551] = "", [1541] = "", [1560] = "", [1561] = "", [1540] = "", [1559] = "", [1539] = "", [1549] = "" },
	[1551] = { [1562] = "", [1541] = "", [1560] = "", [1542] = "", [1540] = "", [1552] = "", [1561] = "", [1550] = "" },
	[1552] = { [1551] = "", [1541] = "", [1553] = "", [1542] = "", [1562] = "", [1563] = "", [1543] = "", [1561] = "" },
	[1553] = { [1562] = "", [1563] = "", [1544] = "", [1542] = "", [1552] = "", [1564] = "", [1543] = "", [1554] = "" },
	[1554] = { [1545] = "", [1553] = "", [1563] = "", [1544] = "", [1565] = "", [1555] = "", [1543] = "", [1564] = "" },
	[1555] = { [1545] = "", [1554] = "", [1544] = "", [1565] = "", [1564] = "" },
	[1556] = { [1547] = "", [410] = "", [1546] = "", [3195] = "", [1557] = "", [423] = "", [411] = "" },
	[1557] = { [1556] = "", [411] = "", [1546] = "", [3195] = "", [1548] = "", [1547] = "", [1558] = "" },
	[1558] = { [1547] = "", [1559] = "", [1557] = "", [1548] = "", [1549] = "" },
	[1559] = { [1560] = "", [1558] = "", [1548] = "", [1550] = "", [1549] = "" },
	[1560] = { [1561] = "", [1551] = "", [1559] = "", [1550] = "", [1549] = "" },
	[1561] = { [1560] = "", [1562] = "", [1552] = "", [1551] = "", [1550] = "" },
	[1562] = { [1563] = "", [1551] = "", [1553] = "", [1552] = "", [1561] = "" },
	[1563] = { [1564] = "", [1562] = "", [1554] = "", [1552] = "", [1553] = "" },
	[1564] = { [1554] = "", [1565] = "", [1553] = "", [1555] = "", [1563] = "" },
	[1565] = { [1554] = "", [1555] = "", [1564] = "" },
	[1566] = { [1570] = "", [1567] = "", [1569] = "" },
	[1567] = { [1566] = "", [1568] = "", [1570] = "", [1569] = "", [1571] = "" },
	[1568] = { [1571] = "", [1567] = "", [1570] = "" },
	[1569] = { [1566] = "", [1573] = "", [3145] = "", [1567] = "", [1570] = "" },
	[1570] = { [1566] = "", [1573] = "", [1569] = "", [1568] = "", [1571] = "", [1567] = "", [1574] = "" },
	[1571] = { [1573] = "", [1568] = "", [1570] = "", [1567] = "", [1574] = "" },
	[1573] = { [3145] = "", [1571] = "", [1569] = "", [1576] = "", [1570] = "", [1577] = "", [1574] = "" },
	[1574] = { [1573] = "", [1577] = "", [1571] = "", [1576] = "", [1570] = "" },
	[1576] = { [3146] = "", [1573] = "", [1580] = "", [1577] = "", [3149] = "Jump", [3145] = "", [1574] = "" },
	[1577] = { [1573] = "", [1580] = "", [1576] = "", [1574] = "" },
	[1580] = { [1583] = "", [1576] = "", [3146] = "", [1577] = "" },
	[1583] = { [3151] = "Jump", [3146] = "", [3144] = "", [1580] = "", [1585] = "", [1586] = "" },
	[1585] = { [1583] = "", [1587] = "", [3144] = "", [1589] = "", [3143] = "", [1588] = "", [1586] = "" },
	[1586] = { [1583] = "", [1588] = "", [1589] = "", [410] = "", [1585] = "" },
	[1587] = { [3143] = "", [1588] = "", [409] = "", [407] = "", [408] = "", [1585] = "" },
	[1588] = { [410] = "", [1587] = "", [409] = "", [1589] = "", [1586] = "", [408] = "", [1585] = "" },
	[1589] = { [1588] = "", [410] = "", [409] = "", [411] = "", [1586] = "", [1585] = "" },
	[1590] = { [1593] = "", [1591] = "", [1592] = "" },
	[1591] = { [1593] = "", [1566] = "", [1590] = "", [1592] = "" },
	[1592] = { [1593] = "", [1591] = "", [1590] = "", [1594] = "", [1595] = "" },
	[1593] = { [1595] = "", [1591] = "", [1592] = "", [1590] = "", [1594] = "", [1569] = "" },
	[1594] = { [1595] = "", [1597] = "", [1592] = "", [1596] = "", [1593] = "" },
	[1595] = { [1593] = "", [1597] = "", [1592] = "", [1594] = "", [1596] = "" },
	[1596] = { [1595] = "", [1597] = "", [1599] = "", [1594] = "", [1598] = "" },
	[1597] = { [1595] = "", [1598] = "", [1599] = "", [1596] = "", [3150] = "", [1594] = "" },
	[1598] = { [1600] = "", [1597] = "", [1599] = "", [1596] = "", [1601] = "" },
	[1599] = { [1600] = "", [1597] = "", [3149] = "", [1598] = "", [1596] = "", [1601] = "" },
	[1600] = { [1614] = "", [1598] = "", [1599] = "", [1603] = "", [1602] = "", [1601] = "" },
	[1601] = { [1600] = "", [1598] = "", [1599] = "", [3148] = "", [1603] = "", [1602] = "" },
	[1602] = {
		[1604] = "",
		[1603] = "",
		[1601] = "",
		[3147] = "",
		[1614] = "",
		[1605] = "",
		[1613] = "",
		[1600] = "",
		[1623] = "",
	},
	[1603] = { [1600] = "", [1605] = "", [1614] = "", [1604] = "", [1602] = "", [1601] = "" },
	[1604] = { [1623] = "", [1614] = "", [1622] = "", [1605] = "", [406] = "", [1603] = "", [1602] = "", [407] = "" },
	[1605] = { [1587] = "", [1623] = "", [1604] = "", [408] = "", [1602] = "", [1603] = "", [407] = "" },
	[1606] = { [3157] = "", [1615] = "", [1607] = "", [1616] = "", [3158] = "" },
	[1607] = { [3157] = "", [3158] = "", [1617] = "", [1615] = "", [1606] = "", [1616] = "", [1608] = "" },
	[1608] = {
		[3152] = "",
		[1607] = "",
		[3154] = "",
		[3158] = "",
		[1617] = "",
		[3157] = "",
		[1618] = "",
		[1616] = "",
		[1609] = "",
	},
	[1609] = {
		[3152] = "",
		[3155] = "",
		[1608] = "",
		[3154] = "",
		[1610] = "",
		[1619] = "",
		[1618] = "",
		[3158] = "",
		[1617] = "",
	},
	[1610] = { [1620] = "", [1619] = "", [1611] = "", [1618] = "", [1609] = "" },
	[1611] = { [1620] = "", [1621] = "", [1619] = "", [1612] = "", [1610] = "" },
	[1612] = { [1620] = "", [1621] = "", [1611] = "", [1622] = "", [1613] = "" },
	[1613] = { [1614] = "", [1622] = "", [1612] = "", [1621] = "", [1602] = "", [1623] = "" },
	[1614] = { [1604] = "", [1603] = "", [1613] = "", [1600] = "", [1622] = "", [1602] = "", [1623] = "" },
	[1615] = { [1484] = "", [1607] = "", [1606] = "", [1616] = "", [1483] = "" },
	[1616] = { [1485] = "", [1606] = "", [1617] = "", [1615] = "", [1607] = "", [1608] = "", [1484] = "" },
	[1617] = { [1485] = "", [400] = "", [1607] = "", [1618] = "", [1608] = "", [1616] = "", [1609] = "" },
	[1618] = { [401] = "", [1619] = "", [1617] = "", [1610] = "", [1608] = "", [400] = "", [1609] = "" },
	[1619] = { [1620] = "", [401] = "", [402] = "", [1611] = "", [1618] = "", [1610] = "", [1609] = "" },
	[1620] = { [403] = "", [1621] = "", [1619] = "", [1611] = "", [402] = "", [1612] = "", [1610] = "" },
	[1621] = { [1620] = "", [1622] = "", [404] = "", [1611] = "", [403] = "", [1612] = "", [1613] = "" },
	[1622] = { [405] = "", [1614] = "", [1621] = "", [1604] = "", [1612] = "", [404] = "", [1623] = "", [1613] = "" },
	[1623] = { [405] = "", [1614] = "", [1622] = "", [1604] = "", [406] = "", [1605] = "", [1602] = "", [1613] = "" },
	[1624] = { [1625] = "", [1629] = "", [1628] = "" },
	[1625] = { [1626] = "", [1629] = "", [1630] = "", [1628] = "", [1624] = "" },
	[1626] = { [1631] = "", [1629] = "", [1625] = "", [1630] = "", [1627] = "" },
	[1627] = { [1631] = "", [1626] = "", [1630] = "", [1641] = "", [1636] = "Jump" },
	[1628] = { [1624] = "", [1632] = "", [1629] = "", [1625] = "", [1633] = "" },
	[1629] = { [1632] = "", [1624] = "", [1633] = "", [1628] = "", [1625] = "", [1630] = "", [1626] = "", [1634] = "" },
	[1630] = { [1631] = "", [1626] = "", [1633] = "", [1629] = "", [1625] = "", [1635] = "", [1627] = "", [1634] = "" },
	[1631] = {
		[1641] = "Jump",
		[1626] = "",
		[1646] = "",
		[1636] = "",
		[1634] = "",
		[1630] = "",
		[1627] = "",
		[1635] = "",
	},
	[1632] = { [1633] = "", [1628] = "", [3163] = "", [1629] = "", [3160] = "", [3159] = "" },
	[1633] = { [1632] = "", [1628] = "", [3163] = "", [1630] = "", [1629] = "", [1634] = "" },
	[1634] = { [1631] = "", [3164] = "", [1633] = "", [1629] = "", [3155] = "", [1630] = "", [3163] = "", [1635] = "" },
	[1635] = { [1631] = "", [1651] = "", [1646] = "Jump", [3164] = "", [1630] = "", [1641] = "", [1634] = "" },
	[1636] = { [1631] = "", [1637] = "", [1641] = "", [1627] = "" },
	[1637] = { [1638] = "", [1641] = "", [1636] = "" },
	[1638] = { [1644] = "", [1639] = "", [1637] = "" },
	[1639] = { [1644] = "", [1640] = "", [1638] = "", [1645] = "" },
	[1640] = { [1644] = "", [1639] = "", [1592] = "", [1590] = "", [1645] = "" },
	[1641] = { [1631] = "", [1637] = "", [1646] = "", [1635] = "", [1627] = "", [1636] = "" },
	[1644] = { [1639] = "", [1640] = "", [1650] = "", [1638] = "", [1649] = "", [1645] = "" },
	[1645] = { [1644] = "", [1640] = "", [1592] = "", [1639] = "", [1594] = "", [1649] = "", [1650] = "" },
	[1646] = { [1631] = "", [1651] = "", [1635] = "", [1652] = "", [3165] = "", [1641] = "" },
	[1649] = { [1650] = "", [1645] = "", [1655] = "", [1644] = "" },
	[1650] = { [1644] = "", [1596] = "", [1594] = "", [1655] = "", [1649] = "", [1645] = "" },
	[1651] = { [3166] = "", [1635] = "", [1646] = "", [1652] = "", [3165] = "", [1656] = "", [1657] = "" },
	[1652] = { [1658] = "", [1651] = "", [1646] = "", [1656] = "", [1657] = "" },
	[1655] = { [1650] = "", [1598] = "", [1659] = "", [1596] = "", [1649] = "", [1660] = "" },
	[1656] = { [1651] = "", [3166] = "", [1652] = "", [1662] = "", [3165] = "", [1661] = "", [1657] = "" },
	[1657] = { [1658] = "", [1651] = "", [1661] = "", [1652] = "", [1662] = "", [1656] = "", [1663] = "" },
	[1658] = { [1662] = "", [1652] = "", [1663] = "", [1659] = "", [1664] = "", [1657] = "" },
	[1659] = { [1658] = "", [1665] = "", [1663] = "", [1655] = "", [1664] = "", [1660] = "" },
	[1660] = { [1600] = "", [1598] = "", [1664] = "", [1655] = "", [1665] = "", [1659] = "" },
	[1661] = { [3166] = "", [1611] = "", [1662] = "", [1656] = "", [1610] = "", [1657] = "" },
	[1662] = { [1658] = "", [1612] = "", [1611] = "", [1663] = "", [1656] = "", [1661] = "", [1657] = "" },
	[1663] = { [1658] = "", [1613] = "", [1612] = "", [1662] = "", [1659] = "", [1664] = "", [1657] = "" },
	[1664] = { [1658] = "", [1614] = "", [1613] = "", [1663] = "", [1660] = "", [1665] = "", [1659] = "" },
	[1665] = { [1600] = "", [1614] = "", [1602] = "", [1660] = "", [1664] = "", [1659] = "" },
	[1667] = { [1668] = "", [1671] = "" },
	[1668] = { [1667] = "", [1669] = "" },
	[1669] = { [1668] = "", [1675] = "" },
	[1671] = { [1667] = "", [1676] = "" },
	[1675] = { [1680] = "", [1669] = "" },
	[1676] = { [1681] = "", [1671] = "", [1682] = "" },
	[1680] = { [1675] = "", [1685] = "", [1684] = "" },
	[1681] = { [1687] = "", [1682] = "", [1676] = "", [1686] = "" },
	[1682] = { [1681] = "", [1688] = "", [1683] = "", [1686] = "", [1676] = "", [1687] = "" },
	[1683] = { [1687] = "", [1688] = "", [1689] = "", [1682] = "", [1684] = "" },
	[1684] = { [1690] = "", [1688] = "", [1683] = "", [1689] = "", [1685] = "", [1680] = "" },
	[1685] = { [1690] = "", [1689] = "", [1680] = "", [1684] = "" },
	[1686] = { [1681] = "", [1692] = "", [1682] = "", [1691] = "", [1687] = "" },
	[1687] = { [1681] = "", [1688] = "", [1683] = "", [1692] = "", [1691] = "", [1682] = "", [1693] = "", [1686] = "" },
	[1688] = { [1692] = "", [1684] = "", [1683] = "", [1689] = "", [1694] = "", [1682] = "", [1693] = "", [1687] = "" },
	[1689] = { [1693] = "", [1688] = "", [1683] = "", [1690] = "", [1685] = "", [1694] = "", [1695] = "", [1684] = "" },
	[1690] = { [1689] = "", [1685] = "", [1694] = "", [1695] = "", [1684] = "" },
	[1691] = { [1692] = "", [1687] = "", [3193] = "", [1686] = "" },
	[1692] = { [1691] = "", [1688] = "", [3193] = "", [3194] = "", [1693] = "", [1687] = "", [1686] = "" },
	[1693] = { [1688] = "", [3193] = "", [1692] = "", [3194] = "", [1694] = "", [1689] = "", [1687] = "" },
	[1694] = { [1688] = "", [1689] = "", [3194] = "", [1693] = "", [1690] = "", [1695] = "" },
	[1695] = { [3194] = "", [1694] = "", [1690] = "", [1689] = "" },
	[1696] = { [1697] = "", [1704] = "", [1703] = "" },
	[1697] = { [1704] = "", [1698] = "", [1705] = "", [1696] = "", [1703] = "" },
	[1698] = { [1704] = "", [1699] = "", [1705] = "", [1697] = "", [1706] = "" },
	[1699] = { [1698] = "", [1707] = "", [1705] = "", [1706] = "", [1700] = "" },
	[1700] = { [1699] = "", [1707] = "", [1706] = "", [1701] = "", [1708] = "" },
	[1701] = { [1702] = "", [1708] = "", [1709] = "", [1700] = "", [1707] = "" },
	[1702] = { [1709] = "", [1701] = "", [1708] = "" },
	[1703] = { [1704] = "", [1696] = "", [1697] = "", [1710] = "", [1711] = "" },
	[1704] = { [1710] = "", [1698] = "", [1712] = "", [1703] = "", [1696] = "", [1705] = "", [1697] = "", [1711] = "" },
	[1705] = { [1704] = "", [1698] = "", [1697] = "", [1699] = "", [1712] = "", [1706] = "", [1713] = "", [1711] = "" },
	[1706] = { [1714] = "", [1698] = "", [1707] = "", [1705] = "", [1712] = "", [1700] = "", [1713] = "", [1699] = "" },
	[1707] = { [1714] = "", [1699] = "", [1708] = "", [1715] = "", [1713] = "", [1706] = "", [1700] = "", [1701] = "" },
	[1708] = { [1702] = "", [1714] = "", [1707] = "", [1715] = "", [1709] = "", [1716] = "", [1701] = "", [1700] = "" },
	[1709] = { [1702] = "", [1708] = "", [1715] = "", [1716] = "", [1701] = "", [2998] = "" },
	[1710] = { [1717] = "", [1703] = "", [1718] = "", [1704] = "", [1711] = "" },
	[1711] = { [1704] = "", [1717] = "", [1719] = "", [1703] = "", [1710] = "", [1718] = "", [1705] = "", [1712] = "" },
	[1712] = { [1704] = "", [1718] = "", [1719] = "", [1705] = "", [1720] = "", [1706] = "", [1713] = "", [1711] = "" },
	[1713] = { [1714] = "", [1721] = "", [1707] = "", [1705] = "", [1712] = "", [1706] = "", [1719] = "", [1720] = "" },
	[1714] = { [1708] = "", [1721] = "", [1707] = "", [1715] = "", [1722] = "", [1706] = "", [1713] = "", [1720] = "" },
	[1715] = { [1714] = "", [1721] = "", [1707] = "", [1709] = "", [1722] = "", [1716] = "", [1723] = "", [1708] = "" },
	[1716] = { [2999] = "", [1708] = "", [1715] = "", [1723] = "", [2998] = "", [1722] = "", [1709] = "" },
	[1717] = { [1725] = "", [1710] = "", [1718] = "", [1724] = "", [1711] = "" },
	[1718] = { [1717] = "", [1724] = "", [1719] = "", [1725] = "", [1710] = "", [1712] = "", [1726] = "", [1711] = "" },
	[1719] = { [1720] = "", [1713] = "", [1727] = "", [1725] = "", [1712] = "", [1718] = "", [1726] = "", [1711] = "" },
	[1720] = { [1728] = "", [1721] = "", [1719] = "", [1726] = "", [1712] = "", [1714] = "", [1713] = "", [1727] = "" },
	[1721] = { [1728] = "", [1727] = "", [1715] = "", [1729] = "", [1722] = "", [1714] = "", [1713] = "", [1720] = "" },
	[1722] = { [1714] = "", [1721] = "", [1728] = "", [1715] = "", [1723] = "", [1716] = "", [1730] = "", [1729] = "" },
	[1723] = { [1730] = "", [3000] = "", [2999] = "", [1715] = "", [1722] = "", [1716] = "", [2998] = "", [1729] = "" },
	[1724] = { [1717] = "", [1731] = "", [1725] = "", [1718] = "", [1732] = "" },
	[1725] = { [1717] = "", [1731] = "", [1732] = "", [1719] = "", [1726] = "", [1718] = "", [1724] = "", [1733] = "" },
	[1726] = { [1732] = "", [1720] = "", [1719] = "", [1725] = "", [1734] = "", [1718] = "", [1727] = "", [1733] = "" },
	[1727] = { [1728] = "", [1721] = "", [1719] = "", [1733] = "", [1734] = "", [1735] = "", [1726] = "", [1720] = "" },
	[1728] = { [1734] = "", [1721] = "", [1722] = "", [1729] = "", [1736] = "", [1735] = "", [1727] = "", [1720] = "" },
	[1729] = { [1728] = "", [1721] = "", [1722] = "", [1723] = "", [1736] = "", [1737] = "", [1730] = "", [1735] = "" },
	[1730] = { [2999] = "", [1737] = "", [1736] = "", [1729] = "", [1722] = "", [3000] = "", [3001] = "", [1723] = "" },
	[1731] = { [1739] = "", [1732] = "", [1738] = "", [1724] = "", [1725] = "" },
	[1732] = { [1739] = "", [1738] = "", [1731] = "", [1725] = "", [1726] = "", [1740] = "", [1724] = "", [1733] = "" },
	[1733] = { [1740] = "", [1739] = "", [1732] = "", [1725] = "", [1734] = "", [1727] = "", [1726] = "", [1741] = "" },
	[1734] = { [1741] = "", [1740] = "", [1728] = "", [1726] = "", [1735] = "", [1742] = "", [1727] = "", [1733] = "" },
	[1735] = { [1728] = "", [1741] = "", [1736] = "", [1729] = "", [1734] = "", [1742] = "", [1727] = "", [1743] = "" },
	[1736] = { [1728] = "", [1737] = "", [1744] = "", [1729] = "", [1730] = "", [1742] = "", [1743] = "", [1735] = "" },
	[1737] = { [1730] = "", [3000] = "", [1743] = "", [1729] = "", [1736] = "", [3002] = "", [3001] = "", [1744] = "" },
	[1738] = { [1739] = "", [1746] = "", [1731] = "", [1745] = "", [1732] = "" },
	[1739] = { [1740] = "", [1746] = "", [1732] = "", [1738] = "", [1745] = "", [1733] = "", [1731] = "", [1747] = "" },
	[1740] = { [1739] = "", [1748] = "", [1732] = "", [1746] = "", [1734] = "", [1741] = "", [1747] = "", [1733] = "" },
	[1741] = { [1740] = "", [1748] = "", [1747] = "", [1735] = "", [1734] = "", [1742] = "", [1749] = "", [1733] = "" },
	[1742] = { [1741] = "", [1749] = "", [1748] = "", [1736] = "", [1734] = "", [1743] = "", [1750] = "", [1735] = "" },
	[1743] = { [1749] = "", [1737] = "", [1751] = "", [1744] = "", [1736] = "", [1742] = "", [1750] = "", [1735] = "" },
	[1744] = { [3003] = "", [1737] = "", [1750] = "", [3001] = "", [1736] = "", [3002] = "", [1751] = "", [1743] = "" },
	[1745] = { [1752] = "", [1746] = "", [1738] = "", [1739] = "", [1753] = "" },
	[1746] = { [1739] = "", [1752] = "", [1740] = "", [1738] = "", [1745] = "", [1754] = "", [1753] = "", [1747] = "" },
	[1747] = { [1739] = "", [1746] = "", [1753] = "", [1754] = "", [1741] = "", [1755] = "", [1748] = "", [1740] = "" },
	[1748] = { [1740] = "", [1749] = "", [1756] = "", [1754] = "", [1742] = "", [1755] = "", [1741] = "", [1747] = "" },
	[1749] = { [1741] = "", [1748] = "", [1756] = "", [1755] = "", [1743] = "", [1742] = "", [1750] = "", [1757] = "" },
	[1750] = { [1744] = "", [1749] = "", [1756] = "", [1758] = "", [1757] = "", [1742] = "", [1751] = "", [1743] = "" },
	[1751] = { [1758] = "", [3003] = "", [1744] = "", [1757] = "", [3004] = "", [3002] = "", [1750] = "", [1743] = "" },
	[1752] = { [1760] = "", [1753] = "", [1745] = "", [1746] = "", [1759] = "" },
	[1753] = { [1752] = "", [1760] = "", [1759] = "", [1754] = "", [1745] = "", [1746] = "", [1761] = "", [1747] = "" },
	[1754] = { [1760] = "", [1746] = "", [1748] = "", [1753] = "", [1761] = "", [1755] = "", [1762] = "", [1747] = "" },
	[1755] = { [1749] = "", [1748] = "", [1756] = "", [1754] = "", [1761] = "", [1763] = "", [1762] = "", [1747] = "" },
	[1756] = { [1762] = "", [1748] = "", [1749] = "", [1763] = "", [1764] = "", [1755] = "", [1750] = "", [1757] = "" },
	[1757] = { [1765] = "", [1749] = "", [1756] = "", [1763] = "", [1751] = "", [1764] = "", [1750] = "", [1758] = "" },
	[1758] = { [1765] = "", [3003] = "", [3005] = "", [1750] = "", [3004] = "", [1764] = "", [1751] = "", [1757] = "" },
	[1759] = { [1752] = "", [1760] = "", [1753] = "" },
	[1760] = { [1752] = "", [1753] = "", [1761] = "", [1754] = "", [1759] = "" },
	[1761] = { [1760] = "", [1753] = "", [1755] = "", [1762] = "", [1754] = "" },
	[1762] = { [1756] = "", [1754] = "", [1761] = "", [1755] = "", [3081] = "", [1763] = "" },
	[1763] = { [3080] = "", [1756] = "", [3081] = "", [1764] = "", [1755] = "", [1762] = "", [1757] = "" },
	[1764] = { [1765] = "", [1756] = "", [1763] = "", [3080] = "", [1758] = "", [1757] = "" },
	[1765] = { [3005] = "", [3004] = "", [1764] = "", [1758] = "", [1757] = "" },
	[1766] = { [1771] = "", [1767] = "", [1772] = "" },
	[1767] = { [1766] = "", [1773] = "", [1768] = "", [1771] = "", [1772] = "" },
	[1768] = { [1767] = "", [1769] = "", [1773] = "", [1774] = "", [1772] = "" },
	[1769] = { [1773] = "", [1770] = "", [1775] = "", [1774] = "", [1768] = "" },
	[1770] = { [1769] = "", [2997] = "", [1775] = "", [1774] = "" },
	[1771] = { [1777] = "", [1767] = "", [1776] = "", [1766] = "", [1772] = "" },
	[1772] = { [1777] = "", [1766] = "", [1767] = "", [1776] = "", [1773] = "", [1778] = "", [1771] = "", [1768] = "" },
	[1773] = { [1778] = "", [1777] = "", [1767] = "", [1779] = "", [1769] = "", [1772] = "", [1774] = "", [1768] = "" },
	[1774] = { [1779] = "", [1778] = "", [1770] = "", [1769] = "", [1773] = "", [1780] = "", [1775] = "", [1768] = "" },
	[1775] = { [1779] = "", [2997] = "", [2996] = "", [1769] = "", [1780] = "", [1774] = "", [1770] = "" },
	[1776] = { [1777] = "", [1782] = "", [1772] = "", [1771] = "", [1781] = "" },
	[1777] = { [1778] = "", [1781] = "", [1773] = "", [1776] = "", [1782] = "", [1783] = "", [1771] = "", [1772] = "" },
	[1778] = { [1777] = "", [1782] = "", [1773] = "", [1784] = "", [1783] = "", [1779] = "", [1774] = "", [1772] = "" },
	[1779] = { [1778] = "", [1785] = "", [1783] = "", [1775] = "", [1784] = "", [1780] = "", [1774] = "", [1773] = "" },
	[1780] = { [1779] = "", [1785] = "", [2997] = "", [1784] = "", [2996] = "", [1774] = "", [1775] = "" },
	[1781] = { [1777] = "", [1776] = "", [1782] = "", [2995] = "", [1786] = "", [1787] = "" },
	[1782] = { [1777] = "", [1786] = "", [1778] = "", [1776] = "", [1783] = "", [1788] = "", [1787] = "", [1781] = "" },
	[1783] = { [1777] = "", [1778] = "", [1779] = "", [1784] = "", [1782] = "", [1789] = "", [1787] = "", [1788] = "" },
	[1784] = { [1778] = "", [1785] = "", [1788] = "", [1790] = "", [1783] = "", [1789] = "", [1780] = "", [1779] = "" },
	[1785] = { [1779] = "", [2997] = "", [1790] = "", [1784] = "", [1780] = "", [2996] = "", [1789] = "" },
	[1786] = { [1782] = "", [1787] = "", [1781] = "" },
	[1787] = { [1792] = "", [1788] = "", [1783] = "", [1793] = "", [1782] = "", [1786] = "", [1781] = "" },
	[1788] = { [1793] = "", [1792] = "", [1784] = "", [1794] = "", [1782] = "", [1789] = "", [1787] = "", [1783] = "" },
	[1789] = { [1788] = "", [1785] = "", [1793] = "", [1790] = "", [1783] = "", [1784] = "", [1795] = "", [1794] = "" },
	[1790] = { [2997] = "", [1785] = "", [2996] = "", [1784] = "", [1789] = "", [1795] = "", [1794] = "" },
	[1792] = { [1793] = "", [1798] = "", [1797] = "", [1788] = "", [1787] = "" },
	[1793] = { [1792] = "", [1798] = "", [1799] = "", [1797] = "", [1794] = "", [1789] = "", [1787] = "", [1788] = "" },
	[1794] = { [1793] = "", [1800] = "", [1798] = "", [1790] = "", [1788] = "", [1789] = "", [1795] = "", [1799] = "" },
	[1795] = { [1799] = "", [1800] = "", [1790] = "", [1794] = "", [1789] = "", [2996] = "" },
	[1797] = { [1792] = "", [1803] = "", [1802] = "", [1793] = "", [1801] = "", [1798] = "" },
	[1798] = { [1792] = "", [1802] = "", [1804] = "", [1797] = "", [1794] = "", [1799] = "", [1793] = "", [1803] = "" },
	[1799] = { [1793] = "", [1798] = "", [1803] = "", [1804] = "", [1794] = "", [1805] = "", [1795] = "", [1800] = "" },
	[1800] = { [1799] = "", [1804] = "", [1794] = "", [2921] = "", [1795] = "", [1805] = "" },
	[1801] = { [1807] = "", [1806] = "", [1802] = "", [2999] = "", [2998] = "", [1797] = "" },
	[1802] = { [1807] = "", [1806] = "", [1797] = "", [1808] = "", [1798] = "", [1801] = "", [1803] = "" },
	[1803] = { [1799] = "", [1798] = "", [1807] = "", [1797] = "", [1808] = "", [1802] = "", [1804] = "", [1809] = "" },
	[1804] = { [1803] = "", [1798] = "", [1808] = "", [1800] = "", [1810] = "", [1805] = "", [1799] = "", [1809] = "" },
	[1805] = { [1799] = "", [1800] = "", [1804] = "", [1810] = "", [2921] = "", [2920] = "", [1809] = "" },
	[1806] = { [1807] = "", [3000] = "", [2999] = "", [1802] = "", [2998] = "", [1812] = "", [1801] = "", [1811] = "" },
	[1807] = { [1803] = "", [1806] = "", [1811] = "", [1802] = "", [1808] = "", [1813] = "", [1801] = "", [1812] = "" },
	[1808] = { [1807] = "", [1814] = "", [1812] = "", [1802] = "", [1804] = "", [1813] = "", [1803] = "", [1809] = "" },
	[1809] = { [1803] = "", [1814] = "", [1813] = "", [1804] = "", [1808] = "", [1805] = "", [1815] = "", [1810] = "" },
	[1810] = { [1805] = "", [1815] = "", [2915] = "", [1804] = "", [1814] = "", [2921] = "", [2920] = "", [1809] = "" },
	[1811] = { [1807] = "", [1816] = "", [1806] = "", [1817] = "", [3000] = "", [2999] = "", [3001] = "", [1812] = "" },
	[1812] = { [1807] = "", [1806] = "", [1816] = "", [1817] = "", [1808] = "", [1818] = "", [1813] = "", [1811] = "" },
	[1813] = { [1807] = "", [1814] = "", [1809] = "", [1817] = "", [1808] = "", [1818] = "", [1819] = "", [1812] = "" },
	[1814] = { [1808] = "", [1815] = "", [1810] = "", [1813] = "", [1819] = "", [1818] = "", [1820] = "", [1809] = "" },
	[1815] = { [1814] = "", [2920] = "", [2915] = "", [1810] = "", [1819] = "", [1820] = "", [1809] = "" },
	[1816] = { [3000] = "", [1812] = "", [1821] = "", [1817] = "", [1822] = "", [3002] = "", [3001] = "", [1811] = "" },
	[1817] = { [1823] = "", [1816] = "", [1821] = "", [1813] = "", [1822] = "", [1818] = "", [1812] = "", [1811] = "" },
	[1818] = { [1823] = "", [1814] = "", [1822] = "", [1813] = "", [1819] = "", [1824] = "", [1817] = "", [1812] = "" },
	[1819] = { [1823] = "", [1814] = "", [1815] = "", [1813] = "", [1825] = "", [1818] = "", [1820] = "", [1824] = "" },
	[1820] = { [1815] = "", [3023] = "", [3017] = "", [1819] = "", [1825] = "", [1814] = "", [1824] = "" },
	[1821] = { [3003] = "", [1826] = "", [3001] = "", [1817] = "", [1822] = "", [3002] = "", [1827] = "", [1816] = "" },
	[1822] = { [1823] = "", [1816] = "", [1821] = "", [1817] = "", [1826] = "", [1818] = "", [1827] = "", [1828] = "" },
	[1823] = { [1824] = "", [1829] = "", [1819] = "", [1817] = "", [1822] = "", [1818] = "", [1827] = "", [1828] = "" },
	[1824] = { [1823] = "", [1829] = "", [1830] = "", [1825] = "", [1819] = "", [1818] = "", [1820] = "", [1828] = "" },
	[1825] = { [1829] = "", [1830] = "", [3023] = "", [1819] = "", [3017] = "", [1820] = "", [1824] = "" },
	[1826] = { [3011] = "", [3003] = "", [1821] = "", [3008] = "", [1822] = "", [3002] = "", [1827] = "", [3004] = "" },
	[1827] = { [1823] = "", [1826] = "", [1821] = "", [1822] = "", [3012] = "", [3011] = "", [1828] = "" },
	[1828] = { [1823] = "", [1829] = "", [3013] = "", [1822] = "", [3012] = "", [1827] = "", [1824] = "" },
	[1829] = { [1823] = "", [1830] = "", [1828] = "", [3013] = "", [1825] = "", [3014] = "", [1824] = "" },
	[1830] = { [1829] = "", [2990] = "", [3017] = "", [3015] = "", [1825] = "", [3014] = "", [1824] = "" },
	[1831] = { [1838] = "", [1832] = "", [3212] = "", [1839] = "" },
	[1832] = { [1840] = "", [1831] = "", [1839] = "", [1833] = "", [3212] = "", [3211] = "", [1838] = "" },
	[1833] = { [3237] = "Jump1", [1840] = "", [1839] = "", [3293] = "Jump", [1832] = "", [3211] = "", [1841] = "" },
	[1838] = { [1831] = "", [1839] = "", [1845] = "", [1832] = "", [3212] = "", [1846] = "" },
	[1839] = {
		[1847] = "",
		[3212] = "",
		[1833] = "",
		[1840] = "",
		[1831] = "",
		[3211] = "",
		[1838] = "",
		[1832] = "",
		[1845] = "",
		[1846] = "",
	},
	[1840] = { [3211] = "", [1847] = "", [1848] = "", [1839] = "", [1833] = "", [1832] = "", [1846] = "", [1841] = "" },
	[1841] = { [1847] = "", [1840] = "", [1848] = "", [1833] = "", [1842] = "", [1849] = "" },
	[1842] = { [1848] = "", [1841] = "", [1843] = "", [1850] = "", [1849] = "" },
	[1843] = { [1844] = "", [1851] = "", [1842] = "", [1850] = "", [1849] = "" },
	[1844] = { [1851] = "", [1843] = "", [1850] = "" },
	[1845] = { [1846] = "", [1839] = "", [1838] = "", [1852] = "", [3209] = "", [1853] = "" },
	[1846] = { [1854] = "", [1847] = "", [1840] = "", [1839] = "", [1845] = "", [1852] = "", [1838] = "", [1853] = "" },
	[1847] = { [1853] = "", [1840] = "", [1846] = "", [1839] = "", [1841] = "", [1854] = "", [1848] = "", [1855] = "" },
	[1848] = { [1854] = "", [1840] = "", [1841] = "", [1856] = "", [1842] = "", [1849] = "", [1847] = "", [1855] = "" },
	[1849] = { [1841] = "", [1857] = "", [1848] = "", [1843] = "", [1842] = "", [1850] = "", [1856] = "", [1855] = "" },
	[1850] = { [1856] = "", [1844] = "", [1851] = "", [1843] = "", [1857] = "", [1858] = "", [1842] = "", [1849] = "" },
	[1851] = { [1858] = "", [1843] = "", [1844] = "", [1850] = "", [1857] = "" },
	[1852] = { [3209] = "", [1846] = "", [3206] = "", [1845] = "", [1860] = "", [1853] = "", [1859] = "" },
	[1853] = { [1852] = "", [1854] = "", [1846] = "", [1861] = "", [1845] = "", [1860] = "", [1847] = "", [1859] = "" },
	[1854] = { [1862] = "", [1847] = "", [1846] = "", [1861] = "", [1848] = "", [1860] = "", [1855] = "", [1853] = "" },
	[1855] = { [1861] = "", [1847] = "", [1848] = "", [1862] = "", [1854] = "", [1863] = "", [1856] = "", [1849] = "" },
	[1856] = { [1864] = "", [1863] = "", [1848] = "", [1862] = "", [1857] = "", [1850] = "", [1855] = "", [1849] = "" },
	[1857] = { [1851] = "", [1863] = "", [1856] = "", [1865] = "", [1864] = "", [1850] = "", [1858] = "", [1849] = "" },
	[1858] = { [1865] = "", [1857] = "", [1850] = "", [1864] = "", [1851] = "" },
	[1859] = { [3209] = "", [1860] = "", [3206] = "", [1867] = "", [1866] = "", [1852] = "", [1853] = "" },
	[1860] = { [1866] = "", [1854] = "", [1859] = "", [1861] = "", [1867] = "", [1852] = "", [1868] = "", [1853] = "" },
	[1861] = { [1855] = "", [1854] = "", [1869] = "", [1862] = "", [1867] = "", [1860] = "", [1868] = "", [1853] = "" },
	[1862] = { [1863] = "", [1854] = "", [1869] = "", [1861] = "", [1856] = "", [1870] = "", [1868] = "", [1855] = "" },
	[1863] = { [1869] = "", [1870] = "", [1856] = "", [1862] = "", [1864] = "", [1857] = "", [1871] = "", [1855] = "" },
	[1864] = { [1870] = "", [1863] = "", [1856] = "", [1858] = "", [1871] = "", [1872] = "", [1865] = "", [1857] = "" },
	[1865] = { [1858] = "", [1864] = "", [1871] = "", [1857] = "", [1872] = "" },
	[1866] = { [1874] = "", [1873] = "", [1867] = "", [1860] = "", [3206] = "", [1859] = "" },
	[1867] = { [1874] = "", [1873] = "", [1875] = "", [1861] = "", [1860] = "", [1866] = "", [1868] = "", [1859] = "" },
	[1868] = { [1874] = "", [1862] = "", [1869] = "", [1861] = "", [1867] = "", [1860] = "", [1875] = "", [1876] = "" },
	[1869] = { [1875] = "", [1870] = "", [1876] = "", [1861] = "", [1877] = "", [1863] = "", [1868] = "", [1862] = "" },
	[1870] = { [1876] = "", [1863] = "", [1869] = "", [1862] = "", [1877] = "", [1864] = "", [1878] = "", [1871] = "" },
	[1871] = { [1877] = "", [1870] = "", [1872] = "", [1865] = "", [1864] = "", [1879] = "", [1863] = "", [1878] = "" },
	[1872] = { [1879] = "", [1865] = "", [1871] = "", [1878] = "", [1864] = "" },
	[1873] = { [1874] = "", [1867] = "", [1880] = "", [1881] = "", [1866] = "" },
	[1874] = { [1880] = "", [1868] = "", [1882] = "", [1873] = "", [1867] = "", [1866] = "", [1881] = "", [1875] = "" },
	[1875] = { [1874] = "", [1881] = "", [1882] = "", [1869] = "", [1867] = "", [1883] = "", [1868] = "", [1876] = "" },
	[1876] = { [1882] = "", [1870] = "", [1869] = "", [1883] = "", [1877] = "", [1884] = "", [1868] = "", [1875] = "" },
	[1877] = { [1883] = "", [1870] = "", [1876] = "", [1878] = "", [1871] = "", [1884] = "", [1885] = "", [1869] = "" },
	[1878] = { [1879] = "", [1870] = "", [1886] = "", [1872] = "", [1877] = "", [1884] = "", [1885] = "", [1871] = "" },
	[1879] = { [1878] = "", [1886] = "", [1871] = "", [1885] = "", [1872] = "" },
	[1880] = { [1874] = "", [1888] = "", [1873] = "", [1887] = "", [1881] = "" },
	[1881] = { [1874] = "", [1887] = "", [1888] = "", [1873] = "", [1889] = "", [1880] = "", [1875] = "", [1882] = "" },
	[1882] = { [1874] = "", [1888] = "", [1883] = "", [1876] = "", [1889] = "", [1890] = "", [1881] = "", [1875] = "" },
	[1883] = { [1889] = "", [1890] = "", [1876] = "", [1891] = "", [1877] = "", [1884] = "", [1875] = "", [1882] = "" },
	[1884] = { [1892] = "", [1878] = "", [1883] = "", [1890] = "", [1877] = "", [1885] = "", [1891] = "", [1876] = "" },
	[1885] = { [1892] = "", [1878] = "", [1886] = "", [1879] = "", [1877] = "", [1884] = "", [1891] = "", [1893] = "" },
	[1886] = { [1892] = "", [1879] = "", [1893] = "", [1885] = "", [1878] = "" },
	[1887] = { [1888] = "", [1895] = "", [1880] = "", [1881] = "", [1894] = "" },
	[1888] = { [1894] = "", [1896] = "", [1882] = "", [1889] = "", [1895] = "", [1887] = "", [1881] = "", [1880] = "" },
	[1889] = { [1895] = "", [1883] = "", [1882] = "", [1888] = "", [1896] = "", [1890] = "", [1881] = "", [1897] = "" },
	[1890] = { [1896] = "", [1882] = "", [1883] = "", [1898] = "", [1889] = "", [1884] = "", [1891] = "", [1897] = "" },
	[1891] = { [1892] = "", [1883] = "", [1890] = "", [1899] = "", [1898] = "", [1884] = "", [1885] = "", [1897] = "" },
	[1892] = { [1899] = "", [1900] = "", [1886] = "", [1898] = "", [1893] = "", [1884] = "", [1891] = "", [1885] = "" },
	[1893] = { [1892] = "", [1900] = "", [1886] = "", [3252] = "", [3243] = "", [1885] = "", [1899] = "" },
	[1894] = { [1895] = "", [1887] = "", [1888] = "" },
	[1895] = { [1888] = "", [1896] = "", [1887] = "", [1889] = "", [1894] = "" },
	[1896] = { [1888] = "", [1895] = "", [1890] = "", [1889] = "", [1897] = "" },
	[1897] = { [1890] = "", [1896] = "", [1889] = "", [1891] = "", [1898] = "" },
	[1898] = { [1899] = "", [1890] = "", [1892] = "", [1891] = "", [1897] = "" },
	[1899] = { [1892] = "", [1900] = "", [1898] = "", [3241] = "", [1891] = "", [1893] = "" },
	[1900] = { [1892] = "", [3242] = "", [1893] = "", [3243] = "", [3241] = "", [1899] = "" },
	[1906] = { [1911] = "", [1907] = "", [1912] = "" },
	[1907] = { [1911] = "", [1913] = "", [1906] = "", [1912] = "", [1908] = "" },
	[1908] = { [1914] = "", [1909] = "", [1907] = "", [1912] = "", [1913] = "" },
	[1909] = { [1914] = "", [1913] = "", [1915] = "", [1910] = "", [1908] = "" },
	[1910] = { [1914] = "", [1909] = "", [1915] = "" },
	[1911] = { [1916] = "", [1906] = "", [1907] = "", [1912] = "", [1917] = "" },
	[1912] = { [1917] = "", [1911] = "", [1916] = "", [1906] = "", [1907] = "", [1918] = "", [1913] = "", [1908] = "" },
	[1913] = { [1917] = "", [1918] = "", [1919] = "", [1909] = "", [1907] = "", [1914] = "", [1912] = "", [1908] = "" },
	[1914] = { [1910] = "", [1918] = "", [1920] = "", [1909] = "", [1913] = "", [1915] = "", [1919] = "", [1908] = "" },
	[1915] = { [1914] = "", [1909] = "", [1952] = "", [1919] = "", [1910] = "", [1920] = "" },
	[1916] = { [1922] = "", [1911] = "", [1921] = "", [1912] = "", [1917] = "" },
	[1917] = { [1922] = "", [1911] = "", [1916] = "", [1921] = "", [1913] = "", [1918] = "", [1912] = "", [1923] = "" },
	[1918] = { [1922] = "", [1914] = "", [1919] = "", [1917] = "", [1913] = "", [1924] = "", [1912] = "", [1923] = "" },
	[1919] = { [1923] = "", [1918] = "", [1915] = "", [1925] = "", [1913] = "", [1924] = "", [1914] = "", [1920] = "" },
	[1920] = { [1914] = "", [1925] = "", [1924] = "", [1919] = "", [1915] = "" },
	[1921] = { [1922] = "", [1916] = "", [1917] = "", [1927] = "", [1926] = "" },
	[1922] = { [1926] = "", [1918] = "", [1916] = "", [1917] = "", [1928] = "", [1921] = "", [1927] = "", [1923] = "" },
	[1923] = { [1922] = "", [1918] = "", [1927] = "", [1917] = "", [1928] = "", [1924] = "", [1919] = "", [1929] = "" },
	[1924] = { [1928] = "", [1918] = "", [1920] = "", [1929] = "", [1925] = "", [1930] = "", [1919] = "", [1923] = "" },
	[1925] = { [1929] = "", [1930] = "", [1924] = "", [1919] = "", [1920] = "" },
	[1926] = { [1922] = "", [1932] = "", [1927] = "", [1921] = "", [1931] = "" },
	[1927] = { [1922] = "", [1932] = "", [1926] = "", [1921] = "", [1928] = "", [1931] = "", [1923] = "", [1933] = "" },
	[1928] = { [1922] = "", [1932] = "", [1927] = "", [1929] = "", [1934] = "", [1924] = "", [1933] = "", [1923] = "" },
	[1929] = { [1933] = "", [1925] = "", [1935] = "", [1930] = "", [1934] = "", [1924] = "", [1928] = "", [1923] = "" },
	[1930] = { [1929] = "", [1925] = "", [1935] = "", [1934] = "", [1924] = "" },
	[1931] = { [1932] = "", [1927] = "", [1926] = "" },
	[1932] = { [3253] = "", [1927] = "", [3254] = "", [1931] = "", [1928] = "", [1926] = "", [1933] = "" },
	[1933] = { [3253] = "", [1932] = "", [1927] = "", [1929] = "", [1934] = "", [3254] = "", [1928] = "" },
	[1934] = { [3253] = "", [3254] = "", [1929] = "", [1928] = "", [1935] = "", [1930] = "", [1933] = "" },
	[1935] = { [1930] = "", [1934] = "", [1929] = "" },
	[1936] = { [1940] = "", [1937] = "" },
	[1937] = { [1936] = "", [1938] = "" },
	[1938] = { [1937] = "", [1943] = "", [1939] = "" },
	[1939] = { [1938] = "", [1943] = "" },
	[1940] = { [1936] = "", [1945] = "", [1944] = "" },
	[1943] = { [1947] = "", [1946] = "", [1938] = "", [1939] = "" },
	[1944] = { [1948] = "", [1940] = "", [1945] = "", [1949] = "" },
	[1945] = { [1948] = "", [1940] = "", [1946] = "", [1944] = "", [1949] = "", [1950] = "" },
	[1946] = { [1947] = "", [1950] = "", [1945] = "", [1949] = "", [1943] = "", [1951] = "" },
	[1947] = { [1950] = "", [1946] = "", [1951] = "", [1943] = "" },
	[1948] = { [1945] = "", [1944] = "", [1953] = "", [1949] = "", [1952] = "" },
	[1949] = { [1948] = "", [1950] = "", [1945] = "", [1944] = "", [1953] = "", [1946] = "", [1954] = "", [1952] = "" },
	[1950] = { [1947] = "", [1955] = "", [1945] = "", [1953] = "", [1949] = "", [1951] = "", [1954] = "", [1946] = "" },
	[1951] = { [1947] = "", [1955] = "", [1946] = "", [1954] = "", [1950] = "" },
	[1952] = { [1957] = "", [1915] = "", [1953] = "", [1956] = "", [1949] = "", [1948] = "" },
	[1953] = { [1948] = "", [1950] = "", [1957] = "", [1958] = "", [1949] = "", [1956] = "", [1954] = "", [1952] = "" },
	[1954] = { [1958] = "", [1950] = "", [1957] = "", [1959] = "", [1953] = "", [1955] = "", [1951] = "", [1949] = "" },
	[1955] = { [1958] = "", [1950] = "", [1959] = "", [1984] = "", [1982] = "", [1951] = "", [1954] = "" },
	[1956] = { [1957] = "", [1953] = "", [3290] = "", [1961] = "", [3305] = "", [1952] = "" },
	[1957] = { [1958] = "", [1962] = "", [1961] = "", [1953] = "", [1956] = "", [1954] = "", [1952] = "" },
	[1958] = { [1957] = "", [1962] = "", [1961] = "", [1959] = "", [1953] = "", [1955] = "", [1954] = "", [1963] = "" },
	[1959] = { [1958] = "", [1955] = "", [1984] = "", [1986] = "", [1963] = "", [1982] = "", [1954] = "", [1962] = "" },
	[1961] = { [1958] = "", [1962] = "", [1965] = "", [3290] = "", [3305] = "", [1956] = "", [1966] = "", [1957] = "" },
	[1962] = { [1957] = "", [1959] = "", [1965] = "", [1961] = "", [1963] = "", [1967] = "", [1966] = "", [1958] = "" },
	[1963] = { [1958] = "", [1962] = "", [1984] = "", [1959] = "", [1967] = "", [1986] = "", [1966] = "", [1988] = "" },
	[1965] = { [3291] = "", [1962] = "", [1970] = "", [1961] = "", [3304] = "", [3290] = "", [1966] = "", [1969] = "" },
	[1966] = { [1970] = "", [1962] = "", [1965] = "", [1961] = "", [1967] = "", [1963] = "", [1969] = "", [1971] = "" },
	[1967] = { [1986] = "", [1962] = "", [1970] = "", [1988] = "", [1963] = "", [1990] = "", [1966] = "", [1971] = "" },
	[1969] = { [3291] = "", [1970] = "", [1974] = "", [1973] = "", [1966] = "", [1965] = "" },
	[1970] = { [1969] = "", [1967] = "", [1965] = "", [1975] = "", [1974] = "", [1973] = "", [1966] = "", [1971] = "" },
	[1971] = { [1988] = "", [1990] = "", [1970] = "", [1992] = "", [1967] = "", [1974] = "", [1966] = "", [1975] = "" },
	[1973] = { [3291] = "", [1970] = "", [1978] = "", [1974] = "", [1977] = "", [1969] = "" },
	[1974] = { [1977] = "", [1975] = "", [1970] = "", [1978] = "", [1979] = "", [1973] = "", [1969] = "", [1971] = "" },
	[1975] = { [1990] = "", [1992] = "", [1970] = "", [1978] = "", [1979] = "", [1994] = "", [1974] = "", [1971] = "" },
	[1977] = { [3260] = "", [3257] = "", [1978] = "", [1973] = "", [1974] = "" },
	[1978] = { [2344] = "", [2343] = "", [1975] = "", [1979] = "", [1973] = "", [1977] = "", [1974] = "" },
	[1979] = { [2344] = "", [2343] = "", [1975] = "", [1978] = "", [1974] = "", [1996] = "", [1994] = "" },
	[1980] = { [1982] = "", [1981] = "" },
	[1981] = { [1980] = "", [1982] = "" },
	[1982] = { [1984] = "", [1980] = "", [1981] = "", [1985] = "" },
	[1984] = { [1987] = "", [1986] = "", [1982] = "", [1985] = "" },
	[1985] = { [1984] = "", [1987] = "", [1986] = "", [1982] = "" },
	[1986] = { [1984] = "", [1987] = "", [1988] = "", [1985] = "", [1989] = "" },
	[1987] = { [1984] = "", [1986] = "", [1988] = "", [1989] = "", [1985] = "" },
	[1988] = { [1987] = "", [1990] = "", [1986] = "", [1991] = "", [1989] = "" },
	[1989] = { [1987] = "", [1990] = "", [1986] = "", [1991] = "", [1988] = "" },
	[1990] = { [1988] = "", [1993] = "", [1992] = "", [1991] = "", [1989] = "" },
	[1991] = { [1990] = "", [1988] = "", [1993] = "", [1992] = "", [1989] = "" },
	[1992] = { [1990] = "", [1991] = "", [1993] = "", [1995] = "", [1994] = "" },
	[1993] = { [1990] = "", [1991] = "", [1994] = "", [3466] = "", [1995] = "", [1992] = "" },
	[1994] = { [1997] = "", [1992] = "", [1993] = "", [1996] = "", [1995] = "" },
	[1995] = { [1997] = "", [2842] = "", [1992] = "", [1994] = "", [3466] = "", [1996] = "", [1993] = "" },
	[1996] = { [2804] = "", [1997] = "", [1994] = "", [2348] = "", [1995] = "", [2347] = "" },
	[1997] = { [2804] = "", [2842] = "", [1994] = "", [1996] = "", [1995] = "" },
	[1998] = { [1999] = "", [2005] = "", [1843] = "", [1850] = "", [2006] = "" },
	[1999] = { [2006] = "", [2005] = "", [1998] = "" },
	[2005] = { [1857] = "", [2006] = "", [1843] = "", [2013] = "", [2012] = "", [1850] = "", [1998] = "", [1999] = "" },
	[2006] = { [2012] = "", [1999] = "", [2005] = "", [2013] = "", [1998] = "" },
	[2010] = { [2017] = "", [2011] = "", [2018] = "" },
	[2011] = { [1956] = "", [2010] = "", [2018] = "", [2017] = "", [1952] = "" },
	[2012] = { [1864] = "", [2020] = "", [2005] = "", [2013] = "", [1857] = "", [2019] = "", [1850] = "", [2006] = "" },
	[2013] = { [2019] = "", [2020] = "", [2005] = "", [2012] = "", [2006] = "" },
	[2017] = { [2024] = "", [2010] = "", [2023] = "", [2011] = "", [3292] = "", [2018] = "" },
	[2018] = { [1961] = "", [2024] = "", [2010] = "", [2017] = "", [2011] = "", [1956] = "", [3292] = "" },
	[2019] = { [1871] = "", [2020] = "", [1864] = "", [2013] = "", [2012] = "", [2027] = "", [1857] = "", [2026] = "" },
	[2020] = { [2026] = "", [2019] = "", [2013] = "", [2012] = "", [2027] = "", [2021] = "", [2028] = "" },
	[2021] = { [2020] = "", [2022] = "", [2028] = "", [3296] = "Jump1", [2029] = "", [2027] = "" },
	[2022] = { [2021] = "", [3295] = "Jump1", [2028] = "", [2023] = "", [2029] = "", [2030] = "" },
	[2023] = { [2024] = "", [2031] = "", [3294] = "Jump1", [2030] = "", [2029] = "", [2017] = "", [2022] = "" },
	[2024] = { [2031] = "", [2018] = "", [2023] = "", [3292] = "", [2030] = "", [2017] = "" },
	[2026] = { [2033] = "", [2020] = "", [1878] = "", [1871] = "", [2034] = "", [2027] = "", [1864] = "", [2019] = "" },
	[2027] = { [2033] = "", [2020] = "", [2021] = "", [2035] = "", [2034] = "", [2019] = "", [2026] = "", [2028] = "" },
	[2028] = { [2034] = "", [2020] = "", [2022] = "", [2035] = "", [2029] = "", [2021] = "", [2036] = "", [2027] = "" },
	[2029] = { [2023] = "", [2035] = "", [2022] = "", [2030] = "", [2037] = "", [2021] = "", [2036] = "", [2028] = "" },
	[2030] = { [2031] = "", [2024] = "", [2022] = "", [2023] = "", [2029] = "", [2038] = "", [2036] = "", [2037] = "" },
	[2031] = { [2039] = "", [2038] = "", [2037] = "", [2023] = "", [3292] = "", [2030] = "", [2024] = "" },
	[2033] = { [2026] = "", [1878] = "", [1871] = "", [2041] = "", [2034] = "", [2027] = "", [1885] = "", [2040] = "" },
	[2034] = { [2033] = "", [2035] = "", [2040] = "", [2041] = "", [2026] = "", [2027] = "", [2042] = "", [2028] = "" },
	[2035] = { [2042] = "", [2041] = "", [2029] = "", [2043] = "", [2034] = "", [2027] = "", [2036] = "", [2028] = "" },
	[2036] = { [2042] = "", [2035] = "", [2030] = "", [2043] = "", [2029] = "", [2044] = "", [2037] = "", [2028] = "" },
	[2037] = { [2043] = "", [2045] = "", [2031] = "", [2030] = "", [2029] = "", [2044] = "", [2036] = "", [2038] = "" },
	[2038] = { [2031] = "", [2039] = "", [2045] = "", [2037] = "", [2030] = "", [2046] = "", [2044] = "", [3292] = "" },
	[2039] = { [2045] = "", [2031] = "", [3292] = "", [2046] = "", [1973] = "", [1969] = "", [2038] = "" },
	[2040] = { [2033] = "", [1878] = "", [2041] = "", [2034] = "", [1885] = "" },
	[2041] = { [2033] = "", [2035] = "", [2034] = "", [2042] = "", [2040] = "" },
	[2042] = { [2035] = "", [2041] = "", [2034] = "", [2036] = "", [2043] = "" },
	[2043] = { [2042] = "", [2035] = "", [2044] = "", [2036] = "", [2037] = "" },
	[2044] = { [2043] = "", [2045] = "", [2038] = "", [2036] = "", [2037] = "" },
	[2045] = { [2039] = "", [2046] = "", [2044] = "", [2038] = "", [2037] = "" },
	[2046] = { [2039] = "", [2045] = "", [1973] = "", [1977] = "", [2038] = "" },
	[2047] = { [2048] = "", [2051] = "", [2052] = "" },
	[2048] = { [2052] = "", [2105] = "", [2053] = "", [2049] = "", [2051] = "", [2047] = "" },
	[2049] = { [2106] = "", [2048] = "", [2054] = "", [2053] = "", [2050] = "", [2105] = "", [2052] = "" },
	[2050] = { [2106] = "", [2105] = "", [2053] = "", [2049] = "", [2107] = "", [2054] = "" },
	[2051] = { [2056] = "", [2047] = "", [2048] = "", [2052] = "", [2055] = "" },
	[2052] = {
		[2048] = "",
		[2047] = "",
		[2051] = "",
		[3635] = "",
		[2056] = "",
		[2053] = "",
		[2049] = "",
		[2055] = "",
		[2057] = "",
	},
	[2053] = { [2056] = "", [2052] = "", [2054] = "", [2050] = "", [2049] = "", [2048] = "", [2057] = "" },
	[2054] = { [2053] = "", [2050] = "", [2049] = "", [2057] = "" },
	[2055] = { [2056] = "", [2052] = "", [2060] = "", [2051] = "", [2059] = "" },
	[2056] = { [2059] = "", [2052] = "", [2053] = "", [2057] = "", [2061] = "", [2060] = "", [2051] = "", [2055] = "" },
	[2057] = { [2053] = "", [2056] = "", [2054] = "", [2061] = "", [2062] = "", [2060] = "", [2052] = "" },
	[2059] = { [2056] = "", [2064] = "", [3468] = "", [3467] = "", [2063] = "", [2060] = "", [2055] = "" },
	[2060] = { [2063] = "", [2056] = "", [2064] = "", [2057] = "", [2061] = "", [2065] = "", [2059] = "", [2055] = "" },
	[2061] = { [2064] = "", [2056] = "", [2065] = "", [2062] = "", [2066] = "", [2060] = "", [2057] = "" },
	[2062] = { [2065] = "", [2061] = "", [2066] = "", [2057] = "" },
	[2063] = { [2068] = "", [2067] = "", [2064] = "", [2060] = "", [2059] = "" },
	[2064] = { [2068] = "", [2067] = "", [2065] = "", [2069] = "", [2061] = "", [2063] = "", [2060] = "", [2059] = "" },
	[2065] = { [2068] = "", [2062] = "", [2064] = "", [2070] = "", [2061] = "", [2066] = "", [2060] = "", [2069] = "" },
	[2066] = { [2065] = "", [2070] = "", [2061] = "", [2062] = "", [2069] = "" },
	[2067] = { [2068] = "", [2072] = "", [2064] = "", [2071] = "", [3466] = "", [2063] = "" },
	[2068] = { [2073] = "", [2067] = "", [2064] = "", [2065] = "", [2071] = "", [2069] = "", [2072] = "", [2063] = "" },
	[2069] = { [2068] = "", [2072] = "", [2064] = "", [2070] = "", [2074] = "", [2066] = "", [2073] = "", [2065] = "" },
	[2070] = { [2065] = "", [2074] = "", [2066] = "", [2073] = "", [2069] = "" },
	[2071] = { [2068] = "", [2067] = "", [2842] = "", [2072] = "" },
	[2072] = { [2068] = "", [2067] = "", [2073] = "", [2071] = "", [2069] = "" },
	[2073] = { [2068] = "", [2072] = "", [2074] = "", [2070] = "", [2069] = "" },
	[2074] = { [2070] = "", [2073] = "", [2069] = "" },
	[2075] = { [2079] = "", [2078] = "", [2076] = "" },
	[2076] = { [2077] = "", [2075] = "", [2080] = "", [2078] = "", [2079] = "" },
	[2077] = { [2080] = "", [2079] = "", [2076] = "" },
	[2078] = { [2075] = "", [2079] = "", [2082] = "", [2081] = "", [2076] = "" },
	[2079] = { [3465] = "", [2077] = "", [2082] = "", [2081] = "", [2075] = "", [2080] = "", [2078] = "", [2076] = "" },
	[2080] = { [2120] = "", [2077] = "", [2079] = "", [2082] = "", [3465] = "", [2076] = "" },
	[2081] = { [2082] = "", [2079] = "", [2084] = "", [2078] = "", [2085] = "" },
	[2082] = { [3465] = "", [2079] = "", [2084] = "", [2085] = "", [2080] = "", [2078] = "", [2081] = "" },
	[2084] = { [2085] = "", [2087] = "", [2088] = "", [2081] = "", [2082] = "" },
	[2085] = { [2082] = "", [2087] = "", [2088] = "", [2084] = "", [2081] = "", [3465] = "" },
	[2087] = { [2090] = "", [2085] = "", [2088] = "", [2091] = "", [2084] = "" },
	[2088] = { [2090] = "", [2085] = "", [2087] = "", [2084] = "", [3465] = "", [2091] = "" },
	[2090] = { [2093] = "", [2094] = "", [2087] = "", [2088] = "", [2091] = "" },
	[2091] = { [2090] = "", [2093] = "", [2094] = "", [2087] = "", [2088] = "" },
	[2093] = { [2090] = "", [2094] = "", [2097] = "", [2091] = "", [2096] = "" },
	[2094] = { [2090] = "", [2093] = "", [3469] = "", [2096] = "", [2097] = "", [2091] = "" },
	[2096] = { [2093] = "", [2094] = "", [2100] = "", [2097] = "", [2099] = "" },
	[2097] = { [2093] = "", [2096] = "", [2100] = "", [3469] = "", [2099] = "", [2094] = "" },
	[2099] = { [2103] = "", [2096] = "", [2100] = "", [2097] = "", [3472] = "" },
	[2100] = { [2103] = "", [2096] = "", [3468] = "", [3469] = "", [2097] = "", [2099] = "", [3472] = "" },
	[2103] = { [2107] = "", [3468] = "", [2105] = "", [2100] = "", [2106] = "", [2099] = "", [3472] = "" },
	[2105] = { [2106] = "", [2048] = "", [2103] = "", [2049] = "", [2050] = "", [3472] = "" },
	[2106] = { [2107] = "", [2103] = "", [2105] = "", [3468] = "", [2049] = "", [2050] = "", [3472] = "" },
	[2107] = { [2106] = "", [2103] = "", [3468] = "", [2050] = "" },
	[2120] = { [2121] = "", [3465] = "", [2080] = "" },
	[2121] = { [2122] = "", [2120] = "" },
	[2122] = { [2123] = "", [2121] = "" },
	[2123] = { [2124] = "", [2122] = "" },
	[2124] = { [2123] = "", [2125] = "" },
	[2125] = { [2126] = "", [2124] = "" },
	[2126] = { [2125] = "", [2127] = "" },
	[2127] = { [2126] = "", [2128] = "" },
	[2128] = { [2127] = "", [2129] = "" },
	[2129] = { [2130] = "", [2128] = "" },
	[2130] = { [2129] = "", [2131] = "" },
	[2131] = { [2130] = "" },
	[2144] = { [2148] = "", [2149] = "", [2145] = "" },
	[2145] = { [2146] = "", [2149] = "", [2144] = "", [2150] = "", [2148] = "" },
	[2146] = { [2147] = "", [2149] = "", [2151] = "", [2150] = "", [2145] = "" },
	[2147] = { [2146] = "", [2151] = "", [2150] = "" },
	[2148] = {
		[3471] = "",
		[2149] = "",
		[2144] = "",
		[2152] = "",
		[3470] = "",
		[3468] = "",
		[3469] = "",
		[2153] = "",
		[2145] = "",
	},
	[2149] = { [2148] = "", [2152] = "", [2153] = "", [2146] = "", [2144] = "", [2154] = "", [2150] = "", [2145] = "" },
	[2150] = { [2146] = "", [2153] = "", [2155] = "", [2149] = "", [2147] = "", [2154] = "", [2151] = "", [2145] = "" },
	[2151] = { [2146] = "", [2155] = "", [2154] = "", [2150] = "", [2147] = "" },
	[2152] = { [2148] = "", [3468] = "", [2153] = "", [2149] = "", [2156] = "", [2157] = "", [2107] = "" },
	[2153] = { [2148] = "", [2156] = "", [2150] = "", [2149] = "", [2158] = "", [2154] = "", [2157] = "", [2152] = "" },
	[2154] = { [2158] = "", [2157] = "", [2153] = "", [2149] = "", [2151] = "", [2159] = "", [2150] = "", [2155] = "" },
	[2155] = { [2158] = "", [2159] = "", [2154] = "", [2150] = "", [2151] = "" },
	[2156] = { [2153] = "", [2100] = "", [2050] = "", [2157] = "", [2152] = "" },
	[2157] = { [2158] = "", [2153] = "", [3471] = "", [3470] = "", [2156] = "", [2154] = "", [2152] = "" },
	[2158] = { [3470] = "", [2155] = "", [3471] = "", [2153] = "", [2154] = "", [2159] = "", [2157] = "" },
	[2159] = { [2158] = "", [3471] = "", [3470] = "", [2154] = "", [2155] = "" },
	[2168] = {
		[3623] = "Jump1",
		[3622] = "Jump1",
		[2170] = "",
		[3604] = "",
		[2172] = "",
		[3605] = "",
		[2171] = "",
		[2169] = "",
	},
	[2169] = { [2172] = "", [3604] = "", [2168] = "", [3605] = "", [2171] = "" },
	[2170] = { [2174] = "", [3624] = "Jump1", [2168] = "", [3623] = "Jump1", [2171] = "", [2173] = "" },
	[2171] = {
		[2174] = "",
		[2175] = "",
		[2173] = "",
		[2169] = "",
		[2168] = "",
		[3623] = "Jump1",
		[2172] = "",
		[2170] = "",
	},
	[2172] = { [2174] = "", [2175] = "", [2168] = "", [2171] = "", [2169] = "" },
	[2173] = {
		[2174] = "",
		[3624] = "Jump1",
		[2176] = "",
		[3623] = "Jump1",
		[3620] = "",
		[2177] = "",
		[2171] = "",
		[2170] = "",
	},
	[2174] = { [2176] = "", [2175] = "", [2178] = "", [2173] = "", [2172] = "", [2177] = "", [2171] = "", [2170] = "" },
	[2175] = { [2174] = "", [2178] = "", [2172] = "", [2177] = "", [2171] = "" },
	[2176] = { [2174] = "", [807] = "", [3624] = "Jump1", [3620] = "", [806] = "", [2177] = "", [2173] = "" },
	[2177] = { [807] = "", [2178] = "", [2173] = "", [2174] = "", [2175] = "", [2176] = "", [808] = "" },
	[2178] = { [2174] = "", [808] = "", [2177] = "", [809] = "", [2175] = "" },
	[2179] = { [2820] = "", [2180] = "", [2819] = "", [1320] = "", [2183] = "", [1319] = "", [2184] = "" },
	[2180] = { [1321] = "", [2183] = "", [2179] = "", [1320] = "", [2185] = "", [2181] = "", [1319] = "", [2184] = "" },
	[2181] = { [1322] = "", [2180] = "", [2185] = "", [1321] = "", [1320] = "", [2186] = "", [2182] = "", [2184] = "" },
	[2182] = { [1322] = "", [1321] = "", [2185] = "", [905] = "", [897] = "", [2186] = "", [901] = "", [2181] = "" },
	[2183] = { [2180] = "", [2179] = "", [2188] = "", [2184] = "", [2818] = "", [2819] = "", [2187] = "" },
	[2184] = { [2183] = "", [2180] = "", [2179] = "", [2188] = "", [2189] = "", [2181] = "", [2185] = "", [2187] = "" },
	[2185] = { [2188] = "", [2180] = "", [2186] = "", [2190] = "", [2189] = "", [2181] = "", [2182] = "", [2184] = "" },
	[2186] = { [901] = "", [905] = "", [2185] = "", [2190] = "", [2189] = "", [2181] = "", [2182] = "", [909] = "" },
	[2187] = { [2183] = "", [2818] = "", [2188] = "", [2191] = "", [2184] = "", [2819] = "", [2192] = "" },
	[2188] = { [2191] = "", [2183] = "", [2185] = "", [2193] = "", [2189] = "", [2192] = "", [2187] = "", [2184] = "" },
	[2189] = { [2192] = "", [2194] = "", [2185] = "", [2188] = "", [2193] = "", [2186] = "", [2190] = "", [2184] = "" },
	[2190] = { [2193] = "", [909] = "", [2185] = "", [905] = "", [2189] = "", [2186] = "", [913] = "", [2194] = "" },
	[2191] = { [2362] = "", [2195] = "", [2364] = "", [2188] = "", [2196] = "", [2192] = "", [2187] = "" },
	[2192] = { [2189] = "", [2195] = "", [2197] = "", [2188] = "", [2191] = "", [2193] = "", [2196] = "", [2187] = "" },
	[2193] = { [2196] = "", [2190] = "", [2194] = "", [2188] = "", [2189] = "", [2198] = "", [2197] = "", [2192] = "" },
	[2194] = { [917] = "", [2197] = "", [2189] = "", [2190] = "", [2193] = "", [2198] = "", [913] = "", [909] = "" },
	[2195] = { [2362] = "", [2200] = "", [2364] = "", [2192] = "", [2191] = "", [2366] = "", [2199] = "", [2196] = "" },
	[2196] = { [2199] = "", [2195] = "", [2193] = "", [2197] = "", [2191] = "", [2201] = "", [2200] = "", [2192] = "" },
	[2197] = { [2202] = "", [2196] = "", [2194] = "", [2201] = "", [2193] = "", [2198] = "", [2200] = "", [2192] = "" },
	[2198] = { [2202] = "", [921] = "", [917] = "", [2197] = "", [2193] = "", [2201] = "", [913] = "", [2194] = "" },
	[2199] = { [2195] = "", [2364] = "", [2366] = "", [2200] = "", [2196] = "" },
	[2200] = { [2195] = "", [2201] = "", [2197] = "", [2199] = "", [2196] = "" },
	[2201] = { [2202] = "", [2197] = "", [2198] = "", [2200] = "", [2196] = "" },
	[2202] = { [2197] = "", [921] = "", [2198] = "", [917] = "", [2201] = "" },
	[2203] = { [2210] = "", [2211] = "", [2808] = "", [2358] = "", [2204] = "" },
	[2204] = { [2210] = "", [2211] = "", [2205] = "", [2359] = "", [2212] = "", [2203] = "", [2358] = "", [2808] = "" },
	[2205] = {
		[2211] = "",
		[2355] = "",
		[2206] = "",
		[2359] = "",
		[2204] = "",
		[2212] = "",
		[2360] = "",
		[2358] = "",
		[2213] = "",
	},
	[2206] = { [2360] = "", [2205] = "", [2359] = "", [2214] = "", [2212] = "", [2207] = "", [2358] = "", [2213] = "" },
	[2207] = {
		[2360] = "",
		[2856] = "",
		[2206] = "",
		[2208] = "",
		[2213] = "",
		[2214] = "",
		[2855] = "",
		[2359] = "",
		[2357] = "",
		[2215] = "",
	},
	[2208] = { [2360] = "", [2856] = "", [2214] = "", [2207] = "", [2846] = "", [2215] = "" },
	[2210] = { [2211] = "", [2217] = "", [2203] = "", [2218] = "", [2204] = "" },
	[2211] = { [2210] = "", [2212] = "", [2219] = "", [2217] = "", [2205] = "", [2218] = "", [2203] = "", [2204] = "" },
	[2212] = { [2213] = "", [2205] = "", [2219] = "", [2211] = "", [2206] = "", [2218] = "", [2220] = "", [2204] = "" },
	[2213] = { [2221] = "", [2212] = "", [2219] = "", [2214] = "", [2206] = "", [2207] = "", [2220] = "", [2205] = "" },
	[2214] = { [2220] = "", [2222] = "", [2206] = "", [2215] = "", [2221] = "", [2207] = "", [2208] = "", [2213] = "" },
	[2215] = { [2221] = "", [2222] = "", [2214] = "", [2207] = "", [2208] = "", [2846] = "" },
	[2217] = { [2210] = "", [2211] = "" },
	[2218] = { [2210] = "", [2211] = "", [2224] = "", [2212] = "", [2226] = "", [2219] = "", [2225] = "" },
	[2219] = { [2225] = "", [2212] = "", [2227] = "", [2211] = "", [2226] = "", [2218] = "", [2220] = "", [2213] = "" },
	[2220] = { [2214] = "", [2212] = "", [2219] = "", [2228] = "", [2221] = "", [2226] = "", [2227] = "", [2213] = "" },
	[2221] = { [2215] = "", [2222] = "", [2227] = "", [2214] = "", [2229] = "", [2228] = "", [2220] = "", [2213] = "" },
	[2222] = { [2228] = "", [2214] = "", [2221] = "", [2229] = "", [2215] = "" },
	[2224] = { [2232] = "", [2231] = "", [2218] = "", [2812] = "", [2225] = "" },
	[2225] = { [2219] = "", [2232] = "", [2231] = "", [2218] = "", [2224] = "", [2226] = "", [2233] = "" },
	[2226] = { [2233] = "", [2232] = "", [2219] = "", [2234] = "", [2227] = "", [2218] = "", [2220] = "", [2225] = "" },
	[2227] = { [2233] = "", [2235] = "", [2219] = "", [2228] = "", [2221] = "", [2226] = "", [2220] = "", [2234] = "" },
	[2228] = { [2229] = "", [2222] = "", [2227] = "", [2235] = "", [2221] = "", [2236] = "", [2220] = "", [2234] = "" },
	[2229] = { [2235] = "", [2222] = "", [2228] = "", [2221] = "", [2236] = "" },
	[2231] = { [2232] = "", [2814] = "", [2239] = "", [2812] = "", [2224] = "", [2238] = "", [2225] = "" },
	[2232] = { [2238] = "", [2240] = "", [2226] = "", [2231] = "", [2233] = "", [2224] = "", [2239] = "", [2225] = "" },
	[2233] = { [2239] = "", [2232] = "", [2227] = "", [2241] = "", [2234] = "", [2226] = "", [2240] = "", [2225] = "" },
	[2234] = { [2228] = "", [2240] = "", [2227] = "", [2241] = "", [2242] = "", [2226] = "", [2235] = "", [2233] = "" },
	[2235] = { [2241] = "", [2229] = "", [2227] = "", [2228] = "", [2243] = "", [2242] = "", [2236] = "", [2234] = "" },
	[2236] = { [2242] = "", [2243] = "", [2228] = "", [2229] = "", [2235] = "" },
	[2238] = { [2239] = "", [2232] = "", [2809] = "", [2231] = "", [872] = "", [2812] = "", [2245] = "", [2246] = "" },
	[2239] = { [2240] = "", [2232] = "", [2233] = "", [2231] = "", [2247] = "", [2238] = "", [2245] = "", [2246] = "" },
	[2240] = { [2246] = "", [2232] = "", [2234] = "", [2239] = "", [2247] = "", [2248] = "", [2241] = "", [2233] = "" },
	[2241] = { [2247] = "", [2240] = "", [2235] = "", [2242] = "", [2248] = "", [2249] = "", [2234] = "", [2233] = "" },
	[2242] = { [2248] = "", [2249] = "", [2243] = "", [2235] = "", [2250] = "", [2241] = "", [2236] = "", [2234] = "" },
	[2243] = { [2249] = "", [2235] = "", [2250] = "", [2236] = "", [2242] = "" },
	[2245] = { [2253] = "", [2809] = "", [876] = "", [2239] = "", [2252] = "", [2238] = "", [872] = "", [2246] = "" },
	[2246] = { [2253] = "", [2240] = "", [2252] = "", [2239] = "", [2247] = "", [2238] = "", [2245] = "", [2254] = "" },
	[2247] = { [2254] = "", [2240] = "", [2253] = "", [2239] = "", [2248] = "", [2241] = "", [2255] = "", [2246] = "" },
	[2248] = { [2254] = "", [2240] = "", [2242] = "", [2241] = "", [2247] = "", [2256] = "", [2255] = "", [2249] = "" },
	[2249] = { [2250] = "", [2256] = "", [2243] = "", [2241] = "", [2248] = "", [2257] = "", [2255] = "", [2242] = "" },
	[2250] = { [2249] = "", [2243] = "", [2242] = "", [2256] = "", [2257] = "" },
	[2252] = { [2253] = "", [2259] = "", [872] = "", [876] = "", [2246] = "", [2245] = "", [2260] = "" },
	[2253] = { [2254] = "", [2247] = "", [2259] = "", [2261] = "", [2252] = "", [2260] = "", [2245] = "", [2246] = "" },
	[2254] = { [2253] = "", [2260] = "", [2248] = "", [2262] = "", [2247] = "", [2255] = "", [2261] = "", [2246] = "" },
	[2255] = { [2254] = "", [2256] = "", [2248] = "", [2249] = "", [2247] = "", [2263] = "", [2261] = "", [2262] = "" },
	[2256] = { [2262] = "", [2263] = "", [2250] = "", [2264] = "", [2248] = "", [2257] = "", [2255] = "", [2249] = "" },
	[2257] = { [2256] = "", [2263] = "", [2250] = "", [2264] = "", [2249] = "" },
	[2259] = { [2253] = "", [2267] = "", [2252] = "", [2260] = "" },
	[2260] = { [2253] = "", [2268] = "", [2259] = "", [2254] = "", [2252] = "", [2261] = "", [2267] = "" },
	[2261] = { [2253] = "", [2267] = "", [2269] = "", [2268] = "", [2262] = "", [2254] = "", [2255] = "", [2260] = "" },
	[2262] = { [2254] = "", [2263] = "", [2269] = "", [2268] = "", [2256] = "", [2255] = "", [2261] = "", [2270] = "" },
	[2263] = { [2269] = "", [2256] = "", [2271] = "", [2264] = "", [2262] = "", [2257] = "", [2255] = "", [2270] = "" },
	[2264] = { [2270] = "", [2256] = "", [2271] = "", [2263] = "", [2257] = "" },
	[2267] = { [2268] = "", [2274] = "", [2259] = "", [2275] = "", [2261] = "", [2260] = "" },
	[2268] = { [2274] = "", [2267] = "", [2269] = "", [2276] = "", [2262] = "", [2275] = "", [2261] = "", [2260] = "" },
	[2269] = { [2268] = "", [2263] = "", [2275] = "", [2270] = "", [2262] = "", [2277] = "", [2261] = "", [2276] = "" },
	[2270] = { [2271] = "", [2263] = "", [2269] = "", [2278] = "", [2262] = "", [2277] = "", [2264] = "", [2276] = "" },
	[2271] = { [2277] = "", [2263] = "", [2278] = "", [2264] = "", [2270] = "" },
	[2273] = { [2280] = "", [892] = "", [2848] = "", [2274] = "" },
	[2274] = { [2268] = "", [2280] = "", [2282] = "", [2273] = "", [2275] = "", [2848] = "", [2267] = "" },
	[2275] = { [2268] = "", [2282] = "", [2269] = "", [2276] = "", [2283] = "", [2274] = "", [2267] = "" },
	[2276] = { [2268] = "", [2284] = "", [2269] = "", [2282] = "", [2275] = "", [2283] = "", [2277] = "", [2270] = "" },
	[2277] = { [2285] = "", [2284] = "", [2269] = "", [2271] = "", [2278] = "", [2283] = "", [2276] = "", [2270] = "" },
	[2278] = { [2284] = "", [2271] = "", [2277] = "", [2285] = "", [2270] = "" },
	[2280] = { [2849] = "", [892] = "", [2273] = "", [2848] = "", [2287] = "", [896] = "", [2274] = "" },
	[2282] = { [2289] = "", [2290] = "", [2847] = "", [2283] = "", [2275] = "", [2276] = "", [2274] = "" },
	[2283] = { [2289] = "", [2284] = "", [2282] = "", [2291] = "", [2277] = "", [2275] = "", [2290] = "", [2276] = "" },
	[2284] = { [2290] = "", [2292] = "", [2285] = "", [2291] = "", [2278] = "", [2283] = "", [2277] = "", [2276] = "" },
	[2285] = { [2284] = "", [2291] = "", [2292] = "", [2278] = "", [2277] = "" },
	[2287] = { [2849] = "", [2280] = "", [892] = "", [2294] = "", [2848] = "", [2295] = "", [896] = "", [900] = "" },
	[2289] = { [2847] = "", [2290] = "", [2295] = "", [2296] = "", [2283] = "", [2282] = "", [2297] = "" },
	[2290] = { [2296] = "", [2289] = "", [2282] = "", [2291] = "", [2284] = "", [2283] = "", [2298] = "", [2297] = "" },
	[2291] = { [2285] = "", [2284] = "", [2290] = "", [2292] = "", [2299] = "", [2283] = "", [2298] = "", [2297] = "" },
	[2292] = { [2284] = "", [2285] = "", [2291] = "", [2299] = "", [2298] = "" },
	[2294] = { [2849] = "", [2302] = "", [2287] = "", [900] = "", [896] = "", [2295] = "" },
	[2295] = { [2303] = "", [2289] = "", [2296] = "", [2294] = "", [2287] = "", [2849] = "", [2302] = "" },
	[2296] = { [2303] = "", [2289] = "", [2290] = "", [2302] = "", [2295] = "", [2304] = "", [2297] = "" },
	[2297] = { [2303] = "", [2289] = "", [2296] = "", [2291] = "", [2305] = "", [2304] = "", [2298] = "", [2290] = "" },
	[2298] = { [2306] = "", [2292] = "", [2290] = "", [2291] = "", [2305] = "", [2304] = "", [2299] = "", [2297] = "" },
	[2299] = { [2306] = "", [2291] = "", [2305] = "", [2292] = "", [2298] = "" },
	[2302] = { [2303] = "", [2310] = "", [2296] = "", [2294] = "", [2309] = "", [2295] = "" },
	[2303] = { [2309] = "", [2302] = "", [2296] = "", [2310] = "", [2311] = "", [2295] = "", [2304] = "", [2297] = "" },
	[2304] = { [2303] = "", [2310] = "", [2296] = "", [2305] = "", [2311] = "", [2312] = "", [2298] = "", [2297] = "" },
	[2305] = { [2306] = "", [2311] = "", [2312] = "", [2313] = "", [2299] = "", [2304] = "", [2298] = "", [2297] = "" },
	[2306] = { [2312] = "", [2313] = "", [2299] = "", [2305] = "", [2298] = "" },
	[2309] = { [2316] = "", [2302] = "", [2303] = "", [2315] = "", [2310] = "", [2317] = "" },
	[2310] = { [2303] = "", [2302] = "", [2316] = "", [2304] = "", [2311] = "", [2309] = "", [2317] = "", [2318] = "" },
	[2311] = { [2303] = "", [2310] = "", [2312] = "", [2319] = "", [2305] = "", [2304] = "", [2317] = "", [2318] = "" },
	[2312] = { [2306] = "", [2305] = "", [2313] = "", [2319] = "", [2311] = "", [2304] = "", [2320] = "", [2318] = "" },
	[2313] = { [2306] = "", [2319] = "", [2312] = "", [2321] = "", [2305] = "", [2320] = "" },
	[2315] = { [2316] = "", [2323] = "", [2309] = "", [2322] = "" },
	[2316] = { [2324] = "", [2310] = "", [2323] = "", [2315] = "", [2322] = "", [2317] = "", [2309] = "" },
	[2317] = { [2324] = "", [2310] = "", [2323] = "", [2325] = "", [2311] = "", [2309] = "", [2316] = "", [2318] = "" },
	[2318] = { [2324] = "", [2310] = "", [2312] = "", [2319] = "", [2311] = "", [2325] = "", [2317] = "", [2326] = "" },
	[2319] = { [2320] = "", [2313] = "", [2312] = "", [2326] = "", [2311] = "", [2325] = "", [2318] = "" },
	[2320] = { [2326] = "", [2313] = "", [2319] = "", [2321] = "", [2312] = "" },
	[2321] = { [2313] = "", [2731] = "MultiJump", [2730] = "MultiJump", [2320] = "" },
	[2322] = { [2316] = "", [2323] = "", [2315] = "", [2330] = "", [2329] = "" },
	[2323] = { [2316] = "", [2324] = "", [2322] = "", [2315] = "", [2330] = "", [2331] = "", [2317] = "", [2329] = "" },
	[2324] = { [2316] = "", [2331] = "", [2323] = "", [2332] = "", [2330] = "", [2325] = "", [2317] = "", [2318] = "" },
	[2325] = { [2324] = "", [2319] = "", [2331] = "", [2332] = "", [2333] = "", [2326] = "", [2317] = "", [2318] = "" },
	[2326] = { [2333] = "", [2729] = "Jump", [2319] = "", [2320] = "", [2325] = "", [2332] = "", [2318] = "" },
	[2329] = { [2336] = "", [2322] = "", [2323] = "", [2330] = "", [2337] = "" },
	[2330] = { [2324] = "", [2338] = "", [2323] = "", [2336] = "", [2331] = "", [2337] = "", [2322] = "", [2329] = "" },
	[2331] = { [2324] = "", [2338] = "", [2323] = "", [2332] = "", [2330] = "", [2325] = "", [2337] = "", [2339] = "" },
	[2332] = { [2324] = "", [2338] = "", [2339] = "", [2326] = "", [2340] = "", [2325] = "", [2333] = "", [2331] = "" },
	[2333] = { [2340] = "", [2332] = "", [2326] = "", [2325] = "", [2339] = "", [2729] = "Jump" },
	[2336] = { [2330] = "", [2337] = "", [2329] = "" },
	[2337] = { [2338] = "", [2331] = "", [2330] = "", [2336] = "", [2329] = "" },
	[2338] = { [2339] = "", [2332] = "", [2330] = "", [2337] = "", [2795] = "", [2331] = "" },
	[2339] = { [2333] = "", [2338] = "", [2331] = "", [2332] = "", [2340] = "" },
	[2340] = { [2333] = "", [2339] = "", [2332] = "" },
	[2343] = { [2344] = "", [2346] = "", [2347] = "" },
	[2344] = { [2347] = "", [2343] = "", [2348] = "", [2346] = "" },
	[2346] = { [2347] = "", [2343] = "", [2349] = "", [2344] = "", [2350] = "" },
	[2347] = { [2350] = "", [2346] = "", [2351] = "", [2349] = "", [2344] = "", [2348] = "", [2343] = "" },
	[2348] = { [2347] = "", [2350] = "", [2344] = "", [2351] = "" },
	[2349] = { [2350] = "", [2352] = "", [2353] = "", [2805] = "", [2347] = "", [2346] = "" },
	[2350] = { [2347] = "", [2346] = "", [2353] = "", [2352] = "", [2349] = "", [2354] = "", [2348] = "", [2351] = "" },
	[2351] = { [2350] = "", [2354] = "", [2353] = "", [2348] = "", [2347] = "" },
	[2352] = { [2350] = "", [2805] = "", [2353] = "", [2355] = "", [2349] = "", [2356] = "" },
	[2353] = { [2350] = "", [2352] = "", [2354] = "", [2356] = "", [2349] = "", [2355] = "", [2357] = "", [2351] = "" },
	[2354] = { [2350] = "", [2353] = "", [2356] = "", [2851] = "", [2858] = "", [2357] = "", [2351] = "" },
	[2355] = {
		[2805] = "",
		[2359] = "",
		[2808] = "",
		[2205] = "",
		[2353] = "",
		[2356] = "",
		[2807] = "",
		[2358] = "",
		[2352] = "",
	},
	[2356] = { [2358] = "", [2352] = "", [2353] = "", [2355] = "", [2354] = "", [2360] = "", [2359] = "", [2357] = "" },
	[2357] = { [2858] = "", [2360] = "", [2354] = "", [2356] = "", [2851] = "", [2207] = "", [2359] = "", [2353] = "" },
	[2358] = {
		[2355] = "",
		[2206] = "",
		[2203] = "",
		[2359] = "",
		[2204] = "",
		[2205] = "",
		[2356] = "",
		[2807] = "",
		[2808] = "",
	},
	[2359] = {
		[2360] = "",
		[2355] = "",
		[2206] = "",
		[2357] = "",
		[2204] = "",
		[2205] = "",
		[2356] = "",
		[2207] = "",
		[2358] = "",
	},
	[2360] = {
		[2850] = "",
		[2796] = "",
		[2206] = "",
		[2359] = "",
		[2205] = "",
		[2855] = "",
		[2356] = "",
		[2858] = "",
		[2207] = "",
		[2208] = "",
		[2357] = "",
	},
	[2361] = { [2362] = "", [283] = "", [2364] = "", [2363] = "", [288] = "" },
	[2362] = { [2195] = "", [2364] = "", [2191] = "", [2363] = "", [2361] = "" },
	[2363] = { [2362] = "", [288] = "", [2364] = "", [2854] = "", [283] = "", [2366] = "", [2361] = "", [293] = "" },
	[2364] = { [2362] = "", [2195] = "", [2854] = "", [2199] = "", [2191] = "", [2363] = "", [2361] = "", [2366] = "" },
	[2366] = { [2195] = "", [2364] = "", [2363] = "", [2199] = "", [2854] = "" },
	[2367] = { [2375] = "", [2374] = "", [2861] = "Jump", [2200] = "", [2368] = "", [2199] = "" },
	[2368] = { [2376] = "", [2369] = "", [2374] = "", [2201] = "", [2367] = "", [2200] = "", [2375] = "" },
	[2369] = { [2376] = "", [2370] = "", [2201] = "", [2202] = "", [2375] = "", [2368] = "", [2377] = "" },
	[2370] = { [2376] = "", [2369] = "", [2378] = "", [2202] = "", [2371] = "", [921] = "", [2377] = "" },
	[2371] = {
		[2375] = "",
		[2370] = "",
		[2372] = "",
		[2378] = "",
		[2382] = "",
		[2859] = "",
		[2377] = "",
		[922] = "",
		[921] = "",
		[2379] = "",
	},
	[2372] = { [2379] = "", [2380] = "", [2378] = "", [923] = "", [922] = "", [2373] = "", [2371] = "" },
	[2373] = { [924] = "", [2379] = "", [2380] = "", [2372] = "", [923] = "" },
	[2374] = { [2375] = "", [2861] = "Jump", [2382] = "", [2367] = "", [2368] = "", [2381] = "" },
	[2375] = {
		[2383] = "",
		[2382] = "",
		[2368] = "",
		[2381] = "",
		[2376] = "",
		[2369] = "",
		[2374] = "",
		[2367] = "",
		[2371] = "",
	},
	[2376] = { [2375] = "", [2383] = "", [2369] = "", [2370] = "", [2382] = "", [2384] = "", [2368] = "", [2377] = "" },
	[2377] = { [2376] = "", [2370] = "", [2383] = "", [2378] = "", [2369] = "", [2384] = "", [2385] = "", [2371] = "" },
	[2378] = { [2377] = "", [2370] = "", [2372] = "", [2386] = "", [2379] = "", [2384] = "", [2385] = "", [2371] = "" },
	[2379] = { [2386] = "", [2373] = "", [2372] = "", [2378] = "", [2380] = "", [2385] = "", [2371] = "" },
	[2380] = { [2379] = "", [2372] = "", [2386] = "", [2373] = "" },
	[2381] = { [2375] = "", [2875] = "", [2374] = "", [2382] = "", [2861] = "Jump" },
	[2382] = { [2376] = "", [2383] = "", [2374] = "", [2371] = "", [2375] = "", [2860] = "", [2381] = "" },
	[2383] = { [2375] = "", [2876] = "", [2376] = "", [2382] = "", [2384] = "", [2377] = "" },
	[2384] = { [2376] = "", [2383] = "", [2378] = "", [2385] = "", [2377] = "" },
	[2385] = { [2379] = "", [2378] = "", [2384] = "", [2386] = "", [2377] = "" },
	[2386] = { [2379] = "", [2380] = "", [2378] = "", [2385] = "" },
	[2388] = { [2389] = "", [2398] = "", [2397] = "" },
	[2389] = { [2388] = "", [2390] = "", [2397] = "", [2398] = "", [2399] = "" },
	[2390] = { [2391] = "", [2400] = "", [2389] = "", [2398] = "", [2399] = "" },
	[2391] = { [2390] = "", [2400] = "", [2392] = "", [2399] = "", [2401] = "" },
	[2392] = { [2391] = "", [158] = "", [2393] = "", [2980] = "", [2402] = "", [2400] = "", [2401] = "" },
	[2393] = {
		[159] = "",
		[2403] = "",
		[2394] = "",
		[158] = "",
		[2980] = "",
		[2402] = "",
		[153] = "",
		[2392] = "",
		[2401] = "",
	},
	[2394] = { [2404] = "", [158] = "", [2393] = "", [159] = "", [2402] = "", [2403] = "", [2395] = "", [160] = "" },
	[2395] = { [2404] = "", [160] = "", [2396] = "", [2405] = "", [161] = "", [2403] = "", [159] = "", [2394] = "" },
	[2396] = { [2404] = "", [162] = "", [2903] = "", [2405] = "", [161] = "", [2902] = "", [2395] = "", [160] = "" },
	[2397] = { [2388] = "", [2406] = "", [2389] = "", [2407] = "", [2398] = "" },
	[2398] = { [2388] = "", [2408] = "", [2406] = "", [2397] = "", [2389] = "", [2407] = "", [2399] = "", [2390] = "" },
	[2399] = { [2391] = "", [2408] = "", [2400] = "", [2407] = "", [2389] = "", [2398] = "", [2409] = "", [2390] = "" },
	[2400] = { [2391] = "", [2409] = "", [2408] = "", [2392] = "", [2410] = "", [2390] = "", [2399] = "", [2401] = "" },
	[2401] = { [2391] = "", [2411] = "", [2400] = "", [2409] = "", [2410] = "", [2393] = "", [2402] = "", [2392] = "" },
	[2402] = { [2410] = "", [2411] = "", [2393] = "", [2394] = "", [2392] = "", [2403] = "", [2412] = "", [2401] = "" },
	[2403] = { [2404] = "", [2411] = "", [2393] = "", [2395] = "", [2402] = "", [2413] = "", [2412] = "", [2394] = "" },
	[2404] = { [2412] = "", [2414] = "", [2396] = "", [2405] = "", [2413] = "", [2403] = "", [2395] = "", [2394] = "" },
	[2405] = { [2404] = "", [2903] = "", [2396] = "", [2902] = "", [161] = "", [2414] = "", [2395] = "", [2413] = "" },
	[2406] = { [2397] = "", [2398] = "", [2407] = "", [2416] = "", [2415] = "" },
	[2407] = { [2415] = "", [2408] = "", [2416] = "", [2397] = "", [2417] = "", [2398] = "", [2399] = "", [2406] = "" },
	[2408] = { [2416] = "", [2409] = "", [2400] = "", [2418] = "", [2417] = "", [2407] = "", [2399] = "", [2398] = "" },
	[2409] = { [2417] = "", [2408] = "", [2400] = "", [2418] = "", [2410] = "", [2419] = "", [2399] = "", [2401] = "" },
	[2410] = { [2420] = "", [2409] = "", [2400] = "", [2418] = "", [2419] = "", [2402] = "", [2411] = "", [2401] = "" },
	[2411] = { [2420] = "", [2421] = "", [2419] = "", [2402] = "", [2410] = "", [2403] = "", [2412] = "", [2401] = "" },
	[2412] = { [2404] = "", [2411] = "", [2420] = "", [2422] = "", [2402] = "", [2403] = "", [2421] = "", [2413] = "" },
	[2413] = { [2404] = "", [2421] = "", [2414] = "", [2405] = "", [2423] = "", [2422] = "", [2412] = "", [2403] = "" },
	[2414] = { [2404] = "", [2405] = "", [2423] = "", [2422] = "", [2902] = "", [2413] = "" },
	[2415] = { [2406] = "", [2407] = "", [2424] = "", [2425] = "", [2416] = "" },
	[2416] = { [2424] = "", [2408] = "", [2426] = "", [2406] = "", [2417] = "", [2407] = "", [2425] = "", [2415] = "" },
	[2417] = { [2425] = "", [2408] = "", [2409] = "", [2416] = "", [2427] = "", [2407] = "", [2426] = "", [2418] = "" },
	[2418] = { [2417] = "", [2409] = "", [2410] = "", [2428] = "", [2427] = "", [2419] = "", [2426] = "", [2408] = "" },
	[2419] = { [2420] = "", [2409] = "", [2427] = "", [2418] = "", [2410] = "", [2411] = "", [2429] = "", [2428] = "" },
	[2420] = { [2430] = "", [2429] = "", [2410] = "", [2428] = "", [2419] = "", [2421] = "", [2412] = "", [2411] = "" },
	[2421] = { [2430] = "", [2411] = "", [2429] = "", [2420] = "", [2431] = "", [2422] = "", [2412] = "", [2413] = "" },
	[2422] = { [2431] = "", [2421] = "", [2430] = "", [2432] = "", [2423] = "", [2414] = "", [2412] = "", [2413] = "" },
	[2423] = { [2431] = "", [2902] = "", [2432] = "", [2422] = "", [2414] = "", [2413] = "" },
	[2424] = { [2434] = "", [2416] = "", [2433] = "", [2415] = "", [2425] = "" },
	[2425] = { [2433] = "", [2435] = "", [2434] = "", [2416] = "", [2417] = "", [2415] = "", [2426] = "", [2424] = "" },
	[2426] = { [2436] = "", [2418] = "", [2434] = "", [2416] = "", [2417] = "", [2435] = "", [2425] = "", [2427] = "" },
	[2427] = { [2428] = "", [2419] = "", [2437] = "", [2418] = "", [2436] = "", [2435] = "", [2426] = "", [2417] = "" },
	[2428] = { [2420] = "", [2429] = "", [2437] = "", [2418] = "", [2427] = "", [2438] = "", [2436] = "", [2419] = "" },
	[2429] = { [2420] = "", [2439] = "", [2437] = "", [2428] = "", [2419] = "", [2438] = "", [2421] = "", [2430] = "" },
	[2430] = { [2420] = "", [2429] = "", [2438] = "", [2431] = "", [2440] = "", [2422] = "", [2421] = "", [2439] = "" },
	[2431] = { [2430] = "", [2440] = "", [2439] = "", [2421] = "", [2423] = "", [2422] = "", [2441] = "", [2432] = "" },
	[2432] = { [2431] = "", [2440] = "", [2902] = "", [2423] = "", [2422] = "", [2441] = "" },
	[2433] = { [2434] = "", [2443] = "", [2442] = "", [2425] = "", [2424] = "" },
	[2434] = { [2442] = "", [2426] = "", [2443] = "", [2444] = "", [2433] = "", [2424] = "", [2425] = "", [2435] = "" },
	[2435] = { [2445] = "", [2443] = "", [2434] = "", [2427] = "", [2436] = "", [2444] = "", [2425] = "", [2426] = "" },
	[2436] = { [2445] = "", [2444] = "", [2437] = "", [2446] = "", [2427] = "", [2435] = "", [2426] = "", [2428] = "" },
	[2437] = { [2445] = "", [2429] = "", [2447] = "", [2428] = "", [2436] = "", [2438] = "", [2427] = "", [2446] = "" },
	[2438] = { [2430] = "", [2429] = "", [2437] = "", [2428] = "", [2448] = "", [2446] = "", [2439] = "", [2447] = "" },
	[2439] = { [2430] = "", [2429] = "", [2447] = "", [2431] = "", [2448] = "", [2438] = "", [2449] = "", [2440] = "" },
	[2440] = { [2430] = "", [2449] = "", [2448] = "", [2439] = "", [2450] = "", [2431] = "", [2441] = "", [2432] = "" },
	[2441] = { [2431] = "", [2440] = "", [2450] = "", [2449] = "", [2432] = "" },
	[2442] = { [2443] = "", [2433] = "", [2452] = "", [2434] = "", [2451] = "" },
	[2443] = { [2442] = "", [2435] = "", [2434] = "", [2444] = "", [2433] = "", [2452] = "", [2453] = "", [2451] = "" },
	[2444] = { [2445] = "", [2452] = "", [2443] = "", [2454] = "", [2436] = "", [2435] = "", [2453] = "", [2434] = "" },
	[2445] = { [2453] = "", [2437] = "", [2444] = "", [2446] = "", [2436] = "", [2435] = "", [2454] = "", [2455] = "" },
	[2446] = { [2445] = "", [2454] = "", [2437] = "", [2447] = "", [2436] = "", [2438] = "", [2456] = "", [2455] = "" },
	[2447] = { [2457] = "", [2439] = "", [2437] = "", [2446] = "", [2448] = "", [2438] = "", [2456] = "", [2455] = "" },
	[2448] = { [2458] = "", [2439] = "", [2447] = "", [2457] = "", [2440] = "", [2438] = "", [2456] = "", [2449] = "" },
	[2449] = { [2457] = "", [2440] = "", [2450] = "", [2458] = "", [2448] = "", [2459] = "", [2441] = "", [2439] = "" },
	[2450] = { [2837] = "", [2440] = "", [2459] = "", [2839] = "", [2458] = "", [2441] = "", [2449] = "" },
	[2451] = { [2461] = "", [2443] = "", [2442] = "", [2452] = "", [2460] = "" },
	[2452] = { [2462] = "", [2460] = "", [2443] = "", [2444] = "", [2461] = "", [2442] = "", [2453] = "", [2451] = "" },
	[2453] = { [2462] = "", [2461] = "", [2443] = "", [2445] = "", [2444] = "", [2452] = "", [2454] = "", [2463] = "" },
	[2454] = { [2445] = "", [2462] = "", [2444] = "", [2446] = "", [2464] = "", [2455] = "", [2453] = "", [2463] = "" },
	[2455] = { [2445] = "", [2464] = "", [2447] = "", [2446] = "", [2465] = "", [2456] = "", [2454] = "", [2463] = "" },
	[2456] = { [2457] = "", [2466] = "", [2447] = "", [2446] = "", [2465] = "", [2448] = "", [2464] = "", [2455] = "" },
	[2457] = { [2465] = "", [2466] = "", [2447] = "", [2458] = "", [2448] = "", [2449] = "", [2456] = "", [2467] = "" },
	[2458] = { [2468] = "", [2449] = "", [2466] = "", [2457] = "", [2448] = "", [2450] = "", [2459] = "", [2467] = "" },
	[2459] = { [2468] = "", [2449] = "", [2839] = "", [2458] = "", [2450] = "", [2837] = "", [2836] = "", [2467] = "" },
	[2460] = { [103] = "", [2452] = "", [2461] = "", [2451] = "" },
	[2461] = { [2462] = "", [103] = "", [104] = "", [2460] = "", [2452] = "", [2453] = "", [2451] = "" },
	[2462] = { [2454] = "", [103] = "", [2461] = "", [104] = "", [105] = "", [2452] = "", [2453] = "", [2463] = "" },
	[2463] = { [2462] = "", [106] = "", [104] = "", [2454] = "", [105] = "", [2464] = "", [2453] = "", [2455] = "" },
	[2464] = { [2456] = "", [106] = "", [105] = "", [107] = "", [2465] = "", [2463] = "", [2454] = "", [2455] = "" },
	[2465] = { [108] = "", [2466] = "", [107] = "", [2457] = "", [106] = "", [2464] = "", [2456] = "", [2455] = "" },
	[2466] = { [109] = "", [2467] = "", [107] = "", [2457] = "", [2465] = "", [2458] = "", [2456] = "", [108] = "" },
	[2467] = { [2468] = "", [2466] = "", [110] = "", [2457] = "", [2459] = "", [2458] = "", [109] = "", [108] = "" },
	[2468] = { [2837] = "", [2836] = "", [110] = "", [2458] = "", [2459] = "", [109] = "", [2467] = "" },
	[2470] = { [2471] = "", [2330] = "", [2331] = "", [2329] = "", [2476] = "", [2475] = "", [2477] = "" },
	[2471] = { [2330] = "", [2329] = "", [2331] = "", [2332] = "", [2476] = "", [2478] = "", [2477] = "", [2470] = "" },
	[2473] = { [2333] = "", [2480] = "", [2331] = "", [2332] = "", [2479] = "", [2474] = "" },
	[2474] = { [2333] = "", [2480] = "", [2473] = "", [2332] = "", [2479] = "", [2734] = "" },
	[2475] = { [923] = "", [2379] = "", [2481] = "", [2372] = "", [2476] = "", [2373] = "", [2482] = "", [2470] = "" },
	[2476] = { [2471] = "", [2483] = "", [2481] = "", [2477] = "", [2475] = "", [2482] = "", [2470] = "" },
	[2477] = { [2471] = "", [2482] = "", [2483] = "", [2484] = "", [2476] = "", [2478] = "", [2470] = "" },
	[2478] = { [2484] = "", [2483] = "", [2471] = "", [2479] = "", [2485] = "", [2477] = "" },
	[2479] = { [2484] = "", [2480] = "", [2473] = "", [2474] = "", [2486] = "", [2485] = "", [2478] = "" },
	[2480] = { [2740] = "", [2473] = "", [2734] = "", [2479] = "", [2485] = "", [2486] = "", [2474] = "" },
	[2481] = { [2373] = "", [2379] = "", [2372] = "", [2476] = "", [2488] = "", [2475] = "", [2482] = "", [2487] = "" },
	[2482] = { [2489] = "", [2487] = "", [2481] = "", [2477] = "", [2475] = "", [2488] = "", [2476] = "", [2483] = "" },
	[2483] = { [2489] = "", [2488] = "", [2478] = "", [2490] = "", [2476] = "", [2484] = "", [2482] = "", [2477] = "" },
	[2484] = { [2489] = "", [2483] = "", [2491] = "", [2490] = "", [2479] = "", [2485] = "", [2478] = "", [2477] = "" },
	[2485] = { [2484] = "", [2480] = "", [2490] = "", [2479] = "", [2491] = "", [2486] = "", [2478] = "" },
	[2486] = { [2740] = "", [2480] = "", [2733] = "", [2479] = "", [2485] = "", [2491] = "" },
	[2487] = {
		[2481] = "",
		[2385] = "",
		[648] = "",
		[2379] = "",
		[658] = "",
		[2488] = "",
		[3637] = "",
		[2482] = "",
		[3641] = "",
	},
	[2488] = {
		[2489] = "",
		[3637] = "",
		[3663] = "",
		[3641] = "",
		[3640] = "",
		[2481] = "",
		[3639] = "",
		[2483] = "",
		[2482] = "",
		[2487] = "",
	},
	[2489] = {
		[2484] = "",
		[3637] = "",
		[3641] = "",
		[3640] = "",
		[2490] = "",
		[3639] = "",
		[2488] = "",
		[2482] = "",
		[2483] = "",
	},
	[2490] = { [2489] = "", [2484] = "", [3639] = "", [2485] = "", [2491] = "", [2483] = "" },
	[2491] = { [2490] = "", [3639] = "", [2485] = "", [2486] = "", [2484] = "" },
	[2493] = { [2494] = "", [2502] = "", [2503] = "" },
	[2494] = { [2493] = "", [2502] = "", [2503] = "", [2504] = "", [2495] = "" },
	[2495] = { [2503] = "", [2496] = "", [2504] = "", [2505] = "", [2494] = "" },
	[2496] = { [2497] = "", [2506] = "", [2495] = "", [2505] = "", [2504] = "" },
	[2497] = { [2498] = "", [2496] = "", [2506] = "", [2505] = "", [2507] = "" },
	[2498] = { [2497] = "", [2499] = "", [2507] = "", [2506] = "", [2508] = "" },
	[2499] = { [2498] = "", [2507] = "", [2509] = "", [2500] = "", [2508] = "" },
	[2500] = { [2499] = "", [2509] = "", [2501] = "", [2510] = "", [2508] = "" },
	[2501] = { [2509] = "", [2510] = "", [2500] = "" },
	[2502] = { [2493] = "", [2494] = "", [2503] = "", [2511] = "", [2512] = "" },
	[2503] = { [2511] = "", [2493] = "", [2502] = "", [2495] = "", [2504] = "", [2494] = "", [2513] = "", [2512] = "" },
	[2504] = { [2512] = "", [2503] = "", [2494] = "", [2505] = "", [2496] = "", [2495] = "", [2513] = "", [2514] = "" },
	[2505] = { [2495] = "", [2497] = "", [2506] = "", [2515] = "", [2496] = "", [2504] = "", [2513] = "", [2514] = "" },
	[2506] = { [2507] = "", [2497] = "", [2498] = "", [2515] = "", [2496] = "", [2516] = "", [2505] = "", [2514] = "" },
	[2507] = { [2515] = "", [2497] = "", [2499] = "", [2498] = "", [2516] = "", [2517] = "", [2506] = "", [2508] = "" },
	[2508] = { [2516] = "", [2507] = "", [2499] = "", [2498] = "", [2517] = "", [2518] = "", [2509] = "", [2500] = "" },
	[2509] = { [2510] = "", [2501] = "", [2499] = "", [2519] = "", [2517] = "", [2518] = "", [2508] = "", [2500] = "" },
	[2510] = { [2501] = "", [2509] = "", [2518] = "", [2519] = "", [2500] = "" },
	[2511] = { [2520] = "", [2503] = "", [2521] = "", [2502] = "", [2512] = "" },
	[2512] = { [2520] = "", [2504] = "", [2502] = "", [2521] = "", [2522] = "", [2511] = "", [2513] = "", [2503] = "" },
	[2513] = { [2521] = "", [2503] = "", [2523] = "", [2514] = "", [2522] = "", [2504] = "", [2505] = "", [2512] = "" },
	[2514] = { [2522] = "", [2506] = "", [2524] = "", [2515] = "", [2523] = "", [2504] = "", [2513] = "", [2505] = "" },
	[2515] = { [2523] = "", [2507] = "", [2524] = "", [2516] = "", [2506] = "", [2525] = "", [2505] = "", [2514] = "" },
	[2516] = { [2526] = "", [2507] = "", [2524] = "", [2515] = "", [2506] = "", [2525] = "", [2517] = "", [2508] = "" },
	[2517] = { [2525] = "", [2527] = "", [2518] = "", [2509] = "", [2516] = "", [2526] = "", [2507] = "", [2508] = "" },
	[2518] = { [2528] = "", [2510] = "", [2527] = "", [2509] = "", [2517] = "", [2526] = "", [2519] = "", [2508] = "" },
	[2519] = { [2510] = "", [2509] = "", [2527] = "", [2528] = "", [2518] = "" },
	[2520] = { [2530] = "", [2529] = "", [2521] = "", [2511] = "", [2512] = "" },
	[2521] = { [2529] = "", [2530] = "", [2520] = "", [2531] = "", [2522] = "", [2511] = "", [2513] = "", [2512] = "" },
	[2522] = { [2530] = "", [2514] = "", [2531] = "", [2532] = "", [2523] = "", [2521] = "", [2513] = "", [2512] = "" },
	[2523] = { [2531] = "", [2515] = "", [2524] = "", [2532] = "", [2522] = "", [2533] = "", [2513] = "", [2514] = "" },
	[2524] = { [2532] = "", [2516] = "", [2523] = "", [2515] = "", [2533] = "", [2525] = "", [2534] = "", [2514] = "" },
	[2525] = { [2533] = "", [2517] = "", [2524] = "", [2515] = "", [2516] = "", [2526] = "", [2534] = "", [2535] = "" },
	[2526] = { [2517] = "", [2518] = "", [2527] = "", [2536] = "", [2516] = "", [2525] = "", [2534] = "", [2535] = "" },
	[2527] = { [2526] = "", [2537] = "", [2518] = "", [2519] = "", [2517] = "", [2536] = "", [2528] = "", [2535] = "" },
	[2528] = { [2527] = "", [2518] = "", [2519] = "", [2537] = "", [2536] = "", [3297] = "Jump1", [3265] = "Jump1" },
	[2529] = { [2520] = "", [2539] = "", [2521] = "", [2530] = "", [2538] = "" },
	[2530] = { [2520] = "", [2522] = "", [2539] = "", [2540] = "", [2529] = "", [2521] = "", [2531] = "", [2538] = "" },
	[2531] = { [2539] = "", [2523] = "", [2540] = "", [2532] = "", [2522] = "", [2521] = "", [2541] = "", [2530] = "" },
	[2532] = { [2542] = "", [2540] = "", [2531] = "", [2524] = "", [2522] = "", [2533] = "", [2523] = "", [2541] = "" },
	[2533] = { [2542] = "", [2541] = "", [2524] = "", [2532] = "", [2523] = "", [2543] = "", [2534] = "", [2525] = "" },
	[2534] = { [2542] = "", [2526] = "", [2524] = "", [2525] = "", [2533] = "", [2543] = "", [2544] = "", [2535] = "" },
	[2535] = { [2543] = "", [2536] = "", [2527] = "", [2545] = "", [2544] = "", [2526] = "", [2534] = "", [2525] = "" },
	[2536] = { [2546] = "", [2528] = "", [2527] = "", [2545] = "", [2537] = "", [2526] = "", [2544] = "", [2535] = "" },
	[2537] = { [2528] = "", [2545] = "", [3297] = "Jump", [2536] = "", [2527] = "", [2546] = "" },
	[2538] = { [2539] = "", [2529] = "", [2530] = "", [2547] = "", [2548] = "" },
	[2539] = { [2547] = "", [2531] = "", [2530] = "", [2549] = "", [2548] = "", [2540] = "", [2529] = "", [2538] = "" },
	[2540] = { [2550] = "", [2532] = "", [2531] = "", [2549] = "", [2548] = "", [2541] = "", [2530] = "", [2539] = "" },
	[2541] = { [2542] = "", [2549] = "", [2531] = "", [2532] = "", [2533] = "", [2551] = "", [2550] = "", [2540] = "" },
	[2542] = { [2551] = "", [2550] = "", [2541] = "", [2532] = "", [2533] = "", [2543] = "", [2534] = "", [2552] = "" },
	[2543] = { [2542] = "", [2551] = "", [2552] = "", [2553] = "", [2533] = "", [2544] = "", [2534] = "", [2535] = "" },
	[2544] = { [2553] = "", [2552] = "", [2536] = "", [2545] = "", [2554] = "", [2543] = "", [2534] = "", [2535] = "" },
	[2545] = { [2553] = "", [2554] = "", [2546] = "", [2555] = "", [2537] = "", [2536] = "", [2544] = "", [2535] = "" },
	[2546] = { [151] = "", [152] = "", [2545] = "", [2537] = "", [2536] = "", [2554] = "", [2555] = "" },
	[2547] = { [2548] = "", [2539] = "", [2538] = "" },
	[2548] = { [2539] = "", [2549] = "", [2547] = "", [2540] = "", [2538] = "" },
	[2549] = { [2539] = "", [2548] = "", [2541] = "", [2550] = "", [2540] = "" },
	[2550] = { [2551] = "", [2541] = "", [2549] = "", [2542] = "", [2540] = "" },
	[2551] = {
		[2552] = "",
		[2977] = "Jump",
		[2550] = "",
		[153] = "",
		[148] = "",
		[2543] = "",
		[2542] = "",
		[2541] = "",
	},
	[2552] = { [2551] = "", [153] = "", [2542] = "", [148] = "", [149] = "", [2543] = "", [2544] = "", [2553] = "" },
	[2553] = { [2552] = "", [2545] = "", [2543] = "", [2544] = "", [149] = "", [153] = "", [148] = "", [2554] = "" },
	[2554] = { [2553] = "", [2545] = "", [149] = "", [2555] = "", [2544] = "", [2546] = "" },
	[2555] = { [152] = "", [2545] = "", [151] = "", [2554] = "", [157] = "", [2546] = "" },
	[2556] = { [2564] = "", [2557] = "", [3090] = "", [3082] = "", [2565] = "" },
	[2557] = { [2566] = "", [2556] = "", [2558] = "", [3082] = "", [3080] = "", [2564] = "", [2565] = "" },
	[2558] = { [2566] = "", [3082] = "", [2557] = "", [2567] = "", [3081] = "", [3080] = "", [2559] = "", [2565] = "" },
	[2559] = { [2566] = "", [3081] = "", [2558] = "", [2567] = "", [2568] = "", [3080] = "", [3007] = "", [2560] = "" },
	[2560] = { [2561] = "", [3080] = "", [2567] = "", [2569] = "", [3007] = "", [2559] = "", [2568] = "" },
	[2561] = { [3010] = "", [2568] = "", [2560] = "", [2570] = "", [2569] = "", [2562] = "" },
	[2562] = { [2561] = "", [3029] = "", [2563] = "", [2569] = "", [2570] = "", [2571] = "", [3010] = "" },
	[2563] = { [3010] = "", [3029] = "", [2562] = "", [2570] = "", [2571] = "" },
	[2564] = { [2573] = "", [2556] = "", [2572] = "", [3090] = "", [2557] = "", [2565] = "" },
	[2565] = { [2573] = "", [2556] = "", [2557] = "", [2572] = "", [2558] = "", [2574] = "", [2566] = "", [2564] = "" },
	[2566] = { [2573] = "", [2574] = "", [2558] = "", [2567] = "", [2557] = "", [2575] = "", [2559] = "", [2565] = "" },
	[2567] = { [2566] = "", [2574] = "", [2558] = "", [2560] = "", [2568] = "", [2576] = "", [2559] = "", [2575] = "" },
	[2568] = { [2576] = "", [2561] = "", [2575] = "", [2567] = "", [2560] = "", [2577] = "", [2559] = "", [2569] = "" },
	[2569] = { [2561] = "", [2576] = "", [2562] = "", [2570] = "", [2560] = "", [2577] = "", [2578] = "", [2568] = "" },
	[2570] = { [2561] = "", [2571] = "", [2563] = "", [2579] = "", [2569] = "", [2577] = "", [2578] = "", [2562] = "" },
	[2571] = { [2563] = "", [2562] = "", [2570] = "", [2579] = "", [2578] = "" },
	[2572] = { [2573] = "", [2581] = "", [2580] = "", [3090] = "", [3091] = "", [2564] = "", [2565] = "" },
	[2573] = { [2564] = "", [2581] = "", [2572] = "", [2580] = "", [2566] = "", [2582] = "", [2574] = "", [2565] = "" },
	[2574] = { [2573] = "", [2582] = "", [2575] = "", [2567] = "", [2581] = "", [2583] = "", [2566] = "", [2565] = "" },
	[2575] = { [2566] = "", [2583] = "", [2582] = "", [2567] = "", [2568] = "", [2574] = "", [2576] = "", [2584] = "" },
	[2576] = { [2569] = "", [2583] = "", [2575] = "", [2567] = "", [2568] = "", [2577] = "", [2585] = "", [2584] = "" },
	[2577] = { [2576] = "", [2585] = "", [2569] = "", [2586] = "", [2568] = "", [2570] = "", [2578] = "", [2584] = "" },
	[2578] = { [2585] = "", [2571] = "", [2587] = "", [2579] = "", [2569] = "", [2577] = "", [2586] = "", [2570] = "" },
	[2579] = { [2587] = "", [2586] = "", [2570] = "", [2578] = "", [2571] = "" },
	[2580] = { [2573] = "", [2581] = "", [2572] = "", [2588] = "", [3092] = "", [3091] = "", [2589] = "" },
	[2581] = { [2573] = "", [2582] = "", [2580] = "", [2588] = "", [2574] = "", [2590] = "", [2589] = "", [2572] = "" },
	[2582] = { [2573] = "", [2581] = "", [2575] = "", [2589] = "", [2591] = "", [2590] = "", [2583] = "", [2574] = "" },
	[2583] = { [2592] = "", [2582] = "", [2575] = "", [2574] = "", [2576] = "", [2590] = "", [2591] = "", [2584] = "" },
	[2584] = { [2592] = "", [2583] = "", [2575] = "", [2591] = "", [2585] = "", [2577] = "", [2593] = "", [2576] = "" },
	[2585] = { [2576] = "", [2592] = "", [2578] = "", [2594] = "", [2593] = "", [2577] = "", [2586] = "", [2584] = "" },
	[2586] = { [2593] = "", [2595] = "", [2587] = "", [2579] = "", [2594] = "", [2577] = "", [2578] = "", [2585] = "" },
	[2587] = { [2595] = "", [2594] = "", [2586] = "", [2578] = "", [2579] = "" },
	[2588] = { [2581] = "", [2589] = "", [3092] = "", [2597] = "", [3091] = "", [2596] = "", [2580] = "" },
	[2589] = { [2596] = "", [2581] = "", [2580] = "", [2588] = "", [2597] = "", [2590] = "", [2582] = "", [2598] = "" },
	[2590] = { [2591] = "", [2582] = "", [2589] = "", [2583] = "", [2597] = "", [2599] = "", [2598] = "", [2581] = "" },
	[2591] = { [2592] = "", [2583] = "", [2598] = "", [2582] = "", [2600] = "", [2590] = "", [2599] = "", [2584] = "" },
	[2592] = { [2600] = "", [2591] = "", [2585] = "", [2601] = "", [2593] = "", [2599] = "", [2583] = "", [2584] = "" },
	[2593] = { [2592] = "", [2600] = "", [2602] = "", [2601] = "", [2585] = "", [2594] = "", [2586] = "", [2584] = "" },
	[2594] = { [2585] = "", [2595] = "", [2602] = "", [2587] = "", [2593] = "", [2603] = "", [2586] = "", [2601] = "" },
	[2595] = { [2587] = "", [2603] = "", [2602] = "", [2586] = "", [2594] = "" },
	[2596] = { [2604] = "", [2589] = "", [2588] = "", [2597] = "", [3092] = "", [2605] = "" },
	[2597] = { [2604] = "", [2598] = "", [2589] = "", [2588] = "", [2596] = "", [2590] = "", [2606] = "", [2605] = "" },
	[2598] = { [2605] = "", [2591] = "", [2606] = "", [2589] = "", [2597] = "", [2590] = "", [2599] = "", [2607] = "" },
	[2599] = { [2592] = "", [2598] = "", [2606] = "", [2608] = "", [2600] = "", [2590] = "", [2591] = "", [2607] = "" },
	[2600] = { [2592] = "", [2591] = "", [2607] = "", [2609] = "", [2593] = "", [2599] = "", [2601] = "", [2608] = "" },
	[2601] = { [2592] = "", [2600] = "", [2602] = "", [2609] = "", [2593] = "", [2594] = "", [2610] = "", [2608] = "" },
	[2602] = { [2611] = "", [2610] = "", [2609] = "", [2595] = "", [2593] = "", [2603] = "", [2594] = "", [2601] = "" },
	[2603] = { [2611] = "", [2595] = "", [2602] = "", [2594] = "", [2610] = "" },
	[2604] = { [3093] = "", [2597] = "", [2596] = "", [2613] = "", [2612] = "", [2605] = "" },
	[2605] = { [2604] = "", [2598] = "", [2606] = "", [2597] = "", [2596] = "", [2614] = "", [2612] = "", [2613] = "" },
	[2606] = { [2613] = "", [2598] = "", [2599] = "", [2615] = "", [2597] = "", [2614] = "", [2607] = "", [2605] = "" },
	[2607] = { [2614] = "", [2598] = "", [2606] = "", [2600] = "", [2615] = "", [2599] = "", [2616] = "", [2608] = "" },
	[2608] = { [2609] = "", [2600] = "", [2615] = "", [2601] = "", [2617] = "", [2599] = "", [2616] = "", [2607] = "" },
	[2609] = { [2608] = "", [2600] = "", [2618] = "", [2602] = "", [2610] = "", [2617] = "", [2616] = "", [2601] = "" },
	[2610] = { [2609] = "", [2617] = "", [2602] = "", [2603] = "", [2619] = "", [2611] = "", [2618] = "", [2601] = "" },
	[2611] = { [2610] = "", [2602] = "", [2619] = "", [2618] = "", [2603] = "" },
	[2612] = { [2604] = "", [3094] = "", [2605] = "", [3093] = "", [2613] = "" },
	[2613] = { [2604] = "", [2606] = "", [2614] = "", [2612] = "", [2605] = "" },
	[2614] = { [2615] = "", [2606] = "", [2607] = "", [2613] = "", [2605] = "" },
	[2615] = { [2606] = "", [2608] = "", [2614] = "", [2616] = "", [2607] = "" },
	[2616] = { [2609] = "", [2615] = "", [2617] = "", [2608] = "", [2607] = "" },
	[2617] = { [2609] = "", [2610] = "", [2618] = "", [2616] = "", [2608] = "" },
	[2618] = { [2609] = "", [2610] = "", [2619] = "", [2611] = "", [2617] = "" },
	[2619] = { [2611] = "", [2610] = "", [2618] = "" },
	[2620] = { [2636] = "", [2635] = "", [2621] = "" },
	[2621] = { [2622] = "", [2636] = "", [2637] = "", [2635] = "", [2620] = "" },
	[2622] = { [2638] = "", [2621] = "", [2636] = "", [2623] = "", [2637] = "" },
	[2623] = { [2638] = "", [2639] = "", [2624] = "", [2622] = "", [2637] = "" },
	[2624] = { [2638] = "", [2625] = "", [2623] = "", [2639] = "", [2640] = "" },
	[2625] = { [2626] = "", [2639] = "", [2640] = "", [2624] = "", [2641] = "" },
	[2626] = { [2625] = "", [2627] = "", [2640] = "", [2642] = "", [2641] = "" },
	[2627] = { [2626] = "", [2642] = "", [2628] = "", [2643] = "", [2641] = "" },
	[2628] = { [2629] = "", [2644] = "", [2643] = "", [2642] = "", [2627] = "" },
	[2629] = { [2645] = "", [2630] = "", [2644] = "", [2628] = "", [2643] = "" },
	[2630] = { [2645] = "", [2629] = "", [2644] = "", [2646] = "", [2631] = "" },
	[2631] = { [2645] = "", [2630] = "", [2647] = "", [2632] = "", [2646] = "" },
	[2632] = { [2648] = "", [2646] = "", [2647] = "", [2633] = "", [2631] = "" },
	[2633] = { [2649] = "", [2648] = "", [2632] = "", [2647] = "" },
	[2635] = { [2650] = "", [2636] = "", [2621] = "", [2651] = "", [2620] = "" },
	[2636] = { [2652] = "", [2622] = "", [2650] = "", [2621] = "", [2637] = "", [2651] = "", [2635] = "", [2620] = "" },
	[2637] = { [2652] = "", [2622] = "", [2636] = "", [2621] = "", [2623] = "", [2653] = "", [2638] = "", [2651] = "" },
	[2638] = { [2652] = "", [2622] = "", [2624] = "", [2623] = "", [2639] = "", [2653] = "", [2654] = "", [2637] = "" },
	[2639] = { [2653] = "", [2638] = "", [2625] = "", [2623] = "", [2655] = "", [2654] = "", [2640] = "", [2624] = "" },
	[2640] = { [2656] = "", [2655] = "", [2625] = "", [2626] = "", [2639] = "", [2654] = "", [2624] = "", [2641] = "" },
	[2641] = { [2655] = "", [2626] = "", [2625] = "", [2627] = "", [2656] = "", [2640] = "", [2657] = "", [2642] = "" },
	[2642] = { [2656] = "", [2657] = "", [2628] = "", [2658] = "", [2627] = "", [2643] = "", [2626] = "", [2641] = "" },
	[2643] = { [2629] = "", [2657] = "", [2642] = "", [2659] = "", [2627] = "", [2658] = "", [2644] = "", [2628] = "" },
	[2644] = { [2658] = "", [2645] = "", [2629] = "", [2630] = "", [2660] = "", [2643] = "", [2659] = "", [2628] = "" },
	[2645] = { [2659] = "", [2631] = "", [2629] = "", [2630] = "", [2660] = "", [2661] = "", [2644] = "", [2646] = "" },
	[2646] = { [2662] = "", [2645] = "", [2630] = "", [2647] = "", [2660] = "", [2661] = "", [2632] = "", [2631] = "" },
	[2647] = { [2661] = "", [2662] = "", [2633] = "", [2648] = "", [2646] = "", [2663] = "", [2632] = "", [2631] = "" },
	[2648] = { [2664] = "", [2662] = "", [2649] = "", [2647] = "", [2663] = "", [2633] = "", [2632] = "" },
	[2649] = { [2807] = "", [2664] = "", [2648] = "", [2663] = "", [2633] = "", [2806] = "" },
	[2650] = { [2666] = "", [2665] = "", [2636] = "", [2635] = "", [2651] = "" },
	[2651] = { [2652] = "", [2650] = "", [2666] = "", [2636] = "", [2665] = "", [2667] = "", [2635] = "", [2637] = "" },
	[2652] = { [2666] = "", [2667] = "", [2638] = "", [2636] = "", [2668] = "", [2653] = "", [2651] = "", [2637] = "" },
	[2653] = { [2652] = "", [2668] = "", [2667] = "", [2669] = "", [2639] = "", [2654] = "", [2638] = "", [2637] = "" },
	[2654] = { [2668] = "", [2669] = "", [2640] = "", [2638] = "", [2639] = "", [2653] = "", [2655] = "", [2670] = "" },
	[2655] = { [2641] = "", [2669] = "", [2656] = "", [2671] = "", [2639] = "", [2654] = "", [2640] = "", [2670] = "" },
	[2656] = { [2670] = "", [2655] = "", [2642] = "", [2671] = "", [2672] = "", [2640] = "", [2657] = "", [2641] = "" },
	[2657] = { [2673] = "", [2643] = "", [2642] = "", [2671] = "", [2656] = "", [2658] = "", [2672] = "", [2641] = "" },
	[2658] = { [2673] = "", [2657] = "", [2642] = "", [2674] = "", [2644] = "", [2643] = "", [2659] = "", [2672] = "" },
	[2659] = { [2673] = "", [2645] = "", [2643] = "", [2674] = "", [2644] = "", [2658] = "", [2660] = "", [2675] = "" },
	[2660] = { [2674] = "", [2645] = "", [2659] = "", [2676] = "", [2644] = "", [2661] = "", [2646] = "", [2675] = "" },
	[2661] = { [2675] = "", [2645] = "", [2677] = "", [2676] = "", [2660] = "", [2647] = "", [2662] = "", [2646] = "" },
	[2662] = { [2676] = "", [2648] = "", [2677] = "", [2647] = "", [2678] = "", [2661] = "", [2663] = "", [2646] = "" },
	[2663] = { [2677] = "", [2662] = "", [2649] = "", [2647] = "", [2679] = "", [2664] = "", [2648] = "", [2678] = "" },
	[2664] = { [2808] = "", [2806] = "", [2649] = "", [2648] = "", [2679] = "", [2663] = "", [2807] = "", [2678] = "" },
	[2665] = { [2650] = "", [2666] = "", [2681] = "", [2651] = "", [2680] = "" },
	[2666] = { [2652] = "", [2650] = "", [2680] = "", [2665] = "", [2681] = "", [2667] = "", [2682] = "", [2651] = "" },
	[2667] = { [2652] = "", [2668] = "", [2683] = "", [2666] = "", [2681] = "", [2653] = "", [2682] = "", [2651] = "" },
	[2668] = { [2652] = "", [2667] = "", [2684] = "", [2683] = "", [2654] = "", [2653] = "", [2682] = "", [2669] = "" },
	[2669] = { [2655] = "", [2668] = "", [2684] = "", [2683] = "", [2685] = "", [2654] = "", [2653] = "", [2670] = "" },
	[2670] = { [2686] = "", [2655] = "", [2684] = "", [2671] = "", [2656] = "", [2654] = "", [2685] = "", [2669] = "" },
	[2671] = { [2685] = "", [2686] = "", [2657] = "", [2687] = "", [2656] = "", [2672] = "", [2655] = "", [2670] = "" },
	[2672] = { [2688] = "", [2657] = "", [2686] = "", [2671] = "", [2656] = "", [2673] = "", [2658] = "", [2687] = "" },
	[2673] = { [2688] = "", [2657] = "", [2659] = "", [2674] = "", [2687] = "", [2658] = "", [2689] = "", [2672] = "" },
	[2674] = { [2688] = "", [2658] = "", [2659] = "", [2690] = "", [2660] = "", [2673] = "", [2689] = "", [2675] = "" },
	[2675] = { [2689] = "", [2691] = "", [2659] = "", [2674] = "", [2660] = "", [2661] = "", [2676] = "", [2690] = "" },
	[2676] = { [2690] = "", [2662] = "", [2691] = "", [2692] = "", [2660] = "", [2661] = "", [2677] = "", [2675] = "" },
	[2677] = { [2663] = "", [2662] = "", [2691] = "", [2676] = "", [2693] = "", [2661] = "", [2692] = "", [2678] = "" },
	[2678] = { [2692] = "", [2662] = "", [2677] = "", [2664] = "", [2679] = "", [2663] = "", [2694] = "", [2693] = "" },
	[2679] = { [2808] = "", [2694] = "", [2664] = "", [2693] = "", [2663] = "", [2807] = "", [2678] = "" },
	[2680] = { [2695] = "", [2696] = "", [2666] = "", [2665] = "", [2681] = "" },
	[2681] = { [2697] = "", [2667] = "", [2696] = "", [2666] = "", [2665] = "", [2695] = "", [2682] = "", [2680] = "" },
	[2682] = { [2697] = "", [2667] = "", [2696] = "", [2666] = "", [2681] = "", [2668] = "", [2698] = "", [2683] = "" },
	[2683] = { [2699] = "", [2668] = "", [2684] = "", [2697] = "", [2669] = "", [2698] = "", [2682] = "", [2667] = "" },
	[2684] = { [2699] = "", [2669] = "", [2698] = "", [2683] = "", [2668] = "", [2685] = "", [2700] = "", [2670] = "" },
	[2685] = { [2699] = "", [2669] = "", [2684] = "", [2671] = "", [2701] = "", [2686] = "", [2700] = "", [2670] = "" },
	[2686] = { [2701] = "", [2685] = "", [2672] = "", [2671] = "", [2687] = "", [2702] = "", [2700] = "", [2670] = "" },
	[2687] = { [2688] = "", [2686] = "", [2703] = "", [2671] = "", [2701] = "", [2702] = "", [2673] = "", [2672] = "" },
	[2688] = { [2702] = "", [2704] = "", [2703] = "", [2674] = "", [2689] = "", [2673] = "", [2687] = "", [2672] = "" },
	[2689] = { [2688] = "", [2675] = "", [2703] = "", [2674] = "", [2673] = "", [2704] = "", [2705] = "", [2690] = "" },
	[2690] = { [2706] = "", [2704] = "", [2691] = "", [2674] = "", [2676] = "", [2689] = "", [2705] = "", [2675] = "" },
	[2691] = { [2706] = "", [2690] = "", [2677] = "", [2676] = "", [2707] = "", [2692] = "", [2705] = "", [2675] = "" },
	[2692] = { [2706] = "", [2678] = "", [2677] = "", [2676] = "", [2708] = "", [2691] = "", [2707] = "", [2693] = "" },
	[2693] = { [2707] = "", [2694] = "", [2677] = "", [2709] = "", [2679] = "", [2692] = "", [2708] = "", [2678] = "" },
	[2694] = { [2708] = "", [2709] = "", [2679] = "", [2693] = "", [2678] = "" },
	[2695] = { [2696] = "", [2711] = "", [2681] = "", [2710] = "", [2680] = "" },
	[2696] = { [2695] = "", [2712] = "", [2710] = "", [2711] = "", [2681] = "", [2697] = "", [2682] = "", [2680] = "" },
	[2697] = { [2711] = "", [2712] = "", [2696] = "", [2683] = "", [2681] = "", [2713] = "", [2682] = "", [2698] = "" },
	[2698] = { [2697] = "", [2712] = "", [2684] = "", [2683] = "", [2713] = "", [2714] = "", [2682] = "", [2699] = "" },
	[2699] = { [2714] = "", [2685] = "", [2684] = "", [2683] = "", [2713] = "", [2700] = "", [2698] = "", [2715] = "" },
	[2700] = { [2699] = "", [2685] = "", [2684] = "", [2714] = "", [2686] = "", [2716] = "", [2701] = "", [2715] = "" },
	[2701] = { [2715] = "", [2686] = "", [2685] = "", [2717] = "", [2702] = "", [2716] = "", [2700] = "", [2687] = "" },
	[2702] = { [2688] = "", [2686] = "", [2703] = "", [2716] = "", [2701] = "", [2718] = "", [2717] = "", [2687] = "" },
	[2703] = { [2688] = "", [2717] = "", [2689] = "", [2702] = "", [2704] = "", [2718] = "", [2719] = "", [2687] = "" },
	[2704] = { [2688] = "", [2718] = "", [2703] = "", [2705] = "", [2720] = "", [2689] = "", [2719] = "", [2690] = "" },
	[2705] = { [2706] = "", [2719] = "", [2691] = "", [2689] = "", [2720] = "", [2704] = "", [2721] = "", [2690] = "" },
	[2706] = { [2720] = "", [2721] = "", [2691] = "", [2707] = "", [2722] = "", [2692] = "", [2705] = "", [2690] = "" },
	[2707] = { [2706] = "", [2723] = "", [2691] = "", [2708] = "", [2722] = "", [2692] = "", [2721] = "", [2693] = "" },
	[2708] = { [2723] = "", [2724] = "", [2694] = "", [2707] = "", [2722] = "", [2692] = "", [2709] = "", [2693] = "" },
	[2709] = { [2724] = "", [2708] = "", [2723] = "", [2694] = "", [2693] = "" },
	[2710] = { [2695] = "", [2696] = "", [2711] = "" },
	[2711] = { [2695] = "", [2712] = "", [2696] = "", [2710] = "", [2697] = "" },
	[2712] = { [2697] = "", [2696] = "", [2711] = "", [2713] = "", [2698] = "" },
	[2713] = { [2714] = "", [2712] = "", [2699] = "", [2698] = "", [2697] = "" },
	[2714] = { [2699] = "", [2700] = "", [2713] = "", [2698] = "", [2715] = "" },
	[2715] = { [2714] = "", [2701] = "", [2716] = "", [2700] = "", [2699] = "" },
	[2716] = { [1208] = "", [2701] = "", [1209] = "", [2717] = "", [2702] = "", [2700] = "", [2715] = "" },
	[2717] = { [1209] = "", [2701] = "", [2703] = "", [1210] = "", [2718] = "", [2702] = "", [1208] = "", [2716] = "" },
	[2718] = { [1209] = "", [2703] = "", [1210] = "", [2704] = "", [2702] = "", [2717] = "", [2719] = "" },
	[2719] = { [2703] = "", [2720] = "", [2718] = "", [2705] = "", [2704] = "" },
	[2720] = { [2706] = "", [2721] = "", [2704] = "", [2719] = "", [2705] = "" },
	[2721] = { [2706] = "", [2707] = "", [2720] = "", [2705] = "", [2722] = "" },
	[2722] = { [2723] = "", [2708] = "", [2707] = "", [2721] = "", [2706] = "" },
	[2723] = { [2724] = "", [2708] = "", [2707] = "", [2722] = "", [2709] = "" },
	[2724] = { [2708] = "", [2709] = "", [2723] = "" },
	[2725] = { [2840] = "", [2804] = "", [2843] = "" },
	[2726] = { [3076] = "", [3078] = "", [3077] = "", [3079] = "" },
	[2727] = { [255] = "", [264] = "", [263] = "", [256] = "" },
	[2728] = { [207] = "", [199] = "", [318] = "Jump" },
	[2729] = { [2333] = "", [2730] = "Jump", [2319] = "", [2326] = "" },
	[2730] = { [2736] = "", [2731] = "", [2321] = "", [2734] = "", [2739] = "", [2738] = "", [2729] = "" },
	[2731] = { [2738] = "", [2321] = "", [2794] = "", [2739] = "", [2793] = "", [2730] = "" },
	[2732] = { [2733] = "" },
	[2733] = { [2734] = "", [2735] = "", [2732] = "" },
	[2734] = { [2733] = "", [2739] = "", [2730] = "", [2735] = "", [2729] = "" },
	[2735] = { [2734] = "", [2736] = "", [2729] = "", [2733] = "" },
	[2736] = { [2739] = "", [2730] = "", [2737] = "", [2735] = "" },
	[2737] = { [2738] = "", [2739] = "", [2736] = "" },
	[2738] = { [2737] = "", [2744] = "", [2730] = "", [2739] = "", [2731] = "" },
	[2739] = { [2736] = "", [2737] = "", [2734] = "", [2730] = "", [2731] = "", [2738] = "" },
	[2740] = { [2734] = "", [2732] = "", [2735] = "" },
	[2741] = { [2736] = "", [2742] = "", [2740] = "", [2735] = "" },
	[2742] = { [2736] = "", [2741] = "", [2735] = "" },
	[2743] = { [2746] = "", [2744] = "", [2737] = "", [2745] = "" },
	[2744] = { [2738] = "", [2743] = "", [2745] = "", [2746] = "" },
	[2745] = { "", [2743] = "", [2737] = "", [15] = "", [8] = "", [2744] = "", [2746] = "", [2768] = "" },
	[2746] = { [2743] = "", [2767] = "", [2746] = "", [2744] = "", [2745] = "", [2768] = "" },
	[2747] = { [2748] = "", [2752] = "" },
	[2748] = { [2752] = "", [2747] = "", [2749] = "", [2751] = "" },
	[2749] = { [2748] = "", [2751] = "" },
	[2750] = { [2755] = "", [2754] = "", [2751] = "" },
	[2751] = { [2748] = "", [2753] = "", [2754] = "", [2750] = "", [2749] = "", [2755] = "", [2752] = "" },
	[2752] = { [2748] = "", [2753] = "", [2754] = "", [2747] = "", [2751] = "" },
	[2753] = { [2770] = "", [2754] = "", [2752] = "", [2769] = "", [2751] = "" },
	[2754] = { [2753] = "", [2752] = "", [2750] = "", [2755] = "", [2751] = "" },
	[2755] = { [2766] = "", [2750] = "", [2754] = "", [2751] = "" },
	[2756] = { [2757] = "", [2759] = "" },
	[2757] = { [2758] = "", [2756] = "" },
	[2758] = { [2757] = "", [2759] = "", [2760] = "", [2761] = "" },
	[2759] = { [2761] = "", [2760] = "", [2758] = "", [2756] = "" },
	[2760] = { [2767] = "", [2759] = "", [2758] = "", [2761] = "" },
	[2761] = { [2758] = "", [2767] = "", [2759] = "", [2760] = "", [2762] = "" },
	[2762] = { [2761] = "", [2767] = "", [2763] = "", [22] = "", [2768] = "" },
	[2763] = { [2764] = "", [23] = "", [2762] = "", [38] = "", [22] = "", [31] = "", [2766] = "" },
	[2764] = { [2790] = "", [38] = "", [2765] = "", [2763] = "", [2791] = "" },
	[2765] = { [2764] = "", [40] = "", [2790] = "", [38] = "", [39] = "", [2783] = "", [2791] = "" },
	[2766] = { [2764] = "", [2763] = "", [38] = "", [2762] = "", [2755] = "" },
	[2767] = { [2761] = "", [2746] = "", [2760] = "", [2762] = "", [2768] = "" },
	[2768] = { [8] = "", [22] = "", [15] = "", [2746] = "", [2767] = "", [2762] = "", [2745] = "" },
	[2769] = { [2783] = "", [2770] = "" },
	[2770] = { [2771] = "", [2769] = "", [2785] = "" },
	[2771] = { [2772] = "", [2770] = "", [2785] = "" },
	[2772] = { [2771] = "", [2773] = "" },
	[2773] = { [2772] = "", [2774] = "" },
	[2774] = { [2773] = "", [2775] = "" },
	[2775] = { [2774] = "", [2776] = "" },
	[2776] = { [6] = "", [2777] = "", [4] = "", [5] = "", [2775] = "" },
	[2777] = { [2776] = "", [2778] = "Jump1", [6] = "", [5] = "", [4] = "" },
	[2778] = { [2] = "", [3] = "", [4] = "", [5] = "", [2782] = "", [2779] = "", [2777] = "" },
	[2779] = { [2782] = "", [2781] = "", [2778] = "", [2780] = "" },
	[2780] = { [2781] = "", [2737] = "", [2744] = "", [2782] = "", [2779] = "" },
	[2781] = { [2779] = "Jump", [2744] = "" },
	[2782] = { [10] = "", [9] = "", [2778] = "", [2780] = "", [8] = "", [11] = "", [2779] = "" },
	[2783] = { [2784] = "", [2789] = "", [2769] = "", [2765] = "", [2791] = "" },
	[2784] = { [2783] = "", [2791] = "", [2789] = "", [2785] = "" },
	[2785] = { [2771] = "", [2784] = "", [2786] = "", [2770] = "" },
	[2786] = { [2789] = "", [2787] = "", [2785] = "" },
	[2787] = { [41] = "", [42] = "", [2786] = "", [2788] = "" },
	[2788] = { [42] = "", [2787] = "", [2790] = "", [2789] = "", [41] = "", [40] = "" },
	[2789] = { [2783] = "", [2784] = "", [2790] = "", [2788] = "", [2786] = "" },
	[2790] = {
		[2764] = "",
		[40] = "",
		[2789] = "",
		[38] = "",
		[39] = "",
		[2791] = "",
		[2788] = "",
		[2765] = "",
		[41] = "",
	},
	[2791] = { [2764] = "", [2784] = "", [2790] = "", [38] = "", [2765] = "", [39] = "", [2783] = "" },
	[2792] = {},
	[2793] = { [2320] = "", [2333] = "", [2731] = "Jump", [2321] = "" },
	[2794] = { [2731] = "Jump", [2321] = "" },
	[2795] = { [2338] = "" },
	[2796] = { [2850] = "", [2360] = "", [2797] = "", [2855] = "", [3619] = "", [2856] = "", [2846] = "" },
	[2797] = { [2850] = "", [2798] = "", [2802] = "", [3619] = "", [2845] = "", [2796] = "" },
	[2798] = { [2797] = "", [2845] = "", [2799] = "", [2800] = "", [2844] = "", [3619] = "", [2801] = "", [2857] = "" },
	[2799] = { [2798] = "", [2800] = "", [2801] = "" },
	[2800] = { [2798] = "", [2799] = "", [2844] = "", [2801] = "" },
	[2801] = { [2798] = "", [2799] = "", [2845] = "", [2802] = "", [2800] = "", [2844] = "", [2843] = "" },
	[2802] = { [2845] = "", [2797] = "", [3619] = "", [2803] = "", [2843] = "", [2801] = "" },
	[2803] = { [2802] = "" },
	[2804] = {
		[2350] = "",
		[1997] = "",
		[2354] = "",
		[2853] = "",
		[1996] = "",
		[2351] = "",
		[2353] = "",
		[2852] = "",
		[2844] = "",
		[2842] = "",
		[2347] = "",
		[2725] = "",
	},
	[2805] = { [2352] = "", [2355] = "", [2349] = "", [2807] = "", [2806] = "" },
	[2806] = { [2807] = "", [2805] = "", [2649] = "", [2664] = "" },
	[2807] = { [2808] = "", [2805] = "", [2649] = "", [2664] = "", [2679] = "", [2355] = "", [2358] = "", [2806] = "" },
	[2808] = { [2355] = "", [2358] = "", [2664] = "", [2679] = "", [2203] = "", [2807] = "", [2204] = "" },
	[2809] = { [2810] = "", [2813] = "", [2812] = "", [2238] = "", [872] = "", [2245] = "" },
	[2810] = { [2811] = "", [2817] = "", [2813] = "", [871] = "", [870] = "", [2812] = "", [872] = "", [2809] = "" },
	[2811] = { [2810] = "", [2813] = "", [871] = "", [870] = "", [869] = "", [2817] = "" },
	[2812] = { [2815] = "", [2810] = "", [2813] = "", [2231] = "", [2814] = "", [2238] = "", [2224] = "", [2809] = "" },
	[2813] = { [2811] = "", [2810] = "", [2815] = "", [2812] = "", [2814] = "", [2809] = "" },
	[2814] = { [2815] = "", [2812] = "", [2813] = "", [2231] = "" },
	[2815] = { [2816] = "", [2814] = "", [2813] = "", [2812] = "" },
	[2816] = { [2815] = "", [2817] = "" },
	[2817] = { [2811] = "", [2810] = "", [2816] = "" },
	[2818] = { [2183] = "", [2821] = "", [2822] = "", [2191] = "", [2819] = "", [2361] = "", [2187] = "" },
	[2819] = { [2822] = "", [2183] = "", [2818] = "", [2823] = "", [2821] = "", [2820] = "", [2179] = "", [2187] = "" },
	[2820] = { [2822] = "", [2179] = "", [2823] = "", [1318] = "", [2819] = "", [1319] = "" },
	[2821] = { [2362] = "", [283] = "", [2818] = "", [2825] = "", [2824] = "", [2819] = "", [2822] = "" },
	[2822] = { [2824] = "", [2826] = "", [2821] = "", [2823] = "", [2825] = "", [2818] = "", [2819] = "", [2820] = "" },
	[2823] = { [1307] = "", [2822] = "", [2826] = "", [2825] = "", [1305] = "", [2819] = "", [2820] = "" },
	[2824] = { [2362] = "", [283] = "", [2821] = "", [2828] = "", [2825] = "", [2827] = "", [282] = "", [2822] = "" },
	[2825] = { [2824] = "", [2822] = "", [2821] = "", [2823] = "", [2829] = "", [2827] = "", [2828] = "", [2826] = "" },
	[2826] = { [1306] = "", [2822] = "", [2823] = "", [2829] = "", [2828] = "", [1305] = "", [2825] = "" },
	[2827] = { [2824] = "", [283] = "", [2831] = "", [2830] = "", [282] = "", [2828] = "", [2361] = "", [2825] = "" },
	[2828] = { [2825] = "", [2829] = "", [2830] = "", [2826] = "", [2832] = "", [2827] = "", [2831] = "", [2824] = "" },
	[2829] = { [2825] = "", [2826] = "", [2831] = "", [2832] = "", [2828] = "", [1305] = "", [1304] = "" },
	[2830] = { [283] = "", [281] = "", [2833] = "", [2834] = "", [2828] = "", [2831] = "", [2827] = "" },
	[2831] = { [2834] = "", [2829] = "", [2835] = "", [2833] = "", [2832] = "", [2828] = "", [2827] = "", [2830] = "" },
	[2832] = { [2829] = "", [2835] = "", [1303] = "", [2834] = "", [2828] = "", [2831] = "", [1304] = "" },
	[2833] = { [2837] = "", [281] = "", [2836] = "", [2834] = "", [2830] = "", [2831] = "", [280] = "" },
	[2834] = { [2837] = "", [2839] = "", [2835] = "", [2836] = "", [2832] = "", [2830] = "", [2831] = "", [2833] = "" },
	[2835] = { [2837] = "", [2838] = "", [2834] = "", [2831] = "", [2832] = "" },
	[2836] = { [2468] = "", [2459] = "", [2834] = "", [2833] = "", [2837] = "" },
	[2837] = { [2468] = "", [2839] = "", [2835] = "", [2836] = "", [2834] = "", [2833] = "", [2450] = "", [2459] = "" },
	[2838] = { [2839] = "", [1302] = "", [2835] = "" },
	[2839] = { [2837] = "", [2838] = "", [2834] = "", [2450] = "", [2459] = "" },
	[2840] = { [2841] = "", [2842] = "", [2844] = "", [2843] = "", [2725] = "" },
	[2841] = { [2840] = "", [2842] = "", [3466] = "" },
	[2842] = {
		[2804] = "",
		[1997] = "",
		[2844] = "",
		[1995] = "",
		[2840] = "",
		[2841] = "",
		[3466] = "",
		[2843] = "",
		[2845] = "",
	},
	[2843] = { [2840] = "", [2845] = "", [2842] = "", [2844] = "", [2802] = "", [2801] = "", [2725] = "" },
	[2844] = { [2840] = "", [2800] = "", [2842] = "", [2804] = "", [2853] = "", [2798] = "", [2843] = "", [2801] = "" },
	[2845] = { [2798] = "", [2842] = "", [3619] = "", [2797] = "", [2802] = "", [2843] = "", [2801] = "" },
	[2846] = { [2857] = "Jump", [2796] = "Jump", [2208] = "", [2215] = "" },
	[2847] = { [2849] = "", [2289] = "", [2282] = "", [2848] = "" },
	[2848] = { [2849] = "", [2280] = "", [2847] = "", [2273] = "", [2287] = "", [2274] = "" },
	[2849] = { [2280] = "", [2847] = "", [2848] = "", [2295] = "", [2287] = "", [2294] = "" },
	[2850] = { [2858] = "", [2796] = "", [2797] = "", [2360] = "" },
	[2851] = { [2858] = "", [2357] = "", [2354] = "" },
	[2852] = { [2804] = "", [2853] = "" },
	[2853] = { [2804] = "", [2844] = "", [2852] = "" },
	[2854] = { [288] = "", [2364] = "", [298] = "", [2363] = "", [293] = "", [2366] = "" },
	[2855] = { [2207] = "", [2796] = "", [2360] = "" },
	[2856] = { [2207] = "", [2208] = "", [2796] = "Jump" },
	[2857] = { [2798] = "", [2846] = "" },
	[2858] = { [2850] = "", [2360] = "", [2354] = "", [2851] = "", [2357] = "" },
	[2859] = { [922] = "", [921] = "", [2371] = "" },
	[2860] = { [654] = "", [653] = "", [2382] = "", [643] = "", [644] = "" },
	[2861] = { [2367] = "", [2374] = "", [2381] = "" },
	[2862] = { [751] = "", [761] = "", [760] = "", [752] = "" },
	[2863] = { [761] = "", [753] = "", [2873] = "", [754] = "", [2864] = "", [2872] = "", [2869] = "" },
	[2864] = { [761] = "", [2873] = "", [2872] = "", [2863] = "", [2869] = "", [763] = "" },
	[2865] = { [2866] = "", [2870] = "", [758] = "", [2871] = "" },
	[2866] = { [2867] = "", [2872] = "", [758] = "", [2871] = "", [757] = "", [2870] = "", [2865] = "" },
	[2867] = { [2866] = "", [2872] = "", [758] = "", [2871] = "", [2873] = "", [756] = "", [2868] = "", [757] = "" },
	[2868] = { [2867] = "", [2869] = "", [755] = "", [2873] = "", [756] = "", [2872] = "", [757] = "" },
	[2869] = { [2873] = "", [2868] = "", [755] = "", [754] = "", [2863] = "", [756] = "", [2864] = "" },
	[2870] = { [2866] = "", [2871] = "", [2865] = "" },
	[2871] = { [2866] = "", [2872] = "", [2867] = "", [2870] = "", [2865] = "" },
	[2872] = {
		[2866] = "",
		[2874] = "Jump1",
		[2868] = "",
		[2871] = "",
		[2873] = "",
		[2863] = "",
		[2864] = "",
		[2867] = "",
	},
	[2873] = { [2867] = "", [2869] = "", [2868] = "", [2878] = "Jump1", [2864] = "", [2863] = "", [2872] = "" },
	[2874] = { [2872] = "", [777] = "", [2873] = "", [2871] = "" },
	[2875] = { [2381] = "" },
	[2876] = { [2383] = "" },
	[2877] = { [2859] = "Reset" },
	[2878] = { [779] = "", [777] = "", [2873] = "" },
	[2879] = { [2880] = "", [361] = "", [2881] = "", [362] = "", [363] = "" },
	[2880] = { [360] = "", [361] = "", [2881] = "", [362] = "", [2879] = "" },
	[2881] = { [2880] = "", [365] = "", [366] = "", [364] = "", [2882] = "", [2879] = "" },
	[2882] = { [366] = "", [365] = "", [2881] = "" },
	[2883] = { [371] = "", [367] = "", [2884] = "" },
	[2884] = { [371] = "", [2885] = "", [375] = "", [2883] = "" },
	[2885] = { [379] = "", [375] = "", [373] = "", [2884] = "" },
	[2886] = { [384] = "", [2888] = "", [2887] = "" },
	[2887] = { [384] = "", [380] = "", [2886] = "" },
	[2888] = { [2889] = "", [382] = "", [381] = "", [2886] = "" },
	[2889] = { [2888] = "", [2890] = "" },
	[2890] = { [2889] = "", [2891] = "" },
	[2891] = { [2892] = "", [2890] = "", [2894] = "" },
	[2892] = { [2894] = "", [2896] = "", [2891] = "", [390] = "" },
	[2893] = { [2890] = "" },
	[2894] = { [2892] = "", [2896] = "", [2891] = "", [2890] = "", [2895] = "Jump1", [390] = "" },
	[2895] = { [390] = "", [393] = "", [396] = "", [2890] = "", [2894] = "" },
	[2896] = { [2892] = "", [390] = "", [2894] = "" },
	[2897] = { [360] = "", [356] = "", [355] = "" },
	[2898] = { [357] = "", [356] = "", [355] = "" },
	[2899] = { [357] = "", [356] = "", [358] = "" },
	[2900] = { [751] = "", [741] = "", [750] = "", [363] = "", [362] = "" },
	[2901] = { [357] = "", [356] = "", [355] = "" },
	[2902] = {
		[2405] = "",
		[2423] = "",
		[2432] = "",
		[1257] = "",
		[2396] = "",
		[2903] = "",
		[2414] = "",
		[1268] = "",
		[1279] = "",
	},
	[2903] = { [1246] = "", [162] = "", [2396] = "", [2902] = "", [161] = "", [1268] = "", [1257] = "", [2405] = "" },
	[2904] = { [165] = "", [166] = "", [169] = "", [197] = "" },
	[2905] = { [96] = "", [2906] = "", [95] = "", [171] = "", [100] = "" },
	[2906] = { [90] = "", [2905] = "", [169] = "", [2907] = "" },
	[2907] = {
		[360] = "",
		[345] = "",
		[350] = "",
		[340] = "",
		[2904] = "",
		[2906] = "",
		[2908] = "",
		[2909] = "",
		[167] = "",
		[355] = "",
	},
	[2908] = { [2916] = "", [2909] = "", [2911] = "", [2907] = "" },
	[2909] = { [360] = "", [345] = "", [2908] = "", [350] = "", [2910] = "", [355] = "", [2907] = "" },
	[2910] = { [360] = "", [355] = "", [2909] = "", [2916] = "", [350] = "" },
	[2911] = { [2912] = "", [2916] = "", [2917] = "", [2908] = "" },
	[2912] = { [2918] = "", [2913] = "", [2917] = "", [2911] = "" },
	[2913] = { [2912] = "", [2919] = "", [2917] = "", [2914] = "", [2918] = "" },
	[2914] = { [2919] = "", [2915] = "", [2918] = "", [2920] = "", [2913] = "" },
	[2915] = { [2919] = "", [2922] = "", [2920] = "", [1810] = "", [2921] = "", [2914] = "", [1815] = "" },
	[2916] = { [2908] = "", [2910] = "", [2917] = "", [2911] = "" },
	[2917] = { [2912] = "", [2911] = "", [2916] = "", [2918] = "", [2913] = "" },
	[2918] = { [2912] = "", [2919] = "", [2922] = "", [2917] = "", [2914] = "", [2913] = "" },
	[2919] = { [2922] = "", [2920] = "", [2913] = "", [2915] = "", [2914] = "", [2918] = "" },
	[2920] = { [1805] = "", [2919] = "", [2922] = "", [1815] = "", [1810] = "", [2921] = "", [2914] = "", [2915] = "" },
	[2921] = { [1805] = "", [1800] = "", [1810] = "", [2922] = "", [2920] = "", [2915] = "" },
	[2922] = { [2919] = "", [2923] = "", [2915] = "", [2921] = "", [2920] = "", [2918] = "" },
	[2923] = { [2919] = "", [2924] = "", [2917] = "", [2922] = "", [2918] = "" },
	[2924] = { [2918] = "", [2925] = "Jump", [2917] = "", [2923] = "" },
	[2925] = { [2912] = "", [2926] = "", [2908] = "", [2924] = "", [2911] = "", [2910] = "", [2917] = "", [2918] = "" },
	[2926] = { [2912] = "", [2927] = "", [2928] = "", [2911] = "", [2910] = "", [2908] = "", [2925] = "" },
	[2927] = { [2929] = "", [2926] = "", [2928] = "" },
	[2928] = { [360] = "", [2926] = "", [354] = "", [2916] = "", [2910] = "", [2927] = "" },
	[2929] = { [2938] = "", [2927] = "", [2930] = "", [2937] = "" },
	[2930] = { [2936] = "", [2929] = "", [2937] = "", [2938] = "", [2931] = "" },
	[2931] = { [2936] = "", [2932] = "", [2930] = "", [2937] = "", [2935] = "" },
	[2932] = { [2931] = "", [2933] = "", [2936] = "", [2934] = "", [2935] = "" },
	[2933] = { [2932] = "", [2934] = "", [2935] = "" },
	[2934] = { [2932] = "", [2933] = "", [2941] = "", [2942] = "", [2935] = "" },
	[2935] = { [2931] = "", [2932] = "", [2933] = "", [2942] = "", [2941] = "", [2940] = "", [2934] = "", [2936] = "" },
	[2936] = { [2931] = "", [2932] = "", [2930] = "", [2940] = "", [2941] = "", [2937] = "", [2939] = "", [2935] = "" },
	[2937] = { [2936] = "", [2930] = "", [2931] = "", [2929] = "", [2940] = "", [2938] = "", [2939] = "" },
	[2938] = { [2929] = "", [2937] = "", [2930] = "", [2939] = "" },
	[2939] = { [2936] = "", [2946] = "", [2945] = "", [2940] = "", [2938] = "", [2937] = "" },
	[2940] = { [2936] = "", [2944] = "", [2945] = "", [2946] = "", [2941] = "", [2937] = "", [2935] = "", [2939] = "" },
	[2941] = { [2936] = "", [2945] = "", [2942] = "", [2943] = "", [2944] = "", [2940] = "", [2934] = "", [2935] = "" },
	[2942] = { [2943] = "", [2941] = "", [2944] = "", [2934] = "", [2935] = "" },
	[2943] = { [2950] = "", [2942] = "", [2944] = "", [2945] = "", [2941] = "", [2951] = "" },
	[2944] = { [2950] = "", [2942] = "", [2949] = "", [2943] = "", [2941] = "", [2940] = "", [2945] = "", [2951] = "" },
	[2945] = {
		[2950] = "",
		[2943] = "",
		[2941] = "",
		[2949] = "",
		[2946] = "",
		[2944] = "",
		[2940] = "",
		[2948] = "",
		[2939] = "",
	},
	[2946] = { [2947] = "", [2948] = "", [2949] = "", [2945] = "", [2940] = "", [2939] = "" },
	[2947] = { [2955] = "", [2949] = "", [2948] = "", [2946] = "" },
	[2948] = { [2955] = "", [2947] = "", [2946] = "", [2954] = "", [2945] = "", [2949] = "" },
	[2949] = {
		[2950] = "",
		[2952] = "",
		[2945] = "",
		[2955] = "",
		[2953] = "",
		[2947] = "",
		[2946] = "",
		[2944] = "",
		[2954] = "",
		[2948] = "",
	},
	[2950] = { [2954] = "", [2953] = "", [2952] = "", [2949] = "", [2944] = "", [2945] = "", [2943] = "", [2951] = "" },
	[2951] = { [2950] = "", [2953] = "", [2943] = "", [2944] = "", [2952] = "" },
	[2952] = { [2950] = "", [2953] = "", [2949] = "", [2951] = "" },
	[2953] = { [2950] = "", [2952] = "", [2954] = "", [2949] = "", [2951] = "" },
	[2954] = { [2950] = "", [2953] = "", [2949] = "", [2955] = "", [2948] = "" },
	[2955] = { [2954] = "", [2948] = "", [2947] = "", [2949] = "" },
	[2956] = { [359] = "", [2957] = "", [360] = "" },
	[2957] = { [2958] = "", [2956] = "" },
	[2958] = { [2957] = "", [2959] = "Jump" },
	[2959] = { [2960] = "", [2958] = "", [2957] = "", [2961] = "" },
	[2960] = { [2963] = "", [2962] = "", [2959] = "", [2961] = "" },
	[2961] = { [2963] = "", [2960] = "", [2959] = "", [2962] = "" },
	[2962] = { [2963] = "", [2960] = "", [2961] = "" },
	[2963] = { [2961] = "", [2960] = "", [2962] = "" },
	[2964] = { [2963] = "", [2962] = "", [2965] = "", [2967] = "", [2966] = "" },
	[2965] = { [2963] = "", [2964] = "", [2967] = "", [2962] = "", [2966] = "" },
	[2966] = { [2965] = "", [2967] = "", [2964] = "" },
	[2967] = { [2965] = "", [2964] = "", [2966] = "" },
	[2968] = { [155] = "", [149] = "", [154] = "" },
	[2969] = { [2391] = "", [2970] = "", [2392] = "", [2976] = "", [2390] = "", [2975] = "" },
	[2970] = { [2976] = "", [2971] = "", [2969] = "", [2979] = "", [2978] = "", [2974] = "", [2975] = "" },
	[2971] = { [2970] = "", [2978] = "", [2974] = "", [2972] = "", [2977] = "", [2975] = "", [2973] = "" },
	[2972] = { [2551] = "", [2971] = "", [2550] = "", [2549] = "", [2977] = "", [2974] = "", [2973] = "" },
	[2973] = { [2971] = "", [2550] = "", [2549] = "", [2972] = "", [2974] = "" },
	[2974] = { [2976] = "", [2970] = "", [2972] = "", [2971] = "", [2973] = "" },
	[2975] = { [2976] = "", [2971] = "", [2970] = "", [2969] = "" },
	[2976] = { [2391] = "", [2970] = "", [2974] = "", [2390] = "", [2969] = "", [2975] = "" },
	[2977] = { [2551] = "", [2971] = "Jump", [148] = "", [2972] = "Jump", [153] = "", [2552] = "", [2978] = "" },
	[2978] = { [2971] = "Jump", [2980] = "", [2979] = "", [2977] = "", [2970] = "Jump" },
	[2979] = { [2980] = "", [2978] = "" },
	[2980] = { [158] = "", [2393] = "", [148] = "", [2392] = "", [153] = "", [2979] = "Jump", [2978] = "Jump" },
	[2981] = { [2904] = "Reset" },
	[2982] = { [49] = "" },
	[2983] = { [147] = "", [2987] = "", [146] = "" },
	[2984] = { [2986] = "", [2985] = "" },
	[2985] = { [2986] = "", [295] = "", [2984] = "", [300] = "" },
	[2986] = { [2984] = "", [2985] = "" },
	[2987] = { [147] = "", [2983] = "", [295] = "", [146] = "", [305] = "", [290] = "", [300] = "" },
	[2988] = { [2989] = "" },
	[2989] = { [2988] = "", [110] = "" },
	[2990] = { [3017] = "", [2991] = "", [1830] = "", [3016] = "" },
	[2991] = { [2990] = "", [2992] = "TunnelBearDrop" },
	[2992] = { [2993] = "DropWait" },
	[2993] = { [2994] = "" },
	[2994] = { [2993] = "" },
	[2995] = { [1781] = "" },
	[2996] = {
		[81] = "",
		[1785] = "",
		[75] = "",
		[80] = "",
		[1780] = "",
		[86] = "",
		[93] = "",
		[2997] = "",
		[69] = "",
		[1775] = "",
		[87] = "",
		[1790] = "",
		[1795] = "",
		[74] = "",
	},
	[2997] = {
		[81] = "",
		[1785] = "",
		[75] = "",
		[80] = "",
		[1770] = "",
		[1780] = "",
		[1775] = "",
		[74] = "",
		[69] = "",
		[68] = "",
		[87] = "",
		[2996] = "",
		[1790] = "",
		[63] = "",
	},
	[2998] = { [2999] = "", [1806] = "", [1723] = "", [1716] = "", [1801] = "", [1709] = "" },
	[2999] = { [1730] = "", [1806] = "", [3000] = "", [2998] = "", [1723] = "", [1716] = "", [1801] = "", [1811] = "" },
	[3000] = { [2999] = "", [1806] = "", [1816] = "", [1730] = "", [1723] = "", [1737] = "", [3001] = "", [1811] = "" },
	[3001] = { [3000] = "", [1816] = "", [1821] = "", [1737] = "", [1730] = "", [3002] = "", [1744] = "", [1811] = "" },
	[3002] = { [3003] = "", [1826] = "", [1821] = "", [1737] = "", [1816] = "", [1751] = "", [3001] = "", [1744] = "" },
	[3003] = { [1826] = "", [1821] = "", [1744] = "", [3004] = "", [3002] = "", [1751] = "", [1758] = "" },
	[3004] = { [1765] = "", [1826] = "", [3008] = "", [3005] = "", [3003] = "", [1751] = "", [1758] = "" },
	[3005] = { [1765] = "", [3009] = "", [3004] = "", [3006] = "", [3008] = "", [1758] = "" },
	[3006] = { [3009] = "", [3005] = "", [3007] = "", [3008] = "", [3010] = "" },
	[3007] = { [3009] = "", [2560] = "MultiJump", [3010] = "", [2559] = "MultiJump", [3006] = "" },
	[3008] = { [3009] = "", [3005] = "", [3036] = "", [3004] = "", [3011] = "", [1826] = "", [3006] = "" },
	[3009] = { [3010] = "", [3005] = "", [3037] = "", [3007] = "", [3008] = "", [3006] = "" },
	[3010] = { [3009] = "", [3029] = "", [3007] = "", [3027] = "", [3006] = "" },
	[3011] = { [3012] = "", [1826] = "", [1827] = "", [3008] = "" },
	[3012] = { [3011] = "", [3013] = "", [1827] = "", [1828] = "" },
	[3013] = { [3012] = "", [1829] = "", [3014] = "", [1828] = "" },
	[3014] = { [3013] = "", [1829] = "", [1830] = "", [3015] = "" },
	[3015] = { [3016] = "", [1830] = "", [3014] = "" },
	[3016] = { [3015] = "", [2990] = "", [3024] = "" },
	[3017] = { [2990] = "", [1830] = "", [3018] = "", [1825] = "", [1820] = "", [3023] = "" },
	[3018] = { [3017] = "", [3019] = "", [3023] = "" },
	[3019] = { [3018] = "" },
	[3020] = { [3021] = "", [3024] = "" },
	[3021] = { [3022] = "", [3020] = "" },
	[3022] = { [3021] = "", [3023] = "" },
	[3023] = { [3017] = "", [3018] = "", [3022] = "", [1825] = "", [1820] = "" },
	[3024] = { [3016] = "", [3020] = "" },
	[3025] = { [3024] = "" },
	[3026] = { [3018] = "", [1820] = "" },
	[3027] = { [3010] = "", [3028] = "", [3030] = "", [3029] = "" },
	[3028] = { [3029] = "", [3027] = "", [3030] = "" },
	[3029] = { [3010] = "", [3031] = "", [3030] = "", [3027] = "", [3028] = "" },
	[3030] = { [3028] = "", [3029] = "", [3027] = "", [3031] = "" },
	[3031] = { [3029] = "", [3035] = "", [3033] = "", [3030] = "", [3032] = "", [3034] = "" },
	[3032] = { [3033] = "", [3031] = "" },
	[3033] = { [3034] = "", [3032] = "", [3031] = "" },
	[3034] = { [3031] = "", [3035] = "", [3033] = "" },
	[3035] = { [3034] = "", [3031] = "" },
	[3036] = { [3012] = "", [3037] = "", [3038] = "", [3013] = "", [3039] = "", [3008] = "", [3011] = "" },
	[3037] = { [3036] = "", [3038] = "", [3007] = "", [3039] = "", [3009] = "", [3010] = "" },
	[3038] = { [3010] = "", [3041] = "", [3037] = "", [3007] = "", [3040] = "", [3039] = "", [3036] = "" },
	[3039] = { [3036] = "", [3041] = "", [3037] = "", [3038] = "", [3013] = "", [3040] = "", [3014] = "", [3012] = "" },
	[3040] = { [3041] = "", [3043] = "", [3038] = "", [3013] = "", [3042] = "", [3014] = "", [3039] = "" },
	[3041] = { [3040] = "", [3042] = "", [3038] = "", [3039] = "", [3051] = "Jump", [3043] = "" },
	[3042] = { [3040] = "", [3043] = "", [3050] = "Jump", [3041] = "", [3045] = "", [3044] = "" },
	[3043] = { [3040] = "", [3041] = "", [3045] = "", [3044] = "", [3042] = "", [3014] = "", [3015] = "" },
	[3044] = { [3046] = "", [3042] = "", [3016] = "", [3015] = "", [3047] = "", [3045] = "", [3043] = "" },
	[3045] = { [3046] = "", [3043] = "", [3047] = "", [3044] = "", [3042] = "" },
	[3046] = { [3044] = "", [3049] = "", [3048] = "", [3047] = "", [3045] = "" },
	[3047] = { [3046] = "", [3044] = "", [3049] = "", [3048] = "", [3045] = "" },
	[3048] = { [3046] = "", [3062] = "", [3049] = "", [3061] = "", [3056] = "", [3047] = "", [3057] = "", [3060] = "" },
	[3049] = { [3046] = "", [3048] = "", [3056] = "", [3047] = "", [3057] = "" },
	[3050] = { [3051] = "", [3042] = "", [3052] = "" },
	[3051] = { [3052] = "", [3041] = "", [3055] = "", [3050] = "" },
	[3052] = { [3050] = "", [3053] = "", [3055] = "", [3051] = "", [3054] = "" },
	[3053] = { [3052] = "", [3054] = "" },
	[3054] = { [3052] = "", [3055] = "", [3053] = "", [3028] = "", [3030] = "" },
	[3055] = { [3052] = "", [3028] = "", [3054] = "", [3030] = "", [3027] = "", [3051] = "" },
	[3056] = { [3049] = "", [3048] = "", [3057] = "", [3059] = "", [3058] = "" },
	[3057] = { [3062] = "", [3061] = "", [3049] = "", [3048] = "", [3056] = "", [3058] = "", [3059] = "", [3060] = "" },
	[3058] = { [3062] = "", [3059] = "", [3057] = "", [3056] = "", [3061] = "" },
	[3059] = { [3057] = "", [3056] = "", [3058] = "" },
	[3060] = { [3057] = "", [3072] = "Jump1", [3061] = "", [3048] = "" },
	[3061] = { [3062] = "", [3072] = "Jump", [3058] = "", [3057] = "", [3071] = "Jump", [3048] = "", [3060] = "" },
	[3062] = {
		[3071] = "Jump",
		[3065] = "",
		[3061] = "",
		[3058] = "",
		[3057] = "",
		[3063] = "",
		[3066] = "",
		[3048] = "",
	},
	[3063] = { [3062] = "", [3065] = "", [3066] = "", [3074] = "Jump", [3071] = "Jump", [3067] = "", [3064] = "" },
	[3064] = { [3067] = "", [3074] = "Jump", [3066] = "", [3063] = "", [2917] = "Jump" },
	[3065] = { [3062] = "", [3063] = "", [3066] = "", [3068] = "" },
	[3066] = { [3062] = "", [3065] = "", [3070] = "", [3069] = "", [3068] = "", [3063] = "", [3067] = "", [3064] = "" },
	[3067] = { [3064] = "", [3066] = "", [3070] = "", [3069] = "", [3063] = "", [2917] = "Jump", [2916] = "Jump" },
	[3068] = { [3065] = "", [3066] = "", [3069] = "" },
	[3069] = { [3067] = "", [3070] = "", [3066] = "", [3068] = "" },
	[3070] = {
		[3067] = "",
		[2927] = "Jump",
		[3066] = "",
		[2910] = "Jump",
		[3069] = "",
		[2917] = "Jump",
		[2916] = "Jump",
	},
	[3071] = { [3062] = "", [3072] = "", [3061] = "", [3073] = "", [3063] = "", [3075] = "", [3074] = "" },
	[3072] = { [3071] = "", [3074] = "", [3061] = "", [3073] = "", [3075] = "", [3026] = "", [3060] = "" },
	[3073] = { [3071] = "", [3072] = "", [3026] = "", [3075] = "" },
	[3074] = { [3064] = "", [3072] = "", [3075] = "", [3063] = "", [3071] = "" },
	[3075] = { [3071] = "", [3072] = "", [3073] = "", [3074] = "" },
	[3076] = { [3062] = "", [2726] = "", [3061] = "", [3057] = "" },
	[3077] = { [2931] = "Jump", [2932] = "Jump", [2933] = "Jump", [2726] = "", [3079] = "" },
	[3078] = { [3062] = "", [3076] = "", [3061] = "", [3048] = "", [3079] = "", [3066] = "" },
	[3079] = { [2931] = "Jump", [2932] = "Jump", [3078] = "", [2930] = "Jump" },
	[3080] = {
		[3081] = "",
		[2558] = "MultiJump",
		[1763] = "",
		[2560] = "MultiJump",
		[1764] = "",
		[2559] = "MultiJump",
		[2557] = "MultiJump",
	},
	[3081] = { [3080] = "", [1763] = "", [3082] = "", [2558] = "MultiJump", [1762] = "", [2559] = "MultiJump" },
	[3082] = { [2556] = "", [2557] = "", [3081] = "MultiJump", [3083] = "", [2558] = "" },
	[3083] = { [3082] = "", [3084] = "Jump" },
	[3084] = { [3083] = "", [3090] = "", [3085] = "" },
	[3085] = { [3086] = "", [3090] = "", [3084] = "" },
	[3086] = { [3087] = "", [3091] = "", [3090] = "", [3085] = "" },
	[3087] = { [3091] = "", [3090] = "", [3088] = "", [3086] = "", [3092] = "" },
	[3088] = { [3089] = "", [3091] = "", [3092] = "", [3087] = "" },
	[3089] = { [3092] = "", [3095] = "MultiJump", [3093] = "", [3088] = "" },
	[3090] = {
		[2564] = "Jump",
		[3082] = "",
		[3084] = "",
		[3083] = "",
		[3086] = "",
		[2556] = "Jump",
		[2572] = "Jump",
		[3085] = "",
		[3091] = "",
		[3087] = "",
	},
	[3091] = {
		[3087] = "",
		[3092] = "",
		[2580] = "Jump",
		[3090] = "",
		[3088] = "",
		[3086] = "",
		[2572] = "Jump",
		[2588] = "Jump",
	},
	[3092] = {
		[3087] = "",
		[3091] = "",
		[2580] = "Jump",
		[2588] = "Jump",
		[3088] = "",
		[2596] = "Jump",
		[3093] = "",
		[3089] = "",
	},
	[3093] = { [2604] = "Jump", [3092] = "", [3094] = "", [2612] = "Jump", [3089] = "" },
	[3094] = { [3093] = "", [2612] = "Jump" },
	[3095] = { [3089] = "", [3096] = "", [3099] = "" },
	[3096] = { [3087] = "", [3088] = "", [3095] = "", [3099] = "", [3097] = "" },
	[3097] = { [3098] = "", [3096] = "", [3087] = "", [3086] = "", [3099] = "", [3100] = "" },
	[3098] = { [3097] = "", [3085] = "", [3099] = "", [3086] = "", [3100] = "" },
	[3099] = { [3098] = "", [3096] = "", [3095] = "", [3097] = "", [3100] = "" },
	[3100] = { [3098] = "", [3099] = "", [3097] = "", [3103] = "MultiJump" },
	[3101] = { [3102] = "", [3099] = "" },
	[3102] = { [3101] = "", [3103] = "" },
	[3103] = { [3102] = "", [3104] = "", [3100] = "" },
	[3104] = { [3105] = "", [3103] = "" },
	[3105] = { [3104] = "", [3106] = "" },
	[3106] = { [3107] = "", [3105] = "" },
	[3107] = { [3106] = "", [3108] = "Jump" },
	[3108] = { [3107] = "", [3109] = "Jump" },
	[3109] = { [3110] = "", [3118] = "", [3108] = "", [3114] = "" },
	[3110] = { [3118] = "", [3119] = "", [3109] = "", [3114] = "" },
	[3111] = { [3097] = "", [3101] = "", [3112] = "", [3116] = "", [3115] = "", [3098] = "" },
	[3112] = { [3113] = "", [3103] = "", [3111] = "", [3116] = "", [3104] = "", [3105] = "" },
	[3113] = { [3112] = "", [3106] = "", [3114] = "", [3104] = "", [3105] = "" },
	[3114] = { [3113] = "", [3109] = "", [3106] = "", [3107] = "", [3110] = "", [3105] = "" },
	[3115] = { [3097] = "", [3096] = "", [3122] = "", [3121] = "", [3111] = "", [3116] = "", [3117] = "", [3098] = "" },
	[3116] = { [3115] = "", [3117] = "", [3112] = "", [3111] = "", [3121] = "" },
	[3117] = { [3097] = "", [3096] = "", [3115] = "", [3124] = "", [3121] = "", [3116] = "", [3120] = "", [3123] = "" },
	[3118] = { [3110] = "", [3109] = "" },
	[3119] = { [3110] = "", [3121] = "" },
	[3120] = { [3131] = "", [3096] = "", [3129] = "", [3124] = "", [3092] = "", [3091] = "", [3117] = "", [3123] = "" },
	[3121] = { [3115] = "", [3117] = "", [3122] = "", [3119] = "", [3116] = "" },
	[3122] = { [3115] = "", [3121] = "", [3123] = "Jump" },
	[3123] = { [3116] = "", [3117] = "", [3122] = "", [3124] = "", [3126] = "", [3120] = "", [3125] = "", [3129] = "" },
	[3124] = { [3117] = "", [3126] = "", [3131] = "", [3116] = "", [3120] = "", [3125] = "", [3123] = "" },
	[3125] = { [3127] = "", [3124] = "", [3129] = "", [3130] = "", [3126] = "", [3123] = "" },
	[3126] = { [3124] = "", [3129] = "", [3128] = "", [3125] = "", [3123] = "" },
	[3127] = { [3129] = "", [3130] = "", [3125] = "", [3128] = "" },
	[3128] = { [3126] = "", [3127] = "", [3129] = "" },
	[3129] = { [3125] = "", [3128] = "", [3127] = "", [3120] = "", [3126] = "", [3123] = "" },
	[3130] = { [3127] = "", [3125] = "" },
	[3131] = { [3091] = "", [3132] = "", [3124] = "Jump", [3092] = "", [3120] = "Jump" },
	[3132] = { [3092] = "", [3091] = "", [3133] = "", [3131] = "" },
	[3133] = { [3132] = "", [3134] = "" },
	[3134] = { [3135] = "", [3133] = "" },
	[3135] = { [3136] = "", [3134] = "" },
	[3136] = { [3135] = "Jump", [3137] = "" },
	[3137] = { [3136] = "Jump", [3138] = "" },
	[3138] = { [3137] = "Jump", [3139] = "" },
	[3139] = { [3141] = "", [3140] = "", [3138] = "" },
	[3140] = { [3141] = "", [3139] = "" },
	[3141] = { [3139] = "", [3140] = "" },
	[3142] = { [483] = "", [3289] = "", [471] = "", [3286] = "", [3203] = "", [495] = "" },
	[3143] = { [3147] = "Jump", [1587] = "", [3144] = "", [1585] = "" },
	[3144] = { [3147] = "Jump", [3151] = "Jump", [1583] = "", [1585] = "", [3143] = "" },
	[3145] = { [1576] = "", [3150] = "Jump", [1573] = "", [1569] = "" },
	[3146] = { [1583] = "", [3151] = "Jump", [1576] = "", [1580] = "" },
	[3147] = { [3144] = "", [3151] = "", [3148] = "", [1602] = "Jump", [3143] = "" },
	[3148] = { [3147] = "", [3149] = "", [3151] = "", [1601] = "Jump" },
	[3149] = { [3148] = "", [3151] = "", [1599] = "Jump", [3150] = "", [1576] = "" },
	[3150] = { [3145] = "", [3149] = "", [1597] = "Jump", [3151] = "" },
	[3151] = { [3147] = "", [3146] = "", [3148] = "", [1583] = "", [3149] = "", [3144] = "", [3150] = "" },
	[3152] = { [3153] = "", [3155] = "", [1608] = "", [3154] = "", [1609] = "" },
	[3153] = { [3155] = "", [3152] = "", [3154] = "", [3156] = "" },
	[3154] = { [3156] = "", [3152] = "", [1608] = "", [3157] = "", [3155] = "", [3153] = "", [3158] = "", [1609] = "" },
	[3155] = { [3156] = "", [3152] = "", [3157] = "", [3153] = "", [3154] = "", [1609] = "" },
	[3156] = { [3160] = "Jump", [3155] = "", [3153] = "", [3154] = "", [3161] = "Jump" },
	[3157] = { [1606] = "", [3158] = "", [3160] = "Jump", [3155] = "", [1607] = "", [3154] = "", [1608] = "" },
	[3158] = { [3157] = "", [3159] = "Jump", [1606] = "", [1607] = "", [1608] = "", [3154] = "", [1609] = "" },
	[3159] = { [3161] = "", [3162] = "", [3158] = "", [3160] = "" },
	[3160] = { [3156] = "", [3157] = "", [3161] = "", [3162] = "", [3159] = "" },
	[3161] = { [3156] = "", [3160] = "", [3163] = "Jump", [3162] = "", [3159] = "" },
	[3162] = { [3161] = "", [3163] = "Jump", [3159] = "", [3160] = "" },
	[3163] = { [1633] = "", [3164] = "", [3161] = "", [3162] = "", [1632] = "", [1634] = "" },
	[3164] = { [3165] = "Jump", [1634] = "", [3155] = "", [3153] = "", [1635] = "", [3163] = "" },
	[3165] = { [1651] = "", [1646] = "", [3166] = "", [1656] = "", [3164] = "" },
	[3166] = { [1651] = "", [1609] = "", [3165] = "", [1656] = "", [1661] = "", [1610] = "" },
	[3167] = { [1514] = "", [1515] = "", [3168] = "" },
	[3168] = { [3169] = "", [3167] = "" },
	[3169] = { [3170] = "", [3172] = "", [3168] = "" },
	[3170] = { [3171] = "", [3172] = "", [3169] = "" },
	[3171] = { [3170] = "", [3172] = "" },
	[3172] = { [3170] = "", [3173] = "", [3169] = "", [3171] = "" },
	[3173] = { [3175] = "", [3172] = "", [3185] = "" },
	[3174] = { [3192] = "", [3176] = "", [3186] = "Jump1", [3175] = "", [3185] = "" },
	[3175] = { [3192] = "", [3176] = "", [3182] = "", [3177] = "", [3173] = "", [3174] = "", [3185] = "" },
	[3176] = { [3192] = "", [3175] = "", [3182] = "", [3190] = "", [3191] = "", [3174] = "" },
	[3177] = { [3175] = "", [3182] = "", [3181] = "", [3180] = "", [3178] = "" },
	[3178] = { [990] = "", [3179] = "", [3177] = "", [3180] = "", [1012] = "", [1001] = "" },
	[3179] = {
		[58] = "",
		[1001] = "",
		[52] = "",
		[990] = "",
		[141] = "",
		[3178] = "",
		[46] = "",
		[1012] = "",
		[3180] = "",
	},
	[3180] = { [105] = "", [3178] = "", [3179] = "", [3177] = "", [123] = "", [114] = "", [132] = "", [3181] = "" },
	[3181] = { [3183] = "", [3182] = "", [3180] = "", [3177] = "" },
	[3182] = {
		[3192] = "",
		[3177] = "",
		[2417] = "",
		[3176] = "",
		[2444] = "",
		[3181] = "",
		[2435] = "",
		[2426] = "",
		[3175] = "",
	},
	[3183] = { [3184] = "DropWait", [3181] = "" },
	[3184] = {},
	[3185] = { [3187] = "Jump1", [3175] = "", [3173] = "", [3174] = "" },
	[3186] = { [3187] = "", [3174] = "", [3188] = "" },
	[3187] = { [3185] = "", [3188] = "", [3186] = "" },
	[3188] = { [3187] = "", [3189] = "", [3186] = "" },
	[3189] = { [611] = "", [624] = "", [623] = "", [3188] = "", [612] = "" },
	[3190] = { [3192] = "", [3176] = "", [3191] = "", [614] = "Jump", [613] = "Jump", [612] = "Jump", [615] = "Jump" },
	[3191] = {
		[2552] = "Jump",
		[2400] = "Jump",
		[3190] = "",
		[148] = "Jump",
		[2551] = "Jump",
		[3176] = "",
		[2392] = "Jump",
		[2540] = "Jump",
		[3192] = "",
		[2401] = "Jump",
	},
	[3192] = {
		[3174] = "",
		[2400] = "Jump",
		[3191] = "",
		[3175] = "",
		[3182] = "",
		[2392] = "Jump",
		[3190] = "",
		[3176] = "",
		[2401] = "Jump",
	},
	[3193] = { [1691] = "", [1520] = "", [1692] = "", [1693] = "", [3194] = "", [1521] = "" },
	[3194] = { [1520] = "", [3193] = "", [1692] = "", [1521] = "", [1694] = "", [1693] = "", [1695] = "" },
	[3195] = { [1556] = "", [3196] = "", [411] = "", [423] = "", [1557] = "" },
	[3196] = { [3195] = "", [423] = "", [3197] = "" },
	[3197] = { [3198] = "", [3199] = "", [1866] = "", [3196] = "", [1859] = "" },
	[3198] = {
		[3200] = "",
		[3199] = "",
		[3197] = "",
		[1839] = "",
		[1861] = "",
		[1838] = "",
		[1866] = "",
		[1867] = "",
		[1853] = "",
	},
	[3199] = { [3198] = "", [3197] = "", [3200] = "" },
	[3200] = { [3210] = "Jump" },
	[3201] = { [3202] = "", [3207] = "", [3204] = "", [459] = "", [447] = "", [3203] = "" },
	[3202] = { [3201] = "", [435] = "", [423] = "", [3204] = "", [3207] = "" },
	[3203] = { [3142] = "", [3201] = "", [459] = "", [471] = "", [3289] = "", [3286] = "" },
	[3204] = { [3205] = "", [3201] = "", [3202] = "" },
	[3205] = { [3209] = "", [3204] = "", [3206] = "" },
	[3206] = { [3208] = "", [3209] = "", [3205] = "", [1852] = "", [1866] = "", [1859] = "" },
	[3207] = { [3201] = "", [3202] = "", [3208] = "" },
	[3208] = { [3209] = "", [3207] = "", [3206] = "" },
	[3209] = { [1845] = "", [3206] = "", [3205] = "", [1852] = "", [1859] = "", [3208] = "" },
	[3210] = { [3213] = "", [3237] = "", [3216] = "", [3231] = "", [3232] = "", [3233] = "", [3230] = "", [3218] = "" },
	[3211] = { [3213] = "Jump1", [1840] = "", [1839] = "", [1833] = "", [1832] = "", [3237] = "Jump1", [3212] = "" },
	[3212] = { [3213] = "Jump1", [1831] = "", [3211] = "", [1838] = "", [1832] = "", [3236] = "Jump1", [1839] = "" },
	[3213] = { [3237] = "", [3236] = "", [3212] = "", [3210] = "MultiJump", [3230] = "Jump", [3211] = "" },
	[3214] = { [3215] = "Jump1", [3217] = "MultiJump" },
	[3215] = { [3214] = "", [3237] = "", [3216] = "MultiJump", [3293] = "" },
	[3216] = { [3237] = "", [3221] = "", [3211] = "", [3212] = "", [3210] = "", [3217] = "", [3215] = "", [3218] = "" },
	[3217] = { [3214] = "", [3216] = "Jump1", [3221] = "Jump1", [3215] = "", [3223] = "" },
	[3218] = { [3216] = "", [3221] = "", [3219] = "Jump1", [3224] = "", [3210] = "" },
	[3219] = { [3311] = "", [3222] = "", [3310] = "", [3220] = "", [3218] = "" },
	[3220] = { [3213] = "", [3216] = "", [3219] = "", [3310] = "", [3210] = "" },
	[3221] = { [3216] = "", [3217] = "", [3223] = "", [3224] = "", [3218] = "" },
	[3222] = { [3309] = "", [3221] = "", [3219] = "", [3310] = "", [3225] = "" },
	[3223] = { [3221] = "Jump1", [3224] = "", [3229] = "", [3217] = "", [3226] = "" },
	[3224] = { [3229] = "", [3221] = "Jump1", [3225] = "", [3223] = "", [3227] = "", [3218] = "Jump1" },
	[3225] = { [3222] = "Jump1", [3228] = "", [3227] = "", [3224] = "" },
	[3226] = { [3223] = "Jump1", [3227] = "", [3229] = "" },
	[3227] = { [3224] = "Jump1", [3229] = "", [3226] = "" },
	[3228] = { [3225] = "Jump1" },
	[3229] = { [3226] = "", [3223] = "Jump1", [3227] = "", [3224] = "Jump1" },
	[3230] = { [3213] = "", [3231] = "Jump1", [3210] = "MultiJump", [3235] = "", [3236] = "" },
	[3231] = { [3238] = "", [3210] = "Jump1", [3235] = "", [3232] = "", [3230] = "" },
	[3232] = { [3231] = "", [3210] = "Jump1", [3233] = "", [3238] = "", [3239] = "" },
	[3233] = { [3210] = "Jump1", [3240] = "", [3232] = "", [3234] = "" },
	[3234] = { [3233] = "" },
	[3235] = { [3238] = "", [3236] = "", [3231] = "Jump1", [3230] = "" },
	[3236] = { [3213] = "", [1831] = "", [3212] = "", [3237] = "", [3235] = "Jump1", [3230] = "Jump1" },
	[3237] = { [3213] = "", [3236] = "", [3211] = "", [3215] = "", [3293] = "", [1833] = "" },
	[3238] = { [3231] = "Jump1", [3232] = "Jump1", [3235] = "" },
	[3239] = { [3232] = "Jump1", [3240] = "" },
	[3240] = { [3233] = "Jump1", [3239] = "" },
	[3241] = { [1899] = "", [1900] = "", [2642] = "", [3242] = "", [2628] = "", [3243] = "", [3261] = "", [2641] = "" },
	[3242] = {
		[3244] = "",
		[2629] = "",
		[2644] = "",
		[2643] = "",
		[3241] = "",
		[1900] = "",
		[3245] = "",
		[2628] = "",
		[3243] = "",
	},
	[3243] = { [3244] = "", [1900] = "", [3252] = "", [3245] = "", [1893] = "", [3242] = "" },
	[3244] = {
		[2645] = "",
		[2629] = "",
		[2644] = "",
		[2643] = "",
		[3247] = "",
		[3246] = "",
		[2630] = "",
		[3245] = "",
		[2628] = "",
		[3242] = "",
		[3243] = "",
	},
	[3245] = { [3244] = "", [3242] = "", [3246] = "", [3253] = "", [3243] = "", [3252] = "", [3247] = "" },
	[3246] = {
		[3244] = "",
		[2645] = "",
		[2629] = "",
		[3249] = "",
		[2644] = "",
		[2631] = "",
		[3247] = "",
		[2630] = "",
		[3245] = "",
		[3248] = "",
		[2646] = "",
	},
	[3247] = { [3244] = "", [3254] = "", [3246] = "", [3249] = "", [3245] = "", [3253] = "", [3252] = "", [3248] = "" },
	[3248] = {
		[2645] = "",
		[3249] = "",
		[3250] = "",
		[2632] = "",
		[2631] = "",
		[3247] = "",
		[3246] = "",
		[2647] = "",
		[2630] = "",
		[3251] = "",
		[2646] = "",
	},
	[3249] = { [3253] = "", [3247] = "", [3246] = "", [3248] = "", [3250] = "", [3254] = "", [3251] = "" },
	[3250] = {
		[3251] = "",
		[3256] = "",
		[2648] = "",
		[2632] = "",
		[2649] = "",
		[2647] = "",
		[3248] = "",
		[3255] = "",
		[2633] = "",
		[3249] = "",
	},
	[3251] = { [3254] = "", [3249] = "", [3248] = "", [3250] = "", [3260] = "", [3255] = "" },
	[3252] = { [3253] = "", [3247] = "", [1893] = "", [3243] = "", [3245] = "" },
	[3253] = { [1932] = "", [3247] = "", [3252] = "", [3249] = "", [3245] = "", [3254] = "", [1934] = "", [1933] = "" },
	[3254] = { [3253] = "", [3247] = "", [3249] = "", [1934] = "", [1932] = "", [3251] = "", [1933] = "" },
	[3255] = { [3251] = "", [3256] = "", [3250] = "", [3260] = "", [3257] = "Jump1" },
	[3256] = { [3250] = "", [3255] = "", [3257] = "Jump1", [3259] = "Jump1" },
	[3257] = { [3256] = "", [3258] = "", [3255] = "", [3260] = "", [3259] = "" },
	[3258] = { [2352] = "", [3257] = "", [2806] = "", [2349] = "", [2805] = "", [2649] = "", [3259] = "" },
	[3259] = { [3257] = "", [2648] = "", [3258] = "", [3256] = "", [2649] = "", [2806] = "" },
	[3260] = { [3255] = "", [3257] = "Jump1", [3251] = "" },
	[3261] = { [3241] = "", [3262] = "" },
	[3262] = { [3263] = "", [2638] = "", [1888] = "", [3281] = "", [3261] = "", [3266] = "" },
	[3263] = { [3298] = "", [2638] = "", [3275] = "", [2623] = "", [3297] = "", [2653] = "", [3264] = "", [3280] = "" },
	[3264] = { [3263] = "", [2668] = "", [3280] = "", [2683] = "", [2653] = "", [3298] = "", [3265] = "" },
	[3265] = { [3297] = "", [3264] = "Jump", [2528] = "" },
	[3266] = { [3282] = "", [3281] = "", [3262] = "", [3267] = "" },
	[3267] = { [3282] = "", [3266] = "", [3268] = "" },
	[3268] = { [3284] = "", [3269] = "", [3302] = "", [3283] = "", [3285] = "", [3267] = "" },
	[3269] = { [3270] = "", [3283] = "", [3302] = "", [3284] = "", [3285] = "", [3268] = "" },
	[3270] = { [3271] = "", [3288] = "Jump", [3272] = "", [3269] = "" },
	[3271] = { [3270] = "", [3286] = "", [3209] = "", [3289] = "", [3206] = "", [3204] = "", [3272] = "" },
	[3272] = { [3270] = "", [3286] = "", [3287] = "Jump", [3271] = "", [3289] = "", [3288] = "Jump" },
	[3273] = { [3288] = "", [3287] = "", [3274] = "" },
	[3274] = { [3275] = "Jump", [3273] = "" },
	[3275] = { [3263] = "", [519] = "", [3280] = "", [3298] = "", [3279] = "", [3276] = "", [543] = "", [531] = "" },
	[3276] = { [3298] = "", [3275] = "", [3299] = "", [2506] = "", [2507] = "", [2505] = "", [2508] = "" },
	[3277] = { [3278] = "" },
	[3278] = { [3279] = "", [3277] = "" },
	[3279] = { [3278] = "", [3275] = "Jump", [3280] = "" },
	[3280] = { [3263] = "", [3264] = "", [3275] = "Jump", [3279] = "" },
	[3281] = { [3263] = "", [3266] = "", [3284] = "", [3283] = "", [3262] = "", [3282] = "" },
	[3282] = { [3281] = "", [3266] = "", [3283] = "", [3284] = "", [3267] = "" },
	[3283] = { [3281] = "", [3282] = "", [3284] = "", [3268] = "", [3269] = "" },
	[3284] = {
		[3281] = "",
		[3282] = "",
		[3269] = "",
		[1874] = "",
		[1888] = "",
		[3285] = "",
		[3283] = "",
		[1881] = "",
		[3268] = "",
	},
	[3285] = { [1874] = "", [3268] = "", [1867] = "", [3284] = "", [1881] = "", [3269] = "" },
	[3286] = { [3142] = "", [3287] = "Jump", [3271] = "", [3272] = "", [3203] = "" },
	[3287] = { [3288] = "", [3273] = "", [3286] = "", [3272] = "" },
	[3288] = { [3270] = "", [3287] = "", [3273] = "", [3272] = "" },
	[3289] = { [3142] = "", [3271] = "", [3205] = "", [3272] = "", [3203] = "", [3208] = "" },
	[3290] = { [3291] = "", [1965] = "", [1961] = "", [3292] = "", [1956] = "" },
	[3291] = { [1965] = "", [3290] = "", [3304] = "", [1973] = "", [1969] = "" },
	[3292] = { [2024] = "", [2031] = "", [3290] = "", [2038] = "", [2018] = "", [2017] = "", [2039] = "" },
	[3293] = { [3215] = "", [1833] = "", [3237] = "" },
	[3294] = { [3295] = "", [2023] = "" },
	[3295] = { [3294] = "", [2022] = "", [3296] = "" },
	[3296] = { [3295] = "", [2021] = "" },
	[3297] = { [3263] = "", [3298] = "", [152] = "", [2537] = "", [2528] = "", [3265] = "" },
	[3298] = { [3276] = "", [3275] = "", [3297] = "", [3264] = "", [3263] = "" },
	[3299] = { [3276] = "", [543] = "", [2504] = "", [531] = "" },
	[3300] = { [3301] = "" },
	[3301] = { [3300] = "", [3302] = "" },
	[3302] = { [3268] = "", [3269] = "", [3301] = "" },
	[3303] = { [3304] = "", [3305] = "" },
	[3304] = { [3303] = "", [1965] = "", [3291] = "" },
	[3305] = { [3303] = "", [1956] = "", [1961] = "" },
	[3306] = { [3311] = "", [3218] = "" },
	[3307] = { [3306] = "Reset" },
	[3308] = { [3307] = "Reset", [3309] = "" },
	[3309] = { [3222] = "", [3308] = "", [3310] = "" },
	[3310] = { [3222] = "", [3220] = "", [3309] = "", [3219] = "" },
	[3311] = { [3306] = "", [3219] = "" },
	[3312] = { [3321] = "", [3145] = "", [3313] = "", [3320] = "" },
	[3313] = { [3146] = "", [3312] = "", [1576] = "", [3320] = "", [3321] = "", [3145] = "", [3314] = "", [3322] = "" },
	[3314] = {
		[3146] = "",
		[3322] = "",
		[3323] = "",
		[1583] = "",
		[3313] = "",
		[1576] = "",
		[3321] = "",
		[3145] = "",
		[3315] = "",
	},
	[3315] = {
		[3146] = "",
		[3322] = "",
		[3323] = "",
		[1583] = "",
		[1586] = "",
		[3324] = "",
		[1576] = "",
		[3316] = "",
		[3314] = "",
		[1585] = "",
	},
	[3316] = {
		[3146] = "",
		[3144] = "",
		[3324] = "",
		[3323] = "",
		[3325] = "",
		[1586] = "",
		[1585] = "",
		[3317] = "",
		[3315] = "",
	},
	[3317] = {
		[3144] = "",
		[3316] = "",
		[408] = "",
		[422] = "",
		[421] = "",
		[3325] = "",
		[423] = "",
		[3326] = "",
		[3324] = "",
	},
	[3320] = { [3312] = "", [3313] = "", [3321] = "", [3328] = "", [3329] = "" },
	[3321] = { [3322] = "", [3312] = "", [3313] = "", [3320] = "", [3328] = "", [3330] = "", [3314] = "", [3329] = "" },
	[3322] = { [3329] = "", [3331] = "", [3313] = "", [3323] = "", [3321] = "", [3330] = "", [3314] = "", [3315] = "" },
	[3323] = { [3316] = "", [3331] = "", [3324] = "", [3322] = "", [3332] = "", [3330] = "", [3314] = "", [3315] = "" },
	[3324] = { [3316] = "", [3331] = "", [3332] = "", [3325] = "", [3323] = "", [3317] = "", [3333] = "", [3315] = "" },
	[3325] = { [3334] = "", [3317] = "", [3333] = "", [3324] = "", [3332] = "", [3316] = "", [3326] = "" },
	[3326] = {
		[409] = "",
		[3317] = "",
		[3335] = "",
		[434] = "",
		[3334] = "",
		[422] = "",
		[421] = "",
		[3325] = "",
		[423] = "",
		[3333] = "",
	},
	[3328] = { [3336] = "", [3320] = "", [3321] = "", [3337] = "", [3329] = "" },
	[3329] = { [3322] = "", [3337] = "", [3336] = "", [3320] = "", [3321] = "", [3330] = "", [3328] = "", [3338] = "" },
	[3330] = { [3339] = "", [3331] = "", [3338] = "", [3322] = "", [3321] = "", [3337] = "", [3323] = "", [3329] = "" },
	[3331] = { [3332] = "", [3340] = "", [3339] = "", [3322] = "", [3323] = "", [3330] = "", [3324] = "", [3338] = "" },
	[3332] = { [3341] = "", [3331] = "", [3340] = "", [3324] = "", [3323] = "", [3339] = "", [3333] = "", [3325] = "" },
	[3333] = { [3324] = "", [3340] = "", [3341] = "", [3325] = "", [3332] = "", [3326] = "", [3334] = "", [3342] = "" },
	[3334] = { [3343] = "", [3341] = "", [3326] = "", [3325] = "", [3335] = "", [3333] = "", [3342] = "" },
	[3335] = { [422] = "", [3343] = "", [459] = "", [447] = "", [3326] = "", [434] = "", [3334] = "", [3342] = "" },
	[3336] = { [3345] = "", [3344] = "", [3337] = "", [3328] = "", [3329] = "" },
	[3337] = { [3346] = "", [3344] = "", [3336] = "", [3345] = "", [3329] = "", [3330] = "", [3328] = "", [3338] = "" },
	[3338] = { [3347] = "", [3331] = "", [3337] = "", [3345] = "", [3339] = "", [3330] = "", [3346] = "", [3329] = "" },
	[3339] = { [3347] = "", [3331] = "", [3348] = "", [3340] = "", [3332] = "", [3330] = "", [3346] = "", [3338] = "" },
	[3340] = { [3348] = "", [3331] = "", [3349] = "", [3347] = "", [3332] = "", [3339] = "", [3341] = "", [3333] = "" },
	[3341] = { [3348] = "", [3340] = "", [3334] = "", [3350] = "", [3332] = "", [3349] = "", [3333] = "", [3342] = "" },
	[3342] = { [3351] = "", [3334] = "", [3333] = "", [3350] = "", [3335] = "", [3349] = "", [3341] = "", [3343] = "" },
	[3343] = {
		[435] = "",
		[3335] = "",
		[3334] = "",
		[3208] = "",
		[447] = "",
		[459] = "",
		[3350] = "",
		[3205] = "",
		[3351] = "",
		[3207] = "",
		[3342] = "",
	},
	[3344] = { [3336] = "", [3345] = "", [3353] = "", [3337] = "", [3352] = "" },
	[3345] = { [3352] = "", [3354] = "", [3336] = "", [3346] = "", [3353] = "", [3337] = "", [3344] = "", [3338] = "" },
	[3346] = { [3347] = "", [3354] = "", [3355] = "", [3345] = "", [3353] = "", [3337] = "", [3339] = "", [3338] = "" },
	[3347] = { [3348] = "", [3340] = "", [3356] = "", [3354] = "", [3355] = "", [3339] = "", [3346] = "", [3338] = "" },
	[3348] = { [3347] = "", [3340] = "", [3357] = "", [3356] = "", [3355] = "", [3339] = "", [3341] = "", [3349] = "" },
	[3349] = { [3348] = "", [3340] = "", [3357] = "", [3350] = "", [3358] = "", [3356] = "", [3341] = "", [3342] = "" },
	[3350] = { [3359] = "", [3357] = "", [3351] = "", [3343] = "", [3358] = "", [3349] = "", [3341] = "", [3342] = "" },
	[3351] = {
		[435] = "",
		[3205] = "",
		[3343] = "",
		[3208] = "",
		[3206] = "",
		[459] = "",
		[3350] = "",
		[3358] = "",
		[447] = "",
		[3359] = "",
		[3342] = "",
	},
	[3352] = { [3345] = "", [3353] = "", [3361] = "", [3344] = "", [3360] = "" },
	[3353] = { [3360] = "", [3354] = "", [3362] = "", [3345] = "", [3361] = "", [3346] = "", [3344] = "", [3352] = "" },
	[3354] = { [3347] = "", [3361] = "", [3362] = "", [3345] = "", [3353] = "", [3363] = "", [3346] = "", [3355] = "" },
	[3355] = { [3347] = "", [3354] = "", [3362] = "", [3364] = "", [3363] = "", [3356] = "", [3346] = "", [3348] = "" },
	[3356] = { [3348] = "", [3357] = "", [3365] = "", [3363] = "", [3355] = "", [3349] = "", [3364] = "", [3347] = "" },
	[3357] = { [3348] = "", [3366] = "", [3365] = "", [3350] = "", [3358] = "", [3349] = "", [3364] = "", [3356] = "" },
	[3358] = { [3367] = "", [3357] = "", [3365] = "", [3350] = "", [3366] = "", [3349] = "", [3351] = "", [3359] = "" },
	[3359] = { [3206] = "", [3366] = "", [459] = "", [3350] = "", [3358] = "", [3351] = "", [447] = "", [3367] = "" },
	[3360] = { [3392] = "", [3368] = "", [3353] = "", [3361] = "", [3352] = "" },
	[3361] = {
		[3392] = "",
		[3352] = "",
		[3354] = "",
		[3362] = "",
		[3360] = "",
		[3353] = "",
		[3393] = "",
		[3368] = "",
		[3370] = "",
	},
	[3362] = { [3393] = "", [3354] = "", [3370] = "", [3371] = "", [3361] = "", [3363] = "", [3355] = "", [3353] = "" },
	[3363] = { [3370] = "", [3354] = "", [3362] = "", [3371] = "", [3355] = "", [3356] = "", [3364] = "", [3372] = "" },
	[3364] = { [3373] = "", [3357] = "", [3356] = "", [3371] = "", [3355] = "", [3365] = "", [3363] = "", [3372] = "" },
	[3365] = { [3373] = "", [3357] = "", [3374] = "", [3366] = "", [3358] = "", [3356] = "", [3364] = "", [3372] = "" },
	[3366] = { [3373] = "", [3357] = "", [3374] = "", [3367] = "", [3358] = "", [3365] = "", [3375] = "", [3359] = "" },
	[3367] = { [3374] = "", [3366] = "", [3358] = "", [3206] = "", [3375] = "", [3359] = "" },
	[3368] = { [3376] = "", [3393] = "", [3360] = "", [3361] = "", [3392] = "", [3377] = "" },
	[3370] = { [3379] = "", [3378] = "", [3362] = "", [3377] = "", [3361] = "", [3363] = "", [3393] = "", [3371] = "" },
	[3371] = { [3379] = "", [3378] = "", [3370] = "", [3380] = "", [3362] = "", [3363] = "", [3364] = "", [3372] = "" },
	[3372] = { [3373] = "", [3381] = "", [3380] = "", [3371] = "", [3379] = "", [3363] = "", [3364] = "", [3365] = "" },
	[3373] = { [3382] = "", [3374] = "", [3380] = "", [3366] = "", [3381] = "", [3365] = "", [3364] = "", [3372] = "" },
	[3374] = { [3373] = "", [3381] = "", [3383] = "", [3366] = "", [3367] = "", [3365] = "", [3375] = "", [3382] = "" },
	[3375] = { [3198] = "", [3374] = "", [3366] = "", [3367] = "", [3206] = "", [1866] = "", [3383] = "", [3382] = "" },
	[3376] = { [3392] = "", [3368] = "", [3377] = "", [3385] = "", [3384] = "" },
	[3377] = { [3392] = "", [3376] = "", [3370] = "", [3386] = "", [3378] = "", [3385] = "", [3384] = "", [3368] = "" },
	[3378] = { [3379] = "", [3387] = "", [3370] = "", [3377] = "", [3386] = "", [3385] = "", [3371] = "" },
	[3379] = { [3387] = "", [3378] = "", [3380] = "", [3371] = "", [3388] = "", [3386] = "", [3370] = "", [3372] = "" },
	[3380] = { [3379] = "", [3381] = "", [3388] = "", [3371] = "", [3389] = "", [3387] = "", [3373] = "", [3372] = "" },
	[3381] = { [3373] = "", [3374] = "", [3380] = "", [3390] = "", [3388] = "", [3389] = "", [3372] = "", [3382] = "" },
	[3382] = { [3373] = "", [3383] = "", [3390] = "", [3389] = "", [3381] = "", [3375] = "", [3374] = "" },
	[3383] = { [3198] = "", [3374] = "", [3211] = "", [3390] = "", [1866] = "", [3375] = "", [3382] = "" },
	[3384] = { [3385] = "", [3376] = "", [3377] = "" },
	[3385] = { [3376] = "", [3386] = "", [3377] = "", [3384] = "", [3378] = "" },
	[3386] = { [3387] = "", [3378] = "", [3377] = "", [3385] = "", [3379] = "" },
	[3387] = { [3379] = "", [3378] = "", [3386] = "", [3380] = "", [3388] = "" },
	[3388] = { [3379] = "", [3381] = "", [3380] = "", [1846] = "", [3389] = "", [3387] = "", [1853] = "" },
	[3389] = {
		[3388] = "",
		[3200] = "",
		[3381] = "",
		[3380] = "",
		[1846] = "",
		[1853] = "",
		[1852] = "",
		[3390] = "",
		[3382] = "",
	},
	[3390] = { [3198] = "", [3383] = "", [3389] = "", [3200] = "", [3381] = "", [1866] = "", [1853] = "", [3382] = "" },
	[3392] = { [3376] = "", [3368] = "", [3377] = "", [3361] = "", [3394] = "", [3360] = "" },
	[3393] = { [3370] = "", [3361] = "", [3394] = "", [3368] = "", [3362] = "" },
	[3394] = { [3393] = "", [3392] = "" },
	[3395] = { [3177] = "DropWait" },
	[3396] = { [3415] = "", [929] = "", [1036] = "", [3398] = "", [930] = "", [3397] = "" },
	[3397] = { [3415] = "", [3396] = "", [3416] = "" },
	[3398] = { [3415] = "", [3396] = "", [929] = "" },
	[3399] = { [3170] = "", [3400] = "", [3169] = "", [3173] = "", [3171] = "", [3403] = "" },
	[3400] = { [3416] = "", [3401] = "", [3403] = "", [3402] = "", [3404] = "", [3399] = "" },
	[3401] = { [3418] = "", [3402] = "", [3403] = "", [3400] = "" },
	[3402] = { [3417] = "", [939] = "", [937] = "", [3400] = "", [938] = "", [3401] = "", [3404] = "", [3403] = "" },
	[3403] = { [3402] = "", [3400] = "", [3405] = "Jump", [3401] = "", [3404] = "", [3399] = "" },
	[3404] = { [3417] = "", [3402] = "", [3400] = "", [3403] = "" },
	[3405] = { [3406] = "Jump", [3400] = "", [3401] = "", [3399] = "", [3403] = "" },
	[3406] = { [3405] = "", [3407] = "" },
	[3407] = { [3406] = "", [3408] = "DiamondGlider" },
	[3408] = { [460] = "", [3409] = "", [472] = "", [1506] = "", [424] = "", [1503] = "", [436] = "", [448] = "" },
	[3409] = { [3408] = "", [3410] = "Diamond1" },
	[3410] = { [3409] = "Diamond3", [3411] = "" },
	[3411] = { [3412] = "Diamond1", [3410] = "" },
	[3412] = { [3411] = "Diamond3", [3413] = "" },
	[3413] = { [3412] = "", [3414] = "Diamond1" },
	[3414] = { [3413] = "Diamond2" },
	[3415] = { [3416] = "", [3398] = "", [3397] = "", [3396] = "" },
	[3416] = { [3415] = "", [3397] = "", [3400] = "Jump" },
	[3417] = { [925] = "", [3402] = "Jump", [3418] = "" },
	[3418] = { [3401] = "Jump", [939] = "", [938] = "", [3417] = "" },
	[3419] = { [1015] = "", [3421] = "", [3423] = "", [3427] = "", [3426] = "", [3420] = "" },
	[3420] = { [1003] = "", [1004] = "", [3419] = "" },
	[3421] = { [3429] = "", [3425] = "", [3427] = "", [3428] = "", [3426] = "" },
	[3422] = { [3424] = "", [3423] = "", [1018] = "Jump" },
	[3423] = { [3422] = "", [1017] = "Jump" },
	[3424] = { [3422] = "", [3425] = "" },
	[3425] = { [3421] = "", [3427] = "", [3426] = "", [3428] = "", [3424] = "Jump" },
	[3426] = { [3429] = "", [3421] = "", [3425] = "", [3427] = "", [1782] = "", [1787] = "", [1777] = "" },
	[3427] = { [3429] = "", [3421] = "", [3425] = "", [3428] = "", [1806] = "", [2999] = "", [3426] = "" },
	[3428] = { [3429] = "", [3421] = "", [3425] = "", [3427] = "", [1736] = "", [1734] = "", [1737] = "", [3000] = "" },
	[3429] = { [3428] = "", [3421] = "", [3426] = "", [3427] = "" },
	[3430] = { [3458] = "", [3457] = "", [3432] = "", [3431] = "Jump", [3434] = "", [947] = "" },
	[3431] = { [3433] = "", [1113] = "", [1157] = "", [3430] = "", [3432] = "", [1124] = "", [1135] = "", [1146] = "" },
	[3432] = { [3433] = "Jump", [3457] = "", [3458] = "", [3430] = "" },
	[3433] = { [1113] = "", [1135] = "", [3430] = "", [3432] = "", [3431] = "", [1102] = "", [1124] = "" },
	[3434] = { [3435] = "", [3430] = "" },
	[3435] = { [1201] = "Jump", [3434] = "", [3436] = "Night" },
	[3436] = { [3435] = "Night", [3437] = "" },
	[3437] = { [3436] = "", [3438] = "Night" },
	[3438] = { [3437] = "Night", [3439] = "" },
	[3439] = { [3438] = "", [3440] = "Night" },
	[3440] = { [3439] = "Night", [3441] = "" },
	[3441] = { [3440] = "", [3442] = "Night" },
	[3442] = { [3441] = "Night", [3443] = "" },
	[3443] = { [3442] = "", [3444] = "Night" },
	[3444] = { [3445] = "", [3443] = "Night" },
	[3445] = { [3446] = "Night", [3444] = "" },
	[3446] = { [3445] = "Night", [3447] = "" },
	[3447] = { [3448] = "Night", [3446] = "" },
	[3448] = { [3449] = "", [3447] = "Night" },
	[3449] = { [3450] = "Night", [3448] = "" },
	[3450] = { [3451] = "", [3449] = "Night" },
	[3451] = { [3452] = "Night", [3450] = "" },
	[3452] = { [3453] = "", [3451] = "Night" },
	[3453] = { [3452] = "", [3456] = "", [3454] = "" },
	[3454] = { [3453] = "", [3455] = "" },
	[3455] = { [3453] = "", [3454] = "" },
	[3456] = { [3457] = "" },
	[3457] = { [3458] = "", [936] = "", [3430] = "", [3432] = "", [947] = "", [925] = "" },
	[3458] = { [3457] = "", [936] = "", [3430] = "", [925] = "", [3459] = "Jump1", [947] = "", [3432] = "" },
	[3459] = { [3458] = "", [3460] = "" },
	[3460] = { [3463] = "", [3459] = "", [3462] = "", [3461] = "" },
	[3461] = { [3463] = "", [3462] = "" },
	[3462] = { [3463] = "", [3461] = "" },
	[3463] = { [3460] = "Jump", [3461] = "", [3462] = "" },
	[3464] = { [1153] = "", [1143] = "", [1110] = "", [1152] = "", [1097] = "", [1121] = "", [1098] = "", [1132] = "" },
	[3465] = { [2120] = "", [2085] = "", [2088] = "", [2080] = "", [2079] = "", [2082] = "" },
	[3466] = { [2841] = "", [2842] = "", [1993] = "", [1995] = "", [3467] = "Jump1" },
	[3467] = { [3466] = "", [2059] = "Jump1" },
	[3468] = { [2107] = "", [2103] = "", [2100] = "", [2148] = "CoconutJump", [2106] = "", [2059] = "" },
	[3469] = { [2148] = "CoconutJump", [2097] = "", [2094] = "", [2100] = "" },
	[3470] = { [2158] = "", [3471] = "", [3604] = "Jump1", [2148] = "", [3605] = "Jump1", [2159] = "", [2157] = "" },
	[3471] = { [3470] = "", [2148] = "", [3604] = "Jump1", [2157] = "", [3605] = "Jump1", [2159] = "", [2158] = "" },
	[3472] = { [2106] = "", [2103] = "", [2105] = "", [2100] = "", [2099] = "" },
	[3473] = {
		[814] = "",
		[2176] = "",
		[815] = "",
		[3478] = "",
		[3474] = "",
		[2173] = "",
		[816] = "",
		[3479] = "",
		[817] = "",
	},
	[3474] = { [3480] = "", [816] = "", [817] = "", [818] = "", [3479] = "", [3473] = "", [3478] = "", [3475] = "" },
	[3475] = { [3480] = "", [817] = "", [818] = "", [3481] = "", [3476] = "", [3479] = "", [3474] = "" },
	[3476] = { [3481] = "", [819] = "", [817] = "", [3480] = "", [3477] = "", [3482] = "", [818] = "", [3475] = "" },
	[3477] = { [3481] = "", [819] = "", [3476] = "", [3483] = "", [818] = "", [3482] = "" },
	[3478] = {
		[3485] = "",
		[2176] = "",
		[2177] = "",
		[3474] = "",
		[2174] = "",
		[3484] = "",
		[2173] = "",
		[3473] = "",
		[3479] = "",
		[2171] = "",
	},
	[3479] = { [3480] = "", [3486] = "", [3485] = "", [3484] = "", [3475] = "", [3473] = "", [3478] = "", [3474] = "" },
	[3480] = { [3481] = "", [3485] = "", [3487] = "", [3486] = "", [3476] = "", [3475] = "", [3479] = "", [3474] = "" },
	[3481] = { [3480] = "", [3488] = "", [3487] = "", [3486] = "", [3477] = "", [3482] = "", [3476] = "", [3475] = "" },
	[3482] = { [3481] = "", [3489] = "", [3488] = "", [3477] = "", [3483] = "", [3487] = "", [3476] = "" },
	[3483] = { [3489] = "", [3488] = "", [3540] = "", [3477] = "", [3482] = "" },
	[3484] = { [3490] = "", [3491] = "", [3485] = "", [2174] = "", [2171] = "", [2177] = "", [3479] = "", [3478] = "" },
	[3485] = { [3486] = "", [3491] = "", [3492] = "", [3490] = "", [3480] = "", [3484] = "", [3479] = "", [3478] = "" },
	[3486] = { [3480] = "", [3491] = "", [3487] = "", [3493] = "", [3492] = "", [3481] = "", [3479] = "", [3485] = "" },
	[3487] = { [3486] = "", [3494] = "", [3488] = "", [3493] = "", [3492] = "", [3482] = "", [3481] = "", [3480] = "" },
	[3488] = { [3481] = "", [3489] = "", [3487] = "", [3493] = "", [3495] = "", [3482] = "", [3494] = "", [3483] = "" },
	[3489] = { [3494] = "", [3488] = "", [3540] = "", [3495] = "", [3482] = "", [3483] = "" },
	[3490] = {
		[3484] = "",
		[3491] = "",
		[2168] = "",
		[2173] = "",
		[3496] = "",
		[3497] = "",
		[2174] = "",
		[2171] = "",
		[3485] = "",
	},
	[3491] = { [3490] = "", [3485] = "", [3492] = "", [3497] = "", [3496] = "", [3486] = "", [3484] = "", [3498] = "" },
	[3492] = { [3486] = "", [3491] = "", [3487] = "", [3493] = "", [3485] = "", [3497] = "", [3499] = "", [3498] = "" },
	[3493] = { [3486] = "", [3494] = "", [3492] = "", [3500] = "", [3487] = "", [3488] = "", [3499] = "", [3498] = "" },
	[3494] = { [3501] = "", [3489] = "", [3488] = "", [3493] = "", [3495] = "", [3500] = "", [3499] = "", [3487] = "" },
	[3495] = { [3494] = "", [3488] = "", [3501] = "", [3540] = "", [3500] = "", [3489] = "" },
	[3496] = { [3490] = "", [3491] = "", [3502] = "", [3497] = "", [3503] = "", [3604] = "", [2171] = "", [2173] = "" },
	[3497] = { [3496] = "", [3491] = "", [3492] = "", [3504] = "", [3503] = "", [3502] = "", [3490] = "", [3498] = "" },
	[3498] = { [3503] = "", [3491] = "", [3492] = "", [3497] = "", [3504] = "", [3505] = "", [3499] = "", [3493] = "" },
	[3499] = { [3506] = "", [3494] = "", [3492] = "", [3493] = "", [3504] = "", [3505] = "", [3500] = "", [3498] = "" },
	[3500] = { [3507] = "", [3494] = "", [3501] = "", [3493] = "", [3495] = "", [3505] = "", [3499] = "", [3506] = "" },
	[3501] = { [3494] = "", [3500] = "", [3495] = "", [3540] = "", [3507] = "", [3506] = "" },
	[3502] = { [3503] = "", [3508] = "", [3497] = "", [2168] = "", [3496] = "", [2171] = "", [3509] = "" },
	[3503] = { [3496] = "", [3508] = "", [3502] = "", [3497] = "", [3509] = "", [3510] = "", [3504] = "", [3498] = "" },
	[3504] = { [3503] = "", [3510] = "", [3509] = "", [3497] = "", [3511] = "", [3505] = "", [3499] = "", [3498] = "" },
	[3505] = { [3506] = "", [3512] = "", [3504] = "", [3500] = "", [3511] = "", [3510] = "", [3499] = "", [3498] = "" },
	[3506] = { [3512] = "", [3501] = "", [3500] = "", [3511] = "", [3505] = "", [3499] = "", [3507] = "" },
	[3507] = { [3595] = "Jump1", [3517] = "", [3501] = "", [3540] = "", [3512] = "", [3500] = "", [3506] = "" },
	[3508] = { [3513] = "", [3502] = "", [3604] = "", [2168] = "", [3514] = "", [3503] = "", [3509] = "" },
	[3509] = { [3503] = "", [3508] = "", [3502] = "", [3515] = "", [3514] = "", [3510] = "", [3513] = "", [3504] = "" },
	[3510] = { [3503] = "", [3516] = "", [3504] = "", [3514] = "", [3511] = "", [3505] = "", [3515] = "", [3509] = "" },
	[3511] = { [3517] = "", [3512] = "", [3504] = "", [3515] = "", [3516] = "", [3505] = "", [3510] = "", [3506] = "" },
	[3512] = { [3517] = "", [3507] = "", [3511] = "", [3505] = "", [3516] = "", [3506] = "" },
	[3513] = { [3514] = "", [3518] = "", [3604] = "", [3508] = "", [3519] = "", [2157] = "", [3509] = "" },
	[3514] = { [3513] = "", [3508] = "", [3519] = "", [3520] = "", [3518] = "", [3515] = "", [3510] = "", [3509] = "" },
	[3515] = { [3514] = "", [3521] = "", [3519] = "", [3520] = "", [3511] = "", [3516] = "", [3510] = "", [3509] = "" },
	[3516] = { [3517] = "", [3521] = "", [3520] = "", [3511] = "", [3510] = "", [3512] = "", [3515] = "" },
	[3517] = {
		[3525] = "",
		[3516] = "",
		[3512] = "",
		[3511] = "",
		[3507] = "",
		[3521] = "",
		[3586] = "Jump1",
		[3592] = "Jump1",
		[3529] = "",
	},
	[3518] = { [3514] = "", [3523] = "", [3522] = "", [3519] = "", [2158] = "", [3513] = "" },
	[3519] = {
		[3518] = "",
		[3515] = "",
		[3524] = "",
		[3513] = "",
		[3523] = "",
		[3522] = "",
		[3604] = "",
		[3514] = "",
		[3520] = "",
	},
	[3520] = { [3514] = "", [3525] = "", [3523] = "", [3519] = "", [3521] = "", [3515] = "", [3516] = "", [3524] = "" },
	[3521] = { [3517] = "", [3525] = "", [3520] = "", [3516] = "", [3515] = "", [3524] = "" },
	[3522] = { [2158] = "", [3518] = "", [3523] = "", [2154] = "", [3519] = "", [3527] = "", [3526] = "" },
	[3523] = { [3527] = "", [3518] = "", [3526] = "", [3522] = "", [3528] = "", [3519] = "", [3520] = "", [3524] = "" },
	[3524] = { [3525] = "", [3527] = "", [3523] = "", [3520] = "", [3521] = "", [3519] = "", [3528] = "", [3529] = "" },
	[3525] = { [3517] = "", [3520] = "", [3521] = "", [3528] = "", [3529] = "", [3524] = "" },
	[3526] = { [2158] = "", [3527] = "", [3522] = "", [3530] = "", [2154] = "", [3531] = "", [3523] = "" },
	[3527] = { [3532] = "", [3523] = "", [3526] = "", [3522] = "", [3528] = "", [3530] = "", [3531] = "", [3524] = "" },
	[3528] = { [3527] = "", [3523] = "", [3532] = "", [3525] = "", [3529] = "", [3531] = "", [3524] = "" },
	[3529] = { [3517] = "", [3525] = "", [3535] = "", [3528] = "", [3532] = "", [3572] = "Jump1", [3524] = "" },
	[3530] = { [3533] = "", [2150] = "", [3526] = "", [2158] = "", [3534] = "", [2154] = "", [3531] = "", [3527] = "" },
	[3531] = { [3533] = "", [3534] = "", [3530] = "", [3535] = "", [3528] = "", [3532] = "", [3527] = "", [3526] = "" },
	[3532] = { [3527] = "", [3535] = "", [3528] = "", [3534] = "", [3531] = "", [3529] = "" },
	[3533] = { [3537] = "", [2146] = "", [3530] = "", [2150] = "", [3534] = "", [3536] = "", [3531] = "", [2154] = "" },
	[3534] = { [3533] = "", [3530] = "", [3535] = "", [3537] = "", [3536] = "", [3531] = "", [3532] = "" },
	[3535] = { [3537] = "", [3532] = "", [3563] = "Jump1", [3534] = "", [3539] = "", [3531] = "", [3529] = "" },
	[3536] = { [3537] = "", [2146] = "", [3539] = "", [2154] = "", [3534] = "", [3538] = "", [2150] = "", [3533] = "" },
	[3537] = { [3533] = "", [3535] = "", [3534] = "", [3538] = "", [3539] = "", [3536] = "" },
	[3538] = { [3537] = "", [2146] = "", [3536] = "", [2150] = "", [3539] = "" },
	[3539] = { [3537] = "", [3538] = "", [3536] = "", [3535] = "" },
	[3540] = { [3489] = "", [3507] = "", [3495] = "", [3483] = "", [3501] = "" },
	[3541] = { [3542] = "", [1398] = "Jump1", [3554] = "", [3553] = "" },
	[3542] = { [1397] = "Jump1", [1398] = "Jump1", [3555] = "", [3554] = "", [3541] = "", [3543] = "", [3553] = "" },
	[3543] = { [3542] = "", [1397] = "Jump1", [3544] = "", [3556] = "", [3554] = "", [3555] = "" },
	[3544] = { [3557] = "", [3545] = "", [1397] = "Jump1", [1396] = "Jump1", [3556] = "", [3543] = "", [3555] = "" },
	[3545] = { [3557] = "", [1395] = "Jump1", [1396] = "Jump1", [3544] = "", [3556] = "", [3558] = "", [3546] = "" },
	[3546] = {
		[3557] = "",
		[3547] = "",
		[3545] = "",
		[1394] = "Jump1",
		[3558] = "",
		[1395] = "Jump1",
		[1396] = "Jump1",
		[3559] = "",
	},
	[3547] = {
		[1395] = "Jump1",
		[3546] = "",
		[3559] = "",
		[1393] = "Jump1",
		[3560] = "",
		[3558] = "",
		[1394] = "Jump1",
		[1396] = "Jump1",
		[3548] = "",
	},
	[3548] = {
		[1393] = "Jump1",
		[3547] = "",
		[1395] = "Jump1",
		[3560] = "",
		[3561] = "",
		[1394] = "Jump1",
		[3549] = "",
		[3559] = "",
	},
	[3549] = {
		[1394] = "Jump1",
		[1392] = "Jump1",
		[1393] = "Jump1",
		[3560] = "",
		[3561] = "",
		[3562] = "",
		[3550] = "",
		[3548] = "",
	},
	[3550] = {
		[3563] = "",
		[1392] = "Jump1",
		[1393] = "Jump1",
		[3551] = "",
		[3561] = "",
		[3562] = "",
		[3549] = "",
		[1391] = "Jump1",
	},
	[3551] = {
		[3563] = "",
		[3552] = "",
		[1393] = "Jump1",
		[1392] = "Jump1",
		[1391] = "Jump1",
		[3562] = "",
		[1390] = "Jump1",
		[3550] = "",
	},
	[3552] = { [3537] = "", [3551] = "", [3539] = "", [3534] = "", [3563] = "" },
	[3553] = { [3542] = "", [3541] = "", [3554] = "", [3564] = "" },
	[3554] = { [3542] = "", [3565] = "", [3564] = "", [3555] = "", [3541] = "", [3543] = "", [3553] = "" },
	[3555] = { [3542] = "", [3566] = "", [3564] = "", [3565] = "", [3544] = "", [3556] = "", [3543] = "", [3554] = "" },
	[3556] = { [3557] = "", [3545] = "", [3565] = "", [3544] = "", [3566] = "", [3543] = "", [3555] = "" },
	[3557] = { [3568] = "", [3566] = "", [3545] = "", [3544] = "", [3556] = "", [3558] = "", [3546] = "" },
	[3558] = { [3557] = "", [3547] = "", [3545] = "", [3569] = "", [3546] = "", [3568] = "", [3559] = "" },
	[3559] = { [3569] = "", [3547] = "", [3568] = "", [3560] = "", [3558] = "", [3546] = "", [3570] = "", [3548] = "" },
	[3560] = { [3571] = "", [3547] = "", [3569] = "", [3570] = "", [3561] = "", [3548] = "", [3549] = "", [3559] = "" },
	[3561] = { [3572] = "", [3570] = "", [3548] = "", [3560] = "", [3571] = "", [3562] = "", [3549] = "", [3550] = "" },
	[3562] = { [3563] = "", [3600] = "", [3571] = "", [3572] = "", [3551] = "", [3561] = "", [3549] = "", [3550] = "" },
	[3563] = { [3552] = "", [3535] = "", [3551] = "", [3562] = "", [3600] = "", [3550] = "" },
	[3564] = { [3565] = "", [3573] = "", [3555] = "", [3554] = "", [3553] = "" },
	[3565] = { [3574] = "", [3573] = "", [3564] = "", [3556] = "", [3566] = "", [3554] = "", [3555] = "" },
	[3566] = { [3557] = "", [3565] = "", [3574] = "", [3556] = "", [3573] = "", [3555] = "" },
	[3568] = { [3557] = "", [3577] = "", [3559] = "", [3576] = "", [3558] = "", [3569] = "" },
	[3569] = { [3578] = "", [3577] = "", [3568] = "", [3560] = "", [3558] = "", [3576] = "", [3570] = "", [3559] = "" },
	[3570] = { [3579] = "", [3577] = "", [3569] = "", [3560] = "", [3571] = "", [3561] = "", [3578] = "", [3559] = "" },
	[3571] = { [3579] = "", [3580] = "", [3578] = "", [3560] = "", [3561] = "", [3562] = "", [3570] = "", [3572] = "" },
	[3572] = { [3579] = "", [3562] = "", [3561] = "", [3571] = "", [3580] = "", [3600] = "", [3529] = "" },
	[3573] = { [3574] = "", [3565] = "", [3566] = "", [3581] = "", [3564] = "" },
	[3574] = { [3581] = "", [3565] = "", [3566] = "", [3573] = "" },
	[3576] = { [3583] = "", [3584] = "", [3568] = "", [3577] = "", [3569] = "" },
	[3577] = { [3583] = "", [3584] = "", [3568] = "", [3585] = "", [3570] = "", [3576] = "", [3578] = "", [3569] = "" },
	[3578] = { [3579] = "", [3584] = "", [3586] = "", [3585] = "", [3571] = "", [3577] = "", [3570] = "", [3569] = "" },
	[3579] = { [3572] = "", [3587] = "", [3586] = "", [3585] = "", [3571] = "", [3580] = "", [3578] = "", [3570] = "" },
	[3580] = { [3579] = "", [3587] = "", [3571] = "", [3600] = "", [3572] = "", [3586] = "" },
	[3581] = { [3574] = "", [3588] = "", [3573] = "" },
	[3583] = { [3590] = "", [3584] = "", [3589] = "", [3588] = "", [3576] = "", [3577] = "" },
	[3584] = { [3583] = "", [3590] = "", [3589] = "", [3585] = "", [3591] = "", [3576] = "", [3577] = "", [3578] = "" },
	[3585] = { [3579] = "", [3584] = "", [3592] = "", [3590] = "", [3586] = "", [3591] = "", [3578] = "", [3577] = "" },
	[3586] = { [3579] = "", [3587] = "", [3517] = "", [3585] = "", [3591] = "", [3580] = "", [3578] = "", [3592] = "" },
	[3587] = { [3579] = "", [3516] = "", [3520] = "", [3586] = "", [3580] = "", [3521] = "", [3524] = "" },
	[3588] = { [3583] = "", [3593] = "", [3581] = "", [3589] = "" },
	[3589] = { [3583] = "", [3590] = "", [3588] = "", [3594] = "", [3593] = "", [3584] = "" },
	[3590] = { [3583] = "", [3584] = "", [3595] = "", [3589] = "", [3591] = "", [3593] = "", [3594] = "", [3585] = "" },
	[3591] = { [3595] = "", [3584] = "", [3596] = "", [3585] = "", [3586] = "", [3594] = "", [3592] = "", [3590] = "" },
	[3592] = { [3595] = "", [3596] = "", [3585] = "", [3591] = "", [3517] = "", [3586] = "" },
	[3593] = { [3590] = "", [3589] = "", [3594] = "", [3597] = "", [3588] = "" },
	[3594] = { [3595] = "", [3593] = "", [3589] = "", [3591] = "", [3598] = "", [3597] = "", [3590] = "" },
	[3595] = { [3596] = "", [3507] = "", [3598] = "", [3594] = "", [3591] = "", [3592] = "", [3590] = "" },
	[3596] = { [3595] = "", [3501] = "", [3511] = "", [3500] = "", [3591] = "", [3516] = "", [3592] = "", [3506] = "" },
	[3597] = { [3594] = "", [3593] = "", [3599] = "", [3598] = "" },
	[3598] = { [3594] = "", [3599] = "", [3595] = "", [3597] = "" },
	[3599] = { [3597] = "", [3489] = "", [3488] = "", [3598] = "", [3500] = "", [3483] = "", [3494] = "", [3506] = "" },
	[3600] = {
		[3527] = "",
		[3535] = "",
		[3528] = "",
		[3572] = "",
		[3524] = "",
		[3563] = "",
		[3523] = "",
		[3532] = "",
		[3537] = "",
		[3534] = "",
		[3562] = "",
		[3531] = "",
		[3580] = "",
	},
	[3601] = { [868] = "", [865] = "", [867] = "", [3603] = "", [3602] = "", [866] = "" },
	[3602] = { [868] = "", [3601] = "", [867] = "", [3603] = "", [866] = "" },
	[3603] = { [3602] = "", [3601] = "" },
	[3604] = {
		[3470] = "",
		[3508] = "Jump1",
		[3471] = "",
		[3605] = "",
		[2168] = "",
		[3519] = "Jump1",
		[3513] = "Jump1",
		[2169] = "",
	},
	[3605] = { [3470] = "", [3471] = "", [3604] = "", [2168] = "", [3622] = "Jump1", [2169] = "" },
	[3606] = {
		[1439] = "",
		[1453] = "",
		[1445] = "",
		[1462] = "",
		[1438] = "",
		[1461] = "",
		[1437] = "",
		[1464] = "",
		[1463] = "",
		[1456] = "",
		[1448] = "",
	},
	[3607] = { [3608] = "", [1323] = "" },
	[3608] = { [1323] = "", [3609] = "", [3607] = "", [1334] = "" },
	[3609] = { [3608] = "", [1334] = "", [3610] = "", [1323] = "" },
	[3610] = { [1345] = "", [3609] = "", [1334] = "", [3611] = "" },
	[3611] = { [3612] = "", [1345] = "", [1334] = "", [3610] = "", [1356] = "" },
	[3612] = { [3613] = "", [1345] = "", [1356] = "", [1367] = "", [3611] = "" },
	[3613] = { [3612] = "", [1367] = "", [1356] = "", [3614] = "" },
	[3614] = { [3613] = "", [1356] = "", [1378] = "", [3615] = "", [1367] = "" },
	[3615] = { [1367] = "", [1389] = "", [1378] = "", [3614] = "", [3616] = "" },
	[3616] = { [3615] = "", [1389] = "", [1378] = "", [3617] = "" },
	[3617] = { [3616] = "", [1389] = "", [1378] = "", [3618] = "", [1400] = "" },
	[3618] = { [1400] = "", [1389] = "", [3617] = "" },
	[3619] = { [2845] = "", [2802] = "", [2796] = "", [2797] = "", [2798] = "" },
	[3620] = {
		[3621] = "",
		[2176] = "",
		[2061] = "",
		[2173] = "",
		[2073] = "",
		[2065] = "",
		[806] = "",
		[2069] = "",
		[2843] = "",
		[813] = "",
	},
	[3621] = { [2840] = "", [820] = "", [813] = "", [2070] = "", [806] = "", [3620] = "", [2843] = "", [2066] = "" },
	[3622] = { [3626] = "", [3627] = "", [2168] = "", [3623] = "", [3605] = "", [3625] = "" },
	[3623] = {
		[3624] = "",
		[2168] = "",
		[3622] = "",
		[2170] = "",
		[3627] = "",
		[3626] = "",
		[3625] = "",
		[2171] = "",
		[2173] = "",
	},
	[3624] = { [3625] = "", [2176] = "", [3627] = "", [2173] = "", [3623] = "", [3620] = "", [2170] = "" },
	[3625] = { [3626] = "", [2069] = "", [3624] = "", [2065] = "", [2061] = "", [3623] = "", [3622] = "", [2057] = "" },
	[3626] = { [2061] = "", [2065] = "", [3627] = "", [2062] = "", [3622] = "", [3623] = "", [3625] = "" },
	[3627] = { [3628] = "", [3624] = "", [3626] = "", [3622] = "", [3623] = "" },
	[3628] = { [2100] = "", [2056] = "", [3629] = "", [3627] = "Jump1" },
	[3629] = { [3630] = "", [3628] = "" },
	[3630] = { [2052] = "", [3629] = "", [3631] = "Jump1", [2051] = "", [2055] = "" },
	[3631] = {
		[2097] = "",
		[2052] = "",
		[2096] = "",
		[3632] = "Jump1",
		[3468] = "",
		[3630] = "",
		[2051] = "",
		[3633] = "",
	},
	[3632] = { [3634] = "", [1987] = "", [2096] = "", [2100] = "", [2047] = "", [2097] = "", [2103] = "", [3631] = "" },
	[3633] = { [3631] = "", [1987] = "", [3634] = "" },
	[3634] = { [1950] = "", [1946] = "", [1955] = "", [1954] = "", [3633] = "" },
	[3635] = { [2052] = "Jump1" },
	[3636] = { [3631] = "", [3632] = "" },
	[3637] = {
		[2489] = "",
		[3663] = "",
		[3641] = "",
		[3639] = "",
		[3642] = "",
		[2488] = "",
		[3643] = "",
		[3638] = "",
		[2487] = "",
	},
	[3638] = { [3641] = "", [3640] = "", [3637] = "" },
	[3639] = { [2489] = "", [3663] = "", [3637] = "", [2490] = "", [2488] = "", [3643] = "", [3642] = "", [2491] = "" },
	[3640] = {
		[678] = "",
		[698] = "",
		[3641] = "",
		[2489] = "",
		[668] = "",
		[2488] = "",
		[688] = "",
		[3638] = "",
		[708] = "",
	},
	[3641] = {
		[678] = "",
		[3640] = "",
		[688] = "",
		[648] = "",
		[2386] = "",
		[2489] = "",
		[658] = "",
		[668] = "",
		[3638] = "",
		[3637] = "",
		[2488] = "",
		[2487] = "",
	},
	[3642] = { [3663] = "", [3644] = "", [3637] = "", [3645] = "", [3639] = "", [3643] = "", [3647] = "", [3646] = "" },
	[3643] = { [3663] = "", [3644] = "", [3637] = "", [3645] = "", [3639] = "", [3647] = "", [3646] = "", [3642] = "" },
	[3644] = { [3646] = "", [3645] = "", [3647] = "", [3643] = "", [3642] = "" },
	[3645] = { [3644] = "", [3646] = "", [3647] = "", [3643] = "", [3642] = "" },
	[3646] = { [3644] = "", [3645] = "", [3647] = "", [3643] = "", [3649] = "Jump1", [3642] = "" },
	[3647] = { [3644] = "", [3646] = "", [3645] = "", [3648] = "Jump1", [3643] = "", [3642] = "" },
	[3648] = { [3647] = "", [3649] = "", [3651] = "", [3650] = "" },
	[3649] = { [3648] = "", [3651] = "", [3646] = "", [3650] = "" },
	[3650] = { [3648] = "", [3649] = "", [3652] = "Jump1", [3651] = "" },
	[3651] = { [3648] = "", [3649] = "", [3653] = "Jump1", [3650] = "" },
	[3652] = { [3654] = "", [3653] = "", [3655] = "", [3650] = "" },
	[3653] = { [3651] = "", [3652] = "", [3655] = "", [3654] = "" },
	[3654] = { [3652] = "", [3653] = "", [3655] = "", [3657] = "Jump1" },
	[3655] = { [3656] = "Jump1", [3653] = "", [3652] = "", [3654] = "" },
	[3656] = { [3659] = "", [3658] = "", [3655] = "", [3657] = "" },
	[3657] = { [3656] = "", [3658] = "", [3659] = "", [3654] = "" },
	[3658] = { [3656] = "", [3660] = "Jump1", [3659] = "", [3657] = "" },
	[3659] = { [3656] = "", [3658] = "", [3661] = "Jump1", [3657] = "" },
	[3660] = { [3658] = "", [3661] = "", [3662] = "" },
	[3661] = { [3659] = "", [3662] = "", [3660] = "" },
	[3662] = { [3663] = "", [3661] = "", [3660] = "" },
	[3663] = { [3637] = "", [3639] = "", [3643] = "", [2488] = "", [3642] = "" },
	[3664] = { [3665] = "" },
	[3665] = { [3664] = "", [3666] = "", [3671] = "" },
	[3666] = { [3668] = "", [3665] = "", [3671] = "", [3667] = "" },
	[3667] = { [3668] = "", [3666] = "", [3671] = "" },
	[3668] = { [3671] = "", [3666] = "", [3669] = "", [3667] = "" },
	[3669] = { [3668] = "", [3670] = "", [3671] = "" },
	[3670] = { [3669] = "" },
	[3671] = {
		[3668] = "",
		[3666] = "",
		[3673] = "",
		[3675] = "",
		[3672] = "Jump1",
		[3665] = "",
		[3669] = "",
		[3667] = "",
	},
	[3672] = { [3671] = "", [3674] = "", [3679] = "", [3676] = "" },
	[3673] = { [3671] = "", [3674] = "Jump1", [3678] = "" },
	[3674] = { [3673] = "", [3672] = "", [3679] = "" },
	[3675] = { [3671] = "", [3676] = "Jump1", [3677] = "" },
	[3676] = { [3679] = "", [3672] = "", [3675] = "" },
	[3677] = { [3679] = "", [3675] = "" },
	[3678] = { [3679] = "", [3673] = "" },
	[3679] = { [3678] = "", [3677] = "", [3676] = "", [3672] = "", [3674] = "" },
}
end __DARKLUA_BUNDLE_MODULES.be=function()local v=__DARKLUA_BUNDLE_MODULES.cache.be if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.be=v end return v.c end end do local function __modImpl()
return {
	Requires35Bees = {
		{ From = 2048, To = 2105 },
		{ From = 2054, To = 2050 },
		{ From = 2053, To = 2050 },
		{ From = 2049, To = 2106 },
		{ From = 2049, To = 2050 },
		{ From = 2049, To = 2105 },
		{ From = 2059, To = 3468 },
	},
}
end __DARKLUA_BUNDLE_MODULES.bf=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bf if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bf=v end return v.c end end do local function __modImpl()
return {
	DecorationsDestroyed = { 3263, 3264, 3265 },
}
end __DARKLUA_BUNDLE_MODULES.bg=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bg if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bg=v end return v.c end end do local function __modImpl()
return {
	[2799] = {
		[1792] = "Treat Dispenser",
		[2743] = "20BeeGate",
		[3367] = "Mythic Meteor Shower",
		[577] = "Cactus Field",
		[685] = "Clover Field",
		[973] = "Mountain Top Field",
		[1737] = "Pineapple Patch",
		[1876] = "Rose Field",
		[570] = "Pumpkin Patch",
		[70] = "Bamboo Field",
		[777] = "Brown Bear",
		[2489] = "Star Hall",
		[361] = "Blue HQ",
		[2524] = "Strawberry Field",
		[411] = "Badge Guild",
		[326] = "Blue Flower Field",
		[1617] = "Honey Bee",
		[438] = "Pine Tree Forest",
		[3176] = "Polar Bear",
		[2426] = "Spider Field",
		[2584] = "Stump Field",
	},
	[2800] = {
		[1792] = "Treat Dispenser",
		[2743] = "20BeeGate",
		[3367] = "Mythic Meteor Shower",
		[577] = "Cactus Field",
		[685] = "Clover Field",
		[973] = "Mountain Top Field",
		[1737] = "Pineapple Patch",
		[1876] = "Rose Field",
		[570] = "Pumpkin Patch",
		[70] = "Bamboo Field",
		[777] = "Brown Bear",
		[2489] = "Star Hall",
		[361] = "Blue HQ",
		[2524] = "Strawberry Field",
		[411] = "Badge Guild",
		[326] = "Blue Flower Field",
		[1617] = "Honey Bee",
		[438] = "Pine Tree Forest",
		[3176] = "Polar Bear",
		[2426] = "Spider Field",
		[2584] = "Stump Field",
	},
	[2726] = { [1916] = "RedPortal" },
	[2801] = {
		[1792] = "Treat Dispenser",
		[2743] = "20BeeGate",
		[3367] = "Mythic Meteor Shower",
		[577] = "Cactus Field",
		[685] = "Clover Field",
		[973] = "Mountain Top Field",
		[1737] = "Pineapple Patch",
		[1876] = "Rose Field",
		[570] = "Pumpkin Patch",
		[70] = "Bamboo Field",
		[777] = "Brown Bear",
		[2489] = "Star Hall",
		[361] = "Blue HQ",
		[2524] = "Strawberry Field",
		[411] = "Badge Guild",
		[326] = "Blue Flower Field",
		[1617] = "Honey Bee",
		[438] = "Pine Tree Forest",
		[3176] = "Polar Bear",
		[2426] = "Spider Field",
		[2584] = "Stump Field",
	},
	[2798] = {
		[1792] = "Treat Dispenser",
		[2743] = "20BeeGate",
		[3367] = "Mythic Meteor Shower",
		[577] = "Cactus Field",
		[685] = "Clover Field",
		[973] = "Mountain Top Field",
		[1737] = "Pineapple Patch",
		[1876] = "Rose Field",
		[570] = "Pumpkin Patch",
		[70] = "Bamboo Field",
		[777] = "Brown Bear",
		[2489] = "Star Hall",
		[361] = "Blue HQ",
		[2524] = "Strawberry Field",
		[411] = "Badge Guild",
		[326] = "Blue Flower Field",
		[1617] = "Honey Bee",
		[438] = "Pine Tree Forest",
		[3176] = "Polar Bear",
		[2426] = "Spider Field",
		[2584] = "Stump Field",
	},
	[3075] = { [2252] = "YellowCannon" },
	[2861] = { [1782] = "Slingshot" },
	[3288] = { [714] = "BlueCannon" },
	[2725] = { [382] = "BluePortal" },
}
end __DARKLUA_BUNDLE_MODULES.bh=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bh if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bh=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const State = __DARKLUA_BUNDLE_MODULES.f()
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

const Search = __DARKLUA_BUNDLE_MODULES.a2()
const Blocked = __DARKLUA_BUNDLE_MODULES.a3()
const FindNodes = __DARKLUA_BUNDLE_MODULES.a6()
const RunCustomPath = __DARKLUA_BUNDLE_MODULES.bd()

const Walk = __DARKLUA_BUNDLE_MODULES.C()
const DistanceSq = Walk.HorizontalDistanceSquared
const Stopped = Walk.Stopped
const InAir = Walk.InAir
const Jump = Walk.Jump
const WalkTo = Walk.WalkTo

const Services = __DARKLUA_BUNDLE_MODULES.a()
const WaitWhile = Services.WaitWhile
const Player = Services.LocalPlayer











const Waypoints= __DARKLUA_BUNDLE_MODULES.a5()
const Connections = (__DARKLUA_BUNDLE_MODULES.be() )
const EdgeRules = (__DARKLUA_BUNDLE_MODULES.bf() )
const NodeRules = (__DARKLUA_BUNDLE_MODULES.bg() )
const CannonLinks = (__DARKLUA_BUNDLE_MODULES.bh() )

local cannon_enabled = false

const function apply_links(links, enabled)
	for from, edges in links do
		const neighbors = Connections[from]

		for to, label in edges do
			neighbors[to] = if enabled then label else nil
		end
	end
end

const function GetPath(
	start,
	destination,
	cannon,
	custom_waypoints,
	custom_connections
)	
if not custom_connections then
		const use_cannon = cannon == true
		if cannon_enabled ~= use_cannon then
			cannon_enabled = use_cannon
			apply_links(CannonLinks, use_cannon)
		end
	end

	const waypoints = custom_waypoints or Waypoints
	const connections = custom_connections or Connections
	const blocked = if not custom_connections then Blocked(EdgeRules, NodeRules) else nil

	
	const from, to = FindNodes(start, destination, waypoints, blocked and blocked.Nodes)
	if not from or not to then return nil end
	

	const cannon_links = if cannon and not custom_connections then CannonLinks else nil
	return Search(waypoints, connections, from, to, start, destination, cannon_links, blocked)
end

const function Pathfind(waypoint, name, waypoints)	
const character = State.Character
	const humanoid = State.Humanoid
	const root = State.Root

	
	Walk.WaitUntilLanded(character, humanoid)
	if Stopped(humanoid) then return false end
	

	const path = waypoints or GetPath(root.Position, waypoint, StateConfig.cannon)
	if not path then
		const notify = State.Notify		
notify("No path found", name or "<no name>", { Type = "error" })

		if DistanceSq(root.Position, Player.SpawnPos.Value.Position) > 81 then
			humanoid.Health = 0
			Player.CharacterAdded:Wait()
		end

		task.wait(1)
		return false
	end

	const draw_route = nil
	


const overlay = if draw_route then draw_route.Draw(root.Position, path) else nil
	local success = true

	for i, point in path do
		if Stopped(humanoid) then
			success = false
			break
		end

		const label = point.Label
		const should_jump = label == "Jump" or label == "Jump1"

		if label ~= "" and not should_jump then
			if RunCustomPath(label, point.Position) == false then
				success = false
				break
			end
		else
			const target = point.Position
			const start_y = root.Position.Y

			if should_jump then
				if label == "Jump1" and humanoid.WalkSpeed > 55 then
					task.wait(0.1)
				end

				local distance
				
WaitWhile(function()
					distance = DistanceSq(root.Position, target)
					return distance > 16 and not Stopped(humanoid) and InAir(character, humanoid)
				end, 4)

				if Stopped(humanoid) then
					success = false
					break
				end

				if distance > 16 or math.abs(start_y - target.Y) > 2 then
					Jump()
				end
			end

			const next_point = path[i + 1]
			if not WalkTo(humanoid, root, target, 4, false, next_point and next_point.Position, start_y) then
				success = false
				break
			end
		end
	end

	if draw_route then
		draw_route.Clear(overlay)
	end
	return success
end

return {
	GetPath = GetPath,
	Pathfind = Pathfind,
}
end __DARKLUA_BUNDLE_MODULES.bi=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bi if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bi=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Items = __DARKLUA_BUNDLE_MODULES.v().Items

const State = __DARKLUA_BUNDLE_MODULES.f()
const Context = State.Context

const Services = __DARKLUA_BUNDLE_MODULES.a()
const RunService = Services.RunService
const Player = Services.LocalPlayer
const WaitWhile = Services.WaitWhile

const Remotes = __DARKLUA_BUNDLE_MODULES.d()
const Shops = __DARKLUA_BUNDLE_MODULES.a1()

const Pathfind = __DARKLUA_BUNDLE_MODULES.bi().Pathfind
const Walk = __DARKLUA_BUNDLE_MODULES.C()
const Stopped = Walk.Stopped

const MenuTask = __DARKLUA_BUNDLE_MODULES.y()
const DoDialog = MenuTask.DoDialog
const Dialog = MenuTask.Dialog

const CAVE_RANGE = 500
const JUMP_POS = Vector3.new(-2, 0, 8)

const params = RaycastParams.new()
params.FilterDescendantsInstances = { workspace.Cave }
params.FilterType = Enum.RaycastFilterType.Include

local GummyLeave
local MoveToGlueDispenser





const function Move(waypoint, name, waypoints, skip_cave_exit)	
if name == "Glue Dispenser" or name == "Gummy Mask" or name == "Gummyballer" then
		return MoveToGlueDispenser(waypoint)
	end

	if not skip_cave_exit and (State.Root.Position - waypoint).Magnitude > 9 and not GummyLeave() then
		return false
	end

	const root = State.Root
	if (root.Position - waypoint).Magnitude > 9 then
		if not Pathfind(waypoint, name, waypoints) then
			return false
		end

		WaitWhile(function()
			return root.AssemblyLinearVelocity.Magnitude > 0.1
		end, 2)

		if (root.Position - waypoint).Magnitude > 9 then
			return false
		end
	end
	return true
end


MoveToGlueDispenser = function(waypoint)	
const character = State.Character
	const humanoid = State.Humanoid
	const root = State.Root

	if (root.Position - waypoint).Magnitude > CAVE_RANGE then
		const claimer = workspace.Toys:FindFirstChild"Gummy Bee Claimer"		
const platform = if claimer then claimer:FindFirstChild"Platform"else nil

		if
			not platform
			or not platform:IsA"BasePart"			
or not Move(platform.Position + JUMP_POS, "Gummy Bee Claimer", nil, true)
		then
			return false
		end

		const now = workspace:GetServerTimeNow()
		const last = Remotes.Cache().PlayerActiveTimes.Gumdrops
		local cooldown = if type(last) == "number" then math.clamp(2 - (now - last), 0, 2) else 0

		while cooldown > 0 and not Stopped(humanoid) do
			cooldown -= RunService.Heartbeat:Wait()
		end

		if not Walk.WaitUntilLanded(character, humanoid) then
			return false
		end

		Walk.Jump()
		const end_time = os.clock() + 4

		while not Items.GummyBee and os.clock() < end_time and RunService.Heartbeat:Wait() do
			if Stopped(humanoid) then
				return false
			end
		end

		Remotes.Event.PlayerActivesCommand{
			Name = "Gumdrops",
		}
		
if
			not WaitWhile(function()
				return not Stopped(humanoid) and (root.Position - waypoint).Magnitude > CAVE_RANGE
			end, 4) or Stopped(humanoid)
		then
			return false
		end

		if not Walk.WaitUntilLanded(character, humanoid) then
			return false
		end
	end

	return Walk.WalkTo(humanoid, root, waypoint, 8, true)
end

GummyLeave = function()	
if (State.Root.Position - Shops.GummyBearShop).Magnitude >= CAVE_RANGE then
		return true
	end

	if table.find(Remotes.Cache().Accessories, "Gummy Mask") then
		const npc = workspace.NPCs["Gummy Bear"]
		if not Move(npc.Platform.Position, "Gummy Bear", nil, true) then
			return false
		end

		
		Remotes.Button("NPCs", nil, Player, npc)
		const visible = WaitWhile(function() return not Dialog.Visible end, 4)
		

		if not visible then
			return false
		end

		const root = State.Root
		const ok = DoDialog()

		if not ok then
			return false
		end

		if
			not WaitWhile(function()
				return (root.Position - npc.Platform.Position).Magnitude < CAVE_RANGE
			end, 4)
		then
			return false
		end
	else
		State.Humanoid.Health = 0
		Player.CharacterAdded:Wait()
		task.wait(1)
	end

	return not Context.Cancelled
end

const CLOUD_BOOSTS = {
	"Cloud Boost",
	"Cloud Boost+",
}

const function FarmParticle(
	target,
	range,
	bucket,
	id,
	remove,
	collect,
	moving,
	cloud
)	
const root = State.Root
	const humanoid = State.Humanoid

	const range_sq = range * range
	const start = os.clock()

	local last, walking = root.Position	
local stuck = 0

	while true do
		if Context.Cancelled or Context.Cancelled2 or bucket and id and not bucket[id] then
			return false
		end

		const player_pos = root.Position
		const pos = if moving then target.Position else target

		const dx = pos.X - player_pos.X
		const dz = pos.Z - player_pos.Z
		const distance = dx * dx + dz * dz

		if distance < range_sq then
			if cloud then
				const now = os.time()
				for _, v in CLOUD_BOOSTS do
					const started = Remotes.GetBuffInfo(v)
					if started and now - started < 1 then
						cloud = nil
						break
					end
				end

				if not (walking and distance > 9) then
					walking = nil
					RunService.Heartbeat:Wait()
					continue
				end
			else
				if collect and id then
					Items.PreciseCollected[id] = true
				elseif remove and bucket and id then
					bucket[id] = nil
				end

				return true
			end
		end

		walking = true
		humanoid:Move(Vector3.new(dx, 0, dz).Unit, false)
		const dt = RunService.PreRender:Wait()

		if os.clock() - start > 0.2 and (root.Position - last).Magnitude < 0.1 then
			stuck += dt
			if stuck > 0.1 then
				return false
			end
		else
			last = root.Position
			stuck = 0
		end
	end
end

return {
	Move = Move,
	GummyLeave = GummyLeave,
	FarmParticle = FarmParticle,
}
end __DARKLUA_BUNDLE_MODULES.bj=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bj if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bj=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const Services = __DARKLUA_BUNDLE_MODULES.a()

const RunService = Services.RunService
const Player = Services.LocalPlayer

const WaitWhile = Services.WaitWhile
const Button = __DARKLUA_BUNDLE_MODULES.d()
.Button
const Move = __DARKLUA_BUNDLE_MODULES.bj().Move


const function claimhive(i)	
const hive = (workspace.Honeycombs:FindFirstChild(`Hive{i}`) )
	
if hive and not hive.Owner.Value then
		for _ = 1, 4 do
			if Player:FindFirstChild"Honeycomb"then
				return true
			end
			if hive.Owner.Value then
				break
			end

			if State.Humanoid.Health == 0 then
				Player.CharacterAdded:Wait()
				task.wait(1)
			end

			table.clear(State.Context)
			const platform = hive.Platform.Value

			if platform and Move(hive.patharrow.Base.Position, `Hive{i}`) then
				const text, color = Button("Hives", true, Player, platform)

				if text == "Claim Hive" and color ~= "Red" then
					Button("Hives", nil, Player, platform)

					WaitWhile(function()
						return not Player:FindFirstChild"Honeycomb"					
end, 4)

					if Player:FindFirstChild"Honeycomb"then
						return true
					end
				end
			end
		end
	end
	return false
end

return function()
	if _G.disable_hive then
		return
	end

	const hive_num = _G.hive
	local start, finish, step = 6, 1, -1
	
if hive_num then
		start, finish, step = 1, 6, 1
	end

	while not Player:FindFirstChild"Honeycomb"and RunService.Heartbeat:Wait() do
		if hive_num and claimhive(hive_num) then
			break
		end

		for i = start, finish, step do
			if Player:FindFirstChild"Honeycomb"or claimhive(i) then
				break
			end
		end

		if Player:FindFirstChild"Honeycomb"then
			break
		end
	end

	WaitWhile(function()
		return Player.SpawnPos.Value.Position.Y < 0
	end, 4)
end
end __DARKLUA_BUNDLE_MODULES.bk=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bk if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bk=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const Items = __DARKLUA_BUNDLE_MODULES.v().Items

const State = __DARKLUA_BUNDLE_MODULES.f()
const Context = State.Context

const Manager = __DARKLUA_BUNDLE_MODULES.g()
const EnabledTasks = Manager.EnabledTasks

const Player = __DARKLUA_BUNDLE_MODULES.a()
.LocalPlayer
const Listeners = __DARKLUA_BUNDLE_MODULES.e()
const FindField = __DARKLUA_BUNDLE_MODULES.i().Find

const Mobs = Items.Mob
const tracked_bosses= {}

const boss_keys= {
	["Coconut Crab (Lvl 12)"] = "CocoCrab",
	["King Beetle (Lvl 7)"] = "KingBeetle",
	["Stump Snail (Lvl 6)"] = "StumpSnail",
	["Tunnel Bear (Lvl 9)"] = "TunnelBear",
}
const partial_buckets= {
	Stick = Items.StickBug,
	Snowbear = Items.Snowbear,
	["Windy Bee"] = Items.WindyMob,
	["Commando Chick"] = Items.Commando,
}

const function find_bucket(name)	
for search, bucket in partial_buckets do
		if string.find(name, search, 1, true) then
			return bucket
		end
	end

	return nil
end

const function set_boss(key, model)
	Items[key] = model

	if key == "StumpSnail" then
		EnabledTasks.avoidsnail = if model then true else nil
	end
end

const function added(instance)
	if not instance:IsA"Model"then
		warn(instance.ClassName, instance:GetFullName())
		return
	end

	const name = instance.Name
	if name == "Mondo Chick (Lvl 8)" then
		Items.Mondo = instance
		EnabledTasks.avoidmondo = true

		if State.Task1 and EnabledTasks.mondo then
			Context.Cancelled = true
		elseif State.Task2 then
			Context.Cancelled2 = true
		end

		return
	end

	const key = boss_keys[name]
	if key then
		const target = instance:WaitForChild("Target", 2)
		if not target or not target:IsA"ObjectValue"or not instance.Parent or not State.Active then
			return
		end

		if target.Value == Player then
			tracked_bosses[instance] = key
			set_boss(key, instance)
		end

		return
	end

	const bucket = find_bucket(name)
	if bucket then
		bucket[instance] = true
		return
	end

	const vicious = string.find(name, "Vicious", 1, true) ~= nil
	const aphid = not vicious and string.find(name, "Aphid", 1, true) ~= nil

	if vicious or aphid then
		if aphid and not StateConfig.aphid then
			return
		end

		const root = instance:WaitForChild("HumanoidRootPart", 2)
		if not root or not root:IsA"BasePart"or not instance.Parent or not State.Active then
			return
		end

		const field = FindField(root.Position)
		if not field then
			return
		end

		if vicious then
			Items.Vicious = {
				Instance = instance,
				Gifted = string.find(name, "Gifted Vicious", 1, true) ~= nil,
				Lvl = tonumber(string.match(name, "%d+")) or 1,
				Field = field,
				Root = root,
			}

			EnabledTasks.vicious = StateConfig.vicious
			EnabledTasks.avoidvicious = true
		else
			Items.Aphid[instance] = { Field = field, Root = root }
			EnabledTasks.avoidaphid = true
		end
	else
		Mobs[instance] = true
		const t1 = State.Task1

		if t1 and t1.Name == "antchallenge" then
			Context.Cancelled = true
		end

		if
			StateConfig.avoid_mobs
			and (
				string.find(name, "Ladybug", 1, true)
				or string.find(name, "Rhino", 1, true)
				or name == "Spider (Lvl 4)"
				or string.find(name, "Mantis", 1, true)
				or string.find(name, "Scorpion", 1, true)
				or name == "Werewolf (Lvl 7)"
			)
		then
			const target = instance:WaitForChild("Target", 2)
			if target and target:IsA"ObjectValue"and instance.Parent and State.Active then
				const value = target.Value

				if value and value.Name == Player.Name then
					Manager.Cancel("avoidmobs", true, State.Task2, "Cancelled2", true)
				end
			end
		end
	end
end

const function removed(instance)
	const key = tracked_bosses[instance]
	const vicious = Items.Vicious

	if key then
		tracked_bosses[instance] = nil
		set_boss(key, nil)
	elseif Items.Mondo == instance then
		Items.Mondo = nil
		EnabledTasks.avoidmondo = nil
	elseif vicious and vicious.Instance == instance then
		Items.Vicious = nil
		EnabledTasks.avoidvicious = nil
		EnabledTasks.vicious = nil
	elseif Items.Aphid[instance] then
		Items.Aphid[instance] = nil
		if not next(Items.Aphid) then
			EnabledTasks.avoidaphid = nil
		end
	elseif Mobs[instance] then
		Mobs[instance] = nil
	elseif instance:IsA"Model"then
		const bucket = find_bucket(instance.Name)

		if bucket then
			bucket[instance] = nil
		end
	end
end

const monsters = workspace.Monsters
Listeners.Add("monsters1", monsters.ChildAdded:Connect(added))
Listeners.Add("monsters2", monsters.ChildRemoved:Connect(removed))

for _, instance in monsters:GetChildren() do
	task.spawn(added, instance)
end

return true
end __DARKLUA_BUNDLE_MODULES.bl=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bl if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bl=v end return v.c end end do local function __modImpl()
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const Items = __DARKLUA_BUNDLE_MODULES.v().Items
const Listeners = __DARKLUA_BUNDLE_MODULES.e()

const State = __DARKLUA_BUNDLE_MODULES.f()
const Context = State.Context

const Manager = __DARKLUA_BUNDLE_MODULES.g()
const EnabledTasks = Manager.EnabledTasks
const Cancel = Manager.Cancel
const CancelTask2 = Manager.CancelTask2

const avoid = Items.Avoid
const guiding = Items.Guiding
const fuzzbombs = Items.Fuzzbomb

const clock = os.clock
const task_delay = task.delay
local last_cancel = clock() - 10

const function added(instance)
	if not instance:IsA"BasePart"and not instance:IsA"Folder"then
		warn(instance.ClassName, instance:GetFullName())
		return
	end

	const name = instance.Name
	if name == "WarningDisk" then
		if instance.Size.X == 10 then
			avoid[instance.Position] = 8

			if State.Status == "farm" then
				const now = clock()
				if now - last_cancel > 1 then
					last_cancel = now
					Context.Cancelled2 = true
				end
			end
		end
	elseif name == "Guiding Star" then
		guiding[instance] = {}
		Cancel("guiding", StateConfig.guiding, State.Task1, "Cancelled", true)
	elseif name == "DustBunnyInstance" and StateConfig.fuzzbombs then
		const plane = instance:WaitForChild("Plane", 2)

		if plane and plane:IsA"BasePart"and instance.Parent and State.Active then
			fuzzbombs[instance] = {
				Plane = plane,
			}

			EnabledTasks.fuzzbombs = true
			CancelTask2"fuzzbombs"		
end
	end
end

const function removed(instance)
	if not instance:IsA"BasePart"and not instance:IsA"Folder"then
		warn(instance.ClassName, instance:GetFullName())
		return
	end

	const name = instance.Name
	if name == "WarningDisk" then
		if instance.Size.X == 10 then
			const pos = instance.Position
			task_delay(2, function()
				avoid[pos] = nil
			end)
		end
	elseif name == "Guiding Star" then
		guiding[instance] = nil
	elseif name == "DustBunnyInstance" then
		fuzzbombs[instance] = nil
	end
end

const particles = workspace.Particles
Listeners.Add("particles1", particles.ChildAdded:Connect(added))
Listeners.Add("particles2", particles.ChildRemoved:Connect(removed))
return true
end __DARKLUA_BUNDLE_MODULES.bm=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bm if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bm=v end return v.c end end do local function __modImpl()
const State = __DARKLUA_BUNDLE_MODULES.f()
const Events = __DARKLUA_BUNDLE_MODULES.d()
.Events

const StateHooks = __DARKLUA_BUNDLE_MODULES.v()const Hooks = StateHooks.List
const Items = StateHooks.Items

const func = getconnections(Events.ReceiveAlert.OnClientEvent)[1].Function
local original

const function on_event(text, ...)	
if text == "The Gummy Bee wants Gumdrops" then
		Items.GummyBee = os.clock()

		task.spawn(function()
			const root = State.Root
			const claimer = workspace.Toys:FindFirstChild"Gummy Bee Claimer"			
const platform = if claimer then claimer:FindFirstChild"Platform"else nil

			if platform and platform:IsA"BasePart"then
				while (root.Position - platform.Position).Magnitude < 50 do
					task.wait(1)
				end
			end

			Items.GummyBee = nil
		end)
	end

	return original(text, ...)
end

if func then
	original = hookfunction(func, newcclosure(on_event))
	Hooks[func] = true
end
return true
end __DARKLUA_BUNDLE_MODULES.bn=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bn if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bn=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

const StateHooks = __DARKLUA_BUNDLE_MODULES.v()
const Hooks = StateHooks.List
const KillTimes = StateHooks.Items.KillTime

const Events = __DARKLUA_BUNDLE_MODULES.d()
.Events
const func = getconnections(Events.ServerMonsterEvent.OnClientEvent)[1].Function
local original
const function on_event(data, ...)	
const action = data.Action

	if action == "Kill" then
		

		












const spawner = data.Spawner
		const kill_time = data.KillTime

		if spawner and kill_time then
			KillTimes[spawner] = kill_time
		end
	elseif action == "Damage" and StateConfig.hide_main then
		return
	end

	return original(data, ...)
end

if func then
	original = hookfunction(func, newcclosure(on_event))
	Hooks[func] = true
end

return true
end __DARKLUA_BUNDLE_MODULES.bo=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bo if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bo=v end return v.c end end do local function __modImpl()
const Context = __DARKLUA_BUNDLE_MODULES.f()
.Context
const Hooks = __DARKLUA_BUNDLE_MODULES.v().List

const func = __DARKLUA_BUNDLE_MODULES.d()
.CameraTools.DisablePlayerMovement
local original
const function on_event()
	Context.Cancelled = true
	return original()
end

if func then
	original = hookfunction(func, newcclosure(on_event))
	Hooks[func] = true
end
return true
end __DARKLUA_BUNDLE_MODULES.bp=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bp if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bp=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const Player = __DARKLUA_BUNDLE_MODULES.a()
.LocalPlayer

const State = __DARKLUA_BUNDLE_MODULES.f()
const Context = State.Context

const Field = __DARKLUA_BUNDLE_MODULES.i()const FieldNames = Field.FieldNames
const FindField = Field.Find

const StateHooks = __DARKLUA_BUNDLE_MODULES.v()
const Hooks = StateHooks.List
const Items = StateHooks.Items

const EnabledTasks = Manager.EnabledTasks
const CancelTask1 = Manager.CancelTask1
const CancelTask2 = Manager.CancelTask2

const Showers = Items.Shower
const Bubbles = Items.Bubble
const CogSaws = Items.CogSaw
const Flames = Items.Flame

const CrabCoconuts = Items.CrabCoconut
const ComboCoconuts = Items.ComboCoconut
const Coconuts = Items.Coconut

const Precise = Items.Precise
const PreciseGroup = Items.PreciseGroup

const Fields = Items.Field
const server_time = workspace.ServerTime
const clock = os.clock

const Events = __DARKLUA_BUNDLE_MODULES.d()
.Events
const func = getconnections(Events.LocalFX.OnClientEvent)[1].Function
local original
const IGNORED = {
	AquaWave = true,
	BeamShot = true,
	BubbleBloatCollect = true,
	CCRocket = true,
	CCRocketCrosshairs = true,
	CCRocketCrosshairsOld = true,
	DiamondDrain = true,
	EggShield = true,
	FallingCoal = true,
	FallingSnowflake = true,
	FieldRectPulses = true,
	GoldenRake = true,
	GummyStar = true,
	Gummyball = true,
	HoneyHammer = true,
	InspireStar = true,
	JellyBeanToss = true,
	KickableCoconut = true,
	KickedComboCoconut = true,
	LocalFlames = true,
	MechsquitoShot = true,
	OrbExplode = true,
	PartyPopper = true,
	PetalShuriken = true,
	PluckedPetal = true,
	PopStar = true,
	PorcelainDipperAbility = true,
	PuffshroomSporeThrow = true,
	RectPulse = true,
	RingPulse = true,
	ScorchingStar = true,
	SnowballThrow = true,
	SnowflakeBreeze = true,
	SpotlightBeam = true,
	StarSaw = true,
	StarShowerGuide = true,
	StickerTokenBeam = true,
	SweepArch = true,
	WaterRipple = true,
}



const function is_hidden(name)	
return StateConfig.hide_particles and not StateConfig.hide_particles_bl[name]
end

const function on_event(name, t)	
if name == "FallingStar" or name == "BeesmasLightsFallingStar" then
		const data = t 
		
if data.Target == Player and StateConfig.showers then
			const now = clock()
			Showers[data.Pos] = {
				Start = now,
				End = now + 2,
			}

			EnabledTasks.showers = true
			CancelTask2"showers"		
end

		if is_hidden"Showers"then
			return
		end
	elseif name == "PluckedPetal" then
		const data = t 
		
if (StateConfig.petals or StateConfig.blooms or StateConfig.quest_petals) and FieldNames[data.ZoneName] then
			local bucket = Fields[data.ZoneName] 			
bucket.Petal[data.GoalPos] = clock() + data.Duration

			EnabledTasks.petals = true
			CancelTask2"petals"		
end

		if is_hidden"Petals"then
			return
		end
	elseif name == "Bubble" then
		const data = t 		
const action = data.Action

		if action == "Pop" then
			Bubbles[data.ID] = nil
		elseif
			action == "Spawn"
			and (StateConfig.bubbles or StateConfig.pop_star or StateConfig.face_bubbles or StateConfig.face_gbubbles)
		then
			Bubbles[data.ID] = {
				Position = data.Pos,
				Gold = data.Gold,
			}

			EnabledTasks.bubbles = true
			CancelTask2"bubbles"		
end

		if is_hidden"Bubbles"then
			return
		end
	elseif name == "CogSawProjectile" then
		const data = t 
		
const cog_saw = {
			Start = data.Pos1,
			EndPos = data.Pos2,
			End = clock() + (data.EndTime - server_time.Value),
		}

		CogSaws[cog_saw] = true
		const t1 = State.Task1

		if State.Status == "farm" and t1 and t1.Name == "rbc" then
			Context.Cancelled2 = true
		end
	elseif name == "FallingCoconut" then
		const data = t 		
const radius = data.Radius

		if data.Target == Player or data.Combo then
			if radius == 20 then
				CrabCoconuts[data.Pos] = {
					Start = clock(),
					End = clock() + data.FallDuration,
				}

				if State.Status == "farm" then
					Context.Cancelled2 = true
				end
			elseif radius == 13 and data.Friendly then
				if data.Points and StateConfig.combo then
					ComboCoconuts[data.Pos] = {
						End = clock() + data.Dur,
						Points = data.Points,
					}

					EnabledTasks.combo = true
					if StateConfig.combo_field then
						EnabledTasks.combococonutfield = true
						CancelTask1"combococonutfield"					
else
						CancelTask2"combo"					
end
				elseif StateConfig.coconuts or StateConfig.convert_coconut_stand then
					Coconuts[data.Pos] = {
						Start = clock(),
						End = clock() + data.Dur,
					}

					EnabledTasks.coconuts = true
					CancelTask2"coconuts"				
end
			end
		end

		if radius ~= 20 and is_hidden(data.Combo and "Combo Coconuts" or "Coconuts") then
			return
		end
	elseif name == "PrecisionPopUp" then
		const data = t 
		
if data.Player ~= Player or is_hidden"Precise Targets"then
			return
		end
	elseif name == "LocalTargetPracticeBeam" then
		const data = t 		
const action = data.Action

		if action == "Make" then
			if
				data.Player == Player
				and (
					StateConfig.precise
					or StateConfig.precise_mark
					or StateConfig.convert_precise_stand
					or StateConfig.xflame
				)
			then
				local pos = data.Pos
				local field = FindField(pos)

				if field then
					local id = data.ID
					PreciseGroup[id] = data.FEID

					Precise[id] = {
						Field = field,
						Position = pos,
						End = clock() + 2.5,
						Mark = data.Mark,
					}

					EnabledTasks.precise = true
					EnabledTasks.preciseavoid = true
					CancelTask2"preciseavoid"				
end
			end

			if data.Player ~= Player or is_hidden"Precise Targets"then
				return
			end
		elseif action == "Touch" then
			const target = Precise[data.ID]
			if target then
				target.Touched = true
			end

			if is_hidden"Precise Targets"then
				return
			end
		elseif action == "TurnPurple" and is_hidden"Precise Targets"then
			return
		end
	elseif name == "LocalFlames" then
		const data = t 
		
if data.PID == Player.UserId and (StateConfig.flames or StateConfig.scorching or StateConfig.face_fires) then
			const id = data.P
			const flame = Flames[id]
			const end_time = clock() + math.min(data.T, 12)

			if not flame then
				Flames[id] = {
					Active = true,
					Position = id,

					Dark = data.D,
					End = end_time,
				}

				EnabledTasks.flames = true
				if StateConfig.scorching then
					CancelTask2"xflame"				
end
				CancelTask2"flames"			
else
				flame.Active = true
				flame.Dark = data.D
				flame.End = end_time
			end
		end

		if is_hidden"Flames"then
			return
		end
	elseif name == "PuffshroomSporeThrow" and StateConfig.puffs_enabled then
		
		
	

























































elseif name == "MythicMeteor" then
		
		
	









elseif name == "Triangulate" then
		
	elseif IGNORED[name] then
		return
	end

	return original(name, t)
end

if func then
	original = hookfunction(func, newcclosure(on_event))
	Hooks[func] = true
end
return true
end __DARKLUA_BUNDLE_MODULES.bq=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bq if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bq=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

const FindField = __DARKLUA_BUNDLE_MODULES.i().Find

const StateHooks = __DARKLUA_BUNDLE_MODULES.v()
const Hooks = StateHooks.List
const Items = StateHooks.Items

const Fields = Items.Field
const TokensIdMap = Items.TokensIdMap

const clock = os.clock
const strmatch = string.match




const icon_id_cache

= {}

const buff_tokens= {
	["rbxassetid://1629649299"] = "Focus",
	["rbxassetid://1472256444"] = "Baby Love",
	["rbxassetid://4097473201"] = "Dark Heat",
	["http://www.roblox.com/asset/?id=253828517"] = "Melody",
	["http://www.roblox.com/asset/?id=4528208186"] = "Flame Fuel",
	["rbxassetid://8173559749"] = "Precision",
	["rbxassetid://1442859163"] = "Red Boost",
	["rbxassetid://1442863423"] = "Blue Boost",
}

const Events = __DARKLUA_BUNDLE_MODULES.d()
.Events
const func = getconnections(Events.CollectibleEvent.OnClientEvent)[1].Function
local original
const function on_event(name, t)	
if name == "Spawn" then
		const data = t 		
const dur, pos, id, icon = data.Dur, data.Pos, data.ID, data.Icon
		const rainbow = data.Rainbow

		if not dur or not pos or not id or not icon then
			return original(name, data)
		end

		const field = FindField(pos) or "None"
		const field_bucket = Fields[field]

		if field_bucket then
			local bucket1			
local bucket2
			
if icon == "rbxassetid://1472135114" or icon == "rbxassetid://2028574353" then
				const target_bucket = field_bucket.TreatToken
				target_bucket[id] = pos
				bucket1 = target_bucket
			elseif icon == "rbxassetid://1629547638" then
				const target_bucket = field_bucket.TokenLink
				target_bucket[id] = pos
				bucket1 = target_bucket
			else
				const buff_name = buff_tokens[icon]
				if buff_name then
					const target_bucket = field_bucket.BuffToken
					target_bucket[id] = { Pos = pos, Name = buff_name }
					bucket1 = target_bucket
				else
					local asset_id = icon_id_cache[icon]
					if asset_id == nil then
						const match = strmatch(icon, "%d+")
						asset_id = if match then tonumber(match) else nil
						icon_id_cache[icon] = asset_id
					end

					if rainbow then
						const prio_bucket = field_bucket.PriorityToken
						const loot_bucket = field_bucket.PriorityTokenLoot
						prio_bucket[id] = pos
						loot_bucket[id] = pos
						bucket1 = prio_bucket
						bucket2 = loot_bucket
					
					






else
						const token_bucket = field_bucket.Token
						token_bucket[id] = pos
						bucket1 = token_bucket
					end
				end
			end

			TokensIdMap[id] = {
				End = clock() + dur,
				Bucket1 = bucket1,
				Bucket2 = bucket2,
			}
		end

		if not StateConfig.hide_tokens or StateConfig.hide_honey_tokens and icon ~= "rbxassetid://1472135114" then
			return original(name, data)
		end
	elseif name == "Collect" then
		const data = t 		
const id = data.ID
		const token = TokensIdMap[id]

		if token then
			TokensIdMap[id] = nil
			token.Bucket1[id] = nil

			const bucket2 = token.Bucket2
			if bucket2 then
				bucket2[id] = nil
			end
		end
	end

	if name ~= "Spawn" then
		return original(name, t)
	end
end

if func then
	original = hookfunction(func, newcclosure(on_event))
	Hooks[func] = true
end
return true
end __DARKLUA_BUNDLE_MODULES.br=function()local v=__DARKLUA_BUNDLE_MODULES.cache.br if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.br=v end return v.c end end do local function __modImpl()
const Items = __DARKLUA_BUNDLE_MODULES.v().Items
const Listeners = __DARKLUA_BUNDLE_MODULES.e()
const Tasks = __DARKLUA_BUNDLE_MODULES.B()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const Player = Services.LocalPlayer

const expire_buckets = {
	Items.Shower,
	Items.CrabCoconut,
	Items.ComboCoconut,
	Items.Coconut,
	
}


Listeners.Add("antiafk", Player.Idled:Connect(function()
	Services.VirtualUser:ClickButton2(Vector2.new())
end))

Tasks.Add("items", function()
	const clock = os.clock
	const wait = task.wait
	const min = math.min
	const clamp = math.clamp

	const duped_id_map = Items.DupedIdMap
	const tokens_id_map = Items.TokensIdMap
	const fields = Items.Field

	const precise = Items.Precise
	const precise_group = Items.PreciseGroup
	const precise_collected = Items.PreciseCollected

	const flames = Items.Flame
	const cog_saws = Items.CogSaw

	while true do
		const now = clock()
		local nextwake = 1

		for pos, flame in flames do
			const remaining = flame.End - now

			if remaining <= 0 then
				flames[pos] = nil
			elseif remaining <= 1 then
				flame.Active = false
				nextwake = min(nextwake, remaining)
			else
				nextwake = min(nextwake, remaining - 1)
			end
		end

		for id, data in tokens_id_map do
			const remaining = data.End - now

			if remaining <= 0 then
				tokens_id_map[id] = nil
				data.Bucket1[id] = nil

				const bucket2 = data.Bucket2
				if bucket2 then
					bucket2[id] = nil
				end
			else
				nextwake = min(nextwake, remaining)
			end
		end

		for id, data in precise do
			const remaining = data.End - now

			if remaining <= 0 then
				precise[id] = nil
				precise_group[id] = nil
				precise_collected[id] = nil
			else
				nextwake = min(nextwake, remaining)
			end
		end

		for id, token in duped_id_map do
			const remaining = token.End - now

			if remaining <= 0 then
				duped_id_map[id] = nil
				token.Bucket[id] = nil
			else
				nextwake = min(nextwake, remaining)
			end
		end

		for _, bucket in expire_buckets do
			for pos, data in bucket do
				const remaining = data.End - now

				if remaining <= 0 then
					bucket[pos] = nil
				else
					nextwake = min(nextwake, remaining)
				end
			end
		end

		for data in cog_saws do
			const remaining = data.End - now

			if remaining <= 0 then
				cog_saws[data] = nil
			else
				nextwake = min(nextwake, remaining)
			end
		end

		for _, data in fields do
			const petals = data.Petal
			for pos, end_time in petals do
				const remaining = end_time - now

				if remaining <= 0 then
					petals[pos] = nil
				else
					nextwake = min(nextwake, remaining)
				end
			end
		end

		wait(clamp(nextwake, 0.05, 1))
	end
end)
__DARKLUA_BUNDLE_MODULES.bl()
__DARKLUA_BUNDLE_MODULES.bm()
__DARKLUA_BUNDLE_MODULES.bn()
__DARKLUA_BUNDLE_MODULES.bo()
__DARKLUA_BUNDLE_MODULES.bp()
__DARKLUA_BUNDLE_MODULES.bq()
__DARKLUA_BUNDLE_MODULES.br()


return true
end __DARKLUA_BUNDLE_MODULES.bs=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bs if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bs=v end return v.c end end do local function __modImpl()
const suffixes = { "k", "M", "B", "T", "Qd", "Qn", "Sx", "Sp", "O", "N" }

const function FormatNum(num)	
num = math.round(num)

	if num == 0 then
		return "0"
	end

	local magnitude = math.abs(num)
	if magnitude < 1000 then
		return tostring(num)
	end

	local i = 0
	while magnitude >= 1000 do
		i += 1
		magnitude /= 1000
	end

	const sign = if num < 0 then "-" else ""
	const truncated = math.floor(magnitude * 100) / 100
	return `{sign}{truncated}{suffixes[i] or "?"}`
end

const function FormatTime(seconds)	
return string.format(
		"%02i:%02i:%02i",
		math.floor(seconds / 3600),
		math.floor(seconds / 60) % 60,
		math.floor(seconds) % 60
	)
end

return {
	FormatNum = FormatNum,
	FormatTime = FormatTime,
}
end __DARKLUA_BUNDLE_MODULES.bt=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bt if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bt=v end return v.c end end do local function __modImpl()
const Player = __DARKLUA_BUNDLE_MODULES.a()
.LocalPlayer
const Tasks = __DARKLUA_BUNDLE_MODULES.B()

const Config = __DARKLUA_BUNDLE_MODULES.h()const GetUpdateEvent = Config.GetUpdateEvent
const OnChange = Config.OnChange

const format = __DARKLUA_BUNDLE_MODULES.bt()
const FormatNum = format.FormatNum
const FormatTime = format.FormatTime

const uptime = GetUpdateEvent"uptime"
const server_uptime = GetUpdateEvent"server_uptime"
const session_honey = GetUpdateEvent"session_honey"
const honey_per_hour = GetUpdateEvent"honey_per_hour"

if not uptime or not server_uptime or not session_honey or not honey_per_hour then
	return false
end

const honey = Player.CoreStats.Honey
const server_time = workspace.ServerTime

local honey_start = honey.Value
local start = os.clock()

Tasks.Add("home", function()
	while true do
		const elapsed = os.clock() - start
		const gained = honey.Value - honey_start

		uptime(`Uptime: {FormatTime(elapsed)}`)
		server_uptime(`Server Uptime: {FormatTime(server_time.Value)}`)
		session_honey(`Session Honey: {FormatNum(gained)}`)
		honey_per_hour(`Honey Per Hour: {FormatNum(gained / math.max(elapsed, 1) * 3600)}`)
		task.wait(1)
	end
end)

OnChange("reset_stats", function()
	start = os.clock()
	honey_start = honey.Value
end)

return true
end __DARKLUA_BUNDLE_MODULES.bu=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bu if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bu=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Tasks = __DARKLUA_BUNDLE_MODULES.B()
const Manager = __DARKLUA_BUNDLE_MODULES.g()

const Config = __DARKLUA_BUNDLE_MODULES.h()
const StateConfig = Config.State

const State = __DARKLUA_BUNDLE_MODULES.f()
const Context = State.Context

const Remotes = __DARKLUA_BUNDLE_MODULES.d()
const SecureCall = Remotes.SecureCall

const LocalCollect = Remotes.LocalCollect
const ClickManager = Remotes.ClickManager

const function autofarm(value)
	Context.Cancelled = true

	if type(value) == "boolean" then
		Manager.Cancel("sprinklers", value, State.Task2, "Cancelled2", true)
	end

	if value and not Tasks.Get"autodig"then
		Tasks.Add("autodig", function()
			while true do
				if State.StopDig then
					task.wait(0.1)
					continue
				end

				SecureCall(LocalCollect.Run, ClickManager)
				const t = SecureCall(LocalCollect.GetCollectorCooldown, ClickManager)
				task.wait(t)
			end
		end)
	elseif not value then
		Tasks.Cancel"autodig"	
end
end

Config.OnChange("autofarm", autofarm)
autofarm(StateConfig.autofarm)

return true
end __DARKLUA_BUNDLE_MODULES.bv=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bv if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bv=v end return v.c end end do local function __modImpl()
const UpdateConfigLabels = __DARKLUA_BUNDLE_MODULES.W()
UpdateConfigLabels()
return true
end __DARKLUA_BUNDLE_MODULES.bw=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bw if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bw=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

const State = __DARKLUA_BUNDLE_MODULES.f()
const Context = State.Context

const Manager = __DARKLUA_BUNDLE_MODULES.g()
const EnabledTasks = Manager.EnabledTasks
const Queue = Manager.Queue
const Fallback = Manager.Fallback

const IsPlayerFrozen = __DARKLUA_BUNDLE_MODULES.d()
.IsPlayerFrozen
const Tasks = __DARKLUA_BUNDLE_MODULES.B()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const Player = Services.LocalPlayer
const RunService = Services.RunService

const TASK_ERROR_INTERVAL = 1
const last_task_error= {}

const function should_skip(skip_conditions)	for _, v in skip_conditions do
		if Context[v] then
			return true
		end
	end

	return false
end

const function running()	
return State.Active and StateConfig.autofarm and State.Humanoid.Health > 0
end

const function run_task(data, fallback)	
Context.Cancelled = nil
	Context.Cancelled2 = nil

	if fallback then
		State.Task2 = data
		const prio = Manager.Priorities.movetofield

		if prio and data.Priority > prio then
			State.Status = "farm"
		end
	else
		State.Task1 = data
		State.Task2 = nil
	end

	const ok, result = pcall(data.FN, Context)
	State.Status = nil

	if fallback then
		State.Task2 = nil
		Context.Priority = nil
	end

	if ok then
		return result
	end

	const now = os.clock()
	const last = last_task_error[data.Name]

	if not last or now - last >= TASK_ERROR_INTERVAL then
		last_task_error[data.Name] = now

		const notify = State.Notify		
notify(`Task Error: {data.Name}`, tostring(result), { Type = "error" })
	end

	return nil
end

const function run_fallback()	
for _, data in Fallback do
		if not running() or Context.Cancelled then
			return false
		end

		if
			EnabledTasks[data.Name]
			and not (data.SkipConditions and should_skip(data.SkipConditions))
			and not run_task(data, true)
		then
			return false
		end
	end
	return true
end

const function Farm(task_context)	
table.clear(Context)

	if task_context then
		for k, v in task_context do
			Context[k] = v
		end
	end

	return run_fallback()
end

const function Start()
	Tasks.Add("farm", function()
		while RunService.Heartbeat:Wait() do
			if State.Humanoid.Health == 0 then
				Player.CharacterAdded:Wait()
				task.wait(1)
				continue
			end

			if running() then
				table.clear(Context)

				for _, data in Queue do
					if not running() then
						break
					end

					if
						EnabledTasks[data.Name]
						and (data.Name == "menus" or not IsPlayerFrozen())
						and not (data.SkipConditions and should_skip(data.SkipConditions))
					then
						
						const result = run_task(data, false)
						if result == "farm" then run_fallback() end
						State.Task1 = nil
						

						if not result or Context.Cancelled then
							break
						end
					end
				end
			else
				task.wait(0.05)
			end
		end
	end)
end

return {
	Farm = Farm,
	Start = Start,
}
end __DARKLUA_BUNDLE_MODULES.bx=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bx if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bx=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Manager = __DARKLUA_BUNDLE_MODULES.g()

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

const State = __DARKLUA_BUNDLE_MODULES.f()
const Context = State.Context

const Items = __DARKLUA_BUNDLE_MODULES.v().Items
const Sprouts = Items.Sprout

const Services = __DARKLUA_BUNDLE_MODULES.a()
const Lighting = Services.Lighting
const RunService = Services.RunService
const Player = Services.LocalPlayer
const WaitWhile = Services.WaitWhile

const Remotes = __DARKLUA_BUNDLE_MODULES.d()
const IsMobReady = Remotes.IsMobReady
const Cache = Remotes.Cache

const Field = __DARKLUA_BUNDLE_MODULES.i()
const FindField = Field.Find
const SetField = Field.Set

const Movement = __DARKLUA_BUNDLE_MODULES.bj()
const Pathfind = __DARKLUA_BUNDLE_MODULES.bi().Pathfind

const Farm = __DARKLUA_BUNDLE_MODULES.bx().Farm
const Config = __DARKLUA_BUNDLE_MODULES.h()

local plant_amount_left = 0
local current_sprout
local current_data

const function update_amount_label()
	const update = Config.GetUpdateEvent"sprouts_left"	
if update then
		update(`Amount Left: {plant_amount_left}`)
	end
end

Config.OnChange("sprouts_amount", function(value)
	if type(value) == "number" and value >= 0 and value % 1 == 0 then
		plant_amount_left = value
		update_amount_label()
	end
end)

const function get_sprout_amount()
	local amount = 0
	for _ in Sprouts do
		amount += 1
	end
	return amount
end

const function sprout_in_field(field)	
for _, data in Sprouts do
		if data.Field == field then
			return true
		end
	end
	return false
end

const function farm_sprout(instance, data, planted_by_me)	
SetField(data.Field, true)

	while not Context.Cancelled and instance.Parent and RunService.Heartbeat:Wait() do
		Farm()
	end

	if Context.Cancelled then
		return false
	end

	Items.SproutLooting = true
	Context.Priority = 0

	local start = os.clock()
	local last_farmed, planted

	const options= {
		Loot = true,
	}

	while not Context.Cancelled and os.clock() - start < 20 and RunService.Heartbeat:Wait() do
		if State.Humanoid.Health == 0 then
			Context.Cancelled = nil
			Player.CharacterAdded:Wait()
			task.wait(1)
			continue
		end

		if not planted_by_me or StateConfig.sprouts_collect then
			if Farm(options) then
				last_farmed = os.clock()
			end

			if last_farmed and os.clock() - last_farmed > 1.5 then
				break
			end
		end

		if planted then
			for i, data_new in Sprouts do
				if data_new.Field == data.Field then
					Items.SproutLooting = nil
					current_sprout = i
					current_data = data_new

					const console = State.Console					
console.Status(nil, "Farming", data_new.RarityName, "Sprout in", data_new.Field)
					return farm_sprout(i, data_new, true)
				end
			end
		end

		if
			StateConfig.sprouts_plant
			and StateConfig.field == data.Field
			and plant_amount_left > 0
			and (data.Field ~= "Stump Field" or not IsMobReady"StumpSnail")
			and (data.Field ~= "Coconut Field" or not IsMobReady"CoconutCrab")
			and (data.Field ~= "Mountain Top Field" or not Items.Mondo)
			and (not StateConfig.sprouts_plant_day and not StateConfig.sprouts_plant_night or StateConfig.sprouts_plant_night and (Lighting.ClockTime >= 19 or Lighting.ClockTime <= 5) or StateConfig.sprouts_plant_day and Lighting.ClockTime < 19 and Lighting.ClockTime > 5)
			and not sprout_in_field(data.Field)
		then
			const cache = Cache()
			const last = cache.PlayerActiveTimes["Magic Bean"]
			const amount = cache.Eggs.MagicBean

			if amount and amount > 0 and (not last or os.time() - last > 5) then
				plant_amount_left -= 1
				update_amount_label()
				

				Remotes.Event.PlayerActivesCommand{
					Name = "Magic Bean",
				}
				
const console = State.Console				
console.Log("Planting sprout in", data.Field)

				start = os.clock()
				last_farmed = nil
				planted = true
			end
		end
	end

	Items.SproutLooting = nil
	return true
end

const function plant_sprout()	
const data = Cache()
	const magic_beans = data.Eggs.MagicBean
	local amount = get_sprout_amount()

	if magic_beans and magic_beans > 0 then
		const console = State.Console		
console.Status(nil, "Planting sprout in", StateConfig.field)
		SetField(StateConfig.field)

		if FindField(State.Root.Position) ~= StateConfig.field then
			if not Movement.GummyLeave() then
				return false
			end

			if not Pathfind(State.FieldPosition, StateConfig.field) then
				return false
			end
		end

		const last = data.PlayerActiveTimes["Magic Bean"]
		if last and os.time() - last < 5 then
			WaitWhile(function()
				return not Context.Cancelled and get_sprout_amount() <= amount
			end, 5)

			if Context.Cancelled then
				return false
			end

			if get_sprout_amount() > amount then
				return true
			end
		end

		plant_amount_left -= 1
		update_amount_label()

		Remotes.Event.PlayerActivesCommand{
			Name = "Magic Bean",
		}
		
WaitWhile(function()
			return not Context.Cancelled and get_sprout_amount() <= amount
		end, 5)

		if Context.Cancelled then
			return false
		end

		if get_sprout_amount() > amount then
			return true
		end
	end

	return true
end

Manager.Add("sprouts", function(context)
	if not next(Sprouts) then
		Manager.EnabledTasks.sprouts = nil
		return true
	end

	if current_sprout and not current_sprout.Parent then
		current_sprout = nil
		current_data = nil
		Items.SproutCurrentRarity = nil
	end

	const old = current_sprout ~= nil
	if not old then
		local id
		local nearest, nearestd
		const start_pos = State.Root.Position

		for i, data in Sprouts do
			const field = data.Field
			const rarity = data.Rarity

			if
				(field == StateConfig.field or not StateConfig.sprouts_rarity_bl[data.RarityName])
				and not (
					field ~= StateConfig.field and StateConfig.sprouts_fields_bl[field]
					or field == "Stump Field" and IsMobReady"StumpSnail"					
or field == "Coconut Field" and IsMobReady"CoconutCrab"					
or field == "Mountain Top Field" and Items.Mondo
				)
			then
				const pos = data.Pos
				const dx = pos.X - start_pos.X
				const dz = pos.Z - start_pos.Z
				const distance = dx * dx + dz * dz

				if not nearest or not nearestd or rarity > nearest.Rarity or distance < nearestd then
					id = i
					nearest = data
					nearestd = distance
				end
			end
		end

		if id and nearest then
			current_sprout = id
			current_data = nearest
			Items.SproutCurrentRarity = nearest.Rarity
		end
	end

	const sprout = current_sprout
	const data = current_data

	if not sprout or not data then
		if
			StateConfig.sprouts_plant
			and plant_amount_left > 0
			and (StateConfig.field ~= "Stump Field" or not IsMobReady"StumpSnail")
			and (StateConfig.field ~= "Coconut Field" or not IsMobReady"CoconutCrab")
			and (StateConfig.field ~= "Mountain Top Field" or not Items.Mondo)
			and (
				not StateConfig.sprouts_plant_day and not StateConfig.sprouts_plant_night
				or StateConfig.sprouts_plant_night and (Lighting.ClockTime >= 19 or Lighting.ClockTime <= 5)
				or StateConfig.sprouts_plant_day and Lighting.ClockTime < 19 and Lighting.ClockTime > 5
			)
		then
			return plant_sprout()
		end

		return true
	end

	if old then
		
		const console = State.Console		
console.Status(nil, "Farming", data.RarityName, "Sprout in", data.Field)
	end

	return farm_sprout(sprout, data)
end)
return nil
end __DARKLUA_BUNDLE_MODULES.by=function()local v=__DARKLUA_BUNDLE_MODULES.cache.by if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.by=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const Items = __DARKLUA_BUNDLE_MODULES.v().Items
const GetBuffInfo = __DARKLUA_BUNDLE_MODULES.d()
.GetBuffInfo

Manager.Add("interrupt", function(context)
	const farming_field = State.FarmingField
	const root = State.Root

	if not farming_field or (root.Position - farming_field.Position).Magnitude > 200 then
		return true
	end

	if
		StateConfig.scorching and (Items.Scorching and Items.Scorching >= 26 or GetBuffInfo"Scorching Star Aura")
		or StateConfig.pop_star and GetBuffInfo"Pop Star Aura"		or StateConfig.gummy_star and GetBuffInfo"Gummy Star Aura"	
then
		context.Passive = true
		return true
	end

	return true
end)
return nil
end __DARKLUA_BUNDLE_MODULES.bz=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bz if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bz=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const Field = __DARKLUA_BUNDLE_MODULES.i()
const State = __DARKLUA_BUNDLE_MODULES.f()

Manager.Add("setfield", function()
	const field = StateConfig.field

	if field ~= State.FieldName then
		Field.Set(field, true, true)
	end

	const console = State.Console	
console.Status(true, `Farming {field}`)
	return "farm"
end)

Manager.EnabledTasks.setfield = true
return true
end __DARKLUA_BUNDLE_MODULES.bA=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bA if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bA=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()
local _=__DARKLUA_BUNDLE_MODULES.h()
.State

const State = __DARKLUA_BUNDLE_MODULES.f()
const Context = State.Context

const Remotes = __DARKLUA_BUNDLE_MODULES.d()
const Shops = __DARKLUA_BUNDLE_MODULES.a1()
const Move = __DARKLUA_BUNDLE_MODULES.bj().Move

const ShopMap = {
	["Gummy Mask"] = Shops.GummyBearShop,
Gummyballer=Shops.GummyBearShop,
	["Bubble Mask"] = Shops.BlueHQ,
	["Tide Popper"] = Shops.BlueHQ,
	["Fire Mask"] = Shops.RedHQ,
	["Dark Scythe"] = Shops.RedHQ,
	["Diamond Mask"] = Shops.DiamondMaskShop,
	["Demon Mask"] = Shops.LavaShop,
	["Honey Mask"] = Shops.MasterRoomShop,
	["Petal Wand"] = Shops["Petal Shop"],
}

local failed_end_time

const function Equip(item, silent)	
if failed_end_time then
		if os.clock() < failed_end_time then
			return true
		end

		failed_end_time = nil
	end

	const shop = ShopMap[item]
	local owned

	if not shop then
		return true
	end

	const cache = Remotes.Cache()
	const mask = string.find(item, "Mask") ~= nil
	const items = if mask then cache.Accessories else cache.Collectors

	for _, v in items do
		if v == item then
			owned = true
			break
		end
	end

	if not owned then
		return true
	end

	if not silent then
		const console = State.Console		
console.Status(nil, "Equiping", item)
	end

	for i = 1, 4 do
		if Move(ShopMap[item], item) then
			task.wait(0.25)
			break
		end

		if Context.Cancelled or Context.Cancelled2 then
			return false
		end

		if i == 4 then
			failed_end_time = os.clock() + 60
			return true
		end
	end

	const data= {
		Type = item,
		Category = if mask then "Accessory" else "Collector",
	}

	if Remotes.Event.ItemPackageEvent("Equip", data) then
		task.wait(0.25)
		return true
	else
		const console = State.Console		
console.Error("Failed to equip", item)

		failed_end_time = os.clock() + 60
		return true
	end
end









return {
	Equip = Equip,
	
}
end __DARKLUA_BUNDLE_MODULES.bB=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bB if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bB=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Manager = __DARKLUA_BUNDLE_MODULES.g()
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

const Remotes = __DARKLUA_BUNDLE_MODULES.d()
const Cache = Remotes.Cache

const Shops = __DARKLUA_BUNDLE_MODULES.a1()
const Materials = __DARKLUA_BUNDLE_MODULES.aj()
.Run
const FindField = __DARKLUA_BUNDLE_MODULES.i().Find
const Equip = __DARKLUA_BUNDLE_MODULES.bB().Equip
const Move = __DARKLUA_BUNDLE_MODULES.bj().Move

const State = __DARKLUA_BUNDLE_MODULES.f()
const Context = State.Context

const Services = __DARKLUA_BUNDLE_MODULES.a()
const WaitWhile = Services.WaitWhile
const RunService = Services.RunService
const Player = Services.LocalPlayer

local lastfull const function get_bag_percentage()	
const pollen = Player.CoreStats.Pollen.Value
	const capacity = Player.CoreStats.Capacity.Value
	const percentage = pollen / capacity * 100

	if StateConfig.convert_wait then
		const honey_at = StateConfig.convert_honey_at

		if not lastfull and percentage >= math.min(honey_at, 95) then
			lastfull = os.clock()
		elseif percentage < honey_at then
			lastfull = nil
		end
	end

	return percentage
end

const function reset()
	State.Humanoid.Health = 0
	Player.CharacterAdded:Wait()
	task.wait(1)
end

const function whirligig(times)	
const spawn_pos = Player.SpawnPos.Value.Position
	const root = State.Root

	const now = workspace:GetServerTimeNow()
	const last = times.Whirligig
	
if (not last or now - last > 180) and (spawn_pos - root.Position).Magnitude > 9 then
		Remotes.Event.PlayerActivesCommand{
			Name = "Whirligig",
		}
		
const function fn()
			if Context.Cancelled or Context.Cancelled2 then
				return false
			end

			const dx = spawn_pos.X - root.Position.X
			const dz = spawn_pos.Z - root.Position.Z
			const distance = dx * dx + dz * dz
			return distance >= 81
		end

		if not WaitWhile(fn, 4) or Context.Cancelled or Context.Cancelled2 then
			return false
		end
	end

	return true
end

const function should_convert_balloon_with_bag()	
if StateConfig.convert_balloon_bag then
		return true
	elseif not StateConfig.convert_balloon_bloat then
		return false
	end

	const tile = Remotes.GetBuffTile"Bubble Bloat"	
const bg = if tile then tile.Obj:FindFirstChild"BG"else nil
	const bar = if bg then bg:FindFirstChild"Bar"else nil
	return bar ~= nil and bar:IsA"Frame"and bar.Size.Y.Scale > 0.8
end

const function try_field_converter(
	times,
	bag_percentage,
	now,
	root
)	
if
		not (StateConfig.convert_honey and bag_percentage >= StateConfig.convert_honey_at)
		or Remotes.GetBuffInfo"Festive Blessing"	
then
		return false
	end

	const snowflake = StateConfig.convert_snowflake
		and bag_percentage >= StateConfig.convert_snowflake_at
		and (not times.Snowflake or now - times.Snowflake> 3)

	const coconut = StateConfig.convert_coconut_stand
		and bag_percentage >= StateConfig.convert_coconut_stand_at
		and (not times.Coconut or now - times.Coconut> 10)

	const field = State.FieldName
	if not (snowflake or coconut) or not field or FindField(root.Position) ~= field then
		return false
	end

	if snowflake and not Remotes.GetBuffInfo"Cool Breeze"then
		Remotes.Event.PlayerActivesCommand{ Name = "Snowflake" }		
return true
	end

	if coconut then
		Remotes.Event.PlayerActivesCommand{ Name = "Coconut" }		
return true
	end

	return false
end

const function prepare_balloon(instant, character, times)	
if
		instant
		and StateConfig.convert_honey_mask
		and not character:FindFirstChild"Honey Mask"		
and not Equip"Honey Mask"	
then
		return "restart"
	end

	if StateConfig.convert_reset then
		reset()
	elseif instant and StateConfig.convert_instant and StateConfig.convert_allowed_instants.Whirligig then
		whirligig(times or Cache().PlayerActiveTimes)
	end

	return "balloon"
end

const function should_convert(instant, converting)	
if Context.Cancelled or Context.Cancelled2 then
		return nil
	end

	const bag_percentage = get_bag_percentage()
	const times = if instant then Cache().PlayerActiveTimes else nil
	const now = workspace:GetServerTimeNow()

	if times then
		const micro = times["Micro-Converter"]
		const coconut = times.Coconut
		
if micro and now - micro < 5 or coconut and now - coconut < 10 then
			return nil
		end
	end

	const character = State.Character
	const root = State.Root

	if times and try_field_converter(times, bag_percentage, now, root) then
		return nil
	end

	if
		instant
		and (
			StateConfig.pop_star and (Remotes.GetBuffInfo"Pop Star Aura"or Remotes.GetBuffInfo"Tidal Surge")
			or StateConfig.scorching and Remotes.GetBuffInfo"Scorching Star Aura"			
or StateConfig.gummy_star and Remotes.GetBuffInfo"Gummy Star Aura"			
or Remotes.GetBuffInfo"Festive Blessing"		
)
	then
		return nil
	end

	

	







if converting and bag_percentage > 0 then
		return "honey"
	end

	const balloon = if StateConfig.balloons then Cache"HiveBalloon"else nil

	if converting and balloon and should_convert_balloon_with_bag() then
		return "balloon"
	end

	if balloon then
		const start = Remotes.GetBuffInfo"Balloon Blessing"		
if not start or 3600 - (now - start) <= StateConfig.convert_balloon_at * 60 then
			return prepare_balloon(instant, character, times)
		end
	end

	if StateConfig.convert_wait and (not lastfull or os.clock() - lastfull < StateConfig.convert_wait_time) then
		return nil
	end

	if
		(balloon or StateConfig.convert_honey)
		and bag_percentage >= StateConfig.convert_honey_at
		and (
			not StateConfig.convert_field
			or lastfull == 0
			or State.FieldName and FindField(root.Position) == State.FieldName
			or (root.Position - Shops.MasterRoomShop).Magnitude < 20
		)
	then
		if balloon and should_convert_balloon_with_bag() then
			return prepare_balloon(instant, character, times)
		end

		if StateConfig.convert_honey and not Remotes.GetBuffInfo"Festive Blessing"then
			if StateConfig.convert_reset then
				reset()
			end

			return "honey"
		end
	end

	return nil
end

local hive

Manager.Add("convert", function(context, rbc)
	if not hive then
		hive = Player.Honeycomb.Value
	end

	if not hive or (not rbc and not StateConfig.convert_honey and not StateConfig.convert_balloon) then
		return true
	end

	const phase = hive.Phase
	const platform = hive.Platform.Value
	const item = should_convert(true, phase.Value ~= "Idle")

	if not item and not rbc then
		return true
	elseif item == "restart" then
		return false
	end

	const console = State.Console	
console.Status(true, "Converting", if rbc then "honey for rbc" else item)

	while should_convert(nil, true) and RunService.Heartbeat:Wait() do
		if not Move(Player.SpawnPos.Value.Position, "Hive") then
			return false
		end

		

		


if StateConfig.convert_balloon and StateConfig.convert_enzymes and Cache"HiveBalloon"then
			Materials(context, { Skip = true, Enzymes = true })
		end

		if StateConfig.convert_cool_breeze and not Remotes.GetBuffInfo"Cool Breeze"then
			const times = Cache().PlayerActiveTimes
			const now = workspace:GetServerTimeNow()

			if not times.Snowflake or now - times.Snowflake> 3 then
				Remotes.Event.PlayerActivesCommand{
					Name = "Snowflake",
				}			
end
		end

		if platform and phase.Value == "Idle" then
			Remotes.Button("Hives", nil, Player, platform)

			WaitWhile(function()
				return phase.Value == "Idle"
			end, 2)

			if phase.Value == "Idle" then
				console.Error"Failed to press convert button"			
end
		end

		if StateConfig.convert_festive_gift then
			
		end

		WaitWhile(function()
			return not Context.Cancelled
		end, 1)
	end

	WaitWhile(function()
		return not Context.Cancelled
	end, 5)

	return not Context.Cancelled
end, true, { "ComboField", "IgnoreField", "IgnoreConvert" })

Manager.EnabledTasks.convert = true
return nil
end __DARKLUA_BUNDLE_MODULES.bC=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bC if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bC=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const Equip = __DARKLUA_BUNDLE_MODULES.bB().Equip

const State = __DARKLUA_BUNDLE_MODULES.f()
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

Manager.Add("mask", function(context)
	const mask = StateConfig.convert_default_mask
	const char = State.Character

	const cancelled = not char:FindFirstChild(mask) and not Equip(mask)
	return not cancelled
end, true, { "ComboField", "IgnoreMask" })
return nil
end __DARKLUA_BUNDLE_MODULES.bD=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bD if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bD=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Movement = __DARKLUA_BUNDLE_MODULES.bj()
const Pathfind = __DARKLUA_BUNDLE_MODULES.bi().Pathfind
const Field = __DARKLUA_BUNDLE_MODULES.i()

Manager.Add("movetofield", function(context)
	const root = State.Root
	const player_pos = root.Position

	const field = State.FieldName
	local pos = State.FieldPosition

	if not field or not pos then
		return false
	end

	if Field.Find(player_pos) == field then
		return true
	end

	if not Movement.GummyLeave() then
		return false
	end

	if field == "Coconut Field" then
		pos += Vector3.new(0, 0, -10)
	end

	if not Pathfind(pos, field) then
		return false
	end

	return Field.Find(root.Position) == field
end, true, { "IgnoreField" })

Manager.EnabledTasks.movetofield = true
return nil
end __DARKLUA_BUNDLE_MODULES.bE=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bE if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bE=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()


return function(context)	
const avoid = context.Avoid or {}
	context.Avoid = avoid

	context.IgnoreMask = true
	context.IgnoreMats = true
	context.IgnoreConvert = true
	context.IgnoreSprinklers = true
	context.IgnoreAvoidMobs = true
	context.IgnoreStatus = true

	return avoid
end
end __DARKLUA_BUNDLE_MODULES.bF=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bF if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bF=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const Items = __DARKLUA_BUNDLE_MODULES.v().Items

const Materials = __DARKLUA_BUNDLE_MODULES.aj()
.Run
const AvoidContext = __DARKLUA_BUNDLE_MODULES.bF()

local mondo_body
Manager.Add("avoidmondo", function(context)
	if State.FieldName ~= "Mountain Top Field" then
		mondo_body = nil
		return true
	end

	const mondo = Items.Mondo
	if not mondo then
		Manager.EnabledTasks.avoidmondo = nil
		mondo_body = nil
		return true
	end

	if not mondo_body or not mondo_body.Parent then
		const body = mondo:FindFirstChild"HumanoidRootPart"		
mondo_body = if body and body:IsA"BasePart"then body else nil
	end

	if not mondo_body then
		return true
	end

	const Stingers = if StateConfig.stingers then StateConfig.stingers_wl["Mondo Chick"] else nil
	const StarSaw = if StateConfig.starsaw then StateConfig.starsaw_wl["Mondo Chick"] else nil

	if Stingers or StarSaw then
		Materials(context, {
			Skip = true,
			Stingers = Stingers,
			StarSaw = StarSaw,
		})
	end

	const avoid = AvoidContext(context)
	avoid[mondo_body] = 40

	context.Range = nil
	return true
end, true, { "IgnoreField" })
return nil
end __DARKLUA_BUNDLE_MODULES.bG=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bG if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bG=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const Items = __DARKLUA_BUNDLE_MODULES.v().Items
const Player = __DARKLUA_BUNDLE_MODULES.a()
.LocalPlayer

const Materials = __DARKLUA_BUNDLE_MODULES.aj()
.Run
const AvoidContext = __DARKLUA_BUNDLE_MODULES.bF()

local snail_body
Manager.Add("avoidsnail", function(context)
	const snail = Items.StumpSnail

	if not snail then
		Manager.EnabledTasks.avoidsnail = nil
		snail_body = nil
		return true
	end

	if snail_body and not snail_body.Parent then
		snail_body = nil
	end

	if not snail_body then
		const target = snail:FindFirstChild"Target"		const body = snail:FindFirstChild"HumanoidRootPart"
		
if body and body:IsA"BasePart"and target and target:IsA"ObjectValue"then
			const value = target.Value

			if value and value.Name == Player.Name then
				snail_body = body
			end
		end
	end

	if not snail_body then
		return true
	end

	local Stingers = if StateConfig.stingers then StateConfig.stingers_wl["Stump Snail"] else nil
	local StarSaw = if StateConfig.starsaw then StateConfig.starsaw_wl["Stump Snail"] else nil

	if Stingers or StarSaw then
		Materials(context, {
			Skip = true,
			Stingers = Stingers,
			StarSaw = StarSaw,
		})
	end

	const avoid = AvoidContext(context)
	avoid[snail_body] = 25

	context.Range = nil
	return true
end, true, { "IgnoreField" })
return nil
end __DARKLUA_BUNDLE_MODULES.bH=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bH if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bH=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Items = __DARKLUA_BUNDLE_MODULES.v().Items
const AvoidContext = __DARKLUA_BUNDLE_MODULES.bF()

Manager.Add("avoidvicious", function(context)
	const vicious = Items.Vicious

	if not vicious then
		Manager.EnabledTasks.avoidvicious = nil
		return true
	end

	if vicious.Field ~= State.FieldName then
		return true
	end

	const avoid = AvoidContext(context)
	for a, radius in Items.Avoid do
		avoid[a] = radius
	end

	context.Origin = vicious.Root.Position
	context.Range = 30

	local thorn = workspace.Particles.WTs:FindFirstChild"WaitingThorn"	
if thorn and thorn:IsA"BasePart"then
		context.Loot = true
		context.Origin = thorn.Position + Vector3.new(0, 0, 5)
		context.Range = 6
	end

	return true
end, true, { "IgnoreField" })
return nil
end __DARKLUA_BUNDLE_MODULES.bI=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bI if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bI=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const AvoidContext = __DARKLUA_BUNDLE_MODULES.bF()
const Aphids = __DARKLUA_BUNDLE_MODULES.v().Items.Aphid

local current_aphid
local current_data

Manager.Add("avoidaphid", function(context)
	if current_aphid and not current_aphid.Parent then
		current_aphid = nil
		current_data = nil
	end

	if not current_aphid then
		for aphid, data in Aphids do
			if data.Field == State.FieldName then
				current_aphid = aphid
				current_data = data
				break
			end
		end
	end

	const aphid = current_aphid
	const data = current_data

	if not aphid or not data then
		return true
	end

	const avoid = AvoidContext(context)
	avoid[data.Root] = 20

	context.Origin = data.Root.Position
	context.Range = 60

	return true
end, true, { "IgnoreField" })
return nil
end __DARKLUA_BUNDLE_MODULES.bJ=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bJ if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bJ=v end return v.c end end do local function __modImpl()

return nil
end __DARKLUA_BUNDLE_MODULES.bK=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bK if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bK=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()


return function(items, start_position, end_position)	
const start_x, start_y, start_z = start_position.X, start_position.Y, start_position.Z
	const dx = end_position.X - start_x
	const dy = end_position.Y - start_y
	const dz = end_position.Z - start_z

	const path_dist_sq = dx * dx + dy * dy + dz * dz
	

	for avoid, radius in items do
		const center = if typeof(avoid) == "Vector3" then avoid else avoid.Position
		const radius_sq = radius * radius

		
		const dx_avoid, dy_avoid, dz_avoid = center.X - start_x, center.Y - start_y, center.Z - start_z

		
		const dx_end, dy_end, dz_end = dx_avoid - dx, dy_avoid - dy, dz_avoid - dz
		if dx_end * dx_end + dy_end * dy_end + dz_end * dz_end < radius_sq then return true end

		
		const start_dist_sq = dx_avoid * dx_avoid + dy_avoid * dy_avoid + dz_avoid * dz_avoid
		if start_dist_sq <= radius_sq then continue end

		
		const dot_product = dx_avoid * dx + dy_avoid * dy + dz_avoid * dz

		if dot_product > 0 and dot_product < path_dist_sq then
			const path_scale = dot_product / path_dist_sq

			const dx_path = dx_avoid - dx * path_scale
			const dy_path = dy_avoid - dy * path_scale
			const dz_path = dz_avoid - dz * path_scale

			if dx_path * dx_path + dy_path * dy_path + dz_path * dz_path < radius_sq then
				return true
			end
		end
	end

	return false
end
end __DARKLUA_BUNDLE_MODULES.bL=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bL if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bL=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const State = __DARKLUA_BUNDLE_MODULES.f()
const RunService = __DARKLUA_BUNDLE_MODULES.a()
.RunService

return function(
	context,
	bucket,
	target,
	range_sq,
	disable_movement)	
const root, humanoid = State.Root, State.Humanoid
	local last = root.Position

	const start = os.clock()
	local stuck = 0

	while true do
		if context.Cancelled or context.Cancelled2 or not bucket[target] then
			return false
		end

		const position = root.Position
		const dx = target.X - position.X
		const dz = target.Z - position.Z
		const distance = dx * dx + dz * dz

		if distance < range_sq then
			break
		end

		humanoid:Move(Vector3.new(dx, 0, dz).Unit, false)
		const dt = RunService.PreRender:Wait()

		const current = root.Position
		const step = current - last

		if os.clock() - start > 0.2 and step:Dot(step) < 0.01 then
			stuck += dt
			if stuck > 0.1 then
				return true
			end
		else
			last = current
			stuck = 0
		end
	end

	while not context.Cancelled and not context.Cancelled2 and bucket[target] do
		if disable_movement then
			humanoid:Move(Vector3.zero, false)
			RunService.PreRender:Wait()
		else
			RunService.Heartbeat:Wait()
		end
	end

	return true
end
end __DARKLUA_BUNDLE_MODULES.bM=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bM if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bM=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const Bucket = __DARKLUA_BUNDLE_MODULES.v().Items.ComboCoconut

const GetField = __DARKLUA_BUNDLE_MODULES.E()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

const GetBuffInfo = __DARKLUA_BUNDLE_MODULES.d()
.GetBuffInfo
const Farm = __DARKLUA_BUNDLE_MODULES.bM()

Manager.Add("combo", function(context, background)
	if not next(Bucket) then
		Manager.EnabledTasks.combo = nil
		return true
	end

	
	const field = State.FieldName
	if not field then return false end
	

	if StateConfig.combo_amount < 100 then
		const started, combo = GetBuffInfo"Coconut Combo"
		if started and combo and os.time() - started < 10 and combo >= StateConfig.combo_amount then
			return true
		end
	end

	const speed = State.Humanoid.WalkSpeed
	const start_pos = State.Root.Position

	const now = os.clock()
	local nearest

	for pos, data in Bucket do
		if GetField(pos, data, Bucket, pos) ~= field then
			continue
		end

		if background then
			print("background combo", pos, data.End - now)
			const dx = pos.X - start_pos.X
			const dz = pos.Z - start_pos.Z
			const distance = dx * dx + dz * dz

			const travel = math.sqrt(distance) / speed
			const arrival = now + travel

			if data.End - arrival > 1 then
				continue
			end
		end

		if context.Avoid and Hit(context.Avoid, start_pos, pos) then
			continue
		end

		nearest = pos
		break
	end

	if not nearest then
		return true
	end

	return Farm(context, Bucket, nearest, 64, background)
end, true, { "Loot", "NoWait" })
return nil
end __DARKLUA_BUNDLE_MODULES.bN=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bN if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bN=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const StateFollow = __DARKLUA_BUNDLE_MODULES.Q()

const Walk = __DARKLUA_BUNDLE_MODULES.C()
const FarmParticle = __DARKLUA_BUNDLE_MODULES.bj().FarmParticle

const Remotes = __DARKLUA_BUNDLE_MODULES.d()
const Event = Remotes.Event
const Cache = Remotes.Cache

const SPRINKLER_POSITIONS= {
	["Silver Soakers"] = {
		Vector3.new(-12, 0, -12),
		Vector3.new(12, 0, 12),
	},
	["Golden Gushers"] = {
		Vector3.new(12, 0, -12),
		Vector3.new(-16, 0, -12),
		Vector3.new(0, 0, 12),
	},
	["Diamond Drenchers"] = {
		Vector3.new(-16, 0, 0),
		Vector3.new(16, 0, 0),
		Vector3.new(0, 0, 16),
		Vector3.new(0, 0, -16),
	},
}

Manager.Add("sprinklers", function(context)
	const field = State.FieldName
	const field_pos = State.FieldPosition

	if not field or not field_pos then
		return true
	end

	if State.SprinklersField == field or StateFollow.Field ~= field and StateConfig.follow_sprinkler_only then
		return true
	end

	const sprinkler = Cache().EquippedSprinkler
	local positions
	
if context.OneSprinkler and context.Origin then
		positions = { context.Origin }
	elseif sprinkler == "The Supreme Saturator" or sprinkler == "Basic Sprinkler" then
		positions = { field_pos }
	else
		
		const offsets = if sprinkler then SPRINKLER_POSITIONS[sprinkler] else nil
		if not offsets then return true end
		

		positions = {}
		for i, offset in offsets do
			positions[i] = field_pos + offset
		end
	end

	const count = #positions
	for i, pos in positions do
		if context.Cancelled or context.Cancelled2 or not FarmParticle(pos, 4) then
			return false
		end

		task.wait(0.1)
		if i > 1 then
			Walk.Jump()
			task.wait(0.2)
		end

		Walk.WaitUntilLanded(State.Character, State.Humanoid)
		if context.Cancelled or context.Cancelled2 then
			return false
		end

		Event.PlayerActivesCommand{
			Name = "Sprinkler Builder",
		}
		
if i < count then
			task.wait(0.8)
		end
	end

	State.SprinklersField = field
	return true
end, true, { "ComboField", "Loot", "IgnoreSprinklers" })
return nil
end __DARKLUA_BUNDLE_MODULES.bO=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bO if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bO=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const Materials = __DARKLUA_BUNDLE_MODULES.aj()
.Run

Manager.Add("materials", Materials, true, { "IgnoreMats" })
return nil
end __DARKLUA_BUNDLE_MODULES.bP=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bP if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bP=v end return v.c end end do local function __modImpl()return function(pos, origin, range)
	if origin and range then
		const ox = pos.X - origin.X
		const oz = pos.Z - origin.Z
		const dist = ox * ox + oz * oz

		if dist > range * range then
			return false
		end
	end

	return true
end
end __DARKLUA_BUNDLE_MODULES.bQ=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bQ if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bQ=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Items = __DARKLUA_BUNDLE_MODULES.v().Items
const Bucket = Items.Flame

const GetField = __DARKLUA_BUNDLE_MODULES.E()
const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const GetBuffInfo = __DARKLUA_BUNDLE_MODULES.d()
.GetBuffInfo
const FarmParticle = __DARKLUA_BUNDLE_MODULES.bj().FarmParticle

const RANGE = 15
const RANGE_SQ = RANGE * RANGE

Manager.Add("xflame", function(context)
	const field = State.FieldName
	const field_pos = State.FieldPosition
	const field_size = State.FieldSize

	if not field or not field_pos or not field_size then
		return false
	end
local _, scorching =GetBuffInfo"Scorching Star Aura"	
if not scorching or StateConfig.scorching_score ~= 0 and scorching > StateConfig.scorching_score then
		return true
	end

	
	const started, combo = GetBuffInfo"Precision"	
const maintain = started and StateConfig.precise and combo == 10 and os.time() - started > 40

	if maintain then
		
		if Manager.EnabledTasks.precise then
			const bucket = Items.Precise
			const collected = Items.PreciseCollected

			if not next(bucket) then
				Manager.EnabledTasks.preciseavoid = nil
				Manager.EnabledTasks.precisemaintain = nil
				Manager.EnabledTasks.precise = nil
			else
				const speed = State.Humanoid.WalkSpeed
				const start_pos = State.Root.Position

				local id
				local nearest, nearestd

				for i, instance in bucket do
					if instance.Touched or instance.Field ~= field or collected[i] then
						continue
					end

					const pos = instance.Position
					const dx = pos.X - start_pos.X
					const dz = pos.Z - start_pos.Z
					const distance = dx * dx + dz * dz

					if instance.End - os.clock() - 0.5 < distance / (speed * speed) then
						continue
					end

					if nearestd and distance >= nearestd or context.Avoid and Hit(context.Avoid, start_pos, pos) then
						continue
					end

					id = i
					nearest = pos
					nearestd = distance
				end

				if nearest then
					FarmParticle(nearest, 6, bucket, id, nil, true)
					return false
				end
			end
		end

		
		const bucket = Items.Field[field]
		if not bucket then
			return false
		end

		const bucket_buff = bucket.BuffToken
		const start_pos = State.Root.Position

		local id
		local nearest, nearestd

		for i, data in bucket_buff do
			const pos = data.Pos
			if data.Name ~= "Precision" or not context.IgnoreHeight and math.abs(pos.Y - start_pos.Y) > 6 then
				continue
			end

			const dx = pos.X - start_pos.X
			const dz = pos.Z - start_pos.Z
			const distance = dx * dx + dz * dz

			if nearestd and distance >= nearestd or context.Avoid and Hit(context.Avoid, start_pos, pos) then
				continue
			end

			id = i
			nearest = pos
			nearestd = distance
		end

		if nearest and not FarmParticle(nearest, 4, bucket_buff, id, true) then
			return true
		end
	end

	const allowed = {}

	for pos, data in Bucket do
		
		if GetField(pos, data, Bucket, pos) ~= field
			or not CheckRange(pos, context.Origin, context.Range)
		then
			continue
		end

		allowed[pos] = true
	end

	const start_pos = State.Root.Position
	const start_pos_y = start_pos.Y

	const half_x = field_size.X * 0.5
	const half_z = field_size.Z * 0.5

	local best_count = 0
	local best_pos, best_dist

	for x = field_pos.X - half_x, field_pos.X + half_x, 3 do
		for z = field_pos.Z - half_z, field_pos.Z + half_z, 3 do
			local count = 0
			local dist = 0

			for pos in allowed do
				const dx = pos.X - x
				const dz = pos.Z - z
				const distance = dx * dx + dz * dz

				if distance <= RANGE_SQ then
					count += 1
					dist += distance
				end
			end

			if
				(count > best_count or best_dist and count == best_count and count > 0 and dist < best_dist)
				and not (context.Avoid and Hit(context.Avoid, start_pos, Vector3.new(x, start_pos_y, z)))
			then
				best_dist = dist
				best_count = count
				best_pos = Vector3.new(x, 0, z)
			end
		end
	end

	return if best_pos then FarmParticle(best_pos, 5) else true
end, true, { "Loot" })
return nil
end __DARKLUA_BUNDLE_MODULES.bR=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bR if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bR=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Items = __DARKLUA_BUNDLE_MODULES.v().Items
const Bucket = Items.Precise

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

const FarmParticle = __DARKLUA_BUNDLE_MODULES.bj().FarmParticle
const WaitWhile = __DARKLUA_BUNDLE_MODULES.a()
.WaitWhile

Manager.Add("xflamelineup", function(context)
	const field = State.FieldName
	const field_pos = State.FieldPosition

	if not field or not field_pos then
		return false
	end

	const xflame = Items.XFlame
	const scorching = Items.Scorching

	
	if
		not xflame or xflame < 18
		or not Items.ScorchingActive and (not scorching or scorching < StateConfig.xflame_tokens)
	then
		return true
	end

	const range = if xflame >= 22 then 30 else 40
	context.Range = range

	context.Origin = field_pos
	context.XFlame = true

	if not Manager.EnabledTasks.precise then
		return true
	end

	if not next(Bucket) then
		Manager.EnabledTasks.preciseavoid = nil
		Manager.EnabledTasks.precisemaintain = nil
		Manager.EnabledTasks.precise = nil
		return false
	end

	
	const speed = State.Humanoid.WalkSpeed
	const start_pos = State.Root.Position

	local id
	local nearest, nearestd

	for i, instance in Bucket do
		if instance.Field ~= field then
			continue
		end

		const pos = instance.Position
		const dx = pos.X - field_pos.X
		const dz = pos.Z - field_pos.Z
		const distance = dx * dx + dz * dz

		if instance.End - os.clock() - 0.5 < distance / (speed * speed) then
			continue
		end

		if
			nearestd and distance >= nearestd
			or distance > range * range
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			continue
		end

		id = i
		nearest = pos
		nearestd = distance
	end

	if not nearest or not FarmParticle(nearest, 6, Bucket, id, nil, true) then
		return true
	end

	WaitWhile(function()
		return not context.Cancelled and not context.Cancelled2 and id ~= nil and Bucket[id] ~= nil
	end, 4)

	return true
end, true, { "Avoid", "Loot", "Range", "Origin" })
return nil
end __DARKLUA_BUNDLE_MODULES.bS=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bS if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bS=v end return v.c end end do local function __modImpl()const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const GetBuffInfo = __DARKLUA_BUNDLE_MODULES.d()
.GetBuffInfo

const Items = __DARKLUA_BUNDLE_MODULES.v().Items
const Collected = Items.PreciseCollected
const Group = Items.PreciseGroup
const Bucket = Items.Precise

const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const CoreStats = Services.LocalPlayer.CoreStats
const Capacity = CoreStats.Capacity
const Pollen = CoreStats.Pollen

Manager.Add("preciseavoid", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.preciseavoid = nil
		Manager.EnabledTasks.precisemaintain = nil
		Manager.EnabledTasks.precise = nil
		return false
	end

	
	const field = State.FieldName
	if not field then return false end
	

	const convert = StateConfig.convert_precise_stand
		and Pollen.Value / Capacity.Value * 100 >= StateConfig.convert_precise_stand_at

	if not StateConfig.precise and not convert then
		return true
	end

	const started, combo = GetBuffInfo"Precision"
	
	local scorching_collect_all = if StateConfig.scorching then GetBuffInfo"Scorching Star Aura"else nil

	
	if scorching_collect_all then
		local count = 0
		for _ in Items.PreciseMark do
			count += 1
		end

		if count < 3 then
			scorching_collect_all = false
		end
	end

	
	const collectmark = started
		and not scorching_collect_all
		and StateConfig.precise_mark
		and combo == 10
		and os.time() - started < 30

	const speed = State.Humanoid.WalkSpeed
	const start_pos = State.Root.Position

	local id, nearest_action
	local nearest, nearestd

	for i, instance in Bucket do
		if instance.Touched or instance.Field ~= field or Collected[i] then
			continue
		end

		local action = "Collect"
		if collectmark then
			action = nil
			local group_amount = 0
			const group = Group[i]

			for instance2, group2 in Group do
				if group == group2 then
					group_amount += 1
					const target = Bucket[instance2]

					if target and not target.Mark and target.Touched then
						action = "Collect"
					end
				end
			end

			if not action then
				if group_amount == 3 and instance.Mark then
					action = "Purple"
				else
					const avoid = context.Avoid or {}
					context.Avoid = avoid

					avoid[instance.Position] = 8
				end
			end
		end

		if action then
			const pos = instance.Position
			const dx = pos.X - start_pos.X
			const dz = pos.Z - start_pos.Z
			const distance = dx * dx + dz * dz

			if instance.End - os.clock() - 0.5 < distance / (speed * speed) then
				continue
			end

			if
				nearestd and distance >= nearestd
				or context.XFlame and not CheckRange(pos, context.Origin, context.Range)
				or context.Avoid and Hit(context.Avoid, start_pos, pos)
			then
				continue
			end

			id = i
			nearest = pos
			nearestd = distance
			nearest_action = action
		end
	end

	if id and nearest_action and nearest then
		context.Precise = {
			ID = id,
			Action = nearest_action,
			Pos = nearest,
		}
	end

	return true
end, true, { "Loot" })
return nil
end __DARKLUA_BUNDLE_MODULES.bT=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bT if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bT=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()
const GetBuffInfo = __DARKLUA_BUNDLE_MODULES.d()
.GetBuffInfo

Manager.Add("precisemaintain", function(context)
	if not context.Precise then
		return true
	end

	const started, combo = GetBuffInfo"Precision"	if started and combo and combo >= 10 and os.time() - started <= 40 then
		return true
	end

	for _, entry in Manager.Fallback do
		if entry.Name == "precise" then
			State.Task2 = entry
			return entry.FN(context)
		end
	end

	return true
end, true, { "Loot" })
return nil
end __DARKLUA_BUNDLE_MODULES.bU=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bU if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bU=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const State = __DARKLUA_BUNDLE_MODULES.f()
const Farm = __DARKLUA_BUNDLE_MODULES.bM()
const GetField = __DARKLUA_BUNDLE_MODULES.E()
const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()







const function distance(from, to)	
const dx, dz = to.X - from.X, to.Z - from.Z
	return math.sqrt(dx * dx + dz * dz)
end

const function can_arrive(target, arrival, background)	
return arrival < target.ArriveTime and (not background or target.EndTime - arrival <= 1)
end

const function better_route(catches, finish, other_catches, other_finish)	
return catches > other_catches or (catches == other_catches and finish < other_finish)
end

return function(
	context,
	bucket,
	field,
	fall_dur,
	range_sq,
	check_range,
	background,
	priority
)	
const range = math.sqrt(range_sq)

	while not context.Cancelled and not context.Cancelled2 do
		const start_pos = State.Root.Position
		const walk_speed = State.Humanoid.WalkSpeed

		const now = os.clock()
		const avoid = context.Avoid
		const targets= {}

		for pos, data in bucket do
			const arrive_time = math.min(data.Start + fall_dur, data.End)
			if arrive_time <= now or (check_range and not CheckRange(pos, context.Origin, context.Range)) then
				continue
			end

			if GetField(pos, data, bucket, pos) == field then
				targets[#targets + 1] = { Pos = pos, ArriveTime = arrive_time, EndTime = data.End }
			end
		end

		table.sort(targets, function(a, b)
			return a.EndTime < b.EndTime
		end)

		const total = #targets
		local best_catches, best_finish, best_arrival = 0, math.huge, math.huge

		const catches_from = table.create(total, 1)
		const finish_from = table.create(total, 0)
		local best_pos
		
for i = total, 1, -1 do
			const target = targets[i]
			const pos = target.Pos

			local route_finish = target.EndTime
			local route_catches = 1

			if walk_speed > 0 then
				for j = i + 1, total do
					const next_stop = targets[j]
					if next_stop.ArriveTime <= target.EndTime then
						continue
					end

					const extended_catches = 1 + catches_from[j]
					const extended_finish = finish_from[j]

					if not better_route(extended_catches, extended_finish, route_catches, route_finish) then
						continue
					end

					const dist = distance(pos, next_stop.Pos)
					const arrive_time = target.EndTime + dist / walk_speed

					if
						not can_arrive(next_stop, arrive_time, background)
						or avoid and Hit(avoid, pos, next_stop.Pos)
					then
						continue
					end

					route_catches = extended_catches
					route_finish = extended_finish
				end
			end

			catches_from[i] = route_catches
			finish_from[i] = route_finish

			if better_route(best_catches, best_finish, route_catches, route_finish) then
				continue
			end

			const tied = best_catches == route_catches and best_finish == route_finish
			const dist = distance(start_pos, pos)

			const arrive_time = if dist < range
				then now
				elseif walk_speed > 0 then now + (dist - range + 0.1) / walk_speed
				else math.huge

			if
				not can_arrive(target, arrive_time, background)
				or (tied and arrive_time >= best_arrival)
				or avoid and Hit(avoid, start_pos, pos)
			then
				continue
			end

			best_pos = pos
			best_catches = route_catches
			best_finish = route_finish
			best_arrival = arrive_time
		end

		if not best_pos then
			return true
		end

		if priority then
			context.Priority = priority
		end

		if not Farm(context, bucket, best_pos, range_sq, background) then
			return false
		end
	end

	return true
end
end __DARKLUA_BUNDLE_MODULES.bV=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bV if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bV=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Bucket = __DARKLUA_BUNDLE_MODULES.v().Items.Shower
const Route = __DARKLUA_BUNDLE_MODULES.bV()

Manager.Add("showers", function(context, background)
	if not next(Bucket) then
		Manager.EnabledTasks.showers = nil
		return true
	end

	
	const field = State.FieldName
	if not field then return false end
	

	return Route(context, Bucket, field, 1.75, 25, true, background)
end, true, { "Loot", "NoWait" })
return nil
end __DARKLUA_BUNDLE_MODULES.bW=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bW if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bW=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()


const SPACING = 3
const BOUNDARY_DIST_SQUARED = (SPACING * 2) ^ 2
const FLOOR_OFFSET = 1








const function connect_waypoints(connections, serial1, serial2)
	connections[serial1][serial2] = ""
	connections[serial2][serial1] = ""
end

const function get_axis_bounds(center, size)	
const span = if size > SPACING then size - SPACING else size
	const steps = math.floor(span / SPACING)
	const start = center - (steps * SPACING) * 0.5
	return start, steps + 1
end

const function hit(zones, point)	
const px, py, pz = point.X, point.Y, point.Z

	for _, zone in zones do
		const dx = zone.X - px
		const dy = zone.Y - py
		const dz = zone.Z - pz

		if dx * dx + dy * dy + dz * dz < zone.RadiusSquared then
			return true
		end
	end

	return false
end

return function(field_pos, field_size, avoid)
	const start_x, cols = get_axis_bounds(field_pos.X, field_size.X)
	const start_z, rows = get_axis_bounds(field_pos.Z, field_size.Z)
	const floor_y = math.floor(field_pos.Y - field_size.Y * 0.5 + FLOOR_OFFSET)

	const waypoints= {}
	const connections= {}

	const grid= {}
	const avoid_zones= {}

	if avoid then
		for target, radius in avoid do
			const pos = if typeof(target) == "Vector3" then target else target.Position

			table.insert(avoid_zones, {
				X = pos.X,
				Y = pos.Y,
				Z = pos.Z,
				RadiusSquared = radius * radius,
			})
		end
	end

	const has_avoid_zones = #avoid_zones > 0
	local next_serial = 1

	for x = 1, cols do
		const pos_x = math.floor(start_x + SPACING * (x - 1))
		const col= {}

		for z = 1, rows do
			const pos_z = math.floor(start_z + SPACING * (z - 1))
			const pos = Vector3.new(pos_x, floor_y, pos_z)

			if not has_avoid_zones or not hit(avoid_zones, pos) then
				const serial = next_serial
				next_serial += 1

				waypoints[serial] = pos
				connections[serial] = {}
				col[z] = serial
			end
		end

		grid[x] = col
	end

	for x = 1, cols do
		const prev_col = grid[x - 1]
		const col = grid[x]
		const next_col = grid[x + 1]

		for z = 1, rows do
			
			const serial = col[z]
			if not serial then continue end
			

			const bottom = col[z + 1]
			if bottom then
				connect_waypoints(connections, serial, bottom)
			end

			if next_col then
				const right = next_col[z]
				if right then
					connect_waypoints(connections, serial, right)
				end

				const right_bottom = next_col[z + 1]
				if right_bottom then
					connect_waypoints(connections, serial, right_bottom)
				end
			end

			if prev_col then
				const left_bottom = prev_col[z + 1]
				if left_bottom then
					connect_waypoints(connections, serial, left_bottom)
				end
			end
		end
	end

	const boundary_nodes= {}
	local boundary_count = 0

	for x = 1, cols do
		const col = grid[x]
		const is_x_edge = x == 1 or x == cols

		for z = 1, rows do
			
			const serial = col[z]
			if not serial then continue end
			

			if not next(connections[serial]) then
				waypoints[serial] = nil
				connections[serial] = nil
			elseif is_x_edge or z == 1 or z == rows then
				boundary_count += 1
				boundary_nodes[boundary_count] = serial
			end
		end
	end

	for i = 1, boundary_count - 1 do
		const serial_a = boundary_nodes[i]
		const adj_a = connections[serial_a]
		const pos_a = waypoints[serial_a]
		const ax, ay, az = pos_a.X, pos_a.Y, pos_a.Z

		for j = i + 1, boundary_count do
			const serial_b = boundary_nodes[j]

			if not adj_a[serial_b] then
				const pos_b = waypoints[serial_b]
				const dx = pos_b.X - ax
				const dy = pos_b.Y - ay
				const dz = pos_b.Z - az

				if dx * dx + dy * dy + dz * dz < BOUNDARY_DIST_SQUARED then
					connect_waypoints(connections, serial_a, serial_b)
				end
			end
		end
	end

	return waypoints, connections
end
end __DARKLUA_BUNDLE_MODULES.bX=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bX if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bX=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const GenerateMesh = __DARKLUA_BUNDLE_MODULES.bX()












local cached

const function matches(mesh, field_pos, field_size, avoid)	
if mesh.FieldPosition ~= field_pos or mesh.FieldSize ~= field_size then
		return false
	end

	local count = 0

	if avoid then
		for target, radius in avoid do
			count += 1

			if
				mesh.Avoid[target] ~= radius
				or typeof(target) ~= "Vector3" and mesh.Positions[target] ~= target.Position
			then
				return false
			end
		end
	end

	return count == mesh.AvoidCount
end

return function(field_pos, field_size, avoid)	
const old = cached
	if old and matches(old, field_pos, field_size, avoid) then
		return old
	end

	const positions= {}
	local count = 0

	if avoid then
		for target in avoid do
			count += 1
			if typeof(target) ~= "Vector3" then
				positions[target] = target.Position
			end
		end
	end

	const waypoints, connections = GenerateMesh(field_pos, field_size, avoid)
	const point_ids = {}

	for id in waypoints do
		table.insert(point_ids, id)
	end

	const mesh= {
		FieldPosition = field_pos,
		FieldSize = field_size,
		Avoid = if avoid then table.clone(avoid) else {},
		Positions = positions,
		AvoidCount = count,
		Waypoints = waypoints,
		Connections = connections,
		PointIds = point_ids,
	}

	cached = mesh
	return mesh
end
end __DARKLUA_BUNDLE_MODULES.bY=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bY if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bY=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const FarmParticle = __DARKLUA_BUNDLE_MODULES.bj().FarmParticle
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

const Items = __DARKLUA_BUNDLE_MODULES.v().Items
const Bucket = Items.Precise
const Collected = Items.PreciseCollected

const GetMesh = __DARKLUA_BUNDLE_MODULES.bY()
const GetPath = __DARKLUA_BUNDLE_MODULES.bi().GetPath
const GetBuffInfo = __DARKLUA_BUNDLE_MODULES.d()
.GetBuffInfo

const Services = __DARKLUA_BUNDLE_MODULES.a()
const RunService = Services.RunService
const WaitWhile = Services.WaitWhile

const CoreStats = Services.LocalPlayer.CoreStats
const Capacity = CoreStats.Capacity
const Pollen = CoreStats.Pollen

Manager.Add("precise", function(context)
	const data = context.Precise
	if not data then
		return true
	end

	local convert = StateConfig.convert_precise_stand
		and Pollen.Value / Capacity.Value * 100 >= StateConfig.convert_precise_stand_at

	local id = data.ID
	local nearest = data.Pos

	if data.Action == "Purple" then
		const field_pos = State.FieldPosition
		const field_size = State.FieldSize

		if not field_pos or not field_size then
			return true
		end

		const mesh = GetMesh(field_pos, field_size, context.Avoid)
		const waypoints = GetPath(State.Root.Position, nearest, nil, mesh.Waypoints, mesh.Connections)

		if context.Cancelled or context.Cancelled2 then
			return false
		elseif not waypoints then
			const console = State.Console			console.Warn"No path to precise found"
			
Collected[id] = true
			return false
		else
			for _, point in ipairs(waypoints) do
				if not FarmParticle(point.Position, 4, Bucket, id) then
					return false
				end
			end

			convert = StateConfig.convert_precise_stand
				and Pollen.Value / Capacity.Value * 100 >= StateConfig.convert_precise_stand_at

			Collected[id] = true

			if convert or StateConfig.convert_precise_stand and not GetBuffInfo"Scorching Star Aura"then
				context.Priority = Manager.Priorities.preciseavoid
				const end_time = os.clock() + 4

				while not context.Cancelled and not context.Cancelled2 and Bucket[id] and os.clock() < end_time do
					RunService.Heartbeat:Wait()
				end
			end

			return true
		end
	elseif convert then
		
		const field = State.FieldName
		if not field then return false end
		

		const root = State.Root
		const speed = State.Humanoid.WalkSpeed
		const end_time = os.clock() + 4

		while nearest and os.clock() < end_time and RunService.Heartbeat:Wait() do
			if not FarmParticle(nearest, 6, Bucket, id, nil, true) then
				return false
			end

			local valid, amount = 0, 0
			local id2, nearest2, nearestd2

			for i, instance in Bucket do
				amount += 1

				if
					not instance.Touched
					and instance.Field == field
					and not Collected[i]
					and not (context.Avoid and Hit(context.Avoid, root.Position, instance.Position))
				then
					const dx = instance.Position.X - root.Position.X
					const dz = instance.Position.Z - root.Position.Z
					const distance = dx * dx + dz * dz

					if instance.End - os.clock() - 0.5 < distance / (speed * speed) then
						continue
					end

					valid += 1
					if not nearestd2 or distance < nearestd2 then
						nearest2 = instance.Position
						nearestd2 = distance
						id2 = i
					end
				end
			end

			if amount > 2 and valid == 0 then
				context.Priority = Manager.Priorities.preciseavoid

				WaitWhile(function()
					return not context.Cancelled and not context.Cancelled2 and id ~= nil and Bucket[id] ~= nil
				end, 4)

				return true
			else
				nearest = nearest2
				id = id2
			end
		end
	elseif not FarmParticle(nearest, 6, Bucket, id, nil, true) then
		return true
	end

	return true
end, true, { "Loot" })
return nil
end __DARKLUA_BUNDLE_MODULES.bZ=function()local v=__DARKLUA_BUNDLE_MODULES.cache.bZ if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.bZ=v end return v.c end end do local function __modImpl()
const icons= {
	["Brown Bear Morph"] = "rbxassetid://1472425802",
	["Panda Bear Morph"] = "rbxassetid://1472580249",
	["Polar Bear Morph"] = "rbxassetid://1472532912",
	["Mother Bear Morph"] = "rbxassetid://2032949183",
	["Black Bear Morph"] = "rbxassetid://1472491940",
	["Science Bear Morph"] = "rbxassetid://1489734171",
	["Gummy Bear Morph"] = "rbxassetid://1837410537",
}

return icons
end __DARKLUA_BUNDLE_MODULES.b_=function()local v=__DARKLUA_BUNDLE_MODULES.cache.b_ if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.b_=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Items = __DARKLUA_BUNDLE_MODULES.v().Items
const Bucket = Items.DupedSmiley

const Config = __DARKLUA_BUNDLE_MODULES.h()
const Smiley = __DARKLUA_BUNDLE_MODULES.aq()
const BearMorphIcons = __DARKLUA_BUNDLE_MODULES.b_()
const GetBuffInfo = __DARKLUA_BUNDLE_MODULES.d()
.GetBuffInfo

const GetField = __DARKLUA_BUNDLE_MODULES.E()
const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const RunService = Services.RunService

const MAP = {
	inspire = "Inspire",
	focus = "Focus",
	red = "Red Boost",
	blue = "Blue Boost",
}

Manager.Add("dupedsmiley", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.dupedsmiley = nil
		return false
	end

	
	const field = State.FieldName
	if not field then return false end
	

	local all_conditions_met = true
	if Config.State.smiley then
		for _, condition in Smiley do
			const value = condition.value

			if value == "morph" then
				for morph in BearMorphIcons do
					if GetBuffInfo(morph) then
						all_conditions_met = false
						break
					end
				end

				if not all_conditions_met then
					break
				end
			elseif value == "love" and not GetBuffInfo"Baby Love"then
				all_conditions_met = false
				break
			elseif value == "inspire" or value == "focus" or value == "red" or value == "blue" then
				const min = Config.Values[`{value}_min`]
				if type(min) ~= "number" then
					continue
				end
local _, combo =GetBuffInfo(MAP[value])
				if not combo or combo < min then
					all_conditions_met = false
					break
				end
			elseif value == "duped" then
				local count = 0

				for _, bucket in { Items.DupedBear, Items.DupedSmiley, Items.DupedTokens } do
					for _ in pairs(bucket) do
						count += 1
					end
				end

				if count < Config.State.smiley_duped_min then
					all_conditions_met = false
					break
				end
			elseif value == "marks" then
				local count = 0

				for _, bucket in { Items.Mark, Items.PreciseMark } do
					for _ in bucket do
						count += 1
					end
				end

				if count < Config.State.smiley_marks_min then
					all_conditions_met = false
					break
				end
			end
		end
	end

	const root, humanoid = State.Root, State.Humanoid
	const start_pos = root.Position

	local id
	local nearest, nearestd

	for i, data in Bucket do
		if not all_conditions_met and data.End - os.clock() > 6 then
			continue
		end

		const pos = data.Position
		if GetField(pos, data, Bucket, i) ~= field then
			continue
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if
			nearestd and distance >= nearestd
			or context.XFlame and not CheckRange(pos, context.Origin, context.Range)
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			continue
		end

		id = i
		nearest = data
		nearestd = distance
	end

	if not nearest then
		return true
	end

	const start = os.clock()
	local last = root.Position
	local stuck = 0

	while true do
		if context.Cancelled or context.Cancelled2 or id and not Bucket[id] then
			return true
		end

		const dx = nearest.Position.X - start_pos.X
		const dz = nearest.Position.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if nearest.ChargeStart or distance < 16 then
			break
		end

		humanoid:Move(Vector3.new(dx, 0, dz).Unit, false)
		local dt = RunService.PreRender:Wait()

		if os.clock() - start > 0.2 and (root.Position - last).Magnitude < 0.1 then
			stuck += dt
			if stuck > 0.1 then
				return true
			end
		else
			last = root.Position
			stuck = 0
		end
	end

	while
		not context.Cancelled
		and not context.Cancelled2
		and nearest.ChargeStart
		and os.clock() - nearest.ChargeStart < 1
	do
		RunService.Heartbeat:Wait()
	end

	return true
end, true, { "Loot" })
return nil
end __DARKLUA_BUNDLE_MODULES.b0=function()local v=__DARKLUA_BUNDLE_MODULES.cache.b0 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.b0=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Bucket = __DARKLUA_BUNDLE_MODULES.v().Items.DupedBear
const BearMorphIcons = __DARKLUA_BUNDLE_MODULES.b_()
const GetBuffInfo = __DARKLUA_BUNDLE_MODULES.d()
.GetBuffInfo

const GetField = __DARKLUA_BUNDLE_MODULES.E()
const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const RunService = Services.RunService

const id_to_buff = {}
for morph, id in BearMorphIcons do
	id_to_buff[id] = morph
end

Manager.Add("dupedbear", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.dupedbear = nil
		return false
	end

	
	const field = State.FieldName
	if not field then return false end
	

	const root, humanoid = State.Root, State.Humanoid
	const start_pos = root.Position

	local id
	local nearest, nearestd

	for i, data in Bucket do
		if not data.IconId or data.End - os.clock() > 6 and GetBuffInfo(id_to_buff[data.IconId]) then
			continue
		end

		const pos = data.Position
		if GetField(pos, data, Bucket, i) ~= field then
			continue
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if
			nearestd and distance >= nearestd
			or context.XFlame and not CheckRange(pos, context.Origin, context.Range)
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			continue
		end

		id = i
		nearest = data
		nearestd = distance
	end

	if not nearest then
		return true
	end

	const start = os.clock()
	local last = start_pos
	local stuck = 0

	while true do
		if context.Cancelled or context.Cancelled2 or id and not Bucket[id] then
			return true
		end

		const dx = nearest.Position.X - start_pos.X
		const dz = nearest.Position.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if nearest.ChargeStart or distance < 16 then
			break
		end

		humanoid:Move(Vector3.new(dx, 0, dz).Unit, false)
		const dt = RunService.PreRender:Wait()

		if os.clock() - start > 0.2 and (root.Position - last).Magnitude < 0.1 then
			stuck += dt
			if stuck > 0.1 then
				return true
			end
		else
			last = root.Position
			stuck = 0
		end
	end

	while
		not context.Cancelled
		and not context.Cancelled2
		and nearest.ChargeStart
		and os.clock() - nearest.ChargeStart < 1
	do
		RunService.Heartbeat:Wait()
	end

	return true
end, true, { "Loot" })
return nil
end __DARKLUA_BUNDLE_MODULES.b1=function()local v=__DARKLUA_BUNDLE_MODULES.cache.b1 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.b1=v end return v.c end end do local function __modImpl()const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Bucket = __DARKLUA_BUNDLE_MODULES.v().Items.Field
const FarmParticle = __DARKLUA_BUNDLE_MODULES.bj().FarmParticle

const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

Manager.Add("petals", function(context)
	const field_name = State.FieldName
	const field = if field_name then Bucket[field_name] else nil
	const bucket = if field then field.Petal else nil

	if not bucket then
		return false
	end

	const root = State.Root
	const start_pos = root.Position

	local id
	local nearest, nearestd

	for pos in pairs(bucket) do
		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if
			nearestd and distance >= nearestd
			or not CheckRange(pos, context.Origin, context.Range)
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			continue
		end

		id = pos
		nearest = pos
		nearestd = distance
	end

	return if nearest and id then FarmParticle(nearest, 5, bucket, id, true) else true
end, true, { "Loot" })
return nil
end __DARKLUA_BUNDLE_MODULES.b2=function()local v=__DARKLUA_BUNDLE_MODULES.cache.b2 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.b2=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Bucket = __DARKLUA_BUNDLE_MODULES.v().Items.DupedTokens
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

const GetField = __DARKLUA_BUNDLE_MODULES.E()
const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const RunService = Services.RunService

Manager.Add("dupedtokens", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.dupedtokens = nil
		return true
	end

	
	const field = State.FieldName
	if not field then return false end
	

	const root, humanoid = State.Root, State.Humanoid
	const start_pos = root.Position

	local id
	local nearest, nearestd

	for i, data in Bucket do
		if not data.IconId or not StateConfig.duped_tokens_wl[data.IconId] then
			Bucket[i] = nil
			continue
		end

		const pos = data.Position
		if GetField(pos, data, Bucket, i) ~= field then
			continue
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if
			nearestd and distance >= nearestd
			or context.XFlame and not CheckRange(pos, context.Origin, context.Range)
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			continue
		end

		id = i
		nearest = data
		nearestd = distance
	end

	if not nearest then
		return true
	end

	const start = os.clock()
	local last = start_pos
	local stuck = 0

	while true do
		if context.Cancelled or context.Cancelled2 or id and not Bucket[id] then
			return true
		end

		const dx = nearest.Position.X - start_pos.X
		const dz = nearest.Position.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if nearest.ChargeStart or distance < 16 then
			break
		end

		humanoid:Move(Vector3.new(dx, 0, dz).Unit, false)
		const dt = RunService.PreRender:Wait()

		if os.clock() - start > 0.2 and (root.Position - last).Magnitude < 0.1 then
			stuck += dt
			if stuck > 0.1 then
				return true
			end
		else
			last = root.Position
			stuck = 0
		end
	end

	while
		not context.Cancelled
		and not context.Cancelled2
		and nearest.ChargeStart
		and os.clock() - nearest.ChargeStart < 1
	do
		RunService.Heartbeat:Wait()
	end

	return true
end, true, { "Loot" })
return nil
end __DARKLUA_BUNDLE_MODULES.b3=function()local v=__DARKLUA_BUNDLE_MODULES.cache.b3 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.b3=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const Bucket = __DARKLUA_BUNDLE_MODULES.v().Items.Coconut

const Route = __DARKLUA_BUNDLE_MODULES.bV()

const Services = __DARKLUA_BUNDLE_MODULES.a()
const CoreStats = Services.LocalPlayer.CoreStats
const Capacity = CoreStats.Capacity
const Pollen = CoreStats.Pollen

Manager.Add("coconuts", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.coconuts = nil
		return false
	end

	
	const field = State.FieldName
	if not field then return false end
	

	const convert = StateConfig.convert_coconut_stand
		and Pollen.Value / Capacity.Value * 100 >= StateConfig.convert_coconut_stand_at

	if not convert and not StateConfig.coconuts then
		return true
	end

	return Route(
		context,
		Bucket,
		field,
		2.5,
		64,
		context.XFlame == true,
		nil,
		if convert then Manager.Priorities.preciseavoid else nil
	)
end, true, { "Loot", "NoWait" })
return nil
end __DARKLUA_BUNDLE_MODULES.b4=function()local v=__DARKLUA_BUNDLE_MODULES.cache.b4 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.b4=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Bucket = __DARKLUA_BUNDLE_MODULES.v().Items.Field
const FarmParticle = __DARKLUA_BUNDLE_MODULES.bj().FarmParticle

const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

Manager.Add("tokenlink", function(context)
	const field_name = State.FieldName
	const field = if field_name then Bucket[field_name] else nil
	const bucket = if field then field.TokenLink else nil

	if not bucket then
		return false
	end

	const root = State.Root
	const start_pos = root.Position

	local id, nearest
	local nearestd

	for i, pos in bucket do
		if not context.IgnoreHeight and math.abs(pos.Y - start_pos.Y) > 6 then
			continue
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if
			nearestd and distance >= nearestd
			or context.XFlame and not CheckRange(pos, context.Origin, context.Range)
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			continue
		end

		id = i
		nearest = pos
		nearestd = distance
	end

	return if nearest and id then FarmParticle(nearest, 4, bucket, id, true) else true
end, true, { "IgnorePrio" })

Manager.EnabledTasks.tokenlink = true
return nil
end __DARKLUA_BUNDLE_MODULES.b5=function()local v=__DARKLUA_BUNDLE_MODULES.cache.b5 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.b5=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const FarmParticle = __DARKLUA_BUNDLE_MODULES.bj().FarmParticle
const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

const Bucket = __DARKLUA_BUNDLE_MODULES.v().Items.Field
const GetBuffTile = __DARKLUA_BUNDLE_MODULES.d()
.GetBuffTile

Manager.Add("prioritytoken", function(context, loot)
	const field = State.FieldName
	const bucket = if field then Bucket[field] else nil

	if not bucket then
		return false
	end

	const root = State.Root
	const start_pos = root.Position

	local id_bucket
	local id, nearest, nearestd

	const bucket_loot = bucket.PriorityTokenLoot
	for i, pos in bucket_loot do
		if not context.IgnoreHeight and math.abs(pos.Y - start_pos.Y) > 6 then
			continue
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if
			nearestd and distance >= nearestd
			or context.XFlame and not CheckRange(pos, context.Origin, context.Range)
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			continue
		end

		id_bucket = bucket_loot
		id = i
		nearest = pos
		nearestd = distance
	end

	if not loot then
		const bucket_token = bucket.PriorityToken
		for i, pos in bucket_token do
			if not context.IgnoreHeight and math.abs(pos.Y - start_pos.Y) > 6 then
				continue
			end

			const dx = pos.X - start_pos.X
			const dz = pos.Z - start_pos.Z
			const distance = dx * dx + dz * dz

			if
				nearestd and distance >= nearestd
				or context.XFlame and not CheckRange(pos, context.Origin, context.Range)
				or context.Avoid and Hit(context.Avoid, start_pos, pos)
			then
				continue
			end

			id_bucket = bucket_token
			id = i
			nearest = pos
			nearestd = distance
		end

		const bucket_buff = bucket.BuffToken
		local nearest_time

		for i, data in bucket_buff do
			const pos = data.Pos
			if not context.IgnoreHeight and math.abs(pos.Y - start_pos.Y) > 6 then
				continue
			end

			const dx = pos.X - start_pos.X
			const dz = pos.Z - start_pos.Z
			const distance = dx * dx + dz * dz

			if nearestd and distance >= nearestd then
				continue
			end

			const tile = GetBuffTile(data.Name)
			local time_left = if tile then (tile.TimerDur - (os.time() - tile.TimerStart)) else 0
			local time_left_p = if tile then (time_left / tile.TimerDur) else 0

			if
				time_left > 4
				or nearest_time and time_left_p >= nearest_time
				or not CheckRange(pos, context.Origin, context.Range)
				or context.Avoid and Hit(context.Avoid, start_pos, pos)
			then
				continue
			end

			nearest_time = time_left_p
			id_bucket = bucket_buff
			id = i
			nearest = pos
			nearestd = distance
		end
	end

	return if nearest and id then FarmParticle(nearest, 4, id_bucket, id, true) else true
end, true, { "IgnorePrio" })

Manager.EnabledTasks.prioritytoken = true
return nil
end __DARKLUA_BUNDLE_MODULES.b6=function()local v=__DARKLUA_BUNDLE_MODULES.cache.b6 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.b6=v end return v.c end end do local function __modImpl()const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Bucket = __DARKLUA_BUNDLE_MODULES.v().Items.Cloud
const GetField = __DARKLUA_BUNDLE_MODULES.E()
const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

const FarmParticle = __DARKLUA_BUNDLE_MODULES.bj().FarmParticle
const GetBuffInfo = __DARKLUA_BUNDLE_MODULES.d()
.GetBuffInfo

const function has_boost()	const now = os.time()
	const started = GetBuffInfo"Cloud Boost"
	
if started and now - started < 3 then
		return true
	end

	const start = GetBuffInfo"Cloud Boost+"	
return start ~= nil and now - start < 3
end

Manager.Add("clouds", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.clouds = nil
		return true
	end

	
	const field = State.FieldName
	if not field or has_boost() then return true end
	

	const root = State.Root
	const start_pos = root.Position

	local id
	local nearest, nearestd

	for i, data in Bucket do
		const pos = data.Plane.Position

		if GetField(pos, data, Bucket, i) ~= field then
			continue
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if
			nearestd and distance >= nearestd
			or not CheckRange(pos, context.Origin, context.Range)
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			continue
		end

		id = i
		nearest = data.Plane
		nearestd = distance
	end

	return if nearest and id then FarmParticle(nearest, 8, Bucket, id, nil, nil, true, true) else true
end, true, { "Loot" })
return nil
end __DARKLUA_BUNDLE_MODULES.b7=function()local v=__DARKLUA_BUNDLE_MODULES.cache.b7 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.b7=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Bucket = __DARKLUA_BUNDLE_MODULES.v().Items.Bloom
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

const GetBuffInfo = __DARKLUA_BUNDLE_MODULES.d()
.GetBuffInfo
const GetField = __DARKLUA_BUNDLE_MODULES.E()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

Manager.Add("blooms", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.blooms = nil
		return true
	end

	
	const field = State.FieldName
	if not field then return false end
	

	if
		StateConfig.scorching and GetBuffInfo"Scorching Star Aura"		or StateConfig.pop_star and GetBuffInfo"Pop Star Aura"		
or StateConfig.gummy_star and GetBuffInfo"Gummy Star Aura"	
then
		return true
	end

	const root = State.Root
	const start_pos = root.Position
	local nearest, nearestd

	for i, data in Bucket do
		const pos = data.Position

		if GetField(pos, data, Bucket, i) ~= field then
			continue
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if nearestd and distance >= nearestd or context.Avoid and Hit(context.Avoid, start_pos, pos) then
			continue
		end

		nearest = pos
		nearestd = distance
	end

	if nearest then
		context.Origin = nearest
		context.Range = 25
	end

	return true
end, true, { "Avoid", "Loot", "Range", "Origin" })
return nil
end __DARKLUA_BUNDLE_MODULES.b8=function()local v=__DARKLUA_BUNDLE_MODULES.cache.b8 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.b8=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const GetField = __DARKLUA_BUNDLE_MODULES.E()
const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

const Bucket = __DARKLUA_BUNDLE_MODULES.v().Items.Fuzzbomb
const FarmParticle = __DARKLUA_BUNDLE_MODULES.bj().FarmParticle

Manager.Add("fuzzbombs", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.fuzzbombs = nil
		return true
	end

	const root = State.Root
	const start_pos = root.Position

	
	const field = State.FieldName
	if not field then return false end
	

	local id
	local nearest, nearestd

	for i, data in Bucket do
		const pos = data.Plane.Position

		if GetField(pos, data, Bucket, i) ~= field then
			continue
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if
			nearestd and distance >= nearestd
			or not CheckRange(pos, context.Origin, context.Range)
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			continue
		end

		id = i
		nearest = data.Plane
		nearestd = distance
	end

	return if nearest and id then FarmParticle(nearest, 2, Bucket, id, true, nil, true) else true
end, true, { "Loot" })
return nil
end __DARKLUA_BUNDLE_MODULES.b9=function()local v=__DARKLUA_BUNDLE_MODULES.cache.b9 if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.b9=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Bucket = __DARKLUA_BUNDLE_MODULES.v().Items.Bubble
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

const FarmParticle = __DARKLUA_BUNDLE_MODULES.bj().FarmParticle
const GetBuffInfo = __DARKLUA_BUNDLE_MODULES.d()
.GetBuffInfo

const GetField = __DARKLUA_BUNDLE_MODULES.E()
const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

Manager.Add("bubbles", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.bubbles = nil
		return true
	end

	
	const field = State.FieldName
	if not field then return false end
	

	if
		not StateConfig.bubbles
		and not (StateConfig.pop_star and (GetBuffInfo"Pop Star Aura"or GetBuffInfo"Tidal Surge"))
	then
		return true
	end

	const root = State.Root
	const start_pos = root.Position

	local id
	local nearest, nearestd

	for i, data in Bucket do
		const pos = data.Position

		if GetField(pos, data, Bucket, i) ~= field then
			continue
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if
			nearestd and distance >= nearestd
			or not CheckRange(pos, context.Origin, context.Range)
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			continue
		end

		id = i
		nearest = pos
		nearestd = distance
	end

	return if nearest and id then FarmParticle(nearest, 8.5, Bucket, id, true) else true
end, true, { "Loot" })
return nil
end __DARKLUA_BUNDLE_MODULES.ca=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ca if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ca=v end return v.c end end do local function __modImpl()const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Bucket = __DARKLUA_BUNDLE_MODULES.v().Items.Flame
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

const GetField = __DARKLUA_BUNDLE_MODULES.E()
const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

const GetBuffInfo = __DARKLUA_BUNDLE_MODULES.d()
.GetBuffInfo
const FarmParticle = __DARKLUA_BUNDLE_MODULES.bj().FarmParticle

const RANGE = 15
const RANGE_SQ = RANGE * RANGE

Manager.Add("flames", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.flames = nil
		return true
	end

	const field = State.FieldName
	const field_pos = State.FieldPosition
	const field_size = State.FieldSize

	if not field or not field_pos or not field_size then
		return false
	end

	const flame = if StateConfig.flames then GetBuffInfo"Flame Heat"else nil
	local _, scorching

	if StateConfig.scorching then
		_, scorching = GetBuffInfo"Scorching Star Aura"	end

	if
		(not flame or os.time() - flame <= 4)
		and (not scorching or StateConfig.scorching_score ~= 0 and scorching >= StateConfig.scorching_score)
	then
		return true
	end

	const allowed = {}

	for pos, data in Bucket do
		
		if GetField(pos, data, Bucket, pos) ~= field
			or not CheckRange(pos, context.Origin, context.Range)
		then
			continue
		end

		allowed[pos] = true
	end

	const start_pos = State.Root.Position
	const start_pos_y = start_pos.Y

	const half_x = field_size.X * 0.5
	const half_z = field_size.Z * 0.5

	local best_count = 0
	local best_pos, best_dist

	for x = field_pos.X - half_x, field_pos.X + half_x, 3 do
		for z = field_pos.Z - half_z, field_pos.Z + half_z, 3 do
			local count = 0
			local dist = 0

			for pos in allowed do
				const dx = pos.X - x
				const dz = pos.Z - z
				const distance = dx * dx + dz * dz

				if distance <= RANGE_SQ then
					count += 1
					dist += distance
				end
			end

			if count > best_count or best_dist and count == best_count and count > 0 and dist < best_dist then
				best_dist = dist
				best_count = count
				best_pos = Vector3.new(x, 0, z)
			end

			if
				(count > best_count or best_dist and count == best_count and count > 0 and dist < best_dist)
				and not (context.Avoid and Hit(context.Avoid, start_pos, Vector3.new(x, start_pos_y, z)))
			then
				best_dist = dist
				best_count = count
				best_pos = Vector3.new(x, 0, z)
			end
		end
	end

	return if best_pos then FarmParticle(best_pos, 5) else true
end, true, { "Loot" })
return nil
end __DARKLUA_BUNDLE_MODULES.cb=function()local v=__DARKLUA_BUNDLE_MODULES.cache.cb if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.cb=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const GetField = __DARKLUA_BUNDLE_MODULES.E()

const Items = __DARKLUA_BUNDLE_MODULES.v().Items
const Balloons = Items.Balloon
const Marks = Items.Mark















const BALLOON_RADIUS = 10
const CHECK_INTERVAL = 0.25

local active_zones
local next_check = 0

const function get_min_dist_sq(origin, group)	
local min_dist = math.huge
	const ox = origin.X
	const oz = origin.Z

	for _, zone in group do
		const dx = zone.x - ox
		const dz = zone.z - oz
		const distance = dx * dx + dz * dz

		if distance < min_dist then
			min_dist = distance
		end
	end

	return min_dist
end

const function add_zone(zone_data, pos, radius)
	const index = zone_data.count + 1
	zone_data.count = index
	zone_data.x[index] = pos.X
	zone_data.z[index] = pos.Z
	zone_data.r[index] = radius
	zone_data.counts[index] = 1
end

const function collect_zones(field)	
const zone_data = {
		x = {},
		z = {},
		r = {},
		counts = {},
		count = 0,
	}

	if StateConfig.balloons then
		for i, data in Balloons do
			const pos = data.Body.Position
			if GetField(pos, data, Balloons, i) == field then
				add_zone(zone_data, pos, BALLOON_RADIUS)
			end
		end
	end

	if StateConfig.marks then
		for i, data in Marks do
			const pos = data.Position
			if GetField(pos, data, Marks, i) == field then
				add_zone(zone_data, pos, data.Radius)
			end
		end
	end

	return zone_data
end

const function build_group(zone_data, center_index, expected_count)	
const x, z, r = zone_data.x, zone_data.z, zone_data.r
	const center_x = x[center_index]
	const center_z = z[center_index]
	const center_radius = r[center_index]

	const group = {
		{ x = center_x, z = center_z, radius_sq = center_radius * center_radius },
	}

	if expected_count <= 1 then
		return group
	end

	local size = 1
	for i = 1, zone_data.count do
		if i == center_index then
			continue
		end

		const dx = center_x - x[i]
		const dz = center_z - z[i]
		const distance = dx * dx + dz * dz

		const radius = r[i]
		const radius_sum = center_radius + radius

		if distance < radius_sum * radius_sum then
			size += 1
			group[size] = { x = x[i], z = z[i], radius_sq = radius * radius }
		end
	end

	return group
end

const function find_best_overlap(zone_data)	
const total_zones = zone_data.count
	if total_zones == 0 then
		return nil
	end

	const x = zone_data.x
	const z = zone_data.z
	const r = zone_data.r
	const counts = zone_data.counts

	if total_zones == 1 then
		const radius = r[1]
		return { { x = x[1], z = z[1], radius_sq = radius * radius } }
	end

	local max_count = 0
	local best_index = 1
	local tie_count = 0

	for i = 1, total_zones do
		const current_x = x[i]
		const current_z = z[i]
		const current_radius = r[i]
		local overlap_count = counts[i]

		for j = i + 1, total_zones do
			const dx = current_x - x[j]
			const dz = current_z - z[j]
			const distance = dx * dx + dz * dz
			const radius_sum = current_radius + r[j]

			if distance < radius_sum * radius_sum then
				overlap_count += 1
				counts[j] += 1
			end
		end

		counts[i] = overlap_count

		if overlap_count > max_count then
			max_count = overlap_count
			best_index = i
			tie_count = 1
		elseif overlap_count == max_count then
			tie_count += 1
		end
	end

	if tie_count == 1 then
		return build_group(zone_data, best_index, max_count)
	end

	const start_pos = State.Root.Position
	local best_dist = math.huge
	local best_group

	for i = 1, total_zones do
		if counts[i] ~= max_count then
			continue
		end

		const group = build_group(zone_data, i, max_count)
		const dist = get_min_dist_sq(start_pos, group)

		if not best_group or dist < best_dist then
			best_dist = dist
			best_group = group
		end
	end

	return best_group
end

const function CheckOverlap(pos)	
if not active_zones then
		return true
	end

	const px = pos.X
	const pz = pos.Z

	for _, zone in active_zones do
		const dx = px - zone.x
		const dz = pz - zone.z

		if dx * dx + dz * dz < zone.radius_sq then
			return true
		end
	end

	return false
end

Manager.Add("overlap", function()	
const now = os.clock()
	if now < next_check then
		return true
	end

	next_check = now + CHECK_INTERVAL
	const field = State.FieldName

	if not field then
		return false
	end

	active_zones = find_best_overlap(collect_zones(field))
	return true
end, true, { "Loot" })

return CheckOverlap
end __DARKLUA_BUNDLE_MODULES.cc=function()local v=__DARKLUA_BUNDLE_MODULES.cache.cc if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.cc=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.b()

const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Bucket = __DARKLUA_BUNDLE_MODULES.v().Items.Field
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

const CheckOverlap = __DARKLUA_BUNDLE_MODULES.cc()
const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()

const FarmParticle = __DARKLUA_BUNDLE_MODULES.bj().FarmParticle
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

const function get_token(
	context,
	field,
	nearestd,
	start_pos
)	
local id_bucket	
local id, nearest

	if context.Loot2 or not context.Loot and StateConfig.honey_tokens then
		const bucket = field.TreatToken
		for i, pos in bucket do
			if not context.IgnoreHeight and math.abs(pos.Y - start_pos.Y) > 6 then
				continue
			end

			const dx = pos.X - start_pos.X
			const dz = pos.Z - start_pos.Z
			const distance = dx * dx + dz * dz

			if
				nearestd and distance >= nearestd
				or not CheckRange(pos, context.Origin, context.Range)
				or context.Avoid and Hit(context.Avoid, start_pos, pos)
			then
				continue
			end

			if
				context.Loot
				or context.Avoid
				or not StateConfig.balloons and not StateConfig.marks
				or CheckOverlap(pos)
			then
				id_bucket = bucket
				id = i
				nearest = pos
				nearestd = distance
			end
		end
	end

	const bucket_buff = field.BuffToken
	for i, data in bucket_buff do
		const pos = data.Pos
		if not context.IgnoreHeight and math.abs(pos.Y - start_pos.Y) > 6 then
			continue
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if
			nearestd and distance >= nearestd
			or not CheckRange(pos, context.Origin, context.Range)
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			continue
		end

		if context.Loot or context.Avoid or not StateConfig.balloons and not StateConfig.marks or CheckOverlap(pos) then
			id_bucket = bucket_buff
			id = i
			nearest = pos
			nearestd = distance
		end
	end

	const bucket_token = field.Token
	for i, pos in bucket_token do
		if not context.IgnoreHeight and math.abs(pos.Y - start_pos.Y) > 6 then
			continue
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if
			nearestd and distance >= nearestd
			or not CheckRange(pos, context.Origin, context.Range)
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			continue
		end

		if context.Loot or context.Avoid or not StateConfig.balloons and not StateConfig.marks or CheckOverlap(pos) then
			id_bucket = bucket_token
			id = i
			nearest = pos
			nearestd = distance
		end
	end

	if context.IgnorePrio then
		for _, bucket in { field.PriorityToken, field.PriorityTokenLoot, field.TokenLink } do
			for i, pos in bucket do
				if not context.IgnoreHeight and math.abs(pos.Y - start_pos.Y) > 6 then
					continue
				end

				const dx = pos.X - start_pos.X
				const dz = pos.Z - start_pos.Z
				const distance = dx * dx + dz * dz

				if
					nearestd and distance >= nearestd
					or not CheckRange(pos, context.Origin, context.Range)
					or context.Avoid and Hit(context.Avoid, start_pos, pos)
				then
					continue
				end

				id_bucket = bucket
				id = i
				nearest = pos
				nearestd = distance
			end
		end
	end

	return id_bucket, id, nearest, nearestd
end

Manager.Add("token", function(context)
	const root = State.Root
	const start_pos = root.Position

	local id_bucket
	local id, nearest, nearestd

	if context.IgnoreField then
		for _, field in Bucket do
			const id_bucket2, id2, nearest2, nearestd2 = get_token(context, field, nearestd, start_pos)

			if nearest2 then
				id_bucket, id, nearest, nearestd = id_bucket2, id2, nearest2, nearestd2
			end
		end
	else
		const field_name = State.FieldName
		const field = if field_name then Bucket[field_name] else nil

		if not field then
			return false
		end

		id_bucket, id, nearest, nearestd = get_token(context, field, nearestd, start_pos)
	end

	return if nearest and id then FarmParticle(nearest, 4, id_bucket, id, true) else true
end, true)

Manager.EnabledTasks.token = true
return nil
end __DARKLUA_BUNDLE_MODULES.cd=function()local v=__DARKLUA_BUNDLE_MODULES.cache.cd if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.cd=v end return v.c end end do local function __modImpl()
const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const Bucket = __DARKLUA_BUNDLE_MODULES.v().Items.Leaves
const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State

const FarmParticle = __DARKLUA_BUNDLE_MODULES.bj().FarmParticle
const RunService = __DARKLUA_BUNDLE_MODULES.a()
.RunService

const CheckOverlap = __DARKLUA_BUNDLE_MODULES.cc()
const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()

const GetField = __DARKLUA_BUNDLE_MODULES.E()
const Hit = __DARKLUA_BUNDLE_MODULES.bL()

Manager.Add("leaves", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.leaves = nil
		return true
	end

	
	const field = State.FieldName
	if not field then return false end
	

	const root = State.Root
	const start_pos = root.Position

	local id
	local nearest, nearestd

	for i, data in Bucket do
		const pos = i.Position

		if GetField(pos, data, Bucket, i) ~= field then
			continue
		end

		const dx = pos.X - start_pos.X
		const dz = pos.Z - start_pos.Z
		const distance = dx * dx + dz * dz

		if
			nearestd and distance >= nearestd
			or not CheckRange(pos, context.Origin, context.Range)
			or context.Avoid and Hit(context.Avoid, start_pos, pos)
		then
			continue
		end

		if context.Loot or context.Avoid or not StateConfig.balloons and not StateConfig.marks or CheckOverlap(pos) then
			id = i
			nearest = pos
			nearestd = distance
		end
	end

	if not nearest then
		return true
	end

	if not FarmParticle(nearest, 4, Bucket, id) then
		return false
	end

	while not context.Cancelled and not context.Cancelled2 and id and Bucket[id] do
		RunService.Heartbeat:Wait()
	end

	return true
end, true, { "Loot" })
return nil
end __DARKLUA_BUNDLE_MODULES.ce=function()local v=__DARKLUA_BUNDLE_MODULES.cache.ce if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.ce=v end return v.c end end do local function __modImpl()const Manager = __DARKLUA_BUNDLE_MODULES.g()
const State = __DARKLUA_BUNDLE_MODULES.f()

const CheckOverlap = __DARKLUA_BUNDLE_MODULES.cc()
const CheckRange = __DARKLUA_BUNDLE_MODULES.bQ()
const WaitWhile = __DARKLUA_BUNDLE_MODULES.a()
.WaitWhile

const GetMesh = __DARKLUA_BUNDLE_MODULES.bY()
const GetPath = __DARKLUA_BUNDLE_MODULES.bi().GetPath
const FarmParticle = __DARKLUA_BUNDLE_MODULES.bj().FarmParticle

const StateConfig = __DARKLUA_BUNDLE_MODULES.h().State
const ATTEMPTS = 100

Manager.Add("flower", function(context)
	const field = State.FieldName
	const field_pos = State.FieldPosition
	const field_size = State.FieldSize

	if not field or not field_pos or not field_size then
		return false
	end

	const start_pos = State.Root.Position
	const x, z = field_size.X, field_size.Z

	if context.Avoid then
		const mesh = GetMesh(field_pos, field_size, context.Avoid)
		const ids = mesh.PointIds
		const count = #ids

		if count > 0 then
			for _ = 1, ATTEMPTS do
				const flower = mesh.Waypoints[ids[math.random(1, count)] ]
				const dx = flower.X - start_pos.X
				const dz = flower.Z - start_pos.Z
				const distance = dx * dx + dz * dz

				if distance < 36 or not CheckRange(flower, context.Origin, context.Range) then
					continue
				end

				
				const path = GetPath(start_pos, flower, nil, mesh.Waypoints, mesh.Connections)

				if context.Cancelled or context.Cancelled2 then
					return false
				end

				if not path then
					continue
				end

				for _, point in path do
					if not FarmParticle(point.Position, 4) then
						return false
					end
				end

				return true
			end
		end
	else
		const range = if context.Origin then context.Range else nil
		const range_sq = if range then range * range else math.huge

		const origin = if range then context.Origin or start_pos else start_pos
		const check_overlap = not context.Loot and (StateConfig.balloons or StateConfig.marks)
		const half_x, half_z = x / 2, z / 2

		for _ = 1, ATTEMPTS do
			const flower_x = field_pos.X + math.random(-half_x, half_x)
			const flower_z = field_pos.Z + math.random(-half_z, half_z)

			const dx = flower_x - origin.X
			const dz = flower_z - origin.Z
			const distance = dx * dx + dz * dz

			if distance > 36 and distance < range_sq then
				const flower = Vector3.new(flower_x, 0, flower_z)
				if not check_overlap or CheckOverlap(flower) then
					return FarmParticle(flower, 4)
				end
			end
		end
	end

	context.Priority = Manager.Priorities.preciseavoid
	WaitWhile(function()
		return not context.Cancelled and not context.Cancelled2
	end, 0.25)

	return true
end, true, { "IgnoreFlower" })

Manager.EnabledTasks.flower = true
return nil
end __DARKLUA_BUNDLE_MODULES.cf=function()local v=__DARKLUA_BUNDLE_MODULES.cache.cf if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.cf=v end return v.c end end do local function __modImpl()__DARKLUA_BUNDLE_MODULES.bu()
__DARKLUA_BUNDLE_MODULES.bv()
__DARKLUA_BUNDLE_MODULES.bw()
__DARKLUA_BUNDLE_MODULES.y()__DARKLUA_BUNDLE_MODULES.by()
__DARKLUA_BUNDLE_MODULES.bz()
__DARKLUA_BUNDLE_MODULES.Q()
__DARKLUA_BUNDLE_MODULES.bA()
__DARKLUA_BUNDLE_MODULES.bC()
__DARKLUA_BUNDLE_MODULES.bD()
__DARKLUA_BUNDLE_MODULES.bE()
__DARKLUA_BUNDLE_MODULES.bG()
__DARKLUA_BUNDLE_MODULES.bH()
__DARKLUA_BUNDLE_MODULES.bI()
__DARKLUA_BUNDLE_MODULES.bJ()
__DARKLUA_BUNDLE_MODULES.bK()
__DARKLUA_BUNDLE_MODULES.bN()
__DARKLUA_BUNDLE_MODULES.bO()
__DARKLUA_BUNDLE_MODULES.bP()
__DARKLUA_BUNDLE_MODULES.bR()
__DARKLUA_BUNDLE_MODULES.bS()
__DARKLUA_BUNDLE_MODULES.bT()
__DARKLUA_BUNDLE_MODULES.bU()
__DARKLUA_BUNDLE_MODULES.bW()
__DARKLUA_BUNDLE_MODULES.bZ()
__DARKLUA_BUNDLE_MODULES.b0()
__DARKLUA_BUNDLE_MODULES.b1()
__DARKLUA_BUNDLE_MODULES.b2()
__DARKLUA_BUNDLE_MODULES.b3()
__DARKLUA_BUNDLE_MODULES.b4()
__DARKLUA_BUNDLE_MODULES.b5()
__DARKLUA_BUNDLE_MODULES.b6()
__DARKLUA_BUNDLE_MODULES.b7()
__DARKLUA_BUNDLE_MODULES.b8()
__DARKLUA_BUNDLE_MODULES.b9()
__DARKLUA_BUNDLE_MODULES.ca()
__DARKLUA_BUNDLE_MODULES.cb()
__DARKLUA_BUNDLE_MODULES.cc()
__DARKLUA_BUNDLE_MODULES.cd()
__DARKLUA_BUNDLE_MODULES.ce()
__DARKLUA_BUNDLE_MODULES.cf()









return true
end __DARKLUA_BUNDLE_MODULES.cg=function()local v=__DARKLUA_BUNDLE_MODULES.cache.cg if not v then v={c=__modImpl()}__DARKLUA_BUNDLE_MODULES.cache.cg=v end return v.c end end end



while not game:IsLoaded() do
	task.wait()
end

const Services = __DARKLUA_BUNDLE_MODULES.a()
const Player = Services.LocalPlayer

Services.WaitWhile(function()
	const gui = Player.PlayerGui:FindFirstChild"LoadingScreenGui"	
const message = if gui then gui:FindFirstChild"LoadingMessage"else nil
	return not message or message:IsA"GuiObject"and message.Visible
end, 10)


if _G.loading then return end
_G.loading = true

if not __DARKLUA_BUNDLE_MODULES.z()() then
	return
end


const LibraryConfigActions = __DARKLUA_BUNDLE_MODULES.az()
__DARKLUA_BUNDLE_MODULES.i().Load()

const ConfigSchema = __DARKLUA_BUNDLE_MODULES.aK()
const Config = __DARKLUA_BUNDLE_MODULES.h()
Config.GenerateDefaults(ConfigSchema)
Config.GenerateDefaults(__DARKLUA_BUNDLE_MODULES.ax()
.Schemas)
__DARKLUA_BUNDLE_MODULES.U()
.LoadPlayerConfig(__DARKLUA_BUNDLE_MODULES.V()
.LoadConfig)

const Title = __DARKLUA_BUNDLE_MODULES.aL()
const Library = __DARKLUA_BUNDLE_MODULES.a0()(Title)
Library:Load(ConfigSchema)
LibraryConfigActions(Library)
_G.loading = nil

const ClaimHive = __DARKLUA_BUNDLE_MODULES.bk()
ClaimHive()
__DARKLUA_BUNDLE_MODULES.bs()
__DARKLUA_BUNDLE_MODULES.cg()
__DARKLUA_BUNDLE_MODULES.bx().Start()
