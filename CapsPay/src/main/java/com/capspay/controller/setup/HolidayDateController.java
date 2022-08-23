package com.capspay.controller.setup;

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
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.service.setup.HolidayDateService;

/**
 * 
 * @author apuppala
 * 
 */
@RestController
public class HolidayDateController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(HolidayDateController.class);

	@Autowired
	private HolidayDateService holidayDateService;

	@RequestMapping(value = "/holidayDateController/getHolidayDateList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<HolidayDateDto> getHolidayDateList(final Integer year, boolean isCopyPreviousYear) throws Exception {
		logger.info("HolidayDateController -> getHolidayDateList");
		List<HolidayDateDto> holidayDateDto = holidayDateService.getHolidayDateList(year, isCopyPreviousYear);
		return holidayDateDto;
	}

	@RequestMapping(value = "/holidayDateController/saveOrUpdateHolidayDate", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	HolidayDateDto saveOrUpdateHolidayDate(@RequestBody HolidayDateDto holidayDateDto) throws Exception {
		logger.info("HolidayDateController -> saveOrUpdateHolidayDate");
		try {
			holidayDateDto = encodeClass(HolidayDateDto.class, holidayDateDto);
			holidayDateDto = this.holidayDateService.saveOrUpdateHolidayDate(holidayDateDto);
			return holidayDateDto;
		} catch (Exception e) {
			throw e;
		}

	}

}
