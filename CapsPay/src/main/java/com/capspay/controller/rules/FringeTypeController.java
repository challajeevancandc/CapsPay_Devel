package com.capspay.controller.rules;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.combo.FringeTypeComboDto;
import com.capspay.service.rules.FringeTypeService;

/**
 * Rules - Fringe Type Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class FringeTypeController {
	private static final Logger logger = LoggerFactory
			.getLogger(FringeTypeController.class);

	@Autowired
	private FringeTypeService fringeTypeService;

	/**
	 * To get the FringeType combo list for FringeType page (admin's rules
	 * section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/fringeTypeController/getFringeTypeComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<FringeTypeComboDto> getFringeTypeComboList() {
		logger.info("FringeTypeController -> getFringeTypeComboList");
		List<FringeTypeComboDto> fringeTypeComboDtos = this.fringeTypeService
				.getFringeTypeComboList();
		return fringeTypeComboDtos;
	}

	public void setFringeTypeService(FringeTypeService fringeTypeService) {
		this.fringeTypeService = fringeTypeService;
	}

}
