local appName, app = ...;
app.CHARACTER_DATA = {};
app.ALTS = {};

-- determine game flavor
local BUILD = select(4, GetBuildInfo());
app.FOREVER = BUILD >= 16001 and BUILD < 20000;

-- helper code for event handlers
local frame = CreateFrame("Frame");
local handlers = {};

function app:OnEvent(event, fn)
    if not handlers[event] then
        handlers[event] = {};
        frame:RegisterEvent(event);
    end

    table.insert(handlers[event], fn);
end

frame:SetScript("OnEvent", function(self, event, ...)
    if handlers[event] then
        for _, handler in ipairs(handlers[event]) do
            handler(...)
        end
    end
end)

-- initialization
app:OnEvent("PLAYER_LOGIN", function(...)
    -- Determines the player's region and loads that data
    local flavor = app.FOREVER and "Forever" or "Retail"
    local region = GetCVar('portal');
    local fn = app["Load" .. flavor .. region];
    if fn then
        print("Data for Azeroth: Loading data for " .. flavor .. " " .. region);
        fn();

        fn = app["Load" .. flavor .. "Max"];
        fn();
    else
        -- TODO what should we do if the CVar doesn't work right?
        print("Data for Azeroth: Could not find player's region " .. flavor .. " " .. region);
    end

    local myguid = UnitGUID("player");
    if app.FOREVER then
        -- Forever works based on full name instead of GUID
        local first, last = UnitName("player");
        myguid = (first or "") .. " " .. (last or "");
    end
    if myguid and not issecretvalue(myguid) then
        -- If the current character is found, track it as main in a saved variable
        if app.CHARACTER_DATA[myguid:gsub("Player%-", "")] then
            DFA_MAIN = myguid;
        end

        -- setup alts lookup table
        if DFA_MAIN then
            app.ALTS[myguid] = DFA_MAIN;
        end
    end
end)
