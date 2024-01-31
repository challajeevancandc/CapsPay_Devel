package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import com.capspay.model.rules.NightPremiumDetail;
import com.capspay.model.system.NonSymmetryTaxCitizenStatus;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.NonSymmetryTaxDao;
import com.capspay.dto.combo.HeadTaxComboDto;
import com.capspay.dto.system.NonSymmetryTaxClientDto;
import com.capspay.dto.system.NonSymmetryTaxDto;
import com.capspay.model.system.NonSymmetryTax;
import com.capspay.model.system.NonSymmetryTaxClient;
import com.capspay.model.system.NonSymmetryTaxEmployeeType;

/**
 * @author apuppala
 * 
 */
@Repository
public class NonSymmetryTaxDaoImpl implements NonSymmetryTaxDao {

	private static final Logger logger = LoggerFactory.getLogger(NonSymmetryTaxDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<NonSymmetryTaxDto> getNonSymmetryTaxList() {
		logger.info("NonSymmetryTaxDaoImpl -> getNonSymmetryTaxList");
		return sessionTemplate.selectList("nonSymmetryTaxSqlMap.getNonSymmetryTaxList");
	}

	@Override
	public List<NonSymmetryTaxClientDto> getNonSymmetryTaxClientListForTax(Integer nonSymmetryTaxId) {
		logger.info("NonSymmetryTaxDaoImpl -> getNonSymmetryTaxClientListForTax");
		List<NonSymmetryTaxClientDto> nonSymmetryTaxClientDtoList = new ArrayList<NonSymmetryTaxClientDto>();
		nonSymmetryTaxClientDtoList = sessionTemplate.selectList("nonSymmetryTaxSqlMap.getNonSymmetryTaxClientListForTax",nonSymmetryTaxId);
		return nonSymmetryTaxClientDtoList;
	}

	@Override
	public NonSymmetryTax saveOrUpdateNonSymmetryTax(NonSymmetryTax nonSymmetryTax) {
		logger.info("NonSymmetryTaxDaoImpl -> saveOrUpdateNonSymmetryTax");
		nonSymmetryTax = entityManager.merge(nonSymmetryTax);
		return nonSymmetryTax;
	}

	@Override
	public void deleteNonSymmetryTaxEmployeeTypeListForTax(final Integer nonSymmetryTaxId, Integer updateUser) {
		logger.info("NonSymmetryTaxDaoImpl -> deleteNonSymmetryTaxEmployeeTypeListForTax");
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("nonSymmetryTaxId", nonSymmetryTaxId);
		param.put("updateUser", updateUser);
		sessionTemplate.update("nonSymmetryTaxSqlMap.deleteNonSymmetryTaxEmployeeTypeListForTax",param);
	}
	
	@Override
	public void deleteNonSymmetryTaxClientListForTax(final Integer nonSymmetryTaxId, Integer updateUser) {
		logger.info("NonSymmetryTaxDaoImpl -> deleteNonSymmetryTaxClientListForTax");
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("nonSymmetryTaxId", nonSymmetryTaxId);
		param.put("updateUser", updateUser);
		sessionTemplate.update("nonSymmetryTaxSqlMap.deleteNonSymmetryTaxClientListForTax",param);
	}

	@Override
	public NonSymmetryTaxClient saveNonSymmetryTaxClient(NonSymmetryTaxClient nonSymmetryTaxClient) {
		logger.info("NonSymmetryTaxDaoImpl -> saveNonSymmetryTaxClient");
		nonSymmetryTaxClient = entityManager.merge(nonSymmetryTaxClient);
		return nonSymmetryTaxClient;
	}
	
	@Override
	public NonSymmetryTaxEmployeeType saveNonSymmetryTaxEmployeeType(NonSymmetryTaxEmployeeType nonSymmetryTaxEmployeeType) {
		logger.info("NonSymmetryTaxDaoImpl -> saveNonSymmetryTaxEmployeeType");
		nonSymmetryTaxEmployeeType = entityManager.merge(nonSymmetryTaxEmployeeType);
		return nonSymmetryTaxEmployeeType;
	}

	@Override
    public List<HeadTaxComboDto> getHeadTaxComboList() {
		logger.info("NonSymmetryTaxDaoImpl -> getHeadTaxComboList");
		return sessionTemplate.selectList("nonSymmetryTaxSqlMap.getHeadTaxComboList");
    }

	@Override
	public NonSymmetryTaxCitizenStatus saveNonSymmetryTaxCitizenStatus(NonSymmetryTaxCitizenStatus nonSymmetryTaxCitizenStatus) {
		logger.info("NonSymmetryTaxDaoImpl -> saveNonSymmetryTaxCitizenStatus");
		nonSymmetryTaxCitizenStatus = entityManager.merge(nonSymmetryTaxCitizenStatus);
		return nonSymmetryTaxCitizenStatus;
	}

	@Override
	@SuppressWarnings("unchecked")
	public List<NonSymmetryTaxCitizenStatus> getNonSymmCitizenList(Integer nonSymmetryTaxId) {
		logger.info("NonSymmetryTaxDaoImpl -> getNonSymmCitizenList");
		List<NonSymmetryTaxCitizenStatus> nonSymmetryTaxCitizenStatusList = new ArrayList<NonSymmetryTaxCitizenStatus>();
		try {
			Query resultQuery = entityManager.createNamedQuery(NonSymmetryTaxCitizenStatus.GET_NON_SYMM_CITIZEN_STATUS_BY_TAX_NON_SYMM_ID);
			resultQuery.setParameter("nonSymmetryTaxId", nonSymmetryTaxId);
			nonSymmetryTaxCitizenStatusList =  resultQuery.getResultList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return nonSymmetryTaxCitizenStatusList;
	}
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
