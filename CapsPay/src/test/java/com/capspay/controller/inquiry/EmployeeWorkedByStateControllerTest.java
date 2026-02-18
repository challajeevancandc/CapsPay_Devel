package com.capspay.controller.inquiry;

import com.capspay.dto.inquiry.EmployeeWorkedByStateDto;
import com.capspay.service.inquiry.EmployeeWorkedByStateService;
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
class EmployeeWorkedByStateControllerTest {

    @Mock
    private EmployeeWorkedByStateService employeeWorkedByStateService;

    @Mock
    private ExcelExportService excelExportService;

    @InjectMocks
    private EmployeeWorkedByStateController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getEmployeeWorkedByStateListSuccess() throws Exception {
        List<EmployeeWorkedByStateDto> mockList = createMockEmployeeWorkedByStateList();
        when(employeeWorkedByStateService.getEmployeeWorkedByStateList(any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(mockList);

        ResponseList<EmployeeWorkedByStateDto> result = controller.getEmployeeWorkedByStateList(
                1, 1, "CA", 0, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31",
                "col", "asc", 0, 1, 0, 10);

        assertNotNull(result);
        assertTrue(result.getSuccess());
        verify(employeeWorkedByStateService, times(1)).getEmployeeWorkedByStateList(
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any());
    }

    @Test
    void getEmployeeWorkedByStateListWithNullParameters() throws Exception {
        List<EmployeeWorkedByStateDto> mockList = createMockEmployeeWorkedByStateList();
        when(employeeWorkedByStateService.getEmployeeWorkedByStateList(any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(mockList);

        ResponseList<EmployeeWorkedByStateDto> result = controller.getEmployeeWorkedByStateList(
                null, null, null, null, null, null, null, null, null, null, null, null, null, 0, 10);

        assertNotNull(result);
        assertTrue(result.getSuccess());
    }

    @Test
    void getEmployeeWorkedByStateListThrowsException() throws Exception {
        when(employeeWorkedByStateService.getEmployeeWorkedByStateList(any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getEmployeeWorkedByStateList(
                1, 1, "CA", 0, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31",
                "col", "asc", 0, 1, 0, 10));
    }

    @Test
    void getEmployeeWorkedByStateListWithEmptyResult() throws Exception {
        List<EmployeeWorkedByStateDto> emptyList = new ArrayList<>();
        EmployeeWorkedByStateDto totalDto = new EmployeeWorkedByStateDto();
        totalDto.setOffsetRecordsCount(0);
        emptyList.add(totalDto);

        when(employeeWorkedByStateService.getEmployeeWorkedByStateList(any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(emptyList);

        ResponseList<EmployeeWorkedByStateDto> result = controller.getEmployeeWorkedByStateList(
                1, 1, "CA", 0, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31",
                "col", "asc", 0, 1, 0, 10);

        assertNotNull(result);
        assertEquals(0, result.getTotal());
    }

    @Test
    void getEmployeeWorkedByStateListWithAllCheckDates() throws Exception {
        List<EmployeeWorkedByStateDto> mockList = createMockEmployeeWorkedByStateList();
        when(employeeWorkedByStateService.getEmployeeWorkedByStateList(anyInt(), anyInt(), anyString(), eq(1),
                any(), any(), anyInt(), anyString(), anyString(), anyString(), anyString(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<EmployeeWorkedByStateDto> result = controller.getEmployeeWorkedByStateList(
                1, 1, "CA", 1, null, null, 0, "2024-01-01", "2024-01-31", "col", "asc", 0, 1, 0, 10);

        assertNotNull(result);
        verify(employeeWorkedByStateService, times(1)).getEmployeeWorkedByStateList(
                anyInt(), anyInt(), anyString(), eq(1), any(), any(), anyInt(), anyString(), anyString(),
                anyString(), anyString(), anyInt(), anyInt(), anyInt(), anyInt());
    }

    private List<EmployeeWorkedByStateDto> createMockEmployeeWorkedByStateList() {
        List<EmployeeWorkedByStateDto> list = new ArrayList<>();

        EmployeeWorkedByStateDto dto1 = new EmployeeWorkedByStateDto();
        dto1.setOffsetRecordsCount(2);
        list.add(dto1);

        EmployeeWorkedByStateDto dto2 = new EmployeeWorkedByStateDto();
        dto2.setOffsetRecordsCount(2);
        list.add(dto2);

        EmployeeWorkedByStateDto totalDto = new EmployeeWorkedByStateDto();
        totalDto.setOffsetRecordsCount(2);
        list.add(totalDto);

        return list;
    }
}

