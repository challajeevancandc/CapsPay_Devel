package com.capspay.controller.rules;

import com.capspay.dto.rules.FringeRuleAssignmentDto;
import com.capspay.service.rules.FringeRuleAssignmentService;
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
class FringeRuleAssignmentControllerTest {

    @Mock
    private FringeRuleAssignmentService fringeRuleAssignmentService;

    @InjectMocks
    private FringeRuleAssignmentController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getFringeRuleAssignmentListSuccess() throws Exception {
        Integer contractId = 1;
        List<FringeRuleAssignmentDto> mockList = createMockFringeRuleAssignmentList();
        when(fringeRuleAssignmentService.getFringeRuleAssignmentList(contractId))
                .thenReturn(mockList);

        List<FringeRuleAssignmentDto> result = controller.getFringeRuleAssignmentList(contractId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(fringeRuleAssignmentService, times(1)).getFringeRuleAssignmentList(contractId);
    }

    @Test
    void getFringeRuleAssignmentListEmptyResult() throws Exception {
        Integer contractId = 1;
        when(fringeRuleAssignmentService.getFringeRuleAssignmentList(contractId))
                .thenReturn(Collections.emptyList());

        List<FringeRuleAssignmentDto> result = controller.getFringeRuleAssignmentList(contractId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getFringeRuleAssignmentListThrowsException() throws Exception {
        Integer contractId = 1;
        when(fringeRuleAssignmentService.getFringeRuleAssignmentList(contractId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getFringeRuleAssignmentList(contractId));
    }

    @Test
    void saveOrUpdateFringeRuleAssignmentSuccess() throws Exception {
        FringeRuleAssignmentDto dto = createMockFringeRuleAssignmentDto();
        when(fringeRuleAssignmentService.saveOrUpdateFringeRuleAssignment(any(FringeRuleAssignmentDto.class)))
                .thenReturn(dto);

        FringeRuleAssignmentDto result = controller.saveOrUpdateFringeRuleAssignment(dto);

        assertNotNull(result);
        verify(fringeRuleAssignmentService, times(1)).saveOrUpdateFringeRuleAssignment(any(FringeRuleAssignmentDto.class));
    }

    @Test
    void saveOrUpdateFringeRuleAssignmentThrowsException() throws Exception {
        FringeRuleAssignmentDto dto = createMockFringeRuleAssignmentDto();
        when(fringeRuleAssignmentService.saveOrUpdateFringeRuleAssignment(any(FringeRuleAssignmentDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateFringeRuleAssignment(dto));
    }

    @Test
    void deleteFringeRuleAssignmentSuccess() throws Exception {
        List<FringeRuleAssignmentDto> dtoList = createMockFringeRuleAssignmentList();
        when(fringeRuleAssignmentService.deleteFringeRuleAssignment(anyList()))
                .thenReturn("SUCCESS");

        String result = controller.deleteFringeRuleAssignment(dtoList);

        assertNotNull(result);
        assertEquals("SUCCESS", result);
        verify(fringeRuleAssignmentService, times(1)).deleteFringeRuleAssignment(anyList());
    }

    @Test
    void deleteFringeRuleAssignmentThrowsException() throws Exception {
        List<FringeRuleAssignmentDto> dtoList = createMockFringeRuleAssignmentList();
        when(fringeRuleAssignmentService.deleteFringeRuleAssignment(anyList()))
                .thenThrow(new RuntimeException("Delete error"));

        assertThrows(RuntimeException.class, () -> controller.deleteFringeRuleAssignment(dtoList));
    }

    @Test
    void getFringeRuleAssignmentListWithNullContractId() throws Exception {
        List<FringeRuleAssignmentDto> mockList = createMockFringeRuleAssignmentList();
        when(fringeRuleAssignmentService.getFringeRuleAssignmentList(null))
                .thenReturn(mockList);

        List<FringeRuleAssignmentDto> result = controller.getFringeRuleAssignmentList(null);

        assertNotNull(result);
    }

    @Test
    void getFringeRuleAssignmentListReturnsNull() throws Exception {
        Integer contractId = 1;
        when(fringeRuleAssignmentService.getFringeRuleAssignmentList(contractId))
                .thenReturn(null);

        List<FringeRuleAssignmentDto> result = controller.getFringeRuleAssignmentList(contractId);

        assertNull(result);
    }

    @Test
    void getFringeRuleAssignmentListMultipleCalls() throws Exception {
        Integer contractId = 1;
        List<FringeRuleAssignmentDto> mockList = createMockFringeRuleAssignmentList();
        when(fringeRuleAssignmentService.getFringeRuleAssignmentList(contractId))
                .thenReturn(mockList);

        controller.getFringeRuleAssignmentList(contractId);
        controller.getFringeRuleAssignmentList(contractId);

        verify(fringeRuleAssignmentService, times(2)).getFringeRuleAssignmentList(contractId);
    }

    @Test
    void saveOrUpdateFringeRuleAssignmentMultipleCalls() throws Exception {
        FringeRuleAssignmentDto dto = createMockFringeRuleAssignmentDto();
        when(fringeRuleAssignmentService.saveOrUpdateFringeRuleAssignment(any(FringeRuleAssignmentDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateFringeRuleAssignment(dto);
        controller.saveOrUpdateFringeRuleAssignment(dto);

        verify(fringeRuleAssignmentService, times(2)).saveOrUpdateFringeRuleAssignment(any(FringeRuleAssignmentDto.class));
    }

    @Test
    void deleteFringeRuleAssignmentMultipleCalls() throws Exception {
        List<FringeRuleAssignmentDto> dtoList = createMockFringeRuleAssignmentList();
        when(fringeRuleAssignmentService.deleteFringeRuleAssignment(anyList()))
                .thenReturn("SUCCESS");

        controller.deleteFringeRuleAssignment(dtoList);
        controller.deleteFringeRuleAssignment(dtoList);

        verify(fringeRuleAssignmentService, times(2)).deleteFringeRuleAssignment(anyList());
    }

    @Test
    void getFringeRuleAssignmentListThrowsNullPointerException() throws Exception {
        Integer contractId = 1;
        when(fringeRuleAssignmentService.getFringeRuleAssignmentList(contractId))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getFringeRuleAssignmentList(contractId));
    }

    @Test
    void saveOrUpdateFringeRuleAssignmentThrowsNullPointerException() throws Exception {
        FringeRuleAssignmentDto dto = createMockFringeRuleAssignmentDto();
        when(fringeRuleAssignmentService.saveOrUpdateFringeRuleAssignment(any(FringeRuleAssignmentDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateFringeRuleAssignment(dto));
    }

    @Test
    void deleteFringeRuleAssignmentWithEmptyList() throws Exception {
        List<FringeRuleAssignmentDto> emptyList = Collections.emptyList();
        when(fringeRuleAssignmentService.deleteFringeRuleAssignment(emptyList))
                .thenReturn("NO_RECORDS");

        String result = controller.deleteFringeRuleAssignment(emptyList);

        assertNotNull(result);
    }

    @Test
    void getFringeRuleAssignmentListWithSingleItem() throws Exception {
        Integer contractId = 1;
        List<FringeRuleAssignmentDto> singleList = new ArrayList<>();
        FringeRuleAssignmentDto dto = new FringeRuleAssignmentDto();
        singleList.add(dto);

        when(fringeRuleAssignmentService.getFringeRuleAssignmentList(contractId))
                .thenReturn(singleList);

        List<FringeRuleAssignmentDto> result = controller.getFringeRuleAssignmentList(contractId);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateFringeRuleAssignmentReturnsNull() throws Exception {
        FringeRuleAssignmentDto dto = createMockFringeRuleAssignmentDto();
        when(fringeRuleAssignmentService.saveOrUpdateFringeRuleAssignment(any(FringeRuleAssignmentDto.class)))
                .thenReturn(null);

        FringeRuleAssignmentDto result = controller.saveOrUpdateFringeRuleAssignment(dto);

        assertNull(result);
    }

    @Test
    void getFringeRuleAssignmentListWithZeroContractId() throws Exception {
        Integer contractId = 0;
        List<FringeRuleAssignmentDto> mockList = createMockFringeRuleAssignmentList();
        when(fringeRuleAssignmentService.getFringeRuleAssignmentList(contractId))
                .thenReturn(mockList);

        List<FringeRuleAssignmentDto> result = controller.getFringeRuleAssignmentList(contractId);

        assertNotNull(result);
    }

    @Test
    void getFringeRuleAssignmentListWithNegativeContractId() throws Exception {
        Integer contractId = -1;
        when(fringeRuleAssignmentService.getFringeRuleAssignmentList(contractId))
                .thenReturn(Collections.emptyList());

        List<FringeRuleAssignmentDto> result = controller.getFringeRuleAssignmentList(contractId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateFringeRuleAssignmentWithNullDto() throws Exception {
        when(fringeRuleAssignmentService.saveOrUpdateFringeRuleAssignment(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateFringeRuleAssignment(null));
    }

    @Test
    void getFringeRuleAssignmentListThrowsIllegalArgumentException() throws Exception {
        Integer contractId = 1;
        when(fringeRuleAssignmentService.getFringeRuleAssignmentList(contractId))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getFringeRuleAssignmentList(contractId));
    }

    private List<FringeRuleAssignmentDto> createMockFringeRuleAssignmentList() {
        List<FringeRuleAssignmentDto> list = new ArrayList<>();
        FringeRuleAssignmentDto dto1 = new FringeRuleAssignmentDto();
        list.add(dto1);

        FringeRuleAssignmentDto dto2 = new FringeRuleAssignmentDto();
        list.add(dto2);

        return list;
    }

    private FringeRuleAssignmentDto createMockFringeRuleAssignmentDto() {
        FringeRuleAssignmentDto dto = new FringeRuleAssignmentDto();
        return dto;
    }
}
