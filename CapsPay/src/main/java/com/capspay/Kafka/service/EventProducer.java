package com.capspay.Kafka.service;

public interface EventProducer<T> {

    void sendEvent(T dto, ActionType actionType);
}
