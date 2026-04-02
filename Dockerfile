FROM eclipse-temurin:17-jdk AS build
WORKDIR /app

COPY .mvn ./.mvn
COPY mvnw .
COPY pom.xml .
COPY src ./src

RUN chmod +x mvnw && ./mvnw -B clean package

FROM eclipse-temurin:17-jre
WORKDIR /app

COPY --from=build /app/target/java-docker-demo-1.0.0.jar app.jar

ENV APP_NAME="Docker"

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
