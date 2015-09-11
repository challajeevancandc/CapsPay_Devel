package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.CategoryTypeDao;
import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.setup.CategoryTypeDto;
import com.capspay.model.setup.CategoryType;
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
public class CategoryTypeServiceImpl implements CategoryTypeService {
	private static final Logger logger = LoggerFactory
			.getLogger(CategoryTypeServiceImpl.class);

	@Autowired
	CategoryTypeDao categoryTypeDao;

	/**
	 * get all CategoryType values from database and assign it to list of
	 * CategoryType dtos.
	 */
	@Override
	public List<CategoryTypeDto> getCategoryTypeList(Long ideor) {
		List<CategoryType> categoryTypeList = categoryTypeDao
				.getCategoryTypeList(ideor);
		logger.info("CategoryTypeServiceImpl -> getCategoryTypeList");
		List<CategoryTypeDto> result = new ArrayList<CategoryTypeDto>();
		for (CategoryType categoryType : categoryTypeList) {
			CategoryTypeDto categoryTypeDto = new CategoryTypeDto();
			BeanUtils.copyProperties(categoryType, categoryTypeDto);
			result.add(categoryTypeDto);
		}
		return result;
	}

	/**
	 * adding/updating setup CategoryType values to database.
	 */

	@Override
	public CategoryTypeDto saveOrUpdateCategoryType(
			CategoryTypeDto categoryTypeDto) {
		CategoryType categoryType = new CategoryType();
		BeanUtils.copyProperties(categoryTypeDto, categoryType);
		if (categoryType.getCategoryTypeId() <= 0) {
			categoryType.setCategoryTypeId(null);
		}
		categoryType = this.categoryTypeDao.saveOrUpdateCategoryType(categoryType);
		logger.info("LocationServiceImpl -> saveOrUpdateLocation");
		BeanUtils.copyProperties(categoryType, categoryTypeDto);
		return categoryTypeDto;
	}
	
	/**
	 * to get the all CategoryType combo list based on eorid
	 * 
	 * @author svangara
	 */

	@Override
	public List<CategoryTypeComboDto> getCategoryTypeComboList(Long ideor,
			String filterParam) {
		List<CategoryType> categoryTypeList = categoryTypeDao.getCategoryTypeComboList(ideor,
				filterParam);
		logger.info("CategoryTypeServiceImpl -> getCategoryTypeComboList");
		List<CategoryTypeComboDto> categoryTypeComboDtoList = new ArrayList<CategoryTypeComboDto>();
		for (CategoryType categoryType : categoryTypeList) {
			CategoryTypeComboDto categoryTypeComboDto = new CategoryTypeComboDto();
			categoryTypeComboDto.setCategoryTypeId(categoryType.getCategoryTypeId());
			categoryTypeComboDto.setCategoryType(categoryType.getCategoryType());
			categoryTypeComboDto.setDescription(categoryType.getDescription());
			categoryTypeComboDtoList.add(categoryTypeComboDto);
		}
		return categoryTypeComboDtoList;
	}

	public void setCategoryTypeDao(CategoryTypeDao categoryTypeDao) {
		this.categoryTypeDao = categoryTypeDao;
	}

}
