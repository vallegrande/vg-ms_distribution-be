# =============================================================================
# DOCKERFILE OPTIMIZADO - MICROSERVICIO DE USUARIOS Y AUTENTICACIÓN
# =============================================================================
# Imagen multi-stage ultraliviana con optimizaciones avanzadas
# =============================================================================

# STAGE 1: Build Stage - Compilación con cache de dependencias
FROM maven:3.9.6-eclipse-temurin-17-alpine AS builder

# Información del mantenedor
LABEL maintainer="Valle Grande <contact@vallegrande.edu.pe>"
LABEL description="Microservicio de Usuarios y Autenticación - Sistema JASS Digital"
LABEL version="2.0.0"

WORKDIR /app

# Copiar solo pom.xml primero para aprovechar cache de Docker layers
COPY pom.xml .

# Descargar dependencias (se cachea si pom.xml no cambia)
RUN mvn dependency:go-offline -B

# Copiar código fuente y compilar
COPY src ./src
RUN mvn clean package -DskipTests -B && \
     # Extraer el JAR para optimizar imagen final
     mkdir -p target/dependency && \
     cd target/dependency && \
     jar -xf ../*.jar

# STAGE 2: Runtime Stage - Imagen final ultraliviana
FROM eclipse-temurin:17-jre-alpine

# Instalar dumb-init para manejo correcto de señales y procesos
RUN apk add --no-cache dumb-init

# Crear usuario no-root para seguridad
RUN addgroup -g 1001 -S appgroup && \
     adduser -S -D -H -u 1001 -s /sbin/nologin -G appgroup appuser

WORKDIR /app

# Copiar dependencias y clases por separado para mejor cache
COPY --from=builder --chown=appuser:appgroup /app/target/dependency/BOOT-INF/lib ./lib
COPY --from=builder --chown=appuser:appgroup /app/target/dependency/META-INF ./META-INF
COPY --from=builder --chown=appuser:appgroup /app/target/dependency/BOOT-INF/classes ./

# Cambiar a usuario no-root
USER appuser

# Configurar JVM para contenedores con memoria limitada
ENV JAVA_OPTS="-XX:+UseContainerSupport \
     -XX:MaxRAMPercentage=75.0 \
     -XX:+UnlockExperimentalVMOptions \
     -XX:+UseG1GC \
     -XX:G1HeapRegionSize=16m \
     -XX:+UseStringDeduplication \
     -XX:+OptimizeStringConcat \
     -Djava.security.egd=file:/dev/./urandom \
     -Dspring.jmx.enabled=false "

# Exponer puerto
EXPOSE 8085

# Comando de inicio optimizado usando dumb-init y classpath explícito
ENTRYPOINT ["dumb-init", "--"]
CMD ["sh", "-c", "exec java $JAVA_OPTS -cp /app:/app/lib/* pe.edu.vallegrande.vgmsusersauthentication.VgMsUsersAuthenticationApplication"]
