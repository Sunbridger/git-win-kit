# VS Code 扩展离线包

本目录保存 VS Code 扩展的离线压缩包，方便在新机器或无法直接访问扩展市场时安装。

## 翻译（英汉词典）1.1.1

| 项目 | 内容 |
|------|------|
| 扩展名称 | 翻译（英汉词典） |
| 扩展 ID | `CodeInChinese.EnglishChineseDictionary` |
| 版本 | `1.1.1` |
| 发布者 | `CodeInChinese` |
| 上游仓库 | <https://github.com/program-in-chinese/vscode_english_chinese_dictionary> |
| 压缩包 | [codeinchinese.englishchinesedictionary-1.1.1.zip](codeinchinese.englishchinesedictionary-1.1.1.zip) |
| 压缩包 SHA-256 | `71741c058b847a6786996d44e5e43fbca9b743b542f4dbf824d1e4543a8c5577` |
| 内含文件 | `codeinchinese.englishchinesedictionary-1.1.1.vsix` |
| VSIX SHA-256 | `2cef79127b49227e73f7e9d0c3a561e9ecdc7ee892e89e1c89bf187dd96cd6ea` |

压缩包内只包含原始 `.vsix` 文件，内容未修改；已验证解压出的 VSIX 的 SHA-256 与源文件一致。

### 安装

1. 下载并解压 `codeinchinese.englishchinesedictionary-1.1.1.zip`。
2. 任选一种方式安装：
   - 在 VS Code 中打开左侧「扩展」视图 → 右上角 `...` 菜单 → **Install from VSIX...** → 选择解压出的 `.vsix` 文件。
   - 或在终端运行：

     ```powershell
     code --install-extension .\codeinchinese.englishchinesedictionary-1.1.1.vsix
     ```

3. 按提示重新加载 VS Code。
