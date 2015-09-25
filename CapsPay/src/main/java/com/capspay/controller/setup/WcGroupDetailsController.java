package com.capspay.controller.setup;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.setup.WcGroupDetailDto;
import com.capspay.service.setup.WcGroupDetailService;



/**
 * Wc Group Details Controller
 * @author svangara
 *
 */

@RestController
public class WcGroupDetailsController {
	private static final Logger logger = LoggerFactory.getLogger(WcGroupDetailsController.class);
	
	@Autowired
	private WcGroupDetailService wcGroupDetailService;
	
	/**
	 * get all Wc Group Details list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/wcGroupDetailsController/getWcGroupDetailList", method = RequestMethod.GET)
	public @ResponseBody
	List<WcGroupDetailDto> getWcGroupDetailList(Long wcGroupId, String state) {
		List<WcGroupDetailDto> wcGroupDetailDtoList = new ArrayList<WcGroupDetailDto>();
		try {
			logger.info("WcGroupDetailController -> getWcGroupDetailList");
			wcGroupDetailDtoList = wcGroupDetailService.getWcGroupDetailList(wcGroupId, state);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return wcGroupDetailDtoList;
	}
	
	/**
	 * For adding/Updating/Deleting Wc Group Details
	 * 
	 */
	@RequestMapping(value = "/wcGroupDetailsController/saveOrUpateWcGroupDetail", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	WcGroupDetailDto saveOrUpateWcGroupDetail(@RequestBody WcGroupDetailDto wcGroupDetailDto) {
		try {
			logger.info("WcGroupDetailController -> saveOrUpateWcGroupDetail");
			wcGroupDetailDto = this.wcGroupDetailService.saveOrUpateWcGroupDetail(wcGroupDetailDto);
			return wcGroupDetailDto;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return wcGroupDetailDto;
	}

	public void setWcGroupDetailService(WcGroupDetailService wcGroupDetailService) {
		this.wcGroupDetailService = wcGroupDetailService;
	}
	
}
