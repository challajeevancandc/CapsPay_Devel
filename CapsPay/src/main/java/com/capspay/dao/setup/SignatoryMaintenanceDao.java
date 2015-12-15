package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.SignatoryMaintenanceDto;
import com.capspay.model.setup.SignatoryMaintenance;

public interface SignatoryMaintenanceDao {

	List<SignatoryMaintenanceDto> getSignatoryMaintenanceList(Integer eorId);

	SignatoryMaintenance saveOrUpdateSignatoryMaintenance(SignatoryMaintenance signatoryMaintenance);
}
