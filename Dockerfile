# =============================================================================
# DOCKERFILE - MICROSERVICIO DE USUARIOS Y AUTENTICACIÓN
# =============================================================================
# Imagen multi-stage para optimizar tamaño y compilar en deploy
# =============================================================================

# STAGE 1: Build Stage - Compilación
FROM maven:3-eclipse-temurin-17 AS build

# Información del mantenedor
LABEL maintainer="Valle Grande <contact@vallegrande.edu.pe>"
LABEL description="Microservicio de Usuarios y Autenticación - Sistema JASS Digital"
LABEL version="2.0.0"

# Configurar directorio de trabajo
WORKDIR /app

# Copiar archivos de configuración de Maven
COPY pom.xml .
COPY mvnw .
COPY .mvn .mvn

# Hacer ejecutable el wrapper de Maven
RUN chmod +x ./mvnw

# Descargar dependencias (cache de Docker layer)
RUN ./mvnw dependency:go-offline -B

# Copiar código fuente
COPY src ./src

# Compilar la aplicación
RUN ./mvnw clean package -DskipTests -B

# Verificar que el JAR se creó correctamente
RUN ls -la target/

# =============================================================================
# STAGE 2: Runtime Stage - Ejecución
# =============================================================================
FROM eclipse-temurin:17-jre-alpine

# Información del mantenedor
LABEL maintainer="Valle Grande <contact@vallegrande.edu.pe>"
LABEL description="Microservicio de Usuarios y Autenticación - Sistema JASS Digital"
LABEL version="2.0.0"

# Instalar herramientas básicas para Alpine
RUN apk add --no-cache curl wget

# Configurar directorio de trabajo
WORKDIR /app

# Copiar el JAR compilado desde el stage de build
COPY --from=build /app/target/vg-ms-users-authentication-*.jar app.jar

# Exponer puerto
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
     CMD curl -f http://localhost:8080/actuator/health || exit 1

# Comando de inicio
ENTRYPOINT exec java $JAVA_OPTS \
     -Djava.security.egd=file:/dev/./urandom \
     -Dspring.profiles.active=$SPRING_PROFILES_ACTIVE \
     -jar app.jar
