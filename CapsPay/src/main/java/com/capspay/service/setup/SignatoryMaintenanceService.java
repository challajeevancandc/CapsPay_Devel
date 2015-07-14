package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.SignatoryMaintenanceDto;

public interface SignatoryMaintenanceService {

	List<SignatoryMaintenanceDto> getSignatoryMaintenanceList(Long ideor);

	SignatoryMaintenanceDto saveOrUpdateSignatoryMaintenance(
			SignatoryMaintenanceDto signatoryMaintenanceDto);
}
