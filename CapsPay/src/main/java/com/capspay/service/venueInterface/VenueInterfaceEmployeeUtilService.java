package com.capspay.service.venueInterface;

import java.util.List;
import java.util.Map;

import com.capspay.dto.venueInterface.VenueInterfaceEmployeeDto;
import com.capspay.dto.venueInterface.VenueInterfaceJobDto;
import com.capspay.dto.venueInterface.VenueInterfaceTimecardDto;

public interface VenueInterfaceEmployeeUtilService {
	Map<VenueInterfaceEmployeeDto, String> validateEmployeeList(List<VenueInterfaceEmployeeDto> empList);
	boolean validateEorEmployeeData(VenueInterfaceEmployeeDto interfaceEmployee);
	void processNewEmployees(List<VenueInterfaceEmployeeDto> newEmployeeList, VenueInterfaceJobDto job);
	Map<VenueInterfaceTimecardDto, String> validateViTcList(List<VenueInterfaceTimecardDto> tcList, Integer clientId);
	
}
