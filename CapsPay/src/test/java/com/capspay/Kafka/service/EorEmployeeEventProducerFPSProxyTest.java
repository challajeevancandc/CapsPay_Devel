package com.capspay.Kafka.service;

import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.eor.EorEmployeeEventDto;
import com.capspay.model.eor.EorEmployeeData;
import com.capspay.utils.ApplicationConstants;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Arrays;
import java.util.Collections;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThatNoException;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class EorEmployeeEventProducerFPSProxyTest {

    @Mock
    private EorEmployeeEventProducer eorEmployeeEventProducer;

    @Mock
    private ClientEmployeeDao clientEmployeeDao;

    @Mock
    private EorEmployeeDao eorEmployeeDao;

    @InjectMocks
    private EorEmployeeEventProducerFPSProxy eorEmployeeEventProducerFPSProxy;

    private EorEmployeeEventDto testDto;
    private EorEmployeeData testEorEmployeeCapsPayOneData;
    private EorEmployeeData testEorEmployeeCapsPayData;

    @BeforeEach
    void setUp() {
        testDto = new EorEmployeeEventDto(123);

        testEorEmployeeCapsPayOneData = new EorEmployeeData();
        testEorEmployeeCapsPayOneData.setEorEmployeeId(123);
        testEorEmployeeCapsPayOneData.setSource(ApplicationConstants.CapsPayOneSource);

        testEorEmployeeCapsPayData = new EorEmployeeData();
        testEorEmployeeCapsPayData.setEorEmployeeId(123);
        testEorEmployeeCapsPayData.setSource("CAPSPAY");
    }

    @Test
    void sendEvent_shouldReturnEarly_whenDtoIsNull() {
        eorEmployeeEventProducerFPSProxy.sendEvent(null, ActionType.CREATE);

        verifyNoInteractions(eorEmployeeDao, clientEmployeeDao, eorEmployeeEventProducer);
    }

    @Test
    void sendEvent_shouldReturnEarly_whenEorEmployeeIdIsNull() {
        EorEmployeeEventDto dtoWithNullId = new EorEmployeeEventDto(null);

        eorEmployeeEventProducerFPSProxy.sendEvent(dtoWithNullId, ActionType.CREATE);

        verifyNoInteractions(eorEmployeeDao, clientEmployeeDao, eorEmployeeEventProducer);
    }

    @ParameterizedTest
    @EnumSource(ActionType.class)
    void sendEvent_shouldSendEvent_whenClientEmployeesWithFPSProjectsExist_forCapsPaySource(ActionType actionType) {
        List<ClientEmployeeDto> clientEmployeesWithFPSProjects = Arrays.asList(
                createClientEmployeeDto(1, "John", "Doe"),
                createClientEmployeeDto(2, "Jane", "Smith")
        );

        when(eorEmployeeDao.getFreshEorEmployeeDataById(123)).thenReturn(testEorEmployeeCapsPayData);
        when(clientEmployeeDao.getClientEmployeesWithFPSProjectsByEorEmployeeId(123))
                .thenReturn(clientEmployeesWithFPSProjects);

        eorEmployeeEventProducerFPSProxy.sendEvent(testDto, actionType);

        verify(eorEmployeeDao).getFreshEorEmployeeDataById(123);
        verify(clientEmployeeDao).getClientEmployeesWithFPSProjectsByEorEmployeeId(123);
        verify(eorEmployeeEventProducer).sendEvent(testDto, actionType);
    }

    @Test
    void sendEvent_shouldNotSendEvent_whenClientEmployeesWithFPSProjectsIsEmpty() {
        when(eorEmployeeDao.getFreshEorEmployeeDataById(123)).thenReturn(testEorEmployeeCapsPayData);
        when(clientEmployeeDao.getClientEmployeesWithFPSProjectsByEorEmployeeId(123))
                .thenReturn(Collections.emptyList());

        eorEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.UPDATE);

        verify(eorEmployeeDao).getFreshEorEmployeeDataById(123);
        verify(clientEmployeeDao).getClientEmployeesWithFPSProjectsByEorEmployeeId(123);
        verifyNoInteractions(eorEmployeeEventProducer);
    }

    @Test
    void sendEvent_shouldNotSendEvent_whenClientEmployeesWithFPSProjectsIsNull() {
        when(eorEmployeeDao.getFreshEorEmployeeDataById(123)).thenReturn(testEorEmployeeCapsPayData);
        when(clientEmployeeDao.getClientEmployeesWithFPSProjectsByEorEmployeeId(123))
                .thenReturn(null);

        eorEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.DELETE);

        verify(eorEmployeeDao).getFreshEorEmployeeDataById(123);
        verify(clientEmployeeDao).getClientEmployeesWithFPSProjectsByEorEmployeeId(123);
        verifyNoInteractions(eorEmployeeEventProducer);
    }

    @ParameterizedTest
    @EnumSource(ActionType.class)
    void sendEvent_shouldSendEvent_whenSourceIsCapsPayOne_andClientEmployeeDaoIsNotCalled(ActionType actionType) {
        when(eorEmployeeDao.getFreshEorEmployeeDataById(123)).thenReturn(testEorEmployeeCapsPayOneData);

        eorEmployeeEventProducerFPSProxy.sendEvent(testDto, actionType);

        verify(eorEmployeeDao).getFreshEorEmployeeDataById(123);
        verifyNoInteractions(clientEmployeeDao);
        verify(eorEmployeeEventProducer).sendEvent(testDto, actionType);
    }

    @ParameterizedTest
    @EnumSource(ActionType.class)
    void sendEvent_shouldSendEvent_whenSourceComparisonIsCaseInsensitive(ActionType actionType) {
        EorEmployeeData mixedCaseSourceData = new EorEmployeeData();
        mixedCaseSourceData.setEorEmployeeId(123);
        mixedCaseSourceData.setSource(ApplicationConstants.CapsPayOneSource.toLowerCase());

        when(eorEmployeeDao.getFreshEorEmployeeDataById(123)).thenReturn(mixedCaseSourceData);

        eorEmployeeEventProducerFPSProxy.sendEvent(testDto, actionType);

        verify(eorEmployeeDao).getFreshEorEmployeeDataById(123);
        verifyNoInteractions(clientEmployeeDao);
        verify(eorEmployeeEventProducer).sendEvent(testDto, actionType);
    }

    @Test
    void sendEvent_shouldNotSendEvent_whenEorEmployeeDataIsNull_andNoFpsProjectsExist() {
        when(eorEmployeeDao.getFreshEorEmployeeDataById(123)).thenReturn(null);
        when(clientEmployeeDao.getClientEmployeesWithFPSProjectsByEorEmployeeId(123))
                .thenReturn(Collections.emptyList());

        eorEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.CREATE);

        verify(eorEmployeeDao).getFreshEorEmployeeDataById(123);
        verify(clientEmployeeDao).getClientEmployeesWithFPSProjectsByEorEmployeeId(123);
        verifyNoInteractions(eorEmployeeEventProducer);
    }

    @Test
    void sendEvent_shouldNotSendEvent_whenEorEmployeeSourceIsNull_andNoFpsProjectsExist() {
        EorEmployeeData eorEmployeeDataWithNullSource = new EorEmployeeData();
        eorEmployeeDataWithNullSource.setEorEmployeeId(123);
        eorEmployeeDataWithNullSource.setSource(null);

        when(eorEmployeeDao.getFreshEorEmployeeDataById(123)).thenReturn(eorEmployeeDataWithNullSource);
        when(clientEmployeeDao.getClientEmployeesWithFPSProjectsByEorEmployeeId(123))
                .thenReturn(Collections.emptyList());

        eorEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.CREATE);

        verify(eorEmployeeDao).getFreshEorEmployeeDataById(123);
        verify(clientEmployeeDao).getClientEmployeesWithFPSProjectsByEorEmployeeId(123);
        verifyNoInteractions(eorEmployeeEventProducer);
    }

    @Test
    void sendEvent_shouldNotThrowException_whenEorEmployeeDaoThrowsException() {
        RuntimeException testException = new RuntimeException("Database connection failed");

        when(eorEmployeeDao.getFreshEorEmployeeDataById(123)).thenThrow(testException);

        assertThatNoException().isThrownBy(() ->
                eorEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.CREATE)
        );

        verify(eorEmployeeDao).getFreshEorEmployeeDataById(123);
        verifyNoInteractions(clientEmployeeDao, eorEmployeeEventProducer);
    }

    @Test
    void sendEvent_shouldNotThrowException_whenClientEmployeeDaoThrowsException() {
        RuntimeException testException = new RuntimeException("Database connection failed");

        when(eorEmployeeDao.getFreshEorEmployeeDataById(123)).thenReturn(testEorEmployeeCapsPayData);
        when(clientEmployeeDao.getClientEmployeesWithFPSProjectsByEorEmployeeId(123))
                .thenThrow(testException);

        assertThatNoException().isThrownBy(() ->
                eorEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.CREATE)
        );

        verify(eorEmployeeDao).getFreshEorEmployeeDataById(123);
        verify(clientEmployeeDao).getClientEmployeesWithFPSProjectsByEorEmployeeId(123);
        verifyNoInteractions(eorEmployeeEventProducer);
    }

    @Test
    void sendEvent_shouldNotThrowException_whenEventProducerThrowsException() {
        RuntimeException testException = new RuntimeException("Kafka connection failed");

        when(eorEmployeeDao.getFreshEorEmployeeDataById(123)).thenReturn(testEorEmployeeCapsPayOneData);
        org.mockito.Mockito.doThrow(testException)
                .when(eorEmployeeEventProducer).sendEvent(testDto, ActionType.CREATE);

        assertThatNoException().isThrownBy(() ->
                eorEmployeeEventProducerFPSProxy.sendEvent(testDto, ActionType.CREATE)
        );

        verify(eorEmployeeDao).getFreshEorEmployeeDataById(123);
        verifyNoInteractions(clientEmployeeDao);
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