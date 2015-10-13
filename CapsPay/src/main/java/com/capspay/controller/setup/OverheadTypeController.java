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
import com.capspay.dto.combo.OverheadTypeComboDto;
import com.capspay.dto.setup.OverheadTypeDto;
import com.capspay.service.setup.OverheadTypeService;

/**
 * This controller is used to perform CRUD operation on cc_overhead_type(setup
 * OverheadType) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class OverheadTypeController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(OverheadTypeController.class);

	@Autowired
	private OverheadTypeService overheadTypeService;

	/**
	 * get all OverheadType list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/overheadTypeController/getOverheadTypeList", method = RequestMethod.GET)
	@ResponseBody
	public List<OverheadTypeDto> getOverheadTypeList(Long eorId) throws Exception {
		logger.info("OverheadTypeController -> getOverheadTypeList");
		List<OverheadTypeDto> overheadTypeDtoList = new ArrayList<OverheadTypeDto>();
		try {
			overheadTypeDtoList = this.overheadTypeService.getOverheadTypeList(eorId);
			return overheadTypeDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// cc_overhead_type(OverheadType) table data
	@RequestMapping(value = "/overheadTypeController/saveOrUpdateOverheadType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	OverheadTypeDto saveOrUpdateOverheadType(@RequestBody OverheadTypeDto overheadTypeDto) throws Exception {
		try {
			logger.info("OverheadTypeController -> saveOrUpdateOverheadType");
			overheadTypeDto = this.overheadTypeService.saveOrUpdateOverheadType(overheadTypeDto);
			return overheadTypeDto;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * this return all OverheadType combo list based on eor id
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/overheadTypeController/getOverheadTypeComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<OverheadTypeComboDto> getOverheadTypeComboList(Long eorId) throws Exception {
		logger.info("OverheadTypeController -> getOverheadTypeComboList");
		List<OverheadTypeComboDto> overheadTypeComboDtoList = new ArrayList<OverheadTypeComboDto>();
		try {
			overheadTypeComboDtoList = this.overheadTypeService.getOverheadTypeComboList(eorId);
			return overheadTypeComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	public void setOverheadTypeService(OverheadTypeService overheadTypeService) {
		this.overheadTypeService = overheadTypeService;
	}

}
