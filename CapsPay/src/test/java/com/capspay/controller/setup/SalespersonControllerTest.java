package com.capspay.controller.setup;

import com.capspay.dto.combo.SalespersonComboDto;
import com.capspay.dto.setup.SalespersonDto;
import com.capspay.service.setup.SalespersonService;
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
class SalespersonControllerTest {

    @Mock
    private SalespersonService salespersonService;

    @InjectMocks
    private SalespersonController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getSalespersonListSuccess() throws Exception {
        List<SalespersonDto> mockList = createMockSalespersonList();
        when(salespersonService.getSalespersonList())
                .thenReturn(mockList);

        List<SalespersonDto> result = controller.getSalespersonList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(salespersonService, times(1)).getSalespersonList();
    }

    @Test
    void getSalespersonListEmptyResult() throws Exception {
        when(salespersonService.getSalespersonList())
                .thenReturn(Collections.emptyList());

        List<SalespersonDto> result = controller.getSalespersonList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getSalespersonListThrowsException() throws Exception {
        when(salespersonService.getSalespersonList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getSalespersonList());
    }

    @Test
    void saveOrUpdateSalespersonSuccess() throws Exception {
        SalespersonDto dto = createMockSalespersonDto();
        when(salespersonService.saveOrUpdateSalesperson(any(SalespersonDto.class)))
                .thenReturn(dto);

        SalespersonDto result = controller.saveOrUpdateSalesperson(dto);

        assertNotNull(result);
        verify(salespersonService, times(1)).saveOrUpdateSalesperson(any(SalespersonDto.class));
    }

    @Test
    void saveOrUpdateSalespersonThrowsException() throws Exception {
        SalespersonDto dto = createMockSalespersonDto();
        when(salespersonService.saveOrUpdateSalesperson(any(SalespersonDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateSalesperson(dto));
    }

    @Test
    void getSalespersonComboListSuccess() throws Exception {
        List<SalespersonComboDto> mockList = createMockSalespersonComboList();
        when(salespersonService.getSalespersonComboList())
                .thenReturn(mockList);

        List<SalespersonComboDto> result = controller.getSalespersonComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(salespersonService, times(1)).getSalespersonComboList();
    }

    @Test
    void getSalespersonComboListEmptyResult() throws Exception {
        when(salespersonService.getSalespersonComboList())
                .thenReturn(Collections.emptyList());

        List<SalespersonComboDto> result = controller.getSalespersonComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getSalespersonComboListThrowsException() throws Exception {
        when(salespersonService.getSalespersonComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getSalespersonComboList());
    }

    @Test
    void setSalespersonServiceTest() {
        SalespersonService newService = mock(SalespersonService.class);
        controller.setSalespersonService(newService);
        assertDoesNotThrow(() -> controller.setSalespersonService(newService));
    }

    @Test
    void getSalespersonListReturnsNull() throws Exception {
        when(salespersonService.getSalespersonList())
                .thenReturn(null);

        List<SalespersonDto> result = controller.getSalespersonList();

        assertNull(result);
    }

    @Test
    void getSalespersonComboListReturnsNull() throws Exception {
        when(salespersonService.getSalespersonComboList())
                .thenReturn(null);

        List<SalespersonComboDto> result = controller.getSalespersonComboList();

        assertNull(result);
    }

    @Test
    void saveOrUpdateSalespersonWithNullDto() throws Exception {
        when(salespersonService.saveOrUpdateSalesperson(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateSalesperson(null));
    }

    @Test
    void getSalespersonListThrowsNullPointerException() throws Exception {
        when(salespersonService.getSalespersonList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getSalespersonList());
    }

    private List<SalespersonDto> createMockSalespersonList() {
        List<SalespersonDto> list = new ArrayList<>();
        SalespersonDto dto1 = new SalespersonDto();
        list.add(dto1);

        SalespersonDto dto2 = new SalespersonDto();
        list.add(dto2);

        return list;
    }

    private List<SalespersonComboDto> createMockSalespersonComboList() {
        List<SalespersonComboDto> list = new ArrayList<>();
        SalespersonComboDto dto1 = new SalespersonComboDto();
        list.add(dto1);

        SalespersonComboDto dto2 = new SalespersonComboDto();
        list.add(dto2);

        return list;
    }

    private SalespersonDto createMockSalespersonDto() {
        SalespersonDto dto = new SalespersonDto();
        return dto;
    }
}
