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
import com.capspay.dto.rules.NightPremiumDetailDto;
import com.capspay.service.rules.NightPremiumDetailService;

/**
 * Rules - NightPremium Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class NightPremiumDetailController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(NightPremiumDetailController.class);

	@Autowired
	private NightPremiumDetailService nightPremiumDetailService;

	/**
	 * get all NightPremiumDetail list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/nightPremiumDetailController/getNightPremiumDetailList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<NightPremiumDetailDto> getNightPremiumDetailList(Integer nightPremiumId) throws Exception {
		logger.info("NightPremiumDetailController -> getNightPremiumDetailList");
		List<NightPremiumDetailDto> nightPremiumDetailDtos = nightPremiumDetailService.getNightPremiumDetailList(nightPremiumId);
		return nightPremiumDetailDtos;
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * hg_night_premium_detail(NightPremiumDetail) table data
	 * 
	 */
	@RequestMapping(value = "/nightPremiumDetailController/saveOrUpdateNightPremiumDetail", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	NightPremiumDetailDto saveOrUpdateNightPremiumDetail(@RequestBody NightPremiumDetailDto nightPremiumDetailDto) throws Exception {
		logger.info("NightPremiumDetailController -> saveOrUpdateNightPremiumDetail");
		nightPremiumDetailDto = encodeClass(NightPremiumDetailDto.class, nightPremiumDetailDto);
		nightPremiumDetailDto = this.nightPremiumDetailService.saveOrUpdateNightPremiumDetail(nightPremiumDetailDto);
		return nightPremiumDetailDto;
	}

	public void setNightPremiumDetailService(NightPremiumDetailService nightPremiumDetailService) {
		this.nightPremiumDetailService = nightPremiumDetailService;
	}

}
