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
			sickTimeZipCodes = entityManager.merge(sickTimeZipCodes);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
		return sickTimeZipCodes;
	}

	@Override
	public List<SickTimeZipCodesDto> validateSickTimeZipCodeFromTo(SickTimeZipCodesDto sickTimeZipCodesDto)	throws Exception {
		logger.info("Entry into validateSickTimeZipCodeFromTo method");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("sickTimeAccrualRuleId", sickTimeZipCodesDto.getSickTimeAccrualRuleId());
		parameterMap.put("zipCodeFrom", sickTimeZipCodesDto.getZipCodeFrom());
		parameterMap.put("zipCodeTo", sickTimeZipCodesDto.getZipCodeTo());
		return sessionTemplate.selectList("sickTimeZipCodeSqlMap.getZipCodesListByFromTo", parameterMap);
	}
}
