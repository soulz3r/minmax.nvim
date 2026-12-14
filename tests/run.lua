-- Run with: nvim --headless -u NONE -l tests/run.lua
package.path = "./lua/?.lua;./lua/?/init.lua;" .. package.path

local highlights = {}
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
  },
}

local theme = require("minmax.theme")

local variants = {
  phosphor = { background = "#1B1F2A", foreground = "#B8E49B", name = "minmax-phosphor" },
  mono = { background = "#080c09", foreground = "#a6c5a8", name = "minmax-mono" },
  amber = { background = "#100c07", foreground = "#d6a45d", name = "minmax-amber" },
  oxide = { background = "#090e0d", foreground = "#83b5a3", name = "minmax-oxide" },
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
  local surface = variant == "phosphor" and "#22283A" or expected.background
  local elevated = variant == "phosphor" and "#2A2F44" or expected.background
  assert(highlights.NormalFloat.bg == elevated, variant .. ": float background")
  assert(highlights.Pmenu.bg == surface, variant .. ": completion background")
  assert(highlights.StatusLine.bg == surface, variant .. ": active statusline background")
  assert(highlights.StatusLineNC.bg == surface, variant .. ": inactive statusline background")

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
    assert(highlights.Keyword.fg == "#AAA7D9", "phosphor: spectral violet keyword color")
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
