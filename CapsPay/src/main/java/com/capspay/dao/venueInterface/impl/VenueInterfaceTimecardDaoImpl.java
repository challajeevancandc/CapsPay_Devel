package com.capspay.dao.venueInterface.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.venueInterface.VenueInterfaceTimecardDao;
import com.capspay.dto.venueInterface.VenueInterfaceTimecardDto;

@Repository
public class VenueInterfaceTimecardDaoImpl implements VenueInterfaceTimecardDao {
	
	private static final Logger logger = LoggerFactory.getLogger(VenueInterfaceTimecardDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	public VenueInterfaceTimecardDto getVenueInterfaceTimecardListForBatch(Long interfaceBatchId) {
		VenueInterfaceTimecardDto venueInterfaceTimecardDto = new VenueInterfaceTimecardDto();
		venueInterfaceTimecardDto = sessionTemplate.selectOne("venueInterfaceTimecardSqlMap.getVenueInterfaceTimecardListForBatch", interfaceBatchId);
		return venueInterfaceTimecardDto;

	}
	
	public void updateTimecardStatus(List<Long> timecardIds, String status, String message, Integer updateUser) {
		if(message!=null && message.length()>255)
			message = message.substring(0,255);
		Map<String,Object> params = new HashMap<String,Object>();
		params.put("status",status);
		params.put("message",message);
		params.put("updateUser",updateUser);
		params.put("ids",timecardIds);
		sessionTemplate.update("VenueInterfaceStatusSqlMap.updateViInterfaceTimecardStatus", params);
	}
	
	public String getScheduleOccupationCodeForClient(Integer contractId) {
		String occupationCode = null;
		occupationCode = sessionTemplate.selectOne("venueInterfaceTimecardSqlMap.getScheduleOccupationCodeForClient", contractId);
		return occupationCode;
	}
	public String fnZiptoGeocode(String zipcode) {
		String geocode = null;
		geocode = sessionTemplate.selectOne("venueInterfaceTimecardSqlMap.getGeocode", zipcode);
		return geocode;
	}
	
	
	

}
