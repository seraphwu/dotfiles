#!/usr/bin/env bash
# ==============================================================================
# intel/install-intel.sh
# Intel Mac（含 2013 OCLP）專用全 CLI 自動安裝腳本（零依賴 Homebrew）
#
# 功能：
#   1. macports : 自動偵測 macOS 版本，從 GitHub 下載官方 MacPorts .pkg 並以 CLI 靜默安裝
#   2. cli      : 透過 MacPorts 純預編譯模式（port -b -N）批次安裝 intel/ports.txt
#   3. fonts    : 從 GitHub Releases 直裝主力字體 Maple Mono NF GenSen（楓泉等寬 月）
#   4. apps     : 從 GitHub Releases 自動安裝 10 款 Intel 輕量 GUI 應用程式
#
# 用法：
#   ./intel/install-intel.sh                  # 執行全部（macports → cli → fonts → apps）
#   ./intel/install-intel.sh --upgrade        # 強制更新 MacPorts、字體與所有輕量 GUI
#   ./intel/install-intel.sh --dry-run        # 僅測試檢查版本與下載網址匹配（不實際下載安裝）
#   ./intel/install-intel.sh macports         # 僅安裝 MacPorts .pkg
#   ./intel/install-intel.sh cli fonts apps   # 指定執行特定區塊
# ==============================================================================

set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "⏭️  非 macOS 環境，略過 Intel Mac 安裝腳本。"
  exit 0
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd -P)"
PORTS_FILE="${SCRIPT_DIR}/ports.txt"

UPGRADE=false
DRY_RUN=false
TARGETS=()

for arg in "$@"; do
  case "$arg" in
    --upgrade|-u) UPGRADE=true ;;
    --dry-run|-n) DRY_RUN=true ;;
    --help|-h)
      sed -n '2,18p' "$0"
      exit 0
      ;;
    *) TARGETS+=("$arg") ;;
  esac
done

if [[ ${#TARGETS[@]} -eq 0 ]]; then
  TARGETS=(macports cli fonts apps)
fi

export PATH="/opt/local/bin:/opt/local/sbin:$PATH"

TMP_DIR="$(mktemp -d)"
MOUNTED_VOLS=()

cleanup() {
  for vol in "${MOUNTED_VOLS[@]:-}"; do
    [[ -n "$vol" && -d "$vol" ]] && hdiutil detach "$vol" -quiet 2>/dev/null || true
  done
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

# ------------------------------------------------------------------------------
# 共用工具函式
# ------------------------------------------------------------------------------

# 透過 GitHub API 取得最新 Release 符合正則條件的下載網址
github_latest_asset() {
  local repo="$1"
  local pattern="$2"
  local payload
  payload="$(curl -fsSL "https://api.github.com/repos/${repo}/releases/latest")" || return 1
  printf '%s' "$payload" | python3 -c "
import sys, json, re
data = json.load(sys.stdin)
pat = re.compile(sys.argv[1])
tag = data.get('tag_name', 'unknown')
for asset in data.get('assets', []):
    if pat.search(asset.get('name', '')):
        print(tag + '|' + asset['browser_download_url'] + '|' + asset['name'])
        sys.exit(0)
sys.exit(1)
" "$pattern"
}

# 從多組 Release 列表篩選指定 tag 前綴的最新正式版資產（例如 bitwarden/clients 的 desktop-v*）
github_tagged_asset() {
  local repo="$1"
  local tag_prefix="$2"
  local pattern="$3"
  local payload
  payload="$(curl -fsSL "https://api.github.com/repos/${repo}/releases?per_page=40")" || return 1
  printf '%s' "$payload" | python3 -c "
import sys, json, re
releases = json.load(sys.stdin)
prefix = sys.argv[1]
pat = re.compile(sys.argv[2])
for rel in releases:
    if rel.get('draft') or rel.get('prerelease'):
        continue
    tag = rel.get('tag_name', '')
    if not tag.startswith(prefix):
        continue
    for asset in rel.get('assets', []):
        if pat.search(asset.get('name', '')):
            print(tag + '|' + asset['browser_download_url'] + '|' + asset['name'])
            sys.exit(0)
sys.exit(1)
" "$tag_prefix" "$pattern"
}

# 安裝 .dmg 或 .zip 內的 .app 至 /Applications 並解除隔離屬性
install_app_archive() {
  local display_name="$1"
  local app_bundle="$2"
  local url="$3"
  local filename="$4"
  local dest="/Applications/${app_bundle}"
  local archive_path="${TMP_DIR}/${filename}"

  if [[ "$DRY_RUN" == "true" ]]; then
    echo "   [DRY-RUN] 將下載 ${filename} -> ${dest}"
    echo "   [DRY-RUN] URL: ${url}"
    return 0
  fi

  echo "   ⬇️  下載 ${display_name}（${filename}）..."
  curl -fL --progress-bar "$url" -o "$archive_path"

  local src_app=""
  if [[ "$filename" == *.dmg ]]; then
    local mount_point="${TMP_DIR}/mnt_${RANDOM}"
    mkdir -p "$mount_point"
    hdiutil attach "$archive_path" -nobrowse -readonly -quiet -mountpoint "$mount_point"
    MOUNTED_VOLS+=("$mount_point")
    src_app="$(find "$mount_point" -maxdepth 2 -name "${app_bundle}" -type d | head -n 1)"
  elif [[ "$filename" == *.zip ]]; then
    local unpack_dir="${TMP_DIR}/zip_${RANDOM}"
    mkdir -p "$unpack_dir"
    ditto -xk "$archive_path" "$unpack_dir"
    src_app="$(find "$unpack_dir" -maxdepth 3 -name "${app_bundle}" -type d | head -n 1)"
  else
    echo "   ❌ 不支援的封裝格式：${filename}"
    return 1
  fi

  if [[ -z "$src_app" || ! -d "$src_app" ]]; then
    echo "   ❌ 在封裝檔中找不到 ${app_bundle}"
    return 1
  fi

  if [[ -d "$dest" ]]; then
    rm -rf "$dest"
  fi
  ditto "$src_app" "$dest"
  xattr -dr com.apple.quarantine "$dest" 2>/dev/null || true
  echo "   ✅ 已安裝 ${display_name} 至 ${dest}"
}

install_github_app() {
  local display_name="$1"
  local app_bundle="$2"
  local repo="$3"
  local pattern="$4"

  if [[ -d "/Applications/${app_bundle}" && "$UPGRADE" == "false" && "$DRY_RUN" == "false" ]]; then
    echo "✅ [已安裝] ${display_name}（加上 --upgrade 可強制更新）"
    return 0
  fi

  echo "📦 處理 ${display_name}（${repo}）..."
  local info
  if ! info="$(github_latest_asset "$repo" "$pattern")"; then
    echo "   ❌ 找不到符合條件的 macOS Release 資產（pattern: ${pattern}）"
    return 1
  fi

  local tag url filename
  IFS='|' read -r tag url filename <<< "$info"
  echo "   🔎 最新版本：${tag}"
  install_app_archive "$display_name" "$app_bundle" "$url" "$filename"
}

# ------------------------------------------------------------------------------
# 1. 全 CLI 自動安裝 MacPorts（.pkg）
# ------------------------------------------------------------------------------
install_macports() {
  echo "=================================================================="
  echo "⚓ Step 1: 檢查與安裝 MacPorts（全 CLI 模式）"
  echo "=================================================================="

  if ! xcode-select -p >/dev/null 2>&1; then
    echo "⚠️  尚未安裝 Xcode Command Line Tools，正在觸發安裝視窗..."
    if [[ "$DRY_RUN" == "false" ]]; then
      xcode-select --install || true
    fi
    echo "   👉 請完成 Xcode Command Line Tools 安裝後，再重新執行本腳本。"
    return 1
  fi

  if [[ -x "/opt/local/bin/port" && "$UPGRADE" == "false" && "$DRY_RUN" == "false" ]]; then
    echo "✅ [已安裝] MacPorts（$(/opt/local/bin/port version)）"
    return 0
  fi

  local os_ver major_ver pkg_pattern info tag url filename pkg_path
  os_ver="$(sw_vers -productVersion)"
  major_ver="$(echo "$os_ver" | cut -d. -f1)"
  pkg_pattern="^MacPorts-[0-9.]+-${major_ver}-[^.]+\\.pkg$"

  echo "🔎 偵測到 macOS ${os_ver}（主版本 ${major_ver}），正在查詢最新 MacPorts .pkg..."
  if ! info="$(github_latest_asset "macports/macports-base" "$pkg_pattern")"; then
    echo "❌ 找不到對應 macOS ${major_ver} 的 MacPorts .pkg（pattern: ${pkg_pattern}）。"
    echo "   👉 請手動至 https://github.com/macports/macports-base/releases 確認支援版本。"
    return 1
  fi

  IFS='|' read -r tag url filename <<< "$info"
  echo "   📦 找到官方安裝包：${filename}（${tag}）"

  if [[ "$DRY_RUN" == "true" ]]; then
    echo "   [DRY-RUN] 將下載並執行：sudo installer -pkg ${filename} -target /"
    echo "   [DRY-RUN] URL: ${url}"
    return 0
  fi

  pkg_path="${TMP_DIR}/${filename}"
  echo "   ⬇️  下載 ${filename}..."
  curl -fL --progress-bar "$url" -o "$pkg_path"

  echo "   🔐 正在透過 macOS installer CLI 靜默安裝 MacPorts（需要管理員密碼）..."
  sudo installer -pkg "$pkg_path" -target /

  if [[ -x "/opt/local/bin/port" ]]; then
    echo "   ✅ MacPorts 安裝完成：$(/opt/local/bin/port version)"
  else
    echo "   ❌ 未偵測到 /opt/local/bin/port，請檢查 installer 輸出。"
    return 1
  fi
}

# ------------------------------------------------------------------------------
# 2. 透過 MacPorts 純預編譯模式（-b）批次安裝 CLI 工具
# ------------------------------------------------------------------------------
install_cli_ports() {
  echo "=================================================================="
  echo "🧰 Step 2: 透過 MacPorts 純預編譯模式（-b）安裝輕量 CLI 工具"
  echo "=================================================================="

  if [[ ! -f "$PORTS_FILE" ]]; then
    echo "❌ 找不到清單檔：${PORTS_FILE}"
    return 1
  fi

  local ports=()
  while IFS= read -r line; do
    # 去除註解與前後空白
    line="${line%%#*}"
    line="$(echo "$line" | xargs)"
    [[ -n "$line" ]] && ports+=("$line")
  done < "$PORTS_FILE"

  echo "📋 清單共 ${#ports[@]} 項：${ports[*]}"

  if [[ "$DRY_RUN" == "true" ]]; then
    echo "   [DRY-RUN] 將執行：sudo /opt/local/bin/port selfupdate"
    echo "   [DRY-RUN] 將逐一以 sudo /opt/local/bin/port -b -N install 安裝上述項目"
    return 0
  fi

  if [[ ! -x "/opt/local/bin/port" ]]; then
    echo "⚠️  尚未安裝 MacPorts，請先執行 ./intel/install-intel.sh macports"
    return 1
  fi

  echo "🔄 更新 MacPorts 套件索引（sudo port selfupdate）..."
  sudo /opt/local/bin/port selfupdate

  local failed_ports=()
  for pkg in "${ports[@]}"; do
    if /opt/local/bin/port -q installed "$pkg" 2>/dev/null | grep -q "(active)"; then
      echo "✅ [已安裝] ${pkg}"
      continue
    fi
    echo "⬇️  安裝 ${pkg}（純預編譯二進位模式 -b）..."
    if ! sudo /opt/local/bin/port -b -N install "$pkg"; then
      echo "   ⚠️  ${pkg} 無法以預編譯包安裝（可能暫無此版本 binary archive），已安全略過避免耗時編譯。"
      failed_ports+=("$pkg")
    fi
  done

  if [[ "$UPGRADE" == "true" ]]; then
    echo "🔄 升級已安裝的 MacPorts 套件（純預編譯模式 -b）..."
    sudo /opt/local/bin/port -b -N upgrade outdated || true
  fi

  if [[ ${#failed_ports[@]} -gt 0 ]]; then
    echo "ℹ️  以下項目暫無預編譯包已略過：${failed_ports[*]}"
    echo "   ※ 若確認要從原始碼編譯，可手動執行：sudo port install <套件名>"
  fi
}

# ------------------------------------------------------------------------------
# 3. 直裝主力字體 Maple Mono NF GenSen（楓泉等寬 月）
# ------------------------------------------------------------------------------
install_maple_font() {
  echo "=================================================================="
  echo "🔤 Step 3: 安裝主力字體 Maple Mono NF GenSen（楓泉等寬 月）"
  echo "=================================================================="

  local font_dir="$HOME/Library/Fonts"
  mkdir -p "$font_dir"

  if [[ -f "${font_dir}/MapleMonoNFGenSen-Regular.ttf" && "$UPGRADE" == "false" && "$DRY_RUN" == "false" ]]; then
    echo "✅ [已安裝] Maple Mono NF GenSen（加上 --upgrade 可強制更新）"
    return 0
  fi

  local info tag url filename
  if ! info="$(github_latest_asset "seraphwu/maple-mono-nf-gensen" '\.zip$')"; then
    echo "❌ 找不到 seraphwu/maple-mono-nf-gensen 的 Release .zip 檔案。"
    return 1
  fi

  IFS='|' read -r tag url filename <<< "$info"
  echo "   🔎 最新字體版本：${tag}（${filename}）"

  if [[ "$DRY_RUN" == "true" ]]; then
    echo "   [DRY-RUN] 將下載 ${filename} 並安裝 .ttf/.otf 至 ${font_dir}"
    echo "   [DRY-RUN] URL: ${url}"
    return 0
  fi

  local zip_path="${TMP_DIR}/${filename}"
  local unpack_dir="${TMP_DIR}/maple-font"
  mkdir -p "$unpack_dir"

  echo "   ⬇️  下載 ${filename}..."
  curl -fL --progress-bar "$url" -o "$zip_path"
  ditto -xk "$zip_path" "$unpack_dir"

  local copied=0
  while IFS= read -r f; do
    cp -f "$f" "$font_dir/"
    copied=$((copied + 1))
  done < <(find "$unpack_dir" -type f \( -name "*.ttf" -o -name "*.otf" \))

  if [[ "$copied" -gt 0 ]]; then
    echo "   ✅ 已安裝 ${copied} 個 Maple Mono NF GenSen 字體檔至 ${font_dir}"
  else
    echo "   ❌ 未在壓縮檔中找到字體檔。"
    return 1
  fi
}

# ------------------------------------------------------------------------------
# 4. 自動安裝 Intel 輕量 GUI 應用程式（GitHub Releases，Universal / x64）
# ------------------------------------------------------------------------------
install_bitwarden_intel() {
  local display_name="Bitwarden"
  local app_bundle="Bitwarden.app"

  if [[ -d "/Applications/${app_bundle}" && "$UPGRADE" == "false" && "$DRY_RUN" == "false" ]]; then
    echo "✅ [已安裝] ${display_name}（加上 --upgrade 可強制更新）"
    return 0
  fi

  echo "📦 處理 ${display_name}（bitwarden/clients desktop-v*）..."
  local info
  if ! info="$(github_tagged_asset "bitwarden/clients" "desktop-v" '^Bitwarden-.*-(universal|x64)\.dmg$')"; then
    echo "   ❌ 找不到 Bitwarden macOS Intel/Universal .dmg（請至 https://bitwarden.com/download/ 手動下載）"
    return 1
  fi

  local tag url filename
  IFS='|' read -r tag url filename <<< "$info"
  echo "   🔎 最新版本：${tag}"
  install_app_archive "$display_name" "$app_bundle" "$url" "$filename"
}

install_intel_apps() {
  echo "=================================================================="
  echo "🖥️  Step 4: 安裝 2013 Intel 輕量 GUI 應用程式（GitHub Releases）"
  echo "=================================================================="

  # 老機器輕量工具（取代 Vorssaint）
  install_github_app "Hidden Bar" "Hidden Bar.app" "dwarvesf/hidden" '^Hidden-Bar-.*\.(dmg|zip)$' || true
  install_github_app "AltTab"     "AltTab.app"     "lwouis/alt-tab-macos" '^AltTab-.*\.zip$' || true
  install_github_app "Maccy"      "Maccy.app"      "p0deje/Maccy" '^Maccy\.app\.zip$' || true
  install_github_app "Mos"        "Mos.app"        "Caldis/Mos" '^Mos\.Versions\..*\.(dmg|zip)$' || true

  # 跨機核心生產力
  install_github_app "LocalSend"  "LocalSend.app"  "localsend/localsend" '^LocalSend-.*\.dmg$' || true
  install_github_app "Keka"       "Keka.app"       "aonez/Keka" '^Keka-[0-9.]+\.dmg$' || true
  install_github_app "IINA"       "IINA.app"       "iina/iina" '^IINA\.v.*\.dmg$' || true
  install_github_app "CotEditor"  "CotEditor.app"  "coteditor/CotEditor" '^CotEditor_.*\.dmg$' || true
  install_github_app "Obsidian"   "Obsidian.app"   "obsidianmd/obsidian-releases" '^Obsidian-[0-9.]+\.dmg$' || true
  install_bitwarden_intel || true
}

# ------------------------------------------------------------------------------
# 主流程
# ------------------------------------------------------------------------------
echo "🚀 啟動 Intel Mac 全 CLI 安裝腳本（架構：$(uname -m)，升級：${UPGRADE}，測試模式：${DRY_RUN}）"

for target in "${TARGETS[@]}"; do
  case "$target" in
    macports) install_macports || true ;;
    cli)      install_cli_ports || true ;;
    fonts)    install_maple_font || true ;;
    apps)     install_intel_apps || true ;;
    *)
      echo "⚠️  未知項目：${target}（支援：macports / cli / fonts / apps）"
      ;;
  esac
done

echo ""
echo "=================================================================="
echo "ℹ️  Intel Mac 額外官網／App Store 選配清單（依需求手動安裝）"
echo "=================================================================="
echo "  - Macs Fan Control（老機器散熱溫控必備）：https://crystalidea.com/macs-fan-control"
echo "  - AppCleaner（輕量移除殘留）：https://freemacsoft.net/appcleaner/"
echo "  - Shottr（輕量截圖與 OCR）：https://shottr.cc/"
echo "  - coconutBattery（電池健康度）：https://www.coconut-flavour.com/coconutbattery/"
echo "  - iTerm2（主力終端機）：https://iterm2.com/"
echo "  - Mac App Store：Magnet（視窗排列）、Amphetamine（防休眠）"
echo "=================================================================="
echo "🎉 Intel Mac 安裝流程結束！"
