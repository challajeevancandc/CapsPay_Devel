package com.capspay.utils;

public class SourceContext {
    private static ThreadLocal<String> source = new ThreadLocal<>();

    public static String getSource() {
        return source.get();
    }

    public static void setSource(String source) {
        SourceContext.source.set(source);
    }

    public static void clearSource() {
        source.remove();
    }

}
