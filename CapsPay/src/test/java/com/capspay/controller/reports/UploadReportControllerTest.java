package com.capspay.controller.reports;

import com.capspay.dto.combo.ReportsComboDto;
import com.capspay.dto.reports.UploadReportDto;
import com.capspay.service.reports.UploadReportService;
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
class UploadReportControllerTest {

    @Mock
    private UploadReportService uploadreportService;

    @InjectMocks
    private UploadReportController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void saveOrUpateUploadReportSuccess() throws Exception {
        UploadReportDto dto = createMockUploadReportDto();
        when(uploadreportService.saveOrUpateUploadReport(any(UploadReportDto.class)))
                .thenReturn(dto);

        UploadReportDto result = controller.saveOrUpateUploadReport(dto);

        assertNotNull(result);
        verify(uploadreportService, times(1)).saveOrUpateUploadReport(any(UploadReportDto.class));
    }

    @Test
    void saveOrUpateUploadReportThrowsException() throws Exception {
        UploadReportDto dto = createMockUploadReportDto();
        when(uploadreportService.saveOrUpateUploadReport(any(UploadReportDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpateUploadReport(dto));
    }

    @Test
    void getUploadReportListSuccess() throws Exception {
        List<UploadReportDto> mockList = createMockUploadReportList();
        when(uploadreportService.getUploadReportList())
                .thenReturn(mockList);

        List<UploadReportDto> result = controller.getUploadReportList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(uploadreportService, times(1)).getUploadReportList();
    }

    @Test
    void getUploadReportListEmptyResult() throws Exception {
        when(uploadreportService.getUploadReportList())
                .thenReturn(Collections.emptyList());

        List<UploadReportDto> result = controller.getUploadReportList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getUploadReportListThrowsException() throws Exception {
        when(uploadreportService.getUploadReportList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getUploadReportList());
    }

    @Test
    void getReportComboListSuccess() throws Exception {
        List<ReportsComboDto> mockList = createMockReportsComboList();
        when(uploadreportService.getReportComboList())
                .thenReturn(mockList);

        List<ReportsComboDto> result = controller.getReportComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(uploadreportService, times(1)).getReportComboList();
    }

    @Test
    void getReportComboListEmptyResult() throws Exception {
        when(uploadreportService.getReportComboList())
                .thenReturn(Collections.emptyList());

        List<ReportsComboDto> result = controller.getReportComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getReportComboListThrowsException() throws Exception {
        when(uploadreportService.getReportComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getReportComboList());
    }

    @Test
    void setUploadreportServiceTest() {
        UploadReportService newService = mock(UploadReportService.class);
        controller.setUploadreportService(newService);
        assertDoesNotThrow(() -> controller.setUploadreportService(newService));
    }

    @Test
    void saveOrUpateUploadReportReturnsNull() throws Exception {
        UploadReportDto dto = createMockUploadReportDto();
        when(uploadreportService.saveOrUpateUploadReport(any(UploadReportDto.class)))
                .thenReturn(null);

        UploadReportDto result = controller.saveOrUpateUploadReport(dto);

        assertNull(result);
    }

    @Test
    void getUploadReportListReturnsNull() throws Exception {
        when(uploadreportService.getUploadReportList())
                .thenReturn(null);

        List<UploadReportDto> result = controller.getUploadReportList();

        assertNull(result);
    }

    @Test
    void getReportComboListReturnsNull() throws Exception {
        when(uploadreportService.getReportComboList())
                .thenReturn(null);

        List<ReportsComboDto> result = controller.getReportComboList();

        assertNull(result);
    }

    @Test
    void saveOrUpateUploadReportMultipleCalls() throws Exception {
        UploadReportDto dto = createMockUploadReportDto();
        when(uploadreportService.saveOrUpateUploadReport(any(UploadReportDto.class)))
                .thenReturn(dto);

        controller.saveOrUpateUploadReport(dto);
        controller.saveOrUpateUploadReport(dto);

        verify(uploadreportService, times(2)).saveOrUpateUploadReport(any(UploadReportDto.class));
    }

    @Test
    void getUploadReportListMultipleCalls() throws Exception {
        List<UploadReportDto> mockList = createMockUploadReportList();
        when(uploadreportService.getUploadReportList())
                .thenReturn(mockList);

        controller.getUploadReportList();
        controller.getUploadReportList();

        verify(uploadreportService, times(2)).getUploadReportList();
    }

    @Test
    void getReportComboListMultipleCalls() throws Exception {
        List<ReportsComboDto> mockList = createMockReportsComboList();
        when(uploadreportService.getReportComboList())
                .thenReturn(mockList);

        controller.getReportComboList();
        controller.getReportComboList();

        verify(uploadreportService, times(2)).getReportComboList();
    }

    @Test
    void setUploadreportServiceWithNull() {
        assertDoesNotThrow(() -> controller.setUploadreportService(null));
    }

    @Test
    void saveOrUpateUploadReportThrowsNullPointerException() throws Exception {
        UploadReportDto dto = createMockUploadReportDto();
        when(uploadreportService.saveOrUpateUploadReport(any(UploadReportDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpateUploadReport(dto));
    }

    @Test
    void getUploadReportListThrowsNullPointerException() throws Exception {
        when(uploadreportService.getUploadReportList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getUploadReportList());
    }

    @Test
    void getReportComboListThrowsNullPointerException() throws Exception {
        when(uploadreportService.getReportComboList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getReportComboList());
    }

    @Test
    void getUploadReportListWithSingleItem() throws Exception {
        List<UploadReportDto> singleList = new ArrayList<>();
        UploadReportDto dto = new UploadReportDto();
        singleList.add(dto);

        when(uploadreportService.getUploadReportList())
                .thenReturn(singleList);

        List<UploadReportDto> result = controller.getUploadReportList();

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void getReportComboListWithSingleItem() throws Exception {
        List<ReportsComboDto> singleList = new ArrayList<>();
        ReportsComboDto dto = new ReportsComboDto();
        singleList.add(dto);

        when(uploadreportService.getReportComboList())
                .thenReturn(singleList);

        List<ReportsComboDto> result = controller.getReportComboList();

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpateUploadReportServiceFailureOnSecondCall() throws Exception {
        UploadReportDto dto = createMockUploadReportDto();
        when(uploadreportService.saveOrUpateUploadReport(any(UploadReportDto.class)))
                .thenReturn(dto)
                .thenThrow(new RuntimeException("Service failure"));

        UploadReportDto result = controller.saveOrUpateUploadReport(dto);
        assertNotNull(result);

        assertThrows(RuntimeException.class, () -> controller.saveOrUpateUploadReport(dto));
    }

    @Test
    void getUploadReportListServiceFailureOnSecondCall() throws Exception {
        List<UploadReportDto> mockList = createMockUploadReportList();
        when(uploadreportService.getUploadReportList())
                .thenReturn(mockList)
                .thenThrow(new RuntimeException("Service failure"));

        List<UploadReportDto> result = controller.getUploadReportList();
        assertNotNull(result);

        assertThrows(RuntimeException.class, () -> controller.getUploadReportList());
    }

    @Test
    void getReportComboListServiceFailureOnSecondCall() throws Exception {
        List<ReportsComboDto> mockList = createMockReportsComboList();
        when(uploadreportService.getReportComboList())
                .thenReturn(mockList)
                .thenThrow(new RuntimeException("Service failure"));

        List<ReportsComboDto> result = controller.getReportComboList();
        assertNotNull(result);

        assertThrows(RuntimeException.class, () -> controller.getReportComboList());
    }

    @Test
    void saveOrUpateUploadReportWithNullDto() throws Exception {
        when(uploadreportService.saveOrUpateUploadReport(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpateUploadReport(null));
    }

    @Test
    void getUploadReportListThrowsIllegalArgumentException() throws Exception {
        when(uploadreportService.getUploadReportList())
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getUploadReportList());
    }

    @Test
    void getReportComboListThrowsIllegalArgumentException() throws Exception {
        when(uploadreportService.getReportComboList())
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getReportComboList());
    }

    private UploadReportDto createMockUploadReportDto() {
        UploadReportDto dto = new UploadReportDto();
        return dto;
    }

    private List<UploadReportDto> createMockUploadReportList() {
        List<UploadReportDto> list = new ArrayList<>();
        UploadReportDto dto1 = new UploadReportDto();
        list.add(dto1);

        UploadReportDto dto2 = new UploadReportDto();
        list.add(dto2);

        return list;
    }

    private List<ReportsComboDto> createMockReportsComboList() {
        List<ReportsComboDto> list = new ArrayList<>();
        ReportsComboDto dto1 = new ReportsComboDto();
        list.add(dto1);

        ReportsComboDto dto2 = new ReportsComboDto();
        list.add(dto2);

        return list;
    }
}
