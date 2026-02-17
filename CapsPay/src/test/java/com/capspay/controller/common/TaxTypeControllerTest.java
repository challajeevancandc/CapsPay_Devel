package com.capspay.controller.common;

import com.capspay.dto.common.TaxTypeDto;
import com.capspay.service.common.TaxTypeService;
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
class TaxTypeControllerTest {

    @Mock
    private TaxTypeService taxTypeService;

    @InjectMocks
    private TaxTypeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getTaxTypeComboListSuccess() throws Exception {
        List<TaxTypeDto> mockList = createMockTaxTypeList();
        when(taxTypeService.getTaxTypeComboList())
                .thenReturn(mockList);

        List<TaxTypeDto> result = controller.getTaxTypeComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(taxTypeService, times(1)).getTaxTypeComboList();
    }

    @Test
    void getTaxTypeComboListEmptyResult() throws Exception {
        when(taxTypeService.getTaxTypeComboList())
                .thenReturn(Collections.emptyList());

        List<TaxTypeDto> result = controller.getTaxTypeComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getTaxTypeComboListThrowsException() throws Exception {
        when(taxTypeService.getTaxTypeComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getTaxTypeComboList());
    }

    @Test
    void getTaxTypeSearchListSuccess() throws Exception {
        List<TaxTypeDto> mockList = createMockTaxTypeList();
        when(taxTypeService.getTaxTypeSearchList(anyString(), anyString(), anyInt(), anyInt(), anyString(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<TaxTypeDto> result = controller.getTaxTypeSearchList("type", "value", 1, 0, "CA", 1, 0, 0, 0);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(taxTypeService, times(1)).getTaxTypeSearchList(anyString(), anyString(), anyInt(), anyInt(), anyString(), anyInt(), anyInt(), anyInt(), anyInt());
    }

    @Test
    void getTaxTypeSearchListWithEmptyParamValue() throws Exception {
        List<TaxTypeDto> result = controller.getTaxTypeSearchList("type", "", 1, 0, "CA", 1, 0, 0, 0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
        verify(taxTypeService, never()).getTaxTypeSearchList(anyString(), anyString(), anyInt(), anyInt(), anyString(), anyInt(), anyInt(), anyInt(), anyInt());
    }

    @Test
    void getTaxTypeSearchListWithNullParamValue() throws Exception {
        List<TaxTypeDto> result = controller.getTaxTypeSearchList("type", null, 1, 0, "CA", 1, 0, 0, 0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
        verify(taxTypeService, never()).getTaxTypeSearchList(anyString(), anyString(), anyInt(), anyInt(), anyString(), anyInt(), anyInt(), anyInt(), anyInt());
    }

    @Test
    void getTaxTypeSearchListEmptyResult() throws Exception {
        when(taxTypeService.getTaxTypeSearchList(anyString(), anyString(), anyInt(), anyInt(), anyString(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<TaxTypeDto> result = controller.getTaxTypeSearchList("type", "value", 1, 0, "CA", 1, 0, 0, 0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getTaxTypeSearchListThrowsException() throws Exception {
        when(taxTypeService.getTaxTypeSearchList(anyString(), anyString(), anyInt(), anyInt(), anyString(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getTaxTypeSearchList("type", "value", 1, 0, "CA", 1, 0, 0, 0));
    }

    @Test
    void setTaxTypeServiceTest() {
        TaxTypeService newService = mock(TaxTypeService.class);
        controller.setTaxTypeService(newService);
        assertDoesNotThrow(() -> controller.setTaxTypeService(newService));
    }

    @Test
    void getTaxTypeComboListReturnsNull() throws Exception {
        when(taxTypeService.getTaxTypeComboList())
                .thenReturn(null);

        List<TaxTypeDto> result = controller.getTaxTypeComboList();

        assertNull(result);
    }

    @Test
    void getTaxTypeSearchListReturnsNull() throws Exception {
        when(taxTypeService.getTaxTypeSearchList(anyString(), anyString(), anyInt(), anyInt(), anyString(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(null);

        List<TaxTypeDto> result = controller.getTaxTypeSearchList("type", "value", 1, 0, "CA", 1, 0, 0, 0);

        assertNull(result);
    }

    @Test
    void getTaxTypeSearchListWithNullParameters() throws Exception {
        List<TaxTypeDto> mockList = createMockTaxTypeList();
        when(taxTypeService.getTaxTypeSearchList(isNull(), anyString(), anyInt(), anyInt(), isNull(), anyInt(), anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<TaxTypeDto> result = controller.getTaxTypeSearchList(null, "value", 1, 0, null, 1, 0, 0, 0);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    private List<TaxTypeDto> createMockTaxTypeList() {
        List<TaxTypeDto> list = new ArrayList<>();
        TaxTypeDto dto1 = new TaxTypeDto();
        list.add(dto1);

        TaxTypeDto dto2 = new TaxTypeDto();
        list.add(dto2);

        return list;
    }
}
