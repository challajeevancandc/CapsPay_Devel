package com.capspay.controller.client;

import com.capspay.dto.client.ClientOtPremiumMultiplierDto;
import com.capspay.service.client.ClientOtPremiumMultiplierService;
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
class ClientOtPremiumMultiplierControllerTest {

    @Mock
    private ClientOtPremiumMultiplierService clientOtPremiumMultiplierService;

    @InjectMocks
    private ClientOtPremiumMultiplierController controller;

    @BeforeEach
    void setUp() {
        controller = new ClientOtPremiumMultiplierController();
        controller.setClientOtPremiumMultiplierService(clientOtPremiumMultiplierService);
    }

    @Test
    void getClientOtPremiumMultiplierListSuccess() throws Exception {
        List<ClientOtPremiumMultiplierDto> mockList = createMockClientOtPremiumMultiplierList();
        when(clientOtPremiumMultiplierService.getClientOtPremiumMultiplierList(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<ClientOtPremiumMultiplierDto> result = controller.getClientOtPremiumMultiplierList(1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientOtPremiumMultiplierService, times(1)).getClientOtPremiumMultiplierList(1, 1);
    }

    @Test
    void getClientOtPremiumMultiplierListWithNullClientId() throws Exception {
        List<ClientOtPremiumMultiplierDto> mockList = createMockClientOtPremiumMultiplierList();
        when(clientOtPremiumMultiplierService.getClientOtPremiumMultiplierList(isNull(), anyInt()))
                .thenReturn(mockList);

        List<ClientOtPremiumMultiplierDto> result = controller.getClientOtPremiumMultiplierList(null, 1);

        assertNotNull(result);
        verify(clientOtPremiumMultiplierService).getClientOtPremiumMultiplierList(isNull(), eq(1));
    }

    @Test
    void getClientOtPremiumMultiplierListWithNullOtPremiumBasedOn() throws Exception {
        List<ClientOtPremiumMultiplierDto> mockList = createMockClientOtPremiumMultiplierList();
        when(clientOtPremiumMultiplierService.getClientOtPremiumMultiplierList(anyInt(), isNull()))
                .thenReturn(mockList);

        List<ClientOtPremiumMultiplierDto> result = controller.getClientOtPremiumMultiplierList(1, null);

        assertNotNull(result);
        verify(clientOtPremiumMultiplierService).getClientOtPremiumMultiplierList(eq(1), isNull());
    }

    @Test
    void getClientOtPremiumMultiplierListReturnsEmpty() throws Exception {
        when(clientOtPremiumMultiplierService.getClientOtPremiumMultiplierList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientOtPremiumMultiplierDto> result = controller.getClientOtPremiumMultiplierList(999, 999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientOtPremiumMultiplierListThrowsException() throws Exception {
        when(clientOtPremiumMultiplierService.getClientOtPremiumMultiplierList(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () ->
                controller.getClientOtPremiumMultiplierList(1, 1));
    }

    @Test
    void saveOrUpdateClientOtPremiumMultiplierSuccess() throws Exception {
        ClientOtPremiumMultiplierDto inputDto = createMockClientOtPremiumMultiplierDto();
        ClientOtPremiumMultiplierDto savedDto = createMockClientOtPremiumMultiplierDto();
        savedDto.setClientOtPremiumMultiplierId(1);

        when(clientOtPremiumMultiplierService.saveOrUpdateClientOtPremiumMultiplier(any(ClientOtPremiumMultiplierDto.class)))
                .thenReturn(savedDto);

        ClientOtPremiumMultiplierDto result = controller.saveOrUpdateClientOtPremiumMultiplier(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getClientOtPremiumMultiplierId());
        verify(clientOtPremiumMultiplierService, times(1)).saveOrUpdateClientOtPremiumMultiplier(any(ClientOtPremiumMultiplierDto.class));
    }

    @Test
    void saveOrUpdateClientOtPremiumMultiplierWithNewRecord() throws Exception {
        ClientOtPremiumMultiplierDto inputDto = createMockClientOtPremiumMultiplierDto();
        inputDto.setClientOtPremiumMultiplierId(null);

        when(clientOtPremiumMultiplierService.saveOrUpdateClientOtPremiumMultiplier(any(ClientOtPremiumMultiplierDto.class)))
                .thenReturn(inputDto);

        ClientOtPremiumMultiplierDto result = controller.saveOrUpdateClientOtPremiumMultiplier(inputDto);

        assertNotNull(result);
        verify(clientOtPremiumMultiplierService).saveOrUpdateClientOtPremiumMultiplier(any(ClientOtPremiumMultiplierDto.class));
    }

    @Test
    void saveOrUpdateClientOtPremiumMultiplierThrowsException() throws Exception {
        ClientOtPremiumMultiplierDto inputDto = createMockClientOtPremiumMultiplierDto();
        when(clientOtPremiumMultiplierService.saveOrUpdateClientOtPremiumMultiplier(any(ClientOtPremiumMultiplierDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(Exception.class, () ->
                controller.saveOrUpdateClientOtPremiumMultiplier(inputDto));
    }

    @Test
    void getClientOtPremiumMultiplierListWithZeroValues() throws Exception {
        List<ClientOtPremiumMultiplierDto> mockList = Collections.emptyList();
        when(clientOtPremiumMultiplierService.getClientOtPremiumMultiplierList(eq(0), eq(0)))
                .thenReturn(mockList);

        List<ClientOtPremiumMultiplierDto> result = controller.getClientOtPremiumMultiplierList(0, 0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateClientOtPremiumMultiplierWithNullValues() throws Exception {
        ClientOtPremiumMultiplierDto inputDto = new ClientOtPremiumMultiplierDto();
        when(clientOtPremiumMultiplierService.saveOrUpdateClientOtPremiumMultiplier(any(ClientOtPremiumMultiplierDto.class)))
                .thenReturn(inputDto);

        ClientOtPremiumMultiplierDto result = controller.saveOrUpdateClientOtPremiumMultiplier(inputDto);

        assertNotNull(result);
    }

    @Test
    void getClientOtPremiumMultiplierListMultipleCalls() throws Exception {
        List<ClientOtPremiumMultiplierDto> mockList = createMockClientOtPremiumMultiplierList();
        when(clientOtPremiumMultiplierService.getClientOtPremiumMultiplierList(anyInt(), anyInt()))
                .thenReturn(mockList);

        controller.getClientOtPremiumMultiplierList(1, 1);
        controller.getClientOtPremiumMultiplierList(2, 2);
        controller.getClientOtPremiumMultiplierList(3, 3);

        verify(clientOtPremiumMultiplierService, times(3)).getClientOtPremiumMultiplierList(anyInt(), anyInt());
    }

    @Test
    void getClientOtPremiumMultiplierListWithLargeResultSet() throws Exception {
        List<ClientOtPremiumMultiplierDto> largeList = new ArrayList<>();
        for (int i = 0; i < 1000; i++) {
            ClientOtPremiumMultiplierDto dto = new ClientOtPremiumMultiplierDto();
            dto.setClientOtPremiumMultiplierId(i);
            largeList.add(dto);
        }
        when(clientOtPremiumMultiplierService.getClientOtPremiumMultiplierList(anyInt(), anyInt()))
                .thenReturn(largeList);

        List<ClientOtPremiumMultiplierDto> result = controller.getClientOtPremiumMultiplierList(1, 1);

        assertNotNull(result);
        assertEquals(1000, result.size());
    }

    @Test
    void saveOrUpdateClientOtPremiumMultiplierServiceReturnsNull() throws Exception {
        ClientOtPremiumMultiplierDto inputDto = createMockClientOtPremiumMultiplierDto();
        when(clientOtPremiumMultiplierService.saveOrUpdateClientOtPremiumMultiplier(any(ClientOtPremiumMultiplierDto.class)))
                .thenReturn(null);

        ClientOtPremiumMultiplierDto result = controller.saveOrUpdateClientOtPremiumMultiplier(inputDto);

        assertNull(result);
    }

    @Test
    void getClientOtPremiumMultiplierListServiceReturnsNull() throws Exception {
        when(clientOtPremiumMultiplierService.getClientOtPremiumMultiplierList(anyInt(), anyInt()))
                .thenReturn(null);

        List<ClientOtPremiumMultiplierDto> result = controller.getClientOtPremiumMultiplierList(1, 1);

        assertNull(result);
    }

    @Test
    void setClientOtPremiumMultiplierServiceTest() {
        ClientOtPremiumMultiplierService newService = mock(ClientOtPremiumMultiplierService.class);
        controller.setClientOtPremiumMultiplierService(newService);
        assertDoesNotThrow(() -> controller.setClientOtPremiumMultiplierService(newService));
    }

    @Test
    void getClientOtPremiumMultiplierListWithNegativeValues() throws Exception {
        List<ClientOtPremiumMultiplierDto> mockList = createMockClientOtPremiumMultiplierList();
        when(clientOtPremiumMultiplierService.getClientOtPremiumMultiplierList(eq(-1), eq(-1)))
                .thenReturn(mockList);

        List<ClientOtPremiumMultiplierDto> result = controller.getClientOtPremiumMultiplierList(-1, -1);

        assertNotNull(result);
        verify(clientOtPremiumMultiplierService).getClientOtPremiumMultiplierList(-1, -1);
    }

    @Test
    void saveOrUpdateClientOtPremiumMultiplierSequentialUpdates() throws Exception {
        for (int i = 0; i < 5; i++) {
            ClientOtPremiumMultiplierDto inputDto = createMockClientOtPremiumMultiplierDto();
            inputDto.setClientOtPremiumMultiplierId(i);
            when(clientOtPremiumMultiplierService.saveOrUpdateClientOtPremiumMultiplier(any(ClientOtPremiumMultiplierDto.class)))
                    .thenReturn(inputDto);

            ClientOtPremiumMultiplierDto result = controller.saveOrUpdateClientOtPremiumMultiplier(inputDto);
            assertEquals(Integer.valueOf(i), result.getClientOtPremiumMultiplierId());
        }
    }

    @Test
    void getClientOtPremiumMultiplierListDifferentCombinations() throws Exception {
        List<ClientOtPremiumMultiplierDto> mockList = createMockClientOtPremiumMultiplierList();
        when(clientOtPremiumMultiplierService.getClientOtPremiumMultiplierList(any(), any()))
                .thenReturn(mockList);

        controller.getClientOtPremiumMultiplierList(1, 0);
        controller.getClientOtPremiumMultiplierList(0, 1);
        controller.getClientOtPremiumMultiplierList(100, 200);
        controller.getClientOtPremiumMultiplierList(null, 1);
        controller.getClientOtPremiumMultiplierList(1, null);

        verify(clientOtPremiumMultiplierService, times(5)).getClientOtPremiumMultiplierList(any(), any());
    }

    @Test
    void saveOrUpdateClientOtPremiumMultiplierWithMaxInteger() throws Exception {
        ClientOtPremiumMultiplierDto inputDto = createMockClientOtPremiumMultiplierDto();
        inputDto.setClientOtPremiumMultiplierId(Integer.MAX_VALUE);
        inputDto.setClientId(Integer.MAX_VALUE);

        when(clientOtPremiumMultiplierService.saveOrUpdateClientOtPremiumMultiplier(any(ClientOtPremiumMultiplierDto.class)))
                .thenReturn(inputDto);

        ClientOtPremiumMultiplierDto result = controller.saveOrUpdateClientOtPremiumMultiplier(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(Integer.MAX_VALUE), result.getClientOtPremiumMultiplierId());
    }

    @Test
    void getClientOtPremiumMultiplierListAlternatingResults() throws Exception {
        List<ClientOtPremiumMultiplierDto> fullList = createMockClientOtPremiumMultiplierList();
        List<ClientOtPremiumMultiplierDto> emptyList = Collections.emptyList();

        when(clientOtPremiumMultiplierService.getClientOtPremiumMultiplierList(anyInt(), anyInt()))
                .thenReturn(fullList, emptyList, fullList, emptyList);

        List<ClientOtPremiumMultiplierDto> result1 = controller.getClientOtPremiumMultiplierList(1, 1);
        List<ClientOtPremiumMultiplierDto> result2 = controller.getClientOtPremiumMultiplierList(2, 2);
        List<ClientOtPremiumMultiplierDto> result3 = controller.getClientOtPremiumMultiplierList(3, 3);
        List<ClientOtPremiumMultiplierDto> result4 = controller.getClientOtPremiumMultiplierList(4, 4);

        assertEquals(2, result1.size());
        assertEquals(0, result2.size());
        assertEquals(2, result3.size());
        assertEquals(0, result4.size());
    }

    private List<ClientOtPremiumMultiplierDto> createMockClientOtPremiumMultiplierList() {
        List<ClientOtPremiumMultiplierDto> list = new ArrayList<>();
        list.add(createMockClientOtPremiumMultiplierDto());

        ClientOtPremiumMultiplierDto dto2 = createMockClientOtPremiumMultiplierDto();
        dto2.setClientOtPremiumMultiplierId(2);
        list.add(dto2);

        return list;
    }

    private ClientOtPremiumMultiplierDto createMockClientOtPremiumMultiplierDto() {
        ClientOtPremiumMultiplierDto dto = new ClientOtPremiumMultiplierDto();
        dto.setClientOtPremiumMultiplierId(1);
        dto.setClientId(100);
        return dto;
    }
}

