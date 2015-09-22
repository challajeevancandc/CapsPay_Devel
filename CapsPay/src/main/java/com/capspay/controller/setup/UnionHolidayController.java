package com.capspay.controller.setup;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * Union Holiday Controller
 * @author svangara
 *
 */

@RestController
public class UnionHolidayController {
	private static final Logger logger = LoggerFactory.getLogger(UnionHolidayController.class);
	
	/**
	 * get all Union Holiday list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/unionHolidayController/getUnionHolidayList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getUnionHolidayList() {
		try {
			logger.info("UnionHolidayController -> getUnionHolidayList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Union Holiday
	 * 
	 */
	@RequestMapping(value = "/unionHolidayController/saveOrUpdateUnionHoliday", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateUnionHoliday(@RequestBody Object object) {
		try {
			logger.info("UnionHolidayController -> saveOrUpdateUnionHoliday");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
