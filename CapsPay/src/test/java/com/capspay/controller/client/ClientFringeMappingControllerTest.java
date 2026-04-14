package com.capspay.controller.client;

import com.capspay.dto.client.ClientFringeMappingDto;
import com.capspay.dto.combo.FringeTypeComboDto;
import com.capspay.service.client.ClientFringeMappingService;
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
class ClientFringeMappingControllerTest {

    @Mock
    private ClientFringeMappingService clientFringeMappingService;

    @InjectMocks
    private ClientFringeMappingController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getAllClientFringeMappingListSuccess() throws Exception {
        List<ClientFringeMappingDto> mockList = createMockClientFringeMappingList();
        when(clientFringeMappingService.getAllClientFringeMappingList(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<ClientFringeMappingDto> result = controller.getAllClientFringeMappingList(1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientFringeMappingService, times(1)).getAllClientFringeMappingList(anyInt(), anyInt());
    }

    @Test
    void getAllClientFringeMappingListEmptyResult() throws Exception {
        when(clientFringeMappingService.getAllClientFringeMappingList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientFringeMappingDto> result = controller.getAllClientFringeMappingList(1, 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getAllClientFringeMappingListThrowsException() throws Exception {
        when(clientFringeMappingService.getAllClientFringeMappingList(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getAllClientFringeMappingList(1, 1));
    }

    @Test
    void saveOrUpdateClientFringeMappingSuccess() throws Exception {
        ClientFringeMappingDto dto = createMockClientFringeMappingDto();
        when(clientFringeMappingService.saveOrUpdateClientFringeMapping(any(ClientFringeMappingDto.class)))
                .thenReturn(dto);

        ClientFringeMappingDto result = controller.saveOrUpdateClientFringeMapping(dto);

        assertNotNull(result);
        verify(clientFringeMappingService, times(1)).saveOrUpdateClientFringeMapping(any(ClientFringeMappingDto.class));
    }

    @Test
    void saveOrUpdateClientFringeMappingThrowsException() throws Exception {
        ClientFringeMappingDto dto = createMockClientFringeMappingDto();
        when(clientFringeMappingService.saveOrUpdateClientFringeMapping(any(ClientFringeMappingDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateClientFringeMapping(dto));
    }

    @Test
    void getFringeLineComboListByFringeRuleSuccess() throws Exception {
        List<FringeTypeComboDto> mockList = createMockFringeTypeComboList();
        when(clientFringeMappingService.getFringeLineComboListByFringeRule(anyInt()))
                .thenReturn(mockList);

        List<FringeTypeComboDto> result = controller.getFringeLineComboListByFringeRule(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientFringeMappingService, times(1)).getFringeLineComboListByFringeRule(anyInt());
    }

    @Test
    void getFringeLineComboListByFringeRuleEmptyResult() throws Exception {
        when(clientFringeMappingService.getFringeLineComboListByFringeRule(anyInt()))
                .thenReturn(Collections.emptyList());

        List<FringeTypeComboDto> result = controller.getFringeLineComboListByFringeRule(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getFringeLineComboListByFringeRuleThrowsException() throws Exception {
        when(clientFringeMappingService.getFringeLineComboListByFringeRule(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getFringeLineComboListByFringeRule(1));
    }

    @Test
    void setClientFringeMappingServiceTest() {
        ClientFringeMappingService newService = mock(ClientFringeMappingService.class);
        controller.setClientFringeMappingService(newService);
        assertDoesNotThrow(() -> controller.setClientFringeMappingService(newService));
    }

    @Test
    void getAllClientFringeMappingListReturnsNull() throws Exception {
        when(clientFringeMappingService.getAllClientFringeMappingList(anyInt(), anyInt()))
                .thenReturn(null);

        List<ClientFringeMappingDto> result = controller.getAllClientFringeMappingList(1, 1);

        assertNull(result);
    }

    @Test
    void getFringeLineComboListByFringeRuleReturnsNull() throws Exception {
        when(clientFringeMappingService.getFringeLineComboListByFringeRule(anyInt()))
                .thenReturn(null);

        List<FringeTypeComboDto> result = controller.getFringeLineComboListByFringeRule(1);

        assertNull(result);
    }

    @Test
    void saveOrUpdateClientFringeMappingWithNullDto() throws Exception {
        when(clientFringeMappingService.saveOrUpdateClientFringeMapping(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateClientFringeMapping(null));
    }

    @Test
    void getAllClientFringeMappingListThrowsNullPointerException() throws Exception {
        when(clientFringeMappingService.getAllClientFringeMappingList(anyInt(), anyInt()))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getAllClientFringeMappingList(1, 1));
    }

    private List<ClientFringeMappingDto> createMockClientFringeMappingList() {
        List<ClientFringeMappingDto> list = new ArrayList<>();
        ClientFringeMappingDto dto1 = new ClientFringeMappingDto();
        list.add(dto1);

        ClientFringeMappingDto dto2 = new ClientFringeMappingDto();
        list.add(dto2);

        return list;
    }

    private List<FringeTypeComboDto> createMockFringeTypeComboList() {
        List<FringeTypeComboDto> list = new ArrayList<>();
        FringeTypeComboDto dto1 = new FringeTypeComboDto();
        list.add(dto1);

        FringeTypeComboDto dto2 = new FringeTypeComboDto();
        list.add(dto2);

        return list;
    }

    private ClientFringeMappingDto createMockClientFringeMappingDto() {
        ClientFringeMappingDto dto = new ClientFringeMappingDto();
        return dto;
    }
}
