package com.capspayintegration.service.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspayintegration.dao.UpdatePSDCodesDao;
import com.capspayintegration.dto.PSDCodeDto;
import com.capspayintegration.service.UpdatePSDCodesService;

@Service(value = "projectLocationService1")
@Transactional
public class UpdatePSDCodesServiceImpl implements UpdatePSDCodesService {
	
	@Autowired
	UpdatePSDCodesDao updatePSDCodesDao;

	@Override
	public String updatePSDCodesAndRates() throws Exception {
		
		List<PSDCodeDto> locationList = new ArrayList<PSDCodeDto>(); 
		List<PSDCodeDto> newLocationList = new ArrayList<PSDCodeDto>();
		
		List<PSDCodeDto> eorAddressList = new ArrayList<PSDCodeDto>(); 
		List<PSDCodeDto> newEorAddressList = new ArrayList<PSDCodeDto>();
		
		locationList = getPennsylvaniaLocations();
		if (!locationList.isEmpty()) {
			for (PSDCodeDto psdCodeDto : locationList) {
				psdCodeDto.setPsdCode("123465");
				psdCodeDto.setPsdRate(BigDecimal.ZERO);
				newLocationList.add(psdCodeDto);
			}
			updatePSDCodes(newLocationList);
		}
		
		eorAddressList = getEorAddresses();
		if (!eorAddressList.isEmpty()) {
			for (PSDCodeDto psdCodeDto : eorAddressList) {
				psdCodeDto.setPsdCode("123465");
				psdCodeDto.setPsdRate(BigDecimal.ZERO);
				newEorAddressList.add(psdCodeDto);
			}
			updateEorEmployeePSDCodes(newEorAddressList);
		}
		
		return "Success";
	}
	
	private int updateEorEmployeePSDCodes(List<PSDCodeDto> eorAddressList) {
		return updatePSDCodesDao.updateEorEmployeePSDCodes(eorAddressList);
	}

	private List<PSDCodeDto> getEorAddresses() {
		return updatePSDCodesDao.getEorAddresses();
	}

	public List<PSDCodeDto> getPennsylvaniaLocations() throws Exception {
		return updatePSDCodesDao.getPennsylvaniaLocations();
	}
	
	public int updatePSDCodes(List<PSDCodeDto> projectLocationList) {
		return updatePSDCodesDao.updateProjectLocationPSDCodes(projectLocationList);
	}

	public void setUpdatePSDCodesDao(UpdatePSDCodesDao updatePSDCodesDao) {
		this.updatePSDCodesDao = updatePSDCodesDao;
	}

}
