# Seraph Wu's Dotfiles

這份 Dotfiles 採用 **Monorepo** 架構，同時管理 **macOS** 與 **Windows** 的開發環境配置，並包含容器化的服務設定。
Modified from [Amo Wu does dotfiles](https://github.com/amowu/dotfiles) & [Holman's dotfiles](https://github.com/holman/dotfiles).

## 🚀 Overview

- **Cross-Platform**: 單一 Repo 同步管理雙平台設定。
- **Infrastructure as Code**:
  - **macOS (Apple Silicon)**: 使用 `Brewfile` (核心) 與 `Brewfile.fonts` (字體) 管理軟體，`script/install` 自動化部署。
  - **macOS (Intel / OCLP)**: 因應 Homebrew 停止支援 Intel 預編譯，改用 `intel/ports.txt`（MacPorts 純預編譯 `-b` 模式）與 `intel/install-intel.sh` 全 CLI 自動部署。
  - **Windows**: 使用 `scoopfile.json` 管理軟體，`windows/install.ps1` 自動化部署。
- **Security First**:
  - **SSH Strategy**: 採用 Bitwarden 管理私鑰，配合 `ssh-agent` 實現免密碼連線。
  - **Bitwarden**: 透過 Scoop/Brew 優先安裝，作為環境建置的基石。
- **Shell Customization**:
  - **Zsh (Mac)**: Powerlevel10k, Autosuggestions, Syntax-highlighting.
  - **PowerShell (Win)**: Oh My Posh, Terminal-Icons, Zoxide, PSFzf, Eza.
- **Self-Hosted Services**:
  - **Docker**: 內建 n8n + MySQL 的 Docker Compose 設定，支援跨平台運行與備份。

---

## 📂 Repository Structure

```text
/dotfiles
  ├── .gitattributes      # [Core] 強制定義換行規則 (LF/CRLF 防護)
  ├── .gitconfig          # [Win] Git 入口 (include git/gitconfig.shared + Windows 專屬設定)
  ├── git/
  │   ├── gitconfig.shared   # [Shared] 跨平台共用的 Git 設定
  │   └── gitconfig.symlink  # [Mac] Git 入口 (include gitconfig.shared + macOS 專屬設定)
  ├── ssh/config          # [Shared] SSH 設定 (GitHub 雙帳號：github.com / github-meijiasha)
  ├── docker/             # [Shared] 跨平台 Docker 服務 (n8n, MySQL)
  │   └── n8n/
  │       ├── scripts/    # 備份腳本 ([Win]backup.ps1 / [Mac]backup.sh)
  │       └── ...
  ├── windows/            # [Win] Windows 專屬設定
  │   ├── install.ps1     # [Win] 自動安裝腳本 (含 Docker/Scoop)
  │   ├── my-p10k.omp.json # [Win] Oh My Posh 提示字元主題（與 Mac p10k 統一）
  │   └── scoopfile.json  # [Win] 軟體清單
  ├── p10k/               # [Mac] Powerlevel10k 提示字元設定
  │   └── p10k.zsh.symlink
  ├── intel/              # [Mac Intel] Intel / OCLP 專屬方案（免 Homebrew）
  │   ├── ports.txt       # [Mac Intel] MacPorts 精選輕量 CLI 清單
  │   └── install-intel.sh # [Mac Intel] 全 CLI 安裝 MacPorts .pkg / CLI / 字體 / 輕量 GUI
  ├── script/             # [Mac] 安裝腳本
  │   ├── bootstrap       # [Mac] 初始化、套件管理器安裝與 Symlink（自動分流 arm64 / x86_64）
  │   ├── install         # [Mac] 軟體安裝（arm64 跑 Brewfile；x86_64 跑 intel/install-intel.sh）
  │   └── install-manual-apps.sh # [Mac Apple Silicon] 非 Homebrew 軟體自動安裝腳本
  ├── zsh/                # [Mac] Zsh 設定
  ├── Brewfile            # [Mac Apple Silicon] 核心軟體清單
  ├── Brewfile.fonts      # [Mac Apple Silicon] 字體清單 (獨立安裝)
  └── ...
```

---

## 🛠 Installation

由於本 Repo 使用 SSH 進行 Clone，且依賴 **Bitwarden** 管理金鑰，請務必遵守以下順序：

### 🟢 Step 0: Pre-installation (Bitwarden & Keys)

在拉取此 Repo 之前，請先安裝套件管理器與 Bitwarden，並還原 SSH 金鑰。

**Windows (PowerShell):**
```powershell
# 1. 安裝 Scoop
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser; irm get.scoop.sh | iex
# 1.1 Admin 安裝 Scoop
# source from: https://github.com/ScoopInstaller/Install?utm_source=copilot.com#for-admin
iex "& {$(irm get.scoop.sh)} -RunAsAdmin"
# 2. 安裝 Bitwarden
scoop bucket add extras; scoop install bitwarden
# 3. 登入 Bitwarden，取出 SSH Key 並放入 $env:USERPROFILE\.ssh\
# 4. 啟動 SSH Agent
Set-Service ssh-agent -StartupType Automatic; Start-Service ssh-agent; ssh-add $env:USERPROFILE\.ssh\id_ed25519
```

**macOS — Apple Silicon (Terminal):**
```bash
# 1. 安裝 Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
# 2. 安裝 Bitwarden
brew install --cask bitwarden
# 3. 登入 Bitwarden，取出 SSH Key 並放入 ~/.ssh/，執行 chmod 600
# 4. 加入 Agent
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
```

**macOS — Intel / OCLP (Terminal，免 Homebrew):**
```bash
# 1. 安裝 Apple 原生 Xcode Command Line Tools（取得預編譯 git）
xcode-select --install
# 2. 至 https://bitwarden.com/download/ 下載 macOS Intel 版 Bitwarden 還原 SSH Key 至 ~/.ssh/（chmod 600）
#    （或先用 HTTPS clone：git clone https://github.com/seraphwu/dotfiles.git ~/.dotfiles）
# 3. 加入 Agent
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
```

---

### 🪟 Windows Setup (Main)

**Prerequisites:**
- Windows 10 / 11
- **必須以系統管理員身分執行 PowerShell**

**Steps:**

1.  Clone repo:
    ```powershell
    cd $env:USERPROFILE
    git clone git@github.com:seraphwu/dotfiles.git .dotfiles
    ```

2.  Run installer:
    ```powershell
    cd .dotfiles\windows
    .\install.ps1
    ```

**腳本功能：**
- **系統層**: 透過 Winget 自動檢查並安裝 **Docker Desktop** (需重啟生效)。
- **工具層**: 還原 Scoop 所有 CLI 工具 (`git`, `oh-my-posh`, `eza`, `zoxide`...)。
- **設定層**: 自動備份舊 Profile，建立 Symlink 將設定檔指向此 Repo (包含 `.ssh/config`)。

---

### 🍎 macOS Setup (Main)

**Prerequisites:**
- macOS recent versions.
- Xcode Command Line Tools: `xcode-select --install`

**Steps:**

1.  Clone repo:
    ```bash
    git clone git@github.com:seraphwu/dotfiles.git ~/.dotfiles
    ```

2.  Run bootstrap (初始化環境與連結):
    ```bash
    cd ~/.dotfiles
    ./script/bootstrap
    ```

3.  Run install (安裝軟體):
    ```bash
    ./script/install
    ```

**腳本功能：**
- **Bootstrap**: 依晶片架構自動安裝套件管理器（Apple Silicon 裝 Homebrew；Intel 透過 CLI 下載並靜默安裝對應版本的 MacPorts `.pkg`），建立 Symlinks (包含 `.ssh/config`)，設定 macOS Defaults。
- **Install**:
  - **Apple Silicon (`arm64`)**：執行 `Brewfile`、`Brewfile.fonts` 與 `script/install-manual-apps.sh`。
  - **Intel Mac (`x86_64`)**：自動執行 `intel/install-intel.sh`（MacPorts 純預編譯 `-b` 安裝 `intel/ports.txt` ＋ 楓泉等寬字體 ＋ 10 款輕量 GUI）。

---

## 🐳 Docker Services (n8n)

本 Repo 包含 n8n + MySQL 的完整架構，設定檔位於 `docker/n8n/`。

### 啟動服務

```bash
cd ~/.dotfiles/docker/n8n  # (Windows: cd .dotfiles\docker\n8n)
cp .env.example .env       # 初次需建立設定檔並填入密碼
docker-compose up -d
```

### 資料備份 (Backup)

- **Windows**: 執行 `.\scripts\backup.ps1` (備份至 OneDrive)。
- **macOS**: 執行 `./scripts/backup.sh` (備份至 iCloud/OneDrive)。
- **備份內容**: SQL Dump, Workflows, Credentials, .env。

---

## 🎨 終端機提示字元設定（Powerlevel10k / Oh My Posh）

macOS（`p10k/p10k.zsh.symlink`）與 Windows（`windows/my-p10k.omp.json`）採用一致的視覺與互動設計：

- **版面配置**：保留 Powerline 色塊，採「**全放左側雙行**」並將**右側完全清空**，避免分屏擠壓與複製輸出干擾。
- **第 1 行核心**：`OS 圖示` → `時間 (HH:MM:SS)` → `帳號（非預設帳號才顯示）` → `工作目錄` → `Git 狀態`。
- **第 1 行環境（按需顯示，平常隱形）**：
  - 語言：`Python (venv / pyenv)`、`Node.js`、`Go`、`Ruby (rbenv)`（Windows 另支援 `Bun`）。
  - 雲端／基礎設施：`Terraform`、`AWS`、`GCP (gcloud)`、`Docker Context`。
- **第 1 行執行回饋（按需顯示）**：背景工作、`指令耗時 (>3 秒)`、`失敗狀態碼（僅錯誤時顯示）`。
- **第 2 行與瞬態收合**：打字時只顯示乾淨的 `❯`（成功綠／失敗紅）；按下 Enter 後歷史列自動收合成 `HH:MM:SS ❯ 指令`。
- **即時重載**：
  - **macOS**：`source ~/.p10k.zsh`
  - **Windows**：`reload-profile`

---

## 🍺 macOS 套件管理（Apple Silicon Homebrew ＋ Intel MacPorts 全 CLI 方案）

本 Repo 針對不同晶片架構自動分流套件管理策略：

### 1. Apple Silicon（M 系列）：`Brewfile`
[Brewfile](./Brewfile) 為 **Apple Silicon 專用清單**，並以 GitHub 開源現代工具為主力：

- **核心 CLI**：`mise`、`uv`、`zoxide`、`git-delta`、`yazi`、`superfile`、`herdr`、`mole`、`hf`、`llama.cpp`、`batt`、`yabai`、`skhd`、`caesiumclt`、`pandoc-crossref` 等。
- **核心字體**：**主力自製字體 `Maple Mono NF GenSen`（楓泉等寬 月）與 ButTaiwan 7 套臺灣繁體字體**；其餘大量擴充字體收錄於 `Brewfile.fonts`（含 `bpmf` 3 套注音字體、`font-tasa-*` 等）。
- **核心 GUI**：以 **`vorssaint`** 一套取代 17+ 獨立常駐小工具，依系統版本自動分流選單列管理（macOS 26 Tahoe 裝 **`thaw`**，macOS 15 及以下裝 **`jordanbaird-ice`**），並搭配 `ghostty`、`orbstack`、`bitwarden`、`obsidian`、`zotero`、`coteditor`、`meld`、`pearcleaner`、`grandperspective`、`mist`、`openusage`、`claude`、`lm-studio`、`comfy`、`openscreen`、`snapzy`、`handy`、`zen`、`google-chrome`、`microsoft-edge`、`ogdesign-eagle`、`openpencil`、`onlook`、`imageoptim`、`aerial`、`deskflow`、`rustdesk`、`iina`、`losslesscut`、`audacity` 等工具。
- **字體與終端統一（跨 macOS / Windows）**：
  - 主力字體 [`Maple Mono NF GenSen`](https://github.com/seraphwu/maple-mono-nf-gensen) 已同時接入 macOS `Brewfile`（Tap）與 Windows `windows/install.ps1`（Scoop Bucket 無條件必裝）。
  - iTerm2、Ghostty（`ghostty/config`）與 Windows Terminal 已統一預設此字體；VS Code 維持由 GitHub Settings Sync 同步。
- **非 Homebrew 軟體自動安裝腳本（`script/install-manual-apps.sh`，Apple Silicon）**：
  - 由 `./script/install` 自動執行，亦可單獨呼叫安裝或更新 **RapidRAW**、**Presence**、**Concat**、**Tietie 貼貼**與 **Zev Hei TC 宙黑體**（自動下載最新 Release、掛載安裝至 `/Applications` 並解除未公證隔離）：
    ```zsh
    ./script/install-manual-apps.sh             # 安裝尚未安裝的項目
    ./script/install-manual-apps.sh rapidraw    # 僅安裝單一項目
    ./script/install-manual-apps.sh --upgrade   # 強制升級全部至最新版
    ```
  - **ArcZip**（僅透過官網分發）：由 [arczip.app](https://arczip.app) 手動下載 `.dmg` 安裝。
- **Shell 與跨平台多語言環境（Zsh 優化 + 雙平台 `mise`）**：
  - **macOS（`zsh/zshrc.symlink`）**：已啟用 **Powerlevel10k Instant Prompt**、**`mise`**（取代慢速的 `nvm`/`rbenv` 並避免與 Homebrew Python 3.15 衝突）與 **`zoxide`**（與 Windows 統一輸入 `z` 跳轉目錄）；外掛與 `eza`/`bat`/`fzf` 別名皆依本機實際安裝狀態動態載入。
  - **Windows（`windows/Microsoft.PowerShell_profile.ps1` + `windows/install.ps1`）**：自動透過 Scoop 安裝並啟用 `mise`（`mise activate pwsh`）、將 `%LOCALAPPDATA%\mise\shims` 加入使用者 `PATH`，並自動執行 `mise install`。
  - **共用 `mise/config.toml`**：macOS 連結至 `~/.config/mise/config.toml`、Windows 連結至 `%LOCALAPPDATA%\mise\config.toml`，跨平台鎖定一致的穩定版 Python 3.12 與 Node LTS；Python 套件管理建議搭配 **`uv`**（`uv tool install` 裝全域工具、`uv venv` / `uv pip install` 管專案依賴，避免 PEP 668 報錯）。
  - **本機私密設定入口**：macOS 為 `~/.localrc`、Windows 為 `%USERPROFILE%\.powershell_local.ps1`（皆不納入 Git）。
  - **Git Diff 與比對工具**：macOS Git 已啟用 **`git-delta`**（並排語法高亮度 diff，未安裝時自動降級為 `less -FRX`）並以 **`meld`** 作為視覺化 diff / merge 工具（設定於 `git/gitconfig.shared` 與 `git/gitconfig.symlink`）。
- **套用與清理預覽**：
  ```zsh
  brew bundle --file=~/.dotfiles/Brewfile
  brew bundle cleanup --file=~/.dotfiles/Brewfile   # 預覽可清理的舊套件（不會直接刪除）
  ```
- **啟用 `batt` 充電上限（Apple Silicon）**：
  ```zsh
  sudo brew services start batt && batt limit 80
  ```

### 2. Intel Mac（含 2013 OCLP）：`intel/` 全 CLI 方案（免 Homebrew）

因應 Homebrew 自 **2026 年 9 月**起將 Intel macOS (`x86_64`) 降級為 Tier 3 並停止提供預編譯 Bottles（跑 `brew install` 會強制改從原始碼編譯而卡死或失敗），本 Repo 為 Intel Mac 建立完全獨立且**全程 CLI 自動化**的接班方案：

- **無縫整合**：在 Intel Mac 上同樣直接執行 `./script/bootstrap`（或 `./script/install`），系統會自動偵測 `x86_64` 並切換至 `intel/install-intel.sh`；日常執行 `bin/dot` 亦會自動改跑 `sudo port selfupdate`。
- **四段式全 CLI 自動部署（[`intel/install-intel.sh`](./intel/install-intel.sh)）**：
  1. **MacPorts `.pkg` 全 CLI 安裝**：自動偵測 `sw_vers` 主版本號，向 `macports/macports-base` GitHub Releases 抓取對應系統版本的最新 `.pkg`，並以 `sudo installer -pkg ... -target /` 靜默安裝。
  2. **純預編譯 CLI（[`intel/ports.txt`](./intel/ports.txt)）**：以 **`sudo port -b -N install`**（純二進位模式，絕不在老機器上從原始碼烤機編譯）安裝 17 個輕量主力 CLI（`git`、`git-delta`、`gh`、`lazygit`、`mise`、`uv`、`eza`、`bat`、`fd`、`ripgrep`、`fzf`、`zoxide`、`jq`、`tree`、`tmux`、`btop`、`unar`），與 Apple Silicon / Windows 工作流完全統一。
  3. **主力字體直裝**：從 `seraphwu/maple-mono-nf-gensen` Releases 自動下載安裝 **Maple Mono NF GenSen（楓泉等寬 月）** 至 `~/Library/Fonts/`。
  4. **2013 輕量 GUI 自動直裝**：從 GitHub Releases 自動抓裝 10 款支援 Universal / Intel 的輕量工具（`Hidden Bar`、`AltTab`、`Maccy`、`Mos`、`LocalSend`、`Keka`、`IINA`、`CotEditor`、`Obsidian`、`Bitwarden`），並於結束時列出其餘官網／App Store 選配連結（`Macs Fan Control`、`AppCleaner`、`Shottr`、`coconutBattery`、`iTerm2`、`Magnet`、`Amphetamine`）。
- **單獨呼叫與測試指令**：
  ```zsh
  ./intel/install-intel.sh                  # 執行全部（MacPorts .pkg → CLI → 字體 → 輕量 GUI）
  ./intel/install-intel.sh --dry-run        # 僅測試檢查版本與下載網址匹配（不實際下載安裝）
  ./intel/install-intel.sh --upgrade        # 升級 MacPorts 套件（-b 模式）、字體與輕量 GUI
  ./intel/install-intel.sh cli fonts        # 僅執行指定區塊（支援 macports / cli / fonts / apps）
  ```
- **排錯備忘（Sequoia + Xcode 16 CLT）**：若 MacPorts 偶爾因殘留舊 C++ 標頭檔報錯，執行 `sudo rm -rf /Library/Developer/CommandLineTools/usr/include/c++` 即可修復。

---

## ⚙️ Management

### Windows

- **新增軟體**: `scoop install <app>`
- **更新清單**: 執行 `scoop export > ~/.dotfiles/windows/scoopfile.json` 並 Commit。
- **修改設定**: 直接編輯 `~/.dotfiles/windows/Microsoft.PowerShell_profile.ps1`。

### macOS (Apple Silicon)

- **新增軟體**: `brew install <app>`
- **更新清單**: 手動維護 `Brewfile` (核心) 或 `Brewfile.fonts` (字體)。
- **修改設定**: 直接編輯 `~/.dotfiles/zsh/zshrc.symlink` 等檔案。
- **備註（Mackup）**：macOS 14 以上因系統偏好設定快取機制限制，已自 `Brewfile` 移除 Mackup，設定檔統一由本 Dotfiles 倉庫管理。

### macOS (Intel / OCLP)

- **新增 CLI 工具**: `sudo port -b install <pkg>`，並同步補入 `intel/ports.txt`。
- **更新全部 CLI（純預編譯）**: `sudo port selfupdate && sudo port -b upgrade outdated`。
- **更新字體與輕量 GUI**: `./intel/install-intel.sh --upgrade`。

---

## ❤️ Thanks

I forked [Amo Wu](https://github.com/amowu/dotfiles)'s dotfiles, which is forked from [Zach Holman](http://github.com/holman)'s excellent [dotfiles](http://github.com/holman/dotfiles).
