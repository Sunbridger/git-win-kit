# Apple 妙控板 2 — Windows Precision Touchpad 驱动

适用于 **Apple Magic Trackpad 2（Lightning / USB-C 接口）**，支持 USB 与蓝牙连接，支持 Windows 10 AMD64 以及 Windows 11 AMD64 / ARM64；**Windows 10 ARM64 不受支持**。

本仓库**不保存驱动压缩包**，只记录上游稳定版、官方下载地址、校验值和安装说明。

## 当前稳定版

- 上游项目：[vitoplantamura/MagicTrackpad2ForWindows](https://github.com/vitoplantamura/MagicTrackpad2ForWindows)
- 当前最新稳定版：**v2.3.1**（2026-12-18 发布，非预发布）
- 发布页：<https://github.com/vitoplantamura/MagicTrackpad2ForWindows/releases/tag/v2.3.1>

## 下载

请按系统版本和 CPU 架构选择对应压缩包，均来自上游 `v2.3.1` 正式发布页：

| 系统 | 架构 | 驱动签名 | 下载文件 | SHA-256 |
|------|------|----------|----------|---------|
| Windows 10 | AMD64 | 自签名 | [MT2FW10-amd64-20261218-SelfSigned.zip](https://github.com/vitoplantamura/MagicTrackpad2ForWindows/releases/download/v2.3.1/MT2FW10-amd64-20261218-SelfSigned.zip) | `17363ac7a8c2e8fecd09c9a38b130d614c06513986260cc05be50c6f61cd74f1` |
| Windows 11 | AMD64 | Microsoft 签名 | [MT2FW11-amd64-20261218-MSSigned.zip](https://github.com/vitoplantamura/MagicTrackpad2ForWindows/releases/download/v2.3.1/MT2FW11-amd64-20261218-MSSigned.zip) | `70339e4309e29e7809af54a3d8fd5e4689688fe64162083ae5208a1dd0de1b84` |
| Windows 11 | ARM64 | Microsoft 签名 | [MT2FW11-arm64-20261218-MSSigned.zip](https://github.com/vitoplantamura/MagicTrackpad2ForWindows/releases/download/v2.3.1/MT2FW11-arm64-20261218-MSSigned.zip) | `401f33f2ff71c690db8bbca83294c6cf3415bbc0d558e522d439b4768fdbbff4` |

> Windows 10 ARM64 不受支持。稳定版已是最新正式版，不是预发布版本。

下载后可在 PowerShell 中核对 SHA-256（Windows 11 AMD64 示例）：

```powershell
Get-FileHash .\MT2FW11-amd64-20261218-MSSigned.zip -Algorithm SHA256
```

## 安装

以下步骤依据上游 README：

1. **先卸载旧驱动**：此前的 MagicTrackpad2ForWindows、imbushuo 驱动、2021 Apple 官方驱动；尤其要先卸载 `Magic Utilities` 和 `Trackpad++`，避免冲突。
2. 从上面的表格下载与系统、架构匹配的压缩包，并解压。
3. 在解压目录中**右键对应的 INF 文件 → 安装**。
4. 安装完成后拔插触控板或重启 Windows。
5. 可在「设备管理器 → 人体学输入设备」中确认出现 `Apple USB Precision Touchpad Device (User-mode)`；Windows 11 还可在「设置 → 蓝牙和其他设备 → 触摸板」中看到精确式触控板选项。

## 注意事项

- Windows 11 的 AMD64 / ARM64 包由 Microsoft 签名，无需导入自签名证书。
- Windows 10 AMD64 使用上游的**自签名驱动包**；安装前请确认你信任上游项目，并按照上游包内说明处理证书。可先创建系统还原点。
- 这是社区开源驱动，不是 Apple 官方驱动。
- 本仓库仅保留说明、链接与上游许可证，不托管驱动二进制；请只从上游正式 Release 下载。

## 来源与许可

- 上游项目：[vitoplantamura/MagicTrackpad2ForWindows](https://github.com/vitoplantamura/MagicTrackpad2ForWindows) v2.3.1
- 许可证：GPL-2.0，全文见上游 [LICENSE](https://github.com/vitoplantamura/MagicTrackpad2ForWindows/blob/master/LICENSE)；本仓库保留了原许可证副本 [LICENSE-upstream-GPL-2.0.txt](LICENSE-upstream-GPL-2.0.txt)
