# Apple 妙控板 2 — Windows Precision Touchpad 驱动

适用于 **Apple Magic Trackpad 2（Lightning / USB-C 接口）**，支持 USB 连接，也可通过蓝牙使用（需要电脑有蓝牙适配器）。仅支持 **64 位 AMD64 (x64)** 的 **Windows 10 / 11**，不支持 ARM64 与 32 位系统。

## 下载

- [MagicTrackpad2ForWindows-v2.3.1-Win10-Win11-amd64.zip](MagicTrackpad2ForWindows-v2.3.1-Win10-Win11-amd64.zip)
- SHA256：`de794cba4c9d941c543e76fdacd64d714cc492996dc523819e23f7c9a70d82fc`

压缩包内容：

| 文件/目录 | 说明 |
|---|---|
| `Win10/` | Windows 10 自签名版驱动 + `MagicTrackpad2ForWindows.cer` 证书 |
| `Win11/` | Windows 11 微软签名版驱动 |
| `AmtPtpControlPanel.WinUI3-amd64.exe` | 可选的独立控制面板，用于调节触觉反馈、指针加速等 |
| `install-driver.ps1` | 自动判断系统版本、请求管理员权限并安装的脚本 |
| `INSTALL.md` | 包内安装说明 |
| `LICENSE` | 上游 GPL-2.0 许可证 |

## 安装

1. 把 zip 下载到本地并解压（不要在压缩包里直接运行脚本）。
2. 运行 `install-driver.ps1`：
   - 右键 → **使用 PowerShell 运行**；或者
   - 在解压目录打开 PowerShell：

     ```powershell
     powershell -ExecutionPolicy Bypass -File .\install-driver.ps1
     ```

3. 脚本会自动请求管理员权限（UAC 请点“是”），然后：
   - **Windows 10**：先把包内自签名证书导入“本地计算机 → 受信任的根证书颁发机构”，再安装自签名驱动；
   - **Windows 11**：直接安装 Microsoft 签名的驱动包，不导入证书。
4. 输入 `Y` 确认，安装完成后**拔插触控板或重启 Windows**。

验证：设备管理器 → 人体学输入设备，应出现 **Apple USB Precision Touchpad Device (User-mode)**；设置 → 设备 → 触摸板 中应出现精确式触控板选项。

手动安装命令（管理员 PowerShell，在解压目录执行）：

```powershell
# Windows 10
certutil -addstore -f Root .\Win10\MagicTrackpad2ForWindows.cer
pnputil /add-driver .\Win10\AMD64\AmtPtpDevice.inf /install

# Windows 11
pnputil /add-driver .\Win11\AMD64\AmtPtpDevice.inf /install
```

## 风险与注意事项

- **Windows 10 使用第三方自签名证书**：安装脚本会把 `MagicTrackpad2ForWindows` 证书加入系统“受信任的根证书颁发机构”，系统因此会信任由该证书签名的驱动。这是社区开源驱动，不是 Apple 官方驱动。**安装前建议先创建系统还原点**，了解风险后再继续。
- **Windows 11 使用 Microsoft 签名包**，不需要导入证书。
- 只使用与当前系统匹配的 `Win10/` 或 `Win11/` 目录；脚本会自动判断。
- 如果之前安装过旧版 MagicTrackpad2ForWindows、imbushuo 驱动、2021 Apple 官方驱动、Magic Utilities 或 Trackpad++，请先卸载，避免冲突。
- 安装本身不需要联网，脚本只调用 Windows 自带的 `certutil.exe` 与 `pnputil.exe`。

## 卸载

```powershell
# 管理员 PowerShell：找到 Original Name 为 amtptpdevice.inf 的 oemNN.inf
pnputil /enum-drivers
pnputil /delete-driver oemNN.inf /uninstall /force
```

Windows 10 还需删除本包导入的证书：

```powershell
certutil -delstore Root 6119E05384DB4B3656B7F3D69436B3C8BE629906
```

完成后拔插触控板或重启。也可以直接使用安装前创建的系统还原点。

## 来源与许可

- 上游项目：[vitoplantamura/MagicTrackpad2ForWindows](https://github.com/vitoplantamura/MagicTrackpad2ForWindows) v2.3.1
- 许可证：GPL-2.0，全文见 [LICENSE-upstream-GPL-2.0.txt](LICENSE-upstream-GPL-2.0.txt)
- 本仓库对上游的 Windows 10 / Windows 11 AMD64 发布包进行了重新组织，并增加了 `install-driver.ps1` 与说明文档；**驱动二进制未修改**。控制面板取自上游发布包。
