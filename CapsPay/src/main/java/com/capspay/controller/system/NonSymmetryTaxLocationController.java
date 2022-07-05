package com.capspay.controller.system;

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
import com.capspay.dto.system.NonSymmetryTaxLocationDto;
import com.capspay.service.system.NonSymmetryTaxLocationService;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class NonSymmetryTaxLocationController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(NonSymmetryTaxLocationController.class);

	@Autowired
	NonSymmetryTaxLocationService nonSymmetryTaxLocationService;

	@RequestMapping(value = "/nonSymmetryTaxLocationController/getNonSymmetryTaxLocationList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<NonSymmetryTaxLocationDto> getNonSymmetryTaxLocationList() throws Exception {
		List<NonSymmetryTaxLocationDto> nonSymmetryTaxLocationDtoList = new ArrayList<NonSymmetryTaxLocationDto>();
		try {
			logger.info("NonSymmetryTaxLocationController -> getNonSymmetryTaxLocationList");
			nonSymmetryTaxLocationDtoList = this.nonSymmetryTaxLocationService.getNonSymmetryTaxLocationList();

		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return nonSymmetryTaxLocationDtoList;
	}

	@RequestMapping(value = "/nonSymmetryTaxLocationController/saveOrUpdateNonSymmetryTaxLocation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	NonSymmetryTaxLocationDto saveOrUpdateNonSymmetryTaxLocation(@RequestBody NonSymmetryTaxLocationDto nonSymmetryTaxLocationDto) throws Exception {
		try {
			logger.info("NonSymmetryTaxLocationController -> saveOrUpdateNonSymmetryTaxLocation");
			nonSymmetryTaxLocationDto = encodeClass(NonSymmetryTaxLocationDto.class, nonSymmetryTaxLocationDto);
			nonSymmetryTaxLocationDto = this.nonSymmetryTaxLocationService.saveOrUpdateNonSymmetryTaxLocation(nonSymmetryTaxLocationDto);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return nonSymmetryTaxLocationDto;
	}

	public void setNonSymmetryTaxLocationService(NonSymmetryTaxLocationService nonSymmetryTaxLocationService) {
		this.nonSymmetryTaxLocationService = nonSymmetryTaxLocationService;
	}

}
