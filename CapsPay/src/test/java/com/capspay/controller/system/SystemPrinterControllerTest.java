package com.capspay.controller.system;

import com.capspay.dto.system.SystemPrinterDto;
import com.capspay.service.system.SystemPrinterService;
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
class SystemPrinterControllerTest {

    @Mock
    private SystemPrinterService systemPrinterService;

    @InjectMocks
    private SystemPrinterController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getAllSystemPrintersListSuccess() throws Exception {
        List<SystemPrinterDto> mockList = createMockSystemPrinterList();
        when(systemPrinterService.getAllSystemPrintersList())
                .thenReturn(mockList);

        List<SystemPrinterDto> result = controller.getAllSystemPrintersList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(systemPrinterService, times(1)).getAllSystemPrintersList();
    }

    @Test
    void getAllSystemPrintersListEmptyResult() throws Exception {
        when(systemPrinterService.getAllSystemPrintersList())
                .thenReturn(Collections.emptyList());

        List<SystemPrinterDto> result = controller.getAllSystemPrintersList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getAllSystemPrintersListThrowsException() throws Exception {
        when(systemPrinterService.getAllSystemPrintersList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getAllSystemPrintersList());
    }

    @Test
    void saveOrUpateSystemPrintersSuccess() throws Exception {
        SystemPrinterDto dto = createMockSystemPrinterDto();
        when(systemPrinterService.saveOrUpateSystemPrinters(any(SystemPrinterDto.class)))
                .thenReturn(dto);

        SystemPrinterDto result = controller.saveOrUpateSystemPrinters(dto);

        assertNotNull(result);
        verify(systemPrinterService, times(1)).saveOrUpateSystemPrinters(any(SystemPrinterDto.class));
    }

    @Test
    void saveOrUpateSystemPrintersThrowsException() throws Exception {
        SystemPrinterDto dto = createMockSystemPrinterDto();
        when(systemPrinterService.saveOrUpateSystemPrinters(any(SystemPrinterDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpateSystemPrinters(dto));
    }

    @Test
    void getCheckPrinterListSuccess() throws Exception {
        List<SystemPrinterDto> mockList = createMockSystemPrinterList();
        when(systemPrinterService.getCheckPrinterList(anyInt(), anyString()))
                .thenReturn(mockList);

        List<SystemPrinterDto> result = controller.getCheckPrinterList(1, "type");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(systemPrinterService, times(1)).getCheckPrinterList(anyInt(), anyString());
    }

    @Test
    void getCheckPrinterListEmptyResult() throws Exception {
        when(systemPrinterService.getCheckPrinterList(anyInt(), anyString()))
                .thenReturn(Collections.emptyList());

        List<SystemPrinterDto> result = controller.getCheckPrinterList(1, "type");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getCheckPrinterListThrowsException() throws Exception {
        when(systemPrinterService.getCheckPrinterList(anyInt(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getCheckPrinterList(1, "type"));
    }

    @Test
    void getAllSystemPrintersListReturnsNull() throws Exception {
        when(systemPrinterService.getAllSystemPrintersList())
                .thenReturn(null);

        List<SystemPrinterDto> result = controller.getAllSystemPrintersList();

        assertNull(result);
    }

    @Test
    void getCheckPrinterListReturnsNull() throws Exception {
        when(systemPrinterService.getCheckPrinterList(anyInt(), anyString()))
                .thenReturn(null);

        List<SystemPrinterDto> result = controller.getCheckPrinterList(1, "type");

        assertNull(result);
    }

    @Test
    void saveOrUpateSystemPrintersWithNullDto() throws Exception {
        when(systemPrinterService.saveOrUpateSystemPrinters(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpateSystemPrinters(null));
    }

    @Test
    void getCheckPrinterListThrowsNullPointerException() throws Exception {
        when(systemPrinterService.getCheckPrinterList(anyInt(), anyString()))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getCheckPrinterList(1, "type"));
    }

    private List<SystemPrinterDto> createMockSystemPrinterList() {
        List<SystemPrinterDto> list = new ArrayList<>();
        SystemPrinterDto dto1 = new SystemPrinterDto();
        list.add(dto1);

        SystemPrinterDto dto2 = new SystemPrinterDto();
        list.add(dto2);

        return list;
    }

    private SystemPrinterDto createMockSystemPrinterDto() {
        SystemPrinterDto dto = new SystemPrinterDto();
        return dto;
    }
}
