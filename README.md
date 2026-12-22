# 宗炼的定制版：一键安装与更新

> 无需 Ruby，一条命令装好并把「上游雾凇配置」与「我的个人词库/皮肤」分成两个独立 git 仓库，更新互不覆盖。

## Linux（fcitx5）

```bash
curl -fsSL https://raw.githubusercontent.com/zongolia/rime-auto-deploy/my-skin-sync/onekey/install.sh | bash
```

缺 `fcitx5-rime` 时自动按 apt / dnf / pacman / zypper 安装（需要 sudo 权限），随后拉取上游配置与个人层、编译词库、重启 fcitx5 并切回 `rime`。

## Windows 10/11（小狼毫 Weasel）

以**管理员身份**打开 PowerShell，粘贴：

```powershell
irm https://raw.githubusercontent.com/zongolia/rime-auto-deploy/my-skin-sync/onekey/install.ps1 | iex
```

缺 git / 小狼毫时会尝试用 winget 自动安装，最后触发小狼毫重新部署。

> Windows 小狼毫的皮肤走 `weasel.custom.yaml` 里的配色方案，不是 Linux fcitx5 的 `theme.conf + png` 目录，因此 147 个 fcitx5 主题只同步到 Linux；个人配色方案、词库和固定词条两端都会同步。

## 更新：重跑同一条命令即可

首次安装和后续更新用**同一条命令**。每次运行都会依次 `git pull` 两个仓库并重新叠加个人层：

- 雾凇官方（`iDvel/rime-ice`）的新词条、新 schema 自动吃到；
- 上游若重置 `rime_ice.dict.yaml`，会自动补回我的 5 个词库挂载行；
- 我的词库、皮肤、模糊拼音配置、固定词条每次原样叠回去，不会丢；
- `*.userdb`（打字习惯）、`installation.yaml`、`user.yaml` 从不触碰。

| 层 | Linux 位置 | Windows 位置 | 来源 |
|---|---|---|---|
| 上游雾凇配置 | `~/.local/share/fcitx5/rime` | `%APPDATA%\Rime` | `https://github.com/iDvel/rime-ice` |
| 个人词库/皮肤/配置 | `~/.local/share/fcitx5/rime-my` | `%LOCALAPPDATA%\Rime-my` | 本仓库 `my-skin-sync` 分支 |

直接下载脚本：[install.sh](./onekey/install.sh) · [install.ps1](./onekey/install.ps1) · [详细说明](./onekey/README.md)

### 个人层包含

- `cn_dicts/medical_respiratory.dict.yaml`（呼吸内科 3,097 条）
- `cn_dicts/medical_icd_yibao.dict.yaml`（医保 ICD-10 J00–J99，1,456 条）
- `cn_dicts/medical_nuclear_lab.dict.yaml`（核医学/检验/影像/西药，2,720 条）
- `cn_dicts/medical_clinical.dict.yaml`（医疗文书/通用临床，4,706 条）
- `cn_dicts/sichuan_nanchong.dict.yaml`（南充本地词库）
- `my-skins/themes/`（147 个 fcitx5 皮肤，Linux）
- `custom/*.yaml`、`my-skins/rime/custom_phrase.txt`（已脱敏固定词条）

---
