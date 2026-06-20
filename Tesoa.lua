-- ===== НАСТРОЙКИ =====
local GOAL_STAT_NAME = "Goals"
local MONEY_STAT_NAME = "Cash"
local WAIT_AFTER_GOAL = 3
local TELEPORT_DELAY = 2

-- ===== СЛУЖЕБНЫЕ ФУНКЦИИ =====
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local player = Players.LocalPlayer
local placeId = game.PlaceId

local function waitForChild(parent, name)
    local obj = parent:FindFirstChild(name)
    while not obj do
        parent.ChildAdded:Wait()
        obj = parent:FindFirstChild(name)
    end
    return obj
end

-- ===== ВАШ АВТОФАРМ (замените на свой) =====
local function startAutoFarm()
    print("Автофарм запущен")
    repeat wait() until player.Character and player.Character:FindFirstChild("Humanoid")
    local char = player.Character
    local humanoid = char.Humanoid
    while true do
        wait(0.5)
        -- Здесь ваш код фарма (движение, атака и т.д.)
        if not player.Character or player.Character ~= char then
            print("Персонаж пересоздан, перезапуск автофарма...")
            break
        end
    end
    startAutoFarm()
end

-- ===== ОСНОВНАЯ ЛОГИКА ТЕЛЕПОРТА =====
local function setupTeleportOnEmptyGoal()
    local leaderstats = waitForChild(player, "leaderstats")
    local goalStat = waitForChild(leaderstats, GOAL_STAT_NAME)
    local moneyStat = waitForChild(leaderstats, MONEY_STAT_NAME)
    print(">>> Мониторинг голов и денег запущен.")
    local lastGoalValue = goalStat.Value
    goalStat.Changed:Connect(function(newValue)
        if newValue > lastGoalValue then
            print("!!! Гол! Ждём " .. WAIT_AFTER_GOAL .. " сек...")
            local moneyBefore = moneyStat.Value
            wait(WAIT_AFTER_GOAL)
            local moneyAfter = moneyStat.Value
            if moneyAfter == moneyBefore then
                print("!!! Деньги не начислились! Телепорт на другой сервер...")
                wait(TELEPORT_DELAY)
                TeleportService:Teleport(placeId)
            else
                print("OK: деньги +" .. (moneyAfter - moneyBefore))
            end
        end
        lastGoalValue = newValue
    end)
end

-- ===== ЗАПУСК =====
spawn(startAutoFarm)
spawn(setupTeleportOnEmptyGoal)
