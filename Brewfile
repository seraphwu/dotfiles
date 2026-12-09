# 使用 brew bundle dump --describe --force --file="~/Brewfile" 可匯出含說明之清單
# 架構：三段式分流
#   1. [GLOBAL]        Apple Silicon 與 Intel 2013 共用（CLI、基礎字體、跨機 App）
#   2. [APPLE SILICON] M 系列專用（以 Vorssaint 整合 17+ 系統小工具、OrbStack、OpenScreen 等）
#   3. [INTEL 2013]    老機器專用（無法執行 Vorssaint / Ice，補回必備輕量單體工具）

tap "asmvik/formulae"                   # yabai 與 skhd 官方套件庫（原 koekeishiya/formulae）
tap "bigwig-club/brew"                  # uPic 圖床工具第三方套件庫
tap "buo/cask-upgrade"                  # 提供 brew cu 批次升級所有 Cask 軟體
tap "deskflow/tap"                      # Deskflow 跨機鍵鼠共用官方套件庫
tap "sass/sass"                         # Dart Sass 官方套件庫
tap "seraphwu/maple-gensen", "https://github.com/seraphwu/maple-mono-nf-gensen" # 楓泉等寬 月 自製字體 Tap
tap "skatkov/tap"                       # DevTUI 開發者工具箱官方套件庫

# ==============================================================================
# [GLOBAL] 核心 CLI 工具（兩台共用）
# ==============================================================================
# --- 版本控制與開發工具 ---
brew "git"                              # 分散式版本控制系統
brew "git-delta"                        # 支援語法高亮度與並排檢視的現代 Git Diff 分頁器
brew "gh"                               # GitHub 官方命令列工具
brew "lazygit"                          # 終端機互動式 Git 圖形介面
brew "go"                               # Go 語言編譯器與開發工具鏈
brew "mise"                             # 整合型多語言版本管理（取代 nvm / pyenv / rbenv）
brew "uv"                               # 極速 Python 套件與虛擬環境管理（取代 pipx / venv）
brew "pnpm"                             # 高效能節省磁碟空間的 Node.js 套件管理器
brew "sass/sass/sass"                   # Dart Sass CSS 預處理器
brew "gemini-cli"                       # Google Gemini 命令列 AI 助理
brew "hf"                               # Hugging Face 官方模型與資料集 CLI 工具
cask "antigravity-cli"                  # Google Antigravity 命令列工具
cask "skatkov/tap/devtui"               # 開發者多合一終端工具箱（編碼、格式轉換、雜湊等）

# --- 檔案搜尋、檢視與導航 ---
brew "bat"                              # 支援語法高亮度與 Git 狀態的 cat 現代替代品
brew "eza"                              # 支援圖示與樹狀檢視的 ls 現代替代品
brew "fd"                               # 快速且直覺的 find 現代替代品
brew "ripgrep"                          # 極速遞迴全文搜尋工具（grep 現代替代品）
brew "fzf"                              # 命令列通用模糊搜尋器
brew "zoxide"                           # 智慧目錄跳轉工具（取代 autojump，與 Windows 統一）
brew "tree"                             # 以樹狀結構列出資料夾內容
brew "yazi"                             # Rust 開發的高速終端機檔案管理器
brew "superfile"                        # Go 開發的現代終端機檔案管理器
brew "helix"                            # 內建 LSP 與多重游標的輕量終端編輯器
brew "jq"                               # 命令列 JSON 查詢與處理工具

# --- Shell 與終端環境 ---
brew "bash"                             # 新版 GNU Bash Shell
brew "zsh"                              # Z Shell（主力互動式 Shell）
brew "tmux"                             # 終端機視窗分割與背景會話多工器
brew "herdr"                            # 終端機內建 AI Agent 多工與工作區管理器
brew "coreutils"                        # GNU 核心命令列工具組（如 gls / gdate 等）
brew "findutils"                        # GNU find / xargs / locate 工具組
brew "grc"                              # 通用指令輸出自動上色工具
brew "stow"                             # 透過符號連結管理設定檔與套件
brew "btop"                             # 終端機即時系統資源監控面板
brew "mole"                             # 開源互動式 macOS 系統清理、空間分析與維護 TUI 工具
brew "trash", link: true                # 安全將檔案移至 macOS 垃圾桶（取代 rm）
brew "m-cli"                            # macOS 系統設定與操作瑞士刀 CLI
brew "duti"                             # 透過指令批次設定副檔名預設開啟程式
brew "mas"                              # Mac App Store 命令列安裝與更新工具

# --- 網路、同步與安全 ---
brew "curlie"                           # 結合 curl 效能與 HTTPie 易用介面的 HTTP 用戶端
brew "wget"                             # 命令列檔案下載工具（支援續傳與遞迴）
brew "gnupg"                            # GPG 加密與 Git Commit 數位簽章工具
brew "openvpn"                          # 開源 VPN 連線用戶端
brew "ssh-copy-id"                      # 快速將本機 SSH 公鑰部署至遠端伺服器
brew "dnsmasq", restart_service: :changed # 輕量本機 DNS 轉發與開發網域解析服務
brew "scrcpy"                           # 透過 USB/Wi-Fi 低延遲投影與控制 Android 裝置

# --- 影音、文件、壓縮與轉檔 ---
brew "ffmpeg"                           # 全功能影音編解碼、轉檔與串流處理引擎
brew "ffmpegthumbnailer"                # 輕量影片縮圖產生器（供檔案管理器預覽使用）
brew "handbrake", link: false           # HandBrake 影片轉檔命令列核心
brew "mkvtoolnix"                       # MKV 影片封裝、音軌與字幕抽換工具組
brew "imagemagick"                      # 命令列批次圖片處理與格式轉換工具
brew "caesiumclt"                       # 開源高速批次圖片壓縮命令列工具（支援有損／無損）
brew "exiftool"                         # 讀取、修改與清除圖片／影音 EXIF 中繼資料
brew "yt-dlp"                           # 強大的各大影音平台影片下載工具
brew "gallery-dl"                       # 各大圖床與社群網站相簿批次下載工具
brew "hugo"                             # Go 開發的高速靜態網站／部落格產生器
brew "pandoc"                           # 萬用文件格式轉換器（Markdown / Word / PDF 等）
brew "pandoc-crossref"                  # Pandoc 圖表、章節與方程式交叉引用擴充濾鏡
brew "opencc"                           # 開放中文轉換工具（繁簡與兩岸用詞轉換）
brew "sevenzip"                         # 7-Zip 高壓縮率歸檔與解壓縮 CLI
brew "unar"                             # 萬用解壓縮 CLI（自動偵測並修正中文檔名亂碼）

# ==============================================================================
# [GLOBAL] 核心必裝字體（其餘大量字體請見 Brewfile.fonts）
# ==============================================================================
cask "seraphwu/maple-gensen/font-maple-mono-nf-gensen" # 楓泉等寬 月（Maple Mono NF + 台灣源泉圓體，2:1 等寬主力字體）
cask "font-jetbrains-maple-mono-nf"     # JetBrains + Maple Mono 等寬合體程式字體（含 Nerd Font）
cask "font-maple-mono-nf-cn"            # Maple Mono 圓潤風格等寬程式字體（含中文與 Nerd Font）
cask "font-noto-sans-cjk"               # Google 思源黑體（中日韓無襯線體）
cask "font-noto-serif-cjk"              # Google 思源宋體（中日韓襯線體）
cask "font-noto-nerd-font"              # Noto 字體 Nerd Font 圖示修補版
cask "font-iosevka-nerd-font"           # Iosevka 窄版高密度等寬程式字體（含 Nerd Font）
cask "font-iosevka-term-nerd-font"      # Iosevka 終端機專用最佳化等寬字體（含 Nerd Font）
cask "font-iansui"                      # ButTaiwan 芫荽體（台灣手寫楷書風格開源繁中字體）
cask "font-genyomin"                    # ButTaiwan 源樣明體（台灣傳統印刷風格開源明體）
cask "font-gensenrounded"               # ButTaiwan 源泉圓體（台灣溫潤風格開源圓體）
cask "font-gensekigothic"               # ButTaiwan 源石黑體（台灣復古現代開源黑體）
cask "font-genyogothic"                 # ButTaiwan 源樣黑體（台灣標準字形開源黑體）
cask "font-genwanmin"                   # ButTaiwan 源雲明體（台灣古典韻味開源明體）
cask "font-genryumin"                   # ButTaiwan 源流明體（台灣現代修長開源明體）

# ==============================================================================
# [GLOBAL] 兩台共用的核心 GUI 應用程式
# ==============================================================================
# --- 系統、安全與同步 ---
cask "bitwarden"                        # 跨平台開源密碼與 SSH 金鑰管理器
cask "syncthing-app"                    # 去中心化點對點跨裝置檔案即時同步
cask "localsend"                        # 跨平台區域網路免網路線高速傳檔（AirDrop 替代）
cask "deskflow/tap/deskflow"            # 開源跨電腦鍵盤滑鼠共用工具（Synergy / Barrier 後繼）
cask "rustdesk"                         # 開源跨平台高速遠端桌面控制工具
cask "anydesk"                          # 輕量跨平台遠端桌面連線軟體
cask "switchkey"                        # 依使用中 App 自動記憶並切換輸入法
cask "switchhosts"                      # 快速切換與管理本機／遠端 Hosts 規則
cask "openinterminal"                   # 從 Finder 工具列一鍵在目前路徑開啟終端機
cask "apparency"                        # 檢視 macOS 應用程式簽章、權限與封裝結構
cask "applite"                          # Homebrew Cask 圖形化應用程式商店與更新介面
cask "pearcleaner"                      # 開源深度 App 卸載、孤兒殘留掃描與 Homebrew 視覺管理
cask "grandperspective"                 # 開源磁碟空間佔用樹狀圖視覺化分析工具
cask "mounty"                           # 啟用 macOS 原生 NTFS 外接硬碟讀寫掛載
cask "keka"                             # macOS 輕量全能壓縮與解壓縮工具
cask "aerial"                           # 開源 Apple TV 4K 空拍螢幕保護程式（含極簡時鐘）

# --- 生產力與工作流 ---
cask "obsidian"                         # 本地 Markdown 雙向連結個人知識庫核心
cask "notion-calendar"                  # 整合 Google 行事曆與 Notion 的現代行事曆
cask "itsycal"                          # 駐留選單列的極輕量月曆與行程檢視器
cask "reminders-menubar"                # 從選單列快速檢視與新增 Apple 提醒事項
cask "popclip"                          # 選取文字即彈出複製、翻譯、搜尋等快捷動作列
cask "keyclu"                           # 長按修飾鍵即顯示目前 App 所有快捷鍵總覽
cask "keycastr"                         # 錄影或簡報時在螢幕即時顯示按下的快捷鍵
cask "netnewswire"                      # 原生輕量開源 RSS 閱讀器
cask "calibre"                          # 電子書書庫管理、閱讀與格式轉檔工具
cask "zotero"                           # 開源學術文獻收集、管理與引用書目工具
cask "bigwig-club/brew/upic"            # 截圖與圖片快速上傳至自訂圖床工具

# --- 開發、檔案與瀏覽 ---
cask "iterm2"                           # 功能完整的 macOS 主力終端機模擬器
cask "visual-studio-code"               # Microsoft 主力程式碼編輯器與 IDE
cask "zed"                              # Rust 打造的高效能現代程式碼編輯器
cask "coteditor"                        # macOS 原生極速開源純文字與程式碼編輯器
cask "meld"                             # 開源跨平台視覺化檔案／資料夾三向差異比對與合併工具
cask "marta"                            # 原生極速雙欄檔案管理器
cask "cyberduck"                        # 支援 FTP / SFTP / S3 / 雲端硬碟的檔案傳輸工具
cask "tor-browser"                      # 透過洋蔥路由保護隱私的匿名瀏覽器
cask "welly"                            # macOS 原生 BBS 連線軟體（PTT 等站台）

# --- QuickLook 現代擴充（macOS 15+ 相容） ---
cask "glance-chamburr", args: { no_quarantine: true }  # QuickLook 多格式預覽擴充（Markdown / JSON / 程式碼等）
cask "syntax-highlight", args: { no_quarantine: true } # QuickLook 程式碼語法高亮度預覽擴充

# --- 影音與下載 ---
cask "iina"                             # macOS 原生介面、基於 mpv 的現代全能播放器
cask "losslesscut"                      # 不重新編碼的極速無損影片裁切與合併工具
cask "handbrake-app"                    # 開源跨平台影片壓縮與格式轉檔圖形介面
cask "aegisub"                          # 專業字幕時間軸校對與特效編輯器
cask "audacity"                         # 開源跨平台多軌音訊錄製與後製編輯軟體
cask "imageoptim"                       # macOS 經典開源拖放圖片無損壓縮工具（取代 Squash）
cask "kodi"                             # 開源家庭劇院與影音媒體中心
cask "qbittorrent"                      # 乾淨無廣告的開源 BT 下載用戶端

# --- 共用 Mac App Store ---
mas "Anybox", id: 1449414000            # 跨裝置書籤、筆記與稍後閱讀整理庫
mas "Folder Preview", id: 1456957248    # 按空白鍵用 QuickLook 直接預覽資料夾內部檔案

# ==============================================================================
# [APPLE SILICON] M 系列專用
# 說明：安裝 Vorssaint 一套整合剪貼簿、視窗切換/排列、Dock 預覽、系統監控、
#       滑鼠捲動、外接亮度、防休眠、取色器、截圖、靈動島與解除安裝器。
# ==============================================================================
if Hardware::CPU.arm?
  # --- 系統核心整合與終端 ---
  cask "vorssaint"                      # 全能模組化選單列工具箱（取代 17+ 獨立常駐小工具）
  if MacOS.version >= :tahoe
    cask "thaw"                         # 開源選單列圖示摺疊與隱藏管理（macOS 26 Tahoe 專用，Ice 活躍分支）
  else
    cask "jordanbaird-ice"              # 開源選單列圖示摺疊與隱藏管理（macOS 14–15 適用）
  end
  cask "ghostty"                        # 新世代原生 GPU 加速極速終端機
  brew "batt"                           # Apple Silicon 開源電池充電上限控制（取代 AlDente）
  brew "yabai"                          # macOS 動態平鋪式視窗管理器（Tiling WM）
  brew "skhd"                           # 搭配 yabai 使用的輕量全域快捷鍵守護程式
  cask "mist"                           # 開源 macOS 韌體與完整安裝映像檔下載工具
  cask "openusage"                      # 開源 AI 訂閱與 Token 額度即時監控選單列工具

  # --- 容器、AI 與螢幕錄製 ---
  cask "orbstack"                       # 輕量極速 Docker 容器與 Linux 虛擬機（取代 Docker Desktop）
  cask "claude"                         # Anthropic Claude 桌面版 AI 應用程式
  cask "lm-studio"                      # 本機大語言模型下載、管理與推論圖形介面
  cask "comfy"                          # 開源節點式本機 AI 影像與影音生成工作流介面（原 comfyui）
  brew "llama.cpp"                      # 本機高效能大語言模型推論引擎與 CLI
  cask "openscreen"                     # 開源高質感螢幕錄製與自動縮放演示剪輯工具
  cask "snapzy"                         # 輕量螢幕截圖、錄影與快速標註分享工具
  cask "upscayl"                        # 本機端免費開源 AI 圖片無損放大工具
  cask "handy"                          # MIT 開源跨平台本機離線語音轉文字工具（取代 MacWhisper）

  # --- 瀏覽器 ---
  cask "brave-browser"                  # 內建廣告與追蹤器攔截的 Chromium 隱私瀏覽器
  cask "zen"                            # 開源垂直分頁與工作區隱私瀏覽器（Arc 替代）
  cask "google-chrome"                  # Google Chrome 瀏覽器（網頁相容性測試與主力備援）
  cask "microsoft-edge"                 # Microsoft Edge 瀏覽器（支援垂直分頁與工作區）

  # --- 設計與創意 ---
  cask "ogdesign-eagle"                 # Eagle 設計圖片、素材與靈感庫整理管理工具
  cask "openpencil"                     # 開源 AI 原生向量介面設計工具（支援 .fig / Figma 替代）
  cask "onlook"                         # Apache-2.0 開源視覺化 React／Tailwind 網頁設計器（取代 Framer）
  cask "gimp"                           # 開源點陣圖影像編輯軟體（Photoshop 替代）
  cask "inkscape"                       # 開源 SVG 向量繪圖軟體（Illustrator 替代）
  cask "scribus"                        # 開源專業桌面出版與平面排版軟體
  cask "synfigstudio"                   # 開源 2D 向量骨骼動畫製作軟體
  cask "open-design"                    # 開源本機優先、支援 MCP 與 AI Agent 協作的設計工具

  # --- 通訊與娛樂 ---
  cask "discord"                        # 社群、語音與開發者討論通訊軟體
  cask "telegram"                       # 跨平台雲端即時通訊軟體
  cask "steam"                          # Valve PC 遊戲平台與啟動器
  cask "spotify"                        # 串流音樂與 Podcast 播放平台

  # --- 其他工具 ---
  cask "stirling-pdf"                   # 本機端開源全能 PDF 合併、分割、轉檔與 OCR 工具箱
  cask "pronotes"                       # 為 Apple 備忘錄加入 Markdown 與指令面板的增強外掛

  # --- M 系列 Mac App Store ---
  mas "Keynote", id: 409183694          # Apple 原生簡報製作軟體
  mas "Numbers", id: 409203825          # Apple 原生試算表軟體
  mas "Pages", id: 409201541            # Apple 原生文書排版軟體
  mas "Xcode", id: 497799835            # Apple 官方開發整合環境與 SDK
  mas "Disk Speed Test", id: 425264550  # Blackmagic 硬碟與外接 SSD 讀寫測速工具
  mas "簡放島", id: 1518425040          # 像素風習慣養成打卡與小島裝飾 App

# ==============================================================================
# [INTEL 2013 ONLY] 老機器專用輕量單體工具
# 說明：Intel 機型無法安裝 Vorssaint / Ice，在此補回對應的輕量工具
# ==============================================================================
else
  cask "hiddenbar"                      # 輕量選單列圖示摺疊隱藏工具
  cask "alt-tab"                        # Windows 風格視窗縮圖預覽切換器
  cask "maccy"                          # 極輕量本機剪貼簿歷史記錄工具
  cask "mos"                            # 滑鼠平滑捲動與獨立反轉滾輪方向
  cask "espanso"                        # Rust 開發的跨平台文字片段自動展開工具
  cask "shottr"                         # 輕量高速螢幕截圖、捲動長截圖與 OCR 標註工具
  cask "appcleaner"                     # 拖放解除安裝 App 並一併清除殘留設定檔
  cask "aldente"                        # MacBook 電池充電上限限制與放電校準保養
  cask "coconutbattery"                 # 檢視 MacBook 與 iOS 裝置電池健康度與循環次數
  cask "macs-fan-control"               # 即時監控溫度並手動調整風扇轉速（老機器散熱必備）

  mas "Magnet", id: 441258766           # 拖曳邊緣與快捷鍵分割視窗排版工具
  mas "Amphetamine", id: 937984704      # 自訂條件防止 Mac 休眠與螢幕關閉
end

# ==============================================================================
# [MANUAL] 需手動安裝／獨立腳本安裝清單（未收錄於 Homebrew 官方倉庫）
# ==============================================================================
# - ArcZip（現代壓縮預覽工具）：https://arczip.app
# - Zev Hei TC 宙黑體（開源繁中黑體）：https://github.com/chiron-fonts/zev-hei-tc
# - Presence（iPhone / Apple Watch 藍牙近距自動鎖定與解鎖，取代 bleunlock）：
#   https://github.com/chung223/Presence（於 Releases 下載安裝）
# - Concat（開源影片剪輯軟體，CapCut 替代品）：
#   https://github.com/jub0t/Concat/releases（未公證，首次開啟若被阻擋請執行：xattr -dr com.apple.quarantine /Applications/Concat.app）
# - RapidRAW（Rust/Tauri 打造的現代開源 RAW 修圖軟體，Lightroom / Darktable 替代品）：
#   https://github.com/CyberTimon/RapidRAW/releases（下載 aarch64 .dmg 安裝）
# - Tietie 貼貼（跨平台剪貼簿工具，含圖片 OCR 與數字鍵快貼；使用時請關閉 Vorssaint 剪貼簿模組）：
#   專案頁：https://github.com/KLWSharpe/tietie
#   macOS 一鍵安裝：curl -fsSL https://raw.githubusercontent.com/KLWSharpe/tietie/main/install.sh | bash
#   （首次開啟需於「系統設定 → 隱私權與安全性」允許，並授權「輔助使用」以啟用自動貼上）

# 載入額外字體清單（需要合併執行時再取消註解）
# eval(File.read(File.join(File.dirname(__FILE__), "Brewfile.fonts")))
