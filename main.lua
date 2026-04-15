-- ============================================================
--   Be a Lucky Block  |  WindUI Edition
--   by vvzbxbbb (Orange)
-- ============================================================

local RunService = game:GetService("RunService")

local WindUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"
))()

WindUI:SetTheme("Dark")

-- ── Shared state ────────────────────────────────────────────
local baseNum = 15
local base    = "base" .. baseNum

-- Helper: check if a value exists in a WindUI multi-dropdown result (array)
local function inList(tbl, val)
    for _, v in ipairs(tbl) do
        if v == val then return true end
    end
    return false
end

-- ── Window ──────────────────────────────────────────────────
local VALID_KEY = "safasijfh2jofhnhoahoe"

local Window = WindUI:CreateWindow({
    Title      = "Be a Lucky Block",
    Author     = "by vvzbxbbb (Orange)",
    Icon       = "solar:confetti-bold-duotone",
    Theme      = "Dark",
    NewElements = true,
    Transparent = true,
    Acrylic    = true,
    ToggleKey  = Enum.KeyCode.LeftControl,

    KeySystem = {
        Title       = "Key System",
        Description = "Enter the correct key to continue.",

        KeyValidator = function(key)
            -- normalize input (removes accidental spaces)
            key = tostring(key or ""):gsub("%s+", "")

            if key == VALID_KEY then
                return true, "Access granted"
            end

            return false, "Invalid key"
        end,
    },
})

local function Sell()
    local player    = game:GetService("Players").LocalPlayer
    local character = player.Character or player.CharacterAdded:Wait()
    local tool      = character:FindFirstChildOfClass("Tool")
    if not tool then
        WindUI:Notify({ Title = "ERROR!", Content = "Equip the Brainrot you want to sell.", Duration = 5 })
        return
    end
    local entityId = tool:GetAttribute("EntityId")
    if not entityId then return end
    game:GetService("ReplicatedStorage")
        :WaitForChild("Packages"):WaitForChild("_Index")
        :WaitForChild("sleitnick_knit@1.7.0"):WaitForChild("knit")
        :WaitForChild("Services"):WaitForChild("InventoryService")
        :WaitForChild("RF"):WaitForChild("SellBrainrot")
        :InvokeServer(entityId)
    WindUI:Notify({ Title = "SOLD!", Content = "Sold: " .. tool.Name, Duration = 5 })
end

-- ── Tabs ────────────────────────────────────────────────────
local Tabs = {
    Misc     = Window:Tab({ Title = "Misc",     Icon = "solar:settings-bold-duotone"       }),
    Upgrades = Window:Tab({ Title = "Upgrades", Icon = "solar:rocket-bold-duotone"         }),
    Farm     = Window:Tab({ Title = "Farm",     Icon = "solar:leaf-bold-duotone"           }),
    Sell     = Window:Tab({ Title = "Sell",     Icon = "solar:wallet-bold-duotone"         }),
    Speed    = Window:Tab({ Title = "Speed",    Icon = "solar:bolt-bold-duotone"           }),
    Webhook  = Window:Tab({ Title = "Webhook",  Icon = "solar:link-bold-duotone"           }),
    Pick     = Window:Tab({ Title = "OP!!",     Icon = "solar:crown-bold-duotone"          }),
}

Tabs.Misc:Select()

-- ============================================================
--   MISC TAB
-- ============================================================

-- Auto Claim Playtime Rewards
do
    local RS = game:GetService("ReplicatedStorage")
    local claimGift = RS:WaitForChild("Packages"):WaitForChild("_Index")
        :WaitForChild("sleitnick_knit@1.7.0"):WaitForChild("knit")
        :WaitForChild("Services"):WaitForChild("PlaytimeRewardService")
        :WaitForChild("RF"):WaitForChild("ClaimGift")
    local running = false
    Tabs.Misc:Toggle({
        Title = "Auto Claim Playtime Rewards",
        Value = false,
        Callback = function(state)
            running = state
            if not state then return end
            task.spawn(function()
                while running do
                    for reward = 1, 12 do
                        if not running then break end
                        pcall(function() claimGift:InvokeServer(reward) end)
                        task.wait(0.25)
                    end
                    task.wait(1)
                end
            end)
        end
    })
end

-- Auto Claim Event Pass Rewards
do
    local RS = game:GetService("ReplicatedStorage")
    local player = game:GetService("Players").LocalPlayer
    local claim = RS:WaitForChild("Packages"):WaitForChild("_Index")
        :WaitForChild("sleitnick_knit@1.7.0"):WaitForChild("knit")
        :WaitForChild("Services"):WaitForChild("SeasonPassService")
        :WaitForChild("RF"):WaitForChild("ClaimPassReward")
    local running = false
    Tabs.Misc:Toggle({
        Title = "Auto Claim Event Pass Rewards",
        Value = false,
        Callback = function(state)
            running = state
            if not state then return end
            task.spawn(function()
                while running do
                    local gui = player:WaitForChild("PlayerGui")
                        :WaitForChild("Windows"):WaitForChild("Event")
                        :WaitForChild("Frame"):WaitForChild("Frame")
                        :WaitForChild("Windows"):WaitForChild("Pass")
                        :WaitForChild("Main"):WaitForChild("ScrollingFrame")
                    for i = 1, 10 do
                        if not running then break end
                        local item = gui:FindFirstChild(tostring(i))
                        if item and item:FindFirstChild("Frame") and item.Frame:FindFirstChild("Free") then
                            local free    = item.Frame.Free
                            local locked  = free:FindFirstChild("Locked")
                            local claimed = free:FindFirstChild("Claimed")
                            while running and locked and locked.Visible do task.wait(0.2) end
                            if running and claimed and claimed.Visible then continue end
                            if running and locked and not locked.Visible then
                                pcall(function() claim:InvokeServer("Free", i) end)
                            end
                        end
                    end
                    task.wait(0.5)
                end
            end)
        end
    })
end

-- Redeem All Codes
do
    local RS = game:GetService("ReplicatedStorage")
    local redeem = RS:WaitForChild("Packages"):WaitForChild("_Index")
        :WaitForChild("sleitnick_knit@1.7.0"):WaitForChild("knit")
        :WaitForChild("Services"):WaitForChild("CodesService")
        :WaitForChild("RF"):WaitForChild("RedeemCode")
    
    local codes = { 
        "release", 
        "DEVIL", 
        "ZEUS", 
        "GOD", 
        "EASTER" 
    }

    Tabs.Misc:Button({
        Title = "Redeem All Codes",
        Desc  = "Attempts to redeem all known codes",
        Callback = function()
            for _, code in ipairs(codes) do
                pcall(function() redeem:InvokeServer(code) end)
                task.wait(1)
            end
            WindUI:Notify({ Title = "Done!", Content = "All codes attempted.", Duration = 3 })
        end
    })
end

-- Auto Buy Best Luckyblock
do
    local RS     = game:GetService("ReplicatedStorage")
    local player = game:GetService("Players").LocalPlayer
    local buy    = RS:WaitForChild("Packages"):WaitForChild("_Index")
        :WaitForChild("sleitnick_knit@1.7.0"):WaitForChild("knit")
        :WaitForChild("Services"):WaitForChild("SkinService")
        :WaitForChild("RF"):WaitForChild("BuySkin")
    local skins = {
        "prestige_mogging_luckyblock","mogging_luckyblock","twoface_luckyblock",
        "colossus _luckyblock","inferno_luckyblock","divine_luckyblock",
        "spirit_luckyblock","cyborg_luckyblock","void_luckyblock",
        "gliched_luckyblock","lava_luckyblock","freezy_luckyblock","fairy_luckyblock",
    }
    local sfx = {K=1e3,M=1e6,B=1e9,T=1e12,Qa=1e15,Qi=1e18,Sx=1e21,Sp=1e24,Oc=1e27,No=1e30,Dc=1e33}
    local function parseCash(text)
        text = text:gsub("%$",""):gsub(",",""):gsub("%s+","")
        local num = tonumber(text:match("[%d%.]+"))
        local suf = text:match("%a+")
        if not num then return 0 end
        if suf and sfx[suf] then return num * sfx[suf] end
        return num
    end
    local running = false
    Tabs.Misc:Toggle({
        Title = "Auto Buy Best Luckyblock",
        Value = false,
        Callback = function(state)
            running = state
            if not state then return end
            task.spawn(function()
                while running do
                    local gui = player.PlayerGui:FindFirstChild("Windows")
                    if not gui then task.wait(1) continue end
                    local ps = gui:FindFirstChild("PickaxeShop")
                    if not ps then task.wait(1) continue end
                    local sc = ps:FindFirstChild("ShopContainer")
                    if not sc then task.wait(1) continue end
                    local sf = sc:FindFirstChild("ScrollingFrame")
                    if not sf then task.wait(1) continue end
                    local cash = player.leaderstats.Cash.Value
                    local bestSkin, bestPrice = nil, 0
                    for i = 1, #skins do
                        local name = skins[i]
                        local item = sf:FindFirstChild(name)
                        if item then
                            local main = item:FindFirstChild("Main")
                            if main then
                                local buyF = main:FindFirstChild("Buy")
                                if buyF then
                                    local btn = buyF:FindFirstChild("BuyButton")
                                    if btn and btn.Visible then
                                        local cl = btn:FindFirstChild("Cash")
                                        if cl then
                                            local price = parseCash(cl.Text)
                                            if cash >= price and price > bestPrice then
                                                bestSkin  = name
                                                bestPrice = price
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                    if bestSkin then pcall(function() buy:InvokeServer(bestSkin) end) end
                    task.wait(0.5)
                end
            end)
        end
    })
end

-- Sell Held Brainrot
Tabs.Misc:Button({
    Title = "Sell Held Brainrot",
    Desc  = "Sells the Brainrot you are currently holding",
    Callback = function()
        WindUI:Popup({
            Title   = "Confirm Sale",
            Icon    = "solar:dollar-minimalistic-bold",
            Content = "Are you sure you want to sell your held Brainrot?",
            Buttons = {
                {
                    Title    = "Confirm",
                    Variant  = "Primary",
                    Callback = function()
                        Sell()
                    end
                },
                { Title = "Cancel", Callback = function() end },
            }
        })
    end
})

-- Pickup All Your Brainrots
Tabs.Misc:Button({
    Title = "Pickup All Your Brainrots",
    Desc  = "Collects all Brainrots from your plot",
    Callback = function()
        WindUI:Popup({
            Title   = "Confirm Pickup",
            Icon    = "solar:bag-bold",
            Content = "Pick up all Brainrots from your plot?",
            Buttons = {
                {
                    Title    = "Confirm",
                    Variant  = "Primary",
                    Callback = function()
                        local player   = game:GetService("Players").LocalPlayer
                        local username = player.Name
                        local plotsFolder = workspace:WaitForChild("Plots")
                        local myPlot
                        for i = 1, 5 do
                            local plot = plotsFolder:FindFirstChild(tostring(i))
                            if plot and plot:FindFirstChild(tostring(i)) then
                                local inner = plot[tostring(i)]
                                for _, v in pairs(inner:GetDescendants()) do
                                    if v:IsA("BillboardGui") and string.find(v.Name, username) then
                                        myPlot = inner
                                        break
                                    end
                                end
                            end
                            if myPlot then break end
                        end
                        if not myPlot then return end
                        local containers = myPlot:FindFirstChild("Containers")
                        if not containers then return end
                        for i = 1, 30 do
                            local cf = containers:FindFirstChild(tostring(i))
                            if cf and cf:FindFirstChild(tostring(i)) then
                                local container = cf[tostring(i)]
                                local innerModel = container:FindFirstChild("InnerModel")
                                if innerModel and #innerModel:GetChildren() > 0 then
                                    game:GetService("ReplicatedStorage")
                                        :WaitForChild("Packages"):WaitForChild("_Index")
                                        :WaitForChild("sleitnick_knit@1.7.0"):WaitForChild("knit")
                                        :WaitForChild("Services"):WaitForChild("ContainerService")
                                        :WaitForChild("RF"):WaitForChild("PickupBrainrot")
                                        :InvokeServer(tostring(i))
                                    task.wait(0.1)
                                end
                            end
                        end
                        WindUI:Notify({ Title = "Done!", Content = "Picked up all Brainrots.", Duration = 5 })
                    end
                },
                { Title = "Cancel", Callback = function() end },
            }
        })
    end
})

-- ============================================================
--   UPGRADES TAB
-- ============================================================

Tabs.Upgrades:Section({ Title = "Speed Upgrades" })

do
    local RS = game:GetService("ReplicatedStorage")
    local upgrade = RS:WaitForChild("Packages"):WaitForChild("_Index")
        :WaitForChild("sleitnick_knit@1.7.0"):WaitForChild("knit")
        :WaitForChild("Services"):WaitForChild("UpgradesService")
        :WaitForChild("RF"):WaitForChild("Upgrade")

    local amount    = 1
    local delayTime = 0
    local running   = false

    Tabs.Upgrades:Input({
        Title       = "Speed Amount",
        Desc        = "Number of speed levels to upgrade per tick",
        Value       = "1",
        Placeholder = "Enter a number",
        Callback    = function(val)
            amount = tonumber(val) or 1
        end
    })

    Tabs.Upgrades:Slider({
        Title = "Upgrade Interval (s)",
        Desc  = "Delay between each upgrade tick",
        Step  = 0.1,
        Value = { Min = 0, Max = 5, Default = 0.5 },
        Callback = function(val)
            delayTime = val
        end
    })

    Tabs.Upgrades:Toggle({
        Title = "Auto Upgrade Speed",
        Value = false,
        Callback = function(state)
            running = state
            if not state then return end
            task.spawn(function()
                while running do
                    pcall(function() upgrade:InvokeServer("MovementSpeed", amount) end)
                    task.wait(delayTime)
                end
            end)
        end
    })
end

Tabs.Upgrades:Section({ Title = "Brainrot Upgrades" })

do
    local upgradeRunning = false
    local upgradeLevel   = 3

    Tabs.Upgrades:Slider({
        Title = "Max Upgrade Level",
        Desc  = "Target level cap for Auto Upgrade Brainrots",
        Step  = 1,
        Value = { Min = 1, Max = 50, Default = 3 },
        Callback = function(val)
            upgradeLevel = val
        end
    })

    local remote = game:GetService("ReplicatedStorage")
        :WaitForChild("Packages"):WaitForChild("_Index")
        :WaitForChild("sleitnick_knit@1.7.0"):WaitForChild("knit")
        :WaitForChild("Services"):WaitForChild("ContainerService")
        :WaitForChild("RF"):WaitForChild("UpgradeBrainrot")

    local function getMyPlotNumbers()
        local plots = workspace:FindFirstChild("Plots")
        if not plots then return nil, nil end
        for i = 1, 5 do
            for j = 1, 5 do
                local row  = plots:FindFirstChild(tostring(i))
                local plot = row and row:FindFirstChild(tostring(j))
                if plot then
                    for _, obj in ipairs(plot:GetChildren()) do
                        if obj:IsA("BillboardGui") and obj.Name:find(game.Players.LocalPlayer.Name) then
                            return tostring(i), tostring(j)
                        end
                    end
                end
            end
        end
        return nil, nil
    end

    local function runUpgrades()
        local pi, pj = getMyPlotNumbers()
        if not pi or not pj then return end
        local containers = workspace.Plots[pi][pj]:FindFirstChild("Containers")
        if not containers then return end
        while upgradeRunning do
            local anyUpgraded = false
            for i = 1, 30 do
                if not upgradeRunning then return end
                local cs = containers:FindFirstChild(tostring(i))
                if not cs then continue end
                for j = 1, 30 do
                    if not upgradeRunning then return end
                    local slot = cs:FindFirstChild(tostring(j))
                    if not slot then continue end
                    local im = slot:FindFirstChild("InnerModel")
                    if not im then continue end
                    local br = im:FindFirstChildWhichIsA("Model")
                    if not br then continue end
                    local level = br:GetAttribute("BrainrotLevel")
                    if not level then continue end
                    if level < upgradeLevel then
                        pcall(function() remote:InvokeServer(tostring(i)) end)
                        anyUpgraded = true
                    end
                end
            end
            if not anyUpgraded then task.wait(1) end
        end
    end

    Tabs.Upgrades:Toggle({
        Title = "Auto Upgrade Brainrots",
        Value = false,
        Callback = function(state)
            upgradeRunning = state
            if state then task.spawn(runUpgrades) end
        end
    })
end

-- ============================================================
--   FARM TAB
-- ============================================================

-- Auto Rebirth
do
    local RS = game:GetService("ReplicatedStorage")
    local rebirth = RS:WaitForChild("Packages"):WaitForChild("_Index")
        :WaitForChild("sleitnick_knit@1.7.0"):WaitForChild("knit")
        :WaitForChild("Services"):WaitForChild("RebirthService")
        :WaitForChild("RF"):WaitForChild("Rebirth")
    local running = false
    Tabs.Farm:Toggle({
        Title = "Auto Rebirth",
        Value = false,
        Callback = function(state)
            running = state
            if not state then return end
            task.spawn(function()
                while running do
                    pcall(function() rebirth:InvokeServer() end)
                    task.wait(1)
                end
            end)
        end
    })
end

-- Remove Bad Boss Touch Detectors
do
    local storedParts = {}
    local folder      = workspace:WaitForChild("BossTouchDetectors")
    Tabs.Farm:Toggle({
        Title = "Remove Bad Boss Touch Detectors",
        Desc  = "Only the last boss can capture you",
        Value = false,
        Callback = function(state)
            if state then
                storedParts = {}
                for _, obj in ipairs(folder:GetChildren()) do
                    if obj.Name ~= base then
                        table.insert(storedParts, obj)
                        obj.Parent = nil
                    end
                end
            else
                for _, obj in ipairs(storedParts) do
                    if obj then obj.Parent = folder end
                end
                storedParts = {}
            end
        end
    })
end

-- Teleport to End
Tabs.Farm:Button({
    Title = "Teleport to End",
    Desc  = "Teleports running model to the collect zone",
    Callback = function()
        local modelsFolder = workspace:WaitForChild("RunningModels")
        local target       = workspace:WaitForChild("CollectZones"):WaitForChild(base)
        local targetCFrame = target.CFrame * CFrame.new(0, -5, 0)
        for _, obj in ipairs(modelsFolder:GetChildren()) do
            if obj:IsA("Model") then
                if obj.PrimaryPart then
                    obj:SetPrimaryPartCFrame(targetCFrame)
                else
                    local part = obj:FindFirstChildWhichIsA("BasePart")
                    if part then part.CFrame = targetCFrame end
                end
            elseif obj:IsA("BasePart") then
                obj.CFrame = targetCFrame
            end
        end
    end
})

Tabs.Farm:Section({ Title = "Quests" })

-- Auto Complete BP Quests
do
    local LocalPlayer  = game:GetService("Players").LocalPlayer
    local questRunning = false

    local function getQuestFrame(questType)
        local gui  = LocalPlayer.PlayerGui
        local sf   = gui.Windows.Event.Frame.Frame.Windows.Quests.Frame.ScrollingFrame
        if questType == "Daily" then
            return sf.DailyQuests.Frame.Frame.Frame
        else
            return sf.HourlyQuests.Frame.Frame.Frame
        end
    end

    local function getUnclaimedQuests()
        local quests = {}
        for _, questType in ipairs({"Hourly","Daily"}) do
            local frame = getQuestFrame(questType)
            if frame then
                for _, child in ipairs(frame:GetChildren()) do
                    local claimed = child:FindFirstChild("Claimed")
                    local title   = child:FindFirstChild("Title")
                    if claimed and title and not claimed.Visible then
                        table.insert(quests, { claimed = claimed, text = title.Text })
                    end
                end
            end
        end
        return quests
    end

    local function getMyPlotNumbers()
        local plots = workspace:FindFirstChild("Plots")
        if not plots then return nil, nil end
        for i = 1, 5 do
            for j = 1, 5 do
                local row  = plots:FindFirstChild(tostring(i))
                local plot = row and row:FindFirstChild(tostring(j))
                if plot then
                    for _, obj in ipairs(plot:GetChildren()) do
                        if obj:IsA("BillboardGui") and obj.Name:find(LocalPlayer.Name) then
                            return tostring(i), tostring(j)
                        end
                    end
                end
            end
        end
        return nil, nil
    end

    local function farmLoop(claimedButton)
        local modelsFolder = workspace:WaitForChild("RunningModels")
        local target       = workspace:WaitForChild("CollectZones"):WaitForChild(base)
        while questRunning and not claimedButton.Visible do
            local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local root      = character:WaitForChild("HumanoidRootPart")
            local humanoid  = character:WaitForChild("Humanoid")
            root.CFrame     = CFrame.new(715, 39, -2122)
            task.wait(0.3)
            if not questRunning then return end
            humanoid:MoveTo(Vector3.new(709, 39, -2122))
            local ownedModel = nil
            repeat
                task.wait(0.3)
                if not questRunning then return end
                for _, obj in ipairs(modelsFolder:GetChildren()) do
                    if obj:IsA("Model") and obj:GetAttribute("OwnerId") == LocalPlayer.UserId then
                        ownedModel = obj
                        break
                    end
                end
            until ownedModel or not questRunning or claimedButton.Visible
            if not questRunning or claimedButton.Visible then return end
            task.wait(0.2)
            if ownedModel.PrimaryPart then
                ownedModel:SetPrimaryPartCFrame(target.CFrame)
            else
                local part = ownedModel:FindFirstChildWhichIsA("BasePart")
                if part then part.CFrame = target.CFrame end
            end
            task.wait(0.7)
            if not questRunning then return end
            if ownedModel and ownedModel.Parent == modelsFolder then
                if ownedModel.PrimaryPart then
                    ownedModel:SetPrimaryPartCFrame(target.CFrame * CFrame.new(0, -8, 0))
                else
                    local part = ownedModel:FindFirstChildWhichIsA("BasePart")
                    if part then part.CFrame = target.CFrame * CFrame.new(0, -8, 0) end
                end
            end
            repeat
                task.wait(0.4)
                if not questRunning then return end
            until claimedButton.Visible or not ownedModel or ownedModel.Parent ~= modelsFolder
            if not questRunning or claimedButton.Visible then return end
            local oldChar = LocalPlayer.Character
            repeat
                task.wait(0.3)
                if not questRunning then return end
            until claimedButton.Visible or (LocalPlayer.Character ~= oldChar and LocalPlayer.Character)
            if not questRunning or claimedButton.Visible then return end
            task.wait(0.4)
            if not questRunning then return end
            local newRoot = LocalPlayer.Character:WaitForChild("HumanoidRootPart")
            newRoot.CFrame = CFrame.new(737, 39, -2118)
            task.wait(2.1)
        end
    end

    local function doLevelUpQuest(claimedButton, times)
        if not questRunning then return end
        local pi, pj = getMyPlotNumbers()
        if not pi or not pj then return end
        local containers = workspace.Plots[pi][pj]:FindFirstChild("Containers")
        if not containers then return end
        local remote = game:GetService("ReplicatedStorage")
            :WaitForChild("Packages"):WaitForChild("_Index")
            :WaitForChild("sleitnick_knit@1.7.0"):WaitForChild("knit")
            :WaitForChild("Services"):WaitForChild("ContainerService")
            :WaitForChild("RF"):WaitForChild("UpgradeBrainrot")
        local done = 0
        for i = 1, 30 do
            if not questRunning or claimedButton.Visible or done >= times then break end
            local cs = containers:FindFirstChild(tostring(i))
            if cs then
                for j = 1, 30 do
                    if not questRunning or claimedButton.Visible or done >= times then break end
                    local innerSlot = cs:FindFirstChild(tostring(j))
                    if innerSlot then
                        local im  = innerSlot:FindFirstChild("InnerModel")
                        local col = innerSlot:FindFirstChild("Collection")
                        local pad = col and col:FindFirstChild("CollectionPad")
                        if im and pad and pad.Color == Color3.fromRGB(64, 203, 0) then
                            local char = LocalPlayer.Character
                            local hrp  = char and char:FindFirstChild("HumanoidRootPart")
                            if hrp then hrp.CFrame = pad.CFrame + Vector3.new(0, 3, 0) end
                            task.wait(0.3)
                            if not questRunning then return end
                            for _ = 1, times do
                                if not questRunning or claimedButton.Visible or done >= times then break end
                                pcall(function() remote:InvokeServer(tostring(i)) end)
                                done += 1
                                task.wait(0.3)
                            end
                        end
                    end
                end
            end
        end
    end

    local function parseQuestText(text)
        local n = text:match("Get (%d+) Brainrots?$")
        if n then return "brainrots", tonumber(n) end
        local lv = text:match("[Ll]evel up [Bb]rainrots? (%d+) times?")
        if lv then return "levelup", tonumber(lv) end
        local cnt, mut = text:match("Get (%d+) (%w+) Brainrots?")
        if cnt and mut then
            local valid = {NORMAL=true,CANDY=true,GOLD=true,DIAMOND=true,VOID=true}
            if valid[mut:upper()] then return "mutation", tonumber(cnt), mut:upper() end
        end
        return "unknown"
    end

    local function runQuests()
        questRunning = true
        local quests = getUnclaimedQuests()
        for _, quest in ipairs(quests) do
            if not questRunning then break end
            if quest.claimed.Visible then continue end
            local questType, value, extra = parseQuestText(quest.text)
            if questType == "brainrots" or questType == "mutation" then
                farmLoop(quest.claimed)
            elseif questType == "levelup" then
                doLevelUpQuest(quest.claimed, value)
            end
            task.wait(0.5)
        end
        questRunning = false
    end

    Tabs.Farm:Toggle({
        Title = "Auto Complete BP Quests",
        Value = false,
        Callback = function(state)
            if state then
                if not questRunning then task.spawn(runQuests) end
            else
                questRunning = false
            end
        end
    })
end

-- ============================================================
--   SELL TAB
-- ============================================================

do
    local RS      = game:GetService("ReplicatedStorage")
    local Players = game:GetService("Players")
    local Player  = Players.LocalPlayer
    local Backpack = Player:WaitForChild("Backpack")

    local SellBrainrot = RS:WaitForChild("Packages"):WaitForChild("_Index")
        :WaitForChild("sleitnick_knit@1.7.0"):WaitForChild("knit")
        :WaitForChild("Services"):WaitForChild("InventoryService")
        :WaitForChild("RF"):WaitForChild("SellBrainrot")

    local Suffixes = {K=1e3,M=1e6,B=1e9,T=1e12,QA=1e15,QI=1e18,SX=1e21,SP=1e24,OC=1e27,NO=1e30}
    local function ParseCashPerSec(str)
        if not str then return 0 end
        str = tostring(str)
        local numPart, suffix = str:match("%+?([%d%.]+)(%a*)%$")
        local num = tonumber(numPart) or 0
        if suffix and suffix ~= "" then
            local mult = Suffixes[suffix:upper()]
            if mult then num = num * mult end
        end
        return num
    end

    local AllNames = {
        "67","agarrini_lapalini","angel_bisonte_giuppitere","angel_job_job_sahur","angela_larila",
        "angelinni_octossini","angelzini_bananini","ballerina_cappuccina","ballerino_lololo",
        "bisonte_giuppitere_giuppitercito","blueberrinni_octossini","bobrito_bandito",
        "bombardino_crocodilo","boneca_ambalabu","brr_brr_patapim","burbaloni_luliloli",
        "cacto_hipopotamo","capuccino_assassino","cathinni_sushinni","cavallo_virtuoso",
        "chachechi","chicleteira_bicicleteira","chimpanzini_bananini","cocofanto_elefanto",
        "devilcino_assassino","devilivion","devupat_kepat_prekupat","diavolero_tralala",
        "ding_sahur","dojonini_assassini","dragoni_cannelloni","ferro_sahur","frigo_camello",
        "frulli_frula","ganganzelli_trulala","gangster_foottera","glorbo_frutodrillo",
        "gorgonzilla","gorillo_watermellondrillo","graipus_medus","i2perfectini_foxinini",
        "job_job_job_sahur","karkirkur","ketupat_kepat_prekupat","la_vacca_saturno_saturnita",
        "las_vaquitas_saturnitas","lerulerulerule","lirili_larila","los_crocodillitos",
        "los_tralaleritos","luminous_yoni","magiani_tankiani","malame","malamevil","mateo",
        "meowl","orangutini_ananassini","orcalero_orcala","pipi_potato","pot_hotspot",
        "raccooni_watermelunni","rang_ring_reng","rhino_toasterino","salamino_penguino",
        "spaghetti_tualetti","spioniro_golubiro","strawberrini_octosini","strawberry_elephant",
        "svinina_bombobardino","ta_ta_ta_ta_sahur","te_te_te_te_sahur","ti_ti_ti_sahur",
        "tigrrullini_watermellini","to_to_to_sahur","toc_toc_sahur","torrtuginni_dragonfrutinni",
        "tracoducotulu_delapeladustuz","tralalero_tralala","trippi_troppi_troppa_trippa",
        "trulimero_trulicina","udin_din_din_dun","yoni",
    }

    local function GetAllTools()
        local tools = {}
        for _, item in ipairs(Backpack:GetChildren()) do
            if item:IsA("Tool") then table.insert(tools, item) end
        end
        if Player.Character then
            for _, item in ipairs(Player.Character:GetChildren()) do
                if item:IsA("Tool") then table.insert(tools, item) end
            end
        end
        return tools
    end

    -- State vars for sell settings
    local sellEnabled   = false
    local sellInterval  = 2
    local sellFilter    = "Mutation"   -- single
    local sellMutations = {}           -- multi array
    local sellNames     = {}           -- multi array
    local sellCashThreshold = 0

    Tabs.Sell:Toggle({
        Title = "Auto Sell Brainrots",
        Value = false,
        Callback = function(state)
            sellEnabled = state
        end
    })

    Tabs.Sell:Slider({
        Title = "Sell Interval (s)",
        Desc  = "How often to attempt selling",
        Step  = 1,
        Value = { Min = 0, Max = 10, Default = 2 },
        Callback = function(val)
            sellInterval = val
        end
    })

    Tabs.Sell:Dropdown({
        Title  = "Filter What to Sell By",
        Values = { "Mutation", "Cash/s", "Name" },
        Value  = "Mutation",
        Multi  = false,
        Callback = function(val)
            sellFilter = val
        end
    })

    Tabs.Sell:Dropdown({
        Title  = "Mutations to Sell",
        Values = { "NORMAL", "CANDY", "GOLD", "DIAMOND", "VOID" },
        Value  = {},
        Multi  = true,
        Callback = function(val)
            sellMutations = val
        end
    })

    Tabs.Sell:Dropdown({
        Title  = "Names to Sell",
        Values = AllNames,
        Value  = {},
        Multi  = true,
        Callback = function(val)
            sellNames = val
        end
    })

    Tabs.Sell:Input({
        Title       = "Sell Below Cash/s",
        Desc        = "Sell brainrots earning less than this per second",
        Value       = "0",
        Placeholder = "e.g. 1000000",
        Callback    = function(val)
            sellCashThreshold = tonumber(val) or 0
        end
    })

    local function ShouldSell(tool)
        if sellFilter == "Mutation" then
            local mutation = tool:GetAttribute("Mutation")
            if not mutation then return false end
            return inList(sellMutations, tostring(mutation))
        elseif sellFilter == "Name" then
            local brainrotType = tool:GetAttribute("BrainrotType")
            if not brainrotType then return false end
            for _, name in ipairs(sellNames) do
                if tostring(brainrotType):lower() == name:lower() then return true end
            end
            return false
        elseif sellFilter == "Cash/s" then
            local cashAttr = tool:GetAttribute("CashPerSec")
            if not cashAttr then return false end
            return ParseCashPerSec(tostring(cashAttr)) < sellCashThreshold
        end
        return false
    end

    task.spawn(function()
        while true do
            task.wait(math.max(sellInterval, 0.1))
            if sellEnabled then
                for _, tool in ipairs(GetAllTools()) do
                    if ShouldSell(tool) then
                        local entityId = tool:GetAttribute("EntityId")
                        if entityId then
                            SellBrainrot:InvokeServer(entityId)
                            task.wait(0.05)
                        end
                    end
                end
            end
        end
    end)
end

-- ============================================================
--   SPEED TAB
-- ============================================================

do
    local Players = game:GetService("Players")
    local player  = Players.LocalPlayer

    local speedEnabled    = false
    local luckyBlockSpeed = 1000
    local brainrotSpeed   = 1000
    local playerSpeed     = 23
    local originalSpeed   = nil
    local currentModel    = nil
    local speedMethods    = { "Luckyblock" }   -- default multi selection

    local function getMyModel()
        local folder = workspace:FindFirstChild("RunningModels")
        if not folder then return nil end
        for _, model in ipairs(folder:GetChildren()) do
            if model:GetAttribute("OwnerId") == player.UserId then return model end
        end
        return nil
    end

    local function applySpeed()
        local character = workspace:FindFirstChild(player.Name)
        local humanoid  = character and character:FindFirstChild("Humanoid")
        if inList(speedMethods, "Luckyblock") then
            local model = getMyModel()
            if model then
                if model ~= currentModel then
                    currentModel  = model
                    originalSpeed = model:GetAttribute("MovementSpeed")
                end
                model:SetAttribute("MovementSpeed", luckyBlockSpeed)
            end
        end
        if humanoid then
            local hasBrainrot = character:GetAttribute("BrainrotType") ~= nil
            if hasBrainrot and inList(speedMethods, "Brainrot") then
                humanoid.WalkSpeed = brainrotSpeed
            elseif not hasBrainrot and inList(speedMethods, "Player") then
                humanoid.WalkSpeed = playerSpeed
            end
        end
    end


    RunService.Heartbeat:Connect(function()
        if speedEnabled then
            applySpeed()
        end
    end)

    Tabs.Speed:Dropdown({
        Title  = "Speed Method",
        Desc   = "Which entity to apply speed to",
        Values = { "Luckyblock", "Brainrot", "Player" },
        Value  = { "Luckyblock" },
        Multi  = true,
        Callback = function(val)
            speedMethods = val
        end
    })

    Tabs.Speed:Toggle({
        Title = "Enable Custom Speed",
        Value = false,
        Callback = function(state)
            speedEnabled = state
            if not state then
                local model = getMyModel()
                if model and originalSpeed ~= nil then
                    model:SetAttribute("MovementSpeed", originalSpeed)
                end
                originalSpeed = nil
                currentModel  = nil
                local character = workspace:FindFirstChild(player.Name)
                if character then
                    local humanoid = character:FindFirstChild("Humanoid")
                    if humanoid then humanoid.WalkSpeed = 23 end
                end
            end
        end
    })

    Tabs.Speed:Slider({
        Title = "Lucky Block Speed",
        Step  = 1,
        Value = { Min = 50, Max = 3000, Default = 1000 },
        Callback = function(val) luckyBlockSpeed = val end
    })

    Tabs.Speed:Slider({
        Title = "Brainrot Speed",
        Step  = 1,
        Value = { Min = 50, Max = 3000, Default = 1000 },
        Callback = function(val) brainrotSpeed = val end
    })

    Tabs.Speed:Slider({
        Title = "Player Speed",
        Step  = 1,
        Value = { Min = 16, Max = 500, Default = 23 },
        Callback = function(val) playerSpeed = val end
    })
end

-- ============================================================
--   WEBHOOK TAB
-- ============================================================

do
    Tabs.Webhook:Paragraph({
        Title = "How to Use",
        Desc  = "1. Paste your Discord webhook URL below.\n2. Enable the webhook toggle.\n3. Choose Mutation, Name, or both in Track Filter.\n4. Select which mutations/names to watch.\n5. A Discord ping is sent whenever a matching Brainrot arrives."
    })

    local webhookEnabled   = false
    local webhookURL       = ""
    local trackFilter      = { "Mutation" }
    local trackMutations   = { "GOLD" }
    local trackNames       = {}
    local recentlySent     = {}

    Tabs.Webhook:Toggle({
        Title = "Enable Webhook",
        Value = false,
        Callback = function(state) webhookEnabled = state end
    })

    Tabs.Webhook:Input({
        Title       = "Webhook URL",
        Placeholder = "https://discord.com/api/webhooks/...",
        Value       = "",
        Callback    = function(val) webhookURL = val end
    })

    Tabs.Webhook:Dropdown({
        Title  = "Track Filter",
        Values = { "Mutation", "Name" },
        Value  = { "Mutation" },
        Multi  = true,
        Callback = function(val) trackFilter = val end
    })

    Tabs.Webhook:Dropdown({
        Title  = "Mutations to Track",
        Values = { "NORMAL", "CANDY", "GOLD", "DIAMOND", "VOID" },
        Value  = { "GOLD" },
        Multi  = true,
        Callback = function(val) trackMutations = val end
    })

    -- Build name list from BrainrotModels
    local brainrotModelNames = {}
    local bmFolder = game:GetService("ReplicatedStorage"):FindFirstChild("BrainrotModels")
    if bmFolder then
        local prefixes = {"candy_","gold_","diamond_","void_"}
        for _, model in ipairs(bmFolder:GetChildren()) do
            if model:IsA("Model") then
                local name     = model.Name
                local excluded = false
                for _, prefix in ipairs(prefixes) do
                    if name:lower():sub(1, #prefix) == prefix then
                        excluded = true
                        break
                    end
                end
                if not excluded then table.insert(brainrotModelNames, name) end
            end
        end
    end

    Tabs.Webhook:Dropdown({
        Title  = "Names to Track",
        Values = brainrotModelNames,
        Value  = {},
        Multi  = true,
        Callback = function(val) trackNames = val end
    })

    local function SendWebhook(url, content)
        if not url or url == "" then return end
        pcall(function()
            request({
                Url     = url,
                Method  = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body    = game:GetService("HttpService"):JSONEncode({
                    content          = "@everyone " .. content,
                    allowed_mentions = { parse = {"everyone"} }
                })
            })
        end)
    end

    local function CheckTool(tool)
        if not webhookEnabled then return end
        if recentlySent[tool] then return end
        recentlySent[tool] = true
        task.delay(2, function() recentlySent[tool] = nil end)
        if inList(trackFilter, "Mutation") then
            local toolMutation = tool:GetAttribute("Mutation")
            if toolMutation and inList(trackMutations, tostring(toolMutation):upper()) then
                SendWebhook(webhookURL, string.format(
                    "💎 **Mutation Match!**\nTool: `%s`\nMutation: `%s`",
                    tool.Name, tostring(toolMutation)
                ))
            end
        end
        if inList(trackFilter, "Name") then
            local brainrotType = tool:GetAttribute("BrainrotType")
            if brainrotType then
                for _, name in ipairs(trackNames) do
                    if tostring(brainrotType):lower() == name:lower() then
                        SendWebhook(webhookURL, string.format(
                            "🔔 **Name Match!**\nTool: `%s`\nBrainrotType: `%s`",
                            tool.Name, tostring(brainrotType)
                        ))
                        break
                    end
                end
            end
        end
    end

    local function WatchContainer(container)
        for _, child in ipairs(container:GetChildren()) do
            if child:IsA("Tool") then CheckTool(child) end
        end
        container.ChildAdded:Connect(function(child)
            if child:IsA("Tool") then task.wait() CheckTool(child) end
        end)
    end

    local LocalPlayer = game:GetService("Players").LocalPlayer
    WatchContainer(LocalPlayer.Backpack)
    if LocalPlayer.Character then WatchContainer(LocalPlayer.Character) end
    LocalPlayer.CharacterAdded:Connect(function(char) WatchContainer(char) end)
end

-- ============================================================
--   OP!! / PICK TAB
-- ============================================================

do
    local Players = game:GetService("Players")
    local player  = Players.LocalPlayer

    -- Base selector (syncs with RBTD + Farm features)
    Tabs.Pick:Dropdown({
        Title  = "Select Base",
        Values = {
            "base1","base2","base3","base4","base5",
            "base6","base7","base8","base9","base10",
            "base11","base12","base13","base14","base15",
        },
        Value    = "base15",
        Multi    = false,
        Callback = function(val)
            base    = val
            baseNum = tonumber(val:match("%d+")) or 15
        end
    })

    -- Poop toggle (cosmetic)
    Tabs.Pick:Toggle({
        Title = "Poop Mode 💩",
        Value = false,
        Callback = function(state)
            local char = player.Character
            if not char then return end
            if state then
                if char:FindFirstChild("PoopPart") then return end
                local poop   = Instance.new("Part")
                poop.Name    = "PoopPart"
                poop.Size    = Vector3.new(1, 1, 1)
                poop.Color   = Color3.fromRGB(101, 67, 33)
                poop.Material = Enum.Material.SmoothPlastic
                poop.CanCollide = false
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                poop.CFrame = hrp.CFrame * CFrame.new(0, -1, 0.15)
                poop.Parent = char
                local torso = char:FindFirstChild("LowerTorso") or char:FindFirstChild("Torso")
                local weld  = Instance.new("WeldConstraint")
                weld.Part0  = poop
                weld.Part1  = torso
                weld.Parent = poop
            else
                local existing = char:FindFirstChild("PoopPart")
                if existing then existing:Destroy() end
            end
        end
    })

    -- Auto Farm section
    Tabs.Pick:Section({ Title = "Auto Farm" })

    local moveFarmEnabled = false

    local function getMyModel()
        local folder = workspace:FindFirstChild("RunningModels")
        if not folder then return nil end

        for _, model in ipairs(folder:GetChildren()) do
            if model:IsA("Model") and model:GetAttribute("OwnerId") == player.UserId then
                return model
            end
        end

        return nil
    end

    -- smooth glide function (replaces MoveTo / teleport)
    local function glideModel(model, targetPart, speed)
        local part = model and (model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart"))
        if not part or not targetPart then return end

        while moveFarmEnabled and model.Parent do
            local currentPos = part.Position

            -- LOCK Y (no vertical movement)
            local targetPos = Vector3.new(
                targetPart.Position.X,
                currentPos.Y,
                targetPart.Position.Z
            )

            local offset = targetPos - currentPos
            local dist = offset.Magnitude

            if dist <= 1.5 then break end

            local direction = offset.Unit

            -- ⚡ FAST STEP (tweak multiplier for insane speed)
            local step = speed * 0.05

            part.CFrame = part.CFrame + direction * math.min(step, dist)

            task.wait() -- frame-based smooth but fast
        end

        if part and targetPart then
            part.CFrame = CFrame.new(
                targetPart.Position.X,
                part.Position.Y,
                targetPart.Position.Z
            )
        end
    end

    Tabs.Pick:Toggle({
        Title = "Egg Farm",
        Desc  = "the best ever auto farm",
        Value = false,
        Callback = function(state)
            moveFarmEnabled = state

            if not state then return end

            task.spawn(function()
                while moveFarmEnabled do
                    local model = getMyModel()
                    local targetPart = workspace:WaitForChild("CollectZones"):WaitForChild(base)

                    if model and targetPart then
                        glideModel(model, targetPart, 120)
                        task.wait(0.1)
                    else
                        local player = game.Players.LocalPlayer
                        local char = player.Character

                        if char then
                            local hrp = char:FindFirstChild("HumanoidRootPart")
                            local hum = char:FindFirstChildOfClass("Humanoid")

                            if hrp then
                                hrp.CFrame = CFrame.new(708, 37, -212)
                            end

                            if hum then
                                hum.Health = 0
                            end
                        end
                    end

                    task.wait(0.1)
                end
            end)
        end
    })

    local autoFarmRunning = false
    Tabs.Pick:Toggle({
        Title = "Auto Farm Brainrots With Selected Zone",
        Value = false,
        Callback = function(state)
            autoFarmRunning = state
            if not state then return end
            task.spawn(function()
                while autoFarmRunning do
                    local character = player.Character or player.CharacterAdded:Wait()
                    local root      = character:WaitForChild("HumanoidRootPart")
                    local humanoid  = character:WaitForChild("Humanoid")
                    local userId    = player.UserId
                    local modelsFolder = workspace:WaitForChild("RunningModels")
                    local target       = workspace:WaitForChild("CollectZones"):WaitForChild(base)
                    root.CFrame = CFrame.new(715, 39, -2122)
                    task.wait(0.3)
                    humanoid:MoveTo(Vector3.new(705, 39, -2122))
                    local ownedModel = nil
                    repeat
                        task.wait(0.3)
                        for _, obj in ipairs(modelsFolder:GetChildren()) do
                            if obj:IsA("Model") and obj:GetAttribute("OwnerId") == userId then
                                ownedModel = obj
                                break
                            end
                        end
                    until ownedModel or not autoFarmRunning
                    if not autoFarmRunning then break end
                    if ownedModel.PrimaryPart then
                        ownedModel:SetPrimaryPartCFrame(target.CFrame)
                    else
                        local part = ownedModel:FindFirstChildWhichIsA("BasePart")
                        if part then part.CFrame = target.CFrame end
                    end
                    task.wait(0.7)
                    if ownedModel and ownedModel.Parent == modelsFolder then
                        if ownedModel.PrimaryPart then
                            ownedModel:SetPrimaryPartCFrame(target.CFrame * CFrame.new(0, -5, 0))
                        else
                            local part = ownedModel:FindFirstChildWhichIsA("BasePart")
                            if part then part.CFrame = target.CFrame * CFrame.new(0, -5, 0) end
                        end
                    end
                    repeat
                        task.wait(0.3)
                    until not autoFarmRunning or not ownedModel or ownedModel.Parent ~= modelsFolder
                    if not autoFarmRunning then break end
                    local oldCharacter = player.Character
                    repeat
                        task.wait(0.2)
                    until not autoFarmRunning or (player.Character ~= oldCharacter and player.Character)
                    if not autoFarmRunning then break end
                    task.wait(0.4)
                    local newRoot = player.Character:WaitForChild("HumanoidRootPart")
                    newRoot.CFrame = CFrame.new(737, 39, -2118)
                    task.wait(2.1)
                end
            end)
        end
    })

    -- Brainrots section
    Tabs.Pick:Section({ Title = "Brainrots!" })

    local selectedMutation = "NORMAL"

    Tabs.Pick:Dropdown({
        Title    = "Select Mutation",
        Values   = { "NORMAL", "GOLD", "DIAMOND", "VOID" },
        Value    = "NORMAL",
        Multi    = false,
        Callback = function(val)
            selectedMutation = val
        end
    })

    local MutationColors = {
        GOLD    = Color3.fromRGB(255, 215, 0),
        DIAMOND = Color3.fromRGB(0, 255, 255),
        VOID    = Color3.fromRGB(170, 0, 255),
    }

    local function convertModelToTool(model, amountOfTools, mutation)
        for i = 1, amountOfTools do
            local clone = model:Clone()
            clone.Parent = workspace
            local tool  = Instance.new("Tool")
            tool.Name   = model.Name
            tool.RequiresHandle = true
            local handle = clone:FindFirstChild("MainRoot") or clone:FindFirstChildWhichIsA("BasePart")
            if not handle then warn("No valid handle found") return end
            handle.Name       = "Handle"
            handle.Anchored   = false
            handle.CanCollide = false
            for _, part in clone:GetDescendants() do
                if part:IsA("BasePart") and part ~= handle then
                    part.Anchored   = false
                    part.CanCollide = false
                    part.Massless   = true
                    local weld  = Instance.new("WeldConstraint")
                    weld.Part0  = handle
                    weld.Part1  = part
                    weld.Parent = handle
                end
            end
            clone.Parent  = tool
            handle.Parent = tool
            tool:PivotTo(player.Character.HumanoidRootPart.CFrame)
            tool:SetAttribute("BrainrotLevel",    1)
            tool:SetAttribute("BrainrotMutation", mutation)
            tool:SetAttribute("BrainrotType",     "squalo_cavallo")
            tool:SetAttribute("CashPerSec",       "+$56.1B/s")
            tool:SetAttribute("Entityid",         "5ec7046c-6426-430d-b174-d77786271222")
            tool:SetAttribute("Mutation",         mutation)
            tool:SetAttribute("Ownerid",          player.UserId)
            tool.TextureId = "rbxassetid://140526942202147"
            local billboardTemplate = game:GetService("ReplicatedStorage")
                :WaitForChild("Assets"):WaitForChild("Brainrot"):WaitForChild("PickableBillboard")
            local billboardui = billboardTemplate:Clone()
            billboardui.Admins.Text       = "500% Stronger"
            billboardui.Admins.Visible    = true
            billboardui.CashPerSecond.Text = "+56.1B$/s"
            billboardui.RarityLabel.Text  = "GOD"
            billboardui.Timer.Visible     = false
            if mutation ~= "NORMAL" then
                local color     = MutationColors[mutation] or Color3.new(1,1,1)
                local formatted = string.upper(string.sub(mutation,1,1)) .. string.lower(string.sub(mutation,2))
                billboardui.Mutation.Visible    = true
                billboardui.Mutation.Text       = formatted
                billboardui.Mutation.TextColor3 = color
            else
                billboardui.Mutation.Visible = false
            end
            billboardui.StudsOffset           = Vector3.new(0, 5, 0)
            billboardui.RarityLabel.TextColor3 = Color3.fromRGB(45, 45, 255)
            billboardui.Adornee               = tool:WaitForChild("Handle")
            billboardui.Parent                = tool.Handle
            billboardui.Enabled               = true
            tool.Parent = player.Backpack
        end
    end

    Tabs.Pick:Button({
        Title = "Add Brainrot Tool",
        Desc  = "Adds a squalo_cavallo with selected mutation",
        Callback = function()
            local brainrotName = selectedMutation == "NORMAL"
                and "squalo_cavallo"
                or  (string.lower(selectedMutation) .. "_squalo_cavallo")
            local model = game:GetService("ReplicatedStorage")
                :WaitForChild("BrainrotModels"):FindFirstChild(brainrotName)
            if model then
                convertModelToTool(model, 1, selectedMutation)
                WindUI:Notify({ Title = "Done!", Content = "Added " .. brainrotName, Duration = 3 })
            else
                WindUI:Notify({ Title = "Error", Content = "Model not found: " .. brainrotName, Duration = 3 })
            end
        end
    })
end
