# VS Code 扩展离线包

本目录保存 VS Code 扩展的离线压缩包，方便在新机器或无法直接访问扩展市场时安装。

## Code Translate 1.0.20

| 项目 | 内容 |
|------|------|
| 扩展名称 | Code Translate |
| 扩展 ID | `w88975.code-translate` |
| 版本 | `1.0.20` |
| 发布者 | `w88975` |
| 简介 | A pure vscode translation plug-in；一款纯粹的 VS Code 滑词翻译插件 |
| 压缩包 | [w88975.code-translate-1.0.20.zip](w88975.code-translate-1.0.20.zip) |
| 压缩包 SHA-256 | `8ef277c635936518ca7f434f28a5ea355921db5531f93f7b93448ff29dc1dd81` |
| 内含文件 | `w88975.code-translate-1.0.20.vsix` |
| VSIX SHA-256 | `6e5a8b2bb4be466128cabf7392d4b9fd2342d067925e73696e196dc9a8e801fc` |

压缩包内只包含原始 `.vsix` 文件，内容未修改；已验证解压出的 VSIX 的 SHA-256 与源文件一致。

### 安装

1. 下载并解压 `w88975.code-translate-1.0.20.zip`。
2. 任选一种方式安装：
   - 在 VS Code 中打开左侧「扩展」视图 → 右上角 `...` 菜单 → **Install from VSIX...** → 选择解压出的 `.vsix` 文件。
   - 或在终端运行：

     ```powershell
     code --install-extension .\w88975.code-translate-1.0.20.vsix
     ```

3. 按提示重新加载 VS Code。
