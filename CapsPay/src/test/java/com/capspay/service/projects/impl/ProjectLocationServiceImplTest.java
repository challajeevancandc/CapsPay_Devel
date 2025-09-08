package com.capspay.service.projects.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.projects.ProjectLocationDao;
import com.capspay.dto.common.ProjectLocationResponse;
import com.capspay.dto.projects.LocationDto;
import com.capspay.dto.projects.ProjectLocationDataDto;
import com.capspay.utils.ApplicationConstants;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ProjectLocationServiceImplTest {

    @Mock
    private ProjectLocationDao projectLocationDao;

    @Mock
    private CommonDao commonDao;

    @InjectMocks
    private ProjectLocationServiceImpl projectLocationService;

    private ProjectLocationDataDto projectLocationDataDto;

    @BeforeEach
    void setUp() {
        projectLocationDataDto = new ProjectLocationDataDto();
        projectLocationDataDto.setProjectId(1);
        projectLocationDataDto.setUpdateUser(100);
        projectLocationDataDto.setIsExternalUser(0);
    }

    @Test
    void testSaveOrUpdateProjectLocations_NullInput_ReturnsEmptyList() {
        // Test with null input
        List<ProjectLocationResponse> result = projectLocationService.saveOrUpdateProjectLocations(null);
        assertTrue(result.isEmpty());
    }

    @Test
    void testSaveOrUpdateProjectLocations_EmptyLocationList_ReturnsEmptyList() {
        // Test with empty location list
        projectLocationDataDto.setLocationList(new ArrayList<>());

        List<ProjectLocationResponse> result = projectLocationService.saveOrUpdateProjectLocations(projectLocationDataDto);
        assertTrue(result.isEmpty());
    }

    @Test
    void testSaveOrUpdateProjectLocations_ExceedsLimitNonCapsPayOneSource_ReturnsEmptyList() {
        // Test with more than 4 locations for non-CapsPayOne source
        List<LocationDto> locationList = createLocationList(5);
        projectLocationDataDto.setLocationList(locationList);
        projectLocationDataDto.setSource("OtherSource");

        List<ProjectLocationResponse> result = projectLocationService.saveOrUpdateProjectLocations(projectLocationDataDto);
        assertTrue(result.isEmpty());
    }

    @Test
    void testSaveOrUpdateProjectLocations_ExceedsLimitCapsPayOneSource_ProcessesAll() {
        // Test with more than 4 locations for CapsPayOne source - should process all
        List<LocationDto> locationList = createLocationList(6);
        projectLocationDataDto.setLocationList(locationList);
        projectLocationDataDto.setSource(ApplicationConstants.CapsPayOneSource);

        // Only mock what's actually called for this test
        when(projectLocationDao.isLocationAvailable(anyInt(), anyInt(), anyInt())).thenReturn(1);
        when(projectLocationDao.getProjectLocationId(anyInt(), anyString(), anyInt())).thenReturn(null);

        List<ProjectLocationResponse> result = projectLocationService.saveOrUpdateProjectLocations(projectLocationDataDto);
        assertEquals(6, result.size());
        // All should fail due to address verification issues, but still be processed
        result.forEach(response -> assertEquals(0, response.getIsSuccess()));
        verify(projectLocationDao, times(6)).isLocationAvailable(anyInt(), anyInt(), anyInt());
    }

    @Test
    void testSaveOrUpdateProjectLocations_WithinLimitNonCapsPayOneSource_ProcessesAll() {
        // Test with 4 locations for non-CapsPayOne source - should process all
        List<LocationDto> locationList = createLocationList(4);
        projectLocationDataDto.setLocationList(locationList);
        projectLocationDataDto.setSource("OtherSource");

        // Only mock what's actually called for this test
        when(projectLocationDao.isLocationAvailable(anyInt(), anyInt(), anyInt())).thenReturn(1);
        when(projectLocationDao.getProjectLocationId(anyInt(), anyString(), anyInt())).thenReturn(null);

        List<ProjectLocationResponse> result = projectLocationService.saveOrUpdateProjectLocations(projectLocationDataDto);
        assertEquals(4, result.size());
        // All should fail due to address verification issues, but still be processed
        result.forEach(response -> assertEquals(0, response.getIsSuccess()));
        verify(projectLocationDao, times(4)).isLocationAvailable(anyInt(), anyInt(), anyInt());
    }

    private List<LocationDto> createLocationList(int count) {
        List<LocationDto> locationList = new ArrayList<>();
        for (int i = 1; i <= count; i++) {
            locationList.add(createLocationDto(i, "1234" + i));
        }
        return locationList;
    }

    private LocationDto createLocationDto(int locationId, String zip) {
        LocationDto location = new LocationDto();
        location.setLocationId(locationId);
        location.setZip(zip);
        location.setAddress1("123 Main St");
        location.setCity("Test City");
        location.setState("NY");
        location.setCountry("US");
        location.setDeleted(0);
        return location;
    }
}
