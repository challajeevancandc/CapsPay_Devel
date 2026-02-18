package com.capspay.controller.common;

import com.capspay.dto.common.UserPreferencePageViewDto;
import com.capspay.service.common.UserPreferencePageViewService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class UserPreferencePageViewControllerTest {

    @Mock
    private UserPreferencePageViewService userPreferencePageViewService;

    @InjectMocks
    private UserPreferencePageViewController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void saveUserPreferenceGridColumnsViewSuccess() throws Exception {
        UserPreferencePageViewDto dto = createMockUserPreferencePageViewDto();
        when(userPreferencePageViewService.saveUserPreferenceGridColumnsView(any(UserPreferencePageViewDto.class)))
                .thenReturn(dto);

        UserPreferencePageViewDto result = controller.saveUserPreferenceGridColumnsView(dto);

        assertNotNull(result);
        verify(userPreferencePageViewService, times(1)).saveUserPreferenceGridColumnsView(any(UserPreferencePageViewDto.class));
    }

    @Test
    void saveUserPreferenceGridColumnsViewThrowsException() throws Exception {
        UserPreferencePageViewDto dto = createMockUserPreferencePageViewDto();
        when(userPreferencePageViewService.saveUserPreferenceGridColumnsView(any(UserPreferencePageViewDto.class)))
                .thenThrow(new RuntimeException("Database error"));

        assertThrows(RuntimeException.class, () -> controller.saveUserPreferenceGridColumnsView(dto));
    }

    @Test
    void getUserPreferenceGridColumnsViewSuccess() throws Exception {
        UserPreferencePageViewDto dto = createMockUserPreferencePageViewDto();
        when(userPreferencePageViewService.getUserPreferenceGridColumnsView(anyInt(), anyInt(), anyString(), anyInt()))
                .thenReturn(dto);

        UserPreferencePageViewDto result = controller.getUserPreferenceGridColumnsView(1, 1, "pageType", 0);

        assertNotNull(result);
        verify(userPreferencePageViewService, times(1)).getUserPreferenceGridColumnsView(anyInt(), anyInt(), anyString(), anyInt());
    }

    @Test
    void getUserPreferenceGridColumnsViewEmptyDto() throws Exception {
        UserPreferencePageViewDto emptyDto = new UserPreferencePageViewDto();
        when(userPreferencePageViewService.getUserPreferenceGridColumnsView(anyInt(), anyInt(), anyString(), anyInt()))
                .thenReturn(emptyDto);

        UserPreferencePageViewDto result = controller.getUserPreferenceGridColumnsView(1, 1, "pageType", 0);

        assertNotNull(result);
    }

    @Test
    void getUserPreferenceGridColumnsViewThrowsException() throws Exception {
        when(userPreferencePageViewService.getUserPreferenceGridColumnsView(anyInt(), anyInt(), anyString(), anyInt()))
                .thenThrow(new RuntimeException("Service error"));

        assertThrows(RuntimeException.class, () -> controller.getUserPreferenceGridColumnsView(1, 1, "pageType", 0));
    }

    @Test
    void deleteUserPreferenceGridColumnsViewSuccess() throws Exception {
        doNothing().when(userPreferencePageViewService).deleteUserPreferenceGridColumnsView(anyInt(), anyInt(), anyString(), anyInt());

        assertDoesNotThrow(() -> controller.deleteUserPreferenceGridColumnsView(1, 1, "pageType", 0));
        verify(userPreferencePageViewService, times(1)).deleteUserPreferenceGridColumnsView(anyInt(), anyInt(), anyString(), anyInt());
    }

    @Test
    void deleteUserPreferenceGridColumnsViewThrowsException() throws Exception {
        doThrow(new RuntimeException("Database error")).when(userPreferencePageViewService)
                .deleteUserPreferenceGridColumnsView(anyInt(), anyInt(), anyString(), anyInt());

        assertThrows(RuntimeException.class, () -> controller.deleteUserPreferenceGridColumnsView(1, 1, "pageType", 0));
    }

    @Test
    void setUserPreferencePageViewServiceTest() {
        UserPreferencePageViewService newService = mock(UserPreferencePageViewService.class);
        controller.setUserPreferencePageViewService(newService);
        assertDoesNotThrow(() -> controller.setUserPreferencePageViewService(newService));
    }

    @Test
    void saveUserPreferenceGridColumnsViewWithNullDto() throws Exception {
        when(userPreferencePageViewService.saveUserPreferenceGridColumnsView(null))
                .thenThrow(new NullPointerException("Cannot invoke method on null object"));

        assertThrows(NullPointerException.class, () -> controller.saveUserPreferenceGridColumnsView(null));
    }

    @Test
    void getUserPreferenceGridColumnsViewReturnsNull() throws Exception {
        when(userPreferencePageViewService.getUserPreferenceGridColumnsView(anyInt(), anyInt(), anyString(), anyInt()))
                .thenReturn(null);

        UserPreferencePageViewDto result = controller.getUserPreferenceGridColumnsView(1, 1, "pageType", 0);

        assertNull(result);
    }

    @Test
    void getUserPreferenceGridColumnsViewWithNullPageViewType() throws Exception {
        UserPreferencePageViewDto dto = createMockUserPreferencePageViewDto();
        when(userPreferencePageViewService.getUserPreferenceGridColumnsView(anyInt(), anyInt(), isNull(), anyInt()))
                .thenReturn(dto);

        UserPreferencePageViewDto result = controller.getUserPreferenceGridColumnsView(1, 1, null, 0);

        assertNotNull(result);
    }

    private UserPreferencePageViewDto createMockUserPreferencePageViewDto() {
        UserPreferencePageViewDto dto = new UserPreferencePageViewDto();
        return dto;
    }
}
