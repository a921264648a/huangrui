FROM maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /app

COPY pom.xml .
COPY src ./src

RUN mvn -B clean package

FROM eclipse-temurin:17-jre
WORKDIR /app

COPY --from=build /app/target/java-docker-demo-1.0.0.jar app.jar

ENV APP_MESSAGE="Hello from Docker"

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
