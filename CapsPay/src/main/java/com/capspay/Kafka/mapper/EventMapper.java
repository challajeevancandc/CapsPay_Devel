package com.capspay.Kafka.mapper;

import java.util.Map;

public interface EventMapper<T> {

    Map<String, Object> buildEventMap(T dto);
}
