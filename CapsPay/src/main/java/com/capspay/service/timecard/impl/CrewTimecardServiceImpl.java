package com.capspay.service.timecard.impl;


import static com.capspay.utils.ApplicationConstants.ZERO;

import java.math.BigDecimal;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.apache.commons.lang.StringUtils;
import org.apache.commons.lang.time.DateUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.HtgCalculationDao;
import com.capspay.dto.htg.HtgCdRule;
import com.capspay.dto.htg.HtgPreviousTcDayDetails;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.GrossDto;
import com.capspay.dto.timecard.TimecardDetailDto;
import com.capspay.service.projects.BatchService;
import com.capspay.service.timecard.CrewTimecardService;

@Service(value = "crewTimecardService")
@Transactional
public class CrewTimecardServiceImpl implements CrewTimecardService {

	private static final Logger logger = LoggerFactory.getLogger(CrewTimecardServiceImpl.class);
	
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");

	@Autowired
	private CrewTimecardDao crewTimecardDao;
	
	@Autowired
	private BatchService batchService;
	
	@Autowired
	private HtgCalculationDao htgCalculationDao;
	
	@Autowired
	private TimecardMessageDao timecardMessageDao;
	
	@Override
	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId, String timecardType) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardDefaultsSettingBySsn");
		CrewTimecardHeaderDto crewTimecardDto = new CrewTimecardHeaderDto();
		List<CrewTimecardDayDto>  timecardDayDtoList = new ArrayList<CrewTimecardDayDto>();
		List<CrewTimecardHeaderDto> employeeTimecardList = new ArrayList<CrewTimecardHeaderDto>();
		List<BatchDefaultDto> batchDefaults = new ArrayList<BatchDefaultDto>();
		crewTimecardDto.setTimecardType(timecardType);	
		try {
			Integer noOfDays = 7;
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
				CrewTimecardDayDto timecardDayDto = new CrewTimecardDayDto();
				timecardDayDto.setGridIndex(i);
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
			for(CrewTimecardDayDto timecardDayDto : timecardDayDtoList) {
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
									if(timecardDayDto.getIsHoliday() == 1) {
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
			for(CrewTimecardDayDto timecardDayDto : timecardDayDtoList) {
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
					crewTimecardDto.setPayPremiumOTBasedOn(crewTimecardHeaderDto.getPayPremiumOTBasedOn());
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
					crewTimecardDto.setPayPremiumOTBasedOn(ZERO);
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
				crewTimecardDto.setPayPremiumOTBasedOn(ZERO);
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
		List<CrewTimecardDayDto> timecardDayDtoList = crewTimecardHeader.getTimecardDayList();
		//Load Holiday Flags for day
		Date tempDate = sdf.parse(crewTimecardHeader.getStartOfWeek());
		tempDate = new Date(tempDate.getTime() + (4*3600000));
		Date newDate = new Date(tempDate.getTime() + (7*24*3600000));
		tempDate = new Date(newDate.getTime());
		String endOfWeek = sdf.format(tempDate);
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
			for(CrewTimecardDayDto timecardDayDto : timecardDayDtoList) {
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
		/*try {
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
			
			
			if(crewTimecardDto.getPrevTimecardType() == null) {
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
			}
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
		}*/
		
		computeTimecard(crewTimecardDto);
		
		return crewTimecardDto;
	}

	@Override
	public List<CrewTimecardDayDto> getCrewTimecardDayList(Long timecardHeaderId) throws Exception {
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
				timecardHeaderDto.setPayPremiumOTBasedOn(BigDecimal.TEN); //Always 10 hours
				timecardHeaderDto.setIsIgnorePremiumOT(0);
				timecardHeaderDto.setPayPremiumOtType(2); //New OT Premium Type (Multiplier)
			}
			
			
			// TODO: Verify the functionality
/*			if(timecardHeaderDto.getClientType().equals("COMMERCIAL")) {
				if(timecardHeaderDto.getIsRequiredHireLocation() != 1) {
					if(timecardHeaderDto.getHireLocationId() == null) {
						timecardHeaderDto.setIsRequiredHireLocation(1);
					}
				}
			} else {
				timecardHeaderDto.setIsRequiredHireLocation(0);
			}*/
			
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
	
	public List<CrewTimecardDayDto> getTimecardDayList(Long timecardHeaderId, CrewTimecardHeaderDto timecardHeaderDto) throws Exception {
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
	}
	
		
	//Get the grid Buttons
	static public CrewTimecardHeaderDto getGridButtonsInformation(CrewTimecardHeaderDto crewTimecardDto) {
		if(crewTimecardDto.getHourlyOTRate() == null) crewTimecardDto.setHourlyOTRate(ZERO);
		if(crewTimecardDto.getDistantGuaranteeHours() == null) crewTimecardDto.setDistantGuaranteeHours(ZERO);
		
		List<CrewTimecardDayDto>  timecardDayDtoList  = crewTimecardDto.getTimecardDayList();
		//Loop through for grid buttons enable and disable
		for(CrewTimecardDayDto timecardDayDto : timecardDayDtoList) {
			
			if(timecardDayDto.getTimeIn() == null) timecardDayDto.setTimeIn(ZERO);
			if(timecardDayDto.getTimeOut() == null) timecardDayDto.setTimeOut(ZERO);
			if(timecardDayDto.getTk1Value() == null) timecardDayDto.setTk1Value("");
			if(timecardDayDto.getTravelToLeave() == null) timecardDayDto.setTravelToLeave(ZERO);
			if(timecardDayDto.getTravelToArrive() == null) timecardDayDto.setTravelToArrive(ZERO);
			if(timecardDayDto.getTravelFromLeave() == null) timecardDayDto.setTravelFromLeave(ZERO);
			if(timecardDayDto.getTravelFromArrive() == null) timecardDayDto.setTravelFromArrive(ZERO);
			if(timecardDayDto.getSagMakeUpWardToIn() == null) timecardDayDto.setSagMakeUpWardToIn(ZERO);
			if(timecardDayDto.getSagMakeUpWardToOut() == null) timecardDayDto.setSagMakeUpWardToOut(ZERO);
			if(timecardDayDto.getSagMakeUpWardFromIn() == null) timecardDayDto.setSagMakeUpWardFromIn(ZERO);
			if(timecardDayDto.getSagMakeUpWardFromOut() == null) timecardDayDto.setSagMakeUpWardFromOut(ZERO);
			if(timecardDayDto.getMeal2TimeIn() == null) timecardDayDto.setMeal2TimeIn(ZERO);
			if(timecardDayDto.getMeal2TimeOut() == null) timecardDayDto.setMeal2TimeOut(ZERO);
			if(timecardDayDto.getTravelHours() == null) timecardDayDto.setTravelHours(ZERO);
			if(timecardDayDto.getUnPaidTravelHoursFrom() == null) timecardDayDto.setUnPaidTravelHoursFrom(ZERO);
			if(timecardDayDto.getUnPaidTravelHoursTo() == null) timecardDayDto.setUnPaidTravelHoursTo(ZERO);
			if(timecardDayDto.getTimeSetDismissal() == null) timecardDayDto.setTimeSetDismissal(ZERO);
			//if(timecardDayDto.getIsWaiveNp() == null) timecardDayDto.setIsWaiveNp(0);
			if(timecardDayDto.getRvHoursOverride() == null) timecardDayDto.setRvHoursOverride(ZERO);
			if(timecardDayDto.getRvHours() == null) timecardDayDto.setRvHours(ZERO);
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
				if(timecardDayDto.getClientProductionJobNumberId() != crewTimecardDto.getClientProductionJobNumberId()) {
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
				if(timecardDayDto.getIsNdb() == 1) {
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
				if(timecardDayDto.getIsApplyGracePeriod1() == 1 || timecardDayDto.getIsApplyGracePeriod2() == 1
						|| timecardDayDto.getIsApplyWrapPeriod() == 1) {
					crewTimecardDto.setIsGraceFound(1);
				} else {
					crewTimecardDto.setIsGraceFound(0);
				}
				
				//check for grace button
				if(timecardDayDto.getIsWalkingMeal1() == 1 || timecardDayDto.getIsWalkingMeal2() == 1) {
					crewTimecardDto.setIsWalkingFound(1);
				} else {
					crewTimecardDto.setIsWalkingFound(0);
				}
				//check for travel hours button
				if(!crewTimecardDto.getUnionId().contains("DGA") && crewTimecardDto.getIsHideDriveTime() != 1
						&& timecardDayDto.getTravelHours() != null && timecardDayDto.getTravelHours().doubleValue() != 0) {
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
				/*if(crewTimecardDto.getIsOptionToWaiveMp() != null && crewTimecardDto.getIsOptionToWaiveMp() != 1) {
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
				}*/
				
				/*//check for waive np button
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
				}*/
				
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
						&& (timecardDayDto.getLocationId() != crewTimecardDto.getLocationId() || timecardDayDto.getProjectLocationId() != crewTimecardDto.getProjectLocationId())) {
					crewTimecardDto.setIsLocationFound(1);
				} else {
					crewTimecardDto.setIsLocationFound(0);
				}
				
			////check for occupation button
				if(timecardDayDto.getOccupationId() > 0  
						&& timecardDayDto.getOccupationId() != crewTimecardDto.getOccupationId()) {
					crewTimecardDto.setIsOccFound(1);
				} else {
					if(crewTimecardDto.getIsVenueJobTitleDaySplit() == 1) {
						crewTimecardDto.setIsOccFound(1);
					}
				}
				
				//
				if(crewTimecardDto.getClientType().equalsIgnoreCase("COMMERCIAL")
					&& 	crewTimecardDto.getIsUnlockCommOccPayRates() != 1
					&& timecardDayDto.getOccupationId() != crewTimecardDto.getOccupationId()) {
					timecardDayDto.setPayRate(ZERO); //negotiation rate
					timecardDayDto.setScaleOtRate(ZERO);
					timecardDayDto.setGuaranteeHours(ZERO);
				} else {
					if(timecardDayDto.getPayRate().doubleValue() > 0
							&& !timecardDayDto.getPayRate().equals(crewTimecardDto.getNegotiationRate())
							&& (!timecardDayDto.getPayRate().equals(crewTimecardDto.getDistantPayRate()) || !timecardDayDto.getWorkZone().equals("DISTANT"))) {
						crewTimecardDto.setIsOccFound(1);
					}
					if(crewTimecardDto.getIsScaleOT() != 1) {
						if(crewTimecardDto.getIsPayPremiumOt() == 1) {
							if(timecardDayDto.getGuaranteeHours().doubleValue() > 0) {
								//crewTimecardDto.setIsPayPremiumOTBasedOn(timecardDayDto.getGuaranteeHours());
							} else {
								crewTimecardDto.setPayPremiumOTBasedOn(ZERO);
							}
						} else {
							crewTimecardDto.setPayPremiumOTBasedOn(ZERO);
						}
					} else {
						crewTimecardDto.setPayPremiumOTBasedOn(ZERO);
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
				/*timecardDayDto.setIsWaiveMp1(0);
				timecardDayDto.setIsWaiveMp2(0);
				timecardDayDto.setIsWaiveNp(0);
				timecardDayDto.setIsWaive150(0);*/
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
				if(timecardDayDto.getClientProductionJobNumberId() != crewTimecardDto.getClientProductionJobNumberId()) {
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
					timecardDayDto.setIsProduction(crewTimecardDto.getIsDefaultOnProd());
					crewTimecardDto.setIsOnProductionFound(crewTimecardDto.getIsDefaultOnProd());
				}
				
				//check for grace button
				if(timecardDayDto.getIsApplyGracePeriod1() == 1 || timecardDayDto.getIsApplyGracePeriod2() == 1 || timecardDayDto.getIsApplyWrapPeriod() == 1) {
					crewTimecardDto.setIsGraceFound(1);
				} else {
					crewTimecardDto.setIsGraceFound(0);
				}
				
				//check for ndb button
				if(timecardDayDto.getIsNdb() == 1) {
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
		List<CrewTimecardDayDto> timecardDayDtoList = new ArrayList<CrewTimecardDayDto>();
		int noOfDays = 7;
		
		for(int i = 0 ; i < noOfDays; i++) {
			CrewTimecardDayDto timecardDayDto = new CrewTimecardDayDto();
			
			Date currentDate = DateUtils.addDays(sdf.parse(crewTimecardHeader.getStartOfWeek()), i);
			timecardDayDto.setGridDate(sdf.format(currentDate));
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
			/*timecardDayDto.setIsWaiveMp1(0);
			timecardDayDto.setIsWaiveMp2(0);
			timecardDayDto.setIsWaive150(0);
			timecardDayDto.setIsWaiveNp(0);*/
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
	
	
	private void computeTimecard(CrewTimecardHeaderDto tch) throws ParseException {
		
		// Fix null values for BigDecimal
		resetNullsForTcHeader(tch);
		
		int firstDayOfTimecard = 1;
		int dayNumber = 1;
		int consecutiveDayNumber = 1;
		boolean prevWeekExist = false;
		int firstDataEntryDay = -1;
		
		System.out.println(tch.getScheduleId());
		System.out.println(tch.getContractId());
		System.out.println(tch.getUnionLocalId());

		CrewTimeCardHtgDetails crewTimeCardHtgDetails = new CrewTimeCardHtgDetails();
		// Read contract information. 
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractId", tch.getContractId());
		params.put("scheduleOccupationId", tch.getContractUnionScheduleOccupationId());
		crewTimeCardHtgDetails = htgCalculationDao.getContractInformation(params);
		
		if (tch.getTimecardHeaderId() != null  && tch.getTimecardHeaderId() != 0) {
			// Delete all error or warning message
			params = new HashMap<String, Object>();
			params.put("timecardHeaderId", tch.getTimecardHeaderId());
			params.put("batchId", 0);
			params.put("processType", "*");
			params.put("updateUser", tch.getUpdateUser());
			timecardMessageDao.deleteTimecardMessage(params);	
		}
		
		
		List<CrewTimecardDayDto> timecardDayList = tch.getTimecardDayList();
		

		if (crewTimeCardHtgDetails.getIsExemptIndicator() == 1 && "CREW2".equalsIgnoreCase(tch.getTimecardType()) && "W".equalsIgnoreCase(tch.getRateUnit())) {
			int local = 0;
			int distant = 0;
			
			for (CrewTimecardDayDto crewTimecardDayDto : timecardDayList) {
				if (StringUtils.isNotBlank(crewTimecardDayDto.getWorkStatus())) {
					if ("DISTANT".equalsIgnoreCase(crewTimecardDayDto.getWorkZone())) {
						distant++;
					} else {
						local++;
					}
				}
			}
			
			if (distant > 0 && local > 0) {
				crewTimeCardHtgDetails.setWeekType("MIXED");
			} else if (distant > 0) {
				crewTimeCardHtgDetails.setWeekType("DISTANT");
			} else {
				crewTimeCardHtgDetails.setWeekType("LOCAL");
			}
			
			// Now update Daily Rate, Hours, etc.
			for (CrewTimecardDayDto tcd : timecardDayList) {
				if ("DISTANT".equalsIgnoreCase(crewTimeCardHtgDetails.getTimecardType())) {
					if (tch.getDistantGuaranteeHours().compareTo(ZERO) > 0) {
						tcd.setGuaranteeHours(tch.getDistantGuaranteeHours());
					} else {
						tcd.setGuaranteeHours(tch.getGuaranteeHours());
					}
					
					if (tch.getDistantHourlyPayRate().compareTo(ZERO) > 0) {
						tcd.setHourlyPayRate(tch.getDistantHourlyPayRate());
					} else {
						tcd.setHourlyPayRate(tch.getHourlyPayRate());
					}
				}
			}
			
			// TODO: Check logic @ line #10009
			
		} else {
			crewTimeCardHtgDetails.setWeekType("");
		}

		
		// Reset time card day if contract has setup for Sunday is Day 7
		if (crewTimeCardHtgDetails.getIsSundayDay7() == 1) {
			resetDayNum(timecardDayList);
		}
		
		
		if (tch.getIsPayPremiumOt() == 1 && tch.getPayPremiumOtType() == 0 && tch.getPayPremiumOTBasedOn().compareTo(ZERO) > 0) {
			
		}
		// Fetch week time card data
		// find first day with data
		
		for (CrewTimecardDayDto tcd : timecardDayList) {
			firstDataEntryDay++;
			if (StringUtils.isNotBlank(tcd.getWorkStatus())) {
				break; 
			}
		}
		
		// Every week is fresh week. no need to verify previous data. Reset day number and consecutive day number
		if (crewTimeCardHtgDetails.getIsConsecutiveDayFromPreviousWeek() == 0) {
			dayNumber = 1;
			consecutiveDayNumber = 1;
		} else {
			// find the proper day number and consecutive day number
		}
		
		
		
		Integer producerStartOfWeekDayNumber = null;
		Calendar c = Calendar.getInstance();
		
		if (StringUtils.isNotBlank(tch.getStartOfProducersWeek()) && tch.getIsOnProducerWeek() == 1) {
				c.setTime(sdf.parse(tch.getStartOfProducersWeek()));
				producerStartOfWeekDayNumber = c.get(Calendar.DAY_OF_WEEK);
		}
		boolean isProdStartWeekApplied = false;		
		String producerStartOfWeek = tch.getStartOfProducersWeek();
		
		
		CrewTimecardDayDto tcd = timecardDayList.get(firstDataEntryDay);
		
		// Check whether first day of work week is on producer start of week
		if (producerStartOfWeekDayNumber != null) {
			c.setTime(sdf.parse(tcd.getGridDate()));
			// Reset dates if they are on producer start of week
			if (producerStartOfWeekDayNumber == c.get(Calendar.DAY_OF_WEEK)) {
				tcd.setGridConsecutiveDay(1);
				tcd.setGridDayNumber(1);
				isProdStartWeekApplied = true;
			}
		}
		
		// if producer start of week not applied. Determine start of week
		if (!isProdStartWeekApplied) { 
			determineStartOfWeek(tch, crewTimeCardHtgDetails, firstDataEntryDay);
		}
		
		
		dayNumber = tcd.getGridDayNumber();
		consecutiveDayNumber = tcd.getGridConsecutiveDay();
		
		// Iterate all day data
		for (int i = 0; i < 7; i++) {
			tcd = timecardDayList.get(i);
			c.setTime(sdf.parse(tcd.getGridDate()));
			
			if (dayNumber >= 7 || (producerStartOfWeekDayNumber != null && producerStartOfWeekDayNumber == c.get(Calendar.DAY_OF_WEEK))) {
				dayNumber = 1;
				consecutiveDayNumber = 1;
			}

			if (StringUtils.isNotBlank(tcd.getWorkStatus()) || "Work".equalsIgnoreCase(tcd.getWorkStatus())) {
				tcd.setGridDayNumber(dayNumber++);
				tcd.setGridConsecutiveDay(consecutiveDayNumber++);
			} else {
				// If there is no work status, check for CD rule whether to count towards work, consecutive or idle days
				getConsecutiveDayRuleDetails(tch, crewTimeCardHtgDetails, firstDataEntryDay, consecutiveDayNumber, dayNumber, i);
			}
		}
		
		
		
		// Iterate each day and apply HTG Rule
	}
	
	private void getConsecutiveDayRuleDetails(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, int firstDataEntryDay, int consecutiveDayNumber, int gridDayNumber, int i) throws ParseException {
		CrewTimecardDayDto tcd = crewTimecardDto.getTimecardDayList().get(i);
		String workStatus = tcd.getWorkStatus();
		
		if (StringUtils.isNotBlank(workStatus)) {
			workStatus = workStatus.toUpperCase();
		}
		
		if ((StringUtils.isBlank(workStatus) 
				|| "HOL".equalsIgnoreCase(workStatus) 
				|| "HOLNOPAY".equalsIgnoreCase(workStatus) 
				|| "HOLPAY".equalsIgnoreCase(workStatus))
				&& tcd.getTimeIn().compareTo(ZERO) == 0
				&& tcd.getTimeOut().compareTo(ZERO) == 0) {
			if (tcd.getIsHoliday() == 1 && StringUtils.isBlank(workStatus)) {
				workStatus = "HOL";
			} else {
				workStatus = "DOWN";
			}
		} 
		
		String dayNumber = getDayNumber(crewTimecardDto, htgDetails, i, consecutiveDayNumber, gridDayNumber, firstDataEntryDay == i ? 1: 0);
		String dayOfWeek = "";
		
		if (tcd.getIsHoliday() == 1) {
			dayOfWeek = "H";
		} else {
				Calendar cal = Calendar.getInstance();
				try {
					cal.setTime(sdf.parse(tcd.getGridDate()));
				} catch (ParseException e) {
					e.printStackTrace();
				}
				int intDOW = cal.get(Calendar.DAY_OF_WEEK);
				if (intDOW == 1 || intDOW == 7) {
					dayOfWeek = "" + intDOW;
				}
		}
		
		if ("DOWN".equalsIgnoreCase(workStatus) && htgDetails.getIsFirstWeek() == 1 && firstDataEntryDay == -1) {
			//Ignore "Down" days in first week until something entered
			// htgDetails.setIdleDays(htgDetails.getIdleDays() + 1);
			// htgDetails.setConsecutiveIdleDays(htgDetails.getConsecutiveIdleDays() + 1);
			return;
		} else {
			//Read CD Rule
			
			HtgCdRule cdRule = getCdRule(crewTimecardDto, htgDetails, tcd, workStatus, i, consecutiveDayNumber, gridDayNumber, dayNumber, dayOfWeek);
			
			// TODO: Analyse logic #570
			
/*			if (htgDetails.getFirstDayToCount() == i) {
				if (htgDetails.getIsConsecutiveDayFromPreviousWeek() == 0 && cdRule.getIsCountsToConsec() == 0 && (consecutiveDayNumber == 1 || (consecutiveDayNumber > 1 && (i== 0 && firstDataEntryDay == -1)))) {
					consecutiveDayNumber--;
				}
			} else {
				
				if (cdRule.getIsCountsToConsec() == 1) {
					consecutiveDayNumber++;
				}
			}*/
			
			
			if (cdRule.getIsCountsToConsec() == 1) {
				consecutiveDayNumber++;
			}
			
			if (cdRule.getIsCountsToWorkWeek() == 1) {
				gridDayNumber++;
			}
			
			if (cdRule.getIsCountsToConsecIdle() == 1) {
				htgDetails.setConsecutiveIdleDays(htgDetails.getConsecutiveIdleDays()  + 1);
			}
			
			// If Down/Idle and contract has set up to break work week for any Idle days  or CD rule has set up to break week for 2 idle days 
			if (("DOWN".equalsIgnoreCase(workStatus) || "Idle".equalsIgnoreCase(workStatus)) 
					&& (htgDetails.getIsOneIdleDayBreakWeek() == 1 || (htgDetails.getIsPreviousDayIdle() == 1 && cdRule.getIsAnyIdleDayBreakWeek() == 1))) {
				consecutiveDayNumber = 1;
				gridDayNumber = 1;
			}
			
			tcd.setGridConsecutiveDay(consecutiveDayNumber);
			tcd.setGridDayNumber(gridDayNumber);
		}
		
	}
	
	public HtgCdRule getCdRule(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd, String type, 
			int i, int consecutiveDayNumber, int gridDayNumber, String dayNumber, String dayOfWeek) throws ParseException {
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("unWorkedDayType", type);
		params.put("workStatusDesc", tcd.getWorkStatusDescription());
		params.put("dayNumber", dayNumber);
		params.put("dayOfWeek", dayOfWeek);
		
		Calendar cal = Calendar.getInstance();
		cal.setTime(sdf.parse(tcd.getGridDate()));
		int day = cal.get(Calendar.DAY_OF_WEEK);
		
		String dayType = "";
		
		if (htgDetails.getFirstDayToCount() == i) {
			if (htgDetails.getIsFirstWeek() == 1) {
				dayType = "1";
			} else {
				dayType = "2";
			}
		} else {
			if (day == 1 && !"WORK".equalsIgnoreCase(tcd.getWorkStatus())) {
				dayType = "4";
			} else {
				dayType = "3";
			}
		}
		
		params.put("dayType", dayType);
		
		params.put("contractId", crewTimecardDto.getContractId());
		params.put("unionId", crewTimecardDto.getUnionId());
		params.put("unionContractId", crewTimecardDto.getContractUnionId());
		params.put("scheduleId", crewTimecardDto.getScheduleId());
		
		if (tcd.getContractUnionScheduleOccupationId() > 0) {
			params.put("scheduleOccupationId", tcd.getContractUnionScheduleOccupationId());
		} else {
			params.put("scheduleOccupationId", crewTimecardDto.getContractUnionScheduleOccupationId());
		}
		
		// params.put("unionJurisdictionId", crewTimecardDto.getHireLocationId());
		// params.put("contractType", crewTimecardDto.getContractType());
		params.put("projectCategory", htgDetails.getProjectCategory());
		params.put("projectSpecialRule", htgDetails.getProjectSpecialRule());
		params.put("workZone", tcd.getWorkZone());
		
		if (tcd.getIsProduction() == 1) {
			params.put("prod", "ON");
		} else {
			params.put("prod", "OFF");
		}
		
		params.put("budget", htgDetails.getBudget());
		params.put("effectiveDate", tcd.getGridDate());
		
		HtgCdRule cdRule = htgCalculationDao.getCdRule(params);
		
		if (cdRule != null) {
			tcd.setCdRuleId(cdRule.getCdRuleId());
			tcd.setCdRuleName(cdRule.getRuleName());
			
			//Reset First Data Entry Day subscript for unpaid Holiday
		} else {
			cdRule = new HtgCdRule();
			cdRule.setPensionCode("None");
			cdRule.setRuleName("None");
			
			cdRule.setIsCountsToConsecIdle(1);
			cdRule.setIsCountsToConsec(0);
			cdRule.setIsAnyIdleDayBreakWeek(0);
			
			if (i > 0 & tcd.getGridDayNumber() > 0) {
				cdRule.setIsCountsToWorkWeek(1);
			} else {
				cdRule.setIsCountsToWorkWeek(0);
			}
			
			tcd.setPensionHours(ZERO);
			tcd.setCdRuleName("None");
		}
		
		return cdRule;
	}
	
	public String getDayNumber(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, int i, int consecutiveDayNumber, int gridDayNumber, int incr) {

		String dayNumber = ""; 
		
		if ((consecutiveDayNumber + incr > 7) || (gridDayNumber + incr > 7)) {
			dayNumber = "5";
		}
		else {
			if (consecutiveDayNumber + incr <= 5) {
				dayNumber = "5";
			}
			else {
				dayNumber = ""  + (consecutiveDayNumber + incr);
			}
		}
		return dayNumber;
	}
	
	private void determineStartOfWeek(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, int dayInd) {
		// Get previous time cards gross amount
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", crewTimecardDto.getTimecardHeaderId());
		params.put("projectEmployeeId", crewTimecardDto.getProjectEmployeeId());
		params.put("startOfWeek", crewTimecardDto.getTimecardDayList().get(dayInd).getGridDate());
		
		BigDecimal previousTimecardGross =  htgCalculationDao.getPreviousTimecardGross(params);
		htgDetails.setPreviousGross(previousTimecardGross);
		
		if (htgDetails.getPreviousGross().compareTo(ZERO) > 0) {
			htgDetails.setIsFirstWeek(0);
			htgDetails.setIsPreviousDayIdle(0);
		} else {
			htgDetails.setIsFirstWeek(1);
			htgDetails.setIsPreviousDayIdle(1);
		}
		
		params.put("startOfWeek2", "2014-01-01");
		params.put("effectiveDate", crewTimecardDto.getTimecardDayList().get(dayInd).getGridDate());
		
		List<HtgPreviousTcDayDetails> previousTimecardDetails = htgCalculationDao.getPreviousTimecardDetails(params);
		
		CrewTimecardDayDto tcd = crewTimecardDto.getTimecardDayList().get(dayInd);
		
		// htgCalculationSqlMap -> getPreviousTimecardDayDetails
		// TODO : Check max prior days
		// No previous days time cards or previous day is idle and contract schedule set up has one idle day to break to week 
		if (previousTimecardDetails == null || previousTimecardDetails.isEmpty() || (htgDetails.getIsOneIdleDayBreakWeek() == 1 && previousTimecardDetails.get(0).getDayGap() < -1)) {
			htgDetails.setPrevDistantDays(0);
			htgDetails.setIsPreviousDayIdle(1);
			
			// Clear day number and consecutive day counter
			for (int i = 0; i < 7; i++) {
				CrewTimecardDayDto t = crewTimecardDto.getTimecardDayList().get(i);
				t.setGridDayNumber(0);
				t.setGridConsecutiveDay(0);
			}
			
			tcd.setGridDayNumber(1);
			tcd.setGridConsecutiveDay(1);
		} else {
			// There are overlapping time cards
			
			htgDetails.setConsecutiveIdleDays(0);
			
			HtgPreviousTcDayDetails prevTcd = previousTimecardDetails.get(0);
			
			htgDetails.setConsecutiveIdleDays(prevTcd.getDayGap() * -1);
			htgDetails.setIdleDays(prevTcd.getDayGap() * -1);
			
			
			// Idle Day counts across TCs
			
			if (prevTcd.getDayGap() == -1) {
				// No Gap between days
				tcd.setGridDayNumber(prevTcd.getWorkDayNum() + 1);
				tcd.setGridConsecutiveDay(prevTcd.getConsecutiveDayNum() + 1);
			} else if (prevTcd.getDayGap() == -2) {
				// One Day Gap  
				tcd.setGridDayNumber(prevTcd.getWorkDayNum() + 2);
				tcd.setGridConsecutiveDay(prevTcd.getConsecutiveDayNum() + 2);
			} else if (prevTcd.getDayGap() == -3) {
				// Two day gap
				tcd.setGridDayNumber(1);
				tcd.setGridConsecutiveDay(1);
			}
		}
	}
	
	private void resetDayNum(List<CrewTimecardDayDto> timecardDayList) throws ParseException {
		String firstDay = timecardDayList.get(0).getGridDate();
		
		Calendar cal = Calendar.getInstance();
		cal.setTime(sdf.parse(firstDay));
		int day = cal.get(Calendar.DAY_OF_WEEK);
		
		//Sunday = 1, Monday = 2, etc.
		day = day + 6;
		if (day > 7) {
			day = day - 7;
		}
		
		for (CrewTimecardDayDto tcd : timecardDayList) {
			tcd.setGridDayNumber(day);
			tcd.setGridConsecutiveDay(day);
			
			if (day > 7) {
				day = 1; 
			} else {
				day++;
			}
		}

	}
	private void resetNullsForTcHeader(CrewTimecardHeaderDto crewTimecardDto) {
		if (crewTimecardDto.getGuaranteeHours() == null) {
			crewTimecardDto.setGuaranteeHours(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getHourlyPayRate() == null) {
			crewTimecardDto.setHourlyPayRate(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getHourlyScaleRate() == null) {
			crewTimecardDto.setHourlyScaleRate(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getScaleRate() == null) {
			crewTimecardDto.setScaleRate(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getScaleOtRate() == null) {
			crewTimecardDto.setScaleOtRate(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getWeeklyCap() == null) {
			crewTimecardDto.setWeeklyCap(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getSumToTatal() == null) {
			crewTimecardDto.setSumToTatal(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getDistantPayRate() == null) {
			crewTimecardDto.setDistantPayRate(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getDistantGuaranteeHours() == null) {
			crewTimecardDto.setDistantGuaranteeHours(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getDistantHourlyPayRate() == null) {
			crewTimecardDto.setDistantHourlyPayRate(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getDistantHourlyOtRate() == null) {
			crewTimecardDto.setDistantHourlyOtRate(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getPayPremiumOTBasedOn() == null) {
			crewTimecardDto.setPayPremiumOTBasedOn(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getHourlyOTRate() == null) {
			crewTimecardDto.setHourlyOTRate(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getMinCallHours() == null) {
			crewTimecardDto.setMinCallHours(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getTotalGross() == null) {
			crewTimecardDto.setTotalGross(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getTotalExpenses() == null) {
			crewTimecardDto.setTotalExpenses(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getTotalEmployeeGross() == null) {
			crewTimecardDto.setTotalEmployeeGross(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getEstimatedGross() == null) {
			crewTimecardDto.setEstimatedGross(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getTotalOtherPay() == null) {
			crewTimecardDto.setTotalOtherPay(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getProdFee() == null) {
			crewTimecardDto.setProdFee(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getProdFeeCap() == null) {
			crewTimecardDto.setProdFeeCap(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getDistantProdFee() == null) {
			crewTimecardDto.setDistantProdFee(BigDecimal.ZERO);
		}
		
		if (crewTimecardDto.getDistantProdFeeCap() == null) {
			crewTimecardDto.setDistantProdFeeCap(BigDecimal.ZERO);
		}
		
		for (CrewTimecardDayDto tcd : crewTimecardDto.getTimecardDayList()) {
			if (tcd.getPayRate() == null) {
				tcd.setPayRate(BigDecimal.ZERO);	
			}
			
			if (tcd.getScaleOtRate() == null) {
				tcd.setScaleOtRate(BigDecimal.ZERO);
			}
			
			if (tcd.getHourlyPayRate() == null) {
				tcd.setHourlyPayRate(BigDecimal.ZERO);
			}
			
			if (tcd.getHourlyScaleRate() == null) {
				tcd.setHourlyScaleRate(BigDecimal.ZERO);
			}
			if (tcd.getHourlyOtRate() == null) {
				tcd.setHourlyOtRate(BigDecimal.ZERO);	
			}
			
			if (tcd.getOtPremiumBasedOn() == null) {
				tcd.setOtPremiumBasedOn(BigDecimal.ZERO);
			}
			
			if (tcd.getGuaranteeHours() == null) {
				tcd.setGuaranteeHours(BigDecimal.ZERO);
			}
			
			if (tcd.getSagMakeUpWardFromIn() == null) {
				tcd.setSagMakeUpWardFromIn(BigDecimal.ZERO);
			}
			
			if (tcd.getSagMakeUpWardFromOut() == null) {
				tcd.setSagMakeUpWardFromOut(BigDecimal.ZERO);
			}
			
			if (tcd.getSagMakeUpWardToIn() == null) {
				tcd.setSagMakeUpWardToIn(BigDecimal.ZERO);
			}
			
			if (tcd.getSagMakeUpWardToOut() == null) {
				tcd.setSagMakeUpWardToOut(BigDecimal.ZERO);
			}
			
			if (tcd.getSagNudePay() == null) {
				tcd.setSagNudePay(BigDecimal.ZERO);
			}
			
			if (tcd.getSagSmokePay() == null) {
				tcd.setSagSmokePay(BigDecimal.ZERO);
			}
			
			if (tcd.getSagStuntAdjustment() == null) {
				tcd.setSagStuntAdjustment(BigDecimal.ZERO);
			}
			
			if (tcd.getSagWardrobe() == null) {
				tcd.setSagWardrobe(BigDecimal.ZERO);
			}
			
			if (tcd.getSagWetPay() == null) {
				tcd.setSagWetPay(BigDecimal.ZERO);
			}
			
			if (tcd.getNdbTimeIn() == null) {
				tcd.setNdbTimeIn(BigDecimal.ZERO);
			}
			
			if (tcd.getNdbTimeOut() == null) {
				tcd.setNdbTimeOut(BigDecimal.ZERO);
			}
			
			if (tcd.getMeal1TimeIn() == null) {
				tcd.setMeal1TimeIn(BigDecimal.ZERO);
			}
			
			if (tcd.getMeal1TimeOut() == null) {
				tcd.setMeal1TimeOut(BigDecimal.ZERO);
			}
			
			if (tcd.getMeal2TimeIn() == null) {
				tcd.setMeal2TimeIn(BigDecimal.ZERO);
			}
			
			if (tcd.getMeal2TimeOut() == null) {
				tcd.setMeal2TimeOut(BigDecimal.ZERO);
			}
			
			if (tcd.getTimeSetDismissal() == null) {
				tcd.setTimeSetDismissal(BigDecimal.ZERO);
			}
			
			if (tcd.getTimeIn() == null) {
				tcd.setTimeIn(BigDecimal.ZERO);
			}
			
			if (tcd.getTimeOut() == null) {
				tcd.setTimeOut(BigDecimal.ZERO);
			}
			
			if (tcd.getTravelFromArrive() == null) {
				tcd.setTravelFromArrive(BigDecimal.ZERO);
			}
			
			if (tcd.getTravelFromLeave() == null) {
				tcd.setTravelFromLeave(BigDecimal.ZERO);
			}
			
			if (tcd.getTravelHours() == null) {
				tcd.setTravelHours(BigDecimal.ZERO);
			}
			
			if (tcd.getTravelToArrive() == null) {
				tcd.setTravelToArrive(BigDecimal.ZERO);
			}
			
			if (tcd.getTravelToLeave() == null) {
				tcd.setTravelToLeave(BigDecimal.ZERO);
			}
			
			if (tcd.getActualUnPaidTravelHours() == null) {
				tcd.setActualUnPaidTravelHours(BigDecimal.ZERO);
			}
			
			if (tcd.getUnPaidTravelHoursFrom() == null) {
				tcd.setUnPaidTravelHoursFrom(BigDecimal.ZERO);
			}
			
			if (tcd.getUnPaidTravelHoursTo() == null) {
				tcd.setUnPaidTravelHoursTo(BigDecimal.ZERO);
			}
			
			if (tcd.getRvHours() == null) {
				tcd.setRvHours(BigDecimal.ZERO);
			}
			
			if (tcd.getRvHoursOverride() == null) {
				tcd.setRvHoursOverride(BigDecimal.ZERO);
			}
			
			if (tcd.getBump() == null) {
				tcd.setBump(BigDecimal.ZERO);
			}
			
			if (tcd.getProdFee() == null) {
				tcd.setProdFee(BigDecimal.ZERO);
			}
			
			if (tcd.getProdFeeCap() == null) {
				tcd.setProdFeeCap(BigDecimal.ZERO);
			}
			
			if (tcd.getDistantProdFee() == null) {
				tcd.setDistantProdFee(BigDecimal.ZERO);
			}
			
			if (tcd.getDistantProdFeeCap() == null) {
				tcd.setDistantProdFeeCap(BigDecimal.ZERO);
			}
			
			if (tcd.getAllowance() == null) {
				tcd.setAllowance(BigDecimal.ZERO);
			}
			
			if (tcd.getOtherAdjustment() == null) {
				tcd.setOtherAdjustment(BigDecimal.ZERO);
			}
			
			if (tcd.getJob100() == null) {
				tcd.setJob100(BigDecimal.ZERO);
			}
			
			if (tcd.getJob150() == null) {
				tcd.setJob150(BigDecimal.ZERO);
			}
			
			if (tcd.getJob200() == null) {
				tcd.setJob200(BigDecimal.ZERO);
			}
			
			if (tcd.getVenueBaseMaintenance100() == null) {
				tcd.setVenueBaseMaintenance100(BigDecimal.ZERO);
			}
			
			if (tcd.getVenueBaseMaintenance150() == null) {
				tcd.setVenueBaseMaintenance150(BigDecimal.ZERO);
			}
			
			if (tcd.getVenueBaseMaintenance200() == null) {
				tcd.setVenueBaseMaintenance200(BigDecimal.ZERO);
			}
			
			if (tcd.getVenueConstructHours() == null) {
				tcd.setVenueConstructHours(BigDecimal.ZERO);
			}
			
			if (tcd.getVenueConstructMaintenance() == null) {
				tcd.setVenueConstructMaintenance(BigDecimal.ZERO);
			}
			
			if (tcd.getVenueHighHours() == null) {
				tcd.setVenueHighHours(BigDecimal.ZERO);
			}
			
			if (tcd.getVenueHighMaintenance() == null) {
				tcd.setVenueHighMaintenance(BigDecimal.ZERO);
			}
			
			if (tcd.getVenueLoading100() == null) {
				tcd.setVenueLoading100(BigDecimal.ZERO);
			}
			
			if (tcd.getVenueLoading150() == null) {
				tcd.setVenueLoading150(BigDecimal.ZERO);
			}
			
			if (tcd.getVenueLoading200() == null) {
				tcd.setVenueLoading200(BigDecimal.ZERO);
			}
			
			if (tcd.getWorked1xHours() == null) {
				tcd.setWorked1xHours(BigDecimal.ZERO);
			}
			
			if (tcd.getWorkedAllHours() == null) {
				tcd.setWorkedAllHours(BigDecimal.ZERO);
			}
			
			if (tcd.getPaid1xHours() == null) {
				tcd.setPaid1xHours(BigDecimal.ZERO);
			}
			
			if (tcd.getPaidAllHours() == null) {
				tcd.setPaidAllHours(BigDecimal.ZERO);
			}
			
			if (tcd.getSickOrVacationHours() == null) {
				tcd.setSickOrVacationHours(BigDecimal.ZERO);
			}
			
			if (tcd.getScaleOtRate() == null) {
				tcd.setScaleOtRate(BigDecimal.ZERO);
			}
			
			if (tcd.getMpAmount() == null) {
				tcd.setMpAmount(BigDecimal.ZERO);
			}
			
			if (tcd.getNpAmount() == null) {
				tcd.setNpAmount(BigDecimal.ZERO);
			}
			
			if (tcd.getNp1xAmount() == null) {
				tcd.setNp1xAmount(BigDecimal.ZERO);
			}
		}
	}
	
	public void setCrewTimecardDao(CrewTimecardDao crewTimecardDao) {
		this.crewTimecardDao = crewTimecardDao;
	}

	public void setHtgCalculationDao(HtgCalculationDao htgCalculationDao) {
		this.htgCalculationDao = htgCalculationDao;
	}

	public void setTimecardMessageDao(TimecardMessageDao timecardMessageDao) {
		this.timecardMessageDao = timecardMessageDao;
	}


}
