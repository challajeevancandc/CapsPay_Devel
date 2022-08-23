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
import com.capspay.dto.system.SystemPrinterDto;
import com.capspay.service.system.SystemPrinterService;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class SystemPrinterController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(SystemPrinterController.class);

	@Autowired
	private SystemPrinterService systemPrinterService;

	@RequestMapping(value = "/systemPrinterController/getSystemPrinterList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<SystemPrinterDto> getAllSystemPrintersList() throws Exception {
		logger.info("SystemPrinterController -> getAllSystemPrintersList");
		List<SystemPrinterDto> systemPrinterDto = new ArrayList<SystemPrinterDto>();
		try {
			systemPrinterDto = systemPrinterService.getAllSystemPrintersList();
		} catch (Exception e) {
			throw e;
		}
		return systemPrinterDto;
	}

	@RequestMapping(value = "/systemPrinterController/saveOrUpdateSystemPrinter", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	SystemPrinterDto saveOrUpateSystemPrinters(@RequestBody SystemPrinterDto systemPrinterDto) throws Exception {
		logger.info("SystemPrinterController -> saveOrUpdateSystemPrinter");
		try {
			systemPrinterDto = encodeClass(SystemPrinterDto.class, systemPrinterDto);
			systemPrinterDto = this.systemPrinterService.saveOrUpateSystemPrinters(systemPrinterDto);
			return systemPrinterDto;
		} catch (Exception e) {
			throw e;
		}

	}

	@RequestMapping(value = "/systemPrinterController/getCheckPrinterList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<SystemPrinterDto> getCheckPrinterList(int officeId, String printerType) throws Exception {
		logger.info("SystemPrinterController -> getCheckPrinterList");
		List<SystemPrinterDto> checkPrinterList = null;
		try {
			checkPrinterList = systemPrinterService.getCheckPrinterList(officeId, printerType);
		} catch (Exception e) {
			throw e;
		}
		return checkPrinterList;
	}

}
