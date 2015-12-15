package com.capspay.controller.eor;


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
import com.capspay.dto.eor.EorSUIDto;
import com.capspay.service.eor.EorSUIService;

/**
 * This controller is used to perform CRUD operation on aa_eor_sui(eor EorSUI)
 * table.
 * 
 * @author svangara
 * 
 */

@RestController
public class EorSUIController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(EorSUIController.class);

	@Autowired
	private EorSUIService eorSUIService;

	/**
	 * get all EorSUI list of eor section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/eorSUIController/getEorSUIList", method = RequestMethod.GET)
	@ResponseBody
	public List<EorSUIDto> getEorSUIList(Integer eorId, Integer year) throws Exception {
		logger.info("EorSUIController -> getEorSUIList");
		List<EorSUIDto> eorSUIDtos = new ArrayList<EorSUIDto>();
		try {
			eorSUIDtos = eorSUIService.getEorSUIList(eorId, year);
			return eorSUIDtos;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * aa_eor_sui(EorSUI) table data
	 * 
	 */
	@RequestMapping(value = "/eorSUIController/saveOrUpdateEorSUI", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	EorSUIDto saveOrUpdateEorSUI(@RequestBody EorSUIDto eorSUIDto) throws Exception {
		logger.info("EorSUIController -> saveOrUpdateEorSUI");
		try {
			eorSUIDto = this.eorSUIService.saveOrUpdateEorSUI(eorSUIDto);
		} catch (Exception e) {
			throw e;
		}
		return eorSUIDto;
	}

	/**
	 * this return all Year combo list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/eorSUIController/getYearComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object[]> getYearComboList(Integer eorId, String filterParam) throws Exception {
		logger.info("eorSUIController -> getYearComboList");
		
		if (eorId == null || eorId < 1) {
			eorId = 1;
		}
		return this.eorSUIService.getYearComboList(eorId, filterParam);
	}

	public void setEorSUIService(EorSUIService eorSUIService) {
		this.eorSUIService = eorSUIService;
	}

}
