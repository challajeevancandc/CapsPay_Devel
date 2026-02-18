package com.capspay.controller.reports;

import com.capspay.dto.combo.ReportsComboDto;
import com.capspay.dto.reports.ReportGroupDetailDto;
import com.capspay.service.reports.ReportGroupDetailService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigInteger;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ReportGroupDetailControllerTest {

    @Mock
    private ReportGroupDetailService reportGroupDetailService;

    @InjectMocks
    private ReportGroupDetailController controller;

    @BeforeEach
    void setUp() {
        controller = new ReportGroupDetailController();
        controller.setReportGroupDetailService(reportGroupDetailService);
    }

    @Test
    void getReportComboListSuccess() throws Exception {
        List<ReportsComboDto> mockList = createMockReportsComboList();
        when(reportGroupDetailService.getReportComboList())
                .thenReturn(mockList);

        List<ReportsComboDto> result = controller.getReportComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(reportGroupDetailService, times(1)).getReportComboList();
    }

    @Test
    void getReportComboListReturnsEmpty() throws Exception {
        when(reportGroupDetailService.getReportComboList())
                .thenReturn(Collections.emptyList());

        List<ReportsComboDto> result = controller.getReportComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getReportComboListThrowsException() throws Exception {
        when(reportGroupDetailService.getReportComboList())
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () ->
                controller.getReportComboList());
    }

    @Test
    void getReportGroupDetailListSuccess() throws Exception {
        List<ReportGroupDetailDto> mockList = createMockReportGroupDetailList();
        when(reportGroupDetailService.getReportGroupDetailList(anyInt()))
                .thenReturn(mockList);

        List<ReportGroupDetailDto> result = controller.getReportGroupDetailList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(reportGroupDetailService, times(1)).getReportGroupDetailList(1);
    }

    @Test
    void getReportGroupDetailListWithNullId() throws Exception {
        List<ReportGroupDetailDto> mockList = createMockReportGroupDetailList();
        when(reportGroupDetailService.getReportGroupDetailList(isNull()))
                .thenReturn(mockList);

        List<ReportGroupDetailDto> result = controller.getReportGroupDetailList(null);

        assertNotNull(result);
        verify(reportGroupDetailService).getReportGroupDetailList(isNull());
    }

    @Test
    void getReportGroupDetailListReturnsEmpty() throws Exception {
        when(reportGroupDetailService.getReportGroupDetailList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ReportGroupDetailDto> result = controller.getReportGroupDetailList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getReportGroupDetailListThrowsException() throws Exception {
        when(reportGroupDetailService.getReportGroupDetailList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () ->
                controller.getReportGroupDetailList(1));
    }

    @Test
    void saveOrUpateReportGroupDetailSuccess() throws Exception {
        ReportGroupDetailDto inputDto = createMockReportGroupDetailDto();
        ReportGroupDetailDto savedDto = createMockReportGroupDetailDto();
        savedDto.setReportGroupDetailId(1);

        when(reportGroupDetailService.saveOrUpateReportGroupDetail(any(ReportGroupDetailDto.class)))
                .thenReturn(savedDto);

        ReportGroupDetailDto result = controller.saveOrUpateReportGroupDetail(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getReportGroupDetailId());
        verify(reportGroupDetailService, times(1)).saveOrUpateReportGroupDetail(any(ReportGroupDetailDto.class));
    }

    @Test
    void saveOrUpateReportGroupDetailWithNewRecord() throws Exception {
        ReportGroupDetailDto inputDto = createMockReportGroupDetailDto();
        inputDto.setReportGroupDetailId(null);

        when(reportGroupDetailService.saveOrUpateReportGroupDetail(any(ReportGroupDetailDto.class)))
                .thenReturn(inputDto);

        ReportGroupDetailDto result = controller.saveOrUpateReportGroupDetail(inputDto);

        assertNotNull(result);
        verify(reportGroupDetailService).saveOrUpateReportGroupDetail(any(ReportGroupDetailDto.class));
    }

    @Test
    void saveOrUpateReportGroupDetailThrowsException() throws Exception {
        ReportGroupDetailDto inputDto = createMockReportGroupDetailDto();
        when(reportGroupDetailService.saveOrUpateReportGroupDetail(any(ReportGroupDetailDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(Exception.class, () ->
                controller.saveOrUpateReportGroupDetail(inputDto));
    }

    @Test
    void getReportComboListMultipleCalls() throws Exception {
        List<ReportsComboDto> mockList = createMockReportsComboList();
        when(reportGroupDetailService.getReportComboList())
                .thenReturn(mockList);

        controller.getReportComboList();
        controller.getReportComboList();
        controller.getReportComboList();

        verify(reportGroupDetailService, times(3)).getReportComboList();
    }

    @Test
    void getReportGroupDetailListMultipleCalls() throws Exception {
        List<ReportGroupDetailDto> mockList = createMockReportGroupDetailList();
        when(reportGroupDetailService.getReportGroupDetailList(anyInt()))
                .thenReturn(mockList);

        controller.getReportGroupDetailList(1);
        controller.getReportGroupDetailList(2);
        controller.getReportGroupDetailList(3);

        verify(reportGroupDetailService, times(3)).getReportGroupDetailList(anyInt());
    }

    @Test
    void saveOrUpateReportGroupDetailWithNullValues() throws Exception {
        ReportGroupDetailDto inputDto = new ReportGroupDetailDto();
        when(reportGroupDetailService.saveOrUpateReportGroupDetail(any(ReportGroupDetailDto.class)))
                .thenReturn(inputDto);

        ReportGroupDetailDto result = controller.saveOrUpateReportGroupDetail(inputDto);

        assertNotNull(result);
    }

    @Test
    void getReportComboListServiceReturnsNull() throws Exception {
        when(reportGroupDetailService.getReportComboList())
                .thenReturn(null);

        List<ReportsComboDto> result = controller.getReportComboList();

        assertNull(result);
    }

    @Test
    void getReportGroupDetailListServiceReturnsNull() throws Exception {
        when(reportGroupDetailService.getReportGroupDetailList(anyInt()))
                .thenReturn(null);

        List<ReportGroupDetailDto> result = controller.getReportGroupDetailList(1);

        assertNull(result);
    }

    @Test
    void saveOrUpateReportGroupDetailServiceReturnsNull() throws Exception {
        ReportGroupDetailDto inputDto = createMockReportGroupDetailDto();
        when(reportGroupDetailService.saveOrUpateReportGroupDetail(any(ReportGroupDetailDto.class)))
                .thenReturn(null);

        ReportGroupDetailDto result = controller.saveOrUpateReportGroupDetail(inputDto);

        assertNull(result);
    }

    @Test
    void setReportGroupDetailServiceTest() {
        ReportGroupDetailService newService = mock(ReportGroupDetailService.class);
        controller.setReportGroupDetailService(newService);
        assertDoesNotThrow(() -> controller.setReportGroupDetailService(newService));
    }

    private List<ReportsComboDto> createMockReportsComboList() {
        List<ReportsComboDto> list = new ArrayList<>();

        ReportsComboDto dto1 = new ReportsComboDto();
        dto1.setReportId(BigInteger.valueOf(1));
        list.add(dto1);

        ReportsComboDto dto2 = new ReportsComboDto();
        dto2.setReportId(BigInteger.valueOf(2));
        list.add(dto2);

        return list;
    }

    private List<ReportGroupDetailDto> createMockReportGroupDetailList() {
        List<ReportGroupDetailDto> list = new ArrayList<>();
        list.add(createMockReportGroupDetailDto());

        ReportGroupDetailDto dto2 = createMockReportGroupDetailDto();
        dto2.setReportGroupDetailId(2);
        list.add(dto2);

        return list;
    }

    private ReportGroupDetailDto createMockReportGroupDetailDto() {
        ReportGroupDetailDto dto = new ReportGroupDetailDto();
        dto.setReportGroupDetailId(1);
        dto.setReportGroupId(100);
        return dto;
    }
}

