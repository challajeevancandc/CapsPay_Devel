package com.capspay.controller.client;

import com.capspay.dto.client.ClientDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.service.client.ClientService;
import com.capspay.utils.ResponseList;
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
class ClientControllerTest {

    @Mock
    private ClientService clientService;

    @InjectMocks
    private ClientController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientHeaderComboListSuccess() throws Exception {
        List<ClientHeaderComboDto> mockList = createMockClientHeaderComboList();
        when(clientService.getClientHeaderComboList(anyInt(), anyInt(), anyString()))
                .thenReturn(mockList);

        List<ClientHeaderComboDto> result = controller.getClientHeaderComboList(1, 1, "Test Client");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientService, times(1)).getClientHeaderComboList(anyInt(), anyInt(), anyString());
    }

    @Test
    void getClientHeaderComboListEmptyResult() throws Exception {
        when(clientService.getClientHeaderComboList(anyInt(), anyInt(), anyString()))
                .thenReturn(Collections.emptyList());

        List<ClientHeaderComboDto> result = controller.getClientHeaderComboList(1, 1, "Test");

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientsListsSuccess() throws Exception {
        List<ClientDto> mockList = createMockClientList();
        when(clientService.getClientLists(anyInt(), anyInt(), anyInt(), anyInt(), anyInt(),
                anyString(), anyString(), anyString()))
                .thenReturn(mockList);
        when(clientService.getTotalClients(anyInt(), anyInt(), anyString()))
                .thenReturn(100);

        ResponseList<List<ClientDto>> result = controller.getClientsLists(1, 1, 1, 0, 10,
                "clientName", "ASC", "filter");

        assertNotNull(result);
        assertEquals(2, result.getData().size());
        assertTrue(result.getSuccess());
        assertEquals(100, result.getTotal());
    }

    @Test
    void getClientsListsHandlesException() throws Exception {
        when(clientService.getClientLists(anyInt(), anyInt(), anyInt(), anyInt(), anyInt(),
                anyString(), anyString(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        ResponseList<List<ClientDto>> result = controller.getClientsLists(1, 1, 1, 0, 10,
                "clientName", "ASC", "filter");

        assertNotNull(result);
        assertNull(result.getData());
        assertFalse(result.getSuccess());
        assertEquals(0, result.getTotal());
    }

    @Test
    void saveOrUpdateClientsSuccess() throws Exception {
        ClientDto mockDto = new ClientDto();
        mockDto.setClientId(1);
        mockDto.setClientName("Test Client");
        mockDto.setDeleted(0);
        mockDto.setPayPeriodStartDate("2024-01-01");
        mockDto.setOriginalSetupDate("2024-01-01");
        mockDto.setIsOnboardedToStudioPlus(0);

        when(clientService.saveOrUpdateClient(any(ClientDto.class)))
                .thenReturn(mockDto);

        ClientDto result = controller.saveOrUpdateClients(mockDto);

        assertNotNull(result);
        verify(clientService, times(1)).saveOrUpdateClient(any(ClientDto.class));
    }

    @Test
    void saveOrUpdateClientsDeleteProtectedClientThrowsException() {
        ClientDto mockDto = new ClientDto();
        mockDto.setClientId(8289);
        mockDto.setDeleted(1);

        Exception exception = assertThrows(Exception.class, () -> controller.saveOrUpdateClients(mockDto));
        assertTrue(exception.getMessage().contains("external app service accounts"));
    }

    @Test
    void saveOrUpdateClientsDeleteWithChildsThrowsException() throws Exception {
        ClientDto mockDto = new ClientDto();
        mockDto.setClientId(1);
        mockDto.setDeleted(1);

        when(clientService.checkClientHasChilds(any(ClientDto.class)))
                .thenReturn(true);

        Exception exception = assertThrows(Exception.class, () -> controller.saveOrUpdateClients(mockDto));
        assertTrue(exception.getMessage().contains("child clients"));
    }

    @Test
    void saveOrUpdateClientsNewClient() throws Exception {
        ClientDto mockDto = new ClientDto();
        mockDto.setClientId(null);
        mockDto.setClientName("New Client");
        mockDto.setDeleted(0);
        mockDto.setIsOnboardedToStudioPlus(0);

        when(clientService.saveOrUpdateClient(any(ClientDto.class)))
                .thenReturn(mockDto);

        ClientDto result = controller.saveOrUpdateClients(mockDto);

        assertNotNull(result);
        verify(clientService, times(1)).saveOrUpdateClient(any(ClientDto.class));
    }

    private List<ClientHeaderComboDto> createMockClientHeaderComboList() {
        List<ClientHeaderComboDto> list = new ArrayList<>();
        ClientHeaderComboDto dto1 = new ClientHeaderComboDto();
        dto1.setClientId(1);
        dto1.setClientName("Client 1");
        list.add(dto1);

        ClientHeaderComboDto dto2 = new ClientHeaderComboDto();
        dto2.setClientId(2);
        dto2.setClientName("Client 2");
        list.add(dto2);

        return list;
    }

    private List<ClientDto> createMockClientList() {
        List<ClientDto> list = new ArrayList<>();
        ClientDto dto1 = new ClientDto();
        dto1.setClientId(1);
        dto1.setClientName("Client 1");
        list.add(dto1);

        ClientDto dto2 = new ClientDto();
        dto2.setClientId(2);
        dto2.setClientName("Client 2");
        list.add(dto2);

        return list;
    }
}

