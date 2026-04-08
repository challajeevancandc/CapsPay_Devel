package com.capspay.controller.client;

import com.capspay.dto.client.ClientContractDto;
import com.capspay.service.client.ClientContractService;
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
class ClientContractsControllerTest {

    @Mock
    private ClientContractService clientContractService;

    @InjectMocks
    private ClientContractsController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientContractsListSuccess() throws Exception {
        List<ClientContractDto> mockList = createMockContractList();
        when(clientContractService.getClientContractsList(anyInt()))
                .thenReturn(mockList);

        List<ClientContractDto> result = controller.getClientContractsList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientContractService, times(1)).getClientContractsList(anyInt());
    }

    @Test
    void getClientContractsListEmptyResult() throws Exception {
        when(clientContractService.getClientContractsList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientContractDto> result = controller.getClientContractsList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientContractsListThrowsException() throws Exception {
        when(clientContractService.getClientContractsList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getClientContractsList(1));
    }

    @Test
    void saveOrUpdateClientContractsSuccess() throws Exception {
        ClientContractDto mockDto = new ClientContractDto();
        mockDto.setClientContractId(1);
        when(clientContractService.saveOrUpdateClientContracts(any(ClientContractDto.class)))
                .thenReturn(mockDto);

        ClientContractDto result = controller.saveOrUpdateClientContracts(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getClientContractId());
        verify(clientContractService, times(1)).saveOrUpdateClientContracts(any(ClientContractDto.class));
    }

    @Test
    void saveOrUpdateClientContractsThrowsException() throws Exception {
        ClientContractDto mockDto = new ClientContractDto();
        when(clientContractService.saveOrUpdateClientContracts(any(ClientContractDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateClientContracts(mockDto));
    }

    @Test
    void checkTargetClientContractsSuccess() throws Exception {
        ClientContractDto mockDto = new ClientContractDto();
        mockDto.setClientContractId(1);
        when(clientContractService.checkTargetClientContracts(any(ClientContractDto.class)))
                .thenReturn(mockDto);

        ClientContractDto result = controller.checkTargetClientContracts(mockDto);

        assertNotNull(result);
        verify(clientContractService, times(1)).checkTargetClientContracts(any(ClientContractDto.class));
    }

    @Test
    void copyClientContractsSuccess() throws Exception {
        ClientContractDto mockDto = new ClientContractDto();
        mockDto.setClientContractId(2);
        when(clientContractService.copyClientContracts(any(ClientContractDto.class)))
                .thenReturn(mockDto);

        ClientContractDto result = controller.copyClientContracts(mockDto);

        assertNotNull(result);
        assertEquals(2, result.getClientContractId());
        verify(clientContractService, times(1)).copyClientContracts(any(ClientContractDto.class));
    }

    @Test
    void deleteclientContractsSuccess() throws Exception {
        List<ClientContractDto> mockList = createMockContractList();
        when(clientContractService.deleteclientContracts(anyList()))
                .thenReturn("Success");

        String result = controller.deleteclientContracts(mockList);

        assertNotNull(result);
        assertEquals("Success", result);
        verify(clientContractService, times(1)).deleteclientContracts(anyList());
    }

    @Test
    void deleteclientContractsThrowsException() throws Exception {
        List<ClientContractDto> mockList = createMockContractList();
        when(clientContractService.deleteclientContracts(anyList()))
                .thenThrow(new RuntimeException("Delete failed"));

        assertThrows(RuntimeException.class, () -> controller.deleteclientContracts(mockList));
    }

    @Test
    void setClientContractServiceTest() {
        ClientContractService newService = mock(ClientContractService.class);
        assertDoesNotThrow(() -> controller.setClientContractService(newService));
    }

    private List<ClientContractDto> createMockContractList() {
        List<ClientContractDto> list = new ArrayList<>();
        ClientContractDto dto1 = new ClientContractDto();
        dto1.setClientContractId(1);
        list.add(dto1);

        ClientContractDto dto2 = new ClientContractDto();
        dto2.setClientContractId(2);
        list.add(dto2);

        return list;
    }
}
