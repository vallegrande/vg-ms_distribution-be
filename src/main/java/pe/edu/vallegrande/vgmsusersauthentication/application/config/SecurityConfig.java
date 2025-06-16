package pe.edu.vallegrande.vgmsusersauthentication.application.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.security.config.annotation.web.reactive.EnableWebFluxSecurity;
import org.springframework.security.config.web.server.ServerHttpSecurity;
import org.springframework.security.web.server.SecurityWebFilterChain;

/**
 * Configuración de seguridad para Spring WebFlux
 * En modo desarrollo permite acceso a todas las rutas
 */
@Configuration
@EnableWebFluxSecurity
public class SecurityConfig {
     @Bean
     @Profile("dev")
     public SecurityWebFilterChain devSecurityFilterChain(ServerHttpSecurity http) {
          return http
                    .cors(cors -> cors.disable())
                    .csrf(csrf -> csrf.disable())
                    .httpBasic(httpBasic -> httpBasic.disable())
                    .formLogin(formLogin -> formLogin.disable())
                    .authorizeExchange(exchanges -> exchanges
                              .anyExchange().permitAll())
                    .build();
     }

     @Bean
     @Profile("!dev")
     public SecurityWebFilterChain prodSecurityFilterChain(ServerHttpSecurity http) {
          return http
                    .cors(cors -> cors.disable())
                    .csrf(csrf -> csrf.disable())
                    .httpBasic(httpBasic -> httpBasic.disable())
                    .formLogin(formLogin -> formLogin.disable())
                    .authorizeExchange(exchanges -> exchanges
                              .pathMatchers(
                                        "/",
                                        "/swagger-ui.html",
                                        "/swagger-ui/**",
                                        "/webjars/**",
                                        "/v3/api-docs/**",
                                        "/api-docs/**",
                                        "/actuator/**",
                                        "/api/v1/health",
                                        "/api/v1/auth/login")
                              .permitAll()
                              .anyExchange().authenticated())
                    .build();
     }
}
