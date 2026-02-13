package com.capspay.controller.setup;

import com.capspay.dto.setup.PaymentTypeDto;
import com.capspay.service.setup.PaymentTypeService;
import com.capspay.utils.IntString;
import com.capspay.utils.ResponseList;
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
class PaymentTypeControllerTest {

    @Mock
    private PaymentTypeService paymentTypeService;

    @InjectMocks
    private PaymentTypeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getPaymentTypeListSuccess() throws Exception {
        List<PaymentTypeDto> mockList = createMockPaymentTypeList();
        when(paymentTypeService.getPaymentTypeList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(mockList);
        when(paymentTypeService.getTotalPaymentType(anyString()))
                .thenReturn(100);

        ResponseList<List<PaymentTypeDto>> result = controller.getPaymentTypeList(0, 0, 10, "paymentTypeId", "asc", "");

        assertNotNull(result);
        assertEquals(2, result.getData().size());
        assertTrue(result.getSuccess());
        assertEquals(100, result.getTotal());
        verify(paymentTypeService, times(1)).getPaymentTypeList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString());
        verify(paymentTypeService, times(1)).getTotalPaymentType(anyString());
    }

    @Test
    void getPaymentTypeListEmptyResult() throws Exception {
        when(paymentTypeService.getPaymentTypeList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenReturn(Collections.emptyList());
        when(paymentTypeService.getTotalPaymentType(anyString()))
                .thenReturn(0);

        ResponseList<List<PaymentTypeDto>> result = controller.getPaymentTypeList(0, 0, 10, "paymentTypeId", "asc", "");

        assertNotNull(result);
        assertTrue(result.getData().isEmpty());
        assertEquals(0, result.getTotal());
    }

    @Test
    void getPaymentTypeListThrowsException() throws Exception {
        when(paymentTypeService.getPaymentTypeList(anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        ResponseList<List<PaymentTypeDto>> result = controller.getPaymentTypeList(0, 0, 10, "paymentTypeId", "asc", "");

        assertNotNull(result);
        assertNull(result.getData());
        assertEquals(0, result.getTotal());
        assertFalse(result.getSuccess());
    }

    @Test
    void getDeductionTypeListSuccess() throws Exception {
        List<IntString> mockList = createMockDeductionTypeList();
        when(paymentTypeService.getDeductionTypeList())
                .thenReturn(mockList);

        List<IntString> result = controller.getDeductionTypeList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(paymentTypeService, times(1)).getDeductionTypeList();
    }

    @Test
    void getDeductionTypeListEmptyResult() throws Exception {
        when(paymentTypeService.getDeductionTypeList())
                .thenReturn(Collections.emptyList());

        List<IntString> result = controller.getDeductionTypeList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getDeductionTypeListThrowsException() throws Exception {
        when(paymentTypeService.getDeductionTypeList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getDeductionTypeList());
    }

    @Test
    void saveOrUpdatePaymentTypeSuccess() throws Exception {
        PaymentTypeDto mockDto = new PaymentTypeDto();
        mockDto.setPaymentTypeId(1);
        when(paymentTypeService.saveOrUpdatePaymentType(any(PaymentTypeDto.class)))
                .thenReturn(mockDto);

        PaymentTypeDto result = controller.saveOrUpdatePaymentType(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getPaymentTypeId());
        verify(paymentTypeService, times(1)).saveOrUpdatePaymentType(any(PaymentTypeDto.class));
    }

    @Test
    void saveOrUpdatePaymentTypeThrowsException() throws Exception {
        PaymentTypeDto mockDto = new PaymentTypeDto();
        when(paymentTypeService.saveOrUpdatePaymentType(any(PaymentTypeDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdatePaymentType(mockDto));
    }

    @Test
    void setPaymentTypeServiceTest() {
        PaymentTypeService newService = mock(PaymentTypeService.class);
        assertDoesNotThrow(() -> controller.setPaymentTypeService(newService));
    }

    private List<PaymentTypeDto> createMockPaymentTypeList() {
        List<PaymentTypeDto> list = new ArrayList<>();
        PaymentTypeDto dto1 = new PaymentTypeDto();
        dto1.setPaymentTypeId(1);
        list.add(dto1);

        PaymentTypeDto dto2 = new PaymentTypeDto();
        dto2.setPaymentTypeId(2);
        list.add(dto2);

        return list;
    }

    private List<IntString> createMockDeductionTypeList() {
        List<IntString> list = new ArrayList<>();
        list.add(new IntString(1, "Type 1"));
        list.add(new IntString(2, "Type 2"));
        return list;
    }
}
