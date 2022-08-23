package com.capspay.controller.setup;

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
import com.capspay.dto.combo.WcCodeComboDto;
import com.capspay.dto.setup.WcCodeDto;
import com.capspay.service.setup.WcCodeService;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class WcCodeController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(WcCodeController.class);

	@Autowired
	private WcCodeService wcCodeService;

	@RequestMapping(value = "/wcCodeController/getWcCodeList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<WcCodeDto> getWcCodeList() throws Exception {
		logger.info("WcCodeController -> getWcCodeList");
		List<WcCodeDto> wcCodeDtos = wcCodeService.getWcCodeList();
		return wcCodeDtos;
	}

	@RequestMapping(value = "/wcCodeController/saveOrUpdateWcCode", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	WcCodeDto saveOrUpdateWcCode(@RequestBody WcCodeDto wcCodeDto) throws Exception {
		logger.info("WcCodeController -> saveOrUpdateWcCode");
		try {
			wcCodeDto = encodeClass(WcCodeDto.class, wcCodeDto);
			wcCodeDto = this.wcCodeService.saveOrUpdateWcCode(wcCodeDto);
			wcCodeDto.setSuccess(true);
			return wcCodeDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/wcCodeController/getWcCodeComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<WcCodeComboDto> getWcCodeComboList(String filterParam) throws Exception {
		logger.info("WcCodeController -> getWcCodeComboList");
		filterParam = escapeHtml(filterParam);
		List<WcCodeComboDto> wcCodeComboDtoList = this.wcCodeService.getWcCodeComboList(filterParam);
		return wcCodeComboDtoList;
	}

	public void setWcCodeService(WcCodeService wcCodeService) {
		this.wcCodeService = wcCodeService;
	}

}
