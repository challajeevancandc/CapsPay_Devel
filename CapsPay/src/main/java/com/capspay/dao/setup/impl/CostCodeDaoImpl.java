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

import com.capspay.dao.setup.CostCodeDao;
import com.capspay.dto.combo.CostCodeComboDto;

@Repository
public class CostCodeDaoImpl implements CostCodeDao {
	private static final Logger logger = LoggerFactory.getLogger(CostCodeDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<CostCodeComboDto> getCostCodeComboList(String tk1Value,
			String tk2Value, String tk3Value, String tk4Value, String tk5Value) {
		logger.info("CostCodeDaoImpl -> getCostCodeComboList");
		List<CostCodeComboDto> costCodeComboDtoList = new ArrayList<CostCodeComboDto>();
		try {
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("tk1Value", tk1Value);
			params.put("tk2Value", tk2Value);
			params.put("tk3Value", tk3Value);
			params.put("tk4Value", tk4Value);
			params.put("tk5Value", tk5Value);
			costCodeComboDtoList = sessionTemplate.selectList("costCodeComboSqlMap.getCostCodeComboList", params);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return costCodeComboDtoList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}
