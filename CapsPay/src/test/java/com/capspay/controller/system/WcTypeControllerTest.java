package com.capspay.controller.system;

import com.capspay.dto.combo.WcTypeComboDto;
import com.capspay.dto.system.WcTypeDto;
import com.capspay.service.system.WcTypeService;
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
class WcTypeControllerTest {

    @Mock
    private WcTypeService wcTypeService;

    @InjectMocks
    private WcTypeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getAllWcTypeListSuccess() throws Exception {
        List<WcTypeDto> mockList = createMockWcTypeList();
        when(wcTypeService.getAllWcTypeList(anyString()))
                .thenReturn(mockList);

        List<WcTypeDto> result = controller.getAllWcTypeList("MASTER");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(wcTypeService, times(1)).getAllWcTypeList(anyString());
    }

    @Test
    void getAllWcTypeListEmptyResult() throws Exception {
        when(wcTypeService.getAllWcTypeList(anyString()))
                .thenReturn(Collections.emptyList());

        List<WcTypeDto> result = controller.getAllWcTypeList("UNKNOWN");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getAllWcTypeListThrowsException() throws Exception {
        when(wcTypeService.getAllWcTypeList(anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getAllWcTypeList("MASTER"));
    }

    @Test
    void saveOrUpdateWcTypeSuccess() throws Exception {
        WcTypeDto mockDto = new WcTypeDto();
        mockDto.setWorkersCompensationId(1);
        when(wcTypeService.saveOrUpdateWcType(any(WcTypeDto.class)))
                .thenReturn(mockDto);

        WcTypeDto result = controller.saveOrUpdateWcType(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getWorkersCompensationId());
        verify(wcTypeService, times(1)).saveOrUpdateWcType(any(WcTypeDto.class));
    }

    @Test
    void saveOrUpdateWcTypeThrowsException() throws Exception {
        WcTypeDto mockDto = new WcTypeDto();
        when(wcTypeService.saveOrUpdateWcType(any(WcTypeDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateWcType(mockDto));
    }

    @Test
    void getWcTypeComboListByContractTypeSuccess() throws Exception {
        List<WcTypeComboDto> mockList = createMockWcTypeComboList();
        when(wcTypeService.getWcTypeComboListByContractType(anyString()))
                .thenReturn(mockList);

        List<WcTypeComboDto> result = controller.getWcTypeComboListByContractType("MASTER");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(wcTypeService, times(1)).getWcTypeComboListByContractType(anyString());
    }

    @Test
    void getWcTypeComboListByContractTypeEmptyResult() throws Exception {
        when(wcTypeService.getWcTypeComboListByContractType(anyString()))
                .thenReturn(Collections.emptyList());

        List<WcTypeComboDto> result = controller.getWcTypeComboListByContractType("UNKNOWN");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getWcTypeComboListByContractTypeThrowsException() throws Exception {
        when(wcTypeService.getWcTypeComboListByContractType(anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getWcTypeComboListByContractType("MASTER"));
    }

    @Test
    void setWcTypeServiceTest() {
        WcTypeService newService = mock(WcTypeService.class);
        assertDoesNotThrow(() -> controller.setWcTypeService(newService));
    }

    private List<WcTypeDto> createMockWcTypeList() {
        List<WcTypeDto> list = new ArrayList<>();
        WcTypeDto dto1 = new WcTypeDto();
        dto1.setWorkersCompensationId(1);
        list.add(dto1);

        WcTypeDto dto2 = new WcTypeDto();
        dto2.setWorkersCompensationId(2);
        list.add(dto2);

        return list;
    }

    private List<WcTypeComboDto> createMockWcTypeComboList() {
        List<WcTypeComboDto> list = new ArrayList<>();
        list.add(new WcTypeComboDto());
        list.add(new WcTypeComboDto());
        return list;
    }
}
