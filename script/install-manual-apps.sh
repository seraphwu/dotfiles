#!/usr/bin/env bash
# ==============================================================================
# script/install-manual-apps.sh
# 自動下載並安裝「未收錄於 Homebrew 官方倉庫」的 macOS 應用程式與字體
#
# 用法：
#   ./script/install-manual-apps.sh               # 安裝尚未安裝的項目
#   ./script/install-manual-apps.sh --upgrade     # 強制更新所有項目至最新版
#   ./script/install-manual-apps.sh rapidraw      # 僅安裝指定項目（支援：rapidraw / presence / concat / tietie / zev-hei）
# ==============================================================================

set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "⏭️  非 macOS 環境，略過手動應用程式安裝。"
  exit 0
fi

ARCH="$(uname -m)" # arm64 或 x86_64
UPGRADE=false
TARGETS=()

for arg in "$@"; do
  case "$arg" in
    --upgrade|-u) UPGRADE=true ;;
    --help|-h)
      sed -n '2,10p' "$0"
      exit 0
      ;;
    *) TARGETS+=("$arg") ;;
  esac
done

# 若未指定項目，預設處理全部
if [[ ${#TARGETS[@]} -eq 0 ]]; then
  TARGETS=(rapidraw presence concat tietie zev-hei)
fi

TMP_DIR="$(mktemp -d)"
MOUNTED_VOLS=()

cleanup() {
  for vol in "${MOUNTED_VOLS[@]:-}"; do
    [[ -n "$vol" && -d "$vol" ]] && hdiutil detach "$vol" -quiet 2>/dev/null || true
  done
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

# 透過 GitHub API 取得最新 Release 符合正則條件的下載網址與版本標籤
github_latest_asset() {
  local repo="$1"
  local pattern="$2"
  curl -fsSL "https://api.github.com/repos/${repo}/releases/latest" \
    | python3 -c "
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

# 安裝 .dmg 或 .zip 內的 .app 至 /Applications 並解除隔離屬性
install_app_archive() {
  local display_name="$1"
  local app_bundle="$2"
  local url="$3"
  local filename="$4"
  local dest="/Applications/${app_bundle}"
  local archive_path="${TMP_DIR}/${filename}"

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
    echo "   ❌ 在壓縮檔中找不到 ${app_bundle}"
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

  if [[ -d "/Applications/${app_bundle}" && "$UPGRADE" == "false" ]]; then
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

install_rapidraw() {
  local pat
  if [[ "$ARCH" == "arm64" ]]; then
    pat='^02_RapidRAW_.*_macos.*_aarch64\.dmg$'
  else
    pat='^02_RapidRAW_.*_macos.*_x64\.dmg$'
  fi
  install_github_app "RapidRAW" "RapidRAW.app" "CyberTimon/RapidRAW" "$pat"
}

install_presence() {
  install_github_app "Presence" "Presence.app" "chung223/Presence" '^Presence-.*\.zip$'
}

install_concat() {
  local pat
  if [[ "$ARCH" == "arm64" ]]; then
    pat='^Concat-.*-macos-arm64\.dmg$'
  else
    pat='^Concat-.*-macos-x86_64\.dmg$'
  fi
  install_github_app "Concat" "Concat.app" "jub0t/Concat" "$pat"
}

install_tietie() {
  if [[ -d "/Applications/Tietie.app" && "$UPGRADE" == "false" ]]; then
    echo "✅ [已安裝] Tietie 貼貼（加上 --upgrade 可強制更新）"
    return 0
  fi
  echo "📦 透過官方腳本安裝 Tietie 貼貼..."
  curl -fsSL https://raw.githubusercontent.com/KLWSharpe/tietie/main/install.sh | bash
  xattr -dr com.apple.quarantine "/Applications/Tietie.app" 2>/dev/null || true
}

install_zev_hei() {
  local font_dir="$HOME/Library/Fonts"
  mkdir -p "$font_dir"

  if ls "$font_dir"/ZevHeiTC* >/dev/null 2>&1 && [[ "$UPGRADE" == "false" ]]; then
    echo "✅ [已安裝] Zev Hei TC 宙黑體（加上 --upgrade 可強制更新）"
    return 0
  fi

  echo "📦 下載並安裝 Zev Hei TC 宙黑體（chiron-fonts/zev-hei-tc）..."
  local zip_path="${TMP_DIR}/zev-hei-tc.zip"
  local unpack_dir="${TMP_DIR}/zev-hei-tc"
  # 使用 GitHub zipball 端點自動對應倉庫預設分支（目前為 master）
  if ! curl -fL --progress-bar "https://api.github.com/repos/chiron-fonts/zev-hei-tc/zipball" -o "$zip_path"; then
    echo "   ❌ 下載 Zev Hei TC 壓縮檔失敗。"
    return 1
  fi
  mkdir -p "$unpack_dir"
  ditto -xk "$zip_path" "$unpack_dir"

  # 優先安裝可變字體（VAR），若結構不同則退回安裝所有 .otf/.ttf/.ttc
  local copied=0
  local var_dir
  var_dir="$(find "$unpack_dir" -type d -iname "var*" | head -n 1 || true)"
  if [[ -n "$var_dir" ]]; then
    while IFS= read -r f; do
      cp -f "$f" "$font_dir/"
      copied=$((copied + 1))
    done < <(find "$var_dir" -type f \( -name "*.otf" -o -name "*.ttf" -o -name "*.ttc" \))
  fi

  if [[ "$copied" -eq 0 ]]; then
    while IFS= read -r f; do
      cp -f "$f" "$font_dir/"
      copied=$((copied + 1))
    done < <(find "$unpack_dir" -type f \( -name "*.otf" -o -name "*.ttf" -o -name "*.ttc" \))
  fi

  if [[ "$copied" -gt 0 ]]; then
    echo "   ✅ 已安裝 ${copied} 個 Zev Hei TC 字體檔至 ${font_dir}"
  else
    echo "   ❌ 未在壓縮檔中找到字體檔，請檢查 repo 結構。"
    return 1
  fi
}

echo "🚀 開始處理非 Homebrew 軟體安裝（架構：${ARCH}，升級模式：${UPGRADE}）"
for item in "${TARGETS[@]}"; do
  case "$item" in
    rapidraw) install_rapidraw || true ;;
    presence) install_presence || true ;;
    concat)   install_concat   || true ;;
    tietie)   install_tietie   || true ;;
    zev-hei)  install_zev_hei  || true ;;
    *)
      echo "⚠️  未知項目：${item}（支援：rapidraw / presence / concat / tietie / zev-hei）"
      ;;
  esac
done

# ArcZip 僅透過官網分發，無法直接由 GitHub Releases 抓取
if [[ ! -d "/Applications/ArcZip.app" ]]; then
  echo "ℹ️  [官網下載] ArcZip 需從 https://arczip.app 手動下載安裝。"
else
  echo "✅ [已安裝] ArcZip"
fi

echo "🎉 非 Homebrew 軟體處理完成！"
