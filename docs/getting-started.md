# LLM Wiki Agent — 快速上手指南

> 讓 AI 成為你的知識庫維護者。

---

## 什麼是 LLM Wiki Agent？

LLM Wiki Agent 是一套以 Claude AI 驅動的個人知識庫系統。你只需要把筆記、文章、會議記錄丟進來，AI 會自動：

- 分類整理原始資料（triage）
- 萃取重點建立結構化知識頁面（ingest）
- 回答你的問題並引用知識庫（query）
- 定期檢查知識庫健康狀態（lint）

核心理念：**你負責輸入，AI 負責整理，你負責最終判斷。**

---

## 前置需求

| 工具 | 必要 | 說明 | 安裝方式 |
|------|------|------|----------|
| git | 是 | 版本控制 | [git-scm.com](https://git-scm.com/) |
| Claude Code | 是 | AI 執行環境 | [claude.ai/code](https://claude.ai/code) |
| Obsidian | 建議 | Wiki 瀏覽器 | [obsidian.md](https://obsidian.md/) |

---

## 快速開始（一個指令）

```bash
# 1. 取得這套工具（Clone 或下載）
git clone <repo-url> llm-wiki-agent
cd llm-wiki-agent

# 2. 一鍵安裝（建立你自己的 wiki）
./setup.sh ~/my-wiki

# 3. 進入你的 wiki 目錄
cd ~/my-wiki

# 4. 啟動 Claude Code
claude
```

安裝完成後，在 Claude Code 中說「ingest」即可開始。

---

## 目錄結構說明

```
my-wiki/
├── CLAUDE.md          # AI 行為規範（核心設定，不要隨意修改）
├── .gitignore         # Git 忽略清單
├── index.md           # Wiki 索引（AI 自動維護）
├── log.md             # 操作日誌（AI 自動維護，append-only）
├── TODO.md            # 待閱讀清單（AI 自動維護）
│
├── drop/              # Inbox：隨手丟區
│   └── （任意格式）
│
├── raw/               # 原始資料（分類後的來源）
│   ├── Clippings/     # 網路文章剪報
│   ├── finance/       # 財務筆記
│   ├── ops/           # 工作操作筆記
│   ├── People/        # 人員管理筆記
│   ├── Project/       # 專案文件
│   ├── tech/          # 技術筆記
│   ├── archive/       # 舊資料封存
│   └── i/             # 圖片與附件
│
├── private/           # 私密暫存（不進 Git，僅本機）
│   └── （任意格式）
│
├── wiki/              # AI 生成的知識頁面
│   ├── overview.md    # 整體概覽
│   ├── entities/      # 實體：產品、公司、工具
│   ├── concepts/      # 概念：技術、方法論
│   ├── sources/       # 原始資料摘要
│   ├── synthesis/     # 跨文件綜合分析
│   └── log/           # 工作日誌摘要
│
├── code/              # Source code（供查詢，不修改）
└── docs/              # 說明文件
    └── getting-started.md  # 本文件
```

---

## 日常工作流程

### Step 1：丟進 drop/（隨時）

把任何東西丟進 `drop/`，不需要整理：
- 網路文章的截圖或 Markdown
- 會議筆記片段
- 臨時想法
- 任何你覺得以後可能用到的東西

```
drop/
├── 2026-04-11 會議紀錄.md
├── kubernetes-probes-article.md
└── random-thoughts.txt
```

### Step 2：Triage（整理分流）

在 Claude Code 中說：
```
triage
```

AI 會：
1. 掃描 `drop/` 所有檔案
2. 判斷每個檔案的歸屬領域
3. 整理內容後移入 `raw/` 對應子目錄
4. 問你是否繼續 ingest

### Step 3：Ingest（知識萃取）

在 Claude Code 中說：
```
ingest
```

AI 會：
1. 找出自上次 ingest 以來的新檔案
2. 列出清單讓你確認
3. 為每個檔案建立 `wiki/sources/` 摘要頁
4. 更新相關的 entity/concept 頁面
5. 更新 `index.md`

### Step 4：Query（查詢）

直接提問，AI 會優先引用 wiki 回答：
```
HBS 的備份機制是怎麼設計的？
Saga pattern 和 2PC 的差別？
上週的 OKR 進度如何？
```

### Step 5：Lint（定期健康檢查）

```
lint wiki
```

---

## 常用指令速查

| 指令 | 說明 |
|------|------|
| `triage` | 整理 drop/ → raw/ |
| `ingest` | 萃取 raw/ 新資料 → wiki/ |
| `ingest raw/tech/foo.md` | 只處理指定檔案 |
| `add todo raw/tech/foo.md` | 加入待閱讀清單 |
| `mark done raw/tech/foo.md` | 標記已讀 |
| `lint wiki` | 知識庫健康檢查 |

---

## private/ — 私密資料的用途

`private/` 資料夾已加入 `.gitignore`，**永遠不會被 git commit**，適合放：

- 包含個人敏感資訊的草稿
- 暫時不想 commit 的工作中文件
- API key、密碼等憑證暫存
- 你想讓 AI 參考但不想進版本控制的資料

> 注意：`private/` 只存在你本機。換電腦或重新 clone repo 後，這個資料夾的內容不會還原。需要備份請自行處理。

---

## 用 Obsidian 瀏覽 Wiki

[Obsidian](https://obsidian.md/) 是免費的 Markdown 筆記工具，專為這類 wiki 設計，強烈建議搭配使用。

### 為什麼用 Obsidian？

- **`[[wikilinks]]` 直接點擊**：wiki 頁面裡的 `[[wiki/entities/...]]` 互相引用，在 Obsidian 中會渲染成可點擊的連結
- **知識圖譜（Graph View）**：視覺化所有頁面之間的連結關係，一眼看出知識架構
- **全文搜尋**：瞬間找到跨目錄的任何內容
- **即時預覽**：Markdown 表格、frontmatter、callout 全部正確渲染

### 設定方式

1. 下載安裝 [Obsidian](https://obsidian.md/)
2. 開啟 Obsidian → 點「Open folder as vault」
3. 選擇你的 wiki 根目錄（例如 `~/my-wiki`）
4. 完成 — 直接開始瀏覽

> Obsidian 設定檔會存放在 `.obsidian/`，其中的 `workspace.json` 已被 `.gitignore` 排除，不影響版本控制。

---

## 個人化設定

安裝完成後，打開 `CLAUDE.md`，找到以下段落依需求修改：

```markdown
## 身份定位
你是 Doro 的專屬 LLM Wiki Agent...
```

把「Doro」換成你的名字，並依你的領域調整「知識庫領域分類」章節。

---

## Git 版本控制建議

```bash
# 首次提交
git add .
git commit -m "init: 初始化 LLM Wiki Agent"

# 日常備份（建議每次 ingest 後執行）
git add .
git commit -m "vault backup: $(date '+%Y-%m-%d %H:%M:%S')"

# 推送到遠端
git remote add origin <your-repo-url>
git push -u origin main
```

> `private/` 資料夾已被 `.gitignore` 排除，不需要額外處理。

---

## 常見問題

**Q：raw/ 的資料可以修改嗎？**
A：不建議。`raw/` 是唯讀的原始資料，修改會讓 AI 無法追蹤變更。若要更新，在 `drop/` 中建立新版本，讓 triage 流程處理。

**Q：wiki/ 的頁面可以手動編輯嗎？**
A：可以，但建議標注修改原因。AI 下次 ingest 時可能會覆蓋未記錄的手動修改。

**Q：setup.sh 可以在已有資料的目錄上執行嗎？**
A：可以。腳本會跳過已存在的 `index.md`、`log.md`、`TODO.md`，不會覆蓋現有資料。

**Q：要怎麼分享這套系統給別人？**
A：分享 `CLAUDE.md`、`setup.sh`、`docs/getting-started.md`、`.gitignore` 即可。這四個檔案包含完整的工具邏輯，你的個人筆記（raw/、wiki/）不需要分享。

---

*由 LLM Wiki Agent 自動生成並維護*
