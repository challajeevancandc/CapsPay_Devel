package com.capspay.controller.system;

import com.capspay.dto.system.ExpenseDefinitionDto;
import com.capspay.dto.timecard.TimecardExpenseComboDto;
import com.capspay.service.system.ExpenseDefinitionService;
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
class ExpenseDefinitionControllerTest {

    @Mock
    private ExpenseDefinitionService expenseDefinitionService;

    @InjectMocks
    private ExpenseDefinitionController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getExpenseDefinitionListSuccess() throws Exception {
        List<ExpenseDefinitionDto> mockList = createMockExpenseDefinitionList();
        when(expenseDefinitionService.getExpenseDefinitionList())
                .thenReturn(mockList);

        List<ExpenseDefinitionDto> result = controller.getExpenseDefinitionList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(expenseDefinitionService, times(1)).getExpenseDefinitionList();
    }

    @Test
    void getExpenseDefinitionListEmptyResult() throws Exception {
        when(expenseDefinitionService.getExpenseDefinitionList())
                .thenReturn(Collections.emptyList());

        List<ExpenseDefinitionDto> result = controller.getExpenseDefinitionList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getExpenseDefinitionListThrowsException() throws Exception {
        when(expenseDefinitionService.getExpenseDefinitionList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getExpenseDefinitionList());
    }

    @Test
    void saveOrUpdateExpenseDefinitionSuccess() throws Exception {
        ExpenseDefinitionDto dto = createMockExpenseDefinitionDto();
        when(expenseDefinitionService.saveOrUpdateExpenseDefinition(any(ExpenseDefinitionDto.class)))
                .thenReturn(dto);

        ExpenseDefinitionDto result = controller.saveOrUpdateExpenseDefinition(dto);

        assertNotNull(result);
        verify(expenseDefinitionService, times(1)).saveOrUpdateExpenseDefinition(any(ExpenseDefinitionDto.class));
    }

    @Test
    void saveOrUpdateExpenseDefinitionThrowsException() throws Exception {
        ExpenseDefinitionDto dto = createMockExpenseDefinitionDto();
        when(expenseDefinitionService.saveOrUpdateExpenseDefinition(any(ExpenseDefinitionDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveOrUpdateExpenseDefinition(dto));
    }

    @Test
    void getExpenseDefinitionComboListSuccess() throws Exception {
        List<ExpenseDefinitionDto> mockList = createMockExpenseDefinitionList();
        when(expenseDefinitionService.getExpenseDefinitionComboList())
                .thenReturn(mockList);

        List<ExpenseDefinitionDto> result = controller.getExpenseDefinitionComboList();

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(expenseDefinitionService, times(1)).getExpenseDefinitionComboList();
    }

    @Test
    void getExpenseDefinitionComboListEmptyResult() throws Exception {
        when(expenseDefinitionService.getExpenseDefinitionComboList())
                .thenReturn(Collections.emptyList());

        List<ExpenseDefinitionDto> result = controller.getExpenseDefinitionComboList();

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getExpenseDefinitionComboListThrowsException() throws Exception {
        when(expenseDefinitionService.getExpenseDefinitionComboList())
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getExpenseDefinitionComboList());
    }

    @Test
    void getExpenseDefinitionComboListForTimecardSuccess() throws Exception {
        Integer isOtherExpenseOnly = 1;
        List<TimecardExpenseComboDto> mockList = createMockTimecardExpenseComboList();
        when(expenseDefinitionService.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly))
                .thenReturn(mockList);

        List<TimecardExpenseComboDto> result = controller.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(expenseDefinitionService, times(1)).getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly);
    }

    @Test
    void getExpenseDefinitionComboListForTimecardEmptyResult() throws Exception {
        Integer isOtherExpenseOnly = 1;
        when(expenseDefinitionService.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly))
                .thenReturn(Collections.emptyList());

        List<TimecardExpenseComboDto> result = controller.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getExpenseDefinitionComboListForTimecardThrowsException() throws Exception {
        Integer isOtherExpenseOnly = 1;
        when(expenseDefinitionService.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly));
    }

    @Test
    void setExpenseDefinitionServiceTest() {
        ExpenseDefinitionService newService = mock(ExpenseDefinitionService.class);
        controller.setExpenseDefinitionService(newService);
        assertDoesNotThrow(() -> controller.setExpenseDefinitionService(newService));
    }

    @Test
    void getExpenseDefinitionListReturnsNull() throws Exception {
        when(expenseDefinitionService.getExpenseDefinitionList())
                .thenReturn(null);

        List<ExpenseDefinitionDto> result = controller.getExpenseDefinitionList();

        assertNull(result);
    }

    @Test
    void getExpenseDefinitionComboListReturnsNull() throws Exception {
        when(expenseDefinitionService.getExpenseDefinitionComboList())
                .thenReturn(null);

        List<ExpenseDefinitionDto> result = controller.getExpenseDefinitionComboList();

        assertNull(result);
    }

    @Test
    void getExpenseDefinitionComboListForTimecardReturnsNull() throws Exception {
        Integer isOtherExpenseOnly = 1;
        when(expenseDefinitionService.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly))
                .thenReturn(null);

        List<TimecardExpenseComboDto> result = controller.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly);

        assertNull(result);
    }

    @Test
    void getExpenseDefinitionListMultipleCalls() throws Exception {
        List<ExpenseDefinitionDto> mockList = createMockExpenseDefinitionList();
        when(expenseDefinitionService.getExpenseDefinitionList())
                .thenReturn(mockList);

        controller.getExpenseDefinitionList();
        controller.getExpenseDefinitionList();

        verify(expenseDefinitionService, times(2)).getExpenseDefinitionList();
    }

    @Test
    void saveOrUpdateExpenseDefinitionMultipleCalls() throws Exception {
        ExpenseDefinitionDto dto = createMockExpenseDefinitionDto();
        when(expenseDefinitionService.saveOrUpdateExpenseDefinition(any(ExpenseDefinitionDto.class)))
                .thenReturn(dto);

        controller.saveOrUpdateExpenseDefinition(dto);
        controller.saveOrUpdateExpenseDefinition(dto);

        verify(expenseDefinitionService, times(2)).saveOrUpdateExpenseDefinition(any(ExpenseDefinitionDto.class));
    }

    @Test
    void getExpenseDefinitionComboListMultipleCalls() throws Exception {
        List<ExpenseDefinitionDto> mockList = createMockExpenseDefinitionList();
        when(expenseDefinitionService.getExpenseDefinitionComboList())
                .thenReturn(mockList);

        controller.getExpenseDefinitionComboList();
        controller.getExpenseDefinitionComboList();

        verify(expenseDefinitionService, times(2)).getExpenseDefinitionComboList();
    }

    @Test
    void getExpenseDefinitionComboListForTimecardMultipleCalls() throws Exception {
        Integer isOtherExpenseOnly = 1;
        List<TimecardExpenseComboDto> mockList = createMockTimecardExpenseComboList();
        when(expenseDefinitionService.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly))
                .thenReturn(mockList);

        controller.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly);
        controller.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly);

        verify(expenseDefinitionService, times(2)).getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly);
    }

    @Test
    void setExpenseDefinitionServiceWithNull() {
        assertDoesNotThrow(() -> controller.setExpenseDefinitionService(null));
    }

    @Test
    void getExpenseDefinitionListThrowsNullPointerException() throws Exception {
        when(expenseDefinitionService.getExpenseDefinitionList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getExpenseDefinitionList());
    }

    @Test
    void saveOrUpdateExpenseDefinitionThrowsNullPointerException() throws Exception {
        ExpenseDefinitionDto dto = createMockExpenseDefinitionDto();
        when(expenseDefinitionService.saveOrUpdateExpenseDefinition(any(ExpenseDefinitionDto.class)))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateExpenseDefinition(dto));
    }

    @Test
    void getExpenseDefinitionComboListThrowsNullPointerException() throws Exception {
        when(expenseDefinitionService.getExpenseDefinitionComboList())
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getExpenseDefinitionComboList());
    }

    @Test
    void getExpenseDefinitionComboListForTimecardWithNullParameter() throws Exception {
        List<TimecardExpenseComboDto> mockList = createMockTimecardExpenseComboList();
        when(expenseDefinitionService.getExpenseDefinitionComboListForTimecard(null))
                .thenReturn(mockList);

        List<TimecardExpenseComboDto> result = controller.getExpenseDefinitionComboListForTimecard(null);

        assertNotNull(result);
    }

    @Test
    void getExpenseDefinitionComboListForTimecardWithZeroParameter() throws Exception {
        Integer isOtherExpenseOnly = 0;
        List<TimecardExpenseComboDto> mockList = createMockTimecardExpenseComboList();
        when(expenseDefinitionService.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly))
                .thenReturn(mockList);

        List<TimecardExpenseComboDto> result = controller.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateExpenseDefinitionReturnsNull() throws Exception {
        ExpenseDefinitionDto dto = createMockExpenseDefinitionDto();
        when(expenseDefinitionService.saveOrUpdateExpenseDefinition(any(ExpenseDefinitionDto.class)))
                .thenReturn(null);

        ExpenseDefinitionDto result = controller.saveOrUpdateExpenseDefinition(dto);

        assertNull(result);
    }

    @Test
    void getExpenseDefinitionListWithSingleItem() throws Exception {
        List<ExpenseDefinitionDto> singleList = new ArrayList<>();
        ExpenseDefinitionDto dto = new ExpenseDefinitionDto();
        singleList.add(dto);

        when(expenseDefinitionService.getExpenseDefinitionList())
                .thenReturn(singleList);

        List<ExpenseDefinitionDto> result = controller.getExpenseDefinitionList();

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void getExpenseDefinitionComboListWithSingleItem() throws Exception {
        List<ExpenseDefinitionDto> singleList = new ArrayList<>();
        ExpenseDefinitionDto dto = new ExpenseDefinitionDto();
        singleList.add(dto);

        when(expenseDefinitionService.getExpenseDefinitionComboList())
                .thenReturn(singleList);

        List<ExpenseDefinitionDto> result = controller.getExpenseDefinitionComboList();

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void getExpenseDefinitionComboListForTimecardWithSingleItem() throws Exception {
        Integer isOtherExpenseOnly = 1;
        List<TimecardExpenseComboDto> singleList = new ArrayList<>();
        TimecardExpenseComboDto dto = new TimecardExpenseComboDto();
        singleList.add(dto);

        when(expenseDefinitionService.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly))
                .thenReturn(singleList);

        List<TimecardExpenseComboDto> result = controller.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly);

        assertNotNull(result);
        assertEquals(1, result.size());
    }

    @Test
    void getExpenseDefinitionListServiceFailureOnSecondCall() throws Exception {
        List<ExpenseDefinitionDto> mockList = createMockExpenseDefinitionList();
        when(expenseDefinitionService.getExpenseDefinitionList())
                .thenReturn(mockList)
                .thenThrow(new RuntimeException("Service failure"));

        List<ExpenseDefinitionDto> result = controller.getExpenseDefinitionList();
        assertNotNull(result);

        assertThrows(RuntimeException.class, () -> controller.getExpenseDefinitionList());
    }

    @Test
    void saveOrUpdateExpenseDefinitionWithNullDto() throws Exception {
        when(expenseDefinitionService.saveOrUpdateExpenseDefinition(null))
                .thenThrow(new NullPointerException("Null DTO"));

        assertThrows(NullPointerException.class, () -> controller.saveOrUpdateExpenseDefinition(null));
    }

    @Test
    void getExpenseDefinitionListThrowsIllegalArgumentException() throws Exception {
        when(expenseDefinitionService.getExpenseDefinitionList())
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getExpenseDefinitionList());
    }

    @Test
    void getExpenseDefinitionComboListThrowsIllegalArgumentException() throws Exception {
        when(expenseDefinitionService.getExpenseDefinitionComboList())
                .thenThrow(new IllegalArgumentException("Invalid argument"));

        assertThrows(IllegalArgumentException.class, () -> controller.getExpenseDefinitionComboList());
    }

    @Test
    void getExpenseDefinitionComboListForTimecardThrowsNullPointerException() throws Exception {
        Integer isOtherExpenseOnly = 1;
        when(expenseDefinitionService.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly))
                .thenThrow(new NullPointerException("Null value encountered"));

        assertThrows(NullPointerException.class, () -> controller.getExpenseDefinitionComboListForTimecard(isOtherExpenseOnly));
    }

    private List<ExpenseDefinitionDto> createMockExpenseDefinitionList() {
        List<ExpenseDefinitionDto> list = new ArrayList<>();
        ExpenseDefinitionDto dto1 = new ExpenseDefinitionDto();
        list.add(dto1);

        ExpenseDefinitionDto dto2 = new ExpenseDefinitionDto();
        list.add(dto2);

        return list;
    }

    private ExpenseDefinitionDto createMockExpenseDefinitionDto() {
        ExpenseDefinitionDto dto = new ExpenseDefinitionDto();
        return dto;
    }

    private List<TimecardExpenseComboDto> createMockTimecardExpenseComboList() {
        List<TimecardExpenseComboDto> list = new ArrayList<>();
        TimecardExpenseComboDto dto1 = new TimecardExpenseComboDto();
        list.add(dto1);

        TimecardExpenseComboDto dto2 = new TimecardExpenseComboDto();
        list.add(dto2);

        return list;
    }
}
