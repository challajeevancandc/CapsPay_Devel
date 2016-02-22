package com.capspay.service.timecard.impl;

import java.lang.reflect.InvocationTargetException;
import java.math.BigDecimal;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.List;

import org.apache.commons.beanutils.BeanUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.TimecardDayDto;
import com.capspay.service.projects.BatchService;
import com.capspay.service.timecard.CrewTimecardService;

@Service(value = "crewTimecardService")
@Transactional
public class CrewTimecardServiceImpl implements CrewTimecardService {

	private static final Logger logger = LoggerFactory.getLogger(CrewTimecardServiceImpl.class);

	@Autowired
	private CrewTimecardDao crewTimecardDao;
	
	@Autowired
	private BatchService batchService;
	
	@Override
	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardDefaultsSettingBySsn");
		CrewTimecardHeaderDto crewTimecardDto = new CrewTimecardHeaderDto();
		List<TimecardDayDto>  timecardDayDtoList = new ArrayList<TimecardDayDto>();
		List<CrewTimecardHeaderDto> employeeTimecardList = new ArrayList<CrewTimecardHeaderDto>();
		List<BatchDefaultDto> batchDefaults = new ArrayList<BatchDefaultDto>();
		List<HolidayDateDto> holidayList = new ArrayList<HolidayDateDto>();
		crewTimecardDto.setTimecardType("CREW");		
		try {
			Integer noOfDays = 7;
			SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
			Calendar cal = Calendar.getInstance();
			//reading batch defaults by batch id
			crewTimecardDto = this.crewTimecardDao.getCrewTimecardDefaultsSettingByBatchId(batchId);
			Date tempDate = sdf.parse(crewTimecardDto.getStartOfWeek());
			tempDate = new Date(tempDate.getTime() + (4*3600000));
			if (crewTimecardDto.getTimecardSOW().equals("SUNPRIOR")) {
				//backdate start of week to Sunday prior
				cal.setTime(tempDate);
				int dow = cal.get(Calendar.DAY_OF_WEEK)-1;
				if (dow != 0) {
					tempDate = new Date(tempDate.getTime() - (dow*24*3600000));
					crewTimecardDto.setStartOfWeek(sdf.format(new Date(tempDate.getTime())));
				}
			}
			
			for(int i = 0 ; i < noOfDays; i++) {
				cal.setTime(tempDate);
				int day = cal.get(Calendar.DAY_OF_WEEK);
				//String dow = getDOW(day);
				TimecardDayDto timecardDayDto = new TimecardDayDto();
				timecardDayDto.setGridDayOfWeek(day);
				timecardDayDto.setGridDate(sdf.format(tempDate));
				timecardDayDtoList.add(i, timecardDayDto);
				Date newDate = new Date(tempDate.getTime() + (24*3600000));
				tempDate = new Date(newDate.getTime());
			}
			
			if("COMMERCIAL".equalsIgnoreCase(crewTimecardDto.getClientType()) || ("1DSAG".equalsIgnoreCase(crewTimecardDto.getTimecardType())) || "VENUE".equalsIgnoreCase(crewTimecardDto.getClientType()) ) {
				if("VENUE".equalsIgnoreCase(crewTimecardDto.getClientType())) {
					 batchDefaults = crewTimecardDao.getBatchDefaultListForVenueClient(batchId, crewTimecardDto.getOccupationId());
				} else {
					 batchDefaults = crewTimecardDao.getBatchDefaultList(batchId);
				}
			} 
			
			//POPULATE DEFAULTS
			for(TimecardDayDto timecardDayDto : timecardDayDtoList) {
				if(timecardDayDto.getTimecardDayId() == null || timecardDayDto.getTimecardDayId() < 1) {
					boolean defaultsApplied = false;
					for(BatchDefaultDto batchDefault : batchDefaults) {
						if(batchDefault.getShootDate().equals(timecardDayDto.getGridDate())) {
							timecardDayDto.setIsOnProd(1);
							timecardDayDto.setWorkStatus("Work");
							timecardDayDto.setWorkStatusDesc("Shoot");
							timecardDayDto.setWorkZone(batchDefault.getWorkZone());
							timecardDayDto.setIsNdb(batchDefault.getIsNdbFlag().equals("1") ? 1 : 0);
							timecardDayDto.setNdbTimeIn(batchDefault.getCrewCallTime());
							timecardDayDto.setNdbTimeOut(batchDefault.getCrewCallTime());
							timecardDayDto.setIsWalkingMeal2(batchDefault.getIsWalkingMeal());
							timecardDayDto.setIsApplyGracePeriod1(batchDefault.getIsGraceMeal1());
							timecardDayDto.setIsApplyGracePeriod2(batchDefault.getIsGraceMeal2());
							timecardDayDto.setIsApplyWrapPeriod(batchDefault.getIsGraceWrap());
							timecardDayDto.setTimeIn(new BigDecimal(0.00));
							timecardDayDto.setSickOrVacation("");
							timecardDayDto.setSickOrVacationHours(new BigDecimal(0.00));
							
							if("VENUE".equalsIgnoreCase(crewTimecardDto.getTimecardType())) {
								timecardDayDto.setIsOnProd(0);
								timecardDayDto.setTimeIn(batchDefault.getTimeIn());
								timecardDayDto.setMeal1TimeIn(batchDefault.getTimeM1In());
								timecardDayDto.setMeal1TimeOut(batchDefault.getTimeM1Out());
								timecardDayDto.setTimeOut(batchDefault.getTimeOut());
								timecardDayDto.setTk1Value(batchDefault.getTk1Value());
								timecardDayDto.setTk2Value(batchDefault.getTk2Value());
								timecardDayDto.setTk3Value(batchDefault.getTk3Value());
								timecardDayDto.setTk4Value(batchDefault.getTk4Value());
								timecardDayDto.setTk5Value(batchDefault.getTk5Value());
								timecardDayDto.setTk6Value(batchDefault.getTk6Value());
								timecardDayDto.setTk7Value(batchDefault.getTk7Value());
								timecardDayDto.setTk8Value(batchDefault.getTk8Value());
								timecardDayDto.setTk9Value(batchDefault.getTk9Value());
								timecardDayDto.setTk10Value(batchDefault.getTk10Value());
								if(batchDefault.getTimeOut() == null) batchDefault.setTimeOut(new BigDecimal(0.00));
								if(batchDefault.getTimeOut().doubleValue() > 0 ) {
									timecardDayDto.setWorkStatusDesc("Work");
								} else {
									if(timecardDayDto.getIsHoliday() == null) timecardDayDto.setIsHoliday(0); 
									if(timecardDayDto.getIsHoliday().equals(1)) {
										timecardDayDto.setWorkStatus("HOL");
										timecardDayDto.setWorkStatusDesc("Holiday");
									} else {
										timecardDayDto.setWorkStatus("");
										timecardDayDto.setWorkStatusDesc("");
									}
								}
								
							}
							
							defaultsApplied = true;
							break;
						}
					}
					
					if (!defaultsApplied) {
						//No Default for this Day
						timecardDayDto.setIsOnProd(0);
						timecardDayDto.setWorkStatus("");
						timecardDayDto.setWorkStatusDesc("");
						timecardDayDto.setWorkZone("");
						timecardDayDto.setIsNdb(0);
						timecardDayDto.setNdbTimeIn(new BigDecimal(0.00));
						timecardDayDto.setNdbTimeOut(new BigDecimal(0.00));
						timecardDayDto.setIsApplyGracePeriod1(0);
						timecardDayDto.setIsApplyGracePeriod2(0);
						timecardDayDto.setIsApplyWrapPeriod(0);
					}
				}
			}
			
			
			crewTimecardDto.setTimecardDayList(timecardDayDtoList);
			
			
			/*tempDate = sdf.parse(crewTimecardDto.getStartOfWeek());
			tempDate = new Date(tempDate.getTime() + (4*3600000));
			Date newDate = new Date(tempDate.getTime() + (7*24*3600000));
			tempDate = new Date(newDate.getTime());
			String endOfWeek = sdf.format(tempDate);
			//update holiday flags
			if(crewTimecardDto.getBatchStatus().equalsIgnoreCase("Open")) {
				if("COMMERCIAL".equalsIgnoreCase(crewTimecardDto.getClientType()) || ("1DSAG".equalsIgnoreCase(crewTimecardDto.getTimecardType())) ) {
					 holidayList = crewTimecardDao.getWorkWeeksHolidayListForContractUnion(crewTimecardDto.getContractId(), crewTimecardDto.getUnionId(), crewTimecardDto.getStartOfWeek(), endOfWeek);
				} else {
					 holidayList = crewTimecardDao.getWorkWeeksHolidayList(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getStartOfWeek(), endOfWeek);
				}
			}*/
			
			
			tempDate = sdf.parse(crewTimecardDto.getStartOfWeek());
			//tempDate = crewTimecardDto.getStartOfWeek(); //.get  dtime.parse(startDt.getRawValue());
			tempDate = new Date(tempDate.getTime() + (4*3600000));
			if (crewTimecardDto.getTimecardSOW().equals("SUNPRIOR")) {
				//backdate start of week to Sunday prior
				cal.setTime(tempDate);
				int dow = cal.get(Calendar.DAY_OF_WEEK)-1;
				if (dow != 0) {
					tempDate = new Date(tempDate.getTime() - (dow*24*3600000));
					crewTimecardDto.setStartOfWeek(sdf.format(new Date(tempDate.getTime())));
				}
			}
			//Clear current Holiday Inds and set DOW in Grid
			for(TimecardDayDto timecardDayDto : timecardDayDtoList) {
				timecardDayDto.setIsContractUnionHoliday(0);
				if(timecardDayDto.getTimecardDayId() == null || timecardDayDto.getTimecardDayId() < 1) {
					timecardDayDto.setIsHoliday(0);
				}
				cal.setTime(tempDate);
				int day = cal.get(Calendar.DAY_OF_WEEK)-1;
	           // String dow = getDOW(day);
	            timecardDayDto.setGridDayOfWeek(day);
				Date newDate2 = new Date(tempDate.getTime() + (24*3600000));
				tempDate = new Date(newDate2.getTime());
			}
			/*//Update Holiday Ind in Grid
			for(HolidayDateDto holidayDateDto : holidayList) {
				for(TimecardDayDto timecardDayDto : timecardDayDtoList) {
					
					if(holidayDateDto.getHolidayDate().equals(sdf.format(timecardDayDto.getGridDate()))) {
						timecardDayDto.setIsContractUnionHoliday(1);
				 		timecardDayDto.setHolidayName(holidayDateDto.getHolidayName());
						if(crewTimecardDto.getTimecardHeaderId() == null || crewTimecardDto.getTimecardHeaderId() < 1) {
							//Only set for unsaved days or changed date/union 
							timecardDayDto.setIsHoliday(1);
						}
					}
				}
			}*/
			//update holiday
			crewTimecardDto = updateHolidays(crewTimecardDto);
			
			// Reading Employee timecard details that match with SSN
			employeeTimecardList = this.crewTimecardDao.getCrewTimecardDefaultsSettingBySsn(eorId, clientId, projectId, batchId, ssn, eorEmployeeId, timecardHeaderId);
			
			boolean isEmployeeTimecardExist = false;
			for(CrewTimecardHeaderDto crewTimecardHeaderDto : employeeTimecardList) {
				isEmployeeTimecardExist = true;
				crewTimecardDto.setSsn(crewTimecardHeaderDto.getSsn());
				crewTimecardDto.setFirstName(crewTimecardHeaderDto.getFirstName());
				crewTimecardDto.setLastName(crewTimecardHeaderDto.getLastName());
				crewTimecardDto.setEmployeeTypeName(crewTimecardHeaderDto.getEmployeeTypeName());
				crewTimecardDto.setEorEmployeeId(crewTimecardHeaderDto.getEorEmployeeId());
				crewTimecardDto.setEmployeeId(crewTimecardHeaderDto.getEmployeeId());
				crewTimecardDto.setFullAddress(crewTimecardHeaderDto.getFullAddress());
				crewTimecardDto.setCorporationName(crewTimecardHeaderDto.getCorporationName());
				crewTimecardDto.setUnionId(crewTimecardHeaderDto.getUnionId());
				crewTimecardDto.setContractUnionId(crewTimecardHeaderDto.getContractUnionId());
				crewTimecardDto.setOccupationId(crewTimecardHeaderDto.getOccupationId());
				
				//Same Project - OK to use rate info
				if (projectId.equals(crewTimecardHeaderDto.getProjectId())) {
					crewTimecardDto.setProjectEmployeeId(crewTimecardHeaderDto.getProjectEmployeeId());
					crewTimecardDto.setNegotiationRate(crewTimecardHeaderDto.getPayRate());
					crewTimecardDto.setHourlyPayRate(crewTimecardHeaderDto.getHourlyPayRate());
					crewTimecardDto.setRateUnit(crewTimecardHeaderDto.getRateUnit());
					crewTimecardDto.setIsPayPremiumOt(crewTimecardHeaderDto.getIsPayPremiumOt());
					crewTimecardDto.setIsPayPremiumOTBasedOn(crewTimecardHeaderDto.getIsPayPremiumOTBasedOn());
					crewTimecardDto.setHourlyOTRate(crewTimecardHeaderDto.getHourlyOTRate());
					crewTimecardDto.setMinCallHours(crewTimecardHeaderDto.getMinCallHours());
					crewTimecardDto.setGuaranteeHours(crewTimecardHeaderDto.getGuaranteeHours());
					crewTimecardDto.setGuaranteeDays(crewTimecardHeaderDto.getGuaranteeDays());
					crewTimecardDto.setIsAllowPartialWorkWeek(crewTimecardHeaderDto.getIsAllowPartialWorkWeek());
				} else {
					crewTimecardDto.setProjectEmployeeId(0);
					crewTimecardDto.setNegotiationRate(new BigDecimal(0.00)); 
					crewTimecardDto.setHourlyPayRate(new BigDecimal(0.00));
					crewTimecardDto.setRateUnit("");
					crewTimecardDto.setIsPayPremiumOt(crewTimecardDto.getIsAllowPremiumOT());  //Use Batch Default 
					crewTimecardDto.setIsPayPremiumOTBasedOn(0);
					crewTimecardDto.setHourlyOTRate(new BigDecimal(0.00));
					crewTimecardDto.setMinCallHours(new BigDecimal(0.00));
					crewTimecardDto.setGuaranteeHours(new BigDecimal(0.00));
					crewTimecardDto.setGuaranteeDays(0);
					crewTimecardDto.setIsAllowPartialWorkWeek(0);
				}
			}
			
			if(!isEmployeeTimecardExist) {
				crewTimecardDto.setUnionId("");
				crewTimecardDto.setEmployeeId(0L);
				crewTimecardDto.setContractUnionId(0);
				crewTimecardDto.setProjectEmployeeId(0);
				crewTimecardDto.setOccupationId(0);
				crewTimecardDto.setNegotiationRate(new BigDecimal(0.00)); 
				crewTimecardDto.setHourlyPayRate(new BigDecimal(0.00));
				crewTimecardDto.setRateUnit("");
				crewTimecardDto.setIsPayPremiumOt(crewTimecardDto.getIsAllowPremiumOT());  //Use Batch Default 
				crewTimecardDto.setIsPayPremiumOTBasedOn(0);
				crewTimecardDto.setHourlyOTRate(new BigDecimal(0.00));
				crewTimecardDto.setMinCallHours(new BigDecimal(0.00));
				crewTimecardDto.setGuaranteeHours(new BigDecimal(0.00));
				crewTimecardDto.setGuaranteeDays(0);
				crewTimecardDto.setIsAllowPartialWorkWeek(0);
			}
			
			//Get grid buttons and columns information
			crewTimecardDto = getGridButtonsInformation(crewTimecardDto);

		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
		return crewTimecardDto;
	}
	
	//Load Holiday Flags for
	public CrewTimecardHeaderDto updateHolidays(CrewTimecardHeaderDto crewTimecardHeader) throws ParseException {
		List<HolidayDateDto> holidayList = new ArrayList<HolidayDateDto>();
		List<TimecardDayDto> timecardDayDtoList = crewTimecardHeader.getTimecardDayList();
		//Load Holiday Flags for day
		SimpleDateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
		Calendar cal = Calendar.getInstance();
		Date tempDate = formatter.parse(crewTimecardHeader.getStartOfWeek());
		tempDate = new Date(tempDate.getTime() + (4*3600000));
		Date newDate = new Date(tempDate.getTime() + (7*24*3600000));
		tempDate = new Date(newDate.getTime());
		String endOfWeek = formatter.format(tempDate);
		//update holiday flags
		if(crewTimecardHeader.getBatchStatus().equalsIgnoreCase("Open")) {
			if("COMMERCIAL".equalsIgnoreCase(crewTimecardHeader.getClientType()) || ("1DSAG".equalsIgnoreCase(crewTimecardHeader.getTimecardType())) ) {
				 holidayList = crewTimecardDao.getWorkWeeksHolidayListForContractUnion(crewTimecardHeader.getContractId(), crewTimecardHeader.getUnionId(), crewTimecardHeader.getStartOfWeek(), endOfWeek);
			} else {
				 holidayList = crewTimecardDao.getWorkWeeksHolidayList(crewTimecardHeader.getTimecardHeaderId(), crewTimecardHeader.getStartOfWeek(), endOfWeek);
			}
		}
		
		//Update Holiday Ind in Grid
		for(HolidayDateDto holidayDateDto : holidayList) {
			for(TimecardDayDto timecardDayDto : timecardDayDtoList) {
				
				if(holidayDateDto.getHolidayDate().equals(formatter.format(timecardDayDto.getGridDate()))) {
					timecardDayDto.setIsContractUnionHoliday(1);
			 		timecardDayDto.setHolidayName(holidayDateDto.getHolidayName());
					if(crewTimecardHeader.getTimecardHeaderId() == null || crewTimecardHeader.getTimecardHeaderId() < 1) {
						//Only set for unsaved days or changed date/union 
						timecardDayDto.setIsHoliday(1);
					}
				}
			}
		}
		
		return crewTimecardHeader;
	}

	@Override
	public CrewTimecardHeaderDto getCrewTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek, String type) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardFromBatch");
		try {
			CrewTimecardHeaderDto crewTimecardHeaderDto = new CrewTimecardHeaderDto();
			//CrewTimecardHeaderDto timecardHeaderDto = new CrewTimecardHeaderDto();
			crewTimecardHeaderDto = this.crewTimecardDao.getCrewTimecardFromBatch(batchId, timecardHeaderId, lastName, firstName, ssn, startOfWeek, type);

			if(crewTimecardHeaderDto != null) {
				//crewTimecardHeaderDto = getCrewTimecardHeaderDetail(crewTimecardHeaderDto.getTimecardHeaderId());
				//timecardHeaderDto.setMessage(ApplicationConstants.EMPTY_STRING);
			} else {
				//timecardHeaderDto.setMessage("No more rows in the batch.");
			}
			return crewTimecardHeaderDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingByBatchId(Long batchId) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardDefaultsSettingByBatchId");
		try {
			CrewTimecardHeaderDto crewTimecardDto = new CrewTimecardHeaderDto();
			crewTimecardDto = this.crewTimecardDao.getCrewTimecardDefaultsSettingByBatchId(batchId);
			return crewTimecardDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	
	@Override
	public CrewTimecardHeaderDto saveOrUpdateCrewTimecard(CrewTimecardHeaderDto crewTimecardDto) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardDayList");
		try {
			return this.crewTimecardDao.saveOrUpdateCrewTimecard(crewTimecardDto);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<TimecardDayDto> getCrewTimecardDayList(Long timecardHeaderId) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardDayList");
		try {
			return this.crewTimecardDao.getCrewTimecardDayList(timecardHeaderId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public CrewTimecardHeaderDto getCrewTimecardHeaderDetail(Long timecardHeaderId, String timecardType) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getTimecardHeaderDetail");
		try {
			CrewTimecardHeaderDto timecardHeaderDto = new CrewTimecardHeaderDto();
			//Get header detail
			timecardHeaderDto = this.crewTimecardDao.getCrewTimecardHeaderDetail(timecardHeaderId);
			
			if(timecardHeaderDto.getClientType().equals("COMMERCIAL") && timecardHeaderDto.getIsForcePremOtBased10() == 1) {
				timecardHeaderDto.setIsPayPremiumOt(1);
				timecardHeaderDto.setIsPayPremiumOTBasedOn(10); //Always 10 hours
				timecardHeaderDto.setIsIgnorePremiumOT(0);
				timecardHeaderDto.setPayPremiumOtType(2); //New OT Premium Type (Multiplier)
			}
			
			if(timecardHeaderDto.getClientType().equals("COMMERCIAL")) {
				if(timecardHeaderDto.getIsRequiredHireLocation() != null && timecardHeaderDto.getIsRequiredHireLocation() != 1) {
					if(timecardHeaderDto.getHireLocationId() == null) {
						timecardHeaderDto.setIsRequiredHireLocation(1);
					}
				}
			} else {
				timecardHeaderDto.setIsRequiredHireLocation(0);
			}
			
			if(timecardHeaderDto.getTimecardType() == null || !timecardType.equals(timecardHeaderDto.getTimecardType())) {
				//First Time or change in Card Type
				timecardHeaderDto.setIsRetainColumns(0);
			}
			// for total gross
			BigDecimal total;
			total = timecardHeaderDto.getTotalGross() != null ? timecardHeaderDto.getTotalGross() : new BigDecimal(0.00);
			total.add((timecardHeaderDto.getTotalExpenses() != null ? timecardHeaderDto.getTotalExpenses() : new BigDecimal(0.00)));
			if(timecardHeaderDto.getClientType().equals("COMMERCIAL")) {
				total.add((timecardHeaderDto.getTotalOtherPay() != null ? timecardHeaderDto.getTotalOtherPay() : new BigDecimal(0.00)));
			}
			timecardHeaderDto.setTotalEmployeeGross(total);
			if(timecardHeaderDto.getIsPayAtScaleRate() == 1) {
				timecardHeaderDto.setNegotiationRate(timecardHeaderDto.getScaleRate());
				//timecardHeaderDto.setPayRate(timecardHeaderDto.getScaleRate());
				if(timecardHeaderDto.getScaleRateUnit().compareTo(" ") <= 0) {
					timecardHeaderDto.setRateUnit("HOUR");
				} else {
					timecardHeaderDto.setRateUnit(timecardHeaderDto.getScaleRateUnit());
				}
				timecardHeaderDto.setHourlyPayRate(timecardHeaderDto.getHourlyScaleRate());
			} else {
				timecardHeaderDto.setNegotiationRate(timecardHeaderDto.getPayRate());
				if(timecardHeaderDto.getRateUnit().compareTo(" ") <= 0) {
					timecardHeaderDto.setRateUnit("HOUR");
				} else {
					timecardHeaderDto.setRateUnit(timecardHeaderDto.getRateUnit());
				}
				timecardHeaderDto.setHourlyPayRate(timecardHeaderDto.getHourlyPayRate());
			}
						
			if(timecardHeaderDto.getIsPayPremiumOt() == null) {
				timecardHeaderDto.setIsPayPremiumOTBasedOn(0);
			}
			
			if(timecardHeaderDto.getGuaranteeHours() != null && timecardHeaderDto.getGuaranteeHours().compareTo(new BigDecimal("24.00")) <= 0) {
				timecardHeaderDto.setGuaranteeDays(0);
			} else {
				timecardHeaderDto.setGuaranteeHours(new BigDecimal(0.00));
				//timecardHeaderDto.setGuaranteeDays(timecardHeaderDto.getGuaranteeHours());
			}
			
			if(timecardHeaderDto.getHourlyScaleRate().compareTo(new BigDecimal(0.00)) == 0 && timecardHeaderDto.getScaleRateUnit().equalsIgnoreCase("H")) {
				timecardHeaderDto.setHourlyScaleRate(timecardHeaderDto.getScaleRate());
			}
			
			if(timecardHeaderDto.getIsForceToZeroScale() == 1) {
				timecardHeaderDto.setScaleRate(new BigDecimal(0.00));
				timecardHeaderDto.setHourlyScaleRate(new BigDecimal(0.00));
			}
			
			if(timecardHeaderDto.getClientType().equals("COMMERCIAL")) {
				//getPreviousJobDetails(tcd);
			}
			//initialize day info
			timecardHeaderDto = initDayInfo(timecardHeaderDto);
			//update holidays
			timecardHeaderDto = updateHolidays(timecardHeaderDto);
			
			//Get timecard day list
			//timecardHeaderDto.setTimecardDayList(crewTimecardDao.getCrewTimecardDayList(timecardHeaderId));
			timecardHeaderDto.setTimecardDayList(getTimecardDayList(timecardHeaderId, timecardHeaderDto));
			return timecardHeaderDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public List<TimecardDayDto> getTimecardDayList(Long timecardHeaderId, CrewTimecardHeaderDto timecardHeaderDto) throws Exception {
		List<TimecardDayDto> timecardDayList = new ArrayList<TimecardDayDto>();
		List<TimecardDayDto> updatedTimecardDayList = timecardHeaderDto.getTimecardDayList();
		timecardDayList = crewTimecardDao.getCrewTimecardDayList(timecardHeaderId);
		for(TimecardDayDto timecardDayDto : timecardDayList) {
			Integer index = timecardDayDto.getGridIndex();
			for(TimecardDayDto timecardDayToUpdate : updatedTimecardDayList) {
				Integer indexToUpdate = timecardDayToUpdate.getGridIndex();
				if(index == indexToUpdate) {
					timecardDayToUpdate.setTimecardDayId(timecardDayDto.getTimecardDayId());
					timecardDayToUpdate.setIsCalcError(timecardDayDto.getIsCalcError());
					timecardDayToUpdate.setGridIndex(timecardDayDto.getGridIndex());
					timecardDayToUpdate.setGridDayNumber(timecardDayDto.getGridDayNumber());
					timecardDayToUpdate.setGridWorkDay(timecardDayDto.getGridDayOfWeek());
					timecardDayToUpdate.setGridDate(timecardDayDto.getGridDate());
					timecardDayToUpdate.setGridDayOfWeek(timecardDayDto.getGridDayOfWeek());
					timecardDayToUpdate.setLocationId(timecardDayDto.getLocationId());
					timecardDayToUpdate.setProjectLocationId(timecardDayDto.getProjectLocationId());
					timecardDayToUpdate.setStartOfWeek(timecardDayDto.getStartOfWeek());
					timecardDayToUpdate.setIsWaiveMp1(timecardDayDto.getIsWaiveMp1());
					timecardDayToUpdate.setIsWaiveMp2(timecardDayDto.getIsWaiveMp2());
					timecardDayToUpdate.setIsIdle(timecardDayDto.getIsIdle());
					timecardDayToUpdate.setIsHoliday(timecardDayDto.getIsHoliday());
					timecardDayToUpdate.setIsHalfDay(timecardDayDto.getIsHalfDay());
					timecardDayToUpdate.setIsTravel(timecardDayDto.getIsTravel());
					timecardDayToUpdate.setIsWork(timecardDayDto.getIsWork());
					timecardDayToUpdate.setIsOnProd(timecardDayDto.getIsOnProd());
					timecardDayToUpdate.setTravelFromArrive(timecardDayDto.getTravelFromArrive());
					timecardDayToUpdate.setTravelFromLeave(timecardDayDto.getTravelFromLeave());
					timecardDayToUpdate.setTravelHours(timecardDayDto.getTravelHours());
					timecardDayToUpdate.setTravelToArrive(timecardDayDto.getTravelToArrive());
					timecardDayToUpdate.setTravelToLeave(timecardDayDto.getTravelToLeave());
					timecardDayToUpdate.setSagMakeUpWardToIn(timecardDayDto.getSagMakeUpWardToIn());
					timecardDayToUpdate.setSagMakeUpWardToOut(timecardDayDto.getSagMakeUpWardToOut());
					timecardDayToUpdate.setTimeIn(timecardDayDto.getTimeIn());
					timecardDayToUpdate.setIsNdb(timecardDayDto.getIsNdb());
					timecardDayToUpdate.setNdbTimeIn(timecardDayDto.getNdbTimeIn());
					timecardDayToUpdate.setNdbTimeOut(timecardDayDto.getNdbTimeOut());
					timecardDayToUpdate.setMeal1TimeIn(timecardDayDto.getMeal1TimeIn());
					timecardDayToUpdate.setMeal1TimeOut(timecardDayDto.getMeal1TimeOut());
					timecardDayToUpdate.setIsWalkingMeal1(timecardDayDto.getIsWalkingMeal1());
					timecardDayToUpdate.setMeal2TimeIn(timecardDayDto.getMeal2TimeIn());
					timecardDayToUpdate.setMeal2TimeOut(timecardDayDto.getMeal2TimeOut());
					timecardDayToUpdate.setIsWalkingMeal2(timecardDayDto.getIsWalkingMeal2());
					timecardDayToUpdate.setTimeOut(timecardDayDto.getTimeOut());
					timecardDayToUpdate.setPunchTimeIn(timecardDayDto.getPunchTimeIn());
					timecardDayToUpdate.setPunchTimeMeal1In(timecardDayDto.getPunchTimeMeal1In());
					timecardDayToUpdate.setPunchTimeMeal1Out(timecardDayDto.getPunchTimeMeal1Out());
					timecardDayToUpdate.setPunchTimeOut(timecardDayDto.getPunchTimeOut());
					timecardDayToUpdate.setTravelHours(timecardDayDto.getTravelHours());
					timecardDayToUpdate.setUnPaidTravelHoursFrom(timecardDayDto.getUnPaidTravelHoursFrom());
					timecardDayToUpdate.setUnPaidTravelHoursTo(timecardDayDto.getUnPaidTravelHoursTo());
					timecardDayToUpdate.setTimeSetDismissal(timecardDayDto.getTimeSetDismissal());
					timecardDayToUpdate.setSagMakeUpWardFromIn(timecardDayDto.getSagMakeUpWardFromIn());
					timecardDayToUpdate.setSagMakeUpWardFromOut(timecardDayDto.getSagMakeUpWardFromOut());
					timecardDayToUpdate.setTravelFromLeave(timecardDayDto.getTravelFromLeave());
					timecardDayToUpdate.setTravelFromArrive(timecardDayDto.getTravelFromArrive());
					timecardDayToUpdate.setSagWardrobe(timecardDayDto.getSagWardrobe());
					timecardDayToUpdate.setSagStuntAdjustment(timecardDayDto.getSagStuntAdjustment());
					timecardDayToUpdate.setSagSmokePay(timecardDayDto.getSagSmokePay());
					timecardDayToUpdate.setSagNudePay(timecardDayDto.getSagNudePay());
					timecardDayToUpdate.setSagWetPay(timecardDayDto.getSagWetPay());
					timecardDayToUpdate.setContractUnionScheduleOccupationId(timecardDayDto.getContractUnionScheduleOccupationId());
					timecardDayToUpdate.setProdFee(timecardDayDto.getProdFee());
					timecardDayToUpdate.setProdFeeCap(timecardDayDto.getProdFeeCap());
					timecardDayToUpdate.setProdFeeUnits(timecardDayDto.getProdFeeUnits());
					timecardDayToUpdate.setDistantProdFee(timecardDayDto.getDistantProdFee());
					timecardDayToUpdate.setDistantProdFeeCap(timecardDayDto.getDistantProdFeeCap());
					timecardDayToUpdate.setOccupationId(timecardDayDto.getOccupationId());
					timecardDayToUpdate.setPayRate(timecardDayDto.getPayRate());
					timecardDayToUpdate.setGuaranteeHours(timecardDayDto.getGuaranteeHours());
					timecardDayToUpdate.setOtPremiumBasedOn(timecardDayDto.getOtPremiumBasedOn());
					timecardDayToUpdate.setHourlyOtRate(timecardDayDto.getHourlyOtRate());
					timecardDayToUpdate.setScaleRate(timecardDayDto.getScaleRate());
					timecardDayToUpdate.setRateUnits(timecardDayDto.getRateUnits());
					timecardDayToUpdate.setHourlyScaleRate(timecardDayDto.getHourlyScaleRate());
					timecardDayToUpdate.setWorkZone(timecardDayDto.getWorkZone());
					timecardDayToUpdate.setOtRuleId(timecardDayDto.getOtRuleId());
					timecardDayToUpdate.setmPRuleId(timecardDayDto.getmPRuleId());
					timecardDayToUpdate.setCdRuleId(timecardDayDto.getCdRuleId());
					timecardDayToUpdate.setCodRuleId(timecardDayDto.getCodRuleId());
					timecardDayToUpdate.setRvRuleId(timecardDayDto.getRvRuleId());
					timecardDayToUpdate.setNpRuleId(timecardDayDto.getNpRuleId());
					timecardDayToUpdate.setRvHours(timecardDayDto.getRvHours());
					timecardDayToUpdate.setRvHoursOverride(timecardDayDto.getRvHoursOverride());
					timecardDayToUpdate.setIsWet(timecardDayDto.getIsWet());
					timecardDayToUpdate.setIsSnow(timecardDayDto.getIsSnow());
					timecardDayToUpdate.setIsSmoke(timecardDayDto.getIsSmoke());
					timecardDayToUpdate.setIsDust(timecardDayDto.getIsDust());
					timecardDayToUpdate.setIsWig(timecardDayDto.getIsWig());
					timecardDayToUpdate.setIsMakeup(timecardDayDto.getIsMakeup());
					timecardDayToUpdate.setBump(timecardDayDto.getBump());
					timecardDayToUpdate.setAllowance(timecardDayDto.getAllowance());
					timecardDayToUpdate.setOtherAdjustment(timecardDayDto.getOtherAdjustment());
					timecardDayToUpdate.setStuntAdjustment(timecardDayDto.getStuntAdjustment());
					timecardDayToUpdate.setIsPhotoDouble(timecardDayDto.getIsPhotoDouble());
					timecardDayToUpdate.setIsAdditionalSpot(timecardDayDto.getIsAdditionalSpot());
					timecardDayToUpdate.setIsIntegration(timecardDayDto.getIsIntegration());
					timecardDayToUpdate.setIsForeignUse(timecardDayDto.getIsForeignUse());
					timecardDayToUpdate.setWorkStatus(timecardDayDto.getWorkStatus());
					timecardDayToUpdate.setWorkStatusDesc(timecardDayDto.getWorkStatusDesc());
					timecardDayToUpdate.setIsDayEndedInGold(timecardDayDto.getIsDayEndedInGold());
					timecardDayToUpdate.setUnWorkedPaidHours(timecardDayDto.getUnWorkedPaidHours());
					timecardDayToUpdate.setWorked1xHours(timecardDayDto.getWorked1xHours());
					timecardDayToUpdate.setWorkedAllHours(timecardDayDto.getWorkedAllHours());
					timecardDayToUpdate.setPaid1xHours(timecardDayDto.getPaid1xHours());
					timecardDayToUpdate.setPaidAllHours(timecardDayDto.getPaidAllHours());
					timecardDayToUpdate.setIsApplyGracePeriod1(timecardDayDto.getIsApplyGracePeriod1());
					timecardDayToUpdate.setIsApplyGracePeriod2(timecardDayDto.getIsApplyGracePeriod2());
					timecardDayToUpdate.setIsApplyWrapPeriod(timecardDayDto.getIsApplyWrapPeriod());
					timecardDayToUpdate.setIsWorkTotalIncludeTravel(timecardDayDto.getIsWorkTotalIncludeTravel());
					timecardDayToUpdate.setPensionHours(timecardDayDto.getPensionHours());
					timecardDayToUpdate.setActualUnPaidTravelHours(timecardDayDto.getActualUnPaidTravelHours());
					timecardDayToUpdate.setVenueBaseMaintenance100(timecardDayDto.getVenueBaseMaintenance100());
					timecardDayToUpdate.setVenueBaseMaintenance150(timecardDayDto.getVenueBaseMaintenance150());
					timecardDayToUpdate.setVenueBaseMaintenance200(timecardDayDto.getVenueBaseMaintenance200());
					timecardDayToUpdate.setVenueConstructHours(timecardDayDto.getVenueConstructHours());
					timecardDayToUpdate.setVenueConstructMaintenance(timecardDayDto.getVenueConstructMaintenance());
					timecardDayToUpdate.setVenueHighHours(timecardDayDto.getVenueHighHours());
					timecardDayToUpdate.setVenueHighMaintenance(timecardDayDto.getVenueHighMaintenance());
					timecardDayToUpdate.setVenueLoading100(timecardDayDto.getVenueLoading100());
					timecardDayToUpdate.setVenueLoading150(timecardDayDto.getVenueLoading150());
					timecardDayToUpdate.setVenueLoading200(timecardDayDto.getVenueLoading200());
					timecardDayToUpdate.setVenueRiggingHours(timecardDayDto.getVenueRiggingHours());
					timecardDayToUpdate.setVenueRiggingMaintenance(timecardDayDto.getVenueRiggingMaintenance());
					timecardDayToUpdate.setIsVenueMealPaid(timecardDayDto.getIsVenueMealPaid());
					timecardDayToUpdate.setJob100(timecardDayDto.getJob100());
					timecardDayToUpdate.setJob150(timecardDayDto.getJob150());
					timecardDayToUpdate.setJob200(timecardDayDto.getJob200());
					timecardDayToUpdate.setIsTruckLoadingBump(timecardDayDto.getIsTruckLoadingBump());
					timecardDayToUpdate.setTk1Value(timecardDayDto.getTk1Value());
					timecardDayToUpdate.setTk2Value(timecardDayDto.getTk2Value());
					timecardDayToUpdate.setTk3Value(timecardDayDto.getTk3Value());
					timecardDayToUpdate.setTk4Value(timecardDayDto.getTk4Value());
					timecardDayToUpdate.setTk5Value(timecardDayDto.getTk5Value());
					timecardDayToUpdate.setTk6Value(timecardDayDto.getTk6Value());
					timecardDayToUpdate.setTk7Value(timecardDayDto.getTk7Value());
					timecardDayToUpdate.setTk8Value(timecardDayDto.getTk8Value());
					timecardDayToUpdate.setTk9Value(timecardDayDto.getTk9Value());
					timecardDayToUpdate.setTk10Value(timecardDayDto.getTk10Value());
					timecardDayToUpdate.setClientProductionJobNumberId(timecardDayDto.getClientProductionJobNumberId());
					timecardDayToUpdate.setSickOrVacation(timecardDayDto.getSickOrVacation());
					timecardDayToUpdate.setSickOrVacationHours(timecardDayDto.getSickOrVacationHours());
					
					//BeanUtils.copyProperties(timecardDayToUpdate, timecardDayDto);
					
					if(timecardHeaderDto.getIsHalfDayAllowed() == 1) {
						timecardDayToUpdate.setIsHalfDay(timecardDayDto.getIsHalfDay());
					} else {
						timecardDayToUpdate.setIsHalfDay(0);
					}
					if(timecardDayDto.getIsWork() == 1) {
						timecardDayToUpdate.setIsWork(1);
					} else {
						timecardDayToUpdate.setIsWork(0);
						if(timecardDayDto.getIsIdle() == 1) {
							timecardDayToUpdate.setIsIdle(1);
						} else {
							timecardDayToUpdate.setIsIdle(0);
							if(timecardDayDto.getIsTravel() == 1) {
								timecardDayToUpdate.setIsTravel(1);
							} else {
								timecardDayToUpdate.setIsTravel(0);
							}
						}
					}
					
					if((timecardDayDto.getOccupationId() != null && timecardDayDto.getOccupationId() > 0) && !timecardHeaderDto.getOccupationId().equals(timecardDayDto.getOccupationId())) {
						timecardDayToUpdate.setScaleRate(timecardDayDto.getScaleRate());
						timecardDayToUpdate.setHourlyScaleRate(timecardDayDto.getHourlyScaleRate());
						timecardDayToUpdate.setRateUnits(timecardDayDto.getRateUnits());
						if(timecardDayDto.getHourlyScaleRate().compareTo(new BigDecimal(0.00)) == 0 && timecardDayDto.getRateUnits().equals("H")) {
							timecardDayToUpdate.setHourlyScaleRate(timecardDayDto.getScaleRate());
						}
					} else {
						timecardDayToUpdate.setScaleRate(new BigDecimal(0.00));
						timecardDayToUpdate.setHourlyScaleRate(new BigDecimal(0.00));
						timecardDayToUpdate.setRateUnits("");
					}
					if(timecardHeaderDto.getIsForceToZeroScale() != null && timecardHeaderDto.getIsForceToZeroScale() == 1) {
						timecardDayToUpdate.setScaleRate(new BigDecimal(0.00));
						timecardDayToUpdate.setHourlyScaleRate(new BigDecimal(0.00));
					}
					if(timecardHeaderDto.getIsPayAtScaleRate() != null && timecardHeaderDto.getIsPayAtScaleRate() == 1) {
						timecardDayToUpdate.setPayRate(timecardDayDto.getScaleRate());
						timecardDayToUpdate.setHourlyOtRate(timecardDayDto.getHourlyScaleRate());
					} else {
						timecardDayToUpdate.setPayRate(timecardDayDto.getPayRate());
						timecardDayToUpdate.setHourlyOtRate(timecardDayDto.getHourlyOtRate());
					}
					
					if(timecardHeaderDto.getIsPayPremiumOt() != null && timecardHeaderDto.getIsPayPremiumOt() == 1) {
						timecardDayToUpdate.setOtPremiumBasedOn(timecardDayDto.getOtPremiumBasedOn());
					} else {
						timecardDayToUpdate.setOtPremiumBasedOn(new BigDecimal(0.00));
					}
					
					if(timecardDayDto.getCdRuleId() != null && timecardDayDto.getCdRuleId() > 0) {
						timecardDayToUpdate.setPensionHours(timecardDayDto.getPensionHours());
					} else {
						timecardDayToUpdate.setPensionHours(new BigDecimal(0.00));
					}
					
					break;
				}
			}
			
		}
		
		
		return updatedTimecardDayList;
		
	}
	
	/**
	 * Gets the Day of Week (DOW).
	 *
	 * @param i - day subscript
	 * @return DOW
	 */
	static public String getDOW(int i) {

		String[] dow = new String[] {"", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"};
		return dow[i];

	}
	
	//Get the grid Buttons
	static public CrewTimecardHeaderDto getGridButtonsInformation(CrewTimecardHeaderDto crewTimecardDto) {
		
		if(crewTimecardDto.getIsNonUnion() == null) crewTimecardDto.setIsNonUnion(0);
		if(crewTimecardDto.getIsHalfDayAllowed() == null) crewTimecardDto.setIsHalfDayAllowed(0);
		if(crewTimecardDto.getLocationId() == null) crewTimecardDto.setLocationId(0);
		if(crewTimecardDto.getProjectLocationId() == null) crewTimecardDto.setProjectLocationId(0);
		if(crewTimecardDto.getOccupationId() == null) crewTimecardDto.setOccupationId(0);
		if(crewTimecardDto.getIsVenueJobTitleDaySplit() == null) crewTimecardDto.setIsVenueJobTitleDaySplit(0);
		if(crewTimecardDto.getIsUnlockCommOccPayRates() == null) crewTimecardDto.setIsUnlockCommOccPayRates(0);
		if(crewTimecardDto.getIsPayPremiumOTBasedOn() == null) crewTimecardDto.setIsPayPremiumOTBasedOn(0);
		if(crewTimecardDto.getIsScaleOT() == null) crewTimecardDto.setIsScaleOT(0);
		if(crewTimecardDto.getIsPayPremiumOt() == null) crewTimecardDto.setIsPayPremiumOt(0);
		if(crewTimecardDto.getIsIgnorePremiumOT() == null) crewTimecardDto.setIsIgnorePremiumOT(0);
		if(crewTimecardDto.getHourlyOTRate() == null) crewTimecardDto.setHourlyOTRate(new BigDecimal(0.00));
		if(crewTimecardDto.getDistantGuaranteeHours() == null) crewTimecardDto.setDistantGuaranteeHours(new BigDecimal(0.00));
		if(crewTimecardDto.getIsVenueConstructTime() == null) crewTimecardDto.setIsVenueConstructTime(0);
		if(crewTimecardDto.getIsVenueMaintCostcodeTime() == null) crewTimecardDto.setIsVenueMaintCostcodeTime(0);
		
		List<TimecardDayDto>  timecardDayDtoList  = crewTimecardDto.getTimecardDayList();
		//Loop through for grid buttons enable and disable
		for(TimecardDayDto timecardDayDto : timecardDayDtoList) {
			
			if(timecardDayDto.getIsContractUnionHoliday() == null) timecardDayDto.setIsContractUnionHoliday(0);
			if(timecardDayDto.getIsHalfDay() == null) timecardDayDto.setIsHalfDay(0);
			if(timecardDayDto.getTimeIn() == null) timecardDayDto.setTimeIn(new BigDecimal(0.00));
			if(timecardDayDto.getTimeOut() == null) timecardDayDto.setTimeOut(new BigDecimal(0.00));
			if(timecardDayDto.getTk1Value() == null) timecardDayDto.setTk1Value("");
			if(timecardDayDto.getIsOnProd() == null) timecardDayDto.setIsOnProd(0);
			if(timecardDayDto.getTravelToLeave() == null) timecardDayDto.setTravelToLeave(new BigDecimal(0.00));
			if(timecardDayDto.getTravelToArrive() == null) timecardDayDto.setTravelToArrive(new BigDecimal(0.00));
			if(timecardDayDto.getTravelFromLeave() == null) timecardDayDto.setTravelFromLeave(new BigDecimal(0.00));
			if(timecardDayDto.getTravelFromArrive() == null) timecardDayDto.setTravelFromArrive(new BigDecimal(0.00));
			if(timecardDayDto.getSagMakeUpWardToIn() == null) timecardDayDto.setSagMakeUpWardToIn(new BigDecimal(0.00));
			if(timecardDayDto.getSagMakeUpWardToOut() == null) timecardDayDto.setSagMakeUpWardToOut(new BigDecimal(0.00));
			if(timecardDayDto.getSagMakeUpWardFromIn() == null) timecardDayDto.setSagMakeUpWardFromIn(new BigDecimal(0.00));
			if(timecardDayDto.getSagMakeUpWardFromOut() == null) timecardDayDto.setSagMakeUpWardFromOut(new BigDecimal(0.00));
			if(timecardDayDto.getIsNdb() == null) timecardDayDto.setIsNdb(0);
			if(timecardDayDto.getMeal2TimeIn() == null) timecardDayDto.setMeal2TimeIn(new BigDecimal(0.00));
			if(timecardDayDto.getMeal2TimeOut() == null) timecardDayDto.setMeal2TimeOut(new BigDecimal(0.00));
			if(timecardDayDto.getTravelHours() == null) timecardDayDto.setTravelHours(new BigDecimal(0.00));
			if(timecardDayDto.getUnPaidTravelHoursFrom() == null) timecardDayDto.setUnPaidTravelHoursFrom(new BigDecimal(0.00));
			if(timecardDayDto.getUnPaidTravelHoursTo() == null) timecardDayDto.setUnPaidTravelHoursTo(new BigDecimal(0.00));
			if(timecardDayDto.getTimeSetDismissal() == null) timecardDayDto.setTimeSetDismissal(new BigDecimal(0.00));
			if(timecardDayDto.getIsWaiveNp() == null) timecardDayDto.setIsWaiveNp(0);
			if(timecardDayDto.getRvHoursOverride() == null) timecardDayDto.setRvHoursOverride(new BigDecimal(0.00));
			if(timecardDayDto.getRvHours() == null) timecardDayDto.setRvHours(new BigDecimal(0.00));
			if(timecardDayDto.getOccupationId() == null) timecardDayDto.setOccupationId(0);
			if(timecardDayDto.getProjectLocationId() == null) timecardDayDto.setProjectLocationId(0);
			if(timecardDayDto.getLocationId() == null) timecardDayDto.setLocationId(0);
			if(timecardDayDto.getPayRate() == null) timecardDayDto.setPayRate(new BigDecimal(0.00));
			if(timecardDayDto.getWorkZone() == null) timecardDayDto.setWorkZone("");
			if(timecardDayDto.getHourlyOtRate() == null) timecardDayDto.setHourlyOtRate(new BigDecimal(0.00));
			if(timecardDayDto.getVenueHighMaintenance() == null) timecardDayDto.setVenueHighMaintenance(new BigDecimal(0.00));
			if(timecardDayDto.getVenueConstructMaintenance() == null) timecardDayDto.setVenueConstructMaintenance(new BigDecimal(0.00));
			if(timecardDayDto.getVenueRiggingMaintenance() == null) timecardDayDto.setVenueRiggingMaintenance(new BigDecimal(0.00));
			if(timecardDayDto.getVenueBaseMaintenance100() == null) timecardDayDto.setVenueBaseMaintenance100(new BigDecimal(0.00));
			if(timecardDayDto.getVenueBaseMaintenance150() == null) timecardDayDto.setVenueBaseMaintenance150(new BigDecimal(0.00));
			if(timecardDayDto.getVenueBaseMaintenance200() == null) timecardDayDto.setVenueBaseMaintenance200(new BigDecimal(0.00));
			if(timecardDayDto.getVenueLoading100() == null) timecardDayDto.setVenueLoading100(new BigDecimal(0.00));
			if(timecardDayDto.getVenueLoading150() == null) timecardDayDto.setVenueLoading150(new BigDecimal(0.00));
			if(timecardDayDto.getVenueLoading200() == null) timecardDayDto.setVenueLoading200(new BigDecimal(0.00));
			if(timecardDayDto.getIsVenueMealPaid() == null) timecardDayDto.setIsVenueMealPaid(0);
			if(timecardDayDto.getJob100() == null) timecardDayDto.setJob100(new BigDecimal(0.00));
			if(timecardDayDto.getJob150() == null) timecardDayDto.setJob150(new BigDecimal(0.00));
			if(timecardDayDto.getJob200() == null) timecardDayDto.setJob200(new BigDecimal(0.00));
			
			
			
			//check for holiday button
			if(timecardDayDto.getIsContractUnionHoliday() == 1) {
				crewTimecardDto.setIsHolidayFound(1);
			} else {
				crewTimecardDto.setIsHolidayFound(0);
			}
			//check for halfday button
			if(crewTimecardDto.getIsNonUnion() == 1) {
				timecardDayDto.setIsHalfDay(0);
			} else {
				//Only Unions can have half days 
				if(crewTimecardDto.getIsHalfDayAllowed() == 1) {
					if(timecardDayDto.getIsHalfDay() == 1) {
						crewTimecardDto.setIsHalfDayFound(1);
					} else {
						crewTimecardDto.setIsHalfDayFound(0);
					}
				} else {
					timecardDayDto.setIsHalfDay(0);
				}
			}
			//check for work status button
			if(timecardDayDto.getWorkStatus() != null && (timecardDayDto.getWorkStatus().compareTo(" ") > 0)) {
				crewTimecardDto.setIsWorkStatusFound(1);
			} else {
				crewTimecardDto.setIsWorkStatusFound(0);
			}
			
			if((timecardDayDto.getWorkStatus() != null && timecardDayDto.getWorkStatus().compareTo(" ") > 0)
				|| ( timecardDayDto.getTimeIn().doubleValue() > 0 || timecardDayDto.getTimeOut().doubleValue() > 0 || timecardDayDto.getTk1Value().compareTo(" ") > 0)	
			) {
				//check for on prod button
				if(timecardDayDto.getIsOnProd() == 1 && !crewTimecardDto.getClientType().equalsIgnoreCase("COMMERCIAL") && !(crewTimecardDto.getClientType().equalsIgnoreCase("VENUE") || crewTimecardDto.getTimecardType().equalsIgnoreCase("VENUE")) ) {
					crewTimecardDto.setIsOnProductionFound(1);
				} else {
					crewTimecardDto.setIsOnProductionFound(0);
				}
				
				////check for workZone button
				if(timecardDayDto.getWorkZone() != null && timecardDayDto.getWorkZone().compareTo(" ") < 0) {
					crewTimecardDto.setIsWorkZoneFound(1);
				} else {
					crewTimecardDto.setIsWorkZoneFound(0);
				}
				
				//check for client production job number
				if(timecardDayDto.getClientProductionJobNumberId() != null && timecardDayDto.getClientProductionJobNumberId() != crewTimecardDto.getClientProductionJobNumberId() ) {
					timecardDayDto.setClientProductionJobNumberId(crewTimecardDto.getClientProductionJobNumberId());
				} else {
					timecardDayDto.setClientProductionJobNumberId(0);
				}
				
				//check for travel times button
				if((timecardDayDto.getTravelToLeave() != null && timecardDayDto.getTravelToLeave().doubleValue() != 0)
					|| (timecardDayDto.getTravelToArrive() != null && timecardDayDto.getTravelToArrive().doubleValue() != 0)
					|| (timecardDayDto.getTravelFromLeave()!= null && timecardDayDto.getTravelFromLeave().doubleValue() != 0)
					|| (timecardDayDto.getTravelFromArrive() != null && timecardDayDto.getTravelFromArrive().doubleValue() != 0)
					) {
					crewTimecardDto.setIsTravelTimesFound(1);
				} else {
					crewTimecardDto.setIsTravelTimesFound(0);
				}
				//check for makeup button
				if((timecardDayDto.getSagMakeUpWardToIn() != null && timecardDayDto.getSagMakeUpWardToIn().doubleValue() != 0)
						|| (timecardDayDto.getSagMakeUpWardToOut() != null && timecardDayDto.getSagMakeUpWardToOut().doubleValue() != 0)
						|| (timecardDayDto.getSagMakeUpWardFromIn() != null && timecardDayDto.getSagMakeUpWardFromIn().doubleValue() != 0)
						|| (timecardDayDto.getSagMakeUpWardFromOut() != null && timecardDayDto.getSagMakeUpWardFromOut().doubleValue() != 0)
						) {
					crewTimecardDto.setIsMakeupFound(1);
				} else {
					crewTimecardDto.setIsMakeupFound(0);
				}
				
				//check for ndb button
				if(timecardDayDto.getIsNdb() != null && timecardDayDto.getIsNdb() != 1) {
					crewTimecardDto.setIsNdbFound(1);
				} else {
					crewTimecardDto.setIsNdbFound(0);
				}
				
				//check for meal 2 button
				if((timecardDayDto.getMeal2TimeIn() != null && timecardDayDto.getMeal2TimeIn().doubleValue() > 0)
					|| (timecardDayDto.getMeal2TimeOut() != null && timecardDayDto.getMeal2TimeOut().doubleValue() > 0)	
						) {
					crewTimecardDto.setIsMeal2Found(1);
				} else {
					crewTimecardDto.setIsMeal2Found(0);
				}
				
				//check for grace button
				if((timecardDayDto.getIsApplyGracePeriod1() != null && timecardDayDto.getIsApplyGracePeriod1() == 1)
						|| (timecardDayDto.getIsApplyGracePeriod2() != null && timecardDayDto.getIsApplyGracePeriod2() == 1)
						|| (timecardDayDto.getIsApplyWrapPeriod() != null && timecardDayDto.getIsApplyWrapPeriod() == 1)
						) {
					crewTimecardDto.setIsGraceFound(1);
				} else {
					crewTimecardDto.setIsGraceFound(0);
				}
				
				//check for grace button
				if(crewTimecardDto.getIsAllowWalkingMeals() != null && (timecardDayDto.getIsWalkingMeal1() != null || timecardDayDto.getIsWalkingMeal2() != null )) {
					crewTimecardDto.setIsWalkingFound(1);
				} else {
					crewTimecardDto.setIsWalkingFound(0);
				}
				//check for travel hours button
				if(!crewTimecardDto.getUnionId().contains("DGA") 
						&& (crewTimecardDto.getIsHideDriveTime() != null && crewTimecardDto.getIsHideDriveTime() != 1)
						&& (timecardDayDto.getTravelHours() != null && timecardDayDto.getTravelHours().doubleValue() != 0)) {
					crewTimecardDto.setIsTravelHoursFound(1);
				} else {
					crewTimecardDto.setIsTravelHoursFound(0);
				}
				
				//check for unpaid travel hours button
				if((timecardDayDto.getUnPaidTravelHoursFrom() != null && timecardDayDto.getUnPaidTravelHoursFrom().doubleValue() != 0)
					|| (timecardDayDto.getUnPaidTravelHoursTo() != null && timecardDayDto.getUnPaidTravelHoursTo().doubleValue() != 0)	
						) {
					crewTimecardDto.setIsUnpaidTravelHoursFound(1);
				} else {
					crewTimecardDto.setIsUnpaidTravelHoursFound(0);
				}
				
				//check for set dismissal button
				if((timecardDayDto.getTimeSetDismissal() != null || timecardDayDto.getTimeSetDismissal().doubleValue() != 0 )) {
					crewTimecardDto.setIsSetDismissalFound(1);
				} else {
					crewTimecardDto.setIsSetDismissalFound(0);
				}
				
				//crewTimecardDto.getIsOptionToWaiveMp().equals(1);
				//(new Integer(1)).equals(crewTimecardDto.getIsOptionToWaiveMp())
				//check for waive mp button
				if(crewTimecardDto.getIsOptionToWaiveMp() != null && crewTimecardDto.getIsOptionToWaiveMp() != 1) {
					timecardDayDto.setIsWaiveMp1(0);
					timecardDayDto.setIsWaiveMp2(0);
				} else {
					timecardDayDto.setIsWaiveMp1(1);
					timecardDayDto.setIsWaiveMp2(1);
					if((timecardDayDto.getIsWaiveMp1() != null && timecardDayDto.getIsWaiveMp1() == 1)
							|| (timecardDayDto.getIsWaiveMp2() != null && timecardDayDto.getIsWaiveMp2() == 1)
							) {
						crewTimecardDto.setIsWaiveMPFound(1);
					} else {
						crewTimecardDto.setIsWaiveMPFound(0);
					}
				}
				
				//check for waive np button
				if((timecardDayDto.getIsWaiveNp() != null || timecardDayDto.getIsWaiveNp() != 0 )) {
					crewTimecardDto.setIsWaiveNPFound(1);
				} else {
					crewTimecardDto.setIsWaiveNPFound(0);
				}
				
				//check for waive 150 button
				if((timecardDayDto.getIsWaive150() != null || timecardDayDto.getIsWaive150() == 1 )) {
					crewTimecardDto.setIsWaive150Found(1);
				} else {
					crewTimecardDto.setIsWaive150Found(0);
				}
				
				//check for force hours
				if(timecardDayDto.getRvHoursOverride() != null && timecardDayDto.getRvHoursOverride().doubleValue() > 0) {
					crewTimecardDto.setIsForceHoursFound(1);
				} else {
					if(timecardDayDto.getRvHours() != null && timecardDayDto.getRvHours().doubleValue() > 0) {
						crewTimecardDto.setIsForceFound(1);
					} else {
						crewTimecardDto.setIsForceFound(0);
					}
				}
				
				////check for work location button
				if(timecardDayDto.getLocationId() > 0 && crewTimecardDto.getLocationId() > 0 
						&& ((timecardDayDto.getLocationId() != crewTimecardDto.getLocationId())
							|| (timecardDayDto.getProjectLocationId() != crewTimecardDto.getProjectLocationId())	
								)
						) {
					crewTimecardDto.setIsLocationFound(1);
				} else {
					crewTimecardDto.setIsLocationFound(0);
				}
				
			////check for occupation button
				if(timecardDayDto.getOccupationId() > 0  
						&& (!(timecardDayDto.getOccupationId().equals(crewTimecardDto.getOccupationId())))
						&& timecardDayDto.getOccupationId() != null
						) {
					crewTimecardDto.setIsOccFound(1);
				} else {
					if(crewTimecardDto.getIsVenueJobTitleDaySplit() == 1) {
						crewTimecardDto.setIsOccFound(1);
					}
				}
				
				//
				if(crewTimecardDto.getClientType().equalsIgnoreCase("COMMERCIAL")
					&& 	crewTimecardDto.getIsUnlockCommOccPayRates() != 1
					&& (timecardDayDto.getOccupationId() == null || timecardDayDto.getOccupationId().equals(crewTimecardDto.getOccupationId()))
						) {
					timecardDayDto.setPayRate(new BigDecimal(0.00)); //negotiation rate
					timecardDayDto.setScaleOtRate(new BigDecimal(0.00));
					timecardDayDto.setGuaranteeHours(new BigDecimal(0.00));
				} else {
					if(timecardDayDto.getPayRate().doubleValue() > 0
							&& timecardDayDto.getPayRate() != crewTimecardDto.getNegotiationRate()
							&& (timecardDayDto.getPayRate() != crewTimecardDto.getDistantPayRate()
							|| !timecardDayDto.getWorkZone().equals("DISTANT"))
							) {
						crewTimecardDto.setIsOccFound(1);
					}
					if(crewTimecardDto.getIsScaleOT() != 1) {
						if(crewTimecardDto.getIsPayPremiumOt() == 1) {
							if(timecardDayDto.getGuaranteeHours().doubleValue() > 0) {
								//crewTimecardDto.setIsPayPremiumOTBasedOn(timecardDayDto.getGuaranteeHours());
							} else {
								crewTimecardDto.setIsPayPremiumOTBasedOn(0);
							}
						} else {
							crewTimecardDto.setIsPayPremiumOTBasedOn(0);
						}
					} else {
						crewTimecardDto.setIsPayPremiumOTBasedOn(0);
					}
					
					if(crewTimecardDto.getIsScaleOT() == 1) {
						if((crewTimecardDto.getIsIgnorePremiumOT() ==  0 && crewTimecardDto.getIsPayPremiumOt() == 1)
								|| crewTimecardDto.getIsForcePremOtBased10() == 1
								) {
							timecardDayDto.setScaleOtRate(new BigDecimal(0.00));
						} else {
							if(timecardDayDto.getHourlyOtRate().doubleValue() > 0
									&& timecardDayDto.getHourlyOtRate() != crewTimecardDto.getHourlyOTRate()
									) {
								crewTimecardDto.setIsOccFound(1);
								timecardDayDto.setScaleOtRate(timecardDayDto.getHourlyOtRate());
							} else {
								timecardDayDto.setScaleOtRate(new BigDecimal(0.00));
							}
						}
					}
					
					if(timecardDayDto.getGuaranteeHours().doubleValue() > 0) {
						if(timecardDayDto.getWorkZone().equalsIgnoreCase("DISTANT") && crewTimecardDto.getDistantGuaranteeHours().doubleValue() > 0) {
							if(timecardDayDto.getGuaranteeHours() != crewTimecardDto.getDistantGuaranteeHours()
									&& timecardDayDto.getGuaranteeHours() != crewTimecardDto.getGuaranteeHours()
									) {
								crewTimecardDto.setIsOccFound(1);
								timecardDayDto.setGuaranteeHours(timecardDayDto.getGuaranteeHours());
							} else {
								timecardDayDto.setGuaranteeHours(new BigDecimal(0.00));
							}
						} else {
							if(timecardDayDto.getGuaranteeHours() != crewTimecardDto.getGuaranteeHours()) {
								crewTimecardDto.setIsOccFound(1);
								timecardDayDto.setGuaranteeHours(timecardDayDto.getGuaranteeHours());
							} else {
								timecardDayDto.setGuaranteeHours(new BigDecimal(0.00));
							}
						}
					} else {
						timecardDayDto.setGuaranteeHours(new BigDecimal(0.00));
					}
				}
				
				//Check for Tracking key found
				if((timecardDayDto.getTk1Value() != null  && !timecardDayDto.getTk1Value().equalsIgnoreCase(crewTimecardDto.getTk1Value()))
					|| (timecardDayDto.getTk2Value() != null  && !timecardDayDto.getTk2Value().equalsIgnoreCase(crewTimecardDto.getTk2Value()))
					|| (timecardDayDto.getTk3Value() != null  && !timecardDayDto.getTk3Value().equalsIgnoreCase(crewTimecardDto.getTk3Value()))
					|| (timecardDayDto.getTk4Value() != null  && !timecardDayDto.getTk4Value().equalsIgnoreCase(crewTimecardDto.getTk4Value()))
					|| (timecardDayDto.getTk5Value() != null  && !timecardDayDto.getTk5Value().equalsIgnoreCase(crewTimecardDto.getTk5Value()))
					|| (timecardDayDto.getTk6Value() != null  && !timecardDayDto.getTk6Value().equalsIgnoreCase(crewTimecardDto.getTk6Value()))
					|| (timecardDayDto.getTk7Value() != null  && !timecardDayDto.getTk7Value().equalsIgnoreCase(crewTimecardDto.getTk7Value()))
					|| (timecardDayDto.getTk8Value() != null  && !timecardDayDto.getTk8Value().equalsIgnoreCase(crewTimecardDto.getTk8Value()))
					|| (timecardDayDto.getTk9Value() != null  && !timecardDayDto.getTk9Value().equalsIgnoreCase(crewTimecardDto.getTk9Value()))
					|| (timecardDayDto.getTk10Value() != null  && !timecardDayDto.getTk10Value().equalsIgnoreCase(crewTimecardDto.getTk10Value()))
						) {
					crewTimecardDto.setIsTrackingKeyFound(1);
				} else {
					crewTimecardDto.setIsTrackingKeyFound(0);
				}
				
				//check for venue maintenace button
				if(crewTimecardDto.getIsVenueConstructTime() == 1 && crewTimecardDto.getIsVenueMaintCostcodeTime() == 1 
						&& (timecardDayDto.getVenueHighMaintenance().doubleValue() > 0 || timecardDayDto.getVenueConstructMaintenance().doubleValue() > 0)) {
					crewTimecardDto.setIsMaintFound(1);
				}
				if(crewTimecardDto.getIsVenueRiggingTime() == 1 && crewTimecardDto.getIsVenueMaintCostcodeTime() == 1 && timecardDayDto.getVenueRiggingMaintenance().doubleValue() > 0 ) {
					crewTimecardDto.setIsMaintFound(1);
				}
				if(crewTimecardDto.getIsVenueMaintCostcodeTime() == 1 && 
				(timecardDayDto.getVenueBaseMaintenance100().doubleValue() > 0 || 
				 timecardDayDto.getVenueBaseMaintenance150().doubleValue() > 0 || 
				 timecardDayDto.getVenueBaseMaintenance200().doubleValue() > 0)) {
					crewTimecardDto.setIsMaintFound(1);
				}
				//check for loading button 
				if(timecardDayDto.getVenueLoading100().doubleValue() > 0 || 
				   timecardDayDto.getVenueLoading150().doubleValue() > 0 || 
				   timecardDayDto.getVenueLoading200().doubleValue() > 0 ||
				   timecardDayDto.getIsVenueMealPaid() == 1
				   ) {
					crewTimecardDto.setIsLoadingFound(1);
				} else {
					crewTimecardDto.setIsLoadingFound(0);
				}
				
				//check for day split button
				if(timecardDayDto.getJob100().doubleValue() > 0 ||
					timecardDayDto.getJob150().doubleValue() > 0 ||
					timecardDayDto.getJob200().doubleValue() > 0
				) {
					crewTimecardDto.setIsDaySplitFound(1);
				} else {
					crewTimecardDto.setIsDaySplitFound(0);
				}
				
				
			} else {
				timecardDayDto.setWorkStatus("");
				timecardDayDto.setWorkZone("");
				timecardDayDto.setClientProductionJobNumberId(null);
				timecardDayDto.setTravelToLeave(new BigDecimal(0.00));
				timecardDayDto.setTravelToArrive(new BigDecimal(0.00));
				timecardDayDto.setSagMakeUpWardToIn(new BigDecimal(0.00));
				timecardDayDto.setSagMakeUpWardToOut(new BigDecimal(0.00));
				timecardDayDto.setTimeIn(new BigDecimal(0.00));
				timecardDayDto.setMeal1TimeOut(new BigDecimal(0.00));
				timecardDayDto.setMeal1TimeIn(new BigDecimal(0.00));
				timecardDayDto.setMeal2TimeIn(new BigDecimal(0.00));
				timecardDayDto.setMeal2TimeOut(new BigDecimal(0.00));
				timecardDayDto.setIsWalkingMeal1(0);
				timecardDayDto.setIsWalkingMeal2(0);
				timecardDayDto.setTimeOut(new BigDecimal(0.00));
				timecardDayDto.setSagMakeUpWardFromIn(new BigDecimal(0.00));
				timecardDayDto.setSagMakeUpWardFromOut(new BigDecimal(0.00));
				timecardDayDto.setSagMakeUpWardToIn(new BigDecimal(0.00));
				timecardDayDto.setSagMakeUpWardToOut(new BigDecimal(0.00));
				timecardDayDto.setIsWet(0);
				timecardDayDto.setIsSmoke(0);
				timecardDayDto.setIsSnow(0);
				timecardDayDto.setIsDust(0);
				timecardDayDto.setIsWig(0);
				timecardDayDto.setBump(new BigDecimal(0.00));
				timecardDayDto.setAllowance(new BigDecimal(0.00));
				timecardDayDto.setOtherAdjustment(new BigDecimal(0.00));
				timecardDayDto.setTravelHours(new BigDecimal(0.00));
				timecardDayDto.setUnPaidTravelHoursFrom(new BigDecimal(0.00));
				timecardDayDto.setUnPaidTravelHoursTo(new BigDecimal(0.00));
				timecardDayDto.setTimeSetDismissal(new BigDecimal(0.00));
				timecardDayDto.setIsWaiveMp1(0);
				timecardDayDto.setIsWaiveMp2(0);
				timecardDayDto.setIsWaiveNp(0);
				timecardDayDto.setIsWaive150(0);
				timecardDayDto.setRvHours(new BigDecimal(0.00));
				timecardDayDto.setRvHoursOverride(new BigDecimal(0.00));
				timecardDayDto.setLocationId(0);
				timecardDayDto.setOccupationId(0);
				timecardDayDto.setScaleOtRate(new BigDecimal(0.00));
				timecardDayDto.setPayRate(new BigDecimal(0.00));
				timecardDayDto.setGuaranteeHours(new BigDecimal(0.00));
				
				 //Batch Defaults
				//check for on prod button
				if(timecardDayDto.getIsOnProd() == 1) {
					crewTimecardDto.setIsOnProductionFound(1);
				} else {
					crewTimecardDto.setIsOnProductionFound(0);
				}
				
				//check for client production job number
				if(timecardDayDto.getClientProductionJobNumberId() != null && timecardDayDto.getClientProductionJobNumberId() != crewTimecardDto.getClientProductionJobNumberId() ) {
					timecardDayDto.setClientProductionJobNumberId(crewTimecardDto.getClientProductionJobNumberId());
				} else {
					timecardDayDto.setClientProductionJobNumberId(0);
				}
				
				if(!crewTimecardDto.getClientType().equalsIgnoreCase("COMMERCIAL") && !crewTimecardDto.getClientType().equalsIgnoreCase("VENUE")) {
					if(timecardDayDto.getWorkZone().compareTo(" ") <= 0 && crewTimecardDto.getDefaultWorkZone().compareTo(" ") > 0) {
						//Default Work Zone for new TCs
						timecardDayDto.setWorkZone(crewTimecardDto.getDefaultWorkZone());
						crewTimecardDto.setIsWorkZoneFound(1);
					}
					//Default On Prod for new TCs
					timecardDayDto.setIsOnProd((crewTimecardDto.getIsDefaultOnProd().equals(1) ? 1 : 0));
					crewTimecardDto.setIsOnProductionFound((crewTimecardDto.getIsDefaultOnProd().equals(1) ? 1 : 0));
				}
				
				//check for grace button
				if((timecardDayDto.getIsApplyGracePeriod1() != null && timecardDayDto.getIsApplyGracePeriod1() == 1)
						|| (timecardDayDto.getIsApplyGracePeriod2() != null && timecardDayDto.getIsApplyGracePeriod2() == 1)
						|| (timecardDayDto.getIsApplyWrapPeriod() != null && timecardDayDto.getIsApplyWrapPeriod() == 1)
						) {
					crewTimecardDto.setIsGraceFound(1);
				} else {
					crewTimecardDto.setIsGraceFound(0);
				}
				
				//check for ndb button
				if(timecardDayDto.getIsNdb() != null && timecardDayDto.getIsNdb() != 1) {
					crewTimecardDto.setIsNdbFound(1);
				} else {
					crewTimecardDto.setIsNdbFound(0);
				}
			}
			
		}
		
		//End loop for grid buttons
		return crewTimecardDto;
	}
	
	//default setting of day info
	public CrewTimecardHeaderDto initDayInfo (CrewTimecardHeaderDto crewTimecardHeader) throws Exception {
		List<TimecardDayDto> timecardDayDtoList = new ArrayList<TimecardDayDto>();
		int noOfDays = 7;
		SimpleDateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
		Calendar cal = Calendar.getInstance();
		Date date = formatter.parse(crewTimecardHeader.getStartOfWeek());
		if(crewTimecardHeader.getTimecardSOW().equals("SUNPRIOR") && !crewTimecardHeader.getTimecardType().equals("HRC")) {
			date = formatter.parse(crewTimecardHeader.getStartOfWeek());
			cal.setTime(date);
			int dow = cal.get(Calendar.DAY_OF_WEEK)-1;
			if (dow != 0) {
				date = new Date(date.getTime() - (dow*24*3600000));
				crewTimecardHeader.setStartOfWeek(formatter.format(new Date(date.getTime())));
			}
		}
		
		for(int i = 0 ; i < noOfDays; i++) {
			cal.setTime(date);
			int day = cal.get(Calendar.DAY_OF_WEEK);
			TimecardDayDto timecardDayDto = new TimecardDayDto();
			timecardDayDto.setStartOfWeek(crewTimecardHeader.getStartOfWeek());
			timecardDayDto.setGridIndex(i);
			timecardDayDto.setGridDayOfWeek(day);
			timecardDayDto.setGridDayNumber(0);
			timecardDayDto.setGridWorkDay(0);
			timecardDayDto.setGridDate(formatter.format(date));
			timecardDayDto.setIsContractUnionHoliday(0);
			timecardDayDto.setPayRate(new BigDecimal(0.00));
			timecardDayDto.setScaleOtRate(new BigDecimal(0.00));
			timecardDayDto.setHourlyPayRate(new BigDecimal(0.00));
			timecardDayDto.setHourlyOtRate(new BigDecimal(0.00));
			timecardDayDto.setHourlyScaleRate(new BigDecimal(0.00));
			timecardDayDto.setOtPremiumBasedOn(new BigDecimal(0.00));
			timecardDayDto.setGuaranteeHours(new BigDecimal(0.00));
			timecardDayDto.setSagMakeUpWardFromIn(new BigDecimal(0.00));
			timecardDayDto.setSagMakeUpWardFromOut(new BigDecimal(0.00));
			timecardDayDto.setSagMakeUpWardToIn(new BigDecimal(0.00));
			timecardDayDto.setSagMakeUpWardToOut(new BigDecimal(0.00));
			timecardDayDto.setSagNudePay(new BigDecimal(0.00));
			timecardDayDto.setSagSmokePay(new BigDecimal(0.00));
			timecardDayDto.setSagStuntAdjustment(new BigDecimal(0.00));
			timecardDayDto.setSagWardrobe(new BigDecimal(0.00));
			timecardDayDto.setSagWetPay(new BigDecimal(0.00));
			timecardDayDto.setTimeIn(new BigDecimal(0.00));
			timecardDayDto.setTimeOut(new BigDecimal(0.00));
			timecardDayDto.setTimeSetDismissal(new BigDecimal(0.00));
			timecardDayDto.setNdbTimeIn(new BigDecimal(0.00));
			timecardDayDto.setNdbTimeOut(new BigDecimal(0.00));
			timecardDayDto.setMeal1TimeIn(new BigDecimal(0.00));
			timecardDayDto.setMeal1TimeOut(new BigDecimal(0.00));
			timecardDayDto.setMeal2TimeIn(new BigDecimal(0.00));
			timecardDayDto.setMeal2TimeOut(new BigDecimal(0.00));
			timecardDayDto.setTravelFromArrive(new BigDecimal(0.00));
			timecardDayDto.setTravelFromLeave(new BigDecimal(0.00));
			timecardDayDto.setTravelHours(new BigDecimal(0.00));
			timecardDayDto.setTravelToArrive(new BigDecimal(0.00));
			timecardDayDto.setTravelToLeave(new BigDecimal(0.00));
			timecardDayDto.setUnPaidTravelHoursFrom(new BigDecimal(0.00));
			timecardDayDto.setUnPaidTravelHoursTo(new BigDecimal(0.00));
			timecardDayDto.setUnWorkedPaidHours(new BigDecimal(0.00));
			timecardDayDto.setRvHours(new BigDecimal(0.00));
			timecardDayDto.setRvHoursOverride(new BigDecimal(0.00));
			timecardDayDto.setBump(new BigDecimal(0.00));
			timecardDayDto.setProdFee(new BigDecimal(0.00));
			timecardDayDto.setProdFeeCap(new BigDecimal(0.00));
			timecardDayDto.setProdFeeUnits("");
			timecardDayDto.setDistantProdFee(new BigDecimal(0.00));
			timecardDayDto.setDistantProdFeeCap(new BigDecimal(0.00));
			timecardDayDto.setAllowance(new BigDecimal(0.00));
			timecardDayDto.setOtherAdjustment(new BigDecimal(0.00));
			timecardDayDto.setPensionHours(new BigDecimal(0.00));
			timecardDayDto.setActualUnPaidTravelHours(new BigDecimal(0.00));
			timecardDayDto.setVenueHighHours(new BigDecimal(0.00));
			timecardDayDto.setVenueHighMaintenance(new BigDecimal(0.00));
			timecardDayDto.setVenueConstructHours(new BigDecimal(0.00));
			timecardDayDto.setVenueConstructMaintenance(new BigDecimal(0.00));
			timecardDayDto.setVenueRiggingHours(new BigDecimal(0.00));
			timecardDayDto.setVenueRiggingMaintenance(new BigDecimal(0.00));
			timecardDayDto.setVenueLoading100(new BigDecimal(0.00));
			timecardDayDto.setVenueLoading150(new BigDecimal(0.00));
			timecardDayDto.setVenueLoading200(new BigDecimal(0.00));
			timecardDayDto.setJob100(new BigDecimal(0.00));
			timecardDayDto.setJob150(new BigDecimal(0.00));
			timecardDayDto.setJob200(new BigDecimal(0.00));
			timecardDayDto.setPunchTimeIn(new BigDecimal(0.00));
			timecardDayDto.setPunchTimeMeal1In(new BigDecimal(0.00));
			timecardDayDto.setPunchTimeMeal1Out(new BigDecimal(0.00));
			timecardDayDto.setPunchTimeOut(new BigDecimal(0.00));
			timecardDayDto.setVenueBaseMaintenance100(new BigDecimal(0.00));
			timecardDayDto.setVenueBaseMaintenance150(new BigDecimal(0.00));
			timecardDayDto.setVenueBaseMaintenance200(new BigDecimal(0.00));
			timecardDayDto.setWorked1xHours(new BigDecimal(0.00));
			timecardDayDto.setWorkedAllHours(new BigDecimal(0.00));
			timecardDayDto.setPaid1xHours(new BigDecimal(0.00));
			timecardDayDto.setPaidAllHours(new BigDecimal(0.00));
			timecardDayDto.setSickOrVacationHours(new BigDecimal(0.00));
			timecardDayDto.setScaleRate(new BigDecimal(0.00));
			timecardDayDto.setMpAmount(new BigDecimal(0.00));
			timecardDayDto.setNpAmount(new BigDecimal(0.00));
			timecardDayDto.setNp1xAmount(new BigDecimal(0.00));
			timecardDayDto.setHourlyPayRate(new BigDecimal(0.00));
			timecardDayDto.setIsWork(0);
			timecardDayDto.setIsIdle(0);
			timecardDayDto.setIsTravel(0);
			timecardDayDto.setIsOnProd(0);
			timecardDayDto.setIsNdb(0);
			timecardDayDto.setIsWalkingMeal1(0);
			timecardDayDto.setIsWalkingMeal2(0);
			timecardDayDto.setIsWaiveMp1(0);
			timecardDayDto.setIsWaiveMp2(0);
			timecardDayDto.setIsWaive150(0);
			timecardDayDto.setIsWaiveNp(0);
			timecardDayDto.setIsWet(0);
			timecardDayDto.setIsWig(0);
			timecardDayDto.setIsSnow(0);
			timecardDayDto.setIsSmoke(0);
			timecardDayDto.setIsDust(0);
			timecardDayDto.setIsMakeup(0);
			timecardDayDto.setIsAdditionalSpot(0);
			timecardDayDto.setIsPhotoDouble(0);
			timecardDayDto.setIsIntegration(0);
			timecardDayDto.setIsForeignUse(0);
			timecardDayDto.setIsDayEndedInGold(0);
			timecardDayDto.setIsApplyGracePeriod1(0);
			timecardDayDto.setIsApplyGracePeriod2(0);
			timecardDayDto.setIsApplyWrapPeriod(0);
			timecardDayDto.setIsVenueMealPaid(0);
			timecardDayDto.setIsTruckLoadingBump(0);
			timecardDayDtoList.add(i, timecardDayDto);
			Date newDate = new Date(date.getTime() + (24*3600000));
			date = new Date(newDate.getTime());
		}
		
		 crewTimecardHeader.setTimecardDayList(timecardDayDtoList);
		 return crewTimecardHeader;
	}
	
	public void setCrewTimecardDao(CrewTimecardDao crewTimecardDao) {
		this.crewTimecardDao = crewTimecardDao;
	}

}
