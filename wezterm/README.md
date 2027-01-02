# WezTerm 配置

`wezterm/.wezterm.lua` 是当前在用的 WezTerm 配置。它让 WezTerm 默认启动 Windows PowerShell，搭配 [PowerShell profile](../powershell/README.md) 后呈现 `robbyrussell` 风格提示符。

## 文件

| 文件 | Windows 放置位置 | 说明 |
|------|------|------|
| `.wezterm.lua` | `C:\Users\<你的用户名>\.wezterm.lua` | WezTerm 个人配置 |

## 已启用的设置

| 设置 | 值 / 作用 |
|------|-----------|
| `default_prog` | `powershell.exe -NoLogo`，启动即加载 PowerShell profile |
| `color_scheme` | `Catppuccin Mocha` |
| `font` / `font_size` | `JetBrains Mono` / `11` |
| `window_background_opacity` | `0.94`，轻微透明 |
| `window_decorations` | `INTEGRATED_BUTTONS|RESIZE`，由 WezTerm 绘制集成式顶栏 |
| `integrated_title_button_style` | `Windows` 风格的最小化 / 最大化 / 关闭按钮 |
| `integrated_title_buttons` | `Hide`、`Maximize`、`Close` |
| `enable_tab_bar` / `use_fancy_tab_bar` | 启用并始终显示现代样式标签栏 |
| `show_new_tab_button_in_tab_bar` | 标签栏显示新建标签按钮 `+` |
| `show_tabs_in_tab_bar` | 显示标签；fancy 标签栏默认自带标签关闭按钮，无需额外配置 |
| `hide_tab_bar_if_only_one_tab` | `false`，只有一个标签时也显示，保证 `+` 可见 |
| `tab_bar_at_bottom` | `false`，标签栏在顶部 |
| `scrollback_lines` | `10000` |
| `default_cursor_style` | `BlinkingBar` |

## 安装

要求：

- WezTerm，版本需支持集成标题按钮（20230408 或更新；本配置在 `20240203-110809-5046fc22` 上验证）；
- 已安装 `JetBrains Mono` 字体；
- 按 [powershell/README.md](../powershell/README.md) 配置 PowerShell profile，提示符才会显示分支和颜色。

在仓库根目录执行：

```powershell
# 将下一行路径改为你的实际 Windows 用户目录
$userProfile = 'C:\Users\你的用户名'
$dest = Join-Path $userProfile '.wezterm.lua'

if (Test-Path $dest) {
    Copy-Item $dest "$dest.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
    # 已有配置时不要覆盖：打开两个文件，将需要的设置合并进现有配置
    notepad $dest
}
else {
    Copy-Item .\wezterm\.wezterm.lua $dest
}
```

保存后新开一个标签或重开 WezTerm。如果已有 `.wezterm.lua`，不要直接覆盖；将仓库配置中需要的字段合并进现有文件即可。

## 顶栏说明

`INTEGRATED_BUTTONS|RESIZE` 会让标签、`+`、最小化、最大化、关闭按钮都显示在顶部同一条由 WezTerm 自绘的顶栏里（类似 Windows Terminal），不使用 Windows 原生标题栏；原生标题栏无法容纳标签和 `+`。

如果更希望使用 Windows 原生标题栏，可把：

```lua
window_decorations = 'INTEGRATED_BUTTONS|RESIZE'
integrated_title_button_style = 'Windows'
integrated_title_buttons = { 'Hide', 'Maximize', 'Close' }
```

改为：

```lua
window_decorations = 'TITLE | RESIZE'
```

这样标题栏会恢复为系统样式，标签栏和 `+` 则显示在它下方的独立一行。

> 注意：不要在配置里写 `show_close_tab_button_in_tabs`。该字段目前只在 WezTerm **nightly** 构建中提供（默认 `true`，用于关闭标签上的关闭按钮）；稳定版 `20240203-110809-5046fc22` 不认识它，启动时会报 `` `show_close_tab_button_in_tabs` is not a valid Config field `` 并拒绝加载配置。稳定版的 fancy 标签栏默认就会绘制标签关闭按钮，删掉该行即可。

## 提示符颜色

提示符的绿色 / 红色箭头、青色目录、蓝色 `git:(`、红色分支、黄色 `✗` 来自 PowerShell profile，不是 WezTerm 主题本身。WezTerm 只负责把这些 ANSI 颜色渲染为 Catppuccin Mocha 的对应色值。

## 验证

已在 `20240203-110809-5046fc22` 上验证：`wezterm start` 启动时无 `Configuration Error` 报错，字体解析到 `JetBrains Mono`；提示符各颜色分支已在交互式 PowerShell 中验证。
