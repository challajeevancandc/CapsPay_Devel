package com.capspay.controller.setup;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.setup.CategoryTypeDto;
import com.capspay.service.setup.CategoryTypeService;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class CategoryTypeController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(CategoryTypeController.class);

	@Autowired
	private CategoryTypeService categoryTypeService;

	@RequestMapping(value = "/categoryTypeController/getCategoryTypeList", method = RequestMethod.GET, headers = "Accept=application/json")
	@ResponseBody
	public List<CategoryTypeDto> getCategoryTypeList(Integer eorId) throws Exception {
		logger.info("CategoryTypeController -> getCategoryTypeList");
		List<CategoryTypeDto> categoryTypeDtoList = new ArrayList<CategoryTypeDto>();
		try {
			categoryTypeDtoList = this.categoryTypeService.getCategoryTypeList(eorId);
			return categoryTypeDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/categoryTypeController/saveOrUpdateCategoryType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	CategoryTypeDto saveOrUpdateCategoryType(@RequestBody CategoryTypeDto categoryTypeDto) throws Exception {
		logger.info("CategoryTypeController -> saveOrUpdateCategoryType");
		try {
			categoryTypeDto = encodeClass(CategoryTypeDto.class, categoryTypeDto);
			categoryTypeDto = this.categoryTypeService.saveOrUpdateCategoryType(categoryTypeDto);
			return categoryTypeDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/categoryTypeController/getCategoryTypeComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<CategoryTypeComboDto> getCategoryTypeComboList(Integer eorId) throws Exception {
		logger.info("CategoryTypeController -> getCategoryTypeComboList");
		List<CategoryTypeComboDto> categoryTypeComboDtoList = new ArrayList<CategoryTypeComboDto>();
		try {
			categoryTypeComboDtoList = this.categoryTypeService.getCategoryTypeComboList(eorId);
			return categoryTypeComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/categoryTypeController/getCategoryTypeComboListByCostGroup", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<CategoryTypeComboDto> getCategoryTypeComboListByCostGroup(Integer eorId, Integer costGroupId) throws Exception {
		logger.info("CategoryTypeController -> getCategoryTypeComboListByCostGroup");
		List<CategoryTypeComboDto> categoryTypeComboDtoList = new ArrayList<CategoryTypeComboDto>();
		try {
			categoryTypeComboDtoList = this.categoryTypeService.getCategoryTypeComboListByCostGroup(eorId, costGroupId);
			return categoryTypeComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setCategoryTypeService(CategoryTypeService categoryTypeService) {
		this.categoryTypeService = categoryTypeService;
	}

}
