package com.capspay.dao.client.impl;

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

import com.capspay.dao.client.AccruedFringeDao;
import com.capspay.dto.client.AccruedFringeDto;

@Repository
public class AccruedFringeDaoImpl implements AccruedFringeDao {

	private static final Logger logger = LoggerFactory.getLogger(AccruedFringeDaoImpl.class);

	@PersistenceContext
	EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<AccruedFringeDto> getAccruedFringeList(Integer eorId, Integer clientId,  Integer showAllClients,  Integer fringeTypeId,  Integer showPendingBatches, String filter, String sortColumn, String sortDirection, Integer pageOffset, Integer pageLimit) {
		logger.info("AccruedFringeDaoImpl -> getAccruedFringeList");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("eorId", eorId);
		parameterMap.put("clientId", clientId);
		parameterMap.put("showAllClients", showAllClients);
		parameterMap.put("fringeTypeId", fringeTypeId);
		parameterMap.put("showPendingBatches", showPendingBatches);
		parameterMap.put("filter", filter);
		parameterMap.put("orderBy", sortColumn +" "+ sortDirection);
		parameterMap.put("pageOffset", pageOffset);
		parameterMap.put("pageLimit", pageLimit);
		return sessionTemplate.selectList("accruedFringeSqlMap.getAccruedFringeList", parameterMap);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
