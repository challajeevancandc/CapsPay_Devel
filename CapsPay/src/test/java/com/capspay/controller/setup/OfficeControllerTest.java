package com.capspay.controller.setup;

import com.capspay.dto.combo.OfficeComboDto;
import com.capspay.dto.setup.OfficeDto;
import com.capspay.service.setup.OfficeService;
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
class OfficeControllerTest {

    @Mock
    private OfficeService officeService;

    @InjectMocks
    private OfficeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getOfficesListSuccess() throws Exception {
        List<OfficeDto> mockList = createMockOfficeList();
        when(officeService.getOfficesList(anyInt()))
                .thenReturn(mockList);

        List<OfficeDto> result = controller.getOfficesList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(officeService, times(1)).getOfficesList(anyInt());
    }

    @Test
    void getOfficesListEmptyResult() throws Exception {
        when(officeService.getOfficesList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<OfficeDto> result = controller.getOfficesList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getOfficesListThrowsException() throws Exception {
        when(officeService.getOfficesList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getOfficesList(1));
    }

    @Test
    void saveOrUpdateOfficeSuccess() throws Exception {
        OfficeDto dto = createMockOfficeDto();
        when(officeService.saveOrUpdateOffice(any(OfficeDto.class)))
                .thenReturn(dto);

        OfficeDto result = controller.saveOrUpdateOffice(dto);

        assertNotNull(result);
        assertTrue(result.getSuccess());
        verify(officeService, times(1)).saveOrUpdateOffice(any(OfficeDto.class));
    }

    @Test
    void saveOrUpdateOfficeThrowsException() throws Exception {
        OfficeDto dto = createMockOfficeDto();
        when(officeService.saveOrUpdateOffice(any(OfficeDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateOffice(dto));
    }

    @Test
    void saveOrUpdateOfficeBankMappingSuccess() throws Exception {
        OfficeDto dto = createMockOfficeDto();
        when(officeService.saveOrUpdateOfficeBankMapping(any()))
                .thenReturn(null);

        OfficeDto result = controller.saveOrUpdateOfficeBankMapping(dto);

        assertNotNull(result);
        assertTrue(result.getSuccess());
        verify(officeService, times(1)).saveOrUpdateOfficeBankMapping(any());
    }

    @Test
    void saveOrUpdateOfficeBankMappingThrowsException() throws Exception {
        OfficeDto dto = createMockOfficeDto();
        when(officeService.saveOrUpdateOfficeBankMapping(any()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateOfficeBankMapping(dto));
    }

    @Test
    void getOfficeComboListSuccess() throws Exception {
        List<OfficeComboDto> mockList = createMockOfficeComboList();
        when(officeService.getOfficeComboList(anyInt()))
                .thenReturn(mockList);

        List<OfficeComboDto> result = controller.getOfficeComboList(0);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(officeService, times(1)).getOfficeComboList(anyInt());
    }

    @Test
    void getOfficeComboListEmptyResult() throws Exception {
        when(officeService.getOfficeComboList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<OfficeComboDto> result = controller.getOfficeComboList(0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getOfficeComboListThrowsException() throws Exception {
        when(officeService.getOfficeComboList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getOfficeComboList(0));
    }

    @Test
    void setOfficeServiceTest() {
        OfficeService newService = mock(OfficeService.class);
        controller.setOfficeService(newService);
        assertDoesNotThrow(() -> controller.setOfficeService(newService));
    }

    @Test
    void getOfficesListReturnsNull() throws Exception {
        when(officeService.getOfficesList(anyInt()))
                .thenReturn(null);

        List<OfficeDto> result = controller.getOfficesList(1);

        assertNull(result);
    }

    @Test
    void saveOrUpdateOfficeWithNullDto() throws Exception {
        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateOffice(null));
    }

    @Test
    void saveOrUpdateOfficeBankMappingWithNullDto() throws Exception {

        assertThrows(IllegalArgumentException.class, () -> controller.saveOrUpdateOfficeBankMapping(null));
    }

    @Test
    void getOfficeComboListReturnsNull() throws Exception {
        when(officeService.getOfficeComboList(anyInt()))
                .thenReturn(null);

        List<OfficeComboDto> result = controller.getOfficeComboList(0);

        assertNull(result);
    }

    private List<OfficeDto> createMockOfficeList() {
        List<OfficeDto> list = new ArrayList<>();
        OfficeDto dto1 = new OfficeDto();
        list.add(dto1);

        OfficeDto dto2 = new OfficeDto();
        list.add(dto2);

        return list;
    }

    private List<OfficeComboDto> createMockOfficeComboList() {
        List<OfficeComboDto> list = new ArrayList<>();
        OfficeComboDto dto1 = new OfficeComboDto();
        list.add(dto1);

        OfficeComboDto dto2 = new OfficeComboDto();
        list.add(dto2);

        return list;
    }

    private OfficeDto createMockOfficeDto() {
        OfficeDto dto = new OfficeDto();
        return dto;
    }
}
