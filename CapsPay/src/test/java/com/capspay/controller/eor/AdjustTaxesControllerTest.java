package com.capspay.controller.eor;

import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.EorTaxDto;
import com.capspay.dto.eor.InvoiceGroupTaxDto;
import com.capspay.service.eor.AdjustTaxesService;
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
class AdjustTaxesControllerTest {

    @Mock
    private AdjustTaxesService adjustTaxesService;

    @InjectMocks
    private AdjustTaxesController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getAdjustEorEmployeeListSuccess() throws Exception {
        List<AdjustBillingEmployeeComboDto> mockList = createMockAdjustBillingEmployeeComboList();
        when(adjustTaxesService.getAdjustEorEmployeeList(anyLong()))
                .thenReturn(mockList);

        List<AdjustBillingEmployeeComboDto> result = controller.getAdjustEorEmployeeList(1L);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(adjustTaxesService, times(1)).getAdjustEorEmployeeList(anyLong());
    }

    @Test
    void getAdjustEorEmployeeListEmptyResult() throws Exception {
        when(adjustTaxesService.getAdjustEorEmployeeList(anyLong()))
                .thenReturn(Collections.emptyList());

        List<AdjustBillingEmployeeComboDto> result = controller.getAdjustEorEmployeeList(1L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getAdjustEorEmployeeListThrowsException() throws Exception {
        when(adjustTaxesService.getAdjustEorEmployeeList(anyLong()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getAdjustEorEmployeeList(1L));
    }

    @Test
    void getAdjustEorTaxListSuccess() throws Exception {
        List<EorTaxDto> mockList = createMockEorTaxList();
        when(adjustTaxesService.getAdjustEorTaxList(anyLong(), anyLong()))
                .thenReturn(mockList);

        List<EorTaxDto> result = controller.getAdjustEorTaxList(1L, 1L);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(adjustTaxesService, times(1)).getAdjustEorTaxList(anyLong(), anyLong());
    }

    @Test
    void getAdjustEorTaxListEmptyResult() throws Exception {
        when(adjustTaxesService.getAdjustEorTaxList(anyLong(), anyLong()))
                .thenReturn(Collections.emptyList());

        List<EorTaxDto> result = controller.getAdjustEorTaxList(1L, 1L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getAdjustEorTaxListThrowsException() throws Exception {
        when(adjustTaxesService.getAdjustEorTaxList(anyLong(), anyLong()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getAdjustEorTaxList(1L, 1L));
    }

    @Test
    void updateEorTaxesSuccess() throws Exception {
        InvoiceGroupTaxDto invoiceGroupTaxDto = createMockInvoiceGroupTaxDto();
        List<EorTaxDto> mockList = createMockEorTaxList();
        when(adjustTaxesService.updateEorTaxes(anyList()))
                .thenReturn(mockList);
        doNothing().when(adjustTaxesService).updateInvoiceTotals(anyLong(), anyInt());

        List<EorTaxDto> result = controller.updateEorTaxes(invoiceGroupTaxDto);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(adjustTaxesService, times(1)).updateEorTaxes(anyList());
        verify(adjustTaxesService, times(1)).updateInvoiceTotals(anyLong(), anyInt());
    }

    @Test
    void updateEorTaxesEmptyList() throws Exception {
        InvoiceGroupTaxDto invoiceGroupTaxDto = createMockInvoiceGroupTaxDto();
        when(adjustTaxesService.updateEorTaxes(anyList()))
                .thenReturn(Collections.emptyList());

        List<EorTaxDto> result = controller.updateEorTaxes(invoiceGroupTaxDto);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void updateEorTaxesThrowsException() throws Exception {
        InvoiceGroupTaxDto invoiceGroupTaxDto = createMockInvoiceGroupTaxDto();
        when(adjustTaxesService.updateEorTaxes(anyList()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.updateEorTaxes(invoiceGroupTaxDto));
    }

    @Test
    void setAdjustTaxesServiceTest() {
        AdjustTaxesService newService = mock(AdjustTaxesService.class);
        controller.setAdjustTaxesService(newService);
        assertDoesNotThrow(() -> controller.setAdjustTaxesService(newService));
    }

    @Test
    void getAdjustEorEmployeeListReturnsNull() throws Exception {
        when(adjustTaxesService.getAdjustEorEmployeeList(anyLong()))
                .thenReturn(null);

        List<AdjustBillingEmployeeComboDto> result = controller.getAdjustEorEmployeeList(1L);

        assertNull(result);
    }

    @Test
    void getAdjustEorTaxListReturnsNull() throws Exception {
        when(adjustTaxesService.getAdjustEorTaxList(anyLong(), anyLong()))
                .thenReturn(null);

        List<EorTaxDto> result = controller.getAdjustEorTaxList(1L, 1L);

        assertNull(result);
    }

    @Test
    void updateEorTaxesWithNullDto() throws Exception {

        assertThrows(NullPointerException.class, () -> controller.updateEorTaxes(null));
    }

    @Test
    void updateEorTaxesThrowsExceptionOnUpdateInvoiceTotals() throws Exception {
        InvoiceGroupTaxDto invoiceGroupTaxDto = createMockInvoiceGroupTaxDto();
        List<EorTaxDto> mockList = createMockEorTaxList();
        when(adjustTaxesService.updateEorTaxes(anyList()))
                .thenReturn(mockList);
        doThrow(new RuntimeException("Invoice update error")).when(adjustTaxesService)
                .updateInvoiceTotals(anyLong(), anyInt());

        assertThrows(RuntimeException.class, () -> controller.updateEorTaxes(invoiceGroupTaxDto));
    }

    private List<AdjustBillingEmployeeComboDto> createMockAdjustBillingEmployeeComboList() {
        List<AdjustBillingEmployeeComboDto> list = new ArrayList<>();
        AdjustBillingEmployeeComboDto dto1 = new AdjustBillingEmployeeComboDto();
        list.add(dto1);

        AdjustBillingEmployeeComboDto dto2 = new AdjustBillingEmployeeComboDto();
        list.add(dto2);

        return list;
    }

    private List<EorTaxDto> createMockEorTaxList() {
        List<EorTaxDto> list = new ArrayList<>();
        EorTaxDto dto1 = new EorTaxDto();
        dto1.setUpdateUser(1);
        list.add(dto1);

        EorTaxDto dto2 = new EorTaxDto();
        dto2.setUpdateUser(1);
        list.add(dto2);

        return list;
    }

    private InvoiceGroupTaxDto createMockInvoiceGroupTaxDto() {
        InvoiceGroupTaxDto dto = new InvoiceGroupTaxDto();
        dto.setInvoiceGroupId(1L);
        dto.setEorTaxDtoList(createMockEorTaxList());
        return dto;
    }
}
