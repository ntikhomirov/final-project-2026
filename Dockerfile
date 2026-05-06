# ---------- Builder ----------
FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /src

# Кэш зависимостей
COPY pom.xml .
RUN --mount=type=cache,target=/root/.m2 mvn -B -q -e -DskipTests dependency:go-offline

# Копируем исходники и собираем
COPY src ./src
RUN --mount=type=cache,target=/root/.m2 mvn -B -DskipTests clean package

# ---------- Runtime ----------
# Образ nonroot, nonshell
FROM dhi.io/eclipse-temurin:17.0-alpine3.22

WORKDIR /app

# OCI-лейблы без лишней внутренней информации
LABEL org.opencontainers.image.title="spring-petclinic"
LABEL org.opencontainers.image.description="spring-petclinic Spring Boot service"
LABEL org.opencontainers.image.source="https://github.com/spring-projects/spring-petclinic.git"

COPY --from=builder /src/target/*.jar /app/spring-petclinic.jar

# Если требуется запись — прокиньте volume и права на хосте/оркестраторе

ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=75 -XX:+UseG1GC -Dfile.encoding=UTF-8"
EXPOSE 8080

# HEALTHCHECK можно реализовать на уровне оркестратора (K8s liveness/readiness)
ENTRYPOINT ["java","-jar","/app/spring-petclinic.jar"]
