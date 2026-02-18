package com.capspay.controller.client;

import com.capspay.dto.client.ClientProdJobNumberDto;
import com.capspay.service.client.ClientProdJobNumberService;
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
class ClientProdJobNumberControllerTest {

    @Mock
    private ClientProdJobNumberService clientProdJobNumberService;

    @InjectMocks
    private ClientProdJobNumberController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getclientProdJobNumberListSuccess() throws Exception {
        List<ClientProdJobNumberDto> mockList = createMockClientProdJobNumberList();
        when(clientProdJobNumberService.getClientProdJobNumberList(anyInt()))
                .thenReturn(mockList);

        List<ClientProdJobNumberDto> result = controller.getclientProdJobNumberList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientProdJobNumberService, times(1)).getClientProdJobNumberList(anyInt());
    }

    @Test
    void getclientProdJobNumberListEmptyResult() throws Exception {
        when(clientProdJobNumberService.getClientProdJobNumberList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientProdJobNumberDto> result = controller.getclientProdJobNumberList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getclientProdJobNumberListThrowsException() throws Exception {
        when(clientProdJobNumberService.getClientProdJobNumberList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getclientProdJobNumberList(1));
    }

    @Test
    void saveOrUpdateclientProdJobNumberSuccess() throws Exception {
        ClientProdJobNumberDto dto = createMockClientProdJobNumberDto();
        when(clientProdJobNumberService.saveOrUpdateClientProdJobNumber(any(ClientProdJobNumberDto.class)))
                .thenReturn(dto);

        ClientProdJobNumberDto result = controller.saveOrUpdateclientProdJobNumber(dto);

        assertNotNull(result);
        verify(clientProdJobNumberService, times(1)).saveOrUpdateClientProdJobNumber(any(ClientProdJobNumberDto.class));
    }

    @Test
    void saveOrUpdateclientProdJobNumberThrowsException() throws Exception {
        ClientProdJobNumberDto dto = createMockClientProdJobNumberDto();
        when(clientProdJobNumberService.saveOrUpdateClientProdJobNumber(any(ClientProdJobNumberDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateclientProdJobNumber(dto));
    }

    @Test
    void getClientProdJobNumberComboListSuccess() throws Exception {
        List<ClientProdJobNumberDto> mockList = createMockClientProdJobNumberList();
        when(clientProdJobNumberService.getClientProdJobNumberComboList(anyInt()))
                .thenReturn(mockList);

        List<ClientProdJobNumberDto> result = controller.getClientProdJobNumberComboList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientProdJobNumberService, times(1)).getClientProdJobNumberComboList(anyInt());
    }

    @Test
    void getClientProdJobNumberComboListForTimecardSuccess() throws Exception {
        List<ClientProdJobNumberDto> mockList = createMockClientProdJobNumberList();
        when(clientProdJobNumberService.getClientProdJobNumberComboListForTimecard(anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<ClientProdJobNumberDto> result = controller.getClientProdJobNumberComboListForTimecard(1, 1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientProdJobNumberService, times(1)).getClientProdJobNumberComboListForTimecard(anyInt(), anyInt(), anyInt());
    }

    @Test
    void setclientProdJobNumberServiceTest() {
        ClientProdJobNumberService newService = mock(ClientProdJobNumberService.class);
        controller.setclientProdJobNumberService(newService);
        assertDoesNotThrow(() -> controller.setclientProdJobNumberService(newService));
    }

    private List<ClientProdJobNumberDto> createMockClientProdJobNumberList() {
        List<ClientProdJobNumberDto> list = new ArrayList<>();

        ClientProdJobNumberDto dto1 = new ClientProdJobNumberDto();
        dto1.setClientProductionJobNumberId(1);
        dto1.setClientId(1);
        dto1.setProductionJobNumber("PJ001");
        list.add(dto1);

        ClientProdJobNumberDto dto2 = new ClientProdJobNumberDto();
        dto2.setClientProductionJobNumberId(2);
        dto2.setClientId(1);
        dto2.setProductionJobNumber("PJ002");
        list.add(dto2);

        return list;
    }

    private ClientProdJobNumberDto createMockClientProdJobNumberDto() {
        ClientProdJobNumberDto dto = new ClientProdJobNumberDto();
        dto.setClientProductionJobNumberId(1);
        dto.setClientId(1);
        dto.setProductionJobNumber("PJ001");
        dto.setProductionJobNumberDescription("Production Job 1");
        return dto;
    }
}

