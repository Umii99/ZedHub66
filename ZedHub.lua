--[[
    ZEDHUB - PURPLE DAHLIA TRANSPARENT UI (SPEED HUB GLASS STYLE + CHRISTMAS SEED & JINGLE BELLS SHOP + 3 SHOP AUTO BUY FIXED + ANTI AFK + NEON Z CIRCLE MINIMIZE)
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local gameEvents = ReplicatedStorage:WaitForChild("GameEvents", 5) or ReplicatedStorage
local shop = rawget(getgenv(), "shop") or {}
local managers2 = rawget(getgenv(), "managers2") or {}
local fn15 = rawget(getgenv(), "fn15") or function() return false end
local fn16 = rawget(getgenv(), "fn16") or function() return nil end
local collection = rawget(getgenv(), "collection") or {}
local modules = rawget(getgenv(), "modules") or {}

if PlayerGui:FindFirstChild("ZedHubStrictUI") then
    PlayerGui.ZedHubStrictUI:Destroy()
end

-- =========================================================================
-- RESET & CONFIGURATION STATE
-- =========================================================================
getgenv().ZedHubConfig = {
    AutoCollect = false,
    AutoSubmit = false,
    AutoRestart = false,
    AncientArcToken = 1,
    AncientArcRequirement = {
        Plants = {},
        Count = nil,
        Variant = nil,
        Extra = nil
    },
    GiveASeed = false,
    AutoShovel = false,
    ShadyScarecrowMode = "GOLD_EGG_SEED",
    NaughtyOrNice = {
        AutoCollectRequiredFruits = false,
        AutoSubmit = false,
        Token = 1
    },
    AnubisScale = {
        SubmitHighFruit = false,
        AutoFinish = false
    },
    TurkeyHunt = {
        AutoStartHunt = false,
        AutoClaimHuntItem = false
    },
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
local ancientArcSubmitBusy = false
local naughtyOrNiceSubmitBusy = false
local ancientArcRestartBusy = false
local christmasSubmitAllBusy = false

local function IsRequiredPlantCollectActive()
    return requiredPlantCollectActive == true
end

local function IsNaughtyOrNiceCollectActive()
    return naughtyOrNiceCollectActive == true
end

local function IsNaughtyOrNiceSubmitActive()
    return (getgenv().ZedHubConfig and getgenv().ZedHubConfig.NaughtyOrNice and getgenv().ZedHubConfig.NaughtyOrNice.AutoSubmit == true)
end

local function IsAncientArcRestartActive()
    return (getgenv().ZedHubConfig and getgenv().ZedHubConfig.AutoRestart == true)
        or (enabled["Auto Restart"] == true)
end

local function IsAutoCollectFestiveFruitActive()
    return enabled["Auto Colection Festive Fruit"] == true
        or (getgenv().ZedHubConfig and getgenv().ZedHubConfig.ChristmasEventShop and getgenv().ZedHubConfig.ChristmasEventShop.AutoCollectFestiveFruit == true)
end

local function IsAutoSubmitAllFestiveFruitActive()
    return enabled["Auto Submit All Festive Fruit"] == true
        or (getgenv().ZedHubConfig and getgenv().ZedHubConfig.ChristmasEventShop and getgenv().ZedHubConfig.ChristmasEventShop.AutoSubmitAllFestiveFruit == true)
end

local function FindChristmasSellInventoryRemote()
    local found = nil
    pcall(function()
        local eventsRoot = gameEvents and gameEvents:FindFirstChild("Events")
        local xmasEvent = eventsRoot and eventsRoot:FindFirstChild("Christmas2026Event")
        local direct = xmasEvent and xmasEvent:FindFirstChild("ChristmasSellInventoryRE")
        if direct and direct:IsA("RemoteEvent") then
            found = direct
            return
        end

        local roots = { xmasEvent, eventsRoot, gameEvents, ReplicatedStorage }
        for _, root in ipairs(roots) do
            if root then
                for _, desc in ipairs(root:GetDescendants()) do
                    if desc.Name == "ChristmasSellInventoryRE" and desc:IsA("RemoteEvent") then
                        found = desc
                        return
                    end
                end
            end
        end
    end)
    return found
end

local function FireChristmasSellInventoryAll(rem)
    local targetRem = rem or FindChristmasSellInventoryRemote()
    if not targetRem or not targetRem:IsA("RemoteEvent") or christmasSubmitAllBusy then
        return false
    end

    christmasSubmitAllBusy = true
    local ok = pcall(function()
        if not IsAutoSubmitAllFestiveFruitActive() then
            return
        end
        targetRem:FireServer("All")
    end)
    christmasSubmitAllBusy = false
    return ok
end

local function SetShopFlag(shopKey, fieldKey, state)
    getgenv().ZedHubConfig = getgenv().ZedHubConfig or {}
    getgenv().ZedHubConfig.MainShopBuy = getgenv().ZedHubConfig.MainShopBuy or {}
    getgenv().ZedHubConfig.MainShopBuy[shopKey] = getgenv().ZedHubConfig.MainShopBuy[shopKey] or {
        Active = false,
        BuyAll = false,
        Items = {}
    }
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
    "Festive Festive Carrot",
    "Festive Santa's Boot",
    "Festive Merry Mistletoe",
    "Festive Pinepuff",
    "Festive Cocoa Bush",
    "Festive Peppermint Stick",
    "Festive Jinglepine",
    "Festive Frostspice",
    "Festive Amrlllyllas",
    "Festive Nutcracker Grove",
    "Festive North Star"
}

local JingleBellsShopItems = {
    "Christmas Firework",
    "Festive Wrapped Seed Pack",
    "Ornament Sprinkler",
    "Puffin",
    "Merry Lamp",
    "Wrapped Crate",
    "Bunch of Gifts",
    "Holly Eggnog",
    "Glacier Egg",
    "Snow Leopard",
    "Christmas Spriggan",
    "Wreath Walkway",
    "Peppermint Fence",
    "Christmas Sprinkler",
    "Gingerbread Stall"
}

local seedShops = {"ChristmastSeedsShop", "Christmast2026.ChristmastSeedsShop", "Christmas Seeds Shop", "Snowy Seeds Shop"}
local bellShops = {"JingleBellsShop", "Jingle Bells Shop", "Christmas2026.JingleBellsShop"}

local ShopEggManualItems = {
    "Common Egg",
    "Uncommon Egg",
    "Rare Egg",
    "Legendary Egg",
    "Mythical Egg",
    "Bug Egg",
    "Jungle Egg"
}

local popupRainbowGradients = {}

-- =========================================================================
-- HELPER & SCANNER (FILTER KHUSUS SEED / EGG / GEAR)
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

local function ExtractTraitFromText(rawText)
    local plain = StripRichText(rawText)
    if plain == "" then return nil end

    local traitMatch = plain:match("[Ll]ooking%s+for%s+([A-Za-z0-9%s%-]+)%s+[Pp]lants?")
    if traitMatch and traitMatch ~= "" then
        return traitMatch:gsub("^%s*(.-)%s*$", "%1")
    end

    if not plain:find("/") and not plain:match("^%d+:%d+$") and #plain <= 30 then
        return plain
    end

    return nil
end

local function CanonicalItemKey(str)
    local s = tostring(str or ""):lower()
    s = s:gsub("%b[]", "")
    s = s:gsub("[^%w%s]", " ")
    s = s:gsub("%s+", " "):gsub("^%s*(.-)%s*$", "%1")
    return s:gsub("%s+", "")
end

local function StripSuffixKey(str)
    local k = CanonicalItemKey(str)
    k = k:gsub("seed$", "")
    return k
end

local function MatchesShopCategory(clean, scanMode, objNameLower, parentNameLower)
    local lower = tostring(clean or ""):lower()
    local combined = lower .. " " .. tostring(objNameLower or "") .. " " .. tostring(parentNameLower or "")

    if lower:find("!", 1, true) or lower:find("?", 1, true) or lower:find("%", 1, true)
        or lower:find("+", 1, true) or lower:find("=", 1, true) or lower:find(":", 1, true)
        or #clean > 36 then
        return false
    end

    if scanMode == "seed" then
        if lower:find("%f[%a]egg%f[%A]") or lower:find("%f[%a]pet%f[%A]")
            or lower:find("%f[%a]sprinkler%f[%A]") or lower:find("%f[%a]trowel%f[%A]")
            or lower:find("%f[%a]shovel%f[%A]") or lower:find("%f[%a]watering%f[%A]")
            or lower:find("%f[%a]radar%f[%A]") or lower:find("%f[%a]gear%f[%A]") then
            return false
        end
        if lower:find("seed", 1, true) or combined:find("seed", 1, true)
            or objNameLower:find("seed", 1, true) or parentNameLower:find("seed", 1, true) then
            return true
        end
        if clean:match("^[A-Za-z][A-Za-z%s'%-%&]+$") and not lower:find("shop", 1, true) then
            return true
        end
        return false

    elseif scanMode == "egg" then
        if lower:find("%f[%a]seed%f[%A]") or lower:find("%f[%a]sprinkler%f[%A]")
            or lower:find("%f[%a]trowel%f[%A]") or lower:find("%f[%a]shovel%f[%A]")
            or lower:find("%f[%a]gear%f[%A]") then
            return false
        end
        if lower:find("egg", 1, true) or combined:find("egg", 1, true)
            or objNameLower:find("egg", 1, true) or parentNameLower:find("egg", 1, true) then
            return true
        end
        if clean:match("^[A-Za-z][A-Za-z0-9%s'%-%&]+$") and not lower:find("shop", 1, true) then
            return true
        end
        return false

    elseif scanMode == "gear" then
        if lower:find("%f[%a]seed%f[%A]") or lower:find("%f[%a]egg%f[%A]") then
            return false
        end
        local gearKeywords = {
            "gear", "sprinkler", "trowel", "shovel", "can", "wand", "radar",
            "crate", "totem", "magnifier", "recall", "harvest", "staff", "net",
            "trampoline", "pad", "marker", "tool", "kit", "coil", "fountain", "lamp",
            "lead", "toy"
        }
        for _, kw in ipairs(gearKeywords) do
            if lower:find("%f[%a]" .. kw .. "%f[%A]") or combined:find(kw, 1, true) then
                return true
            end
        end
        if clean:match("^[A-Za-z][A-Za-z%s'%-%&]+$") and not lower:find("shop", 1, true) then
            return true
        end
        return false
    end

    return true
end

local function IsBlockedShopLabel(clean, isAnubisScan, isSeedScan)
    local lower = tostring(clean or ""):lower()
    if clean == "" or #clean < 3 then
        return true
    end

    if lower:find("odds", 1, true) or lower:find("chance", 1, true) or lower:find("%", 1, true)
        or clean:match("^%d+%.?%d*%s*%%$") or lower:match("^1%s*in%s*%d+$") then
        return true
    end

    if isSeedScan and (
        lower == "new deal in" or lower == "best deal" or lower == "new deal" or lower == "deal"
        or lower:find("new deal in", 1, true) or lower:find("best deal", 1, true)
        or lower:find("new deal", 1, true) or lower:find("deal", 1, true)
    ) then
        return true
    end

    local blockedWords = {
        "frame", "frames", "itemframe", "item frame",
        "daily reward", "free reward", "claim reward", "claim",
        "reward", "rewards", "ad reward", "infiniti", "infinity",
        "name watch", "watch", "odds", "chance",
        "gift", "gifts", "limited", "limited!",
        "to unlock...", "to unlock", "unlock", "locked",
        "new", "sold out", "out of stock", "no stock",
        "buy", "purchase", "equip", "equipped",
        "common", "uncommon", "rare", "epic",
        "legendary", "mythical", "mythic", "divine",
        "prismatic", "transcendent", "secret"
    }

    for _, word in ipairs(blockedWords) do
        if lower == word or lower:find(word, 1, true) then
            return true
        end
    end

    if lower:find("stock", 1, true) or lower:find("...", 1, true)
        or lower:find("padding", 1, true) or lower:find("uipadding", 1, true) or lower:find("uilistlayout", 1, true)
        or lower:find("uigridlayout", 1, true) or lower:find("uistroke", 1, true) or lower:find("uicorner", 1, true)
        or lower:find("uiscale", 1, true) or lower:find("layout", 1, true) or lower:find("grid", 1, true)
        or lower:find("stroke", 1, true) or lower:find("corner", 1, true) or lower:find("scale", 1, true)
        or lower:find("scrolling", 1, true) or lower:find("template", 1, true) or lower:find("sample", 1, true)
        or lower:find("clone", 1, true) or lower:find("robux", 1, true) or lower:find("timer", 1, true)
        or lower:find("restock", 1, true) or lower:find("sheckle", 1, true) or lower:find("warning", 1, true)
        or lower:find("alert", 1, true) or lower:find("container", 1, true) or lower:find("holder", 1, true)
        or lower:find("divider", 1, true)
        or (not isAnubisScan and lower:find("coin", 1, true))
        or (lower:find("shop", 1, true) and #clean <= 14) then
        return true
    end

    if clean:match("^[%$%d%,%.%s]+$") or clean:match("^[xX]%d+$") or clean:match("^[xX]%d+%s+.*$") then
        return true
    end

    return false
end

local function GetShopScrollingFrame(guiName)
    local targetStr = tostring(guiName or "")
    local targetCompact = targetStr:lower():gsub("[%s_%-]+", "")

    local targetGui = PlayerGui:FindFirstChild(targetStr)
    if not targetGui then
        for _, gui in ipairs(PlayerGui:GetChildren()) do
            if gui:IsA("ScreenGui") then
                local gCompact = gui.Name:lower():gsub("[%s_%-]+", "")
                if targetCompact ~= "" and gCompact:find(targetCompact, 1, true) then
                    targetGui = gui
                    break
                end
            end
        end
    end

    if targetGui then
        local directFrame = targetGui:FindFirstChild("Frame")
        if directFrame then
            local directScroll = directFrame:FindFirstChild("ScrollingFrame")
            if directScroll and directScroll:IsA("ScrollingFrame") then
                return targetGui, directScroll
            end
        end

        for _, obj in ipairs(targetGui:GetDescendants()) do
            if obj:IsA("ScrollingFrame") then
                return targetGui, obj
            end
        end
    end

    return targetGui, nil
end

local function GetExactScrollingFrame(guiName)
    local gui = PlayerGui:FindFirstChild(guiName)
    if gui then
        local frame = gui:FindFirstChild("Frame")
        if frame then
            local scroll = frame:FindFirstChild("ScrollingFrame")
            if scroll and scroll:IsA("ScrollingFrame") then
                return scroll
            end
        end
        for _, desc in ipairs(gui:GetDescendants()) do
            if desc:IsA("ScrollingFrame") then
                return desc
            end
        end
    end
    local _, fallbackScroll = GetShopScrollingFrame(guiName)
    return fallbackScroll
end

local function ScanShopItems(uiFrameName, fallbackItems, scanMode)
    local result = {}
    local seen = {}
    local targetStr = tostring(uiFrameName or "")
    local targetLower = targetStr:lower()
    local targetCompact = targetLower:gsub("[%s_%-]+", "")
    local isAnubisScan = targetLower:find("anubis", 1, true) ~= nil
    local isSeedScan = (scanMode == "seed") or (targetCompact:find("seedshop", 1, true) ~= nil)

    local function addItem(name, objNameLower, parentNameLower)
        if type(name) ~= "string" then return end
        local clean = StipFlavourText(name) or name
        clean = clean:gsub("%s+", " "):gsub("^%s*(.-)%s*$", "%1")

        if scanMode == "egg" and fallbackItems and table.find(fallbackItems, name) then
            local key = CanonicalItemKey(clean)
            if key ~= "" and not seen[key] then
                seen[key] = true
                table.insert(result, clean)
            end
            return
        end

        if IsBlockedShopLabel(clean, isAnubisScan, isSeedScan) then
            return
        end

        if scanMode and not MatchesShopCategory(clean, scanMode, objNameLower, parentNameLower) then
            return
        end

        local key = CanonicalItemKey(clean)
        if key ~= "" and not seen[key] then
            seen[key] = true
            table.insert(result, clean)
        end
    end

    pcall(function()
        local candidateGuis = {}
        local exactGui = PlayerGui:FindFirstChild(targetStr)
        if exactGui then
            table.insert(candidateGuis, exactGui)
        end

        for _, gui in ipairs(PlayerGui:GetChildren()) do
            if gui:IsA("ScreenGui") and not table.find(candidateGuis, gui) then
                local gName = gui.Name:lower()
                local gCompact = gName:gsub("[%s_%-]+", "")
                if gName:find(targetLower, 1, true)
                    or (targetCompact ~= "" and gCompact:find(targetCompact, 1, true))
                    or (isAnubisScan and (gName:find("anubis", 1, true) or gName:find("event", 1, true))) then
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
                    if type(attrName) == "string" and attrName ~= "" then
                        addItem(attrName, dName, pName)
                    end

                    if obj:IsA("TextLabel") then
                        if obj.Text ~= "" and obj.TextTransparency < 0.9 then
                            if not dName:find("price", 1, true) and not dName:find("cost", 1, true)
                                and not dName:find("stock", 1, true) and not dName:find("qty", 1, true)
                                and not dName:find("amount", 1, true) and not dName:find("unlock", 1, true) then
                                addItem(obj.Text, dName, pName)
                            end
                        end
                    elseif obj:IsA("TextButton") then
                        if obj.Text ~= "" and obj.TextTransparency < 0.9 then
                            if scanMode == "egg" then
                                if not dName:find("price", 1, true) and not dName:find("cost", 1, true)
                                    and not dName:find("stock", 1, true) and not dName:find("qty", 1, true)
                                    and not dName:find("amount", 1, true) and not dName:find("unlock", 1, true) then
                                    addItem(obj.Text, dName, pName)
                                end
                            elseif dName:find("name", 1, true) or dName:find("title", 1, true) or dName:find("item", 1, true) then
                                addItem(obj.Text, dName, pName)
                            end
                        end
                    end

                    if obj.Parent and obj.Parent:IsA("ScrollingFrame") then
                        addItem(obj.Name, dName, pName)
                    end
                end
            end
        end
    end)

    for _, itemName in ipairs(fallbackItems or {}) do
        addItem(itemName, "", "")
    end

    return result
end

local function IsAutoBuyChristmasEnabled()
    return enabled["Auto Buy Christmast Seeds & Jingle Bells"] == true
        or ChristmasShopState.Active == true
        or (getgenv().ZedHubConfig and getgenv().ZedHubConfig.ChristmasEventShop and getgenv().ZedHubConfig.ChristmasEventShop.Active == true)
end

local scannedFruits = {}
local scannedMutations = {}
local scannedVariants = {"Normal", "Silver", "Gold", "Rainbow"}

local function RefreshPreventScan()
    table.clear(scannedFruits)

    pcall(function()
        for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
            if obj:IsA("ModuleScript") and (obj.Name:find("Crop") or obj.Name:find("Fruit")) then
                local success, data = pcall(require, obj)
                if success and type(data) == "table" then
                    for key, _ in pairs(data) do
                        if type(key) == "string" and not key:find("Frame") and not key:find("UI") and #key > 2 then
                            if not table.find(scannedFruits, key) then
                                table.insert(scannedFruits, key)
                            end
                        end
                    end
                end
            end
        end
    end)

    pcall(function()
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                if tool:IsA("Tool") then
                    local cleanName = StipFlavourText(tool.Name) or tool.Name
                    if not table.find(scannedFruits, cleanName) then
                        table.insert(scannedFruits, cleanName)
                    end
                end
            end
        end
    end)

    if #scannedFruits == 0 then
        scannedFruits = {
            "Golden Peach", "Meyer Lemon", "Carnival Pumpkin", "Kniphofia", "Turnip",
            "Parsley", "Aurum Spire", "Alien Apple", "Elder Strawberry", "Crimson Thorn",
            "Octobloom", "Zinkle", "Dragon Fruit", "Ember Lily", "Sugar Apple", "Burning Bud",
            "Giant Pinecone", "Romanesco", "Carrot", "Strawberry", "Blueberry", "Tomato",
            "Watermelon", "Pumpkin", "Apple", "Grape", "Cactus"
        }
    end

    scannedMutations = {
        "Gigantic", "Golden", "Rainbow", "Shocked", "Frozen", "Glossy",
        "Wet", "Chilled", "Sandy", "Pollinated", "Bloodlit", "Eclipsed", "Aurora", "Celestial", "Dawnbound"
    }
end

RefreshPreventScan()

local function ShouldPreventItem(tool)
    if not enabled["Enable Prevent Mode"] then return false end

    local rawName = tool.Name
    local cleanName = StipFlavourText(rawName) or rawName

    local preventFruits = enabled["Prevent Sell Fruits"] or {}
    local preventMutations = enabled["Prevent Sell Mutation"] or {}
    local preventVariants = enabled["Prevent Sell Variant"] or {}

    for _, fName in ipairs(preventFruits) do
        if cleanName:lower() == fName:lower() or rawName:lower():find(fName:lower()) then
            return true
        end
    end

    local mut = tool:GetAttribute("Mutation") or tool:GetAttribute("m")
    if mut and table.find(preventMutations, tostring(mut)) then
        return true
    end
    for _, mName in ipairs(preventMutations) do
        if rawName:lower():find("%[" .. mName:lower() .. "%]") then
            return true
        end
    end

    local var = tool:GetAttribute("Variant") or tool:GetAttribute("v")
    if var and table.find(preventVariants, tostring(var)) then
        return true
    end

    return false
end

-- =========================================================================
-- FUNGSI SELL, COLLECT, SUBMIT & TOOL (MEKANIK TERUJI)
-- =========================================================================
local sellFunction = {}
local tbl6 = {
    Sell = function()
        pcall(function()
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local oldCFrame = char.HumanoidRootPart.CFrame
                char.HumanoidRootPart.CFrame = CFrame.new(36.5854721, 2.76619363, 0.426784277, 0, 0, -1, 0, 1, 0, 1, 0, 0)
                task.wait(0.2)

                if gameEvents:FindFirstChild("Sell_Item") then
                    gameEvents.Sell_Item:FireServer()
                elseif gameEvents:FindFirstChild("SellFruit") then
                    gameEvents.SellFruit:FireServer()
                elseif gameEvents:FindFirstChild("Sell_Crop") then
                    gameEvents.Sell_Crop:FireServer()
                end

                task.wait(0.2)
                char.HumanoidRootPart.CFrame = oldCFrame
            end
        end)
    end,

    CallSell = function(arg)
        if not enabled["Auto Sell"] then return end

        local backpack = LocalPlayer:FindFirstChild("Backpack")
        if not backpack then return end

        local itemsToSellCount = 0

        for _, child in ipairs(backpack:GetChildren()) do
            if child:IsA("Tool") then
                local name = child.Name:lower()
                local isSafeItem = not (name:find("trowel") or name:find("shovel") or name:find("can") or
                                       name:find("sprinkler") or name:find("wand") or name:find("egg") or
                                       name:find("seed") or name:find("pet") or name:find("basket") or name:find("jar"))

                local isFruitAttribute = (child:GetAttribute("b") == "j") or not child:GetAttribute("d")

                if isSafeItem and isFruitAttribute then
                    if not ShouldPreventItem(child) then
                        itemsToSellCount = itemsToSellCount + 1
                    end
                end
            end
        end

        if itemsToSellCount > 0 then
            tbl6.Sell()
        end
    end,
}
sellFunction = tbl6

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
        local maxed = false
        pcall(function()
            local backpack = LocalPlayer:FindFirstChild("Backpack")
            local character = LocalPlayer.Character
            local count = 0
            if backpack then count = count + #backpack:GetChildren() end
            if character then
                for _, v in ipairs(character:GetChildren()) do
                    if v:IsA("Tool") then count = count + 1 end
                end
            end
            if count >= 20 then maxed = true end
        end)
        return maxed
    end
}

local function IsRequiredSubmitPlantActive()
    return (getgenv().ZedHubConfig and getgenv().ZedHubConfig.AutoSubmit == true)
        or (enabled["Auto Submit Required Fruit"] == true)
end

local function FindCollectRemote()
    local cropsFolder = gameEvents:FindFirstChild("Crops")
    local direct = cropsFolder and cropsFolder:FindFirstChild("Collect")
    if direct and direct:IsA("RemoteEvent") then
        return direct
    end
    local fallback = gameEvents:FindFirstChild("Collect", true)
    if fallback and fallback:IsA("RemoteEvent") then
        return fallback
    end
    return nil
end

-- =========================================================================
-- MEKANIK AUTO COLECTION REQUIRE FRUITS - NAUGHTY OR NICE (LOGIKA UJI COBA TANPA NOTIF)
-- =========================================================================
do
    local nnFolders, nnLastScan, nnCurName, nnCurMut, nnCurKg, nnBusy = {}, 0, nil, nil, nil, false

    local NN_MUTS = {
        "Ornamented","Wet","Frozen","Chilled","Shocked","Moonlit","Golden","Rainbow",
        "Pollinated","HoneyGlazed","Heavenly","Choc","Burnt","Cooked","Sundried",
        "Windstruck","Twisted","Cloudtouched","Amber","Ceramic","Clay","Sandy",
        "Verdant","Paradisal","Aurora","Galactic","Celestial","Disco","Zombified",
        "Molten","Alienlike","Voidtouched","Dawnbound","Subzero","Static",
        "Tempestuous","Infected","Friendbound","Tranquil","Corrupt","Bloom",
        "Jackpot","Radioactive","Foxfire","Glimmering","Luminous","Cracked",
        "Spooky","Ghostly","Vamp","Batty","Blight","Snowy","Icy","Frost"
    }

    local function parseNNRequirement(t)
        t = StripRichText(t)
        local w, full = t:match("([%d]+[%,%.]?[%d]*)%s*[kK][gG]%+?%s+([A-Za-z][A-Za-z%s'%-]-)[!%[%]\n]")
        if not w then
            w, full = t:match("([%d]+[%,%.]?[%d]*)%s*[kK][gG]%+?%s+([A-Za-z][A-Za-z%s'%-]+)")
        end
        if not (w and full) then
            return nil, nil, nil
        end
        full = full:gsub("^%s*(.-)%s*$", "%1")
        local foundMut
        for _, m in ipairs(NN_MUTS) do
            if full:lower():sub(1, #m + 1) == m:lower() .. " " then
                foundMut = m
                full = full:sub(#m + 2):gsub("^%s*(.-)%s*$", "%1")
                break
            end
        end
        return full, foundMut, tonumber((w:gsub(",", ".")))
    end

    local function hasNNMutation(obj, mut)
        if not mut then return true end
        local mLow = mut:lower()
        if obj:GetAttribute(mut) == true or obj:GetAttribute(mLow) == true then
            return true
        end
        for k, v in pairs(obj:GetAttributes()) do
            if tostring(k):lower():find(mLow, 1, true) and v ~= false and v ~= nil then
                return true
            end
            if tostring(v):lower():find(mLow, 1, true) then
                return true
            end
        end
        for _, d in ipairs(obj:GetDescendants()) do
            if d.Name:lower():find(mLow, 1, true) then
                return true
            end
        end
        return false
    end

    local function scanLatestNNRequirement()
        local bN, bM, bW
        pcall(function()
            for _, v in ipairs(PlayerGui:GetDescendants()) do
                if v:IsA("TextLabel") and v.Visible and v.TextTransparency < 0.9 and v.Text:find("kg+", 1, true) then
                    local n, m, w = parseNNRequirement(v.Text)
                    if n and w then
                        bN, bM, bW = n, m, w
                    end
                end
            end
            if not bN then
                for _, v in ipairs(workspace:GetDescendants()) do
                    if v:IsA("TextLabel") and v.Text:find("kg+", 1, true) then
                        local n, m, w = parseNNRequirement(v.Text)
                        if n and w then
                            bN, bM, bW = n, m, w
                        end
                    end
                end
            end
        end)
        if bN and bW then
            nnCurName, nnCurMut, nnCurKg = bN, bM, bW
        end
        return nnCurName, nnCurMut, nnCurKg
    end

    rawset(getgenv(), "ZedResetNaughtyOrNiceCache", function()
        nnLastScan = 0
        nnCurName, nnCurMut, nnCurKg = nil, nil, nil
    end)

    rawset(getgenv(), "ZedHarvestNaughtyOrNiceOnce", function()
        if nnBusy or not IsNaughtyOrNiceCollectActive() then
            return
        end
        if maxInv() then
            return
        end
        local rem = FindCollectRemote()
        if not rem then
            return
        end

        local name, mut, minKg = scanLatestNNRequirement()
        if not (name and minKg) then
            return
        end

        nnBusy = true
        pcall(function()
            if (os.clock() - nnLastScan) > 5 or #nnFolders == 0 or not nnFolders[1].Parent then
                nnLastScan = os.clock()
                table.clear(nnFolders)
                for _, d in ipairs(workspace:GetDescendants()) do
                    if d.Name == "Plants_Physical" then
                        table.insert(nnFolders, d)
                    end
                end
            end

            local batch = {}
            local nameLower = name:lower()

            for _, f in ipairs(nnFolders) do
                if not IsNaughtyOrNiceCollectActive() then break end
                for _, pl in ipairs(f:GetChildren()) do
                    if not IsNaughtyOrNiceCollectActive() then break end
                    if pl.Name:lower():find(nameLower, 1, true) and pl:GetAttribute("Favorited") ~= true then
                        local sub = pl:FindFirstChild("Fruits") or pl:FindFirstChild("Fruit_Spawn")
                        if sub and #sub:GetChildren() > 0 then
                            for _, fr in ipairs(sub:GetChildren()) do
                                local w = fr:GetAttribute("Weight") or fr:GetAttribute("Kg")
                                if fr:GetAttribute("Favorited") ~= true
                                    and (not w or tonumber(w) >= minKg)
                                    and hasNNMutation(fr, mut) then
                                    table.insert(batch, fr)
                                end
                            end
                        else
                            local w = pl:GetAttribute("Weight") or pl:GetAttribute("Kg")
                            if (not w or tonumber(w) >= minKg) and hasNNMutation(pl, mut) then
                                table.insert(batch, pl)
                            end
                        end
                    end
                end
            end

            if #batch > 0 and IsNaughtyOrNiceCollectActive() then
                pcall(rem.FireServer, rem, batch)
            end
        end)
        nnBusy = false
    end)
end

-- =========================================================================
-- REQUIRED SUBMIT PLANT (CHRISTMASGIFTV2_SUBMITALL, TERISOLASI DALAM DO...END)
-- =========================================================================
do
    local giftSubmitBusy = false

    local function findGiftV2SubmitAllRemote()
        local found = nil
        pcall(function()
            local eventsRoot = gameEvents and gameEvents:FindFirstChild("Events")
            local xmasEvent = eventsRoot and eventsRoot:FindFirstChild("Christmas2026Event")
            local direct = xmasEvent and xmasEvent:FindFirstChild("ChristmasGiftV2_SubmitAll")
            if direct and direct:IsA("RemoteEvent") then
                found = direct
                return
            end

            local roots = { xmasEvent, eventsRoot, gameEvents, ReplicatedStorage }
            for _, root in ipairs(roots) do
                if root then
                    for _, desc in ipairs(root:GetDescendants()) do
                        if desc.Name == "ChristmasGiftV2_SubmitAll" and desc:IsA("RemoteEvent") then
                            found = desc
                            return
                        end
                    end
                end
            end
        end)
        return found
    end

    rawset(getgenv(), "ZedSubmitChristmasGiftV2Once", function(customRemote)
        if giftSubmitBusy or not IsRequiredSubmitPlantActive() then
            return false
        end
        local rem = customRemote or findGiftV2SubmitAllRemote()
        if not rem or not rem:IsA("RemoteEvent") then
            return false
        end

        giftSubmitBusy = true
        local ok = pcall(function()
            if not IsRequiredSubmitPlantActive() then
                return
            end
            rem:FireServer()
        end)
        giftSubmitBusy = false
        return ok
    end)
end

local function FindAncientArcRestartRemote()
    local found = nil
    pcall(function()
        local eventsRoot = gameEvents:FindFirstChild("Events")
        local anubisEvent = eventsRoot and eventsRoot:FindFirstChild("AnubisEvent")
        local ancientArc = anubisEvent and anubisEvent:FindFirstChild("AncientArc")

        if ancientArc then
            local directRestart = ancientArc:FindFirstChild("Restart")
            if directRestart and (directRestart:IsA("RemoteFunction") or directRestart:IsA("RemoteEvent")) then
                found = directRestart
                return
            end
        end

        local roots = { ancientArc, anubisEvent, eventsRoot, gameEvents, ReplicatedStorage }
        for _, root in ipairs(roots) do
            if root then
                for _, obj in ipairs(root:GetDescendants()) do
                    if obj:IsA("RemoteFunction") or obj:IsA("RemoteEvent") then
                        local full = obj:GetFullName():lower()
                        local n = obj.Name:lower()
                        if full:find("ancientarc", 1, true) and (n:find("restart", 1, true) or n:find("reset", 1, true)) then
                            found = obj
                            return
                        end
                    end
                end
            end
        end
    end)
    return found
end

local function GetActiveArcToken()
    local cfgToken = getgenv().ZedHubConfig and tonumber(getgenv().ZedHubConfig.AncientArcToken)
    if cfgToken and cfgToken >= 1 then
        return cfgToken
    end
    return 1
end

local function FireAncientArcRestart(restartRemote)
    if not restartRemote or ancientArcRestartBusy then
        return false
    end

    ancientArcRestartBusy = true
    local ok = pcall(function()
        if not IsAncientArcRestartActive() then
            return
        end
        local payload = { Token = GetActiveArcToken() }
        if restartRemote:IsA("RemoteFunction") then
            restartRemote:InvokeServer(payload)
        elseif restartRemote:IsA("RemoteEvent") then
            restartRemote:FireServer(payload)
        end
    end)
    ancientArcRestartBusy = false
    return ok
end

-- =========================================================================
-- NAUGHTY OR NICE AUTO SUBMIT ("All" TANPA EQUIP - LOGIKA UJI COBA)
-- =========================================================================
local function FindNaughtyOrNiceSubmitRemote()
    local found = nil
    pcall(function()
        local eventsRoot = gameEvents and gameEvents:FindFirstChild("Events")
        local xmasEvent = eventsRoot and eventsRoot:FindFirstChild("Christmas2026Event")
        local naughtyOrNice = xmasEvent and xmasEvent:FindFirstChild("NaughtyOrNice")

        if naughtyOrNice then
            local direct = naughtyOrNice:FindFirstChild("Submit")
            if direct and direct:IsA("RemoteEvent") then
                found = direct
                return
            end
        end

        local searchRoots = { naughtyOrNice, xmasEvent, eventsRoot, gameEvents, ReplicatedStorage }
        for _, root in ipairs(searchRoots) do
            if root then
                for _, desc in ipairs(root:GetDescendants()) do
                    if desc.Name == "Submit" and desc:IsA("RemoteEvent") and desc:GetFullName():lower():find("naughtyornice", 1, true) then
                        found = desc
                        return
                    end
                end
            end
        end
    end)
    return found
end

local function FireNaughtyOrNiceSubmit(submitRemote)
    local targetRem = submitRemote or FindNaughtyOrNiceSubmitRemote()
    if not targetRem or not targetRem:IsA("RemoteEvent") or naughtyOrNiceSubmitBusy then
        return false
    end

    naughtyOrNiceSubmitBusy = true
    local ok = pcall(function()
        if not IsNaughtyOrNiceSubmitActive() then
            return
        end
        targetRem:FireServer("All")
    end)
    naughtyOrNiceSubmitBusy = false
    return ok
end

-- =========================================================================
-- MEKANIK FESTIVE FRUIT & REQUIRED COLLECTION PLANT (TERISOLASI DALAM DO...END)
-- =========================================================================
do
    local festCache, festClock, festBusy = {}, 0, false

    local function isFestivePlant(nameStr)
        local s = tostring(nameStr or ""):lower()
        return s:find("festive", 1, true)
            or s:find("christ", 1, true)
            or s:find("jingle", 1, true)
            or s:find("candy", 1, true)
            or s:find("peppermint", 1, true)
            or s:find("mistletoe", 1, true)
            or s:find("nutcracker", 1, true)
    end

    local function getFestivePlants(forceRefresh)
        if not forceRefresh and (os.clock() - festClock) < 4 then
            return festCache
        end
        festClock = os.clock()
        table.clear(festCache)

        pcall(function()
            for _, desc in ipairs(workspace:GetDescendants()) do
                if desc.Name == "Plants_Physical" then
                    for _, plant in ipairs(desc:GetChildren()) do
                        if plant:GetAttribute("Favorited") ~= true and isFestivePlant(plant.Name) then
                            table.insert(festCache, plant)
                        end
                    end
                end
            end
        end)

        return festCache
    end

    rawset(getgenv(), "ZedHarvestFestiveOnce", function(forceRefresh)
        if festBusy then
            return
        end
        if maxInv() then
            return
        end
        local rem = FindCollectRemote()
        if not rem then
            return
        end

        festBusy = true
        pcall(function()
            local batch = {}
            for _, plant in ipairs(getFestivePlants(forceRefresh == true)) do
                if not (IsAutoCollectFestiveFruitActive() or IsRequiredPlantCollectActive()) then break end
                if plant and plant.Parent then
                    for _, folderKey in ipairs({"Fruits", "Fruit_Spawn"}) do
                        local subFolder = plant:FindFirstChild(folderKey)
                        if subFolder then
                            for _, item in ipairs(subFolder:GetDescendants()) do
                                if (item:IsA("BasePart") or item:IsA("Model")) and item:GetAttribute("Favorited") ~= true then
                                    table.insert(batch, item)
                                end
                            end
                        end
                    end
                end
            end

            if #batch > 0 and (IsAutoCollectFestiveFruitActive() or IsRequiredPlantCollectActive()) then
                pcall(rem.FireServer, rem, batch)
            end
        end)
        festBusy = false
    end)
end

-- =========================================================================
-- UI INITIALIZATION (PURPLE DAHLIA TRANSPARENT - SPEED HUB GLASS STYLE)
-- =========================================================================
local DahliaBgMain = Color3.fromRGB(42, 16, 68)
local DahliaBgTop = Color3.fromRGB(30, 10, 50)
local DahliaBgPanel = Color3.fromRGB(58, 22, 92)
local DahliaBgRow = Color3.fromRGB(76, 30, 120)
local DahliaPopupBg = Color3.fromRGB(54, 18, 88)
local DahliaPopupHeader = Color3.fromRGB(78, 26, 126)
local DahliaPopupItem = Color3.fromRGB(88, 34, 138)
local DahliaPopupSelected = Color3.fromRGB(168, 85, 247)
local DahliaAccentText = Color3.fromRGB(232, 198, 255)
local DahliaBorderSoft = Color3.fromRGB(192, 132, 252)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ZedHubStrictUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

-- =========================================================================
-- FLOATING MINIMIZE BUTTON: LINGKARAN NEON UNGU + KRISTAL "Z"
-- =========================================================================
local FloatingBtn = Instance.new("TextButton")
FloatingBtn.Name = "FloatingBtn"
FloatingBtn.Parent = ScreenGui
FloatingBtn.BackgroundColor3 = Color3.fromRGB(24, 8, 42)
FloatingBtn.BackgroundTransparency = 0.18
FloatingBtn.BorderSizePixel = 0
FloatingBtn.Position = UDim2.new(0, 18, 0, 18)
FloatingBtn.Size = UDim2.new(0, 56, 0, 56)
FloatingBtn.Visible = false
FloatingBtn.ZIndex = 2
FloatingBtn.AutoButtonColor = false
FloatingBtn.Text = ""
Instance.new("UICorner", FloatingBtn).CornerRadius = UDim.new(1, 0)

local FloatingShadow = Instance.new("Frame")
FloatingShadow.Name = "FloatingShadow"
FloatingShadow.Parent = ScreenGui
FloatingShadow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
FloatingShadow.BackgroundTransparency = 0.58
FloatingShadow.BorderSizePixel = 0
FloatingShadow.Position = UDim2.new(0, 14, 0, 14)
FloatingShadow.Size = UDim2.new(0, 64, 0, 64)
FloatingShadow.Visible = false
FloatingShadow.ZIndex = 1
Instance.new("UICorner", FloatingShadow).CornerRadius = UDim.new(1, 0)

local FloatingShadowGradient = Instance.new("UIGradient")
FloatingShadowGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 70, 70)),
    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 190, 50)),
    ColorSequenceKeypoint.new(0.34, Color3.fromRGB(80, 255, 130)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(50, 190, 255)),
    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(145, 95, 255)),
    ColorSequenceKeypoint.new(0.84, Color3.fromRGB(255, 85, 195)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 70, 70)),
})
FloatingShadowGradient.Parent = FloatingShadow

local FloatingStroke = Instance.new("UIStroke")
FloatingStroke.Parent = FloatingBtn
FloatingStroke.Color = Color3.fromRGB(255, 255, 255)
FloatingStroke.Thickness = 2.2

local FloatingStrokeGradient = Instance.new("UIGradient")
FloatingStrokeGradient.Color = FloatingShadowGradient.Color
FloatingStrokeGradient.Parent = FloatingStroke

-- Cincin Energi Dalam 1 (Neon Ungu Terang)
local FloatingInnerRing1 = Instance.new("Frame")
FloatingInnerRing1.Name = "InnerRing1"
FloatingInnerRing1.Parent = FloatingBtn
FloatingInnerRing1.BackgroundColor3 = Color3.fromRGB(48, 16, 82)
FloatingInnerRing1.BackgroundTransparency = 0.45
FloatingInnerRing1.BorderSizePixel = 0
FloatingInnerRing1.AnchorPoint = Vector2.new(0.5, 0.5)
FloatingInnerRing1.Position = UDim2.new(0.5, 0, 0.5, 0)
FloatingInnerRing1.Size = UDim2.new(0, 46, 0, 46)
FloatingInnerRing1.ZIndex = 3
Instance.new("UICorner", FloatingInnerRing1).CornerRadius = UDim.new(1, 0)

local InnerRing1Stroke = Instance.new("UIStroke")
InnerRing1Stroke.Parent = FloatingInnerRing1
InnerRing1Stroke.Color = Color3.fromRGB(216, 180, 254)
InnerRing1Stroke.Thickness = 1.4
InnerRing1Stroke.Transparency = 0.15

local InnerRing1Grad = Instance.new("UIGradient")
InnerRing1Grad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.35, Color3.fromRGB(192, 132, 252)),
    ColorSequenceKeypoint.new(0.70, Color3.fromRGB(126, 34, 206)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 255, 255)),
})
InnerRing1Grad.Parent = InnerRing1Stroke

-- Cincin Energi Dalam 2 (Orbit Tipis Berputar)
local FloatingInnerRing2 = Instance.new("Frame")
FloatingInnerRing2.Name = "InnerRing2"
FloatingInnerRing2.Parent = FloatingBtn
FloatingInnerRing2.BackgroundTransparency = 1
FloatingInnerRing2.BorderSizePixel = 0
FloatingInnerRing2.AnchorPoint = Vector2.new(0.5, 0.5)
FloatingInnerRing2.Position = UDim2.new(0.5, 0, 0.5, 0)
FloatingInnerRing2.Size = UDim2.new(0, 39, 0, 39)
FloatingInnerRing2.ZIndex = 4
Instance.new("UICorner", FloatingInnerRing2).CornerRadius = UDim.new(1, 0)

local InnerRing2Stroke = Instance.new("UIStroke")
InnerRing2Stroke.Parent = FloatingInnerRing2
InnerRing2Stroke.Color = Color3.fromRGB(233, 213, 255)
InnerRing2Stroke.Thickness = 1
InnerRing2Stroke.Transparency = 0.3

local InnerRing2Grad = Instance.new("UIGradient")
InnerRing2Grad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(168, 85, 247)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(168, 85, 247)),
})
InnerRing2Grad.Parent = InnerRing2Stroke

-- Huruf "Z" Kristal Ungu Bercahaya di Tengah
local FloatingZLabel = Instance.new("TextLabel")
FloatingZLabel.Name = "ZCrystalLabel"
FloatingZLabel.Parent = FloatingBtn
FloatingZLabel.BackgroundTransparency = 1
FloatingZLabel.AnchorPoint = Vector2.new(0.5, 0.5)
FloatingZLabel.Position = UDim2.new(0.5, 0, 0.5, -1)
FloatingZLabel.Size = UDim2.new(0, 44, 0, 44)
FloatingZLabel.Font = Enum.Font.Bodoni
FloatingZLabel.Text = "Z"
FloatingZLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatingZLabel.TextSize = 31
FloatingZLabel.ZIndex = 5

local FloatingZGradient = Instance.new("UIGradient")
FloatingZGradient.Rotation = 90
FloatingZGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.45, Color3.fromRGB(232, 198, 255)),
    ColorSequenceKeypoint.new(0.75, Color3.fromRGB(192, 132, 252)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(245, 230, 255)),
})
FloatingZGradient.Parent = FloatingZLabel

local FloatingZStroke = Instance.new("UIStroke")
FloatingZStroke.Parent = FloatingZLabel
FloatingZStroke.Color = Color3.fromRGB(168, 85, 247)
FloatingZStroke.Thickness = 1.6
FloatingZStroke.Transparency = 0.15

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = DahliaBgMain
MainFrame.BackgroundTransparency = 0.30
MainFrame.BorderSizePixel = 0
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.Size = UDim2.new(0, 520, 0, 380)
MainFrame.ZIndex = 2
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

local RainbowShadow = Instance.new("Frame")
RainbowShadow.Name = "RainbowShadow"
RainbowShadow.Parent = ScreenGui
RainbowShadow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
RainbowShadow.BackgroundTransparency = 0.65
RainbowShadow.BorderSizePixel = 0
RainbowShadow.AnchorPoint = Vector2.new(0.5, 0.5)
RainbowShadow.Position = MainFrame.Position
RainbowShadow.Size = UDim2.new(0, MainFrame.Size.X.Offset + 14, 0, MainFrame.Size.Y.Offset + 14)
RainbowShadow.ZIndex = 1
Instance.new("UICorner", RainbowShadow).CornerRadius = UDim.new(0, 12)

local RainbowShadowGradient = Instance.new("UIGradient")
RainbowShadowGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 70, 70)),
    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 190, 50)),
    ColorSequenceKeypoint.new(0.34, Color3.fromRGB(80, 255, 130)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(50, 190, 255)),
    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(145, 95, 255)),
    ColorSequenceKeypoint.new(0.84, Color3.fromRGB(255, 85, 195)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 70, 70)),
})
RainbowShadowGradient.Parent = RainbowShadow

local MainStroke = Instance.new("UIStroke")
MainStroke.Parent = MainFrame
MainStroke.Color = Color3.fromRGB(255, 255, 255)
MainStroke.Thickness = 2

local RainbowStrokeGradient = Instance.new("UIGradient")
RainbowStrokeGradient.Color = RainbowShadowGradient.Color
RainbowStrokeGradient.Parent = MainStroke

local TopBar = Instance.new("Frame")
TopBar.Parent = MainFrame
TopBar.BackgroundColor3 = DahliaBgTop
TopBar.BackgroundTransparency = 0.25
TopBar.BorderSizePixel = 0
TopBar.Size = UDim2.new(1, 0, 0, 32)
TopBar.ZIndex = 3
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel")
Title.Parent = TopBar
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 12, 0, 0)
Title.Size = UDim2.new(0, 250, 1, 0)
Title.Font = Enum.Font.GothamBold
Title.Text = "🪐 ZedHub  Grow A Garden"
Title.TextColor3 = Color3.fromRGB(250, 242, 255)
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 4

local FPSLabel = Instance.new("TextLabel")
FPSLabel.Parent = TopBar
FPSLabel.BackgroundColor3 = DahliaBgRow
FPSLabel.BackgroundTransparency = 0.35
FPSLabel.Position = UDim2.new(1, -115, 0.5, -10)
FPSLabel.Size = UDim2.new(0, 48, 0, 20)
FPSLabel.Font = Enum.Font.GothamMedium
FPSLabel.Text = "60 FPS"
FPSLabel.TextColor3 = DahliaAccentText
FPSLabel.TextSize = 11
FPSLabel.ZIndex = 4
Instance.new("UICorner", FPSLabel).CornerRadius = UDim.new(0, 4)

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Parent = TopBar
MinimizeBtn.BackgroundColor3 = DahliaBgRow
MinimizeBtn.BackgroundTransparency = 0.35
MinimizeBtn.BorderSizePixel = 0
MinimizeBtn.Position = UDim2.new(1, -58, 0.5, -10)
MinimizeBtn.Size = UDim2.new(0, 20, 0, 20)
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.Text = "-"
MinimizeBtn.TextColor3 = Color3.fromRGB(245, 230, 255)
MinimizeBtn.TextSize = 15
MinimizeBtn.ZIndex = 4
Instance.new("UICorner", MinimizeBtn).CornerRadius = UDim.new(0, 4)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = TopBar
CloseBtn.BackgroundColor3 = Color3.fromRGB(219, 39, 119)
CloseBtn.BackgroundTransparency = 0.2
CloseBtn.BorderSizePixel = 0
CloseBtn.Position = UDim2.new(1, -34, 0.5, -10)
CloseBtn.Size = UDim2.new(0, 20, 0, 20)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 11
CloseBtn.ZIndex = 4
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 4)

local Body = Instance.new("Frame", MainFrame)
Body.BackgroundTransparency = 1
Body.Position = UDim2.new(0, 0, 0, 32)
Body.Size = UDim2.new(1, 0, 1, -32)
Body.ZIndex = 3

local Sidebar = Instance.new("ScrollingFrame", Body)
Sidebar.BackgroundColor3 = DahliaBgPanel
Sidebar.BackgroundTransparency = 0.42
Sidebar.BorderSizePixel = 0
Sidebar.Position = UDim2.new(0, 0, 0, 0)
Sidebar.Size = UDim2.new(0, 125, 1, -48)
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
Sidebar.ScrollBarThickness = 2
Sidebar.ZIndex = 4

local SBLayout = Instance.new("UIListLayout", Sidebar)
SBLayout.SortOrder = Enum.SortOrder.LayoutOrder
SBLayout.Padding = UDim.new(0, 4)

local SBPadding = Instance.new("UIPadding", Sidebar)
SBPadding.PaddingTop = UDim.new(0, 4)
SBPadding.PaddingLeft = UDim.new(0, 3)
SBPadding.PaddingRight = UDim.new(0, 3)

local UserBox = Instance.new("Frame", Body)
UserBox.BackgroundColor3 = DahliaBgPanel
UserBox.BackgroundTransparency = 0.38
UserBox.BorderSizePixel = 0
UserBox.Size = UDim2.new(0, 119, 0, 42)
UserBox.Position = UDim2.new(0, 3, 1, -45)
UserBox.ZIndex = 5
Instance.new("UICorner", UserBox).CornerRadius = UDim.new(0, 5)

local playerName = LocalPlayer and LocalPlayer.Name or "Player"
local playerDisplay = LocalPlayer and LocalPlayer.DisplayName or playerName

local UserTxt = Instance.new("TextLabel", UserBox)
UserTxt.BackgroundTransparency = 1
UserTxt.Position = UDim2.new(0, 6, 0, 0)
UserTxt.Size = UDim2.new(1, -10, 1, 0)
UserTxt.Font = Enum.Font.GothamBold
UserTxt.Text = "👤 " .. playerDisplay .. "\n@" .. playerName
UserTxt.TextColor3 = DahliaAccentText
UserTxt.TextSize = 10.5
UserTxt.TextXAlignment = Enum.TextXAlignment.Left
UserTxt.TextTruncate = Enum.TextTruncate.AtEnd
UserTxt.ZIndex = 6

local ContentHolder = Instance.new("Frame", Body)
ContentHolder.BackgroundColor3 = DahliaBgMain
ContentHolder.BackgroundTransparency = 0.65
ContentHolder.BorderSizePixel = 0
ContentHolder.Position = UDim2.new(0, 130, 0, 0)
ContentHolder.Size = UDim2.new(1, -130, 1, 0)
ContentHolder.ZIndex = 4

local allTabButtons = {}
local allTabPages = {}

local function CreateTab(tabName)
    local Page = Instance.new("ScrollingFrame", ContentHolder)
    Page.Name = tabName .. "Page"
    Page.BackgroundTransparency = 1
    Page.Position = UDim2.new(0, 0, 0, 4)
    Page.Size = UDim2.new(1, -8, 1, -4)
    Page.CanvasSize = UDim2.new(0, 0, 0, 0)
    Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Page.ScrollBarThickness = 3
    Page.Visible = false
    Page.ZIndex = 5

    local PLayout = Instance.new("UIListLayout", Page)
    PLayout.SortOrder = Enum.SortOrder.LayoutOrder
    PLayout.Padding = UDim.new(0, 6)

    local TabBtn = Instance.new("TextButton", Sidebar)
    TabBtn.BackgroundColor3 = DahliaBgRow
    TabBtn.BackgroundTransparency = 0.45
    TabBtn.BorderSizePixel = 0
    TabBtn.Size = UDim2.new(1, 0, 0, 32)
    TabBtn.Font = Enum.Font.GothamBold
    TabBtn.Text = "  " .. tabName
    TabBtn.TextColor3 = DahliaAccentText
    TabBtn.TextSize = 13
    TabBtn.TextXAlignment = Enum.TextXAlignment.Left
    TabBtn.ZIndex = 5
    Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0, 5)

    local TabStroke = Instance.new("UIStroke", TabBtn)
    TabStroke.Color = DahliaBorderSoft
    TabStroke.Transparency = 1

    table.insert(allTabButtons, {Btn = TabBtn, Stroke = TabStroke, Page = Page})
    table.insert(allTabPages, Page)

    TabBtn.MouseButton1Click:Connect(function()
        for _, entry in ipairs(allTabButtons) do
            entry.Btn.BackgroundColor3 = DahliaBgRow
            entry.Btn.BackgroundTransparency = 0.45
            entry.Btn.TextColor3 = DahliaAccentText
            entry.Stroke.Transparency = 1
        end

        for _, p in ipairs(allTabPages) do
            p.Visible = false
        end

        Page.Visible = true
        TabBtn.BackgroundColor3 = Color3.fromRGB(139, 52, 212)
        TabBtn.BackgroundTransparency = 0.25
        TabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        TabStroke.Transparency = 0.1
    end)

    if #allTabPages == 1 then
        Page.Visible = true
        TabBtn.BackgroundColor3 = Color3.fromRGB(139, 52, 212)
        TabBtn.BackgroundTransparency = 0.25
        TabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        TabStroke.Transparency = 0.1
    end

    return Page
end

local TabInfo = CreateTab("Info")
local TabEvent = CreateTab("Event")
local TabShop = CreateTab("Shop")
local TabSelling = CreateTab("Auto Selling")
local TabSettings = CreateTab("Settings")

local function CreateAccordionSection(parent, titleText)
    local sec = Instance.new("Frame", parent)
    sec.BackgroundColor3 = DahliaBgPanel
    sec.BackgroundTransparency = 0.36
    sec.BorderSizePixel = 0
    sec.Size = UDim2.new(1, 0, 0, 0)
    sec.AutomaticSize = Enum.AutomaticSize.Y
    sec.ZIndex = 6
    Instance.new("UICorner", sec).CornerRadius = UDim.new(0, 5)

    local stroke = Instance.new("UIStroke", sec)
    stroke.Color = DahliaBorderSoft
    stroke.Transparency = 0.45

    local mainLayout = Instance.new("UIListLayout", sec)
    mainLayout.SortOrder = Enum.SortOrder.LayoutOrder
    mainLayout.Padding = UDim.new(0, 6)

    local headerBtn = Instance.new("TextButton", sec)
    headerBtn.BackgroundTransparency = 1
    headerBtn.Size = UDim2.new(1, 0, 0, 32)
    headerBtn.Font = Enum.Font.GothamBold
    headerBtn.Text = "  🔹 " .. titleText
    headerBtn.TextColor3 = DahliaAccentText
    headerBtn.TextSize = 15
    headerBtn.TextXAlignment = Enum.TextXAlignment.Left
    headerBtn.ZIndex = 7

    local chevron = Instance.new("TextLabel", headerBtn)
    chevron.BackgroundTransparency = 1
    chevron.Position = UDim2.new(1, -22, 0, 0)
    chevron.Size = UDim2.new(0, 18, 1, 0)
    chevron.Font = Enum.Font.GothamBold
    chevron.Text = "▲"
    chevron.TextColor3 = DahliaAccentText
    chevron.TextSize = 12
    chevron.ZIndex = 7

    local container = Instance.new("Frame", sec)
    container.BackgroundTransparency = 1
    container.Size = UDim2.new(1, 0, 0, 0)
    container.AutomaticSize = Enum.AutomaticSize.Y
    container.ClipsDescendants = true
    container.ZIndex = 6

    local containerLayout = Instance.new("UIListLayout", container)
    containerLayout.SortOrder = Enum.SortOrder.LayoutOrder
    containerLayout.Padding = UDim.new(0, 6)

    local padding = Instance.new("UIPadding", container)
    padding.PaddingBottom = UDim.new(0, 6)
    padding.PaddingLeft = UDim.new(0, 6)
    padding.PaddingRight = UDim.new(0, 6)

    local isOpen = true
    headerBtn.MouseButton1Click:Connect(function()
        isOpen = not isOpen
        container.Visible = isOpen
        chevron.Text = isOpen and "▲" or "▼"
    end)

    return container
end

local function CreateToggle(parentSec, text, callback)
    local row = Instance.new("TextButton", parentSec)
    row.BackgroundColor3 = DahliaBgRow
    row.BackgroundTransparency = 0.42
    row.BorderSizePixel = 0
    row.Size = UDim2.new(1, 0, 0, 28)
    row.AutoButtonColor = false
    row.Font = Enum.Font.GothamBold
    row.Text = "    " .. text
    row.TextColor3 = Color3.fromRGB(252, 245, 255)
    row.TextSize = 13.5
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.ZIndex = 7
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 4)

    local pill = Instance.new("Frame", row)
    pill.BackgroundColor3 = DahliaBgTop
    pill.BackgroundTransparency = 0.25
    pill.BorderSizePixel = 0
    pill.Position = UDim2.new(1, -42, 0.5, -8)
    pill.Size = UDim2.new(0, 36, 0, 16)
    pill.ZIndex = 8
    local pillCorner = Instance.new("UICorner", pill)
    pillCorner.CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame", pill)
    knob.BackgroundColor3 = Color3.fromRGB(216, 180, 254)
    knob.BorderSizePixel = 0
    knob.Position = UDim2.new(0, 2, 0.5, -6)
    knob.Size = UDim2.new(0, 12, 0, 12)
    knob.ZIndex = 9
    local knobCorner = Instance.new("UICorner", knob)
    knobCorner.CornerRadius = UDim.new(1, 0)

    local state = false
    row.MouseButton1Click:Connect(function()
        state = not state
        if state then
            pill.BackgroundColor3 = Color3.fromRGB(192, 132, 252)
            pill.BackgroundTransparency = 0.1
            knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            knob.Position = UDim2.new(1, -14, 0.5, -6)
        else
            pill.BackgroundColor3 = DahliaBgTop
            pill.BackgroundTransparency = 0.25
            knob.BackgroundColor3 = Color3.fromRGB(216, 180, 254)
            knob.Position = UDim2.new(0, 2, 0.5, -6)
        end
        if callback then callback(state) end
    end)
    return row
end

local activePopups = {}

local function IsPointInGui(guiObj, pos)
    if not guiObj or not guiObj.Visible then return false end
    local absPos = guiObj.AbsolutePosition
    local absSize = guiObj.AbsoluteSize
    return pos.X >= absPos.X and pos.X <= (absPos.X + absSize.X)
       and pos.Y >= absPos.Y and pos.Y <= (absPos.Y + absSize.Y)
end

local function CloseAllPopupsExcept(exceptEntry)
    for _, entry in ipairs(activePopups) do
        if entry ~= exceptEntry and entry.IsOpen() then
            entry.Close()
        end
    end
end

local function CreateSelectedDropdown(parentSec, titleText, itemsTable, onItemsChanged, shopGuiName, scanMode, disableScan)
    local dropFrame = Instance.new("Frame", parentSec)
    dropFrame.BackgroundColor3 = DahliaBgPanel
    dropFrame.BackgroundTransparency = 0.42
    dropFrame.BorderSizePixel = 0
    dropFrame.Size = UDim2.new(1, 0, 0, 32)
    dropFrame.ZIndex = 7
    Instance.new("UICorner", dropFrame).CornerRadius = UDim.new(0, 4)

    local dropBtn = Instance.new("TextButton", dropFrame)
    dropBtn.BackgroundColor3 = DahliaBgRow
    dropBtn.BackgroundTransparency = 0.35
    dropBtn.BorderSizePixel = 0
    dropBtn.Size = UDim2.new(1, 0, 1, 0)
    dropBtn.Font = Enum.Font.GothamBold
    dropBtn.Text = "  📂 " .. titleText
    dropBtn.TextColor3 = DahliaAccentText
    dropBtn.TextSize = 14.5
    dropBtn.TextXAlignment = Enum.TextXAlignment.Left
    dropBtn.ZIndex = 8
    Instance.new("UICorner", dropBtn).CornerRadius = UDim.new(0, 4)

    local summaryLabel = Instance.new("TextLabel", dropBtn)
    summaryLabel.BackgroundTransparency = 1
    summaryLabel.Position = UDim2.new(1, -230, 0, 0)
    summaryLabel.Size = UDim2.new(0, 210, 1, 0)
    summaryLabel.Font = Enum.Font.GothamBold
    summaryLabel.Text = "[0 Selected]"
    summaryLabel.TextColor3 = Color3.fromRGB(216, 180, 254)
    summaryLabel.TextSize = 13.5
    summaryLabel.TextXAlignment = Enum.TextXAlignment.Right
    summaryLabel.ZIndex = 9

    local dropArrow = Instance.new("TextLabel", dropBtn)
    dropArrow.BackgroundTransparency = 1
    dropArrow.Position = UDim2.new(1, -20, 0, 0)
    dropArrow.Size = UDim2.new(0, 15, 1, 0)
    dropArrow.Font = Enum.Font.GothamBold
    dropArrow.Text = "▼"
    dropArrow.TextColor3 = DahliaAccentText
    dropArrow.TextSize = 11
    dropArrow.ZIndex = 9

    local popupOverlay = Instance.new("Frame", ScreenGui)
    popupOverlay.BackgroundColor3 = DahliaPopupBg
    popupOverlay.BackgroundTransparency = 0.32
    popupOverlay.BorderSizePixel = 0
    popupOverlay.Size = UDim2.new(0, 285, 0, 275)
    popupOverlay.AnchorPoint = Vector2.new(0.5, 0.5)
    popupOverlay.Position = UDim2.new(0.69, 0, 0.55, 0)
    popupOverlay.Visible = false
    popupOverlay.ZIndex = 10
    Instance.new("UICorner", popupOverlay).CornerRadius = UDim.new(0, 8)

    local popupStroke = Instance.new("UIStroke", popupOverlay)
    popupStroke.Color = Color3.fromRGB(255, 255, 255)
    popupStroke.Thickness = 2

    local popupRainbowGrad = Instance.new("UIGradient")
    popupRainbowGrad.Color = RainbowShadowGradient.Color
    popupRainbowGrad.Parent = popupStroke
    table.insert(popupRainbowGradients, popupRainbowGrad)

    local popupHeader = Instance.new("Frame", popupOverlay)
    popupHeader.BackgroundColor3 = DahliaPopupHeader
    popupHeader.BackgroundTransparency = 0.28
    popupHeader.BorderSizePixel = 0
    popupHeader.Size = UDim2.new(1, 0, 0, 32)
    popupHeader.ZIndex = 11
    Instance.new("UICorner", popupHeader).CornerRadius = UDim.new(0, 8)

    local popupTitle = Instance.new("TextLabel", popupHeader)
    popupTitle.BackgroundTransparency = 1
    popupTitle.Position = UDim2.new(0, 12, 0, 0)
    popupTitle.Size = UDim2.new(1, -20, 1, 0)
    popupTitle.Font = Enum.Font.GothamBold
    popupTitle.Text = "⚙️ " .. titleText
    popupTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    popupTitle.TextSize = 13.5
    popupTitle.TextXAlignment = Enum.TextXAlignment.Left
    popupTitle.ZIndex = 12

    local popupBody = Instance.new("Frame", popupOverlay)
    popupBody.BackgroundTransparency = 1
    popupBody.Position = UDim2.new(0, 0, 0, 34)
    popupBody.Size = UDim2.new(1, 0, 1, -34)
    popupBody.ZIndex = 11

    local pbLayout = Instance.new("UIListLayout", popupBody)
    pbLayout.SortOrder = Enum.SortOrder.LayoutOrder
    pbLayout.Padding = UDim.new(0, 5)

    local pbPadding = Instance.new("UIPadding", popupBody)
    pbPadding.PaddingTop = UDim.new(0, 4)
    pbPadding.PaddingLeft = UDim.new(0, 8)
    pbPadding.PaddingRight = UDim.new(0, 8)
    pbPadding.PaddingBottom = UDim.new(0, 8)

    local searchBox = Instance.new("TextBox", popupBody)
    searchBox.BackgroundColor3 = DahliaPopupItem
    searchBox.BackgroundTransparency = 0.35
    searchBox.BorderSizePixel = 0
    searchBox.Size = UDim2.new(1, 0, 0, 28)
    searchBox.Font = Enum.Font.Gotham
    searchBox.PlaceholderText = "🔍 Search item..."
    searchBox.Text = ""
    searchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    searchBox.PlaceholderColor3 = Color3.fromRGB(233, 213, 255)
    searchBox.TextSize = 13
    searchBox.ZIndex = 12
    Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 4)

    local listContainer = Instance.new("ScrollingFrame", popupBody)
    listContainer.BackgroundTransparency = 1
    listContainer.Size = UDim2.new(1, 0, 0, 185)
    listContainer.CanvasSize = UDim2.new(0, 0, 0, (#itemsTable * 32) + 10)
    listContainer.ScrollBarThickness = 3
    listContainer.ZIndex = 12

    local listLayout = Instance.new("UIListLayout", listContainer)
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Padding = UDim.new(0, 4)

    local selectedItems = {}
    local itemRows = {}

    local function updateSummary()
        if #selectedItems == 0 then
            summaryLabel.Text = "[0 Selected]"
        elseif #selectedItems == 1 then
            summaryLabel.Text = "[" .. selectedItems[1] .. "]"
        else
            summaryLabel.Text = "[" .. #selectedItems .. " Items Selected]"
        end
    end

    local function applyFilter()
        local query = searchBox.Text:lower()
        local visibleCount = 0
        for _, rowData in ipairs(itemRows) do
            if query == "" or string.find(rowData.Name:lower(), query, 1, true) then
                rowData.Btn.Visible = true
                visibleCount = visibleCount + 1
            else
                rowData.Btn.Visible = false
            end
        end
        listContainer.CanvasSize = UDim2.new(0, 0, 0, (visibleCount * 32) + 10)
    end

    local function rebuildList(sourceList)
        for _, child in ipairs(listContainer:GetChildren()) do
            if child:IsA("TextButton") then
                child:Destroy()
            end
        end
        table.clear(itemRows)

        for _, itemName in ipairs(sourceList) do
            local isSelected = table.find(selectedItems, itemName) ~= nil

            local itemRow = Instance.new("TextButton", listContainer)
            itemRow.BackgroundColor3 = isSelected and DahliaPopupSelected or DahliaPopupItem
            itemRow.BackgroundTransparency = isSelected and 0.2 or 0.36
            itemRow.BorderSizePixel = 0
            itemRow.Size = UDim2.new(1, 0, 0, 28)
            itemRow.AutoButtonColor = false
            itemRow.Font = Enum.Font.GothamBold
            itemRow.Text = "    " .. itemName
            itemRow.TextColor3 = Color3.fromRGB(255, 255, 255)
            itemRow.TextSize = 14.5
            itemRow.TextXAlignment = Enum.TextXAlignment.Left
            itemRow.ZIndex = 13
            Instance.new("UICorner", itemRow).CornerRadius = UDim.new(0, 3)

            table.insert(itemRows, {Btn = itemRow, Name = itemName})

            itemRow.MouseButton1Click:Connect(function()
                local idx = table.find(selectedItems, itemName)
                if not idx then
                    isSelected = true
                    itemRow.BackgroundColor3 = DahliaPopupSelected
                    itemRow.BackgroundTransparency = 0.2
                    table.insert(selectedItems, itemName)
                else
                    isSelected = false
                    itemRow.BackgroundColor3 = DahliaPopupItem
                    itemRow.BackgroundTransparency = 0.36
                    table.remove(selectedItems, idx)
                end

                updateSummary()
                if onItemsChanged then onItemsChanged(selectedItems) end
            end)
        end

        applyFilter()
    end

    local function refreshScan()
        local listData = (disableScan or not shopGuiName) and itemsTable or ScanShopItems(shopGuiName, itemsTable, scanMode)
        rebuildList(listData)
        return listData
    end

    refreshScan()
    searchBox:GetPropertyChangedSignal("Text"):Connect(applyFilter)

    local isListOpen = false
    local popupEntry
    popupEntry = {
        Overlay = popupOverlay,
        Trigger = dropBtn,
        IsOpen = function()
            return isListOpen
        end,
        Close = function()
            isListOpen = false
            popupOverlay.Visible = false
            dropArrow.Text = "▼"
            searchBox.Text = ""
        end
    }
    table.insert(activePopups, popupEntry)

    dropBtn.MouseButton1Click:Connect(function()
        local nextState = not isListOpen
        CloseAllPopupsExcept(popupEntry)
        isListOpen = nextState
        if isListOpen and not disableScan and shopGuiName then
            refreshScan()
        end
        popupOverlay.Visible = isListOpen
        dropArrow.Text = isListOpen and "▲" or "▼"
        if not isListOpen then
            searchBox.Text = ""
        end
    end)

    return dropFrame, refreshScan
end

local function CreateActionToggle(parentSec, text, callback)
    local row = Instance.new("TextButton", parentSec)
    row.BackgroundColor3 = DahliaBgRow
    row.BackgroundTransparency = 0.42
    row.BorderSizePixel = 0
    row.Size = UDim2.new(1, 0, 0, 28)
    row.AutoButtonColor = false
    row.Font = Enum.Font.GothamBold
    row.Text = "    ⚡ " .. text
    row.TextColor3 = Color3.fromRGB(252, 245, 255)
    row.TextSize = 13.5
    row.TextXAlignment = Enum.TextXAlignment.Left
    row.ZIndex = 7
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 4)

    local pill = Instance.new("Frame", row)
    pill.BackgroundColor3 = DahliaBgTop
    pill.BackgroundTransparency = 0.25
    pill.BorderSizePixel = 0
    pill.Position = UDim2.new(1, -42, 0.5, -8)
    pill.Size = UDim2.new(0, 36, 0, 16)
    pill.ZIndex = 8
    local pillCorner = Instance.new("UICorner", pill)
    pillCorner.CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame", pill)
    knob.BackgroundColor3 = Color3.fromRGB(216, 180, 254)
    knob.BorderSizePixel = 0
    knob.Position = UDim2.new(0, 2, 0.5, -6)
    knob.Size = UDim2.new(0, 12, 0, 12)
    knob.ZIndex = 9
    local knobCorner = Instance.new("UICorner", knob)
    knobCorner.CornerRadius = UDim.new(1, 0)

    local state = false
    row.MouseButton1Click:Connect(function()
        state = not state
        if state then
            pill.BackgroundColor3 = Color3.fromRGB(192, 132, 252)
            pill.BackgroundTransparency = 0.1
            knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            knob.Position = UDim2.new(1, -14, 0.5, -6)
        else
            pill.BackgroundColor3 = DahliaBgTop
            pill.BackgroundTransparency = 0.25
            knob.BackgroundColor3 = Color3.fromRGB(216, 180, 254)
            knob.Position = UDim2.new(0, 2, 0.5, -6)
        end
        if callback then callback(state) end
    end)
    return row
end

-- === TAB EVENT & SHOP ===
local SecChristmasGift = CreateAccordionSection(TabEvent, "CHRISTMAST GIFT")
CreateToggle(SecChristmasGift, "Required Collection Plant", function(state)
    requiredPlantCollectActive = (state == true)
    getgenv().ZedHubConfig.AutoCollect = state
    enabled["Auto Collect Required Fruit"] = state
    if state then
        local fn = rawget(getgenv(), "ZedHarvestFestiveOnce")
        if type(fn) == "function" then
            task.spawn(function()
                pcall(fn, true)
            end)
        end
    end
end)
CreateToggle(SecChristmasGift, "Required Submit Plant", function(state)
    local active = (state == true)
    getgenv().ZedHubConfig.AutoSubmit = active
    enabled["Auto Submit Required Fruit"] = active
    if active then
        local fn = rawget(getgenv(), "ZedSubmitChristmasGiftV2Once")
        if type(fn) == "function" then
            task.spawn(function()
                pcall(fn)
            end)
        end
    end
end)
CreateToggle(SecChristmasGift, "Auto Restart", function(state)
    local active = (state == true)
    getgenv().ZedHubConfig.AutoRestart = active
    enabled["Auto Restart"] = active
    if active then
        local restartRemote = FindAncientArcRestartRemote()
        if restartRemote then
            task.spawn(function()
                pcall(FireAncientArcRestart, restartRemote)
            end)
        end
    end
end)

local SecChristmasShop = CreateAccordionSection(TabEvent, "Chrismast Seed & Jingle Bells Shop")
CreateSelectedDropdown(SecChristmasShop, "Christmast Seeds Shop", ChristmastSeedsShopItems, function(selectedItems)
    ChristmasShopState.SelectedSeedItems = selectedItems
    getgenv().ZedHubConfig.ChristmasEventShop.SelectedSeedItems = selectedItems
    enabled["Christmast Seeds Shop"] = selectedItems
end, nil, nil, true)
CreateSelectedDropdown(SecChristmasShop, "Jingle Bells Shop", JingleBellsShopItems, function(selectedItems)
    ChristmasShopState.SelectedBellItems = selectedItems
    getgenv().ZedHubConfig.ChristmasEventShop.SelectedBellItems = selectedItems
    enabled["Jingle Bells Shop"] = selectedItems
end, nil, nil, true)
CreateActionToggle(SecChristmasShop, "Auto Buy Christmast Seeds & Jingle Bells", function(state)
    local active = (state == true)
    ChristmasShopState.Active = active
    getgenv().ZedHubConfig.ChristmasEventShop.Active = active
    enabled["Auto Buy Christmast Seeds & Jingle Bells"] = active
end)
CreateToggle(SecChristmasShop, "Auto Colection Festive Fruit", function(state)
    local active = (state == true)
    ChristmasShopState.AutoCollectFestiveFruit = active
    getgenv().ZedHubConfig.ChristmasEventShop.AutoCollectFestiveFruit = active
    enabled["Auto Colection Festive Fruit"] = active
    if active then
        local fn = rawget(getgenv(), "ZedHarvestFestiveOnce")
        if type(fn) == "function" then
            task.spawn(function()
                pcall(fn, true)
            end)
        end
    end
end)
CreateToggle(SecChristmasShop, "Auto Submit All Festive Fruit", function(state)
    local active = (state == true)
    ChristmasShopState.AutoSubmitAllFestiveFruit = active
    getgenv().ZedHubConfig.ChristmasEventShop.AutoSubmitAllFestiveFruit = active
    enabled["Auto Submit All Festive Fruit"] = active
    if active then
        local xmasSellRemote = FindChristmasSellInventoryRemote()
        if xmasSellRemote then
            task.spawn(function()
                pcall(FireChristmasSellInventoryAll, xmasSellRemote)
            end)
        end
    end
end)

local SecNaughtyOrNice = CreateAccordionSection(TabEvent, "NAUGHTY OR NICE")
CreateToggle(SecNaughtyOrNice, "Auto Colection Require Fruits", function(state)
    naughtyOrNiceCollectActive = (state == true)
    getgenv().ZedHubConfig.NaughtyOrNice.AutoCollectRequiredFruits = state
    if state then
        local resetFn = rawget(getgenv(), "ZedResetNaughtyOrNiceCache")
        if type(resetFn) == "function" then
            pcall(resetFn)
        end
        local harvestFn = rawget(getgenv(), "ZedHarvestNaughtyOrNiceOnce")
        if type(harvestFn) == "function" then
            task.spawn(function()
                pcall(harvestFn)
            end)
        end
    end
end)
CreateToggle(SecNaughtyOrNice, "Auto Submit", function(state)
    local active = (state == true)
    getgenv().ZedHubConfig.NaughtyOrNice.AutoSubmit = active
    if active then
        local naughtyRemote = FindNaughtyOrNiceSubmitRemote()
        if naughtyRemote then
            task.spawn(function()
                pcall(FireNaughtyOrNiceSubmit, naughtyRemote)
            end)
        end
    end
end)

local SecAnubisScale = CreateAccordionSection(TabEvent, "ANUBIS SCALE")
CreateToggle(SecAnubisScale, "Submit High Fruit", function(state)
    getgenv().ZedHubConfig.AnubisScale.SubmitHighFruit = state
end)
CreateToggle(SecAnubisScale, "Auto Finish", function(state)
    getgenv().ZedHubConfig.AnubisScale.AutoFinish = state
end)

local SecTurkeyHunt = CreateAccordionSection(TabEvent, "TURKEY HUNT")
CreateToggle(SecTurkeyHunt, "Auto Start Hunt", function(state)
    getgenv().ZedHubConfig.TurkeyHunt.AutoStartHunt = state
end)
CreateToggle(SecTurkeyHunt, "Auto Claim Hunt Item", function(state)
    getgenv().ZedHubConfig.TurkeyHunt.AutoClaimHuntItem = state
end)

-- === 3 SHOP: SEED, EGG, GEAR (FILTER KHUSUS KATEGORI) ===
local SecShopSeed = CreateAccordionSection(TabShop, "SHOP SEED")
local _, RefreshSeedScan = CreateSelectedDropdown(SecShopSeed, "Shop Seed List", {}, function(items)
    getgenv().ZedHubConfig.MainShopBuy.MainSeed.Items = items
    enabled["Select Seed "] = items
end, "Seed_Shop", "seed")
CreateActionToggle(SecShopSeed, "Auto Buy (Selected)", function(state) SetShopFlag("MainSeed", "Active", state) end)
CreateActionToggle(SecShopSeed, "Auto Buy All", function(state) SetShopFlag("MainSeed", "BuyAll", state) end)

local SecShopEgg = CreateAccordionSection(TabShop, "SHOP EGG")
local _, RefreshEggScan = CreateSelectedDropdown(SecShopEgg, "Shop Egg List", ShopEggManualItems, function(items)
    getgenv().ZedHubConfig.MainShopBuy.MainEgg.Items = items
    enabled["Select Eggs  "] = items
end, "PetShop_UI", "egg")
CreateActionToggle(SecShopEgg, "Auto Buy (Selected)", function(state) SetShopFlag("MainEgg", "Active", state) end)
CreateActionToggle(SecShopEgg, "Auto Buy All", function(state) SetShopFlag("MainEgg", "BuyAll", state) end)

local SecShopGear = CreateAccordionSection(TabShop, "SHOP GEAR")
local _, RefreshGearScan = CreateSelectedDropdown(SecShopGear, "Shop Gear List", {}, function(items)
    getgenv().ZedHubConfig.MainShopBuy.MainGear.Items = items
    enabled["Select Gears"] = items
end, "Gear_Shop", "gear")
CreateActionToggle(SecShopGear, "Auto Buy (Selected)", function(state) SetShopFlag("MainGear", "Active", state) end)
CreateActionToggle(SecShopGear, "Auto Buy All", function(state) SetShopFlag("MainGear", "BuyAll", state) end)

task.defer(function()
    pcall(function()
        if RefreshSeedScan then RefreshSeedScan() end
        if RefreshEggScan then RefreshEggScan() end
        if RefreshGearScan then RefreshGearScan() end
    end)
end)

-- === TAB AUTO SELLING & PREVENT MODE ===
local SecSell = CreateAccordionSection(TabSelling, "AUTO SELLING")

CreateToggle(SecSell, "Allow Sell If Backpack Is Max", function(state)
    enabled["Allow Sell If Backpack Is Max"] = state
    getgenv().ZedHubConfig.AllowSellIfBackpackFull = state
end)

CreateToggle(SecSell, "Auto Sell", function(state)
    enabled["Auto Sell"] = state
    getgenv().ZedHubConfig.AutoSellFruit = state
end)

local SecPrevent = CreateAccordionSection(TabSelling, "PREVENT MODE")

CreateToggle(SecPrevent, "Enable Prevent Mode", function(state)
    enabled["Enable Prevent Mode"] = state
    getgenv().ZedHubConfig.EnablePreventMode = state
end)

CreateSelectedDropdown(SecPrevent, "Prevent Sell Fruits", scannedFruits, function(items)
    enabled["Prevent Sell Fruits"] = items
    getgenv().ZedHubConfig.PreventSellFruits = items
end)

CreateSelectedDropdown(SecPrevent, "Prevent Sell Mutation", scannedMutations, function(items)
    enabled["Prevent Sell Mutation"] = items
    getgenv().ZedHubConfig.PreventSellMutation = items
end)

CreateSelectedDropdown(SecPrevent, "Prevent Sell Variant", scannedVariants, function(items)
    enabled["Prevent Sell Variant"] = items
    getgenv().ZedHubConfig.PreventSellVariant = items
end)

-- === TAB INFO: AVATAR ROBLOX + ZEDHUB DISCORD & YOUTUBE + CONSOLE ===
local ProfileBody = CreateAccordionSection(TabInfo, "ROBLOX PROFILE")
local ProfileCard = Instance.new("Frame", ProfileBody)
ProfileCard.BackgroundColor3 = DahliaBgRow
ProfileCard.BackgroundTransparency = 0.42
ProfileCard.BorderSizePixel = 0
ProfileCard.Size = UDim2.new(1, 0, 0, 62)
ProfileCard.ZIndex = 7
Instance.new("UICorner", ProfileCard).CornerRadius = UDim.new(0, 5)

local AvatarImg = Instance.new("ImageLabel", ProfileCard)
AvatarImg.BackgroundColor3 = DahliaBgTop
AvatarImg.BackgroundTransparency = 0.25
AvatarImg.BorderSizePixel = 0
AvatarImg.Position = UDim2.new(0, 8, 0.5, -23)
AvatarImg.Size = UDim2.new(0, 46, 0, 46)
AvatarImg.Image = ""
AvatarImg.ZIndex = 8
Instance.new("UICorner", AvatarImg).CornerRadius = UDim.new(1, 0)

local AvatarStroke = Instance.new("UIStroke", AvatarImg)
AvatarStroke.Color = DahliaBorderSoft
AvatarStroke.Thickness = 1.5

local ProfileInfoLabel = Instance.new("TextLabel", ProfileCard)
ProfileInfoLabel.BackgroundTransparency = 1
ProfileInfoLabel.Position = UDim2.new(0, 62, 0, 0)
ProfileInfoLabel.Size = UDim2.new(1, -70, 1, 0)
ProfileInfoLabel.Font = Enum.Font.GothamBold
ProfileInfoLabel.Text = playerDisplay .. "\n@" .. playerName .. "\nID: " .. tostring(LocalPlayer and LocalPlayer.UserId or 0)
ProfileInfoLabel.TextColor3 = Color3.fromRGB(252, 245, 255)
ProfileInfoLabel.TextSize = 12.5
ProfileInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
ProfileInfoLabel.TextYAlignment = Enum.TextYAlignment.Center
ProfileInfoLabel.ZIndex = 8

task.spawn(function()
    if LocalPlayer and LocalPlayer.UserId then
        pcall(function()
            local content, isReady = Players:GetUserThumbnailAsync(
                LocalPlayer.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size150x150
            )
            if isReady and content and AvatarImg and AvatarImg.Parent then
                AvatarImg.Image = content
            end
        end)
    end
end)

local SocialBody = CreateAccordionSection(TabInfo, "SOCIAL LINKS")

local SocialHeaderRow = Instance.new("Frame", SocialBody)
SocialHeaderRow.BackgroundTransparency = 1
SocialHeaderRow.Size = UDim2.new(1, 0, 0, 20)
SocialHeaderRow.ZIndex = 7

local DiscordTitleLbl = Instance.new("TextLabel", SocialHeaderRow)
DiscordTitleLbl.BackgroundTransparency = 1
DiscordTitleLbl.Position = UDim2.new(0, 0, 0, 0)
DiscordTitleLbl.Size = UDim2.new(0.485, 0, 1, 0)
DiscordTitleLbl.Font = Enum.Font.GothamBold
DiscordTitleLbl.Text = "Zedhub Discord"
DiscordTitleLbl.TextColor3 = DahliaAccentText
DiscordTitleLbl.TextSize = 12.5
DiscordTitleLbl.TextXAlignment = Enum.TextXAlignment.Center
DiscordTitleLbl.ZIndex = 8

local YoutubeTitleLbl = Instance.new("TextLabel", SocialHeaderRow)
YoutubeTitleLbl.BackgroundTransparency = 1
YoutubeTitleLbl.Position = UDim2.new(0.515, 0, 0, 0)
YoutubeTitleLbl.Size = UDim2.new(0.485, 0, 1, 0)
YoutubeTitleLbl.Font = Enum.Font.GothamBold
YoutubeTitleLbl.Text = "Zedhub Youtube"
YoutubeTitleLbl.TextColor3 = DahliaAccentText
YoutubeTitleLbl.TextSize = 12.5
YoutubeTitleLbl.TextXAlignment = Enum.TextXAlignment.Center
YoutubeTitleLbl.ZIndex = 8

local SocialButtonsRow = Instance.new("Frame", SocialBody)
SocialButtonsRow.BackgroundTransparency = 1
SocialButtonsRow.Size = UDim2.new(1, 0, 0, 36)
SocialButtonsRow.ZIndex = 7

local DiscordBtn = Instance.new("TextButton", SocialButtonsRow)
DiscordBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
DiscordBtn.BackgroundTransparency = 0.22
DiscordBtn.BorderSizePixel = 0
DiscordBtn.Position = UDim2.new(0, 0, 0, 0)
DiscordBtn.Size = UDim2.new(0.485, 0, 1, 0)
DiscordBtn.Font = Enum.Font.GothamBold
DiscordBtn.Text = "💬 Discord"
DiscordBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
DiscordBtn.TextSize = 13
DiscordBtn.ZIndex = 8
Instance.new("UICorner", DiscordBtn).CornerRadius = UDim.new(0, 5)

local DiscordStroke = Instance.new("UIStroke", DiscordBtn)
DiscordStroke.Color = DahliaBorderSoft
DiscordStroke.Transparency = 0.35

local YoutubeBtn = Instance.new("TextButton", SocialButtonsRow)
YoutubeBtn.BackgroundColor3 = Color3.fromRGB(220, 38, 38)
YoutubeBtn.BackgroundTransparency = 0.22
YoutubeBtn.BorderSizePixel = 0
YoutubeBtn.Position = UDim2.new(0.515, 0, 0, 0)
YoutubeBtn.Size = UDim2.new(0.485, 0, 1, 0)
YoutubeBtn.Font = Enum.Font.GothamBold
YoutubeBtn.Text = "▶ YouTube"
YoutubeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
YoutubeBtn.TextSize = 13
YoutubeBtn.ZIndex = 8
Instance.new("UICorner", YoutubeBtn).CornerRadius = UDim.new(0, 5)

local YoutubeStroke = Instance.new("UIStroke", YoutubeBtn)
YoutubeStroke.Color = DahliaBorderSoft
YoutubeStroke.Transparency = 0.35

local ConsoleBody = CreateAccordionSection(TabInfo, "CONSOLE")

local ConsoleTopRow = Instance.new("Frame", ConsoleBody)
ConsoleTopRow.BackgroundTransparency = 1
ConsoleTopRow.Size = UDim2.new(1, 0, 0, 24)
ConsoleTopRow.ZIndex = 7

local ConsoleStatusLbl = Instance.new("TextLabel", ConsoleTopRow)
ConsoleStatusLbl.BackgroundTransparency = 1
ConsoleStatusLbl.Position = UDim2.new(0, 2, 0, 0)
ConsoleStatusLbl.Size = UDim2.new(0.7, 0, 1, 0)
ConsoleStatusLbl.Font = Enum.Font.GothamBold
ConsoleStatusLbl.Text = "🖥️ Output Log"
ConsoleStatusLbl.TextColor3 = DahliaAccentText
ConsoleStatusLbl.TextSize = 12
ConsoleStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
ConsoleStatusLbl.ZIndex = 8

local ClearConsoleBtn = Instance.new("TextButton", ConsoleTopRow)
ClearConsoleBtn.BackgroundColor3 = DahliaBgRow
ClearConsoleBtn.BackgroundTransparency = 0.3
ClearConsoleBtn.BorderSizePixel = 0
ClearConsoleBtn.Position = UDim2.new(0.73, 0, 0, 0)
ClearConsoleBtn.Size = UDim2.new(0.27, 0, 1, 0)
ClearConsoleBtn.Font = Enum.Font.GothamBold
ClearConsoleBtn.Text = "Clear"
ClearConsoleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ClearConsoleBtn.TextSize = 11.5
ClearConsoleBtn.ZIndex = 8
Instance.new("UICorner", ClearConsoleBtn).CornerRadius = UDim.new(0, 4)

local ConsoleScroll = Instance.new("ScrollingFrame", ConsoleBody)
ConsoleScroll.BackgroundColor3 = DahliaBgTop
ConsoleScroll.BackgroundTransparency = 0.38
ConsoleScroll.BorderSizePixel = 0
ConsoleScroll.Size = UDim2.new(1, 0, 0, 96)
ConsoleScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ConsoleScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
ConsoleScroll.ScrollBarThickness = 2
ConsoleScroll.ZIndex = 7
Instance.new("UICorner", ConsoleScroll).CornerRadius = UDim.new(0, 4)

local ConsoleStroke = Instance.new("UIStroke", ConsoleScroll)
ConsoleStroke.Color = DahliaBorderSoft
ConsoleStroke.Transparency = 0.55

local ConsoleListLayout = Instance.new("UIListLayout", ConsoleScroll)
ConsoleListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ConsoleListLayout.Padding = UDim.new(0, 2)

local ConsolePadding = Instance.new("UIPadding", ConsoleScroll)
ConsolePadding.PaddingTop = UDim.new(0, 4)
ConsolePadding.PaddingBottom = UDim.new(0, 4)
ConsolePadding.PaddingLeft = UDim.new(0, 6)
ConsolePadding.PaddingRight = UDim.new(0, 6)

local function SendDiscordWebhookNotice(text)
    local cfg = getgenv().ZedHubConfig and getgenv().ZedHubConfig.Settings
    if not cfg or not cfg.WebhookEnabled then
        return
    end
    local url = tostring(cfg.WebhookUrl or ""):gsub("^%s*(.-)%s*$", "%1")
    if url == "" or not url:match("^https?://") then
        return
    end

    task.spawn(function()
        pcall(function()
            local payload = HttpService:JSONEncode({
                content = "[ZedHub] " .. tostring(text or "")
            })
            local reqFn = (type(request) == "function" and request)
                or (type(http_request) == "function" and http_request)
                or (syn and type(syn.request) == "function" and syn.request)
            if reqFn then
                reqFn({
                    Url = url,
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json" },
                    Body = payload
                })
            else
                HttpService:PostAsync(url, payload, Enum.HttpContentType.ApplicationJson, false)
            end
        end)
    end)
end

local consoleLogCount = 0
local lastBuyLogKey = ""
local lastBuyLogTime = 0

local function AppendConsoleLog(message)
    pcall(function()
        if not ConsoleScroll or not ConsoleScroll.Parent then return end
        consoleLogCount += 1
        local children = {}
        for _, child in ipairs(ConsoleScroll:GetChildren()) do
            if child:IsA("TextLabel") then
                table.insert(children, child)
            end
        end
        if #children >= 60 then
            children[1]:Destroy()
        end

        local stamp = os.date("%H:%M:%S")
        local logLine = Instance.new("TextLabel", ConsoleScroll)
        logLine.BackgroundTransparency = 1
        logLine.Size = UDim2.new(1, 0, 0, 0)
        logLine.AutomaticSize = Enum.AutomaticSize.Y
        logLine.Font = Enum.Font.Code
        logLine.Text = "[" .. stamp .. "] " .. tostring(message or "")
        logLine.TextColor3 = Color3.fromRGB(242, 224, 255)
        logLine.TextSize = 11
        logLine.TextWrapped = true
        logLine.TextXAlignment = Enum.TextXAlignment.Left
        logLine.LayoutOrder = consoleLogCount
        logLine.ZIndex = 8
    end)
end

local function LogBoughtItem(itemName, sourceLabel)
    local cleanName = (StipFlavourText(tostring(itemName or "")) or tostring(itemName or "")):gsub("^%s*(.-)%s*$", "%1")
    if cleanName == "" then return end

    local now = os.clock()
    local dedupKey = tostring(sourceLabel or "") .. ":" .. cleanName:lower()
    if dedupKey == lastBuyLogKey and (now - lastBuyLogTime) < 0.75 then
        return
    end
    lastBuyLogKey = dedupKey
    lastBuyLogTime = now

    local msg = "Terbeli (" .. tostring(sourceLabel or "Shop") .. "): " .. cleanName
    AppendConsoleLog(msg)
    SendDiscordWebhookNotice(msg)
end

getgenv().ZedHubLog = AppendConsoleLog

-- =========================================================================
-- TAB SETTINGS: BUKA TUTUP PERFORMA, BUKA TUTUP WEBHOOK & ANTI AFK
-- =========================================================================
local SecPerformance = CreateAccordionSection(TabSettings, "PERFORMA")

local function SetPerformanceMode(active)
    getgenv().ZedHubConfig.Settings.PerformanceMode = (active == true)
    pcall(function()
        if active then
            Lighting.GlobalShadows = false
            Lighting.FogEnd = 100000
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("PostEffect") or v:IsA("Atmosphere") then
                    v:SetAttribute("ZedSavedEnabled", v.Enabled)
                    if v:IsA("PostEffect") then
                        v.Enabled = false
                    end
                end
            end
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") then
                    obj.Material = Enum.Material.SmoothPlastic
                    obj.Reflectance = 0
                elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
                    obj.Enabled = false
                end
            end
            AppendConsoleLog("Performance mode ON (Low graphics & effects).")
        else
            Lighting.GlobalShadows = true
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("PostEffect") then
                    local saved = v:GetAttribute("ZedSavedEnabled")
                    v.Enabled = (saved ~= false)
                end
            end
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
                    obj.Enabled = true
                end
            end
            AppendConsoleLog("Performance mode OFF.")
        end
    end)
end

CreateToggle(SecPerformance, "Mode Performa Ringan", function(state)
    SetPerformanceMode(state)
end)

local SecWebhook = CreateAccordionSection(TabSettings, "WEBHOOK")

local WebhookInputBox = Instance.new("TextBox", SecWebhook)
WebhookInputBox.BackgroundColor3 = DahliaBgRow
WebhookInputBox.BackgroundTransparency = 0.35
WebhookInputBox.BorderSizePixel = 0
WebhookInputBox.Size = UDim2.new(1, 0, 0, 28)
WebhookInputBox.Font = Enum.Font.Gotham
WebhookInputBox.PlaceholderText = "🔗 Masukkan Discord Webhook URL..."
WebhookInputBox.Text = ""
WebhookInputBox.TextColor3 = Color3.fromRGB(252, 245, 255)
WebhookInputBox.PlaceholderColor3 = Color3.fromRGB(216, 180, 254)
WebhookInputBox.TextSize = 12
WebhookInputBox.ClearTextOnFocus = false
WebhookInputBox.ZIndex = 7
Instance.new("UICorner", WebhookInputBox).CornerRadius = UDim.new(0, 4)

local WebhookInputStroke = Instance.new("UIStroke", WebhookInputBox)
WebhookInputStroke.Color = DahliaBorderSoft
WebhookInputStroke.Transparency = 0.5

WebhookInputBox.FocusLost:Connect(function()
    local cleanUrl = tostring(WebhookInputBox.Text or ""):gsub("^%s*(.-)%s*$", "%1")
    WebhookInputBox.Text = cleanUrl
    getgenv().ZedHubConfig.Settings.WebhookUrl = cleanUrl
    if cleanUrl ~= "" then
        AppendConsoleLog("Webhook URL updated.")
    end
end)

CreateToggle(SecWebhook, "Aktifkan Webhook", function(state)
    local cleanUrl = tostring(WebhookInputBox.Text or ""):gsub("^%s*(.-)%s*$", "%1")
    getgenv().ZedHubConfig.Settings.WebhookUrl = cleanUrl
    getgenv().ZedHubConfig.Settings.WebhookEnabled = (state == true)
    AppendConsoleLog(state and "Webhook enabled." or "Webhook disabled.")
end)

local SecAntiAfk = CreateAccordionSection(TabSettings, "ANTI AFK")

local antiAfkHookReady = false
local function EnsureAntiAfkReady()
    if antiAfkHookReady then return end
    antiAfkHookReady = true
    pcall(function()
        if LocalPlayer and LocalPlayer.Idled then
            LocalPlayer.Idled:Connect(function()
                if getgenv().ZedHubConfig and getgenv().ZedHubConfig.Settings and getgenv().ZedHubConfig.Settings.AntiAfk then
                    pcall(function()
                        local vu = rawget(getgenv(), "VirtualUser") or game:GetService("VirtualUser")
                        if vu then
                            vu:CaptureController()
                            vu:ClickButton2(Vector2.new())
                        end
                    end)
                end
            end)
        end
    end)
end

CreateToggle(SecAntiAfk, "Anti AFK (On / Off)", function(state)
    local active = (state == true)
    getgenv().ZedHubConfig.Settings.AntiAfk = active
    if active then
        EnsureAntiAfkReady()
    end
    AppendConsoleLog(active and "Anti AFK enabled." or "Anti AFK disabled.")
end)

ClearConsoleBtn.MouseButton1Click:Connect(function()
    for _, child in ipairs(ConsoleScroll:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end
    consoleLogCount = 0
    AppendConsoleLog("Console cleared.")
end)

local function CopyLinkFeedback(btn, originalText, linkUrl)
    pcall(function()
        if type(setclipboard) == "function" then
            setclipboard(linkUrl)
        elseif type(toclipboard) == "function" then
            toclipboard(linkUrl)
        end
    end)
    AppendConsoleLog("Copied link: " .. tostring(linkUrl))
    btn.Text = "✅ Copied!"
    task.delay(1.2, function()
        if btn and btn.Parent then
            btn.Text = originalText
        end
    end)
end

DiscordBtn.MouseButton1Click:Connect(function()
    CopyLinkFeedback(DiscordBtn, "💬 Discord", "https://discord.gg/TtNgpzSxX")
end)

YoutubeBtn.MouseButton1Click:Connect(function()
    CopyLinkFeedback(YoutubeBtn, "▶ YouTube", "https://youtube.com/@zedhub")
end)

AppendConsoleLog("ZedHub Purple Dahlia UI initialized.")

-- =========================================================================
-- BACKEND LOOP
-- =========================================================================
local Fn14 = function(optionName, callback)
    task.spawn(function()
        while ScreenGui and ScreenGui.Parent and task.wait(0.5) do
            pcall(function()
                if callback then
                    callback()
                end
            end)
        end
    end)
end

-- LOOP REQUIRED COLLECTION PLANT (DISAMAKAN DENGAN FESTIVE FRUIT)
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if IsRequiredPlantCollectActive() then
            if maxInv() then
                task.wait(1)
            else
                local fn = rawget(getgenv(), "ZedHarvestFestiveOnce")
                if type(fn) == "function" then
                    pcall(fn, false)
                end
                task.wait(0.35)
            end
        else
            task.wait(0.35)
        end
    end
end)

-- LOOP AUTO COLECTION REQUIRE FRUITS (NAUGHTY OR NICE - LOGIKA UJI COBA TANPA NOTIF)
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if IsNaughtyOrNiceCollectActive() then
            if maxInv() then
                task.wait(1)
            else
                local fn = rawget(getgenv(), "ZedHarvestNaughtyOrNiceOnce")
                if type(fn) == "function" then
                    pcall(fn)
                end
                task.wait(0.6)
            end
        else
            task.wait(0.35)
        end
    end
end)

-- LOOP REQUIRED SUBMIT PLANT (CHRISTMASGIFTV2_SUBMITALL, TANPA REPEAT)
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if IsRequiredSubmitPlantActive() then
            local fn = rawget(getgenv(), "ZedSubmitChristmasGiftV2Once")
            if type(fn) == "function" then
                pcall(fn)
            end
            task.wait(1.1)
        else
            task.wait(0.35)
        end
    end
end)

-- LOOP AUTO RESTART ANCIENT ARC
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if IsAncientArcRestartActive() then
            local restartRemote = FindAncientArcRestartRemote()
            if restartRemote then
                pcall(FireAncientArcRestart, restartRemote)
            end
            task.wait(1.5)
        else
            task.wait(0.35)
        end
    end
end)

-- LOOP AUTO SUBMIT NAUGHTY OR NICE ("All" TANPA EQUIP - LOGIKA UJI COBA)
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if IsNaughtyOrNiceSubmitActive() then
            local naughtyRemote = FindNaughtyOrNiceSubmitRemote()
            if naughtyRemote then
                pcall(FireNaughtyOrNiceSubmit, naughtyRemote)
            end
            task.wait(0.5)
        else
            task.wait(0.2)
        end
    end
end)

-- LOOP AUTO COLECTION FESTIVE FRUIT
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if IsAutoCollectFestiveFruitActive() then
            local fn = rawget(getgenv(), "ZedHarvestFestiveOnce")
            if type(fn) == "function" then
                pcall(fn, false)
            end
            task.wait(0.35)
        else
            task.wait(0.3)
        end
    end
end)

-- LOOP AUTO SUBMIT ALL FESTIVE FRUIT (TANPA TP, REMOTE EVENT SAJA)
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if IsAutoSubmitAllFestiveFruitActive() then
            local xmasSellRemote = FindChristmasSellInventoryRemote()
            if xmasSellRemote then
                pcall(FireChristmasSellInventoryAll, xmasSellRemote)
            end
            task.wait(1.2)
        else
            task.wait(0.35)
        end
    end
end)

Fn14("Auto Sell", function()
    if not enabled["Auto Sell"] then
        return
    end

    if not enabled["Allow Sell If Backpack Is Max"] then
        sellFunction.CallSell("Auto Sell")
    elseif toolFunction.IsMaxInventory() then
        sellFunction.CallSell("Auto Sell")
    end

    task.wait(tonumber(enabled["Delay To Sell Inventory"]) or 1)
end)

local function HasStockInFrame(itemFrame)
    if not itemFrame then return false end

    for _, attrName in ipairs({"Stock", "Amount", "Quantity", "Remaining"}) do
        local val = itemFrame:GetAttribute(attrName)
        if type(val) == "number" then
            return val > 0
        end
    end

    local foundZeroOrNoStock = false
    for _, desc in ipairs(itemFrame:GetDescendants()) do
        if desc:IsA("TextLabel") and desc.Text ~= "" then
            local txt = desc.Text:lower():gsub("^%s*(.-)%s*$", "%1")

            if txt == "no stock" or txt == "sold out" or txt == "out of stock"
                or txt:match("^[xX]%s*0%s*stock") or txt:match("^0%s*[xX]%s*stock")
                or txt:match("^[xX]%s*0$") or txt:match("^0%s*[xX]$") then
                foundZeroOrNoStock = true
            else
                local numAfterX = txt:match("^[xX]%s*(%d+)")
                if numAfterX and tonumber(numAfterX) > 0 then
                    return true
                end
                local numBeforeX = txt:match("^(%d+)%s*[xX]")
                if numBeforeX and tonumber(numBeforeX) > 0 then
                    return true
                end
                local stockNum = txt:match("stock%s*:%s*(%d+)")
                if stockNum and tonumber(stockNum) > 0 then
                    return true
                end
            end
        end
    end

    if foundZeroOrNoStock then
        return false
    end

    return false
end

local function BuiltinGetStockGeneric(scrollingFrame, mode, filterList)
    if not scrollingFrame or not scrollingFrame.Parent then
        return nil
    end

    local isBuyAll = (filterList == "no")
    local lookup = {}

    if not isBuyAll then
        if type(filterList) ~= "table" or #filterList == 0 then
            return nil
        end
        for _, name in ipairs(filterList) do
            if type(name) == "string" and name ~= "" then
                lookup[CanonicalItemKey(name)] = true
                lookup[StripSuffixKey(name)] = true
            end
        end
    end

    for _, child in ipairs(scrollingFrame:GetChildren()) do
        if child:IsA("GuiObject") and not child:IsA("UIComponent") then
            local rawName = child.Name
            local lowerName = rawName:lower()

            if not lowerName:find("padding", 1, true)
                and not lowerName:find("layout", 1, true)
                and not lowerName:find("template", 1, true)
                and not lowerName:find("sample", 1, true)
                and not lowerName:find("divider", 1, true) then

                local cleanName = StipFlavourText(rawName) or rawName
                if not IsBlockedShopLabel(cleanName, false, false) then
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
    end

    return nil
end

local function GetActiveShopModule()
    local gShop = rawget(getgenv(), "shop")
    if type(gShop) == "table" and type(gShop.GetStockGeneric) == "function" then
        return gShop
    end
    if type(shop) == "table" and type(shop.GetStockGeneric) == "function" then
        return shop
    end
    return {
        GetStockGeneric = BuiltinGetStockGeneric
    }
end

-- PERBAIKAN KHUSUS SHOP EGG (PETSHOP_UI)
local function HasEggStockInFrame(itemFrame)
    if not itemFrame then
        return false
    end

    for _, desc in ipairs(itemFrame:GetDescendants()) do
        if desc:IsA("TextLabel") or desc:IsA("TextButton") then
            local raw = tostring(desc.Text or "")
            local dName = desc.Name:lower()

            if dName == "stock_text" or dName:find("stock", 1, true) then
                local low = raw:lower()
                if low:find("no stock", 1, true) or low:find("x0", 1, true) or low:match("x%s*0%s*stock") then
                    return false
                end

                local qty = raw:match("[xX]%s*(%d+)") or raw:match("(%d+)%s*[xX]") or raw:match("(%d+)")
                if qty and tonumber(qty) > 0 then
                    return true
                end
            end
        end
    end

    return false
end

local function GetEggStockItem(filterList)
    local scroll = GetExactScrollingFrame("PetShop_UI")
    if not scroll then
        return nil
    end

    local isBuyAll = (filterList == "no")
    local lookup = {}

    if not isBuyAll then
        if type(filterList) ~= "table" or #filterList == 0 then
            return nil
        end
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

            if
                not lowerName:find("padding", 1, true)
                and not lowerName:find("layout", 1, true)
                and not lowerName:find("template", 1, true)
                and not lowerName:find("sample", 1, true)
                and not lowerName:find("divider", 1, true)
            then
                local matched = isBuyAll
                    or lookup[CanonicalItemKey(rawName)]
                    or lookup[StripSuffixKey(rawName)]

                if matched and HasEggStockInFrame(child) then
                    return rawName
                end
            end
        end
    end

    return nil
end

-- 3 SHOP GAME EVENTS
Fn14("Auto Buy Gears", function()
    local cfg = getgenv().ZedHubConfig.MainShopBuy.MainGear
    if not cfg.Active then return end

    local scroll = GetExactScrollingFrame("Gear_Shop")
    if not scroll then return end

    local shopMod = GetActiveShopModule()
    local selected = (#cfg.Items > 0) and cfg.Items or (enabled["Select Gears"] or {})
    local v_6 = shopMod.GetStockGeneric(scroll, "Normal", selected)

    if v_6 then
        gameEvents.BuyGearStock:FireServer(v_6)
        LogBoughtItem(v_6, "Auto Buy Gear")
    end
end)

Fn14("Auto Buy All Gears", function()
    local cfg = getgenv().ZedHubConfig.MainShopBuy.MainGear
    if not cfg.BuyAll then return end

    local scroll = GetExactScrollingFrame("Gear_Shop")
    if not scroll then return end

    local shopMod = GetActiveShopModule()
    local v_6 = shopMod.GetStockGeneric(scroll, "Normal", "no")

    if v_6 then
        gameEvents.BuyGearStock:FireServer(v_6)
        LogBoughtItem(v_6, "Auto Buy All Gear")
    end
end)

Fn14("Auto Buy Eggs", function()
    local cfg = getgenv().ZedHubConfig.MainShopBuy.MainEgg
    if not cfg.Active then return end

    local selected = (#cfg.Items > 0) and cfg.Items or (enabled["Select Eggs  "] or {})
    local v_6 = GetEggStockItem(selected)

    if v_6 then
        gameEvents.BuyPetEgg:FireServer(v_6)
        LogBoughtItem(v_6, "Auto Buy Egg")
    end
end)

Fn14("Auto Buy All Eggs", function()
    local cfg = getgenv().ZedHubConfig.MainShopBuy.MainEgg
    if not cfg.BuyAll then return end

    local v_6 = GetEggStockItem("no")

    if v_6 then
        gameEvents.BuyPetEgg:FireServer(v_6)
        LogBoughtItem(v_6, "Auto Buy All Egg")
    end
end)

Fn14("Auto Buy Seeds", function()
    local cfg = getgenv().ZedHubConfig.MainShopBuy.MainSeed
    if not cfg.Active then return end

    local scroll = GetExactScrollingFrame("Seed_Shop")
    if not scroll then return end

    local shopMod = GetActiveShopModule()
    local selected = (#cfg.Items > 0) and cfg.Items or (enabled["Select Seed "] or {})
    local v_6 = shopMod.GetStockGeneric(scroll, "Normal", selected)

    if v_6 then
        gameEvents.BuySeedStock:FireServer("Shop", v_6)
        LogBoughtItem(v_6, "Auto Buy Seed")
    end
end)

Fn14("Auto Buy All Seeds", function()
    local cfg = getgenv().ZedHubConfig.MainShopBuy.MainSeed
    if not cfg.BuyAll then return end

    local scroll = GetExactScrollingFrame("Seed_Shop")
    if not scroll then return end

    local shopMod = GetActiveShopModule()
    local v_6 = shopMod.GetStockGeneric(scroll, "Normal", "no")

    if v_6 then
        gameEvents.BuySeedStock:FireServer("Shop", v_6)
        LogBoughtItem(v_6, "Auto Buy All Seed")
    end
end)

task.spawn(function()
    while ScreenGui and ScreenGui.Parent and task.wait(0.5) do
        pcall(function()
            if getgenv().ZedHubConfig.FallMarketBuy.Active then
                for _, v_6 in ipairs(getgenv().ZedHubConfig.FallMarketBuy.FallSeed.Items) do
                    gameEvents.BuyEventShopStock:FireServer(v_6, "Fall Market Seed Shop")
                    LogBoughtItem(v_6, "Fall Market Seed")
                    task.wait(0.5)
                end
                for _, v_6 in ipairs(getgenv().ZedHubConfig.FallMarketBuy.FallGear.Items) do
                    gameEvents.BuyEventShopStock:FireServer(v_6, "Fall Market Gear Shop")
                    LogBoughtItem(v_6, "Fall Market Gear")
                    task.wait(0.5)
                end
                for _, v_6 in ipairs(getgenv().ZedHubConfig.FallMarketBuy.FallCrate.Items) do
                    gameEvents.BuyEventShopStock:FireServer(v_6, "Fall Market Cosmetic Shop")
                    LogBoughtItem(v_6, "Fall Market Cosmetic")
                    task.wait(0.5)
                end
                for _, v_6 in ipairs(getgenv().ZedHubConfig.FallMarketBuy.FallPets.Items) do
                    gameEvents.BuyEventShopStock:FireServer(v_6, "Fall Market Pet Shop")
                    LogBoughtItem(v_6, "Fall Market Pet")
                    task.wait(0.5)
                end
            end
        end)
    end
end)

task.spawn(function()
    while ScreenGui and ScreenGui.Parent and task.wait(45) do
        pcall(function()
            local cfg = getgenv().ZedHubConfig and getgenv().ZedHubConfig.Settings
            if cfg and cfg.AntiAfk then
                EnsureAntiAfkReady()
                local vu = rawget(getgenv(), "VirtualUser") or game:GetService("VirtualUser")
                if vu then
                    vu:CaptureController()
                    vu:ClickButton2(Vector2.new())
                end
            end
        end)
    end
end)

-- =========================================================================
-- POP-UP AUTO CLOSE ON OUTSIDE UI CLICK + FPS + RAINBOW + CONTROLS
-- =========================================================================
UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local clickPos = input.Position
        for _, entry in ipairs(activePopups) do
            if entry.IsOpen() then
                local insidePopup = IsPointInGui(entry.Overlay, clickPos)
                local insideTrigger = IsPointInGui(entry.Trigger, clickPos)
                if not insidePopup and not insideTrigger then
                    entry.Close()
                end
            end
        end
    end
end)

local fpsSamples = 0
local fpsElapsed = 0
local rainbowAngle = 0

RunService.RenderStepped:Connect(function(deltaTime)
    if not ScreenGui or not ScreenGui.Parent then
        return
    end

    rainbowAngle = (rainbowAngle + (deltaTime * 95)) % 360
    RainbowStrokeGradient.Rotation = rainbowAngle
    RainbowShadowGradient.Rotation = rainbowAngle
    FloatingStrokeGradient.Rotation = rainbowAngle
    FloatingShadowGradient.Rotation = rainbowAngle
    InnerRing1Grad.Rotation = (rainbowAngle * 1.4) % 360
    InnerRing2Grad.Rotation = (360 - ((rainbowAngle * 1.8) % 360)) % 360

    for _, grad in ipairs(popupRainbowGradients) do
        if grad and grad.Parent then
            grad.Rotation = rainbowAngle
        end
    end

    if RainbowShadow and MainFrame then
        RainbowShadow.Visible = MainFrame.Visible
        RainbowShadow.Position = MainFrame.Position
    end

    if FloatingShadow and FloatingBtn then
        FloatingShadow.Visible = FloatingBtn.Visible
        FloatingShadow.Position = UDim2.new(
            FloatingBtn.Position.X.Scale,
            FloatingBtn.Position.X.Offset - 4,
            FloatingBtn.Position.Y.Scale,
            FloatingBtn.Position.Y.Offset - 4
        )
    end

    if FPSLabel and FPSLabel.Parent then
        fpsSamples += 1
        fpsElapsed += deltaTime

        if fpsElapsed >= 0.35 then
            local currentFps = math.clamp(math.round(fpsSamples / fpsElapsed), 1, 240)
            FPSLabel.Text = tostring(currentFps) .. " FPS"

            if currentFps >= 50 then
                FPSLabel.TextColor3 = Color3.fromRGB(74, 222, 128)
            elseif currentFps >= 30 then
                FPSLabel.TextColor3 = Color3.fromRGB(250, 204, 21)
            else
                FPSLabel.TextColor3 = Color3.fromRGB(248, 113, 113)
            end

            fpsSamples = 0
            fpsElapsed = 0
        end
    end
end)

-- Window Controls
MinimizeBtn.MouseButton1Click:Connect(function()
    CloseAllPopupsExcept(nil)
    MainFrame.Visible = false
    RainbowShadow.Visible = false
    FloatingBtn.Visible = true
    FloatingShadow.Visible = true
end)

do
    local floatDragging, floatDragStart, floatStartPos, floatMoved
    FloatingBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            floatDragging = true
            floatMoved = false
            floatDragStart = input.Position
            floatStartPos = FloatingBtn.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if floatDragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - floatDragStart
            if delta.Magnitude > 5 then
                floatMoved = true
            end
            FloatingBtn.Position = UDim2.new(
                floatStartPos.X.Scale,
                floatStartPos.X.Offset + delta.X,
                floatStartPos.Y.Scale,
                floatStartPos.Y.Offset + delta.Y
            )
            if FloatingShadow then
                FloatingShadow.Position = UDim2.new(
                    FloatingBtn.Position.X.Scale,
                    FloatingBtn.Position.X.Offset - 4,
                    FloatingBtn.Position.Y.Scale,
                    FloatingBtn.Position.Y.Offset - 4
                )
            end
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            floatDragging = false
        end
    end)

    FloatingBtn.MouseButton1Click:Connect(function()
        if floatMoved then
            floatMoved = false
            return
        end
        MainFrame.Visible = true
        RainbowShadow.Visible = true
        FloatingBtn.Visible = false
        FloatingShadow.Visible = false
    end)
end

CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

do
    local dragging, dragStart, startPos
    TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            RainbowShadow.Position = MainFrame.Position
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- =========================================================================
-- MEKANIK TURKEY HUNT (AUTO START HUNT + AUTO CLAIM HUNT ITEM)
-- =========================================================================
task.spawn(function()
    pcall(function()
        local lastHuntStart = 0

        local function getThanksgivingFolder()
            local ge = gameEvents and gameEvents:FindFirstChild("Events")
            if ge and ge:FindFirstChild("ThanksgivingEvent") then
                return ge.ThanksgivingEvent
            end
            local rsGe = ReplicatedStorage:FindFirstChild("GameEvents")
            local rsEv = rsGe and rsGe:FindFirstChild("Events")
            return rsEv and rsEv:FindFirstChild("ThanksgivingEvent")
        end

        local function getHuntPartPos(obj)
            if not obj then return nil end
            if obj:IsA("BasePart") then
                return obj.Position
            elseif obj:IsA("Model") then
                if obj.PrimaryPart then
                    return obj.PrimaryPart.Position
                end
                local part = obj:FindFirstChildWhichIsA("BasePart", true)
                if part then
                    return part.Position
                end
            end
            return nil
        end

        local function findHuntTarget()
            for _, o in ipairs(workspace:GetDescendants()) do
                if o:IsA("ProximityPrompt") and o.Enabled then
                    local parent = o.Parent
                    local full = parent and string.lower(parent:GetFullName()) or ""
                    if parent and (parent.Name == "HuntRoot" or string.find(full, "hunt", 1, true) or string.find(full, "turkey", 1, true)) then
                        local pos = getHuntPartPos(parent)
                        if pos then
                            return pos, o
                        end
                    end
                end
            end
            for _, o in ipairs(workspace:GetDescendants()) do
                if o.Name == "HuntRoot" then
                    local pos = getHuntPartPos(o)
                    if pos then
                        return pos, o:FindFirstChildWhichIsA("ProximityPrompt", true)
                    end
                end
            end
            return nil, nil
        end

        local function moveNearHunt(pos)
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not root or not pos then return false end
            return pcall(function()
                root.CFrame = CFrame.new(pos + Vector3.new(0, 2.5, 2))
            end)
        end

        local function fireHuntPrompt(prompt)
            if not prompt or not prompt:IsA("ProximityPrompt") or not prompt.Enabled then
                return false
            end
            return pcall(function()
                if fireproximityprompt then
                    fireproximityprompt(prompt)
                else
                    prompt:InputHoldBegin()
                    task.wait(prompt.HoldDuration > 0 and prompt.HoldDuration or 0.05)
                    prompt:InputHoldEnd()
                end
            end)
        end

        local function triggerStartTurkeyHunt()
            local now = os.clock()
            if (now - lastHuntStart) < 4 then
                return false
            end
            lastHuntStart = now
            local folder = getThanksgivingFolder()
            local rf = folder and folder:FindFirstChild("StartTurkeyHunt")
            if rf and rf:IsA("RemoteFunction") then
                local ok = pcall(function()
                    rf:InvokeServer()
                end)
                return ok
            end
            return false
        end

        local function collectTurkeyHuntIds()
            local folder = getThanksgivingFolder()
            if not folder then return 0 end
            local getRf = folder:FindFirstChild("GetTurkeyHunt")
            local collectRf = folder:FindFirstChild("CollectHuntItem")
            if not (getRf and collectRf) then return 0 end

            local okG, data = pcall(function()
                return getRf:InvokeServer()
            end)
            if not okG or type(data) ~= "table" then
                return 0
            end

            local claimed = 0
            for _, entry in pairs(data) do
                if type(entry) == "table" and entry.Id then
                    pcall(function()
                        collectRf:InvokeServer(entry.Id)
                    end)
                    claimed += 1
                end
            end
            return claimed
        end

        while ScreenGui and ScreenGui.Parent and task.wait(0.6) do
            pcall(function()
                local cfg = getgenv().ZedHubConfig and getgenv().ZedHubConfig.TurkeyHunt
                if not cfg then return end

                local pos, prompt = findHuntTarget()

                if cfg.AutoStartHunt and not pos then
                    triggerStartTurkeyHunt()
                    task.wait(0.5)
                    pos, prompt = findHuntTarget()
                end

                if cfg.AutoClaimHuntItem then
                    if pos then
                        moveNearHunt(pos)
                        task.wait(0.15)
                        fireHuntPrompt(prompt)
                    end
                    collectTurkeyHuntIds()
                end
            end)
        end
    end)
end)

-- =========================================================================
-- MEKANIK AUTO BUY CHRISTMAST SEEDS & JINGLE BELLS (JEDA SEDANG)
-- =========================================================================
task.defer(function()
    local busy = false
    local cachedShopCF = nil
    local lastScanClock = 0

    local WAIT_AFTER_TP = 0.45
    local WAIT_PER_ITEM = 0.15
    local WAIT_BEFORE_RETURN = 0.35
    local LOOP_INTERVAL_ON = 1.2
    local LOOP_INTERVAL_OFF = 0.35

    local function getShopCF()
        if cachedShopCF and (os.clock() - lastScanClock) < 5 then
            return cachedShopCF
        end
        lastScanClock = os.clock()

        local ok, best = pcall(function()
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local found, dist0 = nil, math.huge
            for _, v in ipairs(workspace:GetDescendants()) do
                if v:IsA("BasePart") then
                    local n = v:GetFullName():lower()
                    if (n:find("snow", 1, true) or n:find("christma", 1, true) or n:find("jingle", 1, true) or n:find("seed", 1, true))
                        and (n:find("shop", 1, true) or n:find("seed", 1, true) or n:find("stand", 1, true)) then
                        local d = hrp and (v.Position - hrp.Position).Magnitude or 0
                        if d < dist0 then
                            dist0, found = d, v.CFrame
                        end
                    end
                end
            end
            return found
        end)

        if ok and best then
            cachedShopCF = best
        end
        return cachedShopCF
    end

    local function getSelectedLists()
        local cfg = getgenv().ZedHubConfig and getgenv().ZedHubConfig.ChristmasEventShop
        local seeds = (#ChristmasShopState.SelectedSeedItems > 0 and ChristmasShopState.SelectedSeedItems)
            or (cfg and #cfg.SelectedSeedItems > 0 and cfg.SelectedSeedItems)
            or (enabled["Christmast Seeds Shop"] or {})
        local bells = (#ChristmasShopState.SelectedBellItems > 0 and ChristmasShopState.SelectedBellItems)
            or (cfg and #cfg.SelectedBellItems > 0 and cfg.SelectedBellItems)
            or (enabled["Jingle Bells Shop"] or {})
        return seeds, bells
    end

    local function buySelectedOnce()
        if busy then return end
        local rem = ReplicatedStorage:FindFirstChild("GameEvents") and ReplicatedStorage.GameEvents:FindFirstChild("BuyEventShopStock", true)
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local cf = getShopCF()
        if not (rem and hrp and cf) then return end

        local seedList, bellList = getSelectedLists()
        if #seedList == 0 and #bellList == 0 then return end

        busy = true
        pcall(function()
            local old = hrp.CFrame
            hrp.CFrame = cf * CFrame.new(0, 0, 4)
            task.wait(WAIT_AFTER_TP)

            for _, itemName in ipairs(seedList) do
                if not IsAutoBuyChristmasEnabled() then break end
                local clean = tostring(itemName or ""):gsub("^%s*(.-)%s*$", "%1")
                if clean ~= "" then
                    for _, s in ipairs(seedShops) do
                        pcall(function() rem:FireServer(clean, s) end)
                        task.wait(WAIT_PER_ITEM)
                    end
                    LogBoughtItem(clean, "Christmast Seeds Shop")
                end
            end

            for _, itemName in ipairs(bellList) do
                if not IsAutoBuyChristmasEnabled() then break end
                local clean = tostring(itemName or ""):gsub("^%s*(.-)%s*$", "%1")
                if clean ~= "" then
                    for _, s in ipairs(bellShops) do
                        pcall(function() rem:FireServer(clean, s) end)
                        task.wait(WAIT_PER_ITEM)
                    end
                    LogBoughtItem(clean, "Jingle Bells Shop")
                end
            end

            task.wait(WAIT_BEFORE_RETURN)
            if hrp and hrp.Parent then
                hrp.CFrame = old
            end
        end)
        busy = false
    end

    while ScreenGui and ScreenGui.Parent do
        if IsAutoBuyChristmasEnabled() and not busy then
            pcall(buySelectedOnce)
            task.wait(LOOP_INTERVAL_ON)
        else
            task.wait(LOOP_INTERVAL_OFF)
        end
    end
end)

print("ZedHub Purple Dahlia Transparent UI + Chrismast Seed & Jingle Bells Shop + 3 Shop Fixed + CHRISTMAST GIFT & Naughty Or Nice Ready!")
