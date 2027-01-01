local M = {}

local UI_BACKGROUND = "#151822"

local palettes = {
  phosphor = {
    backgrounds = {
      black = "#151822", background = "#1B1F2A", surface = "#22283A",
      elevated = "#2A2F44", overlay = "#30384F", selection = "#3A4057",
      border = "#414458",
    },
    neutrals = {
      fg = "#C6CAD8",
      comment = "#62677F", doc = "#7B8098", disabled = "#777D99",
      line_nr = "#62677F",
    },
    -- Every luminous hue belongs to the Phosphor spectrum.
    family = {
      green = {
        signature = "#B8E49B", bright = "#D7E9C3", mid = "#91DF79",
        dim = "#789B78", muted = "#536B5B",
      },
      cyan = { sage = "#83D9D0" },
      blue = { blue = "#8DBCF0" },
      violet = { lavender = "#BDA7F2" },
      rose = { red = "#E58D91" },
      amber = { accent = "#F2AD72", search = "#F2AD72" },
      yellow = { accent_bright = "#E8D58E", string = "#E8D58E" },
    },
  },
  mono = {
    black = "#080c09", fg = "#a6c5a8", bright = "#e0f0df",
    mid = "#82a78a", dim = "#587360", muted = "#354b3c",
    accent = "#c1d5c2", accent_bright = "#eff8ee",
    string = "#9db8a1", red = "#c9827b",
  },
  amber = {
    black = "#100c07", fg = "#d6a45d", bright = "#f2cf91",
    mid = "#b88748", dim = "#80633c", muted = "#51402b",
    accent = "#9fbd78", accent_bright = "#c5e39a",
    string = "#c9ae7a", red = "#d97968",
  },
  oxide = {
    black = "#090e0d", fg = "#83b5a3", bright = "#b4d8c4",
    mid = "#628f7c", dim = "#496b61", muted = "#2d4943",
    accent = "#c58b67", accent_bright = "#e0ad83",
    string = "#a5b994", red = "#cf7770",
  },
}

local function set_groups(groups)
  for group, spec in pairs(groups) do
    vim.api.nvim_set_hl(0, group, spec)
  end
end

function M.setup(style)
  local source = palettes[style]
  if not source then
    error("minmax.nvim: unknown variant '" .. tostring(style) .. "'")
  end

  -- Resolve the nested Phosphor spectrum into semantic highlight roles.
  local p = source
  if source.family then
    p = {}
    for key, value in pairs(source.backgrounds) do p[key] = value end
    for key, value in pairs(source.neutrals) do p[key] = value end
    for _, hue in pairs(source.family) do
      for role, color in pairs(hue) do p[role] = color end
    end
  end

  -- Every variant shares one UI background. Variant palettes only change color.
  local background = UI_BACKGROUND
  local surface = background
  local elevated = background
  local selection = p.selection or "NONE"
  local border = p.border or p.muted
  local comment = p.comment or p.dim
  local doc = p.doc or p.dim
  local disabled = p.disabled or p.dim
  local line_nr = p.line_nr or p.dim
  local sage = p.sage or p.mid
  local lavender = p.lavender or p.fg
  local search = p.search or p.accent_bright
  local signature = p.signature or p.mid or p.fg

  -- Telescope owns several independent highlight groups. Define every panel
  -- explicitly so it cannot fall back to plugin defaults or terminal colors.
  local telescope_groups = {
    TelescopeNormal = { fg = p.fg, bg = background },
    TelescopeBorder = { fg = border, bg = background },
    TelescopeTitle = { fg = p.accent, bg = background, bold = true },
    TelescopePromptNormal = { fg = p.fg, bg = background },
    TelescopePromptBorder = { fg = border, bg = background },
    TelescopePromptTitle = { fg = p.accent, bg = background, bold = true },
    TelescopePromptPrefix = { fg = p.accent, bg = background, bold = true },
    TelescopePromptCounter = { fg = disabled, bg = background },
    TelescopeResultsNormal = { fg = p.fg, bg = background },
    TelescopeResultsBorder = { fg = border, bg = background },
    TelescopeResultsTitle = { fg = p.accent, bg = background, bold = true },
    TelescopePreviewNormal = { fg = p.fg, bg = background },
    TelescopePreviewBorder = { fg = border, bg = background },
    TelescopePreviewTitle = { fg = p.accent, bg = background, bold = true },
    TelescopeSelection = { fg = p.bright, bg = selection, bold = true, reverse = not p.selection },
    TelescopeSelectionCaret = { fg = p.mid, bg = selection, bold = true, reverse = not p.selection },
    TelescopeMultiSelection = { fg = p.accent, bg = background },
    TelescopeMatching = { fg = p.accent_bright, bg = background, bold = true },
    TelescopePreviewLine = { fg = p.fg, bg = selection },
    TelescopePreviewMatch = { fg = p.accent_bright, bg = background, bold = true },
  }

  vim.opt.background = "dark"
  vim.g.colors_name = "minmax-" .. style

  set_groups({
    -- Core editor
    Normal = { fg = p.fg, bg = background },
    NormalNC = { fg = p.fg, bg = background },
    NormalFloat = { fg = p.fg, bg = elevated },
    EndOfBuffer = { fg = p.muted },
    SignColumn = { fg = p.fg, bg = background },
    FoldColumn = { fg = disabled, bg = background },
    Folded = { fg = disabled, bg = surface, italic = true },
    LineNr = { fg = line_nr },
    CursorLine = { bg = "NONE" },
    CursorLineNr = { fg = p.bright, bold = true },
    Cursor = { fg = p.black, bg = p.bright },
    lCursor = { fg = p.black, bg = p.bright },
    ColorColumn = { bg = "NONE" },
    NonText = { fg = p.muted },
    Whitespace = { fg = p.muted },
    SpecialKey = { fg = disabled },
    Conceal = { fg = disabled },
    WinSeparator = { fg = border, bg = "NONE" },
    VertSplit = { fg = border, bg = "NONE" },

    -- Selection, search and navigation
    Visual = { fg = p.bright, bg = selection, reverse = not p.selection },
    VisualNOS = { fg = p.bright, bg = selection, reverse = not p.selection },
    Search = { fg = search, bg = "NONE", underline = true },
    IncSearch = { fg = p.black, bg = p.accent_bright, bold = true },
    CurSearch = { fg = p.black, bg = p.accent_bright, bold = true },
    Substitute = { fg = p.black, bg = p.accent_bright },
    MatchParen = { fg = p.bright, bg = "NONE", underline = true, bold = true },

    -- Floating windows and completion
    FloatBorder = { fg = border, bg = background },
    FloatTitle = { fg = p.accent, bg = elevated, bold = true },
    FloatFooter = { fg = disabled, bg = elevated },
    Pmenu = { fg = p.fg, bg = surface },
    PmenuSel = { fg = p.bright, bg = selection, bold = true, reverse = not p.selection },
    PmenuSbar = { bg = surface },
    PmenuThumb = { bg = p.mid },
    PmenuKind = { fg = sage, bg = surface },
    PmenuKindSel = { fg = p.bright, bg = "NONE", reverse = true },
    PmenuExtra = { fg = disabled, bg = surface },
    PmenuExtraSel = { fg = p.bright, bg = "NONE", reverse = true },
    WildMenu = { fg = p.black, bg = p.bright, bold = true },
    Question = { fg = p.accent, bold = true },
    MoreMsg = { fg = p.mid, bold = true },
    ModeMsg = { fg = p.bright, bold = true },
    MsgArea = { fg = p.fg },
    MsgSeparator = { fg = p.muted },
    Title = { fg = p.bright, bold = true },
    Directory = { fg = p.bright, bold = true },

    -- Traditional syntax groups
    Comment = { fg = comment, italic = true },
    Constant = { fg = p.accent },
    String = { fg = p.string },
    Character = { fg = p.string },
    Number = { fg = p.accent },
    Boolean = { fg = p.accent_bright, bold = true },
    Float = { fg = p.accent },
    Identifier = { fg = p.fg },
    Function = { fg = p.mid, bold = true },
    Statement = { fg = lavender, bold = true },
    Conditional = { fg = lavender, bold = true },
    Repeat = { fg = lavender, bold = true },
    Label = { fg = p.mid, bold = true },
    Operator = { fg = p.accent },
    Keyword = { fg = lavender, bold = true },
    Exception = { fg = p.red, bold = true },
    Type = { fg = sage, bold = true },
    StorageClass = { fg = signature, bold = true },
    Structure = { fg = sage, bold = true },
    Typedef = { fg = sage, bold = true },
    PreProc = { fg = p.mid, bold = true },
    Include = { fg = p.accent, bold = true },
    Define = { fg = p.mid, bold = true },
    Macro = { fg = p.accent, bold = true },
    PreCondit = { fg = p.mid, bold = true },
    Special = { fg = p.accent },
    SpecialChar = { fg = p.accent_bright },
    Tag = { fg = p.mid, bold = true },
    Delimiter = { fg = p.mid },
    Underlined = { fg = p.bright, underline = true },
    Bold = { fg = p.bright, bold = true },
    Italic = { italic = true },
    Ignore = { fg = disabled },
    Todo = { fg = p.black, bg = p.accent, bold = true },

    -- Man pages
    manHeader = { fg = p.bright, bold = true },
    manSectionHeading = { fg = p.mid, bold = true },
    manSubHeading = { fg = p.accent, bold = true },
    manOptionDesc = { fg = p.accent_bright, bold = true },
    manReference = { fg = p.dim, underline = true },
    manUnderline = { fg = p.bright, underline = true },
    manBold = { fg = p.bright, bold = true },
    manItalic = { fg = p.fg, italic = true },
    manCFuncDefinition = { fg = p.bright, bold = true },

    -- Diagnostics
    DiagnosticError = { fg = p.red },
    DiagnosticWarn = { fg = p.accent },
    DiagnosticInfo = { fg = p.mid },
    DiagnosticHint = { fg = p.dim },
    DiagnosticOk = { fg = signature },
    DiagnosticVirtualTextError = { fg = p.red },
    DiagnosticVirtualTextWarn = { fg = p.accent },
    DiagnosticVirtualTextInfo = { fg = p.mid },
    DiagnosticVirtualTextHint = { fg = p.dim },
    DiagnosticUnderlineError = { undercurl = true, sp = p.red },
    DiagnosticUnderlineWarn = { undercurl = true, sp = p.accent },
    DiagnosticUnderlineInfo = { undercurl = true, sp = p.mid },
    DiagnosticUnderlineHint = { undercurl = true, sp = p.dim },
    DiagnosticFloatingError = { fg = p.red },
    DiagnosticFloatingWarn = { fg = p.accent },
    DiagnosticFloatingInfo = { fg = p.mid },
    DiagnosticFloatingHint = { fg = p.dim },
    Error = { fg = p.red, bold = true },
    ErrorMsg = { fg = p.red, bold = true },
    WarningMsg = { fg = p.accent, bold = true },

    -- LSP
    LspReferenceText = { bg = "NONE", underline = true },
    LspReferenceRead = { bg = "NONE", underline = true },
    LspReferenceWrite = { fg = p.bright, bg = "NONE", underline = true, bold = true },
    LspInlayHint = { fg = p.dim, italic = true },
    LspCodeLens = { fg = p.dim, italic = true },
    LspSignatureActiveParameter = { fg = p.bright, bold = true },

    -- Diff and version control
    DiffAdd = { fg = signature, bg = "NONE" },
    DiffChange = { fg = p.accent, bg = "NONE" },
    DiffDelete = { fg = p.red, bg = "NONE" },
    DiffText = { fg = p.accent_bright, bg = "NONE", underline = true },
    Added = { fg = signature },
    Changed = { fg = p.accent },
    Removed = { fg = p.red },
    GitSignsAdd = { fg = p.mid },
    GitSignsChange = { fg = p.accent },
    GitSignsDelete = { fg = p.red },

    -- Status and tab lines
    StatusLine = { fg = p.fg, bg = surface },
    StatusLineNC = { fg = disabled, bg = surface },
    lualine_c_normal = { fg = p.fg, bg = background },
    lualine_x_normal = { fg = p.fg, bg = background },
    TabLine = { fg = p.dim, bg = "NONE" },
    TabLineFill = { bg = "NONE" },
    TabLineSel = { fg = p.bright, bg = "NONE", bold = true, underline = true },
    WinBar = { fg = p.fg, bg = "NONE" },
    WinBarNC = { fg = p.dim, bg = "NONE" },

    -- Common plugin integrations
    NeoTreeDirectoryIcon = { fg = p.mid },
    NeoTreeDirectoryName = { fg = p.bright },
    NeoTreeGitAdded = { fg = p.mid },
    NeoTreeGitModified = { fg = p.accent },
    NeoTreeGitDeleted = { fg = p.red },
    WhichKey = { fg = p.bright, bold = true },
    WhichKeyGroup = { fg = p.mid, bold = true },
    WhichKeyDesc = { fg = p.fg },
    WhichKeySeparator = { fg = p.dim, bg = background, underline = false, undercurl = false },
    WhichKeyValue = { fg = p.dim, bg = background, underline = false, undercurl = false },
    WhichKeyIcon = { fg = p.mid, bg = background, underline = false, undercurl = false },
    WhichKeyIconAzure = { fg = p.mid, bg = background, underline = false, undercurl = false },
    WhichKeyIconBlue = { fg = p.mid, bg = background, underline = false, undercurl = false },
    WhichKeyIconCyan = { fg = p.mid, bg = background, underline = false, undercurl = false },
    WhichKeyIconGreen = { fg = p.mid, bg = background, underline = false, undercurl = false },
    WhichKeyIconGrey = { fg = p.dim, bg = background, underline = false, undercurl = false },
    WhichKeyIconOrange = { fg = p.accent, bg = background, underline = false, undercurl = false },
    WhichKeyIconPurple = { fg = p.mid, bg = background, underline = false, undercurl = false },
    WhichKeyIconRed = { fg = p.red, bg = background, underline = false, undercurl = false },
    WhichKeyIconYellow = { fg = p.accent_bright, bg = background, underline = false, undercurl = false },
    MiniStatuslineModeNormal = { fg = p.black, bg = p.mid, bold = true },
    MiniStatuslineModeInsert = { fg = p.black, bg = p.bright, bold = true },
    MiniStatuslineModeVisual = { fg = p.black, bg = p.accent, bold = true },
    MiniStatuslineModeCommand = { fg = p.black, bg = p.accent_bright, bold = true },
    MiniStatuslineModeOther = { fg = p.black, bg = p.mid, bold = true },
    MiniFilesNormal = { fg = p.fg, bg = background },
    MiniFilesTitle = { fg = p.dim, bg = background },
    MiniFilesTitleFocused = { fg = p.accent, bg = background, bold = true },
    MiniFilesBorder = { fg = border, bg = background },
    MiniFilesCursorLine = { fg = p.bright, bg = selection, bold = true },
  })

  -- Plugin integrations live in MinMax, never in consumer dotfiles.
  -- Keep every ordinary UI surface on the shared background.
  local plugin_groups = {
    -- Neovim UI fallbacks and completion.
    FloatFooter = { fg = disabled, bg = background },
    WinBar = { fg = p.fg, bg = background },
    WinBarNC = { fg = disabled, bg = background },
    PmenuKind = { fg = sage, bg = background },
    PmenuKindSel = { fg = p.bright, bg = background, bold = true },
    PmenuExtra = { fg = disabled, bg = background },
    PmenuExtraSel = { fg = p.bright, bg = background, bold = true },

    -- Which-Key.
    WhichKeyNormal = { fg = p.fg, bg = background },
    WhichKeyBorder = { fg = border, bg = background },
    WhichKeyTitle = { fg = p.accent, bg = background, bold = true },
    WhichKeySeparator = { fg = disabled, bg = background },
    WhichKeyValue = { fg = disabled, bg = background },
    WhichKeyIcon = { fg = p.mid, bg = background },
    WhichKeyIconAzure = { fg = p.mid, bg = background },
    WhichKeyIconBlue = { fg = p.blue or p.mid, bg = background },
    WhichKeyIconCyan = { fg = sage, bg = background },
    WhichKeyIconGreen = { fg = p.mid, bg = background },
    WhichKeyIconGrey = { fg = disabled, bg = background },
    WhichKeyIconOrange = { fg = p.accent, bg = background },
    WhichKeyIconPurple = { fg = lavender, bg = background },
    WhichKeyIconRed = { fg = p.red, bg = background },
    WhichKeyIconYellow = { fg = p.accent_bright, bg = background },

    -- Mini.nvim and MiniIcons.
    MiniFilesFile = { fg = p.fg, bg = background },
    MiniFilesDirectory = { fg = p.mid, bg = background },
    MiniNotifyNormal = { fg = p.fg, bg = background },
    MiniNotifyBorder = { fg = border, bg = background },
    MiniNotifyTitle = { fg = p.accent, bg = background, bold = true },
    MiniIndentscopeSymbol = { fg = p.muted },
    MiniIndentscopeSymbolOff = { fg = disabled },
    MiniIconsAzure = { fg = sage },
    MiniIconsBlue = { fg = p.blue or p.mid },
    MiniIconsCyan = { fg = sage },
    MiniIconsGreen = { fg = p.mid },
    MiniIconsGrey = { fg = disabled },
    MiniIconsOrange = { fg = p.accent },
    MiniIconsPurple = { fg = lavender },
    MiniIconsRed = { fg = p.red },
    MiniIconsYellow = { fg = p.accent_bright },

    -- Completion and documentation.
    CmpPmenu = { fg = p.fg, bg = background },
    CmpSel = { fg = p.bright, bg = selection, bold = true },
    CmpBorder = { fg = border, bg = background },
    CmpDoc = { fg = p.fg, bg = background },
    CmpDocBorder = { fg = border, bg = background },
    CmpItemAbbr = { fg = p.fg, bg = background },
    CmpItemAbbrMatch = { fg = p.accent_bright, bg = background, bold = true },
    CmpItemAbbrMatchFuzzy = { fg = p.accent, bg = background, bold = true },
    CmpItemKind = { fg = sage, bg = background },
    CmpItemMenu = { fg = disabled, bg = background },

    -- Blink.cmp completion, documentation, and signature popups.
    BlinkCmpMenu = { fg = p.fg, bg = background },
    BlinkCmpMenuSelection = { fg = p.bright, bg = selection, bold = true },
    BlinkCmpDoc = { fg = p.fg, bg = background },
    BlinkCmpDocSeparator = { fg = border, bg = background },
    BlinkCmpDocCursorLine = { fg = p.bright, bg = selection },
    BlinkCmpSignatureHelp = { fg = p.fg, bg = background },
    BlinkCmpSignatureHelpActiveParameter = { fg = p.bright, bg = selection, bold = true },

    -- Trouble, Dressing, and debugger.
    TroubleNormal = { fg = p.fg, bg = background },
    TroubleNormalNC = { fg = p.fg, bg = background },
    TroubleCount = { fg = p.mid, bg = background },
    TroubleCode = { fg = comment, bg = background },
    TroubleSource = { fg = disabled, bg = background },
    TroubleText = { fg = p.fg, bg = background },
    TroubleFoldIcon = { fg = disabled, bg = background },
    DressingInput = { fg = p.fg, bg = background },
    DressingInputBorder = { fg = border, bg = background },
    DressingInputTitle = { fg = p.accent, bg = background, bold = true },
    DressingSelect = { fg = p.fg, bg = background },
    DressingSelectBorder = { fg = border, bg = background },
    DapUIFloatNormal = { fg = p.fg, bg = background },
    DapUIFloatBorder = { fg = border, bg = background },
    DapUIWinBar = { fg = p.fg, bg = background },
    DapUIWinBarNC = { fg = disabled, bg = background },
    DapUIScope = { fg = lavender },
    DapUIType = { fg = sage },
    DapUIValue = { fg = p.accent },
    DapUIVariable = { fg = p.fg },
    DapUIModifiedValue = { fg = p.accent, bold = true },
    DapUIDecoration = { fg = p.mid },
    DapUIThread = { fg = p.mid, bold = true },
    DapUIStoppedThread = { fg = signature, bold = true },
    DapUIFrameName = { fg = p.bright, bold = true },
    DapUISource = { fg = p.mid },
    DapUIBreakpointsCurrentLine = { fg = signature, bold = true },
    DapUIBreakpointsLine = { fg = line_nr },
    DapUIBreakpointsInfo = { fg = p.mid },
    DapUIBreakpointsPath = { fg = p.mid },
    DapUIBreakpointsDisabledLine = { fg = disabled },
    DapUICurrentFrameName = { fg = p.bright, bold = true },

    -- Dashboard and rendered Markdown.
    AlphaHeader = { fg = p.bright, bold = true },
    AlphaButtons = { fg = p.fg },
    AlphaShortcut = { fg = p.accent, bold = true },
    AlphaFooter = { fg = comment, italic = true },
    RenderMarkdownH1 = { fg = p.accent_bright, bold = true },
    RenderMarkdownH2 = { fg = p.bright, bold = true },
    RenderMarkdownH3 = { fg = p.mid, bold = true },
    RenderMarkdownH4 = { fg = sage, bold = true },
    RenderMarkdownCode = { fg = p.string },
    RenderMarkdownQuote = { fg = comment, italic = true },
    RenderMarkdownBullet = { fg = p.accent },
    RenderMarkdownChecked = { fg = signature },
    RenderMarkdownUnchecked = { fg = disabled },

    -- Tiny Cmdline.
    TinyCmdlineNormal = { fg = p.fg, bg = background },
    TinyCmdlineBorder = { fg = border, bg = background },
    TinyCmdlineTitle = { fg = p.accent, bg = background, bold = true },

    -- Lualine. No transparent backgrounds: MinMax owns the whole statusline.
    lualine_transparent = { fg = p.fg, bg = background },
    lualine_a_normal = { fg = p.bright, bg = background, bold = true },
    lualine_b_normal = { fg = p.mid, bg = background },
    lualine_c_normal = { fg = p.fg, bg = background },
    lualine_x_normal = { fg = p.fg, bg = background },
    lualine_y_normal = { fg = p.mid, bg = background },
    lualine_z_normal = { fg = p.bright, bg = background, bold = true },
    lualine_a_insert = { fg = signature, bg = background, bold = true },
    lualine_b_insert = { fg = p.mid, bg = background },
    lualine_c_insert = { fg = p.fg, bg = background },
    lualine_x_insert = { fg = p.fg, bg = background },
    lualine_y_insert = { fg = p.mid, bg = background },
    lualine_z_insert = { fg = signature, bg = background, bold = true },
    lualine_a_visual = { fg = p.accent, bg = background, bold = true },
    lualine_b_visual = { fg = lavender, bg = background },
    lualine_c_visual = { fg = p.fg, bg = background },
    lualine_x_visual = { fg = p.fg, bg = background },
    lualine_y_visual = { fg = lavender, bg = background },
    lualine_z_visual = { fg = p.accent, bg = background, bold = true },
    lualine_a_replace = { fg = p.red, bg = background, bold = true },
    lualine_b_replace = { fg = p.red, bg = background },
    lualine_c_replace = { fg = p.fg, bg = background },
    lualine_x_replace = { fg = p.fg, bg = background },
    lualine_y_replace = { fg = p.red, bg = background },
    lualine_z_replace = { fg = p.red, bg = background, bold = true },
    lualine_a_command = { fg = p.accent_bright, bg = background, bold = true },
    lualine_b_command = { fg = p.accent, bg = background },
    lualine_c_command = { fg = p.fg, bg = background },
    lualine_x_command = { fg = p.fg, bg = background },
    lualine_y_command = { fg = p.accent, bg = background },
    lualine_z_command = { fg = p.accent_bright, bg = background, bold = true },
    lualine_a_inactive = { fg = disabled, bg = background },
    lualine_b_inactive = { fg = disabled, bg = background },
    lualine_c_inactive = { fg = disabled, bg = background },
    lualine_x_inactive = { fg = disabled, bg = background },
    lualine_y_inactive = { fg = disabled, bg = background },
    lualine_z_inactive = { fg = disabled, bg = background },
  }
  set_groups(plugin_groups)

  -- One border contract for native windows and every popup integration.
  -- Phosphor uses #414458: a restrained graphite outline against #151822.
  -- Other variants use their own muted palette tone in the same role.
  local popup_border_names = {
    -- Neovim native floating windows and completion menus.
    "FloatBorder", "PmenuBorder",
    -- Telescope.
    "TelescopeBorder", "TelescopePromptBorder", "TelescopeResultsBorder", "TelescopePreviewBorder",
    -- Blink.cmp.
    "BlinkCmpMenuBorder", "BlinkCmpDocBorder", "BlinkCmpSignatureHelpBorder",
    -- Other completion and command-line frontends.
    "CmpBorder", "CmpDocBorder", "TinyCmdlineBorder",
    -- LSP and debugger popups.
    "LspInfoBorder", "LspFloatWinBorder", "DapUIFloatBorder",
    -- Which-Key and Mini.nvim.
    "WhichKeyBorder", "MiniFilesBorder", "MiniNotifyBorder",
    -- Optional integrations already covered by MinMax's plugin palette.
    "DressingInputBorder", "DressingSelectBorder", "MasonWindowBorder",
    "NoicePopupBorder", "NoiceCmdlinePopupBorder", "NoiceConfirmBorder", "NoiceSplitBorder",
    "SnacksPickerBorder", "SnacksPickerPreviewBorder", "SnacksInputBorder", "SnacksWinBorder",
    "NotifyINFOBorder", "NotifyWARNBorder", "NotifyERRORBorder", "NotifyDEBUGBorder", "NotifyTRACEBorder",
    "NeoTreeFloatBorder", "NeoTreePopupBorder",
  }
  local popup_border_groups = {}
  for _, group in ipairs(popup_border_names) do
    popup_border_groups[group] = { fg = border, bg = background }
  end
  set_groups(popup_border_groups)

  -- Plugins can create or reset their highlights after the colorscheme loads.
  -- Reapply MinMax's definitions after lazy.nvim finishes loading UI plugins.
  local plugin_augroup = vim.api.nvim_create_augroup("MinMaxPluginHighlights", { clear = true })
  vim.api.nvim_create_autocmd("User", {
    group = plugin_augroup,
    pattern = { "VeryLazy", "LazyLoad" },
    callback = function()
      set_groups(plugin_groups)
      set_groups(telescope_groups)
      set_groups(popup_border_groups)
    end,
  })

  -- Apply Telescope groups now and immediately before each picker opens.
  -- This keeps the theme in control even if Telescope initializes later.
  set_groups(telescope_groups)
  local telescope_augroup = vim.api.nvim_create_augroup("MinMaxTelescopeHighlights", { clear = true })
  vim.api.nvim_create_autocmd("User", {
    group = telescope_augroup,
    pattern = "TelescopeFindPre",
    callback = function()
      set_groups(telescope_groups)
      set_groups(popup_border_groups)
    end,
  })

  -- Tree-sitter captures. Bold is reserved for syntax structure:
  -- declarations, control flow, functions, and types.
  set_groups({
    ["@comment"] = { fg = comment, italic = true },
    ["@comment.documentation"] = { fg = doc, italic = true },
    ["@comment.todo"] = { fg = p.black, bg = p.accent, bold = true },
    ["@variable"] = { fg = p.fg },
    ["@variable.builtin"] = { fg = p.accent },
    ["@variable.parameter"] = { fg = p.fg, italic = true },
    ["@variable.member"] = { fg = p.fg },
    ["@constant"] = { fg = p.accent },
    ["@constant.builtin"] = { fg = p.accent_bright, bold = true },
    ["@module"] = { fg = p.blue },
    ["@namespace"] = { fg = p.blue },
    ["@label"] = { fg = p.mid, bold = true },

    ["@string"] = { fg = p.string },
    ["@string.documentation"] = { fg = p.string, italic = true },
    ["@string.escape"] = { fg = p.accent_bright, bold = true },
    ["@string.special"] = { fg = p.accent },
    ["@character"] = { fg = p.string },
    ["@character.special"] = { fg = p.accent_bright, bold = true },

    ["@boolean"] = { fg = p.accent_bright, bold = true },
    ["@number"] = { fg = p.accent },
    ["@number.float"] = { fg = p.accent },

    ["@function"] = { fg = p.mid, bold = true },
    ["@function.call"] = { fg = p.mid, bold = true },
    ["@function.builtin"] = { fg = p.accent, bold = true },
    ["@function.method"] = { fg = p.mid, bold = true },
    ["@function.method.call"] = { fg = p.mid, bold = true },
    ["@method"] = { fg = p.mid, bold = true },
    ["@constructor"] = { fg = sage, bold = true },

    ["@keyword"] = { fg = lavender, bold = true },
    ["@keyword.conditional"] = { fg = lavender, bold = true },
    ["@keyword.repeat"] = { fg = lavender, bold = true },
    ["@keyword.return"] = { fg = lavender, bold = true },
    ["@keyword.exception"] = { fg = p.red, bold = true },
    ["@keyword.directive"] = { fg = p.mid, bold = true },
    ["@keyword.directive.define"] = { fg = p.accent, bold = true },
    ["@keyword.operator"] = { fg = p.accent },
    ["@operator"] = { fg = p.accent },

    ["@type"] = { fg = sage, bold = true },
    ["@type.builtin"] = { fg = sage, bold = true },
    ["@type.definition"] = { fg = p.bright, bold = true },
    ["@attribute"] = { fg = p.blue },
    ["@property"] = { fg = p.blue },
    ["@field"] = { fg = p.fg },
    ["@punctuation"] = { fg = p.mid },
    ["@punctuation.bracket"] = { fg = p.mid },
    ["@punctuation.delimiter"] = { fg = disabled },
    ["@punctuation.special"] = { fg = p.accent },
    ["@tag"] = { fg = p.mid, bold = true },
    ["@tag.attribute"] = { fg = p.fg },
    ["@tag.delimiter"] = { fg = disabled },

    -- Markdown and documentation
    ["@markup.heading"] = { fg = p.bright, bold = true },
    ["@markup.heading.1"] = { fg = p.accent_bright, bold = true },
    ["@markup.strong"] = { fg = p.bright, bold = true },
    ["@markup.italic"] = { fg = p.fg, italic = true },
    ["@markup.link"] = { fg = p.accent, underline = true },
    ["@markup.link.url"] = { fg = p.dim, underline = true },
    ["@markup.raw"] = { fg = p.string },
    ["@markup.list"] = { fg = p.accent, bold = true },
    ["@markup.quote"] = { fg = p.dim, italic = true },
  })

  -- C and C++-specific legacy groups remain useful without Tree-sitter.
  set_groups({
    cStatement = { fg = lavender, bold = true },
    cType = { fg = sage, bold = true },
    cStorageClass = { fg = signature, bold = true },
    cStructure = { fg = sage, bold = true },
    cOperator = { fg = p.accent },
    cConstant = { fg = p.accent },
    cPreProc = { fg = p.mid, bold = true },
    cInclude = { fg = p.accent, bold = true },
    cDefine = { fg = p.accent, bold = true },
    cppStatement = { fg = lavender, bold = true },
    cppType = { fg = sage, bold = true },
    cppAccess = { fg = p.fg, bold = true },
    cppModifier = { fg = p.fg, bold = true },
  })
end

return M
