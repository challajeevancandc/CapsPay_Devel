package com.capspay.Kafka.service;

import java.util.Arrays;

public enum ActionType {
    CREATE("Add"), UPDATE("Update"), DELETE("Delete"), UNKNOWN("");

    private final String value;

    ActionType(String value) {
        this.value = value;
    }

    public static ActionType resolve(String action) {
        if (action == null || action.trim().isEmpty()) {
            return UNKNOWN;
        }

        return Arrays.stream(values())
                .filter(actionType -> actionType.value.equalsIgnoreCase(action.trim()))
                .findFirst()
                .orElse(UNKNOWN);
    }

    @Override
    public String toString() {
        return this.name().toLowerCase();
    }
}