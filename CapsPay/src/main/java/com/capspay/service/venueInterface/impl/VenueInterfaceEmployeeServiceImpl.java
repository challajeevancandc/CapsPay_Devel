package com.capspay.service.venueInterface.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.venueInterface.VenueInterfaceEmployeeDao;
import com.capspay.dto.venueInterface.VenueInterfaceEmployeeDto;
import com.capspay.service.venueInterface.VenueInterfaceEmployeeService;
import com.capspay.utils.VenueInterfaceStatusEnum;

@Service(value = "VenueInterfaceEmployeeService")
@Transactional
public class VenueInterfaceEmployeeServiceImpl implements VenueInterfaceEmployeeService {
	private static final Logger logger = LoggerFactory.getLogger(VenueInterfaceEmployeeServiceImpl.class);

	@Autowired
	VenueInterfaceEmployeeDao venueInterfaceEmployeeDao;
	

	public List<VenueInterfaceEmployeeDto> getVenueInterfaceEmployee(Long interfaceBatchId) {
		List<VenueInterfaceEmployeeDto> venueInterfaceEmployeeDto = null;
		venueInterfaceEmployeeDto = venueInterfaceEmployeeDao.getVenueInterfaceEmployee(interfaceBatchId);
		return venueInterfaceEmployeeDto;
	}
	
	public void updateEmployeeStatus(List<Integer> employeeIds, VenueInterfaceStatusEnum status, String message, Integer updateUser) {
		venueInterfaceEmployeeDao.updateEmployeeStatus(employeeIds, status, message, updateUser);
	}
	
	
}
