# 雾凇输入法一键安装 / 更新（Windows 10/11 + 小狼毫 Weasel，零 Ruby 依赖）
# 首次安装与后续更新用同一条 PowerShell 命令：
#   irm https://raw.githubusercontent.com/zongolia/rime-auto-deploy/my-skin-sync/onekey/install.ps1 | iex
#
# 设计：上游 iDvel/rime-ice 与个人层 zongolia/rime-auto-deploy@my-skin-sync
#       分别 git 管理，互不覆盖；每次运行 = 两边 pull + 重新叠加个人词库/配置。
# 说明：小狼毫的皮肤是 weasel.custom.yaml 里的配色方案，不是 Linux fcitx5 的
#       theme.conf + png 目录，故 Windows 端不搬 147 个 fcitx5 主题。

$ErrorActionPreference = 'Stop'
$Upstream = 'https://github.com/iDvel/rime-ice.git'
$Mine = 'https://github.com/zongolia/rime-auto-deploy.git'
$Branch = 'my-skin-sync'
$RimeDir = Join-Path $env:APPDATA 'Rime'
$OverlayDir = Join-Path $env:LOCALAPPDATA 'Rime-my'
$MyDicts = @('custom_dict_1', 'custom_dict_2', 'custom_dict_3', 'custom_dict_4', 'custom_dict_5', 'local_extra', 'local_extra_2')

function Say($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }
function Die($msg) { Write-Host "`n[ERROR] $msg" -ForegroundColor Red; exit 1 }

function Ensure-WingetApp($id, $name) {
  if (Get-Command winget -ErrorAction SilentlyContinue) {
    Write-Host "  用 winget 安装 $name ..."
    winget install --id $id -e --accept-source-agreements --accept-package-agreements --silent | Out-Null
  } else {
    Die "未安装 winget，请手动安装 $name 后重跑本脚本。"
  }
}

Say '[1/6] 检查 git 与小狼毫 Weasel'
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  Ensure-WingetApp 'Git.Git' 'Git'
  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + $env:Path
}
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Die 'git 仍不可用，请重新打开 PowerShell 再试。' }
$weasel = Get-ChildItem -Path @("$env:ProgramFiles\Rime", "${env:ProgramFiles(x86)}\Rime") -Filter 'WeaselDeployer.exe' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $weasel) {
  Ensure-WingetApp 'Rime.Weasel' '小狼毫 Weasel'
  $weasel = Get-ChildItem -Path @("$env:ProgramFiles\Rime", "${env:ProgramFiles(x86)}\Rime") -Filter 'WeaselDeployer.exe' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
}
if ($weasel) { Write-Host "  小狼毫: $($weasel.FullName)" } else { Write-Host '  未找到 WeaselDeployer.exe，最后需手动右键托盘「重新部署」' -ForegroundColor Yellow }

Say '[2/6] 同步上游雾凇配置 (iDvel/rime-ice)'
if (Test-Path (Join-Path $RimeDir '.git')) {
  git -C $RimeDir pull --ff-only --quiet
  if ($LASTEXITCODE -ne 0) { Write-Host '  (上游 pull 失败，继续使用本地版本)' -ForegroundColor Yellow }
} else {
  if ((Test-Path $RimeDir) -and ((Get-ChildItem $RimeDir -Force | Measure-Object).Count -gt 0)) {
    $backup = "$RimeDir.bak.$(Get-Date -Format yyyyMMdd_HHmmss)"
    Move-Item $RimeDir $backup
    Write-Host "  已有非 git 配置目录，备份到 $backup"
  }
  git clone --depth=1 --quiet $Upstream $RimeDir
  if ($LASTEXITCODE -ne 0) { Die '克隆上游 rime-ice 失败，检查网络或代理。' }
}
Write-Host "  上游 HEAD: $(git -C $RimeDir rev-parse --short HEAD)"

Say "[3/6] 同步个人层 (zongolia/rime-auto-deploy@$Branch)"
if (Test-Path (Join-Path $OverlayDir '.git')) {
  git -C $OverlayDir fetch --quiet origin $Branch
  git -C $OverlayDir checkout --quiet $Branch
  git -C $OverlayDir reset --hard --quiet "origin/$Branch"
} else {
  git clone --depth=1 --branch $Branch --quiet $Mine $OverlayDir
  if ($LASTEXITCODE -ne 0) { Die '克隆个人层失败，检查网络或代理。' }
}
Write-Host "  个人层 HEAD: $(git -C $OverlayDir rev-parse --short HEAD)"

Say '[4/6] 叠加个人词库 / 配置（不动 userdb / installation.yaml / user.yaml）'
New-Item -ItemType Directory -Force -Path (Join-Path $RimeDir 'cn_dicts') | Out-Null
foreach ($d in $MyDicts) {
  $src = Join-Path $OverlayDir "cn_dicts\$d.dict.yaml"
  if (Test-Path $src) { Copy-Item $src (Join-Path $RimeDir 'cn_dicts') -Force }
}
Get-ChildItem (Join-Path $OverlayDir 'custom') -Filter '*.yaml' -ErrorAction SilentlyContinue | ForEach-Object {
  Copy-Item $_.FullName $RimeDir -Force
}
$phrase = Join-Path $OverlayDir 'my-skins\rime\custom_phrase.txt'
if (Test-Path $phrase) { Copy-Item $phrase $RimeDir -Force }

$ice = Join-Path $RimeDir 'rime_ice.dict.yaml'
if (-not (Test-Path $ice)) { Die "上游配置里缺少 $ice" }
$lines = Get-Content -LiteralPath $ice -Encoding UTF8
$idx = [Array]::FindIndex($lines, [Predicate[string]] { param($l) $l.StartsWith('import_tables:') })
if ($idx -lt 0) { Die 'rime_ice.dict.yaml 缺少 import_tables:' }
$wanted = $MyDicts | ForEach-Object { "  - cn_dicts/$_" }
$wantedTrim = $wanted | ForEach-Object { $_.Trim() }
$lines = @($lines | Where-Object { $wantedTrim -notcontains $_.Trim() })
$out = New-Object System.Collections.Generic.List[string]
for ($i = 0; $i -le $idx; $i++) { $out.Add($lines[$i]) }
foreach ($w in $wanted) { $out.Add($w) }
for ($i = $idx + 1; $i -lt $lines.Count; $i++) { $out.Add($lines[$i]) }
[System.IO.File]::WriteAllLines($ice, $out, (New-Object System.Text.UTF8Encoding $false))
Write-Host "  已挂载词库: $($MyDicts -join ', ')"

Say '[5/6] 触发小狼毫重新部署'
$bin = Join-Path $RimeDir 'build\rime_ice.table.bin'
if (Test-Path $bin) { Remove-Item $bin -Force -ErrorAction SilentlyContinue }
if ($weasel) {
  $p = Start-Process -FilePath $weasel.FullName -ArgumentList '/reload' -PassThru -NoNewWindow -ErrorAction SilentlyContinue
  if ($p) { if (-not $p.WaitForExit(30000)) { $p.Kill() } }
  Write-Host '  已调用 WeaselDeployer.exe'
} else {
  Write-Host '  请右键任务栏小狼毫图标 → 重新部署' -ForegroundColor Yellow
}

Say '[6/6] 完成'
Write-Host @"

配置目录: $RimeDir
个人层:   $OverlayDir
上游仓库: $Upstream

以后同时更新「雾凇官方配置 + 我的词库/皮肤」，重跑同一条命令即可：
  irm https://raw.githubusercontent.com/zongolia/rime-auto-deploy/my-skin-sync/onekey/install.ps1 | iex

注意：Windows 小狼毫的皮肤是配色方案（weasel.custom.yaml），
      147 个 fcitx5 主题目录仅供 Linux 使用，不会搬到 Windows。
"@
