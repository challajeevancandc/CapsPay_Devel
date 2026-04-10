package com.capspay.controller.setup;

import com.capspay.dto.combo.ContractUnionScheduleComboDto;
import com.capspay.dto.setup.ContractUnionScheduleDto;
import com.capspay.service.setup.ContractUnionScheduleService;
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
class ContractUnionScheduleControllerTest {

    @Mock
    private ContractUnionScheduleService contractUnionScheduleService;

    @InjectMocks
    private ContractUnionScheduleController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getContractUnionScheduleListSuccess() throws Exception {
        List<ContractUnionScheduleDto> mockList = createMockScheduleList();
        when(contractUnionScheduleService.getContractUnionScheduleList(anyInt()))
                .thenReturn(mockList);

        List<ContractUnionScheduleDto> result = controller.getContractUnionScheduleList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(contractUnionScheduleService, times(1)).getContractUnionScheduleList(anyInt());
    }

    @Test
    void getContractUnionScheduleListEmptyResult() throws Exception {
        when(contractUnionScheduleService.getContractUnionScheduleList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ContractUnionScheduleDto> result = controller.getContractUnionScheduleList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getContractUnionScheduleListThrowsException() throws Exception {
        when(contractUnionScheduleService.getContractUnionScheduleList(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getContractUnionScheduleList(1));
    }

    @Test
    void saveOrUpdateContractUnionScheduleSuccess() throws Exception {
        ContractUnionScheduleDto mockDto = new ContractUnionScheduleDto();
        mockDto.setContractUnionScheduleId(1);
        mockDto.setUpdateCount(1);
        when(contractUnionScheduleService.saveOrUpdateContractUnionSchedule(any(ContractUnionScheduleDto.class)))
                .thenReturn(mockDto);

        ContractUnionScheduleDto result = controller.saveOrUpdateContractUnionSchedule(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getContractUnionScheduleId());
        verify(contractUnionScheduleService, times(1)).saveOrUpdateContractUnionSchedule(any(ContractUnionScheduleDto.class));
    }

    @Test
    void saveOrUpdateContractUnionScheduleAlreadyExists() throws Exception {
        ContractUnionScheduleDto mockDto = new ContractUnionScheduleDto();
        mockDto.setUpdateCount(-1);
        when(contractUnionScheduleService.saveOrUpdateContractUnionSchedule(any(ContractUnionScheduleDto.class)))
                .thenReturn(mockDto);

        ContractUnionScheduleDto result = controller.saveOrUpdateContractUnionSchedule(mockDto);

        assertNotNull(result);
        assertEquals("The contract union schedule already exists - can not add.", result.getMessage());
    }

    @Test
    void saveOrUpdateContractUnionScheduleCannotDelete() throws Exception {
        ContractUnionScheduleDto mockDto = new ContractUnionScheduleDto();
        mockDto.setUpdateCount(-2);
        mockDto.setMessage("");
        when(contractUnionScheduleService.saveOrUpdateContractUnionSchedule(any(ContractUnionScheduleDto.class)))
                .thenReturn(mockDto);

        ContractUnionScheduleDto result = controller.saveOrUpdateContractUnionSchedule(mockDto);

        assertNotNull(result);
        assertEquals("Can not delete-contract union schedule it is assigned to some batch.", result.getMessage());
    }

    @Test
    void saveOrUpdateContractUnionScheduleConcurrencyIssue() throws Exception {
        ContractUnionScheduleDto mockDto = new ContractUnionScheduleDto();
        mockDto.setUpdateCount(-3);
        when(contractUnionScheduleService.saveOrUpdateContractUnionSchedule(any(ContractUnionScheduleDto.class)))
                .thenReturn(mockDto);

        ContractUnionScheduleDto result = controller.saveOrUpdateContractUnionSchedule(mockDto);

        assertNotNull(result);
        assertEquals("Someone updated the record, Please refresh before doing anything.", result.getMessage());
    }

    @Test
    void saveOrUpdateContractUnionScheduleThrowsException() throws Exception {
        ContractUnionScheduleDto mockDto = new ContractUnionScheduleDto();
        when(contractUnionScheduleService.saveOrUpdateContractUnionSchedule(any(ContractUnionScheduleDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateContractUnionSchedule(mockDto));
    }

    @Test
    void getContractUnionScheduleComboListByUnionIdSuccess() throws Exception {
        List<ContractUnionScheduleComboDto> mockList = createMockComboList();
        when(contractUnionScheduleService.getContractUnionScheduleComboListByUnionId(anyInt()))
                .thenReturn(mockList);

        List<ContractUnionScheduleComboDto> result = controller.getContractUnionScheduleComboListByUnionId(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(contractUnionScheduleService, times(1)).getContractUnionScheduleComboListByUnionId(anyInt());
    }

    @Test
    void getContractUnionScheduleComboListByUnionIdEmptyResult() throws Exception {
        when(contractUnionScheduleService.getContractUnionScheduleComboListByUnionId(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ContractUnionScheduleComboDto> result = controller.getContractUnionScheduleComboListByUnionId(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getContractUnionScheduleComboListByUnionIdThrowsException() throws Exception {
        when(contractUnionScheduleService.getContractUnionScheduleComboListByUnionId(anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getContractUnionScheduleComboListByUnionId(1));
    }

    @Test
    void setContractUnionScheduleServiceTest() {
        ContractUnionScheduleService newService = mock(ContractUnionScheduleService.class);
        assertDoesNotThrow(() -> controller.setContractUnionScheduleService(newService));
    }

    private List<ContractUnionScheduleDto> createMockScheduleList() {
        List<ContractUnionScheduleDto> list = new ArrayList<>();
        ContractUnionScheduleDto dto1 = new ContractUnionScheduleDto();
        dto1.setContractUnionScheduleId(1);
        list.add(dto1);

        ContractUnionScheduleDto dto2 = new ContractUnionScheduleDto();
        dto2.setContractUnionScheduleId(2);
        list.add(dto2);

        return list;
    }

    private List<ContractUnionScheduleComboDto> createMockComboList() {
        List<ContractUnionScheduleComboDto> list = new ArrayList<>();
        list.add(new ContractUnionScheduleComboDto());
        list.add(new ContractUnionScheduleComboDto());
        return list;
    }
}
