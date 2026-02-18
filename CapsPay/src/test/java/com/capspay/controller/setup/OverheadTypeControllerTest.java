package com.capspay.controller.setup;

import com.capspay.dto.combo.OverheadTypeComboDto;
import com.capspay.dto.setup.OverheadTypeDto;
import com.capspay.service.setup.OverheadTypeService;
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
class OverheadTypeControllerTest {

    @Mock
    private OverheadTypeService overheadTypeService;

    @InjectMocks
    private OverheadTypeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getOverheadTypeListSuccess() throws Exception {
        List<OverheadTypeDto> mockList = createMockOverheadTypeList();
        when(overheadTypeService.getOverheadTypeList(anyInt()))
                .thenReturn(mockList);

        List<OverheadTypeDto> result = controller.getOverheadTypeList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(overheadTypeService, times(1)).getOverheadTypeList(anyInt());
    }

    @Test
    void getOverheadTypeListEmptyResult() throws Exception {
        when(overheadTypeService.getOverheadTypeList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<OverheadTypeDto> result = controller.getOverheadTypeList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getOverheadTypeListThrowsException() throws Exception {
        when(overheadTypeService.getOverheadTypeList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getOverheadTypeList(1));
    }

    @Test
    void saveOrUpdateOverheadTypeSuccess() throws Exception {
        OverheadTypeDto dto = createMockOverheadTypeDto();
        when(overheadTypeService.saveOrUpdateOverheadType(any(OverheadTypeDto.class)))
                .thenReturn(dto);

        OverheadTypeDto result = controller.saveOrUpdateOverheadType(dto);

        assertNotNull(result);
        verify(overheadTypeService, times(1)).saveOrUpdateOverheadType(any(OverheadTypeDto.class));
    }

    @Test
    void saveOrUpdateOverheadTypeThrowsException() throws Exception {
        OverheadTypeDto dto = createMockOverheadTypeDto();
        when(overheadTypeService.saveOrUpdateOverheadType(any(OverheadTypeDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateOverheadType(dto));
    }

    @Test
    void getOverheadTypeComboListSuccess() throws Exception {
        List<OverheadTypeComboDto> mockList = createMockOverheadTypeComboList();
        when(overheadTypeService.getOverheadTypeComboList(anyInt()))
                .thenReturn(mockList);

        List<OverheadTypeComboDto> result = controller.getOverheadTypeComboList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(overheadTypeService, times(1)).getOverheadTypeComboList(anyInt());
    }

    @Test
    void getOverheadTypeComboListEmptyResult() throws Exception {
        when(overheadTypeService.getOverheadTypeComboList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<OverheadTypeComboDto> result = controller.getOverheadTypeComboList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getOverheadTypeComboListThrowsException() throws Exception {
        when(overheadTypeService.getOverheadTypeComboList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getOverheadTypeComboList(1));
    }

    @Test
    void setOverheadTypeServiceTest() {
        OverheadTypeService newService = mock(OverheadTypeService.class);
        controller.setOverheadTypeService(newService);
        assertDoesNotThrow(() -> controller.setOverheadTypeService(newService));
    }

    @Test
    void getOverheadTypeListReturnsNull() throws Exception {
        when(overheadTypeService.getOverheadTypeList(anyInt()))
                .thenReturn(null);

        List<OverheadTypeDto> result = controller.getOverheadTypeList(1);

        assertNull(result);
    }

    @Test
    void getOverheadTypeComboListReturnsNull() throws Exception {
        when(overheadTypeService.getOverheadTypeComboList(anyInt()))
                .thenReturn(null);

        List<OverheadTypeComboDto> result = controller.getOverheadTypeComboList(1);

        assertNull(result);
    }

    @Test
    void saveOrUpdateOverheadTypeWithNullDto() throws Exception {
        when(overheadTypeService.saveOrUpdateOverheadType(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateOverheadType(null));
    }

    @Test
    void getOverheadTypeListThrowsNullPointerException() throws Exception {
        when(overheadTypeService.getOverheadTypeList(anyInt()))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getOverheadTypeList(1));
    }

    private List<OverheadTypeDto> createMockOverheadTypeList() {
        List<OverheadTypeDto> list = new ArrayList<>();
        OverheadTypeDto dto1 = new OverheadTypeDto();
        list.add(dto1);

        OverheadTypeDto dto2 = new OverheadTypeDto();
        list.add(dto2);

        return list;
    }

    private List<OverheadTypeComboDto> createMockOverheadTypeComboList() {
        List<OverheadTypeComboDto> list = new ArrayList<>();
        OverheadTypeComboDto dto1 = new OverheadTypeComboDto();
        list.add(dto1);

        OverheadTypeComboDto dto2 = new OverheadTypeComboDto();
        list.add(dto2);

        return list;
    }

    private OverheadTypeDto createMockOverheadTypeDto() {
        OverheadTypeDto dto = new OverheadTypeDto();
        return dto;
    }
}
