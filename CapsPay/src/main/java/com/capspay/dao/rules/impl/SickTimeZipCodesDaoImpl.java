package com.capspay.dao.rules.impl;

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

import com.capspay.dao.rules.SickTimeZipCodesDao;
import com.capspay.dto.rules.SickTimeZipCodesDto;
import com.capspay.model.rules.SickTimeAccrualRules;
import com.capspay.model.rules.SickTimeZipCodes;

/**
 * DB layer for sick_time_zip_codes(SickTimeZipCodes) table
 * 
 * 
 */
@Repository
public class SickTimeZipCodesDaoImpl implements SickTimeZipCodesDao {
	private static final Logger logger = LoggerFactory.getLogger(SickTimeZipCodesDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	@Override
	public List<SickTimeZipCodesDto> getSickTimeZipCodesList(Integer sickRuleId) throws Exception {
		try {
			Map<String, Object> parameterMap = new HashMap<String, Object>();
			parameterMap.put("sickTimeAccrualRuleId", sickRuleId);
			return sessionTemplate.selectList("sickTimeZipCodeSqlMap.getZipCodesList", parameterMap);
		} catch (Exception e) {
			throw e;
		}
	}
	
	
	@Override
	public List<SickTimeZipCodesDto> getZipCodesListByRule(Integer sickRuleId) throws Exception {
		try {
			Map<String, Object> parameterMap = new HashMap<String, Object>();
			parameterMap.put("sickTimeAccrualRuleId", sickRuleId);
			return sessionTemplate.selectList("sickTimeZipCodeSqlMap.getZipCodesListByRule", parameterMap);
		} catch (Exception e) {
			throw e;
		}
	}

	@Override
	public SickTimeZipCodes saveOrUpdateSickTimeZipCodes(SickTimeZipCodes sickTimeZipCodes) throws Exception {
		try {
			SickTimeAccrualRules sickTimeAccrualRules = entityManager.find(SickTimeAccrualRules.class, sickTimeZipCodes.getSickTimeAccrualRuleId());
			sickTimeZipCodes.setCity(sickTimeAccrualRules.getCity());
			sickTimeZipCodes.setState(sickTimeAccrualRules.getState());
			sickTimeZipCodes.setEffectiveDate(sickTimeAccrualRules.getEffectiveDate());
			sickTimeZipCodes = entityManager.merge(sickTimeZipCodes);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return sickTimeZipCodes;
	}

	@Override
	public List<String> validateSickTimeZipCodeFromTo(SickTimeZipCodesDto sickTimeZipCodesDto)	throws Exception {
		logger.info("Entry into validateSickTimeZipCodeFromTo method");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("zipCodeFrom", sickTimeZipCodesDto.getZipCodeFrom());
		parameterMap.put("zipCodeTo", sickTimeZipCodesDto.getZipCodeTo());
		return sessionTemplate.selectList("sickTimeZipCodeSqlMap.getZipCodesListByFromTo", parameterMap);
	}
	
	@Override
	public List<String> validateSickTimeZipCodeFromToWithId(SickTimeZipCodesDto sickTimeZipCodesDto)	throws Exception {
		logger.info("Entry into validateSickTimeZipCodeFromToWithId method");
		System.out.println("Entry into validateSickTimeZipCodeFromToWithId method");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("Sick_Time_City_Zip_Code_Mapping_Id", sickTimeZipCodesDto.getSickTimeZipCodeId());
		parameterMap.put("zipCodeFrom", sickTimeZipCodesDto.getZipCodeFrom());
		parameterMap.put("zipCodeTo", sickTimeZipCodesDto.getZipCodeTo());
		return sessionTemplate.selectList("sickTimeZipCodeSqlMap.getZipCodesListByFromToWithId", parameterMap);
	}
	
	@Override
	public Integer validateZipCodeUsingOrNot(SickTimeZipCodesDto sickTimeZipCodesDto)	throws Exception {
		logger.info("Entry into validateZipCodeUsingOrNot method");
		System.out.println("Entry into validateSickTimeZipCodeFromToWithId method");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("Sick_Time_City_Zip_Code_Mapping_Id", sickTimeZipCodesDto.getSickTimeZipCodeId());
		return sessionTemplate.selectOne("sickTimeZipCodeSqlMap.getZipCodeUsageStatus", parameterMap);
	}
	
	
}
