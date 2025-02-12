package com.capspay.dao.eor;

import com.capspay.dto.common.ExternalRequestDto;
import com.capspay.dto.eor.OnboardingDirectDepositDetailsDto;
import com.capspay.model.eor.EorEmployeeMaster;

import java.util.List;
import java.util.Map;

public interface EmployeeOnboardingDao {

    String getIsoByCountry(String country);
    String getCitizenStatusByMasterId(Integer eorEmployeeMasterId);
    List<Map<String, Object>> getEorEmployeeDetailsForAutomation(Integer eorId, String lastName, String firstName, String ssn, Integer employeeTypeId, String addressLine1, String city, String state, String zip, String country);
    EorEmployeeMaster getEmployeeNameDetailsBySsn(String ssn);
    List<ExternalRequestDto> getPayrollInputInformationByTrackingId (Long batchId, String packageTrackingId);


}
