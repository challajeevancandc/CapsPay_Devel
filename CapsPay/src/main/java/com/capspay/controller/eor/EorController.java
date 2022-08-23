package com.capspay.controller.eor;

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
import com.capspay.dto.eor.EorDto;
import com.capspay.dto.eor.EorStatusDto;
import com.capspay.service.eor.EorService;

/**
 * EOR controller
 * 
 * @author svangara
 *
 */

@RestController
public class EorController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(EorController.class);

	@Autowired
	private EorService eorService;
	
	/**
	 * get all Eor list of eor section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/eorController/getEorList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<EorDto> getEorList() throws Exception {
		logger.info("EorController -> getEorList");
		List<EorDto> eorDto = eorService.getEorList();
		return eorDto;
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * aa_eor(Eor) table data
	 * 
	 */
	@RequestMapping(value = "/eorController/saveOrUpdateEor", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	EorDto saveOrUpdateEor(@RequestBody EorDto eorDto) throws Exception {
		logger.info("EorController -> saveOrUpdateEor");
		try {
			eorDto = encodeClass(EorDto.class, eorDto);
			eorDto = this.eorService.saveOrUpdateEor(eorDto);
			return eorDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * this return all Eor list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/eorController/getEorComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<EorDto> getEorComboList(String filterParam) throws Exception {
		List<EorDto> eorList = null;
		logger.info("EorController -> getEorComboList");
		filterParam = escapeHtml(filterParam);
		eorList = this.eorService.getEorComboList(filterParam);
		return eorList;
	}
	
	@RequestMapping(value = "/eorController/getEorStatusList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<EorStatusDto> getEorStatusList(Integer eorId) throws Exception {
		List<EorStatusDto> eorStatusList = null;
		logger.info("EorController -> getEorStatusList");
		try {
			eorStatusList = this.eorService.getEorStatusList(eorId);
		} catch (Exception e) {
			throw e;
		}

		return eorStatusList;
	}

	public void setEorService(EorService eorService) {
		this.eorService = eorService;
	}
	
}
