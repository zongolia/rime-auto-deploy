# 雾凇输入法：一键安装与更新

> 一条命令完成安装，无需 Ruby；「上游雾凇配置」与「个人扩展层」分两个独立 git 仓库存放，更新互不覆盖。

## Linux（fcitx5）

```bash
curl -fsSL https://raw.githubusercontent.com/zongolia/rime-auto-deploy/my-skin-sync/onekey/install.sh | bash
```

缺 `fcitx5-rime` 时自动按 apt / dnf / pacman / zypper 安装（需要 sudo 权限），随后拉取上游配置与个人扩展层、编译词库、重启 fcitx5 并切回 `rime`。

## Windows 10/11（小狼毫 Weasel）

以**管理员身份**打开 PowerShell，粘贴：

```powershell
irm https://raw.githubusercontent.com/zongolia/rime-auto-deploy/my-skin-sync/onekey/install.ps1 | iex
```

缺 git / 小狼毫时会尝试用 winget 自动安装，最后触发小狼毫重新部署。

> Windows 小狼毫的皮肤走 `weasel.custom.yaml` 里的配色方案，不是 Linux fcitx5 的 `theme.conf + png` 目录，因此主题目录只同步到 Linux；配色方案、词库和固定词条两端都会同步。

## 更新：重跑同一条命令即可

首次安装和后续更新用**同一条命令**。每次运行都会依次 `git pull` 两个仓库并重新叠加个人扩展层：

- 上游（`iDvel/rime-ice`）的新词条、新 schema 自动吃到；
- 上游若重置 `rime_ice.dict.yaml`，会自动补回自定义词库挂载行；
- 自定义词库、皮肤、模糊拼音配置、固定词条每次原样叠回去，不会丢；
- `*.userdb`（打字习惯）、`installation.yaml`、`user.yaml` 从不触碰。

| 层 | Linux 位置 | Windows 位置 | 来源 |
|---|---|---|---|
| 上游雾凇配置 | `~/.local/share/fcitx5/rime` | `%APPDATA%\Rime` | `https://github.com/iDvel/rime-ice` |
| 个人扩展层 | `~/.local/share/fcitx5/rime-my` | `%LOCALAPPDATA%\Rime-my` | 本仓库 `my-skin-sync` 分支 |

直接下载脚本：[install.sh](./onekey/install.sh) · [install.ps1](./onekey/install.ps1) · [详细说明](./onekey/README.md)

### 个人扩展层包含

- `cn_dicts/custom_dict_1.dict.yaml` ~ `custom_dict_5.dict.yaml`（5 个自定义分类词库）
- `cn_dicts/local_extra.dict.yaml`、`cn_dicts/local_extra_2.dict.yaml`（本地补充词库）
- `my-skins/themes/`（主题皮肤，Linux）
- `custom/*.yaml`、`my-skins/rime/custom_phrase.txt`（自定义配置与固定词条）
