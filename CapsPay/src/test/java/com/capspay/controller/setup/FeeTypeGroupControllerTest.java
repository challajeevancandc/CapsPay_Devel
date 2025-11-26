package com.capspay.controller.setup;

import com.capspay.dto.setup.FeeTypeGroupDto;
import com.capspay.dto.setup.SyncFeeTypeGroupsRequest;
import com.capspay.service.setup.FeeTypeGroupService;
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
import java.util.Date;
import java.util.List;

import static org.hamcrest.Matchers.hasSize;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * Test class for FeeTypeGroupController
 * Tests all REST endpoints with positive and negative scenarios
 *
 * @author CAPSPay
 */
@ExtendWith(MockitoExtension.class)
class FeeTypeGroupControllerTest {

    private MockMvc mockMvc;

    private ObjectMapper objectMapper;

    @Mock
    private FeeTypeGroupService feeTypeGroupService;

    @InjectMocks
    private FeeTypeGroupController feeTypeGroupController;

    @BeforeEach
    void setUp() {
        mockMvc = MockMvcBuilders.standaloneSetup(feeTypeGroupController).build();
        objectMapper = new ObjectMapper();
    }

    /**
     * Test getFeeTypeGroupList endpoint - success scenario
     */
    @Test
    void getFeeTypeGroupList_shouldReturnAllFeeTypeGroups() throws Exception {
        // Arrange
        List<FeeTypeGroupDto> feeTypeGroups = Arrays.asList(
                createFeeTypeGroup(1, 101),
                createFeeTypeGroup(2, 102)
        );

        when(feeTypeGroupService.getFeeTypeGroupList()).thenReturn(feeTypeGroups);

        // Act & Assert
        mockMvc.perform(get("/feeTypeGroupController/getFeeTypeGroupList")
                        .header("Accept", "application/json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Fee type groups retrieved successfully"))
                .andExpect(jsonPath("$.data").isArray())
                .andExpect(jsonPath("$.data", hasSize(2)))
                .andExpect(jsonPath("$.data[0].feeTypeGroupId").value(1))
                .andExpect(jsonPath("$.data[0].feeTypeId").value(101))
                .andExpect(jsonPath("$.data[1].feeTypeGroupId").value(2))
                .andExpect(jsonPath("$.data[1].feeTypeId").value(102));

        verify(feeTypeGroupService).getFeeTypeGroupList();
    }

    /**
     * Test getFeeTypeGroupList endpoint - empty list scenario
     */
    @Test
    void getFeeTypeGroupList_whenNoGroupsFound_shouldReturnEmptyList() throws Exception {
        // Arrange
        when(feeTypeGroupService.getFeeTypeGroupList()).thenReturn(Collections.emptyList());

        // Act & Assert
        mockMvc.perform(get("/feeTypeGroupController/getFeeTypeGroupList")
                        .header("Accept", "application/json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Fee type groups retrieved successfully"))
                .andExpect(jsonPath("$.data").isArray())
                .andExpect(jsonPath("$.data", hasSize(0)));

        verify(feeTypeGroupService).getFeeTypeGroupList();
    }

    /**
     * Test getFeeTypeGroupList endpoint - exception scenario
     */
    @Test
    void getFeeTypeGroupList_whenExceptionThrown_shouldReturnErrorResponse() throws Exception {
        // Arrange
        when(feeTypeGroupService.getFeeTypeGroupList())
                .thenThrow(new RuntimeException("Database connection failed"));

        // Act & Assert
        mockMvc.perform(get("/feeTypeGroupController/getFeeTypeGroupList")
                        .header("Accept", "application/json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("Error retrieving fee type groups: Database connection failed"));

        verify(feeTypeGroupService).getFeeTypeGroupList();
    }

    /**
     * Test getFeesNotAssociatedToFeeTypeGroup endpoint without feeTypeGroupId - success scenario
     */
    @Test
    void getFeesNotAssociatedToFeeTypeGroup_withoutFeeTypeGroupId_shouldReturnAvailableFees() throws Exception {
        // Arrange
        List<FeeTypeGroupDto> availableFees = Arrays.asList(
                createFeeTypeGroup(null, 201),
                createFeeTypeGroup(null, 202)
        );

        when(feeTypeGroupService.getFeesNotAssociatedToFeeTypeGroup(null)).thenReturn(availableFees);

        // Act & Assert
        mockMvc.perform(get("/feeTypeGroupController/getFeesNotAssociatedToFeeTypeGroup")
                        .header("Accept", "application/json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Available fee type groups retrieved successfully"))
                .andExpect(jsonPath("$.data").isArray())
                .andExpect(jsonPath("$.data", hasSize(2)))
                .andExpect(jsonPath("$.data[0].feeTypeId").value(201))
                .andExpect(jsonPath("$.data[1].feeTypeId").value(202));

        verify(feeTypeGroupService).getFeesNotAssociatedToFeeTypeGroup(isNull());
    }

    /**
     * Test getFeesNotAssociatedToFeeTypeGroup endpoint - empty list scenario
     */
    @Test
    void getFeesNotAssociatedToFeeTypeGroup_whenNoAvailableFeesFound_shouldReturnEmptyList() throws Exception {
        // Arrange
        when(feeTypeGroupService.getFeesNotAssociatedToFeeTypeGroup(null)).thenReturn(Collections.emptyList());

        // Act & Assert
        mockMvc.perform(get("/feeTypeGroupController/getFeesNotAssociatedToFeeTypeGroup")
                        .header("Accept", "application/json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Available fee type groups retrieved successfully"))
                .andExpect(jsonPath("$.data").isArray())
                .andExpect(jsonPath("$.data", hasSize(0)));

        verify(feeTypeGroupService).getFeesNotAssociatedToFeeTypeGroup(isNull());
    }

    /**
     * Test getFeesNotAssociatedToFeeTypeGroup endpoint - exception scenario
     */
    @Test
    void getFeesNotAssociatedToFeeTypeGroup_whenExceptionThrown_shouldReturnErrorResponse() throws Exception {
        // Arrange
        when(feeTypeGroupService.getFeesNotAssociatedToFeeTypeGroup(null))
                .thenThrow(new RuntimeException("Service error occurred"));

        // Act & Assert
        mockMvc.perform(get("/feeTypeGroupController/getFeesNotAssociatedToFeeTypeGroup")
                        .header("Accept", "application/json"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("Error retrieving available fee type groups: Service error occurred"));

        verify(feeTypeGroupService).getFeesNotAssociatedToFeeTypeGroup(isNull());
    }

    /**
     * Test syncFeeTypeGroups endpoint with valid fee type IDs - success scenario
     */
    @Test
    void syncFeeTypeGroups_withValidFeeTypeIds_shouldReturnSynchronizedGroups() throws Exception {
        // Arrange
        List<Integer> feeTypeIds = Arrays.asList(101, 102, 103);
        Integer userId = 1;
        SyncFeeTypeGroupsRequest request = new SyncFeeTypeGroupsRequest(feeTypeIds, userId);

        List<FeeTypeGroupDto> syncedGroups = Arrays.asList(
                createFeeTypeGroup(1, 101),
                createFeeTypeGroup(2, 102),
                createFeeTypeGroup(3, 103)
        );

        when(feeTypeGroupService.syncFeeTypeGroups(any(SyncFeeTypeGroupsRequest.class))).thenReturn(syncedGroups);

        // Act & Assert
        mockMvc.perform(post("/feeTypeGroupController/syncFeeTypeGroups")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Fee Type Groups synchronized successfully"))
                .andExpect(jsonPath("$.data").isArray())
                .andExpect(jsonPath("$.data", hasSize(3)))
                .andExpect(jsonPath("$.data[0].feeTypeGroupId").value(1))
                .andExpect(jsonPath("$.data[0].feeTypeId").value(101))
                .andExpect(jsonPath("$.data[1].feeTypeGroupId").value(2))
                .andExpect(jsonPath("$.data[1].feeTypeId").value(102))
                .andExpect(jsonPath("$.data[2].feeTypeGroupId").value(3))
                .andExpect(jsonPath("$.data[2].feeTypeId").value(103));

        verify(feeTypeGroupService).syncFeeTypeGroups(any(SyncFeeTypeGroupsRequest.class));
    }

    /**
     * Test syncFeeTypeGroups endpoint with empty list - success scenario
     */
    @Test
    void syncFeeTypeGroups_withEmptyList_shouldReturnEmptyResult() throws Exception {
        // Arrange
        List<Integer> feeTypeIds = Collections.emptyList();
        Integer userId = 1;
        SyncFeeTypeGroupsRequest request = new SyncFeeTypeGroupsRequest(feeTypeIds, userId);
        List<FeeTypeGroupDto> syncedGroups = Collections.emptyList();

        when(feeTypeGroupService.syncFeeTypeGroups(any(SyncFeeTypeGroupsRequest.class))).thenReturn(syncedGroups);

        // Act & Assert
        mockMvc.perform(post("/feeTypeGroupController/syncFeeTypeGroups")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Fee Type Groups synchronized successfully"))
                .andExpect(jsonPath("$.data").isArray())
                .andExpect(jsonPath("$.data", hasSize(0)));

        verify(feeTypeGroupService).syncFeeTypeGroups(any(SyncFeeTypeGroupsRequest.class));
    }

    /**
     * Test syncFeeTypeGroups endpoint - exception scenario
     */
    @Test
    void syncFeeTypeGroups_whenExceptionThrown_shouldReturnErrorResponse() throws Exception {
        // Arrange
        List<Integer> feeTypeIds = Arrays.asList(101, 102);
        Integer userId = 1;
        SyncFeeTypeGroupsRequest request = new SyncFeeTypeGroupsRequest(feeTypeIds, userId);

        when(feeTypeGroupService.syncFeeTypeGroups(any(SyncFeeTypeGroupsRequest.class)))
                .thenThrow(new RuntimeException("Synchronization failed"));

        // Act & Assert
        mockMvc.perform(post("/feeTypeGroupController/syncFeeTypeGroups")
                        .header("Accept", "application/json")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("Error synchronizing fee type groups: Synchronization failed"));

        verify(feeTypeGroupService).syncFeeTypeGroups(any(SyncFeeTypeGroupsRequest.class));
    }

    /**
     * Helper method to create a FeeTypeGroupDto for testing
     *
     * @param feeTypeGroupId Fee type group ID
     * @param feeTypeId      Fee type ID
     * @return FeeTypeGroupDto instance
     */
    private FeeTypeGroupDto createFeeTypeGroup(Integer feeTypeGroupId, Integer feeTypeId) {
        FeeTypeGroupDto dto = new FeeTypeGroupDto();
        dto.setFeeTypeGroupId(feeTypeGroupId);
        dto.setFeeTypeId(feeTypeId);
        dto.setDeleted(0);
        dto.setUpdateCount(0);
        dto.setCreateDatetime(new Date());
        dto.setCreateUser(1);
        dto.setUpdateDatetime(new Date());
        dto.setUpdateUser(1);
        return dto;
    }
}
