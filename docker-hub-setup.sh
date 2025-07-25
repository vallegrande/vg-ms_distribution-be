#!/bin/bash

# =============================================================================
# SCRIPT DE CONFIGURACIÓN DOCKER HUB - MICROSERVICIO DE USUARIOS
# =============================================================================
# Script para configurar y gestionar la imagen en Docker Hub
# =============================================================================

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Variables
DOCKER_USERNAME="isaelfatamadev"
IMAGE_NAME="vg-ms-users-authentication"
IMAGE_TAG="latest"
REGISTRY_URL="docker.io"

echo -e "${BLUE}🐳 Configuración Docker Hub para ${DOCKER_USERNAME}/${IMAGE_NAME}${NC}"

# Función para mostrar ayuda
show_help() {
    echo -e "${YELLOW}📚 Uso del script:${NC}"
    echo -e "  ${GREEN}./docker-hub-setup.sh login${NC}     - Login en Docker Hub"
    echo -e "  ${GREEN}./docker-hub-setup.sh build${NC}     - Build y push imagen"
    echo -e "  ${GREEN}./docker-hub-setup.sh pull${NC}      - Descargar imagen"
    echo -e "  ${GREEN}./docker-hub-setup.sh run${NC}       - Ejecutar contenedor"
    echo -e "  ${GREEN}./docker-hub-setup.sh info${NC}      - Información de imagen"
    echo -e "  ${GREEN}./docker-hub-setup.sh clean${NC}     - Limpiar imágenes locales"
}

# Función para login en Docker Hub
docker_login() {
    echo -e "${YELLOW}🔐 Iniciando login en Docker Hub...${NC}"
    echo -e "${BLUE}Usuario: ${DOCKER_USERNAME}${NC}"
    docker login --username "${DOCKER_USERNAME}"

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Login exitoso en Docker Hub${NC}"
    else
        echo -e "${RED}❌ Error en login${NC}"
        exit 1
    fi
}

# Función para build y push
build_and_push() {
    echo -e "${BLUE}🔨 Ejecutando build optimizado...${NC}"
    if [ -f "./build-optimized.sh" ]; then
        chmod +x build-optimized.sh
        ./build-optimized.sh
    else
        echo -e "${RED}❌ No se encontró build-optimized.sh${NC}"
        exit 1
    fi
}

# Función para pull imagen
pull_image() {
    echo -e "${BLUE}📥 Descargando imagen desde Docker Hub...${NC}"
    docker pull ${DOCKER_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}
    echo -e "${GREEN}✅ Imagen descargada exitosamente${NC}"
}

# Función para ejecutar contenedor
run_container() {
    echo -e "${BLUE}🚀 Ejecutando contenedor...${NC}"
    echo -e "${YELLOW}Puerto: 8085${NC}"

    # Verificar si el contenedor ya está ejecutándose
    if docker ps | grep -q "${IMAGE_NAME}"; then
        echo -e "${YELLOW}⚠️ Contenedor ya está ejecutándose${NC}"
        docker ps | grep "${IMAGE_NAME}"
        return
    fi

    # Ejecutar contenedor
    docker run -d \
        --name ${IMAGE_NAME} \
        -p 8085:8085 \
        ${DOCKER_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}

    echo -e "${GREEN}✅ Contenedor iniciado exitosamente${NC}"
    echo -e "${BLUE}🌐 Accede a: http://localhost:8085${NC}"
    echo -e "${BLUE}📚 Swagger UI: http://localhost:8085/swagger-ui.html${NC}"
}

# Función para mostrar información
show_info() {
    echo -e "${BLUE}📊 Información de la imagen:${NC}"
    echo -e "${YELLOW}Docker Hub URL: https://hub.docker.com/r/${DOCKER_USERNAME}/${IMAGE_NAME}${NC}"

    # Mostrar imagen local si existe
    if docker images | grep -q "${DOCKER_USERNAME}/${IMAGE_NAME}"; then
        echo -e "${GREEN}📦 Imagen local encontrada:${NC}"
        docker images ${DOCKER_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}
    else
        echo -e "${YELLOW}⚠️ No hay imagen local. Ejecuta 'pull' para descargar${NC}"
    fi

    # Mostrar contenedor si está ejecutándose
    if docker ps | grep -q "${IMAGE_NAME}"; then
        echo -e "${GREEN}🚀 Contenedor ejecutándose:${NC}"
        docker ps | grep "${IMAGE_NAME}"
    else
        echo -e "${YELLOW}⚠️ No hay contenedor ejecutándose${NC}"
    fi
}

# Función para limpiar imágenes
clean_images() {
    echo -e "${YELLOW}🧹 Limpiando imágenes locales...${NC}"

    # Parar contenedor si está ejecutándose
    if docker ps | grep -q "${IMAGE_NAME}"; then
        echo -e "${BLUE}🛑 Parando contenedor...${NC}"
        docker stop ${IMAGE_NAME}
        docker rm ${IMAGE_NAME}
    fi

    # Eliminar imágenes locales
    docker rmi ${DOCKER_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG} 2>/dev/null || true
    docker rmi ${IMAGE_NAME}:${IMAGE_TAG} 2>/dev/null || true

    # Limpiar imágenes sin usar
    docker image prune -f

    echo -e "${GREEN}✅ Limpieza completada${NC}"
}

# Procesar argumentos
case "${1}" in
    "login")
        docker_login
        ;;
    "build")
        build_and_push
        ;;
    "pull")
        pull_image
        ;;
    "run")
        run_container
        ;;
    "info")
        show_info
        ;;
    "clean")
        clean_images
        ;;
    *)
        show_help
        ;;
esac
