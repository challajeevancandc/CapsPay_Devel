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

import com.capspay.dao.timecard.impl.CrewTimecardDaoImpl;
import com.capspay.dao.venueInterface.VenueInterfaceAuditDao;
import com.capspay.dto.venueInterface.VenueInterfaceAuditDto;
import com.capspay.model.VenueInterface.VenueInterfaceAudit;

@Repository
public class VenueInterfaceAuditDaoImpl implements VenueInterfaceAuditDao {
private static final Logger logger = LoggerFactory.getLogger(CrewTimecardDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public VenueInterfaceAudit saveOrUpdateVenueInterfaceAudit(VenueInterfaceAudit venueInterfaceAudit) {
		venueInterfaceAudit = entityManager.merge(venueInterfaceAudit);
		return venueInterfaceAudit;
	}
	
	public void updateBatchStatus(VenueInterfaceAuditDto venueInterfaceAuditDto) {

		Map<String, Object> params = new HashMap<String, Object>();
		params.put("status", venueInterfaceAuditDto.getStatus());
		params.put("message", venueInterfaceAuditDto.getMessage());
		params.put("interfaceBatchId", venueInterfaceAuditDto.getInterfaceBatchId());
		sessionTemplate.update("venueInterfaceAuditSqlMap.updateVenueInterfaceBatchStatus", params);
	}

}
