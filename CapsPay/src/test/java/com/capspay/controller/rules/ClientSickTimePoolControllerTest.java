package com.capspay.controller.rules;

import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientSickTimePoolComboDto;
import com.capspay.dto.rules.ClientSickTimePoolDto;
import com.capspay.service.rules.ClientSickTimePoolService;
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
class ClientSickTimePoolControllerTest {

    @Mock
    private ClientSickTimePoolService clientSickTimePoolService;

    @InjectMocks
    private ClientSickTimePoolController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientSickTimePoolListSuccess() throws Exception {
        List<ClientSickTimePoolDto> mockList = createMockClientSickTimePoolList();
        when(clientSickTimePoolService.getClientSickTimePoolList(anyInt()))
                .thenReturn(mockList);

        List<ClientSickTimePoolDto> result = controller.getClientSickTimePoolList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientSickTimePoolService, times(1)).getClientSickTimePoolList(anyInt());
    }

    @Test
    void getClientSickTimePoolListEmptyResult() throws Exception {
        when(clientSickTimePoolService.getClientSickTimePoolList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientSickTimePoolDto> result = controller.getClientSickTimePoolList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientSickTimePoolListThrowsException() throws Exception {
        when(clientSickTimePoolService.getClientSickTimePoolList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getClientSickTimePoolList(1));
    }

    @Test
    void saveOrUpdateClientSickTimePoolSuccess() throws Exception {
        ClientSickTimePoolDto mockDto = new ClientSickTimePoolDto();
        mockDto.setClientSickTimePoolId(1);
        when(clientSickTimePoolService.saveOrUpdateClientSickTimePool(any(ClientSickTimePoolDto.class)))
                .thenReturn(mockDto);

        ClientSickTimePoolDto result = controller.saveOrUpdateClientSickTimePool(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getClientSickTimePoolId());
        verify(clientSickTimePoolService, times(1)).saveOrUpdateClientSickTimePool(any(ClientSickTimePoolDto.class));
    }

    @Test
    void saveOrUpdateClientSickTimePoolThrowsException() throws Exception {
        ClientSickTimePoolDto mockDto = new ClientSickTimePoolDto();
        when(clientSickTimePoolService.saveOrUpdateClientSickTimePool(any(ClientSickTimePoolDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateClientSickTimePool(mockDto));
    }

    @Test
    void getSubscribedClientListSuccess() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientSickTimePoolService.getSubscribedClientList(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<ClientComboDto> result = controller.getSubscribedClientList(1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientSickTimePoolService, times(1)).getSubscribedClientList(anyInt(), anyInt());
    }

    @Test
    void getSubscribedClientListEmptyResult() throws Exception {
        when(clientSickTimePoolService.getSubscribedClientList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientComboDto> result = controller.getSubscribedClientList(999, 999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getUnSubscribedClientListSuccess() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientSickTimePoolService.getUnSubscribedClientList(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<ClientComboDto> result = controller.getUnSubscribedClientList(1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientSickTimePoolService, times(1)).getUnSubscribedClientList(anyInt(), anyInt());
    }

    @Test
    void getUnSubscribedClientListEmptyResult() throws Exception {
        when(clientSickTimePoolService.getUnSubscribedClientList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientComboDto> result = controller.getUnSubscribedClientList(999, 999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientSickTimePoolComboListSuccess() throws Exception {
        List<ClientSickTimePoolComboDto> mockList = createMockClientSickTimePoolComboList();
        when(clientSickTimePoolService.getClientSickTimePoolComboList(anyInt()))
                .thenReturn(mockList);

        List<ClientSickTimePoolComboDto> result = controller.getClientSickTimePoolComboList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientSickTimePoolService, times(1)).getClientSickTimePoolComboList(anyInt());
    }

    @Test
    void getClientSickTimePoolComboListEmptyResult() throws Exception {
        when(clientSickTimePoolService.getClientSickTimePoolComboList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientSickTimePoolComboDto> result = controller.getClientSickTimePoolComboList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientSickTimePoolComboListThrowsException() throws Exception {
        when(clientSickTimePoolService.getClientSickTimePoolComboList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getClientSickTimePoolComboList(1));
    }

    @Test
    void setClientSickTimePoolServiceTest() {
        ClientSickTimePoolService newService = mock(ClientSickTimePoolService.class);
        assertDoesNotThrow(() -> controller.setClientSickTimePoolService(newService));
    }

    private List<ClientSickTimePoolDto> createMockClientSickTimePoolList() {
        List<ClientSickTimePoolDto> list = new ArrayList<>();
        ClientSickTimePoolDto dto1 = new ClientSickTimePoolDto();
        dto1.setClientSickTimePoolId(1);
        list.add(dto1);

        ClientSickTimePoolDto dto2 = new ClientSickTimePoolDto();
        dto2.setClientSickTimePoolId(2);
        list.add(dto2);

        return list;
    }

    private List<ClientComboDto> createMockClientComboList() {
        List<ClientComboDto> list = new ArrayList<>();
        list.add(new ClientComboDto());
        list.add(new ClientComboDto());
        return list;
    }

    private List<ClientSickTimePoolComboDto> createMockClientSickTimePoolComboList() {
        List<ClientSickTimePoolComboDto> list = new ArrayList<>();
        list.add(new ClientSickTimePoolComboDto());
        list.add(new ClientSickTimePoolComboDto());
        return list;
    }
}
