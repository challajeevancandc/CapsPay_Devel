package com.capspay.controller.eor;

import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.AdjustBillingTypeComboDto;
import com.capspay.dto.eor.BillingDto;
import com.capspay.service.eor.AdjustBillingService;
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
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class AdjustBillingControllerTest {

    @Mock
    private AdjustBillingService adjustBillingService;

    @Mock
    private AdjustTaxesService adjustTaxesService;

    @InjectMocks
    private AdjustBillingController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getAdjustBillingListSuccess() throws Exception {
        List<BillingDto> mockList = createMockBillingList();
        when(adjustBillingService.getAdjustBillingList(anyLong(), anyInt(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<BillingDto> result = controller.getAdjustBillingList(1L, 1, "TAX", 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(adjustBillingService, times(1)).getAdjustBillingList(anyLong(), anyInt(), anyString(), anyInt());
    }

    @Test
    void getAdjustBillingListEmptyResult() throws Exception {
        when(adjustBillingService.getAdjustBillingList(anyLong(), anyInt(), anyString(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<BillingDto> result = controller.getAdjustBillingList(1L, 1, "TAX", 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateBillingSuccess() throws Exception {
        BillingDto inputDto = new BillingDto();
        inputDto.setInvoiceGroupId(1L);
        inputDto.setUpdateUser(1);

        BillingDto resultDto = new BillingDto();
        when(adjustBillingService.saveOrUpdateBilling(any(BillingDto.class)))
                .thenReturn(resultDto);
        doNothing().when(adjustTaxesService).updateInvoiceTotals(anyLong(), anyInt());

        BillingDto result = controller.saveOrUpdateBilling(inputDto);

        assertNotNull(result);
        verify(adjustBillingService, times(1)).saveOrUpdateBilling(any(BillingDto.class));
        verify(adjustTaxesService, times(1)).updateInvoiceTotals(anyLong(), anyInt());
    }

    @Test
    void getEorEmployeeListByInvoiceGroupIdSuccess() throws Exception {
        List<AdjustBillingEmployeeComboDto> mockList = createMockEmployeeComboList();
        when(adjustBillingService.getEorEmployeeListByInvoiceGroupId(anyLong()))
                .thenReturn(mockList);

        List<AdjustBillingEmployeeComboDto> result = controller.getEorEmployeeListByInvoiceGroupId(1L);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(adjustBillingService, times(1)).getEorEmployeeListByInvoiceGroupId(anyLong());
    }

    @Test
    void getEorEmployeeListByInvoiceGroupIdEmptyResult() throws Exception {
        when(adjustBillingService.getEorEmployeeListByInvoiceGroupId(anyLong()))
                .thenReturn(Collections.emptyList());

        List<AdjustBillingEmployeeComboDto> result = controller.getEorEmployeeListByInvoiceGroupId(1L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getBillingTypListByInvoiceGroupIdSuccess() throws Exception {
        List<AdjustBillingTypeComboDto> mockList = createMockBillingTypeComboList();
        when(adjustBillingService.getBillingTypListByInvoiceGroupId(anyLong()))
                .thenReturn(mockList);

        List<AdjustBillingTypeComboDto> result = controller.getBillingTypListByInvoiceGroupId(1L);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(adjustBillingService, times(1)).getBillingTypListByInvoiceGroupId(anyLong());
    }

    @Test
    void getBillingTypListByInvoiceGroupIdEmptyResult() throws Exception {
        when(adjustBillingService.getBillingTypListByInvoiceGroupId(anyLong()))
                .thenReturn(Collections.emptyList());

        List<AdjustBillingTypeComboDto> result = controller.getBillingTypListByInvoiceGroupId(1L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void setBillingTaxServiceTest() {
        AdjustBillingService newService = mock(AdjustBillingService.class);
        controller.setBillingTaxService(newService);
        assertDoesNotThrow(() -> controller.setBillingTaxService(newService));
    }

    private List<BillingDto> createMockBillingList() {
        List<BillingDto> list = new ArrayList<>();
        list.add(new BillingDto());
        list.add(new BillingDto());
        return list;
    }

    private List<AdjustBillingEmployeeComboDto> createMockEmployeeComboList() {
        List<AdjustBillingEmployeeComboDto> list = new ArrayList<>();
        list.add(new AdjustBillingEmployeeComboDto());
        list.add(new AdjustBillingEmployeeComboDto());
        return list;
    }

    private List<AdjustBillingTypeComboDto> createMockBillingTypeComboList() {
        List<AdjustBillingTypeComboDto> list = new ArrayList<>();
        list.add(new AdjustBillingTypeComboDto());
        list.add(new AdjustBillingTypeComboDto());
        return list;
    }
}
