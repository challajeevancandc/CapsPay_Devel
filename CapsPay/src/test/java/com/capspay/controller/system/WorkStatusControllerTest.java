package com.capspay.controller.system;

import com.capspay.dto.combo.TCWorkStatusComboDto;
import com.capspay.dto.combo.WorkStatusComboDto;
import com.capspay.dto.system.WorkStatusDto;
import com.capspay.service.system.WorkStatusService;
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
class WorkStatusControllerTest {

    @Mock
    private WorkStatusService workStatusService;

    @InjectMocks
    private WorkStatusController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getWorkStatusListSuccess() throws Exception {
        List<WorkStatusDto> mockList = createMockWorkStatusList();
        when(workStatusService.getWorkStatusList(anyString(), anyInt()))
                .thenReturn(mockList);

        List<WorkStatusDto> result = controller.getWorkStatusList("MASTER", 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(workStatusService, times(1)).getWorkStatusList(anyString(), anyInt());
    }

    @Test
    void getWorkStatusListEmptyResult() throws Exception {
        when(workStatusService.getWorkStatusList(anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<WorkStatusDto> result = controller.getWorkStatusList("UNKNOWN", 999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getWorkStatusListThrowsException() throws Exception {
        when(workStatusService.getWorkStatusList(anyString(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getWorkStatusList("MASTER", 1));
    }

    @Test
    void saveOrUpdateWorkStatusSuccess() throws Exception {
        WorkStatusDto mockDto = new WorkStatusDto();
        mockDto.setWorkStatusId(1);
        when(workStatusService.saveOrUpateWorkStatus(any(WorkStatusDto.class)))
                .thenReturn(mockDto);

        WorkStatusDto result = controller.saveOrUpdateWorkStatus(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getWorkStatusId());
        verify(workStatusService, times(1)).saveOrUpateWorkStatus(any(WorkStatusDto.class));
    }

    @Test
    void saveOrUpdateWorkStatusThrowsException() throws Exception {
        WorkStatusDto mockDto = new WorkStatusDto();
        when(workStatusService.saveOrUpateWorkStatus(any(WorkStatusDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateWorkStatus(mockDto));
    }

    @Test
    void getWorkStatusComboListByDistinctStatusSuccess() throws Exception {
        List<WorkStatusComboDto> mockList = createMockWorkStatusComboList();
        when(workStatusService.getWorkStatusComboListByDistinctStatus(anyString()))
                .thenReturn(mockList);

        List<WorkStatusComboDto> result = controller.getWorkStatusComboListByDistinctStatus("ALL");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(workStatusService, times(1)).getWorkStatusComboListByDistinctStatus(anyString());
    }

    @Test
    void getWorkStatusComboListByDistinctStatusThrowsException() throws Exception {
        when(workStatusService.getWorkStatusComboListByDistinctStatus(anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getWorkStatusComboListByDistinctStatus("ALL"));
    }

    @Test
    void getWorkStatusComboListByUnionIdSuccess() throws Exception {
        List<TCWorkStatusComboDto> mockList = createMockTCWorkStatusComboList();
        when(workStatusService.getWorkStatusComboListByUnionId(anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<TCWorkStatusComboDto> result = controller.getWorkStatusComboListByUnionId("MASTER", "1", 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(workStatusService, times(1)).getWorkStatusComboListByUnionId(anyString(), anyString(), anyInt());
    }

    @Test
    void getWorkStatusComboListByUnionIdThrowsException() throws Exception {
        when(workStatusService.getWorkStatusComboListByUnionId(anyString(), anyString(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getWorkStatusComboListByUnionId("MASTER", "1", 1));
    }

    @Test
    void getWorkStatusComboListForDayTypeSuccess() throws Exception {
        List<WorkStatusComboDto> mockList = createMockWorkStatusComboList();
        when(workStatusService.getWorkStatusComboListForDayType())
                .thenReturn(mockList);

        List<WorkStatusComboDto> result = controller.getWorkStatusComboListForDayType();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(workStatusService, times(1)).getWorkStatusComboListForDayType();
    }

    @Test
    void getWorkStatusComboListForDayTypeThrowsException() throws Exception {
        when(workStatusService.getWorkStatusComboListForDayType())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getWorkStatusComboListForDayType());
    }

    @Test
    void getWorkStatusComboListAddPayCodeSuccess() throws Exception {
        List<WorkStatusComboDto> mockList = createMockWorkStatusComboList();
        when(workStatusService.getWorkStatusComboListAddPayCode())
                .thenReturn(mockList);

        List<WorkStatusComboDto> result = controller.getWorkStatusComboListAddPayCode();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(workStatusService, times(1)).getWorkStatusComboListAddPayCode();
    }

    @Test
    void getWorkStatusComboListByStatusSuccess() throws Exception {
        List<WorkStatusComboDto> mockList = createMockWorkStatusComboList();
        when(workStatusService.getWorkStatusComboListByStatus(anyString(), anyString()))
                .thenReturn(mockList);

        List<WorkStatusComboDto> result = controller.getWorkStatusComboListByStatus("MASTER", "ACTIVE");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(workStatusService, times(1)).getWorkStatusComboListByStatus(anyString(), anyString());
    }

    @Test
    void setWorkStatusServiceTest() {
        WorkStatusService newService = mock(WorkStatusService.class);
        assertDoesNotThrow(() -> controller.setWorkStatusService(newService));
    }

    private List<WorkStatusDto> createMockWorkStatusList() {
        List<WorkStatusDto> list = new ArrayList<>();
        WorkStatusDto dto1 = new WorkStatusDto();
        dto1.setWorkStatusId(1);
        list.add(dto1);

        WorkStatusDto dto2 = new WorkStatusDto();
        dto2.setWorkStatusId(2);
        list.add(dto2);

        return list;
    }

    private List<WorkStatusComboDto> createMockWorkStatusComboList() {
        List<WorkStatusComboDto> list = new ArrayList<>();
        list.add(new WorkStatusComboDto("ACTIVE", "Active Status", 1, 1));
        list.add(new WorkStatusComboDto("INACTIVE", "Inactive Status", 2, 2));
        return list;
    }

    private List<TCWorkStatusComboDto> createMockTCWorkStatusComboList() {
        List<TCWorkStatusComboDto> list = new ArrayList<>();
        TCWorkStatusComboDto dto1 = new TCWorkStatusComboDto();
        dto1.setWorkStatus("ACTIVE");
        list.add(dto1);

        TCWorkStatusComboDto dto2 = new TCWorkStatusComboDto();
        dto2.setWorkStatus("INACTIVE");
        list.add(dto2);
        return list;
    }
}
