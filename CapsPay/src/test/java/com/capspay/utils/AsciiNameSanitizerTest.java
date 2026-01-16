package com.capspay.utils;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

import static org.junit.jupiter.api.Assertions.*;

@DisplayName("AsciiNameSanitizer Tests")
class AsciiNameSanitizerTest {


    @Test
    @DisplayName("Should sanitize common Latin American names with diacritics")
    void testLatinAmericanNames() {
        // Spanish names
        assertEquals("Jose", AsciiNameSanitizer.sanitizeName("José"));
        assertEquals("Maria", AsciiNameSanitizer.sanitizeName("María"));
        assertEquals("Raul", AsciiNameSanitizer.sanitizeName("Raúl"));
        assertEquals("Jesus", AsciiNameSanitizer.sanitizeName("Jesús"));
        assertEquals("Angel", AsciiNameSanitizer.sanitizeName("Ángel"));

        // Double names (common in Latin America)
        assertEquals("Maria Jose", AsciiNameSanitizer.sanitizeName("María José"));
        assertEquals("Juan Carlos", AsciiNameSanitizer.sanitizeName("Juan Carlos"));
        assertEquals("Ana Sofia", AsciiNameSanitizer.sanitizeName("Ana Sofía"));

        // Names with tilde ñ
        assertEquals("Nino", AsciiNameSanitizer.sanitizeName("Niño"));
        assertEquals("Munoz", AsciiNameSanitizer.sanitizeName("Muñoz"));
        assertEquals("Pena", AsciiNameSanitizer.sanitizeName("Peña"));
    }

    @Test
    @DisplayName("Should sanitize Portuguese/Brazilian names")
    void testPortugueseNames() {
        assertEquals("Joao", AsciiNameSanitizer.sanitizeName("João"));
        assertEquals("Sao Paulo", AsciiNameSanitizer.sanitizeName("São Paulo"));
        assertEquals("Conceicao", AsciiNameSanitizer.sanitizeName("Conceição"));
    }

    @Test
    @DisplayName("Should sanitize French names")
    void testFrenchNames() {
        assertEquals("Francois", AsciiNameSanitizer.sanitizeName("François"));
        assertEquals("Rene", AsciiNameSanitizer.sanitizeName("René"));
        assertEquals("Chloe", AsciiNameSanitizer.sanitizeName("Chloé"));
        assertEquals("Helene", AsciiNameSanitizer.sanitizeName("Hélène"));
    }

    @Test
    @DisplayName("Should sanitize German names")
    void testGermanNames() {
        assertEquals("Muller", AsciiNameSanitizer.sanitizeName("Müller"));
        assertEquals("Grossmann", AsciiNameSanitizer.sanitizeName("Großmann"));
        assertEquals("Schroder", AsciiNameSanitizer.sanitizeName("Schröder"));
    }

    @Test
    @DisplayName("Should sanitize Nordic/Slavic names")
    void testNordicAndSlavicNames() {
        assertEquals("Lukasz", AsciiNameSanitizer.sanitizeName("Łukasz"));
        assertEquals("Olga", AsciiNameSanitizer.sanitizeName("Øłga"));
        assertEquals("Bjork", AsciiNameSanitizer.sanitizeName("Björk"));
        assertEquals("Soren", AsciiNameSanitizer.sanitizeName("Søren"));
    }


    @Test
    @DisplayName("Should preserve apostrophes in names")
    void testApostrophes() {
        assertEquals("O'Connor", AsciiNameSanitizer.sanitizeName("O'Connor"));
        assertEquals("O'Brien", AsciiNameSanitizer.sanitizeName("O'Brien"));
        assertEquals("D'Angelo", AsciiNameSanitizer.sanitizeName("D'Angelo"));
        assertEquals("O'Reilly", AsciiNameSanitizer.sanitizeName("O'Reilly"));
    }

    @Test
    @DisplayName("Should convert Unicode apostrophes to ASCII")
    void testUnicodeApostrophes() {
        // Unicode right single quotation mark (U+2019)
        assertEquals("O'Brien", AsciiNameSanitizer.sanitizeName("O'Brien"));
        // Unicode left single quotation mark (U+2018)
        assertEquals("O'Connor", AsciiNameSanitizer.sanitizeName("O'Connor"));
    }


    @Test
    @DisplayName("Should preserve hyphens in names")
    void testHyphens() {
        assertEquals("Smith-Jones", AsciiNameSanitizer.sanitizeName("Smith-Jones"));
        assertEquals("Garcia-Lopez", AsciiNameSanitizer.sanitizeName("García-López"));
        assertEquals("Jean-Pierre", AsciiNameSanitizer.sanitizeName("Jean-Pierre"));
    }

    @Test
    @DisplayName("Should convert Unicode dashes to ASCII hyphens")
    void testUnicodeDashes() {
        // Em dash (U+2014)
        assertEquals("Smith-Jones", AsciiNameSanitizer.sanitizeName("Smith—Jones"));
        // En dash (U+2013)
        assertEquals("Garcia-Lopez", AsciiNameSanitizer.sanitizeName("García–López"));
    }


    @Test
    @DisplayName("Should be idempotent - repeated sanitization produces same result")
    void testIdempotency() {
        String[] names = {
            "José María",
            "O'Brien",
            "François",
            "Müller",
            "Smith-Jones"
        };

        for (String name : names) {
            String sanitized1 = AsciiNameSanitizer.sanitizeName(name);
            String sanitized2 = AsciiNameSanitizer.sanitizeName(sanitized1);
            String sanitized3 = AsciiNameSanitizer.sanitizeName(sanitized2);

            assertEquals(sanitized1, sanitized2,
                "Second sanitization should match first for: " + name);
            assertEquals(sanitized2, sanitized3,
                "Third sanitization should match second for: " + name);
        }
    }

    @Test
    @DisplayName("Should not modify already ASCII-only names")
    void testPureAsciiNames() {
        String[] names = {
            "John Smith",
            "Mary Johnson",
            "Robert Williams",
            "Jennifer Brown",
            "Michael Davis"
        };

        for (String name : names) {
            assertEquals(name, AsciiNameSanitizer.sanitizeName(name),
                "ASCII-only name should not be modified: " + name);
        }
    }


    @Test
    @DisplayName("Should reject names with angle brackets (HTML tags)")
    void testRejectAngleBrackets() {
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("<script>alert('xss')</script>"));
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("John<img src=x>"));
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("<div>Smith</div>"));
    }

    @Test
    @DisplayName("Should reject names with curly braces")
    void testRejectCurlyBraces() {
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("Smith{test}"));
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("{John}"));
    }

    @Test
    @DisplayName("Should reject names with backslashes")
    void testRejectBackslashes() {
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("Smith\\Jones"));
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("\\' OR '1'='1"));
    }

    @ParameterizedTest
    @ValueSource(strings = {
        "script",
        "onclick",
        "onerror",
        "onload",
        "javascript",
        "eval",
        "expression",
        "vbscript",
        "SCRIPT",
        "onClick",
        "JavaScript"
    })
    @DisplayName("Should reject names containing script-related keywords")
    void testRejectScriptKeywords(String keyword) {
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("John" + keyword),
            "Should reject name containing: " + keyword);
    }


    @Test
    @DisplayName("Should extract and uppercase middle initials")
    void testMiddleInitials() {
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("J"));
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("j"));
        assertEquals("M", AsciiNameSanitizer.sanitizeMiddleInitial("M."));
        assertEquals("A", AsciiNameSanitizer.sanitizeMiddleInitial("A."));
    }

    @Test
    @DisplayName("Should extract first letter from full middle names")
    void testMiddleNameToInitial() {
        assertEquals("M", AsciiNameSanitizer.sanitizeMiddleInitial("Marie"));
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("José"));
        assertEquals("A", AsciiNameSanitizer.sanitizeMiddleInitial("Alexander"));
    }

    @Test
    @DisplayName("Should sanitize Unicode in middle initials")
    void testMiddleInitialUnicode() {
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("José"));
        assertEquals("M", AsciiNameSanitizer.sanitizeMiddleInitial("María"));
    }

    @Test
    @DisplayName("Should handle middle initial with punctuation")
    void testMiddleInitialPunctuation() {
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("J."));
        assertEquals("M", AsciiNameSanitizer.sanitizeMiddleInitial("M-"));
        assertEquals("A", AsciiNameSanitizer.sanitizeMiddleInitial("A'"));
    }

    @Test
    @DisplayName("Should return empty string for invalid middle initials (numbers are valid now)")
    void testInvalidMiddleInitials() {
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial(""));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial("   "));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial("..."));
        assertEquals("1", AsciiNameSanitizer.sanitizeMiddleInitial("123"));  // Numbers are NOW ALLOWED - takes first char
    }


    @Test
    @DisplayName("Should handle null input")
    void testNullInput() {
        assertNull(AsciiNameSanitizer.sanitizeName(null));
        assertNull(AsciiNameSanitizer.sanitizeMiddleInitial(null));
    }

    @Test
    @DisplayName("Should handle empty strings")
    void testEmptyString() {
        assertEquals("", AsciiNameSanitizer.sanitizeName(""));
        assertEquals("", AsciiNameSanitizer.sanitizeName("   "));
        assertEquals("", AsciiNameSanitizer.sanitizeMiddleInitial(""));
    }

    @Test
    @DisplayName("Should normalize multiple spaces to single space")
    void testWhitespaceNormalization() {
        assertEquals("John Smith", AsciiNameSanitizer.sanitizeName("John    Smith"));
        assertEquals("Maria Jose", AsciiNameSanitizer.sanitizeName("Maria   Jose"));
        assertEquals("Jean Pierre", AsciiNameSanitizer.sanitizeName("Jean  Pierre"));
    }

    @Test
    @DisplayName("Should trim leading and trailing whitespace")
    void testTrimming() {
        assertEquals("John", AsciiNameSanitizer.sanitizeName("  John  "));
        assertEquals("Maria", AsciiNameSanitizer.sanitizeName("\tMaría\n"));
        assertEquals("Smith", AsciiNameSanitizer.sanitizeName(" Smith "));
    }

    @Test
    @DisplayName("Should ALLOW numbers in names (NEW REQUIREMENT)")
    void testNumberRemoval() {
        // NEW REQUIREMENT: Numbers are now ALLOWED in names
        assertEquals("John123Smith", AsciiNameSanitizer.sanitizeName("John123Smith"));
        assertEquals("Maria456", AsciiNameSanitizer.sanitizeName("Maria456"));
        assertEquals("99Smith", AsciiNameSanitizer.sanitizeName("99Smith"));

        // With spaces in original input
        assertEquals("John 123 Smith", AsciiNameSanitizer.sanitizeName("John 123 Smith"));
        assertEquals("Maria456 Lopez", AsciiNameSanitizer.sanitizeName("Maria456 Lopez"));
    }

    @Test
    @DisplayName("Should remove special characters except hyphens and apostrophes")
    void testSpecialCharacterRemoval() {
        // Note: Spaces are preserved only if they exist in the original input
        assertEquals("JohnSmith", AsciiNameSanitizer.sanitizeName("John@Smith"));
        assertEquals("Maria", AsciiNameSanitizer.sanitizeName("María#"));
        assertEquals("SmithJones", AsciiNameSanitizer.sanitizeName("Smith&Jones"));
        assertEquals("Garcia", AsciiNameSanitizer.sanitizeName("García$"));

        // With spaces in original input
        assertEquals("John Smith", AsciiNameSanitizer.sanitizeName("John @ Smith"));
        assertEquals("Smith Jones", AsciiNameSanitizer.sanitizeName("Smith & Jones"));
    }

    @Test
    @DisplayName("Should handle names with only invalid characters (numbers are valid now)")
    void testOnlyInvalidCharacters() {
        assertEquals("", AsciiNameSanitizer.sanitizeName("@#$%"));
        assertEquals("12345", AsciiNameSanitizer.sanitizeName("12345"));  // Numbers are NOW ALLOWED
        assertEquals("", AsciiNameSanitizer.sanitizeName("!!!"));
    }


    @Test
    @DisplayName("Should detect non-ASCII characters")
    void testContainsNonAscii() {
        assertTrue(AsciiNameSanitizer.containsNonAscii("José"));
        assertTrue(AsciiNameSanitizer.containsNonAscii("María"));
        assertTrue(AsciiNameSanitizer.containsNonAscii("Müller"));
        assertTrue(AsciiNameSanitizer.containsNonAscii("Łukasz"));

        assertFalse(AsciiNameSanitizer.containsNonAscii("John"));
        assertFalse(AsciiNameSanitizer.containsNonAscii("Smith"));
        assertFalse(AsciiNameSanitizer.containsNonAscii("O'Brien"));
    }

    @Test
    @DisplayName("Should not flag ASCII-only content as Unicode")
    void testNoFalsePositivesForAscii() {
        assertFalse(AsciiNameSanitizer.containsNonAscii(null));
        assertFalse(AsciiNameSanitizer.containsNonAscii(""));
        assertFalse(AsciiNameSanitizer.containsNonAscii("ABC123"));
        assertFalse(AsciiNameSanitizer.containsNonAscii("Test-Name"));
    }


    @Test
    @DisplayName("Should handle complex real-world names")
    void testComplexRealWorldNames() {
        // Hyphenated name with accents
        assertEquals("Garcia-Lopez",
            AsciiNameSanitizer.sanitizeName("García-López"));

        // Name with apostrophe and accent
        assertEquals("D'Angelo",
            AsciiNameSanitizer.sanitizeName("D'Ángelo"));

        // Triple-barrel name
        assertEquals("Smith-Jones-Williams",
            AsciiNameSanitizer.sanitizeName("Smith-Jones-Williams"));

        // Name with multiple accents
        assertEquals("Gonzalez Rodriguez",
            AsciiNameSanitizer.sanitizeName("González Rodríguez"));
    }

    @Test
    @DisplayName("Should handle names with mixed Unicode and ASCII")
    void testMixedUnicodeAscii() {
        assertEquals("Maria Smith",
            AsciiNameSanitizer.sanitizeName("María Smith"));
        assertEquals("John Gonzalez",
            AsciiNameSanitizer.sanitizeName("John González"));
    }

    @Test
    @DisplayName("Should handle suffixes properly (Jr, Sr, etc)")
    void testSuffixes() {
        // Note: No periods or commas allowed per spec
        assertEquals("Smith Jr", AsciiNameSanitizer.sanitizeName("Smith Jr"));
        assertEquals("Jones Sr", AsciiNameSanitizer.sanitizeName("Jones Sr"));
        assertEquals("Williams III", AsciiNameSanitizer.sanitizeName("Williams III"));
    }


    @Test
    @DisplayName("Should handle very long names")
    void testVeryLongNames() {
        StringBuilder longName = new StringBuilder();
        for (int i = 0; i < 50; i++) {
            longName.append("María");
        }
        String sanitized = AsciiNameSanitizer.sanitizeName(longName.toString());

        assertNotNull(sanitized);
        assertFalse(AsciiNameSanitizer.containsNonAscii(sanitized));
        assertTrue(sanitized.contains("Maria"));
    }

    @Test
    @DisplayName("Should handle names with every type of diacritic")
    void testAllDiacritics() {
        // Acute accents
        assertEquals("aeiouAEIOU",
            AsciiNameSanitizer.sanitizeName("áéíóúÁÉÍÓÚ"));

        // Grave accents
        assertEquals("aeiouAEIOU",
            AsciiNameSanitizer.sanitizeName("àèìòùÀÈÌÒÙ"));

        // Circumflex
        assertEquals("aeiouAEIOU",
            AsciiNameSanitizer.sanitizeName("âêîôûÂÊÎÔÛ"));

        // Tilde
        assertEquals("anAN",
            AsciiNameSanitizer.sanitizeName("ãñÃÑ"));

        // Umlaut
        assertEquals("aeiouAEIOU",
            AsciiNameSanitizer.sanitizeName("äëïöüÄËÏÖÜ"));
    }

    @Test
    @DisplayName("CRITICAL: Chinese names should throw clear exception, not become empty strings")
    void testChineseNamesDoNotBecomeEmpty() {
        // Chinese names cannot be transliterated, but should throw clear error
        // NOT silently return empty string (which causes null error messages later)
        try {
            AsciiNameSanitizer.sanitizeName("王小明");
            fail("Should have thrown IllegalArgumentException for untransliteratable Chinese characters");
        } catch (IllegalArgumentException e) {
            // Verify the exception has a clear, descriptive message
            assertNotNull(e.getMessage(), "Exception message should not be null");
            assertFalse(e.getMessage().isEmpty(), "Exception message should not be empty");
            assertTrue(e.getMessage().contains("non-ASCII") || e.getMessage().contains("transliterate"),
                    "Exception should explain that characters cannot be transliterated. Got: " + e.getMessage());
            assertTrue(e.getMessage().contains("王小明"),
                    "Exception should include the original name. Got: " + e.getMessage());
        }
    }

    @Test
    @DisplayName("CRITICAL: Russian names should throw clear exception, not become empty strings")
    void testRussianNamesDoNotBecomeEmpty() {
        try {
            AsciiNameSanitizer.sanitizeName("Владимир");
            fail("Should have thrown IllegalArgumentException for untransliteratable Cyrillic characters");
        } catch (IllegalArgumentException e) {
            assertNotNull(e.getMessage(), "Exception message should not be null");
            assertFalse(e.getMessage().isEmpty(), "Exception message should not be empty");
            assertTrue(e.getMessage().contains("non-ASCII") || e.getMessage().contains("transliterate"),
                    "Exception should explain the problem. Got: " + e.getMessage());
        }
    }

    @Test
    @DisplayName("CRITICAL: Arabic names should throw clear exception, not become empty strings")
    void testArabicNamesDoNotBecomeEmpty() {
        try {
            AsciiNameSanitizer.sanitizeName("محمد");
            fail("Should have thrown IllegalArgumentException for untransliteratable Arabic characters");
        } catch (IllegalArgumentException e) {
            assertNotNull(e.getMessage(), "Exception message should not be null");
            assertFalse(e.getMessage().isEmpty(), "Exception message should not be empty");
            assertTrue(e.getMessage().contains("non-ASCII") || e.getMessage().contains("transliterate"),
                    "Exception should explain the problem. Got: " + e.getMessage());
        }
    }

    @Test
    @DisplayName("CRITICAL: Greek names should throw clear exception, not become empty strings")
    void testGreekNamesDoNotBecomeEmpty() {
        try {
            AsciiNameSanitizer.sanitizeName("Γεώργιος");
            fail("Should have thrown IllegalArgumentException for untransliteratable Greek characters");
        } catch (IllegalArgumentException e) {
            assertNotNull(e.getMessage(), "Exception message should not be null");
            assertFalse(e.getMessage().isEmpty(), "Exception message should not be empty");
            assertTrue(e.getMessage().contains("non-ASCII") || e.getMessage().contains("transliterate"),
                    "Exception should explain the problem. Got: " + e.getMessage());
        }
    }

    @Test
    @DisplayName("CRITICAL: Japanese names should throw clear exception, not become empty strings")
    void testJapaneseNamesDoNotBecomeEmpty() {
        try {
            AsciiNameSanitizer.sanitizeName("田中太郎");
            fail("Should have thrown IllegalArgumentException for untransliteratable Japanese characters");
        } catch (IllegalArgumentException e) {
            assertNotNull(e.getMessage(), "Exception message should not be null");
            assertFalse(e.getMessage().isEmpty(), "Exception message should not be empty");
            assertTrue(e.getMessage().contains("non-ASCII") || e.getMessage().contains("transliterate"),
                    "Exception should explain the problem. Got: " + e.getMessage());
        }
    }

    // ============================================================================
    // PROBLEM 2: Mapeo incompleto - verify common European characters work
    // ============================================================================

    @Test
    @DisplayName("PROBLEM 2: Common European characters should be properly mapped")
    void testCommonEuropeanCharactersAreMapped() {
        // Spanish
        assertEquals("Pena", AsciiNameSanitizer.sanitizeName("Peña"), "ñ should map to n");
        assertEquals("Nino", AsciiNameSanitizer.sanitizeName("Niño"), "ñ should map to n");

        // Portuguese
        assertEquals("Joao", AsciiNameSanitizer.sanitizeName("João"), "ã should map to a");
        assertEquals("Sao", AsciiNameSanitizer.sanitizeName("São"), "ã should map to a");

        // French cedilla
        assertEquals("Francois", AsciiNameSanitizer.sanitizeName("François"), "ç should map to c");

        // German umlauts
        assertEquals("Muller", AsciiNameSanitizer.sanitizeName("Müller"), "ü should map to u");
        assertEquals("Schroder", AsciiNameSanitizer.sanitizeName("Schröder"), "ö should map to o");

        // Polish/Nordic slashed letters
        assertEquals("Lukasz", AsciiNameSanitizer.sanitizeName("Łukasz"), "Ł should map to L");
        assertEquals("Olaf", AsciiNameSanitizer.sanitizeName("Øłaf"), "Ø should map to O");
    }

    // ============================================================================
    // PROBLEM 3: Orden de operaciones - verify special letters are mapped first
    // ============================================================================

    @Test
    @DisplayName("PROBLEM 3: German ß should be mapped to ss before normalization")
    void testGermanEszettMappedProperly() {
        assertEquals("Grossmann", AsciiNameSanitizer.sanitizeName("Großmann"));
        assertEquals("ss", AsciiNameSanitizer.sanitizeName("ß"));
    }

    @Test
    @DisplayName("PROBLEM 3: Nordic ligatures should be mapped properly")
    void testNordicLigaturesMappedProperly() {
        assertEquals("AE", AsciiNameSanitizer.sanitizeName("Æ"));
        assertEquals("ae", AsciiNameSanitizer.sanitizeName("æ"));
        assertEquals("OE", AsciiNameSanitizer.sanitizeName("Œ"));
        assertEquals("oe", AsciiNameSanitizer.sanitizeName("œ"));
    }

    // ============================================================================
    // PROBLEM 4: Regex demasiado restrictivo - verify valid name components
    // ============================================================================

    @Test
    @DisplayName("PROBLEM 4: Suffixes with periods should be handled correctly (periods NOW ALLOWED)")
    void testSuffixesAreHandled() {
        // NEW REQUIREMENT: Periods are now ALLOWED and preserved
        String result = AsciiNameSanitizer.sanitizeName("John Smith Jr.");
        assertTrue(result.contains("Jr"), "Suffix 'Jr' should be preserved");
        assertTrue(result.contains("."), "Period should be PRESERVED (NEW REQUIREMENT)");
        assertEquals("John Smith Jr.", result);

        result = AsciiNameSanitizer.sanitizeName("Robert Williams III");
        assertTrue(result.contains("III"), "Suffix 'III' should be preserved");
        assertEquals("Robert Williams III", result);
    }

    @Test
    @DisplayName("PROBLEM 4: Roman numerals in names should be preserved")
    void testRomanNumeralsPreserved() {
        String result = AsciiNameSanitizer.sanitizeName("King Louis XIV");
        assertTrue(result.contains("Louis"), "Name should be preserved");
        // Note: XIV contains I, V, X which are letters, so they should be preserved
    }



    @Test
    @DisplayName("PROBLEM 5: XSS validation should be separate from Unicode conversion")
    void testXSSValidationDoesNotInterfereWithUnicode() {
        // Valid Unicode name should pass
        assertDoesNotThrow(() -> AsciiNameSanitizer.sanitizeName("José María"));

        // XSS attack should fail (not related to Unicode)
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("<script>alert('xss')</script>"),
            "XSS should be caught by malicious pattern detection, not Unicode handling");
    }


    @Test
    @DisplayName("PROBLEM 6: sanitizeMiddleInitial should not double-validate")
    void testMiddleInitialDoesNotDoubleValidate() {
        // This is more of a code review check, but we verify it works correctly
        assertDoesNotThrow(() -> AsciiNameSanitizer.sanitizeMiddleInitial("José"));
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("José"));

        // Malicious input should still be caught once
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeMiddleInitial("<script>"));
    }

    @Test
    @DisplayName("PROBLEM 7: Compound names with hyphens should be preserved")
    void testCompoundNamesWithHyphens() {
        assertEquals("Garcia-Lopez", AsciiNameSanitizer.sanitizeName("García-López"));
        assertEquals("Smith-Jones-Williams", AsciiNameSanitizer.sanitizeName("Smith-Jones-Williams"));
        assertEquals("Jean-Pierre", AsciiNameSanitizer.sanitizeName("Jean-Pierre"));
    }

    @Test
    @DisplayName("PROBLEM 7: Names with apostrophes should be preserved")
    void testNamesWithApostrophes() {
        assertEquals("O'Connor", AsciiNameSanitizer.sanitizeName("O'Connor"));
        assertEquals("D'Angelo", AsciiNameSanitizer.sanitizeName("D'Angelo"));
        assertEquals("O'Brien", AsciiNameSanitizer.sanitizeName("O'Brien"));
    }

    @Test
    @DisplayName("PROBLEM 7: Different types of apostrophes should be normalized")
    void testDifferentApostropheTypes() {
        // Unicode right single quotation mark (U+2019)
        assertEquals("O'Brien", AsciiNameSanitizer.sanitizeName("O'Brien"));
        // Unicode left single quotation mark (U+2018)
        assertEquals("O'Connor", AsciiNameSanitizer.sanitizeName("O'Connor"));
        // Regular ASCII apostrophe
        assertEquals("O'Reilly", AsciiNameSanitizer.sanitizeName("O'Reilly"));

        // All should produce the same result
        String regular = AsciiNameSanitizer.sanitizeName("O'Brien");
        String rightQuote = AsciiNameSanitizer.sanitizeName("O'Brien");
        String leftQuote = AsciiNameSanitizer.sanitizeName("O'Brien");

        assertEquals(regular, rightQuote, "Different apostrophe types should normalize to same result");
        assertEquals(regular, leftQuote, "Different apostrophe types should normalize to same result");
    }


    @Test
    @DisplayName("CRITICAL: Malicious input should throw exception with clear message, not null")
    void testMaliciousInputHasClearErrorMessage() {
        try {
            AsciiNameSanitizer.sanitizeName("<script>");
            fail("Should have thrown IllegalArgumentException");
        } catch (IllegalArgumentException e) {
            assertNotNull(e.getMessage(), "Exception message should not be null");
            assertFalse(e.getMessage().isEmpty(), "Exception message should not be empty");
            assertTrue(e.getMessage().contains("prohibited") || e.getMessage().contains("Invalid"),
                "Exception message should be descriptive");
        }
    }

    @Test
    @DisplayName("CRITICAL: Script keywords should throw exception with clear message")
    void testScriptKeywordsHaveClearErrorMessage() {
        try {
            AsciiNameSanitizer.sanitizeName("javascript:alert(1)");
            fail("Should have thrown IllegalArgumentException");
        } catch (IllegalArgumentException e) {
            assertNotNull(e.getMessage(), "Exception message should not be null");
            assertFalse(e.getMessage().isEmpty(), "Exception message should not be empty");
        }
    }

    // ============================================================================
    // NEW TESTS: Numbers and Periods Support (per manager requirements)
    // ============================================================================

    @Test
    @DisplayName("Should allow numbers in names (0-9)")
    void testNamesWithNumbers() {
        // Names with numbers should be preserved
        assertEquals("John Smith 3rd", AsciiNameSanitizer.sanitizeName("John Smith 3rd"));
        assertEquals("Henry VIII", AsciiNameSanitizer.sanitizeName("Henry VIII"));
        assertEquals("Louis XIV", AsciiNameSanitizer.sanitizeName("Louis XIV"));
        assertEquals("John 2nd", AsciiNameSanitizer.sanitizeName("John 2nd"));

        // Roman numerals
        assertEquals("George III", AsciiNameSanitizer.sanitizeName("George III"));
        assertEquals("Elizabeth II", AsciiNameSanitizer.sanitizeName("Elizabeth II"));

        // Mixed alphanumeric
        assertEquals("Agent 007", AsciiNameSanitizer.sanitizeName("Agent 007"));
        assertEquals("Employee123", AsciiNameSanitizer.sanitizeName("Employee123"));
    }

    @Test
    @DisplayName("Should allow periods (.) in names")
    void testNamesWithPeriods() {
        // Abbreviations with periods
        assertEquals("Jr.", AsciiNameSanitizer.sanitizeName("Jr."));
        assertEquals("Sr.", AsciiNameSanitizer.sanitizeName("Sr."));
        assertEquals("Dr.", AsciiNameSanitizer.sanitizeName("Dr."));
        assertEquals("Mr.", AsciiNameSanitizer.sanitizeName("Mr."));
        assertEquals("Mrs.", AsciiNameSanitizer.sanitizeName("Mrs."));
        assertEquals("Ms.", AsciiNameSanitizer.sanitizeName("Ms."));

        // Full names with periods
        assertEquals("John Smith Jr.", AsciiNameSanitizer.sanitizeName("John Smith Jr."));
        assertEquals("Dr. James Wilson", AsciiNameSanitizer.sanitizeName("Dr. James Wilson"));
        assertEquals("Mary Johnson Sr.", AsciiNameSanitizer.sanitizeName("Mary Johnson Sr."));

        // Initials with periods
        assertEquals("J.K. Rowling", AsciiNameSanitizer.sanitizeName("J.K. Rowling"));
        assertEquals("T.S. Eliot", AsciiNameSanitizer.sanitizeName("T.S. Eliot"));
        assertEquals("C.S. Lewis", AsciiNameSanitizer.sanitizeName("C.S. Lewis"));
    }

    @Test
    @DisplayName("Should allow combined numbers and periods in names")
    void testNamesWithNumbersAndPeriods() {
        assertEquals("Henry VIII Jr.", AsciiNameSanitizer.sanitizeName("Henry VIII Jr."));
        assertEquals("Louis XIV Sr.", AsciiNameSanitizer.sanitizeName("Louis XIV Sr."));
        assertEquals("John Smith 3rd.", AsciiNameSanitizer.sanitizeName("John Smith 3rd."));
        assertEquals("Agent 007 Jr.", AsciiNameSanitizer.sanitizeName("Agent 007 Jr."));
    }

    @Test
    @DisplayName("Should sanitize Unicode names with numbers and periods to ASCII")
    void testUnicodeNamesWithNumbersAndPeriods() {
        // Unicode diacritics with numbers - should convert to ASCII
        assertEquals("Jose 3rd", AsciiNameSanitizer.sanitizeName("José 3rd"));
        assertEquals("Maria 2nd Jr.", AsciiNameSanitizer.sanitizeName("María 2nd Jr."));
        assertEquals("Francois VIII", AsciiNameSanitizer.sanitizeName("François VIII"));
        assertEquals("Dr. Rene", AsciiNameSanitizer.sanitizeName("Dr. René"));

        // Complex cases
        assertEquals("Juan Carlos III Jr.", AsciiNameSanitizer.sanitizeName("Juan Carlos III Jr."));
        assertEquals("Dr. Angel 1st", AsciiNameSanitizer.sanitizeName("Dr. Ángel 1st"));
    }

    @Test
    @DisplayName("Should preserve all allowed ASCII characters: letters, numbers, spaces, hyphens, apostrophes, periods")
    void testAllAllowedCharacters() {
        String input = "John O'Brien-Smith Jr. 3rd";
        String result = AsciiNameSanitizer.sanitizeName(input);

        // Should contain all these characters
        assertTrue(result.contains("J"));      // Letter
        assertTrue(result.contains("3"));      // Number
        assertTrue(result.contains(" "));      // Space
        assertTrue(result.contains("-"));      // Hyphen
        assertTrue(result.contains("'"));      // Apostrophe
        assertTrue(result.contains("."));      // Period

        assertEquals(input, result);
    }

    @Test
    @DisplayName("Middle initial should accept numbers")
    void testMiddleInitialWithNumbers() {
        // Numbers should be accepted as middle initials
        assertEquals("3", AsciiNameSanitizer.sanitizeMiddleInitial("3rd"));
        assertEquals("2", AsciiNameSanitizer.sanitizeMiddleInitial("2nd"));
        assertEquals("1", AsciiNameSanitizer.sanitizeMiddleInitial("1st"));
        assertEquals("8", AsciiNameSanitizer.sanitizeMiddleInitial("8"));

        // But periods are removed, only first character returned
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("Jr."));
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("J."));

        // Letters still work
        assertEquals("A", AsciiNameSanitizer.sanitizeMiddleInitial("Angel"));
        assertEquals("J", AsciiNameSanitizer.sanitizeMiddleInitial("jose"));
    }

    @Test
    @DisplayName("Should reject special characters but allow numbers and periods")
    void testRejectSpecialCharactersButAllowNumbersAndPeriods() {
        // Should reject: @ # $ % ^ & * ( ) + = [ ] { } ; : " < > / \ | ` ~
        assertEquals("John123", AsciiNameSanitizer.sanitizeName("John@123"));
        assertEquals("Smith999", AsciiNameSanitizer.sanitizeName("Smith#999"));
        assertEquals("Agent007", AsciiNameSanitizer.sanitizeName("Agent$007"));
        assertEquals("Test123", AsciiNameSanitizer.sanitizeName("Test%123"));

        // But should ALLOW: numbers, periods, hyphens, apostrophes
        assertEquals("O'Brien-123 Jr.", AsciiNameSanitizer.sanitizeName("O'Brien-123 Jr."));
        assertEquals("John-Paul 3rd.", AsciiNameSanitizer.sanitizeName("John-Paul 3rd."));
    }

    @Test
    @DisplayName("Edge case: Only numbers should be allowed")
    void testOnlyNumbers() {
        assertEquals("123", AsciiNameSanitizer.sanitizeName("123"));
        assertEquals("007", AsciiNameSanitizer.sanitizeName("007"));
        assertEquals("42", AsciiNameSanitizer.sanitizeName("42"));
    }

    @Test
    @DisplayName("Edge case: Only periods should be allowed")
    void testOnlyPeriods() {
        assertEquals("...", AsciiNameSanitizer.sanitizeName("..."));
        assertEquals(".", AsciiNameSanitizer.sanitizeName("."));
    }

    @Test
    @DisplayName("Regression: Existing tests should still pass with new rules")
    void testBackwardCompatibility() {
        // All previous behavior should remain unchanged
        assertEquals("Jose", AsciiNameSanitizer.sanitizeName("José"));
        assertEquals("O'Connor", AsciiNameSanitizer.sanitizeName("O'Connor"));
        assertEquals("Jean-Pierre", AsciiNameSanitizer.sanitizeName("Jean-Pierre"));
        assertEquals("Mary Jane", AsciiNameSanitizer.sanitizeName("Mary Jane"));

        // Empty/null handling unchanged
        assertNull(AsciiNameSanitizer.sanitizeName(null));
        assertEquals("", AsciiNameSanitizer.sanitizeName(""));
        assertEquals("", AsciiNameSanitizer.sanitizeName("   "));

        // Chinese/Russian names should still throw exceptions
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("王小明"));
        assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("Владимир"));
    }

    @Test
    @DisplayName("CRITICAL: Should reject ALL Unicode extended characters (>0x7F)")
    void testRejectAllUnicodeExtended() {
        // Latin Extended-A (U+0100-U+017F) - should be converted or removed
        assertFalse(AsciiNameSanitizer.sanitizeName("Ādam").contains("Ā")); // Ā = U+0100
        assertFalse(AsciiNameSanitizer.sanitizeName("Ēve").contains("Ē"));   // Ē = U+0112

        // Latin Extended-B (U+0180-U+024F) - should be converted or removed
        assertFalse(AsciiNameSanitizer.sanitizeName("Ƀob").contains("Ƀ"));   // Ƀ = U+0243

        // Greek (U+0370-U+03FF) - should throw exception or be removed
        IllegalArgumentException ex1 = assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("Αλέξανδρος")); // Greek "Alexandros"
        assertTrue(ex1.getMessage().contains("non-ASCII"));

        // Cyrillic (U+0400-U+04FF) - should throw exception
        IllegalArgumentException ex2 = assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("Владимир")); // Russian
        assertTrue(ex2.getMessage().contains("non-ASCII"));

        // Arabic (U+0600-U+06FF) - should throw exception
        IllegalArgumentException ex3 = assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("محمد")); // Arabic "Muhammad"
        assertTrue(ex3.getMessage().contains("non-ASCII"));

        // Hebrew (U+0590-U+05FF) - should throw exception
        IllegalArgumentException ex4 = assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("דוד")); // Hebrew "David"
        assertTrue(ex4.getMessage().contains("non-ASCII"));

        // Chinese (U+4E00-U+9FFF) - should throw exception
        IllegalArgumentException ex5 = assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("王小明"));
        assertTrue(ex5.getMessage().contains("non-ASCII"));

        // Japanese Hiragana (U+3040-U+309F) - should throw exception
        IllegalArgumentException ex6 = assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("たなか")); // Tanaka in hiragana
        assertTrue(ex6.getMessage().contains("non-ASCII"));

        // Japanese Katakana (U+30A0-U+30FF) - should throw exception
        IllegalArgumentException ex7 = assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("タナカ")); // Tanaka in katakana
        assertTrue(ex7.getMessage().contains("non-ASCII"));

        // Korean Hangul (U+AC00-U+D7AF) - should throw exception
        IllegalArgumentException ex8 = assertThrows(IllegalArgumentException.class,
            () -> AsciiNameSanitizer.sanitizeName("김철수")); // Kim Chul-soo
        assertTrue(ex8.getMessage().contains("non-ASCII"));

        // Emoji (U+1F600-U+1F64F) - should be removed/throw exception
        String emojiResult = AsciiNameSanitizer.sanitizeName("John 😀 Smith");
        assertFalse(emojiResult.contains("😀"));
        assertEquals("John Smith", emojiResult);
    }

    @Test
    @DisplayName("CRITICAL: Final output must contain ONLY ASCII characters (0x00-0x7F)")
    void testFinalOutputIsOnlyAscii() {
        // Test various inputs and verify EVERY character in output is ASCII
        String[] testInputs = {
            "José García",
            "François René",
            "María José González",
            "O'Brien-Smith Jr.",
            "John Smith 3rd.",
            "Jean-Pierre Côté",
            "Łukasz Wójcik",
            "Søren Østergård",
            "Müller Straße"
        };

        for (String input : testInputs) {
            String output = AsciiNameSanitizer.sanitizeName(input);
            assertNotNull(output, "Output should not be null for input: " + input);

            // Verify every character is ASCII (0x00-0x7F)
            for (int i = 0; i < output.length(); i++) {
                char c = output.charAt(i);
                assertTrue(c >= 0x00 && c <= 0x7F,
                    "Character '" + c + "' (0x" + Integer.toHexString(c) + ") at position " + i +
                    " in output '" + output + "' is NOT ASCII (must be 0x00-0x7F). Input was: " + input);
            }
        }
    }

    @Test
    @DisplayName("CRITICAL: Should reject Latin-1 Supplement characters (0x80-0xFF)")
    void testRejectLatin1Supplement() {
        // Latin-1 Supplement (U+0080-U+00FF) includes characters like:
        // © (copyright), ® (registered), € (euro), etc.

        // These should be removed or converted
        String result1 = AsciiNameSanitizer.sanitizeName("John © Smith");
        assertFalse(result1.contains("©"));
        assertEquals("John Smith", result1);

        String result2 = AsciiNameSanitizer.sanitizeName("Company ® Name");
        assertFalse(result2.contains("®"));
        assertEquals("Company Name", result2);

        String result3 = AsciiNameSanitizer.sanitizeName("Price € 100");
        assertFalse(result3.contains("€"));
        assertEquals("Price 100", result3);

        // Non-breaking space (U+00A0) should be converted to regular space
        String result4 = AsciiNameSanitizer.sanitizeName("John\u00A0Smith");
        assertEquals("John Smith", result4);
        assertFalse(result4.contains("\u00A0"));
    }

    @Test
    @DisplayName("CRITICAL: Allowed ASCII characters should be preserved exactly")
    void testAllowedAsciiCharactersPreserved() {
        // Test that ONLY these ASCII characters are allowed and preserved:
        // A-Z (0x41-0x5A), a-z (0x61-0x7A), 0-9 (0x30-0x39),
        // space (0x20), hyphen (0x2D), apostrophe (0x27), period (0x2E)

        String input = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 -'.";
        String output = AsciiNameSanitizer.sanitizeName(input);

        assertEquals(input, output, "All allowed ASCII characters should be preserved exactly");

        // Verify character codes
        for (char c : output.toCharArray()) {
            int code = (int) c;
            assertTrue(
                (code >= 0x41 && code <= 0x5A) ||  // A-Z
                (code >= 0x61 && code <= 0x7A) ||  // a-z
                (code >= 0x30 && code <= 0x39) ||  // 0-9
                code == 0x20 ||                     // space
                code == 0x2D ||                     // hyphen
                code == 0x27 ||                     // apostrophe
                code == 0x2E,                       // period
                "Character '" + c + "' (0x" + Integer.toHexString(code) + ") should be allowed"
            );
        }
    }

    @Test
    @DisplayName("CRITICAL: Should reject ALL other ASCII control/special characters")
    void testRejectNonAllowedAsciiCharacters() {
        // These ASCII characters should be REJECTED (even though they're <0x7F):
        // @ # $ % ^ & * ( ) + = [ ] { } | \ ; : " < > / ? ` ~

        // When special char is removed, no space is added (words get concatenated)
        assertEquals("JohnSmith", AsciiNameSanitizer.sanitizeName("John@Smith"));
        assertEquals("TestName", AsciiNameSanitizer.sanitizeName("Test#Name"));
        assertEquals("DollarSign", AsciiNameSanitizer.sanitizeName("Dollar$Sign"));
        assertEquals("PercentTest", AsciiNameSanitizer.sanitizeName("Percent%Test"));
        assertEquals("CaretTest", AsciiNameSanitizer.sanitizeName("Caret^Test"));
        assertEquals("AmpersandTest", AsciiNameSanitizer.sanitizeName("Ampersand&Test"));
        assertEquals("AsteriskTest", AsciiNameSanitizer.sanitizeName("Asterisk*Test"));
        assertEquals("ParensTest", AsciiNameSanitizer.sanitizeName("Parens(Test)"));
        assertEquals("PlusTest", AsciiNameSanitizer.sanitizeName("Plus+Test"));
        assertEquals("EqualsTest", AsciiNameSanitizer.sanitizeName("Equals=Test"));

        // With spaces around special characters - spaces are preserved
        assertEquals("John Smith", AsciiNameSanitizer.sanitizeName("John @ Smith"));
        assertEquals("Test Name", AsciiNameSanitizer.sanitizeName("Test # Name"));

        // More special characters - concatenated when no spaces
        assertEquals("BracketTest", AsciiNameSanitizer.sanitizeName("Bracket[Test]"));
        assertEquals("PipeTest", AsciiNameSanitizer.sanitizeName("Pipe|Test"));
        assertEquals("SemicolonTest", AsciiNameSanitizer.sanitizeName("Semicolon;Test"));
        assertEquals("ColonTest", AsciiNameSanitizer.sanitizeName("Colon:Test"));
        assertEquals("QuoteTest", AsciiNameSanitizer.sanitizeName("Quote\"Test"));
        assertEquals("SlashTest", AsciiNameSanitizer.sanitizeName("Slash/Test"));
        assertEquals("QuestionTest", AsciiNameSanitizer.sanitizeName("Question?Test"));
        assertEquals("BacktickTest", AsciiNameSanitizer.sanitizeName("Backtick`Test"));
        assertEquals("TildeTest", AsciiNameSanitizer.sanitizeName("Tilde~Test"));
    }

    @Test
    @DisplayName("CRITICAL: containsNonAscii() should detect any character >0x7F")
    void testContainsNonAsciiDetection() {
        // ASCII only - should return false
        assertFalse(AsciiNameSanitizer.containsNonAscii("John Smith"));
        assertFalse(AsciiNameSanitizer.containsNonAscii("ABC123"));
        assertFalse(AsciiNameSanitizer.containsNonAscii("O'Brien-Jr."));

        // Unicode characters - should return true
        assertTrue(AsciiNameSanitizer.containsNonAscii("José"));           // U+00E9
        assertTrue(AsciiNameSanitizer.containsNonAscii("François"));       // U+00E7
        assertTrue(AsciiNameSanitizer.containsNonAscii("王小明"));          // Chinese
        assertTrue(AsciiNameSanitizer.containsNonAscii("Владимир"));       // Cyrillic
        assertTrue(AsciiNameSanitizer.containsNonAscii("John © Smith"));  // U+00A9
        assertTrue(AsciiNameSanitizer.containsNonAscii("Emoji 😀 Test")); // Emoji

        // Mixed - should return true
        assertTrue(AsciiNameSanitizer.containsNonAscii("John José Smith"));
    }

    @Test
    @DisplayName("VERIFICATION: Result length validates no hidden Unicode")
    void testResultLengthValidatesNoHiddenUnicode() {
        // If output contains hidden multi-byte Unicode, length checks will fail
        String output = AsciiNameSanitizer.sanitizeName("José García");

        // Count bytes in UTF-8 encoding
        byte[] utf8Bytes = output.getBytes(java.nio.charset.StandardCharsets.UTF_8);
        byte[] asciiBytes = output.getBytes(java.nio.charset.StandardCharsets.US_ASCII);

        // For pure ASCII, UTF-8 and ASCII byte counts should be equal to char count
        assertEquals(output.length(), utf8Bytes.length,
            "UTF-8 byte count should equal character count for ASCII-only string");
        assertEquals(output.length(), asciiBytes.length,
            "ASCII byte count should equal character count for ASCII-only string");

        // All bytes should be < 0x80
        for (byte b : utf8Bytes) {
            assertTrue((b & 0xFF) < 0x80,
                "Byte value 0x" + Integer.toHexString(b & 0xFF) + " is not ASCII (<0x80)");
        }
    }

    @Test
    @DisplayName("EDGE CASE: Unicode lookalikes should be rejected or normalized")
    void testUnicodeLookalikesRejected() {
        // Cyrillic 'а' (U+0430) looks like Latin 'a' but is NOT ASCII
        String cyrillicA = "John Smit\u0430"; // 'а' is Cyrillic
        String result = AsciiNameSanitizer.sanitizeName(cyrillicA);

        // Should be converted to ASCII 'a' or removed
        for (char c : result.toCharArray()) {
            assertTrue(c >= 0x00 && c <= 0x7F,
                "Output contains non-ASCII character: " + c + " (0x" + Integer.toHexString(c) + ")");
        }
    }
}



