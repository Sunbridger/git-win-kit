# 妙控键盘 Windows 键位配置（PowerToys）

适用于：**Apple Magic Keyboard 中文（拼音）布局**（Caps Lock 位置印有 **中/英** 的那款），USB 或蓝牙连接，Windows 10 / 11。

> **当前实际状态（重要）**
>
> | 场景 | 实际改动 |
> |---|---|
> | **当前这台 Windows 10** | 只通过注册表 Scancode Map 改了 **左 Command → 左 Ctrl**；**没有安装 PowerToys**；**「中/英」键没有改**，仍是 Caps Lock。Shift 单键切换中英文是微软拼音原有设置，本次没有修改。 |
> | **另一台电脑用 PowerToys（本文方案）** | 必选：Left Windows → Left Ctrl；可选：Caps Lock → Left Shift，让「中/英」键切换中英文。 |

目标（PowerToys 方案）：

- 左 Command 当作 Windows 的 Ctrl 使用，例如 `Command+C` 复制、`Command+V` 粘贴；
- （可选）**中/英**键恢复类似 Mac 的体验——按下切换微软拼音的中/英文。

> 如果这已经是另一台电脑，且之前从未改过键盘注册表，可以直接从「准备工作」开始；不需要处理旧的 Scancode Map。本文的两条映射只适用于选择 PowerToys 方案的电脑；当前主力机实际只应用了第一条。

## 为什么在 Windows 下不一样

妙控键盘在 Windows 下会被识别为标准 HID 键盘：

| 妙控键盘按键 | Windows 原生行为 |
|---|---|
| Command | Windows 键（GUI） |
| Option | Alt |
| Control | Ctrl |
| 中/英键 | Caps Lock（大小写锁定） |

Windows 的复制快捷键是 **Ctrl+C**，不是 Command+C（Command+C 相当于 Win+C）。另外，Windows 10 的微软拼音默认用 **Shift** 切换中/英文，而「中/英」键被当成 Caps Lock，只能锁定大写。

下面用 **PowerToys Keyboard Manager** 做用户级重映射，不改注册表，也不需要重启。

## 准备工作

1. 安装 PowerToys：

   ```powershell
   winget install --id Microsoft.PowerToys -e --source winget
   ```

2. 打开 PowerToys，进入 **键盘管理器（Keyboard Manager）**，启用 **使用键盘管理器** 和 **重映射按键**。

3. 在 PowerToys 设置中开启 **开机启动**（否则重启后映射会失效）。

4. **如果这台电脑以前改过注册表 Scancode Map**（包括按旧教程写入的左 Command → 左 Ctrl），先清除它，避免和 PowerToys 叠加。以管理员身份打开 PowerShell：

   ```powershell
   reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Keyboard Layout" /v "Scancode Map" /f
   ```

   然后注销或重启。如果提示找不到该值，说明本来就没有旧映射，可以忽略。

> 确认自己不再需要旧映射后再执行删除。删除后 Windows 会恢复原生键位，再由 PowerToys 接管。

## 需要添加的重映射

在 **键盘管理器 → 重映射按键** 中点击 **+**。第 1 条是必选的，第 2 条按需选择：

| # | 物理按键（Physical Key） | 映射为（Mapped To） | 作用 |
|---|---|---|---|
| 1（必选） | **Left Windows** | **Left Ctrl** | 左 Command 变成 Ctrl：`Command+C/V/X/Z/A/S` 等恢复 Mac 手感 |
| 2（可选） | **Caps Lock** | **Left Shift** | 「中/英」键变成 Shift：短按切换微软拼音中/英文 |

操作提示：

- **只想复刻当前主力机的配置（只改左 Command）**：只添加第 1 条。中/英键保持 Caps Lock，中英文继续用 Shift 单键或 `Ctrl+Space` 切换。
- **想让中/英键也能切换中英文**：再添加第 2 条。
- 点击“选择按键”后直接按键盘上的键，PowerToys 会自动识别：Command 显示为 `Left Windows`，中/英键显示为 `Caps Lock`。
- 映射目标请选左侧键：`Left Ctrl`、`Left Shift`。
- 添加后立即生效，无需重启。

## 映射后的键位

| 妙控键盘按键 | Windows 下的行为 |
|---|---|
| 左 Command | Left Ctrl（`Command+C` 复制、`Command+V` 粘贴等） |
| 右 Command | Right Windows 键（`Win+R`、开始菜单等可继续使用） |
| 左/右 Option | 左/右 Alt（未改） |
| 左 Ctrl | 左 Ctrl（未改） |
| 中/英键 | 只添加第 1 条时：Caps Lock（未改）；添加第 2 条后：Left Shift，单击切换中英文 |
| Shift | Left Shift（未改） |

## 注意事项

- **如果添加了第 2 条，「中/英」键会变成 Shift**：短按可以切换中/英文，但不再具备 Caps Lock 的大小写锁定功能。按住它再按字母相当于 Shift。PowerToys 只能做单键映射，**无法区分短按和长按**；如果想要“短按切中英文、长按切换 Caps Lock”，需要 AutoHotkey 之类的脚本，本仓库不包含。
- 可选的第二条映射依赖微软拼音使用 **Shift** 切换中/英文（Windows 默认设置）。如果微软拼音被改成了其它切换键，可以在输入法设置里改回 Shift，或者不使用第二条映射，改用 `Ctrl+Space` 开关中文输入法。
- 重映射对**当前登录用户的所有键盘**生效，不只影响妙控键盘。右 Windows 键不受影响。
- 在部分以管理员身份运行的窗口或游戏里，PowerToys 映射可能不生效；可以尝试以管理员身份运行 PowerToys。
- 如果以后不用 PowerToys：删除已添加的映射，或退出 PowerToys 即可恢复原生行为；之前若删除过 Scancode Map，原生状态就是 Command=Win、Option=Alt、中/英=Caps Lock。
