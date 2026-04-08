package com.capspay.controller.system;

import com.capspay.dto.system.NonSymmetryTaxDto;
import com.capspay.service.system.NonSymmetryTaxService;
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
class NonSymmetryTaxControllerTest {

    @Mock
    private NonSymmetryTaxService nonSymmetryTaxService;

    @InjectMocks
    private NonSymmetryTaxController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getNonSymmetryTaxListSuccess() throws Exception {
        List<NonSymmetryTaxDto> mockList = createMockList();
        when(nonSymmetryTaxService.getNonSymmetryTaxList())
                .thenReturn(mockList);

        List<NonSymmetryTaxDto> result = controller.getNonSymmetryTaxList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(nonSymmetryTaxService, times(1)).getNonSymmetryTaxList();
    }

    @Test
    void getNonSymmetryTaxListEmptyResult() throws Exception {
        when(nonSymmetryTaxService.getNonSymmetryTaxList())
                .thenReturn(Collections.emptyList());

        List<NonSymmetryTaxDto> result = controller.getNonSymmetryTaxList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateNonSymmetryTaxSuccess() throws Exception {
        NonSymmetryTaxDto mockDto = new NonSymmetryTaxDto();
        mockDto.setNonSymmetryTaxId(1);
        when(nonSymmetryTaxService.saveOrUpdateNonSymmetryTax(any(NonSymmetryTaxDto.class)))
                .thenReturn(mockDto);

        NonSymmetryTaxDto result = controller.saveOrUpdateNonSymmetryTax(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getNonSymmetryTaxId());
        verify(nonSymmetryTaxService, times(1)).saveOrUpdateNonSymmetryTax(any(NonSymmetryTaxDto.class));
    }

    @Test
    void saveOrUpdateNonSymmetryTaxThrowsException() throws Exception {
        NonSymmetryTaxDto mockDto = new NonSymmetryTaxDto();
        when(nonSymmetryTaxService.saveOrUpdateNonSymmetryTax(any(NonSymmetryTaxDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () -> controller.saveOrUpdateNonSymmetryTax(mockDto));
    }

    private List<NonSymmetryTaxDto> createMockList() {
        List<NonSymmetryTaxDto> list = new ArrayList<>();
        NonSymmetryTaxDto dto1 = new NonSymmetryTaxDto();
        dto1.setNonSymmetryTaxId(1);
        list.add(dto1);

        NonSymmetryTaxDto dto2 = new NonSymmetryTaxDto();
        dto2.setNonSymmetryTaxId(2);
        list.add(dto2);

        return list;
    }
}

