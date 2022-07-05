package com.capspay.dao.venueInterface.impl;

import java.util.HashMap;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.venueInterface.VenueInterfaceBatchDao;
import com.capspay.dto.venueInterface.VenueInterfaceBatchDto;
import com.capspay.model.VenueInterface.VenueInterfaceBatch;

@Repository
public class VenueInterfaceBatchDaoImpl implements VenueInterfaceBatchDao {

	private static final Logger logger = LoggerFactory.getLogger(VenueInterfaceBatchDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	public VenueInterfaceBatchDto getVenueInterfaceBatch(Long interfaceBatchId) {
		logger.info("VenueInterfaceBatchDaoImpl -- getVenueInterfaceBatch");
		VenueInterfaceBatchDto venueInterfaceBatchDto = new VenueInterfaceBatchDto();
		try{
			venueInterfaceBatchDto = sessionTemplate.selectOne("venueInterfaceBatchSqlMap.getVenueInterfaceBatchById", interfaceBatchId);
		}
		catch(Exception e){
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return venueInterfaceBatchDto;

	}
	
	public void updateBatchStatus(VenueInterfaceBatchDto venueInterfaceBatchDto) {
		String message = venueInterfaceBatchDto.getMessage();
		if (message != null && message.length() > 255) {
			message = message.substring(0, 255);
		}
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("status", venueInterfaceBatchDto.getStatus());
		params.put("message", message);
		params.put("batchId", venueInterfaceBatchDto.getBatchId());
		params.put("interfaceBatchId", venueInterfaceBatchDto.getInterfaceBatchId());
		sessionTemplate.update("venueInterfaceBatchSqlMap.updateVenueInterfaceBatchStatus", params);
	}
	
	@Override
	public VenueInterfaceBatch saveOrUpdateVenueInterfaceBatch(VenueInterfaceBatch venueInterfaceBatch) {
		venueInterfaceBatch = entityManager.merge(venueInterfaceBatch);
		return venueInterfaceBatch;
	}
}
