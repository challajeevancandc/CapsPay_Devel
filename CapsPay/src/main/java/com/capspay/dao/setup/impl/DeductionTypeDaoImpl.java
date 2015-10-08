package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.DeductionTypeDao;
import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.setup.DeductionTypeDto;
import com.capspay.model.common.DeductionClass;
import com.capspay.model.setup.DeductionType;

@Repository
public class DeductionTypeDaoImpl implements DeductionTypeDao {
	
	private static final Logger logger = LoggerFactory.getLogger(DeductionTypeDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * get all DeductionType values from database and assign it to list of
	 * DeductionType dtos.
	 */

	@Override
	public List<DeductionTypeDto> getDeductionTypeList(Long deductionClassId) {
		logger.info("DeductionTypeDaoImpl -> getDeductionTypeList");
		List<DeductionTypeDto> deductionTypeList = new ArrayList<DeductionTypeDto>();
		try {
			deductionTypeList = sessionTemplate.selectList("deductionTypeSqlMap.getDeductionTypeList", deductionClassId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return deductionTypeList;
	}
	
	/**
	 * adding/updating/deleting  DeductionType values to database.
	 */

	@Override
	public DeductionType saveOrUpateDeductionType(DeductionType deductionType) {
		logger.info("DeductionTypeDaoImpl -> saveOrUpateDeductionType");
		try {
			deductionType = entityManager.merge(deductionType);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return deductionType;
	}

	/**
	 * Get DeductionClass information based upon symmetryTaxId
	 */
	
	@Override
	public DeductionClass getDeductionClassById(final Long deductionClassId){
		logger.info("DeductionTypeDaoImpl -> getDeductionClassById");
		DeductionClass deductionClass = new DeductionClass();
		try {
			deductionClass = (DeductionClass)entityManager.find(DeductionClass.class, deductionClassId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return deductionClass;
	}
	
	/**
	 * Get DeductionType combo
	 */
	@Override
	public List<DeductionTypeComboDto> getDeductionTypeComboList() {
		logger.info("DeductionTypeDaoImpl -> getDeductionTypeComboList");
		List<DeductionTypeComboDto> deductionTypeComboList = new ArrayList<DeductionTypeComboDto>();
		try {
			deductionTypeComboList = sessionTemplate.selectList("deductionTypeSqlMap.getDeductionTypeComboList");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return deductionTypeComboList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
}
