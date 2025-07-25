#!/bin/bash

# =============================================================================
# SCRIPT DE BUILD OPTIMIZADO - MICROSERVICIO DE USUARIOS Y AUTENTICACIÓN
# =============================================================================
# Script para construir imagen Docker ultraliviana con optimizaciones avanzadas
# =============================================================================

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Variables
IMAGE_NAME="vg-ms-users-authentication"
IMAGE_TAG="latest"
DOCKER_USERNAME="isaelfatamadev"
REGISTRY_URL="docker.io"  # Docker Hub

echo -e "${BLUE}🐳 Construyendo imagen Docker optimizada para ${DOCKER_USERNAME}/${IMAGE_NAME}${NC}"

# Limpiar imágenes anteriores (opcional)
echo -e "${YELLOW}🧹 Limpiando imágenes anteriores...${NC}"
docker image prune -f || true

# Construir imagen con optimizaciones
echo -e "${GREEN}🔨 Construyendo imagen ${DOCKER_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}...${NC}"
docker build \
    --no-cache \
    --compress \
    --build-arg BUILDKIT_INLINE_CACHE=1 \
    -t ${DOCKER_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG} \
    -t ${IMAGE_NAME}:${IMAGE_TAG} \
    .

# Mostrar tamaño de la imagen
echo -e "${BLUE}📊 Información de la imagen construida:${NC}"
docker images ${DOCKER_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG} --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}\t{{.CreatedAt}}"

# Análizar capas de la imagen
echo -e "${BLUE}🔍 Análisis de capas:${NC}"
docker history ${DOCKER_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG} --format "table {{.CreatedBy}}\t{{.Size}}"

# Opcional: Escanear vulnerabilidades (si docker scan está disponible)
if command -v docker &> /dev/null && docker scan --help &> /dev/null; then
    echo -e "${YELLOW}🔒 Escaneando vulnerabilidades...${NC}"
    docker scan ${DOCKER_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG} || echo -e "${RED}⚠️ Scan no disponible o falló${NC}"
fi

# Push automático a Docker Hub
echo -e "${GREEN}📤 Subiendo imagen a Docker Hub (${DOCKER_USERNAME})...${NC}"
docker push ${DOCKER_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Imagen subida exitosamente a Docker Hub!${NC}"
    echo -e "${BLUE}🌐 Disponible en: https://hub.docker.com/r/${DOCKER_USERNAME}/${IMAGE_NAME}${NC}"
else
    echo -e "${RED}❌ Error al subir imagen a Docker Hub${NC}"
    echo -e "${YELLOW}💡 Verifica que estés logueado: docker login${NC}"
fi

echo -e "${GREEN}✅ Build completado exitosamente!${NC}"
echo -e "${BLUE}🐳 Imagen Docker: ${DOCKER_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}${NC}"
echo -e "${BLUE}🌐 Docker Hub: https://hub.docker.com/r/${DOCKER_USERNAME}/${IMAGE_NAME}${NC}"
echo -e "${YELLOW}💡 Para ejecutar: docker run -p 8085:8085 ${DOCKER_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}${NC}"
echo -e "${YELLOW}💡 O desde Docker Hub: docker run -p 8085:8085 ${REGISTRY_URL}/${DOCKER_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}${NC}"
