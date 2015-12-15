package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.WcMappingDao;
import com.capspay.dto.system.WcMappingDto;
import com.capspay.model.system.WcMapping;

/**
 * DB layer for the ax_work_comp_mapping table
 * 
 * @author svangara
 * 
 */
@Repository
public class WcMappingDaoImpl implements WcMappingDao {
	private static final Logger logger = LoggerFactory.getLogger(WcMappingDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<WcMappingDto> getAllWcMappingList(Integer workersCompensationId) {
		logger.info("WcMappingDaoImpl -> getAllWcMappingList");
		List<WcMappingDto> wcMappingList = new ArrayList<WcMappingDto>();
		wcMappingList = sessionTemplate.selectList("wcMappingSqlMap.getWcMappingList", workersCompensationId);
		return wcMappingList;
	}

	@Override
	public WcMapping saveOrUpdateWcMapping(WcMapping wcMapping) {
		logger.info("WcMappingDaoImpl -> saveOrUpdateWcMapping");
		wcMapping = entityManager.merge(wcMapping);
		return wcMapping;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
}
