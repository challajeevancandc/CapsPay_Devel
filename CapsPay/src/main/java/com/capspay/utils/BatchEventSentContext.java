package com.capspay.utils;

public class BatchEventSentContext {
    private static ThreadLocal<Long> batchEventSent = new ThreadLocal<>();

    private BatchEventSentContext() {
        // Prevent instantiation
    }

    public static Long getBatchEventSent() {
        return batchEventSent.get();
    }

    public static void setBatchEventSent(Long batchId) {
        BatchEventSentContext.batchEventSent.set(batchId);
    }

    public static void clearBatchEventSet() {
        batchEventSent.remove();
    }

}
