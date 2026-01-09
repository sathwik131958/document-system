# Dockerfile for Railway deployment (optional - Railway can auto-detect Java)
FROM openjdk:17-jdk-slim

# Set working directory
WORKDIR /app

# Copy Maven wrapper and pom.xml first for better layer caching
COPY mvnw pom.xml ./
COPY .mvn .mvn

# Download dependencies
RUN ./mvnw dependency:resolve

# Copy source code
COPY src src

# Build the application
RUN ./mvnw clean package -DskipTests -Dmaven.test.skip=true

# Expose port (Railway will override with PORT env var)
EXPOSE 8080

# Create uploads directory
RUN mkdir -p /tmp/uploads && chmod 777 /tmp/uploads

# Run the application
CMD ["sh", "-c", "java -Dserver.port=${PORT:-8080} -jar target/document-system-*.jar"]