package com.capspay.controller.setup;

import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.setup.DeductionTypeDto;
import com.capspay.service.setup.DeductionTypeService;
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
class DeductionTypeControllerTest {

    @Mock
    private DeductionTypeService deductionTypeService;

    @InjectMocks
    private DeductionTypeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getDeductionTypeListSuccess() throws Exception {
        Integer deductionClassId = 1;
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(deductionTypeService.getDeductionTypeList(deductionClassId))
                .thenReturn(mockList);

        List<DeductionTypeDto> result = controller.getDeductionTypeList(deductionClassId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(deductionTypeService, times(1)).getDeductionTypeList(deductionClassId);
    }

    @Test
    void getDeductionTypeListEmptyResult() throws Exception {
        Integer deductionClassId = 1;
        when(deductionTypeService.getDeductionTypeList(deductionClassId))
                .thenReturn(Collections.emptyList());

        List<DeductionTypeDto> result = controller.getDeductionTypeList(deductionClassId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getDeductionTypeListThrowsException() throws Exception {
        Integer deductionClassId = 1;
        when(deductionTypeService.getDeductionTypeList(deductionClassId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getDeductionTypeList(deductionClassId));
    }

    @Test
    void saveOrUpdateDeductionTypeSuccess() throws Exception {
        DeductionTypeDto dto = createMockDeductionTypeDto();
        when(deductionTypeService.saveOrUpateDeductionType(any(DeductionTypeDto.class)))
                .thenReturn(dto);

        DeductionTypeDto result = controller.saveOrUpdateDeductionType(dto);

        assertNotNull(result);
        verify(deductionTypeService, times(1)).saveOrUpateDeductionType(any(DeductionTypeDto.class));
    }

    @Test
    void saveOrUpdateDeductionTypeThrowsException() throws Exception {
        DeductionTypeDto dto = createMockDeductionTypeDto();
        when(deductionTypeService.saveOrUpateDeductionType(any(DeductionTypeDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateDeductionType(dto));
    }

    @Test
    void getDeductionTypeComboListSuccess() throws Exception {
        List<DeductionTypeComboDto> mockList = createMockDeductionTypeComboList();
        when(deductionTypeService.getDeductionTypeComboList())
                .thenReturn(mockList);

        List<DeductionTypeComboDto> result = controller.getDeductionTypeComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(deductionTypeService, times(1)).getDeductionTypeComboList();
    }

    @Test
    void getDeductionTypeComboListEmptyResult() throws Exception {
        when(deductionTypeService.getDeductionTypeComboList())
                .thenReturn(Collections.emptyList());

        List<DeductionTypeComboDto> result = controller.getDeductionTypeComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getDeductionTypeComboListThrowsException() throws Exception {
        when(deductionTypeService.getDeductionTypeComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getDeductionTypeComboList());
    }

    @Test
    void setDeductionTypeServiceTest() {
        DeductionTypeService newService = mock(DeductionTypeService.class);
        controller.setDeductionTypeService(newService);
        assertDoesNotThrow(() -> controller.setDeductionTypeService(newService));
    }

    @Test
    void getDeductionTypeListWithNullDeductionClassId() throws Exception {
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(deductionTypeService.getDeductionTypeList(null))
                .thenReturn(mockList);

        List<DeductionTypeDto> result = controller.getDeductionTypeList(null);

        assertNotNull(result);
    }

    @Test
    void getDeductionTypeListReturnsNull() throws Exception {
        Integer deductionClassId = 1;
        when(deductionTypeService.getDeductionTypeList(deductionClassId))
                .thenReturn(null);

        List<DeductionTypeDto> result = controller.getDeductionTypeList(deductionClassId);

        assertNull(result);
    }

    @Test
    void getDeductionTypeComboListReturnsNull() throws Exception {
        when(deductionTypeService.getDeductionTypeComboList())
                .thenReturn(null);

        List<DeductionTypeComboDto> result = controller.getDeductionTypeComboList();

        assertNull(result);
    }

    @Test
    void getDeductionTypeListMultipleCalls() throws Exception {
        Integer deductionClassId = 1;
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(deductionTypeService.getDeductionTypeList(deductionClassId))
                .thenReturn(mockList);

        controller.getDeductionTypeList(deductionClassId);
        controller.getDeductionTypeList(deductionClassId);

        verify(deductionTypeService, times(2)).getDeductionTypeList(deductionClassId);
    }

    @Test
    void saveOrUpdateDeductionTypeMultipleCalls() throws Exception {
        DeductionTypeDto dto = createMockDeductionTypeDto();
        when(deductionTypeService.saveOrUpateDeductionType(any(DeductionTypeDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateDeductionType(dto);
        controller.saveOrUpdateDeductionType(dto);

        verify(deductionTypeService, times(2)).saveOrUpateDeductionType(any(DeductionTypeDto.class));
    }

    @Test
    void getDeductionTypeComboListMultipleCalls() throws Exception {
        List<DeductionTypeComboDto> mockList = createMockDeductionTypeComboList();
        when(deductionTypeService.getDeductionTypeComboList())
                .thenReturn(mockList);

        controller.getDeductionTypeComboList();
        controller.getDeductionTypeComboList();

        verify(deductionTypeService, times(2)).getDeductionTypeComboList();
    }

    @Test
    void setDeductionTypeServiceWithNull() {
        assertDoesNotThrow(() -> controller.setDeductionTypeService(null));
    }

    @Test
    void getDeductionTypeListThrowsNullPointerException() throws Exception {
        Integer deductionClassId = 1;
        when(deductionTypeService.getDeductionTypeList(deductionClassId))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getDeductionTypeList(deductionClassId));
    }

    @Test
    void saveOrUpdateDeductionTypeThrowsNullPointerException() throws Exception {
        DeductionTypeDto dto = createMockDeductionTypeDto();
        when(deductionTypeService.saveOrUpateDeductionType(any(DeductionTypeDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateDeductionType(dto));
    }

    @Test
    void getDeductionTypeComboListThrowsNullPointerException() throws Exception {
        when(deductionTypeService.getDeductionTypeComboList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getDeductionTypeComboList());
    }

    @Test
    void getDeductionTypeListWithSingleItem() throws Exception {
        Integer deductionClassId = 1;
        List<DeductionTypeDto> singleList = new ArrayList<>();
        DeductionTypeDto dto = new DeductionTypeDto();
        singleList.add(dto);

        when(deductionTypeService.getDeductionTypeList(deductionClassId))
                .thenReturn(singleList);

        List<DeductionTypeDto> result = controller.getDeductionTypeList(deductionClassId);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateDeductionTypeReturnsNull() throws Exception {
        DeductionTypeDto dto = createMockDeductionTypeDto();
        when(deductionTypeService.saveOrUpateDeductionType(any(DeductionTypeDto.class)))
                .thenReturn(null);

        DeductionTypeDto result = controller.saveOrUpdateDeductionType(dto);

        assertNull(result);
    }

    @Test
    void getDeductionTypeListWithZeroDeductionClassId() throws Exception {
        Integer deductionClassId = 0;
        List<DeductionTypeDto> mockList = createMockDeductionTypeList();
        when(deductionTypeService.getDeductionTypeList(deductionClassId))
                .thenReturn(mockList);

        List<DeductionTypeDto> result = controller.getDeductionTypeList(deductionClassId);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateDeductionTypeWithNullDto() throws Exception {
        when(deductionTypeService.saveOrUpateDeductionType(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateDeductionType(null));
    }

    @Test
    void getDeductionTypeListThrowsIllegalArgumentException() throws Exception {
        Integer deductionClassId = 1;
        when(deductionTypeService.getDeductionTypeList(deductionClassId))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getDeductionTypeList(deductionClassId));
    }

    private List<DeductionTypeDto> createMockDeductionTypeList() {
        List<DeductionTypeDto> list = new ArrayList<>();
        DeductionTypeDto dto1 = new DeductionTypeDto();
        list.add(dto1);

        DeductionTypeDto dto2 = new DeductionTypeDto();
        list.add(dto2);

        return list;
    }

    private List<DeductionTypeComboDto> createMockDeductionTypeComboList() {
        List<DeductionTypeComboDto> list = new ArrayList<>();
        DeductionTypeComboDto dto1 = new DeductionTypeComboDto();
        list.add(dto1);

        DeductionTypeComboDto dto2 = new DeductionTypeComboDto();
        list.add(dto2);

        return list;
    }

    private DeductionTypeDto createMockDeductionTypeDto() {
        DeductionTypeDto dto = new DeductionTypeDto();
        return dto;
    }
}
