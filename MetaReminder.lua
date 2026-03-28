-- ============================================================
-- MetaReminder v1.4 - ZIEH DEINE META, DU DEMON HUNTER!
-- Alle 3 Specs: Havoc, Vengeance, Devourer (Void Meta)
-- IMMER im Kampf. Spezieller Midnight-Modus für extra Penetranz.
-- Zweisprachig: Deutsch / Englisch (automatisch nach Client-Locale)
-- Kompatibel mit WoW Midnight 12.0.1+
-- ============================================================

local addonName = "MetaReminder"

-- Spell IDs
local META_HAVOC = 191427
local META_VENGEANCE = 187827
local META_DEVOURER = 1225789       -- Void Metamorphosis

local META_BUFF_HAVOC = 162264
local META_BUFF_VENGEANCE = 187827
local META_BUFF_DEVOURER = 1225789  -- Void Meta Buff = gleiche Spell ID

-- State
local metaSpellID = nil
local metaBuffID = nil
local isDevourer = false
local isInCombat = false
local isMidnightFight = false
local escalationLevel = 0
local lastReminderTime = 0

-- Config
local REMINDER_INTERVAL = 3
local MIDNIGHT_INTERVAL = 1.5
local ESCALATION_THRESHOLD = 3
local MAX_ESCALATION = 5

-- ============================================================
-- Lokalisierung
-- ============================================================
local locale = GetLocale()
local isGerman = (locale == "deDE")

local L = {}

if isGerman then
    L.NORMAL = {
        "|cffff00ffMETA IST READY! DRÜCK SIE!|r",
        "|cffff00ffDeine Meta ist bereit. Nur so als Info.|r",
        "|cffff00ffMeta? Meta! METAAA!|r",
        "|cffff00ffHey... deine Meta ist off CD...|r",
        "|cffff00ffMetamorphosis verfügbar. Jederzeit. Wirklich.|r",
        "|cffff00ffDrück die Meta oder ich drück dich.|r",
        "|cffff00ffMeta ist bereit und du drückst Chaos Strike? Echt jetzt?|r",
        "|cffff00ffDein größter Cooldown ist READY. Tu was.|r",
    }
    L.ESCALATED = {
        "|cffff0000>>> METAMORPHOSIS JETZT SOFORT! <<<|r",
        "|cffff0000DU HAST LITERALLY META UND DRÜCKST SIE NICHT?!|r",
        "|cffff0000ICH SCHWÖRE WENN DU NICHT GLEICH META DRÜCKST...|r",
        "|cffff0000META META META META META META META|r",
        "|cffff0000WHAT ARE THOSE KEYBINDS?! META! JETZT!|r",
        "|cffff0000Willst du wipen? Drück deine verdammte Meta!|r",
        "|cffff0000Dein DPS ist eine Schande. META. SOFORT.|r",
        "|cffff0000Selbst der Heiler macht mehr Schaden als du ohne Meta!|r",
    }
    L.MIDNIGHT = {
        "|cff00ffffMIDNIGHT PHASE! META RAUS ODER RAUS AUS DEM RAID!|r",
        "|cff00ffff[Midnight] BOSS LIEGT NICHT UM WEIL DU KEINE META DRÜCKST!|r",
        "|cff00ffffAttumen lacht dich aus. META. JETZT.|r",
        "|cff00ffffDein Raid Lead weint. Wegen dir. META!|r",
        "|cff00ffffMidnight wartet nicht auf dich, aber deine META wartet auf DICH!|r",
        "|cff00ffffDas Pferd hat mehr DPS als du ohne Meta.|r",
        "|cff00ffffAlle anderen drücken ihre CDs. Nur du nicht. META!|r",
    }
    L.VOID_NORMAL = {
        "|cff9900ffDU HAST GENUG SOULS! VOID META JETZT!|r",
        "|cff9900ffDie Void ruft! Drück Void Metamorphosis!|r",
        "|cff9900ffDeine Souls verrotten! VOID META!|r",
        "|cff9900ff50 Souls gesammelt und du tust... nichts? VOID META!|r",
        "|cff9900ffVoid Metamorphosis ist bereit. Das Void wartet nicht ewig.|r",
        "|cff9900ffDie Souls schreien nach Verwandlung! DRÜCK!|r",
    }
    L.VOID_ESCALATED = {
        "|cffff0000>>> VOID METAMORPHOSIS! JETZT! SOFORT! <<<|r",
        "|cffff0000DU SITZT AUF 50 SOULS UND GUCKST ZU?! VOID META!!|r",
        "|cffff0000DAS VOID VERSCHLINGT DICH GLEICH SELBER! META!|r",
        "|cffff0000VOID META VOID META VOID META VOID META!|r",
        "|cffff0000DEINE SOULS WEINEN! TRANSFORMIER DICH ENDLICH!|r",
        "|cffff0000Jede Sekunde ohne Void Meta kostet DPS. DRÜCK. SIE.|r",
    }
    L.VOID_MIDNIGHT = {
        "|cff00ffff[Midnight] VOID META RAUS! DU HAST DIE SOULS!|r",
        "|cff00ffffMIDNIGHT + VOID META BEREIT = DRÜCK ENDLICH!|r",
        "|cff00ffffDas Void und Midnight warten auf dich. VOID META!|r",
        "|cff00ffffDein Raid stirbt und du hältst deine Souls fest?! VOID META!|r",
    }
    L.NOT_DH = "Du bist kein Demon Hunter. Addon schläft. Reroll DH."
    L.LOADED = "v1.4 Geladen! Alle 3 Specs supported. Keine Ausreden."
    L.LOADED_SPEC_HAVOC = "Spec erkannt: |cff00ff00Havoc|r - Metamorphosis wird überwacht."
    L.LOADED_SPEC_VENGEANCE = "Spec erkannt: |cff00ff00Vengeance|r - Metamorphosis wird überwacht."
    L.LOADED_SPEC_DEVOURER = "Spec erkannt: |cff9900ffDevourer|r - Void Metamorphosis wird überwacht."
    L.CMD_HINT = "Tippe |cff00ff00/meta|r für Befehle."
    L.TEST_MSG = "Testmodus - zeige Erinnerung..."
    L.MIDNIGHT_ON = "MIDNIGHT MODUS: |cff00ff00AN|r - Extra Penetranz aktiviert!"
    L.MIDNIGHT_OFF = "MIDNIGHT MODUS: |cffff0000AUS|r"
    L.MIDNIGHT_DETECTED = "|cffff0000MIDNIGHT ERKANNT!|r MAXIMALE PENETRANZ AKTIVIERT!"
    L.MIDNIGHT_READY = "|cff00ffffMIDNIGHT FIGHT! META BEREITHALTEN!|r"
    L.STATUS = "Status:"
    L.HELP_TEST = "  |cff00ff00/meta test|r - Testen ob das Addon funktioniert"
    L.HELP_MIDNIGHT = "  |cff00ff00/meta midnight|r - Midnight-Modus manuell togglen"
    L.HELP_STATUS = "  |cff00ff00/meta status|r - Aktuellen Status anzeigen"
    L.HELP_AUTO = "  Das Addon erkennt den Midnight-Encounter automatisch."
    L.HELP_HEADER = "Befehle:"
    L.ALWAYS_REMIND = "Erinnerung läuft in JEDEM Kampf. Keine Ausreden."
else
    L.NORMAL = {
        "|cffff00ffMETA IS READY! PRESS IT!|r",
        "|cffff00ffYour Meta is available. Just saying.|r",
        "|cffff00ffMeta? Meta! METAAA!|r",
        "|cffff00ffHey... your Meta is off CD...|r",
        "|cffff00ffMetamorphosis available. Any time now. Really.|r",
        "|cffff00ffPress Meta or I press you.|r",
        "|cffff00ffMeta is ready and you're pressing Chaos Strike? Seriously?|r",
        "|cffff00ffYour biggest cooldown is READY. Do something.|r",
    }
    L.ESCALATED = {
        "|cffff0000>>> METAMORPHOSIS RIGHT NOW! <<<|r",
        "|cffff0000YOU LITERALLY HAVE META AND YOU'RE NOT PRESSING IT?!|r",
        "|cffff0000I SWEAR IF YOU DON'T PRESS META RIGHT NOW...|r",
        "|cffff0000META META META META META META META|r",
        "|cffff0000WHAT ARE THOSE KEYBINDS?! META! NOW!|r",
        "|cffff0000Wanna wipe? Don't press your damn Meta then!|r",
        "|cffff0000Your DPS is a disgrace. META. NOW.|r",
        "|cffff0000Even the healer does more damage than you without Meta!|r",
    }
    L.MIDNIGHT = {
        "|cff00ffffMIDNIGHT PHASE! POP META OR GET OUT OF THE RAID!|r",
        "|cff00ffff[Midnight] BOSS ISN'T DYING BECAUSE YOU WON'T PRESS META!|r",
        "|cff00ffffAttumen is laughing at you. META. NOW.|r",
        "|cff00ffffYour Raid Lead is crying. Because of you. META!|r",
        "|cff00ffffMidnight won't wait for you, but your META is waiting for YOU!|r",
        "|cff00ffffThe horse does more DPS than you without Meta.|r",
        "|cff00ffffEveryone else popped their CDs. Except you. META!|r",
    }
    L.VOID_NORMAL = {
        "|cff9900ffYOU HAVE ENOUGH SOULS! VOID META NOW!|r",
        "|cff9900ffThe Void calls! Press Void Metamorphosis!|r",
        "|cff9900ffYour Souls are rotting! VOID META!|r",
        "|cff9900ff50 Souls collected and you're doing... nothing? VOID META!|r",
        "|cff9900ffVoid Metamorphosis is ready. The Void won't wait forever.|r",
        "|cff9900ffYour Souls are screaming for transformation! PRESS IT!|r",
    }
    L.VOID_ESCALATED = {
        "|cffff0000>>> VOID METAMORPHOSIS! NOW! IMMEDIATELY! <<<|r",
        "|cffff0000YOU'RE SITTING ON 50 SOULS AND JUST WATCHING?! VOID META!!|r",
        "|cffff0000THE VOID WILL DEVOUR YOU INSTEAD! META!|r",
        "|cffff0000VOID META VOID META VOID META VOID META!|r",
        "|cffff0000YOUR SOULS ARE CRYING! TRANSFORM ALREADY!|r",
        "|cffff0000Every second without Void Meta costs DPS. PRESS. IT.|r",
    }
    L.VOID_MIDNIGHT = {
        "|cff00ffff[Midnight] VOID META NOW! YOU HAVE THE SOULS!|r",
        "|cff00ffffMIDNIGHT + VOID META READY = PRESS IT ALREADY!|r",
        "|cff00ffffThe Void and Midnight await you. VOID META!|r",
        "|cff00ffffYour raid is dying and you're hoarding Souls?! VOID META!|r",
    }
    L.NOT_DH = "You're not a Demon Hunter. Addon sleeping. Reroll DH."
    L.LOADED = "v1.4 Loaded! All 3 specs supported. No excuses."
    L.LOADED_SPEC_HAVOC = "Spec detected: |cff00ff00Havoc|r - Tracking Metamorphosis."
    L.LOADED_SPEC_VENGEANCE = "Spec detected: |cff00ff00Vengeance|r - Tracking Metamorphosis."
    L.LOADED_SPEC_DEVOURER = "Spec detected: |cff9900ffDevourer|r - Tracking Void Metamorphosis."
    L.CMD_HINT = "Type |cff00ff00/meta|r for commands."
    L.TEST_MSG = "Test mode - showing reminder..."
    L.MIDNIGHT_ON = "MIDNIGHT MODE: |cff00ff00ON|r - Extra annoyance activated!"
    L.MIDNIGHT_OFF = "MIDNIGHT MODE: |cffff0000OFF|r"
    L.MIDNIGHT_DETECTED = "|cffff0000MIDNIGHT DETECTED!|r MAXIMUM ANNOYANCE ACTIVATED!"
    L.MIDNIGHT_READY = "|cff00ffffMIDNIGHT FIGHT! HAVE META READY!|r"
    L.STATUS = "Status:"
    L.HELP_TEST = "  |cff00ff00/meta test|r - Test if the addon works"
    L.HELP_MIDNIGHT = "  |cff00ff00/meta midnight|r - Manually toggle Midnight mode"
    L.HELP_STATUS = "  |cff00ff00/meta status|r - Show current status"
    L.HELP_AUTO = "  The addon auto-detects the Midnight encounter."
    L.HELP_HEADER = "Commands:"
    L.ALWAYS_REMIND = "Reminders active in EVERY fight. No excuses."
end

-- ============================================================
-- UI Frame Setup
-- ============================================================
local frame = CreateFrame("Frame", "MetaReminderFrame", UIParent)
frame:SetSize(500, 60)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, 200)
frame:Hide()

local bg = frame:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints()
bg:SetColorTexture(0, 0, 0, 0.7)

local text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
text:SetPoint("CENTER", frame, "CENTER", 0, 0)
text:SetFont("Fonts\\FRIZQT__.TTF", 24, "OUTLINE")
text:SetTextColor(1, 0, 1, 1)

local flashGroup = frame:CreateAnimationGroup()
local flashAlpha = flashGroup:CreateAnimation("Alpha")
flashAlpha:SetFromAlpha(1)
flashAlpha:SetToAlpha(0.2)
flashAlpha:SetDuration(0.4)
flashAlpha:SetSmoothing("IN_OUT")
flashGroup:SetLooping("BOUNCE")

-- ============================================================
-- Hilfsfunktionen
-- ============================================================
local function IsDemonHunter()
    local _, class = UnitClass("player")
    return class == "DEMONHUNTER"
end

local function SetupSpec()
    local spec = GetSpecialization()
    if spec == 1 then
        metaSpellID = META_HAVOC
        metaBuffID = META_BUFF_HAVOC
        isDevourer = false
    elseif spec == 2 then
        metaSpellID = META_VENGEANCE
        metaBuffID = META_BUFF_VENGEANCE
        isDevourer = false
    elseif spec == 3 then
        metaSpellID = META_DEVOURER
        metaBuffID = META_BUFF_DEVOURER
        isDevourer = true
    else
        metaSpellID = META_HAVOC
        metaBuffID = META_BUFF_HAVOC
        isDevourer = false
    end
end

local function PrintSpecInfo()
    local spec = GetSpecialization()
    if spec == 1 then
        print("|cffff00ff[MetaReminder]|r " .. L.LOADED_SPEC_HAVOC)
    elseif spec == 2 then
        print("|cffff00ff[MetaReminder]|r " .. L.LOADED_SPEC_VENGEANCE)
    elseif spec == 3 then
        print("|cffff00ff[MetaReminder]|r " .. L.LOADED_SPEC_DEVOURER)
    end
end

local function IsMetaReady()
    if not metaSpellID then return false end

    -- Prüfe ob Meta-Buff aktiv ist (egal welcher Spec)
    local auraData = C_UnitAuras.GetPlayerAuraBySpellID(metaBuffID)
    if auraData then return false end

    if isDevourer then
        -- Devourer: Void Meta hat keinen klassischen CD.
        -- Sie wird verfügbar wenn genug Souls da sind.
        -- C_Spell.IsSpellUsable() gibt true wenn die Bedingung erfüllt ist.
        local isUsable, notEnoughPower = C_Spell.IsSpellUsable(metaSpellID)
        return isUsable and true or false
    else
        -- Havoc / Vengeance: Klassischer Cooldown-Check
        local cdInfo = C_Spell.GetSpellCooldown(metaSpellID)
        if cdInfo and cdInfo.startTime == 0 and cdInfo.duration == 0 then
            return true
        end
        return false
    end
end

local function GetRandomMessage()
    local pool

    if isDevourer then
        -- Devourer bekommt eigene Void-Sprüche
        if isMidnightFight then
            pool = L.VOID_MIDNIGHT
        elseif escalationLevel >= ESCALATION_THRESHOLD then
            pool = L.VOID_ESCALATED
        else
            pool = L.VOID_NORMAL
        end
    else
        -- Havoc / Vengeance
        if isMidnightFight then
            pool = L.MIDNIGHT
        elseif escalationLevel >= ESCALATION_THRESHOLD then
            pool = L.ESCALATED
        else
            pool = L.NORMAL
        end
    end

    return pool[math.random(#pool)]
end

local function ShowReminder(msg)
    text:SetText(msg)
    frame:Show()
    flashGroup:Play()

    if isMidnightFight then
        print("|cff00ffff[MetaReminder - MIDNIGHT]|r " .. msg)
    elseif isDevourer then
        print("|cff9900ff[MetaReminder - VOID]|r " .. msg)
    else
        print("|cffff00ff[MetaReminder]|r " .. msg)
    end

    RaidNotice_AddMessage(RaidWarningFrame, msg, ChatTypeInfo["RAID_WARNING"])

    if escalationLevel >= ESCALATION_THRESHOLD then
        PlaySound(8959)
    else
        PlaySound(3081)
    end
end

local function HideReminder()
    frame:Hide()
    flashGroup:Stop()
    -- Eskalation wird NICHT zurückgesetzt zwischen Kämpfen!
end

-- ============================================================
-- Slash Commands
-- ============================================================
SLASH_METAREMINDER1 = "/meta"
SLASH_METAREMINDER2 = "/metareminder"
SlashCmdList["METAREMINDER"] = function(msg)
    msg = (msg or ""):lower():trim()
    if msg == "test" then
        print("|cffff00ff[MetaReminder]|r " .. L.TEST_MSG)
        ShowReminder(GetRandomMessage())
        C_Timer.After(3, HideReminder)
    elseif msg == "midnight" then
        isMidnightFight = not isMidnightFight
        if isMidnightFight then
            print("|cff00ffff[MetaReminder]|r " .. L.MIDNIGHT_ON)
        else
            print("|cff00ffff[MetaReminder]|r " .. L.MIDNIGHT_OFF)
        end
    elseif msg == "status" then
        print("|cffff00ff[MetaReminder]|r " .. L.STATUS)
        print("  Spell ID: " .. tostring(metaSpellID))
        print("  Buff ID: " .. tostring(metaBuffID))
        print("  Devourer: " .. tostring(isDevourer))
        print("  In Combat: " .. tostring(isInCombat))
        print("  Midnight: " .. tostring(isMidnightFight))
        print("  Meta ready: " .. tostring(IsMetaReady()))
        print("  Escalation: " .. tostring(escalationLevel))
        print("  Locale: " .. locale)
    else
        print("|cffff00ff[MetaReminder]|r " .. L.HELP_HEADER)
        print(L.HELP_TEST)
        print(L.HELP_MIDNIGHT)
        print(L.HELP_STATUS)
        print(L.HELP_AUTO)
        print("|cffff00ff[MetaReminder]|r " .. L.ALWAYS_REMIND)
    end
end

-- ============================================================
-- Event Handling
-- ============================================================
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:RegisterEvent("ENCOUNTER_START")
eventFrame:RegisterEvent("ENCOUNTER_END")
eventFrame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")

eventFrame:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then
        if not IsDemonHunter() then
            print("|cffff00ff[MetaReminder]|r " .. L.NOT_DH)
            eventFrame:UnregisterAllEvents()
            return
        end
        SetupSpec()
        print("|cffff00ff[MetaReminder]|r " .. L.LOADED)
        PrintSpecInfo()
        print("|cffff00ff[MetaReminder]|r " .. L.CMD_HINT)

    elseif event == "PLAYER_SPECIALIZATION_CHANGED" then
        SetupSpec()
        PrintSpecInfo()

    elseif event == "PLAYER_REGEN_DISABLED" then
        isInCombat = true
        lastReminderTime = 0

    elseif event == "PLAYER_REGEN_ENABLED" then
        isInCombat = false
        isMidnightFight = false
        HideReminder()

    elseif event == "ENCOUNTER_START" then
        local encounterID, encounterName = ...
        local name_lower = encounterName and encounterName:lower() or ""
        if encounterID == 1835
           or name_lower:find("midnight")
           or name_lower:find("attumen")
           or name_lower:find("mitternacht") then
            isMidnightFight = true
            print("|cff00ffff[MetaReminder]|r " .. L.MIDNIGHT_DETECTED)
            RaidNotice_AddMessage(RaidWarningFrame, L.MIDNIGHT_READY, ChatTypeInfo["RAID_WARNING"])
            PlaySound(8959)
        end

    elseif event == "ENCOUNTER_END" then
        isMidnightFight = false
        HideReminder()
    end
end)

-- ============================================================
-- OnUpdate Loop - Nervt IMMER im Kampf, alle 3 Specs
-- ============================================================
local updateFrame = CreateFrame("Frame")
updateFrame:SetScript("OnUpdate", function(self, elapsed)
    if not isInCombat or not metaSpellID then return end

    local now = GetTime()
    local interval = isMidnightFight and MIDNIGHT_INTERVAL or REMINDER_INTERVAL

    if (now - lastReminderTime) < interval then return end

    if IsMetaReady() then
        escalationLevel = math.min(escalationLevel + 1, MAX_ESCALATION)
        lastReminderTime = now
        ShowReminder(GetRandomMessage())
    else
        if frame:IsShown() then
            HideReminder()
        end
    end
end)

-- ============================================================
-- Keine Ausreden. Keine Gnade. Drück deine Meta.
-- Egal ob Fel, Void oder Defensiv. DRÜCK SIE.
-- ============================================================
