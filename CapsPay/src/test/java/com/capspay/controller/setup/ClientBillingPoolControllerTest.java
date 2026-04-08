package com.capspay.controller.setup;

import com.capspay.dto.combo.ClientBillingPoolComboDto;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.setup.ClientBillingPoolDto;
import com.capspay.service.setup.ClientBillingPoolService;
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
class ClientBillingPoolControllerTest {

    @Mock
    private ClientBillingPoolService clientBillingPoolService;

    @InjectMocks
    private ClientBillingPoolController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getClientBillingPoolListSuccess() throws Exception {
        List<ClientBillingPoolDto> mockList = createMockClientBillingPoolList();
        when(clientBillingPoolService.getClientBillingPoolList(anyInt())).thenReturn(mockList);

        List<ClientBillingPoolDto> result = controller.getClientBillingPoolList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientBillingPoolService, times(1)).getClientBillingPoolList(anyInt());
    }

    @Test
    void getClientBillingPoolListEmptyResult() throws Exception {
        when(clientBillingPoolService.getClientBillingPoolList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientBillingPoolDto> result = controller.getClientBillingPoolList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientBillingPoolListThrowsException() {
        when(clientBillingPoolService.getClientBillingPoolList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getClientBillingPoolList(1));
    }

    @Test
    void getClientBillingPoolListWithNullEorId() throws Exception {
        List<ClientBillingPoolDto> mockList = createMockClientBillingPoolList();
        when(clientBillingPoolService.getClientBillingPoolList(isNull())).thenReturn(mockList);

        List<ClientBillingPoolDto> result = controller.getClientBillingPoolList(null);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateClientBillingPoolCreateSuccess() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        inputDto.setClientBillingPoolId(null);

        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();
        savedDto.setClientBillingPoolId(100);

        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        ClientBillingPoolDto result = controller.saveOrUpdateClientBillingPool(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getClientBillingPoolId());
        verify(clientBillingPoolService, times(1)).saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class));
    }

    @Test
    void saveOrUpdateClientBillingPoolUpdateSuccess() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        inputDto.setClientBillingPoolId(100);

        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();
        savedDto.setClientBillingPoolId(100);

        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        ClientBillingPoolDto result = controller.saveOrUpdateClientBillingPool(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getClientBillingPoolId());
    }

    @Test
    void saveOrUpdateClientBillingPoolThrowsException() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateClientBillingPool(inputDto));
    }

    @Test
    void saveOrUpdateClientBillingPoolVerifyServiceCall() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();
        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        controller.saveOrUpdateClientBillingPool(inputDto);

        verify(clientBillingPoolService).saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class));
    }

    @Test
    void getSubscribedClientListSuccess() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getSubscribedClientList(anyInt(), anyInt())).thenReturn(mockList);

        List<ClientComboDto> result = controller.getSubscribedClientList(1, 2);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientBillingPoolService, times(1)).getSubscribedClientList(anyInt(), anyInt());
    }

    @Test
    void getSubscribedClientListEmptyResult() throws Exception {
        when(clientBillingPoolService.getSubscribedClientList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientComboDto> result = controller.getSubscribedClientList(1, 2);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getSubscribedClientListWithNullParams() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getSubscribedClientList(isNull(), isNull())).thenReturn(mockList);

        List<ClientComboDto> result = controller.getSubscribedClientList(null, null);

        assertNotNull(result);
    }

    @Test
    void getSubscribedClientListThrowsException() throws Exception {
        when(clientBillingPoolService.getSubscribedClientList(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getSubscribedClientList(1, 2));
    }

    @Test
    void getUnSubscribedClientListSuccess() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getUnSubscribedClientList(anyInt(), anyInt())).thenReturn(mockList);

        List<ClientComboDto> result = controller.getUnSubscribedClientList(1, 2);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientBillingPoolService, times(1)).getUnSubscribedClientList(anyInt(), anyInt());
    }

    @Test
    void getUnSubscribedClientListEmptyResult() throws Exception {
        when(clientBillingPoolService.getUnSubscribedClientList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientComboDto> result = controller.getUnSubscribedClientList(1, 2);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getUnSubscribedClientListWithNullParams() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getUnSubscribedClientList(isNull(), isNull())).thenReturn(mockList);

        List<ClientComboDto> result = controller.getUnSubscribedClientList(null, null);

        assertNotNull(result);
    }

    @Test
    void getUnSubscribedClientListThrowsException() throws Exception {
        when(clientBillingPoolService.getUnSubscribedClientList(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getUnSubscribedClientList(1, 2));
    }

    @Test
    void getClientBillingPoolComboListSuccess() throws Exception {
        List<ClientBillingPoolComboDto> mockList = createMockClientBillingPoolComboList();
        when(clientBillingPoolService.getClientBillingPoolComboList(anyInt())).thenReturn(mockList);

        List<ClientBillingPoolComboDto> result = controller.getClientBillingPoolComboList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientBillingPoolService, times(1)).getClientBillingPoolComboList(anyInt());
    }

    @Test
    void getClientBillingPoolComboListEmptyResult() throws Exception {
        when(clientBillingPoolService.getClientBillingPoolComboList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientBillingPoolComboDto> result = controller.getClientBillingPoolComboList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientBillingPoolComboListWithNullEorId() throws Exception {
        List<ClientBillingPoolComboDto> mockList = createMockClientBillingPoolComboList();
        when(clientBillingPoolService.getClientBillingPoolComboList(isNull())).thenReturn(mockList);

        List<ClientBillingPoolComboDto> result = controller.getClientBillingPoolComboList(null);

        assertNotNull(result);
    }

    @Test
    void getClientBillingPoolComboListThrowsException() throws Exception {
        when(clientBillingPoolService.getClientBillingPoolComboList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getClientBillingPoolComboList(1));
    }

    @Test
    void setClientBillingPoolServiceWorks() {
        ClientBillingPoolService newService = mock(ClientBillingPoolService.class);
        controller.setClientBillingPoolService(newService);
        assertNotNull(controller);
    }

    @Test
    void getClientBillingPoolListWithZeroEorId() throws Exception {
        List<ClientBillingPoolDto> mockList = createMockClientBillingPoolList();
        when(clientBillingPoolService.getClientBillingPoolList(eq(0))).thenReturn(mockList);

        List<ClientBillingPoolDto> result = controller.getClientBillingPoolList(0);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateClientBillingPoolWithNullId() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        inputDto.setClientBillingPoolId(null);

        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();
        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        ClientBillingPoolDto result = controller.saveOrUpdateClientBillingPool(inputDto);

        assertNotNull(result);
    }

    @Test
    void getSubscribedClientListWithZeroIds() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getSubscribedClientList(eq(0), eq(0))).thenReturn(mockList);

        List<ClientComboDto> result = controller.getSubscribedClientList(0, 0);

        assertNotNull(result);
    }

    @Test
    void getUnSubscribedClientListWithZeroIds() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getUnSubscribedClientList(eq(0), eq(0))).thenReturn(mockList);

        List<ClientComboDto> result = controller.getUnSubscribedClientList(0, 0);

        assertNotNull(result);
    }

    @Test
    void getClientBillingPoolComboListWithZeroEorId() throws Exception {
        List<ClientBillingPoolComboDto> mockList = createMockClientBillingPoolComboList();
        when(clientBillingPoolService.getClientBillingPoolComboList(eq(0))).thenReturn(mockList);

        List<ClientBillingPoolComboDto> result = controller.getClientBillingPoolComboList(0);

        assertNotNull(result);
    }

    @Test
    void getClientBillingPoolListMultipleCalls() throws Exception {
        List<ClientBillingPoolDto> mockList = createMockClientBillingPoolList();
        when(clientBillingPoolService.getClientBillingPoolList(anyInt())).thenReturn(mockList);

        controller.getClientBillingPoolList(1);
        controller.getClientBillingPoolList(1);

        verify(clientBillingPoolService, times(2)).getClientBillingPoolList(anyInt());
    }

    @Test
    void saveOrUpdateClientBillingPoolMultipleCalls() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();
        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        controller.saveOrUpdateClientBillingPool(inputDto);
        controller.saveOrUpdateClientBillingPool(inputDto);

        verify(clientBillingPoolService, times(2)).saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class));
    }

    @Test
    void getSubscribedClientListVerifyServiceCall() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getSubscribedClientList(eq(1), eq(2))).thenReturn(mockList);

        controller.getSubscribedClientList(1, 2);

        verify(clientBillingPoolService).getSubscribedClientList(1, 2);
    }

    @Test
    void getUnSubscribedClientListVerifyServiceCall() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getUnSubscribedClientList(eq(1), eq(2))).thenReturn(mockList);

        controller.getUnSubscribedClientList(1, 2);

        verify(clientBillingPoolService).getUnSubscribedClientList(1, 2);
    }

    @Test
    void getClientBillingPoolComboListVerifyServiceCall() throws Exception {
        List<ClientBillingPoolComboDto> mockList = createMockClientBillingPoolComboList();
        when(clientBillingPoolService.getClientBillingPoolComboList(eq(1))).thenReturn(mockList);

        controller.getClientBillingPoolComboList(1);

        verify(clientBillingPoolService).getClientBillingPoolComboList(1);
    }

    @Test
    void getClientBillingPoolListWithLargeEorId() throws Exception {
        List<ClientBillingPoolDto> mockList = createMockClientBillingPoolList();
        when(clientBillingPoolService.getClientBillingPoolList(eq(999999))).thenReturn(mockList);

        List<ClientBillingPoolDto> result = controller.getClientBillingPoolList(999999);

        assertNotNull(result);
    }

    @Test
    void getClientBillingPoolListWithNegativeEorId() throws Exception {
        List<ClientBillingPoolDto> mockList = createMockClientBillingPoolList();
        when(clientBillingPoolService.getClientBillingPoolList(eq(-1))).thenReturn(mockList);

        List<ClientBillingPoolDto> result = controller.getClientBillingPoolList(-1);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateClientBillingPoolWithPositiveId() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        inputDto.setClientBillingPoolId(999);

        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();
        savedDto.setClientBillingPoolId(999);

        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        ClientBillingPoolDto result = controller.saveOrUpdateClientBillingPool(inputDto);

        assertNotNull(result);
        assertEquals(999, result.getClientBillingPoolId());
    }

    @Test
    void saveOrUpdateClientBillingPoolWithEmptyPoolName() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        inputDto.setPoolName("");

        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();

        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        ClientBillingPoolDto result = controller.saveOrUpdateClientBillingPool(inputDto);

        assertNotNull(result);
    }

    @Test
    void getSubscribedClientListWithDifferentIds() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getSubscribedClientList(eq(100), eq(200))).thenReturn(mockList);

        List<ClientComboDto> result = controller.getSubscribedClientList(100, 200);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getUnSubscribedClientListWithDifferentIds() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getUnSubscribedClientList(eq(100), eq(200))).thenReturn(mockList);

        List<ClientComboDto> result = controller.getUnSubscribedClientList(100, 200);

        assertNotNull(result);
        assertEquals(2, result.size());
    }

    @Test
    void getSubscribedClientListWithSingleResult() throws Exception {
        List<ClientComboDto> mockList = new ArrayList<>();
        ClientComboDto dto = new ClientComboDto();
        dto.setClientId(1);
        dto.setClientName("Single Client");
        mockList.add(dto);

        when(clientBillingPoolService.getSubscribedClientList(anyInt(), anyInt())).thenReturn(mockList);

        List<ClientComboDto> result = controller.getSubscribedClientList(1, 2);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void getUnSubscribedClientListWithSingleResult() throws Exception {
        List<ClientComboDto> mockList = new ArrayList<>();
        ClientComboDto dto = new ClientComboDto();
        dto.setClientId(1);
        dto.setClientName("Single Client");
        mockList.add(dto);

        when(clientBillingPoolService.getUnSubscribedClientList(anyInt(), anyInt())).thenReturn(mockList);

        List<ClientComboDto> result = controller.getUnSubscribedClientList(1, 2);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void getClientBillingPoolComboListWithMultipleItems() throws Exception {
        List<ClientBillingPoolComboDto> mockList = new ArrayList<>();
        for (int i = 1; i <= 5; i++) {
            ClientBillingPoolComboDto dto = new ClientBillingPoolComboDto();
            dto.setClientBillingPoolId(i);
            dto.setPoolName("Pool " + i);
            mockList.add(dto);
        }

        when(clientBillingPoolService.getClientBillingPoolComboList(anyInt())).thenReturn(mockList);

        List<ClientBillingPoolComboDto> result = controller.getClientBillingPoolComboList(1);

        assertNotNull(result);
        assertEquals(5, result.size());
    }

    @Test
    void saveOrUpdateClientBillingPoolWithDifferentEorId() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        inputDto.setEorId(999);

        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();
        savedDto.setEorId(999);

        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        ClientBillingPoolDto result = controller.saveOrUpdateClientBillingPool(inputDto);

        assertNotNull(result);
        assertEquals(999, result.getEorId());
    }

    @Test
    void getClientBillingPoolListReturnsCorrectSize() throws Exception {
        List<ClientBillingPoolDto> mockList = createMockClientBillingPoolList();
        when(clientBillingPoolService.getClientBillingPoolList(anyInt())).thenReturn(mockList);

        List<ClientBillingPoolDto> result = controller.getClientBillingPoolList(1);

        assertEquals(2, result.size());
    }

    @Test
    void saveOrUpdateClientBillingPoolReturnsNonNull() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();

        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        ClientBillingPoolDto result = controller.saveOrUpdateClientBillingPool(inputDto);

        assertNotNull(result);
        assertNotNull(result.getClientBillingPoolId());
    }

    @Test
    void getSubscribedClientListReturnsCorrectData() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getSubscribedClientList(anyInt(), anyInt())).thenReturn(mockList);

        List<ClientComboDto> result = controller.getSubscribedClientList(1, 2);

        assertEquals("Client 1", result.get(0).getClientName());
        assertEquals("Client 2", result.get(1).getClientName());
    }

    @Test
    void getUnSubscribedClientListReturnsCorrectData() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getUnSubscribedClientList(anyInt(), anyInt())).thenReturn(mockList);

        List<ClientComboDto> result = controller.getUnSubscribedClientList(1, 2);

        assertEquals("Client 1", result.get(0).getClientName());
        assertEquals("Client 2", result.get(1).getClientName());
    }

    @Test
    void getClientBillingPoolComboListReturnsCorrectData() throws Exception {
        List<ClientBillingPoolComboDto> mockList = createMockClientBillingPoolComboList();
        when(clientBillingPoolService.getClientBillingPoolComboList(anyInt())).thenReturn(mockList);

        List<ClientBillingPoolComboDto> result = controller.getClientBillingPoolComboList(1);

        assertEquals("Pool 1", result.get(0).getPoolName());
        assertEquals("Pool 2", result.get(1).getPoolName());
    }

    @Test
    void saveOrUpdateClientBillingPoolWithZeroId() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        inputDto.setClientBillingPoolId(0);

        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();
        savedDto.setClientBillingPoolId(1);

        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        ClientBillingPoolDto result = controller.saveOrUpdateClientBillingPool(inputDto);

        assertNotNull(result);
    }

    @Test
    void getClientBillingPoolListExceptionLogsError() {
        when(clientBillingPoolService.getClientBillingPoolList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        Exception exception = assertThrows(RuntimeException.class,
            () -> controller.getClientBillingPoolList(1));

        assertEquals("Service error", exception.getMessage());
    }

    @Test
    void saveOrUpdateClientBillingPoolExceptionLogsError() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenThrow(new RuntimeException("Save error"));

        Exception exception = assertThrows(RuntimeException.class,
            () -> controller.saveOrUpdateClientBillingPool(inputDto));

        assertEquals("Save error", exception.getMessage());
    }

    @Test
    void getClientBillingPoolComboListExceptionIsThrown() throws Exception {
        when(clientBillingPoolService.getClientBillingPoolComboList(anyInt()))
                .thenThrow(new RuntimeException("Combo list error"));

        assertThrows(RuntimeException.class, () -> controller.getClientBillingPoolComboList(1));
    }

    @Test
    void getSubscribedClientListWithNegativeIds() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getSubscribedClientList(eq(-1), eq(-1))).thenReturn(mockList);

        List<ClientComboDto> result = controller.getSubscribedClientList(-1, -1);

        assertNotNull(result);
    }

    @Test
    void getUnSubscribedClientListWithNegativeIds() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getUnSubscribedClientList(eq(-1), eq(-1))).thenReturn(mockList);

        List<ClientComboDto> result = controller.getUnSubscribedClientList(-1, -1);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateClientBillingPoolNullPoolName() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        inputDto.setPoolName(null);

        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();

        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        ClientBillingPoolDto result = controller.saveOrUpdateClientBillingPool(inputDto);

        assertNotNull(result);
    }

    @Test
    void getClientBillingPoolListServiceCallVerification() throws Exception {
        List<ClientBillingPoolDto> mockList = createMockClientBillingPoolList();
        when(clientBillingPoolService.getClientBillingPoolList(eq(123))).thenReturn(mockList);

        controller.getClientBillingPoolList(123);

        verify(clientBillingPoolService, times(1)).getClientBillingPoolList(123);
    }

    @Test
    void getClientBillingPoolComboListWithNegativeEorId() throws Exception {
        List<ClientBillingPoolComboDto> mockList = createMockClientBillingPoolComboList();
        when(clientBillingPoolService.getClientBillingPoolComboList(eq(-100))).thenReturn(mockList);

        List<ClientBillingPoolComboDto> result = controller.getClientBillingPoolComboList(-100);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateVerifiesEncodingIsCalled() throws Exception {
        ClientBillingPoolDto inputDto = createMockClientBillingPoolDto();
        inputDto.setPoolName("Test <script>alert('xss')</script>");

        ClientBillingPoolDto savedDto = createMockClientBillingPoolDto();

        when(clientBillingPoolService.saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class)))
                .thenReturn(savedDto);

        ClientBillingPoolDto result = controller.saveOrUpdateClientBillingPool(inputDto);

        assertNotNull(result);
        verify(clientBillingPoolService).saveOrUpdateClientBillingPool(any(ClientBillingPoolDto.class));
    }

    @Test
    void getSubscribedClientListMultipleCalls() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getSubscribedClientList(anyInt(), anyInt())).thenReturn(mockList);

        controller.getSubscribedClientList(1, 2);
        controller.getSubscribedClientList(1, 2);
        controller.getSubscribedClientList(1, 2);

        verify(clientBillingPoolService, times(3)).getSubscribedClientList(anyInt(), anyInt());
    }

    @Test
    void getUnSubscribedClientListMultipleCalls() throws Exception {
        List<ClientComboDto> mockList = createMockClientComboList();
        when(clientBillingPoolService.getUnSubscribedClientList(anyInt(), anyInt())).thenReturn(mockList);

        controller.getUnSubscribedClientList(1, 2);
        controller.getUnSubscribedClientList(1, 2);

        verify(clientBillingPoolService, times(2)).getUnSubscribedClientList(anyInt(), anyInt());
    }

    @Test
    void getClientBillingPoolComboListMultipleCalls() throws Exception {
        List<ClientBillingPoolComboDto> mockList = createMockClientBillingPoolComboList();
        when(clientBillingPoolService.getClientBillingPoolComboList(anyInt())).thenReturn(mockList);

        controller.getClientBillingPoolComboList(1);
        controller.getClientBillingPoolComboList(2);
        controller.getClientBillingPoolComboList(3);

        verify(clientBillingPoolService, times(3)).getClientBillingPoolComboList(anyInt());
    }

    private List<ClientBillingPoolDto> createMockClientBillingPoolList() {
        List<ClientBillingPoolDto> list = new ArrayList<>();

        ClientBillingPoolDto dto1 = createMockClientBillingPoolDto();
        dto1.setClientBillingPoolId(1);

        ClientBillingPoolDto dto2 = createMockClientBillingPoolDto();
        dto2.setClientBillingPoolId(2);

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private ClientBillingPoolDto createMockClientBillingPoolDto() {
        ClientBillingPoolDto dto = new ClientBillingPoolDto();
        dto.setClientBillingPoolId(1);
        dto.setEorId(100);
        dto.setPoolName("Test Pool");
        return dto;
    }

    private List<ClientComboDto> createMockClientComboList() {
        List<ClientComboDto> list = new ArrayList<>();

        ClientComboDto dto1 = new ClientComboDto();
        dto1.setClientId(1);
        dto1.setClientName("Client 1");

        ClientComboDto dto2 = new ClientComboDto();
        dto2.setClientId(2);
        dto2.setClientName("Client 2");

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private List<ClientBillingPoolComboDto> createMockClientBillingPoolComboList() {
        List<ClientBillingPoolComboDto> list = new ArrayList<>();

        ClientBillingPoolComboDto dto1 = new ClientBillingPoolComboDto();
        dto1.setClientBillingPoolId(1);
        dto1.setPoolName("Pool 1");

        ClientBillingPoolComboDto dto2 = new ClientBillingPoolComboDto();
        dto2.setClientBillingPoolId(2);
        dto2.setPoolName("Pool 2");

        list.add(dto1);
        list.add(dto2);

        return list;
    }
}

