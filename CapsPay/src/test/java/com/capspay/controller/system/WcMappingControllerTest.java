package com.capspay.controller.system;

import com.capspay.dto.system.WcMappingDto;
import com.capspay.service.system.WcMappingService;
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
class WcMappingControllerTest {

    @Mock
    private WcMappingService wcMappingService;

    @InjectMocks
    private WcMappingController controller;

    @BeforeEach
    void setUp() {
        controller = new WcMappingController();
        controller.setWcMappingService(wcMappingService);
    }

    @Test
    void getAllWcMappingListSuccess() throws Exception {
        List<WcMappingDto> mockList = createMockWcMappingList();
        when(wcMappingService.getAllWcMappingList(anyInt()))
                .thenReturn(mockList);

        List<WcMappingDto> result = controller.getAllWcMappingList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(wcMappingService, times(1)).getAllWcMappingList(1);
    }

    @Test
    void getAllWcMappingListWithNullId() throws Exception {
        List<WcMappingDto> mockList = createMockWcMappingList();
        when(wcMappingService.getAllWcMappingList(isNull()))
                .thenReturn(mockList);

        List<WcMappingDto> result = controller.getAllWcMappingList(null);

        assertNotNull(result);
        verify(wcMappingService).getAllWcMappingList(isNull());
    }

    @Test
    void getAllWcMappingListReturnsEmpty() throws Exception {
        when(wcMappingService.getAllWcMappingList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<WcMappingDto> result = controller.getAllWcMappingList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getAllWcMappingListThrowsException() throws Exception {
        when(wcMappingService.getAllWcMappingList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () ->
                controller.getAllWcMappingList(1));
    }

    @Test
    void saveOrUpdateWcMappingSuccess() throws Exception {
        WcMappingDto inputDto = createMockWcMappingDto();
        WcMappingDto savedDto = createMockWcMappingDto();
        savedDto.setWorkersCompenastionMappingId(1);

        when(wcMappingService.saveOrUpdateWcMapping(any(WcMappingDto.class)))
                .thenReturn(savedDto);

        WcMappingDto result = controller.saveOrUpdateWcMapping(inputDto);

        assertNotNull(result);
        assertEquals(1, result.getWorkersCompenastionMappingId());
        verify(wcMappingService, times(1)).saveOrUpdateWcMapping(any(WcMappingDto.class));
    }

    @Test
    void saveOrUpdateWcMappingWithNewRecord() throws Exception {
        WcMappingDto inputDto = createMockWcMappingDto();
        inputDto.setWorkersCompenastionMappingId(null);

        when(wcMappingService.saveOrUpdateWcMapping(any(WcMappingDto.class)))
                .thenReturn(inputDto);

        WcMappingDto result = controller.saveOrUpdateWcMapping(inputDto);

        assertNotNull(result);
        verify(wcMappingService).saveOrUpdateWcMapping(any(WcMappingDto.class));
    }

    @Test
    void saveOrUpdateWcMappingThrowsException() throws Exception {
        WcMappingDto inputDto = createMockWcMappingDto();
        when(wcMappingService.saveOrUpdateWcMapping(any(WcMappingDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(Exception.class, () ->
                controller.saveOrUpdateWcMapping(inputDto));
    }

    @Test
    void getAllWcMappingListWithZeroId() throws Exception {
        List<WcMappingDto> mockList = Collections.emptyList();
        when(wcMappingService.getAllWcMappingList(eq(0)))
                .thenReturn(mockList);

        List<WcMappingDto> result = controller.getAllWcMappingList(0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateWcMappingWithNullValues() throws Exception {
        WcMappingDto inputDto = new WcMappingDto();
        when(wcMappingService.saveOrUpdateWcMapping(any(WcMappingDto.class)))
                .thenReturn(inputDto);

        WcMappingDto result = controller.saveOrUpdateWcMapping(inputDto);

        assertNotNull(result);
    }

    @Test
    void getAllWcMappingListMultipleCalls() throws Exception {
        List<WcMappingDto> mockList = createMockWcMappingList();
        when(wcMappingService.getAllWcMappingList(anyInt()))
                .thenReturn(mockList);

        controller.getAllWcMappingList(1);
        controller.getAllWcMappingList(2);
        controller.getAllWcMappingList(3);

        verify(wcMappingService, times(3)).getAllWcMappingList(anyInt());
    }

    @Test
    void saveOrUpdateWcMappingServiceReturnsNull() throws Exception {
        WcMappingDto inputDto = createMockWcMappingDto();
        when(wcMappingService.saveOrUpdateWcMapping(any(WcMappingDto.class)))
                .thenReturn(null);

        WcMappingDto result = controller.saveOrUpdateWcMapping(inputDto);

        assertNull(result);
    }

    @Test
    void getAllWcMappingListServiceReturnsNull() throws Exception {
        when(wcMappingService.getAllWcMappingList(anyInt()))
                .thenReturn(null);

        List<WcMappingDto> result = controller.getAllWcMappingList(1);

        assertNull(result);
    }

    @Test
    void setWcMappingServiceTest() {
        WcMappingService newService = mock(WcMappingService.class);
        controller.setWcMappingService(newService);
        assertDoesNotThrow(() -> controller.setWcMappingService(newService));
    }

    @Test
    void getAllWcMappingListLargeResultSet() throws Exception {
        List<WcMappingDto> largeList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            WcMappingDto dto = new WcMappingDto();
            dto.setWorkersCompenastionMappingId(i);
            largeList.add(dto);
        }
        when(wcMappingService.getAllWcMappingList(anyInt()))
                .thenReturn(largeList);

        List<WcMappingDto> result = controller.getAllWcMappingList(1);

        assertNotNull(result);
        assertEquals(100, result.size());
    }

    private List<WcMappingDto> createMockWcMappingList() {
        List<WcMappingDto> list = new ArrayList<>();
        list.add(createMockWcMappingDto());

        WcMappingDto dto2 = createMockWcMappingDto();
        dto2.setWorkersCompenastionMappingId(2);
        list.add(dto2);

        return list;
    }

    private WcMappingDto createMockWcMappingDto() {
        WcMappingDto dto = new WcMappingDto();
        dto.setWorkersCompenastionMappingId(1);
        dto.setWorkersCompensationId(100);
        return dto;
    }
}

