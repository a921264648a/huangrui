# Spring Boot Docker Demo

使用 IntelliJ IDEA 將 Java (Spring Boot) 應用程式執行到本地 Docker 容器的完整範例。

## 專案架構

```
├── Dockerfile              # 正式環境多階段建構
├── Dockerfile.dev          # 開發環境 (支援遠端除錯)
├── docker-compose.yml      # Docker Compose 編排
├── pom.xml                 # Maven 設定
├── .idea/
│   └── runConfigurations/  # IntelliJ IDEA 執行設定 (共用)
│       ├── Docker_Build_and_Run.xml
│       ├── Docker_Dev_with_Debug.xml
│       ├── Docker_Compose_Up.xml
│       └── Remote_Debug_Docker.xml
└── src/
    └── main/
        ├── java/com/example/demo/
        │   ├── DemoApplication.java
        │   └── controller/
        │       └── HelloController.java
        └── resources/
            └── application.yml
```

## 前置需求

- **JDK 17+**
- **Maven 3.9+**
- **Docker Desktop** (已安裝並執行中)
- **IntelliJ IDEA** (Ultimate 版建議，Community 版需安裝 Docker 外掛)

## 使用方式

### 方式一：IntelliJ IDEA 直接執行到 Docker

1. 在 IntelliJ IDEA 中開啟此專案
2. 確認 Docker Desktop 已啟動
3. 在 IDEA 中設定 Docker 連線：
   - **Settings → Build, Execution, Deployment → Docker**
   - 點擊 `+` 新增 Docker 連線
   - macOS/Windows：選擇 **Docker for Mac/Windows**
   - Linux：選擇 **Unix socket**（預設 `/var/run/docker.sock`）
4. 在右上角的 Run Configuration 下拉選單中選擇：
   - **`Docker - Build and Run`**：建構映像檔並執行容器（正式模式）
   - **`Docker - Dev with Debug`**：開發模式，支援遠端除錯
   - **`Docker Compose - Up`**：使用 Docker Compose 啟動
5. 點擊 ▶ 執行按鈕

### 方式二：命令列執行

```bash
# 建構並執行（正式模式）
docker build -t demo-app .
docker run -p 8080:8080 demo-app

# 或使用 Docker Compose
docker-compose up --build

# 開發模式（含遠端除錯）
docker-compose --profile dev up --build app-dev
```

### 方式三：遠端除錯

1. 先啟動 **`Docker - Dev with Debug`** Run Configuration
2. 等待容器啟動完成（日誌中出現 `Started DemoApplication`）
3. 再啟動 **`Remote Debug - Docker`** Run Configuration
4. 在程式碼中設置中斷點，即可進行除錯

## API 端點

| 端點 | 說明 |
|------|------|
| `GET /` | 首頁，回傳歡迎訊息 |
| `GET /hello?name=xxx` | 打招呼 API |
| `GET /health` | 健康檢查 |
| `GET /actuator/health` | Spring Boot Actuator 健康檢查 |

## 啟動後驗證

```bash
# 測試首頁
curl http://localhost:8080/

# 測試 Hello API
curl http://localhost:8080/hello?name=Docker

# 健康檢查
curl http://localhost:8080/actuator/health
```

## Docker 相關指令

```bash
# 查看執行中的容器
docker ps

# 查看容器日誌
docker logs demo-app

# 進入容器
docker exec -it demo-app sh

# 停止並移除容器
docker-compose down

# 清理未使用的映像檔
docker image prune
```

## 注意事項

- `.idea/runConfigurations/` 目錄已加入版本控制，團隊成員可共用 Run Configuration
- 正式 Dockerfile 使用多階段建構，最終映像檔只包含 JRE，體積更小
- 開發模式 Dockerfile 包含完整 Maven，支援原始碼掛載和遠端除錯
- 容器以非 root 使用者執行，提高安全性
