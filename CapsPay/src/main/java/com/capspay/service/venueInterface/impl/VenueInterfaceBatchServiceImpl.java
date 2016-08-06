package com.capspay.service.venueInterface.impl;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.venueInterface.VenueInterfaceBatchDao;
import com.capspay.dto.venueInterface.VenueInterfaceBatchDto;
import com.capspay.model.VenueInterface.VenueInterfaceBatch;
import com.capspay.service.venueInterface.VenueInterfaceBatchService;


@Service(value = "VenueInterfaceBatchService")
@Transactional
public class VenueInterfaceBatchServiceImpl implements VenueInterfaceBatchService {
	

	@Autowired
	VenueInterfaceBatchDao venueInterfaceBatchDao;

	public VenueInterfaceBatchDto getVenueInterfaceBatch(Long interfaceBatchId) {
		return venueInterfaceBatchDao.getVenueInterfaceBatch(interfaceBatchId);
	}
	
	public void updateBatchStatus(VenueInterfaceBatchDto venueInterfaceBatchDto) {
		venueInterfaceBatchDao.updateBatchStatus(venueInterfaceBatchDto);
	}
	
	public VenueInterfaceBatchDto saveOrUpdateVenueInterfaceBatch(VenueInterfaceBatchDto venueInterfaceBatchDto) {
		VenueInterfaceBatch venueInterfaceBatch = new VenueInterfaceBatch();
		BeanUtils.copyProperties(venueInterfaceBatchDto, venueInterfaceBatch);
		
		venueInterfaceBatch.setBatchId(venueInterfaceBatch.getBatchId() == null || venueInterfaceBatch.getBatchId() == 0 ? null : venueInterfaceBatch.getBatchId());
		venueInterfaceBatch.setProjectId(venueInterfaceBatch.getProjectId() == null || venueInterfaceBatch.getProjectId() == 0 ? null : venueInterfaceBatch.getProjectId());
		venueInterfaceBatch.setClientId(venueInterfaceBatch.getClientId() == null || venueInterfaceBatch.getClientId() == 0 ? null : venueInterfaceBatch.getClientId());
		
		venueInterfaceBatch = venueInterfaceBatchDao.saveOrUpdateVenueInterfaceBatch(venueInterfaceBatch);
		BeanUtils.copyProperties(venueInterfaceBatch, venueInterfaceBatchDto);
		return venueInterfaceBatchDto;
	}
		
}
