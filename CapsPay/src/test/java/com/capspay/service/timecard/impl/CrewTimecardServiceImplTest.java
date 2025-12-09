package com.capspay.service.timecard.impl;

import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dto.common.PayrollInputCrewTimecardDto;
import com.capspay.dto.common.TcPayrollInputDto;
import com.capspay.dto.common.TimecardCreationDto;
import com.capspay.model.eor.EorEmployeeData;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.Mockito.*;

/**
 * Unit tests for CrewTimecardServiceImpl
 */
@ExtendWith(MockitoExtension.class)
@DisplayName("CrewTimecardServiceImpl Tests")
class CrewTimecardServiceImplTest {

    @Mock
    private EorEmployeeDao eorEmployeeDao;

    @InjectMocks
    private CrewTimecardServiceImpl crewTimecardService;

    private TimecardCreationDto timecardCreationDto;
    private TcPayrollInputDto tcPayrollInputDto;

    @BeforeEach
    void setUp() {
        timecardCreationDto = new TimecardCreationDto();
        tcPayrollInputDto = new TcPayrollInputDto();
    }

    // ==================== Test Data Factory Methods ====================

    /**
     * Creates a test EmployeeDto with specified parameters
     */
    private PayrollInputCrewTimecardDto.EmployeeDto createEmployeeDto(
            Integer eorEmployeeId, Integer employeeTypeId) {
        PayrollInputCrewTimecardDto.EmployeeDto employee = new PayrollInputCrewTimecardDto.EmployeeDto();
        employee.setEorEmployeeId(eorEmployeeId);
        employee.setEmployeeTypeId(employeeTypeId);
        employee.setFirstName("John");
        employee.setLastName("Doe");
        return employee;
    }

    /**
     * Creates a test PayrollInputCrewTimecardDto with an employee
     */
    private PayrollInputCrewTimecardDto createTimecardDto(PayrollInputCrewTimecardDto.EmployeeDto employee) {
        PayrollInputCrewTimecardDto timecard = new PayrollInputCrewTimecardDto();
        timecard.setEmployee(employee);
        timecard.setStartOfWeek("2025-12-01");
        return timecard;
    }

    /**
     * Creates a test EorEmployeeData with specified parameters
     */
    private EorEmployeeData createEorEmployeeData(Integer eorEmployeeId, Integer employeeTypeId) {
        EorEmployeeData data = new EorEmployeeData();
        data.setEorEmployeeId(eorEmployeeId);
        data.setEmployeeTypeId(employeeTypeId);
        return data;
    }

    // ==================== enrichTimecardCreationDto Tests ====================

    @Nested
    @DisplayName("enrichTimecardCreationDto Tests")
    class EnrichTimecardCreationDtoTests {

        @Test
        @DisplayName("Should return null when timecardCreationDto is null")
        void shouldReturnNull_WhenTimecardCreationDtoIsNull() throws Exception {
            // When
            TimecardCreationDto result = crewTimecardService.enrichTimecardCreationDto(null);

            // Then
            assertThat(result).isNull();
            verify(eorEmployeeDao, never()).getEorEmployeeDataByIds(anyList());
        }

        @Test
        @DisplayName("Should return same dto when tcPayrollInput is null")
        void shouldReturnSameDto_WhenTcPayrollInputIsNull() throws Exception {
            // Given
            timecardCreationDto.setTcPayrollInputDto(null);

            // When
            TimecardCreationDto result = crewTimecardService.enrichTimecardCreationDto(timecardCreationDto);

            // Then
            assertThat(result).isSameAs(timecardCreationDto);
            verify(eorEmployeeDao, never()).getEorEmployeeDataByIds(anyList());
        }

        @Test
        @DisplayName("Should return same dto when timecards list is null")
        void shouldReturnSameDto_WhenTimecardsListIsNull() throws Exception {
            // Given
            timecardCreationDto.setTcPayrollInputDto(tcPayrollInputDto);
            tcPayrollInputDto.setTimecards(null);

            // When
            TimecardCreationDto result = crewTimecardService.enrichTimecardCreationDto(timecardCreationDto);

            // Then
            assertThat(result).isSameAs(timecardCreationDto);
            verify(eorEmployeeDao, never()).getEorEmployeeDataByIds(anyList());
        }

        @Test
        @DisplayName("Should return same dto when timecards list is empty")
        void shouldReturnSameDto_WhenTimecardsListIsEmpty() throws Exception {
            // Given
            timecardCreationDto.setTcPayrollInputDto(tcPayrollInputDto);
            tcPayrollInputDto.setTimecards(Collections.emptyList());

            // When
            TimecardCreationDto result = crewTimecardService.enrichTimecardCreationDto(timecardCreationDto);

            // Then
            assertThat(result).isSameAs(timecardCreationDto);
            verify(eorEmployeeDao, never()).getEorEmployeeDataByIds(anyList());
        }

        @Test
        @DisplayName("Should not enrich when employee is null")
        void shouldNotEnrich_WhenEmployeeIsNull() throws Exception {
            // Given
            PayrollInputCrewTimecardDto timecard = createTimecardDto(null);
            tcPayrollInputDto.setTimecards(Collections.singletonList(timecard));
            timecardCreationDto.setTcPayrollInputDto(tcPayrollInputDto);

            // When
            TimecardCreationDto result = crewTimecardService.enrichTimecardCreationDto(timecardCreationDto);

            // Then
            assertThat(result).isSameAs(timecardCreationDto);
            verify(eorEmployeeDao, never()).getEorEmployeeDataByIds(anyList());
        }

        @Test
        @DisplayName("Should not enrich when employeeTypeId already exists")
        void shouldNotEnrich_WhenEmployeeTypeIdAlreadyExists() throws Exception {
            // Given
            PayrollInputCrewTimecardDto.EmployeeDto employee = createEmployeeDto(1001, 5);
            PayrollInputCrewTimecardDto timecard = createTimecardDto(employee);
            tcPayrollInputDto.setTimecards(Collections.singletonList(timecard));
            timecardCreationDto.setTcPayrollInputDto(tcPayrollInputDto);

            // When
            TimecardCreationDto result = crewTimecardService.enrichTimecardCreationDto(timecardCreationDto);

            // Then
            assertThat(result).isSameAs(timecardCreationDto);
            assertThat(employee.getEmployeeTypeId()).isEqualTo(5);
            verify(eorEmployeeDao, never()).getEorEmployeeDataByIds(anyList());
        }

        @Test
        @DisplayName("Should not enrich when eorEmployeeId is null")
        void shouldNotEnrich_WhenEorEmployeeIdIsNull() throws Exception {
            // Given
            PayrollInputCrewTimecardDto.EmployeeDto employee = createEmployeeDto(null, null);
            PayrollInputCrewTimecardDto timecard = createTimecardDto(employee);
            tcPayrollInputDto.setTimecards(Collections.singletonList(timecard));
            timecardCreationDto.setTcPayrollInputDto(tcPayrollInputDto);

            // When
            TimecardCreationDto result = crewTimecardService.enrichTimecardCreationDto(timecardCreationDto);

            // Then
            assertThat(result).isSameAs(timecardCreationDto);
            assertThat(employee.getEmployeeTypeId()).isNull();
            verify(eorEmployeeDao, never()).getEorEmployeeDataByIds(anyList());
        }

        @Test
        @DisplayName("Should enrich only employees missing employeeTypeId in mixed scenario")
        void shouldEnrichOnlyMissingEmployees_InMixedScenario() throws Exception {
            // Given
            Integer eorEmployeeId1 = 1001;
            Integer eorEmployeeId2 = 1002;
            Integer existingEmployeeTypeId = 5;
            Integer newEmployeeTypeId = 7;

            // Employee 1 already has employeeTypeId
            PayrollInputCrewTimecardDto.EmployeeDto employee1 = createEmployeeDto(eorEmployeeId1, existingEmployeeTypeId);
            // Employee 2 needs enrichment
            PayrollInputCrewTimecardDto.EmployeeDto employee2 = createEmployeeDto(eorEmployeeId2, null);

            List<PayrollInputCrewTimecardDto> timecards = Arrays.asList(
                    createTimecardDto(employee1),
                    createTimecardDto(employee2)
            );

            tcPayrollInputDto.setTimecards(timecards);
            timecardCreationDto.setTcPayrollInputDto(tcPayrollInputDto);

            Map<Integer, EorEmployeeData> employeeDataMap = new HashMap<>();
            employeeDataMap.put(eorEmployeeId2, createEorEmployeeData(eorEmployeeId2, newEmployeeTypeId));

            when(eorEmployeeDao.getEorEmployeeDataByIds(Collections.singletonList(eorEmployeeId2)))
                    .thenReturn(employeeDataMap);

            // When
            TimecardCreationDto result = crewTimecardService.enrichTimecardCreationDto(timecardCreationDto);

            // Then
            assertThat(result).isSameAs(timecardCreationDto);
            assertThat(employee1.getEmployeeTypeId()).isEqualTo(existingEmployeeTypeId); // Unchanged
            assertThat(employee2.getEmployeeTypeId()).isEqualTo(newEmployeeTypeId); // Enriched
            verify(eorEmployeeDao, times(1)).getEorEmployeeDataByIds(Collections.singletonList(eorEmployeeId2));
        }

        @Test
        @DisplayName("Should handle when EorEmployeeData is not found in map")
        void shouldHandleGracefully_WhenEorEmployeeDataNotFound() throws Exception {
            // Given
            Integer eorEmployeeId = 1001;

            PayrollInputCrewTimecardDto.EmployeeDto employee = createEmployeeDto(eorEmployeeId, null);
            PayrollInputCrewTimecardDto timecard = createTimecardDto(employee);
            tcPayrollInputDto.setTimecards(Collections.singletonList(timecard));
            timecardCreationDto.setTcPayrollInputDto(tcPayrollInputDto);

            // Return empty map (no data found)
            when(eorEmployeeDao.getEorEmployeeDataByIds(Collections.singletonList(eorEmployeeId)))
                    .thenReturn(Collections.emptyMap());

            // When
            TimecardCreationDto result = crewTimecardService.enrichTimecardCreationDto(timecardCreationDto);

            // Then
            assertThat(result).isSameAs(timecardCreationDto);
            assertThat(employee.getEmployeeTypeId()).isNull(); // Should remain null
            verify(eorEmployeeDao, times(1)).getEorEmployeeDataByIds(Collections.singletonList(eorEmployeeId));
        }

        @Test
        @DisplayName("Should propagate exception from DAO")
        void shouldPropagateException_WhenDaoFails() {
            // Given
            Integer eorEmployeeId = 1001;

            PayrollInputCrewTimecardDto.EmployeeDto employee = createEmployeeDto(eorEmployeeId, null);
            PayrollInputCrewTimecardDto timecard = createTimecardDto(employee);
            tcPayrollInputDto.setTimecards(Collections.singletonList(timecard));
            timecardCreationDto.setTcPayrollInputDto(tcPayrollInputDto);

            when(eorEmployeeDao.getEorEmployeeDataByIds(Collections.singletonList(eorEmployeeId)))
                    .thenThrow(new RuntimeException("Database connection failed"));

            // When/Then
            try {
                crewTimecardService.enrichTimecardCreationDto(timecardCreationDto);
            } catch (Exception e) {
                assertThat(e).isInstanceOf(RuntimeException.class);
                assertThat(e.getMessage()).isEqualTo("Database connection failed");
            }

            verify(eorEmployeeDao, times(1)).getEorEmployeeDataByIds(Collections.singletonList(eorEmployeeId));
        }

        @Test
        @DisplayName("Should not modify timecards list structure")
        void shouldNotModifyListStructure_WhenEnrichingData() throws Exception {
            // Given
            PayrollInputCrewTimecardDto.EmployeeDto employee = createEmployeeDto(1001, null);
            PayrollInputCrewTimecardDto timecard = createTimecardDto(employee);
            List<PayrollInputCrewTimecardDto> originalTimecards = Collections.singletonList(timecard);

            tcPayrollInputDto.setTimecards(originalTimecards);
            timecardCreationDto.setTcPayrollInputDto(tcPayrollInputDto);

            Map<Integer, EorEmployeeData> employeeDataMap = new HashMap<>();
            employeeDataMap.put(1001, createEorEmployeeData(1001, 5));

            when(eorEmployeeDao.getEorEmployeeDataByIds(anyList()))
                    .thenReturn(employeeDataMap);

            // When
            crewTimecardService.enrichTimecardCreationDto(timecardCreationDto);

            // Then
            assertThat(tcPayrollInputDto.getTimecards()).isSameAs(originalTimecards);
            assertThat(tcPayrollInputDto.getTimecards().size()).isEqualTo(1);
        }
    }
}

