package com.capspay.service.eor;

import com.capspay.dto.combo.EorEmployeeI9DocumentCombo;
import com.capspay.dto.combo.StateW4ComboDto;
import com.capspay.dto.common.ExternalRequestDto;
import com.capspay.dto.eor.*;
import com.capspay.model.eor.EorEmployeeClientRehire;
import com.capspay.model.eor.EorEmployeeMailingAddress;
import com.capspay.model.eor.EorEmployeeMaster;
import com.capspay.model.projects.PayrollInput;

import java.util.List;
import java.util.Map;

public interface EmployeeOnboardingService {

    String i9EmployeeValidation(EorEmployeeDataDto eorEmployeeDataDto) throws Exception;
    String w4EmployeeValidation(EorEmployeeDataDto eorEmployeeDataDto) throws Exception;
    String w9EmployeeValidation(EorEmployeeDataDto eorEmployeeDataDto) throws Exception;
    EorEmployeeMappingDataDto createEmployee(EmployeeFormDataDto employeeFormDataDto, PayrollInput payrollInput, String isDraft) throws Exception;
    EorEmployeeMappingDataDto updateEmployee(EmployeeFormDataDto employeeFormDataDto, PayrollInput payrollInput) throws Exception;
    void createW9Employee(W9FormDto w9FormData, EmployeeFormDataDto employeeFormDataDto, Integer fileInputId, Long batchId, PayrollInput w9PayrollInput, PayrollInput i9PayrollInput, String packageTrackingId, String fileNameAndPageNo) throws Exception;
    void updateW9Employee(W9FormDto w9FormData, Integer fileInputId, Long batchId, PayrollInput w9PayrollInput, I9FormDto i9FormData, String packageTrackingId) throws Exception;
    List<Map<String, Object>> getEorEmployeeDetailsForAutomation(Integer eorId, String lastName, String firstName, String ssn, Integer employeeTypeId, String addressLine1, String city, String state, String zip, String country) throws Exception;
    EorEmployeeMailingAddress saveOrUpdateEorEmployeeMailingAddressByAutomation (EorEmployeeMailingAddress eorEmployeeMailingAddress) throws Exception;
    EorEmployeeMaster getEmployeeNameDetailsBySsn(String ssn) throws Exception;
    List<ExternalRequestDto> getPayrollInputInformationByTrackingId (Long batchId, String packageTrackingId);
}