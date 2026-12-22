---@diagnostic disable: duplicate-set-field

local frameMock = require("TestHarness.FrameMock")

local playerWidth, playerHeight = 100, 50
local petHeight = 25
local groupSize = 5
local containerLeft, containerTop = 30, 900

---@type Addon
local addon
local wow
local provider
local raid
local container
local groups
local players
local ungrouped
local env
local attributes
local snippets
local isHorizontal
local framesPerLine
local supportsSpacing

local M = {}

-- only what the game's restricted environment offers, so a snippet that reaches for more fails here
local function createRestrictedEnvironment()
    attributes = { FriendlySortEnabled = true }
    env = {
        ipairs = ipairs,
        pairs = pairs,
        type = type,
        tonumber = tonumber,
        math = math,
        format = string.format,
        strmatch = string.match,
        strfind = string.find,
        strlower = string.lower,
        gsub = string.gsub,
        newtable = function()
            return {}
        end,
        UnitHasVehicleUI = function(unit)
            return wow.State.VehicleUnit == unit
        end,
    }
    env._G = env
    env.self = {
        GetAttribute = function(_, name)
            return attributes[name]
        end,
        SetAttribute = function(_, name, value)
            attributes[name] = value
        end,
        CallMethod = function(_, name, message, level)
            assert(name ~= "Log" or level < env.LogLevel.Error, message)
        end,
        RunAttribute = function(_, name, ...)
            local chunk = assert(loadstring(assert(snippets[name], name), name))
            return setfenv(chunk, env)(...)
        end,
    }

    env.self:RunAttribute("Init")
end

local function sortOutOfCombat()
    return addon.Modules.Sorting.Secure.NoCombat:TrySort(provider)
end

local function sortInCombat()
    local spacing = addon.DB.Options.Spacing.Raid

    attributes.RaidSpacingHorizontal = spacing.Horizontal
    attributes.RaidSpacingVertical = spacing.Vertical
    attributes.KeepPetsInGroup = addon.DB.Options.Sorting.Miscellaneous.KeepPetsInGroup

    env.FriendlyUnits = {}
    for i = 1, 40 do
        env.FriendlyUnits[i] = "raid" .. i
    end
    env.FriendlyUnits[41] = "player"
    -- the game lists a tank's targets straight after the tank
    table.insert(env.FriendlyUnits, 2, "raid1target")
    table.insert(env.FriendlyUnits, 3, "raid1targettarget")

    env.Provider = { Name = "Test" }
    env.Container = {
        Frame = container,
        Type = raid.Type,
        LayoutType = raid.LayoutType,
        VisibleOnly = true,
        SupportsSpacing = supportsSpacing,
        SupportsPetsInGroup = raid.SupportsPetsInGroup,
        IsGrouped = raid:IsGrouped(),
        IsHorizontalLayout = isHorizontal,
        FramesPerLine = framesPerLine,
    }

    local method = raid:IsGrouped() and "TrySortContainerGroups" or "TrySortContainer"
    return env.self:RunAttribute(method, "Container", "Provider")
end

local sorters = { OutOfCombat = sortOutOfCombat, InCombat = sortInCombat }

local function newFrame(name, unit, parent, height)
    local frame = frameMock:New("Frame", name, parent)
    frame.unit = unit
    frame:SetAttribute("unit", unit)
    frame:SetSize(playerWidth, height)
    -- the game only allows anchoring to the parent when the frame isn't explicitly protected
    frame.IsProtected = function()
        return true, false
    end
    return frame
end

---Lays out groups the way the raid container does, with the ungrouped frames in a block after the last one.
---@param sizes number[] number of players in each group
---@param units string[] units of the ungrouped frames
---@param groupsPerLine number?
local function layout(sizes, units, groupsPerLine)
    groupsPerLine = groupsPerLine or 8
    container.State.Children = {}
    groups, players, ungrouped = {}, {}, {}

    local groupWidth = isHorizontal and playerWidth * groupSize or playerWidth
    local groupHeight = isHorizontal and playerHeight or playerHeight * groupSize

    local function groupOffset(i)
        local line = math.floor((i - 1) / groupsPerLine)
        local across = (i - 1) % groupsPerLine

        if isHorizontal then
            return line * groupWidth, -across * groupHeight
        end

        return across * groupWidth, -line * groupHeight
    end

    for i, size in ipairs(sizes) do
        local group = frameMock:New("Frame", "CompactRaidGroup" .. i, container)
        group:SetSize(groupWidth, groupHeight)
        group:SetPoint("TOPLEFT", container, "TOPLEFT", groupOffset(i))
        group.IsProtected = container.IsProtected
        -- the mock answers unknown fields with a function
        group.unit = false
        groups[i] = group

        for j = 1, size do
            local index = (i - 1) * groupSize + j
            local player = newFrame("CompactRaidGroup" .. i .. "Member" .. j, "raid" .. index, group, playerHeight)
            local offset = j - 1
            player:SetPoint("TOPLEFT", group, "TOPLEFT", isHorizontal and offset * playerWidth or 0, isHorizontal and 0 or -offset * playerHeight)
            players[index] = player
        end
    end

    local x, y = groupOffset(#sizes)
    for i, unit in ipairs(units) do
        local frame = newFrame("CompactRaidFrame" .. i, unit, container, unit:match("^raid%d+$") and playerHeight or petHeight)
        frame:SetPoint("TOPLEFT", container, "TOPLEFT", isHorizontal and x + (i - 1) * playerWidth or x + groupWidth, isHorizontal and y - groupHeight or y - (i - 1) * petHeight)
        ungrouped[i] = frame
        ungrouped[unit] = frame
    end
end

---Puts main tank frames before the first group, which is where the raid container has them.
local function placeMainTankFrames()
    ungrouped.raid1:SetPoint("TOPLEFT", container, "TOPLEFT", -playerWidth, 0)
    ungrouped.raid1target:SetPoint("TOPLEFT", container, "TOPLEFT", -playerWidth, -playerHeight)
end

local function setSpacing(horizontal, vertical)
    addon.DB.Options.Spacing.Raid.Horizontal = horizontal
    addon.DB.Options.Spacing.Raid.Vertical = vertical
end

local function setOption(enabled)
    addon.DB.Options.Sorting.Miscellaneous.KeepPetsInGroup = enabled
end

---Asserts a frame's position relative to the top left of the raid container.
local function assertAt(frame, x, y, message)
    assertEquals({ frame:GetLeft() - containerLeft, frame:GetTop() - containerTop }, { x, y }, message)
end

local function positions()
    local result = {}

    for _, set in ipairs({ groups, players, ungrouped }) do
        for _, frame in pairs(set) do
            result[frame:GetName()] = { frame:GetLeft(), frame:GetTop() }
        end
    end

    return result
end

---Runs a test against both the in-combat and out of combat sorting code.
local function forEachSorter(callback)
    for name, sort in pairs(sorters) do
        callback(sort, name)
    end
end

function M:setup()
    local addonFactory = require("TestHarness.AddonFactory")
    local providerFactory = require("TestHarness.ProviderFactory")
    local original = rawget(frameMock, "SetAttributeNoHandler")

    snippets = {}
    -- the mock frame ignores this call, so record the snippets as the addon loads them
    frameMock.SetAttributeNoHandler = function(_, name, value)
        snippets[name] = value
    end

    local ok, err = pcall(function()
        addon = addonFactory:Create()
        addon.Modules:Init()
    end)
    frameMock.SetAttributeNoHandler = original
    assert(ok, err)

    wow = addon.WoW.Api
    wow.IsInGroup = function()
        return true
    end
    wow.IsInRaid = function()
        return true
    end
    wow.UnitExists = function(unit)
        return string.match(unit, "^raid%d+$") ~= nil or string.match(unit, "^raidpet%d+$") ~= nil
    end

    provider = providerFactory:Create()
    addon.Providers.All[#addon.Providers.All + 1] = provider
    raid = provider.State.Containers[2]
    provider.State.Containers = { raid }

    container = raid.Frame
    container:SetSize(2000, 1000)
    container.State.Position = { Left = containerLeft, Top = containerTop, Right = containerLeft + 2000, Bottom = containerTop - 1000 }
    container.IsProtected = function()
        return true, false
    end

    isHorizontal = false
    framesPerLine = groupSize
    supportsSpacing = true
    raid.VisibleOnly = true
    raid.SupportsPetsInGroup = true
    raid.IsGrouped = function()
        return true
    end
    raid.IsHorizontalLayout = function()
        return isHorizontal
    end
    raid.FramesPerLine = function()
        return framesPerLine
    end

    local world = addon.DB.Options.Sorting.World
    world.Enabled = true
    world.PlayerSortMode = nil
    world.GroupSortMode = "Group"
    world.Reverse = false

    setSpacing(0, 0)
    setOption(true)
    createRestrictedEnvironment()
end

function M:teardown()
    addon = nil
end

function M:test_option_is_off_by_default()
    assertEquals(addon.Configuration.DbDefaults.Options.Sorting.Miscellaneous.KeepPetsInGroup, false)
end

function M:test_only_the_blizzard_raid_container_opts_in()
    local optedIn = {}

    for _, item in ipairs(addon.Providers.All) do
        for _, candidate in ipairs(item ~= provider and item:Containers() or {}) do
            if candidate.SupportsPetsInGroup then
                optedIn[#optedIn + 1] = { item:Name(), candidate.Type }
            end
        end
    end

    assertEquals(optedIn, { { "Blizzard", addon.WoW.Frame.ContainerType.Raid } })
end

function M:test_snippets_avoid_what_the_restricted_environment_rejects()
    for name, snippet in pairs(snippets) do
        if type(snippet) == "string" and snippet:find("\n", 1, true) then
            assert(loadstring(snippet, name))
            assert(not snippet:find("function", 1, true), name)
            assert(not snippet:find("[{}]"), name)
        end
    end
end

function M:test_pets_are_untouched_when_off()
    setOption(false)

    forEachSorter(function(sort, name)
        layout({ 5, 3 }, { "raidpet1", "raidpet6" })
        local before = positions()

        sort()

        assertEquals(positions(), before, name)
    end)
end

function M:test_pets_are_untouched_when_the_container_has_not_opted_in()
    raid.SupportsPetsInGroup = nil

    forEachSorter(function(sort, name)
        layout({ 5, 3 }, { "raidpet1", "raidpet6" })
        local before = positions()

        sort()

        assertEquals(positions(), before, name)
    end)
end

function M:test_vertical_groups_without_spacing()
    forEachSorter(function(sort, name)
        layout({ 5, 3 }, { "raidpet7", "raidpet1", "raidpet6" })

        assertEquals(sort(), true, name)

        assertAt(ungrouped.raidpet1, 0, -250, name)
        assertAt(ungrouped.raidpet6, 100, -150, name)
        assertAt(ungrouped.raidpet7, 100, -175, name)
    end)
end

function M:test_vertical_groups_with_spacing()
    setSpacing(10, 4)

    forEachSorter(function(sort, name)
        layout({ 5, 3 }, { "raidpet7", "raidpet1", "raidpet6", "raidpet8" })

        assertEquals(sort(), true, name)

        assertAt(groups[2], 110, 0, name)
        assertAt(ungrouped.raidpet1, 0, -5 * 54, name)
        assertAt(ungrouped.raidpet6, 110, -3 * 54, name)
        assertAt(ungrouped.raidpet7, 110, -3 * 54 - 25, name)
        assertAt(ungrouped.raidpet8, 110, -4 * 54, name)
    end)
end

function M:test_horizontal_groups_without_spacing()
    isHorizontal = true

    forEachSorter(function(sort, name)
        layout({ 5, 3 }, { "raidpet7", "raidpet1", "raidpet6" })

        assertEquals(sort(), true, name)

        assertAt(ungrouped.raidpet1, 500, 0, name)
        assertAt(ungrouped.raidpet6, 300, -50, name)
        assertAt(ungrouped.raidpet7, 300, -75, name)
    end)
end

function M:test_horizontal_groups_with_spacing()
    isHorizontal = true
    setSpacing(10, 4)

    forEachSorter(function(sort, name)
        layout({ 5, 3 }, { "raidpet7", "raidpet1", "raidpet6", "raidpet8" })

        assertEquals(sort(), true, name)

        assertAt(groups[2], 0, -54, name)
        assertAt(ungrouped.raidpet1, 550, 0, name)
        assertAt(ungrouped.raidpet6, 330, -54, name)
        assertAt(ungrouped.raidpet7, 330, -79, name)
        assertAt(ungrouped.raidpet8, 440, -54, name)
    end)
end

function M:test_many_pets_do_not_wrap_on_to_the_next_group()
    forEachSorter(function(sort, name)
        local units = {}
        for i = 1, 14 do
            units[i] = i % 2 == 0 and "raidpet1" or "raidpet2"
        end

        layout({ 5, 5 }, units)
        sort()

        for _, pet in ipairs(ungrouped) do
            assertEquals(pet:GetLeft(), containerLeft, name)
        end
    end)
end

function M:test_group_with_one_player()
    forEachSorter(function(sort, name)
        layout({ 5, 1 }, { "raidpet6" })

        assertEquals(sort(), true, name)

        assertAt(ungrouped.raidpet6, 100, -50, name)
    end)
end

function M:test_orphan_pets_close_the_gap_and_stay_ungrouped()
    forEachSorter(function(sort, name)
        layout({ 5, 3 }, { "raidpet1", "raidpet30", "raidpet31" })

        sort()

        assertAt(ungrouped.raidpet1, 0, -250, name)
        assertAt(ungrouped.raidpet30, 200, 0, name)
        assertAt(ungrouped.raidpet31, 200, -25, name)
    end)
end

function M:test_orphan_pets_leave_main_tank_frames_in_place()
    for _, horizontal in ipairs({ true, false }) do
        isHorizontal = horizontal

        forEachSorter(function(sort, name)
            layout({ 5, 3 }, { "raid1", "raid1target", "raidpet1", "raidpet30" })
            placeMainTankFrames()

            sort()

            assertAt(ungrouped.raid1, -100, 0, name)
            assertAt(ungrouped.raid1target, -100, -50, name)
            assertAt(ungrouped.raidpet30, horizontal and 0 or 200, horizontal and -100 or 0, name)
        end)
    end
end

function M:test_orphan_pets_do_not_cover_frames_in_the_ungrouped_block()
    for _, horizontal in ipairs({ true, false }) do
        isHorizontal = horizontal

        forEachSorter(function(sort, name)
            layout({ 5, 3 }, { "raid1", "raidpet1", "raidpet30" })

            sort()

            assertAt(ungrouped.raid1, horizontal and 0 or 200, horizontal and -100 or 0, name)
            assertAt(ungrouped.raidpet30, horizontal and 0 or 300, horizontal and -150 or 0, name)
            assertEquals(sort(), false, name)
        end)
    end
end

function M:test_main_tank_frames_are_not_treated_as_pets()
    forEachSorter(function(sort, name)
        layout({ 5, 3 }, { "raid1", "raid1target", "raidpet1target", "raidpet1" })
        local before = positions()

        sort()

        assertAt(ungrouped.raidpet1, 0, -250, name)
        for i = 1, 3 do
            local frame = ungrouped[i]
            assertEquals({ frame:GetLeft(), frame:GetTop() }, before[frame:GetName()], name)
        end
    end)
end

function M:test_sorting_again_moves_nothing()
    for _, horizontal in ipairs({ true, false }) do
        for _, spacing in ipairs({ 0, 7 }) do
            isHorizontal = horizontal
            setSpacing(spacing, spacing)

            forEachSorter(function(sort, name)
                layout({ 5, 5, 5, 2 }, { "raidpet1", "raidpet6", "raidpet17", "raidpet30" }, 2)

                assertEquals(sort(), true, name)
                local before = positions()

                assertEquals(sort(), false, name)
                assertEquals(sort(), false, name)
                assertEquals(positions(), before, name)
            end)
        end
    end
end

function M:test_both_sorters_agree()
    for _, horizontal in ipairs({ true, false }) do
        for _, spacing in ipairs({ 0, 7 }) do
            isHorizontal = horizontal
            setSpacing(spacing, spacing + 3)
            local results = {}

            forEachSorter(function(sort, name)
                layout({ 5, 4, 5, 2 }, { "raidpet3", "raidpet1", "raidpet2", "raidpet12", "raidpet30" }, 2)
                sort()
                results[name] = positions()
            end)

            assertEquals(results.InCombat, results.OutOfCombat)
        end
    end
end

function M:test_second_line_makes_room_for_pets_and_moves_back_when_they_leave()
    for _, horizontal in ipairs({ true, false }) do
        isHorizontal = horizontal

        forEachSorter(function(sort, name)
            layout({ 5, 5, 5, 5 }, { "raidpet1", "raidpet2", "raidpet3" }, 2)

            sort()

            -- three pets take two columns, or the height of three pets
            if horizontal then
                assertAt(groups[3], 700, 0, name)
                assertAt(groups[4], 700, -50, name)
            else
                assertAt(groups[3], 0, -325, name)
                assertAt(groups[4], 100, -325, name)
            end

            for _, pet in ipairs(ungrouped) do
                pet:Hide()
            end

            sort()

            assertAt(groups[3], horizontal and 500 or 0, horizontal and 0 or -250, name)
            assertAt(groups[4], horizontal and 500 or 100, horizontal and -50 or -250, name)
        end)
    end
end

function M:test_second_line_starts_right_below_the_pets()
    for _, spacing in ipairs({ 0, 10 }) do
        for _, pets in ipairs({ { "raidpet1" }, { "raidpet1", "raidpet2", "raidpet3" } }) do
            setSpacing(spacing, spacing)
            -- the last block of pets is only as tall as the pets in it
            local petsHeight = #pets == 1 and petHeight or (playerHeight + spacing + petHeight)

            forEachSorter(function(sort, name)
                layout({ 5, 5, 5 }, pets, 2)

                sort()

                local petsBottom = -(playerHeight + spacing) * groupSize - petsHeight
                assertEquals(ungrouped[pets[#pets]]:GetBottom() - containerTop, petsBottom, name)
                assertAt(groups[3], 0, petsBottom - spacing, name)
                assertEquals(sort(), false, name)
            end)
        end
    end
end

function M:test_short_groups_do_not_push_the_second_line()
    forEachSorter(function(sort, name)
        layout({ 3, 3, 5 }, { "raidpet1" }, 2)

        sort()

        assertAt(ungrouped.raidpet1, 0, -150, name)
        assertAt(groups[3], 0, -250, name)
    end)
end

function M:test_turning_the_option_off_puts_everything_back_once()
    layout({ 5, 5, 5, 5 }, { "raidpet1", "raidpet12", "raid1", "raid1target" }, 2)
    placeMainTankFrames()
    local before = positions()
    sortOutOfCombat()

    setOption(false)

    assertEquals(sortOutOfCombat(), true)
    assertAt(groups[3], 0, -250)
    assertAt(ungrouped.raidpet1, 200, -250)
    assertAt(ungrouped.raidpet12, 200, -275)
    assertEquals(positions(), before)

    -- from here on the ungrouped frames are left alone again
    ungrouped.raidpet1:AdjustPointsOffset(500, 0)
    assertEquals(sortOutOfCombat(), false)
end

function M:test_nothing_is_put_back_late_after_the_option_is_turned_off()
    local isGrouped = true
    raid.IsGrouped = function()
        return isGrouped
    end

    local firstSorts = {
        Combined = function()
            isGrouped = false
            sortOutOfCombat()
            isGrouped = true
        end,
        NoGroups = function()
            container.State.Children = {}
            sortOutOfCombat()
        end,
        Hidden = function()
            container:Hide()
            sortOutOfCombat()
            container:Show()
        end,
    }

    for name, firstSort in pairs(firstSorts) do
        setOption(true)
        layout({ 5, 3 }, { "raidpet1", "raidpet6" })
        assertEquals(sortOutOfCombat(), true, name)

        setOption(false)
        firstSort()

        layout({ 5, 3 }, { "raidpet1", "raidpet6" })
        ungrouped.raidpet1:AdjustPointsOffset(500, 0)
        assertEquals(sortOutOfCombat(), false, name)
    end
end

function M:test_own_pet_is_matched_when_the_tokens_differ()
    wow.UnitIsUnit = function(left, right)
        return left == right or (left == "raid7" and right == "player") or (left == "player" and right == "raid7")
    end
    attributes.PlayerRaidUnit = "raid7"

    forEachSorter(function(sort, name)
        layout({ 5, 3 }, { "pet" })

        sort()

        assertAt(ungrouped.pet, 100, -150, name)

        layout({ 5, 3 }, { "raidpet7" })
        players[7].unit = "player"
        players[7]:SetAttribute("unit", "player")

        sort()

        assertAt(ungrouped.raidpet7, 100, -150, name)
    end)
end

function M:test_secret_unit_comparison_leaves_other_pets_working()
    wow.UnitIsUnit = function()
        return "SECRET"
    end
    layout({ 5, 3 }, { "raidpet1" })

    sortOutOfCombat()

    assertAt(ungrouped.raidpet1, 0, -250)
end

function M:test_vehicles_keep_every_frame_in_place()
    -- the client swaps the unit attributes, but the unit field stays the same
    for _, petToken in ipairs({ "raidpet2", "raid2" }) do
        forEachSorter(function(sort, name)
            wow.State.VehicleUnit = "raid2"
            layout({ 5, 3 }, { "raid2target", "raidpet2", "raidpet6" })
            players[2]:SetAttribute("unit", "raidpet2")
            ungrouped.raidpet2:SetAttribute("unit", petToken)

            sort()

            assertAt(players[2], 0, -50, name)
            assertAt(ungrouped.raidpet2, 0, -250, name)
            assertAt(ungrouped.raidpet6, 100, -150, name)
        end)
    end
end

function M:test_main_tank_in_a_vehicle_is_not_treated_as_a_pet()
    forEachSorter(function(sort, name)
        wow.State.VehicleUnit = "raid1"
        layout({ 5, 3 }, { "raid1", "raidpet1" })
        players[1]:SetAttribute("unit", "raidpet1")
        ungrouped.raid1:SetAttribute("unit", "raidpet1")

        sort()

        assertAt(ungrouped.raid1, 200, 0, name)
        assertAt(ungrouped.raidpet1, 0, -250, name)
    end)
end

function M:test_settings_reach_the_secure_environment()
    assertEquals(snippets.KeepPetsInGroup, false)

    local loaded = {}
    for _, frame in ipairs(wow.State.Frames) do
        frame.SetAttributeNoHandler = function(_, name, value)
            loaded[name] = value
        end
    end

    wow.UnitIsUnit = function(left, right)
        return left == right or (left == "raid7" and right == "player")
    end

    local events = addon.WoW.Events
    raid.InCombatSortingRequired = true
    addon.Scheduling.Scheduler:ProcessEvent(events.PLAYER_ENTERING_WORLD)
    wow.FireEvent(events.PLAYER_REGEN_DISABLED)

    assertEquals(loaded.TestContainer1SupportsPetsInGroup, true)
    assertEquals(loaded.PlayerRaidUnit, "raid7")
end

---Lays out a combined raid container, with each frame identified by its unit.
local function combinedLayout(units)
    container.State.Children = {}
    groups, players, ungrouped = {}, {}, {}
    raid.IsGrouped = function()
        return false
    end

    for i, unit in ipairs(units) do
        ungrouped[unit] = newFrame("CompactRaidFrame" .. i, unit, container, unit:match("^raid%d+$") and playerHeight or petHeight)
    end
end

function M:test_combined_layout_puts_a_pet_below_the_column_of_its_owner()
    forEachSorter(function(sort, name)
        combinedLayout({ "raid1", "raid2", "raid3", "raid4", "raid5", "raid6", "raidpet2" })

        assertEquals(sort(), true, name)

        for i = 1, 5 do
            assertAt(ungrouped["raid" .. i], 0, -(i - 1) * 50, name)
        end
        assertAt(ungrouped.raidpet2, 0, -250, name)
        assertAt(ungrouped.raid6, 100, 0, name)
        assertEquals(sort(), false, name)
    end)
end

function M:test_combined_layout_places_pets_and_sorting_again_moves_nothing()
    local units = { "raid1", "raid2", "raid3", "raid4", "raid5", "raid6", "raid7", "raidpet30", "raidpet7", "raidpet5", "raidpet3", "raidpet1" }

    for _, horizontal in ipairs({ true, false }) do
        for _, spacing in ipairs({ -1, 0, 10 }) do
            isHorizontal = horizontal
            setSpacing(spacing, spacing)
            local width, height = playerWidth + spacing, playerHeight + spacing

            forEachSorter(function(sort, name)
                combinedLayout(units)
                sort()

                for i = 1, 7 do
                    local line, slot = math.floor((i - 1) / 5), (i - 1) % 5
                    assertAt(ungrouped["raid" .. i], (horizontal and slot or line) * width, -(horizontal and line or slot) * height, name)
                end

                if horizontal then
                    assertAt(ungrouped.raidpet1, 5 * width, 0, name)
                    assertAt(ungrouped.raidpet3, 5 * width, -25, name)
                    assertAt(ungrouped.raidpet5, 6 * width, 0, name)
                    assertAt(ungrouped.raidpet7, 2 * width, -height, name)
                    assertAt(ungrouped.raidpet30, 2 * width, -height - 25, name)
                else
                    assertAt(ungrouped.raidpet1, 0, -5 * height, name)
                    assertAt(ungrouped.raidpet3, 0, -5 * height - 25, name)
                    assertAt(ungrouped.raidpet5, 0, -6 * height, name)
                    assertAt(ungrouped.raidpet7, width, -2 * height, name)
                    assertAt(ungrouped.raidpet30, width, -2 * height - 25, name)
                end

                local before = positions()
                assertEquals(sort(), false, name)
                assertEquals(positions(), before, name)
            end)
        end
    end
end

function M:test_combined_layout_without_a_line_limit_puts_pets_last()
    framesPerLine = nil

    forEachSorter(function(sort, name)
        combinedLayout({ "raid1", "raid2", "raid3", "raid4", "raid5", "raid6", "raidpet6", "raidpet1" })

        sort()

        assertAt(ungrouped.raid6, 0, -250, name)
        assertAt(ungrouped.raidpet1, 0, -300, name)
        assertAt(ungrouped.raidpet6, 0, -325, name)
    end)
end

function M:test_combined_layout_with_only_pets_keeps_them_all()
    forEachSorter(function(sort, name)
        combinedLayout({ "raidpet1", "raidpet2", "raidpet3" })

        sort()

        assertAt(ungrouped.raidpet1, 0, 0, name)
        assertAt(ungrouped.raidpet2, 0, -25, name)
        assertAt(ungrouped.raidpet3, 0, -50, name)
    end)
end

function M:test_combined_layout_keeps_target_frames_with_the_players()
    for _, horizontal in ipairs({ true, false }) do
        isHorizontal = horizontal
        framesPerLine = 2

        forEachSorter(function(sort, name)
            combinedLayout({ "raid1", "raid1target", "raid1targettarget", "raid2", "raid3", "raidpet1", "raidpet3" })
            sort()

            assertAt(ungrouped.raid1, 0, 0, name)
            assertAt(ungrouped.raid1target, horizontal and 100 or 0, horizontal and 0 or -50, name)
            assertAt(ungrouped.raid1targettarget, horizontal and 100 or 0, horizontal and -25 or -75, name)
            assertAt(ungrouped.raidpet1, horizontal and 200 or 0, horizontal and 0 or -100, name)
            assertAt(ungrouped.raid2, horizontal and 0 or 100, horizontal and -50 or 0, name)
            assertAt(ungrouped.raid3, 100, -50, name)
            assertAt(ungrouped.raidpet3, horizontal and 200 or 100, horizontal and -50 or -100, name)
        end)
    end
end

function M:test_combined_layout_does_not_read_stacked_target_frames_as_a_new_row()
    isHorizontal = true

    forEachSorter(function(sort, name)
        combinedLayout({ "raid1", "raid1target", "raid1targettarget", "raidpet1", "raidpet30", "raidpet31" })
        sort()

        assertAt(ungrouped.raidpet1, 200, 0, name)
        assertAt(ungrouped.raidpet30, 200, -25, name)
        assertAt(ungrouped.raidpet31, 300, 0, name)
    end)
end

function M:test_combined_layout_does_not_give_a_tanks_target_the_players_pet()
    wow.UnitIsUnit = function(left, right)
        return left == right or (right == "player" and (left == "raid2" or left == "raid1target"))
    end
    framesPerLine = 2

    combinedLayout({ "raid1", "raid1target", "raid2", "raid3", "raidpet2" })
    sortOutOfCombat()

    assertEquals(ungrouped.raidpet2:GetLeft(), ungrouped.raid2:GetLeft())
    assert(ungrouped.raid2:GetLeft() > ungrouped.raid1target:GetLeft())
end

function M:test_combined_layout_returns_to_the_normal_order_when_turned_off()
    local units = { "raid1", "raid2", "raid3", "raid4", "raid5", "raid6", "raidpet2", "raidpet6" }

    forEachSorter(function(sort, name)
        setOption(false)
        combinedLayout(units)
        sort()
        local normal = positions()
        assertAt(ungrouped.raidpet2, 100, -50, name)
        assertAt(ungrouped.raidpet6, 100, -75, name)

        setOption(true)
        assertEquals(sort(), true, name)
        assertAt(ungrouped.raidpet2, 0, -250, name)

        setOption(false)
        assertEquals(sort(), true, name)
        assertEquals(positions(), normal, name)
    end)
end

function M:test_secure_sort_leaves_no_player_lists_behind()
    layout({ 5, 3 }, {})
    sortInCombat()
    assertEquals(env.PlayersByGroup, nil)

    container.State.Children = {}
    sortInCombat()
    assertEquals(env.PlayersByGroup, nil)

    layout({ 5, 3 }, {})
    supportsSpacing = false
    sortInCombat()
    assertEquals(env.PlayersByGroup, nil)
end

function M:test_checkbox_saves_the_option_sorts_and_updates_the_secure_environment()
    addon.Locale:Init()
    addon.DB.Options.Sorting.Method = addon.Configuration.SortingMethod.Secure
    setOption(false)

    local runs = 0
    addon.Modules.Run = function()
        runs = runs + 1
    end

    local loaded = {}
    for _, frame in ipairs(wow.State.Frames) do
        if frame:GetAttribute("_onstate-framesort-run") then
            frame.SetAttributeNoHandler = function(_, name, value)
                loaded[name] = value
            end
        end
    end

    addon.Configuration.Panels.Miscellaneous:Build(frameMock:New("Frame", "Parent"))

    local checkbox
    for _, frame in ipairs(wow.State.Frames) do
        if frame.Type == "CheckButton" and frame.State.Text == " " .. addon.Locale.Current["Keep pets in their group"] then
            checkbox = frame
        end
    end
    assert(checkbox)

    checkbox.GetChecked = function()
        return true
    end
    for _, hook in ipairs(checkbox.State.ScriptHooks) do
        if hook.Event == "OnClick" then
            hook.Callback(checkbox)
        end
    end

    assertEquals(addon.DB.Options.Sorting.Miscellaneous.KeepPetsInGroup, true)
    assertEquals(runs, 1)
    assertEquals(loaded.KeepPetsInGroup, true)
end

return M
