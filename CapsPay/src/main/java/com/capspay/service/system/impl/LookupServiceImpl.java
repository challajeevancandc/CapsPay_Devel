package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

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
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.LookupService;

/**
 * This service class performs CRUD operation for the SU_LOOKUP table
 * 
 * @author svangara
 * 
 */
@Service(value = "lookupService")
@Transactional
public class LookupServiceImpl extends ConcurrencyControllServiceUtility implements LookupService {
	
	private static final Logger logger = LoggerFactory.getLogger(LookupServiceImpl.class);

	@Autowired
	LookupDao lookupDao;

	@Override
	@Transactional(readOnly = true)
	public List<LookupDto> getAllLookupDetails() throws Exception {
		logger.info("LookupServiceImpl -> getAllLookupDetails");
		try {
			List<LookupDto> lookupList = lookupDao.getAllLookupDetails();
			return lookupList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public LookupDto addLookupForm(LookupDto lookupDto) throws Exception {
		logger.info("LookupServiceImpl -> saveOrUpdateLookupTable");
		try {
			Lookup lookup = new Lookup();
			/*if (lookupDto.getLookupId() != null && lookupDto.getLookupId() > 0) {
				lookup = getEntityById(Lookup.class, lookupDto.getLookupId());
				checkConcurrencyControl(lookup.getUpdateCount(), lookupDto.getUpdateCount());
			}*/
			BeanUtils.copyProperties(lookupDto, lookup);
			if (lookup.getLookupId() == null || lookup.getLookupId() <= 0) {
				lookup.setLookupId(null);
				lookup.setUpdateCount(0);
				lookup.setDeleted(0);
			} else {
				lookup.setUpdateCount(lookupDto.getUpdateCount() + 1);
			}
			lookup.setUpdateDatetime(new Date());
			
			if (lookup.getLookupName().equals("AM-DEPARTMENT")) {	//AM-DEPARTMENT
				AMDepartment amDepartment = new AMDepartment();
				BeanUtils.copyProperties(lookup, amDepartment);
				amDepartment = this.lookupDao.saveOrUpdateAMDepartment(amDepartment);
				BeanUtils.copyProperties(amDepartment, lookupDto);
			} else if (lookup.getLookupName().equals("BENEFIT_PROJ")) {		//BENEFIT_PROJ
				BenefitProject benefitProject = new BenefitProject();
				BeanUtils.copyProperties(lookup, benefitProject);
				benefitProject = this.lookupDao.saveOrUpdateBenefitProject(benefitProject);
				BeanUtils.copyProperties(benefitProject, lookupDto);
			} else if (lookup.getLookupName().equals("BENEFIT_SUB_PROJ")) {		//BENEFIT_SUB_PROJ
				BenefitSubProject benefitSubProject = new BenefitSubProject();
				BeanUtils.copyProperties(lookup, benefitSubProject);
				benefitSubProject = this.lookupDao.saveOrUpdateBenefitSubProject(benefitSubProject);
				BeanUtils.copyProperties(benefitSubProject, lookupDto);
			} else if (lookup.getLookupName().equals("BUDGET")) {		//BUDGET
				Budget budget = new Budget();
				BeanUtils.copyProperties(lookup, budget);
				budget = this.lookupDao.saveOrUpdateBudget(budget);
				BeanUtils.copyProperties(budget, lookupDto);
			} else if (lookup.getLookupName().equals("CLIENT-TYPE")) {		//CLIENT-TYPE
				ClientType clientType = new ClientType();
				BeanUtils.copyProperties(lookup, clientType);
				clientType = this.lookupDao.saveOrUpdateClientType(clientType);
				BeanUtils.copyProperties(clientType, lookupDto);
			} else if (lookup.getLookupName().equals("CONTRACT-TYPE")) {		//CONTRACT-TYPE
				ContractType contractType = new ContractType();
				BeanUtils.copyProperties(lookup, contractType);
				contractType = this.lookupDao.saveOrUpdateContractType(contractType);
				BeanUtils.copyProperties(contractType, lookupDto);
			} else if (lookup.getLookupName().equals("PROJECT-CATEGORY")) {		//PROJECT-CATEGORY
				ProjectCategory projectCategory = new ProjectCategory();
				BeanUtils.copyProperties(lookup, projectCategory);
				projectCategory = this.lookupDao.saveOrUpdateProjectCategory(projectCategory);
				BeanUtils.copyProperties(projectCategory, lookupDto);
			} else if (lookup.getLookupName().equals("PROJECT-SPECIAL-RULE")) {		//PROJECT-SPECIAL-RULE
				ProjectSpecialRule projectSpecialRule = new ProjectSpecialRule();
				BeanUtils.copyProperties(lookup, projectSpecialRule);
				projectSpecialRule = this.lookupDao.saveOrUpdateProjectSpecialRule(projectSpecialRule);
				BeanUtils.copyProperties(projectSpecialRule, lookupDto);
			} else {
				lookup = this.lookupDao.addLookupForm(lookup);
				BeanUtils.copyProperties(lookup, lookupDto);
			}
			
			return lookupDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(readOnly = true)
	public List<LookupComboDto> getLookupComboList(String lookupName) throws Exception {
		logger.info("LookupServiceImpl -> getLookupComboList");
		List<LookupComboDto> lookupComboList = new ArrayList<LookupComboDto>();
		try {
			lookupComboList = lookupDao.getLookupComboList(lookupName);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;

		}
		return lookupComboList;
	}

	public void setLookupDao(LookupDao lookupDao) {
		this.lookupDao = lookupDao;
	}

	@Override
	public List<LookupComboDto> getLookUpTableForProject(Integer clientId,Integer eorId,Integer contractTypeId) {
		logger.info("LookupServiceImpl -> getLookUpTableForProject");
		List<LookupComboDto> lookupComboList = new ArrayList<LookupComboDto>();
		lookupComboList = lookupDao.getLookUpTableListForProject(clientId, eorId, contractTypeId);
		return lookupComboList;
	}

	@Override
	public List<LookupComboDto> getProjectSpecialRuleList(Integer clientId,Integer projectId) throws Exception{
		logger.info("LookupServiceImpl -> getProjectSpecialRuleList");
		List<LookupComboDto> lookupComboList = new ArrayList<LookupComboDto>();
		try {
			lookupComboList = lookupDao.getProjectSpecialRuleList(clientId, projectId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return lookupComboList;
	}
}
