package com.capspay.service.timecard.impl;


import static com.capspay.utils.ApplicationConstants.ZERO;

import java.lang.reflect.InvocationTargetException;
import java.math.BigDecimal;
import java.math.RoundingMode;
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
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dao.timecard.HtgCalculationDao;
import com.capspay.dto.common.ErrorMessageDto;
import com.capspay.dto.htg.HtgDayScheduleRate;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.GrossDto;
import com.capspay.dto.timecard.ProjectEmployeeForTimecardDto;
import com.capspay.dto.timecard.TimecardDetailDto;
import com.capspay.dto.timecard.TimecardGrossDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.projects.ProjectEmployeeOccupation;
import com.capspay.model.timecard.TimecardDay;
import com.capspay.model.timecard.TimecardGross;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.projects.BatchService;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.service.timecard.TimecardComputeService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.DateUtil;

@Service(value = "crewTimecardService")
@Transactional
public class CrewTimecardServiceImpl extends ConcurrencyControllServiceUtility  implements CrewTimecardService {

	private static final Logger logger = LoggerFactory.getLogger(CrewTimecardServiceImpl.class);
	
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
	SimpleDateFormat sdfShort = new SimpleDateFormat("MM/dd");

	@Autowired
	private CrewTimecardDao crewTimecardDao;
	
	@Autowired
	private BatchService batchService;
	
	@Autowired
	private HtgCalculationDao htgCalculationDao;
	
	@Autowired
	private TimecardMessageDao timecardMessageDao;
	
	@Autowired 
	private HourTimecardDao timecardDao;
	
	@Autowired
	private TimecardComputeService timecardComputeService;
	
	List<ErrorMessageDto> errorMessageList = null;
	ErrorMessageDto errorMessage;
	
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
			// reading batch defaults by batch id
			crewTimecardDto = this.crewTimecardDao.getCrewTimecardDefaultsSettingByBatchId(batchId);
			Date tempDate = sdf.parse(crewTimecardDto.getStartOfWeek());
			tempDate = new Date(tempDate.getTime() + (4 * 3600000));
			if (crewTimecardDto.getTimecardSOW().equals("SUNPRIOR")) {
				// back date start of week to Sunday prior
				cal.setTime(tempDate);
				int dow = cal.get(Calendar.DAY_OF_WEEK) - 1;
				if (dow != 0) {
					tempDate = new Date(tempDate.getTime() - (dow * 24 * 3600000));
					crewTimecardDto.setStartOfWeek(sdf.format(new Date(tempDate.getTime())));
				}
			}
			
			for (int i = 0; i < noOfDays; i++) {
				cal.setTime(tempDate);
				int day = cal.get(Calendar.DAY_OF_WEEK);
				// String dow = getDOW(day);
				CrewTimecardDayDto timecardDayDto = new CrewTimecardDayDto();
				timecardDayDto.setGridIndex(i);
				//timecardDayDto.setGridDayOfWeek(day);
				timecardDayDto.setGridDate(sdf.format(tempDate));
				timecardDayDtoList.add(i, timecardDayDto);
				Date newDate = new Date(tempDate.getTime() + (24 * 3600000));
				tempDate = new Date(newDate.getTime());
			}

			if ("COMMERCIAL".equalsIgnoreCase(crewTimecardDto.getClientType())
					|| ("1DSAG".equalsIgnoreCase(crewTimecardDto.getTimecardType()))
					|| "VENUE".equalsIgnoreCase(crewTimecardDto.getClientType())) {
				if ("VENUE".equalsIgnoreCase(crewTimecardDto.getClientType())) {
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
			tempDate = new Date(tempDate.getTime() + (4 * 3600000));
			if (crewTimecardDto.getTimecardSOW().equals("SUNPRIOR")) {
				//backdate start of week to Sunday prior
				cal.setTime(tempDate);
				int dow = cal.get(Calendar.DAY_OF_WEEK) - 1;
				if (dow != 0) {
					tempDate = new Date(tempDate.getTime() - (dow * 24 * 3600000));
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
				int day = cal.get(Calendar.DAY_OF_WEEK) - 1;
				// String dow = getDOW(day);
				//timecardDayDto.setGridDayOfWeek(day);
				Date newDate2 = new Date(tempDate.getTime() + (24 * 3600000));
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
				crewTimecardDto.setOccupationCode(crewTimecardHeaderDto.getOccupationCode());
				crewTimecardDto.setJobTitle(crewTimecardHeaderDto.getJobTitle());
				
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
				crewTimecardDto.setEmployeeId(0);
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
			List<GrossDto> timecardDayDtos = new ArrayList<GrossDto>();
			timecardDayDtos = this.crewTimecardDao.getTimecardGrossList(timecardHeaderId);
			return timecardDayDtos;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<TimecardOccupationComboDto> getProjectEmployeeOccupationComboListForTimecard(Long projectEmployeeId) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getProjectEmployeeOccupationComboListForTimecard");
		try {
			List<TimecardOccupationComboDto> occupationDtos = new ArrayList<TimecardOccupationComboDto>();
			occupationDtos = this.crewTimecardDao.getProjectEmployeeOccupationComboListForTimecard(projectEmployeeId);
			return occupationDtos;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	
	@Override
	public CrewTimecardHeaderDto saveOrUpdateCrewTimecard(CrewTimecardHeaderDto crewTimecardDto) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardDayList");
		crewTimecardDto.setIsSucces(1);
		computeTimecard(crewTimecardDto);
		
		// Save time card details if everything okay.
		if (crewTimecardDto.getIsSucces() == 1) {
			BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
			
			// Save Crew time card
			ProjectEmployeeOccupationDto projectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
			ProjectEmployee projectEmployee = new ProjectEmployee();
			ProjectEmployeeOccupation projectEmployeeOccupation = new ProjectEmployeeOccupation();
			ProjectEmployeeForTimecardDto projectEmployeeForTimecardDto = new ProjectEmployeeForTimecardDto();
			ClientEmployee clientEmployee = new ClientEmployee();
			
			// Insert Or Update ClientEmployee - Assign clientEmployeeId
			if ((crewTimecardDto.getEmployeeId() == null || crewTimecardDto.getEmployeeId() <= 0)) {
				BeanUtils.copyProperties(clientEmployee, crewTimecardDto);
				clientEmployee.setDeleted(0);
				clientEmployee.setUpdateDatetime(new Date());
				clientEmployee = timecardDao.saveOrUpdateClientEmployee(clientEmployee);
//				clientEmployee.setClientEmployeeId(null);
				crewTimecardDto.setEmployeeId(clientEmployee.getClientEmployeeId());
			}
			
			projectEmployeeForTimecardDto = timecardDao.getExistingProjectEmployee(crewTimecardDto.getEmployeeId(), crewTimecardDto.getContractId(), crewTimecardDto.getContractUnionId(), crewTimecardDto.getScheduleId(), crewTimecardDto.getProjectId());
			
			if (projectEmployeeForTimecardDto == null) {
				// Create EmProjectEmployee 
				projectEmployee.setIsActive(1);
				crewTimecardDto.setProjectEmployeeId(0);
				BeanUtils.copyProperties(projectEmployee, crewTimecardDto);
				projectEmployee.setDeleted(0);
				projectEmployee.setClientEmployeeId(crewTimecardDto.getEmployeeId());
				projectEmployee.setContractUnionScheduleId(crewTimecardDto.getScheduleId());
				
				if (crewTimecardDto.getHireLocationId() == 0) {
					projectEmployee.setHireLocationId(null);
				}
				
				projectEmployee = timecardDao.saveOrUpdateProjectEmployee(projectEmployee);
				crewTimecardDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());
				
				// Create EmOccupation
				BeanUtils.copyProperties(projectEmployeeOccupation, crewTimecardDto);
				projectEmployeeOccupation.setOccupationId(null);
				projectEmployeeOccupation.setRateUnits(crewTimecardDto.getRateUnit());
				projectEmployeeOccupation.setPayRate(crewTimecardDto.getPayRate());
				projectEmployeeOccupation.setHourlyPayRate(crewTimecardDto.getHourlyPayRate());
				projectEmployeeOccupation.setEffectiveDate(crewTimecardDto.getStartOfWeek());
				projectEmployeeOccupation.setProjectEmployeeId(crewTimecardDto.getProjectEmployeeId());
				projectEmployeeOccupation.setContractUnionScheduleOccupationId(crewTimecardDto.getContractUnionScheduleOccupationId());
				projectEmployeeOccupation.setDeleted(0);
				
				projectEmployeeOccupation = timecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
				
				crewTimecardDto.setOccupationId(projectEmployeeOccupation.getOccupationId());
			} else if (projectEmployeeForTimecardDto.getProjectEmployeeId() != null) {
				crewTimecardDto.setProjectEmployeeId(projectEmployeeForTimecardDto.getProjectEmployeeId());
				
				// Check for existing project occupation
				projectEmployeeOccupationDto = timecardDao.getOccupationDetail(projectEmployeeForTimecardDto.getProjectEmployeeId(), crewTimecardDto.getContractUnionScheduleOccupationId());
				
				if (projectEmployeeOccupationDto != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0) {
					crewTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
					crewTimecardDto.setHourlyPayRate(projectEmployeeOccupationDto.getHourlyPayRate());
					crewTimecardDto.setOccupationId(projectEmployeeOccupationDto.getOccupationId());
				} else {
					// Create EmOccupation
					BeanUtils.copyProperties(projectEmployeeOccupation, crewTimecardDto);
					if (projectEmployeeOccupation.getOccupationId() == null || projectEmployeeOccupation.getOccupationId() < 1) {
						projectEmployeeOccupation.setOccupationId(null);
						projectEmployeeOccupation.setUpdateCount(0);
					} else {
						projectEmployeeOccupation.setUpdateCount(crewTimecardDto.getUpdateCount() + 1);
					}
					projectEmployeeOccupation.setUpdateDatetime(new Date());
					projectEmployeeOccupation.setRateUnits(crewTimecardDto.getRateUnit());
					projectEmployeeOccupation.setPayRate(crewTimecardDto.getPayRate());
					projectEmployeeOccupation.setHourlyPayRate(crewTimecardDto.getHourlyPayRate());
					projectEmployeeOccupation.setEffectiveDate(crewTimecardDto.getStartOfWeek());
					projectEmployeeOccupation.setDeleted(0);
					projectEmployeeOccupation = timecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
					crewTimecardDto.setOccupationId(projectEmployeeOccupation.getOccupationId());
					crewTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
					crewTimecardDto.setHourlyPayRate(projectEmployeeOccupation.getHourlyPayRate());
				}
			}
			
			TimecardHeader timecardHeader = new TimecardHeader();
			
			if (crewTimecardDto.getTimecardHeaderId() != null && crewTimecardDto.getTimecardHeaderId() > 0) {
				// Load stored time card header
				timecardHeader = getEntityById(TimecardHeader.class, crewTimecardDto.getTimecardHeaderId());
				//checkConcurrencyControl(crewTimecardDto.getUpdateCount(), timecardHeader.getUpdateCount());
				crewTimecardDto.setUpdateCount(crewTimecardDto.getUpdateCount() + 1);
			} 
			
			BeanUtils.copyProperties(timecardHeader, crewTimecardDto);
			timecardHeader.setPayRate(crewTimecardDto.getNegotiationRate());
			timecardHeader.setRateUnit(crewTimecardDto.getRateUnit());
			
			timecardHeader.setOccupationId(crewTimecardDto.getOccupationId());
			
			if (crewTimecardDto.getTimecardHeaderId() == null || crewTimecardDto.getTimecardHeaderId() == 0) {
				timecardHeader.setTimecardHeaderId(null);
			} 
			
			if (timecardHeader.getClientProductionJobNumberId() == null || timecardHeader.getClientProductionJobNumberId() == 0) {
				timecardHeader.setClientProductionJobNumberId(null);
			} 
			
			if (timecardHeader.getTimecardHeaderAdjustedFromId() == null || timecardHeader.getTimecardHeaderAdjustedFromId() == 0) {
				timecardHeader.setTimecardHeaderAdjustedFromId(null);
			} 
	
			timecardHeader.setIsOverrideConsecDays(crewTimecardDto.getDayOverride() > 0 ? 1 : 0);
			
			timecardHeader.setUpdateDatetime(Calendar.getInstance().getTime());
			timecardHeader.setCreatedBy(crewTimecardDto.getUpdateUser());
			timecardHeader.setPayFrequency(crewTimecardDto.getTaxFrequency());
			timecardHeader.setIsPayPremiumOT(crewTimecardDto.getIsPayPremiumOt()); 
			
			timecardHeader.setOtPremiumBasedOn(crewTimecardDto.getPayPremiumOTBasedOn());
	
			if (crewTimecardDto.getEorEmployeeId() == null || crewTimecardDto.getEorEmployeeId() == 0) {
				timecardHeader.setEorEmployeeId(null);
			}
			
			if (crewTimecardDto.getStartOfWeek() != null) {
				Date startOfWeek = DateUtil.parseDate(crewTimecardDto.getStartOfWeek());
				
				Calendar cal = Calendar.getInstance();
				cal.setTime(startOfWeek);
			    Integer dayOftheYear = cal.get(Calendar.DAY_OF_YEAR); // Dy
			    Integer weekOfStartOfweek = cal.get(Calendar.WEEK_OF_YEAR); //Wk
			    Integer yearOfStartOfweek = cal.get(Calendar.YEAR);
				Integer monthOfStartOfweek = cal.get(Calendar.MONTH) + 1;
				Integer dayOfStartOfweek = cal.get(Calendar.DAY_OF_MONTH);
				Integer quarterOfStartOfweek = ((monthOfStartOfweek-1)/3) + 1;
			    
				timecardHeader.setWorkPeriodD(yearOfStartOfweek * 1000 + dayOftheYear);
				timecardHeader.setWorkPeriodW(yearOfStartOfweek * 100 + weekOfStartOfweek);
				timecardHeader.setWorkPeriodBW((int) (yearOfStartOfweek * 100 + java.lang.Math.floor(weekOfStartOfweek / 2)));
				timecardHeader.setWorkPeriodSM(yearOfStartOfweek * 100 + (dayOfStartOfweek <= 15 ? (monthOfStartOfweek * 2) - 1 : monthOfStartOfweek * 2));
				timecardHeader.setWorkPeriodM(yearOfStartOfweek * 100 + monthOfStartOfweek);
				timecardHeader.setWorkPeriodQ(yearOfStartOfweek * 100 + quarterOfStartOfweek);
				timecardHeader.setWorkPeriodSA(yearOfStartOfweek * 100 + (monthOfStartOfweek < 7 ? 1 : 2));
				timecardHeader.setWorkPeriodA(yearOfStartOfweek);
			}
			
			timecardHeader.setIsNoPension(0);
			
			timecardHeader = timecardDao.saveOrUpdateTimecardHeader(timecardHeader);
			
			if (crewTimecardDto.getTimecardHeaderId() != null && crewTimecardDto.getTimecardHeaderId() > 0) {
				timecardDao.deleteTimecardGross(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getUpdateUser());
			}
			BeanUtils.copyProperties(crewTimecardDto, timecardHeader);
			
			BigDecimal totalEmployeeGross = ZERO;
			
			if (timecardHeader.getTimecardHeaderId() != null && timecardHeader.getTimecardHeaderId() > 0) {
				// Save Day information
				for (CrewTimecardDayDto timecardDayDto : crewTimecardDto.getTimecardDayList()) {
					
					if (StringUtils.isNotBlank(timecardDayDto.getWorkStatus())) {
						TimecardDay timecardDay = new TimecardDay();
						
						if (timecardDayDto.getTimecardDayId() != null && timecardDayDto.getTimecardDayId() > 0) {
							// Load stored time card header
							timecardDay = getEntityById(TimecardDay.class, timecardDayDto.getTimecardDayId());
							timecardDayDto.setUpdateCount(crewTimecardDto.getUpdateCount() + 1);
						} 
						
						timecardDayDto.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
						BeanUtils.copyProperties(timecardDay, timecardDayDto);
						
						if (timecardDayDto.getLocationId() == 0) {
							timecardDay.setLocationId(null);
							timecardDay.setProjectLocationId(null);
						}
						
						if (timecardDayDto.getContractUnionScheduleOccupationId() == 0 || timecardDayDto.getContractUnionScheduleOccupationId() == crewTimecardDto.getContractUnionScheduleOccupationId()) {
							timecardDay.setContractUnionScheduleOccupationId(null);
							timecardDay.setOccupationId(null);
						} else {
							timecardDay.setContractUnionScheduleOccupationId(timecardDayDto.getContractUnionScheduleOccupationId());
							
							if (timecardDayDto.getOccupationId() == 0) {
								timecardDay.setOccupationId(null);
							} else {
								timecardDay.setOccupationId(timecardDayDto.getOccupationId());
							}
						}
						
						timecardDay.setGrindIndex(timecardDayDto.getGridIndex());
						timecardDay.setGridDayOfWeek(timecardDayDto.getGridDayNumber());
						timecardDay.setGridWorkDayNumber(timecardDayDto.getGridConsecutiveDay());
						
						timecardDay.setWorkStatus(timecardDayDto.getWorkStatusDescription());
						
						timecardDay.setUpdateUser(timecardHeader.getUpdateUser());
						timecardDay.setUpdateDatetime(Calendar.getInstance().getTime());
						
						
						timecardDay = timecardDao.saveOrUpdateTimecardDay(timecardDay);
						
						timecardDayDto.setTimecardDayId(timecardDay.getTimecardDayId());
						
						if (timecardDayDto.getTimecardGrossList() != null) {
							for (TimecardGrossDto tcgDto : timecardDayDto.getTimecardGrossList()) {

								TimecardGross tcg = new TimecardGross();
								
								BeanUtils.copyProperties(tcg, tcgDto);
								tcg.setTimecardGrossId(null);
								tcg.setTcFringePayoutId(null);
								tcg.setIdTcTimecardDayHnwPayout(null);
								
								tcg.setUpdateUser(timecardHeader.getUpdateUser());
								tcg.setUpdateDatetime(Calendar.getInstance().getTime());
								tcg.setUpdateCount(0);
								
								tcg.setMultiplier(tcgDto.getMultiplier());
								tcg.setHours(tcgDto.getHours());
								
								tcg.setIsFromCalculation(1);
								tcg.setPayTypeCode(tcgDto.getPayTypeCode());
								
								if (timecardDayDto.getContractUnionScheduleOccupationId() != 0) {
									tcg.setContractUnionScheduleOccupationId(timecardDayDto.getContractUnionScheduleOccupationId());
								} else {
									tcg.setContractUnionScheduleOccupationId(crewTimecardDto.getContractUnionScheduleOccupationId());
								}
								
								tcg.setTimecardDayId(timecardDayDto.getTimecardDayId());
								tcg.setTimecardHeaderId(timecardDayDto.getTimecardHeaderId());
								tcg.setOccupationId(timecardDay.getOccupationId());
								tcg.setContractId(crewTimecardDto.getContractId());
								tcg.setUnionId(crewTimecardDto.getUnionId());
								tcg.setUnionLocalId(crewTimecardDto.getUnionLocalId());
								tcg.setProjectEmployeeId(crewTimecardDto.getProjectEmployeeId());
								
								if (timecardDayDto.getProjectLocationId() > 0) {
									tcg.setProjectLocationId(timecardDayDto.getProjectLocationId());
									tcg.setGeoCode(timecardDayDto.getGeocode());
								} else {
									tcg.setProjectLocationId(crewTimecardDto.getProjectLocationId());
									tcg.setGeoCode(crewTimecardDto.getGeocode());
								}
								
								if (timecardDayDto.getClientProductionJobNumberId() > 0) {
									tcg.setClientProductionJobNumberId(timecardDayDto.getClientProductionJobNumberId());
								} else {
									tcg.setClientProductionJobNumberId(timecardHeader.getClientProductionJobNumberId());
								}
								
								tcg.setDayNumber(timecardDayDto.getGridDayNumber());
								
								tcg.setTk1Value(timecardDayDto.getTk1Value() == null || timecardDayDto.getTk1Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDayDto.getTk1Value());
								tcg.setTk2Value(timecardDayDto.getTk2Value() == null || timecardDayDto.getTk2Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDayDto.getTk2Value());
								tcg.setTk3Value(timecardDayDto.getTk3Value() == null || timecardDayDto.getTk3Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDayDto.getTk3Value());
								tcg.setTk4Value(timecardDayDto.getTk4Value() == null || timecardDayDto.getTk4Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDayDto.getTk4Value());
								tcg.setTk5Value(timecardDayDto.getTk5Value() == null || timecardDayDto.getTk5Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDayDto.getTk5Value());
								tcg.setTk6Value(timecardDayDto.getTk6Value() == null || timecardDayDto.getTk6Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDayDto.getTk6Value());
								tcg.setTk7Value(timecardDayDto.getTk7Value() == null || timecardDayDto.getTk7Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDayDto.getTk7Value());
								tcg.setTk8Value(timecardDayDto.getTk8Value() == null || timecardDayDto.getTk8Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDayDto.getTk8Value());
								tcg.setTk9Value(timecardDayDto.getTk9Value() == null || timecardDayDto.getTk9Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDayDto.getTk9Value());
								tcg.setTk10Value(timecardDayDto.getTk10Value() == null || timecardDayDto.getTk10Value() == ApplicationConstants.EMPTY_STRING ? null : timecardDayDto.getTk10Value());
								
								tcg.setWorkStartDate(timecardDayDto.getGridDate());
								tcg.setWorkEndDate(timecardDayDto.getGridDate());
								
								if (tcg.getMultiplier() < 1000) {
									tcg.setScale(new BigDecimal(tcg.getMultiplier()).divide(new BigDecimal("100"), 4, RoundingMode.HALF_UP));
								} else {
									tcg.setScale(BigDecimal.ONE);
								}
								
								// Negotiate rate.
								if (timecardDayDto.getPayRate().compareTo(ZERO) > 0) {
									tcg.setPayRate(timecardDayDto.getPayRate());	
								} else {
									tcg.setPayRate(crewTimecardDto.getNegotiationRate());
								}
								
		/*						if (timecardDayDto.getHourlyPayRate().compareTo(ZERO) > 0) {
									tcg.setCalcPayRate(timecardDayDto.getHourlyPayRate());	
									tcg.setHourlyPayRate(timecardDayDto.getHourlyPayRate());	
								} else {
									tcg.setCalcPayRate(crewTimecardDto.getHourlyPayRate());
									tcg.setHourlyPayRate(crewTimecardDto.getHourlyPayRate());	
								}*/
								
								if (timecardDayDto.getHourlyScaleRate().compareTo(ZERO) > 0) {
									tcg.setHourlyScaleRate(timecardDayDto.getHourlyScaleRate());
								} else {
									tcg.setHourlyScaleRate(crewTimecardDto.getHourlyScaleRate());
								}
								
								if (timecardDayDto.getHourlyOtRate().compareTo(ZERO) > 0) {
									tcg.setHourlyOtRate(timecardDayDto.getHourlyOtRate());
								} else {
									tcg.setHourlyOtRate(crewTimecardDto.getHourlyOTRate());
								}
								
								
								if (StringUtils.isNotBlank(timecardDayDto.getWorkState())) {
									tcg.setWorkState(timecardDayDto.getWorkState());
								} else {
									tcg.setWorkState(crewTimecardDto.getWorkState());
								}
								tcg.setPayTypeId(tcg.getPayTypeId() < 1 ? null : tcg.getPayTypeId());
								tcg.setBenefitHourlyScaleRate(ZERO);
								tcg = timecardDao.saveOrUpdateTimecardGross(tcg);
								
								totalEmployeeGross = totalEmployeeGross.add(tcg.getGross());
							}
						}
						
					}
				}
				timecardHeader.setTotalGross(totalEmployeeGross.setScale(2, RoundingMode.HALF_UP));
				crewTimecardDto.setTotalEmployeeGross(totalEmployeeGross.setScale(2, RoundingMode.HALF_UP));
				timecardDao.updatePayCodes(crewTimecardDto.getTimecardHeaderId());
				timecardDao.refreshTimecardHeader(timecardHeader);
			}
		}
		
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
			
			if (timecardDayDto.getTimeIn() == null)
				timecardDayDto.setTimeIn(ZERO);
			if (timecardDayDto.getTimeOut() == null)
				timecardDayDto.setTimeOut(ZERO);
			if (timecardDayDto.getTk1Value() == null)
				timecardDayDto.setTk1Value("");
			if (timecardDayDto.getTravelToLeave() == null)
				timecardDayDto.setTravelToLeave(ZERO);
			if (timecardDayDto.getTravelToArrive() == null)
				timecardDayDto.setTravelToArrive(ZERO);
			if (timecardDayDto.getTravelFromLeave() == null)
				timecardDayDto.setTravelFromLeave(ZERO);
			if (timecardDayDto.getTravelFromArrive() == null)
				timecardDayDto.setTravelFromArrive(ZERO);
			if (timecardDayDto.getSagMakeUpWardToIn() == null)
				timecardDayDto.setSagMakeUpWardToIn(ZERO);
			if (timecardDayDto.getSagMakeUpWardToOut() == null)
				timecardDayDto.setSagMakeUpWardToOut(ZERO);
			if (timecardDayDto.getSagMakeUpWardFromIn() == null)
				timecardDayDto.setSagMakeUpWardFromIn(ZERO);
			if (timecardDayDto.getSagMakeUpWardFromOut() == null)
				timecardDayDto.setSagMakeUpWardFromOut(ZERO);
			if (timecardDayDto.getMeal2TimeIn() == null)
				timecardDayDto.setMeal2TimeIn(ZERO);
			if (timecardDayDto.getMeal2TimeOut() == null)
				timecardDayDto.setMeal2TimeOut(ZERO);
			if (timecardDayDto.getTravelHours() == null)
				timecardDayDto.setTravelHours(ZERO);
			if (timecardDayDto.getUnPaidTravelHoursFrom() == null)
				timecardDayDto.setUnPaidTravelHoursFrom(ZERO);
			if (timecardDayDto.getUnPaidTravelHoursTo() == null)
				timecardDayDto.setUnPaidTravelHoursTo(ZERO);
			if (timecardDayDto.getTimeSetDismissal() == null)
				timecardDayDto.setTimeSetDismissal(ZERO);
			// if(timecardDayDto.getIsWaiveNp() == null)
			// timecardDayDto.setIsWaiveNp(0);
			if (timecardDayDto.getRvHoursOverride() == null)
				timecardDayDto.setRvHoursOverride(ZERO);
			if (timecardDayDto.getRvHours() == null)
				timecardDayDto.setRvHours(ZERO);
			if (timecardDayDto.getPayRate() == null)
				timecardDayDto.setPayRate(ZERO);
			if (timecardDayDto.getWorkZone() == null)
				timecardDayDto.setWorkZone("");
			if (timecardDayDto.getHourlyOtRate() == null)
				timecardDayDto.setHourlyOtRate(ZERO);
			if (timecardDayDto.getVenueHighMaintenance() == null)
				timecardDayDto.setVenueHighMaintenance(ZERO);
			if (timecardDayDto.getVenueConstructMaintenance() == null)
				timecardDayDto.setVenueConstructMaintenance(ZERO);
			if (timecardDayDto.getVenueRiggingMaintenance() == null)
				timecardDayDto.setVenueRiggingMaintenance(ZERO);
			if (timecardDayDto.getVenueBaseMaintenance100() == null)
				timecardDayDto.setVenueBaseMaintenance100(ZERO);
			if (timecardDayDto.getVenueBaseMaintenance150() == null)
				timecardDayDto.setVenueBaseMaintenance150(ZERO);
			if (timecardDayDto.getVenueBaseMaintenance200() == null)
				timecardDayDto.setVenueBaseMaintenance200(ZERO);
			if (timecardDayDto.getVenueLoading100() == null)
				timecardDayDto.setVenueLoading100(ZERO);
			if (timecardDayDto.getVenueLoading150() == null)
				timecardDayDto.setVenueLoading150(ZERO);
			if (timecardDayDto.getVenueLoading200() == null)
				timecardDayDto.setVenueLoading200(ZERO);
			if (timecardDayDto.getJob100() == null)
				timecardDayDto.setJob100(ZERO);
			if (timecardDayDto.getJob150() == null)
				timecardDayDto.setJob150(ZERO);
			
			if (timecardDayDto.getJob200() == null) {
				timecardDayDto.setJob200(ZERO);
			}
			
			
			
			//check for holiday button
			if(timecardDayDto.getIsContractUnionHoliday() == 1) {
				crewTimecardDto.setIsHolidayFound(1);
			} 
			/*else {
				crewTimecardDto.setIsHolidayFound(0);
			}*/
			//check for halfday button
			if(crewTimecardDto.getIsNonUnion() == 1) {
				timecardDayDto.setIsHalfDay(0);
			} else {
				//Only Unions can have half days 
				if(crewTimecardDto.getIsHalfDayAllowed() == 1) {
					if(timecardDayDto.getIsHalfDay() == 1) {
						crewTimecardDto.setIsHalfDayFound(1);
					}
					/*else {
						crewTimecardDto.setIsHalfDayFound(0);
					}*/
				} else {
					timecardDayDto.setIsHalfDay(0);
				}
			}
			//check for work status button
			if(timecardDayDto.getWorkStatus() != null && (timecardDayDto.getWorkStatus().compareTo(" ") > 0)) {
				crewTimecardDto.setIsWorkStatusFound(1);
			}
			/*else {
				crewTimecardDto.setIsWorkStatusFound(0);
			}*/
			
			if((timecardDayDto.getWorkStatus() != null && timecardDayDto.getWorkStatus().compareTo(" ") > 0)
				|| (timecardDayDto.getTimeIn().doubleValue() > 0 || timecardDayDto.getTimeOut().doubleValue() > 0 || timecardDayDto.getTk1Value().compareTo(" ") > 0)) {
				//check for on prod button
				if(timecardDayDto.getIsProduction() == 1 && !crewTimecardDto.getClientType().equalsIgnoreCase("COMMERCIAL") && !(crewTimecardDto.getClientType().equalsIgnoreCase("VENUE") || crewTimecardDto.getTimecardType().equalsIgnoreCase("VENUE")) ) {
					crewTimecardDto.setIsOnProductionFound(1);
				}
				/*else {
					crewTimecardDto.setIsOnProductionFound(0);
				}*/
				
				////check for workZone button
				if(timecardDayDto.getWorkZone() != null && timecardDayDto.getWorkZone().compareTo(" ") < 0) {
					crewTimecardDto.setIsWorkZoneFound(1);
				} 
				/*else {
					crewTimecardDto.setIsWorkZoneFound(0);
				}*/
				
				//check for client production job number
				/*if(timecardDayDto.getClientProductionJobNumberId() != crewTimecardDto.getClientProductionJobNumberId()) {
					timecardDayDto.setClientProductionJobNumberId(crewTimecardDto.getClientProductionJobNumberId());
				} else {
					timecardDayDto.setClientProductionJobNumberId(0);
				}*/
				
				//check for travel times button
				if((timecardDayDto.getTravelToLeave() != null && timecardDayDto.getTravelToLeave().doubleValue() != 0)
					|| (timecardDayDto.getTravelToArrive() != null && timecardDayDto.getTravelToArrive().doubleValue() != 0)
					|| (timecardDayDto.getTravelFromLeave()!= null && timecardDayDto.getTravelFromLeave().doubleValue() != 0)
					|| (timecardDayDto.getTravelFromArrive() != null && timecardDayDto.getTravelFromArrive().doubleValue() != 0)) {
					crewTimecardDto.setIsTravelTimesFound(1);
				}
				/*else {
					crewTimecardDto.setIsTravelTimesFound(0);
				}*/
				//check for makeup button
				if((timecardDayDto.getSagMakeUpWardToIn() != null && timecardDayDto.getSagMakeUpWardToIn().doubleValue() != 0)
						|| (timecardDayDto.getSagMakeUpWardToOut() != null && timecardDayDto.getSagMakeUpWardToOut().doubleValue() != 0)
						|| (timecardDayDto.getSagMakeUpWardFromIn() != null && timecardDayDto.getSagMakeUpWardFromIn().doubleValue() != 0)
						|| (timecardDayDto.getSagMakeUpWardFromOut() != null && timecardDayDto.getSagMakeUpWardFromOut().doubleValue() != 0)) {
					crewTimecardDto.setIsMakeupFound(1);
				} 
				/*else {
					crewTimecardDto.setIsMakeupFound(0);
				}*/
				
				//check for ndb button
				if(timecardDayDto.getIsNdb() == 1) {
					crewTimecardDto.setIsNdbFound(1);
				}
				/*else {
					crewTimecardDto.setIsNdbFound(0);
				}*/
				
				//check for meal 2 button
				if ((timecardDayDto.getMeal2TimeIn() != null && timecardDayDto.getMeal2TimeIn().doubleValue() > 0)
						|| (timecardDayDto.getMeal2TimeOut() != null && timecardDayDto.getMeal2TimeOut().doubleValue() > 0)) {
					crewTimecardDto.setIsMeal2Found(1);
				}
				/*else {
					crewTimecardDto.setIsMeal2Found(0);
				}*/
				
				//check for grace button
				if(timecardDayDto.getIsApplyGracePeriod1() == 1 || timecardDayDto.getIsApplyGracePeriod2() == 1
						|| timecardDayDto.getIsApplyWrapPeriod() == 1) {
					crewTimecardDto.setIsGraceFound(1);
				} 
				/*else {
					crewTimecardDto.setIsGraceFound(0);
				}*/
				
				//check for walking button
				if(crewTimecardDto.getIsAllowWalkingMeals() == 1 && (timecardDayDto.getIsWalkingMeal1() == 1 || timecardDayDto.getIsWalkingMeal2() == 1)) {
					crewTimecardDto.setIsWalkingFound(1);
				}
				/*else {
					crewTimecardDto.setIsWalkingFound(0);
				}*/
				//check for travel hours button
				if (!crewTimecardDto.getUnionId().contains("DGA") && crewTimecardDto.getIsHideDriveTime() != 1
						&& timecardDayDto.getTravelHours() != null
						&& timecardDayDto.getTravelHours().doubleValue() != 0) {
					crewTimecardDto.setIsTravelHoursFound(1);
				} 
				/*else {
					crewTimecardDto.setIsTravelHoursFound(0);
				}*/
				
				//check for unpaid travel hours button
				if ((timecardDayDto.getUnPaidTravelHoursFrom() != null && timecardDayDto.getUnPaidTravelHoursFrom().doubleValue() != 0)
						|| (timecardDayDto.getUnPaidTravelHoursTo() != null && timecardDayDto.getUnPaidTravelHoursTo().doubleValue() != 0)) {
					crewTimecardDto.setIsUnpaidTravelHoursFound(1);
				}
				
				/*else {
					crewTimecardDto.setIsUnpaidTravelHoursFound(0);
				}*/
				
				//check for set dismissal button
				if((timecardDayDto.getTimeSetDismissal() != null && timecardDayDto.getTimeSetDismissal().doubleValue() != 0 )) {
					crewTimecardDto.setIsSetDismissalFound(1);
				}
				/*else {
					crewTimecardDto.setIsSetDismissalFound(0);
				}*/
				
				//crewTimecardDto.getIsOptionToWaiveMp().equals(1);
				//(new Integer(1)).equals(crewTimecardDto.getIsOptionToWaiveMp())
				//check for waive mp button
				if( crewTimecardDto.getIsOptionToWaiveMp() != 1) {
					timecardDayDto.setIsWaiveMp1(0);
					timecardDayDto.setIsWaiveMp2(0);
				} else {
					/*timecardDayDto.setIsWaiveMp1(1);
					timecardDayDto.setIsWaiveMp2(1);*/
					if((timecardDayDto.getIsWaiveMp1() != null && timecardDayDto.getIsWaiveMp1() == 1)
							|| (timecardDayDto.getIsWaiveMp2() != null && timecardDayDto.getIsWaiveMp2() == 1)
							) {
						crewTimecardDto.setIsWaiveMPFound(1);
					}
					/*else {
						crewTimecardDto.setIsWaiveMPFound(0);
					}*/
				}
				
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
					} 
					/*else {
						crewTimecardDto.setIsForceFound(0);
					}*/
				}
				
				////check for work location button
				if(timecardDayDto.getLocationId() > 0 && crewTimecardDto.getLocationId() > 0 
						&& (timecardDayDto.getLocationId() != crewTimecardDto.getLocationId() || timecardDayDto.getProjectLocationId() != crewTimecardDto.getProjectLocationId())) {
					crewTimecardDto.setIsLocationFound(1);
				}
				
				/*else {
					crewTimecardDto.setIsLocationFound(0);
				}*/
				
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
								crewTimecardDto.setPayPremiumOTBasedOn(timecardDayDto.getGuaranteeHours());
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
				}
				/*else {
					crewTimecardDto.setIsTrackingKeyFound(0);
				}*/
				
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
				}
				/*else {
					crewTimecardDto.setIsLoadingFound(0);
				}*/
				
				//check for day split button
				if(timecardDayDto.getJob100().doubleValue() > 0 ||
					timecardDayDto.getJob150().doubleValue() > 0 ||
					timecardDayDto.getJob200().doubleValue() > 0
				) {
					crewTimecardDto.setIsDaySplitFound(1);
				} 
				
				/*else {
					crewTimecardDto.setIsDaySplitFound(0);
				}*/
				
				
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
				timecardDayDto.setIsWaiveMp1(0);
				timecardDayDto.setIsWaiveMp2(0);
				/*timecardDayDto.setIsWaiveNp(0);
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
				}
				/*else {
					crewTimecardDto.setIsOnProductionFound(0);
				}*/
				
				//check for client production job number
				/*if(timecardDayDto.getClientProductionJobNumberId() != crewTimecardDto.getClientProductionJobNumberId()) {
					timecardDayDto.setClientProductionJobNumberId(crewTimecardDto.getClientProductionJobNumberId());
				} else {
					timecardDayDto.setClientProductionJobNumberId(0);
				}*/
				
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
				} 
				/*else {
					crewTimecardDto.setIsGraceFound(0);
				}*/
				
				//check for ndb button
				if(timecardDayDto.getIsNdb() == 1) {
					crewTimecardDto.setIsNdbFound(1);
				}
				/*else {
					crewTimecardDto.setIsNdbFound(0);
				}*/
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
			//timecardDayDto.setGridDayOfWeek(i + 1);
			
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
			/*timecardDayDto.setIsWaive150(0);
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
	
	
	private void computeTimecard(CrewTimecardHeaderDto tch) throws ParseException, IllegalAccessException, InvocationTargetException {
		
		// Fix null values for BigDecimal
		resetNullsForTcHeader(tch);
		
		CrewTimeCardHtgDetails crewTimeCardHtgDetails = new CrewTimeCardHtgDetails();
		
		// Read Batch Information
		
		//crewTimeCardHtgDetails = htgCalculationDao.getBatchInformation(tch.getBatchId());
		crewTimeCardHtgDetails = assignContractAndScheduleInformation(crewTimeCardHtgDetails, tch);
		
		
		if (tch.getIsSucces() == 0) {
			return;
		}
		
		// Read contract information. 
		Map<String, Object> params = new HashMap<String, Object>();
		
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
				if ("DISTANT".equalsIgnoreCase(crewTimeCardHtgDetails.getWeekType())) {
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
			tch.setHourlyOTRate(tch.getNegotiationRate().divide(tch.getPayPremiumOTBasedOn(), 6, RoundingMode.HALF_UP));
			
			// set hourly rate for each day
			
			// TODO: check functionality @ line #10104
		} else if (crewTimeCardHtgDetails.getIsScaleOtIndicator() == 0) {
			tch.setHourlyOTRate(ZERO);
		}
		
		if ("COMMERCIAL".equalsIgnoreCase(tch.getClientType())) {
			crewTimeCardHtgDetails.setIsCommercialCard(1);
		} else {
			crewTimeCardHtgDetails.setIsCommercialCard(0);
		}
		
		if (crewTimeCardHtgDetails.getIsExemptIndicator() == 1) {
			timecardComputeService.processExemptTimecard(tch, crewTimeCardHtgDetails);
		} else {
			timecardComputeService.processNonExemptTimecard(tch, crewTimeCardHtgDetails);
		}
		
		
	}
	
	private CrewTimeCardHtgDetails assignContractAndScheduleInformation(CrewTimeCardHtgDetails crewTimeCardHtgDetails, CrewTimecardHeaderDto tch) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", tch.getProjectId());
		params.put("clientId", tch.getClientId());
		params.put("locationId", tch.getLocationId());
		params.put("unionLocalId", tch.getUnionLocalId());
		params.put("scheduleOccCode", tch.getOccupationCode());
		params.put("contractType", tch.getContractType());
		
		// Get ContractIds
		
		List<Integer> contractIds = htgCalculationDao.getUniqueContractId(params);
		errorMessageList = new ArrayList<ErrorMessageDto>();
		
		//
		if (contractIds == null || contractIds.isEmpty()) {
			// No Contract Found
			tch.setIsSucces(0);
			
			errorMessage = new ErrorMessageDto(0, "Error - No Contract Found, check the Work / Hire Location / Union Id / Job combination or contact System Support - Compute cancelled.");
			errorMessageList.add(errorMessage);
			tch.setErrorMessageList(errorMessageList);
			return crewTimeCardHtgDetails;
		} else if (contractIds.size() > 1) {
			//	More than one contract found; check for hire location
			tch.setIsRequiredHireLocation(1);
			if (tch.getHireLocationId() == 0) {
				// Throw error message as hire location is required.
				tch.setIsSucces(0);
				errorMessage = new ErrorMessageDto(0, "Error - Please verify the Work Location, Union and Job Title, then enter a Hire Location in the field provided and press the 'Compute and Save' button.");
				errorMessageList.add(errorMessage);
				tch.setErrorMessageList(errorMessageList);
				return crewTimeCardHtgDetails;
			}
			params.put("hireLocationId", tch.getHireLocationId());
			contractIds = htgCalculationDao.getUniqueContractIdByHireLocations(params);
			
			if (contractIds == null || contractIds.isEmpty()) {
				// No Contract Found with hire location
				tch.setIsSucces(0);
				errorMessage = new ErrorMessageDto(0, "Error - More than 1 Contract found for selected Union/Job, contact System Support - Compute cancelled.");
				errorMessageList.add(errorMessage);
				tch.setErrorMessageList(errorMessageList);
				return crewTimeCardHtgDetails;
			} else if (contractIds.size() > 1) {
				// More than one contract found for same hire location
				tch.setIsSucces(0);
				errorMessage = new ErrorMessageDto(0, "Error - More than 1 Contract found for selected Union/Job, check the Work / Hire Location / Union Id / Job combination - Compute cancelled.");
				errorMessageList.add(errorMessage);
				tch.setErrorMessageList(errorMessageList);
				return crewTimeCardHtgDetails;
			}
		} 
		//
		tch.setIsSucces(1);
		
		params.put("contractId", contractIds.get(0));
		crewTimeCardHtgDetails = htgCalculationDao.getContractInformation(params);
		tch.setContractId(contractIds.get(0));
		tch.setScheduleId(crewTimeCardHtgDetails.getScheduleId());
		tch.setContractUnionScheduleOccupationId(crewTimeCardHtgDetails.getScheduleOccupationId());
		tch.setContractUnionId(crewTimeCardHtgDetails.getUnionContractId());
		
		
		tch.setHourlyOTRate(crewTimeCardHtgDetails.getHourlyScaleOtRate());
		tch.setDistantHourlyOtRate(crewTimeCardHtgDetails.getDistantScheduleScaleOtRate());
		
		tch.setHourlyScaleRate(crewTimeCardHtgDetails.getHourlyScaleRate());
		tch.setScaleOtRate(crewTimeCardHtgDetails.getHourlyScaleOtRate());
		tch.setTimecardType(crewTimeCardHtgDetails.getTimecardType());
		tch.setTimecardTypeId(crewTimeCardHtgDetails.getTimecardTypeId());
		
		if (tch.getRateUnit().equalsIgnoreCase("H")) {
			if (crewTimeCardHtgDetails.getIsDisAllowPayHourly() == 1) {
				tch.setIsSucces(0);
				errorMessage = new ErrorMessageDto(0, "Error - Hourly Rate Unit not allowed for this Contract/Schedule - Compute cancelled.");
				errorMessageList.add(errorMessage);
				tch.setErrorMessageList(errorMessageList);
				return crewTimeCardHtgDetails;
			} else {
				if ((crewTimeCardHtgDetails.getIsDisAllowPayHourlyGuarantee() == 1)
						&& (tch.getGuaranteeHours().compareTo(BigDecimal.ZERO) > 0)) {
					tch.setIsSucces(0);
					errorMessage = new ErrorMessageDto(0, "Error - Guaranteed Hours not allowed with an Hourly Rate Unit for this Contract/Schedule - Compute cancelled.");
					errorMessageList.add(errorMessage);
					tch.setErrorMessageList(errorMessageList);
					return crewTimeCardHtgDetails;
				}
			}
		} else {
			if (tch.getRateUnit().equalsIgnoreCase("D")) {
				if (crewTimeCardHtgDetails.getIsDisAllowPayDaily() == 1) {
					tch.setIsSucces(0);
					errorMessage = new ErrorMessageDto(0, "Error - Daily Rate Unit not allowed for this Contract/Schedule - Compute cancelled.");
					errorMessageList.add(errorMessage);
					tch.setErrorMessageList(errorMessageList);
					return crewTimeCardHtgDetails;
				}
			} else {
				if (crewTimeCardHtgDetails.getIsDisAllowPayWeekly() == 1) {
					tch.setIsSucces(0);
					errorMessage = new ErrorMessageDto(0, "Error - Weekly Rate Unit not allowed for this Contract/Schedule - Compute cancelled.");
					errorMessageList.add(errorMessage);
					tch.setErrorMessageList(errorMessageList);
					return crewTimeCardHtgDetails;
				}
			}
		}
		
		// Check for Day level occupations and validation
		for (CrewTimecardDayDto tcd : tch.getTimecardDayList()) {
			if (StringUtils.isNotBlank(tcd.getWorkStatus())) {
				tcd.setContractId(contractIds.get(0));
				
				if (StringUtils.isNotBlank(tcd.getOccupationCode()) || tcd.getLocationId() > 0) {
					// check for the occupation - contract information and validate against the header contract. get the occupation level scale rates.
					
					if (tcd.getLocationId() > 0) {
						params.put("locationId", tcd.getLocationId());	
					} else {
						params.put("locationId", tch.getLocationId());	
					}
					
					if (StringUtils.isNotBlank(tcd.getOccupationCode())) {
						params.put("scheduleOccCode", tcd.getOccupationCode());
					} else {
						params.put("scheduleOccCode", tch.getOccupationCode());
					}
					
					HtgDayScheduleRate dayScheduleRate =  htgCalculationDao.getScaleRateInformation(params);
					
					if (dayScheduleRate == null) {
						tch.setIsSucces(0);
						errorMessage = new ErrorMessageDto(0, "occ code " + tcd.getOccupationCode() + " and location is not belongs to " + crewTimeCardHtgDetails.getContractName());
						errorMessageList.add(errorMessage);
						tch.setErrorMessageList(errorMessageList);
						return crewTimeCardHtgDetails;
					}
					
					if ("DISTANT".equalsIgnoreCase(tcd.getWorkZone())) {
						tcd.setHourlyScaleRate(dayScheduleRate.getDistantScheduleScaleRate());
						tcd.setScaleOtRate(dayScheduleRate.getDistantScheduleScaleOtRate());
						tcd.setScaleRate(dayScheduleRate.getDistantScaleRate());
					} else {
						tcd.setHourlyScaleRate(dayScheduleRate.getHourlyScaleRate());
						tcd.setScaleOtRate(dayScheduleRate.getHourlyScaleOtRate());
						tcd.setScaleRate(dayScheduleRate.getScaleRate());
						
					}
					tcd.setDistantProdFee(dayScheduleRate.getDistantProdFee());
					tcd.setProdFee(tcd.getProdFee());
					tcd.setContractUnionScheduleOccupationId(dayScheduleRate.getScheduleOccupationId());
				} else {
					if ("DISTANT".equalsIgnoreCase(tcd.getWorkZone())) {
						tcd.setHourlyScaleRate(crewTimeCardHtgDetails.getDistantScheduleScaleRate());
						tcd.setScaleOtRate(crewTimeCardHtgDetails.getDistantScheduleScaleOtRate());
						tcd.setScaleRate(crewTimeCardHtgDetails.getDistantScaleRate());
					} else {
						tcd.setHourlyScaleRate(crewTimeCardHtgDetails.getHourlyScaleRate());
						tcd.setScaleOtRate(crewTimeCardHtgDetails.getHourlyScaleOtRate());
						tcd.setScaleRate(crewTimeCardHtgDetails.getScaleRate());
					}
				}
				tcd.setHourlyOtRate(tcd.getScaleOtRate());
								
				BigDecimal scaleRate = tch.getHourlyScaleRate();
				if (tch.getHourlyScaleRate().compareTo(new BigDecimal("0.00")) > 0) {
					scaleRate = tch.getHourlyScaleRate();
				}
				Date gDate = null;
				try {
					gDate = sdf.parse(tcd.getGridDate());
				} catch(Exception e) {
					e.printStackTrace();
				}
				
				if ((tch.getNegotiationRate().compareTo(scaleRate) < 0) 
						  && (tch.getIsAllowPayBelowScale() == 0)
						  && (((tcd.getWorkStatus().equalsIgnoreCase("WORK")) 
							  || (tcd.getWorkStatus().equalsIgnoreCase("HOA")))		//Work or HOA
							  || (((tch.getClientType().equalsIgnoreCase("COMMERCIAL")) || (tch.getClientType().equalsIgnoreCase("FEATURE")))	//Commercial/Feature and Travel or Idle/Paid Idle, Holiday/Paid Holiday
								&& ((tcd.getWorkStatus().equalsIgnoreCase("TRVD"))
			  				      || ((tcd.getWorkStatus().equalsIgnoreCase("IDLE")) && (!tcd.getCdRule().getPayCode().equalsIgnoreCase("NONE"))) 														
								  || ((tcd.getWorkStatus().startsWith("HOL")) && (!tcd.getCdRule().getPayCode().equalsIgnoreCase("NONE"))))))) {
					tch.setIsSucces(0);
					errorMessage = new ErrorMessageDto(0, "Hourly Negotiated Rate (" + tch.getNegotiationRate().toString() + ") cannot be less than Scale Rate (" + scaleRate + ") on " + sdfShort.format(gDate));
					errorMessageList.add(errorMessage);
//					return crewTimeCardHtgDetails;
				}
				
				if (!tch.getRateUnit().equalsIgnoreCase("H")) {
					String scaleRateUnit = "";
					if (tch.getScaleRateUnit() == null) {
						scaleRateUnit = tch.getRateUnit();
					} else {
						scaleRateUnit = tch.getScaleRateUnit(); 
					}
					//If Daily or Week Rate Unit, also check this scale rate
					if (tch.getRateUnit().equals(scaleRateUnit)) {
						BigDecimal negRate = tch.getNegotiationRate();
						if (tch.getNegotiationRate().compareTo(new BigDecimal("0.00")) > 0) {
							negRate = tch.getNegotiationRate();
						}
						BigDecimal scaleRate2 = tch.getHourlyScaleRate();
						
						if ((tch.getClientType().equalsIgnoreCase("COMMERCIAL"))
								&& (tcd.getIsHalfDay() == 0)) {
							if (tch.getRateUnit().equalsIgnoreCase("D")) {
								negRate = negRate.divide(tch.getGuaranteeHours(), 6, RoundingMode.HALF_UP);
								scaleRate2 = scaleRate2.divide(tch.getGuaranteeHours(), 6, RoundingMode.HALF_UP);
							} else {
								negRate = negRate.divide(new BigDecimal(tch.getGuaranteeDays()), 6, RoundingMode.HALF_UP);
								negRate = negRate.divide(new BigDecimal("2"), 6, RoundingMode.HALF_UP);
								scaleRate2 = scaleRate2.divide(new BigDecimal(tch.getGuaranteeDays()), 6, RoundingMode.HALF_UP);
								scaleRate2 = scaleRate2.divide(new BigDecimal("2"), 6, RoundingMode.HALF_UP);
							}
						}
						
						if ((negRate.compareTo(scaleRate2) < 0)
								&& (tch.getIsAllowPayBelowScale() == 0)
								&& (((tcd.getWorkStatus().equalsIgnoreCase("WORK")) 
										  || (tcd.getWorkStatus().equalsIgnoreCase("HOA")))		//Work or HOA
										  || (((tch.getClientType().equalsIgnoreCase("COMMERCIAL")) || (tch.getClientType().equalsIgnoreCase("FEATURE")))	//Commercial/Feature and Travel or Idle/Paid Idle, Holiday/Paid Holiday
											&& ((tcd.getWorkStatus().equalsIgnoreCase("TRVD"))
						  				      || ((tcd.getWorkStatus().equalsIgnoreCase("IDLE")) && (!tcd.getCdRule().getPayCode().equalsIgnoreCase("NONE"))) 														
											  || ((tcd.getWorkStatus().startsWith("HOL")) && (!tcd.getCdRule().getPayCode().equalsIgnoreCase("NONE"))))))) {
							String rateUnit = "Daily";
							
							if (tch.getRateUnit().equalsIgnoreCase("W")) {
								rateUnit = "Weekly";
							}
							tch.setIsSucces(0);
							errorMessage = new ErrorMessageDto(0, rateUnit + " Negotiated Rate (" + negRate.toString() + ") cannot be less than Scale Rate (" + scaleRate2 + ") on " + sdfShort.format(gDate));
							errorMessageList.add(errorMessage);
//							return crewTimeCardHtgDetails;
						}
					}
				}
				
			}
		}
		tch.setErrorMessageList(errorMessageList);
		return crewTimeCardHtgDetails;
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
			
			//if (tcd.getWorked1xHours() == null) {
				tcd.setWorked1xHours(BigDecimal.ZERO);
			//}
			
			//if (tcd.getWorkedAllHours() == null) {
				tcd.setWorkedAllHours(BigDecimal.ZERO);
			//}
			
			//if (tcd.getPaid1xHours() == null) {
				tcd.setPaid1xHours(BigDecimal.ZERO);
			//}
			
			//if (tcd.getPaidAllHours() == null) {
				tcd.setPaidAllHours(BigDecimal.ZERO);
			//}
			
			//if (tcd.getSickOrVacationHours() == null) {
				tcd.setSickOrVacationHours(BigDecimal.ZERO);
			//}
			
			if (tcd.getScaleOtRate() == null) {
				tcd.setScaleOtRate(BigDecimal.ZERO);
			}
			
			// if (tcd.getMpAmount() == null) {
				tcd.setMpAmount(BigDecimal.ZERO);
			// }
			
			//if (tcd.getNpAmount() == null) {
				tcd.setNpAmount(BigDecimal.ZERO);
			//}
			
			//if (tcd.getNp1xAmount() == null) {
				tcd.setNp1xAmount(BigDecimal.ZERO);
			//}
			
			// Reset rule names
			
			tcd.setOtRuleName("");
			tcd.setMpRuleName("");
			tcd.setRvRuleName("");
			tcd.setNpRuleName("");
			tcd.setCodRuleName("");
			tcd.setCdRuleName("");
			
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
