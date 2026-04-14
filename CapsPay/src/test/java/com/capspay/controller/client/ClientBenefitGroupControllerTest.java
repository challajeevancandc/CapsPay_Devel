package com.capspay.controller.client;

import com.capspay.dto.client.ClientBenefitGroupDto;
import com.capspay.service.client.ClientBenefitGroupService;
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
class ClientBenefitGroupControllerTest {

    @Mock
    private ClientBenefitGroupService clientBenefitGroupService;

    @InjectMocks
    private ClientBenefitGroupController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientBenefitGroupListSuccess() throws Exception {
        Integer clientId = 1;
        List<ClientBenefitGroupDto> mockList = createMockClientBenefitGroupList();
        when(clientBenefitGroupService.getClientBenefitGroupList(clientId))
                .thenReturn(mockList);

        List<ClientBenefitGroupDto> result = controller.getClientBenefitGroupList(clientId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientBenefitGroupService, times(1)).getClientBenefitGroupList(clientId);
    }

    @Test
    void getClientBenefitGroupListEmptyResult() throws Exception {
        Integer clientId = 1;
        when(clientBenefitGroupService.getClientBenefitGroupList(clientId))
                .thenReturn(Collections.emptyList());

        List<ClientBenefitGroupDto> result = controller.getClientBenefitGroupList(clientId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientBenefitGroupListThrowsException() throws Exception {
        Integer clientId = 1;
        when(clientBenefitGroupService.getClientBenefitGroupList(clientId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getClientBenefitGroupList(clientId));
    }

    @Test
    void saveOrUpdateClientBenefitGroupSuccess() throws Exception {
        ClientBenefitGroupDto dto = createMockClientBenefitGroupDto();
        when(clientBenefitGroupService.saveOrUpdateClientBenefitGroup(any(ClientBenefitGroupDto.class)))
                .thenReturn(dto);

        ClientBenefitGroupDto result = controller.saveOrUpdateClientBenefitGroup(dto);

        assertNotNull(result);
        verify(clientBenefitGroupService, times(1)).saveOrUpdateClientBenefitGroup(any(ClientBenefitGroupDto.class));
    }

    @Test
    void saveOrUpdateClientBenefitGroupThrowsException() throws Exception {
        ClientBenefitGroupDto dto = createMockClientBenefitGroupDto();
        when(clientBenefitGroupService.saveOrUpdateClientBenefitGroup(any(ClientBenefitGroupDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateClientBenefitGroup(dto));
    }

    @Test
    void setClientBenefitGroupServiceTest() {
        ClientBenefitGroupService newService = mock(ClientBenefitGroupService.class);
        controller.setClientBenefitGroupService(newService);
        assertDoesNotThrow(() -> controller.setClientBenefitGroupService(newService));
    }

    @Test
    void getClientBenefitGroupListWithNullClientId() throws Exception {
        List<ClientBenefitGroupDto> mockList = createMockClientBenefitGroupList();
        when(clientBenefitGroupService.getClientBenefitGroupList(null))
                .thenReturn(mockList);

        List<ClientBenefitGroupDto> result = controller.getClientBenefitGroupList(null);

        assertNotNull(result);
    }

    @Test
    void getClientBenefitGroupListReturnsNull() throws Exception {
        Integer clientId = 1;
        when(clientBenefitGroupService.getClientBenefitGroupList(clientId))
                .thenReturn(null);

        List<ClientBenefitGroupDto> result = controller.getClientBenefitGroupList(clientId);

        assertNull(result);
    }

    @Test
    void getClientBenefitGroupListMultipleCalls() throws Exception {
        Integer clientId = 1;
        List<ClientBenefitGroupDto> mockList = createMockClientBenefitGroupList();
        when(clientBenefitGroupService.getClientBenefitGroupList(clientId))
                .thenReturn(mockList);

        controller.getClientBenefitGroupList(clientId);
        controller.getClientBenefitGroupList(clientId);

        verify(clientBenefitGroupService, times(2)).getClientBenefitGroupList(clientId);
    }

    @Test
    void saveOrUpdateClientBenefitGroupMultipleCalls() throws Exception {
        ClientBenefitGroupDto dto = createMockClientBenefitGroupDto();
        when(clientBenefitGroupService.saveOrUpdateClientBenefitGroup(any(ClientBenefitGroupDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateClientBenefitGroup(dto);
        controller.saveOrUpdateClientBenefitGroup(dto);

        verify(clientBenefitGroupService, times(2)).saveOrUpdateClientBenefitGroup(any(ClientBenefitGroupDto.class));
    }

    @Test
    void setClientBenefitGroupServiceWithNull() {
        assertDoesNotThrow(() -> controller.setClientBenefitGroupService(null));
    }

    @Test
    void getClientBenefitGroupListThrowsNullPointerException() throws Exception {
        Integer clientId = 1;
        when(clientBenefitGroupService.getClientBenefitGroupList(clientId))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getClientBenefitGroupList(clientId));
    }

    @Test
    void saveOrUpdateClientBenefitGroupThrowsNullPointerException() throws Exception {
        ClientBenefitGroupDto dto = createMockClientBenefitGroupDto();
        when(clientBenefitGroupService.saveOrUpdateClientBenefitGroup(any(ClientBenefitGroupDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateClientBenefitGroup(dto));
    }

    @Test
    void getClientBenefitGroupListWithSingleItem() throws Exception {
        Integer clientId = 1;
        List<ClientBenefitGroupDto> singleList = new ArrayList<>();
        ClientBenefitGroupDto dto = new ClientBenefitGroupDto();
        singleList.add(dto);

        when(clientBenefitGroupService.getClientBenefitGroupList(clientId))
                .thenReturn(singleList);

        List<ClientBenefitGroupDto> result = controller.getClientBenefitGroupList(clientId);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateClientBenefitGroupReturnsNull() throws Exception {
        ClientBenefitGroupDto dto = createMockClientBenefitGroupDto();
        when(clientBenefitGroupService.saveOrUpdateClientBenefitGroup(any(ClientBenefitGroupDto.class)))
                .thenReturn(null);

        ClientBenefitGroupDto result = controller.saveOrUpdateClientBenefitGroup(dto);

        assertNull(result);
    }

    @Test
    void getClientBenefitGroupListServiceFailureOnSecondCall() throws Exception {
        Integer clientId = 1;
        List<ClientBenefitGroupDto> mockList = createMockClientBenefitGroupList();
        when(clientBenefitGroupService.getClientBenefitGroupList(clientId))
                .thenReturn(mockList)
                .thenThrow(new RuntimeException("Service failure"));

        List<ClientBenefitGroupDto> result = controller.getClientBenefitGroupList(clientId);
        assertNotNull(result);

        assertThrows(RuntimeException.class, () -> controller.getClientBenefitGroupList(clientId));
    }

    @Test
    void saveOrUpdateClientBenefitGroupWithNullDto() throws Exception {
        when(clientBenefitGroupService.saveOrUpdateClientBenefitGroup(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateClientBenefitGroup(null));
    }

    @Test
    void getClientBenefitGroupListThrowsIllegalArgumentException() throws Exception {
        Integer clientId = 1;
        when(clientBenefitGroupService.getClientBenefitGroupList(clientId))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getClientBenefitGroupList(clientId));
    }

    @Test
    void getClientBenefitGroupListWithZeroClientId() throws Exception {
        Integer clientId = 0;
        List<ClientBenefitGroupDto> mockList = createMockClientBenefitGroupList();
        when(clientBenefitGroupService.getClientBenefitGroupList(clientId))
                .thenReturn(mockList);

        List<ClientBenefitGroupDto> result = controller.getClientBenefitGroupList(clientId);

        assertNotNull(result);
    }

    @Test
    void getClientBenefitGroupListWithNegativeClientId() throws Exception {
        Integer clientId = -1;
        when(clientBenefitGroupService.getClientBenefitGroupList(clientId))
                .thenReturn(Collections.emptyList());

        List<ClientBenefitGroupDto> result = controller.getClientBenefitGroupList(clientId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientBenefitGroupListWithLargeResultSet() throws Exception {
        Integer clientId = 1;
        List<ClientBenefitGroupDto> largeList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            ClientBenefitGroupDto dto = new ClientBenefitGroupDto();
            largeList.add(dto);
        }

        when(clientBenefitGroupService.getClientBenefitGroupList(clientId))
                .thenReturn(largeList);

        List<ClientBenefitGroupDto> result = controller.getClientBenefitGroupList(clientId);

        assertNotNull(result);
        assertEquals(100, result.size());
    }

    @Test
    void saveOrUpdateClientBenefitGroupVerifyServiceCalled() throws Exception {
        ClientBenefitGroupDto dto = createMockClientBenefitGroupDto();
        when(clientBenefitGroupService.saveOrUpdateClientBenefitGroup(any(ClientBenefitGroupDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateClientBenefitGroup(dto);

        verify(clientBenefitGroupService, atLeastOnce()).saveOrUpdateClientBenefitGroup(any(ClientBenefitGroupDto.class));
    }

    private List<ClientBenefitGroupDto> createMockClientBenefitGroupList() {
        List<ClientBenefitGroupDto> list = new ArrayList<>();
        ClientBenefitGroupDto dto1 = new ClientBenefitGroupDto();
        list.add(dto1);

        ClientBenefitGroupDto dto2 = new ClientBenefitGroupDto();
        list.add(dto2);

        return list;
    }

    private ClientBenefitGroupDto createMockClientBenefitGroupDto() {
        ClientBenefitGroupDto dto = new ClientBenefitGroupDto();
        return dto;
    }
}
