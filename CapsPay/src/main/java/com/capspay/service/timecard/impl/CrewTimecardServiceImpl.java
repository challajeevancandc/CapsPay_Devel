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
import org.apache.commons.lang.time.DateUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.GrossDto;
import com.capspay.dto.timecard.TimecardDayDto;
import com.capspay.dto.timecard.TimecardDetailDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.service.projects.BatchService;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.utils.ApplicationConstants;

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
							timecardDayDto.setIsProduction(1);
							timecardDayDto.setWorkStatus("Work");
							timecardDayDto.setWorkStatusDescription("Shoot");
							timecardDayDto.setWorkZone(batchDefault.getWorkZone());
							timecardDayDto.setIsNdb(batchDefault.getIsNdbFlag().equals("1") ? 1 : 0);
							timecardDayDto.setNdbTimeIn(batchDefault.getCrewCallTime());
							timecardDayDto.setNdbTimeOut(batchDefault.getCrewCallTime());
							timecardDayDto.setIsWalkingMeal2(batchDefault.getIsWalkingMeal());
							timecardDayDto.setIsApplyGracePeriod1(batchDefault.getIsGraceMeal1());
							timecardDayDto.setIsApplyGracePeriod2(batchDefault.getIsGraceMeal2());
							timecardDayDto.setIsApplyWrapPeriod(batchDefault.getIsGraceWrap());
							timecardDayDto.setTimeIn(ZERO);
							timecardDayDto.setSickOrVacation("");
							timecardDayDto.setSickOrVacationHours(ZERO);
							
							if("VENUE".equalsIgnoreCase(crewTimecardDto.getTimecardType())) {
								timecardDayDto.setIsProduction(0);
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
								if(batchDefault.getTimeOut() == null) batchDefault.setTimeOut(ZERO);
								if(batchDefault.getTimeOut().doubleValue() > 0 ) {
									timecardDayDto.setWorkStatusDescription("Work");
								} else {
									if(timecardDayDto.getIsHoliday() == null) timecardDayDto.setIsHoliday(0); 
									if(timecardDayDto.getIsHoliday().equals(1)) {
										timecardDayDto.setWorkStatus("HOL");
										timecardDayDto.setWorkStatusDescription("Holiday");
									} else {
										timecardDayDto.setWorkStatus("");
										timecardDayDto.setWorkStatusDescription("");
									}
								}
								
							}
							
							defaultsApplied = true;
							break;
						}
					}
					
					if (!defaultsApplied) {
						//No Default for this Day
						timecardDayDto.setIsProduction(0);
						timecardDayDto.setWorkStatus("");
						timecardDayDto.setWorkStatusDescription("");
						timecardDayDto.setWorkZone("");
						timecardDayDto.setIsNdb(0);
						timecardDayDto.setNdbTimeIn(ZERO);
						timecardDayDto.setNdbTimeOut(ZERO);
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
					crewTimecardDto.setNegotiationRate(ZERO); 
					crewTimecardDto.setHourlyPayRate(ZERO);
					crewTimecardDto.setRateUnit("");
					crewTimecardDto.setIsPayPremiumOt(crewTimecardDto.getIsAllowPremiumOT());  //Use Batch Default 
					crewTimecardDto.setIsPayPremiumOTBasedOn(0);
					crewTimecardDto.setHourlyOTRate(ZERO);
					crewTimecardDto.setMinCallHours(ZERO);
					crewTimecardDto.setGuaranteeHours(ZERO);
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
				crewTimecardDto.setNegotiationRate(ZERO); 
				crewTimecardDto.setHourlyPayRate(ZERO);
				crewTimecardDto.setRateUnit("");
				crewTimecardDto.setIsPayPremiumOt(crewTimecardDto.getIsAllowPremiumOT());  //Use Batch Default 
				crewTimecardDto.setIsPayPremiumOTBasedOn(0);
				crewTimecardDto.setHourlyOTRate(ZERO);
				crewTimecardDto.setMinCallHours(ZERO);
				crewTimecardDto.setGuaranteeHours(ZERO);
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
				
				if(holidayDateDto.getHolidayDate().equals(timecardDayDto.getGridDate())) {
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
	public List<TimecardDetailDto> getTimecardDetails(Long timecardHeaderId, Integer isClientUser) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getTimecardDetails");
		try {
			List<TimecardDetailDto> timecardDetailDtos = new ArrayList<TimecardDetailDto>();
			timecardDetailDtos = this.crewTimecardDao.getTimecardDetails(timecardHeaderId, isClientUser);
			return timecardDetailDtos;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<GrossDto> getTimecardGrossList(Long timecardHeaderId) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getTimecardGrossList");
		try {
			List<GrossDto> timecardGrossDtos = new ArrayList<GrossDto>();
			timecardGrossDtos = this.crewTimecardDao.getTimecardGrossList(timecardHeaderId);
			return timecardGrossDtos;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	
	@Override
	public CrewTimecardHeaderDto saveOrUpdateCrewTimecard(CrewTimecardHeaderDto crewTimecardDto) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardDayList");
		try {
			TimecardHeader timecardHeader = new TimecardHeader();
			TimecardHeaderDto timecardHeaderDto = new TimecardHeaderDto();
			// Save new or Update existing TcTimecardHeader
			BeanUtils.copyProperties(crewTimecardDto, timecardHeaderDto);
			if (timecardHeaderDto.getTimecardHeaderId() == null || timecardHeaderDto.getTimecardHeaderId() < 1) {
				timecardHeaderDto.setTimecardHeaderId(null);
				timecardHeaderDto.setCreatedBy(crewTimecardDto.getUpdateUser());
			} else {
				timecardHeaderDto.setUpdateCount(crewTimecardDto.getUpdateCount() + 1);
				timecardHeaderDto.setCreatedBy(timecardHeader.getCreatedBy());
			}
			timecardHeaderDto.setUpdateDatetime(new Date());
			timecardHeaderDto.setDeleted(crewTimecardDto.getDeleted());
			timecardHeaderDto.setUpdateUser(crewTimecardDto.getUpdateUser());
			timecardHeaderDto.setBatchId(crewTimecardDto.getBatchId());
			timecardHeaderDto.setUnionLocalId(crewTimecardDto.getContractUnionId());
			timecardHeaderDto.setRateUnit(crewTimecardDto.getRateUnit());
			timecardHeaderDto.setPayRate(crewTimecardDto.getNegotiationRate());
			timecardHeaderDto.setStartOfWeek(crewTimecardDto.getStartOfWeek());
			if(crewTimecardDto.getTimecardType().equalsIgnoreCase("CREW")) {
				timecardHeaderDto.setTimecardTypeId(3);
			} else if(crewTimecardDto.getTimecardType().equalsIgnoreCase("CREW2")) {
				timecardHeaderDto.setTimecardTypeId(4);
			} else{
				timecardHeaderDto.setTimecardTypeId(6); //for venue
			}
			
			
			/*if(crewTimecardDto.getPrevTimecardType() == null) {
				crewTimecardDto.setPrevTimecardType(ApplicationConstants.EMPTY_STRING);
			}
			if(crewTimecardDto.getPrevTimecardType().equalsIgnoreCase("CREW")) {
				timecardHeaderDto.setPrevTypeCardTypeId(3);
			} else if(crewTimecardDto.getTimecardType().equalsIgnoreCase("CREW2")) {
				timecardHeaderDto.setPrevTypeCardTypeId(4);
			} else if(crewTimecardDto.getTimecardType().equalsIgnoreCase("HRC")) {
				timecardHeaderDto.setPrevTypeCardTypeId(5);
			} else{
				timecardHeaderDto.setPrevTypeCardTypeId(6); //for venue
			}*/
			timecardHeaderDto.setVoucherNumber(ApplicationConstants.EMPTY_STRING);
			timecardHeaderDto.setClientProductionJobNumberId(crewTimecardDto.getClientProductionJobNumberId());
			//timecardHeaderDto.setResidentGeoCode(crewTimecardDto.getGeoCode());
			timecardHeaderDto.setOccupationId(crewTimecardDto.getContractUnionScheduleOccupationId());
			timecardHeaderDto.setUnionLocalId(crewTimecardDto.getUnionLocalId());
			timecardHeaderDto.setLocationId(crewTimecardDto.getLocationId());
			timecardHeaderDto.setProjectLocationId(crewTimecardDto.getProjectLocationId());
			timecardHeaderDto.setContractId(crewTimecardDto.getContractId());
			timecardHeaderDto.setTimecardHeaderAdjustedFromId(crewTimecardDto.getTimecardHeaderAdjustedFromId());
			
			timecardHeaderDto.setGuaranteeDays(crewTimecardDto.getGuaranteeDays() == null ? 0 : crewTimecardDto.getGuaranteeDays());
			timecardHeaderDto.setGuaranteeHours(crewTimecardDto.getGuaranteeHours() == null ? ZERO : crewTimecardDto.getGuaranteeHours());
			timecardHeaderDto.setIsPayPremiumOT(crewTimecardDto.getIsPayPremiumOt() == null ? 0 : crewTimecardDto.getIsPayPremiumOt());
			timecardHeaderDto.setHourlyOTRate(crewTimecardDto.getHourlyOTRate() == null ? ZERO : crewTimecardDto.getHourlyOTRate());
			timecardHeaderDto.setPriorPeriodWorkDays(0);
			timecardHeaderDto.setIsOverrideConsecDays(0);
			timecardHeaderDto.setMinCallHours(ZERO);
			timecardHeaderDto.setIsPayoutHoliday(crewTimecardDto.getIsPayoutHoliday() == null ? 0 : crewTimecardDto.getIsPayoutHoliday());
			timecardHeaderDto.setIsPayoutOtOnly(crewTimecardDto.getIsPayoutOtOnly() == null ? 0 : crewTimecardDto.getIsPayoutOtOnly());
			timecardHeaderDto.setIsPayoutVacation(crewTimecardDto.getIsPayoutVacation() == null ? 0 : crewTimecardDto.getIsPayoutVacation());
			timecardHeaderDto.setIsPayoutStOnly(crewTimecardDto.getIsPayoutStOnly() == null ? 0 : crewTimecardDto.getIsPayoutStOnly());
			
			timecardHeaderDto.setIsNoPension(0);
			timecardHeaderDto.setWorkPeriodA(0);
			timecardHeaderDto.setWorkPeriodBW(0);
			timecardHeaderDto.setWorkPeriodD(0);
			timecardHeaderDto.setWorkPeriodM(0);
			timecardHeaderDto.setWorkPeriodQ(0);
			timecardHeaderDto.setWorkPeriodSA(0);
			timecardHeaderDto.setWorkPeriodSM(0);
			timecardHeaderDto.setWorkPeriodW(0);
			timecardHeaderDto.setHourlyPayRate(crewTimecardDto.getHourlyPayRate() == null ? ZERO : crewTimecardDto.getHourlyPayRate());
			timecardHeaderDto.setOtPremiumBasedOn(crewTimecardDto.getOtPremiumBasedOn()== null ? ZERO : crewTimecardDto.getHourlyPayRate());
			timecardHeaderDto.setTotalExpenses(crewTimecardDto.getTotalExpenses() == null ? ZERO : crewTimecardDto.getTotalExpenses());
			timecardHeaderDto.setTotalOtherPay(crewTimecardDto.getTotalOtherPay() == null ? ZERO : crewTimecardDto.getTotalOtherPay());
			timecardHeaderDto.setTotalGross(crewTimecardDto.getTotalGross() == null ? ZERO : crewTimecardDto.getTotalGross());
			timecardHeaderDto.setEstimatedGross(crewTimecardDto.getEstimatedGross() == null ? ZERO : crewTimecardDto.getEstimatedGross());
			timecardHeaderDto.setIsDeductionCalculated(crewTimecardDto.getIsDeductionCalculated() == null ?  0 : crewTimecardDto.getIsDeductionCalculated());
			timecardHeaderDto.setIsFringesCalculated(0);
			timecardHeaderDto.setCalcError(0);
			timecardHeaderDto.setRateUnit(crewTimecardDto.getRateUnit() == null ? "W" : crewTimecardDto.getRateUnit());
			timecardHeaderDto.setPayFrequency(crewTimecardDto.getTaxFrequency() == null ? "" : crewTimecardDto.getTaxFrequency());
			timecardHeaderDto.setIsAllowPartialWorkWeek(crewTimecardDto.getIsAllowPartialWorkWeek() == null ? 0 : crewTimecardDto.getIsAllowPartialWorkWeek());
			timecardHeaderDto.setHireLocationId(crewTimecardDto.getHireLocationId());
			timecardHeaderDto.setProjectEmployeeId(crewTimecardDto.getProjectEmployeeId());
			timecardHeaderDto.setIsFlagged(crewTimecardDto.getIsFlagged() == null ? 0 : 1);
			
			if(crewTimecardDto.getClientType().equalsIgnoreCase("COMMERCIAL") || crewTimecardDto.getTimecardHeaderId() == null) {
				timecardHeaderDto.setIsNewCommercial(1);
			} else  {
				timecardHeaderDto.setIsNewCommercial(0);
			}
			BeanUtils.copyProperties(timecardHeaderDto, timecardHeader);
			//timecardHeader = crewTimecardDao.saveOrUpdateTimecardHeader(timecardHeader);
			//return this.crewTimecardDao.saveOrUpdateCrewTimecard(crewTimecardDto);
			return null;
			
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
			total = timecardHeaderDto.getTotalGross() != null ? timecardHeaderDto.getTotalGross() : ZERO;
			if(timecardHeaderDto.getTotalExpenses() == null) {
				timecardHeaderDto.setTotalExpenses(ZERO);
			}
			total = total.add(timecardHeaderDto.getTotalExpenses());
			if(timecardHeaderDto.getClientType().equals("COMMERCIAL")) {
				if(timecardHeaderDto.getTotalOtherPay() == null) {
					timecardHeaderDto.setTotalOtherPay(ZERO);
				}
				total = total.add(timecardHeaderDto.getTotalOtherPay());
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
			
			/*if(timecardHeaderDto.getGuaranteeHours() != null && timecardHeaderDto.getGuaranteeHours().compareTo(new BigDecimal("24.00")) <= 0) {
				timecardHeaderDto.setGuaranteeDays(0);
			} else {
				timecardHeaderDto.setGuaranteeHours(ZERO);
				//timecardHeaderDto.setGuaranteeDays(timecardHeaderDto.getGuaranteeHours());
			}*/
			
			if(timecardHeaderDto.getHourlyScaleRate().compareTo(ZERO) == 0 && timecardHeaderDto.getScaleRateUnit().equalsIgnoreCase("H")) {
				timecardHeaderDto.setHourlyScaleRate(timecardHeaderDto.getScaleRate());
			}
			
			if(timecardHeaderDto.getIsForceToZeroScale() == 1) {
				timecardHeaderDto.setScaleRate(ZERO);
				timecardHeaderDto.setHourlyScaleRate(ZERO);
			}
			
			if(timecardHeaderDto.getClientType().equals("COMMERCIAL")) {
				//getPreviousJobDetails(tcd);
			}
			//initialize day info
			timecardHeaderDto = initDayInfo(timecardHeaderDto);
			/*//update holidays
			timecardHeaderDto = updateHolidays(timecardHeaderDto);*/
			
			//Get timecard day list
			//timecardHeaderDto.setTimecardDayList(crewTimecardDao.getCrewTimecardDayList(timecardHeaderId));
			timecardHeaderDto.setTimecardDayList(getTimecardDayList(timecardHeaderId, timecardHeaderDto));
			//update holidays
			timecardHeaderDto = updateHolidays(timecardHeaderDto);
			//Get grid buttons and columns information
			timecardHeaderDto = getGridButtonsInformation(timecardHeaderDto);
			return timecardHeaderDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public List<TimecardDayDto> getTimecardDayList(Long timecardHeaderId, CrewTimecardHeaderDto timecardHeaderDto) throws Exception {
		List<TimecardDayDto> timecardDayList = new ArrayList<TimecardDayDto>(7);
		List<TimecardDayDto> updatedTimecardDayList = timecardHeaderDto.getTimecardDayList();
		timecardDayList = crewTimecardDao.getCrewTimecardDayList(timecardHeaderId);
		
		for (TimecardDayDto timecardDayDto : timecardDayList) 
		{
			TimecardDayDto currentTimecardDay = updatedTimecardDayList.get(timecardDayDto.getGridIndex());
			BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
			BeanUtils.copyProperties(currentTimecardDay, timecardDayDto);
			updatedTimecardDayList.set(timecardDayDto.getGridIndex(), currentTimecardDay);
		}
		
		/*for(TimecardDayDto timecardDayDto : timecardDayList) {
			Integer index = timecardDayDto.getGridIndex();
			for(TimecardDayDto timecardDayToUpdate : updatedTimecardDayList) {
				Integer indexToUpdate = timecardDayToUpdate.getGridIndex();
				if(index == indexToUpdate) {
					timecardDayToUpdate.setTimecardDayId(timecardDayDto.getTimecardDayId());
					timecardDayToUpdate.setIsCalcError(timecardDayDto.getIsCalcError());
					timecardDayToUpdate.setGridIndex(timecardDayDto.getGridIndex());
					timecardDayToUpdate.setGridDayNumber(timecardDayDto.getGridDayNumber());
					timecardDayToUpdate.setGridWorkDay(timecardDayDto.getGridWorkDay());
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
					timecardDayToUpdate.setIsProduction(timecardDayDto.getIsProduction());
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
						if(timecardDayDto.getHourlyScaleRate().compareTo(ZERO) == 0 && timecardDayDto.getRateUnits().equals("H")) {
							timecardDayToUpdate.setHourlyScaleRate(timecardDayDto.getScaleRate());
						}
					} else {
						timecardDayToUpdate.setScaleRate(ZERO);
						timecardDayToUpdate.setHourlyScaleRate(ZERO);
						timecardDayToUpdate.setRateUnits("");
					}
					if(timecardHeaderDto.getIsForceToZeroScale() != null && timecardHeaderDto.getIsForceToZeroScale() == 1) {
						timecardDayToUpdate.setScaleRate(ZERO);
						timecardDayToUpdate.setHourlyScaleRate(ZERO);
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
						timecardDayToUpdate.setOtPremiumBasedOn(ZERO);
					}
					
					if(timecardDayDto.getCdRuleId() != null && timecardDayDto.getCdRuleId() > 0) {
						timecardDayToUpdate.setPensionHours(timecardDayDto.getPensionHours());
					} else {
						timecardDayToUpdate.setPensionHours(ZERO);
					}
					
					break;
				}
			}
			
		}*/
		
		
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
		if(crewTimecardDto.getHourlyOTRate() == null) crewTimecardDto.setHourlyOTRate(ZERO);
		if(crewTimecardDto.getDistantGuaranteeHours() == null) crewTimecardDto.setDistantGuaranteeHours(ZERO);
		if(crewTimecardDto.getIsVenueConstructTime() == null) crewTimecardDto.setIsVenueConstructTime(0);
		if(crewTimecardDto.getIsVenueMaintCostcodeTime() == null) crewTimecardDto.setIsVenueMaintCostcodeTime(0);
		if(crewTimecardDto.getIsDefaultOnProd() == null) crewTimecardDto.setIsDefaultOnProd(0);
		
		List<TimecardDayDto>  timecardDayDtoList  = crewTimecardDto.getTimecardDayList();
		//Loop through for grid buttons enable and disable
		for(TimecardDayDto timecardDayDto : timecardDayDtoList) {
			
			if(timecardDayDto.getIsContractUnionHoliday() == null) timecardDayDto.setIsContractUnionHoliday(0);
			if(timecardDayDto.getIsHalfDay() == null) timecardDayDto.setIsHalfDay(0);
			if(timecardDayDto.getTimeIn() == null) timecardDayDto.setTimeIn(ZERO);
			if(timecardDayDto.getTimeOut() == null) timecardDayDto.setTimeOut(ZERO);
			if(timecardDayDto.getTk1Value() == null) timecardDayDto.setTk1Value("");
			if(timecardDayDto.getIsProduction() == null) timecardDayDto.setIsProduction(0);
			if(timecardDayDto.getTravelToLeave() == null) timecardDayDto.setTravelToLeave(ZERO);
			if(timecardDayDto.getTravelToArrive() == null) timecardDayDto.setTravelToArrive(ZERO);
			if(timecardDayDto.getTravelFromLeave() == null) timecardDayDto.setTravelFromLeave(ZERO);
			if(timecardDayDto.getTravelFromArrive() == null) timecardDayDto.setTravelFromArrive(ZERO);
			if(timecardDayDto.getSagMakeUpWardToIn() == null) timecardDayDto.setSagMakeUpWardToIn(ZERO);
			if(timecardDayDto.getSagMakeUpWardToOut() == null) timecardDayDto.setSagMakeUpWardToOut(ZERO);
			if(timecardDayDto.getSagMakeUpWardFromIn() == null) timecardDayDto.setSagMakeUpWardFromIn(ZERO);
			if(timecardDayDto.getSagMakeUpWardFromOut() == null) timecardDayDto.setSagMakeUpWardFromOut(ZERO);
			if(timecardDayDto.getIsNdb() == null) timecardDayDto.setIsNdb(0);
			if(timecardDayDto.getMeal2TimeIn() == null) timecardDayDto.setMeal2TimeIn(ZERO);
			if(timecardDayDto.getMeal2TimeOut() == null) timecardDayDto.setMeal2TimeOut(ZERO);
			if(timecardDayDto.getTravelHours() == null) timecardDayDto.setTravelHours(ZERO);
			if(timecardDayDto.getUnPaidTravelHoursFrom() == null) timecardDayDto.setUnPaidTravelHoursFrom(ZERO);
			if(timecardDayDto.getUnPaidTravelHoursTo() == null) timecardDayDto.setUnPaidTravelHoursTo(ZERO);
			if(timecardDayDto.getTimeSetDismissal() == null) timecardDayDto.setTimeSetDismissal(ZERO);
			if(timecardDayDto.getIsWaiveNp() == null) timecardDayDto.setIsWaiveNp(0);
			if(timecardDayDto.getRvHoursOverride() == null) timecardDayDto.setRvHoursOverride(ZERO);
			if(timecardDayDto.getRvHours() == null) timecardDayDto.setRvHours(ZERO);
			if(timecardDayDto.getOccupationId() == null) timecardDayDto.setOccupationId(0);
			if(timecardDayDto.getProjectLocationId() == null) timecardDayDto.setProjectLocationId(0);
			if(timecardDayDto.getLocationId() == null) timecardDayDto.setLocationId(0);
			if(timecardDayDto.getPayRate() == null) timecardDayDto.setPayRate(ZERO);
			if(timecardDayDto.getWorkZone() == null) timecardDayDto.setWorkZone("");
			if(timecardDayDto.getHourlyOtRate() == null) timecardDayDto.setHourlyOtRate(ZERO);
			if(timecardDayDto.getVenueHighMaintenance() == null) timecardDayDto.setVenueHighMaintenance(ZERO);
			if(timecardDayDto.getVenueConstructMaintenance() == null) timecardDayDto.setVenueConstructMaintenance(ZERO);
			if(timecardDayDto.getVenueRiggingMaintenance() == null) timecardDayDto.setVenueRiggingMaintenance(ZERO);
			if(timecardDayDto.getVenueBaseMaintenance100() == null) timecardDayDto.setVenueBaseMaintenance100(ZERO);
			if(timecardDayDto.getVenueBaseMaintenance150() == null) timecardDayDto.setVenueBaseMaintenance150(ZERO);
			if(timecardDayDto.getVenueBaseMaintenance200() == null) timecardDayDto.setVenueBaseMaintenance200(ZERO);
			if(timecardDayDto.getVenueLoading100() == null) timecardDayDto.setVenueLoading100(ZERO);
			if(timecardDayDto.getVenueLoading150() == null) timecardDayDto.setVenueLoading150(ZERO);
			if(timecardDayDto.getVenueLoading200() == null) timecardDayDto.setVenueLoading200(ZERO);
			if(timecardDayDto.getIsVenueMealPaid() == null) timecardDayDto.setIsVenueMealPaid(0);
			if(timecardDayDto.getJob100() == null) timecardDayDto.setJob100(ZERO);
			if(timecardDayDto.getJob150() == null) timecardDayDto.setJob150(ZERO);
			
			if (timecardDayDto.getJob200() == null) {
				timecardDayDto.setJob200(ZERO);
			}
			
			
			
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
				if(timecardDayDto.getIsProduction() == 1 && !crewTimecardDto.getClientType().equalsIgnoreCase("COMMERCIAL") && !(crewTimecardDto.getClientType().equalsIgnoreCase("VENUE") || crewTimecardDto.getTimecardType().equalsIgnoreCase("VENUE")) ) {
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
				if(timecardDayDto.getClientProductionJobNumberId() != null && !timecardDayDto.getClientProductionJobNumberId().equals(crewTimecardDto.getClientProductionJobNumberId())  ) {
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
				if(timecardDayDto.getIsNdb() != null && timecardDayDto.getIsNdb() == 1) {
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
				if(crewTimecardDto.getIsAllowWalkingMeals() != null && ((timecardDayDto.getIsWalkingMeal1() != null && timecardDayDto.getIsWalkingMeal1().equals(1)) || (timecardDayDto.getIsWalkingMeal2() != null && timecardDayDto.getIsWalkingMeal2().equals(1)))) {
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
				if((timecardDayDto.getTimeSetDismissal() != null && timecardDayDto.getTimeSetDismissal().doubleValue() != 0 )) {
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
				if((timecardDayDto.getIsWaiveNp() != null && timecardDayDto.getIsWaiveNp() != 0 )) {
					crewTimecardDto.setIsWaiveNPFound(1);
				} else {
					crewTimecardDto.setIsWaiveNPFound(0);
				}
				
				//check for waive 150 button
				if((timecardDayDto.getIsWaive150() != null && timecardDayDto.getIsWaive150() == 1 )) {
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
						&& ((!timecardDayDto.getLocationId().equals(crewTimecardDto.getLocationId()))
							|| (!timecardDayDto.getProjectLocationId().equals(crewTimecardDto.getProjectLocationId()))	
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
					if(crewTimecardDto.getIsVenueJobTitleDaySplit() != null && crewTimecardDto.getIsVenueJobTitleDaySplit().equals(1)) {
						crewTimecardDto.setIsOccFound(1);
					}
				}
				
				//
				if(crewTimecardDto.getClientType().equalsIgnoreCase("COMMERCIAL")
					&& 	crewTimecardDto.getIsUnlockCommOccPayRates() != 1
					&& (timecardDayDto.getOccupationId() == null || timecardDayDto.getOccupationId().equals(crewTimecardDto.getOccupationId()))
						) {
					timecardDayDto.setPayRate(ZERO); //negotiation rate
					timecardDayDto.setScaleOtRate(ZERO);
					timecardDayDto.setGuaranteeHours(ZERO);
				} else {
					if(timecardDayDto.getPayRate().doubleValue() > 0
							&& !timecardDayDto.getPayRate().equals(crewTimecardDto.getNegotiationRate())
							&& (!timecardDayDto.getPayRate().equals(crewTimecardDto.getDistantPayRate())  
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
							timecardDayDto.setScaleOtRate(ZERO);
						} else {
							if(timecardDayDto.getHourlyOtRate().doubleValue() > 0
									&& !timecardDayDto.getHourlyOtRate().equals(crewTimecardDto.getHourlyOTRate())
									) {
								crewTimecardDto.setIsOccFound(1);
								timecardDayDto.setScaleOtRate(timecardDayDto.getHourlyOtRate());
							} else {
								timecardDayDto.setScaleOtRate(ZERO);
							}
						}
					}
					
					if(timecardDayDto.getGuaranteeHours().doubleValue() > 0) {
						if(timecardDayDto.getWorkZone().equalsIgnoreCase("DISTANT") && crewTimecardDto.getDistantGuaranteeHours().doubleValue() > 0) {
							if(!timecardDayDto.getGuaranteeHours().equals(crewTimecardDto.getDistantGuaranteeHours()) 
									&& !timecardDayDto.getGuaranteeHours().equals(crewTimecardDto.getGuaranteeHours())  
									) {
								crewTimecardDto.setIsOccFound(1);
								timecardDayDto.setGuaranteeHours(timecardDayDto.getGuaranteeHours());
							} else {
								timecardDayDto.setGuaranteeHours(ZERO);
							}
						} else {
							if(!timecardDayDto.getGuaranteeHours().equals(crewTimecardDto.getGuaranteeHours()) ) {
								crewTimecardDto.setIsOccFound(1);
								timecardDayDto.setGuaranteeHours(timecardDayDto.getGuaranteeHours());
							} else {
								timecardDayDto.setGuaranteeHours(ZERO);
							}
						}
					} else {
						timecardDayDto.setGuaranteeHours(ZERO);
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
				timecardDayDto.setTravelToLeave(ZERO);
				timecardDayDto.setTravelToArrive(ZERO);
				timecardDayDto.setSagMakeUpWardToIn(ZERO);
				timecardDayDto.setSagMakeUpWardToOut(ZERO);
				timecardDayDto.setTimeIn(ZERO);
				timecardDayDto.setMeal1TimeOut(ZERO);
				timecardDayDto.setMeal1TimeIn(ZERO);
				timecardDayDto.setMeal2TimeIn(ZERO);
				timecardDayDto.setMeal2TimeOut(ZERO);
				timecardDayDto.setIsWalkingMeal1(0);
				timecardDayDto.setIsWalkingMeal2(0);
				timecardDayDto.setTimeOut(ZERO);
				timecardDayDto.setSagMakeUpWardFromIn(ZERO);
				timecardDayDto.setSagMakeUpWardFromOut(ZERO);
				timecardDayDto.setSagMakeUpWardToIn(ZERO);
				timecardDayDto.setSagMakeUpWardToOut(ZERO);
				timecardDayDto.setIsWet(0);
				timecardDayDto.setIsSmoke(0);
				timecardDayDto.setIsSnow(0);
				timecardDayDto.setIsDust(0);
				timecardDayDto.setIsWig(0);
				timecardDayDto.setBump(ZERO);
				timecardDayDto.setAllowance(ZERO);
				timecardDayDto.setOtherAdjustment(ZERO);
				timecardDayDto.setTravelHours(ZERO);
				timecardDayDto.setUnPaidTravelHoursFrom(ZERO);
				timecardDayDto.setUnPaidTravelHoursTo(ZERO);
				timecardDayDto.setTimeSetDismissal(ZERO);
				timecardDayDto.setIsWaiveMp1(0);
				timecardDayDto.setIsWaiveMp2(0);
				timecardDayDto.setIsWaiveNp(0);
				timecardDayDto.setIsWaive150(0);
				timecardDayDto.setRvHours(ZERO);
				timecardDayDto.setRvHoursOverride(ZERO);
				timecardDayDto.setLocationId(0);
				timecardDayDto.setOccupationId(0);
				timecardDayDto.setScaleOtRate(ZERO);
				timecardDayDto.setPayRate(ZERO);
				timecardDayDto.setGuaranteeHours(ZERO);
				
				 //Batch Defaults
				//check for on prod button
				if(timecardDayDto.getIsProduction() == 1) {
					crewTimecardDto.setIsOnProductionFound(1);
				} else {
					crewTimecardDto.setIsOnProductionFound(0);
				}
				
				//check for client production job number
				if(timecardDayDto.getClientProductionJobNumberId() != null && !timecardDayDto.getClientProductionJobNumberId().equals(crewTimecardDto.getClientProductionJobNumberId())  ) {
					timecardDayDto.setClientProductionJobNumberId(crewTimecardDto.getClientProductionJobNumberId());
				} else {
					timecardDayDto.setClientProductionJobNumberId(0);
				}
				
				if(crewTimecardDto.getTimecardHeaderId() == null && !crewTimecardDto.getClientType().equalsIgnoreCase("COMMERCIAL") && !crewTimecardDto.getClientType().equalsIgnoreCase("VENUE")) {
					if(timecardDayDto.getWorkZone().compareTo(" ") <= 0 && crewTimecardDto.getDefaultWorkZone().compareTo(" ") > 0) {
						//Default Work Zone for new TCs
						timecardDayDto.setWorkZone(crewTimecardDto.getDefaultWorkZone());
						crewTimecardDto.setIsWorkZoneFound(1);
					}
					//Default On Prod for new TCs
					timecardDayDto.setIsProduction((crewTimecardDto.getIsDefaultOnProd().equals(1) ? 1 : 0));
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
				if(timecardDayDto.getIsNdb() != null && timecardDayDto.getIsNdb() == 1) {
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
		
		SimpleDateFormat dateFormattor = new SimpleDateFormat("yyyy-MM-dd");
		
		for(int i = 0 ; i < noOfDays; i++) {
			TimecardDayDto timecardDayDto = new TimecardDayDto();
			
			Date currentDate = DateUtils.addDays(dateFormattor.parse(crewTimecardHeader.getStartOfWeek()), i);
			timecardDayDto.setGridDate(dateFormattor.format(currentDate));
			timecardDayDto.setGridIndex(i);
			timecardDayDto.setGridDayOfWeek(i + 1);
			
			timecardDayDto.setStartOfWeek(crewTimecardHeader.getStartOfWeek());
			timecardDayDto.setGridIndex(i);
			timecardDayDto.setGridDayNumber(0);
			timecardDayDto.setGridConsecutiveDay(0);
			timecardDayDto.setIsContractUnionHoliday(0);
			timecardDayDto.setPayRate(ZERO);
			timecardDayDto.setScaleOtRate(ZERO);
			timecardDayDto.setHourlyPayRate(ZERO);
			timecardDayDto.setHourlyOtRate(ZERO);
			timecardDayDto.setHourlyScaleRate(ZERO);
			timecardDayDto.setOtPremiumBasedOn(ZERO);
			timecardDayDto.setGuaranteeHours(ZERO);
			timecardDayDto.setSagMakeUpWardFromIn(ZERO);
			timecardDayDto.setSagMakeUpWardFromOut(ZERO);
			timecardDayDto.setSagMakeUpWardToIn(ZERO);
			timecardDayDto.setSagMakeUpWardToOut(ZERO);
			timecardDayDto.setSagNudePay(ZERO);
			timecardDayDto.setSagSmokePay(ZERO);
			timecardDayDto.setSagStuntAdjustment(ZERO);
			timecardDayDto.setSagWardrobe(ZERO);
			timecardDayDto.setSagWetPay(ZERO);
			timecardDayDto.setTimeIn(ZERO);
			timecardDayDto.setTimeOut(ZERO);
			timecardDayDto.setTimeSetDismissal(ZERO);
			timecardDayDto.setNdbTimeIn(ZERO);
			timecardDayDto.setNdbTimeOut(ZERO);
			timecardDayDto.setMeal1TimeIn(ZERO);
			timecardDayDto.setMeal1TimeOut(ZERO);
			timecardDayDto.setMeal2TimeIn(ZERO);
			timecardDayDto.setMeal2TimeOut(ZERO);
			timecardDayDto.setTravelFromArrive(ZERO);
			timecardDayDto.setTravelFromLeave(ZERO);
			timecardDayDto.setTravelHours(ZERO);
			timecardDayDto.setTravelToArrive(ZERO);
			timecardDayDto.setTravelToLeave(ZERO);
			timecardDayDto.setUnPaidTravelHoursFrom(ZERO);
			timecardDayDto.setUnPaidTravelHoursTo(ZERO);
			timecardDayDto.setUnWorkedPaidHours(ZERO);
			timecardDayDto.setRvHours(ZERO);
			timecardDayDto.setRvHoursOverride(ZERO);
			timecardDayDto.setBump(ZERO);
			timecardDayDto.setProdFee(ZERO);
			timecardDayDto.setProdFeeCap(ZERO);
			timecardDayDto.setProdFeeUnits("");
			timecardDayDto.setDistantProdFee(ZERO);
			timecardDayDto.setDistantProdFeeCap(ZERO);
			timecardDayDto.setAllowance(ZERO);
			timecardDayDto.setOtherAdjustment(ZERO);
			timecardDayDto.setPensionHours(ZERO);
			timecardDayDto.setActualUnPaidTravelHours(ZERO);
			timecardDayDto.setVenueHighHours(ZERO);
			timecardDayDto.setVenueHighMaintenance(ZERO);
			timecardDayDto.setVenueConstructHours(ZERO);
			timecardDayDto.setVenueConstructMaintenance(ZERO);
			timecardDayDto.setVenueRiggingHours(ZERO);
			timecardDayDto.setVenueRiggingMaintenance(ZERO);
			timecardDayDto.setVenueLoading100(ZERO);
			timecardDayDto.setVenueLoading150(ZERO);
			timecardDayDto.setVenueLoading200(ZERO);
			timecardDayDto.setJob100(ZERO);
			timecardDayDto.setJob150(ZERO);
			timecardDayDto.setJob200(ZERO);
			timecardDayDto.setPunchTimeIn(ZERO);
			timecardDayDto.setPunchTimeMeal1In(ZERO);
			timecardDayDto.setPunchTimeMeal1Out(ZERO);
			timecardDayDto.setPunchTimeOut(ZERO);
			timecardDayDto.setVenueBaseMaintenance100(ZERO);
			timecardDayDto.setVenueBaseMaintenance150(ZERO);
			timecardDayDto.setVenueBaseMaintenance200(ZERO);
			timecardDayDto.setWorked1xHours(ZERO);
			timecardDayDto.setWorkedAllHours(ZERO);
			timecardDayDto.setPaid1xHours(ZERO);
			timecardDayDto.setPaidAllHours(ZERO);
			timecardDayDto.setSickOrVacationHours(ZERO);
			timecardDayDto.setScaleRate(ZERO);
			timecardDayDto.setMpAmount(ZERO);
			timecardDayDto.setNpAmount(ZERO);
			timecardDayDto.setNp1xAmount(ZERO);
			timecardDayDto.setHourlyPayRate(ZERO);
			timecardDayDto.setIsWork(0);
			timecardDayDto.setIsIdle(0);
			timecardDayDto.setIsTravel(0);
			timecardDayDto.setIsProduction(0);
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
		}
		
		 crewTimecardHeader.setTimecardDayList(timecardDayDtoList);
		 return crewTimecardHeader;
	}
	
	private void computeTimecard(CrewTimecardHeaderDto crewTimecardDto) {
		int firstDayOfTimecard = 1;
		int dayNumber = 1;
		int consecutiveDayNumber = 1;
		boolean prevWeekExist = false;
	}
	
	public void setCrewTimecardDao(CrewTimecardDao crewTimecardDao) {
		this.crewTimecardDao = crewTimecardDao;
	}

}
