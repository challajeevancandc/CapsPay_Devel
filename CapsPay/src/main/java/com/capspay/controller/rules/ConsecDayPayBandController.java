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
import com.capspay.dto.combo.ConsecDayPayBandComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ConsecDayPayBandDetailDto;
import com.capspay.dto.rules.ConsecDayPayBandDto;
import com.capspay.service.rules.ConsecDayPayBandService;

/**
 * Rules - ConsecDayPayBand Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class ConsecDayPayBandController extends ErrorHandlingController {
	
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

	@RequestMapping(value = "/consecDayPayBandController/getConsecDayPayBandComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ConsecDayPayBandComboDto> getConsecDayPayBandComboList() throws Exception {
		logger.info("ConsecDayPayBandController -> getConsecDayPayBandComboList");
		List<ConsecDayPayBandComboDto> consecDayPayBandComboDtos = this.consecDayPayBandService.getConsecDayPayBandComboList();
		return consecDayPayBandComboDtos;
	}

	/**
	 * get all Consec Day Pay Band list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/consecDayPayBandController/getConsecDayPayBandList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ConsecDayPayBandDto> getConsecDayPayBandList() throws Exception {
		logger.info("ConsecDayPayBandController -> getConsecDayPayBandList");
		return consecDayPayBandService.getConsecDayPayBandList();
	}
	
	/**
	 * Get effective date list
	 * @param consecutiveDayRuleId
	 * @return
	 * @throws Exception 
	 */
	@RequestMapping(value = "/consecDayPayBandController/getConsecDayPayBandEfectiveDateComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<RulesEffectiveDateComboDto> getConsecDayPayBandEfectiveDateComboList(final Integer consecutiveDayPayBandId) throws Exception {
		logger.info("ConsecDayPayBandController -> getConsecDayPayBandEfectiveDateComboList");
		List<RulesEffectiveDateComboDto> consecDayRuleEffectiveDateList = this.consecDayPayBandService.getConsecDayPayBandRuleEfectiveDateList(consecutiveDayPayBandId);
		return consecDayRuleEffectiveDateList;
	}
	
	/**
	 * Get consecutive day pay band rule detail
	 * 
	 */
	
	@RequestMapping(value = "/consecDayPayBandController/getConsecDayPayBandDetailList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ConsecDayPayBandDetailDto> getConsecDayPayBandDetailList(final Integer consecutiveDayPayBandId, String effectiveDate) throws Exception {
		logger.info("ConsecDayPayBandController -> getConsecDayPayBandDetailList");
		effectiveDate = escapeHtml(effectiveDate);
		return this.consecDayPayBandService.getConsecDayPayBandDetailList(consecutiveDayPayBandId, effectiveDate);
	}
	/**
	 * For adding/Updating/Deleting Consec Day Pay Band
	 * 
	 */
	@RequestMapping(value = "/consecDayPayBandController/saveOrUpdateConsecDayPayBand", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ConsecDayPayBandDto saveOrUpdateConsecDayPayBand(@RequestBody ConsecDayPayBandDto consecDayPayBandDto) throws Exception {
		logger.info("ConsecDayPayBandController -> saveOrUpdateConsecDayPayBand");
		consecDayPayBandDto = encodeClass(ConsecDayPayBandDto.class, consecDayPayBandDto);
		return consecDayPayBandService.saveOrUpdateConsecDayPayBand(consecDayPayBandDto);
	}
	
	public void setConsecDayPayBandService(ConsecDayPayBandService consecDayPayBandService) {
		this.consecDayPayBandService = consecDayPayBandService;
	}

}
