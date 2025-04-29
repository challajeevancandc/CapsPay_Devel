package com.capspay.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class SwaggerUIConfig implements WebMvcConfigurer {

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        // Map the Swagger UI static resources
        registry.addResourceHandler("/api-docs/**")
                .addResourceLocations("classpath:/META-INF/resources/webjars/springfox-swagger-ui/2.9.2/");
        registry.addResourceHandler("/api-docs/v2/api-docs/**")
                .addResourceLocations("classpath:/META-INF/resources/webjars/springfox-swagger-ui/2.9.2/");
    }
}
