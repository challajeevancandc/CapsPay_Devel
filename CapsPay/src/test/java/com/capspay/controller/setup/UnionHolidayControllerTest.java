package com.capspay.controller.setup;

import com.capspay.dto.setup.UnionHolidayDto;
import com.capspay.service.setup.UnionHolidayService;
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
class UnionHolidayControllerTest {

    @Mock
    private UnionHolidayService unionHolidayService;

    @InjectMocks
    private UnionHolidayController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getUnionHolidayListSuccess() throws Exception {
        List<UnionHolidayDto> mockList = createMockUnionHolidayList();
        when(unionHolidayService.getUnionHolidayList(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<UnionHolidayDto> result = controller.getUnionHolidayList(1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(unionHolidayService, times(1)).getUnionHolidayList(anyInt(), anyInt());
    }

    @Test
    void getUnionHolidayListEmptyResult() throws Exception {
        when(unionHolidayService.getUnionHolidayList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<UnionHolidayDto> result = controller.getUnionHolidayList(1, 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getUnionHolidayListThrowsException() throws Exception {
        when(unionHolidayService.getUnionHolidayList(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getUnionHolidayList(1, 1));
    }

    @Test
    void saveOrUpdateUnionHolidaySuccess() throws Exception {
        UnionHolidayDto dto = createMockUnionHolidayDto();
        when(unionHolidayService.saveOrUpdateUnionHoliday(any(UnionHolidayDto.class)))
                .thenReturn(dto);

        UnionHolidayDto result = controller.saveOrUpdateUnionHoliday(dto);

        assertNotNull(result);
        verify(unionHolidayService, times(1)).saveOrUpdateUnionHoliday(any(UnionHolidayDto.class));
    }

    @Test
    void saveOrUpdateUnionHolidayThrowsException() throws Exception {
        UnionHolidayDto dto = createMockUnionHolidayDto();
        when(unionHolidayService.saveOrUpdateUnionHoliday(any(UnionHolidayDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateUnionHoliday(dto));
    }

    @Test
    void addHolidayGroupSuccess() throws Exception {
        doNothing().when(unionHolidayService).addHolidayGroup(anyInt(), anyInt(), anyInt());

        assertDoesNotThrow(() -> controller.addHolidayGroup(1, 1, 1));
        verify(unionHolidayService, times(1)).addHolidayGroup(anyInt(), anyInt(), anyInt());
    }

    @Test
    void addHolidayGroupThrowsException() throws Exception {
        doThrow(new RuntimeException("Service error")).when(unionHolidayService).addHolidayGroup(anyInt(), anyInt(), anyInt());

        assertThrows(RuntimeException.class, () -> controller.addHolidayGroup(1, 1, 1));
    }

    @Test
    void getUnionHolidayComboSuccess() throws Exception {
        List<UnionHolidayDto> mockList = createMockUnionHolidayList();
        when(unionHolidayService.getUnionHolidayCombo(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<UnionHolidayDto> result = controller.getUnionHolidayCombo(1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(unionHolidayService, times(1)).getUnionHolidayCombo(anyInt(), anyInt());
    }

    @Test
    void getUnionHolidayComboThrowsException() throws Exception {
        when(unionHolidayService.getUnionHolidayCombo(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getUnionHolidayCombo(1, 1));
    }

    @Test
    void getUnionHolidayListWithNullParameters() throws Exception {
        List<UnionHolidayDto> mockList = createMockUnionHolidayList();
        when(unionHolidayService.getUnionHolidayList(isNull(), isNull()))
                .thenReturn(mockList);

        List<UnionHolidayDto> result = controller.getUnionHolidayList(null, null);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateUnionHolidayWithNewRecord() throws Exception {
        UnionHolidayDto dto = createMockUnionHolidayDto();
        dto.setUnionHolidayId(null);
        when(unionHolidayService.saveOrUpdateUnionHoliday(any(UnionHolidayDto.class)))
                .thenReturn(dto);

        UnionHolidayDto result = controller.saveOrUpdateUnionHoliday(dto);

        assertNotNull(result);
        verify(unionHolidayService, times(1)).saveOrUpdateUnionHoliday(any(UnionHolidayDto.class));
    }

    @Test
    void addHolidayGroupWithNullParameters() throws Exception {
        doNothing().when(unionHolidayService).addHolidayGroup(isNull(), isNull(), isNull());

        assertDoesNotThrow(() -> controller.addHolidayGroup(null, null, null));
    }

    @Test
    void getUnionHolidayComboEmptyResult() throws Exception {
        when(unionHolidayService.getUnionHolidayCombo(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<UnionHolidayDto> result = controller.getUnionHolidayCombo(1, 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getUnionHolidayListMultipleCalls() throws Exception {
        List<UnionHolidayDto> mockList = createMockUnionHolidayList();
        when(unionHolidayService.getUnionHolidayList(anyInt(), anyInt()))
                .thenReturn(mockList);

        controller.getUnionHolidayList(1, 1);
        controller.getUnionHolidayList(2, 2);

        verify(unionHolidayService, times(2)).getUnionHolidayList(anyInt(), anyInt());
    }

    private List<UnionHolidayDto> createMockUnionHolidayList() {
        List<UnionHolidayDto> list = new ArrayList<>();

        UnionHolidayDto dto1 = new UnionHolidayDto();
        dto1.setUnionHolidayId(1);
        list.add(dto1);

        UnionHolidayDto dto2 = new UnionHolidayDto();
        dto2.setUnionHolidayId(2);
        list.add(dto2);

        return list;
    }

    private UnionHolidayDto createMockUnionHolidayDto() {
        UnionHolidayDto dto = new UnionHolidayDto();
        dto.setUnionHolidayId(1);
        dto.setContractId(1);
        dto.setUnionLocalId(1);
        return dto;
    }
}
