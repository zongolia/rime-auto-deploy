# 雾凇输入法一键安装（Linux / Windows）

不用装 Ruby，不用记步骤，一条命令搞定安装与后续更新。

## Linux（fcitx5）

```bash
curl -fsSL https://raw.githubusercontent.com/zongolia/rime-auto-deploy/my-skin-sync/onekey/install.sh | bash
```

缺 `fcitx5-rime` 时会自动按 apt / dnf / pacman / zypper 安装（需要 sudo 权限），然后拉上游雾凇配置、拉个人词库皮肤、重编并重启 fcitx5。

## Windows 10/11（小狼毫 Weasel）

以**管理员身份**打开 PowerShell，粘贴：

```powershell
irm https://raw.githubusercontent.com/zongolia/rime-auto-deploy/my-skin-sync/onekey/install.ps1 | iex
```

缺 git / 小狼毫时会尝试用 winget 自动安装；最后触发小狼毫重新部署。

> Windows 小狼毫的皮肤走 `weasel.custom.yaml` 里的配色方案，不是 Linux fcitx5 的 `theme.conf + png` 目录，所以 147 个 fcitx5 主题不会搬到 Windows；个人配色方案、词库和固定词条都会同步。

## 为什么以后原作者更新不会冲掉我的词库和皮肤

脚本把两个 git 仓库**分开存放、互不覆盖**：

| 层 | 位置 | 来源 | 更新方式 |
|---|---|---|---|
| 上游雾凇配置 | Linux `~/.local/share/fcitx5/rime`<br>Windows `%APPDATA%\Rime` | `iDvel/rime-ice` | `git pull` |
| 个人词库/皮肤/配置 | Linux `~/.local/share/fcitx5/rime-my`<br>Windows `%LOCALAPPDATA%\Rime-my` | `zongolia/rime-auto-deploy@my-skin-sync` | `git pull` |

每次重跑同一条命令，会依次 pull 两边，再把个人层叠加到配置目录，并幂等补回 `rime_ice.dict.yaml` 的 `import_tables` 挂载行。因此：

- 上游雾凇更新了新词条、新 schema → 自动吃到；
- 上游有可能重置 `rime_ice.dict.yaml` → 自动重新挂上我的 5 个词库；
- 我的词库、皮肤、`custom_phrase.txt`、模糊拼音配置 → 每次原样叠回去，不会丢；
- `*.userdb`（打字习惯）、`installation.yaml`、`user.yaml` → 脚本从不触碰。

**更新频率**：想更新时重跑同一条命令即可，也可挂系统定时任务每月跑一次。

## 直接下载脚本

- [install.sh](./install.sh)
- [install.ps1](./install.ps1)

## 个人层内容

- `cn_dicts/medical_respiratory.dict.yaml`（呼吸内科 3,097 条）
- `cn_dicts/medical_icd_yibao.dict.yaml`（医保 ICD-10 J00–J99，1,456 条）
- `cn_dicts/medical_nuclear_lab.dict.yaml`（核医学/检验/影像/西药，2,720 条）
- `cn_dicts/medical_clinical.dict.yaml`（医疗文书/通用临床，4,706 条）
- `cn_dicts/sichuan_nanchong.dict.yaml`（南充本地词库）
- `my-skins/themes/`（147 个 fcitx5 皮肤，Linux）
- `custom/*.yaml`（模糊拼音、皮肤、快捷键定制）
- `my-skins/rime/custom_phrase.txt`（已脱敏固定词条）

## 与旧 installer.rb 的关系

原 fork 的 `installer.rb` / `deploy.rb` 依赖 Ruby 3，且升级模式会整目录备份重克隆，个人词库容易丢。新脚本完全绕开 Ruby，保留旧文件不影响使用。
