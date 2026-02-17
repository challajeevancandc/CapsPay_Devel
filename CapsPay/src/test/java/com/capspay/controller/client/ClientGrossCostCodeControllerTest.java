package com.capspay.controller.client;

import com.capspay.dto.client.ClientGrossCostCodeDto;
import com.capspay.service.client.ClientGrossCostCodeService;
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
class ClientGrossCostCodeControllerTest {

    @Mock
    private ClientGrossCostCodeService clientGrossCostCodeService;

    @InjectMocks
    private ClientGrossCostCodeController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientGrossCostCodeListSuccess() throws Exception {
        Integer clientId = 1;
        List<ClientGrossCostCodeDto> mockList = createMockClientGrossCostCodeList();
        when(clientGrossCostCodeService.getClientGrossCostCodeList(clientId))
                .thenReturn(mockList);

        List<ClientGrossCostCodeDto> result = controller.getClientGrossCostCodeList(clientId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientGrossCostCodeService, times(1)).getClientGrossCostCodeList(clientId);
    }

    @Test
    void getClientGrossCostCodeListEmptyResult() throws Exception {
        Integer clientId = 1;
        when(clientGrossCostCodeService.getClientGrossCostCodeList(clientId))
                .thenReturn(Collections.emptyList());

        List<ClientGrossCostCodeDto> result = controller.getClientGrossCostCodeList(clientId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientGrossCostCodeListThrowsException() throws Exception {
        Integer clientId = 1;
        when(clientGrossCostCodeService.getClientGrossCostCodeList(clientId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getClientGrossCostCodeList(clientId));
    }

    @Test
    void saveOrUpdateClientGrossCostCodeSuccess() throws Exception {
        ClientGrossCostCodeDto dto = createMockClientGrossCostCodeDto();
        when(clientGrossCostCodeService.saveOrUpdateClientGrossCostCode(any(ClientGrossCostCodeDto.class)))
                .thenReturn(dto);

        ClientGrossCostCodeDto result = controller.saveOrUpdateClientGrossCostCode(dto);

        assertNotNull(result);
        verify(clientGrossCostCodeService, times(1)).saveOrUpdateClientGrossCostCode(any(ClientGrossCostCodeDto.class));
    }

    @Test
    void saveOrUpdateClientGrossCostCodeThrowsException() throws Exception {
        ClientGrossCostCodeDto dto = createMockClientGrossCostCodeDto();
        when(clientGrossCostCodeService.saveOrUpdateClientGrossCostCode(any(ClientGrossCostCodeDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateClientGrossCostCode(dto));
    }

    @Test
    void setClientGrossCostCodeServiceTest() {
        ClientGrossCostCodeService newService = mock(ClientGrossCostCodeService.class);
        controller.setClientGrossCostCodeService(newService);
        assertDoesNotThrow(() -> controller.setClientGrossCostCodeService(newService));
    }

    @Test
    void getClientGrossCostCodeListWithNullClientId() throws Exception {
        List<ClientGrossCostCodeDto> mockList = createMockClientGrossCostCodeList();
        when(clientGrossCostCodeService.getClientGrossCostCodeList(null))
                .thenReturn(mockList);

        List<ClientGrossCostCodeDto> result = controller.getClientGrossCostCodeList(null);

        assertNotNull(result);
    }

    @Test
    void getClientGrossCostCodeListReturnsNull() throws Exception {
        Integer clientId = 1;
        when(clientGrossCostCodeService.getClientGrossCostCodeList(clientId))
                .thenReturn(null);

        List<ClientGrossCostCodeDto> result = controller.getClientGrossCostCodeList(clientId);

        assertNull(result);
    }

    @Test
    void getClientGrossCostCodeListMultipleCalls() throws Exception {
        Integer clientId = 1;
        List<ClientGrossCostCodeDto> mockList = createMockClientGrossCostCodeList();
        when(clientGrossCostCodeService.getClientGrossCostCodeList(clientId))
                .thenReturn(mockList);

        controller.getClientGrossCostCodeList(clientId);
        controller.getClientGrossCostCodeList(clientId);

        verify(clientGrossCostCodeService, times(2)).getClientGrossCostCodeList(clientId);
    }

    @Test
    void saveOrUpdateClientGrossCostCodeMultipleCalls() throws Exception {
        ClientGrossCostCodeDto dto = createMockClientGrossCostCodeDto();
        when(clientGrossCostCodeService.saveOrUpdateClientGrossCostCode(any(ClientGrossCostCodeDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateClientGrossCostCode(dto);
        controller.saveOrUpdateClientGrossCostCode(dto);

        verify(clientGrossCostCodeService, times(2)).saveOrUpdateClientGrossCostCode(any(ClientGrossCostCodeDto.class));
    }

    @Test
    void setClientGrossCostCodeServiceWithNull() {
        assertDoesNotThrow(() -> controller.setClientGrossCostCodeService(null));
    }

    @Test
    void getClientGrossCostCodeListThrowsNullPointerException() throws Exception {
        Integer clientId = 1;
        when(clientGrossCostCodeService.getClientGrossCostCodeList(clientId))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getClientGrossCostCodeList(clientId));
    }

    @Test
    void saveOrUpdateClientGrossCostCodeThrowsNullPointerException() throws Exception {
        ClientGrossCostCodeDto dto = createMockClientGrossCostCodeDto();
        when(clientGrossCostCodeService.saveOrUpdateClientGrossCostCode(any(ClientGrossCostCodeDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateClientGrossCostCode(dto));
    }

    @Test
    void getClientGrossCostCodeListWithSingleItem() throws Exception {
        Integer clientId = 1;
        List<ClientGrossCostCodeDto> singleList = new ArrayList<>();
        ClientGrossCostCodeDto dto = new ClientGrossCostCodeDto();
        singleList.add(dto);

        when(clientGrossCostCodeService.getClientGrossCostCodeList(clientId))
                .thenReturn(singleList);

        List<ClientGrossCostCodeDto> result = controller.getClientGrossCostCodeList(clientId);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateClientGrossCostCodeReturnsNull() throws Exception {
        ClientGrossCostCodeDto dto = createMockClientGrossCostCodeDto();
        when(clientGrossCostCodeService.saveOrUpdateClientGrossCostCode(any(ClientGrossCostCodeDto.class)))
                .thenReturn(null);

        ClientGrossCostCodeDto result = controller.saveOrUpdateClientGrossCostCode(dto);

        assertNull(result);
    }

    @Test
    void getClientGrossCostCodeListServiceFailureOnSecondCall() throws Exception {
        Integer clientId = 1;
        List<ClientGrossCostCodeDto> mockList = createMockClientGrossCostCodeList();
        when(clientGrossCostCodeService.getClientGrossCostCodeList(clientId))
                .thenReturn(mockList)
                .thenThrow(new RuntimeException("Service failure"));

        List<ClientGrossCostCodeDto> result = controller.getClientGrossCostCodeList(clientId);
        assertNotNull(result);

        assertThrows(RuntimeException.class, () -> controller.getClientGrossCostCodeList(clientId));
    }

    @Test
    void saveOrUpdateClientGrossCostCodeWithNullDto() throws Exception {
        when(clientGrossCostCodeService.saveOrUpdateClientGrossCostCode(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateClientGrossCostCode(null));
    }

    @Test
    void getClientGrossCostCodeListThrowsIllegalArgumentException() throws Exception {
        Integer clientId = 1;
        when(clientGrossCostCodeService.getClientGrossCostCodeList(clientId))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getClientGrossCostCodeList(clientId));
    }

    @Test
    void getClientGrossCostCodeListWithZeroClientId() throws Exception {
        Integer clientId = 0;
        List<ClientGrossCostCodeDto> mockList = createMockClientGrossCostCodeList();
        when(clientGrossCostCodeService.getClientGrossCostCodeList(clientId))
                .thenReturn(mockList);

        List<ClientGrossCostCodeDto> result = controller.getClientGrossCostCodeList(clientId);

        assertNotNull(result);
    }

    @Test
    void getClientGrossCostCodeListWithNegativeClientId() throws Exception {
        Integer clientId = -1;
        when(clientGrossCostCodeService.getClientGrossCostCodeList(clientId))
                .thenReturn(Collections.emptyList());

        List<ClientGrossCostCodeDto> result = controller.getClientGrossCostCodeList(clientId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientGrossCostCodeListWithLargeResultSet() throws Exception {
        Integer clientId = 1;
        List<ClientGrossCostCodeDto> largeList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            ClientGrossCostCodeDto dto = new ClientGrossCostCodeDto();
            largeList.add(dto);
        }

        when(clientGrossCostCodeService.getClientGrossCostCodeList(clientId))
                .thenReturn(largeList);

        List<ClientGrossCostCodeDto> result = controller.getClientGrossCostCodeList(clientId);

        assertNotNull(result);
        assertEquals(100, result.size());
    }

    private List<ClientGrossCostCodeDto> createMockClientGrossCostCodeList() {
        List<ClientGrossCostCodeDto> list = new ArrayList<>();
        ClientGrossCostCodeDto dto1 = new ClientGrossCostCodeDto();
        list.add(dto1);

        ClientGrossCostCodeDto dto2 = new ClientGrossCostCodeDto();
        list.add(dto2);

        return list;
    }

    private ClientGrossCostCodeDto createMockClientGrossCostCodeDto() {
        ClientGrossCostCodeDto dto = new ClientGrossCostCodeDto();
        return dto;
    }
}
