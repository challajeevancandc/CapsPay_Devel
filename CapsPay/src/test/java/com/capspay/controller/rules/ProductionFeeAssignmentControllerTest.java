package com.capspay.controller.rules;

import com.capspay.dto.rules.ProductionFeeAssignmentDto;
import com.capspay.service.rules.ProductionFeeAssignmentService;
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
class ProductionFeeAssignmentControllerTest {

    @Mock
    private ProductionFeeAssignmentService productionFeeAssignmentService;

    @InjectMocks
    private ProductionFeeAssignmentController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getProductionFeeAssignmentListSuccess() throws Exception {
        List<ProductionFeeAssignmentDto> mockList = createMockProductionFeeAssignmentList();
        when(productionFeeAssignmentService.getProductionFeeAssignmentList(anyInt()))
                .thenReturn(mockList);

        List<ProductionFeeAssignmentDto> result = controller.getProductionFeeAssignmentList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(productionFeeAssignmentService, times(1)).getProductionFeeAssignmentList(1);
    }

    @Test
    void getProductionFeeAssignmentListEmptyResult() throws Exception {
        when(productionFeeAssignmentService.getProductionFeeAssignmentList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ProductionFeeAssignmentDto> result = controller.getProductionFeeAssignmentList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getProductionFeeAssignmentListWithNullContractId() throws Exception {
        List<ProductionFeeAssignmentDto> mockList = createMockProductionFeeAssignmentList();
        when(productionFeeAssignmentService.getProductionFeeAssignmentList(isNull()))
                .thenReturn(mockList);

        List<ProductionFeeAssignmentDto> result = controller.getProductionFeeAssignmentList(null);

        assertNotNull(result);
    }

    @Test
    void getProductionFeeAssignmentListThrowsException() throws Exception {
        when(productionFeeAssignmentService.getProductionFeeAssignmentList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getProductionFeeAssignmentList(1));
    }

    @Test
    void getProductionFeeAssignmentListReturnsNull() throws Exception {
        when(productionFeeAssignmentService.getProductionFeeAssignmentList(anyInt()))
                .thenReturn(null);

        List<ProductionFeeAssignmentDto> result = controller.getProductionFeeAssignmentList(1);

        assertNull(result);
    }

    @Test
    void saveOrUpdateProductionFeeAssignmentWithExistingRecord() throws Exception {
        ProductionFeeAssignmentDto inputDto = createMockProductionFeeAssignmentDto();
        ProductionFeeAssignmentDto savedDto = createMockProductionFeeAssignmentDto();
        savedDto.setProductionFeeAssignemntId(100);

        when(productionFeeAssignmentService.saveOrUpdateProductionFeeAssignment(any(ProductionFeeAssignmentDto.class)))
                .thenReturn(savedDto);

        ProductionFeeAssignmentDto result = controller.saveOrUpdateProductionFeeAssignment(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(100), result.getProductionFeeAssignemntId());
        verify(productionFeeAssignmentService, times(1)).saveOrUpdateProductionFeeAssignment(any(ProductionFeeAssignmentDto.class));
    }

    @Test
    void saveOrUpdateProductionFeeAssignmentThrowsException() throws Exception {
        ProductionFeeAssignmentDto inputDto = createMockProductionFeeAssignmentDto();
        when(productionFeeAssignmentService.saveOrUpdateProductionFeeAssignment(any(ProductionFeeAssignmentDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateProductionFeeAssignment(inputDto));
    }

    @Test
    void saveOrUpdateProductionFeeAssignmentReturnsNull() throws Exception {
        ProductionFeeAssignmentDto inputDto = createMockProductionFeeAssignmentDto();
        when(productionFeeAssignmentService.saveOrUpdateProductionFeeAssignment(any(ProductionFeeAssignmentDto.class)))
                .thenReturn(null);

        ProductionFeeAssignmentDto result = controller.saveOrUpdateProductionFeeAssignment(inputDto);

        assertNull(result);
    }

    @Test
    void getProductionFeeAssignmentListWithZeroContractId() throws Exception {
        List<ProductionFeeAssignmentDto> mockList = createMockProductionFeeAssignmentList();
        when(productionFeeAssignmentService.getProductionFeeAssignmentList(eq(0)))
                .thenReturn(mockList);

        List<ProductionFeeAssignmentDto> result = controller.getProductionFeeAssignmentList(0);

        assertNotNull(result);
    }

    @Test
    void getProductionFeeAssignmentListThrowsNullPointerException() throws Exception {
        when(productionFeeAssignmentService.getProductionFeeAssignmentList(anyInt()))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getProductionFeeAssignmentList(1));
    }

    @Test
    void saveOrUpdateProductionFeeAssignmentThrowsNullPointerException() throws Exception {
        ProductionFeeAssignmentDto inputDto = createMockProductionFeeAssignmentDto();
        when(productionFeeAssignmentService.saveOrUpdateProductionFeeAssignment(any(ProductionFeeAssignmentDto.class)))
                .thenThrow(new NullPointerException("Null encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateProductionFeeAssignment(inputDto));
    }

    @Test
    void getProductionFeeAssignmentListWithLargeContractId() throws Exception {
        List<ProductionFeeAssignmentDto> mockList = createMockProductionFeeAssignmentList();
        when(productionFeeAssignmentService.getProductionFeeAssignmentList(eq(999999)))
                .thenReturn(mockList);

        List<ProductionFeeAssignmentDto> result = controller.getProductionFeeAssignmentList(999999);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateProductionFeeAssignmentWithNewRecord() throws Exception {
        ProductionFeeAssignmentDto inputDto = createMockProductionFeeAssignmentDto();
        inputDto.setProductionFeeAssignemntId(null);

        ProductionFeeAssignmentDto savedDto = createMockProductionFeeAssignmentDto();
        savedDto.setProductionFeeAssignemntId(1);

        when(productionFeeAssignmentService.saveOrUpdateProductionFeeAssignment(any(ProductionFeeAssignmentDto.class)))
                .thenReturn(savedDto);

        ProductionFeeAssignmentDto result = controller.saveOrUpdateProductionFeeAssignment(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getProductionFeeAssignemntId());
    }

    @Test
    void getProductionFeeAssignmentListMultipleCalls() throws Exception {
        List<ProductionFeeAssignmentDto> mockList = createMockProductionFeeAssignmentList();
        when(productionFeeAssignmentService.getProductionFeeAssignmentList(anyInt()))
                .thenReturn(mockList);

        controller.getProductionFeeAssignmentList(1);
        controller.getProductionFeeAssignmentList(1);

        verify(productionFeeAssignmentService, times(2)).getProductionFeeAssignmentList(1);
    }

    @Test
    void saveOrUpdateProductionFeeAssignmentThrowsIllegalArgumentException() throws Exception {
        ProductionFeeAssignmentDto inputDto = createMockProductionFeeAssignmentDto();
        when(productionFeeAssignmentService.saveOrUpdateProductionFeeAssignment(any(ProductionFeeAssignmentDto.class)))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.saveOrUpdateProductionFeeAssignment(inputDto));
    }

    @Test
    void getProductionFeeAssignmentListWithLargeResultSet() throws Exception {
        List<ProductionFeeAssignmentDto> largeList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            ProductionFeeAssignmentDto dto = new ProductionFeeAssignmentDto();
            dto.setProductionFeeAssignemntId(i);
            dto.setContractId(1);
            largeList.add(dto);
        }

        when(productionFeeAssignmentService.getProductionFeeAssignmentList(anyInt()))
                .thenReturn(largeList);

        List<ProductionFeeAssignmentDto> result = controller.getProductionFeeAssignmentList(1);

        assertNotNull(result);
        assertEquals(100, result.size());
    }

    @Test
    void saveOrUpdateProductionFeeAssignmentMultipleCalls() throws Exception {
        ProductionFeeAssignmentDto inputDto = createMockProductionFeeAssignmentDto();
        when(productionFeeAssignmentService.saveOrUpdateProductionFeeAssignment(any(ProductionFeeAssignmentDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdateProductionFeeAssignment(inputDto);
        controller.saveOrUpdateProductionFeeAssignment(inputDto);

        verify(productionFeeAssignmentService, times(2)).saveOrUpdateProductionFeeAssignment(any(ProductionFeeAssignmentDto.class));
    }

    @Test
    void getProductionFeeAssignmentListThrowsGenericException() throws Exception {
        when(productionFeeAssignmentService.getProductionFeeAssignmentList(anyInt()))
                .thenThrow(new Exception("Generic error"));

        assertThrows(Exception.class, () -> controller.getProductionFeeAssignmentList(1));
    }

    @Test
    void saveOrUpdateProductionFeeAssignmentThrowsGenericException() throws Exception {
        ProductionFeeAssignmentDto inputDto = createMockProductionFeeAssignmentDto();
        when(productionFeeAssignmentService.saveOrUpdateProductionFeeAssignment(any(ProductionFeeAssignmentDto.class)))
                .thenThrow(new Exception("Save error"));

        assertThrows(Exception.class, () -> controller.saveOrUpdateProductionFeeAssignment(inputDto));
    }

    @Test
    void getProductionFeeAssignmentListWithNegativeContractId() throws Exception {
        List<ProductionFeeAssignmentDto> mockList = createMockProductionFeeAssignmentList();
        when(productionFeeAssignmentService.getProductionFeeAssignmentList(eq(-1)))
                .thenReturn(mockList);

        List<ProductionFeeAssignmentDto> result = controller.getProductionFeeAssignmentList(-1);

        assertNotNull(result);
    }

    private List<ProductionFeeAssignmentDto> createMockProductionFeeAssignmentList() {
        List<ProductionFeeAssignmentDto> list = new ArrayList<>();
        list.add(createMockProductionFeeAssignmentDto());
        list.add(createMockProductionFeeAssignmentDto());
        return list;
    }

    private ProductionFeeAssignmentDto createMockProductionFeeAssignmentDto() {
        ProductionFeeAssignmentDto dto = new ProductionFeeAssignmentDto();
        dto.setProductionFeeAssignemntId(1);
        dto.setContractId(1);
        return dto;
    }
}
