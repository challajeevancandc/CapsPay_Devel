package com.capspay.controller.projects;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.ProjectEventProducerFPSProxy;
import com.capspay.Kafka.service.ProjectLocationEventProducerFPSProxy;
import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.combo.ProjectLocationComboDto;
import com.capspay.dto.projects.ProjectEventDto;
import com.capspay.dto.projects.ProjectLocationDto;
import com.capspay.dto.projects.ProjectLocationEventDto;
import com.capspay.service.projects.ProjectLocationService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class ProjectLocationControllerTest {

    @Mock
    private ProjectLocationService projectLocationService;


    @Mock
    private ProjectLocationEventProducerFPSProxy projectLocationEventProducerFPSProxy;

    @Mock
    private ProjectEventProducerFPSProxy projectEventProducerFPSProxy;

    @InjectMocks
    private ProjectLocationController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void getProjectLocationListSuccess() throws Exception {
        List<ProjectLocationDto> mockList = createMockProjectLocationList();
        when(projectLocationService.getProjectLocationList(1, 0, false, 1))
                .thenReturn(mockList);

        List<ProjectLocationDto> result = controller.getProjectLocationList(1, 0, false, 1);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(projectLocationService, times(1)).getProjectLocationList(1, 0, false, 1);
    }

    @Test
    void getProjectLocationListEmptyResult() throws Exception {
        when(projectLocationService.getProjectLocationList(anyInt(), anyInt(), anyBoolean(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ProjectLocationDto> result = controller.getProjectLocationList(1, 0, false, 1);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getProjectLocationListNullResult() throws Exception {
        when(projectLocationService.getProjectLocationList(anyInt(), anyInt(), anyBoolean(), anyInt()))
                .thenReturn(null);

        List<ProjectLocationDto> result = controller.getProjectLocationList(1, 0, false, 1);

        assertNull(result);
    }

    @Test
    void getProjectLocationListAsExternalUser() throws Exception {
        List<ProjectLocationDto> mockList = createMockProjectLocationList();
        when(projectLocationService.getProjectLocationList(anyInt(), eq(1), anyBoolean(), anyInt()))
                .thenReturn(mockList);

        List<ProjectLocationDto> result = controller.getProjectLocationList(1, 1, false, 1);

        assertNotNull(result);
    }

    @Test
    void getProjectLocationListWithIncludeInactiveTrue() throws Exception {
        List<ProjectLocationDto> mockList = Arrays.asList(new ProjectLocationDto(), new ProjectLocationDto());
        when(projectLocationService.getProjectLocationList(anyInt(), anyInt(), anyBoolean(), anyInt()))
                .thenReturn(mockList);

        List<ProjectLocationDto> result = controller.getProjectLocationList(1, 0, true, 1);

        assertNotNull(result);
    }

    @Test
    void getProjectLocationListThrowsException() throws Exception {
        when(projectLocationService.getProjectLocationList(anyInt(), anyInt(), anyBoolean(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> {
            try {
                controller.getProjectLocationList(1, 0, false, 1);
            } catch (Exception e) {
                throw new RuntimeException(e);
            }
        });
    }

    @Test
    void getProjectLocationListWithNullProjectId() throws Exception {
        when(projectLocationService.getProjectLocationList(isNull(), anyInt(), anyBoolean(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ProjectLocationDto> result = controller.getProjectLocationList(null, 0, false, 1);

        assertNotNull(result);
    }

    @Test
    void getProjectLocationListWithInvalidProjectId() throws Exception {
        when(projectLocationService.getProjectLocationList(eq(-1), anyInt(), anyBoolean(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ProjectLocationDto> result = controller.getProjectLocationList(-1, 0, false, 1);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateProjectLocationCreateNewSuccess() throws Exception {
        ProjectLocationDto inputDto = new ProjectLocationDto();
        inputDto.setProjectId(1);
        inputDto.setLocationName("Test Location");

        ProjectLocationDto savedDto = new ProjectLocationDto();
        savedDto.setProjectLocationId(100);
        savedDto.setProjectId(1);
        savedDto.setLocationName("Test Location");

        when(projectLocationService.saveOrUpdateProjectLocation(any(ProjectLocationDto.class)))
                .thenReturn(savedDto);

        ProjectLocationDto result = controller.saveOrUpdateProjectLocation(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getProjectLocationId());
        verify(projectLocationService, times(1)).saveOrUpdateProjectLocation(any(ProjectLocationDto.class));
        verify(projectLocationEventProducerFPSProxy, times(1)).sendEvent(any(ProjectLocationEventDto.class), any(ActionType.class));
        verify(projectEventProducerFPSProxy, times(1)).sendEvent(any(ProjectEventDto.class), eq(ActionType.UPDATE));
    }

    @Test
    void saveOrUpdateProjectLocationUpdateExistingSuccess() throws Exception {
        ProjectLocationDto inputDto = new ProjectLocationDto();
        inputDto.setProjectLocationId(100);
        inputDto.setProjectId(1);
        inputDto.setLocationName("Updated Location");

        ProjectLocationDto savedDto = new ProjectLocationDto();
        savedDto.setProjectLocationId(100);
        savedDto.setProjectId(1);
        savedDto.setLocationName("Updated Location");
        savedDto.setDeleted(0);

        when(projectLocationService.saveOrUpdateProjectLocation(any(ProjectLocationDto.class)))
                .thenReturn(savedDto);

        ProjectLocationDto result = controller.saveOrUpdateProjectLocation(inputDto);

        assertNotNull(result);
        assertEquals(100, result.getProjectLocationId());
        verify(projectLocationEventProducerFPSProxy, times(1)).sendEvent(any(ProjectLocationEventDto.class), eq(ActionType.UPDATE));
    }

    @Test
    void saveOrUpdateProjectLocationDeleteSuccess() throws Exception {
        ProjectLocationDto inputDto = new ProjectLocationDto();
        inputDto.setProjectLocationId(100);
        inputDto.setProjectId(1);
        inputDto.setDeleted(1);

        ProjectLocationDto savedDto = new ProjectLocationDto();
        savedDto.setProjectLocationId(100);
        savedDto.setProjectId(1);
        savedDto.setDeleted(1);

        when(projectLocationService.saveOrUpdateProjectLocation(any(ProjectLocationDto.class)))
                .thenReturn(savedDto);

        ProjectLocationDto result = controller.saveOrUpdateProjectLocation(inputDto);

        assertNotNull(result);
        verify(projectLocationEventProducerFPSProxy, times(1)).sendEvent(any(ProjectLocationEventDto.class), eq(ActionType.DELETE));
    }

    @Test
    void saveOrUpdateProjectLocationReturnsNull() throws Exception {
        ProjectLocationDto inputDto = new ProjectLocationDto();
        inputDto.setProjectId(1);

        when(projectLocationService.saveOrUpdateProjectLocation(any(ProjectLocationDto.class)))
                .thenReturn(null);

        assertThrows(NullPointerException.class, () ->
                controller.saveOrUpdateProjectLocation(inputDto));
    }

    @Test
    void saveOrUpdateProjectLocationWithNullProjectLocationId() throws Exception {
        ProjectLocationDto inputDto = new ProjectLocationDto();
        inputDto.setProjectLocationId(null);
        inputDto.setProjectId(1);

        ProjectLocationDto savedDto = new ProjectLocationDto();
        savedDto.setProjectLocationId(null);
        savedDto.setProjectId(1);

        when(projectLocationService.saveOrUpdateProjectLocation(any(ProjectLocationDto.class)))
                .thenReturn(savedDto);

        ProjectLocationDto result = controller.saveOrUpdateProjectLocation(inputDto);

        assertNotNull(result);
        verify(projectLocationEventProducerFPSProxy, never()).sendEvent(any(), any());
    }

    @Test
    void saveOrUpdateProjectLocationWithZeroProjectLocationId() throws Exception {
        ProjectLocationDto inputDto = new ProjectLocationDto();
        inputDto.setProjectLocationId(0);
        inputDto.setProjectId(1);

        ProjectLocationDto savedDto = new ProjectLocationDto();
        savedDto.setProjectLocationId(0);
        savedDto.setProjectId(1);

        when(projectLocationService.saveOrUpdateProjectLocation(any(ProjectLocationDto.class)))
                .thenReturn(savedDto);

        ProjectLocationDto result = controller.saveOrUpdateProjectLocation(inputDto);

        assertNotNull(result);
        verify(projectLocationEventProducerFPSProxy, never()).sendEvent(any(), any());
    }

    @Test
    void saveOrUpdateProjectLocationThrowsException() throws Exception {
        ProjectLocationDto inputDto = new ProjectLocationDto();
        inputDto.setProjectId(1);

        when(projectLocationService.saveOrUpdateProjectLocation(any(ProjectLocationDto.class)))
                .thenThrow(new RuntimeException("Save failed"));

        assertThrows(RuntimeException.class, () -> {
            try {
                controller.saveOrUpdateProjectLocation(inputDto);
            } catch (Exception e) {
                throw new RuntimeException(e);
            }
        });
    }

    @Test
    void saveOrUpdateProjectLocationWithSpecialCharacters() throws Exception {
        ProjectLocationDto inputDto = new ProjectLocationDto();
        inputDto.setProjectId(1);
        inputDto.setLocationName("<script>alert('test')</script>");

        ProjectLocationDto savedDto = new ProjectLocationDto();
        savedDto.setProjectLocationId(100);
        savedDto.setProjectId(1);

        when(projectLocationService.saveOrUpdateProjectLocation(any(ProjectLocationDto.class)))
                .thenReturn(savedDto);

        ProjectLocationDto result = controller.saveOrUpdateProjectLocation(inputDto);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateProjectLocationKafkaThrowsException() throws Exception {
        ProjectLocationDto inputDto = new ProjectLocationDto();
        inputDto.setProjectLocationId(100);
        inputDto.setProjectId(1);

        ProjectLocationDto savedDto = new ProjectLocationDto();
        savedDto.setProjectLocationId(100);
        savedDto.setProjectId(1);
        savedDto.setDeleted(0);

        lenient().when(projectLocationService.saveOrUpdateProjectLocation(any(ProjectLocationDto.class)))
                .thenReturn(savedDto);
        doThrow(new RuntimeException("Kafka error")).when(projectLocationEventProducerFPSProxy)
                .sendEvent(any(), any());

        assertThrows(RuntimeException.class, () ->
                controller.saveOrUpdateProjectLocation(inputDto));
    }

    @Test
    void updateProjectLocationSuccess() throws Exception {
        List<ProjectLocationDto> mockList = createMockProjectLocationList();
        when(projectLocationService.getProjectLocationData("CA"))
                .thenReturn(mockList);
        when(projectLocationService.saveOrUpdateProjectLocationApi(any(ProjectLocationDto.class)))
                .thenReturn(null);

        controller.UpdateProjectLocation("CA");

        verify(projectLocationService, times(1)).getProjectLocationData("CA");
        verify(projectLocationService, times(2)).saveOrUpdateProjectLocationApi(any(ProjectLocationDto.class));
    }

    @Test
    void updateProjectLocationEmptyList() throws Exception {
        when(projectLocationService.getProjectLocationData(anyString()))
                .thenReturn(Collections.emptyList());

        controller.UpdateProjectLocation("CA");

        verify(projectLocationService, times(1)).getProjectLocationData("CA");
        verify(projectLocationService, never()).saveOrUpdateProjectLocationApi(any());
    }

    @Test
    void updateProjectLocationNullList() throws Exception {
        when(projectLocationService.getProjectLocationData(anyString()))
                .thenReturn(null);

        assertThrows(NullPointerException.class, () ->
                controller.UpdateProjectLocation("CA"));
    }

    @Test
    void updateProjectLocationThrowsException() throws Exception {
        when(projectLocationService.getProjectLocationData(anyString()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> {
            try {
                controller.UpdateProjectLocation("CA");
            } catch (Exception e) {
                throw new RuntimeException(e);
            }
        });
    }

    @Test
    void updateProjectLocationWithNullState() throws Exception {
        when(projectLocationService.getProjectLocationData(isNull()))
                .thenReturn(Collections.emptyList());

        controller.UpdateProjectLocation(null);

        verify(projectLocationService, times(1)).getProjectLocationData(isNull());
    }

    @Test
    void getClientWorkLocationListSuccess() throws Exception {
        List<LocationComboDto> mockList = createMockLocationComboList();
        when(projectLocationService.getClientWorkLocationList(1, null, 0))
                .thenReturn(mockList);

        List<LocationComboDto> result = controller.getClientWorkLocationList(1, 0);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(projectLocationService, times(1)).getClientWorkLocationList(1, null, 0);
    }

    @Test
    void getClientWorkLocationListEmptyResult() throws Exception {
        when(projectLocationService.getClientWorkLocationList(anyInt(), isNull(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<LocationComboDto> result = controller.getClientWorkLocationList(1, 0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getClientWorkLocationListNullResult() throws Exception {
        when(projectLocationService.getClientWorkLocationList(anyInt(), isNull(), anyInt()))
                .thenReturn(null);

        List<LocationComboDto> result = controller.getClientWorkLocationList(1, 0);

        assertNull(result);
    }

    @Test
    void getClientWorkLocationListAsExternalUser() throws Exception {
        List<LocationComboDto> mockList = createMockLocationComboList();
        when(projectLocationService.getClientWorkLocationList(anyInt(), isNull(), eq(1)))
                .thenReturn(mockList);

        List<LocationComboDto> result = controller.getClientWorkLocationList(1, 1);

        assertNotNull(result);
    }

    @Test
    void getClientWorkLocationListThrowsException() throws Exception {
        when(projectLocationService.getClientWorkLocationList(anyInt(), isNull(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> {
            try {
                controller.getClientWorkLocationList(1, 0);
            } catch (Exception e) {
                throw new RuntimeException(e);
            }
        });
    }

    @Test
    void getClientWorkLocationListWithNullClientId() throws Exception {
        when(projectLocationService.getClientWorkLocationList(isNull(), isNull(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<LocationComboDto> result = controller.getClientWorkLocationList(null, 0);

        assertNotNull(result);
    }

    @Test
    void getProjectWorkLocationComboListSuccess() throws Exception {
        List<ProjectLocationDto> mockList = createMockProjectLocationList();
        when(projectLocationService.getProjectWorkLocationComboList(1, 0))
                .thenReturn(mockList);

        List<ProjectLocationDto> result = controller.getProjectWorkLocationComboList(1, 0);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(projectLocationService, times(1)).getProjectWorkLocationComboList(1, 0);
    }

    @Test
    void getProjectWorkLocationComboListEmptyResult() throws Exception {
        when(projectLocationService.getProjectWorkLocationComboList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ProjectLocationDto> result = controller.getProjectWorkLocationComboList(1, 0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getProjectWorkLocationComboListNullResult() throws Exception {
        when(projectLocationService.getProjectWorkLocationComboList(anyInt(), anyInt()))
                .thenReturn(null);

        List<ProjectLocationDto> result = controller.getProjectWorkLocationComboList(1, 0);

        assertNull(result);
    }

    @Test
    void getProjectWorkLocationComboListAsExternalUser() throws Exception {
        List<ProjectLocationDto> mockList = createMockProjectLocationList();
        when(projectLocationService.getProjectWorkLocationComboList(anyInt(), eq(1)))
                .thenReturn(mockList);

        List<ProjectLocationDto> result = controller.getProjectWorkLocationComboList(1, 1);

        assertNotNull(result);
    }

    @Test
    void getProjectWorkLocationComboListThrowsException() throws Exception {
        when(projectLocationService.getProjectWorkLocationComboList(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> {
            try {
                controller.getProjectWorkLocationComboList(1, 0);
            } catch (Exception e) {
                throw new RuntimeException(e);
            }
        });
    }

    @Test
    void getProjectLocationComboListSuccess() throws Exception {
        List<ProjectLocationComboDto> mockList = createMockProjectLocationComboList();
        when(projectLocationService.getProjectLocationComboList(1, 0))
                .thenReturn(mockList);

        List<ProjectLocationComboDto> result = controller.getProjectLocationComboList(1, 0);

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(projectLocationService, times(1)).getProjectLocationComboList(1, 0);
    }

    @Test
    void getProjectLocationComboListEmptyResult() throws Exception {
        when(projectLocationService.getProjectLocationComboList(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ProjectLocationComboDto> result = controller.getProjectLocationComboList(1, 0);

        assertNotNull(result);
        assertTrue(result.isEmpty());
    }

    @Test
    void getProjectLocationComboListNullResult() throws Exception {
        when(projectLocationService.getProjectLocationComboList(anyInt(), anyInt()))
                .thenReturn(null);

        List<ProjectLocationComboDto> result = controller.getProjectLocationComboList(1, 0);

        assertNull(result);
    }

    @Test
    void getProjectLocationComboListAsExternalUser() throws Exception {
        List<ProjectLocationComboDto> mockList = createMockProjectLocationComboList();
        when(projectLocationService.getProjectLocationComboList(anyInt(), eq(1)))
                .thenReturn(mockList);

        List<ProjectLocationComboDto> result = controller.getProjectLocationComboList(1, 1);

        assertNotNull(result);
    }

    @Test
    void getProjectLocationComboListThrowsException() throws Exception {
        when(projectLocationService.getProjectLocationComboList(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> {
            try {
                controller.getProjectLocationComboList(1, 0);
            } catch (Exception e) {
                throw new RuntimeException(e);
            }
        });
    }

    @Test
    void setProjectLocationServiceWorks() {
        ProjectLocationService newService = mock(ProjectLocationService.class);
        controller.setProjectLocationService(newService);
        assertNotNull(controller);
    }

    @Test
    void getProjectLocationComboListWithNullProjectId() throws Exception {
        when(projectLocationService.getProjectLocationComboList(isNull(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ProjectLocationComboDto> result = controller.getProjectLocationComboList(null, 0);

        assertNotNull(result);
    }

    @Test
    void getProjectLocationListWithInvalidClientId() throws Exception {
        when(projectLocationService.getProjectLocationList(anyInt(), anyInt(), anyBoolean(), eq(-1)))
                .thenReturn(Collections.emptyList());

        List<ProjectLocationDto> result = controller.getProjectLocationList(1, 0, false, -1);

        assertNotNull(result);
    }

    @Test
    void getClientWorkLocationListWithInvalidClientId() throws Exception {
        when(projectLocationService.getClientWorkLocationList(eq(-1), isNull(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<LocationComboDto> result = controller.getClientWorkLocationList(-1, 0);

        assertNotNull(result);
    }

    @Test
    void getProjectWorkLocationComboListWithNullProjectId() throws Exception {
        when(projectLocationService.getProjectWorkLocationComboList(isNull(), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ProjectLocationDto> result = controller.getProjectWorkLocationComboList(null, 0);

        assertNotNull(result);
    }

    @Test
    void getProjectWorkLocationComboListWithInvalidProjectId() throws Exception {
        when(projectLocationService.getProjectWorkLocationComboList(eq(-1), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ProjectLocationDto> result = controller.getProjectWorkLocationComboList(-1, 0);

        assertNotNull(result);
    }

    @Test
    void saveOrUpdateProjectLocationWithNullDto() throws Exception {
        assertThrows(NullPointerException.class, () ->
                controller.saveOrUpdateProjectLocation(null));
    }

    @Test
    void updateProjectLocationWithEmptyString() throws Exception {
        when(projectLocationService.getProjectLocationData(eq("")))
                .thenReturn(Collections.emptyList());

        controller.UpdateProjectLocation("");

        verify(projectLocationService, times(1)).getProjectLocationData(eq(""));
    }

    @Test
    void updateProjectLocationApiThrowsException() throws Exception {
        List<ProjectLocationDto> mockList = createMockProjectLocationList();
        when(projectLocationService.getProjectLocationData(anyString()))
                .thenReturn(mockList);
        doThrow(new RuntimeException("API error")).when(projectLocationService)
                .saveOrUpdateProjectLocationApi(any(ProjectLocationDto.class));

        assertThrows(RuntimeException.class, () ->
                controller.UpdateProjectLocation("CA"));
    }

    @Test
    void getProjectLocationComboListWithInvalidProjectId() throws Exception {
        when(projectLocationService.getProjectLocationComboList(eq(-1), anyInt()))
                .thenReturn(Collections.emptyList());

        List<ProjectLocationComboDto> result = controller.getProjectLocationComboList(-1, 0);

        assertNotNull(result);
    }

    @Test
    void getProjectLocationListWithLargeDataset() throws Exception {
        List<ProjectLocationDto> largeList = new ArrayList<>();
        for (int i = 0; i < 1000; i++) {
            ProjectLocationDto dto = new ProjectLocationDto();
            dto.setProjectLocationId(i);
            dto.setProjectId(1);
            dto.setLocationName("Location " + i);
            largeList.add(dto);
        }

        when(projectLocationService.getProjectLocationList(anyInt(), anyInt(), anyBoolean(), anyInt()))
                .thenReturn(largeList);

        List<ProjectLocationDto> result = controller.getProjectLocationList(1, 0, false, 1);

        assertNotNull(result);
        assertEquals(1000, result.size());
    }

    @Test
    void saveOrUpdateProjectLocationVerifyKafkaMessagesNotSentWhenIdIsZero() throws Exception {
        ProjectLocationDto inputDto = new ProjectLocationDto();
        inputDto.setProjectLocationId(0);
        inputDto.setProjectId(0);

        ProjectLocationDto savedDto = new ProjectLocationDto();
        savedDto.setProjectLocationId(0);
        savedDto.setProjectId(0);

        when(projectLocationService.saveOrUpdateProjectLocation(any(ProjectLocationDto.class)))
                .thenReturn(savedDto);

        controller.saveOrUpdateProjectLocation(inputDto);

        verify(projectLocationEventProducerFPSProxy, never()).sendEvent(any(), any());
        verify(projectEventProducerFPSProxy, never()).sendEvent(any(), any());
    }

    private List<ProjectLocationDto> createMockProjectLocationList() {
        List<ProjectLocationDto> list = new ArrayList<>();

        ProjectLocationDto dto1 = new ProjectLocationDto();
        dto1.setProjectLocationId(1);
        dto1.setProjectId(1);
        dto1.setLocationName("Location 1");

        ProjectLocationDto dto2 = new ProjectLocationDto();
        dto2.setProjectLocationId(2);
        dto2.setProjectId(1);
        dto2.setLocationName("Location 2");

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private List<LocationComboDto> createMockLocationComboList() {
        List<LocationComboDto> list = new ArrayList<>();

        LocationComboDto dto1 = new LocationComboDto();
        dto1.setLocationId(1);
        dto1.setLocationName("Location 1");

        LocationComboDto dto2 = new LocationComboDto();
        dto2.setLocationId(2);
        dto2.setLocationName("Location 2");

        list.add(dto1);
        list.add(dto2);

        return list;
    }

    private List<ProjectLocationComboDto> createMockProjectLocationComboList() {
        List<ProjectLocationComboDto> list = new ArrayList<>();

        ProjectLocationComboDto dto1 = new ProjectLocationComboDto();
        dto1.setProjectLocationId(1);
        dto1.setLocationName("Location 1");

        ProjectLocationComboDto dto2 = new ProjectLocationComboDto();
        dto2.setProjectLocationId(2);
        dto2.setLocationName("Location 2");

        list.add(dto1);
        list.add(dto2);

        return list;
    }
}

