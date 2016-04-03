package com.capspay.service.timecard.impl;

import static com.capspay.utils.ApplicationConstants.ZERO;

import java.math.BigDecimal;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.List;

import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.OneDaySagTimecardDao;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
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

		logger.info("OneDaySagTimecardServiceImpl -> getTimecardHeaderDetail");
		try {
			OneDaySagHeaderDto oneDaySagDto = new OneDaySagHeaderDto();
			List<CrewTimecardDayDto> timecardDayList = new ArrayList<CrewTimecardDayDto>();
			//Get header detail
			oneDaySagDto = this.oneDaySagTimecardDao.getTimecardHeaderDetail(timecardHeaderId);
			
			if(oneDaySagDto.getClientType().equals("COMMERCIAL") && oneDaySagDto.getIsForcePremOtBased10() == 1) {
				oneDaySagDto.setIsPayPremiumOt(1);
				oneDaySagDto.setPayPremiumOTBasedOn(BigDecimal.TEN); //Always 10 hours
				oneDaySagDto.setIsIgnorePremiumOT(0);
				oneDaySagDto.setPayPremiumOtType(2); //New OT Premium Type (Multiplier)
			}
			
			// for total gross
			BigDecimal total;
			total = oneDaySagDto.getTotalGross() != null ? oneDaySagDto.getTotalGross() : ZERO;
			if(oneDaySagDto.getTotalExpenses() == null) {
				oneDaySagDto.setTotalExpenses(ZERO);
			}
			total = total.add(oneDaySagDto.getTotalExpenses());
			if(oneDaySagDto.getClientType().equals("COMMERCIAL")) {
				if(oneDaySagDto.getTotalOtherPay() == null) {
					oneDaySagDto.setTotalOtherPay(ZERO);
				}
				total = total.add(oneDaySagDto.getTotalOtherPay());
			}
			oneDaySagDto.setTotalEmployeeGross(total);
			if(oneDaySagDto.getIsPayAtScaleRate() == 1) {
				oneDaySagDto.setNegotiationRate(oneDaySagDto.getScaleRate());
				//oneDaySagDto.setPayRate(oneDaySagDto.getScaleRate());
				if(oneDaySagDto.getScaleRateUnit().compareTo(" ") <= 0) {
					oneDaySagDto.setRateUnit("H");
				} else {
					oneDaySagDto.setRateUnit(oneDaySagDto.getScaleRateUnit());
				}
				oneDaySagDto.setHourlyPayRate(oneDaySagDto.getHourlyScaleRate());
			} else {
				oneDaySagDto.setNegotiationRate(oneDaySagDto.getPayRate());
				if(oneDaySagDto.getRateUnit().compareTo(" ") <= 0) {
					oneDaySagDto.setRateUnit("H");
				} else {
					oneDaySagDto.setRateUnit(oneDaySagDto.getRateUnit());
				}
				oneDaySagDto.setHourlyPayRate(oneDaySagDto.getHourlyPayRate());
			}
			if(oneDaySagDto.getHourlyScaleRate().compareTo(ZERO) == 0 && oneDaySagDto.getScaleRateUnit().equalsIgnoreCase("H")) {
				oneDaySagDto.setHourlyScaleRate(oneDaySagDto.getScaleRate());
			}
			
			if(oneDaySagDto.getIsForceToZeroScale() == 1) {
				oneDaySagDto.setScaleRate(ZERO);
				oneDaySagDto.setHourlyScaleRate(ZERO);
			}
			
			if(oneDaySagDto.getClientType().equals("COMMERCIAL")) {
				//getPreviousJobDetails(tcd);
			}
			
			//Get timecard day list
			timecardDayList = oneDaySagTimecardDao.getTimecardDayList(timecardHeaderId);
			for(CrewTimecardDayDto timecardDay : timecardDayList) {
				oneDaySagDto.setWorkStartingTime(timecardDay.getTimeIn());
				oneDaySagDto.setIsNdb(timecardDay.getIsNdb());
				oneDaySagDto.setNdbStart(timecardDay.getNdbTimeOut());
				oneDaySagDto.setNdbEnd(timecardDay.getNdbTimeIn());
				oneDaySagDto.setMeal1Start(timecardDay.getMeal1TimeOut());
				oneDaySagDto.setMeal1Finish(timecardDay.getMeal1TimeIn());
				oneDaySagDto.setMeal1Grace(timecardDay.getIsApplyGracePeriod1());
				oneDaySagDto.setMeal2Start(timecardDay.getMeal2TimeOut());
				oneDaySagDto.setMeal2Finish(timecardDay.getMeal2TimeIn());
				oneDaySagDto.setMeal2Wrap(timecardDay.getIsApplyWrapPeriod());
				oneDaySagDto.setWorkEndTime(timecardDay.getTimeOut());
				oneDaySagDto.setTravelStartBeforeWork(timecardDay.getTravelToLeave());
				oneDaySagDto.setTravelFinishBeforeWork(timecardDay.getTravelToArrive());
				oneDaySagDto.setTravelStartAfterWork(timecardDay.getTravelFromLeave());
				oneDaySagDto.setTravelFinishAfterWork(timecardDay.getTravelFromArrive());
				oneDaySagDto.setIsHoliday(timecardDay.getIsHoliday());
				oneDaySagDto.setIsWet(timecardDay.getIsWet());
				oneDaySagDto.setIsSmoke(timecardDay.getIsSmoke());
				oneDaySagDto.setIsDust(timecardDay.getIsDust());
				oneDaySagDto.setIsSnow(timecardDay.getIsSnow());
				oneDaySagDto.setIsWig(timecardDay.getIsWig());
				oneDaySagDto.setIsMakeUp(timecardDay.getIsMakeup());
				oneDaySagDto.setBump(timecardDay.getBump());
				oneDaySagDto.setAllowance(timecardDay.getAllowance());
				oneDaySagDto.setAdjustment(timecardDay.getOtherAdjustment());
				oneDaySagDto.setTotalBump(timecardDay.getBump());
				oneDaySagDto.setWorkStatus(timecardDay.getWorkStatus());
				oneDaySagDto.setWorkStatusDescription(timecardDay.getWorkStatusDescription());
				oneDaySagDto.setNotes("");
			}
			oneDaySagDto.setTimecardDayList(timecardDayList);
			//update holidays
			oneDaySagDto = updateHolidays(oneDaySagDto);
			return oneDaySagDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	
	}
	
	/*public List<CrewTimecardDayDto> getTimecardDayList(Long timecardHeaderId, OneDaySagHeaderDto timecardHeaderDto) throws Exception {
		List<CrewTimecardDayDto> timecardDayList = new ArrayList<CrewTimecardDayDto>(7);
		List<CrewTimecardDayDto> updatedTimecardDayList = timecardHeaderDto.getTimecardDayList();
		timecardDayList = crewTimecardDao.getCrewTimecardDayList(timecardHeaderId);
		
		for (CrewTimecardDayDto timecardDayDto : timecardDayList) 
		{
			CrewTimecardDayDto currentTimecardDay = updatedTimecardDayList.get(timecardDayDto.getGridIndex());
			BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
			BeanUtils.copyProperties(currentTimecardDay, timecardDayDto);
			updatedTimecardDayList.set(timecardDayDto.getGridIndex(), currentTimecardDay);
		}
		return updatedTimecardDayList;
	}*/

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
