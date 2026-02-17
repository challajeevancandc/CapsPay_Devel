package com.capspay.controller.rules;

import com.capspay.dto.rules.NightPremiumDetailDto;
import com.capspay.service.rules.NightPremiumDetailService;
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
class NightPremiumDetailControllerTest {

    @Mock
    private NightPremiumDetailService nightPremiumDetailService;

    @InjectMocks
    private NightPremiumDetailController controller;

    @BeforeEach
    void setUp() {
        controller = new NightPremiumDetailController();
        controller.setNightPremiumDetailService(nightPremiumDetailService);
    }

    @Test
    void getNightPremiumDetailListSuccess() throws Exception {
        List<NightPremiumDetailDto> mockList = createMockNightPremiumDetailList();
        when(nightPremiumDetailService.getNightPremiumDetailList(anyInt()))
                .thenReturn(mockList);

        List<NightPremiumDetailDto> result = controller.getNightPremiumDetailList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(nightPremiumDetailService, times(1)).getNightPremiumDetailList(1);
    }

    @Test
    void getNightPremiumDetailListWithNullId() throws Exception {
        List<NightPremiumDetailDto> mockList = createMockNightPremiumDetailList();
        when(nightPremiumDetailService.getNightPremiumDetailList(isNull()))
                .thenReturn(mockList);

        List<NightPremiumDetailDto> result = controller.getNightPremiumDetailList(null);

        assertNotNull(result);
        verify(nightPremiumDetailService).getNightPremiumDetailList(isNull());
    }

    @Test
    void getNightPremiumDetailListReturnsEmpty() throws Exception {
        when(nightPremiumDetailService.getNightPremiumDetailList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<NightPremiumDetailDto> result = controller.getNightPremiumDetailList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getNightPremiumDetailListThrowsException() throws Exception {
        when(nightPremiumDetailService.getNightPremiumDetailList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getNightPremiumDetailList(1));
    }

    @Test
    void saveOrUpdateNightPremiumDetailSuccess() throws Exception {
        NightPremiumDetailDto inputDto = createMockNightPremiumDetailDto();
        NightPremiumDetailDto savedDto = createMockNightPremiumDetailDto();
        savedDto.setNightPremiumDetailId(1);

        when(nightPremiumDetailService.saveOrUpdateNightPremiumDetail(any(NightPremiumDetailDto.class)))
                .thenReturn(savedDto);

        NightPremiumDetailDto result = controller.saveOrUpdateNightPremiumDetail(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getNightPremiumDetailId());
        verify(nightPremiumDetailService, times(1)).saveOrUpdateNightPremiumDetail(any(NightPremiumDetailDto.class));
    }

    @Test
    void saveOrUpdateNightPremiumDetailWithNewRecord() throws Exception {
        NightPremiumDetailDto inputDto = createMockNightPremiumDetailDto();
        inputDto.setNightPremiumDetailId(null);

        when(nightPremiumDetailService.saveOrUpdateNightPremiumDetail(any(NightPremiumDetailDto.class)))
                .thenReturn(inputDto);

        NightPremiumDetailDto result = controller.saveOrUpdateNightPremiumDetail(inputDto);

        assertNotNull(result);
        verify(nightPremiumDetailService).saveOrUpdateNightPremiumDetail(any(NightPremiumDetailDto.class));
    }

    @Test
    void saveOrUpdateNightPremiumDetailThrowsException() throws Exception {
        NightPremiumDetailDto inputDto = createMockNightPremiumDetailDto();
        when(nightPremiumDetailService.saveOrUpdateNightPremiumDetail(any(NightPremiumDetailDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateNightPremiumDetail(inputDto));
    }

    @Test
    void getNightPremiumDetailListWithZeroId() throws Exception {
        List<NightPremiumDetailDto> mockList = Collections.emptyList();
        when(nightPremiumDetailService.getNightPremiumDetailList(eq(0)))
                .thenReturn(mockList);

        List<NightPremiumDetailDto> result = controller.getNightPremiumDetailList(0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getNightPremiumDetailListWithNegativeId() throws Exception {
        List<NightPremiumDetailDto> mockList = createMockNightPremiumDetailList();
        when(nightPremiumDetailService.getNightPremiumDetailList(eq(-1)))
                .thenReturn(mockList);

        List<NightPremiumDetailDto> result = controller.getNightPremiumDetailList(-1);

        assertNotNull(result);
        verify(nightPremiumDetailService).getNightPremiumDetailList(-1);
    }

    @Test
    void saveOrUpdateNightPremiumDetailWithNullValues() throws Exception {
        NightPremiumDetailDto inputDto = new NightPremiumDetailDto();
        when(nightPremiumDetailService.saveOrUpdateNightPremiumDetail(any(NightPremiumDetailDto.class)))
                .thenReturn(inputDto);

        NightPremiumDetailDto result = controller.saveOrUpdateNightPremiumDetail(inputDto);

        assertNotNull(result);
    }

    @Test
    void getNightPremiumDetailListMultipleCalls() throws Exception {
        List<NightPremiumDetailDto> mockList = createMockNightPremiumDetailList();
        when(nightPremiumDetailService.getNightPremiumDetailList(anyInt()))
                .thenReturn(mockList);

        controller.getNightPremiumDetailList(1);
        controller.getNightPremiumDetailList(2);
        controller.getNightPremiumDetailList(3);

        verify(nightPremiumDetailService, times(3)).getNightPremiumDetailList(anyInt());
    }

    @Test
    void getNightPremiumDetailListWithLargeId() throws Exception {
        List<NightPremiumDetailDto> mockList = createMockNightPremiumDetailList();
        when(nightPremiumDetailService.getNightPremiumDetailList(eq(Integer.MAX_VALUE)))
                .thenReturn(mockList);

        List<NightPremiumDetailDto> result = controller.getNightPremiumDetailList(Integer.MAX_VALUE);

        assertNotNull(result);
        verify(nightPremiumDetailService).getNightPremiumDetailList(Integer.MAX_VALUE);
    }

    @Test
    void saveOrUpdateNightPremiumDetailServiceReturnsNull() throws Exception {
        NightPremiumDetailDto inputDto = createMockNightPremiumDetailDto();
        when(nightPremiumDetailService.saveOrUpdateNightPremiumDetail(any(NightPremiumDetailDto.class)))
                .thenReturn(null);

        NightPremiumDetailDto result = controller.saveOrUpdateNightPremiumDetail(inputDto);

        assertNull(result);
    }

    @Test
    void getNightPremiumDetailListServiceReturnsNull() throws Exception {
        when(nightPremiumDetailService.getNightPremiumDetailList(anyInt()))
                .thenReturn(null);

        List<NightPremiumDetailDto> result = controller.getNightPremiumDetailList(1);

        assertNull(result);
    }

    @Test
    void getNightPremiumDetailListWithLargeResultSet() throws Exception {
        List<NightPremiumDetailDto> largeList = new ArrayList<>();
        for (int i = 0; i < 1000; i++) {
            NightPremiumDetailDto dto = new NightPremiumDetailDto();
            dto.setNightPremiumDetailId(i);
            largeList.add(dto);
        }
        when(nightPremiumDetailService.getNightPremiumDetailList(anyInt()))
                .thenReturn(largeList);

        List<NightPremiumDetailDto> result = controller.getNightPremiumDetailList(1);

        assertNotNull(result);
        assertEquals(1000, result.size());
    }

    @Test
    void setNightPremiumDetailServiceTest() {
        NightPremiumDetailService newService = mock(NightPremiumDetailService.class);
        controller.setNightPremiumDetailService(newService);
        assertDoesNotThrow(() -> controller.setNightPremiumDetailService(newService));
    }

    @Test
    void getNightPremiumDetailListWithMaxInteger() throws Exception {
        List<NightPremiumDetailDto> mockList = createMockNightPremiumDetailList();
        when(nightPremiumDetailService.getNightPremiumDetailList(eq(Integer.MAX_VALUE)))
                .thenReturn(mockList);

        List<NightPremiumDetailDto> result = controller.getNightPremiumDetailList(Integer.MAX_VALUE);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(nightPremiumDetailService).getNightPremiumDetailList(Integer.MAX_VALUE);
    }

    @Test
    void saveOrUpdateNightPremiumDetailWithMaximumId() throws Exception {
        NightPremiumDetailDto inputDto = createMockNightPremiumDetailDto();
        inputDto.setNightPremiumDetailId(Integer.MAX_VALUE);

        when(nightPremiumDetailService.saveOrUpdateNightPremiumDetail(any(NightPremiumDetailDto.class)))
                .thenReturn(inputDto);

        NightPremiumDetailDto result = controller.saveOrUpdateNightPremiumDetail(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(Integer.MAX_VALUE), result.getNightPremiumDetailId());
    }

    @Test
    void getNightPremiumDetailListConcurrentCalls() throws Exception {
        List<NightPremiumDetailDto> mockList = createMockNightPremiumDetailList();
        when(nightPremiumDetailService.getNightPremiumDetailList(anyInt()))
                .thenReturn(mockList);

        for (int i = 0; i < 5; i++) {
            List<NightPremiumDetailDto> result = controller.getNightPremiumDetailList(i);
            assertNotNull(result);
        }

        verify(nightPremiumDetailService, times(5)).getNightPremiumDetailList(anyInt());
    }

    @Test
    void saveOrUpdateNightPremiumDetailDifferentScenarios() throws Exception {
        NightPremiumDetailDto dto1 = createMockNightPremiumDetailDto();
        NightPremiumDetailDto dto2 = createMockNightPremiumDetailDto();
        dto2.setNightPremiumDetailId(null);
        NightPremiumDetailDto dto3 = new NightPremiumDetailDto();

        when(nightPremiumDetailService.saveOrUpdateNightPremiumDetail(any(NightPremiumDetailDto.class)))
                .thenReturn(dto1, dto2, dto3);

        NightPremiumDetailDto result1 = controller.saveOrUpdateNightPremiumDetail(dto1);
        NightPremiumDetailDto result2 = controller.saveOrUpdateNightPremiumDetail(dto2);
        NightPremiumDetailDto result3 = controller.saveOrUpdateNightPremiumDetail(dto3);

        assertNotNull(result1);
        assertNotNull(result2);
        assertNotNull(result3);
        verify(nightPremiumDetailService, times(3)).saveOrUpdateNightPremiumDetail(any(NightPremiumDetailDto.class));
    }

    @Test
    void getNightPremiumDetailListEmptyListVariations() throws Exception {
        when(nightPremiumDetailService.getNightPremiumDetailList(eq(0)))
                .thenReturn(Collections.emptyList());
        when(nightPremiumDetailService.getNightPremiumDetailList(eq(-1)))
                .thenReturn(new ArrayList<>());
        when(nightPremiumDetailService.getNightPremiumDetailList(eq(999)))
                .thenReturn(Collections.emptyList());

        List<NightPremiumDetailDto> result1 = controller.getNightPremiumDetailList(0);
        List<NightPremiumDetailDto> result2 = controller.getNightPremiumDetailList(-1);
        List<NightPremiumDetailDto> result3 = controller.getNightPremiumDetailList(999);

        assertTrue(result1.isEmpty());
        assertTrue(result2.isEmpty());
        assertTrue(result3.isEmpty());
    }

    private List<NightPremiumDetailDto> createMockNightPremiumDetailList() {
        List<NightPremiumDetailDto> list = new ArrayList<>();
        list.add(createMockNightPremiumDetailDto());

        NightPremiumDetailDto dto2 = createMockNightPremiumDetailDto();
        dto2.setNightPremiumDetailId(2);
        list.add(dto2);

        return list;
    }

    private NightPremiumDetailDto createMockNightPremiumDetailDto() {
        NightPremiumDetailDto dto = new NightPremiumDetailDto();
        dto.setNightPremiumDetailId(1);
        dto.setNightPremiumId(100);
        return dto;
    }
}

