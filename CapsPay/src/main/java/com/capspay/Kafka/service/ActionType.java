package com.capspay.Kafka.service;

import java.util.Arrays;

public enum ActionType {
    CREATE("Add"), UPDATE("Update"), DELETE("Delete");

    private final String value;

    ActionType(String value) {
        this.value = value;
    }

    public static ActionType resolve(String action) {
        return Arrays.stream(values()).filter(actionType -> actionType.value.equals(action)).findFirst().orElse(null);
    }

    @Override
    public String toString() {
        return this.name().toLowerCase();
    }
}
