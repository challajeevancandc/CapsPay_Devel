package com.capspay.controller.setup;

import com.capspay.dto.setup.ContractUnionDeductionDto;
import com.capspay.service.setup.ContractUnionDeductionService;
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
class ContractUnionDeductionControllerTest {

    @Mock
    private ContractUnionDeductionService contractUnionDeductionService;

    @InjectMocks
    private ContractUnionDeductionController controller;

    @BeforeEach
    void setUp() {
        controller = new ContractUnionDeductionController();
        controller.setContractUnionDeductionService(contractUnionDeductionService);
    }

    @Test
    void getContractUnionDeductionListSuccess() throws Exception {
        List<ContractUnionDeductionDto> mockList = createMockContractUnionDeductionList();
        when(contractUnionDeductionService.getContractUnionDeductionList(anyInt()))
                .thenReturn(mockList);

        List<ContractUnionDeductionDto> result = controller.getContractUnionDeductionList(1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(contractUnionDeductionService, times(1)).getContractUnionDeductionList(1);
    }

    @Test
    void getContractUnionDeductionListWithNullId() throws Exception {
        List<ContractUnionDeductionDto> mockList = createMockContractUnionDeductionList();
        when(contractUnionDeductionService.getContractUnionDeductionList(isNull()))
                .thenReturn(mockList);

        List<ContractUnionDeductionDto> result = controller.getContractUnionDeductionList(null);

        assertNotNull(result);
        verify(contractUnionDeductionService).getContractUnionDeductionList(isNull());
    }

    @Test
    void getContractUnionDeductionListReturnsEmpty() throws Exception {
        when(contractUnionDeductionService.getContractUnionDeductionList(anyInt()))
                .thenReturn(Collections.emptyList());

        List<ContractUnionDeductionDto> result = controller.getContractUnionDeductionList(999);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getContractUnionDeductionListThrowsException() throws Exception {
        when(contractUnionDeductionService.getContractUnionDeductionList(anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(Exception.class, () ->
                controller.getContractUnionDeductionList(1));
    }

    @Test
    void saveOrUpdateContractUnionDeductionSuccess() throws Exception {
        ContractUnionDeductionDto inputDto = createMockContractUnionDeductionDto();
        ContractUnionDeductionDto savedDto = createMockContractUnionDeductionDto();
        savedDto.setContractUnionDeductionId(1);

        when(contractUnionDeductionService.saveOrUpdateContractUnionDeduction(any(ContractUnionDeductionDto.class)))
                .thenReturn(savedDto);

        ContractUnionDeductionDto result = controller.saveOrUpdateContractUnionDeduction(inputDto);

        assertNotNull(result);
        assertEquals(Integer.valueOf(1), result.getContractUnionDeductionId());
        verify(contractUnionDeductionService, times(1)).saveOrUpdateContractUnionDeduction(any(ContractUnionDeductionDto.class));
    }

    @Test
    void saveOrUpdateContractUnionDeductionWithNewRecord() throws Exception {
        ContractUnionDeductionDto inputDto = createMockContractUnionDeductionDto();
        inputDto.setContractUnionDeductionId(null);

        when(contractUnionDeductionService.saveOrUpdateContractUnionDeduction(any(ContractUnionDeductionDto.class)))
                .thenReturn(inputDto);

        ContractUnionDeductionDto result = controller.saveOrUpdateContractUnionDeduction(inputDto);

        assertNotNull(result);
        verify(contractUnionDeductionService).saveOrUpdateContractUnionDeduction(any(ContractUnionDeductionDto.class));
    }

    @Test
    void saveOrUpdateContractUnionDeductionThrowsException() throws Exception {
        ContractUnionDeductionDto inputDto = createMockContractUnionDeductionDto();
        when(contractUnionDeductionService.saveOrUpdateContractUnionDeduction(any(ContractUnionDeductionDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(Exception.class, () ->
                controller.saveOrUpdateContractUnionDeduction(inputDto));
    }

    @Test
    void getContractUnionDeductionListWithZeroId() throws Exception {
        List<ContractUnionDeductionDto> mockList = Collections.emptyList();
        when(contractUnionDeductionService.getContractUnionDeductionList(eq(0)))
                .thenReturn(mockList);

        List<ContractUnionDeductionDto> result = controller.getContractUnionDeductionList(0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateContractUnionDeductionWithNullValues() throws Exception {
        ContractUnionDeductionDto inputDto = new ContractUnionDeductionDto();
        when(contractUnionDeductionService.saveOrUpdateContractUnionDeduction(any(ContractUnionDeductionDto.class)))
                .thenReturn(inputDto);

        ContractUnionDeductionDto result = controller.saveOrUpdateContractUnionDeduction(inputDto);

        assertNotNull(result);
    }

    @Test
    void getContractUnionDeductionListMultipleCalls() throws Exception {
        List<ContractUnionDeductionDto> mockList = createMockContractUnionDeductionList();
        when(contractUnionDeductionService.getContractUnionDeductionList(anyInt()))
                .thenReturn(mockList);

        controller.getContractUnionDeductionList(1);
        controller.getContractUnionDeductionList(2);
        controller.getContractUnionDeductionList(3);

        verify(contractUnionDeductionService, times(3)).getContractUnionDeductionList(anyInt());
    }

    @Test
    void getContractUnionDeductionListLargeResultSet() throws Exception {
        List<ContractUnionDeductionDto> largeList = new ArrayList<>();
        for (int i = 0; i < 500; i++) {
            ContractUnionDeductionDto dto = new ContractUnionDeductionDto();
            dto.setContractUnionDeductionId(i);
            largeList.add(dto);
        }
        when(contractUnionDeductionService.getContractUnionDeductionList(anyInt()))
                .thenReturn(largeList);

        List<ContractUnionDeductionDto> result = controller.getContractUnionDeductionList(1);

        assertNotNull(result);
        assertEquals(500, result.size());
    }

    @Test
    void saveOrUpdateContractUnionDeductionServiceReturnsNull() throws Exception {
        ContractUnionDeductionDto inputDto = createMockContractUnionDeductionDto();
        when(contractUnionDeductionService.saveOrUpdateContractUnionDeduction(any(ContractUnionDeductionDto.class)))
                .thenReturn(null);

        ContractUnionDeductionDto result = controller.saveOrUpdateContractUnionDeduction(inputDto);

        assertNull(result);
    }

    @Test
    void getContractUnionDeductionListServiceReturnsNull() throws Exception {
        when(contractUnionDeductionService.getContractUnionDeductionList(anyInt()))
                .thenReturn(null);

        List<ContractUnionDeductionDto> result = controller.getContractUnionDeductionList(1);

        assertNull(result);
    }

    @Test
    void setContractUnionDeductionServiceTest() {
        ContractUnionDeductionService newService = mock(ContractUnionDeductionService.class);
        controller.setContractUnionDeductionService(newService);
        assertDoesNotThrow(() -> controller.setContractUnionDeductionService(newService));
    }

    @Test
    void saveOrUpdateContractUnionDeductionSequential() throws Exception {
        for (int i = 0; i < 5; i++) {
            ContractUnionDeductionDto inputDto = createMockContractUnionDeductionDto();
            inputDto.setContractUnionDeductionId(i);
            when(contractUnionDeductionService.saveOrUpdateContractUnionDeduction(any(ContractUnionDeductionDto.class)))
                    .thenReturn(inputDto);

            ContractUnionDeductionDto result = controller.saveOrUpdateContractUnionDeduction(inputDto);
            assertEquals(Integer.valueOf(i), result.getContractUnionDeductionId());
        }
    }

    private List<ContractUnionDeductionDto> createMockContractUnionDeductionList() {
        List<ContractUnionDeductionDto> list = new ArrayList<>();
        list.add(createMockContractUnionDeductionDto());

        ContractUnionDeductionDto dto2 = createMockContractUnionDeductionDto();
        dto2.setContractUnionDeductionId(2);
        list.add(dto2);

        return list;
    }

    private ContractUnionDeductionDto createMockContractUnionDeductionDto() {
        ContractUnionDeductionDto dto = new ContractUnionDeductionDto();
        dto.setContractUnionDeductionId(1);
        dto.setContractUnionId(100);
        return dto;
    }
}

