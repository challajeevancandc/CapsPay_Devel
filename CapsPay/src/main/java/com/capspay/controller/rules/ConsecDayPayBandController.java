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

import com.capspay.dto.combo.ConsecDayPayBandComboDto;
import com.capspay.service.rules.ConsecDayPayBandService;

/**
 * Rules - ConsecDayPayBand Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class ConsecDayPayBandController {
	private static final Logger logger = LoggerFactory.getLogger(ConsecDayPayBandController.class);

	@Autowired
	private ConsecDayPayBandService consecDayPayBandService;

	/**
	 * To get the ConsecDayPayBand combo list for ConsecDayPayBand page (admin's
	 * rules section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/consecDayPayBandController/getConsecDayPayBandComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<ConsecDayPayBandComboDto> getConsecDayPayBandComboList() {
		logger.info("ConsecDayPayBandController -> getConsecDayPayBandComboList");
		List<ConsecDayPayBandComboDto> consecDayPayBandComboDtos = this.consecDayPayBandService.getConsecDayPayBandComboList();
		return consecDayPayBandComboDtos;
	}

	/**
	 * get all Consec Day Pay Band list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/consecDayPayBandController/getConsecDayPayBandList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getConsecDayPayBandList() {
		try {
			logger.info("ConsecDayPayBandController -> getConsecDayPayBandList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Consec Day Pay Band
	 * 
	 */
	@RequestMapping(value = "/consecDayPayBandController/saveOrUpdateConsecDayPayBand", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateConsecDayPayBand(@RequestBody Object object) {
		try {
			logger.info("ConsecDayPayBandController -> saveOrUpdateConsecDayPayBand");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	public void setConsecDayPayBandService(ConsecDayPayBandService consecDayPayBandService) {
		this.consecDayPayBandService = consecDayPayBandService;
	}

}
