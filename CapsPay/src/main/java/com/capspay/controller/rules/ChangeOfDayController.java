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

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.ChangeOfDayComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ChangeOfDayDto;
import com.capspay.dto.rules.ChangeOfDayRuleDetailDto;
import com.capspay.service.rules.ChangeOfDayService;

/**
 * Rules - ChangeOfDay Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class ChangeOfDayController extends ErrorHandlingController {
	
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

	@RequestMapping(value = "/changeOfDayController/getChangeOfDayComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ChangeOfDayComboDto> getChangeOfDayComboList() throws Exception {
		logger.info("ChangeOfDayController -> getChangeOfDayComboList");
		List<ChangeOfDayComboDto> changeOfDayComboDtos = this.changeOfDayService.getChangeOfDayComboList();
		return changeOfDayComboDtos;
	}
	
	/**
	 * Get effective date list
	 * @param changeOfDayRuleId
	 * @return
	 */
	@RequestMapping(value = "/changeOfDayController/getChangeOfDayEfectiveDateComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<RulesEffectiveDateComboDto> getChangeOfDayEfectiveDateComboList(final Integer changeOfDayRuleId) throws Exception {
		logger.info("ChangeOfDayController -> getChangeOfDayEfectiveDateComboList");
		List<RulesEffectiveDateComboDto> changeOfDayRuleDto = this.changeOfDayService.getChangeOfDayEffectiveDateList(changeOfDayRuleId);
		return changeOfDayRuleDto;
	}
	
	@RequestMapping(value = "/changeOfDayController/getChangeOfDayList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ChangeOfDayDto> getChangeOfDayList() throws Exception {
		logger.info("ChangeOfDayController -> getChangeOfDayList");
		List<ChangeOfDayDto> changeOfDayDtoList = this.changeOfDayService.getChangeOfDayList();
		return changeOfDayDtoList;
	}
	
	@RequestMapping(value = "/changeOfDayController/getChangeOfDayRulesDetailsList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ChangeOfDayRuleDetailDto> getChangeOfDayRulesDetailsList(final Integer changeOfDayRuleId, String effectiveDate) throws Exception {
		logger.info("ChangeOfDayController -> getChangeOfDayRulesDetailsList");
		effectiveDate = escapeHtml(effectiveDate);
		List<ChangeOfDayRuleDetailDto> changeOfDayRuleDetailDtoList = this.changeOfDayService.getChangeOfDayRuleDetailList(changeOfDayRuleId, effectiveDate);
		return changeOfDayRuleDetailDtoList;
	}
	
	@RequestMapping(value = "/changeOfDayController/saveOrUpdateChangeOfDay", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ChangeOfDayDto saveOrUpdateChangeOfDay(@RequestBody ChangeOfDayDto changeOfDayDto) throws Exception {
		logger.info("ChangeOfDayController -> saveOrUpdateChangeOfDay");
		changeOfDayDto = encodeClass(ChangeOfDayDto.class, changeOfDayDto);
		changeOfDayDto = this.changeOfDayService.saveOrUpdateChangeOfDay(changeOfDayDto);
		return changeOfDayDto;
	}
	
	public void setChangeOfDayService(ChangeOfDayService changeOfDayService) {
		this.changeOfDayService = changeOfDayService;
	}

}
