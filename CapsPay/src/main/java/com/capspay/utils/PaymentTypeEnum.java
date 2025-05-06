package com.capspay.utils;

public enum PaymentTypeEnum {

    HOURLY("HOURLY"),

    SALARY("SALARY");

    private String value;

    PaymentTypeEnum(String value) {
        this.value = value;
    }

    public static PaymentTypeEnum fromValue(String value) {
        for (PaymentTypeEnum b : PaymentTypeEnum.values()) {
            if (b.value.equals(value)) {
                return b;
            }
        }
        throw new IllegalArgumentException("Unexpected value '" + value + "'");
    }

    public String getValue() {
        return value;
    }

    @Override
    public String toString() {
        return String.valueOf(value);
    }
}