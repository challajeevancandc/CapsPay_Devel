package com.capspay.controller.inquiry;

import com.capspay.dto.batch.OccupationcodeComboDto;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.inquiry.ClientInquiryDto;
import com.capspay.dto.inquiry.EmployeeBatchInquiryDto;
import com.capspay.dto.inquiry.EmployeeInquiryDto;
import com.capspay.dto.inquiry.PayTypeComboDto;
import com.capspay.dto.inquiry.ProjectInquiryDto;
import com.capspay.service.inquiry.EmployeeInquiryService;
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
class EmployeeInquiryControllerTest {

    @Mock
    private EmployeeInquiryService employeeInquiryService;

    @Mock
    private ExcelExportService excelExportService;

    @InjectMocks
    private EmployeeInquiryController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getEmployeeInquiryListSuccess() throws Exception {
        List<EmployeeInquiryDto> mockList = createMockEmployeeInquiryList();
        when(employeeInquiryService.getEmployeeInquiryList(any(), any(), any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(),
                any(), any(), any(), any()))
                .thenReturn(mockList);

        ResponseList<EmployeeInquiryDto> result = controller.getEmployeeInquiryList(
                1, 1, 1, 1, "OCC001", 1, 1L, "V001", "C001", 0, "2024-01-01", "2024-01-31",
                0, "2024-01-01", "2024-01-31", 0, 0, 0, "col", "asc", 10, "BATCH", 0, 0);

        assertNotNull(result);
        assertTrue(result.getSuccess());
        verify(employeeInquiryService, times(1)).getEmployeeInquiryList(
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any());
    }

    @Test
    void getClientListOfEmployeeSuccess() throws Exception {
        List<ClientInquiryDto> mockList = createMockClientInquiryList();
        when(employeeInquiryService.getClientListOfEmployee(anyInt()))
                .thenReturn(mockList);

        List<ClientInquiryDto> result = controller.getClientListOfEmployee(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(employeeInquiryService, times(1)).getClientListOfEmployee(anyInt());
    }

    @Test
    void getProjectListOfEmployeeSuccess() throws Exception {
        List<ProjectInquiryDto> mockList = createMockProjectInquiryList();
        when(employeeInquiryService.getProjectListOfEmployee(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<ProjectInquiryDto> result = controller.getProjectListOfEmployee(1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(employeeInquiryService, times(1)).getProjectListOfEmployee(anyInt(), anyInt());
    }

    @Test
    void getBatchListOfEmployeeSuccess() throws Exception {
        List<EmployeeBatchInquiryDto> mockList = createMockEmployeeBatchInquiryList();
        when(employeeInquiryService.getBatchListOfEmployee(anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<EmployeeBatchInquiryDto> result = controller.getBatchListOfEmployee(1, 1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(employeeInquiryService, times(1)).getBatchListOfEmployee(anyInt(), anyInt(), anyInt());
    }

    @Test
    void getUnionComboDetailsSuccess() throws Exception {
        List<UnionComboDto> mockList = createMockUnionComboList();
        when(employeeInquiryService.getUnionComboDetails(anyString(), anyInt()))
                .thenReturn(mockList);

        List<UnionComboDto> result = controller.getUnionComboDetails("CONTRACT_TYPE", 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(employeeInquiryService, times(1)).getUnionComboDetails(anyString(), anyInt());
    }

    @Test
    void getEmployeeInquiryListThrowsException() throws Exception {
        when(employeeInquiryService.getEmployeeInquiryList(any(), any(), any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(),
                any(), any(), any(), any()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getEmployeeInquiryList(
                1, 1, 1, 1, "OCC001", 1, 1L, "V001", "C001", 0, "2024-01-01", "2024-01-31",
                0, "2024-01-01", "2024-01-31", 0, 0, 0, "col", "asc", 10, "BATCH", 0, 0));
    }

    private List<EmployeeInquiryDto> createMockEmployeeInquiryList() {
        List<EmployeeInquiryDto> list = new ArrayList<>();

        EmployeeInquiryDto dto1 = new EmployeeInquiryDto();
        dto1.setOffsetRecordsCount(2);
        list.add(dto1);

        EmployeeInquiryDto dto2 = new EmployeeInquiryDto();
        dto2.setOffsetRecordsCount(2);
        list.add(dto2);

        EmployeeInquiryDto totalDto = new EmployeeInquiryDto();
        totalDto.setOffsetRecordsCount(2);
        list.add(totalDto);

        return list;
    }

    private List<ClientInquiryDto> createMockClientInquiryList() {
        List<ClientInquiryDto> list = new ArrayList<>();
        list.add(new ClientInquiryDto());
        list.add(new ClientInquiryDto());
        return list;
    }

    private List<ProjectInquiryDto> createMockProjectInquiryList() {
        List<ProjectInquiryDto> list = new ArrayList<>();
        list.add(new ProjectInquiryDto());
        list.add(new ProjectInquiryDto());
        return list;
    }

    private List<EmployeeBatchInquiryDto> createMockEmployeeBatchInquiryList() {
        List<EmployeeBatchInquiryDto> list = new ArrayList<>();
        list.add(new EmployeeBatchInquiryDto());
        list.add(new EmployeeBatchInquiryDto());
        return list;
    }

    private List<UnionComboDto> createMockUnionComboList() {
        List<UnionComboDto> list = new ArrayList<>();
        list.add(new UnionComboDto());
        list.add(new UnionComboDto());
        return list;
    }
}

