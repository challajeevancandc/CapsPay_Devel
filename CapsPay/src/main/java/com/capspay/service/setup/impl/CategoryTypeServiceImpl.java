package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.CategoryTypeDao;
import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.setup.CategoryTypeDto;
import com.capspay.model.setup.CategoryType;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.CategoryTypeService;

/**
 * This service class performs CRUD operation for the cc_cat_type(setup
 * CategoryType) table
 * 
 * @author svangara
 * 
 */
@Service(value = "categoryTypeService")
@Transactional
public class CategoryTypeServiceImpl extends ConcurrencyControllServiceUtility implements CategoryTypeService {
	private static final Logger logger = LoggerFactory.getLogger(CategoryTypeServiceImpl.class);

	@Autowired
	CategoryTypeDao categoryTypeDao;

	/**
	 * get all CategoryType values from database and assign it to list of
	 * CategoryType dtos.
	 */
	@Override
	public List<CategoryTypeDto> getCategoryTypeList(Long eorId) throws Exception {
		logger.info("CategoryTypeServiceImpl -> getCategoryTypeList");
		try {
			List<CategoryType> categoryTypeList = categoryTypeDao.getCategoryTypeList(eorId);
			List<CategoryTypeDto> result = new ArrayList<CategoryTypeDto>();
			for (CategoryType categoryType : categoryTypeList) {
				CategoryTypeDto categoryTypeDto = new CategoryTypeDto();
				BeanUtils.copyProperties(categoryType, categoryTypeDto);
				result.add(categoryTypeDto);
			}
			return result;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * adding/updating setup CategoryType values to database.
	 */

	@Override
	public CategoryTypeDto saveOrUpdateCategoryType(CategoryTypeDto categoryTypeDto) throws Exception {
		logger.info("CategoryTypeServiceImpl -> saveOrUpdateCategoryType");
		try {
			CategoryType categoryType = new CategoryType();
			if (categoryTypeDto.getCategoryTypeId() != null && categoryTypeDto.getCategoryTypeId() > 0) {
				categoryType = getEntityById(CategoryType.class,categoryTypeDto.getCategoryTypeId());
				checkConcurrencyControl(categoryType.getUpdateCount(),categoryTypeDto.getUpdateCount());
			}
			
			BeanUtils.copyProperties(categoryTypeDto, categoryType);
			if (categoryType.getCategoryTypeId() <= 0) {
				categoryType.setCategoryTypeId(null);
			}
			categoryType = this.categoryTypeDao.saveOrUpdateCategoryType(categoryType);
			BeanUtils.copyProperties(categoryType, categoryTypeDto);
			return categoryTypeDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * to get the all CategoryType combo list based on eorid
	 * 
	 * @author svangara
	 */

	@Override
	public List<CategoryTypeComboDto> getCategoryTypeComboList(Long ideor) throws Exception {
		logger.info("CategoryTypeServiceImpl -> getCategoryTypeComboList");
		try {
			List<CategoryTypeComboDto> categoryTypeComboDtoList = categoryTypeDao.getCategoryTypeComboList(ideor);
			return categoryTypeComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@Override
	public List<CategoryTypeComboDto> getCategoryTypeComboListByCostGroup(Long eorId, Long costGroupId) throws Exception {
		logger.info("CategoryTypeServiceImpl -> getCategoryTypeComboListByCostGroup");
		try {
			List<CategoryTypeComboDto> categoryTypeComboDtoList = categoryTypeDao.getCategoryTypeComboListByCostGroup(eorId, costGroupId);
			return categoryTypeComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setCategoryTypeDao(CategoryTypeDao categoryTypeDao) {
		this.categoryTypeDao = categoryTypeDao;
	}

}
