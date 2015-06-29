package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.CategoryTypeDao;
import com.capspay.dto.setup.CategoryTypeDto;
import com.capspay.model.setup.CategoryType;
import com.capspay.service.setup.CategoryTypeService;


/**
 * This service class performs CRUD operation for the cc_cat_type(setup CategoryType) table
 * @author svangara
 *
 */
@Service(value = "categoryTypeService")
@Transactional
public class CategoryTypeServiceImpl implements CategoryTypeService {

	@Autowired
	CategoryTypeDao categoryTypeDao;

	/**
	 * get all CategoryType values from database and assign it to list of CategoryType dtos.
	 */
	@Override
	public List<CategoryTypeDto> getCategoryTypeList(Long ideor) {
		List<CategoryType> categoryTypeList = categoryTypeDao.getCategoryTypeList(ideor);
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
	public CategoryTypeDto saveOrUpdateCategoryType(CategoryTypeDto categoryTypeDto) {
		categoryTypeDto.setUpdateUser(8264L);
		CategoryType categoryType = new CategoryType();
		BeanUtils.copyProperties(categoryTypeDto, categoryType);
		categoryType = this.categoryTypeDao.saveOrUpdateCategoryType(categoryType);
		BeanUtils.copyProperties(categoryType, categoryTypeDto);
		return categoryTypeDto;
	}

	public void setCategoryTypeDao(CategoryTypeDao categoryTypeDao) {
		this.categoryTypeDao = categoryTypeDao;
	}

}
