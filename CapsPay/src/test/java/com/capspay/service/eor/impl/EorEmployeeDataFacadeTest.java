package com.capspay.service.eor.impl;

import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dto.eor.*;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.utils.GtnConstants;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Collections;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class EorEmployeeDataFacadeTest {

    @Mock
    private EorEmployeeService eorEmployeeService;

    @Mock
    private EorEmployeeDao eorEmployeeDao;

    @InjectMocks
    private EorEmployeeDataFacade eorEmployeeDataFacade;

    private Integer eorId;
    private Integer eorEmployeeId;
    private Integer clientId;
    private EorEmployeeDataDto employeeDataDto;

    @BeforeEach
    void setUp() {
        eorId = 1;
        eorEmployeeId = 100;
        clientId = 1;

        employeeDataDto = new EorEmployeeDataDto();
        employeeDataDto.setEorEmployeeId(eorEmployeeId);
    }

    @Test
    void testGetEorEmployeeDetailedData_RegularEmployeeWithDirectDeposit() throws Exception {
        // Setup regular employee with direct deposit
        employeeDataDto.setEmployeeType("REGULAR");
        employeeDataDto.setIsDirectDeposit(1);

        // Mock service response
        when(eorEmployeeService.getEorEmployeeDataDetails(eorId, eorEmployeeId, clientId))
                .thenReturn(Collections.singletonList(employeeDataDto));

        // Mock DAO responses
        List<EorEmployeeW4StateDto> w4States = Collections.singletonList(new EorEmployeeW4StateDto());
        when(eorEmployeeDao.getEorEmployeeW4StateDataDetails(eorEmployeeId)).thenReturn(w4States);

        EorEmployeeEmergencyContactDto emergencyContact = new EorEmployeeEmergencyContactDto();
        when(eorEmployeeDao.getEmployeeEmergencyContactList(eorEmployeeId)).thenReturn(emergencyContact);

        List<EorEmployeeDirectDepositDto> directDeposits = Collections.singletonList(new EorEmployeeDirectDepositDto());
        when(eorEmployeeDao.getEorEmployeeDirectDepositListByEorEmployeeId(eorEmployeeId)).thenReturn(directDeposits);

        EorEmployeeI9Dto i9Dto = new EorEmployeeI9Dto();
        when(eorEmployeeDao.getI9DocumentsLIst(eorEmployeeId)).thenReturn(i9Dto);

        // Execute
        List<EorEmployeeDetailedDataDto> result = eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId, clientId);

        // Verify
        assertThat(result)
                .isNotNull()
                .hasSize(1);

        EorEmployeeDetailedDataDto detailedDto = result.get(0);
        assertThat(detailedDto.getEorEmployeeId()).isEqualTo(eorEmployeeId);
        assertThat(detailedDto.getEorEmployeeW4StateList()).isEqualTo(w4States);
        assertThat(detailedDto.getEorEmployeeDirectDepositList()).isEqualTo(directDeposits);
        assertThat(detailedDto.getEorEmployeeEmergencyContactDto()).isEqualTo(emergencyContact);
        assertThat(detailedDto.getEorEmployeeI9Dto()).isEqualTo(i9Dto);

        // Verify method calls
        verify(eorEmployeeDao).getEorEmployeeW4StateDataDetails(eorEmployeeId);
        verify(eorEmployeeDao).getEmployeeEmergencyContactList(eorEmployeeId);
        verify(eorEmployeeDao).getEorEmployeeDirectDepositListByEorEmployeeId(eorEmployeeId);
        verify(eorEmployeeDao).getI9DocumentsLIst(eorEmployeeId);
        verify(eorEmployeeDao, never()).getEorEmployeeCorporationStateListById(any());
    }

    @Test
    void testGetEorEmployeeDetailedData_RegularEmployeeWithoutDirectDeposit() throws Exception {
        // Setup regular employee without direct deposit
        employeeDataDto.setEmployeeType("REGULAR");
        employeeDataDto.setIsDirectDeposit(0);

        when(eorEmployeeService.getEorEmployeeDataDetails(eorId, eorEmployeeId, clientId))
                .thenReturn(Collections.singletonList(employeeDataDto));

        List<EorEmployeeW4StateDto> w4States = Collections.singletonList(new EorEmployeeW4StateDto());
        when(eorEmployeeDao.getEorEmployeeW4StateDataDetails(eorEmployeeId)).thenReturn(w4States);

        EorEmployeeEmergencyContactDto emergencyContact = new EorEmployeeEmergencyContactDto();
        when(eorEmployeeDao.getEmployeeEmergencyContactList(eorEmployeeId)).thenReturn(emergencyContact);

        EorEmployeeI9Dto i9Dto = new EorEmployeeI9Dto();
        when(eorEmployeeDao.getI9DocumentsLIst(eorEmployeeId)).thenReturn(i9Dto);

        // Execute
        List<EorEmployeeDetailedDataDto> result = eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId, clientId);

        // Verify
        assertThat(result).hasSize(1);
        EorEmployeeDetailedDataDto detailedDto = result.get(0);
        assertThat(detailedDto.getEorEmployeeDirectDepositList()).isNull();

        verify(eorEmployeeDao, never()).getEorEmployeeDirectDepositListByEorEmployeeId(any());
    }

    @Test
    void testGetEorEmployeeDetailedData_RegularEmployeeWithoutNullDirectDeposit() throws Exception {
        // Setup regular employee without direct deposit
        employeeDataDto.setEmployeeType("REGULAR");
        employeeDataDto.setIsDirectDeposit(null);

        when(eorEmployeeService.getEorEmployeeDataDetails(eorId, eorEmployeeId, clientId))
                .thenReturn(Collections.singletonList(employeeDataDto));

        List<EorEmployeeW4StateDto> w4States = Collections.singletonList(new EorEmployeeW4StateDto());
        when(eorEmployeeDao.getEorEmployeeW4StateDataDetails(eorEmployeeId)).thenReturn(w4States);

        EorEmployeeEmergencyContactDto emergencyContact = new EorEmployeeEmergencyContactDto();
        when(eorEmployeeDao.getEmployeeEmergencyContactList(eorEmployeeId)).thenReturn(emergencyContact);

        EorEmployeeI9Dto i9Dto = new EorEmployeeI9Dto();
        when(eorEmployeeDao.getI9DocumentsLIst(eorEmployeeId)).thenReturn(i9Dto);

        // Execute
        List<EorEmployeeDetailedDataDto> result = eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId, clientId);

        // Verify
        assertThat(result).hasSize(1);
        EorEmployeeDetailedDataDto detailedDto = result.get(0);
        assertThat(detailedDto.getEorEmployeeDirectDepositList()).isNull();

        verify(eorEmployeeDao, never()).getEorEmployeeDirectDepositListByEorEmployeeId(any());
    }

    @Test
    void testGetEorEmployeeDetailedData_RegularEmployeeWithNullClientId() throws Exception {
        clientId = null;
        // Setup regular employee with direct deposit
        employeeDataDto.setEmployeeType("REGULAR");
        employeeDataDto.setIsDirectDeposit(1);

        // Mock service response
        when(eorEmployeeService.getEorEmployeeDataDetails(eorId, eorEmployeeId, clientId))
                .thenReturn(Collections.singletonList(employeeDataDto));

        // Mock DAO responses
        List<EorEmployeeW4StateDto> w4States = Collections.singletonList(new EorEmployeeW4StateDto());
        when(eorEmployeeDao.getEorEmployeeW4StateDataDetails(eorEmployeeId)).thenReturn(w4States);

        EorEmployeeEmergencyContactDto emergencyContact = new EorEmployeeEmergencyContactDto();
        when(eorEmployeeDao.getEmployeeEmergencyContactList(eorEmployeeId)).thenReturn(emergencyContact);

        List<EorEmployeeDirectDepositDto> directDeposits = Collections.singletonList(new EorEmployeeDirectDepositDto());
        when(eorEmployeeDao.getEorEmployeeDirectDepositListByEorEmployeeId(eorEmployeeId)).thenReturn(directDeposits);

        EorEmployeeI9Dto i9Dto = new EorEmployeeI9Dto();
        when(eorEmployeeDao.getI9DocumentsLIst(eorEmployeeId)).thenReturn(i9Dto);

        // Execute
        List<EorEmployeeDetailedDataDto> result = eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId, clientId);

        // Verify
        assertThat(result)
                .isNotNull()
                .hasSize(1);

        EorEmployeeDetailedDataDto detailedDto = result.get(0);
        assertThat(detailedDto.getEorEmployeeId()).isEqualTo(eorEmployeeId);
        assertThat(detailedDto.getEorEmployeeW4StateList()).isEqualTo(w4States);
        assertThat(detailedDto.getEorEmployeeDirectDepositList()).isEqualTo(directDeposits);
        assertThat(detailedDto.getEorEmployeeEmergencyContactDto()).isEqualTo(emergencyContact);
        assertThat(detailedDto.getEorEmployeeI9Dto()).isEqualTo(i9Dto);

        // Verify method calls
        verify(eorEmployeeDao).getEorEmployeeW4StateDataDetails(eorEmployeeId);
        verify(eorEmployeeDao).getEmployeeEmergencyContactList(eorEmployeeId);
        verify(eorEmployeeDao).getEorEmployeeDirectDepositListByEorEmployeeId(eorEmployeeId);
        verify(eorEmployeeDao).getI9DocumentsLIst(eorEmployeeId);
        verify(eorEmployeeDao, never()).getEorEmployeeCorporationStateListById(any());
    }

    @Test
    void testGetEorEmployeeDetailedData_CorporateEmployee() throws Exception {
        // Setup corporate employee
        employeeDataDto.setEmployeeType(GtnConstants.CORP_EMPLOYEE);
        employeeDataDto.setEorEmployeeCorporationId(200);
        employeeDataDto.setIsDirectDeposit(0);

        when(eorEmployeeService.getEorEmployeeDataDetails(eorId, eorEmployeeId, clientId))
                .thenReturn(Collections.singletonList(employeeDataDto));

        List<EorEmployeeCorporationStateDto> corpStates = Collections.singletonList(new EorEmployeeCorporationStateDto());
        when(eorEmployeeDao.getEorEmployeeCorporationStateListById(200)).thenReturn(corpStates);

        EorEmployeeEmergencyContactDto emergencyContact = new EorEmployeeEmergencyContactDto();
        when(eorEmployeeDao.getEmployeeEmergencyContactList(eorEmployeeId)).thenReturn(emergencyContact);

        EorEmployeeI9Dto i9Dto = new EorEmployeeI9Dto();
        when(eorEmployeeDao.getI9DocumentsLIst(eorEmployeeId)).thenReturn(i9Dto);

        // Execute
        List<EorEmployeeDetailedDataDto> result = eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId, clientId);

        // Verify
        assertThat(result).hasSize(1);
        EorEmployeeDetailedDataDto detailedDto = result.get(0);
        assertThat(detailedDto.getEorEmployeeCorporationStateList()).isEqualTo(corpStates);
        assertThat(detailedDto.getEorEmployeeW4StateList()).isNull();
        assertThat(detailedDto.getEorEmployeeEmergencyContactDto()).isEqualTo(emergencyContact);
        assertThat(detailedDto.getEorEmployeeI9Dto()).isEqualTo(i9Dto);

        verify(eorEmployeeDao).getEorEmployeeCorporationStateListById(200);
        verify(eorEmployeeDao, never()).getEorEmployeeW4StateDataDetails(any());
        verify(eorEmployeeDao, never()).getEorEmployeeDirectDepositListByEorEmployeeId(any());
    }

    @Test
    void testGetEorEmployeeDetailedData_NullEmployeeType() throws Exception {
        // Setup employee with null employee type
        employeeDataDto.setEmployeeType(null);
        employeeDataDto.setIsDirectDeposit(1);

        when(eorEmployeeService.getEorEmployeeDataDetails(eorId, eorEmployeeId, clientId))
                .thenReturn(Collections.singletonList(employeeDataDto));

        EorEmployeeEmergencyContactDto emergencyContact = new EorEmployeeEmergencyContactDto();
        when(eorEmployeeDao.getEmployeeEmergencyContactList(eorEmployeeId)).thenReturn(emergencyContact);

        List<EorEmployeeDirectDepositDto> directDeposits = Collections.singletonList(new EorEmployeeDirectDepositDto());
        when(eorEmployeeDao.getEorEmployeeDirectDepositListByEorEmployeeId(eorEmployeeId)).thenReturn(directDeposits);

        EorEmployeeI9Dto i9Dto = new EorEmployeeI9Dto();
        when(eorEmployeeDao.getI9DocumentsLIst(eorEmployeeId)).thenReturn(i9Dto);

        // Execute
        List<EorEmployeeDetailedDataDto> result = eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId, clientId);

        // Verify
        assertThat(result).hasSize(1);
        EorEmployeeDetailedDataDto detailedDto = result.get(0);
        assertThat(detailedDto.getEorEmployeeW4StateList()).isNull();
        assertThat(detailedDto.getEorEmployeeCorporationStateList()).isNull();
        assertThat(detailedDto.getEorEmployeeDirectDepositList()).isEqualTo(directDeposits);

        verify(eorEmployeeDao, never()).getEorEmployeeW4StateDataDetails(any());
        verify(eorEmployeeDao, never()).getEorEmployeeCorporationStateListById(any());
    }

    @Test
    void testGetEorEmployeeDetailedData_EmptyResult() throws Exception {
        when(eorEmployeeService.getEorEmployeeDataDetails(eorId, eorEmployeeId, clientId))
                .thenReturn(Collections.emptyList());

        List<EorEmployeeDetailedDataDto> result = eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId,clientId);

        assertThat(result)
                .isNotNull()
                .isEmpty();

        verifyNoInteractions(eorEmployeeDao);
    }

    @Test
    void testGetEorEmployeeDetailedData_NullResult() throws Exception {
        when(eorEmployeeService.getEorEmployeeDataDetails(eorId, eorEmployeeId, clientId)).thenReturn(null);

        List<EorEmployeeDetailedDataDto> result = eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId, clientId);

        assertThat(result)
                .isNotNull()
                .isEmpty();

        verifyNoInteractions(eorEmployeeDao);
    }

    @Test
    void testGetEorEmployeeDetailedData_ExceptionHandling() throws Exception {
        when(eorEmployeeService.getEorEmployeeDataDetails(eorId, eorEmployeeId, clientId))
                .thenThrow(new RuntimeException("Test exception"));

        assertThatThrownBy(() -> eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId, clientId))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("Test exception");
    }
}