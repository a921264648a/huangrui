# ============================================
# 多階段建構 (Multi-stage Build)
# ============================================

# --- 第一階段：建構 ---
FROM maven:3.9-eclipse-temurin-17-alpine AS builder

WORKDIR /app

# 先複製 pom.xml 以利用 Docker 層快取下載依賴
COPY pom.xml .
RUN mvn dependency:go-offline -B

# 複製原始碼並打包
COPY src ./src
RUN mvn package -DskipTests -B

# --- 第二階段：執行 ---
FROM eclipse-temurin:17-jre-alpine

WORKDIR /app

# 建立非 root 使用者
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# 從建構階段複製 JAR
COPY --from=builder /app/target/*.jar app.jar

# 切換到非 root 使用者
USER appuser

EXPOSE 8080

# JVM 參數優化 (適用於容器環境)
ENV JAVA_OPTS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0"

ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]
