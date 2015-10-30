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

import com.capspay.dto.system.NonSymmetryTaxClientDto;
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
	List<NonSymmetryTaxDto> getNonSymmetryTaxList() {
		logger.info("NonSymmetryTaxController -> getNonSymmetryTaxList");
		List<NonSymmetryTaxDto> nonSymmetryTaxDtoList =  new ArrayList<NonSymmetryTaxDto>();
		try {
			nonSymmetryTaxDtoList = this.nonSymmetryTaxService.getNonSymmetryTaxList();

		} catch (Exception e) {
			e.printStackTrace();
		}
		return nonSymmetryTaxDtoList;
	}
	
	@RequestMapping(value = "/nonSymmetryTaxController/getNonSymmetryTaxClientListForTax", method = RequestMethod.GET)
	public @ResponseBody
	List<NonSymmetryTaxClientDto> getNonSymmetryTaxClientListForTax(Long nonSymmetryTaxId) {
		logger.info("NonSymmetryTaxController -> getNonSymmetryTaxClientListForTax");
		List<NonSymmetryTaxClientDto> nonSymmetryTaxClientDtoList =  new ArrayList<NonSymmetryTaxClientDto>();
		try {
			nonSymmetryTaxClientDtoList = this.nonSymmetryTaxService.getNonSymmetryTaxClientListForTax(nonSymmetryTaxId);

		} catch (Exception e) {
			e.printStackTrace();
		}
		return nonSymmetryTaxClientDtoList;
	}
	
	/**
	 * For adding/Updating/Deleting Non-Symmetry Tax
	 * 
	 */
	@RequestMapping(value = "/nonSymmetryTaxController/saveOrUpdateNonSymmetryTax", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	NonSymmetryTaxDto saveOrUpdateNonSymmetryTax(@RequestBody NonSymmetryTaxDto nonSymmetryTaxDto) throws Exception {
		try {
			logger.info("NonSymmetryTaxController -> saveOrUpdateNonSymmetryTax");
			nonSymmetryTaxDto = this.nonSymmetryTaxService.saveOrUpdateNonSymmetryTax(nonSymmetryTaxDto);
			return nonSymmetryTaxDto;
		} catch (Exception e) {
			e.printStackTrace();
			return nonSymmetryTaxDto;
		}
	}

	public void setNonSymmetryTaxService(NonSymmetryTaxService nonSymmetryTaxService) {
		this.nonSymmetryTaxService = nonSymmetryTaxService;
	}
	
}
