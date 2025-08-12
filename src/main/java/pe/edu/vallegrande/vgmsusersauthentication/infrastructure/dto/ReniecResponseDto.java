package pe.edu.vallegrande.vgmsusersauthentication.infrastructure.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import com.fasterxml.jackson.annotation.JsonProperty;

/**
 * DTO para la respuesta de la API de RENIEC
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ReniecResponseDto {

     @JsonProperty("first_name")
     private String firstName;

     @JsonProperty("first_last_name")
     private String firstLastName;

     @JsonProperty("second_last_name")
     private String secondLastName;

     @JsonProperty("full_name")
     private String fullName;

     @JsonProperty("document_number")
     private String documentNumber;
}
