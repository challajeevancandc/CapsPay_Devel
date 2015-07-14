package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.SignatoryMaintenance;

public interface SignatoryMaintenanceDao {

	List<SignatoryMaintenance> getSignatoryMaintenanceList(Long ideor);

	SignatoryMaintenance saveOrUpdateSignatoryMaintenance(
			SignatoryMaintenance signatoryMaintenance);
}
