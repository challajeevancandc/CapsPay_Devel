package com.capspay.controller.rules;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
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
	private static final Logger logger = LoggerFactory
			.getLogger(ConsecDayPayBandController.class);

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
		List<ConsecDayPayBandComboDto> consecDayPayBandComboDtos = this.consecDayPayBandService
				.getConsecDayPayBandComboList();
		return consecDayPayBandComboDtos;
	}

	public void setConsecDayPayBandService(
			ConsecDayPayBandService consecDayPayBandService) {
		this.consecDayPayBandService = consecDayPayBandService;
	}

}
