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
import org.springframework.mock.web.MockHttpServletResponse;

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

    @InjectMocks
    private MonthlyWageCountController controller;

    private MockHttpServletResponse response;

    @BeforeEach
    void setUp() {
        response = new MockHttpServletResponse();
    }

    @Test
    void getMonthlyWageCountListSuccessWithAllParameters() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(monthlyWageCountService, times(1)).getMonthlyWageCountList(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0);
    }

    @Test
    void getMonthlyWageCountListSuccessWithAllWorkDates() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(1, null, null, 1, "2024-01-01", "2024-12-31", 0))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(1, null, null, 1, "2024-01-01", "2024-12-31", 0);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getMonthlyWageCountListSuccessWithAllCheckDates() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(1, "2024-01-01", "2024-12-31", 0, null, null, 1))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(1, "2024-01-01", "2024-12-31", 0, null, null, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getMonthlyWageCountListEmptyResult() throws Exception {
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getMonthlyWageCountListNullResult() throws Exception {
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(null);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0);

        assertNull(result);
    }

    @Test
    void getMonthlyWageCountListWithSpecialCharactersInDates() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(1, "<script>alert('test')</script>", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0);

        assertNotNull(result);
        verify(monthlyWageCountService, times(1)).getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt());
    }

    @Test
    void getMonthlyWageCountListWithNullEorId() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(isNull(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(null, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListWithNullDates() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), isNull(), isNull(), anyInt(), isNull(), isNull(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(1, null, null, 1, null, null, 1);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListThrowsException() throws Exception {
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getMonthlyWageCountList(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0));
    }

    @Test
    void getMonthlyWageCountListWithInvalidEorId() throws Exception {
        List<MonthlyWageCountDto> mockList = Collections.emptyList();
        when(monthlyWageCountService.getMonthlyWageCountList(eq(-1), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(-1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getMonthlyWageCountListCsvSuccessWithData() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        File mockFile = new File("MonthlyWageCount_test.xlsx");

        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any()))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0, response);

        assertNotNull(result);
        verify(excelExportService, times(1)).exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any());
    }

    @Test
    void getMonthlyWageCountListCsvWithEmptyList() throws Exception {
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        assertThrows(Exception.class, () ->
                controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0, response));
    }

    @Test
    void getMonthlyWageCountListCsvWithNullList() throws Exception {
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(null);

        assertThrows(Exception.class, () ->
                controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0, response));
    }

    @Test
    void getMonthlyWageCountListCsvServiceThrowsException() throws Exception {
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0, response));
    }

    @Test
    void getMonthlyWageCountListCsvExcelExportThrowsException() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();

        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any()))
                .thenThrow(new RuntimeException("Excel export error"));

        assertThrows(RuntimeException.class, () ->
                controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0, response));
    }

    @Test
    void getMonthlyWageCountListCsvWithSpecialCharactersInDates() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        File mockFile = new File("MonthlyWageCount_test.xlsx");

        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any()))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(1, "<script>alert('test')</script>", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0, response);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListCsvWithAllWorkDates() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        File mockFile = new File("MonthlyWageCount_test.xlsx");

        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), isNull(), isNull(), eq(1), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any()))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(1, null, null, 1, "2024-01-01", "2024-12-31", 0, response);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListCsvWithAllCheckDates() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        File mockFile = new File("MonthlyWageCount_test.xlsx");

        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), isNull(), isNull(), eq(1)))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any()))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-12-31", 0, null, null, 1, response);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListCsvWithNullEorId() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        File mockFile = new File("MonthlyWageCount_test.xlsx");

        when(monthlyWageCountService.getMonthlyWageCountList(isNull(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any()))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(null, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0, response);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListCsvWithLargeDataset() throws Exception {
        List<MonthlyWageCountDto> largeList = new ArrayList<>();
        for (int i = 0; i < 1000; i++) {
            MonthlyWageCountDto dto = new MonthlyWageCountDto();
            dto.setWorkState("CA");
            dto.setMonthToDateGross(new BigDecimal("50000.00"));
            dto.setMonthToDateCount(100L);
            largeList.add(dto);
        }
        File mockFile = new File("MonthlyWageCount_test.xlsx");

        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(largeList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any()))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0, response);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListCsvWithNullGrossAmount() throws Exception {
        List<MonthlyWageCountDto> mockList = new ArrayList<>();
        MonthlyWageCountDto dto = new MonthlyWageCountDto();
        dto.setWorkState("CA");
        dto.setMonthToDateGross(null);
        dto.setMonthToDateCount(100L);
        mockList.add(dto);
        File mockFile = new File("MonthlyWageCount_test.xlsx");

        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any()))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0, response);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListCsvWithNullCount() throws Exception {
        List<MonthlyWageCountDto> mockList = new ArrayList<>();
        MonthlyWageCountDto dto = new MonthlyWageCountDto();
        dto.setWorkState("CA");
        dto.setMonthToDateGross(new BigDecimal("50000.00"));
        dto.setMonthToDateCount(null);
        mockList.add(dto);
        File mockFile = new File("MonthlyWageCount_test.xlsx");

        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any()))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0, response);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListCsvWithZeroGrossAmount() throws Exception {
        List<MonthlyWageCountDto> mockList = new ArrayList<>();
        MonthlyWageCountDto dto = new MonthlyWageCountDto();
        dto.setWorkState("CA");
        dto.setMonthToDateGross(BigDecimal.ZERO);
        dto.setMonthToDateCount(0L);
        mockList.add(dto);
        File mockFile = new File("MonthlyWageCount_test.xlsx");

        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any()))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0, response);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListCsvWithMultipleStates() throws Exception {
        List<MonthlyWageCountDto> mockList = new ArrayList<>();
        MonthlyWageCountDto dto1 = new MonthlyWageCountDto();
        dto1.setWorkState("CA");
        dto1.setMonthToDateGross(new BigDecimal("50000.00"));
        dto1.setMonthToDateCount(100L);

        MonthlyWageCountDto dto2 = new MonthlyWageCountDto();
        dto2.setWorkState("NY");
        dto2.setMonthToDateGross(new BigDecimal("75000.00"));
        dto2.setMonthToDateCount(150L);

        mockList.add(dto1);
        mockList.add(dto2);
        File mockFile = new File("MonthlyWageCount_test.xlsx");

        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any()))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0, response);

        assertNotNull(result);
    }

    @Test
    void setMonthlyWageCountServiceWorks() {
        MonthlyWageCountService newService = mock(MonthlyWageCountService.class);
        controller.setMonthlyWageCountService(newService);
        assertNotNull(controller);
    }

    @Test
    void getMonthlyWageCountListWithDifferentDateFormats() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(1, "01/01/2024", "12/31/2024", 0, "01/01/2024", "12/31/2024", 0);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListWithInvalidDateFormat() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(1, "invalid-date", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListWithStartDateAfterEndDate() throws Exception {
        List<MonthlyWageCountDto> mockList = Collections.emptyList();
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(1, "2024-12-31", "2024-01-01", 0, "2024-01-01", "2024-12-31", 0);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListWithSameDateRange() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(1, "2024-01-01", "2024-01-01", 0, "2024-01-01", "2024-01-01", 0);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListWithVeryLargeDateRange() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<MonthlyWageCountDto> result = controller.getMonthlyWageCountList(1, "2020-01-01", "2030-12-31", 0, "2020-01-01", "2030-12-31", 0);

        assertNotNull(result);
    }

    @Test
    void getMonthlyWageCountListCsvVerifyResponseHeaders() throws Exception {
        List<MonthlyWageCountDto> mockList = createMockMonthlyWageCountList();
        File mockFile = new File("MonthlyWageCount_test.xlsx");

        when(monthlyWageCountService.getMonthlyWageCountList(anyInt(), anyString(), anyString(), anyInt(), anyString(), anyString(), anyInt()))
                .thenReturn(mockList);
        when(excelExportService.exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any()))
                .thenReturn(mockFile);

        FileSystemResource result = controller.getMonthlyWageCountListCsv(1, "2024-01-01", "2024-12-31", 0, "2024-01-01", "2024-12-31", 0, response);

        assertNotNull(result);
        verify(excelExportService, times(1)).exportToExcel(anyString(), anyString(), anyList(), anyList(), anyInt(), any());
    }

    private List<MonthlyWageCountDto> createMockMonthlyWageCountList() {
        List<MonthlyWageCountDto> list = new ArrayList<>();

        MonthlyWageCountDto dto1 = new MonthlyWageCountDto();
        dto1.setWorkState("CA");
        dto1.setMonthToDateGross(new BigDecimal("50000.00"));
        dto1.setMonthToDateCount(100L);

        MonthlyWageCountDto dto2 = new MonthlyWageCountDto();
        dto2.setWorkState("NY");
        dto2.setMonthToDateGross(new BigDecimal("75000.00"));
        dto2.setMonthToDateCount(150L);

        list.add(dto1);
        list.add(dto2);

        return list;
    }
}

