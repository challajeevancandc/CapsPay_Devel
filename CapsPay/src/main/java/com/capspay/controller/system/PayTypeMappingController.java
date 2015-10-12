package com.capspay.controller.system;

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

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.system.PayTypeMappingDto;
import com.capspay.service.system.PayTypeMappingService;



/**
 * PayType Mapping Controller
 * @author svangara
 *
 */

@RestController
public class PayTypeMappingController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(PayTypeMappingController.class);
	

	@Autowired
	private PayTypeMappingService payTypeMappingService;
	
	/**
	 * get all PayType Mapping list of system section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/payTypeMappingController/getPayTypeMappingList", method = RequestMethod.GET)
	public @ResponseBody
	List<PayTypeMappingDto> getPayTypeMappingList() throws Exception {
		logger.info("PayTypeMappingController -> getPayTypeMappingList");
		List<PayTypeMappingDto> payTypeMappingDto = new ArrayList<PayTypeMappingDto>();
		try {
			payTypeMappingDto = payTypeMappingService.getPayTypeMappingList();
		} catch (Exception e) {
			throw e;
		}
		return payTypeMappingDto;
	}
	
	/**
	 * For adding/Updating/Deleting PayType Mapping
	 * 
	 */
	@RequestMapping(value = "/payTypeMappingController/saveOrUpdatePayTypeMapping", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	PayTypeMappingDto saveOrUpdatePayTypeMapping(@RequestBody PayTypeMappingDto payTypeMappingDto) throws Exception {
		try {
			logger.info("PayTypeMappingController -> saveOrUpdatePayTypeMapping");
			payTypeMappingDto = this.payTypeMappingService.saveOrUpdatePayTypeMapping(payTypeMappingDto);
			
		} catch (Exception e) {
			throw e;
		}
		return payTypeMappingDto;
	}
}
