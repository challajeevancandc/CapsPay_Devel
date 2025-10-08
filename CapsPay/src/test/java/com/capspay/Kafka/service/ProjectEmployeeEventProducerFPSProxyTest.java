package com.capspay.Kafka.service;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dto.eor.EorEmployeeEventDto;
import com.capspay.dto.eor.ProjectEmployeeEventDto;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatNoException;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("ProjectEmployeeEventProducerFPSProxy Tests")
class ProjectEmployeeEventProducerFPSProxyTest {

    private static final Integer TEST_PROJECT_ID = 123;
    private static final Integer TEST_EOR_EMPLOYEE_ID = 456;

    @Mock
    private EorEmployeeEventProducer eorEmployeeEventProducer;

    @Mock
    private ProjectDao projectDao;

    @InjectMocks
    private ProjectEmployeeEventProducerFPSProxy projectEmployeeEventProducerFPSProxy;

    private ProjectEmployeeEventDto testDto;

    @BeforeEach
    void setUp() {
        testDto = new ProjectEmployeeEventDto(TEST_EOR_EMPLOYEE_ID, TEST_PROJECT_ID);
    }

    @DisplayName("Should send event when project is FPS project (value > 0)")
    @ParameterizedTest
    @EnumSource(ActionType.class)
    void shouldSendEventWhenProjectIsFPSProject(ActionType actionType) {
        // Given
        when(projectDao.isFPSProject(TEST_PROJECT_ID)).thenReturn(1);

        // When
        assertThatNoException().isThrownBy(() ->
                projectEmployeeEventProducerFPSProxy.sendEvent(testDto, actionType)
        );

        // Then
        verify(projectDao).isFPSProject(TEST_PROJECT_ID);

        ArgumentCaptor<EorEmployeeEventDto> eventCaptor = ArgumentCaptor.forClass(EorEmployeeEventDto.class);
        verify(eorEmployeeEventProducer).sendEvent(eventCaptor.capture(), eq(actionType));

        EorEmployeeEventDto capturedEvent = eventCaptor.getValue();
        assertThat(capturedEvent.getEorEmployeeId()).isEqualTo(TEST_EOR_EMPLOYEE_ID);
    }

    @DisplayName("Should not send event when project is not FPS project (value = 0)")
    @ParameterizedTest
    @EnumSource(ActionType.class)
    void shouldNotSendEventWhenProjectIsNotFPSProject(ActionType actionType) {
        // Given
        when(projectDao.isFPSProject(TEST_PROJECT_ID)).thenReturn(0);

        // When
        assertThatNoException().isThrownBy(() ->
                projectEmployeeEventProducerFPSProxy.sendEvent(testDto, actionType)
        );

        // Then
        verify(projectDao).isFPSProject(TEST_PROJECT_ID);
        verify(eorEmployeeEventProducer, never()).sendEvent(any(EorEmployeeEventDto.class), any(ActionType.class));
    }

    @DisplayName("Should not send event when ProjectDao returns null (defaultIfNull behavior)")
    @ParameterizedTest
    @EnumSource(ActionType.class)
    void shouldNotSendEventWhenProjectDaoReturnsNull(ActionType actionType) {
        // Given
        when(projectDao.isFPSProject(TEST_PROJECT_ID)).thenReturn(null);

        // When
        assertThatNoException().isThrownBy(() ->
                projectEmployeeEventProducerFPSProxy.sendEvent(testDto, actionType)
        );

        // Then
        verify(projectDao).isFPSProject(TEST_PROJECT_ID);
        verify(eorEmployeeEventProducer, never()).sendEvent(any(EorEmployeeEventDto.class), any(ActionType.class));
    }

    @DisplayName("Should handle exception from ProjectDao gracefully")
    @Test
    void shouldHandleProjectDaoExceptionGracefully() {
        // Given
        when(projectDao.isFPSProject(TEST_PROJECT_ID)).thenThrow(new RuntimeException("Database connection failed"));

        // When
        assertThatNoException().isThrownBy(() ->
                projectEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.CREATE)
        );

        // Then
        verify(projectDao).isFPSProject(TEST_PROJECT_ID);
        verify(eorEmployeeEventProducer, never()).sendEvent(any(EorEmployeeEventDto.class), any(ActionType.class));
    }

    @DisplayName("Should handle exception from EorEmployeeEventProducer gracefully")
    @Test
    void shouldHandleEorEmployeeEventProducerExceptionGracefully() {
        // Given
        when(projectDao.isFPSProject(TEST_PROJECT_ID)).thenReturn(1);
        doThrow(new RuntimeException("Event production failed"))
                .when(eorEmployeeEventProducer).sendEvent(any(EorEmployeeEventDto.class), any(ActionType.class));

        // When
        assertThatNoException().isThrownBy(() ->
                projectEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.CREATE)
        );

        // Then
        verify(projectDao).isFPSProject(TEST_PROJECT_ID);
        verify(eorEmployeeEventProducer).sendEvent(any(EorEmployeeEventDto.class), eq(ActionType.CREATE));
    }

}
