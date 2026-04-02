# huangrui

這個範例示範如何在 **IntelliJ IDEA** 開發 Java 程式，並把程式跑到**本機 Docker 容器**中。

## 專案內容

- `src/main/java/com/example/App.java`：主程式
- `src/test/java/com/example/AppTest.java`：單元測試
- `pom.xml`：Maven 建置設定
- `Dockerfile`：Docker 映像建置檔

## 需求

- JDK 17
- Maven 3.9+
- Docker
- IntelliJ IDEA（建議 Ultimate；Community 也可先用終端機指令操作 Docker）

## 在 IntelliJ IDEA 執行 Java

1. 用 IntelliJ IDEA 開啟這個專案。
2. 等待 IDEA 匯入 Maven 專案。
3. 開啟 `src/main/java/com/example/App.java`。
4. 點 `main()` 左側的執行按鈕。
5. 看到輸出：

```text
Hello, Docker from Java running in Docker!
```

## 讓 IntelliJ IDEA 連到本機 Docker

1. 先確認本機 Docker 已啟動。
2. 在 IntelliJ IDEA 開啟：
   - `Settings` / `Preferences`
   - `Build, Execution, Deployment`
   - `Docker`
3. 新增 Docker 連線：
   - Linux 常見選項：`Unix socket`，路徑通常是 `/var/run/docker.sock`
   - macOS / Windows 若使用 Docker Desktop，通常可直接選 Docker Desktop
4. 測試連線成功後套用設定。

## 用 IntelliJ IDEA 把程式跑到 Docker 容器

### 方式 1：先打包，再用 Docker 啟動

1. 在 IDEA 右側 Maven 工具視窗執行：
   - `Lifecycle` -> `package`
2. 建立 Docker Image：
   - 開啟 `Dockerfile`
   - 在檔案上方或右鍵選單使用 **Build Image**
   - 映像名稱可填：`java-docker-demo:local`
3. 建立 Docker Run Configuration：
   - `Run` -> `Edit Configurations`
   - 新增 `Dockerfile` 或 `Docker Image`
   - 如果選 `Docker Image`：
     - Image: `java-docker-demo:local`
     - Container name: `java-docker-demo`
4. 執行後，容器會輸出：

```text
Hello, Docker from Java running in Docker!
```

### 方式 2：直接用終端機建置與執行

在專案根目錄執行：

```bash
mvn clean package
docker build -t java-docker-demo:local .
docker run --rm java-docker-demo:local
```

## Dockerfile 說明

這個專案使用多階段建置：

1. **build 階段**
   - 使用 Maven + Eclipse Temurin 17 編譯程式
   - 產生 `target/java-docker-demo-1.0.0.jar`
2. **runtime 階段**
   - 使用較小的 JRE 映像
   - 啟動命令：

```bash
java -jar app.jar
```

## 常見問題

### 1. IntelliJ IDEA 找不到 Docker

- 確認 Docker daemon 已啟動
- Linux 請確認目前使用者有權限存取 `/var/run/docker.sock`

### 2. Maven 匯入失敗

- 確認 IDEA 使用的是 JDK 17
- 在 IDEA 的 Maven 設定中重新載入專案

### 3. 容器啟動失敗

- 先在終端機手動驗證：

```bash
docker build -t java-docker-demo:local .
docker run --rm java-docker-demo:local
```

如果這兩步可行，通常就是 IDEA 的 Docker configuration 需要重新指定連線或 image name。
