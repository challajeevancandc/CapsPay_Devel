package com.capspay.controller.eor;

import com.capspay.dto.eor.AdjustmentBatchComboDto;
import com.capspay.dto.eor.VoidAdjustmentDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.service.eor.VoidAdjustmentService;
import com.capspay.utils.ResponseList;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class VoidAdjustmentControllerTest {

    @Mock
    private VoidAdjustmentService voidAdjustmentService;

    @InjectMocks
    private VoidAdjustmentController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getVoidAdjustmentListSuccess() throws Exception {
        List<VoidAdjustmentDto> mockList = createMockVoidAdjustmentListWithTotal();
        when(voidAdjustmentService.getVoidAdjustmentList(anyInt(), anyInt(), anyInt(), anyInt(), anyInt(),
                anyLong(), anyLong(), anyLong(), anyLong(), anyInt(), anyInt(), anyString(), anyString(),
                anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<List<VoidAdjustmentDto>> result = controller.getVoidAdjustmentList(1, 1, 1, 1, 1,
                1L, 10L, 1L, 10L, 1, 100, "2024-01-01", "2024-12-31", 0, 0, 10);

        assertNotNull(result);
        assertEquals(2, result.getData().size());
        assertTrue(result.getSuccess());
    }

    @Test
    void getVoidAdjustmentListHandlesException() throws Exception {
        when(voidAdjustmentService.getVoidAdjustmentList(anyInt(), anyInt(), anyInt(), anyInt(), anyInt(),
                anyLong(), anyLong(), anyLong(), anyLong(), anyInt(), anyInt(), anyString(), anyString(),
                anyInt(), anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        ResponseList<List<VoidAdjustmentDto>> result = controller.getVoidAdjustmentList(1, 1, 1, 1, 1,
                1L, 10L, 1L, 10L, 1, 100, "2024-01-01", "2024-12-31", 0, 0, 10);

        assertNotNull(result);
        assertNull(result.getData());
        assertEquals(0, result.getTotal());
        assertFalse(result.getSuccess());
    }

    @Test
    void getAdjustmentBatchListSuccess() throws Exception {
        List<AdjustmentBatchComboDto> mockList = createMockAdjustmentBatchList();
        when(voidAdjustmentService.getAdjustmentBatchList(anyInt()))
                .thenReturn(mockList);

        List<AdjustmentBatchComboDto> result = controller.getAdjustmentBatchList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(voidAdjustmentService, times(1)).getAdjustmentBatchList(anyInt());
    }

    @Test
    void performWageMoveSuccess() throws Exception {
        when(voidAdjustmentService.performWageMove(anyString(), anyInt(), anyString(), anyString(),
                anyString(), anyInt(), anyString()))
                .thenReturn("Success");

        String result = controller.performWageMove("1,2,3", 1, "CREDIT_DEBIT", "batch notes",
                "customer notes", 1, "123456789");

        assertNotNull(result);
        assertEquals("Success", result);
    }

    @Test
    void performWrongEmployeeSuccess() throws Exception {
        when(voidAdjustmentService.validatePensionAdjustments(anyLong(), anyInt()))
                .thenReturn(null);
        when(voidAdjustmentService.performWrongEmployee(anyLong(), anyString(), anyInt(),
                anyInt(), anyString(), anyString(), anyInt(), anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString(), anyInt(), anyString(),
                anyInt(), anyString()))
                .thenReturn(null);

        String result = controller.performWrongEmployee(1L, "1,2,3", 1, 0, "CREDIT_DEBIT", "CREDIT_DEBIT",
                0, 0, 0, 0, 0, 0, 0, 0, "VOID", "batch notes", "customer notes", 1, "123456789",
                0, "test reason");

        assertNull(result);
    }

    @Test
    void performWrongEmployeeReturnsMessage() throws Exception {
        when(voidAdjustmentService.validatePensionAdjustments(anyLong(), anyInt()))
                .thenReturn("Validation failed");

        String result = controller.performWrongEmployee(1L, "1,2,3", 1, 0, "CREDIT_DEBIT", "CREDIT_DEBIT",
                0, 0, 0, 0, 0, 0, 0, 0, "VOID", "batch notes", "customer notes", 1, "123456789",
                0, "test reason");

        assertNotNull(result);
        assertEquals("Validation failed", result);
    }

    @Test
    void performVoidAdjustmentSuccess() throws Exception {
        when(voidAdjustmentService.validatePensionAdjustments(anyLong(), anyInt()))
                .thenReturn(null);
        when(voidAdjustmentService.performVoidAdjustment(anyString(), anyLong(), anyInt(), anyInt(),
                anyString(), anyString(), anyInt(), anyInt(), anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString(), anyString(),
                anyInt(), anyInt(), anyInt(), anyInt(), anyInt(), anyString()))
                .thenReturn("Success");

        String result = controller.performVoidAdjustment("1,2,3", 1L, 1, 0, "CREDIT_DEBIT", "CREDIT_DEBIT",
                0, 0, 0, 0, 0, 0, 0, 0, 0, 1, "123456789", "VOID", "batch notes", "customer notes",
                0, 0, 0, 0, 0, "test reason");

        assertNotNull(result);
        assertEquals("Success", result);
    }

    @Test
    void performVoidAdjustmentWithPensionAdjustment() throws Exception {
        List<TimecardHeaderDto> mockTimecards = new ArrayList<>();
        when(voidAdjustmentService.validatePensionAdjustments(anyLong(), anyInt()))
                .thenReturn(null);
        when(voidAdjustmentService.performVoidAdjustment(anyString(), anyLong(), anyInt(), anyInt(),
                anyString(), anyString(), anyInt(), anyInt(), anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString(), anyString(),
                anyInt(), anyInt(), anyInt(), anyInt(), anyInt(), anyString()))
                .thenReturn("Success");
        when(voidAdjustmentService.getPositiveTimecardsByBatch(anyLong()))
                .thenReturn(mockTimecards);
        when(voidAdjustmentService.recalcFringesForPensionAdjustments(anyList()))
                .thenReturn("Fringes recalculated");

        String result = controller.performVoidAdjustment("1,2,3", 1L, 1, 0, "CREDIT_DEBIT", "CREDIT_DEBIT",
                0, 0, 0, 0, 0, 0, 0, 0, 0, 1, "123456789", "VOID", "batch notes", "customer notes",
                1, 0, 0, 0, 0, "test reason");

        assertNotNull(result);
        assertEquals("Success", result);
    }

    private List<VoidAdjustmentDto> createMockVoidAdjustmentListWithTotal() {
        List<VoidAdjustmentDto> list = new ArrayList<>();
        list.add(new VoidAdjustmentDto());
        list.add(new VoidAdjustmentDto());

        VoidAdjustmentDto totalDto = new VoidAdjustmentDto();
        totalDto.setOffsetRecordCount(2);
        list.add(totalDto);

        return list;
    }

    private List<AdjustmentBatchComboDto> createMockAdjustmentBatchList() {
        List<AdjustmentBatchComboDto> list = new ArrayList<>();
        list.add(new AdjustmentBatchComboDto());
        list.add(new AdjustmentBatchComboDto());
        return list;
    }
}
