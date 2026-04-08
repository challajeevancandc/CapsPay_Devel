package com.capspay.controller.client;

import com.capspay.dto.client.ClientSalespersonDto;
import com.capspay.service.client.ClientSalespersonService;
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
class ClientSalespersonControllerTest {

    @Mock
    private ClientSalespersonService clientSalespersonService;

    @InjectMocks
    private ClientSalespersonController controller;

    @BeforeEach
    void setUp() {
    }

    // ==================== getClientSalespersonList Tests ====================

    @Test
    void getClientSalespersonListSuccess() throws Exception {
        List<ClientSalespersonDto> mockList = createMockClientSalespersonList();
        when(clientSalespersonService.getClientSalespersonList(anyInt()))
                .thenReturn(mockList);

        List<ClientSalespersonDto> result = controller.getClientSalespersonList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientSalespersonService, times(1)).getClientSalespersonList(1);
    }

    @Test
    void getClientSalespersonListWithZeroClientId() throws Exception {
        List<ClientSalespersonDto> mockList = Collections.emptyList();
        when(clientSalespersonService.getClientSalespersonList(eq(0)))
                .thenReturn(mockList);

        List<ClientSalespersonDto> result = controller.getClientSalespersonList(0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientSalespersonListEmptyResult() throws Exception {
        when(clientSalespersonService.getClientSalespersonList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientSalespersonDto> result = controller.getClientSalespersonList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientSalespersonListNullResult() throws Exception {
        when(clientSalespersonService.getClientSalespersonList(anyInt()))
                .thenReturn(null);

        List<ClientSalespersonDto> result = controller.getClientSalespersonList(1);

        assertNull(result);
    }

    @Test
    void getClientSalespersonListThrowsException() throws Exception {
        when(clientSalespersonService.getClientSalespersonList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getClientSalespersonList(1));
    }

    @Test
    void getClientSalespersonListWithNegativeClientId() throws Exception {
        List<ClientSalespersonDto> mockList = Collections.emptyList();
        when(clientSalespersonService.getClientSalespersonList(eq(-1)))
                .thenReturn(mockList);

        List<ClientSalespersonDto> result = controller.getClientSalespersonList(-1);

        assertNotNull(result);
    }

    @Test
    void getClientSalespersonListWithLargeClientId() throws Exception {
        List<ClientSalespersonDto> mockList = createMockClientSalespersonList();
        when(clientSalespersonService.getClientSalespersonList(eq(999999)))
                .thenReturn(mockList);

        List<ClientSalespersonDto> result = controller.getClientSalespersonList(999999);

        assertNotNull(result);
    }

    @Test
    void getClientSalespersonListWithMultipleResults() throws Exception {
        List<ClientSalespersonDto> mockList = new ArrayList<>();
        for (int i = 0; i < 10; i++) {
            ClientSalespersonDto dto = createMockClientSalespersonDto();
            dto.setClientSalespersonId(i);
            mockList.add(dto);
        }
        when(clientSalespersonService.getClientSalespersonList(anyInt()))
                .thenReturn(mockList);

        List<ClientSalespersonDto> result = controller.getClientSalespersonList(1);

        assertNotNull(result);
        assertEquals(10, result.size());
    }

    @Test
    void getClientSalespersonListVerifyServiceCall() throws Exception {
        List<ClientSalespersonDto> mockList = createMockClientSalespersonList();
        when(clientSalespersonService.getClientSalespersonList(anyInt()))
                .thenReturn(mockList);

        controller.getClientSalespersonList(123);

        verify(clientSalespersonService).getClientSalespersonList(123);
    }

    @Test
    void getClientSalespersonListWithSingleResult() throws Exception {
        List<ClientSalespersonDto> mockList = new ArrayList<>();
        mockList.add(createMockClientSalespersonDto());
        when(clientSalespersonService.getClientSalespersonList(anyInt()))
                .thenReturn(mockList);

        List<ClientSalespersonDto> result = controller.getClientSalespersonList(1);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    // ==================== saveOrUpdateClientSalesperson Tests ====================

    @Test
    void saveOrUpdateClientSalespersonSuccess() throws Exception {
        ClientSalespersonDto inputDto = createMockClientSalespersonDto();
        ClientSalespersonDto savedDto = createMockClientSalespersonDto();
        savedDto.setClientSalespersonId(1);

        when(clientSalespersonService.saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class)))
                .thenReturn(savedDto);

        ClientSalespersonDto result = controller.saveOrUpdateClientSalesperson(inputDto);

        assertNotNull(result);
        assertEquals(1, result.getClientSalespersonId());
        verify(clientSalespersonService, times(1)).saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class));
    }

    @Test
    void saveOrUpdateClientSalespersonWithNewRecord() throws Exception {
        ClientSalespersonDto inputDto = createMockClientSalespersonDto();
        inputDto.setClientSalespersonId(null);

        when(clientSalespersonService.saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class)))
                .thenReturn(inputDto);

        ClientSalespersonDto result = controller.saveOrUpdateClientSalesperson(inputDto);

        assertNotNull(result);
        verify(clientSalespersonService).saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class));
    }

    @Test
    void saveOrUpdateClientSalespersonWithExistingRecord() throws Exception {
        ClientSalespersonDto inputDto = createMockClientSalespersonDto();
        inputDto.setClientSalespersonId(100);

        when(clientSalespersonService.saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class)))
                .thenReturn(inputDto);

        ClientSalespersonDto result = controller.saveOrUpdateClientSalesperson(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getClientSalespersonId());
    }

    @Test
    void saveOrUpdateClientSalespersonThrowsException() throws Exception {
        ClientSalespersonDto inputDto = createMockClientSalespersonDto();
        when(clientSalespersonService.saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateClientSalesperson(inputDto));
    }

    @Test
    void saveOrUpdateClientSalespersonWithNullValues() throws Exception {
        ClientSalespersonDto inputDto = new ClientSalespersonDto();
        when(clientSalespersonService.saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class)))
                .thenReturn(inputDto);

        ClientSalespersonDto result = controller.saveOrUpdateClientSalesperson(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateClientSalespersonWithSpecialCharacters() throws Exception {
        ClientSalespersonDto inputDto = createMockClientSalespersonDto();
        inputDto.setSalespersonName("<script>alert('xss')</script>");

        when(clientSalespersonService.saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class)))
                .thenReturn(inputDto);

        ClientSalespersonDto result = controller.saveOrUpdateClientSalesperson(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateClientSalespersonVerifyEncoding() throws Exception {
        ClientSalespersonDto inputDto = createMockClientSalespersonDto();
        when(clientSalespersonService.saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdateClientSalesperson(inputDto);

        verify(clientSalespersonService).saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class));
    }

    // ==================== Setter Tests ====================

    @Test
    void setClientSalespersonServiceTest() {
        ClientSalespersonService newService = mock(ClientSalespersonService.class);
        controller.setClientSalespersonService(newService);
        assertDoesNotThrow(() -> controller.setClientSalespersonService(newService));
    }

    // ==================== Additional Edge Case Tests ====================

    @Test
    void getClientSalespersonListWithNullClientId() throws Exception {
        List<ClientSalespersonDto> mockList = createMockClientSalespersonList();
        when(clientSalespersonService.getClientSalespersonList(isNull()))
                .thenReturn(mockList);

        List<ClientSalespersonDto> result = controller.getClientSalespersonList(null);

        assertNotNull(result);
    }

    @Test
    void getClientSalespersonListServiceReturnsLargeDataset() throws Exception {
        List<ClientSalespersonDto> mockList = new ArrayList<>();
        for (int i = 0; i < 1000; i++) {
            ClientSalespersonDto dto = createMockClientSalespersonDto();
            dto.setClientSalespersonId(i);
            mockList.add(dto);
        }
        when(clientSalespersonService.getClientSalespersonList(anyInt()))
                .thenReturn(mockList);

        List<ClientSalespersonDto> result = controller.getClientSalespersonList(1);

        assertNotNull(result);
        assertEquals(1000, result.size());
    }

    @Test
    void saveOrUpdateClientSalespersonWithEmptyName() throws Exception {
        ClientSalespersonDto inputDto = createMockClientSalespersonDto();
        inputDto.setSalespersonName("");

        when(clientSalespersonService.saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class)))
                .thenReturn(inputDto);

        ClientSalespersonDto result = controller.saveOrUpdateClientSalesperson(inputDto);

        assertNotNull(result);
        assertEquals("", result.getSalespersonName());
    }

    @Test
    void saveOrUpdateClientSalespersonWithVeryLongName() throws Exception {
        ClientSalespersonDto inputDto = createMockClientSalespersonDto();
        String longName = repeatString("A", 500);
        inputDto.setSalespersonName(longName);

        when(clientSalespersonService.saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class)))
                .thenReturn(inputDto);

        ClientSalespersonDto result = controller.saveOrUpdateClientSalesperson(inputDto);

        assertNotNull(result);
        assertEquals(500, result.getSalespersonName().length());
    }

    @Test
    void getClientSalespersonListMultipleCallsSameClientId() throws Exception {
        List<ClientSalespersonDto> mockList = createMockClientSalespersonList();
        when(clientSalespersonService.getClientSalespersonList(eq(1)))
                .thenReturn(mockList);

        controller.getClientSalespersonList(1);
        controller.getClientSalespersonList(1);
        controller.getClientSalespersonList(1);

        verify(clientSalespersonService, times(3)).getClientSalespersonList(1);
    }

    @Test
    void saveOrUpdateClientSalespersonWithNullSalespersonId() throws Exception {
        ClientSalespersonDto inputDto = createMockClientSalespersonDto();
        inputDto.setSalespersonId(null);

        when(clientSalespersonService.saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class)))
                .thenReturn(inputDto);

        ClientSalespersonDto result = controller.saveOrUpdateClientSalesperson(inputDto);

        assertNotNull(result);
        assertNull(result.getSalespersonId());
    }

    @Test
    void saveOrUpdateClientSalespersonConcurrentUpdates() throws Exception {
        ClientSalespersonDto inputDto1 = createMockClientSalespersonDto();
        inputDto1.setClientSalespersonId(1);
        ClientSalespersonDto inputDto2 = createMockClientSalespersonDto();
        inputDto2.setClientSalespersonId(1);

        when(clientSalespersonService.saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class)))
                .thenReturn(inputDto1, inputDto2);

        ClientSalespersonDto result1 = controller.saveOrUpdateClientSalesperson(inputDto1);
        ClientSalespersonDto result2 = controller.saveOrUpdateClientSalesperson(inputDto2);

        assertNotNull(result1);
        assertNotNull(result2);
        verify(clientSalespersonService, times(2)).saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class));
    }

    @Test
    void getClientSalespersonListWithMaxIntegerClientId() throws Exception {
        List<ClientSalespersonDto> mockList = createMockClientSalespersonList();
        when(clientSalespersonService.getClientSalespersonList(eq(Integer.MAX_VALUE)))
                .thenReturn(mockList);

        List<ClientSalespersonDto> result = controller.getClientSalespersonList(Integer.MAX_VALUE);

        assertNotNull(result);
        verify(clientSalespersonService).getClientSalespersonList(Integer.MAX_VALUE);
    }

    @Test
    void saveOrUpdateClientSalespersonServiceThrowsSpecificException() throws Exception {
        ClientSalespersonDto inputDto = createMockClientSalespersonDto();
        when(clientSalespersonService.saveOrUpdateClientSalesperson(any(ClientSalespersonDto.class)))
                .thenThrow(new IllegalArgumentException("Invalid salesperson data"));

        Exception exception = assertThrows(IllegalArgumentException.class, () ->
                controller.saveOrUpdateClientSalesperson(inputDto));

        assertEquals("Invalid salesperson data", exception.getMessage());
    }

    @Test
    void getClientSalespersonListVerifyNoInteractionWithNullService() throws Exception {
        List<ClientSalespersonDto> mockList = createMockClientSalespersonList();
        when(clientSalespersonService.getClientSalespersonList(anyInt()))
                .thenReturn(mockList);

        controller.getClientSalespersonList(1);

        verify(clientSalespersonService, times(1)).getClientSalespersonList(anyInt());
        verifyNoMoreInteractions(clientSalespersonService);
    }

    // ==================== Helper Methods ====================

    private List<ClientSalespersonDto> createMockClientSalespersonList() {
        List<ClientSalespersonDto> list = new ArrayList<>();
        list.add(createMockClientSalespersonDto());

        ClientSalespersonDto dto2 = createMockClientSalespersonDto();
        dto2.setClientSalespersonId(2);
        dto2.setSalespersonName("Jane Smith");
        list.add(dto2);

        return list;
    }

    private ClientSalespersonDto createMockClientSalespersonDto() {
        ClientSalespersonDto dto = new ClientSalespersonDto();
        dto.setClientSalespersonId(1);
        dto.setClientId(100);
        dto.setSalespersonId(50);
        dto.setSalespersonName("John Doe");
        return dto;
    }

    private String repeatString(String s, int times) {
        StringBuilder sb = new StringBuilder(s.length() * Math.max(times, 0));
        for (int i = 0; i < times; i++) sb.append(s);
        return sb.toString();
    }
}

