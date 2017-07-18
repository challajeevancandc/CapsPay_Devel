package com.capspayintegration.dao;

import java.util.List;

import com.capspayintegration.dto.PSDCodeDto;

public interface UpdatePSDCodesDao {
	
	List<PSDCodeDto> getPennsylvaniaLocations();
	
	List<PSDCodeDto> getEorAddresses();
	
	int updateProjectLocationPSDCodes(List<PSDCodeDto> locationList);
	
	int updateEorEmployeePSDCodes(List<PSDCodeDto> eorAddressList);

}
