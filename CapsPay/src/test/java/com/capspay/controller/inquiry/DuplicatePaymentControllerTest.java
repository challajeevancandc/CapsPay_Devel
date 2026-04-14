package com.capspay.controller.inquiry;

import com.capspay.dto.inquiry.DuplicatePaymentDto;
import com.capspay.service.inquiry.DuplicatePaymentService;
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
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class DuplicatePaymentControllerTest {

    @Mock
    private DuplicatePaymentService duplicatePaymentService;

    @InjectMocks
    private DuplicatePaymentController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getDuplicatePaymentListSuccess() throws Exception {
        List<DuplicatePaymentDto> mockList = createMockDuplicatePaymentList();
        when(duplicatePaymentService.getDuplicatePaymentList(anyInt(), anyInt(), anyLong(), anyInt(), anyInt(),
                anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt(),
                anyString(), anyString(), anyString()))
                .thenReturn(mockList);

        ResponseList<List<DuplicatePaymentDto>> result = controller.getDuplicatePaymentList(
                1, 1, 1L, 1, 0, 0, 0, 0, 0, "2024-01-01", "2024-01-31", 0, 10, "col", "asc", "filter");

        assertNotNull(result);
        assertTrue(result.getSuccess());
        verify(duplicatePaymentService, times(1)).getDuplicatePaymentList(
                anyInt(), anyInt(), anyLong(), anyInt(), anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyInt(), anyInt(), anyString(), anyString(), anyString());
    }

    @Test
    void getDuplicatePaymentListWithNullParameters() throws Exception {
        List<DuplicatePaymentDto> mockList = createMockDuplicatePaymentList();
        when(duplicatePaymentService.getDuplicatePaymentList(isNull(), isNull(), isNull(), isNull(), isNull(),
                isNull(), isNull(), isNull(), isNull(), isNull(), isNull(), eq(0), eq(10), isNull(), isNull(), isNull()))
                .thenReturn(mockList);

        ResponseList<List<DuplicatePaymentDto>> result = controller.getDuplicatePaymentList(
                null, null, null, null, null, null, null, null, null, null, null, 0, 10, null, null, null);

        assertNotNull(result);
        assertTrue(result.getSuccess());
    }

    @Test
    void getDuplicatePaymentListThrowsException() throws Exception {
        when(duplicatePaymentService.getDuplicatePaymentList(anyInt(), anyInt(), anyLong(), anyInt(), anyInt(),
                anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt(),
                anyString(), anyString(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getDuplicatePaymentList(
                1, 1, 1L, 1, 0, 0, 0, 0, 0, "2024-01-01", "2024-01-31", 0, 10, "col", "asc", "filter"));
    }

    @Test
    void setDuplicatePaymentServiceTest() {
        DuplicatePaymentService newService = mock(DuplicatePaymentService.class);
        controller.setDuplicatePaymentService(newService);
        assertDoesNotThrow(() -> controller.setDuplicatePaymentService(newService));
    }

    @Test
    void getDuplicatePaymentListWithEmptyResult() throws Exception {
        List<DuplicatePaymentDto> emptyList = new ArrayList<>();
        DuplicatePaymentDto totalDto = new DuplicatePaymentDto();
        totalDto.setTotalCount(0);
        emptyList.add(totalDto);

        when(duplicatePaymentService.getDuplicatePaymentList(anyInt(), anyInt(), anyLong(), anyInt(), anyInt(),
                anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt(),
                anyString(), anyString(), anyString()))
                .thenReturn(emptyList);

        ResponseList<List<DuplicatePaymentDto>> result = controller.getDuplicatePaymentList(
                1, 1, 1L, 1, 0, 0, 0, 0, 0, "2024-01-01", "2024-01-31", 0, 10, "col", "asc", "filter");

        assertNotNull(result);
        assertEquals(0, result.getTotal());
    }

    @Test
    void getDuplicatePaymentListWithSpecificFilters() throws Exception {
        List<DuplicatePaymentDto> mockList = createMockDuplicatePaymentList();
        when(duplicatePaymentService.getDuplicatePaymentList(eq(1), eq(1), eq(100L), eq(1), eq(1),
                eq(1), eq(1), eq(1), eq(0), eq("2024-01-01"), eq("2024-01-31"), eq(0), eq(10),
                eq("workStartDate"), eq("desc"), anyString()))
                .thenReturn(mockList);

        ResponseList<List<DuplicatePaymentDto>> result = controller.getDuplicatePaymentList(
                1, 1, 100L, 1, 1, 1, 1, 1, 0, "2024-01-01", "2024-01-31", 0, 10, "workStartDate", "desc", "test");

        assertNotNull(result);
        assertTrue(result.getSuccess());
        assertEquals(2, result.getTotal());
    }

    @Test
    void getDuplicatePaymentListMultipleInvocations() throws Exception {
        List<DuplicatePaymentDto> mockList = createMockDuplicatePaymentList();
        when(duplicatePaymentService.getDuplicatePaymentList(anyInt(), anyInt(), anyLong(), anyInt(), anyInt(),
                anyInt(), anyInt(), anyInt(), anyInt(), anyString(), anyString(), anyInt(), anyInt(),
                anyString(), anyString(), anyString()))
                .thenReturn(mockList);

        controller.getDuplicatePaymentList(1, 1, 1L, 1, 0, 0, 0, 0, 0, "2024-01-01", "2024-01-31", 0, 10, "col", "asc", "filter");
        controller.getDuplicatePaymentList(2, 2, 2L, 0, 1, 1, 1, 1, 1, "2024-02-01", "2024-02-28", 10, 20, "date", "desc", "filter2");

        verify(duplicatePaymentService, times(2)).getDuplicatePaymentList(
                anyInt(), anyInt(), anyLong(), anyInt(), anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString(), anyString(), anyInt(), anyInt(), anyString(), anyString(), anyString());
    }

    private List<DuplicatePaymentDto> createMockDuplicatePaymentList() {
        List<DuplicatePaymentDto> list = new ArrayList<>();

        DuplicatePaymentDto dto1 = new DuplicatePaymentDto();
        dto1.setTotalCount(2);
        list.add(dto1);

        DuplicatePaymentDto dto2 = new DuplicatePaymentDto();
        dto2.setTotalCount(2);
        list.add(dto2);

        // Last element with total count
        DuplicatePaymentDto totalDto = new DuplicatePaymentDto();
        totalDto.setTotalCount(2);
        list.add(totalDto);

        return list;
    }
}
