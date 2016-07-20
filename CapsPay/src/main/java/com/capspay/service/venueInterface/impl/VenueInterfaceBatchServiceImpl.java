package com.capspay.service.venueInterface.impl;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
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
	
	private static final Logger logger = LoggerFactory.getLogger(VenueInterfaceBatchServiceImpl.class);

	@Autowired
	VenueInterfaceBatchDao venueInterfaceBatchDao;

	public VenueInterfaceBatchDto getVenueInterfaceBatch(Long interfaceBatchId) {
		VenueInterfaceBatchDto venueInterfaceBatchDto = venueInterfaceBatchDao.getVenueInterfaceBatch(interfaceBatchId);
		return venueInterfaceBatchDto;
	}
	
	public void updateBatchStatus(VenueInterfaceBatchDto venueInterfaceBatchDto) {
		venueInterfaceBatchDao.updateBatchStatus(venueInterfaceBatchDto);
	}
	
	public VenueInterfaceBatchDto saveOrUpdateVenueInterfaceBatch(VenueInterfaceBatchDto venueInterfaceBatchDto) {
		VenueInterfaceBatch venueInterfaceBatch = new VenueInterfaceBatch();
		BeanUtils.copyProperties(venueInterfaceBatchDto, venueInterfaceBatch);
		venueInterfaceBatch = venueInterfaceBatchDao.saveOrUpdateVenueInterfaceBatch(venueInterfaceBatch);
		BeanUtils.copyProperties(venueInterfaceBatch, venueInterfaceBatchDto);
		return venueInterfaceBatchDto;
	}
		
}
