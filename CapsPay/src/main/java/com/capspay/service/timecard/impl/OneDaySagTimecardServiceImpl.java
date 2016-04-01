package com.capspay.service.timecard.impl;

import static com.capspay.utils.ApplicationConstants.ZERO;

import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.OneDaySagTimecardDao;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.OneDaySagHeaderDto;
import com.capspay.service.timecard.OneDaySagTimecardService;

@Service(value = "oneDaySagTimecardService")
@Transactional
public class OneDaySagTimecardServiceImpl implements OneDaySagTimecardService {
	
	private static final Logger logger = LoggerFactory.getLogger(OneDaySagTimecardServiceImpl.class);
	
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
	
	@Autowired
	private OneDaySagTimecardDao oneDaySagTimecardDao;

	@Override
	public OneDaySagHeaderDto getTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId, String timecardType) throws Exception {
		logger.info("OneDaySagTimecardServiceImpl -> getTimecardDefaultsSettingBySsn");
		OneDaySagHeaderDto oneDaySagHeaderDto = new OneDaySagHeaderDto();
		List<BatchDefaultDto> batchDefaults = new ArrayList<BatchDefaultDto>();
		List<OneDaySagHeaderDto>  timecardList = new ArrayList<OneDaySagHeaderDto>();
		oneDaySagHeaderDto.setTimecardType(timecardType);
		
		Calendar cal = Calendar.getInstance();
		// reading batch defaults by batch id
		oneDaySagHeaderDto = this.oneDaySagTimecardDao.getTimecardDefaultsSettingByBatchId(batchId);
		Date tempDate = sdf.parse(oneDaySagHeaderDto.getStartOfWeek());
		tempDate = new Date(tempDate.getTime() + (4 * 3600000));
		if (oneDaySagHeaderDto.getTimecardSOW().equals("SUNPRIOR")) {
			// back date start of week to Sunday prior
			cal.setTime(tempDate);
			int dow = cal.get(Calendar.DAY_OF_WEEK) - 1;
			if (dow != 0) {
				tempDate = new Date(tempDate.getTime() - (dow * 24 * 3600000));
				oneDaySagHeaderDto.setStartOfWeek(sdf.format(new Date(tempDate.getTime())));
			}
		}
		
		//batch defaults list
		batchDefaults = oneDaySagTimecardDao.getBatchDefaultList(batchId);
		
		
		//update holiday
		oneDaySagHeaderDto = updateHolidays(oneDaySagHeaderDto);
		
		// Reading Employee timecard details that match with SSN
		timecardList = this.oneDaySagTimecardDao.getTimecardDefaultsSettingBySsn(eorId, clientId, projectId, batchId, ssn, eorEmployeeId, timecardHeaderId);
		
		boolean isEmployeeTimecardExist = false;
		for(OneDaySagHeaderDto oneDaySagHeaderDto1 : timecardList) {
			isEmployeeTimecardExist = true;
			oneDaySagHeaderDto.setSsn(oneDaySagHeaderDto1.getSsn());
			oneDaySagHeaderDto.setFirstName(oneDaySagHeaderDto1.getFirstName());
			oneDaySagHeaderDto.setLastName(oneDaySagHeaderDto1.getLastName());
			//oneDaySagHeaderDto.setEmployeeTypeName(oneDaySagHeaderDto1.getEmployeeTypeName());
			oneDaySagHeaderDto.setEorEmployeeId(oneDaySagHeaderDto1.getEorEmployeeId());
			oneDaySagHeaderDto.setEmployeeId(oneDaySagHeaderDto1.getEmployeeId());
			//oneDaySagHeaderDto.setFullAddress(oneDaySagHeaderDto1.getFullAddress());
			//oneDaySagHeaderDto.setCorporationName(oneDaySagHeaderDto1.getCorporationName());
			oneDaySagHeaderDto.setUnionId(oneDaySagHeaderDto1.getUnionId());
			oneDaySagHeaderDto.setContractUnionId(oneDaySagHeaderDto1.getContractUnionId());
			//oneDaySagHeaderDto.setOccupationId(oneDaySagHeaderDto1.getOccupationId());
			oneDaySagHeaderDto.setOccupationCode(oneDaySagHeaderDto1.getOccupationCode());
			oneDaySagHeaderDto.setJobTitle(oneDaySagHeaderDto1.getJobTitle());
			
			//Same Project - OK to use rate info
			if (projectId.equals(oneDaySagHeaderDto1.getProjectId())) {
				oneDaySagHeaderDto.setProjectEmployeeId(oneDaySagHeaderDto1.getProjectEmployeeId());
				oneDaySagHeaderDto.setNegotiationRate(oneDaySagHeaderDto1.getPayRate());
				oneDaySagHeaderDto.setHourlyPayRate(oneDaySagHeaderDto1.getHourlyPayRate());
				oneDaySagHeaderDto.setRateUnit(oneDaySagHeaderDto1.getRateUnit());
				//oneDaySagHeaderDto.setIsPayPremiumOt(oneDaySagHeaderDto1.getIsPayPremiumOt());
				oneDaySagHeaderDto.setPayPremiumOTBasedOn(oneDaySagHeaderDto1.getPayPremiumOTBasedOn());
				//oneDaySagHeaderDto.setHourlyOTRate(oneDaySagHeaderDto1.getHourlyOTRate());
				//oneDaySagHeaderDto.setMinCallHours(oneDaySagHeaderDto1.getMinCallHours());
				oneDaySagHeaderDto.setGuaranteeHours(oneDaySagHeaderDto1.getGuaranteeHours());
				//oneDaySagHeaderDto.setGuaranteeDays(oneDaySagHeaderDto1.getGuaranteeDays());
				oneDaySagHeaderDto.setIsAllowPartialWorkWeek(oneDaySagHeaderDto1.getIsAllowPartialWorkWeek());
			} else {
				oneDaySagHeaderDto.setProjectEmployeeId(0);
				oneDaySagHeaderDto.setNegotiationRate(ZERO); 
				oneDaySagHeaderDto.setHourlyPayRate(ZERO);
				oneDaySagHeaderDto.setRateUnit("");
				//oneDaySagHeaderDto.setIsPayPremiumOt(oneDaySagHeaderDto.getIsAllowPremiumOT());  //Use Batch Default 
				oneDaySagHeaderDto.setPayPremiumOTBasedOn(ZERO);
				//oneDaySagHeaderDto.setHourlyOTRate(ZERO);
				//oneDaySagHeaderDto.setMinCallHours(ZERO);
				oneDaySagHeaderDto.setGuaranteeHours(ZERO);
				//oneDaySagHeaderDto.setGuaranteeDays(0);
				oneDaySagHeaderDto.setIsAllowPartialWorkWeek(0);
			}
		}
		
		if(!isEmployeeTimecardExist) {
			oneDaySagHeaderDto.setUnionId("");
			oneDaySagHeaderDto.setEmployeeId(0L);
			oneDaySagHeaderDto.setContractUnionId(0);
			oneDaySagHeaderDto.setProjectEmployeeId(0);
			oneDaySagHeaderDto.setOccupationId(0);
			oneDaySagHeaderDto.setNegotiationRate(ZERO); 
			oneDaySagHeaderDto.setHourlyPayRate(ZERO);
			oneDaySagHeaderDto.setRateUnit("");
			//oneDaySagHeaderDto.setIsPayPremiumOt(oneDaySagHeaderDto.getIsAllowPremiumOT());  //Use Batch Default 
			oneDaySagHeaderDto.setPayPremiumOTBasedOn(ZERO);
			//oneDaySagHeaderDto.setHourlyOTRate(ZERO);
			//oneDaySagHeaderDto.setMinCallHours(ZERO);
			oneDaySagHeaderDto.setGuaranteeHours(ZERO);
			//oneDaySagHeaderDto.setGuaranteeDays(0);
			oneDaySagHeaderDto.setIsAllowPartialWorkWeek(0);
		}
		
		return oneDaySagHeaderDto;
	}

	@Override
	public OneDaySagHeaderDto saveOrUpdateOneDaySagTimecard(OneDaySagHeaderDto oneDaySagHeaderDto) throws Exception {
		return null;
	}

	@Override
	public OneDaySagHeaderDto getTimecardHeaderDetail(Long timecardHeaderId, String timecardType) throws Exception {
		return null;
	}

	@Override
	public OneDaySagHeaderDto getTimecardDefaultsSettingByBatchId(Long batchId) throws Exception {
		logger.info("OneDaySagTimecardServiceImpl -> getTimecardDefaultsSettingByBatchId");
		try {
			OneDaySagHeaderDto oneDaySagHeaderDto = new OneDaySagHeaderDto();
			oneDaySagHeaderDto = this.oneDaySagTimecardDao.getTimecardDefaultsSettingByBatchId(batchId);
			return oneDaySagHeaderDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public OneDaySagHeaderDto updateHolidays(OneDaySagHeaderDto oneDaySagHeaderDto) throws ParseException {
		List<HolidayDateDto> holidayList = new ArrayList<HolidayDateDto>();
		//Load Holiday Flags for day
		Date tempDate = sdf.parse(oneDaySagHeaderDto.getStartOfWeek());
		tempDate = new Date(tempDate.getTime() + (4*3600000));
		Date newDate = new Date(tempDate.getTime() + (7*24*3600000));
		tempDate = new Date(newDate.getTime());
		String endOfWeek = sdf.format(tempDate);
		//update holiday flags
		 holidayList = oneDaySagTimecardDao.getWorkWeeksHolidayListForContractUnion(oneDaySagHeaderDto.getContractId(), oneDaySagHeaderDto.getUnionId(), oneDaySagHeaderDto.getStartOfWeek(), endOfWeek);
		
		//Update Holiday Ind in Grid		 
		 for(HolidayDateDto holidayDateDto : holidayList) {
			 if(holidayDateDto.getHolidayDate().equals(oneDaySagHeaderDto.getWorkStartDate())) {
				 oneDaySagHeaderDto.setIsContractUnionHoliday(1);
						if(oneDaySagHeaderDto.getTimecardHeaderId() == null || oneDaySagHeaderDto.getTimecardHeaderId() < 1) {
							//Only set for unsaved days or changed date/union 
							oneDaySagHeaderDto.setIsHoliday(1);
						}
					}
			}
				
		return oneDaySagHeaderDto;
	}

	public void setOneDaySagTimecardDao(OneDaySagTimecardDao oneDaySagTimecardDao) {
		this.oneDaySagTimecardDao = oneDaySagTimecardDao;
	}
	
	

}
