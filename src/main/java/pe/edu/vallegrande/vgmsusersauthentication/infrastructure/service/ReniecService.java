package pe.edu.vallegrande.vgmsusersauthentication.infrastructure.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.reactive.function.client.WebClient;
import org.springframework.web.reactive.function.client.WebClientResponseException;
import reactor.core.publisher.Mono;
import pe.edu.vallegrande.vgmsusersauthentication.infrastructure.dto.PersonalDataDto;
import pe.edu.vallegrande.vgmsusersauthentication.infrastructure.dto.ReniecResponseDto;

/**
 * Servicio reactivo para integración con la API de RENIEC
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class ReniecService {

     private final WebClient webClient;

     @Value("${external.reniec.api.url}")
     private String reniecApiUrl;

     @Value("${external.reniec.api.token}")
     private String reniecApiToken;

     /**
      * Consulta los datos de una persona por su número de DNI de forma reactiva
      *
      * @param documentNumber Número de DNI a consultar
      * @return Mono<PersonalDataDto> con los datos de la persona
      */
     public Mono<PersonalDataDto> getPersonalDataByDni(String documentNumber) {
          long startTime = System.currentTimeMillis();

          log.info("🔍 Iniciando consulta RENIEC reactiva para DNI: {}", documentNumber);

          // Construir la URL con el parámetro
          String url = reniecApiUrl + "?numero=" + documentNumber;

          return webClient
                    .get()
                    .uri(url)
                    .headers(headers -> {
                         headers.set("Authorization", "Bearer " + reniecApiToken);
                         headers.set("Content-Type", "application/json");
                         headers.set("Accept", "application/json");
                         headers.set("Connection", "keep-alive");
                         headers.set("Cache-Control", "no-cache");
                    })
                    .retrieve()
                    .bodyToMono(ReniecResponseDto.class)
                    .doOnNext(reniecData -> {
                         long responseTime = System.currentTimeMillis() - startTime;
                         log.info("✅ Datos obtenidos exitosamente de RENIEC para DNI: {} en {}ms",
                                   documentNumber, responseTime);
                         log.debug("📄 Datos RENIEC recibidos: {}", reniecData);
                    })
                    .map(this::processReniecData)
                    .doOnNext(result -> {
                         log.info("🔄 Datos procesados para DNI: {} - Usuario generado: {}",
                                   documentNumber, result.getGeneratedUsername());
                    })
                    .doOnError(error -> {
                         long errorTime = System.currentTimeMillis() - startTime;
                         log.error("❌ Error al consultar RENIEC para DNI {} en {}ms: {}",
                                   documentNumber, errorTime, error.getMessage());
                    })
                    .onErrorMap(WebClientResponseException.class, ex -> {
                         String errorMessage = switch (ex.getStatusCode().value()) {
                              case 400 -> "DNI inválido o con formato incorrecto";
                              case 404 -> "No se encontraron datos para el DNI proporcionado";
                              case 503 -> "Servicio de RENIEC no disponible temporalmente";
                              default -> "Error al consultar datos de RENIEC: " + ex.getMessage();
                         };
                         return new RuntimeException(errorMessage);
                    })
                    .onErrorMap(Exception.class,
                              ex -> new RuntimeException("Error al consultar datos de RENIEC: " + ex.getMessage()));
     }

     /**
      * Procesa los datos obtenidos de RENIEC y genera el username
      *
      * @param reniecData Datos obtenidos de RENIEC
      * @return PersonalDataDto procesado
      */
     private PersonalDataDto processReniecData(ReniecResponseDto reniecData) {
          PersonalDataDto personalData = new PersonalDataDto();

          // Asignar datos básicos
          personalData.setFirstName(reniecData.getFirstName());
          personalData.setFirstLastName(reniecData.getFirstLastName());
          personalData.setSecondLastName(reniecData.getSecondLastName());

          // Concatenar ambos apellidos para el campo lastName
          String fullLastName = reniecData.getFirstLastName();
          if (reniecData.getSecondLastName() != null && !reniecData.getSecondLastName().trim().isEmpty()) {
               fullLastName += " " + reniecData.getSecondLastName();
          }
          personalData.setLastName(fullLastName);

          personalData.setFullName(reniecData.getFullName());
          personalData.setDocumentNumber(reniecData.getDocumentNumber());

          // Generar username: primera letra del nombre + primer apellido
          String generatedUsername = generateUsername(reniecData.getFirstName(), reniecData.getFirstLastName());
          personalData.setGeneratedUsername(generatedUsername);

          return personalData;
     }

     /**
      * Genera el username siguiendo el patrón: primera letra del nombre + primer
      * apellido
      * Ejemplo: Isael Fatama -> IFatama
      *
      * @param firstName     Nombre de la persona
      * @param firstLastName Primer apellido de la persona
      * @return Username generado
      */
     private String generateUsername(String firstName, String firstLastName) {
          if (firstName == null || firstName.trim().isEmpty() ||
                    firstLastName == null || firstLastName.trim().isEmpty()) {
               throw new IllegalArgumentException("El nombre y apellido son requeridos para generar el username");
          }

          // Limpiar y obtener primera letra del nombre
          String cleanFirstName = firstName.trim().toUpperCase();
          String firstLetter = cleanFirstName.substring(0, 1);

          // Limpiar apellido y capitalizar solo la primera letra
          String cleanLastName = firstLastName.trim().toLowerCase();
          String capitalizedLastName = cleanLastName.substring(0, 1).toUpperCase() +
                    cleanLastName.substring(1);

          return firstLetter + capitalizedLastName;
     }
}
