package com.capspayintegration.dao.impl;

import java.util.ArrayList;
import java.util.List;

import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspayintegration.dao.UpdatePSDCodesDao;
import com.capspayintegration.dto.PSDCodeDto;

@Repository
public class UpdatePSDCodesDaoImpl implements UpdatePSDCodesDao {

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<PSDCodeDto> getPennsylvaniaLocations() {
		List<PSDCodeDto> locationList = new ArrayList<PSDCodeDto>();
		locationList = sessionTemplate.selectList("pennsylvaniaDataSqlMap.getPennsylvaniaLocations");
		return locationList;
	}
	
	@Override
	public List<PSDCodeDto> getEorAddresses() {
		List<PSDCodeDto> eorAddressList = new ArrayList<PSDCodeDto>();
		eorAddressList = sessionTemplate.selectList("pennsylvaniaDataSqlMap.getEorAddresses");
		return eorAddressList;
	}

	@Override
	public int updateProjectLocationPSDCodes(List<PSDCodeDto> locationList) {
		return sessionTemplate.update("pennsylvaniaDataSqlMap.updateProjectLocationPSDCodes", locationList);
	}

	@Override
	public int updateEorEmployeePSDCodes(List<PSDCodeDto> eorAddressList) {
		return sessionTemplate.update("pennsylvaniaDataSqlMap.updateEorEmployeePSDCodes", eorAddressList);
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
}
