-- the start screen you get from running nvim on its own
-- same lilac lambda with an ink shadow as fastfetch, $1 is lilac and $2 is the shadow
local art = {
  "$1████████",
  " $1████████$2█",
  "   $2██$1█████$2█",
  "      $1█████$2█",
  "       $1█████$2█",
  "        $1█████$2█",
  "       $1███████$2█",
  "      $1█████████$2█",
  "     $1█████$2█$1█████$2█",
  "    $1█████$2███$1█████$2█",
  "   $1█████$2███  $1█████$2█   $1████",
  "   $1████$2███    $1█████$2█  $1████$2██",
  "     $2████       █████   ████",
}

-- turns the art into coloured chunks, every row padded to the same width
-- since snacks centres each row on its own and would skew the shape otherwise
local function header()
  local hl = { ["1"] = "NeoDashLilac", ["2"] = "NeoDashInk" }
  local rows, width = {}, 0
  for _, line in ipairs(art) do
    local row, w = {}, 0
    local lead = line:match("^( *)")
    if #lead > 0 then
      row[#row + 1] = { lead }
      w = w + #lead
    end
    for code, text in line:gmatch("%$(%d)([^$]*)") do
      row[#row + 1] = { text, hl = hl[code] }
      w = w + vim.api.nvim_strwidth(text)
    end
    rows[#rows + 1] = { row = row, w = w }
    width = math.max(width, w)
  end
  local chunks = {}
  for i, r in ipairs(rows) do
    if i > 1 then
      chunks[#chunks + 1] = { "\n" }
    end
    vim.list_extend(chunks, r.row)
    chunks[#chunks + 1] = { (" "):rep(width - r.w) }
  end
  -- the little title under it, centred under the logo
  local left = math.floor((width - 9) / 2)
  chunks[#chunks + 1] = { "\n\n" .. (" "):rep(left) }
  chunks[#chunks + 1] = { "λ. ", hl = "NeoDashInk" }
  chunks[#chunks + 1] = { "neovim", hl = "NeoDashTitle" }
  chunks[#chunks + 1] = { (" "):rep(width - 9 - left) }
  return chunks
end

return {
  "folke/snacks.nvim",
  opts = function(_, opts)
    opts.dashboard = opts.dashboard or {}
    opts.dashboard.sections = {
      { text = header(), align = "center", padding = 2 },
      { section = "keys", gap = 1, padding = 1 },
      { section = "startup" },
    }
  end,
}
