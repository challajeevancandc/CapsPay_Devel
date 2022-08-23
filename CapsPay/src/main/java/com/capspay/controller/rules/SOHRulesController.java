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
import com.capspay.dto.rules.SOHRulesHeaderDto;
import com.capspay.dto.rules.SOHRulesDto;
import com.capspay.service.rules.SOHRulesService;
import com.capspay.utils.ApplicationConstants;

/**
 * Rules - SOHRules Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class SOHRulesController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(SOHRulesController.class);

	@Autowired
	private SOHRulesService sohRulesService;
	
	/**
	 * get all SOH Rules list of Rules section(admin)
	 * 
	 * @return
	 * @throws Exception 
	 */
	@RequestMapping(value = "/sohRulesController/getSOHRuleList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<SOHRulesDto> getSOHRuleList() throws Exception {
		logger.info("SOHRulesController -> getSOHRuleList");
		return this.sohRulesService.getSOHRuleList();
	}
	
	@RequestMapping(value = "/sohRulesController/getSOHRuleEfectiveDateComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<RulesEffectiveDateComboDto> getSOHRuleEfectiveDateComboList(final Integer sohRuleId) throws Exception {
		logger.info("SOHRulesController -> getSOHRuleEfectiveDateComboList");
		List<RulesEffectiveDateComboDto> SOHRuleEffectiveDateList = this.sohRulesService.getSOHRuleEfectiveDateList(sohRuleId);
		return SOHRuleEffectiveDateList;
	}
	
	/**
	 * Get SOH rules Header
	 * 
	 */	
	@RequestMapping(value = "/sohRulesController/getSOHRuleHeaderList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<SOHRulesHeaderDto> getSOHRuleHeaderList(final Integer sohRuleId, String effectiveDate) throws Exception {
		logger.info("SOHRulesController -> getSOHRuleHeaderList");
		effectiveDate = escapeHtml(effectiveDate);
		return this.sohRulesService.getSOHRuleHeaderList(sohRuleId, effectiveDate);
	}
	
	/**
	 * For adding/Updating/Deleting SOH Rules
	 * @throws Exception 
	 * 
	 */
	@RequestMapping(value = "/sohRulesController/saveOrUpdateSOHRule", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	SOHRulesDto saveOrUpdateSOHRule(@RequestBody SOHRulesDto sohRulesDto) throws Exception {
		logger.info("SOHRulesController -> saveOrUpdateSOHRule");
		try {
			sohRulesDto = encodeClass(SOHRulesDto.class, sohRulesDto);
			if (sohRulesDto.getDeleted() != null && sohRulesDto.getDeleted() == 1) {
				String sohInUse = sohRulesService.checkSOHInUse(sohRulesDto.getSohRuleId());
				if (sohInUse.length() > 0) {
					throw new Exception("Cannot delete SOH Rule - it is used in timecards");
				} 
			} else {
				String sohRule = sohRulesService.checkDuplicateSOH(sohRulesDto.getSohRuleId(), sohRulesDto.getSohRulesHeaderDto().getLocationId());
				if (sohRule.length() > 0) {
					throw new Exception("Cannot save SOH Rule - There is an existing SOH rule " + sohRule + " with same location");
				}
				String minimumWageLocationStatus = sohRulesService.checkLocationExistInStateMinWage(sohRulesDto.getSohRulesHeaderDto().getWorkState());
				if(minimumWageLocationStatus == null) {
					sohRulesDto.setMessage(ApplicationConstants.SOH_VALIDATION_IF_MIN_WAGE_NOTAVAILABLE);
				}
			}
			
		
			sohRulesDto = sohRulesService.saveOrUpdateSOHRules(sohRulesDto);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return sohRulesDto;
	}

	@RequestMapping(value = "/sohRulesController/getSOHRulesComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<SOHRulesDto> getSOHRulesComboList() throws Exception {
		logger.info("SOHRulesController -> getSOHRulesComboList");
		return this.sohRulesService.getSOHRulesComboList();
	}
	
	public void setSohRulesService(SOHRulesService sohRulesService) {
		this.sohRulesService = sohRulesService;
	}

}