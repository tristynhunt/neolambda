-- shared bits for the bind modules
local M = {}

-- hl.bind with a description so the keybind list (super k) can show it
-- copies opts so a shared table like media.luas held doesnt keep an old description
function M.bind(keys, action, description, opts)
    local o = { description = description }
    for k, v in pairs(opts or {}) do
        o[k] = v
    end
    return hl.bind(keys, action, o)
end

-- quiet notification, exec_cmd runs it outside the compositor loop
function M.notify(text)
    hl.exec_cmd("notify-send -u low " .. string.format("%q", text))
end

return M
