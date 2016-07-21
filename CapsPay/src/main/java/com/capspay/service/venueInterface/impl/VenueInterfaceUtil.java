package com.capspay.service.venueInterface.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;

import com.capspay.dao.venueInterface.VenueInterfaceBatchDao;
import com.capspay.dao.venueInterface.VenueInterfaceEmployeeDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.venueInterface.VenueInterfaceBatchDto;
import com.capspay.dto.venueInterface.VenueInterfaceEmployeeDto;
import com.capspay.dto.venueInterface.VenueInterfaceJobDto;
import com.capspay.utils.VenueInterfaceStatusEnum;

public class VenueInterfaceUtil {

	@Autowired
	VenueInterfaceEmployeeDao venueInterfaceEmployeeDao;
	
	@Autowired
	VenueInterfaceBatchDao venueInterfaceBatchDao;
	
	public  void processVenueInterfaceJob(VenueInterfaceJobDto job) throws Exception {
		if (job.getVenueEmployeeList().size() > 0) {
			processVenueEmployees(job);
		}
		
		if (job.getVenueTimecardList().size() > 0) {
			try {
				// processVenueTimecards(job);
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
		VenueInterfaceBatchDto batch = job.getVenueBatch();
		batch.setStatus(VenueInterfaceStatusEnum.PROCESSED.name());
		venueInterfaceBatchDao.updateBatchStatus(batch);
	}
	
	private void processVenueEmployees(VenueInterfaceJobDto job) {
		VenueInterfaceEmployeeUtil viInterfaceEmployeeUtil = new VenueInterfaceEmployeeUtil();
		// Sanity check
		if (job.getVenueEmployeeList() == null || job.getVenueEmployeeList().isEmpty())
			return;

		// Get a list of SSNs and a list of existing EmEmployees for clientId existingEmEmployees
		List<String> ssns = new ArrayList<String>();
		for (VenueInterfaceEmployeeDto employee : job.getVenueEmployeeList())ssns.add(employee.getSsn());
		// Get a list of existing EmEmployees in this group of SSNs

		List<ClientEmployeeDto> emEmployees = venueInterfaceEmployeeDao.getClientEmployeeBySsn(job.getClientRow().getClientId(), ssns);

		// Create a SSN,EmEmployee map
		Map<String, ClientEmployeeDto> emEmployeeMap = new HashMap<String, ClientEmployeeDto>();
		for (ClientEmployeeDto employee : emEmployees)
			emEmployeeMap.put(employee.getSsn(), employee);

		// Get a list of VenueInterfaceEmployees that need to be created. newEmployeeList
		List<VenueInterfaceEmployeeDto> newEmployeeList = new ArrayList<VenueInterfaceEmployeeDto>();
		for (VenueInterfaceEmployeeDto employee : job.getVenueEmployeeList()) {
			if (emEmployeeMap.containsKey(employee.getSsn())) {
				continue;
			}
			// If the SSN cannot be found
			newEmployeeList.add(employee);
		}

		viInterfaceEmployeeUtil.processNewEmployees(newEmployeeList, job);

		// Update existing employees - at the moment there is nothing to update
		// ViInterfaceEmployeeUtil.updateExistingEmployees(emEmployeeMap, job);
	}
}
