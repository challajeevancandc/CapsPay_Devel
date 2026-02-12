package com.capspay.controller.system;

import com.capspay.dto.system.PayTypeMappingDto;
import com.capspay.service.system.PayTypeMappingService;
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
class PayTypeMappingControllerTest {

    @Mock
    private PayTypeMappingService payTypeMappingService;

    @InjectMocks
    private PayTypeMappingController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getPayTypeMappingListSuccess() throws Exception {
        List<PayTypeMappingDto> mockList = createMockPayTypeMappingList();
        when(payTypeMappingService.getPayTypeMappingList())
                .thenReturn(mockList);

        List<PayTypeMappingDto> result = controller.getPayTypeMappingList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(payTypeMappingService, times(1)).getPayTypeMappingList();
    }

    @Test
    void getPayTypeMappingListEmptyResult() throws Exception {
        when(payTypeMappingService.getPayTypeMappingList())
                .thenReturn(Collections.emptyList());

        List<PayTypeMappingDto> result = controller.getPayTypeMappingList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getPayTypeMappingListThrowsException() throws Exception {
        when(payTypeMappingService.getPayTypeMappingList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getPayTypeMappingList());
    }

    @Test
    void saveOrUpdatePayTypeMappingSuccess() throws Exception {
        PayTypeMappingDto dto = createMockPayTypeMappingDto();
        when(payTypeMappingService.saveOrUpdatePayTypeMapping(any(PayTypeMappingDto.class)))
                .thenReturn(dto);

        PayTypeMappingDto result = controller.saveOrUpdatePayTypeMapping(dto);

        assertNotNull(result);
        verify(payTypeMappingService, times(1)).saveOrUpdatePayTypeMapping(any(PayTypeMappingDto.class));
    }

    @Test
    void saveOrUpdatePayTypeMappingThrowsException() throws Exception {
        PayTypeMappingDto dto = createMockPayTypeMappingDto();
        when(payTypeMappingService.saveOrUpdatePayTypeMapping(any(PayTypeMappingDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdatePayTypeMapping(dto));
    }

    @Test
    void getPayTypeMappingListReturnsNull() throws Exception {
        when(payTypeMappingService.getPayTypeMappingList())
                .thenReturn(null);

        List<PayTypeMappingDto> result = controller.getPayTypeMappingList();

        assertNull(result);
    }

    @Test
    void getPayTypeMappingListMultipleCalls() throws Exception {
        List<PayTypeMappingDto> mockList = createMockPayTypeMappingList();
        when(payTypeMappingService.getPayTypeMappingList())
                .thenReturn(mockList);

        controller.getPayTypeMappingList();
        controller.getPayTypeMappingList();

        verify(payTypeMappingService, times(2)).getPayTypeMappingList();
    }

    @Test
    void saveOrUpdatePayTypeMappingMultipleCalls() throws Exception {
        PayTypeMappingDto dto = createMockPayTypeMappingDto();
        when(payTypeMappingService.saveOrUpdatePayTypeMapping(any(PayTypeMappingDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdatePayTypeMapping(dto);
        controller.saveOrUpdatePayTypeMapping(dto);

        verify(payTypeMappingService, times(2)).saveOrUpdatePayTypeMapping(any(PayTypeMappingDto.class));
    }

    @Test
    void getPayTypeMappingListThrowsNullPointerException() throws Exception {
        when(payTypeMappingService.getPayTypeMappingList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getPayTypeMappingList());
    }

    @Test
    void saveOrUpdatePayTypeMappingThrowsNullPointerException() throws Exception {
        PayTypeMappingDto dto = createMockPayTypeMappingDto();
        when(payTypeMappingService.saveOrUpdatePayTypeMapping(any(PayTypeMappingDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdatePayTypeMapping(dto));
    }

    @Test
    void getPayTypeMappingListWithSingleItem() throws Exception {
        List<PayTypeMappingDto> singleList = new ArrayList<>();
        PayTypeMappingDto dto = new PayTypeMappingDto();
        singleList.add(dto);

        when(payTypeMappingService.getPayTypeMappingList())
                .thenReturn(singleList);

        List<PayTypeMappingDto> result = controller.getPayTypeMappingList();

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdatePayTypeMappingReturnsNull() throws Exception {
        PayTypeMappingDto dto = createMockPayTypeMappingDto();
        when(payTypeMappingService.saveOrUpdatePayTypeMapping(any(PayTypeMappingDto.class)))
                .thenReturn(null);

        PayTypeMappingDto result = controller.saveOrUpdatePayTypeMapping(dto);

        assertNull(result);
    }

    @Test
    void getPayTypeMappingListServiceFailureOnSecondCall() throws Exception {
        List<PayTypeMappingDto> mockList = createMockPayTypeMappingList();
        when(payTypeMappingService.getPayTypeMappingList())
                .thenReturn(mockList)
                .thenThrow(new RuntimeException("Service failure"));

        List<PayTypeMappingDto> result = controller.getPayTypeMappingList();
        assertNotNull(result);

        assertThrows(RuntimeException.class, () -> controller.getPayTypeMappingList());
    }

    @Test
    void saveOrUpdatePayTypeMappingServiceFailureOnSecondCall() throws Exception {
        PayTypeMappingDto dto = createMockPayTypeMappingDto();
        when(payTypeMappingService.saveOrUpdatePayTypeMapping(any(PayTypeMappingDto.class)))
                .thenReturn(dto)
                .thenThrow(new RuntimeException("Service failure"));

        PayTypeMappingDto result = controller.saveOrUpdatePayTypeMapping(dto);
        assertNotNull(result);

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdatePayTypeMapping(dto));
    }

    @Test
    void getPayTypeMappingListThrowsIllegalArgumentException() throws Exception {
        when(payTypeMappingService.getPayTypeMappingList())
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getPayTypeMappingList());
    }

    @Test
    void saveOrUpdatePayTypeMappingThrowsIllegalArgumentException() throws Exception {
        PayTypeMappingDto dto = createMockPayTypeMappingDto();
        when(payTypeMappingService.saveOrUpdatePayTypeMapping(any(PayTypeMappingDto.class)))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.saveOrUpdatePayTypeMapping(dto));
    }

    @Test
    void getPayTypeMappingListWithLargeResultSet() throws Exception {
        List<PayTypeMappingDto> largeList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            PayTypeMappingDto dto = new PayTypeMappingDto();
            largeList.add(dto);
        }

        when(payTypeMappingService.getPayTypeMappingList())
                .thenReturn(largeList);

        List<PayTypeMappingDto> result = controller.getPayTypeMappingList();

        assertNotNull(result);
        assertEquals(100, result.size());
    }

    @Test
    void saveOrUpdatePayTypeMappingWithNullDto() throws Exception {
        when(payTypeMappingService.saveOrUpdatePayTypeMapping(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdatePayTypeMapping(null));
    }

    @Test
    void getPayTypeMappingListVerifyServiceCalled() throws Exception {
        List<PayTypeMappingDto> mockList = createMockPayTypeMappingList();
        when(payTypeMappingService.getPayTypeMappingList())
                .thenReturn(mockList);

        controller.getPayTypeMappingList();

        verify(payTypeMappingService, atLeastOnce()).getPayTypeMappingList();
    }

    @Test
    void saveOrUpdatePayTypeMappingVerifyServiceCalled() throws Exception {
        PayTypeMappingDto dto = createMockPayTypeMappingDto();
        when(payTypeMappingService.saveOrUpdatePayTypeMapping(any(PayTypeMappingDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdatePayTypeMapping(dto);

        verify(payTypeMappingService, atLeastOnce()).saveOrUpdatePayTypeMapping(any(PayTypeMappingDto.class));
    }

    private List<PayTypeMappingDto> createMockPayTypeMappingList() {
        List<PayTypeMappingDto> list = new ArrayList<>();
        PayTypeMappingDto dto1 = new PayTypeMappingDto();
        list.add(dto1);

        PayTypeMappingDto dto2 = new PayTypeMappingDto();
        list.add(dto2);

        return list;
    }

    private PayTypeMappingDto createMockPayTypeMappingDto() {
        PayTypeMappingDto dto = new PayTypeMappingDto();
        return dto;
    }
}
