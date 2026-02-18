package com.capspay.controller.system;

import com.capspay.dto.system.WorkZoneDto;
import com.capspay.service.system.WorkZoneService;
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
class WorkZoneControllerTest {

    @Mock
    private WorkZoneService workZoneService;

    @InjectMocks
    private WorkZoneController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getWorkZoneListSuccess() throws Exception {
        List<WorkZoneDto> mockList = createMockWorkZoneList();
        when(workZoneService.getWorkZoneList(anyString(), anyInt()))
                .thenReturn(mockList);

        List<WorkZoneDto> result = controller.getWorkZoneList("MASTER", 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(workZoneService, times(1)).getWorkZoneList(anyString(), anyInt());
    }

    @Test
    void getWorkZoneListEmptyResult() throws Exception {
        when(workZoneService.getWorkZoneList(anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<WorkZoneDto> result = controller.getWorkZoneList("MASTER", 999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getWorkZoneListThrowsException() throws Exception {
        when(workZoneService.getWorkZoneList(anyString(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getWorkZoneList("MASTER", 1));
    }

    @Test
    void saveOrUpdateWorkZoneSuccess() throws Exception {
        WorkZoneDto mockDto = new WorkZoneDto();
        mockDto.setWorkZoneId(1);
        when(workZoneService.saveOrUpateWorkZone(any(WorkZoneDto.class)))
                .thenReturn(mockDto);

        WorkZoneDto result = controller.saveOrUpdateWorkZone(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getWorkZoneId());
        verify(workZoneService, times(1)).saveOrUpateWorkZone(any(WorkZoneDto.class));
    }

    @Test
    void saveOrUpdateWorkZoneThrowsException() throws Exception {
        WorkZoneDto mockDto = new WorkZoneDto();
        when(workZoneService.saveOrUpateWorkZone(any(WorkZoneDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateWorkZone(mockDto));
    }

    @Test
    void getWorkZoneComboListSuccess() throws Exception {
        List<WorkZoneDto> mockList = createMockWorkZoneList();
        when(workZoneService.getWorkZoneComboList(anyString(), anyInt()))
                .thenReturn(mockList);

        List<WorkZoneDto> result = controller.getWorkZoneComboList("MASTER", 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(workZoneService, times(1)).getWorkZoneComboList(anyString(), anyInt());
    }

    @Test
    void getWorkZoneComboListEmptyResult() throws Exception {
        when(workZoneService.getWorkZoneComboList(anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<WorkZoneDto> result = controller.getWorkZoneComboList("MASTER", 999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getWorkZoneComboListByUnionIdSuccess() throws Exception {
        List<WorkZoneDto> mockList = createMockWorkZoneList();
        when(workZoneService.getWorkZoneComboListByUnionId(anyString(), anyString()))
                .thenReturn(mockList);

        List<WorkZoneDto> result = controller.getWorkZoneComboListByUnionId("MASTER", "1");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(workZoneService, times(1)).getWorkZoneComboListByUnionId(anyString(), anyString());
    }

    @Test
    void getWorkZoneComboListByUnionIdEmptyResult() throws Exception {
        when(workZoneService.getWorkZoneComboListByUnionId(anyString(), anyString()))
                .thenReturn(Collections.emptyList());

        List<WorkZoneDto> result = controller.getWorkZoneComboListByUnionId("MASTER", "999");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getWorkZoneComboListByUnionIdThrowsException() throws Exception {
        when(workZoneService.getWorkZoneComboListByUnionId(anyString(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getWorkZoneComboListByUnionId("MASTER", "1"));
    }

    @Test
    void setWorkZoneServiceTest() {
        WorkZoneService newService = mock(WorkZoneService.class);
        assertDoesNotThrow(() -> controller.setWorkZoneService(newService));
    }

    private List<WorkZoneDto> createMockWorkZoneList() {
        List<WorkZoneDto> list = new ArrayList<>();
        WorkZoneDto dto1 = new WorkZoneDto();
        dto1.setWorkZoneId(1);
        list.add(dto1);

        WorkZoneDto dto2 = new WorkZoneDto();
        dto2.setWorkZoneId(2);
        list.add(dto2);

        return list;
    }
}
