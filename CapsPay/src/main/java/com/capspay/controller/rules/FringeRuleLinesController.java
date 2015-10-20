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
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.FringeRuleLineDetailDto;
import com.capspay.dto.rules.FringeRuleLineDto;
import com.capspay.dto.rules.VendorDto;
import com.capspay.service.rules.FringeRuleLineService;

@RestController
public class FringeRuleLinesController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(FringeRuleLinesController.class);
	
	@Autowired
	FringeRuleLineService fringeRuleLineService;
	
	@RequestMapping(value = "/fringeRuleLinesController/getFringeRuleLineList", method = RequestMethod.GET)
	public @ResponseBody
	List<FringeRuleLineDto> getFringeRuleLineList(final Long fringeRuleId) throws Exception {
		logger.info("FringeRuleLinesController -> getFringeRuleLineList");
		return fringeRuleLineService.getFringeRuleLineList(fringeRuleId);
	}
	
	@RequestMapping(value = "/fringeRuleLinesController/getFringeRuleLineDetails", method = RequestMethod.GET)
	public @ResponseBody
	FringeRuleLineDetailDto getFringeRuleLineDetails(final Long fringeLineId, final String effectiveDate) throws Exception {
		logger.info("FringeRuleLinesController -> getFringeRuleLineDetails");
		return fringeRuleLineService.getFringeRuleLineDetails(fringeLineId, effectiveDate);
	}
	
	@RequestMapping(value = "/fringeRuleLinesController/getOtRuleEffectiveDateList", method = RequestMethod.GET)
	public @ResponseBody
	List<RulesEffectiveDateComboDto> getOtRuleEffectiveDateList(Long fringeLineId) throws Exception {
		logger.info("FringeRuleLinesController -> getOtRuleEffectiveDateList");
		return fringeRuleLineService.getOtRuleEffectiveDateList(fringeLineId);
	}
	
	@RequestMapping(value = "/fringeRuleLinesController/saveOrUpdateFringeRuleLines", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	FringeRuleLineDto saveOrUpdateFringeRuleLines(@RequestBody FringeRuleLineDto fringeRuleLineDto) throws Exception {
		logger.info("FringeRuleLinesController -> saveOrUpdateFringeRuleLines");
		return fringeRuleLineService.saveOrUpdateFringeRuleLine(fringeRuleLineDto);
	}
	
	@RequestMapping(value = "/fringeRuleLinesController/getVendorList", method = RequestMethod.GET)
	public @ResponseBody
	List<VendorDto> getVendorList(String vendorName, String vendorNumber, Long eorId) throws Exception {
		logger.info("FringeRuleLinesController -> getVendorList");
		return fringeRuleLineService.getVendorList(vendorName, vendorNumber, eorId);
	}
	
}
