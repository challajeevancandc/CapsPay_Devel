package com.capspay.controller.setup;

import com.capspay.dto.setup.ContractHireLocationDto;
import com.capspay.service.setup.ContractHireLocationService;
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
class ContractHireLocationControllerTest {

    @Mock
    private ContractHireLocationService contractHireLocationService;

    @InjectMocks
    private ContractHireLocationController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getContractHireLocationsListSuccess() throws Exception {
        List<ContractHireLocationDto> mockList = createMockContractHireLocationList();
        when(contractHireLocationService.getContractHireLocationsList(anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<ContractHireLocationDto> result = controller.getContractHireLocationsList(1, 0, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(contractHireLocationService, times(1)).getContractHireLocationsList(anyInt(), anyInt(), anyInt());
    }

    @Test
    void getContractHireLocationsListEmptyResult() throws Exception {
        when(contractHireLocationService.getContractHireLocationsList(anyInt(), anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ContractHireLocationDto> result = controller.getContractHireLocationsList(1, 0, 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getContractHireLocationsListThrowsException() throws Exception {
        when(contractHireLocationService.getContractHireLocationsList(anyInt(), anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getContractHireLocationsList(1, 0, 1));
    }

    @Test
    void saveOrUpdateContractHireLocationSuccess() throws Exception {
        ContractHireLocationDto dto = createMockContractHireLocationDto();
        when(contractHireLocationService.saveOrUpdateContractHireLocation(any(ContractHireLocationDto.class)))
                .thenReturn(dto);

        ContractHireLocationDto result = controller.saveOrUpdateContractHireLocation(dto);

        assertNotNull(result);
        verify(contractHireLocationService, times(1)).saveOrUpdateContractHireLocation(any(ContractHireLocationDto.class));
    }

    @Test
    void saveOrUpdateContractHireLocationThrowsException() throws Exception {
        ContractHireLocationDto dto = createMockContractHireLocationDto();
        when(contractHireLocationService.saveOrUpdateContractHireLocation(any(ContractHireLocationDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateContractHireLocation(dto));
    }

    @Test
    void deleteContractHireLocationSuccess() throws Exception {
        List<ContractHireLocationDto> mockList = createMockContractHireLocationList();
        when(contractHireLocationService.deleteContractHireLocation(anyList()))
                .thenReturn("Success");

        String result = controller.deleteContractHireLocation(mockList);

        assertNotNull(result);
        verify(contractHireLocationService, times(1)).deleteContractHireLocation(anyList());
    }

    @Test
    void deleteContractHireLocationThrowsException() throws Exception {
        List<ContractHireLocationDto> mockList = createMockContractHireLocationList();
        when(contractHireLocationService.deleteContractHireLocation(anyList()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.deleteContractHireLocation(mockList));
    }

    @Test
    void setContractHireLocationServiceTest() {
        ContractHireLocationService newService = mock(ContractHireLocationService.class);
        controller.setContractHireLocationService(newService);
        assertDoesNotThrow(() -> controller.setContractHireLocationService(newService));
    }

    @Test
    void getContractHireLocationsListReturnsNull() throws Exception {
        when(contractHireLocationService.getContractHireLocationsList(anyInt(), anyInt(), anyInt()))
                .thenReturn(null);

        List<ContractHireLocationDto> result = controller.getContractHireLocationsList(1, 0, 1);

        assertNull(result);
    }

    @Test
    void saveOrUpdateContractHireLocationWithNullDto() throws Exception {
        when(contractHireLocationService.saveOrUpdateContractHireLocation(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateContractHireLocation(null));
    }

    @Test
    void deleteContractHireLocationWithEmptyList() throws Exception {
        when(contractHireLocationService.deleteContractHireLocation(anyList()))
                .thenReturn("No items to delete");

        String result = controller.deleteContractHireLocation(Collections.emptyList());

        assertNotNull(result);
    }

    private List<ContractHireLocationDto> createMockContractHireLocationList() {
        List<ContractHireLocationDto> list = new ArrayList<>();
        ContractHireLocationDto dto1 = new ContractHireLocationDto();
        list.add(dto1);

        ContractHireLocationDto dto2 = new ContractHireLocationDto();
        list.add(dto2);

        return list;
    }

    private ContractHireLocationDto createMockContractHireLocationDto() {
        ContractHireLocationDto dto = new ContractHireLocationDto();
        return dto;
    }
}
