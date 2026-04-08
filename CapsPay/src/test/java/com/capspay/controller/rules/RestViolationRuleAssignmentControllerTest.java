package com.capspay.controller.rules;

import com.capspay.dto.rules.RestViolationRuleAssignmentDto;
import com.capspay.service.rules.RestViolationRuleAssignmentService;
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
class RestViolationRuleAssignmentControllerTest {

    @Mock
    private RestViolationRuleAssignmentService restViolationRuleAssignmentService;

    @InjectMocks
    private RestViolationRuleAssignmentController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getRestViolationRuleAssignmentListSuccess() throws Exception {
        Integer contractId = 1;
        List<RestViolationRuleAssignmentDto> mockList = createMockRestViolationRuleAssignmentList();
        when(restViolationRuleAssignmentService.getRestViolationRuleAssignmentList(contractId))
                .thenReturn(mockList);

        List<RestViolationRuleAssignmentDto> result = controller.getRestViolationRuleAssignmentList(contractId);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(restViolationRuleAssignmentService, times(1)).getRestViolationRuleAssignmentList(contractId);
    }

    @Test
    void getRestViolationRuleAssignmentListEmptyResult() throws Exception {
        Integer contractId = 1;
        when(restViolationRuleAssignmentService.getRestViolationRuleAssignmentList(contractId))
                .thenReturn(Collections.emptyList());

        List<RestViolationRuleAssignmentDto> result = controller.getRestViolationRuleAssignmentList(contractId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getRestViolationRuleAssignmentListThrowsException() throws Exception {
        Integer contractId = 1;
        when(restViolationRuleAssignmentService.getRestViolationRuleAssignmentList(contractId))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getRestViolationRuleAssignmentList(contractId));
    }

    @Test
    void saveOrUpdateRestViolationRuleAssignmentSuccess() throws Exception {
        RestViolationRuleAssignmentDto dto = createMockRestViolationRuleAssignmentDto();
        when(restViolationRuleAssignmentService.saveOrUpdateRestViolationRuleAssignment(any(RestViolationRuleAssignmentDto.class)))
                .thenReturn(dto);

        RestViolationRuleAssignmentDto result = controller.saveOrUpdateRestViolationRuleAssignment(dto);

        assertNotNull(result);
        verify(restViolationRuleAssignmentService, times(1)).saveOrUpdateRestViolationRuleAssignment(any(RestViolationRuleAssignmentDto.class));
    }

    @Test
    void saveOrUpdateRestViolationRuleAssignmentThrowsException() throws Exception {
        RestViolationRuleAssignmentDto dto = createMockRestViolationRuleAssignmentDto();
        when(restViolationRuleAssignmentService.saveOrUpdateRestViolationRuleAssignment(any(RestViolationRuleAssignmentDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateRestViolationRuleAssignment(dto));
    }

    @Test
    void deleteRestviolRuleAssignmentSuccess() throws Exception {
        List<RestViolationRuleAssignmentDto> dtoList = createMockRestViolationRuleAssignmentList();
        when(restViolationRuleAssignmentService.deleteRestviolRuleAssignment(anyList()))
                .thenReturn("SUCCESS");

        String result = controller.deleteRestviolRuleAssignment(dtoList);

        assertNotNull(result);
        assertEquals("SUCCESS", result);
        verify(restViolationRuleAssignmentService, times(1)).deleteRestviolRuleAssignment(anyList());
    }

    @Test
    void deleteRestviolRuleAssignmentThrowsException() throws Exception {
        List<RestViolationRuleAssignmentDto> dtoList = createMockRestViolationRuleAssignmentList();
        when(restViolationRuleAssignmentService.deleteRestviolRuleAssignment(anyList()))
                .thenThrow(new RuntimeException("Delete error"));

        assertThrows(RuntimeException.class, () -> controller.deleteRestviolRuleAssignment(dtoList));
    }

    @Test
    void getRestViolationRuleAssignmentListWithNullContractId() throws Exception {
        List<RestViolationRuleAssignmentDto> mockList = createMockRestViolationRuleAssignmentList();
        when(restViolationRuleAssignmentService.getRestViolationRuleAssignmentList(null))
                .thenReturn(mockList);

        List<RestViolationRuleAssignmentDto> result = controller.getRestViolationRuleAssignmentList(null);

        assertNotNull(result);
    }

    @Test
    void getRestViolationRuleAssignmentListReturnsNull() throws Exception {
        Integer contractId = 1;
        when(restViolationRuleAssignmentService.getRestViolationRuleAssignmentList(contractId))
                .thenReturn(null);

        List<RestViolationRuleAssignmentDto> result = controller.getRestViolationRuleAssignmentList(contractId);

        assertNull(result);
    }

    @Test
    void getRestViolationRuleAssignmentListMultipleCalls() throws Exception {
        Integer contractId = 1;
        List<RestViolationRuleAssignmentDto> mockList = createMockRestViolationRuleAssignmentList();
        when(restViolationRuleAssignmentService.getRestViolationRuleAssignmentList(contractId))
                .thenReturn(mockList);

        controller.getRestViolationRuleAssignmentList(contractId);
        controller.getRestViolationRuleAssignmentList(contractId);

        verify(restViolationRuleAssignmentService, times(2)).getRestViolationRuleAssignmentList(contractId);
    }

    @Test
    void saveOrUpdateRestViolationRuleAssignmentMultipleCalls() throws Exception {
        RestViolationRuleAssignmentDto dto = createMockRestViolationRuleAssignmentDto();
        when(restViolationRuleAssignmentService.saveOrUpdateRestViolationRuleAssignment(any(RestViolationRuleAssignmentDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateRestViolationRuleAssignment(dto);
        controller.saveOrUpdateRestViolationRuleAssignment(dto);

        verify(restViolationRuleAssignmentService, times(2)).saveOrUpdateRestViolationRuleAssignment(any(RestViolationRuleAssignmentDto.class));
    }

    @Test
    void deleteRestviolRuleAssignmentMultipleCalls() throws Exception {
        List<RestViolationRuleAssignmentDto> dtoList = createMockRestViolationRuleAssignmentList();
        when(restViolationRuleAssignmentService.deleteRestviolRuleAssignment(anyList()))
                .thenReturn("SUCCESS");

        controller.deleteRestviolRuleAssignment(dtoList);
        controller.deleteRestviolRuleAssignment(dtoList);

        verify(restViolationRuleAssignmentService, times(2)).deleteRestviolRuleAssignment(anyList());
    }

    @Test
    void getRestViolationRuleAssignmentListThrowsNullPointerException() throws Exception {
        Integer contractId = 1;
        when(restViolationRuleAssignmentService.getRestViolationRuleAssignmentList(contractId))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getRestViolationRuleAssignmentList(contractId));
    }

    @Test
    void saveOrUpdateRestViolationRuleAssignmentThrowsNullPointerException() throws Exception {
        RestViolationRuleAssignmentDto dto = createMockRestViolationRuleAssignmentDto();
        when(restViolationRuleAssignmentService.saveOrUpdateRestViolationRuleAssignment(any(RestViolationRuleAssignmentDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateRestViolationRuleAssignment(dto));
    }

    @Test
    void deleteRestviolRuleAssignmentWithEmptyList() throws Exception {
        List<RestViolationRuleAssignmentDto> emptyList = Collections.emptyList();
        when(restViolationRuleAssignmentService.deleteRestviolRuleAssignment(emptyList))
                .thenReturn("NO_RECORDS");

        String result = controller.deleteRestviolRuleAssignment(emptyList);

        assertNotNull(result);
    }

    @Test
    void getRestViolationRuleAssignmentListWithSingleItem() throws Exception {
        Integer contractId = 1;
        List<RestViolationRuleAssignmentDto> singleList = new ArrayList<>();
        RestViolationRuleAssignmentDto dto = new RestViolationRuleAssignmentDto();
        singleList.add(dto);

        when(restViolationRuleAssignmentService.getRestViolationRuleAssignmentList(contractId))
                .thenReturn(singleList);

        List<RestViolationRuleAssignmentDto> result = controller.getRestViolationRuleAssignmentList(contractId);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void saveOrUpdateRestViolationRuleAssignmentReturnsNull() throws Exception {
        RestViolationRuleAssignmentDto dto = createMockRestViolationRuleAssignmentDto();
        when(restViolationRuleAssignmentService.saveOrUpdateRestViolationRuleAssignment(any(RestViolationRuleAssignmentDto.class)))
                .thenReturn(null);

        RestViolationRuleAssignmentDto result = controller.saveOrUpdateRestViolationRuleAssignment(dto);

        assertNull(result);
    }

    @Test
    void getRestViolationRuleAssignmentListWithZeroContractId() throws Exception {
        Integer contractId = 0;
        List<RestViolationRuleAssignmentDto> mockList = createMockRestViolationRuleAssignmentList();
        when(restViolationRuleAssignmentService.getRestViolationRuleAssignmentList(contractId))
                .thenReturn(mockList);

        List<RestViolationRuleAssignmentDto> result = controller.getRestViolationRuleAssignmentList(contractId);

        assertNotNull(result);
    }

    @Test
    void getRestViolationRuleAssignmentListWithNegativeContractId() throws Exception {
        Integer contractId = -1;
        when(restViolationRuleAssignmentService.getRestViolationRuleAssignmentList(contractId))
                .thenReturn(Collections.emptyList());

        List<RestViolationRuleAssignmentDto> result = controller.getRestViolationRuleAssignmentList(contractId);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveOrUpdateRestViolationRuleAssignmentWithNullDto() throws Exception {
        when(restViolationRuleAssignmentService.saveOrUpdateRestViolationRuleAssignment(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateRestViolationRuleAssignment(null));
    }

    @Test
    void getRestViolationRuleAssignmentListThrowsIllegalArgumentException() throws Exception {
        Integer contractId = 1;
        when(restViolationRuleAssignmentService.getRestViolationRuleAssignmentList(contractId))
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getRestViolationRuleAssignmentList(contractId));
    }

    private List<RestViolationRuleAssignmentDto> createMockRestViolationRuleAssignmentList() {
        List<RestViolationRuleAssignmentDto> list = new ArrayList<>();
        RestViolationRuleAssignmentDto dto1 = new RestViolationRuleAssignmentDto();
        list.add(dto1);

        RestViolationRuleAssignmentDto dto2 = new RestViolationRuleAssignmentDto();
        list.add(dto2);

        return list;
    }

    private RestViolationRuleAssignmentDto createMockRestViolationRuleAssignmentDto() {
        RestViolationRuleAssignmentDto dto = new RestViolationRuleAssignmentDto();
        return dto;
    }
}
