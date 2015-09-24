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

import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.service.setup.HolidayDateService;
/**
 * This controller is used to perform CRUD operation on su_holiday_date(HolidayDate) table.
 * 
 * @author apuppala
 * 
 */
@RestController
public class HolidayDateController {
	
	private static final Logger logger = LoggerFactory.getLogger(HolidayDateController.class);
	
	@Autowired
	private HolidayDateService holidayDateService;
	
	@RequestMapping(value = "/holidayDateController/getHolidayDateList", method = RequestMethod.GET)
	@ResponseBody
	public List<HolidayDateDto> getHolidayDateList(final Integer year){
		logger.info("HolidayDateController -> getHolidayDateList");
		List<HolidayDateDto> holidayDateDto = holidayDateService.getHolidayDateList(year); 
		return holidayDateDto;
		
	}
	
	@RequestMapping(value = "/holidayDateController/saveOrUpdateHolidayDate", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	HolidayDateDto saveOrUpdateHolidayDate(@RequestBody HolidayDateDto holidayDateDto){
		logger.info("HolidayDateController -> saveOrUpdateHolidayDate");
		try {
			holidayDateDto = this.holidayDateService.saveOrUpdateHolidayDate(holidayDateDto);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return holidayDateDto;
		
	}

}
