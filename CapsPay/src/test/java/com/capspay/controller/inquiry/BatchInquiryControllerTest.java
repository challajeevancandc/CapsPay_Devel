package com.capspay.controller.inquiry;

import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.inquiry.BatchInquiryDto;
import com.capspay.service.inquiry.BatchInquiryService;
import com.capspay.utils.ExcelExportService;
import com.capspay.utils.ResponseList;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class BatchInquiryControllerTest {

    @Mock
    private BatchInquiryService batchInquiryService;

    @Mock
    private ExcelExportService excelExportService;

    @InjectMocks
    private BatchInquiryController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getBatchInquiryListSuccess() throws Exception {
        List<BatchInquiryDto> mockList = createMockBatchInquiryList();
        when(batchInquiryService.getBatchInquiryList(any(), any(), any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(mockList);

        ResponseList<BatchInquiryDto> result = controller.getBatchInquiryList(
                1, 1, 1, "OPEN", "INV001", 1, 0, "2024-01-01", "2024-01-31",
                0, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31",
                "col", "asc", 0, 10);

        assertNotNull(result);
        assertTrue(result.getSuccess());
        verify(batchInquiryService, times(1)).getBatchInquiryList(
                any(), any(), any(), any(), any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any());
    }

    @Test
    void getBatchInquiryListWithNullParameters() throws Exception {
        List<BatchInquiryDto> mockList = createMockBatchInquiryList();
        when(batchInquiryService.getBatchInquiryList(any(), any(), any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(mockList);

        ResponseList<BatchInquiryDto> result = controller.getBatchInquiryList(
                null, null, null, null, null, null, null, null, null,
                null, null, null, null, null, null, null, null, 0, 10);

        assertNotNull(result);
        assertTrue(result.getSuccess());
    }

    @Test
    void getBatchInquiryListThrowsException() throws Exception {
        when(batchInquiryService.getBatchInquiryList(any(), any(), any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getBatchInquiryList(
                1, 1, 1, "OPEN", "INV001", 1, 0, "2024-01-01", "2024-01-31",
                0, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31",
                "col", "asc", 0, 10));
    }

    @Test
    void getProjectComboListByClientIdSuccess() throws Exception {
        List<ProjectHeaderComboDto> mockList = createMockProjectHeaderComboList();
        when(batchInquiryService.getProjectComboListByClientId(anyInt()))
                .thenReturn(mockList);

        List<ProjectHeaderComboDto> result = controller.getProjectComboListByClientId(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(batchInquiryService, times(1)).getProjectComboListByClientId(anyInt());
    }

    @Test
    void getProjectComboListByClientIdEmptyResult() throws Exception {
        when(batchInquiryService.getProjectComboListByClientId(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ProjectHeaderComboDto> result = controller.getProjectComboListByClientId(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getProjectComboListByClientIdThrowsException() throws Exception {
        when(batchInquiryService.getProjectComboListByClientId(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getProjectComboListByClientId(1));
    }

    @Test
    void getBatchInquiryListWithEmptyResult() throws Exception {
        List<BatchInquiryDto> emptyList = new ArrayList<>();
        BatchInquiryDto totalDto = new BatchInquiryDto();
        totalDto.setOffsetRecordsCount(0);
        emptyList.add(totalDto);

        when(batchInquiryService.getBatchInquiryList(any(), any(), any(), any(), any(), any(), any(),
                any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any(), any()))
                .thenReturn(emptyList);

        ResponseList<BatchInquiryDto> result = controller.getBatchInquiryList(
                1, 1, 1, "OPEN", "INV001", 1, 0, "2024-01-01", "2024-01-31",
                0, "2024-01-01", "2024-01-31", 0, "2024-01-01", "2024-01-31",
                "col", "asc", 0, 10);

        assertNotNull(result);
        assertEquals(0, result.getTotal());
    }

    private List<BatchInquiryDto> createMockBatchInquiryList() {
        List<BatchInquiryDto> list = new ArrayList<>();

        BatchInquiryDto dto1 = new BatchInquiryDto();
        dto1.setOffsetRecordsCount(2);
        list.add(dto1);

        BatchInquiryDto dto2 = new BatchInquiryDto();
        dto2.setOffsetRecordsCount(2);
        list.add(dto2);

        // Last element with total count
        BatchInquiryDto totalDto = new BatchInquiryDto();
        totalDto.setOffsetRecordsCount(2);
        list.add(totalDto);

        return list;
    }

    private List<ProjectHeaderComboDto> createMockProjectHeaderComboList() {
        List<ProjectHeaderComboDto> list = new ArrayList<>();

        ProjectHeaderComboDto dto1 = new ProjectHeaderComboDto();
        list.add(dto1);

        ProjectHeaderComboDto dto2 = new ProjectHeaderComboDto();
        list.add(dto2);

        return list;
    }
}

