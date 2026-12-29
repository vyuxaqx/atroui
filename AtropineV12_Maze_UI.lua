-- ==========================================================================
-- ATROPINE V12 (Maze) - CZESC UI (interfejs)
-- Ladowana przez AtropineV12_Maze_Logic.lua (loadstring + readfile).
-- Zwraca na koncu tabele API dla czesci Logic oraz wspolny stan _S.
-- Zawiera: uslugi/stan wspolny (Store, uiState), motywy i kolory, czcionki,
-- zapis/odczyt configu, okno glowne, tlo, naglowek, TOP ISLAND, sidebar,
-- zakladki, strony, grupy, kontrolki (toggle, slider, gear panel, keybox,
-- dropdown), powiadomienia, palete kolorow i RGB picker, przycisk Unload,
-- pokazywanie/ukrywanie UI oraz wiersze keybindow w Config.
-- ==========================================================================

local _S = {}
--Note: dont use notes
local Store = {} -- dawne zmienne lokalne (limit Lua: 200)
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local ContextActionService = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local FontKit = {}
do
    -- Wbudowana czcionka Robloxa (bez pobierania): Roboto. Zapasowa: Builder Sans.
    -- Zeby zmienic font, podmien Enum.Font.Roboto (np. Enum.Font.Gotham, Enum.Font.Montserrat, Enum.Font.Nunito).
    local family = "rbxasset://fonts/families/BuilderSans.json"
    local okBase, base = pcall(Font.fromEnum, Enum.Font.Roboto)
    if okBase and base and base.Family then
        family = base.Family
    end
    FontKit.Regular = Font.new(family, Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    FontKit.Medium = Font.new(family, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
    FontKit.SemiBold = Font.new(family, Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
    FontKit.Bold = Font.new(family, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
    -- Lista fontow do wyboru w Settings > Theme (id bez spacji - zapisywane w configu).
    FontKit.options = {
        { id = "Roboto", name = "Roboto", enum = "Roboto" },
        { id = "BuilderSans", name = "Builder Sans", enum = "BuilderSans" },
        { id = "Gotham", name = "Gotham", enum = "Gotham" },
        { id = "Montserrat", name = "Montserrat", enum = "Montserrat" },
        { id = "Nunito", name = "Nunito", enum = "Nunito" },
        { id = "SourceSans", name = "Source Sans", enum = "SourceSans" },
        { id = "Ubuntu", name = "Ubuntu", enum = "Ubuntu" },
        { id = "Arimo", name = "Arimo", enum = "Arimo" },
        { id = "RobotoMono", name = "Roboto Mono", enum = "RobotoMono" },
    }
    function FontKit.familyOf(id)
        for _, opt in ipairs(FontKit.options) do
            if opt.id == id then
                local ok, fam = pcall(function()
                    return Font.fromEnum(Enum.Font[opt.enum]).Family
                end)
                if ok and fam then
                    return fam
                end
            end
        end
        return nil
    end
    function FontKit.set(id)
        local fam = FontKit.familyOf(id)
        if not fam then
            return false
        end
        FontKit.Regular = Font.new(fam, Enum.FontWeight.Regular, Enum.FontStyle.Normal)
        FontKit.Medium = Font.new(fam, Enum.FontWeight.Medium, Enum.FontStyle.Normal)
        FontKit.SemiBold = Font.new(fam, Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        FontKit.Bold = Font.new(fam, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
        return true
    end
        function FontKit.measure(text, size, face, bounds)
        local ok, result = pcall(function()
            local params = Instance.new("GetTextBoundsParams")
            params.Text = text
            params.Font = face
            params.Size = size
            params.Width = bounds.X
            return game:GetService("TextService"):GetTextBoundsAsync(params)
        end)
        if ok and result then
            return result
        end
        return game:GetService("TextService"):GetTextSize(
            text, size, Enum.Font.BuilderSansMedium, bounds
        )
    end
end
Store.RENDER_BIND_NAME = "DUELS_LockOnCamera"
_S.hotkeyEnabled = false
_S.lockActive = false
_S.lockedTarget = nil
_S.lockedHumanoid = nil
_S.selectedPlayer = nil
_S.autoClickEnabled = false
_S.targetVisibleNow = false
_S.showRank = false
_S.showWins = false
_S.notificationsEnabled = true
_S.inventoryEnabled = false
_S.scrapEnabled = false
Store.SCRAP_COLOR = Color3.fromRGB(255, 230, 80)
Store.SCRAP_NAMES = {
    ["clothpile"] = "Cloth",
    ["scrappile"] = "Metal",
    ["woodpile"] = "Wood",
}
_S.simonEnabled = true
Store.objectNamesEnabled = false
Store.OBJECT_NAMES_RADIUS = 100
Store.OBJECT_NAMES_MAX = 40
Store.OBJECT_NAMES_COLOR = Color3.fromRGB(170, 215, 255)
_S.minesEnabled = false
Store.MINE_ZONE_TRANSPARENCY = 0.8
_S.autoSplitSecondEnabled = false
Store.SPLIT_CLICK_LEAD = 0.005
Store.setSplitCommandTarget = nil
Store.clearSplitCommandTarget = nil
-- local refreshRoleHighlights  -- przeniesione do wspolnego stanu _S (ustawiane w czesci Logic)
-- local clearScrapHighlights  -- przeniesione do wspolnego stanu _S (ustawiane w czesci Logic)
local uiState = {
    themeName = "Graphite",
    titleGradientEnabled = true, nextDayAnimation = true,
    uiOpacity = 1,     beartrapHighlight = false,     bombTimerEnabled = true,     sidebarCollapsed = false,     highlightBlacklist = true,     uiSoundsEnabled = true,     blacklistColor = Color3.fromRGB(255, 220, 0),     fovVisibleColor = Color3.fromRGB(0, 255, 80),     fovHiddenColor = Color3.fromRGB(255, 0, 0),     fovIdleColor = Color3.fromRGB(255, 255, 255),     fovOutlineOpacity = 0.45,     fovFillOpacity = 0.04,     hlFillTransparency = 0.4,     hlOutlineTransparency = 0,     nameSize = 11,     nameMatchColor = true,     nameColor = Color3.fromRGB(255, 255, 255),     fovRadius = 177,     aimPart = "Upper",     aimShootDelay = 0,     uiKey = Enum.KeyCode.Backquote,
    unlockKey = Enum.KeyCode.R,
    aimKey = Enum.UserInputType.MouseButton2,     spawnKey = Enum.KeyCode.Z,                            emoteKey = Enum.KeyCode.LeftAlt,                                                   mouseBindFields = { aimKey = true, spawnKey = true, hlKey = true, emoteKey = true, pushKey = true },
            clearableKeys = { hlKey = true, recKey = true },
    recKey = Enum.KeyCode.E,
    pushKey = Enum.KeyCode.G,
}
uiState.uiKey = Enum.KeyCode.RightShift
uiState.DEFAULT_FOV = 177 -- domyslny promien kola FOV (start / preset / reset do domyslnych)
-- Globalny mnoznik rozmiaru UI. Zamiast skalowac cala zawartosc przez UIScale
-- (rozmyty tekst), rozmiary wierszy i czcionek sa liczone realnie przez uiState.sz().
uiState.scale = 0.95
function uiState.sz(n)
    return math.floor(n * (uiState.scale or 1) + 0.5)
end
-- Skalowanie UI wzgledem viewportu. Przy REF rozmiar = 1 (bez zmian).
uiState.REF_VIEWPORT = Vector2.new(1738.86804, 907.471741)
-- Zaokragla skale do krokow 0.05, zeby tekst nie dostawal "dziwnych" rozmiarow.
function uiState.snapScale(x)
    return math.floor(x * 20 + 0.5) / 20
end
function uiState.uiFactor()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize
    if not vp or vp.X < 2 or vp.Y < 2 then
        return 1
    end
    local ref = uiState.REF_VIEWPORT
    local raw = math.min(vp.X / ref.X, vp.Y / ref.Y)
    -- potega zamiast liniowego mieszania: pomniejszanie i powiekszanie dzialaja symetrycznie
    local factor = raw ^ 0.65
    -- blisko REF trzymamy dokladnie 1 (najostrzejszy tekst)
    if factor > 0.94 and factor < 1.08 then
        return 1
    end
    -- dolny limit 0.8: ponizej male napisy (10-11 px) robia sie nieczytelne
    return math.clamp(uiState.snapScale(factor), 0.8, 1.75)
end
-- wymiar ekranowy -> wymiar wewnatrz przeskalowanego panelu
function uiState.unscale(n)
    return n / (uiState.baseScale or 1)
end
uiState.scaledObjects = {}
function uiState.autoScale(object)
    local scale = Instance.new("UIScale")
    scale.Scale = uiState.uiFactor()
    scale.Parent = object
    table.insert(uiState.scaledObjects, scale)
end
function uiState.refreshAutoScale()
    local factor = uiState.uiFactor()
    for i = #uiState.scaledObjects, 1, -1 do
        local scale = uiState.scaledObjects[i]
        if scale.Parent and scale.Parent.Parent then
            scale.Scale = factor
        else
            table.remove(uiState.scaledObjects, i)
        end
    end
end
do
    local conn = nil
    local function hook()
        if conn then
            conn:Disconnect()
        end
        local cam = workspace.CurrentCamera
        if cam then
            conn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(uiState.refreshAutoScale)
        end
        uiState.refreshAutoScale()
    end
    hook()
    workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hook)
end
-- MOBILE: keybindy, ktore mozna dodac jako przyciski do panelu na telefonie.
Store.MOBILE_BIND_ACTIONS = {
    spawnKey = "Anti Ragdoll",
    aimKey = "Aim Lock",
    hlKey = "Highlights",
    emoteKey = "Free Emote Wheel",
    unlockKey = "Unlock Input",
    uiKey = "Toggle Menu",
}
Store.MOBILE_BIND_ORDER = {
    "spawnKey", "aimKey", "hlKey", "emoteKey", "unlockKey", "uiKey",
}
uiState.mobileBindActions = Store.MOBILE_BIND_ACTIONS
uiState.mobileBindOrder = Store.MOBILE_BIND_ORDER
uiState.mobileBinds = { "spawnKey", "aimKey", "hlKey", "emoteKey", "unlockKey" }
uiState.mobilePanelHidden = false
uiState.mobilePanelPos = nil
uiState.mobileBindsForce = false
uiState.mobileBindsParsed = nil
_S.roleEnabled = true
_S.highlightAllEnabled = false
Store.ALL_COLOR = Color3.fromRGB(235, 235, 255)
Store.FORCEFIELD_COLOR = Color3.fromRGB(60, 150, 255)
Store.SEEKER_COLOR = Color3.fromRGB(255, 150, 0)
Store.WEAPON_COLORS = {
    ["knife"] = Color3.fromRGB(255, 60, 60),       ["gun"] = Color3.fromRGB(255, 80, 200),        ["hotpotatobomb"] = Color3.fromRGB(170, 90, 255),
    ["molotov"] = Color3.fromRGB(255, 110, 30),    ["lockpick"] = Color3.fromRGB(200, 255, 60),
    ["baseballbat"] = Color3.fromRGB(255, 170, 60),    ["beartrap"] = Color3.fromRGB(190, 130, 80),    ["taser"] = Color3.fromRGB(60, 220, 255), }
Store.WEAPON_PRIORITY = { "pistol", "hotpotatobomb", "knife", "taser", "beartrap", "baseballbat", "molotov", "lockpick" }
local function hasForceField(character)
    return character ~= nil
        and character:FindFirstChild("ForceField", true) ~= nil
end
-- Ignorowanie graczy: zamiast progu HP (>200) sprawdzamy player.GameState.
-- Gracz, ktorego GameState ~= "InRound", jest ignorowany tak samo jak wczesniej gracze z >200 HP.
-- GameState moze byc atrybutem gracza albo wartoscia (ValueBase) w graczu - obslugujemy oba;
-- stan trzymamy w cache i aktualizujemy z sygnalow zmiany (bez czytania co klatke).
-- Gdy GameState nie da sie odczytac (brak), gracz NIE jest ignorowany.
local isIgnoredByGameState
do
local ROUND_STATE = "InRound"
local gameStateCache, gameStateConns = {}, {}
local function readGameState(targetPlayer)
    local ok, attribute = pcall(targetPlayer.GetAttribute, targetPlayer, "GameState")
    if ok and attribute ~= nil then
        return tostring(attribute)
    end
    local object = targetPlayer:FindFirstChild("GameState")
    if object and object:IsA("ValueBase") then
        return tostring(object.Value)
    end
    return nil
end
local function trackGameState(targetPlayer)
    if gameStateConns[targetPlayer] then
        return
    end
    local conns = {}
    gameStateConns[targetPlayer] = conns
    local function update()
        local state = readGameState(targetPlayer)
        if state == nil then
            state = false -- false = brak odczytu (nie ignoruj)
        end
        local old = gameStateCache[targetPlayer]
        gameStateCache[targetPlayer] = state
        if old ~= state and _S.refreshRoleHighlights then
            pcall(_S.refreshRoleHighlights)
        end
    end
    local function watchObject(object)
        if object.Name == "GameState" and object:IsA("ValueBase") then
            table.insert(conns, object.Changed:Connect(update))
            update()
        end
    end
    table.insert(conns, targetPlayer:GetAttributeChangedSignal("GameState"):Connect(update))
    local okProp, propSignal = pcall(function()
        return targetPlayer:GetPropertyChangedSignal("GameState")
    end)
    if okProp and propSignal then
        table.insert(conns, propSignal:Connect(update))
    end
    table.insert(conns, targetPlayer.ChildAdded:Connect(watchObject))
    for _, child in ipairs(targetPlayer:GetChildren()) do
        watchObject(child)
    end
    update()
end
Players.PlayerAdded:Connect(trackGameState)
Players.PlayerRemoving:Connect(function(leaving)
    local conns = gameStateConns[leaving]
    if conns then
        for _, connection in ipairs(conns) do
            connection:Disconnect()
        end
    end
    gameStateConns[leaving] = nil
    gameStateCache[leaving] = nil
end)
for _, existing in ipairs(Players:GetPlayers()) do
    trackGameState(existing)
end
isIgnoredByGameState = function(humanoid)
    if humanoid == nil then
        return false
    end
    local character = humanoid.Parent
    local owner = character and Players:GetPlayerFromCharacter(character)
    if not owner then
        return false -- nie-gracz (NPC) nie ma GameState
    end
    local state = gameStateCache[owner]
    if state == nil then
        trackGameState(owner)
        state = gameStateCache[owner]
    end
    return state ~= nil and state ~= false and state ~= ROUND_STATE
end
end
local blacklist = {}
_S.useBlacklist = true
uiState.teamMode = false
uiState.rootSizeOn = false
uiState.rootSize = 12 -- adjustable hitbox size, matching main.lua's default
uiState.rootShow = true -- Show Hitbox: when false the enlarged hitbox stays invisible
uiState.dangerOpts = { knife = true, gun = true, bomb = true, molotov = false, lockpick = false, baseballbat = false, beartrap = false, taser = false, seeker = true, yard = true }
uiState.dangerKeys = { "knife", "gun", "bomb", "molotov", "lockpick", "baseballbat", "beartrap", "taser", "seeker", "yard" }
uiState.fbOpts = { fog = true, shadows = true, effects = true, daytime = true, tint = true }
uiState.fbKeys = { "fog", "shadows", "effects", "daytime", "tint" }
uiState.fbLevel = 0.47 -- poziom jasnosci Full Bright (0.1 - 1)
uiState.shiftTap = false     -- Home > Automation > Shift Lock (tymczasowy keybind shiftlocka = lewy Shift); zawsze startuje wylaczony, nie jest zapisywany do configu
uiState.SETTINGS_FILE = "duels_settings.txt"
uiState.LEGACY_SETTINGS_FILE = "duels_debug_blacklist_v2.txt" -- stara nazwa pliku (migrowana raz przy starcie)
uiState.BG_DEFAULT_ID = "97956180825423"
uiState.BG_OLD_DEFAULT_ID = "109928337393160" -- poprzedni domyslny ("Old default")
uiState.BG_LEGACY_OLD_ID = "3899340550" -- starszy domyslny (migrowany do nowego)
uiState.BG_DEFAULT_IDS = { uiState.BG_DEFAULT_ID, uiState.BG_OLD_DEFAULT_ID, uiState.BG_LEGACY_OLD_ID }
uiState.BG_DEFAULT_VERSION = 2
uiState.yardColor = uiState.yardColor or Color3.fromRGB(0, 230, 140)
Store.COLOR_KEYS = { "knife", "gun", "bomb", "molotov", "lockpick", "baseballbat", "beartrap", "taser", "seeker", "yard", "forcefield", "scrap", "all", "blacklist", "fovvisible", "fovhidden", "fovidle" }
local function getColorForKey(key)
    if key == "knife" then
        return Store.WEAPON_COLORS["knife"]
    elseif key == "gun" then
        return Store.WEAPON_COLORS["gun"]
    elseif key == "bomb" then
        return Store.WEAPON_COLORS["hotpotatobomb"]
    elseif key == "molotov" then
        return Store.WEAPON_COLORS["molotov"]
    elseif key == "lockpick" then
        return Store.WEAPON_COLORS["lockpick"]
    elseif key == "baseballbat" then
        return Store.WEAPON_COLORS["baseballbat"]
    elseif key == "beartrap" then
        return Store.WEAPON_COLORS["beartrap"]
    elseif key == "taser" then
        return Store.WEAPON_COLORS["taser"]
    elseif key == "seeker" then
        return Store.SEEKER_COLOR
    elseif key == "yard" then
        return uiState.yardColor
    elseif key == "forcefield" then
        return Store.FORCEFIELD_COLOR
    elseif key == "scrap" then
        return Store.SCRAP_COLOR
    elseif key == "all" then
        return Store.ALL_COLOR
    elseif key == "blacklist" then
        return uiState.blacklistColor
    elseif key == "fovvisible" then
        return uiState.fovVisibleColor
    elseif key == "fovhidden" then
        return uiState.fovHiddenColor
    elseif key == "fovidle" then
        return uiState.fovIdleColor
    end
    return nil
end
local function setColorForKey(key, color)
    if key == "knife" then
        Store.WEAPON_COLORS["knife"] = color
    elseif key == "gun" then
        Store.WEAPON_COLORS["gun"] = color
    elseif key == "bomb" then
        Store.WEAPON_COLORS["hotpotatobomb"] = color
    elseif key == "molotov" then
        Store.WEAPON_COLORS["molotov"] = color
    elseif key == "lockpick" then
        Store.WEAPON_COLORS["lockpick"] = color
    elseif key == "baseballbat" then
        Store.WEAPON_COLORS["baseballbat"] = color
    elseif key == "beartrap" then
        Store.WEAPON_COLORS["beartrap"] = color
    elseif key == "taser" then
        Store.WEAPON_COLORS["taser"] = color
    elseif key == "seeker" then
        Store.SEEKER_COLOR = color
    elseif key == "yard" then
        uiState.yardColor = color
    elseif key == "forcefield" then
        Store.FORCEFIELD_COLOR = color
    elseif key == "scrap" then
        Store.SCRAP_COLOR = color
    elseif key == "all" then
        Store.ALL_COLOR = color
    elseif key == "blacklist" then
        uiState.blacklistColor = color
    elseif key == "fovvisible" then
        uiState.fovVisibleColor = color
        if uiState.applyFovColors then
            uiState.applyFovColors()
        end
    elseif key == "fovhidden" then
        uiState.fovHiddenColor = color
        if uiState.applyFovColors then
            uiState.applyFovColors()
        end
    elseif key == "fovidle" then
        uiState.fovIdleColor = color
        if uiState.applyFovColors then
            uiState.applyFovColors()
        end
    end
end
local function colorToString(color)
    return math.floor(color.R * 255 + 0.5)
        .. "," .. math.floor(color.G * 255 + 0.5)
        .. "," .. math.floor(color.B * 255 + 0.5)
end
local function stringToColor(text)
    local r, g, b = text:match("^(%d+)%s*,%s*(%d+)%s*,%s*(%d+)$")
    if r and g and b then
        return Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
    end
    return nil
end
function uiState.parseBind(value)
    local ok, keyCode = pcall(function()
        return Enum.KeyCode[value]
    end)
    if ok and keyCode then
        return keyCode
    end
    if value == "MouseButton2" or value == "MouseButton3" then
        return Enum.UserInputType[value]
    end
    return nil
end
function uiState.matchesBind(input, bind)
    return bind ~= nil
        and (input.KeyCode == bind or input.UserInputType == bind)
end
do
    local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local DEC = {}
    for i = 1, 64 do
        DEC[B64:byte(i)] = i - 1
    end
    function uiState.b64enc(data)
        local out, n = {}, 0
        for i = 1, #data, 3 do
            local a, b, c = data:byte(i, i + 2)
            local v = a * 65536 + (b or 0) * 256 + (c or 0)
            local i1, i2, i3, i4 = v // 262144 % 64, v // 4096 % 64, v // 64 % 64, v % 64
            n += 1
            out[n] = B64:sub(i1 + 1, i1 + 1) .. B64:sub(i2 + 1, i2 + 1)
                .. (b and B64:sub(i3 + 1, i3 + 1) or "=")
                .. (c and B64:sub(i4 + 1, i4 + 1) or "=")
        end
        return table.concat(out)
    end
    function uiState.b64dec(text)
        text = text:gsub("[^%w%+/=]", "")
        local out, n = {}, 0
        for i = 1, #text, 4 do
            local a, b, c, d = text:byte(i, i + 3)
            local v1, v2, v3, v4 = DEC[a], DEC[b], DEC[c], DEC[d]
            if not (v1 and v2) then
                break
            end
            local v = v1 * 262144 + v2 * 4096 + (v3 or 0) * 64 + (v4 or 0)
            local chunk = string.char(v // 65536 % 256)
            if v3 then
                chunk ..= string.char(v // 256 % 256)
            end
            if v4 then
                chunk ..= string.char(v % 256)
            end
            n += 1
            out[n] = chunk
        end
        return table.concat(out)
    end
    function uiState.clipSet(text)
        local fn = setclipboard or toclipboard or (syn and syn.write_clipboard)
            or (Clipboard and Clipboard.set)
        if type(fn) ~= "function" then
            return false
        end
        return (pcall(fn, text))
    end
    function uiState.clipGet()
        local fn = getclipboard or readclipboard or (syn and syn.get_clipboard)
            or (Clipboard and Clipboard.get)
        if type(fn) ~= "function" then
            return nil
        end
        local ok, text = pcall(fn)
        if ok and type(text) == "string" then
            return text
        end
        return nil
    end
    uiState.IMPORT_DIR = "Dice_Import"
    uiState.EXPORT_DIR = "Dice_Exports"
    function uiState.ensureDir(dir)
        if type(isfolder) == "function" and type(makefolder) == "function" then
            pcall(function()
                if not isfolder(dir) then
                    makefolder(dir)
                end
            end)
        end
    end
    -- .txt files from the import folder whose content starts with one of the prefixes
    function uiState.readImportFiles(prefixes)
        local found = {}
        if type(listfiles) ~= "function" or type(readfile) ~= "function"
            or type(isfolder) ~= "function"
        then
            return found
        end
        local okDir, dirExists = pcall(isfolder, uiState.IMPORT_DIR)
        if not (okDir and dirExists) then
            return found
        end
        local ok, files = pcall(listfiles, uiState.IMPORT_DIR)
        if not ok or type(files) ~= "table" then
            return found
        end
        for _, path in ipairs(files) do
            if tostring(path):lower():match("%.txt$") then
                local okRead, text = pcall(readfile, path)
                if okRead and type(text) == "string" then
                    text = text:match("^%s*(.-)%s*$")
                    for _, prefix in ipairs(prefixes) do
                        if text:sub(1, #prefix) == prefix then
                            found[#found + 1] = { text = text, path = path }
                            break
                        end
                    end
                end
            end
        end
        return found
    end
end
-- Wspolne helpery dla magazynow plikowych (nagrania Recordera, configi Config Managera).
-- Trzymane w uiState (nie jako lokalne na gorze pliku), zeby nie zwiekszac liczby
-- aktywnych rejestrow glownego chunk-a (limit 200 w Luau).
function uiState.cleanFileName(text)
    local t = tostring(text or "")
    t = t:gsub("[^%w _%-%.']", "")
    t = t:match("^%s*(.-)%s*$") or ""
    return t:sub(1, 40)
end
-- Klucz sortowania naturalnego: "Rec 2" przed "Rec 10".
function uiState.naturalSortKey(name)
    return (name:lower():gsub("%d+", function(digits)
        return string.rep("0", math.max(0, 8 - #digits)) .. digits
    end))
end
function uiState.fileExists(path)
    if type(isfile) ~= "function" then
        return false
    end
    local ok, exists = pcall(isfile, path)
    return ok and exists == true
end
-- Zwraca funkcje nazwa -> sciezka (dir/nazwa.ext).
function uiState.pathIn(dir, ext)
    return function(name)
        return dir .. "/" .. name .. ext
    end
end
function uiState.buildConfigText(withToggles)
    local lines = { "[color]" }
    for _, key in ipairs(Store.COLOR_KEYS) do
        local color = getColorForKey(key)
        if color then
            table.insert(lines, key .. "=" .. colorToString(color))
        end
    end
    table.insert(lines, "[ui]")
    table.insert(lines, "fov=" .. tostring(uiState.fovRadius))
    table.insert(lines, "fovoutline=" .. tostring(uiState.fovOutlineOpacity or 0.45))
    table.insert(lines, "fovfill=" .. tostring(uiState.fovFillOpacity or 0.04))
    table.insert(lines, "aimpart=" .. tostring(uiState.aimPart))
    table.insert(lines, "aimdelay=" .. tostring(uiState.aimShootDelay))
    table.insert(lines, "aimapproach=" .. tostring(uiState.aimApproach))
    table.insert(lines, "aimease=" .. tostring(uiState.aimEase))
    table.insert(lines, "aimfollow=" .. tostring(uiState.aimFollow))
    table.insert(lines, "aimdrunk=" .. (uiState.aimDrunk == true and "1" or "0"))
    table.insert(lines, "aimpredxz=" .. tostring(uiState.aimPredXZ))
    table.insert(lines, "aimpredy=" .. tostring(uiState.aimPredY))
    table.insert(lines, "fireredirect=" .. tostring(uiState.fireRedirect))
    table.insert(lines, "firepredxz=" .. tostring(uiState.firePredXZ))
    table.insert(lines, "firepredy=" .. tostring(uiState.firePredY))
    table.insert(lines, "firepreview=" .. tostring(uiState.firePreview))
    table.insert(lines, "aimline=" .. tostring(uiState.aimLine))
    table.insert(lines, "hlfill=" .. tostring(uiState.hlFillTransparency))
    table.insert(lines, "hloutline=" .. tostring(uiState.hlOutlineTransparency))
    table.insert(lines, "namesize=" .. tostring(uiState.nameSize))
    table.insert(lines, "namematch=" .. (uiState.nameMatchColor and "1" or "0"))
    table.insert(lines, "namecolor=" .. colorToString(uiState.nameColor))
    if uiState.themeName then
        table.insert(lines, "theme=" .. uiState.themeName)
    end
    table.insert(lines, "sidebar=" .. (uiState.sidebarCollapsed and "1" or "0"))
    table.insert(lines, "uiopacity=" .. tostring(uiState.uiOpacity or 1))
    table.insert(lines, "uisize=" .. tostring(uiState.uiSize or 1))
    if uiState.bgAssetId and tostring(uiState.bgAssetId):match("^%d+$") then
        table.insert(lines, "bgid=" .. tostring(uiState.bgAssetId))
    end
    table.insert(lines, "bgdefver=" .. tostring(uiState.bgDefaultVersion or uiState.BG_DEFAULT_VERSION or 2))
    if uiState.bgCustom and #uiState.bgCustom > 0 then
        table.insert(lines, "bgcustom=" .. table.concat(uiState.bgCustom, ","))
    end
    table.insert(lines, "bgenabled=" .. (uiState.bgEnabled ~= false and "1" or "0"))
    table.insert(lines, "bgbright=" .. tostring(uiState.bgDim or 0.8))
    table.insert(lines, "bgopacity=" .. tostring(1 - (uiState.bgTransparency or 0.15)))
    table.insert(lines, "beartraphl=" .. (uiState.beartrapHighlight and "1" or "0"))
    table.insert(lines, "bombtimer=" .. (uiState.bombTimerEnabled and "1" or "0"))
    table.insert(lines, "hlbl=" .. (uiState.highlightBlacklist and "1" or "0"))
    table.insert(lines, "hlbox=" .. (uiState.hlBox and "1" or "0"))
    table.insert(lines, "hlglow=" .. (uiState.hlGlow and "1" or "0"))
    table.insert(lines, "hlglowstr=" .. tostring(uiState.hlGlowStrength or 2))
    table.insert(lines, "mazeshortest=" .. (uiState.mazeShortestWay and "1" or "0"))
    do
        local hlShow = uiState.hlShow or uiState.hlShowSaved
        if hlShow then
            local keys = {}
            for key in pairs(hlShow) do
                keys[#keys + 1] = key
            end
            table.sort(keys)
            local parts = {}
            for _, key in ipairs(keys) do
                parts[#parts + 1] = key .. ":" .. (hlShow[key] and "1" or "0")
            end
            if #parts > 0 then
                table.insert(lines, "hlshow=" .. table.concat(parts, ","))
            end
        end
    end
    do
        local opts = uiState.simonOpts or uiState.simonOptsSaved
        if opts then
            local keys = {}
            for key in pairs(opts) do
                keys[#keys + 1] = key
            end
            table.sort(keys)
            local parts = {}
            for _, key in ipairs(keys) do
                parts[#parts + 1] = key .. ":" .. (opts[key] and "1" or "0")
            end
            if #parts > 0 then
                table.insert(lines, "simonopts=" .. table.concat(parts, ","))
            end
        end
    end
    table.insert(lines, "teammode=" .. (uiState.teamMode and "1" or "0"))
    table.insert(lines, "uisound=" .. (uiState.uiSoundsEnabled and "1" or "0"))
    table.insert(lines, "titlegradient=" .. (uiState.titleGradientEnabled and "1" or "0"))
    table.insert(lines, "nextdayanim=" .. (uiState.nextDayAnimation and "1" or "0"))
    table.insert(lines, "showisland=" .. (uiState.showIsland and "1" or "0"))
    table.insert(lines, "autoprompt=" .. (uiState.autoPrompt and "1" or "0"))
    table.insert(lines, "autopromptignorescrap=" .. (uiState.autoPromptIgnoreScrap and "1" or "0"))
    table.insert(lines, "autopromptignorecups=" .. (uiState.autoPromptIgnoreCups and "1" or "0"))
    table.insert(lines, "instantprompt=" .. (uiState.instantPrompt and "1" or "0"))
    table.insert(lines, "autofood=" .. (uiState.autoFood and "1" or "0"))
    table.insert(lines, "autofoodchoice=" .. (uiState.autoFoodChoice == "burger" and "burger" or "coffee"))
    table.insert(lines, "bettercoffe=" .. (uiState.betterCoffeOn and "1" or "0"))
    table.insert(lines, "bettercoffestamina=" .. tostring(uiState.betterCoffeAmount or 50))
    table.insert(lines, "emotewheel=" .. (uiState.emoteWheel and "1" or "0"))
    table.insert(lines, "ragdolltimeon2=" .. (uiState.ragdollTimeOn and "1" or "0"))
    table.insert(lines, "aircontrolon=" .. (uiState.airControlOn and "1" or "0"))
    table.insert(lines, "aircontrol=" .. tostring(uiState.airControl or 1))
    table.insert(lines, "yardslidereduce=" .. tostring(uiState.yardSlideReduce or 1))
    table.insert(lines, "yardslidechange=" .. (uiState.yardSlideChange ~= false and "1" or "0"))
    table.insert(lines, "keysesplines=" .. (uiState.keysEspShowLines ~= false and "1" or "0"))
    table.insert(lines, "keysespdistance=" .. (uiState.keysEspShowDistance ~= false and "1" or "0"))
    table.insert(lines, "betterladders=" .. (uiState.betterLaddersOn and "1" or "0"))
    table.insert(lines, "betterladdersbefore=" .. tostring(uiState.betterLaddersBeforeMs or 0))
    table.insert(lines, "betterladdersafter=" .. tostring(uiState.betterLaddersAfterMs or 0))
    table.insert(lines, "betterladdersspin=" .. tostring(uiState.betterLaddersSpinSpeed or 720))
    table.insert(lines, "betterladdersdetect=" .. (uiState.betterLaddersDetect ~= false and "1" or "0"))
    table.insert(lines, "betterladdersflickangle=" .. tostring(uiState.betterLaddersFlickAngle or 25))
    table.insert(lines, "rootsizeon=" .. (uiState.rootSizeOn and "1" or "0"))
    table.insert(lines, "rootsize=" .. tostring(uiState.rootSize or 12))
    table.insert(lines, "rootshow=" .. (uiState.rootShow ~= false and "1" or "0"))
    table.insert(lines, "povmousefaker=" .. (uiState.povMouseFaker ~= false and "1" or "0"))

    for _, key in ipairs(uiState.dangerKeys) do
        table.insert(lines, "dg_" .. key .. "=" .. (uiState.dangerOpts[key] and "1" or "0"))
    end
    for _, key in ipairs(uiState.fbKeys) do
        table.insert(lines, "fb_" .. key .. "=" .. (uiState.fbOpts[key] and "1" or "0"))
    end
    table.insert(lines, "fblevel=" .. tostring(uiState.fbLevel or 0.47))
    table.insert(lines, "pushcd=" .. (uiState.pushCd and "1" or "0"))
    table.insert(lines, "ragdolltime2=" .. tostring(uiState.ragdollTime or 0.5))
    table.insert(lines, "knockbackreduce=" .. tostring(uiState.knockbackReduce or 1))
    table.insert(lines, "autopit=" .. (uiState.autoPitOn and "1" or "0"))
    table.insert(lines, "autoantiraggdoll=" .. (uiState.autoAntiRagdollOn ~= false and "1" or "0"))
    do
        local lbShow = uiState.lbShow or uiState.lbShowSaved
        if lbShow then
            local keys = {}
            for key in pairs(lbShow) do
                keys[#keys + 1] = key
            end
            table.sort(keys)
            local parts = {}
            for _, key in ipairs(keys) do
                parts[#parts + 1] = key .. ":" .. (lbShow[key] and "1" or "0")
            end
            table.insert(lines, "lbshow=" .. table.concat(parts, ","))
        end
        local lbOn = uiState.lbEnabled
        if lbOn == nil then
            lbOn = uiState.lbEnabledSaved
        end
        if lbOn ~= nil then
            table.insert(lines, "lbenabled=" .. (lbOn and "1" or "0"))
        end
        if uiState.lbPriority then
            table.insert(lines, "lbpriority=" .. uiState.lbPriority)
        end
    end
    table.insert(lines, "uikey=" .. uiState.uiKey.Name)
    table.insert(lines, "unlockkey=" .. uiState.unlockKey.Name)
    table.insert(lines, "aimkey=" .. uiState.aimKey.Name)
    table.insert(lines, "spawnkey=" .. uiState.spawnKey.Name)
    table.insert(lines, "emotekey=" .. (uiState.emoteKey and uiState.emoteKey.Name or "LeftAlt"))
    table.insert(lines, "hlkey=" .. (uiState.hlKey and uiState.hlKey.Name or "none"))
    table.insert(lines, "reckey=" .. (uiState.recKey and uiState.recKey.Name or "none"))
    table.insert(lines, "pushkey=" .. (uiState.pushKey and uiState.pushKey.Name or "none"))
    table.insert(lines, "pushkeyon=" .. (uiState.pushHotkeyOn and "1" or "0"))
    if withToggles then
        table.insert(lines, "fisthook=" .. (uiState.fistHeadAlways and "1" or "0"))
        table.insert(lines, "fistpart=" .. (tostring(uiState.fistHookPart or "Head"):gsub("%s+", "_")))
        table.insert(lines, "fisthitrate=" .. tostring(uiState.fistHitRate or 100))
    end
    if uiState.panelX and uiState.panelY then
        table.insert(lines, "panel="
            .. math.floor(uiState.panelX + 0.5)
            .. "," .. math.floor(uiState.panelY + 0.5))
    end
    if withToggles and uiState.captureToggles then
        table.insert(lines, "[toggles]")
        local snapshot = uiState.captureToggles()
        local keys = {}
        for key in pairs(snapshot) do
            keys[#keys + 1] = key
        end
        table.sort(keys)
        for _, key in ipairs(keys) do
            table.insert(lines, key .. "=" .. (snapshot[key] and "1" or "0"))
        end
    end
    table.insert(lines, "[mobile]")
    table.insert(lines, "version=2")
    table.insert(lines, "visible=" .. (uiState.mobilePanelHidden and "0" or "1"))
    table.insert(lines, "force=" .. (uiState.mobileBindsForce and "1" or "0"))
    if uiState.mobilePanelPos then
        table.insert(lines, "pos="
            .. math.floor(uiState.mobilePanelPos.x + 0.5)
            .. "," .. math.floor(uiState.mobilePanelPos.y + 0.5))
    end
    for _, action in ipairs(uiState.mobileBinds or {}) do
        if Store.MOBILE_BIND_ACTIONS[action] then
            table.insert(lines, "bind=" .. action)
        end
    end
    table.insert(lines, "[names]")
    local names = {}
    for name in pairs(blacklist) do
        table.insert(names, name)
    end
    table.sort(names)
    for _, name in ipairs(names) do
        table.insert(lines, name)
    end
    return table.concat(lines, "\n")
end
local function saveSettings()
    if type(writefile) ~= "function" then
        return
    end
    pcall(writefile, uiState.SETTINGS_FILE, uiState.buildConfigText())
end
-- Parsuje tekst configu/save'a.
-- fromConfig = false: save uzytkownika (sekcja [names] jest zrodlem prawdy dla blacklisty).
-- fromConfig = true:  config z Config Managera; [names] podmienia blackliste tylko gdy sekcja istnieje,
--                     w przeciwnym razie aktualna blacklista zostaje nietknieta.
function uiState.parseConfigText(content, fromConfig)
    uiState.pendingToggles = nil
    uiState.mobileBindsParsed = nil
    local section = "names"
    local mobileVersion = nil
    local parsedNames, hasNamesSection = {}, false
    for line in content:gmatch("[^\r\n]+") do
        local trimmed = line:match("^%s*(.-)%s*$")
        if trimmed == "[color]" then
            section = "color"
        elseif trimmed == "[ui]" then
            section = "ui"
        elseif trimmed == "[names]" then
            section = "names"
            hasNamesSection = true
        elseif trimmed == "[mobile]" then
            section = "mobile"
        elseif trimmed == "[toggles]" then
            section = "toggles"
        elseif trimmed ~= "" then
            if section == "color" then
                local key, colorText = trimmed:match("^([%w_]+)=(.+)$")
                local color = colorText and stringToColor(colorText)
                if color and getColorForKey(key) then
                    setColorForKey(key, color)
                end
            elseif section == "ui" then
                local key, value = trimmed:match("^([%w_]+)=(.+)$")
                if key == "fov" then
                    local fov = tonumber(value)
                    if fov then
                        uiState.fovRadius = math.clamp(
                            math.floor(fov + 0.5), 20, 400
                        )
                        if uiState.applyFovSize then
                            uiState.applyFovSize()
                        end
                    end
                elseif key == "fovoutline" then
                    local v = tonumber(value)
                    if v then
                        uiState.fovOutlineOpacity = math.clamp(v, 0, 1)
                        if uiState.applyFovColors then
                            uiState.applyFovColors()
                        end
                    end
                elseif key == "fovfill" then
                    local v = tonumber(value)
                    if v then
                        uiState.fovFillOpacity = math.clamp(v, 0, 1)
                        if uiState.applyFovColors then
                            uiState.applyFovColors()
                        end
                    end
                elseif key == "aimpart" then
                    if value == "Head" or value == "Upper" or value == "Torso" or value == "Legs" then
                        uiState.aimPart = value
                    end
                elseif key == "aimdelay" then
                    local delay = tonumber(value)
                    if delay then
                        uiState.aimShootDelay = math.clamp(math.floor(delay + 0.5), 0, 500)
                    end
                elseif key == "aimapproach" then
                    local v = tonumber(value)
                    if v then
                        uiState.aimApproach = math.clamp(v, 0, 5)
                    end
                elseif key == "aimfollow" then
                    local v = tonumber(value)
                    if v then
                        uiState.aimFollow = math.clamp(v, 0, 30)
                    end
                elseif key == "aimdrunk" then
                    uiState.aimDrunk = value == "1" or value == "true"
                elseif key == "aimpredxz" or key == "aimpred" then
                    local v = tonumber(value)
                    if v then
                        uiState.aimPredXZ = math.clamp(v, 0, 3)
                        if key == "aimpred" then
                            uiState.aimPredY = uiState.aimPredXZ -- stary config: jedna wartosc dla obu osi
                        end
                    end
                elseif key == "aimpredy" then
                    local v = tonumber(value)
                    if v then
                        uiState.aimPredY = math.clamp(v, 0, 3)
                    end
                elseif key == "fireredirect" then
                    if value == "On" or value == "Off" then
                        uiState.fireRedirect = value
                    end
                elseif key == "firepredxz" then
                    local v = tonumber(value)
                    if v then
                        uiState.firePredXZ = math.clamp(v, 0, 3)
                    end
                elseif key == "firepredy" then
                    local v = tonumber(value)
                    if v then
                        uiState.firePredY = math.clamp(v, 0, 3)
                    end
                elseif key == "firepreview" then
                    if value == "On" or value == "Off" then
                        uiState.firePreview = value
                    end
                elseif key == "aimline" then
                    if value == "On" or value == "Off" then
                        uiState.aimLine = value
                    end
                elseif key == "aimease" then
                    if value == "Linear" or value == "Sine" or value == "Quad" or value == "Cubic" or value == "Quint" then
                        uiState.aimEase = value
                    end
                elseif key == "hlfill" then
                    local v = tonumber(value)
                    if v then
                        uiState.hlFillTransparency = math.clamp(v, 0, 1)
                    end
                elseif key == "hloutline" then
                    local v = tonumber(value)
                    if v then
                        uiState.hlOutlineTransparency = math.clamp(v, 0, 1)
                    end
                elseif key == "namesize" then
                    local v = tonumber(value)
                    if v then
                        uiState.nameSize = math.clamp(math.floor(v + 0.5), 8, 20)
                    end
                elseif key == "namematch" then
                    uiState.nameMatchColor = value ~= "0"
                elseif key == "namecolor" then
                    local c = stringToColor(value)
                    if c then
                        uiState.nameColor = c
                    end
                elseif key == "theme" then
                                        uiState.themeName = value
                elseif key == "sidebar" then
                    uiState.sidebarCollapsed = value == "1"
                elseif key == "uiopacity" then
                    local v = tonumber(value)
                    if v then
                        uiState.uiOpacity = math.clamp(v, 0.2, 1)
                    end
                elseif key == "uisize" then
                    local v = tonumber(value)
                    if v then
                        uiState.uiSize = math.clamp(v, 0.7, 1.2)
                        if uiState.updateBaseScale then
                            uiState.updateBaseScale()
                        end
                    end
                elseif key == "bgid" then
                    local id = tostring(value):match("^%s*(%d+)%s*$")
                    if id then
                        uiState.bgAssetId = id
                    end
                elseif key == "bgdefver" then
                    local v = tonumber(value)
                    if v then
                        uiState.bgDefaultVersion = v
                    end
                elseif key == "bgenabled" then
                    uiState.bgEnabled = value ~= "0"
                elseif key == "bgbright" then
                    local v = tonumber(value)
                    if v then
                        uiState.bgDim = math.clamp(v, 0.1, 1)
                    end
                elseif key == "bgopacity" then
                    local v = tonumber(value)
                    if v then
                        uiState.bgTransparency = 1 - math.clamp(v, 0.1, 1)
                    end
                elseif key == "bgcustom" then
                    local list, seen = {}, {}
                    local defNew = uiState.BG_DEFAULT_ID or "97956180825423"
                    local defOld = uiState.BG_OLD_DEFAULT_ID or "109928337393160"
                    for id in tostring(value):gmatch("%d+") do
                        if id ~= defNew and id ~= defOld and not seen[id] and #list < 12 then
                            seen[id] = true
                            list[#list + 1] = id
                        end
                    end
                    uiState.bgCustom = list
                elseif key == "beartraphl" then
                    uiState.beartrapHighlight = value == "1"
                elseif key == "bombtimer" then
                    uiState.bombTimerEnabled = value == "1"
                elseif key == "hlbl" then
                    uiState.highlightBlacklist = value ~= "0"
                elseif key == "hlbox" then
                    uiState.hlBox = value == "1"
                elseif key == "hlglow" then
                    uiState.hlGlow = value == "1"
                elseif key == "hlglowstr" then
                    local v = tonumber(value)
                    if v then
                        uiState.hlGlowStrength = math.clamp(v, 0.5, 5)
                    end
                elseif key == "mazeshortest" then
                    uiState.mazeShortestWay = value == "1"
                elseif key == "hlshow" then
                    uiState.hlShowSaved = uiState.hlShowSaved or {}
                    for name, flag in value:gmatch("(%w+):([01])") do
                        uiState.hlShowSaved[name] = flag == "1"
                    end
                elseif key == "simonopts" then
                    uiState.simonOptsSaved = uiState.simonOptsSaved or {}
                    for name, flag in value:gmatch("(%w+):([01])") do
                        uiState.simonOptsSaved[name] = flag == "1"
                    end
                elseif key == "teammode" then
                    uiState.teamMode = value == "1"
                elseif key == "uisound" then
                    uiState.uiSoundsEnabled = value ~= "0"
                elseif key == "titlegradient" then
                    uiState.titleGradientEnabled = value ~= "0"
                elseif key == "nextdayanim" then
                    uiState.nextDayAnimation = value ~= "0"
                elseif key == "showisland" then
                    uiState.showIsland = value ~= "0"
                elseif key == "autoprompt" then
                    uiState.autoPrompt = value == "1"
                elseif key == "autopromptignorescrap" then
                    uiState.autoPromptIgnoreScrap = value == "1"
                elseif key == "autopromptignorecups" then
                    uiState.autoPromptIgnoreCups = value == "1"
                elseif key == "instantprompt" then
                    uiState.instantPrompt = value == "1"
                elseif key == "autofood" then
                    uiState.autoFood = value == "1"
                elseif key == "autofoodchoice" then
                    uiState.autoFoodChoice = value == "burger" and "burger" or "coffee"
                elseif key == "bettercoffe" then
                    uiState.betterCoffeOn = value == "1"
                elseif key == "bettercoffestamina" then
                    local num = tonumber(value)
                    if num then
                        uiState.betterCoffeAmount = math.clamp(num, 0, 100)
                    end
                elseif key == "emotewheel" then
                    uiState.emoteWheel = value == "1"
                elseif key == "emotekey" then
                    local bind = uiState.parseBind(value)
                    if bind then
                        uiState.emoteKey = bind
                    end
                elseif key == "reckey" then
                    uiState.recKey = uiState.parseBind(value)
                elseif key == "mobileforce" then
                    uiState.mobileBindsForce = value == "1"
                elseif key == "ragdolltimeon2" then
                    uiState.ragdollTimeOn = value == "1"
                elseif key == "aircontrolon" then
                    uiState.airControlOn = value == "1"
                elseif key == "betterladders" then
                    uiState.betterLaddersOn = value == "1"
                elseif key == "betterladdersbefore" then
                    local num = tonumber(value)
                    if num then
                        uiState.betterLaddersBeforeMs = math.clamp(num, 0, 500)
                    end
                elseif key == "betterladdersafter" then
                    local num = tonumber(value)
                    if num then
                        uiState.betterLaddersAfterMs = math.clamp(num, 0, 500)
                    end
                elseif key == "betterladdersspin" then
                    local num = tonumber(value)
                    if num then
                        uiState.betterLaddersSpinSpeed = math.clamp(num, 0, 2880)
                    end
                elseif key == "betterladdersdetect" then
                    uiState.betterLaddersDetect = value == "1"
                elseif key == "betterladdersflickangle" then
                    local num = tonumber(value)
                    if num then
                        uiState.betterLaddersFlickAngle = math.clamp(num, 10, 180)
                    end
                elseif key == "aircontrol" then
                    local num = tonumber(value)
                    if num then
                        uiState.airControl = math.clamp(num, 0, 1)
                    end
                elseif key == "yardslidereduce" then
                    local num = tonumber(value)
                    if num then
                        uiState.yardSlideReduce = math.clamp(num, 0, 1)
                    end
                elseif key == "yardslidechange" then
                    uiState.yardSlideChange = value ~= "0"
                elseif key == "keysesplines" then
                    uiState.keysEspShowLines = value == "1"
                elseif key == "keysespdistance" then
                    uiState.keysEspShowDistance = value == "1"
                elseif key == "rootsizeon" then
                    uiState.rootSizeOn = value == "1"

                elseif key and key:sub(1, 3) == "dg_" and uiState.dangerOpts[key:sub(4)] ~= nil then
                    uiState.dangerOpts[key:sub(4)] = value == "1"
                elseif key and key:sub(1, 3) == "fb_" and uiState.fbOpts[key:sub(4)] ~= nil then
                    uiState.fbOpts[key:sub(4)] = value == "1"
                elseif key == "fblevel" then
                    uiState.fbLevel = math.clamp(tonumber(value) or 0.47, 0.1, 1)
                elseif key == "rootshow" then
                    uiState.rootShow = value ~= "0"
                elseif key == "povmousefaker" then
                    uiState.povMouseFaker = value ~= "0"
                elseif key == "rootsize" then
                    local num = tonumber(value)
                    if num then
                        uiState.rootSize = math.clamp(num, 4, 30)
                    end
                elseif key == "pushcd" then
                    uiState.pushCd = value == "1"
                elseif key == "knockbackreduce" then
                    local num = tonumber(value)
                    if num then
                        uiState.knockbackReduce = math.clamp(num, 0, 1)
                    end
                elseif key == "autopit" then
                    uiState.autoPitOn = value == "1"
                elseif key == "autoantiraggdoll" then
                    uiState.autoAntiRagdollOn = value == "1"
                elseif key == "ragdolltime2" then
                    local num = tonumber(value)
                    if num then
                        uiState.ragdollTime = math.clamp(num, 0, 3)
                    end
                elseif key == "lbshow" then
                    uiState.lbShowSaved = uiState.lbShowSaved or {}
                    for name, flag in value:gmatch("(%w+):([01])") do
                        uiState.lbShowSaved[name] = flag == "1"
                    end
                elseif key == "lbenabled" then
                    uiState.lbEnabledSaved = value == "1"
                elseif key == "lbpriority" then
                    if value == "rp" or value == "wins" or value == "cell"
                        or value == "level" or value == "cash" or value == "inventory"
                    then
                        uiState.lbPriority = value
                    end
                elseif key == "panel" then
                    local x, y = value:match("^(-?%d+),(-?%d+)$")
                    if x then
                        uiState.panelX = tonumber(x)
                        uiState.panelY = tonumber(y)
                    end
                elseif key == "hlkey" then
                    uiState.hlKey = uiState.parseBind(value)
                elseif key == "pushkey" then
                    uiState.pushKey = uiState.parseBind(value)
                elseif key == "pushkeyon" then
                    uiState.pushHotkeyOn = value == "1"
                elseif key == "fisthook" and fromConfig then
                    uiState.fistHeadAlways = value == "1"
                elseif key == "fistpart" and fromConfig then
                    uiState.fistHookPart = (value:gsub("_", " "))
                elseif key == "fisthitrate" and fromConfig then
                    local num = tonumber(value)
                    if num then
                        uiState.fistHitRate = math.clamp(num, 0, 100)
                    end
                                elseif key == "uikey"
                    or key == "unlockkey"
                    or key == "aimkey"
                    or key == "spawnkey"
                then
                    local bind = uiState.parseBind(value)
                    local allowMouse = key == "aimkey"
                        or key == "spawnkey"
                    if bind and (allowMouse or bind.EnumType == Enum.KeyCode) then
                        if key == "uikey" then
                            uiState.uiKey = bind
                        elseif key == "unlockkey" then
                            uiState.unlockKey = bind
                        elseif key == "aimkey" then
                            uiState.aimKey = bind
                        else
                            uiState.spawnKey = bind
                        end
                    end
                end
            elseif section == "toggles" then
                local key, value = trimmed:match("^([%w_]+)=(.+)$")
                if key then
                    uiState.pendingToggles = uiState.pendingToggles or {}
                    uiState.pendingToggles[key] = value == "1"
                end
            elseif section == "mobile" then
                if not uiState.mobileBindsParsed then
                    uiState.mobileBindsParsed = true
                    uiState.mobileBinds = {}
                end
                local key, value = trimmed:match("^([%w_]+)=(.+)$")
                if key == "bind" and Store.MOBILE_BIND_ACTIONS[value] then
                    if not table.find(uiState.mobileBinds, value) then
                        table.insert(uiState.mobileBinds, value)
                    end
                elseif key == "version" then
                    mobileVersion = tonumber(value) or 0
                elseif key == "visible" then
                    uiState.mobilePanelHidden = value == "0"
                elseif key == "force" then
                    uiState.mobileBindsForce = value == "1"
                elseif key == "pos" then
                    local x, y = value:match("^(-?%d+),(-?%d+)$")
                    if x then
                        uiState.mobilePanelPos = { x = tonumber(x), y = tonumber(y) }
                    end
                end
            else
                parsedNames[trimmed:lower()] = true
            end
        end
    end
    if (not fromConfig) or hasNamesSection then
        table.clear(blacklist)
        for name in pairs(parsedNames) do
            blacklist[name] = true
        end
    end
    if uiState.mobileBindsParsed and (mobileVersion or 0) < 2 then
        uiState.mobileBinds = uiState.mobileBinds or {}
        if #uiState.mobileBinds > 0
            and not table.find(uiState.mobileBinds, "emoteKey")
        then
            local pos = math.min(4, #uiState.mobileBinds + 1)
            table.insert(uiState.mobileBinds, pos, "emoteKey")
        end
    end
end
function uiState.readSettingsFile(path)
    if type(readfile) ~= "function" or type(isfile) ~= "function" then
        return nil
    end
    local okExists, exists = pcall(isfile, path)
    if not (okExists and exists) then
        return nil
    end
    local okRead, content = pcall(readfile, path)
    if not okRead or type(content) ~= "string" then
        return nil
    end
    return content
end
function uiState.loadSettings()
    table.clear(blacklist)
    local content = uiState.readSettingsFile(uiState.SETTINGS_FILE)
    if not content then
        -- migracja ze starej nazwy pliku (duels_debug_blacklist_v2.txt)
        content = uiState.readSettingsFile(uiState.LEGACY_SETTINGS_FILE)
        if content then
            if type(writefile) == "function" then
                pcall(writefile, uiState.SETTINGS_FILE, content)
            end
            if type(delfile) == "function" then
                pcall(delfile, uiState.LEGACY_SETTINGS_FILE)
            end
        end
    end
    if content then
        uiState.parseConfigText(content, false)
    end
    -- Migracja starego domyslnego wyprzedzenia silent aim (0.75/0.6).
    -- Gra sama kompensuje ping; dodatkowy lead powodowal chybienie przy wysokim pingu.
    if uiState.firePredXZ == 0.75 and uiState.firePredY == 0.6 then
        uiState.firePredXZ = 0
        uiState.firePredY = 0
    end
    -- Jednorazowa migracja: stary domyslny obraz tla -> nowy domyslny decal.
    if (uiState.bgDefaultVersion or 0) < (uiState.BG_DEFAULT_VERSION or 2) then
        if uiState.bgAssetId == uiState.BG_OLD_DEFAULT_ID
            or uiState.bgAssetId == uiState.BG_LEGACY_OLD_ID
        then
            uiState.bgAssetId = uiState.BG_DEFAULT_ID
        end
        uiState.bgDefaultVersion = uiState.BG_DEFAULT_VERSION or 2
    end
end
uiState.loadSettings()
function uiState.isTeammate(targetPlayer)
    if not uiState.teamMode or not targetPlayer or targetPlayer == player then
        return false
    end
    -- Tak samo jak TeamHUD.isMate: WarTeam -> SquadId -> DuoPartnerId
    local warTeam = player:GetAttribute("WarTeam")
    if warTeam ~= nil then
        return targetPlayer:GetAttribute("WarTeam") == warTeam
    end
    local squadId = player:GetAttribute("SquadId")
    if squadId ~= nil then
        return targetPlayer:GetAttribute("SquadId") == squadId
    end
    local duoPartnerId = player:GetAttribute("DuoPartnerId")
    if duoPartnerId ~= nil then
        return targetPlayer.UserId == duoPartnerId
    end
    return false
end
local function isBlacklisted(targetPlayer, ignoreUseToggle)
    if not targetPlayer then
        return false
    end
    if not ignoreUseToggle and uiState.isTeammate(targetPlayer) then
        return true
    end
    if not _S.useBlacklist and not ignoreUseToggle then
        return false
    end
    return blacklist[targetPlayer.Name:lower()] == true
        or blacklist[(targetPlayer.DisplayName or targetPlayer.Name):lower()] == true
end
Store.SEEKER_OBJECT_NAMES = {                        ["seekerhiglight"] = true,
    ["seekerhighlight"] = true,
}
Store.IGNORED_TOOLS = {
    ["fists"] = true,
    ["push"] = true,
}
Store.UI_DISPLAY_ORDER = 999999999
Store.LOCK_LEFT_OFFSET = 1.75
Store.LOCK_DOWN_OFFSET = 0.5

local gui = Instance.new("ScreenGui")
gui.Name = "LockOnDebugUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = Store.UI_DISPLAY_ORDER
gui.IgnoreGuiInset = true
local uiContainer = nil
if type(gethui) == "function" then
    local ok, container = pcall(gethui)
    if ok and container then
        uiContainer = container
    end
end
if not uiContainer then
    local ok, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok and coreGui then
        uiContainer = coreGui
    end
end
Store.parentedToContainer = false
if uiContainer then
    local ok = pcall(function()
        gui.Parent = uiContainer
    end)
    Store.parentedToContainer = ok and gui.Parent == uiContainer
end
if not Store.parentedToContainer then
    gui.Parent = playerGui
end
pcall(function()
    gui:SetAttribute("Author", "dice")
    gui:SetAttribute("Credit", "made by dice")
    local credit = Instance.new("TextLabel")
    credit.Name = "MadeByDice"
    credit.Text = "made by dice"
    credit.Visible = false
    credit.Active = false
    credit.BackgroundTransparency = 1
    credit.TextTransparency = 1
    credit.Size = UDim2.fromOffset(1, 1)
    credit:SetAttribute("NoTheme", true)
    credit:SetAttribute("NoSound", true)
    credit.Parent = gui
end)
uiState.fovStyles = {
    idle = { uiState.fovIdleColor, 1 - math.clamp(uiState.fovOutlineOpacity or 0.45, 0, 1), 1 - math.clamp(uiState.fovFillOpacity or 0.04, 0, 1) },
    visible = { uiState.fovVisibleColor, 1 - math.clamp(uiState.fovOutlineOpacity or 0.45, 0, 1), 1 - math.clamp(uiState.fovFillOpacity or 0.04, 0, 1) },
    hidden = { uiState.fovHiddenColor, 1 - math.clamp(uiState.fovOutlineOpacity or 0.45, 0, 1), 1 - math.clamp(uiState.fovFillOpacity or 0.04, 0, 1) },
}
uiState.fovShown = false
uiState.fovUseDrawing = false
uiState.fovDrawFill = nil
uiState.fovDrawOutline = nil
-- Kolo FOV rysowane przez executor (Drawing API): wypelnienie + obwodka.
;(function()
    local okDraw, drawingLib = pcall(function()
        return Drawing
    end)
    if not (okDraw and drawingLib) then
        return
    end
    local okFill, fillCircle = pcall(function()
        local c = drawingLib.new("Circle")
        c.Filled = true
        c.Thickness = 1
        c.Transparency = 1
        c.Visible = false
        return c
    end)
    local okLine, outlineCircle = pcall(function()
        local c = drawingLib.new("Circle")
        c.Filled = false
        c.Thickness = 2
        c.Transparency = 1
        c.Visible = false
        return c
    end)
    if okFill and okLine and fillCircle and outlineCircle then
        uiState.fovUseDrawing = true
        uiState.fovDrawFill = fillCircle
        uiState.fovDrawOutline = outlineCircle
    else
        if fillCircle then
            pcall(function() fillCircle:Remove() end)
        end
        if outlineCircle then
            pcall(function() outlineCircle:Remove() end)
        end
    end
end)()
-- Fallback (tylko gdy executor nie ma Drawing): kolo FOV jako Frame w ScreenGui.
uiState.fovCircle = nil
uiState.fovStroke = nil
if not uiState.fovUseDrawing then
    uiState.fovCircle = Instance.new("Frame")
    uiState.fovCircle.Name = "AimFov"
    uiState.fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
    uiState.fovCircle.Position = UDim2.fromScale(0.5, 0.5)
    uiState.fovCircle.Size = UDim2.fromOffset(uiState.fovRadius * 2, uiState.fovRadius * 2)
    uiState.fovCircle.BackgroundColor3 = uiState.fovStyles.idle[1]
    uiState.fovCircle.BackgroundTransparency = uiState.fovStyles.idle[3]
    uiState.fovCircle.BorderSizePixel = 0
    uiState.fovCircle.Visible = false
    uiState.fovCircle.Active = false
    uiState.fovCircle.Selectable = false
    uiState.fovCircle.ZIndex = 1
    uiState.fovCircle.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = uiState.fovCircle
    uiState.fovStroke = Instance.new("UIStroke")
    uiState.fovStroke.Thickness = 2
    uiState.fovStroke.Color = uiState.fovStyles.idle[1]
    uiState.fovStroke.Transparency = uiState.fovStyles.idle[2]
    uiState.fovStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    uiState.fovStroke.Parent = uiState.fovCircle
end
-- Ostatni stan narysowanego kola FOV (uiState.fovDrawCache). Kolejne wywolania (np. co klatke
-- z fovStepInner) tylko porownuja wartosci zamiast pisac do Drawing/Frame, jesli nic sie nie zmienilo.
function uiState.updateFovDraw()
    if not uiState.fovStyles then
        return
    end
    local style = uiState.fovStyles[uiState.fovStateName or "idle"] or uiState.fovStyles.idle
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
    local cx, cy = viewport.X / 2, viewport.Y / 2
    local shown = uiState.fovShown and true or false
    local radius = uiState.fovRadius
    local fillT = 1 - (style[3] or 0.96)
    local lineT = 1 - (style[2] or 0.55)
    local color = style[1]
    local cache = uiState.fovDrawCache
    if cache and cache.shown == shown and cache.radius == radius
        and cache.fillT == fillT and cache.lineT == lineT
        and cache.color == color and cache.cx == cx and cache.cy == cy
    then
        return
    end
    uiState.fovDrawCache = {
        shown = shown, radius = radius, fillT = fillT, lineT = lineT,
        color = color, cx = cx, cy = cy,
    }
    if uiState.fovDrawFill and uiState.fovDrawOutline then
        local center = Vector2.new(cx, cy)
        local fill, line = uiState.fovDrawFill, uiState.fovDrawOutline
        fill.Position = center
        fill.Radius = radius
        fill.Color = color
        fill.Transparency = fillT
        fill.Visible = shown and fillT > 0
        line.Position = center
        line.Radius = radius
        line.Color = color
        line.Transparency = lineT
        line.Visible = shown and lineT > 0
    elseif uiState.fovCircle and uiState.fovStroke then
        local diameter = radius * 2
        uiState.fovCircle.Visible = shown
        uiState.fovCircle.Size = UDim2.fromOffset(diameter, diameter)
        uiState.fovCircle.BackgroundColor3 = color
        uiState.fovCircle.BackgroundTransparency = style[3]
        uiState.fovStroke.Color = color
        uiState.fovStroke.Transparency = style[2]
    end
end
function uiState.applyFovSize()
    uiState.updateFovDraw()
end
-- Gdy lock-on faktycznie celuje kamera w cel (takze czerwone kolko + aim behind walls / wybrany gracz)
-- reczna rotacja kamery jest zablokowana. Zdejmuje sie sama, gdy lock-on przestaje celowac.
uiState.camBlockActive = false
function uiState.setCameraInputBlock(on)
    on = on and true or false
    if on == uiState.camBlockActive then
        return
    end
    uiState.camBlockActive = on
    if on then
        -- glowna blokada: czulosc myszy = 0 (dziala niezaleznie od tego, jak skrypt kamery czyta mysz)
        pcall(function()
            uiState.camSavedSens = UserInputService.MouseDeltaSensitivity
            UserInputService.MouseDeltaSensitivity = 0
        end)
        pcall(function()
            ContextActionService:BindActionAtPriority(
                "DUELS_LockOnCamBlock",
                function()
                    return Enum.ContextActionResult.Sink
                end,
                false,
                Enum.ContextActionPriority.High.Value + 200,
                Enum.UserInputType.MouseMovement,
                Enum.KeyCode.Thumbstick2
            )
        end)
    else
        pcall(function()
            if uiState.camSavedSens ~= nil then
                UserInputService.MouseDeltaSensitivity = uiState.camSavedSens
                uiState.camSavedSens = nil
            end
        end)
        pcall(function()
            ContextActionService:UnbindAction("DUELS_LockOnCamBlock")
        end)
    end
end
function uiState.setFovState(name)
    if uiState.fovStateName == name then
        return
    end
    uiState.fovStateName = name
    uiState.updateFovDraw()
end
-- Kolor kola FOV z ustawien (Visible / Hidden / Idle) - dziala od razu na aktywnym stanie.
function uiState.applyFovColors()
    if not uiState.fovStyles then
        return
    end
    local outlineT = 1 - math.clamp(uiState.fovOutlineOpacity or 0.45, 0, 1)
    local fillT = 1 - math.clamp(uiState.fovFillOpacity or 0.04, 0, 1)
    uiState.fovStyles.idle[1] = uiState.fovIdleColor
    uiState.fovStyles.idle[2] = outlineT
    uiState.fovStyles.idle[3] = fillT
    uiState.fovStyles.visible[1] = uiState.fovVisibleColor
    uiState.fovStyles.visible[2] = outlineT
    uiState.fovStyles.visible[3] = fillT
    uiState.fovStyles.hidden[1] = uiState.fovHiddenColor
    uiState.fovStyles.hidden[2] = outlineT
    uiState.fovStyles.hidden[3] = fillT
    uiState.updateFovDraw()
end
local COLORS = {
    panel = Color3.fromRGB(6, 6, 8),
    row = Color3.fromRGB(14, 14, 17),
    rowHover = Color3.fromRGB(23, 23, 27),
    border = Color3.fromRGB(30, 30, 36),
    accent = Color3.fromRGB(126, 128, 140), switchOff = Color3.fromRGB(38, 38, 44),
    text = Color3.fromRGB(238, 238, 242),
    muted = Color3.fromRGB(112, 112, 122),
    selected = Color3.fromRGB(60, 61, 72),
    option = Color3.fromRGB(17, 17, 21),
}
Store.THEME_REPAINTS = {}
local function onRepaint(fn)
    table.insert(Store.THEME_REPAINTS, fn)
end
uiState.themeOrder = {
    "Graphite", "Blurple", "Mauve",
    "Midnight", "Ocean", "Emerald",
    "Crimson", "Amber", "Violet", "Rose",
    "Sunset", "Neon", "Frost", "Toxic",
    "Galaxy", "Lava", "Coffee", "Slate",
    "Gold", "Sakura", "Echo",
}
-- Per-element colors. A theme that omits one falls back to its accent.
uiState.themeRoles = { "toggle", "slider", "section", "pill" }
function uiState.fillThemeRoles(palette)
    for _, role in ipairs(uiState.themeRoles) do
        palette[role] = palette[role] or palette.accent
    end
    return palette
end
uiState.themes = {
    -- Najciemniejszy motyw: prawie czarne tlo z chlodnym, grafitowym akcentem.
    Graphite = {
        panel = Color3.fromRGB(6, 6, 8), row = Color3.fromRGB(14, 14, 17),
        rowHover = Color3.fromRGB(23, 23, 27), border = Color3.fromRGB(30, 30, 36),
        accent = Color3.fromRGB(126, 128, 140), switchOff = Color3.fromRGB(38, 38, 44),
        text = Color3.fromRGB(238, 238, 242), muted = Color3.fromRGB(112, 112, 122),
        selected = Color3.fromRGB(60, 61, 72), option = Color3.fromRGB(17, 17, 21),
    },
    -- Discord-style: neutral dark grey with a blurple accent.
    Blurple = {
        panel = Color3.fromRGB(30, 31, 34),
        row = Color3.fromRGB(40, 42, 46),
        rowHover = Color3.fromRGB(51, 53, 58),
        border = Color3.fromRGB(58, 60, 67),
        switchOff = Color3.fromRGB(76, 79, 87),
        text = Color3.fromRGB(242, 243, 245),
        muted = Color3.fromRGB(148, 155, 164),
        selected = Color3.fromRGB(76, 80, 138),
        option = Color3.fromRGB(36, 37, 41),
        accent = Color3.fromRGB(88, 101, 242),
    },
}
-- Luminancja wg WCAG (sRGB -> linear): 0 = czarny, 1 = bialy.
function uiState.luminance(color)
    local function channel(c)
        if c <= 0.04045 then
            return c / 12.92
        end
        return ((c + 0.055) / 1.055) ^ 2.4
    end
    return 0.2126 * channel(color.R)
        + 0.7152 * channel(color.G)
        + 0.0722 * channel(color.B)
end
function uiState.contrastRatio(a, b)
    local la, lb = uiState.luminance(a), uiState.luminance(b)
    if la < lb then
        la, lb = lb, la
    end
    return (la + 0.05) / (lb + 0.05)
end
-- Automatyczny kontrast: wybieramy ten z dwoch tekstow (jasny/ciemny),
-- ktory ma realnie lepszy wspolczynnik kontrastu z tlem.
function uiState.contrastText(background)
    local light = Color3.fromRGB(245, 245, 248)
    local dark = Color3.fromRGB(24, 24, 28)
    if uiState.contrastRatio(background, light)
        >= uiState.contrastRatio(background, dark)
    then
        return light
    end
    return dark
end
uiState.themes.Mauve = uiState.fillThemeRoles({
    panel = Color3.fromRGB(25, 22, 25),
    row = Color3.fromRGB(41, 37, 41),
    rowHover = Color3.fromRGB(59, 53, 59),
    border = Color3.fromRGB(75, 67, 74),
    accent = Color3.fromRGB(193, 134, 186),
    switchOff = Color3.fromRGB(83, 74, 82),
    text = Color3.fromRGB(236, 232, 236),
    muted = Color3.fromRGB(158, 146, 156),
    selected = Color3.fromRGB(122, 54, 107),
    option = Color3.fromRGB(48, 43, 47),
})
-- Midnight: granatowe tlo + błękitny akcent.
uiState.themes.Midnight = uiState.fillThemeRoles({
    panel = Color3.fromRGB(10, 14, 28),
    row = Color3.fromRGB(18, 24, 44),
    rowHover = Color3.fromRGB(27, 36, 63),
    border = Color3.fromRGB(36, 48, 84),
    accent = Color3.fromRGB(86, 156, 255),
    toggle = Color3.fromRGB(86, 156, 255),
    slider = Color3.fromRGB(122, 124, 255),
    section = Color3.fromRGB(110, 190, 255),
    pill = Color3.fromRGB(86, 156, 255),
    switchOff = Color3.fromRGB(44, 56, 92),
    text = Color3.fromRGB(232, 239, 255),
    muted = Color3.fromRGB(128, 148, 190),
    selected = Color3.fromRGB(36, 66, 124),
    option = Color3.fromRGB(22, 29, 52),
})
-- Ocean: morska zielen i turkus.
uiState.themes.Ocean = uiState.fillThemeRoles({
    panel = Color3.fromRGB(8, 20, 22),
    row = Color3.fromRGB(15, 34, 37),
    rowHover = Color3.fromRGB(22, 49, 53),
    border = Color3.fromRGB(32, 66, 70),
    accent = Color3.fromRGB(56, 200, 190),
    toggle = Color3.fromRGB(56, 200, 190),
    slider = Color3.fromRGB(70, 150, 240),
    section = Color3.fromRGB(80, 220, 200),
    pill = Color3.fromRGB(56, 200, 190),
    switchOff = Color3.fromRGB(40, 74, 78),
    text = Color3.fromRGB(228, 246, 244),
    muted = Color3.fromRGB(124, 164, 164),
    selected = Color3.fromRGB(24, 88, 86),
    option = Color3.fromRGB(18, 41, 44),
})
-- Emerald: szmaragdowa zielen.
uiState.themes.Emerald = uiState.fillThemeRoles({
    panel = Color3.fromRGB(8, 18, 13),
    row = Color3.fromRGB(15, 33, 24),
    rowHover = Color3.fromRGB(22, 48, 35),
    border = Color3.fromRGB(32, 68, 50),
    accent = Color3.fromRGB(64, 200, 120),
    toggle = Color3.fromRGB(64, 200, 120),
    slider = Color3.fromRGB(150, 210, 80),
    section = Color3.fromRGB(90, 220, 160),
    pill = Color3.fromRGB(64, 200, 120),
    switchOff = Color3.fromRGB(42, 78, 58),
    text = Color3.fromRGB(230, 247, 238),
    muted = Color3.fromRGB(124, 160, 140),
    selected = Color3.fromRGB(24, 92, 56),
    option = Color3.fromRGB(17, 40, 28),
})
-- Crimson: czerwien i roz.
uiState.themes.Crimson = uiState.fillThemeRoles({
    panel = Color3.fromRGB(22, 9, 12),
    row = Color3.fromRGB(40, 16, 20),
    rowHover = Color3.fromRGB(58, 24, 30),
    border = Color3.fromRGB(84, 36, 44),
    accent = Color3.fromRGB(240, 72, 92),
    toggle = Color3.fromRGB(240, 72, 92),
    slider = Color3.fromRGB(255, 130, 90),
    section = Color3.fromRGB(250, 100, 120),
    pill = Color3.fromRGB(240, 72, 92),
    switchOff = Color3.fromRGB(95, 48, 55),
    text = Color3.fromRGB(250, 233, 235),
    muted = Color3.fromRGB(180, 124, 134),
    selected = Color3.fromRGB(128, 32, 48),
    option = Color3.fromRGB(50, 20, 25),
})
-- Amber: cieply bursztyn i zloto.
uiState.themes.Amber = uiState.fillThemeRoles({
    panel = Color3.fromRGB(22, 16, 9),
    row = Color3.fromRGB(40, 29, 16),
    rowHover = Color3.fromRGB(58, 42, 24),
    border = Color3.fromRGB(84, 62, 35),
    accent = Color3.fromRGB(245, 166, 66),
    toggle = Color3.fromRGB(245, 166, 66),
    slider = Color3.fromRGB(250, 110, 70),
    section = Color3.fromRGB(250, 200, 90),
    pill = Color3.fromRGB(245, 166, 66),
    switchOff = Color3.fromRGB(96, 72, 46),
    text = Color3.fromRGB(252, 240, 226),
    muted = Color3.fromRGB(186, 156, 120),
    selected = Color3.fromRGB(130, 82, 28),
    option = Color3.fromRGB(50, 36, 20),
})
-- Violet: gleboki fiolet.
uiState.themes.Violet = uiState.fillThemeRoles({
    panel = Color3.fromRGB(15, 11, 26),
    row = Color3.fromRGB(28, 21, 47),
    rowHover = Color3.fromRGB(40, 30, 67),
    border = Color3.fromRGB(62, 48, 98),
    accent = Color3.fromRGB(155, 116, 255),
    toggle = Color3.fromRGB(155, 116, 255),
    slider = Color3.fromRGB(105, 160, 255),
    section = Color3.fromRGB(180, 140, 255),
    pill = Color3.fromRGB(155, 116, 255),
    switchOff = Color3.fromRGB(74, 58, 112),
    text = Color3.fromRGB(240, 235, 255),
    muted = Color3.fromRGB(154, 140, 190),
    selected = Color3.fromRGB(86, 58, 160),
    option = Color3.fromRGB(34, 26, 58),
})
-- Rose: roz i pudrowy roz.
uiState.themes.Rose = uiState.fillThemeRoles({
    panel = Color3.fromRGB(22, 10, 18),
    row = Color3.fromRGB(40, 18, 32),
    rowHover = Color3.fromRGB(58, 27, 46),
    border = Color3.fromRGB(84, 40, 66),
    accent = Color3.fromRGB(245, 110, 170),
    toggle = Color3.fromRGB(245, 110, 170),
    slider = Color3.fromRGB(255, 150, 120),
    section = Color3.fromRGB(250, 140, 190),
    pill = Color3.fromRGB(245, 110, 170),
    switchOff = Color3.fromRGB(95, 52, 76),
    text = Color3.fromRGB(252, 234, 243),
    muted = Color3.fromRGB(184, 134, 160),
    selected = Color3.fromRGB(130, 42, 86),
    option = Color3.fromRGB(50, 23, 40),
})
-- Sunset: cieply zmierzch, pomarancz i roz.
uiState.themes.Sunset = uiState.fillThemeRoles({
    panel = Color3.fromRGB(26, 14, 24),
    row = Color3.fromRGB(46, 24, 38),
    rowHover = Color3.fromRGB(66, 34, 52),
    border = Color3.fromRGB(92, 48, 68),
    accent = Color3.fromRGB(255, 138, 92),
    toggle = Color3.fromRGB(255, 138, 92),
    slider = Color3.fromRGB(255, 96, 150),
    section = Color3.fromRGB(255, 178, 110),
    pill = Color3.fromRGB(255, 120, 120),
    switchOff = Color3.fromRGB(104, 56, 76),
    text = Color3.fromRGB(255, 238, 230),
    muted = Color3.fromRGB(190, 146, 154),
    selected = Color3.fromRGB(150, 64, 64),
    option = Color3.fromRGB(58, 30, 44),
})
-- Neon: czern z cyjanem i magenta.
uiState.themes.Neon = uiState.fillThemeRoles({
    panel = Color3.fromRGB(8, 8, 14),
    row = Color3.fromRGB(18, 18, 28),
    rowHover = Color3.fromRGB(28, 28, 44),
    border = Color3.fromRGB(46, 44, 74),
    accent = Color3.fromRGB(0, 230, 255),
    toggle = Color3.fromRGB(0, 230, 255),
    slider = Color3.fromRGB(255, 60, 220),
    section = Color3.fromRGB(120, 255, 190),
    pill = Color3.fromRGB(255, 60, 220),
    switchOff = Color3.fromRGB(48, 46, 78),
    text = Color3.fromRGB(232, 248, 255),
    muted = Color3.fromRGB(126, 148, 172),
    selected = Color3.fromRGB(20, 92, 124),
    option = Color3.fromRGB(22, 22, 36),
})
-- Frost: lodowy blekit.
uiState.themes.Frost = uiState.fillThemeRoles({
    panel = Color3.fromRGB(14, 22, 32),
    row = Color3.fromRGB(24, 38, 52),
    rowHover = Color3.fromRGB(36, 56, 76),
    border = Color3.fromRGB(56, 84, 108),
    accent = Color3.fromRGB(140, 220, 255),
    toggle = Color3.fromRGB(140, 220, 255),
    slider = Color3.fromRGB(100, 170, 255),
    section = Color3.fromRGB(200, 240, 255),
    pill = Color3.fromRGB(120, 200, 255),
    switchOff = Color3.fromRGB(62, 94, 120),
    text = Color3.fromRGB(236, 246, 255),
    muted = Color3.fromRGB(144, 174, 198),
    selected = Color3.fromRGB(52, 104, 144),
    option = Color3.fromRGB(30, 48, 66),
})
-- Toxic: czern i kwasna limonka.
uiState.themes.Toxic = uiState.fillThemeRoles({
    panel = Color3.fromRGB(10, 16, 8),
    row = Color3.fromRGB(20, 32, 14),
    rowHover = Color3.fromRGB(32, 48, 22),
    border = Color3.fromRGB(52, 74, 34),
    accent = Color3.fromRGB(170, 255, 60),
    toggle = Color3.fromRGB(170, 255, 60),
    slider = Color3.fromRGB(80, 255, 140),
    section = Color3.fromRGB(220, 255, 90),
    pill = Color3.fromRGB(150, 255, 80),
    switchOff = Color3.fromRGB(58, 84, 40),
    text = Color3.fromRGB(238, 255, 222),
    muted = Color3.fromRGB(150, 174, 126),
    selected = Color3.fromRGB(64, 112, 28),
    option = Color3.fromRGB(26, 40, 18),
})
-- Galaxy: kosmiczny fiolet, blekit i roz.
uiState.themes.Galaxy = uiState.fillThemeRoles({
    panel = Color3.fromRGB(14, 10, 28),
    row = Color3.fromRGB(26, 18, 50),
    rowHover = Color3.fromRGB(38, 28, 72),
    border = Color3.fromRGB(64, 48, 110),
    accent = Color3.fromRGB(180, 120, 255),
    toggle = Color3.fromRGB(180, 120, 255),
    slider = Color3.fromRGB(90, 150, 255),
    section = Color3.fromRGB(255, 130, 220),
    pill = Color3.fromRGB(140, 130, 255),
    switchOff = Color3.fromRGB(78, 62, 128),
    text = Color3.fromRGB(242, 236, 255),
    muted = Color3.fromRGB(162, 146, 204),
    selected = Color3.fromRGB(84, 52, 156),
    option = Color3.fromRGB(32, 24, 62),
})
-- Lava: ciemna lawa i ogien.
uiState.themes.Lava = uiState.fillThemeRoles({
    panel = Color3.fromRGB(20, 10, 8),
    row = Color3.fromRGB(38, 18, 14),
    rowHover = Color3.fromRGB(58, 28, 20),
    border = Color3.fromRGB(88, 44, 30),
    accent = Color3.fromRGB(255, 110, 50),
    toggle = Color3.fromRGB(255, 110, 50),
    slider = Color3.fromRGB(255, 70, 70),
    section = Color3.fromRGB(255, 170, 60),
    pill = Color3.fromRGB(255, 90, 70),
    switchOff = Color3.fromRGB(100, 54, 40),
    text = Color3.fromRGB(255, 238, 228),
    muted = Color3.fromRGB(190, 144, 126),
    selected = Color3.fromRGB(140, 56, 24),
    option = Color3.fromRGB(50, 26, 20),
})
-- Coffee: cieply brąz i krem.
uiState.themes.Coffee = uiState.fillThemeRoles({
    panel = Color3.fromRGB(22, 17, 14),
    row = Color3.fromRGB(40, 32, 26),
    rowHover = Color3.fromRGB(58, 46, 38),
    border = Color3.fromRGB(86, 68, 56),
    accent = Color3.fromRGB(214, 160, 110),
    toggle = Color3.fromRGB(214, 160, 110),
    slider = Color3.fromRGB(180, 130, 90),
    section = Color3.fromRGB(240, 200, 150),
    pill = Color3.fromRGB(200, 150, 110),
    switchOff = Color3.fromRGB(96, 78, 66),
    text = Color3.fromRGB(250, 242, 232),
    muted = Color3.fromRGB(184, 160, 142),
    selected = Color3.fromRGB(126, 88, 58),
    option = Color3.fromRGB(52, 42, 34),
})
-- Slate: chlodny grafit z niebieskim akcentem.
uiState.themes.Slate = uiState.fillThemeRoles({
    panel = Color3.fromRGB(12, 16, 22),
    row = Color3.fromRGB(22, 28, 36),
    rowHover = Color3.fromRGB(34, 42, 54),
    border = Color3.fromRGB(52, 64, 80),
    accent = Color3.fromRGB(120, 170, 220),
    toggle = Color3.fromRGB(120, 170, 220),
    slider = Color3.fromRGB(100, 140, 220),
    section = Color3.fromRGB(160, 200, 240),
    pill = Color3.fromRGB(130, 180, 220),
    switchOff = Color3.fromRGB(60, 74, 92),
    text = Color3.fromRGB(236, 242, 250),
    muted = Color3.fromRGB(140, 156, 174),
    selected = Color3.fromRGB(56, 82, 112),
    option = Color3.fromRGB(28, 36, 46),
})
-- Gold: czern i zloto.
uiState.themes.Gold = uiState.fillThemeRoles({
    panel = Color3.fromRGB(18, 15, 8),
    row = Color3.fromRGB(34, 28, 14),
    rowHover = Color3.fromRGB(52, 42, 20),
    border = Color3.fromRGB(80, 64, 28),
    accent = Color3.fromRGB(255, 205, 80),
    toggle = Color3.fromRGB(255, 205, 80),
    slider = Color3.fromRGB(255, 160, 60),
    section = Color3.fromRGB(255, 230, 140),
    pill = Color3.fromRGB(255, 190, 70),
    switchOff = Color3.fromRGB(92, 76, 38),
    text = Color3.fromRGB(255, 248, 228),
    muted = Color3.fromRGB(184, 162, 116),
    selected = Color3.fromRGB(132, 96, 28),
    option = Color3.fromRGB(46, 38, 20),
})
-- Sakura: pudrowy roz i lawenda.
uiState.themes.Sakura = uiState.fillThemeRoles({
    panel = Color3.fromRGB(24, 16, 24),
    row = Color3.fromRGB(44, 30, 42),
    rowHover = Color3.fromRGB(64, 44, 60),
    border = Color3.fromRGB(94, 64, 86),
    accent = Color3.fromRGB(255, 160, 200),
    toggle = Color3.fromRGB(255, 160, 200),
    slider = Color3.fromRGB(200, 150, 255),
    section = Color3.fromRGB(255, 190, 220),
    pill = Color3.fromRGB(255, 140, 190),
    switchOff = Color3.fromRGB(102, 72, 94),
    text = Color3.fromRGB(255, 238, 246),
    muted = Color3.fromRGB(194, 154, 176),
    selected = Color3.fromRGB(146, 66, 106),
    option = Color3.fromRGB(56, 38, 52),
})
-- Echo: czern + biel z czerwono-zielonym "chromatic fringe" (jak fala na czarnym tle).
-- Glowny akcent jest bialy, suwaki czerwone, sekcje/toggle zielone.
uiState.themes.Echo = uiState.fillThemeRoles({
    panel = Color3.fromRGB(8, 8, 9),
    row = Color3.fromRGB(18, 18, 20),
    rowHover = Color3.fromRGB(30, 30, 33),
    border = Color3.fromRGB(48, 48, 52),
    accent = Color3.fromRGB(242, 242, 244),
    toggle = Color3.fromRGB(245, 245, 247),
    slider = Color3.fromRGB(232, 74, 78),
    section = Color3.fromRGB(64, 200, 110),
    pill = Color3.fromRGB(232, 236, 242),
    switchOff = Color3.fromRGB(52, 52, 56),
    text = Color3.fromRGB(246, 246, 248),
    muted = Color3.fromRGB(142, 142, 150),
    selected = Color3.fromRGB(58, 58, 64),
    option = Color3.fromRGB(24, 24, 27),
})
uiState.textSoften = 0
for _, palette in pairs(uiState.themes) do
    local textLum = uiState.luminance(palette.text)
    local panelLum = uiState.luminance(palette.panel)
    if math.abs(textLum - panelLum) < 0.35 then
        palette.text = uiState.contrastText(palette.panel)
    end
    palette.text = palette.text:Lerp(palette.muted, uiState.textSoften)
end
if not uiState.themes[uiState.themeName] then
uiState.themeName = "Graphite"
end
-- Gradient tla glownego panelu (na skos: lewy gorny rog -> prawy dolny,
-- dzieki czemu kolory roznia sie takze na bokach panelu). Klucz = nazwa motywu.
-- Motyw bez wlasnego wpisu dostaje gradient wyliczony z panelu i akcentu.
uiState.panelGradientAngle = 135
uiState.panelGradients = {
    Graphite = {
        top = Color3.fromRGB(20, 20, 25),
        mid = Color3.fromRGB(8, 8, 11),
        bottom = Color3.fromRGB(3, 3, 5),
    },
    Blurple = {
        top = Color3.fromRGB(44, 46, 62),
        mid = Color3.fromRGB(29, 30, 38),
        bottom = Color3.fromRGB(17, 18, 28),
    },
    Mauve = {
        top = Color3.fromRGB(42, 33, 43),
        mid = Color3.fromRGB(24, 21, 25),
        bottom = Color3.fromRGB(16, 13, 18),
    },
    Midnight = {
        top = Color3.fromRGB(24, 38, 74),
        mid = Color3.fromRGB(10, 14, 30),
        bottom = Color3.fromRGB(4, 6, 15),
    },
    Ocean = {
        top = Color3.fromRGB(18, 52, 52),
        mid = Color3.fromRGB(8, 21, 24),
        bottom = Color3.fromRGB(3, 9, 11),
    },
    Emerald = {
        top = Color3.fromRGB(17, 50, 31),
        mid = Color3.fromRGB(8, 19, 14),
        bottom = Color3.fromRGB(3, 8, 6),
    },
    Crimson = {
        top = Color3.fromRGB(68, 22, 32),
        mid = Color3.fromRGB(24, 10, 14),
        bottom = Color3.fromRGB(11, 4, 7),
    },
    Amber = {
        top = Color3.fromRGB(66, 42, 18),
        mid = Color3.fromRGB(24, 17, 10),
        bottom = Color3.fromRGB(11, 8, 4),
    },
    Violet = {
        top = Color3.fromRGB(46, 33, 86),
        mid = Color3.fromRGB(16, 11, 29),
        bottom = Color3.fromRGB(7, 5, 14),
    },
    Rose = {
        top = Color3.fromRGB(68, 26, 50),
        mid = Color3.fromRGB(24, 11, 19),
        bottom = Color3.fromRGB(11, 5, 9),
    },
    Sunset = {
        top = Color3.fromRGB(86, 40, 58),
        mid = Color3.fromRGB(28, 15, 25),
        bottom = Color3.fromRGB(13, 6, 12),
    },
    Neon = {
        top = Color3.fromRGB(20, 42, 64),
        mid = Color3.fromRGB(8, 9, 16),
        bottom = Color3.fromRGB(3, 3, 8),
    },
    Frost = {
        top = Color3.fromRGB(42, 74, 102),
        mid = Color3.fromRGB(14, 24, 36),
        bottom = Color3.fromRGB(6, 12, 20),
    },
    Toxic = {
        top = Color3.fromRGB(36, 66, 22),
        mid = Color3.fromRGB(10, 17, 8),
        bottom = Color3.fromRGB(4, 8, 3),
    },
    Galaxy = {
        top = Color3.fromRGB(58, 34, 104),
        mid = Color3.fromRGB(16, 11, 32),
        bottom = Color3.fromRGB(7, 4, 16),
    },
    Lava = {
        top = Color3.fromRGB(74, 34, 18),
        mid = Color3.fromRGB(22, 11, 9),
        bottom = Color3.fromRGB(10, 4, 3),
    },
    Coffee = {
        top = Color3.fromRGB(68, 50, 38),
        mid = Color3.fromRGB(24, 18, 15),
        bottom = Color3.fromRGB(10, 7, 6),
    },
    Slate = {
        top = Color3.fromRGB(40, 56, 74),
        mid = Color3.fromRGB(13, 18, 25),
        bottom = Color3.fromRGB(5, 8, 12),
    },
    Gold = {
        top = Color3.fromRGB(68, 52, 20),
        mid = Color3.fromRGB(20, 16, 9),
        bottom = Color3.fromRGB(8, 6, 3),
    },
    Sakura = {
        top = Color3.fromRGB(82, 46, 70),
        mid = Color3.fromRGB(26, 17, 26),
        bottom = Color3.fromRGB(12, 7, 12),
    },
    Echo = {
        top = Color3.fromRGB(26, 16, 17), -- lekki czerwony szczyt (gorna krawedz fali)
        mid = Color3.fromRGB(8, 8, 9),
        bottom = Color3.fromRGB(13, 26, 19), -- lekki zielony dol (dolna krawedz fali)
    },
}
function uiState.getPanelGradient(name)
    name = name or uiState.themeName
    local g = uiState.panelGradients[name]
    if g then
        return g
    end
    local palette = uiState.themes[name] or uiState.themes[uiState.themeName] or COLORS
    local base = palette.panel or COLORS.panel
    local accent = palette.accent or COLORS.accent
    return {
        top = base:Lerp(accent, 0.18):Lerp(Color3.new(1, 1, 1), 0.06),
        mid = base,
        bottom = base:Lerp(Color3.new(0, 0, 0), 0.45):Lerp(accent, 0.06),
    }
end
for _, palette in pairs(uiState.themes) do
    uiState.fillThemeRoles(palette)
end
for key, color in pairs(uiState.themes[uiState.themeName]) do
    COLORS[key] = color
end
function uiState.applyTheme(name, force)
    local palette = uiState.themes[name]
    if not palette or (name == uiState.themeName and not force) then
        return
    end
        local map = {}
    for key, newColor in pairs(palette) do
        local oldColor = COLORS[key]
        if table.find(uiState.themeRoles, key) then
            oldColor = nil
        end
        if oldColor and oldColor ~= newColor then
            table.insert(map, { oldColor, newColor })
        end
    end
    for key, newColor in pairs(palette) do
        COLORS[key] = newColor
    end
    uiState.themeName = name
    -- Tekst aktywnej zakladki lezy na ciemnym pillu, nie na akcencie,
    -- wiec kontrast liczymy od tla panelu (nie od jaskrawego accentu).
    uiState.tabActiveText = uiState.contrastText(COLORS.panel)
    local function remap(color)
        for i = 1, #map do
            local old = map[i][1]
            if math.abs(color.R - old.R) < 0.004
                and math.abs(color.G - old.G) < 0.004
                and math.abs(color.B - old.B) < 0.004
            then
                return map[i][2]
            end
        end
        return nil
    end
    local function fix(inst, prop)
        local ok, color = pcall(function()
            return inst[prop]
        end)
        if ok and typeof(color) == "Color3" then
            local replacement = remap(color)
            if replacement then
                inst[prop] = replacement
            end
        end
    end
    for _, inst in ipairs(gui:GetDescendants()) do
        if inst:IsA("GuiObject") then
            if not inst:GetAttribute("NoTheme") then
                fix(inst, "BackgroundColor3")
                if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
                    fix(inst, "TextColor3")
                end
                if inst:IsA("TextBox") then
                    fix(inst, "PlaceholderColor3")
                end
                if inst:IsA("ScrollingFrame") then
                    fix(inst, "ScrollBarImageColor3")
                end
                if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
                    fix(inst, "ImageColor3")
                end
            end
        elseif inst:IsA("UIStroke") then
            if not (inst.Parent and inst.Parent:GetAttribute("NoTheme")) then
                fix(inst, "Color")
            end
        end
    end
        for _, fn in ipairs(Store.THEME_REPAINTS) do
        pcall(fn)
    end
end
uiState.uiSounds = {
    hover = {
        ids = {
            "rbxassetid://10066931761",
            "rbxassetid://10066942189",
            "rbxassetid://408524543",
            "rbxasset://sounds/clickfast.wav",
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.12, speed = 1,
    },
    click = {
        ids = {
            "rbxassetid://6895079853",
            "rbxassetid://15675059323",
            "rbxassetid://552900451",
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/button.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.3, speed = 1,
    },
    on = {
        ids = {
            "rbxassetid://15675059323",
            "rbxassetid://6895079853",
            "rbxasset://sounds/electronicpingshort.wav",
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.3, speed = 1.2,
    },
    off = {
        ids = {
            "rbxassetid://15675059323",
            "rbxassetid://6895079853",
            "rbxasset://sounds/electronicpingshort.wav",
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.28, speed = 0.8,
    },
    -- Popup notification sounds (played only while the UI is minimized/hidden).
    -- Soft, low "thock" style: built-in Roblox clicks, pitched down, quiet,
    -- with highs filtered out (soft = true). IDs are tried in order.
    notify = {
        ids = {
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/button.wav",
            "rbxasset://sounds/clickfast.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.22, speed = 0.7, soft = true,
    },
    notifyOn = {
        ids = {
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/button.wav",
            "rbxasset://sounds/clickfast.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.22, speed = 0.8, soft = true,
    },
    notifyOff = {
        ids = {
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/button.wav",
            "rbxasset://sounds/clickfast.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.2, speed = 0.6, soft = true,
    },
    notifyError = {
        ids = {
            "rbxasset://sounds/button.wav",
            "rbxasset://sounds/switch.wav",
            "rbxasset://sounds/snap.mp3",
        },
        volume = 0.22, speed = 0.5, soft = true,
    },
}
do
    local ContentProvider = game:GetService("ContentProvider")
    local soundObjects = {}     local resolving = {}
    local lastHover = 0
        local function resolveSound(kind)
        if soundObjects[kind] or resolving[kind] then
            return
        end
        resolving[kind] = true
        task.spawn(function()
            local config = uiState.uiSounds[kind]
            for _, id in ipairs(config.ids) do
                local ok, sound = pcall(function()
                    local candidate = Instance.new("Sound")
                    candidate.Name = "UiSound_" .. kind
                    candidate.SoundId = id
                    candidate.Volume = config.volume
                    candidate.PlaybackSpeed = config.speed
                    if config.soft then
                        pcall(function()
                            local eq = Instance.new("EqualizerSoundEffect")
                            eq.LowGain = 2
                            eq.MidGain = -6
                            eq.HighGain = -30
                            eq.Parent = candidate
                        end)
                    end
                    candidate.Parent = gui
                    pcall(function()
                        ContentProvider:PreloadAsync({ candidate })
                    end)
                    if candidate.TimeLength > 0 then
                        return candidate
                    end
                    candidate:Destroy()
                    return nil
                end)
                if ok and sound then
                    soundObjects[kind] = sound
                    break
                end
            end
            resolving[kind] = nil
        end)
    end
    function uiState.playUiSound(kind)
        if not uiState.uiSoundsEnabled then
            return
        end
        if not uiState.uiSounds[kind] then
            return
        end
        if kind == "hover" then
            local now = os.clock()
            if now - lastHover < 0.06 then
                return
            end
            lastHover = now
        end
        local sound = soundObjects[kind]
        if not sound or not sound.Parent then
            soundObjects[kind] = nil
            resolveSound(kind)             return
        end
        pcall(function()
            sound.TimePosition = 0
            sound:Play()
        end)
    end
        for kind in pairs(uiState.uiSounds) do
        resolveSound(kind)
    end
            local function bindButtonSounds(inst)
        if not (inst:IsA("TextButton") or inst:IsA("ImageButton")) then
            return
        end
        if inst:GetAttribute("NoSound") then
            return
        end
        inst.MouseEnter:Connect(function()
            uiState.playUiSound("hover")
        end)
        inst.Activated:Connect(function()
            if not inst:GetAttribute("UiToggle") then
                uiState.playUiSound("click")
            end
        end)
    end
    gui.DescendantAdded:Connect(bindButtonSounds)
    for _, inst in ipairs(gui:GetDescendants()) do
        bindButtonSounds(inst)
    end
end
Store.TWEEN_FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
uiState.cornerScale = 1.1 -- stale 110% (suwak usuniety)
uiState.corners = {} -- UICorner -> { base, exact } (do zmiany w locie); tabela MOCNA (slabe klucze gubily instancje po GC)
local function scaledRadius(base, exact)
    if not exact and base >= 5 then
        return math.floor(base * uiState.cornerScale + 0.5)
    end
    return base
end
local function addCorner(parent, radius, exact)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, scaledRadius(radius, exact))
    c.Parent = parent
    uiState.corners[c] = { base = radius, exact = exact }
    pcall(function()
        c.Destroying:Connect(function()
            uiState.corners[c] = nil
        end)
    end)
    return c
end
function uiState.applyCornerScale()
    for c, info in pairs(uiState.corners) do
        if c.Parent then
            c.CornerRadius = UDim.new(0, scaledRadius(info.base, info.exact))
        else
            uiState.corners[c] = nil
        end
    end
    for _, info in ipairs(uiState.shadowCorners or {}) do
        info.corner.CornerRadius = UDim.new(0, scaledRadius(12) + info.i * 2)
    end
end
-- Zmiana fontu w locie: podmienia FontKit i przepisuje fonty istniejacych napisow.
function uiState.applyFont(id)
    local oldFamily = FontKit.Regular.Family
    if not FontKit.set(id) then
        return false
    end
    uiState.fontName = id
    local newFamily = FontKit.Regular.Family
    if oldFamily == newFamily then
        return true
    end
    for _, inst in ipairs(gui:GetDescendants()) do
        if (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox"))
            and not inst:GetAttribute("FontPreview") then
            local ok, f = pcall(function() return inst.FontFace end)
            if ok and f and f.Family == oldFamily then
                pcall(function()
                    inst.FontFace = Font.new(newFamily, f.Weight, f.Style)
                end)
            end
        end
    end
    return true
end
-- sila gradientu na wierszach/panelach: 0 = plasko (bez gradientu), 1 = stary mocny wyglad
uiState.depthStrength = 0.2
local function addDepth(parent)
    local k = uiState.depthStrength
    if k <= 0 then
        return
    end
    local function shade(loss, blue)
        local v = 255 - loss * k
        return Color3.fromRGB(v, v, v - (blue or 0) * k)
    end
    local gradient = Instance.new("UIGradient")
    gradient.Rotation = 90
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, shade(0)),
        ColorSequenceKeypoint.new(0.45, shade(23, -6)),
        ColorSequenceKeypoint.new(1, shade(79, -14)),
    })
    gradient.Parent = parent
end
local function addStroke(parent, transparency)
    local s = Instance.new("UIStroke")
    s.Color = COLORS.border
    s.Thickness = 1
    s.Transparency = transparency or 0
    s.Parent = parent
    onRepaint(function()
        s.Color = COLORS.border
    end)
    return s
end
local function addHover(button)
    button.MouseEnter:Connect(function()
        if button:GetAttribute("Flat") then
            TweenService:Create(button, Store.TWEEN_FAST, {
                BackgroundColor3 = COLORS.rowHover,
                BackgroundTransparency = 0.55,
            }):Play()
        else
            TweenService:Create(button, Store.TWEEN_FAST, { BackgroundColor3 = COLORS.rowHover }):Play()
        end
    end)
    button.MouseLeave:Connect(function()
        if button:GetAttribute("Flat") then
            TweenService:Create(button, Store.TWEEN_FAST, {
                BackgroundColor3 = COLORS.row,
                BackgroundTransparency = 1,
            }):Play()
        else
            TweenService:Create(button, Store.TWEEN_FAST, { BackgroundColor3 = COLORS.row }):Play()
        end
    end)
end
-- Aktywne blyski klikniecia (ClickFlash -> trwajacy tween). Panel przy ukrywaniu robi snapshot
-- przezroczystosci wszystkich potomkow (collect/apply), wiec blysk zlapany w trakcie zastygal
-- pozniej na wartosci z momentu ukrycia. Dlatego:
--  * ClickFlash ma atrybut NoFade (collect go pomija),
--  * ukrycie UI anuluje trwajace blyski (resetClickFlashes),
--  * nowy klik anuluje poprzedni tween zamiast klasc kolejny na tej samej wlasciwosci.
local activeClickFlashes = setmetatable({}, { __mode = "k" })
function uiState.resetClickFlashes()
    for flash, tween in pairs(activeClickFlashes) do
        activeClickFlashes[flash] = nil
        pcall(function() tween:Cancel() end)
        pcall(function() flash.BackgroundTransparency = 1 end)
    end
end
local function addPressEffect(button)
    -- Klikniecie: delikatny blysk (bez skalowania).
    local flash = Instance.new("Frame")
    flash.Name = "ClickFlash"
    flash.Size = UDim2.fromScale(1, 1)
    flash.BackgroundColor3 = COLORS.accent
    flash.BackgroundTransparency = 1
    flash.BorderSizePixel = 0
    flash.Active = false
    flash.ZIndex = math.max(button.ZIndex or 1, 1) + 10
    flash:SetAttribute("NoFade", true) -- fade panelu nie miesza sie z animacja blysku
    flash.Parent = button
    local existingCorner = button:FindFirstChildOfClass("UICorner")
    local flashCorner = Instance.new("UICorner")
    flashCorner.CornerRadius = existingCorner and existingCorner.CornerRadius or UDim.new(0, 6)
    flashCorner.Parent = flash
    onRepaint(function()
        flash.BackgroundColor3 = COLORS.accent
    end)
    local activeTween = nil
    local function trigger()
        if uiState.uiHidden then
            return -- UI sie chowa / jest ukryte: blysk nie ma czego oswietlac
        end
        if activeTween then
            activeTween:Cancel()
            activeTween = nil
            activeClickFlashes[flash] = nil
        end
        flash.BackgroundTransparency = 0.75
        local tween = TweenService:Create(flash,
            TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { BackgroundTransparency = 1 }
        )
        activeTween = tween
        activeClickFlashes[flash] = tween
        tween.Completed:Connect(function()
            if activeTween == tween then
                activeTween = nil
            end
            if activeClickFlashes[flash] == tween then
                activeClickFlashes[flash] = nil
            end
        end)
        tween:Play()
    end
    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
        then
            trigger()
        end
    end)
end
uiState.contentWidth = 460
uiState.sidebarW = 190
uiState.sidebarColW = 56
uiState.panelWidth = uiState.contentWidth + uiState.sidebarW
function uiState.frameWidth()
    return uiState.contentWidth
        + (uiState.sidebarCollapsed and uiState.sidebarColW or uiState.sidebarW)
end
uiState.panelH = (function()
    local camera = workspace.CurrentCamera
    local viewportH = camera and camera.ViewportSize.Y or 1080
    return math.clamp(math.floor(viewportH - 270), 435, 535)
end)()
uiState.statsH = 0 -- statystyki przeniesione ze stopki do top island
uiState.panelH += uiState.statsH
local frame = Instance.new("Frame")
frame.Name = "Panel"
frame.Size = UDim2.fromOffset(uiState.frameWidth(), uiState.panelH)
if uiState.panelX and uiState.panelY then
    local viewport = workspace.CurrentCamera
        and workspace.CurrentCamera.ViewportSize
        or Vector2.new(1920, 1080)
    frame.Position = UDim2.fromOffset(
        math.clamp(uiState.panelX, 0, math.max(0, viewport.X - uiState.frameWidth())),
        math.clamp(uiState.panelY, 0, math.max(0, viewport.Y - uiState.panelH))
    )
else
    frame.Position = UDim2.new(0, 12, 0.5, -math.floor(uiState.panelH / 2))
end
-- Tlo panelu jest biale, a wlasciwe barwy nadaje mu UIGradient (PanelGradient).
-- Dzieki temu gradient dziala z kazdym motywem, a uiOpacity dalej dziala bez zmian.
frame.BackgroundColor3 = Color3.new(1, 1, 1)
frame.BorderSizePixel = 0
frame.ZIndex = 2
frame:SetAttribute("NoTheme", true)
frame.Parent = gui
addCorner(frame, 12)
do
    local panelGradient = Instance.new("UIGradient")
    panelGradient.Name = "PanelGradient"
    panelGradient.Rotation = uiState.panelGradientAngle
    panelGradient.Parent = frame
    uiState.panelGradient = panelGradient
end
pcall(function()
    frame:SetAttribute("Author", "dice")
    local mark = Instance.new("StringValue")
    mark.Name = "MadeByDice"
    mark.Value = "made by dice"
    mark.Parent = frame
end)
do
        local shadowLayers = {}
    for i = 1, 3 do
        local layer = Instance.new("Frame")
        layer.Name = "Shadow" .. i
        layer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        layer.BackgroundTransparency = 0.5 + i * 0.12
        layer.BorderSizePixel = 0
        layer.ZIndex = 1
        layer.Parent = gui
        local layerCorner = Instance.new("UICorner")
        layerCorner.CornerRadius = UDim.new(0, math.floor(12 * uiState.cornerScale + 0.5) + i * 2)
        layerCorner.Parent = layer
        uiState.shadowCorners = uiState.shadowCorners or {}
        table.insert(uiState.shadowCorners, { corner = layerCorner, i = i })
        shadowLayers[i] = layer
    end
    local function syncShadow()
        for i, layer in ipairs(shadowLayers) do
            local grow = i * 2
            layer.Visible = frame.Visible
            layer.Size = UDim2.new(
                frame.Size.X.Scale, frame.Size.X.Offset + grow * 2,
                frame.Size.Y.Scale, frame.Size.Y.Offset + grow * 2
            )
            layer.Position = UDim2.new(
                frame.Position.X.Scale, frame.Position.X.Offset - grow,
                frame.Position.Y.Scale, frame.Position.Y.Offset - grow + 3
            )
        end
    end
    frame:GetPropertyChangedSignal("Position"):Connect(syncShadow)
    frame:GetPropertyChangedSignal("Size"):Connect(syncShadow)
    frame:GetPropertyChangedSignal("Visible"):Connect(syncShadow)
    syncShadow()
end
local stroke = Instance.new("UIStroke")
stroke.Name = "PanelOutline"
stroke.Color = Color3.new(1, 1, 1)
stroke.Thickness = 1
-- Przezroczystosc zalatwia gradient outline'u (mnozy sie przez te wartosc).
stroke.Transparency = 0
stroke.Parent = frame
do
    -- Outline podaza za gradientem tla: jest tylko troche jasniejszy od panelu
    -- i polprzezroczysty, wiec nie odcina sie tak mocno jak stary COLORS.border.
    local outlineGradient = Instance.new("UIGradient")
    outlineGradient.Name = "OutlineGradient"
    outlineGradient.Rotation = uiState.panelGradientAngle
    outlineGradient.Parent = stroke
    uiState.panelOutlineGradient = outlineGradient
    function uiState.paintPanelGradient()
        local g = uiState.getPanelGradient()
        local white = Color3.new(1, 1, 1)
        local function lift(c)
            return c:Lerp(white, 0.16)
        end
        uiState.panelGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, g.top),
            ColorSequenceKeypoint.new(0.5, g.mid),
            ColorSequenceKeypoint.new(1, g.bottom),
        })
        outlineGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, lift(g.top)),
            ColorSequenceKeypoint.new(0.5, lift(g.mid)),
            ColorSequenceKeypoint.new(1, lift(g.bottom)),
        })
        outlineGradient.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.40),
            NumberSequenceKeypoint.new(0.5, 0.50),
            NumberSequenceKeypoint.new(1, 0.60),
        })
        stroke.Color = white
    end
    uiState.paintPanelGradient()
end
onRepaint(function()
    uiState.paintPanelGradient()
end)
do
    -- UI OPACITY (Settings > Theme)
    -- Przezroczyste sa tylko powierzchnie paneli (panel, grupy, wiersze, opcje, popupy) -
    -- przelaczniki, suwaki, ikony i tekst zostaja stale. Dzieki temu przez panele widac tlo UI.
    -- Slider "UI opacity" skaluje ten efekt.
    local GLASS_FLOOR = 0.65
    local PANEL_GLASS_FLOOR = 0.45 -- panele sekcji (GlassPanel) bardziej see-through niz zwykle wiersze
    local function near(a, b)
        return math.abs(a.R - b.R) < 0.004
            and math.abs(a.G - b.G) < 0.004
            and math.abs(a.B - b.B) < 0.004
    end
    -- only panel "surfaces" get see-through; toggles, fills, knobs, text stay solid
    local function isSurface(inst)
        if not inst:IsA("GuiObject") then
            return false
        end
        if inst:GetAttribute("NoGlass") then
            return false
        end
        if inst == frame then
            return true
        end
        local c = inst.BackgroundColor3
        return near(c, COLORS.panel) or near(c, COLORS.row)
            or near(c, COLORS.rowHover) or near(c, COLORS.option)
    end
    local HUD_EXCLUDE = {
        AimFov = true, -- kolo FOV (HUD, nie panel)
        SilentAimPreview = true,
        AimLockLine = true,
        DayBanner = true,
        Notification = true, -- ma wlasne tweeny przezroczystosci
    }
    local function isHud(inst)
        local cur = inst
        while cur and cur ~= gui do
            if HUD_EXCLUDE[cur.Name] then
                return true
            end
            cur = cur.Parent
        end
        return false
    end
    -- OpBase = transparency before scaling, OpApplied = what we wrote.
    -- If something else changed it since (hover tween, fade), take that as the new base.
    local function process(inst, opacity)
        local cur = inst.BackgroundTransparency
        local base = inst:GetAttribute("OpBase")
        local applied = inst:GetAttribute("OpApplied")
        if base == nil or applied == nil or math.abs(cur - applied) > 0.001 then
            base = cur
        end
        local floor = inst:GetAttribute("GlassPanel") and PANEL_GLASS_FLOOR or GLASS_FLOOR
        local scale = math.clamp(opacity or 1, 0, 1) * floor
        local new = base >= 1 and 1 or (1 - (1 - base) * scale)
        inst:SetAttribute("OpBase", base)
        inst:SetAttribute("OpApplied", new)
        inst.BackgroundTransparency = new
    end
    local function handle(inst, opacity)
        if inst:GetAttribute("NoFade") then
            return -- ClickFlash animuje sie wlasnym tweenem; opacity go nie dotyka
        end
        if inst:IsA("GuiObject")
            and not isHud(inst)
            and (inst:GetAttribute("OpBase") ~= nil or isSurface(inst))
        then
            pcall(process, inst, opacity)
        end
    end
    local function applyTree(root, opacity)
        if not root or not root.Parent then
            return
        end
        handle(root, opacity)
        for _, inst in ipairs(root:GetDescendants()) do
            handle(inst, opacity)
        end
    end
    function uiState.applyUiOpacityTree(root)
        applyTree(root, uiState.uiOpacity or 1)
    end
    function uiState.applyUiOpacityElement(inst)
        if inst then
            handle(inst, uiState.uiOpacity or 1)
        end
    end
    local function applyAll()
        local opacity = uiState.uiOpacity or 1
        for _, child in ipairs(gui:GetChildren()) do
            applyTree(child, opacity)
        end
        uiState.applyUiOpacityTree(uiState.lbPanel)
    end
    local pending = false
    function uiState.applyUiOpacity()
        if pending then
            return
        end
        pending = true
        task.defer(function()
            pending = false
            applyAll()
        end)
    end
    -- elementy tworzone pozniej (listy, wiersze, popupy) - batch w jednym task.defer
    local queued = {}
    local flushScheduled = false
    local function queueHandle(inst)
        queued[#queued + 1] = inst
        if flushScheduled then
            return
        end
        flushScheduled = true
        task.defer(function()
            flushScheduled = false
            local list = queued
            queued = {}
            local opacity = uiState.uiOpacity or 1
            for _, obj in ipairs(list) do
                if obj.Parent then
                    handle(obj, opacity)
                end
            end
        end)
    end
    gui.DescendantAdded:Connect(function(inst)
        if inst:IsA("GuiObject") then
            queueHandle(inst)
        end
    end)
    applyAll()
end
-- ====== BACKGROUND IMAGE ======
if uiState.bgEnabled == nil then uiState.bgEnabled = true end
uiState.bgAssetId = uiState.bgAssetId or uiState.BG_DEFAULT_ID
uiState.bgCustom = uiState.bgCustom or {}
do
    -- defaultowe ID nie moga byc na liscie custom (inaczej dublowalyby kafelki)
    for i = #uiState.bgCustom, 1, -1 do
        local v = tostring(uiState.bgCustom[i])
        if v == uiState.BG_DEFAULT_ID or v == uiState.BG_OLD_DEFAULT_ID or v == uiState.BG_LEGACY_OLD_ID then
            table.remove(uiState.bgCustom, i)
        end
    end
end
uiState.bgTransparency = uiState.bgTransparency or 0.7
uiState.bgDim = uiState.bgDim or 0.55
do
    local bgImage = Instance.new("ImageLabel")
    bgImage.Name = "PanelBackground"
    bgImage.Size = UDim2.fromScale(1, 1)
    bgImage.BackgroundTransparency = 1
    bgImage.BorderSizePixel = 0
    bgImage.ScaleType = Enum.ScaleType.Crop
    bgImage.ImageTransparency = uiState.bgTransparency
    bgImage.Active = false
    bgImage.ZIndex = 2
    bgImage:SetAttribute("NoTheme", true)
    bgImage.Parent = frame
    addCorner(bgImage, 12)
    local bgDim = Instance.new("Frame")
    bgDim.Name = "PanelBackgroundDim"
    bgDim.Size = UDim2.fromScale(1, 1)
    bgDim.BackgroundColor3 = Color3.new(0, 0, 0)
    bgDim.BackgroundTransparency = uiState.bgDim
    bgDim.BorderSizePixel = 0
    bgDim.Active = false
    bgDim.ZIndex = 2
    bgDim:SetAttribute("NoTheme", true)
    bgDim.Parent = frame
    addCorner(bgDim, 12)
    function uiState.resolveBgImage(id)
        id = tostring(id or "")
        if id:find("rbxasset") or id:find("http") then return id end
        local url = "rbxassetid://" .. id
        -- id Decala -> prawdziwa tekstura obrazu
        local ok, objs = pcall(function() return game:GetObjects(url) end)
        if ok and type(objs) == "table" and objs[1] then
            local o = objs[1]
            if o:IsA("Decal") or o:IsA("Texture") then
                if o.Texture and o.Texture ~= "" then url = o.Texture end
            elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then
                if o.Image and o.Image ~= "" then url = o.Image end
            end
            pcall(function() o:Destroy() end)
        end
        return url
    end
    uiState.bgResolvedCache = {}
    -- Laduje obraz (ID obrazu albo ID Decala) do ImageLabel/ImageButton.
    -- Najpierw rozwiazuje ID (Decal -> tekstura), potem od razu ustawia Image; nie czeka na
    -- potwierdzenie, bo ukryte UI (np. zakladka Settings) nie raportuje IsLoaded.
    function uiState.loadImageAsync(img, id, done)
        id = tostring(id or "")
        local token = (img:GetAttribute("LoadToken") or 0) + 1
        img:SetAttribute("LoadToken", token)
        task.spawn(function()
            local function current()
                return img:GetAttribute("LoadToken") == token
            end
            local url = uiState.bgResolvedCache[id]
            if not url then
                url = uiState.resolveBgImage(id)
                if not current() then return end
                uiState.bgResolvedCache[id] = url
            end
            img.Image = url
            if img.IsLoaded then
                if done then done(true) end
                return
            end
            local conn
            conn = img:GetPropertyChangedSignal("IsLoaded"):Connect(function()
                if img.IsLoaded then
                    conn:Disconnect()
                    if current() and done then done(true) end
                end
            end)
            task.delay(1.5, function()
                if current() and not img.IsLoaded then
                    if conn and conn.Connected then conn:Disconnect() end
                    if done then done(false) end
                end
            end)
        end)
    end
    -- Szybka zmiana jasnosci / przezroczystosci bez przeladowania obrazu (suwaki).
    function uiState.applyBackgroundLook()
        bgImage.ImageTransparency = uiState.bgTransparency
        bgDim.BackgroundTransparency = uiState.bgDim
        -- Dim musi byc widoczny zawsze, gdy tlo jest wlaczone - inaczej suwak
        -- jasnosci nic nie zmienia, gdy obraz zaladowal sie wolniej niz timeout.
        bgDim.Visible = bgImage.Visible
    end
    function uiState.applyBackground()
        local id = tostring(uiState.bgAssetId or "")
        local on = uiState.bgEnabled and id ~= ""
        bgImage.Visible = on
        bgDim.Visible = on
        bgImage.ImageTransparency = uiState.bgTransparency
        bgDim.BackgroundTransparency = uiState.bgDim
        if not on then return end
        uiState.loadImageAsync(bgImage, id, function(loaded)
            if loaded then
                if uiState.bgSetStatus then uiState.bgSetStatus(nil) end
            elseif uiState.bgSetStatus then
                uiState.bgSetStatus("Background " .. id .. " did not report as loaded - if it stays blank, pick another or Default.")
            end
        end)
    end
    uiState.applyBackground()
end
-- Naglowek sidebara (jak w reference): logo po lewej, a po prawej od niego
-- w dwoch wierszach tytul z wersja (gorny) i handle (dolny).
uiState.headerH = 66
-- Lewy margines naglowka sidebara + wspolrzedne tekstow po prawej stronie logo.
local HEADER_PAD_X = 12
local LOGO_SIZE = 28
local TEXT_X = HEADER_PAD_X + LOGO_SIZE + 10
local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(0, uiState.sidebarCollapsed and uiState.sidebarColW or uiState.sidebarW, 0, uiState.headerH)
titleBar.BackgroundTransparency = 1
titleBar.Active = true
titleBar.ClipsDescendants = true
titleBar.ZIndex = 3
titleBar.Parent = frame
uiState.titleText = "ATROPINE"
local titleLabel
do
    local LOGO_Y = 20
    local TITLE_Y = 16
    local TITLE_H = 24
    local TITLE_SIZE = 16
    local META_Y = 39
    local META_H = 14
    local META_ICON = 13
    local META_GAP = 4
    local META_TEXT_SIZE = 11
    local DISCORD_HANDLE = "gdiceroblox"

    local logoRing = Instance.new("Frame")
    logoRing.Name = "LogoRing"
    logoRing.AnchorPoint = Vector2.new(0, 0)
    logoRing.Position = UDim2.fromOffset(HEADER_PAD_X, LOGO_Y)
    logoRing.Size = UDim2.fromOffset(LOGO_SIZE, LOGO_SIZE)
    logoRing.BackgroundTransparency = 1
    logoRing.BorderSizePixel = 0
    logoRing.ZIndex = 4
    logoRing:SetAttribute("NoTheme", true)
    logoRing.Parent = titleBar
    uiState.logoRing = logoRing
    local logoImage = Instance.new("ImageLabel")
    logoImage.Name = "LogoImage"
    logoImage.AnchorPoint = Vector2.new(0.5, 0.5)
    logoImage.Position = UDim2.fromScale(0.5, 0.5)
    logoImage.Size = UDim2.fromScale(1, 1)
    logoImage.BackgroundTransparency = 1
    logoImage.BorderSizePixel = 0
    logoImage.Image = "rbxthumb://type=Asset&id=92838785687682&w=150&h=150"
    logoImage.ScaleType = Enum.ScaleType.Fit
    logoImage.ZIndex = 5
    logoImage:SetAttribute("NoTheme", true)
    logoImage.Parent = logoRing
    local logoCorner = Instance.new("UICorner")
    logoCorner.CornerRadius = UDim.new(0, 6)
    logoCorner.Parent = logoImage
    uiState.logoImage = logoImage

    -- Tytul: po prawej stronie logo, wyrownany do lewej.
    local titleMeasure = FontKit.measure(uiState.titleText, TITLE_SIZE, FontKit.Bold, Vector2.new(300, 36))
    local titleFallbackW = math.max(40, math.ceil(titleMeasure and titleMeasure.X or 90))
    titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "TitleLabel"
    titleLabel.AnchorPoint = Vector2.new(0, 0)
    titleLabel.Position = UDim2.new(0, TEXT_X, 0, TITLE_Y)
    titleLabel.Size = UDim2.fromOffset(titleFallbackW, TITLE_H)
    titleLabel.AutomaticSize = Enum.AutomaticSize.X
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = uiState.titleText
    titleLabel.FontFace = FontKit.Bold
    titleLabel.TextSize = TITLE_SIZE
    titleLabel.TextColor3 = Color3.new(1, 1, 1) -- kolor daje UIGradient (zalezny od motywu)
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.TextYAlignment = Enum.TextYAlignment.Center
    titleLabel.ZIndex = 4
    titleLabel.Active = false
    titleLabel.Parent = titleBar

    -- Handle: pod tytulem, na tym samym lewym marginesie co tytul.
    local handleMeasure = FontKit.measure(DISCORD_HANDLE, META_TEXT_SIZE, FontKit.Medium, Vector2.new(180, 24))
    local handleFallbackW = math.max(40, math.ceil(handleMeasure and handleMeasure.X or 76))
    local metaRow = Instance.new("Frame")
    metaRow.Name = "CreditsRow"
    metaRow.Position = UDim2.new(0, TEXT_X, 0, META_Y)
    metaRow.Size = UDim2.new(1, -TEXT_X, 0, META_H)
    metaRow.BackgroundTransparency = 1
    metaRow.ZIndex = 4
    metaRow.Active = false
    metaRow.Parent = titleBar
    local metaLayout = Instance.new("UIListLayout")
    metaLayout.FillDirection = Enum.FillDirection.Horizontal
    metaLayout.SortOrder = Enum.SortOrder.LayoutOrder
    metaLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    metaLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    metaLayout.Padding = UDim.new(0, META_GAP)
    metaLayout.Parent = metaRow
    local creditsLabel = Instance.new("TextLabel")
    creditsLabel.Name = "CreditsLabel"
    creditsLabel.LayoutOrder = 1
    creditsLabel.Size = UDim2.fromOffset(handleFallbackW, META_H)
    creditsLabel.AutomaticSize = Enum.AutomaticSize.X
    creditsLabel.BackgroundTransparency = 1
    creditsLabel.Text = DISCORD_HANDLE
    creditsLabel.FontFace = FontKit.Medium
    creditsLabel.TextSize = META_TEXT_SIZE
    creditsLabel.TextColor3 = COLORS.muted:Lerp(COLORS.text, 0.1)
    creditsLabel.TextXAlignment = Enum.TextXAlignment.Left
    creditsLabel.TextYAlignment = Enum.TextYAlignment.Center
    creditsLabel.ZIndex = 5
    creditsLabel.Active = false
    creditsLabel.Parent = metaRow
    local discordSlot = Instance.new("Frame")
    discordSlot.Name = "DiscordSlot"
    discordSlot.LayoutOrder = 2
    discordSlot.Size = UDim2.fromOffset(META_ICON, META_ICON)
    discordSlot.BackgroundTransparency = 1
    discordSlot.Visible = false -- ikona Discord usunieta z naglowka (jest tylko logo miedzy wierszami)
    discordSlot.ZIndex = 5
    discordSlot.Active = false
    discordSlot.Parent = metaRow
    local discordIcon = Instance.new("ImageLabel")
    discordIcon.Name = "DiscordIcon"
    discordIcon.Size = UDim2.fromScale(1, 1)
    discordIcon.BackgroundTransparency = 1
    discordIcon.Image = ""
    discordIcon.ImageColor3 = COLORS.muted:Lerp(COLORS.text, 0.1)
    discordIcon.ScaleType = Enum.ScaleType.Fit
    discordIcon.ZIndex = 5
    discordIcon.Active = false
    discordIcon.Parent = discordSlot
    local discordFallback = Instance.new("TextLabel")
    discordFallback.Name = "DiscordFallback"
    discordFallback.Size = UDim2.fromScale(1, 1)
    discordFallback.BackgroundTransparency = 1
    discordFallback.Text = "D"
    discordFallback.FontFace = FontKit.Bold
    discordFallback.TextSize = 11
    discordFallback.TextColor3 = COLORS.muted:Lerp(COLORS.text, 0.1)
    discordFallback.TextXAlignment = Enum.TextXAlignment.Center
    discordFallback.TextYAlignment = Enum.TextYAlignment.Center
    discordFallback.ZIndex = 5
    discordFallback.Active = false
    discordFallback.Visible = false
    discordFallback.Parent = discordSlot
    uiState.discordIcon = discordIcon
    uiState.discordFallback = discordFallback
    uiState.creditsLabel = creditsLabel
    uiState.applyDiscordIconAsset = function(asset)
        discordIcon.Image = asset or ""
        discordIcon.Visible = false
        discordFallback.Visible = false
    end
end
-- Obrys + animowany gradient tytulu (kolory z aktualnego motywu, odswiezane w onRepaint)
local titleStroke = Instance.new("UIStroke")
titleStroke.Name = "TitleStroke"
titleStroke.Thickness = 1
titleStroke.Transparency = 0.45
titleStroke.Color = Color3.new(1, 1, 1)
titleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
titleStroke.LineJoinMode = Enum.LineJoinMode.Round
titleStroke.Parent = titleLabel
local titleGradient = Instance.new("UIGradient")
titleGradient.Name = "TitleGradient"
titleGradient.Offset = Vector2.new(-0.8, 0)
titleGradient.Parent = titleLabel
local titleStrokeGradient = Instance.new("UIGradient")
titleStrokeGradient.Name = "TitleStrokeGradient"
titleStrokeGradient.Offset = Vector2.new(-0.8, 0)
titleStrokeGradient.Parent = titleStroke
local function paintTitle()
    -- waski jasny pas (0.2-0.8) przesuwany Offsetem: fala przechodzi litera po literze
    local base = COLORS.accent:Lerp(COLORS.panel, 0.15)
    local mid = base:Lerp(COLORS.text, 0.5)
    titleGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, base),
        ColorSequenceKeypoint.new(0.2, base),
        ColorSequenceKeypoint.new(0.34, mid),
        ColorSequenceKeypoint.new(0.44, COLORS.text),
        ColorSequenceKeypoint.new(0.56, COLORS.text),
        ColorSequenceKeypoint.new(0.66, mid),
        ColorSequenceKeypoint.new(0.8, base),
        ColorSequenceKeypoint.new(1, base),
    })
    local dark = COLORS.accent:Lerp(COLORS.panel, 0.6)
    local glow = COLORS.accent:Lerp(COLORS.text, 0.35)
    titleStrokeGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, dark),
        ColorSequenceKeypoint.new(0.2, dark),
        ColorSequenceKeypoint.new(0.5, glow),
        ColorSequenceKeypoint.new(0.8, dark),
        ColorSequenceKeypoint.new(1, dark),
    })
end
paintTitle()
-- Toggle "Title Gradient" (Settings > Configuration): off = zwykly tytul bez gradientu i obrysu.
function uiState.applyTitleGradient()
    local on = uiState.titleGradientEnabled ~= false
    titleGradient.Enabled = on
    titleStrokeGradient.Enabled = on
    titleStroke.Enabled = on
    titleLabel.TextColor3 = on and Color3.new(1, 1, 1) or COLORS.text
    if uiState.applyIslandTitleGradient then
        uiState.applyIslandTitleGradient(on)
    end
end
uiState.applyTitleGradient()
do
    -- Offset +-0.8 = pas wchodzi tuz za lewa krawedz i konczy tuz za prawa, wiec petla nie ma przerwy.
    -- Gradient rozciaga sie na szerokosc napisu (label ma ja ustawiona powyzej), nie na caly pasek.
    local sweep = TweenInfo.new(4.2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1)
    TweenService:Create(titleGradient, sweep, { Offset = Vector2.new(0.8, 0) }):Play()
    TweenService:Create(titleStrokeGradient, sweep, { Offset = Vector2.new(0.8, 0) }):Play()
end
onRepaint(function()
    paintTitle()
    uiState.applyTitleGradient()
    local muted = COLORS.muted:Lerp(COLORS.text, 0.1)
    uiState.creditsLabel.TextColor3 = muted
    uiState.discordIcon.ImageColor3 = muted
    uiState.discordFallback.TextColor3 = muted
end)
-- ====== TOP ISLAND (Configuration > Show Island) ======
-- Chudy, wysrodkowany, kompaktowy panel przy gornej krawedzi ekranu (stala, waska szerokosc).
local islandGui = Instance.new("ScreenGui")
islandGui.Name = "AtropineIsland"
islandGui.ResetOnSpawn = false
islandGui.DisplayOrder = Store.UI_DISPLAY_ORDER
islandGui.IgnoreGuiInset = true
if Store.parentedToContainer and uiContainer then
    local ok = pcall(function()
        islandGui.Parent = uiContainer
    end)
    if not (ok and islandGui.Parent == uiContainer) then
        islandGui.Parent = playerGui
    end
else
    islandGui.Parent = playerGui
end
local islandFrame = Instance.new("Frame")
islandFrame.Name = "Island"
islandFrame.AnchorPoint = Vector2.new(0.5, 0)
islandFrame.Position = UDim2.new(0.5, 0, 0, 8)
islandFrame.Size = UDim2.new(0, 780, 0, 26)
islandFrame.BackgroundColor3 = COLORS.panel
islandFrame.BackgroundTransparency = 0.2
islandFrame.BorderSizePixel = 0
islandFrame.Active = false
islandFrame.ZIndex = 10
islandFrame:SetAttribute("NoTheme", true)
islandFrame:SetAttribute("NoGlass", true)
islandFrame.Parent = islandGui
addCorner(islandFrame, 8, true)
local islandGradient = Instance.new("UIGradient")
islandGradient.Name = "IslandGradient"
islandGradient.Rotation = 135
islandGradient.Parent = islandFrame
local islandStroke = Instance.new("UIStroke")
islandStroke.Name = "IslandStroke"
islandStroke.Thickness = 1
islandStroke.Transparency = 0.45
islandStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
islandStroke.Parent = islandFrame
-- Zawartosc island: po lewej mocny, jasny, pogrubiony tytul "Atropine",
-- dalej statystyki przeniesione ze stopki, oddzielone cienkimi pionowymi liniami.
do
    local content = Instance.new("Frame")
    content.Name = "IslandContent"
    content.AnchorPoint = Vector2.new(0, 0.5)
    content.Position = UDim2.new(0, 8, 0.5, 0)
    content.Size = UDim2.new(1, -16, 1, 0)
    content.BackgroundTransparency = 1
    content.ZIndex = 11
    content.Active = false
    content.Parent = islandFrame
    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.Padding = UDim.new(0, 6)
    layout.Parent = content
    local TITLE_TEXT = "ATROPINE"
    local TITLE_SIZE = 13
    local titleW = math.ceil(
        FontKit.measure(TITLE_TEXT, TITLE_SIZE, FontKit.Bold, Vector2.new(200, 40)).X
    ) + 4
    local title = Instance.new("TextLabel")
    title.Name = "IslandTitle"
    title.LayoutOrder = 1
    title.Size = UDim2.new(0, titleW, 1, 0)
    title.BackgroundTransparency = 1
    title.FontFace = FontKit.Bold
    title.TextSize = TITLE_SIZE
    title.Text = TITLE_TEXT
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextYAlignment = Enum.TextYAlignment.Center
    title.ZIndex = 12
    title.Active = false
    title.Parent = content
    -- Gradient na tytule islandu - ten sam styl i animacja co w glownym "ATROPINE".
    local titleGradient = Instance.new("UIGradient")
    titleGradient.Name = "IslandTitleGradient"
    titleGradient.Offset = Vector2.new(-0.8, 0)
    titleGradient.Parent = title
    uiState.applyIslandTitleGradient = function(on)
        titleGradient.Enabled = on
        title.TextColor3 = on and Color3.new(1, 1, 1) or COLORS.text
    end
    do
        local sweep = TweenInfo.new(4.2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1)
        TweenService:Create(titleGradient, sweep, { Offset = Vector2.new(0.8, 0) }):Play()
    end
    uiState.islandContent = content
    uiState.islandTitle = title
    uiState.islandTitleWidth = titleW
    uiState.islandTitleGradient = titleGradient
    uiState.islandDividers = {}
    local function newDivider(parent)
        local line = Instance.new("Frame")
        line.Name = "IslandDivider"
        line.BackgroundColor3 = COLORS.border
        line.BorderSizePixel = 0
        line.ZIndex = 12
        line.Active = false
        line.Parent = parent
        table.insert(uiState.islandDividers, line)
        return line
    end
    -- cienka pionowa linia miedzy tytulem a statystykami
    local titleDivider = newDivider(content)
    titleDivider.LayoutOrder = 2
    titleDivider.Size = UDim2.new(0, 1, 0, 14)
    -- Kontener statystyk: wypelnia reszte szerokosci islandu po prawej stronie tytulu.
    local statsHolder = Instance.new("Frame")
    statsHolder.Name = "IslandStats"
    statsHolder.LayoutOrder = 3
    statsHolder.Size = UDim2.new(1, -(titleW + 6 + 1 + 6), 1, 0)
    statsHolder.BackgroundTransparency = 1
    statsHolder.ZIndex = 11
    statsHolder.Active = false
    statsHolder.Parent = content
    uiState.islandStats = statsHolder
    -- cienkie linie miedzy kolumnami statystyk (rowne udzialy szerokosci)
    uiState.addIslandColumnDivider = function(xScale)
        local line = newDivider(statsHolder)
        line.AnchorPoint = Vector2.new(0.5, 0.5)
        line.Position = UDim2.new(xScale, 0, 0.5, 0)
        line.Size = UDim2.new(0, 1, 0, 14)
        return line
    end
end
local function paintIsland()
    local g = uiState.getPanelGradient()
    islandGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, g.top),
        ColorSequenceKeypoint.new(0.5, g.mid),
        ColorSequenceKeypoint.new(1, g.bottom),
    })
    islandFrame.BackgroundColor3 = g.mid
    -- Obrys prawie jak tlo, tylko odrobine jasniejszy.
    islandStroke.Color = g.mid:Lerp(Color3.new(1, 1, 1), 0.09)
    if uiState.islandTitleGradient then
        -- Kolory gradientu tytulu takie same jak w glownym "ATROPINE" (paintTitle).
        local base = COLORS.accent:Lerp(COLORS.panel, 0.15)
        local mid = base:Lerp(COLORS.text, 0.5)
        uiState.islandTitleGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, base),
            ColorSequenceKeypoint.new(0.2, base),
            ColorSequenceKeypoint.new(0.34, mid),
            ColorSequenceKeypoint.new(0.44, COLORS.text),
            ColorSequenceKeypoint.new(0.56, COLORS.text),
            ColorSequenceKeypoint.new(0.66, mid),
            ColorSequenceKeypoint.new(0.8, base),
            ColorSequenceKeypoint.new(1, base),
        })
    end
    if uiState.applyIslandTitleGradient then
        uiState.applyIslandTitleGradient(uiState.titleGradientEnabled ~= false)
    end
    for _, line in ipairs(uiState.islandDividers or {}) do
        -- Bardzo cienka, delikatnie widoczna linia.
        line.BackgroundColor3 = COLORS.text:Lerp(g.mid, 0.72)
    end
end
paintIsland()
onRepaint(paintIsland)
function uiState.applyIslandVisibility()
    -- "Always show island" ON: widoczny tez przy zminimalizowanym Atropine.
    -- OFF: widoczny tylko gdy Atropine nie jest zminimalizowane.
    local always = uiState.showIsland == true
    islandFrame.Visible = always or not (uiState.uiHidden == true)
    islandGui.Enabled = true
end
uiState.applyIslandVisibility()
local activeTab = "Home"
uiState.content = Instance.new("Frame")
uiState.content.Name = "Content"
uiState.content.AnchorPoint = Vector2.new(1, 0)
uiState.content.Position = UDim2.new(1, 0, 0, 0)
uiState.content.Size = UDim2.new(0, uiState.contentWidth, 1, -uiState.statsH)
uiState.content.BackgroundTransparency = 1
uiState.content.ZIndex = 3
uiState.content.Parent = frame
-- Sidebar obejmuje cala wysokosc panelu, a linia separatora ma 12 px marginesu u gory
-- i tyle samo przerwy nad linia stopki (nie wchodzi w nia).
-- Zawartosc sidebara (zakladki, przyciski) zostaje ponizej naglowka i nad stopka jak wczesniej.
local tabsRow = Instance.new("Frame")
tabsRow.Name = "Sidebar"
tabsRow.Position = UDim2.fromOffset(0, 0)
tabsRow.Size = UDim2.new(0, uiState.sidebarCollapsed and uiState.sidebarColW or uiState.sidebarW, 1, 0)
tabsRow.BackgroundTransparency = 1
tabsRow.ClipsDescendants = true
tabsRow.ZIndex = 3
tabsRow.Parent = frame
-- Ciemne, stale tlo sidebara (nad obrazem tla UI). Zaokraglony tylko lewy gorny rog;
-- prawy i dolny brzeg sa przyciete przez przezroczysty kontener.
local sidebarBgClip = Instance.new("Frame")
sidebarBgClip.Name = "SidebarBackgroundClip"
sidebarBgClip.Position = UDim2.fromOffset(0, 0)
sidebarBgClip.Size = UDim2.new(1, 0, 1, -uiState.statsH)
sidebarBgClip.BackgroundTransparency = 1
sidebarBgClip.BorderSizePixel = 0
sidebarBgClip.ClipsDescendants = true
sidebarBgClip.ZIndex = 3
sidebarBgClip.Active = false
sidebarBgClip.Parent = tabsRow
local sidebarBg = Instance.new("Frame")
sidebarBg.Name = "SidebarBackground"
sidebarBg.Position = UDim2.fromOffset(0, 0)
sidebarBg.Size = UDim2.new(1, 64, 1, 64)
sidebarBg.BorderSizePixel = 0
sidebarBg.ZIndex = 3
sidebarBg.Active = false
sidebarBg:SetAttribute("NoTheme", true)
sidebarBg:SetAttribute("NoGlass", true)
sidebarBg.Parent = sidebarBgClip
addCorner(sidebarBg, 12)
local function paintSidebarBg()
    -- Neutralny ciemny odcien (bez niebieskiego): szarosc liczona z koloru wierszy motywu.
    local base = COLORS.row
    local lum = base.R * 0.299 + base.G * 0.587 + base.B * 0.114
    local v = math.clamp(lum * 0.62, 0.015, 0.12)
    sidebarBg.BackgroundColor3 = Color3.new(v, v, v)
end
paintSidebarBg()
onRepaint(paintSidebarBg)
local sidebarBody = Instance.new("Frame")
sidebarBody.Name = "SidebarBody"
sidebarBody.Position = UDim2.fromOffset(0, uiState.headerH)
sidebarBody.Size = UDim2.new(1, 0, 1, -uiState.headerH - uiState.statsH)
sidebarBody.BackgroundTransparency = 1
sidebarBody.ClipsDescendants = true
sidebarBody.ZIndex = 3
sidebarBody.Parent = tabsRow
uiState.tabActiveText = uiState.contrastText(COLORS.panel)
-- Statystyki przeniesione ze stopki do top island: Next Day / Alive / Time / Keys.
-- Kazda pozycja oddzielona bardzo cienka pionowa linia (ze spacingiem od gory i dolu).
;(function()
    local Workspace = game:GetService("Workspace")
    local statsHolder = uiState.islandStats
    local COLUMNS = 8 -- Next Day, Alive, Time, Keys, Country, Ping, FPS, Expires
    -- Szersza kolumna dla "Expires:" (data YYYY-MM-DD), reszta po rowno.
    local COLUMN_WEIGHTS = { 1, 1, 1, 1, 1, 1, 1, 2.10 }
    local COLUMN_POS, COLUMN_SIZE = {}, {}
    local COLUMN_WEIGHT_TOTAL = 0
    for _, weight in ipairs(COLUMN_WEIGHTS) do
        COLUMN_WEIGHT_TOTAL += weight
    end
    do
        local acc = 0
        for i, weight in ipairs(COLUMN_WEIGHTS) do
            COLUMN_POS[i] = acc / COLUMN_WEIGHT_TOTAL
            COLUMN_SIZE[i] = weight / COLUMN_WEIGHT_TOTAL
            acc += weight
        end
    end
    local function makeLabel(column)
        local label = Instance.new("TextLabel")
        label.Position = UDim2.new(COLUMN_POS[column], 0, 0, 0)
        label.Size = UDim2.new(COLUMN_SIZE[column], 0, 1, 0)
        label.BackgroundTransparency = 1
        label.FontFace = FontKit.Medium
        label.TextSize = 12
        label.TextColor3 = COLORS.muted
        label.TextXAlignment = Enum.TextXAlignment.Center
        label.TextYAlignment = Enum.TextYAlignment.Center
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.RichText = true
        label.ZIndex = 12
        label.Active = false
        label.Parent = statsHolder
        return label
    end

    -- Kolumny z ikonkami zamiast podpisow (Next Day / Alive / Time / Keys / Country / Ping).
    -- PNG-i sa ladowane pozniej (loadIconAssets), wiec do tego czasu dziala
    -- tekstowy zapas; uiState.applyIslandIconAssets przelacza tryb z ikonami.
    local function makeIconLabel(column, name)
        local cell = Instance.new("Frame")
        cell.Name = "Island" .. name
        cell.Position = UDim2.new(COLUMN_POS[column], 0, 0, 0)
        cell.Size = UDim2.new(COLUMN_SIZE[column], 0, 1, 0)
        cell.BackgroundTransparency = 1
        cell.ZIndex = 12
        cell.Active = false
        cell.Parent = statsHolder
        local layout = Instance.new("UIListLayout")
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        layout.VerticalAlignment = Enum.VerticalAlignment.Center
        layout.Padding = UDim.new(0, 3)
        local icon = Instance.new("ImageLabel")
        icon.Name = "Icon"
        icon.LayoutOrder = 1
        icon.Size = UDim2.fromOffset(14, 14)
        icon.BackgroundTransparency = 1
        icon.BorderSizePixel = 0
        icon.Image = ""
        icon.ImageColor3 = COLORS.muted
        icon.ScaleType = Enum.ScaleType.Fit
        icon.Visible = false
        icon.ZIndex = 13
        icon.Active = false
        icon.Parent = cell
        local label = Instance.new("TextLabel")
        label.Name = "Text"
        label.LayoutOrder = 2
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.FontFace = FontKit.Medium
        label.TextSize = 12
        label.TextColor3 = COLORS.muted
        label.TextXAlignment = Enum.TextXAlignment.Center
        label.TextYAlignment = Enum.TextYAlignment.Center
        label.TextTruncate = Enum.TextTruncate.AtEnd
        label.RichText = true
        label.ZIndex = 12
        label.Active = false
        label.Parent = cell
        return { cell = cell, layout = layout, icon = icon, label = label }
    end

    local dayCol = makeIconLabel(1, "Day")
    local aliveCol = makeIconLabel(2, "Alive")
    local timeCol = makeIconLabel(3, "Time")
    local keysCol = makeIconLabel(4, "Keys")
    local countryCol = makeIconLabel(5, "Country")
    local pingCol = makeIconLabel(6, "Ping")
    local fpsLabel = makeLabel(7)
    local expiryLabel = makeLabel(8)

    local dayLabel = dayCol.label
    local aliveLabel = aliveCol.label
    local timeLabel = timeCol.label
    local keysLabel = keysCol.label
    local countryLabel = countryCol.label
    local pingLabel = pingCol.label
    local ICON_COLUMNS = {
        { col = dayCol, key = "DayNight" },
        { col = aliveCol, key = "Player" },
        { col = timeCol, key = "Clock" },
        { col = keysCol, key = "Key" },
        { col = countryCol, key = "Globe" },
        { col = pingCol, key = "Cloud" },
    }
    local COLUMN_ENTRIES = {
        { label = dayLabel, iconCol = dayCol },
        { label = aliveLabel, iconCol = aliveCol },
        { label = timeLabel, iconCol = timeCol },
        { label = keysLabel, iconCol = keysCol },
        { label = countryLabel, iconCol = countryCol },
        { label = pingLabel, iconCol = pingCol },
        { label = fpsLabel },
        { label = expiryLabel },
    }
    -- bardzo cienkie linie oddzielajace kolumny (spacing od gory i dolu)
    local columnDividers = {}
    for i = 1, COLUMNS - 1 do
        columnDividers[i] = uiState.addIslandColumnDivider(COLUMN_POS[i + 1])
    end

    dayLabel.Text = ""
    aliveLabel.Text = "Alive: —"
    timeLabel.Text = "Time: —"
    keysLabel.Text = "Keys: —"
    countryLabel.Text = "Country: —"
    pingLabel.Text = "Ping: —"
    fpsLabel.Text = "FPS: —"
    expiryLabel.Text = "Expires: —"

    local function colored(title, value)
        local valueText = '<font color="#' .. COLORS.accent:ToHex() .. '"><b>' .. value .. '</b></font>'
        if title == "" then
            return valueText
        end
        return title .. ' ' .. valueText
    end

    -- Auto-szerokosc islandu: kazda kolumna dostaje tyle miejsca, ile potrzebuje
    -- jej aktualny tekst (np. dluzsza nazwa kraju), a reszta zostaje przy
    -- bazowych proporcjach. Minimalna szerokosc islandu to 780 px.
    local ISLAND_MIN_WIDTH = 780
    local ISLAND_SIDE_PADDING = 16
    local islandMeasureCache = {}
    local function stripIslandRichText(text)
        local plain = tostring(text or ""):gsub("<[^>]->", "")
        plain = plain:gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&amp;", "&")
        return plain
    end
    local function measureIslandText(plain)
        if plain == "" then
            return 0
        end
        local ok, bounds = pcall(FontKit.measure, plain, 12, FontKit.SemiBold, Vector2.new(2000, 40))
        if ok and bounds and bounds.X then
            return bounds.X
        end
        return #plain * 7
    end
    local function resizeIsland()
        local titleW = uiState.islandTitleWidth or 72
        local metaW = titleW + 6 + 1 + 6 -- tytul + padding + divider + padding
        local baseStatsW = math.max(1, ISLAND_MIN_WIDTH - ISLAND_SIDE_PADDING - metaW)
        local widths = {}
        local totalW = 0
        for i, entry in ipairs(COLUMN_ENTRIES) do
            local weight = COLUMN_WEIGHTS[i] or 1
            local baseW = baseStatsW * weight / COLUMN_WEIGHT_TOTAL
            local iconVisible = entry.iconCol ~= nil and entry.iconCol.icon.Visible == true
            local iconW = 0
            if iconVisible then
                iconW = entry.iconCol.icon.Size.X.Offset + 3
            end
            local plain = stripIslandRichText(entry.label.Text)
            local cache = islandMeasureCache[i]
            local textW
            if cache and cache.plain == plain and cache.iconW == iconW then
                textW = cache.textW
            else
                textW = measureIslandText(plain)
                islandMeasureCache[i] = { plain = plain, iconW = iconW, textW = textW }
            end
            local requiredW = math.ceil(textW + iconW) + 10
            widths[i] = math.max(baseW, requiredW)
            totalW += widths[i]
        end
        local x = 0
        for i, entry in ipairs(COLUMN_ENTRIES) do
            local w = widths[i]
            local target = entry.iconCol and entry.iconCol.cell or entry.label
            target.Position = UDim2.new(0, x, 0, 0)
            target.Size = UDim2.new(0, w, 1, 0)
            x += w
            if columnDividers[i] then
                columnDividers[i].Position = UDim2.new(0, x, 0.5, 0)
            end
        end
        statsHolder.Size = UDim2.new(0, totalW, 1, 0)
        islandFrame.Size = UDim2.new(0, totalW + ISLAND_SIDE_PADDING + metaW, 0, 26)
    end
    local islandResizeQueued = false
    local islandResizeRunning = false
    local function requestIslandResize()
        islandResizeQueued = true
        if islandResizeRunning then
            return
        end
        islandResizeRunning = true
        task.spawn(function()
            task.wait()
            while islandResizeQueued do
                islandResizeQueued = false
                local ok, err = pcall(resizeIsland)
                if not ok then
                    warn("[Atropine] Island resize error:", err)
                end
            end
            islandResizeRunning = false
        end)
    end

    -- Seconds left until the next day, or nil if the attributes are not set yet.
    local function getTimeToNextDay()
        local dayStartedAt = Workspace:GetAttribute("DayStartedAt")
        local dayLength = Workspace:GetAttribute("DayLengthSeconds")
        if type(dayStartedAt) ~= "number" or type(dayLength) ~= "number" then
            return nil
        end
        local remaining = dayLength - (Workspace:GetServerTimeNow() - dayStartedAt)
        return math.max(remaining, 0)
    end
    local function formatTime(seconds)
        seconds = math.ceil(seconds)
        return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
    end

    -- Workspace.<name> can be an attribute or a ValueBase child.
    local function getWorkspaceValue(name)
        local value = Workspace:GetAttribute(name)
        if value == nil then
            local child = Workspace:FindFirstChild(name)
            if child then
                local ok, v = pcall(function() return child.Value end)
                value = ok and v or nil
            end
        end
        if value == nil or tostring(value) == "" then
            return nil
        end
        return tostring(value)
    end

    local lastDayText, lastTimeText
    -- Next Day: refreshed every second.
    local function renderMain()
        local remaining = getTimeToNextDay()
        local matchDay = tonumber(getWorkspaceValue("MatchDay"))
        local withIcon = dayCol.icon.Visible
        local dayText
        if not matchDay and not remaining then
            -- brak danych o dniu: nie pokazujemy "Next Day (-)"
            dayText = withIcon and colored("", "—") or ""
        else
            local nextDay = matchDay and tostring(matchDay + 1) or "—"
            local timeText = remaining and formatTime(remaining) or "—"
            if withIcon then
                -- Ikona zastepuje napis "Next Day"; zostaje numer dnia i odliczanie.
                dayText = colored("", "(" .. nextDay .. ") " .. timeText)
            else
                dayText = colored("Next Day (" .. nextDay .. ")", timeText)
            end
        end
        if dayText ~= lastDayText then
            lastDayText = dayText
            dayLabel.Text = dayText
            requestIslandResize()
        end
    end
    -- Keys: liczba kluczy z HUD Hunt (PlayerGui.ServerIdHUD.HuntLane40.Hunt40.Total).
    -- Ten sam styl kolorow co Alive/Time (etykieta + wartosc w kolorze akcentu).
    local function escapeRich(s)
        s = tostring(s)
        s = s:gsub("&", "&amp;")
        s = s:gsub("<", "&lt;")
        s = s:gsub(">", "&gt;")
        return s
    end
    -- Data wygasniecia klucza: ladowana tylko raz z globalnej zmiennej JD_EXPIRES_AT.
    do
        local expiryValue = "Lifetime"
        local expiresAt = JD_EXPIRES_AT
        local timestamp
        if type(expiresAt) == "number" then
            timestamp = expiresAt
        elseif type(expiresAt) == "string" then
            timestamp = tonumber(expiresAt)
        end
        if timestamp and timestamp > 0 then
            local ok, formatted = pcall(os.date, "%Y-%m-%d", timestamp)
            if ok and formatted then
                expiryValue = formatted
            end
        end
        expiryLabel.Text = colored("Expires:", escapeRich(expiryValue))
    end
    local function readKeysValue()
        local ok, text = pcall(function()
            local gui = player and player:FindFirstChild("PlayerGui")
            if not gui then
                return nil
            end
            local hud = gui:FindFirstChild("ServerIdHUD")
            if not hud then
                return nil
            end
            local lane = hud:FindFirstChild("HuntLane40")
            if not lane then
                return nil
            end
            local hunt = lane:FindFirstChild("Hunt40")
            if not hunt then
                return nil
            end
            local total = hunt:FindFirstChild("Total")
            if not total then
                return nil
            end
            local okText, value = pcall(function()
                return total.Text
            end)
            if okText and value ~= nil then
                return value
            end
            local okLower, lowerValue = pcall(function()
                return total.text
            end)
            if okLower and lowerValue ~= nil then
                return lowerValue
            end
            local okAttr, attr = pcall(function()
                return total:GetAttribute("text")
            end)
            if okAttr then
                return attr
            end
            return nil
        end)
        if not ok or text == nil then
            return nil
        end
        local s = tostring(text)
        if s == "" then
            return nil
        end
        return s
    end
    local lastKeysText
    local function renderKeys()
        local value = readKeysValue()
        local title = keysCol.icon.Visible and "" or "Keys:"
        local text = colored(title, escapeRich(value or "—"))
        if text ~= lastKeysText then
            lastKeysText = text
            keysLabel.Text = text
            requestIslandResize()
        end
    end
    -- Time: refreshed every 5 seconds. DistributedGameTime is in seconds; show whole minutes.
    local function renderTime()
        local minutes = math.floor(Workspace.DistributedGameTime / 60)
        local title = timeCol.icon.Visible and "" or "Time:"
        local timeText = colored(title, minutes .. " min")
        if timeText ~= lastTimeText then
            lastTimeText = timeText
            timeLabel.Text = timeText
            requestIslandResize()
        end
    end
    local lastAliveText
    -- Alive: liczba zywych graczy / sklad rundy z atrybutow Workspace (eventowo).
    local function renderAlive()
        local alive = getWorkspaceValue("AliveCount")
        local roster = getWorkspaceValue("MatchStartRoster")
        local body = (alive or "—") .. "/" .. (roster or "—")
        local title = aliveCol.icon.Visible and "" or "Alive:"
        local text = colored(title, body)
        if text ~= lastAliveText then
            lastAliveText = text
            aliveLabel.Text = text
            requestIslandResize()
        end
    end
    -- Country: jednorazowy reverse geocode z MatchServerLon / MatchServerLat.
    -- Brak odswiezania w trakcie gry - pobierane tylko raz na starcie.
    local geoCountry
    local lastCountryText
    local function renderGeo()
        local title = countryCol.icon.Visible and "" or "Country:"
        local countryText = colored(title, escapeRich(geoCountry or "—"))
        if countryText ~= lastCountryText then
            lastCountryText = countryText
            countryLabel.Text = countryText
            requestIslandResize()
        end
    end
    local refreshPing
    uiState.applyIslandIconAssets = function(assets)
        assets = assets or {}
        for _, entry in ipairs(ICON_COLUMNS) do
            local col = entry.col
            local asset = assets[entry.key]
            local withIcon = asset ~= nil
            col.icon.Image = asset or ""
            col.icon.Visible = withIcon
            col.layout.Parent = withIcon and col.cell or nil
            if withIcon then
                col.label.AutomaticSize = Enum.AutomaticSize.X
                col.label.Size = UDim2.new(0, 0, 1, 0)
                col.label.TextXAlignment = Enum.TextXAlignment.Left
            else
                col.label.AutomaticSize = Enum.AutomaticSize.None
                col.label.Size = UDim2.new(1, 0, 1, 0)
                col.label.TextXAlignment = Enum.TextXAlignment.Center
            end
        end
        lastDayText, lastTimeText, lastKeysText, lastAliveText = nil, nil, nil, nil
        lastCountryText = nil
        renderMain()
        renderAlive()
        renderTime()
        renderKeys()
        renderGeo()
        if refreshPing then
            refreshPing()
        end
    end
    local function fetchGeoOnce()
        local lon = Workspace:GetAttribute("MatchServerLon")
        local lat = Workspace:GetAttribute("MatchServerLat")
        if not lon or not lat then
            return false -- jeszcze brak wspolrzednych; sprobujemy przy nastepnym sprawdzeniu
        end
        local url = string.format(
            "https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=%s&lon=%s&zoom=10&addressdetails=1",
            tostring(lat),
            tostring(lon)
        )
        local requestFn = request or http_request
        local okReq, response = pcall(function()
            return requestFn({
                Url = url,
                Method = "GET",
                Headers = {
                    ["Accept"] = "application/json",
                },
            })
        end)
        -- Kazda proba (z wynikiem lub bez) konczy proces - nie ponawiamy.
        if not okReq or type(response) ~= "table" then
            return true
        end
        if response.StatusCode ~= 200 or not response.Body then
            warn("[Atropine] Geo request failed:", response.StatusCode, response.Body)
            return true
        end
        local okDecode, data = pcall(function()
            return game:GetService("HttpService"):JSONDecode(response.Body)
        end)
        if not okDecode or type(data) ~= "table" then
            return true
        end
        local address = data.address or {}
        geoCountry = address.country or "Unknown"
        renderGeo()
        return true
    end
    onRepaint(function()
        for _, entry in ipairs(ICON_COLUMNS) do
            entry.col.label.TextColor3 = COLORS.muted
            entry.col.icon.ImageColor3 = COLORS.muted
        end
        fpsLabel.TextColor3 = COLORS.muted
        expiryLabel.TextColor3 = COLORS.muted
        lastDayText, lastTimeText, lastKeysText, lastAliveText = nil, nil, nil, nil
        lastCountryText = nil
        renderMain()
        renderAlive()
        renderTime()
        renderKeys()
        renderGeo()
    end)
    renderMain()
    renderAlive()
    renderTime()
    renderKeys()
    renderGeo()
    local aliveConns = {
        Workspace:GetAttributeChangedSignal("AliveCount"):Connect(renderAlive),
        Workspace:GetAttributeChangedSignal("MatchStartRoster"):Connect(renderAlive),
    }

    local running = true
    task.spawn(function()
        -- Czeka na wspolrzedne serwera (do ~30 s), potem wykonuje JEDEN request.
        local timeoutAt = os.clock() + 30
        while running do
            if fetchGeoOnce() then
                break
            end
            if os.clock() >= timeoutAt then
                break
            end
            task.wait(0.5)
        end
    end)
    task.spawn(function()
        while running do
            renderMain()
            task.wait(1)
        end
    end)
    task.spawn(function()
        while running do
            renderTime()
            task.wait(5)
        end
    end)
    task.spawn(function()
        while running do
            renderKeys()
            task.wait(0.25)
        end
    end)
    -- Ping / FPS: przeniesione z panelu Atropine do islandu (kolumna Ping/FPS).
    -- Kolory wedlug wartosci: ping w ms (mniej = lepiej), FPS (wiecej = lepiej).
    -- Zamiast zieleni/czerwieni: odcienie koloru akcentu (dobry = przyciemniony,
    -- ostrzezenie = bazowy, zly = rozjasniony).
    do
        local PING_GOOD_MS, PING_WARN_MS = 80, 150
        local FPS_GOOD, FPS_WARN = 50, 30
        local WHITE = Color3.new(1, 1, 1)
        local function goodColor()
            return COLORS.accent:Lerp(COLORS.panel, 0.32)
        end
        local function warnColor()
            return COLORS.accent
        end
        local function badColor()
            return COLORS.accent:Lerp(WHITE, 0.45)
        end
        local function pingColor(ping)
            if ping <= PING_GOOD_MS then
                return goodColor()
            elseif ping <= PING_WARN_MS then
                return warnColor()
            end
            return badColor()
        end
        local function fpsColor(fps)
            if fps >= FPS_GOOD then
                return goodColor()
            elseif fps >= FPS_WARN then
                return warnColor()
            end
            return badColor()
        end
        local lastPing, lastFps
        local function paintPingFps()
            local ping = lastPing or 0
            local fps = lastFps or 0
            local pingPrefix = pingCol.icon.Visible and "" or "Ping: "
            pingLabel.Text = pingPrefix .. string.format(
                '<font color="#%s"><b>%dms</b></font>',
                pingColor(ping):ToHex(), ping
            )
            fpsLabel.Text = string.format(
                'FPS: <font color="#%s"><b>%d</b></font>',
                fpsColor(fps):ToHex(), fps
            )
            requestIslandResize()
        end
        refreshPing = paintPingFps
        paintPingFps()
        onRepaint(paintPingFps)
        local Stats = game:GetService("Stats")
        local function readPing()
            local ok, ping = pcall(function()
                return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
            end)
            if ok and type(ping) == "number" then
                return math.floor(ping + 0.5)
            end
            local okNet, netPing = pcall(function()
                return player:GetNetworkPing()
            end)
            if okNet and type(netPing) == "number" then
                return math.floor(netPing * 1000 + 0.5)
            end
            return 0
        end
        local frames, windowStart = 0, os.clock()
        local pingConn = RunService.RenderStepped:Connect(function()
            if not running then
                return
            end
            frames += 1
            local now = os.clock()
            local elapsed = now - windowStart
            if elapsed >= 1.5 then
                local fps = math.floor(frames / elapsed + 0.5)
                frames = 0
                windowStart = now
                lastPing = readPing()
                lastFps = fps
                paintPingFps()
            end
        end)
        table.insert(aliveConns, pingConn)
    end
    -- Day banner: od 00:05 do konca dnia na srodku ekranu jest "Day N" z odliczaniem 00:05 -> 00:00.
    -- Gdy Next Day uderzy 00:00, kolor fontu sie zmienia i baner zostaje jeszcze na 1 s.
    local BANNER_START = 5       -- od ilu sekund przed koncem dnia pokazujemy baner
    local BANNER_FADE_IN, BANNER_HOLD, BANNER_FADE_OUT = 0.2, 1, 0.25
    local bannerGroup = Instance.new("CanvasGroup")
    bannerGroup.Name = "DayBanner"
    bannerGroup.AnchorPoint = Vector2.new(0.5, 0.5)
    bannerGroup.Position = UDim2.fromScale(0.5, 0.4)
    bannerGroup.Size = UDim2.fromOffset(320, 96)
    bannerGroup.BackgroundTransparency = 1
    bannerGroup.GroupTransparency = 1
    bannerGroup.Visible = false
    bannerGroup.ZIndex = 200
    bannerGroup.Parent = gui
    local bannerScale = Instance.new("UIScale")
    bannerScale.Parent = bannerGroup
    local function makeBannerText(y, height, size, font)
        local text = Instance.new("TextLabel")
        text.AnchorPoint = Vector2.new(0.5, 0)
        text.Position = UDim2.new(0.5, 0, 0, y)
        text.Size = UDim2.new(1, 0, 0, height)
        text.BackgroundTransparency = 1
        text.FontFace = font
        text.TextSize = size
        text.TextColor3 = COLORS.text
        text.ZIndex = 201
        text.Parent = bannerGroup
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.new(0, 0, 0)
        stroke.Transparency = 0.5
        stroke.Thickness = 1.5
        stroke.Parent = text
        return text
    end
    local bannerDay = makeBannerText(0, 50, 40, FontKit.Bold)
    local bannerTimer = makeBannerText(52, 40, 30, FontKit.Medium)
    local bannerRun = 0
    local function showDayBanner(day, remaining)
        bannerRun += 1
        bannerDay.Text = day and ("Day " .. day) or "Day"
        bannerTimer.Text = formatTime(remaining)
        bannerDay.TextColor3 = COLORS.text
        bannerTimer.TextColor3 = COLORS.text
        bannerGroup.GroupTransparency = 1
        bannerScale.Scale = uiState.uiFactor()
        bannerGroup.Visible = true
        local fadeIn = TweenInfo.new(BANNER_FADE_IN, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(bannerGroup, fadeIn, { GroupTransparency = 0 }):Play()
    end
    -- 00:00: zmiana koloru fontu, zostaje na ekranie BANNER_HOLD sekund, potem znika.
    local function finishDayBanner(onDone)
        bannerRun += 1
        local this = bannerRun
        bannerTimer.Text = "00:00"
        local recolor = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(bannerDay, recolor, { TextColor3 = COLORS.accent }):Play()
        TweenService:Create(bannerTimer, recolor, { TextColor3 = COLORS.accent }):Play()
        task.spawn(function()
            task.wait(BANNER_HOLD)
            if this ~= bannerRun or not running then return end
            local fadeOut = TweenInfo.new(BANNER_FADE_OUT, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            TweenService:Create(bannerGroup, fadeOut, { GroupTransparency = 1 }):Play()
            task.wait(BANNER_FADE_OUT)
            if this == bannerRun then
                bannerGroup.Visible = false
            end
            onDone()
        end)
    end
    task.spawn(function()
        local active, finishing = false, false
        local startedDayStart, lastShownDayStart
        local shownText
        while running do
            local remaining = getTimeToNextDay()
            local dayStart = Workspace:GetAttribute("DayStartedAt")
            if uiState.nextDayAnimation == false then
                -- animacja wylaczona w Settings: chowamy baner i nic nie startujemy
                if active or bannerGroup.Visible then
                    bannerRun += 1
                    bannerGroup.Visible = false
                    active, finishing = false, false
                end
            elseif not active then
                if remaining and remaining > 0 and remaining <= BANNER_START and dayStart ~= lastShownDayStart then
                    local matchDay = tonumber(getWorkspaceValue("MatchDay"))
                    active, finishing = true, false
                    startedDayStart = dayStart
                    lastShownDayStart = dayStart
                    shownText = formatTime(remaining)
                    showDayBanner(matchDay and (matchDay + 1) or nil, remaining)
                end
            elseif not finishing then
                local ended = not remaining or remaining <= 0 or dayStart ~= startedDayStart
                if ended then
                    finishing = true
                    finishDayBanner(function()
                        active, finishing = false, false
                    end)
                else
                    local text = formatTime(remaining)
                    if text ~= shownText then
                        shownText = text
                        bannerTimer.Text = text
                    end
                end
            end
            task.wait(0.05)
        end
    end)
    function uiState.statsUnload()
        running = false
        for _, connection in ipairs(aliveConns) do
            connection:Disconnect()
        end
        table.clear(aliveConns)
        bannerGroup:Destroy()
    end
end)()
do
    local PILL_SLIDE = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local TAB_STEP = 32 + 4           local TAB_TOP = 7
    local pill = Instance.new("Frame")
    pill.Name = "TabPill"
    pill.Position = UDim2.new(0, 6, 0, TAB_TOP) -- Home jest teraz pierwszy
pill.Size = UDim2.new(1, -12, 0, 32)     pill.BackgroundColor3 = Color3.new(1, 1, 1)     pill.BorderSizePixel = 0
    pill.Active = false
    pill.ZIndex = 3
    pill:SetAttribute("NoTheme", true)
    pill.Parent = sidebarBody
    addCorner(pill, 10)
    -- identyczny wyglad jak panele (Config Manager, grupy): COLORS.row + addDepth
    pill.BackgroundTransparency = 0
    addDepth(pill)
    -- cienki, zaokraglony pasek akcentu po lewej stronie aktywnej zakladki
    local accentBar = Instance.new("Frame")
    accentBar.Name = "AccentBar"
    accentBar.AnchorPoint = Vector2.new(0, 0.5)
    accentBar.Position = UDim2.new(0, 0, 0.5, 0)
    accentBar.Size = UDim2.fromOffset(3, 14)
    accentBar.BackgroundColor3 = COLORS.accent
    accentBar.BorderSizePixel = 0
    accentBar.ZIndex = 4
    accentBar.Active = false
    accentBar:SetAttribute("NoTheme", true)
    accentBar.Parent = pill
    addCorner(accentBar, 2)
    local function paintPill()
        pill.BackgroundColor3 = COLORS.row
        accentBar.BackgroundColor3 = COLORS.accent
    end
    paintPill()
    onRepaint(paintPill)
        function uiState.movePill(index, instant)
        local target = UDim2.new(0, 6, 0, TAB_TOP + index * TAB_STEP)
        if instant then
            pill.Position = target
        else
            TweenService:Create(pill, PILL_SLIDE, { Position = target }):Play()
        end
    end
end
uiState.sidebarFade = {}
-- Tytul i handle naleza do naglowka sidebara: po jego zwiezieniu znikaja razem z etykietami zakladek.
table.insert(uiState.sidebarFade, titleLabel)
table.insert(uiState.sidebarFade, uiState.creditsLabel)
table.insert(uiState.sidebarFade, uiState.discordIcon)
table.insert(uiState.sidebarFade, uiState.discordFallback)
uiState.sidebarTabs = Instance.new("Frame")
uiState.sidebarTabs.Name = "TabList"
uiState.sidebarTabs.Position = UDim2.fromOffset(6, 8)
uiState.sidebarTabs.Size = UDim2.new(1, -12, 0, 380)
uiState.sidebarTabs.BackgroundTransparency = 1
uiState.sidebarTabs.ZIndex = 3
uiState.sidebarTabs.Parent = sidebarBody
do
    local tabLayout = Instance.new("UIListLayout")
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Padding = UDim.new(0, 4)
    tabLayout.Parent = uiState.sidebarTabs
end
function uiState.makeTab(name, text, index, isActive)
    local tab = Instance.new("TextButton")
    tab.Name = name
    tab.LayoutOrder = index
    tab.Size = UDim2.new(1, 0, 0, 32)
    tab.BackgroundColor3 = COLORS.accent
    tab.BackgroundTransparency = 1     tab.BorderSizePixel = 0
    tab.AutoButtonColor = false
    tab.FontFace = FontKit.SemiBold
    tab.TextSize = 12
    tab.Text = text
    tab.TextColor3 = isActive and uiState.tabActiveText or COLORS.muted
    tab.ZIndex = 3
    tab.Parent = uiState.sidebarTabs
    addCorner(tab, 6)
    addPressEffect(tab)
        tab.MouseEnter:Connect(function()
        if activeTab ~= text then
            TweenService:Create(tab, Store.TWEEN_FAST, {
                TextColor3 = COLORS.text,
                BackgroundTransparency = 0.94,
            }):Play()
        end
    end)
    tab.MouseLeave:Connect(function()
        if activeTab ~= text then
            TweenService:Create(tab, Store.TWEEN_FAST, {
                TextColor3 = COLORS.muted,
                BackgroundTransparency = 1,
            }):Play()
        end
    end)
    return tab
end
uiState.homeTab = uiState.makeTab("HomeTab", "Home", 0, true)
Store.mainTab = uiState.makeTab("CombatTab", "Combat", 1, false)
uiState.visualsTab = uiState.makeTab("VisualsTab", "Visuals", 2, false)
Store.gameTab = uiState.makeTab("GameTab", "Events", 3, false)
uiState.blacklistTab = uiState.makeTab("BlacklistTab", "Blacklist", 5, false)
uiState.recTab = uiState.makeTab("RecorderTab", "Recorder", 6, false)
Store.settingsTab = uiState.makeTab("SettingsTab", "Settings", 7, false)
uiState.lobbyEnabled = game.PlaceId == 18666738837
if uiState.lobbyEnabled then
    uiState.lobbyTab = uiState.makeTab("LobbyTab", "Lobby", 9, false)
end
do
    local TextService = game:GetService("TextService")
    local ICON = 20      local GAP = 12               local ICON_X = math.floor((uiState.sidebarColW - 12 - ICON) / 2 + 0.5)
        local function shape(parent, parts, x, y, w, h, round, ring, rotation)
        local f = Instance.new("Frame")
        f.Position = UDim2.fromOffset(x, y)
        f.Size = UDim2.fromOffset(w, h)
        f.BorderSizePixel = 0
        f.ZIndex = 4
        f.Active = false
        f.BackgroundTransparency = ring and 1 or 0
        f.Rotation = rotation or 0
        f.Parent = parent
        if round then
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(1, 0)
            corner.Parent = f
        end
        if ring then
            local stroke = Instance.new("UIStroke")
            stroke.Thickness = 2
            stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            stroke.Parent = f
            table.insert(parts, { stroke, "Color" })
        else
            table.insert(parts, { f, "BackgroundColor3" })
        end
        return f
    end
local SEAL_BASE64 = table.concat({
        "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",
        "EZkECpnboIq1macuuVkMoQxDsyoQlsnaxpWNxbmFQwcPNu0U3DcuX86p27d+wAFGuyM3HQwXtnd2xuOxgzdNY1a2rMe633Rp38rK",
        "v/in/2xhMLe0tJxz3hnvPP74Y5/4vd9/4oknL1++2LTTV197zRymTds0LSAUTHj/+v4//f0/sL5/31/9q3/lr//1HxGik3eefO97",
        "3zse7549f/GNN04/8dhjt9xyCzh++jOfdQfe+83UlAiQqD/s/5kf+IGf+Il/9f4PfHMQtqzMZU6jdV3FGAABsAwWrTy9n/vZX/zx",
        "H/+Jra1tIs5qbdMKzJBOI2K1hKgwE9mYOzgqohuoo5ojuai6AXnuEIyoqqSv7p1OmVAkCAEaEgckzpqZWC2ZqubM6I4GhIiccnaz",
        "KEG7NiWvY/XwIw8vLcwfPXhk5+pWXFl69dXXtkbTutdbWJzf3r46HMZbb7kBPY8nzcLc/MLC/ObOzptn3kSA/rD32puv/sxP/5sf",
        "+xf/smkarsKXHvnyf/il/7iztRMCA/r997/t2JFjJ47KaDR+/fVTu+Nds0Rsd9976wc/9CeISC0trSy8/8Pvt+SpSb06tpqfePIJ",
        "tarNXX9xvu5Xo9EouwNy3e+zQcrtgf1r//Af/O/f+73fy8w5J0IgIdOMxDEGJAQHRzdwNw8UgPDf/rtf+Mmf+EkzcxAiNDNkZyYW",
        "FiYxL0IcI5qJBvZojYXHgEyBWRChcLyo6M+YiUGCIHhVRTfPqurogGpqrjnrnlyN3D3lHEPw0lW4IUEIIiLj8fjcufOLS4uD4WB3",
        "d7eZTmKIx44fGY9HG1evKqiDA+ADD7zru7/nu48ePTK/uHD5yqXtrS1306zrq/u+69s/8uwzX/3k73/iM5/5zHg0Pnrs2MLifEop",
        "BAkBEfHQoQMhxhBi00y/53u+8x/8w/99ZWVftjwY9KoYC6ZkZnVVHz58+NyZsxuXLt152+1ra+sf/93fbdvWzEKMiE4Eb7nvnp/4",
        "yR//1g99qDD7iTDndPnSpaZtB/3+DD6e6S+YSba3dn/q3//Mj/+rn3Q1kdBMG0Sv6wrMWIoOxJmwkIJmbXcRoTCju4EjEjGyQJlO",
        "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",
        "pTdPvdmb62mXp7uNUBCK027aX5y7+bZbx5NR7NfTafPcCy922adturxxae3g+tLqErGo6E03HAdHxOBgVa+67fZbi1bxpRdf/b0/",
        "+ER/fvhbv/0xBvm7f+d/PXjg0OnTb07H48H8nAMWtQ8C2Oymg67rXj916vOf/dyVixtPPPbEhfMXCxev0BeRSD0HZsvZ3URC1lSE",
        "sgBQhMuz8wsxMEmRs1rxSAAC5JkImZmIANBUczJzJ3L1ZNYhuZmaOREy00x3X1ARcEQxBaEZGIeMEmNKBSSmwhTLDkSE7nP9/tHD",
        "h9o2MVfDueW617v7npOHDh04ffqUdilnc4dkeWd3Z9pNMnnTtW6QVduUSULV621uX731jtuX962GSl7+2mtffeaF5aWVM2ffNND3",
        "vPedHGgyna6vLQ+HNSIQsqMDgKq52rlzF//BP/pHDz74YK+um3aaND3w7netru3r1VVKqT8cJMvNtG2nrakV4RCgFd3SO975znve",
        "+tZPf/azb545jQRqmlW7lIiIRdzRHIHQ3MwUALnIl8ytqKWZhVDcHWGv1HF0AARyh4L2qc5gPwAUESsksdkdhAVjKMgPIu9VBShS",
        "CQcE0WSFSJGLK5Hb3qzTrHAezRaGc/vX9gUJdVUvzi32B72qjogwnoyb6bi0ME0zubp19cLVK5l8MDeMItPJqGmbLndLywuvn3o5",
        "5e7t73wrs5x58+xod9Lv1cvLC1UlvX41nTZEvLS0sDAYAMD29k7KXYyViFy5vPEHn/zUL//yL08mEyLKufvmb37v93/f9127uoGO",
        "o9EkpTwaj65d2+zariiWCvAgEubn5ybTyb/4P//5b//Obzpks5xyo5oIUUQkCCOblTPENCdEEOYATuYZEJilqOYR2R01O7OUospM",
        "iVjVRUAEzTIRIVOhTRMJc0x5JtLsuo4ZENkNsuYYIxMBeJAgHFpvu24EpIAMhauJzIHBQAjBVVgW5wfDwXA6aer5OBxU2fL83HwI",
        "oaqraW7qflxanOualaadPvf6a03u2mZ664kbFhbnzpw5Y5ZffvXFXr+67bZb+v0+AAFCjAHA1PJ4d+e1V17et74/dWYpPTfafec7",
        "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",
        "0IO/9we/22hC5um0vXjx8nx//gtfePiX/tMvd9qdeePME19+4uzp05cvXWqmaf+BQyIy3tmdmxscPnLk85//3ObWFjOrJkQvDCtE",
        "cXBVZw5oznuJE7PgHjAGoEKsK6U/zIADuH6Oz4JQ9t7v/o2ZHV5VFSC5eQgBidTUbc+0GgHQivkcIZf+MEggEpGgptnyjE7mnnMG",
        "sMKYLi2hqgIBIBWctoq1O951110Liwu/9hu/+tKrL12+ejnUMWuXcofk/X7Vq+Li0tKVi1cvXrh8+Pixb/rm933wg+8/dPBgARy/",
        "+MiXnn3uq3/ivQ8sLS3ccsuNN950ol/3VldXDh4+uLK8Enu93/7N3/r9P/j9fWv71tbWzGxnezdNu1Ovnf3473zyytUtZkH0nZ3t",
        "r371qw89+PAnP/XJU6dev+nGmzSnpumO33Bsc3P7c5/7XAhh7xn5LDTGHaEAMlhiBIpeuaTQMGJxEpHrXM4SNHM9HWIv7seue/HO",
        "6L8Ie751hn79LjcHg2KYbGpYfGkjATtQCHWMtRm0uS09nbqCJyQQYXMDU81d0UbZLAUCig9dl/LCwuLBA0ce/uLDp958nWPoNFd1",
        "OHTk4MLC8ND+9aoWtUzIoPT4k08v79/3fX/qe1IZQRMB4tFjx97ylvuqSJpz8e4fzg1efeXVF5594fHHnviDT3zi9Jk3l1eWbr39",
        "1mM3nIihOrR2aGdz+zOf/uzLr77eppQ9maWU2hhrBN7Z2f3ilx5+9CtfSSXKBfHkXSeffOrJV15+uURvERExMiICETA4GBRwAdQy",
        "gBMJIjMRI4FwLNK1kgBUjCz3+L6+l8NRxrzFhbfsBRIpomIARBbWnJmpqusyI2AhYREScKh7PURo267wKAkpxqqQ8qiYcCNqCR1B",
        "JOIY6xk12IElmuP6+vp0Or5y5VKQ0KWOiGMVFpcW9q+vHT9+9NjRI72q2t7acSdi/p7v+97bbru5uDgUI4aqqnt1De4zo3AHZkpt",
        "vnLxcgxhcXnx8OFDZVwVQwwSbrrh5q888pWHH3l449pGqIKjFS1ozorA5sqMp8++8cwzz77wwotffOSL99//jj/xvm/+zGc+OxqN",
        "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"
    })
local function decodeBase64(data)
    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local out, buffer, bits = {}, 0, 0
    for i = 1, #data do
        local c = data:sub(i, i)
        if c ~= "=" then
            local value = alphabet:find(c, 1, true)
            if value then
                buffer = buffer * 64 + (value - 1)
                bits += 6
                while bits >= 8 do
                    bits -= 8
                    out[#out + 1] = string.char(math.floor(buffer / (2 ^ bits)) % 256)
                    buffer = buffer % (2 ^ bits)
                end
            end
        end
    end
    return table.concat(out)
end
uiState.decodeBase64 = decodeBase64 -- udostepnione dla pozniejszych blokow (inny zasieg local)
local ICON_PNGS = {
    Home = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119",
        "\056\000\000\007\233\073\068\065\084\120\218\237\157\093\168\084\085\020\199\127\231\204\029\045\147\062\164\044\008\133\048\122",
        "\008\095\034\042\074\196\212\044\041\045\073\067\041\041\011\041\073\043\075\165\044\012\234\033\067\233\131\130\018\010\010\250",
        "\038\195\044\043\146\251\080\070\070\089\244\100\244\101\088\151\032\195\050\075\211\188\051\179\123\056\107\113\183\199\051\115",
        "\207\204\236\051\231\204\189\123\193\097\174\215\059\251\227\255\095\107\239\181\215\089\123\239\192\024\131\151\252\164\167\075",
        "\219\029\200\099\139\145\199\019\144\161\132\242\084\234\128\221\003\212\228\233\014\077\234\146\033\040\016\224\171\022\017\227",
        "\128\083\229\223\123\129\062\011\248\146\252\108\060\001\110\192\215\070\158\011\044\006\102\002\103\001\199\201\239\015\003\063",
        "\001\091\129\231\129\157\009\223\245\004\180\056\228\212\100\104\121\024\184\007\024\025\027\247\137\205\007\255\001\079\000\107",
        "\100\168\010\139\060\036\021\153\000\005\238\004\224\045\224\010\249\189\130\106\079\196\058\001\215\172\121\109\043\048\023\056",
        "\080\100\018\138\074\128\002\054\010\216\002\076\005\250\005\220\096\144\239\026\033\169\012\124\004\092\005\252\091\084\018\194",
        "\130\130\111\100\168\121\091\192\087\064\131\052\074\037\127\091\001\046\005\054\203\092\081\043\098\127\195\130\130\095\022\240",
        "\103\088\154\223\138\139\093\001\046\147\178\070\074\217\161\039\160\049\248\037\096\163\120\058\170\249\237\172\115\042\050\127",
        "\108\148\127\023\138\132\162\052\036\176\218\243\038\048\187\013\205\079\034\161\031\152\037\101\135\009\158\211\176\038\032\176",
        "\252\245\215\129\057\002\088\217\097\029\101\041\243\026\224\141\006\225\140\097\071\128\130\080\003\094\005\230\101\000\126\156",
        "\132\185\082\151\041\002\009\097\065\192\127\009\088\144\033\248\113\018\230\075\157\181\188\073\008\115\004\095\253\242\023\128",
        "\133\029\000\063\078\194\013\192\139\150\123\026\012\023\002\236\192\218\115\192\162\014\130\031\039\225\038\105\067\053\047\018",
        "\194\028\193\127\150\040\176\214\105\240\227\036\044\006\054\228\069\066\152\019\248\079\001\075\028\248\249\046\072\168\000\183",
        "\001\079\231\065\066\216\065\240\075\210\193\199\129\059\164\227\069\120\033\164\235\132\101\068\081\212\170\180\053\024\042\004",
        "\040\248\021\096\029\112\119\129\192\143\091\194\114\096\189\252\220\017\018\194\014\130\255\008\176\170\128\224\199\195\022\043",
        "\129\181\157\034\033\107\002\020\252\135\128\213\086\167\138\042\074\194\125\068\047\128\050\111\111\152\161\230\107\103\214\000",
        "\015\090\154\031\080\108\233\104\187\179\122\033\163\157\088\045\067\079\199\198\084\071\098\100\050\238\001\030\144\062\104\159",
        "\010\079\128\054\116\149\076\186\221\006\126\018\009\247\074\095\156\147\224\154\000\093\220\044\023\151\174\091\193\079\034\097",
        "\133\184\208\218\199\194\017\160\218\177\044\175\069\077\134\036\212\068\145\238\146\069\164\051\075\112\069\128\106\197\018\009",
        "\049\012\021\240\147\072\184\093\250\232\196\018\092\016\160\218\176\152\156\003\091\029\036\225\086\233\107\219\150\208\046\001",
        "\170\005\139\136\194\202\067\021\252\036\018\110\145\062\183\101\009\237\016\160\236\047\164\032\047\055\114\032\225\070\233\123",
        "\203\150\208\042\001\202\250\002\224\181\097\004\190\077\130\102\087\092\047\024\180\100\009\173\016\160\108\207\099\224\005\119",
        "\039\194\026\069\147\154\181\234\159\079\148\113\209\180\037\052\075\128\178\060\135\040\207\038\024\102\154\095\207\018\012\112",
        "\029\176\169\089\075\104\134\000\101\119\150\084\084\162\128\153\102\057\089\066\032\014\200\181\192\187\205\088\066\090\002\180",
        "\192\153\068\185\150\101\015\126\034\009\058\058\124\144\150\132\176\009\240\103\136\230\143\240\224\039\226\168\057\173\155\128",
        "\203\073\249\222\035\076\009\254\084\162\004\215\194\102\025\023\136\004\205\234\158\150\134\132\070\067\144\130\063\025\120\031",
        "\024\237\193\079\061\028\133\192\065\224\074\096\091\163\225\040\028\004\252\075\136\054\072\120\240\155\179\004\221\217\179\005",
        "\152\212\200\018\146\044\064\179\023\046\004\062\004\078\246\224\183\101\009\251\137\210\227\063\183\176\173\075\128\178\119\030",
        "\208\011\140\241\224\059\033\097\031\048\029\248\154\216\086\041\155\000\093\080\141\001\190\002\198\051\144\035\227\165\117\081",
        "\012\251\068\177\247\089\139\183\163\052\091\153\185\095\192\239\247\224\059\145\146\096\057\142\232\253\242\081\035\138\090\128",
        "\110\144\056\017\248\145\104\007\186\247\245\221\047\212\246\002\103\003\127\043\230\097\204\027\154\008\156\214\196\034\205\075",
        "\122\207\008\193\118\162\253\187\056\200\099\025\136\119\123\113\111\005\070\048\062\202\223\183\229\016\197\136\110\102\181\123",
        "\060\207\126\041\174\135\146\008\208\014\127\007\028\097\032\222\211\233\006\087\173\137\171\027\203\111\164\080\161\096\251\173",
        "\141\121\079\204\095\221\013\108\007\166\048\240\218\173\147\026\095\178\218\243\039\238\146\160\122\128\083\172\242\077\135\045",
        "\066\241\221\014\252\108\175\005\122\018\204\243\081\162\045\254\157\218\059\101\187\101\189\192\203\178\106\252\077\052\198\133",
        "\140\000\206\000\046\034\218\027\054\035\161\238\044\149\075\149\121\237\049\196\027\099\236\167\036\159\079\154\072\042\198\152",
        "\126\099\076\077\030\215\082\149\207\062\099\204\213\177\182\100\249\204\054\198\252\018\107\131\075\081\188\250\005\067\035\152",
        "\218\024\099\140\057\134\128\192\250\131\117\038\091\209\142\127\099\140\025\111\053\174\199\024\019\074\091\092\062\161\148\173",
        "\253\027\047\117\103\069\130\045\235\173\254\005\054\230\245\194\209\186\048\155\076\148\009\054\073\022\103\199\059\052\075\035",
        "\129\170\011\128\093\028\251\046\053\204\096\168\083\209\186\038\000\059\128\147\028\122\127\134\232\004\175\189\192\167\192\051",
        "\192\039\212\059\189\171\129\153\134\214\207\163\140\049\231\027\099\014\088\038\214\142\168\089\046\149\242\203\013\234\118\245",
        "\196\203\212\058\151\198\218\212\174\069\255\096\140\025\039\152\013\218\159\193\222\009\107\102\115\069\188\136\221\018\174\104",
        "\199\069\213\137\175\015\056\071\038\218\164\035\039\207\020\205\108\167\046\253\238\126\224\215\058\126\249\008\224\123\137\213",
        "\180\051\041\235\119\119\090\171\093\061\157\165\218\200\061\027\204\111\214\134\142\116\236\245\188\039\166\170\047\127\180\158",
        "\018\081\006\242\066\162\023\065\046\228\000\240\010\112\039\003\071\094\234\209\056\135\165\045\075\028\121\069\186\029\087\129",
        "\055\105\098\020\105\093\041\151\043\212\047\098\154\173\071\077\174\020\048\070\059\172\107\052\209\094\224\021\009\235\155\064",
        "\230\129\044\194\014\169\131\068\078\011\077\025\014\248\061\054\244\232\036\057\071\052\199\229\078\148\138\148\057\039\086\151",
        "\214\191\039\175\080\069\051\004\184\062\026\184\218\096\053\236\122\087\077\096\149\155\020\107\170\230\029\038\205\131\000\047",
        "\158\000\079\128\039\192\019\224\009\240\004\120\002\060\001\158\000\079\064\119\017\224\137\240\022\224\009\240\226\009\240\004",
        "\120\241\004\012\031\002\192\231\140\122\011\240\004\120\241\067\144\183\000\047\185\017\224\045\032\231\033\200\091\128\183\128",
        "\194\139\113\077\128\157\026\120\208\227\059\168\028\144\207\084\087\233\166\181\000\205\167\217\229\045\161\161\135\104\004\035",
        "\027\051\167\115\064\047\195\251\136\178\070\162\184\244\102\049\007\104\230\216\102\162\173\246\133\191\169\058\135\113\063\016",
        "\108\222\137\097\230\132\000\205\036\254\131\232\020\241\144\012\142\114\239\098\209\075\166\215\009\070\037\050\074\206\013\129",
        "\199\136\014\033\042\227\110\019\093\055\203\017\193\098\155\096\211\212\197\209\173\172\132\043\068\247\049\238\032\218\220\080",
        "\035\069\030\252\016\028\114\170\210\247\017\192\151\130\073\165\217\136\065\043\011\049\061\116\098\058\209\085\128\033\003\217",
        "\204\218\176\052\143\105\048\223\100\249\052\002\052\109\187\053\219\058\020\012\166\009\038\077\207\141\173\220\102\164\067\209",
        "\063\192\205\210\128\037\210\136\177\041\220\047\253\255\122\023\184\157\196\209\169\228\046\164\100\149\157\036\229\038\235\220",
        "\067\116\095\253\006\249\132\022\239\172\111\231\240\110\251\054\084\136\246\144\077\000\078\031\132\088\213\160\207\136\054\105",
        "\196\181\102\010\209\049\105\046\143\074\208\178\254\002\062\142\245\065\015\208\184\056\069\157\021\001\127\151\120\060\010\124",
        "\203\129\074\023\247\007\148\154\113\187\134\144\056\233\183\203\043\076\154\061\071\186\222\150\167\172\207\167\168\214\105\123",
        "\051\046\185\179\208\124\086\215\088\121\073\041\255\003\047\050\146\115\061\193\227\050\000\000\000\000\073\069\078\068\174\066",
        "\096\130"
    }),
    Blacklist = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119\056\000\000\012\073\073\068\065",
        "\084\120\218\237\157\107\172\029\085\021\199\127\103\206\045\182\165\180\165\149\000\002\090\229\017\161\010\034\020\141\010\150\103\021\171\060\108\085\018\141",
        "\169\143\072\080\019\037\129\196\072\120\004\065\163\006\053\017\053\081\009\062\248\160\128\160\072\020\041\052\144\034\182\084\141\165\183\104\107\027\075\213",
        "\002\034\146\075\091\177\061\231\110\063\236\181\114\023\195\153\115\102\239\153\185\103\166\220\157\076\218\156\059\103\206\236\255\122\175\189\246\218\045\231",
        "\028\083\099\120\035\153\130\096\138\000\047\233\049\210\208\247\110\101\124\238\166\008\080\046\200\246\002\024\151\203\013\144\106\043\217\122\127\045\137\211",
        "\170\153\017\086\240\028\208\237\115\223\052\096\086\234\179\221\192\255\250\124\167\045\132\084\034\078\073\128\225\244\182\001\070\193\217\015\088\000\028\007",
        "\028\011\028\003\028\014\028\010\204\000\014\052\106\167\005\140\009\017\158\004\254\014\252\021\024\005\030\003\182\002\255\237\243\155\047\073\009\072\004\008",
        "\203\233\175\004\206\000\206\006\078\017\002\020\101\018\007\060\014\252\030\088\041\215\230\148\100\184\097\017\098\024\004\072\140\110\006\056\008\056\031\088",
        "\006\188\165\135\106\233\026\253\109\237\065\043\195\000\187\212\253\237\212\125\123\128\071\128\219\128\219\129\237\230\222\100\128\234\107\052\001\210\019\124",
        "\003\112\049\112\161\016\033\013\120\146\002\188\136\004\216\203\074\212\024\112\023\240\029\096\245\048\036\098\178\008\208\054\192\191\009\184\012\184\192\072",
        "\067\055\165\150\170\028\206\120\070\150\024\247\002\095\022\021\133\177\017\174\201\004\176\234\230\008\224\042\096\133\249\188\099\188\147\097\012\037\134\037",
        "\252\237\242\158\163\102\014\227\077\036\192\136\000\012\240\041\224\026\096\158\153\116\187\102\046\121\215\168\201\221\192\087\128\235\128\189\169\185\052\130",
        "\000\250\194\071\001\223\004\150\024\142\175\123\244\221\053\204\177\022\248\036\176\174\042\149\084\118\046\072\057\168\003\044\007\214\008\248\157\030\058\183",
        "\174\067\141\112\071\092\225\213\192\037\041\231\160\150\004\072\140\122\185\014\248\169\168\156\174\000\223\162\057\163\037\239\220\005\094\006\220\008\124\087",
        "\130\195\241\050\113\043\075\005\169\161\154\014\220\012\188\095\094\062\105\024\240\089\134\090\153\104\021\240\062\224\233\148\103\055\084\002\040\248\051\129",
        "\187\129\197\098\184\166\085\012\074\022\231\086\053\116\078\163\192\089\192\019\101\016\161\040\001\084\237\204\168\016\124\151\050\126\073\031\021\096\051\159",
        "\173\010\036\080\157\136\141\192\153\066\132\066\110\106\017\002\104\148\058\013\248\181\128\095\150\151\099\035\209\044\119\245\057\227\026\038\192\156\062\094",
        "\141\043\049\222\208\057\142\202\156\159\046\066\132\088\002\104\142\165\035\198\118\121\073\156\111\245\173\077\023\172\023\087\112\061\176\005\159\241\124\086",
        "\242\058\234\246\206\151\107\001\112\060\112\146\164\059\230\103\248\250\101\016\097\053\062\113\184\055\214\069\141\037\128\250\249\215\003\159\043\001\252\052",
        "\240\187\069\170\126\006\220\015\236\136\124\238\124\224\237\146\111\058\151\137\020\118\025\014\130\206\249\199\192\135\162\131\053\231\092\232\213\150\127\047",
        "\116\126\236\113\206\141\187\248\209\049\255\127\210\057\119\149\115\238\213\169\223\108\057\231\070\228\106\059\231\018\249\204\094\137\252\077\239\075\082\207",
        "\056\212\057\119\169\115\110\171\043\111\236\145\127\063\035\191\049\018\138\103\168\004\168\209\125\021\240\071\096\118\129\120\194\166\036\118\002\055\136\191",
        "\253\084\074\247\023\137\062\091\061\018\126\179\129\143\074\066\240\096\138\101\092\237\202\221\091\037\114\014\242\140\066\009\160\015\191\015\191\112\210\141",
        "\204\233\140\155\137\255\028\184\028\216\100\212\091\021\043\085\233\116\248\209\018\169\207\041\072\004\197\224\207\098\115\058\033\076\147\068\128\127\137\128",
        "\223\137\004\191\107\128\184\020\191\024\179\201\068\203\157\138\178\143\118\161\102\182\228\168\230\150\016\063\168\051\242\090\224\090\051\191\082\037\064\031",
        "\120\008\126\141\117\086\036\215\040\183\236\000\062\000\060\200\228\045\128\244\010\024\203\074\043\216\247\063\073\188\181\092\171\107\073\128\248\106\142\103",
        "\182\081\033\049\224\111\020\207\228\065\241\034\186\067\002\191\083\098\078\167\101\164\225\107\033\054\043\143\004\168\234\057\017\191\150\074\132\011\103\245",
        "\228\233\018\065\086\150\099\207\009\126\021\153\089\157\231\187\129\095\230\049\200\033\028\112\149\209\249\033\224\171\152\063\041\047\182\175\130\111\199\053",
        "\198\099\044\036\001\058\129\133\192\163\038\199\146\151\000\054\143\179\024\120\168\097\224\187\002\170\246\029\192\061\131\164\032\201\169\219\062\109\236\064",
        "\140\234\185\076\192\159\214\064\240\099\098\016\007\124\118\064\230\118\160\004\232\143\207\195\087\153\029\024\200\017\010\254\221\192\210\134\113\126\017\239",
        "\200\153\249\191\014\248\075\191\100\093\050\192\248\182\240\229\035\007\154\068\086\008\247\236\194\047\200\183\152\156\058\155\050\192\087\063\126\135\036\218",
        "\182\005\186\201\045\147\215\250\224\032\156\147\001\092\224\128\139\034\196\080\039\113\003\240\055\038\022\180\155\000\190\198\041\075\240\053\066\215\070\168",
        "\034\197\117\057\019\075\155\173\016\021\164\147\057\076\212\207\244\000\245\163\015\124\006\095\080\251\044\213\151\135\151\009\254\019\248\197\150\141\038\058",
        "\223\032\169\139\144\069\121\197\107\017\019\085\021\221\188\018\160\159\159\035\224\119\002\117\127\075\066\253\103\242\186\099\053\005\031\124\218\249\250\008",
        "\041\080\176\151\246\115\221\147\001\092\124\078\132\001\106\227\075\193\191\055\009\186\191\074\240\059\134\153\110\021\181\020\162\074\021\240\179\140\074\207",
        "\069\000\053\034\211\240\117\156\033\001\155\190\240\061\248\026\253\042\203\250\170\006\223\050\212\110\252\202\031\001\243\081\204\078\192\023\031\247\116\225",
        "\147\062\148\091\128\175\215\015\137\124\245\190\091\041\167\178\121\152\224\167\117\249\109\145\249\179\089\018\200\246\252\110\210\135\114\011\141\225\104\005",
        "\168\159\157\226\061\012\218\102\212\004\240\173\055\184\070\092\210\016\169\030\055\082\064\094\009\192\016\096\096\036\215\227\199\254\132\095\213\170\194\248",
        "\078\054\248\150\177\246\002\191\013\084\067\105\044\131\226\128\163\035\035\192\181\017\137\190\186\130\159\086\173\107\002\223\089\191\119\084\022\225\146\062",
        "\156\124\088\160\254\199\072\000\251\016\248\150\185\214\071\216\001\240\027\011\233\101\136\147\012\195\001\126\245\043\132\000\250\172\173\129\170\171\238\224",
        "\219\185\060\110\162\124\023\064\128\249\192\001\033\042\104\004\216\063\080\253\232\179\254\085\034\001\234\000\190\157\203\127\240\021\121\161\099\134\204\033",
        "\055\001\102\051\081\196\020\162\130\158\147\151\044\131\000\117\001\223\142\177\200\249\205\202\194\179\095\036\028\003\224\094\250\239\086\111\050\248\200\119",
        "\099\231\231\066\189\160\152\209\218\135\193\175\044\162\204\002\050\006\204\054\197\106\068\235\014\126\145\249\005\037\227\118\138\190\011\213\117\177\182\163",
        "\041\156\127\064\228\252\118\103\225\153\069\128\061\066\132\016\234\234\131\095\030\241\130\117\007\095\231\050\151\137\122\088\002\009\176\051\143\004\088\119",
        "\242\169\064\009\232\154\036\094\104\252\080\119\206\215\185\028\193\068\237\106\200\226\084\166\251\218\047\025\247\143\072\119\242\248\125\208\224\182\082\057",
        "\157\188\185\032\197\110\135\097\238\092\042\008\252\082\100\204\075\046\202\249\146\077\244\118\078\137\116\061\183\102\225\221\143\000\027\035\083\017\111\020",
        "\093\217\079\076\155\004\190\086\108\039\248\061\000\049\238\251\104\136\027\170\156\187\129\137\084\108\222\188\071\087\192\095\076\239\094\061\077\228\124\197",
        "\232\068\194\023\230\147\084\018\207\229\033\128\021\155\080\059\160\247\045\203\136\166\155\168\118\084\138\047\224\197\029\190\242\228\199\158\023\102\014\034",
        "\064\091\190\248\072\160\209\081\142\095\042\238\168\085\067\077\005\095\215\199\047\010\084\063\206\104\146\127\146\081\160\144\012\160\250\202\072\125\057\007",
        "\191\115\080\137\217\212\244\130\170\223\165\192\107\008\219\253\162\096\223\159\098\206\020\153\122\239\222\211\029\134\071\154\157\128\121\119\066\118\229\222",
        "\237\206\185\153\102\087\229\076\231\220\042\185\103\111\228\078\202\029\206\185\227\098\119\036\070\092\186\027\115\093\143\029\157\121\112\112\206\185\083\083",
        "\187\075\095\112\245\219\242\159\224\055\069\175\011\084\067\202\237\135\003\159\016\174\057\160\129\137\053\173\001\122\015\126\219\081\200\134\068\197\111\027",
        "\019\075\180\193\197\185\250\183\159\068\004\100\026\112\124\030\095\033\124\071\195\192\087\021\188\031\190\143\092\232\062\001\005\251\014\124\250\122\036\011",
        "\191\126\229\233\202\201\135\226\251\108\238\079\220\134\133\093\242\221\208\146\239\097\166\148\245\119\174\001\174\036\124\059\174\122\128\039\227\247\083\103",
        "\110\210\024\084\029\173\149\194\191\072\229\123\066\094\164\105\224\235\182\211\211\128\043\002\013\175\197\232\097\001\191\239\110\201\188\015\254\070\100\004",
        "\216\034\188\205\215\048\193\087\176\014\002\110\225\197\205\195\067\230\253\245\060\152\229\217\037\169\170\104\149\232\241\216\221\241\077\000\031\241\249\087",
        "\002\111\139\152\171\198\061\155\129\215\227\151\104\251\218\207\036\039\053\001\174\174\024\128\097\131\175\237\017\126\036\224\199\116\002\080\027\249\005\252",
        "\154\202\192\052\078\222\157\242\106\068\238\004\206\171\064\010\234\096\112\167\003\063\192\247\132\139\217\202\170\115\248\067\064\070\056\168\085\129\147\100",
        "\212\122\121\185\178\218\129\169\129\030\134\171\169\006\247\016\113\183\079\035\126\031\177\018\096\049\240\000\057\187\166\036\129\032\109\194\239\022\041\165",
        "\099\160\017\217\237\248\061\089\147\025\100\105\111\208\211\197\099\041\002\190\170\171\155\067\192\015\145\000\229\024\229\250\181\146\158\045\162\138\156\001",
        "\225\076\124\251\175\050\122\004\013\122\127\125\246\012\124\155\156\043\141\247\083\164\245\206\014\252\138\217\088\072\230\032\009\004\076\169\189\130\137\126",
        "\109\069\154\041\105\131\212\155\128\143\027\206\209\046\187\069\027\237\041\232\026\137\234\179\223\043\153\222\171\077\150\178\029\201\068\074\128\143\225\055",
        "\036\134\109\203\042\208\178\236\226\084\219\174\050\198\163\206\185\021\206\185\217\061\126\179\095\187\178\094\109\203\210\201\175\233\206\185\101\206\185\135",
        "\051\218\165\021\105\089\246\197\201\106\089\150\246\028\190\015\124\132\114\154\246\089\046\220\142\111\035\127\039\240\059\226\203\001\219\146\072\059\015\191",
        "\072\116\076\074\061\020\169\012\084\123\241\027\124\095\008\043\189\249\069\180\064\219\202\068\126\244\222\130\006\044\173\079\093\074\029\108\017\155\179\022",
        "\223\048\100\027\240\111\124\157\077\199\220\063\007\191\028\122\152\004\065\139\240\155\012\143\237\145\036\043\090\146\169\246\226\049\224\084\252\118\220\168",
        "\029\161\069\026\183\170\065\155\135\111\190\180\144\242\090\193\140\027\137\104\245\152\252\024\047\236\027\218\198\215\224\207\202\144\068\093\084\047\163\022",
        "\214\198\044\167\226\171\071\162\189\194\050\090\023\143\139\031\125\031\254\200\169\178\251\241\140\167\056\055\041\249\254\024\181\099\099\150\066\046\121\025",
        "\205\187\245\005\014\145\028\202\066\170\109\222\237\050\188\175\172\211\149\170\004\191\112\204\082\182\072\158\193\068\047\184\189\084\211\162\160\101\108\144",
        "\189\170\220\151\172\199\152\140\138\189\043\045\096\044\075\060\149\008\079\073\068\251\067\035\001\181\057\054\048\082\253\105\085\196\175\036\205\176\217\164",
        "\048\168\011\001\148\008\090\007\243\097\124\079\080\253\172\211\064\240\059\198\211\251\018\240\046\074\060\184\161\076\027\144\229\162\118\241\165\124\223\194",
        "\023\236\214\245\244\164\094\092\175\204\185\013\223\174\237\046\094\124\002\032\117\147\000\107\036\181\099\212\067\192\155\241\011\219\093\195\061\227\053\086",
        "\055\106\083\110\194\175\233\222\069\117\237\148\043\063\200\205\138\235\201\248\133\138\037\169\160\107\216\231\204\116\205\187\034\145\247\021\226\086\083\182",
        "\202\153\108\002\164\085\018\248\026\203\203\069\050\170\008\148\066\098\011\027\175\140\002\095\197\167\148\021\248\198\031\101\216\075\221\169\024\159\139\063",
        "\036\237\236\084\204\208\161\252\243\095\092\202\006\217\231\062\000\124\027\095\195\179\135\073\062\085\117\024\199\217\166\069\122\033\190\145\247\249\248\034",
        "\174\172\168\054\111\133\130\061\057\053\043\026\222\034\186\253\022\038\042\255\042\087\055\117\033\128\157\108\250\176\158\147\128\119\074\164\121\060\217\007",
        "\243\132\142\093\162\098\086\137\063\191\070\220\101\171\034\043\087\055\117\035\000\041\014\077\199\010\007\227\051\153\039\072\142\233\072\224\021\248\178\247",
        "\233\244\062\083\254\121\124\166\244\009\252\254\134\013\248\012\234\070\124\011\053\059\042\243\108\154\070\128\094\041\134\126\121\245\057\066\128\185\169\207",
        "\199\240\205\002\199\050\064\109\165\164\174\022\019\175\019\001\178\188\167\086\015\123\144\087\170\210\006\184\126\147\172\049\001\250\017\006\178\207\148\167",
        "\046\220\157\103\140\208\188\225\154\006\242\100\167\034\166\198\020\001\154\051\254\015\181\101\129\026\026\002\070\188\000\000\000\000\073\069\078\068\174\066",
        "\096\130"
    }),
    Combat = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119",
        "\056\000\000\007\179\073\068\065\084\120\218\237\156\091\168\084\085\024\199\127\123\207\204\057\071\173\244\120\234\152\037\086",
        "\118\179\123\026\068\026\081\090\068\084\006\190\148\024\084\022\217\067\069\105\148\144\148\015\245\090\212\075\069\068\132\066",
        "\033\004\025\004\081\018\209\061\161\162\066\193\174\084\074\162\021\154\151\206\209\051\179\087\015\235\091\205\114\183\103\102",
        "\207\158\125\153\115\102\125\176\216\123\206\190\158\239\255\173\239\190\182\167\148\194\081\113\228\059\022\056\000\028\000\142",
        "\028\000\014\000\071\014\000\007\128\035\007\128\003\192\145\003\192\001\224\200\001\224\000\112\228\000\112\000\056\202\158\202",
        "\041\129\023\056\086\070\242\199\007\106\128\074\011\000\207\186\121\205\250\123\073\030\082\116\117\199\235\146\123\121\064\213",
        "\018\204\146\236\171\164\042\200\147\097\152\092\003\238\006\222\005\022\203\239\192\058\094\212\008\082\028\181\014\070\021\152",
        "\007\060\009\204\180\102\193\255\064\245\218\044\073\150\101\092\013\188\001\084\128\131\192\205\192\118\224\031\224\016\112\056",
        "\226\161\246\195\149\005\042\161\109\120\248\029\236\055\058\230\091\195\254\109\011\165\023\177\175\154\168\155\099\128\201\192",
        "\036\096\046\176\018\056\017\248\021\120\028\120\015\248\221\250\255\099\001\224\139\052\156\013\188\032\055\156\004\156\034\199",
        "\171\150\026\027\019\000\070\128\081\224\072\104\010\054\154\125\126\003\198\199\097\168\215\224\250\070\127\035\004\124\214\100",
        "\243\103\015\112\038\176\223\226\107\075\027\096\078\188\005\184\042\036\193\230\122\179\095\001\166\202\024\207\164\058\184\078",
        "\089\251\037\225\143\081\103\195\192\090\224\081\251\025\113\141\240\052\075\191\149\067\182\195\139\120\241\180\140\113\150\146",
        "\234\165\252\076\175\133\055\084\005\030\001\062\003\054\009\064\181\184\070\248\088\185\192\111\098\184\195\211\061\141\225\101",
        "\056\138\160\000\184\208\006\204\143\057\029\007\156\091\159\090\108\016\036\113\067\043\142\119\169\209\190\036\000\148\029\223",
        "\082\083\065\035\073\000\040\057\222\165\098\244\125\224\064\018\000\106\142\127\029\075\126\073\130\215\119\236\084\078\092\035",
        "\060\057\007\183\112\034\147\225\227\122\224\111\059\170\246\091\076\153\000\232\003\206\115\000\164\002\192\005\097\030\250\045",
        "\092\038\128\133\192\108\001\195\213\015\058\163\105\225\032\181\213\012\000\088\038\081\220\017\092\222\191\083\218\145\196\189",
        "\028\161\158\005\053\211\041\112\158\081\091\100\120\245\121\072\037\053\205\134\154\025\048\008\220\001\204\071\231\184\207\181",
        "\044\187\083\073\241\245\255\040\058\171\188\195\142\136\147\212\003\174\000\214\001\087\138\043\085\154\128\012\107\086\221\083",
        "\045\212\182\106\192\183\221\192\169\002\196\127\231\197\001\192\163\094\114\172\089\127\123\005\184\173\075\064\104\086\119\245",
        "\066\054\207\107\114\015\047\163\089\189\011\088\003\108\032\148\015\242\018\044\210\043\091\076\255\006\056\071\254\121\127\028",
        "\073\184\023\017\040\153\247\223\143\174\098\029\178\132\111\084\252\247\177\208\168\202\241\062\116\190\172\036\188\025\149\251",
        "\252\006\108\069\167\160\247\070\205\016\047\225\042\201\178\060\252\046\224\037\142\174\252\020\193\204\215\128\047\101\127\000",
        "\093\030\052\197\161\073\114\238\048\176\192\098\130\023\186\199\155\192\243\192\183\034\177\105\147\031\229\069\038\005\192\068",
        "\114\103\001\219\044\021\229\229\196\244\026\245\154\193\024\186\240\253\087\140\107\023\002\175\162\075\170\129\165\162\030\006",
        "\158\106\162\186\162\106\008\094\019\187\016\062\022\052\082\145\073\001\048\082\052\012\252\136\046\216\228\005\064\148\065\092",
        "\032\051\032\044\101\042\066\207\159\015\124\042\233\149\146\228\102\174\163\094\094\013\200\177\189\038\169\222\054\140\030\202",
        "\049\079\100\152\178\019\120\078\182\006\244\203\169\247\225\084\173\017\110\023\233\019\157\188\201\114\028\062\176\140\115\141",
        "\156\123\155\252\014\175\155\111\025\158\172\201\072\246\054\224\094\096\163\245\030\075\067\231\052\187\135\047\198\209\208\159",
        "\121\075\125\026\000\024\186\052\134\111\156\054\085\068\093\188\101\061\251\050\241\198\226\004\135\225\040\190\090\164\075\150",
        "\020\000\211\029\113\077\074\064\182\067\070\189\124\100\121\062\037\137\214\227\190\139\013\064\255\120\003\192\188\252\098\073",
        "\075\020\145\146\048\250\122\181\245\123\185\216\163\106\011\123\228\113\116\239\210\180\241\056\003\148\196\000\113\244\110\022",
        "\204\087\098\080\063\004\086\160\219\035\103\137\109\032\034\050\183\035\092\101\169\078\196\133\045\140\202\009\000\011\128\147",
        "\128\235\169\119\128\229\037\044\010\157\016\028\070\183\250\013\072\074\228\019\224\006\137\005\076\227\088\201\018\016\187\121",
        "\247\086\224\098\137\031\042\146\159\201\219\142\089\162\172\084\059\163\044\219\039\148\166\049\149\047\213\100\251\177\082\106",
        "\118\155\239\061\071\041\245\152\082\234\176\082\042\080\074\085\229\094\063\041\165\042\114\158\215\038\063\058\030\237\004\098",
        "\182\239\191\029\152\158\131\255\111\007\070\190\037\201\101\145\246\151\037\168\242\069\175\031\039\219\065\121\191\233\242\123",
        "\088\036\189\063\036\237\038\170\158\039\238\173\159\183\074\109\071\005\149\196\192\221\047\032\100\157\255\081\150\135\019\229",
        "\009\013\073\010\161\029\026\163\222\098\105\219\134\057\002\128\215\173\054\192\020\232\135\128\251\114\200\126\026\230\087\129",
        "\215\209\189\245\191\160\219\227\087\162\107\018\073\099\008\227\070\143\160\123\116\126\006\190\046\200\161\136\173\130\076\246",
        "\243\105\096\021\217\214\000\140\154\057\000\220\036\158\078\152\022\161\059\012\006\069\189\004\232\244\177\061\070\208\235\021",
        "\204\024\161\190\250\229\032\058\093\124\144\080\163\084\055\002\096\082\013\243\209\053\205\018\217\118\024\027\112\239\001\094",
        "\020\119\051\008\205\138\180\221\218\194\188\160\086\000\216\254\243\022\224\146\140\165\223\004\117\219\128\139\154\036\200\074",
        "\109\008\128\106\240\091\021\234\126\198\180\001\166\133\238\033\097\126\214\134\215\000\176\193\074\119\168\006\179\100\066\080",
        "\171\198\172\064\034\204\117\228\211\138\098\164\250\187\110\144\206\162\001\048\033\255\090\116\193\037\032\191\138\215\148\028",
        "\098\140\174\006\192\072\255\092\224\078\242\107\196\050\157\009\051\233\017\242\091\072\255\026\203\011\201\090\026\003\235\089",
        "\095\244\138\010\138\242\130\076\200\127\154\120\035\253\057\168\003\099\124\119\073\178\236\253\034\210\002\221\226\005\153\168",
        "\119\053\058\219\152\071\202\001\009\150\110\004\190\178\002\191\158\083\065\070\234\078\006\110\039\159\116\179\105\049\121\086",
        "\152\223\215\043\204\111\004\128\002\030\064\055\055\213\114\208\253\038\201\183\158\250\130\230\158\033\219\006\024\195\059\003",
        "\157\110\158\154\131\238\055\233\133\061\192\025\146\151\241\122\193\248\070\205\000\163\106\086\080\255\052\129\087\224\108\236",
        "\057\000\076\120\191\148\124\187\220\002\081\119\061\019\124\069\001\096\116\255\108\234\073\048\063\039\230\251\232\222\249\125",
        "\189\166\126\194\000\128\110\241\235\207\073\253\152\232\122\011\176\068\220\208\158\003\032\236\223\159\046\219\106\198\238\167",
        "\137\172\127\000\174\037\244\017\163\094\156\001\134\033\027\209\189\146\253\232\250\105\150\012\241\128\007\133\249\021\122\116",
        "\005\166\031\033\145\139\208\045\127\149\140\164\210\110\144\221\076\054\085\174\113\233\005\025\198\108\021\091\176\010\248\062",
        "\067\099\188\087\102\089\055\124\238\178\107\034\097\003\194\097\224\025\241\136\150\000\127\164\200\040\149\131\141\025\183\070",
        "\216\086\071\021\244\098\179\157\150\077\176\063\037\150\212\103\055\140\159\106\169\056\175\087\103\065\185\137\148\026\198\172",
        "\064\119\156\053\058\175\217\186\218\168\111\133\238\006\222\070\127\186\069\245\050\243\161\245\074\121\133\094\083\181\068\130",
        "\180\089\232\076\233\012\116\219\095\146\111\201\045\071\175\106\116\068\242\069\122\083\128\227\129\019\100\059\072\189\047\211",
        "\244\104\014\201\241\126\081\103\003\018\237\046\163\190\162\177\234\000\104\013\128\253\169\074\123\181\188\163\002\103\064\248",
        "\251\155\094\019\251\096\239\023\218\133\054\145\000\112\148\081\028\224\200\001\224\000\112\228\000\112\000\056\114\000\056\000",
        "\028\057\000\028\000\142\028\000\014\000\071\014\000\007\128\035\007\128\003\192\081\006\244\047\043\150\147\238\190\194\228\179",
        "\000\000\000\000\073\069\078\068\174\066\096\130"
    }),
    Visuals = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119\056\000\000\009\143\073\068\065",
        "\084\120\218\237\157\127\168\092\071\021\199\063\247\238\054\047\105\048\073\075\026\090\107\181\006\172\098\032\254\042\254\108\053\082\139\133\160\082\016\091",
        "\177\082\169\073\165\254\132\170\173\034\136\104\210\087\164\081\020\139\104\130\173\022\041\006\011\133\022\037\138\160\077\212\054\127\168\169\105\180\233\079",
        "\169\063\098\107\172\073\120\038\105\118\239\241\143\061\099\206\187\220\095\123\239\220\221\251\210\025\024\246\189\221\187\051\103\206\247\204\204\249\053\179",
        "\145\136\016\202\244\074\028\088\016\000\008\000\132\018\000\008\000\132\018\000\008\000\132\018\000\008\000\132\018\000\008\000\132\018\000\008\000\132\050\153",
        "\210\095\160\116\071\057\239\075\000\160\157\089\026\105\021\032\041\096\116\100\158\023\243\124\119\037\169\163\241\128\158\050\113\152\195\236\023\100\008\207",
        "\000\056\146\003\074\079\219\025\006\000\138\151\149\056\131\073\231\003\175\004\222\004\172\001\094\002\156\011\156\102\150\034\001\078\000\127\003\254\002\060",
        "\004\252\022\216\007\060\153\001\110\210\149\229\170\011\000\056\009\029\152\247\222\012\092\170\245\181\192\146\154\109\031\005\126\007\252\092\235\111\082\203",
        "\239\112\218\064\076\019\128\052\227\087\000\239\005\054\000\111\072\061\235\024\021\153\154\183\009\139\121\182\151\250\252\001\096\027\240\099\224\063\093\000",
        "\098\090\000\244\204\082\115\046\240\049\224\131\192\139\012\035\135\169\077\181\078\177\155\118\207\180\243\087\224\014\224\086\093\182\210\052\157\178\000\196",
        "\070\066\207\006\174\007\062\004\156\101\036\061\106\209\062\177\096\000\060\003\220\014\124\013\056\096\102\087\114\042\002\208\055\203\205\117\192\023\021\004",
        "\167\193\244\026\072\122\157\153\049\052\154\212\001\224\203\192\183\051\104\093\240\000\196\070\250\214\002\095\005\222\057\037\198\151\001\177\003\184\001\120",
        "\112\082\179\033\158\128\212\039\090\063\001\220\175\204\031\232\224\251\083\100\190\083\004\250\074\203\064\105\187\095\065\112\066\211\095\168\051\192\109\106",
        "\023\000\223\052\082\063\204\208\078\186\082\044\109\191\002\174\005\246\183\185\036\197\045\073\149\051\168\174\006\118\043\243\135\169\013\208\199\242\097\171",
        "\047\161\113\179\225\109\074\251\213\250\127\220\198\108\141\091\104\207\169\126\179\170\097\044\055\146\213\100\000\137\050\034\203\038\136\140\004\015\026\234",
        "\245\145\177\013\150\235\024\102\141\006\021\119\117\009\114\075\206\098\224\123\192\251\061\108\178\233\077\050\109\229\030\211\191\023\001\075\051\158\241\217",
        "\255\157\192\053\218\167\055\155\193\023\000\110\141\060\007\216\014\092\164\255\055\217\192\210\123\197\031\128\095\234\038\249\136\234\240\115\202\164\037\106",
        "\075\172\006\094\015\172\003\046\052\253\015\027\046\033\110\044\187\128\247\001\255\240\182\047\136\072\211\218\215\215\181\034\242\152\140\202\009\169\095\134",
        "\230\239\067\034\242\045\017\185\176\006\093\107\068\228\038\017\057\144\211\246\184\197\141\233\049\029\171\029\123\237\218\148\249\167\233\235\058\101\086\083",
        "\230\015\244\053\081\198\159\159\001\118\095\068\098\173\145\169\177\136\244\244\243\200\124\103\149\136\108\018\145\255\166\250\104\002\194\033\029\179\229\193",
        "\196\001\112\232\191\075\068\230\060\014\110\191\136\188\053\213\079\092\131\190\056\037\161\107\069\228\001\143\066\050\167\099\111\052\019\154\074\254\149\158",
        "\167\247\079\068\228\204\134\140\079\215\200\048\104\070\068\110\243\032\044\118\172\087\054\153\009\077\036\255\010\067\140\015\230\223\105\250\232\121\096\124",
        "\186\246\204\210\180\197\211\094\229\198\125\069\221\153\048\174\022\228\118\254\117\026\224\136\027\218\019\078\211\217\001\092\150\242\027\085\213\217\173\202",
        "\056\078\012\098\027\240\225\134\218\090\098\094\047\085\045\109\044\237\104\028\000\092\195\023\041\195\150\052\052\076\018\253\238\019\026\245\058\084\193\249",
        "\101\093\213\195\012\059\036\170\096\132\217\024\195\078\224\141\013\221\035\137\182\117\084\045\254\093\227\128\080\021\000\235\215\249\053\176\210\048\176\073",
        "\160\036\002\046\102\020\042\044\051\110\178\062\095\161\109\028\074\001\087\214\086\172\207\175\006\246\000\167\151\068\218\170\010\211\191\128\183\168\255\168",
        "\146\177\086\133\129\206\175\179\018\184\071\095\135\013\077\242\068\009\252\174\050\191\095\145\249\139\212\194\254\033\176\023\120\084\235\062\224\046\096\035",
        "\176\172\130\225\229\188\156\143\003\155\012\032\077\092\048\245\120\084\065\131\136\085\123\216\233\097\227\114\058\126\034\034\071\068\228\133\070\167\047\218",
        "\060\017\145\247\136\200\222\010\237\063\033\034\215\024\250\163\146\177\157\046\034\079\041\077\195\134\099\115\188\217\169\060\139\011\250\047\213\130\172\250",
        "\182\221\019\243\109\027\183\086\208\028\028\243\103\083\223\031\040\179\018\195\184\065\138\190\219\012\147\163\018\141\238\051\045\140\111\187\233\035\170\003",
        "\128\035\238\022\109\240\057\241\083\018\101\214\171\149\176\094\069\230\159\168\040\161\067\067\235\029\037\106\173\003\231\108\157\145\142\190\166\197\245\127",
        "\075\153\144\149\049\255\042\207\204\119\012\220\099\102\089\017\243\215\155\254\199\101\204\113\125\189\174\002\008\136\200\189\030\012\180\044\016\174\042\002",
        "\033\206\217\080\006\140\178\208\182\022\184\131\155\232\205\191\048\155\107\150\154\152\000\051\192\215\141\170\059\174\134\226\194\161\055\153\077\049\202\025",
        "\111\164\118\077\085\123\162\106\255\067\229\225\026\019\212\041\212\130\156\042\054\163\154\198\226\012\131\167\105\180\012\117\041\151\069\165\046\007\094\102",
        "\052\166\058\154\073\162\170\234\134\002\192\093\068\109\119\193\051\077\198\186\088\121\057\147\165\234\198\057\234\212\102\224\085\038\160\225\043\132\232\250",
        "\123\164\192\226\117\018\120\185\135\112\163\203\146\126\119\065\127\238\189\039\213\152\138\060\135\056\007\202\203\205\089\170\105\156\161\107\191\006\248\116",
        "\075\193\115\103\049\062\157\051\221\035\179\084\172\165\121\146\150\091\094\094\161\051\033\041\152\205\207\170\033\213\070\114\194\064\121\122\113\154\175\113",
        "\074\242\034\053\076\196\243\210\147\014\037\206\149\060\179\028\088\229\145\134\021\021\218\059\102\232\018\207\066\231\098\229\091\053\116\250\127\065\200\146",
        "\174\101\029\072\015\137\060\131\223\102\186\163\183\172\008\183\246\125\158\249\039\076\124\151\025\179\185\231\149\195\192\065\143\210\120\088\099\200\069\237",
        "\045\170\064\087\083\191\215\070\157\101\110\070\204\003\192\173\077\187\128\045\021\252\051\117\203\210\130\229\064\204\094\180\143\230\071\140\092\042\201\163",
        "\010\104\209\006\187\130\147\073\194\062\103\159\083\227\183\168\247\117\158\147\046\206\113\146\125\065\189\132\062\065\136\076\091\171\011\006\234\222\187\199",
        "\003\035\220\190\246\211\002\021\211\241\224\197\042\028\210\002\243\247\040\079\123\105\129\138\115\116\226\227\192\007\056\153\119\035\030\167\035\154\058\146",
        "\183\206\059\045\232\071\154\254\081\215\083\041\070\235\250\078\129\026\234\232\120\093\170\127\095\099\061\166\188\060\158\181\172\199\005\174\218\135\116\205",
        "\234\225\047\047\210\013\236\018\242\015\205\057\123\225\136\238\071\113\205\089\120\066\105\191\025\120\042\075\250\082\066\247\014\207\075\173\179\161\054\042",
        "\047\251\153\253\079\216\025\231\188\151\199\069\228\002\227\173\044\242\007\221\062\166\063\040\049\180\254\204\164\171\068\057\030\095\068\228\012\017\057\216",
        "\037\103\220\036\220\209\179\037\196\057\079\105\044\034\063\200\112\071\039\169\058\076\209\183\067\068\150\150\196\004\092\223\215\122\116\196\121\115\071\183",
        "\029\144\121\070\037\175\040\032\099\153\247\113\017\249\103\133\246\015\139\200\151\204\012\042\011\200\244\069\228\207\093\012\200\164\221\181\043\069\228\097",
        "\079\146\226\190\191\185\066\080\198\046\083\171\068\228\070\017\185\079\068\158\054\065\153\127\107\210\213\087\068\228\165\025\075\076\145\244\111\240\060\166",
        "\135\149\087\084\201\107\154\102\080\094\128\231\024\101\068\252\169\070\080\222\185\023\034\245\225\028\028\051\040\047\058\142\189\250\010\205\051\060\198\014",
        "\202\079\051\045\197\025\126\191\231\100\106\072\217\009\246\200\012\076\114\062\075\040\079\109\113\154\221\189\192\122\166\152\150\018\143\169\086\185\020\237",
        "\245\006\221\186\150\170\245\190\110\165\218\033\014\119\122\069\140\127\199\094\206\049\168\192\124\199\156\077\058\142\065\067\230\059\097\090\063\046\243\203",
        "\212\208\073\167\038\110\201\088\243\125\214\216\108\204\215\119\037\053\177\107\201\185\219\204\032\250\101\026\068\013\161\065\083\213\197\168\178\011\046\057",
        "\183\237\244\244\093\034\242\242\084\063\117\128\136\082\140\063\071\068\238\246\192\252\078\164\167\183\117\064\195\030\128\184\065\068\150\101\228\251\247\082",
        "\007\051\210\135\052\250\169\012\136\069\106\104\253\221\051\125\083\063\160\209\214\017\037\059\139\030\023\145\207\138\200\121\053\232\058\075\068\062\034\034",
        "\127\204\105\187\019\071\148\186\122\072\079\082\217\016\135\129\251\024\165\179\236\214\000\250\179\204\063\037\121\006\112\158\122\053\047\097\116\206\215\094",
        "\002\210\201\067\122\093\063\166\154\144\125\093\192\156\002\048\103\082\063\206\100\116\149\089\150\107\187\137\193\184\032\142\169\090\187\194\233\198\179\192",
        "\231\082\070\087\211\176\158\148\000\234\235\158\161\052\205\055\171\107\028\154\103\082\183\010\128\013\112\036\140\142\249\127\131\147\167\229\125\029\247\151",
        "\028\075\216\087\219\078\234\015\001\159\002\190\207\252\187\142\232\050\000\089\254\163\112\089\135\007\087\068\221\120\232\126\070\231\191\062\169\254\146\158",
        "\113\039\116\165\136\217\175\142\002\055\002\111\111\155\249\109\207\128\052\200\225\194\166\009\207\128\044\077\230\065\157\013\031\101\116\077\152\187\176\105",
        "\210\051\194\073\188\115\206\029\080\154\046\083\026\251\076\232\214\221\112\105\223\243\232\210\190\188\224\074\184\182\114\074\037\092\220\074\184\186\248\121",
        "\125\117\113\022\016\227\094\222\109\053\172\112\121\183\231\061\162\202\245\245\118\211\012\215\215\183\168\057\133\031\112\232\026\221\005\155\240\130\042\011",
        "\245\055\100\078\153\159\001\015\191\162\020\000\008\000\132\018\000\008\000\132\018\000\008\000\132\018\000\008\000\132\018\000\008\000\132\018\000\008\000\132",
        "\050\161\242\063\013\110\030\079\217\004\248\228\000\000\000\000\073\069\078\068\174\066\096\130"
    }),
    Recorder = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\192\000\000\000\192\008\006\000\000\000\082\220\108\007\000\000\022\171\073\068\065",
        "\084\120\218\237\157\123\180\092\117\117\199\063\231\204\036\065\032\129\064\080\040\021\016\148\135\001\044\022\121\139\210\021\177\150\151\082\173\020\045\098",
        "\021\001\073\165\096\161\139\010\171\086\208\182\032\143\133\218\006\021\016\171\066\021\154\070\064\109\005\022\180\082\162\188\004\108\138\020\052\021\202\203",
        "\038\228\065\020\114\103\230\244\143\189\127\222\205\113\230\222\115\102\206\153\057\103\238\254\174\053\043\107\037\147\123\207\099\127\127\191\189\247\239\187",
        "\247\142\146\036\193\225\152\169\136\253\017\056\156\000\014\135\019\192\225\112\002\056\028\078\000\135\195\009\224\112\056\001\028\014\039\128\195\225\004\112",
        "\056\156\000\014\135\019\192\225\112\002\056\028\078\000\135\195\009\224\112\056\001\028\014\039\128\195\225\004\112\056\156\000\014\135\019\192\225\112\002\056",
        "\028\078\000\135\195\009\224\112\056\001\028\014\039\128\195\225\004\112\056\156\000\014\135\019\192\225\112\002\056\028\078\000\135\195\009\224\112\056\001\028",
        "\014\039\128\195\225\004\112\056\156\000\014\135\019\192\225\112\002\056\028\078\000\135\195\009\224\112\056\001\028\014\039\128\195\209\055\154\021\186\150\200",
        "\095\071\110\248\148\243\026\018\032\210\079\216\125\058\250\241\151\217\223\014\030\027\050\248\115\204\107\140\073\146\012\251\101\181\122\252\251\220\138\237",
        "\072\085\070\007\088\219\227\223\026\250\103\219\031\083\053\008\208\072\173\076\013\096\033\112\032\176\055\176\027\240\027\192\086\192\108\127\037\153\208\002",
        "\086\001\207\002\143\000\015\002\203\245\207\023\083\207\126\156\137\016\013\234\014\150\073\128\088\047\042\252\130\125\129\247\000\111\005\246\112\027\046\005",
        "\143\001\183\002\095\003\238\024\083\034\052\212\240\091\069\236\124\101\016\032\248\247\225\066\222\001\156\010\188\165\203\042\102\099\002\015\130\243\007\192",
        "\073\106\103\181\207\240\046\224\010\224\031\116\007\110\212\060\070\072\047\168\000\091\234\061\175\073\253\125\172\247\058\116\002\216\095\124\032\240\009\096",
        "\081\202\232\109\224\230\040\062\054\232\164\200\240\003\224\227\192\183\107\188\027\216\107\126\011\112\060\240\122\096\123\189\207\103\128\251\129\235\129\165",
        "\121\238\179\072\002\132\095\216\004\062\009\156\165\023\215\078\109\081\142\225\145\033\049\207\253\042\224\076\013\158\155\083\036\035\168\096\166\178\005\188",
        "\006\248\044\112\248\052\223\255\062\240\017\037\254\180\036\040\138\000\225\034\119\001\174\001\014\054\105\057\055\252\209\019\033\236\206\255\005\156\000\220",
        "\083\019\018\204\002\038\128\055\001\255\164\137\146\176\203\197\102\151\075\187\130\047\002\039\002\215\077\071\130\034\008\016\030\228\161\192\215\129\087\232",
        "\069\207\114\219\163\106\153\163\038\176\065\141\227\250\138\147\032\024\255\190\192\045\192\022\230\030\178\220\103\071\023\226\229\083\145\096\080\002\132\007",
        "\248\102\224\102\096\211\140\023\233\024\013\218\102\071\254\067\093\033\171\072\130\112\077\071\001\215\002\155\153\085\063\207\125\254\024\216\203\220\095\082",
        "\164\022\168\161\063\248\016\099\252\109\055\254\202\007\147\193\133\184\022\120\087\197\022\172\200\216\213\201\192\055\251\048\126\107\155\187\033\169\247\164",
        "\151\043\222\047\001\066\154\115\039\245\205\054\077\173\046\014\042\047\128\236\032\041\210\055\168\177\052\042\114\093\109\224\124\096\073\202\223\239\135\076",
        "\137\186\123\244\074\139\246\227\002\069\038\149\249\239\192\254\238\246\212\218\029\090\009\236\003\172\235\146\103\031\118\154\051\006\174\084\163\109\117\057",
        "\219\032\231\057\073\004\252\159\038\103\214\025\082\012\180\003\132\213\255\002\055\254\218\187\067\045\221\197\151\012\176\210\022\101\252\243\144\179\138\019",
        "\141\077\021\113\056\186\053\176\109\047\197\113\220\231\197\238\139\228\249\221\237\161\246\106\224\022\240\110\224\237\035\120\159\077\253\157\059\170\055\113",
        "\120\009\011\234\148\042\131\184\079\253\249\167\205\015\117\009\067\253\099\130\004\184\016\152\099\092\007\134\144\230\108\233\098\250\031\136\048\114\232\222",
        "\068\156\147\173\029\224\072\228\096\194\087\127\042\163\007\026\212\006\218\200\073\235\007\135\116\120\217\068\114\252\071\001\183\035\106\224\145\100\016\227",
        "\062\078\020\063\202\248\023\093\036\061\062\085\185\182\150\089\169\035\115\000\212\025\112\023\056\029\145\164\183\075\218\005\166\074\115\054\170\092\019\028",
        "\242\199\251\232\234\063\046\218\158\032\215\104\233\167\157\050\172\244\039\209\239\180\140\193\037\067\206\220\068\038\064\092\011\060\103\086\213\184\079\161",
        "\091\016\049\190\006\145\171\039\037\188\223\162\211\156\067\045\137\012\171\193\251\140\022\187\089\115\163\183\018\226\184\203\119\214\166\140\123\158\126\191",
        "\209\195\048\147\001\211\118\089\211\150\079\002\159\007\190\003\252\068\239\101\007\224\119\128\015\001\187\246\233\158\134\093\238\143\129\027\011\038\182\077",
        "\115\094\085\080\154\115\104\021\097\145\121\185\043\244\001\119\106\040\105\238\116\089\217\054\002\015\003\015\032\213\084\143\001\079\168\241\175\050\068\137",
        "\016\033\214\060\068\130\187\011\082\213\182\015\082\220\179\105\202\080\139\222\033\131\065\047\005\078\065\042\193\186\097\051\077\080\156\210\007\009\018\163",
        "\173\223\089\119\150\168\000\034\216\052\231\055\074\202\244\076\117\063\000\187\035\178\136\095\171\019\104\230\056\081\123\173\110\145\073\205\050\063\237\212",
        "\042\191\006\184\013\184\009\073\189\061\154\241\231\172\214\063\239\075\253\253\014\192\065\154\028\088\132\136\001\041\080\013\027\012\121\025\112\172\201\160",
        "\180\141\113\134\251\219\128\020\031\117\128\015\231\036\065\164\255\111\075\224\000\036\039\031\015\088\059\016\210\172\059\170\191\191\119\213\188\135\102\014",
        "\255\240\160\154\185\063\157\212\074\124\047\114\202\184\076\221\136\110\101\118\201\020\217\021\155\246\141\140\113\254\076\063\215\033\135\046\191\007\124\064",
        "\099\165\134\249\089\113\159\247\016\003\079\003\239\055\134\062\209\195\173\011\018\225\143\032\234\220\133\057\119\235\240\221\055\042\001\162\130\212\156\203",
        "\052\211\083\057\219\201\243\082\126\171\070\062\190\173\060\187\005\056\002\209\188\252\189\026\127\195\004\141\152\192\182\173\159\078\151\012\080\008\216\108",
        "\016\028\012\059\196\006\171\016\125\205\155\245\115\067\170\068\052\233\131\000\145\094\247\115\230\224\104\186\239\183\145\188\126\094\023\038\074\189\235\164",
        "\238\105\206\034\008\016\086\210\221\106\112\240\213\049\089\146\255\004\222\137\148\208\125\075\095\102\211\024\200\032\105\195\244\239\108\027\087\043\236\038",
        "\119\152\223\127\151\249\251\118\014\034\135\221\235\102\227\162\100\117\249\110\005\094\048\187\080\030\002\236\098\174\053\170\115\154\115\080\002\216\135\254",
        "\138\138\019\160\101\250\014\093\000\236\167\043\112\108\030\126\171\228\180\101\146\202\008\053\116\007\058\024\056\003\088\111\012\036\171\065\173\069\004\107",
        "\073\014\194\038\234\054\061\158\115\037\015\239\118\001\082\128\082\251\052\103\081\046\208\092\125\040\085\037\064\240\045\031\085\215\227\060\224\023\230\252",
        "\098\020\069\224\237\084\016\122\153\006\151\063\200\089\132\146\244\185\083\117\006\216\225\242\118\233\104\152\221\247\106\224\092\189\191\168\234\217\194\056",
        "\071\064\051\187\226\165\126\075\017\117\234\157\041\087\167\010\089\168\224\126\173\208\224\244\010\227\207\039\211\024\255\022\192\111\246\097\148\047\071\082",
        "\182\101\047\090\101\171\057\043\065\128\042\073\001\210\198\213\004\046\069\082\132\171\141\139\145\084\212\069\219\136\228\233\207\078\101\137\186\173\194\193",
        "\007\095\148\035\147\020\098\141\131\129\205\075\148\053\012\075\205\233\237\209\167\200\244\052\128\115\144\118\031\141\002\242\214\221\220\128\034\155\118\117",
        "\140\225\092\196\100\106\179\151\164\034\188\159\197\192\038\025\072\096\187\036\252\025\051\064\205\057\083\009\016\086\254\115\128\191\049\074\213\206\128\034",
        "\173\166\241\217\147\030\221\215\154\005\084\042\181\212\128\190\132\180\041\105\244\112\135\002\161\119\006\046\079\185\083\105\130\054\077\018\224\092\228\220",
        "\166\044\197\110\109\210\156\227\072\128\176\202\092\166\198\063\171\207\028\059\038\083\147\164\206\002\064\210\119\243\245\051\183\203\121\129\061\003\232\135",
        "\012\161\117\204\087\116\181\238\149\227\015\228\056\009\105\012\053\203\184\120\246\019\174\235\092\205\194\148\101\252\113\157\210\156\117\026\144\145\103\229",
        "\095\134\164\021\251\245\247\027\038\075\003\114\130\187\159\174\154\175\067\228\013\219\000\047\099\082\051\244\115\228\196\247\071\072\175\153\229\192\083\003",
        "\054\160\157\208\251\185\024\120\021\112\090\015\055\034\252\236\211\212\183\191\028\145\115\252\175\026\223\182\250\247\139\053\200\238\148\104\252\029\224\047",
        "\145\118\139\157\186\079\026\154\078\012\023\078\018\231\035\066\177\249\035\212\002\133\124\242\074\228\164\114\253\084\213\254\025\058\034\128\072\127\223\135",
        "\028\086\045\200\121\061\107\117\251\255\050\162\043\218\104\220\145\078\031\238\087\162\025\172\253\167\088\189\237\223\191\128\008\247\058\234\130\108\222\229",
        "\059\253\010\200\158\067\014\195\172\032\206\158\042\063\001\108\087\146\108\122\168\098\184\184\102\005\042\019\192\113\106\124\121\013\205\246\196\121\007\114",
        "\058\251\029\164\065\212\002\038\235\002\166\146\066\088\023\104\011\224\024\228\176\237\062\036\253\023\190\215\236\067\158\221\214\123\091\051\133\132\193\158",
        "\107\108\002\188\026\081\231\110\222\229\220\161\076\172\077\181\038\196\135\228\149\191\250\055\128\191\069\154\159\054\115\186\027\077\083\246\183\012\233\101",
        "\116\128\049\166\224\207\055\077\054\041\029\100\198\169\032\056\049\070\183\016\057\000\186\067\179\034\121\181\238\129\052\043\053\030\152\170\189\119\108\126",
        "\127\039\037\243\030\214\106\220\240\041\145\195\119\125\030\065\186\078\231\241\181\173\054\229\093\234\183\031\221\067\187\211\111\230\168\097\118\143\067\129",
        "\239\049\041\069\206\147\066\013\190\255\149\074\164\233\238\211\246\103\242\198\004\099\076\128\224\203\157\173\126\111\086\109\139\085\097\126\012\105\220\187",
        "\021\210\057\056\078\073\160\007\061\056\139\205\046\051\007\248\156\102\108\146\156\036\008\215\112\102\013\235\046\156\000\037\150\001\222\174\174\075\158\213",
        "\063\124\247\098\068\028\055\161\070\053\071\013\107\157\241\183\155\125\196\020\189\126\103\136\085\078\067\070\021\037\057\086\233\112\191\247\033\233\209\184",
        "\070\125\252\157\000\148\055\004\237\083\244\087\137\244\049\093\077\055\050\121\094\240\057\117\085\118\213\207\001\192\095\107\086\041\046\128\004\145\041\006",
        "\057\014\209\242\231\013\078\035\228\140\163\147\083\206\092\198\056\219\110\031\039\192\144\086\255\024\169\215\189\045\135\204\033\248\252\199\234\202\031\140",
        "\255\105\068\041\186\024\209\173\060\131\228\246\191\015\252\133\018\097\069\065\036\192\144\224\100\224\079\115\200\004\194\125\175\096\178\042\171\051\130\231",
        "\063\145\154\061\220\161\122\045\098\198\154\000\225\033\047\049\070\145\245\160\102\039\013\038\195\202\187\017\073\125\222\137\168\090\027\169\236\206\108\053",
        "\184\035\153\172\253\077\010\108\061\120\017\114\208\214\202\089\163\251\217\017\073\208\035\036\053\060\095\227\038\251\231\252\113\234\005\219\172\176\241\055",
        "\213\079\191\033\199\248\203\176\090\254\029\082\220\253\162\250\252\075\052\003\052\091\201\144\254\093\027\245\223\126\170\238\208\069\005\009\187\034\147\045",
        "\250\002\146\034\109\103\040\085\012\043\254\109\072\106\116\167\033\021\150\004\162\109\161\113\072\175\107\156\087\247\019\224\170\239\000\193\216\111\085\055",
        "\037\139\031\028\130\222\035\129\183\025\193\025\192\087\051\184\080\161\128\227\122\035\081\072\010\236\194\188\055\210\183\039\139\076\033\049\059\215\210\062",
        "\078\188\139\032\194\150\102\197\079\127\252\028\096\072\088\150\035\240\010\217\150\191\050\134\027\107\112\251\104\006\181\104\240\109\031\071\052\063\020\232",
        "\235\134\214\131\231\144\093\163\031\126\247\141\035\122\087\009\213\110\017\057\182\004\072\140\220\246\223\050\150\004\134\195\168\195\144\249\177\086\163\146",
        "\183\036\178\140\018\202\016\155\108\015\252\065\070\013\077\184\231\187\117\023\140\135\108\124\158\005\026\113\240\251\176\250\191\121\090\123\156\100\008\019",
        "\153\146\194\087\101\024\208\029\094\238\118\136\026\180\140\224\051\065\058\048\103\201\236\132\029\237\121\100\172\041\035\202\006\225\231\000\140\164\161\213",
        "\253\102\165\076\166\049\220\182\250\166\111\053\065\167\141\037\142\205\224\123\135\223\115\004\034\052\107\021\076\128\240\172\247\039\123\123\201\240\239\247",
        "\020\236\146\057\106\016\003\060\148\243\030\014\212\192\173\099\012\055\184\070\139\213\232\066\182\039\045\118\011\057\251\173\144\142\018\073\009\207\038\050",
        "\233\220\195\114\062\255\135\124\024\201\204\033\064\120\201\143\229\252\254\129\093\220\132\200\164\237\254\025\145\015\111\236\114\168\051\129\116\081\088\010",
        "\188\178\036\002\088\028\156\211\029\252\105\042\152\118\140\041\001\172\225\253\044\163\223\155\164\218\249\069\061\002\208\061\144\083\223\179\148\008\179\116",
        "\135\216\017\057\173\189\027\145\072\180\075\124\046\225\231\238\153\234\226\054\157\059\248\020\034\004\244\029\128\241\063\008\139\076\127\254\172\110\005\211",
        "\004\174\129\004\091\033\061\051\063\137\164\059\219\186\226\111\146\170\059\040\123\119\219\014\169\165\221\144\209\168\159\215\207\038\110\178\051\227\036\216",
        "\078\062\201\178\229\111\166\046\204\084\126\114\108\138\088\102\033\157\022\232\209\066\189\108\204\071\106\142\055\100\204\114\173\215\231\177\192\101\210\051",
        "\071\010\145\039\229\055\039\227\234\024\153\019\222\036\085\216\050\076\204\206\185\154\015\210\242\197\049\070\093\033\134\050\059\214\225\065\112\221\048\193",
        "\175\139\220\168\120\111\163\141\110\126\078\000\166\080\027\206\207\145\251\094\143\200\005\234\114\088\180\038\231\245\206\205\249\060\028\053\151\066\052\140",
        "\228\054\107\218\244\137\026\016\032\092\219\211\166\175\081\022\108\206\100\223\031\199\024\019\192\106\100\094\153\113\197\011\247\240\096\013\008\016\238\109",
        "\005\047\149\095\076\151\054\221\022\153\068\233\135\096\051\072\012\183\115\070\002\132\239\223\085\035\023\225\174\156\228\222\041\053\002\202\049\003\130\224",
        "\061\115\174\170\119\034\121\245\070\133\087\202\134\169\244\202\163\238\124\173\139\225\102\014\001\194\053\237\067\182\082\200\016\051\060\139\180\079\073\042",
        "\050\025\134\030\085\110\015\032\003\252\162\028\050\143\125\061\000\158\121\098\184\133\072\211\215\036\227\048\063\128\047\086\056\199\159\152\025\090\089\218",
        "\164\068\166\007\232\027\156\000\051\139\000\225\197\031\146\081\162\016\164\012\223\066\090\040\198\021\059\057\013\187\212\106\100\142\112\150\249\101\118\039",
        "\220\126\068\211\022\189\036\114\196\129\240\081\025\031\186\045\034\191\096\132\189\116\166\035\232\101\102\142\089\146\113\087\059\098\132\213\096\094\018\057",
        "\226\096\241\119\145\146\198\044\069\228\097\008\221\087\144\022\040\205\138\196\002\065\097\186\018\184\036\099\131\175\200\184\073\199\142\217\169\189\019\032",
        "\135\027\180\000\105\115\146\181\037\119\080\086\158\098\164\006\163\220\178\109\125\242\135\201\174\254\012\239\229\032\164\142\097\088\238\079\184\174\117\072",
        "\233\230\238\250\251\237\159\187\051\089\160\211\113\049\092\249\056\021\233\235\211\201\209\092\246\001\224\116\164\047\231\132\233\015\196\008\052\063\179\144",
        "\062\159\223\238\099\064\246\169\169\022\241\195\188\238\135\128\095\246\248\247\023\125\007\024\142\027\212\065\202\007\015\204\049\142\039\204\017\091\130\052",
        "\194\157\053\034\225\089\032\222\050\164\247\104\086\151\204\182\119\252\253\017\141\033\138\144\147\231\216\012\012\105\140\227\060\130\184\006\179\001\000\254",
        "\060\167\043\019\118\130\197\192\117\136\254\126\098\136\238\080\048\254\219\129\227\141\075\151\228\104\162\117\134\094\119\123\132\051\217\122\125\060\006\024",
        "\242\046\112\012\147\245\186\141\028\190\119\140\204\000\091\098\220\160\118\201\070\019\042\206\150\106\006\231\023\057\098\145\216\140\114\058\185\206\227\071",
        "\157\000\197\239\002\023\155\235\141\114\228\176\099\245\165\207\052\004\106\021\188\146\037\038\011\213\080\159\255\088\053\254\060\103\018\097\245\191\016\169",
        "\114\243\242\071\039\192\175\154\222\238\011\252\073\206\097\019\137\241\161\047\069\230\003\220\099\166\170\183\007\024\178\141\153\013\022\074\045\031\065\102",
        "\144\157\099\124\229\078\206\086\234\111\215\079\219\087\127\039\064\218\053\184\000\105\112\213\202\113\237\137\009\140\239\212\128\250\116\036\149\215\048\179",
        "\002\090\102\103\232\117\002\218\049\223\179\179\193\158\069\134\071\255\054\210\204\182\097\126\078\158\222\161\091\035\051\001\170\174\250\236\056\001\070\163",
        "\015\218\220\004\181\121\079\037\091\102\230\214\229\072\031\161\147\144\105\049\129\032\205\030\035\082\237\048\141\240\061\116\055\057\003\216\011\248\004\210",
        "\186\036\239\196\248\200\016\224\026\068\246\144\084\252\221\204\029\023\018\212\169\040\062\248\238\251\000\159\209\032\177\153\115\136\092\199\024\220\058\068",
        "\060\247\069\228\144\231\080\036\229\186\080\141\112\075\037\090\032\207\026\224\073\164\105\239\114\205\240\252\176\203\044\226\118\031\239\096\002\153\103\118",
        "\068\065\131\057\202\108\090\214\001\110\066\014\027\091\117\151\071\068\073\146\100\057\089\157\143\180\042\156\095\129\192\044\024\200\217\200\036\151\208\215",
        "\179\159\093\037\238\225\170\204\069\154\104\133\214\037\027\017\013\207\218\041\134\112\039\003\204\017\059\030\057\236\107\013\048\183\184\072\197\234\115\192",
        "\046\250\103\148\106\033\019\226\154\243\129\115\205\078\016\087\084\125\011\114\122\253\227\110\009\137\058\182\069\009\059\193\133\234\123\095\211\039\009\108",
        "\221\064\156\106\156\181\158\222\053\187\013\099\004\157\001\198\152\134\107\094\100\078\186\027\021\095\077\109\082\225\060\164\014\123\201\136\078\171\103\108",
        "\091\148\200\248\217\087\003\127\100\070\026\069\003\102\115\218\093\166\176\167\079\063\219\005\164\081\131\219\115\056\210\180\055\169\153\222\063\196\076\087",
        "\104\214\107\067\142\041\158\078\128\130\072\016\086\236\047\003\031\077\101\102\138\018\177\217\079\082\208\243\014\059\216\241\136\062\104\179\154\190\139\160",
        "\115\186\017\073\047\063\105\238\109\236\008\080\197\064\039\050\018\131\079\107\096\028\210\143\085\116\237\154\230\164\248\092\117\123\162\154\023\186\135\157",
        "\247\030\068\185\250\096\031\137\137\090\016\160\085\209\155\178\238\208\098\205\204\188\154\151\158\202\086\225\025\135\149\241\229\234\242\156\095\225\224\177",
        "\159\157\160\001\252\015\240\070\224\095\235\068\130\172\015\127\029\176\170\194\157\009\130\129\029\140\204\000\056\201\172\182\141\017\025\089\156\090\245\223",
        "\137\204\032\056\198\016\116\092\100\014\225\057\175\067\070\212\126\201\144\032\169\051\001\236\129\204\179\021\111\205\017\210\145\091\001\159\007\190\011\028",
        "\160\127\215\049\043\113\153\070\023\153\211\229\016\088\047\004\190\161\159\029\076\000\089\101\221\213\106\053\230\188\036\008\113\217\251\145\083\251\102\031",
        "\157\190\043\183\003\132\239\252\119\013\122\211\052\076\042\115\017\210\128\234\106\224\117\102\037\014\099\088\139\034\067\048\250\166\249\221\109\068\178\113",
        "\009\112\175\174\254\157\026\168\059\237\072\166\118\031\035\153\058\230\061\156\135\028\150\197\021\108\082\208\087\022\232\135\053\076\147\002\156\008\220\135",
        "\020\166\216\009\144\109\179\195\053\013\041\226\105\102\228\198\198\224\045\225\130\047\124\024\082\151\252\000\034\147\152\099\140\169\046\245\023\015\014\016",
        "\159\036\117\074\147\054\115\060\148\187\114\212\230\086\169\176\062\248\167\071\235\231\081\228\040\255\038\205\094\172\205\185\058\165\087\196\077\145\225\220",
        "\111\067\186\088\236\213\197\045\104\212\076\115\245\189\002\118\251\116\154\116\025\210\231\169\082\082\143\233\164\016\086\014\049\027\145\251\238\088\195\083",
        "\191\036\165\003\010\120\070\119\135\123\117\213\091\201\100\231\230\117\169\020\229\060\036\103\191\173\062\131\133\136\068\251\245\076\054\242\077\023\227\068",
        "\053\123\070\145\174\214\059\107\204\023\021\224\242\134\096\120\071\224\155\192\222\067\034\065\038\041\068\022\002\216\155\248\002\240\129\138\007\114\089\075",
        "\253\122\185\036\191\212\207\170\212\195\218\026\120\153\057\184\234\182\237\199\053\078\107\134\235\255\046\050\112\188\072\191\061\184\164\243\052\025\112\248",
        "\016\072\080\040\001\194\013\028\130\200\135\059\140\071\159\154\196\156\242\070\057\086\237\182\249\063\209\152\060\139\224\042\190\007\248\090\009\185\252\134",
        "\033\217\149\026\155\149\041\254\203\068\128\056\231\234\112\167\250\205\081\029\117\031\211\100\112\026\102\203\239\037\133\072\204\203\108\142\240\140\161\140",
        "\093\049\070\196\109\203\074\122\191\149\076\147\198\057\191\155\032\237\253\198\185\078\053\154\066\012\055\174\247\029\098\157\037\037\183\152\175\092\154\052",
        "\171\011\148\054\140\187\153\204\173\123\221\106\253\141\031\013\254\247\048\050\240\100\008\025\200\022\146\057\187\086\099\171\034\235\160\011\117\129\236\015",
        "\108\001\103\021\148\033\112\084\199\253\057\015\201\124\197\067\122\175\149\080\147\198\125\006\074\183\240\082\189\135\163\190\129\111\019\184\021\184\170\143",
        "\122\102\106\162\038\141\138\112\129\210\090\252\077\245\194\119\245\022\030\181\246\251\087\035\117\214\079\140\176\173\124\025\105\210\224\177\172\065\202\059",
        "\087\119\243\090\226\001\142\203\215\003\199\033\057\243\104\220\090\230\141\057\236\193\224\009\192\227\035\214\235\148\161\038\013\153\187\135\213\248\187\186",
        "\118\241\128\091\231\253\192\123\205\207\113\018\212\195\248\195\251\059\029\153\170\083\133\089\010\083\165\073\147\001\118\128\235\166\178\245\126\092\160\110",
        "\145\252\113\026\201\227\238\080\045\050\062\049\082\070\122\073\005\227\184\200\008\231\078\070\082\179\073\206\094\073\097\119\123\074\093\244\158\253\089\227",
        "\130\090\148\092\007\188\027\120\161\142\117\161\051\004\045\147\115\063\189\162\198\223\075\077\218\206\113\056\103\079\246\063\196\164\018\053\041\171\040\062",
        "\144\224\235\136\020\248\081\179\165\186\075\084\141\085\191\101\090\056\030\141\116\198\171\122\006\207\166\073\223\155\106\108\220\238\210\182\178\157\042\133",
        "\061\019\184\121\186\204\086\092\112\179\170\229\200\104\157\107\141\076\160\229\068\024\169\225\135\122\135\127\209\119\115\099\141\210\215\033\077\250\143\200",
        "\089\193\067\041\217\138\253\004\121\202\074\164\185\240\165\089\210\186\131\198\000\244\072\103\129\084\065\125\028\145\013\147\106\066\229\045\191\203\205\238",
        "\216\122\136\149\192\167\016\037\047\035\200\245\023\105\087\179\144\062\080\199\003\123\002\219\152\084\238\010\224\006\228\060\099\125\214\251\044\154\000\233",
        "\246\121\155\104\032\243\065\189\224\180\036\121\044\071\111\142\104\142\111\148\074\062\252\004\073\039\126\006\201\133\071\053\079\087\167\211\180\243\144\218",
        "\140\008\248\185\146\128\188\036\047\131\000\221\046\098\054\146\223\061\001\120\019\162\173\119\020\143\117\136\098\247\171\136\170\243\249\026\175\250\211\053",
        "\068\235\076\081\010\155\148\033\134\027\068\110\220\074\021\150\236\135\244\144\217\011\233\227\179\141\050\186\089\179\022\129\163\170\217\237\032\165\156\171",
        "\117\165\255\017\082\198\184\028\073\253\081\064\227\222\186\168\118\025\100\130\125\217\004\072\051\183\219\140\174\008\025\134\061\223\180\035\119\048\237\161",
        "\209\042\093\241\219\093\092\133\168\192\118\142\099\141\097\017\160\027\025\162\084\135\102\071\255\190\113\156\170\110\115\084\152\000\189\148\122\238\246\244",
        "\231\014\185\193\083\239\009\049\254\034\029\222\030\221\225\112\002\056\028\078\000\135\195\009\224\112\056\001\028\014\039\128\195\225\004\112\056\156\000\014",
        "\135\019\192\225\112\002\056\028\078\000\135\195\009\224\112\056\001\028\014\039\128\195\225\004\112\056\156\000\014\135\019\192\225\112\002\056\028\078\000\135",
        "\195\009\224\112\056\001\028\014\039\128\195\225\004\112\056\156\000\014\135\019\192\225\004\112\056\156\000\014\135\019\192\225\112\002\056\028\078\000\135\195",
        "\009\224\112\056\001\028\014\039\128\195\225\004\112\056\156\000\014\135\019\192\225\112\002\056\028\078\000\135\195\009\224\112\056\001\028\142\026\226\255\001",
        "\051\165\247\087\026\127\118\235\000\000\000\000\073\069\078\068\174\066\096\130"
    }),
    Split = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119\056\000\000\010\071\073\068\065",
        "\084\120\218\237\157\107\172\092\085\021\199\127\231\156\185\197\222\154\002\069\077\081\177\133\042\080\065\081\033\002\062\130\010\138\018\034\024\163\034\138",
        "\154\248\036\042\062\176\031\048\190\099\099\140\130\004\162\033\065\197\247\197\071\226\131\196\043\001\031\031\020\136\138\021\212\182\212\090\091\081\010\038",
        "\037\218\098\044\247\206\204\242\195\094\203\217\247\048\119\238\156\115\246\121\245\206\078\078\102\238\157\153\243\248\255\215\094\175\189\246\222\145\136\048",
        "\105\245\181\120\002\065\189\173\211\146\251\140\114\254\078\038\004\020\239\161\017\208\043\216\195\251\019\002\242\129\103\192\173\002\086\100\252\125\023\056",
        "\048\228\092\019\002\198\084\057\125\096\003\176\025\120\030\176\050\131\058\018\096\014\184\019\248\008\240\187\166\146\016\053\208\011\138\021\192\099\129\095",
        "\002\071\023\060\223\127\128\023\001\191\006\146\002\234\108\217\120\065\145\018\240\105\005\255\097\253\059\207\049\167\234\235\090\239\188\147\030\048\006\248",
        "\171\128\093\192\099\003\121\065\061\224\201\192\158\166\169\162\166\198\001\135\001\083\005\128\079\147\218\001\166\039\070\056\155\228\074\224\243\133\214\253",
        "\137\039\032\162\189\074\014\021\002\162\064\210\239\159\047\014\120\046\022\033\052\179\157\105\042\001\243\250\128\018\176\055\205\005\180\081\168\107\124\166",
        "\098\248\091\224\022\253\044\019\009\077\035\064\084\082\015\168\015\127\174\002\055\149\209\024\027\016\093\253\237\054\053\192\069\060\161\216\115\016\190\012",
        "\188\058\245\249\079\129\075\128\189\089\012\125\147\227\128\103\104\028\016\194\120\158\007\204\022\136\003\034\047\056\252\001\112\129\146\155\022\230\059\128",
        "\179\244\179\177\236\088\019\189\160\190\062\236\022\224\108\224\087\192\193\012\134\217\087\057\191\007\206\087\240\227\000\224\207\040\248\243\010\184\127\204",
        "\001\103\000\175\208\239\038\109\237\001\195\114\065\235\213\053\093\013\220\170\175\146\242\066\236\253\203\128\191\170\020\254\165\096\046\040\013\254\069\122",
        "\222\206\034\185\167\024\184\030\120\135\126\167\219\086\035\076\074\138\118\235\235\170\049\164\120\135\006\113\190\171\216\013\004\254\188\103\143\130\096\218",
        "\105\168\228\155\196\246\134\120\071\075\117\089\031\236\222\144\115\246\075\002\223\028\136\219\218\152\138\136\060\227\235\003\116\056\112\034\112\010\176\017",
        "\056\001\056\103\009\032\126\001\252\017\184\007\184\011\216\010\236\075\093\043\025\225\230\230\001\223\212\210\014\224\052\092\002\112\044\155\085\055\001\209",
        "\016\227\248\020\224\197\170\203\079\003\214\022\188\198\062\053\198\179\234\171\223\157\210\000\062\017\069\193\191\080\093\222\198\187\161\105\224\167\213\123",
        "\184\004\120\033\011\007\095\252\052\066\052\134\119\225\003\154\164\098\007\081\215\246\155\192\119\129\007\189\239\249\041\133\172\224\111\085\143\237\254\204",
        "\006\095\068\170\062\018\239\253\106\017\121\175\136\236\148\133\109\094\068\186\034\210\151\226\173\175\231\154\079\253\255\062\017\249\152\136\060\046\117\127",
        "\051\250\249\220\018\231\181\243\253\073\068\214\014\121\182\177\142\042\129\143\068\164\163\239\059\034\114\153\136\236\242\030\168\027\016\244\081\205\174\099",
        "\237\001\017\249\176\136\028\039\034\223\079\129\091\042\248\034\082\153\010\242\187\229\089\192\103\085\191\251\254\115\213\065\161\169\054\243\004\015\002\143",
        "\210\251\140\051\170\157\220\035\109\085\016\144\120\015\186\025\216\228\249\230\117\000\063\140\136\190\119\159\073\085\224\087\065\128\069\131\027\128\175\002",
        "\207\245\220\179\166\165\065\100\137\100\095\112\240\203\038\192\192\063\027\184\017\120\204\136\048\190\233\205\122\070\080\240\203\076\198\077\041\216\023\001",
        "\063\081\240\123\129\193\239\235\053\186\148\059\198\107\234\105\187\006\129\193\192\047\171\007\116\060\240\103\074\082\057\195\012\101\191\004\129\050\112\246",
        "\002\079\005\254\077\224\210\150\184\100\240\251\037\130\191\021\248\012\240\041\224\055\148\087\237\032\192\026\224\141\094\048\024\240\236\225\003\172\023\136",
        "\072\207\059\066\054\059\223\023\069\100\069\234\250\031\079\125\039\084\243\227\146\215\121\113\076\016\220\066\169\032\147\190\245\184\161\196\035\075\148\252",
        "\109\192\201\250\247\148\103\036\251\192\207\052\149\177\148\059\153\215\085\237\227\198\130\131\085\217\133\000\200\018\088\083\234\237\172\041\073\031\155\122",
        "\249\161\007\254\188\030\150\243\153\073\233\238\144\185\043\123\198\111\003\071\140\225\182\086\070\128\073\194\039\129\211\213\006\036\148\215\254\203\035\007",
        "\215\171\136\045\098\125\182\245\192\117\161\132\044\014\000\126\023\087\158\177\169\002\240\241\198\013\134\181\199\151\124\109\115\050\094\003\188\042\132\170",
        "\139\011\118\075\209\110\121\157\215\077\163\146\065\144\049\212\084\021\002\112\077\008\085\020\023\148\254\062\240\054\224\233\021\073\127\019\154\141\099\172",
        "\005\062\084\084\021\197\005\164\191\135\027\036\191\162\161\185\157\050\155\009\223\165\192\019\138\144\016\023\184\001\001\222\082\244\006\090\218\108\216\114",
        "\090\109\095\110\053\020\023\144\254\149\192\229\161\220\177\150\246\002\019\194\181\138\073\092\005\001\118\225\011\128\099\150\161\244\015\083\195\111\202\139",
        "\103\030\224\204\211\120\051\045\152\135\091\129\065\070\243\068\022\015\069\101\018\096\041\135\013\184\161\069\088\222\179\237\013\143\019\129\231\228\113\070",
        "\226\156\140\159\171\254\127\102\198\015\193\102\026\225\124\079\053\149\070\128\093\236\188\060\023\059\196\213\208\075\061\187\016\149\065\128\185\094\143\006",
        "\158\061\081\063\011\112\001\087\058\185\046\171\087\024\231\096\250\036\220\244\081\153\244\128\005\222\208\020\112\106\086\092\227\028\076\159\162\175\189\009",
        "\246\255\111\230\013\062\171\010\055\116\099\067\030\118\148\141\170\171\109\028\227\030\115\019\096\039\221\080\163\001\022\220\076\153\197\218\202\154\013\241",
        "\122\079\016\162\144\004\068\158\116\029\083\019\001\150\234\222\049\068\202\236\253\029\053\027\226\163\113\249\161\210\122\064\164\094\080\213\205\006\062\102",
        "\113\021\118\233\057\005\246\249\143\112\115\180\058\184\069\062\170\086\073\043\201\056\171\051\171\013\056\028\055\224\094\117\015\176\107\093\057\226\218\022",
        "\133\110\198\205\041\059\204\035\170\042\034\086\103\197\039\206\001\068\029\085\204\054\121\251\174\017\198\214\106\144\246\168\167\246\062\220\108\201\164\066",
        "\034\050\227\211\166\064\106\156\009\118\166\038\247\003\087\227\038\123\215\065\196\033\069\128\057\000\054\097\111\169\146\118\035\161\211\006\034\178\018\176",
        "\159\193\188\042\169\088\250\001\222\201\096\252\033\241\060\163\152\071\206\005\235\142\073\068\072\018\050\227\147\149\128\030\110\010\102\213\173\163\064\093",
        "\140\027\129\242\087\083\241\215\234\073\134\244\134\197\136\120\015\174\194\045\036\009\007\113\117\075\193\123\128\255\112\255\168\161\007\248\170\232\122\224",
        "\011\184\074\140\021\250\012\079\074\165\071\198\033\226\026\092\033\217\039\002\144\096\088\060\000\060\084\150\010\178\046\190\171\070\002\172\038\231\082\245",
        "\136\182\233\177\093\131\176\087\102\036\034\006\062\010\252\156\252\139\121\248\088\236\241\174\091\138\010\066\031\184\110\163\108\064\029\007\028\175\001\208",
        "\233\192\247\128\219\051\016\097\118\224\198\130\066\101\191\219\158\053\070\202\147\011\186\187\001\030\084\194\194\138\101\255\253\025\025\137\128\124\139\121",
        "\012\211\014\091\202\244\130\076\071\254\001\248\023\163\107\052\171\084\073\113\234\253\082\068\152\250\233\120\118\229\229\005\162\123\179\143\061\220\210\101",
        "\100\177\039\089\123\064\172\224\223\153\245\066\021\187\214\163\136\048\245\211\085\111\234\237\184\018\155\177\023\089\090\164\023\237\100\176\062\081\105\107",
        "\198\217\131\205\226\102\011\054\185\044\037\078\165\040\140\136\091\113\203\142\205\227\022\004\185\144\098\165\149\150\122\190\133\193\068\196\177\085\090\214",
        "\025\050\070\192\073\106\011\170\168\134\014\029\204\197\139\068\206\069\206\027\227\006\229\111\038\227\204\153\060\083\148\140\132\219\084\170\242\118\221\186",
        "\090\122\121\154\036\000\248\187\053\077\050\151\085\005\197\005\186\246\013\180\115\080\062\241\140\112\018\168\087\205\224\198\031\018\050\170\229\060\061\192",
        "\038\102\172\086\163\115\020\203\175\060\061\237\194\158\160\249\165\204\017\117\156\243\194\022\206\127\158\133\195\149\203\169\153\075\251\045\006\201\189\204",
        "\056\228\157\166\106\170\231\072\224\207\184\169\058\109\050\200\033\164\223\150\187\057\089\049\200\037\136\113\129\027\072\112\169\215\171\011\230\081\218\042",
        "\253\049\240\013\092\145\064\238\100\094\145\137\218\038\241\043\113\171\020\174\091\038\182\192\164\255\033\092\029\208\222\034\106\056\046\120\035\017\110\124",
        "\224\093\203\200\022\152\244\095\001\220\071\193\084\118\136\165\010\044\242\187\001\055\083\164\173\107\002\141\011\126\130\091\041\253\028\026\178\096\147\037",
        "\194\166\113\201\168\227\009\191\086\067\083\034\233\072\237\222\051\129\191\135\232\245\033\244\181\049\120\000\183\076\205\195\169\032\229\080\209\251\070\192",
        "\027\128\123\009\052\148\025\007\238\154\091\244\006\019\194\239\003\083\183\234\233\000\031\000\126\204\096\197\093\154\066\128\127\147\223\001\222\207\232\245",
        "\153\219\212\204\166\093\133\171\204\203\148\237\028\199\128\150\113\179\159\211\238\122\165\231\053\068\045\084\059\061\015\252\203\067\074\126\089\004\164\037",
        "\006\037\193\116\104\091\098\132\190\151\114\073\131\031\180\071\087\177\108\229\235\129\047\225\074\072\218\224\162\250\247\184\009\183\202\111\041\224\151\077",
        "\128\079\194\153\192\215\112\219\009\246\168\167\200\055\139\202\249\039\174\000\236\038\074\222\000\052\174\072\154\110\199\149\141\204\048\040\005\233\054\196",
        "\064\167\107\133\110\214\123\189\169\012\157\095\053\001\070\130\037\238\046\214\227\094\006\085\009\117\017\033\044\172\146\120\016\120\055\110\104\113\055\131",
        "\213\192\074\109\085\110\224\224\111\218\176\006\248\032\240\086\220\192\142\017\085\197\098\222\086\045\097\122\126\014\248\058\174\068\241\111\084\188\013\122",
        "\029\059\104\248\058\245\088\224\050\205\033\029\145\146\076\115\093\163\000\146\238\123\097\006\240\065\085\137\087\225\178\185\080\195\134\207\077\217\194\228",
        "\137\184\237\075\094\011\060\109\072\128\039\140\191\038\157\191\161\243\176\065\247\157\184\237\075\190\194\096\194\095\066\206\221\080\219\074\128\111\131\252",
        "\090\207\024\120\062\110\045\138\151\224\214\107\094\017\032\066\223\129\171\007\154\197\021\226\030\244\128\023\106\204\091\053\105\027\171\097\070\111\003\174",
        "\150\255\084\092\217\199\058\220\234\084\211\106\059\252\242\200\253\010\236\253\170\203\239\209\220\212\022\037\160\151\114\143\251\052\032\097\216\196\045\205",
        "\099\070\239\126\183\010\055\003\242\168\148\193\222\135\203\196\030\024\017\147\072\093\170\166\045\004\044\166\162\034\178\237\138\237\111\095\213\167\193\153",
        "\217\166\019\176\088\047\097\136\049\150\212\107\043\090\027\135\014\091\009\116\157\145\240\164\141\104\255\003\235\171\054\109\031\092\166\165\000\000\000\000",
        "\073\069\078\068\174\066\096\130"
    }),
    Settings = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119\056\000\000\006\157\073\068\065",
        "\084\120\218\237\157\075\136\028\085\020\134\191\170\158\025\227\036\065\013\226\099\097\064\152\217\068\093\040\026\162\019\196\103\068\084\162\040\010\234\206",
        "\133\046\116\225\082\112\151\141\232\086\023\046\092\005\087\034\146\248\000\021\084\162\024\005\221\136\081\124\096\124\141\163\193\007\198\232\152\158\238\190",
        "\046\250\092\056\185\212\212\116\059\115\235\158\170\234\003\151\234\233\153\174\186\117\254\186\231\117\255\057\157\057\231\152\072\058\201\039\042\152\000\048",
        "\001\096\034\233\100\170\197\247\158\005\063\187\009\000\213\172\248\028\024\200\040\250\157\003\250\149\061\005\045\137\130\058\162\112\125\179\211\192\022\121",
        "\253\015\112\178\224\051\253\009\000\235\055\051\185\082\228\229\192\045\192\085\192\028\112\166\188\127\028\248\022\248\000\120\013\120\087\173\010\023\211\060",
        "\053\025\128\076\041\238\106\224\113\224\198\017\063\123\024\120\002\056\168\128\024\076\000\024\207\214\015\196\199\061\009\060\170\028\109\095\192\201\148\035",
        "\118\106\116\212\251\251\129\071\128\063\099\129\208\068\000\188\242\102\129\003\192\245\202\254\119\070\060\071\095\249\129\079\128\155\128\159\099\128\048\046",
        "\000\153\065\133\187\002\155\159\001\175\003\215\001\043\226\112\255\143\248\207\030\001\118\139\175\032\000\033\091\099\078\235\078\196\050\089\202\089\176\084",
        "\173\140\240\126\250\098\118\214\171\124\031\041\173\000\023\001\207\137\226\139\242\135\112\104\157\173\107\005\100\193\077\110\053\150\059\228\098\159\123\042",
        "\108\188\018\120\095\189\183\017\171\182\039\247\125\055\240\130\188\238\201\185\207\010\116\052\144\057\049\138\003\047\003\192\043\127\010\120\016\184\007\152",
        "\007\102\012\152\162\129\220\216\034\176\019\088\086\000\188\013\092\035\175\059\027\120\189\012\248\026\184\088\086\133\215\207\155\192\101\114\189\092\128\057",
        "\042\254\231\105\224\175\082\016\156\115\069\035\151\227\121\206\185\247\156\093\217\047\243\156\145\227\165\206\185\129\115\174\031\225\090\061\057\222\038\215",
        "\218\036\199\125\037\159\057\226\156\219\017\232\244\148\145\151\056\218\211\128\151\128\005\160\043\008\091\177\251\043\114\124\043\240\101\123\101\254\049\098",
        "\118\127\237\059\003\071\251\142\138\156\252\223\012\068\103\059\128\087\128\109\171\057\236\188\036\109\127\000\216\037\039\154\081\246\052\245\064\057\184\079",
        "\131\176\113\033\098\180\230\163\171\157\114\092\145\247\191\144\050\070\039\136\196\102\068\119\023\002\143\137\078\059\163\000\224\159\158\251\087\251\144\145",
        "\088\191\043\177\185\118\146\115\017\001\240\231\188\000\056\071\249\133\223\128\095\075\138\157\014\184\075\034\170\094\056\183\188\224\034\003\137\118\230\084",
        "\133\208\162\156\016\007\231\205\193\086\224\140\010\242\149\045\018\249\248\235\044\007\243\008\245\153\009\104\219\139\230\150\151\044\183\014\245\146\204\104",
        "\162\088\170\207\188\192\209\100\018\199\030\165\184\110\110\069\102\129\205\074\249\039\074\158\196\141\148\101\149\017\059\009\086\054\175\178\242\188\083\094",
        "\002\190\047\154\219\106\078\024\224\197\160\148\107\173\252\176\073\108\177\159\115\023\248\038\034\000\254\156\139\192\047\042\015\216\006\156\093\082\083\202",
        "\128\087\129\127\149\079\040\005\192\039\020\207\000\095\042\111\062\048\018\130\102\042\228\219\161\156\029\192\135\196\171\223\251\251\255\088\174\239\075\028",
        "\243\192\233\202\082\232\080\121\026\248\029\216\183\090\120\156\151\032\125\028\184\029\248\074\064\200\013\133\161\254\245\066\048\231\131\042\012\140\229\099",
        "\014\004\186\219\021\100\203\126\076\003\199\128\059\128\031\198\001\064\167\250\159\203\005\158\146\052\188\075\228\029\162\049\067\194\061\098\138\186\050\223",
        "\195\242\132\102\027\108\058\189\114\127\082\032\251\114\196\173\065\233\166\007\124\007\060\011\092\001\028\082\185\213\216\197\056\093\195\152\150\112\106\218",
        "\144\047\200\196\238\119\085\129\236\102\134\219\138\189\013\044\028\250\115\061\036\138\213\197\184\249\192\249\246\129\031\197\230\175\171\024\167\111\178\035",
        "\023\180\046\190\032\247\060\112\239\006\148\163\181\242\015\001\215\042\083\226\070\152\139\091\043\138\028\103\067\198\106\156\061\040\152\227\172\148\164\047",
        "\089\039\008\094\249\075\082\130\088\044\176\229\121\073\221\104\109\165\054\112\075\210\047\249\243\129\055\164\124\220\027\051\171\247\249\207\148\040\125\015",
        "\240\025\017\182\036\155\072\077\244\001\196\018\067\054\132\223\064\241\057\077\111\149\144\122\032\191\247\097\248\020\195\106\235\110\081\126\039\070\082\218",
        "\084\110\168\007\225\015\134\187\088\247\049\220\215\237\040\048\194\240\214\151\011\058\082\005\120\024\184\129\033\095\040\026\073\043\165\009\170\130\155\153",
        "\041\155\061\035\017\210\094\009\015\183\075\001\015\224\111\009\049\063\098\088\191\127\089\074\027\025\241\246\023\146\000\144\138\155\089\244\004\159\203\169",
        "\204\184\099\193\223\052\138\154\104\129\155\169\051\228\126\201\060\025\049\204\172\005\000\086\185\153\089\112\116\017\205\096\050\000\106\193\205\076\158\202",
        "\071\002\160\054\220\204\038\002\080\043\110\102\221\000\088\139\007\105\133\155\153\090\042\229\134\134\231\179\192\205\180\176\105\084\009\055\212\034\055\211",
        "\066\022\030\157\027\234\176\201\205\236\024\048\061\149\114\067\173\115\051\083\075\052\110\168\117\110\102\234\017\149\027\010\246\185\153\169\071\116\110\104",
        "\093\184\153\169\037\042\055\180\014\220\204\228\121\022\021\114\067\045\115\051\083\075\020\110\104\029\184\153\022\050\226\040\220\208\186\112\051\083\075\020",
        "\110\104\093\184\153\022\254\141\042\010\055\084\219\123\203\220\204\212\035\042\055\212\139\053\110\166\005\123\095\041\055\212\034\055\211\130\221\079\198\013",
        "\181\196\205\076\045\149\113\067\045\114\051\173\132\159\107\043\053\194\150\100\173\184\153\022\050\180\024\225\098\109\184\153\077\004\064\131\096\158\155\153",
        "\188\088\084\001\049\203\052\055\147\196\253\067\171\164\038\090\226\102\154\233\031\090\037\057\215\002\055\211\092\255\208\084\244\244\170\185\153\102\251\135",
        "\182\161\115\174\105\142\106\211\001\048\207\081\109\122\231\092\048\206\081\109\066\223\208\162\240\049\053\071\181\085\125\067\045\114\084\091\211\055\084\043",
        "\220\010\071\181\021\125\067\195\146\135\037\142\234\073\134\027\050\173\232\027\106\157\163\218\216\190\161\214\057\170\125\026\220\055\180\014\253\067\027\223",
        "\055\084\175\086\203\028\213\070\247\013\245\098\153\163\218\170\190\161\004\055\109\045\076\110\092\223\080\084\169\193\042\071\181\177\125\067\245\003\099\153",
        "\163\218\200\190\161\117\232\031\218\232\190\161\214\251\135\250\255\032\109\116\223\208\048\036\180\196\081\109\085\223\080\013\132\021\142\106\171\251\134\234",
        "\064\034\053\071\181\053\125\067\195\012\094\207\053\021\071\181\213\125\067\067\243\105\154\163\218\228\175\052\175\005\071\181\233\223\041\111\158\163\218\150",
        "\111\212\054\203\081\109\011\000\097\116\164\037\105\255\208\182\001\000\198\250\135\182\017\128\162\076\058\089\255\208\041\218\045\201\026\182\182\037\010\170",
        "\069\178\050\145\009\000\237\149\255\000\163\075\104\179\175\226\170\220\000\000\000\000\073\069\078\068\174\066\096\130"
    }),
    Game = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119\056\000\000\007\213\073\068\065\084\120\218\237\156\203\139\029",
        "\069\020\198\127\221\247\078\146\073\162\121\170\200\072\124\096\196\133\032\040\100\017\002\034\042\152\004\131\010\046\012\146\077\192\232\042\070\241\047\016\023\081\020\005\077\012\036\027",
        "\021\132\168\168\241\017\140\047\016\116\017\212\128\018\018\081\199\248\032\162\162\198\201\100\050\175\123\143\139\123\138\084\218\190\183\171\031\183\187\103\166\014\052\115\167\031\213\085",
        "\231\059\117\206\087\167\170\043\016\017\188\084\039\161\087\129\007\192\003\224\197\003\224\001\240\226\001\240\000\120\241\000\120\000\188\120\000\060\000\094\060\000\030\000\047\229\072\179",
        "\224\242\130\140\207\085\149\146\173\188\190\205\002\027\018\002\173\140\207\055\128\118\137\064\212\166\190\065\193\243\001\011\128\193\148\207\076\002\103\042\234\001\149\215\183\089\128\037",
        "\025\107\122\012\216\012\044\178\206\039\117\099\001\038\128\183\129\071\129\209\062\187\164\250\213\087\068\242\028\013\253\251\184\228\151\151\035\101\246\227\168\093\125\243\184\160\064\145",
        "\095\008\012\003\043\051\050\043\177\044\232\010\224\087\045\163\221\007\235\175\093\125\139\160\161\161\229\202\130\156\229\012\148\068\189\107\083\223\060\000\136\178\129\081\224\053\253\029",
        "\100\060\026\192\251\192\137\062\089\127\125\235\155\211\167\006\034\018\138\200\098\245\137\163\034\210\018\145\182\131\015\109\235\189\103\069\228\093\017\185\212\042\175\095\049\160\118\245",
        "\045\154\134\014\001\139\083\118\239\113\181\036\211\035\203\024\011\152\119\092\102\213\215\245\153\113\224\167\072\092\169\124\028\096\186\102\155\185\033\097\036\024\087\062\018\238\022\075",
        "\006\149\117\164\097\022\117\203\133\141\119\025\120\229\025\073\023\006\128\105\128\169\200\042\224\022\096\045\112\061\112\049\112\065\001\140\163\010\049\006\113\006\248\019\056\010\124\006",
        "\124\012\124\087\084\207\207\227\130\026\150\226\111\006\182\001\027\083\248\212\153\042\147\192\135\192\030\224\064\140\046\074\001\192\188\240\114\224\073\224\030\235\090\075\173\039\112\028",
        "\226\207\148\158\208\142\241\026\135\052\037\241\117\086\016\178\000\208\004\166\085\233\187\129\021\086\102\048\156\005\010\119\001\164\109\025\226\056\240\008\176\043\075\150\052\204\168\252",
        "\135\129\253\170\252\105\045\167\049\067\149\047\218\134\150\030\211\009\010\052\003\049\099\241\011\128\231\129\167\244\255\084\070\152\166\007\216\202\055\047\011\082\130\040\049\141\153\013",
        "\061\098\090\211\018\079\107\111\048\186\042\012\000\131\246\221\192\235\090\120\090\139\111\199\128\213\166\186\105\081\019\167\090\192\011\192\065\061\191\030\120\064\219\039\041\218\056\165",
        "\032\236\000\158\113\141\009\046\000\152\065\199\016\240\013\112\097\142\060\210\105\203\050\066\096\073\133\202\023\085\208\157\192\123\145\235\027\128\055\035\249\034\151\050\141\194\215\000",
        "\071\092\064\112\081\162\025\110\063\011\044\205\096\181\038\096\061\001\172\006\174\209\099\181\186\179\118\005\035\104\227\171\247\170\242\231\091\126\125\190\158\219\155\114\176\101\128\106",
        "\042\069\117\075\171\056\078\096\172\211\132\212\116\202\073\011\147\228\026\209\004\088\220\059\134\245\158\150\148\039\166\029\183\107\050\173\017\105\115\168\215\178\180\121\074\255\110\214",
        "\242\154\189\116\236\106\201\219\187\004\081\082\248\199\121\086\208\014\173\223\019\179\140\166\026\143\177\061\226\001\082\187\032\211\253\134\116\132\107\130\113\026\031\107\231\120\036\230",
        "\104\247\184\191\159\084\115\074\207\111\210\058\052\045\023\212\212\115\155\044\227\113\165\168\182\142\214\000\055\106\089\141\172\000\000\220\166\073\181\150\099\048\106\115\254\228\119\064",
        "\239\153\163\001\139\091\247\043\171\026\068\148\188\064\021\185\085\003\238\132\165\228\009\061\183\085\239\089\016\001\039\112\140\049\000\119\036\209\109\151\100\220\186\148\150\025\090\108",
        "\199\208\184\083\061\158\255\011\088\110\005\247\034\217\081\047\170\185\077\221\226\091\026\052\163\215\012\151\223\147\129\162\154\243\107\019\221\080\194\236\017\034\114\216\049\024\153\032",
        "\186\083\068\046\017\145\149\034\178\076\143\165\086\121\209\099\137\117\223\010\017\185\072\068\118\104\121\121\002\179\153\193\154\020\145\013\049\239\221\032\034\019\093\102\195\218\122\173",
        "\219\115\147\009\051\105\230\252\047\034\050\063\162\207\243\142\036\229\207\019\145\159\029\088\138\011\219\073\123\228\101\071\134\141\236\210\242\230\043\195\105\088\074\217\165\247\156\085",
        "\003\155\214\223\174\207\077\037\232\099\076\068\134\122\001\144\196\130\022\167\204\231\071\217\142\075\070\052\136\137\025\069\176\035\243\206\003\090\094\052\223\019\090\233\228\001\203\207",
        "\015\164\120\046\073\039\131\073\250\011\251\016\236\130\024\202\042\041\242\067\179\041\079\148\059\027\058\070\186\117\144\013\224\108\012\245\116\165\173\109\235\111\163\128\000\156\133\106",
        "\166\161\168\073\109\155\176\244\039\105\130\112\096\249\172\175\028\125\177\185\254\144\136\012\168\207\012\082\046\025\049\190\118\139\250\215\153\030\132\079\138\200\096\175\024\208\043\025",
        "\103\104\216\075\192\125\250\219\117\014\121\088\045\201\080\181\127\117\060\049\018\227\162\014\002\087\090\052\180\001\092\029\161\145\253\162\161\221\168\102\094\026\218\210\123\062\005\110",
        "\162\215\226\173\030\022\105\114\024\015\038\068\252\110\232\219\050\038\034\203\099\122\023\034\114\194\177\140\162\037\201\202\039\114\212\099\074\159\221\153\148\015\010\029\178\152\135\172",
        "\252\191\056\006\098\147\225\108\233\223\177\030\207\142\233\061\211\214\115\069\007\224\104\042\098\092\223\177\175\071\054\116\159\222\051\158\050\021\129\197\230\222\073\138\021\073\000\132",
        "\192\015\192\071\041\083\004\097\228\008\034\083\117\113\180\211\062\250\145\032\107\102\164\154\003\041\083\017\070\111\071\129\207\147\244\022\058\040\018\224\185\156\010\104\070\216\145\205",
        "\118\154\204\046\049\202\222\109\197\002\201\010\128\145\149\057\044\175\173\179\104\247\171\053\133\150\069\109\161\179\198\190\236\169\201\052\020\053\107\118\214\073\103\073\083\146\102\074",
        "\237\128\102\246\166\115\090\236\176\197\179\139\100\059\117\152\146\140\050\160\035\192\013\036\044\224\237\005\128\121\176\001\028\087\101\229\177\212\056\037\151\173\120\087\138\154\101\082",
        "\062\090\238\008\112\149\102\123\187\130\224\002\192\050\013\196\203\010\080\088\187\207\169\144\058\136\173\163\107\129\111\123\141\003\202\014\128\097\077\021\214\138\012\016\075\091\100\214",
        "\196\075\080\165\030\154\053\179\196\178\021\095\185\052\107\102\137\115\078\252\110\041\115\184\007\216\108\097\061\240\035\253\251\068\053\142\221\045\001\062\208\065\098\101\116\184\046\046",
        "\232\024\231\190\060\044\075\006\113\092\193\060\023\000\088\200\185\068\092\089\061\096\097\029\226\078\093\000\176\023\232\150\005\064\045\062\169\245\065\216\003\224\001\240\226\001\240\000",
        "\084\061\066\173\130\141\212\162\093\046\000\140\208\089\086\098\006\079\069\203\040\240\079\031\203\175\117\187\194\132\145\170\153\176\062\078\241\031\079\152\178\078\000\127\148\216\011\106",
        "\213\046\215\073\249\067\020\176\055\078\012\247\135\206\230\023\038\007\095\086\015\168\077\187\066\199\194\094\165\179\126\167\200\013\149\076\195\095\172\192\253\212\166\093\046\000\052\232",
        "\236\012\184\219\234\186\121\197\044\244\122\003\248\146\028\187\141\228\000\160\022\237\114\249\080\219\172\010\088\004\124\065\231\027\223\060\171\035\204\170\129\191\233\236\041\116\178\164",
        "\020\068\045\219\229\194\130\012\066\167\233\044\225\248\077\043\057\149\195\066\198\128\187\212\002\171\080\126\109\218\021\166\236\178\199\128\091\129\239\057\183\188\207\172\233\020\186\127",
        "\138\106\214\084\054\149\025\108\164\179\114\184\065\181\073\177\234\219\149\113\235\223\229\034\178\071\087\016\167\145\253\034\178\202\229\011\242\146\143\202\218\149\101\195\038\059\103\127",
        "\029\112\175\090\207\106\058\123\073\216\114\154\206\076\215\039\192\043\192\097\061\095\118\208\173\109\187\178\110\089\022\183\255\254\010\254\191\030\242\020\240\123\164\145\085\237\144\088",
        "\203\118\229\221\055\052\180\042\220\171\032\179\224\117\166\236\043\090\090\187\138\220\057\055\110\017\107\157\173\189\022\237\042\122\235\098\047\025\115\034\094\060\000\030\000\047\030\000",
        "\015\128\023\015\128\007\192\139\007\192\003\224\197\003\224\001\240\226\001\240\000\120\233\179\252\007\067\025\230\098\215\030\038\085\000\000\000\000\073\069\078\068\174\066\096\130",
    }),
    Lobby = table.concat({
        "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096",
        "\008\006\000\000\000\226\152\119\056\000\000\012\145\073\068\065\084\120\156\237\157\105\172\036",
        "\085\021\199\127\221\111\025\144\117\028\064\220\144\045\032\130\065\024\100\081\150\137\006\249",
        "\160\178\187\144\024\064\048\146\128\075\052\124\032\209\128\124\050\198\000\095\140\018\035\110",
        "\068\017\065\037\010\049\196\132\209\097\025\100\152\145\069\150\001\050\032\139\044\035\242\000",
        "\135\097\230\189\215\127\063\156\123\082\183\235\085\119\215\214\175\122\180\255\073\167\250\085",
        "\223\123\238\169\115\238\061\247\220\251\175\170\215\146\196\024\205\161\221\180\002\255\239\024",
        "\059\160\097\140\029\208\048\198\014\104\024\099\007\052\140\177\003\026\198\216\001\013\099\236",
        "\128\134\049\217\096\219\173\018\117\242\174\026\135\041\187\086\052\225\128\054\102\160\249\018",
        "\117\039\128\014\189\141\213\010\242\203\200\246\104\208\041\081\183\052\090\013\110\069\076\001",
        "\059\022\040\255\031\096\054\103\217\054\176\075\001\217\111\000\091\010\148\175\013\139\057\002",
        "\218\088\207\221\015\248\054\112\024\176\148\124\225\066\192\012\176\006\184\024\120\046\058\079",
        "\036\099\023\224\059\192\010\096\025\131\231\056\175\255\042\176\030\184\052\180\209\102\145\070",
        "\194\048\071\192\068\244\189\131\025\169\003\252\005\056\190\130\220\027\129\079\005\249\030\106",
        "\038\129\057\224\187\152\131\202\098\003\240\062\096\107\248\059\118\096\191\208\087\026\195\026",
        "\001\233\024\031\247\168\061\048\099\065\183\147\006\097\046\200\093\026\254\206\050\198\178\080",
        "\174\131\133\184\188\112\221\118\005\150\096\225\040\107\046\105\245\104\183\052\234\078\067\125",
        "\018\020\112\001\112\051\112\033\221\006\185\131\196\241\173\130\159\073\224\079\145\238\126\222",
        "\113\107\040\051\081\080\174\203\091\011\188\022\100\116\128\207\134\107\184\036\117\141\245\065",
        "\082\157\159\201\112\188\066\221\248\114\084\230\008\073\243\225\147\023\157\240\121\089\210\110",
        "\169\182\144\052\033\169\037\105\137\164\245\161\108\017\249\115\225\120\106\036\243\148\084\153",
        "\235\066\027\222\086\045\054\027\134\241\191\017\020\222\026\062\115\146\102\036\189\053\082\252",
        "\247\161\204\108\078\003\121\185\203\066\253\169\112\092\042\233\109\169\115\103\135\178\115\202",
        "\135\057\153\195\214\005\253\090\065\214\227\050\039\110\009\031\073\186\090\011\157\063\018\014",
        "\112\133\078\139\012\214\233\097\188\150\164\019\194\185\060\189\116\062\200\250\167\164\093\163",
        "\182\078\146\244\188\204\185\231\068\122\076\073\186\063\212\201\227\004\047\115\118\116\061\089",
        "\078\220\026\142\095\081\183\195\027\119\192\068\056\030\042\105\147\022\134\151\116\248\240\081",
        "\112\091\078\035\249\239\126\225\019\146\246\148\025\222\049\047\233\253\146\218\161\204\201\169",
        "\186\189\224\206\125\084\210\180\250\135\177\142\146\142\117\146\106\026\009\085\141\223\014\074",
        "\239\046\105\067\116\081\105\248\040\184\036\170\251\209\062\229\211\006\122\078\210\014\074\012",
        "\252\131\240\251\214\072\246\031\149\056\168\037\105\109\056\223\207\009\254\219\121\145\094\159",
        "\233\083\207\245\121\069\210\129\081\123\141\056\032\158\144\110\011\010\246\138\233\174\248\211",
        "\050\067\182\100\198\028\100\036\063\255\005\037\014\063\032\180\227\050\227\114\043\034\253\078",
        "\140\218\238\167\211\179\146\118\084\018\255\239\085\255\145\233\231\031\150\180\083\116\045\139",
        "\238\000\031\126\087\007\133\006\077\168\174\248\087\035\025\167\164\126\139\225\006\090\031\218",
        "\242\158\246\243\140\246\124\034\253\179\186\123\229\202\062\242\179\244\057\181\079\249\024\222",
        "\246\205\074\108\081\042\051\170\106\252\175\101\024\163\023\220\160\079\042\137\183\109\245\158",
        "\048\211\147\099\075\210\225\234\157\194\122\249\147\163\242\043\162\182\179\116\121\065\201\136",
        "\068\210\093\061\116\201\130\095\243\149\234\182\201\208\029\016\103\033\174\136\135\130\065\200",
        "\202\056\206\073\253\230\223\061\053\156\080\210\163\111\202\040\155\174\179\086\073\120\068\210",
        "\031\050\234\164\051\051\212\219\089\253\224\114\124\014\041\236\132\162\198\247\139\058\064\054",
        "\017\021\093\240\196\097\101\137\204\080\211\090\152\117\100\245\230\035\115\180\231\245\078\143",
        "\234\029\158\250\045\206\202\150\041\233\253\043\083\229\242\192\071\203\156\164\227\213\109\163",
        "\218\029\224\025\207\174\178\180\173\168\178\014\175\115\070\036\219\243\238\056\171\089\173\238",
        "\158\188\050\071\155\177\131\167\149\076\142\215\071\242\061\159\191\076\221\206\245\250\069\225",
        "\109\190\036\105\031\037\182\170\213\001\045\037\195\235\230\208\112\222\085\108\026\030\042\238",
        "\085\226\212\041\073\015\165\202\029\165\164\119\158\016\093\108\030\249\082\018\230\038\036\237",
        "\045\233\141\168\204\070\117\175\204\127\151\170\091\020\094\111\173\164\237\149\092\087\109\014",
        "\240\094\120\101\104\168\172\241\211\010\159\162\164\199\028\036\075\237\054\074\250\146\146\152",
        "\218\150\180\042\085\175\031\188\071\062\046\233\045\145\238\103\200\086\211\207\040\009\023\045",
        "\073\203\085\060\148\102\193\109\114\131\018\155\013\116\066\017\227\159\027\026\240\033\092\005",
        "\189\210\198\037\178\016\135\146\165\254\199\163\058\069\228\075\210\069\041\089\059\201\114\126",
        "\119\046\146\126\022\202\086\237\084\082\098\155\075\149\115\062\024\068\200\248\062\254\187\129",
        "\071\128\237\089\184\005\092\106\019\054\028\231\129\131\129\199\072\072\021\072\120\130\121\224",
        "\055\192\105\225\123\094\254\098\062\232\126\047\112\084\056\023\239\239\059\153\179\020\120\028",
        "\227\017\068\061\215\213\009\242\151\003\235\024\192\174\013\186\032\175\124\054\176\003\176\153",
        "\098\068\071\063\040\200\218\019\115\064\108\128\088\225\003\195\111\069\136\118\103\224\246\197",
        "\008\150\055\163\115\222\054\152\003\150\005\217\241\239\085\048\011\108\007\092\004\156\079\069",
        "\007\184\162\127\015\199\237\171\106\151\194\095\129\123\072\232\202\120\056\122\047\253\041\070",
        "\053\046\041\033\255\023\152\241\099\250\146\208\078\027\120\010\248\045\112\058\197\216\185\126",
        "\112\155\174\139\218\234\137\060\156\176\211\112\031\004\062\006\236\005\076\087\080\080\024\009",
        "\254\032\112\061\176\041\106\163\087\219\039\002\199\001\239\098\112\047\021\240\034\230\220\155",
        "\088\216\235\211\178\167\128\051\129\195\177\209\080\101\020\204\003\207\002\171\128\219\232\125",
        "\093\137\018\057\028\016\043\091\055\090\036\189\179\151\252\116\239\045\130\126\117\157\062\165",
        "\130\252\126\200\101\179\166\029\016\035\043\086\214\113\123\072\150\238\139\113\219\073\174\054",
        "\242\100\021\126\001\251\096\097\224\061\036\061\167\236\112\117\131\204\096\019\240\237\216\141",
        "\087\177\210\062\047\124\000\056\018\120\123\206\054\093\246\203\024\201\190\154\238\048\228\114",
        "\167\176\219\099\222\011\236\150\083\246\160\054\193\066\208\221\192\067\228\233\184\003\242\084",
        "\095\076\172\144\244\122\013\121\114\047\108\080\178\151\223\086\178\148\191\188\006\217\063\202",
        "\144\123\176\164\007\106\144\221\011\179\146\206\082\142\181\192\160\016\228\185\249\183\128\203",
        "\176\140\098\024\247\018\077\002\175\000\007\096\061\087\216\072\123\042\252\062\075\185\222\217",
        "\014\159\099\176\094\217\198\122\254\253\088\122\059\215\187\106\105\204\097\105\232\181\088\250",
        "\030\175\111\050\021\236\007\015\007\191\010\066\166\176\137\109\178\230\207\086\044\039\063\159",
        "\100\200\238\021\233\048\085\082\110\039\124\246\139\100\157\138\025\127\118\008\215\225\031\128",
        "\159\132\227\192\149\110\063\248\170\238\081\224\155\225\251\048\122\205\004\166\232\039\162\115",
        "\255\192\028\227\055\122\149\149\219\006\158\136\206\157\076\061\171\222\044\204\097\014\248\062",
        "\176\146\028\025\092\222\117\128\047\227\175\007\062\029\053\084\023\220\032\175\097\171\215\151",
        "\049\229\031\004\014\194\058\066\209\187\248\092\230\191\177\017\048\131\233\252\104\248\187\140",
        "\204\126\152\199\116\190\019\187\057\216\183\037\042\141\000\034\065\109\224\092\044\179\152\164",
        "\222\220\217\051\147\157\129\067\195\185\121\108\049\005\229\082\070\175\243\055\204\248\000\251",
        "\003\123\071\109\214\005\143\020\079\003\103\096\029\084\228\024\185\121\123\128\011\218\140\045",
        "\219\055\146\060\044\081\023\092\214\135\162\115\119\084\144\231\058\175\142\206\029\065\018\070",
        "\235\114\128\027\250\077\204\054\047\082\192\054\069\134\096\236\229\051\073\086\175\117\045\208",
        "\220\032\199\068\231\214\004\249\062\071\020\129\095\091\236\128\015\151\083\173\039\124\147\112",
        "\002\056\143\018\209\161\104\012\244\045\225\085\192\023\169\182\077\208\075\151\035\176\157\087",
        "\176\120\253\012\197\087\226\190\217\246\006\102\020\130\012\119\110\093\177\223\231\194\203\129",
        "\235\176\108\173\080\146\082\070\017\111\244\199\192\085\012\200\115\011\192\141\188\007\054\241",
        "\130\101\065\110\192\162\014\000\120\024\120\041\124\127\039\182\206\240\182\170\194\211\242\027",
        "\177\117\082\041\059\148\237\009\062\018\190\014\220\082\182\241\030\114\161\123\030\184\061\028",
        "\139\056\192\227\239\093\081\189\229\216\118\250\060\213\029\224\215\191\014\091\108\121\150\088",
        "\056\028\151\117\128\103\070\045\224\115\216\243\085\117\102\070\071\071\223\239\009\199\034\186",
        "\186\129\227\248\239\050\171\206\089\158\017\110\196\230\194\205\085\228\086\137\133\174\200\012",
        "\182\184\153\161\250\046\163\235\115\052\009\231\240\000\118\177\121\023\100\062\105\207\146\056",
        "\015\224\216\112\172\210\251\061\233\232\096\198\127\146\138\217\096\213\201\200\135\226\099\216",
        "\072\200\098\182\138\192\141\179\023\182\251\010\240\058\182\032\131\124\023\234\109\111\192\050",
        "\054\176\109\142\067\194\247\042\215\236\025\207\133\088\034\082\121\212\215\145\013\248\164\124",
        "\011\054\039\084\081\170\021\228\077\208\157\142\022\153\007\220\073\171\073\230\165\195\176\007",
        "\240\170\240\190\126\157\087\001\063\164\166\121\175\238\116\236\042\224\026\234\081\046\158\007",
        "\124\069\092\068\223\187\163\239\071\134\099\217\080\225\215\119\043\213\059\089\023\134\177\023",
        "\114\001\213\134\167\235\116\076\244\125\045\009\097\211\111\020\196\139\182\120\002\062\046\028",
        "\203\244\126\015\179\235\177\167\038\171\134\217\046\212\233\000\159\160\230\177\009\234\105\202",
        "\077\080\110\164\003\129\119\132\239\047\097\247\037\049\064\158\111\192\061\135\221\239\003\150",
        "\122\030\150\146\157\023\158\104\188\142\109\099\207\080\051\157\089\247\115\194\190\093\177\017",
        "\219\023\217\076\241\237\010\127\200\123\009\118\039\134\227\206\112\028\052\002\192\182\048\060",
        "\061\060\004\163\051\125\117\156\023\113\170\125\022\182\042\175\123\019\114\040\239\011\242\033",
        "\187\022\219\061\029\116\215\067\022\188\108\060\017\123\072\233\215\139\179\054\224\220\137\069",
        "\013\231\215\113\049\245\046\054\187\048\172\023\054\249\050\253\215\148\091\166\187\145\227\021",
        "\241\026\108\107\162\223\198\156\095\207\093\209\185\099\179\010\014\128\079\186\215\000\087\048",
        "\036\227\195\112\095\214\225\247\252\204\081\156\200\201\034\104\218\216\029\122\189\008\154\152",
        "\128\217\023\187\249\107\018\155\059\246\239\081\039\011\049\177\114\066\056\055\148\023\117\144",
        "\083\161\178\136\183\106\207\165\216\086\109\022\065\211\161\063\065\019\019\048\175\134\239\251",
        "\147\044\232\242\076\192\105\098\165\238\045\247\005\024\246\059\227\092\249\050\068\078\081\130",
        "\166\042\001\083\137\088\041\139\197\120\105\095\089\034\167\040\065\083\133\128\169\076\172\148",
        "\197\098\189\053\177\012\145\083\132\160\169\074\192\084\038\086\202\098\049\095\091\089\148\200",
        "\041\066\208\084\033\096\106\033\086\202\098\177\223\027\090\148\200\201\075\208\148\037\096\106",
        "\035\086\202\098\177\029\080\150\200\025\068\208\148\033\096\106\037\086\202\098\177\029\000\197",
        "\136\156\060\004\077\025\002\166\118\098\165\044\154\112\000\228\039\114\242\016\052\101\008\152",
        "\218\137\149\178\104\202\001\144\143\200\233\069\208\172\162\187\023\067\126\002\102\040\196\074",
        "\089\052\233\000\040\070\228\164\231\129\248\017\035\200\071\192\012\141\088\041\139\166\029\000",
        "\131\137\156\044\130\102\013\182\079\212\038\137\221\241\042\057\139\128\025\042\177\082\022\163",
        "\224\128\065\068\078\022\065\243\047\044\228\120\153\071\176\069\026\100\019\048\067\039\086\202",
        "\098\020\028\000\253\137\156\152\160\089\030\213\185\129\228\229\173\055\145\140\154\131\232\038",
        "\096\022\133\088\041\139\081\113\000\244\039\114\210\004\205\036\246\212\206\125\024\253\248\061",
        "\146\007\173\061\254\187\129\061\238\015\149\088\041\139\081\114\000\244\038\114\060\148\196\139",
        "\171\077\088\172\063\020\120\129\228\090\226\013\056\151\055\116\098\165\044\154\252\255\001\189",
        "\016\019\057\191\196\194\198\086\108\033\246\002\182\199\191\137\238\024\030\127\191\015\115\138",
        "\215\089\005\124\036\252\214\248\164\155\198\168\141\000\232\222\026\254\060\182\191\051\141\173",
        "\116\119\039\121\094\024\146\055\183\184\081\119\198\054\225\058\161\206\019\216\196\238\134\031",
        "\041\227\195\104\058\000\018\099\109\193\038\229\135\072\158\208\156\206\040\231\152\196\178\160",
        "\054\240\060\240\073\146\109\139\198\051\158\044\140\098\008\138\225\134\219\003\123\107\202\190",
        "\216\251\127\094\165\187\231\251\028\049\129\189\036\099\018\056\007\187\055\168\206\135\072\106",
        "\199\168\059\000\186\123\239\118\024\101\216\015\211\116\255\007\140\145\236\249\142\109\193\001",
        "\176\240\093\015\121\148\030\121\227\195\232\206\001\105\196\139\178\188\092\242\200\027\031\182",
        "\029\007\056\242\062\160\177\205\096\091\115\192\255\028\198\014\104\024\099\007\052\140\177\003",
        "\026\198\216\001\013\099\236\128\134\049\118\064\195\024\059\160\097\140\029\208\048\198\014\104",
        "\024\099\007\052\140\177\003\026\198\216\001\013\227\191\245\103\188\099\042\015\150\186\000\000",
        "\000\000\073\069\078\068\174\066\096\130",
    }),
    -- ikona zwijania sidebaru (128x128, bialy wypelniony prawy panel + gruby obrys, kolor nadaje ImageColor3)
    SidebarToggleFilled = decodeBase64(table.concat({
        "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEE0A",
        "ABBNAWeMAeAAAAS/SURBVHhe7d0hUBxBEAVQHDISiYyMRCKRSCQyMhKJQ0YikUhkJDISiURGImM71clcKvWrOnC3++fvzv1XdfZu",
        "fk/f7uwuxxwcmJmZmZmZmZmZmZmZmZl1ERFHEXE66OsY8+61iDiMiIuIuI+Il9gfrxHxEBGX2fBYl+G1Sc8C2B+PEfE5vxBYq6FE",
        "xHlEPGN6++tHRHzBuq1eRJxExHdMa6U8HZ5hHVcpOxrT2bvdrva00BZ4ubizafLIua6FYkR88CF/VnlKWMclpCefZvlN4MmnW24T",
        "tHO+J58vm+AD1l/OC76u8sbRcq4OIuIKR2h0tzgPEu0mj2lc4nx0FxFPOCrrJm8d69YD7d4+Qy4m8zyX64rrFb0UvuK8dNFW/XM9",
        "ws1OvomIT/g5a4KhOvkpuVPYnmVPlc/FcwG5nBXtBBiuo/5HgXaInmJ997jfgAE7+oFjoWp3/KbIQ/5Qk58wZGenOB6aGQ7/4/3R",
        "g74B+p0GJv45V377hzjnIwza2QuOh6Yt3nZ1he83CgwqwH9QNMP5/yO+5ygwqAB/HZATiJ+6hb6r1c4wrAD/1nD7gcOuHvH9RoJh",
        "Bfin14lXAHf4fiPBsALXOKbZtR8w7Io/QCEMK8Cv78QjAH+AQhhWgF9fN0ANwwrw6+sGqGFYAX593QA1DCvAr68boIZhBfj1dQPU",
        "MKwAv75ugBqGFeDX1w1Qw7AC/Pq6AWoYVoBfXzdADcMK8OvrBqhhWAF+fd0ANQwrwK+vG6CGYQX49XUD1DCsAL++boAahhXg19cN",
        "UMOwAvz6ugFqGFaAX183QA3DCvDr6waoYVgBfn3dADUMK8CvrxughmEF+PV1A9QwrAC/vm6AGoYV4NfXDVDDsAL8+roBahhWgF9f",
        "N0ANwwrw6+sGqGFYAX593QA1DCvAr68boIZhBfj1dQPUMKwAv75ugBqGFeDX1w1Qw7AC/Pq6AWoYVoBfXzdADcMK8OvrBqhhWAF+",
        "fd0ANQwrwK+vG6CGYQX49XUD1DCsAL++boAahhXg19cNUMOwAvz6ugFqGFaAX183QA3DCvDr6waoYVgBfn3dADUMK8Cv78QGuMH3",
        "GwmGFVh8A/jfxXN1aYAz/NQteMMILv5ubLm9K37qFp7x/UaCYQW6bBlzhJ+6Jd1u12QYVIC/aVRqGxbvit+lIhhUoM/m2xP3DR52",
        "HYBBO3vF8dC0Hb+nOMf3HAGG7Owex0Mzce/A9ITvOQIM2dkFjocqV/Q4gi312+y4EwzYUa7J+i6u86YDjmIHuZbos3DpAMN19IBj",
        "oWuXg1OuBv51N0IjYKiONLXLe/s4koleWjPk0SVfuU3tml4K/b/9GxFxmBtC44isK823f2PiVrI2zS3Oh0REfMORGd1THoFxLiTy",
        "EmSGy0J7vzztHuM8SLWbQ684UptdXnn1eeizrfao2E3Ak5N/hnVfFDcBzfInf8NNMLv1TP5GLlK8MJxFfpGWec5/S7s6eMBE9m55",
        "qbes1f4u2t8PzPXcYF/kLfFlXOfPoT08ylD2f3lTTXt7l6ktEO8xtf2e+HWe63fRHiRdtGbY1yuGXB/lD22OsD57JyJO2iPVXC9s",
        "HgeP+Mof1uzPN93MzMzMzMzMzMzMzMzMRH4BmejvRSQLnDAAAAAASUVORK5CYII=",
    })),
    -- ikona zasilania/wylaczenia do przycisku Unload (128x128, bialy ksztalt, kolor nadaje ImageColor3)
    UnloadPower = decodeBase64(table.concat({
        "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEE0A",
        "ABBNAWeMAeAAAAhGSURBVHhe7d09yB1FFAbgdJZ22pnSRrARrCSldnbaCCkELS1EUiikswzYpFMrU1rGzlKwUCwkpViJWIgIWvjz",
        "jp58Z8PmZffes3Nm7p2z9zzwYUy+Pbt3Z3d29szPvXYtpZRSSulClFJeBfAhgC/1504p5WYp5Qn+3bQjpZSnAdwvKwA8KKU8y9ul",
        "HSilXAfwKxc6A/AngBd5+xScVPVc2Gu0JsjHwV4AeJ0L2eAWx0lBAbjLpXuMtBU4TgoKwLdcwMdIe4HjpKC4cK04TgqKC9aK46Sg",
        "uGCtOE4KigvWiuOkoLhgrThOCooL1orjpKC4YK04TgqKC9aK46SguGCtOE4KigvWiuOkoLhgrThOCooL1orjpKC4YK04TgqKC9aK",
        "46SguGCtOE4KigvWiuOkoLhgrThOCooL1orjpKC4YK04TgqKC9aK46SguGCtOE4KigvWiuOkoLhgrThOCooL1orjpKC4YK04Tjox",
        "AB8A+BHA77jym07yfIV/9xAuWCuOc0gp5blSyhcAfgHwr84ylj9/lhNNNyqlvADgZy6QiVwJpZTPebs1vL0Vx1kD4D0pdN5+AuAP",
        "AK/xdmkBgJcA/MMncQmAb3j7JbydFcdZUkoxTTzVi/Zd3j7NyDRuAH/zyTsEwBsch/E2VhyHlVKeOXTnM7kGZGkajpOuTuYtPmEW",
        "0j7gWIy3seI4DMB3vI0FgE+yXaDkROgJqXJVs5anOO4cb2PFcZg823mbY/R45b/SmH2SY14ULfxHS7dMJ6fCwQYW/7IVx5mTY+ff",
        "t5h/Rl234DrHvhgA7q2dnI3e5Nhz/MtWHGeuxQWg//+DrF7G8XevlHL7sTNRKeojgP7uq4tqE1Qu2rRIkkMcn/E2VhyHAfiet6kl",
        "i1Vy/F2SNfgkS8YnYLJ0hxzxPu+D8QZWHIdpwmrTa+ARN3kfu7JhsUb+q0UAvuZ9LOHtrDjOklLKR7zdEstn0htjnyuVaovfvFrX",
        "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",
    })),
    -- ikona Discord (128x128, bialy znak, kolor nadaje ImageColor3)
    Discord = decodeBase64(table.concat({
        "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",
    })),
    -- ikona dnia/nocy (Next Day) w top island (128x128, bialy ksztalt, kolor nadaje ImageColor3)
    DayNight = decodeBase64(table.concat({
        "iVBORw0KGgoAAAANSUhEUgAAAgAAAAIACAYAAAD0eNT6AAAAAXNSR0IArs4c6QAAAARnQU1BAACx",
        "jwv8YQUAAAAJcEhZcwAAEE0AABBNAWeMAeAAACuRSURBVHhe7d0J+HXneO/xRmbCwUmTSlVFDUEk",
        "tOUgDqmiYqaNMTRHDq2pWsTQug7VylFz0IihMZSaKYpDCBLDCYqIuYgphIjIQOb8et2xXv3nvp/3",
        "/+7hWWs9w/d3XZ/ram9v9v6vZ6393GuvvYZfk/RrAACgL6EAAADaFwoAAKB9oQAAANoXCgAAoH2h",
        "AAAA2hcKAACgfaEAAADaFwoAAKB9oQAAANoXCgAAoH2hAAAA2hcKAACgfaEAAADaFwoAAKB9oQAA",
        "ANoXCgAAoH2hAAAA2hcKAACgfaEAAADaFwoAAKB9oQAAANoXCgAAoH2hAAAA2hcKAACgfaEAAADa",
        "FwoAAKB9oQAAANoXCgAAoH2hAAAA2hcKAACgfaEAAADaFwoARnUdSc+Q9ElJpw4+MdT2Tvx7APW4",
        "iaQjJX1R0jmSzpL0BUnPk7RP4t/PKhQAjGJ7Sc+SdIG2Hvvfjhj+rf/vAZRrZ0kvk3SJ/1BvyMXD",
        "zsGOif9+FqEAILsdJL3LzwabxP6t/Tf+dQCU579J+rj/EG+SY0vZCQgFANk9188AC+TZidcBUBZr",
        "/if6D+8CeVHitSYXCgCyuoGki/ynf4FcOPy3/vUAlMGa///3H9wFYz8H3CjxmpMKBQBZ2ck/q+Y5",
        "idcDML91mv+WvCDxupMKBQBZnew/9UvEzh72rwdgXqse9vexKwX8a08qFABkdbb/1C8R+2/96wGY",
        "T45v/lsy++c7FABkdan/1C+Z7RKvCWB6OZu/xe4T4N9jUqEAICt2AID65TrsvzFfSrzPpEIBQFbs",
        "AAB1y/3Nf0tmvxQwFABkxQ4AUK8xvvlb7I6B+yfeb1KhACArdgCAOo3V/C2vSLzf5EIBQFbsAAD1",
        "GbP52+vuknjPyYUCgKzYAQDqMtZv/pbPSvrvifecRSgAyIodAKAe3TR/EwoAsmIHAKhDV83fhAKA",
        "rNgBAMrXXfM3oQAgK3YAgLJ12fxNKADIih0AoFzdNn8TCgCyYgcAKFPXzd+EAoCs2AEAytN98zeh",
        "ACArdgCAstD8B6EAICt2AIBy0Pw3CAUAWbEDAJSB5u+EAoCs2AEA5kfzTwgFAFmxAwDMi+a/FaEA",
        "ICt2AID50Pw3EQoAsmIHAJgHzX8bQgFAVuwAANOj+S8gFABkxQ4AMC2a/4JCAUBW7AAA06H5LyEU",
        "AGTFDgAwDZr/kkIBQFbsAADjo/mvIBQAZMUOADAumv+KQgFAVuwAAOOh+a8hFABkxQ4AMA6a/5pC",
        "AUBW7AAA+dH8MwgFAFmxAwDkRfPPJBQAZMUOAJAPzT+jUACQFTsAQB40/8xCAUBW7AAA66P5jyAU",
        "AGTFDgCwHpr/SEIBQFbsAACro/mPKBQAZMUOALAamv/IQgFAVuwAAMuj+U8gFABkxQ4AsBya/0RC",
        "AUBW7AAAi6P5TygUAGTFDgCwGJr/xEIBQFbsAADbRvOfQSgAyIodAGBzNP+ZhAKArNgBALaO5j+j",
        "UACQFTsAQBrNf2ahgEnsKGn7RB3tYQcAi7hCotYymn8BQgGjuZ2k10k6ddhIL5H0bUkvk7Rf4t+j",
        "DewAIMU+80dLOkXSRZIulvRdScdIunXi37eE5l+IUEB2V5H0dr+VutjOwFGSdkr896gbOwDYyD7j",
        "/zh85jfLGyTtlvjva0fzL0goICtr/if5rXSTfLjRD33P2AHAFleSdJxfwZvk3xubD2j+hQkFZLWt",
        "b/6pHN/Yh7537ADAWPP/iF+5C+SNideqEc2/QKGAbA70W+kSYSegHewAYNXmvyUHJF6zJjT/QoUC",
        "snm931KXzMckXTnxuqgLOwB9u+KSh/1TeXXidWtB8y9YKCCb0/zWukI4ElA/dgD6te43/y35fuK1",
        "a0DzL1woIAs703fdiX9LPspOQNXW3Q7YAahTruZvsSsGdki8R8lo/hUIBWRhH9ZtXeazTPg5oF7s",
        "APQnx2H/jbH7BNR04zCafyVCAdnYTT1yhiMBdWIHoC85v/lvid0syL9PqWj+FQkFZPNKv/VmCDsB",
        "9bE7vK0aO4rEDkA9xmj+lpcn3qtENP/KhAKysVt95vwZYEv4OaAu65wMav+tfz2UKfdh/y2xI0g3",
        "S7xfaWj+FQoFZGX3+R8jHAmox7F+5S2RDyZeD+UZ65u/xeYQ/36loflXKhSQ1c7DpXxjhJ2AOjzK",
        "r7gl8ujE66EsYzb/E4Y5xL9nSWj+FQsFZGcThN3jf4zwc0D5dpH0Pb/iFog9NdIOK/vXQznGOuxv",
        "+cTwLBH/niWh+VcuFDAKdgL6dsfhUq5FY+eO3CXxOigHzZ/mX71QwGjYCejbIZLO9ysuEfs3D078",
        "9ygHzZ/m34RQwKjYCejb726jcdj/VsMZ3z2j+dP8mxEKGB07AbjecHLgPwzs/7aa/3coC82f5t+U",
        "UMAk2AkA6kLzp/k3JxQwGXYCgDrQ/Gn+TQoFTIqdAKBsNH+af7NCAZNjJwAoE82f5t+0UMAs2AkA",
        "ykLzp/k3LxQwG3YCgDLQ/Gn+XQgFzIqdAGBeNH+afzdCAbNjJwCYB82f5t+VUEAR2AkApkXzp/l3",
        "JxRQDHYCgGnQ/Gn+XQoFFIWdAGBcNH+af7dCAcVhJwAYB82f5t+1UECR2AkA8qL50/y7FwooFjsB",
        "QB40f5o/2AGoDjsBwHpo/jR/DEIBxWMnoB62rq4r6RaS7iDpIEkHS3qwpIdvcNhQN38i6UBJN5G0",
        "l6SdE6+L1dD8af7YIBRQBXYCymAT3q0kHSrpmZLeNIzff0g61w/sGjlH0jeHdX6MpKdKeuDw3rsn",
        "/i5ENH+aP5xQQDXYCZiWfZO/v6TnSvqopDP8oM2Y70v6N0l/J+mPJV0n8ff3jOZP80dCKKAq7ASM",
        "Y/vhsP1TJL1f0k/94FSQH0t6i6RHS9pX0naJ5ewBzZ/mj60IBVSHnYA8fkfSoyS9Q9KZfiAayJYd",
        "Avu5opefDWj+NH9sIhRQJXYCVmOHyh87LOOlfsEbziWSPiPp6ZL2SYxLC2j+NH9sQyigWuwELMZ+",
        "y3+GpC/7hew4n5P0l5L2TIxXjWj+NH8sIBRQNXYC0nYZLrE7trNv+svm4mGMHjI0UT+ONaD50/yx",
        "oFBA9axJW7MeIx+UtGPiPUtl19IfLelnfkHINvMTSf9X0jUT41oqu2cCzX+c0PwbFApowpg7AXYZ",
        "nH+/0txG0rv5tp8ldr6AjaXdyMiPc2mO8n98ptD8af5NCgU0Y6ydgAuHM+b9+81tJ0l/Kukk/weT",
        "bLEGc49CLyncb9hZyR2aP82/WaGApox1TsDfJt5rLlcYft+3u++RaWI7WTbmJe0IjPHtn+ZP829a",
        "KKA5YxwJ+HjifaZmjf9+kr7q/zgyWT4l6a6JdTOH3NsBzZ/m37xQQJNy7wR8N/EeU7ozh/qLih1l",
        "2j+xnqZ0gf+j1gjNn+bfhVBAs3L+HPCtxOtPwc5If63/Y0gRsd/fbd3MdS+BXDsANH+afzdCAU3L",
        "dSTAdiT8a49p1+G8g1/4P4QUF7vk8nGSdkisxzF9zf8hK4TmT/PvSiigeTmOBDw58bpjuYukU/wf",
        "QIqPNZObJdbnWNY9CZDmT/PvTiigC+vsBNhz7n8j8Zq52WT3Mq7lrzoXSTpy2N78+s3tpmtsKzR/",
        "mn+XQgHdWPXngCcmXis3+9Zvz7gnbcTO0LebM/n1nNsr/BsvEJo/zb9boYCu2E7AR/yMsEleM/K1",
        "3/b3HOPflDQRe86APYRpzHMD7DkAx/s33iT2b2n+8T3RiVBAd+wOei8cDtduLT+X9KSRm/8NJX3R",
        "vzFpLtbM9k6s/1zshFE7ErDZzwF2xYKdM2DPDvD/fUlo/hhVKKBb15N0xDDhnCrpe5I+KumvJe2V",
        "+Pc52dPnbCeD9BG7UsBu4uS3g5zsBER7ENTXh9tXnzf8FPGS4bbB/t+XhuaP0YUCMCE7OYzr+vvN",
        "8yVtn9guekfzxyRCAZjItSWd7Gcn0l3eL+lqie2jVzR/TCYUgAncUtJpfnYi3cYe5HSjxHbSG5o/",
        "JhUKwMgeOPweS8jG2HkBByW2l17Q/DG5UABGYlcQ2O18Nzs7m/QduxLl0MS20zqaP2YRCsAIrPm/",
        "yM9MhCRiO4h2yanfhlpF88dsQgHIzM7yfrWfmQjZRuwWwldIbE8tofljVqEAZGQ3WvlXPzMRsmDs",
        "rpCtXiZI88fsQgHIxK7x/4CfmQhZMnb0qLUjATR/FCEUgAzs9sLv9TMTISvGjgS0shNA80cxQgFY",
        "kx2yfbOfmQhZM3Z//zGfRTEFmj+KEgrAGuxb2uv9zERIprwgsc3VguaP4oQCsCL7dmYPXyFkzNR4",
        "iSDNH0UKBWBF9qx3QsaO3Sfg/ontr1Q0fxQrFIAV3Jc7/JEJc4Gk2ye2w9LQ/FG0UACWdGvu7U9m",
        "yBmS9klsj6Wg+aN4oQAswR7p+yM/OxEyUb4h6aqJ7XJuNH9UIRSABe0m6WQ/OxEycd5d2D0CaP6o",
        "RigAC3qNn50ImSlPTWyfc6D5oyqhACzgYX52ImTGXCLpzontdEo0f1QnFIBt2F/SL/wMRcjMOV3S",
        "tRLb6xRo/qhSKACbsN/9v+JnKEIKyQkzPD2Q5o9qhQKwiVf5GYqQwvL4xHY7Fpo/qhYKwFbc1c9Q",
        "hBSY8yXtl9h+c6P5o3qhACTYZPc9P0sRUmg+NzyS2m/HudD80YRQABJe7WcpQgrPAxLbcQ40fzQj",
        "FACHQ/+kthw1PJ3Sb8vrovmjKaEAbLCrpFP8TEVIwXn5SHcGpPmjOaEAbMAjfklNofkDSwgFYHAd",
        "nvJHKgrNH1hSKACDd/rZipBCQ/MHVhAKgKSD/GxFSKHhhD9gRaGA7tk3qc/7GYuQAsM3f2ANoYDu",
        "2fXThJQemj+wplBA1+xBKjzsh5Qemj+QQSigaw/1sxYhhYXmD2QSCuiW3Tv9237mIqSgcMIfkFEo",
        "oFv/y89chBQUvvkDmYUCusWZ/6TU0PyBEYQCunRnP3sRUkho/sBIQgFdOtbPYIQUEJo/MKJQQHdu",
        "IulSP4sRMnNo/sDIQgHdsYmWkJLC2f7ABEIBXbmSpLP8TEbIjOGbPzCRUEBXDvUzGSEzhuYPTCgU",
        "0JXj/WxGyEyh+QMTCwV043qc/EcKCc0fmEEooBt/72c0QmYIJ/wBMwkFdIOn/pG5wzd/YEahgC7Y",
        "tf+EzBmaPzCzUEAXnu5nNkImDM0fKEAooAsn+9mNkIlC8wcKEQponp39T8gc4YQ/oCChgOY91s9w",
        "hEwQvvkDhQkFNO9dfpYjZOTQ/IEChQKatoOkn/mZjpARQ/MHChUKaNqt/ExHyIih+QMFCwU07al+",
        "tiNkpND8gcKFApr2QT/jETJCONsfqEAooFk2IZ/pZz1CModv/kAlQgHNuoGf9QjJHJo/UJFQQLMO",
        "8TMfIRlD8wcqEwpo1gv97EdIptD8gQqFApp1gp8BCckQTvgDKhUKaBYnAJLc4Zs/ULFQQJP29LMg",
        "IWuG5g9ULhTQpP/pZ0JC1gjNH2hAKKBJh/nZkJAVQ/MHGhEKaNKz/IxIyAqh+QMNCQU06a1+ViRk",
        "yXC2P9CYUECTPulnRkKWCN/8gQaFApp0ip8dCVkwNH+gUaGAJv3Cz5CELBCaP9CwUEBzrupnSEIW",
        "CM0faFwoFMCeWvdsSSdJ+qn/hDeYiySdKun9kv5M0i6JMVkHTwEky4bmD3QgFGa0g6TnDQ2x53xX",
        "0h8mxmdVB/g3IGSTcLY/0IlQmIk1//f6T3XHsZ2g+yXGaRV39C9OyFbCN3+gI6EwE/vmTy4fO3Fv",
        "v8RYLese/oUJSYTmD3QmFGZwfQ77bzV2XoAfr2XZkQRCNgvNH+hQKMzATvgjW891E2O2jEP9CxKy",
        "ITR/oFOhMIPP+U83uVzsygA/Zst4hH9BQobQ/IGOhcIMzvSfcHK5PDMxZst4lH9BQjjbH0AozKCH",
        "a/3Xybo7AHYEgZCN4Zs/gCJ2AD7vP+nkcvnzxJgt46H+BUnXofkDuEwozOA5/tNOLpd1TwI8xL8g",
        "6TY0fwC/Egoz2IfLALeaYxPjtSwuAyQWmj+AywmFmbzQf/KJzpN008RYLes+/oVJd+GEPwBBKMxk",
        "x+HbLvllLh4O3ftxWsUd/IuTrsI3fwBJoTCjnSS9aGh+PceeDPhHifFZlR1FIH2G5g9gq0KhADeW",
        "dKSkL0v6uZ8dGs2PJB0n6TGSrpgYk3Vc078Z6SI0fwCbCgU0Zxc/y5LmQ/MHsE2hgCad62db0mxo",
        "/gAWEgpo0rf9jEuaDGf7A1hYKKBJx/tZlzQXvvkDWEoooEmv9jMvaSo0fwBLCwU06Wl+9iXNhOYP",
        "YCWhgCY92M/ApInQ/AGsLBTQpNv4WZhUH5o/gLWEApq0p5+JSdXhbH8AawsFNOuHfkYmVYZv/gCy",
        "CAU0671+VibVheYPIJtQQLOO8DMzqSo0fwBZhQKadbCfnUk1ofkDyC4U0Kzr+hmaVBGaP4BRhAKa",
        "ZWeN/8TP1KTocLY/gNGEApr2dj9bk2LDN38AowoFNO2xfsYmRYbmD2B0oYCm7e9nbVJcaP4AJhEK",
        "aJr9nny6n71JMaH5A5hMKKB5b/MzOCkinPAHYFKhgOYd5mdxMnv45g9gcqGA5u0h6WI/m5PZQvMH",
        "MItQQBc+5md0Mkto/gBmEwrowuF+VieTh+YPYFahgC5wW+B5Q/Nvy86S7izppZK+IOmnw103PyPp",
        "mZKulfhvgNmFArpxkp/hySThbP82XE3SgyS9WdLZfsBcLpD01JF2+oCVhQK68QQ/S5HRwzf/ul1d",
        "0qMkfVDShX6gFshrRtr5A1YSCujGnpIu8jMUGS00/zrZOruTpDdKOt8P0Ap5XOI9gFmEArryXj87",
        "kVFC86/PtSU9XdJ3/MCsmbOGIwn+/YDJhQK6cj8/O5HsqbH5f67j5m/f9t8v6RI/KBnz54n3BSYX",
        "CujKLsMZy2Sc1HjCX4/N33bQ7i7pRD8YI+UNib8BmFwooDv/4GcnkiV88y/flST9haRT/ECMnE8m",
        "/hZgcqGA7tg1ypwMmDc0/7JZ47fL8uxa/Tli69D/TcDkQgFdsmuZSZ7Q/Mu1g6SHSfqBH4CJw08A",
        "KEIooEsH+BmKrBSaf7nuKenLfuFnysMTfx8wuVBAtz7tZymyVDjhr0y3lHS8X/AZ87Nhnfq/E5hc",
        "KKBb9/YzFVk4fPMvz1UlHTny5XyrxE469H8rMItQQLfs2ytHAZYPzb88D5R0ml/oAvK+kbYVYCWh",
        "gK7dy89YZNPQ/Muy99BkS4zdUXD3xN8MzCYU0DU7CvApP3ORZGj+5bCz+w+X9HO/wIXEniFw88Tf",
        "DcwqFNC9e/jZi4Rwwl85flvSx/zCFhZ+90eRQgGQ9BE/g5FfhW/+5bATV8/wC1tYjh1pZxFYWygA",
        "km4q6WI/kxGafyHsGRZ2hn/pOVPSbyX+fqAIoQAMXulns85D8y/DfpK+5Be00Dwg8fcDxQgFYLDH",
        "cNMSQvMvxUMknecXtNC8J/H3A0UJBWADO7O693DC3/xs/J/uF7Lg2NUI10ksB1CUUAA2sMurPutn",
        "t47CN//5XVnSu/1CFp7HJ5YDKE4oAI6dEHihn+E6CM1/fnYCXW07oF+VtGNiWYDihAKQ8Gw/yzUe",
        "mv/8bivpdL+QFeTuiWUBihQKQMLOBT1KdezQ/Od3t4pO9tuY4xLLAhQrFICtuF2BT1bLHU74m9+D",
        "JF3kF7KCXCrpZonlAYoVCsAmjvCzXkPhm//8Hl7xTubbEssDFC0UgE3YVQGl33d9ldD85/fo4Vt0",
        "jbG/e//EMgFFCwVgG+zM7NLvv75MaP7zq+ka/1TeklgmoHihACzgj/0MWGlo/vOrvflbbpFYLqB4",
        "oQAsqIaHsWwWTvib3yP9AlYYe3KmXy6gCqEALGh7Se/1s2El4Zv//A6p+IS/jeG6f1QrFIAlXF3S",
        "f/gZsfDQ/Od3j0ov9fP5xkjbEjCJUACWtE9FTw2k+c/vwEpv8pPKkxPLB1QjFIAV2J3bLvazY2Hh",
        "N//57SfpLL+QlcaOYFwjsYxANUIBWJE9q73U67j55j+/3SV9yy9kxXlHYhmBqoQCsIan+FmygND8",
        "52c3kLL75LeUeyeWE6hKKABreq6fKWcMzb8ML/ELWXnOlrRrYjmBqoQCsCb7nf21fsacIfzmX4ZD",
        "/UI2kH9OLCdQnVAAMrB7BLzaz5oThm/+ZThA0gV+QRvIPRPLClQnFIBMrAEf42fOCULzL4Od9PcD",
        "v6ANxC5hvGJieYHqhAKQkR2Cn/L3X5p/Of7VL2gjeU9iWYEqhQKQ2VQ7AfzmX45H+AVtKPb8Ar+8",
        "QJVCARjJY0e8TwDf/MtxQ0k/9wvbUK6bWGagSqEAjOjgEW4DS/Mvx87DsrUaO6fBLzNQrVAARvYH",
        "ks70M+uKofmX5Xl+YRvLvySWGahWKAATuLGkU/zsumT4zb8sdslfC4/33Sx2boNfbqBaoQBMxB4l",
        "/D4/wy4YvvmXxW71+3m/wA3mZollB6oVCsCE7Bv8k5b85kjzL88T/QI3GLuh0U6JZQeqFQrolp29",
        "bb/hfmF4ZKvd7/xkSS8YDtn7f5/TXSSd4WfcRGj+5bmWpHP8QjeYzySWHahaKKA7O0o6UtLFfsbb",
        "EPvf7Fr+Mb8B7S3pBP/GG8Jv/mV6l1/oRvPKxLIDVQsFdOVKkj7kZ7pNYo90HXMnwL7d2/0Cznfv",
        "yzf/MtkjcXvJ4xPLD1QtFNANa/4f8bPcAvnHxGvltu+G68lp/mXaRdJ3/II3nLsnxgCoWiigC6s2",
        "f4v9HGAN2r9mbnZTmQdx2L9Yh/sFbzw3SIwBULVQQPPsSWZ2KH+d2DkD/nVrQfNfn43hT/zCNxy7",
        "SmXMn76AWYQCmrbON/+N+XLitWtA88/jCL/wjYdbAKNJoYBm5fjmvyX2sBf/+qWj+edxDUnn+gFo",
        "PJ9OjANQvVBAk3I2f4s1AP8eJaP55/NSPwAd5J2JcQCqFwpoTq7D/htT008ANP987FG4F/pB6CCv",
        "SIwFUL1QQFNyf/Pfkhcm3qtENP+87GY4PeY5ibEAqhcKaMYY3/wtU10GuC6af157SDrPD0QneWpi",
        "PIDqhQKaMFbzt9gtef37lYbmn98z/EB0lMckxgOoXiigemM2/+OHG/T49ywJzT8/+ynpdD8YHeV/",
        "J8YEqF4ooGpj/eZv+YSkqyTesyQ0/3E8wg9GZzk0MSZA9UIB1aL50/zHYM9h+IofkM7y4MS4ANUL",
        "BVSJ5k/zH8s9/IB0mAcmxgWoXiigOjR/mv+Y3u0HpcM8JDEuQPVCAVWh+dP8x2SX/vV44x+fhyfG",
        "BqheKKAaNH+a/9ge7wem0/xFYmyA6oUCqkDzp/lP4SQ/OJ3mSYmxAaoXCigezZ/mP4Xf9YPTcZ6V",
        "GB+geqGAotH8af5TOdIPUMfhYUBoUiigWNb8P+Rnpkyh+dP8N9pR0o/9IHWctyfGCKheKKBINH+a",
        "/5Ru7wep85yQGCOgeqGA4tD8af5Te4EfqM7zncQYAdULBRSF5k/zn8PX/WB1HnsEtv0s4scJqFoo",
        "oBg0f5r/HG7oB4tclmsnxgqoWiigCDR/mv9cDvcDRi7LHybGCqhaKGB2NH+a/5yO94NGLstjEmMF",
        "VC0UMCuaP81/TleXdJEfOHJZXpoYL6BqoYDZ0Pxp/nO7jx848qtwKSCaEwqYBc2f5l+C5/vBI7/K",
        "2ZK2T4wZUK1QwORo/jT/UpzoB5BcLvsmxgyoVihgUjR/mn8pdpV0gR9Ecrk8NDFuQLVCAZOh+dP8",
        "S3JbP4gk5OWJcQOqFQqYBM2f5l+av/YDSULsDol+3IBqhQJGR/On+ZfoPX4wSTK/nRg7oEqhgFHR",
        "/Gn+pTrdDyhJ5tDE2AFVCgWMhuZP8y/VHn5AyVbz+sT4AVUKBYyC5k/zL9mBflDJVvMzSTslxhCo",
        "TiggO5o/zb90j/ADSzYNDwZCE0IBWdk3heP87JEpNH+afy5H+sElm+ZFiTEEqhMKyOpoP3NkCs2f",
        "5p/TsX6Ayab5AbcFRgtCAdnsL+kSP3NkCM2f5p/b9/0gk23mjolxBKoSCsjmVX7GyBCaP80/N9ue",
        "LvUDTbaZ1yTGEqhKKCAbO0yYMzR/mv8YbuQHmiwUezrgbonxBKoRCshil8zfqmj+NP+x3MEPNlk4",
        "f5YYT6AaoYAs7JtBrtD8af5jOsQPOFk4JyXGE6hGKCCbM/1ssUJo/jT/sT3BDzpZKrdOjClQhVBA",
        "Nm/zM8WSofnT/KfwHD/wZKm8KTGmQBVCAdnc1c8US4TmT/Ofyuv84JOlcrGk6yXGFSheKCCrD/jZ",
        "YoHQ/Gn+U/qgXwFk6dgNv/y4AsULBWS1u6Rv+Nlik5xA86f5T+yzfiWQpXOepGskxhYoWiggu19f",
        "4FuWXTL4yuHyQf/fl4Tm354v+xVBVsqLE2MLFC0UMJq7SXrHcAORLTltuKPYzRP/vjQ0/zZ9068M",
        "slIulHSdxPgCxQoFTOLKw2OCfb1UNP928RyAfLHbf/vxBYoVCoBD82/b6X6lkJVjD//6/cQYA0UK",
        "BWADmn/7Nv4kRdbPxyVtlxhnoDihAAxo/n24wK8csnYekBhnoDihAND8u5LzoVXkl/leBZfzAuwA",
        "IKD594UjAOPkqMRYA0UJBXSN5t+fHA+tIjF2ZOX2ifEGihEK6BbNv0+n+pVFsuVrlV3ui86EArpE",
        "8+8XNwIaN/wUgGKFArpD8+/byX6lkey5Z2LcgdmFArpC88eJfsWR7LGbLe2VGHtgVqGAbtD8YT7q",
        "Vx4ZJfaY750S4w/MJhTQBZo/tni7X4FktLwoMf7AbEIBzaP5Y6OX+JVIRs2DE+sAmEUooGk0f3h/",
        "41ckGTXnSTogsR6AyYUCmkXzR8qhfmWS0fMTSddPrAtgUqGAJtH8sTV38iuUTJKvS9o9sT6AyYQC",
        "mkPzx2b29SuVTBb7/Fw1sU6ASYQCmkLzx7Zc3a9YMmk+Lmm3xHoBRhcKaAbNH4s6x69gMmneL2nn",
        "xHoBRhUKaALNH8v4lF/JZPJ8mCMBmFoooHo0fyzrVX5Fk1lygqSrJNYPMIpQQNVo/ljFE/zKJrPF",
        "jsZwdQAmEQqoFs0fqzrIr3Aya+wRzTdIrCcgq1BAlWj+WMe1/Eons8eeIMgdA+tjc+VjhmdsfFrS",
        "ZyS9VdKjSzyyEwqoDs0f69pO0ll+5ZPZY7cNfkhifaE820s6XNK5fiVuyNmSHjd83vx/P4tQQFVo",
        "/sjFHldLyow9sIlHCZdrD0nH+pW2Seyk2yJ2AkIB1aD5I6fn+o2AFJWPSfrNxHrDvG4j6ft+ZS2Q",
        "Jydea3KhgCrQ/JHbvf2GQIqLPUToXol1h+nZIf8nSbrIr6QFYz/v7JV43UmFAopH88cY7DDmpX6D",
        "IEXmaElXTKxDTGNvScf7lbJC/k/itScVCigazR9j+orfKEixsacJ3i6xDjEe+93+oRlPmLWfdfx7",
        "TCoUUCyaP8b2Cr9hkKJjR2zsaIDNDX5dIi+7L4Pdrjlnfph4n0mFAopE88cUDvUbB6kip0p6UCln",
        "ljdmF0lPk3S+H/QM+VHi/SYVCigOzR9T+R2/gZCqYo8W/r3EesXybGfqfpJO8YOcMXaTIP++kwoF",
        "FIXmj6l9zW8opKpcIumfh505v26xmFsNO1Nj58WJ955UKKAYNH/MgfsBtJELJb2Uewcs5X9Iep8f",
        "yBFzh8TfMKlQQBFo/pjLbf0GQ6qO/XZtJ3deP7Gu8UsHSnqvH7iRc6akHRN/y6RCAbOj+WNOOww3",
        "nCFtxX4asIfS2A6eX+c9sub7gOF3+DnyusTfNLlQwKxo/ijBa/3GQ5rKF4en0/V4+aDdxOfvhysn",
        "5szBib9tcqGA2dD8UQqbnEj7+YWkN0i6WwmHo0d0ZUmHSPrAcCRk7tjPMvY3+b9zcqGAWdD8UZKr",
        "jHTdMyk3P5b0Mkl3Ga5999tEbWwbth1Z+9nDdnRKynsSf+8sQgGTo/mjRDZxkj5zzrD+Hy7puolt",
        "o0RXkLSfpMMlHTdcBVFqDkv8/bMIBUyK5o9S2WFhQizflvRqSY8YbjRUws8Fu0k6QNLjJL1T0hn+",
        "jy405w5HJ/zyzCIUMBmaP0pmVwPYvcoJ8bFH2X562Cl44vCzwT6Sdk1sR+u6kqSbSrqvpL+R9C+S",
        "vlzIb/mrxMbML+NsQgGToPmjBs/xGxch28hpw86B/c79GknPHxr3kyQ9avhZwbP/7QhJLxnuYmgn",
        "631puFa+tRR1GWYoYHQ0f9Tixn4DI4SsHHuEc1EPbAoFjIrmj9p8ym9ohJCV8uTE52tWoYDR0PxR",
        "IzvxixCyXi6StFfi8zWrUMAoaP6olZ1t/VO/0RFClopdqeA/W7MLBWRH80ft7AQtQsjquU3iczW7",
        "UEBWNH+0YM/h0i9CyPI5MfGZKkIoIBuaP1pyjN8ICSEL5V6Jz1MRQgFZ0PzRmn0lXeo3RkLIpvnq",
        "cJti/3kqQihgbTR/tOp9foMkhGyaYu77nxIKWAvNHy070G+UhJCt5geSdk58jooRClgZzR89+H9+",
        "4ySEJPNXic9PUUIBK6H5oxf7V/wgFkKmyimlf/s3oYCl0fzRmzf4DZUQcrk8KPG5KU4oYCk0f/Ro",
        "b0kX+A2WEHJZPl/ymf8bhQIWRvNHz47yGy0h5LLcMfF5KVIoYCE0f/TuGpLO9RsvIZ3nA4nPSrFC",
        "AdtE8wd+yR5vSgj5Zezk2JslPifFCgVsiuYP/Jcdht87CSHSixOfkaKFAraK5g9E9pQzbhFMeo/d",
        "9Oeqic9H0UIBSTR/YOv+yW/UhHSWYh/4s5lQQEDzBzZ3dUk/8hs3IZ3krYnPRBVCAZdD8wcWc6jf",
        "wAnpIGdJ+s3E56EKoYBfofkDi9uO5wSQDvPIxGehGqGAy9D8geXtIek0v8ET0mg+XMsd/7YmFEDz",
        "B9ZwEFcFkA7y4+FmWH77r0oodI7mD6yP2wSTlmM7uHdPbPfVCYWO0fyBPHaR9AX/ISCkkTw/sc1X",
        "KRQ6RfMH8tpX0nn+w0BI5bEdW9vB9dt7lUKhQzR/YByP8h8IQiqOPfzqBontvFqh0BmaPzCuo/0H",
        "g5AKY7/73z+xfVctFDpC8wfGt+NwuRQhNedpiW27eqHQCZo/MB37PHzTf1AIqSR2q1+70ZXfrqsX",
        "Ch2g+QPT23/4DZWQmvJZSVdKbM9NCIXG0fyB+dyHmwSRivJDSddMbMfNCIWG0fyB+T3Rf3gIKTB2",
        "tOrmie23KaHQKJo/UI4j/IeIkIJywXBLa7/dNicUGkTzB8rzAv9hIqSAXCzp4MT22qRQaAzNHyiT",
        "nVV9jP9QETJj7PyUwxLbarNCoSE0f6Bs2w+XWBFSQv4qsY02LRQaQfMH6rCrpA/5DxkhE+cpiW2z",
        "eaHQAJo/UJedJb3df9gImSB22P9JiW2yC6FQOZo/UCf7OeBV/kNHyIixE/4eltgWuxEKFaP5A3Wz",
        "EwO5OoBMEbvU776JbbAroVApmj/QDjskS8hYsZv83Dmx3XUnFCpE8wfaczi3DSYj5AxJt0xsb10K",
        "hcrQ/IF23U3SWf6DSciK+bqkGya2s26FQkVo/kD79pN0iv+AErJk3ifpqontq2uhUAmaP9AP+zwe",
        "5z+ohCyYI4erTPx21b1QqADNH+jPDpJe5D+whGyS8yX9aWJbwiAUCkfzB/r2SEnn+Q8vIS7flvT7",
        "ie0HG4RCwWj+AMyNJX3ef4gJGfIWSVdPbDdwQqFQNH8AG+0y/LbLpYJkS86W9PDEtoKtCIUC0fwB",
        "bM2dJP3Af7BJdzlR0nUT2wc2EQqFofkD2JbfGC7zIv3F7uf/t8NJon67wDaEQkFo/gCWcbCkH/kP",
        "O2k2n5V0i8R2gAWFQiFo/gBWYTd7sXMDLvEffNJMfibpsVzbv75QKADNH8C6DpB0sp8ASPV5t6Tf",
        "SqxvrCAUZkbzB5DLjsOTBe3pb6TufEPSQYl1jDWEwoxo/gDGsLukZw13hiN15fRhJ84u+/TrFWsK",
        "hZnYyv24X/OZ8u+SrpZ4TwB9uZaklw1njpOyc86w03aVxHpEJqEwk5f7tZ8pNH8Ant1J8M1+siBF",
        "5IJhJ23PxHpDZqEwg5uMdMYuh/0BbOY2w0ll3E1w/tg3fnvYkx2l8esJIwmFGbzEbwkZQvMHsCi7",
        "g5xdOvgLP5GQ0XOapKczX88jFGbwFb9FrBkO+wNYxR5DM7ITz8i4+fpwLT8n980oFGaQ8xIdmj+A",
        "dV1xeKjMJ/wEQ9aKXYXxVkl/JGm7xLhjYqEwA/vtJ0c47A8gtxsMRwVO8RMOWThfGi7l+/XE+GJG",
        "oTAD2zjWDd/8AYzJbjtrN6J5o6Tz/AREQuwJjc8errjwY4lChMIM7OSbdcI3fwBT2lXS3YfL1XgU",
        "8X/lm8N8fofhLox+3FCYUJiB7SGuehkgzR/AnK4g6feGnwk+4yeoxmM3VPrYcHj/homxQeFCYSZH",
        "+S1rgXDYH0Bp9pb04OHogP282dI9BuynD2v4dmj/nsOTF/3yoyKhMJOdJX3Yb22b5ESaP4AK2BHK",
        "ewxN83hJP/WTWcE5VdI7JD1e0q2HedovHyoWCjPaSdKLt3Gfbvup4GiuHQVQsb0k3VHSXw63QbfL",
        "De0Z93PE5tRvSXqPpOdIOkzSrfh234dQKID9lvQ8SScNH4qzJH1B0gsk7Zv49wDQgt0k7SPpDyQd",
        "IulwSS+U9CZJxw6H3+08g68NJ9zZ0YSzh0Zuc6X9/98f/revDv/Wjpb+m6R/kvR3kh4j6U+G2yBf",
        "ny9TfQsFAADQvlAAAADtCwUAANC+UAAAAO0LBQAA0L5QAAAA7QsFAADQvlAAAADtCwUAANC+UAAA",
        "AO0LBQAA0L5QAAAA7QsFAADQvlAAAADtCwUAANC+UAAAAO0LBQAA0L5QAAAA7QsFAADQvlAAAADt",
        "CwUAANC+UAAAAO0LBQAA0L5QAAAA7QsFAADQvlAAAADtCwUAANC+UAAAAO0LBQAA0L5QAAAA7QsF",
        "AADQvlAAAADt+0+R4g+9HrL6EwAAAABJRU5ErkJggg==",
    })),
    -- ikony pozostalych kolumn top islandu (128x128, biale ksztalty, kolor nadaje ImageColor3)
    Player = decodeBase64(table.concat({
        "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",
    })),
    Clock = decodeBase64(table.concat({
        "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",
        "gg==",
    })),
    Key = decodeBase64(table.concat({
        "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",
        "/1sAQE/+B5h2g4Y/qIU0AAAAAElFTkSuQmCC",
    })),
    Globe = decodeBase64(table.concat({
        "iVBORw0KGgoAAAANSUhEUgAAAgAAAAIACAYAAAD0eNT6AAAAAXNSR0IArs4c6QAAAARnQU1BAACx",
        "jwv8YQUAAAAJcEhZcwAAEE0AABBNAWeMAeAAAEF9SURBVHhe7Z0J2LbltLC3SjRKGoidSDJXSima",
        "yFQkmWUMbTKUTTLv2iRkSGYZM2wyE2mTITKVqTShSRo0StLI+o/Vvvv+71trve/7PM9739d0n+dx",
        "nMf/H2vre9a9rut9hvu+rnX9m4j8GyIiIo5LF0BERMT2dQFERERsXxdARETE9nUBREREbF8XQERE",
        "xPZ1AURERGxfF0BERMT2dQFERERsXxdARETE9nUBREREbF8XQERExPZ1AURERGxfF0BERMT2dQFE",
        "RERsXxdARETE9nUBREREbF8XQERExPZ1AURERGxfF0BERMT2dQFERERsXxdARETE9nUBREREbF8X",
        "QERExPZ1AURERGxfF0BERMT2dQFERERsXxdARETE9nUBREREbF8XQERExPZ1AURERGxfF0BERMT2",
        "dQFErM7lReQlInKYiHxCRL4kIt8RkRNE5HQROVNELhGRy5fyX/L/+af5v/2l+29OFZGfd//WF0Tk",
        "YyLybhF5nojcIsgDESvSBRCxKtcXkR8u9WGeCv1ScIcgH0SsRBdAxGrcXUQus5/MCblYRHYJ8kLE",
        "CnQBRCzelbpb8SWgjxI0l1sFeSJiwboAIhbtXUTkd/ZTuAB+KiK3D/JFxEJ1AUQs1m26BXql8mcR",
        "2TzIGxEL1AUQsUifIiLX2E/cArlKRHYL8kfEwnQBRCxK3W53gP2ULRxdF6A522tBxIJ0AUQsRt3f",
        "r/v6a+X99AtALFcXQMQivGXXfKd2PiwiywXXh4iZdQHExl1NRPYQkZ2D/1sprigiX7GfpBXzGRFZ",
        "IbjOUtS58MRue6X9vyE2qwsgNqi+sT9GRI4Qkb+LyEUiskbwvyvBlUXkGPsJ2gCf6+5q2OstwdVF",
        "5AIR+YeIHNnNlVJzRexNF0BsRH1+/sju16e+sS/NM4P/fQnqL///Nbm2xGcLfhywp8lVOyx+SEQe",
        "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",
        "61HrAiNXb7+dYmcN9MILg3qndC2bEECA3i5eI5g/KaVXxTCcWkAfkqJ0gZG7t50x0Bu5F1c9yiYE",
        "MAe5T5TbziYEvfG8oN6j1QVGrB7HqY0joH90653W19Y8pa+xSQHMwSuC+ZPS1VmEPBgXdduBbc1H",
        "qQuMWE77G44/BPVO7WdsUgBz8PFg/qT2LJsU9Mbrg3qPUhcYqdry90o7S6A3vhjUPLW/sUkBzMEv",
        "gvmT2q/apKA3Lu/ustiaj04XGKlvsjMEeuXAoOYp1f4DHLICk/J3EVkumEcpfbNNCnrlVUHNR6cL",
        "jNDb8et/cHK3AL67TQhgAe4SzKOUPsMmBL1ySQHrkrLrAiP0IDszoHc2CeqeUno7wLQ8OphHKd3C",
        "JgS9s29Q91HpAiNTn/3/zc4K6BXdAbBSUPuUvtYmBbAA+wfzKKWrsBNgcC4QkVsHtR+NLjAy32Bn",
        "BPTOmUHdU8sOAJiWI4J5lNpzbVLQOy8I6j4aXWBE6rGfF9vZAL1zVFD71LIDAKbll8E8Su3RNino",
        "Hf2StWJQ+1HoAiOSdptpOCSofUrZAQCzoHMm9+mV77RJwSA8O6j9KHSBkah/2H+0swAGYc+g/ill",
        "BwDMyobBfErp821CMAjaqCz3l70susBI3EpEvoNJzL0DYMsgJ8RJ1Llj51NK9W/H5oTD+ICg/s3r",
        "AoiIiNi+LoCIiIjt6wKIiIjYvi6AiIiI7esCiIiI2L4ugIiIiO3rAoiIiNi+LoCIiIjt6wKIiIjY",
        "vi6AiIiI7esCiIiI2L4ugIiIiO3rAoiIiNi+LoCIiIjt6wKIiIjYvi6AiIiI7esCiIiI2L4ugIiI",
        "iO3rAoiIiNi+LoCIiIjt6wKIiIjYvi6AiIiI7esCiIiI2L4ugIiIiO3rAoiIiNi+LoCIiIjt6wKI",
        "iIjYvi6AiIiI7esCiIiI2L4ugIiIiO3rAoiIiNi+LlCptxCRnbAIVw3GJ6X3C3JC7MNNgvmWUv3b",
        "sjlhHpcLxqc6XaBS9U0fyuDOwfik9FibEEBPfDeYbyndwCYE2dDPHDs+1ekClbqPHR3IxsrB+KT0",
        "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",
        "A75i34UL4uzCd1f05b72wkeIfhldOagNVqQLIGLR6la6NxW4TVB/Depzcptvq77LFmBEnNUdnGRr",
        "gpXpAohYhQ8ppFOdti/eZ4S3gvWLmG5vHBuXisg9gnpghboAIlbjWiLydfsOnZBfi8hmQV5jUTtN",
        "ftcWpWF0u9+DgjpgpboAIlal/vLeS0Sutu/WA6IfBLrKX/fH23zGpjaV+q0tUINoU6rdg+vHinUB",
        "RKzSfxeRbbpV6k8UkeeJyMtE5A3dwUjq+0XkQ52Hd7ew1Ztjqna9u/l//1oReamI7Nn9mzt1x/iu",
        "F7z+mNUdGn+yn5iN8ZLgurFyXQAREadWT6BstUeALjq114sN6AKIiDiTegdG+yC0xMdHuMBzNLoA",
        "IiLO7MO6nREtoMdos86jYV0AEREXpXZCrL1b4NdE5JbBtWFDugAiIi7apxfYrGlSjhWRWwfXhI3p",
        "AoiI2It720/WCvipiKwaXAs2qAsgImJvvsJ+whbMCSKyRnAN2KgugIiIvar9GErnlyKyZpA7NqwL",
        "ICJi75b8JYAP/5HqAoiIOIh6jPC/7KdvZvRYXz78R6oLICLiYOrJiaV8CfhJd5aBzRFHogsgIuKg",
        "PrOAPgE/EJHVgtxwRLoAIiIO7lNE5Hr7qZyIo0RkpSAnHJkugIiISdylO1o5JZ+jwx/erAsgImIy",
        "txaRS+2n9EC8V0SWC3LAkeoCiIiY1HuJyLn207pHdNHhAcHr4sh1AURETO56IvJr+8ndA7rY8HnB",
        "6yHyBQARsRC1De+R9hN8EfxJRHYMXgfxJl0AERGz+gwRucJ+mk/Jp+nrjwvpAoiImF3do69Ng/RX",
        "/KTo8cPfEJEtg38P0ekCiIhYjLplbzsROVBEvicip4vIX0XkWhE5rzvB7yMi8lQRWSf47xHn1AUQ",
        "ERGxfV0AERER29cFEBERsX1dABEREdvXBRAREbF9XQARERHb1wUQERGxfV0AERER29cFEBERsX1d",
        "ABEREdvXBRAREbF9XQARERHb1wUQERGxfV0AERER29cFEBERsX1dABEREdvXBRAREbF9XQARERHb",
        "1wUQERGxfV0AERER29cFEBERsX1dABEREdvXBRAREbF9XQARERHb1wUQERGxfV0AERER29cFEBER",
        "sX1dABEREdvXBRAREbF9XQARERHb1wUQERGxfV0AERER2/f/AXif0/w/9oJBAAAAAElFTkSuQmCC",
    })),
    Cloud = decodeBase64(table.concat({
        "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",
        "UBx5AAAAAElFTkSuQmCC",
    })),
}
    local function loadIconAssets()
        local assets = {}
        if type(writefile) ~= "function" or type(getcustomasset) ~= "function" then
            return assets
        end
        local embeddedSealPath = "atropine_seal.png"
        local okEmbedded = pcall(writefile, embeddedSealPath, decodeBase64(SEAL_BASE64))
        if okEmbedded then
            local okAsset, embeddedAsset = pcall(getcustomasset, embeddedSealPath)
            if okAsset and embeddedAsset then
                assets.Seal = embeddedAsset
            end
        end
        -- Keep the external file as a fallback for older executor workspaces.
        local sealPaths = { "Seal2.png", "C:/Users/manu/Downloads/Seal2.png" }
        for _, sealPath in ipairs(sealPaths) do
            local okSeal, sealAsset = pcall(getcustomasset, sealPath)
            if not assets.Seal and okSeal and sealAsset then
                assets.Seal = sealAsset
                break
            end
        end
        for kind, png in pairs(ICON_PNGS) do
            if assets[kind] then
                continue
            end
            local path = "atropine_icon_v3_" .. kind:lower() .. ".png"
            if pcall(writefile, path, png) then
                local ok, asset = pcall(getcustomasset, path)
                if ok and asset then
                    assets[kind] = asset
                end
            end
        end
        return assets
    end
    local iconAssets = loadIconAssets()
    uiState.sidebarToggleIconAsset = iconAssets.SidebarToggleFilled
    uiState.unloadIconAsset = iconAssets.UnloadPower
    uiState.discordIconAsset = iconAssets.Discord
    uiState.islandIconAssets = iconAssets
    if uiState.applyDiscordIconAsset then
        uiState.applyDiscordIconAsset(iconAssets.Discord)
    end
    if uiState.applyIslandIconAssets then
        uiState.applyIslandIconAssets(iconAssets)
    end
    do
        local loaded = {}
        for _, kind in ipairs({
            "Home", "Combat", "Settings", "SidebarToggleFilled", "UnloadPower", "Discord",
            "DayNight", "Player", "Clock", "Key", "Globe", "Cloud",
        }) do
            loaded[#loaded + 1] = kind .. "=" .. tostring(iconAssets[kind] ~= nil)
        end
        warn("[Atropine] PNG icons: " .. table.concat(loaded, ", "))
    end
    if uiState.logoImage and iconAssets.Seal then
        uiState.logoImage.Image = iconAssets.Seal
    end
        local builders = {}
    builders.Home = function(c, p)
        shape(c, p, 8, 1, 2, 2)             shape(c, p, 6, 3, 6, 2)
        shape(c, p, 4, 5, 10, 2)
        shape(c, p, 1, 7, 16, 2)            shape(c, p, 3, 9, 4, 8)             shape(c, p, 11, 9, 4, 8)            shape(c, p, 7, 9, 4, 3)         end
        builders.Blacklist = function(c, p)
        shape(c, p, 2, 2, 14, 14, true, true)
        shape(c, p, 1, 8, 16, 2, false, false, -45)
    end
        builders.Combat = function(c, p)
        shape(c, p, 4, 4, 10, 10, true, true)
        shape(c, p, 8, 0, 2, 4)           shape(c, p, 8, 14, 2, 4)          shape(c, p, 0, 8, 4, 2)           shape(c, p, 14, 8, 4, 2)          shape(c, p, 7, 7, 4, 4, true)     end
        builders.Visuals = function(c, p)
        shape(c, p, 2, 5, 14, 8, true, true)
        shape(c, p, 6, 6, 6, 6, true)
    end
    builders.Game = function(c, p)
        -- gamepad: body (pill), D-pad on the left, two buttons on the right
        shape(c, p, 2, 4, 14, 10, true, true)
        shape(c, p, 3, 8, 6, 2)
        shape(c, p, 5, 6, 2, 6)
        shape(c, p, 11, 9, 2, 2, true)
        shape(c, p, 13, 6, 2, 2, true)
    end
        builders.Split = function(c, p)
        shape(c, p, 3, 4, 12, 12, true, true)
        shape(c, p, 8, 6, 2, 5)           shape(c, p, 8, 9, 4, 2)           shape(c, p, 7, 0, 4, 2)       end
        builders.Settings = function(c, p)
        shape(c, p, 0, 2, 18, 2)
        shape(c, p, 0, 8, 18, 2)
        shape(c, p, 0, 14, 18, 2)
        shape(c, p, 10, 0, 6, 6, true)
        shape(c, p, 3, 6, 6, 6, true)
        shape(c, p, 11, 12, 6, 6, true)
    end
    builders.Lobby = function(c, p)
        -- diament (wartosc itemow): obrys + pelny rombus w srodku + iskierka w prawym gornym rogu
        shape(c, p, 3, 5, 10, 10, false, true, 45)       -- obrys
        shape(c, p, 6, 8, 4, 4, false, false, 45)         -- srodek
        shape(c, p, 12, 1, 2, 6)                          -- iskierka pion
        shape(c, p, 10, 3, 6, 2)                          -- iskierka poziom
    end
    builders.Recorder = function(c, p)
        -- zapas: obrys + kropka nagrywania (glowna ikona to ICON_PNGS.Recorder)
        shape(c, p, 1, 1, 16, 16, true, true)
        shape(c, p, 5, 5, 8, 8, true)
    end
    local function decorateTab(tab, kind)
        local displayNames = {
            Combat = "Combat",
            Split = "Split Second",
        }
        local text = displayNames[kind] or tab.Text
        local font = tab.FontFace
        local textSize = 14
        local textW = FontKit.measure(
            text, textSize, font, Vector2.new(200, 30)
        ).X
        local startX = ICON_X
                        tab.Text = ""
        local label = Instance.new("TextLabel")
        label.Name = "Label"
        label.BackgroundTransparency = 1
        label.AnchorPoint = Vector2.new(0, 0.5)
        label.Position = UDim2.new(0, startX + ICON + GAP, 0.5, 0)
        label.Size = UDim2.fromOffset(textW + 4, 20)
        label.FontFace = font
        label.TextSize = textSize
        label.Text = text
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.ZIndex = 4
        label.Active = false
        label.Parent = tab
        table.insert(uiState.sidebarFade, label)
        local container = Instance.new("Frame")
        container.Name = "Icon"
        container.BackgroundTransparency = 1
        container.AnchorPoint = Vector2.new(0, 0.5)
        container.Position = UDim2.new(0, startX, 0.5, 0)
        container.Size = UDim2.fromOffset(ICON, ICON)
        container.ZIndex = 4
        container.Active = false
        container.Parent = tab
        local parts = {}
        local asset = iconAssets[kind]
        if asset then
            local image = Instance.new("ImageLabel")
            image.Name = "Image"
            image.BackgroundTransparency = 1
            if kind == "Home" or kind == "Lobby" then
                -- ikona Home lekko mniejsza (wysrodkowana w tym samym slocie, wiec napis sie nie przesuwa)
                image.AnchorPoint = Vector2.new(0.5, 0.5)
                image.Position = UDim2.fromScale(0.5, 0.5)
                image.Size = kind == "Home" and UDim2.fromScale(0.92, 0.92) or (kind == "Lobby" and UDim2.fromScale(0.9, 0.9) or UDim2.fromScale(0.8, 0.8))
            else
                image.Size = UDim2.fromScale(1, 1)
            end
            image.Image = asset
            image.ScaleType = Enum.ScaleType.Fit
            image.ZIndex = 4
            image.Active = false
            image.Parent = container
            table.insert(parts, { image, "ImageColor3" })
        else
            builders[kind](container, parts)
            if kind == "Home" then
                -- zapasowa ikona (rysowana z ramek): powieksz od srodka, wyrownujac kwadratowa siatke 18x18
                container.AnchorPoint = Vector2.new(0.5, 0.5)
                container.Position = UDim2.new(0, startX + ICON / 2 - 1, 0.5, -1)
                local zoom = Instance.new("UIScale")
                zoom.Scale = 1.2
                zoom.Parent = container
            end
        end
                local function recolor()
            local color = tab.TextColor3
            label.TextColor3 = color
            for _, part in ipairs(parts) do
                part[1][part[2]] = color
            end
        end
        tab:GetPropertyChangedSignal("TextColor3"):Connect(recolor)
        recolor()
    end
    decorateTab(uiState.homeTab, "Home")
    decorateTab(Store.mainTab, "Combat")
    decorateTab(uiState.visualsTab, "Visuals")
    decorateTab(Store.gameTab, "Game") -- klucz ikony; napis na zakladce to "Events" (tab.Text)
    decorateTab(uiState.blacklistTab, "Blacklist")
    decorateTab(uiState.recTab, "Recorder")
    decorateTab(Store.settingsTab, "Settings")
    if uiState.lobbyTab then
        decorateTab(uiState.lobbyTab, "Lobby")
    end
end
do
    local SB_EXP, SB_COL = uiState.sidebarW, uiState.sidebarColW
    local SLIDE = TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local FADE_OUT = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local FADE_IN = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.12)
        local separator = Instance.new("Frame")
    separator.Name = "Separator"
    separator.AnchorPoint = Vector2.new(1, 0)
    separator.Position = UDim2.new(1, 0, 0, 12)
    separator.Size = UDim2.new(0, 1, 1, -(uiState.statsH + 24))
    separator.BackgroundColor3 = COLORS.border
    separator.BorderSizePixel = 0
    separator.ZIndex = 3
    separator.Parent = tabsRow
    uiState.sideSeparator = separator
    onRepaint(function()
        separator.BackgroundColor3 = COLORS.border
    end)
        function uiState.setSidebarCollapsed(collapsed, instant)
        collapsed = collapsed and true or false
        uiState.sidebarCollapsed = collapsed
        if uiState.sidebarIconSetState then
            pcall(uiState.sidebarIconSetState, collapsed)
        end
        local sidebarSize = UDim2.new(0, collapsed and SB_COL or SB_EXP, 1, 0)
        local panelSize = UDim2.fromOffset(
            uiState.frameWidth(), frame.Size.Y.Offset
        )
        local function applyFade(isInstant)
            for _, item in ipairs(uiState.sidebarFade) do
                local prop = item:IsA("ImageLabel") and "ImageTransparency" or "TextTransparency"
                local target = collapsed and 1 or 0
                if isInstant then
                    item[prop] = target
                else
                    TweenService:Create(item, collapsed and FADE_OUT or FADE_IN, {
                        [prop] = target,
                    }):Play()
                end
            end
            -- Tytul (z obrysem/gradientem) calkowicie ukryty przy zminimalizowanym sidebarze.
            if isInstant then
                titleLabel.Visible = not collapsed
            elseif collapsed then
                task.delay(FADE_OUT.Time, function()
                    if uiState.sidebarCollapsed then
                        titleLabel.Visible = false
                    end
                end)
            else
                titleLabel.Visible = true
            end
        end
        if instant then
            tabsRow.Size = sidebarSize
            titleBar.Size = UDim2.new(0, collapsed and SB_COL or SB_EXP, 0, uiState.headerH)
            frame.Size = panelSize
            applyFade(true)
            return
        end
        TweenService:Create(tabsRow, SLIDE, { Size = sidebarSize }):Play()
        TweenService:Create(titleBar, SLIDE, { Size = UDim2.new(0, collapsed and SB_COL or SB_EXP, 0, uiState.headerH) }):Play()
        TweenService:Create(frame, SLIDE, { Size = panelSize }):Play()
        applyFade(false)
        saveSettings()
    end
    -- przycisk zwijania / rozwijania sidebaru: na dole paska bocznego, wyglada jak zakladka
    -- (bez skalowania i obrotow, zeby hover/klik nie migotal)
    do
        local ICON_W = 20
        local ICON_BOX = 32 -- kwadratowy przycisk tylko wokol ikonki (nie na caly sidebar)
        local button = Instance.new("TextButton")
        button.Name = "CollapseButton"
        button.AnchorPoint = Vector2.new(0, 1)
        button.Position = UDim2.new(0, math.floor((SB_COL - ICON_BOX) / 2), 1, -8)
        button.Size = UDim2.fromOffset(ICON_BOX, ICON_BOX)
        button.BackgroundColor3 = COLORS.accent
        button.BackgroundTransparency = 1
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Text = ""
        button.ZIndex = 3
        button.Parent = sidebarBody
        addCorner(button, 6)
        -- Ikona: ostry PNG (zaokraglony panel + pionowa kreska przy prawej krawedzi);
        -- zapasowo rysunek wektorowy, gdy brak dostepu do writefile/getcustomasset.
        local glyph = Instance.new("Frame")
        glyph.Name = "Glyph"
        glyph.BackgroundTransparency = 1
        glyph.AnchorPoint = Vector2.new(0.5, 0.5)
        glyph.Position = UDim2.fromScale(0.5, 0.5)
        glyph.Size = UDim2.fromOffset(ICON_W, ICON_W)
        glyph.ZIndex = 4
        glyph.Active = false
        glyph.Parent = button
        local glyphImage = nil
        local glyphStroke = nil
        local glyphDivider = nil
        local toggleIcon = uiState.sidebarToggleIconAsset
        if toggleIcon then
            glyphImage = Instance.new("ImageLabel")
            glyphImage.Name = "Icon"
            glyphImage.AnchorPoint = Vector2.new(0.5, 0.5)
            glyphImage.Position = UDim2.fromScale(0.5, 0.5)
            glyphImage.Size = UDim2.fromOffset(18, 18)
            glyphImage.BackgroundTransparency = 1
            glyphImage.Image = toggleIcon
            glyphImage.ImageColor3 = COLORS.muted
            glyphImage.ScaleType = Enum.ScaleType.Fit
            glyphImage.ZIndex = 4
            glyphImage.Active = false
            glyphImage.Parent = glyph
        else
            local ICON_STROKE = 1.8
            local fallback = Instance.new("Frame")
            fallback.Name = "Fallback"
            fallback.AnchorPoint = Vector2.new(0.5, 0.5)
            fallback.Position = UDim2.fromScale(0.5, 0.5)
            fallback.Size = UDim2.fromOffset(13, 13)
            fallback.BackgroundTransparency = 1
            fallback.ZIndex = 4
            fallback.Active = false
            fallback.Parent = glyph
            local glyphCorner = Instance.new("UICorner")
            glyphCorner.CornerRadius = UDim.new(0, 3)
            glyphCorner.Parent = fallback
            glyphStroke = Instance.new("UIStroke")
            glyphStroke.Name = "Outline"
            glyphStroke.Thickness = ICON_STROKE
            glyphStroke.Color = COLORS.muted
            glyphStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            glyphStroke.LineJoinMode = Enum.LineJoinMode.Round
            glyphStroke.Parent = fallback
            glyphDivider = Instance.new("Frame")
            glyphDivider.Name = "Divider"
            glyphDivider.AnchorPoint = Vector2.new(0, 0.5)
            glyphDivider.Position = UDim2.new(0, 8, 0.5, 0)
            glyphDivider.Size = UDim2.new(0, ICON_STROKE, 1, -ICON_STROKE - 1)
            glyphDivider.BackgroundColor3 = COLORS.muted
            glyphDivider.BorderSizePixel = 0
            glyphDivider.ZIndex = 4
            glyphDivider.Active = false
            glyphDivider.Parent = fallback
        end
        uiState.sidebarToggleGlyph = glyph
        local hovered = false
        local function paint()
            local color = hovered and COLORS.text or COLORS.muted
            if glyphImage then
                glyphImage.ImageColor3 = color
            end
            if glyphStroke then
                glyphStroke.Color = color
            end
            if glyphDivider then
                glyphDivider.BackgroundColor3 = color
            end
        end
        paint()
        onRepaint(function()
            button.BackgroundColor3 = COLORS.accent
            paint()
        end)
        button.MouseEnter:Connect(function()
            hovered = true
            paint()
            TweenService:Create(button, Store.TWEEN_FAST, { BackgroundTransparency = 0.94 }):Play()
        end)
        button.MouseLeave:Connect(function()
            hovered = false
            paint()
            TweenService:Create(button, Store.TWEEN_FAST, { BackgroundTransparency = 1 }):Play()
        end)
        button.Activated:Connect(function()
            if uiState.playUiSound then
                uiState.playUiSound("click")
            end
            uiState.setSidebarCollapsed(not uiState.sidebarCollapsed)
        end)

    end
        uiState.setSidebarCollapsed(uiState.sidebarCollapsed, true)
end
local mainPage = Instance.new("ScrollingFrame")
mainPage.Name = "MainPage"
mainPage.Position = UDim2.fromOffset(0, 0)
mainPage.Size = UDim2.new(1, 0, 1, -8)
mainPage.BackgroundTransparency = 1
mainPage.BorderSizePixel = 0
mainPage.ZIndex = 3
mainPage.ScrollingDirection = Enum.ScrollingDirection.Y
mainPage.CanvasSize = UDim2.new(0, 0, 0, 0)
mainPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
mainPage.ScrollBarThickness = 3
mainPage.ScrollBarImageColor3 = COLORS.accent
mainPage.ScrollBarImageTransparency = 0.3
mainPage.Parent = uiState.content
onRepaint(function()
    mainPage.ScrollBarImageColor3 = COLORS.accent
end)
Store.mainPageLayout = Instance.new("UIListLayout")
Store.mainPageLayout.SortOrder = Enum.SortOrder.LayoutOrder
Store.mainPageLayout.Padding = UDim.new(0, 7)
Store.mainPageLayout.Parent = mainPage
Store.mainPagePadding = Instance.new("UIPadding")
Store.mainPagePadding.PaddingTop = UDim.new(0, 16)
Store.mainPagePadding.PaddingLeft = UDim.new(0, 12)
Store.mainPagePadding.PaddingRight = UDim.new(0, 12) Store.mainPagePadding.PaddingBottom = UDim.new(0, 12)
Store.mainPagePadding.Parent = mainPage
local settingsPage = Instance.new("ScrollingFrame")
settingsPage.Name = "SettingsPage"
settingsPage.Position = UDim2.fromOffset(0, 0)
settingsPage.Size = UDim2.new(1, 0, 1, -8)
settingsPage.BackgroundTransparency = 1
settingsPage.BorderSizePixel = 0
settingsPage.Visible = false
settingsPage.ZIndex = 3
settingsPage.ScrollingDirection = Enum.ScrollingDirection.Y
settingsPage.CanvasSize = UDim2.new(0, 0, 0, 0)
settingsPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
settingsPage.ScrollBarThickness = 3
settingsPage.ScrollBarImageColor3 = COLORS.accent
settingsPage.ScrollBarImageTransparency = 0.3
settingsPage.Parent = uiState.content
onRepaint(function()
    settingsPage.ScrollBarImageColor3 = COLORS.accent
end)
Store.settingsPageLayout = Instance.new("UIListLayout")
Store.settingsPageLayout.SortOrder = Enum.SortOrder.LayoutOrder
Store.settingsPageLayout.Padding = UDim.new(0, 7)
Store.settingsPageLayout.Parent = settingsPage
Store.settingsPagePadding = Instance.new("UIPadding")
Store.settingsPagePadding.PaddingTop = UDim.new(0, 16)
Store.settingsPagePadding.PaddingLeft = UDim.new(0, 12)
Store.settingsPagePadding.PaddingRight = UDim.new(0, 12)
Store.settingsPagePadding.PaddingBottom = UDim.new(0, 12)
Store.settingsPagePadding.Parent = settingsPage
do
    local visualsPage = Instance.new("ScrollingFrame")
    visualsPage.Name = "VisualsPage"
    visualsPage.Position = UDim2.fromOffset(0, 0)
    visualsPage.Size = UDim2.new(1, 0, 1, -8)
    visualsPage.BackgroundTransparency = 1
    visualsPage.BorderSizePixel = 0
    visualsPage.Visible = false
    visualsPage.ZIndex = 3
    visualsPage.ScrollingDirection = Enum.ScrollingDirection.Y
    visualsPage.CanvasSize = UDim2.new(0, 0, 0, 0)
    visualsPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
    visualsPage.ScrollBarThickness = 3
    visualsPage.ScrollBarImageColor3 = COLORS.accent
    visualsPage.ScrollBarImageTransparency = 0.3
    visualsPage.Parent = uiState.content
    onRepaint(function()
        visualsPage.ScrollBarImageColor3 = COLORS.accent
    end)
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 7)
    layout.Parent = visualsPage
    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 16)
    padding.PaddingLeft = UDim.new(0, 12)
    padding.PaddingRight = UDim.new(0, 12)     padding.PaddingBottom = UDim.new(0, 12)
    padding.Parent = visualsPage
    uiState.visualsPage = visualsPage
end
do
    local function makePage(name)
        local page = Instance.new("ScrollingFrame")
        page.Name = name
        page.Position = UDim2.fromOffset(0, 0)
        page.Size = UDim2.new(1, 0, 1, -8)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.Visible = false
        page.ZIndex = 3
        page.ScrollingDirection = Enum.ScrollingDirection.Y
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.ScrollBarThickness = 3
        page.ScrollBarImageColor3 = COLORS.accent
        page.ScrollBarImageTransparency = 0.3
        page.Parent = uiState.content
        onRepaint(function()
            page.ScrollBarImageColor3 = COLORS.accent
        end)
        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Padding = UDim.new(0, 7)
        layout.Parent = page
        local padding = Instance.new("UIPadding")
        padding.PaddingTop = UDim.new(0, 16)
        padding.PaddingLeft = UDim.new(0, 12)
        padding.PaddingRight = UDim.new(0, 12)
        padding.PaddingBottom = UDim.new(0, 12)
        padding.Parent = page
        return page
    end
    uiState.homePage = makePage("HomePage")
    uiState.blacklistPage = makePage("BlacklistPage")
    uiState.recPage = makePage("RecorderPage")
    uiState.gamePage = makePage("GamePage")
    if uiState.lobbyEnabled then
        uiState.lobbyPage = makePage("LobbyPage")
    end
        uiState.homePage.Visible = true
    mainPage.Visible = false
end
local groups = {}
do
-- Wysokosc kontenerow z UIListLayout/UIGridLayout liczona recznie.
-- AutomaticSize.Y potrafi sie nie odswiezyc (szczegolnie przy zagniezdzonych
-- układach), przez co tlo panelu zostaje uciete, a jego elementy dalej wystaja.
uiState.groupRefreshers = setmetatable({}, { __mode = "k" })
function uiState.fitListHeight(frame, layout, padTop, padBottom, zeroWhenHidden)
    frame.AutomaticSize = Enum.AutomaticSize.None
    local function resolve(value)
        if type(value) == "function" then
            return value() or 0
        end
        return value or 0
    end
    local function apply()
        if not frame.Parent or frame:GetAttribute("NoAutoSize") then
            return
        end
        local height = 0
        if not zeroWhenHidden or frame.Visible then
            height = uiState.unscale(layout.AbsoluteContentSize.Y) + resolve(padTop) + resolve(padBottom)
        end
        if frame.Size.Y.Scale ~= 0 or math.abs(frame.Size.Y.Offset - height) > 0.5 then
            frame.Size = UDim2.new(frame.Size.X.Scale, frame.Size.X.Offset, 0, height)
        end
    end
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(apply)
    if zeroWhenHidden then
        frame:GetPropertyChangedSignal("Visible"):Connect(apply)
    end
    apply()
    return apply
end
local function createGroup(name, order, initiallyOpen, parent)
    local container = Instance.new("Frame")
    container.Name = name .. "Group"
    container.LayoutOrder = order
    container.Size = UDim2.new(1, 0, 0, 0)
    container.BackgroundColor3 = COLORS.row
    container.BackgroundTransparency = 0     container.BorderSizePixel = 0
    container.ZIndex = 3
    container:SetAttribute("GlassPanel", true) -- panele sekcji (Automation, Protection, Aim itd.) sa bardziej przezroczyste
    container.Parent = parent or settingsPage
    addCorner(container, 6)
    addDepth(container)
        local containerPad = Instance.new("UIPadding")
    containerPad.PaddingTop = UDim.new(0, 4)
    containerPad.PaddingBottom = UDim.new(0, 4)
    containerPad.PaddingLeft = UDim.new(0, 4)
    containerPad.PaddingRight = UDim.new(0, 4)
    containerPad.Parent = container
    onRepaint(function()
        container.BackgroundColor3 = COLORS.row
    end)
    local containerLayout = Instance.new("UIListLayout")
    containerLayout.SortOrder = Enum.SortOrder.LayoutOrder
    containerLayout.Padding = UDim.new(0, 4)
    containerLayout.Parent = container
        local header = Instance.new("TextButton")
    header.Name = "GroupHeader"
    header.LayoutOrder = 0
    header.Size = UDim2.new(1, 0, 0, uiState.sz(30))
    header.BackgroundColor3 = COLORS.row
    header.BorderSizePixel = 0
    header.AutoButtonColor = false
    header.Text = ""
    header.ZIndex = 3
    header.Parent = container
    header.BackgroundTransparency = 1     addCorner(header, 6)
        header.MouseEnter:Connect(function()
        TweenService:Create(container, Store.TWEEN_FAST, { BackgroundColor3 = COLORS.rowHover }):Play()
    end)
    header.MouseLeave:Connect(function()
        TweenService:Create(container, Store.TWEEN_FAST, { BackgroundColor3 = COLORS.row }):Play()
    end)
    addPressEffect(header)
    local headerLabel = Instance.new("TextLabel")
    headerLabel.Size = UDim2.new(1, -40, 1, 0)
    headerLabel.Position = UDim2.fromOffset(16, 0)
    headerLabel.BackgroundTransparency = 1
    headerLabel.FontFace = FontKit.Bold
    headerLabel.TextSize = 15
    headerLabel.TextColor3 = COLORS.text
    headerLabel.TextXAlignment = Enum.TextXAlignment.Left
    headerLabel.Text = name
    headerLabel.ZIndex = 4
    headerLabel.Parent = header
        local accentBar = Instance.new("Frame")
    accentBar.Name = "Accent"
    accentBar.AnchorPoint = Vector2.new(0, 0.5)
    accentBar.Position = UDim2.new(0, 7, 0.5, 0)
    accentBar.Size = UDim2.fromOffset(3, 14)
    accentBar.BackgroundColor3 = COLORS.section
    accentBar.BorderSizePixel = 0
    accentBar.ZIndex = 4
    accentBar.Parent = header
    addCorner(accentBar, 2)
            local isOpen = initiallyOpen and true or false
    local ACCENT_SPRING = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    local function accentTargets(open)
        return {
            Size = open and UDim2.fromOffset(3, 20) or UDim2.fromOffset(3, 8),
            BackgroundColor3 = open and COLORS.section or COLORS.muted,
        }
    end
    local function setIndicator(open, instant)
        isOpen = open
        local labelPos = UDim2.fromOffset(open and 20 or 16, 0)
        if instant then
            for k, v in pairs(accentTargets(open)) do
                accentBar[k] = v
            end
            headerLabel.Position = labelPos
            return
        end
        TweenService:Create(accentBar, ACCENT_SPRING, accentTargets(open)):Play()
        TweenService:Create(headerLabel, Store.TWEEN_FAST, { Position = labelPos }):Play()
    end
    setIndicator(isOpen, true)
        local content = Instance.new("Frame")
    content.Name = "GroupContent"
    content.LayoutOrder = 1
    content.Size = UDim2.new(1, 0, 0, 0)
    content.BackgroundTransparency = 1
    content.ClipsDescendants = true
    content.Visible = initiallyOpen and true or false
    content.ZIndex = 3
    content.Parent = container
    local contentLayout = Instance.new("UIListLayout")
    contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
    contentLayout.Padding = UDim.new(0, 4)
    contentLayout.Parent = content
        local contentPad = Instance.new("UIPadding")
    contentPad.PaddingLeft = UDim.new(0, 0)
    contentPad.PaddingRight = UDim.new(0, 0)
    contentPad.Parent = content
    onRepaint(function()
        header.BackgroundColor3 = COLORS.row
        headerLabel.TextColor3 = COLORS.text
        accentBar.BackgroundColor3 = isOpen and COLORS.section or COLORS.muted
    end)
            local refreshContent, refreshContainer
    local function applyPad(open)
        local pad = UDim.new(0, open and 4 or 0)
        containerPad.PaddingTop = pad
        containerPad.PaddingBottom = pad
        containerPad.PaddingLeft = UDim.new(0, 4)
        containerPad.PaddingRight = UDim.new(0, 4)
        if refreshContainer then
            refreshContainer()
        end
    end
    applyPad(content.Visible)
    refreshContent = uiState.fitListHeight(content, contentLayout,
        function() return contentPad.PaddingTop.Offset end,
        function() return contentPad.PaddingBottom.Offset end,
        true)
    refreshContainer = uiState.fitListHeight(container, containerLayout,
        function() return containerPad.PaddingTop.Offset end,
        function() return containerPad.PaddingBottom.Offset end)
    local function refreshGroup()
        if refreshContent then
            refreshContent()
        end
        if refreshContainer then
            refreshContainer()
        end
    end
    uiState.groupRefreshers[container] = refreshGroup
    content:GetPropertyChangedSignal("Visible"):Connect(function()
        task.defer(function()
            if container.Parent then
                refreshGroup()
            end
        end)
    end)
    local groupTweens = {}
    local groupAnimToken = 0
    local groupAnimInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local function animateGroup(open)
        groupAnimToken += 1
        local token = groupAnimToken
        for _, tween in ipairs(groupTweens) do
            pcall(function() tween:Cancel() end)
        end
        table.clear(groupTweens)
        local padVal = open and 4 or 0
        local headerH = header.Size.Y.Offset
        local contentTarget = 0
        if open then
            contentTarget = uiState.unscale(contentLayout.AbsoluteContentSize.Y)
                + contentPad.PaddingTop.Offset + contentPad.PaddingBottom.Offset
        end
        local containerTarget = headerH + (open and (containerLayout.Padding.Offset + contentTarget + padVal * 2) or 0)
        content:SetAttribute("NoAutoSize", true)
        container:SetAttribute("NoAutoSize", true)
        content.Visible = true
        local contentTween = TweenService:Create(content, groupAnimInfo, {
            Size = UDim2.new(1, 0, 0, contentTarget),
        })
        local containerTween = TweenService:Create(container, groupAnimInfo, {
            Size = UDim2.new(1, 0, 0, containerTarget),
        })
        local padTween = TweenService:Create(containerPad, groupAnimInfo, {
            PaddingTop = UDim.new(0, padVal),
            PaddingBottom = UDim.new(0, padVal),
        })
        local remaining = 3
        local function finish()
            remaining -= 1
            if remaining > 0 or token ~= groupAnimToken then
                return
            end
            content:SetAttribute("NoAutoSize", nil)
            container:SetAttribute("NoAutoSize", nil)
            if not open then
                content.Visible = false
                content.Size = UDim2.new(1, 0, 0, 0)
            else
                content.Size = UDim2.new(1, 0, 0, contentTarget)
            end
            containerPad.PaddingTop = UDim.new(0, padVal)
            containerPad.PaddingBottom = UDim.new(0, padVal)
            containerPad.PaddingLeft = UDim.new(0, 4)
            containerPad.PaddingRight = UDim.new(0, 4)
            refreshGroup()
        end
        contentTween.Completed:Connect(finish)
        containerTween.Completed:Connect(finish)
        padTween.Completed:Connect(finish)
        table.insert(groupTweens, contentTween)
        table.insert(groupTweens, containerTween)
        table.insert(groupTweens, padTween)
        contentTween:Play()
        containerTween:Play()
        padTween:Play()
    end
    header.Activated:Connect(function()
        local open = not isOpen
        setIndicator(open, false)
        animateGroup(open)
    end)
    return content, header, headerLabel, container
end
uiState.createGroup = createGroup
groups.blacklist = uiState.blacklistPage groups.config = createGroup("Configuration", 0, false)
uiState.visualsGroups = {}
uiState.visualsGroups.players =
    createGroup("Players", 1, true, uiState.visualsPage)
uiState.visualsGroups.game =
    createGroup("Game", 2, true, uiState.visualsPage)
uiState.gameGroups = {}
uiState.gameGroups.maze = createGroup("Maze", 1, true, uiState.gamePage)
uiState.gameGroups.noMansLand = createGroup("No Man's Land", 2, true, uiState.gamePage)
uiState.gameGroups.thePit = createGroup("The Pit", 3, true, uiState.gamePage)
uiState.gameGroups.splitSecond = createGroup("Split Second", 4, true, uiState.gamePage)
uiState.gameGroups.yard = createGroup("Yard", 5, true, uiState.gamePage)
uiState.combatGroups = {}
uiState.combatGroups.main = uiState.homePage
uiState.combatGroups.automation = createGroup("Automation", 10, true, uiState.homePage)
uiState.combatGroups.protection = createGroup("Protection", 20, true, uiState.homePage)
-- Combat tab: sekcje "Aim" (Aim lock, Target, 1v1 mode)
-- oraz "Melee" (Hitbox Expander, Show Hitbox, Auto Hit, Hook Fists, Ghost Push).
uiState.combatGroups.pvp = createGroup("Aim", 1, true, mainPage)
uiState.combatGroups.hitbox = createGroup("Melee", 2, true, mainPage)
groups.colors = createGroup("Highlight Colors", 1, true)
function uiState.buildThemePicker(parent, order)
    local row = Instance.new("Frame")
    row.Name = "ThemeRow"
    row.LayoutOrder = order or 1
    local columns = 6
    local rowCount = math.ceil(#uiState.themeOrder / columns)
    row.Size = UDim2.new(1, 0, 0, 36 + rowCount * 38)
    row.BackgroundColor3 = COLORS.row
    row.BorderSizePixel = 0
    row.ZIndex = 3
    row.Parent = parent
    addCorner(row, 6)
    addDepth(row)
    addStroke(row, 0.3)
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0.5, -10, 0, 22)
    title.Position = UDim2.fromOffset(12, 6)
    title.BackgroundTransparency = 1
    title.FontFace = FontKit.Medium
    title.TextSize = 15
    title.TextColor3 = COLORS.text
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = "UI theme"
    title.ZIndex = 4
    title.Parent = row
    local current = Instance.new("TextLabel")
    current.AnchorPoint = Vector2.new(1, 0)
    current.Size = UDim2.new(0.5, -10, 0, 22)
    current.Position = UDim2.new(1, -12, 0, 6)
    current.BackgroundTransparency = 1
    current.FontFace = FontKit.SemiBold
    current.TextSize = 14
    current.TextColor3 = COLORS.muted
    current.TextXAlignment = Enum.TextXAlignment.Right
    current.Text = uiState.themeName
    current.ZIndex = 4
    current.Parent = row
    local swatches = {}
    local function refresh()
        current.Text = uiState.themeName
        for name, swatch in pairs(swatches) do
            local ring = swatch:FindFirstChildOfClass("UIStroke")
            if ring then
                ring.Color = COLORS.text
                ring.Transparency = (name == uiState.themeName) and 0 or 1
            end
        end
    end
    for index, name in ipairs(uiState.themeOrder) do
        local swatch = Instance.new("TextButton")
        swatch.Name = "Theme_" .. name
        swatch.AutoButtonColor = false
        swatch.Text = ""
        local col = (index - 1) % columns
        local line = math.floor((index - 1) / columns)
        swatch.Size = UDim2.fromOffset(28, 28)
        swatch.Position = UDim2.fromOffset(12 + col * 42, 34 + line * 38)
        swatch.BackgroundColor3 = uiState.themes[name].accent
        swatch.BorderSizePixel = 0
        swatch.ZIndex = 4
        swatch:SetAttribute("NoTheme", true)         swatch.Parent = row
        addCorner(swatch, 14, true)
        addPressEffect(swatch)
        local ring = Instance.new("UIStroke")
        ring.Thickness = 2
        ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        ring.Transparency = 1
        ring.Parent = swatch
        local palette = uiState.themes[name]
        if palette.toggle ~= palette.accent then
            swatch.BackgroundColor3 = Color3.new(1, 1, 1)
            local stripes = Instance.new("UIGradient")
            stripes.Rotation = 45
            stripes.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0.00, palette.accent),
                ColorSequenceKeypoint.new(0.36, palette.accent),
                ColorSequenceKeypoint.new(0.37, palette.toggle),
                ColorSequenceKeypoint.new(0.63, palette.toggle),
                ColorSequenceKeypoint.new(0.64, palette.slider),
                ColorSequenceKeypoint.new(1.00, palette.slider),
            })
            stripes.Parent = swatch
        end
        swatch.Activated:Connect(function()
            if uiState.closeRgbPicker then
                uiState.closeRgbPicker()
            end
            uiState.applyTheme(name)
            saveSettings()
        end)
        swatches[name] = swatch
    end
    onRepaint(function()
        row.BackgroundColor3 = COLORS.row
        title.TextColor3 = COLORS.text
        current.TextColor3 = COLORS.muted
        refresh()
    end)
    refresh()
end
do
    local Stats = game:GetService("Stats")

    ----------------------------------------------------------------
    -- SEKCJE: maly naglowek (kropka + NAPIS + linia) dla list toggli
    -- uzycie: uiState.makeSection(parent, "Nazwa", LayoutOrder)
    ----------------------------------------------------------------
    function uiState.makeSection(parent, text, order)
        local holder = Instance.new("Frame")
        holder.Name = "Section_" .. text
        holder.LayoutOrder = order
        holder.Size = UDim2.new(1, 0, 0, 24)
        holder.BackgroundTransparency = 1
        holder.BorderSizePixel = 0
        holder.ZIndex = 3
        holder.Parent = parent

        local dot = Instance.new("Frame")
        dot.AnchorPoint = Vector2.new(0, 0.5)
        dot.Position = UDim2.new(0, 4, 0.5, 2)
        dot.Size = UDim2.fromOffset(3, 10)
        dot.BorderSizePixel = 0
        dot.ZIndex = 4
        dot.Parent = holder
        addCorner(dot, 2)

        local upper = string.upper(text)
        local textW = FontKit.measure(upper, 11, FontKit.Bold, Vector2.new(300, 20)).X

        local label = Instance.new("TextLabel")
        label.AnchorPoint = Vector2.new(0, 0.5)
        label.Position = UDim2.new(0, 14, 0.5, 2)
        label.Size = UDim2.fromOffset(textW + 4, 16)
        label.BackgroundTransparency = 1
        label.FontFace = FontKit.Bold
        label.TextSize = 12
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Text = upper
        label.ZIndex = 4
        label.Parent = holder

        local line = Instance.new("Frame")
        line.AnchorPoint = Vector2.new(0, 0.5)
        line.Position = UDim2.new(0, 14 + textW + 12, 0.5, 2)
        line.Size = UDim2.new(1, -(14 + textW + 12 + 4), 0, 1)
        line.BorderSizePixel = 0
        line.ZIndex = 4
        line.Parent = holder

        local function repaint()
            dot.BackgroundColor3 = COLORS.accent
            label.TextColor3 = COLORS.muted
            line.BackgroundColor3 = COLORS.border
        end
        repaint()
        onRepaint(repaint)
        return holder
    end

    -- sekcje na stronie Main (LayoutOrder toggli: 11-12, 21-23)

end
uiState.buildThemePicker(groups.config, 13)

-- ====== BACKGROUND PICKER (Settings > Background) ======
function uiState.buildBackgroundPicker()
    local content = uiState.createGroup("Background", 2, false)
    uiState.bgGroupContent = content
    local TILE_W, TILE_H, MAX_CUSTOM = 76, 46, 12
    local row = Instance.new("Frame")
    row.Name = "BackgroundRow"
    row.LayoutOrder = 1
    row.Size = UDim2.new(1, 0, 0, 0)
    row.AutomaticSize = Enum.AutomaticSize.Y
    row.BackgroundColor3 = COLORS.row
    row.BorderSizePixel = 0
    row.ZIndex = 3
    row.Parent = content
    addCorner(row, 6)
    addDepth(row)
    addStroke(row, 0.3)
    local rowPad = Instance.new("UIPadding")
    rowPad.PaddingTop = UDim.new(0, 6)
    rowPad.PaddingBottom = UDim.new(0, 10)
    rowPad.PaddingLeft = UDim.new(0, 12)
    rowPad.PaddingRight = UDim.new(0, 12)
    rowPad.Parent = row
    local rowLayout = Instance.new("UIListLayout")
    rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
    rowLayout.Padding = UDim.new(0, 6)
    rowLayout.Parent = row
    uiState.fitListHeight(row, rowLayout,
        function() return rowPad.PaddingTop.Offset end,
        function() return rowPad.PaddingBottom.Offset end)

    local title = Instance.new("TextLabel")
    title.LayoutOrder = 1
    title.Size = UDim2.new(1, 0, 0, 22)
    title.BackgroundTransparency = 1
    title.FontFace = FontKit.Medium
    title.TextSize = 15
    title.TextColor3 = COLORS.text
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = "Panel background"
    title.ZIndex = 4
    title.Parent = row

    local status = Instance.new("TextLabel")
    status.LayoutOrder = 2
    status.Size = UDim2.new(1, 0, 0, 0)
    status.AutomaticSize = Enum.AutomaticSize.Y
    status.BackgroundTransparency = 1
    status.FontFace = FontKit.Regular
    status.TextSize = 12
    status.TextWrapped = true
    status.TextColor3 = COLORS.muted
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.ZIndex = 4
    status.Parent = row
    local HINT = "Pick a background, or press + and paste a Decal asset ID."
    status.Text = HINT
    function uiState.bgSetStatus(text)
        status.Text = text or HINT
    end

    local grid = Instance.new("Frame")
    grid.LayoutOrder = 3
    grid.Size = UDim2.new(1, 0, 0, 0)
    grid.AutomaticSize = Enum.AutomaticSize.Y
    grid.BackgroundTransparency = 1
    grid.ZIndex = 4
    grid.Parent = row
    local gridLayout = Instance.new("UIGridLayout")
    gridLayout.CellSize = UDim2.fromOffset(TILE_W, TILE_H + 16)
    gridLayout.CellPadding = UDim2.fromOffset(8, 6)
    gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
    gridLayout.Parent = grid
    uiState.fitListHeight(grid, gridLayout)

    -- pole na wpisanie ID (po kliknieciu +)
    local inputRow = Instance.new("Frame")
    inputRow.LayoutOrder = 4
    inputRow.Size = UDim2.new(1, 0, 0, 30)
    inputRow.BackgroundTransparency = 1
    inputRow.Visible = false
    inputRow.ZIndex = 4
    inputRow.Parent = row
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -70, 1, 0)
    box.BackgroundColor3 = COLORS.rowHover
    box.BorderSizePixel = 0
    box.FontFace = FontKit.Regular
    box.TextSize = 13
    box.TextColor3 = COLORS.text
    box.PlaceholderText = "Decal asset ID"
    box.PlaceholderColor3 = COLORS.muted
    box.Text = ""
    box.ClearTextOnFocus = false
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.ZIndex = 5
    box.Parent = inputRow
    addCorner(box, 6)
    local boxPad = Instance.new("UIPadding")
    boxPad.PaddingLeft = UDim.new(0, 8)
    boxPad.PaddingRight = UDim.new(0, 8)
    boxPad.Parent = box
    local addBtn = Instance.new("TextButton")
    addBtn.AnchorPoint = Vector2.new(1, 0)
    addBtn.Position = UDim2.fromScale(1, 0)
    addBtn.Size = UDim2.new(0, 62, 1, 0)
    addBtn.BackgroundColor3 = COLORS.accent
    addBtn.BorderSizePixel = 0
    addBtn.AutoButtonColor = false
    addBtn.FontFace = FontKit.SemiBold
    addBtn.TextSize = 13
    addBtn.TextColor3 = Color3.new(1, 1, 1)
    addBtn.Text = "Add"
    addBtn.ZIndex = 5
    addBtn:SetAttribute("NoTheme", true)
    addBtn.Parent = inputRow
    addCorner(addBtn, 6)
    addPressEffect(addBtn)

    local rebuild
    local function select(id)
        uiState.bgAssetId = id
        uiState.bgEnabled = true
        if uiState.bgToggleUpdate then uiState.bgToggleUpdate(true) end
        uiState.bgSetStatus(nil)
        uiState.applyBackground()
        rebuild()
        saveSettings()
    end
    local function removeCustom(id)
        for i, v in ipairs(uiState.bgCustom) do
            if v == id then
                table.remove(uiState.bgCustom, i)
                break
            end
        end
        if tostring(uiState.bgAssetId) == id then
            uiState.bgAssetId = uiState.BG_DEFAULT_ID
            uiState.applyBackground()
        end
        rebuild()
        saveSettings()
    end

    local function makeTile(order, id, caption, removable)
        local cell = Instance.new("Frame")
        cell.Name = "BgTile_" .. id
        cell.LayoutOrder = order
        cell.BackgroundTransparency = 1
        cell.ZIndex = 4
        cell.Parent = grid
        local preview = Instance.new("ImageButton")
        preview.Size = UDim2.new(1, 0, 0, TILE_H)
        preview.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
        preview.BorderSizePixel = 0
        preview.AutoButtonColor = false
        preview.ScaleType = Enum.ScaleType.Crop
        preview.ZIndex = 5
        preview:SetAttribute("NoTheme", true)
        preview.Parent = cell
        addCorner(preview, 6)
        addPressEffect(preview)
        local ring = Instance.new("UIStroke")
        ring.Thickness = 2
        ring.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        ring.Color = COLORS.accent
        ring.Transparency = (tostring(uiState.bgAssetId) == id) and 0 or 1
        ring.Parent = preview
        local failed = Instance.new("TextLabel")
        failed.Size = UDim2.fromScale(1, 1)
        failed.BackgroundTransparency = 1
        failed.FontFace = FontKit.Medium
        failed.TextSize = 11
        failed.TextColor3 = COLORS.muted
        failed.Text = "..."
        failed.ZIndex = 6
        failed:SetAttribute("NoTheme", true)
        failed.Parent = preview
        uiState.loadImageAsync(preview, id, function(loaded)
            if loaded then
                if failed.Parent then failed:Destroy() end
            elseif failed.Parent then
                failed.Text = "failed"
            end
        end)
        local cap = Instance.new("TextLabel")
        cap.AnchorPoint = Vector2.new(0, 1)
        cap.Position = UDim2.fromScale(0, 1)
        cap.Size = UDim2.new(1, 0, 0, 14)
        cap.BackgroundTransparency = 1
        cap.FontFace = FontKit.Medium
        cap.TextSize = 11
        cap.TextColor3 = COLORS.muted
        cap.TextTruncate = Enum.TextTruncate.AtEnd
        cap.Text = caption
        cap.ZIndex = 5
        cap.Parent = cell
        preview.Activated:Connect(function()
            select(id)
        end)
        if removable then
            local x = Instance.new("TextButton")
            x.AnchorPoint = Vector2.new(1, 0)
            x.Position = UDim2.new(1, -3, 0, 3)
            x.Size = UDim2.fromOffset(16, 16)
            x.BackgroundColor3 = Color3.new(0, 0, 0)
            x.BackgroundTransparency = 0.35
            x.BorderSizePixel = 0
            x.AutoButtonColor = false
            x.FontFace = FontKit.Bold
            x.TextSize = 12
            x.TextColor3 = Color3.new(1, 1, 1)
            x.Text = "x"
            x.ZIndex = 7
            x:SetAttribute("NoTheme", true)
            x.Parent = preview
            addCorner(x, 8)
            x.Activated:Connect(function()
                removeCustom(id)
            end)
        end
    end

    function rebuild()
        for _, child in ipairs(grid:GetChildren()) do
            if not child:IsA("UIGridLayout") then
                child:Destroy()
            end
        end
        makeTile(1, uiState.BG_DEFAULT_ID, "Default", false)
        makeTile(2, uiState.BG_OLD_DEFAULT_ID, "Old default", false)
        for i, id in ipairs(uiState.bgCustom) do
            makeTile(2 + i, id, id, true)
        end
        if #uiState.bgCustom < MAX_CUSTOM then
            -- kafelek "+" w stylu miniatur: ciemne tlo, cienka ramka, podpis pod spodem
            local cell = Instance.new("Frame")
            cell.Name = "BgAddTile"
            cell.LayoutOrder = 1000
            cell.BackgroundTransparency = 1
            cell.ZIndex = 4
            cell.Parent = grid
            local plus = Instance.new("TextButton")
            plus.Size = UDim2.new(1, 0, 0, TILE_H)
            plus.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
            plus.BorderSizePixel = 0
            plus.AutoButtonColor = false
            plus.FontFace = FontKit.Medium
            plus.TextSize = 20
            plus.TextColor3 = COLORS.muted
            plus.Text = "+"
            plus.ZIndex = 5
            plus:SetAttribute("NoTheme", true)
            plus.Parent = cell
            addCorner(plus, 6)
            addPressEffect(plus)
            local dash = Instance.new("UIStroke")
            dash.Thickness = 1
            dash.Color = COLORS.border
            dash.Transparency = 0.2
            dash.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            dash.Parent = plus
            local addCap = Instance.new("TextLabel")
            addCap.AnchorPoint = Vector2.new(0, 1)
            addCap.Position = UDim2.fromScale(0, 1)
            addCap.Size = UDim2.new(1, 0, 0, 14)
            addCap.BackgroundTransparency = 1
            addCap.FontFace = FontKit.Medium
            addCap.TextSize = 11
            addCap.TextColor3 = COLORS.muted
            addCap.Text = "Add"
            addCap.ZIndex = 5
            addCap.Parent = cell
            plus.MouseEnter:Connect(function()
                TweenService:Create(dash, Store.TWEEN_FAST, { Color = COLORS.accent, Transparency = 0 }):Play()
                plus.TextColor3 = COLORS.text
            end)
            plus.MouseLeave:Connect(function()
                TweenService:Create(dash, Store.TWEEN_FAST, { Color = COLORS.border, Transparency = 0.2 }):Play()
                plus.TextColor3 = COLORS.muted
            end)
            plus.Activated:Connect(function()
                inputRow.Visible = not inputRow.Visible
                if inputRow.Visible then
                    box:CaptureFocus()
                end
            end)
        end
    end
    uiState.bgPickerRefresh = rebuild

    local function submit()
        local id = tostring(box.Text or ""):match("%d+")
        if not id then
            uiState.bgSetStatus("Enter a numeric Decal asset ID.")
            return
        end
        if id ~= uiState.BG_DEFAULT_ID and id ~= uiState.BG_OLD_DEFAULT_ID and id ~= uiState.BG_LEGACY_OLD_ID then
            local exists = false
            for _, v in ipairs(uiState.bgCustom) do
                if v == id then exists = true break end
            end
            if not exists then
                if #uiState.bgCustom >= MAX_CUSTOM then
                    uiState.bgSetStatus("Limit reached (" .. MAX_CUSTOM .. "). Remove one first.")
                    return
                end
                table.insert(uiState.bgCustom, id)
            end
        end
        box.Text = ""
        inputRow.Visible = false
        select(id)
    end
    addBtn.Activated:Connect(submit)
    box.FocusLost:Connect(function(enterPressed)
        if enterPressed then submit() end
    end)

    onRepaint(function()
        row.BackgroundColor3 = COLORS.row
        title.TextColor3 = COLORS.text
        status.TextColor3 = COLORS.muted
        box.BackgroundColor3 = COLORS.rowHover
        box.TextColor3 = COLORS.text
        addBtn.BackgroundColor3 = COLORS.accent
    end)
    rebuild()
end
uiState.buildBackgroundPicker()
end
-- Split Second zyje teraz w zakladce Events (grupa "Split Second")
Store.splitPage = uiState.gameGroups.splitSecond
local function repaintTabs()
    local tabTween = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local sidebarList = {
        { uiState.homeTab, "Home" },
        { Store.mainTab, "Combat" },
        { uiState.visualsTab, "Visuals" },
        { Store.gameTab, "Events" },
        { uiState.blacklistTab, "Blacklist" },
        { uiState.recTab, "Recorder" },
        { Store.settingsTab, "Settings" },
    }
    if uiState.lobbyTab then
        table.insert(sidebarList, { uiState.lobbyTab, "Lobby" })
    end
    for index, pair in ipairs(sidebarList) do
        local button, tabName = pair[1], pair[2]
        local isActive = activeTab == tabName
        TweenService:Create(button, tabTween, {
            BackgroundColor3 = COLORS.accent,
            BackgroundTransparency = 1,
            TextColor3 = isActive and uiState.tabActiveText or COLORS.muted,
        }):Play()
        if isActive and uiState.movePill then
            -- slot = liczba widocznych tabow przed tym
            local slot = 0
            for i = 1, index - 1 do
                if sidebarList[i][1].Visible then
                    slot += 1
                end
            end
            uiState.movePill(slot)
        end
    end
end
onRepaint(repaintTabs)
uiState.tabSlide = {
    offset = 0.12,       time = 0.30,         stagger = 0.01,     maxDelay = 0.3,      tweens = {},
    moved = {},          clipped = {},        frozen = {},        runId = 0,
}
function uiState.slideWrap(child)
    local parent = child.Parent
    if parent and parent.Name == "SlideHolder" then
        return child
    end
    local holder = Instance.new("Frame")
    holder.Name = "SlideHolder"
    holder.BackgroundTransparency = 1
    holder.BorderSizePixel = 0
    holder.Active = false
    holder.LayoutOrder = child.LayoutOrder
    holder.Size = UDim2.new(child.Size.X.Scale, child.Size.X.Offset, 0, 0)
    holder.AutomaticSize = Enum.AutomaticSize.Y
    holder.ZIndex = child.ZIndex
    holder.Visible = child.Visible
    holder.Parent = parent
    child.Position = UDim2.fromOffset(0, 0)
    child.Parent = holder
        child:GetPropertyChangedSignal("Visible"):Connect(function()
        holder.Visible = child.Visible
    end)
    return child
end
function uiState.resetTabSlide()
    local slide = uiState.tabSlide
    slide.runId += 1
    for _, tween in ipairs(slide.tweens) do
        tween:Cancel()
    end
    table.clear(slide.tweens)
    for element in pairs(slide.moved) do
        if element.Parent then
            element.Position = UDim2.fromOffset(0, 0)
        end
    end
    table.clear(slide.moved)
    for container in pairs(slide.clipped) do
        if container.Parent then
            container.ClipsDescendants = false
        end
    end
    table.clear(slide.clipped)
    for holder in pairs(slide.frozen) do
        if holder.Parent then
            holder.AutomaticSize = Enum.AutomaticSize.Y
            holder.Size = UDim2.new(holder.Size.X.Scale, holder.Size.X.Offset, 0, 0)
        end
    end
    table.clear(slide.frozen)
end
function uiState.collectSlideItems(page)
    local holders = {}
    for _, child in ipairs(page:GetChildren()) do
        if child:IsA("GuiObject") then
                        local element = child.Name == "SlideHolder"
                and child:FindFirstChildWhichIsA("GuiObject")
                or uiState.slideWrap(child)
            if element then
                table.insert(holders, element)
            end
        end
    end
    table.sort(holders, function(a, b)
        return a.Parent.LayoutOrder < b.Parent.LayoutOrder
    end)
    local items = {}
    for _, element in ipairs(holders) do
        if element.Visible then
            local content = element:FindFirstChild("GroupContent")
                        local header = content and element:FindFirstChild("GroupHeader", true)
            if content and header and content.Visible then
                                uiState.slideWrap(header)
                table.insert(items, { element = header, clip = element })
                local rows = {}
                for _, child in ipairs(content:GetChildren()) do
                    if child:IsA("GuiObject") then
                        local row = child.Name == "SlideHolder"
                            and child:FindFirstChildWhichIsA("GuiObject")
                            or uiState.slideWrap(child)
                        if row then
                            table.insert(rows, row)
                        end
                    end
                end
                table.sort(rows, function(a, b)
                    return a.Parent.LayoutOrder < b.Parent.LayoutOrder
                end)
                for _, row in ipairs(rows) do
                    if row.Visible then
                        table.insert(items, { element = row, clip = element })
                    end
                end
            else
                table.insert(items, { element = element })
            end
        end
    end
    return items
end
uiState.tabAnimStyle = "page"
do
    local FADE_TIME = 0.45
    local overlay, overlayTween
    function uiState.fadeTabPage(page)
        uiState.resetTabSlide()
        if page:IsA("ScrollingFrame") then
            page.CanvasPosition = Vector2.new(0, 0)
        end
        if not overlay or not overlay.Parent then
            overlay = Instance.new("Frame")
            overlay.Name = "TabFade"
            overlay.Size = UDim2.fromScale(1, 1)
            overlay.BorderSizePixel = 0
            overlay.Active = false
            overlay.ZIndex = 100
            overlay.Parent = uiState.content
            addCorner(overlay, 10)
        end
        if overlayTween then
            overlayTween:Cancel()
        end
        overlay.BackgroundColor3 = COLORS.panel
        overlay.BackgroundTransparency = 0
        overlay.Visible = true
        overlayTween = TweenService:Create(
            overlay,
            TweenInfo.new(FADE_TIME, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
            { BackgroundTransparency = 1 }
        )
        local thisTween = overlayTween
        thisTween.Completed:Connect(function(state)
            if state == Enum.PlaybackState.Completed and overlayTween == thisTween then
                overlay.Visible = false
            end
        end)
        thisTween:Play()
    end
end
local tabPageTween = nil
Store.tabPageAnimating = nil
Store.tabAnimToken = 0
function uiState.animateTabPage(page, dir)
    uiState.resetTabSlide()
    Store.tabAnimToken += 1
    local token = Store.tabAnimToken
    if tabPageTween then
        tabPageTween:Cancel()
        tabPageTween = nil
    end
    if Store.tabPageAnimating and Store.tabPageAnimating.Parent then
        Store.tabPageAnimating.Position = UDim2.fromOffset(0, 0)
    end
    Store.tabPageAnimating = page
    if page:IsA("ScrollingFrame") then
        page.CanvasPosition = Vector2.new(0, 0)
    end
    uiState.content.ClipsDescendants = true
    -- strona wjezdza z dolu (wolniej i plynniej)
    page.Position = UDim2.fromOffset(0, 18)
    tabPageTween = TweenService:Create(
        page,
        TweenInfo.new(0.40, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        { Position = UDim2.fromOffset(0, 0) }
    )
    tabPageTween:Play()
    -- elementy strony: bounce z dolu (stagger)
    local slide = uiState.tabSlide
    slide.runId += 1
    local runId = slide.runId
    local BOUNCE_Y = 14
    local BOUNCE_TIME = 0.50
    local STAGGER = 0.024
    local MAX_DELAY = 0.20
    local items = uiState.collectSlideItems(page)
    local lastDelay = 0
    for index, item in ipairs(items) do
        local element = item.element
        local delay = math.min((index - 1) * STAGGER, MAX_DELAY)
        lastDelay = math.max(lastDelay, delay)
        local bounceY = BOUNCE_Y
        if element.Name == "GroupHeader" then
            bounceY = 7
        end
        -- Zablokuj wysokosc SlideHoldera na czas bounce, zeby ruch w dol
        -- nie rozpychal AutomaticSize i nie przesuwal kolejnych elementow.
        local holder = element.Parent
        if holder and holder.Name == "SlideHolder" and not slide.frozen[holder] then
            local h = element.Size.Y.Offset
            if h <= 0 then
                h = uiState.unscale(element.AbsoluteSize.Y)
            end
            if h <= 0 then
                h = 30
            end
            holder.AutomaticSize = Enum.AutomaticSize.None
            holder.Size = UDim2.new(holder.Size.X.Scale, holder.Size.X.Offset, 0, h)
            slide.frozen[holder] = true
        end
        slide.moved[element] = true
        element.Position = UDim2.new(0, 0, 0, bounceY)
        -- GroupContent i tak ma ClipsDescendants=true, wiec nie dokladamy
        -- dodatkowych masek przycinania na kazdej grupie (to powodowalo lagi).
        local tween = TweenService:Create(
            element,
            TweenInfo.new(BOUNCE_TIME, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, delay),
            { Position = UDim2.fromOffset(0, 0) }
        )
        table.insert(slide.tweens, tween)
        tween.Completed:Connect(function(state)
            if state == Enum.PlaybackState.Completed then
                slide.moved[element] = nil
            end
        end)
        tween:Play()
    end
    local totalTime = math.max(0.40, lastDelay + BOUNCE_TIME) + 0.08
    task.delay(totalTime, function()
        if token ~= Store.tabAnimToken then
            return
        end
        if page.Parent then
            page.Position = UDim2.fromOffset(0, 0)
        end
        for container in pairs(slide.clipped) do
            if container.Parent then
                container.ClipsDescendants = false
            end
        end
        table.clear(slide.clipped)
        for holder in pairs(slide.frozen) do
            if holder.Parent then
                holder.AutomaticSize = Enum.AutomaticSize.Y
                holder.Size = UDim2.new(holder.Size.X.Scale, holder.Size.X.Offset, 0, 0)
            end
        end
        table.clear(slide.frozen)
        uiState.content.ClipsDescendants = false
        tabPageTween = nil
    end)
end
-- Reczne przeliczenie wysokosci wszystkich paneli (grup) na stronie,
-- w tym zagniezdzonych (np. kolumny w ustawieniach Highlight/Aim).
function uiState.refreshGroups(page)
    local refreshers = uiState.groupRefreshers
    if not refreshers or not page then
        return
    end
    local seen = {}
    for _, inst in ipairs(page:GetDescendants()) do
        if inst.Name == "GroupContent" and inst.Parent then
            local container = inst.Parent
            if not seen[container] then
                seen[container] = true
                local refresh = refreshers[container]
                if refresh then
                    refresh()
                end
            end
        end
    end
end
Store.TAB_ORDER = {
    Home = 1, Combat = 2, Visuals = 3, Events = 4,
    Blacklist = 5, Recorder = 6, Settings = 7, Lobby = 8,
}
local function setTab(name, force)
        local changed = force or name ~= activeTab
    local tabSwitched = name ~= activeTab
    local sameTab = name == activeTab
    local tabDir = 1
    local prevOrder, newOrder = Store.TAB_ORDER[activeTab], Store.TAB_ORDER[name]
    if prevOrder and newOrder and newOrder < prevOrder then
        tabDir = -1
    end
    activeTab = name
    if (changed or sameTab) and uiState.closeGearPanels then
        uiState.closeGearPanels()
    end
        if changed and uiState.closeDropdown then
        uiState.closeDropdown()
    end
    uiState.homePage.Visible = name == "Home"
    mainPage.Visible = name == "Combat"
    uiState.blacklistPage.Visible = name == "Blacklist"
    uiState.recPage.Visible = name == "Recorder"
    uiState.visualsPage.Visible = name == "Visuals"
    uiState.gamePage.Visible = name == "Events"
    if uiState.lobbyPage then
        uiState.lobbyPage.Visible = name == "Lobby"
    end
    settingsPage.Visible = name == "Settings"
    repaintTabs()
            if changed then
        local pages = {
            Home = uiState.homePage,
            Blacklist = uiState.blacklistPage,
            Recorder = uiState.recPage,
            Combat = mainPage,
            Visuals = uiState.visualsPage,
            Events = uiState.gamePage,
            Settings = settingsPage,
            Lobby = uiState.lobbyPage,
        }
        local page = pages[name]
        if page then
            uiState.refreshGroups(page)
            uiState.animateTabPage(page, tabDir)
        end
    end
end
uiState.homeTab.Activated:Connect(function()
    setTab("Home")
end)
uiState.blacklistTab.Activated:Connect(function()
    setTab("Blacklist")
end)
uiState.recTab.Activated:Connect(function()
    setTab("Recorder")
end)
Store.mainTab.Activated:Connect(function()
    setTab("Combat")
end)
uiState.visualsTab.Activated:Connect(function()
    setTab("Visuals")
end)
Store.gameTab.Activated:Connect(function()
    setTab("Events")
end)
Store.settingsTab.Activated:Connect(function()
    setTab("Settings")
end)
if uiState.lobbyTab then
    uiState.lobbyTab.Activated:Connect(function()
        setTab("Lobby")
    end)
end
do
    local dragging = false
    local dragStart, startPos
    local function bindDrag(area)
        area.Active = true
        area.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch
            then
                dragging = true
                dragStart = input.Position
                startPos = frame.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        uiState.panelX = frame.Position.X.Offset
                        uiState.panelY = frame.Position.Y.Offset
                        saveSettings()
                    end
                end)
            end
        end)
    end
    -- Panel mozna przeciagac za naglowek oraz za puste miejsce sidebara
    -- (zakladki i przyciski przechwytuja klikniecia same).
    bindDrag(titleBar)
    bindDrag(sidebarBody)
    UserInputService.InputChanged:Connect(function(input)
        if dragging
            and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch)
        then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end
-- Wspolny budowniczy suwakow: panel glowny i okna ustawien korzystaja z tego samego kodu.
function uiState.buildSliderRow(opts)
    local min, max, step = opts.min, opts.max, opts.step
    local get, set = opts.get, opts.set
    local format = opts.format or tostring
    local onChange = opts.onChange
    local labelWidth = opts.labelWidth or 112
    local trackX = labelWidth + 14
    local row = Instance.new("Frame")
    row.Name = (opts.name or tostring(opts.text):gsub("%s", "")) .. "Row"
    row.LayoutOrder = opts.order or 0
    row.Size = UDim2.new(1, 0, 0, uiState.sz(30))
    row.BackgroundColor3 = COLORS.row
    row.BorderSizePixel = 0
    row.ZIndex = 3
    row.Parent = opts.parent
    addCorner(row, 6)
    addHover(row)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0, labelWidth, 1, 0)
    label.Position = UDim2.fromOffset(10, 0)
    label.BackgroundTransparency = 1
    label.FontFace = FontKit.Medium
    label.TextSize = 12
    label.TextColor3 = COLORS.text
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = opts.text
    label.ZIndex = 4
    label.Parent = row
    local track = Instance.new("Frame")
    track.Name = "Track"
    track.AnchorPoint = Vector2.new(0, 0.5)
    track.Position = UDim2.new(0, trackX, 0.5, 0)
    track.Size = UDim2.new(1, -(trackX + 56), 0, 5)
    track.BackgroundColor3 = COLORS.panel
    track.BorderSizePixel = 0
    track.ZIndex = 4
    track.Parent = row
    addCorner(track, 3)
    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.fromScale(0, 1)
    fill.BackgroundColor3 = COLORS.slider
    fill.BorderSizePixel = 0
    fill.ZIndex = 5
    fill.Parent = track
    addCorner(fill, 3)
    local knob = Instance.new("Frame")
    knob.Name = "Knob"
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.fromScale(0, 0.5)
    knob.Size = UDim2.fromOffset(9, 13)
    knob.BackgroundColor3 = COLORS.text
    knob.BorderSizePixel = 0
    knob.ZIndex = 6
    knob.Parent = track
    addCorner(knob, 3)
    local valueLabel = Instance.new("TextLabel")
    valueLabel.Name = "Value"
    valueLabel.AnchorPoint = Vector2.new(1, 0.5)
    valueLabel.Position = UDim2.new(1, -8, 0.5, 0)
    valueLabel.Size = UDim2.fromOffset(42, 20)
    valueLabel.BackgroundTransparency = 1
    valueLabel.FontFace = FontKit.SemiBold
    valueLabel.TextSize = 12
    valueLabel.TextColor3 = COLORS.text
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.ZIndex = 4
    valueLabel.Parent = row
    onRepaint(function()
        row.BackgroundColor3 = COLORS.row
        label.TextColor3 = COLORS.text
        valueLabel.TextColor3 = COLORS.text
        track.BackgroundColor3 = COLORS.panel
        fill.BackgroundColor3 = COLORS.slider
        knob.BackgroundColor3 = COLORS.text
    end)
    local function show()
        local rel = (get() - min) / (max - min)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        valueLabel.Text = format(get())
    end
    local function apply(value, final)
        value = math.clamp(math.floor(value / step + 0.5) * step, min, max)
        value = math.floor(value * 1000 + 0.5) / 1000
        set(value)
        show()
        if onChange then
            onChange(value, final)
        end
    end
    show()
    local hit = Instance.new("Frame")
    hit.Name = "Hit"
    hit.Position = UDim2.new(0, trackX - 4, 0, 0)
    hit.Size = UDim2.new(1, -(trackX + 54), 1, 0)
    hit.BackgroundTransparency = 1
    hit.BorderSizePixel = 0
    hit.Active = true
    hit.ZIndex = 8
    hit.Parent = row
    local KNOB_IDLE = UDim2.fromOffset(10, 14)
    local KNOB_HELD = UDim2.fromOffset(14, 20)
    local dragging, dragInput, moveConn, endConn = false, nil, nil, nil
    local function fromInput(x)
        local rel = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
        apply(min + math.clamp(rel, 0, 1) * (max - min), false)
    end
    local function stopDrag()
        if not dragging then
            return
        end
        dragging = false
        dragInput = nil
        if moveConn then
            moveConn:Disconnect()
            moveConn = nil
        end
        if endConn then
            endConn:Disconnect()
            endConn = nil
        end
        TweenService:Create(knob, Store.TWEEN_FAST, { Size = KNOB_IDLE }):Play()
        if onChange then
            onChange(get(), true)
        end
        saveSettings()
    end
    hit.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch
        then
            return
        end
        fromInput(input.Position.X)
        if dragging then
            return
        end
        dragging = true
        dragInput = input
        TweenService:Create(knob, Store.TWEEN_FAST, { Size = KNOB_HELD }):Play()
        moveConn = UserInputService.InputChanged:Connect(function(changed)
            if not dragging then
                return
            end
            if dragInput.UserInputType == Enum.UserInputType.MouseButton1
                and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
            then
                stopDrag()
                return
            end
            if changed.UserInputType == Enum.UserInputType.MouseMovement
                or changed == dragInput
            then
                fromInput(changed.Position.X)
            end
        end)
        endConn = UserInputService.InputEnded:Connect(function(ended)
            if ended == dragInput
                or (dragInput.UserInputType == Enum.UserInputType.MouseButton1
                    and ended.UserInputType == Enum.UserInputType.MouseButton1)
            then
                stopDrag()
            end
        end)
    end)
    return { row = row, show = show, apply = apply }
end
-- Jedna wspolna fabryka suwakow (zastepuje dwie rozne lokalne funkcje makeSlider).
-- Argumenty: order, text, min, max, step, get, set, format, onChange, tip, parent, labelWidth
-- Zwraca: row, show. Domyslny parent = panel Highlight settings (kolo zebate przy Enable Highlights).
uiState.sliderSyncers = {}
function uiState.makeSlider(order, text, min, max, step, get, set, format, onChange, tip, parent, labelWidth)
    local slider = uiState.buildSliderRow({
        order = order, text = text, min = min, max = max, step = step,
        get = get, set = set, format = format, onChange = onChange,
        tip = tip, parent = parent or uiState.hlSettings, labelWidth = labelWidth,
    })
    table.insert(uiState.sliderSyncers, slider.show)
    return slider.row, slider.show
end

uiState.toggleDependents = uiState.toggleDependents or {}
-- Opcje podrzedne chowaja sie razem z przelacznikiem nadrzednym.
-- Wpis: GuiObject (widoczny gdy wlaczone) albo { GuiObject, "off" } (widoczny gdy wylaczone).
local function applyToggleDependents(button, on)
    local rows = uiState.toggleDependents[button]
    if not rows then
        return
    end
    for _, entry in ipairs(rows) do
        local row, mode = entry, "on"
        if type(entry) == "table" then
            row, mode = entry[1], entry[2] or "on"
        end
        if row then
            row.Visible = (mode == "off") and not on or on
        end
    end
end
function uiState.bindDependent(button, rows)
    if not button then
        return
    end
    uiState.toggleDependents[button] = rows
    applyToggleDependents(button, button:GetAttribute("ToggleOn") == true)
end
local function createToggle(name, order, initialState, parent, description, compact)
        local trackW, trackH = compact and 28 or 34, compact and 14 or 18
    local knobS, knobPad = compact and 10 or 12, compact and 2 or 3
    local knobOnPos = UDim2.new(1, -(knobS + knobPad), 0.5, 0)
    local knobOffPos = UDim2.new(0, knobPad, 0.5, 0)
    local button = Instance.new("TextButton")
    button.Name = name .. "Toggle"
    button:SetAttribute("UiToggle", true)     button.LayoutOrder = order
    button.Size = UDim2.new(1, 0, 0, uiState.sz(compact and 24 or 30))
    button.BackgroundColor3 = COLORS.row
    button.BorderSizePixel = 0
    button.AutoButtonColor = false
    button.Text = ""
    button.ZIndex = 3
    button.Parent = parent or mainPage
    addCorner(button, 6)
    addDepth(button)
    addHover(button)
    addPressEffect(button)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, compact and -44 or -60, 1, 0)
    label.Position = UDim2.fromOffset(compact and 9 or 12, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.FontFace = FontKit.Medium
    label.TextSize = compact and 11 or 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.ZIndex = 4
    label.Parent = button
        local checkbox = Instance.new("Frame")
    checkbox.Name = "Checkbox"
    checkbox.AnchorPoint = Vector2.new(1, 0.5)
    checkbox.Position = UDim2.new(1, compact and -7 or -9, 0.5, 0)
    checkbox.Size = UDim2.fromOffset(trackW, trackH)
    checkbox.BackgroundColor3 = COLORS.switchOff
    checkbox.BorderSizePixel = 0
    checkbox.ZIndex = 4
    checkbox.Parent = button
    addCorner(checkbox, math.floor(trackH / 2), true)
    local checkboxStroke = Instance.new("UIStroke")
    checkboxStroke.Color = COLORS.border
    checkboxStroke.Thickness = 1
    checkboxStroke.Transparency = 0.5
    checkboxStroke.Parent = checkbox
    local checkMark = Instance.new("Frame")     checkMark.Name = "Knob"
    checkMark.AnchorPoint = Vector2.new(0, 0.5)
    checkMark.Position = knobOffPos
    checkMark.Size = UDim2.fromOffset(knobS, knobS)
    checkMark.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    checkMark.BorderSizePixel = 0
    checkMark.ZIndex = 5
    checkMark.Parent = checkbox
    addCorner(checkMark, math.floor(knobS / 2), true)
    local toggleState = initialState and true or false
                    button.Activated:Connect(function()
        local before = toggleState
        task.defer(function()
            if toggleState ~= before then
                uiState.playUiSound(toggleState and "on" or "off")
            else
                uiState.playUiSound("click")
            end
        end)
    end)
    local function update(state, instant)
        toggleState = state and true or false
        button:SetAttribute("ToggleOn", toggleState)
        applyToggleDependents(button, toggleState)
        local knobPos = state and knobOnPos or knobOffPos
        local trackColor = state and COLORS.toggle or COLORS.switchOff
        if instant then
            checkbox.BackgroundColor3 = trackColor
            checkMark.Position = knobPos
            label.TextColor3 = state and COLORS.text or COLORS.muted
            return
        end
        local slide = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        TweenService:Create(checkbox, Store.TWEEN_FAST, { BackgroundColor3 = trackColor }):Play()
        TweenService:Create(checkMark, slide, { Position = knobPos }):Play()
        label.TextColor3 = state and COLORS.text or COLORS.muted
    end
    onRepaint(function()
        button.BackgroundColor3 = COLORS.row
        checkbox.BackgroundColor3 = toggleState and COLORS.toggle or COLORS.switchOff
        checkboxStroke.Color = COLORS.border
        checkMark.Position = toggleState and knobOnPos or knobOffPos
        label.TextColor3 = toggleState and COLORS.text or COLORS.muted
    end)
    update(initialState, true)
    return button, update
end
-- ====== BACKGROUND CONTROLS (Settings > Background): toggle + jasnosc + widocznosc ======
do
    local content = uiState.bgGroupContent
    if content then
        local function percent(v)
            return string.format("%d%%", math.floor(v * 100 + 0.5))
        end
        local bgToggle, bgToggleUpdate = createToggle(
            "Background image", 0, uiState.bgEnabled ~= false, content,
            "Turns the panel background image on or off completely."
        )
        uiState.bgToggleUpdate = bgToggleUpdate
        bgToggle.Activated:Connect(function()
            uiState.bgEnabled = not (uiState.bgEnabled ~= false)
            bgToggleUpdate(uiState.bgEnabled)
            uiState.applyBackground()
            saveSettings()
        end)
        local brightRow = uiState.makeSlider(2, "BG brightness", 0.1, 1, 0.05,
            function() return uiState.bgDim or 0.8 end,
            function(v) uiState.bgDim = v end,
            percent,
            function()
                uiState.applyBackgroundLook()
            end,
            "Brightness of the background image. 100% = original, lower = darker.",
            content)
        local opacityRow = uiState.makeSlider(3, "BG opacity", 0.1, 1, 0.05,
            function() return 1 - (uiState.bgTransparency or 0.15) end,
            function(v) uiState.bgTransparency = 1 - v end,
            percent,
            function()
                uiState.applyBackgroundLook()
            end,
            "How visible the background image is. 100% = fully opaque.",
            content)
        uiState.bindDependent(bgToggle, { brightRow, opacityRow })
    end
end
function uiState.setToggleLabel(button, text)
    local label = button and button:FindFirstChildOfClass("TextLabel")
    if label then
        label.Text = text
    end
end
uiState.keyBoxes = {}
do
    local KEY_SHORT = {
        LeftShift = "LShift", RightShift = "RShift",
        LeftControl = "LCtrl", RightControl = "RCtrl",
        LeftAlt = "LAlt", RightAlt = "RAlt",
        Backquote = "`", Return = "Enter", Backspace = "Bksp",
        Escape = "Esc", Delete = "Del", Insert = "Ins",
        PageUp = "PgUp", PageDown = "PgDn", CapsLock = "Caps",
        Minus = "-", Equals = "=", LeftBracket = "[", RightBracket = "]",
        BackSlash = "\\", Semicolon = ";", Quote = "'",
        Comma = ",", Period = ".", Slash = "/",
        Zero = "0", One = "1", Two = "2", Three = "3", Four = "4",
        Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9",
    }
        function uiState.keyLabel(bind)
        if not bind then
            return "None"
        end
        local name = bind.Name
        if name == "MouseButton2" then
            return "RMB"
        elseif name == "MouseButton3" then
            return "MMB"
        end
        return KEY_SHORT[name] or name
    end
    function uiState.refreshKeyBoxes()
        local TextService = game:GetService("TextService")
        for field, box in pairs(uiState.keyBoxes) do
            local capturing = uiState.capturing == field
            local armed = uiState.keyBoxArmed == field
            local text = capturing and "..."
                or (armed and "sure?" or uiState.keyLabel(uiState[field]))
            local width = FontKit.measure(
                text, 10, box.FontFace, Vector2.new(200, 20)
            ).X
            box.Text = text
            box.Size = UDim2.fromOffset(math.max(20, width + 11), 18)
            box.TextColor3 = capturing and COLORS.accent
                or (armed and Color3.fromRGB(255, 205, 90) or COLORS.muted)
        end
    end
    function uiState.attachKeyBox(toggleButton, field, title)
        local box = Instance.new("TextButton")
        box.Name = "KeyBox"
        box.AnchorPoint = Vector2.new(1, 0.5)
        box.Position = UDim2.new(1, -49, 0.5, 0)         box.Size = UDim2.fromOffset(20, 18)
        box.BackgroundColor3 = COLORS.panel
        box.BorderSizePixel = 0
        box.AutoButtonColor = false
        box.FontFace = FontKit.SemiBold
        box.TextSize = 13
        box.TextColor3 = COLORS.muted
        box.ZIndex = 5
        box.Parent = toggleButton
        addCorner(box, 5)
        addStroke(box, 0.4)
        addPressEffect(box)
        onRepaint(function()
            box.BackgroundColor3 = COLORS.panel
        end)
                        box.Activated:Connect(function()
            if uiState.capturing == field then
                return
            end
            if uiState.keyBoxArmed ~= field then
                uiState.keyBoxArmed = field
                local armedAt = os.clock()
                uiState.keyBoxArmedAt = armedAt
                uiState.refreshKeyBoxes()
                task.delay(2, function()
                    if uiState.keyBoxArmed == field and uiState.keyBoxArmedAt == armedAt then
                        uiState.keyBoxArmed = nil
                        uiState.refreshKeyBoxes()
                    end
                end)
                return
            end
            uiState.keyBoxArmed = nil
            uiState.capturing = field
            uiState.refreshKeyBoxes()
            if uiState.notify then                 uiState.notify("Press a key to rebind (" .. title .. ")"
                    .. (uiState.clearableKeys[field] and " - Backspace / Del = none" or ""))
            end
        end)
                box.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton2
                and uiState.clearableKeys[field]
                and uiState.capturing ~= field
                and uiState[field] ~= nil
            then
                uiState[field] = nil
                uiState.keyBoxArmed = nil
                saveSettings()
                uiState.refreshKeyBoxes()
                if uiState.notify then
                    uiState.notify("Key cleared (" .. title .. ")")
                end
            end
        end)
                uiState.keyBoxes[field] = box
        uiState.refreshKeyBoxes()
        return box
    end
end
local hotkeyButton, updateHotkey =
    createToggle("Aim lock", 5, _S.hotkeyEnabled, uiState.combatGroups.pvp,
        "Toggles the FOV circle with the key in the box. A picked target is always aimed, even outside the circle.")
uiState.attachKeyBox(hotkeyButton, "aimKey", "Aim lock")
Store.clickButton, Store.updateClick = nil, nil
do
    local aimLabel = hotkeyButton:FindFirstChildOfClass("TextLabel")
    if aimLabel then
        aimLabel.Size = UDim2.new(1, -60, 0, 30)
    end
    hotkeyButton.Size = UDim2.new(1, 0, 0, 62)
    local aimSwitch = hotkeyButton:FindFirstChild("Checkbox")
    if aimSwitch then
        aimSwitch.Position = UDim2.new(1, -9, 0, 15)
    end
    local aimKeyBox = hotkeyButton:FindFirstChild("KeyBox")
    if aimKeyBox then
        aimKeyBox.Position = UDim2.new(1, -49, 0, 15)
    end
    local chipRow = Instance.new("Frame")
    chipRow.Name = "AimChips"
    chipRow.Position = UDim2.fromOffset(12, 33)
    chipRow.Size = UDim2.new(1, -52, 0, 24)
    chipRow.BackgroundTransparency = 1
    chipRow.ZIndex = 4
    chipRow.Parent = hotkeyButton
    local chipLayout = Instance.new("UIListLayout")
    chipLayout.FillDirection = Enum.FillDirection.Horizontal
    chipLayout.SortOrder = Enum.SortOrder.LayoutOrder
    chipLayout.Padding = UDim.new(0, 4)
    chipLayout.Parent = chipRow
    uiState.aimChipRow = chipRow
            local function makeAimChip(name, order, initial, description)
        local button = Instance.new("TextButton")
        button.Name = name .. "Toggle"
        button:SetAttribute("UiToggle", true)
        button.LayoutOrder = order
        button.Size = UDim2.new(0, 0, 1, 0)
        button.AutomaticSize = Enum.AutomaticSize.X
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.FontFace = FontKit.Medium
        button.TextSize = 13
        button.Text = name
        button.ZIndex = 4
        button.Parent = chipRow
        addCorner(button, 6)
        addPressEffect(button)
        local chipPad = Instance.new("UIPadding")
        chipPad.PaddingLeft = UDim.new(0, 10)
        chipPad.PaddingRight = UDim.new(0, 10)
        chipPad.Parent = button
        local chip = { state = initial and true or false }
        local function paint(instant)
            local props = {
                BackgroundColor3 = chip.state and COLORS.toggle or COLORS.panel,
                BackgroundTransparency = chip.state and 0.7 or 0,
                TextColor3 = chip.state and COLORS.text or COLORS.muted,
            }
            if instant then
                for key, value in pairs(props) do
                    button[key] = value
                end
            else
                TweenService:Create(button, Store.TWEEN_FAST, props):Play()
            end
        end
                button.Activated:Connect(function()
            local before = chip.state
            task.defer(function()
                if chip.state ~= before then
                    uiState.playUiSound(chip.state and "on" or "off")
                else
                    uiState.playUiSound("click")
                end
            end)
        end)
        button.MouseEnter:Connect(function()
            if not chip.state then
                TweenService:Create(button, Store.TWEEN_FAST, { BackgroundColor3 = COLORS.rowHover }):Play()
            end
        end)
        button.MouseLeave:Connect(function()
            paint()
        end)
        if description then
                    end
        onRepaint(function()
            paint(true)
        end)
        paint(true)
        local function update(state, instant)
            chip.state = state and true or false
            paint(instant)
        end
        return button, update
    end
    uiState.aimBehindWall = false
    Store.clickButton, Store.updateClick = makeAimChip("Auto Shoot", 1, _S.autoClickEnabled,
        "Clicks every frame while Aim lock has a visible (green) target: Pistol (hand/backpack) or Knife (hand only).")
    uiState.aimBehindWallButton, uiState.aimBehindWallUpdate = makeAimChip(
        "Wall-Check", 2, false,
        "Keeps lock-on aimed at a target behind a wall (red circle). Auto Shoot still won't fire through walls."
    )
end
uiState.gearPanels = {}
function uiState.closeGearPanels(except)
    for _, panel in ipairs(uiState.gearPanels) do
        if panel ~= except then
            panel.close()
        end
    end
end
-- Zebatka przy przelaczniku + strona ustawien wewnatrz UI Atropine (jak zwykla zakladka).
-- Strona jest przezroczysta (widac tlo UI) i zaslania caly content: bez sidebara, gornego paska i paska statystyk.
-- Zwraca ScrollingFrame strony ustawien, do ktorego nalezy parentowac wiersze (LayoutOrder).
function uiState.makeGearPanel(button, name, titleText, belowGroup, gearPos)
    local GEAR_TWEEN = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    local page = Instance.new("ScrollingFrame")
    page.Name = name .. "SettingsPage"
    page.Position = UDim2.fromOffset(0, 0)
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.Visible = false
    page.ZIndex = 3
    page.ScrollingDirection = Enum.ScrollingDirection.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = COLORS.accent
    page.ScrollBarImageTransparency = 0.3
    page.Parent = uiState.content
    onRepaint(function()
        page.ScrollBarImageColor3 = COLORS.accent
    end)
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 7)
    layout.Parent = page
    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 16)
    padding.PaddingLeft = UDim.new(0, 12)
    padding.PaddingRight = UDim.new(0, 12)
    padding.PaddingBottom = UDim.new(0, 12)
    padding.Parent = page

    -- Naglowek strony: tytul + przycisk Back (pierwszy wiersz listy)
    local header = Instance.new("Frame")
    header.Name = "Header"
    header.LayoutOrder = -100
    header.Size = UDim2.new(1, 0, 0, uiState.sz(34))
    header.BackgroundTransparency = 1
    header.ZIndex = 3
    header.Parent = page
    local titleAccent = Instance.new("Frame")
    titleAccent.Name = "TitleAccent"
    titleAccent.AnchorPoint = Vector2.new(0, 0.5)
    titleAccent.Position = UDim2.new(0, 6, 0.5, 0)
    titleAccent.Size = UDim2.fromOffset(3, 18)
    titleAccent.BorderSizePixel = 0
    titleAccent.ZIndex = 4
    titleAccent.Parent = header
    addCorner(titleAccent, 2)
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Position = UDim2.fromOffset(16, 0)
    title.Size = UDim2.new(1, -116, 1, 0)
    title.BackgroundTransparency = 1
    title.FontFace = FontKit.Bold
    title.TextSize = 18
    title.TextColor3 = COLORS.text
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = titleText
    title.ZIndex = 4
    title.Parent = header
    local backButton = Instance.new("TextButton")
    backButton.Name = "Back"
    backButton.AnchorPoint = Vector2.new(1, 0.5)
    backButton.Position = UDim2.new(1, -10, 0.5, 0)
    backButton.Size = UDim2.fromOffset(80, uiState.sz(30))
    backButton.BackgroundColor3 = COLORS.row
    backButton.BorderSizePixel = 0
    backButton.AutoButtonColor = false
    backButton.FontFace = FontKit.Medium
    backButton.TextSize = 13
    backButton.Text = "Back"
    backButton.TextColor3 = COLORS.text
    backButton.ZIndex = 4
    backButton.Parent = header
    addCorner(backButton, 6)
    addHover(backButton)
    addPressEffect(backButton)
    onRepaint(function()
        titleAccent.BackgroundColor3 = COLORS.section
        title.TextColor3 = COLORS.text
        backButton.BackgroundColor3 = COLORS.row
        backButton.TextColor3 = COLORS.text
    end)

    -- przycisk zebatki (na lewo od przelacznika)
    local gearAsset = uiState.gearAsset
    local gear = Instance.new("TextButton")
    gear.Name = name .. "SettingsButton"
    gear.AnchorPoint = Vector2.new(1, 0.5)
    gear.Position = gearPos or UDim2.new(1, -52, 0.5, 0)
    gear.Size = UDim2.fromOffset(24, 24)
    gear.BackgroundColor3 = COLORS.panel
    gear.BorderSizePixel = 0
    gear.AutoButtonColor = false
    gear.Text = ""
    gear.ZIndex = 5
    gear.Parent = button
    addCorner(gear, 6)
    addPressEffect(gear)
    onRepaint(function()
        gear.BackgroundColor3 = COLORS.panel
    end)
    local icon
    local fallback = {}
    if gearAsset then
        icon = Instance.new("ImageLabel")
        icon.BackgroundTransparency = 1
        icon.Image = gearAsset
        icon.ScaleType = Enum.ScaleType.Fit
    else
        icon = Instance.new("Frame")
        icon.BackgroundTransparency = 1
        local ring = Instance.new("Frame")
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.Position = UDim2.fromScale(0.5, 0.5)
        ring.Size = UDim2.fromOffset(12, 12)
        ring.BackgroundTransparency = 1
        ring.BorderSizePixel = 0
        ring.ZIndex = 5
        ring.Parent = icon
        addCorner(ring, 6, true)
        local ringStroke = Instance.new("UIStroke")
        ringStroke.Thickness = 3
        ringStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        ringStroke.Parent = ring
        table.insert(fallback, ringStroke)
        for i = 0, 3 do
            local tooth = Instance.new("Frame")
            tooth.AnchorPoint = Vector2.new(0.5, 0.5)
            tooth.Position = UDim2.fromScale(0.5, 0.5)
            tooth.Size = UDim2.fromOffset(18, 3)
            tooth.Rotation = i * 45
            tooth.BorderSizePixel = 0
            tooth.ZIndex = 5
            tooth.Parent = icon
            table.insert(fallback, tooth)
        end
    end
    icon.AnchorPoint = Vector2.new(0.5, 0.5)
    icon.Position = UDim2.fromScale(0.5, 0.5)
    icon.Size = UDim2.fromOffset(18, 18)
    icon.ZIndex = 5
    icon.Active = false
    icon.Parent = gear
    local isOpen = false
    local function paint(hover)
        local color = isOpen and COLORS.accent or (hover and COLORS.text or COLORS.muted)
        if gearAsset then
            TweenService:Create(icon, Store.TWEEN_FAST, { ImageColor3 = color }):Play()
        else
            for _, part in ipairs(fallback) do
                if part:IsA("UIStroke") then
                    part.Color = color
                else
                    part.BackgroundColor3 = color
                end
            end
        end
    end
    gear.MouseEnter:Connect(function()
        paint(true)
    end)
    gear.MouseLeave:Connect(function()
        paint(false)
    end)
    onRepaint(function()
        local color = isOpen and COLORS.accent or COLORS.muted
        if gearAsset then
            icon.ImageColor3 = color
        else
            for _, part in ipairs(fallback) do
                if part:IsA("UIStroke") then
                    part.Color = color
                else
                    part.BackgroundColor3 = color
                end
            end
        end
    end)
    paint(false)

    -- Strona zakladki, ktora byla widoczna przed otwarciem ustawien (chowana na czas ustawien).
    local hiddenPages = {}
    local function hideCurrentPage()
        table.clear(hiddenPages)
        for _, child in ipairs(uiState.content:GetChildren()) do
            if child ~= page and child:IsA("GuiObject") and child.Visible
                and child.Name ~= "TabFade"
                and not child.Name:match("SettingsPage$")
            then
                child.Visible = false
                table.insert(hiddenPages, child)
            end
        end
    end
    local function restorePage()
        for _, child in ipairs(hiddenPages) do
            if child.Parent then
                child.Visible = true
            end
        end
        table.clear(hiddenPages)
    end

    local panel = {}
    local function setOpen(state, hovered)
        if state == isOpen then
            return
        end
        isOpen = state
        if state then
            uiState.closeGearPanels(panel)
            hideCurrentPage()
            page.Visible = true
            page.CanvasPosition = Vector2.new(0, 0)
            if uiState.refreshGroups then
                uiState.refreshGroups(page)
            end
        else
            page.Visible = false
            restorePage()
        end
        paint(hovered)
        TweenService:Create(icon, GEAR_TWEEN, { Rotation = state and 90 or 0 }):Play()
    end
    panel.close = function()
        setOpen(false, false)
    end
    table.insert(uiState.gearPanels, panel)
    gear.Activated:Connect(function()
        setOpen(not isOpen, true)
    end)
    backButton.Activated:Connect(function()
        setOpen(false, false)
    end)
    frame:GetPropertyChangedSignal("Visible"):Connect(function()
        if not frame.Visible then
            panel.close()
        end
    end)
    if belowGroup then
        belowGroup:GetPropertyChangedSignal("Visible"):Connect(function()
            if not belowGroup.Visible then
                panel.close()
            end
        end)
    end
    return page
end
do
    local players = uiState.visualsGroups.players
                local masterButton, masterUpdate = createToggle(
        "Enable Highlights", 1, true, players,
        "Master switch for player highlights. Off = no highlights at all (Danger / All are remembered)."
    )
    masterButton.Size = UDim2.new(1, 0, 0, 62)
    local masterLabel = masterButton:FindFirstChildOfClass("TextLabel")
    if masterLabel then
        masterLabel.Size = UDim2.new(1, -60, 0, 30)     end
    local masterSwitch = masterButton:FindFirstChild("Checkbox")
    if masterSwitch then
        masterSwitch.Position = UDim2.new(1, -9, 0, 15)     end
    uiState.hlMasterButton = masterButton
    uiState.hlMasterUpdate = masterUpdate
    uiState.hlMasterOn = true
            uiState.attachKeyBox(masterButton, "hlKey", "Enable Highlights").Position =
        UDim2.new(1, -49, 0, 15)
    local rowFrame = masterButton
    local row = Instance.new("Frame")     row.Name = "Chips"
    row.Position = UDim2.fromOffset(12, 33)
    row.Size = UDim2.new(1, -52, 0, 24)
    row.BackgroundTransparency = 1
    row.ZIndex = 4
    row.Parent = masterButton
    local rowLayout = Instance.new("UIListLayout")
    rowLayout.FillDirection = Enum.FillDirection.Horizontal
    rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
    rowLayout.Padding = UDim.new(0, 4)
    rowLayout.Parent = row
    uiState.hlRow = row
        local pills = {}
    local function paintPill(pill, instant)
        local on = pill.state
        local locked = uiState.hlMasterOn == false
        local props = {
            BackgroundColor3 = on and COLORS.toggle or COLORS.panel,
            BackgroundTransparency = on and 0.7 or 0,
            TextColor3 = on and COLORS.text or COLORS.muted,
            TextTransparency = locked and 0.55 or 0,
        }
        if instant then
            for key, value in pairs(props) do
                pill.button[key] = value
            end
        else
            TweenService:Create(pill.button, Store.TWEEN_FAST, props):Play()
        end
    end
    function uiState.makeHlPill(name, order, initial, description)
        local button = Instance.new("TextButton")
        button.Name = name .. "Toggle"
        button:SetAttribute("UiToggle", true)
        button.LayoutOrder = order
                button.Size = UDim2.new(0, 0, 1, 0)
        button.AutomaticSize = Enum.AutomaticSize.X
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.FontFace = FontKit.Medium
        button.TextSize = 13
        button.Text = name
        button.ZIndex = 4
        button.Parent = row
        addCorner(button, 6)
        addPressEffect(button)
        local chipPad = Instance.new("UIPadding")
        chipPad.PaddingLeft = UDim.new(0, 10)
        chipPad.PaddingRight = UDim.new(0, 10)
        chipPad.Parent = button
        local pill = { button = button, state = initial and true or false }
        table.insert(pills, pill)
                button.Activated:Connect(function()
            local before = pill.state
            task.defer(function()
                if pill.state ~= before then
                    uiState.playUiSound(pill.state and "on" or "off")
                else
                    uiState.playUiSound("click")
                end
            end)
        end)
        button.MouseEnter:Connect(function()
            if not pill.state and uiState.hlMasterOn ~= false then
                TweenService:Create(button, Store.TWEEN_FAST, { BackgroundColor3 = COLORS.rowHover }):Play()
            end
        end)
        button.MouseLeave:Connect(function()
            paintPill(pill)
        end)
        if description then
                    end
        onRepaint(function()
            paintPill(pill, true)
        end)
        paintPill(pill, true)
        local function update(state, instant)
            pill.state = state and true or false
            paintPill(pill, instant)
        end
        return button, update
    end
        function uiState.hlRepaintPills()
        for _, pill in ipairs(pills) do
            paintPill(pill)
        end
    end
    ;(function()
        local GEAR_PNG = table.concat({
            "\137\080\078\071\013\010\026\010\000\000\000\013\073\072\068\082\000\000\000\096\000\000\000\096\008\006\000\000\000\226\152\119\056\000\000\011\167\073\068\065",
            "\084\120\218\237\157\109\140\029\085\025\199\127\051\247\238\214\118\165\196\170\088\090\090\169\049\018\133\015\022\138\109\073\045\066\096\139\006\075\108\240",
            "\083\053\166\253\096\072\036\096\108\210\164\026\063\144\024\234\007\010\068\251\197\096\036\209\208\196\023\140\212\016\074\005\161\034\021\104\161\070\043\072",
            "\090\131\116\075\105\181\248\214\055\182\123\239\125\252\048\207\147\061\123\058\119\247\206\204\153\219\217\219\123\146\201\157\221\123\231\188\252\159\115\158",
            "\247\115\038\018\017\250\229\252\149\184\015\065\159\000\125\002\244\203\249\043\245\105\050\073\098\160\005\116\042\176\034\231\153\086\149\007\023\085\092\008",
            "\071\025\064\047\179\142\011\114\005\024\112\243\129\027\128\023\129\227\083\000\106\223\125\000\088\010\060\003\188\085\101\034\084\149\000\177\002\182\016\248",
            "\061\176\000\024\005\078\119\248\252\044\096\006\048\002\172\208\207\184\138\236\168\202\004\104\000\195\014\248\051\244\234\180\188\171\207\014\003\063\004\106",
            "\085\036\064\085\181\160\150\178\141\157\192\155\192\160\035\132\059\185\090\192\123\128\067\090\071\084\085\097\092\101\033\108\044\227\019\192\203\206\236\143",
            "\166\120\206\006\244\047\096\009\240\247\170\178\159\110\172\128\072\217\092\092\224\249\166\206\230\040\227\115\003\192\127\011\008\224\088\251\030\077\087\002",
            "\216\192\027\014\075\201\243\252\229\030\091\234\180\204\086\013\074\114\182\221\210\190\075\153\068\136\075\006\127\054\176\022\184\034\199\064\236\183\243\029",
            "\002\100\001\015\096\094\135\108\043\173\239\087\104\223\103\151\073\132\122\073\224\199\170\117\236\002\062\169\172\224\038\229\229\089\249\241\130\156\066\060",
            "\006\046\203\072\000\083\127\151\000\079\001\023\003\127\084\155\162\153\209\026\063\047\043\032\082\224\155\192\022\005\255\180\014\100\216\249\062\075\089\088",
            "\160\063\089\137\087\211\062\014\107\159\079\235\024\182\232\152\106\161\087\066\092\002\248\013\237\240\157\122\063\195\147\005\157\046\103\091\037\151\229\096",
            "\035\121\136\023\057\042\172\241\254\025\122\127\167\142\169\017\156\008\034\018\226\138\068\164\174\247\091\036\041\099\050\094\154\034\210\016\145\123\156\103",
            "\106\147\212\087\211\250\034\017\217\239\212\209\105\105\232\231\014\173\099\080\068\226\041\218\179\251\123\244\121\183\061\027\203\022\253\141\245\173\048\118",
            "\221\000\223\074\075\063\183\139\200\028\103\032\062\016\053\239\239\099\222\243\157\020\003\239\085\175\254\056\133\240\214\135\057\218\183\118\109\149\066\132",
            "\110\129\239\015\226\128\136\092\235\012\164\230\013\102\145\136\124\093\068\158\081\048\179\128\239\018\124\076\068\158\019\145\111\138\200\149\109\086\025\218",
            "\151\003\025\250\031\140\008\221\004\223\031\196\105\017\089\239\213\121\179\136\252\076\068\078\074\248\114\086\068\030\023\145\047\120\109\174\215\190\100\237",
            "\127\016\034\020\001\159\028\224\075\010\063\191\079\068\134\069\228\169\148\129\054\002\000\223\072\233\219\139\034\178\070\219\150\028\050\198\039\002\121\137",
            "\144\199\023\100\218\194\044\096\051\112\151\106\007\089\109\010\115\156\197\158\230\099\255\011\109\248\136\099\077\199\041\142\191\172\237\217\152\191\007\108",
            "\082\149\053\179\219\035\043\001\172\147\239\087\047\227\226\156\224\167\169\155\146\195\070\040\210\166\056\186\127\222\098\099\223\167\182\195\059\158\067\048",
            "\184\029\080\211\202\087\043\248\167\002\204\212\216\177\156\187\233\132\172\005\104\051\082\012\022\043\038\153\039\081\156\099\230\068\192\011\192\009\096\200",
            "\033\202\133\086\012\236\033\197\226\133\060\113\135\034\050\224\106\096\149\222\111\086\083\189\012\222\093\069\224\091\010\254\038\029\239\147\192\043\121\100",
            "\064\061\103\007\034\109\240\021\199\245\187\041\128\060\152\014\165\169\099\220\012\124\055\101\098\082\246\010\240\249\040\192\152\206\130\097\199\105\213\171",
            "\224\215\084\001\089\165\065\031\028\079\041\221\036\128\239\194\157\003\236\001\022\057\238\224\094\042\054\166\055\128\107\073\066\158\133\099\205\113\192\142",
            "\189\003\220\014\156\117\116\252\094\226\251\162\099\187\093\199\026\036\206\028\007\092\154\117\149\009\119\244\160\102\100\066\247\014\029\099\093\199\092\169",
            "\120\128\009\224\135\129\007\025\015\168\151\061\043\203\094\109\198\247\031\212\177\213\117\172\149\011\200\224\184\017\126\065\057\113\212\022\019\131\252\238",
            "\101\223\149\069\244\221\101\168\216\161\243\130\140\047\062\011\092\031\080\035\074\179\049\198\128\147\122\111\169\136\105\051\055\148\140\059\008\092\169\237",
            "\018\106\213\133\036\128\197\130\063\067\146\020\027\066\019\114\141\030\128\189\192\227\058\027\015\002\255\113\236\144\203\129\101\192\231\128\079\123\150\123",
            "\020\136\013\125\005\248\113\080\054\020\040\036\233\134\245\030\205\225\158\150\073\034\104\034\034\187\052\086\208\105\095\150\139\200\099\057\093\205\237\092",
            "\218\045\017\217\227\068\214\130\224\054\213\010\112\055\071\180\058\096\061\011\129\191\146\100\178\081\096\230\217\234\105\000\027\129\007\156\250\106\041\194",
            "\215\149\005\077\231\255\095\006\190\079\146\225\080\116\069\218\243\075\129\151\156\021\095\008\187\120\010\159\079\154\208\051\011\184\238\092\003\250\221\026",
            "\096\166\118\044\042\192\118\204\203\120\139\130\031\059\192\055\152\152\163\099\108\170\201\120\054\131\121\058\127\002\172\004\222\014\160\183\219\179\107\029",
            "\055\142\123\213\028\057\149\134\093\038\002\152\095\099\030\240\037\253\076\027\172\093\163\250\221\109\005\181\031\183\254\213\192\211\074\220\086\070\237\166",
            "\169\215\000\240\039\224\102\071\094\228\037\130\097\117\139\126\142\122\024\248\147\194\199\046\234\084\008\187\155\035\158\035\073\110\026\081\193\246\111\224",
            "\131\192\092\173\120\062\240\097\253\092\064\146\081\086\015\032\236\190\161\051\127\192\209\058\242\022\171\099\013\240\104\000\237\072\084\025\056\076\146\058",
            "\255\150\126\030\001\142\002\255\004\222\151\130\221\161\084\215\069\138\096\176\064\251\058\021\064\103\244\243\152\094\099\082\078\177\248\239\243\161\115\111",
            "\156\049\253\212\107\043\116\025\115\112\114\177\091\215\038\013\167\237\010\104\145\164\228\189\236\176\163\056\133\085\136\199\182\106\001\132\220\013\106\071",
            "\212\008\103\084\217\170\254\040\176\223\241\098\070\005\086\042\158\018\224\219\041\045\007\187\107\072\114\076\207\145\067\147\009\225\083\158\080\113\053\143",
            "\040\069\016\135\000\127\031\073\066\111\028\216\162\181\250\015\000\059\002\120\049\107\222\248\107\109\048\050\194\156\202\163\005\197\041\130\057\132\081\051",
            "\153\134\241\171\148\213\022\204\234\215\235\151\033\045\217\014\049\138\187\229\011\042\234\147\218\093\034\056\198\050\095\210\207\122\021\060\182\085\032\128",
            "\056\070\215\193\018\009\096\117\142\000\255\160\098\051\111\050\119\111\183\202\009\146\141\028\148\220\238\073\085\167\169\234\010\176\078\029\119\000\233\214",
            "\074\184\224\210\091\170\180\002\222\011\092\084\080\061\236\164\204\084\239\105\217\237\076\027\025\096\042\225\032\240\145\018\129\113\055\253\125\104\058\172",
            "\128\110\206\014\083\067\151\150\168\234\154\077\115\141\099\228\085\122\005\140\121\044\168\076\150\100\064\172\118\172\236\178\100\204\109\037\011\224\052\156",
            "\050\185\163\013\140\185\036\126\125\223\178\019\206\245\134\054\041\110\089\182\128\229\036\041\143\161\051\165\205\021\049\143\156\073\180\041\128\054\061\028",
            "\154\076\116\219\187\222\227\161\044\004\176\255\173\036\137\181\142\234\255\206\144\228\197\180\115\067\132\008\063\198\192\119\008\031\208\055\031\204\183\021",
            "\140\086\193\250\227\054\238\008\179\103\206\232\189\097\183\184\029\222\089\220\209\171\072\142\128\153\075\178\117\212\119\069\095\066\146\021\087\100\096\230",
            "\042\094\011\108\035\140\059\218\226\183\043\073\098\213\033\054\128\140\144\184\158\015\051\238\142\062\172\215\081\085\040\118\208\129\059\186\093\072\210\013",
            "\200\220\008\252\150\196\223\061\089\025\080\130\125\138\137\129\244\060\252\243\052\112\029\240\231\130\068\048\240\047\085\023\196\252\002\190\038\115\232\189",
            "\009\092\197\120\070\070\187\226\099\151\158\188\219\225\062\048\011\068\199\206\238\194\186\179\195\113\064\127\243\173\000\001\121\011\160\031\017\145\171\028",
            "\063\122\150\064\120\236\248\222\231\137\200\095\002\004\231\199\052\048\255\144\183\187\211\199\034\078\233\107\219\184\070\220\001\079\174\051\049\184\156\038",
            "\128\205\117\252\115\157\173\069\082\019\173\173\075\129\223\001\095\100\060\182\090\115\250\227\039\102\185\124\217\226\177\055\002\207\147\156\057\212\044\040",
            "\167\172\205\109\029\040\035\045\015\187\246\088\004\076\075\049\170\063\169\051\165\104\212\201\157\173\143\164\236\243\157\236\090\036\034\091\157\212\150\016",
            "\125\105\233\074\138\117\070\071\221\072\075\201\170\074\090\048\253\049\194\100\166\185\059\041\207\002\079\104\221\123\084\168\157\208\223\013\041\207\093\002",
            "\220\010\124\094\093\027\066\152\248\130\141\229\046\146\052\151\096\137\089\101\164\038\066\018\180\094\076\216\212\068\191\158\099\076\204\140\187\196\251\077",
            "\232\212\196\183\129\143\049\030\221\146\042\018\192\210\182\063\075\146\066\024\114\183\140\107\033\215\038\033\020\132\221\171\102\089\223\095\005\030\034\112",
            "\118\116\025\251\185\132\100\171\082\025\238\138\154\055\251\196\179\222\107\037\181\139\010\242\240\149\007\092\001\054\051\214\001\063\162\183\246\138\217\088",
            "\214\019\120\143\064\040\002\152\000\190\026\248\003\019\211\244\122\161\184\025\123\203\073\118\201\004\073\155\233\111\210\203\046\140\043\179\073\047\086\055",
            "\129\025\093\219\020\252\038\189\249\094\002\203\085\090\164\099\053\143\234\064\145\241\022\057\080\181\165\086\239\024\112\175\010\222\006\189\187\071\216\088",
            "\173\157\105\125\175\051\254\220\222\213\254\081\005\249\229\065\144\163\010\178\018\192\248\253\199\073\014\167\184\200\233\084\175\003\159\070\008\027\243\009",
            "\146\237\081\175\101\149\011\089\089\144\017\096\153\130\127\138\138\196\086\207\067\177\221\056\167\020\139\101\121\220\030\089\009\096\096\111\039\073\164\029",
            "\010\096\146\155\055\181\155\167\155\187\033\197\162\171\096\072\177\216\078\142\189\209\113\142\006\033\073\218\090\065\114\092\087\094\163\196\229\165\053\071",
            "\203\104\117\001\120\223\117\157\103\018\185\071\150\173\080\076\050\251\136\226\156\192\069\036\081\171\187\129\251\115\016\193\061\187\237\062\146\205\116\175",
            "\058\132\112\079\218\013\001\122\195\209\227\107\036\081\173\175\105\219\113\014\125\222\192\191\095\049\200\117\094\092\130\102\117\142\173\028\212\191\119\075",
            "\121\101\159\136\220\045\034\179\167\251\177\149\101\028\220\234\214\123\157\136\060\160\039\223\054\010\028\220\218\018\145\191\137\200\015\068\228\038\047\084",
            "\088\159\238\007\183\134\062\186\056\074\057\065\055\022\145\215\114\196\115\173\173\227\078\091\180\001\109\090\031\093\092\230\225\221\131\122\255\155\028\097",
            "\069\255\236\232\250\020\128\077\235\195\187\167\034\130\177\144\141\025\059\111\191\123\056\071\166\133\017\235\105\173\035\206\216\255\141\078\092\187\052\240",
            "\167\202\138\200\163\029\217\193\077\027\128\173\122\063\202\196\151\249\100\209\022\132\036\246\075\078\117\249\112\006\227\072\028\205\204\094\222\051\170\247",
            "\091\117\076\022\241\011\022\068\041\227\188\032\011\094\108\032\217\154\057\139\100\163\199\078\231\251\044\101\164\064\127\178\018\207\192\221\169\125\158\165",
            "\099\216\224\248\255\131\199\112\203\012\094\092\079\146\161\176\023\120\061\163\190\045\030\001\226\046\016\192\236\147\189\036\169\242\075\128\095\051\158\019",
            "\027\060\163\186\172\051\062\109\057\255\015\120\196\243\162\102\101\035\071\061\063\084\039\126\039\251\205\145\028\214\169\181\241\186\094\080\226\203\064\203",
            "\012\156\136\199\251\037\231\243\135\148\144\089\158\179\152\196\027\057\193\019\079\022\148\182\085\171\236\083\110\133\252\193\107\099\087\023\115\238\102\145",
            "\078\218\117\083\036\243\120\107\187\242\050\232\170\134\014\221\020\249\093\036\199\229\011\231\030\007\144\118\217\111\006\148\127\047\164\188\221\247\061\079",
            "\128\097\005\240\093\167\175\209\020\151\061\127\150\100\255\194\112\159\000\249\150\191\189\206\118\132\241\035\208\178\020\123\161\115\255\117\182\005\100\128",
            "\251\074\243\253\036\091\127\058\121\165\249\076\146\077\020\149\127\165\121\149\009\016\074\253\171\044\248\221\208\130\066\104\081\238\233\131\089\217\107\087",
            "\052\153\094\094\001\061\095\226\062\004\125\002\244\009\208\047\231\175\252\031\019\147\079\200\091\148\020\128\000\000\000\000\073\069\078\068\174\066\096\130"
    })
    local gearAsset = nil
    if type(writefile) == "function" and type(getcustomasset) == "function" then
        if pcall(writefile, "duels_icon_gear.png", GEAR_PNG) then
            local ok, asset = pcall(getcustomasset, "duels_icon_gear.png")
            if ok and asset then
                gearAsset = asset
            end
        end
    end
    uiState.gearAsset = gearAsset
        local page = uiState.makeGearPanel(rowFrame, "Highlight", "Highlight settings", players, UDim2.new(1, -9, 0, 45))
        local function makeColumn(name, order)
            local col = Instance.new("Frame")
            col.Name = name
            col.LayoutOrder = order
            col.Size = UDim2.new(1, 0, 0, 0)
            col.AutomaticSize = Enum.AutomaticSize.Y
            col.BackgroundTransparency = 1
            col.BorderSizePixel = 0
            col.ZIndex = 3
            col.Parent = page
            local colLayout = Instance.new("UIListLayout")
            colLayout.SortOrder = Enum.SortOrder.LayoutOrder
            colLayout.Padding = UDim.new(0, 7)
            colLayout.Parent = col
            uiState.fitListHeight(col, colLayout)
            return col
        end
        local leftCol = makeColumn("LeftColumn", 1)
        local rightCol = makeColumn("RightColumn", 2)
        local titles = {}
        local function makeTitle(parent, text)
            local title = Instance.new("TextLabel")
            title.Name = "Title"
            title.LayoutOrder = 0
            title.Size = UDim2.new(1, 0, 0, 24)
            title.BackgroundTransparency = 1
            title.FontFace = FontKit.Bold
            title.TextSize = 15
            title.TextColor3 = COLORS.text
            title.TextXAlignment = Enum.TextXAlignment.Left
            title.Text = text
            title.ZIndex = 4
            title.Parent = parent
            local titlePad = Instance.new("UIPadding")
            titlePad.PaddingLeft = UDim.new(0, 4)
            titlePad.Parent = title
            table.insert(titles, title)
        end
        makeTitle(leftCol, "Highlight settings")
        makeTitle(rightCol, "Colors & style")
        onRepaint(function()
            for _, t in ipairs(titles) do
                t.TextColor3 = COLORS.text
            end
        end)
        uiState.hlSettings = leftCol
        uiState.hlSettingsRight = rightCol
    end)()
    -- Highlight Colors przeniesione z panelu Settings do prawej kolumny panelu highlight
    if groups.colors and groups.colors.Parent then
        groups.colors.Parent.Parent = uiState.hlSettingsRight
    end
end
local paletteFrame = Instance.new("Frame")
paletteFrame.Name = "ColorPalette"
paletteFrame.Size = UDim2.fromOffset(168, 116)
paletteFrame.BackgroundColor3 = COLORS.panel
paletteFrame.BorderSizePixel = 0
paletteFrame.ZIndex = 20
paletteFrame.Visible = false
paletteFrame.Parent = gui
uiState.autoScale(paletteFrame)
addCorner(paletteFrame, 10)
Store.paletteStroke = Instance.new("UIStroke")
Store.paletteStroke.Color = COLORS.border
Store.paletteStroke.Thickness = 1
Store.paletteStroke.Parent = paletteFrame
onRepaint(function()
    paletteFrame.BackgroundColor3 = COLORS.panel
    Store.paletteStroke.Color = COLORS.border
end)
Store.paletteGrid = Instance.new("UIGridLayout")
Store.paletteGrid.CellSize = UDim2.fromOffset(22, 22)
Store.paletteGrid.CellPadding = UDim2.fromOffset(4, 4)
Store.paletteGrid.SortOrder = Enum.SortOrder.LayoutOrder
Store.paletteGrid.Parent = paletteFrame
local palettePadding = Instance.new("UIPadding")
palettePadding.PaddingTop = UDim.new(0, 8)
palettePadding.PaddingLeft = UDim.new(0, 8)
palettePadding.PaddingRight = UDim.new(0, 8)
palettePadding.PaddingBottom = UDim.new(0, 8)
palettePadding.Parent = paletteFrame
do
    local picker = Instance.new("Frame")
    picker.Name = "RgbPicker"
    picker.Size = UDim2.fromOffset(196, 176)
    picker.BackgroundColor3 = COLORS.panel
    picker.BorderSizePixel = 0
    picker.ZIndex = 22
    picker.Visible = false
    picker.Parent = gui
    uiState.autoScale(picker)
    addCorner(picker, 10)
    local pickerStroke = Instance.new("UIStroke")
    pickerStroke.Color = COLORS.border
    pickerStroke.Thickness = 1
    pickerStroke.Parent = picker
    onRepaint(function()
        picker.BackgroundColor3 = COLORS.panel
        pickerStroke.Color = COLORS.border
    end)
    local preview = Instance.new("Frame")
    preview.Position = UDim2.fromOffset(10, 10)
    preview.Size = UDim2.fromOffset(40, 26)
    preview.BorderSizePixel = 0
    preview.ZIndex = 23
    preview:SetAttribute("NoTheme", true)
    preview.Parent = picker
    addCorner(preview, 6)
    local hexBox = Instance.new("TextBox")
    hexBox.Position = UDim2.fromOffset(58, 10)
    hexBox.Size = UDim2.new(1, -68, 0, 26)
    hexBox.BackgroundColor3 = COLORS.row
    hexBox.BorderSizePixel = 0
    hexBox.ClearTextOnFocus = false
    hexBox.FontFace = FontKit.Medium
    hexBox.TextSize = 15
    hexBox.TextColor3 = COLORS.text
    hexBox.PlaceholderText = "#RRGGBB"
    hexBox.ZIndex = 23
    hexBox.Parent = picker
    addCorner(hexBox, 6)
    onRepaint(function()
        hexBox.BackgroundColor3 = COLORS.row
        hexBox.TextColor3 = COLORS.text
    end)
    local current = Color3.new(1, 1, 1)
    local onChangeCb = nil
    local channelRows = {}
    local dragging = nil     local dragConn = nil
    local CHANNELS = {
        { name = "R", color = Color3.fromRGB(255, 90, 90) },
        { name = "G", color = Color3.fromRGB(90, 220, 110) },
        { name = "B", color = Color3.fromRGB(90, 150, 255) },
    }
    local function channelValue(index)
        if index == 1 then
            return math.floor(current.R * 255 + 0.5)
        elseif index == 2 then
            return math.floor(current.G * 255 + 0.5)
        end
        return math.floor(current.B * 255 + 0.5)
    end
    local function refreshUi(skipHex)
        preview.BackgroundColor3 = current
        for index, row in ipairs(channelRows) do
            local value = channelValue(index)
            local alpha = value / 255
            row.fill.Size = UDim2.new(alpha, 0, 1, 0)
            row.knob.Position = UDim2.new(alpha, 0, 0.5, 0)
            row.value.Text = tostring(value)
        end
        if not skipHex then
            hexBox.Text = string.format(
                "#%02X%02X%02X",
                channelValue(1), channelValue(2), channelValue(3)
            )
        end
    end
    local function fire(final)
        if onChangeCb then
            onChangeCb(current, final)
        end
    end
    local function setChannel(index, value)
        local r, g, b = channelValue(1), channelValue(2), channelValue(3)
        value = math.clamp(math.floor(value + 0.5), 0, 255)
        if index == 1 then
            r = value
        elseif index == 2 then
            g = value
        else
            b = value
        end
        current = Color3.fromRGB(r, g, b)
        refreshUi(false)
        fire(false)
    end
    local function stopDrag()
        if dragConn then
            dragConn:Disconnect()
            dragConn = nil
        end
        if dragging then
            dragging = nil
            fire(true)
        end
    end
    for index, channel in ipairs(CHANNELS) do
        local y = 46 + (index - 1) * 28
        local label = Instance.new("TextLabel")
        label.Position = UDim2.fromOffset(10, y)
        label.Size = UDim2.fromOffset(14, 20)
        label.BackgroundTransparency = 1
        label.FontFace = FontKit.SemiBold
        label.TextSize = 14
        label.TextColor3 = channel.color
        label.Text = channel.name
        label.ZIndex = 23
        label.Parent = picker
        label:SetAttribute("NoTheme", true)
                local hit = Instance.new("TextButton")
        hit.Position = UDim2.fromOffset(28, y)
        hit.Size = UDim2.new(1, -74, 0, 20)
        hit.BackgroundTransparency = 1
        hit.Text = ""
        hit.AutoButtonColor = false
        hit.ZIndex = 23
        hit.Parent = picker
        local track = Instance.new("Frame")
        track.AnchorPoint = Vector2.new(0, 0.5)
        track.Position = UDim2.fromScale(0, 0.5)
        track.Size = UDim2.new(1, 0, 0, 6)
        track.BackgroundColor3 = COLORS.switchOff
        track.BorderSizePixel = 0
        track.ZIndex = 23
        track.Parent = hit
        addCorner(track, 3)
        local fill = Instance.new("Frame")
        fill.Size = UDim2.fromScale(0, 1)
        fill.BackgroundColor3 = channel.color
        fill.BorderSizePixel = 0
        fill.ZIndex = 24
        fill.Parent = track
        fill:SetAttribute("NoTheme", true)
        addCorner(fill, 3)
        local knob = Instance.new("Frame")
        knob.AnchorPoint = Vector2.new(0.5, 0.5)
        knob.Size = UDim2.fromOffset(14, 14)
        knob.BackgroundColor3 = Color3.fromRGB(245, 245, 248)
        knob.BorderSizePixel = 0
        knob.ZIndex = 25
        knob.Parent = track
        knob:SetAttribute("NoTheme", true)
        addCorner(knob, 7, true)
        onRepaint(function()
            track.BackgroundColor3 = COLORS.switchOff
        end)
        local valueLabel = Instance.new("TextLabel")
        valueLabel.AnchorPoint = Vector2.new(1, 0)
        valueLabel.Position = UDim2.new(1, -10, 0, y)
        valueLabel.Size = UDim2.fromOffset(34, 20)
        valueLabel.BackgroundTransparency = 1
        valueLabel.FontFace = FontKit.SemiBold
        valueLabel.TextSize = 14
        valueLabel.TextColor3 = COLORS.muted
        valueLabel.TextXAlignment = Enum.TextXAlignment.Right
        valueLabel.ZIndex = 23
        valueLabel.Parent = picker
        onRepaint(function()
            valueLabel.TextColor3 = COLORS.muted
        end)
        channelRows[index] = { fill = fill, knob = knob, value = valueLabel }
        local function fromInput(positionX)
            local alpha = math.clamp(
                (positionX - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1),
                0, 1
            )
            setChannel(index, alpha * 255)
        end
        hit.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch
            then
                dragging = index
                fromInput(input.Position.X)
                if dragConn then
                    dragConn:Disconnect()
                end
                dragConn = UserInputService.InputChanged:Connect(function(changed)
                    if dragging == index
                        and (changed.UserInputType == Enum.UserInputType.MouseMovement
                            or changed.UserInputType == Enum.UserInputType.Touch)
                    then
                        fromInput(changed.Position.X)
                    end
                end)
            end
        end)
    end
    UserInputService.InputEnded:Connect(function(input)
        if dragging
            and (input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch)
        then
            stopDrag()
        end
    end)
        hexBox.FocusLost:Connect(function()
        local text = hexBox.Text:gsub("#", ""):gsub("%s", "")
        local r, g, b = text:match("^(%x%x)(%x%x)(%x%x)$")
        if r then
            current = Color3.fromRGB(
                tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)
            )
            refreshUi(false)
            fire(true)
        else
            refreshUi(false)         end
    end)
    local doneButton = Instance.new("TextButton")
    doneButton.AnchorPoint = Vector2.new(0.5, 1)
    doneButton.Position = UDim2.new(0.5, 0, 1, -10)
    doneButton.Size = UDim2.new(1, -20, 0, 26)
    doneButton.BackgroundColor3 = COLORS.accent
    doneButton.BorderSizePixel = 0
    doneButton.AutoButtonColor = false
    doneButton.FontFace = FontKit.SemiBold
    doneButton.TextSize = 14
    doneButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    doneButton.Text = "Done"
    doneButton.ZIndex = 23
    doneButton.Parent = picker
    addCorner(doneButton, 6)
    addPressEffect(doneButton)
    onRepaint(function()
        doneButton.BackgroundColor3 = COLORS.accent
    end)
    function uiState.closeRgbPicker()
        stopDrag()
        picker.Visible = false
        onChangeCb = nil
    end
    doneButton.Activated:Connect(function()
        if onChangeCb then
            fire(true)
        end
        uiState.closeRgbPicker()
    end)
        function uiState.openRgbPicker(startColor, anchor, callback)
        stopDrag()
        onChangeCb = nil
        current = startColor
        refreshUi(false)
        onChangeCb = callback
        local viewport = workspace.CurrentCamera
            and workspace.CurrentCamera.ViewportSize
            or Vector2.new(1920, 1080)
        local pos = anchor.AbsolutePosition
        local f = uiState.uiFactor()
        picker.Position = UDim2.fromOffset(
            math.floor(math.max(4, pos.X - 204 * f)),
            math.floor(math.clamp(pos.Y - 4, 4, viewport.Y - 184 * f))
        )
        picker.Visible = true
    end
end
Store.PALETTE = {
    Color3.fromRGB(255, 60, 60),
    Color3.fromRGB(255, 150, 0),
    Color3.fromRGB(255, 230, 80),
    Color3.fromRGB(90, 230, 90),
    Color3.fromRGB(60, 200, 180),
    Color3.fromRGB(80, 160, 255),
    Color3.fromRGB(130, 90, 255),
    Color3.fromRGB(255, 80, 200),
    Color3.fromRGB(255, 255, 255),
    Color3.fromRGB(200, 200, 210),
    Color3.fromRGB(130, 130, 140),
    Color3.fromRGB(70, 70, 80),
    Color3.fromRGB(20, 20, 25),
    Color3.fromRGB(160, 120, 60),
    Color3.fromRGB(0, 255, 80),
    Color3.fromRGB(235, 60, 60),
    Color3.fromRGB(60, 130, 255),
    Color3.fromRGB(235, 235, 255),
}
local paletteSlot = nil
local function hidePalette()
    paletteSlot = nil
    paletteFrame.Visible = false
end
local function showPalette(slot, swatch)
    paletteSlot = slot
    paletteFrame.Visible = true
        local viewport = workspace.CurrentCamera
        and workspace.CurrentCamera.ViewportSize
        or Vector2.new(1920, 1080)
    local pos = swatch.AbsolutePosition
    local f = uiState.uiFactor()
    paletteFrame.Position = UDim2.fromOffset(
        math.floor(math.max(4, pos.X - 184 * f)),
        math.floor(math.clamp(pos.Y - 4, 4, viewport.Y - 126 * f))
    )
end
uiState.showColorPalette = showPalette
uiState.hideColorPalette = hidePalette
function uiState.toggleColorPalette(slot, swatch)
    if paletteFrame.Visible and paletteSlot == slot then
        hidePalette()
    else
        showPalette(slot, swatch)
    end
end
for index, color in ipairs(Store.PALETTE) do
    local paletteSwatch = Instance.new("TextButton")
    paletteSwatch.Name = "PaletteColor" .. index
    paletteSwatch.LayoutOrder = index
    paletteSwatch.BackgroundColor3 = color
    paletteSwatch.BorderSizePixel = 0
    paletteSwatch.Text = ""
    paletteSwatch.AutoButtonColor = false
    paletteSwatch.ZIndex = 21
    paletteSwatch.Parent = paletteFrame
    addCorner(paletteSwatch, 11, true)
    local paletteSwatchStroke = Instance.new("UIStroke")
    paletteSwatchStroke.Color = COLORS.border
    paletteSwatchStroke.Transparency = 0.3
    paletteSwatchStroke.Thickness = 1
    paletteSwatchStroke.Parent = paletteSwatch
    paletteSwatch.Activated:Connect(function()
        if paletteSlot then
            paletteSlot.set(color)
                        if paletteSlot.swatch then
                paletteSlot.swatch.BackgroundColor3 = color
            end
                                    if _S.refreshRoleHighlights then
                _S.refreshRoleHighlights()
            end
            if _S.clearScrapHighlights then
                _S.clearScrapHighlights()
            end
                        saveSettings()
        end
        hidePalette()
    end)
end
do
    local customTile = Instance.new("TextButton")
    customTile.Name = "PaletteCustom"
    customTile.LayoutOrder = #Store.PALETTE + 1
    customTile.BackgroundColor3 = Color3.new(1, 1, 1)
    customTile.BorderSizePixel = 0
    customTile.Text = ""
    customTile.AutoButtonColor = false
    customTile.ZIndex = 21
    customTile.Parent = paletteFrame
    customTile:SetAttribute("NoTheme", true)
    addCorner(customTile, 11, true)
    local rainbow = Instance.new("UIGradient")
    rainbow.Rotation = 45
    rainbow.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 60, 60)),
        ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 200, 60)),
        ColorSequenceKeypoint.new(0.40, Color3.fromRGB(90, 230, 90)),
        ColorSequenceKeypoint.new(0.60, Color3.fromRGB(60, 200, 220)),
        ColorSequenceKeypoint.new(0.80, Color3.fromRGB(110, 110, 255)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 80, 200)),
    })
    rainbow.Parent = customTile
    customTile.Activated:Connect(function()
        local slot = paletteSlot
        if not slot then
            return
        end
        local anchor = slot.swatch or customTile
        hidePalette()
        uiState.openRgbPicker(slot.get(), anchor, function(color, final)
            slot.set(color)
            if slot.swatch then
                slot.swatch.BackgroundColor3 = color
            end
                        if final then
                if _S.refreshRoleHighlights then
                    _S.refreshRoleHighlights()
                end
                if _S.clearScrapHighlights then
                    _S.clearScrapHighlights()
                end
                saveSettings()
            end
        end)
    end)
    end
Store.COLOR_SLOTS = {
    {
        name = "Knife",
        get = function() return Store.WEAPON_COLORS["knife"] end,
        set = function(color) Store.WEAPON_COLORS["knife"] = color end,
    },
    {
        name = "Gun",
        get = function() return Store.WEAPON_COLORS["gun"] end,
        set = function(color) Store.WEAPON_COLORS["gun"] = color end,
    },
    {
        name = "Bomb",
        get = function() return Store.WEAPON_COLORS["hotpotatobomb"] end,
        set = function(color) Store.WEAPON_COLORS["hotpotatobomb"] = color end,
    },
    {
        name = "Molotov",
        get = function() return Store.WEAPON_COLORS["molotov"] end,
        set = function(color) Store.WEAPON_COLORS["molotov"] = color end,
    },
    {
        name = "Lockpick",
        get = function() return Store.WEAPON_COLORS["lockpick"] end,
        set = function(color) Store.WEAPON_COLORS["lockpick"] = color end,
    },
    {
        name = "Baseball Bat",
        get = function() return Store.WEAPON_COLORS["baseballbat"] end,
        set = function(color) Store.WEAPON_COLORS["baseballbat"] = color end,
    },
    {
        name = "Bear Trap",
        get = function() return Store.WEAPON_COLORS["beartrap"] end,
        set = function(color) Store.WEAPON_COLORS["beartrap"] = color end,
    },
    {
        name = "Taser",
        get = function() return Store.WEAPON_COLORS["taser"] end,
        set = function(color) Store.WEAPON_COLORS["taser"] = color end,
    },
    {
        name = "Seeker",
        get = function() return Store.SEEKER_COLOR end,
        set = function(color) Store.SEEKER_COLOR = color end,
    },
    {
        name = "Yard",
        get = function() return uiState.yardColor end,
        set = function(color) uiState.yardColor = color end,
    },
    {
        name = "ForceField",
        get = function() return Store.FORCEFIELD_COLOR end,
        set = function(color) Store.FORCEFIELD_COLOR = color end,
    },
    {
        name = "Scrap ESP",
        get = function() return Store.SCRAP_COLOR end,
        set = function(color) Store.SCRAP_COLOR = color end,
    },
    {
        name = "All players",
        get = function() return Store.ALL_COLOR end,
        set = function(color) Store.ALL_COLOR = color end,
    },
    {
        name = "Blacklist",
        get = function() return uiState.blacklistColor end,
        set = function(color) uiState.blacklistColor = color end,
    },
}
for slotOrder, slot in ipairs(Store.COLOR_SLOTS) do
    local slotRow = Instance.new("Frame")
    slotRow.Name = slot.name .. "ColorRow"
    slotRow.LayoutOrder = slotOrder + 1
    slotRow.Size = UDim2.new(1, 0, 0, uiState.sz(30))
    slotRow.BackgroundColor3 = COLORS.row
    slotRow.BorderSizePixel = 0
    slotRow.ZIndex = 3
    slotRow.Parent = groups.colors
    addCorner(slotRow, 6)
    addHover(slotRow)
    onRepaint(function()
        slotRow.BackgroundColor3 = COLORS.row
    end)
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, -60, 1, 0)
    nameLabel.Position = UDim2.fromOffset(12, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.FontFace = FontKit.Medium
    nameLabel.TextSize = 13
    nameLabel.TextColor3 = COLORS.text
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Text = slot.name
    nameLabel.ZIndex = 4
    nameLabel.Parent = slotRow
    onRepaint(function()
        nameLabel.TextColor3 = COLORS.text
    end)
    local swatch = Instance.new("TextButton")
    swatch.Name = "Swatch"
    swatch.AnchorPoint = Vector2.new(1, 0.5)
    swatch.Position = UDim2.new(1, -6, 0.5, 0)
    swatch.Size = UDim2.fromOffset(40, 20)
    swatch.BackgroundColor3 = slot.get()
    swatch.BorderSizePixel = 0
    swatch.Text = ""
    swatch.AutoButtonColor = false
    swatch.ZIndex = 4
    swatch.Parent = slotRow
    addCorner(swatch, 10, true)
    local swatchStroke = Instance.new("UIStroke")
    swatchStroke.Color = COLORS.border
    swatchStroke.Thickness = 1
    swatchStroke.Parent = swatch
    onRepaint(function()
        swatchStroke.Color = COLORS.border
    end)
    swatch.Activated:Connect(function()
        if paletteFrame.Visible and paletteSlot == slot then
            hidePalette()
        else
            if uiState.closeRgbPicker then
                uiState.closeRgbPicker()
            end
            showPalette(slot, swatch)
        end
    end)
        slot.swatch = swatch
end
do
    local cfg = uiState.hlSettingsRight
    local CFG_ORDER = 20
    do
        -- Danger: co ma byc pokazywane jako danger (Danger only)
        local dgTitle = Instance.new("TextLabel")
        dgTitle.Name = "DangerTitle"
        dgTitle.LayoutOrder = 10
        dgTitle.Size = UDim2.new(1, 0, 0, 20)
        dgTitle.BackgroundTransparency = 1
        dgTitle.FontFace = FontKit.Bold
        dgTitle.TextSize = 13
        dgTitle.TextColor3 = COLORS.muted
        dgTitle.TextXAlignment = Enum.TextXAlignment.Left
        dgTitle.Text = "Danger shows"
        dgTitle.ZIndex = 4
        dgTitle.Parent = uiState.hlSettings
        local dgPad = Instance.new("UIPadding")
        dgPad.PaddingLeft = UDim.new(0, 4)
        dgPad.Parent = dgTitle
        onRepaint(function()
            dgTitle.TextColor3 = COLORS.muted
        end)
        local defs = {
            { "knife", "Knife", "Players holding a knife." },
            { "gun", "Gun", "Players holding a gun / pistol." },
            { "bomb", "Bomb", "Players holding the bomb." },
            { "molotov", "Molotov", "Players holding a molotov." },
            { "lockpick", "Lockpick", "Players holding a lockpick." },
            { "baseballbat", "Baseball Bat", "Players holding a baseball bat." },
            { "beartrap", "Bear Trap", "Players holding a bear trap." },
            { "taser", "Taser", "Players holding a taser." },
            { "seeker", "Seeker", "The seeker (after the seeker is released)." },
            { "yard", "Yard taggers", "Taggers in the Yard round." },
        }
        local updates = {}
        for index, def in ipairs(defs) do
            local key = def[1]
            local button, update = createToggle(
                def[2], 10 + index, uiState.dangerOpts[key], uiState.hlSettings, def[3]
            )
            updates[key] = update
            button.Activated:Connect(function()
                uiState.dangerOpts[key] = not uiState.dangerOpts[key]
                update(uiState.dangerOpts[key])
                if _S.refreshRoleHighlights then
                    _S.refreshRoleHighlights()
                end
                saveSettings()
            end)
        end
        function uiState.dgSync()
            for key, update in pairs(updates) do
                update(uiState.dangerOpts[key])
            end
            if _S.refreshRoleHighlights then
                _S.refreshRoleHighlights()
            end
        end
    end -- konfiguracja idzie pod przelacznikami (Hearts, Rank, ...) w panelu
    do
        local cfgTitle = Instance.new("TextLabel")
        cfgTitle.Name = "ConfigurationTitle"
        cfgTitle.LayoutOrder = CFG_ORDER
        cfgTitle.Size = UDim2.new(1, 0, 0, 20)
        cfgTitle.BackgroundTransparency = 1
        cfgTitle.FontFace = FontKit.Bold
        cfgTitle.TextSize = 13
        cfgTitle.TextColor3 = COLORS.muted
        cfgTitle.TextXAlignment = Enum.TextXAlignment.Left
        cfgTitle.Text = "Configuration"
        cfgTitle.ZIndex = 4
        cfgTitle.Parent = cfg
        local cfgTitlePad = Instance.new("UIPadding")
        cfgTitlePad.PaddingLeft = UDim.new(0, 4)
        cfgTitlePad.Parent = cfgTitle
        onRepaint(function()
            cfgTitle.TextColor3 = COLORS.muted
        end)
    end
    local KNOB_IDLE = UDim2.fromOffset(10, 14)
    local KNOB_HELD = UDim2.fromOffset(14, 20)
    local makeSlider = uiState.makeSlider -- wspolna definicja (patrz buildSliderRow)
    local function percent(v)
        return string.format("%d%%", math.floor(v * 100 + 0.5))
    end
    local function styleChanged()
        if uiState.applyHighlightStyle then
            uiState.applyHighlightStyle()
        end
    end
    function uiState.addThemeSliders(parent, order)
        makeSlider(order, "UI opacity", 0.2, 1, 0.05,
            function() return uiState.uiOpacity or 1 end,
            function(v) uiState.uiOpacity = v end,
            percent,
            function() uiState.applyUiOpacity() end,
            "Transparency of panels and rows; the UI background shows through. 100% = subtle see-through, lower = more glass.",
            parent)
        makeSlider(order + 1, "UI scale", 0.7, 1.2, 0.05,
            function() return uiState.uiSize or 1 end,
            function(v) uiState.uiSize = v end,
            percent,
            function()
                if uiState.updateBaseScale then
                    uiState.updateBaseScale()
                end
            end,
            "Size of the whole panel. 100% = sharpest text. Limited to what fits on screen.",
            parent)
        uiState.applyCornerScale()
    end
    function uiState.resetThemeSliders()
        uiState.uiOpacity = 1
        uiState.applyUiOpacity()
        uiState.uiSize = 1
        if uiState.updateBaseScale then
            uiState.updateBaseScale()
        end
        uiState.cornerScale = 1.1
        uiState.applyCornerScale()
        for _, show in ipairs(uiState.sliderSyncers) do
            show()
        end
    end
    local refreshGlowVisibility
    local boxButton, boxUpdate = createToggle(
        "Box Highlight", CFG_ORDER + 1, uiState.hlBox == true, cfg,
        "Draws a box around each player instead of highlighting the whole body. Uses the same fill / outline sliders."
    )
    boxButton.Activated:Connect(function()
        uiState.hlBox = not uiState.hlBox
        boxUpdate(uiState.hlBox)
        refreshGlowVisibility()
        styleChanged()
        if _S.refreshRoleHighlights then
            _S.refreshRoleHighlights()
        end
        saveSettings()
    end)
    local glowButton, glowUpdate = createToggle(
        "Glow Highlight", CFG_ORDER + 2, uiState.hlGlow == true, cfg,
        "Soft glow along the edges of the box outline. Works with Box Highlight."
    )
    local glowRow = makeSlider(CFG_ORDER + 3, "Glow strength", 0.5, 5, 0.25,
        function() return uiState.hlGlowStrength or 2 end,
        function(v) uiState.hlGlowStrength = v end,
        function(v) return string.format("%.2f", v) end, styleChanged,
        "How wide and strong the glow around the outline is.", cfg)
    refreshGlowVisibility = function()
        glowButton.Visible = uiState.hlBox == true
        glowRow.Visible = uiState.hlBox == true and uiState.hlGlow == true
    end
    refreshGlowVisibility()
    glowButton.Activated:Connect(function()
        uiState.hlGlow = not uiState.hlGlow
        glowUpdate(uiState.hlGlow)
        refreshGlowVisibility()
        styleChanged()
        if _S.refreshRoleHighlights then
            _S.refreshRoleHighlights()
        end
        saveSettings()
    end)
    makeSlider(CFG_ORDER + 4, "Fill transparency", 0, 1, 0.05,
        function() return uiState.hlFillTransparency end,
        function(v) uiState.hlFillTransparency = v end,
        percent, styleChanged,
        "Transparency of the highlight fill. 100% = no fill, only the outline.", cfg)
    makeSlider(CFG_ORDER + 5, "Outline transparency", 0, 1, 0.05,
        function() return uiState.hlOutlineTransparency end,
        function(v) uiState.hlOutlineTransparency = v end,
        percent, styleChanged,
        "Transparency of the highlight outline. 0% = fully visible.", cfg)
    makeSlider(CFG_ORDER + 6, "Name size", 8, 20, 1,
        function() return uiState.nameSize end,
        function(v) uiState.nameSize = v end,
        function(v) return tostring(math.floor(v + 0.5)) end,
        function()
            if _S.refreshRoleHighlights then
                _S.refreshRoleHighlights()
            end
        end,
        "Text size of the name shown above highlighted players.", cfg)
    local matchButton, matchUpdate = createToggle(
        "Name matches highlight", CFG_ORDER + 7, uiState.nameMatchColor, cfg,
        "When on, the name uses the highlight color. Turn off to pick your own Name Color."
    )
    local colorRow = Instance.new("Frame")
    colorRow.Name = "NameColorRow"
    colorRow.LayoutOrder = CFG_ORDER + 8
    colorRow.Size = UDim2.new(1, 0, 0, 22)
    colorRow.BackgroundColor3 = COLORS.row
    colorRow.BorderSizePixel = 0
    colorRow.ZIndex = 3
    colorRow.Parent = cfg
    addCorner(colorRow, 6)
    addHover(colorRow)
    local colorLabel = Instance.new("TextLabel")
    colorLabel.Size = UDim2.new(1, -60, 1, 0)
    colorLabel.Position = UDim2.fromOffset(10, 0)
    colorLabel.BackgroundTransparency = 1
    colorLabel.FontFace = FontKit.Medium
    colorLabel.TextSize = 14
    colorLabel.TextColor3 = COLORS.text
    colorLabel.TextXAlignment = Enum.TextXAlignment.Left
    colorLabel.Text = "Name color"
    colorLabel.ZIndex = 4
    colorLabel.Parent = colorRow
    local colorSwatch = Instance.new("TextButton")
    colorSwatch.Name = "Swatch"
    colorSwatch.AnchorPoint = Vector2.new(1, 0.5)
    colorSwatch.Position = UDim2.new(1, -6, 0.5, 0)
    colorSwatch.Size = UDim2.fromOffset(40, 20)
    colorSwatch.BackgroundColor3 = uiState.nameColor
    colorSwatch.BorderSizePixel = 0
    colorSwatch.Text = ""
    colorSwatch.AutoButtonColor = false
    colorSwatch.ZIndex = 4
    colorSwatch.Parent = colorRow
    addCorner(colorSwatch, 10, true)
    local colorStroke = Instance.new("UIStroke")
    colorStroke.Color = COLORS.border
    colorStroke.Thickness = 1
    colorStroke.Parent = colorSwatch
        -- Nazwa ma wlasny kolor tylko gdy dopasowanie do highlightu jest wylaczone.
    uiState.bindDependent(matchButton, { { colorRow, "off" } })
    local nameSlot = {
        name = "Name color",
        get = function() return uiState.nameColor end,
        set = function(color) uiState.nameColor = color end,
        swatch = colorSwatch,
    }
    local function refreshColorRow()
        local dim = uiState.nameMatchColor
        colorLabel.TextTransparency = dim and 0.55 or 0
        colorSwatch.BackgroundTransparency = dim and 0.6 or 0
        colorSwatch.BackgroundColor3 = uiState.nameColor
    end
    refreshColorRow()
    onRepaint(function()
        colorRow.BackgroundColor3 = COLORS.row
        colorLabel.TextColor3 = COLORS.text
        colorStroke.Color = COLORS.border
    end)
    colorSwatch.Activated:Connect(function()
        if paletteFrame.Visible and paletteSlot == nameSlot then
            hidePalette()
        else
            if uiState.closeRgbPicker then
                uiState.closeRgbPicker()
            end
            showPalette(nameSlot, colorSwatch)
        end
    end)
    matchButton.Activated:Connect(function()
        uiState.nameMatchColor = not uiState.nameMatchColor
        matchUpdate(uiState.nameMatchColor)
        refreshColorRow()
        if _S.refreshRoleHighlights then
            _S.refreshRoleHighlights()
        end
        saveSettings()
    end)
    local resetButton = Instance.new("TextButton")
    resetButton.Name = "ResetHighlightConfig"
    resetButton.LayoutOrder = CFG_ORDER + 9
    resetButton.Size = UDim2.new(1, 0, 0, 26)
    resetButton.BackgroundColor3 = COLORS.row
    resetButton.BorderSizePixel = 0
    resetButton.AutoButtonColor = false
    resetButton.FontFace = FontKit.SemiBold
    resetButton.TextSize = 14
    resetButton.TextColor3 = COLORS.text
    resetButton.Text = "Reset highlight settings"
    resetButton.ZIndex = 3
    resetButton.Parent = cfg
    addCorner(resetButton, 6)
    addDepth(resetButton)
    addHover(resetButton)
    addPressEffect(resetButton)
    onRepaint(function()
        resetButton.BackgroundColor3 = COLORS.row
        resetButton.TextColor3 = COLORS.text
    end)
    resetButton.Activated:Connect(function()
        uiState.hlFillTransparency = 0.4
        uiState.hlOutlineTransparency = 0
        uiState.nameSize = 11
        uiState.nameMatchColor = true
        uiState.nameColor = Color3.fromRGB(255, 255, 255)
        uiState.hlBox = false
        uiState.hlGlow = false
        uiState.hlGlowStrength = 2
        boxUpdate(false)
        glowUpdate(false)
        refreshGlowVisibility()
        for _, show in ipairs(uiState.sliderSyncers) do
            show()
        end
        matchUpdate(true)
        refreshColorRow()
        styleChanged()
        if _S.refreshRoleHighlights then
            _S.refreshRoleHighlights()
        end
        saveSettings()
    end)
end
local notify
do
local activeNotifications = {}
local NOTIF_WIDTH = 250
local NOTIF_HEIGHT = 50
local NOTIF_DURATION = 3
local NOTIF_GAP = 8
local NOTIF_BG_ALPHA = 0.14
local NOTIF_GREEN = Color3.fromRGB(80, 220, 120) local NOTIF_RED = Color3.fromRGB(255, 85, 85)    local NOTIF_WHITE = Color3.fromRGB(255, 255, 255)
local NOTIF_GREEN_TEXT = Color3.fromRGB(150, 232, 170)
local NOTIF_RED_TEXT = Color3.fromRGB(255, 150, 150)
local NOTIF_TITLE_TINT = 0.55
local function relayoutNotifications()
    local f = uiState.uiFactor()
    for index, note in ipairs(activeNotifications) do
        local slotY = 12 + (index - 1) * (NOTIF_HEIGHT + NOTIF_GAP)
        TweenService:Create(note, Store.TWEEN_FAST, {
            Position = UDim2.new(1, -math.floor((NOTIF_WIDTH + 12) * f + 0.5), 1, -math.floor((slotY + NOTIF_HEIGHT) * f + 0.5)),
        }):Play()
    end
end
function notify(text, textColor)
        if not _S.notificationsEnabled then
        return
    end
    local index = #activeNotifications + 1
    local slotY = 12 + (index - 1) * (NOTIF_HEIGHT + NOTIF_GAP)
    local title = text
    local subtitle = nil
    local subtitleColor = nil
    local lineColor = COLORS.accent
    local titleColor = NOTIF_WHITE
    if textColor == NOTIF_GREEN or textColor == COLORS.muted then
        local isOn = textColor == NOTIF_GREEN
        local base = string.match(text, isOn and "^(.-) on$" or "^(.-) off$")
        if base and base ~= "" then
            title = base
            subtitle = isOn and "Enabled" or "Disabled"
        end
        local stateText = isOn and NOTIF_GREEN_TEXT or NOTIF_RED_TEXT
        subtitleColor = stateText
        titleColor = NOTIF_WHITE:Lerp(stateText, NOTIF_TITLE_TINT)
        lineColor = isOn and NOTIF_GREEN or NOTIF_RED
    elseif textColor == NOTIF_RED then
        lineColor = NOTIF_RED
        titleColor = NOTIF_WHITE:Lerp(NOTIF_RED_TEXT, NOTIF_TITLE_TINT)
    end
        do
        local soundKind = "notify"
        if textColor == NOTIF_GREEN then
            soundKind = "notifyOn"
        elseif textColor == COLORS.muted then
            soundKind = "notifyOff"
        elseif textColor == NOTIF_RED then
            soundKind = "notifyError"
        end
        if uiState.playUiSound and uiState.uiHidden then
            uiState.playUiSound(soundKind)
        end
    end
    local note = Instance.new("Frame")
    note.Name = "Notification"
    note.Size = UDim2.fromOffset(NOTIF_WIDTH, NOTIF_HEIGHT)
    note.BackgroundColor3 = COLORS.panel
    note.BorderSizePixel = 0
    note.ZIndex = 30
    note.Parent = gui
    addCorner(note, 14)
    local noteScale = Instance.new("UIScale")
    local f = uiState.uiFactor()
    noteScale.Scale = 0.94 * f
    noteScale.Parent = note
        local tint = Instance.new("Frame")
    tint.Name = "Tint"
    tint.Size = UDim2.fromScale(1, 1)
    tint.BackgroundColor3 = NOTIF_WHITE     tint.BorderSizePixel = 0
    tint.Active = false
    tint.ZIndex = 30
    tint.Parent = note
    addCorner(tint, 14)
    local tintGradient = Instance.new("UIGradient")
    tintGradient.Rotation = 135
    tintGradient.Color = ColorSequence.new(COLORS.accent)
    tintGradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.62),
        NumberSequenceKeypoint.new(1, 0.88),
    })
    tintGradient.Parent = tint
    local titleLabel = Instance.new("TextLabel")
    titleLabel.Name = "Title"
    titleLabel.BackgroundTransparency = 1
    titleLabel.FontFace = FontKit.SemiBold
    titleLabel.TextSize = 14
    titleLabel.TextColor3 = titleColor
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Text = title
    titleLabel.ZIndex = 31
    titleLabel.Active = false
    if subtitle then
        titleLabel.Position = UDim2.fromOffset(16, 9)
        titleLabel.Size = UDim2.new(1, -32, 0, 16)
        titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    else
                titleLabel.Position = UDim2.fromOffset(16, 0)
        titleLabel.Size = UDim2.new(1, -32, 1, -8)
        titleLabel.TextYAlignment = Enum.TextYAlignment.Center
        titleLabel.TextWrapped = true
        titleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    end
    titleLabel.Parent = note
    local subLabel = nil
    if subtitle then
        subLabel = Instance.new("TextLabel")
        subLabel.Name = "Subtitle"
        subLabel.Position = UDim2.fromOffset(16, 26)
        subLabel.Size = UDim2.new(1, -32, 0, 14)
        subLabel.BackgroundTransparency = 1
        subLabel.FontFace = FontKit.Medium
        subLabel.TextSize = 12
        subLabel.TextColor3 = subtitleColor
        subLabel.TextXAlignment = Enum.TextXAlignment.Left
        subLabel.Text = subtitle
        subLabel.ZIndex = 31
        subLabel.Active = false
        subLabel.Parent = note
    end
        local track = Instance.new("Frame")
    track.Name = "Track"
    track.AnchorPoint = Vector2.new(0, 1)
    track.Position = UDim2.new(0, 14, 1, -5)
    track.Size = UDim2.new(1, -28, 0, 2)
    track.BackgroundColor3 = NOTIF_WHITE
    track.BackgroundTransparency = 1
    track.BorderSizePixel = 0
    track.ZIndex = 31
    track.Parent = note
    addCorner(track, 1)
        local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.fromScale(1, 1)
    fill.BackgroundColor3 = NOTIF_WHITE     fill.BackgroundTransparency = 1
    fill.BorderSizePixel = 0
    fill.ZIndex = 32
    fill.Parent = track
    addCorner(fill, 1)
    local fillGradient = Instance.new("UIGradient")
    fillGradient.Color = ColorSequence.new(lineColor, lineColor:Lerp(NOTIF_WHITE, 0.3))
    fillGradient.Parent = fill
        note.Position = UDim2.new(1, 12, 1, -(slotY + NOTIF_HEIGHT) * f)
    note.BackgroundTransparency = 1
    tint.BackgroundTransparency = 1
    titleLabel.TextTransparency = 1
    if subLabel then
        subLabel.TextTransparency = 1
    end
    table.insert(activeNotifications, note)
        local enter = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    TweenService:Create(note, enter, {
        Position = UDim2.new(1, -math.floor((NOTIF_WIDTH + 12) * f + 0.5), 1, -math.floor((slotY + NOTIF_HEIGHT) * f + 0.5)),
        BackgroundTransparency = NOTIF_BG_ALPHA,
    }):Play()
    TweenService:Create(noteScale, enter, { Scale = f }):Play()
    TweenService:Create(tint, Store.TWEEN_FAST, { BackgroundTransparency = 0 }):Play()
    TweenService:Create(titleLabel, Store.TWEEN_FAST, { TextTransparency = 0 }):Play()
    if subLabel then
        TweenService:Create(subLabel, Store.TWEEN_FAST, { TextTransparency = 0 }):Play()
    end
    TweenService:Create(track, Store.TWEEN_FAST, { BackgroundTransparency = 0.9 }):Play()
    TweenService:Create(fill, Store.TWEEN_FAST, { BackgroundTransparency = 0 }):Play()
        TweenService:Create(fill, TweenInfo.new(NOTIF_DURATION, Enum.EasingStyle.Linear), {
        Size = UDim2.fromScale(0, 1),
    }):Play()
    task.delay(NOTIF_DURATION, function()
                local exit = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        TweenService:Create(note, exit, {
            Position = UDim2.new(1, 12, note.Position.Y.Scale, note.Position.Y.Offset),
            BackgroundTransparency = 1,
        }):Play()
        TweenService:Create(noteScale, exit, { Scale = 0.96 * f }):Play()
        TweenService:Create(tint, exit, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(titleLabel, exit, { TextTransparency = 1 }):Play()
        if subLabel then
            TweenService:Create(subLabel, exit, { TextTransparency = 1 }):Play()
        end
        TweenService:Create(track, exit, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(fill, exit, { BackgroundTransparency = 1 }):Play()
        task.wait(0.3)
        local noteIndex = table.find(activeNotifications, note)
        if noteIndex then
            table.remove(activeNotifications, noteIndex)
        end
        relayoutNotifications()
        note:Destroy()
    end)
end
end
uiState.notify = notify
local function notifyToggle(onText, offText, state)
    if not uiState.uiHidden then
        return
    end
    notify(state and onText or offText,
        state and Color3.fromRGB(80, 220, 120) or COLORS.muted)
end
-- Settings: samodzielny przycisk Unload poza sekcjami (na koncu strony).
do
    local UNLOAD_DANGER = Color3.fromRGB(255, 112, 122)
    local unloadButton = Instance.new("TextButton")
    unloadButton.Name = "UnloadButton"
    unloadButton.LayoutOrder = 100
    unloadButton.Size = UDim2.new(1, 0, 0, uiState.sz(34))
    unloadButton.BackgroundColor3 = COLORS.row
    unloadButton.BorderSizePixel = 0
    unloadButton.AutoButtonColor = false
    unloadButton.Text = ""
    unloadButton.ZIndex = 3
    unloadButton.Parent = settingsPage
    addCorner(unloadButton, 6)
    addStroke(unloadButton, 0.25)
    addHover(unloadButton)
    addPressEffect(unloadButton)

    local labelText = "Unload"
    local labelW = math.ceil(FontKit.measure(labelText, 14, FontKit.SemiBold, Vector2.new(200, 30)).X)
    local iconSize, iconGap = 20, 7
    local content = Instance.new("Frame")
    content.Name = "Content"
    content.AnchorPoint = Vector2.new(0.5, 0.5)
    content.Position = UDim2.fromScale(0.5, 0.5)
    content.Size = UDim2.fromOffset(iconSize + iconGap + labelW, 22)
    content.BackgroundTransparency = 1
    content.BorderSizePixel = 0
    content.Active = false
    content.ZIndex = 4
    content.Parent = unloadButton

    -- Ikona wylaczenia: ostry PNG (w zapasie symbol tekstowy, gdy brak dostepu do plikow).
    local powerAsset = uiState.unloadIconAsset
    if powerAsset then
        local icon = Instance.new("ImageLabel")
        icon.Name = "PowerIcon"
        icon.AnchorPoint = Vector2.new(0, 0.5)
        icon.Position = UDim2.new(0, 0, 0.5, 0)
        icon.Size = UDim2.fromOffset(iconSize, iconSize)
        icon.BackgroundTransparency = 1
        icon.Image = powerAsset
        icon.ImageColor3 = UNLOAD_DANGER
        icon.ScaleType = Enum.ScaleType.Fit
        icon.ZIndex = 5
        icon.Active = false
        icon:SetAttribute("NoTheme", true)
        icon.Parent = content
    else
        local icon = Instance.new("TextLabel")
        icon.Name = "PowerIcon"
        icon.AnchorPoint = Vector2.new(0, 0.5)
        icon.Position = UDim2.new(0, 0, 0.5, 0)
        icon.Size = UDim2.fromOffset(iconSize, iconSize)
        icon.BackgroundTransparency = 1
        icon.FontFace = FontKit.Regular
        icon.TextSize = 18
        icon.TextColor3 = UNLOAD_DANGER
        icon.Text = utf8.char(0x23FB)
        icon.ZIndex = 5
        icon.Active = false
        icon:SetAttribute("NoTheme", true)
        icon.Parent = content
    end

    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.AnchorPoint = Vector2.new(0, 0.5)
    label.Position = UDim2.new(0, iconSize + iconGap, 0.5, 0)
    label.Size = UDim2.fromOffset(labelW + 2, 22)
    label.BackgroundTransparency = 1
    label.FontFace = FontKit.SemiBold
    label.TextSize = 14
    label.TextColor3 = UNLOAD_DANGER
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = labelText
    label.ZIndex = 5
    label.Active = false
    label.Parent = content

    onRepaint(function()
        unloadButton.BackgroundColor3 = COLORS.row
        label.TextColor3 = UNLOAD_DANGER
    end)
    unloadButton.Activated:Connect(function()
        if uiState.unloadRequest then
            uiState.unloadRequest()
        end
    end)
end
;(function()
    local MIN_SCALE = 1     local SHOW_TIME = 0.36
    local HIDE_TIME = 0.15 -- szybsze minimalizowanie panelu (bylo 0.3)
    local SLIDE_Y = 0 -- tylko fade (bez skalowania i przesuwania)
    local progress = Instance.new("NumberValue")     progress.Value = frame.Visible and 1 or 0
    local shown = frame.Visible
    uiState.uiHidden = not shown
    if uiState.applyIslandVisibility then
        uiState.applyIslandVisibility()
    end
    local shownPosition = frame.Position
        local panelScale = Instance.new("UIScale")
    panelScale.Parent = frame
    local shadowScales = {}
    for _, child in ipairs(gui:GetChildren()) do
        if child.Name:match("^Shadow%d+$") then
            local shadowScale = Instance.new("UIScale")
            shadowScale.Parent = child
            table.insert(shadowScales, shadowScale)
        end
    end
    local originals = {}     local currentTween = nil
    local function collect()
        table.clear(originals)
        local function add(inst, prop)
            local value = inst[prop]
            if value < 1 then
                table.insert(originals, { inst, prop, value })
            end
        end
        local function scan(inst)
            if inst:GetAttribute("NoFade") then
                return -- np. ClickFlash: animuje sie wlasnym tweenem, fade panelu go nie dotyka
            end
            if inst:IsA("GuiObject") then
                add(inst, "BackgroundTransparency")
                if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
                    add(inst, "TextTransparency")
                elseif inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
                    add(inst, "ImageTransparency")
                end
            elseif inst:IsA("UIStroke") then
                add(inst, "Transparency")
            end
        end
        for _, descendant in ipairs(frame:GetDescendants()) do
            scan(descendant)
        end
                for _, child in ipairs(gui:GetChildren()) do
            if child.Name:match("^Shadow%d+$") then
                scan(child)
            end
        end
    end
    local function apply(value, skipFade)
        local scale = MIN_SCALE + (1 - MIN_SCALE) * value
        local base = uiState.baseScale or 1
        panelScale.Scale = scale * base
        for _, shadowScale in ipairs(shadowScales) do
            shadowScale.Scale = scale * base
        end
        local slide = (1 - math.clamp(value, 0, 1)) * SLIDE_Y
        frame.Position = UDim2.new(
            shownPosition.X.Scale,
            math.floor(shownPosition.X.Offset + frame.Size.X.Offset * base * (1 - scale) / 2 + 0.5),
            shownPosition.Y.Scale,
            math.floor(shownPosition.Y.Offset + frame.Size.Y.Offset * base * (1 - scale) / 2 + slide + 0.5)
        )
        local fade = 1 - math.clamp(value, 0, 1)
        if skipFade then
            return
        end
        for _, entry in ipairs(originals) do
            local inst, prop, original = entry[1], entry[2], entry[3]
            pcall(function()
                inst[prop] = original + (1 - original) * fade
            end)
        end
    end
    progress.Changed:Connect(apply)
    -- MOBILE: skaluje panel, zeby miescil sie na malym ekranie (telefon)
    uiState.baseScale = 1
    uiState.uiSize = uiState.uiSize or 1 -- 1 = pelny rozmiar (najostrzejszy tekst); ustawiane suwakiem "UI scale"
    -- Linie 1 px przy skali < 1 maja mniej niz piksel i silnik potrafi ich nie narysowac.
    -- Offset jest liczba calkowita, wiec ponizej 1 dajemy 2.
    local function fixLines(base)
        local t = math.max(1, math.ceil(1 / base - 0.001))
        if uiState.sideSeparator then
            uiState.sideSeparator.Size = UDim2.new(0, t, 1, -(uiState.statsH + 24))
        end
    end
    local function updateBaseScale()
        local cam = workspace.CurrentCamera
        if not cam then
            return
        end
        local vp = cam.ViewportSize
        local w, h = frame.Size.X.Offset, frame.Size.Y.Offset
        if w <= 0 or h <= 0 then
            return
        end
        local fit = math.min((vp.X - 16) / w, (vp.Y - 16) / h)
        local wanted = uiState.snapScale((uiState.uiSize or 1) * uiState.uiFactor())
        -- jesli panel sie nie miesci, zaokraglamy w dol, zeby nie wyszedl poza ekran
        local base = math.clamp(math.min(wanted, math.floor(fit * 20) / 20), 0.4, 3)
        if progress.Value >= 0.999 then
            shownPosition = frame.Position
        end
        uiState.baseScale = base
        fixLines(base)
        local px = vp.X * shownPosition.X.Scale + shownPosition.X.Offset * (shownPosition.X.Scale ~= 0 and base or 1)
        local py = vp.Y * shownPosition.Y.Scale + shownPosition.Y.Offset * (shownPosition.Y.Scale ~= 0 and base or 1)
        shownPosition = UDim2.fromOffset(
            math.floor(math.clamp(px, 0, math.max(0, vp.X - w * base))),
            math.floor(math.clamp(py, 0, math.max(0, vp.Y - h * base)))
        )
        -- Przy w pelni widocznym panelu nie nadpisujemy przezroczystosci "oryginalami":
        -- zmiana rozmiaru (np. zwijanie sidebaru) cofala fade tekstow zakladek.
        apply(progress.Value, progress.Value >= 0.999)
    end
    uiState.updateBaseScale = updateBaseScale
    updateBaseScale()
    frame:GetPropertyChangedSignal("Size"):Connect(updateBaseScale)
    do
        local function hookCamera()
            local cam = workspace.CurrentCamera
            if cam then
                cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateBaseScale)
            end
        end
        hookCamera()
        workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
            hookCamera()
            updateBaseScale()
        end)
    end
    local function setShown(state)
        if state == shown then
            return
        end
        shown = state
        uiState.uiHidden = not state
        if uiState.applyIslandVisibility then
            uiState.applyIslandVisibility()
        end
        if currentTween then
            currentTween:Cancel()
        end
        if not state then
            -- blyski klikniecia koncza sie od razu; inaczej collect() zapisalby je w polowie
            -- animacji i po ponownym pokazaniu UI zostalyby na stale
            if uiState.resetClickFlashes then
                uiState.resetClickFlashes()
            end
            if progress.Value >= 0.999 then
                shownPosition = frame.Position
                collect()
            end
            pcall(hidePalette)
        else
            frame.Visible = true
            if #originals == 0 then
                collect()
            end
        end
        currentTween = TweenService:Create(
            progress,
            TweenInfo.new(
                state and SHOW_TIME or HIDE_TIME,
                Enum.EasingStyle.Quad,
                state and Enum.EasingDirection.Out or Enum.EasingDirection.In
            ),
            { Value = state and 1 or 0 }
        )
        local thisTween = currentTween
        thisTween.Completed:Connect(function(playbackState)
            if playbackState == Enum.PlaybackState.Completed and not shown then
                frame.Visible = false
                frame.Position = shownPosition
            end
        end)
        thisTween:Play()
    end
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if uiState.capturing then
            return
        end
        if input.KeyCode == uiState.uiKey and not gameProcessed then
            if gui.Parent then
                setShown(not shown)
            end
        end
    end)
    function uiState.toggleUi()
        if gui.Parent then
            setShown(not shown)
        end
    end
    -- MOBILE: przycisk otwierajacy / zamykajacy menu (tylko na urzadzeniach z dotykiem)
    if UserInputService.TouchEnabled then
        local SIZE = 44
        local menuButton = Instance.new("ImageButton")
        menuButton.Name = "MobileMenuButton"
        menuButton.AnchorPoint = Vector2.new(0, 0)
        menuButton.Size = UDim2.fromOffset(SIZE, SIZE)
        menuButton.Position = UDim2.fromOffset(12, 64)
        menuButton.BackgroundColor3 = COLORS.panel
        menuButton.BackgroundTransparency = 0.1
        menuButton.AutoButtonColor = false
        menuButton.BorderSizePixel = 0
        menuButton.Image = uiState.logoImage and uiState.logoImage.Image or ""
        menuButton.ScaleType = Enum.ScaleType.Fit
        menuButton.ZIndex = 60
        menuButton:SetAttribute("NoTheme", true)
        menuButton.Parent = gui
        uiState.autoScale(menuButton)
        local mbCorner = Instance.new("UICorner")
        mbCorner.CornerRadius = UDim.new(0, 12)
        mbCorner.Parent = menuButton
        local mbPad = Instance.new("UIPadding")
        mbPad.PaddingTop = UDim.new(0, 5)
        mbPad.PaddingBottom = UDim.new(0, 5)
        mbPad.PaddingLeft = UDim.new(0, 5)
        mbPad.PaddingRight = UDim.new(0, 5)
        mbPad.Parent = menuButton
        local mbStroke = Instance.new("UIStroke")
        mbStroke.Color = COLORS.border
        mbStroke.Thickness = 1
        mbStroke.Parent = menuButton
        onRepaint(function()
            menuButton.BackgroundColor3 = COLORS.panel
            mbStroke.Color = COLORS.border
        end)
        -- tap = pokaz/ukryj menu, przeciagniecie = przesun przycisk
        local pressInput, pressPos, startPos, moved = nil, nil, nil, false
        menuButton.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch
                or input.UserInputType == Enum.UserInputType.MouseButton1
            then
                pressInput = input
                pressPos = input.Position
                startPos = menuButton.Position
                moved = false
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if pressInput and (input == pressInput
                or input.UserInputType == Enum.UserInputType.MouseMovement)
            then
                local delta = input.Position - pressPos
                if moved or delta.Magnitude > 8 then
                    moved = true
                    local cam = workspace.CurrentCamera
                    local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
                    menuButton.Position = UDim2.fromOffset(
                        math.clamp(startPos.X.Offset + delta.X, 0, math.max(0, vp.X - SIZE * uiState.uiFactor())),
                        math.clamp(startPos.Y.Offset + delta.Y, 0, math.max(0, vp.Y - SIZE * uiState.uiFactor()))
                    )
                end
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if pressInput and input == pressInput then
                pressInput = nil
                if not moved then
                    uiState.toggleUi()
                end
            end
        end)
    end
end)()
do
    local bindRows = {}
    local function keyName(keyCode)
        if not keyCode then
            return "?"
        end
        local name = keyCode.Name
        return name:gsub("(%l)(%u)", "%1 %2")
    end
    local function refresh()
        uiState.refreshKeyBoxes()
        for field, row in pairs(bindRows) do
            row.button.Text = "[ " .. keyName(uiState[field]) .. " ]"
            row.button.TextColor3 = uiState.capturing == field
                and COLORS.accent or COLORS.muted
        end
    end
    local function addBindRow(field, title, order)
        local row = Instance.new("Frame")
        row.Name = field .. "Row"
        row.LayoutOrder = order
        row.Size = UDim2.new(1, 0, 0, 26)
        row.BackgroundColor3 = COLORS.row
        row.BorderSizePixel = 0
        row.ZIndex = 3
        row.Parent = groups.config
        addCorner(row, 6)
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.58, 0, 1, 0)
        label.Position = UDim2.fromOffset(8, 0)
        label.BackgroundTransparency = 1
        label.FontFace = FontKit.Medium
        label.TextSize = 13
        label.TextColor3 = COLORS.text
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Text = title
        label.ZIndex = 4
        label.Parent = row
        local button = Instance.new("TextButton")
        button.Name = "BindButton"
        button.AnchorPoint = Vector2.new(1, 0.5)
        button.Position = UDim2.new(1, -6, 0.5, 0)
        button.Size = UDim2.new(0, 82, 0, 20)
        button.BackgroundColor3 = COLORS.panel
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.FontFace = FontKit.SemiBold
        button.TextSize = 12
        button.TextColor3 = COLORS.muted
        button.ZIndex = 4
        button.Parent = row
        addCorner(button, 5)
        addStroke(button, 0.4)
        addHover(button)
        addPressEffect(button)
        bindRows[field] = { button = button }
        button.Activated:Connect(function()
            uiState.capturing = field
            button.Text = "[ ... ]"
            button.TextColor3 = COLORS.accent
            notify("Press a key to rebind (" .. title .. ")")
        end)
            end
    addBindRow("uiKey", "Show / Hide UI", 1)
    addBindRow("unlockKey", "Unlock Input", 2)
    function uiState.refreshKeybinds()
        refresh()
    end
    refresh()
end

-- ==========================================================================
-- API dla czesci Logic (zwracane przez loadstring)
-- ==========================================================================
return {
    _S = _S,
    Store = Store,
    Players = Players,
    UserInputService = UserInputService,
    RunService = RunService,
    VirtualInputManager = VirtualInputManager,
    ContextActionService = ContextActionService,
    TweenService = TweenService,
    player = player,
    playerGui = playerGui,
    FontKit = FontKit,
    uiState = uiState,
    hasForceField = hasForceField,
    isIgnoredByGameState = isIgnoredByGameState,
    blacklist = blacklist,
    getColorForKey = getColorForKey,
    setColorForKey = setColorForKey,
    saveSettings = saveSettings,
    isBlacklisted = isBlacklisted,
    gui = gui,
    COLORS = COLORS,
    onRepaint = onRepaint,
    addCorner = addCorner,
    addDepth = addDepth,
    addStroke = addStroke,
    addHover = addHover,
    addPressEffect = addPressEffect,
    frame = frame,
    stroke = stroke,
    titleLabel = titleLabel,
    islandGui = islandGui,
    groups = groups,
    createToggle = createToggle,
    hotkeyButton = hotkeyButton,
    updateHotkey = updateHotkey,
    notify = notify,
    notifyToggle = notifyToggle,
}
