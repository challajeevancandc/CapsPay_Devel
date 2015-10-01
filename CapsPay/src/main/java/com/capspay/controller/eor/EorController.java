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
import com.capspay.dto.eor.EorDto;
import com.capspay.model.eor.Eor;
import com.capspay.service.eor.EorService;

/**
 * EOR controller
 * 
 * @author svangara
 *
 */

@RestController
public class EorController {

	private static final Logger logger = LoggerFactory
			.getLogger(EorController.class);

	@Autowired
	private EorService eorService;
	
	/**
	 * get all Eor list of eor section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/eorController/getEorList", method = RequestMethod.GET)
	@ResponseBody
	public List<EorDto> getEorList() {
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
	EorDto saveOrUpdateEor(@RequestBody EorDto eorDto) {
		try {
			logger.info("EorController -> saveOrUpdateEor");
			eorDto = this.eorService.saveOrUpdateEor(eorDto);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return eorDto;
	}


	
	/**
	 * this return all Eor list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/eorController/getEorComboList", method = RequestMethod.GET)
	public @ResponseBody List<Eor> getEorComboList(String filterParam) {
		List<Eor> eorList = null;
		try {
			logger.info("EorController -> getEorComboList");
			eorList = this.eorService.getEorComboList(filterParam);
		} catch (Exception e) {
		}

		return eorList;
	}
}
