package com.capspay.controller.client;

import com.capspay.dto.client.ClientBillingContactDto;
import com.capspay.service.client.ClientBillingContactService;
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
class ClientBillingContactControllerTest {

    @Mock
    private ClientBillingContactService clientBillingContactService;

    @InjectMocks
    private ClientBillingContactController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientBillingContactListSuccess() throws Exception {
        List<ClientBillingContactDto> mockList = createMockClientBillingContactList();
        when(clientBillingContactService.getClientBillingContactList(anyInt()))
                .thenReturn(mockList);

        List<ClientBillingContactDto> result = controller.getClientBillingContactList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientBillingContactService, times(1)).getClientBillingContactList(anyInt());
    }

    @Test
    void getClientBillingContactListEmptyResult() throws Exception {
        when(clientBillingContactService.getClientBillingContactList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientBillingContactDto> result = controller.getClientBillingContactList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientBillingContactListThrowsException() throws Exception {
        when(clientBillingContactService.getClientBillingContactList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getClientBillingContactList(1));
    }

    @Test
    void saveOrUpdateClientBillingContactSuccess() throws Exception {
        ClientBillingContactDto dto = createMockClientBillingContactDto();
        when(clientBillingContactService.saveOrUpdateClientBillingContact(any(ClientBillingContactDto.class)))
                .thenReturn(dto);

        ClientBillingContactDto result = controller.saveOrUpdateClientBillingContact(dto);

        assertNotNull(result);
        verify(clientBillingContactService, times(1)).saveOrUpdateClientBillingContact(any(ClientBillingContactDto.class));
    }

    @Test
    void saveOrUpdateClientBillingContactThrowsException() throws Exception {
        ClientBillingContactDto dto = createMockClientBillingContactDto();
        when(clientBillingContactService.saveOrUpdateClientBillingContact(any(ClientBillingContactDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateClientBillingContact(dto));
    }

    @Test
    void getClientBillingContactComboListSuccess() throws Exception {
        List<ClientBillingContactDto> mockList = createMockClientBillingContactList();
        when(clientBillingContactService.getClientBillingContactComboList(anyInt()))
                .thenReturn(mockList);

        List<ClientBillingContactDto> result = controller.getClientBillingContactComboList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientBillingContactService, times(1)).getClientBillingContactComboList(anyInt());
    }

    @Test
    void getClientBillingContactComboListEmptyResult() throws Exception {
        when(clientBillingContactService.getClientBillingContactComboList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientBillingContactDto> result = controller.getClientBillingContactComboList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientBillingContactComboListThrowsException() throws Exception {
        when(clientBillingContactService.getClientBillingContactComboList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getClientBillingContactComboList(1));
    }

    @Test
    void setClientBillingContactServiceTest() {
        ClientBillingContactService newService = mock(ClientBillingContactService.class);
        controller.setClientBillingContactService(newService);
        assertDoesNotThrow(() -> controller.setClientBillingContactService(newService));
    }

    @Test
    void getClientBillingContactListReturnsNull() throws Exception {
        when(clientBillingContactService.getClientBillingContactList(anyInt()))
                .thenReturn(null);

        List<ClientBillingContactDto> result = controller.getClientBillingContactList(1);

        assertNull(result);
    }

    @Test
    void getClientBillingContactComboListReturnsNull() throws Exception {
        when(clientBillingContactService.getClientBillingContactComboList(anyInt()))
                .thenReturn(null);

        List<ClientBillingContactDto> result = controller.getClientBillingContactComboList(1);

        assertNull(result);
    }

    @Test
    void saveOrUpdateClientBillingContactWithNullDto() throws Exception {
        when(clientBillingContactService.saveOrUpdateClientBillingContact(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateClientBillingContact(null));
    }

    private List<ClientBillingContactDto> createMockClientBillingContactList() {
        List<ClientBillingContactDto> list = new ArrayList<>();
        ClientBillingContactDto dto1 = new ClientBillingContactDto();
        list.add(dto1);

        ClientBillingContactDto dto2 = new ClientBillingContactDto();
        list.add(dto2);

        return list;
    }

    private ClientBillingContactDto createMockClientBillingContactDto() {
        ClientBillingContactDto dto = new ClientBillingContactDto();
        return dto;
    }
}
