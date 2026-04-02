# huangrui

從 **IntelliJ IDEA** 一鍵將 Java 程式運行到本地 Docker 容器的範例專案。

---

## 前置需求

| 工具 | 最低版本 |
|------|---------|
| JDK  | 17 |
| Maven | 3.9+ |
| Docker Desktop / Docker Engine | 24+ |
| IntelliJ IDEA | 2022.1+（需啟用內建 Docker 外掛） |

---

## 專案結構

```
.
├── src/
│   └── main/java/com/huangrui/
│       └── Main.java               # 應用程式進入點
├── .run/
│   ├── Run in Docker (docker-compose).run.xml   # IDEA 執行配置 1
│   ├── Run in Docker (Dockerfile).run.xml        # IDEA 執行配置 2
│   └── Build and Run (Maven + Docker).run.xml    # IDEA 執行配置 3
├── Dockerfile                      # 多階段建置：build + runtime
├── docker-compose.yml              # compose 定義
├── docker-build-run.sh             # 一鍵腳本（CLI 使用）
└── pom.xml                         # Maven 專案描述
```

---

## 方法一：使用 IntelliJ IDEA Docker 外掛（推薦）

### 啟用 Docker 外掛

1. 開啟 **File → Settings → Plugins**，搜尋 `Docker`，確認已啟用。
2. 開啟 **File → Settings → Build, Execution, Deployment → Docker**，按 `+` 新增連線：
   - macOS / Linux：選 **Unix socket**（`unix:///var/run/docker.sock`）
   - Windows：選 **TCP socket**（`tcp://localhost:2375`）或 **Docker Desktop (WSL2)**

### 執行方式 A：docker-compose（最完整）

1. 在 IDEA 頂部工具列的執行配置下拉選單中選擇 **Run in Docker (docker-compose)**。
2. 點擊綠色 **Run** 按鈕（▶）。
3. IDEA 會自動：
   - 建置 Docker image
   - 啟動容器
   - 在 **Services** 工具視窗串流容器日誌

### 執行方式 B：直接使用 Dockerfile

1. 選擇 **Run in Docker (Dockerfile)** 配置後點擊 **Run**。
2. 適合不需要 compose 的快速單次執行。

### 執行方式 C：Maven 編譯 + Docker 腳本

1. 選擇 **Build and Run (Maven + Docker)** 配置後點擊 **Run**。
2. 此配置會在 IDEA 內建 Terminal 依序執行：
   - `mvn package -DskipTests`
   - `docker build`
   - `docker run`

---

## 方法二：命令列一鍵執行

```bash
# 預設（development 環境）
./docker-build-run.sh

# 指定環境
APP_ENV=production ./docker-build-run.sh
```

### 手動逐步執行

```bash
# 1. 編譯並打包 JAR
mvn package -DskipTests

# 2. 建置 Docker image
docker build -t huangrui-app:local .

# 3. 執行容器
docker run --rm --name huangrui-app \
  -e APP_ENV=development \
  huangrui-app:local

# 或使用 docker-compose
docker compose up --build
```

---

## 預期輸出

```
==============================================
  huangrui-app  is running inside Docker!
==============================================
  Container hostname : <container-id>
  Application env    : development
==============================================
```

---

## 環境變數

| 變數 | 預設值 | 說明 |
|------|--------|------|
| `APP_ENV` | `development` | 應用程式執行環境 |

---

## 常見問題

**Q: IDEA 找不到 Docker 連線？**  
A: 確認 Docker Desktop 已啟動，並在 IDEA 的 Docker 設定頁中按 **Test connection** 驗證。

**Q: `docker: permission denied`？**  
A: Linux 使用者需將帳號加入 `docker` 群組：`sudo usermod -aG docker $USER`，重新登入後生效。

**Q: Port 衝突？**  
A: 若應用有監聽 port，在 `docker-compose.yml` 的 `ports` 區塊調整對應。
