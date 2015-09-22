package com.capspay.controller.rules;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.combo.ChangeOfDayComboDto;
import com.capspay.dto.rules.ChangeOfDayDto;
import com.capspay.service.rules.ChangeOfDayService;

/**
 * Rules - ChangeOfDay Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class ChangeOfDayController {
	private static final Logger logger = LoggerFactory.getLogger(ChangeOfDayController.class);

	@Autowired
	private ChangeOfDayService changeOfDayService;

	/**
	 * To get the ChangeOfDay combo list for ChangeOfDay page (admin's rules
	 * section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/changeOfDayController/getChangeOfDayComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<ChangeOfDayComboDto> getChangeOfDayComboList() {
		logger.info("ChangeOfDayController -> getChangeOfDayComboList");
		List<ChangeOfDayComboDto> changeOfDayComboDtos = this.changeOfDayService.getChangeOfDayComboList();
		return changeOfDayComboDtos;
	}
	
	
	@RequestMapping(value = "/changeOfDayController/getChangeOfDayList", method = RequestMethod.GET)
	public @ResponseBody
	List<ChangeOfDayDto> getChangeOfDayList() {
		logger.info("ChangeOfDayController -> getChangeOfDayList");
		List<ChangeOfDayDto> changeOfDayDtoList = this.changeOfDayService.getChangeOfDayList();
		return changeOfDayDtoList;
	}
	
	@RequestMapping(value = "/changeOfDayController/saveOrUpdateChangeOfDayRule", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ChangeOfDayDto saveOrUpdateChangeOfDay(ChangeOfDayDto changeOfDayDto) {
		logger.info("ChangeOfDayController -> saveOrUpdateChangeOfDay");
		changeOfDayDto = this.changeOfDayService.saveOrUpdateChangeOfDay(changeOfDayDto);
		return changeOfDayDto;
		
	}
	
	public void setChangeOfDayService(ChangeOfDayService changeOfDayService) {
		this.changeOfDayService = changeOfDayService;
	}

}
