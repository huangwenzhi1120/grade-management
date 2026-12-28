# 后端镜像：多阶段构建（Maven 构建 + JRE 运行）
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY docker/maven-settings.xml /root/.m2/settings.xml
COPY backend/pom.xml .
RUN mvn -B -q dependency:go-offline
COPY backend/src ./src
RUN mvn -B -q -DskipTests package

FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /app/target/grade-management-backend-1.0.0.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]