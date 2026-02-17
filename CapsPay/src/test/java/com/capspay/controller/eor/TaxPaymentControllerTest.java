package com.capspay.controller.eor;

import com.capspay.dto.eor.TaxPaymentDto;
import com.capspay.service.eor.TaxPaymentService;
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
class TaxPaymentControllerTest {

    @Mock
    private TaxPaymentService taxPaymentService;

    @InjectMocks
    private TaxPaymentController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getTaxPaymentListSuccess() throws Exception {
        List<TaxPaymentDto> mockList = createMockTaxPaymentList();
        when(taxPaymentService.getTaxPaymentList(anyInt(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<TaxPaymentDto> result = controller.getTaxPaymentList(1, "CA", 2024, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(taxPaymentService, times(1)).getTaxPaymentList(anyInt(), anyString(), anyInt(), anyInt());
    }

    @Test
    void getTaxPaymentListEmptyResult() throws Exception {
        when(taxPaymentService.getTaxPaymentList(anyInt(), anyString(), anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<TaxPaymentDto> result = controller.getTaxPaymentList(1, "CA", 2024, 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getTaxPaymentListThrowsException() throws Exception {
        when(taxPaymentService.getTaxPaymentList(anyInt(), anyString(), anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getTaxPaymentList(1, "CA", 2024, 1));
    }

    @Test
    void saveOrUpdateTaxPaymentSuccess() throws Exception {
        List<TaxPaymentDto> mockList = createMockTaxPaymentList();
        when(taxPaymentService.saveOrUpdateTaxPayment(anyList()))
                .thenReturn(mockList);

        List<TaxPaymentDto> result = controller.saveOrUpdateTaxPayment(mockList);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(taxPaymentService, times(1)).saveOrUpdateTaxPayment(anyList());
    }

    @Test
    void saveOrUpdateTaxPaymentEmptyList() throws Exception {
        when(taxPaymentService.saveOrUpdateTaxPayment(anyList()))
                .thenReturn(Collections.emptyList());

        List<TaxPaymentDto> result = controller.saveOrUpdateTaxPayment(Collections.emptyList());

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateTaxPaymentThrowsException() throws Exception {
        List<TaxPaymentDto> mockList = createMockTaxPaymentList();
        when(taxPaymentService.saveOrUpdateTaxPayment(anyList()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateTaxPayment(mockList));
    }

    @Test
    void setTaxPaymentServiceTest() {
        TaxPaymentService newService = mock(TaxPaymentService.class);
        controller.setTaxPaymentService(newService);
        assertDoesNotThrow(() -> controller.setTaxPaymentService(newService));
    }

    private List<TaxPaymentDto> createMockTaxPaymentList() {
        List<TaxPaymentDto> list = new ArrayList<>();
        list.add(new TaxPaymentDto());
        list.add(new TaxPaymentDto());
        return list;
    }
}
