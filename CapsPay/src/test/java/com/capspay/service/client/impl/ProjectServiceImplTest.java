package com.capspay.service.client.impl;

import static org.assertj.core.api.Assertions.*;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;


import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

import com.capspay.dto.eor.EorRecordDto;
import com.capspay.dto.eor.EorSearchRequestDto;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.setup.ContractDao;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.projects.LocationDto;
import com.capspay.dto.combo.LookupComboDto;
import com.capspay.service.projects.BatchService;
import com.capspay.service.system.LookupService;

/**
 * Unit tests for ProjectServiceImpl.projectValidations method focusing on Project Location validation logic
 */
@ExtendWith(MockitoExtension.class)
public class ProjectServiceImplTest {

    @Mock
    private ProjectDao projectDao;

    @Mock
    private ContractDao contractDao;

    @Mock
    private BatchService batchService;

    @Mock
    private LookupService lookupService;

    @InjectMocks
    private ProjectServiceImpl projectServiceImpl;

    private ProjectDto projectDto;

    private EorSearchRequestDto requestDto;

    @BeforeEach
    public void setUp() {
        projectDto = new ProjectDto();
        projectDto.setClientId(1);
        projectDto.setProjectName("Test Project");
        projectDto.setJobNumber("TEST001");
        projectDto.setIsActive(1);
        projectDto.setIsTaxIncentiveProject(1);
        projectDto.setContractTypeId(1);
        projectDto.setUpdateUser(1);
        projectDto.setTrackingKeySetId(1);
        projectDto.setReportGroupId(1);
        projectDto.setDepartmentId(1);
        projectDto.setIsExternalUser(0);
        projectDto.setEorId(1);
        requestDto = new EorSearchRequestDto();
        requestDto.setClientId(123);
    }

    @Test
    public void testProjectLocationValidation_NullLocationList_NonCapsPayOneSource() throws Exception {
        // Arrange
        projectDto.setProjectLocationList(null);
        projectDto.setSource("ExternalSource");

        // Mock dependencies needed for this test to reach deeper validation
        when(contractDao.validateContractTypeId(anyInt(), anyInt(), any())).thenReturn(1);
        when(projectDao.checkClientId(anyInt())).thenReturn(1);
        when(batchService.getClientActiveStatus(any(), anyInt())).thenReturn(1);

        // Act
        String result = projectServiceImpl.projectValidations(projectDto);

        // Assert
        assertThat(result).isEqualTo("Found empty Project Location request");
    }

    @Test
    public void testProjectLocationValidation_NullLocationList_CapsPayOneSource() throws Exception {
        // Arrange
        projectDto.setProjectLocationList(null);
        projectDto.setSource("CapsPayOne");

        // Mock dependencies needed for this test to reach deeper validation
        when(contractDao.validateContractTypeId(anyInt(), anyInt(), any())).thenReturn(1);
        when(projectDao.checkClientId(anyInt())).thenReturn(1);
        when(batchService.getClientActiveStatus(any(), anyInt())).thenReturn(1);

        // Mock lookup service with valid lookup data
        List<LookupComboDto> mockLookupList = createMockLookupList();
        when(lookupService.getLookUpTableForProject(anyInt(), anyInt(), anyInt())).thenReturn(mockLookupList);

        // Act
        String result = projectServiceImpl.projectValidations(projectDto);

        // Assert
        assertThat(result).isEqualTo(""); // Should pass validation for CapsPayOne source
    }

    @Test
    public void testProjectLocationValidation_EmptyLocationList_NonCapsPayOneSource() throws Exception {
        // Arrange
        List<LocationDto> emptyLocationList = new ArrayList<>();
        projectDto.setProjectLocationList(emptyLocationList);
        projectDto.setSource("ExternalSource");

        // Mock dependencies needed for this test to reach deeper validation
        when(contractDao.validateContractTypeId(anyInt(), anyInt(), any())).thenReturn(1);
        when(projectDao.checkClientId(anyInt())).thenReturn(1);
        when(batchService.getClientActiveStatus(any(), anyInt())).thenReturn(1);

        // Act
        String result = projectServiceImpl.projectValidations(projectDto);

        // Assert
        assertThat(result).isEqualTo("Found empty Project Location request");
    }

    @Test
    public void testProjectLocationValidation_MoreThan4Locations_NonCapsPayOneSource() throws Exception {
        // Arrange
        List<LocationDto> locationList = createLocationList(5);
        projectDto.setProjectLocationList(locationList);
        projectDto.setSource("ExternalSource");

        // Mock dependencies needed for this test to reach project location validation
        when(contractDao.validateContractTypeId(anyInt(), anyInt(), any())).thenReturn(1);
        when(projectDao.checkClientId(anyInt())).thenReturn(1);
        when(batchService.getClientActiveStatus(any(), anyInt())).thenReturn(1);

        // Act
        String result = projectServiceImpl.projectValidations(projectDto);

        // Assert
        assertThat(result).isEqualTo("Only 4 Project Locations are allowed.");
    }

    @Test
    public void testProjectLocationValidation_Exactly4Locations_NonCapsPayOneSource() throws Exception {
        // Arrange
        List<LocationDto> locationList = createLocationList(4);
        projectDto.setProjectLocationList(locationList);
        projectDto.setSource("ExternalSource");

        // Mock dependencies needed for this test to pass location validation and continue
        when(contractDao.validateContractTypeId(anyInt(), anyInt(), any())).thenReturn(1);
        when(projectDao.checkClientId(anyInt())).thenReturn(1);
        when(batchService.getClientActiveStatus(any(), anyInt())).thenReturn(1);

        // Mock lookup service with valid lookup data
        List<LookupComboDto> mockLookupList = createMockLookupList();
        when(lookupService.getLookUpTableForProject(anyInt(), anyInt(), anyInt())).thenReturn(mockLookupList);

        // Act
        String result = projectServiceImpl.projectValidations(projectDto);

        // Assert
        assertThat(result).isEqualTo(""); // Should pass validation
    }

    @Test
    public void testProjectLocationValidation_NullSource_TreatedAsNonCapsPayOne() throws Exception {
        // Arrange
        List<LocationDto> locationList = createLocationList(5);
        projectDto.setProjectLocationList(locationList);
        projectDto.setSource(null);

        // Mock dependencies needed for this test to reach project location validation
        when(contractDao.validateContractTypeId(anyInt(), anyInt(), any())).thenReturn(1);
        when(projectDao.checkClientId(anyInt())).thenReturn(1);
        when(batchService.getClientActiveStatus(any(), anyInt())).thenReturn(1);

        // Act
        String result = projectServiceImpl.projectValidations(projectDto);

        // Assert
        assertThat(result).isEqualTo("Only 4 Project Locations are allowed.");
    }

    @Test
    public void testProjectLocationValidation_EmptySource_TreatedAsNonCapsPayOne() throws Exception {
        // Arrange
        List<LocationDto> locationList = createLocationList(5);
        projectDto.setProjectLocationList(locationList);
        projectDto.setSource("");

        // Mock dependencies needed for this test to reach project location validation
        when(contractDao.validateContractTypeId(anyInt(), anyInt(), any())).thenReturn(1);
        when(projectDao.checkClientId(anyInt())).thenReturn(1);
        when(batchService.getClientActiveStatus(any(), anyInt())).thenReturn(1);

        // Act
        String result = projectServiceImpl.projectValidations(projectDto);

        // Assert
        assertThat(result).isEqualTo("Only 4 Project Locations are allowed.");
    }

    @Test
    public void testProjectLocationValidation_NullLocationList_NullSource() throws Exception {
        // Arrange
        projectDto.setProjectLocationList(null);
        projectDto.setSource(null);

        // Mock dependencies needed for this test to reach deeper validation
        when(contractDao.validateContractTypeId(anyInt(), anyInt(), any())).thenReturn(1);
        when(projectDao.checkClientId(anyInt())).thenReturn(1);
        when(batchService.getClientActiveStatus(any(), anyInt())).thenReturn(1);

        // Act
        String result = projectServiceImpl.projectValidations(projectDto);

        // Assert
        assertThat(result).isEqualTo("Found empty Project Location request");
    }

    @Test
    public void testProjectLocationValidation_NullLocationList_EmptySource() throws Exception {
        // Arrange
        projectDto.setProjectLocationList(null);
        projectDto.setSource("");

        // Mock dependencies needed for this test to reach deeper validation
        when(contractDao.validateContractTypeId(anyInt(), anyInt(), any())).thenReturn(1);
        when(projectDao.checkClientId(anyInt())).thenReturn(1);
        when(batchService.getClientActiveStatus(any(), anyInt())).thenReturn(1);

        // Act
        String result = projectServiceImpl.projectValidations(projectDto);

        // Assert
        assertThat(result).isEqualTo("Found empty Project Location request");
    }

    @Test
    public void testProjectLocationValidation_CapsPayOneSource_SkipsLocationValidation() throws Exception {
        // Arrange - CapsPayOne source should skip all project location validation
        projectDto.setProjectLocationList(null); // Even null should pass
        projectDto.setSource("CapsPayOne");

        // Mock dependencies needed for validation to continue past location checks
        when(contractDao.validateContractTypeId(anyInt(), anyInt(), any())).thenReturn(1);
        when(projectDao.checkClientId(anyInt())).thenReturn(1);
        when(batchService.getClientActiveStatus(any(), anyInt())).thenReturn(1);

        // Mock lookup service with valid lookup data for remaining validations
        List<LookupComboDto> mockLookupList = createMockLookupList();
        when(lookupService.getLookUpTableForProject(anyInt(), anyInt(), anyInt())).thenReturn(mockLookupList);

        // Act
        String result = projectServiceImpl.projectValidations(projectDto);

        // Assert
        assertThat(result).isEqualTo(""); // Should pass validation
    }

    /**
     * Helper method to create a list of LocationDto objects
     *
     * @param count Number of locations to create
     * @return List of LocationDto objects
     */
    private List<LocationDto> createLocationList(int count) {
        List<LocationDto> locationList = new ArrayList<>();
        for (int i = 1; i <= count; i++) {
            LocationDto location = new LocationDto();
            location.setLocationId(i);
            location.setAddress1("Address " + i);
            location.setCity("City " + i);
            location.setState("State " + i);
            location.setCountry("US");
            location.setZip("1234" + i);
            locationList.add(location);
        }
        return locationList;
    }

    /**
     * Helper method to create mock lookup data
     * @return List of LookupComboDto objects for testing
     */
    private List<LookupComboDto> createMockLookupList() {
        List<LookupComboDto> mockLookupList = new ArrayList<>();

        LookupComboDto trackingKeyLookup = new LookupComboDto();
        trackingKeyLookup.setLookupId(1);
        trackingKeyLookup.setLookupName("TRACKING_KEY");
        mockLookupList.add(trackingKeyLookup);

        LookupComboDto reportGroupLookup = new LookupComboDto();
        reportGroupLookup.setLookupId(1);
        reportGroupLookup.setLookupName("REPORT_GROUP");
        mockLookupList.add(reportGroupLookup);

        LookupComboDto departmentLookup = new LookupComboDto();
        departmentLookup.setLookupId(1);
        departmentLookup.setLookupName("AM_DEPARTMENT");
        mockLookupList.add(departmentLookup);

        return mockLookupList;
    }

    @Test
    void testGetEorRecordList_withResults() throws Exception {
        // Arrange
        EorRecordDto record1 = new EorRecordDto();
        record1.setClientId(123);
        EorRecordDto record2 = new EorRecordDto();
        record2.setClientId(456);

        List<EorRecordDto> mockList = Arrays.asList(record1, record2);

        when(projectDao.getEorRecordList(requestDto)).thenReturn(mockList);

        // Act
        List<EorRecordDto> result = projectServiceImpl.getEorRecordList(requestDto);

        // Assert
        assertNotNull(result);
        assertEquals(2, result.size());
        assertEquals(123, result.get(0).getClientId());
    }

    @Test
    void testGetEorRecordList_withEmptyList() throws Exception {
        when(projectDao.getEorRecordList(requestDto)).thenReturn(Collections.emptyList());

        List<EorRecordDto> result = projectServiceImpl.getEorRecordList(requestDto);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void testGetEorRecordList_withNullResult() throws Exception {
        when(projectDao.getEorRecordList(requestDto)).thenReturn(null);

        List<EorRecordDto> result = projectServiceImpl.getEorRecordList(requestDto);

        assertNull(result);
    }

    @Test
    void testGetEorRecordList_loggingDisabled() throws Exception {
        EorRecordDto record = new EorRecordDto();
        record.setClientId(123);

        when(projectDao.getEorRecordList(requestDto)).thenReturn(Collections.singletonList(record));

        List<EorRecordDto> result = projectServiceImpl.getEorRecordList(requestDto);

        assertNotNull(result);
        assertEquals(1, result.size());
    }
}