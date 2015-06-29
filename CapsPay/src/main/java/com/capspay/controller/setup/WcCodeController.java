package com.capspay.controller.setup;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.setup.WcCodeDto;
import com.capspay.service.setup.WcCodeService;

/**
 * This controller is used to perform CRUD operation on cf_wc_code(setup WcCode)
 * table.
 * 
 * @author svangara
 * 
 */

@RestController
public class WcCodeController {

	private static final Logger logger = LoggerFactory
			.getLogger(ContractController.class);

	@Autowired
	private WcCodeService wcCodeService;

	/**
	 * get all WcCode list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/wcCodeController/getWcCodeList", method = RequestMethod.GET)
	@ResponseBody
	public List<WcCodeDto> getWcCodeList() {
		logger.info("wcCodeController -> getWcCodeList");
		List<WcCodeDto> wcCodeDtos = wcCodeService.getWcCodeList();
		return wcCodeDtos;
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * cf_wc_code(WcCode) table data
	 * 
	 */
	@RequestMapping(value = "/wcCodeController/saveOrUpdateWcCode", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody WcCodeDto saveOrUpdateWcCode(@ModelAttribute WcCodeDto wcCodeDto) {
		try {
			logger.info("wcCodeController -> saveOrUpdateWcCode");
			wcCodeDto = this.wcCodeService.saveOrUpdateWcCode(wcCodeDto);
			wcCodeDto.setSuccess(true);
			return wcCodeDto;
		} catch (Exception e) {
			return wcCodeDto;
		}
	}

	public void setWcCodeService(WcCodeService wcCodeService) {
		this.wcCodeService = wcCodeService;
	}

}
