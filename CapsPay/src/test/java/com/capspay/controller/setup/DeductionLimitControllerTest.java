package com.capspay.controller.setup;

import com.capspay.dto.setup.DeductionLimitDto;
import com.capspay.service.setup.DeductionLimitService;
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
class DeductionLimitControllerTest {

    @Mock
    private DeductionLimitService deductionLimitService;

    @InjectMocks
    private DeductionLimitController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getDeductionLimitListSuccess() throws Exception {
        List<DeductionLimitDto> mockList = createMockDeductionLimitList();
        when(deductionLimitService.getDeductionLimitList())
                .thenReturn(mockList);

        List<DeductionLimitDto> result = controller.getDeductionLimitList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(deductionLimitService, times(1)).getDeductionLimitList();
    }

    @Test
    void getDeductionLimitListEmptyResult() throws Exception {
        when(deductionLimitService.getDeductionLimitList())
                .thenReturn(Collections.emptyList());

        List<DeductionLimitDto> result = controller.getDeductionLimitList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getDeductionLimitListThrowsException() throws Exception {
        when(deductionLimitService.getDeductionLimitList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getDeductionLimitList());
    }

    @Test
    void saveOrUpdateDeductionLimitSuccess() throws Exception {
        DeductionLimitDto dto = createMockDeductionLimitDto();
        when(deductionLimitService.saveOrUpateDeductionLimit(any(DeductionLimitDto.class)))
                .thenReturn(dto);

        DeductionLimitDto result = controller.saveOrUpdateDeductionLimit(dto);

        assertNotNull(result);
        verify(deductionLimitService, times(1)).saveOrUpateDeductionLimit(any(DeductionLimitDto.class));
    }

    @Test
    void saveOrUpdateDeductionLimitThrowsException() throws Exception {
        DeductionLimitDto dto = createMockDeductionLimitDto();
        when(deductionLimitService.saveOrUpateDeductionLimit(any(DeductionLimitDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateDeductionLimit(dto));
    }

    @Test
    void setDeductionLimitServiceTest() {
        DeductionLimitService newService = mock(DeductionLimitService.class);
        controller.setDeductionLimitService(newService);
        assertDoesNotThrow(() -> controller.setDeductionLimitService(newService));
    }

    @Test
    void getDeductionLimitListReturnsNull() throws Exception {
        when(deductionLimitService.getDeductionLimitList())
                .thenReturn(null);

        List<DeductionLimitDto> result = controller.getDeductionLimitList();

        assertNull(result);
    }

    @Test
    void getDeductionLimitListMultipleCalls() throws Exception {
        List<DeductionLimitDto> mockList = createMockDeductionLimitList();
        when(deductionLimitService.getDeductionLimitList())
                .thenReturn(mockList);

        controller.getDeductionLimitList();
        controller.getDeductionLimitList();

        verify(deductionLimitService, times(2)).getDeductionLimitList();
    }

    @Test
    void saveOrUpdateDeductionLimitMultipleCalls() throws Exception {
        DeductionLimitDto dto = createMockDeductionLimitDto();
        when(deductionLimitService.saveOrUpateDeductionLimit(any(DeductionLimitDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateDeductionLimit(dto);
        controller.saveOrUpdateDeductionLimit(dto);

        verify(deductionLimitService, times(2)).saveOrUpateDeductionLimit(any(DeductionLimitDto.class));
    }

    @Test
    void setDeductionLimitServiceWithNull() {
        assertDoesNotThrow(() -> controller.setDeductionLimitService(null));
    }

    @Test
    void getDeductionLimitListThrowsNullPointerException() throws Exception {
        when(deductionLimitService.getDeductionLimitList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getDeductionLimitList());
    }

    @Test
    void saveOrUpdateDeductionLimitThrowsNullPointerException() throws Exception {
        DeductionLimitDto dto = createMockDeductionLimitDto();
        when(deductionLimitService.saveOrUpateDeductionLimit(any(DeductionLimitDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateDeductionLimit(dto));
    }

    @Test
    void getDeductionLimitListWithSingleItem() throws Exception {
        List<DeductionLimitDto> singleList = new ArrayList<>();
        DeductionLimitDto dto = new DeductionLimitDto();
        singleList.add(dto);

        when(deductionLimitService.getDeductionLimitList())
                .thenReturn(singleList);

        List<DeductionLimitDto> result = controller.getDeductionLimitList();

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateDeductionLimitReturnsNull() throws Exception {
        DeductionLimitDto dto = createMockDeductionLimitDto();
        when(deductionLimitService.saveOrUpateDeductionLimit(any(DeductionLimitDto.class)))
                .thenReturn(null);

        DeductionLimitDto result = controller.saveOrUpdateDeductionLimit(dto);

        assertNull(result);
    }

    @Test
    void getDeductionLimitListServiceFailureOnSecondCall() throws Exception {
        List<DeductionLimitDto> mockList = createMockDeductionLimitList();
        when(deductionLimitService.getDeductionLimitList())
                .thenReturn(mockList)
                .thenThrow(new RuntimeException("Service failure"));

        List<DeductionLimitDto> result = controller.getDeductionLimitList();
        assertNotNull(result);

        assertThrows(RuntimeException.class, () -> controller.getDeductionLimitList());
    }

    @Test
    void saveOrUpdateDeductionLimitServiceFailureOnSecondCall() throws Exception {
        DeductionLimitDto dto = createMockDeductionLimitDto();
        when(deductionLimitService.saveOrUpateDeductionLimit(any(DeductionLimitDto.class)))
                .thenReturn(dto)
                .thenThrow(new RuntimeException("Service failure"));

        DeductionLimitDto result = controller.saveOrUpdateDeductionLimit(dto);
        assertNotNull(result);

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateDeductionLimit(dto));
    }

    @Test
    void getDeductionLimitListThrowsIllegalArgumentException() throws Exception {
        when(deductionLimitService.getDeductionLimitList())
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getDeductionLimitList());
    }

    @Test
    void saveOrUpdateDeductionLimitThrowsIllegalArgumentException() throws Exception {
        DeductionLimitDto dto = createMockDeductionLimitDto();
        when(deductionLimitService.saveOrUpateDeductionLimit(any(DeductionLimitDto.class)))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.saveOrUpdateDeductionLimit(dto));
    }

    @Test
    void getDeductionLimitListWithLargeResultSet() throws Exception {
        List<DeductionLimitDto> largeList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            DeductionLimitDto dto = new DeductionLimitDto();
            largeList.add(dto);
        }

        when(deductionLimitService.getDeductionLimitList())
                .thenReturn(largeList);

        List<DeductionLimitDto> result = controller.getDeductionLimitList();

        assertNotNull(result);
        assertEquals(100, result.size());
    }

    @Test
    void saveOrUpdateDeductionLimitWithNullDto() throws Exception {
        when(deductionLimitService.saveOrUpateDeductionLimit(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateDeductionLimit(null));
    }

    @Test
    void getDeductionLimitListVerifyServiceCalled() throws Exception {
        List<DeductionLimitDto> mockList = createMockDeductionLimitList();
        when(deductionLimitService.getDeductionLimitList())
                .thenReturn(mockList);

        controller.getDeductionLimitList();

        verify(deductionLimitService, atLeastOnce()).getDeductionLimitList();
    }

    @Test
    void saveOrUpdateDeductionLimitVerifyServiceCalled() throws Exception {
        DeductionLimitDto dto = createMockDeductionLimitDto();
        when(deductionLimitService.saveOrUpateDeductionLimit(any(DeductionLimitDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateDeductionLimit(dto);

        verify(deductionLimitService, atLeastOnce()).saveOrUpateDeductionLimit(any(DeductionLimitDto.class));
    }

    private List<DeductionLimitDto> createMockDeductionLimitList() {
        List<DeductionLimitDto> list = new ArrayList<>();
        DeductionLimitDto dto1 = new DeductionLimitDto();
        list.add(dto1);

        DeductionLimitDto dto2 = new DeductionLimitDto();
        list.add(dto2);

        return list;
    }

    private DeductionLimitDto createMockDeductionLimitDto() {
        DeductionLimitDto dto = new DeductionLimitDto();
        return dto;
    }
}
