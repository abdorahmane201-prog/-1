-- vehicle_templates.lua
-- دوال بسيطة لإنشاء موديلات مركبات متوسطة الحجم (قابلة للقيادة)

local VehicleTemplates = {}

function VehicleTemplates.create_basic_car(name)
    local model = Instance.new("Model")
    model.Name = name or "Vehicle"

    -- Body
    local body = Instance.new("Part")
    body.Name = "Body"
    body.Size = Vector3.new(6, 1.6, 10) -- متوسط الحجم
    body.Position = Vector3.new(0, 3, 0)
    body.Anchored = false
    body.BrickColor = BrickColor.new("Dark stone grey")
    body.Parent = model

    -- VehicleSeat
    local seat = Instance.new("VehicleSeat")
    seat.Name = "DriverSeat"
    seat.Size = Vector3.new(2,1,2)
    seat.Position = body.Position + Vector3.new(0,0.9,0)
    seat.Parent = model
    seat.Disabled = false
    seat.Transparency = 1

    -- Wheels (simple cylinders)
    local offsets = {
        Vector3.new(2.2, -0.8, 3.5),
        Vector3.new(-2.2, -0.8, 3.5),
        Vector3.new(2.2, -0.8, -3.5),
        Vector3.new(-2.2, -0.8, -3.5),
    }
    for i, off in ipairs(offsets) do
        local wheel = Instance.new("Part")
        wheel.Name = "Wheel"..i
        wheel.Shape = Enum.PartType.Cylinder
        wheel.Size = Vector3.new(1.2, 1.2, 1.2)
        wheel.BrickColor = BrickColor.new("Really black")
        wheel.Parent = model
        wheel.Position = body.Position + off
        wheel.Orientation = Vector3.new(0,0,90)
        wheel.CanCollide = true
    end

    -- Weld parts to body
    local function weld(a,b)
        local w = Instance.new("WeldConstraint")
        w.Part0 = a
        w.Part1 = b
        w.Parent = a
    end
    for _, child in ipairs(model:GetChildren()) do
        if child ~= body then
            weld(body, child)
        end
    end

    model.PrimaryPart = body
    return model
end

return VehicleTemplates
