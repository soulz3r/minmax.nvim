-- Run with: nvim --headless -u NONE -l tests/run.lua
package.path = "./lua/?.lua;./lua/?/init.lua;" .. package.path

local highlights = {}
local autocmds = {}
vim = {
  opt = setmetatable({}, {
    __newindex = function(_, key, value)
      rawset(vim.opt, key, value)
    end,
  }),
  g = {},
  api = {
    nvim_set_hl = function(_, group, spec)
      highlights[group] = spec
    end,
    nvim_create_augroup = function(name, opts)
      if opts and opts.clear then
        autocmds = {}
      end
      return name
    end,
    nvim_create_autocmd = function(event, spec)
      autocmds[#autocmds + 1] = { event = event, spec = spec }
    end,
  },
}

local theme = require("minmax.theme")

local variants = {
  phosphor = { background = "#151822", foreground = "#C6CAD8", name = "minmax-phosphor" },
  mono = { background = "#151822", foreground = "#a6c5a8", name = "minmax-mono" },
  amber = { background = "#151822", foreground = "#d6a45d", name = "minmax-amber" },
  oxide = { background = "#151822", foreground = "#83b5a3", name = "minmax-oxide" },
}

for variant, expected in pairs(variants) do
  highlights = {}
  theme.setup(variant)

  assert(vim.g.colors_name == expected.name, variant .. ": colorscheme name")
  assert(vim.opt.background == "dark", variant .. ": background option")
  assert(highlights.Normal, variant .. ": Normal highlight exists")
  assert(highlights.Normal.fg == expected.foreground, variant .. ": Normal foreground")
  assert(highlights.Normal.bg == expected.background, variant .. ": Normal background")
  assert(highlights.manHeader.bold, variant .. ": man page header is bold")
  assert(highlights.manSectionHeading.bold, variant .. ": man section heading is bold")
  assert(highlights.manOptionDesc.bold, variant .. ": man option descriptions are bold")
  assert(highlights.manReference.underline, variant .. ": man references are underlined")
  assert(highlights.manItalic.italic, variant .. ": man italics are preserved")
  assert(highlights.NormalFloat.bg == expected.background, variant .. ": float background")
  assert(highlights.FloatBorder.bg == expected.background, variant .. ": float border background")
  assert(highlights.Pmenu.bg == expected.background, variant .. ": completion background")
  assert(highlights.StatusLine.bg == expected.background, variant .. ": active statusline background")
  assert(highlights.StatusLineNC.bg == expected.background, variant .. ": inactive statusline background")
  assert(highlights.TelescopeNormal.bg == expected.background, variant .. ": Telescope normal background")
  assert(highlights.TelescopePromptNormal.bg == expected.background, variant .. ": Telescope prompt background")
  assert(highlights.TelescopeResultsNormal.bg == expected.background, variant .. ": Telescope results background")
  assert(highlights.TelescopePreviewNormal.bg == expected.background, variant .. ": Telescope preview background")
  assert(highlights.TelescopePromptBorder.bg == expected.background, variant .. ": Telescope prompt border background")
  assert(highlights.TelescopeResultsBorder.bg == expected.background, variant .. ": Telescope results border background")
  assert(highlights.TelescopePreviewBorder.bg == expected.background, variant .. ": Telescope preview border background")
  assert(highlights.TelescopeTitle.bg == expected.background, variant .. ": Telescope title background")
  assert(highlights.TelescopeSelection.bg == (variant == "phosphor" and "#3A4057" or "NONE"), variant .. ": Telescope selection")
  local telescope_autocmd
  for _, autocmd in ipairs(autocmds) do
    if autocmd.event == "User" and autocmd.spec.pattern == "TelescopeFindPre" then
      telescope_autocmd = autocmd.spec
    end
  end
  assert(telescope_autocmd, variant .. ": Telescope reapply autocmd exists")
  telescope_autocmd.callback()
  assert(highlights.TelescopeNormal.bg == expected.background, variant .. ": Telescope highlights reapply")

  if variant == "phosphor" then
    assert(highlights.Comment.fg == "#62677F", "phosphor: muted lavender-grey comments")
    assert(highlights["@comment.documentation"].fg == "#7B8098", "phosphor: documentation comments")
    assert(highlights.LineNr.fg == "#62677F", "phosphor: line numbers")
    assert(highlights.Function.fg == "#91DF79", "phosphor: vivid function color")
    assert(highlights.Cursor.fg == "#151822", "phosphor: Dream void color")
    assert(highlights.Cursor.bg == "#D7E9C3", "phosphor: Dream bright phosphor")
    assert(highlights.DiagnosticHint.fg == "#789B78", "phosphor: Dream dim phosphor")
    assert(highlights.EndOfBuffer.fg == "#536B5B", "phosphor: Dream muted phosphor")
    assert(highlights.Type.fg == "#83D9D0", "phosphor: cyan type color")
    assert(highlights.Keyword.fg == "#BDA7F2", "phosphor: spectral violet keyword color")
    assert(highlights["@module"].fg == "#8DBCF0", "phosphor: spectral blue module color")
    assert(highlights["@attribute"].fg == "#8DBCF0", "phosphor: spectral blue attribute color")
    assert(highlights.String.fg == "#E8D58E", "phosphor: yellow string color")
    assert(highlights.Todo.bg == "#F2AD72", "phosphor: orange TODO highlight")
    assert(highlights.Visual.bg == "#3A4057", "phosphor: selection surface")
  end
  assert(highlights.WhichKeyIcon.underline == false, variant .. ": WhichKey icon underline disabled")
  assert(highlights.WhichKeyIcon.undercurl == false, variant .. ": WhichKey icon undercurl disabled")
  assert(highlights.WhichKeyIcon.bg == expected.background, variant .. ": WhichKey icon background")
  assert(highlights.WhichKeyIconGreen.underline == false, variant .. ": WhichKey colored icon underline disabled")
  assert(highlights.MiniFilesNormal.bg == expected.background, variant .. ": mini.files normal background")
  assert(highlights.MiniFilesTitle.bg == expected.background, variant .. ": mini.files unfocused title background")
  assert(highlights.MiniFilesTitleFocused.bg == expected.background, variant .. ": mini.files focused title background")
end

local ok, err = pcall(theme.setup, "not-a-variant")
assert(not ok and tostring(err):find("unknown variant", 1, true), "unknown variants must fail clearly")

print("Minmax theme checks: 4 variants passed")
