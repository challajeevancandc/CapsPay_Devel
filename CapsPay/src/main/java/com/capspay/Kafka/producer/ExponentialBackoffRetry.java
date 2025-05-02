package com.capspay.Kafka.producer;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.util.Random;
import java.util.function.Supplier;

@Component
public class ExponentialBackoffRetry {

    private static final Logger logger = LoggerFactory.getLogger(ExponentialBackoffRetry.class);

    private final int maxRetries;
    private final long initialDelayMillis;
    private final long maxDelayMillis;
    private final Random random = new Random();


    public ExponentialBackoffRetry(
            @Value("${MAX_RETRIES: 3}") int maxRetries,
            @Value("${INITIAL_DELAY_MILLIS: 100}") long initialDelayMillis,
            @Value("${MAX_DELAY_MILLIS: 1000}") long maxDelayMillis) {
        this.maxRetries = maxRetries;
        this.initialDelayMillis = initialDelayMillis;
        this.maxDelayMillis = maxDelayMillis;
    }

    public <T> T retry(Supplier<T> operation) throws Exception {
        int attempts = 0;
        long currentDelay = initialDelayMillis;

        while (attempts <= maxRetries) {
            try {
                return operation.get();
            } catch (Exception e) {
                attempts++;
                if (attempts > maxRetries) {
                    throw new Exception("Max retry attempts exceeded", e);
                }
                // Introduce jitter to avoid synchronized retries
                long jitter = (long)(random.nextDouble() * currentDelay / 4);
                long delayWithJitter = currentDelay + jitter;

                logger.info("Attempt {} failed. Retrying in {}ms", attempts, delayWithJitter);
                Thread.sleep(delayWithJitter);
                currentDelay = Math.min(currentDelay * 2, maxDelayMillis);
            }
        }
        throw new Exception("Unknown error occurred"); // Should not happen, but added for safety
    }
}
