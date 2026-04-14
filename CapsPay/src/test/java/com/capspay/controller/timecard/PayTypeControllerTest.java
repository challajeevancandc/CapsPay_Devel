package com.capspay.controller.timecard;

import com.capspay.dto.timecard.PayTypeDto;
import com.capspay.service.timecard.PayTypeService;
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
class PayTypeControllerTest {

    @Mock
    private PayTypeService payTypeService;

    @InjectMocks
    private PayTypeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getPayTypeSearchListSuccess() throws Exception {
        List<PayTypeDto> mockList = createMockPayTypeList();
        when(payTypeService.getPayTypeSearchList(anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<PayTypeDto> result = controller.getPayTypeSearchList("payType", "test", 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(payTypeService, times(1)).getPayTypeSearchList(anyString(), anyString(), anyInt());
    }

    @Test
    void getPayTypeSearchListWithNullValues() throws Exception {
        List<PayTypeDto> mockList = createMockPayTypeList();
        when(payTypeService.getPayTypeSearchList(anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<PayTypeDto> result = controller.getPayTypeSearchList("", "", 0);

        assertNotNull(result);
    }

    @Test
    void getPayTypeSearchListEmptyResult() throws Exception {
        when(payTypeService.getPayTypeSearchList(anyString(), anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<PayTypeDto> result = controller.getPayTypeSearchList("payType", "test", 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getPayTypeSearchListThrowsException() throws Exception {
        when(payTypeService.getPayTypeSearchList(anyString(), anyString(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getPayTypeSearchList("payType", "test", 1));
    }

    @Test
    void getPayTypeDetailByPayTypeSuccess() throws Exception {
        List<PayTypeDto> mockList = createMockPayTypeList();
        when(payTypeService.getPayTypeDetailByPayType(anyString()))
                .thenReturn(mockList);

        List<PayTypeDto> result = controller.getPayTypeDetailByPayType("HOURLY");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(payTypeService, times(1)).getPayTypeDetailByPayType(anyString());
    }

    @Test
    void getPayTypeDetailByPayTypeThrowsException() throws Exception {
        when(payTypeService.getPayTypeDetailByPayType(anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getPayTypeDetailByPayType("HOURLY"));
    }

    @Test
    void getPayTypeDetailByPayTypeIdSuccess() throws Exception {
        List<PayTypeDto> mockList = createMockPayTypeList();
        when(payTypeService.getPayTypeDetailByPayTypeId(anyInt()))
                .thenReturn(mockList);

        List<PayTypeDto> result = controller.getPayTypeDetailByPayTypeId(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(payTypeService, times(1)).getPayTypeDetailByPayTypeId(anyInt());
    }

    @Test
    void getPayTypeDetailByPayTypeIdThrowsException() throws Exception {
        when(payTypeService.getPayTypeDetailByPayTypeId(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getPayTypeDetailByPayTypeId(1));
    }

    @Test
    void setPayTypeServiceTest() {
        PayTypeService newService = mock(PayTypeService.class);
        controller.setPayTypeService(newService);
        assertDoesNotThrow(() -> controller.setPayTypeService(newService));
    }

    @Test
    void getPayTypeSearchListWithDifferentSearchColumns() throws Exception {
        List<PayTypeDto> mockList = createMockPayTypeList();
        when(payTypeService.getPayTypeSearchList(eq("description"), anyString(), anyInt()))
                .thenReturn(mockList);

        List<PayTypeDto> result = controller.getPayTypeSearchList("description", "test", 1);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getPayTypeSearchListMultipleCalls() throws Exception {
        List<PayTypeDto> mockList = createMockPayTypeList();
        when(payTypeService.getPayTypeSearchList(anyString(), anyString(), anyInt()))
                .thenReturn(mockList);

        controller.getPayTypeSearchList("payType", "test1", 1);
        controller.getPayTypeSearchList("payType", "test2", 0);

        verify(payTypeService, times(2)).getPayTypeSearchList(anyString(), anyString(), anyInt());
    }

    private List<PayTypeDto> createMockPayTypeList() {
        List<PayTypeDto> list = new ArrayList<>();

        PayTypeDto dto1 = new PayTypeDto();
        dto1.setPayTypeId(1);
        dto1.setPayType("HOURLY");
        list.add(dto1);

        PayTypeDto dto2 = new PayTypeDto();
        dto2.setPayTypeId(2);
        dto2.setPayType("DAILY");
        list.add(dto2);

        return list;
    }
}

