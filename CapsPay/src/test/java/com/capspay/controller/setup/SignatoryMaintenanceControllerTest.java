package com.capspay.controller.setup;

import com.capspay.dto.setup.SignatoryMaintenanceDto;
import com.capspay.service.setup.SignatoryMaintenanceService;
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
class SignatoryMaintenanceControllerTest {

    @Mock
    private SignatoryMaintenanceService signatoryMaintenanceService;

    @InjectMocks
    private SignatoryMaintenanceController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getSignatoryMaintenanceListSuccess() throws Exception {
        Integer eorId = 1;
        List<SignatoryMaintenanceDto> mockList = createMockSignatoryMaintenanceList();
        when(signatoryMaintenanceService.getSignatoryMaintenanceList(eorId))
                .thenReturn(mockList);

        List<SignatoryMaintenanceDto> result = controller.getSignatoryMaintenanceList(eorId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(signatoryMaintenanceService, times(1)).getSignatoryMaintenanceList(eorId);
    }

    @Test
    void getSignatoryMaintenanceListEmptyResult() throws Exception {
        Integer eorId = 1;
        when(signatoryMaintenanceService.getSignatoryMaintenanceList(eorId))
                .thenReturn(Collections.emptyList());

        List<SignatoryMaintenanceDto> result = controller.getSignatoryMaintenanceList(eorId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getSignatoryMaintenanceListThrowsException() throws Exception {
        Integer eorId = 1;
        when(signatoryMaintenanceService.getSignatoryMaintenanceList(eorId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getSignatoryMaintenanceList(eorId));
    }

    @Test
    void saveOrUpdateSignatoryMaintenanceSuccess() throws Exception {
        SignatoryMaintenanceDto dto = createMockSignatoryMaintenanceDto();
        when(signatoryMaintenanceService.saveOrUpdateSignatoryMaintenance(any(SignatoryMaintenanceDto.class)))
                .thenReturn(dto);

        SignatoryMaintenanceDto result = controller.saveOrUpdateSignatoryMaintenance(dto);

        assertNotNull(result);
        assertTrue(result.getSuccess());
        verify(signatoryMaintenanceService, times(1)).saveOrUpdateSignatoryMaintenance(any(SignatoryMaintenanceDto.class));
    }

    @Test
    void saveOrUpdateSignatoryMaintenanceThrowsException() throws Exception {
        SignatoryMaintenanceDto dto = createMockSignatoryMaintenanceDto();
        when(signatoryMaintenanceService.saveOrUpdateSignatoryMaintenance(any(SignatoryMaintenanceDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateSignatoryMaintenance(dto));
    }

    @Test
    void setSignatoryMaintenanceServiceTest() {
        SignatoryMaintenanceService newService = mock(SignatoryMaintenanceService.class);
        controller.setSignatoryMaintenanceService(newService);
        assertDoesNotThrow(() -> controller.setSignatoryMaintenanceService(newService));
    }

    @Test
    void getSignatoryMaintenanceListWithNullEorId() throws Exception {
        List<SignatoryMaintenanceDto> mockList = createMockSignatoryMaintenanceList();
        when(signatoryMaintenanceService.getSignatoryMaintenanceList(null))
                .thenReturn(mockList);

        List<SignatoryMaintenanceDto> result = controller.getSignatoryMaintenanceList(null);

        assertNotNull(result);
    }

    @Test
    void getSignatoryMaintenanceListReturnsNull() throws Exception {
        Integer eorId = 1;
        when(signatoryMaintenanceService.getSignatoryMaintenanceList(eorId))
                .thenReturn(null);

        List<SignatoryMaintenanceDto> result = controller.getSignatoryMaintenanceList(eorId);

        assertNull(result);
    }

    @Test
    void getSignatoryMaintenanceListMultipleCalls() throws Exception {
        Integer eorId = 1;
        List<SignatoryMaintenanceDto> mockList = createMockSignatoryMaintenanceList();
        when(signatoryMaintenanceService.getSignatoryMaintenanceList(eorId))
                .thenReturn(mockList);

        controller.getSignatoryMaintenanceList(eorId);
        controller.getSignatoryMaintenanceList(eorId);

        verify(signatoryMaintenanceService, times(2)).getSignatoryMaintenanceList(eorId);
    }

    @Test
    void saveOrUpdateSignatoryMaintenanceMultipleCalls() throws Exception {
        SignatoryMaintenanceDto dto = createMockSignatoryMaintenanceDto();
        when(signatoryMaintenanceService.saveOrUpdateSignatoryMaintenance(any(SignatoryMaintenanceDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateSignatoryMaintenance(dto);
        controller.saveOrUpdateSignatoryMaintenance(dto);

        verify(signatoryMaintenanceService, times(2)).saveOrUpdateSignatoryMaintenance(any(SignatoryMaintenanceDto.class));
    }

    @Test
    void setSignatoryMaintenanceServiceWithNull() {
        assertDoesNotThrow(() -> controller.setSignatoryMaintenanceService(null));
    }

    @Test
    void getSignatoryMaintenanceListThrowsNullPointerException() throws Exception {
        Integer eorId = 1;
        when(signatoryMaintenanceService.getSignatoryMaintenanceList(eorId))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getSignatoryMaintenanceList(eorId));
    }

    @Test
    void saveOrUpdateSignatoryMaintenanceThrowsNullPointerException() throws Exception {
        SignatoryMaintenanceDto dto = createMockSignatoryMaintenanceDto();
        when(signatoryMaintenanceService.saveOrUpdateSignatoryMaintenance(any(SignatoryMaintenanceDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateSignatoryMaintenance(dto));
    }

    @Test
    void getSignatoryMaintenanceListWithSingleItem() throws Exception {
        Integer eorId = 1;
        List<SignatoryMaintenanceDto> singleList = new ArrayList<>();
        SignatoryMaintenanceDto dto = new SignatoryMaintenanceDto();
        singleList.add(dto);

        when(signatoryMaintenanceService.getSignatoryMaintenanceList(eorId))
                .thenReturn(singleList);

        List<SignatoryMaintenanceDto> result = controller.getSignatoryMaintenanceList(eorId);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateSignatoryMaintenanceReturnsNull() throws Exception {
        SignatoryMaintenanceDto dto = createMockSignatoryMaintenanceDto();
        when(signatoryMaintenanceService.saveOrUpdateSignatoryMaintenance(any(SignatoryMaintenanceDto.class)))
                .thenReturn(null);

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateSignatoryMaintenance(dto));
    }

    @Test
    void getSignatoryMaintenanceListWithZeroEorId() throws Exception {
        Integer eorId = 0;
        List<SignatoryMaintenanceDto> mockList = createMockSignatoryMaintenanceList();
        when(signatoryMaintenanceService.getSignatoryMaintenanceList(eorId))
                .thenReturn(mockList);

        List<SignatoryMaintenanceDto> result = controller.getSignatoryMaintenanceList(eorId);

        assertNotNull(result);
    }

    @Test
    void getSignatoryMaintenanceListWithNegativeEorId() throws Exception {
        Integer eorId = -1;
        when(signatoryMaintenanceService.getSignatoryMaintenanceList(eorId))
                .thenReturn(Collections.emptyList());

        List<SignatoryMaintenanceDto> result = controller.getSignatoryMaintenanceList(eorId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateSignatoryMaintenanceWithNullDto() throws Exception {
        when(signatoryMaintenanceService.saveOrUpdateSignatoryMaintenance(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateSignatoryMaintenance(null));
    }

    @Test
    void getSignatoryMaintenanceListThrowsIllegalArgumentException() throws Exception {
        Integer eorId = 1;
        when(signatoryMaintenanceService.getSignatoryMaintenanceList(eorId))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getSignatoryMaintenanceList(eorId));
    }

    @Test
    void getSignatoryMaintenanceListWithLargeResultSet() throws Exception {
        Integer eorId = 1;
        List<SignatoryMaintenanceDto> largeList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            SignatoryMaintenanceDto dto = new SignatoryMaintenanceDto();
            largeList.add(dto);
        }

        when(signatoryMaintenanceService.getSignatoryMaintenanceList(eorId))
                .thenReturn(largeList);

        List<SignatoryMaintenanceDto> result = controller.getSignatoryMaintenanceList(eorId);

        assertNotNull(result);
        assertEquals(100, result.size());
    }

    @Test
    void saveOrUpdateSignatoryMaintenanceSetsSuccessFlag() throws Exception {
        SignatoryMaintenanceDto dto = createMockSignatoryMaintenanceDto();
        dto.setSuccess(false);
        when(signatoryMaintenanceService.saveOrUpdateSignatoryMaintenance(any(SignatoryMaintenanceDto.class)))
                .thenReturn(dto);

        SignatoryMaintenanceDto result = controller.saveOrUpdateSignatoryMaintenance(dto);

        assertNotNull(result);
        assertTrue(result.getSuccess());
    }

    private List<SignatoryMaintenanceDto> createMockSignatoryMaintenanceList() {
        List<SignatoryMaintenanceDto> list = new ArrayList<>();
        SignatoryMaintenanceDto dto1 = new SignatoryMaintenanceDto();
        list.add(dto1);

        SignatoryMaintenanceDto dto2 = new SignatoryMaintenanceDto();
        list.add(dto2);

        return list;
    }

    private SignatoryMaintenanceDto createMockSignatoryMaintenanceDto() {
        SignatoryMaintenanceDto dto = new SignatoryMaintenanceDto();
        return dto;
    }
}
