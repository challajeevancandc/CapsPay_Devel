package com.capspay.utils;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.text.Normalizer;
import java.util.regex.Pattern;

public final class AsciiNameSanitizer {

    private static final Logger logger = LoggerFactory.getLogger(AsciiNameSanitizer.class);

    // Regex patterns
    private static final Pattern DIACRITICS = Pattern.compile("\\p{M}+");
    private static final Pattern NON_ASCII = Pattern.compile("[^\\x00-\\x7F]");
    private static final Pattern MULTI_WS = Pattern.compile("\\s+");

    // Malicious pattern detection
    private static final Pattern MALICIOUS_CHARS = Pattern.compile("[<>{}\\\\]");
    private static final Pattern SCRIPT_KEYWORDS = Pattern.compile(
            "(?i)(script|onclick|onerror|onload|javascript|eval|expression|vbscript)",
            Pattern.CASE_INSENSITIVE
    );

    private AsciiNameSanitizer() {
        // utility class - prevent instantiation
    }

    public static String sanitizeName(String input) {
        if (input == null) {
            return null;
        }

        String original = input;
        String s = input.trim();

        if (s.isEmpty()) {
            return s;
        }

        boolean hadNonAscii = containsNonAscii(s);

        // Security: Validate against malicious patterns first
        validateNotMalicious(s, "name");

        // Perform sanitization
        s = replaceUnicodePunctuation(s);
        s = mapSpecialLetters(s);

        // Normalize and strip diacritics
        s = Normalizer.normalize(s, Normalizer.Form.NFKD);
        s = DIACRITICS.matcher(s).replaceAll("");

        // Remove any remaining non-ASCII
        s = NON_ASCII.matcher(s).replaceAll("");

        // More restrictive: Allow only letters, numbers, spaces, hyphens, apostrophes, and periods
        // Allows: A-Z, a-z, 0-9, space, hyphen (-), apostrophe ('), period (.)
        s = s.replaceAll("[^A-Za-z0-9 \\-'.]", "");

        // Normalize whitespace
        s = MULTI_WS.matcher(s).replaceAll(" ").trim();


        if (!original.trim().isEmpty() && s.isEmpty() && hadNonAscii) {
            logger.warn("Name sanitization resulted in empty string. Original contained non-ASCII: [{}]", original);
            throw new IllegalArgumentException(
                    "Name contains only non-ASCII characters that cannot be transliterated to ASCII. " +
                    "Original name: '" + original + "'. " +
                    "Please provide a name using Latin alphabet characters (A-Z)."
            );
        }

        if (!original.equals(s) && logger.isDebugEnabled()) {
            logger.debug("Name sanitized: [{}] -> [{}]", original, s);
        }

        return s;
    }

    public static String sanitizeMiddleInitial(String input) {
        if (input == null) {
            return null;
        }

        String s = input.trim();
        if (s.isEmpty()) {
            return "";
        }

        // Use sanitizeName first
        // No need to call validateNotMalicious() here - avoid redundancy
        s = sanitizeName(input);
        if (s == null || s.isEmpty()) {
            return "";
        }

        // Remove spaces, periods, hyphens, and apostrophes (keep letters and numbers)
        s = s.replaceAll("[\\s.\\-']", "");

        if (s.isEmpty()) {
            return "";
        }

        // Get first character and validate it's a letter or number
        char c = s.charAt(0);

        // If it's a letter, convert to uppercase
        if (c >= 'A' && c <= 'Z') {
            return String.valueOf(c);
        }
        if (c >= 'a' && c <= 'z') {
            return String.valueOf((char) (c - 32)); // Convert to uppercase
        }

        // If it's a number, return as-is
        if (c >= '0' && c <= '9') {
            return String.valueOf(c);
        }

        return "";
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
            logger.warn("Rejected {} with malicious characters", fieldName);
            throw new IllegalArgumentException(
                    "Invalid " + fieldName + ": contains prohibited characters (<>{}\\\\)"
            );
        }

        // Check for script keywords
        if (SCRIPT_KEYWORDS.matcher(input).find()) {
            logger.warn("Rejected {} with script-related keywords", fieldName);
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
                .replace("ß", "ss")
                .replace("ẞ", "SS")
                .replace("Ø", "O")
                .replace("ø", "o")
                .replace("Ł", "L")
                .replace("ł", "l")
                .replace("Đ", "D")
                .replace("đ", "d")
                .replace("Þ", "Th")
                .replace("þ", "th")
                .replace("Æ", "AE")
                .replace("æ", "ae")
                .replace("Œ", "OE")
                .replace("œ", "oe");
    }
}