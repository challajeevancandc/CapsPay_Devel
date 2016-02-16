package com.capspay.service.timecard.impl;

import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.Iterator;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.CrewTimecardDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.HourTimecardDto;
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
								
								if(batchDefault.getTimeOut().doubleValue() > 0 ) {
									timecardDayDto.setWorkStatusDesc("Work");
								} else {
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
			
			
			tempDate = sdf.parse(crewTimecardDto.getStartOfWeek());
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
			}
			
			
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
			//Update Holiday Ind in Grid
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
			}
			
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
			
			/*Iterator<CrewTimecardHeaderDto> timecardIterator = employeeTimecardList.iterator();
			
			if(timecardIterator.hasNext()) {
				CrewTimecardHeaderDto crewTimecardHeaderDto = (CrewTimecardHeaderDto)timecardIterator.next();
				crewTimecardDto.setSsn(crewTimecardHeaderDto.getSsn());
				crewTimecardDto.setFirstName(crewTimecardHeaderDto.getFirstName());
				crewTimecardDto.setLastName(crewTimecardHeaderDto.getLastName());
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
			} else {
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
			}*/
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
		return crewTimecardDto;
	}

	@Override
	public CrewTimecardDto getCrewTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek, String type) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardFromBatch");
		try {
			CrewTimecardDto crewTimecardDto = new CrewTimecardDto();
			//CrewTimecardHeaderDto timecardHeaderDto = new CrewTimecardHeaderDto();
			crewTimecardDto = this.crewTimecardDao.getCrewTimecardFromBatch(batchId, timecardHeaderId, lastName, firstName, ssn, startOfWeek, type);

			if(crewTimecardDto != null) {
				crewTimecardDto = getCrewTimecardHeaderDetail(crewTimecardDto.getTimecardHeaderId());
				//timecardHeaderDto.setMessage(ApplicationConstants.EMPTY_STRING);
			} else {
				//timecardHeaderDto.setMessage("No more rows in the batch.");
			}
			return crewTimecardDto;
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
	public CrewTimecardDto saveOrUpdateCrewTimecard(CrewTimecardDto crewTimecardDto) throws Exception {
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
	public CrewTimecardDto getCrewTimecardHeaderDetail(Long timecardHeaderId) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getTimecardHeaderDetail");
		try {
			CrewTimecardDto timecardHeaderDto = new CrewTimecardDto();
			timecardHeaderDto = this.crewTimecardDao.getCrewTimecardHeaderDetail(timecardHeaderId);
			timecardHeaderDto.setTimecardDayList(crewTimecardDao.getCrewTimecardDayList(timecardHeaderId));
			return timecardHeaderDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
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
	
	public void setCrewTimecardDao(CrewTimecardDao crewTimecardDao) {
		this.crewTimecardDao = crewTimecardDao;
	}

}
