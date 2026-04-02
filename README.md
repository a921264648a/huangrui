# huangrui

這個專案提供一個最小可用範例，示範如何在 IntelliJ IDEA 開發 Java 程式，並把程式跑到本機 Docker 容器，再從 IDEA 連進容器做遠端除錯。

## 專案內容

- `src/main/java/com/example/dockerapp/Main.java`：啟動一個簡單的 HTTP Server
- `pom.xml`：Maven 建置設定，產生可執行 jar
- `Dockerfile`：多階段建置，容器內執行 Java 21 應用
- `docker-compose.yml`：本機啟動容器，映射 HTTP 埠 `8080` 與除錯埠 `5005`
- `scripts/docker-up.sh`：給 IDEA Shell Script Run Configuration 使用的啟動腳本

## 需求

- IntelliJ IDEA
- JDK 21
- Docker Desktop 或本機 Docker Engine
- Maven（若本機沒有 Maven，可直接用 Docker 建置）

## 程式做什麼

容器啟動後會開一個 HTTP 服務：

- `GET http://localhost:8080/`
- 回傳內容包含：
  - 啟動時間
  - 容器 hostname
  - 容器中的環境變數 `APP_MESSAGE`

這樣你可以明確確認 Java 程式真的跑在 Docker 容器裡。

## 做法一：先用命令列跑到本機 Docker

在專案根目錄執行：

```bash
docker compose up --build
```

看到類似以下訊息代表成功：

```text
Listening for transport dt_socket at address: 5005
HTTP server started on port 8080
```

接著開瀏覽器或用 curl：

```bash
curl http://localhost:8080/
```

你會看到來自容器內 Java 程式的 JSON 回應。

## 做法二：在 IntelliJ IDEA 直接啟動 Docker 容器

### 1. 先把 IDEA 連到本機 Docker

1. 開啟 `Settings` / `Preferences`
2. 進入 `Build, Execution, Deployment` -> `Docker`
3. 按 `+`
4. Linux 通常選 `Unix socket`
5. 路徑填 `/var/run/docker.sock`
6. 按 `Test Connection`

如果使用 Docker Desktop，也可以直接選 Docker Desktop 對應連線。

### 2. 建立 Docker Compose Run Configuration

1. 右上角點 `Add Configuration...`
2. 新增 `Docker Compose`
3. `Configuration files` 選 `docker-compose.yml`
4. `Services` 勾選 `app`
5. `Command` 選 `Up`
6. 勾選 `Store as project file`（如果你想把設定一起提交）
7. 按 `Run`

這樣 IDEA 就會直接使用本機 Docker 啟動容器。

## 做法三：如果你用的是 IDEA Community

Community 版通常沒有完整的 Docker 整合介面，但仍然可以從 IDEA 啟動本機 Docker：

1. 點 `Add Configuration...`
2. 新增 `Shell Script`
3. Script path 指到：

```text
scripts/docker-up.sh
```

4. Working directory 設成專案根目錄
5. 按 `Run`

這會實際執行：

```bash
docker compose up --build
```

## 從 IDEA 連到容器中的 Java 除錯

`docker-compose.yml` 已經把除錯埠開出來：

- 容器內 `5005`
- 本機 `5005`

而且 Java 啟動參數已經包含：

```text
-agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=*:5005
```

在 IDEA 建立遠端除錯設定：

1. 點 `Add Configuration...`
2. 新增 `Remote JVM Debug`
3. Host 設 `localhost`
4. Port 設 `5005`
5. 先啟動 Docker 容器
6. 再按 `Debug`

之後就能對 `Main.java` 下中斷點，命中容器內執行中的 Java 程式。

## 修改程式後重新部署

修改 Java 程式後，重新建置容器：

```bash
docker compose down
docker compose up --build
```

如果你是從 IDEA 啟動，也可以直接重新 Run 對應設定。

## 純本機快速驗證

如果你想先確認程式本身可編譯執行：

```bash
mkdir -p out
javac -d out src/main/java/com/example/dockerapp/Main.java
java -cp out com.example.dockerapp.Main
```

成功後可以用另一個終端測試：

```bash
curl http://localhost:8080/
```

## 常見問題

### IDEA 測不到 Docker

- 確認 Docker daemon 已經啟動
- Linux 確認使用者有權限存取 `/var/run/docker.sock`
- 先在命令列跑 `docker ps` 確認本機 Docker 正常

### Remote Debug 連不到 5005

- 確認容器真的已啟動
- 確認 `docker-compose.yml` 有設定 `5005:5005`
- 確認本機沒有其他程式占用 `5005`

### 本機沒有 Maven

這個專案的 Dockerfile 會在建置階段使用 Maven 官方映像打包，所以只要本機 Docker 正常，仍可直接：

```bash
docker compose up --build
```

## 檔案結構

```text
.
├── Dockerfile
├── README.md
├── docker-compose.yml
├── pom.xml
├── scripts
│   └── docker-up.sh
└── src
    └── main
        └── java
            └── com
                └── example
                    └── dockerapp
                        └── Main.java
```
