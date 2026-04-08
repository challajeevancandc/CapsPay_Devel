package com.capspay.controller.setup;

import com.capspay.dto.setup.ContractUnionBenefitDto;
import com.capspay.service.setup.ContractUnionBenefitService;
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
class ContractUnionBenefitControllerTest {

    @Mock
    private ContractUnionBenefitService contractUnionBenefitService;

    @InjectMocks
    private ContractUnionBenefitController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getContractUnionBenefitListSuccess() throws Exception {
        Integer contractUnionId = 1;
        List<ContractUnionBenefitDto> mockList = createMockContractUnionBenefitList();
        when(contractUnionBenefitService.getContractUnionBenefitList(contractUnionId))
                .thenReturn(mockList);

        List<ContractUnionBenefitDto> result = controller.getContractUnionBenefitList(contractUnionId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(contractUnionBenefitService, times(1)).getContractUnionBenefitList(contractUnionId);
    }

    @Test
    void getContractUnionBenefitListEmptyResult() throws Exception {
        Integer contractUnionId = 1;
        when(contractUnionBenefitService.getContractUnionBenefitList(contractUnionId))
                .thenReturn(Collections.emptyList());

        List<ContractUnionBenefitDto> result = controller.getContractUnionBenefitList(contractUnionId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getContractUnionBenefitListThrowsException() throws Exception {
        Integer contractUnionId = 1;
        when(contractUnionBenefitService.getContractUnionBenefitList(contractUnionId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getContractUnionBenefitList(contractUnionId));
    }

    @Test
    void saveOrUpdateContractUnionBenefitSuccess() throws Exception {
        ContractUnionBenefitDto dto = createMockContractUnionBenefitDto();
        when(contractUnionBenefitService.saveOrUpdateContractUnionBenefit(any(ContractUnionBenefitDto.class)))
                .thenReturn(dto);

        ContractUnionBenefitDto result = controller.saveOrUpdateContractUnionBenefit(dto);

        assertNotNull(result);
        verify(contractUnionBenefitService, times(1)).saveOrUpdateContractUnionBenefit(any(ContractUnionBenefitDto.class));
    }

    @Test
    void saveOrUpdateContractUnionBenefitThrowsException() throws Exception {
        ContractUnionBenefitDto dto = createMockContractUnionBenefitDto();
        when(contractUnionBenefitService.saveOrUpdateContractUnionBenefit(any(ContractUnionBenefitDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateContractUnionBenefit(dto));
    }

    @Test
    void setContractUnionBenefitServiceTest() {
        ContractUnionBenefitService newService = mock(ContractUnionBenefitService.class);
        controller.setContractUnionBenefitService(newService);
        assertDoesNotThrow(() -> controller.setContractUnionBenefitService(newService));
    }

    @Test
    void getContractUnionBenefitListWithNullContractUnionId() throws Exception {
        List<ContractUnionBenefitDto> mockList = createMockContractUnionBenefitList();
        when(contractUnionBenefitService.getContractUnionBenefitList(null))
                .thenReturn(mockList);

        List<ContractUnionBenefitDto> result = controller.getContractUnionBenefitList(null);

        assertNotNull(result);
    }

    @Test
    void getContractUnionBenefitListReturnsNull() throws Exception {
        Integer contractUnionId = 1;
        when(contractUnionBenefitService.getContractUnionBenefitList(contractUnionId))
                .thenReturn(null);

        List<ContractUnionBenefitDto> result = controller.getContractUnionBenefitList(contractUnionId);

        assertNull(result);
    }

    @Test
    void getContractUnionBenefitListMultipleCalls() throws Exception {
        Integer contractUnionId = 1;
        List<ContractUnionBenefitDto> mockList = createMockContractUnionBenefitList();
        when(contractUnionBenefitService.getContractUnionBenefitList(contractUnionId))
                .thenReturn(mockList);

        controller.getContractUnionBenefitList(contractUnionId);
        controller.getContractUnionBenefitList(contractUnionId);

        verify(contractUnionBenefitService, times(2)).getContractUnionBenefitList(contractUnionId);
    }

    @Test
    void saveOrUpdateContractUnionBenefitMultipleCalls() throws Exception {
        ContractUnionBenefitDto dto = createMockContractUnionBenefitDto();
        when(contractUnionBenefitService.saveOrUpdateContractUnionBenefit(any(ContractUnionBenefitDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateContractUnionBenefit(dto);
        controller.saveOrUpdateContractUnionBenefit(dto);

        verify(contractUnionBenefitService, times(2)).saveOrUpdateContractUnionBenefit(any(ContractUnionBenefitDto.class));
    }

    @Test
    void setContractUnionBenefitServiceWithNull() {
        assertDoesNotThrow(() -> controller.setContractUnionBenefitService(null));
    }

    @Test
    void getContractUnionBenefitListThrowsNullPointerException() throws Exception {
        Integer contractUnionId = 1;
        when(contractUnionBenefitService.getContractUnionBenefitList(contractUnionId))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getContractUnionBenefitList(contractUnionId));
    }

    @Test
    void saveOrUpdateContractUnionBenefitThrowsNullPointerException() throws Exception {
        ContractUnionBenefitDto dto = createMockContractUnionBenefitDto();
        when(contractUnionBenefitService.saveOrUpdateContractUnionBenefit(any(ContractUnionBenefitDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateContractUnionBenefit(dto));
    }

    @Test
    void getContractUnionBenefitListWithSingleItem() throws Exception {
        Integer contractUnionId = 1;
        List<ContractUnionBenefitDto> singleList = new ArrayList<>();
        ContractUnionBenefitDto dto = new ContractUnionBenefitDto();
        singleList.add(dto);

        when(contractUnionBenefitService.getContractUnionBenefitList(contractUnionId))
                .thenReturn(singleList);

        List<ContractUnionBenefitDto> result = controller.getContractUnionBenefitList(contractUnionId);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateContractUnionBenefitReturnsNull() throws Exception {
        ContractUnionBenefitDto dto = createMockContractUnionBenefitDto();
        when(contractUnionBenefitService.saveOrUpdateContractUnionBenefit(any(ContractUnionBenefitDto.class)))
                .thenReturn(null);

        ContractUnionBenefitDto result = controller.saveOrUpdateContractUnionBenefit(dto);

        assertNull(result);
    }

    @Test
    void getContractUnionBenefitListWithZeroContractUnionId() throws Exception {
        Integer contractUnionId = 0;
        List<ContractUnionBenefitDto> mockList = createMockContractUnionBenefitList();
        when(contractUnionBenefitService.getContractUnionBenefitList(contractUnionId))
                .thenReturn(mockList);

        List<ContractUnionBenefitDto> result = controller.getContractUnionBenefitList(contractUnionId);

        assertNotNull(result);
    }

    @Test
    void getContractUnionBenefitListWithNegativeContractUnionId() throws Exception {
        Integer contractUnionId = -1;
        when(contractUnionBenefitService.getContractUnionBenefitList(contractUnionId))
                .thenReturn(Collections.emptyList());

        List<ContractUnionBenefitDto> result = controller.getContractUnionBenefitList(contractUnionId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateContractUnionBenefitWithNullDto() throws Exception {

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateContractUnionBenefit(null));
    }

    @Test
    void getContractUnionBenefitListThrowsIllegalArgumentException() throws Exception {
        Integer contractUnionId = 1;
        when(contractUnionBenefitService.getContractUnionBenefitList(contractUnionId))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getContractUnionBenefitList(contractUnionId));
    }

    @Test
    void getContractUnionBenefitListWithLargeResultSet() throws Exception {
        Integer contractUnionId = 1;
        List<ContractUnionBenefitDto> largeList = new ArrayList<>();
        for (int i = 0; i < 100; i++) {
            ContractUnionBenefitDto dto = new ContractUnionBenefitDto();
            largeList.add(dto);
        }

        when(contractUnionBenefitService.getContractUnionBenefitList(contractUnionId))
                .thenReturn(largeList);

        List<ContractUnionBenefitDto> result = controller.getContractUnionBenefitList(contractUnionId);

        assertNotNull(result);
        assertEquals(100, result.size());
    }

    private List<ContractUnionBenefitDto> createMockContractUnionBenefitList() {
        List<ContractUnionBenefitDto> list = new ArrayList<>();
        ContractUnionBenefitDto dto1 = new ContractUnionBenefitDto();
        dto1.setXmlContractTypeName("Type1");
        list.add(dto1);

        ContractUnionBenefitDto dto2 = new ContractUnionBenefitDto();
        dto2.setXmlContractTypeName("Type2");
        list.add(dto2);

        return list;
    }

    private ContractUnionBenefitDto createMockContractUnionBenefitDto() {
        ContractUnionBenefitDto dto = new ContractUnionBenefitDto();
        dto.setXmlContractTypeName("TestType");
        return dto;
    }
}
