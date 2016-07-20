package com.capspay.dao.venueInterface;

import java.util.List;

import com.capspay.dto.venueInterface.VenueInterfaceEmployeeDto;

public interface VenueInterfaceEmployeeDao {

	VenueInterfaceEmployeeDto getVenueInterfaceEmployee(Long interfaceBatchId);
	void updateEmployeeStatus(List<Long> employeeIds, String status, String message, Integer updateUser);
}
