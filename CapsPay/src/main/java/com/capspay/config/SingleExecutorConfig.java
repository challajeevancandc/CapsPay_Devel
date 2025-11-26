package com.capspay.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

@Configuration
public class SingleExecutorConfig {

    @Bean(name = "masterTaxExecutor", destroyMethod = "shutdown")
    public ExecutorService masterTaxExecutor() {
        return Executors.newSingleThreadExecutor();
    }
}