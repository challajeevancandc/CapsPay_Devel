package com.capspay.service.projects.impl;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.ProjectEmployeeEventProducerFPSProxy;
import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.projects.ProjectEmployeeDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.eor.ProjectEmployeeEventDto;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.service.client.ClientEmployeeService;
import com.capspay.utils.ApplicationConstants;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

/**
 * Unit tests for ProjectEmployeeServiceImpl.saveOrUpdateProjectEmployee method
 */
@ExtendWith(MockitoExtension.class)
public class ProjectEmployeeServiceImplTest {

    @Mock
    private ProjectEmployeeDao projectEmployeeDao;

    @Mock
    private ClientEmployeeDao clientEmployeeDao;

    @Mock
    private ClientEmployeeService clientEmployeeService;

    @Mock
    private ProjectEmployeeEventProducerFPSProxy projectEmployeeEventProducerFPSProxy;

    @Mock
    private CommonDao commonDao;

    @InjectMocks
    private ProjectEmployeeServiceImpl projectEmployeeService;

    private ProjectEmployeeDto projectEmployeeDto;
    private ProjectEmployee projectEmployee;
    private ClientEmployeeDto clientEmployeeDto;
    private ClientEmployee clientEmployee;

    @BeforeEach
    public void setUp() {
        projectEmployeeDto = new ProjectEmployeeDto();
        projectEmployeeDto.setClientId(1);
        projectEmployeeDto.setProjectId(100);
        projectEmployeeDto.setContractId(10);
        projectEmployeeDto.setContractUnionId(5);
        projectEmployeeDto.setContractUnionScheduleId(3);
        projectEmployeeDto.setFirstName("John");
        projectEmployeeDto.setLastName("Doe");
        projectEmployeeDto.setSsn("123456789");
        projectEmployeeDto.setUpdateUser(1);
        projectEmployeeDto.setDeleted(0);
        projectEmployeeDto.setUpdateCount(0);
        projectEmployeeDto.setWorkersCompensationType("WC1");
        projectEmployeeDto.setEorEmployeeId(200);
        projectEmployeeDto.setEorId(50);

        projectEmployee = new ProjectEmployee();
        projectEmployee.setProjectEmployeeId(1);
        projectEmployee.setProjectId(100);
        projectEmployee.setClientEmployeeId(1);
        projectEmployee.setUpdateCount(0);
        projectEmployee.setDeleted(0);

        clientEmployeeDto = new ClientEmployeeDto();
        clientEmployeeDto.setClientEmployeeId(1);
        clientEmployeeDto.setClientId(1);
        clientEmployeeDto.setFirstName("John");
        clientEmployeeDto.setLastName("Doe");
        clientEmployeeDto.setEorEmployeeId(200);

        clientEmployee = new ClientEmployee();
        clientEmployee.setClientEmployeeId(1);
        clientEmployee.setClientId(1);
        clientEmployee.setEorEmployeeId(200);
    }

    @Test
    public void testSaveNewProjectEmployee_Success() throws Exception {
        // Arrange
        projectEmployeeDto.setProjectEmployeeId(null);
        projectEmployeeDto.setClientEmployeeId(null);
        projectEmployeeDto.setBatchId(null); // Ensure batchId is null to skip timecard logic
        projectEmployeeDto.setDeleted(0);

        ClientEmployeeDto existingClientEmp = new ClientEmployeeDto();
        existingClientEmp.setClientEmployeeId(1);
        existingClientEmp.setClientId(1);
        existingClientEmp.setProjectEmployeeId(null);
        existingClientEmp.setEorEmployeeId(200);

        ProjectEmployee savedProjectEmployee = new ProjectEmployee();
        savedProjectEmployee.setProjectEmployeeId(10);
        savedProjectEmployee.setClientEmployeeId(1);
        savedProjectEmployee.setProjectId(100);
        savedProjectEmployee.setUpdateCount(0);
        savedProjectEmployee.setSource(ApplicationConstants.PROJEMP);
        savedProjectEmployee.setContractId(10);
        savedProjectEmployee.setContractUnionId(5);
        savedProjectEmployee.setContractUnionScheduleId(3);
        savedProjectEmployee.setDeleted(0);
        savedProjectEmployee.setWorkersCompensationType("WC1");
        savedProjectEmployee.setUpdateUser(1);

        when(clientEmployeeDao.getClientEmployeeByNameAndSsn(anyInt(), anyString(), anyString(),
                anyString(), anyInt(), anyInt(), anyInt(), anyInt(), anyInt())).thenReturn(existingClientEmp);
        when(projectEmployeeDao.checkProjectEmployeeExists(anyInt(), anyInt(), anyInt(), anyInt(),
                anyInt(), anyString())).thenReturn("");
        when(projectEmployeeDao.saveOrUpdateProjectEmployee(any(ProjectEmployee.class))).thenReturn(savedProjectEmployee);
        doNothing().when(projectEmployeeEventProducerFPSProxy).sendEvent(any(ProjectEmployeeEventDto.class), any(ActionType.class));

        // Act
        ProjectEmployeeDto result = projectEmployeeService.saveOrUpdateProjectEmployee(projectEmployeeDto, 0);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result.getProjectEmployeeId()).isEqualTo(10);
        assertThat(result.getClientEmployeeId()).isEqualTo(1);
        verify(projectEmployeeDao).saveOrUpdateProjectEmployee(argThat(emp ->
                emp.getProjectEmployeeId() == null && emp.getUpdateCount() == 0));
        verify(projectEmployeeEventProducerFPSProxy).sendEvent(any(ProjectEmployeeEventDto.class), eq(ActionType.UPDATE));
    }

    @Test
    public void testUpdateProjectEmployee_Success() throws Exception {
        // Arrange
        projectEmployeeDto.setProjectEmployeeId(1);
        projectEmployeeDto.setClientEmployeeId(1);
        projectEmployeeDto.setUpdateCount(0);
        projectEmployeeDto.setDeleted(0);
        projectEmployeeDto.setBatchId(null); // Ensure batchId is null to skip timecard logic

        ProjectEmployee existingProjEmp = new ProjectEmployee();
        existingProjEmp.setProjectEmployeeId(1);
        existingProjEmp.setUpdateCount(0);
        existingProjEmp.setClientEmployeeId(1);
        existingProjEmp.setProjectId(100);
        existingProjEmp.setContractId(10);
        existingProjEmp.setContractUnionId(5);
        existingProjEmp.setContractUnionScheduleId(3);
        existingProjEmp.setDeleted(0);

        ProjectEmployee updatedProjEmp = new ProjectEmployee();
        updatedProjEmp.setProjectEmployeeId(1);
        updatedProjEmp.setClientEmployeeId(1);
        updatedProjEmp.setUpdateCount(1);
        updatedProjEmp.setSource(ApplicationConstants.PROJEMP);
        updatedProjEmp.setProjectId(100);
        updatedProjEmp.setContractId(10);
        updatedProjEmp.setContractUnionId(5);
        updatedProjEmp.setContractUnionScheduleId(3);
        updatedProjEmp.setDeleted(0);
        updatedProjEmp.setWorkersCompensationType("WC1");
        updatedProjEmp.setUpdateUser(1);

        when(commonDao.getEntityById(ProjectEmployee.class, 1)).thenReturn(existingProjEmp);
        when(projectEmployeeDao.saveOrUpdateProjectEmployee(any(ProjectEmployee.class))).thenReturn(updatedProjEmp);
        doNothing().when(projectEmployeeEventProducerFPSProxy).sendEvent(any(ProjectEmployeeEventDto.class), any(ActionType.class));

        // Act
        ProjectEmployeeDto result = projectEmployeeService.saveOrUpdateProjectEmployee(projectEmployeeDto, 0);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result.getProjectEmployeeId()).isEqualTo(1);
        assertThat(result.getUpdateCount()).isEqualTo(1);
        verify(projectEmployeeDao).saveOrUpdateProjectEmployee(argThat(emp -> emp.getUpdateCount() == 1));
    }


    @Test
    public void testDeleteProjectEmployee_Success() throws Exception {
        // Arrange
        projectEmployeeDto.setProjectEmployeeId(1);
        projectEmployeeDto.setClientEmployeeId(1);
        projectEmployeeDto.setDeleted(1);
        projectEmployeeDto.setUpdateCount(0);

        ProjectEmployee existingProjEmp = new ProjectEmployee();
        existingProjEmp.setProjectEmployeeId(1);
        existingProjEmp.setUpdateCount(0);
        existingProjEmp.setClientEmployeeId(1);

        when(commonDao.getEntityById(ProjectEmployee.class, 1)).thenReturn(existingProjEmp);
        when(projectEmployeeDao.checkEmployeeInUse(1)).thenReturn(null);
        doNothing().when(projectEmployeeDao).deleteEmProjectEmployeeByPrimaryKey(1, 1);
        doNothing().when(projectEmployeeEventProducerFPSProxy).sendEvent(any(ProjectEmployeeEventDto.class), any(ActionType.class));

        // Act
        ProjectEmployeeDto result = projectEmployeeService.saveOrUpdateProjectEmployee(projectEmployeeDto, 0);

        // Assert
        assertThat(result).isNotNull();
        verify(projectEmployeeDao).checkEmployeeInUse(1);
        verify(projectEmployeeDao).deleteEmProjectEmployeeByPrimaryKey(1, 1);
    }

    @Test
    public void testDeleteProjectEmployee_InUseBatch() throws Exception {
        // Arrange
        projectEmployeeDto.setProjectEmployeeId(1);
        projectEmployeeDto.setClientEmployeeId(1);
        projectEmployeeDto.setDeleted(1);
        projectEmployeeDto.setUpdateCount(0);

        ProjectEmployee existingProjEmp = new ProjectEmployee();
        existingProjEmp.setProjectEmployeeId(1);
        existingProjEmp.setUpdateCount(0);
        existingProjEmp.setClientEmployeeId(1);

        when(commonDao.getEntityById(ProjectEmployee.class, 1)).thenReturn(existingProjEmp);
        when(projectEmployeeDao.checkEmployeeInUse(1)).thenReturn("12345");

        // Act
        ProjectEmployeeDto result = projectEmployeeService.saveOrUpdateProjectEmployee(projectEmployeeDto, 0);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result.getUpdateCount()).isEqualTo(-7);
        assertThat(result.getMessage()).contains("Cannot delete employee - it is in use in batch 12345");
        verify(projectEmployeeDao, never()).deleteEmProjectEmployeeByPrimaryKey(anyInt(), anyInt());
    }


}
