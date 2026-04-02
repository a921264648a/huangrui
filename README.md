# 在 IntelliJ IDEA 執行 Java，連到本機 Docker 容器

這個範例示範一個很常見的開發方式：

- Java / Spring Boot 程式直接在本機 IntelliJ IDEA 內執行
- PostgreSQL 資料庫跑在本機 Docker 容器
- Java 程式透過 `localhost:5432` 連到 Docker 裡的資料庫

這樣做的好處是：

- 你可以直接用 IDEA 的 Debug
- 改 Java 程式後重跑很快
- 依賴服務（例如資料庫）仍然用 Docker 隔離

## 專案內容

- `docker-compose.yaml`：啟動本機 PostgreSQL 容器
- `src/main/resources/application.properties`：Spring Boot 連線設定
- `GET /messages`：測試 Java 程式是否成功連到 Docker 內 PostgreSQL

## 需求

請先準備：

- Java 21
- Docker Desktop 或可用的 Docker Engine
- IntelliJ IDEA

## 1. 啟動本機 Docker PostgreSQL

在專案根目錄執行：

```bash
docker compose up -d
```

查看容器狀態：

```bash
docker compose ps
```

你應該會看到 `postgres` 服務已啟動，並且對外開放：

- Host: `localhost`
- Port: `5432`
- Database: `appdb`
- Username: `app`
- Password: `app`

## 2. 用 IntelliJ IDEA 開啟專案

1. 用 IDEA 開啟這個專案資料夾
2. 等待 Maven 匯入完成
3. 確認 Project SDK 使用 Java 21
4. 找到 `com.example.demo.DemoApplication`
5. 直接按 Run 或 Debug

### 如果你想在 IDEA 手動加 Run Configuration

可建立一個 **Spring Boot** 或 **Application** 設定：

- Main class: `com.example.demo.DemoApplication`
- JDK: `21`
- Active profiles: 可留空

這個專案預設會連到：

```properties
jdbc:postgresql://localhost:5432/appdb
```

所以只要 Docker 裡的 PostgreSQL 已經先啟動，IDEA 直接執行就可以連上。

## 3. 驗證 Java 程式是否連到 Docker 容器

當 Spring Boot 啟動後，執行：

```bash
curl http://localhost:8080/messages
```

預期你會看到類似：

```json
[
  {"id":1,"text":"Hello from PostgreSQL in Docker"},
  {"id":2,"text":"Run Spring Boot from IntelliJ IDEA"}
]
```

代表：

- Java 程式已經從 IDEA / 本機啟動
- Spring Boot 已連上 Docker 中的 PostgreSQL
- JPA 已成功讀寫資料

## 4. 如果你的 Docker 不是跑在 localhost

你可以在 IDEA 的 Run Configuration 加環境變數覆蓋：

- `APP_DATASOURCE_URL`
- `APP_DATASOURCE_USERNAME`
- `APP_DATASOURCE_PASSWORD`

例如：

```text
APP_DATASOURCE_URL=jdbc:postgresql://127.0.0.1:5432/appdb
APP_DATASOURCE_USERNAME=app
APP_DATASOURCE_PASSWORD=app
```

## 5. 常用指令

啟動資料庫：

```bash
docker compose up -d
```

停止資料庫：

```bash
docker compose down
```

停止並刪除資料卷：

```bash
docker compose down -v
```

本機測試：

```bash
./mvnw test
```

本機啟動 Spring Boot：

```bash
./mvnw spring-boot:run
```

## 6. 核心觀念

如果你的目標是「IDEA 執行 Java，Docker 只跑依賴服務」，關鍵就是：

1. 先把資料庫容器啟動起來
2. 讓容器把埠映射到本機，例如 `5432:5432`
3. Java 程式在 IDEA 裡使用 `localhost:5432` 連線

也就是說：

- **Java 在本機 / IDEA 內跑**
- **PostgreSQL 在 Docker 內跑**
- **兩者用 localhost port mapping 溝通**

這通常是本機開發最方便的做法。
