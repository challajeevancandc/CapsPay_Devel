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

import com.capspay.dto.system.NonSymmetryTaxLocationDto;
import com.capspay.service.system.NonSymmetryTaxLocationService;



/**
 * Non-Symmetry Tax Location Controller
 * @author svangara
 *
 */

@RestController
public class NonSymmetryTaxLocationController {
	
	private static final Logger logger = LoggerFactory.getLogger(NonSymmetryTaxLocationController.class);
	
	@Autowired
	NonSymmetryTaxLocationService nonSymmetryTaxLocationService;
	
	/**
	 * get all Non-Symmetry Tax Location list of system section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/nonSymmetryTaxLocationController/getNonSymmetryTaxLocationList", method = RequestMethod.GET)
	public @ResponseBody
	List<NonSymmetryTaxLocationDto> getNonSymmetryTaxLocationList() {
		List<NonSymmetryTaxLocationDto> nonSymmetryTaxLocationDtoList = new ArrayList<NonSymmetryTaxLocationDto>();
		try {
			logger.info("NonSymmetryTaxLocationController -> getNonSymmetryTaxLocationList");
			nonSymmetryTaxLocationDtoList = this.nonSymmetryTaxLocationService.getNonSymmetryTaxLocationList();

		} catch (Exception e) {
			e.printStackTrace();
		}
		return nonSymmetryTaxLocationDtoList;
	}
	
	/**
	 * For adding/Updating/Deleting Non-Symmetry Tax Location
	 * 
	 */
	@RequestMapping(value = "/nonSymmetryTaxLocationController/saveOrUpdateNonSymmetryTaxLocation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	NonSymmetryTaxLocationDto saveOrUpdateNonSymmetryTaxLocation(@RequestBody NonSymmetryTaxLocationDto nonSymmetryTaxLocationDto) {
		try {
			logger.info("NonSymmetryTaxLocationController -> saveOrUpdateNonSymmetryTaxLocation");
			nonSymmetryTaxLocationDto = this.nonSymmetryTaxLocationService.saveOrUpdateNonSymmetryTaxLocation(nonSymmetryTaxLocationDto);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return nonSymmetryTaxLocationDto;
	}

	public void setNonSymmetryTaxLocationService(NonSymmetryTaxLocationService nonSymmetryTaxLocationService) {
		this.nonSymmetryTaxLocationService = nonSymmetryTaxLocationService;
	}
	
}
