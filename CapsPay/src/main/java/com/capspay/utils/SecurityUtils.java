package com.capspay.utils;

import org.apache.commons.io.FilenameUtils;
import org.owasp.encoder.Encode;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.File;
import java.io.IOException;
import java.io.UnsupportedEncodingException;
import java.net.URLDecoder;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.regex.Pattern;

/**
 * Security utility class for file path and filename validation.
 * Prevents path traversal attacks and other file-related security vulnerabilities.
 *
 * Uses Apache Commons IO for path normalization and OWASP Encoder for safe output encoding.
 */
public final class SecurityUtils {

    private static final Logger logger = LoggerFactory.getLogger(SecurityUtils.class);

    // Configuration constants
    private static final int MAX_FILENAME_LENGTH = 255;
    private static final long MAX_FILE_SIZE_BYTES = 100L * 1024L * 1024L; // 100 MB
    private static final int MAX_HEADER_LENGTH = 200;
    private static final String DEFAULT_ENCODING = "UTF-8";

    // Character validation patterns
    private static final String ALLOWED_FILENAME_CHARACTERS_PATTERN = "^[a-zA-Z0-9._\\-\\s()\\[\\]]+$";
    private static final Pattern ALLOWED_FILENAME_REGEX = Pattern.compile(ALLOWED_FILENAME_CHARACTERS_PATTERN);

    /**
     * Comprehensive regex pattern for detecting path traversal attacks.
     * Covers multiple attack vectors including:
     * - Basic traversal (.., ../, ..\)
     * - URL encoded (%2e%2e, %2e%2e%2f, etc)
     * - Double URL encoded (%252e%252e)
     * - UTF-8 overlong encoding (%c0%ae, %c1%9c)
     * - Null byte injection (%00)
     * - Mixed encoding and obfuscation attempts
     */
    private static final Pattern PATH_TRAVERSAL_PATTERN = Pattern.compile(
        "(?i)" +  // Case insensitive matching
        "(?:" +
            // Basic parent directory patterns
            "\\.{2,}" +                                    // Two or more consecutive dots (.., ..., ....)
            "|" +
            // Path separators with dots
            "(?:\\.\\.[\\\\/])" +                          // ../ or ..\ (parent directory navigation)
            "|" +
            "(?:[\\\\/]\\.{2})" +                          // /.. or \.. (separator followed by dots)
            "|" +
            // URL encoded dots (single encoding)
            "(?:%2e){2,}" +                                // %2e%2e (URL encoded ..)
            "|" +
            "(?:(?:%2e){2}(?:%2f|%5c|/))" +               // %2e%2e/ or %2e%2e%2f or %2e%2e%5c
            "|" +
            // Double URL encoded patterns
            "(?:%252e){2,}" +                              // %252e%252e (double encoded ..)
            "|" +
            "(?:(?:%252e){2}(?:%252f|%255c))" +           // %252e%252e%252f or %252e%252e%255c
            "|" +
            // UTF-8 overlong encoding (malicious encoding bypasses)
            "%c0%ae" +                                     // UTF-8 overlong encoding of dot
            "|" +
            "%c1%9c" +                                     // UTF-8 overlong alternative encoding
            "|" +
            // Null byte injection
            "%00" +                                        // URL encoded null byte
            "|" +
            "\\x00" +                                      // Hex null byte
            "|" +
            // Special character combinations with dots
            "\\.{2}[;%]" +                                // ..;  or ..% (semicolon/percent after dots)
            "|" +
            // Current directory patterns
            "(?:^|[\\\\/])\\.[\\\\/]" +                   // ./ or .\ at start or after separator
            "|" +
            // Multiple consecutive slashes
            "[\\\\/]{2,}" +                               // // or \\ or mixed
        ")"
    );

    // Special constants
    private static final String NULL_BYTE_CHARACTER = "\0";
    private static final String UNIX_PATH_SEPARATOR = "/";
    private static final String WINDOWS_PATH_SEPARATOR = "\\";
    private static final String DEFAULT_DOWNLOAD_FILENAME = "download";
    private static final String HIDDEN_FILE_PREFIX = "file";
    private static final String REPLACEMENT_CHARACTER = "_";

    private SecurityUtils() {
        throw new IllegalStateException("Utility class - cannot be instantiated");
    }



    public static String sanitizeFileName(String userInput) throws SecurityException {
        if (userInput == null || userInput.trim().isEmpty()) {
            logger.error("SECURITY: Filename is null or empty");
            throw new SecurityException("Invalid file name: input is null or empty");
        }

        String original = userInput;
        userInput = userInput.trim();

        // Check for path traversal patterns BEFORE URL decoding
        if (containsPathTraversal(userInput)) {
            logger.error("SECURITY ALERT: Path traversal attempt detected (pre-decode). Input: '{}'", original);
            throw new SecurityException("Path traversal attempt detected");
        }

        // URL Decoding to detect encoded attacks (decode up to 2 levels)
        String decoded = userInput;
        try {
            decoded = URLDecoder.decode(userInput, DEFAULT_ENCODING);
            // Decode a second time to catch double-encoded attacks
            String doubleDecoded = URLDecoder.decode(decoded, DEFAULT_ENCODING);
            decoded = doubleDecoded;
        } catch (UnsupportedEncodingException e) {
            logger.error("SECURITY: Invalid encoding in filename: {}", userInput);
            throw new SecurityException("Invalid character encoding in file name");
        } catch (IllegalArgumentException e) {
            logger.error("SECURITY: Malformed URL encoding in filename: {}", userInput);
            throw new SecurityException("Malformed encoding in file name");
        }

        // Check length after decoding
        if (decoded.length() > MAX_FILENAME_LENGTH) {
            logger.error("SECURITY: Filename exceeds maximum length. Length: {}, Max: {}",
                    decoded.length(), MAX_FILENAME_LENGTH);
            throw new SecurityException("File name exceeds maximum length of " + MAX_FILENAME_LENGTH);
        }

        // Check for path traversal patterns AFTER URL decoding
        if (containsPathTraversal(decoded)) {
            logger.error("SECURITY ALERT: Path traversal attempt detected (post-decode). Input: '{}'", original);
            throw new SecurityException("Path traversal attempt detected");
        }

        // Check if starts with path separator
        if (decoded.startsWith(UNIX_PATH_SEPARATOR) || decoded.startsWith(WINDOWS_PATH_SEPARATOR)) {
            logger.error("SECURITY: Filename starts with path separator: {}", decoded);
            throw new SecurityException("File name cannot start with path separator");
        }

        // Check for null bytes
        if (decoded.contains(NULL_BYTE_CHARACTER)) {
            logger.error("SECURITY ALERT: Null byte detected. Input: '{}'", decoded);
            throw new SecurityException("Invalid file name: null byte detected");
        }

        // Whitelist validation using compiled pattern (performance optimization)
        if (!ALLOWED_FILENAME_REGEX.matcher(decoded).matches()) {
            logger.error("SECURITY: Invalid characters detected. Input: '{}'", decoded);
            throw new SecurityException("Invalid characters in file name");
        }

        // Use FilenameUtils from Apache Commons IO for additional validation
        String normalized = FilenameUtils.normalize(decoded);
        if (normalized == null) {
            logger.error("SECURITY ALERT: Path normalization failed. Input: '{}'", decoded);
            throw new SecurityException("Path traversal attempt detected");
        }

        // Extract just the filename (removes any path components)
        String filename = FilenameUtils.getName(normalized);
        if (filename.isEmpty()) {
            logger.error("SECURITY: Filename empty after normalization. Input: '{}'", decoded);
            throw new SecurityException("Invalid file name");
        }

        if (!filename.equals(original)) {
            logger.info("SECURITY: Filename sanitized. Original: '{}', Sanitized: '{}'",
                    original, filename);
        }

        logger.debug("Filename validated: '{}'", filename);
        return filename;
    }


    private static boolean containsPathTraversal(String input) {
        if (input == null || input.isEmpty()) {
            return false;
        }
        return PATH_TRAVERSAL_PATTERN.matcher(input).find();
    }


    public static File validateFilePath(String baseDirectory, String fileName)
            throws SecurityException, IOException {

        if (baseDirectory == null || baseDirectory.trim().isEmpty()) {
            logger.error("SECURITY: Base directory null or empty");
            throw new SecurityException("Base directory cannot be null or empty");
        }

        if (fileName == null || fileName.trim().isEmpty()) {
            logger.error("SECURITY: Filename null or empty");
            throw new SecurityException("File name cannot be null or empty");
        }

        String sanitizedFileName = sanitizeFileName(fileName);

        File baseDir = new File(baseDirectory);

        if (!baseDir.exists()) {
            logger.error("SECURITY: Base directory does not exist: {}", baseDirectory);
            throw new SecurityException("Base directory does not exist");
        }

        if (!baseDir.isDirectory()) {
            logger.error("SECURITY: Base path not a directory: {}", baseDirectory);
            throw new SecurityException("Base path is not a directory");
        }

        File requestedFile = new File(baseDir, sanitizedFileName);

        // Use FilenameUtils.normalize for additional safety
        String normalizedBase = FilenameUtils.normalize(baseDir.getAbsolutePath());
        String normalizedRequested = FilenameUtils.normalize(requestedFile.getAbsolutePath());

        if (normalizedBase == null || normalizedRequested == null) {
            logger.error("SECURITY ALERT: Path normalization failed");
            throw new SecurityException("Invalid path detected");
        }

        // Get canonical paths to resolve symlinks and relative paths
        String canonicalBase = baseDir.getCanonicalPath();
        String canonicalRequested = requestedFile.getCanonicalPath();

        // Verify the requested file is within the base directory
        boolean isWithinBase = canonicalRequested.startsWith(canonicalBase + File.separator) ||
                canonicalRequested.equals(canonicalBase);

        if (!isWithinBase) {
            logger.error("SECURITY ALERT: Path traversal detected. Requested: '{}', Base: '{}', Original: '{}'",
                    canonicalRequested, canonicalBase, fileName);
            throw new SecurityException("Access denied: file is outside allowed directory");
        }

        // Double-check with normalized paths
        if (!normalizedRequested.startsWith(normalizedBase + File.separator) &&
                !normalizedRequested.equals(normalizedBase)) {
            logger.error("SECURITY ALERT: Path traversal in normalized paths. Requested: '{}', Base: '{}'",
                    normalizedRequested, normalizedBase);
            throw new SecurityException("Access denied: invalid path structure");
        }

        logger.debug("File path validated: '{}'", canonicalRequested);
        return requestedFile;
    }



    public static void validateFileAccess(File file) throws SecurityException {
        if (file == null) {
            logger.error("SECURITY: File object is null");
            throw new SecurityException("File object is null");
        }

        String filePath = file.getAbsolutePath();

        if (!file.exists()) {
            logger.error("SECURITY: File does not exist: {}", filePath);
            throw new SecurityException("File not found");
        }

        if (!file.isFile()) {
            logger.error("SECURITY: Path is not a file: {}", filePath);
            throw new SecurityException("Path is not a regular file");
        }

        if (!file.canRead()) {
            logger.error("SECURITY: File not readable: {}", filePath);
            throw new SecurityException("File is not readable");
        }

        long fileSize = file.length();
        if (fileSize > MAX_FILE_SIZE_BYTES) {
            logger.error("SECURITY: File exceeds size limit. Size: {} bytes, Max: {} bytes",
                    fileSize, MAX_FILE_SIZE_BYTES);
            throw new SecurityException("File exceeds maximum size limit");
        }

        if (file.isHidden()) {
            logger.warn("SECURITY WARNING: Accessing hidden file: {}", filePath);
        }

        try {
            Path path = file.toPath();
            if (Files.isSymbolicLink(path)) {
                logger.warn("SECURITY WARNING: File is symbolic link: {}", filePath);
            }
        } catch (Exception e) {
            logger.debug("Could not check symbolic link status: {}", filePath);
        }

        logger.debug("File access validated: '{}'", filePath);
    }


    public static File validateAndAccessFile(String baseDirectory, String fileName)
            throws SecurityException, IOException {

        File file = validateFilePath(baseDirectory, fileName);
        validateFileAccess(file);
        return file;
    }


    public static String sanitizeFileNameForHeader(String fileName) {
        if (fileName == null || fileName.trim().isEmpty()) {
            return DEFAULT_DOWNLOAD_FILENAME;
        }

        fileName = fileName.trim();

        // Truncate if too long BEFORE validation to avoid rejection
        if (fileName.length() > MAX_FILENAME_LENGTH) {
            String extension = FilenameUtils.getExtension(fileName);
            String baseName = FilenameUtils.getBaseName(fileName);

            if (!extension.isEmpty()) {
                int maxBaseLength = MAX_FILENAME_LENGTH - extension.length() - 1;
                if (maxBaseLength > 0) {
                    fileName = baseName.substring(0, Math.min(baseName.length(), maxBaseLength))
                            + "." + extension;
                } else {
                    fileName = fileName.substring(0, MAX_FILENAME_LENGTH);
                }
            } else {
                fileName = fileName.substring(0, MAX_FILENAME_LENGTH);
            }
        }

        // First, replace special characters before validation
        String cleaned = fileName.replaceAll("[^a-zA-Z0-9._\\-\\s]", REPLACEMENT_CHARACTER);

        try {
            // Now try to sanitize (will check for path traversal patterns)
            String sanitized = sanitizeFileName(cleaned);

            // Use OWASP Encoder for HTML safety (prevents XSS in download dialogs)
            sanitized = Encode.forHtml(sanitized);

            // Replace remaining non-safe characters (like spaces) for headers
            sanitized = sanitized.replaceAll("[^a-zA-Z0-9._\\-]", REPLACEMENT_CHARACTER);

            // Handle hidden files (files starting with .)
            if (sanitized.startsWith(".")) {
                sanitized = HIDDEN_FILE_PREFIX + sanitized;
            }

            // Truncate again if needed for header safety (200 chars max)
            if (sanitized.length() > MAX_HEADER_LENGTH) {
                String extension = FilenameUtils.getExtension(sanitized);
                String baseName = FilenameUtils.getBaseName(sanitized);

                if (!extension.isEmpty()) {
                    int maxBaseLength = MAX_HEADER_LENGTH - extension.length() - 1;
                    if (maxBaseLength > 0) {
                        sanitized = baseName.substring(0, Math.min(baseName.length(), maxBaseLength))
                                + "." + extension;
                    } else {
                        sanitized = sanitized.substring(0, MAX_HEADER_LENGTH);
                    }
                } else {
                    sanitized = sanitized.substring(0, MAX_HEADER_LENGTH);
                }
            }

            logger.debug("Sanitized for header: '{}' -> '{}'", fileName, sanitized);
            return sanitized;

        } catch (SecurityException e) {
            logger.warn("Could not sanitize for header (path traversal detected), using default. File: '{}'", fileName);
            return DEFAULT_DOWNLOAD_FILENAME;
        }
    }


    public static long getMaxFileSizeBytes() {
        return MAX_FILE_SIZE_BYTES;
    }


    public static int getMaxFilenameLength() {
        return MAX_FILENAME_LENGTH;
    }
}

