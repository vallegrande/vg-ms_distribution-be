package pe.edu.vallegrande.vgmsusersauthentication.application.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.reactive.function.client.WebClient;
import io.netty.channel.ChannelOption;
import io.netty.handler.timeout.ReadTimeoutHandler;
import io.netty.handler.timeout.WriteTimeoutHandler;
import org.springframework.http.client.reactive.ReactorClientHttpConnector;
import reactor.netty.http.client.HttpClient;

import java.time.Duration;
import java.util.concurrent.TimeUnit;

/**
 * Configuración para clientes HTTP reactivos
 */
@Configuration
public class HttpClientConfig {

     /**
      * Bean para WebClient usado en llamadas HTTP a servicios externos
      * Configurado con timeouts optimizados para mejor rendimiento en aplicaciones
      * reactivas
      *
      * @return WebClient configurado
      */
     @Bean
     public WebClient webClient() {
          // Configurar cliente HTTP con timeouts optimizados para RENIEC
          HttpClient httpClient = HttpClient.create()
                    .option(ChannelOption.CONNECT_TIMEOUT_MILLIS, 3000) // 3 segundos para conectar
                    .responseTimeout(Duration.ofSeconds(5)) // 5 segundos para respuesta
                    .doOnConnected(conn -> conn.addHandlerLast(new ReadTimeoutHandler(5, TimeUnit.SECONDS)) // Timeout
                                                                                                            // de
                                                                                                            // lectura
                              .addHandlerLast(new WriteTimeoutHandler(3, TimeUnit.SECONDS)) // Timeout de escritura
                    );

          return WebClient.builder()
                    .clientConnector(new ReactorClientHttpConnector(httpClient))
                    .codecs(configurer -> configurer.defaultCodecs().maxInMemorySize(1024 * 1024)) // 1MB buffer
                    .build();
     }
}
