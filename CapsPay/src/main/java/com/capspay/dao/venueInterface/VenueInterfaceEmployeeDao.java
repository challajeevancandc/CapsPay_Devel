package com.capspay.dao.venueInterface;

import java.util.List;

import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.venueInterface.VenueInterfaceEmployeeDto;
import com.capspay.utils.VenueInterfaceStatusEnum;

public interface VenueInterfaceEmployeeDao {

	List<VenueInterfaceEmployeeDto> getVenueInterfaceEmployee(Long interfaceBatchId);
	void updateEmployeeStatus(List<Integer> employeeIds, VenueInterfaceStatusEnum status, String message, Integer updateUser);
	List<ClientEmployeeDto> getClientEmployeeBySsn(Integer clientId,List<String> sscns);
	List<String> getExistingEorSsnList(List<String> sscns);
}
