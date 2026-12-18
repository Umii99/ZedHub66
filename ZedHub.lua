--[[
    ZedHub UI - Grow a Garden: GAG MAIN
    Style: Trade World Glass (Purple Dahlia Transparent + Animated Rainbow Border)
    Side Pop-up Dropdown (Click Outside to Close) + Floating Serif "Z" Minimize Button
    All GAG MAIN Features Preserved + FIXED Stock Checker & 3 Shop Auto Buy
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local ParentGui = (gethui and gethui()) or game:GetService("CoreGui") or LocalPlayer:WaitForChild("PlayerGui")
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local gameEvents = ReplicatedStorage:WaitForChild("GameEvents", 5) or ReplicatedStorage
local shop = rawget(getgenv(), "shop") or {}

if ParentGui:FindFirstChild("ZedHubUI") then
    ParentGui.ZedHubUI:Destroy()
end
if PlayerGui:FindFirstChild("ZedHubStrictUI") then
    PlayerGui.ZedHubStrictUI:Destroy()
end

-- =========================================================================
-- CONFIGURATION STATE (100% GAG MAIN PRESERVED)
-- =========================================================================
getgenv().ZedHubConfig = {
    AutoCollect = false,
    AutoSubmit = false,
    AutoRestart = false,
    AncientArcToken = 1,
    AncientArcRequirement = { Plants = {}, Count = nil, Variant = nil, Extra = nil },
    GiveASeed = false,
    AutoShovel = false,
    ShadyScarecrowMode = "GOLD_EGG_SEED",
    NaughtyOrNice = { AutoCollectRequiredFruits = false, AutoSubmit = false, Token = 1 },
    AnubisScale = { SubmitHighFruit = false, AutoFinish = false },
    TurkeyHunt = { AutoStartHunt = false, AutoClaimHuntItem = false },
    AllowSellIfBackpackFull = false,
    AutoSellFruit = false,
    EnablePreventMode = false,
    PreventSellFruits = {},
    PreventSellMutation = {},
    PreventSellVariant = {},
    ChristmasEventShop = {
        Active = false,
        SelectedSeedItems = {},
        SelectedBellItems = {},
        AutoCollectFestiveFruit = false,
        AutoSubmitAllFestiveFruit = false
    },
    FallMarketBuy = {
        Active = false,
        FallGear = { Items = {} },
        FallSeed = { Items = {} },
        FallPets = { Items = {} },
        FallCrate = { Items = {} }
    },
    MainShopBuy = {
        MainEgg = { Active = false, BuyAll = false, Items = {} },
        MainSeed = { Active = false, BuyAll = false, Items = {} },
        MainGear = { Active = false, BuyAll = false, Items = {} }
    },
    Settings = {
        PerformanceMode = false,
        WebhookEnabled = false,
        WebhookUrl = "",
        AntiAfk = false
    }
}

local enabled = {
    ["Auto Collect Required Fruit"] = false,
    ["Auto Submit Required Fruit"] = false,
    ["Auto Restart"] = false,
    ["Christmast Seeds Shop"] = {},
    ["Jingle Bells Shop"] = {},
    ["Auto Buy Christmast Seeds & Jingle Bells"] = false,
    ["Auto Colection Festive Fruit"] = false,
    ["Auto Submit All Festive Fruit"] = false,
    ["Select Fall Market Seed Shop"] = getgenv().ZedHubConfig.FallMarketBuy.FallSeed.Items,
    ["Select Fall Market Gear Shop"] = getgenv().ZedHubConfig.FallMarketBuy.FallGear.Items,
    ["Select Fall Market Cosmetic Shop"] = getgenv().ZedHubConfig.FallMarketBuy.FallCrate.Items,
    ["Select Fall Market Pet Shop"] = getgenv().ZedHubConfig.FallMarketBuy.FallPets.Items,
    ["Auto Sell"] = false,
    ["Allow Sell If Backpack Is Max"] = false,
    ["Enable Prevent Mode"] = false,
    ["Prevent Sell Fruits"] = {},
    ["Prevent Sell Mutation"] = {},
    ["Prevent Sell Variant"] = {},
    ["Delay To Sell Inventory"] = 1,
    ["Select Seed "] = getgenv().ZedHubConfig.MainShopBuy.MainSeed.Items,
    ["Select Eggs  "] = getgenv().ZedHubConfig.MainShopBuy.MainEgg.Items,
    ["Select Gears"] = getgenv().ZedHubConfig.MainShopBuy.MainGear.Items,
}

local requiredPlantCollectActive = false
local naughtyOrNiceCollectActive = false
local naughtyOrNiceSubmitBusy = false
local ancientArcRestartBusy = false
local christmasSubmitAllBusy = false

local function IsRequiredPlantCollectActive() return requiredPlantCollectActive == true end
local function IsNaughtyOrNiceCollectActive() return naughtyOrNiceCollectActive == true end
local function IsNaughtyOrNiceSubmitActive()
    return (getgenv().ZedHubConfig and getgenv().ZedHubConfig.NaughtyOrNice and getgenv().ZedHubConfig.NaughtyOrNice.AutoSubmit == true)
end
local function IsAncientArcRestartActive()
    return (getgenv().ZedHubConfig and getgenv().ZedHubConfig.AutoRestart == true) or (enabled["Auto Restart"] == true)
end
local function IsAutoCollectFestiveFruitActive()
    return enabled["Auto Colection Festive Fruit"] == true
        or (getgenv().ZedHubConfig and getgenv().ZedHubConfig.ChristmasEventShop and getgenv().ZedHubConfig.ChristmasEventShop.AutoCollectFestiveFruit == true)
end
local function IsAutoSubmitAllFestiveFruitActive()
    return enabled["Auto Submit All Festive Fruit"] == true
        or (getgenv().ZedHubConfig and getgenv().ZedHubConfig.ChristmasEventShop and getgenv().ZedHubConfig.ChristmasEventShop.AutoSubmitAllFestiveFruit == true)
end

local function SetShopFlag(shopKey, fieldKey, state)
    getgenv().ZedHubConfig.MainShopBuy[shopKey] = getgenv().ZedHubConfig.MainShopBuy[shopKey] or { Active = false, BuyAll = false, Items = {} }
    getgenv().ZedHubConfig.MainShopBuy[shopKey][fieldKey] = (state == true)
end

local ChristmasShopState = {
    Active = false,
    SelectedSeedItems = {},
    SelectedBellItems = {},
    AutoCollectFestiveFruit = false,
    AutoSubmitAllFestiveFruit = false
}

local ChristmastSeedsShopItems = {
    "Festive Festive Carrot", "Festive Santa's Boot", "Festive Merry Mistletoe",
    "Festive Pinepuff", "Festive Cocoa Bush", "Festive Peppermint Stick",
    "Festive Jinglepine", "Festive Frostspice", "Festive Amrlllyllas",
    "Festive Nutcracker Grove", "Festive North Star"
}

local JingleBellsShopItems = {
    "Christmas Firework", "Festive Wrapped Seed Pack", "Ornament Sprinkler",
    "Puffin", "Merry Lamp", "Wrapped Crate", "Bunch of Gifts", "Holly Eggnog",
    "Glacier Egg", "Snow Leopard", "Christmas Spriggan", "Wreath Walkway",
    "Peppermint Fence", "Christmas Sprinkler", "Gingerbread Stall"
}

local seedShops = {"ChristmastSeedsShop", "Christmast2026.ChristmastSeedsShop", "Christmas Seeds Shop", "Snowy Seeds Shop"}
local bellShops = {"JingleBellsShop", "Jingle Bells Shop", "Christmas2026.JingleBellsShop"}
local ShopEggManualItems = { "Common Egg", "Uncommon Egg", "Rare Egg", "Legendary Egg", "Mythical Egg", "Bug Egg", "Jungle Egg" }

-- =========================================================================
-- THEME & UI HELPERS (TRADE WORLD STYLE)
-- =========================================================================
local Theme = {
    BgMain      = Color3.fromRGB(24, 12, 34),
    BgSidebar   = Color3.fromRGB(18, 9, 26),
    BgCard      = Color3.fromRGB(36, 18, 52),
    BgInput     = Color3.fromRGB(20, 10, 30),
    Border      = Color3.fromRGB(98, 52, 138),
    Accent      = Color3.fromRGB(168, 85, 247),
    AccentGlow  = Color3.fromRGB(216, 180, 254),
    BadgePurple = Color3.fromRGB(126, 34, 206),
    TextWhite   = Color3.fromRGB(255, 255, 255),
    TextMuted   = Color3.fromRGB(216, 196, 232),
    ToggleOff   = Color3.fromRGB(52, 30, 70),
    Success     = Color3.fromRGB(52, 211, 153),
}

local function Create(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do inst[k] = v end
    if parent then inst.Parent = parent end
    return inst
end

local function Corner(parent, radius)
    return Create("UICorner", { CornerRadius = UDim.new(0, radius or 6) }, parent)
end

local function Stroke(parent, color, thickness, transparency)
    return Create("UIStroke", {
        Color = color or Theme.Border,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, parent)
end

local RainbowGradients = {}
local function AddRainbowBorder(parent, thickness)
    local s = Stroke(parent, Color3.new(1, 1, 1), thickness or 1.8, 0)
    local g = Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 128)),
            ColorSequenceKeypoint.new(0.20, Color3.fromRGB(168, 85, 247)),
            ColorSequenceKeypoint.new(0.40, Color3.fromRGB(56, 189, 248)),
            ColorSequenceKeypoint.new(0.60, Color3.fromRGB(52, 211, 153)),
            ColorSequenceKeypoint.new(0.80, Color3.fromRGB(250, 204, 21)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 128)),
        })
    }, s)
    table.insert(RainbowGradients, g)
    return s
end

local function MakeDraggable(handle, target)
    local dragging, dragInput, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- =========================================================================
-- HELPER & SCANNER FUNCTIONS (GAG MAIN)
-- =========================================================================
local function StipFlavourText(arg)
    if arg and arg ~= "" then
        return arg:gsub("%b[]", ""):gsub("^%s*(.-)%s*$", "%1")
    end
    return nil
end

local function StripRichText(str)
    local s = tostring(str or "")
    s = s:gsub("<[^>]->", "")
    s = s:gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&amp;", "&"):gsub("&quot;", '"')
    return s:gsub("%s+", " "):gsub("^%s*(.-)%s*$", "%1")
end

local function CanonicalItemKey(str)
    local s = tostring(str or ""):lower():gsub("%b[]", ""):gsub("[^%w%s]", " "):gsub("%s+", " "):gsub("^%s*(.-)%s*$", "%1")
    return s:gsub("%s+", "")
end

local function StripSuffixKey(str)
    return CanonicalItemKey(str):gsub("seed$", "")
end

local function MatchesShopCategory(clean, scanMode, objNameLower, parentNameLower)
    local lower = tostring(clean or ""):lower()
    local combined = lower .. " " .. tostring(objNameLower or "") .. " " .. tostring(parentNameLower or "")
    if lower:find("!", 1, true) or lower:find("?", 1, true) or lower:find("%", 1, true)
        or lower:find("+", 1, true) or lower:find("=", 1, true) or lower:find(":", 1, true) or #clean > 36 then
        return false
    end
    if scanMode == "seed" then
        if lower:find("%f[%a]egg%f[%A]") or lower:find("%f[%a]pet%f[%A]") or lower:find("%f[%a]sprinkler%f[%A]")
            or lower:find("%f[%a]trowel%f[%A]") or lower:find("%f[%a]shovel%f[%A]") or lower:find("%f[%a]watering%f[%A]")
            or lower:find("%f[%a]radar%f[%A]") or lower:find("%f[%a]gear%f[%A]") then return false end
        if lower:find("seed", 1, true) or combined:find("seed", 1, true) then return true end
        if clean:match("^[A-Za-z][A-Za-z%s'%-%&]+$") and not lower:find("shop", 1, true) then return true end
        return false
    elseif scanMode == "egg" then
        if lower:find("%f[%a]seed%f[%A]") or lower:find("%f[%a]sprinkler%f[%A]") or lower:find("%f[%a]trowel%f[%A]")
            or lower:find("%f[%a]shovel%f[%A]") or lower:find("%f[%a]gear%f[%A]") then return false end
        if lower:find("egg", 1, true) or combined:find("egg", 1, true) then return true end
        if clean:match("^[A-Za-z][A-Za-z0-9%s'%-%&]+$") and not lower:find("shop", 1, true) then return true end
        return false
    elseif scanMode == "gear" then
        if lower:find("%f[%a]seed%f[%A]") or lower:find("%f[%a]egg%f[%A]") then return false end
        local gearKeywords = {"gear","sprinkler","trowel","shovel","can","wand","radar","crate","totem","magnifier","recall","harvest","staff","net","trampoline","pad","marker","tool","kit","coil","fountain","lamp","lead","toy"}
        for _, kw in ipairs(gearKeywords) do
            if lower:find("%f[%a]" .. kw .. "%f[%A]") or combined:find(kw, 1, true) then return true end
        end
        if clean:match("^[A-Za-z][A-Za-z%s'%-%&]+$") and not lower:find("shop", 1, true) then return true end
        return false
    end
    return true
end

local function IsBlockedShopLabel(clean, isAnubisScan, isSeedScan)
    local lower = tostring(clean or ""):lower()
    if clean == "" or #clean < 3 then return true end
    if lower:find("odds", 1, true) or lower:find("chance", 1, true) or lower:find("%", 1, true)
        or clean:match("^%d+%.?%d*%s*%%$") or lower:match("^1%s*in%s*%d+$") then return true end
    if isSeedScan and (lower:find("new deal", 1, true) or lower:find("best deal", 1, true) or lower:find("deal", 1, true)) then return true end
    local blockedWords = {"frame","frames","itemframe","daily reward","free reward","claim reward","claim","reward","rewards","ad reward","infiniti","infinity","name watch","watch","gift","gifts","limited","to unlock","unlock","locked","new","sold out","out of stock","no stock","buy","purchase","equip","equipped","common","uncommon","rare","epic","legendary","mythical","mythic","divine","prismatic","transcendent","secret"}
    for _, word in ipairs(blockedWords) do
        if lower == word or lower:find(word, 1, true) then return true end
    end
    if lower:find("stock", 1, true) or lower:find("...", 1, true) or lower:find("padding", 1, true) or lower:find("layout", 1, true)
        or lower:find("grid", 1, true) or lower:find("stroke", 1, true) or lower:find("corner", 1, true) or lower:find("scale", 1, true)
        or lower:find("scrolling", 1, true) or lower:find("template", 1, true) or lower:find("sample", 1, true) or lower:find("robux", 1, true)
        or lower:find("timer", 1, true) or lower:find("restock", 1, true) or lower:find("sheckle", 1, true) or (not isAnubisScan and lower:find("coin", 1, true))
        or (lower:find("shop", 1, true) and #clean <= 14) then return true end
    if clean:match("^[%$%d%,%.%s]+$") or clean:match("^[xX]%d+$") or clean:match("^[xX]%d+%s+.*$") then return true end
    return false
end

local function GetShopScrollingFrame(guiName)
    local targetStr = tostring(guiName or "")
    local targetCompact = targetStr:lower():gsub("[%s_%-]+", "")
    local targetGui = PlayerGui:FindFirstChild(targetStr)
    if not targetGui then
        for _, gui in ipairs(PlayerGui:GetChildren()) do
            if gui:IsA("ScreenGui") and targetCompact ~= "" and gui.Name:lower():gsub("[%s_%-]+", ""):find(targetCompact, 1, true) then
                targetGui = gui
                break
            end
        end
    end
    if targetGui then
        local directFrame = targetGui:FindFirstChild("Frame")
        if directFrame then
            local directScroll = directFrame:FindFirstChild("ScrollingFrame")
            if directScroll and directScroll:IsA("ScrollingFrame") then return targetGui, directScroll end
        end
        for _, obj in ipairs(targetGui:GetDescendants()) do
            if obj:IsA("ScrollingFrame") then return targetGui, obj end
        end
    end
    return targetGui, nil
end

local function GetExactScrollingFrame(guiName)
    local gui = PlayerGui:FindFirstChild(guiName)
    if gui then
        local frame = gui:FindFirstChild("Frame")
        local scroll = frame and frame:FindFirstChild("ScrollingFrame")
        if scroll and scroll:IsA("ScrollingFrame") then return scroll end
        for _, desc in ipairs(gui:GetDescendants()) do
            if desc:IsA("ScrollingFrame") then return desc end
        end
    end
    local _, fallback = GetShopScrollingFrame(guiName)
    return fallback
end

local function ScanShopItems(uiFrameName, fallbackItems, scanMode)
    local result, seen = {}, {}
    local targetStr = tostring(uiFrameName or "")
    local targetLower = targetStr:lower()
    local targetCompact = targetLower:gsub("[%s_%-]+", "")
    local isAnubisScan = targetLower:find("anubis", 1, true) ~= nil
    local isSeedScan = (scanMode == "seed") or (targetCompact:find("seedshop", 1, true) ~= nil)

    local function addItem(name, objNameLower, parentNameLower)
        if type(name) ~= "string" then return end
        local clean = (StipFlavourText(name) or name):gsub("%s+", " "):gsub("^%s*(.-)%s*$", "%1")
        if scanMode == "egg" and fallbackItems and table.find(fallbackItems, name) then
            local key = CanonicalItemKey(clean)
            if key ~= "" and not seen[key] then seen[key] = true table.insert(result, clean) end
            return
        end
        if IsBlockedShopLabel(clean, isAnubisScan, isSeedScan) then return end
        if scanMode and not MatchesShopCategory(clean, scanMode, objNameLower, parentNameLower) then return end
        local key = CanonicalItemKey(clean)
        if key ~= "" and not seen[key] then seen[key] = true table.insert(result, clean) end
    end

    pcall(function()
        local candidateGuis = {}
        local exactGui = PlayerGui:FindFirstChild(targetStr)
        if exactGui then table.insert(candidateGuis, exactGui) end
        for _, gui in ipairs(PlayerGui:GetChildren()) do
            if gui:IsA("ScreenGui") and not table.find(candidateGuis, gui) then
                local gName = gui.Name:lower()
                if gName:find(targetLower, 1, true) or (targetCompact ~= "" and gName:gsub("[%s_%-]+", ""):find(targetCompact, 1, true)) then
                    table.insert(candidateGuis, gui)
                end
            end
        end
        for _, targetGui in ipairs(candidateGuis) do
            for _, obj in ipairs(targetGui:GetDescendants()) do
                if obj:IsA("GuiObject") and not obj:IsA("UIComponent") then
                    local dName = obj.Name:lower()
                    local pName = (obj.Parent and obj.Parent.Name:lower()) or ""
                    local attrName = obj:GetAttribute("ItemName") or obj:GetAttribute("SeedName") or obj:GetAttribute("Item") or obj:GetAttribute("Name")
                    if type(attrName) == "string" and attrName ~= "" then addItem(attrName, dName, pName) end
                    if obj:IsA("TextLabel") and obj.Text ~= "" and obj.TextTransparency < 0.9 then
                        if not dName:find("price", 1, true) and not dName:find("cost", 1, true) and not dName:find("stock", 1, true) then
                            addItem(obj.Text, dName, pName)
                        end
                    end
                    if obj.Parent and obj.Parent:IsA("ScrollingFrame") then addItem(obj.Name, dName, pName) end
                end
            end
        end
    end)

    for _, itemName in ipairs(fallbackItems or {}) do addItem(itemName, "", "") end
    return result
end

local function IsAutoBuyChristmasEnabled()
    return enabled["Auto Buy Christmast Seeds & Jingle Bells"] == true
        or ChristmasShopState.Active == true
        or (getgenv().ZedHubConfig.ChristmasEventShop.Active == true)
end

local scannedFruits, scannedMutations, scannedVariants = {}, {}, {"Normal", "Silver", "Gold", "Rainbow"}
local function RefreshPreventScan()
    table.clear(scannedFruits)
    pcall(function()
        for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
            if obj:IsA("ModuleScript") and (obj.Name:find("Crop") or obj.Name:find("Fruit")) then
                local ok, data = pcall(require, obj)
                if ok and type(data) == "table" then
                    for key in pairs(data) do
                        if type(key) == "string" and not key:find("Frame") and not key:find("UI") and #key > 2 and not table.find(scannedFruits, key) then
                            table.insert(scannedFruits, key)
                        end
                    end
                end
            end
        end
    end)
    pcall(function()
        local bp = LocalPlayer:FindFirstChild("Backpack")
        if bp then
            for _, tool in ipairs(bp:GetChildren()) do
                if tool:IsA("Tool") then
                    local cleanName = StipFlavourText(tool.Name) or tool.Name
                    if not table.find(scannedFruits, cleanName) then table.insert(scannedFruits, cleanName) end
                end
            end
        end
    end)
    if #scannedFruits == 0 then
        scannedFruits = {"Golden Peach","Meyer Lemon","Carnival Pumpkin","Kniphofia","Turnip","Parsley","Aurum Spire","Alien Apple","Elder Strawberry","Crimson Thorn","Octobloom","Zinkle","Dragon Fruit","Ember Lily","Sugar Apple","Burning Bud","Giant Pinecone","Romanesco","Carrot","Strawberry","Blueberry","Tomato","Watermelon","Pumpkin","Apple","Grape","Cactus"}
    end
    scannedMutations = {"Gigantic","Golden","Rainbow","Shocked","Frozen","Glossy","Wet","Chilled","Sandy","Pollinated","Bloodlit","Eclipsed","Aurora","Celestial","Dawnbound"}
end
RefreshPreventScan()

local function ShouldPreventItem(tool)
    if not enabled["Enable Prevent Mode"] then return false end
    local rawName = tool.Name
    local cleanName = StipFlavourText(rawName) or rawName
    for _, fName in ipairs(enabled["Prevent Sell Fruits"] or {}) do
        if cleanName:lower() == fName:lower() or rawName:lower():find(fName:lower()) then return true end
    end
    local mut = tool:GetAttribute("Mutation") or tool:GetAttribute("m")
    if mut and table.find(enabled["Prevent Sell Mutation"] or {}, tostring(mut)) then return true end
    for _, mName in ipairs(enabled["Prevent Sell Mutation"] or {}) do
        if rawName:lower():find("%[" .. mName:lower() .. "%]") then return true end
    end
    local var = tool:GetAttribute("Variant") or tool:GetAttribute("v")
    if var and table.find(enabled["Prevent Sell Variant"] or {}, tostring(var)) then return true end
    return false
end

local sellFunction = {
    Sell = function()
        pcall(function()
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local oldCFrame = char.HumanoidRootPart.CFrame
                char.HumanoidRootPart.CFrame = CFrame.new(36.5854721, 2.76619363, 0.426784277, 0, 0, -1, 0, 1, 0, 1, 0, 0)
                task.wait(0.2)
                if gameEvents:FindFirstChild("Sell_Item") then gameEvents.Sell_Item:FireServer()
                elseif gameEvents:FindFirstChild("SellFruit") then gameEvents.SellFruit:FireServer()
                elseif gameEvents:FindFirstChild("Sell_Crop") then gameEvents.Sell_Crop:FireServer() end
                task.wait(0.2)
                char.HumanoidRootPart.CFrame = oldCFrame
            end
        end)
    end
}
sellFunction.CallSell = function()
    if not enabled["Auto Sell"] then return end
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if not bp then return end
    local count = 0
    for _, child in ipairs(bp:GetChildren()) do
        if child:IsA("Tool") then
            local n = child.Name:lower()
            local isSafe = not (n:find("trowel") or n:find("shovel") or n:find("can") or n:find("sprinkler") or n:find("wand") or n:find("egg") or n:find("seed") or n:find("pet") or n:find("basket") or n:find("jar"))
            if isSafe and ((child:GetAttribute("b") == "j") or not child:GetAttribute("d")) and not ShouldPreventItem(child) then
                count += 1
            end
        end
    end
    if count > 0 then sellFunction.Sell() end
end

local tf = nil
local function maxInv()
    if not tf and type(ToolFunction) == "table" and type(ToolFunction.IsMaxInventory) == "function" then tf = ToolFunction end
    if not tf and type(getnilinstances) == "function" then
        for _, x in ipairs(getnilinstances()) do
            if x:IsA("ModuleScript") and x.Name:lower():find("toolfunction", 1, true) then
                local ok, r = pcall(require, x)
                if ok and type(r) == "table" and type(r.IsMaxInventory) == "function" then tf = r break end
            end
        end
    end
    return tf and select(2, pcall(tf.IsMaxInventory)) == true
end

local toolFunction = {
    IsMaxInventory = function()
        if maxInv() then return true end
        local count = 0
        pcall(function()
            local bp = LocalPlayer:FindFirstChild("Backpack")
            if bp then count += #bp:GetChildren() end
            if LocalPlayer.Character then
                for _, v in ipairs(LocalPlayer.Character:GetChildren()) do if v:IsA("Tool") then count += 1 end end
            end
        end)
        return count >= 20
    end
}

local function FindCollectRemote()
    local cropsFolder = gameEvents:FindFirstChild("Crops")
    local direct = cropsFolder and cropsFolder:FindFirstChild("Collect")
    if direct and direct:IsA("RemoteEvent") then return direct end
    local fallback = gameEvents:FindFirstChild("Collect", true)
    return (fallback and fallback:IsA("RemoteEvent")) and fallback or nil
end

local function FindChristmasSellInventoryRemote()
    local found = nil
    pcall(function()
        local eventsRoot = gameEvents and gameEvents:FindFirstChild("Events")
        local xmas = eventsRoot and eventsRoot:FindFirstChild("Christmas2026Event")
        local direct = xmas and xmas:FindFirstChild("ChristmasSellInventoryRE")
        if direct and direct:IsA("RemoteEvent") then found = direct return end
        for _, root in ipairs({ xmas, eventsRoot, gameEvents, ReplicatedStorage }) do
            if root then
                for _, desc in ipairs(root:GetDescendants()) do
                    if desc.Name == "ChristmasSellInventoryRE" and desc:IsA("RemoteEvent") then found = desc return end
                end
            end
        end
    end)
    return found
end

local function FireChristmasSellInventoryAll(rem)
    local target = rem or FindChristmasSellInventoryRemote()
    if not target or christmasSubmitAllBusy then return false end
    christmasSubmitAllBusy = true
    local ok = pcall(function() if IsAutoSubmitAllFestiveFruitActive() then target:FireServer("All") end end)
    christmasSubmitAllBusy = false
    return ok
end

local function FindAncientArcRestartRemote()
    local found = nil
    pcall(function()
        local eventsRoot = gameEvents:FindFirstChild("Events")
        local anubis = eventsRoot and eventsRoot:FindFirstChild("AnubisEvent")
        local arc = anubis and anubis:FindFirstChild("AncientArc")
        local direct = arc and arc:FindFirstChild("Restart")
        if direct and (direct:IsA("RemoteFunction") or direct:IsA("RemoteEvent")) then found = direct return end
        for _, root in ipairs({ arc, anubis, eventsRoot, gameEvents, ReplicatedStorage }) do
            if root then
                for _, obj in ipairs(root:GetDescendants()) do
                    if (obj:IsA("RemoteFunction") or obj:IsA("RemoteEvent")) and obj:GetFullName():lower():find("ancientarc", 1, true) and obj.Name:lower():find("restart", 1, true) then
                        found = obj return
                    end
                end
            end
        end
    end)
    return found
end

local function FireAncientArcRestart(rem)
    if not rem or ancientArcRestartBusy then return false end
    ancientArcRestartBusy = true
    local ok = pcall(function()
        if not IsAncientArcRestartActive() then return end
        local payload = { Token = tonumber(getgenv().ZedHubConfig.AncientArcToken) or 1 }
        if rem:IsA("RemoteFunction") then rem:InvokeServer(payload) else rem:FireServer(payload) end
    end)
    ancientArcRestartBusy = false
    return ok
end

local function FindNaughtyOrNiceSubmitRemote()
    local found = nil
    pcall(function()
        local eventsRoot = gameEvents and gameEvents:FindFirstChild("Events")
        local xmas = eventsRoot and eventsRoot:FindFirstChild("Christmas2026Event")
        local nn = xmas and xmas:FindFirstChild("NaughtyOrNice")
        local direct = nn and nn:FindFirstChild("Submit")
        if direct and direct:IsA("RemoteEvent") then found = direct return end
        for _, root in ipairs({ nn, xmas, eventsRoot, gameEvents, ReplicatedStorage }) do
            if root then
                for _, desc in ipairs(root:GetDescendants()) do
                    if desc.Name == "Submit" and desc:IsA("RemoteEvent") and desc:GetFullName():lower():find("naughtyornice", 1, true) then found = desc return end
                end
            end
        end
    end)
    return found
end

local function FireNaughtyOrNiceSubmit(rem)
    local target = rem or FindNaughtyOrNiceSubmitRemote()
    if not target or naughtyOrNiceSubmitBusy then return false end
    naughtyOrNiceSubmitBusy = true
    local ok = pcall(function() if IsNaughtyOrNiceSubmitActive() then target:FireServer("All") end end)
    naughtyOrNiceSubmitBusy = false
    return ok
end

-- Festive & Naughty Or Nice Harvest Helpers
do
    local festCache, festClock, festBusy = {}, 0, false
    local function isFestivePlant(nameStr)
        local s = tostring(nameStr or ""):lower()
        return s:find("festive", 1, true) or s:find("christ", 1, true) or s:find("jingle", 1, true)
            or s:find("candy", 1, true) or s:find("peppermint", 1, true) or s:find("mistletoe", 1, true) or s:find("nutcracker", 1, true)
    end
    rawset(getgenv(), "ZedHarvestFestiveOnce", function(forceRefresh)
        if festBusy or maxInv() then return end
        local rem = FindCollectRemote()
        if not rem then return end
        festBusy = true
        pcall(function()
            if forceRefresh or (os.clock() - festClock) >= 4 then
                festClock = os.clock()
                table.clear(festCache)
                for _, desc in ipairs(workspace:GetDescendants()) do
                    if desc.Name == "Plants_Physical" then
                        for _, plant in ipairs(desc:GetChildren()) do
                            if plant:GetAttribute("Favorited") ~= true and isFestivePlant(plant.Name) then table.insert(festCache, plant) end
                        end
                    end
                end
            end
            local batch = {}
            for _, plant in ipairs(festCache) do
                if not (IsAutoCollectFestiveFruitActive() or IsRequiredPlantCollectActive()) then break end
                if plant and plant.Parent then
                    for _, folderKey in ipairs({"Fruits", "Fruit_Spawn"}) do
                        local sub = plant:FindFirstChild(folderKey)
                        if sub then
                            for _, item in ipairs(sub:GetDescendants()) do
                                if (item:IsA("BasePart") or item:IsA("Model")) and item:GetAttribute("Favorited") ~= true then table.insert(batch, item) end
                            end
                        end
                    end
                end
            end
            if #batch > 0 and (IsAutoCollectFestiveFruitActive() or IsRequiredPlantCollectActive()) then pcall(rem.FireServer, rem, batch) end
        end)
        festBusy = false
    end)

    local giftSubmitBusy = false
    rawset(getgenv(), "ZedSubmitChristmasGiftV2Once", function()
        if giftSubmitBusy or not (getgenv().ZedHubConfig.AutoSubmit or enabled["Auto Submit Required Fruit"]) then return false end
        local rem = nil
        pcall(function()
            local ev = gameEvents and gameEvents:FindFirstChild("Events")
            local xmas = ev and ev:FindFirstChild("Christmas2026Event")
            rem = xmas and xmas:FindFirstChild("ChristmasGiftV2_SubmitAll")
            if not rem then
                for _, desc in ipairs(ReplicatedStorage:GetDescendants()) do
                    if desc.Name == "ChristmasGiftV2_SubmitAll" and desc:IsA("RemoteEvent") then rem = desc break end
                end
            end
        end)
        if not rem then return false end
        giftSubmitBusy = true
        local ok = pcall(function() rem:FireServer() end)
        giftSubmitBusy = false
        return ok
    end)
end

-- =========================================================================
-- TRADE WORLD UI LAYOUT (PURPLE DAHLIA GLASS + RAINBOW BORDER)
-- =========================================================================
local ScreenGui = Create("ScreenGui", {
    Name = "ZedHubUI",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, ParentGui)

-- Floating Minimize Button (Serif "Z")
local MiniContainer = Create("Frame", {
    Name = "ZedHubMini",
    Size = UDim2.fromOffset(62, 62),
    Position = UDim2.new(0, 20, 0.25, 0),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 100,
}, ScreenGui)

local RainbowHalo = Create("Frame", {
    Size = UDim2.fromScale(1, 1),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = Color3.new(1, 1, 1),
    BackgroundTransparency = 0.55,
    ZIndex = 100,
}, MiniContainer)
Corner(RainbowHalo, 999)
table.insert(RainbowGradients, Create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 64, 129)),
        ColorSequenceKeypoint.new(0.25, Color3.fromRGB(168, 85, 247)),
        ColorSequenceKeypoint.new(0.50, Color3.fromRGB(56, 189, 248)),
        ColorSequenceKeypoint.new(0.75, Color3.fromRGB(52, 211, 153)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 64, 129)),
    })
}, RainbowHalo))

local MiniBtn = Create("TextButton", {
    Size = UDim2.fromOffset(50, 50),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(26, 10, 40),
    BackgroundTransparency = 0.08,
    Text = "",
    AutoButtonColor = false,
    ZIndex = 101,
}, MiniContainer)
Corner(MiniBtn, 999)

local OuterRing = Create("Frame", { Size = UDim2.fromOffset(42, 42), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 102 }, MiniBtn)
Corner(OuterRing, 999)
Stroke(OuterRing, Color3.fromRGB(192, 132, 252), 1.4, 0.25)

local InnerRing = Create("Frame", { Size = UDim2.fromOffset(36, 36), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 102 }, MiniBtn)
Corner(InnerRing, 999)
Stroke(InnerRing, Color3.fromRGB(147, 51, 234), 1.0, 0.4)

Create("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "Z",
    TextColor3 = Color3.fromRGB(216, 140, 255),
    TextSize = 26,
    Font = Enum.Font.Bodoni,
    TextStrokeColor3 = Color3.fromRGB(168, 85, 247),
    TextStrokeTransparency = 0.6,
    ZIndex = 103,
}, MiniBtn)
MakeDraggable(MiniBtn, MiniContainer)

-- Main Window
local MainFrame = Create("Frame", {
    Name = "MainFrame",
    Size = UDim2.fromOffset(600, 355),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Theme.BgMain,
    BackgroundTransparency = 0.18,
    ClipsDescendants = true,
}, ScreenGui)
Corner(MainFrame, 12)
AddRainbowBorder(MainFrame, 2)

-- Topbar
local Topbar = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = Theme.BgSidebar,
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
}, MainFrame)
MakeDraggable(Topbar, MainFrame)
Create("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = Theme.Border, BackgroundTransparency = 0.4, BorderSizePixel = 0 }, Topbar)

Create("TextLabel", {
    Size = UDim2.fromOffset(88, 42),
    Position = UDim2.fromOffset(16, 0),
    BackgroundTransparency = 1,
    Text = "ZedHub",
    TextColor3 = Theme.TextWhite,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, Topbar)

local Badge = Create("Frame", {
    Size = UDim2.fromOffset(80, 22),
    Position = UDim2.fromOffset(96, 10),
    BackgroundColor3 = Theme.BadgePurple,
    BackgroundTransparency = 0.15,
}, Topbar)
Corner(Badge, 11)
Create("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "GAG MAIN",
    TextColor3 = Theme.TextWhite,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
}, Badge)

local FpsPill = Create("Frame", {
    Size = UDim2.fromOffset(64, 22),
    Position = UDim2.new(1, -136, 0, 10),
    BackgroundColor3 = Theme.BgCard,
    BackgroundTransparency = 0.25,
}, Topbar)
Corner(FpsPill, 11)
Stroke(FpsPill, Theme.Border, 1, 0.3)
local FpsLabel = Create("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "60 FPS",
    TextColor3 = Color3.fromRGB(250, 204, 21),
    TextSize = 11,
    Font = Enum.Font.GothamBold,
}, FpsPill)

local MinBtn = Create("TextButton", { Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -64, 0, 8), BackgroundTransparency = 1, Text = "–", TextColor3 = Theme.TextWhite, TextSize = 18, Font = Enum.Font.GothamBold }, Topbar)
local CloseBtn = Create("TextButton", { Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -34, 0, 8), BackgroundTransparency = 1, Text = "×", TextColor3 = Theme.TextWhite, TextSize = 20, Font = Enum.Font.GothamBold }, Topbar)

-- Sidebar
local Sidebar = Create("Frame", {
    Size = UDim2.new(0, 124, 1, -42),
    Position = UDim2.fromOffset(0, 42),
    BackgroundColor3 = Theme.BgSidebar,
    BackgroundTransparency = 0.25,
    BorderSizePixel = 0,
}, MainFrame)
Create("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = Theme.Border, BackgroundTransparency = 0.4, BorderSizePixel = 0 }, Sidebar)

local TabList = Create("Frame", { Size = UDim2.new(1, 0, 1, -46), Position = UDim2.fromOffset(0, 8), BackgroundTransparency = 1 }, Sidebar)
Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, TabList)

local UserFooter = Create("Frame", { Size = UDim2.new(1, 0, 0, 40), Position = UDim2.new(0, 0, 1, -40), BackgroundTransparency = 1 }, Sidebar)
Create("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = Theme.Border, BackgroundTransparency = 0.4, BorderSizePixel = 0 }, UserFooter)
local StatusDot = Create("Frame", { Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(12, 16), BackgroundColor3 = Theme.Success }, UserFooter)
Corner(StatusDot, 4)
Create("TextLabel", {
    Size = UDim2.new(1, -30, 1, 0),
    Position = UDim2.fromOffset(26, 0),
    BackgroundTransparency = 1,
    Text = LocalPlayer.Name,
    TextColor3 = Theme.TextWhite,
    TextSize = 11,
    Font = Enum.Font.GothamSemibold,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
}, UserFooter)

-- Content Area
local ContentArea = Create("Frame", {
    Size = UDim2.new(1, -124, 1, -42),
    Position = UDim2.fromOffset(124, 42),
    BackgroundTransparency = 1,
}, MainFrame)

-- Side Pop-up Dropdown
local PopupBackdrop = Create("TextButton", {
    Name = "DropdownBackdrop",
    Size = UDim2.new(1, 0, 1, -42),
    Position = UDim2.fromOffset(0, 42),
    BackgroundTransparency = 1,
    Text = "",
    Visible = false,
    ZIndex = 49,
}, MainFrame)

local PopupOverlay = Create("Frame", {
    Name = "DropdownPopupOverlay",
    Size = UDim2.new(0, 215, 1, -56),
    Position = UDim2.new(1, -223, 0, 48),
    BackgroundColor3 = Color3.fromRGB(28, 12, 42),
    BackgroundTransparency = 0.22,
    Visible = false,
    ZIndex = 50,
}, MainFrame)
Corner(PopupOverlay, 10)
AddRainbowBorder(PopupOverlay, 1.8)

local PopupSearch = Create("TextBox", {
    Size = UDim2.new(1, -16, 0, 30),
    Position = UDim2.fromOffset(8, 8),
    BackgroundColor3 = Color3.fromRGB(45, 20, 66),
    BackgroundTransparency = 0.35,
    PlaceholderText = "Search...",
    PlaceholderColor3 = Theme.TextMuted,
    Text = "",
    TextColor3 = Theme.TextWhite,
    TextSize = 12,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false,
    ZIndex = 51,
}, PopupOverlay)
Corner(PopupSearch, 6)
Stroke(PopupSearch, Theme.Accent, 1, 0.5)

local PopupScroll = Create("ScrollingFrame", {
    Size = UDim2.new(1, -14, 1, -52),
    Position = UDim2.fromOffset(7, 44),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Accent,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ZIndex = 51,
}, PopupOverlay)
Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, PopupScroll)

local ActivePopupBtn, PopupSearchConn = nil, nil
local function ClosePopup()
    PopupOverlay.Visible = false
    PopupBackdrop.Visible = false
    ActivePopupBtn = nil
end
PopupBackdrop.MouseButton1Click:Connect(ClosePopup)

MinBtn.MouseButton1Click:Connect(function()
    ClosePopup()
    MainFrame.Visible = false
    MiniContainer.Visible = true
end)
MiniBtn.MouseButton1Click:Connect(function()
    MiniContainer.Visible = false
    MainFrame.Visible = true
end)
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Tab System
local Tabs = {}
local function CreateTab(name, order)
    local Btn = Create("TextButton", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Theme.BgCard, BackgroundTransparency = 1, Text = "", LayoutOrder = order }, TabList)
    local Indicator = Create("Frame", { Size = UDim2.new(0, 3, 0, 18), Position = UDim2.fromOffset(0, 7), BackgroundColor3 = Theme.Accent, Visible = false }, Btn)
    Corner(Indicator, 2)
    local Label = Create("TextLabel", { Size = UDim2.new(1, -18, 1, 0), Position = UDim2.fromOffset(14, 0), BackgroundTransparency = 1, Text = name, TextColor3 = Theme.TextMuted, TextSize = 12, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left }, Btn)
    local Page = Create("ScrollingFrame", { Size = UDim2.new(1, -16, 1, -14), Position = UDim2.fromOffset(8, 7), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false }, ContentArea)
    Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, Page)
    Create("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8) }, Page)

    Tabs[name] = { Btn = Btn, Label = Label, Indicator = Indicator, Page = Page }
    local function Select()
        ClosePopup()
        for _, t in pairs(Tabs) do
            t.Page.Visible = false
            t.Indicator.Visible = false
            t.Label.TextColor3 = Theme.TextMuted
            t.Btn.BackgroundTransparency = 1
        end
        Page.Visible = true
        Indicator.Visible = true
        Label.TextColor3 = Theme.TextWhite
        Btn.BackgroundTransparency = 0.45
    end
    Btn.MouseButton1Click:Connect(Select)
    return Page, Select
end

local function CreateAccordion(parent, title, defaultOpen)
    local Wrapper = Create("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Theme.BgCard, BackgroundTransparency = 0.35 }, parent)
    Corner(Wrapper, 8)
    Stroke(Wrapper, Theme.Border, 1, 0.35)
    Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, Wrapper)

    local Header = Create("TextButton", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Text = "", LayoutOrder = 1 }, Wrapper)
    Create("TextLabel", { Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = title, TextColor3 = Theme.TextWhite, TextSize = 13, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left }, Header)
    local Arrow = Create("TextLabel", { Size = UDim2.fromOffset(24, 34), Position = UDim2.new(1, -28, 0, 0), BackgroundTransparency = 1, Text = defaultOpen and "v" or ">", TextColor3 = Theme.AccentGlow, TextSize = 12, Font = Enum.Font.GothamBold }, Header)

    local Body = Create("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = defaultOpen or false, LayoutOrder = 2 }, Wrapper)
    Create("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, Body)
    Create("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 10) }, Body)

    Header.MouseButton1Click:Connect(function()
        Body.Visible = not Body.Visible
        Arrow.Text = Body.Visible and "v" or ">"
    end)
    return Body
end

local function AddToggle(parent, text, default, callback)
    local Row = Create("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1 }, parent)
    Create("TextLabel", { Size = UDim2.new(1, -50, 1, 0), BackgroundTransparency = 1, Text = text, TextColor3 = Theme.TextWhite, TextSize = 12, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left }, Row)
    local state = default or false
    local Switch = Create("TextButton", { Size = UDim2.fromOffset(40, 20), Position = UDim2.new(1, -40, 0.5, -10), BackgroundColor3 = state and Theme.Accent or Theme.ToggleOff, Text = "" }, Row)
    Corner(Switch, 10)
    local Knob = Create("Frame", { Size = UDim2.fromOffset(14, 14), Position = state and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3), BackgroundColor3 = Theme.TextWhite }, Switch)
    Corner(Knob, 7)
    Switch.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(Switch, TweenInfo.new(0.15), { BackgroundColor3 = state and Theme.Accent or Theme.ToggleOff }):Play()
        TweenService:Create(Knob, TweenInfo.new(0.15), { Position = state and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3) }):Play()
        if callback then callback(state) end
    end)
end

local function AddButton(parent, labelText, btnText, isPrimary, callback)
    local Row = Create("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1 }, parent)
    Create("TextLabel", { Size = UDim2.new(0.55, 0, 1, 0), BackgroundTransparency = 1, Text = labelText, TextColor3 = Theme.TextWhite, TextSize = 12, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left }, Row)
    local Btn = Create("TextButton", { Size = UDim2.new(0.42, 0, 0, 26), Position = UDim2.new(0.58, 0, 0.5, -13), BackgroundColor3 = isPrimary and Theme.Accent or Theme.BgInput, BackgroundTransparency = isPrimary and 0.1 or 0.3, Text = btnText, TextColor3 = Theme.TextWhite, TextSize = 12, Font = Enum.Font.GothamBold }, Row)
    Corner(Btn, 6)
    if not isPrimary then Stroke(Btn, Theme.Border, 1, 0.3) end
    Btn.MouseButton1Click:Connect(function() if callback then callback(Btn) end end)
    return Btn
end

local function AddInput(parent, labelText, placeholder, defaultVal, callback)
    local Row = Create("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 }, parent)
    Create("TextLabel", { Size = UDim2.new(0.45, 0, 1, 0), BackgroundTransparency = 1, Text = labelText, TextColor3 = Theme.TextWhite, TextSize = 12, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left }, Row)
    local Box = Create("TextBox", { Size = UDim2.new(0.52, 0, 0, 24), Position = UDim2.new(0.48, 0, 0.5, -12), BackgroundColor3 = Theme.BgInput, BackgroundTransparency = 0.25, PlaceholderText = placeholder or "", PlaceholderColor3 = Theme.TextMuted, Text = defaultVal or "", TextColor3 = Theme.TextWhite, TextSize = 11, Font = Enum.Font.GothamMedium, ClearTextOnFocus = false }, Row)
    Corner(Box, 6)
    Stroke(Box, Theme.Border, 1, 0.35)
    Box.FocusLost:Connect(function() if callback then callback(Box.Text, Box) end end)
    return Box
end

local function AddDropdown(parent, labelText, options, defaultText, callback, shopGuiName, scanMode, disableScan)
    local Row = Create("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1 }, parent)
    Create("TextLabel", { Size = UDim2.new(0.55, 0, 1, 0), BackgroundTransparency = 1, Text = labelText, TextColor3 = Theme.TextWhite, TextSize = 12, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left }, Row)
    local DropBtn = Create("TextButton", { Size = UDim2.new(0.42, 0, 0, 24), Position = UDim2.new(0.58, 0, 0.5, -12), BackgroundColor3 = Theme.BgInput, BackgroundTransparency = 0.25, Text = (defaultText or "Select") .. "  >", TextColor3 = Theme.TextWhite, TextSize = 11, Font = Enum.Font.GothamMedium, TextTruncate = Enum.TextTruncate.AtEnd }, Row)
    Corner(DropBtn, 6)
    Stroke(DropBtn, Theme.Border, 1, 0.35)

    local selectedMap = {}
    local currentOptions = options

    local function OpenPopup()
        if PopupOverlay.Visible and ActivePopupBtn == DropBtn then ClosePopup() return end
        if not disableScan and shopGuiName then
            currentOptions = ScanShopItems(shopGuiName, options, scanMode)
        end
        ActivePopupBtn = DropBtn
        PopupBackdrop.Visible = true
        PopupOverlay.Visible = true
        PopupSearch.Text = ""

        for _, child in ipairs(PopupScroll:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end

        local itemButtons = {}
        for _, opt in ipairs(currentOptions) do
            local isSel = selectedMap[opt] == true
            local ItemBtn = Create("TextButton", {
                Size = UDim2.new(1, -4, 0, 28),
                BackgroundColor3 = Color3.fromRGB(126, 34, 206),
                BackgroundTransparency = isSel and 0.45 or 0.85,
                Text = (isSel and "  [x] " or "  [ ] ") .. opt,
                TextColor3 = Theme.TextWhite,
                TextSize = 12,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 52,
            }, PopupScroll)
            Corner(ItemBtn, 6)

            ItemBtn.MouseButton1Click:Connect(function()
                selectedMap[opt] = not selectedMap[opt]
                local nowSel = selectedMap[opt]
                ItemBtn.Text = (nowSel and "  [x] " or "  [ ] ") .. opt
                ItemBtn.BackgroundTransparency = nowSel and 0.45 or 0.85
                local chosen = {}
                for k, v in pairs(selectedMap) do if v then table.insert(chosen, k) end end
                DropBtn.Text = (#chosen > 0 and table.concat(chosen, ", ") or (defaultText or "Select")) .. "  >"
                if callback then callback(chosen) end
            end)
            table.insert(itemButtons, { btn = ItemBtn, lower = opt:lower() })
        end

        if PopupSearchConn then PopupSearchConn:Disconnect() end
        PopupSearchConn = PopupSearch:GetPropertyChangedSignal("Text"):Connect(function()
            local q = PopupSearch.Text:lower()
            for _, item in ipairs(itemButtons) do
                item.btn.Visible = (q == "" or item.lower:find(q, 1, true) ~= nil)
            end
        end)
    end

    DropBtn.MouseButton1Click:Connect(OpenPopup)
    return function()
        if not disableScan and shopGuiName then
            currentOptions = ScanShopItems(shopGuiName, options, scanMode)
        end
    end
end

-- =========================================================================
-- TABS (TRADE WORLD STYLE)
-- =========================================================================
local InfoPage, SelectInfo = CreateTab("Info", 1)
local EventPage = CreateTab("Event", 2)
local ShopPage = CreateTab("Shop", 3)
local SellingPage = CreateTab("Auto Selling", 4)
local SettingsPage = CreateTab("Settings", 5)

-- 1. INFO
local WelcomeCard = Create("Frame", { Size = UDim2.new(1, 0, 0, 68), BackgroundColor3 = Theme.BgCard, BackgroundTransparency = 0.35 }, InfoPage)
Corner(WelcomeCard, 8)
Stroke(WelcomeCard, Theme.Border, 1, 0.35)
Create("TextLabel", { Size = UDim2.new(1, -24, 0, 24), Position = UDim2.fromOffset(14, 12), BackgroundTransparency = 1, Text = "Welcome to ZedHub, " .. LocalPlayer.Name .. "!", TextColor3 = Theme.TextWhite, TextSize = 16, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left }, WelcomeCard)
Create("TextLabel", { Size = UDim2.new(1, -24, 0, 18), Position = UDim2.fromOffset(14, 38), BackgroundTransparency = 1, Text = "Grow a Garden: Main Automation is operational.", TextColor3 = Theme.TextMuted, TextSize = 11, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left }, WelcomeCard)

local StatusGrid = Create("Frame", { Size = UDim2.new(1, 0, 0, 118), BackgroundTransparency = 1 }, InfoPage)
Create("UIGridLayout", { CellSize = UDim2.new(0.49, 0, 0, 54), CellPadding = UDim2.new(0.02, 0, 0, 8) }, StatusGrid)
local function AddStatusCard(title, val)
    local Card = Create("Frame", { BackgroundColor3 = Theme.BgCard, BackgroundTransparency = 0.35 }, StatusGrid)
    Corner(Card, 8)
    Stroke(Card, Theme.Border, 1, 0.35)
    Create("TextLabel", { Size = UDim2.new(1, -16, 0, 16), Position = UDim2.fromOffset(12, 9), BackgroundTransparency = 1, Text = title, TextColor3 = Theme.TextMuted, TextSize = 10, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left }, Card)
    local ValLabel = Create("TextLabel", { Size = UDim2.new(1, -16, 0, 20), Position = UDim2.fromOffset(12, 26), BackgroundTransparency = 1, Text = val, TextColor3 = Theme.TextWhite, TextSize = 13, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left }, Card)
    return ValLabel
end
AddStatusCard("EXECUTOR DETECTED", (identifyexecutor and identifyexecutor()) or "Delta")
AddStatusCard("MODE", "GAG MAIN")
local UptimeLabel = AddStatusCard("SESSION UPTIME", "00:00:00")
local PingLabel = AddStatusCard("PING TIME", "0 ms")

local SocialSec = CreateAccordion(InfoPage, "Social Links", true)
AddButton(SocialSec, "ZedHub Discord", "Copy Invite", true, function(btn)
    pcall(function() if setclipboard then setclipboard("https://discord.gg/TtNgpzSxX") end end)
    btn.Text = "Copied!"
    task.delay(1.2, function() if btn and btn.Parent then btn.Text = "Copy Invite" end end)
end)
AddButton(SocialSec, "ZedHub YouTube", "Copy Link", false, function(btn)
    pcall(function() if setclipboard then setclipboard("https://youtube.com/@zedhub") end end)
    btn.Text = "Copied!"
    task.delay(1.2, function() if btn and btn.Parent then btn.Text = "Copy Link" end end)
end)

local ConsoleSec = CreateAccordion(InfoPage, "Console Output", true)
local ConsoleScroll = Create("ScrollingFrame", {
    Size = UDim2.new(1, 0, 0, 96),
    BackgroundColor3 = Theme.BgInput,
    BackgroundTransparency = 0.3,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 2,
}, ConsoleSec)
Corner(ConsoleScroll, 6)
Stroke(ConsoleScroll, Theme.Border, 1, 0.5)
Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, ConsoleScroll)
Create("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, ConsoleScroll)

local consoleLogCount, lastBuyLogKey, lastBuyLogTime = 0, "", 0
local function AppendConsoleLog(message)
    pcall(function()
        if not ConsoleScroll or not ConsoleScroll.Parent then return end
        consoleLogCount += 1
        local lbls = {}
        for _, c in ipairs(ConsoleScroll:GetChildren()) do if c:IsA("TextLabel") then table.insert(lbls, c) end end
        if #lbls >= 50 then lbls[1]:Destroy() end
        Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Font = Enum.Font.Code,
            Text = "[" .. os.date("%H:%M:%S") .. "] " .. tostring(message or ""),
            TextColor3 = Theme.AccentGlow,
            TextSize = 11,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = consoleLogCount,
        }, ConsoleScroll)
    end)
end
getgenv().ZedHubLog = AppendConsoleLog

AddButton(ConsoleSec, "Clear Output Log", "Clear", false, function()
    for _, c in ipairs(ConsoleScroll:GetChildren()) do if c:IsA("TextLabel") then c:Destroy() end end
    consoleLogCount = 0
    AppendConsoleLog("Console cleared.")
end)

local function SendDiscordWebhookNotice(text)
    local cfg = getgenv().ZedHubConfig.Settings
    if not cfg.WebhookEnabled then return end
    local url = tostring(cfg.WebhookUrl or ""):gsub("^%s*(.-)%s*$", "%1")
    if url == "" or not url:match("^https?://") then return end
    task.spawn(function()
        pcall(function()
            local payload = HttpService:JSONEncode({ content = "[ZedHub] " .. tostring(text or "") })
            local reqFn = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (syn and type(syn.request) == "function" and syn.request)
            if reqFn then reqFn({ Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = payload })
            else HttpService:PostAsync(url, payload, Enum.HttpContentType.ApplicationJson, false) end
        end)
    end)
end

local function LogBoughtItem(itemName, sourceLabel)
    local cleanName = (StipFlavourText(tostring(itemName or "")) or tostring(itemName or "")):gsub("^%s*(.-)%s*$", "%1")
    if cleanName == "" then return end
    local now = os.clock()
    local key = tostring(sourceLabel or "") .. ":" .. cleanName:lower()
    if key == lastBuyLogKey and (now - lastBuyLogTime) < 0.75 then return end
    lastBuyLogKey, lastBuyLogTime = key, now
    local msg = "Terbeli (" .. tostring(sourceLabel or "Shop") .. "): " .. cleanName
    AppendConsoleLog(msg)
    SendDiscordWebhookNotice(msg)
end

-- 2. EVENT
local GiftSec = CreateAccordion(EventPage, "Christmas Gift", true)
AddToggle(GiftSec, "Required Collection Plant", false, function(state)
    requiredPlantCollectActive = state
    getgenv().ZedHubConfig.AutoCollect = state
    enabled["Auto Collect Required Fruit"] = state
    if state and type(rawget(getgenv(), "ZedHarvestFestiveOnce")) == "function" then
        task.spawn(function() pcall(getgenv().ZedHarvestFestiveOnce, true) end)
    end
end)
AddToggle(GiftSec, "Required Submit Plant", false, function(state)
    getgenv().ZedHubConfig.AutoSubmit = state
    enabled["Auto Submit Required Fruit"] = state
    if state and type(rawget(getgenv(), "ZedSubmitChristmasGiftV2Once")) == "function" then
        task.spawn(function() pcall(getgenv().ZedSubmitChristmasGiftV2Once) end)
    end
end)
AddToggle(GiftSec, "Auto Restart", false, function(state)
    getgenv().ZedHubConfig.AutoRestart = state
    enabled["Auto Restart"] = state
    if state then
        local rem = FindAncientArcRestartRemote()
        if rem then task.spawn(function() pcall(FireAncientArcRestart, rem) end) end
    end
end)

local XmasShopSec = CreateAccordion(EventPage, "Christmas Seed & Jingle Bells Shop", true)
AddDropdown(XmasShopSec, "Christmas Seeds Shop", ChristmastSeedsShopItems, "Select Seeds", function(items)
    ChristmasShopState.SelectedSeedItems = items
    getgenv().ZedHubConfig.ChristmasEventShop.SelectedSeedItems = items
    enabled["Christmast Seeds Shop"] = items
end, nil, nil, true)
AddDropdown(XmasShopSec, "Jingle Bells Shop", JingleBellsShopItems, "Select Items", function(items)
    ChristmasShopState.SelectedBellItems = items
    getgenv().ZedHubConfig.ChristmasEventShop.SelectedBellItems = items
    enabled["Jingle Bells Shop"] = items
end, nil, nil, true)
AddToggle(XmasShopSec, "Auto Buy Christmas Seeds & Jingle Bells", false, function(state)
    ChristmasShopState.Active = state
    getgenv().ZedHubConfig.ChristmasEventShop.Active = state
    enabled["Auto Buy Christmast Seeds & Jingle Bells"] = state
end)
AddToggle(XmasShopSec, "Auto Collection Festive Fruit", false, function(state)
    ChristmasShopState.AutoCollectFestiveFruit = state
    getgenv().ZedHubConfig.ChristmasEventShop.AutoCollectFestiveFruit = state
    enabled["Auto Colection Festive Fruit"] = state
    if state and type(rawget(getgenv(), "ZedHarvestFestiveOnce")) == "function" then
        task.spawn(function() pcall(getgenv().ZedHarvestFestiveOnce, true) end)
    end
end)
AddToggle(XmasShopSec, "Auto Submit All Festive Fruit", false, function(state)
    ChristmasShopState.AutoSubmitAllFestiveFruit = state
    getgenv().ZedHubConfig.ChristmasEventShop.AutoSubmitAllFestiveFruit = state
    enabled["Auto Submit All Festive Fruit"] = state
    if state then
        local rem = FindChristmasSellInventoryRemote()
        if rem then task.spawn(function() pcall(FireChristmasSellInventoryAll, rem) end) end
    end
end)

local NnSec = CreateAccordion(EventPage, "Naughty or Nice", false)
AddToggle(NnSec, "Auto Collection Require Fruits", false, function(state)
    naughtyOrNiceCollectActive = state
    getgenv().ZedHubConfig.NaughtyOrNice.AutoCollectRequiredFruits = state
end)
AddToggle(NnSec, "Auto Submit", false, function(state)
    getgenv().ZedHubConfig.NaughtyOrNice.AutoSubmit = state
    if state then
        local rem = FindNaughtyOrNiceSubmitRemote()
        if rem then task.spawn(function() pcall(FireNaughtyOrNiceSubmit, rem) end) end
    end
end)

local AnubisSec = CreateAccordion(EventPage, "Anubis Scale", false)
AddToggle(AnubisSec, "Submit High Fruit", false, function(state) getgenv().ZedHubConfig.AnubisScale.SubmitHighFruit = state end)
AddToggle(AnubisSec, "Auto Finish", false, function(state) getgenv().ZedHubConfig.AnubisScale.AutoFinish = state end)

local TurkeySec = CreateAccordion(EventPage, "Turkey Hunt", false)
AddToggle(TurkeySec, "Auto Start Hunt", false, function(state) getgenv().ZedHubConfig.TurkeyHunt.AutoStartHunt = state end)
AddToggle(TurkeySec, "Auto Claim Hunt Item", false, function(state) getgenv().ZedHubConfig.TurkeyHunt.AutoClaimHuntItem = state end)

-- 3. SHOP
local SeedSec = CreateAccordion(ShopPage, "Shop Seed", true)
local RefreshSeedScan = AddDropdown(SeedSec, "Shop Seed List", {}, "Select Seeds", function(items)
    getgenv().ZedHubConfig.MainShopBuy.MainSeed.Items = items
    enabled["Select Seed "] = items
end, "Seed_Shop", "seed")
AddToggle(SeedSec, "Auto Buy (Selected)", false, function(state) SetShopFlag("MainSeed", "Active", state) end)
AddToggle(SeedSec, "Auto Buy All", false, function(state) SetShopFlag("MainSeed", "BuyAll", state) end)

local EggSec = CreateAccordion(ShopPage, "Shop Egg", true)
local RefreshEggScan = AddDropdown(EggSec, "Shop Egg List", ShopEggManualItems, "Select Eggs", function(items)
    getgenv().ZedHubConfig.MainShopBuy.MainEgg.Items = items
    enabled["Select Eggs  "] = items
end, "PetShop_UI", "egg")
AddToggle(EggSec, "Auto Buy (Selected)", false, function(state) SetShopFlag("MainEgg", "Active", state) end)
AddToggle(EggSec, "Auto Buy All", false, function(state) SetShopFlag("MainEgg", "BuyAll", state) end)

local GearSec = CreateAccordion(ShopPage, "Shop Gear", true)
local RefreshGearScan = AddDropdown(GearSec, "Shop Gear List", {}, "Select Gears", function(items)
    getgenv().ZedHubConfig.MainShopBuy.MainGear.Items = items
    enabled["Select Gears"] = items
end, "Gear_Shop", "gear")
AddToggle(GearSec, "Auto Buy (Selected)", false, function(state) SetShopFlag("MainGear", "Active", state) end)
AddToggle(GearSec, "Auto Buy All", false, function(state) SetShopFlag("MainGear", "BuyAll", state) end)

task.defer(function()
    pcall(function()
        if RefreshSeedScan then RefreshSeedScan() end
        if RefreshEggScan then RefreshEggScan() end
        if RefreshGearScan then RefreshGearScan() end
    end)
end)

-- 4. AUTO SELLING
local SellSec = CreateAccordion(SellingPage, "Auto Selling", true)
AddToggle(SellSec, "Allow Sell If Backpack Is Max", false, function(state)
    enabled["Allow Sell If Backpack Is Max"] = state
    getgenv().ZedHubConfig.AllowSellIfBackpackFull = state
end)
AddToggle(SellSec, "Auto Sell", false, function(state)
    enabled["Auto Sell"] = state
    getgenv().ZedHubConfig.AutoSellFruit = state
end)

local PreventSec = CreateAccordion(SellingPage, "Prevent Mode", true)
AddToggle(PreventSec, "Enable Prevent Mode", false, function(state)
    enabled["Enable Prevent Mode"] = state
    getgenv().ZedHubConfig.EnablePreventMode = state
end)
AddDropdown(PreventSec, "Prevent Sell Fruits", scannedFruits, "Select Fruits", function(items)
    enabled["Prevent Sell Fruits"] = items
    getgenv().ZedHubConfig.PreventSellFruits = items
end, nil, nil, true)
AddDropdown(PreventSec, "Prevent Sell Mutation", scannedMutations, "Select Mutations", function(items)
    enabled["Prevent Sell Mutation"] = items
    getgenv().ZedHubConfig.PreventSellMutation = items
end, nil, nil, true)
AddDropdown(PreventSec, "Prevent Sell Variant", scannedVariants, "Select Variants", function(items)
    enabled["Prevent Sell Variant"] = items
    getgenv().ZedHubConfig.PreventSellVariant = items
end, nil, nil, true)

-- 5. SETTINGS
local PerfSec = CreateAccordion(SettingsPage, "Performance", true)
AddToggle(PerfSec, "Mode Performa Ringan", false, function(active)
    getgenv().ZedHubConfig.Settings.PerformanceMode = active
    pcall(function()
        if active then
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 100000
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("PostEffect") then v:SetAttribute("ZedSavedEnabled", v.Enabled) v.Enabled = false end
            end
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") then obj.Material = Enum.Material.SmoothPlastic obj.Reflectance = 0
                elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then obj.Enabled = false end
            end
            AppendConsoleLog("Performance mode ON.")
        else
            Lighting.GlobalShadows = true
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("PostEffect") then v.Enabled = (v:GetAttribute("ZedSavedEnabled") ~= false) end
            end
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then obj.Enabled = true end
            end
            AppendConsoleLog("Performance mode OFF.")
        end
    end)
end)

local WebhookSec = CreateAccordion(SettingsPage, "Discord Webhook", true)
local WebhookBox = AddInput(WebhookSec, "Webhook URL", "https://discord.com/api/webhooks/...", "", function(val)
    local clean = tostring(val or ""):gsub("^%s*(.-)%s*$", "%1")
    getgenv().ZedHubConfig.Settings.WebhookUrl = clean
    if clean ~= "" then AppendConsoleLog("Webhook URL updated.") end
end)
AddToggle(WebhookSec, "Enable Webhook", false, function(state)
    getgenv().ZedHubConfig.Settings.WebhookUrl = tostring(WebhookBox.Text or ""):gsub("^%s*(.-)%s*$", "%1")
    getgenv().ZedHubConfig.Settings.WebhookEnabled = state
    AppendConsoleLog(state and "Webhook enabled." or "Webhook disabled.")
end)

local AfkSec = CreateAccordion(SettingsPage, "Anti AFK", true)
local antiAfkReady = false
AddToggle(AfkSec, "Anti AFK Protection", false, function(active)
    getgenv().ZedHubConfig.Settings.AntiAfk = active
    if active and not antiAfkReady then
        antiAfkReady = true
        pcall(function()
            LocalPlayer.Idled:Connect(function()
                if getgenv().ZedHubConfig.Settings.AntiAfk then
                    local vu = rawget(getgenv(), "VirtualUser") or game:GetService("VirtualUser")
                    if vu then vu:CaptureController() vu:ClickButton2(Vector2.new()) end
                end
            end)
        end)
    end
    AppendConsoleLog(active and "Anti AFK enabled." or "Anti AFK disabled.")
end)

SelectInfo()
AppendConsoleLog("ZedHub GAG MAIN (Trade World Style - Shop Fixed) initialized.")

-- =========================================================================
-- BACKEND LOOPS (100% GAG MAIN LOGIC PRESERVED)
-- =========================================================================
local function Fn14(callback)
    task.spawn(function()
        while ScreenGui and ScreenGui.Parent and task.wait(0.5) do
            pcall(callback)
        end
    end)
end

-- Required Collection Plant & Festive Fruit
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if (IsRequiredPlantCollectActive() or IsAutoCollectFestiveFruitActive()) and not maxInv() then
            local fn = rawget(getgenv(), "ZedHarvestFestiveOnce")
            if type(fn) == "function" then pcall(fn, false) end
            task.wait(0.35)
        else
            task.wait(0.35)
        end
    end
end)

-- Required Submit Plant
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if getgenv().ZedHubConfig.AutoSubmit or enabled["Auto Submit Required Fruit"] then
            local fn = rawget(getgenv(), "ZedSubmitChristmasGiftV2Once")
            if type(fn) == "function" then pcall(fn) end
            task.wait(1.1)
        else
            task.wait(0.35)
        end
    end
end)

-- Auto Restart Ancient Arc
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if IsAncientArcRestartActive() then
            local rem = FindAncientArcRestartRemote()
            if rem then pcall(FireAncientArcRestart, rem) end
            task.wait(1.5)
        else
            task.wait(0.35)
        end
    end
end)

-- Naughty or Nice Submit
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if IsNaughtyOrNiceSubmitActive() then
            local rem = FindNaughtyOrNiceSubmitRemote()
            if rem then pcall(FireNaughtyOrNiceSubmit, rem) end
            task.wait(0.5)
        else
            task.wait(0.25)
        end
    end
end)

-- Auto Submit All Festive Fruit
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if IsAutoSubmitAllFestiveFruitActive() then
            local rem = FindChristmasSellInventoryRemote()
            if rem then pcall(FireChristmasSellInventoryAll, rem) end
            task.wait(1.2)
        else
            task.wait(0.35)
        end
    end
end)

-- Auto Sell
Fn14(function()
    if not enabled["Auto Sell"] then return end
    if not enabled["Allow Sell If Backpack Is Max"] or toolFunction.IsMaxInventory() then
        sellFunction.CallSell()
    end
    task.wait(tonumber(enabled["Delay To Sell Inventory"]) or 1)
end)

-- =========================================================================
-- FIXED STOCK CHECKERS (SEED / GEAR / EGG) & 3 SHOP AUTO BUY LOOPS
-- =========================================================================
local function HasStockInFrame(itemFrame)
    if not itemFrame then return false end

    for _, attrName in ipairs({"Stock", "Amount", "Quantity", "Remaining"}) do
        local val = itemFrame:GetAttribute(attrName)
        if type(val) == "number" then
            return val > 0
        end
    end

    local foundPositive = false
    local foundZeroOrNoStock = false

    for _, desc in ipairs(itemFrame:GetDescendants()) do
        if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and desc.Text ~= "" then
            local raw = tostring(desc.Text)
            local txt = raw:lower():gsub("^%s*(.-)%s*$", "%1")
            local dName = desc.Name:lower()

            if dName:find("stock", 1, true) or txt:find("stock", 1, true) or txt:match("^[xX]%s*%d+") or txt:match("^%d+%s*[xX]") then
                if txt == "no stock" or txt == "sold out" or txt == "out of stock"
                    or txt:match("^[xX]%s*0%s*stock") or txt:match("^0%s*[xX]%s*stock")
                    or txt:match("^[xX]%s*0$") or txt:match("^0%s*[xX]$") then
                    foundZeroOrNoStock = true
                else
                    local n = txt:match("^[xX]%s*(%d+)")
                        or txt:match("^(%d+)%s*[xX]")
                        or txt:match("stock%s*:%s*(%d+)")
                        or txt:match("(%d+)")
                    if n and tonumber(n) > 0 then
                        foundPositive = true
                    end
                end
            end
        end
    end

    if foundPositive then return true end
    if foundZeroOrNoStock then return false end
    return false
end

local function GetStockGeneric(scroll, filterList)
    if not scroll or not scroll.Parent then return nil end

    local gShop = rawget(getgenv(), "shop")
    if type(gShop) == "table" and type(gShop.GetStockGeneric) == "function" then
        local ok, res = pcall(gShop.GetStockGeneric, scroll, "Normal", filterList)
        if ok and res then return res end
    end

    local isBuyAll = (filterList == "no")
    local lookup = {}

    if not isBuyAll then
        if type(filterList) ~= "table" or #filterList == 0 then return nil end
        for _, name in ipairs(filterList) do
            if type(name) == "string" and name ~= "" then
                lookup[CanonicalItemKey(name)] = true
                lookup[StripSuffixKey(name)] = true
            end
        end
    end

    for _, child in ipairs(scroll:GetChildren()) do
        if child:IsA("GuiObject") and not child:IsA("UIComponent") then
            local rawName = child.Name
            local lowerName = rawName:lower()

            if not lowerName:find("padding", 1, true)
                and not lowerName:find("layout", 1, true)
                and not lowerName:find("template", 1, true)
                and not lowerName:find("sample", 1, true)
                and not lowerName:find("divider", 1, true) then

                local cleanName = StipFlavourText(rawName) or rawName
                local matched = isBuyAll
                    or lookup[CanonicalItemKey(rawName)]
                    or lookup[CanonicalItemKey(cleanName)]
                    or lookup[StripSuffixKey(cleanName)]

                if matched and HasStockInFrame(child) then
                    return rawName
                end
            end
        end
    end

    return nil
end

local function HasEggStockInFrame(itemFrame)
    if not itemFrame then return false end
    for _, desc in ipairs(itemFrame:GetDescendants()) do
        if desc:IsA("TextLabel") or desc:IsA("TextButton") then
            local dName = desc.Name:lower()
            if dName == "stock_text" or dName:find("stock", 1, true) then
                local raw = tostring(desc.Text or "")
                local low = raw:lower()
                if low:find("no stock", 1, true) or low:find("x0", 1, true) then
                    return false
                end
                local qty = raw:match("[xX]%s*(%d+)") or raw:match("(%d+)%s*[xX]") or raw:match("(%d+)")
                if qty and tonumber(qty) > 0 then return true end
            end
        end
    end
    return false
end

local function GetEggStockItem(filterList)
    local scroll = GetExactScrollingFrame("PetShop_UI")
    if not scroll then return nil end
    local isBuyAll = (filterList == "no")
    local lookup = {}
    if not isBuyAll then
        if type(filterList) ~= "table" or #filterList == 0 then return nil end
        for _, name in ipairs(filterList) do
            lookup[CanonicalItemKey(name)] = true
            lookup[StripSuffixKey(name)] = true
        end
    end
    for _, child in ipairs(scroll:GetChildren()) do
        if child:IsA("GuiObject") and not child:IsA("UIComponent") then
            local rawName = child.Name
            if (isBuyAll or lookup[CanonicalItemKey(rawName)] or lookup[StripSuffixKey(rawName)]) and HasEggStockInFrame(child) then
                return rawName
            end
        end
    end
    return nil
end

-- 3 Shop Auto Buy Loops
Fn14(function()
    local cfg = getgenv().ZedHubConfig.MainShopBuy.MainGear
    if not cfg.Active then return end
    local v = GetStockGeneric(GetExactScrollingFrame("Gear_Shop"), (#cfg.Items > 0) and cfg.Items or enabled["Select Gears"])
    if v then gameEvents.BuyGearStock:FireServer(v) LogBoughtItem(v, "Auto Buy Gear") end
end)
Fn14(function()
    if not getgenv().ZedHubConfig.MainShopBuy.MainGear.BuyAll then return end
    local v = GetStockGeneric(GetExactScrollingFrame("Gear_Shop"), "no")
    if v then gameEvents.BuyGearStock:FireServer(v) LogBoughtItem(v, "Auto Buy All Gear") end
end)
Fn14(function()
    local cfg = getgenv().ZedHubConfig.MainShopBuy.MainEgg
    if not cfg.Active then return end
    local v = GetEggStockItem((#cfg.Items > 0) and cfg.Items or enabled["Select Eggs  "])
    if v then gameEvents.BuyPetEgg:FireServer(v) LogBoughtItem(v, "Auto Buy Egg") end
end)
Fn14(function()
    if not getgenv().ZedHubConfig.MainShopBuy.MainEgg.BuyAll then return end
    local v = GetEggStockItem("no")
    if v then gameEvents.BuyPetEgg:FireServer(v) LogBoughtItem(v, "Auto Buy All Egg") end
end)
Fn14(function()
    local cfg = getgenv().ZedHubConfig.MainShopBuy.MainSeed
    if not cfg.Active then return end
    local v = GetStockGeneric(GetExactScrollingFrame("Seed_Shop"), (#cfg.Items > 0) and cfg.Items or enabled["Select Seed "])
    if v then gameEvents.BuySeedStock:FireServer("Shop", v) LogBoughtItem(v, "Auto Buy Seed") end
end)
Fn14(function()
    if not getgenv().ZedHubConfig.MainShopBuy.MainSeed.BuyAll then return end
    local v = GetStockGeneric(GetExactScrollingFrame("Seed_Shop"), "no")
    if v then gameEvents.BuySeedStock:FireServer("Shop", v) LogBoughtItem(v, "Auto Buy All Seed") end
end)

-- Christmas Event Shop Loop
task.spawn(function()
    local busy, cachedShopCF, lastScanClock = false, nil, 0
    local function getShopCF()
        if cachedShopCF and (os.clock() - lastScanClock) < 5 then return cachedShopCF end
        lastScanClock = os.clock()
        pcall(function()
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local found, dist0 = nil, math.huge
            for _, v in ipairs(workspace:GetDescendants()) do
                if v:IsA("BasePart") then
                    local n = v:GetFullName():lower()
                    if (n:find("snow", 1, true) or n:find("christma", 1, true) or n:find("jingle", 1, true)) and (n:find("shop", 1, true) or n:find("seed", 1, true) or n:find("stand", 1, true)) then
                        local d = hrp and (v.Position - hrp.Position).Magnitude or 0
                        if d < dist0 then dist0, found = d, v.CFrame end
                    end
                end
            end
            if found then cachedShopCF = found end
        end)
        return cachedShopCF
    end

    while ScreenGui and ScreenGui.Parent do
        if IsAutoBuyChristmasEnabled() and not busy then
            busy = true
            pcall(function()
                local rem = ReplicatedStorage:FindFirstChild("GameEvents") and ReplicatedStorage.GameEvents:FindFirstChild("BuyEventShopStock", true)
                local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local cf = getShopCF()
                if rem and hrp and cf then
                    local old = hrp.CFrame
                    hrp.CFrame = cf * CFrame.new(0, 0, 4)
                    task.wait(0.45)
                    for _, itemName in ipairs(ChristmasShopState.SelectedSeedItems) do
                        if not IsAutoBuyChristmasEnabled() then break end
                        for _, s in ipairs(seedShops) do pcall(function() rem:FireServer(itemName, s) end) task.wait(0.15) end
                        LogBoughtItem(itemName, "Christmas Seeds Shop")
                    end
                    for _, itemName in ipairs(ChristmasShopState.SelectedBellItems) do
                        if not IsAutoBuyChristmasEnabled() then break end
                        for _, s in ipairs(bellShops) do pcall(function() rem:FireServer(itemName, s) end) task.wait(0.15) end
                        LogBoughtItem(itemName, "Jingle Bells Shop")
                    end
                    task.wait(0.35)
                    if hrp and hrp.Parent then hrp.CFrame = old end
                end
            end)
            busy = false
            task.wait(1.2)
        else
            task.wait(0.35)
        end
    end
end)

-- Animasi Rainbow Border + Live Stats (FPS, Uptime, Ping)
local startTime, frameCount, lastTick, rot = os.clock(), 0, os.clock(), 0
RunService.RenderStepped:Connect(function(dt)
    if not ScreenGui or not ScreenGui.Parent then return end
    rot = (rot + dt * 75) % 360
    for _, grad in ipairs(RainbowGradients) do
        if grad and grad.Parent then grad.Rotation = rot end
    end
    frameCount += 1
    local now = os.clock()
    if now - lastTick >= 0.5 then
        FpsLabel.Text = tostring(math.floor(frameCount / (now - lastTick))) .. " FPS"
        frameCount = 0
        lastTick = now
        local elapsed = math.floor(now - startTime)
        UptimeLabel.Text = string.format("%02d:%02d:%02d", math.floor(elapsed / 3600), math.floor((elapsed % 3600) / 60), elapsed % 60)
        local ping = 0
        pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
        PingLabel.Text = tostring(ping) .. " ms"
    end
end)
