package com.capspay.controller.client;

import com.capspay.dto.client.ClientTruckLoadingDateDto;
import com.capspay.service.client.ClientTruckLoadingDateService;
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
class ClientTruckLoadingDateControllerTest {

    @Mock
    private ClientTruckLoadingDateService clientTruckLoadingDateService;

    @InjectMocks
    private ClientTruckLoadingDateController controller;

    @BeforeEach
    void setUp() {
        controller = new ClientTruckLoadingDateController();
        controller.setClientTruckLoadingDateService(clientTruckLoadingDateService);
    }

    @Test
    void getClientTruckLoadingDateListSuccess() throws Exception {
        List<ClientTruckLoadingDateDto> mockList = createMockClientTruckLoadingDateList();
        when(clientTruckLoadingDateService.getClientTruckLoadingDateList(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<ClientTruckLoadingDateDto> result = controller.getClientTruckLoadingDateList(1, 2024);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientTruckLoadingDateService, times(1)).getClientTruckLoadingDateList(1, 2024);
    }

    @Test
    void getClientTruckLoadingDateListWithNullClientId() throws Exception {
        List<ClientTruckLoadingDateDto> mockList = createMockClientTruckLoadingDateList();
        when(clientTruckLoadingDateService.getClientTruckLoadingDateList(isNull(), anyInt()))
                .thenReturn(mockList);

        List<ClientTruckLoadingDateDto> result = controller.getClientTruckLoadingDateList(null, 2024);

        assertNotNull(result);
        verify(clientTruckLoadingDateService).getClientTruckLoadingDateList(isNull(), eq(2024));
    }

    @Test
    void getClientTruckLoadingDateListWithNullYearKey() throws Exception {
        List<ClientTruckLoadingDateDto> mockList = createMockClientTruckLoadingDateList();
        when(clientTruckLoadingDateService.getClientTruckLoadingDateList(anyInt(), isNull()))
                .thenReturn(mockList);

        List<ClientTruckLoadingDateDto> result = controller.getClientTruckLoadingDateList(1, null);

        assertNotNull(result);
        verify(clientTruckLoadingDateService).getClientTruckLoadingDateList(eq(1), isNull());
    }

    @Test
    void getClientTruckLoadingDateListReturnsEmpty() throws Exception {
        when(clientTruckLoadingDateService.getClientTruckLoadingDateList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientTruckLoadingDateDto> result = controller.getClientTruckLoadingDateList(999, 2025);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientTruckLoadingDateListThrowsException() throws Exception {
        when(clientTruckLoadingDateService.getClientTruckLoadingDateList(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () ->
                controller.getClientTruckLoadingDateList(1, 2024));
    }

    @Test
    void saveOrUpdateClientTruckLoadingDateSuccess() throws Exception {
        ClientTruckLoadingDateDto inputDto = createMockClientTruckLoadingDateDto();
        ClientTruckLoadingDateDto savedDto = createMockClientTruckLoadingDateDto();
        savedDto.setClientTruckLoadingDateId(1);

        when(clientTruckLoadingDateService.saveOrUpdateClientTruckLoadingDate(any(ClientTruckLoadingDateDto.class)))
                .thenReturn(savedDto);

        ClientTruckLoadingDateDto result = controller.saveOrUpdateClientTruckLoadingDate(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getClientTruckLoadingDateId());
        verify(clientTruckLoadingDateService, times(1)).saveOrUpdateClientTruckLoadingDate(any(ClientTruckLoadingDateDto.class));
    }

    @Test
    void saveOrUpdateClientTruckLoadingDateWithNewRecord() throws Exception {
        ClientTruckLoadingDateDto inputDto = createMockClientTruckLoadingDateDto();
        inputDto.setClientTruckLoadingDateId(null);

        when(clientTruckLoadingDateService.saveOrUpdateClientTruckLoadingDate(any(ClientTruckLoadingDateDto.class)))
                .thenReturn(inputDto);

        ClientTruckLoadingDateDto result = controller.saveOrUpdateClientTruckLoadingDate(inputDto);

        assertNotNull(result);
        verify(clientTruckLoadingDateService).saveOrUpdateClientTruckLoadingDate(any(ClientTruckLoadingDateDto.class));
    }

    @Test
    void saveOrUpdateClientTruckLoadingDateThrowsException() throws Exception {
        ClientTruckLoadingDateDto inputDto = createMockClientTruckLoadingDateDto();
        when(clientTruckLoadingDateService.saveOrUpdateClientTruckLoadingDate(any(ClientTruckLoadingDateDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(Exception.class, () ->
                controller.saveOrUpdateClientTruckLoadingDate(inputDto));
    }

    @Test
    void getClientTruckLoadingDateListWithZeroValues() throws Exception {
        List<ClientTruckLoadingDateDto> mockList = Collections.emptyList();
        when(clientTruckLoadingDateService.getClientTruckLoadingDateList(eq(0), eq(0)))
                .thenReturn(mockList);

        List<ClientTruckLoadingDateDto> result = controller.getClientTruckLoadingDateList(0, 0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateClientTruckLoadingDateWithNullValues() throws Exception {
        ClientTruckLoadingDateDto inputDto = new ClientTruckLoadingDateDto();
        when(clientTruckLoadingDateService.saveOrUpdateClientTruckLoadingDate(any(ClientTruckLoadingDateDto.class)))
                .thenReturn(inputDto);

        ClientTruckLoadingDateDto result = controller.saveOrUpdateClientTruckLoadingDate(inputDto);

        assertNotNull(result);
    }

    @Test
    void getClientTruckLoadingDateListMultipleCalls() throws Exception {
        List<ClientTruckLoadingDateDto> mockList = createMockClientTruckLoadingDateList();
        when(clientTruckLoadingDateService.getClientTruckLoadingDateList(anyInt(), anyInt()))
                .thenReturn(mockList);

        controller.getClientTruckLoadingDateList(1, 2024);
        controller.getClientTruckLoadingDateList(2, 2025);
        controller.getClientTruckLoadingDateList(3, 2026);

        verify(clientTruckLoadingDateService, times(3)).getClientTruckLoadingDateList(anyInt(), anyInt());
    }

    @Test
    void getClientTruckLoadingDateListWithLargeResultSet() throws Exception {
        List<ClientTruckLoadingDateDto> largeList = new ArrayList<>();
        for (int i = 0; i < 1000; i++) {
            ClientTruckLoadingDateDto dto = new ClientTruckLoadingDateDto();
            dto.setClientTruckLoadingDateId(i);
            largeList.add(dto);
        }
        when(clientTruckLoadingDateService.getClientTruckLoadingDateList(anyInt(), anyInt()))
                .thenReturn(largeList);

        List<ClientTruckLoadingDateDto> result = controller.getClientTruckLoadingDateList(1, 2024);

        assertNotNull(result);
        assertEquals(1000, result.size());
    }

    @Test
    void saveOrUpdateClientTruckLoadingDateServiceReturnsNull() throws Exception {
        ClientTruckLoadingDateDto inputDto = createMockClientTruckLoadingDateDto();
        when(clientTruckLoadingDateService.saveOrUpdateClientTruckLoadingDate(any(ClientTruckLoadingDateDto.class)))
                .thenReturn(null);

        ClientTruckLoadingDateDto result = controller.saveOrUpdateClientTruckLoadingDate(inputDto);

        assertNull(result);
    }

    @Test
    void getClientTruckLoadingDateListServiceReturnsNull() throws Exception {
        when(clientTruckLoadingDateService.getClientTruckLoadingDateList(anyInt(), anyInt()))
                .thenReturn(null);

        List<ClientTruckLoadingDateDto> result = controller.getClientTruckLoadingDateList(1, 2024);

        assertNull(result);
    }

    @Test
    void setClientTruckLoadingDateServiceTest() {
        ClientTruckLoadingDateService newService = mock(ClientTruckLoadingDateService.class);
        controller.setClientTruckLoadingDateService(newService);
        assertDoesNotThrow(() -> controller.setClientTruckLoadingDateService(newService));
    }

    @Test
    void getClientTruckLoadingDateListWithDifferentYears() throws Exception {
        List<ClientTruckLoadingDateDto> mockList = createMockClientTruckLoadingDateList();
        when(clientTruckLoadingDateService.getClientTruckLoadingDateList(anyInt(), anyInt()))
                .thenReturn(mockList);

        controller.getClientTruckLoadingDateList(1, 2020);
        controller.getClientTruckLoadingDateList(1, 2021);
        controller.getClientTruckLoadingDateList(1, 2022);
        controller.getClientTruckLoadingDateList(1, 2023);
        controller.getClientTruckLoadingDateList(1, 2024);

        verify(clientTruckLoadingDateService, times(5)).getClientTruckLoadingDateList(anyInt(), anyInt());
    }

    @Test
    void saveOrUpdateClientTruckLoadingDateMultipleRecords() throws Exception {
        for (int i = 1; i <= 5; i++) {
            ClientTruckLoadingDateDto inputDto = createMockClientTruckLoadingDateDto();
            inputDto.setClientTruckLoadingDateId(i);
            when(clientTruckLoadingDateService.saveOrUpdateClientTruckLoadingDate(any(ClientTruckLoadingDateDto.class)))
                    .thenReturn(inputDto);

            ClientTruckLoadingDateDto result = controller.saveOrUpdateClientTruckLoadingDate(inputDto);
            assertEquals(Integer.valueOf(i), result.getClientTruckLoadingDateId());
        }
    }

    @Test
    void getClientTruckLoadingDateListWithNegativeYearKey() throws Exception {
        List<ClientTruckLoadingDateDto> mockList = createMockClientTruckLoadingDateList();
        when(clientTruckLoadingDateService.getClientTruckLoadingDateList(anyInt(), eq(-1)))
                .thenReturn(mockList);

        List<ClientTruckLoadingDateDto> result = controller.getClientTruckLoadingDateList(1, -1);

        assertNotNull(result);
        verify(clientTruckLoadingDateService).getClientTruckLoadingDateList(1, -1);
    }

    @Test
    void getClientTruckLoadingDateListFutureYears() throws Exception {
        List<ClientTruckLoadingDateDto> mockList = createMockClientTruckLoadingDateList();
        when(clientTruckLoadingDateService.getClientTruckLoadingDateList(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<ClientTruckLoadingDateDto> result1 = controller.getClientTruckLoadingDateList(1, 2025);
        List<ClientTruckLoadingDateDto> result2 = controller.getClientTruckLoadingDateList(1, 2026);
        List<ClientTruckLoadingDateDto> result3 = controller.getClientTruckLoadingDateList(1, 2030);

        assertNotNull(result1);
        assertNotNull(result2);
        assertNotNull(result3);
        verify(clientTruckLoadingDateService, times(3)).getClientTruckLoadingDateList(anyInt(), anyInt());
    }

    @Test
    void saveOrUpdateClientTruckLoadingDateWithExistingId() throws Exception {
        ClientTruckLoadingDateDto inputDto = createMockClientTruckLoadingDateDto();
        inputDto.setClientTruckLoadingDateId(999);

        when(clientTruckLoadingDateService.saveOrUpdateClientTruckLoadingDate(any(ClientTruckLoadingDateDto.class)))
                .thenReturn(inputDto);

        ClientTruckLoadingDateDto result = controller.saveOrUpdateClientTruckLoadingDate(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(999), result.getClientTruckLoadingDateId());
        verify(clientTruckLoadingDateService).saveOrUpdateClientTruckLoadingDate(any(ClientTruckLoadingDateDto.class));
    }

    private List<ClientTruckLoadingDateDto> createMockClientTruckLoadingDateList() {
        List<ClientTruckLoadingDateDto> list = new ArrayList<>();
        list.add(createMockClientTruckLoadingDateDto());

        ClientTruckLoadingDateDto dto2 = createMockClientTruckLoadingDateDto();
        dto2.setClientTruckLoadingDateId(2);
        list.add(dto2);

        return list;
    }

    private ClientTruckLoadingDateDto createMockClientTruckLoadingDateDto() {
        ClientTruckLoadingDateDto dto = new ClientTruckLoadingDateDto();
        dto.setClientTruckLoadingDateId(1);
        dto.setClientId(100);
        return dto;
    }
}

