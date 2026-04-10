package com.capspay.controller.setup;

import com.capspay.dto.setup.ContractWorkLocationDto;
import com.capspay.service.setup.ContractWorkLocationService;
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
class ContractWorkLocationControllerTest {

    @Mock
    private ContractWorkLocationService contractWorkLocationService;

    @InjectMocks
    private ContractWorkLocationController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getContractWorkLocationListSuccess() throws Exception {
        List<ContractWorkLocationDto> mockList = createMockContractWorkLocationList();
        when(contractWorkLocationService.getContractWorkLocationList(anyInt(), anyInt(), anyInt()))
                .thenReturn(mockList);

        List<ContractWorkLocationDto> result = controller.getContractWorkLocationList(1, 0, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(contractWorkLocationService, times(1)).getContractWorkLocationList(anyInt(), anyInt(), anyInt());
    }

    @Test
    void getContractWorkLocationListEmptyResult() throws Exception {
        when(contractWorkLocationService.getContractWorkLocationList(anyInt(), anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ContractWorkLocationDto> result = controller.getContractWorkLocationList(1, 0, 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getContractWorkLocationListThrowsException() throws Exception {
        when(contractWorkLocationService.getContractWorkLocationList(anyInt(), anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getContractWorkLocationList(1, 0, 1));
    }

    @Test
    void saveOrUpdateClientBenefitGroupSuccess() throws Exception {
        ContractWorkLocationDto dto = createMockContractWorkLocationDto();
        when(contractWorkLocationService.saveOrUpdateContractWorkLocation(any(ContractWorkLocationDto.class)))
                .thenReturn(dto);

        ContractWorkLocationDto result = controller.saveOrUpdateClientBenefitGroup(dto);

        assertNotNull(result);
        verify(contractWorkLocationService, times(1)).saveOrUpdateContractWorkLocation(any(ContractWorkLocationDto.class));
    }

    @Test
    void saveOrUpdateClientBenefitGroupThrowsException() throws Exception {
        ContractWorkLocationDto dto = createMockContractWorkLocationDto();
        when(contractWorkLocationService.saveOrUpdateContractWorkLocation(any(ContractWorkLocationDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateClientBenefitGroup(dto));
    }

    @Test
    void deleteContractWorkLocationSuccess() throws Exception {
        List<ContractWorkLocationDto> mockList = createMockContractWorkLocationList();
        when(contractWorkLocationService.deleteContractWorkLocation(anyList()))
                .thenReturn("Success");

        String result = controller.deleteContractWorkLocation(mockList);

        assertNotNull(result);
        verify(contractWorkLocationService, times(1)).deleteContractWorkLocation(anyList());
    }

    @Test
    void deleteContractWorkLocationThrowsException() throws Exception {
        List<ContractWorkLocationDto> mockList = createMockContractWorkLocationList();
        when(contractWorkLocationService.deleteContractWorkLocation(anyList()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.deleteContractWorkLocation(mockList));
    }

    @Test
    void setContractWorkLocationServiceTest() {
        ContractWorkLocationService newService = mock(ContractWorkLocationService.class);
        controller.setContractWorkLocationService(newService);
        assertDoesNotThrow(() -> controller.setContractWorkLocationService(newService));
    }

    @Test
    void getContractWorkLocationListReturnsNull() throws Exception {
        when(contractWorkLocationService.getContractWorkLocationList(anyInt(), anyInt(), anyInt()))
                .thenReturn(null);

        List<ContractWorkLocationDto> result = controller.getContractWorkLocationList(1, 0, 1);

        assertNull(result);
    }

    @Test
    void saveOrUpdateClientBenefitGroupWithNullDto() throws Exception {
        when(contractWorkLocationService.saveOrUpdateContractWorkLocation(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateClientBenefitGroup(null));
    }

    @Test
    void deleteContractWorkLocationWithEmptyList() throws Exception {
        when(contractWorkLocationService.deleteContractWorkLocation(anyList()))
                .thenReturn("No items to delete");

        String result = controller.deleteContractWorkLocation(Collections.emptyList());

        assertNotNull(result);
    }

    private List<ContractWorkLocationDto> createMockContractWorkLocationList() {
        List<ContractWorkLocationDto> list = new ArrayList<>();
        ContractWorkLocationDto dto1 = new ContractWorkLocationDto();
        list.add(dto1);

        ContractWorkLocationDto dto2 = new ContractWorkLocationDto();
        list.add(dto2);

        return list;
    }

    private ContractWorkLocationDto createMockContractWorkLocationDto() {
        ContractWorkLocationDto dto = new ContractWorkLocationDto();
        return dto;
    }
}
