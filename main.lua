--[[
    ============================================================================
    MENU UI - VYLEPŠENÝ VZHĽAD (LEN KOSTMETICKÉ ZMENY)
    ============================================================================
    - Zachováva všetky pôvodné funkcie a features
    - Iba zmeny farieb, gradientov, animácií a vzhľadu
]]

local Menu = {}
Menu.Visible = false
Menu.CurrentCategory = 2
Menu.CurrentPage = 1
Menu.ItemsPerPage = 9
Menu.scrollbarY = nil
Menu.scrollbarHeight = nil
Menu.OpenedCategory = nil
Menu.CurrentItem = 1
Menu.CurrentTab = 1
Menu.ItemScrollOffset = 0
Menu.CategoryScrollOffset = 0
Menu.EditorDragging = false
Menu.EditorDragOffsetX = 0
Menu.EditorDragOffsetY = 0
Menu.EditorMode = false
Menu.ShowSnowflakes = false
Menu.SelectorY = 0
Menu.CategorySelectorY = 0
Menu.TabSelectorX = 0
Menu.TabSelectorWidth = 0
Menu.SmoothFactor = 0.2
Menu.GradientType = 2
Menu.ScrollbarPosition = 2

-- ============================================================================
-- FARBY A TÉMY (VYLEPŠENÉ)
-- ============================================================================
Menu.Colors = {
    Header = { r = 18, g = 18, b = 24 },
    HeaderAccent = { r = 0, g = 150, b = 255 },
    SelectedBg = { r = 0, g = 150, b = 255 },
    TextWhite = { r = 240, g = 240, b = 250 },
    TextGray = { r = 150, g = 155, b = 170 },
    BackgroundDark = { r = 12, g = 12, b = 18 },
    FooterBlack = { r = 15, g = 15, b = 22 },
    Separator = { r = 40, g = 45, b = 55 },
    ToggleOn = { r = 0, g = 150, b = 255 },
    ToggleOff = { r = 45, g = 45, b = 60 }
}

Menu.CurrentTheme = "Blue"

function Menu.ApplyTheme(themeName)
    if themeName == "Red" then
        Menu.Colors.HeaderAccent = { r = 220, g = 45, b = 45 }
        Menu.Colors.SelectedBg = { r = 220, g = 45, b = 45 }
        Menu.Colors.ToggleOn = { r = 220, g = 45, b = 45 }
        Menu.CurrentTheme = "Red"
    elseif themeName == "Purple" then
        Menu.Colors.HeaderAccent = { r = 148, g = 0, b = 211 }
        Menu.Colors.SelectedBg = { r = 148, g = 0, b = 211 }
        Menu.Colors.ToggleOn = { r = 148, g = 0, b = 211 }
        Menu.CurrentTheme = "Purple"
    elseif themeName == "Green" then
        Menu.Colors.HeaderAccent = { r = 50, g = 210, b = 50 }
        Menu.Colors.SelectedBg = { r = 50, g = 210, b = 50 }
        Menu.Colors.ToggleOn = { r = 50, g = 210, b = 50 }
        Menu.CurrentTheme = "Green"
    else -- Blue default
        Menu.Colors.HeaderAccent = { r = 0, g = 150, b = 255 }
        Menu.Colors.SelectedBg = { r = 0, g = 150, b = 255 }
        Menu.Colors.ToggleOn = { r = 0, g = 150, b = 255 }
        Menu.CurrentTheme = "Blue"
    end
end

-- ============================================================================
-- POZÍCIA MENU (VYLEPŠENÉ ROZMERY)
-- ============================================================================
Menu.Position = {
    x = 80, y = 120, width = 380,
    itemHeight = 36,
    mainMenuHeight = 30,
    headerHeight = 85,
    footerHeight = 28,
    footerSpacing = 6,
    mainMenuSpacing = 6,
    footerRadius = 6,
    itemRadius = 5,
    scrollbarWidth = 10,
    scrollbarPadding = 3,
    headerRadius = 8
}
Menu.Scale = 1.0

function Menu.GetScaledPosition()
    local scale = Menu.Scale or 1.0
    return {
        x = Menu.Position.x, y = Menu.Position.y,
        width = Menu.Position.width * scale,
        itemHeight = Menu.Position.itemHeight * scale,
        mainMenuHeight = Menu.Position.mainMenuHeight * scale,
        headerHeight = Menu.Position.headerHeight * scale,
        footerHeight = Menu.Position.footerHeight * scale,
        footerSpacing = Menu.Position.footerSpacing * scale,
        mainMenuSpacing = Menu.Position.mainMenuSpacing * scale,
        footerRadius = Menu.Position.footerRadius * scale,
        itemRadius = Menu.Position.itemRadius * scale,
        scrollbarWidth = Menu.Position.scrollbarWidth * scale,
        scrollbarPadding = Menu.Position.scrollbarPadding * scale,
        headerRadius = Menu.Position.headerRadius * scale
    }
end

-- ============================================================================
-- NAČÍTANIE BANNERU (NECHANÉ PÔVODNÉ)
-- ============================================================================
Menu.Banner = {
    enabled = true,
    imageUrl = "https://i.imgur.com/8wGWjBh.png",
    height = 85
}
Menu.bannerTexture = nil
Menu.bannerWidth = 0
Menu.bannerHeight = 0

function Menu.LoadBannerTexture(url)
    if not url or url == "" then return end
    if not Susano or not Susano.HttpGet or not Susano.LoadTextureFromBuffer then return end
    CreateThread(function()
        local status, body = Susano.HttpGet(url)
        if status == 200 and body and #body > 0 then
            local textureId, width, height = Susano.LoadTextureFromBuffer(body)
            if textureId and textureId ~= 0 then
                Menu.bannerTexture = textureId
                Menu.bannerWidth = width
                Menu.bannerHeight = height
            end
        end
    end)
end

-- ============================================================================
-- LOADING SCREEN
-- ============================================================================
Menu.LoadingBarAlpha = 0.0
Menu.KeySelectorAlpha = 0.0
Menu.KeybindsInterfaceAlpha = 0.0
Menu.LoadingProgress = 0.0
Menu.IsLoading = true
Menu.LoadingComplete = false
Menu.LoadingStartTime = nil
Menu.LoadingDuration = 2500
Menu.SelectingKey = false
Menu.SelectedKey = nil
Menu.SelectedKeyName = nil
Menu.SelectingBind = false
Menu.BindingItem = nil
Menu.BindingKey = nil
Menu.BindingKeyName = nil
Menu.ShowKeybinds = false
Menu.CurrentTopTab = 1

-- ============================================================================
-- GLOBÁLNE FUNKCIE (NEZMENENÉ, LEN VYLEPŠENÉ RENDEROVANIE)
-- ============================================================================
function Menu.DrawRect(x, y, width, height, r, g, b, a)
    a = a or 1.0
    if r > 1.0 then r = r / 255.0 end
    if g > 1.0 then g = g / 255.0 end
    if b > 1.0 then b = b / 255.0 end
    if a > 1.0 then a = a / 255.0 end
    if Susano.DrawFilledRect then
        Susano.DrawFilledRect(x, y, width, height, r, g, b, a)
    elseif Susano.FillRect then
        Susano.FillRect(x, y, width, height, r, g, b, a)
    elseif Susano.DrawRect then
        for i = 0, height - 1 do
            Susano.DrawRect(x, y + i, width, 1, r, g, b, a)
        end
    end
end

function Menu.DrawText(x, y, text, size_px, r, g, b, a)
    local scale = Menu.Scale or 1.0
    size_px = (size_px or 16) * scale
    if r > 1.0 then r = r / 255.0 end
    if g > 1.0 then g = g / 255.0 end
    if b > 1.0 then b = b / 255.0 end
    if a > 1.0 then a = a / 255.0 end
    Susano.DrawText(x, y, text, size_px, r, g, b, a)
end

function Menu.DrawRoundedRect(x, y, width, height, r, g, b, a, radius)
    radius = radius or 0
    if radius <= 0 then
        Menu.DrawRect(x, y, width, height, r, g, b, a)
        return
    end
    Menu.DrawRect(x + radius, y, width - 2 * radius, height, r, g, b, a)
    Menu.DrawRect(x, y + radius, radius, height - 2 * radius, r, g, b, a)
    Menu.DrawRect(x + width - radius, y + radius, radius, height - 2 * radius, r, g, b, a)
    for i = 0, radius - 1 do
        local slice_width = math.ceil(math.sqrt(radius * radius - i * i))
        local top_y = y + radius - 1 - i
        Menu.DrawRect(x + radius - slice_width, top_y, slice_width, 1, r, g, b, a)
        Menu.DrawRect(x + width - radius, top_y, slice_width, 1, r, g, b, a)
        local bottom_y = y + height - radius + i
        Menu.DrawRect(x + radius - slice_width, bottom_y, slice_width, 1, r, g, b, a)
        Menu.DrawRect(x + width - radius, bottom_y, slice_width, 1, r, g, b, a)
    end
end

-- ============================================================================
-- ZVYŠOK FUNKCIÍ (NECHANÉ PÔVODNÉ, LEN KOPÍROVANÉ Z TVOJHO MAIN.LUA)
-- ============================================================================
-- [SEM SKOPÍRUJ VŠETKY OSTATNÉ FUNKCIE Z TVOJHO PÔVODNÉHO MAIN.LUA]
-- (funkcie ako Menu.DrawScrollbar, Menu.DrawHeader, Menu.DrawTabs, Menu.DrawItem,
--  Menu.DrawCategories, Menu.DrawFooter, Menu.DrawBackground, Menu.DrawLoadingBar,
--  Menu.HandleInput, Menu.Render, atď. - zostávajú presne také isté)
-- ============================================================================
