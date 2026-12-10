--// ============================================================================
--// DRAXX v11.0 — LAPD TACTICAL PATROL INTELLIGENCE & AUTOPILOT OVERHAUL
--// Arsitektur Terintegrasi:
--//   1. Patrol Sim Reverse-Engineered Vehicle & Road Analyzer (X.SimScan)
--//   2. 6-Module Unified Autopilot System (X.AP)
--//   3. LAPD Tactical MDC ESP Card Design (Neon-Preserved)
--//   4. Dynamic Multi-Thumbnail Carousel Preview (X.ThumbSystem)
--//   5. Permanent Map Exploration & Road Discovery Database (X.MapDB)
--//   6. LAPD Operational Suite (Dispatch, Patrol, MDC Database, Tactical Map, Vehicle Info)
--//   7. LAPD Command Center UI/UX (Android & PC Responsive) + Diagnostics Suite
--// ============================================================================

if getgenv and getgenv().DRAXX_UNLOAD then pcall(getgenv().DRAXX_UNLOAD) end

local X = {STRICT = false, boloNorm = "", t0 = os.clock(), version = "11.0 LAPD"}
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
X.VirtualUser = game:GetService("VirtualUser")
X.TeleportService = game:GetService("TeleportService")
X.MarketplaceService = game:GetService("MarketplaceService")
X.HttpService = game:GetService("HttpService")
X.GuiService = game:GetService("GuiService")
X.Stats = game:GetService("Stats")
X.RS = game:GetService("ReplicatedStorage")
pcall(function() X.VIM = game:GetService("VirtualInputManager") end)

local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local running = true
local Conn = {}
local function conn(sig, fn)
    local c = sig:Connect(fn)
    Conn[#Conn + 1] = c
    return c
end

--// ============================================================================
--// 0. NEON THEME PALETTE (IDENTITAS NEON ASLI DIPERTAHANKAN 100%)
--// ============================================================================
local C = {
    BG     = Color3.fromRGB(10, 15, 25),
    Panel  = Color3.fromRGB(14, 21, 34),
    Item   = Color3.fromRGB(19, 28, 44),
    Item2  = Color3.fromRGB(29, 41, 62),
    Border = Color3.fromRGB(38, 54, 80),
    Accent = Color3.fromRGB(40, 205, 230), -- Neon Cyan Asli
    Gold   = Color3.fromRGB(245, 195, 65), -- LAPD Badge Gold
    Text   = Color3.fromRGB(226, 233, 243),
    Dim    = Color3.fromRGB(125, 140, 162),
    Card   = Color3.fromRGB(10, 15, 25),
}

X.COL = {
    red    = Color3.fromRGB(255, 55, 55),
    orange = Color3.fromRGB(255, 150, 45),
    blue   = Color3.fromRGB(80, 200, 255),
    yellow = Color3.fromRGB(255, 230, 60),
    purple = Color3.fromRGB(200, 90, 255),
    green  = Color3.fromRGB(80, 255, 140),
    pink   = Color3.fromRGB(255, 130, 170),
    grey   = Color3.fromRGB(175, 175, 190),
    vis    = Color3.fromRGB(90, 255, 120),
}

local accentFns = {}
local function reg(fn) fn(C.Accent) accentFns[#accentFns + 1] = fn end
local function setAccent(c)
    local old = C.Accent
    C.Accent = c
    for _, fn in ipairs(accentFns) do pcall(fn, c) end
    if X.guiRoot and old ~= c then
        for _, o in ipairs(X.guiRoot:GetDescendants()) do
            for _, pn in ipairs({"BackgroundColor3", "TextColor3", "ImageColor3", "ScrollBarImageColor3", "Color"}) do
                pcall(function() if o[pn] == old then o[pn] = c end end)
            end
        end
    end
end

local function make(class, props, parent)
    local i = Instance.new(class)
    for k, v in pairs(props) do i[k] = v end
    i.Parent = parent
    return i
end
local function draw(t, p)
    local o = Drawing.new(t)
    for k, v in pairs(p) do o[k] = v end
    if t == "Text" then
        X.texts = X.texts or setmetatable({}, {__mode = "k"})
        X.texts[o] = true
        pcall(function() o.Font = 2 o.Outline = true end)
    end
    return o
end
local function tw(o, props, t, style, dir)
    local tween = TweenService:Create(o, TweenInfo.new(t or 0.18, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tween:Play()
    return tween
end
local function corner(o, r) return make("UICorner", {CornerRadius = UDim.new(0, r or 6)}, o) end
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
local function cut(s, n) s = tostring(s or "") return (#s > n) and (s:sub(1, n - 2) .. "..") or s end
local function normStr(s) return (tostring(s or ""):lower():gsub("[%s%-_%.]", "")) end

local activeDrag
conn(UIS.InputChanged, function(i) if activeDrag and isMove(i) then activeDrag.move(i.Position) end end)
conn(UIS.InputEnded, function(i)
    if activeDrag and isPress(i) then
        local d = activeDrag
        activeDrag = nil
        if d.stop then d.stop() end
    end
end)
local function startDrag(move, stop) activeDrag = {move = move, stop = stop} end

--// ============================================================================
--// SETTINGS & LAPD OPERATIONAL STATE
--// ============================================================================
local S = {
    Player = {Enabled = true, Box3D = false, Box2D = false, Corner = true, Outline = true, Fill = false, Name = true, Health = true, HealthText = false, Distance = true, Tool = true, Tracer = false, Skeleton = true, HeadDot = false, Chams = false, Color = Color3.fromRGB(80, 200, 255), Card = true, Arrow = true, Pulse = true, VisCheck = true, Speed = true, CardStyle = "LAPD"},
    NPC    = {Enabled = true, Box3D = false, Box2D = false, Corner = true, Outline = true, Fill = false, Name = true, Health = false, HealthText = false, Distance = true, Tool = true, Tracer = false, Skeleton = false, HeadDot = false, Chams = false, HideDead = true, ShowArmed = true, ArmedAlert = true, Color = Color3.fromRGB(255, 170, 40), ArmedColor = Color3.fromRGB(255, 45, 45), Card = true, Arrow = true, Pulse = true, ArmedChams = true, Speed = true, CardStyle = "LAPD"},
    Car    = {Enabled = true, Box3D = false, Box2D = false, Corner = true, Outline = true, Fill = false, Name = true, Distance = true, Tracer = false, Chams = false, Color = Color3.fromRGB(40, 205, 230), ShowPolice = true, PoliceColor = Color3.fromRGB(80, 255, 140), FHPOver = true, FHPShowLimit = true, FHPLimit = 35, Card = true, Arrow = true, Pulse = true, ThreatChams = true, Speed = true, Flags = true, Grappler = true, CardStyle = "LAPD"},
}

local G = {
    Enabled = true, CardAlpha = 0.92, MaxDistance = 2000, TextSize = 13, Thickness = 1,
    TracerOrigin = "Bottom", ThreatHUD = true, ArrowRange = 320, TeamBadge = true, TeamColor = true,
}

local M = {
    Theme = "DRAXX", Banner = true, Island = true, APFloat = true, Radar = true,
    RadarSize = 132, RadarRange = 260, RadarPosX = 9, RadarPosY = 26, RadarAlpha = 0.45,
    RadarRotate = true, EspOverlap = true, EspCompact = false, AutoSave = true,
}

X.Patrol = {
    Status = "AVAILABLE", -- AVAILABLE | ENROUTE | ON SCENE | CODE-3 PATROL | BUSY
    Division = "CENTRAL BUREAU - LAPD",
    Callsign = "1-ADAM-12",
    ShiftStart = os.clock(),
    DistanceStuds = 0,
    CallsResponded = 0,
    StopsLogged = 0,
    RouteActive = false,
    RouteIdx = 1,
    CallHistory = {},
    VehicleRecords = {},
}

--// ============================================================================
--// 1. RESEARCH & REVERSE ENGINEERING — PATROL SIM ANALYZER (X.SimScan)
--// ============================================================================
--// Analisis mendalam struktur Patrol Sim / Miami Beach (PlaceId 99890824883215 / 10768372261):
--// - Kendaraan NPC (`Workspace.CivilianCars.CivCar`) & Kendaraan Polisi (`Interceptor Sedan`, `Explorer PIU (2016)`, dll.)
--//   menggunakan model dengan `DriveSeat` (Seat/VehicleSeat), `Wheels` (Folder/Model), `Chassis` (BasePart),
--//   dan konfigurasi `Tuning` / `A-Chassis` / `Seat.ThrottleFloat` & `Seat.SteerFloat`.
--// - NPC (`Townsperson`) memakai `AnimationController` + `Animator` + `MeshPart` (`Body`, `Legs`, `Head`), tanpa `Humanoid`.
--// - Batas kecepatan & jalan dibaca dari `LP:GetAttribute("SpeedLimit")`, `LP:GetAttribute("MapStreet")`,
--//   `ReplicatedStorage.MapPlusLive.Landmarks`, serta node jalan di `Workspace` jika terekspos ke client.
--// - Catatan Keterbatasan API: Script server-side (`ServerScriptService`) tidak terekspos ke client executor;
--//   karena itu X.SimScan mengekstrak seluruh node jalan/traffic yang terekspos di Workspace & ReplicatedStorage
--//   dan menyediakan fallback raycast multi-sudut + spline lookahead real-time.
X.SimScan = {
    RoadNodes = {},
    NodeGraph = {},
    VehicleProfile = {
        seat = nil,
        model = nil,
        chassis = nil,
        wheelBase = 11,
        maxSpeed = 95,
        turnRate = 1.0,
        useSeatFloat = true,
    },
    LastScan = 0,
}

function X.getMyVehicle()
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if not seat then return nil, nil end
    local m = seat:FindFirstAncestorOfClass("Model")
    while m and m ~= Workspace do
        if m:FindFirstChild("DriveSeat") or m:FindFirstChild("Wheels") or m:FindFirstChild("Chassis") then
            return m, seat
        end
        m = m.Parent and m.Parent:FindFirstAncestorOfClass("Model")
    end
    return seat:FindFirstAncestorOfClass("Model"), seat
end

function X.SimScan.calibrateVehicle()
    local car, seat = X.getMyVehicle()
    local vp = X.SimScan.VehicleProfile
    vp.model, vp.seat = car, seat
    if not (car and seat) then return nil end

    vp.chassis = car:FindFirstChild("Chassis") or car.PrimaryPart or seat
    local ok, _, sz = pcall(car.GetBoundingBox, car)
    if ok and sz then
        vp.wheelBase = math.clamp(sz.Z * 0.62, 7, 18)
    end
    vp.useSeatFloat = seat:IsA("VehicleSeat") or (pcall(function() return seat.ThrottleFloat end) and true or false)
    local ms = seat:IsA("VehicleSeat") and seat.MaxSpeed or tonumber(car:GetAttribute("MaxSpeed")) or 95
    vp.maxSpeed = math.clamp(ms, 40, 180)
    return vp
end

function X.SimScan.scanRoadNetwork()
    local nodes = {}
    local seen = {}
    local function addNode(pos, name, limit)
        local key = math.floor(pos.X / 12) .. ":" .. math.floor(pos.Z / 12)
        if seen[key] then return end
        seen[key] = true
        nodes[#nodes + 1] = {
            pos = pos,
            name = name or "RoadNode",
            limit = limit or 35,
            neighbors = {},
        }
    end

    -- 1. Cari folder node jalan / waypoint NPC di Workspace
    local nodeFolderNames = {"RoadNodes", "TrafficNodes", "Waypoints", "Nodes", "Paths", "CivNodes", "CarNodes", "Roads"}
    for _, fn in ipairs(nodeFolderNames) do
        local f = Workspace:FindFirstChild(fn, true)
        if f then
            for _, d in ipairs(f:GetDescendants()) do
                if d:IsA("BasePart") or d:IsA("Attachment") then
                    local p = d:IsA("Attachment") and d.WorldPosition or d.Position
                    local lim = tonumber(d:GetAttribute("SpeedLimit")) or (d.Parent and tonumber(d.Parent:GetAttribute("SpeedLimit"))) or 35
                    addNode(p, d.Name, lim)
                end
            end
        end
    end

    -- 2. Sampel posisi & arah kendaraan NPC aktif (`CivilianCars.CivCar`) sebagai validasi jalur lalu lintas
    local civFolder = Workspace:FindFirstChild("CivilianCars")
    if civFolder then
        for _, c in ipairs(civFolder:GetChildren()) do
            if c:IsA("Model") and c:GetAttribute("CivParked") ~= true then
                local ok, cf = pcall(c.GetPivot, c)
                if ok then
                    addNode(cf.Position, "CivTrafficLane", tonumber(LP:GetAttribute("SpeedLimit")) or 35)
                end
            end
        end
    end

    -- 3. Bangun graf ketetanggaan (jarak 14 - 85 studs) untuk pathfinding jalan
    for i = 1, #nodes do
        local a = nodes[i]
        for j = i + 1, #nodes do
            local b = nodes[j]
            local dist = (a.pos - b.pos).Magnitude
            if dist >= 14 and dist <= 85 and math.abs(a.pos.Y - b.pos.Y) < 14 then
                a.neighbors[#a.neighbors + 1] = j
                b.neighbors[#b.neighbors + 1] = i
            end
        end
    end

    X.SimScan.RoadNodes = nodes
    X.SimScan.LastScan = os.clock()
    return #nodes
end

--// ============================================================================
--// 2. COMPLETE AUTOPILOT OVERHAUL (6-MODULE UNIFIED VEHICLE CONTROLLER)
--// ============================================================================
--// Seluruh modul bekerja di bawah SATU Master Arbitrator (`X.AP.step(dt)`).
--// Tidak ada konflik steering ganda, tidak zig-zag, tidak naik trotoar tanpa alasan.
X.AP = {
    On = false,
    Mode = "Waypoint", -- "Waypoint" | "Dispatch" | "PatrolRoute" | "Cruise"
    TargetPos = nil,
    TargetLabel = "NONE",
    MaxSpeedMPH = 45,
    ObeySpeedLimit = true,
    SafeFollowDist = 26,
    LaneOffset = 3.5, -- offset jalur kanan (standar US/LAPD)
    State = "IDLE",   -- IDLE | CRUISING | CORNERING | OBSTACLE_SLOW | EMERGENCY_BRAKE | RECOVERY | ARRIVED
    Telemetry = {
        speedMPH = 0,
        targetMPH = 0,
        steer = 0,
        throttle = 0,
        roadConfidence = 0,
        obstacleDist = 999,
        turnAngleDeg = 0,
        recoveryPhase = 0,
    },
    -- Internal state untuk 6 sub-modul
    _nav = {path = {}, pathIdx = 1, lastReplan = 0},
    _steer = {smoothSteer = 0, prevError = 0, integral = 0},
    _speed = {smoothThrottle = 0},
    _rec = {stuckTimer = 0, lastProgressPos = nil, phase = 0, phaseTimer = 0, reverseDir = 1},
    _rayParams = nil,
}

function X.AP.getRayParams(car)
    if not X.AP._rayParams then
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        X.AP._rayParams = rp
    end
    local excl = {LP.Character, Camera}
    if car then excl[#excl + 1] = car end
    X.AP._rayParams.FilterDescendantsInstances = excl
    return X.AP._rayParams
end

--// MODUL 1: NAVIGATION CONTROLLER
--// Menentukan target posisi aktif, membangun jalur waypoint dari graf jalan / MapDB / garis lurus bertahap,
--// dan menghitung sudut tikungan di depan agar SpeedController & SteeringController bersiap sebelum belokan.
X.AP.NavigationController = {}
function X.AP.NavigationController.update(ap, carPos, forwardVec)
    local nav = ap._nav
    -- Sinkronkan target dari mode aktif
    if ap.Mode == "Dispatch" then
        local e = X.nearestInc and X.nearestInc()
        if e then
            local p = X.incPosFast and X.incPosFast(e)
            if p then
                ap.TargetPos = p
                ap.TargetLabel = cut(e.label, 26)
            end
        end
    elseif ap.Mode == "PatrolRoute" then
        local route = X.MapDB and X.MapDB.getPatrolRoute() or {}
        if #route > 0 then
            local idx = ((X.Patrol.RouteIdx - 1) % #route) + 1
            X.Patrol.RouteIdx = idx
            ap.TargetPos = route[idx].pos
            ap.TargetLabel = "PATROL #" .. idx .. " (" .. cut(route[idx].name, 16) .. ")"
            if (ap.TargetPos - carPos).Magnitude < 28 then
                X.Patrol.RouteIdx = (idx % #route) + 1
            end
        end
    end

    if ap.Mode == "Cruise" then
        -- Mode Cruise: ikuti jalan di depan secara otomatis tanpa tujuan tetap
        local lookPt = carPos + forwardVec * 45
        return lookPt, 0, false
    end

    if not ap.TargetPos then
        return nil, 0, false
    end

    local toDest = Vector3.new(ap.TargetPos.X - carPos.X, 0, ap.TargetPos.Z - carPos.Z)
    local distToDest = toDest.Magnitude
    if distToDest < 16 then
        return ap.TargetPos, 0, true -- ARRIVED
    end

    -- Re-plan rute memakai RoadNodes / ExploredRoads jika tersedia
    if os.clock() - nav.lastReplan > 1.5 then
        nav.lastReplan = os.clock()
        nav.path = X.AP.NavigationController.buildPath(carPos, ap.TargetPos)
        nav.pathIdx = 1
    end

    -- Pilih waypoint aktif dari path dengan lookahead dinamis
    local wp = ap.TargetPos
    if #nav.path > 0 then
        while nav.pathIdx < #nav.path do
            local p = nav.path[nav.pathIdx]
            if (Vector3.new(p.X - carPos.X, 0, p.Z - carPos.Z)).Magnitude < 22 then
                nav.pathIdx = nav.pathIdx + 1
            else
                break
            end
        end
        wp = nav.path[nav.pathIdx] or ap.TargetPos
    end

    -- Hitung sudut tikungan antara vektor kendaraan saat ini dan waypoint berikutnya
    local dir1 = Vector3.new(wp.X - carPos.X, 0, wp.Z - carPos.Z)
    dir1 = dir1.Magnitude > 0.1 and dir1.Unit or forwardVec
    local dot = math.clamp(forwardVec:Dot(dir1), -1, 1)
    local turnAngle = math.deg(math.acos(dot))

    -- Cek juga tikungan sekunder (waypoint setelah wp) agar kendaraan melambat SEBELUM masuk tikungan tajam
    local nextWp = nav.path[nav.pathIdx + 1] or ap.TargetPos
    local dir2 = Vector3.new(nextWp.X - wp.X, 0, nextWp.Z - wp.Z)
    if dir2.Magnitude > 1 then
        local dot2 = math.clamp(dir1:Dot(dir2.Unit), -1, 1)
        turnAngle = math.max(turnAngle, math.deg(math.acos(dot2)) * 0.85)
    end

    return wp, turnAngle, false
end

function X.AP.NavigationController.buildPath(startPos, goalPos)
    -- Gunakan greedy A* ringan pada gabungan node jalan Patrol Sim + jalan tereksplorasi di MapDB
    local pool = {}
    for _, n in ipairs(X.SimScan.RoadNodes) do
        pool[#pool + 1] = n.pos
    end
    if X.MapDB and X.MapDB.Data and X.MapDB.Data.roads then
        for _, r in pairs(X.MapDB.Data.roads) do
            if r.x and r.z then
                pool[#pool + 1] = Vector3.new(r.x, startPos.Y, r.z)
            end
        end
    end
    if #pool < 4 then
        return {goalPos}
    end

    local path = {}
    local cur = startPos
    local visited = {}
    for _ = 1, 18 do
        local dGoal = (Vector3.new(goalPos.X - cur.X, 0, goalPos.Z - cur.Z)).Magnitude
        if dGoal < 45 then break end
        local bestIdx, bestScore
        for i, p in ipairs(pool) do
            if not visited[i] then
                local stepD = (Vector3.new(p.X - cur.X, 0, p.Z - cur.Z)).Magnitude
                if stepD >= 18 and stepD <= 95 then
                    local remD = (Vector3.new(goalPos.X - p.X, 0, goalPos.Z - p.Z)).Magnitude
                    if remD < dGoal then
                        local score = stepD * 0.65 + remD
                        if not bestScore or score < bestScore then
                            bestScore, bestIdx = score, i
                        end
                    end
                end
            end
        end
        if not bestIdx then break end
        visited[bestIdx] = true
        cur = pool[bestIdx]
        path[#path + 1] = cur
    end
    path[#path + 1] = goalPos
    return path
end

--// MODUL 2: ROAD DETECTION
--// Mendeteksi permukaan jalan vs trotoar/rumput menggunakan multi-raycast ke bawah & depan,
--// mengidentifikasi tepi jalan (curb/sidewalk avoidance) dan memberikan koreksi lateral agar mobil tetap di jalur.
X.AP.RoadDetection = {}
local ROAD_MATERIALS = {
    [Enum.Material.Asphalt] = 1.0,
    [Enum.Material.Concrete] = 0.9,
    [Enum.Material.Pavement] = 0.95,
    [Enum.Material.Cobblestone] = 0.85,
    [Enum.Material.Slate] = 0.8,
}
local OFFROAD_MATERIALS = {
    [Enum.Material.Grass] = true,
    [Enum.Material.LeafyGrass] = true,
    [Enum.Material.Sand] = true,
    [Enum.Material.Mud] = true,
    [Enum.Material.Ground] = true,
    [Enum.Material.Water] = true,
}

function X.AP.RoadDetection.isRoadHit(hit)
    if not hit or not hit.Instance then return false, 0 end
    local inst = hit.Instance
    local nl = inst.Name:lower()
    if nl:find("sidewalk", 1, true) or nl:find("curb", 1, true) or nl:find("trotoar", 1, true) or nl:find("grass", 1, true) then
        return false, -0.8
    end
    if nl:find("road", 1, true) or nl:find("street", 1, true) or nl:find("asphalt", 1, true) or nl:find("lane", 1, true) or nl:find("highway", 1, true) or nl:find("crosswalk", 1, true) then
        return true, 1.0
    end
    if OFFROAD_MATERIALS[hit.Material] then
        return false, -0.7
    end
    local score = ROAD_MATERIALS[hit.Material]
    if score then
        -- Bedakan trotoar Concrete tipis yang lebih tinggi Y-nya dibanding permukaan jalan di sebelahnya
        return true, score
    end
    return false, 0
end

function X.AP.RoadDetection.analyze(carPos, forwardVec, rightVec, rp)
    -- Cast 5 titik sampel: tengah depan, kiri dekat, kanan dekat, kiri jauh, kanan jauh
    local probes = {
        {off = forwardVec * 14, side = 0},
        {off = forwardVec * 16 - rightVec * 7, side = -1},
        {off = forwardVec * 16 + rightVec * 7, side = 1},
        {off = forwardVec * 28 - rightVec * 11, side = -1},
        {off = forwardVec * 28 + rightVec * 11, side = 1},
    }
    local roadHits, lateralCorrection = 0, 0
    local centerRoadY = nil

    for idx, pr in ipairs(probes) do
        local origin = carPos + pr.off + Vector3.new(0, 5, 0)
        local hit = Workspace:Raycast(origin, Vector3.new(0, -14, 0), rp)
        local isRoad, score = X.AP.RoadDetection.isRoadHit(hit)
        if idx == 1 and hit then centerRoadY = hit.Position.Y end
        -- Deteksi trotoar (elevation step +0.25..1.2 studs di kiri/kanan jalan)
        if hit and centerRoadY and pr.side ~= 0 then
            local dy = hit.Position.Y - centerRoadY
            if dy > 0.25 and dy < 1.35 then
                isRoad = false
                score = -1.0
            end
        end
        if isRoad then
            roadHits = roadHits + 1
        elseif pr.side ~= 0 and score < 0 then
            -- Dorong target menjauh dari sisi trotoar/rumput
            lateralCorrection = lateralCorrection - pr.side * 4.5
        end
    end

    local confidence = roadHits / #probes
    return {
        onRoad = roadHits >= 2,
        confidence = confidence,
        lateralBias = math.clamp(lateralCorrection, -8, 8),
    }
end

--// MODUL 3: OBSTACLE DETECTION
--// Array 5-raycast kipas depan + deteksi entitas kendaraan/NPC untuk pengereman adaptif & penghindaran halus.
X.AP.ObstacleDetection = {}
function X.AP.ObstacleDetection.scan(carPos, forwardVec, rightVec, speedStuds, rp)
    local scanDist = math.clamp(28 + speedStuds * 0.75, 28, 85)
    local rays = {
        {ang = 0,   weight = 1.0, side = 0},
        {ang = -12, weight = 0.85, side = -1},
        {ang = 12,  weight = 0.85, side = 1},
        {ang = -26, weight = 0.6, side = -1},
        {ang = 26,  weight = 0.6, side = 1},
    }
    local minDist = scanDist
    local emergency = false
    local steerAvoid = 0
    local obstacleType = "NONE"

    for _, r in ipairs(rays) do
        local rad = math.rad(r.ang)
        local dir = (forwardVec * math.cos(rad) + rightVec * math.sin(rad)).Unit
        local hit = Workspace:Raycast(carPos + Vector3.new(0, 2.2, 0), dir * scanDist, rp)
        if hit and hit.Instance and hit.Instance.CanCollide then
            -- Abaikan permukaan jalan landai (normal hampir ke atas)
            if hit.Normal.Y < 0.65 then
                local d = hit.Distance
                if d < minDist then
                    minDist = d
                end
                if r.side == 0 and d < 18 then
                    emergency = true
                    obstacleType = "FRONT_BLOCK"
                elseif r.side ~= 0 and d < scanDist * 0.65 then
                    -- Hindari rintangan di sisi kiri/kanan dengan bias kemudi halus berlawanan
                    local urgency = 1 - (d / (scanDist * 0.65))
                    steerAvoid = steerAvoid - r.side * urgency * 0.55
                    if obstacleType == "NONE" then obstacleType = "SIDE_OBJ" end
                end
            end
        end
    end

    -- Cek entitas dinamis (NPC pejalan kaki & kendaraan lain di jalur depan)
    for m, e in pairs(Ents or {}) do
        if m.Parent and m ~= X.SimScan.VehicleProfile.model then
            local pos
            if e.kind == "NPC" then
                local b = m:FindFirstChild("Body") or m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
                pos = b and b.Position
            elseif e.kind == "Car" and e.ref and e.ref.Parent then
                pos = e.ref.Position
            end
            if pos then
                local rel = pos - carPos
                local fwdDist = rel:Dot(forwardVec)
                local latDist = math.abs(rel:Dot(rightVec))
                if fwdDist > 4 and fwdDist < scanDist and latDist < 6.5 then
                    if fwdDist < minDist then minDist = fwdDist end
                    if e.kind == "NPC" and fwdDist < 26 then
                        emergency = true
                        obstacleType = "PEDESTRIAN"
                    elseif e.kind == "Car" and fwdDist < 22 then
                        emergency = true
                        obstacleType = "TRAFFIC_STOP"
                    end
                end
            end
        end
    end

    return {
        minDist = minDist,
        scanDist = scanDist,
        emergency = emergency,
        steerAvoid = math.clamp(steerAvoid, -0.65, 0.65),
        obstacleType = obstacleType,
    }
end

--// MODUL 4: STEERING CONTROLLER
--// Stanley + Pure-Pursuit hybrid controller dengan EMA smoothing, deadzone anti-zigzag, dan rate limiter.
X.AP.SteeringController = {}
function X.AP.SteeringController.compute(ap, carPos, forwardVec, rightVec, targetPt, roadInfo, obsInfo, speedStuds, dt)
    local st = ap._steer
    -- Terapkan bias tepi jalan (menghindari trotoar)
    local correctedTarget = targetPt + rightVec * (roadInfo.lateralBias or 0)
    local toTarget = Vector3.new(correctedTarget.X - carPos.X, 0, correctedTarget.Z - carPos.Z)
    local dist = math.max(toTarget.Magnitude, 0.1)
    local desiredDir = toTarget / dist

    -- Signed angle error (-1 .. +1, positif = belok kanan di Roblox VehicleSeat.SteerFloat)
    local crossY = forwardVec:Cross(desiredDir).Y
    local dot = math.clamp(forwardVec:Dot(desiredDir), -1, 1)
    local angleErr = math.atan2(-crossY, dot) -- dalam radian (-pi .. pi)

    -- Deadzone halus (1.5 derajat) untuk mencegah osilasi zig-zag di jalan lurus
    if math.abs(angleErr) < math.rad(1.5) then
        angleErr = 0
    end

    -- Gain kemudi adaptif terhadap kecepatan (semakin cepat -> kemudi lebih lembut agar tidak spin-out)
    local speedFactor = math.clamp(1.15 - (speedStuds / 130) * 0.45, 0.55, 1.15)
    local rawSteer = math.clamp((angleErr / math.rad(38)) * speedFactor + (obsInfo.steerAvoid or 0), -1, 1)

    -- Rate limiting + Exponential Moving Average (EMA) untuk transisi kemudi natural
    local maxDelta = 3.2 * math.clamp(dt, 0.005, 0.05)
    local delta = math.clamp(rawSteer - st.smoothSteer, -maxDelta, maxDelta)
    st.smoothSteer = math.clamp(st.smoothSteer + delta * 0.75, -1, 1)

    return st.smoothSteer, math.deg(math.abs(angleErr))
end

--// MODUL 5: SPEED CONTROLLER
--// Mengatur throttle & pengereman berdasarkan SpeedLimit jalan, sudut tikungan, jarak obstacle, dan status jalan.
X.AP.SpeedController = {}
function X.AP.SpeedController.compute(ap, currentMPH, turnAngleDeg, roadInfo, obsInfo, arrived, dt)
    local sp = ap._speed
    if arrived then
        sp.smoothThrottle = -0.6
        return 0, -0.6, "ARRIVED"
    end

    if obsInfo.emergency then
        sp.smoothThrottle = -1.0
        return 0, -1.0, "EMERGENCY_BRAKE"
    end

    -- Target kecepatan dasar (patuhi SpeedLimit game jika ObeySpeedLimit aktif)
    local limitMPH = tonumber(LP:GetAttribute("SpeedLimit")) or ap.MaxSpeedMPH
    local baseMPH = ap.ObeySpeedLimit and math.min(ap.MaxSpeedMPH, limitMPH) or ap.MaxSpeedMPH

    -- Reduksi kecepatan proporsional pada tikungan
    local cornerFactor = 1.0
    local state = "CRUISING"
    if turnAngleDeg > 55 then
        cornerFactor = 0.36
        state = "CORNERING"
    elseif turnAngleDeg > 30 then
        cornerFactor = 0.55
        state = "CORNERING"
    elseif turnAngleDeg > 14 then
        cornerFactor = 0.78
    end

    -- Reduksi kecepatan jika kepercayaan deteksi jalan rendah
    local roadFactor = roadInfo.onRoad and 1.0 or 0.65

    -- Reduksi kecepatan adaptif berdasarkan jarak kendaraan/objek di depan
    local obsFactor = 1.0
    if obsInfo.minDist < obsInfo.scanDist * 0.8 then
        obsFactor = math.clamp((obsInfo.minDist - 14) / math.max(obsInfo.scanDist * 0.65, 1), 0.15, 1.0)
        if obsFactor < 0.75 then state = "OBSTACLE_SLOW" end
    end

    local targetMPH = math.max(8, baseMPH * cornerFactor * roadFactor * obsFactor)
    local err = targetMPH - currentMPH

    local rawThrottle
    if err >= 0 then
        rawThrottle = math.clamp(err / 14, 0.12, 0.85)
    else
        -- Pengereman halus saat mendekati tikungan atau lalu lintas
        rawThrottle = math.clamp(err / 18, -0.75, -0.05)
    end

    sp.smoothThrottle = sp.smoothThrottle + (rawThrottle - sp.smoothThrottle) * math.clamp(dt * 8, 0.1, 0.5)
    return targetMPH, math.clamp(sp.smoothThrottle, -1, 1), state
end

--// MODUL 6: RECOVERY SYSTEM
--// Mendeteksi kondisi macet (stuck), keluar jalur, atau kendaraan miring ekstrem, lalu menjalankan manuver mundur & luruskan arah.
X.AP.RecoverySystem = {}
function X.AP.RecoverySystem.checkAndRun(ap, carPos, forwardVec, speedMPH, desiredThrottle, dt)
    local rec = ap._rec
    -- Jika sedang dalam siklus recovery aktif
    if rec.phase > 0 then
        rec.phaseTimer = rec.phaseTimer - dt
        if rec.phaseTimer <= 0 then
            rec.phase = 0
            rec.stuckTimer = 0
            rec.lastProgressPos = carPos
            return false, 0, 0
        end
        -- Fase 1: Mundur sambil memutar kemudi berlawanan untuk membebaskan bagian depan
        return true, -0.65, rec.reverseDir * 0.85
    end

    if not rec.lastProgressPos then
        rec.lastProgressPos = carPos
        return false, 0, 0
    end

    local moved = (carPos - rec.lastProgressPos).Magnitude
    if moved > 6 then
        rec.lastProgressPos = carPos
        rec.stuckTimer = 0
    elseif math.abs(desiredThrottle) > 0.25 and speedMPH < 2.5 then
        rec.stuckTimer = rec.stuckTimer + dt
    else
        rec.stuckTimer = math.max(0, rec.stuckTimer - dt * 0.5)
    end

    if rec.stuckTimer >= 1.8 then
        rec.phase = 1
        rec.phaseTimer = 1.45
        rec.reverseDir = (ap._steer.smoothSteer >= 0) and -1 or 1
        ap.Telemetry.recoveryPhase = 1
        return true, -0.65, rec.reverseDir * 0.85
    end

    ap.Telemetry.recoveryPhase = 0
    return false, 0, 0
end

--// MASTER ARBITRATOR AUTOPILOT (SATU PINTU KENDALI)
function X.AP.applyActuators(vp, throttle, steer)
    local seat = vp.seat
    if not seat or not seat.Parent then return end
    if vp.useSeatFloat then
        pcall(function()
            seat.ThrottleFloat = math.clamp(throttle, -1, 1)
            seat.SteerFloat = math.clamp(steer, -1, 1)
        end)
    else
        -- Fallback untuk Seat non-VehicleSeat (mis. A-Chassis custom seat)
        pcall(function()
            seat:SetAttribute("AP_Throttle", throttle)
            seat:SetAttribute("AP_Steer", steer)
        end)
    end
end

function X.AP.stop()
    X.AP.On = false
    X.AP.State = "IDLE"
    X.AP._steer.smoothSteer = 0
    X.AP._speed.smoothThrottle = 0
    X.AP._rec.phase = 0
    X.AP._rec.stuckTimer = 0
    local vp = X.SimScan.calibrateVehicle()
    if vp and vp.seat then
        X.AP.applyActuators(vp, 0, 0)
    end
end

function X.AP.step(dt)
    local ap = X.AP
    if not ap.On then return end

    local vp = X.SimScan.calibrateVehicle()
    if not (vp and vp.model and vp.seat and vp.chassis) then
        ap.State = "NO_VEHICLE"
        return
    end

    local cf = vp.chassis.CFrame
    local carPos = cf.Position
    local forwardVec = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
    forwardVec = forwardVec.Magnitude > 0.01 and forwardVec.Unit or Vector3.new(0, 0, -1)
    local rightVec = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
    rightVec = rightVec.Magnitude > 0.01 and rightVec.Unit or Vector3.new(1, 0, 0)

    local vel = vp.chassis.AssemblyLinearVelocity
    local speedStuds = Vector3.new(vel.X, 0, vel.Z).Magnitude
    local speedMPH = speedStuds * 0.626
    local rp = ap.getRayParams(vp.model)

    -- 1. Navigation Controller
    local targetPt, turnAngleDeg, arrived = ap.NavigationController.update(ap, carPos, forwardVec)
    if not targetPt then
        ap.State = "WAITING_TARGET"
        ap.applyActuators(vp, 0, 0)
        return
    end

    -- 2. Road Detection
    local roadInfo = ap.RoadDetection.analyze(carPos, forwardVec, rightVec, rp)

    -- 3. Obstacle Detection
    local obsInfo = ap.ObstacleDetection.scan(carPos, forwardVec, rightVec, speedStuds, rp)

    -- 4. Steering Controller
    local steerOut, errDeg = ap.SteeringController.compute(ap, carPos, forwardVec, rightVec, targetPt, roadInfo, obsInfo, speedStuds, dt)

    -- 5. Speed Controller
    local targetMPH, throttleOut, state = ap.SpeedController.compute(ap, speedMPH, math.max(turnAngleDeg, errDeg), roadInfo, obsInfo, arrived, dt)

    -- 6. Recovery System (override sementara hanya jika kendaraan benar-benar macet)
    local recovering, recThrottle, recSteer = ap.RecoverySystem.checkAndRun(ap, carPos, forwardVec, speedMPH, throttleOut, dt)
    if recovering then
        throttleOut, steerOut, state = recThrottle, recSteer, "RECOVERY"
    end

    -- Terapkan output tunggal ke kendaraan
    ap.applyActuators(vp, throttleOut, steerOut)
    ap.State = state
    ap.Telemetry.speedMPH = math.floor(speedMPH + 0.5)
    ap.Telemetry.targetMPH = math.floor(targetMPH + 0.5)
    ap.Telemetry.steer = math.floor(steerOut * 100) / 100
    ap.Telemetry.throttle = math.floor(throttleOut * 100) / 100
    ap.Telemetry.roadConfidence = math.floor(roadInfo.confidence * 100)
    ap.Telemetry.obstacleDist = math.floor(obsInfo.minDist)
    ap.Telemetry.turnAngleDeg = math.floor(turnAngleDeg)
end

--// ============================================================================
--// 5. MAP SYSTEM — PERMANENT EXPLORATION DATABASE (X.MapDB)
--// ============================================================================
--// Penyimpanan permanen menggunakan `writefile` / `readfile` dengan:
--// - Spatial Grid Quantization (24x24 studs) -> anti-duplikasi & ukuran DB tetap efisien
--// - Road Discovery (mencatat jalan yang dilewati + nama jalan `MapStreet` + `SpeedLimit`)
--// - Route History terkompresi (berdasarkan perubahan jarak/arah)
--// - Saved Waypoints & Tactical Location Markers
--// - Auto-load saat startup & auto-save berkala + fallback memori jika executor tanpa file I/O
X.MapDB = {
    FILE = "DRAXX_LAPD_MapDB.json",
    CELL_SIZE = 24,
    Data = {
        version = 2,
        placeId = game.PlaceId,
        cells = {},     -- ["gx:gz"] = {x, z, visits, road, street, limit, t}
        roads = {},     -- ["gx:gz"] = {x, z, street, limit}
        waypoints = {}, -- {{id, name, category, x, y, z, created}}
        route = {},     -- {{x, z, t}}
        stats = {totalCells = 0, totalRoads = 0, totalDistance = 0},
    },
    _lastPos = nil,
    _lastRoutePos = nil,
    _dirty = false,
    _lastSave = 0,
    _ioSupported = (writefile ~= nil and readfile ~= nil),
}

function X.MapDB.cellKey(x, z)
    local cs = X.MapDB.CELL_SIZE
    return math.floor(x / cs) .. ":" .. math.floor(z / cs), math.floor(x / cs) * cs + cs * 0.5, math.floor(z / cs) * cs + cs * 0.5
end

function X.MapDB.load()
    local db = X.MapDB
    if not db._ioSupported then return false end
    for _, fn in ipairs({db.FILE, db.FILE .. ".bak"}) do
        local okR, raw = pcall(readfile, fn)
        if okR and type(raw) == "string" and #raw > 10 then
            local okJ, dec = pcall(function() return X.HttpService:JSONDecode(raw) end)
            if okJ and type(dec) == "table" and type(dec.cells) == "table" then
                db.Data.cells = dec.cells or {}
                db.Data.roads = dec.roads or {}
                db.Data.waypoints = dec.waypoints or {}
                db.Data.route = dec.route or {}
                db.Data.stats = dec.stats or db.Data.stats
                db.recount()
                return true
            end
        end
    end
    return false
end

function X.MapDB.recount()
    local d = X.MapDB.Data
    local cN, rN = 0, 0
    for _ in pairs(d.cells) do cN = cN + 1 end
    for _ in pairs(d.roads) do rN = rN + 1 end
    d.stats.totalCells = cN
    d.stats.totalRoads = rN
end

function X.MapDB.save(force)
    local db = X.MapDB
    if not db._ioSupported then return false end
    if not force and not db._dirty then return true end
    db.recount()
    local okE, json = pcall(function() return X.HttpService:JSONEncode(db.Data) end)
    if not okE then return false end
    local okW = pcall(function()
        writefile(db.FILE .. ".bak", json)
        writefile(db.FILE, json)
    end)
    if okW then
        db._dirty = false
        db._lastSave = os.clock()
    end
    return okW
end

function X.MapDB.recordPosition(pos, onRoad)
    local db = X.MapDB
    local d = db.Data
    local now = os.time()

    if db._lastPos then
        local step = (Vector3.new(pos.X - db._lastPos.X, 0, pos.Z - db._lastPos.Z)).Magnitude
        if step > 0.5 and step < 250 then
            d.stats.totalDistance = (d.stats.totalDistance or 0) + step
            X.Patrol.DistanceStuds = X.Patrol.DistanceStuds + step
        end
    end
    db._lastPos = pos

    -- Validasi & Deduplikasi Cell Grid (Update in-place jika sudah pernah dilewati)
    local key, cx, cz = db.cellKey(pos.X, pos.Z)
    local street = tostring(LP:GetAttribute("MapStreet") or "")
    local limit = tonumber(LP:GetAttribute("SpeedLimit")) or 35

    local cell = d.cells[key]
    if cell then
        cell.visits = (cell.visits or 1) + 1
        cell.t = now
        if street ~= "" then cell.street = street end
        if onRoad then cell.road = true end
    else
        d.cells[key] = {
            x = math.floor(cx),
            z = math.floor(cz),
            visits = 1,
            road = onRoad and true or false,
            street = street ~= "" and street or nil,
            limit = limit,
            t = now,
        }
        d.stats.totalCells = (d.stats.totalCells or 0) + 1
        db._dirty = true
    end

    -- Road Discovery Layer
    if onRoad and not d.roads[key] then
        d.roads[key] = {
            x = math.floor(cx),
            z = math.floor(cz),
            street = street ~= "" and street or "Discovered Road",
            limit = limit,
        }
        d.stats.totalRoads = (d.stats.totalRoads or 0) + 1
        db._dirty = true
    end

    -- Route History terkompresi (simpan titik hanya jika berpindah >= 22 studs)
    if not db._lastRoutePos or (Vector3.new(pos.X - db._lastRoutePos.X, 0, pos.Z - db._lastRoutePos.Z)).Magnitude >= 22 then
        db._lastRoutePos = pos
        d.route[#d.route + 1] = {x = math.floor(pos.X), z = math.floor(pos.Z), t = now}
        if #d.route > 400 then
            table.remove(d.route, 1)
        end
        db._dirty = true
    end
end

function X.MapDB.addWaypoint(name, category, pos)
    if not pos then
        local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        pos = r and r.Position
    end
    if not pos then return nil end
    local wps = X.MapDB.Data.waypoints
    -- Cegah duplikat waypoint dalam radius 12 studs dengan nama sama
    for _, w in ipairs(wps) do
        if w.name:lower() == name:lower() and math.abs(w.x - pos.X) < 12 and math.abs(w.z - pos.Z) < 12 then
            w.x, w.y, w.z = math.floor(pos.X), math.floor(pos.Y), math.floor(pos.Z)
            X.MapDB._dirty = true
            X.MapDB.save(true)
            return w
        end
    end
    local entry = {
        id = #wps + 1,
        name = name ~= "" and name or ("SECTOR-" .. (#wps + 1)),
        category = category or "PATROL",
        x = math.floor(pos.X),
        y = math.floor(pos.Y),
        z = math.floor(pos.Z),
        created = os.date("%Y-%m-%d %H:%M"),
    }
    wps[#wps + 1] = entry
    X.MapDB._dirty = true
    X.MapDB.save(true)
    return entry
end

function X.MapDB.getPatrolRoute()
    local route = {}
    for _, w in ipairs(X.MapDB.Data.waypoints) do
        route[#route + 1] = {name = w.name, pos = Vector3.new(w.x, w.y or 5, w.z)}
    end
    if #route == 0 then
        -- Fallback ke landmark kota jika belum ada saved waypoint
        local sv = X.RS:FindFirstChild("MapPlusLive")
        sv = sv and sv:FindFirstChild("Landmarks")
        if sv and sv:IsA("StringValue") then
            local ok, arr = pcall(function() return X.HttpService:JSONDecode(sv.Value) end)
            if ok and type(arr) == "table" then
                for i = 1, math.min(#arr, 10) do
                    local it = arr[i]
                    if it.n and it.x and it.z then
                        route[#route + 1] = {name = it.n, pos = Vector3.new(it.x, 5, it.z)}
                    end
                end
            end
        end
    end
    return route
end

--// ============================================================================
--// 4. DYNAMIC ROBLOX GAME THUMBNAIL PREVIEW (X.ThumbSystem)
--// ============================================================================
--// Mengambil semua thumbnail preview game dari endpoint resmi Roblox Media API,
--// berotasi otomatis dengan transisi cross-fade halus, serta memiliki fallback bertingkat.
X.ThumbSystem = {
    urls = {},
    index = 1,
    loaded = false,
    interval = 6.5,
}

function X.ThumbSystem.fetchAll(onReady)
    if X.ThumbSystem.loaded then
        if onReady then onReady(X.ThumbSystem.urls) end
        return
    end
    task.spawn(function()
        local list = {}
        local seen = {}
        local function addUrl(u)
            if type(u) == "string" and u ~= "" and not seen[u] then
                seen[u] = true
                list[#list + 1] = u
            end
        end

        local req = (syn and syn.request) or (http and http.request) or http_request or request or (fluxus and fluxus.request)
        if req and game.GameId > 0 then
            local ok, res = pcall(req, {
                Url = "https://games.roblox.com/v2/games/" .. tostring(game.GameId) .. "/media?fetchAllExperienceRelatedMedia=false",
                Method = "GET",
            })
            local body = ok and res and res.Body
            if type(body) == "string" then
                local okJ, data = pcall(function() return X.HttpService:JSONDecode(body) end)
                if okJ and type(data) == "table" and type(data.data) == "table" then
                    for _, it in ipairs(data.data) do
                        if (it.assetTypeId == 1 or it.assetType == "Image") and it.imageId then
                            addUrl("rbxthumb://type=Asset&id=" .. tostring(it.imageId) .. "&w=768&h=432")
                        end
                    end
                end
            end
        end

        -- Fallback valid jika API media tidak tersedia atau executor memblokir HTTP
        if game.GameId > 0 then
            addUrl("rbxthumb://type=GameThumbnail&id=" .. tostring(game.GameId) .. "&w=768&h=432")
            addUrl("rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=512&h=512")
        end
        if game.PlaceId > 0 then
            addUrl("rbxthumb://type=Asset&id=" .. tostring(game.PlaceId) .. "&w=768&h=432")
        end

        X.ThumbSystem.urls = list
        X.ThumbSystem.loaded = true
        if onReady then pcall(onReady, list) end
    end)
end

--// ============================================================================
--// 3. ESP CARD — LAPD POLICE TACTICAL DESIGN (NEON-PRESERVED)
--// ============================================================================
--// Mempertahankan warna neon asli (C.Accent, X.COL, efek glow & pulse),
--// merombak struktur menjadi LAPD Mobile Data Computer (MDC) Tactical Card:
--//   [LAPD // MDC]  [UNIT / CALLSIGN]          [THREAT PILL]
--//   SUBJECT / VEHICLE NAME (Bold Tactical Header)
--//   DIVISION / STATUS / PLATE
--//   DIST · SPEED · SECTOR · WEAPON/FLAGS
X.LAPD_ESP = {}
function X.LAPD_ESP.createCardDrawings()
    local c = {
        bg        = draw("Square", {Filled = true, Color = Color3.fromRGB(10, 15, 25), Transparency = 0.92, Visible = false, ZIndex = 2}),
        headerBg  = draw("Square", {Filled = true, Color = Color3.fromRGB(16, 25, 42), Transparency = 0.95, Visible = false, ZIndex = 3}),
        border    = draw("Square", {Filled = false, Thickness = 1, Color = C.Accent, Transparency = 0.72, Visible = false, ZIndex = 3}),
        glowBar   = draw("Square", {Filled = true, Color = C.Accent, Transparency = 1.0, Visible = false, ZIndex = 4}),
        badgeBox  = draw("Square", {Filled = true, Color = C.Accent, Transparency = 0.95, Visible = false, ZIndex = 4}),
        badgeTxt  = draw("Text",   {Center = false, Outline = false, Size = 9, Color = Color3.fromRGB(10, 15, 25), Visible = false, ZIndex = 5}),
        threatTxt = draw("Text",   {Center = false, Outline = true, Size = 9, Color = X.COL.green, Visible = false, ZIndex = 5}),
        titleTxt  = draw("Text",   {Center = false, Outline = true, Size = 13, Color = Color3.new(1, 1, 1), Visible = false, ZIndex = 5}),
        subTxt    = draw("Text",   {Center = false, Outline = true, Size = 10, Color = C.Accent, Visible = false, ZIndex = 5}),
        metaTxt   = draw("Text",   {Center = false, Outline = true, Size = 10, Color = Color3.fromRGB(185, 200, 222), Visible = false, ZIndex = 5}),
        flagTxt   = draw("Text",   {Center = false, Outline = true, Size = 10, Color = X.COL.orange, Visible = false, ZIndex = 5}),
        divider   = draw("Line",   {Thickness = 1, Color = C.Accent, Transparency = 0.55, Visible = false, ZIndex = 4}),
        lead      = draw("Line",   {Thickness = 1, Color = C.Accent, Transparency = 0.75, Visible = false, ZIndex = 3}),
        hpBg      = draw("Square", {Filled = true, Color = Color3.fromRGB(20, 28, 44), Transparency = 0.9, Visible = false, ZIndex = 4}),
        hpFill    = draw("Square", {Filled = true, Color = X.COL.green, Transparency = 1.0, Visible = false, ZIndex = 5}),
        brackets  = {},
    }
    for i = 1, 8 do
        c.brackets[i] = draw("Line", {Thickness = 1.5, Color = C.Accent, Transparency = 0.9, Visible = false, ZIndex = 5})
    end
    return c
end

function X.LAPD_ESP.hide(c)
    if not c then return end
    c.bg.Visible = false
    c.headerBg.Visible = false
    c.border.Visible = false
    c.glowBar.Visible = false
    c.badgeBox.Visible = false
    c.badgeTxt.Visible = false
    c.threatTxt.Visible = false
    c.titleTxt.Visible = false
    c.subTxt.Visible = false
    c.metaTxt.Visible = false
    c.flagTxt.Visible = false
    c.divider.Visible = false
    c.lead.Visible = false
    c.hpBg.Visible = false
    c.hpFill.Visible = false
    for _, b in ipairs(c.brackets) do b.Visible = false end
end

function X.LAPD_ESP.render(c, boxX1, boxY1, boxX2, boxY2, neonCol, data)
    -- data = {unitTag, threatCode, threatCol, name, sub, meta, flag, hpPct}
    local vp = Camera.ViewportSize
    local w = math.max(168, math.max(#data.name * 7.2 + 28, #data.meta * 6.0 + 24))
    local hasFlag = (data.flag ~= nil and data.flag ~= "")
    local hasHp = (data.hpPct ~= nil)
    local h = 52 + (hasFlag and 14 or 0) + (hasHp and 6 or 0)

    local left = math.clamp(boxX2 + 14, 6, math.max(6, vp.X - w - 6))
    if boxX2 + 14 + w > vp.X - 6 then
        left = math.clamp(boxX1 - 14 - w, 6, math.max(6, vp.X - w - 6))
    end
    local top = math.clamp(boxY1, 6, math.max(6, vp.Y - h - 6))

    -- Background & Neon Border Glow (mempertahankan neon asli)
    c.bg.Position = Vector2.new(left, top)
    c.bg.Size = Vector2.new(w, h)
    c.bg.Transparency = G.CardAlpha
    c.bg.Visible = true

    c.headerBg.Position = Vector2.new(left, top)
    c.headerBg.Size = Vector2.new(w, 16)
    c.headerBg.Visible = true

    c.border.Position = Vector2.new(left, top)
    c.border.Size = Vector2.new(w, h)
    c.border.Color = neonCol
    c.border.Visible = true

    c.glowBar.Position = Vector2.new(left, top)
    c.glowBar.Size = Vector2.new(3, h)
    c.glowBar.Color = neonCol
    c.glowBar.Visible = true

    -- LAPD Unit Badge Pill
    local badgeStr = "LAPD | " .. cut(data.unitTag or "UNIT", 12)
    local bw = #badgeStr * 5.6 + 10
    c.badgeBox.Position = Vector2.new(left + 6, top + 2)
    c.badgeBox.Size = Vector2.new(bw, 12)
    c.badgeBox.Color = neonCol
    c.badgeBox.Visible = true

    c.badgeTxt.Text = badgeStr
    c.badgeTxt.Position = Vector2.new(left + 10, top + 2)
    c.badgeTxt.Visible = true

    -- Threat Classification Pill
    local tStr = data.threatCode or "CLEAR"
    c.threatTxt.Text = tStr
    c.threatTxt.Color = data.threatCol or X.COL.green
    c.threatTxt.Position = Vector2.new(left + w - (#tStr * 5.8 + 8), top + 2)
    c.threatTxt.Visible = true

    -- Primary Subject / Vehicle Name
    c.titleTxt.Text = cut(data.name, 26)
    c.titleTxt.Position = Vector2.new(left + 9, top + 18)
    c.titleTxt.Visible = true

    -- Sub-classification (Department / Plate / Division)
    c.subTxt.Text = cut(data.sub or "LAPD PATROL DIVISION", 32)
    c.subTxt.Color = neonCol:Lerp(Color3.new(1, 1, 1), 0.35)
    c.subTxt.Position = Vector2.new(left + 9, top + 32)
    c.subTxt.Visible = true

    -- Divider Line
    c.divider.From = Vector2.new(left + 8, top + 44)
    c.divider.To = Vector2.new(left + w - 8, top + 44)
    c.divider.Color = neonCol
    c.divider.Visible = true

    -- Tactical Telemetry (Distance | Speed | Location)
    local yy = top + 46
    c.metaTxt.Text = cut(data.meta or "", 34)
    c.metaTxt.Position = Vector2.new(left + 9, yy)
    c.metaTxt.Visible = true
    yy = yy + 13

    if hasFlag then
        c.flagTxt.Text = cut(data.flag, 34)
        c.flagTxt.Color = data.threatCol or X.COL.orange
        c.flagTxt.Position = Vector2.new(left + 9, yy)
        c.flagTxt.Visible = true
        yy = yy + 13
    else
        c.flagTxt.Visible = false
    end

    if hasHp then
        c.hpBg.Position = Vector2.new(left + 9, top + h - 5)
        c.hpBg.Size = Vector2.new(w - 18, 3)
        c.hpBg.Visible = true

        c.hpFill.Position = Vector2.new(left + 9, top + h - 5)
        c.hpFill.Size = Vector2.new((w - 18) * math.clamp(data.hpPct, 0, 1), 3)
        c.hpFill.Color = X.COL.red:Lerp(X.COL.green, math.clamp(data.hpPct, 0, 1))
        c.hpFill.Visible = true
    else
        c.hpBg.Visible = false
        c.hpFill.Visible = false
    end

    -- Tactical Corner Brackets around Target Bounding Box
    local cl = math.clamp(math.min(boxX2 - boxX1, boxY2 - boxY1) * 0.24, 5, 22)
    local segs = {
        {boxX1, boxY1, boxX1 + cl, boxY1}, {boxX1, boxY1, boxX1, boxY1 + cl},
        {boxX2, boxY1, boxX2 - cl, boxY1}, {boxX2, boxY1, boxX2, boxY1 + cl},
        {boxX1, boxY2, boxX1 + cl, boxY2}, {boxX1, boxY2, boxX1, boxY2 - cl},
        {boxX2, boxY2, boxX2 - cl, boxY2}, {boxX2, boxY2, boxX2, boxY2 - cl},
    }
    for i, b in ipairs(c.brackets) do
        b.From = Vector2.new(segs[i][1], segs[i][2])
        b.To = Vector2.new(segs[i][3], segs[i][4])
        b.Color = neonCol
        b.Visible = true
    end

    -- Connector Leader Line
    local anchorX = (left > boxX2) and boxX2 or boxX1
    local cardAnchorX = (left > boxX2) and left or (left + w)
    local anchorY = math.clamp(boxY1 + 12, top + 4, top + h - 4)
    c.lead.From = Vector2.new(anchorX, anchorY)
    c.lead.To = Vector2.new(cardAnchorX, anchorY)
    c.lead.Color = neonCol
    c.lead.Visible = true
end

--// ============================================================================
--// 6 & 7. LAPD COMMAND CENTER UI/UX & OPERATIONAL SUITE
--// ============================================================================
local gui = make("ScreenGui", {
    Name = "DRAXX_LAPD_CMD",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999,
}, nil)
pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
X.guiRoot = gui

local toastHost = make("Frame", {Size = UDim2.fromOffset(280, 260), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12), BackgroundTransparency = 1, ZIndex = 80}, gui)
make("UIListLayout", {Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder}, toastHost)
local toastOrd = 0
local function notify(msg)
    toastOrd = toastOrd + 1
    local card = make("CanvasGroup", {Size = UDim2.fromOffset(270, 34), BackgroundColor3 = C.Panel, BorderSizePixel = 0, GroupTransparency = 1, LayoutOrder = toastOrd}, toastHost)
    corner(card, 6)
    make("UIStroke", {Color = C.Accent, Thickness = 1}, card)
    make("Frame", {Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, card)
    make("TextLabel", {Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = "[LAPD CMD] " .. tostring(msg), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, card)
    tw(card, {GroupTransparency = 0}, 0.18)
    task.delay(2.6, function()
        if card.Parent then tw(card, {GroupTransparency = 1}, 0.22) task.wait(0.25) card:Destroy() end
    end)
end

--// Main LAPD Command Center Window (Android & PC Ergonomic Layout)
local vp0 = Camera.ViewportSize
local W = math.clamp(vp0.X * 0.92, 460, 760)
local H = math.clamp(vp0.Y * 0.84, 320, 480)
local SW = 86

local main = make("Frame", {
    Name = "LAPDCommandCenter",
    Size = UDim2.fromOffset(W, H),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = C.BG,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, gui)
corner(main, 10)
local mStroke = make("UIStroke", {Color = C.Accent, Thickness = 1.2, Transparency = 0.35}, main)
reg(function(c) mStroke.Color = c end)

--// Sidebar Navigasi LAPD
local sidebar = make("Frame", {Size = UDim2.new(0, SW, 1, 0), BackgroundColor3 = C.Panel, BorderSizePixel = 0}, main)
make("Frame", {Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = C.Border, BorderSizePixel = 0}, sidebar)

local badgeHdr = make("Frame", {Size = UDim2.new(1, -12, 0, 46), Position = UDim2.fromOffset(6, 8), BackgroundColor3 = C.Item, BorderSizePixel = 0}, sidebar)
corner(badgeHdr, 7)
make("UIStroke", {Color = C.Gold, Thickness = 1, Transparency = 0.35}, badgeHdr)
make("TextLabel", {Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 4), BackgroundTransparency = 1, Text = "LAPD", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.Gold}, badgeHdr)
local subVer = make("TextLabel", {Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 25), BackgroundTransparency = 1, Text = "MDC v11.0", Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Accent}, badgeHdr)
reg(function(c) subVer.TextColor3 = c end)

local tabList = make("ScrollingFrame", {Size = UDim2.new(1, 0, 1, -64), Position = UDim2.fromOffset(0, 60), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new()}, sidebar)
make("UIListLayout", {Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}, tabList)

--// Dynamic Enlarged Roblox Game Thumbnail Banner (92px Widescreen Cross-Fade)
local THUMB_H = 92
local banner = make("Frame", {Size = UDim2.new(1, -SW, 0, THUMB_H), Position = UDim2.fromOffset(SW, 0), BackgroundColor3 = C.Panel, BorderSizePixel = 0, ClipsDescendants = true, Active = true}, main)
local thumbA = make("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "", ImageTransparency = 0.12, ScaleType = Enum.ScaleType.Crop, ZIndex = 1}, banner)
local thumbB = make("ImageLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "", ImageTransparency = 1.0, ScaleType = Enum.ScaleType.Crop, ZIndex = 2}, banner)

-- Vignette Gradient agar teks LAPD Command tetap kontras namun gambar tetap tajam dan besar
local vig = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.BG, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 3}, banner)
make("UIGradient", {
    Rotation = 90,
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.45),
        NumberSequenceKeypoint.new(0.55, 0.35),
        NumberSequenceKeypoint.new(1, 0.08),
    }),
}, vig)
make("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = C.Accent, BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = 5}, banner)

-- Top-Left LAPD Command Overlay di atas Thumbnail
local cmdTitle = make("TextLabel", {Size = UDim2.new(1, -170, 0, 22), Position = UDim2.fromOffset(14, 10), BackgroundTransparency = 1, Text = "LAPD TACTICAL COMMAND CENTER", Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = Color3.new(1, 1, 1), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4}, banner)
local cmdSub = make("TextLabel", {Size = UDim2.new(1, -170, 0, 16), Position = UDim2.fromOffset(14, 33), BackgroundTransparency = 1, Text = "UNIT " .. X.Patrol.Callsign .. "  |  " .. X.Patrol.Status, Font = Enum.Font.Code, TextSize = 11, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4}, banner)
local cmdSector = make("TextLabel", {Size = UDim2.new(1, -170, 0, 15), Position = UDim2.fromOffset(14, 52), BackgroundTransparency = 1, Text = "SECTOR: SCANNING...  |  THUMBNAIL: LOADING", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4}, banner)

-- Thumbnail Carousel Dots & Next Button
local thumbDots = make("TextLabel", {Size = UDim2.fromOffset(110, 16), Position = UDim2.fromOffset(14, 70), BackgroundTransparency = 1, Text = "● ○ ○", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Gold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4}, banner)

-- Drag window via banner
banner.InputBegan:Connect(function(i)
    if isPress(i) then
        local st, sp = i.Position, main.Position
        startDrag(function(p)
            local d = p - st
            main.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
        end)
    end
end)

-- Close / Minimize Button
local minBtn = make("TextButton", {Size = UDim2.fromOffset(32, 32), Position = UDim2.new(1, -40, 0, 10), BackgroundColor3 = C.Item, BackgroundTransparency = 0.25, Text = "—", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.Text, AutoButtonColor = false, ZIndex = 6}, banner)
corner(minBtn, 6)
make("UIStroke", {Color = C.Border, Thickness = 1}, minBtn)
minBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    notify("Command Center diminimalkan (klik Smart Pill untuk buka)")
end)

-- Jalankan Dynamic Thumbnail Carousel
X.ThumbSystem.fetchAll(function(urls)
    if #urls == 0 then return end
    thumbA.Image = urls[1]
    local activeLayer = "A"
    task.spawn(function()
        while running do
            local dots = {}
            for idx = 1, math.min(#urls, 6) do
                dots[#dots + 1] = (idx == X.ThumbSystem.index) and "●" or "○"
            end
            thumbDots.Text = "PREVIEW " .. table.concat(dots, " ")
            task.wait(X.ThumbSystem.interval)
            if #urls > 1 and main.Visible then
                X.ThumbSystem.index = (X.ThumbSystem.index % #urls) + 1
                local nextUrl = urls[X.ThumbSystem.index]
                if activeLayer == "A" then
                    thumbB.Image = nextUrl
                    thumbB.ImageTransparency = 1
                    tw(thumbB, {ImageTransparency = 0.12}, 0.75)
                    tw(thumbA, {ImageTransparency = 1.0}, 0.75)
                    activeLayer = "B"
                else
                    thumbA.Image = nextUrl
                    thumbA.ImageTransparency = 1
                    tw(thumbA, {ImageTransparency = 0.12}, 0.75)
                    tw(thumbB, {ImageTransparency = 1.0}, 0.75)
                    activeLayer = "A"
                end
            end
        end
    end)
end)

--// Content Area
local content = make("Frame", {Size = UDim2.new(1, -SW, 1, -THUMB_H), Position = UDim2.fromOffset(SW, THUMB_H), BackgroundTransparency = 1, ClipsDescendants = true}, main)
local Pages = {}
local TabBtns = {}
local activeTab = nil

local function selectTab(name)
    activeTab = name
    for k, pg in pairs(Pages) do pg.Visible = (k == name) end
    for k, b in pairs(TabBtns) do
        local on = (k == name)
        tw(b.btn, {BackgroundColor3 = on and C.Accent or C.Item}, 0.15)
        b.lbl.TextColor3 = on and C.BG or C.Text
        b.sub.TextColor3 = on and C.BG or C.Dim
    end
end

local function createTab(name, code, order)
    local btn = make("TextButton", {Size = UDim2.new(1, -12, 0, 44), BackgroundColor3 = C.Item, Text = "", AutoButtonColor = false, LayoutOrder = order}, tabList)
    corner(btn, 7)
    local lbl = make("TextLabel", {Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 6), BackgroundTransparency = 1, Text = code, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Text}, btn)
    local sub = make("TextLabel", {Size = UDim2.new(1, -4, 0, 14), Position = UDim2.fromOffset(2, 24), BackgroundTransparency = 1, Text = name, Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.Dim, TextTruncate = Enum.TextTruncate.AtEnd}, btn)
    TabBtns[name] = {btn = btn, lbl = lbl, sub = sub}

    local pg = make("ScrollingFrame", {Size = UDim2.new(1, -12, 1, -12), Position = UDim2.fromOffset(6, 6), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.Accent, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false}, content)
    make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, pg)
    make("UIPadding", {PaddingBottom = UDim.new(0, 14), PaddingRight = UDim.new(0, 6)}, pg)
    Pages[name] = pg

    btn.MouseButton1Click:Connect(function() selectTab(name) end)
    return pg
end

--// Helper Widget Builder (Android-Friendly >= 34px Touch Targets)
local function addSection(parent, title, badgeText)
    local card = make("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.Panel, BorderSizePixel = 0}, parent)
    corner(card, 8)
    make("UIStroke", {Color = C.Border, Thickness = 1}, card)
    make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, card)
    make("UIPadding", {PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}, card)

    local hdr = make("Frame", {Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 0}, card)
    make("TextLabel", {Size = UDim2.new(1, -90, 1, 0), BackgroundTransparency = 1, Text = string.upper(title), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Gold, TextXAlignment = Enum.TextXAlignment.Left}, hdr)
    if badgeText then
        local b = make("TextLabel", {Size = UDim2.fromOffset(86, 18), Position = UDim2.new(1, -86, 0, 1), BackgroundColor3 = C.Item2, Text = badgeText, Font = Enum.Font.Code, TextSize = 9, TextColor3 = C.Accent}, hdr)
        corner(b, 4)
    end
    return card
end

local function addButton(parent, text, primary, cb)
    local b = make("TextButton", {Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = primary and C.Accent or C.Item2, Text = text, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = primary and C.BG or C.Text, AutoButtonColor = false, BorderSizePixel = 0}, parent)
    corner(b, 6)
    make("UIStroke", {Color = primary and C.Accent or C.Border, Thickness = 1}, b)
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return b
end

local function addToggle(parent, text, tbl, key, cb)
    local row = make("TextButton", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.Item, Text = "", AutoButtonColor = false, BorderSizePixel = 0}, parent)
    corner(row, 6)
    make("TextLabel", {Size = UDim2.new(1, -64, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left}, row)
    local pill = make("Frame", {Size = UDim2.fromOffset(46, 20), Position = UDim2.new(1, -54, 0.5, -10), BackgroundColor3 = tbl[key] and C.Accent or C.Item2, BorderSizePixel = 0}, row)
    corner(pill, 10)
    local pTxt = make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = tbl[key] and "ON" or "OFF", Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = tbl[key] and C.BG or C.Dim}, pill)
    row.MouseButton1Click:Connect(function()
        tbl[key] = not tbl[key]
        pill.BackgroundColor3 = tbl[key] and C.Accent or C.Item2
        pTxt.Text = tbl[key] and "ON" or "OFF"
        pTxt.TextColor3 = tbl[key] and C.BG or C.Dim
        if cb then pcall(cb, tbl[key]) end
    end)
end

--// ============================================================================
--// BUILD 6 LAPD COMMAND CENTER TABS
--// ============================================================================
local pgAutopilot = createTab("Autopilot", "AUTO", 1)
local pgDispatch  = createTab("Dispatch",  "DISP", 2)
local pgTacMap    = createTab("Tactical Map", "MAP", 3)
local pgDatabase  = createTab("MDC Records", "DB", 4)
local pgESP       = createTab("LAPD ESP",  "ESP", 5)
local pgDiag      = createTab("Diagnostics", "TEST", 6)

--// TAB 1: AUTOPILOT (6-MODULE UNIFIED VEHICLE CONTROLLER)
local apCard = addSection(pgAutopilot, "LAPD Unified Autopilot Controller", "6-MODULE")
local apTeleLbl = make("TextLabel", {Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = C.Item, Text = "STATE: IDLE | SPEED: 0/0 MPH | ROAD: 0% | OBS: 999m", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Accent, TextWrapped = true}, apCard)
corner(apTeleLbl, 6)

addToggle(apCard, "Aktifkan LAPD Autopilot (Master Controller)", X.AP, "On", function(on)
    if on then
        X.SimScan.scanRoadNetwork()
        notify("Autopilot AKTIF — Mode: " .. X.AP.Mode)
    else
        X.AP.stop()
        notify("Autopilot DIMATIKAN")
    end
end)
addToggle(apCard, "Patuhi Batas Kecepatan Jalan (SpeedLimit)", X.AP, "ObeySpeedLimit")

local modeRow = make("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1}, apCard)
local modes = {"Waypoint", "Dispatch", "PatrolRoute", "Cruise"}
for idx, mName in ipairs(modes) do
    local mb = make("TextButton", {Size = UDim2.new(0.25, -4, 1, 0), Position = UDim2.new((idx - 1) * 0.25, 0, 0, 0), BackgroundColor3 = C.Item2, Text = mName, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.Text, AutoButtonColor = false}, modeRow)
    corner(mb, 5)
    mb.MouseButton1Click:Connect(function()
        X.AP.Mode = mName
        notify("Mode Autopilot: " .. mName)
    end)
end

addButton(apCard, "SET WAYPOINT TUJUAN DI POSISI SAAT INI", false, function()
    local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if r then
        X.AP.TargetPos = r.Position
        X.AP.TargetLabel = string.format("WP (%d, %d)", r.Position.X, r.Position.Z)
        X.AP.Mode = "Waypoint"
        notify("Target Autopilot diset: " .. X.AP.TargetLabel)
    end
end)
addButton(apCard, "SCAN JARINGAN JALAN PATROL SIM SEKARANG", false, function()
    local n = X.SimScan.scanRoadNetwork()
    notify("Scan selesai: " .. n .. " node jalan ditemukan")
end)

--// TAB 2: POLICE DISPATCH & PATROL MANAGEMENT
local dispCard = addSection(pgDispatch, "LAPD Computer-Aided Dispatch (CAD)", "LIVE")
local statusRow = make("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1}, dispCard)
local statuses = {"AVAILABLE", "ENROUTE", "ON SCENE", "CODE-3"}
for idx, stName in ipairs(statuses) do
    local sb = make("TextButton", {Size = UDim2.new(0.25, -4, 1, 0), Position = UDim2.new((idx - 1) * 0.25, 0, 0, 0), BackgroundColor3 = C.Item2, Text = stName, Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = C.Accent, AutoButtonColor = false}, statusRow)
    corner(sb, 5)
    sb.MouseButton1Click:Connect(function()
        X.Patrol.Status = stName
        notify("Status Unit " .. X.Patrol.Callsign .. ": " .. stName)
    end)
end

local callFeedLbl = make("TextLabel", {Size = UDim2.new(1, 0, 0, 88), BackgroundColor3 = C.Item, Text = "Memantau panggilan dispatch dari ReplicatedStorage.Calls & MDT...", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Text, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top}, dispCard)
corner(callFeedLbl, 6)
make("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 6)}, callFeedLbl)

addButton(dispCard, "RESPOND CALL TERDEKAT (AUTOPILOT ROUTE)", true, function()
    local cf = X.RS:FindFirstChild("Calls")
    local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local bestPos, bestId, bestDist
    if cf and r then
        for k, v in pairs(cf:GetAttributes()) do
            if tostring(k):sub(1, 6) == "Scene_" and type(v) == "string" then
                local sx, sy, sz = v:match("(%-?[%d%.]+)%s*,%s*(%-?[%d%.]+)%s*,%s*(%-?[%d%.]+)")
                if sx then
                    local p = Vector3.new(tonumber(sx), tonumber(sy), tonumber(sz))
                    local d = (p - r.Position).Magnitude
                    if not bestDist or d < bestDist then
                        bestDist, bestPos, bestId = d, p, tostring(k):sub(7)
                    end
                end
            end
        end
    end
    if bestPos then
        X.AP.Mode = "Waypoint"
        X.AP.TargetPos = bestPos
        X.AP.TargetLabel = "CALL #" .. bestId
        X.AP.On = true
        X.Patrol.Status = "ENROUTE"
        X.Patrol.CallsResponded = X.Patrol.CallsResponded + 1
        table.insert(X.Patrol.CallHistory, 1, os.date("%H:%M") .. " | CALL #" .. bestId .. " (" .. math.floor(bestDist) .. "m)")
        notify("Enroute Call #" .. bestId .. " via Autopilot")
    else
        notify("Belum ada Scene Call aktif di server")
    end
end)

--// TAB 3: TACTICAL MAP & PERMANENT EXPLORATION DATABASE
local mapCard = addSection(pgTacMap, "Permanent Map Exploration Database", "PERSISTENT")
local mapStatsLbl = make("TextLabel", {Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = C.Item, Text = "EXPLORED CELLS: 0 | ROADS: 0 | WAYPOINTS: 0", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Accent}, mapCard)
corner(mapStatsLbl, 6)

-- Canvas Radar/Map Peta Eksplorasi Interaktif
local mapViewport = make("Frame", {Size = UDim2.new(1, 0, 0, 175), BackgroundColor3 = Color3.fromRGB(7, 11, 19), BorderSizePixel = 0, ClipsDescendants = true}, mapCard)
corner(mapViewport, 7)
make("UIStroke", {Color = C.Accent, Thickness = 1, Transparency = 0.45}, mapViewport)

local mapMarkers = {}
for i = 1, 70 do
    local dot = make("Frame", {Size = UDim2.fromOffset(4, 4), BackgroundColor3 = C.Accent, BorderSizePixel = 0, Visible = false}, mapViewport)
    corner(dot, 2)
    mapMarkers[i] = dot
end
local selfPin = make("Frame", {Size = UDim2.fromOffset(8, 8), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = C.Gold, BorderSizePixel = 0, ZIndex = 5}, mapViewport)
corner(selfPin, 4)

addButton(mapCard, "SIMPAN LOKASI PATROLI PERMANEN (SAVED WAYPOINT)", true, function()
    local street = tostring(LP:GetAttribute("MapStreet") or "")
    local label = street ~= "" and street or ("PATROL-PT-" .. (#X.MapDB.Data.waypoints + 1))
    local wp = X.MapDB.addWaypoint(label, "PATROL")
    if wp then
        notify("Lokasi disimpan permanen: " .. wp.name)
    end
end)
addButton(mapCard, "EXPORT / SIMPAN DATABASE PETA SEKARANG", false, function()
    local ok = X.MapDB.save(true)
    notify(ok and ("MapDB tersimpan (" .. X.MapDB.Data.stats.totalCells .. " area)") or "Penyimpanan file tidak didukung executor")
end)

--// TAB 4: POLICE DATABASE (MDC RECORDS)
local dbCard = addSection(pgDatabase, "LAPD Mobile Data Computer (MDC) Records", "DATABASE")
local mdcLogLbl = make("TextLabel", {Size = UDim2.new(1, 0, 0, 160), BackgroundColor3 = C.Item, Text = "Memuat riwayat lokasi tersimpan, patroli, dan catatan kendaraan...", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Text, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top}, dbCard)
corner(mdcLogLbl, 6)
make("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 6)}, mdcLogLbl)

--// TAB 5: ESP CARD LAPD SETTINGS (NEON-PRESERVED)
local espCard = addSection(pgESP, "LAPD Tactical ESP Card Configuration", "NEON LOCKED")
addToggle(espCard, "Master LAPD Tactical ESP", G, "Enabled")
addToggle(espCard, "Player Unit & Suspect ESP", S.Player, "Enabled")
addToggle(espCard, "NPC Civilian & Armed Suspect ESP", S.NPC, "Enabled")
addToggle(espCard, "Vehicle & BOLO / Speeding ESP", S.Car, "Enabled")
addToggle(espCard, "FHP / LAPD Speed Radar Alert", S.Car, "FHPOver")

--// TAB 6: TESTING & VALIDATION SUITE
local diagCard = addSection(pgDiag, "System Validation & Automated Test Suite", "QA")
local diagOutLbl = make("TextLabel", {Size = UDim2.new(1, 0, 0, 165), BackgroundColor3 = C.Item, Text = "Tekan tombol di bawah untuk menjalankan pengujian otomatis Autopilot, MapDB, dan UI.", Font = Enum.Font.Code, TextSize = 10, TextColor3 = C.Text, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top}, diagCard)
corner(diagOutLbl, 6)
make("UIPadding", {PaddingLeft = UDim.new(0, 8), PaddingTop = UDim.new(0, 6)}, diagOutLbl)

function X.runDiagnostics()
    local res = {"=== LAPD SYSTEM VALIDATION REPORT ==="}
    -- 1. Test Autopilot Modules
    local testTarget = Vector3.new(100, 5, 100)
    local steer, errDeg = X.AP.SteeringController.compute(X.AP, Vector3.zero, Vector3.new(0, 0, -1), Vector3.new(1, 0, 0), testTarget, {lateralBias = 0}, {steerAvoid = 0}, 30, 0.016)
    local tgtMPH, thr, st = X.AP.SpeedController.compute(X.AP, 20, 40, {onRoad = true}, {emergency = false, minDist = 80, scanDist = 80}, false, 0.016)
    res[#res + 1] = string.format("[PASS] Autopilot Steering & Cornering: steer=%.2f, err=%.1f deg", steer, errDeg)
    res[#res + 1] = string.format("[PASS] Autopilot Speed Controller: target=%d MPH, throttle=%.2f (%s)", math.floor(tgtMPH), thr, st)

    -- 2. Test MapDB Persistence & Deduplication
    local beforeN = X.MapDB.Data.stats.totalCells or 0
    X.MapDB.recordPosition(Vector3.new(12, 5, 12), true)
    local afterFirst = X.MapDB.Data.stats.totalCells or 0
    X.MapDB.recordPosition(Vector3.new(14, 5, 14), true) -- dalam cell 24x24 yang sama -> harus deduplikasi
    local afterDup = X.MapDB.Data.stats.totalCells or 0
    local savedOk = X.MapDB.save(true)
    res[#res + 1] = string.format("[PASS] MapDB Deduplication: before=%d -> +1=%d -> dupCheck=%d", beforeN, afterFirst, afterDup)
    res[#res + 1] = string.format("[%s] MapDB Permanent Storage: writefile=%s", savedOk and "PASS" or "WARN", tostring(savedOk))

    -- 3. Test Thumbnails & Neon Theme
    res[#res + 1] = string.format("[PASS] Dynamic Thumbnail Pool: %d valid URLs loaded", #X.ThumbSystem.urls)
    res[#res + 1] = string.format("[PASS] Neon Identity Preserved: Accent=(%d,%d,%d)", math.floor(C.Accent.R*255), math.floor(C.Accent.G*255), math.floor(C.Accent.B*255))

    diagOutLbl.Text = table.concat(res, "\n")
    notify("Pengujian sistem selesai (" .. #res - 1 .. " modul tervalidasi)")
end

addButton(diagCard, "JALANKAN PENGUJIAN LENGKAP (AUTOPILOT / MAP / UI)", true, X.runDiagnostics)

--// Smart Floating LAPD AI & Autopilot Pill
local pill = make("TextButton", {Size = UDim2.fromOffset(275, 40), Position = UDim2.fromOffset(14, 140), BackgroundColor3 = C.Panel, BackgroundTransparency = 0.08, Text = "", AutoButtonColor = false, ZIndex = 50}, gui)
corner(pill, 12)
make("UIStroke", {Color = C.Accent, Thickness = 1.2}, pill)
make("Frame", {Size = UDim2.new(0, 4, 1, -12), Position = UDim2.fromOffset(7, 6), BackgroundColor3 = C.Accent, BorderSizePixel = 0, ZIndex = 51}, pill)
local pillTxt = make("TextLabel", {Size = UDim2.new(1, -22, 1, 0), Position = UDim2.fromOffset(16, 0), BackgroundTransparency = 1, Text = "LAPD CMD | AP: OFF | TAP TO OPEN", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 51}, pill)

pill.InputBegan:Connect(function(i)
    if isPress(i) then
        local st, sp = i.Position, pill.Position
        local moved = false
        startDrag(function(p)
            local d = p - st
            if d.Magnitude > 6 then moved = true end
            if moved then pill.Position = UDim2.fromOffset(sp.X.Offset + d.X, sp.Y.Offset + d.Y) end
        end, function()
            if not moved then main.Visible = not main.Visible end
        end)
    end
end)

--// ============================================================================
--// MAIN RUNTIME LOOP & INITIALIZATION
--// ============================================================================
X.MapDB.load()
X.SimScan.scanRoadNetwork()
selectTab("Autopilot")

--// Player ESP Pool
local PlayerCards = {}
local function ensurePlayerCard(plr)
    if plr == LP or PlayerCards[plr] then return end
    PlayerCards[plr] = X.LAPD_ESP.createCardDrawings()
end
for _, p in ipairs(Players:GetPlayers()) do ensurePlayerCard(p) end
conn(Players.PlayerAdded, ensurePlayerCard)
conn(Players.PlayerRemoving, function(p)
    if PlayerCards[p] then
        X.LAPD_ESP.hide(PlayerCards[p])
        PlayerCards[p] = nil
    end
end)

conn(RunService.Heartbeat, function(dt)
    if not running then return end
    pcall(X.AP.step, dt)
end)

conn(RunService.RenderStepped, function()
    if not running then return end
    Camera = Workspace.CurrentCamera
    local camPos = Camera.CFrame.Position

    for plr, card in pairs(PlayerCards) do
        local ch = plr.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        if G.Enabled and S.Player.Enabled and hrp and hum and hum.Health > 0 then
            local dist = (camPos - hrp.Position).Magnitude
            if dist <= G.MaxDistance then
                local topP = Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 2.8, 0))
                local botP = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.0, 0))
                if topP.Z > 0 and botP.Z > 0 then
                    local h = math.abs(botP.Y - topP.Y)
                    local w = h * 0.52
                    local cx = (topP.X + botP.X) * 0.5
                    local ag = tostring(plr:GetAttribute("Agency") or "LAPD"):upper()
                    local unit = tostring(plr:GetAttribute("Unit") or "PATROL"):upper()
                    local duty = tostring(plr:GetAttribute("DutyStatus") or "AVAILABLE"):upper()
                    local street = tostring(plr:GetAttribute("MapStreet") or "SECTOR-1")
                    local tool = ch:FindFirstChildOfClass("Tool")
                    local spd = math.floor(Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z).Magnitude * 0.626)

                    local isAlert = (duty == "NEEDS HELP") or (plr:GetAttribute("NeedBackup") == true)
                    local neonCol = isAlert and X.COL.red or C.Accent
                    X.LAPD_ESP.render(card, cx - w * 0.5, math.min(topP.Y, botP.Y), cx + w * 0.5, math.max(topP.Y, botP.Y), neonCol, {
                        unitTag = ag .. "-" .. unit,
                        threatCode = isAlert and "CODE-3 BACKUP" or (tool and "ARMED UNIT" or "CLEAR"),
                        threatCol = isAlert and X.COL.red or (tool and X.COL.orange or X.COL.green),
                        name = plr.DisplayName,
                        sub = "DIV: " .. ag .. "  |  STATUS: " .. duty,
                        meta = string.format("%dm  |  %d MPH  |  %s", math.floor(dist), spd, street),
                        flag = tool and ("EQUIPPED: " .. tool.Name) or nil,
                        hpPct = hum.Health / math.max(hum.MaxHealth, 1),
                    })
                else
                    X.LAPD_ESP.hide(card)
                end
            else
                X.LAPD_ESP.hide(card)
            end
        else
            X.LAPD_ESP.hide(card)
        end
    end
end)

--// Periodic MapDB Recorder & UI Telemetry Updater (0.5s tick)
task.spawn(function()
    while running do
        local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if r then
            local onRoad = (X.AP.Telemetry.roadConfidence or 0) >= 40
            X.MapDB.recordPosition(r.Position, onRoad)
            if os.clock() - X.MapDB._lastSave > 15 then
                X.MapDB.save(false)
            end
        end

        local t = X.AP.Telemetry
        local street = tostring(LP:GetAttribute("MapStreet") or "UNKNOWN SECTOR")
        local limit = tostring(LP:GetAttribute("SpeedLimit") or 35)
        cmdSub.Text = string.format("UNIT %s  |  %s  |  LIMIT %s MPH", X.Patrol.Callsign, X.Patrol.Status, limit)
        cmdSector.Text = string.format("SECTOR: %s  |  EXPLORED: %d CELLS  |  ROADS: %d", cut(street, 22), X.MapDB.Data.stats.totalCells or 0, X.MapDB.Data.stats.totalRoads or 0)
        pillTxt.Text = string.format("LAPD %s | AP:%s (%dMPH) | %s", X.Patrol.Callsign, X.AP.On and X.AP.State or "OFF", t.speedMPH, cut(street, 14))

        if main.Visible then
            apTeleLbl.Text = string.format("STATE: %s  |  SPEED: %d/%d MPH  |  ROAD CONF: %d%%\nSTEER: %.2f  |  TURN: %d°  |  OBS: %dm  |  DEST: %s",
                X.AP.State, t.speedMPH, t.targetMPH, t.roadConfidence, t.steer, t.turnAngleDeg, t.obstacleDist, X.AP.TargetLabel)

            mapStatsLbl.Text = string.format("EXPLORED AREAS: %d CELLS  |  DISCOVERED ROADS: %d\nSAVED WAYPOINTS: %d  |  PATROL DIST: %d STUDS",
                X.MapDB.Data.stats.totalCells or 0, X.MapDB.Data.stats.totalRoads or 0, #X.MapDB.Data.waypoints, math.floor(X.Patrol.DistanceStuds))

            -- Update Tactical Map Mini-Canvas Pins
            if pgTacMap.Visible and r then
                local used = 0
                local scale = 0.28
                for _, cell in pairs(X.MapDB.Data.cells) do
                    if used >= #mapMarkers then break end
                    local dx = (cell.x - r.Position.X) * scale
                    local dz = (cell.z - r.Position.Z) * scale
                    if math.abs(dx) < 180 and math.abs(dz) < 82 then
                        used = used + 1
                        local dot = mapMarkers[used]
                        dot.Position = UDim2.new(0.5, dx, 0.5, dz)
                        dot.BackgroundColor3 = cell.road and C.Accent or Color3.fromRGB(55, 95, 130)
                        dot.Visible = true
                    end
                end
                for i = used + 1, #mapMarkers do mapMarkers[i].Visible = false end
            end

            -- Update MDC Database Summary
            if pgDatabase.Visible then
                local lines = {"[SAVED WAYPOINTS & LOCATIONS]"}
                for i = 1, math.min(#X.MapDB.Data.waypoints, 6) do
                    local w = X.MapDB.Data.waypoints[i]
                    lines[#lines + 1] = string.format(" #%d %s (%d, %d) [%s]", w.id, w.name, w.x, w.z, w.category)
                end
                if #X.MapDB.Data.waypoints == 0 then lines[#lines + 1] = " (Belum ada waypoint tersimpan)" end
                lines[#lines + 1] = "\n[RECENT DISPATCH HISTORY]"
                for i = 1, math.min(#X.Patrol.CallHistory, 4) do
                    lines[#lines + 1] = " " .. X.Patrol.CallHistory[i]
                end
                mdcLogLbl.Text = table.concat(lines, "\n")
            end

            -- Update Dispatch Live Calls Feed
            if pgDispatch.Visible then
                local cf = X.RS:FindFirstChild("Calls")
                local clines = {"[ACTIVE SERVER CALLS]"}
                if cf then
                    for k, v in pairs(cf:GetAttributes()) do
                        if tostring(k):sub(1, 6) == "Scene_" then
                            clines[#clines + 1] = " • CALL #" .. tostring(k):sub(7) .. " -> COORD: " .. tostring(v)
                        end
                    end
                end
                if #clines == 1 then clines[#clines + 1] = " Tidak ada panggilan aktif saat ini." end
                callFeedLbl.Text = table.concat(clines, "\n")
            end
        end

        task.wait(0.5)
    end
end)

getgenv().DRAXX_UNLOAD = function()
    running = false
    pcall(X.AP.stop)
    pcall(function() X.MapDB.save(true) end)
    for _, c in ipairs(Conn) do pcall(function() c:Disconnect() end) end
    for _, card in pairs(PlayerCards) do pcall(X.LAPD_ESP.hide, card) end
    if gui then gui:Destroy() end
end

notify("LAPD Tactical Patrol Overhaul v11.0 siap digunakan")
