# 多階段建置：不需在本機先跑 Maven，只要 Docker 即可建出映像
FROM maven:3.9.9-eclipse-temurin-17-alpine AS build
WORKDIR /src
COPY pom.xml .
COPY src ./src
RUN mvn -q -DskipTests package

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --from=build /src/target/docker-java-demo-1.0-SNAPSHOT.jar /app/app.jar

# 遠端除錯埠（IDEA「Remote JVM Debug」連到 localhost:5005）
EXPOSE 5005

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
