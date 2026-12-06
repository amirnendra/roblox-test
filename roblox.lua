--// DRAXX v5.5 | Multi-Game Hub + Patrol Helper (Delta)
--// Profil: Patrol Sim (disesuaikan dgn scan map 99890824883215), Rhythm System V3, Universal (auto detect)
if getgenv and getgenv().DRAXX_UNLOAD then pcall(getgenv().DRAXX_UNLOAD) end

local X = {STRICT = false, boloNorm = ""} -- semua helper data-map ditaruh di sini (hemat jatah 200 local top-level)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
X.VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")
X.TeleportService = game:GetService("TeleportService")
X.MarketplaceService = game:GetService("MarketplaceService")
local TweenService = game:GetService("TweenService")
X.HttpService = game:GetService("HttpService")
X.GuiService = game:GetService("GuiService")
X.Stats = game:GetService("Stats")
pcall(function() X.VIM = game:GetService("VirtualInputManager") end)
local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

--// THEME
local C = {
    BG = Color3.fromRGB(13, 13, 18), Panel = Color3.fromRGB(19, 19, 26),
    Item = Color3.fromRGB(26, 26, 35), Item2 = Color3.fromRGB(42, 42, 56),
    Border = Color3.fromRGB(46, 46, 62), Accent = Color3.fromRGB(235, 60, 90),
    Text = Color3.fromRGB(230, 230, 240), Dim = Color3.fromRGB(128, 128, 150),
}
local THEMES = {
    {"Crimson", Color3.fromRGB(235, 60, 90)}, {"Violet", Color3.fromRGB(150, 100, 255)},
    {"Ocean", Color3.fromRGB(60, 150, 255)}, {"Mint", Color3.fromRGB(60, 220, 150)},
    {"Cyan", Color3.fromRGB(40, 210, 230)}, {"Sunset", Color3.fromRGB(255, 140, 50)},
    {"Gold", Color3.fromRGB(255, 205, 50)}, {"Pink", Color3.fromRGB(255, 100, 200)},
}
local accentFns = {}
local function reg(fn) fn(C.Accent) table.insert(accentFns, fn) end
local function setAccent(c)
    C.Accent = c
    for _, fn in ipairs(accentFns) do pcall(fn, c) end
end

--// SETTINGS
local function charCfg(col)
    return {Enabled = true, Box3D = true, Box2D = false, Fill = false, Name = true, Health = true,
        HealthText = false, Distance = true, Tool = false, Tracer = false, Skeleton = false,
        HeadDot = false, Chams = false, HideDead = true, ShowArmed = true, ArmedAlert = true, Color = col,
        ArmedColor = Color3.fromRGB(255, 40, 40),
        Corner = true, Card = true, Look = false, Arrow = true, Pulse = true, ArmedChams = true, VisCheck = false,
        Speed = true, Outline = true}
end
local S = {
    Player = charCfg(Color3.fromRGB(255, 70, 70)),
    NPC = charCfg(Color3.fromRGB(255, 170, 40)),
    Car = {Enabled = true, Box3D = false, Box2D = false, Fill = false, Name = true, Distance = true,
        Tracer = false, Chams = false, Color = Color3.fromRGB(70, 170, 255),
        ShowPolice = true, PoliceColor = Color3.fromRGB(80, 255, 140),
        Corner = true, Card = true, Arrow = true, Pulse = true, ThreatChams = true, Speed = true, Flags = true, Outline = true},
}
S.Player.Tool = true
S.Player.Skeleton = true
S.Player.Look = true
S.Player.VisCheck = true
S.NPC.Health = false
S.NPC.Tool = true
S.NPC.Box3D = false
local G = {Enabled = true, TeamCheck = false, TeamColor = false, Rainbow = false, MaxDistance = 2000,
    TextSize = 13, Thickness = 1, TracerOrigin = "Bottom", ThreatHUD = true, ArrowRange = 300, NpcKeywords = "townsperson,npc,civilian,pedestrian,citizen"}
local M = {Crosshair = false, Watermark = true, FOV = false, FOVValue = 90, Fullbright = false, NoFog = false,
    TimeOn = false, TimeValue = 12, Radar = true, RadarSize = 130, RadarRange = 250,
    RadarPosX = 9, RadarPosY = 26, RadarAlpha = 0.5, RadarDot = 5, RadarRotate = true, RadarDrag = false,
    Speed = false, SpeedValue = 32, SpeedMode = "CFrame", Fly = false, FlySpeed = 60, Noclip = false, InfJump = false,
    JumpOn = false, JumpValue = 80, GravityOn = false, GravityValue = 60, AntiAFK = true,
    UnlimitedZoom = false, JoinNotify = true, ClickTP = false, UIScale = 1}

--// GAYA ESP: pilih satu (Box / Biasa / Modern), tiap ESP (Player, NPC, Car) punya pilihan sendiri
X.STYLES = {
    Box = {Box2D = true, Outline = true, Box3D = false, Corner = true, Card = false, Pulse = false, Arrow = false, Look = false, Fill = true, FillAlpha = 0.9, BoxCombo = true},
    Biasa = {Box3D = true, Box2D = false, Corner = false, Outline = false, Card = false, Pulse = false, Arrow = false, Look = false, Fill = false, BoxCombo = false},
    Modern = {Corner = true, Box2D = false, Box3D = false, Outline = true, Card = true, Pulse = true, Arrow = true, Look = true, Fill = false, BoxCombo = false},
}
function X.applyStyle(cfg)
    local st = X.STYLES[cfg.Style or "Modern"]
    if st then for k, v in pairs(st) do cfg[k] = v end end
end
for _, c in ipairs({S.Player, S.NPC, S.Car}) do c.Style = "Modern" X.applyStyle(c) end
S.Player.Look = true S.NPC.Look = false

local Conn = {}
local running = true
local function conn(sig, fn) local c = sig:Connect(fn) table.insert(Conn, c) return c end
local modConns, modToken = {}, 0
local function mconn(sig, fn) local c = sig:Connect(fn) table.insert(modConns, c) return c end

--// UTIL
local function make(class, props, parent)
    local i = Instance.new(class)
    for k, v in pairs(props) do i[k] = v end
    i.Parent = parent
    return i
end
local function draw(t, p)
    local o = Drawing.new(t)
    for k, v in pairs(p) do o[k] = v end
    return o
end
local function tw(o, props, t, style, dir)
    local tween = TweenService:Create(o, TweenInfo.new(t or 0.15, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tween:Play()
    return tween
end
local function corner(o, r) return make("UICorner", {CornerRadius = UDim.new(0, 0)}, o) end -- semua UI KOTAK (tanpa rounded)
local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
local function headshot(id) return "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150" end
local function parseKw(s) local t = {} for w in tostring(s):gmatch("[^,%s]+") do t[#t + 1] = w:lower() end return t end
local function kwMatch(name, list)
    name = name:lower()
    for _, k in ipairs(list) do if name:find(k, 1, true) then return true end end
    return false
end

--// X.ICONS (gambar PNG di-download sekali, disimpan, dipakai getcustomasset)
--// Kalau executor tidak support / download gagal -> otomatis pakai huruf sebagai cadangan.
X.ICON_URL = "https://img.icons8.com/ios-filled/50/FFFFFF/%s.png"
X.ICONS = {
    player = "user", npc = "bot", car = "car", visual = "visible", fly = "paper-plane", teleport = "marker",
    game = "controller", config = "settings", misc = "toolbox", theme = "paint-palette", info = "info",
    rhythm = "musical-notes", logo = "lightning-bolt", scan = "search", helper = "shield",
}
X.LOGO_B64 = "iVBORw0KGgoAAAANSUhEUgAAAJAAAACQCAYAAADnRuK4AAAQbElEQVR42u1daVfbSBa9sgw4EIgTAiEQMnO65///nDlnprd0p5PQISzNEhyDpfmg+6aeC622bEvKe+dw8CKE7Lq6dd9Sr4I4jmFmNqv17CswMwCZGYDM2mn9hlxHoB6bKDMAVTYDjU1hC2MkM2OgQrAIkCOykTGSAag0eAb8CQGMAVwrAAUGJgNQnoUANgHsAtgBMAJwAuACwMTAYwDKYp1YabAtAPsAXgG45zVNAFyq40K+ZmYAesRA6wA2+DgE8BzAN4LrmtOagccAlOkF9gmYUz6PAbwgmNb4+sSYyACUZw8A7gikGMATAM8IoAjAOY8x8BiAMnXRGoC/AZxxSnsDYKh00JkxkQEobyoTcX3F1wYE0o465tw0kQHIt4i/hWnWlDsfATiisA4JslNOZ8ZEBqBHQArVNY0AfCagDhQTyXRmTGQA+v/UJAwUYTp4OALwEUl86JiaSMyYyACUO6WJJrpTTLQPYBvAoTFRc8RrU7wwP+/lM9EHAO/5WEC0S/aBYqKmfB5joIYMRI8MI5qoTyZ6AmCPQGuCdxYo4McGoNW58r5pUIzpnY0Ioi0Ar/k5TlaoiSQlE/LaHlJAZQBasYWKiU75mmiiPQ7aqphondeww/9/CRc9NwZa8nSVZRPv8RcluDfp6ocA/loSE+lzbyCJVx3x+Z9876zrTNRv4TXLwD1wgHoAXgJ4ShaIkNQTjZbIRCGZcJsMtEVAB2SjzjJRE7wwif1MFKOgIhOdICn9eELvbJ/TyiK9syjl+QWAXzl97QH4F6ZjV0HXPLR+i69dM9EFb4aQOmRPTSHLYqIHJMngD2ShDcVE6CoTNSUSXaR/yjDROVkgQlIKcoQk+PiRA7poTSSfIVLXcsTpdRPAO4Yh9PGxAaiZTNQjE+3z9S9LYqKQ/3tMsPQ8JooUE8XGQMv1wmZhoiGSuqI1NbUsM050rsINQ+qyPxiG6MTKky4wUBETvUBSsD/hwN0tATwilMcMK0QEsaRgQuUpxsZA9Vhc0gurykQ93v3HHMT3S2AiP6d3zv9zhCR/t0VN9LHtTNQlBspioj4H5wWnkvslM1EMF7MKkVRabitNJBUFsTHQ8jRQXjePrIh1vAImStNEEyT5uz1qohhJHKuV3llbGSiuyEQ6pTAkE33j68vURPpapN77Nd9vpSbqSoOpoiy+aKL3HMA1MtEhpxQNukUA3S/xuEQSsT6lJvoBj2ubAmOgxWmcUDFMkX5Iy531FBOJJtJxokVNI4ECtHiKmx4TfWkTE/Vbwi56jfwAySqNZwC+AvjELzxLy0xSPCKJE+2QhSRONFLMPJmBbSIPKHHB1HsJ4Cd6Zwf8bKKJFg3m75aBBhSgx2rAJUg4qchEEb2z3QzvrMrg6VRGXJGJQCbabhsTtQ1AAT2XZ5x+ehx4KXedzMBEscdE2jubhYl6KUApYqIrAL8QPK94k/QYJ3poMhO1VQOJR9NHEpST2uhLFOe8/DhR7DGReGdVNNE9knKSZzzPCNNLscsw0RmvY6BukKjpTNQ2APXJEt+oEwIAt/zSjwimDxU0kfQh8uNEm2Siu5JMJCtp+0rL3KvpqSoTHZCJjvm6rvc2ANVg90hqb0a88zcorAcoH2kWcPnNrA7IaJLHKpPFv4drCvFUAVFAUYWJhBUlTvSK713QaYgNQPPHVnpkomu4wFyoxPVaRSaKea6Axw6pR9Y9JtLn8XNYwkLg3x6TEf+L4tpo//k140SHSOqJjjlWf6lraYQuaisDCYDAL3TEO3adnkyVnJcMgjCRiODdHCYKMkBwS+BK89AXHPxoBia6UmM0JMPq2iZjoJqAJKL6i2KI7QpM5GfOL1U8J4uJeilMpPXQJ75/yClxndqmKhPdIsnaHxLMr3j+UcbxBqA5mOgBrh1ezDt2n8//qpGJss4TeEz0nsf96Gmiv0sIYs1EN3Apjy0yW2Nc+i6Uc+jBGJOJHhSDvOHn/LMGJgpzGC1OuS6pgT7k3z8hE30u0DAxpnNhIvZD5YmODUD1Bxl17Y0U60tF4kNNTJSWO8tiImkKATLHEG7xYdmVq4Hy9HpeLMwANAdY5Hcvg0Ek0jwhiI5qYqIjgqHIO9PsIVHyY2qiLQA/Y7oOKM/rBKZ7B8QGoMUBSwSurr3pURO9IvWXyXnNoon882gX/yOfSwfa15juQNtKa3tBWVod9SSFQQCXrjhCuex7FhNFOYzWS/n/AqKY+qxPXXaEJOL9b0xHrOMMZ0H/NgAtwcrWAVVlIrE9xUR5mkhPuSMCbovT2QYDhjAGap7l1QEN52CiK/VczrPO8xRFrMU7G8H1FOp5TDMxALWLiWaNE8HTRCKWv5bQRBN0ZDeirgJIx1CiAiZ6A7ditIp3dqUeP1fe2R9IAolZmmhWtmlkZ4+uAiiuwEQSsS6b8/KZSITyHlwt0EmBJgq78kV/D1OYDHoRE71V8Z3bCproWmmuIVyntE/qPEHGNYVoeb+gfkfBIltF+as2suJEIAvJerGTGbyzB4JRmGjM52PMt2TbALRg870YKemQhpcnmK5xjjLiRCKspfmB9qqKmAhkm89wlY1SmfhBMZHWZXEXgNVFBtqAC/R942sCokkGE12ogd2F6+ZxUkETyXQmnTjeEsxnKQAyBmrw9LUOV1YaKn2i11r5TOS75lIItgHg9wpMJKUcX+E2FF4rEPtlXXkR/UGTmKvfwRtinb/v+domPS0ByaiAiWSgdj1NVMREoYrtyCqKHjpuXQNQqMAjy2QmcKs2BkhSCQ85TJQVsS5apREVxKOydJt5YQ2cxiacSm7IBk9VvOeeIMljojMlciXndV+SiTRAJiUAbwxUk9XhlUTewMi0dAUX7DtW3tGowDsTdqjCRHmM5IMnqvjZoqZNjV0OJK5xkL4RSGsUxUPFRJ9zmEiv0UIKEy2jr5AxUMWpp447K1Z3q3xGaQIud/0O4zSy/nxc0jvTTOTnzqqyZ5kmDOaFrdAiftnSI1FHnkUg7xIE5zlxorQ6IJ07+66ZqN8g5olqBE6c8uN7WTGS8tKXvIbPFeNEaVn8TnSfNwZKF7N61YZomz24XX5kX/q7AiYKVJxoD27/stH3Bp6mAKjunFDWzoe6PnlCTSQgGSIJOEo2vqwm2sH0nhx3XmwnMgB1z3Rd0CVc5l76SH/D47018nJnL+AqEkUT3fN5YABqpgXe76Lj4LEIUjSReFl6TX0RE4m+Eu8soCaS0o61mpnVVmUsEVySxohzjtOaqKcEctbeGj4T6elsl0C6hkui2hTWYou9gU97v4iJxMsqYiKJOw0Ivh0+vkZ9iwajJgKy30HQSBb+KVxSNc4BUhoT6ZWs0u+wyDsT9tpBsvJ0Ex2uA+pqHOgBSQL1BQdRunrdegwSl2AiiVi/QZICKcqdXSlAbRPAdYcjLBe2YJsgKea65mAPkKQsxgTRPH2khYnycmdSYL8OVxHwYAzUvinslAN7wJ81AL+pqSbIYB99nnP12jO41Ra6d3MaE0mbO9mV8MabKucZK0nLWC5swSC6UYP/Fm69VlSRiS7VwA/hejenaSIt3G+/B/3TFADNEonO6s6hB/IOrv/OPtzOPFWYyF88KN7ZBubvaG8AaoHJdAIO/DxMJOWyurIxq7tH3oZ4BqAWTGHaRvTE5mUiv1Y6bedDYaLYGKi5ppsMRAXHaU0k6YVjuKaZoOdUpitHWsezKn2GDEANAQ9SwBOUZCJZOSreWRkmSutU1sP0qo20iPWkIKZjK1NXFOeROMwGkmhvH+UizVC6J5hTE5XtvWgM1DCTbZVukZRQSOPtLMBkMdEpHx/kaKKi3aB17uw5wwVld4OWmqWeAWj5AvmOgzfkwL8ksC5LaBlfE8HTRLMwke5HnbUbdGAMtDzvqVegZWS5zTsO2B5cs8qLklrG10T7OZooj4n8ftRDuNxZXmWjaaAFCeNJSf2gXfMBXGlpCNerp8irgsc2b+DasszCRHLOF6i2W5ABqCbmiXKAlWYycBHcrsfbSHZB/lKRiU557Cu43XXewfVBLJM7+1vpmiFcexftnQl4Z9E+Vg+U4VVdIyl92OYXLxnvuASLSD9C2X/9GZkEJZlIBv8WLu1xBNdoChWZ6AIu4bmb4p3FKbEsY6AZGQdKcG5RDO9SU2iRWyY2c6YG/wDJei+fiYr25rqD20VHFg+mMVGRd+bvFqR7L97ZFFY/mEbKq5I9QmPetbd4nFvKYqKPShPVwUSHFZkobbcgwPUZukfSeHOE6b6NBqAa7BLJ3qJvOGBPFEM9eCCqykS/IX9XnCwmEu/sNUH5DtUi1mk11uB5ZNlP2HYgNcUL0xnvp5jOVZVlInhMtAm3f+o3FO9Z6jORRKw34faTnzVOFHOK3uPfD+H6GEUGoPo00SWA/5BBDhlPKctEgXf3/0oW2uUg/lqgZbLiRMB0xPoXdZ4Qj2usJzlM9ASuwG2A6e3Gi8zWhZW4+3VPHtn1OI2Jis5zRyaSFafPUX6Rn89En/j8H0oTRSi/L71moj24NfVDnsNa3NXMQqBr/wtZII2J0nRI1q44DxXv3DwmelVBE2XVWAf8TGs8T2gAWh0TFd29ZSPbZZjog2KiWTXROc+7rW6UspvnRqjelOq7A1AaE/1M7+wNBW0At249SxP5A1gGbEXXMs7QRFVzZ+JxntAbu8o4NgtAkQGoGhNdet6QxGU+l9BEdV5LmiaSeiIBe5U40ZnFgZbHRFe8a98SQD/wmDRNlHaueag/SxP1UK3Gel6g95roiTW9HiiNiebRRHUy0ayrPYICgJa9DgNQDUw0yNFE+gvv1fDFF632OICrS6oSb6rKQDaF1cxERZqo7kV/Was9qmbxO2FtAVAaE/1EIXugNNE9pmtvgiVcS1Zl47sC78wA1IA4kWwwN+TAAUk5xQ1c+7logdeSVtn4NidO1DkgtW1VgL+/1iWZ6COSJOxbJGmCUMVO5vXCqjDRKZK6n6+cyn5EUuvU1u+7cwyUxUQSsRYNIvtgYAk6JKueqGruzAC0Qk0kubMjJBHrf3rvLzKCm1fZKLmzMjXWBqAGMBE4lW1x8KS+6GaJ15KWO9O7OHeKidoOoCzvTGqadzm13azgWsYeE2Wt9ijLQrYqY0lMdEYNNCAT3WO6Y9mymUhyZ0eKiXoozp0ZA61YE/1OL21Ar2icc/yivTPdFeQ1XK32ZQVNZJHoJd/9FwpAPbj+0au4Fl1jrbP4EcHeWjHdxS6t/vM7rCaAV9QVRLrHtto763KPRA2aeMXXIdfgdwXZVczYytxZ1/fKaOJ1+Ks9ZD97rYlC5RSYF2b2iBHFOwvhKi3HygFoDRMZgFbLRJL20BHrtBrrwLwwsyxN9IGPq3bUNwAZEwHI7qj/Di49U0dFpQGow0ykc2fCRGO4XYbu+bNhADLL00S6xlo2dvkNrpuH7RdmVqiJBChSY/2S7280URMZgJrJRBInkn3KBnBVBY3awK5n49dYTXSCpL47RlLT9FTd8I0BkTFQs5lI2geHcH2OdMOIlRfpG4Cay0aSCJYErAjpERqUbA3iOLbhar6tUwNFcD2PDEBm7TcT0Wamgb4jDw2wDmVmNXhoNoWZmQYyMzMAmRmAzAxAZgYgMwOQmVlV+x+ZQGY2Sc61qAAAAABJRU5ErkJggg=="
function X.b64dec(s)
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local t = {}
    for i = 1, 64 do t[chars:sub(i, i)] = i - 1 end
    s = s:gsub("[^%w%+/=]", "")
    local out = {}
    for i = 1, #s, 4 do
        local a, b, c, d = t[s:sub(i, i)], t[s:sub(i + 1, i + 1)], t[s:sub(i + 2, i + 2)], t[s:sub(i + 3, i + 3)]
        local n = a * 262144 + b * 4096 + (c or 0) * 64 + (d or 0)
        out[#out + 1] = string.char(math.floor(n / 65536) % 256)
        if c then out[#out + 1] = string.char(math.floor(n / 256) % 256) end
        if d then out[#out + 1] = string.char(n % 256) end
    end
    return table.concat(out)
end
function X.loadLogo()
    if X.logoAsset ~= nil then return X.logoAsset end
    X.logoAsset = false
    pcall(function()
        if writefile and getcustomasset then
            writefile("DRAXX_logo.png", X.b64dec(X.LOGO_B64))
            X.logoAsset = getcustomasset("DRAXX_logo.png")
        end
    end)
    return X.logoAsset
end
X.iconCache = {}
function X.applyIcon(img, fallback, key, color)
    img.ImageColor3 = color or C.Dim
    task.spawn(function()
        local id = X.iconCache[key]
        if id == nil then
            id = false
            if key == "logo" then id = X.loadLogo() or false end
            if not id and getcustomasset and writefile and isfile and readfile and X.ICONS[key] then
                pcall(function()
                    local fn = "DRAXX_ico_" .. key .. ".png"
                    if not isfile(fn) or #readfile(fn) < 200 then
                        local data = game:HttpGet(X.ICON_URL:format(X.ICONS[key]))
                        if #data > 200 then writefile(fn, data) end
                    end
                    if isfile(fn) and #readfile(fn) > 200 then id = getcustomasset(fn) end
                end)
            end
            X.iconCache[key] = id
        end
        if id and img.Parent then img.Image = id img.Visible = true fallback.Visible = false end
    end)
end

--// ROOT GUI
local gui = make("ScreenGui", {Name = "DRAXX", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999}, nil)
local okp = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not okp or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
local ChamFolder = make("Folder", {Name = "Chams"}, gui)

--// NOTIFICATIONS (stack, fade)
local toastHost = make("Frame", {Size = UDim2.fromOffset(250, 300), AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -10, 0, 10), BackgroundTransparency = 1, ZIndex = 50}, gui)
make("UIListLayout", {Padding = UDim.new(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Right,
    SortOrder = Enum.SortOrder.LayoutOrder}, toastHost)
local toastN = 0
local function notify(text)
    toastN = toastN + 1
    local t = make("CanvasGroup", {Size = UDim2.fromOffset(240, 30), BackgroundColor3 = C.Panel, BorderSizePixel = 0,
        GroupTransparency = 1, LayoutOrder = toastN}, toastHost)
    corner(t, 7)
    make("UIStroke", {Color = C.Border, Thickness = 1}, t)
    local bar = make("Frame", {Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, t)
    reg(function(c) bar.BackgroundColor3 = c end)
    make("TextLabel", {Size = UDim2.new(1, -14, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, Text = text,
        Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd}, t)
    tw(t, {GroupTransparency = 0}, 0.2)
    task.delay(2.4, function()
        if t.Parent then tw(t, {GroupTransparency = 1}, 0.25) task.wait(0.28) t:Destroy() end
    end)
    local kids = {}
    for _, c in ipairs(toastHost:GetChildren()) do if c:IsA("CanvasGroup") then table.insert(kids, c) end end
    if #kids > 5 then kids[1]:Destroy() end
end
local function copy(t)
    if setclipboard then setclipboard(t) notify("Berhasil dicopy") else notify("Clipboard tidak support") end
end

--// DRAG DISPATCHER (satu handler global, anti numpuk)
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

--// ================= WINDOW =================
local Win = {tabs = {}, current = nil}
local main, mscale, body, sidebar, content, tabList, titleBar, subLabel, profCard, profText
local W, H, userSized, compact, minimized = 560, 350, false, false, false
local function calcSize()
    local vp = Camera.ViewportSize
    return math.clamp(vp.X * 0.88, 380, 640), math.clamp(vp.Y * 0.8, 270, 400)
end

local function layout(animate)
    compact = W < 500
    local sw = compact and 48 or 134
    local h = minimized and 34 or H
    if animate then tw(main, {Size = UDim2.fromOffset(W, h)}, 0.18) else main.Size = UDim2.fromOffset(W, h) end
    sidebar.Size = UDim2.new(0, sw, 1, 0)
    content.Size = UDim2.new(1, -sw, 1, 0)
    content.Position = UDim2.fromOffset(sw, 0)
    profText.Visible = not compact
    for _, t in pairs(Win.tabs) do t.label.Visible = not compact end
end

do
    W, H = calcSize()
    main = make("CanvasGroup", {Name = "Main", Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = C.BG, BorderSizePixel = 0, GroupTransparency = 1}, gui)
    corner(main, 12)
    local mstroke = make("UIStroke", {Color = C.Border, Thickness = 1.2}, main)
    local mbg = make("Frame", {Name = "BG", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.BG, BorderSizePixel = 0, ZIndex = 0}, main)
    local mgrad = make("UIGradient", {Rotation = 125}, mbg) -- gradient di Frame anak (di CanvasGroup langsung bikin SEMUA isi gelap)
    main.BackgroundTransparency = 1
    reg(function(c)
        mstroke.Color = C.Border:Lerp(c, 0.4)
        mgrad.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C.BG:Lerp(c, 0.07)), ColorSequenceKeypoint.new(0.55, C.BG), ColorSequenceKeypoint.new(1, C.BG:Lerp(c, 0.04))})
    end)
    mscale = make("UIScale", {Scale = M.UIScale * 0.92}, main)

    titleBar = make("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.Panel, BorderSizePixel = 0, Active = true}, main)
    local grad = make("UIGradient", {Rotation = 0}, titleBar)
    reg(function(c) grad.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C.Panel:Lerp(c, 0.3)), ColorSequenceKeypoint.new(1, C.Panel)}) end)
    local tline = make("Frame", {Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BorderSizePixel = 0, BackgroundColor3 = C.Accent}, titleBar)
    reg(function(c) tline.BackgroundColor3 = c end)
    local logo = make("ImageLabel", {Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(10, 8), BackgroundTransparency = 1, Visible = false}, titleBar)
    local logoFb = make("TextLabel", {Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(10, 8), BackgroundTransparency = 1,
        Text = "D", Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = C.Accent}, titleBar)
    reg(function(c) logoFb.TextColor3 = c logo.ImageColor3 = c end)
    X.applyIcon(logo, logoFb, "logo", C.Accent)
    X.titleLbl = make("TextLabel", {Size = UDim2.new(1, -120, 1, 0), Position = UDim2.fromOffset(34, 0), BackgroundTransparency = 1, RichText = true,
        Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.Text,
        Text = 'DRAXX  <font size="11" color="rgb(140,140,165)">v6.1</font>'}, titleBar)
    subLabel = make("TextLabel", {Size = UDim2.fromOffset(120, 18), Position = UDim2.new(1, -176, 0, 8), BackgroundColor3 = C.Item,
        Text = "detecting...", Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = C.Accent, BorderSizePixel = 0}, titleBar)
    corner(subLabel, 9)
    reg(function(c) subLabel.TextColor3 = c end)

    body = make("Frame", {Size = UDim2.new(1, 0, 1, -34), Position = UDim2.fromOffset(0, 34), BackgroundTransparency = 1, ClipsDescendants = true}, main)

    local function titleBtn(txt, xoff, cb)
        local b = make("TextButton", {Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, xoff, 0, 4), BackgroundColor3 = C.Accent,
            BackgroundTransparency = 1, Text = txt, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.Dim, AutoButtonColor = false}, titleBar)
        corner(b, 6)
        b.MouseEnter:Connect(function() b.TextColor3 = C.Text tw(b, {BackgroundTransparency = 0.7}, 0.1) end)
        b.MouseLeave:Connect(function() b.TextColor3 = C.Dim tw(b, {BackgroundTransparency = 1}, 0.1) end)
        b.MouseButton1Click:Connect(cb)
    end
    titleBtn("-", -56, function() minimized = not minimized body.Visible = not minimized layout(true) end)

    -- open/close animasi
    local function setOpen(v)
        if v then
            if X.lastWinPos then main.Position = X.lastWinPos end -- buka lagi di posisi terakhir
            main.Visible = true
            tw(main, {GroupTransparency = 0}, 0.2)
            tw(mscale, {Scale = M.UIScale}, 0.25, Enum.EasingStyle.Back)
        else
            X.lastWinPos = main.Position
            tw(main, {GroupTransparency = 1}, 0.15)
            tw(mscale, {Scale = M.UIScale * 0.92}, 0.15)
            task.delay(0.16, function() if main.GroupTransparency >= 0.99 then main.Visible = false end end)
        end
    end
    local function isOpen() return main.Visible and main.GroupTransparency < 0.9 end
    local function toggleMenu() setOpen(not isOpen()) end
    titleBtn("x", -28, function() setOpen(false) end)

    -- sidebar
    sidebar = make("Frame", {Size = UDim2.new(0, 134, 1, 0), BackgroundColor3 = C.Panel, BorderSizePixel = 0}, body)
    make("Frame", {Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = C.Border, BorderSizePixel = 0}, sidebar)
    profCard = make("Frame", {Size = UDim2.new(1, -12, 0, 44), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = C.Item, BorderSizePixel = 0}, sidebar)
    corner(profCard, 8)
    local av = make("ImageLabel", {Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(5, 6), BackgroundColor3 = C.Item2,
        Image = headshot(LP.UserId), BorderSizePixel = 0}, profCard)
    corner(av, 16)
    local avs = make("UIStroke", {Color = C.Accent, Thickness = 1.5}, av)
    reg(function(c) avs.Color = c end)
    profText = make("Frame", {Size = UDim2.new(1, -44, 1, 0), Position = UDim2.fromOffset(42, 0), BackgroundTransparency = 1}, profCard)
    make("TextLabel", {Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 6), BackgroundTransparency = 1, Text = LP.DisplayName,
        Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, profText)
    make("TextLabel", {Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 22), BackgroundTransparency = 1, Text = "@" .. LP.Name,
        Font = Enum.Font.Gotham, TextSize = 9, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, profText)

    tabList = make("ScrollingFrame", {Size = UDim2.new(1, -1, 1, -56), Position = UDim2.fromOffset(0, 56), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, sidebar)
    make("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, tabList)
    make("UIPadding", {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6)}, tabList)
    content = make("Frame", {Size = UDim2.new(1, -134, 1, 0), Position = UDim2.fromOffset(134, 0), BackgroundTransparency = 1}, body)

    -- resize handle (kanan bawah)
    local grip = make("TextButton", {Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -2, 1, -2),
        BackgroundTransparency = 1, Text = "◢", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Dim, ZIndex = 10}, main)
    grip.InputBegan:Connect(function(i)
        if isPress(i) then
            local sx, sy, sw0, sh0 = i.Position.X, i.Position.Y, W, H
            userSized = true
            startDrag(function(p)
                local s = mscale.Scale
                W = math.clamp(sw0 + (p.X - sx) / s, 360, 760)
                H = math.clamp(sh0 + (p.Y - sy) / s, 240, 520)
                layout(false)
            end)
        end
    end)
    grip.MouseEnter:Connect(function() grip.TextColor3 = C.Accent end)
    grip.MouseLeave:Connect(function() grip.TextColor3 = C.Dim end)

    -- drag window
    titleBar.InputBegan:Connect(function(i)
        if isPress(i) then
            local start, sp = i.Position, main.Position
            startDrag(function(p)
                local d = p - start
                local vp = Camera.ViewportSize
                main.Position = UDim2.new(sp.X.Scale, math.clamp(sp.X.Offset + d.X, -vp.X / 2 + 70, vp.X / 2 - 70),
                    sp.Y.Scale, math.clamp(sp.Y.Offset + d.Y, -vp.Y / 2 + 20, vp.Y / 2 - 40))
            end)
        end
    end)

    -- launcher mengambang: drag bebas, nempel ke tepi layar, redup kalau didiamkan, badge ancaman,
    -- tap = buka/tutup menu, TAHAN 0.45 detik = quick menu (ESP / Radar / Speed / Fly)
    local FS = 46
    local float = make("TextButton", {Size = UDim2.fromOffset(FS, FS), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 40),
        BackgroundColor3 = C.Panel, Text = "", AutoButtonColor = false, ZIndex = 20}, gui)
    corner(float, FS / 2)
    local fst = make("UIStroke", {Color = C.Accent, Thickness = 2}, float)
    local fgr = make("UIGradient", {Rotation = 90}, float)
    reg(function(c) fst.Color = c fgr.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, C.Panel:Lerp(c, 0.35)), ColorSequenceKeypoint.new(1, C.Panel)}) end)
    local ring = make("Frame", {Size = UDim2.fromOffset(FS, FS), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, ZIndex = 19}, float)
    corner(ring, 40)
    local rst = make("UIStroke", {Color = C.Accent, Thickness = 2, Transparency = 0.3}, ring)
    reg(function(c) rst.Color = c end)
    task.spawn(function()
        while running do
            ring.Size = UDim2.fromOffset(FS, FS) rst.Transparency = 0.35
            tw(ring, {Size = UDim2.fromOffset(FS + 22, FS + 22)}, 1.3, Enum.EasingStyle.Quad)
            tw(rst, {Transparency = 1}, 1.3)
            task.wait(2.2)
        end
    end)
    local fl = make("ImageLabel", {Size = UDim2.fromOffset(22, 22), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, Visible = false, ZIndex = 21}, float)
    local ffb = make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "D", Font = Enum.Font.GothamBlack,
        TextSize = 20, TextColor3 = C.Accent, ZIndex = 21}, float)
    reg(function(c) ffb.TextColor3 = c fl.ImageColor3 = c end)
    X.applyIcon(fl, ffb, "logo", C.Accent)
    -- badge jumlah ancaman (NPC bersenjata / tembakan / mobil curian / BOLO)
    local badge = make("TextLabel", {Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -4, 0, 4),
        BackgroundColor3 = Color3.fromRGB(255, 55, 55), Text = "0", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0, Visible = false, ZIndex = 23}, float)
    corner(badge, 9)

    -- quick menu
    local quick = make("Frame", {Size = UDim2.fromOffset(150, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.Panel, BorderSizePixel = 0,
        Visible = false, ZIndex = 30}, gui)
    corner(quick, 10)
    local qst = make("UIStroke", {Color = C.Accent, Thickness = 1.2}, quick)
    reg(function(c) qst.Color = c end)
    make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, quick)
    make("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, quick)
    local qrefresh = {}
    local function qbtn(text, tbl, key, order)
        local b = make("TextButton", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.Item, Text = "", AutoButtonColor = false,
            LayoutOrder = order, ZIndex = 31}, quick)
        corner(b, 7)
        local dot = make("Frame", {Size = UDim2.fromOffset(8, 8), Position = UDim2.new(0, 9, 0.5, -4), BorderSizePixel = 0, ZIndex = 32}, b)
        corner(dot, 4)
        make("TextLabel", {Size = UDim2.new(1, -28, 1, 0), Position = UDim2.fromOffset(24, 0), BackgroundTransparency = 1, Text = text,
            Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 32}, b)
        local function paint() dot.BackgroundColor3 = tbl[key] and C.Accent or C.Item2 end
        paint()
        table.insert(qrefresh, paint)
        b.MouseButton1Click:Connect(function() tbl[key] = not tbl[key] paint() end)
    end
    qbtn("ESP", G, "Enabled", 1) qbtn("Radar", M, "Radar", 2) qbtn("Speed Hack", M, "Speed", 3) qbtn("Fly", M, "Fly", 4) qbtn("Noclip", M, "Noclip", 5)
    local function hideQuick() quick.Visible = false end

    local idleAt, dimmed = tick(), false
    local function wake()
        idleAt = tick()
        if dimmed then dimmed = false tw(float, {BackgroundTransparency = 0}, 0.15) tw(fst, {Transparency = 0}, 0.15) end
    end
    task.spawn(function()
        while running do
            task.wait(0.5)
            local n = X.threatN or 0
            badge.Visible = n > 0 and G.Enabled
            badge.Text = n > 9 and "9+" or tostring(n)
            if not dimmed and tick() - idleAt > 3.5 and not quick.Visible then
                dimmed = true
                tw(float, {BackgroundTransparency = 0.5}, 0.4) tw(fst, {Transparency = 0.55}, 0.4)
            end
        end
    end)
    local function snap()
        local vp = Camera.ViewportSize
        local c = float.AbsolutePosition + float.AbsoluteSize / 2
        local tx = (c.X < vp.X / 2) and (FS / 2 + 6) or (vp.X - FS / 2 - 6)
        local ty = math.clamp(c.Y, FS / 2 + 6, vp.Y - FS / 2 - 6)
        float.Position = UDim2.fromOffset(c.X, c.Y)
        tw(float, {Position = UDim2.fromOffset(tx, ty)}, 0.28, Enum.EasingStyle.Quint)
    end
    local function showQuick()
        for _, f in ipairs(qrefresh) do f() end
        local vp = Camera.ViewportSize
        local c = float.AbsolutePosition + float.AbsoluteSize / 2
        local qx = math.clamp(c.X - 75, 6, vp.X - 156)
        local qy = (c.Y < vp.Y / 2) and (c.Y + FS / 2 + 8) or (c.Y - FS / 2 - 8 - 170)
        quick.Position = UDim2.fromOffset(qx, math.max(6, qy))
        quick.Visible = true
    end
    float.MouseEnter:Connect(function() wake() tw(float, {Size = UDim2.fromOffset(FS + 4, FS + 4)}, 0.12, Enum.EasingStyle.Back) end)
    float.MouseLeave:Connect(function() tw(float, {Size = UDim2.fromOffset(FS, FS)}, 0.12) end)
    float.InputBegan:Connect(function(i)
        if isPress(i) then
            wake() hideQuick()
            local start = i.Position
            local sp = float.AbsolutePosition + float.AbsoluteSize / 2
            local moved, long = false, false
            task.delay(0.45, function()
                if activeDrag and not moved and not long then long = true showQuick() end
            end)
            startDrag(function(p)
                local d = p - start
                if d.Magnitude > 8 then moved = true end
                if moved then
                    local vp = Camera.ViewportSize
                    float.Position = UDim2.fromOffset(math.clamp(sp.X + d.X, FS / 2, vp.X - FS / 2), math.clamp(sp.Y + d.Y, FS / 2, vp.Y - FS / 2))
                end
            end, function()
                if moved then snap() elseif not long then toggleMenu() end
                wake()
            end)
        end
    end)
    -- klik di luar quick menu = tutup
    conn(UIS.InputBegan, function(i)
        if quick.Visible and isPress(i) then
            local pos = i.Position
            local ap, as = quick.AbsolutePosition, quick.AbsoluteSize
            if pos.X < ap.X or pos.X > ap.X + as.X or pos.Y < ap.Y or pos.Y > ap.Y + as.Y then
                local fp, fs = float.AbsolutePosition, float.AbsoluteSize
                if not (pos.X >= fp.X and pos.X <= fp.X + fs.X and pos.Y >= fp.Y and pos.Y <= fp.Y + fs.Y) then hideQuick() end
            end
        end
    end)
    conn(UIS.InputBegan, function(i, gp) if not gp and i.KeyCode == Enum.KeyCode.RightShift then toggleMenu() end end)

    -- responsif: ikut ukuran layar
    local function refit()
        if not userSized then W, H = calcSize() layout(true) end
    end
    local function hookCam()
        Camera = Workspace.CurrentCamera
        if Camera then conn(Camera:GetPropertyChangedSignal("ViewportSize"), refit) end
    end
    hookCam()
    conn(Workspace:GetPropertyChangedSignal("CurrentCamera"), function() hookCam() refit() end)
    layout(false)
    --// state UI utk auto-save/auto-load: posisi window, posisi tombol mengambang, ukuran
    function X.getUI()
        local mp = X.lastWinPos or main.Position
        local fp = float.AbsolutePosition + float.AbsoluteSize / 2
        return {wx = mp.X.Offset, wy = mp.Y.Offset, fx = fp.X, fy = fp.Y, W = W, H = H, us = userSized}
    end
    function X.setUI(u)
        if type(u) ~= "table" then return end
        local vp = Camera.ViewportSize
        if u.wx and u.wy then
            X.lastWinPos = UDim2.new(0.5, math.clamp(u.wx, -vp.X / 2 + 70, vp.X / 2 - 70), 0.5, math.clamp(u.wy, -vp.Y / 2 + 20, vp.Y / 2 - 40))
            main.Position = X.lastWinPos
        end
        if u.fx and u.fy then
            float.Position = UDim2.fromOffset(math.clamp(u.fx, FS / 2, vp.X - FS / 2), math.clamp(u.fy, FS / 2, vp.Y - FS / 2))
            pcall(snap)
        end
        if u.us and u.W and u.H then userSized = true W, H = math.clamp(u.W, 360, 760), math.clamp(u.H, 240, 520) layout(false) end
    end
    task.defer(function() setOpen(true) end)

    ----------------------------------------------------------------- TABS
    function Win.Select(name)
        local nt = Win.tabs[name]
        if not nt then return end
        for n, t in pairs(Win.tabs) do
            local on = n == name
            t.on = on
            if on then
                t.page.Visible = true
                t.page.Position = UDim2.fromOffset(5, 18)
                tw(t.page, {Position = UDim2.fromOffset(5, 5)}, 0.22, Enum.EasingStyle.Quint)
            else
                t.page.Visible = false
            end
            tw(t.btn, {BackgroundTransparency = on and 0.82 or 1}, 0.15)
            t.label.TextColor3 = on and C.Text or C.Dim
            t.icon.ImageColor3 = on and C.Accent or C.Dim
            t.fb.TextColor3 = on and C.Accent or C.Dim
            t.bar.Visible = on
        end
        Win.current = name
    end

    function Win.RemoveGroup(group)
        for n, t in pairs(Win.tabs) do
            if t.group == group then t.btn:Destroy() t.page:Destroy() Win.tabs[n] = nil end
        end
    end

    function Win.AddTab(name, iconKey, order, group)
        local btn = make("TextButton", {Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.Accent, BackgroundTransparency = 1,
            Text = "", AutoButtonColor = false, LayoutOrder = order or 50}, tabList)
        corner(btn, 7)
        local icon = make("ImageLabel", {Size = UDim2.fromOffset(16, 16), Position = UDim2.new(0, 9, 0.5, -8), BackgroundTransparency = 1, Visible = false}, btn)
        local fb = make("TextLabel", {Size = UDim2.fromOffset(16, 16), Position = UDim2.new(0, 9, 0.5, -8), BackgroundTransparency = 1,
            Text = name:sub(1, 1):upper(), Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.Dim}, btn)
        X.applyIcon(icon, fb, iconKey)
        local label = make("TextLabel", {Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(34, 0), BackgroundTransparency = 1, Text = name,
            Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, Visible = not compact}, btn)
        local bar = make("Frame", {Size = UDim2.fromOffset(3, 16), Position = UDim2.new(0, -6, 0.5, -8), BackgroundColor3 = C.Accent, BorderSizePixel = 0, Visible = false}, btn)
        corner(bar, 2)
        reg(function(c) bar.BackgroundColor3 = c btn.BackgroundColor3 = c end)
        local page = make("ScrollingFrame", {Size = UDim2.new(1, -10, 1, -10), Position = UDim2.fromOffset(5, 5), BackgroundTransparency = 1,
            BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.Accent, CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false}, content)
        make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, page)
        make("UIPadding", {PaddingRight = UDim.new(0, 5), PaddingBottom = UDim.new(0, 22)}, page)
        local t = {btn = btn, page = page, bar = bar, label = label, icon = icon, fb = fb, on = false, group = group}
        Win.tabs[name] = t
        btn.MouseEnter:Connect(function() if not t.on then tw(btn, {BackgroundTransparency = 0.92}, 0.1) end end)
        btn.MouseLeave:Connect(function() if not t.on then tw(btn, {BackgroundTransparency = 1}, 0.1) end end)
        btn.MouseButton1Click:Connect(function() Win.Select(name) end)

        ------------------------------------------------------------- components
        local T = {page = page}
        local n = 0
        local function nextOrder() n = n + 1 return n end
        local curSec
        local function track(i)
            if curSec then table.insert(curSec.items, i) i.Visible = curSec.open end
            return i
        end
        local function row(h)
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, h or 30), BackgroundColor3 = C.Item, BorderSizePixel = 0, LayoutOrder = nextOrder()}, page)
            corner(r, 7)
            return track(r)
        end
        local function lbl(parent, text, size, pos)
            return make("TextLabel", {Size = size or UDim2.new(1, -60, 1, 0), Position = pos or UDim2.fromOffset(10, 0), BackgroundTransparency = 1,
                Text = text, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd}, parent)
        end
        local function hover(r, hit)
            hit.MouseEnter:Connect(function() tw(r, {BackgroundColor3 = C.Item2:Lerp(C.Item, 0.45)}, 0.1) end)
            hit.MouseLeave:Connect(function() tw(r, {BackgroundColor3 = C.Item}, 0.12) end)
        end

        function T:Section(text, collapsed)
            local sec = {items = {}, open = not collapsed}
            curSec = sec
            local r = make("TextButton", {Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, LayoutOrder = nextOrder()}, page)
            local tl = make("TextLabel", {Size = UDim2.new(1, -20, 1, 0), BackgroundTransparency = 1, Text = string.upper(text), Font = Enum.Font.GothamBold,
                TextSize = 11, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Left}, r)
            local arrow = make("TextLabel", {Size = UDim2.fromOffset(18, 22), Position = UDim2.new(1, -18, 0, 0), BackgroundTransparency = 1, Text = collapsed and "+" or "-",
                Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.Dim}, r)
            local ln = make("Frame", {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -2), BackgroundColor3 = C.Accent, BackgroundTransparency = 0.7, BorderSizePixel = 0}, r)
            reg(function(c) tl.TextColor3 = c ln.BackgroundColor3 = c end)
            r.MouseButton1Click:Connect(function()
                sec.open = not sec.open
                arrow.Text = sec.open and "-" or "+"
                for _, i in ipairs(sec.items) do if i.Parent then i.Visible = sec.open end end
            end)
        end

        function T:Toggle(text, tbl, key, cb)
            local r = row()
            lbl(r, text)
            local track = make("Frame", {Size = UDim2.fromOffset(36, 18), Position = UDim2.new(1, -46, 0.5, -9), BorderSizePixel = 0,
                BackgroundColor3 = tbl[key] and C.Accent or C.Item2}, r)
            corner(track, 9)
            local knob = make("Frame", {Size = UDim2.fromOffset(14, 14), Position = tbl[key] and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2),
                BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, track)
            corner(knob, 7)
            reg(function(c) if tbl[key] then track.BackgroundColor3 = c end end)
            local hit = make("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 3}, r)
            hover(r, hit)
            local function visual()
                tw(track, {BackgroundColor3 = tbl[key] and C.Accent or C.Item2}, 0.18)
                tw(knob, {Position = tbl[key] and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)}, 0.22, Enum.EasingStyle.Back)
            end
            hit.MouseButton1Down:Connect(function() tw(knob, {Size = UDim2.fromOffset(18, 14)}, 0.08) end)
            hit.MouseButton1Up:Connect(function() tw(knob, {Size = UDim2.fromOffset(14, 14)}, 0.1) end)
            hit.MouseButton1Click:Connect(function()
                tbl[key] = not tbl[key]
                visual()
                if cb then cb(tbl[key]) end
            end)
        end

        function T:Slider(text, tbl, key, min, max, step, cb)
            step = step or 1
            local function fmt(v) return step < 0.1 and string.format("%.2f", v) or (step < 1 and string.format("%.1f", v) or tostring(math.floor(v + 0.5))) end
            local r = row(42)
            lbl(r, text, UDim2.new(1, -74, 0, 18), UDim2.fromOffset(10, 3))
            local val = make("TextLabel", {Size = UDim2.fromOffset(60, 18), Position = UDim2.new(1, -68, 0, 3), BackgroundTransparency = 1,
                Text = fmt(tbl[key]), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Right}, r)
            local bar = make("Frame", {Size = UDim2.new(1, -20, 0, 6), Position = UDim2.new(0, 10, 0, 29), BackgroundColor3 = C.Item2, BorderSizePixel = 0}, r)
            corner(bar, 3)
            local fill = make("Frame", {Size = UDim2.new((tbl[key] - min) / (max - min), 0, 1, 0), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, bar)
            corner(fill, 3)
            local knob = make("Frame", {Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
                BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, fill)
            corner(knob, 6)
            reg(function(c) fill.BackgroundColor3 = c val.TextColor3 = c end)
            local function apply(v, fire)
                v = math.clamp(v, min, max)
                tbl[key] = v
                tw(fill, {Size = UDim2.new((v - min) / (max - min), 0, 1, 0)}, 0.06)
                val.Text = fmt(v)
                if fire and cb then cb(v) end
            end
            local function fromX(x)
                local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
                apply(math.floor((min + (max - min) * rel) / step + 0.5) * step, true)
            end
            r.InputBegan:Connect(function(i)
                if isPress(i) then
                    page.ScrollingEnabled = false
                    tw(knob, {Size = UDim2.fromOffset(16, 16)}, 0.1)
                    fromX(i.Position.X)
                    startDrag(function(p) fromX(p.X) end, function()
                        page.ScrollingEnabled = true
                        tw(knob, {Size = UDim2.fromOffset(12, 12)}, 0.1)
                    end)
                end
            end)
            return function(v) apply(v, false) end
        end

        function T:Segment(text, tbl, key, options, cb)
            local r = row(56)
            lbl(r, text, UDim2.new(1, -20, 0, 20), UDim2.fromOffset(10, 3))
            local holder = make("Frame", {Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 25), BackgroundColor3 = C.Item2, BorderSizePixel = 0}, r)
            corner(holder, 8)
            local n = #options
            local idx = table.find(options, tbl[key]) or 1
            local pill = make("Frame", {Size = UDim2.new(1 / n, -4, 1, -4), Position = UDim2.new((idx - 1) / n, 2, 0, 2), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, holder)
            corner(pill, 6)
            reg(function(c) pill.BackgroundColor3 = c end)
            local btns = {}
            local function paint(sel) for i, b in ipairs(btns) do b.TextColor3 = (i == sel) and Color3.new(1, 1, 1) or C.Dim end end
            for i, opt in ipairs(options) do
                local b = make("TextButton", {Size = UDim2.new(1 / n, 0, 1, 0), Position = UDim2.new((i - 1) / n, 0, 0, 0), BackgroundTransparency = 1,
                    Text = opt, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = C.Dim, AutoButtonColor = false, ZIndex = 2}, holder)
                btns[i] = b
                b.MouseButton1Click:Connect(function()
                    tbl[key] = opt
                    tw(pill, {Position = UDim2.new((i - 1) / n, 2, 0, 2)}, 0.22, Enum.EasingStyle.Back)
                    paint(i)
                    if cb then cb(opt) end
                end)
            end
            paint(idx)
        end

        function T:Cycle(text, tbl, key, options, cb)
            local r = row()
            lbl(r, text)
            local b = make("TextButton", {Size = UDim2.fromOffset(86, 21), Position = UDim2.new(1, -94, 0.5, -10), BackgroundColor3 = C.Item2,
                Text = tostring(tbl[key]), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = C.Text, AutoButtonColor = false}, r)
            corner(b, 5)
            b.MouseEnter:Connect(function() tw(b, {BackgroundColor3 = C.Item2:Lerp(C.Accent, 0.3)}, 0.1) end)
            b.MouseLeave:Connect(function() tw(b, {BackgroundColor3 = C.Item2}, 0.1) end)
            b.MouseButton1Click:Connect(function()
                local idx = table.find(options, tbl[key]) or 0
                tbl[key] = options[idx % #options + 1]
                b.Text = tostring(tbl[key])
                if cb then cb(tbl[key]) end
            end)
        end

        function T:Input(text, tbl, key, cb)
            local r = row()
            lbl(r, text, UDim2.new(0.4, 0, 1, 0))
            local box = make("TextBox", {Size = UDim2.new(0.6, -16, 0, 21), Position = UDim2.new(0.4, 6, 0.5, -10), BackgroundColor3 = C.Item2,
                Text = tostring(tbl[key]), PlaceholderText = "...", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.Text,
                ClearTextOnFocus = false, BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd}, r)
            corner(box, 5)
            local st = make("UIStroke", {Color = C.Accent, Thickness = 1, Transparency = 1}, box)
            box.Focused:Connect(function() tw(st, {Transparency = 0}, 0.12) end)
            box.FocusLost:Connect(function()
                tw(st, {Transparency = 1}, 0.12)
                tbl[key] = box.Text
                if cb then cb(box.Text) end
            end)
        end

        local PALETTE = {Color3.fromRGB(255, 70, 70), Color3.fromRGB(80, 255, 120), Color3.fromRGB(80, 170, 255),
            Color3.fromRGB(255, 220, 60), Color3.fromRGB(200, 90, 255), Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 150, 40)}
        function T:Colors(text, tbl, key)
            local r = row()
            lbl(r, text, UDim2.fromOffset(50, 30))
            local sw = {}
            local function refresh() for c, s in pairs(sw) do tw(s, {Thickness = (tbl[key] == c) and 2 or 0}, 0.1) end end
            for i, c in ipairs(PALETTE) do
                local b = make("TextButton", {Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, 62 + (i - 1) * 24, 0.5, -9),
                    BackgroundColor3 = c, Text = "", AutoButtonColor = false, BorderSizePixel = 0}, r)
                corner(b, 9)
                sw[c] = make("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 0}, b)
                b.MouseEnter:Connect(function() tw(b, {Size = UDim2.fromOffset(21, 21), Position = UDim2.new(0, 60.5 + (i - 1) * 24, 0.5, -10.5)}, 0.08) end)
                b.MouseLeave:Connect(function() tw(b, {Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, 62 + (i - 1) * 24, 0.5, -9)}, 0.08) end)
                b.MouseButton1Click:Connect(function() tbl[key] = c refresh() end)
            end
            refresh()
        end

        function T:Button(text, cb, kind)
            local primary = kind == "primary"
            local b = make("TextButton", {Size = UDim2.new(1, 0, 0, primary and 32 or 28), BackgroundColor3 = primary and C.Accent or C.Item, Text = text, Font = Enum.Font.GothamBold,
                TextSize = 12, TextColor3 = primary and Color3.new(1, 1, 1) or C.Text, AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = nextOrder(), ClipsDescendants = true}, page)
            corner(b, 7)
            track(b)
            if primary then
                reg(function(c) b.BackgroundColor3 = c end)
            else
                local stripe = make("Frame", {Size = UDim2.fromOffset(3, 14), Position = UDim2.new(0, 6, 0.5, -7), BackgroundColor3 = C.Accent, BorderSizePixel = 0}, b)
                corner(stripe, 2)
                reg(function(c) stripe.BackgroundColor3 = c end)
            end
            b.InputBegan:Connect(function(i)
                if isPress(i) then
                    local rp = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((i.Position.X - b.AbsolutePosition.X) / mscale.Scale, 15),
                        Size = UDim2.fromOffset(0, 0), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.7, BorderSizePixel = 0}, b)
                    corner(rp, 100)
                    tw(rp, {Size = UDim2.fromOffset(140, 140), BackgroundTransparency = 1}, 0.4)
                    task.delay(0.42, function() rp:Destroy() end)
                end
            end)
            b.MouseEnter:Connect(function() if primary then tw(b, {BackgroundTransparency = 0.18}, 0.1) else tw(b, {BackgroundColor3 = C.Item2}, 0.1) end end)
            b.MouseLeave:Connect(function() if primary then tw(b, {BackgroundTransparency = 0}, 0.1) else tw(b, {BackgroundColor3 = C.Item}, 0.12) end end)
            b.MouseButton1Down:Connect(function() tw(b, {BackgroundTransparency = 0.45}, 0.05) end)
            b.MouseButton1Click:Connect(function()
                tw(b, {BackgroundTransparency = 0}, 0.15)
                cb()
            end)
            return b
        end

        function T:Info(text)
            local r = row()
            lbl(r, text, UDim2.new(0.4, 0, 1, 0))
            return make("TextLabel", {Size = UDim2.new(0.6, -10, 1, 0), Position = UDim2.new(0.4, 0, 0, 0), BackgroundTransparency = 1,
                Text = "-", Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = C.Accent, TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd}, r)
        end

        function T:Note(text, h)
            local r = row(h or 40)
            make("TextLabel", {Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1, TextWrapped = true,
                Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left}, r)
        end

        function T:List(h)
            local f = make("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nextOrder()}, page)
            make("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, f)
            return track(f)
        end

        function T:Raw(h)
            return row(h)
        end

        function T:Lbl(parent, text, size, pos) return lbl(parent, text, size, pos) end
        function T:Small(parent, text, x, cb)
            local b = make("TextButton", {Size = UDim2.fromOffset(34, 20), Position = UDim2.new(1, x, 0.5, -10), BackgroundColor3 = C.Item2,
                Text = text, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = C.Text, AutoButtonColor = false, BorderSizePixel = 0}, parent)
            corner(b, 5)
            b.MouseEnter:Connect(function() tw(b, {BackgroundColor3 = C.Accent}, 0.1) end)
            b.MouseLeave:Connect(function() tw(b, {BackgroundColor3 = C.Item2}, 0.1) end)
            b.MouseButton1Click:Connect(cb)
        end
        return T
    end
end

--// ================= ESP CORE =================
local R15 = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}
local R6 = {{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}
local EDGES = {}
for i = 0, 7 do
    if i % 2 == 0 then table.insert(EDGES, {i + 1, i + 2}) end
    if math.floor(i / 2) % 2 == 0 then table.insert(EDGES, {i + 1, i + 3}) end
    if i < 4 then table.insert(EDGES, {i + 1, i + 5}) end
end
X.EDGE_ALPHA = {}
for i, e in ipairs(EDGES) do
    local ya, yb = math.floor((e[1] - 1) / 2) % 2, math.floor((e[2] - 1) / 2) % 2
    X.EDGE_ALPHA[i] = (ya == 0 and yb == 0) and 1 or ((ya == 1 and yb == 1) and 0.7 or 0.85) -- alas paling tegas, atap lebih tipis
end
local CHAR_SIZE = Vector3.new(4, 5.6, 2)
local PEnts, Ents = {}, {}

local function newObj()
    local d = {shown = false, skelOn = false, Edges = {}, Skel = {}}
    for i = 1, 12 do d.Edges[i] = draw("Line", {Visible = false}) end
    for i = 1, 14 do d.Skel[i] = draw("Line", {Visible = false}) end
    d.Box = draw("Square", {Filled = false, Visible = false})
    d.Fill = draw("Square", {Filled = true, Transparency = 0.25, Visible = false})
    d.Name = draw("Text", {Center = true, Outline = true, Visible = false})
    d.Info = draw("Text", {Center = true, Outline = true, Visible = false})
    d.Tool = draw("Text", {Center = true, Outline = true, Visible = false})
    d.HpText = draw("Text", {Outline = true, Visible = false})
    d.HpBg = draw("Line", {Thickness = 4, Color = Color3.new(0, 0, 0), Visible = false})
    d.Hp = draw("Line", {Thickness = 2, Visible = false})
    d.Tracer = draw("Line", {Visible = false})
    d.Head = draw("Circle", {NumSides = 20, Filled = false, Visible = false})
    d.Cham = make("Highlight", {FillTransparency = 0.5, OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Enabled = false}, ChamFolder)
    return d
end
local function hide(d)
    if not d.shown then return end
    d.shown, d.arrowOnly = false, false
    for _, l in ipairs(d.Edges) do l.Visible = false end
    for _, l in ipairs(d.Skel) do l.Visible = false end
    d.skelOn = false
    d.Box.Visible = false d.Fill.Visible = false d.Name.Visible = false d.Info.Visible = false
    d.Tool.Visible = false d.HpBg.Visible = false d.Hp.Visible = false d.HpText.Visible = false
    d.Tracer.Visible = false d.Head.Visible = false d.Cham.Enabled = false
    local x = d.ext
    if x then
        for _, l in ipairs(x.Corner) do l.Visible = false end
        for _, l in ipairs(x.Lines) do l.Visible = false end
        x.BoxOut.Visible = false x.CardBg.Visible = false x.CardBar.Visible = false
        x.CardBorder.Visible = false x.NameBg.Visible = false x.InfoBg.Visible = false x.ToolBg.Visible = false
        x.Look.Visible = false x.ArrowTxt.Visible = false
        if x.Arrow then x.Arrow.Visible = false end
    end
end
function X.killDraw(o)
    if type(o) == "table" then for _, v in pairs(o) do X.killDraw(v) end
    else pcall(function() o:Remove() end) end
end
local function destroyObj(d)
    for k, v in pairs(d) do
        if k == "Cham" then v:Destroy()
        elseif type(v) == "table" or type(v) == "userdata" then X.killDraw(v) end
    end
end
--// objek tambahan (card, corner box, arrow, dll) dibuat malas: baru dibuat pas entity pertama kali kelihatan
function X.ensureExt(d)
    if d.ext then return d.ext end
    local x = {Corner = {}, Lines = {}}
    for i = 1, 8 do x.Corner[i] = draw("Line", {Visible = false}) end
    x.BoxOut = draw("Square", {Filled = false, Color = Color3.new(0, 0, 0), Visible = false})
    x.CardBg = draw("Square", {Filled = true, Color = Color3.fromRGB(12, 12, 18), Transparency = 0.62, Visible = false})
    x.CardBar = draw("Square", {Filled = true, Visible = false})
    x.CardBorder = draw("Square", {Filled = false, Thickness = 1, Visible = false})
    x.NameBg = draw("Square", {Filled = true, Color = Color3.fromRGB(10, 10, 16), Transparency = 0.4, Visible = false})
    x.InfoBg = draw("Square", {Filled = true, Color = Color3.fromRGB(10, 10, 16), Transparency = 0.4, Visible = false})
    x.ToolBg = draw("Square", {Filled = true, Color = Color3.fromRGB(10, 10, 16), Transparency = 0.4, Visible = false})
    for i = 1, 7 do x.Lines[i] = draw("Text", {Center = true, Outline = true, Visible = false}) end
    x.Look = draw("Line", {Visible = false})
    pcall(function() x.Arrow = draw("Triangle", {Filled = true, Visible = false}) end)
    x.ArrowTxt = draw("Text", {Center = true, Outline = true, Visible = false})
    pcall(function()
        x.BoxOut.ZIndex = 1 x.CardBg.ZIndex = 2 x.CardBar.ZIndex = 3 x.CardBorder.ZIndex = 3
        x.NameBg.ZIndex = 2 x.InfoBg.ZIndex = 2 x.ToolBg.ZIndex = 2
        d.Name.ZIndex = 4 d.Info.ZIndex = 4 d.Tool.ZIndex = 4
        for _, t in ipairs(x.Lines) do t.ZIndex = 4 end
    end)
    d.ext = x
    return x
end
local function project(cf, size)
    local pts = {}
    local x1, y1, x2, y2 = math.huge, math.huge, -math.huge, -math.huge
    local any = false
    for i = 0, 7 do
        local off = Vector3.new(((i % 2 == 0) and -1 or 1) * size.X / 2, ((math.floor(i / 2) % 2 == 0) and -1 or 1) * size.Y / 2, ((i < 4) and -1 or 1) * size.Z / 2)
        local p = Camera:WorldToViewportPoint(cf:PointToWorldSpace(off))
        if p.Z > 0 then
            any = true
            pts[i + 1] = Vector2.new(p.X, p.Y)
            if p.X < x1 then x1 = p.X end
            if p.X > x2 then x2 = p.X end
            if p.Y < y1 then y1 = p.Y end
            if p.Y > y2 then y2 = p.Y end
        end
    end
    if not any then return nil end
    return pts, x1, y1, x2, y2
end

--// panah di tepi layar buat ancaman yang ada di luar layar
function X.drawArrow(d, pos, col, dist, pulse)
    local x = X.ensureExt(d)
    if not x.Arrow then return end
    local vp = Camera.ViewportSize
    local ctr = vp / 2
    local rel = Camera.CFrame:PointToObjectSpace(pos)
    local dir = Vector2.new(rel.X, rel.Z)
    dir = dir.Magnitude > 1e-3 and dir.Unit or Vector2.new(0, 1)
    local rad = math.min(vp.X, vp.Y) * 0.5 - 85
    local pt = ctr + dir * rad
    local perp = Vector2.new(-dir.Y, dir.X)
    x.Arrow.PointA = pt + dir * 17 x.Arrow.PointB = pt - dir * 8 + perp * 11 x.Arrow.PointC = pt - dir * 8 - perp * 11
    x.Arrow.Color = col:Lerp(Color3.new(1, 1, 1), pulse * 0.5) x.Arrow.Transparency = 0.7 + 0.3 * pulse x.Arrow.Visible = true
    x.ArrowTxt.Text = "[" .. math.floor(dist) .. "m]" x.ArrowTxt.Size = G.TextSize - 2
    x.ArrowTxt.Color = Color3.new(1, 1, 1) x.ArrowTxt.Position = pt - dir * 26 - Vector2.new(0, 6) x.ArrowTxt.Visible = true
end

--// render utama. ex (opsional): {name, sub, subCol, lines = {{teks, warna}}, weapon, weaponCol, threat 0-2, arrow, cham, head, look, speedText, vis}
local function render(d, cfg, model, cf, size, hum, col, dist, nameText, isChar, ex)
    ex = ex or {}
    local now = tick()
    local pulse = (cfg.Pulse ~= false and (ex.threat or 0) > 0) and (0.5 + 0.5 * math.sin(now * ((ex.threat or 0) >= 2 and 14 or 7))) or 0
    local pts, x1, y1, x2, y2 = project(cf, size)
    local vp = Camera.ViewportSize
    local off = (not pts) or x2 < 0 or x1 > vp.X or y2 < 0 or y1 > vp.Y
    if off then
        local wantArrow = cfg.Arrow ~= false and ex.arrow and dist <= G.ArrowRange
        if d.shown and not d.arrowOnly then hide(d) end -- badan disembunyikan; panah ditampilkan terpisah
        if wantArrow then
            X.drawArrow(d, cf.Position, ex.cham or col, dist, pulse)
            d.shown, d.arrowOnly = true, true
        else
            if d.shown then hide(d) end
            d.arrowOnly = false
        end
        return
    end
    d.shown, d.arrowOnly = true, false
    local x = X.ensureExt(d)
    if x.Arrow then x.Arrow.Visible = false end
    x.ArrowTxt.Visible = false
    local th, ts = G.Thickness + (dist < 45 and 1 or 0), G.TextSize
    local w, h = x2 - x1, y2 - y1
    local cx = (x1 + x2) / 2
    local bcol = col:Lerp(Color3.new(1, 1, 1), pulse * 0.55)

    for i, e in ipairs(EDGES) do
        local l = d.Edges[i]
        local a, b = pts[e[1]], pts[e[2]]
        local vis = cfg.Box3D and a ~= nil and b ~= nil
        l.Visible = vis
        if vis then l.From = a l.To = b l.Color = bcol l.Thickness = th l.Transparency = X.EDGE_ALPHA[i] end
    end
    -- 2D box (dgn outline hitam) atau corner box
    local combo = cfg.BoxCombo and cfg.Box2D
    local cornerOn = cfg.Corner and (combo or not cfg.Box2D)
    d.Box.Visible = cfg.Box2D
    x.BoxOut.Visible = cfg.Box2D and cfg.Outline ~= false
    if cfg.Box2D then
        -- gaya Box: kotak tipis redup + sudut tebal terang + outline hitam, isi sangat transparan
        d.Box.Position = Vector2.new(x1, y1) d.Box.Size = Vector2.new(w, h) d.Box.Color = bcol
        d.Box.Thickness = combo and 1 or th d.Box.Transparency = combo and 0.55 or 1
        x.BoxOut.Position = Vector2.new(x1, y1) x.BoxOut.Size = Vector2.new(w, h) x.BoxOut.Thickness = (combo and 1 or th) + 2
    end
    local cl = math.clamp(math.min(w, h) * 0.28, 4, 32)
    local cs = {
        {x1, y1, x1 + cl, y1}, {x1, y1, x1, y1 + cl}, {x2, y1, x2 - cl, y1}, {x2, y1, x2, y1 + cl},
        {x1, y2, x1 + cl, y2}, {x1, y2, x1, y2 - cl}, {x2, y2, x2 - cl, y2}, {x2, y2, x2, y2 - cl},
    }
    for i, l in ipairs(x.Corner) do
        l.Visible = cornerOn
        if cornerOn then l.From = Vector2.new(cs[i][1], cs[i][2]) l.To = Vector2.new(cs[i][3], cs[i][4]) l.Color = bcol l.Thickness = th + 0.5 end
    end
    d.Fill.Visible = cfg.Fill or (pulse > 0 and (ex.threat or 0) >= 2)
    if d.Fill.Visible then d.Fill.Position = Vector2.new(x1, y1) d.Fill.Size = Vector2.new(w, h) d.Fill.Color = col d.Fill.Transparency = cfg.Fill and (cfg.FillAlpha or 0.25) or (0.08 + 0.22 * pulse) end

    -- kartu nama: panel gelap + aksen warna + baris-baris badge
    local flush = cfg.BoxCombo and cfg.Box2D
    local useCard = cfg.Name and ex.name and (cfg.Card or flush)
    d.Name.Visible = cfg.Name and not useCard
    for _, t in ipairs(x.Lines) do t.Visible = false end
    x.CardBg.Visible = false x.CardBar.Visible = false
    x.CardBorder.Visible = false x.NameBg.Visible = false x.InfoBg.Visible = false x.ToolBg.Visible = false
    if useCard then
        local rows = {{ex.name, Color3.new(1, 1, 1), ts + 1}}
        if ex.sub then rows[#rows + 1] = {ex.sub, ex.subCol or Color3.fromRGB(190, 190, 200), ts - 2} end
        local maxLn = dist > 140 and 1 or (dist > 70 and 3 or 4)
        if flush then maxLn = math.min(maxLn, 1) end
        for li, ln in ipairs(ex.lines or {}) do
            if li > maxLn then break end
            rows[#rows + 1] = {ln[1], ln[2], ts - 1}
        end
        local nrows = math.min(#rows, #x.Lines)
        local maxW, total = 0, 4
        for i = 1, nrows do
            local r, t = rows[i], x.Lines[i]
            t.Text = r[1] t.Size = r[3] t.Color = r[2]
            local okb, bw = pcall(function() return t.TextBounds.X end)
            r.w = (okb and bw and bw > 0) and bw or (#r[1] * r[3] * 0.52)
            if r.w > maxW then maxW = r.w end
            total = total + r[3] + 1
        end
        local cw = flush and math.max(w, maxW + 14) or (maxW + 14)
        local top = flush and math.max(2, y1 - total - 1) or math.max(2, y1 - 4 - total)
        x.CardBg.Position = Vector2.new(cx - cw / 2, top) x.CardBg.Size = Vector2.new(cw, total) x.CardBg.Transparency = 0.3 x.CardBg.Visible = true
        x.CardBorder.Position = Vector2.new(cx - cw / 2, top) x.CardBorder.Size = Vector2.new(cw, total) x.CardBorder.Color = bcol x.CardBorder.Transparency = 0.55 x.CardBorder.Visible = true
        x.CardBar.Position = Vector2.new(cx - cw / 2, top) x.CardBar.Size = Vector2.new(3, total) x.CardBar.Color = bcol x.CardBar.Visible = true
        local yy = top + 2
        for i = 1, nrows do
            local t = x.Lines[i]
            t.Position = Vector2.new(cx + 1, yy) t.Visible = true
            yy = yy + rows[i][3] + 1
        end
    elseif cfg.Name then
        d.Name.Text = nameText d.Name.Size = ts d.Name.Color = Color3.new(1, 1, 1) d.Name.Position = Vector2.new(cx, y1 - ts - 5)
        local okn, nw = pcall(function() return d.Name.TextBounds.X end)
        nw = (okn and nw and nw > 0) and nw or (#nameText * ts * 0.52)
        x.NameBg.Position = Vector2.new(cx - nw / 2 - 4, y1 - ts - 6) x.NameBg.Size = Vector2.new(nw + 8, ts + 3) x.NameBg.Visible = true
    end

    -- baris bawah: jarak + kecepatan, lalu senjata
    local below = y2 + 3
    local function pill(bg, obj, text, size, color)
        obj.Text = text obj.Size = size obj.Color = color
        local okb, bw = pcall(function() return obj.TextBounds.X end)
        local pw = (okb and bw and bw > 0) and bw or (#text * size * 0.52)
        bg.Position = Vector2.new(cx - pw / 2 - 4, below - 1) bg.Size = Vector2.new(pw + 8, size + 3) bg.Visible = true
        obj.Position = Vector2.new(cx, below)
        below = below + size + 4
    end
    d.Info.Visible = cfg.Distance
    if cfg.Distance then
        local txt = math.floor(dist) .. "m"
        if cfg.Speed ~= false and ex.speedText then txt = txt .. "  |  " .. ex.speedText end
        pill(x.InfoBg, d.Info, txt, ts - 1, Color3.fromRGB(215, 215, 225))
    end
    local wt = ex.weapon
    if not wt and cfg.Tool and isChar then
        local t = model:FindFirstChildOfClass("Tool")
        wt = t and t.Name
    end
    local showTool = cfg.Tool and wt and true or false
    d.Tool.Visible = showTool
    if showTool then
        pill(x.ToolBg, d.Tool, wt, ts - 1, ex.weaponCol or Color3.fromRGB(255, 220, 120))
    end

    local showHp = cfg.Health and hum
    d.HpBg.Visible = showHp and true or false
    d.Hp.Visible = showHp and true or false
    d.HpText.Visible = (showHp and cfg.HealthText) and true or false
    if showHp then
        local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
        local bx = x1 - 6
        d.HpBg.From = Vector2.new(bx, y2 + 1) d.HpBg.To = Vector2.new(bx, y1 - 1)
        d.Hp.From = Vector2.new(bx, y2) d.Hp.To = Vector2.new(bx, y2 - h * pct)
        d.Hp.Color = Color3.fromRGB(255, 40, 40):Lerp(Color3.fromRGB(60, 255, 110), pct)
        if cfg.HealthText then
            d.HpText.Text = tostring(math.floor(hum.Health)) d.HpText.Size = ts - 3
            d.HpText.Color = Color3.new(1, 1, 1) d.HpText.Position = Vector2.new(bx - 22, y1 + h * (1 - pct) - 4)
        end
    end
    d.Tracer.Visible = cfg.Tracer
    if cfg.Tracer then
        local o = G.TracerOrigin == "Top" and Vector2.new(vp.X / 2, 0) or G.TracerOrigin == "Center" and Vector2.new(vp.X / 2, vp.Y / 2) or Vector2.new(vp.X / 2, vp.Y)
        d.Tracer.From = o d.Tracer.To = Vector2.new(cx, y2) d.Tracer.Color = col d.Tracer.Thickness = th
    end
    local head = ex.head or (isChar and model:FindFirstChild("Head"))
    d.Head.Visible = false
    if head and cfg.HeadDot and isChar then
        local hp, vis = Camera:WorldToViewportPoint(head.Position)
        if vis then d.Head.Visible = true d.Head.Position = Vector2.new(hp.X, hp.Y) d.Head.Radius = math.max(2, h / 12) d.Head.Color = col d.Head.Thickness = th end
    end
    -- garis arah pandang
    x.Look.Visible = false
    if head and cfg.Look and ex.look and dist < 220 then
        local a, va = Camera:WorldToViewportPoint(head.Position)
        local b, vb = Camera:WorldToViewportPoint(head.Position + head.CFrame.LookVector * 7)
        if va and vb then x.Look.From = Vector2.new(a.X, a.Y) x.Look.To = Vector2.new(b.X, b.Y) x.Look.Color = bcol x.Look.Thickness = 1.5 x.Look.Visible = true end
    end
    if cfg.Skeleton and isChar then
        d.skelOn = true
        local bones = model:FindFirstChild("UpperTorso") and R15 or R6
        for i, line in ipairs(d.Skel) do
            local show = false
            local pr = bones[i]
            if pr then
                local a, b = model:FindFirstChild(pr[1]), model:FindFirstChild(pr[2])
                if a and b then
                    local pa, va = Camera:WorldToViewportPoint(a.Position)
                    local pb, vb = Camera:WorldToViewportPoint(b.Position)
                    if va and vb then line.From = Vector2.new(pa.X, pa.Y) line.To = Vector2.new(pb.X, pb.Y) line.Color = bcol line.Thickness = 1 show = true end
                end
            end
            line.Visible = show
        end
    elseif d.skelOn then
        for _, l in ipairs(d.Skel) do l.Visible = false end
        d.skelOn = false
    end
    local chamCol = ex.cham or (cfg.Chams and col) or nil
    d.Cham.Enabled = chamCol ~= nil
    if chamCol then
        d.Cham.Adornee = model d.Cham.FillColor = chamCol d.Cham.OutlineColor = Color3.new(1, 1, 1)
        d.Cham.FillTransparency = ex.cham and (0.55 - 0.3 * pulse) or 0.5
    end
end

--// ENTITY MANAGEMENT
local function addPlayer(p) if p ~= LP and not PEnts[p] then PEnts[p] = newObj() end end
local function removePlayer(p) if PEnts[p] then destroyObj(PEnts[p]) PEnts[p] = nil end end
local function removeEnt(m) if Ents[m] then destroyObj(Ents[m].d) Ents[m] = nil end end
local Rejected = setmetatable({}, {__mode = "k"})
local scanning = false
local npcKw = parseKw(G.NpcKeywords)

--// ===== DATA DARI SCAN MAP (PlaceId 99890824883215, Patrol Sim) =====
--// Semua nama di bawah ini diambil dari database scan, bukan tebakan:
--//  * NPC = Model "Townsperson" (AnimationController + MeshPart Body/Legs/Head + Bone). TIDAK ADA Humanoid.
--//    Lokasi: Workspace.CivilianCrowd, Workspace.Scenes.staff_* / lot_*, Workspace.ArmoryClerk
--//  * Mobil = Model dgn child DriveSeat (Seat) + Wheels (Model) + Chassis (Part)
--//    Traffic sipil: Workspace.CivilianCars.CivCar | Mobil polisi: "Interceptor Sedan", "Explorer PIU (2016)" (punya DashCamUnit)
--//    Plat nomor: Body.Plate.Face.Frame.Number (+State) atau Body.LicensePlate.PlateGui.Left/Right
--//  * State NPC dibaca dari animasi yg lagi jalan (nama = ReplicatedStorage.Civilians.SceneAnims)
-- (X dideklarasi di atas, dekat tabel G/M)
X.NPC_GROUP = {CivilianCrowd = "Civilian", ArmoryClerk = "Armory Clerk", Scenes = "Scene", K9Units = "K9 Unit"}
X.ANIMAL_AREA = {ParkLife = true, WildlifeGulls = true, RiverLife = true, Wildlife = true, Animals = true}
X.POLICE_CARS = {["Interceptor Sedan"] = true, ["Explorer PIU (2016)"] = true,
    ["Charger PPV"] = true, ["Tahoe PPV (2015)"] = true, ["Caprice PPV"] = true, ["Charger15FHP"] = true}
--// Update FHP / K9 (scan 2026-12-06): mobil FHP = nama mengandung "FHP"; K9 = Workspace.K9Units (dog rig ber-AnimationController)
function X.inK9(m)
    local p = m.Parent
    while p and p ~= Workspace do
        if p.Name == "K9Units" then return true end
        p = p.Parent
    end
    return false
end

function X.isTownsperson(m)
    if m == nil or not m:IsA("Model") or m:FindFirstChildOfClass("AnimationController") == nil then return false end
    if m:FindFirstChild("Body") ~= nil and m:FindFirstChild("Head") ~= nil then return true end
    return X.inK9(m) -- anjing K9 (Workspace.K9Units)
end
function X.inAnimalArea(o)
    local p = o.Parent
    while p and p ~= Workspace do
        if X.ANIMAL_AREA[p.Name] then return true end
        p = p.Parent
    end
    return false
end
function X.npcGroup(m)
    if X.NPC_GROUP[m.Name] then return X.NPC_GROUP[m.Name] end
    local p = m.Parent
    while p and p ~= Workspace do
        if p.Name:find("^staff_") then return "Staff" end
        if p.Name:find("^lot_") then return "Lot" end
        if X.NPC_GROUP[p.Name] then return X.NPC_GROUP[p.Name] end
        p = p.Parent
    end
    return "NPC"
end

--// Nama animasi (SceneAnims) -> status. Dicek dgn Animator:GetPlayingAnimationTracks()
X.ANIM = {}
do
    local function set(tag, list) for _, n in ipairs(list) do X.ANIM[n:lower()] = tag end end
    set("Cuffed", {"CuffOn", "CuffOnResist", "CuffedIdle", "CuffedNervous", "CuffedWalk"})
    set("Surrender", {"HandsUp", "KneelHandsHead", "ProneSurrender", "PatDown", "HelpKneel"})
    set("Fire", {"OneHandFire", "FirePistol", "BlindFire", "CoverPeekFire", "WalkFire"})
    set("Aim", {"AimPistol", "OneHandAim", "AimCover", "AimKnife", "KneelGrabGun"})
    set("Stab", {"StabKnife"})
    set("Fight", {"MX_Angry", "MX_Combo", "MX_Cross", "MX_Hook", "MX_Jab", "MX_Taunt", "MX_Taunt2", "MX_Idle", "ShoveOfficer", "TackleOfficer"})
    set("Down", {"DownStill", "DownRoll", "DownHoldLeg", "DownSitRub", "CrawlDragL", "CrawlDragR", "CrawlGrabL", "CrawlGrabR", "MX_Down"})
    set("Injured", {"InjuredRun", "InjuredRunL", "LimpWalk", "LimpWalkR"})
    set("Panic", {"PanicRun", "CrouchRun", "DiveClear", "DuckCover", "Cower"})
end
function X.animTag(n)
    n = n:lower()
    local t = X.ANIM[n]
    if t then return t end
    if n:find("^shot") then return "Shot" end      -- ShotTorso, ShotHead, ShotLeg, ShotArm, ShotJolt (kena tembak)
    if n:find("^hit") then return "Hit" end        -- HitHood, HitLaunch, HitKnock (ditabrak mobil)
    return nil
end
--// Aktivitas NPC (nama animasi SceneAnims -> teks singkat Indonesia)
X.ACT = {
    {"^walkcall", "Jalan sambil telepon"}, {"^walktext", "Jalan sambil chat"}, {"^walkbag", "Jalan bawa tas"}, {"^walksip", "Jalan sambil minum"},
    {"^walkfire", "Jalan sambil nembak"}, {"^walk", "Jalan"}, {"^dance", "Joget"}, {"^news", "Kru berita"}, {"^volley", "Main voli"},
    {"^chalk", "Gambar kapur"}, {"^roadflag", "Atur lalu lintas"}, {"^road", "Kerja perbaikan jalan"}, {"^petition", "Minta tanda tangan"},
    {"^busker", "Ngamen"}, {"^cafe", "Di kafe"}, {"^lunch", "Makan siang"}, {"^eat", "Makan"}, {"^icecream", "Makan es krim"},
    {"^tour", "Wisata / tur"}, {"^tourist", "Turis"}, {"^home_", "Kerja rumah"}, {"^can", "Minum kaleng"}, {"^sit", "Duduk"},
    {"^lean", "Bersandar"}, {"^ride", "Naik sepeda/skuter"}, {"^skate", "Main skate"}, {"^rollerblade", "Sepatu roda"}, {"^yoga", "Yoga"},
    {"^fish", "Mancing"}, {"^read", "Baca"}, {"^scroll", "Main HP"}, {"^sleep", "Tidur"}, {"^sunbathe", "Berjemur"}, {"^photo", "Foto"},
    {"^takephoto", "Foto"}, {"^film", "Merekam"}, {"^vend", "Jualan"}, {"^watersell", "Jual air"}, {"^beg", "Minta-minta"}, {"^lifeguard", "Penjaga pantai"},
    {"^bouncer", "Satpam"}, {"^valet", "Valet parkir"}, {"^fuel", "Isi bensin"}, {"^orderwait", "Antre pesan"}, {"^pushcart", "Dorong troli"},
    {"^carrybox", "Bawa kotak"}, {"^carry", "Bawa barang"}, {"^suitcase", "Bawa koper"}, {"^domino", "Main domino"}, {"^statue", "Patung hidup"},
    {"^pose", "Pose"}, {"^carscrub", "Cuci mobil"}, {"^mowpush", "Potong rumput"}, {"^hose", "Nyiram"}, {"^throw", "Lempar barang"},
    {"^pryopen", "Bobol pintu"}, {"^cutlock", "Potong gembok"}, {"^vault", "Lompat pagar"}, {"^ladder", "Naik tangga"}, {"^kneel", "Berlutut"},
    {"^handsup", "Angkat tangan"}, {"^patdown", "Digeledah"}, {"^cuff", "Diborgol"}, {"^uncuff", "Dilepas borgol"}, {"^onehandfire", "Menembak"},
    {"^firepistol", "Menembak"}, {"^blindfire", "Nembak buta"}, {"^coverpeekfire", "Nembak dari cover"}, {"^aim", "Membidik senjata"},
    {"^onehandaim", "Membidik senjata"}, {"^stabknife", "Menusuk pakai pisau"}, {"^mx_", "Berkelahi"}, {"^shove", "Mendorong"},
    {"^tackle", "Menerjang polisi"}, {"^panicrun", "Lari panik"}, {"^crouchrun", "Lari menunduk"}, {"^cower", "Meringkuk ketakutan"},
    {"^duckcover", "Berlindung"}, {"^diveclear", "Menghindar"}, {"^shot", "Tertembak"}, {"^hit", "Tertabrak"}, {"^down", "Tergeletak"},
    {"^crawl", "Merangkak"}, {"^limp", "Jalan pincang"}, {"^injured", "Terluka"}, {"^getup", "Bangun"}, {"^callafterhit", "Telepon setelah tabrakan"},
    {"^surfcarry", "Bawa papan selancar"}, {"^gasp", "Kaget"}, {"^clap", "Tepuk tangan"}, {"^shoo", "Mengusir"},
}
X.ACT_SKIP = {turnl90 = true, turnr90 = true, walkstart = true, walkstop = true}
function X.activity(n)
    if not n or n == "" then return nil end
    local l = n:lower()
    for _, a in ipairs(X.ACT) do if l:find(a[1]) then return a[2] end end
    return (n:gsub("_", " "):gsub("(%l)(%u)", "%1 %2"))
end
--// Pangkat / callsign pemain (dibaca dari atribut, leaderstats, Rank_Sleeve; hasil dicache 2 dtk)
X.rankCache = setmetatable({}, {__mode = "k"})
X.RANK_KEYS = {"rank", "pangkat", "grade", "callsign", "badge", "dept", "department", "division", "unit", "title", "level"}
function X.rankOf(plr)
    local c = X.rankCache[plr]
    local now = tick()
    if c and now - c.t < 2 then return c.v end
    local out = {}
    local function chk(k, v)
        if type(v) ~= "string" and type(v) ~= "number" then return end
        if v == "" or v == 0 then return end
        local kl = tostring(k):lower()
        for _, kw in ipairs(X.RANK_KEYS) do
            if kl:find(kw, 1, true) then out[#out + 1] = (kl:find("callsign", 1, true) and "#" or "") .. tostring(v) return end
        end
    end
    pcall(function()
        for k, v in pairs(plr:GetAttributes()) do chk(k, v) end
        if plr.Character then for k, v in pairs(plr.Character:GetAttributes()) do chk(k, v) end end
        local ls = plr:FindFirstChild("leaderstats")
        if ls then for _, c2 in ipairs(ls:GetChildren()) do if c2:IsA("ValueBase") then chk(c2.Name, c2.Value) end end end
        for _, ch in ipairs(plr:GetChildren()) do if ch:IsA("StringValue") then chk(ch.Name, ch.Value) end end
        local ch = plr.Character
        local sl = ch and ch:FindFirstChild("Rank_Sleeve", true)
        if sl then for _, t in ipairs(sl:GetDescendants()) do if t:IsA("TextLabel") and t.Text ~= "" then out[#out + 1] = t.Text break end end end
    end)
    local v = #out > 0 and table.concat(out, " · ", 1, math.min(#out, 2)) or nil
    X.rankCache[plr] = {t = now, v = v}
    return v
end
--// Cache kotak mobil (utk deteksi orang di dalam mobil) + daftar penumpang per mobil (digabung ke ESP mobil)
X.carCache, X.carCacheT = {}, 0
X.occ, X.occNew = {}, {}
function X.refreshCarCache(now)
    if now - X.carCacheT < 0.25 then return end
    X.carCacheT = now
    local list = {}
    for m, e in pairs(Ents) do
        if e.kind == "Car" and m.Parent then
            local ok, cf, sz = pcall(m.GetBoundingBox, m)
            if ok then list[#list + 1] = {m = m, cf = cf, sz = sz} end
        end
    end
    X.carCache = list
end
function X.carAtPos(pos)
    for _, c in ipairs(X.carCache) do
        local lp = c.cf:PointToObjectSpace(pos)
        if math.abs(lp.X) < c.sz.X / 2 - 0.2 and math.abs(lp.Y) < c.sz.Y / 2 and math.abs(lp.Z) < c.sz.Z / 2 - 0.2 then return c.m end
    end
end
function X.entCarOf(part)
    local p = part
    for _ = 1, 8 do
        p = p and p.Parent
        if not p or p == Workspace then return nil end
        local e = Ents[p]
        if e and e.kind == "Car" then return p end
    end
end
function X.carMergeOk(cm)
    local ce = Ents[cm]
    if not ce or not cm.Parent or not S.Car.Enabled then return false end
    if ce.sub == "Police" and not S.Car.ShowPolice then return false end
    return true
end
function X.occAdd(car, text, col, driver)
    local t = X.occNew[car]
    if not t then t = {} X.occNew[car] = t end
    local row = {text, col}
    if driver then table.insert(t, 1, row) else t[#t + 1] = row end
end
function X.readAnim(e, m)
    local an = e.animator
    if not an or not an:IsDescendantOf(m) then
        an = m:FindFirstChildWhichIsA("Animator", true)
        e.animator = an
    end
    local out
    if an then
        local ok, tracks = pcall(an.GetPlayingAnimationTracks, an)
        if ok then
            local bw, bn = 0.25, nil
            for _, tr in ipairs(tracks) do
                local t = X.animTag(tr.Name) or (tr.Animation and X.animTag(tr.Animation.Name))
                if t then out = out or {} out[t] = tr.Animation and tr.Animation.Name ~= "" and tr.Animation.Name or tr.Name end
                local nm = (tr.Animation and tr.Animation.Name ~= "" and tr.Animation.Name) or tr.Name
                if nm and not X.ACT_SKIP[nm:lower()] and tr.IsPlaying and tr.WeightCurrent > bw then bw, bn = tr.WeightCurrent, nm end
            end
            e.actRaw, e.act = bn, X.activity(bn)
        end
    end
    e.anim = out or {}
end

--// Plat nomor mobil (teks di SurfaceGui)
X.plateCache = setmetatable({}, {__mode = "k"})
function X.plateGui(m)
    local c = X.plateCache[m]
    if c and c.g and c.g:IsDescendantOf(m) then return c.g end
    if c and c.t and tick() - c.t < 4 then return nil end
    local found
    for _, d in ipairs(m:GetDescendants()) do
        if d.Name == "PlateGui" and d:IsA("SurfaceGui") then found = d break end
    end
    X.plateCache[m] = {g = found, t = tick()}
    return found
end
function X.plateOf(m)
    -- 0) atribut di mobil (kalau game nyimpen plat di sana)
    for k, v in pairs(m:GetAttributes()) do
        local kl = tostring(k):lower()
        if type(v) == "string" and v ~= "" and (kl == "plate" or kl == "platenumber" or kl == "licenseplate" or kl == "plate_text") then return v end
    end
    -- 1) format lama: Body.Plate.*.Number
    local body = m:FindFirstChild("Body")
    local pl = body and body:FindFirstChild("Plate")
    if pl then
        local num = pl:FindFirstChild("Number", true)
        if num and num:IsA("TextLabel") and num.Text ~= "" then
            local st = pl:FindFirstChild("State", true)
            return num.Text, (st and st:IsA("TextLabel") and st.Text ~= "") and st.Text or nil
        end
    end
    -- 2) format DB: ...LicensePlate.PlateGui (bisa di Body, Body.Lights, Body.Liftgate, Body.Shell dst.)
    local gui = X.plateGui(m)
    if gui then
        local l, r = gui:FindFirstChild("Left"), gui:FindFirstChild("Right")
        local s2 = ((l and l:IsA("TextLabel") and l.Text or "") .. " " .. (r and r:IsA("TextLabel") and r.Text or "")):match("^%s*(.-)%s*$")
        local gov = gui:FindFirstChild("Gov")
        local plate = gov and gov:FindFirstChild("Plate")
        local ser = plate and plate:FindFirstChild("Serial")
        local st = plate and plate:FindFirstChild("State")
        local stT = (st and st:IsA("TextLabel") and st.Text ~= "") and st.Text or nil
        if ser and ser:IsA("TextLabel") and ser.Text ~= "" then return ser.Text, stT end
        if s2 ~= "" then return s2, stT end
        -- fallback: gabung semua teks non-kosong di PlateGui selain State/Legend
        local parts = {}
        for _, d in ipairs(gui:GetDescendants()) do
            if d:IsA("TextLabel") and d.Text ~= "" and d.Name ~= "State" and d.Name ~= "Legend" then parts[#parts + 1] = d.Text end
        end
        if #parts > 0 then return table.concat(parts, " "), stT end
    end
end
function X.carSub(m)
    if m.Name:find("FHP", 1, true) then return "Highway Patrol" end
    if X.POLICE_CARS[m.Name] or m:FindFirstChild("DashCamUnit") then return "Police" end
    local p = m.Parent
    if p and p.Name == "CivilianCars" then return "Civilian" end
    return "Car"
end
--// mobil persis: Model yg punya DriveSeat + Wheels (naik max 4 level dari Seat)
function X.exactCar(v)
    local m = v.Parent
    for _ = 1, 4 do
        if not m or m == Workspace then return nil end
        if m:IsA("Model") and m:FindFirstChild("DriveSeat") and m:FindFirstChild("Wheels") then return m end
        m = m.Parent
    end
end

--// ===== SENJATA NPC: cari prop senjata di mana pun dalam model, jadi tetap ketahuan walau NPC lagi jalan =====
X.WEAPON_SUB = {"handgun", "pistol", "revolver", "glock", "rifle", "shotgun", "firearm", "knife", "machete", "taser"}
X.WEAPON_EXACT = {gun = true, weapon = true, blade = true, bat = true, smg = true, uzi = true}
function X.findWeapon(m)
    local n = 0
    for _, o in ipairs(m:GetDescendants()) do
        n = n + 1
        if n > 160 then break end
        local nm = o.Name:lower()
        if X.WEAPON_EXACT[nm] then return o.Name end
        for _, k in ipairs(X.WEAPON_SUB) do if nm:find(k, 1, true) then return o.Name end end
    end
end

--// ===== STATUS MOBIL (curian / registrasi expired / asuransi / suspend / warrant, dll) =====
--// Nama atribut asli belum ada di scan (cuma ada saat game jalan), jadi dibaca dgn pola. Tombol "DUMP MOBIL TERDEKAT" buat nemuin nama aslinya.
X.CAR_BAD = {
    {"Stolen", {"stolen", "theft"}}, {"Expired", {"expired", "lapsed"}}, {"Suspended", {"suspended", "revoked"}},
    {"NoIns", {"uninsured", "noinsurance"}}, {"Warrant", {"warrant", "wanted"}},
    {"FakePlate", {"fakeplate", "clonedplate", "plateswap", "badplate", "stolenplate"}},
    {"Contraband", {"contraband", "narcotic", "drugs", "illegalitems"}}, {"Impaired", {"drunk", "intox", "impaired", "dui"}},
}
X.CAR_GOOD = {{"Expired", {"registered", "validreg", "validlicense", "licensed"}}, {"NoIns", {"insured", "validinsurance"}}}
X.STATUS_KEY = {"status", "state", "flag", "reason", "violation", "record", "issue", "note", "regist", "licen", "insur", "dmv", "check", "alert", "wanted"}
local function has(s, list) for _, w in ipairs(list) do if s:find(w, 1, true) then return true end end return false end
function X.truthy(v)
    if v == nil or v == false or v == 0 or v == "" then return false end
    if type(v) == "string" then
        local s = v:lower()
        if s == "false" or s == "no" or s == "none" or s == "valid" or s == "ok" or s == "clear" or s == "active" or s == "current" or s == "legit" then return false end
    end
    return true
end
function X.carFlag(k, v, tags)
    local key = (tostring(k):lower():gsub("[%s_%-%.]", ""))
    local sv = type(v) == "string" and (v:lower():gsub("[%s_%-%.]", "")) or ""
    local on = X.truthy(v)
    if on then for _, r in ipairs(X.CAR_BAD) do if has(key, r[2]) then tags[r[1]] = true end end end
    if not key:find("^un") and not key:find("^no") and not key:find("^not") then
        local falsy = v == false or v == 0 or sv == "false" or sv == "no" or sv == "none" or sv == "invalid" or sv == "expired" or sv == "lapsed"
        if falsy then for _, r in ipairs(X.CAR_GOOD) do if has(key, r[2]) then tags[r[1]] = true end end end
    end
    if type(v) == "string" and has(key, X.STATUS_KEY) then
        local insur = key:find("insur", 1, true)
        if sv:find("stolen", 1, true) then tags.Stolen = true end
        if sv:find("expir", 1, true) or sv:find("lapse", 1, true) then tags[insur and "NoIns" or "Expired"] = true end
        if sv:find("suspend", 1, true) or sv:find("revok", 1, true) then tags.Suspended = true end
        if sv:find("uninsured", 1, true) or (insur and (sv == "none" or sv == "invalid")) then tags.NoIns = true end
        if sv:find("warrant", 1, true) then tags.Warrant = true end
        if sv:find("fakeplate", 1, true) or sv:find("cloned", 1, true) then tags.FakePlate = true end
        if sv:find("drunk", 1, true) or sv:find("intox", 1, true) or sv:find("dui", 1, true) then tags.Impaired = true end
    end
end
function X.scanCar(o, tags)
    if not o then return end
    for k, v in pairs(o:GetAttributes()) do X.carFlag(k, v, tags) end
    for _, c in ipairs(o:GetChildren()) do
        if c:IsA("ValueBase") and not c:IsA("ObjectValue") then X.carFlag(c.Name, c.Value, tags) end
    end
end

--// ===== TANGKAP REMOTE TRAFFIC STOP / PURSUIT (ReplicatedStorage.Traffic.*) =====
--// Cuma LISTEN (OnClientEvent), nggak ngirim apa-apa. Isi payload dicatat; kalau ada plat mobil yg lagi ke-track, flag-nya ditempel.
X.StopLog, X.PlateFlags, X.PlateSeen = {}, {}, {}
X.PursuitUntil = setmetatable({}, {__mode = "k"})
function X.ser(v, depth)
    local t = typeof(v)
    if t == "table" then
        if depth >= 2 then return "{...}" end
        local o, n = {}, 0
        for k, x in pairs(v) do
            n = n + 1
            if n > 12 then o[#o + 1] = "..." break end
            o[#o + 1] = tostring(k) .. "=" .. X.ser(x, depth + 1)
        end
        return "{" .. table.concat(o, ", ") .. "}"
    elseif t == "Instance" then return "<" .. v.ClassName .. " " .. v:GetFullName() .. ">"
    else return tostring(v) end
end
function X.onStop(name, ...)
    local args = table.pack(...)
    local parts = {}
    for i = 1, args.n do parts[#parts + 1] = X.ser(args[i], 0) end
    table.insert(X.StopLog, 1, os.date("%H:%M:%S") .. " " .. name .. ": " .. table.concat(parts, " | "):sub(1, 700))
    if #X.StopLog > 25 then table.remove(X.StopLog) end
    local kvs = {}
    local function walk(v, depth, key)
        if depth > 4 then return end
        local tv = typeof(v)
        if tv == "table" then
            for k, x in pairs(v) do walk(x, depth + 1, type(k) == "number" and "status" or k) end
        elseif tv == "string" or tv == "boolean" or tv == "number" then
            kvs[#kvs + 1] = {key, v}
        elseif tv == "Instance" and name == "Pursuit" then
            local m = v:IsA("Model") and v or v:FindFirstAncestorOfClass("Model")
            if m and Ents[m] and Ents[m].kind == "Car" then X.PursuitUntil[m] = tick() + 40 end
        end
    end
    for i = 1, args.n do walk(args[i], 0, "status") end
    local pn
    for _, kv in ipairs(kvs) do
        if type(kv[2]) == "string" then
            local n = X.normStr(kv[2])
            if X.PlateSeen[n] then pn = n break end
        end
    end
    if pn then
        local tags = X.PlateFlags[pn] or {}
        for _, kv in ipairs(kvs) do X.carFlag(kv[1], kv[2], tags) end
        X.PlateFlags[pn] = tags
    end
end
function X.hookRemotes()
    if X.hooked then return end
    X.hooked = true
    task.spawn(function()
        local t = game:GetService("ReplicatedStorage"):WaitForChild("Traffic", 20)
        if not t then return end
        for _, n in ipairs({"StopLive", "StopEvent", "StopAction", "Pursuit"}) do
            local r = t:FindFirstChild(n)
            if r and r:IsA("RemoteEvent") then conn(r.OnClientEvent, function(...) pcall(X.onStop, n, ...) end) end
        end
    end)
end
function X.nearestCar()
    local best, bd
    local cp = Camera.CFrame.Position
    for m, e in pairs(Ents) do
        if e.kind == "Car" and m.Parent then
            local ok, cf = pcall(m.GetPivot, m)
            if ok then local d = (cf.Position - cp).Magnitude if not bd or d < bd then bd, best = d, m end end
        end
    end
    return best, bd
end
function X.dumpCar()
    local m, d = X.nearestCar()
    if not m then notify("Gak ada mobil ke-track") return end
    local out = {"MOBIL: " .. m:GetFullName() .. " (" .. math.floor(d) .. "m) plat=" .. tostring(select(1, X.plateOf(m)))}
    local n = 0
    local function dumpObj(o, rel)
        local at = o:GetAttributes()
        for k, v in pairs(at) do n = n + 1 if n < 120 then out[#out + 1] = rel .. " @" .. k .. " = " .. tostring(v) end end
        for _, c in ipairs(o:GetChildren()) do
            if c:IsA("ValueBase") then n = n + 1 if n < 120 then out[#out + 1] = rel .. "/" .. c.Name .. " [" .. c.ClassName .. "] = " .. tostring(c.Value) end end
        end
    end
    dumpObj(m, "car")
    for _, c in ipairs(m:GetDescendants()) do
        if c:IsA("Configuration") or c:IsA("Seat") or c.Name == "Plate" or c.Name == "LicensePlate" then dumpObj(c, c.Name) end
    end
    out[#out + 1] = "-- tags terdeteksi: " .. (function() local t = {} for k in pairs(Ents[m].tags or {}) do t[#t + 1] = k end return table.concat(t, ",") end)()
    copy(table.concat(out, "\n"))
    notify("Dump mobil di-copy (" .. #out .. " baris)")
end
function X.dumpStop()
    copy(#X.StopLog > 0 and table.concat(X.StopLog, "\n") or "(belum ada event Traffic/StopLive/Pursuit yang masuk)")
    notify("Log traffic stop di-copy (" .. #X.StopLog .. ")")
end

local function carRoot(v)
    local m = v:FindFirstAncestorOfClass("Model")
    if not m then return nil end
    while true do
        local p = m.Parent
        if p and p ~= Workspace and p:IsA("Model") and not p:FindFirstChildOfClass("Humanoid") then
            local ok, sz = pcall(p.GetExtentsSize, p)
            if ok and sz.Magnitude < 90 then m = p else break end
        else break end
    end
    return m
end
local function looksLikeCar(m)
    for _, x in ipairs(m:GetDescendants()) do
        if x:IsA("VehicleSeat") then return true, x end
        if x:IsA("BasePart") then
            local n = x.Name:lower()
            if n:find("wheel") or n:find("tire") then return true, x end
        end
        if x:IsA("Seat") and x.Name:lower():find("driv") then return true, x end
    end
    return false
end
local function trackNPC(m, hum)
    if m and m:IsA("Model") and m ~= Workspace and not Ents[m] and not Players:GetPlayerFromCharacter(m) then
        Ents[m] = {kind = "NPC", hum = hum, d = newObj(), group = X.npcGroup(m)}
    end
end

--// NPC bersenjata / menembak (NpcShot, NpcMuzzle)
local function markShoot(v)
    local p = v.Parent
    while p and p ~= Workspace do
        if Ents[p] then Ents[p].shootUntil = tick() + 4 return end
        p = p.Parent
    end
    local pos = v:IsA("BasePart") and v.Position or (v:IsA("Attachment") and v.WorldPosition)
    if not pos then return end
    local best, bd
    for m, e in pairs(Ents) do
        if e.kind == "NPC" then
            local ok, cf = pcall(m.GetPivot, m)
            if ok then
                local d = (cf.Position - pos).Magnitude
                if d < 25 and (not bd or d < bd) then bd, best = d, e end
            end
        end
    end
    if best then best.shootUntil = tick() + 4 end
end
local function refreshArmed(m, e)
    local now = tick()
    local armedNow, wname = false, nil
    local tool = m:FindFirstChildOfClass("Tool")
    if tool then armedNow, wname = true, tool.Name end
    if not wname and m:FindFirstChild("NpcShot", true) then armedNow, wname = true, "Weapon" end
    local muzzle = m:FindFirstChild("NpcMuzzle", true)
    if muzzle then armedNow = true end
    -- prop senjata di tubuh NPC (Handgun/KitchenKnife/dll), discan tiap ~1 detik biar murah. Tetap kedetek walau NPC lagi jalan.
    if not e.wpnT or now - e.wpnT > 1 then
        e.wpnT = now
        e.wpnFound = X.findWeapon(m)
    end
    if e.wpnFound then armedNow, wname = true, e.wpnFound end
    -- animasi bersenjata (aim/fire/knife/kneel grab gun)
    if e.anim and (e.anim.Fire or e.anim.Aim or e.anim.Stab) then
        armedNow = true
        wname = wname or (e.anim.Stab and "Knife") or "Gun"
        if e.anim.Fire then e.shootUntil = now + 1.5 end
    end
    if armedNow then
        if not e.armed and S.NPC.ArmedAlert and S.NPC.ShowArmed then
            local ok, pv = pcall(m.GetPivot, m)
            local dist = ok and (Camera.CFrame.Position - pv.Position).Magnitude or 0
            if dist < 300 then notify("NPC bersenjata: " .. (wname or "?") .. " (" .. math.floor(dist) .. "m)") end
        end
        e.armed, e.armedT, e.weaponName = true, now, wname
    elseif e.armed and now - (e.armedT or 0) > 6 then
        e.armed, e.weaponName = false, nil -- senjata disimpan / dibuang
    end
    if muzzle then
        for _, x in ipairs(muzzle:GetDescendants()) do
            if (x:IsA("PointLight") or x:IsA("ParticleEmitter")) and x.Enabled then e.shootUntil = now + 1.5 break end
        end
    end
end

--// ===== HELPER PATROL: bukti, status NPC, mobil, BOLO =====
--// EvKw = nama prop dari database: ReplicatedStorage.Civilians.Props (Handgun, FakeID, KitchenKnife, CashBag, BoltCutters),
--// BankHeist.Props (Duffel, Briefcase1, Jewels, Gold1, Painting), PackageCall.Package (ShippingLabel).
--// Keyword lama (casing/clue/evidence) dibuang: kena ratusan "Window Casing" + furniture "Evidence_*" di HQ.
local HLP = {Evidence = true, EvKw = "handgun,fakeid,kitchenknife,cashbag,boltcutters,duffel,jewels,briefcase1,gold1,painting,shippinglabel", EvMax = 250,
    Tags = true, ShowRaw = false, Bolo = true, BoloKw = "bolo"}
X.EV_SKIP = {["Sarasota PD Headquarters"] = true, ["HQFurniture (local)"] = true, Camera = true, Interiors = true}
local HK = {Arrest = "arrest,wanted,warrant,cuff,borgol,guilty,criminal", Detain = "detain,tahan,witness,questioning",
    Attack = "attack,hostile,aggressive,threat", Stolen = "stolen,theft,curi", Search = "wanted,dicari,pursuit,chase,apb"}
local TAGKW = {}
local function rebuildTagKw() for k, v in pairs(HK) do TAGKW[k] = parseKw(v) end end
rebuildTagKw()
local evKw = parseKw(HLP.EvKw)
local Evs = {}
local EvSeen = setmetatable({}, {__mode = "k"})
local boloBlob, boloCount = "", 0
X.BoloTVs = setmetatable({}, {__mode = "k"})
function X.normStr(s) return (tostring(s):lower():gsub("[%s%-_%.]", "")) end
local GENERIC = {npc = true, model = true, civilian = true, rig = true, vehicle = true, humanoid = true, character = true,
    ["true"] = true, ["false"] = true, none = true, null = true}

local function trackEvidence(v)
    if EvSeen[v] then return end
    local isPrompt = v:IsA("ProximityPrompt")
    if not (isPrompt or v:IsA("Tool") or v:IsA("Model") or v:IsA("BasePart")) then return end
    EvSeen[v] = true
    -- abaikan dekorasi HQ / objek lokal kamera / prop yg lagi dipegang NPC (NPC-nya sudah ditandai ARMED)
    do
        local p, n = v.Parent, 0
        while p and p ~= Workspace and n < 14 do
            if X.EV_SKIP[p.Name] then return end
            if X.STRICT and X.isTownsperson(p) then return end
            p = p.Parent n = n + 1
        end
    end
    local target, label
    if isPrompt then
        local p = v.Parent
        if p and p:IsA("Attachment") then p = p.Parent end
        if p and (kwMatch(v.ActionText .. " " .. v.ObjectText, evKw) or kwMatch(p.Name, evKw)) then
            target = p
            label = (v.ObjectText ~= "" and v.ObjectText) or p.Name
        end
    elseif kwMatch(v.Name, evKw) then
        if v:IsA("BasePart") then
            local pm = v:FindFirstAncestorOfClass("Model")
            if pm and kwMatch(pm.Name, evKw) then return end
        end
        if v:IsA("Model") and Players:GetPlayerFromCharacter(v) then return end
        if v:IsA("Model") and v:FindFirstChildOfClass("Humanoid") then return end
        target, label = v, v.Name
    end
    if target then Evs[target] = label end
end
local function evPos(o)
    if o:IsA("BasePart") then return o.Position end
    if o:IsA("Model") then local ok, cf = pcall(o.GetPivot, o) return ok and cf.Position or nil end
    if o:IsA("Tool") then local h = o:FindFirstChild("Handle") return h and h.Position end
end

local evText, evLine = {}, draw("Line", {Thickness = 1, Color = Color3.fromRGB(255, 215, 0), Transparency = 0.6, Visible = false})
for i = 1, 40 do evText[i] = draw("Text", {Center = true, Outline = true, Size = 13, Color = Color3.fromRGB(255, 215, 0), Visible = false}) end
local function drawEvidence(camPos)
    local used, bestPos, bd = 0, nil, nil
    if HLP.Evidence and G.Enabled then
        for o, label in pairs(Evs) do
            if not o:IsDescendantOf(Workspace) then Evs[o] = nil continue end
            local pos = evPos(o)
            if pos then
                local dist = (camPos - pos).Magnitude
                if dist <= HLP.EvMax then
                    local p, on = Camera:WorldToViewportPoint(pos)
                    if on and used < #evText then
                        used = used + 1
                        local t = evText[used]
                        t.Text = "[BUKTI] " .. label .. "  [" .. math.floor(dist) .. "m]"
                        t.Position = Vector2.new(p.X, p.Y)
                        t.Visible = true
                        if not bd or dist < bd then bd, bestPos = dist, Vector2.new(p.X, p.Y) end
                    end
                end
            end
        end
    end
    for i = used + 1, #evText do evText[i].Visible = false end
    evLine.Visible = bestPos ~= nil
    if bestPos then
        local vp = Camera.ViewportSize
        evLine.From = Vector2.new(vp.X / 2, vp.Y) evLine.To = bestPos
    end
end

local function checkStr(s, tags, raw)
    for cat, list in pairs(TAGKW) do
        if kwMatch(s, list) then tags[cat] = true if #raw < 3 then raw[#raw + 1] = s end end
    end
end
local function refreshTags(m, e, hum)
    local tags, raw, ids = {}, {}, {}
    local function addId(s)
        s = tostring(s):lower()
        if #s >= 4 and #s <= 32 and not GENERIC[s] then ids[#ids + 1] = s end
    end
    local function scanObj(o)
        if not o then return end
        for k, v in pairs(o:GetAttributes()) do
            if type(v) == "string" then addId(v) end
            if not (v == false or v == 0 or v == "") then checkStr((tostring(k) .. "=" .. tostring(v)):lower(), tags, raw) end
        end
        for _, c in ipairs(o:GetChildren()) do
            if c:IsA("ValueBase") and not c:IsA("ObjectValue") then
                local v = c.Value
                if type(v) == "string" then addId(v) end
                if not (v == false or v == 0 or v == "") then checkStr((c.Name .. "=" .. tostring(v)):lower(), tags, raw) end
            end
        end
    end
    scanObj(m) scanObj(hum)
    checkStr(m.Name:lower(), tags, raw)
    addId(m.Name)
    if hum then addId(hum.DisplayName) end
    if e.kind == "Car" then
        -- plat nomor persis dari SurfaceGui (Body.Plate.Face.Frame.Number / Body.LicensePlate.PlateGui)
        local plate, state = X.plateOf(m)
        e.plate, e.plateState = plate, state
        if plate then ids[#ids + 1] = plate:lower() end
        -- tanpa plat terbaca: JANGAN tebak dari teks/nama model (bikin mobil tak bersalah kena BOLO)
        local seat = m:FindFirstChild("DriveSeat") or m:FindFirstChildWhichIsA("VehicleSeat", true) or m:FindFirstChildWhichIsA("Seat", true)
        e.driver = nil
        if seat then
            local occ = seat.Occupant
            if occ then
                local pl = Players:GetPlayerFromCharacter(occ.Parent)
                if pl then e.driver = pl.DisplayName else tags.NpcDriver = true end
            elseif X.STRICT then
                -- NPC Townsperson gak punya Humanoid -> Seat.Occupant selalu nil, jadi cek posisi: NPC duduk di DriveSeat
                for nm, ne in pairs(Ents) do
                    if ne.kind == "NPC" and nm.Parent then
                        local b = nm:FindFirstChild("Body")
                        if b and (b.Position - seat.Position).Magnitude < 3.5 then tags.NpcDriver = true break end
                    end
                end
            end
        end
        -- flag mobil: atribut/value di mobil, Tuning, DriveSeat, Plate + hasil tangkapan remote Traffic
        if plate then X.PlateSeen[X.normStr(plate)] = m end
        local body = m:FindFirstChild("Body")
        X.scanCar(m, tags) X.scanCar(m:FindFirstChild("Tuning"), tags) X.scanCar(seat, tags)
        X.scanCar(body and body:FindFirstChild("Plate"), tags) X.scanCar(body and body:FindFirstChild("LicensePlate"), tags)
        local pf = plate and X.PlateFlags[X.normStr(plate)]
        if pf then for k in pairs(pf) do tags[k] = true end end
        if (X.PursuitUntil[m] or 0) > tick() then tags.Pursuit = true end
    else
        -- status dari animasi yg lagi jalan (nama animasi = ReplicatedStorage.Civilians.SceneAnims)
        local an = e.anim
        if an then
            if an.Cuffed then tags.Arrest = true raw[#raw + 1] = an.Cuffed end
            if an.Surrender then tags.Surrender = true raw[#raw + 1] = an.Surrender end
            if an.Fight then tags.Fight = true end
            if an.Shot then tags.Shot = true end
            if an.Down then tags.Down = true end
            if an.Hit then tags.Hit = true end
            if an.Panic then tags.Panic = true end
            if an.Injured then tags.Injured = true end
            if (an.Fire or an.Aim or an.Stab) and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                local ok, pv = pcall(m.GetPivot, m)
                if ok and (LP.Character.HumanoidRootPart.Position - pv.Position).Magnitude < 60 then tags.Attack = true end
            end
        end
        local myr = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        local root = m:FindFirstChild("HumanoidRootPart")
        if e.armed and myr and root and hum then
            local to = myr.Position - root.Position
            local d = to.Magnitude
            if d < 45 and (d < 18 or hum.MoveDirection:Dot(to.Unit) > 0.4) then tags.Attack = true end
        end
        if tags.Attack and S.NPC.ArmedAlert and (not e.atkT or tick() - e.atkT > 8) then
            e.atkT = tick()
            notify("NPC menyerang / mendekat sambil bersenjata!")
        end
    end
    if HLP.Bolo and X.boloNorm ~= "" and e.kind == "Car" and e.plate then
        -- hanya PLAT NOMOR (huruf+angka, >=5 karakter) yg dibandingkan; nama model/atribut lain TIDAK dipakai
        local nid = X.normStr(e.plate)
        if #nid >= 5 and nid:find("%d") and nid:find("%a") and X.boloNorm:find(nid, 1, true) then tags.Bolo = true end
    end
    e.tags, e.raw = tags, raw
end
local function updateBolo()
    local out = {}
    local function take(o) out[#out + 1] = (o.Text:gsub("<[^>]+>", "")):lower() end
    local mdt = LP.PlayerGui:FindFirstChild("MDT")
    local list = mdt
    for _, nm in ipairs({"Terminal", "Screen", "Content", "Work", "BOLO", "List"}) do
        list = list and list:FindFirstChild(nm)
    end
    if list then
        -- halaman BOLO bisa lagi tersembunyi (tab lain aktif); yg dicek cuma visibilitas isi entri di bawah List
        for _, o in ipairs(list:GetDescendants()) do
            if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text ~= "" and o.Visible then
                local p, vis = o.Parent, true
                while p and p ~= list do
                    if p:IsA("GuiObject") and not p.Visible then vis = false break end
                    p = p.Parent
                end
                if vis then take(o) end
            end
        end
    end
    -- layar BOLO fisik di HQ (Model "Wall_TV BOLO" / "Wall_TV R1C1 bolo" / "TV_Wall_BOLO"): baca teks SurfaceGui kalau ada
    for o in pairs(X.BoloTVs) do
        if o:IsDescendantOf(Workspace) then
            for _, x in ipairs(o:GetDescendants()) do
                if (x:IsA("TextLabel") or x:IsA("TextButton")) and x.Text ~= "" then take(x) end
            end
        else
            X.BoloTVs[o] = nil
        end
    end
    boloBlob = table.concat(out, "\n")
    X.boloNorm = X.normStr(boloBlob)
    boloCount = #out
end

local function consider(v)
    if HLP.Evidence then pcall(trackEvidence, v) end
    if v.Name == "NpcMuzzle" then markShoot(v) end
    if v:IsA("Humanoid") then
        -- anjing/serigala/hewan lain di ParkLife dll punya Humanoid -> bukan NPC orang
        if S.NPC.Enabled and not (X.STRICT and X.inAnimalArea(v)) then trackNPC(v.Parent, v) end
    elseif v:IsA("Animator") then
        if S.NPC.Enabled then
            local m = v:FindFirstAncestorOfClass("Model")
            if m then
                if X.isTownsperson(m) then trackNPC(m, nil)
                elseif not X.STRICT then trackNPC(m, m:FindFirstChildOfClass("Humanoid")) end
            end
        end
    elseif v:IsA("Model") then
        if v.Name:lower():find("bolo", 1, true) then X.BoloTVs[v] = true end
        if S.NPC.Enabled and X.STRICT then
            if not Ents[v] and X.isTownsperson(v) then trackNPC(v, nil) end
        elseif S.NPC.Enabled and not Ents[v] and kwMatch(v.Name, npcKw) and v:FindFirstChildWhichIsA("BasePart") then
            local ok, sz = pcall(v.GetExtentsSize, v)
            if ok and sz.Magnitude < 14 and not Players:GetPlayerFromCharacter(v) then trackNPC(v, v:FindFirstChildOfClass("Humanoid")) end
        end
    elseif v:IsA("BasePart") then
        local nm = v.Name
        if S.NPC.Enabled and X.STRICT then
            if nm == "Body" then
                local m = v.Parent
                if m and not Ents[m] and X.isTownsperson(m) then trackNPC(m, nil) end
            end
        elseif S.NPC.Enabled and (nm == "HumanoidRootPart" or nm == "Head" or nm == "Torso" or nm == "UpperTorso") then
            local m = v.Parent
            if m and m:IsA("Model") and not Ents[m] then
                local hum = m:FindFirstChildOfClass("Humanoid")
                if hum then trackNPC(m, hum)
                elseif m:FindFirstChild("Head") and (m:FindFirstChild("Torso") or m:FindFirstChild("UpperTorso") or m:FindFirstChild("HumanoidRootPart")) then trackNPC(m, nil) end
            end
        end
        if S.Car.Enabled and v:IsA("Seat") and (nm == "DriveSeat" or nm:find("^Seat_")) then
            -- jalur persis (DriveSeat + Wheels)
            local m = X.exactCar(v)
            if m and not Ents[m] then
                local seat = m:FindFirstChild("DriveSeat") or v
                Ents[m] = {kind = "Car", ref = seat, sub = X.carSub(m), d = newObj()}
                return
            end
        end
        -- jalur lama (tebakan wheel/seat) cuma buat game lain; di Patrol Sim kursi kantor/bangku bisa salah kedetek jadi mobil
        if S.Car.Enabled and not X.STRICT then
            local cand = v:IsA("VehicleSeat") or v:IsA("Seat") or (nm:lower():find("wheel") ~= nil)
            if cand then
                local m = carRoot(v)
                if m and not Ents[m] then
                    local rj = Rejected[m]
                    if not rj or tick() - rj > 15 then
                        if m:FindFirstChildOfClass("Humanoid") or Players:GetPlayerFromCharacter(m) then
                            Rejected[m] = tick()
                        else
                            local ok, ref = looksLikeCar(m)
                            local okS, sz = pcall(m.GetExtentsSize, m)
                            if ok and okS and sz.Magnitude < 150 then Ents[m] = {kind = "Car", ref = ref, d = newObj()} else Rejected[m] = tick() end
                        end
                    end
                end
            end
        end
    end
end
local function scan()
    if scanning then return end
    scanning = true
    pcall(function()
        local n = 0
        for _, v in ipairs(Workspace:GetDescendants()) do
            if not running then break end
            n = n + 1
            if n % 1500 == 0 then task.wait() end
            pcall(consider, v)
        end
    end)
    scanning = false
end
local function isDead(hum) return hum and hum.Health <= 0 and hum:GetState() == Enum.HumanoidStateType.Dead end
local function npcBox(m, root)
    local ok, cf, sz = pcall(m.GetBoundingBox, m)
    if ok and sz.Y > 2 and sz.Y < 25 and sz.X < 25 and sz.Z < 25 then return cf, sz end
    return root.CFrame * CFrame.new(0, -0.2, 0), CHAR_SIZE
end

--// RADAR
X.radarBG = draw("Square", {Filled = true, Transparency = 0.5, Color = Color3.fromRGB(10, 10, 14), Visible = false})
X.radarOut = draw("Square", {Filled = false, Thickness = 1.5, Color = C.Accent, Visible = false})
X.radarH = draw("Line", {Thickness = 1, Color = C.Border, Visible = false})
X.radarV = draw("Line", {Thickness = 1, Color = C.Border, Visible = false})
X.radarSelf = draw("Square", {Filled = true, Size = Vector2.new(6, 6), Color = Color3.new(1, 1, 1), Visible = false})
X.radarDots = {}
for i = 1, 80 do X.radarDots[i] = draw("Square", {Filled = true, Size = Vector2.new(5, 5), Visible = false}) end
reg(function(c) X.radarOut.Color = c end)
function X.radarCenter()
    local vp = Camera.ViewportSize
    local r = M.RadarSize / 2
    return Vector2.new(math.clamp(vp.X * M.RadarPosX / 100, r, vp.X - r), math.clamp(vp.Y * M.RadarPosY / 100, r, vp.Y - r)), r
end
local function updateRadar()
    local on = M.Radar and G.Enabled
    X.radarBG.Visible = on X.radarOut.Visible = on X.radarSelf.Visible = on X.radarH.Visible = on X.radarV.Visible = on
    local used = 0
    if on then
        local c, r = X.radarCenter()
        X.radarBG.Position = c - Vector2.new(r, r) X.radarBG.Size = Vector2.new(r * 2, r * 2) X.radarBG.Transparency = M.RadarAlpha
        X.radarOut.Position = c - Vector2.new(r, r) X.radarOut.Size = Vector2.new(r * 2, r * 2)
        X.radarSelf.Position = c - Vector2.new(3, 3)
        X.radarH.From = Vector2.new(c.X - r, c.Y) X.radarH.To = Vector2.new(c.X + r, c.Y)
        X.radarV.From = Vector2.new(c.X, c.Y - r) X.radarV.To = Vector2.new(c.X, c.Y + r)
        local cf = Camera.CFrame
        local ds = M.RadarDot
        local function add(pos, col)
            if used >= #X.radarDots then return end
            local v
            if M.RadarRotate then
                local rel = cf:PointToObjectSpace(pos)
                v = Vector2.new(rel.X, rel.Z)
            else
                local rel = pos - cf.Position
                v = Vector2.new(rel.X, rel.Z)
            end
            v = v / M.RadarRange * r
            local m = math.max(math.abs(v.X), math.abs(v.Y))
            if m > r - 4 then v = v * ((r - 4) / m) end -- tahan di dalam kotak radar
            used = used + 1
            local dd = X.radarDots[used]
            dd.Size = Vector2.new(ds, ds) dd.Position = c + v - Vector2.new(ds / 2, ds / 2) dd.Color = col dd.Visible = true
        end
        if S.Player.Enabled then
            for plr in pairs(PEnts) do
                local h = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                if h then add(h.Position, S.Player.Color) end
            end
        end
        for m, e in pairs(Ents) do
            if S[e.kind].Enabled and m.Parent then
                if e.kind == "NPC" then
                    local h = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChild("Body") or m:FindFirstChildWhichIsA("BasePart")
                    if h then add(h.Position, (e.armed and S.NPC.ShowArmed) and S.NPC.ArmedColor or S.NPC.Color) end
                elseif e.ref and e.ref.Parent then add(e.ref.Position, e.sub == "Police" and S.Car.PoliceColor or S.Car.Color) end
            end
        end
    end
    for i = used + 1, #X.radarDots do X.radarDots[i].Visible = false end
end
--// geser radar pakai drag (aktifkan "Geser radar" di tab Visual)
conn(UIS.InputBegan, function(i)
    if not M.RadarDrag or not M.Radar then return end
    if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
    local c, r = X.radarCenter()
    local p = Vector2.new(i.Position.X, i.Position.Y)
    if math.abs(p.X - c.X) <= r and math.abs(p.Y - c.Y) <= r then X.radarDragging = true end
end)
conn(UIS.InputChanged, function(i)
    if not X.radarDragging then return end
    if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
    local vp = Camera.ViewportSize
    M.RadarPosX = math.clamp(i.Position.X / vp.X * 100, 0, 100)
    M.RadarPosY = math.clamp(i.Position.Y / vp.Y * 100, 0, 100)
end)
conn(UIS.InputEnded, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then X.radarDragging = false end
end)

--// VISUAL EXTRAS
local cross = {}
for i = 1, 4 do cross[i] = draw("Line", {Thickness = 1, Color = Color3.new(1, 1, 1), Visible = false}) end
local wm = draw("Text", {Outline = true, Size = 14, Color = C.Accent, Visible = false})
reg(function(c) wm.Color = c end)
local fps = 60
local orig = {Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, GlobalShadows = Lighting.GlobalShadows,
    Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, FogEnd = Lighting.FogEnd}
X.origGravity = Workspace.Gravity
X.origZoom = LP.CameraMaxZoomDistance
function X.restoreLighting() for k, v in pairs(orig) do pcall(function() Lighting[k] = v end) end end

X.COL = {red = Color3.fromRGB(255, 55, 55), orange = Color3.fromRGB(255, 150, 45), blue = Color3.fromRGB(80, 200, 255),
    yellow = Color3.fromRGB(255, 230, 60), purple = Color3.fromRGB(200, 90, 255), green = Color3.fromRGB(80, 255, 140),
    pink = Color3.fromRGB(255, 130, 170), grey = Color3.fromRGB(175, 175, 190), vis = Color3.fromRGB(90, 255, 120)}
function X.visible(from, to, ch)
    local rp = X.rayParams
    if not rp then rp = RaycastParams.new() rp.FilterType = Enum.RaycastFilterType.Exclude X.rayParams = rp end
    rp.FilterDescendantsInstances = {LP.Character, Camera}
    local r = Workspace:Raycast(from, to - from, rp)
    return r == nil or r.Instance:IsDescendantOf(ch)
end
--// HUD ancaman di atas layar: jumlah NPC bersenjata / tembakan / mobil curian / BOLO + jarak terdekat
function X.drawHud(c)
    local h = X.hud
    if not h then
        h = {bg = draw("Square", {Filled = true, Color = Color3.fromRGB(12, 12, 18), Transparency = 0.68, Visible = false}),
            bar = draw("Square", {Filled = true, Visible = false}),
            txt = draw("Text", {Center = true, Outline = true, Size = 14, Visible = false})}
        X.hud = h
    end
    local total = c.armed + c.shooting + c.stolen + c.bolo
    local on = G.ThreatHUD and G.Enabled and total > 0
    h.bg.Visible, h.bar.Visible, h.txt.Visible = on, on, on
    if not on then return end
    local parts = {}
    if c.shooting > 0 then parts[#parts + 1] = "SHOOTING " .. c.shooting end
    if c.armed > 0 then parts[#parts + 1] = "ARMED " .. c.armed end
    if c.stolen > 0 then parts[#parts + 1] = "CURIAN " .. c.stolen end
    if c.bolo > 0 then parts[#parts + 1] = "BOLO " .. c.bolo end
    local txt = table.concat(parts, "   ") .. (c.near and ("   |   terdekat " .. math.floor(c.near) .. "m") or "")
    local vp = Camera.ViewportSize
    local okb, bw = pcall(function() return h.txt.TextBounds.X end)
    local w = ((okb and bw and bw > 0) and bw or #txt * 7.5) + 28
    local pulse = 0.5 + 0.5 * math.sin(tick() * 8)
    local col = (c.shooting > 0 or c.stolen > 0) and X.COL.red or X.COL.orange
    h.bg.Position = Vector2.new(vp.X / 2 - w / 2, 44) h.bg.Size = Vector2.new(w, 26)
    h.bar.Position = Vector2.new(vp.X / 2 - w / 2, 44) h.bar.Size = Vector2.new(3, 26) h.bar.Color = col:Lerp(Color3.new(1, 1, 1), pulse * 0.5)
    h.txt.Text = txt h.txt.Color = Color3.new(1, 1, 1) h.txt.Position = Vector2.new(vp.X / 2 + 1, 49)
end

local function frame(dt)
    Camera = Workspace.CurrentCamera
    fps = fps + ((1 / math.max(dt, 0.001)) - fps) * 0.1
    local camPos = Camera.CFrame.Position
    local rainbow = G.Rainbow and Color3.fromHSV(tick() % 5 / 5, 1, 1) or nil
    local now = tick()

    local cnt = {armed = 0, shooting = 0, stolen = 0, bolo = 0, near = nil}
    local CL = X.COL
    X.occ, X.occNew = X.occNew or {}, {}
    X.refreshCarCache(now)
    local function noteThreat(dist) if not cnt.near or dist < cnt.near then cnt.near = dist end end

    for plr, d in pairs(PEnts) do
        local ch = plr.Character
        local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        local cfg = S.Player
        if not (G.Enabled and cfg.Enabled and hrp and hum and hum.Health > 0) then hide(d) continue end
        if G.TeamCheck and plr.Team and plr.Team == LP.Team then hide(d) continue end
        local dist = (camPos - hrp.Position).Magnitude
        if dist > G.MaxDistance then hide(d) continue end
        local col = rainbow or ((G.TeamColor and plr.Team) and plr.TeamColor.Color or cfg.Color)
        local rank = X.rankOf(plr)
        local seatPart = hum.SeatPart
        if seatPart then
            local cm = X.entCarOf(seatPart)
            if cm and X.carMergeOk(cm) then
                -- orang di dalam mobil: ESP digabung ke ESP mobil (muncul terpisah lagi begitu turun)
                X.occAdd(cm, (seatPart.Name == "DriveSeat" and "Sopir: " or "Penumpang: ") .. plr.DisplayName .. (rank and (" · " .. rank) or ""), CL.blue, seatPart.Name == "DriveSeat")
                hide(d) continue
            end
        end
        local ex = {head = ch:FindFirstChild("Head"), look = true, name = plr.DisplayName}
        local teamN = plr.Team and plr.Team.Name
        if rank or teamN then ex.sub = rank and (teamN and (rank .. " · " .. teamN) or rank) or teamN ex.subCol = plr.Team and plr.TeamColor.Color or CL.grey end
        local lines = {}
        if plr.Name ~= plr.DisplayName then lines[#lines + 1] = {"@" .. plr.Name, CL.grey} end
        if seatPart then
            local cm = seatPart:FindFirstAncestorOfClass("Model")
            local cp = cm and X.plateOf(cm)
            lines[#lines + 1] = {"Di mobil: " .. (cm and cm.Name or "?") .. (cp and (" · " .. cp) or ""), CL.blue}
        end
        local tool = ch:FindFirstChildOfClass("Tool")
        if tool then
            local am = tool:GetAttribute("Ammo")
            ex.weapon = tool.Name .. (am and (" " .. tostring(am)) or "")
        end
        local v = hrp.AssemblyLinearVelocity
        local spd = Vector3.new(v.X, 0, v.Z).Magnitude
        if spd > 2 then ex.speedText = math.floor(spd * 0.626) .. "mph" end
        if cfg.VisCheck then
            if not d.visT or now - d.visT > 0.2 then d.visT = now d.vis = X.visible(camPos, hrp.Position, ch) end
            if d.vis and not rainbow then col = CL.vis end
        end
        ex.lines = lines
        render(d, cfg, ch, hrp.CFrame * CFrame.new(0, -0.2, 0), CHAR_SIZE, hum, col, dist, plr.DisplayName, true, ex)
    end

    for m, e in pairs(Ents) do
        if not m:IsDescendantOf(Workspace) then removeEnt(m) continue end
        local cfg = S[e.kind]
        local d = e.d
        if not (G.Enabled and cfg.Enabled) then hide(d) continue end
        if e.kind == "NPC" then
            local hum = e.hum
            if hum and not hum:IsDescendantOf(m) then hum = m:FindFirstChildOfClass("Humanoid") e.hum = hum end
            local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChild("Torso")
                or m:FindFirstChild("UpperTorso") or m:FindFirstChild("Body") or m:FindFirstChild("Head") or m:FindFirstChildWhichIsA("BasePart")
            if not root then hide(d) continue end
            if cfg.HideDead and isDead(hum) then hide(d) continue end
            local dist = (camPos - root.Position).Magnitude
            if dist > G.MaxDistance then hide(d) continue end
            do -- kecepatan NPC (halus) utk status Diam/Jalan/Lari & auto aim
                local pr = e.lp
                if pr and now > pr.t then e.spd = (e.spd or 0) * 0.8 + ((root.Position - pr.p).Magnitude / (now - pr.t)) * 0.2 end
                e.lp = {p = root.Position, t = now}
            end
            if not e.nextArm or now > e.nextArm then
                e.nextArm = now + 0.4
                e.inCar = X.carAtPos(root.Position)
                pcall(X.readAnim, e, m)
                pcall(refreshArmed, m, e)
                pcall(refreshTags, m, e, hum)
            end
            local pname = (hum and hum.DisplayName ~= "" and hum.DisplayName) or e.pname
            if e.pname == nil then
                e.pname = false
                for k, v in pairs(m:GetAttributes()) do
                    local kl = tostring(k):lower()
                    if type(v) == "string" and v ~= "" and (kl == "displayname" or kl == "fullname" or kl == "name" or kl == "npcname") then e.pname = v break end
                end
                pname = pname or (e.pname or nil)
            end
            local spd = e.spd or 0
            local mv = spd > 11 and "Lari" or (spd > 2.5 and "Jalan" or "Diam")
            local act = e.act
            if not act and spd > 11 then act = "Berlari" elseif not act and spd > 2.5 then act = "Jalan" elseif not act then act = "Berdiri" end
            local nm = pname or act
            local col = rainbow or cfg.Color
            local t = e.tags or {}
            local parts, lines = {}, {}
            local function B(text, c) parts[#parts + 1] = text lines[#lines + 1] = {text, c} end
            local shooting = e.shootUntil and now < e.shootUntil
            local threat = 0
            if cfg.ShowArmed then
                if shooting then B("SHOOTING", CL.red) threat = 2 end
                if e.armed then B("ARMED", CL.orange) threat = math.max(threat, 1) end
                if t.Attack and not shooting then B("MENYERANG", CL.red) threat = 2 end
            end
            if HLP.Tags then
                if t.Arrest then B("BORGOL", CL.blue) end
                if t.Surrender then B("MENYERAH", CL.yellow) end
                if t.Detain then B("TAHAN", CL.yellow) end
                if t.Fight then B("BERKELAHI", CL.orange) threat = math.max(threat, 1) end
                if t.Shot then B("KENA TEMBAK", CL.pink)
                elseif t.Down then B("ROBOH", CL.pink)
                elseif t.Injured then B("LUKA", CL.pink) end
                if t.Hit then B("DITABRAK", CL.pink) end
                if t.Panic then B("PANIK", CL.grey) end
                if t.Bolo then B("BOLO", CL.purple) threat = math.max(threat, 2) end
            end
            if e.inCar and X.carMergeOk(e.inCar) then
                local cs = e.inCar:FindFirstChild("DriveSeat")
                local drv = cs and (root.Position - cs.Position).Magnitude < 3.5
                X.occAdd(e.inCar, (drv and "Sopir NPC" or "Penumpang NPC") .. (#parts > 0 and (" [" .. table.concat(parts, "|") .. "]") or ""), CL.grey, drv)
                hide(d) continue
            end
            local flat = nm .. " · " .. mv
            if pname then flat = pname .. " (" .. act .. ") · " .. mv end
            if #parts > 0 then flat = flat .. " [" .. table.concat(parts, "|") .. "]" end
            if HLP.ShowRaw and e.raw and e.raw[1] then flat = flat .. " {" .. e.raw[1] .. "}" lines[#lines + 1] = {"{" .. e.raw[1] .. "}", CL.grey} end
            while #lines > 4 do table.remove(lines) end
            if cfg.ShowArmed and shooting then col = CL.red
            elseif cfg.ShowArmed and (t.Attack or e.armed) then col = cfg.ArmedColor
            elseif HLP.Tags and (t.Fight or t.Stab) then col = cfg.ArmedColor
            elseif HLP.Tags and t.Arrest then col = CL.blue
            elseif HLP.Tags and (t.Detain or t.Surrender) then col = CL.yellow
            elseif HLP.Tags and (t.Shot or t.Down) then col = Color3.fromRGB(255, 120, 120)
            elseif HLP.Tags and t.Bolo then col = CL.purple end
            if rainbow then col = rainbow end
            local ex = {name = nm, lines = lines, threat = threat, arrow = threat >= 1 and cfg.ShowArmed}
            ex.sub = (pname and (act .. " · ") or ((e.group or "NPC") .. " · ")) .. mv
            ex.subCol = spd > 11 and CL.orange or CL.grey
            if threat >= 1 then ex.subCol = col end
            if cfg.ShowArmed and e.armed then
                ex.weapon = e.weaponName or "Armed"
                ex.weaponCol = shooting and CL.red or CL.orange
                if cfg.ArmedChams then ex.cham = (shooting or t.Attack) and CL.red or cfg.ArmedColor end
                cnt.armed = cnt.armed + 1 noteThreat(dist)
            end
            if shooting then cnt.shooting = cnt.shooting + 1 end
            if t.Bolo then cnt.bolo = cnt.bolo + 1 end
            ex.head = m:FindFirstChild("Head")
            local cf, sz = npcBox(m, root)
            render(d, cfg, m, cf, sz, hum, col, dist, flat, true, ex)
        else
            local ok, cf, size = pcall(m.GetBoundingBox, m)
            if not ok then hide(d) continue end
            local dist = (camPos - cf.Position).Magnitude
            if dist > G.MaxDistance then hide(d) continue end
            if e.sub == "Police" and not cfg.ShowPolice then hide(d) continue end
            if not e.nextArm or now > e.nextArm then e.nextArm = now + 0.8 pcall(refreshTags, m, e, nil) end
            local police = e.sub == "Police"
            local title = (m.Name == "CivCar" and "Mobil sipil") or m.Name
            for k, v in pairs(m:GetAttributes()) do
                local kl = tostring(k):lower()
                if type(v) == "string" and v ~= "" and (kl == "displayname" or kl == "carname" or kl == "vehiclename" or kl == "model" or kl == "make") then title = v break end
            end
            local nm, col = title, rainbow or cfg.Color
            if police then col = rainbow or cfg.PoliceColor nm = title .. (e.subName and (" [" .. e.subName .. "]") or " [POLISI]") end
            if e.plate then nm = nm .. " · " .. e.plate .. (e.plateState and (" " .. e.plateState) or "") end
            local occL = X.occ[m]
            local t = e.tags or {}
            local parts, lines = {}, {}
            local function B(text, c) parts[#parts + 1] = text lines[#lines + 1] = {text, c} end
            local threat, tcol = 0, nil
            if HLP.Tags and cfg.Flags ~= false then
                local function T(level, c) if level > threat then threat, tcol = level, c end end
                if t.Stolen then B("MOBIL CURIAN", CL.red) T(2, CL.red) cnt.stolen = cnt.stolen + 1 end
                if t.Warrant then B("WARRANT", CL.red) T(2, CL.red) end
                if t.Pursuit then B("PURSUIT", CL.red) T(2, CL.red) end
                if t.Search then B("DICARI", CL.orange) T(1.5, CL.orange) end
                if t.Bolo then B("BOLO", CL.purple) T(2, CL.purple) cnt.bolo = cnt.bolo + 1 end
                if t.FakePlate then B("PLAT PALSU", CL.orange) T(1, CL.orange) end
                if t.Suspended then B("SUSPEND", CL.orange) T(1, CL.orange) end
                if t.Expired then B("LISENSI/REG EXPIRED", CL.yellow) T(1, CL.yellow) end
                if t.NoIns then B("TANPA ASURANSI", CL.yellow) T(1, CL.yellow) end
                if t.Impaired then B("SOPIR MABUK", CL.orange) T(1, CL.orange) end
                if t.Contraband then B("BARANG ILEGAL", CL.orange) T(1, CL.orange) end
                if t.NpcDriver then B("SOPIR NPC", CL.grey) end
            end
            if m:GetAttribute("CivParked") == true then parts[#parts + 1] = "PARKIR" lines[#lines + 1] = {"PARKIR", CL.grey} end
            local flat = nm
            if #parts > 0 then flat = nm .. " [" .. table.concat(parts, "|") .. "]" end
            if tcol and not rainbow then col = tcol end
            if HLP.ShowRaw and e.raw and e.raw[1] then flat = flat .. " {" .. e.raw[1] .. "}" lines[#lines + 1] = {"{" .. e.raw[1] .. "}", CL.grey} end
            local ex = {name = title, lines = lines, threat = threat, arrow = threat >= 2}
            local pstr = e.plate and ("Plat/Seri: " .. e.plate .. (e.plateState and (" " .. e.plateState) or "")) or "Plat tidak terbaca"
            if police then ex.sub = (e.subName or "Unit polisi") .. " · " .. pstr ex.subCol = CL.green
            else ex.sub = pstr ex.subCol = e.plate and Color3.fromRGB(235, 235, 245) or CL.grey end
            if occL then
                for i = #occL, 1, -1 do table.insert(lines, 1, {occL[i][1], occL[i][2]}) end
            elseif e.driver then table.insert(lines, 1, {"Sopir: " .. e.driver, CL.grey}) end
            while #lines > 4 do table.remove(lines) end
            local ref = e.ref
            if ref and ref.Parent then
                local sp = ref.AssemblyLinearVelocity.Magnitude * 0.626
                if sp > 1 then ex.speedText = math.floor(sp) .. "mph" end
            end
            if cfg.ThreatChams ~= false and threat >= 2 then ex.cham = tcol end
            if threat >= 2 then noteThreat(dist) end
            render(d, cfg, m, cf, size, nil, col, dist, flat, false, ex)
        end
    end
    X.threatN = cnt.armed + cnt.shooting + cnt.stolen + cnt.bolo
    X.drawHud(cnt)
    updateRadar()
    drawEvidence(camPos)

    local vp = Camera.ViewportSize
    local cx, cy = vp.X / 2, vp.Y / 2
    local segs = {{cx - 12, cy, cx - 4, cy}, {cx + 4, cy, cx + 12, cy}, {cx, cy - 12, cx, cy - 4}, {cx, cy + 4, cx, cy + 12}}
    for i, l in ipairs(cross) do
        l.Visible = M.Crosshair
        if M.Crosshair then l.From = Vector2.new(segs[i][1], segs[i][2]) l.To = Vector2.new(segs[i][3], segs[i][4]) end
    end
    wm.Visible = M.Watermark
    if M.Watermark then
        wm.Text = "DRAXX | " .. math.floor(fps) .. " FPS | " .. #Players:GetPlayers() .. " players"
        wm.Position = Vector2.new(vp.X - 240, 40)
    end
    if M.FOV then Camera.FieldOfView = M.FOVValue end
    if M.Fullbright then
        Lighting.Brightness = 2 Lighting.ClockTime = 14 Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.new(1, 1, 1) Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    end
    if M.TimeOn then Lighting.ClockTime = M.TimeValue end
    if M.NoFog then
        Lighting.FogEnd = 1e9
        local atm = Lighting:FindFirstChildOfClass("Atmosphere")
        if atm then atm.Density = 0 end
    end
    if M.UnlimitedZoom then LP.CameraMaxZoomDistance = 100000 end
end

--// TELEPORT / MOVEMENT HELPERS
X.waypoints = {}
X.flyUp, X.flyDown = false, false
local function myRoot() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end
--// mobil yg lagi dikendarai (Humanoid.SeatPart -> Model yg punya DriveSeat)
function X.myCar()
    local c = LP.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    local seat = h and h.SeatPart
    if not seat then return nil end
    local m = seat:FindFirstAncestorOfClass("Model")
    while m do
        if m:FindFirstChild("DriveSeat") or m:FindFirstChild("Wheels") then return m end
        m = m.Parent and m.Parent:FindFirstAncestorOfClass("Model")
    end
    return seat:FindFirstAncestorOfClass("Model")
end
function X.vecOf(o)
    if typeof(o) == "Vector3" then return o end
    if typeof(o) == "CFrame" then return o.Position end
end
local function tpPos(pos)
    local r = myRoot()
    if not r then return false end
    local car = X.myCar()
    if car and car.Parent then
        -- mobil ikut ke-TP: pindahkan seluruh model, pemain tetap duduk
        local ok = pcall(function()
            local cf = car:GetPivot()
            local target = CFrame.new(pos + Vector3.new(0, 4, 0)) * (cf - cf.Position)
            for _, d in ipairs(car:GetDescendants()) do
                if d:IsA("BasePart") then d.AssemblyLinearVelocity = Vector3.zero d.AssemblyAngularVelocity = Vector3.zero end
            end
            car:PivotTo(target)
        end)
        if ok then return true end
    end
    r.AssemblyLinearVelocity = Vector3.zero
    r.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    return true
end
--// Lokasi kejadian: posisi call hanya ada saat runtime -> dicek dari beberapa sumber, ambil yg terdekat
function X.incidentPos()
    local r = myRoot()
    local origin = r and r.Position or Vector3.zero
    local best, bd, why
    local function offer(pos, tag)
        if not pos or pos.Magnitude < 1 then return end
        local d = (pos - origin).Magnitude
        if d < 25 then return end
        if not bd or d < bd then best, bd, why = pos, d, tag end
    end
    local function offerObj(o, tag)
        local ok, cf = pcall(o.GetPivot, o)
        if ok then offer(cf.Position, tag) end
    end
    local roots = {LP, LP.Character, ReplicatedStorage:FindFirstChild("IncidentState")}
    for _, s in ipairs(roots) do
        if s then
            local objs = {s}
            if s.Name == "IncidentState" then for _, c in ipairs(s:GetChildren()) do objs[#objs + 1] = c end end
            for _, o in ipairs(objs) do
                local ok, at = pcall(o.GetAttributes, o)
                if ok then
                    for k, v in pairs(at) do
                        local nk = tostring(k):lower()
                        if nk:find("pos") or nk:find("loc") or nk:find("target") or nk:find("scene") or nk:find("call") or nk:find("waypoint") then
                            offer(X.vecOf(v), "attr:" .. tostring(k))
                        end
                    end
                end
                for _, c in ipairs(o:GetChildren()) do
                    if c:IsA("Vector3Value") then offer(c.Value, "val:" .. c.Name)
                    elseif c:IsA("CFrameValue") then offer(c.Value.Position, "val:" .. c.Name) end
                end
            end
        end
    end
    for _, n in ipairs({"CallProps", "TowScenes", "PlungeCallCars", "PlungeCallPeople", "TeeterCallCars", "HighwayEndCars", "K9Units"}) do
        local f = Workspace:FindFirstChild(n)
        if f then for _, c in ipairs(f:GetChildren()) do offerObj(c, n) end end
    end
    for m in pairs(Evs) do if m.Parent then offerObj(m, "evidence") end end
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("BillboardGui") or d:IsA("Beam") or d:IsA("Attachment") then
            local n = d.Name:lower()
            if n:find("objective") or n:find("incident") or n:find("callmarker") or n:find("waypoint") or n:find("destination") then
                local par = d.Parent
                if d:IsA("Attachment") then offer(d.WorldPosition, d.Name)
                elseif par and par:IsA("BasePart") then offer(par.Position, d.Name)
                elseif par and par:IsA("Model") then offerObj(par, d.Name) end
            end
        end
    end
    return best, why
end
local function tpPlayer(p)
    local h = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if h and tpPos(h.Position - h.CFrame.LookVector * 3) then notify("TP ke " .. p.DisplayName) else notify("Target tidak ditemukan") end
end
local function nearest(kind)
    local r = myRoot()
    if not r then return end
    local best, bd
    if kind == "Player" then
        for p in pairs(PEnts) do
            local h = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
            if h then local d = (h.Position - r.Position).Magnitude if not bd or d < bd then bd = d best = h.Position end end
        end
    else
        for m, e in pairs(Ents) do
            if e.kind == kind and m.Parent then
                local ok, cf = pcall(m.GetPivot, m)
                if ok then local d = (cf.Position - r.Position).Magnitude if d > 5 and (not bd or d < bd) then bd = d best = cf.Position end end
            end
        end
    end
    return best
end
local function tpNearest(kind)
    local pos = nearest(kind)
    if pos and tpPos(pos) then notify("TP ke " .. kind .. " terdekat") else notify(kind .. " tidak ketemu") end
end
local function rayFrom(x, y)
    local ray = Camera:ViewportPointToRay(x, y)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LP.Character}
    return Workspace:Raycast(ray.Origin, ray.Direction * 5000, params)
end
local function spectate(p)
    local own = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if not p or X.specTarget == p then
        X.specTarget = nil
        if own then Camera.CameraSubject = own end
        notify("Spectate off")
        return
    end
    local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
    if h then X.specTarget = p Camera.CameraSubject = h notify("Spectate " .. p.DisplayName) end
end
local function follow(p)
    if X.followTarget == p then X.followTarget = nil notify("Follow off") else X.followTarget = p notify("Follow " .. p.DisplayName) end
end
function X.flyBtn(txt, y, setter)
    local b = make("TextButton", {Size = UDim2.fromOffset(48, 48), Position = UDim2.new(1, -66, 0.5, y), BackgroundColor3 = C.Panel,
        BackgroundTransparency = 0.1, Text = txt, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.Accent, Visible = false, AutoButtonColor = false}, gui)
    corner(b, 24)
    local st = make("UIStroke", {Color = C.Accent, Thickness = 1.5}, b)
    reg(function(c) b.TextColor3 = c st.Color = c end)
    b.InputBegan:Connect(function(i) if isPress(i) then setter(true) tw(b, {BackgroundTransparency = 0.5}, 0.08) end end)
    b.InputEnded:Connect(function(i) if isPress(i) then setter(false) tw(b, {BackgroundTransparency = 0.1}, 0.1) end end)
    return b
end
X.upBtn = X.flyBtn("UP", -54, function(v) X.flyUp = v end)
X.dnBtn = X.flyBtn("DN", 4, function(v) X.flyDown = v end)
function X.stopFly()
    if X.flyBV then X.flyBV:Destroy() X.flyBV = nil end
    X.upBtn.Visible = false X.dnBtn.Visible = false
    X.flyUp, X.flyDown = false, false
end

--// SPEED HACK. Game sering nimpa WalkSpeed tiap frame (script sprint dll), jadi ada 3 metode:
--//  CFrame    : geser karakter sesuai arah jalan (gak peduli WalkSpeed ditimpa) <- default
--//  Velocity  : set kecepatan horizontal langsung
--//  WalkSpeed : set WalkSpeed di Stepped + Heartbeat + RenderStepped (3x per frame biar susah ditimpa)
function X.speedTick(dt, physics)
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    if not (hum and root) then return end
    if not M.Speed then
        if X.origWS then hum.WalkSpeed = X.origWS X.origWS = nil end
        return
    end
    local mode = M.SpeedMode
    if mode == "WalkSpeed" then
        if not X.origWS then X.origWS = hum.WalkSpeed end
        if hum.WalkSpeed ~= M.SpeedValue then hum.WalkSpeed = M.SpeedValue end
        return
    end
    if X.origWS then hum.WalkSpeed = X.origWS X.origWS = nil end -- ganti metode: balikin WalkSpeed asli
    if not physics or hum.Sit or hum.Health <= 0 or M.Fly then return end
    local md = hum.MoveDirection
    if md.Magnitude < 0.05 then return end
    md = md.Unit
    if mode == "Velocity" then
        local v = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(md.X * M.SpeedValue, v.Y, md.Z * M.SpeedValue)
    else -- CFrame: tambah selisih antara target dan WalkSpeed bawaan game
        local extra = M.SpeedValue - hum.WalkSpeed
        if extra > 0 then root.CFrame = root.CFrame + md * extra * math.min(dt or 0.016, 0.1) end
    end
end

conn(RunService.Heartbeat, function(dt)
    if X.specTarget then
        local h = X.specTarget.Character and X.specTarget.Character:FindFirstChildOfClass("Humanoid")
        if h and Camera.CameraSubject ~= h then Camera.CameraSubject = h end
    end
    if X.followTarget and not X.followTarget.Parent then X.followTarget = nil end
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    if not (hum and root) then return end
    if X.followTarget then
        local h = X.followTarget.Character and X.followTarget.Character:FindFirstChild("HumanoidRootPart")
        if h then root.CFrame = h.CFrame * CFrame.new(0, 0, 4) end
    end
    X.speedTick(dt, true)
    if M.JumpOn then hum.UseJumpPower = true hum.JumpPower = M.JumpValue end
    if M.GravityOn then Workspace.Gravity = M.GravityValue end
    if M.Fly then
        if not X.flyBV or X.flyBV.Parent ~= root then
            if X.flyBV then X.flyBV:Destroy() end
            X.flyBV = make("BodyVelocity", {Name = "DRAXXFly", MaxForce = Vector3.new(1e9, 1e9, 1e9), Velocity = Vector3.zero}, root)
        end
        X.upBtn.Visible = true X.dnBtn.Visible = true
        local md = hum.MoveDirection
        local look = Camera.CFrame.LookVector
        local vel = Vector3.zero
        if md.Magnitude > 0 then
            local flat = Vector3.new(look.X, 0, look.Z)
            local fwd = flat.Magnitude > 0 and md:Dot(flat.Unit) or 0
            vel = md * M.FlySpeed + Vector3.new(0, look.Y * M.FlySpeed * fwd, 0)
        end
        local up = X.flyUp or UIS:IsKeyDown(Enum.KeyCode.E) or UIS:IsKeyDown(Enum.KeyCode.Space)
        local dn = X.flyDown or UIS:IsKeyDown(Enum.KeyCode.Q) or UIS:IsKeyDown(Enum.KeyCode.LeftShift)
        vel = vel + Vector3.new(0, ((up and 1 or 0) - (dn and 1 or 0)) * M.FlySpeed, 0)
        X.flyBV.Velocity = vel
    elseif X.flyBV then X.stopFly() end
end)
conn(RunService.Stepped, function(_, dt)
    if M.Speed and M.SpeedMode == "WalkSpeed" then X.speedTick(dt, false) end
    if M.Noclip and LP.Character then
        for _, p in ipairs(LP.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
    end
end)
conn(UIS.JumpRequest, function()
    if M.InfJump then
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)
conn(LP.Idled, function() if M.AntiAFK then X.VirtualUser:CaptureController() X.VirtualUser:ClickButton2(Vector2.new()) end end)
conn(UIS.InputBegan, function(i, gp)
    if gp or not M.ClickTP then return end
    if i.UserInputType == Enum.UserInputType.MouseButton1 and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
        local res = rayFrom(i.Position.X, i.Position.Y)
        if res then tpPos(res.Position) notify("Click TP") end
    end
end)

--// GAME INFO
local GI = {Name = "loading...", Creator = "-", Ready = false}
task.spawn(function()
    local ok, info = pcall(function() return X.MarketplaceService:GetProductInfo(game.PlaceId) end)
    if ok and info then
        GI.Name = info.Name or game.Name
        GI.Creator = (info.Creator and info.Creator.Name) or "-"
    else
        GI.Name = game.Name ~= "" and game.Name or "tidak bisa diambil"
    end
    GI.Ready = true
end)
local function detectMap()
    for _, n in ipairs({"Map", "map", "MAP", "World", "City", "Town", "Level", "Environment"}) do
        local o = Workspace:FindFirstChild(n)
        if o then return o.Name .. " (" .. o.ClassName .. ")" end
    end
    return GI.Name
end
local function getPing()
    local ok, v = pcall(function() return X.Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
    return ok and (math.floor(v) .. " ms") or "-"
end
task.spawn(function()
    while running do
        task.wait(1)
        if X.titleLbl and X.titleLbl.Parent then
            X.titleLbl.Text = string.format('DRAXX  <font size="11" color="rgb(140,140,165)">v5.5  |  %d fps  |  %s</font>', math.floor(fps + 0.5), getPing())
        end
    end
end)
local function fmtTime(s)
    s = math.floor(s)
    return string.format("%02d:%02d:%02d", math.floor(s / 3600), math.floor(s % 3600 / 60), s % 60)
end

--// CONFIG SAVE/LOAD
local CFG_FILE = "DRAXX_config.json"
local function flat(t)
    local o = {}
    for k, v in pairs(t) do local ty = type(v) if ty == "boolean" or ty == "number" or ty == "string" then o[k] = v end end
    return o
end
local R -- state rhythm (di-define di bawah)
function X.cfgData()
    return {G = flat(G), M = flat(M), Player = flat(S.Player), NPC = flat(S.NPC), Car = flat(S.Car), R = R and flat(R) or nil, H = flat(HLP), K = flat(HK),
        AIM = flat(X.AIM or {}), U = X.getUI and X.getUI() or nil}
end
local function saveCfg(silent)
    if not writefile then if silent ~= true then notify("writefile tidak support") end return end
    local okE, json = pcall(function() return X.HttpService:JSONEncode(X.cfgData()) end)
    local ok = okE and pcall(function() writefile(CFG_FILE, json) end)
    if ok then X.lastSaved = json end
    if silent ~= true then notify(ok and "Config disimpan" or "Gagal simpan") end
end
local function loadCfg(silent)
    if not (readfile and isfile and isfile(CFG_FILE)) then if silent ~= true then notify("Config belum ada") end return false end
    local ok, data = pcall(function() return X.HttpService:JSONDecode(readfile(CFG_FILE)) end)
    if not ok or type(data) ~= "table" then if silent ~= true then notify("Config rusak") end return false end
    local function apply(dst, src) if src and dst then for k, v in pairs(src) do if dst[k] ~= nil and type(dst[k]) == type(v) then dst[k] = v end end end end
    apply(G, data.G) apply(M, data.M) apply(S.Player, data.Player) apply(S.NPC, data.NPC) apply(S.Car, data.Car) apply(R, data.R) apply(HLP, data.H) apply(HK, data.K)
    apply(X.AIM, data.AIM)
    X.AIM.On = false -- auto aim jangan nyala sendiri
    npcKw = parseKw(G.NpcKeywords) rebuildTagKw() evKw = parseKw(HLP.EvKw)
    for _, c in ipairs({S.Player, S.NPC, S.Car}) do pcall(function() X.applyStyle(c) end) end
    X.pendingUI = data.U
    if silent ~= true then notify("Config dimuat (ganti tab buat refresh tampilan)") end
    return true
end

--// ================= PROFIL GAME =================
local PROFILES = {}
local currentProfile
local unload
local loadProfile

--// ---- shared builders ----
local function buildCharTab(T, cfg, title, npc)
    T:Section(title)
    T:Toggle("Enable", cfg, "Enabled")
    T:Segment("Gaya ESP (pilih satu)", cfg, "Style", {"Box", "Biasa", "Modern"}, function() X.applyStyle(cfg) end)
    T:Note("Box = kotak 2D simpel | Biasa = 3D box + teks klasik | Modern = corner box + kartu nama + badge + panah ancaman", 40)
    if npc then
        T:Toggle("Hide Dead NPC", cfg, "HideDead")
        T:Toggle("Tandai NPC bersenjata", cfg, "ShowArmed")
        T:Toggle("Chams otomatis (bersenjata)", cfg, "ArmedChams")
        T:Toggle("Notif NPC bersenjata", cfg, "ArmedAlert")
        T:Input("Keyword NPC", G, "NpcKeywords", function(v) npcKw = parseKw(v) task.spawn(scan) end)
    else
        T:Toggle("Warna hijau kalau terlihat", cfg, "VisCheck")
    end
    T:Section("Info")
    T:Toggle("Name", cfg, "Name") T:Toggle("Health Bar", cfg, "Health") T:Toggle("Health Text", cfg, "HealthText")
    T:Toggle("Distance", cfg, "Distance") T:Toggle("Kecepatan", cfg, "Speed") T:Toggle("Senjata / Tool", cfg, "Tool")
    T:Section("Extras")
    T:Toggle("Tracer", cfg, "Tracer") T:Toggle("Skeleton", cfg, "Skeleton") T:Toggle("Head Dot", cfg, "HeadDot") T:Toggle("Chams", cfg, "Chams")
    T:Toggle("Box Fill", cfg, "Fill")
    T:Section("Lanjutan (override gaya)", true)
    T:Toggle("Garis arah pandang", cfg, "Look") T:Toggle("Panah ancaman (offscreen)", cfg, "Arrow") T:Toggle("Pulse ancaman", cfg, "Pulse")
    T:Toggle("Box Outline", cfg, "Outline")
    T:Colors("Color", cfg, "Color")
    if npc then T:Colors("Armed", cfg, "ArmedColor") end
end

local function debugNPC()
    local lines = {}
    local tracked, drawn, groups, states = 0, 0, {}, {}
    for _, e in pairs(Ents) do
        if e.kind == "NPC" then
            tracked = tracked + 1
            if e.d.shown then drawn = drawn + 1 end
            groups[e.group or "?"] = (groups[e.group or "?"] or 0) + 1
            for k in pairs(e.anim or {}) do states[k] = (states[k] or 0) + 1 end
        end
    end
    local function tbl(t) local o = {} for k, v in pairs(t) do o[#o + 1] = k .. "=" .. v end table.sort(o) return table.concat(o, ", ") end
    table.insert(lines, "STRICT=" .. tostring(X.STRICT) .. " | StreamingEnabled: " .. tostring(Workspace.StreamingEnabled))
    table.insert(lines, "NPC tracked: " .. tracked .. " | drawn: " .. drawn .. " | grup: " .. tbl(groups))
    table.insert(lines, "State animasi aktif: " .. (next(states) and tbl(states) or "(belum ada)"))
    local cars, police = 0, 0
    for _, e in pairs(Ents) do if e.kind == "Car" then cars = cars + 1 if e.sub == "Police" then police = police + 1 end end end
    table.insert(lines, "Car tracked: " .. cars .. " (polisi " .. police .. ")")
    -- kandidat yang TIDAK ke-track: model dgn AnimationController / Humanoid di Workspace
    local n = 0
    for _, v in ipairs(Workspace:GetDescendants()) do
        if (v:IsA("AnimationController") or v:IsA("Humanoid")) and n < 40 then
            local m = v.Parent
            if v:IsA("AnimationController") and m and m.Parent == nil then continue end
            if m and not Ents[m] and not Players:GetPlayerFromCharacter(m) then
                n = n + 1
                table.insert(lines, "TIDAK TRACK: " .. m:GetFullName() .. " [" .. v.ClassName .. "] townsperson=" .. tostring(X.isTownsperson(m)))
            end
        end
    end
    -- sample animasi yg sedang jalan (buat nyocokin nama animasi asli)
    local sn = 0
    for m, e in pairs(Ents) do
        if e.kind == "NPC" and e.animator and sn < 8 then
            local ok, tracks = pcall(e.animator.GetPlayingAnimationTracks, e.animator)
            if ok then
                local names = {}
                for _, tr in ipairs(tracks) do names[#names + 1] = tr.Name .. "/" .. (tr.Animation and tr.Animation.Name or "?") end
                if #names > 0 then sn = sn + 1 table.insert(lines, "ANIM " .. m:GetFullName() .. ": " .. table.concat(names, ", ")) end
            end
        end
    end
    local out = table.concat(lines, "\n")
    copy(out)
    print(out)
end

--// Daftar lokasi (nama diambil dari scan DB 2026-12-06: tempat call / HQ / area) + lokasi live dari objek call
--// Call aktif dibaca dari MDT.Terminal.Screen.Content.Work.CALLS.List (Call*, tiap entri: Title / Place / State / Units)
function X.mdtCalls()
    local out = {}
    local l = LP.PlayerGui:FindFirstChild("MDT")
    for _, nm in ipairs({"Terminal", "Screen", "Content", "Work", "CALLS", "List"}) do l = l and l:FindFirstChild(nm) end
    if not l then return out end
    for _, c in ipairs(l:GetChildren()) do
        if c:IsA("Frame") and c.Name:match("^Call%d*$") then
            local function tx(n) local o = c:FindFirstChild(n) return o and o:IsA("TextLabel") and o.Text or "" end
            local place = tx("Place")
            if place ~= "" then out[#out + 1] = {title = tx("Title"), place = place, state = tx("State"), units = tx("Units")} end
        end
    end
    return out
end
function X.cleanPlace(t)
    t = (t or ""):gsub("<[^>]+>", ""):gsub("%s+[%d%.,]+%s*[MmFf][IiTt]%s*$", "")
    return (t:gsub("^%s+", ""):gsub("%s+$", ""))
end
--// Landmark (nama + koordinat x,z) dari ReplicatedStorage.MapPlusLive.Landmarks (JSON)
function X.landmarks()
    local out = {}
    local sv = ReplicatedStorage:FindFirstChild("MapPlusLive")
    sv = sv and sv:FindFirstChild("Landmarks")
    if not (sv and sv:IsA("StringValue")) then return out end
    local ok, arr = pcall(function() return X.HttpService:JSONDecode(sv.Value) end)
    if ok and type(arr) == "table" then
        for _, it in ipairs(arr) do
            if type(it) == "table" and it.n and it.x and it.z then out[#out + 1] = {n = it.n, x = it.x, z = it.z, k = it.k} end
        end
    end
    table.sort(out, function(a, b) return a.n < b.n end)
    return out
end
function X.groundAt(x, z)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LP.Character}
    for _, y0 in ipairs({40, 400}) do
        local res = Workspace:Raycast(Vector3.new(x, y0, z), Vector3.new(0, -1200, 0), params)
        if res then return res.Position end
    end
    return Vector3.new(x, 10, z)
end
--// cari posisi sebuah nama tempat: landmark persis -> landmark mengandung -> model Workspace (2 level) tak peduli huruf besar/kecil
function X.resolvePlace(text)
    local name = X.cleanPlace(text):lower()
    if name == "" then return nil end
    local lms = X.landmarks()
    for _, l in ipairs(lms) do if l.n:lower() == name then return X.groundAt(l.x, l.z), "landmark" end end
    for _, l in ipairs(lms) do
        local ln = l.n:lower()
        if ln:find(name, 1, true) or name:find(ln, 1, true) then return X.groundAt(l.x, l.z), "landmark~" end
    end
    local function scan(par, depth)
        for _, c in ipairs(par:GetChildren()) do
            if (c:IsA("Model") or c:IsA("Folder")) then
                local cn = c.Name:lower()
                if cn == name or (#name >= 6 and cn:find(name, 1, true)) then return c end
                if depth < 2 then local r = scan(c, depth + 1) if r then return r end end
            end
        end
    end
    local inst = scan(Workspace, 0)
    if inst then return X.placePos(inst), "workspace" end
end
--// target pursuit: BillboardGui PursuitSuspect di PlayerGui punya Adornee = suspek yg dikejar
function X.pursuitTarget()
    for _, g in ipairs(LP.PlayerGui:GetChildren()) do
        if g:IsA("BillboardGui") and g.Name:find("PursuitSuspect", 1, true) and g.Enabled then
            local a = g.Adornee
            if a and a:IsDescendantOf(Workspace) then
                local m = a:IsA("Model") and a or a:FindFirstAncestorOfClass("Model")
                local pos = a:IsA("BasePart") and a.Position or (m and select(2, pcall(m.GetPivot, m)) and m:GetPivot().Position)
                if pos then return m or a, pos end
            end
        end
    end
end
X.PLACES = {
    {"Sarasota PD HQ", "Sarasota PD Headquarters"}, {"FHP HQ (Highway Patrol)", "FHP HQ Draft B"},
    {"Police Marine Unit", "Police Marine Unit"}, {"Motor Pool", "Motor Pool"},
    {"Hotel Marisol", "Hotel Marisol"}, {"Biscayne Lot", "Biscayne Lot"}, {"Bayside Church", "Bayside Church"},
    {"Manatee Bend Park", "Manatee Bend Park"}, {"Bayshore Skate Park", "Bayshore Skate Park"},
    {"Dog Park", "Dog Park"}, {"Downtown Bayfront", "Downtown Bayfront"}, {"Brickell Residences", "Brickell Residences"},
    {"Brisa Bayfront", "Brisa Bayfront"}, {"Brisa Row", "Brisa Row"}, {"Hibiscus Village", "Hibiscus Village"},
    {"Uptown Plaza", "Uptown Plaza"}, {"Spinnaker Center", "Spinnaker Center"}, {"Mango Corner", "Mango Corner"},
    {"Dade County Courthouse", "Dade County Courthouse"}, {"Courthouse Square", "Courthouse Square"},
    {"Proa Residences", "Proa Residences"}, {"The Altura", "The Altura"}, {"Torre Nueve", "Torre Nueve"},
}
X.LIVE = {"Scenes", "CallProps", "TowScenes", "PlungeCallCars", "PlungeCallPeople", "TeeterCallCars", "HighwayEndCars", "K9Units"}
function X.placePos(inst)
    local ok, cf, size = pcall(inst.GetBoundingBox, inst)
    if not ok then
        local ok2, pv = pcall(inst.GetPivot, inst)
        return ok2 and pv.Position or nil
    end
    local base = Vector3.new(cf.Position.X, cf.Position.Y - size.Y / 2, cf.Position.Z)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LP.Character}
    local res = Workspace:Raycast(base + Vector3.new(0, 80, 0), Vector3.new(0, -160, 0), params)
    return res and res.Position or (base + Vector3.new(0, 2, 0))
end
function X.liveList()
    local out = {}
    for _, fn in ipairs(X.LIVE) do
        local f = Workspace:FindFirstChild(fn)
        if f then
            for _, c in ipairs(f:GetChildren()) do
                if c:IsA("Model") or c:IsA("BasePart") then out[#out + 1] = {fn .. " / " .. c.Name, c} end
            end
        end
    end
    local r = myRoot()
    if r then
        table.sort(out, function(a, b)
            local ok1, p1 = pcall(a[2].GetPivot, a[2]) local ok2, p2 = pcall(b[2].GetPivot, b[2])
            if not (ok1 and ok2) then return false end
            return (p1.Position - r.Position).Magnitude < (p2.Position - r.Position).Magnitude
        end)
    end
    return out
end
X.LOC = {q = ""}
function X.buildIncidents(T)
    T:Section("Lokasi Kejadian & Tempat")
    T:Note("Mobil yg lo kendarai ikut ke-TP. CALL = call aktif dari MDT (buka MDT sekali biar terisi). LIVE = objek call di map. Sisanya landmark kota.", 44)
    local list
    local function rebuild()
        if not list then return end
        for _, c in ipairs(list:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local order, q = 0, (X.LOC.q or ""):lower()
        local function head(text)
            order = order + 1
            local h = make("Frame", {Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = order}, list)
            make("TextLabel", {Size = UDim2.new(1, -6, 1, 0), Position = UDim2.fromOffset(4, 0), BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamBold,
                TextSize = 10, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left}, h)
        end
        local shown = 0
        local function row(label, getPos, tag)
            if q ~= "" and not label:lower():find(q, 1, true) then return end
            order, shown = order + 1, shown + 1
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.Item, BorderSizePixel = 0, LayoutOrder = order}, list)
            corner(r, 6)
            if tag then
                local tg = make("TextLabel", {Size = UDim2.fromOffset(38, 16), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = C.Accent, Text = tag,
                    Font = Enum.Font.GothamBold, TextSize = 9, TextColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, r)
                corner(tg, 4)
                reg(function(c) tg.BackgroundColor3 = c end)
            end
            T:Lbl(r, label, UDim2.new(1, tag and -98 or -58, 1, 0), UDim2.fromOffset(tag and 50 or 8, 0))
            T:Small(r, "TP", -42, function()
                local pos = getPos()
                if pos and tpPos(pos) then notify("TP: " .. label) else notify("Lokasi tidak ada / belum ke-load") end
            end)
        end
        local calls = X.mdtCalls()
        head("CALL AKTIF (" .. #calls .. ")")
        for _, c in ipairs(calls) do
            local place = c.place
            row(c.title .. " - " .. X.cleanPlace(place) .. " [" .. c.state .. "]", function()
                local pos = X.resolvePlace(place)
                if not pos then notify("Posisi '" .. X.cleanPlace(place) .. "' tak ketemu; pakai TP KE KEJADIAN TERDEKAT") end
                return pos
            end, "CALL")
        end
        local live = X.liveList()
        head("LIVE DI MAP (" .. #live .. ")")
        for _, it in ipairs(live) do
            local inst = it[2]
            row(it[1], function()
                if not inst.Parent then return nil end
                local ok, pv = pcall(inst.GetPivot, inst)
                return ok and pv.Position or nil
            end, "LIVE")
        end
        head("LANDMARK KOTA")
        for _, l in ipairs(X.landmarks()) do
            row(l.n, function() return X.groundAt(l.x, l.z) end)
        end
        for _, pl in ipairs(X.PLACES) do
            row(pl[1], function()
                local inst = Workspace:FindFirstChild(pl[2], true)
                return inst and X.placePos(inst)
            end)
        end
        if shown == 0 then head("(tidak ada hasil)") end
    end
    T:Input("Cari lokasi", X.LOC, "q", function() rebuild() end)
    T:Button("REFRESH LIST", function() rebuild() notify("List lokasi diperbarui") end, "primary")
    list = T:List()
    rebuild()
end

--// Auto Aim ke target yg lagi dikejar: mobil dgn pursuit aktif, NPC yg lari (kabur) / panik / lawan
X.AIM = {On = false, Range = 250, Smooth = 0.4, Part = "Head", Hold = false, Mode = "Pursuit/BOLO", FOV = 180, ShowFOV = true}
function X.aimPoint(m, e)
    if e.kind == "Car" then
        local r = carRoot(m)
        return r and r.Position
    end
    local pn = X.AIM.Part == "Kaki" and "Legs" or (X.AIM.Part == "Body" and "Body" or "Head")
    local part = m:FindFirstChild(pn) or m:FindFirstChild("Body") or m:FindFirstChild("HumanoidRootPart") or m:FindFirstChildWhichIsA("BasePart")
    if part and X.AIM.Part == "Kaki" and pn == "Legs" then return part.Position - Vector3.new(0, part.Size.Y * 0.25, 0) end
    return part and part.Position
end
--// target valid: suspek pursuit (Adornee PursuitSuspect) / mobil pursuit / tag BOLO; mode "Semua" juga NPC yg lari kabur
function X.isChased(m, e, now, psus)
    if e.kind == "Car" and e.sub == "Police" then return false end
    if m == psus then return true end
    local t = e.tags or {}
    if t.Bolo or t.Pursuit then return true end
    if e.kind == "Car" then return (X.PursuitUntil[m] or 0) > now end
    if X.AIM.Mode ~= "Semua" then return false end
    if t.Arrest or t.Surrender or t.Down or e.inCar then return false end
    local spd = e.spd or 0
    if t.Panic and not (e.armed or t.Fight or t.Attack) then return false end
    return spd > 11 or ((t.Fight or t.Attack) and spd > 3)
end
function X.aimStep()
    local A = X.AIM
    local circ = X.aimCircle
    local vp = Camera.ViewportSize
    if circ then
        circ.Visible = A.On and A.ShowFOV
        if circ.Visible then circ.Position = vp / 2 circ.Radius = A.FOV circ.Color = X.aimTarget and Color3.fromRGB(255, 80, 80) or Color3.fromRGB(255, 255, 255) end
    end
    if not A.On then X.aimTarget = nil return end
    if A.Hold and not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then X.aimTarget = nil return end
    local r = myRoot()
    if not r then return end
    local now = tick()
    local mine = X.myCar()
    local psus = X.pursuitTarget()
    local best, bd, bpos
    local function consider(m, e)
        if m == mine or not m.Parent then return end
        if not X.isChased(m, e, now, psus) then return end
        local pos = X.aimPoint(m, e)
        if not pos or (pos - r.Position).Magnitude > A.Range then return end
        local sp, on = Camera:WorldToViewportPoint(pos)
        if not (on and sp.Z > 0) then return end
        local d = (Vector2.new(sp.X, sp.Y) - vp / 2).Magnitude
        if d > A.FOV then return end
        if m == X.aimTarget then d = d * 0.6 end -- lengket ke target lama biar nggak loncat-loncat
        if not bd or d < bd then bd, best, bpos = d, m, pos end
    end
    for m, e in pairs(Ents) do
        if e.kind == "NPC" or e.kind == "Car" then consider(m, e) end
    end
    X.aimTarget = best
    if bpos then
        local cp = Camera.CFrame.Position
        Camera.CFrame = Camera.CFrame:Lerp(CFrame.lookAt(cp, bpos), math.clamp(A.Smooth, 0.05, 1))
    end
end
function X.aimStart()
    if X.aimBound then return end
    X.aimBound = true
    if not X.aimCircle and Drawing then
        local okc, c = pcall(Drawing.new, "Circle")
        if okc then c.NumSides = 64 c.Thickness = 1 c.Filled = false c.Transparency = 0.8 c.Visible = false X.aimCircle = c end
    end
    RunService:BindToRenderStep("DRAXXAim", Enum.RenderPriority.Camera.Value + 1, function()
        if not running then
            RunService:UnbindFromRenderStep("DRAXXAim") X.aimBound = false return
        end
        pcall(X.aimStep)
    end)
end
function X.buildAim(T)
    T:Section("Auto Aim - Target Dikejar")
    T:Toggle("Auto Aim ke NPC/mobil yg dikejar", X.AIM, "On", function(on) if on then X.aimStart() end end)
    T:Toggle("Hanya saat tahan klik kanan (PC)", X.AIM, "Hold")
    T:Segment("Target", X.AIM, "Mode", {"Pursuit/BOLO", "Semua"})
    T:Segment("Bagian", X.AIM, "Part", {"Head", "Body", "Kaki"})
    T:Toggle("Tampilkan lingkaran FOV", X.AIM, "ShowFOV")
    T:Slider("FOV aim (px)", X.AIM, "FOV", 40, 600, 10)
    T:Slider("Jarak aim (studs)", X.AIM, "Range", 30, 400, 10)
    T:Slider("Kehalusan (kecil = halus)", X.AIM, "Smooth", 0.05, 1, 0.05)
    T:Note("Pursuit/BOLO = HANYA suspek pursuit yg lagi ditandai game (marker SUSPECT) atau yg kena BOLO. Semua = ditambah NPC yg lagi lari/melawan. Hanya target di dalam lingkaran FOV.", 70)
end
local function buildTeleport(T)
    T:Section("Teleport Cepat")
    T:Button("TP KE KEJADIAN TERDEKAT", function()
        local pos, why = X.incidentPos()
        if pos and tpPos(pos) then notify("TP ke kejadian (" .. tostring(why) .. ")")
        else notify("Lokasi kejadian belum ketemu - terima call dulu, atau pakai TP Evidence/Crosshair") end
    end, "primary")
    T:Button("TP NEAREST PLAYER", function() tpNearest("Player") end)
    if S.NPC.Enabled then T:Button("TP NEAREST NPC", function() tpNearest("NPC") end) end
    if S.Car.Enabled then T:Button("TP NEAREST CAR", function() tpNearest("Car") end) end
    T:Button("TP TO CROSSHAIR", function()
        local vp = Camera.ViewportSize
        local res = rayFrom(vp.X / 2, vp.Y / 2)
        if res then tpPos(res.Position) notify("TP ke crosshair") else notify("Tidak ada target") end
    end)
    T:Toggle("Ctrl + Click TP (PC)", M, "ClickTP")
    T:Button("STOP SPECTATE / FOLLOW", function() X.followTarget = nil if X.specTarget then spectate(nil) else notify("Stopped") end end)
    T:Section("Player List")
    local plist = T:List()
    local function rebuild()
        for _, c in ipairs(plist:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local list = Players:GetPlayers()
        table.sort(list, function(a, b) return a.DisplayName:lower() < b.DisplayName:lower() end)
        for _, p in ipairs(list) do
            if p ~= LP then
                local r = make("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.Item, BorderSizePixel = 0}, plist)
                corner(r, 6)
                local img = make("ImageLabel", {Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(5, 5), BackgroundColor3 = C.Item2, Image = headshot(p.UserId), BorderSizePixel = 0}, r)
                corner(img, 12)
                T:Lbl(r, p.DisplayName, UDim2.new(1, -170, 1, 0), UDim2.fromOffset(36, 0))
                T:Small(r, "TP", -118, function() tpPlayer(p) end)
                T:Small(r, "SPEC", -80, function() spectate(p) end)
                T:Small(r, "FLW", -42, function() follow(p) end)
            end
        end
    end
    T:Button("REFRESH PLAYER LIST", function() rebuild() notify("List diperbarui") end)
    rebuild()
    mconn(Players.PlayerAdded, function() task.delay(0.5, rebuild) end)
    mconn(Players.PlayerRemoving, function(p)
        if X.specTarget == p then spectate(nil) end
        if X.followTarget == p then X.followTarget = nil end
        task.delay(0.3, rebuild)
    end)
    T:Section("Waypoints")
    local wlist = T:List()
    local function rebuildWP()
        for _, c in ipairs(wlist:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        for idx, wp in ipairs(X.waypoints) do
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.Item, BorderSizePixel = 0, LayoutOrder = idx}, wlist)
            corner(r, 6)
            T:Lbl(r, wp.name .. string.format("  (%d, %d, %d)", wp.pos.X, wp.pos.Y, wp.pos.Z), UDim2.new(1, -90, 1, 0), UDim2.fromOffset(8, 0))
            T:Small(r, "TP", -78, function() tpPos(wp.pos) notify("TP " .. wp.name) end)
            T:Small(r, "DEL", -40, function() table.remove(X.waypoints, idx) rebuildWP() end)
        end
    end
    T:Button("ADD WAYPOINT (posisi sekarang)", function()
        local r = myRoot()
        if r then table.insert(X.waypoints, {name = "WP" .. (#X.waypoints + 1), pos = r.Position}) rebuildWP() notify("Waypoint ditambah") end
    end)
    rebuildWP()
end


local function nearestEnt(kind)
    local r = myRoot()
    if not r then return end
    local bm, bd
    for m, e in pairs(Ents) do
        if e.kind == kind and m.Parent then
            local ok, cf = pcall(m.GetPivot, m)
            if ok then
                local d = (cf.Position - r.Position).Magnitude
                if not bd or d < bd then bd, bm = d, m end
            end
        end
    end
    return bm, bd
end
local function dumpAttr(kind)
    local m, d = nearestEnt(kind)
    if not m then notify(kind .. " tidak ketemu") return end
    local out = {m:GetFullName() .. " (" .. math.floor(d) .. "m)"}
    local function dumpObj(o, label)
        if not o then return end
        for k, v in pairs(o:GetAttributes()) do out[#out + 1] = label .. " attr " .. k .. " = " .. tostring(v) end
        for _, c in ipairs(o:GetChildren()) do
            if c:IsA("ValueBase") then out[#out + 1] = label .. " value " .. c.Name .. " = " .. tostring(c.Value) end
        end
    end
    dumpObj(m, "model") dumpObj(m:FindFirstChildOfClass("Humanoid"), "hum")
    for i, c in ipairs(m:GetChildren()) do
        if i > 50 then break end
        out[#out + 1] = "child " .. c.Name .. " [" .. c.ClassName .. "]"
    end
    copy(table.concat(out, "\n"))
end
local function dumpPrompts()
    local r = myRoot()
    if not r then return end
    local out, n = {}, 0
    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") and n < 40 then
            local p = v.Parent
            if p and p:IsA("Attachment") then p = p.Parent end
            local pos = p and evPos(p)
            if pos and (pos - r.Position).Magnitude < 80 then
                n = n + 1
                out[#out + 1] = v:GetFullName() .. " | Object=" .. v.ObjectText .. " | Action=" .. v.ActionText
            end
        end
    end
    copy(#out > 0 and table.concat(out, "\n") or "tidak ada prompt dalam 80 studs")
end
--// Scan database cuma isi Workspace/ReplicatedStorage/Lighting, PlayerGui gak ikut. Tombol ini dump daftar GUI biar panel BOLO/MDT ketemu persis.
function X.dumpGui()
    local out = {}
    for _, g in ipairs(LP.PlayerGui:GetChildren()) do
        if g:IsA("ScreenGui") and g ~= gui then
            local labels, sample = 0, {}
            for _, o in ipairs(g:GetDescendants()) do
                if o:IsA("TextLabel") or o:IsA("TextButton") then
                    labels = labels + 1
                    if o.Text ~= "" and #sample < 4 then sample[#sample + 1] = o:GetFullName():sub(#g:GetFullName() + 2) .. "=" .. o.Text:sub(1, 24) end
                end
            end
            out[#out + 1] = g.Name .. " | enabled=" .. tostring(g.Enabled) .. " | text=" .. labels .. " | " .. table.concat(sample, " ; ")
        end
    end
    copy(#out > 0 and table.concat(out, "\n") or "(PlayerGui kosong)")
    notify("PlayerGui di-copy (" .. #out .. " gui)")
end
local function buildHelper()
    local token = modToken
    local T = Win.AddTab("Helper", "helper", 5, "game")
    T:Section("Barang Bukti")
    T:Toggle("Evidence ESP", HLP, "Evidence", function(on) if on then task.spawn(scan) end end)
    T:Slider("Jarak bukti (studs)", HLP, "EvMax", 50, 800, 10)
    T:Input("Keyword bukti", HLP, "EvKw", function(v)
        evKw = parseKw(v)
        EvSeen = setmetatable({}, {__mode = "k"})
        Evs = {}
        task.spawn(scan)
    end)
    T:Button("TP KE BUKTI TERDEKAT", function()
        local r = myRoot()
        if not r then return end
        local bp, bd
        for o in pairs(Evs) do
            local pos = o.Parent and evPos(o)
            if pos then local d = (pos - r.Position).Magnitude if not bd or d < bd then bd, bp = d, pos end end
        end
        if bp then tpPos(bp) notify("TP ke bukti terdekat") else notify("Bukti tidak ketemu") end
    end)
    T:Button("DUMP PROMPT TERDEKAT (copy)", dumpPrompts)
    T:Section("Status NPC dan Mobil")
    T:Toggle("Label status (borgol/tahan/dicari)", HLP, "Tags")
    T:Toggle("Tampilkan atribut mentah", HLP, "ShowRaw")
    T:Input("Kw BORGOL", HK, "Arrest", rebuildTagKw)
    T:Input("Kw TAHAN", HK, "Detain", rebuildTagKw)
    T:Input("Kw MENYERANG", HK, "Attack", rebuildTagKw)
    T:Input("Kw MOBIL DICURI", HK, "Stolen", rebuildTagKw)
    T:Input("Kw MOBIL DICARI", HK, "Search", rebuildTagKw)
    T:Button("DUMP ATRIBUT NPC TERDEKAT", function() dumpAttr("NPC") end)
    T:Button("DUMP ATRIBUT MOBIL TERDEKAT", function() dumpAttr("Car") end)
    X.buildAim(T)
    T:Section("BOLO")
    T:Toggle("Baca teks BOLO dari layar", HLP, "Bolo")
    T:Input("Nama panel BOLO", HLP, "BoloKw")
    local iB = T:Info("Baris BOLO terbaca")
    T:Button("COPY TEKS BOLO", function() copy(boloBlob ~= "" and boloBlob or "(kosong)") end)
    T:Button("DUMP DAFTAR PLAYERGUI (copy)", X.dumpGui)
    T:Note("Status NPC dibaca dari animasi (CuffedIdle, HandsUp, ShotTorso dll), plat mobil dari SurfaceGui Plate. BOLO cuma dibaca dari panel yg namanya mengandung bolo & sedang terlihat; hanya PLAT NOMOR yg dicocokkan. Kalau 0 baris: buka tab BOLO di MDT, lalu DUMP DAFTAR PLAYERGUI dan kirim hasilnya.", 70)
    task.spawn(function()
        while running and token == modToken do
            iB.Text = tostring(boloCount)
            task.wait(0.5)
        end
    end)
end

--// ---- PROFIL: Patrol Sim ----
PROFILES.patrol = {name = "Patrol Sim", match = {"patrol"}, ids = {99890824883215}, build = function()
    X.STRICT = true
    for m, e in pairs(Ents) do removeEnt(m) end -- buang entity hasil deteksi profil lain, scan ulang pakai aturan persis
    G.Enabled = true S.Player.Enabled = true S.NPC.Enabled = true S.Car.Enabled = true
    buildCharTab(Win.AddTab("Player", "player", 1, "game"), S.Player, "Player ESP")
    local tn = Win.AddTab("NPC", "npc", 2, "game")
    buildCharTab(tn, S.NPC, "NPC ESP", true)
    tn:Button("RESCAN NPC + CAR", function() task.spawn(scan) notify("Scanning...") end)
    tn:Button("DEBUG NPC (copy hasil)", debugNPC)
    tn:Note("NPC di map ini model 'Townsperson' tanpa Humanoid (jadi gak ada health bar). Status (BORGOL/MENYERAH/KENA TEMBAK dll) dibaca dari animasi yang lagi main. Kalau StreamingEnabled=true, NPC jauh belum ada di client.", 66)
    local tc = Win.AddTab("Car", "car", 3, "game")
    tc:Section("Car ESP")
    tc:Toggle("Enabled", S.Car, "Enabled")
    tc:Segment("Gaya ESP (pilih satu)", S.Car, "Style", {"Box", "Biasa", "Modern"}, function() X.applyStyle(S.Car) end)
    tc:Section("Info")
    for _, k in ipairs({"Name", "Distance", "Speed", "Flags", "ShowPolice"}) do tc:Toggle(k, S.Car, k) end
    tc:Section("Extras")
    for _, k in ipairs({"Tracer", "Chams", "ThreatChams", "Fill"}) do tc:Toggle(k, S.Car, k) end
    tc:Section("Lanjutan (override gaya)", true)
    for _, k in ipairs({"Arrow", "Pulse", "Outline"}) do tc:Toggle(k, S.Car, k) end
    tc:Colors("Color", S.Car, "Color")
    tc:Colors("Polisi", S.Car, "PoliceColor")
    tc:Button("RESCAN NPC + CAR", function() task.spawn(scan) notify("Scanning...") end)
    tc:Button("DUMP MOBIL TERDEKAT (copy)", X.dumpCar)
    tc:Button("LOG TRAFFIC STOP / PURSUIT (copy)", X.dumpStop)
    tc:Note("Status mobil (CURIAN / EXPIRED / SUSPEND / WARRANT / TANPA ASURANSI) dibaca dari atribut mobil + event Traffic.StopLive/StopEvent/Pursuit. Nama field aslinya baru kelihatan saat game jalan: pas dekat mobil bermasalah, tekan DUMP lalu kirim hasilnya.", 74)
    X.hookRemotes()
    buildHelper()
    buildTeleport(Win.AddTab("Teleport", "teleport", 4, "game"))
    X.buildIncidents(Win.AddTab("Lokasi", "teleport", 6, "game"))
    task.spawn(scan)
end}

--// ---- PROFIL: Universal ----
PROFILES.universal = {name = "Universal", match = {}, ids = {}, build = function()
    X.STRICT = false
    G.Enabled = true S.Player.Enabled = true S.NPC.Enabled = false S.Car.Enabled = false
    buildCharTab(Win.AddTab("Player", "player", 1, "game"), S.Player, "Player ESP")
    local tn = Win.AddTab("NPC", "npc", 2, "game")
    buildCharTab(tn, S.NPC, "NPC ESP", true)
    tn:Button("RESCAN NPC", function() task.spawn(scan) notify("Scanning...") end)
    buildTeleport(Win.AddTab("Teleport", "teleport", 4, "game"))
    X.buildIncidents(Win.AddTab("Lokasi", "teleport", 6, "game"))
end}

--// ---- PROFIL: Rhythm System V3 ----
R = {Enabled = false, Input = "Auto", Lanes = 0, Keys = "", Preset = "Perfect", PerfectPct = 100, GreatPct = 0, GoodPct = 0,
    Offset = 0, HoldNotes = true, HitLine = 0.85, MinSpeed = 40}
local RS = {notes = 0, hits = 0, missed = 0, speed = 0, input = "-", status = "OFF"}

PROFILES.rhythm = {name = "Rhythm System V3", match = {"rhythm system", "rhythm"}, ids = {}, build = function()
    G.Enabled = false
    M.Radar, M.Watermark, M.Crosshair = false, false, false
    local token = modToken
    local PG = LP:WaitForChild("PlayerGui")
    local T = Win.AddTab("Autoplay", "rhythm", 1, "game")

    local noteSigs, notes, laneC, recv, keysByLane = {}, {}, {}, {}, {}
    local dir, hitAlong, diffText, startAt
    local firstSeen, minAlong = {}, math.huge
    local lastNote, learning, lastRow, lastDiff = os.clock(), false, 0, 0

    local function sig(o) return o.ClassName .. ":" .. (o.Name:gsub("%d+", "#")) end
    local function candidate(o)
        if not o:IsA("GuiObject") or o:IsA("ScrollingFrame") or not o.Visible or o:IsDescendantOf(gui) then return false end
        local s, vp = o.AbsoluteSize, Camera.ViewportSize
        return s.X >= 6 and s.Y >= 6 and s.X <= vp.X * 0.4 and s.Y <= vp.Y * 0.4
    end
    local function screenPos(o)
        local p = o.AbsolutePosition + o.AbsoluteSize / 2
        local sg = o:FindFirstAncestorOfClass("ScreenGui")
        if sg and not sg.IgnoreGuiInset then p = p + X.GuiService:GetGuiInset() end
        return p, o.AbsoluteSize
    end
    local function isVertical() return dir and math.abs(dir.Y) >= math.abs(dir.X) end

    ---------------------------------------------------------------- belajar note (tanpa nama)
    local function snapshot()
        local s, n = {}, 0
        for _, o in ipairs(PG:GetDescendants()) do
            n = n + 1
            if n % 2500 == 0 then task.wait() end
            if candidate(o) then s[o] = screenPos(o) end
        end
        return s, os.clock()
    end
    local function learn()
        local a, ta = snapshot()
        task.wait(0.1)
        local b, tb = snapshot()
        local dt = math.max(tb - ta, 0.05)
        local groups = {}
        for o, pb in pairs(b) do
            local pa = a[o]
            if pa then
                local d = pb - pa
                local m = d.Magnitude
                local ratio = math.max(math.abs(d.X), math.abs(d.Y)) / math.max(m, 0.001)
                if m / dt > 60 and m < 400 and ratio > 0.92 then
                    local k = sig(o)
                    local g = groups[k] or {n = 0, v = Vector2.zero}
                    g.n = g.n + 1
                    g.v = g.v + d / dt
                    groups[k] = g
                end
            end
        end
        local bestK, best
        for k, g in pairs(groups) do if not best or g.n > best.n then bestK, best = k, g end end
        if not best then return false end
        local v = best.v
        dir = math.abs(v.Y) >= math.abs(v.X) and Vector2.new(0, v.Y > 0 and 1 or -1) or Vector2.new(v.X > 0 and 1 or -1, 0)
        local avg = best.v:Dot(dir) / best.n
        for k, g in pairs(groups) do
            local gs = g.v:Dot(dir) / g.n
            if k == bestK or (gs > 0 and math.abs(gs - avg) < avg * 0.3) then noteSigs[k] = true end
        end
        return true
    end
    local function addNote(o) if not notes[o] then notes[o] = {} end end
    local function refreshNotes()
        local n = 0
        for _, o in ipairs(PG:GetDescendants()) do
            n = n + 1
            if n % 2500 == 0 then task.wait() end
            if o:IsA("GuiObject") and noteSigs[sig(o)] and not o:IsDescendantOf(gui) then addNote(o) end
        end
    end
    mconn(PG.DescendantAdded, function(o)
        if next(noteSigs) and o:IsA("GuiObject") and noteSigs[sig(o)] then addNote(o) end
    end)

    ---------------------------------------------------------------- baris receptor (jumlah key + hit line + tombol)
    local function toKey(txt)
        txt = tostring(txt):upper():gsub("%s", "")
        if txt == "" then return nil end
        if txt == "SPACE" then return Enum.KeyCode.Space end
        if #txt == 1 then
            local ok, k = pcall(function() return Enum.KeyCode[txt] end)
            if ok then return k end
        end
        return nil
    end
    local function readKey(o)
        local k = toKey(o.Name)
        if k then return k end
        if o:IsA("TextLabel") or o:IsA("TextButton") then k = toKey(o.Text) if k then return k end end
        for _, c in ipairs(o:GetDescendants()) do
            if c:IsA("TextLabel") or c:IsA("TextButton") then k = toKey(c.Text) if k then return k end end
        end
        return nil
    end
    local function findRow()
        if not dir then return false end
        local vertical, vp = isVertical(), Camera.ViewportSize
        local cand, n = {}, 0
        for _, o in ipairs(PG:GetDescendants()) do
            n = n + 1
            if n % 2500 == 0 then task.wait() end
            if candidate(o) and not noteSigs[sig(o)] then
                local p, sz = screenPos(o)
                if sz.X <= vp.X * 0.25 and sz.Y <= vp.Y * 0.25 and p.X > 0 and p.Y > 0 and p.X < vp.X and p.Y < vp.Y then
                    cand[#cand + 1] = {o = o, p = p, al = p:Dot(dir), pp = vertical and p.X or p.Y, w = vertical and sz.X or sz.Y}
                end
            end
        end
        table.sort(cand, function(a, b) return a.al < b.al end)
        local obs = {}
        for _, st in pairs(notes) do if st.prev then obs[#obs + 1] = vertical and st.prev.X or st.prev.Y end end
        if #obs == 0 then return false end
        local bestRow, bestScore
        local i = 1
        while i <= #cand do
            local j = i
            local raw = {cand[i]}
            while j < #cand and cand[j + 1].al - cand[i].al <= 8 do j = j + 1 raw[#raw + 1] = cand[j] end
            i = j + 1
            table.sort(raw, function(a, b) return a.pp < b.pp end)
            local row = {}
            for _, m in ipairs(raw) do
                local last = row[#row]
                if last and math.abs(m.pp - last.pp) < 6 then table.insert(last.alts, m.o)
                else row[#row + 1] = {o = m.o, p = m.p, al = m.al, pp = m.pp, w = m.w, alts = {m.o}} end
            end
            if #row >= 2 and #row <= 12 then
                local w, ok = row[1].w, true
                for _, m in ipairs(row) do if math.abs(m.w - w) > w * 0.35 then ok = false break end end
                if ok then
                    local covered = 0
                    for _, ov in ipairs(obs) do
                        for _, m in ipairs(row) do if math.abs(m.pp - ov) <= math.max(10, m.w * 0.6) then covered = covered + 1 break end end
                    end
                    if covered >= #obs * 0.8 then
                        local score = #row * 10000 + row[1].al
                        if not bestScore or score > bestScore then bestScore, bestRow = score, row end
                    end
                end
            end
        end
        if not bestRow then return false end
        laneC, recv, keysByLane = {}, {}, {}
        local sumAl = 0
        for idx, m in ipairs(bestRow) do
            laneC[idx] = m.pp
            local btn = m.o
            for _, a in ipairs(m.alts) do if a:IsA("GuiButton") then btn = a break end end
            recv[idx] = {o = btn, p = m.p}
            for _, a in ipairs(m.alts) do local k = readKey(a) if k then keysByLane[idx] = k break end end
            sumAl = sumAl + m.al
        end
        hitAlong = sumAl / #bestRow
        return true
    end

    ---------------------------------------------------------------- kunci, akurasi, input
    local DEF = {[1] = {"Space"}, [2] = {"F", "J"}, [3] = {"F", "Space", "J"}, [4] = {"D", "F", "J", "K"}, [5] = {"D", "F", "Space", "J", "K"},
        [6] = {"S", "D", "F", "J", "K", "L"}, [7] = {"S", "D", "F", "Space", "J", "K", "L"}, [8] = {"A", "S", "D", "F", "J", "K", "L", "Semicolon"},
        [9] = {"A", "S", "D", "F", "Space", "J", "K", "L", "Semicolon"}}
    local function kc(name)
        if not name or name == "" then return nil end
        local ok, v = pcall(function() return Enum.KeyCode[name] end)
        return ok and v or nil
    end
    local function laneCount() return R.Lanes > 0 and R.Lanes or #laneC end
    local function keyFor(lane)
        local ov = {}
        for k in tostring(R.Keys):gmatch("[^,%s]+") do ov[#ov + 1] = k end
        return kc(ov[lane]) or keysByLane[lane] or kc((DEF[laneCount()] or {})[lane])
    end
    local function laneIndex(c, width)
        local tol = math.max(10, width * 0.45)
        local bi, bd
        for i, x in ipairs(laneC) do local d = math.abs(x - c) if d <= tol and (not bd or d < bd) then bi, bd = i, d end end
        if bi then return bi end
        if (R.Lanes == 0 or #laneC < R.Lanes) and #laneC < 12 then
            table.insert(laneC, c) table.sort(laneC)
            for i, x in ipairs(laneC) do if x == c then return i end end
        end
        local best, b2
        for i, x in ipairs(laneC) do local d = math.abs(x - c) if not b2 or d < b2 then best, b2 = i, d end end
        return best or 1
    end
    local function roll()
        local r = math.random() * 100
        local p, g, o = R.PerfectPct, R.GreatPct, R.GoodPct
        if r < p then return {off = (math.random() * 2 - 1) * 12}
        elseif r < p + g then return {off = (math.random() * 2 - 1) * 45}
        elseif r < p + g + o then return {off = (math.random() * 2 - 1) * 90} end
        return {miss = true}
    end
    local touchId = 0
    local function press(lane, pos, hold)
        if not X.VIM then return end
        hold = math.max(hold, 0.035)
        local mode, rc = R.Input, recv[lane]
        if mode == "Auto" then
            if UIS.KeyboardEnabled and not UIS.TouchEnabled then mode = "Key"
            elseif rc and rc.o:IsA("GuiButton") and firesignal then mode = "Signal"
            else mode = "Tap" end
        end
        RS.input = mode
        if mode == "Key" then
            local k = keyFor(lane)
            if not k then return end
            X.VIM:SendKeyEvent(true, k, false, game)
            task.delay(hold, function() X.VIM:SendKeyEvent(false, k, false, game) end)
        elseif mode == "Signal" and rc and rc.o:IsA("GuiButton") and firesignal then
            local b = rc.o
            pcall(firesignal, b.MouseButton1Down)
            task.delay(hold, function() pcall(firesignal, b.MouseButton1Up) pcall(firesignal, b.MouseButton1Click) end)
        elseif UIS.TouchEnabled and not UIS.MouseEnabled then
            touchId = touchId % 5 + 1
            local id = touchId
            X.VIM:SendTouchEvent(id, 0, pos.X, pos.Y)
            task.delay(hold, function() X.VIM:SendTouchEvent(id, 2, pos.X, pos.Y) end)
        else
            X.VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
            task.delay(hold, function() X.VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0) end)
        end
    end

    ---------------------------------------------------------------- autoplay per frame
    mconn(RunService.Heartbeat, function()
        if token ~= modToken or not R.Enabled or not dir then return end
        local now, vp, vertical = os.clock(), Camera.ViewportSize, isVertical()
        local nc, sp, spn = 0, 0, 0
        for o, st in pairs(notes) do
            if not o.Parent or not o:IsDescendantOf(PG) then notes[o] = nil continue end
            if not o.Visible or o.AbsoluteSize.X < 2 then st.prev = nil continue end
            local p, sz = screenPos(o)
            if p.X < -50 or p.Y < -50 or p.X > vp.X + 50 or p.Y > vp.Y + 50 then st.prev = nil continue end
            nc = nc + 1
            if st.prev then
                local dt = now - st.t
                if dt > 0.001 then
                    local raw = (p - st.prev) / dt
                    st.v = st.v and st.v:Lerp(raw, 0.5) or raw
                end
            end
            st.prev, st.t = p, now
            local speed = st.v and st.v:Dot(dir) or 0
            if st.done or speed < R.MinSpeed then continue end
            sp, spn = sp + speed, spn + 1
            if not st.born then st.born = now table.insert(firstSeen, now) startAt = startAt or now end
            if not st.plan then st.plan = roll() end
            local along = vertical and sz.Y or sz.X
            if along < minAlong then minAlong = along end
            local isHold = R.HoldNotes and along > 70 and along > minAlong * 1.8
            local lead = isHold and (p + dir * along / 2) or p
            local ready = hitAlong ~= nil or (startAt and now - startAt > 5)
            if not ready then continue end
            local ha = hitAlong
            if not ha then
                if vertical then ha = dir.Y > 0 and vp.Y * R.HitLine or -(vp.Y * (1 - R.HitLine))
                else ha = dir.X > 0 and vp.X * R.HitLine or -(vp.X * (1 - R.HitLine)) end
            end
            local tth = (ha - lead:Dot(dir)) / speed
            if tth < -0.3 then st.done = true RS.missed = RS.missed + 1 continue end
            local late = (R.Offset + (st.plan.off or 0)) / 1000
            if tth <= -late then
                st.done = true
                if st.plan.miss then RS.missed = RS.missed + 1 continue end
                local perp = vertical and p.X or p.Y
                local lane = laneIndex(perp, vertical and sz.X or sz.Y)
                local rc = recv[lane]
                local target = rc and rc.p or (vertical and Vector2.new(perp, ha * dir.Y) or Vector2.new(ha * dir.X, perp))
                press(lane, target, isHold and (along / speed) or 0.04)
                RS.hits = RS.hits + 1
            end
        end
        RS.notes = nc
        RS.speed = spn > 0 and sp / spn or RS.speed
    end)

    ---------------------------------------------------------------- pengelola (belajar, receptor, kesulitan)
    local DIFFW = {"beginner", "easy", "normal", "medium", "hard", "insane", "expert", "extreme", "master", "challenge"}
    local function scanDiff()
        local n = 0
        for _, o in ipairs(PG:GetDescendants()) do
            n = n + 1
            if n % 2500 == 0 then task.wait() end
            if o:IsA("TextLabel") and o.Visible and #o.Text <= 16 and not o:IsDescendantOf(gui) then
                local t = o.Text:lower()
                for _, w in ipairs(DIFFW) do if t:find(w, 1, true) then diffText = o.Text return end end
            end
        end
    end
    local function relearn()
        noteSigs, notes, laneC, recv, keysByLane = {}, {}, {}, {}, {}
        dir, hitAlong, diffText, startAt, firstSeen, minAlong = nil, nil, nil, nil, {}, math.huge
        notify("Deteksi ulang: mainkan lagunya")
    end
    local function dump()
        local out = {"PlaceId " .. game.PlaceId .. " | " .. GI.Name, "dir=" .. tostring(dir) .. " hitAlong=" .. tostring(hitAlong),
            "lanes=" .. table.concat(laneC, ","), "input=" .. RS.input}
        for k in pairs(noteSigs) do out[#out + 1] = "noteSig " .. k end
        for lane, rc in pairs(recv) do out[#out + 1] = "receptor " .. lane .. " " .. rc.o:GetFullName() .. " [" .. rc.o.ClassName .. "] key=" .. tostring(keysByLane[lane]) end
        local i = 0
        for o in pairs(notes) do
            i = i + 1
            if i > 8 then break end
            out[#out + 1] = "note " .. o:GetFullName() .. " size=" .. math.floor(o.AbsoluteSize.X) .. "x" .. math.floor(o.AbsoluteSize.Y)
        end
        for _, sg in ipairs(PG:GetChildren()) do
            if sg:IsA("ScreenGui") and sg ~= gui then out[#out + 1] = "gui " .. sg.Name .. " enabled=" .. tostring(sg.Enabled) .. " desc=" .. #sg:GetDescendants() end
        end
        copy(table.concat(out, "\n"))
    end

    task.spawn(function()
        local lastRefresh = 0
        while running and token == modToken do
            local now = os.clock()
            if not R.Enabled then
                RS.status = "OFF"
            elseif not next(noteSigs) then
                RS.status = "Mendeteksi note... mainkan lagunya"
                if not learning then
                    learning = true
                    pcall(learn)
                    learning = false
                end
            else
                if now - lastRefresh > 1 then lastRefresh = now pcall(refreshNotes) end
                if RS.notes > 0 then
                    lastNote = now
                    RS.status = hitAlong and "Autoplay aktif" or "Mencari hit line..."
                    if not hitAlong and now - lastRow > 1.5 then lastRow = now pcall(findRow) end
                    if now - lastDiff > 8 then lastDiff = now task.spawn(scanDiff) end
                else
                    RS.status = "Menunggu note..."
                    if now - lastNote > 6 and (#laneC > 0 or hitAlong) then
                        laneC, recv, keysByLane, hitAlong, startAt, diffText = {}, {}, {}, nil, nil, nil
                    end
                end
            end
            task.wait(0.35)
        end
    end)

    ---------------------------------------------------------------- UI
    T:Section("Autoplay")
    T:Toggle("Autoplay", R, "Enabled", function(on)
        notify(on and "Autoplay ON - mainkan lagunya" or "Autoplay OFF")
        if on then RS.hits, RS.missed = 0, 0 end
    end)
    local setP, setG, setO
    T:Cycle("Akurasi", R, "Preset", {"Perfect", "Legit", "Custom"}, function(v)
        if v == "Perfect" then setP(100) setG(0) setO(0) R.PerfectPct, R.GreatPct, R.GoodPct = 100, 0, 0
        elseif v == "Legit" then setP(72) setG(20) setO(6) R.PerfectPct, R.GreatPct, R.GoodPct = 72, 20, 6 end
    end)
    setP = T:Slider("Perfect %", R, "PerfectPct", 0, 100, 1, function() R.Preset = "Custom" end)
    setG = T:Slider("Great %", R, "GreatPct", 0, 100, 1, function() R.Preset = "Custom" end)
    setO = T:Slider("Good %", R, "GoodPct", 0, 100, 1, function() R.Preset = "Custom" end)
    T:Slider("Offset (ms, + = telat)", R, "Offset", -250, 250, 1)
    T:Section("Terdeteksi")
    local iKey, iDiff, iSpd, iIn, iSt, iHM = T:Info("Jumlah key"), T:Info("Kesulitan"), T:Info("Kecepatan note"), T:Info("Input"), T:Info("Status"), T:Info("Hit / Miss")
    T:Section("Lanjutan", true)
    T:Cycle("Mode input", R, "Input", {"Auto", "Key", "Signal", "Tap"})
    T:Slider("Paksa jumlah key (0=auto)", R, "Lanes", 0, 9, 1)
    T:Input("Paksa tombol (D,F,J,K)", R, "Keys")
    T:Toggle("Hold notes", R, "HoldNotes")
    T:Slider("Hit line cadangan", R, "HitLine", 0.05, 0.98, 0.01)
    T:Button("DETEKSI ULANG", relearn)
    T:Button("DUMP DIAGNOSA (copy)", dump)
    task.spawn(function()
        while running and token == modToken do
            local nL, now, c = laneCount(), os.clock(), 0
            local keep = {}
            for _, t in ipairs(firstSeen) do if now - t <= 8 then c = c + 1 keep[#keep + 1] = t end end
            firstSeen = keep
            local dens = c / 8
            local label = dens < 1.5 and "Easy" or dens < 3 and "Normal" or dens < 5 and "Hard" or dens < 8 and "Expert" or "Insane"
            if nL > 0 then
                local ks = {}
                for i = 1, nL do local k = keyFor(i) ks[#ks + 1] = k and k.Name or "?" end
                iKey.Text = nL .. "K (" .. table.concat(ks, " ") .. ")"
            else iKey.Text = "-" end
            iDiff.Text = c > 0 and ((diffText and (diffText .. " | ") or "") .. label .. string.format(" (%.1f note/dtk)", dens)) or (diffText or "-")
            iSpd.Text = RS.speed > 0 and (math.floor(RS.speed) .. " px/dtk") or "-"
            iIn.Text = RS.input
            iSt.Text = RS.status
            iHM.Text = RS.hits .. " / " .. RS.missed
            task.wait(0.3)
        end
    end)
end}

--// ---- deteksi game ----
local function detectProfile()
    local t0 = os.clock()
    while not GI.Ready and os.clock() - t0 < 4 do task.wait(0.1) end
    local name = (GI.Name .. " " .. game.Name):lower()
    for _, key in ipairs({"patrol", "rhythm"}) do
        local p = PROFILES[key]
        if table.find(p.ids, game.PlaceId) or table.find(p.ids, game.GameId) then return p end
        for _, m in ipairs(p.match) do if name:find(m, 1, true) then return p end end
    end
    return PROFILES.universal
end

loadProfile = function(p)
    for _, c in ipairs(modConns) do pcall(function() c:Disconnect() end) end
    modConns = {}
    modToken = modToken + 1
    R.Enabled = false
    Win.RemoveGroup("game")
    currentProfile = p
    subLabel.Text = p.name
    p.build()
    for _, n in ipairs({"Visual", "Fly"}) do
        if Win.tabs[n] then Win.tabs[n].btn.Visible = p ~= PROFILES.rhythm end
    end
    for _, o in ipairs({"Player", "Autoplay"}) do if Win.tabs[o] then Win.Select(o) break end end
    notify("Profil: " .. p.name)
end

--// ================= TAB UMUM =================
do
    local pVis = Win.AddTab("Visual", "visual", 20)
    pVis:Section("Radar")
    pVis:Toggle("Radar", M, "Radar")
    pVis:Slider("Ukuran radar", M, "RadarSize", 80, 300, 5)
    pVis:Slider("Jangkauan radar (studs)", M, "RadarRange", 50, 1000, 10)
    pVis:Slider("Posisi X (%)", M, "RadarPosX", 0, 100, 1)
    pVis:Slider("Posisi Y (%)", M, "RadarPosY", 0, 100, 1)
    pVis:Slider("Transparansi latar", M, "RadarAlpha", 0.1, 1, 0.05)
    pVis:Slider("Ukuran titik", M, "RadarDot", 3, 10, 1)
    pVis:Toggle("Putar mengikuti kamera", M, "RadarRotate")
    pVis:Toggle("Geser radar (drag di layar)", M, "RadarDrag")
    pVis:Button("RESET POSISI RADAR", function() M.RadarPosX, M.RadarPosY, M.RadarSize, M.RadarRange = 9, 26, 130, 250 notify("Radar direset (ganti tab buat refresh slider)") end)
    pVis:Section("HUD")
    pVis:Toggle("Crosshair", M, "Crosshair")
    pVis:Toggle("Watermark + FPS", M, "Watermark")
    pVis:Toggle("HUD ancaman (atas layar)", G, "ThreatHUD")
    pVis:Slider("Jarak panah ancaman", G, "ArrowRange", 50, 800, 10)
    pVis:Section("World")
    pVis:Toggle("Custom FOV", M, "FOV", function(on) if not on then Camera.FieldOfView = 70 end end)
    pVis:Slider("FOV Value", M, "FOVValue", 40, 120, 1)
    pVis:Toggle("Fullbright", M, "Fullbright", function(on) if not on then X.restoreLighting() end end)
    pVis:Toggle("No Fog", M, "NoFog", function(on) if not on then X.restoreLighting() end end)
    pVis:Toggle("Custom Time", M, "TimeOn", function(on) if not on then X.restoreLighting() end end)
    pVis:Slider("Time of Day", M, "TimeValue", 0, 24, 0.5)
    pVis:Toggle("Unlimited Zoom", M, "UnlimitedZoom", function(on) if not on then LP.CameraMaxZoomDistance = X.origZoom end end)

    local pFly = Win.AddTab("Fly", "fly", 21)
    pFly:Section("Fly Hack")
    pFly:Toggle("Enable Fly", M, "Fly", function(on) notify(on and "Fly ON (tombol UP/DN muncul)" or "Fly OFF") end)
    pFly:Slider("Fly Speed", M, "FlySpeed", 20, 250, 1)
    pFly:Toggle("Noclip", M, "Noclip")
    pFly:Note("Joystick = arah terbang. Tombol UP/DN di kanan layar = naik/turun. PC: E/Space naik, Q/Shift turun.", 44)

    local pGame = Win.AddTab("Game", "game", 22)
    pGame:Section("Game Info")
    local card = pGame:Raw(64)
    local gicon = make("ImageLabel", {Size = UDim2.fromOffset(52, 52), Position = UDim2.fromOffset(6, 6), BackgroundColor3 = C.Item2, BorderSizePixel = 0,
        Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=150&h=150"}, card)
    corner(gicon, 8)
    local gTitle = make("TextLabel", {Size = UDim2.new(1, -72, 0, 22), Position = UDim2.fromOffset(66, 8), BackgroundTransparency = 1, Text = "...",
        Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, card)
    local gSub = make("TextLabel", {Size = UDim2.new(1, -72, 0, 16), Position = UDim2.fromOffset(66, 32), BackgroundTransparency = 1, Text = "-",
        Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, card)
    local gMap, gPlace, gUni, gJob = pGame:Info("Map"), pGame:Info("Place ID"), pGame:Info("Game ID"), pGame:Info("Job ID")
    local gPl, gPing, gUp = pGame:Info("Players"), pGame:Info("Ping"), pGame:Info("Server Uptime")
    gPlace.Text = tostring(game.PlaceId) gUni.Text = tostring(game.GameId)
    gJob.Text = game.JobId ~= "" and game.JobId or "Studio"
    pGame:Button("COPY JOB ID", function() copy(game.JobId) end)
    pGame:Button("COPY PLACE ID", function() copy(tostring(game.PlaceId)) end)
    pGame:Section("Users in Server")
    local ulist = pGame:List()
    local function rebuildUsers()
        for _, c in ipairs(ulist:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local list = Players:GetPlayers()
        table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
        for _, p in ipairs(list) do
            local r = make("Frame", {Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.Item, BorderSizePixel = 0}, ulist)
            corner(r, 6)
            local img = make("ImageLabel", {Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(5, 5), BackgroundColor3 = C.Item2, Image = headshot(p.UserId), BorderSizePixel = 0}, r)
            corner(img, 16)
            make("TextLabel", {Size = UDim2.new(1, -56, 0, 18), Position = UDim2.fromOffset(44, 4), BackgroundTransparency = 1,
                Text = p.DisplayName .. "  (@" .. p.Name .. ")" .. (p == LP and "  [YOU]" or ""), Font = Enum.Font.GothamMedium, TextSize = 12,
                TextColor3 = p == LP and C.Accent or C.Text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
            make("TextLabel", {Size = UDim2.new(1, -56, 0, 14), Position = UDim2.fromOffset(44, 23), BackgroundTransparency = 1,
                Text = "ID: " .. p.UserId .. "  |  Akun: " .. p.AccountAge .. " hari" .. (p.Team and ("  |  " .. p.Team.Name) or ""),
                Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = C.Dim, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, r)
        end
    end
    pGame:Button("COPY USER LIST", function()
        local out = {}
        for _, p in ipairs(Players:GetPlayers()) do table.insert(out, p.DisplayName .. " (@" .. p.Name .. ") ID:" .. p.UserId) end
        copy(table.concat(out, "\n"))
    end)
    pGame:Button("REFRESH USERS", function() rebuildUsers() notify("User list diperbarui") end)
    rebuildUsers()
    conn(Players.PlayerAdded, function(p)
        if M.JoinNotify then notify("+ " .. p.DisplayName .. " join") end
        task.delay(0.5, rebuildUsers)
    end)
    conn(Players.PlayerRemoving, function(p)
        if M.JoinNotify then notify("- " .. p.DisplayName .. " leave") end
        task.delay(0.3, rebuildUsers)
    end)

    local pCfg = Win.AddTab("Config", "config", 23)
    pCfg:Section("Profil Game")
    local pf = {Profile = "Auto"}
    pCfg:Cycle("Profil", pf, "Profile", {"Auto", "Patrol Sim", "Rhythm System V3", "Universal"}, function(v)
        if v == "Auto" then task.spawn(function() loadProfile(detectProfile()) end)
        elseif v == "Patrol Sim" then loadProfile(PROFILES.patrol)
        elseif v == "Rhythm System V3" then loadProfile(PROFILES.rhythm)
        else loadProfile(PROFILES.universal) end
    end)
    pCfg:Section("ESP Global")
    pCfg:Toggle("Master Switch", G, "Enabled")
    pCfg:Toggle("Team Check (Player)", G, "TeamCheck")
    pCfg:Toggle("Team Color", G, "TeamColor")
    pCfg:Toggle("Rainbow ESP", G, "Rainbow")
    pCfg:Slider("Max Distance", G, "MaxDistance", 100, 5000, 50)
    pCfg:Slider("Text Size", G, "TextSize", 10, 24, 1)
    pCfg:Slider("Line Thickness", G, "Thickness", 1, 5, 1)
    pCfg:Cycle("Tracer Origin", G, "TracerOrigin", {"Bottom", "Center", "Top"})
    pCfg:Section("Config File")
    pCfg:Button("SAVE CONFIG", function() saveCfg() end, "primary")
    pCfg:Button("LOAD CONFIG", function() loadCfg() end)
    pCfg:Note("Auto-save tiap 4 detik kalau ada perubahan, auto-load saat script dijalankan (termasuk posisi window, tombol mengambang, radar).", 44)

    local pMisc = Win.AddTab("Misc", "misc", 24)
    pMisc:Section("Movement")
    pMisc:Toggle("Speed Hack", M, "Speed")
    pMisc:Segment("Metode Speed", M, "SpeedMode", {"CFrame", "Velocity", "WalkSpeed"})
    pMisc:Note("Kalau speed gak jalan, ganti metode. CFrame paling tahan ditimpa game; WalkSpeed bisa ditimpa script game.", 40)
    pMisc:Slider("Kecepatan", M, "SpeedValue", 16, 250, 1)
    pMisc:Toggle("Jump Power", M, "JumpOn", function(on)
        if not on then local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid") if h then h.JumpPower = 50 end end
    end)
    pMisc:Slider("Jump Value", M, "JumpValue", 50, 300, 1)
    pMisc:Toggle("Custom Gravity", M, "GravityOn", function(on) if not on then Workspace.Gravity = X.origGravity end end)
    pMisc:Slider("Gravity", M, "GravityValue", 0, 196, 1)
    pMisc:Toggle("Infinite Jump", M, "InfJump")
    pMisc:Section("Other")
    pMisc:Toggle("Anti AFK", M, "AntiAFK")
    pMisc:Toggle("Join / Leave Notif", M, "JoinNotify")
    pMisc:Button("SERVER HOP", function() notify("Mencari server...") pcall(function() X.TeleportService:Teleport(game.PlaceId, LP) end) end)

    local pTheme = Win.AddTab("Theme", "theme", 25)
    pTheme:Section("Accent Color")
    local tr = pTheme:Raw(74)
    for i, t in ipairs(THEMES) do
        local col, rw = (i - 1) % 4, math.floor((i - 1) / 4)
        local b = make("TextButton", {Size = UDim2.new(0.25, -8, 0, 26), Position = UDim2.new(col * 0.25, 5, 0, 6 + rw * 32), BackgroundColor3 = t[2],
            Text = t[1], Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, BorderSizePixel = 0}, tr)
        corner(b, 6)
        b.MouseEnter:Connect(function() tw(b, {BackgroundTransparency = 0.25}, 0.1) end)
        b.MouseLeave:Connect(function() tw(b, {BackgroundTransparency = 0}, 0.1) end)
        b.MouseButton1Click:Connect(function() setAccent(t[2]) notify("Tema: " .. t[1]) if Win.current then Win.Select(Win.current) end end)
    end
    pTheme:Section("Interface")
    pTheme:Slider("UI Scale", M, "UIScale", 0.6, 1.5, 0.05, function(v) mscale.Scale = v end)
    pTheme:Button("RESET UKURAN WINDOW", function() userSized = false W, H = calcSize() layout(true) end)

    local pInfo = Win.AddTab("Info", "info", 26)
    pInfo:Section("Status")
    local iFps, iPl, iNpc, iNpcD, iCar, iCarD, iPos = pInfo:Info("FPS"), pInfo:Info("Players"), pInfo:Info("NPC tracked"), pInfo:Info("NPC drawn"),
        pInfo:Info("Car tracked"), pInfo:Info("Car drawn"), pInfo:Info("Position")
    pInfo:Section("Actions")
    pInfo:Button("COPY POSITION", function()
        local r = myRoot()
        if r then copy(string.format("%d, %d, %d", r.Position.X, r.Position.Y, r.Position.Z)) end
    end)
    pInfo:Button("REJOIN SERVER", function() X.TeleportService:Teleport(game.PlaceId, LP) end)
    pInfo:Button("UNLOAD DRAXX", function() unload() end)

    task.spawn(function()
        while running do
            local np, nc, npd, ncd = 0, 0, 0, 0
            for _, e in pairs(Ents) do
                if e.kind == "NPC" then np = np + 1 if e.d.shown then npd = npd + 1 end
                else nc = nc + 1 if e.d.shown then ncd = ncd + 1 end end
            end
            local r = myRoot()
            iFps.Text = tostring(math.floor(fps)) iPl.Text = tostring(#Players:GetPlayers())
            iNpc.Text = tostring(np) iNpcD.Text = tostring(npd) iCar.Text = tostring(nc) iCarD.Text = tostring(ncd)
            iPos.Text = r and string.format("%d, %d, %d", r.Position.X, r.Position.Y, r.Position.Z) or "-"
            gTitle.Text = GI.Name gSub.Text = "by " .. GI.Creator gMap.Text = detectMap()
            gPl.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers
            gPing.Text = getPing() gUp.Text = fmtTime(Workspace.DistributedGameTime)
            task.wait(0.5)
        end
    end)
    setAccent(C.Accent)
end

unload = function()
    running = false
    for _, c in ipairs(Conn) do pcall(function() c:Disconnect() end) end
    for _, c in ipairs(modConns) do pcall(function() c:Disconnect() end) end
    modToken = modToken + 1
    R.Enabled = false
    X.stopFly()
    for p in pairs(PEnts) do removePlayer(p) end
    for m in pairs(Ents) do removeEnt(m) end
    for _, l in ipairs(cross) do l:Remove() end
    for _, o in ipairs(X.radarDots) do o:Remove() end
    X.radarBG:Remove() X.radarOut:Remove() X.radarH:Remove() X.radarV:Remove() X.radarSelf:Remove()
    wm:Remove()
    if X.hud then X.killDraw(X.hud) end
    for _, t in ipairs(evText) do t:Remove() end
    evLine:Remove()
    X.restoreLighting()
    Workspace.Gravity = X.origGravity
    LP.CameraMaxZoomDistance = X.origZoom
    local own = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if own then Camera.CameraSubject = own end
    gui:Destroy()
end
if getgenv then getgenv().DRAXX_UNLOAD = unload end

--// INIT
for _, p in ipairs(Players:GetPlayers()) do addPlayer(p) end
conn(Players.PlayerAdded, addPlayer)
conn(Players.PlayerRemoving, removePlayer)
local warned = false
conn(RunService.RenderStepped, function(dt)
    if M.Speed and M.SpeedMode == "WalkSpeed" then pcall(X.speedTick, dt, false) end
    local ok, err = pcall(frame, dt)
    if not ok and not warned then warned = true warn("[DRAXX] " .. tostring(err)) end
end)
conn(Workspace.DescendantAdded, function(v) pcall(consider, v) end)
task.spawn(function()
    while running do
        if S.NPC.Enabled or S.Car.Enabled then scan() end
        task.wait(4)
    end
end)
task.spawn(function()
    while running do
        if HLP.Bolo and currentProfile == PROFILES.patrol then pcall(updateBolo) end
        task.wait(4)
    end
end)
task.spawn(function()
    local id = X.loadLogo()
    if not id then return end
    local s = make("ImageLabel", {Size = UDim2.fromOffset(100, 100), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4),
        BackgroundTransparency = 1, Image = id, ImageColor3 = C.Accent, ImageTransparency = 1, ZIndex = 60}, gui)
    tw(s, {ImageTransparency = 0, Size = UDim2.fromOffset(130, 130)}, 0.5, Enum.EasingStyle.Back)
    task.wait(1.2)
    tw(s, {ImageTransparency = 1}, 0.4)
    task.wait(0.45)
    s:Destroy()
end)
task.spawn(function()
    local loaded = pcall(loadCfg, true) -- setelan terakhir dimuat otomatis SEBELUM menu dibangun
    local p = detectProfile()
    loadProfile(p)
    if X.pendingUI and X.setUI then pcall(X.setUI, X.pendingUI) end
    notify("DRAXX v6.1 | " .. p.name .. (loaded and " | setelan dimuat" or ""))
    -- auto-save: tiap 4 detik, hanya nulis kalau ada yang berubah
    while running do
        task.wait(4)
        local okE, json = pcall(function() return X.HttpService:JSONEncode(X.cfgData()) end)
        if okE and json ~= X.lastSaved then pcall(saveCfg, true) end
    end
end)
