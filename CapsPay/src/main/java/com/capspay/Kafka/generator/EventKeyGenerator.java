package com.capspay.Kafka.generator;

public interface EventKeyGenerator<T> {

    String buildEventKey(T dto);
}
