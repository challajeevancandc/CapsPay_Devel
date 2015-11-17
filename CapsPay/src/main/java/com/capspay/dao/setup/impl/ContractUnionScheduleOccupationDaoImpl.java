package com.capspay.dao.setup.impl;

import java.util.ArrayList;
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

import com.capspay.dao.setup.ContractUnionScheduleOccupationDao;
import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;
import com.capspay.dto.setup.ContractUnionScheduleOccupationDto;
import com.capspay.model.setup.ContractUnionScheduleOccupation;

/**
 * @author svangara
 *
 */
@Repository
public class ContractUnionScheduleOccupationDaoImpl implements ContractUnionScheduleOccupationDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleOccupationDaoImpl.class);
	
	@PersistenceContext	
	EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * to get the all Contract Union Schedule Occupation combo list by contractUnionSceduleId
	 * 
	 * @author svangara
	 */

	@Override
	public List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(Long contractUnionScheduleId) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> getContractUnionScheduleOccupationComboListByScheduleId");
		List<ContractUnionScheduleOccupationComboDto> contractUnionScheduleOccupationComboList = new ArrayList<ContractUnionScheduleOccupationComboDto>();
		contractUnionScheduleOccupationComboList = sessionTemplate.selectList("contractUnionSheduleOccupationSqlMap.getContractUnionScheduleOccupationComboListByScheduleId", contractUnionScheduleId);
		return contractUnionScheduleOccupationComboList;
	}
	
	/**
	 * get contract union schedule occupation list
	 */
	
	@Override
	public List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationList(final Long contractUnionScheduleId, final int isActive) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> getContractUnionScheduleOccupationList");
		List<ContractUnionScheduleOccupationDto> contractUnionScheduleOccupationList = new ArrayList<ContractUnionScheduleOccupationDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractUnionScheduleId", contractUnionScheduleId);
		params.put("isActive", isActive);
		contractUnionScheduleOccupationList = sessionTemplate.selectList("contractUnionSheduleOccupationSqlMap.getContractUnionScheduleOccupationList", params);
		return contractUnionScheduleOccupationList;
	}
	
	/**
	 * adding /deleting/updating contarct union schedule occupation
	 */
	
	@Override
	public ContractUnionScheduleOccupation saveOrUpdateContractUnionScheduleOccupation(ContractUnionScheduleOccupation contractUnionScheduleOccupation) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> saveOrUpdateContractUnionScheduleOccupation");
		contractUnionScheduleOccupation = entityManager.merge(contractUnionScheduleOccupation);
		return contractUnionScheduleOccupation;
	}
	
	@Override
	public Long checkScheduleOccupationInUseInPayCard(final Long contractUnionScheduleOccupationId) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> checkScheduleOccupationInUseInPayCard");
		return sessionTemplate.selectOne("contractUnionSheduleOccupationSqlMap.checkScheduleOccupationInUseInPayCard", contractUnionScheduleOccupationId);
	}

	@Override
	public Long checkScheduleOccupationInUseOnDay(final Long contractUnionScheduleOccupationId) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> checkScheduleOccupationInUseOnDay");
		return sessionTemplate.selectOne("contractUnionSheduleOccupationSqlMap.checkScheduleOccupationInUseOnDay", contractUnionScheduleOccupationId);
	}

	@Override
	public List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationListByColumns(String occupationCode, String occupationType) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> getContractUnionScheduleOccupationListByColumns");
		List<ContractUnionScheduleOccupationDto> contractUnionScheduleOccupationListByColumns = new ArrayList<ContractUnionScheduleOccupationDto>();
		StringBuilder buf = new StringBuilder();
		buf.append(" AND t1.").append(occupationType).append(" LIKE '").append(occupationCode).append("%'");
		System.out.println(buf.toString());
		Map<String,String> params = new HashMap<String,String>();
		params.put("whereClause",buf.toString());
		contractUnionScheduleOccupationListByColumns = sessionTemplate.selectList("contractUnionSheduleOccupationSqlMap.getContractUnionScheduleOccupationListByColumns", params);
		return contractUnionScheduleOccupationListByColumns;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
