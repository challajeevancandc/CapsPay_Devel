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

import com.capspay.dto.setup.UnionHolidayDto;
import com.capspay.service.setup.UnionHolidayService;

/**
 * Union Holiday Controller
 * @author svangara
 *
 */

@RestController
public class UnionHolidayController {
	
	private static final Logger logger = LoggerFactory.getLogger(UnionHolidayController.class);
	
	@Autowired
	UnionHolidayService unionHolidayService;
	
	/**
	 * get all Union Holiday list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/unionHolidayController/getUnionHolidayList", method = RequestMethod.GET)
	public @ResponseBody
	List<UnionHolidayDto> getUnionHolidayList(final Long contractId, final Long unionLocalId) {
		List<UnionHolidayDto> unionHolidayDtoList = new ArrayList<UnionHolidayDto>();
		try {
			logger.info("UnionHolidayController -> getUnionHolidayList");
			unionHolidayDtoList = unionHolidayService.getUnionHolidayList(contractId, unionLocalId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return unionHolidayDtoList;
	}
	
	/**
	 * For adding/Updating/Deleting Union Holiday
	 * 
	 */
	@RequestMapping(value = "/unionHolidayController/saveOrUpdateUnionHoliday", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	UnionHolidayDto saveOrUpdateUnionHoliday(@RequestBody UnionHolidayDto unionHolidayDto) {
		try {
			logger.info("UnionHolidayController -> saveOrUpdateUnionHoliday");
			unionHolidayDto = unionHolidayService.saveOrUpdateUnionHoliday(unionHolidayDto);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return unionHolidayDto;
	}
}
