package com.capspayintegration.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RestController;

import com.capspayintegration.service.UpdatePSDCodesService;

@RestController
public class UpdatePSDCodesController {

	@Autowired
	private UpdatePSDCodesService updatePSDCodesService;

	@RequestMapping(value = "/updatePSDCodesController/updatePSDCodesAndRates", method = RequestMethod.GET)
	public String updatePSDCodesAndRates() throws Exception {
		return updatePSDCodesService.updatePSDCodesAndRates();
	}
}
