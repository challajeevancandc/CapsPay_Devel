package com.capspay.dao.system.impl;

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

import com.capspay.dao.system.LookupDao;
import com.capspay.dto.combo.LookupComboDto;
import com.capspay.dto.system.LookupDto;
import com.capspay.model.system.AMDepartment;
import com.capspay.model.system.BenefitProject;
import com.capspay.model.system.BenefitSubProject;
import com.capspay.model.system.Budget;
import com.capspay.model.system.ClientType;
import com.capspay.model.system.ContractType;
import com.capspay.model.system.Lookup;
import com.capspay.model.system.ProjectCategory;
import com.capspay.model.system.ProjectSpecialRule;

/**
 * DB layer for the su_lookup table
 * 
 * @author svangara
 * 
 */
@Repository
public class LookupDaoImpl implements LookupDao {
	private static final Logger logger = LoggerFactory.getLogger(LookupDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<LookupDto> getAllLookupDetails() {
		logger.info("LookupDaoImpl -> getAllLookupDetails");
		List<LookupDto> lookupList = new ArrayList<LookupDto>();
		lookupList = sessionTemplate.selectList("lookupSqlMap.getLookupList");
		return lookupList;
	}

	@Override
	public Lookup addLookupForm(Lookup lookup) {
		logger.info("LookupDaoImpl -> addLookupForm");
		lookup = entityManager.merge(lookup);
		return lookup;
	}
	
	@Override
	public AMDepartment saveOrUpdateAMDepartment(AMDepartment amDepartment) {
		logger.info("LookupDaoImpl -> saveOrUpdateAMDepartment");
		amDepartment = entityManager.merge(amDepartment);
		return amDepartment;
	}

	@Override
	public BenefitProject saveOrUpdateBenefitProject(BenefitProject benefitProject) {
		logger.info("LookupDaoImpl -> saveOrUpdateBenefitProject");
		benefitProject = entityManager.merge(benefitProject);
		return benefitProject;
	}
	
	@Override
	public BenefitSubProject saveOrUpdateBenefitSubProject(BenefitSubProject benefitSubProject) {
		logger.info("LookupDaoImpl -> saveOrUpdateBenefitSubProject");
		benefitSubProject = entityManager.merge(benefitSubProject);
		return benefitSubProject;
	}
	
	@Override
	public Budget saveOrUpdateBudget(Budget budget) {
		logger.info("LookupDaoImpl -> saveOrUpdateBudget");
		budget = entityManager.merge(budget);
		return budget;
	}
	
	@Override
	public ClientType saveOrUpdateClientType(ClientType clientType) {
		logger.info("LookupDaoImpl -> saveOrUpdateClientType");
		clientType = entityManager.merge(clientType);
		return clientType;
	}
	
	@Override
	public ContractType saveOrUpdateContractType(ContractType contractType) {
		logger.info("LookupDaoImpl -> saveOrUpdateContractType");
		contractType = entityManager.merge(contractType);
		return contractType;
	}
	
	@Override
	public ProjectCategory saveOrUpdateProjectCategory(ProjectCategory projectCategory) {
		logger.info("LookupDaoImpl -> saveOrUpdateProjectCategory");
		projectCategory = entityManager.merge(projectCategory);
		return projectCategory;
	}
	
	@Override
	public ProjectSpecialRule saveOrUpdateProjectSpecialRule(ProjectSpecialRule projectSpecialRule) {
		logger.info("LookupDaoImpl -> saveOrUpdateProjectSpecialRule");
		projectSpecialRule = entityManager.merge(projectSpecialRule);
		return projectSpecialRule;
	}
	
	@Override
	public List<LookupComboDto> getLookupComboList(String lookupName) {
		logger.info("LookupDaoImpl -> getLookupComboList");
		List<LookupComboDto> lookupComboList = new ArrayList<LookupComboDto>();
		lookupComboList = sessionTemplate.selectList("lookUpTableComboSqlMap.getLookUpTableComboList",lookupName);
		return lookupComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public List<LookupComboDto> getLookUpTableListForProject(Integer clientId,Integer eorId,Integer contractTypeId) {
		logger.info("LookupDaoImpl -> getLookUpTableListForProject");
		List<LookupComboDto> lookupComboList = new ArrayList<LookupComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractTypeId", contractTypeId);
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		lookupComboList = sessionTemplate.selectList("lookUpTableComboSqlMap.getLookUpTableListForProject",params);
		return lookupComboList;
	}

	@Override
	public List<LookupComboDto> getProjectSpecialRuleList(Integer clientId,Integer projectId) throws Exception {
		List<LookupComboDto> lookupComboList = new ArrayList<LookupComboDto>();
		logger.info("LookupDaoImpl -> getProjectSpecialRuleList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		lookupComboList = sessionTemplate.selectList("lookUpTableComboSqlMap.getProjectSpecialRuleList", params);
		return lookupComboList;

	}

}
