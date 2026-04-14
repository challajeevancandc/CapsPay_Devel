package com.capspay.controller.inquiry;

import com.capspay.dto.inquiry.PayrollHistoryDetailDto;
import com.capspay.service.inquiry.PayrollHistoryService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class PayrollHistoryControllerTest {

    @Mock
    private PayrollHistoryService payrollHistoryService;

    @InjectMocks
    private PayrollHistoryController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getPayrollHistoryDetailsSuccess() throws Exception {
        PayrollHistoryDetailDto mockDto = createMockPayrollHistoryDetailDto();
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockDto);

        PayrollHistoryDetailDto result = controller.getPayrollHistoryDetails(1, 100L, 123, 1, "2024-01-01", "2024-12-31", 2024, 1);

        assertNotNull(result);
        verify(payrollHistoryService, times(1)).getPayrollHistoryDetails(1, null, 123, 1, "2024-01-01", "2024-12-31", 2024, 1);
    }

    @Test
    void getPayrollHistoryDetailsReturnsNull() throws Exception {
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(null);

        PayrollHistoryDetailDto result = controller.getPayrollHistoryDetails(1, 100L, 123, 1, "2024-01-01", "2024-12-31", 2024, 1);

        assertNull(result);
    }

    @Test
    void getPayrollHistoryDetailsThrowsException() throws Exception {
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getPayrollHistoryDetails(1, 100L, 123, 1, "2024-01-01", "2024-12-31", 2024, 1));
    }

    @Test
    void getPayrollHistoryDetailsWithNullEorEmployeeId() throws Exception {
        PayrollHistoryDetailDto mockDto = createMockPayrollHistoryDetailDto();
        when(payrollHistoryService.getPayrollHistoryDetails(isNull(), isNull(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockDto);

        PayrollHistoryDetailDto result = controller.getPayrollHistoryDetails(null, 100L, 123, 1, "2024-01-01", "2024-12-31", 2024, 1);

        assertNotNull(result);
    }

    @Test
    void getPayrollHistoryDetailsWithNullCheckDates() throws Exception {
        PayrollHistoryDetailDto mockDto = createMockPayrollHistoryDetailDto();
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), isNull(), isNull(), anyInt(), anyInt()))
                .thenReturn(mockDto);

        PayrollHistoryDetailDto result = controller.getPayrollHistoryDetails(1, 100L, 123, 1, null, null, 2024, 1);

        assertNotNull(result);
    }

    @Test
    void getPayrollHistoryDetailsWithEmptyCheckDates() throws Exception {
        PayrollHistoryDetailDto mockDto = createMockPayrollHistoryDetailDto();
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), eq(""), eq(""), anyInt(), anyInt()))
                .thenReturn(mockDto);

        PayrollHistoryDetailDto result = controller.getPayrollHistoryDetails(1, 100L, 123, 1, "", "", 2024, 1);

        assertNotNull(result);
    }

    @Test
    void getPayrollHistoryDetailsWithZeroCheckNumber() throws Exception {
        PayrollHistoryDetailDto mockDto = createMockPayrollHistoryDetailDto();
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), eq(0), anyInt(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockDto);

        PayrollHistoryDetailDto result = controller.getPayrollHistoryDetails(1, 100L, 0, 1, "2024-01-01", "2024-12-31", 2024, 1);

        assertNotNull(result);
    }

    @Test
    void getPayrollHistoryDetailsWithAllCheckDatesTrue() throws Exception {
        PayrollHistoryDetailDto mockDto = createMockPayrollHistoryDetailDto();
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), eq(1), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockDto);

        PayrollHistoryDetailDto result = controller.getPayrollHistoryDetails(1, 100L, 123, 1, "2024-01-01", "2024-12-31", 2024, 1);

        assertNotNull(result);
    }

    @Test
    void getPayrollHistoryDetailsWithAllCheckDatesFalse() throws Exception {
        PayrollHistoryDetailDto mockDto = createMockPayrollHistoryDetailDto();
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), eq(0), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockDto);

        PayrollHistoryDetailDto result = controller.getPayrollHistoryDetails(1, 100L, 123, 0, "2024-01-01", "2024-12-31", 2024, 1);

        assertNotNull(result);
    }

    @Test
    void getPayrollHistoryDetailsThrowsNullPointerException() throws Exception {
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt()))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () ->
                controller.getPayrollHistoryDetails(1, 100L, 123, 1, "2024-01-01", "2024-12-31", 2024, 1));
    }

    @Test
    void getPayrollHistoryDetailsWithDifferentQuarters() throws Exception {
        PayrollHistoryDetailDto mockDto = createMockPayrollHistoryDetailDto();
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), eq(2)))
                .thenReturn(mockDto);

        PayrollHistoryDetailDto result = controller.getPayrollHistoryDetails(1, 100L, 123, 1, "2024-01-01", "2024-12-31", 2024, 2);

        assertNotNull(result);
        verify(payrollHistoryService).getPayrollHistoryDetails(1, null, 123, 1, "2024-01-01", "2024-12-31", 2024, 2);
    }

    @Test
    void getPayrollHistoryDetailsWithDifferentTaxYears() throws Exception {
        PayrollHistoryDetailDto mockDto = createMockPayrollHistoryDetailDto();
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), anyString(), anyString(), eq(2023), anyInt()))
                .thenReturn(mockDto);

        PayrollHistoryDetailDto result = controller.getPayrollHistoryDetails(1, 100L, 123, 1, "2024-01-01", "2024-12-31", 2023, 1);

        assertNotNull(result);
    }

    @Test
    void getPayrollHistoryDetailsMultipleCalls() throws Exception {
        PayrollHistoryDetailDto mockDto = createMockPayrollHistoryDetailDto();
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockDto);

        controller.getPayrollHistoryDetails(1, 100L, 123, 1, "2024-01-01", "2024-12-31", 2024, 1);
        controller.getPayrollHistoryDetails(1, 100L, 123, 1, "2024-01-01", "2024-12-31", 2024, 1);

        verify(payrollHistoryService, times(2)).getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt());
    }

    @Test
    void getPayrollHistoryDetailsThrowsIllegalArgumentException() throws Exception {
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt()))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () ->
                controller.getPayrollHistoryDetails(1, 100L, 123, 1, "2024-01-01", "2024-12-31", 2024, 1));
    }

    @Test
    void getPayrollHistoryDetailsThrowsGenericException() throws Exception {
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt()))
                .thenThrow(new Exception("Generic error"));

        assertThrows(Exception.class, () ->
                controller.getPayrollHistoryDetails(1, 100L, 123, 1, "2024-01-01", "2024-12-31", 2024, 1));
    }

    @Test
    void getPayrollHistoryDetailsWithSpecialCharactersInDates() throws Exception {
        PayrollHistoryDetailDto mockDto = createMockPayrollHistoryDetailDto();
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockDto);

        PayrollHistoryDetailDto result = controller.getPayrollHistoryDetails(1, 100L, 123, 1, "<script>", "</script>", 2024, 1);

        assertNotNull(result);
    }

    @Test
    void getPayrollHistoryDetailsWithNegativeCheckNumber() throws Exception {
        PayrollHistoryDetailDto mockDto = createMockPayrollHistoryDetailDto();
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), eq(-1), anyInt(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockDto);

        PayrollHistoryDetailDto result = controller.getPayrollHistoryDetails(1, 100L, -1, 1, "2024-01-01", "2024-12-31", 2024, 1);

        assertNotNull(result);
    }

    @Test
    void getPayrollHistoryDetailsWithAllNullParameters() throws Exception {
        PayrollHistoryDetailDto mockDto = createMockPayrollHistoryDetailDto();
        when(payrollHistoryService.getPayrollHistoryDetails(isNull(), isNull(), isNull(), isNull(), isNull(), isNull(), isNull(), isNull()))
                .thenReturn(mockDto);

        PayrollHistoryDetailDto result = controller.getPayrollHistoryDetails(null, null, null, null, null, null, null, null);

        assertNotNull(result);
    }

    @Test
    void getPayrollHistoryDetailsVerifyServiceCalled() throws Exception {
        PayrollHistoryDetailDto mockDto = createMockPayrollHistoryDetailDto();
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockDto);

        controller.getPayrollHistoryDetails(1, 100L, 123, 1, "2024-01-01", "2024-12-31", 2024, 1);

        verify(payrollHistoryService, atLeastOnce()).getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt());
    }

    @Test
    void getPayrollHistoryDetailsWithVeryLongDateStrings() throws Exception {
        String longDate = repeatString("2024-01-01", 100);
        PayrollHistoryDetailDto mockDto = createMockPayrollHistoryDetailDto();
        when(payrollHistoryService.getPayrollHistoryDetails(anyInt(), isNull(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockDto);

        PayrollHistoryDetailDto result = controller.getPayrollHistoryDetails(1, 100L, 123, 1, longDate, longDate, 2024, 1);

        assertNotNull(result);
    }

    private PayrollHistoryDetailDto createMockPayrollHistoryDetailDto() {
        PayrollHistoryDetailDto dto = new PayrollHistoryDetailDto();
        return dto;
    }

    private String repeatString(String s, int times) {
        StringBuilder sb = new StringBuilder(s.length() * Math.max(times, 0));
        for (int i = 0; i < times; i++) sb.append(s);
        return sb.toString();
    }
}
