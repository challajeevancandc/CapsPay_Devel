package com.capspay.Kafka.service;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dto.eor.ClientEmployeeEventDto;
import com.capspay.dto.eor.EorEmployeeEventDto;
import org.junit.jupiter.api.BeforeEach;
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
class ClientEmployeeEventProducerFPSProxyTest {

    private static final Integer TEST_EOR_EMPLOYEE_ID = 123;
    private static final Integer TEST_CLIENT_ID = 456;
    @Mock
    private EorEmployeeEventProducer eorEmployeeEventProducer;
    @Mock
    private ProjectDao projectDao;
    @InjectMocks
    private ClientEmployeeEventProducerFPSProxy clientEmployeeEventProducerFPSProxy;
    private ClientEmployeeEventDto testDto;

    @BeforeEach
    void setUp() {
        testDto = new ClientEmployeeEventDto(TEST_EOR_EMPLOYEE_ID, TEST_CLIENT_ID);
    }

    @ParameterizedTest
    @EnumSource(ActionType.class)
    void sendEvent_shouldSendEventToEorProducer_whenClientHasFPSProjects(ActionType actionType) {
        // Given
        when(projectDao.existsFPSProjectsByClientId(TEST_CLIENT_ID)).thenReturn(1);

        // When
        clientEmployeeEventProducerFPSProxy.sendEvent(testDto, actionType);

        // Then
        verify(projectDao).existsFPSProjectsByClientId(TEST_CLIENT_ID);

        ArgumentCaptor<EorEmployeeEventDto> dtoCaptor = ArgumentCaptor.forClass(EorEmployeeEventDto.class);
        verify(eorEmployeeEventProducer).sendEvent(dtoCaptor.capture(), eq(actionType));

        EorEmployeeEventDto capturedDto = dtoCaptor.getValue();
        assertThat(capturedDto.getEorEmployeeId()).isEqualTo(TEST_EOR_EMPLOYEE_ID);
    }

    @Test
    void sendEvent_shouldNotSendEvent_whenClientHasNoFPSProjects() {
        // Given
        when(projectDao.existsFPSProjectsByClientId(TEST_CLIENT_ID)).thenReturn(0);

        // When
        clientEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.UPDATE);

        // Then
        verify(projectDao).existsFPSProjectsByClientId(TEST_CLIENT_ID);
        verifyNoInteractions(eorEmployeeEventProducer);
    }

    @Test
    void sendEvent_shouldNotSendEvent_whenProjectDaoReturnsNull() {
        // Given
        when(projectDao.existsFPSProjectsByClientId(TEST_CLIENT_ID)).thenReturn(null);

        // When
        clientEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.DELETE);

        // Then
        verify(projectDao).existsFPSProjectsByClientId(TEST_CLIENT_ID);
        verifyNoInteractions(eorEmployeeEventProducer);
    }

    @Test
    void sendEvent_shouldNotThrowException_whenProjectDaoThrowsException() {
        // Given
        RuntimeException testException = new RuntimeException("Database connection failed");
        when(projectDao.existsFPSProjectsByClientId(TEST_CLIENT_ID)).thenThrow(testException);

        // When & Then
        assertThatNoException().isThrownBy(() ->
                clientEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.UPDATE));

        verify(projectDao).existsFPSProjectsByClientId(TEST_CLIENT_ID);
        verifyNoInteractions(eorEmployeeEventProducer);
    }

    @Test
    void sendEvent_shouldNotThrowException_whenEorProducerThrowsException() {
        // Given
        when(projectDao.existsFPSProjectsByClientId(TEST_CLIENT_ID)).thenReturn(1);
        RuntimeException testException = new RuntimeException("Kafka producer failed");
        doThrow(testException).when(eorEmployeeEventProducer).sendEvent(any(EorEmployeeEventDto.class), any(ActionType.class));

        // When & Then
        assertThatNoException().isThrownBy(() ->
                clientEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.CREATE));

        verify(projectDao).existsFPSProjectsByClientId(TEST_CLIENT_ID);
        verify(eorEmployeeEventProducer).sendEvent(any(EorEmployeeEventDto.class), eq(ActionType.CREATE));
    }

}
