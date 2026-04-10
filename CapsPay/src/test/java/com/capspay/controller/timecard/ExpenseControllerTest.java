package com.capspay.controller.timecard;

import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.Kafka.service.TimecardEventProducerFPSProxy;
import com.capspay.dto.timecard.ExpenseDto;
import com.capspay.service.timecard.ExpenseService;
import org.json.simple.JSONObject;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ExpenseControllerTest {

    @Mock
    private ExpenseService expenseService;

    @Mock
    private TimecardEventProducerFPSProxy timecardEventProducerFPSProxy;

    @Mock
    private BatchEventProducerFPSProxy batchEventProducerFPSProxy;

    @InjectMocks
    private ExpenseController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getTimecardExpenseListSuccess() throws Exception {
        List<ExpenseDto> mockList = createMockExpenseList();
        when(expenseService.getTimecardExpenseList(anyLong(), anyInt()))
                .thenReturn(mockList);

        List<ExpenseDto> result = controller.getTimecardExpenseList(1L, 0);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(expenseService, times(1)).getTimecardExpenseList(anyLong(), anyInt());
    }

    @Test
    void getTimecardExpenseListEmptyResult() throws Exception {
        when(expenseService.getTimecardExpenseList(anyLong(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ExpenseDto> result = controller.getTimecardExpenseList(999L, 0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getTimecardExpenseListThrowsException() throws Exception {
        when(expenseService.getTimecardExpenseList(anyLong(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getTimecardExpenseList(1L, 0));
    }

    @Test
    void getContractExpenseScaleRateSuccess() throws Exception {
        BigDecimal mockRate = new BigDecimal("100.50");
        when(expenseService.getContractExpenseScaleRate(anyInt(), anyInt()))
                .thenReturn(mockRate);

        BigDecimal result = controller.getContractExpenseScaleRate(1, 1);

        assertNotNull(result);
        assertEquals(mockRate, result);
        verify(expenseService, times(1)).getContractExpenseScaleRate(anyInt(), anyInt());
    }

    @Test
    void getContractExpenseScaleRateThrowsException() throws Exception {
        when(expenseService.getContractExpenseScaleRate(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getContractExpenseScaleRate(1, 1));
    }

    @Test
    void saveOrUpdateExpenseSuccess() throws Exception {
        ExpenseDto mockDto = new ExpenseDto();
        mockDto.setTimecardExpenseId(1L);
        mockDto.setExpenseDefinitionId(1);
        mockDto.setDeleted(0);
        mockDto.setTimecardHeaderId(1L);
        mockDto.setBatchId(1L);

        when(expenseService.checkExpenseDefinitionInUse(anyInt())).thenReturn(null);
        when(expenseService.saveOrUpdateExpense(any(ExpenseDto.class))).thenReturn(mockDto);
        when(expenseService.updateTimecardHeaderExpenseTotals(any(ExpenseDto.class))).thenReturn(mockDto);

        ExpenseDto result = controller.saveOrUpdateExpense(mockDto);

        assertNotNull(result);
        assertEquals(1L, result.getTimecardExpenseId());
        verify(expenseService, times(1)).saveOrUpdateExpense(any(ExpenseDto.class));
        verify(timecardEventProducerFPSProxy, times(1)).sendEvent(any(), any());
        verify(batchEventProducerFPSProxy, times(1)).sendEvent(any(), any());
    }

    @Test
    void saveOrUpdateExpenseInactiveThrowsException() {
        ExpenseDto mockDto = new ExpenseDto();
        mockDto.setExpenseDefinitionId(1);
        mockDto.setDeleted(0);

        when(expenseService.checkExpenseDefinitionInUse(anyInt())).thenReturn("INACTIVE");

        Exception exception = assertThrows(Exception.class, () -> controller.saveOrUpdateExpense(mockDto));
        assertTrue(exception.getMessage().contains("You can not update this expense"));
    }

    @Test
    void getTotalGrossSuccess() throws Exception {
        BigDecimal mockGross = new BigDecimal("5000.00");
        when(expenseService.getTotalGross(anyLong()))
                .thenReturn(mockGross);

        BigDecimal result = controller.getTotalGross(1L);

        assertNotNull(result);
        assertEquals(mockGross, result);
        verify(expenseService, times(1)).getTotalGross(anyLong());
    }

    @Test
    void getTotalGrossThrowsException() throws Exception {
        when(expenseService.getTotalGross(anyLong()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getTotalGross(1L));
    }

    @Test
    void saveModifiedTkValuesSuccess() throws Exception {
        when(expenseService.saveModifiedTkValues(anyString()))
                .thenReturn("Success");

        JSONObject result = controller.saveModifiedTkValues("test params");

        assertNotNull(result);
        assertEquals("Success", result.get("status"));
        assertEquals("Cost Codes tracking keys updated Successfully", result.get("msg"));
        verify(expenseService, times(1)).saveModifiedTkValues(anyString());
    }

    @Test
    void saveModifiedTkValuesFails() throws Exception {
        when(expenseService.saveModifiedTkValues(anyString()))
                .thenReturn("Failed");

        JSONObject result = controller.saveModifiedTkValues("test params");

        assertNotNull(result);
        assertEquals("Fail", result.get("status"));
        assertEquals("Cost Codes tracking keys failed to updated", result.get("msg"));
    }

    @Test
    void saveModifiedTkValuesThrowsException() throws Exception {
        when(expenseService.saveModifiedTkValues(anyString()))
                .thenThrow(new RuntimeException("Database error"));

        JSONObject result = controller.saveModifiedTkValues("test params");

        assertNotNull(result);
        assertEquals("Fail", result.get("status"));
        assertEquals("Failed to update Cost codes tracking keys", result.get("msg"));
    }

    @Test
    void getPaidDatesForEmployeeSuccess() throws Exception {
        List<String> mockDates = createMockDatesList();
        when(expenseService.getPaidDatesForEmployee(anyInt(), anyInt()))
                .thenReturn(mockDates);

        List<String> result = controller.getPaidDatesForEmployee(1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(expenseService, times(1)).getPaidDatesForEmployee(anyInt(), anyInt());
    }

    @Test
    void getPaidDatesForEmployeeThrowsException() throws Exception {
        when(expenseService.getPaidDatesForEmployee(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getPaidDatesForEmployee(1, 1));
    }

    @Test
    void getKitRentalDatesForEmployeeSuccess() throws Exception {
        List<String> mockDates = createMockDatesList();
        when(expenseService.getKitRentalDatesForEmployee(anyInt(), anyInt()))
                .thenReturn(mockDates);

        List<String> result = controller.getKitRentalDatesForEmployee(1, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(expenseService, times(1)).getKitRentalDatesForEmployee(anyInt(), anyInt());
    }

    @Test
    void getKitRentalDatesForEmployeeThrowsException() throws Exception {
        when(expenseService.getKitRentalDatesForEmployee(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getKitRentalDatesForEmployee(1, 1));
    }

    @Test
    void setExpenseServiceTest() {
        ExpenseService newService = mock(ExpenseService.class);
        assertDoesNotThrow(() -> controller.setExpenseService(newService));
    }

    private List<ExpenseDto> createMockExpenseList() {
        List<ExpenseDto> list = new ArrayList<>();
        ExpenseDto dto1 = new ExpenseDto();
        dto1.setTimecardExpenseId(1L);
        list.add(dto1);

        ExpenseDto dto2 = new ExpenseDto();
        dto2.setTimecardExpenseId(2L);
        list.add(dto2);

        return list;
    }

    private List<String> createMockDatesList() {
        List<String> list = new ArrayList<>();
        list.add("2024-01-01");
        list.add("2024-01-15");
        return list;
    }
}
