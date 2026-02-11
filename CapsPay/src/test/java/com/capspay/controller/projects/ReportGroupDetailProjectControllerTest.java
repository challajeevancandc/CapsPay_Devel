package com.capspay.controller.projects;

import com.capspay.dto.projects.ReportGroupDetailProjectDto;
import com.capspay.service.projects.ReportGroupDetailProjectService;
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
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ReportGroupDetailProjectControllerTest {

    @Mock
    private ReportGroupDetailProjectService reportGroupDetailProjectService;

    @InjectMocks
    private ReportGroupDetailProjectController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getReportGroupDetailProjectListSuccess() throws Exception {
        List<ReportGroupDetailProjectDto> mockList = createMockReportGroupDetailProjectList();
        when(reportGroupDetailProjectService.getReportGroupDetailList(anyInt()))
                .thenReturn(mockList);

        List<ReportGroupDetailProjectDto> result = controller.getReportGroupDetailProjectList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(reportGroupDetailProjectService, times(1)).getReportGroupDetailList(1);
    }

    @Test
    void getReportGroupDetailProjectListEmptyResult() throws Exception {
        when(reportGroupDetailProjectService.getReportGroupDetailList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ReportGroupDetailProjectDto> result = controller.getReportGroupDetailProjectList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getReportGroupDetailProjectListWithNullProjectId() throws Exception {
        List<ReportGroupDetailProjectDto> mockList = createMockReportGroupDetailProjectList();
        when(reportGroupDetailProjectService.getReportGroupDetailList(isNull()))
                .thenReturn(mockList);

        List<ReportGroupDetailProjectDto> result = controller.getReportGroupDetailProjectList(null);

        assertNotNull(result);
    }

    @Test
    void getReportGroupDetailProjectListThrowsException() throws Exception {
        when(reportGroupDetailProjectService.getReportGroupDetailList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getReportGroupDetailProjectList(1));
    }

    @Test
    void getReportGroupDetailProjectListReturnsNull() throws Exception {
        when(reportGroupDetailProjectService.getReportGroupDetailList(anyInt()))
                .thenReturn(null);

        List<ReportGroupDetailProjectDto> result = controller.getReportGroupDetailProjectList(1);

        assertNull(result);
    }

    @Test
    void saveOrUpateReportGroupDetailSuccess() throws Exception {
        ReportGroupDetailProjectDto inputDto = createMockReportGroupDetailProjectDto();
        ReportGroupDetailProjectDto savedDto = createMockReportGroupDetailProjectDto();
        // use Integer instead of Long
        savedDto.setReportGroupDetailProjectId(100);

        when(reportGroupDetailProjectService.saveOrUpateReportGroupDetail(any(ReportGroupDetailProjectDto.class)))
                .thenReturn(savedDto);

        ReportGroupDetailProjectDto result = controller.saveOrUpateReportGroupDetail(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(100), result.getReportGroupDetailProjectId());
        verify(reportGroupDetailProjectService, times(1)).saveOrUpateReportGroupDetail(any(ReportGroupDetailProjectDto.class));
    }

    @Test
    void saveOrUpateReportGroupDetailThrowsException() throws Exception {
        ReportGroupDetailProjectDto inputDto = createMockReportGroupDetailProjectDto();
        when(reportGroupDetailProjectService.saveOrUpateReportGroupDetail(any(ReportGroupDetailProjectDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpateReportGroupDetail(inputDto));
    }

    @Test
    void saveOrUpateReportGroupDetailReturnsNull() throws Exception {
        ReportGroupDetailProjectDto inputDto = createMockReportGroupDetailProjectDto();
        when(reportGroupDetailProjectService.saveOrUpateReportGroupDetail(any(ReportGroupDetailProjectDto.class)))
                .thenReturn(null);

        ReportGroupDetailProjectDto result = controller.saveOrUpateReportGroupDetail(inputDto);

        assertNull(result);
    }

    @Test
    void getReportGroupDetailProjectListWithZeroProjectId() throws Exception {
        List<ReportGroupDetailProjectDto> mockList = createMockReportGroupDetailProjectList();
        when(reportGroupDetailProjectService.getReportGroupDetailList(eq(0)))
                .thenReturn(mockList);

        List<ReportGroupDetailProjectDto> result = controller.getReportGroupDetailProjectList(0);

        assertNotNull(result);
    }

    @Test
    void getReportGroupDetailProjectListThrowsNullPointerException() throws Exception {
        when(reportGroupDetailProjectService.getReportGroupDetailList(anyInt()))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getReportGroupDetailProjectList(1));
    }

    @Test
    void saveOrUpateReportGroupDetailThrowsNullPointerException() throws Exception {
        ReportGroupDetailProjectDto inputDto = createMockReportGroupDetailProjectDto();
        when(reportGroupDetailProjectService.saveOrUpateReportGroupDetail(any(ReportGroupDetailProjectDto.class)))
                .thenThrow(new NullPointerException("Null encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpateReportGroupDetail(inputDto));
    }

    @Test
    void getReportGroupDetailProjectListWithLargeProjectId() throws Exception {
        List<ReportGroupDetailProjectDto> mockList = createMockReportGroupDetailProjectList();
        when(reportGroupDetailProjectService.getReportGroupDetailList(eq(999999)))
                .thenReturn(mockList);

        List<ReportGroupDetailProjectDto> result = controller.getReportGroupDetailProjectList(999999);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateWithExistingRecord() throws Exception {
        ReportGroupDetailProjectDto inputDto = createMockReportGroupDetailProjectDto();
        inputDto.setReportGroupDetailProjectId(100); // Integer instead of long
        when(reportGroupDetailProjectService.saveOrUpateReportGroupDetail(any(ReportGroupDetailProjectDto.class)))
                .thenReturn(inputDto);

        ReportGroupDetailProjectDto result = controller.saveOrUpateReportGroupDetail(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(100), result.getReportGroupDetailProjectId());
    }

    @Test
    void getReportGroupDetailProjectListMultipleCalls() throws Exception {
        List<ReportGroupDetailProjectDto> mockList = createMockReportGroupDetailProjectList();
        when(reportGroupDetailProjectService.getReportGroupDetailList(anyInt()))
                .thenReturn(mockList);

        controller.getReportGroupDetailProjectList(1);
        controller.getReportGroupDetailProjectList(1);

        verify(reportGroupDetailProjectService, times(2)).getReportGroupDetailList(1);
    }

    @Test
    void saveOrUpateReportGroupDetailThrowsIllegalArgumentException() throws Exception {
        ReportGroupDetailProjectDto inputDto = createMockReportGroupDetailProjectDto();
        when(reportGroupDetailProjectService.saveOrUpateReportGroupDetail(any(ReportGroupDetailProjectDto.class)))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.saveOrUpateReportGroupDetail(inputDto));
    }

    @Test
    void getReportGroupDetailProjectListWithLargeResultSet() throws Exception {
        List<ReportGroupDetailProjectDto> largeList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            ReportGroupDetailProjectDto dto = new ReportGroupDetailProjectDto();
            dto.setReportGroupDetailProjectId(i); // Integer
            dto.setProjectId(1);
            largeList.add(dto);
        }

        when(reportGroupDetailProjectService.getReportGroupDetailList(anyInt()))
                .thenReturn(largeList);

        List<ReportGroupDetailProjectDto> result = controller.getReportGroupDetailProjectList(1);

        assertNotNull(result);
        assertEquals(100, result.size());
    }

    @Test
    void saveOrUpateReportGroupDetailMultipleCalls() throws Exception {
        ReportGroupDetailProjectDto inputDto = createMockReportGroupDetailProjectDto();
        when(reportGroupDetailProjectService.saveOrUpateReportGroupDetail(any(ReportGroupDetailProjectDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpateReportGroupDetail(inputDto);
        controller.saveOrUpateReportGroupDetail(inputDto);

        verify(reportGroupDetailProjectService, times(2)).saveOrUpateReportGroupDetail(any(ReportGroupDetailProjectDto.class));
    }

    @Test
    void getReportGroupDetailProjectListThrowsGenericException() throws Exception {
        when(reportGroupDetailProjectService.getReportGroupDetailList(anyInt()))
                .thenThrow(new Exception("Generic error"));

        assertThrows(Exception.class, () -> controller.getReportGroupDetailProjectList(1));
    }

    @Test
    void saveOrUpateReportGroupDetailThrowsGenericException() throws Exception {
        ReportGroupDetailProjectDto inputDto = createMockReportGroupDetailProjectDto();
        when(reportGroupDetailProjectService.saveOrUpateReportGroupDetail(any(ReportGroupDetailProjectDto.class)))
                .thenThrow(new Exception("Save error"));

        assertThrows(Exception.class, () -> controller.saveOrUpateReportGroupDetail(inputDto));
    }

    @Test
    void getReportGroupDetailProjectListWithNegativeProjectId() throws Exception {
        List<ReportGroupDetailProjectDto> mockList = createMockReportGroupDetailProjectList();
        when(reportGroupDetailProjectService.getReportGroupDetailList(eq(-1)))
                .thenReturn(mockList);

        List<ReportGroupDetailProjectDto> result = controller.getReportGroupDetailProjectList(-1);

        assertNotNull(result);
    }

    private List<ReportGroupDetailProjectDto> createMockReportGroupDetailProjectList() {
        List<ReportGroupDetailProjectDto> list = new ArrayList<>();
        list.add(createMockReportGroupDetailProjectDto());
        list.add(createMockReportGroupDetailProjectDto());
        return list;
    }

    private ReportGroupDetailProjectDto createMockReportGroupDetailProjectDto() {
        ReportGroupDetailProjectDto dto = new ReportGroupDetailProjectDto();
        dto.setReportGroupDetailProjectId(1); // Integer
        dto.setProjectId(1);
        return dto;
    }
}
