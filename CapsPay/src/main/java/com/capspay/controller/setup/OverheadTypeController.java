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
 * 
 * @author svangara
 * 
 */

@RestController
public class OverheadTypeController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(OverheadTypeController.class);

	@Autowired
	private OverheadTypeService overheadTypeService;

	@RequestMapping(value = "/overheadTypeController/getOverheadTypeList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<OverheadTypeDto> getOverheadTypeList(Integer eorId) throws Exception {
		logger.info("OverheadTypeController -> getOverheadTypeList");
		List<OverheadTypeDto> overheadTypeDtoList = new ArrayList<OverheadTypeDto>();
		try {
			overheadTypeDtoList = this.overheadTypeService.getOverheadTypeList(eorId);
			return overheadTypeDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/overheadTypeController/saveOrUpdateOverheadType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	OverheadTypeDto saveOrUpdateOverheadType(@RequestBody OverheadTypeDto overheadTypeDto) throws Exception {
		logger.info("OverheadTypeController -> saveOrUpdateOverheadType");
		try {
			overheadTypeDto = encodeClass(OverheadTypeDto.class, overheadTypeDto);
			overheadTypeDto = this.overheadTypeService.saveOrUpdateOverheadType(overheadTypeDto);
			return overheadTypeDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/overheadTypeController/getOverheadTypeComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<OverheadTypeComboDto> getOverheadTypeComboList(Integer eorId) throws Exception {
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
