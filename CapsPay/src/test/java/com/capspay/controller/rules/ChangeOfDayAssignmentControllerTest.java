package com.capspay.controller.rules;

import com.capspay.dto.rules.ChangeOfDayAssignmentDto;
import com.capspay.service.rules.ChangeOfDayAssignmentService;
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
class ChangeOfDayAssignmentControllerTest {

    @Mock
    private ChangeOfDayAssignmentService changeOfDayAssignmentService;

    @InjectMocks
    private ChangeOfDayAssignmentController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getChangeOfDayAssignmentListSuccess() throws Exception {
        List<ChangeOfDayAssignmentDto> mockList = createMockChangeOfDayAssignmentList();
        when(changeOfDayAssignmentService.getChangeOfDayAssignmentList(anyInt()))
                .thenReturn(mockList);

        List<ChangeOfDayAssignmentDto> result = controller.getChangeOfDayAssignmentList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(changeOfDayAssignmentService, times(1)).getChangeOfDayAssignmentList(1);
    }

    @Test
    void getChangeOfDayAssignmentListEmptyResult() throws Exception {
        when(changeOfDayAssignmentService.getChangeOfDayAssignmentList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ChangeOfDayAssignmentDto> result = controller.getChangeOfDayAssignmentList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getChangeOfDayAssignmentListWithNullContractId() throws Exception {
        List<ChangeOfDayAssignmentDto> mockList = createMockChangeOfDayAssignmentList();
        when(changeOfDayAssignmentService.getChangeOfDayAssignmentList(isNull()))
                .thenReturn(mockList);

        List<ChangeOfDayAssignmentDto> result = controller.getChangeOfDayAssignmentList(null);

        assertNotNull(result);
    }

    @Test
    void getChangeOfDayAssignmentListThrowsException() throws Exception {
        when(changeOfDayAssignmentService.getChangeOfDayAssignmentList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getChangeOfDayAssignmentList(1));
    }

    @Test
    void getChangeOfDayAssignmentListReturnsNull() throws Exception {
        when(changeOfDayAssignmentService.getChangeOfDayAssignmentList(anyInt()))
                .thenReturn(null);

        List<ChangeOfDayAssignmentDto> result = controller.getChangeOfDayAssignmentList(1);

        assertNull(result);
    }

    @Test
    void saveOrUpdateChangeOfDayAssignmentWithExistingRecord() throws Exception {
        ChangeOfDayAssignmentDto inputDto = createMockChangeOfDayAssignmentDto();
        ChangeOfDayAssignmentDto savedDto = createMockChangeOfDayAssignmentDto();
        savedDto.setChangeOfDayRuleAssignmentId(100);

        when(changeOfDayAssignmentService.saveOrUpdateChangeOfDayAssignment(any(ChangeOfDayAssignmentDto.class)))
                .thenReturn(savedDto);

        ChangeOfDayAssignmentDto result = controller.saveOrUpdateChangeOfDayAssignment(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(100), result.getChangeOfDayRuleAssignmentId());
        verify(changeOfDayAssignmentService, times(1)).saveOrUpdateChangeOfDayAssignment(any(ChangeOfDayAssignmentDto.class));
    }

    @Test
    void saveOrUpdateChangeOfDayAssignmentThrowsException() throws Exception {
        ChangeOfDayAssignmentDto inputDto = createMockChangeOfDayAssignmentDto();
        when(changeOfDayAssignmentService.saveOrUpdateChangeOfDayAssignment(any(ChangeOfDayAssignmentDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateChangeOfDayAssignment(inputDto));
    }

    @Test
    void saveOrUpdateChangeOfDayAssignmentReturnsNull() throws Exception {
        ChangeOfDayAssignmentDto inputDto = createMockChangeOfDayAssignmentDto();
        when(changeOfDayAssignmentService.saveOrUpdateChangeOfDayAssignment(any(ChangeOfDayAssignmentDto.class)))
                .thenReturn(null);

        ChangeOfDayAssignmentDto result = controller.saveOrUpdateChangeOfDayAssignment(inputDto);

        assertNull(result);
    }

    @Test
    void getChangeOfDayAssignmentListWithZeroContractId() throws Exception {
        List<ChangeOfDayAssignmentDto> mockList = createMockChangeOfDayAssignmentList();
        when(changeOfDayAssignmentService.getChangeOfDayAssignmentList(eq(0)))
                .thenReturn(mockList);

        List<ChangeOfDayAssignmentDto> result = controller.getChangeOfDayAssignmentList(0);

        assertNotNull(result);
    }

    @Test
    void getChangeOfDayAssignmentListThrowsNullPointerException() throws Exception {
        when(changeOfDayAssignmentService.getChangeOfDayAssignmentList(anyInt()))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getChangeOfDayAssignmentList(1));
    }

    @Test
    void saveOrUpdateChangeOfDayAssignmentThrowsNullPointerException() throws Exception {
        ChangeOfDayAssignmentDto inputDto = createMockChangeOfDayAssignmentDto();
        when(changeOfDayAssignmentService.saveOrUpdateChangeOfDayAssignment(any(ChangeOfDayAssignmentDto.class)))
                .thenThrow(new NullPointerException("Null encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateChangeOfDayAssignment(inputDto));
    }

    @Test
    void getChangeOfDayAssignmentListWithLargeContractId() throws Exception {
        List<ChangeOfDayAssignmentDto> mockList = createMockChangeOfDayAssignmentList();
        when(changeOfDayAssignmentService.getChangeOfDayAssignmentList(eq(999999)))
                .thenReturn(mockList);

        List<ChangeOfDayAssignmentDto> result = controller.getChangeOfDayAssignmentList(999999);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateChangeOfDayAssignmentWithNewRecord() throws Exception {
        ChangeOfDayAssignmentDto inputDto = createMockChangeOfDayAssignmentDto();
        inputDto.setChangeOfDayRuleAssignmentId(null);

        ChangeOfDayAssignmentDto savedDto = createMockChangeOfDayAssignmentDto();
        savedDto.setChangeOfDayRuleAssignmentId(1);

        when(changeOfDayAssignmentService.saveOrUpdateChangeOfDayAssignment(any(ChangeOfDayAssignmentDto.class)))
                .thenReturn(savedDto);

        ChangeOfDayAssignmentDto result = controller.saveOrUpdateChangeOfDayAssignment(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getChangeOfDayRuleAssignmentId());
    }

    @Test
    void getChangeOfDayAssignmentListMultipleCalls() throws Exception {
        List<ChangeOfDayAssignmentDto> mockList = createMockChangeOfDayAssignmentList();
        when(changeOfDayAssignmentService.getChangeOfDayAssignmentList(anyInt()))
                .thenReturn(mockList);

        controller.getChangeOfDayAssignmentList(1);
        controller.getChangeOfDayAssignmentList(1);

        verify(changeOfDayAssignmentService, times(2)).getChangeOfDayAssignmentList(1);
    }

    @Test
    void saveOrUpdateChangeOfDayAssignmentThrowsIllegalArgumentException() throws Exception {
        ChangeOfDayAssignmentDto inputDto = createMockChangeOfDayAssignmentDto();
        when(changeOfDayAssignmentService.saveOrUpdateChangeOfDayAssignment(any(ChangeOfDayAssignmentDto.class)))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.saveOrUpdateChangeOfDayAssignment(inputDto));
    }

    @Test
    void getChangeOfDayAssignmentListWithLargeResultSet() throws Exception {
        List<ChangeOfDayAssignmentDto> largeList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            ChangeOfDayAssignmentDto dto = new ChangeOfDayAssignmentDto();
            dto.setChangeOfDayRuleAssignmentId(i);
            dto.setContractId(1);
            largeList.add(dto);
        }

        when(changeOfDayAssignmentService.getChangeOfDayAssignmentList(anyInt()))
                .thenReturn(largeList);

        List<ChangeOfDayAssignmentDto> result = controller.getChangeOfDayAssignmentList(1);

        assertNotNull(result);
        assertEquals(100, result.size());
    }

    @Test
    void saveOrUpdateChangeOfDayAssignmentMultipleCalls() throws Exception {
        ChangeOfDayAssignmentDto inputDto = createMockChangeOfDayAssignmentDto();
        when(changeOfDayAssignmentService.saveOrUpdateChangeOfDayAssignment(any(ChangeOfDayAssignmentDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdateChangeOfDayAssignment(inputDto);
        controller.saveOrUpdateChangeOfDayAssignment(inputDto);

        verify(changeOfDayAssignmentService, times(2)).saveOrUpdateChangeOfDayAssignment(any(ChangeOfDayAssignmentDto.class));
    }

    @Test
    void getChangeOfDayAssignmentListThrowsGenericException() throws Exception {
        when(changeOfDayAssignmentService.getChangeOfDayAssignmentList(anyInt()))
                .thenThrow(new Exception("Generic error"));

        assertThrows(Exception.class, () -> controller.getChangeOfDayAssignmentList(1));
    }

    @Test
    void saveOrUpdateChangeOfDayAssignmentThrowsGenericException() throws Exception {
        ChangeOfDayAssignmentDto inputDto = createMockChangeOfDayAssignmentDto();
        when(changeOfDayAssignmentService.saveOrUpdateChangeOfDayAssignment(any(ChangeOfDayAssignmentDto.class)))
                .thenThrow(new Exception("Save error"));

        assertThrows(Exception.class, () -> controller.saveOrUpdateChangeOfDayAssignment(inputDto));
    }

    @Test
    void getChangeOfDayAssignmentListWithNegativeContractId() throws Exception {
        List<ChangeOfDayAssignmentDto> mockList = createMockChangeOfDayAssignmentList();
        when(changeOfDayAssignmentService.getChangeOfDayAssignmentList(eq(-1)))
                .thenReturn(mockList);

        List<ChangeOfDayAssignmentDto> result = controller.getChangeOfDayAssignmentList(-1);

        assertNotNull(result);
    }

    private List<ChangeOfDayAssignmentDto> createMockChangeOfDayAssignmentList() {
        List<ChangeOfDayAssignmentDto> list = new ArrayList<>();
        list.add(createMockChangeOfDayAssignmentDto());
        list.add(createMockChangeOfDayAssignmentDto());
        return list;
    }

    private ChangeOfDayAssignmentDto createMockChangeOfDayAssignmentDto() {
        ChangeOfDayAssignmentDto dto = new ChangeOfDayAssignmentDto();
        dto.setChangeOfDayRuleAssignmentId(1);
        dto.setContractId(1);
        return dto;
    }
}
