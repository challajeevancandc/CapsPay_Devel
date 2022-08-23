package com.capspay.controller.common;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.common.VendorDto;
import com.capspay.service.common.VendorService;

@RestController
public class VendorController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(VendorController.class);
	
	@Autowired
	VendorService vendorService;
	
	@RequestMapping(value = "/vendorController/getVendorList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<VendorDto> getVendorList(String vendorName, String vendorNumber, Integer eorId) throws Exception {
		logger.info("VendorController -> getVendorList");
		vendorName = escapeHtml(vendorName);
		vendorNumber = escapeHtml(vendorNumber);
		vendorName = unescapeHtml(vendorName);
		return vendorService.getVendorList(vendorName, vendorNumber, eorId);
	}

	public void setVendorService(VendorService vendorService) {
		this.vendorService = vendorService;
	}
	
}
