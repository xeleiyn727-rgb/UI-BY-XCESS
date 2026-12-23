-- Place a ModuleScript named main next to this LocalScript in StarterPlayerScripts.
local Valen = require(script.Parent:WaitForChild("main"))

-- Edit this example to build your own interface. Settings is automatic.
local window = Valen:CreateWindow({
    Title = "VALEN HUB",
    Subtitle = "by valen_vct",
    Badge = "by valen_vct",
    Logo = "", -- Roblox image ID or rbxassetid://... ; empty = butterfly
    Theme = "Valen",
    Transparency = 0.23,
    Themes = {
        ["Blueberry"] = {
            Primary = Color3.fromRGB(70, 55, 182),
            Accent = Color3.fromRGB(127, 134, 255),
        },
    },
})

local player = window:AddTab({ Title = "Player", Icon = "Player" })
-- Optional. Remove this call to hide the banner and reclaim its space.
player:AddBanner({
    Title = "VALEN HUB",
    Description = "VALEN HUB  •  Player tools and utilities",
})
local group = player:AddSection("Controls")
local choice = group:AddDropdown({
    Title = "Mode", Description = "เลือกรูปแบบ", Values = {"Classic", "Studio", "Focus"},
    Default = "Classic", Callback = function(value) print("Mode", value) end,
})
local amount = group:AddSlider({
    Title = "Volume", Description = "ปรับค่าตัวเลข", Min = 0, Max = 100,
    Step = 1, Default = 50, Suffix = "%", Callback = function(value) print("Volume", value) end,
})
local enabled = group:AddToggle({
    Title = "Notifications", Description = "แสดงการแจ้งเตือน", Default = true,
    Callback = function(on) print("Notifications", on) end,
})
group:AddButton({
    Title = "Preview", Description = "แสดงค่าปัจจุบัน", Icon = "Info",
    Callback = function()
        local message = choice:GetValue() .. "  •  " .. amount:GetValue() .. "%"
        if enabled:GetValue() then window:Notify("Preview", message) else print(message) end
    end,
})
local second = window:AddTab({Title = "Tools", Icon = "Explorer"})
second:AddSection("Tools"):AddButton({
    Title = "Reset values", Description = "คืนค่าเริ่มต้น", Icon = "Check",
    Callback = function()
        choice:SetValue("Classic")
        amount:SetValue(50)
        enabled:SetValue(true)
        player:Select()
    end,
})
