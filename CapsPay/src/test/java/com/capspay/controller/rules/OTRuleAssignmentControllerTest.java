package com.capspay.controller.rules;

import com.capspay.dto.rules.OTRuleAssignmentDto;
import com.capspay.service.rules.OTRuleAssignmentService;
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
class OTRuleAssignmentControllerTest {

    @Mock
    private OTRuleAssignmentService otRuleAssignmentService;

    @InjectMocks
    private OTRuleAssignmentController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getOTRuleAssignmentListSuccess() throws Exception {
        Integer contractId = 1;
        List<OTRuleAssignmentDto> mockList = createMockOTRuleAssignmentList();
        when(otRuleAssignmentService.getOTRuleAssignmentList(contractId))
                .thenReturn(mockList);

        List<OTRuleAssignmentDto> result = controller.getOTRuleAssignmentList(contractId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(otRuleAssignmentService, times(1)).getOTRuleAssignmentList(contractId);
    }

    @Test
    void getOTRuleAssignmentListEmptyResult() throws Exception {
        Integer contractId = 1;
        when(otRuleAssignmentService.getOTRuleAssignmentList(contractId))
                .thenReturn(Collections.emptyList());

        List<OTRuleAssignmentDto> result = controller.getOTRuleAssignmentList(contractId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getOTRuleAssignmentListThrowsException() throws Exception {
        Integer contractId = 1;
        when(otRuleAssignmentService.getOTRuleAssignmentList(contractId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getOTRuleAssignmentList(contractId));
    }

    @Test
    void saveOrUpdateOTRuleAssignmentSuccess() throws Exception {
        OTRuleAssignmentDto dto = createMockOTRuleAssignmentDto();
        when(otRuleAssignmentService.saveOrUpdateOTRuleAssignment(any(OTRuleAssignmentDto.class)))
                .thenReturn(dto);

        OTRuleAssignmentDto result = controller.saveOrUpdateOTRuleAssignment(dto);

        assertNotNull(result);
        verify(otRuleAssignmentService, times(1)).saveOrUpdateOTRuleAssignment(any(OTRuleAssignmentDto.class));
    }

    @Test
    void saveOrUpdateOTRuleAssignmentThrowsException() throws Exception {
        OTRuleAssignmentDto dto = createMockOTRuleAssignmentDto();
        when(otRuleAssignmentService.saveOrUpdateOTRuleAssignment(any(OTRuleAssignmentDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateOTRuleAssignment(dto));
    }

    @Test
    void deleteOTRuleAssignmentSuccess() throws Exception {
        List<OTRuleAssignmentDto> dtoList = createMockOTRuleAssignmentList();
        when(otRuleAssignmentService.deleteOTRuleAssignment(anyList()))
                .thenReturn("SUCCESS");

        String result = controller.deleteOTRuleAssignment(dtoList);

        assertNotNull(result);
        assertEquals("SUCCESS", result);
        verify(otRuleAssignmentService, times(1)).deleteOTRuleAssignment(anyList());
    }

    @Test
    void deleteOTRuleAssignmentThrowsException() throws Exception {
        List<OTRuleAssignmentDto> dtoList = createMockOTRuleAssignmentList();
        when(otRuleAssignmentService.deleteOTRuleAssignment(anyList()))
                .thenThrow(new RuntimeException("Delete error"));

        assertThrows(RuntimeException.class, () -> controller.deleteOTRuleAssignment(dtoList));
    }

    @Test
    void getOTRuleAssignmentListWithNullContractId() throws Exception {
        List<OTRuleAssignmentDto> mockList = createMockOTRuleAssignmentList();
        when(otRuleAssignmentService.getOTRuleAssignmentList(null))
                .thenReturn(mockList);

        List<OTRuleAssignmentDto> result = controller.getOTRuleAssignmentList(null);

        assertNotNull(result);
    }

    @Test
    void getOTRuleAssignmentListReturnsNull() throws Exception {
        Integer contractId = 1;
        when(otRuleAssignmentService.getOTRuleAssignmentList(contractId))
                .thenReturn(null);

        List<OTRuleAssignmentDto> result = controller.getOTRuleAssignmentList(contractId);

        assertNull(result);
    }

    @Test
    void getOTRuleAssignmentListMultipleCalls() throws Exception {
        Integer contractId = 1;
        List<OTRuleAssignmentDto> mockList = createMockOTRuleAssignmentList();
        when(otRuleAssignmentService.getOTRuleAssignmentList(contractId))
                .thenReturn(mockList);

        controller.getOTRuleAssignmentList(contractId);
        controller.getOTRuleAssignmentList(contractId);

        verify(otRuleAssignmentService, times(2)).getOTRuleAssignmentList(contractId);
    }

    @Test
    void saveOrUpdateOTRuleAssignmentMultipleCalls() throws Exception {
        OTRuleAssignmentDto dto = createMockOTRuleAssignmentDto();
        when(otRuleAssignmentService.saveOrUpdateOTRuleAssignment(any(OTRuleAssignmentDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateOTRuleAssignment(dto);
        controller.saveOrUpdateOTRuleAssignment(dto);

        verify(otRuleAssignmentService, times(2)).saveOrUpdateOTRuleAssignment(any(OTRuleAssignmentDto.class));
    }

    @Test
    void deleteOTRuleAssignmentMultipleCalls() throws Exception {
        List<OTRuleAssignmentDto> dtoList = createMockOTRuleAssignmentList();
        when(otRuleAssignmentService.deleteOTRuleAssignment(anyList()))
                .thenReturn("SUCCESS");

        controller.deleteOTRuleAssignment(dtoList);
        controller.deleteOTRuleAssignment(dtoList);

        verify(otRuleAssignmentService, times(2)).deleteOTRuleAssignment(anyList());
    }

    @Test
    void getOTRuleAssignmentListThrowsNullPointerException() throws Exception {
        Integer contractId = 1;
        when(otRuleAssignmentService.getOTRuleAssignmentList(contractId))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getOTRuleAssignmentList(contractId));
    }

    @Test
    void saveOrUpdateOTRuleAssignmentThrowsNullPointerException() throws Exception {
        OTRuleAssignmentDto dto = createMockOTRuleAssignmentDto();
        when(otRuleAssignmentService.saveOrUpdateOTRuleAssignment(any(OTRuleAssignmentDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateOTRuleAssignment(dto));
    }

    @Test
    void deleteOTRuleAssignmentWithEmptyList() throws Exception {
        List<OTRuleAssignmentDto> emptyList = Collections.emptyList();
        when(otRuleAssignmentService.deleteOTRuleAssignment(emptyList))
                .thenReturn("NO_RECORDS");

        String result = controller.deleteOTRuleAssignment(emptyList);

        assertNotNull(result);
    }

    @Test
    void getOTRuleAssignmentListWithSingleItem() throws Exception {
        Integer contractId = 1;
        List<OTRuleAssignmentDto> singleList = new ArrayList<>();
        OTRuleAssignmentDto dto = new OTRuleAssignmentDto();
        singleList.add(dto);

        when(otRuleAssignmentService.getOTRuleAssignmentList(contractId))
                .thenReturn(singleList);

        List<OTRuleAssignmentDto> result = controller.getOTRuleAssignmentList(contractId);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateOTRuleAssignmentReturnsNull() throws Exception {
        OTRuleAssignmentDto dto = createMockOTRuleAssignmentDto();
        when(otRuleAssignmentService.saveOrUpdateOTRuleAssignment(any(OTRuleAssignmentDto.class)))
                .thenReturn(null);

        OTRuleAssignmentDto result = controller.saveOrUpdateOTRuleAssignment(dto);

        assertNull(result);
    }

    @Test
    void getOTRuleAssignmentListWithZeroContractId() throws Exception {
        Integer contractId = 0;
        List<OTRuleAssignmentDto> mockList = createMockOTRuleAssignmentList();
        when(otRuleAssignmentService.getOTRuleAssignmentList(contractId))
                .thenReturn(mockList);

        List<OTRuleAssignmentDto> result = controller.getOTRuleAssignmentList(contractId);

        assertNotNull(result);
    }

    @Test
    void getOTRuleAssignmentListWithNegativeContractId() throws Exception {
        Integer contractId = -1;
        when(otRuleAssignmentService.getOTRuleAssignmentList(contractId))
                .thenReturn(Collections.emptyList());

        List<OTRuleAssignmentDto> result = controller.getOTRuleAssignmentList(contractId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateOTRuleAssignmentWithNullDto() throws Exception {
        when(otRuleAssignmentService.saveOrUpdateOTRuleAssignment(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateOTRuleAssignment(null));
    }

    @Test
    void getOTRuleAssignmentListThrowsIllegalArgumentException() throws Exception {
        Integer contractId = 1;
        when(otRuleAssignmentService.getOTRuleAssignmentList(contractId))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getOTRuleAssignmentList(contractId));
    }

    private List<OTRuleAssignmentDto> createMockOTRuleAssignmentList() {
        List<OTRuleAssignmentDto> list = new ArrayList<>();
        OTRuleAssignmentDto dto1 = new OTRuleAssignmentDto();
        list.add(dto1);

        OTRuleAssignmentDto dto2 = new OTRuleAssignmentDto();
        list.add(dto2);

        return list;
    }

    private OTRuleAssignmentDto createMockOTRuleAssignmentDto() {
        OTRuleAssignmentDto dto = new OTRuleAssignmentDto();
        return dto;
    }
}
