package com.capspay.controller.eor;

import com.capspay.dto.eor.InvoiceBalanceDto;
import com.capspay.service.eor.InvoiceBalanceService;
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
class InvoiceBalanceControllerTest {

    @Mock
    private InvoiceBalanceService invoiceBalanceService;

    @InjectMocks
    private InvoiceBalanceController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getInvoiceBalanceSuccess() throws Exception {
        List<InvoiceBalanceDto> mockList = createMockInvoiceBalanceList();
        when(invoiceBalanceService.getInvoiceBalance(anyInt()))
                .thenReturn(mockList);

        List<InvoiceBalanceDto> result = controller.getInvoiceBalance(123);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(invoiceBalanceService, times(1)).getInvoiceBalance(anyInt());
    }

    @Test
    void getInvoiceBalanceEmptyResult() throws Exception {
        when(invoiceBalanceService.getInvoiceBalance(anyInt()))
                .thenReturn(Collections.emptyList());

        List<InvoiceBalanceDto> result = controller.getInvoiceBalance(123);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getInvoiceBalanceThrowsException() throws Exception {
        when(invoiceBalanceService.getInvoiceBalance(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        List<InvoiceBalanceDto> result = controller.getInvoiceBalance(123);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void updateInvoiceBalanceSuccess() throws Exception {
        InvoiceBalanceDto dto = createMockInvoiceBalanceDto();
        when(invoiceBalanceService.updateInvoiceBalance(any(InvoiceBalanceDto.class)))
                .thenReturn(dto);

        InvoiceBalanceDto result = controller.updateInvoiceBalance(dto);

        assertNotNull(result);
        verify(invoiceBalanceService, times(1)).updateInvoiceBalance(any(InvoiceBalanceDto.class));
    }

    @Test
    void updateInvoiceBalanceThrowsException() throws Exception {
        InvoiceBalanceDto dto = createMockInvoiceBalanceDto();
        when(invoiceBalanceService.updateInvoiceBalance(any(InvoiceBalanceDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.updateInvoiceBalance(dto));
    }

    @Test
    void setInvoiceBalanceServiceTest() {
        InvoiceBalanceService newService = mock(InvoiceBalanceService.class);
        controller.setInvoiceBalanceService(newService);
        assertDoesNotThrow(() -> controller.setInvoiceBalanceService(newService));
    }

    @Test
    void getInvoiceBalanceReturnsNull() throws Exception {
        when(invoiceBalanceService.getInvoiceBalance(anyInt()))
                .thenReturn(null);

        List<InvoiceBalanceDto> result = controller.getInvoiceBalance(123);

        assertNull(result);
    }

    @Test
    void updateInvoiceBalanceWithNullDto() throws Exception {
        when(invoiceBalanceService.updateInvoiceBalance(null))
                .thenReturn(null);

        InvoiceBalanceDto result = controller.updateInvoiceBalance(null);

        assertNull(result);
    }

    @Test
    void getInvoiceBalanceWithNullInvoiceNumber() throws Exception {
        when(invoiceBalanceService.getInvoiceBalance(null))
                .thenReturn(Collections.emptyList());

        List<InvoiceBalanceDto> result = controller.getInvoiceBalance(null);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void updateInvoiceBalanceReturnsNull() throws Exception {
        when(invoiceBalanceService.updateInvoiceBalance(any(InvoiceBalanceDto.class)))
                .thenReturn(null);

        InvoiceBalanceDto result = controller.updateInvoiceBalance(createMockInvoiceBalanceDto());

        assertNull(result);
    }

    private List<InvoiceBalanceDto> createMockInvoiceBalanceList() {
        List<InvoiceBalanceDto> list = new ArrayList<>();
        InvoiceBalanceDto dto1 = new InvoiceBalanceDto();
        list.add(dto1);

        InvoiceBalanceDto dto2 = new InvoiceBalanceDto();
        list.add(dto2);

        return list;
    }

    private InvoiceBalanceDto createMockInvoiceBalanceDto() {
        InvoiceBalanceDto dto = new InvoiceBalanceDto();
        return dto;
    }
}
