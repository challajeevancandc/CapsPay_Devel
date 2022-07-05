package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.CategoryTypeDao;
import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.setup.CategoryTypeDto;
import com.capspay.model.setup.CategoryType;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.CategoryTypeService;

/**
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

	@Override
	public List<CategoryTypeDto> getCategoryTypeList(Integer eorId) throws Exception {
		logger.info("CategoryTypeServiceImpl -> getCategoryTypeList");
		try {
			List<CategoryTypeDto> categoryTypeList = categoryTypeDao.getCategoryTypeList(eorId);
			return categoryTypeList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public CategoryTypeDto saveOrUpdateCategoryType(CategoryTypeDto categoryTypeDto) throws Exception {
		logger.info("CategoryTypeServiceImpl -> saveOrUpdateCategoryType");
		try {
			CategoryType categoryType = new CategoryType();
			
			//Concurrency Control
			if (categoryTypeDto.getCategoryTypeId() != null && categoryTypeDto.getCategoryTypeId() > 0) {
				categoryType = getEntityById(CategoryType.class, categoryTypeDto.getCategoryTypeId());
				checkConcurrencyControl(categoryType.getUpdateCount(), categoryTypeDto.getUpdateCount());
			}
			
			//Save/Update/Delete
			BeanUtils.copyProperties(categoryTypeDto, categoryType);
			if (categoryType.getCategoryTypeId() == null || categoryType.getCategoryTypeId() <= 0) {
				categoryType.setCategoryTypeId(null);
				categoryType.setUpdateCount(0);
			} else {
				categoryType.setUpdateCount(categoryTypeDto.getUpdateCount() + 1);
			}
			if (categoryType.getEorId() == null || categoryType.getEorId() == 0) {
				categoryType.setEorId(null);
			}
			categoryType.setUpdateDatetime(new Date());
			categoryType = this.categoryTypeDao.saveOrUpdateCategoryType(categoryType);
			BeanUtils.copyProperties(categoryType, categoryTypeDto);
			return categoryTypeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<CategoryTypeComboDto> getCategoryTypeComboList(Integer ideor) throws Exception {
		logger.info("CategoryTypeServiceImpl -> getCategoryTypeComboList");
		try {
			List<CategoryTypeComboDto> categoryTypeComboDtoList = categoryTypeDao.getCategoryTypeComboList(ideor);
			return categoryTypeComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<CategoryTypeComboDto> getCategoryTypeComboListByCostGroup(Integer eorId, Integer costGroupId) throws Exception {
		logger.info("CategoryTypeServiceImpl -> getCategoryTypeComboListByCostGroup");
		try {
			List<CategoryTypeComboDto> categoryTypeComboDtoList = categoryTypeDao.getCategoryTypeComboListByCostGroup(eorId, costGroupId);
			return categoryTypeComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setCategoryTypeDao(CategoryTypeDao categoryTypeDao) {
		this.categoryTypeDao = categoryTypeDao;
	}

}
