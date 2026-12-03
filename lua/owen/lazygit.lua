local M = {}

local function target_window(id)
    local win = tonumber(id)
    if win and vim.api.nvim_win_is_valid(win) then
        return win
    end

    for _, candidate in ipairs(vim.api.nvim_list_wins()) do
        if vim.api.nvim_win_get_config(candidate).relative == "" then
            return candidate
        end
    end
end

-- Called by the fish edit command through `nvim --server --remote-expr`.
function M.edit(args)
    local filename, line, source_win = args[1], tonumber(args[2]), target_window(args[3])
    local lazygit_win = vim.api.nvim_get_current_win()
    local lazygit_buf = vim.api.nvim_win_get_buf(lazygit_win)
    local terminal = vim.bo[lazygit_buf].buftype == "terminal"
    local job = terminal and vim.b[lazygit_buf].terminal_job_id or nil
    if not source_win then
        return 0
    end

    local ok, err = pcall(function()
        vim.api.nvim_set_current_win(source_win)
        vim.cmd.edit(vim.fn.fnameescape(filename))
        if line and line > 0 then
            local last = vim.api.nvim_buf_line_count(0)
            vim.api.nvim_win_set_cursor(source_win, { math.min(line, last), 0 })
        end
    end)
    if not ok then
        vim.notify("Lazygit edit failed: " .. tostring(err), vim.log.levels.ERROR)
        return 0
    end

    -- Let the edit command return, then ask Lazygit to quit normally.
    -- Snacks closes the float when the terminal exits with status 0.
    vim.schedule(function()
        if terminal then
            if type(job) == "number" and job > 0 then
                local sent, send_err = pcall(vim.api.nvim_chan_send, job, "q")
                if not sent then
                    vim.notify("Could not quit Lazygit: " .. tostring(send_err), vim.log.levels.ERROR)
                end
            else
                vim.notify("Lazygit terminal job is unavailable", vim.log.levels.ERROR)
            end
        elseif vim.api.nvim_win_is_valid(lazygit_win) then
            vim.api.nvim_win_close(lazygit_win, true)
        end
    end)
    return 1
end

return M
