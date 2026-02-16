package com.capspay.controller.rules;

import com.capspay.dto.rules.VacationAccrualDto;
import com.capspay.model.rules.VacationAccrual;
import com.capspay.model.rules.VacationAccrualEmployee;
import com.capspay.service.rules.VacationAccrualService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class VacationAccrualControllerTest {

    @Mock
    private VacationAccrualService vacationAccrualService;

    @InjectMocks
    private VacationAccrualController controller;

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void saveVacationAccrualSuccess() {
        VacationAccrual accrual = new VacationAccrual();
        accrual.setClientId(1);
        accrual.setVacationAccrualId(1);

        when(vacationAccrualService.saveVacationAccrual(any(VacationAccrual.class)))
                .thenReturn(accrual);

        VacationAccrual result = controller.saveVacationAccrual(accrual);

        assertNotNull(result);
        assertEquals(1, result.getClientId());
        verify(vacationAccrualService, times(1)).saveVacationAccrual(any(VacationAccrual.class));
    }

    @Test
    void fetchVacationAccrualSuccess() {
        VacationAccrual accrual = new VacationAccrual();
        accrual.setClientId(1);
        accrual.setVacationAccrualId(1);

        when(vacationAccrualService.fetchVacationAccrual(1)).thenReturn(accrual);

        VacationAccrual result = controller.fetchVacationAccrual(1);

        assertNotNull(result);
        assertEquals(1, result.getClientId());
        verify(vacationAccrualService, times(1)).fetchVacationAccrual(1);
    }

    @Test
    void getDateOfJoiningSuccess() {
        VacationAccrualEmployee employee = new VacationAccrualEmployee();
        employee.setClientId(1);
        employee.setEorEmployeeId(100);

        when(vacationAccrualService.getDateOfJoining(1, 100)).thenReturn(employee);

        VacationAccrualEmployee result = controller.getDateOfJoining(1, 100);

        assertNotNull(result);
        assertEquals(1, result.getClientId());
        verify(vacationAccrualService, times(1)).getDateOfJoining(1, 100);
    }

    @Test
    void saveVacationAccrualEmployeeSuccess() {
        VacationAccrualEmployee employee = new VacationAccrualEmployee();
        employee.setClientId(1);
        employee.setEorEmployeeId(100);

        when(vacationAccrualService.saveVacationAccrualEmployee(any(VacationAccrualEmployee.class)))
                .thenReturn(employee);

        VacationAccrualEmployee result = controller.saveVacationAccrualEmployee(employee);

        assertNotNull(result);
        assertEquals(1, result.getClientId());
        verify(vacationAccrualService, times(1)).saveVacationAccrualEmployee(any(VacationAccrualEmployee.class));
    }

    @Test
    void getVacationEmployeeDetailsSuccess() {
        List<VacationAccrualDto> mockList = new ArrayList<>();
        VacationAccrualDto dto = new VacationAccrualDto();
        mockList.add(dto);

        when(vacationAccrualService.getVacationEmployeeDetails(1, 100)).thenReturn(mockList);

        List<VacationAccrualDto> result = controller.getVacationEmployeeDetails(1, 100);

        assertNotNull(result);
        assertEquals(1, result.size());
        verify(vacationAccrualService, times(1)).getVacationEmployeeDetails(1, 100);
    }

    @Test
    void getVacationEmployeeDetailsEmptyList() {
        when(vacationAccrualService.getVacationEmployeeDetails(1, 100))
                .thenReturn(new ArrayList<>());

        List<VacationAccrualDto> result = controller.getVacationEmployeeDetails(1, 100);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void saveVacationAccrualThrowsException() {
        VacationAccrual accrual = new VacationAccrual();
        accrual.setClientId(1);

        when(vacationAccrualService.saveVacationAccrual(any(VacationAccrual.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveVacationAccrual(accrual));
    }

    @Test
    void testServiceInjection() {
        assertNotNull(vacationAccrualService);
        verifyNoInteractions(vacationAccrualService);
    }
}

