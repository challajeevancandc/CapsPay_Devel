package com.capspay.controller.setup;

import com.capspay.dto.setup.FutaCreditReductionBCRDto;
import com.capspay.dto.setup.FutaCreditReductionDto;
import com.capspay.service.setup.FutaCreditReductionService;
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
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class FutaCreditReductionControllerTest {

    @Mock
    private FutaCreditReductionService futaCreditReductionService;

    @InjectMocks
    private FutaCreditReductionController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getFutaCreditReductionListSuccess() throws Exception {
        List<FutaCreditReductionDto> mockList = createMockFutaCreditReductionList();
        when(futaCreditReductionService.getFutaCreditReductionList())
                .thenReturn(mockList);

        List<FutaCreditReductionDto> result = controller.getFutaCreditReductionList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(futaCreditReductionService, times(1)).getFutaCreditReductionList();
    }

    @Test
    void getFutaCreditReductionListEmptyResult() throws Exception {
        when(futaCreditReductionService.getFutaCreditReductionList())
                .thenReturn(Collections.emptyList());

        List<FutaCreditReductionDto> result = controller.getFutaCreditReductionList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getFutaCreditReductionListThrowsException() throws Exception {
        when(futaCreditReductionService.getFutaCreditReductionList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getFutaCreditReductionList());
    }

    @Test
    void saveOrUpdateFutaCreditReductionSuccess() throws Exception {
        FutaCreditReductionDto mockDto = new FutaCreditReductionDto();
        mockDto.setFutaCreditReductionBillingId(1);
        mockDto.setUpdateCount(1);
        when(futaCreditReductionService.saveOrUpdateFutaCreditReduction(any(FutaCreditReductionDto.class)))
                .thenReturn(mockDto);

        FutaCreditReductionDto result = controller.saveOrUpdateFutaCreditReduction(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getFutaCreditReductionBillingId());
        verify(futaCreditReductionService, times(1)).saveOrUpdateFutaCreditReduction(any(FutaCreditReductionDto.class));
    }

    @Test
    void saveOrUpdateFutaCreditReductionAlreadyExists() throws Exception {
        FutaCreditReductionDto mockDto = new FutaCreditReductionDto();
        mockDto.setUpdateCount(-1);
        when(futaCreditReductionService.saveOrUpdateFutaCreditReduction(any(FutaCreditReductionDto.class)))
                .thenReturn(mockDto);

        FutaCreditReductionDto result = controller.saveOrUpdateFutaCreditReduction(mockDto);

        assertNotNull(result);
        assertEquals("State, Year and Effective Date cannot be the same as an existing record", result.getMessage());
    }

    @Test
    void saveOrUpdateFutaCreditReductionCannotDelete() throws Exception {
        FutaCreditReductionDto mockDto = new FutaCreditReductionDto();
        mockDto.setUpdateCount(-2);
        when(futaCreditReductionService.saveOrUpdateFutaCreditReduction(any(FutaCreditReductionDto.class)))
                .thenReturn(mockDto);

        FutaCreditReductionDto result = controller.saveOrUpdateFutaCreditReduction(mockDto);

        assertNotNull(result);
        assertEquals("Can not delete-FutaCreditReductionBilling.", result.getMessage());
    }

    @Test
    void saveOrUpdateFutaCreditReductionConcurrencyIssue() throws Exception {
        FutaCreditReductionDto mockDto = new FutaCreditReductionDto();
        mockDto.setUpdateCount(-3);
        when(futaCreditReductionService.saveOrUpdateFutaCreditReduction(any(FutaCreditReductionDto.class)))
                .thenReturn(mockDto);

        FutaCreditReductionDto result = controller.saveOrUpdateFutaCreditReduction(mockDto);

        assertNotNull(result);
        assertEquals("Someone updated the record, Please refresh before doing anything.", result.getMessage());
    }

    @Test
    void saveOrUpdateFutaCreditReductionThrowsException() throws Exception {
        FutaCreditReductionDto mockDto = new FutaCreditReductionDto();
        when(futaCreditReductionService.saveOrUpdateFutaCreditReduction(any(FutaCreditReductionDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateFutaCreditReduction(mockDto));
    }

    @Test
    void getFutaCreditReductionBCRBillingListSuccess() throws Exception {
        List<FutaCreditReductionBCRDto> mockList = createMockBCRList();
        when(futaCreditReductionService.getFutaCreditReductionBCRBillingList())
                .thenReturn(mockList);

        List<FutaCreditReductionBCRDto> result = controller.getFutaCreditReductionBCRBillingList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(futaCreditReductionService, times(1)).getFutaCreditReductionBCRBillingList();
    }

    @Test
    void getFutaCreditReductionBCRBillingListThrowsException() throws Exception {
        when(futaCreditReductionService.getFutaCreditReductionBCRBillingList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getFutaCreditReductionBCRBillingList());
    }

    @Test
    void saveOrUpdateFutaCreditReductionBCRSuccess() throws Exception {
        FutaCreditReductionBCRDto mockDto = new FutaCreditReductionBCRDto();
        mockDto.setCount(0);
        when(futaCreditReductionService.saveOrUpdateFutaCreditReductionBCR(any(FutaCreditReductionBCRDto.class)))
                .thenReturn(mockDto);

        FutaCreditReductionBCRDto result = controller.saveOrUpdateFutaCreditReductionBCR(mockDto);

        assertNotNull(result);
        assertEquals("", result.getMessage());
        verify(futaCreditReductionService, times(1)).saveOrUpdateFutaCreditReductionBCR(any(FutaCreditReductionBCRDto.class));
    }

    @Test
    void saveOrUpdateFutaCreditReductionBCRDuplicate() throws Exception {
        FutaCreditReductionBCRDto mockDto = new FutaCreditReductionBCRDto();
        mockDto.setCount(1);
        when(futaCreditReductionService.saveOrUpdateFutaCreditReductionBCR(any(FutaCreditReductionBCRDto.class)))
                .thenReturn(mockDto);

        FutaCreditReductionBCRDto result = controller.saveOrUpdateFutaCreditReductionBCR(mockDto);

        assertNotNull(result);
        assertEquals("State, Year and Effective Date cannot be the same as an existing record", result.getMessage());
    }

    @Test
    void setFutaCreditReductionServiceTest() {
        FutaCreditReductionService newService = mock(FutaCreditReductionService.class);
        assertDoesNotThrow(() -> controller.setFutaCreditReductionService(newService));
    }

    private List<FutaCreditReductionDto> createMockFutaCreditReductionList() {
        List<FutaCreditReductionDto> list = new ArrayList<>();
        FutaCreditReductionDto dto1 = new FutaCreditReductionDto();
        dto1.setFutaCreditReductionBillingId(1);
        list.add(dto1);

        FutaCreditReductionDto dto2 = new FutaCreditReductionDto();
        dto2.setFutaCreditReductionBillingId(2);
        list.add(dto2);

        return list;
    }

    private List<FutaCreditReductionBCRDto> createMockBCRList() {
        List<FutaCreditReductionBCRDto> list = new ArrayList<>();
        list.add(new FutaCreditReductionBCRDto());
        list.add(new FutaCreditReductionBCRDto());
        return list;
    }
}
