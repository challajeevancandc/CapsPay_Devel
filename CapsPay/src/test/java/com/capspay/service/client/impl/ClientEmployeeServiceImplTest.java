package com.capspay.service.client.impl;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.ClientEmployeeEventProducerFPSProxy;
import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.eor.ClientEmployeeEventDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * Unit tests for ClientEmployeeServiceImpl.saveOrUpdateClientEmployee method
 */
@ExtendWith(MockitoExtension.class)
public class ClientEmployeeServiceImplTest {

    @Mock
    private ClientEmployeeDao clientEmployeeDao;

    @Mock
    private ClientEmployeeEventProducerFPSProxy clientEmployeeEventProducerFPSProxy;

    @InjectMocks
    private ClientEmployeeServiceImpl clientEmployeeService;

    private ClientEmployeeDto clientEmployeeDto;
    private ClientEmployee clientEmployee;

    @BeforeEach
    public void setUp() {
        clientEmployeeDto = new ClientEmployeeDto();
        clientEmployeeDto.setClientId(1);
        clientEmployeeDto.setLastName("Doe");
        clientEmployeeDto.setFirstName("John");
        // Use encrypted values as input (simulating what comes from the frontend)
        clientEmployeeDto.setSscn(CommonUtil.encryptData("123456789"));
        clientEmployeeDto.setAmEmployeeNumber(CommonUtil.encryptData("987654321"));
        clientEmployeeDto.setEmail("john.doe@example.com");
        clientEmployeeDto.setUpdateUser(1);
        clientEmployeeDto.setDeleted(0);

        clientEmployee = new ClientEmployee();
        clientEmployee.setClientId(1);
        clientEmployee.setLastName("Doe");
        clientEmployee.setFirstName("John");
        clientEmployee.setUpdateCount(0);
        clientEmployee.setClientEmployeeId(1);
    }

    @Test
    public void testDeleteClientEmployee_Success() throws Exception {
        // Arrange
        clientEmployeeDto.setClientEmployeeId(1);
        clientEmployeeDto.setUpdateCount(0);
        clientEmployeeDto.setDeleted(1);
        clientEmployeeDto.setEorEmployeeId(100);

        ClientEmployee existingEmployee = new ClientEmployee();
        existingEmployee.setClientEmployeeId(1);
        existingEmployee.setUpdateCount(0);

        ClientEmployee deletedEmployee = new ClientEmployee();
        deletedEmployee.setClientEmployeeId(1);
        deletedEmployee.setClientId(1);
        deletedEmployee.setSscn("123456789");
        deletedEmployee.setAmEmployeeNumber("987654321");
        deletedEmployee.setUpdateCount(1);
        deletedEmployee.setDeleted(1);
        deletedEmployee.setUpdateUser(1);
        deletedEmployee.setEorEmployeeId(100);
        deletedEmployee.setSource(ApplicationConstants.CLEMP);

        when(clientEmployeeDao.checkClientEmployeeToDelete(1)).thenReturn(0L);
        when(clientEmployeeDao.saveOrUpdateClientEmployee(any(ClientEmployee.class))).thenReturn(deletedEmployee);
        doNothing().when(clientEmployeeDao).deleteProjectEmployeeByClientEmployee(1, 1);

        ClientEmployeeServiceImpl spyService = spy(clientEmployeeService);
        doReturn(existingEmployee).when(spyService).getEntityById(ClientEmployee.class, 1);

        // Act
        ClientEmployeeDto result = spyService.saveOrUpdateClientEmployee(clientEmployeeDto);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result.getClientEmployeeId()).isEqualTo(1);
        verify(clientEmployeeDao).checkClientEmployeeToDelete(1);
        verify(clientEmployeeDao).deleteProjectEmployeeByClientEmployee(1, 1);
        verify(clientEmployeeDao).saveOrUpdateClientEmployee(any(ClientEmployee.class));
        verify(clientEmployeeEventProducerFPSProxy).sendEvent(any(ClientEmployeeEventDto.class), eq(ActionType.UPDATE));
    }

    @Test
    public void testDeleteClientEmployee_InUseBatch() throws Exception {
        // Arrange
        clientEmployeeDto.setClientEmployeeId(1);
        clientEmployeeDto.setUpdateCount(0);
        clientEmployeeDto.setDeleted(1);

        ClientEmployee existingEmployee = new ClientEmployee();
        existingEmployee.setClientEmployeeId(1);
        existingEmployee.setUpdateCount(0);

        when(clientEmployeeDao.checkClientEmployeeToDelete(1)).thenReturn(12345L);

        ClientEmployeeServiceImpl spyService = spy(clientEmployeeService);
        doReturn(existingEmployee).when(spyService).getEntityById(ClientEmployee.class, 1);

        // Act
        ClientEmployeeDto result = spyService.saveOrUpdateClientEmployee(clientEmployeeDto);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result.getMessage()).isEqualTo("Cannot delete Employee - it is in use in batch 12345");
        assertThat(result.getUpdateCount()).isEqualTo(-1);
        verify(clientEmployeeDao).checkClientEmployeeToDelete(1);
        verify(clientEmployeeDao, never()).saveOrUpdateClientEmployee(any(ClientEmployee.class));
        verify(clientEmployeeDao, never()).deleteProjectEmployeeByClientEmployee(anyInt(), anyInt());
        verify(clientEmployeeEventProducerFPSProxy, never()).sendEvent(any(), any());
    }

    @Test
    public void testSaveClientEmployee_ExceptionThrown() throws Exception {
        // Arrange
        clientEmployeeDto.setClientEmployeeId(null);
        clientEmployeeDto.setUpdateCount(0);

        when(clientEmployeeDao.saveOrUpdateClientEmployee(any(ClientEmployee.class)))
                .thenThrow(new RuntimeException("Database error"));

        // Act & Assert
        assertThatThrownBy(() -> clientEmployeeService.saveOrUpdateClientEmployee(clientEmployeeDto))
                .isInstanceOf(RuntimeException.class)
                .hasMessage("Database error");
    }


}

