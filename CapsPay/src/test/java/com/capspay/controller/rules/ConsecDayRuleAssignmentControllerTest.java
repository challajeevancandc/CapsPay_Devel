package com.capspay.controller.rules;

import com.capspay.dto.rules.ConsecDayRuleAssignmentDto;
import com.capspay.service.rules.ConsecDayRuleAssignmentService;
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
class ConsecDayRuleAssignmentControllerTest {

    @Mock
    private ConsecDayRuleAssignmentService consecDayRuleAssignmentService;

    @InjectMocks
    private ConsecDayRuleAssignmentController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getConsecDayRuleAssignmentListSuccess() throws Exception {
        Integer contractId = 1;
        List<ConsecDayRuleAssignmentDto> mockList = createMockConsecDayRuleAssignmentList();
        when(consecDayRuleAssignmentService.getConsecDayRuleAssignmentList(contractId))
                .thenReturn(mockList);

        List<ConsecDayRuleAssignmentDto> result = controller.getConsecDayRuleAssignmentList(contractId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(consecDayRuleAssignmentService, times(1)).getConsecDayRuleAssignmentList(contractId);
    }

    @Test
    void getConsecDayRuleAssignmentListEmptyResult() throws Exception {
        Integer contractId = 1;
        when(consecDayRuleAssignmentService.getConsecDayRuleAssignmentList(contractId))
                .thenReturn(Collections.emptyList());

        List<ConsecDayRuleAssignmentDto> result = controller.getConsecDayRuleAssignmentList(contractId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getConsecDayRuleAssignmentListThrowsException() throws Exception {
        Integer contractId = 1;
        when(consecDayRuleAssignmentService.getConsecDayRuleAssignmentList(contractId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getConsecDayRuleAssignmentList(contractId));
    }

    @Test
    void saveOrUpdateConsecDayRuleAssignmentSuccess() throws Exception {
        ConsecDayRuleAssignmentDto dto = createMockConsecDayRuleAssignmentDto();
        when(consecDayRuleAssignmentService.saveOrUpdateConsecDayRuleAssignment(any(ConsecDayRuleAssignmentDto.class)))
                .thenReturn(dto);

        ConsecDayRuleAssignmentDto result = controller.saveOrUpdateConsecDayRuleAssignment(dto);

        assertNotNull(result);
        verify(consecDayRuleAssignmentService, times(1)).saveOrUpdateConsecDayRuleAssignment(any(ConsecDayRuleAssignmentDto.class));
    }

    @Test
    void saveOrUpdateConsecDayRuleAssignmentThrowsException() throws Exception {
        ConsecDayRuleAssignmentDto dto = createMockConsecDayRuleAssignmentDto();
        when(consecDayRuleAssignmentService.saveOrUpdateConsecDayRuleAssignment(any(ConsecDayRuleAssignmentDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateConsecDayRuleAssignment(dto));
    }

    @Test
    void deleteConsecRuleAssignmentSuccess() throws Exception {
        List<ConsecDayRuleAssignmentDto> dtoList = createMockConsecDayRuleAssignmentList();
        when(consecDayRuleAssignmentService.deleteConsecRuleAssignment(anyList()))
                .thenReturn("SUCCESS");

        String result = controller.deleteConsecRuleAssignment(dtoList);

        assertNotNull(result);
        assertEquals("SUCCESS", result);
        verify(consecDayRuleAssignmentService, times(1)).deleteConsecRuleAssignment(anyList());
    }

    @Test
    void deleteConsecRuleAssignmentThrowsException() throws Exception {
        List<ConsecDayRuleAssignmentDto> dtoList = createMockConsecDayRuleAssignmentList();
        when(consecDayRuleAssignmentService.deleteConsecRuleAssignment(anyList()))
                .thenThrow(new RuntimeException("Delete error"));

        assertThrows(RuntimeException.class, () -> controller.deleteConsecRuleAssignment(dtoList));
    }

    @Test
    void getConsecDayRuleAssignmentListWithNullContractId() throws Exception {
        List<ConsecDayRuleAssignmentDto> mockList = createMockConsecDayRuleAssignmentList();
        when(consecDayRuleAssignmentService.getConsecDayRuleAssignmentList(null))
                .thenReturn(mockList);

        List<ConsecDayRuleAssignmentDto> result = controller.getConsecDayRuleAssignmentList(null);

        assertNotNull(result);
    }

    @Test
    void getConsecDayRuleAssignmentListReturnsNull() throws Exception {
        Integer contractId = 1;
        when(consecDayRuleAssignmentService.getConsecDayRuleAssignmentList(contractId))
                .thenReturn(null);

        List<ConsecDayRuleAssignmentDto> result = controller.getConsecDayRuleAssignmentList(contractId);

        assertNull(result);
    }

    @Test
    void getConsecDayRuleAssignmentListMultipleCalls() throws Exception {
        Integer contractId = 1;
        List<ConsecDayRuleAssignmentDto> mockList = createMockConsecDayRuleAssignmentList();
        when(consecDayRuleAssignmentService.getConsecDayRuleAssignmentList(contractId))
                .thenReturn(mockList);

        controller.getConsecDayRuleAssignmentList(contractId);
        controller.getConsecDayRuleAssignmentList(contractId);

        verify(consecDayRuleAssignmentService, times(2)).getConsecDayRuleAssignmentList(contractId);
    }

    @Test
    void saveOrUpdateConsecDayRuleAssignmentMultipleCalls() throws Exception {
        ConsecDayRuleAssignmentDto dto = createMockConsecDayRuleAssignmentDto();
        when(consecDayRuleAssignmentService.saveOrUpdateConsecDayRuleAssignment(any(ConsecDayRuleAssignmentDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateConsecDayRuleAssignment(dto);
        controller.saveOrUpdateConsecDayRuleAssignment(dto);

        verify(consecDayRuleAssignmentService, times(2)).saveOrUpdateConsecDayRuleAssignment(any(ConsecDayRuleAssignmentDto.class));
    }

    @Test
    void deleteConsecRuleAssignmentMultipleCalls() throws Exception {
        List<ConsecDayRuleAssignmentDto> dtoList = createMockConsecDayRuleAssignmentList();
        when(consecDayRuleAssignmentService.deleteConsecRuleAssignment(anyList()))
                .thenReturn("SUCCESS");

        controller.deleteConsecRuleAssignment(dtoList);
        controller.deleteConsecRuleAssignment(dtoList);

        verify(consecDayRuleAssignmentService, times(2)).deleteConsecRuleAssignment(anyList());
    }

    @Test
    void getConsecDayRuleAssignmentListThrowsNullPointerException() throws Exception {
        Integer contractId = 1;
        when(consecDayRuleAssignmentService.getConsecDayRuleAssignmentList(contractId))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getConsecDayRuleAssignmentList(contractId));
    }

    @Test
    void saveOrUpdateConsecDayRuleAssignmentThrowsNullPointerException() throws Exception {
        ConsecDayRuleAssignmentDto dto = createMockConsecDayRuleAssignmentDto();
        when(consecDayRuleAssignmentService.saveOrUpdateConsecDayRuleAssignment(any(ConsecDayRuleAssignmentDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateConsecDayRuleAssignment(dto));
    }

    @Test
    void deleteConsecRuleAssignmentWithEmptyList() throws Exception {
        List<ConsecDayRuleAssignmentDto> emptyList = Collections.emptyList();
        when(consecDayRuleAssignmentService.deleteConsecRuleAssignment(emptyList))
                .thenReturn("NO_RECORDS");

        String result = controller.deleteConsecRuleAssignment(emptyList);

        assertNotNull(result);
    }

    @Test
    void getConsecDayRuleAssignmentListWithSingleItem() throws Exception {
        Integer contractId = 1;
        List<ConsecDayRuleAssignmentDto> singleList = new ArrayList<>();
        ConsecDayRuleAssignmentDto dto = new ConsecDayRuleAssignmentDto();
        singleList.add(dto);

        when(consecDayRuleAssignmentService.getConsecDayRuleAssignmentList(contractId))
                .thenReturn(singleList);

        List<ConsecDayRuleAssignmentDto> result = controller.getConsecDayRuleAssignmentList(contractId);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateConsecDayRuleAssignmentReturnsNull() throws Exception {
        ConsecDayRuleAssignmentDto dto = createMockConsecDayRuleAssignmentDto();
        when(consecDayRuleAssignmentService.saveOrUpdateConsecDayRuleAssignment(any(ConsecDayRuleAssignmentDto.class)))
                .thenReturn(null);

        ConsecDayRuleAssignmentDto result = controller.saveOrUpdateConsecDayRuleAssignment(dto);

        assertNull(result);
    }

    @Test
    void getConsecDayRuleAssignmentListWithZeroContractId() throws Exception {
        Integer contractId = 0;
        List<ConsecDayRuleAssignmentDto> mockList = createMockConsecDayRuleAssignmentList();
        when(consecDayRuleAssignmentService.getConsecDayRuleAssignmentList(contractId))
                .thenReturn(mockList);

        List<ConsecDayRuleAssignmentDto> result = controller.getConsecDayRuleAssignmentList(contractId);

        assertNotNull(result);
    }

    @Test
    void getConsecDayRuleAssignmentListWithNegativeContractId() throws Exception {
        Integer contractId = -1;
        when(consecDayRuleAssignmentService.getConsecDayRuleAssignmentList(contractId))
                .thenReturn(Collections.emptyList());

        List<ConsecDayRuleAssignmentDto> result = controller.getConsecDayRuleAssignmentList(contractId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateConsecDayRuleAssignmentWithNullDto() throws Exception {
        when(consecDayRuleAssignmentService.saveOrUpdateConsecDayRuleAssignment(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateConsecDayRuleAssignment(null));
    }

    @Test
    void getConsecDayRuleAssignmentListThrowsIllegalArgumentException() throws Exception {
        Integer contractId = 1;
        when(consecDayRuleAssignmentService.getConsecDayRuleAssignmentList(contractId))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getConsecDayRuleAssignmentList(contractId));
    }

    private List<ConsecDayRuleAssignmentDto> createMockConsecDayRuleAssignmentList() {
        List<ConsecDayRuleAssignmentDto> list = new ArrayList<>();
        ConsecDayRuleAssignmentDto dto1 = new ConsecDayRuleAssignmentDto();
        list.add(dto1);

        ConsecDayRuleAssignmentDto dto2 = new ConsecDayRuleAssignmentDto();
        list.add(dto2);

        return list;
    }

    private ConsecDayRuleAssignmentDto createMockConsecDayRuleAssignmentDto() {
        ConsecDayRuleAssignmentDto dto = new ConsecDayRuleAssignmentDto();
        return dto;
    }
}
