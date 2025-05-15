package com.capspay.service.timecard.impl;


import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dao.setup.ContractHireLocationDao;
import com.capspay.dao.setup.UnionDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.ExpenseDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dao.timecard.HtgCalculationDao;
import com.capspay.dto.combo.HireLocationComboDto;

import com.capspay.dto.common.ClientCOIDetailsDto;
import com.capspay.dto.common.KeyValuePairDto;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.common.PayrollInputCrewTimecardDto;
import com.capspay.dto.common.ProcessTimecardDto;
import com.capspay.dto.common.TcPayrollInputDto;
import com.capspay.dto.common.TimecardCreationDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.htg.HtgDayScheduleRate;
import com.capspay.dto.htg.HtgSpecialRuleDto;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.setup.ContractHireLocationDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.AutomateIngestionTimecardDto;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.ExpenseDto;
import com.capspay.dto.timecard.GrossDto;
import com.capspay.dto.timecard.HomeStateDto;
import com.capspay.dto.timecard.ModifiedTimecardTrackingKeysDto;
import com.capspay.dto.timecard.OverlapingDaysDto;
import com.capspay.dto.timecard.TimecardDetailDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;
import com.capspay.dto.timecard.TimecardTrackingKeysDto;
import com.capspay.model.common.Note;
import com.capspay.model.setup.Contract;
import com.capspay.model.timecard.TimecardDay;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.htg.HtgService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.redis.RedisService;
import com.capspay.service.security.UserService;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.service.timecard.TimecardComputeService;
import com.capspay.service.timecard.TimecardIoService;
import com.capspay.utils.ApplicationConstants;
import static com.capspay.utils.ApplicationConstants.DATE_FORMAT;
import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.BatchStatus.CompletedING;
import static com.capspay.utils.BatchStatus.InReview;
import static com.capspay.utils.BatchStatus.Open;
import static com.capspay.utils.BatchStatus.Submitted;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;
import com.capspay.utils.EmailService;

import static com.capspay.utils.HtgConstants.HOMESTATE;
import static com.capspay.utils.HtgConstants.HTG;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.DateFormat;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Calendar;
import java.util.Collections;
import java.util.Date;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;
import java.util.Set;
import java.util.stream.Collectors;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.apache.commons.lang3.time.DateUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;


@Service(value = "crewTimecardService")
@Transactional
public class CrewTimecardServiceImpl extends ConcurrencyControllServiceUtility implements CrewTimecardService {

	private static final Logger logger = LoggerFactory.getLogger(CrewTimecardServiceImpl.class);

	SimpleDateFormat sdf = new SimpleDateFormat(DATE_FORMAT);
	SimpleDateFormat sdfShort = new SimpleDateFormat("MM/dd");

	@Autowired
	private CrewTimecardDao crewTimecardDao;

	@Autowired
	private HtgCalculationDao htgCalculationDao;

	@Autowired
	private TimecardMessageDao timecardMessageDao;

	@Autowired
	private TimecardComputeService timecardComputeService;

	@Autowired
	private TimecardIoService timecardIoService;

	@Autowired
	HourTimecardService hourTimecardService;

	@Autowired
	private TimecardService timecardService;

	@Autowired
	private HtgService htgService;

	@Autowired
	TimecardDao timecardDao;

	@Autowired
	Environment environment;

	@Autowired
	EmailService emailService;

	@Autowired
	private HourTimecardDao hourTimecardDao;

	@Autowired
	CommonDao commonDao;

	@Autowired
	ClientCoordinatorDao clientCoordinatorDao;


	@Autowired
	ProjectDao projectdao;

	@Autowired
	ExpenseDao expenseDao;

	@Autowired
	ContractHireLocationDao contractHireLocationDao;

	@Autowired
	UserService userService;

	@Autowired
	private BatchService batchService;

	@Autowired
	private UnionDao unionDao;

	@Autowired
	private RedisService redisService;

	@Autowired
	private ProjectDao projectDao;

	@Autowired
	private EorEmployeeDao eorEmployeeDao;

	@Override
	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId,
																	 Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId, String timecardType) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardDefaultsSettingBySsn");
		CrewTimecardHeaderDto crewTimecardDto = new CrewTimecardHeaderDto();
		List<CrewTimecardDayDto> timecardDayDtoList = new ArrayList<CrewTimecardDayDto>();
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

			if ("SUNPRIOR".equals(crewTimecardDto.getTimecardSOW())) {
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
				// String dow = getDOW(day);
				CrewTimecardDayDto timecardDayDto = new CrewTimecardDayDto();
				timecardDayDto.setGridIndex(i);
				// timecardDayDto.setGridDayOfWeek(day);
				timecardDayDto.setGridDate(sdf.format(tempDate));
				timecardDayDtoList.add(i, timecardDayDto);
				Date newDate = new Date(tempDate.getTime() + (24 * 3600000));
				tempDate = new Date(newDate.getTime());
			}

			if ("COMMERCIAL".equalsIgnoreCase(crewTimecardDto.getClientType()) || "1DSAG".equalsIgnoreCase(crewTimecardDto.getTimecardType()) || "VENUE".equalsIgnoreCase(crewTimecardDto.getClientType())) {
				if ("VENUE".equalsIgnoreCase(crewTimecardDto.getClientType())) {
					batchDefaults = crewTimecardDao.getBatchDefaultListForVenueClient(batchId, crewTimecardDto.getOccupationId());
				} else {
					batchDefaults = crewTimecardDao.getBatchDefaultList(batchId);
				}
			}

			//POPULATE DEFAULTS
			for (CrewTimecardDayDto timecardDayDto : timecardDayDtoList) {
				if (timecardDayDto.getTimecardDayId() == null || timecardDayDto.getTimecardDayId() < 1) {
					boolean defaultsApplied = false;
					for (BatchDefaultDto batchDefault : batchDefaults) {
						if (batchDefault.getShootDate().equals(timecardDayDto.getGridDate())) {
							timecardDayDto.setIsProduction(1);
							timecardDayDto.setWorkStatus("Work");
							timecardDayDto.setWorkStatusDescription("SHOOT");
							timecardDayDto.setWorkZone(batchDefault.getWorkZone());
							timecardDayDto.setIsNdb(batchDefault.getIsNdbFlag().equals(1) ? 1 : 0);
							timecardDayDto.setNdbTimeIn(batchDefault.getCrewCallTime());
							timecardDayDto.setNdbTimeOut(batchDefault.getCrewCallTime());
							timecardDayDto.setIsWalkingMeal2(batchDefault.getIsWalkingMeal());
							timecardDayDto.setIsApplyGracePeriod1(batchDefault.getIsGraceMeal1());
							timecardDayDto.setIsApplyGracePeriod2(batchDefault.getIsGraceMeal2());
							timecardDayDto.setIsApplyWrapPeriod(batchDefault.getIsGraceWrap());
							timecardDayDto.setTimeIn(BigDecimal.ZERO);
							timecardDayDto.setSickOrVacation(EMPTY_STRING);
							timecardDayDto.setSickOrVacationHours(BigDecimal.ZERO);
							if (batchDefault.getProjectLocationId() != null && (batchDefault.getProjectLocationId().intValue() != crewTimecardDto.getProjectLocationId().intValue())) {
								timecardDayDto.setProjectLocationId(batchDefault.getProjectLocationId());
								crewTimecardDto.setIsLocationFound(1);
							}

							if ("VENUE".equalsIgnoreCase(crewTimecardDto.getTimecardType())) {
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

								if (batchDefault.getTimeOut() == null) {
									batchDefault.setTimeOut(BigDecimal.ZERO);
								}

								if (batchDefault.getTimeOut().compareTo(BigDecimal.ZERO) > 0) {
									timecardDayDto.setWorkStatusDescription("Work");
								} else {

									if (timecardDayDto.getIsHoliday() == 1) {
										timecardDayDto.setWorkStatus("HOL");
										timecardDayDto.setWorkStatusDescription("Holiday");
									} else {
										timecardDayDto.setWorkStatus(EMPTY_STRING);
										timecardDayDto.setWorkStatusDescription(EMPTY_STRING);
									}
								}

							}

							timecardDayDto.setCrewCallTime(batchDefault.getCrewCallTime());
							defaultsApplied = true;
							break;
						}
					}

					if (!defaultsApplied) {
						// No Default for this Day
						timecardDayDto.setIsProduction(0);
						timecardDayDto.setWorkStatus(EMPTY_STRING);
						timecardDayDto.setWorkStatusDescription(EMPTY_STRING);
						timecardDayDto.setWorkZone(EMPTY_STRING);
						timecardDayDto.setIsNdb(0);
						timecardDayDto.setNdbTimeIn(BigDecimal.ZERO);
						timecardDayDto.setNdbTimeOut(BigDecimal.ZERO);
						timecardDayDto.setIsApplyGracePeriod1(0);
						timecardDayDto.setIsApplyGracePeriod2(0);
						timecardDayDto.setIsApplyWrapPeriod(0);
						timecardDayDto.setCrewCallTime(BigDecimal.ZERO);
					}
				}
			}


			crewTimecardDto.setTimecardDayList(timecardDayDtoList);

			tempDate = sdf.parse(crewTimecardDto.getStartOfWeek());
			tempDate = new Date(tempDate.getTime() + (4 * 3600000));
			if ("SUNPRIOR".equals(crewTimecardDto.getTimecardSOW())) {
				// backdate start of week to Sunday prior
				cal.setTime(tempDate);
				int dow = cal.get(Calendar.DAY_OF_WEEK) - 1;
				if (dow != 0) {
					tempDate = new Date(tempDate.getTime() - (dow * 24 * 3600000));
					crewTimecardDto.setStartOfWeek(sdf.format(new Date(tempDate.getTime())));
				}
			}

			// Clear current Holiday Inds and set DOW in Grid
			for (CrewTimecardDayDto timecardDayDto : timecardDayDtoList) {
				timecardDayDto.setIsContractUnionHoliday(0);
				if (timecardDayDto.getTimecardDayId() == null || timecardDayDto.getTimecardDayId() < 1) {
					timecardDayDto.setIsHoliday(0);
				}
				cal.setTime(tempDate);
				// String dow = getDOW(day);
				// timecardDayDto.setGridDayOfWeek(day);
				Date newDate2 = new Date(tempDate.getTime() + (24 * 3600000));
				tempDate = new Date(newDate2.getTime());
			}

			//update holiday
			crewTimecardDto = updateHolidays(crewTimecardDto, false);

			// Reading Employee time card details that match with SSN
			employeeTimecardList = this.crewTimecardDao.getCrewTimecardDefaultsSettingBySsn(eorId, clientId, projectId, batchId, ssn, eorEmployeeId, timecardHeaderId);

			if (employeeTimecardList != null && !employeeTimecardList.isEmpty()) {
				for (CrewTimecardHeaderDto crewTimecardHeaderDto : employeeTimecardList) {
					crewTimecardDto.setSsn(crewTimecardHeaderDto.getSsn());
					crewTimecardDto.setFirstName(crewTimecardHeaderDto.getFirstName());
					crewTimecardDto.setLastName(crewTimecardHeaderDto.getLastName());
					crewTimecardDto.setEmployeeTypeName(crewTimecardHeaderDto.getEmployeeTypeName());
					crewTimecardDto.setEorEmployeeId(eorEmployeeId);
					crewTimecardDto.setEmployeeId(crewTimecardHeaderDto.getEmployeeId());
					crewTimecardDto.setFullAddress(crewTimecardHeaderDto.getFullAddress());
					crewTimecardDto.setCorporationName(crewTimecardHeaderDto.getCorporationName());
					crewTimecardDto.setIsHideUnpaidTravel(crewTimecardHeaderDto.getIsHideUnpaidTravel());
					crewTimecardDto.setUnionId(crewTimecardHeaderDto.getUnionId());
					crewTimecardDto.setContractUnionId(crewTimecardHeaderDto.getContractUnionId());
					crewTimecardDto.setOccupationId(crewTimecardHeaderDto.getOccupationId());
					crewTimecardDto.setOccupationCode(crewTimecardHeaderDto.getOccupationCode());
					crewTimecardDto.setJobTitle(crewTimecardHeaderDto.getJobTitle());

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
					crewTimecardDto.setIsForcePremOtBased10(crewTimecardHeaderDto.getIsForcePremOtBased10());
					crewTimecardDto.setIsAllowPremiumOT(crewTimecardHeaderDto.getIsAllowPremiumOT());
					crewTimecardDto.setIsAllowPayBelowScale(crewTimecardHeaderDto.getIsAllowPayBelowScale());
					crewTimecardDto.setAgentName(crewTimecardHeaderDto.getAgentName());
					crewTimecardDto.setAgentAddress(crewTimecardHeaderDto.getAgentAddress());
					crewTimecardDto.setSource(crewTimecardHeaderDto.getSource());
					crewTimecardDto.setTenantId(crewTimecardHeaderDto.getTenantId());
					crewTimecardDto.setClientEmployeeAlternateId(crewTimecardHeaderDto.getClientEmployeeAlternateId());
					crewTimecardDto.setImportFileReference(crewTimecardHeaderDto.getImportFileReference());
					break;
				}
			} else {
				crewTimecardDto.setProjectEmployeeId(0);
				crewTimecardDto.setNegotiationRate(BigDecimal.ZERO);
				crewTimecardDto.setHourlyPayRate(BigDecimal.ZERO);
				crewTimecardDto.setRateUnit(EMPTY_STRING);
				crewTimecardDto.setIsPayPremiumOt(crewTimecardDto.getIsAllowPremiumOT()); // Use Batch Default
				crewTimecardDto.setPayPremiumOTBasedOn(BigDecimal.ZERO);
				crewTimecardDto.setHourlyOTRate(BigDecimal.ZERO);
				crewTimecardDto.setMinCallHours(BigDecimal.ZERO);
				crewTimecardDto.setGuaranteeHours(BigDecimal.ZERO);
				crewTimecardDto.setGuaranteeDays(0);
				crewTimecardDto.setIsAllowPartialWorkWeek(0);
				crewTimecardDto.setUnionId(EMPTY_STRING);
				crewTimecardDto.setEmployeeId(0);
				crewTimecardDto.setContractUnionId(0);
				crewTimecardDto.setProjectEmployeeId(0);
				crewTimecardDto.setOccupationId(0);
				crewTimecardDto.setNegotiationRate(BigDecimal.ZERO);
				crewTimecardDto.setHourlyPayRate(BigDecimal.ZERO);
				crewTimecardDto.setRateUnit(EMPTY_STRING);
				crewTimecardDto.setIsPayPremiumOt(crewTimecardDto.getIsAllowPremiumOT()); // Use Batch Default
				crewTimecardDto.setPayPremiumOTBasedOn(BigDecimal.ZERO);
				crewTimecardDto.setHourlyOTRate(BigDecimal.ZERO);
				crewTimecardDto.setMinCallHours(BigDecimal.ZERO);
				crewTimecardDto.setGuaranteeHours(BigDecimal.ZERO);
				crewTimecardDto.setGuaranteeDays(0);
				crewTimecardDto.setIsAllowPartialWorkWeek(0);
			}
			//Get grid buttons and columns information
			crewTimecardDto = getGridButtonsInformation(crewTimecardDto);

		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "catch block", "Exception : " +ExceptionUtils.getStackTrace(e),null);
			throw e;
		}
		return crewTimecardDto;
	}

	//Load Holiday Flags for
	public CrewTimecardHeaderDto updateHolidays(CrewTimecardHeaderDto crewTimecardHeader, boolean isFirstCompute) throws ParseException {
		List<HolidayDateDto> holidayList = new ArrayList<HolidayDateDto>();
		List<CrewTimecardDayDto> timecardDayDtoList = crewTimecardHeader.getTimecardDayList();
		//Load Holiday Flags for day
		Date tempDate = sdf.parse(crewTimecardHeader.getStartOfWeek());
		tempDate = new Date(tempDate.getTime() + (4*3600000));
		Date newDate = new Date(tempDate.getTime() + (7*24*3600000));
		tempDate = new Date(newDate.getTime());
		String endOfWeek = sdf.format(tempDate);
		// update holiday flags
		// Removed the Open Batch check, as the other fields are set only here in this function and we need the holiday list to set them.
		// Assuming that the users will not be able to Compute time card again in cases of non Open statuses.
		// If we need to put that Open Batch check back, add the below condition again.
		holidayList = this.getHolidayDateList(crewTimecardHeader.getClientType(), crewTimecardHeader.getTimecardType(), crewTimecardHeader.getContractId(),
				crewTimecardHeader.getUnionId(), crewTimecardHeader.getStartOfWeek(), endOfWeek,
				crewTimecardHeader.getTimecardHeaderId(), crewTimecardHeader.getProjectEmployeeId());

		//Default Holiday Ind in Grid
		for (CrewTimecardDayDto timecardDayDto : timecardDayDtoList) {
			timecardDayDto.setIsContractUnionHoliday(0);

			if (timecardDayDto.getTimecardHeaderId() == null || timecardDayDto.getTimecardHeaderId() < 1 || crewTimecardHeader.getIsStartOfWeekChanged() == 1) {
				timecardDayDto.setIsHoliday(0);
			}

			if(crewTimecardHeader.getIsEtcTimecard() == 1 && timecardDayDto.getIsHoliday() == 1) {
				timecardDayDto.setIsHoliday(0);
			}
		}

		//Update Holiday Ind in Grid
		for (HolidayDateDto holidayDateDto : holidayList) {
			for (CrewTimecardDayDto timecardDayDto : timecardDayDtoList) {
				if (holidayDateDto.getHolidayDate().equals(timecardDayDto.getGridDate())) {
					timecardDayDto.setIsContractUnionHoliday(1);
					if(crewTimecardHeader.getIsEtcTimecard() == 1 && timecardDayDto.getIsHoliday() == 0) {
						timecardDayDto.setIsHoliday(1);
					}
					if (crewTimecardHeader.getTimecardTypeId() == 1) {
						crewTimecardHeader.setIsHolidayFound(1);
					}
					timecardDayDto.setHolidayName(holidayDateDto.getHolidayName());
					if (timecardDayDto.getTimecardHeaderId() == null || timecardDayDto.getTimecardHeaderId() < 1 || crewTimecardHeader.getIsStartOfWeekChanged() == 1) {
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
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			CrewTimecardHeaderDto crewTimecardDto = new CrewTimecardHeaderDto();
			crewTimecardDto = this.crewTimecardDao.getCrewTimecardDefaultsSettingByBatchId(batchId);
			return crewTimecardDto;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "catch block", "Exception : " +ExceptionUtils.getStackTrace(e),null);
			throw e;
		}
	}

	@Override
	public List<TimecardDetailDto> getTimecardDetails(Long timecardHeaderId, Integer isClientUser) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getTimecardDetails");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			List<TimecardDetailDto> timecardDetailDtos = new ArrayList<TimecardDetailDto>();
			timecardDetailDtos = this.crewTimecardDao.getTimecardDetails(timecardHeaderId, isClientUser);
			return timecardDetailDtos;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Catch Block", "Exception : " +ExceptionUtils.getStackTrace(e),null);
			throw e;
		}
	}

	@Override
	public List<GrossDto> getTimecardGrossList(Long timecardHeaderId) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getTimecardGrossList");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			List<GrossDto> timecardDayDtos = new ArrayList<GrossDto>();
			timecardDayDtos = this.crewTimecardDao.getTimecardGrossList(timecardHeaderId);
			return timecardDayDtos;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Catch Block", "Exception : " +ExceptionUtils.getStackTrace(e),null);
			throw e;
		}
	}

	@Override
	public List<TimecardOccupationComboDto> getProjectEmployeeOccupationComboListForTimecard(Long projectEmployeeId) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getProjectEmployeeOccupationComboListForTimecard");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			List<TimecardOccupationComboDto> occupationDtos = new ArrayList<TimecardOccupationComboDto>();
			occupationDtos = this.crewTimecardDao.getProjectEmployeeOccupationComboListForTimecard(projectEmployeeId);
			return occupationDtos;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Catch Block", "Exception : " +ExceptionUtils.getStackTrace(e),null);
			throw e;
		}
	}


	@Override
	@Transactional(propagation = Propagation.SUPPORTS)
	public CrewTimecardHeaderDto saveOrUpdateCrewTimecard(CrewTimecardHeaderDto crewTimecardDto) throws Exception {

 		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		if(crewTimecardDto.getTimecardHeaderId()!=null && crewTimecardDto.getTimecardHeaderId()>0){
			redisService.deleteCachedKey("fpsTimecardMessages", crewTimecardDto.getTimecardHeaderId().intValue());
		}
		Integer updateUser = 0;
		String updatedUser =crewTimecardDto.getUpdateUser()+"";
		commonDao.saveAPILog(methodName, "Computing CrewTimecard", "CrewTimecardServiceImpl -> saveOrUpdateCrewTimecard for TCHeaderId - " +crewTimecardDto.getTimecardHeaderId(),updatedUser);
		logger.info("CrewTimecardServiceImpl -> saveOrUpdateCrewTimecard");
		crewTimecardDto.setIsSucces(1);
		HomeStateDto homeStateDto = new HomeStateDto();
		try {
			/*Carried JS Validation - Start*/
			updateUser = crewTimecardDto.getUpdateUser() == 0 ?
					CommonUtil.nullCheck(Integer.parseInt(crewTimecardDto.getUserId())) == 0 ? null :
							Integer.parseInt(crewTimecardDto.getUserId()) : crewTimecardDto.getUpdateUser();

			Integer isExternalUser = userService.isExternalUser(Integer.valueOf(updateUser), null, null) ;
			if(!"".equals(crewTimecardDto) && !"".equals(CommonUtil.nullCheck(crewTimecardDto.getBatchStatus())) && !crewTimecardDto.getBatchStatus().equalsIgnoreCase(Open.getStatus())
					&& (isExternalUser==0 && (!crewTimecardDto.getBatchStatus().equalsIgnoreCase(CompletedING.getStatus()) && !crewTimecardDto.getBatchStatus().equalsIgnoreCase(InReview.getStatus()) && !crewTimecardDto.getBatchStatus().equalsIgnoreCase(Submitted.getStatus())))) {
				throw new Exception("The Batch is not in an 'Open' Status - No changes allowed.");
			}
			if (isExternalUser==0) {
				crewTimecardDto.setIsDeductionCalculated(1);
			}else{
				crewTimecardDto.setIsDeductionCalculated(0);
			}
			/*Carried JS Validation - End*/
			if (crewTimecardDto.getIsHomeState() == 1) {
				HomeStateDto homeState = new HomeStateDto();
				homeState.setBatchId(crewTimecardDto.getBatchId());
				homeState.setProjectId(crewTimecardDto.getProjectId());
				homeState.setEorEmployeeId(crewTimecardDto.getEorEmployeeId());
				homeState.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
				homeState.setUpdateUser(crewTimecardDto.getUpdateUser());
				homeState.setProcessType(HTG);
				homeState.setIsEtcTimecard(crewTimecardDto.getIsEtcTimecard());
				homeStateDto = hourTimecardService.validateHomeState(homeState);

				if (homeStateDto != null && homeStateDto.getIsError() == 0) {
					crewTimecardDto.setHomeStateLocationId(homeStateDto.getLocationId());
					crewTimecardDto.setHomeStateProjectLocationId(homeStateDto.getProjectLocationId());
					if (crewTimecardDto.getLocationCode() != null && crewTimecardDto.getLocationCode().equals(HOMESTATE) && homeStateDto.getProjectLocationId() != null) {
						crewTimecardDto.setLocationId(homeStateDto.getLocationId());
						crewTimecardDto.setProjectLocationId(homeStateDto.getProjectLocationId());
						crewTimecardDto.setWorkState(homeStateDto.getState());
					}
				} else if (homeStateDto != null && homeStateDto.getIsError() == 1) {
					crewTimecardDto.setIsCalcError(1);
				}
			}
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Catch Block", "Exception : "+ExceptionUtils.getStackTrace(e)+" for TCHeaderId - " +crewTimecardDto.getTimecardHeaderId(),updatedUser);
			throw e;
		}



			CrewTimeCardHtgDetails crewTimeCardHtgDetails = new CrewTimeCardHtgDetails();
            try{
				 crewTimeCardHtgDetails = computeTimecard(crewTimecardDto);
			}catch (Exception e) {
				commonDao.saveAPILog(methodName, "Computing CrewTimecard", "Exception : " +ExceptionUtils.getStackTrace(e)+" for TCHeaderId - " +crewTimecardDto.getTimecardHeaderId(),updatedUser);
				throw e;
			}
			if(!crewTimecardDto.getMessageList().isEmpty()) {
				MessageDto MessageList = crewTimecardDto.getMessageList().get(0);
				if (MessageList != null && ("PLEASE ENTER IN/OUT TIMES FOR NON EXEMPT EMPLOYEES").equalsIgnoreCase(MessageList.getMessage())) {
					return crewTimecardDto;
				}
			}
		String isAdjustmentBatch = timecardDao.checkBatchIsAdjustment(crewTimecardDto.getBatchId()); 

		String inActiveExpenses = null;
		if(isAdjustmentBatch == null) {
			if (crewTimecardDto.getExpenseList() != null) {
				for (ExpenseDto expenseDto : crewTimecardDto.getExpenseList()) {
					if (expenseDto.getExpenseDefinitionId() != null) {
						String expenseName = htgCalculationDao.checkExpenseDefinitionActiveorNot(expenseDto.getExpenseDefinitionId());
						if(expenseName != null) {
							if (inActiveExpenses == null && (!expenseName.isEmpty())) {
								inActiveExpenses = expenseName;
							} else if (!expenseName.isEmpty() || expenseName != null) {
								inActiveExpenses += ", " + expenseName;
							}
						}
					}
				}
			} else if (crewTimecardDto.getTimecardHeaderId() != null){
				inActiveExpenses = htgCalculationDao.checkExpensesActiveorNot(crewTimecardDto.getTimecardHeaderId());
			}
		}

		if (inActiveExpenses != null) {
			crewTimecardDto.setIsCalcError(1);
			crewTimecardDto.getMessageList().add(new MessageDto(1, "Expenses " + inActiveExpenses + " is inactive."));
		}

		// Save time card details if everything okay.
		if (crewTimecardDto.getIsSucces() == 1) {
			BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);

			// Insert Or Update ClientEmployee - Assign clientEmployeeId
			if (crewTimecardDto.getEmployeeId() == null || crewTimecardDto.getEmployeeId() <= 0 || crewTimecardDto.getIsCEDraft() == 1) {
				// First time card for this client - create client employee, project employee and occupation
				timecardIoService.saveClientAndProjectEmployee(crewTimecardDto);
			} else {
				// Client employee is already exists. Verify project employee for this contract, union and schedule occupation
				timecardIoService.verifyAndCreateProjectEmployee(crewTimecardDto);
			}

			// Delete existing Gross lines and TK values
			if (crewTimecardDto.getTimecardHeaderId() != null && crewTimecardDto.getTimecardHeaderId() > 0) {
				timecardIoService.deleteTimecardGross(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getUpdateUser());
			}

			// Save time card header, day and gross information
			boolean isExempt = crewTimeCardHtgDetails.getIsExemptIndicator() == 1;
			crewTimecardDto.setSumToTotal(crewTimeCardHtgDetails.getSumToTotal());
			crewTimecardDto.setTotalWeeklyMps(crewTimeCardHtgDetails.getTotalWeeklyMPs());
			timecardIoService.saveTimecard(crewTimecardDto, isExempt, crewTimeCardHtgDetails.getIsShowDailyRate() == 1, crewTimeCardHtgDetails.getIsPaidFullWeek() == 1);
			// update pay codes from payment type mapping setup
			timecardIoService.updatePayCodes(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getBatchId());
			// update sick time hours for previous tc, if 1 pay unit on same date
			/*timecardIoService.updateSickTimeHours(crewTimecardDto.getTimecardHeaderId());*/
			int dayRange = 6;

			if (StringUtils.isBlank(crewTimecardDto.getTimecardType())  || crewTimecardDto.getTimecardType().startsWith("1D")) {
				dayRange = 0;
			}

			if (!isExempt) {
				// Check for overlapping days.
				List<OverlapingDaysDto> overlappingDays = timecardComputeService.getOverlappingDays(
						crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getProjectEmployeeId(),
						crewTimecardDto.getTimecardHeaderAdjustedFromId(), crewTimecardDto.getBatchId(),
						crewTimecardDto.getStartOfWeek(), dayRange,crewTimecardDto.getEmployeeId());

				if (overlappingDays != null && !overlappingDays.isEmpty()) {
					StringBuffer msgText = new StringBuffer();
					StringBuffer batchIds = new StringBuffer();

					int isAcrossProjectsCount = 0;
					for (OverlapingDaysDto obj : overlappingDays) {
						batchIds.append(obj.getBatchId() + ", ");
						if(obj.getIsAcrossProjects() == 1) {
							isAcrossProjectsCount ++;
						}
					}

					if (dayRange == 0) {
						msgText.append("There are duplicate days in the following Batch(es) ");
					} else {
						if(isAcrossProjectsCount > 0) {
							msgText.append("THERE ARE RELATED DAYS FOR THIS WEEK ACROSS MULTIPLE PROJECTS IN THE FOLLOWING BATCH(ES) ");
						}else {
							msgText.append("There are related days for this week in the following Batch(es) ");
						}
					}
					msgText.append(batchIds.toString());
					crewTimecardDto.getMessageList().add(new MessageDto(0, msgText.toString().substring(0, msgText.toString().length() - 2)));
				}
			}
			/*if(CommonUtil.nullCheck(crewTimecardDto.getIsPaySheetPerTimecard())==1){
				List<TimecardDto> timecardList = timecardService.getTimecardsList(crewTimecardDto.getBatchId(), "%", null, null, null,
						0, " lastName", " ASC", 0, 200, "");
				if (timecardList != null && !timecardList.isEmpty()) {
					timecardList.remove(timecardList.size() - 1);
					if(timecardList != null && !timecardList.isEmpty()){
						List<TimecardDto> duplicateTimecardList = timecardList.stream().filter(data -> data.getTimecardHeaderId().compareTo(crewTimecardDto.getTimecardHeaderId())!=0 &&  data.getEorEmployeeId().compareTo(crewTimecardDto.getEorEmployeeId()) == 0 && DateUtil.getFormatDate(data.getStartOfWeek()).equals(crewTimecardDto.getStartOfWeek())).collect(Collectors.toList());
						if (duplicateTimecardList != null && !duplicateTimecardList.isEmpty()) {
							crewTimecardDto.getMessageList().add(new MessageDto(0, "Another timecard exists in the batch for the same employee in the same work week, this will create multiple checks printed for this employee. Combine the two timecards or uncheck “Check per Timecard” for this batch to prevent multiple check."));
						}
					}
				}
			}*/
		}

		if (homeStateDto != null && homeStateDto.getIsError() == 1 && crewTimecardDto.getIsSucces() == 1) {
			List<TimeCardMessageDto> timecardMessageList = new ArrayList<TimeCardMessageDto>();
			TimeCardMessageDto timecardMessage = new TimeCardMessageDto();
			timecardMessage.setBatchId(crewTimecardDto.getBatchId());
			timecardMessage.setComputeMessage(homeStateDto.getErrorMessage());
			timecardMessage.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
			timecardMessage.setSeverity("E");
			timecardMessage.setUpdateUser(homeStateDto.getUpdateUser());
			timecardMessage.setDeleted(0);
			timecardMessage.setCreatedOn(DateUtil.getFullDate());

			timecardMessageList.add(timecardMessage);
			timecardService.insertHtgMessages(timecardMessageList);
			crewTimecardDto.getMessageList().add(new MessageDto(1, homeStateDto.getErrorMessage()));
		}


		if(inActiveExpenses  != null) {
			crewTimecardDto.setIsSucces(0);

		}

		if(crewTimecardDto != null && crewTimecardDto.getTimecardTypeId() != null && crewTimecardDto.getTimecardTypeId() != 2) {
			Integer isHomePlanContract = timecardService.isHomePlanContract(crewTimecardDto.getContractId());
			if (isHomePlanContract !=null && isHomePlanContract == 0) {
				Integer isHomePlanPaid = timecardService.getHomePlanContract(crewTimecardDto.getUnionLocalId(),
						crewTimecardDto.getEorEmployeeId());
				if (isHomePlanPaid != null && isHomePlanPaid == 1) {
					timecardIoService.insertTimecardMessage(crewTimecardDto.getBatchId(),crewTimecardDto.getSsn(),crewTimecardDto.getTimecardHeaderId(),crewTimecardDto.getUpdateUser());
					crewTimecardDto.getMessageList().add(new MessageDto(0, ApplicationConstants.HOME_PLAN_CONTRACT));
				}
			}
		}

		try {
			Map<String,String> result = new HashMap<String,String>();
			result = crewTimecardDao.getClientCOIErrorMessage(crewTimecardDto.getTimecardHeaderId(),crewTimecardDto.getBatchId());
			if(result != null) {
				String coiWarningMsg = CommonUtil.nullCheck(result.get("coiWarningMsg").toString());
				Integer coiEmailSentOn = Integer.valueOf(CommonUtil.nullCheck(String.valueOf(result.get("coiExpireEmailSent"))));
				String amCustomerNumb = CommonUtil.nullCheck(result.get("amCustomerNum").toString());
				if(!"".equalsIgnoreCase(coiWarningMsg)) {
					commonDao.saveAPILog(methodName, "Computing CrewTimecard", "Client COI expired for TCHeaderId : -" +crewTimecardDto.getTimecardHeaderId(),updatedUser);
					if(CommonUtil.nullCheck(crewTimecardDto.getIsClientUser())!=1) {
						crewTimecardDto.getMessageList().add(new MessageDto(0, coiWarningMsg));
					}
					if(0==coiEmailSentOn){
						commonDao.saveAPILog(methodName, "Computing CrewTimecard", "Sending COI expire email will sent on TCHeaderId" +crewTimecardDto.getTimecardHeaderId(),updatedUser);
						String emailStatus = this.sendCOIErrorEmail(crewTimecardDto.getClientId(), crewTimecardDto.getBatchId(),amCustomerNumb, crewTimecardDto.getTimecardHeaderId());
						if(emailStatus.contains("successfully")) {
							crewTimecardDao.updateCOIExpireMailSentOn(crewTimecardDto.getTimecardHeaderId());
							commonDao.saveAPILog(methodName, "Computing CrewTimecard", "mail sent and TCHeader table updated fro TCHeaderId" +crewTimecardDto.getTimecardHeaderId(),updatedUser);
						}
					}

					List<TimeCardMessageDto> timecardMessageList = new ArrayList<TimeCardMessageDto>();
					TimeCardMessageDto timecardMessage = new TimeCardMessageDto();
					timecardMessage.setBatchId(crewTimecardDto.getBatchId());
					timecardMessage.setComputeMessage(coiWarningMsg);
					timecardMessage.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
					timecardMessage.setSeverity("W");
					timecardMessage.setUpdateUser(crewTimecardDto.getUpdateUser());
					timecardMessage.setDeleted(0);
					timecardMessage.setCreatedOn(DateUtil.getFullDate());
					timecardMessage.setProcessType("HTG");
					timecardMessageList.add(timecardMessage);
					timecardService.insertHtgMessages(timecardMessageList);

				}
			}
		}catch (Exception e) {
			commonDao.saveAPILog(methodName, "Computing CrewTimecard", "Exception - "+ExceptionUtils.getStackTrace(e)+" for TCHeaderId - " +crewTimecardDto.getTimecardHeaderId(),updatedUser);
		}
		/*expiry date warning*/
		List<CrewTimecardHeaderDto> crewTimecardDtoList = timecardDao.checkJobTitleExpiry(crewTimecardDto.getTimecardHeaderId());
		List<TimeCardMessageDto> timecardMessageList = new ArrayList<TimeCardMessageDto>();
		if(crewTimecardDtoList!=null && !crewTimecardDtoList.isEmpty()) {
			for(CrewTimecardHeaderDto crewTimecardHeaderDto: crewTimecardDtoList) {
				String message = "Job title "+ crewTimecardHeaderDto.getJobTitle()+" on "+crewTimecardHeaderDto.getWorkStartDate()+" is expired. Please select another job title";
				if(crewTimecardHeaderDto.getJobTitle()!=null && crewTimecardHeaderDto.getWorkStartDate()!=null) {
					crewTimecardDto.getMessageList().add(new MessageDto(1, message));
				}
				message = crewTimecardDto.getFirstName()+" "+crewTimecardDto.getLastName()+" - "+message;
				TimeCardMessageDto timecardMessage = new TimeCardMessageDto();
				timecardMessage.setBatchId(crewTimecardDto.getBatchId());
				timecardMessage.setComputeMessage(message);
				timecardMessage.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
				timecardMessage.setSeverity("E");
				timecardMessage.setUpdateUser(crewTimecardDto.getUpdateUser());
				timecardMessage.setDeleted(0);
				timecardMessage.setCreatedOn(DateUtil.getFullDate());
				timecardMessage.setProcessType("HTG");
				timecardMessageList.add(timecardMessage);
			}
			timecardService.insertHtgMessages(timecardMessageList);
			timecardDao.updateIsCalcError(crewTimecardDto.getTimecardHeaderId());
		}
		return crewTimecardDto;
	}

	@Override
	public List<CrewTimecardDayDto> getCrewTimecardDayList(Long timecardHeaderId) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardDayList");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			return this.crewTimecardDao.getCrewTimecardDayList(timecardHeaderId);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Catch Block", "Exception : " +ExceptionUtils.getStackTrace(e),null);
			throw e;
		}
	}

	@Override
	public CrewTimecardHeaderDto getCrewTimecardHeaderDetail(Long timecardHeaderId, String timecardType,
															 boolean isFirstCompute) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardHeaderDetail");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			CrewTimecardHeaderDto timecardHeaderDto = new CrewTimecardHeaderDto();
			// Get header detail
			timecardHeaderDto = this.crewTimecardDao.getCrewTimecardHeaderDetail(timecardHeaderId);
			if (timecardHeaderDto != null) {
				// added this code to check timecard start of week ('SUNPRIOR')
				Calendar cal = Calendar.getInstance();
				Date tempDate = sdf.parse(timecardHeaderDto.getStartOfWeek());
				tempDate = new Date(tempDate.getTime() + (4 * 3600000));
				if (timecardHeaderDto.getTimecardSOW().equals("SUNPRIOR")) {
					// back date start of week to Sunday prior
					cal.setTime(tempDate);
					int dow = cal.get(Calendar.DAY_OF_WEEK) - 1;
					if (dow != 0) {
						tempDate = new Date(tempDate.getTime() - (dow * 24 * 3600000));
						timecardHeaderDto.setStartOfWeek(sdf.format(new Date(tempDate.getTime())));
					}
				}
				// End of Sun prior code
				timecardHeaderDto = processCrewTimecardHeaderDetail(timecardHeaderId, timecardType, timecardHeaderDto, isFirstCompute);
			} else {
				timecardHeaderDto = new CrewTimecardHeaderDto();
				timecardHeaderDto.setIsSucces(0);
				timecardHeaderDto.getMessageList().add(new MessageDto(0, "Error - No Contract Found, check the Work / Hire Location / Union Id / Job combination or contact System Support - Compute cancelled."));
			}
			return timecardHeaderDto;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Catch Block", "Exception : " +ExceptionUtils.getStackTrace(e),null);
			throw e;
		}
	}

	@Override
	public CrewTimecardHeaderDto processCrewTimecardHeaderDetail(Long timecardHeaderId, String timecardType,
																 CrewTimecardHeaderDto timecardHeaderDto, boolean isFirstCompute) throws Exception, ParseException {

		if ("COMMERCIAL".equals(timecardHeaderDto.getClientType()) && timecardHeaderDto.getIsForcePremOtBased10() == 1) {
			timecardHeaderDto.setIsPayPremiumOt(1);
			timecardHeaderDto.setPayPremiumOTBasedOn(BigDecimal.TEN); // Always 10 hours
			timecardHeaderDto.setIsIgnorePremiumOT(0);
			timecardHeaderDto.setPayPremiumOtType(2); // New OT Premium Type (Multiplier)
		}

		if (timecardHeaderDto.getTimecardType() == null || !timecardHeaderDto.getTimecardType().equals(timecardType)) {
			// First Time or change in Card Type
			timecardHeaderDto.setIsRetainColumns(0);
		}
		// for total gross
		BigDecimal total = timecardHeaderDto.getTotalGross() != null ? timecardHeaderDto.getTotalGross() : BigDecimal.ZERO;

		if (timecardHeaderDto.getTotalExpenses() == null) {
			timecardHeaderDto.setTotalExpenses(BigDecimal.ZERO);
		}

		total = total.add(timecardHeaderDto.getTotalExpenses());
		if ("COMMERCIAL".equals(timecardHeaderDto.getClientType())) {
			if (timecardHeaderDto.getTotalOtherPay() == null) {
				timecardHeaderDto.setTotalOtherPay(BigDecimal.ZERO);
			}
			total = total.add(timecardHeaderDto.getTotalOtherPay());
		}

		timecardHeaderDto.setTotalEmployeeGross(total);

		if (timecardHeaderDto.getIsPayAtScaleRate() == 1) {

			timecardHeaderDto.setNegotiationRate(timecardHeaderDto.getScaleRate());
			// timecardHeaderDto.setPayRate(timecardHeaderDto.getScaleRate());
			if (StringUtils.isBlank(timecardHeaderDto.getScaleRateUnit())) {
				timecardHeaderDto.setRateUnit("HOUR");
			} else {
				timecardHeaderDto.setRateUnit(timecardHeaderDto.getScaleRateUnit());
			}
			timecardHeaderDto.setHourlyPayRate(timecardHeaderDto.getHourlyScaleRate());
		} else {
			timecardHeaderDto.setNegotiationRate(timecardHeaderDto.getPayRate());
			if (StringUtils.isBlank(timecardHeaderDto.getRateUnit())) {
				timecardHeaderDto.setRateUnit("HOUR");
			} else {
				timecardHeaderDto.setRateUnit(timecardHeaderDto.getRateUnit());
			}
			timecardHeaderDto.setHourlyPayRate(timecardHeaderDto.getHourlyPayRate());
		}

		if (timecardHeaderDto.getHourlyScaleRate().compareTo(BigDecimal.ZERO) == 0 && "H".equalsIgnoreCase(timecardHeaderDto.getScaleRateUnit())) {
			timecardHeaderDto.setHourlyScaleRate(timecardHeaderDto.getScaleRate());
		}

		if (timecardHeaderDto.getIsForceToZeroScale() == 1) {
			timecardHeaderDto.setScaleRate(BigDecimal.ZERO);
			timecardHeaderDto.setHourlyScaleRate(BigDecimal.ZERO);
		}

		if ("COMMERCIAL".equals(timecardHeaderDto.getClientType())) {
			// getPreviousJobDetails(tcd);
		}
		// initialize day info
		timecardHeaderDto = initDayInfo(timecardHeaderDto);
		/*
		 * //update holidays timecardHeaderDto =
		 * updateHolidays(timecardHeaderDto);
		 */

		// Get timecard day list
		// timecardHeaderDto.setTimecardDayList(crewTimecardDao.getCrewTimecardDayList(timecardHeaderId));
		timecardHeaderDto.setTimecardDayList(getTimecardDayList(timecardHeaderId, timecardHeaderDto));
		// update holidays
		timecardHeaderDto = updateHolidays(timecardHeaderDto, isFirstCompute);
		// Get grid buttons and columns information
		timecardHeaderDto = getGridButtonsInformation(timecardHeaderDto);

		// timecardHeaderDto.setTotalList(crewTimecardDao.getTotalWindowData(timecardHeaderId));
		return timecardHeaderDto;
	}


	// Get Total list window for the time card after compute or while reading time card.
	@Override
	public List<KeyValuePairDto> getTotalWindowData(final Long timecardHeaderId) {
		return crewTimecardDao.getTotalWindowData(timecardHeaderId);
	}

	public List<CrewTimecardDayDto> getTimecardDayList(Long timecardHeaderId, CrewTimecardHeaderDto timecardHeaderDto) throws Exception {
		List<CrewTimecardDayDto> timecardDayList = new ArrayList<CrewTimecardDayDto>(7);
		List<CrewTimecardDayDto> updatedTimecardDayList = timecardHeaderDto.getTimecardDayList();
		timecardDayList = crewTimecardDao.getCrewTimecardDayList(timecardHeaderId);
		for (CrewTimecardDayDto timecardDayDto : timecardDayList) {
			CrewTimecardDayDto currentTimecardDay = updatedTimecardDayList.get(timecardDayDto.getGridIndex());
			BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
			timecardDayDto.setGridDate(currentTimecardDay.getGridDate());
			BeanUtils.copyProperties(currentTimecardDay, timecardDayDto);
			// currentTimecardDay.setIsHoliday(0);
			updatedTimecardDayList.set(timecardDayDto.getGridIndex(), currentTimecardDay);
		}
		return updatedTimecardDayList;
	}


	//Get the grid Buttons
	static public CrewTimecardHeaderDto getGridButtonsInformation(CrewTimecardHeaderDto crewTimecardDto) {
		if(crewTimecardDto.getHourlyOTRate() == null) crewTimecardDto.setHourlyOTRate(BigDecimal.ZERO);
		if(crewTimecardDto.getDistantGuaranteeHours() == null) crewTimecardDto.setDistantGuaranteeHours(BigDecimal.ZERO);

		List<CrewTimecardDayDto>  timecardDayDtoList  = crewTimecardDto.getTimecardDayList();
		//Loop through for grid buttons enable and disable
		for(CrewTimecardDayDto timecardDayDto : timecardDayDtoList) {

			if (timecardDayDto.getTimeIn() == null) {
				timecardDayDto.setTimeIn(BigDecimal.ZERO);
			}
			if (timecardDayDto.getTimeOut() == null) {
				timecardDayDto.setTimeOut(BigDecimal.ZERO);
			}
			if (timecardDayDto.getTk1Value() == null) {
				timecardDayDto.setTk1Value(EMPTY_STRING);
			}
			if (timecardDayDto.getTravelToLeave() == null) {
				timecardDayDto.setTravelToLeave(BigDecimal.ZERO);
			}
			if (timecardDayDto.getTravelToArrive() == null) {
				timecardDayDto.setTravelToArrive(BigDecimal.ZERO);
			}
			if (timecardDayDto.getTravelFromLeave() == null) {
				timecardDayDto.setTravelFromLeave(BigDecimal.ZERO);
			}
			if (timecardDayDto.getTravelFromArrive() == null) {
				timecardDayDto.setTravelFromArrive(BigDecimal.ZERO);
			}
			if (timecardDayDto.getSagMakeUpWardToIn() == null) {
				timecardDayDto.setSagMakeUpWardToIn(BigDecimal.ZERO);
			}
			if (timecardDayDto.getSagMakeUpWardToOut() == null) {
				timecardDayDto.setSagMakeUpWardToOut(BigDecimal.ZERO);
			}
			if (timecardDayDto.getSagMakeUpWardFromIn() == null) {
				timecardDayDto.setSagMakeUpWardFromIn(BigDecimal.ZERO);
			}
			if (timecardDayDto.getSagMakeUpWardFromOut() == null) {
				timecardDayDto.setSagMakeUpWardFromOut(BigDecimal.ZERO);
			}
			if (timecardDayDto.getMeal2TimeIn() == null) {
				timecardDayDto.setMeal2TimeIn(BigDecimal.ZERO);
			}
			if (timecardDayDto.getMeal2TimeOut() == null) {
				timecardDayDto.setMeal2TimeOut(BigDecimal.ZERO);
			}
			if (timecardDayDto.getTravelHours() == null) {
				timecardDayDto.setTravelHours(BigDecimal.ZERO);
			}
			if (timecardDayDto.getUnPaidTravelHoursFrom() == null)
				timecardDayDto.setUnPaidTravelHoursFrom(BigDecimal.ZERO);
			if (timecardDayDto.getUnPaidTravelHoursTo() == null) {
				timecardDayDto.setUnPaidTravelHoursTo(BigDecimal.ZERO);
			}
			if (timecardDayDto.getTimeSetDismissal() == null) {
				timecardDayDto.setTimeSetDismissal(BigDecimal.ZERO);
			}
			// if(timecardDayDto.getIsWaiveNp() == null)
			// timecardDayDto.setIsWaiveNp(0);
			if (timecardDayDto.getRvHoursOverride() == null) {
				timecardDayDto.setRvHoursOverride(BigDecimal.ZERO);
			}
			if (timecardDayDto.getRvHours() == null) {
				timecardDayDto.setRvHours(BigDecimal.ZERO);
			}
			if (timecardDayDto.getPayRate() == null) {
				timecardDayDto.setPayRate(BigDecimal.ZERO);
			}
			if (timecardDayDto.getWorkZone() == null) {
				timecardDayDto.setWorkZone(EMPTY_STRING);
			}
			if (timecardDayDto.getHourlyOtRate() == null) {
				timecardDayDto.setHourlyOtRate(BigDecimal.ZERO);
			}
			if (timecardDayDto.getVenueHighMaintenance() == null) {
				timecardDayDto.setVenueHighMaintenance(BigDecimal.ZERO);
			}
			if (timecardDayDto.getVenueConstructMaintenance() == null) {
				timecardDayDto.setVenueConstructMaintenance(BigDecimal.ZERO);
			}
			if (timecardDayDto.getVenueRiggingMaintenance() == null) {
				timecardDayDto.setVenueRiggingMaintenance(BigDecimal.ZERO);
			}
			if (timecardDayDto.getVenueBaseMaintenance100() == null) {
				timecardDayDto.setVenueBaseMaintenance100(BigDecimal.ZERO);
			}
			if (timecardDayDto.getVenueBaseMaintenance150() == null) {
				timecardDayDto.setVenueBaseMaintenance150(BigDecimal.ZERO);
			}
			if (timecardDayDto.getVenueBaseMaintenance200() == null) {
				timecardDayDto.setVenueBaseMaintenance200(BigDecimal.ZERO);
			}
			if (timecardDayDto.getVenueLoading100() == null) {
				timecardDayDto.setVenueLoading100(BigDecimal.ZERO);
			}
			if (timecardDayDto.getVenueLoading150() == null) {
				timecardDayDto.setVenueLoading150(BigDecimal.ZERO);
			}
			if (timecardDayDto.getVenueLoading200() == null) {
				timecardDayDto.setVenueLoading200(BigDecimal.ZERO);
			}
			if (timecardDayDto.getJob100() == null) {
				timecardDayDto.setJob100(BigDecimal.ZERO);
			}
			if (timecardDayDto.getJob150() == null) {
				timecardDayDto.setJob150(BigDecimal.ZERO);
			}
			if (timecardDayDto.getJob200() == null) {
				timecardDayDto.setJob200(BigDecimal.ZERO);
			}

			//check for holiday button
			if (timecardDayDto.getIsContractUnionHoliday() == 1) {
				crewTimecardDto.setIsHolidayFound(1);
			}
			// check for halfday button
			if (crewTimecardDto.getIsNonUnion() == 1) {
				timecardDayDto.setIsHalfDay(0);
			} else {
				// Only Unions can have half days
				if (crewTimecardDto.getIsHalfDayAllowed() == 1) {
					if (timecardDayDto.getIsHalfDay() == 1) {
						crewTimecardDto.setIsHalfDayFound(1);
					}
					/*
					 * else { crewTimecardDto.setIsHalfDayFound(0); }
					 */
				} else {
					timecardDayDto.setIsHalfDay(0);
				}
			}
			// check for work status button
			if (StringUtils.isNotBlank(timecardDayDto.getWorkStatus())) {
				crewTimecardDto.setIsWorkStatusFound(1);
			}

			if (StringUtils.isNotBlank(timecardDayDto.getWorkStatus())
					|| timecardDayDto.getTimeIn().compareTo(BigDecimal.ZERO) > 0
					|| timecardDayDto.getTimeOut().compareTo(BigDecimal.ZERO) > 0
					|| StringUtils.isNotBlank(timecardDayDto.getTk1Value())) {
				// check for on prod button
				if (timecardDayDto.getIsProduction() == 1
						&& !crewTimecardDto.getClientType().equalsIgnoreCase("COMMERCIAL")
						&& !(crewTimecardDto.getClientType().equalsIgnoreCase("VENUE") || crewTimecardDto.getTimecardType().equalsIgnoreCase("VENUE"))) {
					crewTimecardDto.setIsOnProductionFound(1);
				}

				// check for workZone button
				if(timecardDayDto.getWorkZone() != null && timecardDayDto.getWorkZone().compareTo(" ") < 0) {
					crewTimecardDto.setIsWorkZoneFound(1);
				}

				// check for travel times button
				if((timecardDayDto.getTravelToLeave() != null && timecardDayDto.getTravelToLeave().compareTo(BigDecimal.ZERO) > 0)
						|| (timecardDayDto.getTravelToArrive() != null && timecardDayDto.getTravelToArrive().compareTo(BigDecimal.ZERO) > 0)
						|| (timecardDayDto.getTravelFromLeave()!= null && timecardDayDto.getTravelFromLeave().compareTo(BigDecimal.ZERO) > 0)
						|| (timecardDayDto.getTravelFromArrive() != null && timecardDayDto.getTravelFromArrive().compareTo(BigDecimal.ZERO) > 0)) {
					crewTimecardDto.setIsTravelTimesFound(1);
				}
				// check for makeup button
				if ((timecardDayDto.getSagMakeUpWardToIn() != null && timecardDayDto.getSagMakeUpWardToIn().compareTo(BigDecimal.ZERO) > 0)
						|| (timecardDayDto.getSagMakeUpWardToOut() != null && timecardDayDto.getSagMakeUpWardToOut().compareTo(BigDecimal.ZERO) > 0)
						|| (timecardDayDto.getSagMakeUpWardFromIn() != null && timecardDayDto.getSagMakeUpWardFromIn().compareTo(BigDecimal.ZERO) > 0)
						|| (timecardDayDto.getSagMakeUpWardFromOut() != null && timecardDayDto.getSagMakeUpWardFromOut().compareTo(BigDecimal.ZERO) > 0)) {
					crewTimecardDto.setIsMakeupFound(1);
				}
				// check for ndb button
				if (timecardDayDto.getIsNdb() == 1) {
					crewTimecardDto.setIsNdbFound(1);
				}

				// check for meal 2 button
				if ((timecardDayDto.getMeal2TimeIn() != null && timecardDayDto.getMeal2TimeIn().compareTo(BigDecimal.ZERO) > 0)
						|| (timecardDayDto.getMeal2TimeOut() != null && timecardDayDto.getMeal2TimeOut().compareTo(BigDecimal.ZERO) > 0)) {
					crewTimecardDto.setIsMeal2Found(1);
				}

				// check for grace button
				if (timecardDayDto.getIsApplyGracePeriod1() == 1 || timecardDayDto.getIsApplyGracePeriod2() == 1 || timecardDayDto.getIsApplyWrapPeriod() == 1) {
					crewTimecardDto.setIsGraceFound(1);
				}

				// check for walking button
				if (crewTimecardDto.getIsAllowWalkingMeals() == 1 && (timecardDayDto.getIsWalkingMeal1() == 1 || timecardDayDto.getIsWalkingMeal2() == 1)) {
					crewTimecardDto.setIsWalkingFound(1);
				}
				// check for travel hours button
				if (StringUtils.isNotBlank(crewTimecardDto.getUnionId())
						&& !crewTimecardDto.getUnionId().contains("DGA") && crewTimecardDto.getIsHideDriveTime() != 1
						&& timecardDayDto.getTravelHours() != null
						&& timecardDayDto.getTravelHours().doubleValue() != 0) {
					crewTimecardDto.setIsTravelHoursFound(1);
				}

				//check for unpaid travel hours button
				if ((timecardDayDto.getUnPaidTravelHoursFrom() != null && timecardDayDto.getUnPaidTravelHoursFrom().compareTo(BigDecimal.ZERO) > 0)
						|| (timecardDayDto.getUnPaidTravelHoursTo() != null && timecardDayDto.getUnPaidTravelHoursTo().compareTo(BigDecimal.ZERO) > 0)) {
					crewTimecardDto.setIsUnpaidTravelHoursFound(1);
				}

				// check for set dismissal button
				if ((timecardDayDto.getTimeSetDismissal() != null && timecardDayDto.getTimeSetDismissal().compareTo(BigDecimal.ZERO) > 0)) {
					crewTimecardDto.setIsSetDismissalFound(1);
				}

				// check for waive mp button
				if( crewTimecardDto.getIsOptionToWaiveMp() != 1) {
					timecardDayDto.setIsWaiveMp1(0);
					timecardDayDto.setIsWaiveMp2(0);
				} else if ((timecardDayDto.getIsWaiveMp1() != null && timecardDayDto.getIsWaiveMp1() == 1)  || (timecardDayDto.getIsWaiveMp2() != null && timecardDayDto.getIsWaiveMp2() == 1)) {
					crewTimecardDto.setIsWaiveMPFound(1);
				}

				// check for force hours
				if(timecardDayDto.getRvHoursOverride() != null && timecardDayDto.getRvHoursOverride().compareTo(BigDecimal.ZERO) > 0) {
					crewTimecardDto.setIsForceHoursFound(1);
				} else if(timecardDayDto.getRvHours() != null && timecardDayDto.getRvHours().compareTo(BigDecimal.ZERO) > 0) {
					crewTimecardDto.setIsForceFound(1);
				}

				// check for work location button
				if (timecardDayDto.getLocationId() != null && timecardDayDto.getLocationId() > 0
						&& crewTimecardDto.getLocationId() > 0
						&& ((timecardDayDto.getLocationId() != null && timecardDayDto.getLocationId() != crewTimecardDto.getLocationId())
						|| (crewTimecardDto.getProjectLocationId() != null && timecardDayDto.getProjectLocationId() != crewTimecardDto.getProjectLocationId()))) {
					crewTimecardDto.setIsLocationFound(1);
				}

				// check for occupation button
				if(crewTimecardDto.getOccupationId() != null && CommonUtil.nullCheck(timecardDayDto.getOccupationId()) > 0  && timecardDayDto.getOccupationId() != crewTimecardDto.getOccupationId()) {
					crewTimecardDto.setIsOccFound(1);
				} else  if(crewTimecardDto.getIsVenueJobTitleDaySplit() == 1) {
					crewTimecardDto.setIsOccFound(1);
				}

				//
				if(crewTimecardDto.getClientType().equalsIgnoreCase("COMMERCIAL")
						&& crewTimecardDto.getIsUnlockCommOccPayRates() != 1
						&& timecardDayDto.getOccupationId()!= null && crewTimecardDto.getOccupationId() != null
						&& timecardDayDto.getOccupationId() != crewTimecardDto.getOccupationId()) {
					timecardDayDto.setPayRate(BigDecimal.ZERO); //negotiation rate
					timecardDayDto.setScaleOtRate(BigDecimal.ZERO);
					timecardDayDto.setGuaranteeHours(BigDecimal.ZERO);
				} else {

					if(timecardDayDto.getPayRate().compareTo(BigDecimal.ZERO) > 0
							&& !timecardDayDto.getPayRate().equals(crewTimecardDto.getNegotiationRate())
							&& (!timecardDayDto.getPayRate().equals(crewTimecardDto.getDistantPayRate()) || !timecardDayDto.getWorkZone().equals("DISTANT"))) {
						crewTimecardDto.setIsOccFound(1);
					}

					if(crewTimecardDto.getIsScaleOT() != 1) {
						if(crewTimecardDto.getIsPayPremiumOt() == 1) {
							if(timecardDayDto.getGuaranteeHours().compareTo(BigDecimal.ZERO) > 0) {
								crewTimecardDto.setPayPremiumOTBasedOn(timecardDayDto.getGuaranteeHours());
							} else {
								crewTimecardDto.setPayPremiumOTBasedOn(BigDecimal.ZERO);
							}
						} else {
							crewTimecardDto.setPayPremiumOTBasedOn(BigDecimal.ZERO);
						}
					} else {
						crewTimecardDto.setPayPremiumOTBasedOn(BigDecimal.ZERO);
					}

					if (crewTimecardDto.getIsScaleOT() == 1) {
						if ((crewTimecardDto.getIsIgnorePremiumOT() == 0 && crewTimecardDto.getIsPayPremiumOt() == 1)
								|| crewTimecardDto.getIsForcePremOtBased10() == 1) {
							timecardDayDto.setScaleOtRate(BigDecimal.ZERO);
						} else {
							if (timecardDayDto.getHourlyOtRate().doubleValue() > 0
									&& !timecardDayDto.getHourlyOtRate().equals(crewTimecardDto.getHourlyOTRate())) {
								crewTimecardDto.setIsOccFound(1);
								timecardDayDto.setScaleOtRate(timecardDayDto.getHourlyOtRate());
							} else {
								timecardDayDto.setScaleOtRate(BigDecimal.ZERO);
							}
						}
					}

					if (timecardDayDto.getGuaranteeHours().compareTo(BigDecimal.ZERO) > 0) {
						if (timecardDayDto.getWorkZone().equalsIgnoreCase("DISTANT") && crewTimecardDto.getDistantGuaranteeHours().compareTo(BigDecimal.ZERO) > 0) {
							if (!timecardDayDto.getGuaranteeHours().equals(crewTimecardDto.getDistantGuaranteeHours())
									&& !timecardDayDto.getGuaranteeHours().equals(crewTimecardDto.getGuaranteeHours())) {
								crewTimecardDto.setIsOccFound(1);
								timecardDayDto.setGuaranteeHours(timecardDayDto.getGuaranteeHours());
							} else {
								timecardDayDto.setGuaranteeHours(BigDecimal.ZERO);
							}
						} else {
							if (!timecardDayDto.getGuaranteeHours().equals(crewTimecardDto.getGuaranteeHours())) {
								crewTimecardDto.setIsOccFound(1);
								timecardDayDto.setGuaranteeHours(timecardDayDto.getGuaranteeHours());
							} else {
								timecardDayDto.setGuaranteeHours(BigDecimal.ZERO);
							}
						}
					} else {
						timecardDayDto.setGuaranteeHours(BigDecimal.ZERO);
					}
				}

				// Check for Tracking key found
				if ((timecardDayDto.getTk1Value() != null && !timecardDayDto.getTk1Value().equalsIgnoreCase(crewTimecardDto.getTk1Value()))
						|| (timecardDayDto.getTk2Value() != null && !timecardDayDto.getTk2Value().equalsIgnoreCase(crewTimecardDto.getTk2Value()))
						|| (timecardDayDto.getTk3Value() != null && !timecardDayDto.getTk3Value().equalsIgnoreCase(crewTimecardDto.getTk3Value()))
						|| (timecardDayDto.getTk4Value() != null && !timecardDayDto.getTk4Value().equalsIgnoreCase(crewTimecardDto.getTk4Value()))
						|| (timecardDayDto.getTk5Value() != null && !timecardDayDto.getTk5Value().equalsIgnoreCase(crewTimecardDto.getTk5Value()))
						|| (timecardDayDto.getTk6Value() != null && !timecardDayDto.getTk6Value().equalsIgnoreCase(crewTimecardDto.getTk6Value()))
						|| (timecardDayDto.getTk7Value() != null && !timecardDayDto.getTk7Value().equalsIgnoreCase(crewTimecardDto.getTk7Value()))
						|| (timecardDayDto.getTk8Value() != null && !timecardDayDto.getTk8Value().equalsIgnoreCase(crewTimecardDto.getTk8Value()))
						|| (timecardDayDto.getTk9Value() != null && !timecardDayDto.getTk9Value().equalsIgnoreCase(crewTimecardDto.getTk9Value()))
						|| (timecardDayDto.getTk10Value() != null && !timecardDayDto.getTk10Value().equalsIgnoreCase(crewTimecardDto.getTk10Value()))) {
					crewTimecardDto.setIsTrackingKeyFound(1);
				}

				// check for venue maintenace button
				if ((crewTimecardDto.getIsVenueConstructTime() == 1
						&& crewTimecardDto.getIsVenueMaintCostcodeTime() == 1
						&& (timecardDayDto.getVenueHighMaintenance().compareTo(BigDecimal.ZERO) > 0
						|| timecardDayDto.getVenueConstructMaintenance().compareTo(BigDecimal.ZERO) > 0))
						|| (crewTimecardDto.getIsVenueRiggingTime() == 1 && crewTimecardDto.getIsVenueMaintCostcodeTime() == 1 && timecardDayDto.getVenueRiggingMaintenance().compareTo(BigDecimal.ZERO) > 0)
						|| (crewTimecardDto.getIsVenueMaintCostcodeTime() == 1 && (timecardDayDto.getVenueBaseMaintenance100().compareTo(BigDecimal.ZERO) > 0
						|| timecardDayDto.getVenueBaseMaintenance150().compareTo(BigDecimal.ZERO) > 0
						|| timecardDayDto.getVenueBaseMaintenance200().compareTo(BigDecimal.ZERO) > 0))) {
					crewTimecardDto.setIsMaintFound(1);
				}

				// check for loading button
				if (timecardDayDto.getVenueLoading100().compareTo(BigDecimal.ZERO) > 0
						|| timecardDayDto.getVenueLoading150().compareTo(BigDecimal.ZERO) > 0
						|| timecardDayDto.getVenueLoading200().compareTo(BigDecimal.ZERO) > 0
						|| timecardDayDto.getIsVenueMealPaid() == 1) {
					crewTimecardDto.setIsLoadingFound(1);
				}

				// check for day split button
				if (timecardDayDto.getJob100().compareTo(BigDecimal.ZERO) > 0 || timecardDayDto.getJob150().compareTo(BigDecimal.ZERO) > 0 || timecardDayDto.getJob200().compareTo(BigDecimal.ZERO) > 0) {
					crewTimecardDto.setIsDaySplitFound(1);
				}

			} else {
				timecardDayDto.setWorkStatus(EMPTY_STRING);
				timecardDayDto.setWorkZone(EMPTY_STRING);
				timecardDayDto.setTravelToLeave(BigDecimal.ZERO);
				timecardDayDto.setTravelToArrive(BigDecimal.ZERO);
				timecardDayDto.setSagMakeUpWardToIn(BigDecimal.ZERO);
				timecardDayDto.setSagMakeUpWardToOut(BigDecimal.ZERO);
				timecardDayDto.setTimeIn(BigDecimal.ZERO);
				timecardDayDto.setMeal1TimeOut(BigDecimal.ZERO);
				timecardDayDto.setMeal1TimeIn(BigDecimal.ZERO);
				timecardDayDto.setMeal2TimeIn(BigDecimal.ZERO);
				timecardDayDto.setMeal2TimeOut(BigDecimal.ZERO);
				timecardDayDto.setIsWalkingMeal1(0);
				timecardDayDto.setIsWalkingMeal2(0);
				timecardDayDto.setTimeOut(BigDecimal.ZERO);
				timecardDayDto.setSagMakeUpWardFromIn(BigDecimal.ZERO);
				timecardDayDto.setSagMakeUpWardFromOut(BigDecimal.ZERO);
				timecardDayDto.setSagMakeUpWardToIn(BigDecimal.ZERO);
				timecardDayDto.setSagMakeUpWardToOut(BigDecimal.ZERO);
				timecardDayDto.setIsWet(0);
				timecardDayDto.setIsSmoke(0);
				timecardDayDto.setIsSnow(0);
				timecardDayDto.setIsDust(0);
				timecardDayDto.setIsWig(0);
				timecardDayDto.setBump(BigDecimal.ZERO);
				timecardDayDto.setAllowance(BigDecimal.ZERO);
				timecardDayDto.setOtherAdjustment(BigDecimal.ZERO);
				timecardDayDto.setTravelHours(BigDecimal.ZERO);
				timecardDayDto.setUnPaidTravelHoursFrom(BigDecimal.ZERO);
				timecardDayDto.setUnPaidTravelHoursTo(BigDecimal.ZERO);
				timecardDayDto.setTimeSetDismissal(BigDecimal.ZERO);
				timecardDayDto.setIsWaiveMp1(0);
				timecardDayDto.setIsWaiveMp2(0);
				timecardDayDto.setRvHours(BigDecimal.ZERO);
				timecardDayDto.setRvHoursOverride(BigDecimal.ZERO);
				timecardDayDto.setLocationId(0);
				timecardDayDto.setOccupationId(0);
				timecardDayDto.setScaleOtRate(BigDecimal.ZERO);
				timecardDayDto.setPayRate(BigDecimal.ZERO);
				timecardDayDto.setGuaranteeHours(BigDecimal.ZERO);

				// Batch Defaults
				// check for on prod button
				if (timecardDayDto.getIsProduction() == 1) {
					crewTimecardDto.setIsOnProductionFound(1);
				}

				if (crewTimecardDto.getTimecardHeaderId() == null && !crewTimecardDto.getClientType().equalsIgnoreCase("COMMERCIAL") && !crewTimecardDto.getClientType().equalsIgnoreCase("VENUE")) {
					if (timecardDayDto.getWorkZone() != null && timecardDayDto.getWorkZone().compareTo(" ") <= 0 && crewTimecardDto.getDefaultWorkZone().compareTo(" ") > 0) {
						// Default Work Zone for new TCs
						timecardDayDto.setWorkZone(crewTimecardDto.getDefaultWorkZone());
						crewTimecardDto.setIsWorkZoneFound(1);
					}
					// Default On Prod for new TCs
					timecardDayDto.setIsProduction(crewTimecardDto.getIsDefaultOnProd());
					crewTimecardDto.setIsOnProductionFound(crewTimecardDto.getIsDefaultOnProd());
				}

				//check for grace button
				if (timecardDayDto.getIsApplyGracePeriod1() == 1 || timecardDayDto.getIsApplyGracePeriod2() == 1 || timecardDayDto.getIsApplyWrapPeriod() == 1) {
					crewTimecardDto.setIsGraceFound(1);
				}

				//check for ndb button
				if (timecardDayDto.getIsNdb() == 1) {
					crewTimecardDto.setIsNdbFound(1);
				}
			}

		}

		//End loop for grid buttons
		return crewTimecardDto;
	}

	//default setting of day info
	public CrewTimecardHeaderDto initDayInfo(CrewTimecardHeaderDto crewTimecardHeader) throws Exception {
		List<CrewTimecardDayDto> timecardDayDtoList = new ArrayList<CrewTimecardDayDto>();
		int noOfDays = 7;

		for (int i = 0; i < noOfDays; i++) {
			CrewTimecardDayDto timecardDayDto = new CrewTimecardDayDto();

			Date currentDate = DateUtils.addDays(sdf.parse(crewTimecardHeader.getStartOfWeek()), i);
			timecardDayDto.setGridDate(sdf.format(currentDate));
			timecardDayDto.setTimecardHeaderId(crewTimecardHeader.getTimecardHeaderId());
			timecardDayDto.setGridIndex(i);
			timecardDayDto.setStartOfWeek(crewTimecardHeader.getStartOfWeek());
			timecardDayDto.setGridIndex(i);
			timecardDayDto.setGridDayNumber(0);
			timecardDayDto.setGridConsecutiveDay(0);
			timecardDayDto.setIsContractUnionHoliday(0);
			timecardDayDto.setPayRate(BigDecimal.ZERO);
			timecardDayDto.setScaleOtRate(BigDecimal.ZERO);
			timecardDayDto.setHourlyPayRate(BigDecimal.ZERO);
			timecardDayDto.setHourlyOtRate(BigDecimal.ZERO);
			timecardDayDto.setHourlyScaleRate(BigDecimal.ZERO);
			timecardDayDto.setOtPremiumBasedOn(BigDecimal.ZERO);
			timecardDayDto.setGuaranteeHours(BigDecimal.ZERO);
			timecardDayDto.setSagMakeUpWardFromIn(BigDecimal.ZERO);
			timecardDayDto.setSagMakeUpWardFromOut(BigDecimal.ZERO);
			timecardDayDto.setSagMakeUpWardToIn(BigDecimal.ZERO);
			timecardDayDto.setSagMakeUpWardToOut(BigDecimal.ZERO);
			timecardDayDto.setSagNudePay(BigDecimal.ZERO);
			timecardDayDto.setSagSmokePay(BigDecimal.ZERO);
			timecardDayDto.setSagStuntAdjustment(BigDecimal.ZERO);
			timecardDayDto.setSagWardrobe(BigDecimal.ZERO);
			timecardDayDto.setSagWetPay(BigDecimal.ZERO);
			timecardDayDto.setTimeIn(BigDecimal.ZERO);
			timecardDayDto.setTimeOut(BigDecimal.ZERO);
			timecardDayDto.setTimeSetDismissal(BigDecimal.ZERO);
			timecardDayDto.setNdbTimeIn(BigDecimal.ZERO);
			timecardDayDto.setNdbTimeOut(BigDecimal.ZERO);
			timecardDayDto.setMeal1TimeIn(BigDecimal.ZERO);
			timecardDayDto.setMeal1TimeOut(BigDecimal.ZERO);
			timecardDayDto.setMeal2TimeIn(BigDecimal.ZERO);
			timecardDayDto.setMeal2TimeOut(BigDecimal.ZERO);
			timecardDayDto.setTravelFromArrive(BigDecimal.ZERO);
			timecardDayDto.setTravelFromLeave(BigDecimal.ZERO);
			timecardDayDto.setTravelHours(BigDecimal.ZERO);
			timecardDayDto.setTravelToArrive(BigDecimal.ZERO);
			timecardDayDto.setTravelToLeave(BigDecimal.ZERO);
			timecardDayDto.setUnPaidTravelHoursFrom(BigDecimal.ZERO);
			timecardDayDto.setUnPaidTravelHoursTo(BigDecimal.ZERO);
			timecardDayDto.setUnWorkedPaidHours(BigDecimal.ZERO);
			timecardDayDto.setRvHours(BigDecimal.ZERO);
			timecardDayDto.setRvHoursOverride(BigDecimal.ZERO);
			timecardDayDto.setBump(BigDecimal.ZERO);
			timecardDayDto.setProdFee(BigDecimal.ZERO);
			timecardDayDto.setProdFeeCap(BigDecimal.ZERO);
			timecardDayDto.setProdFeeUnits(EMPTY_STRING);
			timecardDayDto.setDistantProdFee(BigDecimal.ZERO);
			timecardDayDto.setDistantProdFeeCap(BigDecimal.ZERO);
			timecardDayDto.setAllowance(BigDecimal.ZERO);
			timecardDayDto.setOtherAdjustment(BigDecimal.ZERO);
			timecardDayDto.setPensionHours(BigDecimal.ZERO);
			timecardDayDto.setActualUnPaidTravelHours(BigDecimal.ZERO);
			timecardDayDto.setVenueHighHours(BigDecimal.ZERO);
			timecardDayDto.setVenueHighMaintenance(BigDecimal.ZERO);
			timecardDayDto.setVenueConstructHours(BigDecimal.ZERO);
			timecardDayDto.setVenueConstructMaintenance(BigDecimal.ZERO);
			timecardDayDto.setVenueRiggingHours(BigDecimal.ZERO);
			timecardDayDto.setVenueRiggingMaintenance(BigDecimal.ZERO);
			timecardDayDto.setVenueLoading100(BigDecimal.ZERO);
			timecardDayDto.setVenueLoading150(BigDecimal.ZERO);
			timecardDayDto.setVenueLoading200(BigDecimal.ZERO);
			timecardDayDto.setJob100(BigDecimal.ZERO);
			timecardDayDto.setJob150(BigDecimal.ZERO);
			timecardDayDto.setJob200(BigDecimal.ZERO);
			timecardDayDto.setPunchTimeIn(BigDecimal.ZERO);
			timecardDayDto.setPunchTimeMeal1In(BigDecimal.ZERO);
			timecardDayDto.setPunchTimeMeal1Out(BigDecimal.ZERO);
			timecardDayDto.setPunchTimeOut(BigDecimal.ZERO);
			timecardDayDto.setVenueBaseMaintenance100(BigDecimal.ZERO);
			timecardDayDto.setVenueBaseMaintenance150(BigDecimal.ZERO);
			timecardDayDto.setVenueBaseMaintenance200(BigDecimal.ZERO);
			timecardDayDto.setWorked1xHours(BigDecimal.ZERO);
			timecardDayDto.setWorkedAllHours(BigDecimal.ZERO);
			timecardDayDto.setPaid1xHours(BigDecimal.ZERO);
			timecardDayDto.setPaidAllHours(BigDecimal.ZERO);
			timecardDayDto.setSickOrVacationHours(BigDecimal.ZERO);
			timecardDayDto.setScaleRate(BigDecimal.ZERO);
			timecardDayDto.setMpAmount(BigDecimal.ZERO);
			timecardDayDto.setNpAmount(BigDecimal.ZERO);
			timecardDayDto.setNp1xAmount(BigDecimal.ZERO);
			timecardDayDto.setHourlyPayRate(BigDecimal.ZERO);
			timecardDayDto.setIsWork(0);
			timecardDayDto.setIsIdle(0);
			timecardDayDto.setIsTravel(0);
			timecardDayDto.setIsProduction(0);
			timecardDayDto.setIsNdb(0);
			timecardDayDto.setIsWalkingMeal1(0);
			timecardDayDto.setIsWalkingMeal2(0);
			timecardDayDto.setIsWaiveMp1(0);
			timecardDayDto.setIsWaiveMp2(0);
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

	@Override
	public CrewTimeCardHtgDetails computeTimecard(CrewTimecardHeaderDto tch) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		// Fix null values for BigDecimal
		resetNullsForTcHeader(tch);
//		HomeStateDto homeStateDto = new HomeStateDto();


		CrewTimeCardHtgDetails crewTimeCardHtgDetails = new CrewTimeCardHtgDetails();

		// Delete messages
		Map<String, Object> params = new HashMap<String, Object>();

		if (tch.getTimecardHeaderId() != null  && tch.getTimecardHeaderId() != 0) {
			// Delete all error or warning message
			params = new HashMap<String, Object>();
			params.put("timecardHeaderId", tch.getTimecardHeaderId());
			params.put("updateUser", tch.getUpdateUser());
			timecardMessageDao.deleteTimecardMessage(params);
		}

		CrewTimecardHeaderDto crewTimecardDto = getCrewTimecardDefaultsSettingByBatchId(tch.getBatchId());

		crewTimeCardHtgDetails = assignContractAndScheduleInformation(crewTimeCardHtgDetails, tch);
		Map<Object, Object> ignorePremMap = new HashMap<Object, Object>();
		ignorePremMap = crewTimecardDao.getIgnorePremiumOt(tch.getBatchId());
		if(ignorePremMap != null && !ignorePremMap.isEmpty() && tch.getIsPayPremiumOt()==1 && crewTimeCardHtgDetails.getIsForcePremOtBasedOn10()==0){
			if(ignorePremMap.get("isIgnorePremOtBatch").equals(true)){
				tch.setIsSucces(0);
				tch.getMessageList().add(new MessageDto(0, "Batch does not allow premium OT."));
				return null;
			}else if(ignorePremMap.get("isIgnorePremOtProject").equals(true)){
				tch.setIsSucces(0);
				tch.getMessageList().add(new MessageDto(0, "Project does not allow premium OT."));
				return null;
			}else if(ignorePremMap.get("ignorePremOtClient").equals(1)){
				tch.setIsSucces(0);
				tch.getMessageList().add(new MessageDto(0, "Client does not allow payment of premium OT."));
				return null;
			}
		}
		if(crewTimecardDto.getIsOnProducerWeek() == 1 && crewTimeCardHtgDetails.getIsOnProducerWeek() == 1 ) {
			tch.setIsOnProducerWeek(1);
		}else {
			tch.setIsOnProducerWeek(0);
		}

		// Load holiday details
		updateHolidays(tch, false);

		if (tch.getIsSucces() == 0) {
			return null;
		}
		//Load special rule details
		HtgSpecialRuleDto htgSpecialRuleDto = htgCalculationDao.getHtgSpecialRules(tch.getBatchId());

		crewTimeCardHtgDetails.setProjectCategory(htgSpecialRuleDto.getProjectCategory());
		crewTimeCardHtgDetails.setProjectCategoryId(htgSpecialRuleDto.getProjectCategoryId());
		crewTimeCardHtgDetails.setProjectSpecialRule(htgSpecialRuleDto.getProjectSpecialRule());
		crewTimeCardHtgDetails.setProjectSpecialRuleId(htgSpecialRuleDto.getProjectSpecialRuleId());
		crewTimeCardHtgDetails.setBudgetType(htgSpecialRuleDto.getBudgetType());
		crewTimeCardHtgDetails.setBudgetId(htgSpecialRuleDto.getBudgetId());
		crewTimeCardHtgDetails.setPayPremiumOtType(htgSpecialRuleDto.getPayPremiumOtType());
		crewTimeCardHtgDetails.setIsIgnorePremiumOt(htgSpecialRuleDto.getIsIgnorePremiumOt());
		crewTimeCardHtgDetails.setIsAllowWalkingMeal(htgSpecialRuleDto.getIsAllowWalkingMeal());
		List<CrewTimecardDayDto> timecardDayList = tch.getTimecardDayList();

			Integer isExternalUser = userService.isExternalUser(tch.getUpdateUser(), null, null);
			if (isExternalUser == 1 && !"CapsPayOne".equalsIgnoreCase(tch.getSource())) {
					List<BatchDefaultDto> batchDefaultList=batchService.getBatchDefaultList(tch.getBatchId());
					for(CrewTimecardDayDto timecardDayDto:timecardDayList){
						timecardDayDto.setCrewCallTime(null);
					}
					if(batchDefaultList!=null && !batchDefaultList.isEmpty()){
						for(int i=0;i<batchDefaultList.size();i++){
							DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("MM/dd/yyyy");
							DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
							try {
								// Parse the date from the input format
								LocalDate date = LocalDate.parse(batchDefaultList.get(i).getShootDate().substring(0,batchDefaultList.get(i).getShootDate().length()-5).trim(), inputFormatter);
								// Format the date into the desired output format
								final String outputDate = date.format(outputFormatter);
								final BigDecimal crewCallTime = batchDefaultList.get(i).getCrewCallTime();
								timecardDayList.stream().filter(timecardDay -> timecardDay.getGridDate().equals(outputDate)).forEach(timecardDay -> timecardDay.setCrewCallTime(crewCallTime));
							} catch (Exception e) {
								commonDao.saveAPILog(methodName,"Compute and Save",ExceptionUtils.getStackTrace(e),tch.getUpdateUser()+"");
							}
						}
					}
			}
		if (!"CapsPayOne".equalsIgnoreCase(tch.getSource()) && timecardDayList != null && !timecardDayList.isEmpty()) {
			for (CrewTimecardDayDto crewTimecardDay : timecardDayList) {
				// Check if 'IsNdb' is set to 1 and CrewCallTime is missing or invalid
				if (crewTimecardDay.getIsNdb() != null && crewTimecardDay.getIsNdb().compareTo(1) == 0 &&
						(crewTimecardDay.getCrewCallTime() == null || crewTimecardDay.getCrewCallTime().compareTo(BigDecimal.ZERO) <= 0)) {
					// Reset NDB values
					crewTimecardDay.setIsNdb(0);
					crewTimecardDay.setNdbTimeIn(BigDecimal.ZERO);
					crewTimecardDay.setNdbTimeOut(BigDecimal.ZERO);
					// Add a message to the list
					tch.getMessageList().add(new MessageDto(0, "NDB is not being considered because crew call time is missing or invalid for the day " + crewTimecardDay.getGridDate()));
				}
			}
		}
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

				if (tcd.getLocationCode() != null && tcd.getLocationCode().equals(HOMESTATE) && tch.getHomeStateProjectLocationId() != null && tcd.getLocationId() != null) {
					tcd.setLocationId(tch.getHomeStateLocationId());
					tcd.setProjectLocationId(tch.getHomeStateProjectLocationId());
				}

				if ("DISTANT".equalsIgnoreCase(crewTimeCardHtgDetails.getWeekType())) {
					if (tch.getDistantGuaranteeHours().compareTo(BigDecimal.ZERO) > 0) {
						tcd.setGuaranteeHours(tch.getDistantGuaranteeHours());
					} else {
						tcd.setGuaranteeHours(tch.getGuaranteeHours());
					}

					if (tch.getDistantHourlyPayRate().compareTo(BigDecimal.ZERO) > 0) {
						tcd.setHourlyPayRate(tch.getDistantHourlyPayRate());
					} else {
						tcd.setHourlyPayRate(tch.getHourlyPayRate());
					}
				}
			}

			// TODO: Check logic @ line #10009

		} else {
			crewTimeCardHtgDetails.setWeekType(EMPTY_STRING);
		}


		// Reset time card day if contract has setup for Sunday is Day 7
		if (crewTimeCardHtgDetails.getIsSundayDay7() == 1) {
			resetDayNum(timecardDayList);
		}


		if (tch.getIsPayPremiumOt() == 1 && tch.getPayPremiumOtType() == 0 && tch.getPayPremiumOTBasedOn().compareTo(BigDecimal.ZERO) > 0) {
			tch.setHourlyOTRate(tch.getNegotiationRate().divide(tch.getPayPremiumOTBasedOn(), 6, RoundingMode.HALF_UP));

			// set hourly rate for each day

			// TODO: check functionality @ line #10104
		} else if (crewTimeCardHtgDetails.getIsScaleOtIndicator() == 0) {
			tch.setHourlyOTRate(BigDecimal.ZERO);
		}

		if ("COMMERCIAL".equalsIgnoreCase(tch.getClientType())) {
			crewTimeCardHtgDetails.setIsCommercialCard(1);
		} else {
			crewTimeCardHtgDetails.setIsCommercialCard(0);
		}

		// Force premium pay based on contract setup
		if (crewTimeCardHtgDetails.getIsForcePremOtBasedOn10() == 1) {
			tch.setIsPayPremiumOt(1);
		}

		if (tch.getIsPayPremiumOt() == 1 && tch.getGuaranteeHours().compareTo(new BigDecimal("12")) <= 0 && !tch.getRateUnit().equals("W")) {
			// Load premium OT multipliers

			int otPremiumBasedOn = 10;

			if (crewTimeCardHtgDetails.getIsForcePremOtBasedOn10() == 0 && tch.getGuaranteeHours().compareTo(new BigDecimal("10")) > 0) {
				otPremiumBasedOn = 12;
			}

			crewTimeCardHtgDetails.setOtPremiumMultiplierList(htgCalculationDao.getOtPremiumMultipliers(tch.getClientId(), otPremiumBasedOn));
		}

		for (CrewTimecardDayDto tcd : timecardDayList) {
			if (crewTimeCardHtgDetails.getIsExemptIndicator() == 0 &&
					crewTimeCardHtgDetails.getIsOnCallIndicator() == 0 &&
					StringUtils.isNotBlank(tcd.getWorkStatus()) &&
					tcd.getWorkStatus().equalsIgnoreCase("WORK") &&
					tcd.getTimeIn().compareTo(BigDecimal.ZERO)==0 &&
					tcd.getTimeOut().compareTo(BigDecimal.ZERO)== 0)
			{
				tch.setIsCalcError(1);
				tch.getMessageList().add(new MessageDto(0, "PLEASE ENTER IN/OUT TIMES FOR NON EXEMPT EMPLOYEES"));
				return crewTimeCardHtgDetails;
			}
		}

		if (crewTimeCardHtgDetails.getIsExemptIndicator() == 1) {
			timecardComputeService.processExemptTimecard(tch, crewTimeCardHtgDetails);
		} else {
			timecardComputeService.processNonExemptTimecard(tch, crewTimeCardHtgDetails);
		}
		return crewTimeCardHtgDetails;
	}

	@Override
	public CrewTimeCardHtgDetails assignContractAndScheduleInformation(CrewTimeCardHtgDetails crewTimeCardHtgDetails, CrewTimecardHeaderDto tch) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			String firstWorkDate = null;
			Contract contract = new Contract();
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("projectId", tch.getProjectId());
			params.put("clientId", tch.getClientId());
			params.put("locationId", tch.getLocationId());
			params.put("unionLocalId", tch.getUnionLocalId());
			params.put("scheduleOccCode", tch.getOccupationCode());
			params.put("contractType", tch.getContractType());
			params.put("hireLocationId", tch.getHireLocationId());
			params.put("unionId", tch.getUnionId());

			if (tch.getMessageList() == null) {
				tch.setMessageList(new ArrayList<MessageDto>());
			}
			// Get ContractIds

			List<Integer> contractIds = null;

			if (("COMMERCIAL".equalsIgnoreCase(tch.getClientType()) || "EXTRAS".equalsIgnoreCase(tch.getBatchType())) && tch.getIsEtcTimecard() == 0) {

				if (tch.getHireLocationId() != null && tch.getHireLocationId() != 0) {
					contractIds = htgCalculationDao.getUniqueContractIdByHireLocations(params);
				} else {
					contractIds = htgCalculationDao.getUniqueContractId(params);
				}

				if ((contractIds == null || contractIds.isEmpty()) && "EXTRAS".equalsIgnoreCase(tch.getBatchType()) && (tch.getProjectEmployeeId()!=null && tch.getProjectEmployeeId() > 0)) {
					contractIds = htgCalculationDao.getUniqueFeatureContractId(tch.getProjectEmployeeId());
				}
			} else {
				contractIds = htgCalculationDao.getUniqueFeatureContractId(tch.getProjectEmployeeId());
			}

			if (contractIds == null || contractIds.isEmpty()) {
				// No Contract Found
				tch.setIsSucces(0);
				tch.getMessageList().add(new MessageDto(1, "Error - No Active Contract Found, check the Work / Hire Location / Union Id / Job combination or contact System Support - Compute cancelled."));
				return crewTimeCardHtgDetails;
			} else if (contractIds.size() > 1) {
				//	More than one contract found; check for hire location
				tch.setIsRequiredHireLocation(1);
				if (tch.getHireLocationId() == null || tch.getHireLocationId() == 0) {
					// Throw error message as hire location is required.
					tch.setIsSucces(0);
					tch.getMessageList().add(new MessageDto(0, "Error - Please verify the Work Location, Union and Job Title, then enter a Hire Location in the field provided and press the 'Compute and Save' button."));
					return crewTimeCardHtgDetails;
				}
				params.put("hireLocationId", tch.getHireLocationId());
				contractIds = htgCalculationDao.getUniqueContractIdByHireLocations(params);


				if (contractIds == null || contractIds.isEmpty()) {
					// No Contract Found with hire location
					tch.setIsSucces(0);
					tch.getMessageList().add(new MessageDto(0, "Error - More than 1 Contract found for selected Union/Job, contact System Support - Compute cancelled."));
					return crewTimeCardHtgDetails;
				} else if (contractIds.size() > 1) {
					// More than one contract found for same hire location
					contract = getEntityById(Contract.class, contractIds.get(0));
					tch.setIsSucces(0);
					tch.getMessageList().add(new MessageDto(0, "Error - More than 1 Contract found (" + contract.getContractName() + ") for selected Union/Job, check the Work / Hire Location / Union Id / Job combination - Compute cancelled."));
					return crewTimeCardHtgDetails;
				}
			}
			//
			tch.setIsSucces(1);

			params.put("contractId", contractIds.get(0));
			for (CrewTimecardDayDto tcd : tch.getTimecardDayList()) {
				if (StringUtils.isNotBlank(tcd.getWorkStatus())) {
					firstWorkDate = tcd.getGridDate();
					break;
				}

			}
			params.put("firstWorkDate", firstWorkDate);
			List<CrewTimeCardHtgDetails> contractInfoList = htgCalculationDao.getContractInformation(params);

			if (contractInfoList == null || contractInfoList.isEmpty()) {
				tch.setIsSucces(0);
				tch.getMessageList().add(new MessageDto(0, "Error - No Active Contract Found, check the Work / Hire Location / Union Id / Job combination or contact System Support - Compute cancelled."));
				return crewTimeCardHtgDetails;
			}

			if(contractInfoList!=null) {
				if (contractInfoList.size() > 1) {
					// This happens for Feature clients, get contract information by loading project employee's schedule Id
					params.put("projectEmployeeId", tch.getProjectEmployeeId());
					crewTimeCardHtgDetails = htgCalculationDao.getFeatureContractInformation(params);
					if (crewTimeCardHtgDetails == null) {
						throw new Exception("Error - No Active Contract Found, check the Work / Hire Location / Union Id / Job combination or contact System Support - Compute cancelled.");
					}
				} else {
					crewTimeCardHtgDetails = contractInfoList.get(0);
				}
			}
			if (crewTimeCardHtgDetails != null) {
				if (crewTimeCardHtgDetails.getScheduleId() == 0 || crewTimeCardHtgDetails.getUnionLocalId() == 0 || crewTimeCardHtgDetails.getScheduleOccupationId() == 0 || crewTimeCardHtgDetails.getUnionContractId() == 0) {
					tch.setIsSucces(0);
					tch.getMessageList().add(new MessageDto(0, "Error - No Active Contract Found, check the Work / Hire Location / Union Id / Job combination or contact System Support - Compute cancelled."));
					return crewTimeCardHtgDetails;
				}
				if (tch != null) {
					tch.setUnionLocalId(CommonUtil.nullCheck(crewTimeCardHtgDetails.getUnionLocalId()));
					tch.setContractId(contractIds.get(0));
					tch.setScheduleId(CommonUtil.nullCheck(crewTimeCardHtgDetails.getScheduleId()));
					tch.setContractUnionScheduleOccupationId(CommonUtil.nullCheck(crewTimeCardHtgDetails.getScheduleOccupationId()));
					tch.setContractUnionId(CommonUtil.nullCheck(crewTimeCardHtgDetails.getUnionContractId()));
				}
			}


			if (crewTimeCardHtgDetails.getHourlyScaleOtRate() != null && crewTimeCardHtgDetails.getHourlyScaleOtRate().compareTo(BigDecimal.ZERO) > 0) {
				tch.setScaleOtRate(crewTimeCardHtgDetails.getHourlyScaleOtRate());
				if (tch.getTimecardHeaderId() == null || tch.getTimecardHeaderId() < 1) {
					tch.setHourlyOTRate(crewTimeCardHtgDetails.getHourlyScaleOtRate());
				} else if (tch.getHourlyOTRate().compareTo(BigDecimal.ZERO) == 0) {
					tch.setHourlyOTRate(crewTimeCardHtgDetails.getHourlyScaleOtRate());
				}
			} else {
				tch.setScaleOtRate(BigDecimal.ZERO);
			}
			tch.setDistantHourlyOtRate(crewTimeCardHtgDetails.getDistantScheduleScaleOtRate());
			tch.setIsContractAtScale(crewTimeCardHtgDetails.getIsAtScale());
			tch.setHourlyScaleRate(crewTimeCardHtgDetails.getHourlyScaleRate());
			tch.setScaleRate(crewTimeCardHtgDetails.getScaleRate());
			tch.setIsNdbAllowed(crewTimeCardHtgDetails.getIsNdbAllowed());
			tch.setIsOnCallIndicator(crewTimeCardHtgDetails.getIsOnCallIndicator());

			tch.setProdFee(crewTimeCardHtgDetails.getProdFee());
			tch.setDistantProdFee(crewTimeCardHtgDetails.getDistantProdFee());

			if (tch.getTimecardType() == null || !tch.getTimecardType().equals("1DSAG")) {
				tch.setTimecardType(crewTimeCardHtgDetails.getTimecardType());
				tch.setTimecardTypeId(crewTimeCardHtgDetails.getTimecardTypeId());
			}

			tch.setIsScaleOT(crewTimeCardHtgDetails.getIsScaleOtIndicator());
			if (tch.getRateUnit() != null && tch.getRateUnit().equalsIgnoreCase("H")) {
				if (Integer.valueOf(crewTimeCardHtgDetails.getIsDisAllowPayHourly()) != null && crewTimeCardHtgDetails.getIsDisAllowPayHourly() == 1) {
					tch.setIsSucces(0);
					tch.getMessageList().add(new MessageDto(0, "Error - Hourly Rate Unit not allowed for this Contract/Schedule - Compute cancelled."));
					return crewTimeCardHtgDetails;
				} else {
					if ((Integer.valueOf(crewTimeCardHtgDetails.getIsDisAllowPayHourlyGuarantee()) != null && crewTimeCardHtgDetails.getIsDisAllowPayHourlyGuarantee() == 1)
							&& (tch.getGuaranteeHours().compareTo(BigDecimal.ZERO) > 0)) {
						tch.setIsSucces(0);
						tch.getMessageList().add(new MessageDto(0, "Error - Guaranteed Hours not allowed with an Hourly Rate Unit for this Contract/Schedule - Compute cancelled."));
						return crewTimeCardHtgDetails;
					}
				}
			} else {
				if (tch.getRateUnit() != null && tch.getRateUnit().equalsIgnoreCase("D")) {
					if (Integer.valueOf(crewTimeCardHtgDetails.getIsDisAllowPayDaily()) != null && crewTimeCardHtgDetails.getIsDisAllowPayDaily() == 1) {
						tch.setIsSucces(0);
						tch.getMessageList().add(new MessageDto(0, "Error - Daily Rate Unit not allowed for this Contract/Schedule - Compute cancelled."));
						return crewTimeCardHtgDetails;
					}
				} else {
					if (Integer.valueOf(crewTimeCardHtgDetails.getIsDisAllowPayWeekly()) != null && crewTimeCardHtgDetails.getIsDisAllowPayWeekly() == 1) {
						tch.setIsSucces(0);
						tch.getMessageList().add(new MessageDto(0, "Error - Weekly Rate Unit not allowed for this Contract/Schedule - Compute cancelled."));
						return crewTimeCardHtgDetails;
					}
				}
			}

			String scaleRateWarning = "This contract has conditions for employees being paid at scale. Please be sure to adhere to these conditions or reach out to System Support if needed.";
			Boolean isScaleRateWarning = false;
			// Check for Day level occupations and validation
			if (tch.getTimecardDayList() != null && !tch.getTimecardDayList().isEmpty()) {
				for (CrewTimecardDayDto tcd : tch.getTimecardDayList()) {
					if (StringUtils.isNotBlank(tcd.getWorkStatus())) {
						tcd.setContractId(contractIds.get(0));
						tcd.setDistantProdFee(tch.getDistantProdFee());
						tcd.setProdFee(tch.getProdFee());

						if (tcd.getLocationCode() != null && tcd.getLocationCode().equals(HOMESTATE) && tch.getHomeStateProjectLocationId() != null && tcd.getLocationId() != null) {
							tcd.setLocationId(tch.getHomeStateLocationId());
							tcd.setProjectLocationId(tch.getHomeStateProjectLocationId());
						}
						// check for the occupation - contract information and validate against the header contract. get the occupation level scale rates.

						if (tcd.getLocationId() != null && tcd.getLocationId() > 0) {
							params.put("locationId", tcd.getLocationId());
						} else {
							params.put("locationId", tch.getLocationId());
						}

						if (StringUtils.isNotBlank(tcd.getOccupationCode())) {
							params.put("scheduleOccCode", tcd.getOccupationCode());
						} else {
							params.put("scheduleOccCode", tch.getOccupationCode());
						}
						tcd.setHourlyOtRate(tcd.getScaleOtRate());
						params.put("scheduleId", crewTimeCardHtgDetails.getScheduleId());

						params.put("startOfWeek", tcd.getGridDate());
						HtgDayScheduleRate dayScheduleRate =  htgCalculationDao.getScaleRateInformation(params);

						if (dayScheduleRate == null) {
							tch.setIsSucces(0);
							tch.getMessageList().add(new MessageDto(0, "EFFECTIVE SCALE RATE NOT FOUND FOR CONTRACT - " + crewTimeCardHtgDetails.getContractName()
									+ ", UNION - " + (StringUtils.isBlank(tcd.getUnionId()) ? tch.getUnionId() : tcd.getUnionId()) + ", CONTRACT TYPE - " + tch.getContractType()
									+ ", OCC - " + (StringUtils.isBlank(tcd.getOccupationCode()) ? tch.getOccupationCode() : tcd.getOccupationCode())));
							return crewTimeCardHtgDetails;
						}

						if ("DISTANT".equalsIgnoreCase(tcd.getWorkZone())
								&& dayScheduleRate.getDistantScaleRate() != null && dayScheduleRate.getDistantScaleRate().compareTo(BigDecimal.ZERO) > 0) {
							tcd.setHourlyScaleRate(dayScheduleRate.getDistantScheduleScaleRate());
							tcd.setScaleOtRate(dayScheduleRate.getDistantScheduleScaleOtRate());
							tcd.setScaleRate(dayScheduleRate.getDistantScaleRate());
						} else {
							tcd.setHourlyScaleRate(dayScheduleRate.getHourlyScaleRate());
							tcd.setScaleOtRate(dayScheduleRate.getHourlyScaleOtRate());
							tcd.setScaleRate(dayScheduleRate.getScaleRate());

						}
						tcd.setDistantProdFee(dayScheduleRate.getDistantProdFee());
						tcd.setProdFee(dayScheduleRate.getProdFee());
						tcd.setContractUnionScheduleOccupationId(dayScheduleRate.getScheduleOccupationId());
						if (dayScheduleRate.getHourlyScaleOtRate().compareTo(BigDecimal.ZERO) > 0 && StringUtils.isNotBlank(tcd.getOccupationCode()) && tcd.getHourlyOtRate().compareTo(BigDecimal.ZERO) == 0) {
							tcd.setHourlyOtRate(dayScheduleRate.getHourlyScaleOtRate());
						} else if (!StringUtils.isNotBlank(tcd.getOccupationCode()) && tcd.getHourlyOtRate().compareTo(BigDecimal.ZERO) == 0) {
							tcd.setHourlyOtRate(tch.getHourlyOTRate());
						}
					}
				}
			}

		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "Catch Block", "Exception : " +ExceptionUtils.getStackTrace(e),null);
			throw e;
		}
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

			if (day < 7) {
				day++;
			} else {
				day = 1;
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

		if (crewTimecardDto.getTimecardDayList() != null && !crewTimecardDto.getTimecardDayList().isEmpty()) {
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

				// if (tcd.getWorked1xHours() == null) {
				tcd.setWorked1xHours(BigDecimal.ZERO);
				// }

				// if (tcd.getWorkedAllHours() == null) {
				tcd.setWorkedAllHours(BigDecimal.ZERO);
				// }

				// if (tcd.getPaid1xHours() == null) {
				tcd.setPaid1xHours(BigDecimal.ZERO);
				// }

				// if (tcd.getPaidAllHours() == null) {
				tcd.setPaidAllHours(BigDecimal.ZERO);
				// }

				if (tcd.getSickOrVacationHours() == null) {
					tcd.setSickOrVacationHours(BigDecimal.ZERO);
				}

				if (tcd.getScaleOtRate() == null) {
					tcd.setScaleOtRate(BigDecimal.ZERO);
				}

				// if (tcd.getMpAmount() == null) {
				tcd.setMpAmount(BigDecimal.ZERO);
				// }

				// if (tcd.getNpAmount() == null) {
				tcd.setNpAmount(BigDecimal.ZERO);
				// }

				// if (tcd.getNp1xAmount() == null) {
				tcd.setNp1xAmount(BigDecimal.ZERO);
				// }

				// Reset rule names

				tcd.setOtRuleName(EMPTY_STRING);
				tcd.setMpRuleName(EMPTY_STRING);
				tcd.setRvRuleName(EMPTY_STRING);
				tcd.setNpRuleName(EMPTY_STRING);
				tcd.setCodRuleName(EMPTY_STRING);
				tcd.setCdRuleName(EMPTY_STRING);

			}
		}
	}

	@Override
	public List<BatchDefaultDto> getBatchDefaultList(Long batchId, Integer occupationId) {
		logger.info("CrewTimecardServiceImpl -> getBatchDefaultList");

		List<BatchDefaultDto> batchDefaults = new ArrayList<BatchDefaultDto>();
		if (occupationId == null || occupationId < 1) {
			batchDefaults = crewTimecardDao.getBatchDefaultList(batchId);
		} else {
			// for Venue
			batchDefaults = crewTimecardDao.getBatchDefaultListForVenueClient(batchId, occupationId);
		}
		return batchDefaults;
	}

	@Override
	public List<HolidayDateDto> getHolidayDateList(String clientType, String timecardType,
												   Integer contractId, String unionId, String startOfWeek, String endOfWeek,
												   Long timecardHeaderId, Integer projectEmployeeId)
	{
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		logger.info("CrewTimecardServiceImpl -> getHolidayDateList");
		List<HolidayDateDto> holidayList = new ArrayList<HolidayDateDto>();
		try
		{
			if("COMMERCIAL".equalsIgnoreCase(clientType) || "1DSAG".equalsIgnoreCase(timecardType)) {
				holidayList = crewTimecardDao.getWorkWeeksHolidayListForContractUnion(contractId, unionId, startOfWeek, endOfWeek);
			} else {
				holidayList = crewTimecardDao.getWorkWeeksHolidayList(timecardHeaderId, projectEmployeeId, startOfWeek, endOfWeek);
			}
		} catch(Exception e){
			commonDao.saveAPILog(methodName, "Catch Block", "Exception : " +ExceptionUtils.getStackTrace(e),null);
			throw e;
		}
		return holidayList;
	}

	@Override
	public void unDeleteTimecards(Integer updateUser, String timecardHeaderId, String hourTimecardHeaderId) throws Exception {
		logger.info("CrewTimecardServiceImpl -> unDeleteTimecards");
		crewTimecardDao.unDeleteTimecards(updateUser, timecardHeaderId, hourTimecardHeaderId);
	}

	@Override
	public void automateSaveOrUpdateTimecard(Long payrollInputId, Long batchId, Integer userId) throws Exception{
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		/*
		 * List<List<?>> testTimecards = crewTimecardDao.getAutomateTimecards();
		 * List<ClientDto> clientLst = (List<ClientDto>) testTimecards.get(0);
		 * List<ProjectDto> projLst = (List<ProjectDto>) testTimecards.get(1);
		 */
		commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION", "CrewTimecardServiceImpl -> AutomateSaveOrUpdateTimecard : BatchId | "+batchId + "| PayrollInputId | "+ payrollInputId,userId.toString());
		//saveProjectEmployee(payrollInputId, userId);
		List<AutomateIngestionTimecardDto> automateTimecards =null;
		List<CrewTimecardHeaderDto> timecardsToCompute = new ArrayList<CrewTimecardHeaderDto>();
		Set<String> trackingIds = new HashSet<String>();
		List<AutomateIngestionTimecardDto> timecardList = null;
		CrewTimecardHeaderDto crewTimecardHeaderDto = new CrewTimecardHeaderDto();
		SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
		String strDate = sdf.format(Calendar.getInstance().getTime()).toString();


		try {
			automateTimecards = crewTimecardDao.getAutomateTimecards(payrollInputId, batchId, userId);
			commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION", "getAutomateTimecards size is : "+automateTimecards.size() + "for BatchId :"+ batchId,userId.toString());
		} catch (Exception ex) {
			throw ex;
		}
		for(AutomateIngestionTimecardDto tc : automateTimecards) {
			trackingIds.add(tc.getTimeCardTrackingId());
		}

		for(String trackingId : trackingIds) {

			commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION","processing timecards for tracking id - "+trackingId,userId.toString());
			timecardList = automateTimecards.stream().filter(e->trackingId.equals(e.getTimeCardTrackingId()))
					.collect(Collectors.toList());
			try {
				crewTimecardHeaderDto = getCrewTimecardDefaultsSettingBySsn(timecardList.get(0).getEorId(),
						timecardList.get(0).getClientId(), timecardList.get(0).getProjectId(), batchId, timecardList.get(0).getSsn(),
						timecardList.get(0).getEorEmployeeId(), timecardList.get(0).getTimecardHeaderId(), timecardList.get(0).getTimecardType());


				commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION","copying properties to timeCardHeader - "+crewTimecardHeaderDto.getTimecardHeaderId(),userId.toString());
				org.springframework.beans.BeanUtils.copyProperties(timecardList.get(0), crewTimecardHeaderDto, "timecardDayList");
				crewTimecardHeaderDto.setNotes("Timecard page number "+timecardList.get(0).getTcDocumentPageNumbers()+" in payroll file");
				crewTimecardHeaderDto.setCreatedOn(strDate);
				crewTimecardHeaderDto.setUpdateDatetime(strDate);
				//crewTimecardHeaderDto.setUnionLocalId(621);
				//crewTimecardHeaderDto.setUnionId("399");

				//fill timecard day list
				for(AutomateIngestionTimecardDto tc : timecardList) {
					for(CrewTimecardDayDto day : crewTimecardHeaderDto.getTimecardDayList()) {
						if(tc.getGridDate().equals(day.getGridDate())) {

							logger.info("copying properties to timeCardDay -"+day.getGridDate()+"|"+day.getTimecardDayId());

							commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION","copying properties to timeCardDay -"+day.getGridDate()+"|"+day.getTimecardDayId(),userId.toString());
							org.springframework.beans.BeanUtils.copyProperties(tc, day);
							day.setDistantProdFeeCap(tc.getDayDistantProdFeeCap());
							day.setLocationCode(tc.getDayLocationCode());
							day.setProdFeeCap(tc.getDayProdFeeCap());
							day.setWorkState(tc.getDayWorkState());
							day.setTk1Value(StringUtils.isNotEmpty(tc.getAICPCode()) ? tc.getAICPCode()
									: (StringUtils.isNotEmpty(tc.getGlCCode()) ? tc.getGlCCode() : ""));
							day.setWorkStatus("Work");
							day.setWorkStatusDescription("Work");
						}
					}
				}

				saveAutomateCrewTimecard(crewTimecardHeaderDto);
				//logger.info("call to saveOrUpdateCrewTimecard - "+crewTimecardHeaderDto.getTimecardHeaderId());
				//crewTimecardHeaderDto = saveOrUpdateCrewTimecard(crewTimecardHeaderDto);
			}catch (Exception e) {
				commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION","Exception in Class : "+ExceptionUtils.getStackTrace(e)+" : "+e.getMessage(),null);
				crewTimecardDao.updatePayrollInputErrored(payrollInputId, 1);
				sendEmail(e.toString()+"\nat\n"+e.getStackTrace()[0], crewTimecardHeaderDto.getTimecardHeaderId());
			}

			if(crewTimecardHeaderDto.getMessageList().size()>0) {
				for(MessageDto msg : crewTimecardHeaderDto.getMessageList()) {
					commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION","isError - "+msg.getIsError()+"|msg - "+msg.getMessage(),null);
				}
			}
		}
		commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION","updatePayrollInputProcessed : "+payrollInputId,null);
		crewTimecardDao.updatePayrollInputProcessed(payrollInputId, 1);
	}

	public void saveAutomateCrewTimecard(CrewTimecardHeaderDto crewTimecardDto) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION","CrewTimecardServiceImpl -> saveAutomateCrewTimecard : "+crewTimecardDto.getTimecardHeaderId(),null);
		TimecardHeader timecardHeader = new TimecardHeader();
		NoteDto noteDto = new NoteDto();
		noteDto.setNote(crewTimecardDto.getNotes());

		if (crewTimecardDto.getTimecardHeaderId() != null && crewTimecardDto.getTimecardHeaderId() > 0) {
			timecardHeader = getEntityById(TimecardHeader.class, crewTimecardDto.getTimecardHeaderId());
		}

		BeanUtils.copyProperties(timecardHeader, crewTimecardDto);
		timecardHeader.setPayRate(crewTimecardDto.getNegotiationRate());
		timecardHeader.setRateUnit(crewTimecardDto.getRateUnit());
		timecardHeader.setOccupationId(crewTimecardDto.getOccupationId());
		timecardHeader.setCalcError(crewTimecardDto.getIsCalcError());

		if (crewTimecardDto.getTimecardHeaderId() == null || crewTimecardDto.getTimecardHeaderId() == 0) {
			timecardHeader.setTimecardHeaderId(null);
		}
		if (crewTimecardDto.getHireLocationId() == null || crewTimecardDto.getHireLocationId() == 0) {
			timecardHeader.setHireLocationId(null);
		}
		if (timecardHeader.getClientProductionJobNumberId() == null || timecardHeader.getClientProductionJobNumberId() == 0) {
			timecardHeader.setClientProductionJobNumberId(null);
		}
		if (timecardHeader.getTimecardHeaderAdjustedFromId() == null || timecardHeader.getTimecardHeaderAdjustedFromId() == 0) {
			timecardHeader.setTimecardHeaderAdjustedFromId(null);
		}

		timecardHeader.setPriorPeriodWorkDays(crewTimecardDto.getDayOverride());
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
			Integer weekOfStartOfweek = cal.get(Calendar.WEEK_OF_YEAR); // Wk
			Integer yearOfStartOfweek = cal.get(Calendar.YEAR);
			Integer monthOfStartOfweek = cal.get(Calendar.MONTH) + 1;
			Integer dayOfStartOfweek = cal.get(Calendar.DAY_OF_MONTH);
			Integer quarterOfStartOfweek = ((monthOfStartOfweek - 1) / 3) + 1;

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
		commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION","copyProperties from 'crewTimecardDto' to 'timecardHeader'"+crewTimecardDto.getTimecardHeaderId(),null);
		BeanUtils.copyProperties(crewTimecardDto, timecardHeader);


		if (timecardHeader.getTimecardHeaderId() == null || timecardHeader.getTimecardHeaderId() == 0) {
			timecardHeader.setTimecardHeaderId(null);
		}
		if (timecardHeader.getClientProductionJobNumberId() == null || timecardHeader.getClientProductionJobNumberId() == 0) {
			timecardHeader.setClientProductionJobNumberId(null);
		}
		if (timecardHeader.getContractId() == null || timecardHeader.getContractId() == 0) {
			timecardHeader.setContractId(null);
		}
		if (timecardHeader.getLocationId() == null || timecardHeader.getLocationId() == 0) {
			timecardHeader.setLocationId(null);
		}
		if (timecardHeader.getOccupationId() == null || timecardHeader.getOccupationId() == 0) {
			timecardHeader.setOccupationId(null);
		}
		if (timecardHeader.getProjectEmployeeId() == null || timecardHeader.getProjectEmployeeId() == 0) {
			timecardHeader.setProjectEmployeeId(null);
		}
		if (timecardHeader.getProjectLocationId() == null || timecardHeader.getProjectLocationId() == 0) {
			timecardHeader.setProjectLocationId(null);
		}
		if (timecardHeader.getUnionLocalId() == null || timecardHeader.getUnionLocalId() == 0) {
			timecardHeader.setUnionLocalId(null);
		}
		if (timecardHeader.getBatchId() == null || timecardHeader.getBatchId() == 0) {
			timecardHeader.setBatchId(null);
		}
		if (timecardHeader.getEorEmployeeId() == null || timecardHeader.getEorEmployeeId() == 0) {
			timecardHeader.setEorEmployeeId(null);
		}
		if (timecardHeader.getPrevTypeCardTypeId() == null || timecardHeader.getPrevTypeCardTypeId() == 0) {
			timecardHeader.setPrevTypeCardTypeId(null);
		}
		if (timecardHeader.getTimecardHeaderAdjustedFromId() == null || timecardHeader.getTimecardHeaderAdjustedFromId() == 0) {
			timecardHeader.setTimecardHeaderAdjustedFromId(null);
		}
		if (timecardHeader.getTimecardTypeId() == null || timecardHeader.getTimecardTypeId() == 0) {
			timecardHeader.setTimecardTypeId(null);
		}
		timecardHeader.setCreateDatetime(new Date());

		if (crewTimecardDto.getLocationCode() != null) {
			if (crewTimecardDto.getLocationCode() != null && crewTimecardDto.getLocationCode().equals(HOMESTATE) && crewTimecardDto.getHomeStateLocationId() != null) {
				timecardHeader.setLocationId(crewTimecardDto.getHomeStateLocationId());
				timecardHeader.setProjectLocationId(crewTimecardDto.getHomeStateProjectLocationId());
			}
		}
		timecardHeader.setCalcError(crewTimecardDto.getIsCalcError());
		commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION","Entering into saveOrUpdateTimecardHeader : "+crewTimecardDto.getTimecardHeaderId(),null);
		timecardHeader = timecardDao.saveOrUpdateTimecardHeader(timecardHeader);

		crewTimecardDto.setOccupationId(timecardHeader.getOccupationId());

		for (CrewTimecardDayDto timecardDayDto : crewTimecardDto.getTimecardDayList()) {

			if (StringUtils.isNotBlank(timecardDayDto.getWorkStatus())) {
				TimecardDay timecardDay = new TimecardDay();

				if (timecardDayDto.getTimecardDayId() != null && timecardDayDto.getTimecardDayId() > 0) {
					// Load stored time card header
					timecardDay = getEntityById(TimecardDay.class, timecardDayDto.getTimecardDayId());
				}

				timecardDayDto.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
				//Null check for TimecardDay
				timecardDay.setIsWalkingMeal1(CommonUtil.nullCheck(timecardDay.getIsWalkingMeal1()));
				timecardDay.setIsWaiveMp1(CommonUtil.nullCheck(timecardDay.getIsWaiveMp1()));
				timecardDay.setIsWaiveMp2(CommonUtil.nullCheck(timecardDay.getIsWaiveMp2()));
				timecardDay.setIsApplyGracePeriod1(CommonUtil.nullCheck(timecardDay.getIsApplyGracePeriod1()));
				timecardDay.setIsApplyGracePeriod2(CommonUtil.nullCheck(timecardDay.getIsApplyGracePeriod2()));
				timecardDay.setIsWork(CommonUtil.nullCheck(timecardDay.getIsWork()));
				timecardDay.setIsProduction(CommonUtil.nullCheck(timecardDay.getIsProduction()));
				timecardDay.setIsIdle(CommonUtil.nullCheck(timecardDay.getIsIdle()));
				timecardDay.setIsHoliday(CommonUtil.nullCheck(timecardDay.getIsHoliday()));
				timecardDay.setIsTravel(CommonUtil.nullCheck(timecardDay.getIsTravel()));
				timecardDay.setIsNdb(CommonUtil.nullCheck(timecardDay.getIsNdb()));
				timecardDay.setIsHalfDay(CommonUtil.nullCheck(timecardDay.getIsHalfDay()));
				timecardDay.setIsWalkingMeal2(CommonUtil.nullCheck(timecardDay.getIsWalkingMeal2()));
				timecardDay.setIsWet(CommonUtil.nullCheck(timecardDay.getIsWet()));
				timecardDay.setIsSmoke(CommonUtil.nullCheck(timecardDay.getIsSmoke()));
				timecardDay.setIsDust(CommonUtil.nullCheck(timecardDay.getIsDust()));
				timecardDay.setIsSnow(CommonUtil.nullCheck(timecardDay.getIsSnow()));
				timecardDay.setIsWig(CommonUtil.nullCheck(timecardDay.getIsWig()));
				timecardDay.setIsMakeup(CommonUtil.nullCheck(timecardDay.getIsMakeup()));
				timecardDay.setIsAdditionalSpot(CommonUtil.nullCheck(timecardDay.getIsAdditionalSpot()));
				timecardDay.setIsPhotoDouble(CommonUtil.nullCheck(timecardDay.getIsPhotoDouble()));
				timecardDay.setIsIntegration(CommonUtil.nullCheck(timecardDay.getIsIntegration()));
				timecardDay.setIsForeignUse(CommonUtil.nullCheck(timecardDay.getIsForeignUse()));
				timecardDay.setIsDayEndedInGold(CommonUtil.nullCheck(timecardDay.getIsDayEndedInGold()));
				timecardDay.setIsCalcProdFee(CommonUtil.nullCheck(timecardDay.getIsCalcProdFee()));
				timecardDay.setIsWorkTotalIncludeTravel(CommonUtil.nullCheck(timecardDay.getIsWorkTotalIncludeTravel()));
				timecardDay.setIsTruckLoadingBump(CommonUtil.nullCheck(timecardDay.getIsTruckLoadingBump()));
				timecardDay.setIsVenueMealPaid(CommonUtil.nullCheck(timecardDay.getIsVenueMealPaid()));
				timecardDay.setIsHourcardDay(CommonUtil.nullCheck(timecardDay.getIsHourcardDay()));
				timecardDay.setIsDisallowInOutTimes(CommonUtil.nullCheck(timecardDay.getIsDisallowInOutTimes()));
				commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION","copyProperties from 'timecardDay' to 'timecardDayDto'",null);
				org.springframework.beans.BeanUtils.copyProperties(timecardDay, timecardDayDto);

				if (CommonUtil.nullCheck(timecardDayDto.getLocationId()) == 0) {
					timecardDay.setLocationId(null);
					timecardDay.setProjectLocationId(null);
				} else if (timecardDayDto.getProjectLocationId() == crewTimecardDto.getProjectLocationId()) {
					timecardDay.setLocationId(null);
					timecardDay.setProjectLocationId(null);
				}
				timecardDay.setIsNdb(timecardDayDto.getIsNdb() == 0 ? 0 : 1);
				if (crewTimecardDto.getIsNdbAllowed() == 0) {
					timecardDay.setNdbTimeIn(BigDecimal.ZERO);
					timecardDay.setNdbTimeOut(BigDecimal.ZERO);
					timecardDay.setIsNdb(0);
				}
				if (CommonUtil.nullCheck(timecardDayDto.getContractUnionScheduleOccupationId()) == 0 || timecardDayDto.getContractUnionScheduleOccupationId() == crewTimecardDto.getContractUnionScheduleOccupationId()) {
					timecardDay.setContractUnionScheduleOccupationId(null);
					timecardDay.setOccupationId(null);
					if (timecardDayDto.getHourlyOtRate().compareTo(BigDecimal.ZERO) > 0) {
						timecardDay.setHourlyOTRate(timecardDayDto.getHourlyOtRate());
					}
				} else {
					timecardDay.setContractUnionScheduleOccupationId(timecardDayDto.getContractUnionScheduleOccupationId());

					if (CommonUtil.nullCheck(timecardDayDto.getOccupationId()) == 0) {
						timecardDay.setOccupationId(null);
					} else {
						timecardDay.setOccupationId(timecardDayDto.getOccupationId());
						timecardDay.setHourlyOTRate(timecardDayDto.getHourlyOtRate());
					}
				}

				timecardDay.setGridIndex(timecardDayDto.getGridIndex());
				timecardDay.setGridDayOfWeek(timecardDayDto.getGridDayNumber());
				timecardDay.setGridWorkDayNumber(timecardDayDto.getGridConsecutiveDay());

				timecardDay.setWorkStatus(timecardDayDto.getWorkStatusDescription());

				timecardDay.setUpdateUser(timecardHeader.getUpdateUser());
				timecardDay.setUpdateDatetime(Calendar.getInstance().getTime());

				if (CommonUtil.nullCheck(timecardDayDto.getTimecardDayId()) == 0) {
					timecardDay.setTimecardDayId(null);
				} else {
					timecardDay.setTimecardDayId(timecardDayDto.getTimecardDayId());
				}

				if (StringUtils.isBlank(timecardDay.getTk1Value())) {
					timecardDay.setTk1Value(null);
				}
				if (StringUtils.isBlank(timecardDay.getTk2Value())) {
					timecardDay.setTk2Value(null);
				}
				if (StringUtils.isBlank(timecardDay.getTk3Value())) {
					timecardDay.setTk3Value(null);
				}
				if (StringUtils.isBlank(timecardDay.getTk4Value())) {
					timecardDay.setTk4Value(null);
				}
				if (StringUtils.isBlank(timecardDay.getTk5Value())) {
					timecardDay.setTk5Value(null);
				}
				if (StringUtils.isBlank(timecardDay.getTk6Value())) {
					timecardDay.setTk6Value(null);
				}
				if (StringUtils.isBlank(timecardDay.getTk7Value())) {
					timecardDay.setTk7Value(null);
				}
				if (StringUtils.isBlank(timecardDay.getTk8Value())) {
					timecardDay.setTk8Value(null);
				}
				if (StringUtils.isBlank(timecardDay.getTk9Value())) {
					timecardDay.setTk9Value(null);
				}
				if (StringUtils.isBlank(timecardDay.getTk10Value())) {
					timecardDay.setTk10Value(null);
				}
				if(timecardDay.getPayRate()==null) {
					timecardDay.setPayRate(BigDecimal.ZERO);
				}

				timecardDay.setDeleted(timecardDayDto.getDeleted());

				if (!crewTimecardDto.getRateUnit().equals("W")) {
					if (crewTimecardDto.getNegotiationRate().compareTo(timecardDay.getPayRate()) == 0) {
						timecardDay.setPayRate(BigDecimal.ZERO);
					}
				}

				if (CommonUtil.nullCheck(timecardDay.getClientProductionJobNumberId()) == 0) {
					timecardDay.setClientProductionJobNumberId(null);
				}
				timecardDay.setActualUnPaidTravelHours(timecardDayDto.getActualUnPaidTravelHours());

				if (CommonUtil.nullCheck(timecardDay.getProjectLocationId()) == 0) {
					timecardDay.setProjectLocationId(null);
				}
				if (CommonUtil.nullCheck(timecardDay.getContractUnionScheduleOccupationId()) == 0) {
					timecardDay.setContractUnionScheduleOccupationId(null);
				}

				if (timecardDayDto.getLocationCode() != null && timecardDayDto.getLocationCode().equals(HOMESTATE) && crewTimecardDto.getHomeStateLocationId() != null && timecardDay.getLocationId() != null) {
					timecardDay.setLocationId(crewTimecardDto.getHomeStateLocationId());
					timecardDay.setProjectLocationId(crewTimecardDto.getHomeStateProjectLocationId());
				}
				commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION","Entering into 'saveOrUpdateTimecardDay'",null);
				timecardDay = hourTimecardDao.saveOrUpdateTimecardDay(timecardDay);
			}
		}

		// insert notes
		if (StringUtils.isNotBlank(crewTimecardDto.getNotes()) || (crewTimecardDto.getTextId() != null && crewTimecardDto.getTextId() > 0)) {
			noteDto.setDeleted(CommonUtil.nullCheck(noteDto.getDeleted()));
			noteDto.setUpdateCount(CommonUtil.nullCheck(noteDto.getUpdateCount()));
			noteDto.setUpdateUser(CommonUtil.nullCheck(noteDto.getUpdateUser()));
			org.springframework.beans.BeanUtils.copyProperties(noteDto, crewTimecardDto);
			Note note = new Note();
			note.setDeleted(noteDto.getDeleted());
			note.setNote(noteDto.getNote());
			note.setParentKey(crewTimecardDto.getTimecardHeaderId());
			note.setUpdateCount(timecardHeader.getUpdateCount());
			note.setUpdateUser(crewTimecardDto.getUpdateUser());
			note.setDeleted(timecardHeader.getDeleted());
			note.setUpdateDatetime(new Date());

			if (CommonUtil.nullCheck(note.getTextId()) < 1) {
				note.setTextId(null);
				note.setUpdateCount(0);
			} else {
				note.setUpdateCount(noteDto.getUpdateCount() + 1);
			}
			note.setUpdateDatetime(new Date());
			note.setParentTable("TCH");
			commonDao.saveAPILog(methodName, "AUTOMATION TIMECARD CREATION","Entering into 'saveOrUpdateTimecardNotes'",null);
			hourTimecardDao.saveOrUpdateTimecardNotes(note);
		}
	}

	public void sendEmail(String message, Long timecardId) {
		String toAddresses = environment.getProperty("CAPSPAY_DEV_EMAIL");
		String ccAddresses = EMPTY_STRING;
		StringBuilder msg = new StringBuilder();
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String serverEnvironment = resource.getString("serverEnvironment");
		String environmentName = "";
		if (!"PROD".equals(serverEnvironment)) {
			environmentName = " in "+serverEnvironment;
		}
		String subject = "Timecard creation automation process"+ " Errored  in "+environmentName;
		msg.append("Hi,\n\nTimecard with header ID: " ).append(timecardId).append(", errored in ").append("automated TC creation process for below error." ).append("\n" );
		msg.append(message).append(" \n");
		msg.append("\n\nThanks\nCapsPay Team");
		emailService.sendEmail(toAddresses, ccAddresses, subject, msg.toString());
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

	@Override
	public String saveModifiedTkValues(String timecardTK) {
		logger.info("CrewTimecardService -> saveModifiedTkValues");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		String currentTkJson = timecardTK;
		ObjectMapper mapper = new ObjectMapper();
		String previousTkJson = null;
		Integer fieldChanged  = null;
		try {

			TimecardTrackingKeysDto timecardTrackingKeys = mapper.readValue(timecardTK, TimecardTrackingKeysDto.class);

			List<ModifiedTimecardTrackingKeysDto> trackingKeys = crewTimecardDao.getTimecardTrackingKeys(timecardTrackingKeys.getTimecardHeaderId(), "Timecard");
			if(trackingKeys != null) {
				previousTkJson = mapper.writeValueAsString(trackingKeys);
			}

			if(crewTimecardDao.getTimecardModifiedTkId(timecardTrackingKeys.getTimecardHeaderId(),"Timecard") != null){
				fieldChanged = crewTimecardDao.updateTimecardModifiedTk(timecardTrackingKeys.getTimecardHeaderId(), currentTkJson, previousTkJson, timecardTrackingKeys.getUserId(), "Timecard");
			} else {
				fieldChanged = crewTimecardDao.insertTimecardModifiedTk(timecardTrackingKeys.getTimecardHeaderId(), currentTkJson, previousTkJson, timecardTrackingKeys.getUserId(), "Timecard");
			}
			if(fieldChanged == 1) {
				crewTimecardDao.updateTrackingKeys(timecardTrackingKeys.getTimecardHeaderId());
			}else {
				return "Fail";
			}

			return "Success";
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "Catch Block", "Exception : " +ExceptionUtils.getStackTrace(e),null);
			return "Fail";
		}

	}

	@Override
	public String sendCOIErrorEmail(Integer clientId, Long batchId, String amCustomerNumber, Long timecardHeaderId) {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "COI Warning Email", "Sending Mails STARTS",null);
		String emailStatus = "";

		try {
			String toAddress = environment.getProperty("COI_EXPIRE_EMAIL");
			String ccAddress = crewTimecardDao.getMainCoordinator(batchId);//MAIN COORDINATOR (based on the office)
			String subject = "";
			ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
			String serverEnvironment = resource.getString("serverEnvironment");

			StringBuilder message = new StringBuilder();
			String environmentName = "";
			if (!"PROD".equals(serverEnvironment)) {
				environmentName = serverEnvironment + " - ";
			}
			subject = environmentName+"COI EXPIRED for "+amCustomerNumber+" and batch "+batchId;
			ClientCOIDetailsDto coiDet = crewTimecardDao.getDetailsForClientCOIExpired(timecardHeaderId, batchId, clientId);
			if (coiDet != null) {
				message.append("<b>Client Name	: </b>").append(coiDet.getClientName() + "</br></br>");
				message.append("<b>Project Name : </b>").append(coiDet.getProjectName() + "</br></br>");
				message.append("<b>Product Line : </b>").append(coiDet.getProductLine() + "</br></br>");
				message.append("<b>Org Type : </b>").append(coiDet.getClientOrgId() + "</br></br>");
				SimpleDateFormat formatter = new SimpleDateFormat("MM/dd/yyyy");
				String createdDateOn = formatter.format(coiDet.getCreatedOn());
				message.append("<b>Created On : </b>").append(createdDateOn + "</br></br>");
				message.append("<b>Last Crew Batch Invoice  Date : </b>").append(coiDet.getLastCrewInvoiceDate() + "</br></br>");
				message.append("<b>Batch Number : </b>").append(coiDet.getBatchId() + "</br></br>");
				message.append("<b>Batch Type : </b>").append(coiDet.getBatchType() + "</br></br>");
				message.append("<b>Batch Description : </b>").append(coiDet.getBatchDescription() + "</br></br>");
				message.append("<b>Work Dates (Batch Level) : </b>").append(coiDet.getWorkStartDate() + "</br></br>");
				message.append("<b>COI Dates : </b></br>").append("GL : " + coiDet.getGlExpirationDates() + "</br>");
				message.append("AUTO : " + coiDet.getAutoExpirationDates() + "</br>");
				message.append("UMBRELLA : " + coiDet.getUmbrellaExpirationDates() + "</br>");
				message.append("WC : " + coiDet.getWCompExpirationDates() + " </br>");
				message.append("</b>");
				message.append("</br><b>Policy Holder/Broker : </b>"+"</br>");
				message.append(coiDet.getPolicyHolderBroker() != null ? coiDet.getPolicyHolderBroker() : " " + "</br></br>");
				message.append("</br></br>");
				message.append("</br><b>Client Billing Contact : </b>"+"</br>");
				message.append(coiDet.getClientBillingContact() != null ? coiDet.getClientBillingContact() : " " + "</br></br>");
				message.append("</br>");
				message.append("</br>" + coiDet.getClientBillingContactEmail() != null ? coiDet.getClientBillingContactEmail() : " " + "</br></br>");
				message.append("</br></br>");
				message.append("</br><b>Client Protocols - Client Contact(s) : </b> "+ "</br>");
				message.append("</b></br>"+ coiDet.getClientProtocols() != null ? coiDet.getClientProtocols() : " " + "</br></br>");
				emailService.sendEmailInHTMLFormat(toAddress, ccAddress, subject, message.toString());
				emailStatus = " Email sent successfully";
				commonDao.saveAPILog(methodName, "COI Warning Email", emailStatus + " & Sending Mails ENDS", null);
				return emailStatus;
			} else {
				emailStatus = " Failed sending Email";
				commonDao.saveAPILog(methodName, "COI Warning Email", emailStatus + " & Sending Mails ENDS", null);
				return emailStatus;
			}
		} catch(Exception e){
			emailStatus =" Failed sending Email";
			commonDao.saveAPILog(methodName, "COI Warning Email", emailStatus +" for given reason:- "+ExceptionUtils.getStackTrace(e),null);
			return emailStatus;
		}
	}

	@Override
	public void crewcardCalculationWithPresumedSalary(Long timecardHeaderId) {
		crewTimecardDao.crewcardCalculationWithPresumedSalary(timecardHeaderId);
	}

	@Override
	public List<Map<String, Object>> saveOrUpdateCrewTimecardFromPayrollInput(TimecardCreationDto timecardCreationDto, Integer isUpdateRequest) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		List<ProcessTimecardDto> spResponse = new ArrayList<ProcessTimecardDto>();
		List<Map<String, Object>> validationResponses = new ArrayList<Map<String, Object>>();
		List<Map<String, Object>> responses = new ArrayList<Map<String, Object>>();
		List<Map<String, Object>> expenseResponses = new ArrayList<Map<String, Object>>();
		List<Map<String, Object>> timecardDayResponses = new ArrayList<Map<String, Object>>();
		List<Long> distinctTimecardHeaderIds = new ArrayList<Long>();
		StringBuilder errorMessages = new StringBuilder();
		StringBuilder warningMessages = new StringBuilder();

		//Validations for timecard Create & Update
		validationResponses = this.timecardValidations(timecardCreationDto,isUpdateRequest);
		if (validationResponses != null && !validationResponses.isEmpty() && validationResponses.size() > 0){
			if(validationResponses.get(0).get("reimbursmentDetails") != null || validationResponses.get(0).get("timecardDayDetails") != null ||
					validationResponses.get(0).get("message") == null || "".equals(validationResponses.get(0).get("message"))){
				validationResponses.get(0).put("message", isUpdateRequest == 1 ? "Updating Timecard Failed" : "creating Timecard Failed");
			}
			return validationResponses;
		}
		//Validation for Hire Location
		try {
			CrewTimecardHeaderDto tch = new CrewTimecardHeaderDto();
			if(!timecardCreationDto.getTcPayrollInput().getTimecards().isEmpty()){
				Map<String, Object> clientDetails = new HashMap<>();
				clientDetails = projectDao.getClientDetailsByProjectId(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getProjectId());
				String clientType=null;
				Integer clientId=null;
				if (clientDetails != null && clientDetails.size() > 0) {
					clientType = (String) clientDetails.get("clientType");
					clientId = (Integer) clientDetails.get("clientId");
				}
				String contractType = projectDao.getContractTypeByProjectId(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getProjectId());
				tch.setProjectId(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getProjectId());
				tch.setClientId(clientId);
				tch.setUnionId("".equals(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getUnion().getUnionId()) ? null : timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getUnion().getUnionId());
				tch.setContractType(contractType);
				tch.setClientType(clientType);
				tch.setOccupationCode(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getOccupation().getOccCode());
				tch.setProjectLocationId(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getProjectLocationId());
				tch.setUnionLocalId(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getUnion().getUnionLocalId());
				tch.setWorkStartDate(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getStartOfWeek());
				tch.setUpdateUser(timecardCreationDto.getUpdateUser());
				tch.setHireLocationId(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getHireLocationId());
				tch.setStartOfWeek(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getStartOfWeek());
				getContractAndScheduleInformation(tch, false);
				if (!tch.getMessageList().isEmpty()) {
					Map<String, Object> response = new LinkedHashMap<String, Object>();
					response.put("isSuccess", 0);
					response.put("headerItemId", timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getHeaderItemId());
					response.put("message", tch.getMessageList().get(0));
					responses.add(response);
					return responses;
				}
			}
		}
		catch (Exception e){
			commonDao.saveAPILog(methodName, "Exception Block","Exception occured in getting contract and schedule information"+ExceptionUtils.getStackTrace(e),timecardCreationDto.getUpdateUser()+"");
		}
		Long payrollInputId = timecardCreationDto.getPayrollInputId();
		Long batchId = timecardCreationDto.getBatchId();
		Integer updateUser = timecardCreationDto.getUpdateUser();

		if(isUpdateRequest==1){
			crewTimecardDao.deleteTimecardDetails(payrollInputId, batchId, updateUser);
		}
		try{
			spResponse = crewTimecardDao.saveOrUpdateCrewTimecardFromPayrollInput(payrollInputId, batchId, updateUser);
		}catch (Exception ex){
			timecardCreationDto.setSpExceptionErrors(ex.getMessage());
			throw new Exception("Exception occured in saving timecard");
		}
		distinctTimecardHeaderIds = spResponse.stream().map(o -> o.getTimecardHeaderId()).distinct().collect(Collectors.toList());

		for(Long tcId: distinctTimecardHeaderIds ) {
			Map<String, Object> response = new LinkedHashMap<String, Object>();
			spResponse.stream().filter(o -> o.getTimecardHeaderId().equals(tcId)).forEach(p -> {
				if ("Timecard Day".equalsIgnoreCase(p.getSourceTable())) {
					Map<String, Object> res = new HashMap<String, Object>();
					if(CommonUtil.nullCheck(p.getIsErrored()) !=1){
						res.put("lineItemId", p.getTimecardDayTrackingId());
						res.put("timecardDayId", p.getTimecardDayId());
						res.put("gridDate", p.getGridDate());
					}else{
						res.put("lineItemId", p.getTimecardDayTrackingId());
						res.put("message", p.getDefaultMsgs());
					}
					timecardDayResponses.add(res);
				}  else if ("Timecard Expenses".equalsIgnoreCase(p.getSourceTable())) {
					Map<String, Object> res1 = new HashMap<String, Object>();
					if (CommonUtil.nullCheck(p.getIsErrored()) != 1) {
						res1.put("expenseItemId", p.getExpenseTrackingId());
						res1.put("timecardExpenseId", p.getTimecardExpenseId());
						res1.put("expenseDate", p.getExpenseDate());
						res1.put("rentalDays", p.getRentalDays());

					}else{
						res1.put("expenseItemId", p.getExpenseTrackingId());
						res1.put("message", p.getDefaultMsgs());
					}
					expenseResponses.add(res1);
				}
			});
			response.put("isSuccess", 1);
			response.put("message", isUpdateRequest == 1 ? "Timecard updated successfully" : "Timecard created successfully");
			response.put("timecardHeaderId", tcId);
			response.put("headerItemId", spResponse.get(0).getTimecardTrackingId());
			response.put("timecardDayDetails", timecardDayResponses);
			response.put("reimbursmentDetails", expenseResponses);
			responses.add(response);
		}
		return responses;
	}

	@Override
	public List<Map<String, Object>>  timecardValidations(TimecardCreationDto timecardCreationDto, Integer isUpdateRequest) throws Exception {
		List<Map<String, Object>> validationResponses = new ArrayList<Map<String, Object>>();
		Map<String, Object> response = new LinkedHashMap<String, Object>();
		List<ProcessTimecardDto> spResponse = new ArrayList<ProcessTimecardDto>();
		List<Map<String, Object>> timecardHeaderResponses = new ArrayList<Map<String, Object>>();
		List<Map<String, Object>> expenseResponses = new ArrayList<Map<String, Object>>();
		List<Map<String, Object>> timecardDayResponses = new ArrayList<Map<String, Object>>();
		Map<String, Object> clientDetails = new HashMap<String, Object>();
		List<Long> distinctTimecardHeaderIds = new ArrayList<Long>();
		TcPayrollInputDto tcPayrollInput = timecardCreationDto.getTcPayrollInput();

		if ("".equals(CommonUtil.nullCheck(timecardCreationDto.getSource()))
				|| CommonUtil.nullCheck(timecardCreationDto.getBatchId()) == 0
				|| CommonUtil.nullCheck(timecardCreationDto.getUpdateUser()) == 0) {
			response.put("isSuccess", 0);
			response.put("headerItemId",tcPayrollInput.getTimecards().get(0).getHeaderItemId());
			response.put("message", "Invalid Parameter Request");
			validationResponses.add(response);
			return validationResponses;
		}

		if (userService.isExternalUser(timecardCreationDto.getUpdateUser(), null, tcPayrollInput.getTimecards().get(0).getProjectId()) != 1) {
			response.put("isSuccess", 0);
			response.put("headerItemId",tcPayrollInput.getTimecards().get(0).getHeaderItemId());
			response.put("message", "Invalid user");
			validationResponses.add(response);
			return validationResponses;
		}

		if (tcPayrollInput.getTimecards() == null || !(tcPayrollInput.getTimecards().size() > 0)) {
			response.put("isSuccess", 0);
			response.put("headerItemId",tcPayrollInput.getTimecards().get(0).getHeaderItemId());
			response.put("message", "Invalid Timecard");
			validationResponses.add(response);
			return validationResponses;
		} else if (isUpdateRequest == 1 && CommonUtil.nullCheck(tcPayrollInput.getTimecards().get(0).getTimecardHeaderId()) == 0) {
			response.put("isSuccess", 0);
			response.put("headerItemId",tcPayrollInput.getTimecards().get(0).getHeaderItemId());
			response.put("message", "Invalid Timecard Header details");
			validationResponses.add(response);
			return validationResponses;

		}

		Long payrollInputId = timecardCreationDto.getPayrollInputId();
		Long batchId = timecardCreationDto.getBatchId();
		Integer updateUser = timecardCreationDto.getUpdateUser();

		try{
			spResponse = crewTimecardDao.validateTimecardDetails(payrollInputId, batchId, updateUser);
		}catch (Exception ex){
			timecardCreationDto.setSpExceptionErrors(ex.getMessage());
			throw new Exception("Exception occured in validation");
		}
		if(spResponse != null && !spResponse.isEmpty() && spResponse.size()>0 && !("".equals(CommonUtil.nullCheck(spResponse.get(0).getSourceTable())))){
			Map<String, Object> response1 = new HashMap<String, Object>();
			spResponse.stream().forEach(p -> {
				if ("Timecard Day".equalsIgnoreCase(CommonUtil.nullCheck(p.getSourceTable()))) {
					Map<String, Object> res = new HashMap<String, Object>();
					if (CommonUtil.nullCheck(p.getIsValidationFailed()) == 1) {
						res.put("lineItemId", p.getTrackingId());
						res.put("gridDate", p.getGridDate());
						res.put("message", p.getDefaultMsgs());
					}
					timecardDayResponses.add(res);
				} else if ("Timecard Expenses".equalsIgnoreCase(CommonUtil.nullCheck(p.getSourceTable()))) {
					Map<String, Object> res1 = new HashMap<String, Object>();
					if (CommonUtil.nullCheck(p.getIsValidationFailed()) == 1) {
						res1.put("expenseItemId", p.getTrackingId());
						res1.put("expenseDate", p.getGridDate());
						res1.put("message", p.getDefaultMsgs());
					}
					expenseResponses.add(res1);
				} else {
					if (CommonUtil.nullCheck(p.getIsValidationFailed()) == 1) {
						response.put("message", p.getDefaultMsgs());
					}
					response.put("headerItemId", p.getTrackingId());
				}

			});
			response.put("isSuccess", 0);
			response.put("timecardDayDetails", timecardDayResponses.isEmpty() ? null : timecardDayResponses);
			response.put("reimbursmentDetails", expenseResponses.isEmpty() ? null : expenseResponses);
			validationResponses.add(response);
		}
		return validationResponses;
	}

	@Override
	public CrewTimeCardHtgDetails getContractAndScheduleInformation(CrewTimecardHeaderDto tch, Boolean isHireLocationRequest) throws Exception {
		CrewTimeCardHtgDetails crewTimeCardHtgDetails = new CrewTimeCardHtgDetails();
		List<ContractHireLocationDto> contractHireLocationList = new ArrayList<ContractHireLocationDto>();
		List<HireLocationComboDto> hireLocationList = new ArrayList<HireLocationComboDto>();
		String firstWorkDate = null;
		Contract contract = new Contract();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", tch.getProjectId());
		params.put("clientId", tch.getClientId());
		params.put("locationId", expenseDao.getLocationId(tch.getProjectLocationId()));
		params.put("unionLocalId", tch.getUnionLocalId());
		params.put("scheduleOccCode", tch.getOccupationCode());
		params.put("contractType", tch.getContractType());
		params.put("hireLocationId", tch.getHireLocationId());
		params.put("unionId", tch.getUnionId());

		if (tch.getMessageList() == null) {
			tch.setMessageList(new ArrayList<MessageDto>());
		}

		List<Integer> contractIds = null;

		if (("COMMERCIAL".equalsIgnoreCase(tch.getClientType()) || "EXTRAS".equalsIgnoreCase(tch.getBatchType())) && tch.getIsEtcTimecard() == 0) {

			if (tch.getHireLocationId() != null && tch.getHireLocationId() != 0) {
				tch.setIsRequiredHireLocation(1);
				contractIds = htgCalculationDao.getUniqueContractIdByHireLocations(params);
			} else {
				contractIds = htgCalculationDao.getUniqueContractId(params);
			}

			if ((contractIds == null || contractIds.isEmpty()) && "EXTRAS".equalsIgnoreCase(tch.getBatchType()) && tch.getProjectEmployeeId() > 0) {
				contractIds = htgCalculationDao.getUniqueFeatureContractId(tch.getProjectEmployeeId());
			}
		} else {
			contractIds = htgCalculationDao.getUniqueFeatureContractId(tch.getProjectEmployeeId());
		}

		if (contractIds == null || contractIds.isEmpty()) {
			// No Contract Found
			tch.setIsSucces(0);
			tch.getMessageList().add(new MessageDto(0, "Error - No Active Contract Found, check the Work / Hire Location / Union Id / Job combination"));
			return crewTimeCardHtgDetails;
		} else if (contractIds.size() > 1 || isHireLocationRequest) {
			//	More than one contract found; check for hire location
			tch.setIsRequiredHireLocation(1);
			if (tch.getHireLocationId() == null || tch.getHireLocationId() == 0) {
				StringBuilder ids = new StringBuilder();
				// Throw error message as hire location is required.
				tch.setIsSucces(0);
				tch.getMessageList().add(new MessageDto(0, "Error - Please verify the Work Location, Union and Job Title, then enter a Hire Location in the field provided."));
				for (int i = 0; i < contractIds.size(); i++) {
					ids.append(i == 0 ? contractIds.get(i) : ", " + contractIds.get(i));
				}
				contractHireLocationList = contractHireLocationDao.getContractHireLocationsByContractIds(ids.toString());
				for(ContractHireLocationDto contractHireLocation: contractHireLocationList){
					HireLocationComboDto hireLocation = new HireLocationComboDto();
					hireLocation.setHireLocationId(contractHireLocation.getHireLocationId());
					hireLocation.setHireLocationName(contractHireLocation.getHireLocationName());
					hireLocation.setHireLocationCode(contractHireLocation.getHireLocationCode());
					hireLocationList.add(hireLocation);
				}
				tch.setHireLocationList(hireLocationList);

				return crewTimeCardHtgDetails;
			}
			params.put("hireLocationId", tch.getHireLocationId());
			contractIds = htgCalculationDao.getUniqueContractIdByHireLocations(params);


			if (contractIds == null || contractIds.isEmpty()) {
				// No Contract Found with hire location
				tch.setIsSucces(0);
				tch.getMessageList().add(new MessageDto(0, "Error - No Contract found for selected Union/Job."));
				return crewTimeCardHtgDetails;
			} else if (contractIds.size() > 1) {
				// More than one contract found for same hire location
				contract = getEntityById(Contract.class, contractIds.get(0));
				tch.setIsSucces(0);
				tch.getMessageList().add(new MessageDto(0, "Error - More than 1 Contract found (" + contract.getContractName() + ") for selected Union/Job, check the Work / Hire Location / Union Id / Job combination."));
				return crewTimeCardHtgDetails;
			}
		}
		tch.setIsSucces(1);
		params.put("contractId", contractIds.get(0));
		try {
			if (tch.getWorkStartDate() != null) {
				DateFormat format = new SimpleDateFormat("yyyy-MM-dd");
				format.setLenient(false);
				format.parse(tch.getWorkStartDate());
				firstWorkDate = tch.getWorkStartDate();
			}
		} catch (Exception e) {
			tch.setIsSucces(0);
			tch.getMessageList().add(new MessageDto(0, "Error - Invalid Work Start Date. Please enter a valid date in the format YYYY-MM-DD."));
			return crewTimeCardHtgDetails;
		}

		params.put("firstWorkDate", firstWorkDate);

		List<CrewTimeCardHtgDetails> contractInfoList = htgCalculationDao.getContractInformation(params);

		if (contractInfoList == null || contractInfoList.isEmpty()) {
			tch.setIsSucces(0);
			tch.getMessageList().add(new MessageDto(0, "Error - No Active Contract Found, check the Work / Hire Location / Union Id / Job combination."));
			return crewTimeCardHtgDetails;
		}

		if (contractInfoList.size() > 1 && tch.getProjectEmployeeId() != null && tch.getProjectEmployeeId() > 0) {
			params.put("projectEmployeeId", tch.getProjectEmployeeId());
			crewTimeCardHtgDetails = htgCalculationDao.getFeatureContractInformation(params);
		}else{

			crewTimeCardHtgDetails = contractInfoList.get(0);
			crewTimeCardHtgDetails.setContractId(contractIds.get(0));

			//adding holidays list to the DTO
			Date tempDate = sdf.parse(tch.getStartOfWeek());
			tempDate = new Date(tempDate.getTime() + (4*3600000));
			Date newDate = new Date(tempDate.getTime() + (7*24*3600000));
			tempDate = new Date(newDate.getTime());
			String endOfWeek = sdf.format(tempDate);

			if("".equals(CommonUtil.nullCheck(tch.getUnionId()))){
				String unionId = unionDao.getUnionIdByUnionLocalId(tch.getUnionLocalId());
				tch.setUnionId(unionId);
			}
			List<HolidayDateDto> holidaylist = getHolidayDateList(tch.getClientType(), "CREW", crewTimeCardHtgDetails.getContractId(), tch.getUnionId(), tch.getStartOfWeek(), endOfWeek, null, null);
			List<Map<String, String>> result = holidaylist.stream()
					.map(holiday -> Collections.singletonMap("holidayDate", holiday.getHolidayDate()))
					.collect(Collectors.toList());

			crewTimeCardHtgDetails.setHolidayDates(result);
		}
		//get min call
		try{
			Map<String,Object> resultMap=crewTimecardDao.getMinCallHours(contractIds.get(0),tch.getUnionLocalId(),crewTimeCardHtgDetails.getScheduleId(),tch.getOccupationCode(), tch.getStartOfWeek());
			crewTimeCardHtgDetails.setMinimumCallHours(resultMap!=null && resultMap.get("minCallHours")!=null?new BigDecimal(resultMap.get("minCallHours")+""):null);
		} catch (Exception e) {
			tch.setIsSucces(0);
			tch.getMessageList().add(new MessageDto(0, e.getMessage().contains("More than one min call hour setup found.") ? "Error - More than one min call hour setup found." : e.getMessage()));
			return crewTimeCardHtgDetails;
		}
		return crewTimeCardHtgDetails;
	}

	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void calculateNonDiscretionaryGrossMP(Long timecardHeaderId,Integer updatedUser) {
		crewTimecardDao.calculateNonDiscretionaryGrossMP(timecardHeaderId,updatedUser);
	}

	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void calculateNonDiscretionaryGrossOT(Long timecardHeaderId, Integer updatedUser) {
		crewTimecardDao.calculateNonDiscretionaryGrossOT(timecardHeaderId,updatedUser);
	}

	@Override
	public List<Map<String, Object>> processSaveOrUpdateCrewTimecard(TimecardCreationDto timecardCreationDto, Integer isUpdateRequest)throws Exception{
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		List<Map<String, Object>> validationResponses = new ArrayList<Map<String, Object>>();
		List<Map<String, Object>> responses = new ArrayList<Map<String, Object>>();
		List<Map<String, Object>> expenseResponses = new ArrayList<Map<String, Object>>();
		List<Map<String, Object>> timecardDayResponses = new ArrayList<Map<String, Object>>();

		//Validations for timecard Create & Update
		validationResponses = this.timecardValidations(timecardCreationDto,isUpdateRequest);
		if (validationResponses != null && !validationResponses.isEmpty() && validationResponses.size() > 0){
			if(validationResponses.get(0).get("reimbursmentDetails") != null || validationResponses.get(0).get("timecardDayDetails") != null ||
					validationResponses.get(0).get("message") == null || "".equals(validationResponses.get(0).get("message"))){
				validationResponses.get(0).put("message", isUpdateRequest == 1 ? "Updating Timecard Failed" : "creating Timecard Failed");
			}
			return validationResponses;
		}
		//Validation for Hire Location
		try {
			CrewTimecardHeaderDto tch = new CrewTimecardHeaderDto();
			if(!timecardCreationDto.getTcPayrollInput().getTimecards().isEmpty()){
				Map<String, Object> clientDetails = new HashMap<>();
				clientDetails = projectDao.getClientDetailsByProjectId(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getProjectId());
				String clientType=null;
				Integer clientId=null;
				if (clientDetails != null && clientDetails.size() > 0) {
					clientType = (String) clientDetails.get("clientType");
					clientId = (Integer) clientDetails.get("clientId");
				}
				String contractType = projectDao.getContractTypeByProjectId(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getProjectId());
				tch.setProjectId(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getProjectId());
				tch.setClientId(clientId);
				tch.setUnionId("".equals(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getUnion().getUnionId()) ? null : timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getUnion().getUnionId());
				tch.setContractType(contractType);
				tch.setClientType(clientType);
				tch.setOccupationCode(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getOccupation().getOccCode());
				tch.setProjectLocationId(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getProjectLocationId());
				tch.setUnionLocalId(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getUnion().getUnionLocalId());
				tch.setWorkStartDate(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getStartOfWeek());
				tch.setUpdateUser(timecardCreationDto.getUpdateUser());
				tch.setHireLocationId(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getHireLocationId());
				tch.setStartOfWeek(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getStartOfWeek());
				getContractAndScheduleInformation(tch, false);
				if (!tch.getMessageList().isEmpty()) {
					Map<String, Object> response = new LinkedHashMap<String, Object>();
					response.put("isSuccess", 0);
					response.put("headerItemId", timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getHeaderItemId());
					response.put("message", tch.getMessageList().get(0));
					responses.add(response);
					return responses;
				}
			}
		}
		catch (Exception e){
			commonDao.saveAPILog(methodName, "Exception Block","Exception occured in getting contract and schedule information"+ExceptionUtils.getStackTrace(e),timecardCreationDto.getUpdateUser()+"");
		}
		Long payrollInputId = timecardCreationDto.getPayrollInputId();
		Long batchId = timecardCreationDto.getBatchId();
		Integer updateUser = timecardCreationDto.getUpdateUser();

		if(isUpdateRequest==1){
			crewTimecardDao.deleteTimecardDetails(payrollInputId, batchId, updateUser);
		}
		try{
			timecardCreationDto = saveUpdateCrewTimecard(timecardCreationDto);
		}catch (Exception ex){
			timecardCreationDto.setSpExceptionErrors(ex.getMessage());
			throw new Exception("Exception occured in saving timecard");
		}
		if(CommonUtil.nullCheck(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getTimecardHeaderId()) != 0){

			for(PayrollInputCrewTimecardDto.TimecardDetailsDto day : timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getTimecardDetails()){
				Map<String, Object> res = new HashMap<String, Object>();
				res.put("lineItemId", day.getLineItemId());
				res.put("timecardDayId", day.getTimecardDayId());
				res.put("gridDate", day.getGridDate());
				timecardDayResponses.add(res);
			}

			if(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getReimbursements() != null || !timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getReimbursements().isEmpty()){
				for(PayrollInputCrewTimecardDto.ReimbursementDto expense : timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getReimbursements()){
					Map<String, Object> res = new HashMap<String, Object>();
					res.put("expenseItemId", expense.getExpenseItemId());
					res.put("timecardExpenseId", expense.getTimecardExpenseId());
					res.put("expenseDate", expense.getExpenseDate());
					expenseResponses.add(res);
				}
			}

			Map<String, Object> response = new HashMap<>();
			response.put("isSuccess", 1);
			response.put("message", isUpdateRequest == 1 ? "Timecard updated successfully" : "Timecard created successfully");
			response.put("timecardHeaderId", timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getTimecardHeaderId());
			response.put("headerItemId", timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getHeaderItemId());
			response.put("timecardDayDetails", timecardDayResponses);
			response.put("reimbursmentDetails", expenseResponses);
			responses.add(response);
		}




		return responses;
	}

	@Override
	public TimecardCreationDto saveUpdateCrewTimecard(TimecardCreationDto timecardCreationDto) throws Exception {

		CrewTimecardHeaderDto crewTimecardDto = new CrewTimecardHeaderDto();
		crewTimecardDto = this.arrangeCrewTimecardData(timecardCreationDto);

		// Insert Or Update ClientEmployee - Assign clientEmployeeId
		if (crewTimecardDto.getEmployeeId() == null || crewTimecardDto.getEmployeeId() <= 0 || crewTimecardDto.getIsCEDraft() == 1) {
			// First time card for this client - create client employee, project employee and occupation
			timecardIoService.saveClientAndProjectEmployee(crewTimecardDto);
		} else {
			// Client employee is already exists. Verify project employee for this contract, union and schedule occupation
			timecardIoService.verifyAndCreateProjectEmployee(crewTimecardDto);
		}
		timecardIoService.saveTimecard(crewTimecardDto);

		List<CrewTimecardDayDto> timecardDayList = crewTimecardDto.getTimecardDayList();
		if(CommonUtil.nullCheck(crewTimecardDto.getTimecardHeaderId()) != 0){
			for(PayrollInputCrewTimecardDto.TimecardDetailsDto day : timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getTimecardDetails()){
				Long dayId = timecardDayList.stream().filter(o -> o.getGridDate().equals(day.getGridDate()))
						.map(CrewTimecardDayDto::getTimecardDayId)
						.findFirst()
						.orElse(null);
				day.setTimecardDayId(dayId);
			}

			if(timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getReimbursements() != null || !timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getReimbursements().isEmpty()){
				List<ExpenseDto> expenseList = crewTimecardDto.getExpenseList();
				for(PayrollInputCrewTimecardDto.ReimbursementDto expense : timecardCreationDto.getTcPayrollInput().getTimecards().get(0).getReimbursements()){
					Long expenseId = expenseList.stream().filter(o -> o.getExpenseItemId().equals(expense.getExpenseItemId()))
							.map(ExpenseDto::getTimecardExpenseId)
							.findFirst()
							.orElse(null);
					expense.setTimecardExpenseId(expenseId);
				}
			}
			timecardCreationDto.getTcPayrollInput().getTimecards().get(0).setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
		}
		return timecardCreationDto;
	}

	private CrewTimecardHeaderDto arrangeCrewTimecardData(TimecardCreationDto timecardCreationDto){
		CrewTimecardHeaderDto crewTimecardHeaderDto = new CrewTimecardHeaderDto();
		try{
			//Mapping request DTO to regular DTO starts
			PayrollInputCrewTimecardDto timecard= timecardCreationDto.getTcPayrollInput().getTimecards().get(0);
			List<CrewTimecardDayDto> crewTimecardHeaderDtolList = new ArrayList<CrewTimecardDayDto>();
			List<ExpenseDto> expenseDtoList = new ArrayList<ExpenseDto>();
			Integer contractId = null;
			Integer contractUnionId = null;
			Integer scheduleOccupationId = null;
			Integer scheduleId = null;

			crewTimecardHeaderDto.setBatchId(timecardCreationDto.getBatchId());
			crewTimecardHeaderDto.setUpdateUser(timecardCreationDto.getUpdateUser());
			crewTimecardHeaderDto.setSource(timecardCreationDto.getSource());

			crewTimecardHeaderDto.setTimecardHeaderId(timecard.getTimecardHeaderId());
			crewTimecardHeaderDto.setTimeCardTrackingId(timecard.getHeaderItemId());
			crewTimecardHeaderDto.setStartOfWeek(timecard.getStartOfWeek());
			crewTimecardHeaderDto.setClientId(timecard.getClientId());
			crewTimecardHeaderDto.setProjectId(timecard.getProjectId());
			crewTimecardHeaderDto.setNotes(timecard.getNotes());
			crewTimecardHeaderDto.setIsCfwtExempt(timecard.getIsCfwtExempt());
			crewTimecardHeaderDto.setIsPayPremiumOt(timecard.getIsPayPremiumOt());
			crewTimecardHeaderDto.setProjectLocationId(timecard.getProjectLocationId());
			crewTimecardHeaderDto.setHireLocationId(timecard.getHireLocationId());
			crewTimecardHeaderDto.setRateUnit(timecard.getRateUnit());
			crewTimecardHeaderDto.setGuaranteeDays(timecard.getGuaranteeDays());
			crewTimecardHeaderDto.setContractUnionId(timecard.getContractUnionId());
			crewTimecardHeaderDto.setContractId(timecard.getContractId());
			crewTimecardHeaderDto.setTimecardTypeId(3);

			PayrollInputCrewTimecardDto.EmployeeDto employee = timecard.getEmployee();
			crewTimecardHeaderDto.setEorEmployeeId(employee.getEorEmployeeId());
			crewTimecardHeaderDto.setFirstName(employee.getFirstName());
			crewTimecardHeaderDto.setLastName(employee.getLastName());
			crewTimecardHeaderDto.setSsn(employee.getSsn());

			PayrollInputCrewTimecardDto.OccupationDto occupation = timecard.getOccupation();
			crewTimecardHeaderDto.setOccupationCode(occupation.getOccCode());
			crewTimecardHeaderDto.setContractUnionScheduleOccupationId(occupation.getContractUnionScheduleOccupationId());

			PayrollInputCrewTimecardDto.UnionDto union = timecard.getUnion();
			crewTimecardHeaderDto.setUnionLocalId(union.getUnionLocalId());
			crewTimecardHeaderDto.setUnionId(union.getUnionId());

			PayrollInputCrewTimecardDto.DealMemoDto dealMemo = timecard.getDealMemo();
			crewTimecardHeaderDto.setNegotiationRate(dealMemo.getNegotiationRate());
			crewTimecardHeaderDto.setGuaranteeHours(dealMemo.getGuaranteeHours());

			List<PayrollInputCrewTimecardDto.TimecardDetailsDto> tcDay = timecard.getTimecardDetails();
			for(PayrollInputCrewTimecardDto.TimecardDetailsDto day : tcDay){

				CrewTimecardDayDto crewTimecardDayDto = new CrewTimecardDayDto();

				crewTimecardDayDto.setTimecardHeaderId(day.getTimecardHeaderId());
				crewTimecardDayDto.setTimecardDayId(day.getTimecardDayId());
				crewTimecardDayDto.setGridDate(day.getGridDate());
				crewTimecardDayDto.setIsHalfDay(day.getIsHalfDay());
				crewTimecardDayDto.setTimeIn(day.getTimeIn());
				crewTimecardDayDto.setIsNdb(day.getIsNdb());
				crewTimecardDayDto.setNdbTimeOut(day.getNdbOut());
				crewTimecardDayDto.setNdbTimeIn(day.getNdbIn());
				crewTimecardDayDto.setMeal1TimeOut(day.getMeal1TimeOut());
				crewTimecardDayDto.setMeal1TimeIn(day.getMeal1TimeIn());
				crewTimecardDayDto.setMeal2TimeOut(day.getMeal2TimeOut());
				crewTimecardDayDto.setMeal2TimeIn(day.getMeal2TimeIn());
				crewTimecardDayDto.setTimeOut(day.getTimeOut());
				crewTimecardDayDto.setTk1Value(day.getTk1Value());
				crewTimecardDayDto.setTk2Value(day.getTk2Value());
				crewTimecardDayDto.setTk3Value(day.getTk3Value());
				crewTimecardDayDto.setTk4Value(day.getTk4Value());
				crewTimecardDayDto.setTk5Value(day.getTk5Value());
				crewTimecardDayDto.setTk6Value(day.getTk6Value());
				crewTimecardDayDto.setTk7Value(day.getTk7Value());
				crewTimecardDayDto.setTk8Value(day.getTk8Value());
				crewTimecardDayDto.setTk9Value(day.getTk9Value());
				crewTimecardDayDto.setTk10Value(day.getTk10Value());
				crewTimecardDayDto.setProjectLocationId(day.getProjectLocationId());
				crewTimecardDayDto.setLocationId(expenseDao.getLocationId(day.getProjectLocationId()));
				crewTimecardDayDto.setWorkStatus(day.getWorkStatus());
				crewTimecardDayDto.setWorkZone(day.getWorkZone());
				crewTimecardDayDto.setUnPaidTravelHoursTo(day.getUnPaidTravelHoursTo());
				crewTimecardDayDto.setUnPaidTravelHoursFrom(day.getUnPaidTravelHoursFrom());
				crewTimecardDayDto.setTravelHours(day.getTravelHours());
				crewTimecardDayDto.setPayRate(dealMemo.getNegotiationRate());
				crewTimecardDayDto.setGuaranteeHours(dealMemo.getGuaranteeHours());


				PayrollInputCrewTimecardDto.OccupationDto dayOccupation = day.getOccupation();
				crewTimecardDayDto.setOccupationCode(dayOccupation.getOccCode());
				if(dayOccupation.getContractUnionScheduleOccupationId() != 0){
					crewTimecardDayDto.setContractUnionScheduleOccupationId(dayOccupation.getContractUnionScheduleOccupationId());
				}else{
					crewTimecardDayDto.setContractUnionScheduleOccupationId(occupation.getContractUnionScheduleOccupationId());
				}

				PayrollInputCrewTimecardDto.DealMemoDto dayDealMemo = day.getDealMemo();
				crewTimecardDayDto.setGuaranteeHours(dayDealMemo.getGuaranteeHours());

				crewTimecardDayDto.setIsApplyGracePeriod1(day.getIsApplyGracePeriod1());
				crewTimecardDayDto.setIsApplyGracePeriod2(day.getIsApplyGracePeriod2());
				crewTimecardDayDto.setIsApplyWrapPeriod(day.getIsApplyWrapPeriod());
				crewTimecardDayDto.setIsWalkingMeal1(day.getIsWalkingMeal1());
				crewTimecardDayDto.setIsWalkingMeal2(day.getIsWalkingMeal2());

				crewTimecardHeaderDtolList.add(crewTimecardDayDto);
			}
			crewTimecardHeaderDto.setTimecardDayList(crewTimecardHeaderDtolList);

			List<PayrollInputCrewTimecardDto.ReimbursementDto> reimbursements = timecard.getReimbursements();
			if(reimbursements != null && !reimbursements.isEmpty()){
				for(PayrollInputCrewTimecardDto.ReimbursementDto expense : reimbursements){
					ExpenseDto expenseDto = new ExpenseDto();

					expenseDto.setExpenseItemId(expense.getExpenseItemId());
					expenseDto.setTimecardExpenseId(expense.getTimecardExpenseId());
					expenseDto.setExpenseName(expense.getExpenseName());
					expenseDto.setExpenseDefinitionId(expense.getExpenseDefId());
					expenseDto.setExpenseDate(expense.getExpenseDate());
					expenseDto.setTk1Value(expense.getExpenseTK1());
					expenseDto.setExpenseQuantity(expense.getExpenseQuantity());
					expenseDto.setProjectLocationId(expense.getProjectLocationId());

					expenseDtoList.add(expenseDto);
				}
				crewTimecardHeaderDto.setExpenseList(expenseDtoList);
			}

			//Mapping request DTO to regular DTO Ends


			/*Assiging additional values by DAO call STARTS*/
			Map<String, Object> projectDetails = projectDao.getProjectDetailsByProjectId(crewTimecardHeaderDto.getProjectId());
			if(!CommonUtil.isNullOrEmpty(projectDetails)){
				Integer clientId = Integer.parseInt(projectDetails.get("clientId").toString());
				String clientType = projectDetails.get("clientType").toString();

				crewTimecardHeaderDto.setClientId(clientId);
				crewTimecardHeaderDto.setClientType(clientType);
			}


			Map<String, Object> result = eorEmployeeDao.getClientEmployeeDetails(crewTimecardHeaderDto.getSsn(),crewTimecardHeaderDto.getClientId(),crewTimecardHeaderDto.getEorEmployeeId());
			if(result != null){
				crewTimecardHeaderDto.setSsn(result.get("ssn") != null ? result.get("ssn").toString() : null);
				crewTimecardHeaderDto.setEmployeeId(result.get("employeeId") != null ? (int) result.get("employeeId") : null);
				crewTimecardHeaderDto.setFirstName(result.get("firstName") != null ? result.get("firstName").toString() : null);
				crewTimecardHeaderDto.setLastName(result.get("lastName") != null ? result.get("lastName").toString() : null);
			}

			crewTimecardHeaderDto.setLocationId(expenseDao.getLocationId(crewTimecardHeaderDto.getProjectLocationId()));

			String contractType = projectDao.getContractTypeByProjectId(crewTimecardHeaderDto.getProjectId());
			crewTimecardHeaderDto.setContractType(contractType);

			Map<String, Object> contractScheduleInfo = this.getContractScheduleOccupationDetails(crewTimecardHeaderDto.getUnionLocalId(),crewTimecardHeaderDto.getClientId(), crewTimecardHeaderDto.getProjectId(),
					crewTimecardHeaderDto.getLocationId(),crewTimecardHeaderDto.getContractType(),crewTimecardHeaderDto.getContractUnionScheduleOccupationId(),
					crewTimecardHeaderDto.getHireLocationId(),crewTimecardHeaderDto.getOccupationCode());

			if (!CommonUtil.isNullOrEmpty(contractScheduleInfo)){
				contractId = (int) contractScheduleInfo.get("contractId");
				contractUnionId = (int) contractScheduleInfo.get("contractUnionId");
				scheduleOccupationId = (int) contractScheduleInfo.get("scheduleOccupationId");
				scheduleId = (int) contractScheduleInfo.get("scheduleId");
				if(CommonUtil.nullCheck(crewTimecardHeaderDto.getContractId()) == 0 && CommonUtil.nullCheck(contractId) != 0){
					crewTimecardHeaderDto.setContractId(contractId);
				}
				if(CommonUtil.nullCheck(crewTimecardHeaderDto.getContractUnionId()) == 0 && CommonUtil.nullCheck(contractUnionId) != 0){
					crewTimecardHeaderDto.setContractUnionId(contractUnionId);
				}
				if(CommonUtil.nullCheck(crewTimecardHeaderDto.getContractUnionScheduleOccupationId()) == 0 && CommonUtil.nullCheck(scheduleOccupationId) != 0){
					crewTimecardHeaderDto.setContractUnionScheduleOccupationId(scheduleOccupationId);
				}
				if(CommonUtil.nullCheck(scheduleId) != 0){
					crewTimecardHeaderDto.setScheduleId(scheduleId);
				}
			}
			/*Assiging additional values by DAO call ENDS*/
		}catch (Exception ex){
			commonDao.saveAPILog("arrangeCrewTimecardData","Exception","Exception is occured while arraging crewTimecard "+ExceptionUtils.getStackTrace(ex),null);
		}
		return crewTimecardHeaderDto;
	}

	@Override
	public Map<String, Object> getContractScheduleOccupationDetails(Integer unionLocalId, Integer clientId, Integer projectId, Integer locationId, String contractType, Integer scheduleOccupationId, Integer hireLocationId, String occCode) throws Exception{
		return crewTimecardDao.getContractScheduleOccupationDetails(unionLocalId,clientId,projectId,locationId,
				contractType, scheduleOccupationId,hireLocationId,occCode);
	}

}
