package com.capspay.controller.reports;

import com.capspay.dto.combo.ReportGroupComboDto;
import com.capspay.dto.reports.ReportGroupDto;
import com.capspay.service.reports.ReportGroupService;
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
class ReportGroupControllerTest {

    @Mock
    private ReportGroupService reportGroupService;

    @InjectMocks
    private ReportGroupController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getReportGroupListSuccess() throws Exception {
        List<ReportGroupDto> mockList = createMockReportGroupList();
        when(reportGroupService.getReportGroupList())
                .thenReturn(mockList);

        List<ReportGroupDto> result = controller.getReportGroupList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(reportGroupService, times(1)).getReportGroupList();
    }

    @Test
    void getReportGroupListEmptyResult() throws Exception {
        when(reportGroupService.getReportGroupList())
                .thenReturn(Collections.emptyList());

        List<ReportGroupDto> result = controller.getReportGroupList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getReportGroupListThrowsException() throws Exception {
        when(reportGroupService.getReportGroupList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getReportGroupList());
    }

    @Test
    void saveOrUpdateReportGroupSuccess() throws Exception {
        ReportGroupDto dto = createMockReportGroupDto();
        when(reportGroupService.saveOrUpdateReportGroup(any(ReportGroupDto.class)))
                .thenReturn(dto);

        ReportGroupDto result = controller.saveOrUpdateReportGroup(dto);

        assertNotNull(result);
        assertTrue(result.getSuccess());
        verify(reportGroupService, times(1)).saveOrUpdateReportGroup(any(ReportGroupDto.class));
    }

    @Test
    void saveOrUpdateReportGroupThrowsException() throws Exception {
        ReportGroupDto dto = createMockReportGroupDto();
        when(reportGroupService.saveOrUpdateReportGroup(any(ReportGroupDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateReportGroup(dto));
    }

    @Test
    void getReportGroupComboWithDetailListSuccess() throws Exception {
        List<ReportGroupComboDto> mockList = createMockReportGroupComboList();
        when(reportGroupService.getReportGroupComboWithDetailList())
                .thenReturn(mockList);

        List<ReportGroupComboDto> result = controller.getReportGroupComboWithDetailList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(reportGroupService, times(1)).getReportGroupComboWithDetailList();
    }

    @Test
    void getReportGroupComboWithDetailListEmptyResult() throws Exception {
        when(reportGroupService.getReportGroupComboWithDetailList())
                .thenReturn(Collections.emptyList());

        List<ReportGroupComboDto> result = controller.getReportGroupComboWithDetailList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getReportGroupComboWithDetailListThrowsException() throws Exception {
        when(reportGroupService.getReportGroupComboWithDetailList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getReportGroupComboWithDetailList());
    }

    @Test
    void setReportGroupServiceTest() {
        ReportGroupService newService = mock(ReportGroupService.class);
        controller.setReportGroupService(newService);
        assertDoesNotThrow(() -> controller.setReportGroupService(newService));
    }

    @Test
    void getReportGroupListReturnsNull() throws Exception {
        when(reportGroupService.getReportGroupList())
                .thenReturn(null);

        List<ReportGroupDto> result = controller.getReportGroupList();

        assertNull(result);
    }

    @Test
    void getReportGroupComboWithDetailListReturnsNull() throws Exception {
        when(reportGroupService.getReportGroupComboWithDetailList())
                .thenReturn(null);

        List<ReportGroupComboDto> result = controller.getReportGroupComboWithDetailList();

        assertNull(result);
    }

    @Test
    void getReportGroupListMultipleCalls() throws Exception {
        List<ReportGroupDto> mockList = createMockReportGroupList();
        when(reportGroupService.getReportGroupList())
                .thenReturn(mockList);

        controller.getReportGroupList();
        controller.getReportGroupList();

        verify(reportGroupService, times(2)).getReportGroupList();
    }

    @Test
    void saveOrUpdateReportGroupMultipleCalls() throws Exception {
        ReportGroupDto dto = createMockReportGroupDto();
        when(reportGroupService.saveOrUpdateReportGroup(any(ReportGroupDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateReportGroup(dto);
        controller.saveOrUpdateReportGroup(dto);

        verify(reportGroupService, times(2)).saveOrUpdateReportGroup(any(ReportGroupDto.class));
    }

    @Test
    void getReportGroupComboWithDetailListMultipleCalls() throws Exception {
        List<ReportGroupComboDto> mockList = createMockReportGroupComboList();
        when(reportGroupService.getReportGroupComboWithDetailList())
                .thenReturn(mockList);

        controller.getReportGroupComboWithDetailList();
        controller.getReportGroupComboWithDetailList();

        verify(reportGroupService, times(2)).getReportGroupComboWithDetailList();
    }

    @Test
    void setReportGroupServiceWithNull() {
        assertDoesNotThrow(() -> controller.setReportGroupService(null));
    }

    @Test
    void getReportGroupListThrowsNullPointerException() throws Exception {
        when(reportGroupService.getReportGroupList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getReportGroupList());
    }

    @Test
    void saveOrUpdateReportGroupThrowsNullPointerException() throws Exception {
        ReportGroupDto dto = createMockReportGroupDto();
        when(reportGroupService.saveOrUpdateReportGroup(any(ReportGroupDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateReportGroup(dto));
    }

    @Test
    void getReportGroupComboWithDetailListThrowsNullPointerException() throws Exception {
        when(reportGroupService.getReportGroupComboWithDetailList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getReportGroupComboWithDetailList());
    }

    @Test
    void getReportGroupListWithSingleItem() throws Exception {
        List<ReportGroupDto> singleList = new ArrayList<>();
        ReportGroupDto dto = new ReportGroupDto();
        singleList.add(dto);

        when(reportGroupService.getReportGroupList())
                .thenReturn(singleList);

        List<ReportGroupDto> result = controller.getReportGroupList();

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void getReportGroupComboWithDetailListWithSingleItem() throws Exception {
        List<ReportGroupComboDto> singleList = new ArrayList<>();
        ReportGroupComboDto dto = new ReportGroupComboDto();
        singleList.add(dto);

        when(reportGroupService.getReportGroupComboWithDetailList())
                .thenReturn(singleList);

        List<ReportGroupComboDto> result = controller.getReportGroupComboWithDetailList();

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateReportGroupReturnsNull() throws Exception {
        ReportGroupDto dto = createMockReportGroupDto();
        when(reportGroupService.saveOrUpdateReportGroup(any(ReportGroupDto.class)))
                .thenReturn(null);

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateReportGroup(dto));
    }

    @Test
    void getReportGroupListServiceFailureOnSecondCall() throws Exception {
        List<ReportGroupDto> mockList = createMockReportGroupList();
        when(reportGroupService.getReportGroupList())
                .thenReturn(mockList)
                .thenThrow(new RuntimeException("Service failure"));

        List<ReportGroupDto> result = controller.getReportGroupList();
        assertNotNull(result);

        assertThrows(RuntimeException.class, () -> controller.getReportGroupList());
    }

    @Test
    void saveOrUpdateReportGroupWithNullDto() throws Exception {
        when(reportGroupService.saveOrUpdateReportGroup(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateReportGroup(null));
    }

    @Test
    void getReportGroupListThrowsIllegalArgumentException() throws Exception {
        when(reportGroupService.getReportGroupList())
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getReportGroupList());
    }

    @Test
    void getReportGroupComboWithDetailListThrowsIllegalArgumentException() throws Exception {
        when(reportGroupService.getReportGroupComboWithDetailList())
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getReportGroupComboWithDetailList());
    }

    @Test
    void saveOrUpdateReportGroupSetsSuccessFlag() throws Exception {
        ReportGroupDto dto = createMockReportGroupDto();
        dto.setSuccess(false);
        when(reportGroupService.saveOrUpdateReportGroup(any(ReportGroupDto.class)))
                .thenReturn(dto);

        ReportGroupDto result = controller.saveOrUpdateReportGroup(dto);

        assertNotNull(result);
        assertTrue(result.getSuccess());
    }

    private List<ReportGroupDto> createMockReportGroupList() {
        List<ReportGroupDto> list = new ArrayList<>();
        ReportGroupDto dto1 = new ReportGroupDto();
        list.add(dto1);

        ReportGroupDto dto2 = new ReportGroupDto();
        list.add(dto2);

        return list;
    }

    private List<ReportGroupComboDto> createMockReportGroupComboList() {
        List<ReportGroupComboDto> list = new ArrayList<>();
        ReportGroupComboDto dto1 = new ReportGroupComboDto();
        list.add(dto1);

        ReportGroupComboDto dto2 = new ReportGroupComboDto();
        list.add(dto2);

        return list;
    }

    private ReportGroupDto createMockReportGroupDto() {
        ReportGroupDto dto = new ReportGroupDto();
        return dto;
    }
}
