local Workspace = game:GetService("Workspace")
local itemsFolder = Workspace:WaitForChild("Items")

-- Configuration
local MODEL_ID = "rbxassetid://110786664301952" 
local MODEL_NAME = "CustomModelAsset"
local TARGET_MODEL_NAME = "Five-seven"
local ATTACH_TARGET_NAME = "Detail" 
local MODEL_SCALE = 1 
local MODEL_OFFSET = CFrame.new(0.0365, -0.074, 0) * CFrame.Angles(0, math.rad(0), 0)

local function weldModelInternally(model)
    local parts = {}
    for _, v in pairs(model:GetDescendants()) do if v:IsA("BasePart") then table.insert(parts, v) end end
    if #parts > 1 then
        local root = model.PrimaryPart or parts[1]
        for _, part in pairs(parts) do
            if part ~= root then
                local weld = Instance.new("WeldConstraint")
                weld.Part0 = root; weld.Part1 = part; weld.Parent = root
            end
        end
        return root
    end
    return model:IsA("BasePart") and model or model:FindFirstChildWhichIsA("BasePart", true)
end

local function processPythonModel(mainModel)
    task.wait(0.5)
    local targetPart = mainModel:FindFirstChild(ATTACH_TARGET_NAME, true)
    
    if targetPart and targetPart:IsA("BasePart") then
        -- Ensure Handle has collision enabled
        targetPart.CanCollide = true
        
        -- 1. PROCESS CUSTOM MODEL
        local customModel = mainModel:FindFirstChild(MODEL_NAME)
        if not customModel then
            local success, objects = pcall(function() return game:GetObjects(MODEL_ID) end)
            if success and objects and #objects > 0 then
                customModel = objects[1]
                customModel.Name = MODEL_NAME
                
                -- Delete Bolt
                local bolt = customModel:FindFirstChild("Bolt", true)
                if bolt then bolt:Destroy() end
                
                -- Scaling and Pivot
                if customModel:IsA("Model") then customModel:ScaleTo(MODEL_SCALE) end
                
                -- Transparency for Custom Model
                for _, p in pairs(customModel:GetDescendants()) do
                    if p:IsA("BasePart") then 
                        p.Anchored = false; p.CanCollide = false; p.Massless = true 
                        if p.Name == "ProjectorSight" and p.Parent and p.Parent.Name == "Base" then
                            p.Transparency = 1
                        else
                            p.Transparency = 0
                        end
                    end
                end
                
                customModel.Parent = mainModel
                local mainPart = weldModelInternally(customModel)
                if mainPart then
                    customModel:PivotTo(targetPart.CFrame * MODEL_OFFSET)
                    local mainWeld = Instance.new("WeldConstraint")
                    mainWeld.Part0 = mainPart; mainWeld.Part1 = targetPart; mainWeld.Parent = mainPart
                end
            end
        end
        
        -- 2. ORIGINAL M1911 CLEANUP
        for _, item in pairs(mainModel:GetDescendants()) do
            if item:IsA("BasePart") and not item:IsDescendantOf(customModel) then
                if item.Name == "SightDot" then
                    for _, sg in pairs(item:GetChildren()) do
                        if sg:IsA("SurfaceGui") then
                            local frame = sg:FindFirstChild("Frame")
                            if frame then frame.Visible = false end
                        end
                    end
                    item.Transparency = 1
                    item.CanCollide = false
                elseif item.Name == "Bolt" or item.Name == "Mag" then
                    item.Transparency = 0
                    item.CanCollide = false
                elseif item.Name == "Collision" or item.Name == ATTACH_TARGET_NAME then
                    -- Enable collision for both the Collision part and the Handle
                    item.Transparency = (item.Name == "Collision") and 1 or item.Transparency
                    item.CanCollide = true
                else
                    item.Transparency = 1
                    item.CanCollide = false
                end
            end
        end
    end
end

itemsFolder.ChildAdded:Connect(function(child) if child.Name == TARGET_MODEL_NAME then processPythonModel(child) end end)
for _, child in pairs(itemsFolder:GetChildren()) do if child.Name == TARGET_MODEL_NAME then processPythonModel(child) end end
