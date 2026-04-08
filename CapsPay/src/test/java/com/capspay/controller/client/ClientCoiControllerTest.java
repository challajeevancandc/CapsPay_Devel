package com.capspay.controller.client;

import com.capspay.dto.client.ClientCoiDto;
import com.capspay.service.client.ClientCoiService;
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
class ClientCoiControllerTest {

    @Mock
    private ClientCoiService clientCoiService;

    @InjectMocks
    private ClientCoiController controller;

    @BeforeEach
    void setUp() {
    }

    // ==================== getClientCOIList Tests ====================

    @Test
    void getClientCOIListSuccess() throws Exception {
        List<ClientCoiDto> mockList = createMockClientCoiList();
        when(clientCoiService.getClientCOIList(anyInt()))
                .thenReturn(mockList);

        List<ClientCoiDto> result = controller.getClientCOIList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(clientCoiService, times(1)).getClientCOIList(1);
    }

    @Test
    void getClientCOIListWithZeroClientId() throws Exception {
        List<ClientCoiDto> mockList = Collections.emptyList();
        when(clientCoiService.getClientCOIList(eq(0)))
                .thenReturn(mockList);

        List<ClientCoiDto> result = controller.getClientCOIList(0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientCOIListEmptyResult() throws Exception {
        when(clientCoiService.getClientCOIList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ClientCoiDto> result = controller.getClientCOIList(1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientCOIListNullResult() throws Exception {
        when(clientCoiService.getClientCOIList(anyInt()))
                .thenReturn(null);

        List<ClientCoiDto> result = controller.getClientCOIList(1);

        assertNull(result);
    }

    @Test
    void getClientCOIListThrowsException() throws Exception {
        when(clientCoiService.getClientCOIList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () ->
                controller.getClientCOIList(1));
    }

    @Test
    void getClientCOIListWithNegativeClientId() throws Exception {
        List<ClientCoiDto> mockList = Collections.emptyList();
        when(clientCoiService.getClientCOIList(eq(-1)))
                .thenReturn(mockList);

        List<ClientCoiDto> result = controller.getClientCOIList(-1);

        assertNotNull(result);
    }

    @Test
    void getClientCOIListWithLargeClientId() throws Exception {
        List<ClientCoiDto> mockList = createMockClientCoiList();
        when(clientCoiService.getClientCOIList(eq(999999)))
                .thenReturn(mockList);

        List<ClientCoiDto> result = controller.getClientCOIList(999999);

        assertNotNull(result);
    }

    @Test
    void getClientCOIListWithMultipleResults() throws Exception {
        List<ClientCoiDto> mockList = new ArrayList<>();
        for (int i = 0; i < 10; i++) {
            ClientCoiDto dto = createMockClientCoiDto();
            dto.setClientCoiId(i);
            mockList.add(dto);
        }
        when(clientCoiService.getClientCOIList(anyInt()))
                .thenReturn(mockList);

        List<ClientCoiDto> result = controller.getClientCOIList(1);

        assertNotNull(result);
        assertEquals(10, result.size());
    }

    @Test
    void getClientCOIListVerifyServiceCall() throws Exception {
        List<ClientCoiDto> mockList = createMockClientCoiList();
        when(clientCoiService.getClientCOIList(anyInt()))
                .thenReturn(mockList);

        controller.getClientCOIList(123);

        verify(clientCoiService).getClientCOIList(123);
    }

    // ==================== saveOrUpdateClientCOI Tests ====================

    @Test
    void saveOrUpdateClientCOISuccess() throws Exception {
        ClientCoiDto inputDto = createMockClientCoiDto();
        ClientCoiDto savedDto = createMockClientCoiDto();
        savedDto.setClientCoiId(1);

        when(clientCoiService.saveOrUpdateClientCOI(any(ClientCoiDto.class)))
                .thenReturn(savedDto);

        ClientCoiDto result = controller.saveOrUpdateClientCOI(inputDto);

        assertNotNull(result);
        assertEquals(1, result.getClientCoiId());
        verify(clientCoiService, times(1)).saveOrUpdateClientCOI(any(ClientCoiDto.class));
    }

    @Test
    void saveOrUpdateClientCOIWithNewRecord() throws Exception {
        ClientCoiDto inputDto = createMockClientCoiDto();
        inputDto.setClientCoiId(null);

        when(clientCoiService.saveOrUpdateClientCOI(any(ClientCoiDto.class)))
                .thenReturn(inputDto);

        ClientCoiDto result = controller.saveOrUpdateClientCOI(inputDto);

        assertNotNull(result);
        verify(clientCoiService).saveOrUpdateClientCOI(any(ClientCoiDto.class));
    }

    @Test
    void saveOrUpdateClientCOIWithExistingRecord() throws Exception {
        ClientCoiDto inputDto = createMockClientCoiDto();
        inputDto.setClientCoiId(100);

        when(clientCoiService.saveOrUpdateClientCOI(any(ClientCoiDto.class)))
                .thenReturn(inputDto);

        ClientCoiDto result = controller.saveOrUpdateClientCOI(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getClientCoiId());
    }

    @Test
    void saveOrUpdateClientCOIThrowsException() throws Exception {
        ClientCoiDto inputDto = createMockClientCoiDto();
        when(clientCoiService.saveOrUpdateClientCOI(any(ClientCoiDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateClientCOI(inputDto));
    }

    @Test
    void saveOrUpdateClientCOIWithNullValues() throws Exception {
        ClientCoiDto inputDto = new ClientCoiDto();
        when(clientCoiService.saveOrUpdateClientCOI(any(ClientCoiDto.class)))
                .thenReturn(inputDto);

        ClientCoiDto result = controller.saveOrUpdateClientCOI(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateClientCOIVerifyEncoding() throws Exception {
        ClientCoiDto inputDto = createMockClientCoiDto();
        when(clientCoiService.saveOrUpdateClientCOI(any(ClientCoiDto.class)))
                .thenReturn(inputDto);

        controller.saveOrUpdateClientCOI(inputDto);

        verify(clientCoiService).saveOrUpdateClientCOI(any(ClientCoiDto.class));
    }

    @Test
    void saveOrUpdateClientCOIWithSpecialCharacters() throws Exception {
        ClientCoiDto inputDto = createMockClientCoiDto();
        inputDto.setPolicyHolderBroker("<script>alert('xss')</script>");

        when(clientCoiService.saveOrUpdateClientCOI(any(ClientCoiDto.class)))
                .thenReturn(inputDto);

        ClientCoiDto result = controller.saveOrUpdateClientCOI(inputDto);

        assertNotNull(result);
    }

    // ==================== Setter Tests ====================

    @Test
    void setClientCoiServiceTest() {
        ClientCoiService newService = mock(ClientCoiService.class);
        controller.setClientCoiService(newService);
        assertDoesNotThrow(() -> controller.setClientCoiService(newService));
    }

    // ==================== Additional Edge Case Tests ====================

    @Test
    void getClientCOIListWithNullClientId() throws Exception {
        List<ClientCoiDto> mockList = createMockClientCoiList();
        when(clientCoiService.getClientCOIList(isNull()))
                .thenReturn(mockList);

        List<ClientCoiDto> result = controller.getClientCOIList(null);

        assertNotNull(result);
    }

    @Test
    void getClientCOIListWithVeryLargeDataset() throws Exception {
        List<ClientCoiDto> mockList = new ArrayList<>();
        for (int i = 0; i < 1500; i++) {
            ClientCoiDto dto = createMockClientCoiDto();
            dto.setClientCoiId(i);
            mockList.add(dto);
        }
        when(clientCoiService.getClientCOIList(anyInt()))
                .thenReturn(mockList);

        List<ClientCoiDto> result = controller.getClientCOIList(1);

        assertNotNull(result);
        assertEquals(1500, result.size());
    }

    @Test
    void saveOrUpdateClientCOIWithEmptyCoiName() throws Exception {
        ClientCoiDto inputDto = createMockClientCoiDto();
        inputDto.setPolicyHolderBroker("");

        when(clientCoiService.saveOrUpdateClientCOI(any(ClientCoiDto.class)))
                .thenReturn(inputDto);

        ClientCoiDto result = controller.saveOrUpdateClientCOI(inputDto);

        assertNotNull(result);
        assertEquals("", result.getPolicyHolderBroker());
    }

    @Test
    void saveOrUpdateClientCOIWithVeryLongCoiName() throws Exception {
        ClientCoiDto inputDto = createMockClientCoiDto();
        String longName = repeatString("COI", 200);
        inputDto.setPolicyHolderBroker(longName);

        when(clientCoiService.saveOrUpdateClientCOI(any(ClientCoiDto.class)))
                .thenReturn(inputDto);

        ClientCoiDto result = controller.saveOrUpdateClientCOI(inputDto);

        assertNotNull(result);
        assertEquals(600, result.getPolicyHolderBroker().length());
    }

    @Test
    void getClientCOIListMultipleSequentialCalls() throws Exception {
        List<ClientCoiDto> mockList = createMockClientCoiList();
        when(clientCoiService.getClientCOIList(eq(1)))
                .thenReturn(mockList);

        controller.getClientCOIList(1);
        controller.getClientCOIList(1);
        controller.getClientCOIList(1);
        controller.getClientCOIList(1);

        verify(clientCoiService, times(4)).getClientCOIList(1);
    }

    @Test
    void saveOrUpdateClientCOIWithNullCoiName() throws Exception {
        ClientCoiDto inputDto = createMockClientCoiDto();
        inputDto.setPolicyHolderBroker(null);

        when(clientCoiService.saveOrUpdateClientCOI(any(ClientCoiDto.class)))
                .thenReturn(inputDto);

        ClientCoiDto result = controller.saveOrUpdateClientCOI(inputDto);

        assertNotNull(result);
        assertNull(result.getPolicyHolderBroker());
    }

    @Test
    void saveOrUpdateClientCOIMultipleRecordsInSequence() throws Exception {
        ClientCoiDto inputDto1 = createMockClientCoiDto();
        inputDto1.setClientCoiId(1);
        ClientCoiDto inputDto2 = createMockClientCoiDto();
        inputDto2.setClientCoiId(2);
        ClientCoiDto inputDto3 = createMockClientCoiDto();
        inputDto3.setClientCoiId(3);

        when(clientCoiService.saveOrUpdateClientCOI(any(ClientCoiDto.class)))
                .thenReturn(inputDto1, inputDto2, inputDto3);

        controller.saveOrUpdateClientCOI(inputDto1);
        controller.saveOrUpdateClientCOI(inputDto2);
        controller.saveOrUpdateClientCOI(inputDto3);

        verify(clientCoiService, times(3)).saveOrUpdateClientCOI(any(ClientCoiDto.class));
    }

    @Test
    void getClientCOIListWithMinIntegerClientId() throws Exception {
        List<ClientCoiDto> mockList = Collections.emptyList();
        when(clientCoiService.getClientCOIList(eq(Integer.MIN_VALUE)))
                .thenReturn(mockList);

        List<ClientCoiDto> result = controller.getClientCOIList(Integer.MIN_VALUE);

        assertNotNull(result);
        verify(clientCoiService).getClientCOIList(Integer.MIN_VALUE);
    }

    @Test
    void saveOrUpdateClientCOIServiceThrowsConstraintViolation() throws Exception {
        ClientCoiDto inputDto = createMockClientCoiDto();
        when(clientCoiService.saveOrUpdateClientCOI(any(ClientCoiDto.class)))
                .thenThrow(new RuntimeException("Duplicate COI name"));

        Exception exception = assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateClientCOI(inputDto));

        assertTrue(exception.getMessage().contains("Duplicate"));
    }

    @Test
    void getClientCOIListVerifyServiceInteraction() throws Exception {
        List<ClientCoiDto> mockList = createMockClientCoiList();
        when(clientCoiService.getClientCOIList(anyInt()))
                .thenReturn(mockList);

        controller.getClientCOIList(1);

        verify(clientCoiService, times(1)).getClientCOIList(anyInt());
        verifyNoMoreInteractions(clientCoiService);
    }

    // ==================== Helper Methods ====================

    private List<ClientCoiDto> createMockClientCoiList() {
        List<ClientCoiDto> list = new ArrayList<>();
        list.add(createMockClientCoiDto());

        ClientCoiDto dto2 = createMockClientCoiDto();
        dto2.setClientCoiId(2);
        dto2.setPolicyHolderBroker("COI Test 2");
        list.add(dto2);

        return list;
    }

    private ClientCoiDto createMockClientCoiDto() {
        ClientCoiDto dto = new ClientCoiDto();
        dto.setClientCoiId(1);
        dto.setClientId(100);
        dto.setPolicyHolderBroker("COI Test 1");
        return dto;
    }

    private String repeatString(String s, int times) {
        StringBuilder sb = new StringBuilder(s.length() * Math.max(times, 0));
        for (int i = 0; i < times; i++) sb.append(s);
        return sb.toString();
    }
}

