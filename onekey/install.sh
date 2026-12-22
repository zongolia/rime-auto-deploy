#!/usr/bin/env bash
# 雾凇输入法一键安装 / 更新（Linux + fcitx5，零 Ruby 依赖）
# 首次安装与后续更新用同一条命令：
#   curl -fsSL https://raw.githubusercontent.com/zongolia/rime-auto-deploy/my-skin-sync/onekey/install.sh | bash
#
# 设计：上游 iDvel/rime-ice 与个人层 zongolia/rime-auto-deploy@my-skin-sync
#       分别 git 管理，互不覆盖；每次运行 = 两边 pull + 重新叠加个人词库/皮肤。
set -euo pipefail

UPSTREAM="https://github.com/iDvel/rime-ice.git"
MINE="https://github.com/zongolia/rime-auto-deploy.git"
BRANCH="my-skin-sync"
RIME_DIR="${HOME}/.local/share/fcitx5/rime"
OVERLAY_DIR="${HOME}/.local/share/fcitx5/rime-my"
THEMES_DIR="${HOME}/.local/share/fcitx5/themes"
MY_DICTS=(custom_dict_1 custom_dict_2 custom_dict_3 custom_dict_4 custom_dict_5 local_extra local_extra_2)

say() { printf '\n==> %s\n' "$*"; }
die() { printf '\n[ERROR] %s\n' "$*" >&2; exit 1; }

command -v git >/dev/null 2>&1 || die "未安装 git，请先安装 git 后重跑本脚本。"

say "[1/6] 检查 fcitx5-rime"
if ! command -v rime_deployer >/dev/null 2>&1; then
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update -qq
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq fcitx5 fcitx5-rime
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y fcitx5 fcitx5-rime
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --noconfirm fcitx5 fcitx5-rime
  elif command -v zypper >/dev/null 2>&1; then
    sudo zypper install -y fcitx5 fcitx5-rime
  else
    die "无法自动识别包管理器，请手动安装 fcitx5-rime 后重跑。"
  fi
fi
echo "rime_deployer: $(command -v rime_deployer)"

say "[2/6] 同步上游雾凇配置 (iDvel/rime-ice)"
if [ -d "$RIME_DIR/.git" ]; then
  git -C "$RIME_DIR" pull --ff-only --quiet || echo "  (上游 pull 失败，继续使用本地版本)"
else
  if [ -d "$RIME_DIR" ] && [ -n "$(ls -A "$RIME_DIR" 2>/dev/null)" ]; then
    BACKUP="${RIME_DIR}.bak.$(date +%Y%m%d_%H%M%S)"
    mv "$RIME_DIR" "$BACKUP"
    echo "  已有非 git 配置目录，已备份到 $BACKUP"
  fi
  git clone --depth=1 --quiet "$UPSTREAM" "$RIME_DIR"
fi
echo "上游 HEAD: $(git -C "$RIME_DIR" rev-parse --short HEAD)"

say "[3/6] 同步个人层词库与皮肤 (zongolia/rime-auto-deploy@${BRANCH})"
if [ -d "$OVERLAY_DIR/.git" ]; then
  git -C "$OVERLAY_DIR" fetch --quiet origin "$BRANCH"
  git -C "$OVERLAY_DIR" checkout --quiet "$BRANCH"
  git -C "$OVERLAY_DIR" reset --hard --quiet "origin/$BRANCH"
else
  git clone --depth=1 --branch "$BRANCH" --quiet "$MINE" "$OVERLAY_DIR"
fi
echo "个人层 HEAD: $(git -C "$OVERLAY_DIR" rev-parse --short HEAD)"

say "[4/6] 叠加个人词库 / 配置 / 皮肤（不动 userdb / installation.yaml / user.yaml）"
mkdir -p "$RIME_DIR/cn_dicts" "$THEMES_DIR"
for d in "${MY_DICTS[@]}"; do
  [ -f "$OVERLAY_DIR/cn_dicts/${d}.dict.yaml" ] && cp -f "$OVERLAY_DIR/cn_dicts/${d}.dict.yaml" "$RIME_DIR/cn_dicts/"
done
# 个人自定义 yaml（模糊拼音、皮肤、快捷键）覆盖上游同名 .custom.yaml
for f in "$OVERLAY_DIR"/custom/*.yaml; do
  [ -f "$f" ] && cp -f "$f" "$RIME_DIR/"
done
# 已脱敏的个人固定词条
[ -f "$OVERLAY_DIR/my-skins/rime/custom_phrase.txt" ] && \
  cp -f "$OVERLAY_DIR/my-skins/rime/custom_phrase.txt" "$RIME_DIR/"
# fcitx5 皮肤主题（仅 Linux 格式）
if [ -d "$OVERLAY_DIR/my-skins/themes" ]; then
  cp -rf "$OVERLAY_DIR/my-skins/themes/." "$THEMES_DIR/" 2>/dev/null || true
fi

# 幂等挂载词库到 rime_ice.dict.yaml 的 import_tables
ICE="$RIME_DIR/rime_ice.dict.yaml"
if [ ! -f "$ICE" ]; then
  die "上游配置里没有 $ICE，请检查上游仓库结构。"
fi
python3 - "$ICE" "${MY_DICTS[@]}" <<'PYEOF'
import sys
p = sys.argv[1]
wanted = ['  - cn_dicts/' + d for d in sys.argv[2:]]
lines = open(p, encoding='utf-8').read().splitlines()
idx = next((i for i, l in enumerate(lines) if l.startswith('import_tables:')), None)
if idx is None:
    raise SystemExit('rime_ice.dict.yaml 缺少 import_tables:')
# 去掉旧的重复挂载行，统一插在 import_tables: 之后
lines = [l for l in lines if l.strip() not in {w.strip() for w in wanted}]
for j, w in enumerate(wanted):
    lines.insert(idx + 1 + j, w)
open(p, 'w', encoding='utf-8').write('\n'.join(lines) + '\n')
PYEOF
echo "已挂载词库: ${MY_DICTS[*]}"

say "[5/6] 重新编译词库"
rm -f "$RIME_DIR/build/rime_ice.table.bin"
rime_deployer --build "$RIME_DIR" >/dev/null 2>&1 || die "rime_deployer 编译失败，请手动运行 rime_deployer --build $RIME_DIR 查看报错。"
echo "编译完成"

say "[6/6] 重启 fcitx5 并切回 rime"
if [ "${ONEKEY_NO_RESTART:-0}" = "1" ]; then
  echo "  ONEKEY_NO_RESTART=1，跳过重启"
elif [ -n "${XDG_RUNTIME_DIR:-}" ] || [ -n "${DISPLAY:-}" ] || [ -n "${WAYLAND_DISPLAY:-}" ]; then
  export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
  export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=${XDG_RUNTIME_DIR}/bus}"
  pkill -u "$(id -un)" -x fcitx5 2>/dev/null || true
  sleep 1
  nohup fcitx5 -d >/dev/null 2>&1 &
  sleep 2
  fcitx5-remote -s rime 2>/dev/null || true
  echo "当前输入法: $(fcitx5-remote -n 2>/dev/null || echo 'fcitx5-remote 不可用')"
else
  echo "  非图形会话，跳过重启；请在桌面会话里执行 rime_deployer 或重新登录。"
fi

cat <<'EOF'

=== 完成 ===
以后想同时更新「雾凇官方配置 + 我的词库/皮肤」，重跑同一条命令即可：
  curl -fsSL https://raw.githubusercontent.com/zongolia/rime-auto-deploy/my-skin-sync/onekey/install.sh | bash

上游仓库: https://github.com/iDvel/rime-ice
个人层:   https://github.com/zongolia/rime-auto-deploy (my-skin-sync)
EOF
