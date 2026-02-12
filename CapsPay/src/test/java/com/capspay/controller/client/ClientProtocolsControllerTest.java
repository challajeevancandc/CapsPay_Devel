package com.capspay.controller.client;

import com.capspay.dto.client.ClientProtocolsDto;
import com.capspay.service.client.ClientProtocolsService;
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
class ClientProtocolsControllerTest {

    @Mock
    private ClientProtocolsService clientProtocolsService;

    @InjectMocks
    private ClientProtocolsController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getReportProtocolDetailListSuccess() throws Exception {
        Long clientId = 1L;
        List<ClientProtocolsDto> mockList = createMockClientProtocolsList();
        when(clientProtocolsService.getClientProtocolsDetails(clientId))
                .thenReturn(mockList);

        List<ClientProtocolsDto> result = controller.getReportProtocolDetailList(clientId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientProtocolsService, times(1)).getClientProtocolsDetails(clientId);
    }

    @Test
    void getReportProtocolDetailListEmptyResult() throws Exception {
        Long clientId = 1L;
        when(clientProtocolsService.getClientProtocolsDetails(clientId))
                .thenReturn(Collections.emptyList());

        List<ClientProtocolsDto> result = controller.getReportProtocolDetailList(clientId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getReportProtocolDetailListThrowsException() throws Exception {
        Long clientId = 1L;
        when(clientProtocolsService.getClientProtocolsDetails(clientId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getReportProtocolDetailList(clientId));
    }

    @Test
    void saveReportProtocolDetailsSuccess() throws Exception {
        ClientProtocolsDto dto = createMockClientProtocolsDto();
        dto.setClientId(1);
        when(clientProtocolsService.getExistingClientProtocol(dto.getClientId()))
                .thenReturn(null);
        when(clientProtocolsService.saveOrUpdateClientProtocols(any(ClientProtocolsDto.class)))
                .thenReturn(dto);

        ClientProtocolsDto result = controller.saveReportProtocolDetails(dto);

        assertNotNull(result);
        verify(clientProtocolsService, times(1)).getExistingClientProtocol(dto.getClientId());
        verify(clientProtocolsService, times(1)).saveOrUpdateClientProtocols(any(ClientProtocolsDto.class));
    }

    @Test
    void saveReportProtocolDetailsWithExistingProtocol() throws Exception {
        ClientProtocolsDto dto = createMockClientProtocolsDto();
        dto.setClientId(1);
        Integer existingProtocolId = 100;

        ClientProtocolsDto returnDto = createMockClientProtocolsDto();
        returnDto.setClientId(1);
        returnDto.setClientProtocolId(existingProtocolId);

        when(clientProtocolsService.getExistingClientProtocol(dto.getClientId()))
                .thenReturn(existingProtocolId);
        when(clientProtocolsService.saveOrUpdateClientProtocols(any(ClientProtocolsDto.class)))
                .thenReturn(returnDto);

        ClientProtocolsDto result = controller.saveReportProtocolDetails(dto);

        assertNotNull(result);
        assertEquals(existingProtocolId, result.getClientProtocolId());
        verify(clientProtocolsService, times(1)).getExistingClientProtocol(dto.getClientId());
        verify(clientProtocolsService, times(1)).saveOrUpdateClientProtocols(any(ClientProtocolsDto.class));
    }

    @Test
    void saveReportProtocolDetailsThrowsExceptionWhenClientIdIsNull() {
        ClientProtocolsDto dto = createMockClientProtocolsDto();
        dto.setClientId(null);

        Exception exception = assertThrows(Exception.class,
            () -> controller.saveReportProtocolDetails(dto));

        assertTrue(exception.getMessage().contains("Client Id can not be null"));
    }

    @Test
    void saveReportProtocolDetailsThrowsException() throws Exception {
        ClientProtocolsDto dto = createMockClientProtocolsDto();
        dto.setClientId(1);
        when(clientProtocolsService.getExistingClientProtocol(dto.getClientId()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveReportProtocolDetails(dto));
    }

    @Test
    void setClientProtocolsServiceTest() {
        ClientProtocolsService newService = mock(ClientProtocolsService.class);
        controller.setClientProtocolsService(newService);
        assertDoesNotThrow(() -> controller.setClientProtocolsService(newService));
    }

    @Test
    void getReportProtocolDetailListWithNullClientId() throws Exception {
        List<ClientProtocolsDto> mockList = createMockClientProtocolsList();
        when(clientProtocolsService.getClientProtocolsDetails(null))
                .thenReturn(mockList);

        List<ClientProtocolsDto> result = controller.getReportProtocolDetailList(null);

        assertNotNull(result);
    }

    @Test
    void getReportProtocolDetailListReturnsNull() throws Exception {
        Long clientId = 1L;
        when(clientProtocolsService.getClientProtocolsDetails(clientId))
                .thenReturn(null);

        List<ClientProtocolsDto> result = controller.getReportProtocolDetailList(clientId);

        assertNull(result);
    }

    @Test
    void getReportProtocolDetailListMultipleCalls() throws Exception {
        Long clientId = 1L;
        List<ClientProtocolsDto> mockList = createMockClientProtocolsList();
        when(clientProtocolsService.getClientProtocolsDetails(clientId))
                .thenReturn(mockList);

        controller.getReportProtocolDetailList(clientId);
        controller.getReportProtocolDetailList(clientId);

        verify(clientProtocolsService, times(2)).getClientProtocolsDetails(clientId);
    }

    @Test
    void saveReportProtocolDetailsMultipleCalls() throws Exception {
        ClientProtocolsDto dto = createMockClientProtocolsDto();
        dto.setClientId(1);
        when(clientProtocolsService.getExistingClientProtocol(dto.getClientId()))
                .thenReturn(null);
        when(clientProtocolsService.saveOrUpdateClientProtocols(any(ClientProtocolsDto.class)))
                .thenReturn(dto);

        controller.saveReportProtocolDetails(dto);
        controller.saveReportProtocolDetails(dto);

        verify(clientProtocolsService, times(2)).saveOrUpdateClientProtocols(any(ClientProtocolsDto.class));
    }

    @Test
    void setClientProtocolsServiceWithNull() {
        assertDoesNotThrow(() -> controller.setClientProtocolsService(null));
    }

    @Test
    void getReportProtocolDetailListThrowsNullPointerException() throws Exception {
        Long clientId = 1L;
        when(clientProtocolsService.getClientProtocolsDetails(clientId))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getReportProtocolDetailList(clientId));
    }

    @Test
    void saveReportProtocolDetailsThrowsNullPointerException() throws Exception {
        ClientProtocolsDto dto = createMockClientProtocolsDto();
        dto.setClientId(1);
        when(clientProtocolsService.getExistingClientProtocol(dto.getClientId()))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveReportProtocolDetails(dto));
    }

    @Test
    void getReportProtocolDetailListWithSingleItem() throws Exception {
        Long clientId = 1L;
        List<ClientProtocolsDto> singleList = new ArrayList<>();
        ClientProtocolsDto dto = new ClientProtocolsDto();
        singleList.add(dto);

        when(clientProtocolsService.getClientProtocolsDetails(clientId))
                .thenReturn(singleList);

        List<ClientProtocolsDto> result = controller.getReportProtocolDetailList(clientId);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveReportProtocolDetailsReturnsNull() throws Exception {
        ClientProtocolsDto dto = createMockClientProtocolsDto();
        dto.setClientId(1);
        when(clientProtocolsService.getExistingClientProtocol(dto.getClientId()))
                .thenReturn(null);
        when(clientProtocolsService.saveOrUpdateClientProtocols(any(ClientProtocolsDto.class)))
                .thenReturn(null);

        ClientProtocolsDto result = controller.saveReportProtocolDetails(dto);

        assertNull(result);
    }

    @Test
    void getReportProtocolDetailListWithZeroClientId() throws Exception {
        Long clientId = 0L;
        List<ClientProtocolsDto> mockList = createMockClientProtocolsList();
        when(clientProtocolsService.getClientProtocolsDetails(clientId))
                .thenReturn(mockList);

        List<ClientProtocolsDto> result = controller.getReportProtocolDetailList(clientId);

        assertNotNull(result);
    }

    @Test
    void getReportProtocolDetailListWithNegativeClientId() throws Exception {
        Long clientId = -1L;
        when(clientProtocolsService.getClientProtocolsDetails(clientId))
                .thenReturn(Collections.emptyList());

        List<ClientProtocolsDto> result = controller.getReportProtocolDetailList(clientId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveReportProtocolDetailsWithZeroClientId() {
        ClientProtocolsDto dto = createMockClientProtocolsDto();
        dto.setClientId(0);

        assertDoesNotThrow(() -> controller.saveReportProtocolDetails(dto));
    }

    @Test
    void getReportProtocolDetailListThrowsIllegalArgumentException() throws Exception {
        Long clientId = 1L;
        when(clientProtocolsService.getClientProtocolsDetails(clientId))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getReportProtocolDetailList(clientId));
    }

    @Test
    void getReportProtocolDetailListWithLargeResultSet() throws Exception {
        Long clientId = 1L;
        List<ClientProtocolsDto> largeList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            ClientProtocolsDto dto = new ClientProtocolsDto();
            largeList.add(dto);
        }

        when(clientProtocolsService.getClientProtocolsDetails(clientId))
                .thenReturn(largeList);

        List<ClientProtocolsDto> result = controller.getReportProtocolDetailList(clientId);

        assertNotNull(result);
        assertEquals(100, result.size());
    }

    private List<ClientProtocolsDto> createMockClientProtocolsList() {
        List<ClientProtocolsDto> list = new ArrayList<>();
        ClientProtocolsDto dto1 = new ClientProtocolsDto();
        dto1.setClientId(1);
        list.add(dto1);

        ClientProtocolsDto dto2 = new ClientProtocolsDto();
        dto2.setClientId(2);
        list.add(dto2);

        return list;
    }

    private ClientProtocolsDto createMockClientProtocolsDto() {
        ClientProtocolsDto dto = new ClientProtocolsDto();
        dto.setClientId(1);
        return dto;
    }
}
