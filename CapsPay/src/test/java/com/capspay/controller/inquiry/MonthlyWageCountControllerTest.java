package com.capspay.controller.inquiry;

import com.capspay.dto.inquiry.MonthlyWageCountDto;
import com.capspay.service.inquiry.MonthlyWageCountService;
import com.capspay.utils.ExcelExportService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.io.FileSystemResource;

import javax.servlet.http.HttpServletResponse;
import java.io.File;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class MonthlyWageCountControllerTest {

    @Mock
    private MonthlyWageCountService monthlyWageCountService;

    @Mock
    private ExcelExportService excelExportService;

    @Mock
    private HttpServletResponse response;

    @InjectMocks
    private MonthlyWageCountController controller;

    @BeforeEach
    void setUp() {
    }

    // ==================== getMonthlyWageCountList Tests ====================

    @Test
    void getMonthlyWageCountListSuccess() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), 
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(
                1, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31", 0);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(monthlyWageCountService, times(1)).getMonthlyWageCountList(
                1, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31", 0);
    }

    @Test
    void getMonthlyWageCountListWithAllWorkDates() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(eq(1), isNull(), isNull(),
                eq(1), eq("2024-01-01"), eq("2024-01-31"), eq(0)))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(
                1, null, null, 1, "2024-01-01", "2024-01-31", 0);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListWithAllCheckDates() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(eq(1), eq("2024-01-01"), eq("2024-01-31"),
                eq(0), isNull(), isNull(), eq(1)))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(
                1, "2024-01-01", "2024-01-31", 0, null, null, 1);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListWithNullDates() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), isNull(), isNull(), 
                anyInt(), isNull(), isNull(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(
                1, null, null, 1, null, null, 1);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListEmptyResult() throws Exception {
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), 
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(
                1, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31", 0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getMonthlyWageCountListWithZeroEorId() throws Exception {
        List<MonthlyWageCountDto> mockList = Collections.emptyList();
        when(monthlyWageCountService.getMonthlyWageCountList(eq(0), anyString(), anyString(), 
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(
                0, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31", 0);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListWithSpecialCharactersInDates() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), 
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(
                1, "<script>alert('xss')</script>", "2024-01-31", 0, 
                "2024-01-01", "<script>alert('xss')</script>", 0);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListThrowsException() throws Exception {
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), 
                anyInt(), anyString(), anyString(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getMonthlyWageCountList(1, "2024-01-01", "2024-01-31", 
                        0, "2024-01-01", "2024-01-31", 0));
    }

    @Test
    void getMonthlyWageCountListWithDifferentDateFormats() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), 
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(
                1, "01/01/2024", "31/01/2024", 0, "01/01/2024", "31/01/2024", 0);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListVerifyServiceCall() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), 
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        controller.getMonthlyWageCountList(100, "2024-02-01", "2024-02-29", 
                1, "2024-02-01", "2024-02-29", 1);

        verify(monthlyWageCountService).getMonthlyWageCountList(100, "2024-02-01", "2024-02-29", 
                1, "2024-02-01", "2024-02-29", 1);
    }

    // ==================== getMonthlyWageCountListCsv Tests ====================

    @Test
    void getMonthlyWageCountListCsvSuccess() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        File mockFile = mock(File.class);
        
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), 
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), 
                anyList(), anyInt(), any(HttpServletResponse.class)))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(
                1, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31", 0, response);

        assertNotNull(result);
        verify(excelExportService).exportToExcel(anyString(), anyString(), anyList(), 
                anyList(), anyInt(), any(HttpServletResponse.class));
    }

    @Test
    void getMonthlyWageCountListCsvEmptyList() throws Exception {
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), 
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        Exception exception = assertThrows(Exception.class, () ->
                controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-01-31", 
                        0, "2024-01-01", "2024-01-31", 0, response));

        assertEquals("Not able to generate file", exception.getMessage());
    }

    @Test
    void getMonthlyWageCountListCsvNullList() throws Exception {
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), 
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(null);

        Exception exception = assertThrows(Exception.class, () ->
                controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-01-31", 
                        0, "2024-01-01", "2024-01-31", 0, response));

        assertEquals("Not able to generate file", exception.getMessage());
    }

    @Test
    void getMonthlyWageCountListCsvWithSingleRecord() throws Exception {
        List<MonthlyWageCountDto> mockList = new ArrayList<>();
        mockList.add(createMockMonthlyWageCountDto());
        File mockFile = mock(File.class);
        
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), 
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), 
                anyList(), anyInt(), any(HttpServletResponse.class)))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(
                1, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31", 0, response);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListCsvWithMultipleRecords() throws Exception {
        List<MonthlyWageCountDto> mockList = new ArrayList<>();
        for (int i = 0; i < 10; i++) {
            mockList.add(createMockMonthlyWageCountDto());
        }
        File mockFile = mock(File.class);
        
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), 
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), 
                anyList(), anyInt(), any(HttpServletResponse.class)))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(
                1, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31", 0, response);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListCsvWithNullValues() throws Exception {
        List<MonthlyWageCountDto> mockList = new ArrayList<>();
        MonthlyWageCountDto dto = new MonthlyWageCountDto();
        dto.setWorkState("CA");
        dto.setMonthToDateGross(null);
        dto.setMonthToDateCount(null);
        mockList.add(dto);
        
        File mockFile = mock(File.class);
        
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), 
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), 
                anyList(), anyInt(), any(HttpServletResponse.class)))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(
                1, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31", 0, response);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListCsvExcelServiceThrowsException() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), 
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), 
                anyList(), anyInt(), any(HttpServletResponse.class)))
                .thenThrow(new RuntimeException("Excel generation failed"));

        assertThrows(RuntimeException.class, () ->
                controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-01-31", 
                        0, "2024-01-01", "2024-01-31", 0, response));
    }

    @Test
    void getMonthlyWageCountListCsvWithSpecialCharacters() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        File mockFile = mock(File.class);
        
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), 
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), 
                anyList(), anyInt(), any(HttpServletResponse.class)))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(
                1, "<script>alert('xss')</script>", "2024-01-31", 0, 
                "2024-01-01", "<script>alert('xss')</script>", 0, response);

        assertNotNull(result);
    }

    // ==================== Setter Tests ====================

    @Test
    void setMonthlyWageCountServiceTest() {
        MonthlyWageCountService newService = mock(MonthlyWageCountService.class);
        controller.setMonthlyWageCountService(newService);
        assertDoesNotThrow(() -> controller.setMonthlyWageCountService(newService));
    }

    // ==================== Additional Edge Case Tests ====================

    @Test
    void getMonthlyWageCountListWithAllParametersNull() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(isNull(), isNull(), isNull(),
                isNull(), isNull(), isNull(), isNull()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(
                null, null, null, null, null, null, null);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListWithInvalidDateFormat() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(),
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(
                1, "INVALID_DATE", "INVALID_DATE", 0, "2024-01-01", "2024-01-31", 0);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListCsvWithLargeDataset() throws Exception {
        List<MonthlyWageCountDto> mockList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            mockList.add(createMockMonthlyWageCountDto());
        }
        File mockFile = mock(File.class);

        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(),
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(),
                anyList(), anyInt(), any(HttpServletResponse.class)))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(
                1, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31", 0, response);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListWithNegativeEorId() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(eq(-1), anyString(), anyString(),
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(
                -1, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31", 0);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListWithAllWorkDatesAndAllCheckDates() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(eq(1), isNull(), isNull(),
                eq(1), isNull(), isNull(), eq(1)))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(
                1, null, null, 1, null, null, 1);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListCsvWithAllNullDates() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        File mockFile = mock(File.class);

        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), isNull(), isNull(),
                anyInt(), isNull(), isNull(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(),
                anyList(), anyInt(), any(HttpServletResponse.class)))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(
                1, null, null, 1, null, null, 1, response);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListMultipleConsecutiveCalls() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(),
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        controller.getMonthlyWageCountList(1, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31", 0);
        controller.getMonthlyWageCountList(1, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31", 0);

        verify(monthlyWageCountService, times(2)).getMonthlyWageCountList(
                1, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31", 0);
    }

    @Test
    void getMonthlyWageCountListCsvWithZeroGrossAndCount() throws Exception {
        List<MonthlyWageCountDto> mockList = new ArrayList<>();
        MonthlyWageCountDto dto = new MonthlyWageCountDto();
        dto.setWorkState("CA");
        dto.setMonthToDateGross(BigDecimal.ZERO);
        dto.setMonthToDateCount(0L);
        mockList.add(dto);

        File mockFile = mock(File.class);

        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(),
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(),
                anyList(), anyInt(), any(HttpServletResponse.class)))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(
                1, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31", 0, response);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListWithMaxIntegerEorId() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(eq(Integer.MAX_VALUE), anyString(), anyString(),
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(
                Integer.MAX_VALUE, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31", 0);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListCsvVerifyExcelColumnHeaders() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        File mockFile = mock(File.class);

        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(),
                anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(),
                anyList(), anyInt(), any(HttpServletResponse.class)))
                .thenReturn(mockFile);

        controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-01-31",
                0, "2024-01-01", "2024-01-31", 0, response);

        verify(excelExportService).exportToExcel(
                eq("MonthlyWageCount_"),
                eq("Monthly Wage Count"),
                anyList(),
                anyList(),
                eq(0),
                any(HttpServletResponse.class));
    }

    // ==================== Helper Methods ====================

    private List<MonthlyWageCountDto> createMockMonthlyWageCountList() {
        List<MonthlyWageCountDto> list = new ArrayList<>();
        list.add(createMockMonthlyWageCountDto());
        
        MonthlyWageCountDto dto2 = new MonthlyWageCountDto();
        dto2.setWorkState("NY");
        dto2.setMonthToDateGross(new BigDecimal("75000.00"));
        dto2.setMonthToDateCount(150L);
        list.add(dto2);
        
        return list;
    }

    private MonthlyWageCountDto createMockMonthlyWageCountDto() {
        MonthlyWageCountDto dto = new MonthlyWageCountDto();
        dto.setWorkState("CA");
        dto.setMonthToDateGross(new BigDecimal("50000.00"));
        dto.setMonthToDateCount(100L);
        return dto;
    }
}

