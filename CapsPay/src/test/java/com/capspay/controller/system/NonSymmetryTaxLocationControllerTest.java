package com.capspay.controller.system;

import com.capspay.dto.system.NonSymmetryTaxLocationDto;
import com.capspay.service.system.NonSymmetryTaxLocationService;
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
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class NonSymmetryTaxLocationControllerTest {

    @Mock
    private NonSymmetryTaxLocationService nonSymmetryTaxLocationService;

    @InjectMocks
    private NonSymmetryTaxLocationController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getNonSymmetryTaxLocationListSuccess() throws Exception {
        List<NonSymmetryTaxLocationDto> mockList = createMockNonSymmetryTaxLocationList();
        when(nonSymmetryTaxLocationService.getNonSymmetryTaxLocationList())
                .thenReturn(mockList);

        List<NonSymmetryTaxLocationDto> result = controller.getNonSymmetryTaxLocationList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(nonSymmetryTaxLocationService, times(1)).getNonSymmetryTaxLocationList();
    }

    @Test
    void getNonSymmetryTaxLocationListEmptyResult() throws Exception {
        when(nonSymmetryTaxLocationService.getNonSymmetryTaxLocationList())
                .thenReturn(Collections.emptyList());

        List<NonSymmetryTaxLocationDto> result = controller.getNonSymmetryTaxLocationList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getNonSymmetryTaxLocationListThrowsException() throws Exception {
        when(nonSymmetryTaxLocationService.getNonSymmetryTaxLocationList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getNonSymmetryTaxLocationList());
    }

    @Test
    void saveOrUpdateNonSymmetryTaxLocationSuccess() throws Exception {
        NonSymmetryTaxLocationDto mockDto = new NonSymmetryTaxLocationDto();
        mockDto.setNonSymmetryTaxLocationId(1);
        when(nonSymmetryTaxLocationService.saveOrUpdateNonSymmetryTaxLocation(any(NonSymmetryTaxLocationDto.class)))
                .thenReturn(mockDto);

        NonSymmetryTaxLocationDto result = controller.saveOrUpdateNonSymmetryTaxLocation(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getNonSymmetryTaxLocationId());
        verify(nonSymmetryTaxLocationService, times(1)).saveOrUpdateNonSymmetryTaxLocation(any(NonSymmetryTaxLocationDto.class));
    }

    @Test
    void saveOrUpdateNonSymmetryTaxLocationThrowsException() throws Exception {
        NonSymmetryTaxLocationDto mockDto = new NonSymmetryTaxLocationDto();
        when(nonSymmetryTaxLocationService.saveOrUpdateNonSymmetryTaxLocation(any(NonSymmetryTaxLocationDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateNonSymmetryTaxLocation(mockDto));
    }

    @Test
    void setNonSymmetryTaxLocationServiceTest() {
        NonSymmetryTaxLocationService newService = mock(NonSymmetryTaxLocationService.class);
        assertDoesNotThrow(() -> controller.setNonSymmetryTaxLocationService(newService));
    }

    private List<NonSymmetryTaxLocationDto> createMockNonSymmetryTaxLocationList() {
        List<NonSymmetryTaxLocationDto> list = new ArrayList<>();
        NonSymmetryTaxLocationDto dto1 = new NonSymmetryTaxLocationDto();
        dto1.setNonSymmetryTaxLocationId(1);
        list.add(dto1);

        NonSymmetryTaxLocationDto dto2 = new NonSymmetryTaxLocationDto();
        dto2.setNonSymmetryTaxLocationId(2);
        list.add(dto2);

        return list;
    }
}
