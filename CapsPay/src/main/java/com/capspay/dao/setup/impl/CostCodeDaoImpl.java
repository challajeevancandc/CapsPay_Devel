package com.capspay.dao.setup.impl;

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
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.CostCodeDao;
import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.combo.CostCodeComboDto;

@Repository
@Transactional
public class CostCodeDaoImpl implements CostCodeDao {
	private static final Logger logger = LoggerFactory.getLogger(CostCodeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<CostCodeComboDto> getCostCodeComboList(String tk1Value, String tk2Value, String tk3Value, String tk4Value, String tk5Value) {
		logger.info("CostCodeDaoImpl -> getCostCodeComboList");
		List<CostCodeComboDto> costCodeComboDtoList = new ArrayList<CostCodeComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("tk1Value", tk1Value);
		params.put("tk2Value", tk2Value);
		params.put("tk3Value", tk3Value);
		params.put("tk4Value", tk4Value);
		params.put("tk5Value", tk5Value);
		costCodeComboDtoList = sessionTemplate.selectList("costCodeComboSqlMap.getCostCodeComboList", params);
		return costCodeComboDtoList;
	}
	
	@Override
	public CostCodeComboDto getCostCodeComboListByTKValueAndCatType(String tk1Value, String accountType, String desc, Integer eorId, Integer costGroupId) {
		logger.info("CostCodeDaoImpl -> getCostCodeComboList");
		CostCodeComboDto costCodeComboDto = new CostCodeComboDto();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("tk1Value", tk1Value);
		params.put("accountType", accountType);
		//params.put("desc", desc);
		params.put("eorId", eorId);
		params.put("costGroupId" , costGroupId);
		//System.out.println("params  :  " + params);
		costCodeComboDto = sessionTemplate.selectOne("costCodeComboSqlMap.getCostCodeComboListByTKValueAndCatType", params);
		return costCodeComboDto;
	}
	
	@Override
	public List<CategoryTypeComboDto> fetchAllCostCodeDetails(Integer eorId) {
		logger.info("CostCodeDaoImpl -> fetchAllCostCodeDetails");
		List<CategoryTypeComboDto> list = new ArrayList<>();;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		list = sessionTemplate.selectList("costCodeComboSqlMap.fetchAllCostCodeDetails", params);
		return list;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
