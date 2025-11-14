package com.capspay.controller.setup;

import com.capspay.dto.setup.FeePeriodDto;
import com.capspay.service.setup.FeePeriodService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.hibernate.validator.messageinterpolation.ParameterMessageInterpolator;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.validation.beanvalidation.LocalValidatorFactoryBean;

import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

import static org.hamcrest.Matchers.hasSize;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * Test class for FeePeriodController
 * Tests all REST endpoints with positive and negative scenarios
 *
 * @author CAPSPay
 */
@ExtendWith(MockitoExtension.class)
class FeePeriodControllerTest {

    private MockMvc mockMvc;

    private ObjectMapper objectMapper;

    @Mock
    private FeePeriodService feePeriodService;

    @InjectMocks
    private FeePeriodController feePeriodController;

    private SimpleDateFormat dateFormat;

    @BeforeEach
    void setUp() {
        // Configure validator to avoid EL dependency
        LocalValidatorFactoryBean validatorFactoryBean = new LocalValidatorFactoryBean();
        validatorFactoryBean.setMessageInterpolator(new ParameterMessageInterpolator());
        validatorFactoryBean.afterPropertiesSet();

        // Build MockMvc with validator support for @Valid annotation
        mockMvc = MockMvcBuilders.standaloneSetup(feePeriodController)
                .setValidator(validatorFactoryBean)
                .build();

        objectMapper = new ObjectMapper();
        dateFormat = new SimpleDateFormat("yyyy-MM-dd");
    }

    /**
     * Test getFeePeriodList endpoint with no year filter - success scenario
     */
    @Test
    void getFeePeriodList_withoutYearFilter_shouldReturnAllPeriods() throws Exception {
        // Arrange
        List<FeePeriodDto> feePeriodList = Arrays.asList(
                createFeePeriod(1, "2024-01-01", "2024-12-31", "10000.00"),
                createFeePeriod(2, "2025-01-01", "2025-12-31", "15000.00")
        );

        when(feePeriodService.getFeePeriodList(null)).thenReturn(feePeriodList);

        // Act & Assert
        mockMvc.perform(get("/feePeriodController/getFeePeriodList")
                        .header("Accept", "application/json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Fee periods retrieved successfully"))
                .andExpect(jsonPath("$.data").isArray())
                .andExpect(jsonPath("$.data", hasSize(2)))
                .andExpect(jsonPath("$.data[0].feePeriodId").value(1))
                .andExpect(jsonPath("$.data[1].feePeriodId").value(2));

        verify(feePeriodService).getFeePeriodList(null);
    }

    /**
     * Test getFeePeriodList endpoint with year filter - success scenario
     */
    @Test
    void getFeePeriodList_withYearFilter_shouldReturnFilteredPeriods() throws Exception {
        // Arrange
        Integer year = 2024;
        List<FeePeriodDto> feePeriodList = Collections.singletonList(
                createFeePeriod(1, "2024-01-01", "2024-12-31", "10000.00")
        );

        when(feePeriodService.getFeePeriodList(year)).thenReturn(feePeriodList);

        // Act & Assert
        mockMvc.perform(get("/feePeriodController/getFeePeriodList")
                        .param("year", year.toString())
                        .header("Accept", "application/json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Fee periods retrieved successfully"))
                .andExpect(jsonPath("$.data").isArray())
                .andExpect(jsonPath("$.data", hasSize(1)))
                .andExpect(jsonPath("$.data[0].feePeriodId").value(1));

        verify(feePeriodService).getFeePeriodList(year);
    }

    /**
     * Test getFeePeriodList endpoint - exception scenario
     */
    @Test
    void getFeePeriodList_whenExceptionThrown_shouldReturnErrorResponse() throws Exception {
        // Arrange
        when(feePeriodService.getFeePeriodList(null))
                .thenThrow(new RuntimeException("Database connection failed"));

        // Act & Assert
        mockMvc.perform(get("/feePeriodController/getFeePeriodList")
                        .header("Accept", "application/json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("Error retrieving fee periods: Database connection failed"));

        verify(feePeriodService).getFeePeriodList(null);
    }

    /**
     * Test getFeePeriodList endpoint - empty list scenario
     */
    @Test
    void getFeePeriodList_whenNoPeriodsFound_shouldReturnEmptyList() throws Exception {
        // Arrange
        when(feePeriodService.getFeePeriodList(null)).thenReturn(Collections.emptyList());

        // Act & Assert
        mockMvc.perform(get("/feePeriodController/getFeePeriodList")
                        .header("Accept", "application/json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Fee periods retrieved successfully"))
                .andExpect(jsonPath("$.data").isArray())
                .andExpect(jsonPath("$.data", hasSize(0)));

        verify(feePeriodService).getFeePeriodList(null);
    }

    /**
     * Test getDistinctYears endpoint - success scenario
     */
    @Test
    void getDistinctYears_shouldReturnYearsList() throws Exception {
        // Arrange
        List<Integer> years = Arrays.asList(2024, 2025, 2026);
        when(feePeriodService.getDistinctYears()).thenReturn(years);

        // Act & Assert
        mockMvc.perform(get("/feePeriodController/getDistinctYears")
                        .header("Accept", "application/json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Distinct years retrieved successfully"))
                .andExpect(jsonPath("$.data").isArray())
                .andExpect(jsonPath("$.data", hasSize(3)))
                .andExpect(jsonPath("$.data[0]").value(2024))
                .andExpect(jsonPath("$.data[1]").value(2025))
                .andExpect(jsonPath("$.data[2]").value(2026));

        verify(feePeriodService).getDistinctYears();
    }

    /**
     * Test getDistinctYears endpoint - exception scenario
     */
    @Test
    void getDistinctYears_whenExceptionThrown_shouldReturnErrorResponse() throws Exception {
        // Arrange
        when(feePeriodService.getDistinctYears())
                .thenThrow(new RuntimeException("Failed to retrieve years"));

        // Act & Assert
        mockMvc.perform(get("/feePeriodController/getDistinctYears")
                        .header("Accept", "application/json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("Error retrieving distinct years: Failed to retrieve years"));

        verify(feePeriodService).getDistinctYears();
    }

    /**
     * Test getDistinctYears endpoint - empty list scenario
     */
    @Test
    void getDistinctYears_whenNoYearsFound_shouldReturnEmptyList() throws Exception {
        // Arrange
        when(feePeriodService.getDistinctYears()).thenReturn(Collections.emptyList());

        // Act & Assert
        mockMvc.perform(get("/feePeriodController/getDistinctYears")
                        .header("Accept", "application/json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Distinct years retrieved successfully"))
                .andExpect(jsonPath("$.data").isArray())
                .andExpect(jsonPath("$.data", hasSize(0)));

        verify(feePeriodService).getDistinctYears();
    }

    /**
     * Test createFeePeriod endpoint - success scenario
     */
    @Test
    void createFeePeriod_withValidData_shouldReturnCreatedPeriod() throws Exception {
        // Arrange
        FeePeriodDto inputDto = createFeePeriod(null, "2024-01-01", "2024-12-31", "10000.00");
        FeePeriodDto createdDto = createFeePeriod(1, "2024-01-01", "2024-12-31", "10000.00");

        when(feePeriodService.createFeePeriod(any(FeePeriodDto.class))).thenReturn(createdDto);

        // Act & Assert
        mockMvc.perform(post("/feePeriodController/createFeePeriod")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(inputDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Fee period created successfully"))
                .andExpect(jsonPath("$.data.feePeriodId").value(1))
                .andExpect(jsonPath("$.data.capAmount").value(10000.00));

        verify(feePeriodService).createFeePeriod(any(FeePeriodDto.class));
    }

    /**
     * Test createFeePeriod endpoint - exception scenario
     */
    @Test
    void createFeePeriod_whenExceptionThrown_shouldReturnErrorResponse() throws Exception {
        // Arrange
        FeePeriodDto inputDto = createFeePeriod(null, "2024-01-01", "2024-12-31", "10000.00");

        when(feePeriodService.createFeePeriod(any(FeePeriodDto.class)))
                .thenThrow(new RuntimeException("Duplicate fee period"));

        // Act & Assert
        mockMvc.perform(post("/feePeriodController/createFeePeriod")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(inputDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("Error creating fee period: Duplicate fee period"));

        verify(feePeriodService).createFeePeriod(any(FeePeriodDto.class));
    }

    /**
     * Test createFeePeriod endpoint - validation error scenario
     * With @Valid annotation, validation errors are caught at controller level
     * Service is never called when validation fails
     */
    @Test
    void createFeePeriod_withInvalidData_shouldHandleValidationError() throws Exception {
        // Arrange
        FeePeriodDto inputDto = new FeePeriodDto();
        // Missing required fields - will fail @Valid validation

        // Act & Assert
        mockMvc.perform(post("/feePeriodController/createFeePeriod")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(inputDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("Validation failed")));

        // Verify service was never called due to validation failure at controller level
        verify(feePeriodService, never()).createFeePeriod(any(FeePeriodDto.class));
    }

    /**
     * Test updateFeePeriod endpoint - success scenario
     */
    @Test
    void updateFeePeriod_withValidData_shouldReturnUpdatedPeriod() throws Exception {
        // Arrange
        FeePeriodDto inputDto = createFeePeriod(1, "2024-01-01", "2024-12-31", "15000.00");
        FeePeriodDto updatedDto = createFeePeriod(1, "2024-01-01", "2024-12-31", "15000.00");
        updatedDto.setUpdateCount(1);

        when(feePeriodService.updateFeePeriod(any(FeePeriodDto.class))).thenReturn(updatedDto);

        // Act & Assert
        mockMvc.perform(put("/feePeriodController/updateFeePeriod")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(inputDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Fee period updated successfully"))
                .andExpect(jsonPath("$.data.feePeriodId").value(1))
                .andExpect(jsonPath("$.data.capAmount").value(15000.00))
                .andExpect(jsonPath("$.data.updateCount").value(1));

        verify(feePeriodService).updateFeePeriod(any(FeePeriodDto.class));
    }

    /**
     * Test updateFeePeriod endpoint - exception scenario
     */
    @Test
    void updateFeePeriod_whenExceptionThrown_shouldReturnErrorResponse() throws Exception {
        // Arrange
        FeePeriodDto inputDto = createFeePeriod(1, "2024-01-01", "2024-12-31", "15000.00");

        when(feePeriodService.updateFeePeriod(any(FeePeriodDto.class)))
                .thenThrow(new RuntimeException("Fee period not found"));

        // Act & Assert
        mockMvc.perform(put("/feePeriodController/updateFeePeriod")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(inputDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("Error updating fee period: Fee period not found"));

        verify(feePeriodService).updateFeePeriod(any(FeePeriodDto.class));
    }

    /**
     * Test updateFeePeriod endpoint - optimistic locking scenario
     */
    @Test
    void updateFeePeriod_withStaleData_shouldReturnErrorResponse() throws Exception {
        // Arrange
        FeePeriodDto inputDto = createFeePeriod(1, "2024-01-01", "2024-12-31", "15000.00");

        when(feePeriodService.updateFeePeriod(any(FeePeriodDto.class)))
                .thenThrow(new RuntimeException("Update count mismatch"));

        // Act & Assert
        mockMvc.perform(put("/feePeriodController/updateFeePeriod")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(inputDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("Error updating fee period: Update count mismatch"));

        verify(feePeriodService).updateFeePeriod(any(FeePeriodDto.class));
    }

    /**
     * Test deleteFeePeriod endpoint - success scenario
     */
    @Test
    void deleteFeePeriod_withValidId_shouldReturnSuccessResponse() throws Exception {
        // Arrange
        Integer feePeriodId = 1;
        doNothing().when(feePeriodService).deleteFeePeriod(feePeriodId);

        // Act & Assert
        mockMvc.perform(delete("/feePeriodController/deleteFeePeriod")
                        .param("feePeriodId", feePeriodId.toString())
                        .header("Accept", "application/json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Fee period deleted successfully"));

        verify(feePeriodService).deleteFeePeriod(feePeriodId);
    }

    /**
     * Test deleteFeePeriod endpoint - exception scenario
     */
    @Test
    void deleteFeePeriod_whenExceptionThrown_shouldReturnErrorResponse() throws Exception {
        // Arrange
        Integer feePeriodId = 999;
        doThrow(new RuntimeException("Fee period not found"))
                .when(feePeriodService).deleteFeePeriod(feePeriodId);

        // Act & Assert
        mockMvc.perform(delete("/feePeriodController/deleteFeePeriod")
                        .param("feePeriodId", feePeriodId.toString())
                        .header("Accept", "application/json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("Error deleting fee period: Fee period not found"));

        verify(feePeriodService).deleteFeePeriod(feePeriodId);
    }

    // ==================== JSR-303 BEAN VALIDATION TESTS ====================

    /**
     * Test createFeePeriod endpoint - null startDate validation
     */
    @Test
    void createFeePeriod_withNullStartDate_shouldReturnValidationError() throws Exception {
        // Arrange
        FeePeriodDto inputDto = new FeePeriodDto();
        inputDto.setStartDate(null); // Invalid - @NotNull
        inputDto.setEndDate(dateFormat.parse("2024-12-31"));
        inputDto.setCapAmount(new BigDecimal("10000.00"));

        // Act & Assert
        mockMvc.perform(post("/feePeriodController/createFeePeriod")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(inputDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("startDate")));

        verify(feePeriodService, never()).createFeePeriod(any());
    }

    /**
     * Test createFeePeriod endpoint - null endDate validation
     */
    @Test
    void createFeePeriod_withNullEndDate_shouldReturnValidationError() throws Exception {
        // Arrange
        FeePeriodDto inputDto = new FeePeriodDto();
        inputDto.setStartDate(dateFormat.parse("2024-01-01"));
        inputDto.setEndDate(null); // Invalid - @NotNull
        inputDto.setCapAmount(new BigDecimal("10000.00"));

        // Act & Assert
        mockMvc.perform(post("/feePeriodController/createFeePeriod")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(inputDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("endDate")));

        verify(feePeriodService, never()).createFeePeriod(any());
    }

    /**
     * Test createFeePeriod endpoint - null capAmount validation
     */
    @Test
    void createFeePeriod_withNullCapAmount_shouldReturnValidationError() throws Exception {
        // Arrange
        FeePeriodDto inputDto = new FeePeriodDto();
        inputDto.setStartDate(dateFormat.parse("2024-01-01"));
        inputDto.setEndDate(dateFormat.parse("2024-12-31"));
        inputDto.setCapAmount(null); // Invalid - @NotNull

        // Act & Assert
        mockMvc.perform(post("/feePeriodController/createFeePeriod")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(inputDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("capAmount")));

        verify(feePeriodService, never()).createFeePeriod(any());
    }

    /**
     * Test createFeePeriod endpoint - negative capAmount validation
     */
    @Test
    void createFeePeriod_withNegativeCapAmount_shouldReturnValidationError() throws Exception {
        // Arrange
        FeePeriodDto inputDto = new FeePeriodDto();
        inputDto.setStartDate(dateFormat.parse("2024-01-01"));
        inputDto.setEndDate(dateFormat.parse("2024-12-31"));
        inputDto.setCapAmount(new BigDecimal("-100.00")); // Invalid - @DecimalMin

        // Act & Assert
        mockMvc.perform(post("/feePeriodController/createFeePeriod")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(inputDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("capAmount")));

        verify(feePeriodService, never()).createFeePeriod(any());
    }

    /**
     * Test createFeePeriod endpoint - multiple validation errors
     */
    @Test
    void createFeePeriod_withMultipleValidationErrors_shouldReturnAllErrors() throws Exception {
        // Arrange
        FeePeriodDto inputDto = new FeePeriodDto();
        inputDto.setStartDate(null); // Invalid
        inputDto.setEndDate(null); // Invalid
        inputDto.setCapAmount(null); // Invalid

        // Act & Assert
        mockMvc.perform(post("/feePeriodController/createFeePeriod")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(inputDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("startDate")))
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("endDate")))
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("capAmount")));

        verify(feePeriodService, never()).createFeePeriod(any());
    }

    /**
     * Test updateFeePeriod endpoint - null startDate validation
     */
    @Test
    void updateFeePeriod_withNullStartDate_shouldReturnValidationError() throws Exception {
        // Arrange
        FeePeriodDto inputDto = new FeePeriodDto();
        inputDto.setFeePeriodId(1);
        inputDto.setStartDate(null); // Invalid - @NotNull
        inputDto.setEndDate(dateFormat.parse("2024-12-31"));
        inputDto.setCapAmount(new BigDecimal("10000.00"));

        // Act & Assert
        mockMvc.perform(put("/feePeriodController/updateFeePeriod")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(inputDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("startDate")));

        verify(feePeriodService, never()).updateFeePeriod(any());
    }

    /**
     * Test updateFeePeriod endpoint - negative capAmount validation
     */
    @Test
    void updateFeePeriod_withNegativeCapAmount_shouldReturnValidationError() throws Exception {
        // Arrange
        FeePeriodDto inputDto = new FeePeriodDto();
        inputDto.setFeePeriodId(1);
        inputDto.setStartDate(dateFormat.parse("2024-01-01"));
        inputDto.setEndDate(dateFormat.parse("2024-12-31"));
        inputDto.setCapAmount(new BigDecimal("-500.00")); // Invalid - @DecimalMin

        // Act & Assert
        mockMvc.perform(put("/feePeriodController/updateFeePeriod")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(inputDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("capAmount")));

        verify(feePeriodService, never()).updateFeePeriod(any());
    }

    /**
     * Test createFeePeriod endpoint - zero capAmount is valid
     */
    @Test
    void createFeePeriod_withZeroCapAmount_shouldBeValid() throws Exception {
        // Arrange
        FeePeriodDto inputDto = createFeePeriod(null, "2024-01-01", "2024-12-31", "0.00");
        FeePeriodDto createdDto = createFeePeriod(1, "2024-01-01", "2024-12-31", "0.00");

        when(feePeriodService.createFeePeriod(any(FeePeriodDto.class))).thenReturn(createdDto);

        // Act & Assert
        mockMvc.perform(post("/feePeriodController/createFeePeriod")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(inputDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.capAmount").value(0.00));

        verify(feePeriodService).createFeePeriod(any(FeePeriodDto.class));
    }

    // ==================== HELPER METHODS ====================

    /**
     * Helper method to create a FeePeriodDto for testing
     *
     * @param id        Fee period ID (can be null for new periods)
     * @param startDate Start date in yyyy-MM-dd format
     * @param endDate   End date in yyyy-MM-dd format
     * @param capAmount Cap amount as string
     * @return FeePeriodDto
     */
    private FeePeriodDto createFeePeriod(Integer id, String startDate, String endDate, String capAmount) {
        FeePeriodDto dto = new FeePeriodDto();
        dto.setFeePeriodId(id);

        try {
            dto.setStartDate(dateFormat.parse(startDate));
            dto.setEndDate(dateFormat.parse(endDate));
        } catch (Exception e) {
            // In real test, this shouldn't happen with valid test data
            throw new RuntimeException("Invalid date format in test data", e);
        }

        dto.setCapAmount(new BigDecimal(capAmount));
        dto.setDeleted(0);
        dto.setUpdateCount(0);

        return dto;
    }
}

