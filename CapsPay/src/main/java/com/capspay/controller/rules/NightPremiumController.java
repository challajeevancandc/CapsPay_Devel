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

import com.capspay.dto.combo.NightPremiumComboDto;
import com.capspay.dto.rules.NightPremiumDto;
import com.capspay.service.rules.NightPremiumService;

/**
 * Rules - NightPremium Controller
 * 
 * @author svangara
 * 
 */
@RestController
public class NightPremiumController {
	private static final Logger logger = LoggerFactory
			.getLogger(NightPremiumController.class);

	@Autowired
	private NightPremiumService nightPremiumService;

	/**
	 * get all NightPremium list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/nightPremiumController/getNightPremiumList", method = RequestMethod.GET)
	@ResponseBody
	public List<NightPremiumDto> getNightPremiumList() {
		logger.info("NightPremiumController -> getNightPremiumList");
		List<NightPremiumDto> nightPremiumDtos = nightPremiumService
				.getNightPremiumList();
		return nightPremiumDtos;
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * hg_night_premium(NightPremium) table data
	 * 
	 */
	@RequestMapping(value = "/nightPremiumController/saveOrUpdateNightPremium", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	NightPremiumDto saveOrUpdateNightPremium(
			@RequestBody NightPremiumDto nightPremiumDto) {
		try {
			logger.info("NightPremiumController -> saveOrUpdateNightPremium");
			nightPremiumDto = this.nightPremiumService
					.saveOrUpdateNightPremium(nightPremiumDto);
			nightPremiumDto.setSuccess(true);
			return nightPremiumDto;
		} catch (Exception e) {
			e.printStackTrace();
			return nightPremiumDto;
		}
	}
	
	/**
	 * To get the NightPremium combo list for NightPremium page (admin's rules
	 * section)
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/nightPremiumController/getNightPremiumComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<NightPremiumComboDto> getNightPremiumComboList() {
		logger.info("NightPremiumController -> getNightPremiumComboList");
		List<NightPremiumComboDto> nightPremiumComboDtos = this.nightPremiumService
				.getNightPremiumComboList();
		return nightPremiumComboDtos;
	}

	public void setNightPremiumService(NightPremiumService nightPremiumService) {
		this.nightPremiumService = nightPremiumService;
	}

}
