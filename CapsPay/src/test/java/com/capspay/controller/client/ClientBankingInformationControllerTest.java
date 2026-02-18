package com.capspay.controller.client;

import com.capspay.dto.client.ClientBankingInformationDto;
import com.capspay.service.client.ClientBankingInformationService;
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
class ClientBankingInformationControllerTest {

    @Mock
    private ClientBankingInformationService clientBankingInformationService;

    @InjectMocks
    private ClientBankingInformationController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientBankingInformationListSuccess() throws Exception {
        List<ClientBankingInformationDto> mockList = createMockClientBankingInformationList();
        when(clientBankingInformationService.getClientBankingInformationList(anyInt()))
                .thenReturn(mockList);

        List<ClientBankingInformationDto> result = controller.getClientBankingInformationList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientBankingInformationService, times(1)).getClientBankingInformationList(anyInt());
    }

    @Test
    void getClientBankingInformationListEmptyResult() throws Exception {
        when(clientBankingInformationService.getClientBankingInformationList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientBankingInformationDto> result = controller.getClientBankingInformationList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientBankingInformationListThrowsException() throws Exception {
        when(clientBankingInformationService.getClientBankingInformationList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getClientBankingInformationList(1));
    }

    @Test
    void saveOrUpdateClientBankingInformationSuccess() throws Exception {
        ClientBankingInformationDto dto = createMockClientBankingInformationDto();
        when(clientBankingInformationService.saveOrUpdateClientBankingInformation(any(ClientBankingInformationDto.class)))
                .thenReturn(dto);

        ClientBankingInformationDto result = controller.saveOrUpdateClientBankingInformation(dto);

        assertNotNull(result);
        verify(clientBankingInformationService, times(1)).saveOrUpdateClientBankingInformation(any(ClientBankingInformationDto.class));
    }

    @Test
    void saveOrUpdateClientBankingInformationThrowsException() throws Exception {
        ClientBankingInformationDto dto = createMockClientBankingInformationDto();
        when(clientBankingInformationService.saveOrUpdateClientBankingInformation(any(ClientBankingInformationDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateClientBankingInformation(dto));
    }

    @Test
    void clientACHDebitUpdateSuccess() throws Exception {
        when(clientBankingInformationService.clientACHDebitUpdate(anyInt(), anyInt(), anyInt(), anyString()))
                .thenReturn(1);

        Integer result = controller.clientACHDebitUpdate(1, 1, 0, "notes");

        assertNotNull(result);
        assertEquals(1, result);
        verify(clientBankingInformationService, times(1)).clientACHDebitUpdate(anyInt(), anyInt(), anyInt(), anyString());
    }

    @Test
    void clientACHDebitUpdateReturnsZero() throws Exception {
        when(clientBankingInformationService.clientACHDebitUpdate(anyInt(), anyInt(), anyInt(), anyString()))
                .thenReturn(0);

        Integer result = controller.clientACHDebitUpdate(1, 1, 0, "notes");

        assertNotNull(result);
        assertEquals(0, result);
    }

    @Test
    void clientACHDebitUpdateThrowsException() throws Exception {
        when(clientBankingInformationService.clientACHDebitUpdate(anyInt(), anyInt(), anyInt(), anyString()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.clientACHDebitUpdate(1, 1, 0, "notes"));
    }

    @Test
    void setClientBankingInformationServiceTest() {
        ClientBankingInformationService newService = mock(ClientBankingInformationService.class);
        controller.setClientBankingInformationService(newService);
        assertDoesNotThrow(() -> controller.setClientBankingInformationService(newService));
    }

    @Test
    void getClientBankingInformationListReturnsNull() throws Exception {
        when(clientBankingInformationService.getClientBankingInformationList(anyInt()))
                .thenReturn(null);

        List<ClientBankingInformationDto> result = controller.getClientBankingInformationList(1);

        assertNull(result);
    }

    @Test
    void saveOrUpdateClientBankingInformationWithNullDto() throws Exception {
        when(clientBankingInformationService.saveOrUpdateClientBankingInformation(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateClientBankingInformation(null));
    }

    @Test
    void clientACHDebitUpdateWithNullNotes() throws Exception {
        when(clientBankingInformationService.clientACHDebitUpdate(anyInt(), anyInt(), anyInt(), isNull()))
                .thenReturn(1);

        Integer result = controller.clientACHDebitUpdate(1, 1, 0, null);

        assertNotNull(result);
        assertEquals(1, result);
    }

    private List<ClientBankingInformationDto> createMockClientBankingInformationList() {
        List<ClientBankingInformationDto> list = new ArrayList<>();
        ClientBankingInformationDto dto1 = new ClientBankingInformationDto();
        list.add(dto1);

        ClientBankingInformationDto dto2 = new ClientBankingInformationDto();
        list.add(dto2);

        return list;
    }

    private ClientBankingInformationDto createMockClientBankingInformationDto() {
        ClientBankingInformationDto dto = new ClientBankingInformationDto();
        return dto;
    }
}
