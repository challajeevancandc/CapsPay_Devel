package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.Date;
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

import com.capspay.dao.rules.ConsecDayPayBandDao;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ConsecDayPayBandDetailDto;
import com.capspay.dto.rules.ConsecDayPayBandDto;
import com.capspay.model.rules.ConsecDayPayBand;
import com.capspay.model.rules.ConsecDayPayBandDetail;

/**
 * DB layer for hg_consec_day_pay_band(ConsecDayPayBand) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ConsecDayPayBandDaoImpl implements ConsecDayPayBandDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ConsecDayPayBandDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * Get Consec Day Pay Band list for combo
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<ConsecDayPayBand> getConsecDayPayBandComboList() {
		logger.info("ConsecDayPayBandDaoImpl -> getConsecDayPayBandComboList");
		List<ConsecDayPayBand> consecDayPayBandComboList = new ArrayList<ConsecDayPayBand>();
		try {
			consecDayPayBandComboList = (List<ConsecDayPayBand>) entityManager.createNamedQuery(ConsecDayPayBand.GET_CONSEC_DAY_PAY_BAND_COMBO_LIST_BY_RULES).getResultList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return consecDayPayBandComboList;
	}

	@Override
	public List<ConsecDayPayBandDto> getConsecDayPayBandList() {
		logger.info("ConsecDayPayBandDaoImpl -> getConsecDayPayBandList");
		return sessionTemplate.selectList("consecDayPayBandSqlMap.getConsecDayPayBandList");
	}

	@Override
	public ConsecDayPayBand saveOrUpdateConsecDayPayBand(ConsecDayPayBand consecDayPayBand) {
		logger.info("ConsecDayPayBandDaoImpl -> saveOrUpdateConsecDayPayBand");
		consecDayPayBand = entityManager.merge(consecDayPayBand);
		return consecDayPayBand;
	}
	
	@Override
	public ConsecDayPayBandDetail saveOrUpdateConsecDayPayBandDetail(ConsecDayPayBandDetail consecDayPayBandDetail) {
		logger.info("ConsecDayPayBandDaoImpl -> saveOrUpdateConsecDayPayBandDetail");
		return entityManager.merge(consecDayPayBandDetail);
	}
	
	@Override
	public List<ConsecDayPayBandDetailDto> getConsecDayPayBandDetailList(Integer consecutiveDayPayBandId, Date effectiveDate) {
		
		logger.info("ConsecDayPayBandDaoImpl -> getConsecDayPayBandDetailList");
		List<ConsecDayPayBandDetailDto> consecDayPayBandDetailDtoList = new ArrayList<ConsecDayPayBandDetailDto>();
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("consecutiveDayPayBandId", consecutiveDayPayBandId);
		params.put("effectiveDate", effectiveDate);
		
		consecDayPayBandDetailDtoList = sessionTemplate.selectList("consecDayPayBandSqlMap.getConsecDayPayBandDetailList", params);
		
		return consecDayPayBandDetailDtoList;
	}
	
	@Override
	public List<RulesEffectiveDateComboDto> getConsecDayPayBandRuleEfectiveDateList(Integer consecutiveDayPayBandId) {
		logger.info("ConsecDayPayBandDaoImpl -> getConsecDayPayBandDetailList");
		return sessionTemplate.selectList("consecDayPayBandSqlMap.getConsecDayPayBandRuleEfectiveDateList", consecutiveDayPayBandId);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
