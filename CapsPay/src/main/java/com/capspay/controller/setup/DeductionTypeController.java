package com.capspay.controller.setup;

import java.util.ArrayList;
import java.util.List;

import org.apache.ibatis.annotations.Param;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.setup.DeductionTypeDto;
import com.capspay.service.setup.DeductionTypeService;



/**
 * Deduction Type Controller
 * @author svangara
 *
 */

@RestController
public class DeductionTypeController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(DeductionTypeController.class);
	
	@Autowired
	private DeductionTypeService deductionTypeService;
	
	/**
	 * get all Deduction Type list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/deductionTypeController/getDeductionTypeList", method = RequestMethod.GET)
	public @ResponseBody
	List<DeductionTypeDto> getDeductionTypeList(@Param("deductionClassId") Long deductionClassId) throws Exception{
		logger.info("DeductionTypeController -> getDeductionTypeList");
		List<DeductionTypeDto> deductionTypeListDto = new ArrayList<DeductionTypeDto>();
		try {
			deductionTypeListDto = deductionTypeService.getDeductionTypeList(deductionClassId);
			return deductionTypeListDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Deduction Type
	 * 
	 */
	@RequestMapping(value = "/deductionTypeController/saveOrUpdateDeductionType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody DeductionTypeDto saveOrUpdateDeductionType(@RequestBody DeductionTypeDto deductionTypeDto) throws Exception {
		logger.info("DeductionTypeController -> saveOrUpdateDeductionType");
		try {
			deductionTypeDto = this.deductionTypeService.saveOrUpateDeductionType(deductionTypeDto);
			return deductionTypeDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * get all Deduction Type Combo list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/deductionTypeController/getDeductionTypeComboList", method = RequestMethod.GET)
	public @ResponseBody List<DeductionTypeComboDto> getDeductionTypeComboList() throws Exception {
		logger.info("DeductionTypeController -> getDeductionTypeComboList");
		List<DeductionTypeComboDto> deductionTypeComboList = new ArrayList<DeductionTypeComboDto>();
		try {
			deductionTypeComboList = deductionTypeService.getDeductionTypeComboList();
			return deductionTypeComboList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	public void setDeductionTypeService(DeductionTypeService deductionTypeService) {
		this.deductionTypeService = deductionTypeService;
	}
}
