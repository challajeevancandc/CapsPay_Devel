package com.capspay.controller.rules;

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
import com.capspay.dto.combo.FringeTypeComboDto;
import com.capspay.dto.rules.FringeTypeDto;
import com.capspay.service.rules.FringeTypeService;

/**
 * Rules - Fringe Type Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class FringeTypeController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(FringeTypeController.class);

	@Autowired
	private FringeTypeService fringeTypeService;

	/**
	 * get all FringeType list of setup section
	 * 
	 * @return
	 * @throws Exception 
	 */
	@RequestMapping(value = "/fringeTypeController/getFringeTypeList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<FringeTypeDto> getFringeTypeList() throws Exception {
		logger.info("FringeTypeController -> getFringeTypeList");
		return fringeTypeService.getFringeTypeList();
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * fr_fringe_type(FringeType) table data
	 * @throws Exception 
	 * 
	 */
	@RequestMapping(value = "/fringeTypeController/saveOrUpdateFringeType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	FringeTypeDto saveOrUpdateFringeType(@RequestBody FringeTypeDto fringeTypeDto) throws Exception {
		logger.info("FringeTypeController -> saveOrUpdateFringeType");
		fringeTypeDto = encodeClass(FringeTypeDto.class, fringeTypeDto);
		return this.fringeTypeService.saveOrUpdateFringeType(fringeTypeDto);
	}
	
	/**
	 * To get the FringeType combo list for FringeType page (admin's rules
	 * section)
	 * 
	 * @author svangara
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/fringeTypeController/getFringeTypeComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<FringeTypeComboDto> getFringeTypeComboList() throws Exception {
		logger.info("FringeTypeController -> getFringeTypeComboList");
		List<FringeTypeComboDto> fringeTypeComboDtos = this.fringeTypeService.getFringeTypeComboList();
		return fringeTypeComboDtos;
	}

	public void setFringeTypeService(FringeTypeService fringeTypeService) {
		this.fringeTypeService = fringeTypeService;
	}

}
