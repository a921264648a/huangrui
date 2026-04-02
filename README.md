# IntelliJ IDEA 運行 Java 程式到本地 Docker 容器

本專案示範如何使用 **IntelliJ IDEA** 將 Spring Boot Java 應用程式部署並運行到本地 Docker 容器中，並支援遠端除錯。

## 專案結構

```
├── Dockerfile              # 正式環境多階段建置
├── Dockerfile.dev          # 開發環境（含遠端除錯）
├── docker-compose.yml      # Docker Compose 編排
├── pom.xml                 # Maven 專案配置
├── .idea/
│   └── runConfigurations/  # IDEA 預設運行配置（已納入版本管理）
└── src/
    ├── main/
    │   ├── java/com/example/demo/
    │   │   ├── DemoApplication.java
    │   │   └── controller/HelloController.java
    │   └── resources/application.yml
    └── test/
        └── java/com/example/demo/DemoApplicationTests.java
```

## 前置需求

- **JDK 17+**
- **Maven 3.9+**
- **Docker Desktop**（確保 Docker 服務已啟動）
- **IntelliJ IDEA Ultimate**（需支援 Docker 整合外掛）

## 快速開始

### 方式一：命令列

```bash
# 正式環境
docker compose up app --build

# 開發環境（含除錯埠 5005）
docker compose --profile dev up app-dev --build
```

應用啟動後訪問：
- 首頁：http://localhost:8080/
- Hello API：http://localhost:8080/hello?name=Docker
- 健康檢查：http://localhost:8080/health

### 方式二：IntelliJ IDEA（推薦）

#### 步驟 1 — 配置 Docker 連線

1. 打開 `Settings → Build, Execution, Deployment → Docker`
2. 點擊 `+` 新增 Docker 連線
3. 選擇連線方式：
   - **macOS / Windows**：選 `Docker for Mac` 或 `Docker for Windows`
   - **Linux**：選 `Unix socket`（預設 `/var/run/docker.sock`）
4. 測試連線成功後點擊 `OK`

#### 步驟 2 — 使用預設運行配置

本專案已包含以下 IDEA 運行配置（位於 `.idea/runConfigurations/`）：

| 配置名稱 | 用途 |
|----------|------|
| **Docker Compose (Production)** | 建置並啟動正式環境容器 |
| **Docker Compose (Dev + Debug)** | 建置並啟動開發環境容器（含除錯埠） |
| **Docker: Build Image** | 僅建置 Docker 映像檔 |
| **Docker: Run Container** | 建置映像並啟動容器 |
| **Remote Debug (Docker)** | 連接到容器內的 JVM 進行遠端除錯 |

在 IDEA 右上角的運行配置下拉選單中選擇對應的配置，點擊 ▶ 或 🐞 即可。

#### 步驟 3 — 遠端除錯

1. 先啟動 **Docker Compose (Dev + Debug)** 配置
2. 等待容器啟動完成（控制台顯示 `Started DemoApplication`）
3. 啟動 **Remote Debug (Docker)** 配置
4. 在程式碼中設定中斷點，即可進行除錯

## Docker 架構說明

### Dockerfile（正式環境）

採用多階段建置（multi-stage build）：
- **階段 1**：使用 `maven:3.9-eclipse-temurin-17` 編譯打包
- **階段 2**：使用 `eclipse-temurin:17-jre` 僅包含 JRE 的輕量映像

### Dockerfile.dev（開發環境）

- 使用完整 JDK
- 啟用 JDWP 遠端除錯（埠 5005）
- 掛載本地 `src/` 目錄，修改程式碼後重啟容器即可生效

### docker-compose.yml

| 服務 | 埠 | 說明 |
|------|-----|------|
| `app` | 8080 | 正式環境 |
| `app-dev` | 8080, 5005 | 開發環境 + 除錯（需 `--profile dev`） |

## API 端點

| 方法 | 路徑 | 說明 |
|------|------|------|
| GET | `/` | 返回歡迎訊息、時間戳記和 Java 版本 |
| GET | `/hello?name=xxx` | 返回個性化問候語 |
| GET | `/health` | 健康檢查 |
| GET | `/actuator/health` | Spring Boot Actuator 健康端點 |

## 常見問題

### Docker 連線失敗

確保 Docker Desktop 已啟動，並在 IDEA 設定中正確配置了 Docker 連線。

### 埠被佔用

```bash
# 查看佔用 8080 埠的程序
lsof -i :8080
# 或修改 docker-compose.yml 中的埠映射
```

### 除錯無法連線

確認容器已啟動且 5005 埠已正確映射，可使用以下命令驗證：

```bash
docker ps
netstat -tlnp | grep 5005
```
