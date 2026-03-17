package com.capspay.controller.timecard;

import com.capspay.dto.timecard.TotalTrackingKeysUpdateDto;
import com.capspay.service.timecard.OneDaySagTimecardService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import java.util.Arrays;
import java.util.Collections;
import java.util.List;

import static org.hamcrest.Matchers.containsString;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * Test class for OneDaySagTimecardController
 * Tests REST endpoint with positive and negative scenarios
 */
@ExtendWith(MockitoExtension.class)
class OneDaySagTimecardControllerTest {

    private MockMvc mockMvc;

    private ObjectMapper objectMapper;

    @Mock
    private OneDaySagTimecardService oneDaySagTimecardService;

    @InjectMocks
    private OneDaySagTimecardController controller;

    @BeforeEach
    void setUp() {
        mockMvc = MockMvcBuilders.standaloneSetup(controller).build();
        objectMapper = new ObjectMapper();
    }

    @Test
    void updateBulkTotalTrackingKeys_shouldReturnSuccessForMultipleRows() throws Exception {
        // Arrange
        List<TotalTrackingKeysUpdateDto> dtoList = Arrays.asList(
                buildDto(100L, "GROSS", 1L, 2L),
                buildDto(100L, "EXPENSE", 10L));

        when(oneDaySagTimecardService.updateBulkTotalTrackingKeys(any())).thenReturn(3);

        // Act & Assert
        mockMvc.perform(post("/oneDaySagTimecardController/updateBulkTotalTrackingKeys")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(dtoList)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Tracking keys updated successfully"));
    }

    @Test
    void updateBulkTotalTrackingKeys_shouldReturnFailureWhenZeroRecordsUpdated() throws Exception {
        // Arrange
        List<TotalTrackingKeysUpdateDto> dtoList = Collections.singletonList(
                buildDto(100L, "GROSS", 1L));

        when(oneDaySagTimecardService.updateBulkTotalTrackingKeys(any())).thenReturn(0);

        // Act & Assert
        mockMvc.perform(post("/oneDaySagTimecardController/updateBulkTotalTrackingKeys")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(dtoList)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("No records were updated"));
    }

    @Test
    void updateBulkTotalTrackingKeys_shouldReturnErrorWhenServiceThrowsException() throws Exception {
        // Arrange
        List<TotalTrackingKeysUpdateDto> dtoList = Collections.singletonList(
                buildDto(100L, "GROSS", 1L));

        when(oneDaySagTimecardService.updateBulkTotalTrackingKeys(any()))
                .thenThrow(new RuntimeException("Database connection failed"));

        // Act & Assert
        mockMvc.perform(post("/oneDaySagTimecardController/updateBulkTotalTrackingKeys")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(dtoList)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value(containsString("Database connection failed")));
    }

    @Test
    void updateBulkTotalTrackingKeys_shouldAcceptDtoWithAllTrackingKeys() throws Exception {
        // Arrange
        TotalTrackingKeysUpdateDto dto = buildDto(100L, "GROSS", 1L);
        dto.setTk1Val("2103");
        dto.setTk2Val("DEPT-A");
        dto.setTk3Val("LOC-1");
        dto.setTk4Val("SUB-1");
        dto.setTk5Val("SET-1");

        when(oneDaySagTimecardService.updateBulkTotalTrackingKeys(any())).thenReturn(1);

        // Act & Assert
        mockMvc.perform(post("/oneDaySagTimecardController/updateBulkTotalTrackingKeys")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Collections.singletonList(dto))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Tracking keys updated successfully"));

        verify(oneDaySagTimecardService).updateBulkTotalTrackingKeys(any());
    }

    private TotalTrackingKeysUpdateDto buildDto(Long timecardHeaderId, String sourceType, Long... sourceIds) {
        TotalTrackingKeysUpdateDto dto = new TotalTrackingKeysUpdateDto();
        dto.setTimecardHeaderId(timecardHeaderId);
        dto.setSourceType(sourceType);
        dto.setSourceIds(Arrays.asList(sourceIds));
        dto.setUpdatedBy("testUser");
        return dto;
    }
}
