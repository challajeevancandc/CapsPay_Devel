package com.capspay.controller.system;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.system.TaxStatesDto;
import com.capspay.service.system.TaxStatesService;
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
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class TaxStatesControllerTest {

    @Mock
    private TaxStatesService taxStateService;

    @Mock
    private CommonDao commonDao;

    @InjectMocks
    private TaxStatesController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getAllTaxStatesValuesSuccess() throws Exception {
        List<TaxStatesDto> mockList = createMockTaxStatesList();
        when(taxStateService.getAllTaxStatesValues())
                .thenReturn(mockList);

        List<TaxStatesDto> result = controller.getAllTaxStatesValues();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(taxStateService, times(1)).getAllTaxStatesValues();
    }

    @Test
    void getAllTaxStatesValuesEmptyResult() throws Exception {
        when(taxStateService.getAllTaxStatesValues())
                .thenReturn(Collections.emptyList());

        List<TaxStatesDto> result = controller.getAllTaxStatesValues();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getAllTaxStatesValuesThrowsException() throws Exception {
        when(taxStateService.getAllTaxStatesValues())
                .thenThrow(new RuntimeException("Service error"));

        List<TaxStatesDto> result = controller.getAllTaxStatesValues();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateTaxStateSuccess() throws Exception {
        List<TaxStatesDto> mockList = createMockTaxStatesList();
        when(taxStateService.saveOrUpdateTaxState(anyList()))
                .thenReturn(mockList);

        List<TaxStatesDto> result = controller.saveOrUpdateTaxState(mockList);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(taxStateService, times(1)).saveOrUpdateTaxState(anyList());
    }

    @Test
    void saveOrUpdateTaxStateEmptyList() throws Exception {
        when(taxStateService.saveOrUpdateTaxState(anyList()))
                .thenReturn(Collections.emptyList());

        List<TaxStatesDto> result = controller.saveOrUpdateTaxState(Collections.emptyList());

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateTaxStateThrowsException() throws Exception {
        List<TaxStatesDto> mockList = createMockTaxStatesList();
        when(taxStateService.saveOrUpdateTaxState(anyList()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateTaxState(mockList));
    }

    private List<TaxStatesDto> createMockTaxStatesList() {
        List<TaxStatesDto> list = new ArrayList<>();
        TaxStatesDto dto1 = new TaxStatesDto();
        dto1.setTaxStateId(1);
        list.add(dto1);

        TaxStatesDto dto2 = new TaxStatesDto();
        dto2.setTaxStateId(2);
        list.add(dto2);

        return list;
    }
}
