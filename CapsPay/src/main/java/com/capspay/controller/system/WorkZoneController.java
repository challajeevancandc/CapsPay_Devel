package com.capspay.controller.system;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * Work Zone Controller
 * @author svangara
 *
 */

@RestController
public class WorkZoneController {
	private static final Logger logger = LoggerFactory.getLogger(WorkZoneController.class);
	
	/**
	 * get all Work Zone list of system section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/workZoneController/getWorkZoneList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getWorkZoneList(@RequestParam Long contractType) {
		try {
			logger.info("WorkZoneController -> getWorkZoneList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Work Zone
	 * 
	 */
	@RequestMapping(value = "/workZoneController/saveOrUpdateWorkZone", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateWorkZone(@RequestBody Object object) {
		try {
			logger.info("WorkZoneController -> saveOrUpdateWorkZone");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
