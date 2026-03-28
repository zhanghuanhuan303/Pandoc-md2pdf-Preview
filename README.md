# Neovim Pandoc 编译预览配置

本配置为 Neovim 添加了简单的 Pandoc PDF 编译与预览功能，支持快速切换模板，可自定义 Pandoc 参数，并使用 `zathura` 作为 PDF 查看器。

## 功能特性

- 通过命令 `:PanT <template>` 设置当前使用的 Pandoc 模板（模板名不含扩展名）。
- 通过命令 `:PanP` 编译当前文件为 PDF 并用 zathura 预览。
- 支持临时使用不同模板编译：`:PanP <template>`。
- 可自定义 Pandoc 参数（字体、引擎、目录等）。
- 快捷键 `<leader>mp` 快速编译预览。

## 安装配置

将以下代码放入你的 Neovim 配置文件中（例如 `lua/config/keymaps.lua`）：

```lua
-- 默认模板名称（不含扩展名）
vim.g.pandoc_template = "soma"

-- 默认 Pandoc 参数（可根据需要修改）
-- 示例：使用 XeLaTeX 引擎，设置主字体为 IBM Plex Sans SC
vim.g.pandoc_args = "--pdf-engine=xelatex -V mainfont='IBM Plex Sans SC'"

-- 编译并预览函数（使用全局模板和参数变量）
local function pandoc_compile_and_preview()
  local file = vim.fn.expand("%:p")
  local file_base = vim.fn.expand("%:r")
  local output_pdf = file_base .. ".pdf"
  local template = vim.g.pandoc_template
  local pandoc_args = vim.g.pandoc_args

  -- 构建编译命令
  local compile_cmd = string.format(
    'pandoc %s --template "%s" "%s" -o "%s"',
    pandoc_args,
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
  desc = "Set Pandoc template (e.g. :PanT soma) or show current"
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
  desc = "Compile to PDF and preview (optionally with temporary template)"
})

```


## 使用方法

    设置全局模板：:PanT soma
    查看当前模板：:PanT

    编译并预览（使用当前全局模板）：
    快捷键 <leader>mp
    或命令 :PanP

    临时使用其他模板编译（不改变全局设置）：:PanP contract

## 自定义 Pandoc 参数

你可以在配置中修改 vim.g.pandoc_args 来添加或更改 Pandoc 编译参数。例如：

    添加目录：vim.g.pandoc_args = "--pdf-engine=xelatex -V mainfont='IBM Plex Sans SC' --toc"

    添加章节编号：vim.g.pandoc_args = "--pdf-engine=xelatex -V mainfont='IBM Plex Sans SC' --number-sections"

    更改 PDF 引擎为 LuaLaTeX：vim.g.pandoc_args = "--pdf-engine=lualatex -V mainfont='IBM Plex Sans SC'"

    自定义纸张大小：vim.g.pandoc_args = "--pdf-engine=xelatex -V mainfont='IBM Plex Sans SC' -V papersize=a4"

修改后重启 Neovim 或重新加载配置即可生效。

## 依赖

Pandoc

Zathura（或其他 PDF 查看器，可自行修改命令）

XeLaTeX（或你在 pandoc_args 中指定的引擎）

