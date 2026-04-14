package com.capspay.controller.setup;

import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.setup.ContractDto;
import com.capspay.service.setup.ContractService;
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
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ContractControllerTest {

    @Mock
    private ContractService contractService;

    @InjectMocks
    private ContractController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getContractsListSuccess() throws Exception {
        List<ContractDto> mockList = new ArrayList<>();
        mockList.add(new ContractDto());
        mockList.add(new ContractDto());
        when(contractService.getContractsList())
                .thenReturn(mockList);

        List<ContractDto> result = controller.getContractsList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(contractService, times(1)).getContractsList();
    }

    @Test
    void getContractsListEmptyResult() throws Exception {
        when(contractService.getContractsList())
                .thenReturn(Collections.emptyList());

        List<ContractDto> result = controller.getContractsList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getContractsListThrowsException() throws Exception {
        when(contractService.getContractsList())
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.getContractsList());
    }

    @Test
    void saveOrUpdateContractSuccess() throws Exception {
        ContractDto mockDto = new ContractDto();
        mockDto.setContractId(1);
        mockDto.setUpdateCount(1);
        mockDto.setDescription("Test Description");
        mockDto.setScaleNotes("Notes");
        mockDto.setRuleNotes("Rules");
        mockDto.setFringeNotes("Fringe");

        when(contractService.saveOrUpdateContract(any(ContractDto.class)))
                .thenReturn(mockDto);

        ContractDto result = controller.saveOrUpdateContract(mockDto);

        assertNotNull(result);
        assertEquals(1, result.getContractId());
        assertEquals("", result.getMessage());
        verify(contractService, times(1)).saveOrUpdateContract(any(ContractDto.class));
    }

    @Test
    void saveOrUpdateContractAlreadyExists() throws Exception {
        ContractDto mockDto = new ContractDto();
        mockDto.setContractId(1);
        mockDto.setUpdateCount(-1);
        mockDto.setDescription("");
        mockDto.setScaleNotes("");
        mockDto.setRuleNotes("");
        mockDto.setFringeNotes("");

        when(contractService.saveOrUpdateContract(any(ContractDto.class)))
                .thenReturn(mockDto);

        ContractDto result = controller.saveOrUpdateContract(mockDto);

        assertNotNull(result);
        assertEquals("The contract already exists in the contract list - can not add.", result.getMessage());
    }

    @Test
    void saveOrUpdateContractCannotDelete() throws Exception {
        ContractDto mockDto = new ContractDto();
        mockDto.setContractId(1);
        mockDto.setUpdateCount(-2);
        mockDto.setDescription("");
        mockDto.setScaleNotes("");
        mockDto.setRuleNotes("");
        mockDto.setFringeNotes("");

        when(contractService.saveOrUpdateContract(any(ContractDto.class)))
                .thenReturn(mockDto);

        ContractDto result = controller.saveOrUpdateContract(mockDto);

        assertNotNull(result);
        assertEquals("Can not delete contract- it is assigned to some employee.", result.getMessage());
    }

    @Test
    void saveOrUpdateContractConcurrencyIssue() throws Exception {
        ContractDto mockDto = new ContractDto();
        mockDto.setContractId(1);
        mockDto.setUpdateCount(-3);
        mockDto.setDescription("");
        mockDto.setScaleNotes("");
        mockDto.setRuleNotes("");
        mockDto.setFringeNotes("");

        when(contractService.saveOrUpdateContract(any(ContractDto.class)))
                .thenReturn(mockDto);

        ContractDto result = controller.saveOrUpdateContract(mockDto);

        assertNotNull(result);
        assertEquals("Someone updated the record, Please refresh before doing anything.", result.getMessage());
    }

    @Test
    void getContractComboListSuccess() throws Exception {
        List<ContractComboDto> mockList = new ArrayList<>();
        mockList.add(new ContractComboDto());
        mockList.add(new ContractComboDto());
        when(contractService.getContractComboList())
                .thenReturn(mockList);

        List<ContractComboDto> result = controller.getContractComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(contractService, times(1)).getContractComboList();
    }

    @Test
    void getContractComboListEmptyResult() throws Exception {
        when(contractService.getContractComboList())
                .thenReturn(Collections.emptyList());

        List<ContractComboDto> result = controller.getContractComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }
}

