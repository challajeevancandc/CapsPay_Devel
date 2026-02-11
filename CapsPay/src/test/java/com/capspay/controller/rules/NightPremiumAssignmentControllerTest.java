package com.capspay.controller.rules;

import com.capspay.dto.rules.NightPremiumAssignmentDto;
import com.capspay.service.rules.NightPremiumAssignmentService;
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
class NightPremiumAssignmentControllerTest {

    @Mock
    private NightPremiumAssignmentService nightPremiumAssignmentService;

    @InjectMocks
    private NightPremiumAssignmentController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getNightPremiumAssignmentListSuccess() throws Exception {
        List<NightPremiumAssignmentDto> mockList = createMockNightPremiumAssignmentList();
        when(nightPremiumAssignmentService.getNightPremiumAssignmentList(anyInt()))
                .thenReturn(mockList);

        List<NightPremiumAssignmentDto> result = controller.getNightPremiumAssignmentList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(nightPremiumAssignmentService, times(1)).getNightPremiumAssignmentList(1);
    }

    @Test
    void getNightPremiumAssignmentListEmptyResult() throws Exception {
        when(nightPremiumAssignmentService.getNightPremiumAssignmentList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<NightPremiumAssignmentDto> result = controller.getNightPremiumAssignmentList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getNightPremiumAssignmentListWithNullContractId() throws Exception {
        List<NightPremiumAssignmentDto> mockList = createMockNightPremiumAssignmentList();
        when(nightPremiumAssignmentService.getNightPremiumAssignmentList(isNull()))
                .thenReturn(mockList);

        List<NightPremiumAssignmentDto> result = controller.getNightPremiumAssignmentList(null);

        assertNotNull(result);
    }

    @Test
    void getNightPremiumAssignmentListThrowsException() throws Exception {
        when(nightPremiumAssignmentService.getNightPremiumAssignmentList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getNightPremiumAssignmentList(1));
    }

    @Test
    void getNightPremiumAssignmentListReturnsNull() throws Exception {
        when(nightPremiumAssignmentService.getNightPremiumAssignmentList(anyInt()))
                .thenReturn(null);

        List<NightPremiumAssignmentDto> result = controller.getNightPremiumAssignmentList(1);

        assertNull(result);
    }

    @Test
    void saveOrUpdateNightPremiumAssignmentWithExistingRecord() throws Exception {
        NightPremiumAssignmentDto inputDto = createMockNightPremiumAssignmentDto();
        NightPremiumAssignmentDto savedDto = createMockNightPremiumAssignmentDto();
        savedDto.setNightPremiumAssignmentId(100);

        when(nightPremiumAssignmentService.saveOrUpdateNightPremiumAssignment(any(NightPremiumAssignmentDto.class)))
                .thenReturn(savedDto);

        NightPremiumAssignmentDto result = controller.saveOrUpdateNightPremiumAssignment(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(100), result.getNightPremiumAssignmentId());
        verify(nightPremiumAssignmentService, times(1)).saveOrUpdateNightPremiumAssignment(any(NightPremiumAssignmentDto.class));
    }

    @Test
    void saveOrUpdateNightPremiumAssignmentThrowsException() throws Exception {
        NightPremiumAssignmentDto inputDto = createMockNightPremiumAssignmentDto();
        when(nightPremiumAssignmentService.saveOrUpdateNightPremiumAssignment(any(NightPremiumAssignmentDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateNightPremiumAssignment(inputDto));
    }

    @Test
    void saveOrUpdateNightPremiumAssignmentReturnsNull() throws Exception {
        NightPremiumAssignmentDto inputDto = createMockNightPremiumAssignmentDto();
        when(nightPremiumAssignmentService.saveOrUpdateNightPremiumAssignment(any(NightPremiumAssignmentDto.class)))
                .thenReturn(null);

        NightPremiumAssignmentDto result = controller.saveOrUpdateNightPremiumAssignment(inputDto);

        assertNull(result);
    }

    @Test
    void getNightPremiumAssignmentListWithZeroContractId() throws Exception {
        List<NightPremiumAssignmentDto> mockList = createMockNightPremiumAssignmentList();
        when(nightPremiumAssignmentService.getNightPremiumAssignmentList(eq(0)))
                .thenReturn(mockList);

        List<NightPremiumAssignmentDto> result = controller.getNightPremiumAssignmentList(0);

        assertNotNull(result);
    }

    @Test
    void getNightPremiumAssignmentListThrowsNullPointerException() throws Exception {
        when(nightPremiumAssignmentService.getNightPremiumAssignmentList(anyInt()))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getNightPremiumAssignmentList(1));
    }

    @Test
    void saveOrUpdateNightPremiumAssignmentThrowsNullPointerException() throws Exception {
        NightPremiumAssignmentDto inputDto = createMockNightPremiumAssignmentDto();
        when(nightPremiumAssignmentService.saveOrUpdateNightPremiumAssignment(any(NightPremiumAssignmentDto.class)))
                .thenThrow(new NullPointerException("Null encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateNightPremiumAssignment(inputDto));
    }

    @Test
    void getNightPremiumAssignmentListWithLargeContractId() throws Exception {
        List<NightPremiumAssignmentDto> mockList = createMockNightPremiumAssignmentList();
        when(nightPremiumAssignmentService.getNightPremiumAssignmentList(eq(999999)))
                .thenReturn(mockList);

        List<NightPremiumAssignmentDto> result = controller.getNightPremiumAssignmentList(999999);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateNightPremiumAssignmentWithNewRecord() throws Exception {
        NightPremiumAssignmentDto inputDto = createMockNightPremiumAssignmentDto();
        inputDto.setNightPremiumAssignmentId(null);

        NightPremiumAssignmentDto savedDto = createMockNightPremiumAssignmentDto();
        savedDto.setNightPremiumAssignmentId(1);

        when(nightPremiumAssignmentService.saveOrUpdateNightPremiumAssignment(any(NightPremiumAssignmentDto.class)))
                .thenReturn(savedDto);

        NightPremiumAssignmentDto result = controller.saveOrUpdateNightPremiumAssignment(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getNightPremiumAssignmentId());
    }

    @Test
    void getNightPremiumAssignmentListMultipleCalls() throws Exception {
        List<NightPremiumAssignmentDto> mockList = createMockNightPremiumAssignmentList();
        when(nightPremiumAssignmentService.getNightPremiumAssignmentList(anyInt()))
                .thenReturn(mockList);

        controller.getNightPremiumAssignmentList(1);
        controller.getNightPremiumAssignmentList(1);

        verify(nightPremiumAssignmentService, times(2)).getNightPremiumAssignmentList(1);
    }

    @Test
    void saveOrUpdateNightPremiumAssignmentThrowsIllegalArgumentException() throws Exception {
        NightPremiumAssignmentDto inputDto = createMockNightPremiumAssignmentDto();
        when(nightPremiumAssignmentService.saveOrUpdateNightPremiumAssignment(any(NightPremiumAssignmentDto.class)))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.saveOrUpdateNightPremiumAssignment(inputDto));
    }

    @Test
    void getNightPremiumAssignmentListWithLargeResultSet() throws Exception {
        List<NightPremiumAssignmentDto> largeList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            NightPremiumAssignmentDto dto = new NightPremiumAssignmentDto();
            dto.setNightPremiumAssignmentId(i);
            dto.setContractId(1);
            largeList.add(dto);
        }

        when(nightPremiumAssignmentService.getNightPremiumAssignmentList(anyInt()))
                .thenReturn(largeList);

        List<NightPremiumAssignmentDto> result = controller.getNightPremiumAssignmentList(1);

        assertNotNull(result);
        assertEquals(100, result.size());
    }

    @Test
    void saveOrUpdateNightPremiumAssignmentMultipleCalls() throws Exception {
        NightPremiumAssignmentDto inputDto = createMockNightPremiumAssignmentDto();
        when(nightPremiumAssignmentService.saveOrUpdateNightPremiumAssignment(any(NightPremiumAssignmentDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdateNightPremiumAssignment(inputDto);
        controller.saveOrUpdateNightPremiumAssignment(inputDto);

        verify(nightPremiumAssignmentService, times(2)).saveOrUpdateNightPremiumAssignment(any(NightPremiumAssignmentDto.class));
    }

    @Test
    void getNightPremiumAssignmentListThrowsGenericException() throws Exception {
        when(nightPremiumAssignmentService.getNightPremiumAssignmentList(anyInt()))
                .thenThrow(new Exception("Generic error"));

        assertThrows(Exception.class, () -> controller.getNightPremiumAssignmentList(1));
    }

    @Test
    void saveOrUpdateNightPremiumAssignmentThrowsGenericException() throws Exception {
        NightPremiumAssignmentDto inputDto = createMockNightPremiumAssignmentDto();
        when(nightPremiumAssignmentService.saveOrUpdateNightPremiumAssignment(any(NightPremiumAssignmentDto.class)))
                .thenThrow(new Exception("Save error"));

        assertThrows(Exception.class, () -> controller.saveOrUpdateNightPremiumAssignment(inputDto));
    }

    @Test
    void getNightPremiumAssignmentListWithNegativeContractId() throws Exception {
        List<NightPremiumAssignmentDto> mockList = createMockNightPremiumAssignmentList();
        when(nightPremiumAssignmentService.getNightPremiumAssignmentList(eq(-1)))
                .thenReturn(mockList);

        List<NightPremiumAssignmentDto> result = controller.getNightPremiumAssignmentList(-1);

        assertNotNull(result);
    }

    private List<NightPremiumAssignmentDto> createMockNightPremiumAssignmentList() {
        List<NightPremiumAssignmentDto> list = new ArrayList<>();
        list.add(createMockNightPremiumAssignmentDto());
        list.add(createMockNightPremiumAssignmentDto());
        return list;
    }

    private NightPremiumAssignmentDto createMockNightPremiumAssignmentDto() {
        NightPremiumAssignmentDto dto = new NightPremiumAssignmentDto();
        dto.setNightPremiumAssignmentId(1);
        dto.setContractId(1);
        return dto;
    }
}
