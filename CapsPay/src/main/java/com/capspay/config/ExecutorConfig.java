package com.capspay.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.ThreadFactory;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.concurrent.TimeUnit;

@Configuration
public class ExecutorConfig {
    @Bean(name = "reportExecutor", destroyMethod = "shutdown")
    public ExecutorService reportExecutor() {

        return new ThreadPoolExecutor(
                10,                     // corePoolSize
                25,                     // maxPoolSize
                60L, TimeUnit.SECONDS, // keepAliveTime
                new ArrayBlockingQueue<>(50), // queue
                new ThreadPoolExecutor.CallerRunsPolicy() // backpressure
        );
    }
}
