package com.capspay.controller.setup;

import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.service.setup.HolidayDateService;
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
class HolidayDateControllerTest {

    @Mock
    private HolidayDateService holidayDateService;

    @InjectMocks
    private HolidayDateController controller;

    @Test
    void getHolidayDateListSuccess() throws Exception {
        List<HolidayDateDto> mockList = createMockHolidayDateList();
        when(holidayDateService.getHolidayDateList(anyInt(), anyBoolean()))
                .thenReturn(mockList);

        List<HolidayDateDto> result = controller.getHolidayDateList(2024, false);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(holidayDateService, times(1)).getHolidayDateList(2024, false);
    }

    @Test
    void getHolidayDateListWithCopyPreviousYear() throws Exception {
        List<HolidayDateDto> mockList = createMockHolidayDateList();
        when(holidayDateService.getHolidayDateList(anyInt(), eq(true)))
                .thenReturn(mockList);

        List<HolidayDateDto> result = controller.getHolidayDateList(2024, true);

        assertNotNull(result);
        verify(holidayDateService).getHolidayDateList(2024, true);
    }

    @Test
    void getHolidayDateListReturnsEmpty() throws Exception {
        when(holidayDateService.getHolidayDateList(anyInt(), anyBoolean()))
                .thenReturn(Collections.emptyList());

        List<HolidayDateDto> result = controller.getHolidayDateList(2024, false);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getHolidayDateListThrowsException() throws Exception {
        when(holidayDateService.getHolidayDateList(anyInt(), anyBoolean()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () ->
                controller.getHolidayDateList(2024, false));
    }

    @Test
    void saveOrUpdateHolidayDateSuccess() throws Exception {
        HolidayDateDto inputDto = createMockHolidayDateDto();
        HolidayDateDto savedDto = createMockHolidayDateDto();
        savedDto.setHolidayDateId(1);

        when(holidayDateService.saveOrUpdateHolidayDate(any(HolidayDateDto.class)))
                .thenReturn(savedDto);

        HolidayDateDto result = controller.saveOrUpdateHolidayDate(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getHolidayDateId());
        verify(holidayDateService, times(1)).saveOrUpdateHolidayDate(any(HolidayDateDto.class));
    }

    @Test
    void saveOrUpdateHolidayDateWithNewRecord() throws Exception {
        HolidayDateDto inputDto = createMockHolidayDateDto();
        inputDto.setHolidayDateId(null);

        when(holidayDateService.saveOrUpdateHolidayDate(any(HolidayDateDto.class)))
                .thenReturn(inputDto);

        HolidayDateDto result = controller.saveOrUpdateHolidayDate(inputDto);

        assertNotNull(result);
        verify(holidayDateService).saveOrUpdateHolidayDate(any(HolidayDateDto.class));
    }

    @Test
    void saveOrUpdateHolidayDateThrowsException() throws Exception {
        HolidayDateDto inputDto = createMockHolidayDateDto();
        when(holidayDateService.saveOrUpdateHolidayDate(any(HolidayDateDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(Exception.class, () ->
                controller.saveOrUpdateHolidayDate(inputDto));
    }

    @Test
    void getHolidayDateListWithNullYear() throws Exception {
        List<HolidayDateDto> mockList = createMockHolidayDateList();
        when(holidayDateService.getHolidayDateList(isNull(), anyBoolean()))
                .thenReturn(mockList);

        List<HolidayDateDto> result = controller.getHolidayDateList(null, false);

        assertNotNull(result);
        verify(holidayDateService).getHolidayDateList(isNull(), eq(false));
    }

    @Test
    void getHolidayDateListMultipleYears() throws Exception {
        List<HolidayDateDto> mockList = createMockHolidayDateList();
        when(holidayDateService.getHolidayDateList(anyInt(), anyBoolean()))
                .thenReturn(mockList);

        controller.getHolidayDateList(2023, false);
        controller.getHolidayDateList(2024, false);
        controller.getHolidayDateList(2025, true);

        verify(holidayDateService, times(3)).getHolidayDateList(anyInt(), anyBoolean());
    }

    @Test
    void saveOrUpdateHolidayDateWithNullValues() throws Exception {
        HolidayDateDto inputDto = new HolidayDateDto();
        when(holidayDateService.saveOrUpdateHolidayDate(any(HolidayDateDto.class)))
                .thenReturn(inputDto);

        HolidayDateDto result = controller.saveOrUpdateHolidayDate(inputDto);

        assertNotNull(result);
    }

    @Test
    void getHolidayDateListWithDifferentFlags() throws Exception {
        List<HolidayDateDto> mockList = createMockHolidayDateList();
        when(holidayDateService.getHolidayDateList(anyInt(), anyBoolean()))
                .thenReturn(mockList);

        List<HolidayDateDto> result1 = controller.getHolidayDateList(2024, true);
        List<HolidayDateDto> result2 = controller.getHolidayDateList(2024, false);

        assertNotNull(result1);
        assertNotNull(result2);
        verify(holidayDateService).getHolidayDateList(2024, true);
        verify(holidayDateService).getHolidayDateList(2024, false);
    }

    @Test
    void saveOrUpdateHolidayDateServiceReturnsNull() throws Exception {
        HolidayDateDto inputDto = createMockHolidayDateDto();
        when(holidayDateService.saveOrUpdateHolidayDate(any(HolidayDateDto.class)))
                .thenReturn(null);

        HolidayDateDto result = controller.saveOrUpdateHolidayDate(inputDto);

        assertNull(result);
    }

    @Test
    void getHolidayDateListWithZeroYear() throws Exception {
        List<HolidayDateDto> mockList = Collections.emptyList();
        when(holidayDateService.getHolidayDateList(eq(0), anyBoolean()))
                .thenReturn(mockList);

        List<HolidayDateDto> result = controller.getHolidayDateList(0, false);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getHolidayDateListLargeResultSet() throws Exception {
        List<HolidayDateDto> largeList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            HolidayDateDto dto = new HolidayDateDto();
            dto.setHolidayDateId(i);
            largeList.add(dto);
        }
        when(holidayDateService.getHolidayDateList(anyInt(), anyBoolean()))
                .thenReturn(largeList);

        List<HolidayDateDto> result = controller.getHolidayDateList(2024, false);

        assertNotNull(result);
        assertEquals(100, result.size());
    }

    @Test
    void saveOrUpdateHolidayDateSequential() throws Exception {
        for (int i = 0; i < 5; i++) {
            HolidayDateDto inputDto = createMockHolidayDateDto();
            inputDto.setHolidayDateId(i);
            when(holidayDateService.saveOrUpdateHolidayDate(any(HolidayDateDto.class)))
                    .thenReturn(inputDto);

            HolidayDateDto result = controller.saveOrUpdateHolidayDate(inputDto);
            assertEquals(Integer.valueOf(i), result.getHolidayDateId());
        }
    }

    private List<HolidayDateDto> createMockHolidayDateList() {
        List<HolidayDateDto> list = new ArrayList<>();
        list.add(createMockHolidayDateDto());

        HolidayDateDto dto2 = createMockHolidayDateDto();
        dto2.setHolidayDateId(2);
        list.add(dto2);

        return list;
    }

    private HolidayDateDto createMockHolidayDateDto() {
        HolidayDateDto dto = new HolidayDateDto();
        dto.setHolidayDateId(1);
        return dto;
    }
}

