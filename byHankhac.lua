local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
local SaveManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/main/Addons/SaveManager.lua"))()
local InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/dawid-scripts/Fluent/main/Addons/InterfaceManager.lua"))()

local Window = Fluent:CreateWindow({
    Title = "Han Khac - Blox Fruit",
    SubTitle = "by Han Khac",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.RightControl -- Nút mặc định để ẩn/hiện
})

-- Biến Global điều khiển
_G.FastAttack = true
_G.KillTrial = false
_G.UseSkill = false
_G.AutoTree = false

local Tabs = {
    Upgrade = Window:AddTab({ Title = "Upgrade", Icon = "trending-up" }),
    Settings = Window:AddTab({ Title = "Settings", Icon = "settings" })
}

-------------------------------------------------------------------
-- LOGIC FAST ATTACK (GIỮ NGUYÊN TỪ YÊU CẦU CỦA BẠN)
-------------------------------------------------------------------
local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local function GetCharacter() return Player.Character end

-- Hàm kiểm tra xem người chơi có đang trong phòng Trial không
local function IsInTrial(targetPlayer)
    -- Kiểm tra vùng không gian hoặc trạng thái trial
    if targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local pos = targetPlayer.Character.HumanoidRootPart.Position
        -- Tọa độ Temple of Time thường ở khoảng cao trên trời
        return pos.Y > 2000 
    end
    return false
end

-------------------------------------------------------------------
-- TAB UPGRADE
-------------------------------------------------------------------

-- 1. Kill Player Trial
Tabs.Upgrade:AddToggle("KillTrial", {Title = "Kill Player Trial", Default = false}):OnChanged(function(Value)
    _G.KillTrial = Value
end)

-- 2. Use Skill & Aimbot
Tabs.Upgrade:AddToggle("UseSkill", {Title = "Use Skill for Kill Player", Default = false}):OnChanged(function(Value)
    _G.UseSkill = Value
end)

-- 3. Teleport Great Tree
Tabs.Upgrade:AddButton({
    Title = "Auto Teleport Great Tree",
    Description = "Bay lên đỉnh cây đại thụ",
    Callback = function()
        local GreatTreePos = Vector3.new(28282, 14891, 102) -- Tọa độ đỉnh cây (Ví dụ)
        Player.Character.HumanoidRootPart.CFrame = CFrame.new(GreatTreePos)
    end
})

-- 4. Auto Race Door
Tabs.Upgrade:AddButton({
    Title = "Auto Race Door",
    Description = "Bay đến cổng tộc hiện tại",
    Callback = function()
        -- Logic tìm cổng dựa trên tộc của người chơi
        local race = Player.Data.Race.Value
        print("Đang bay đến cổng: " .. race)
        -- Thêm tọa độ các cổng tộc tại đây
    end
})

-------------------------------------------------------------------
-- VÒNG LẶP XỬ LÝ CHÍNH (MAIN LOOP)
-------------------------------------------------------------------

task.spawn(function()
    while task.wait() do
        if _G.KillTrial then
            pcall(function()
                for _, v in pairs(Players:GetPlayers()) do
                    if v ~= Player and IsInTrial(v) and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
                        
                        -- Tự động cầm Melee
                        for _, tool in pairs(Player.Backpack:GetChildren()) do
                            if tool:IsA("Tool") and (tool.ToolTip == "Melee") then
                                Player.Character.Humanoid:EquipTool(tool)
                            end
                        end

                        -- Di chuyển sát người chơi (Smooth Follow)
                        local targetPos = v.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
                        Player.Character.HumanoidRootPart.CFrame = targetPos
                        
                        -- Aimbot Skill (Nếu bật)
                        if _G.UseSkill then
                            local VirtualUser = game:GetService("VirtualUser")
                            VirtualUser:CaptureController()
                            VirtualUser:Button1Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
                            -- Kích hoạt phím Z, X, C, V (Ví dụ)
                            game:GetService("VirtualInputManager"):SendKeyEvent(true, "Z", false, game)
                        end
                    end
                end
            end)
        end
    end
end)

-- Tích hợp Fast Attack của bạn vào hệ thống
task.spawn(function()
    _G.FastAttack = true

if _G.FastAttack then
    local _ENV = (getgenv or getrenv or getfenv)()

    local function SafeWaitForChild(parent, childName)
        local success, result = pcall(function()
            return parent:WaitForChild(childName)
        end)
        if not success or not result then
            warn("noooooo: " .. childName)
        end
        return result
    end

    local function WaitChilds(path, ...)
        local last = path
        for _, child in {...} do
            last = last:FindFirstChild(child) or SafeWaitForChild(last, child)
            if not last then break end
        end
        return last
    end

    local VirtualInputManager = game:GetService("VirtualInputManager")
    local CollectionService = game:GetService("CollectionService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local TeleportService = game:GetService("TeleportService")
    local RunService = game:GetService("RunService")
    local Players = game:GetService("Players")
    local Player = Players.LocalPlayer

    if not Player then
        warn("Không tìm thấy người chơi cục bộ.")
        return
    end

    local Remotes = SafeWaitForChild(ReplicatedStorage, "Modules")
    local Net = SafeWaitForChild(Remotes, "Net")
    local RegisterAttack = WaitChilds(Net, "RE/RegisterAttack")
    local RegisterHit = WaitChilds(Net, "RE/RegisterHit")

    if not RegisterAttack or not RegisterHit then
        warn("Không tìm thấy Remote Events.")
        return
    end

    local FastAttack = {
        Distance = 250,
        attackMobs = true,
        attackPlayers = true
    }

    local function IsAlive(character)
        return character and character:FindFirstChild("Humanoid") and character.Humanoid.Health > 0
    end

    local function ProcessEnemies(OthersEnemies, Folder)
        local BasePart = nil
        if not Folder then return end
        for _, Enemy in pairs(Folder:GetChildren()) do
            local Head = Enemy:FindFirstChild("Head")
            if Head and IsAlive(Enemy) and Player:DistanceFromCharacter(Head.Position) < FastAttack.Distance then
                if Enemy ~= Player.Character then
                    table.insert(OthersEnemies, { Enemy, Head })
                    BasePart = Head
                end
            end
        end
        return BasePart
    end

    function FastAttack:Attack(BasePart, OthersEnemies)
        if not BasePart or #OthersEnemies == 0 then return end
        RegisterAttack:FireServer(0)
        RegisterHit:FireServer(BasePart, OthersEnemies)
    end

    function FastAttack:AttackNearest()
        local OthersEnemies = {}
        local Enemies = workspace:FindFirstChild("Enemies")
        local Characters = workspace:FindFirstChild("Characters")
        
        local Part1 = ProcessEnemies(OthersEnemies, Enemies)
        local Part2 = ProcessEnemies(OthersEnemies, Characters)
        
        if #OthersEnemies > 0 then
            self:Attack(Part1 or Part2, OthersEnemies)
        else
            task.wait(0)
        end
    end

    task.spawn(function()
        while task.wait(0) do
            if _G.FastAttack then
                local Character = Player.Character
                if IsAlive(Character) then
                    local Equipped = Character:FindFirstChildOfClass("Tool")
                    if Equipped and Equipped.ToolTip ~= "Gun" then
                        FastAttack:AttackNearest()
                    end
                end
            end
        end
    end)
end)

Window:SelectTab(1)
