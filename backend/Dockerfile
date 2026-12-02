# ---------- Stage 1: Build the JAR ----------
FROM --platform=$BUILDPLATFORM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app

# Download dependencies first (cached unless pom.xml changes)
COPY pom.xml .
RUN mvn -B dependency:go-offline

# Copy source and build (tests skipped here; run them in CI)
COPY src ./src
RUN mvn -B clean package -DskipTests

# ---------- Stage 2: Run the JAR ----------
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Run as a non-root user
RUN addgroup -S spring && adduser -S spring -G spring \
    && mkdir -p /app/uploads/documents && chown -R spring:spring /app
USER spring

COPY --from=build /app/target/*.jar app.jar

ENV UPLOAD_DIR=/app/uploads/documents
EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
