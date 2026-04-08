package com.capspay.controller.timecard;

import com.capspay.dto.timecard.FringeDto;
import com.capspay.service.timecard.FringeService;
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
class FringeControllerTest {

    @Mock
    private FringeService fringeService;

    @InjectMocks
    private FringeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getTimecardFringeListSuccess() throws Exception {
        List<FringeDto> mockList = createMockFringeList();
        when(fringeService.getTimecardFringeList(anyLong(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<FringeDto> result = controller.getTimecardFringeList(1L, 0, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(fringeService, times(1)).getTimecardFringeList(anyLong(), anyInt(), anyInt());
    }

    @Test
    void getTimecardFringeListEmptyResult() throws Exception {
        when(fringeService.getTimecardFringeList(anyLong(), anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<FringeDto> result = controller.getTimecardFringeList(1L, 0, 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getTimecardFringeListThrowsException() throws Exception {
        when(fringeService.getTimecardFringeList(anyLong(), anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getTimecardFringeList(1L, 0, 1));
    }

    @Test
    void saveOrUpdateFringesSuccess() throws Exception {
        List<FringeDto> mockList = createMockFringeList();
        when(fringeService.saveOrUpdateFringes(anyList()))
                .thenReturn(mockList);

        List<FringeDto> result = controller.saveOrUpdateFringes(mockList);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(fringeService, times(1)).saveOrUpdateFringes(anyList());
    }

    @Test
    void saveOrUpdateFringesEmptyList() throws Exception {
        when(fringeService.saveOrUpdateFringes(anyList()))
                .thenReturn(Collections.emptyList());

        List<FringeDto> result = controller.saveOrUpdateFringes(Collections.emptyList());

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateFringesThrowsException() throws Exception {
        List<FringeDto> mockList = createMockFringeList();
        when(fringeService.saveOrUpdateFringes(anyList()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateFringes(mockList));
    }

    @Test
    void checkTimecardIsErroredSuccess() {
        when(fringeService.checkTimecardIsErrored(anyLong()))
                .thenReturn(0);

        Integer result = controller.checkTimecardIsErrored(1L);

        assertNotNull(result);
        assertEquals(0, result);
        verify(fringeService, times(1)).checkTimecardIsErrored(anyLong());
    }

    @Test
    void checkTimecardIsErroredReturnsOne() {
        when(fringeService.checkTimecardIsErrored(anyLong()))
                .thenReturn(1);

        Integer result = controller.checkTimecardIsErrored(1L);

        assertNotNull(result);
        assertEquals(1, result);
    }

    @Test
    void checkTimecardIsErroredReturnsNull() {
        when(fringeService.checkTimecardIsErrored(anyLong()))
                .thenReturn(null);

        Integer result = controller.checkTimecardIsErrored(1L);

        assertNull(result);
    }

    @Test
    void setFringeServiceTest() {
        FringeService newService = mock(FringeService.class);
        controller.setFringeService(newService);
        assertDoesNotThrow(() -> controller.setFringeService(newService));
    }

    @Test
    void getTimecardFringeListReturnsNull() throws Exception {
        when(fringeService.getTimecardFringeList(anyLong(), anyInt(), anyInt()))
                .thenReturn(null);

        List<FringeDto> result = controller.getTimecardFringeList(1L, 0, 1);

        assertNull(result);
    }

    @Test
    void saveOrUpdateFringesWithNullList() throws Exception {
        when(fringeService.saveOrUpdateFringes(null))
                .thenThrow(new IllegalArgumentException("List cannot be null"));

        assertThrows(Exception.class, () -> controller.saveOrUpdateFringes(null));
    }

    @Test
    void getTimecardFringeListThrowsNullPointerException() throws Exception {
        when(fringeService.getTimecardFringeList(anyLong(), anyInt(), anyInt()))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getTimecardFringeList(1L, 0, 1));
    }

    private List<FringeDto> createMockFringeList() {
        List<FringeDto> list = new ArrayList<>();
        FringeDto dto1 = new FringeDto();
        list.add(dto1);

        FringeDto dto2 = new FringeDto();
        list.add(dto2);

        return list;
    }
}
