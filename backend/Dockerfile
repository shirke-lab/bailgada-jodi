# ==========================================================================
# बैलगाडा जोडी — बॅकएंड डोकर इमेज (मल्टी-स्टेज)
#   docker build -t bailgada-backend ./backend
#   docker run -p 8080:8080 -e DB_URL=... -e DB_USER=... -e DB_PASSWORD=... \
#              -e APP_JWT_SECRET=... bailgada-backend
# ==========================================================================

# ---- 1) बिल्ड स्टेज ----
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -q -B dependency:go-offline
COPY src ./src
RUN mvn -q -B clean package -DskipTests

# ---- 2) रन स्टेज ----
FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /app/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
