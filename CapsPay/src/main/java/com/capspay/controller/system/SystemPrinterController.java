package com.capspay.controller.system;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * System Printer Controller
 * @author svangara
 *
 */

@RestController
public class SystemPrinterController {
	private static final Logger logger = LoggerFactory.getLogger(SystemPrinterController.class);
	
	/**
	 * get all System Printer list of system section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/systemPrinterController/getSystemPrinterList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getSystemPrinterList() {
		try {
			logger.info("SystemPrinterController -> getSystemPrinterList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting System Printer
	 * 
	 */
	@RequestMapping(value = "/systemPrinterController/saveOrUpdateSystemPrinter", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateSystemPrinter(@RequestBody Object object) {
		try {
			logger.info("SystemPrinterController -> saveOrUpdateSystemPrinter");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
