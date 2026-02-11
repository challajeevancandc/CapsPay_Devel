package com.capspay.controller.client;

import com.capspay.dto.client.AccruedFringeDto;
import com.capspay.service.client.AccruedFringeService;
import com.capspay.utils.ResponseList;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class AccruedFringeControllerTest {

    @Mock
    private AccruedFringeService accruedFringeService;

    @InjectMocks
    private AccruedFringeController controller;

    @BeforeEach
    void setUp() {
    }

    // ==================== getAccruedFringeList Tests ====================

    @Test
    void getAccruedFringeListSuccess() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 1, 0, "test", "column", "ASC", 0, 10);

        assertNotNull(result);
        assertNotNull(result.getDataList());
        assertEquals(2, result.getDataList().size());
        assertTrue(result.getSuccess());
        verify(accruedFringeService, times(1)).getAccruedFringeList(
                1, 100, 0, 1, 0, "test", "column", "ASC", 0, 10);
    }

    @Test
    void getAccruedFringeListWithNullFilter() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), isNull(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 1, 0, null, "column", "ASC", 0, 10);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListWithShowAllClients() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), eq(1), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 1, 1, 0, "test", "column", "ASC", 0, 10);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListWithShowPendingBatches() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                eq(1), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 1, 1, "test", "column", "ASC", 0, 10);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListWithDescendingSort() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), eq("DESC"), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 1, 0, "test", "column", "DESC", 0, 10);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListWithDifferentStartIndex() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), eq(20), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 1, 0, "test", "column", "ASC", 20, 10);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListWithDifferentPageSize() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), anyInt(), eq(50)))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 1, 0, "test", "column", "ASC", 0, 50);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListWithSpecialCharactersInFilter() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 1, 0, "<script>alert('xss')</script>", "column", "ASC", 0, 10);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListWithZeroEorId() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(eq(0), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                0, 100, 0, 1, 0, "test", "column", "ASC", 0, 10);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListWithNullClientId() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), isNull(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, null, 0, 1, 0, "test", "column", "ASC", 0, 10);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListVerifyServiceCall() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        controller.getAccruedFringeList(5, 200, 1, 2, 1, "filter", "col", "DESC", 10, 20);

        verify(accruedFringeService).getAccruedFringeList(5, 200, 1, 2, 1, "filter", "col", "DESC", 10, 20);
    }

    @Test
    void getAccruedFringeListThrowsException() throws Exception {
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getAccruedFringeList(1, 100, 0, 1, 0, "test", "column", "ASC", 0, 10));
    }

    @Test
    void getAccruedFringeListWithEmptyList() throws Exception {
        List<AccruedFringeDto> mockList = new ArrayList<>();
        AccruedFringeDto totalDto = new AccruedFringeDto();
        totalDto.setTotal(0);
        mockList.add(totalDto);

        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 1, 0, "test", "column", "ASC", 0, 10);

        assertNotNull(result);
        assertTrue(result.getDataList().isEmpty());
        assertEquals(0, result.getTotal());
    }

    @Test
    void getAccruedFringeListWithSingleResult() throws Exception {
        List<AccruedFringeDto> mockList = new ArrayList<>();
        mockList.add(createMockAccruedFringeDto());

        AccruedFringeDto totalDto = new AccruedFringeDto();
        totalDto.setTotal(1);
        mockList.add(totalDto);

        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 1, 0, "test", "column", "ASC", 0, 10);

        assertNotNull(result);
        assertEquals(1, result.getDataList().size());
        assertEquals(1, result.getTotal());
    }

    // ==================== Setter Tests ====================

    @Test
    void setAccruedFringeServiceTest() {
        AccruedFringeService newService = mock(AccruedFringeService.class);
        controller.setAccruedFringeService(newService);
        assertDoesNotThrow(() -> controller.setAccruedFringeService(newService));
    }

    // ==================== Additional Edge Case Tests ====================

    @Test
    void getAccruedFringeListWithAllNullParameters() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(isNull(), isNull(), isNull(), isNull(),
                isNull(), isNull(), isNull(), isNull(), isNull(), isNull()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                null, null, null, null, null, null, null, null, null, null);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListWithLargeDataset() throws Exception {
        List<AccruedFringeDto> mockList = new ArrayList<>();
        for (int i = 0; i < 500; i++) {
            mockList.add(createMockAccruedFringeDto());
        }
        AccruedFringeDto totalDto = new AccruedFringeDto();
        totalDto.setTotal(500);
        mockList.add(totalDto);

        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 1, 0, "test", "column", "ASC", 0, 500);

        assertNotNull(result);
        assertEquals(500, result.getDataList().size());
    }

    @Test
    void getAccruedFringeListWithNegativeStartIndex() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), eq(-1), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 1, 0, "test", "column", "ASC", -1, 10);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListWithZeroPageSize() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), anyInt(), eq(0)))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 1, 0, "test", "column", "ASC", 0, 0);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListWithMultipleFringeTypes() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), eq(5),
                anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 5, 0, "test", "column", "ASC", 0, 10);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListWithEmptyFilterString() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), eq(""), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 1, 0, "", "column", "ASC", 0, 10);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListWithMaxIntegerValues() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(eq(Integer.MAX_VALUE), eq(Integer.MAX_VALUE),
                anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                Integer.MAX_VALUE, Integer.MAX_VALUE, 0, 1, 0, "test", "column", "ASC", 0, 10);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListServiceThrowsIllegalArgumentException() throws Exception {
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenThrow(new IllegalArgumentException("Invalid parameters"));

        assertThrows(IllegalArgumentException.class, () ->
                controller.getAccruedFringeList(1, 100, 0, 1, 0, "test", "column", "ASC", 0, 10));
    }

    @Test
    void getAccruedFringeListWithInvalidSortDirection() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), eq("INVALID"), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 1, 0, "test", "column", "INVALID", 0, 10);

        assertNotNull(result);
    }

    @Test
    void getAccruedFringeListVerifyCorrectResponseStructure() throws Exception {
        List<AccruedFringeDto> mockList = createMockAccruedFringeListWithTotal();
        when(accruedFringeService.getAccruedFringeList(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyString(), anyInt(), anyInt()))
                .thenReturn(mockList);

        ResponseList<AccruedFringeDto> result = controller.getAccruedFringeList(
                1, 100, 0, 1, 0, "test", "column", "ASC", 0, 10);

        assertNotNull(result);
        assertTrue(result.getSuccess());
        assertNotNull(result.getDataList());
        assertNotNull(result.getTotal());
    }

    // ==================== Helper Methods ====================

    private List<AccruedFringeDto> createMockAccruedFringeListWithTotal() {
        List<AccruedFringeDto> list = new ArrayList<>();
        list.add(createMockAccruedFringeDto());

        AccruedFringeDto dto2 = createMockAccruedFringeDto();
        dto2.setAccruedFringeId(2);
        list.add(dto2);

        // Add total record at the end
        AccruedFringeDto totalDto = new AccruedFringeDto();
        totalDto.setTotal(2);
        list.add(totalDto);

        return list;
    }

    private AccruedFringeDto createMockAccruedFringeDto() {
        AccruedFringeDto dto = new AccruedFringeDto();
        dto.setAccruedFringeId(1);
        dto.setClientId(100);
        dto.setEorId(1);
        dto.setFringeTypeId(1);
        dto.setFringeAmount(new BigDecimal("1000.00"));
        dto.setTotal(0);
        return dto;
    }
}

