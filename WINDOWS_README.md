# 🎉 **WINDOWS_README.md（可直接复制）**

```markdown
# 雾凇拼音自动部署（Windows 版）

[![License](https://img.shields.io/github/license/你的用户名/rime-auto-deploy)](LICENSE)
[![Stars](https://img.shields.io/github/stars/你的用户名/rime-auto-deploy)](https://github.com/你的用户名/rime-auto-deploy/stargazers)
[![Last Commit](https://img.shields.io/github/last-commit/你的用户名/rime-auto-deploy)](https://github.com/你的用户名/rime-auto-deploy)
[![Platform](https://img.shields.io/badge/platform-Windows%2010%2F11-blue)]()
[![Ruby](https://img.shields.io/badge/Ruby-3.2%2B-red)]()

---

## 📌 简介

本项目用于在 **Windows 10/11** 上自动部署 **雾凇拼音（Rime）**，并修复原教程在 Windows 环境下常见的问题，包括：

- RubyInstaller 自动安装 MSYS2 失败（404 Not Found）
- Windows 无法执行 `./installer.rb`
- Ruby 版本兼容性问题
- 手动部署繁琐

本 README 已完全适配 Windows 用户，可直接跟随操作。

---

## 📸 截图预览

> 你可以将自己的截图放到 `docs/images/` 下  
> 以下为占位示例：

![示例截图](docs/images/sample.png)

---

## 🚀 功能特性

- 自动部署雾凇拼音配置  
- 自动备份旧配置  
- 自动更新脚本（可选）  
- 一键部署 PowerShell 脚本  
- 完整 Windows 适配  
- 无需手动复制 YAML 文件  

---

## 🧩 安装步骤

### 1. 安装小狼毫（Weasel）

下载地址：  
https://rime.im/download/

安装后无需配置。

---

### 2. 安装 Ruby（必须使用 RubyInstaller）

下载地址：  
https://rubyinstaller.org/downloads/

推荐版本：

- **Ruby+Devkit 3.2.x (x64)**

安装完成后会弹出 MSYS2 安装窗口 —— **不要使用自动安装（会 404）**。

---

### 3. 手动安装 MSYS2（解决 404 问题）

RubyInstaller 内置的 MSYS2 下载器会尝试下载旧版本：

```
msys2-x86_64-20221028.exe
```

该文件已被官方删除，因此会出现：

```
Installation failed: 404 Not Found
```

✔ 正确做法：手动安装最新 MSYS2  
https://www.msys2.org

安装后打开 **MSYS2 UCRT64**：

```bash
pacman -Syu
```

关闭窗口，再打开一次：

```bash
pacman -Syu
```

安装工具链：

```bash
pacman -S mingw-w64-ucrt-x86_64-gcc
```

---

### 4. 克隆项目

```bash
git clone https://github.com/你的用户名/rime-auto-deploy.git
cd rime-auto-deploy
```

---

### 5. 运行安装脚本（Windows 正确方式）

⚠ 不要使用 Linux 写法：

```
./installer.rb   # ❌
```

✔ 正确方式：

```
ruby installer.rb
```

选择：

```
1 = 我已经安装了 Rime
```

脚本会自动部署雾凇拼音。

---

## 🔄 自动更新脚本（可选）

将以下内容保存为：

```
update_rime.ps1
```

```powershell
Write-Host "=== Rime 自动更新 ==="

$repo = "你的用户名/rime-auto-deploy"
$local = "$env:APPDATA\Rime"

Write-Host "拉取最新配置..."
git -C $PSScriptRoot pull

Write-Host "复制配置到 Rime 目录..."
Copy-Item "$PSScriptRoot\schema\*" $local -Recurse -Force

Write-Host "重新部署 Rime..."
Start-Process "weasel-ibus.exe" -ArgumentList "--reload"

Write-Host "完成！"
```

运行方式：

```
powershell -ExecutionPolicy Bypass -File update_rime.ps1
```

---

## ⚡ 一键部署 PowerShell 脚本

将以下内容保存为：

```
deploy.ps1
```

```powershell
Write-Host "=== 雾凇拼音一键部署 ==="

if (-not (Get-Command ruby -ErrorAction SilentlyContinue)) {
    Write-Host "未检测到 Ruby，请先安装 RubyInstaller。" -ForegroundColor Red
    exit
}

Write-Host "运行 installer.rb..."
ruby "$PSScriptRoot\installer.rb"

Write-Host "部署完成！请右键输入法图标 → 重新部署"
```

运行方式：

```
powershell -ExecutionPolicy Bypass -File deploy.ps1
```

---

## 🧰 目录结构

```
rime-auto-deploy/
├── installer.rb
├── deploy.ps1
├── update_rime.ps1
├── schema/
└── docs/
    └── images/
```

---

## 🤝 贡献

欢迎 fork 本项目并提交 PR。

---

## 📄 License

MIT License

```

---
