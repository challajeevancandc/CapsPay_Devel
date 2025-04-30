package com.capspay.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import springfox.documentation.builders.ApiInfoBuilder;
import springfox.documentation.builders.PathSelectors;
import springfox.documentation.builders.RequestHandlerSelectors;
import springfox.documentation.spi.DocumentationType;
import springfox.documentation.spring.web.plugins.Docket;
import springfox.documentation.swagger2.annotations.EnableSwagger2;

@Configuration
@EnableSwagger2
public class SwaggerConfig {

    @Bean
    public Docket api() {
        return new Docket(DocumentationType.SWAGGER_2) // OAS_30 means OpenAPI 3.0
                .select()
                .apis(RequestHandlerSelectors.basePackage("com.capspay.controller.fms")) // external controller
                /*.apis(RequestHandlerSelectors.basePackage("com.capspay.controller.etc")) // etc controller*/
                .paths(PathSelectors.any())
                .build();
                /*.pathMapping("/api-docs"); // Custom path for Swagger UI
                .apiInfo(new ApiInfoBuilder().title("ExternalController API")
                        .description("Integration API for External Sources")
                        .version("1.0.0")
                        .build());*/
    }


}
