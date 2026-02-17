package com.capspay.controller.eor;

import com.capspay.dto.eor.EorDto;
import com.capspay.dto.eor.EorStatusDto;
import com.capspay.service.eor.EorService;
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
class EorControllerTest {

    @Mock
    private EorService eorService;

    @InjectMocks
    private EorController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getEorListSuccess() throws Exception {
        List<EorDto> mockList = createMockEorList();
        when(eorService.getEorList())
                .thenReturn(mockList);

        List<EorDto> result = controller.getEorList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(eorService, times(1)).getEorList();
    }

    @Test
    void getEorListEmptyResult() throws Exception {
        when(eorService.getEorList())
                .thenReturn(Collections.emptyList());

        List<EorDto> result = controller.getEorList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getEorListThrowsException() throws Exception {
        when(eorService.getEorList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getEorList());
    }

    @Test
    void saveOrUpdateEorSuccess() throws Exception {
        EorDto dto = createMockEorDto();
        when(eorService.saveOrUpdateEor(any(EorDto.class)))
                .thenReturn(dto);

        EorDto result = controller.saveOrUpdateEor(dto);

        assertNotNull(result);
        verify(eorService, times(1)).saveOrUpdateEor(any(EorDto.class));
    }

    @Test
    void saveOrUpdateEorThrowsException() throws Exception {
        EorDto dto = createMockEorDto();
        when(eorService.saveOrUpdateEor(any(EorDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateEor(dto));
    }

    @Test
    void getEorComboListSuccess() throws Exception {
        List<EorDto> mockList = createMockEorList();
        when(eorService.getEorComboList(anyString()))
                .thenReturn(mockList);

        List<EorDto> result = controller.getEorComboList("filter");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(eorService, times(1)).getEorComboList(anyString());
    }

    @Test
    void getEorComboListEmptyResult() throws Exception {
        when(eorService.getEorComboList(anyString()))
                .thenReturn(Collections.emptyList());

        List<EorDto> result = controller.getEorComboList("filter");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getEorComboListThrowsException() throws Exception {
        when(eorService.getEorComboList(anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getEorComboList("filter"));
    }

    @Test
    void getEorStatusListSuccess() throws Exception {
        List<EorStatusDto> mockList = createMockEorStatusList();
        when(eorService.getEorStatusList(anyInt()))
                .thenReturn(mockList);

        List<EorStatusDto> result = controller.getEorStatusList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(eorService, times(1)).getEorStatusList(anyInt());
    }

    @Test
    void getEorStatusListEmptyResult() throws Exception {
        when(eorService.getEorStatusList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<EorStatusDto> result = controller.getEorStatusList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getEorStatusListThrowsException() throws Exception {
        when(eorService.getEorStatusList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getEorStatusList(1));
    }

    @Test
    void setEorServiceTest() {
        EorService newService = mock(EorService.class);
        controller.setEorService(newService);
        assertDoesNotThrow(() -> controller.setEorService(newService));
    }

    @Test
    void getEorListReturnsNull() throws Exception {
        when(eorService.getEorList())
                .thenReturn(null);

        List<EorDto> result = controller.getEorList();

        assertNull(result);
    }

    @Test
    void saveOrUpdateEorWithNullDto() throws Exception {
        when(eorService.saveOrUpdateEor(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateEor(null));
    }

    @Test
    void getEorComboListWithNullFilter() throws Exception {
        List<EorDto> mockList = createMockEorList();
        when(eorService.getEorComboList(null))
                .thenReturn(mockList);

        List<EorDto> result = controller.getEorComboList(null);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getEorStatusListReturnsNull() throws Exception {
        when(eorService.getEorStatusList(anyInt()))
                .thenReturn(null);

        List<EorStatusDto> result = controller.getEorStatusList(1);

        assertNull(result);
    }

    private List<EorDto> createMockEorList() {
        List<EorDto> list = new ArrayList<>();
        EorDto dto1 = new EorDto();
        list.add(dto1);

        EorDto dto2 = new EorDto();
        list.add(dto2);

        return list;
    }

    private List<EorStatusDto> createMockEorStatusList() {
        List<EorStatusDto> list = new ArrayList<>();
        EorStatusDto dto1 = new EorStatusDto();
        list.add(dto1);

        EorStatusDto dto2 = new EorStatusDto();
        list.add(dto2);

        return list;
    }

    private EorDto createMockEorDto() {
        return new EorDto();
    }
}
