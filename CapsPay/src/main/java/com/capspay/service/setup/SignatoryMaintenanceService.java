package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.SignatoryMaintenanceDto;

public interface SignatoryMaintenanceService {

	List<SignatoryMaintenanceDto> getSignatoryMaintenanceList(Integer eorId) throws Exception;

	SignatoryMaintenanceDto saveOrUpdateSignatoryMaintenance(SignatoryMaintenanceDto signatoryMaintenanceDto) throws Exception;
}
