package com.capspay.service.venueInterface;

import java.util.List;

import com.capspay.dto.venueInterface.VenueInterfaceEmployeeDto;

public interface VenueInterfaceEmployeeService {

	VenueInterfaceEmployeeDto getVenueInterfaceEmployee(Long interfaceBatchId);
	void updateEmployeeStatus(List<Long> employeeIds, String status, String message, Integer updateUser);
}
