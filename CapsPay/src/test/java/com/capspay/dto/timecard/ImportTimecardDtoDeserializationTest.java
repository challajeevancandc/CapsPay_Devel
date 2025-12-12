package com.capspay.dto.timecard;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Assertions;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;

/**
 * Test to verify that ImportTimecard DTOs can deserialize JSON with unknown properties
 * without throwing exceptions. This validates the @JsonIgnoreProperties(ignoreUnknown = true) annotation.
 */
class ImportTimecardDtoDeserializationTest {

    private final ObjectMapper objectMapper = new ObjectMapper();

    // ========== POSITIVE TEST CASES ==========

    @Test
    void testImportTimecardDto_ignoresUnknownProperties() {
        String jsonWithUnknownFields = "{"
                + "\"batchId\": 123,"
                + "\"source\": \"ExcelImport\","
                + "\"firstName\": \"John\","
                + "\"lastName\": \"Doe\","
                + "\"unknownField1\": \"should be ignored\","
                + "\"extraProperty\": 999,"
                + "\"futureField\": {\"nested\": \"data\"}"
                + "}";

        ImportTimecardDto dto = assertDoesNotThrow(() ->
                objectMapper.readValue(jsonWithUnknownFields, ImportTimecardDto.class),
                "Should not throw exception when encountering unknown properties"
        );

        assertThat(dto).isNotNull();
        assertThat(dto.getBatchId()).isEqualTo(123);
        assertThat(dto.getSource()).isEqualTo("ExcelImport");
        assertThat(dto.getFirstName()).isEqualTo("John");
        assertThat(dto.getLastName()).isEqualTo("Doe");
    }

    @Test
    void testImportTimecardMessageDto_ignoresUnknownProperties() {
        String jsonWithUnknownFields = "{"
                + "\"message\": \"Test message\","
                + "\"type\": \"ERROR\","
                + "\"fieldName\": \"ssn\","
                + "\"unknownField\": \"ignored\","
                + "\"newFeatureFlag\": true"
                + "}";

        ImportTimecardMessageDto dto = assertDoesNotThrow(() ->
                objectMapper.readValue(jsonWithUnknownFields, ImportTimecardMessageDto.class),
                "Should not throw exception when encountering unknown properties"
        );

        assertThat(dto).isNotNull();
        assertThat(dto.getMessage()).isEqualTo("Test message");
        assertThat(dto.getType()).isEqualTo("ERROR");
        assertThat(dto.getFieldName()).isEqualTo("ssn");
    }

    @Test
    void testImportTimecardDetailsDto_ignoresUnknownProperties() {
        String jsonWithUnknownFields = "{"
                + "\"workStartDate\": \"2025-01-01\","
                + "\"workEndDate\": \"2025-01-07\","
                + "\"projectLocationCode\": \"LOC123\","
                + "\"occupationCode\": \"OCC456\","
                + "\"rate\": 25.50,"
                + "\"payTypeUnits\": 8.0,"
                + "\"extraField\": \"should be ignored\","
                + "\"futureEnhancement\": [\"array\", \"values\"]"
                + "}";

        ImportTimecardDetailsDto dto = assertDoesNotThrow(() ->
                objectMapper.readValue(jsonWithUnknownFields, ImportTimecardDetailsDto.class),
                "Should not throw exception when encountering unknown properties"
        );

        assertThat(dto).isNotNull();
        assertThat(dto.getWorkStartDate()).isEqualTo("2025-01-01");
        assertThat(dto.getWorkEndDate()).isEqualTo("2025-01-07");
        assertThat(dto.getProjectLocationCode()).isEqualTo("LOC123");
        assertThat(dto.getOccupationCode()).isEqualTo("OCC456");
    }

    @Test
    void testImportTimecardDeductionDto_ignoresUnknownProperties() {
        String jsonWithUnknownFields = "{"
                + "\"deductionTypeId\": 5,"
                + "\"deductionType\": \"HEALTH_INS\","
                + "\"rate\": 150.00,"
                + "\"calcBy\": \"FLAT\","
                + "\"unknownProperty\": \"ignored\","
                + "\"additionalMetadata\": {\"key\": \"value\"}"
                + "}";

        ImportTimecardDeductionDto dto = assertDoesNotThrow(() ->
                objectMapper.readValue(jsonWithUnknownFields, ImportTimecardDeductionDto.class),
                "Should not throw exception when encountering unknown properties"
        );

        assertThat(dto).isNotNull();
        assertThat(dto.getDeductionTypeId()).isEqualTo(5);
        assertThat(dto.getDeductionType()).isEqualTo("HEALTH_INS");
        assertThat(dto.getCalcBy()).isEqualTo("FLAT");
    }

    @Test
    void testNestedImportTimecardDto_withUnknownPropertiesInAllLevels() {
        String jsonWithUnknownFields = "{"
                + "\"batchId\": 456,"
                + "\"source\": \"API\","
                + "\"firstName\": \"Jane\","
                + "\"unknownRootField\": \"ignored at root\","
                + "\"timecardDayItems\": [{"
                + "\"workStartDate\": \"2025-11-01\","
                + "\"rate\": 30.00,"
                + "\"unknownDetailField\": \"ignored in details\""
                + "}],"
                + "\"timecardDeduction\": [{"
                + "\"deductionTypeId\": 10,"
                + "\"rate\": 100.00,"
                + "\"unknownDeductionField\": \"ignored in deduction\""
                + "}],"
                + "\"errors\": [{"
                + "\"message\": \"Validation error\","
                + "\"unknownMessageField\": \"ignored in message\""
                + "}]"
                + "}";

        ImportTimecardDto dto = assertDoesNotThrow(() ->
                objectMapper.readValue(jsonWithUnknownFields, ImportTimecardDto.class),
                "Should not throw exception with unknown properties at multiple nesting levels"
        );

        assertThat(dto).isNotNull();
        assertThat(dto.getBatchId()).isEqualTo(456);
        assertThat(dto.getSource()).isEqualTo("API");
        assertThat(dto.getFirstName()).isEqualTo("Jane");
        assertThat(dto.getTimecardDayItems()).hasSize(1);
        assertThat(dto.getTimecardDeduction()).hasSize(1);
        assertThat(dto.getErrors()).hasSize(1);
    }

    // ========== NEGATIVE TEST CASES ==========

    @Test
    void testImportTimecardDto_withMalformedJson_throwsException() {
        String malformedJson = "{"
                + "\"batchId\": 123,"
                + "\"source\": \"ExcelImport\""
                + "\"firstName\": \"John\"";

        Exception exception = Assertions.assertThrows(Exception.class, () ->
                objectMapper.readValue(malformedJson, ImportTimecardDto.class)
        );

        assertThat(exception).isNotNull();
    }

    @Test
    void testImportTimecardDto_withMissingRequiredFields_stillDeserializes() {
        String jsonWithMinimalFields = "{"
                + "\"batchId\": 789"
                + "}";

        ImportTimecardDto dto = assertDoesNotThrow(() ->
                objectMapper.readValue(jsonWithMinimalFields, ImportTimecardDto.class)
        );

        assertThat(dto).isNotNull();
        assertThat(dto.getBatchId()).isEqualTo(789);
        assertThat(dto.getSource()).isNull();
        assertThat(dto.getFirstName()).isNull();
        assertThat(dto.getLastName()).isNull();
    }

    @Test
    void testImportTimecardDto_withNullValues_preservesNulls() {
        String jsonWithNulls = "{"
                + "\"batchId\": 100,"
                + "\"source\": null,"
                + "\"firstName\": null,"
                + "\"lastName\": \"Doe\","
                + "\"unknownField\": \"ignored\""
                + "}";

        ImportTimecardDto dto = assertDoesNotThrow(() ->
                objectMapper.readValue(jsonWithNulls, ImportTimecardDto.class)
        );

        assertThat(dto).isNotNull();
        assertThat(dto.getBatchId()).isEqualTo(100);
        assertThat(dto.getSource()).isNull();
        assertThat(dto.getFirstName()).isNull();
        assertThat(dto.getLastName()).isEqualTo("Doe");
    }

    @Test
    void testImportTimecardDto_withWrongDataType_throwsException() {
        String jsonWithWrongType = "{"
                + "\"batchId\": \"not-a-number\","
                + "\"source\": \"ExcelImport\""
                + "}";

        Exception exception = Assertions.assertThrows(Exception.class, () ->
                objectMapper.readValue(jsonWithWrongType, ImportTimecardDto.class)
        );

        assertThat(exception).isNotNull();
    }

    @Test
    void testImportTimecardDto_preservesAllKnownFields() {
        String jsonWithAllKnownFields = "{"
                + "\"batchId\": 999,"
                + "\"source\": \"TestSource\","
                + "\"packageTrackingId\": \"PKG123\","
                + "\"externalReferenceId\": \"EXT456\","
                + "\"updateUser\": 42,"
                + "\"employeeType\": \"CREW\","
                + "\"firstName\": \"Alice\","
                + "\"middleName\": \"M\","
                + "\"lastName\": \"Smith\","
                + "\"eorEmployeeId\": 7777,"
                + "\"ssn\": \"123-45-6789\","
                + "\"last4SSN\": \"6789\","
                + "\"clientAlternativeId\": 8888,"
                + "\"estimatedGross\": 5000.50,"
                + "\"taxFrequency\": \"WEEKLY\","
                + "\"notes\": \"Test notes\","
                + "\"taxId\": \"TAX123\","
                + "\"unknownFutureField\": \"should be ignored\""
                + "}";

        ImportTimecardDto dto = assertDoesNotThrow(() ->
                objectMapper.readValue(jsonWithAllKnownFields, ImportTimecardDto.class)
        );

        assertThat(dto).isNotNull();
        assertThat(dto.getBatchId()).isEqualTo(999);
        assertThat(dto.getSource()).isEqualTo("TestSource");
        assertThat(dto.getPackageTrackingId()).isEqualTo("PKG123");
        assertThat(dto.getExternalReferenceId()).isEqualTo("EXT456");
        assertThat(dto.getUpdateUser()).isEqualTo(42);
        assertThat(dto.getEmployeeType()).isEqualTo("CREW");
        assertThat(dto.getFirstName()).isEqualTo("Alice");
        assertThat(dto.getMiddleName()).isEqualTo("M");
        assertThat(dto.getLastName()).isEqualTo("Smith");
        assertThat(dto.getEorEmployeeId()).isEqualTo(7777);
        assertThat(dto.getSsn()).isEqualTo("123-45-6789");
        assertThat(dto.getLast4SSN()).isEqualTo("6789");
        assertThat(dto.getClientAlternativeId()).isEqualTo(8888);
        assertThat(dto.getEstimatedGross()).isEqualByComparingTo("5000.50");
        assertThat(dto.getTaxFrequency()).isEqualTo("WEEKLY");
        assertThat(dto.getNotes()).isEqualTo("Test notes");
        assertThat(dto.getTaxId()).isEqualTo("TAX123");
    }

    @Test
    void testImportTimecardDetailsDto_withInvalidNestedData_throwsException() {
        String jsonWithInvalidNested = "{"
                + "\"workStartDate\": [\"2025-01-01\"],"
                + "\"rate\": 25.50"
                + "}";

        Exception exception = Assertions.assertThrows(Exception.class, () ->
                objectMapper.readValue(jsonWithInvalidNested, ImportTimecardDetailsDto.class)
        );

        assertThat(exception).isNotNull();
    }

    @Test
    void testImportTimecardMessageDto_withEmptyJson_createsEmptyObject() {
        String emptyJson = "{}";

        ImportTimecardMessageDto dto = assertDoesNotThrow(() ->
                objectMapper.readValue(emptyJson, ImportTimecardMessageDto.class)
        );

        assertThat(dto).isNotNull();
        assertThat(dto.getMessage()).isNull();
        assertThat(dto.getType()).isNull();
        assertThat(dto.getFieldName()).isNull();
    }

    @Test
    void testImportTimecardDeductionDto_withExtraAndMissingFields() {
        String mixedJson = "{"
                + "\"deductionTypeId\": 99,"
                + "\"rate\": 200.00,"
                + "\"unknownField1\": \"ignored\","
                + "\"futureFeature\": true"
                + "}";

        ImportTimecardDeductionDto dto = assertDoesNotThrow(() ->
                objectMapper.readValue(mixedJson, ImportTimecardDeductionDto.class)
        );

        assertThat(dto).isNotNull();
        assertThat(dto.getDeductionTypeId()).isEqualTo(99);
        assertThat(dto.getRate()).isEqualByComparingTo("200.00");
        assertThat(dto.getDeductionType()).isNull();
        assertThat(dto.getCalcBy()).isNull();
    }

    @Test
    void testImportTimecardDto_withVeryLargeUnknownPayload() {
        StringBuilder jsonBuilder = new StringBuilder("{");
        jsonBuilder.append("\"batchId\": 555,");
        jsonBuilder.append("\"source\": \"LargeTest\",");

        for (int i = 0; i < 50; i++) {
            jsonBuilder.append("\"unknownField").append(i).append("\": \"value").append(i).append("\",");
        }

        jsonBuilder.append("\"firstName\": \"TestUser\"");
        jsonBuilder.append("}");

        String largeJson = jsonBuilder.toString();

        ImportTimecardDto dto = assertDoesNotThrow(() ->
                objectMapper.readValue(largeJson, ImportTimecardDto.class),
                "Should handle large payloads with many unknown fields"
        );

        assertThat(dto).isNotNull();
        assertThat(dto.getBatchId()).isEqualTo(555);
        assertThat(dto.getSource()).isEqualTo("LargeTest");
        assertThat(dto.getFirstName()).isEqualTo("TestUser");
    }

    @Test
    void testImportTimecardDto_withEmptyString_throwsException() {
        String emptyString = "";

        Exception exception = Assertions.assertThrows(Exception.class, () ->
                objectMapper.readValue(emptyString, ImportTimecardDto.class)
        );

        assertThat(exception).isNotNull();
    }

    @Test
    void testImportTimecardDto_withNullString_throwsException() {
        String nullString = null;

        Exception exception = Assertions.assertThrows(Exception.class, () ->
                objectMapper.readValue(nullString, ImportTimecardDto.class)
        );

        assertThat(exception).isNotNull();
    }
}

