-- 默认模板名称（不含扩展名）
vim.g.pandoc_template = "soma"

-- 编译并预览函数（使用全局模板变量）
local function pandoc_compile_and_preview()
  local file = vim.fn.expand("%:p")
  local file_base = vim.fn.expand("%:r")
  local output_pdf = file_base .. ".pdf"
  local template = vim.g.pandoc_template

  local compile_cmd = string.format(
    'pandoc --pdf-engine=xelatex -V mainfont="IBM Plex Sans SC" --template "%s" "%s" -o "%s"',
    template,
    file,
    output_pdf
  )

  local result = vim.fn.system(compile_cmd)
  local exit_code = vim.v.shell_error

  if exit_code ~= 0 then
    vim.notify("Pandoc 编译失败:\n" .. result, vim.log.levels.ERROR)
    return
  end

  vim.fn.system("pkill zathura 2>/dev/null")
  local start_cmd = string.format("zathura '%s' &", output_pdf)
  vim.fn.system(start_cmd)

  vim.notify("已生成 PDF 并打开预览", vim.log.levels.INFO)
end

-- 快捷键绑定
vim.keymap.set(
  "n",
  "<leader>mp",
  pandoc_compile_and_preview,
  { noremap = true, silent = true, desc = "Pandoc to PDF and preview" }
)

-- 简短命令：设置模板（无参数显示当前模板）
vim.api.nvim_create_user_command("PanT", function(opts)
  local template = opts.args
  if template == "" then
    print("当前模板: " .. vim.g.pandoc_template)
    return
  end
  vim.g.pandoc_template = template
  print("Pandoc 模板已设置为: " .. template)
end, {
  nargs = "?",
  desc = "Set Pandoc template (e.g. :PanT soma) or show current",
})

-- 简短命令：编译 PDF（可选临时模板）
vim.api.nvim_create_user_command("PanP", function(opts)
  local template_arg = opts.args
  if template_arg ~= "" then
    local old_template = vim.g.pandoc_template
    vim.g.pandoc_template = template_arg
    pandoc_compile_and_preview()
    vim.g.pandoc_template = old_template
  else
    pandoc_compile_and_preview()
  end
end, {
  nargs = "?",
  desc = "Compile to PDF and preview (optionally with temporary template)",
})
