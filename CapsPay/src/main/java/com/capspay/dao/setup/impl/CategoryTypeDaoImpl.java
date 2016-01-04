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

import com.capspay.dao.setup.CategoryTypeDao;
import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.setup.CategoryTypeDto;
import com.capspay.model.setup.CategoryType;

/**
 * 
 * @author pdevi
 * 
 */
@Repository
public class CategoryTypeDaoImpl implements CategoryTypeDao {
	private static final Logger logger = LoggerFactory.getLogger(CategoryTypeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	@SuppressWarnings("unchecked")
	public List<CategoryTypeDto> getCategoryTypeList(Integer eorId) {
		logger.info("CategoryTypeDaoImpl -> getCategoryTypeList");
		return sessionTemplate.selectList("categoryTypeComboSqlMap.getcategoryTypeList", eorId);
	}

	@Override
	public CategoryType saveOrUpdateCategoryType(CategoryType categoryType) {
		logger.info("CategoryTypeDaoImpl -> saveOrUpdateCategoryType");
		categoryType = entityManager.merge(categoryType);
		return categoryType;
	} 

	@Override
	public List<CategoryTypeComboDto> getCategoryTypeComboList(Integer eorId) {
		logger.info("CategoryTypeDaoImpl -> getCategoryTypeComboList");
		List<CategoryTypeComboDto> categoryTypeComboDtoList = new ArrayList<CategoryTypeComboDto>();
		categoryTypeComboDtoList = sessionTemplate.selectList("categoryTypeComboSqlMap.getCategoryTypeComboList", eorId);
		return categoryTypeComboDtoList;
	}

	@Override
	public List<CategoryTypeComboDto> getCategoryTypeComboListByCostGroup(Integer eorId, Integer costGroupId) {
		logger.info("CategoryTypeDaoImpl -> getCategoryTypeComboListByCostGroup");
		List<CategoryTypeComboDto> categoryTypeComboDtoList = new ArrayList<CategoryTypeComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("costGroupId", costGroupId);
		categoryTypeComboDtoList = sessionTemplate.selectList("categoryTypeComboSqlMap.getCategoryTypeComboListByCostGroup",params);
		return categoryTypeComboDtoList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
}
