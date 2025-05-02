package com.capspay.Kafka.builder;

public interface EventKeyBuilder<T> {

    String buildEventKey(T dto);
}
