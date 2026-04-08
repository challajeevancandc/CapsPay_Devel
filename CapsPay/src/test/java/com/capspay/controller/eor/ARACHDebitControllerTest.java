package com.capspay.controller.eor;

import com.capspay.dto.eor.ARACHDebitsDto;
import com.capspay.service.eor.ARACHDebitService;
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
class ARACHDebitControllerTest {

    @Mock
    private ARACHDebitService arachDebitService;

    @InjectMocks
    private ARACHDebitController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getARACHDebitInvoiceListSuccess() throws Exception {
        List<ARACHDebitsDto> mockList = createMockARACHDebitsList();
        when(arachDebitService.getARACHDebitInvoiceList(anyInt(), anyInt(), anyString(), anyString(),
                anyString(), anyString(), anyString(), anyString(), anyString(), anyString(), anyString(),
                anyInt(), anyInt(), anyInt(), anyLong()))
                .thenReturn(mockList);

        List<ARACHDebitsDto> result = controller.getARACHDebitInvoiceList(1, 1, "1", "10",
                "1000", "2000", "2024-01-01", "2024-12-31", "2024-01-01", "2024-12-31",
                "NET30", 0, 0, 1, 1L);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(arachDebitService, times(1)).getARACHDebitInvoiceList(anyInt(), anyInt(), anyString(),
                anyString(), anyString(), anyString(), anyString(), anyString(), anyString(), anyString(),
                anyString(), anyInt(), anyInt(), anyInt(), anyLong());
    }

    @Test
    void getARACHDebitInvoiceListEmptyResult() throws Exception {
        when(arachDebitService.getARACHDebitInvoiceList(anyInt(), anyInt(), anyString(), anyString(),
                anyString(), anyString(), anyString(), anyString(), anyString(), anyString(), anyString(),
                anyInt(), anyInt(), anyInt(), anyLong()))
                .thenReturn(Collections.emptyList());

        List<ARACHDebitsDto> result = controller.getARACHDebitInvoiceList(1, 1, "1", "10",
                "1000", "2000", "2024-01-01", "2024-12-31", "2024-01-01", "2024-12-31",
                "NET30", 0, 0, 1, 1L);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getARACHDebitInvoiceListThrowsException() throws Exception {
        when(arachDebitService.getARACHDebitInvoiceList(anyInt(), anyInt(), anyString(), anyString(),
                anyString(), anyString(), anyString(), anyString(), anyString(), anyString(), anyString(),
                anyInt(), anyInt(), anyInt(), anyLong()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getARACHDebitInvoiceList(1, 1, "1", "10",
                "1000", "2000", "2024-01-01", "2024-12-31", "2024-01-01", "2024-12-31",
                "NET30", 0, 0, 1, 1L));
    }

    @Test
    void setArachDebitServiceTest() {
        ARACHDebitService newService = mock(ARACHDebitService.class);
        controller.setArachDebitService(newService);
        assertDoesNotThrow(() -> controller.setArachDebitService(newService));
    }

    private List<ARACHDebitsDto> createMockARACHDebitsList() {
        List<ARACHDebitsDto> list = new ArrayList<>();
        list.add(new ARACHDebitsDto());
        list.add(new ARACHDebitsDto());
        return list;
    }
}
