package com.capspay.controller.setup;

import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;
import com.capspay.dto.setup.ContractUnionScheduleOccupationDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;
import com.capspay.service.setup.ContractUnionScheduleOccupationService;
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
class ContractUnionScheduleOccupationControllerTest {

    @Mock
    private ContractUnionScheduleOccupationService contractUnionScheduleOccupationService;

    @InjectMocks
    private ContractUnionScheduleOccupationController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getContractUnionScheduleOccupationListSuccess() throws Exception {
        List<ContractUnionScheduleOccupationDto> mockList = createMockOccupationList();
        when(contractUnionScheduleOccupationService.getContractUnionScheduleOccupationList(anyInt(), anyInt()))
                .thenReturn(mockList);

        List<ContractUnionScheduleOccupationDto> result = controller.getContractUnionScheduleOccupationList(1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(contractUnionScheduleOccupationService, times(1)).getContractUnionScheduleOccupationList(anyInt(), anyInt());
    }

    @Test
    void getContractUnionScheduleOccupationListEmptyResult() throws Exception {
        when(contractUnionScheduleOccupationService.getContractUnionScheduleOccupationList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ContractUnionScheduleOccupationDto> result = controller.getContractUnionScheduleOccupationList(999, 0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateContractUnionScheduleOccupationSuccess() throws Exception {
        ContractUnionScheduleOccupationDto mockDto = new ContractUnionScheduleOccupationDto();
        mockDto.setContractUnionScheduleOccupationId(1);
        when(contractUnionScheduleOccupationService.saveOrUpdateContractUnionScheduleOccupation(any(ContractUnionScheduleOccupationDto.class)))
                .thenReturn(mockDto);

        ContractUnionScheduleOccupationDto result = controller.saveOrUpdateContractUnionScheduleOccupation(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getContractUnionScheduleOccupationId());
        verify(contractUnionScheduleOccupationService, times(1)).saveOrUpdateContractUnionScheduleOccupation(any(ContractUnionScheduleOccupationDto.class));
    }

    @Test
    void getContractUnionScheduleOccupationComboListByScheduleIdSuccess() throws Exception {
        List<ContractUnionScheduleOccupationComboDto> mockList = createMockComboList();
        when(contractUnionScheduleOccupationService.getContractUnionScheduleOccupationComboListByScheduleId(anyInt()))
                .thenReturn(mockList);

        List<ContractUnionScheduleOccupationComboDto> result = controller.getContractUnionScheduleOccupationComboListByScheduleId(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(contractUnionScheduleOccupationService, times(1)).getContractUnionScheduleOccupationComboListByScheduleId(anyInt());
    }

    @Test
    void getOccupationComboListForTimecardSuccess() throws Exception {
        List<TimecardOccupationComboDto> mockList = createMockTimecardComboList();
        when(contractUnionScheduleOccupationService.getOccupationComboListForTimecard(anyInt(), anyInt(), anyString(), anyInt(), anyString(), anyInt()))
                .thenReturn(mockList);

        List<TimecardOccupationComboDto> result = controller.getOccupationComboListForTimecard(1, 1, "1", 1, "MASTER", 0);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(contractUnionScheduleOccupationService, times(1)).getOccupationComboListForTimecard(anyInt(), anyInt(), anyString(), anyInt(), anyString(), anyInt());
    }

    @Test
    void getContractUnionScheduleOccupationListByColumnsSuccess() throws Exception {
        List<ContractUnionScheduleOccupationDto> mockList = createMockOccupationList();
        when(contractUnionScheduleOccupationService.getContractUnionScheduleOccupationListByColumns(anyString(), anyString()))
                .thenReturn(mockList);

        List<ContractUnionScheduleOccupationDto> result = controller.getContractUnionScheduleOccupationListByColumns("OCC001", "TYPE1");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(contractUnionScheduleOccupationService, times(1)).getContractUnionScheduleOccupationListByColumns(anyString(), anyString());
    }

    @Test
    void deleteContractUnionScheduleOccupationSuccess() throws Exception {
        List<ContractUnionScheduleOccupationDto> mockList = createMockOccupationList();
        when(contractUnionScheduleOccupationService.deleteContractUnionScheduleOccupation(anyList()))
                .thenReturn("Success");

        String result = controller.deleteContractUnionScheduleOccupation(mockList);

        assertNotNull(result);
        assertEquals("Success", result);
        verify(contractUnionScheduleOccupationService, times(1)).deleteContractUnionScheduleOccupation(anyList());
    }

    @Test
    void deleteContractUnionScheduleOccupationThrowsException() throws Exception {
        List<ContractUnionScheduleOccupationDto> mockList = createMockOccupationList();
        when(contractUnionScheduleOccupationService.deleteContractUnionScheduleOccupation(anyList()))
                .thenThrow(new RuntimeException("Delete failed"));

        assertThrows(RuntimeException.class, () -> controller.deleteContractUnionScheduleOccupation(mockList));
    }

    @Test
    void setContractUnionScheduleOccupationServiceTest() {
        ContractUnionScheduleOccupationService newService = mock(ContractUnionScheduleOccupationService.class);
        assertDoesNotThrow(() -> controller.setContractUnionScheduleOccupationService(newService));
    }

    private List<ContractUnionScheduleOccupationDto> createMockOccupationList() {
        List<ContractUnionScheduleOccupationDto> list = new ArrayList<>();
        ContractUnionScheduleOccupationDto dto1 = new ContractUnionScheduleOccupationDto();
        dto1.setContractUnionScheduleOccupationId(1);
        list.add(dto1);

        ContractUnionScheduleOccupationDto dto2 = new ContractUnionScheduleOccupationDto();
        dto2.setContractUnionScheduleOccupationId(2);
        list.add(dto2);

        return list;
    }

    private List<ContractUnionScheduleOccupationComboDto> createMockComboList() {
        List<ContractUnionScheduleOccupationComboDto> list = new ArrayList<>();
        list.add(new ContractUnionScheduleOccupationComboDto());
        list.add(new ContractUnionScheduleOccupationComboDto());
        return list;
    }

    private List<TimecardOccupationComboDto> createMockTimecardComboList() {
        List<TimecardOccupationComboDto> list = new ArrayList<>();
        list.add(new TimecardOccupationComboDto());
        list.add(new TimecardOccupationComboDto());
        return list;
    }
}
