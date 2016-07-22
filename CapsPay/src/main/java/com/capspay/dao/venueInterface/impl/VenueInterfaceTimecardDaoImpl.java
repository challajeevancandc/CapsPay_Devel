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
import com.capspay.dto.setup.OfficeDto;
import com.capspay.dto.system.LocationDto;
import com.capspay.dto.timecard.PayTypeDto;
import com.capspay.dto.venueInterface.VenueInterfaceTimecardDto;
import com.capspay.utils.VenueInterfaceStatusEnum;

@Repository
public class VenueInterfaceTimecardDaoImpl implements VenueInterfaceTimecardDao {
	
	private static final Logger logger = LoggerFactory.getLogger(VenueInterfaceTimecardDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	public List<VenueInterfaceTimecardDto> getVenueInterfaceTimecardListForBatch(Long interfaceBatchId) {
		List<VenueInterfaceTimecardDto> venueInterfaceTimecardDto = null;
		venueInterfaceTimecardDto = sessionTemplate.selectList("venueInterfaceTimecardSqlMap.getVenueInterfaceTimecardListForBatch", interfaceBatchId);
		return venueInterfaceTimecardDto;

	}
	
	public void updateTimecardStatus(List<Long> timecardIds, VenueInterfaceStatusEnum status, String message, Integer updateUser) {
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
	
	@Override
	public Integer deleteTimecards(Integer updateUser, Long batchId) {
		logger.info("TimecardDaoImpl -> deleteTimecards");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		params.put("return", 0);
		return sessionTemplate.update("timecardSqlMap.deleteTimecards", params);
	}
	
	public List<PayTypeDto> getPayTypeListForPayTypes(List<String> payTypes) {
		return sessionTemplate.selectList("venueInterfaceTimecardSqlMap.getPayTypeListForPayTypes", payTypes);
	}

	@Override
	public LocationDto getLocationByState(String state) {
		return sessionTemplate.selectOne("locationSqlMap.getLocationByState", state);
	}
	
	@Override
	public  OfficeDto getOffceByAbrev(String abrev) {
		return sessionTemplate.selectOne("venueInterfaceTimecardSqlMap.getOfficeByAbrev", abrev);
	}
}
