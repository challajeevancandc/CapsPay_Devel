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

import com.capspay.dto.system.NonSymmetryTaxDto;
import com.capspay.service.system.NonSymmetryTaxService;



/**
 * Non-Symmetry Tax Controller
 * @author svangara
 *
 */

@RestController
public class NonSymmetryTaxController {
	
	private static final Logger logger = LoggerFactory.getLogger(NonSymmetryTaxController.class);
	
	@Autowired
	NonSymmetryTaxService nonSymmetryTaxService;
	
	/**
	 * get all Non-Symmetry Tax list of system section(admin) 
	 * 
	 * @return
	 */
	@RequestMapping(value = "/nonSymmetryTaxController/getNonSymmetryTaxList", method = RequestMethod.GET)
	public @ResponseBody
	List<NonSymmetryTaxDto> getNonSymmetryTaxComboList() {
		logger.info("NonSymmetryTaxController -> getNonSymmetryTaxComboList");
		List<NonSymmetryTaxDto> nonSymmetryTaxDtoList =  new ArrayList<NonSymmetryTaxDto>();
		try {
			nonSymmetryTaxDtoList = this.nonSymmetryTaxService.getNonSymmetryTaxComboList();

		} catch (Exception e) {
			e.printStackTrace();
		}
		return nonSymmetryTaxDtoList;
	}
	
	/*

	@RequestMapping(value = "/nonSymmetryTaxController/getNonSymmetryTaxList", method = RequestMethod.GET)
	public @ResponseBody
	List<NonSymmetryTaxDto> getNonSymmetryTaxList() {
		try {
			logger.info("NonSymmetryTaxController -> getNonSymmetryTaxList");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	*/
	/**
	 * For adding/Updating/Deleting Non-Symmetry Tax
	 * 
	 */
	@RequestMapping(value = "/nonSymmetryTaxController/saveOrUpdateNonSymmetryTax", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	NonSymmetryTaxDto saveOrUpdateNonSymmetryTax(@RequestBody NonSymmetryTaxDto nonSymmetryTaxDto) {
		try {
			logger.info("NonSymmetryTaxController -> saveOrUpdateNonSymmetryTax");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return nonSymmetryTaxDto;
	}
	
	
}
