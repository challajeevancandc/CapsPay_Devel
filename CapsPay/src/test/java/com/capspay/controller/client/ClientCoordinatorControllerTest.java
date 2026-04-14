package com.capspay.controller.client;

import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.combo.UserClientCoordinatorComboDto;
import com.capspay.dto.security.UserDto;
import com.capspay.service.client.ClientCoordinatorService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.env.Environment;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ClientCoordinatorControllerTest {

    @Mock
    private ClientCoordinatorService clientCoordinatorService;

    @Mock
    private Environment environment;

    @InjectMocks
    private ClientCoordinatorController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientCoordinatorListSuccess() throws Exception {
        List<ClientCoordinatorDto> mockList = createMockClientCoordinatorList();
        when(clientCoordinatorService.getClientCoordinatorList(anyInt()))
                .thenReturn(mockList);

        List<ClientCoordinatorDto> result = controller.getClientCoordinatorList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientCoordinatorService, times(1)).getClientCoordinatorList(anyInt());
    }

    @Test
    void getClientCoordinatorListEmptyResult() throws Exception {
        when(clientCoordinatorService.getClientCoordinatorList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientCoordinatorDto> result = controller.getClientCoordinatorList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientCoordinatorListThrowsException() throws Exception {
        when(clientCoordinatorService.getClientCoordinatorList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getClientCoordinatorList(1));
    }

    @Test
    void saveOrUpdateClientCoordinatorWithoutStudioPlusSuccess() throws Exception {
        ClientCoordinatorDto mockDto = new ClientCoordinatorDto();
        mockDto.setClientCoordinatorId(1);
        mockDto.setIsAddCoordToStudioPlus(0);
        when(clientCoordinatorService.saveOrUpdateClientCoordinator(any(ClientCoordinatorDto.class)))
                .thenReturn(mockDto);

        ClientCoordinatorDto result = controller.saveOrUpdateClientCoordinator(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getClientCoordinatorId());
        verify(clientCoordinatorService, times(1)).saveOrUpdateClientCoordinator(any(ClientCoordinatorDto.class));
    }

    @Test
    void saveOrUpdateClientCoordinatorWithStudioPlusSuccess() throws Exception {
        ClientCoordinatorDto mockDto = new ClientCoordinatorDto();
        mockDto.setClientCoordinatorId(1);
        mockDto.setIsAddCoordToStudioPlus(1);
        mockDto.setSecurityUserId(1);
        mockDto.setDeleted(0);
        mockDto.setClientId(1);
        mockDto.setClientName("Test Client");
        mockDto.setUpdateUser(1);

        UserDto userDto = new UserDto();
        userDto.setSecurityUserId(1);
        userDto.setEmail("test@test.com");
        userDto.setFirstName("John");
        userDto.setLastName("Doe");

        when(environment.getProperty("STUDIO_CLIENT")).thenReturn("test_client");
        when(clientCoordinatorService.getUserDetailsById(anyInt())).thenReturn(userDto);
        when(clientCoordinatorService.saveOrUpdaeStudioPlusCoordinators(anyInt(), anyString(), anyInt(), any(), any()))
                .thenReturn(mockDto);

        ClientCoordinatorDto result = controller.saveOrUpdateClientCoordinator(mockDto);

        assertNotNull(result);
        verify(clientCoordinatorService, times(1)).saveOrUpdaeStudioPlusCoordinators(anyInt(), anyString(), anyInt(), any(), any());
    }

    @Test
    void saveOrUpdateClientCoordinatorThrowsException() throws Exception {
        ClientCoordinatorDto mockDto = new ClientCoordinatorDto();
        mockDto.setIsAddCoordToStudioPlus(0);
        when(clientCoordinatorService.saveOrUpdateClientCoordinator(any(ClientCoordinatorDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateClientCoordinator(mockDto));
    }

    @Test
    void getClientCoordinatorComboListSuccess() throws Exception {
        List<UserClientCoordinatorComboDto> mockList = createMockUserClientCoordinatorComboList();
        when(clientCoordinatorService.getClientCoordinatorComboList())
                .thenReturn(mockList);

        List<UserClientCoordinatorComboDto> result = controller.getClientCoordinatorComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientCoordinatorService, times(1)).getClientCoordinatorComboList();
    }

    @Test
    void getClientCoordinatorComboWorkListSuccess() throws Exception {
        List<ClientCoordinatorDto> mockList = createMockClientCoordinatorList();
        when(clientCoordinatorService.getClientCoordinatorComboWorkList(anyInt()))
                .thenReturn(mockList);

        List<ClientCoordinatorDto> result = controller.getClientCoordinatorComboWorkList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientCoordinatorService, times(1)).getClientCoordinatorComboWorkList(anyInt());
    }

    @Test
    void getClientCoordinatorComboWorkListThrowsException() throws Exception {
        when(clientCoordinatorService.getClientCoordinatorComboWorkList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getClientCoordinatorComboWorkList(1));
    }

    @Test
    void setClientCoordinatorServiceTest() {
        ClientCoordinatorService newService = mock(ClientCoordinatorService.class);
        assertDoesNotThrow(() -> controller.setClientCoordinatorService(newService));
    }

    private List<ClientCoordinatorDto> createMockClientCoordinatorList() {
        List<ClientCoordinatorDto> list = new ArrayList<>();
        ClientCoordinatorDto dto1 = new ClientCoordinatorDto();
        dto1.setClientCoordinatorId(1);
        list.add(dto1);

        ClientCoordinatorDto dto2 = new ClientCoordinatorDto();
        dto2.setClientCoordinatorId(2);
        list.add(dto2);

        return list;
    }

    private List<UserClientCoordinatorComboDto> createMockUserClientCoordinatorComboList() {
        List<UserClientCoordinatorComboDto> list = new ArrayList<>();
        list.add(new UserClientCoordinatorComboDto());
        list.add(new UserClientCoordinatorComboDto());
        return list;
    }
}
