package com.capspay.Kafka.service;

import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.eor.EorEmployeeEventDto;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThatNoException;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class EorEmployeeEventProducerFPSProxyTest {

    @Mock
    private EorEmployeeEventProducer eorEmployeeEventProducer;

    @Mock
    private ClientEmployeeDao clientEmployeeDao;

    @InjectMocks
    private EorEmployeeEventProducerFPSProxy eorEmployeeEventProducerFPSProxy;

    private EorEmployeeEventDto testDto;

    @BeforeEach
    void setUp() {
        // Create test DTO
        testDto = new EorEmployeeEventDto(123);
    }

    @ParameterizedTest
    @EnumSource(ActionType.class)
    void sendEvent_shouldSendEvent_whenClientEmployeesWithFPSProjectsExist(ActionType actionType) {
        // Given
        List<ClientEmployeeDto> clientEmployeesWithFPSProjects = Arrays.asList(
                createClientEmployeeDto(1, "John", "Doe"),
                createClientEmployeeDto(2, "Jane", "Smith")
        );

        when(clientEmployeeDao.getClientEmployeesWithFPSProjectsByEorEmployeeId(123))
                .thenReturn(clientEmployeesWithFPSProjects);

        // When
        eorEmployeeEventProducerFPSProxy.sendEvent(testDto, actionType);

        // Then
        verify(clientEmployeeDao).getClientEmployeesWithFPSProjectsByEorEmployeeId(123);
        verify(eorEmployeeEventProducer).sendEvent(testDto, actionType);
    }

    @Test
    void sendEvent_shouldNotSendEvent_whenClientEmployeesWithFPSProjectsIsEmpty() {
        // Given
        List<ClientEmployeeDto> emptyList = new ArrayList<>();

        when(clientEmployeeDao.getClientEmployeesWithFPSProjectsByEorEmployeeId(123))
                .thenReturn(emptyList);

        // When
        eorEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.UPDATE);

        // Then
        verify(clientEmployeeDao).getClientEmployeesWithFPSProjectsByEorEmployeeId(123);
        verifyNoInteractions(eorEmployeeEventProducer);
    }

    @Test
    void sendEvent_shouldNotSendEvent_whenClientEmployeesWithFPSProjectsIsNull() {
        // Given
        when(clientEmployeeDao.getClientEmployeesWithFPSProjectsByEorEmployeeId(123))
                .thenReturn(null);

        // When
        eorEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.DELETE);

        // Then
        verify(clientEmployeeDao).getClientEmployeesWithFPSProjectsByEorEmployeeId(123);
        verifyNoInteractions(eorEmployeeEventProducer);
    }

    @Test
    void sendEvent_shouldNotThrowException_whenDaoThrowsException() {
        // Given
        RuntimeException testException = new RuntimeException("Database connection failed");

        when(clientEmployeeDao.getClientEmployeesWithFPSProjectsByEorEmployeeId(123))
                .thenThrow(testException);

        // When & Then
        assertThatNoException().isThrownBy(() ->
                eorEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.CREATE)
        );

        verify(clientEmployeeDao).getClientEmployeesWithFPSProjectsByEorEmployeeId(123);
        verifyNoInteractions(eorEmployeeEventProducer);
    }

    @Test
    void sendEvent_shouldNotThrowException_whenEventProducerThrowsException() {
        // Given
        List<ClientEmployeeDto> clientEmployeesWithFPSProjects = Collections.singletonList(
                createClientEmployeeDto(1, "John", "Doe")
        );
        RuntimeException testException = new RuntimeException("Kafka connection failed");

        when(clientEmployeeDao.getClientEmployeesWithFPSProjectsByEorEmployeeId(123))
                .thenReturn(clientEmployeesWithFPSProjects);
        doThrow(testException)
                .when(eorEmployeeEventProducer).sendEvent(testDto, ActionType.CREATE);

        // When & Then
        assertThatNoException().isThrownBy(() ->
                eorEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.CREATE)
        );

        verify(clientEmployeeDao).getClientEmployeesWithFPSProjectsByEorEmployeeId(123);
        verify(eorEmployeeEventProducer).sendEvent(testDto, ActionType.CREATE);
    }

    private ClientEmployeeDto createClientEmployeeDto(Integer id, String firstName, String lastName) {
        ClientEmployeeDto dto = new ClientEmployeeDto();
        dto.setClientEmployeeId(id);
        dto.setFirstName(firstName);
        dto.setLastName(lastName);
        return dto;
    }
}
