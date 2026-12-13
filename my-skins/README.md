# 雾凇输入法皮肤 + 配置同步包

从 171 / 172 两台设备合并去重而来，供多设备同步使用。

## 内容
- `themes/` — 150 个 fcitx5 皮肤（已去重）
- `rime/` — 雾凇（rime_ice）配置 + custom_phrase（已脱敏，无个人词库/邮箱/手机/身份证）

## 使用方法（Linux + fcitx5 + 雾凇）
```bash
# 克隆本分支
git clone -b my-skin-sync https://github.com/zongolia/rime-auto-deploy.git
# 同步皮肤
cp -r my-skins/themes/* ~/.local/share/fcitx5/themes/
# 同步配置
cp -r my-skins/rime/* ~/.local/share/fcitx5/rime/
# 重新部署：右键 fcitx5 图标 → 重新部署
```

## 注意
- 个人词库（userdb）、installation.yaml、user.yaml 不含在此包中（设备相关，避免冲突）。
- custom_phrase.txt 中的个人邮箱/手机号/身份证词条已移除，请在本机自行补充。
