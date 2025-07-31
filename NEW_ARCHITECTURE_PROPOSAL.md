# Propuesta de Nueva Arquitectura de Microservicios

## 1. Objetivo

El objetivo de esta propuesta es refactorizar el microservicio `vg-ms-users-authentication` en una arquitectura más escalable, mantenible y segura. Se separarán las responsabilidades de **Gestión de Usuarios** y **Autenticación** en dos microservicios independientes, orquestados por un **API Gateway**.

Esta separación mejora la cohesión de cada servicio, reduce el acoplamiento y permite que los equipos puedan desarrollar, desplegar y escalar cada dominio de forma independiente.

## 2. Mapa Conceptual y Flujo de Comunicación

La nueva arquitectura se compondrá de tres elementos principales: API Gateway, Servicio de Autenticación y Servicio de Usuarios.

### Descripción del Flujo:

1.  **Cliente (Frontend/Móvil)**: Realiza todas las peticiones al **API Gateway**. Nunca se comunica directamente con los microservicios internos.
2.  **API Gateway (ms-gateway)**:
    *   Actúa como punto de entrada único (Single Point of Entry).
    *   Enruta las peticiones a los microservicios correspondientes.
    *   **Función Crítica**: Intercepta las peticiones a rutas protegidas para validar el token JWT.
3.  **Servicio de Autenticación (ms-authentication)**:
    *   Gestiona el inicio de sesión (`/login`), generando un token JWT si las credenciales son válidas.
    *   Provee un endpoint (`/validate`) para que el API Gateway pueda validar los tokens.
    *   Maneja la lógica de refresco de tokens.
4.  **Servicio de Usuarios (ms-users)**:
    *   Gestiona toda la lógica de negocio relacionada con los usuarios (CRUD, perfiles, direcciones, etc.).
    *   Sus endpoints están protegidos y solo son accesibles a través del Gateway con un token válido.

### Diagrama de Secuencia (Flujo de Autenticación y Acceso a Recurso)

```mermaid
sequenceDiagram
    participant Client as Cliente
    participant Gateway as API Gateway
    participant AuthService as Servicio de Autenticación
    participant UserService as Servicio de Usuarios

    %% Flujo de Login
    Client->>+Gateway: POST /api/auth/login (usuario, clave)
    Gateway->>+AuthService: POST /auth/login (usuario, clave)
    AuthService-->>-Gateway: { "token": "jwt.token.aqui" }
    Gateway-->>-Client: { "token": "jwt.token.aqui" }

    %% Flujo de Acceso a Recurso Protegido
    Client->>+Gateway: GET /api/users/me (Header: Bearer jwt.token.aqui)
    Gateway->>+AuthService: POST /auth/validate (token)
    Note right of Gateway: El Gateway valida el token ANTES de pasar la petición.
    AuthService-->>-Gateway: { "isValid": true, "userId": "123" }
    Gateway->>+UserService: GET /users/123
    UserService-->>-Gateway: { "id": "123", "name": "Javier", ... }
    Gateway-->>-Client: { "id": "123", "name": "Javier", ... }
```

## 3. Propuesta de Estructura de Directorios

Se mantendrá la estructura basada en **Arquitectura Hexagonal (DDD)** para garantizar la consistencia con el trabajo previo.

---

### 3.1. Nuevo `ms-users` (Servicio de Usuarios)

Este servicio se centrará exclusivamente en la lógica de negocio de los usuarios. Se eliminarán todas las clases relacionadas con JWT y autenticación.

```
vg-ms-users/
├── pom.xml
├── src/
│   └── main/
│       ├── java/
│       │   └── pe/edu/vallegrande/vgmsusers/
│       │       ├── VgMsUsersApplication.java
│       │       ├── application/
│       │       │   ├── config/
│       │       │   │   ├── CorsConfig.java
│       │       │   │   └── OpenApiConfig.java
│       │       │   └── service/
│       │       │       ├── UserService.java
│       │       │       └── impl/
│       │       │           └── UserServiceImpl.java
│       │       ├── domain/
│       │       │   ├── enums/
│       │       │   │   ├── DocumentType.java
│       │       │   │   └── StatusUsers.java
│       │       │   └── model/
│       │       │       ├── AddressUsers.java
│       │       │       ├── Contact.java
│       │       │       ├── PersonalInfo.java
│       │       │       └── User.java
│       │       └── infrastructure/
│       │           ├── dto/
│       │           │   ├── request/
│       │           │   │   ├── UserCreateRequest.java
│       │           │   │   └── UserUpdateRequest.java
│       │           │   └── response/
│       │           │       └── UserResponse.java
│       │           ├── exception/
│       │           │   └── GlobalExceptionHandler.java
│       │           ├── repository/
│       │           │   └── UserRepository.java // Repositorio para la entidad User
│       │           └── rest/
│       │               └── UserRest.java       // Endpoints: /users
│       └── resources/
│           └── application.yml
└── ...
```

---

### 3.2. Nuevo `ms-authentication` (Servicio de Autenticación)

Este servicio será nuevo y contendrá toda la lógica de autenticación, validación y generación de tokens.

```
vg-ms-authentication/
├── pom.xml
├── src/
│   └── main/
│       ├── java/
│       │   └── pe/edu/vallegrande/vgmsauthentication/
│       │       ├── VgMsAuthenticationApplication.java
│       │       ├── application/
│       │       │   ├── config/
│       │       │   │   ├── CorsConfig.java
│       │       │   │   ├── JwtConfig.java
│       │       │   │   ├── OpenApiConfig.java
│       │       │   │   └── PasswordConfig.java
│       │       │   └── service/
│       │       │       ├── AuthenticationService.java
│       │       │       └── impl/
│       │       │           └── AuthenticationServiceImpl.java
│       │       ├── domain/
│       │       │   ├── model/
│       │       │   │   └── AuthCredential.java // Modelo simplificado para autenticación
│       │       │   └── enums/
│       │       │       └── RolesUsers.java
│       │       └── infrastructure/
│       │           ├── dto/
│       │           │   ├── request/
│       │           │   │   ├── LoginRequest.java
│       │           │   │   └── RefreshTokenRequest.java
│       │           │   └── response/
│       │           │       ├── AuthResponse.java
│       │           │       └── TokenValidationResponse.java
│       │           ├── exception/
│       │           │   └── GlobalExceptionHandler.java
│       │           ├── repository/
│       │           │   └── AuthRepository.java // Repositorio que consulta la BD de usuarios
│       │           └── rest/
│       │               └── AuthRest.java       // Endpoints: /auth/login, /auth/validate
│       └── resources/
│           └── application.yml
└── ...
```
**Nota sobre `AuthRepository`**: Este repositorio necesitará acceso de solo lectura a la tabla de usuarios para verificar credenciales. Puede compartir la misma base de datos que `ms-users` o comunicarse vía un cliente Feign, pero el acceso directo a la BD es un patrón común y más simple para esta dupla de servicios.

---

### 3.3. Nuevo `ms-gateway` (API Gateway)

Este servicio actuará como el enrutador principal. Su configuración es clave. Se recomienda usar **Spring Cloud Gateway**.

```
vg-ms-gateway/
├── pom.xml
├── src/
│   └── main/
│       ├── java/
│       │   └── pe/edu/vallegrande/vgmsgateway/
│       │       ├── VgMsGatewayApplication.java
│       │       └── config/
│       │           └── AuthenticationFilter.java // Filtro global para validar tokens
│       └── resources/
│           └── application.yml
└── ...
```

El archivo `application.yml` del Gateway contendrá la configuración de enrutamiento:

```yaml
server:
  port: 8080

spring:
  application:
    name: vg-ms-gateway
  cloud:
    gateway:
      routes:
        # Ruta para el servicio de autenticación (abierta)
        - id: ms-authentication
          uri: lb://vg-ms-authentication # O http://localhost:8082
          predicates:
            - Path=/api/auth/**

        # Ruta para el servicio de usuarios (protegida por el filtro)
        - id: ms-users
          uri: lb://vg-ms-users # O http://localhost:8081
          predicates:
            - Path=/api/users/**
          filters:
            - AuthenticationFilter # Filtro personalizado que valida el JWT

# Configuración del Service Discovery (Eureka, Consul, etc.)
# eureka:
#   client:
#     serviceUrl:
#       defaultZone: http://localhost:8761/eureka
```
