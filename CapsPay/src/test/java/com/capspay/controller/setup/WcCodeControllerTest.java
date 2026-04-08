package com.capspay.controller.setup;

import com.capspay.dto.combo.WcCodeComboDto;
import com.capspay.dto.setup.WcCodeDto;
import com.capspay.service.setup.WcCodeService;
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
class WcCodeControllerTest {

    @Mock
    private WcCodeService wcCodeService;

    @InjectMocks
    private WcCodeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getWcCodeListSuccess() throws Exception {
        List<WcCodeDto> mockList = createMockWcCodeList();
        when(wcCodeService.getWcCodeList())
                .thenReturn(mockList);

        List<WcCodeDto> result = controller.getWcCodeList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(wcCodeService, times(1)).getWcCodeList();
    }

    @Test
    void getWcCodeListEmptyResult() throws Exception {
        when(wcCodeService.getWcCodeList())
                .thenReturn(Collections.emptyList());

        List<WcCodeDto> result = controller.getWcCodeList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getWcCodeListThrowsException() throws Exception {
        when(wcCodeService.getWcCodeList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getWcCodeList());
    }

    @Test
    void saveOrUpdateWcCodeSuccess() throws Exception {
        WcCodeDto dto = createMockWcCodeDto();
        when(wcCodeService.saveOrUpdateWcCode(any(WcCodeDto.class)))
                .thenReturn(dto);

        WcCodeDto result = controller.saveOrUpdateWcCode(dto);

        assertNotNull(result);
        assertTrue(result.getSuccess());
        verify(wcCodeService, times(1)).saveOrUpdateWcCode(any(WcCodeDto.class));
    }

    @Test
    void saveOrUpdateWcCodeThrowsException() throws Exception {
        WcCodeDto dto = createMockWcCodeDto();
        when(wcCodeService.saveOrUpdateWcCode(any(WcCodeDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateWcCode(dto));
    }

    @Test
    void getWcCodeComboListSuccess() throws Exception {
        List<WcCodeComboDto> mockList = createMockWcCodeComboList();
        when(wcCodeService.getWcCodeComboList(anyString()))
                .thenReturn(mockList);

        List<WcCodeComboDto> result = controller.getWcCodeComboList("filter");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(wcCodeService, times(1)).getWcCodeComboList(anyString());
    }

    @Test
    void getWcCodeComboListEmptyResult() throws Exception {
        when(wcCodeService.getWcCodeComboList(anyString()))
                .thenReturn(Collections.emptyList());

        List<WcCodeComboDto> result = controller.getWcCodeComboList("filter");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getWcCodeComboListThrowsException() throws Exception {
        when(wcCodeService.getWcCodeComboList(anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getWcCodeComboList("filter"));
    }

    @Test
    void setWcCodeServiceTest() {
        WcCodeService newService = mock(WcCodeService.class);
        controller.setWcCodeService(newService);
        assertDoesNotThrow(() -> controller.setWcCodeService(newService));
    }

    @Test
    void getWcCodeListReturnsNull() throws Exception {
        when(wcCodeService.getWcCodeList())
                .thenReturn(null);

        List<WcCodeDto> result = controller.getWcCodeList();

        assertNull(result);
    }

    @Test
    void getWcCodeComboListReturnsNull() throws Exception {
        when(wcCodeService.getWcCodeComboList(anyString()))
                .thenReturn(null);

        List<WcCodeComboDto> result = controller.getWcCodeComboList("filter");

        assertNull(result);
    }

    @Test
    void saveOrUpdateWcCodeWithNullDto() throws Exception {
        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateWcCode(null));
    }

    @Test
    void getWcCodeComboListWithNullFilter() throws Exception {
        List<WcCodeComboDto> mockList = createMockWcCodeComboList();
        when(wcCodeService.getWcCodeComboList(null))
                .thenReturn(mockList);

        List<WcCodeComboDto> result = controller.getWcCodeComboList(null);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    private List<WcCodeDto> createMockWcCodeList() {
        List<WcCodeDto> list = new ArrayList<>();
        WcCodeDto dto1 = new WcCodeDto();
        list.add(dto1);

        WcCodeDto dto2 = new WcCodeDto();
        list.add(dto2);

        return list;
    }

    private List<WcCodeComboDto> createMockWcCodeComboList() {
        List<WcCodeComboDto> list = new ArrayList<>();
        WcCodeComboDto dto1 = new WcCodeComboDto();
        list.add(dto1);

        WcCodeComboDto dto2 = new WcCodeComboDto();
        list.add(dto2);

        return list;
    }

    private WcCodeDto createMockWcCodeDto() {
        WcCodeDto dto = new WcCodeDto();
        return dto;
    }
}
