package com.capspay.service.venueInterface.impl;


import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.venueInterface.VenueInterfaceTimecardDao;
import com.capspay.dto.venueInterface.VenueInterfaceTimecardDto;
import com.capspay.service.venueInterface.VenueInterfaceTimecardService;
import com.capspay.utils.VenueInterfaceStatusEnum;


@Service(value = "VenueInterfaceTimecardService")
@Transactional
public class VenueInterfaceTimecardServiceImpl implements VenueInterfaceTimecardService {
	
	private static final Logger logger = LoggerFactory.getLogger(VenueInterfaceTimecardServiceImpl.class);

	@Autowired
	VenueInterfaceTimecardDao venueInterfaceTimecardDao;
	
	
	public List<VenueInterfaceTimecardDto> getVenueInterfaceTimecardListForBatch(Long interfaceBatchId) {
		List<VenueInterfaceTimecardDto> venueInterfaceTimecardDto = venueInterfaceTimecardDao.getVenueInterfaceTimecardListForBatch(interfaceBatchId);
		return venueInterfaceTimecardDto;
	}
	
	public void updateTimecardStatus(List<Long> timecardIds, VenueInterfaceStatusEnum status, String message, Integer updateUser) {
		venueInterfaceTimecardDao.updateTimecardStatus(timecardIds, status, message, updateUser);
		
	}
	
	public String getScheduleOccupationCodeForClient(Integer contractId) {
		return venueInterfaceTimecardDao.getScheduleOccupationCodeForClient(contractId);
	}
	
	public String fnZiptoGeocode(String zipcode) {
		//Sanity check
		String geocode = null;
		geocode = venueInterfaceTimecardDao.fnZiptoGeocode(zipcode);
		return geocode;
	}
	
	public Integer deleteTimecards(Integer updateUser, Long batchId) {
		return  venueInterfaceTimecardDao.deleteTimecards(updateUser, batchId);

	}
	
	
}
