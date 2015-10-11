package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.CategoryTypeDao;
import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.model.setup.CategoryType;

/**
 * DB layer for cc_cat_type(CategoryType) table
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
	public List<CategoryType> getCategoryTypeList(Long eorId) {
		logger.info("CategoryTypeDaoImpl -> getCategoryTypeList");
		List<CategoryType> categoryTypeList = new ArrayList<CategoryType>();
		try {
			Query resultQuery = entityManager.createNamedQuery(CategoryType.GET_CATEGORY_TYPE_LIST);
			resultQuery.setParameter("eorId", eorId);
			categoryTypeList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return categoryTypeList;
	}

	/**
	 * saving or update CategoryType data to database .
	 */
	@Override
	public CategoryType saveOrUpdateCategoryType(CategoryType categoryType) {
		logger.info("CategoryTypeDaoImpl -> saveOrUpdateCategoryType");
		try {
			categoryType = entityManager.merge(categoryType);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return categoryType;
	}

	/**
	 * to get the all CategoryType combo list based on eor id
	 * 
	 * @author svangara
	 */

	@Override
	public List<CategoryTypeComboDto> getCategoryTypeComboList(Long eorId) {
		logger.info("CategoryTypeDaoImpl -> getCategoryTypeComboList");
		List<CategoryTypeComboDto> categoryTypeComboDtoList = new ArrayList<CategoryTypeComboDto>();
		try {
			categoryTypeComboDtoList = sessionTemplate.selectList("categoryTypeComboSqlMap.getCategoryTypeComboList", eorId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return categoryTypeComboDtoList;
	}
	
	/**
	 * to get the all CategoryType combo list based on eor id,and cost group id
	 * 
	 * @author svangara
	 */

	@Override
	public List<CategoryTypeComboDto> getCategoryTypeComboListByCostGroup(Long eorId, Long costGroupid) {
		logger.info("CategoryTypeDaoImpl -> getCategoryTypeComboList");
		List<CategoryTypeComboDto> categoryTypeComboDtoList = new ArrayList<CategoryTypeComboDto>();
		try {
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("eorId", eorId);
			params.put("costGroupid", costGroupid);
			categoryTypeComboDtoList = sessionTemplate.selectList("categoryTypeComboSqlMap.getCategoryTypeComboListByCostGroup", params);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return categoryTypeComboDtoList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
	
	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
}
