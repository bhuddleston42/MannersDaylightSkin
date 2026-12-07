-- A prompt look for Manners. Manners owns the button, its contents and actions.
-- Use the look registry already shared with Manners' optional UI modules.
-- Reading the context does not load, register or enable My Buffs.
local provider = _G.MannersAPI
local ns = provider and type(provider.ModuleContext) == "function" and provider:ModuleContext("mybuffs")
if not ns or not ns.Prompt or type(ns.Prompt.ApplyStyleNow) ~= "function"
    or type(ns.Prompt.ApplyStyle) ~= "function" or type(provider.GetProfile) ~= "function"
    or not ns.Looks or type(ns.Looks.Get) ~= "function" then
    print("Manners Daylight Skin: this version of Manners has no compatible prompt renderer.")
    return
end
local look = {key = "daylight", name = "Daylight", paintedOnly = true}

local function api()
    return _G.DaylightUI and _G.DaylightUI.API
end

local function panel(art)
    local frame = CreateFrame("Frame", nil, art)
    frame:SetFrameLevel(math.max(0, art:GetFrameLevel() - 1))
    frame:EnableMouse(false)
    local base = frame:CreateTexture(nil, "BACKGROUND")
    base:SetAllPoints()
    base:SetColorTexture(0.08, 0.08, 0.09, 0.92)
    frame.fallback = base
    return frame
end

local function skin(frame, theme)
    frame.fallback:SetShown(not theme or not theme.Skin)
    if theme and theme.Skin then theme.Skin(frame, { window = true }) end
end

function look:Build(kit)
    self.kit = kit
    self.panel = panel(kit.art)
    self.panel:SetAllPoints(kit.art)
    self.list = panel(kit.art)
    self.list:Hide()
    self.mark = kit.art:CreateTexture(nil, "BORDER")
    self.mark:SetPoint("TOPLEFT", kit.art, "TOPLEFT", 2, -1)
    self.mark:SetPoint("TOPRIGHT", kit.art, "TOPRIGHT", -2, -1)
    self.mark:SetHeight(2)
    self.rim = kit.art:CreateTexture(nil, "BORDER")
    self.rim:SetPoint("TOPLEFT", kit.icon, "TOPLEFT", -1, 1)
    self.rim:SetPoint("BOTTOMRIGHT", kit.icon, "BOTTOMRIGHT", 1, -1)
    self.highlight = kit.art:CreateTexture(nil, "BACKGROUND")
    self.highlight:SetPoint("TOPLEFT", kit.art, "TOPLEFT", 2, -3)
    self.highlight:SetPoint("BOTTOMRIGHT", kit.art, "BOTTOMRIGHT", -2, 2)
    self.highlight:Hide()
    self.chip = kit.art:CreateTexture(nil, "BORDER")
    self.chip:SetPoint("TOPLEFT", kit.count, "TOPLEFT", -4, 2)
    self.chip:SetPoint("BOTTOMRIGHT", kit.count, "BOTTOMRIGHT", 4, -2)
    self.chip:Hide()
    self.queueIcons = {}
    for i = 1, #kit.rows do
        local icon = self.list:CreateTexture(nil, "ARTWORK")
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        icon:SetPoint("RIGHT", kit.rows[i], "LEFT", -5, 0)
        icon:Hide()
        self.queueIcons[i] = icon
    end
end

function look:Apply(p)
    local kit, theme = self.kit, api()
    self.active = true
    if theme and theme.On and not self.listening then
        self.listening = true
        theme.On("StyleChanged", function()
            if self.active then ns.Prompt:ApplyStyle() end
        end)
    end
    self.pitch = p.fontSize + 7
    self.panel:Show()
    skin(self.panel, theme)
    skin(self.list, theme)
    self.list:Hide()
    self.listCount = nil
    self.mark:Show()
    local r, g, b = 0.45, 0.72, 0.92
    if theme and theme.Accent then r, g, b = theme.Accent() end
    self.mark:SetColorTexture(1, 1, 1)
    if theme and theme.PaintAccent then theme.PaintAccent(self.mark, 0.9)
    else self.mark:SetColorTexture(r, g, b, 0.9) end
    self.rim:SetColorTexture(r, g, b, 0.72)
    self.rim:SetShown(p.showIcon)
    self.highlight:SetColorTexture(r, g, b, 0.10)
    self.chip:SetColorTexture(r, g, b, 0.20)
    self.showIcon = p.showIcon
    local size = math.max(1, math.min(p.iconSize, p.height - 10, p.width - 46))
    kit.icon:ClearAllPoints()
    kit.icon:SetPoint("LEFT", kit.art, "LEFT", 6, -1)
    kit.icon:SetSize(size, size)
    kit.icon:SetShown(p.showIcon)
    if kit.cooldown then
        kit.cooldown:ClearAllPoints()
        kit.cooldown:SetAllPoints(kit.icon)
    end
    kit.count:ClearAllPoints()
    kit.count:SetPoint("RIGHT", kit.art, "RIGHT", -9, -1)
    self.queueInset = p.showIcon and (p.fontSize + 13) or 9
    for i, row in ipairs(kit.rows) do
        local width = math.max(1, p.width - self.queueInset - 9)
        row:SetWidth(width)
        kit.fit.room[row] = width
        self.queueIcons[i]:SetSize(p.fontSize, p.fontSize)
    end
    self.lineGap = math.ceil((p.fontSize - 2) / 2)
    return p.showIcon and size + 14 or 9, math.max(27, p.fontSize * 2 + 4)
end

function look:Styled()
    local kit, theme = self.kit, api()
    if not theme then return end
    local path = theme.Font and theme.Font()
    local colors = theme.Colors and theme.Colors() or {}
    if path then kit.fit.path = path end
    local function style(text, color)
        local _, size, flags = text:GetFont()
        if path and size then text:SetFont(path, size, flags) end
        if color then text:SetTextColor(color[1], color[2], color[3], 1) end
    end
    style(kit.name, colors.VALUE)
    style(kit.sub, colors.LABEL)
    style(kit.count, colors.TITLE)
    for _, row in ipairs(kit.rows) do style(row, colors.TEXT) end
end

function look:PlaceLines(right)
    local k = self.kit
    local left = k.fit.left or k.fit.textX
    if k.fit.twoLine then
        k.name:SetPoint("LEFT", k.art, "LEFT", left, self.lineGap)
        k.sub:SetPoint("LEFT", k.art, "LEFT", left, -self.lineGap - 2)
        k.sub:SetPoint("RIGHT", k.art, "RIGHT", -right, -self.lineGap - 2)
    else
        k.name:SetPoint("LEFT", k.art, "LEFT", left, 0)
    end
    k.name:SetPoint("RIGHT", k.art, "RIGHT", -right, k.fit.twoLine and self.lineGap or 0)
end

function look:PaintQueue(rows, count, above)
    -- The queue can replace a spell without changing its length or position.
    for i, icon in ipairs(self.queueIcons) do
        local row = i <= count and rows and rows[i]
        local texture = self.showIcon and row and row.text ~= "" and row.icon or nil
        if texture ~= icon.spellTexture then
            icon.spellTexture = texture
            icon:SetTexture(texture)
            icon:SetShown(texture ~= nil)
        end
    end
    if count == self.listCount and above == self.above then return end
    self.listCount, self.above = count, above
    self.list:SetShown(count > 0)
    if count == 0 then return end
    local k = self.kit
    local edge, anchor = above and "BOTTOM" or "TOP", above and "TOP" or "BOTTOM"
    self.list:ClearAllPoints()
    self.list:SetPoint(edge .. "LEFT", k.art, anchor .. "LEFT", 1, above and 1 or -1)
    self.list:SetPoint(edge .. "RIGHT", k.art, anchor .. "RIGHT", -1, above and 1 or -1)
    self.list:SetHeight(count * self.pitch + 6)
    if not InCombatLockdown() then skin(self.list, api()) end
    -- Manners arms clickable queue rows only when anchored to its own art.
    local top = above and (count * self.pitch + 7) or -1
    for i = 1, count do
        local row = k.rows[i]
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", k.art, anchor .. "LEFT", self.queueInset, top - 5 - (i - 1) * self.pitch)
    end
end

function look:Chip(on)
    self.kit.count:SetShown(on)
    self.chip:SetShown(on)
    return on
end

function look:PaintOutcome(_, lead, sub)
    self.kit.SetLine(self.kit.name, lead or "")
    self.kit.SetLine(self.kit.sub, sub or "")
end

function look:Hide()
    self.active = false
    self.panel:Hide()
    self.list:Hide()
    self.mark:Hide()
    self.rim:Hide()
    self.chip:Hide()
    self.highlight:Hide()
    self.kit.count:Show()
end

-- The shell stays still. Manners handles ordinary text, combat dimming and cooldowns.
local function idle() end
function look:Hover(on)
    self.highlight:SetShown(on and self.active)
end
look.Fitted, look.PaintReason, look.ClearOutcome = idle, idle, idle
look.Attention, look.StopAttention, look.Flourish, look.StopFlourishes = idle, idle, idle, idle
look.Combat = idle

-- Substitute only the main prompt's look during its layout call. Manners
-- retains its saved style, class picks, gallery and other modules' lookups.
local prompt, looks = ns.Prompt, ns.Looks
local applyStyleNow, getLook = prompt.ApplyStyleNow, looks.Get
local renderingStyle
function looks.Get(key)
    if renderingStyle and key == renderingStyle then return look end
    return getLook(key)
end

function prompt:ApplyStyleNow(...)
    local profile = provider:GetProfile()
    local previous = renderingStyle
    renderingStyle = profile and profile.prompt and (profile.prompt.style or "glass")
    local ok, result = pcall(applyStyleNow, self, ...)
    renderingStyle = previous
    if not ok then error(result, 0) end
    return result
end

-- Manners can already have a visible prompt on a late load. Its ordinary
-- startup and combat deferral handle an unbuilt or locked prompt.
local profile = provider:GetProfile()
if profile and profile.prompt then prompt:ApplyStyle() end
