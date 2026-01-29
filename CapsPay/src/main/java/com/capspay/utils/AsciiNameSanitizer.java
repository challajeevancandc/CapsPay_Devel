package com.capspay.utils;

import java.text.Normalizer;
import java.util.regex.Pattern;

public final class AsciiNameSanitizer {

    private static final Pattern DIACRITICS = Pattern.compile("\\p{M}+");
    private static final Pattern NON_ASCII = Pattern.compile("[^\\x00-\\x7F]");
    private static final Pattern MULTI_WS = Pattern.compile("\\s+");
    private static final Pattern MALICIOUS_CHARS = Pattern.compile("[<>{}\\\\]");
    private static final Pattern SCRIPT_KEYWORDS = Pattern.compile(
            "(?i)(script|onclick|onerror|onload|javascript|eval|expression|vbscript)",
            Pattern.CASE_INSENSITIVE
    );

    private AsciiNameSanitizer() {
    }

    public static String sanitizeName(String input) {
        if (input == null) {
            return null;
        }

        String s = input.trim();
        if (s.isEmpty()) {
            return s;
        }

        validateNotMalicious(s, "name");

        s = replaceUnicodePunctuation(s);
        s = mapSpecialLetters(s);
        s = Normalizer.normalize(s, Normalizer.Form.NFKD);
        s = DIACRITICS.matcher(s).replaceAll("");
        s = NON_ASCII.matcher(s).replaceAll("");
        s = s.replaceAll("[^A-Za-z0-9 \\-'.]", "");
        s = MULTI_WS.matcher(s).replaceAll(" ").trim();

        return s;
    }

    public static String sanitizeMiddleInitial(String input) {
        String s = sanitizeName(input);
        if (s == null || s.isEmpty()) {
            return "";
        }

        s = s.replaceAll("[\\s.\\-']", "");
        if (s.isEmpty()) {
            return "";
        }

        return s.toUpperCase();
    }

    public static boolean containsNonAscii(String input) {
        if (input == null || input.isEmpty()) {
            return false;
        }
        return NON_ASCII.matcher(input).find();
    }

    private static void validateNotMalicious(String input, String fieldName) {
        if (input == null || input.isEmpty()) {
            return;
        }

        if (MALICIOUS_CHARS.matcher(input).find()) {
            throw new IllegalArgumentException(
                    "Invalid " + fieldName + ": contains prohibited characters (<>{}\\\\)"
            );
        }

        if (SCRIPT_KEYWORDS.matcher(input).find()) {
            throw new IllegalArgumentException(
                    "Invalid " + fieldName + ": contains prohibited script-related content"
            );
        }
    }

    private static String replaceUnicodePunctuation(String s) {
        return s
                .replace('\u2018', '\'')
                .replace('\u2019', '\'')
                .replace('\u201B', '\'')
                .replace('\u2032', '\'')
                .replace('\u201C', '"')
                .replace('\u201D', '"')
                .replace('\u201F', '"')
                .replace('\u2010', '-')
                .replace('\u2011', '-')
                .replace('\u2012', '-')
                .replace('\u2013', '-')
                .replace('\u2014', '-')
                .replace('\u2212', '-')
                .replace('\u00A0', ' ');
    }

    private static String mapSpecialLetters(String s) {
        return s
                // German sharp s
                .replace("\u00DF", "ss")  // ß
                .replace("\u1E9E", "SS")  // ẞ
                // Nordic O with stroke
                .replace("\u00D8", "O")   // Ø
                .replace("\u00F8", "o")   // ø
                // Polish L with stroke
                .replace("\u0141", "L")   // Ł
                .replace("\u0142", "l")   // ł
                // Serbian/Croatian D with stroke
                .replace("\u0110", "Dj")  // Đ
                .replace("\u0111", "dj")  // đ
                // Icelandic Thorn
                .replace("\u00DE", "Th")  // Þ
                .replace("\u00FE", "th")  // þ
                // Ligatures
                .replace("\u00C6", "AE")  // Æ
                .replace("\u00E6", "ae")  // æ
                .replace("\u0152", "OE")  // Œ
                .replace("\u0153", "oe"); // œ
    }
}