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

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.setup.UnionHolidayDto;
import com.capspay.service.setup.UnionHolidayService;

/**
 * 
 * @author svangara
 *
 */

@RestController
public class UnionHolidayController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(UnionHolidayController.class);
	
	@Autowired
	UnionHolidayService unionHolidayService;

	@RequestMapping(value = "/unionHolidayController/getUnionHolidayList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<UnionHolidayDto> getUnionHolidayList(final Integer contractId, final Integer unionLocalId) throws Exception {
		logger.info("UnionHolidayController -> getUnionHolidayList");
		List<UnionHolidayDto> unionHolidayDtoList = new ArrayList<UnionHolidayDto>();
		try {
			unionHolidayDtoList = unionHolidayService.getUnionHolidayList(contractId, unionLocalId);
			return unionHolidayDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	

	@RequestMapping(value = "/unionHolidayController/saveOrUpdateUnionHoliday", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	UnionHolidayDto saveOrUpdateUnionHoliday(@RequestBody UnionHolidayDto unionHolidayDto) throws Exception {
		logger.info("UnionHolidayController -> saveOrUpdateUnionHoliday");
		try {
			unionHolidayDto = encodeClass(UnionHolidayDto.class, unionHolidayDto);
			unionHolidayDto = unionHolidayService.saveOrUpdateUnionHoliday(unionHolidayDto);
			return unionHolidayDto;
		} catch (Exception e) {
			throw e;
		}
		
	}
	
	@RequestMapping(value = "/unionHolidayController/addHolidayGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	void addHolidayGroup(final Integer contractId, final Integer unionLocalId, final Integer holidayGroup) throws Exception {
		logger.info("UnionHolidayController -> addHolidayGroup");
		try {
			unionHolidayService.addHolidayGroup(contractId, unionLocalId, holidayGroup);
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/unionHolidayController/getUnionHolidayCombo", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<UnionHolidayDto> getUnionHolidayCombo(final Integer contractId, final Integer unionLocalId) throws Exception {
		logger.info("UnionHolidayController -> getUnionHolidayCombo");
		List<UnionHolidayDto> unionHolidayDtoList = new ArrayList<UnionHolidayDto>();
		try {
			unionHolidayDtoList = unionHolidayService.getUnionHolidayCombo(contractId, unionLocalId);
			return unionHolidayDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
}
