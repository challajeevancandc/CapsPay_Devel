package com.capspay.dao.rules.impl;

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

import com.capspay.dao.rules.FringeRuleLineDao;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.FringeRuleLineDetailDto;
import com.capspay.dto.rules.FringeRuleLineDto;
import com.capspay.dto.rules.VendorDto;
import com.capspay.model.rules.FringeRuleLine;
import com.capspay.model.rules.FringeRuleLineDetail;

@Repository
public class FringeRuleLineDaoImpl implements FringeRuleLineDao {

	private static final Logger logger = LoggerFactory.getLogger(FringeRuleLineDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<FringeRuleLineDto> getFringeRuleLineList(Long fringeRuleId)
			{
		return sessionTemplate.selectList("fringeRuleLineSqlMap.getFringeRuleLineList", fringeRuleId);
	}

	@Override
	public FringeRuleLineDetailDto getFringeRuleLineDetails(Long fringeLineId, Date effectiveDate) {
		logger.info("FringeRuleLineDaoImpl -> getFringeRuleLineDetails");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("fringeLineId", fringeLineId);
		params.put("effectiveDate", effectiveDate);
		return sessionTemplate.selectOne("fringeRuleLineSqlMap.getFringeRuleLineDetails", params);
	}

	@Override
	public FringeRuleLine saveOrUpdateFringeRuleLine(FringeRuleLine fringeRuleLine) {
		logger.info("FringeRuleLineDaoImpl -> saveOrUpdateFringeRuleLine");
		return entityManager.merge(fringeRuleLine);
	}

	@Override
	public FringeRuleLineDetail saveOrUpdateFringeRuleLineDetail(FringeRuleLineDetail fringeRuleLineDetail) {
		logger.info("FringeRuleLineDaoImpl -> saveOrUpdateFringeRuleLineDetail");
		return entityManager.merge(fringeRuleLineDetail);
	}

	@Override
	public List<RulesEffectiveDateComboDto> getFringeLineEffectiveDateList(Long fringeLineId) {
		return sessionTemplate.selectList("fringeRuleLineSqlMap.getFringeLineEffectiveDateList", fringeLineId);
	}

	@Override
	public List<VendorDto> getVendorList(String vendorName, String vendorNumber, Long eorId) {
		logger.info("FringeRuleLineDaoImpl -> getVendorList");
		Map<String, Object> param = new HashMap<String, Object>();
		if( vendorName == null){
			param.put("vendorName", "%");
		}else{
			param.put("vendorName", vendorName);
		}
		if( vendorNumber == null){
			param.put("vendorNumber", "%");
		}else{
			param.put("vendorNumber", vendorNumber);
		}
		param.put("eorId", eorId);
		return sessionTemplate.selectList("vendorListSqlMap.getVendorList", param);
	}


}
