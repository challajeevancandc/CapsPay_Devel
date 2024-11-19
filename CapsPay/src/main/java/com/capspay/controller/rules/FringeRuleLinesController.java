package com.capspay.controller.rules;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.FringeLineDetailWelfareDaysDto;
import com.capspay.dto.rules.FringeRuleLineDetailDto;
import com.capspay.dto.rules.FringeRuleLineDto;
import com.capspay.service.rules.FringeRuleLineService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
public class FringeRuleLinesController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(FringeRuleLinesController.class);
	
	@Autowired
	FringeRuleLineService fringeRuleLineService;
	
	@RequestMapping(value = "/fringeRuleLinesController/getFringeRuleLineList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	List<FringeRuleLineDto> getFringeRuleLineList(final Integer fringeRuleId) throws Exception {
		logger.info("FringeRuleLinesController -> getFringeRuleLineList fringeRuleId :"+fringeRuleId);
		return fringeRuleLineService.getFringeRuleLineList(fringeRuleId);
	}
	
	@RequestMapping(value = "/fringeRuleLinesController/getFringeRuleLineDetails", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	FringeRuleLineDetailDto getFringeRuleLineDetails(final Integer fringeLineId, String effectiveDate) throws Exception {
		logger.info("FringeRuleLinesController -> getFringeRuleLineDetails fringeLineId :"+fringeLineId);
		effectiveDate = escapeHtml(effectiveDate);
		return fringeRuleLineService.getFringeRuleLineDetails(fringeLineId, effectiveDate);
	}
	
	@RequestMapping(value = "/fringeRuleLinesController/getOtRuleEffectiveDateList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<RulesEffectiveDateComboDto> getOtRuleEffectiveDateList(Integer fringeLineId) throws Exception {
		logger.info("FringeRuleLinesController -> getOtRuleEffectiveDateList fringeLineId :"+fringeLineId);
		return fringeRuleLineService.getOtRuleEffectiveDateList(fringeLineId);
	}
	
	@RequestMapping(value = "/fringeRuleLinesController/saveOrUpdateFringeRuleLines", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	FringeRuleLineDto saveOrUpdateFringeRuleLines(@RequestBody FringeRuleLineDto fringeRuleLineDto) throws Exception {
		logger.info("FringeRuleLinesController -> saveOrUpdateFringeRuleLines  with fringeLineDetailId :"+fringeRuleLineDto.getFringeLineDetailId()+" and fringeRuleId :"+fringeRuleLineDto.getFringeRuleId());
		fringeRuleLineDto = encodeClass(FringeRuleLineDto.class, fringeRuleLineDto);
		return fringeRuleLineService.saveOrUpdateFringeRuleLine(fringeRuleLineDto);
	}

	public void setFringeRuleLineService(FringeRuleLineService fringeRuleLineService) {
		this.fringeRuleLineService = fringeRuleLineService;
	}
	@RequestMapping(value = "/fringeRuleLinesController/getFringeLineDetailWelfareDays",method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<FringeLineDetailWelfareDaysDto> getFringeLineDetailWelfareDays(Integer fringeLineDetailId) throws Exception {
		logger.info("FringeRuleLinesController -> getFringeLineDetailWelfareDays fringeLineDetailId : "+fringeLineDetailId);
		return fringeRuleLineService.getFringeLineDetailWelfareDays(fringeLineDetailId);
	}
	@RequestMapping(value = "/fringeRuleLinesController/saveOrUpdateWelfareDays",method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	FringeRuleLineDetailDto saveOrUpdateWelfareDays(FringeRuleLineDetailDto fringeRuleLineDetailDto) throws Exception {
		logger.info("FringeRuleLinesController -> getFringeLineDetailWelfareDays fringeLineDetailId : "+fringeRuleLineDetailDto.getFringeLineDetailId());
		return fringeRuleLineService.saveOrUpdateWelfareDays(fringeRuleLineDetailDto);
	}
		
}
