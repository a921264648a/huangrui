# huangrui

這個範例示範如何在 **IntelliJ IDEA** 開發 Java 程式，並把程式跑到**本機 Docker 容器**中。
專案已內建 **Maven Wrapper**，所以不必先在系統安裝 Maven。

## 專案內容

- `src/main/java/com/example/App.java`：主程式
- `src/test/java/com/example/AppTest.java`：單元測試
- `pom.xml`：Maven 建置設定
- `mvnw` / `mvnw.cmd`：Maven Wrapper
- `Dockerfile`：Docker 映像建置檔

## 需求

- JDK 17+（本機這裡以 JDK 21 驗證也可正常建置）
- Docker（需在你的本機啟動，雲端工作機本身不含 Docker）
- IntelliJ IDEA（建議 Ultimate；Community 也可先用終端機指令操作 Docker）

## 在 IntelliJ IDEA 執行 Java

1. 用 IntelliJ IDEA 開啟這個專案。
2. 等待 IDEA 以 Maven Wrapper 匯入 Maven 專案。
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
./mvnw clean package
docker build -t java-docker-demo:local .
docker run --rm java-docker-demo:local
```

若想在容器中帶入不同名稱：

```bash
docker run --rm -e APP_NAME=IntelliJ java-docker-demo:local
```

## Dockerfile 說明

這個專案使用多階段建置：

1. **build 階段**
   - 使用 Maven Wrapper + Eclipse Temurin 17 編譯程式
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

- 確認 IDEA 使用的是 JDK 17 以上版本
- 確認專案根目錄中的 `mvnw` 具有可執行權限
- 在 IDEA 的 Maven 設定中重新載入專案

### 3. 容器啟動失敗

- 先在終端機手動驗證：

```bash
docker build -t java-docker-demo:local .
docker run --rm java-docker-demo:local
```

如果這兩步可行，通常就是 IDEA 的 Docker configuration 需要重新指定連線或 image name。

### 4. 想傳入不同名稱

- 直接在本機執行（不經 Maven，僅快速驗證 Java 類別）：

```bash
java -cp out com.example.App IntelliJ
```

- 用 Maven Wrapper 打包後在本機執行：

```bash
java -jar target/java-docker-demo-1.0.0.jar IntelliJ
```

- 或容器執行時用參數：

```bash
docker run --rm java-docker-demo:local IntelliJ
```

- 或容器執行時用環境變數：

```bash
docker run --rm -e APP_NAME=IntelliJ java-docker-demo:local
```
