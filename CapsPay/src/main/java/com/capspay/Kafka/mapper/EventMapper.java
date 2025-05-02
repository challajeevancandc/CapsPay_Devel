package com.capspay.Kafka.mapper;

import com.capspay.Kafka.service.ActionType;

import java.util.Map;

public interface EventMapper<T> {

    Map<String, Object> buildEventMap(T dto, ActionType actionType);
}
