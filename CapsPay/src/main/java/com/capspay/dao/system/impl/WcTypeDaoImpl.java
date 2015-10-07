package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.WcTypeDao;
import com.capspay.dto.combo.WcTypeComboDto;
import com.capspay.model.system.WcType;

/**
 * DB layer for the ax_work_comp_def table
 * 
 * @author svangara
 * 
 */

@Repository
public class WcTypeDaoImpl implements WcTypeDao {

	private static final Logger logger = LoggerFactory.getLogger(WcTypeDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	@SuppressWarnings("unchecked")
	public List<WcType> getAllWcTypeList(String contractType) {

		logger.info("WcTypeDaoImpl -> getAllWcTypeList");
		List<WcType> wcTypeList = new ArrayList<WcType>();
		try {
			Query resultQuery = entityManager.createNamedQuery(WcType.GET_WC_TYPE_LIST_BY_CONTRACT_TYPE);
			resultQuery.setParameter("contractType", contractType);
			wcTypeList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return wcTypeList;
	}

	/**
	 * saving or update Wc Type data to database .
	 */
	@Override
	public WcType saveOrUpdateWcType(WcType wcType) {
		wcType = entityManager.merge(wcType);
		return wcType;
	}

	/**
	 * to get the all Wc Type combo list by contract Type
	 * 
	 * @author svangara
	 */

	@Override
	public List<WcTypeComboDto> getWcTypeComboListByContractType(String contractType) {
		
		List<WcTypeComboDto> wcTypeComboDtoList = new ArrayList<WcTypeComboDto>();
		try {
			if (contractType == null) {
				logger.info("WcTypeDaoImpl -> getWcTypeComboList");
				wcTypeComboDtoList = sessionTemplate.selectList("wcTypeComboSqlMap.getWcTypeComboList");
			} else {
				logger.info("WcTypeDaoImpl -> getWcTypeComboListByContractType");
				wcTypeComboDtoList = sessionTemplate.selectList("wcTypeComboSqlMap.getWcTypeComboListByContractType", contractType);
			}
			
		} catch (Exception e) {
			e.printStackTrace();
		}
		return wcTypeComboDtoList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}