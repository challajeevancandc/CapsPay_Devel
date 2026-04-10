package com.capspay.controller.inquiry;

import com.capspay.dto.inquiry.EmployeeCheckDto;
import com.capspay.service.inquiry.EmployeeCheckService;
import com.capspay.utils.ExcelExportService;
import com.capspay.utils.ResponseList;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class EmployeeCheckControllerTest {

    @Mock
    private EmployeeCheckService employeeCheckService;

    @Mock
    private ExcelExportService excelExportService;

    @InjectMocks
    private EmployeeCheckController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getEmployeeCheckListSuccess() throws Exception {
        List<EmployeeCheckDto> mockList = createMockEmployeeCheckList();
        when(employeeCheckService.getEmployeeCheckList(any(), any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(mockList);

        ResponseList<EmployeeCheckDto> result = controller.getEmployeeCheckList(
                1, 1, "CHK001", 0, "2024-01-01", "2024-01-31", 2024, "Q1", "PAID", "col", "asc", 0, 10);

        assertNotNull(result);
        assertTrue(result.getSuccess());
        verify(employeeCheckService, times(1)).getEmployeeCheckList(
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any());
    }

    @Test
    void getEmployeeCheckListWithNullParameters() throws Exception {
        List<EmployeeCheckDto> mockList = createMockEmployeeCheckList();
        when(employeeCheckService.getEmployeeCheckList(any(), any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(mockList);

        ResponseList<EmployeeCheckDto> result = controller.getEmployeeCheckList(
                null, null, null, null, null, null, null, null, null, null, null, 0, 10);

        assertNotNull(result);
        assertTrue(result.getSuccess());
    }

    @Test
    void getEmployeeCheckListThrowsException() throws Exception {
        when(employeeCheckService.getEmployeeCheckList(any(), any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getEmployeeCheckList(
                1, 1, "CHK001", 0, "2024-01-01", "2024-01-31", 2024, "Q1", "PAID", "col", "asc", 0, 10));
    }

    @Test
    void getEmployeeCheckListWithEmptyResult() throws Exception {
        List<EmployeeCheckDto> emptyList = new ArrayList<>();
        EmployeeCheckDto totalDto = new EmployeeCheckDto();
        totalDto.setOffsetRecordsCount(0);
        emptyList.add(totalDto);

        when(employeeCheckService.getEmployeeCheckList(any(), any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(emptyList);

        ResponseList<EmployeeCheckDto> result = controller.getEmployeeCheckList(
                1, 1, "CHK001", 0, "2024-01-01", "2024-01-31", 2024, "Q1", "PAID", "col", "asc", 0, 10);

        assertNotNull(result);
        assertEquals(0, result.getTotal());
    }

    @Test
    void getEmployeeCheckListWithAllCheckDates() throws Exception {
        List<EmployeeCheckDto> mockList = createMockEmployeeCheckList();
        when(employeeCheckService.getEmployeeCheckList(anyInt(), anyInt(), anyString(), eq(1),
                any(), any(), anyInt(), anyString(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<EmployeeCheckDto> result = controller.getEmployeeCheckList(
                1, 1, "CHK001", 1, null, null, 2024, "Q1", "PAID", "col", "asc", 0, 10);

        assertNotNull(result);
        verify(employeeCheckService, times(1)).getEmployeeCheckList(
                anyInt(), anyInt(), anyString(), eq(1), any(), any(), anyInt(),
                anyString(), anyString(), anyString(), anyString(), anyInt(), anyInt());
    }

    private List<EmployeeCheckDto> createMockEmployeeCheckList() {
        List<EmployeeCheckDto> list = new ArrayList<>();

        EmployeeCheckDto dto1 = new EmployeeCheckDto();
        dto1.setOffsetRecordsCount(2);
        list.add(dto1);

        EmployeeCheckDto dto2 = new EmployeeCheckDto();
        dto2.setOffsetRecordsCount(2);
        list.add(dto2);

        EmployeeCheckDto totalDto = new EmployeeCheckDto();
        totalDto.setOffsetRecordsCount(2);
        list.add(totalDto);

        return list;
    }
}

