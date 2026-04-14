package com.capspay.controller.system;

import com.capspay.dto.system.TimeCardTypeDto;
import com.capspay.service.system.TimeCardTypeService;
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
class TimeCardTypeControllerTest {

    @Mock
    private TimeCardTypeService timeCardTypeService;

    @InjectMocks
    private TimeCardTypeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getTimeCardTypeListSuccess() throws Exception {
        List<TimeCardTypeDto> mockList = createMockTimeCardTypeList();
        when(timeCardTypeService.getTimeCardTypeList())
                .thenReturn(mockList);

        List<TimeCardTypeDto> result = controller.getTimeCardTypeList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(timeCardTypeService, times(1)).getTimeCardTypeList();
    }

    @Test
    void getTimeCardTypeListEmptyResult() throws Exception {
        when(timeCardTypeService.getTimeCardTypeList())
                .thenReturn(Collections.emptyList());

        List<TimeCardTypeDto> result = controller.getTimeCardTypeList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getTimeCardTypeListThrowsException() throws Exception {
        when(timeCardTypeService.getTimeCardTypeList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getTimeCardTypeList());
    }

    @Test
    void setTimeCardTypeServiceTest() {
        TimeCardTypeService newService = mock(TimeCardTypeService.class);
        controller.setTimeCardTypeService(newService);
        assertDoesNotThrow(() -> controller.setTimeCardTypeService(newService));
    }

    @Test
    void getTimeCardTypeListReturnsNull() throws Exception {
        when(timeCardTypeService.getTimeCardTypeList())
                .thenReturn(null);

        List<TimeCardTypeDto> result = controller.getTimeCardTypeList();

        assertNull(result);
    }

    @Test
    void getTimeCardTypeListThrowsNullPointerException() throws Exception {
        when(timeCardTypeService.getTimeCardTypeList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getTimeCardTypeList());
    }

    @Test
    void getTimeCardTypeListThrowsIllegalArgumentException() throws Exception {
        when(timeCardTypeService.getTimeCardTypeList())
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getTimeCardTypeList());
    }

    @Test
    void getTimeCardTypeListThrowsGenericException() throws Exception {
        when(timeCardTypeService.getTimeCardTypeList())
                .thenThrow(new Exception("Generic error"));

        assertThrows(Exception.class, () -> controller.getTimeCardTypeList());
    }

    @Test
    void getTimeCardTypeListThrowsDatabaseException() throws Exception {
        when(timeCardTypeService.getTimeCardTypeList())
                .thenThrow(new RuntimeException("Database connection failed"));

        assertThrows(RuntimeException.class, () -> controller.getTimeCardTypeList());
    }

    @Test
    void getTimeCardTypeListMultipleCalls() throws Exception {
        List<TimeCardTypeDto> mockList = createMockTimeCardTypeList();
        when(timeCardTypeService.getTimeCardTypeList())
                .thenReturn(mockList);

        controller.getTimeCardTypeList();
        controller.getTimeCardTypeList();

        verify(timeCardTypeService, times(2)).getTimeCardTypeList();
    }

    @Test
    void getTimeCardTypeListServiceFailureOnSecondCall() throws Exception {
        List<TimeCardTypeDto> mockList = createMockTimeCardTypeList();
        when(timeCardTypeService.getTimeCardTypeList())
                .thenReturn(mockList)
                .thenThrow(new RuntimeException("Service failure"));

        List<TimeCardTypeDto> result = controller.getTimeCardTypeList();
        assertNotNull(result);

        assertThrows(RuntimeException.class, () -> controller.getTimeCardTypeList());
    }

    @Test
    void getTimeCardTypeListWithTimeout() throws Exception {
        when(timeCardTypeService.getTimeCardTypeList())
                .thenThrow(new RuntimeException("Timeout exception"));

        assertThrows(RuntimeException.class, () -> controller.getTimeCardTypeList());
    }

    @Test
    void getTimeCardTypeListWithSQLException() throws Exception {
        when(timeCardTypeService.getTimeCardTypeList())
                .thenThrow(new RuntimeException("SQL Exception: Connection timeout"));

        assertThrows(RuntimeException.class, () -> controller.getTimeCardTypeList());
    }

    @Test
    void setTimeCardTypeServiceWithNull() {
        assertDoesNotThrow(() -> controller.setTimeCardTypeService(null));
    }

    @Test
    void getTimeCardTypeListWithSingleItem() throws Exception {
        List<TimeCardTypeDto> singleList = new ArrayList<>();
        TimeCardTypeDto dto = new TimeCardTypeDto();
        dto.setTimeCardTypeId(1);
        dto.setTimeCardType("Regular");
        singleList.add(dto);

        when(timeCardTypeService.getTimeCardTypeList())
                .thenReturn(singleList);

        List<TimeCardTypeDto> result = controller.getTimeCardTypeList();

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void getTimeCardTypeListWithLargeResultSet() throws Exception {
        List<TimeCardTypeDto> largeList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            TimeCardTypeDto dto = new TimeCardTypeDto();
            dto.setTimeCardTypeId(i);
            dto.setTimeCardType("Type " + i);
            largeList.add(dto);
        }

        when(timeCardTypeService.getTimeCardTypeList())
                .thenReturn(largeList);

        List<TimeCardTypeDto> result = controller.getTimeCardTypeList();

        assertNotNull(result);
        assertEquals(100, result.size());
    }

    @Test
    void getTimeCardTypeListVerifyServiceCalled() throws Exception {
        List<TimeCardTypeDto> mockList = createMockTimeCardTypeList();
        when(timeCardTypeService.getTimeCardTypeList())
                .thenReturn(mockList);

        controller.getTimeCardTypeList();

        verify(timeCardTypeService, atLeastOnce()).getTimeCardTypeList();
    }

    @Test
    void getTimeCardTypeListNeverCalledBefore() throws Exception {
        verifyNoInteractions(timeCardTypeService);
    }

    @Test
    void getTimeCardTypeListThrowsUnsupportedOperationException() throws Exception {
        when(timeCardTypeService.getTimeCardTypeList())
                .thenThrow(new UnsupportedOperationException("Operation not supported"));

        assertThrows(UnsupportedOperationException.class, () -> controller.getTimeCardTypeList());
    }

    @Test
    void getTimeCardTypeListThrowsIllegalStateException() throws Exception {
        when(timeCardTypeService.getTimeCardTypeList())
                .thenThrow(new IllegalStateException("Invalid state"));

        assertThrows(IllegalStateException.class, () -> controller.getTimeCardTypeList());
    }

    private List<TimeCardTypeDto> createMockTimeCardTypeList() {
        List<TimeCardTypeDto> list = new ArrayList<>();
        TimeCardTypeDto dto1 = new TimeCardTypeDto();
        dto1.setTimeCardTypeId(1);
        dto1.setTimeCardType("Regular");
        list.add(dto1);

        TimeCardTypeDto dto2 = new TimeCardTypeDto();
        dto2.setTimeCardTypeId(2);
        dto2.setTimeCardType("Overtime");
        list.add(dto2);

        return list;
    }
}
