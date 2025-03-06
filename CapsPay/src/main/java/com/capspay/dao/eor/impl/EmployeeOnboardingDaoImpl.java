package com.capspay.dao.eor.impl;

import com.capspay.dao.eor.EmployeeOnboardingDao;
import com.capspay.dto.common.ExternalRequestDto;
import com.capspay.dto.eor.OnboardingDirectDepositDetailsDto;
import com.capspay.model.eor.EorEmployeeMaster;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class EmployeeOnboardingDaoImpl implements EmployeeOnboardingDao {

    @Autowired
    private SqlSessionTemplate sessionTemplate;

    @Override
    public String getIsoByCountry(String country) {
        String iso = sessionTemplate.selectOne("employeeOnboardingSqlMap.getIsoByCountry", country);
        return iso;
    }

    @Override
    public String getCitizenStatusByMasterId(Integer eorEmployeeMasterId) {
        String citizen = sessionTemplate.selectOne("employeeOnboardingSqlMap.getCitizenStatusByMasterId", eorEmployeeMasterId);
        return citizen;
    }

    @Override
    public List<Map<String, Object>> getEorEmployeeDetailsForAutomation(Integer eorId, String lastName, String firstName, String ssn, Integer employeeTypeId, String addressLine1, String city, String state, String zip, String country) {
        Map<String, Object> params = new HashMap<String, Object>();
        params.put("eorId", eorId);
        params.put("lastName", lastName);
        params.put("firstName", firstName);
        params.put("ssn", ssn);
        params.put("employeeTypeId", employeeTypeId);
        params.put("addressLine1", addressLine1);
        params.put("city", city);
        params.put("state", state);
        params.put("zip", zip);
        params.put("country", country);
        List<Map<String, Object>> eorEmployeeDetails = sessionTemplate.selectList("employeeOnboardingSqlMap.getEorEmployeeDetailsForAutomation", params);
        return eorEmployeeDetails;
    }

    @Override
    public EorEmployeeMaster getEmployeeNameDetailsBySsn(String ssn) {
        List<EorEmployeeMaster> employeeNameDetails = new ArrayList<>();
        employeeNameDetails = sessionTemplate.selectList("employeeOnboardingSqlMap.getEmployeeNameDetailsBySsn", ssn);
        if (employeeNameDetails != null && !employeeNameDetails.isEmpty()) {
            return employeeNameDetails.get(0);
        }
        return null;
    }

    @Override
    public List<ExternalRequestDto> getPayrollInputInformationByTrackingId (Long batchId, String packageTrackingId) {
        List<ExternalRequestDto> payrollInputInfo = new ArrayList<>();
        Map<String, Object> params = new HashMap<String, Object>();
        params.put("batchId", batchId);
        params.put("packageTrackingId", packageTrackingId);
        payrollInputInfo = sessionTemplate.selectList("employeeOnboardingSqlMap.getPayrollInputInformationByTrackingId", params);
        return payrollInputInfo;
    }
}
