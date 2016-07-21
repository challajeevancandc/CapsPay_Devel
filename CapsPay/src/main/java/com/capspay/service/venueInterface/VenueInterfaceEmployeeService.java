package com.capspay.service.venueInterface;

import java.util.List;

import com.capspay.dto.venueInterface.VenueInterfaceEmployeeDto;
import com.capspay.utils.VenueInterfaceStatusEnum;

public interface VenueInterfaceEmployeeService {

	List<VenueInterfaceEmployeeDto> getVenueInterfaceEmployee(Long interfaceBatchId);
	void updateEmployeeStatus(List<Integer> employeeIds, VenueInterfaceStatusEnum status, String message, Integer updateUser);
}
