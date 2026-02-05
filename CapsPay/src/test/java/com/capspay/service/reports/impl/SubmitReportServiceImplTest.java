package com.capspay.service.reports.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dto.combo.ReportComboDto;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.api.io.TempDir;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.io.File;
import java.util.HashMap;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
@DisplayName("SubmitReportServiceImpl - buildStoredProcedureReport Sanitization Tests")
class SubmitReportServiceImplTest {

    @Mock
    private CommonDao commonDao;

    @Mock
    private SubmitReportDao submitReportDao;

    @InjectMocks
    private SubmitReportServiceImpl submitReportService;

    private Map<String, String> paramsCopy;
    private ReportComboDto report;

    @TempDir
    File tempDir;

    @BeforeEach
    void setUp() {
        paramsCopy = new HashMap<>();
        paramsCopy.put("pInvoiceGroup_from", "12345");
        paramsCopy.put("pCheckNumber_from", "CHK001");
        paramsCopy.put("reportFormat", "PDF");

        report = new ReportComboDto();
        report.setReportName("Test Report");
        report.setReportCode("TEST_REPORT");
        report.setStoreProcedureName("ValidProcedureName");
        report.setUserId("100");
        report.setDiskExport(false);

        when(submitReportDao.inprogressSubmitReportRequest(
                anyInt(), anyInt(), anyString()))
                .thenReturn(null);
    }

    @ParameterizedTest(name = "[{index}] Should reject procedure name: ''{0}''")
    @NullAndEmptySource
    @DisplayName("Should throw IllegalArgumentException when stored procedure name is null or empty")
    void shouldThrowExceptionWhenStoredProcedureNameIsNullOrEmpty(String procedureName) {
        // Given
        report.setStoreProcedureName(procedureName);

        // When & Then
        assertThatThrownBy(() -> submitReportService.buildStoredProcedureReport(
                paramsCopy, report, tempDir, "/test/path", false))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Invalid stored procedure name");
    }

    @ParameterizedTest(name = "[{index}] Should reject procedure name: ''{0}''")
    @ValueSource(strings = {
            "Drop_Table;--",                    // Semicolon and SQL comment
            "ValidProc'; DROP TABLE Users; --", // SQL injection attempt
            "Invalid Procedure Name",           // Spaces
            "MyProc()",                         // Parentheses
            "dbo.MyProcedure",                  // Dots
            "Invalid/Procedure\\Name",          // Slashes
            "MyProc'\"Name",                    // Quotes
            "MyProc@Variable",                  // At symbol
            "MyProc%Wildcard",                  // Percent symbol
            "Get-Report-Data",                  // Hyphen
            "GetReport\nData",                  // Newline
            "GetReport\tData",                  // Tab
            "GetReport[Data]",                  // Brackets
            "GetReport日本語"                    // Unicode characters
    })
    @DisplayName("Should throw IllegalArgumentException for invalid stored procedure names")
    void shouldThrowExceptionForInvalidStoredProcedureNames(String invalidProcedureName) {
        // Given
        report.setStoreProcedureName(invalidProcedureName);

        // When & Then
        assertThatThrownBy(() -> submitReportService.buildStoredProcedureReport(
                paramsCopy, report, tempDir, "/test/path", false))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Invalid stored procedure name");
    }

    @ParameterizedTest(name = "[{index}] Should accept valid procedure name: ''{0}''")
    @ValueSource(strings = {
            "ValidProcedureName",      // Letters only
            "GetReport123",            // Letters and numbers
            "Get_Report_Data",         // Underscores
            "Get_Report_Data_V2",      // Mixed case, numbers and underscores
            "_GetReportData",          // Starting with underscore
            "UPPERCASE_PROC",          // Uppercase
            "lowercase_proc",          // Lowercase
            "MixedCase_123"            // All allowed characters
    })
    @DisplayName("Should accept valid stored procedure names")
    void shouldAcceptValidStoredProcedureNames(String validProcedureName) {
        // Given
        report.setStoreProcedureName(validProcedureName);

        // When & Then - Should NOT throw IllegalArgumentException
        // Will throw other exceptions due to missing JNDI context, which confirms validation passed
        assertThatThrownBy(() -> submitReportService.buildStoredProcedureReport(
                paramsCopy, report, tempDir, "/test/path", false))
                .isNotInstanceOf(IllegalArgumentException.class);
    }
}

