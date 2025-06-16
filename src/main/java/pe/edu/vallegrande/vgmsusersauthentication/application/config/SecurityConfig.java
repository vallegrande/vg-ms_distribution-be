package pe.edu.vallegrande.vgmsusersauthentication.application.config;

import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.security.config.annotation.web.reactive.EnableWebFluxSecurity;
import org.springframework.security.config.web.server.SecurityWebFiltersOrder;
import org.springframework.security.config.web.server.ServerHttpSecurity;
import org.springframework.security.web.server.SecurityWebFilterChain;

@Configuration
@EnableWebFluxSecurity
@RequiredArgsConstructor
public class SecurityConfig {

     private final JwtAuthenticationFilter jwtAuthenticationFilter;

     @Bean
     @Profile("prod")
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
                                        "/api/v1/auth/login",
                                        "/api/v1/auth/reset-password",
                                        "/api/v1/auth/validate",
                                        "/api/v1/auth/refresh",
                                        "/api/v1/auth/generate-user-code")
                              .permitAll()
                              .pathMatchers("/api/v1/users/**")
                              .authenticated()
                              .anyExchange().authenticated())
                    .addFilterBefore(jwtAuthenticationFilter, SecurityWebFiltersOrder.AUTHENTICATION)
                    .build();
     }

     @Bean
     @Profile("!prod")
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
}
