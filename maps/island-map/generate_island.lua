-- generate_island.lua
-- سكربت للتشغيل من Command Bar داخل Roblox Studio
-- سيولّد تضاريس جزيرة، مياه المحيط، منطقة مدينة مبسطة، وشواخص مركبات.

-- تعليمات التشغيل:
-- افتح Roblox Studio -> View -> Command Bar
-- انسخ كامل هذا الملف والصقه في Command Bar ثم اضغط Enter

local Workspace = game:GetService("Workspace")
local Terrain = Workspace:FindFirstChildOfClass("Terrain")

if not Terrain then
    warn("Terrain ليس متاحًا. تأكد من أنك في مكان جديد يدعم Terrain.")
    return
end

-- خيارات قابلة للتعديل
local SIZE = 4096 -- طول وعرض الخريطة (studs)
local STEP = 8    -- دقة الشبكة (كبر = أقل تفاصيل أسرع التنفيذ). جرب 16 أو 32 إن بطأ الجهاز.
local SEA_LEVEL = 0
local MAX_HEIGHT = 180
local center = Vector3.new(0,0,0)

local function island_mask(x, z)
    -- دالة تقرر ما إذا كانت النقطة ضمن حدود الجزيرة
    -- نستخدم شكل بيضاوي مع تشويش طفيف ليشبه الخريطة
    local nx = x / (SIZE*0.5)
    local nz = z / (SIZE*0.5)
    local dist = math.sqrt(nx*nx + nz*nz)
    -- قوس يخلق خليج على الجانب الشمالي
    local bias = 0
    bias = bias + 0.2 * math.sin((x/200))
    local threshold = 1.0 + bias
    return dist <= threshold
end

-- تنظيف مساحة العمل (احذر)
print("Preparing scene: clearing existing Terrain and helper folders...")
Terrain:Clear()

local rootFolder = Workspace:FindFirstChild("_Generated_Island")
if rootFolder then rootFolder:Destroy() end
rootFolder = Instance.new("Folder")
rootFolder.Name = "_Generated_Island"
rootFolder.Parent = Workspace

-- إنشاء شبكة التضاريس
print("Generating terrain (this may take several minutes)...")
local half = SIZE/2
local scale = 2.5 -- مقياس الضجيج

for x = -half, half-STEP, STEP do
    for z = -half, half-STEP, STEP do
        local in_island = island_mask(x,z)
        if in_island then
            local nx = x/(SIZE) * scale
            local nz = z/(SIZE) * scale
            local n = math.noise(nx*1.0, nz*1.0, 0) * 1.0
            local n2 = math.noise(nx*2.0, nz*2.0, 1) * 0.5
            local n3 = math.noise(nx*4.0, nz*4.0, 2) * 0.25
            local height = (n + n2 + n3) * MAX_HEIGHT
            local finalHeight = SEA_LEVEL + height
            if finalHeight < SEA_LEVEL then finalHeight = SEA_LEVEL end

            -- Fill a vertical block approximately for this grid cell
            local pos = Vector3.new(x + STEP/2, finalHeight/2, z + STEP/2)
            local size = Vector3.new(STEP, math.max(1, finalHeight), STEP)
            Terrain:FillBlock(CFrame.new(pos), size, Enum.Material.Grass)
        end
    end
    -- optional yield to avoid freezing Studio UI
    if x % 256 == 0 then
        wait()
    end
end

-- Add beach sand transition near sea level
print("Adding beaches and sand...")
for x = -half, half-STEP, STEP do
    for z = -half, half-STEP, STEP do
        local nx = x/(SIZE) * scale
        local nz = z/(SIZE) * scale
        local dist = math.sqrt((x/half)*(x/half) + (z/half)*(z/half))
        if dist <= 1.05 and dist >= 0.75 then
            local pos = Vector3.new(x + STEP/2, SEA_LEVEL/2 + 1, z + STEP/2)
            local size = Vector3.new(STEP, 3, STEP)
            Terrain:FillBlock(CFrame.new(pos), size, Enum.Material.Sand)
        end
    end
end

-- Add ocean water as large shallow block
print("Adding ocean water...")
local waterDepth = 20
local waterCenter = Vector3.new(0, (SEA_LEVEL - waterDepth)/2, 0)
local waterSize = Vector3.new(SIZE*3, waterDepth, SIZE*3)
Terrain:FillBlock(CFrame.new(waterCenter), waterSize, Enum.Material.Water)

-- Create a flattened city area (downtown)
print("Creating downtown area and roads...")
local cityRadius = 420
local cityCenter = Vector3.new( -200, SEA_LEVEL + 1, -800 )
-- Flatten city ground
for dx = -cityRadius, cityRadius, STEP do
    for dz = -cityRadius, cityRadius, STEP do
        local cx = cityCenter.X + dx
        local cz = cityCenter.Z + dz
        if math.sqrt(dx*dx + dz*dz) <= cityRadius then
            local pos = Vector3.new(cx + STEP/2, SEA_LEVEL/2 + 0.5, cz + STEP/2)
            local size = Vector3.new(STEP, 2, STEP)
            Terrain:FillBlock(CFrame.new(pos), size, Enum.Material.Slate)
        end
    end
end

-- Simple grid roads in downtown
local roadsFolder = Instance.new("Folder")
roadsFolder.Name = "Roads"
roadsFolder.Parent = rootFolder
local roadWidth = 12
for i = -8, 8 do
    local road = Instance.new("Part")
    road.Anchored = true
    road.Size = Vector3.new(roadWidth, 1, cityRadius*2 + 100)
    road.Position = Vector3.new(cityCenter.X + i*40, SEA_LEVEL + 1, cityCenter.Z)
    road.BrickColor = BrickColor.new("Really black")
    road.Parent = roadsFolder
end
for j = -8, 8 do
    local road = Instance.new("Part")
    road.Anchored = true
    road.Size = Vector3.new(cityRadius*2 + 100, 1, roadWidth)
    road.Position = Vector3.new(cityCenter.X, SEA_LEVEL + 1, cityCenter.Z + j*40)
    road.BrickColor = BrickColor.new("Really black")
    road.Parent = roadsFolder
end

-- Create simple blocky buildings in downtown
print("Spawning simple buildings...")
local buildingsFolder = Instance.new("Folder")
buildingsFolder.Name = "Buildings"
buildingsFolder.Parent = rootFolder
for i = -6, 6 do
    for j = -6, 6 do
        if math.random() < 0.8 then
            local bx = cityCenter.X + i*60 + math.random(-8,8)
            local bz = cityCenter.Z + j*60 + math.random(-8,8)
            local height = math.random(12, 80)
            local b = Instance.new("Part")
            b.Anchored = true
            b.Size = Vector3.new( math.random(20,40), height, math.random(20,40) )
            b.Position = Vector3.new(bx, SEA_LEVEL + b.Size.Y/2 + 1, bz)
            b.BrickColor = BrickColor.random()
            b.Parent = buildingsFolder
        end
    end
end

-- Place some docks/harbor area near south-west coast
print("Creating a small harbor...")
local dockBase = Instance.new("Part")
dockBase.Anchored = true
dockBase.Size = Vector3.new(300, 2, 80)
dockBase.Position = Vector3.new(900, SEA_LEVEL + 1, 1400)
dockBase.BrickColor = BrickColor.new("Reddish brown")
dockBase.Parent = rootFolder

-- Load vehicle templates (if file exists in ServerStorage path) or create simple vehicles inline
local success, vehicleModule = pcall(function()
    return require(game:GetService("ServerStorage"):FindFirstChild("vehicle_templates") or error("module missing"))
end)

-- If module not found, create a basic car generator here
local VehicleGen = {}
if not success then
    VehicleGen.create_basic_car = function(name)
        local model = Instance.new("Model")
        model.Name = name or "Vehicle"
        local body = Instance.new("Part")
        body.Name = "Body"
        body.Size = Vector3.new(6, 1.6, 10)
        body.Anchored = false
        body.BrickColor = BrickColor.new("Dark stone grey")
        body.Parent = model
        body.Position = Vector3.new(0,3,0)
        local seat = Instance.new("VehicleSeat")
        seat.Name = "DriverSeat"
        seat.Size = Vector3.new(2,1,2)
        seat.Parent = model
        seat.Position = body.Position + Vector3.new(0,0.9,0)
        seat.Transparency = 1
        seat.Disabled = false
        local offsets = { Vector3.new(2.2, -0.8, 3.5), Vector3.new(-2.2, -0.8, 3.5), Vector3.new(2.2, -0.8, -3.5), Vector3.new(-2.2, -0.8, -3.5) }
        for i, off in ipairs(offsets) do
            local wheel = Instance.new("Part")
            wheel.Name = "Wheel"..i
            wheel.Shape = Enum.PartType.Cylinder
            wheel.Size = Vector3.new(1.2,1.2,1.2)
            wheel.BrickColor = BrickColor.new("Really black")
            wheel.Parent = model
            wheel.Position = body.Position + off
            wheel.Orientation = Vector3.new(0,0,90)
            wheel.CanCollide = true
            local w = Instance.new("WeldConstraint")
            w.Part0 = body
            w.Part1 = wheel
            w.Parent = body
        end
        -- weld seat
        local ws = Instance.new("WeldConstraint")
        ws.Part0 = body
        ws.Part1 = seat
        ws.Parent = body
        model.PrimaryPart = body
        return model
    end
else
    VehicleGen = vehicleModule
end

-- Spawn vehicles on some roads
print("Placing vehicles...")
local vehiclesFolder = Instance.new("Folder")
vehiclesFolder.Name = "Vehicles"
vehiclesFolder.Parent = rootFolder
local placed = 0
for i = -4, 4 do
    local v = VehicleGen.create_basic_car("Car_"..i)
    v.Parent = vehiclesFolder
    local posx = cityCenter.X + i*80
    local posz = cityCenter.Z - cityRadius - 50
    if v.PrimaryPart then
        v:SetPrimaryPartCFrame(CFrame.new(posx, SEA_LEVEL + 3, posz) * CFrame.Angles(0, math.rad(math.random(-180,180)), 0))
    else
        for _, part in ipairs(v:GetChildren()) do
            if part:IsA("BasePart") then
                part.Position = Vector3.new(posx, SEA_LEVEL + 3, posz)
            end
        end
    end
    placed = placed + 1
end

print("Done. You can now Save the Place (File -> Save As...) to get a .rbxlx file.")
print("Folder _Generated_Island contains helpers: Buildings, Roads, Vehicles. Tweak STEP to change detail/performace.")
