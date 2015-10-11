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

import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.setup.CategoryTypeDto;
import com.capspay.service.setup.CategoryTypeService;

/**
 * This controller is used to perform CRUD operation on cc_cat_type(setup
 * CategoryType) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class CategoryTypeController {

	private static final Logger logger = LoggerFactory.getLogger(CategoryTypeController.class);

	@Autowired
	private CategoryTypeService categoryTypeService;

	/**
	 * get all CategoryType list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/categoryTypeController/getCategoryTypeList", method = RequestMethod.GET)
	@ResponseBody
	public List<CategoryTypeDto> getCategoryTypeList(Long eorId) {
		logger.info("CategoryTypeController -> getCategoryTypeList");
		List<CategoryTypeDto> categoryTypeDtoList = new ArrayList<CategoryTypeDto>();
		try {
			categoryTypeDtoList = this.categoryTypeService.getCategoryTypeList(eorId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return categoryTypeDtoList;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// cc_cat_type(CategoryType) table data
	@RequestMapping(value = "/categoryTypeController/saveOrUpdateCategoryType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	CategoryTypeDto saveOrUpdateCategoryType(@RequestBody CategoryTypeDto categoryTypeDto) {
		try {
			logger.info("CategoryTypeController -> saveOrUpdateCategoryType");
			categoryTypeDto = this.categoryTypeService.saveOrUpdateCategoryType(categoryTypeDto);
			return categoryTypeDto;
		} catch (Exception e) {
			return categoryTypeDto;
		}
	}
	
	/**
	 * this return all CategoryType combo list based on eorId
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/categoryTypeController/getCategoryTypeComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<CategoryTypeComboDto> getCategoryTypeComboList(Long eorId) {
		logger.info("CategoryTypeController -> getCategoryTypeComboList");
		List<CategoryTypeComboDto> categoryTypeComboDtoList = new ArrayList<CategoryTypeComboDto>();
		try {
			categoryTypeComboDtoList = this.categoryTypeService.getCategoryTypeComboList(eorId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return categoryTypeComboDtoList;
	}
	
	@RequestMapping(value = "/categoryTypeController/getCategoryTypeComboListByCostGroup", method = RequestMethod.GET)
	public @ResponseBody
	List<CategoryTypeComboDto> getCategoryTypeComboListByCostGroup(Long eorId, Long costGroupid) {
		logger.info("CategoryTypeController -> getCategoryTypeComboListByCostGroup");
		List<CategoryTypeComboDto> categoryTypeComboDtoList = new ArrayList<CategoryTypeComboDto>();
		try {
			categoryTypeComboDtoList = this.categoryTypeService.getCategoryTypeComboListByCostGroup(eorId, costGroupid);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return categoryTypeComboDtoList;
	}

	public void setCategoryTypeService(CategoryTypeService categoryTypeService) {
		this.categoryTypeService = categoryTypeService;
	}

}
