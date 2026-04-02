# IDEA 在本機 Docker 執行 Java

此專案示範：用 **Docker / Docker Compose** 在本機跑 Java 應用，並用 **IntelliJ IDEA** 附加遠端 JVM 除錯（中斷點、逐步執行）。

## 前置條件

- 已安裝 [Docker](https://docs.docker.com/get-docker/)（含 Compose）
- IntelliJ IDEA（建議 Ultimate，並啟用 **Docker** 外掛；Community 也可手動用終端機跑 Compose）

## 方式一：終端機啟動容器

專案根目錄執行：

```bash
docker compose up --build
```

`docker-compose.yml` 透過 `JAVA_TOOL_OPTIONS` 在容器內開啟 JDWP，並將 **5005** 對應到本機。

## 方式二：在 IDEA 裡操作 Docker

1. **View → Tool Windows → Services**（或對應選單）開啟 Services。
2. 新增 **Docker** 連線（本機 Docker 引擎）。
3. 對 `docker-compose.yml` 使用 **Run** / **Debug**（若外掛支援），效果等同 `docker compose up`。

## 在 IDEA 除錯容器內的程式

1. 確認容器已啟動且日誌顯示 JDWP 已載入（埠 **5005**）。
2. 執行共用設定 **「DockerRemoteDebug5005」**（`Run → Debug`）。
3. 在 `App.java` 設中斷點；程式跑到該行時會停下。

設定檔位置：`.idea/runConfigurations/DockerRemoteDebug5005.xml`。

## 僅執行、不除錯

可暫時拿掉 Compose 裡的 `JAVA_TOOL_OPTIONS`，或改為一般 `docker run`；除錯時再加回 JDWP 參數即可。

## 專案結構摘要

| 檔案 | 說明 |
|------|------|
| `Dockerfile` | 多階段建置（Maven + JRE） |
| `docker-compose.yml` | 服務定義與除錯埠對應 |
| `src/main/java/com/example/App.java` | 範例 `main` |

## 本機開發用 Maven（可選）

若已安裝 Maven，可在建映像前先 `mvn package`；映像建置仍會在 Docker 內再編譯一次，確保與 CI 一致。
