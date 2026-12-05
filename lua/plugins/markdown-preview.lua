-- Show markdown-preview.nvim in a terminal-browser pane beside nvim
-- instead of opening Chrome. The plugin still runs its local preview server,
-- so Mermaid, KaTeX, PlantUML and scroll sync all keep working.
return {
  "iamcco/markdown-preview.nvim",
  init = function()
    -- markdown-preview calls this vimscript function with the preview URL.
    vim.cmd([[
      function! MkdpTerminalBrowser(url) abort
        call v:lua.MkdpTerminalBrowser(a:url)
      endfunction
    ]])

    function _G.MkdpTerminalBrowser(url)
      -- new-tab reuses the browser already open in this terminal tab; with none open,
      -- and no TTY (as here), it opens a new one in a split on the right.
      vim.system({ "terminal-browser", "new-tab", url }, { text = true }, function(res)
        if res.code ~= 0 then
          vim.schedule(function()
            vim.notify("terminal-browser: " .. (res.stderr or ""), vim.log.levels.ERROR)
          end)
        end
      end)
    end

    vim.g.mkdp_browserfunc = "MkdpTerminalBrowser"
    vim.g.mkdp_theme = "dark"

    -- Full-width preview. mkdp_markdown_css replaces the plugin's markdown.css
    -- outright, so build a copy of it with our overrides appended. Rebuilt on
    -- every start, so it follows plugin updates.
    local overrides = [[

    /* full width: drop the 900px column and the 45px padding */
#page-ctn { max-width: none; }
    .markdown-body { padding: 16px 24px; }
    ]]
    local src = vim.fn.stdpath("data") .. "/lazy/markdown-preview.nvim/app/_static/markdown.css"
    local dst = vim.fn.stdpath("cache") .. "/mkdp-markdown.css"
    local f = io.open(src, "r")
    if f then
      local css = f:read("*a")
      f:close()
      local out = io.open(dst, "w")
      if out then
        out:write(css .. overrides)
        out:close()
        vim.g.mkdp_markdown_css = dst
      end
    end
  end,
}
