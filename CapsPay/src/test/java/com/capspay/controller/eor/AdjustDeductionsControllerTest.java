package com.capspay.controller.eor;

import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.AdjustDeductionTaxDto;
import com.capspay.dto.eor.InvoiceGroupDeductionTaxDto;
import com.capspay.service.eor.AdjustDeductionsService;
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
class AdjustDeductionsControllerTest {

    @Mock
    private AdjustDeductionsService adjustDeductionsService;

    @Mock
    private AdjustTaxesService adjustTaxesService;

    @InjectMocks
    private AdjustDeductionsController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getAdjustEorEmployeeListSuccess() throws Exception {
        List<AdjustBillingEmployeeComboDto> mockList = createMockEmployeeComboList();
        when(adjustDeductionsService.getAdjustEorEmployeeList(anyLong()))
                .thenReturn(mockList);

        List<AdjustBillingEmployeeComboDto> result = controller.getAdjustEorEmployeeList(1L);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(adjustDeductionsService, times(1)).getAdjustEorEmployeeList(anyLong());
    }

    @Test
    void getAdjustEorEmployeeListEmptyResult() throws Exception {
        when(adjustDeductionsService.getAdjustEorEmployeeList(anyLong()))
                .thenReturn(Collections.emptyList());

        List<AdjustBillingEmployeeComboDto> result = controller.getAdjustEorEmployeeList(1L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getAdjustEorTaxListSuccess() throws Exception {
        List<AdjustDeductionTaxDto> mockList = createMockDeductionTaxList();
        when(adjustDeductionsService.getAdjustPostTaxDeductionList(anyLong(), anyLong()))
                .thenReturn(mockList);

        List<AdjustDeductionTaxDto> result = controller.getAdjustEorTaxList(1L, 1L);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(adjustDeductionsService, times(1)).getAdjustPostTaxDeductionList(anyLong(), anyLong());
    }

    @Test
    void getAdjustEorTaxListEmptyResult() throws Exception {
        when(adjustDeductionsService.getAdjustPostTaxDeductionList(anyLong(), anyLong()))
                .thenReturn(Collections.emptyList());

        List<AdjustDeductionTaxDto> result = controller.getAdjustEorTaxList(1L, 1L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void updatePostTaxDeductionsSuccess() throws Exception {
        InvoiceGroupDeductionTaxDto inputDto = new InvoiceGroupDeductionTaxDto();
        inputDto.setInvoiceGroupId(1L);

        List<AdjustDeductionTaxDto> deductionList = createMockDeductionTaxList();
        deductionList.get(0).setUpdateUser(1);
        inputDto.setDeductionTaxDtoList(deductionList);

        when(adjustDeductionsService.updatePostTaxDeductions(anyList()))
                .thenReturn(deductionList);
        doNothing().when(adjustTaxesService).updateInvoiceTotals(anyLong(), anyInt());

        List<AdjustDeductionTaxDto> result = controller.updatePostTaxDeductions(inputDto);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(adjustDeductionsService, times(1)).updatePostTaxDeductions(anyList());
        verify(adjustTaxesService, times(1)).updateInvoiceTotals(anyLong(), anyInt());
    }

    @Test
    void updatePostTaxDeductionsThrowsException() throws Exception {
        InvoiceGroupDeductionTaxDto inputDto = new InvoiceGroupDeductionTaxDto();
        inputDto.setInvoiceGroupId(1L);

        List<AdjustDeductionTaxDto> deductionList = createMockDeductionTaxList();
        deductionList.get(0).setUpdateUser(1);
        inputDto.setDeductionTaxDtoList(deductionList);

        when(adjustDeductionsService.updatePostTaxDeductions(anyList()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.updatePostTaxDeductions(inputDto));
    }

    @Test
    void setAdjustDeductionsServiceTest() {
        AdjustDeductionsService newService = mock(AdjustDeductionsService.class);
        controller.setAdjustDeductionsService(newService);
        assertDoesNotThrow(() -> controller.setAdjustDeductionsService(newService));
    }

    private List<AdjustBillingEmployeeComboDto> createMockEmployeeComboList() {
        List<AdjustBillingEmployeeComboDto> list = new ArrayList<>();
        list.add(new AdjustBillingEmployeeComboDto());
        list.add(new AdjustBillingEmployeeComboDto());
        return list;
    }

    private List<AdjustDeductionTaxDto> createMockDeductionTaxList() {
        List<AdjustDeductionTaxDto> list = new ArrayList<>();
        AdjustDeductionTaxDto dto1 = new AdjustDeductionTaxDto();
        dto1.setUpdateUser(1);
        list.add(dto1);

        AdjustDeductionTaxDto dto2 = new AdjustDeductionTaxDto();
        list.add(dto2);

        return list;
    }
}
