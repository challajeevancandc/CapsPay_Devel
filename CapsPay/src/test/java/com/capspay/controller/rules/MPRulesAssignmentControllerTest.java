package com.capspay.controller.rules;

import com.capspay.dto.rules.MPRuleAssignmentDto;
import com.capspay.service.rules.MPRuleAssignmentService;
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
class MPRulesAssignmentControllerTest {

    @Mock
    private MPRuleAssignmentService mpRuleAssignmentService;

    @InjectMocks
    private MPRulesAssignmentController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getMPRuleAssignmentListSuccess() throws Exception {
        Integer contractId = 1;
        List<MPRuleAssignmentDto> mockList = createMockMPRuleAssignmentList();
        when(mpRuleAssignmentService.getMPRuleAssignmentList(contractId))
                .thenReturn(mockList);

        List<MPRuleAssignmentDto> result = controller.getMPRuleAssignmentList(contractId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(mpRuleAssignmentService, times(1)).getMPRuleAssignmentList(contractId);
    }

    @Test
    void getMPRuleAssignmentListEmptyResult() throws Exception {
        Integer contractId = 1;
        when(mpRuleAssignmentService.getMPRuleAssignmentList(contractId))
                .thenReturn(Collections.emptyList());

        List<MPRuleAssignmentDto> result = controller.getMPRuleAssignmentList(contractId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getMPRuleAssignmentListThrowsException() throws Exception {
        Integer contractId = 1;
        when(mpRuleAssignmentService.getMPRuleAssignmentList(contractId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getMPRuleAssignmentList(contractId));
    }

    @Test
    void saveOrUpdateMPRuleAssignmentSuccess() throws Exception {
        MPRuleAssignmentDto dto = createMockMPRuleAssignmentDto();
        when(mpRuleAssignmentService.saveOrUpdateMPRuleAssignment(any(MPRuleAssignmentDto.class)))
                .thenReturn(dto);

        MPRuleAssignmentDto result = controller.saveOrUpdateMPRuleAssignment(dto);

        assertNotNull(result);
        verify(mpRuleAssignmentService, times(1)).saveOrUpdateMPRuleAssignment(any(MPRuleAssignmentDto.class));
    }

    @Test
    void saveOrUpdateMPRuleAssignmentThrowsException() throws Exception {
        MPRuleAssignmentDto dto = createMockMPRuleAssignmentDto();
        when(mpRuleAssignmentService.saveOrUpdateMPRuleAssignment(any(MPRuleAssignmentDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateMPRuleAssignment(dto));
    }

    @Test
    void deleteOTRuleAssignmentSuccess() throws Exception {
        List<MPRuleAssignmentDto> dtoList = createMockMPRuleAssignmentList();
        when(mpRuleAssignmentService.deleteMpRuleAssignment(anyList()))
                .thenReturn("SUCCESS");

        String result = controller.deleteOTRuleAssignment(dtoList);

        assertNotNull(result);
        assertEquals("SUCCESS", result);
        verify(mpRuleAssignmentService, times(1)).deleteMpRuleAssignment(anyList());
    }

    @Test
    void deleteOTRuleAssignmentThrowsException() throws Exception {
        List<MPRuleAssignmentDto> dtoList = createMockMPRuleAssignmentList();
        when(mpRuleAssignmentService.deleteMpRuleAssignment(anyList()))
                .thenThrow(new RuntimeException("Delete error"));

        assertThrows(RuntimeException.class, () -> controller.deleteOTRuleAssignment(dtoList));
    }

    @Test
    void getMPRuleAssignmentListWithNullContractId() throws Exception {
        List<MPRuleAssignmentDto> mockList = createMockMPRuleAssignmentList();
        when(mpRuleAssignmentService.getMPRuleAssignmentList(null))
                .thenReturn(mockList);

        List<MPRuleAssignmentDto> result = controller.getMPRuleAssignmentList(null);

        assertNotNull(result);
    }

    @Test
    void getMPRuleAssignmentListReturnsNull() throws Exception {
        Integer contractId = 1;
        when(mpRuleAssignmentService.getMPRuleAssignmentList(contractId))
                .thenReturn(null);

        List<MPRuleAssignmentDto> result = controller.getMPRuleAssignmentList(contractId);

        assertNull(result);
    }

    @Test
    void getMPRuleAssignmentListMultipleCalls() throws Exception {
        Integer contractId = 1;
        List<MPRuleAssignmentDto> mockList = createMockMPRuleAssignmentList();
        when(mpRuleAssignmentService.getMPRuleAssignmentList(contractId))
                .thenReturn(mockList);

        controller.getMPRuleAssignmentList(contractId);
        controller.getMPRuleAssignmentList(contractId);

        verify(mpRuleAssignmentService, times(2)).getMPRuleAssignmentList(contractId);
    }

    @Test
    void saveOrUpdateMPRuleAssignmentMultipleCalls() throws Exception {
        MPRuleAssignmentDto dto = createMockMPRuleAssignmentDto();
        when(mpRuleAssignmentService.saveOrUpdateMPRuleAssignment(any(MPRuleAssignmentDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateMPRuleAssignment(dto);
        controller.saveOrUpdateMPRuleAssignment(dto);

        verify(mpRuleAssignmentService, times(2)).saveOrUpdateMPRuleAssignment(any(MPRuleAssignmentDto.class));
    }

    @Test
    void deleteOTRuleAssignmentMultipleCalls() throws Exception {
        List<MPRuleAssignmentDto> dtoList = createMockMPRuleAssignmentList();
        when(mpRuleAssignmentService.deleteMpRuleAssignment(anyList()))
                .thenReturn("SUCCESS");

        controller.deleteOTRuleAssignment(dtoList);
        controller.deleteOTRuleAssignment(dtoList);

        verify(mpRuleAssignmentService, times(2)).deleteMpRuleAssignment(anyList());
    }

    @Test
    void getMPRuleAssignmentListThrowsNullPointerException() throws Exception {
        Integer contractId = 1;
        when(mpRuleAssignmentService.getMPRuleAssignmentList(contractId))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getMPRuleAssignmentList(contractId));
    }

    @Test
    void saveOrUpdateMPRuleAssignmentThrowsNullPointerException() throws Exception {
        MPRuleAssignmentDto dto = createMockMPRuleAssignmentDto();
        when(mpRuleAssignmentService.saveOrUpdateMPRuleAssignment(any(MPRuleAssignmentDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateMPRuleAssignment(dto));
    }

    @Test
    void deleteOTRuleAssignmentWithEmptyList() throws Exception {
        List<MPRuleAssignmentDto> emptyList = Collections.emptyList();
        when(mpRuleAssignmentService.deleteMpRuleAssignment(emptyList))
                .thenReturn("NO_RECORDS");

        String result = controller.deleteOTRuleAssignment(emptyList);

        assertNotNull(result);
    }

    @Test
    void getMPRuleAssignmentListWithSingleItem() throws Exception {
        Integer contractId = 1;
        List<MPRuleAssignmentDto> singleList = new ArrayList<>();
        MPRuleAssignmentDto dto = new MPRuleAssignmentDto();
        singleList.add(dto);

        when(mpRuleAssignmentService.getMPRuleAssignmentList(contractId))
                .thenReturn(singleList);

        List<MPRuleAssignmentDto> result = controller.getMPRuleAssignmentList(contractId);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateMPRuleAssignmentReturnsNull() throws Exception {
        MPRuleAssignmentDto dto = createMockMPRuleAssignmentDto();
        when(mpRuleAssignmentService.saveOrUpdateMPRuleAssignment(any(MPRuleAssignmentDto.class)))
                .thenReturn(null);

        MPRuleAssignmentDto result = controller.saveOrUpdateMPRuleAssignment(dto);

        assertNull(result);
    }

    @Test
    void getMPRuleAssignmentListWithZeroContractId() throws Exception {
        Integer contractId = 0;
        List<MPRuleAssignmentDto> mockList = createMockMPRuleAssignmentList();
        when(mpRuleAssignmentService.getMPRuleAssignmentList(contractId))
                .thenReturn(mockList);

        List<MPRuleAssignmentDto> result = controller.getMPRuleAssignmentList(contractId);

        assertNotNull(result);
    }

    @Test
    void getMPRuleAssignmentListWithNegativeContractId() throws Exception {
        Integer contractId = -1;
        when(mpRuleAssignmentService.getMPRuleAssignmentList(contractId))
                .thenReturn(Collections.emptyList());

        List<MPRuleAssignmentDto> result = controller.getMPRuleAssignmentList(contractId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateMPRuleAssignmentWithNullDto() throws Exception {
        when(mpRuleAssignmentService.saveOrUpdateMPRuleAssignment(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateMPRuleAssignment(null));
    }

    @Test
    void getMPRuleAssignmentListThrowsIllegalArgumentException() throws Exception {
        Integer contractId = 1;
        when(mpRuleAssignmentService.getMPRuleAssignmentList(contractId))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getMPRuleAssignmentList(contractId));
    }

    private List<MPRuleAssignmentDto> createMockMPRuleAssignmentList() {
        List<MPRuleAssignmentDto> list = new ArrayList<>();
        MPRuleAssignmentDto dto1 = new MPRuleAssignmentDto();
        list.add(dto1);

        MPRuleAssignmentDto dto2 = new MPRuleAssignmentDto();
        list.add(dto2);

        return list;
    }

    private MPRuleAssignmentDto createMockMPRuleAssignmentDto() {
        MPRuleAssignmentDto dto = new MPRuleAssignmentDto();
        return dto;
    }
}
