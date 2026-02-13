package com.capspay.controller.client;

import com.capspay.dto.client.ClientBillingSuiDto;
import com.capspay.service.client.ClientBillingSuiService;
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
class ClientBillingSuiControllerTest {

    @Mock
    private ClientBillingSuiService clientBillingSuiService;

    @InjectMocks
    private ClientBillingSuiController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientBillingSuiListSuccess() throws Exception {
        List<ClientBillingSuiDto> mockList = createMockList();
        when(clientBillingSuiService.getClientBillingSuiList(anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<ClientBillingSuiDto> result = controller.getClientBillingSuiList(1, 1, 2024);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientBillingSuiService, times(1)).getClientBillingSuiList(anyInt(), anyInt(), anyInt());
    }

    @Test
    void getClientBillingSuiListEmptyResult() throws Exception {
        when(clientBillingSuiService.getClientBillingSuiList(anyInt(), anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientBillingSuiDto> result = controller.getClientBillingSuiList(1, 1, 2024);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateClientBillingSuiSuccess() throws Exception {
        ClientBillingSuiDto mockDto = new ClientBillingSuiDto();
        mockDto.setClientBillingSuiId(1);
        when(clientBillingSuiService.saveOrUpdateClientBillingSui(any(ClientBillingSuiDto.class)))
                .thenReturn(mockDto);

        ClientBillingSuiDto result = controller.saveOrUpdateClientBillingSui(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getClientBillingSuiId());
        verify(clientBillingSuiService, times(1)).saveOrUpdateClientBillingSui(any(ClientBillingSuiDto.class));
    }

    @Test
    void saveOrUpdateClientBillingSuiThrowsException() throws Exception {
        ClientBillingSuiDto mockDto = new ClientBillingSuiDto();
        when(clientBillingSuiService.saveOrUpdateClientBillingSui(any(ClientBillingSuiDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () -> controller.saveOrUpdateClientBillingSui(mockDto));
    }

    private List<ClientBillingSuiDto> createMockList() {
        List<ClientBillingSuiDto> list = new ArrayList<>();
        list.add(new ClientBillingSuiDto());
        list.add(new ClientBillingSuiDto());
        return list;
    }
}

