package com.capspay.controller.rules;

import java.util.ArrayList;
import java.util.List;

import org.apache.commons.lang.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;
import com.capspay.dao.common.CommonDao;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.FringeRuleComboDto;
import com.capspay.dto.rules.FringeRuleDto;
import com.capspay.dto.rules.FringeRuleLineDetailDto;
import com.capspay.dto.rules.FringeRuleLineDto;
import com.capspay.service.rules.FringeRuleLineService;
import com.capspay.service.rules.FringeRuleService;

/**
 * Rules - Fringe Rule Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class FringeRuleController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(FringeRuleController.class);

	@Autowired
	private FringeRuleService fringeRuleService;
	
	@Autowired
	FringeRuleLineService fringeRuleLineService;
	@Autowired
	CommonDao CommonDao;

	/**
	 * get all FringeRule list of setup section
	 * 
	 * @return
	 * @throws Exception 
	 */
	@RequestMapping(value = "/fringeRuleController/getFringeRuleList", method = RequestMethod.GET, headers = "Accept=application/json")
	@ResponseBody
	public List<FringeRuleDto> getFringeRuleList() throws Exception {
		logger.info("FringeRuleController -> getFringeRuleList");
		List<FringeRuleDto> fringeRuleDtos = fringeRuleService.getFringeRuleList();
		return fringeRuleDtos;
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * fr_fringe_rule(FringeRule) table data
	 * @throws Exception 
	 * 
	 */
	@RequestMapping(value = "/fringeRuleController/saveOrUpdateFringeRule", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	FringeRuleDto saveOrUpdateFringeRule(@RequestBody FringeRuleDto fringeRuleDto) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		List<FringeRuleLineDto> fringeRuleLineList = new ArrayList<FringeRuleLineDto>();
		try{
		logger.info("FringeRuleController -> saveOrUpdateFringeRule fringeRuleId "+fringeRuleDto.getFringeRuleId());
		
		
		int isDuplicate = fringeRuleDto.getIsDuplicate();
		Integer originalFringeRuleId = fringeRuleDto.getOriginalFringeRuleId();
		fringeRuleDto = encodeClass(FringeRuleDto.class, fringeRuleDto);
				
		fringeRuleDto = fringeRuleService.saveOrUpdateFringeRule(fringeRuleDto);
		
		List<FringeRuleLineDetailDto> fringeRuleLineDetailList;
		List<FringeRuleLineDetailDto> duplicateFringeRuleLineDetailList;
		
		if (isDuplicate == 1) {
			// Duplicate fringe rule lines
			fringeRuleLineList = fringeRuleLineService.getFringeRuleLines(originalFringeRuleId);
			
			if (fringeRuleLineList != null && !fringeRuleLineList.isEmpty()) {
				
				for (FringeRuleLineDto fringeRuleLineDto : fringeRuleLineList) {
					
					fringeRuleLineDetailList = new ArrayList<FringeRuleLineDetailDto>();
					duplicateFringeRuleLineDetailList = new ArrayList<FringeRuleLineDetailDto>();
					
					fringeRuleLineDetailList = fringeRuleLineService.getFringeRuleLineDetailList(fringeRuleLineDto.getFringeLineId());
					
					fringeRuleLineDto.setFringeRuleId(fringeRuleDto.getFringeRuleId());
					fringeRuleLineDto.setFringeLineId(null);
					fringeRuleLineDto.setUpdateUser(fringeRuleDto.getUpdateUser());
					
					for (FringeRuleLineDetailDto fringeRuleLineDetailDto : fringeRuleLineDetailList) {
						fringeRuleLineDetailDto.setFringeLineDetailId(null);
						fringeRuleLineDetailDto.setUpdateCount(0);
						fringeRuleLineDetailDto.setFringeLineId(null);
						duplicateFringeRuleLineDetailList.add(fringeRuleLineDetailDto);
					}
					
					fringeRuleLineDto.setFringeRuleLineDetailDto(duplicateFringeRuleLineDetailList);
					fringeRuleLineService.saveOrUpdateFringeRuleLine(fringeRuleLineDto);
				}
			}
		}
		
		fringeRuleDto.setSuccess(true);
		return fringeRuleDto;

		}catch(Exception e){
		CommonDao.saveAPILog(methodName,"Exception", "Exception Message : "+ ExceptionUtils.getStackTrace(e),"");
		throw e;
		}
		
	}

	/**
	 * To get the FringeRule combo list for FringeRule page (admin's rules
	 * section)
	 * 
	 * @author svangara
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/fringeRuleController/getFringeRuleComboList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	List<FringeRuleComboDto> getFringeRuleComboList() throws Exception {
		logger.info("FringeRuleController -> getFringeRuleComboList");
		List<FringeRuleComboDto> fringeRuleComboDtos = this.fringeRuleService.getFringeRuleComboList();
		return fringeRuleComboDtos;
	}

	public void setFringeRuleService(FringeRuleService fringeRuleService) {
		this.fringeRuleService = fringeRuleService;
	}

}
