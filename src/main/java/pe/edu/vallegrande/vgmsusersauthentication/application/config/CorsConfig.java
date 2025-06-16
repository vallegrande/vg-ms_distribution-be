package pe.edu.vallegrande.vgmsusersauthentication.application.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.reactive.CorsWebFilter;
import org.springframework.web.cors.reactive.UrlBasedCorsConfigurationSource;

import java.util.Arrays;
import java.util.List;

/**
 * Configuración de CORS para permitir solicitudes desde diferentes orígenes
 */
@Configuration
public class CorsConfig {

     @Bean
     public CorsWebFilter corsWebFilter() {
          CorsConfiguration corsConfiguration = new CorsConfiguration();

          corsConfiguration.setAllowedOriginPatterns(List.of("*"));

          corsConfiguration.setAllowedMethods(Arrays.asList(
                    "GET", "POST", "PUT", "DELETE", "PATCH", "OPTIONS"));

          corsConfiguration.setAllowedHeaders(Arrays.asList(
                    "Origin", "Content-Type", "Accept", "Authorization",
                    "Access-Control-Request-Method", "Access-Control-Request-Headers",
                    "X-Requested-With", "Accept-Language", "Accept-Encoding"));

          corsConfiguration.setExposedHeaders(Arrays.asList(
                    "Access-Control-Allow-Origin", "Access-Control-Allow-Credentials",
                    "Authorization", "Content-Disposition"));

          corsConfiguration.setAllowCredentials(true);

          corsConfiguration.setMaxAge(3600L);

          UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
          source.registerCorsConfiguration("/**", corsConfiguration);

          return new CorsWebFilter(source);
     }
}
