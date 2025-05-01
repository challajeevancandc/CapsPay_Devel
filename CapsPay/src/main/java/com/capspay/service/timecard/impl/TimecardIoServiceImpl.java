package com.capspay.service.timecard.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.HtgConstants.HOMESTATE;
import static com.capspay.utils.HtgConstants.HTG;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.timecard.ExpenseDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.projects.ProjectEmployeeExpenseDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.ExpenseDto;
import com.capspay.dto.timecard.HomeStateDto;
import com.capspay.dto.timecard.ProjectEmployeeForTimecardDto;
import com.capspay.dto.timecard.TimecardGrossDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.common.Note;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.projects.ProjectEmployeeOccupation;
import com.capspay.model.timecard.Expense;
import com.capspay.model.timecard.TimecardDay;
import com.capspay.model.timecard.TimecardGross;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.model.timecard.TimecardHeaderTrackingKeys;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.htg.HtgService;
import com.capspay.service.timecard.DeductionService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.service.timecard.TimecardIoService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;
import com.capspay.utils.HtgConstants;

@Service
public class TimecardIoServiceImpl extends ConcurrencyControllServiceUtility implements TimecardIoService {

	@Autowired
	private HourTimecardDao timecardDao;
	
	@Autowired
	private ExpenseDao expenseDao;
	
	@Autowired
	DeductionService deductionService;
	
	@Autowired
	HourTimecardService hourTimecardService;
	
	@Autowired
	TimecardService timecardService;
	
	@Autowired
	HtgService htgService;

	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;

	private static final Logger logger = LoggerFactory.getLogger(TimecardIoServiceImpl.class);

	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void saveTimecard(CrewTimecardHeaderDto crewTimecardDto, boolean isExempt, boolean isShowDailyRate, boolean isPaidFullWeek) throws Exception {

		logger.info("TimecardIoServiceImpl -> saveTimecard");
		TimecardHeader timecardHeader = new TimecardHeader();
		NoteDto noteDto = new NoteDto(); 
		noteDto.setNote(crewTimecardDto.getNotes());
		TimecardHeaderTrackingKeys timecardHeaderTrackingKeys = new TimecardHeaderTrackingKeys();
        BigDecimal totalExpenses = BigDecimal.ZERO;
        boolean isNewTimeCard = true;
        BigDecimal totalHours = BigDecimal.ZERO;
        int numberOfTimeCards = 0;
		if (crewTimecardDto.getTimecardHeaderId() != null && crewTimecardDto.getTimecardHeaderId() > 0) {
			// Load stored time card header
			timecardHeader = getEntityById(TimecardHeader.class, crewTimecardDto.getTimecardHeaderId());
			// checkConcurrencyControl(crewTimecardDto.getUpdateCount(),
			// timecardHeader.getUpdateCount());
			crewTimecardDto.setSource(timecardHeader.getSource());
			crewTimecardDto.setUpdateCount(crewTimecardDto.getUpdateCount() + 1);
			if(timecardHeader != null && timecardHeader.getTotalExpenses() != null) {
				totalExpenses = timecardHeader.getTotalExpenses();
			}
			isNewTimeCard = false;
			if (totalExpenses == null) {
				totalExpenses = BigDecimal.ZERO;
			}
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
			// Set weekOfStartOfweek as maximum number of weeks in current year
			if(weekOfStartOfweek == 1 && dayOftheYear > 300) {
				weekOfStartOfweek = cal.getWeeksInWeekYear();
			}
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

		BeanUtils.copyProperties(crewTimecardDto, timecardHeader);
		crewTimecardDto.setIsCalcError(timecardHeader.getCalcError());

		BigDecimal totalEmployeeGross = BigDecimal.ZERO;
		
		timecardHeader.setCalcError(crewTimecardDto.getIsCalcError());
		
		BigDecimal hourlyRate =  BigDecimal.ZERO;
		
		if (crewTimecardDto.getGuaranteeDays() != 0) {
			hourlyRate =  crewTimecardDto.getGuaranteeHours().divide(new BigDecimal(crewTimecardDto.getGuaranteeDays()), 6, RoundingMode.HALF_UP);
		}
		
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
		timecardHeader.setPayrollSource(crewTimecardDto.getTimecardPayrollSource());
		
		if (crewTimecardDto.getLocationCode() != null) {
			if (crewTimecardDto.getLocationCode() != null && crewTimecardDto.getLocationCode().equals(HOMESTATE) && crewTimecardDto.getHomeStateLocationId() != null) {
				timecardHeader.setLocationId(crewTimecardDto.getHomeStateLocationId());
				timecardHeader.setProjectLocationId(crewTimecardDto.getHomeStateProjectLocationId());
			}
		}
		timecardHeader.setCalcError(crewTimecardDto.getIsCalcError());
        timecardHeader.setTotalWeeklyMps(crewTimecardDto.getTotalWeeklyMps());
		timecardHeader = timecardDao.saveOrUpdateTimecardHeader(timecardHeader);
		
		if (timecardHeader.getCalcError() == 1 && crewTimecardDto.getIsClientUser() == 1 && crewTimecardDto.getIsMinWageError() == 0) {
			crewTimecardDto.getMessageList().add(new MessageDto(0, "TC contains Errors. Please contact CAPS."));
		}
		
		crewTimecardDto.setTimecardHeaderId(timecardHeader.getTimecardHeaderId());
		crewTimecardDto.setOccupationId(timecardHeader.getOccupationId());
		
		if (StringUtils.isNotBlank(crewTimecardDto.getTk1Value())) {

			timecardHeaderTrackingKeys.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
			
			timecardHeaderTrackingKeys.setTk1Value(StringUtils.isBlank(crewTimecardDto.getTk1Value()) ? null : crewTimecardDto.getTk1Value().toUpperCase());
			timecardHeaderTrackingKeys.setTk2Value(StringUtils.isBlank(crewTimecardDto.getTk2Value()) ? null : crewTimecardDto.getTk2Value().toUpperCase());
			timecardHeaderTrackingKeys.setTk3Value(StringUtils.isBlank(crewTimecardDto.getTk3Value()) ? null : crewTimecardDto.getTk3Value().toUpperCase());
			timecardHeaderTrackingKeys.setTk4Value(StringUtils.isBlank(crewTimecardDto.getTk4Value()) ? null : crewTimecardDto.getTk4Value().toUpperCase());
			timecardHeaderTrackingKeys.setTk5Value(StringUtils.isBlank(crewTimecardDto.getTk5Value()) ? null : crewTimecardDto.getTk5Value().toUpperCase());
			timecardHeaderTrackingKeys.setTk6Value(StringUtils.isBlank(crewTimecardDto.getTk6Value()) ? null : crewTimecardDto.getTk6Value().toUpperCase());
			timecardHeaderTrackingKeys.setTk7Value(StringUtils.isBlank(crewTimecardDto.getTk7Value()) ? null : crewTimecardDto.getTk7Value().toUpperCase());
			timecardHeaderTrackingKeys.setTk8Value(StringUtils.isBlank(crewTimecardDto.getTk8Value()) ? null : crewTimecardDto.getTk8Value().toUpperCase());
			timecardHeaderTrackingKeys.setTk9Value(StringUtils.isBlank(crewTimecardDto.getTk9Value()) ? null : crewTimecardDto.getTk9Value().toUpperCase());
			timecardHeaderTrackingKeys.setTk10Value(StringUtils.isBlank(crewTimecardDto.getTk10Value()) ? null : crewTimecardDto.getTk10Value().toUpperCase());
			
			timecardHeaderTrackingKeys.setUpdateDatetime(DateUtil.getFullDate());
			timecardHeaderTrackingKeys.setUpdateUser(crewTimecardDto.getUpdateUser());
			timecardHeaderTrackingKeys.setDeleted(0);
			timecardHeaderTrackingKeys.setUpdateCount(0);
			timecardHeaderTrackingKeys.setUpdateUser(crewTimecardDto.getUpdateUser());
			
			if (timecardHeaderTrackingKeys.getTimecardHeaderTkId() == null || timecardHeaderTrackingKeys.getTimecardHeaderTkId() == 0) {
				timecardHeaderTrackingKeys.setTimecardHeaderTkId(null);
			}
			timecardHeaderTrackingKeys = timecardDao.saveOrUpdateTimecardHeaderTrackingkeys(timecardHeaderTrackingKeys);
		}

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

				if (timecardDayDto.getLocationId() == null || timecardDayDto.getLocationId() == 0) {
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

				if (timecardDayDto.getContractUnionScheduleOccupationId() == 0 || timecardDayDto.getContractUnionScheduleOccupationId() == crewTimecardDto.getContractUnionScheduleOccupationId()) {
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
				//timecardDay.setSohRuleId(timecardDayDto.getSohRuleId());
				//timecardDay.setSohRuleName(timecardDayDto.getSohRuleName());
				if (timecardDayDto.getTimecardDayId() == null || timecardDayDto.getTimecardDayId() == 0) {
					timecardDay.setTimecardDayId(null);
				} else {
					timecardDay.setTimecardDayId(timecardDayDto.getTimecardDayId());
				}
		
				if (StringUtils.isBlank(timecardDay.getTk1Value())) {
					timecardDay.setTk1Value(null);
				}else {
					timecardDay.setTk1Value(timecardDay.getTk1Value().toUpperCase());
				}
				if (StringUtils.isBlank(timecardDay.getTk2Value())) {
					timecardDay.setTk2Value(null);
				}else {
					timecardDay.setTk2Value(timecardDay.getTk2Value().toUpperCase());
				}
				if (StringUtils.isBlank(timecardDay.getTk3Value())) {
					timecardDay.setTk3Value(null);
				}else {
					timecardDay.setTk3Value(timecardDay.getTk3Value().toUpperCase());
				}
				if (StringUtils.isBlank(timecardDay.getTk4Value())) {
					timecardDay.setTk4Value(null);
				}else {
					timecardDay.setTk4Value(timecardDay.getTk4Value().toUpperCase());
				}
				if (StringUtils.isBlank(timecardDay.getTk5Value())) {
					timecardDay.setTk5Value(null);
				}else {
					timecardDay.setTk5Value(timecardDay.getTk5Value().toUpperCase());
				}
				if (StringUtils.isBlank(timecardDay.getTk6Value())) {
					timecardDay.setTk6Value(null);
				}else {
					timecardDay.setTk6Value(timecardDay.getTk6Value().toUpperCase());
				}
				if (StringUtils.isBlank(timecardDay.getTk7Value())) {
					timecardDay.setTk7Value(null);
				}else {
					timecardDay.setTk7Value(timecardDay.getTk7Value().toUpperCase());
				}
				if (StringUtils.isBlank(timecardDay.getTk8Value())) {
					timecardDay.setTk8Value(null);
				}else {
					timecardDay.setTk8Value(timecardDay.getTk8Value().toUpperCase());
				}
				if (StringUtils.isBlank(timecardDay.getTk9Value())) {
					timecardDay.setTk9Value(null);
				}else {
					timecardDay.setTk9Value(timecardDay.getTk9Value().toUpperCase());
				}
				if (StringUtils.isBlank(timecardDay.getTk10Value())) {
					timecardDay.setTk10Value(null);
				}else {
					timecardDay.setTk10Value(timecardDay.getTk10Value().toUpperCase());
				}

				timecardDay.setDeleted(timecardDayDto.getDeleted());
				
				if (!crewTimecardDto.getRateUnit().equals("W")) {
					if (crewTimecardDto.getNegotiationRate().compareTo(timecardDay.getPayRate()) == 0) {
						timecardDay.setPayRate(BigDecimal.ZERO);
					}
				}

				if (timecardDay.getClientProductionJobNumberId() == null
						|| timecardDay.getClientProductionJobNumberId() == 0) {
					timecardDay.setClientProductionJobNumberId(null);
				}
				
				timecardDay.setActualUnPaidTravelHours(timecardDayDto.getActualUnPaidTravelHours());
				

				if (timecardDay.getClientProductionJobNumberId() == null || timecardDay.getClientProductionJobNumberId() == 0) {
					timecardDay.setClientProductionJobNumberId(null);
				}
				if (timecardDay.getCodRuleId() == null || timecardDay.getCodRuleId() == 0) {
					timecardDay.setCodRuleId(null);
				}
				if (timecardDay.getCdRuleId() == null || timecardDay.getCdRuleId() == 0) {
					timecardDay.setCdRuleId(null);
				}
				if (timecardDay.getRvRuleId() == null || timecardDay.getRvRuleId() == 0) {
					timecardDay.setRvRuleId(null);
				}
				if (timecardDay.getMpRuleId() == null || timecardDay.getMpRuleId() == 0) {
					timecardDay.setMpRuleId(null);
				}
				if (timecardDay.getNpRuleId() == null || timecardDay.getNpRuleId() == 0) {
					timecardDay.setNpRuleId(null);
				}
				if (timecardDay.getOtRuleId() == null || timecardDay.getOtRuleId() == 0) {
					timecardDay.setOtRuleId(null);
				}
				if (timecardDay.getProjectLocationId() == null || timecardDay.getProjectLocationId() == 0) {
					timecardDay.setProjectLocationId(null);
				}
				if (timecardDay.getContractUnionScheduleOccupationId() == null || timecardDay.getContractUnionScheduleOccupationId() == 0) {
					timecardDay.setContractUnionScheduleOccupationId(null);
				}
				if (timecardDay.getSohRuleId() == null || timecardDay.getSohRuleId() == 0) {
					timecardDay.setSohRuleId(null);
				}
				if (timecardDay.getDeleted() == 0 && crewTimecardDto.getRateUnit().equalsIgnoreCase(HtgConstants.RATE_UNIT_WEEK)) {
					if (timecardDay.getTimeOut().subtract(timecardDay.getTimeIn()).compareTo(hourlyRate) <= 0) {
						totalHours = totalHours.add(timecardDay.getTimeOut().subtract(timecardDay.getTimeIn().add(timecardDay.getMeal1TimeIn().subtract(timecardDay.getMeal1TimeOut()))));
					} else {
						totalHours = totalHours.add(hourlyRate);
					}
				}
				
				if (timecardDayDto.getIsCodRuleChangeDay() == 1) {
					timecardDay.setWorkStatus(EMPTY_STRING);
					timecardDay.setWorkStatus(EMPTY_STRING);
					timecardDayDto.setWorkStatus(EMPTY_STRING);
					timecardDayDto.setWorkStatus(EMPTY_STRING);
					timecardDay.setDeleted(0);
					timecardDayDto.setDeleted(0);
				}
				if (timecardDayDto.getLocationCode() != null && timecardDayDto.getLocationCode().equals(HOMESTATE) && crewTimecardDto.getHomeStateLocationId() != null && timecardDay.getLocationId() != null) {
					timecardDay.setLocationId(crewTimecardDto.getHomeStateLocationId());
					timecardDay.setProjectLocationId(crewTimecardDto.getHomeStateProjectLocationId());
				}


				timecardDay = timecardDao.saveOrUpdateTimecardDay(timecardDay);
				numberOfTimeCards = numberOfTimeCards + 1;
				timecardDayDto.setTimecardDayId(timecardDay.getTimecardDayId());
				
				if (timecardDayDto.getTimecardGrossList() != null) {
					for (TimecardGrossDto tcgDto : timecardDayDto.getTimecardGrossList()) {

						if (tcgDto.getGross().compareTo(BigDecimal.ZERO) == 0 && tcgDto.getPensionHours().compareTo(BigDecimal.ZERO) == 0
								&& (!timecardDayDto.getWorkStatus().equalsIgnoreCase("IDLE"))) {
							continue;
						}
						TimecardGross tcg = new TimecardGross();

						BeanUtils.copyProperties(tcg, tcgDto);
						tcg.setTimecardGrossId(null);
						tcg.setTcFringePayoutId(null);
						tcg.setTimecardDayHnwPayoutId(null);
						tcg.setIsCfwtExempt(null);

						tcg.setUpdateUser(timecardHeader.getUpdateUser());
						tcg.setUpdateDatetime(Calendar.getInstance().getTime());
						tcg.setUpdateCount(0);
						tcg.setDeleted(timecardDayDto.getDeleted() == 1 ? 1 : 0);

						tcg.setMultiplier(tcgDto.getMultiplier());
						tcg.setHours(tcgDto.getHours());

						tcg.setIsFromCalculation(1);
						tcg.setPayTypeCode(tcgDto.getPayTypeCode());

						if (timecardDayDto.getContractUnionScheduleOccupationId() != 0) {
							tcg.setContractUnionScheduleOccupationId(timecardDayDto.getContractUnionScheduleOccupationId());
						} else {
							tcg.setContractUnionScheduleOccupationId(crewTimecardDto.getContractUnionScheduleOccupationId());
						}

						// tcg.setTimecardDayId(timecardDayDto.getTimecardDayId());
						tcg.setTimecardHeaderId(timecardDayDto.getTimecardHeaderId());
						
						if (timecardDay.getOccupationId() != null && timecardDay.getOccupationId() != 0) {
							tcg.setOccupationId(timecardDay.getOccupationId());
						} else {
							tcg.setOccupationId(crewTimecardDto.getOccupationId());
						}
						tcg.setContractId(crewTimecardDto.getContractId());
						tcg.setUnionId(crewTimecardDto.getUnionId());
						tcg.setUnionLocalId(crewTimecardDto.getUnionLocalId());
						tcg.setProjectEmployeeId(crewTimecardDto.getProjectEmployeeId());

						tcg.setTimecardDayId(timecardDayDto.getTimecardDayId());
						
						if (timecardDayDto.getLocationId() == null || timecardDayDto.getLocationId() == 0) {
							tcg.setLocationId(crewTimecardDto.getLocationId());
						} else {
							tcg.setLocationId(timecardDayDto.getLocationId());
						}
						
						if (CommonUtil.nullCheck(timecardDayDto.getProjectLocationId()) > 0) {
							tcg.setProjectLocationId(timecardDayDto.getProjectLocationId());
							tcg.setGeoCode(timecardDayDto.getGeocode());
						} else {
							tcg.setProjectLocationId(crewTimecardDto.getProjectLocationId());
							tcg.setGeoCode(crewTimecardDto.getGeocode());
						}

						if (CommonUtil.nullCheck(timecardDayDto.getClientProductionJobNumberId()) > 0) {
							tcg.setClientProductionJobNumberId(timecardDayDto.getClientProductionJobNumberId());
						} else {
							tcg.setClientProductionJobNumberId(timecardHeader.getClientProductionJobNumberId());
						}

						tcg.setDayNumber(timecardDayDto.getGridDayNumber());
						
						if (StringUtils.isNotBlank(timecardDayDto.getTk1Value()) && !crewTimecardDto.getTimecardType().equalsIgnoreCase("VENUE")) {
							tcg.setTk1Value(StringUtils.leftPad(timecardDayDto.getTk1Value().toUpperCase(), 3, "0"));
						} else if (StringUtils.isNotBlank(crewTimecardDto.getTk1Value()) && !crewTimecardDto.getTimecardType().equalsIgnoreCase("VENUE")) {
							tcg.setTk1Value(StringUtils.leftPad(crewTimecardDto.getTk1Value().toUpperCase(), 3, "0"));
						} else if (StringUtils.isNotBlank(crewTimecardDto.getTk1Value()) && crewTimecardDto.getTimecardType().equalsIgnoreCase("VENUE")) {
							tcg.setTk1Value(crewTimecardDto.getTk1Value().toUpperCase());
						}else {
							tcg.setTk1Value(ApplicationConstants.EMPTY_STRING);
						}
						
						if (StringUtils.isNotBlank(timecardDayDto.getTk2Value())) {
							tcg.setTk2Value(timecardDayDto.getTk2Value().toUpperCase());
						} else if (StringUtils.isNotBlank(crewTimecardDto.getTk2Value())) {
							tcg.setTk2Value(crewTimecardDto.getTk2Value().toUpperCase());
						} else {
							tcg.setTk2Value(ApplicationConstants.EMPTY_STRING);
						}
						
						if (StringUtils.isNotBlank(timecardDayDto.getTk3Value())) {
							tcg.setTk3Value(timecardDayDto.getTk3Value().toUpperCase());
						} else if (StringUtils.isNotBlank(crewTimecardDto.getTk3Value())) {
							tcg.setTk3Value(crewTimecardDto.getTk3Value().toUpperCase());
						} else {
							tcg.setTk3Value(ApplicationConstants.EMPTY_STRING);
						}
						
						if (StringUtils.isNotBlank(timecardDayDto.getTk4Value())) {
							tcg.setTk4Value(timecardDayDto.getTk4Value().toUpperCase());
						} else if (StringUtils.isNotBlank(crewTimecardDto.getTk4Value())) {
							tcg.setTk4Value(crewTimecardDto.getTk4Value().toUpperCase());
						} else {
							tcg.setTk4Value(ApplicationConstants.EMPTY_STRING);
						}
						
						if (StringUtils.isNotBlank(timecardDayDto.getTk5Value())) {
							tcg.setTk5Value(timecardDayDto.getTk5Value().toUpperCase());
						} else if (StringUtils.isNotBlank(crewTimecardDto.getTk5Value())) {
							tcg.setTk5Value(crewTimecardDto.getTk5Value().toUpperCase());
						} else {
							tcg.setTk5Value(ApplicationConstants.EMPTY_STRING);
						}
						
						if (StringUtils.isNotBlank(timecardDayDto.getTk6Value())) {
							tcg.setTk6Value(timecardDayDto.getTk6Value().toUpperCase());
						} else if (StringUtils.isNotBlank(crewTimecardDto.getTk6Value())) {
							tcg.setTk6Value(crewTimecardDto.getTk6Value().toUpperCase());
						} else {
							tcg.setTk6Value(ApplicationConstants.EMPTY_STRING);
						}
						
						if (StringUtils.isNotBlank(timecardDayDto.getTk7Value())) {
							tcg.setTk7Value(timecardDayDto.getTk7Value().toUpperCase());
						} else if (StringUtils.isNotBlank(crewTimecardDto.getTk7Value())) {
							tcg.setTk7Value(crewTimecardDto.getTk7Value().toUpperCase());
						} else {
							tcg.setTk7Value(ApplicationConstants.EMPTY_STRING);
						}

						if (StringUtils.isNotBlank(timecardDayDto.getTk8Value())) {
							tcg.setTk8Value(timecardDayDto.getTk8Value().toUpperCase());
						} else if (StringUtils.isNotBlank(crewTimecardDto.getTk8Value())) {
							tcg.setTk8Value(crewTimecardDto.getTk8Value().toUpperCase());
						} else {
							tcg.setTk8Value(ApplicationConstants.EMPTY_STRING);
						}
						
						if (StringUtils.isNotBlank(timecardDayDto.getTk9Value())) {
							tcg.setTk9Value(timecardDayDto.getTk9Value().toUpperCase());
						} else if (StringUtils.isNotBlank(crewTimecardDto.getTk9Value())) {
							tcg.setTk9Value(crewTimecardDto.getTk9Value().toUpperCase());
						} else {
							tcg.setTk9Value(ApplicationConstants.EMPTY_STRING);
						}
						
						if (StringUtils.isNotBlank(timecardDayDto.getTk10Value())) {
							tcg.setTk10Value(timecardDayDto.getTk10Value().toUpperCase());
						} else if (StringUtils.isNotBlank(crewTimecardDto.getTk10Value())) {
							tcg.setTk10Value(crewTimecardDto.getTk10Value().toUpperCase());
						} else {
							tcg.setTk10Value(ApplicationConstants.EMPTY_STRING);
						}

						tcg.setWorkStartDate(timecardDayDto.getGridDate());
						tcg.setWorkEndDate(timecardDayDto.getGridDate());

						if (tcg.getMultiplier().compareTo(new BigDecimal(1000)) < 0) {
							tcg.setScale(tcg.getMultiplier().divide(new BigDecimal(100), 4, RoundingMode.HALF_UP));
						} else {
							tcg.setScale(BigDecimal.ONE);
						}

						// Negotiate rate.
						if (!isExempt &&  !"SOH".equals(tcg.getPayTypeCode())) {
							if (timecardDayDto.getPayRate().compareTo(BigDecimal.ZERO) > 0) {
								tcg.setPayRate(timecardDayDto.getPayRate());
							} else {
								tcg.setPayRate(crewTimecardDto.getNegotiationRate());
							}

							if (!"RESTV".equals(tcg.getPayTypeCode()) && !tcg.getPayTypeCode().equals("MP") && !"SOH".equals(tcg.getPayTypeCode())) {
								if (timecardDayDto.getHourlyPayRate().compareTo(BigDecimal.ZERO) > 0) {
									if (crewTimecardDto.getIsScaleOT() == 0 &&  !isShowDailyRate) {
										tcg.setCalcPayRate(timecardDayDto.getHourlyPayRate());
									}
									tcg.setHourlyPayRate(timecardDayDto.getHourlyPayRate());
								} else {
									if (crewTimecardDto.getIsScaleOT() == 0) {
										tcg.setCalcPayRate(crewTimecardDto.getHourlyPayRate());	
									}
									tcg.setHourlyPayRate(crewTimecardDto.getHourlyPayRate());
								}
							}

							if (timecardDayDto.getHourlyScaleRate().compareTo(BigDecimal.ZERO) > 0) {
								tcg.setHourlyScaleRate(timecardDayDto.getHourlyScaleRate());
							} else {
								tcg.setHourlyScaleRate(crewTimecardDto.getHourlyScaleRate());
							}
						}
						if(!"SOH".equals(tcg.getPayTypeCode())) {
							if (timecardDayDto.getHourlyOtRate().compareTo(BigDecimal.ZERO) > 0) {
								tcg.setHourlyOtRate(timecardDayDto.getHourlyOtRate());
							} else {
								tcg.setHourlyOtRate(crewTimecardDto.getHourlyOTRate());
							}
						}
						
						if (StringUtils.isNotBlank(timecardDayDto.getWorkState())) {
							tcg.setWorkState(timecardDayDto.getWorkState());
						} else {
							tcg.setWorkState(crewTimecardDto.getWorkState());
						}
						if (tcg.getPayTypeId()!=null) {
							tcg.setPayTypeId(tcg.getPayTypeId() < 1 ? null : tcg.getPayTypeId());
						}
						
						tcg.setBenefitHourlyScaleRate(BigDecimal.ZERO);
						
						tcg.setGross(tcg.getGross().setScale(2, RoundingMode.HALF_UP));
						
						if (tcg.getProjectLocationId() == null || tcg.getProjectLocationId() == 0) {
							tcg.setProjectLocationId(null);
						}
						if (tcg.getContractUnionScheduleOccupationId() == null || tcg.getContractUnionScheduleOccupationId() == 0) {
							tcg.setContractUnionScheduleOccupationId(null);
						}
						if (tcg.getTimecardHeaderId() == null || tcg.getTimecardHeaderId() == 0) {
							tcg.setTimecardHeaderId(null);
						}
				    	if (tcg.getTimecardDayId() == null || tcg.getTimecardDayId() == 0) {
				    		tcg.setTimecardDayId(null);
				    	}
				    	if (tcg.getClientProductionJobNumberId() == null || tcg.getClientProductionJobNumberId() == 0) {
				    		tcg.setClientProductionJobNumberId(null);
				    	}
				    	if (tcg.getContractId() == null || tcg.getContractId() == 0) {
				    		tcg.setContractId(null);
				    	}
				    	if (tcg.getLocationId() == null || tcg.getLocationId() == 0) {
				    		tcg.setLocationId(null);
				    	}
				    	if (tcg.getOccupationId() == null || tcg.getOccupationId() == 0) {
				    		tcg.setOccupationId(null);
				    	}
				    	if (tcg.getPayTypeId() == null || tcg.getPayTypeId() == 0) {
				    		tcg.setPayTypeId(null);
				    	}
				    	if (tcg.getProjectEmployeeId() == null || tcg.getProjectEmployeeId() == 0) {
				    		tcg.setProjectEmployeeId(null);
				    	}
				    	if (tcg.getTimecardDayHnwPayoutId() == null || tcg.getTimecardDayHnwPayoutId() == 0) {
				    		tcg.setTimecardDayHnwPayoutId(null);
				    	}
				    	if (tcg.getUnionLocalId() == null || tcg.getUnionLocalId() == 0) {
				    		tcg.setUnionLocalId(null);
				    	}
				    	if (tcg.getTcFringePayoutId() == null || tcg.getTcFringePayoutId() == 0) {
				    		tcg.setTcFringePayoutId(null);
				    	}
				    	
				    	if (timecardDayDto.getLocationCode() != null && timecardDayDto.getLocationCode().equals(HOMESTATE) && crewTimecardDto.getHomeStateLocationId() != null) {
				    		tcg.setLocationId(crewTimecardDto.getHomeStateLocationId());
							tcg.setProjectLocationId(crewTimecardDto.getHomeStateProjectLocationId());
						}
				    	
				    	if(tcg.getIsHideRate() == null) {
				    		tcg.setIsHideRate(0);
				    	}
				    	
				    	if(tcg.getIsMultiple() == null) {
				    		tcg.setIsMultiple(0);
				    	}
				    	
				    	if(tcg.getActualWorkHours() ==  null) {
				    		tcg.setActualWorkHours(BigDecimal.ZERO);
				    	}
				    	
				    	if(tcg.getHourlyScaleRate() == null) {
				    		tcg.setHourlyScaleRate(BigDecimal.ZERO);
				    	}
				    	
				    	if(tcg.getBenefitHourlyScaleRate() == null) {
				    		tcg.setBenefitHourlyScaleRate(BigDecimal.ZERO);
				    	}
				    	
				    	if(tcg.getIsOverrideSickTimeHours() == null) {
				    		tcg.setIsOverrideSickTimeHours(0);
				    	}
				    	
				    	if(tcg.getSickTimeHours() == null) {
				    		tcg.setSickTimeHours(BigDecimal.ZERO);
				    	}
				    	
				    	if(tcg.getSortOrder() == null) {
				    		tcg.setSortOrder(0);
				    	}
				    	
				    	if(tcg.getIsUsage() == null) {
				    		tcg.setIsUsage(0);
				    	}

						if(tcg.getCreatedOn() == null) {
							tcg.setCreatedOn(new Date());
						}
						
				    	if (tcg.getMultiplier() != null && tcg.getMultiplier().compareTo(BigDecimal.ZERO) != 0) {
				    		tcg = timecardDao.saveOrUpdateTimecardGross(tcg);
				    		tcgDto.setTimecardGrossId(tcg.getTimecardGrossId());
							totalEmployeeGross = totalEmployeeGross.add(tcg.getGross());
				    	}
						
						/*if (!tcg.getPayTypeCode().equals("MP")) {
							totalHours = totalHours.add(tcg.getHours());
						}*/
					}
				}
			} else if (timecardDayDto.getTimecardDayId() != null && timecardDayDto.getTimecardDayId() > 0) {
				// Delete time card day
				// Load stored time card header
				TimecardDay timecardDay = getEntityById(TimecardDay.class, timecardDayDto.getTimecardDayId());
				timecardDay.setDeleted(1);
				timecardDay.setUpdateUser(timecardDayDto.getUpdatedBy());
				timecardDao.saveOrUpdateTimecardDay(timecardDay);
			}
		}
		
		if (totalHours.compareTo(BigDecimal.ZERO) <= 0 && crewTimecardDto.getRateUnit().equalsIgnoreCase(HtgConstants.RATE_UNIT_WEEK)) {
			totalHours = hourlyRate.multiply(new BigDecimal(numberOfTimeCards));
		}
		
		if (crewTimecardDto.getIsOnCallIndicator() == 0 
				&& !crewTimecardDto.getTimecardType().equalsIgnoreCase("CREW2") 
				&& crewTimecardDto.getRateUnit().equalsIgnoreCase(HtgConstants.RATE_UNIT_WEEK) 
				&& !isPaidFullWeek
				&& crewTimecardDto.getGuaranteeHours().compareTo(totalHours) > 0) {
			crewTimecardDto.getMessageList().add(new MessageDto(0, "TOTAL HOURS (" + totalHours	+ ") ARE LESS THAN GUARANTEED WEEKLY HOURS (" + crewTimecardDto.getGuaranteeHours() + ")"));
		}
		// save One time deductions
		if (crewTimecardDto.getDeductions() != null && !crewTimecardDto.getDeductions().isEmpty()) {
			for (TimecardDeductionDto timecardDeductionDto : crewTimecardDto.getDeductions()) {
				if (timecardDeductionDto.getTimecardHeaderId() == null || timecardDeductionDto.getTimecardHeaderId() == 0) {
					timecardDeductionDto.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
				}
				deductionService.saveOrUpdateTimecardDeduction(timecardDeductionDto);
			}
		}
				
		List<ExpenseDto> expenseList = checkExistingProjectEmployeeExpenses(crewTimecardDto);
		
		
		if (crewTimecardDto.getExpenseList() != null) {
			crewTimecardDto.getExpenseList().addAll(expenseList);
		} else {
			crewTimecardDto.setExpenseList(expenseList);
		}
		
		//save expense List<ProjectEmployeeExpenseDto>
		if (crewTimecardDto.getExpenseList() != null) {
			Expense expense = new Expense();
			HomeStateDto homeStateDto = new HomeStateDto();
			for (ExpenseDto expenseDto : crewTimecardDto.getExpenseList()) {
				expense = new Expense();
				if (expenseDto.getProjectLocationId() != null) {
					expenseDto.setLocationId(expenseDao.getLocationId(expenseDto.getProjectLocationId()));
				}
				// Save/Update/Delete

				expenseDto.setExpenseTaxable(expenseDto.getExpenseTaxable().setScale(2,  RoundingMode.UP));
				
				if (expenseDto.getIsHomeState() == 1) {
					
					HomeStateDto homeState = new HomeStateDto();
					homeState.setBatchId(expenseDto.getBatchId()); 
					homeState.setProjectId(expenseDto.getProjectId()); 
					homeState.setEorEmployeeId(expenseDto.getEorEmployeeId());
					homeState.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
					homeState.setUpdateUser(expenseDto.getUpdateUser());
					homeState.setProcessType(HTG);
					homeStateDto = hourTimecardService.validateHomeState(homeState);
					if (homeStateDto != null && homeStateDto.getProjectLocationId() != null) {
						expenseDto.setLocationId(homeStateDto.getLocationId());
						expenseDto.setProjectLocationId(homeStateDto.getProjectLocationId());
					} else if (homeStateDto != null && homeStateDto.getProjectLocationId() == null) {
						crewTimecardDto.getMessageList().add(new MessageDto(1, "Expenses - " + homeStateDto.getErrorMessage()));
					}
				}
				
				BeanUtils.copyProperties(expense, expenseDto);
				if (expense.getTimecardHeaderId() == null || expense.getTimecardHeaderId() == 0) {
					expense.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
					expenseDto.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
				}
				if (expense.getTimecardExpenseId() == null || expense.getTimecardExpenseId() <= 0) {
					expense.setTimecardExpenseId(null);
					expense.setUpdateCount(0);
				} else {
					expense.setUpdateCount(expenseDto.getUpdateCount() + 1);
				}
				expense.setUpdateDatetime(new Date());
				expense.setUpdateUser(crewTimecardDto.getUpdateUser());
				
				if (expense.getClientProdJobNumberId() == null || expense.getClientProdJobNumberId() == 0) {
					expense.setClientProdJobNumberId(null);
				}
				if (expense.getLocationId() == null || expense.getLocationId() == 0) {
					expense.setLocationId(null);
				}
				if (expense.getProjectLocationId() == null || expense.getProjectLocationId() == 0) {
					expense.setProjectLocationId(null);
				}
				if (expense.getPayTypeId() == null || expense.getProjectLocationId() == 0) {
					expense.setPayTypeId(null);
				}
				if(expense.getRentalDays()!=null && !expense.getRentalDays().isEmpty()){
					List<String> dates = Arrays.asList(expense.getRentalDays().split(","));
					List<String> formattedDates = new ArrayList<>();
					DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
					// List of possible input formats
					DateTimeFormatter[] inputFormats = new DateTimeFormatter[] {
							DateTimeFormatter.ofPattern("MM/dd/yy"),
							DateTimeFormatter.ofPattern("MM/dd/yyyy"),
							DateTimeFormatter.ofPattern("yyyy-MM-dd"),
							DateTimeFormatter.ofPattern("dd-MM-yyyy")
					};
					for (String dateStr : dates) {
						if (!CommonUtil.nullCheck(dateStr).isEmpty()) {
							for (DateTimeFormatter inputFormatter : inputFormats) {
								try {
									LocalDate date = LocalDate.parse(dateStr.trim(), inputFormatter);
									formattedDates.add(date.format(outputFormatter));
									break;
								} catch (Exception ignored) {
									// Try next format
								}
							}
						}
					}
					ObjectMapper mapper = new ObjectMapper();
					expense.setRentalDays(mapper.writeValueAsString(formattedDates));
				}
				expense = expenseDao.saveOrUpdateExpense(expense);
				expenseDto.setTimecardExpenseId(expense.getTimecardExpenseId());
				if(isNewTimeCard) {
					totalExpenses = totalExpenses.add(expense.getExpenseTaxable());
				}
			}
		}
		// insert notes
		if (StringUtils.isNotBlank(crewTimecardDto.getNotes()) || (crewTimecardDto.getTextId() != null && crewTimecardDto.getTextId() > 0)) {
			BeanUtils.copyProperties(noteDto, crewTimecardDto);
			noteDto.setParentKey(crewTimecardDto.getTimecardHeaderId()); 
			noteDto.setUpdateCount(timecardHeader.getUpdateCount());
			noteDto.setUpdateUser(crewTimecardDto.getUpdateUser());
			noteDto.setDeleted(timecardHeader.getDeleted());
			saveOrUpdateTimecardNotes(noteDto);
		}
		
		timecardHeader.setTotalGross(totalEmployeeGross.setScale(2, RoundingMode.HALF_UP));
		
		if (crewTimecardDto.getEstimatedGross().compareTo(BigDecimal.ZERO) > 0 && crewTimecardDto.getEstimatedGross().compareTo(totalEmployeeGross.add(totalExpenses)) != 0) {
			timecardHeader.setIsFlagged(1);
			crewTimecardDto.getMessageList().add(new MessageDto(0, "Estimated Gross does not match Calculated Gross, Time Card Flag has been set"));
		} else {
			timecardHeader.setIsFlagged(0);
		}
		crewTimecardDto.setTotalGross(timecardHeader.getTotalGross());
		crewTimecardDto.setTotalEmployeeGross(totalEmployeeGross.setScale(2, RoundingMode.HALF_UP));
	}

	@Override
	@Transactional(propagation = Propagation.REQUIRED)
	public void deleteTimecardGross(final Long timecardHeaderId, final Integer updateUser) throws Exception {
		logger.info("TimecardIoServiceImpl -> deleteTimecardGross");
		timecardDao.deleteTimecardGross(timecardHeaderId, updateUser);
		timecardDao.deleteTrackingKeysetValues(timecardHeaderId, updateUser);
	}

	@Override
	@Transactional(propagation = Propagation.REQUIRED)
	public void updatePayCodes(Long timecardHeaderId, Long batchId) throws Exception {
		logger.info("TimecardIoServiceImpl -> updatePayCodes");
		timecardDao.updatePayCodes(timecardHeaderId, batchId);
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void updateSickTimeHours(Long timecardHeaderId) throws Exception {
		logger.info("TimecardIoServiceImpl -> updateSickTimeHours");
		timecardDao.updateSickTimeHours(timecardHeaderId);
	}

	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void saveClientAndProjectEmployee(CrewTimecardHeaderDto crewTimecardDto) throws Exception {
		ClientEmployee clientEmployee = new ClientEmployee();
		if(crewTimecardDto.getIsCEDraft() == 1) {
			clientEmployee.setClientEmployeeId(crewTimecardDto.getEmployeeId());
			crewTimecardDto.setIsCEDraft(0);
		}
		// Insert Or Update ClientEmployee - Assign clientEmployeeId
		BeanUtils.copyProperties(clientEmployee, crewTimecardDto);
		clientEmployee.setSscn(crewTimecardDto.getSsn());
		clientEmployee.setDeleted(0);
		clientEmployee.setUpdateDatetime(new Date());
		clientEmployee.setIsCorpInd(0);
		clientEmployee.setAmEmployeeNumber(crewTimecardDto.getSsn());
		String action="Add";
		if (clientEmployee.getEorEmployeeId() == null || clientEmployee.getEorEmployeeId() == 0) {
			clientEmployee.setEorEmployeeId(null);
			action="Update";
		}
		if(!"".equalsIgnoreCase(crewTimecardDto.getSource())){
			clientEmployee.setSource(ApplicationConstants.CREW);
		}
		clientEmployee = timecardDao.saveOrUpdateClientEmployee(clientEmployee);
		crewTimecardDto.setEmployeeId(clientEmployee.getClientEmployeeId());

		// Create Project employee and occupation

		ProjectEmployee projectEmployee = new ProjectEmployee();

		// Create EmProjectEmployee
		projectEmployee.setIsActive(1);		
		Integer isPEDraft = 0;		
		if(crewTimecardDto.getIsPEDraft() == 1) {
			crewTimecardDto.setProjectEmployeeId(crewTimecardDto.getProjectEmployeeId());
			crewTimecardDto.setIsPEDraft(0);
			isPEDraft = 1;
		}else {
			crewTimecardDto.setProjectEmployeeId(0);
		}
		BeanUtils.copyProperties(projectEmployee, crewTimecardDto);
		if(isPEDraft == 1) {
			projectEmployee.setNotes(ApplicationConstants.EMPTY_STRING);
		}
		projectEmployee.setDeleted(0);
		projectEmployee.setClientEmployeeId(crewTimecardDto.getEmployeeId());
		projectEmployee.setContractUnionScheduleId(crewTimecardDto.getScheduleId());

		if (projectEmployee.getHireLocationId() == null || projectEmployee.getHireLocationId() == 0) {
			projectEmployee.setHireLocationId(null);
		}
		if (projectEmployee.getDepartmentId() == null || projectEmployee.getDepartmentId() == 0) {
			projectEmployee.setDepartmentId(null);
		}
		if(!"".equalsIgnoreCase(crewTimecardDto.getSource())){
			clientEmployee.setSource(ApplicationConstants.CREW);
		}
		projectEmployee.setUpdateDatetime(new Date());
			if (projectEmployee.getProjectEmployeeId() != null && projectEmployee.getProjectEmployeeId() > 0) {
				action = "Update";
			}
		projectEmployee = timecardDao.saveOrUpdateProjectEmployee(projectEmployee);
		crewTimecardDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());
		Map<String, Object>	input = new HashMap<String, Object>();
			input.put("proj_employee_id", projectEmployee.getProjectEmployeeId().longValue());
			input.put("userId", projectEmployee.getUpdateUser());
			input.put("action", action);
			Map<String, Object> finalInput1 = input;
			CompletableFuture.runAsync(() -> {
				try {
					payrollModificationsNotifierDao.payrollModificationsNotifier(finalInput1);
				} catch (Exception e) {
					logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				}
			});

		Map<Integer, Integer> projectOccupationMap = new HashMap<Integer, Integer>();
		ProjectEmployeeOccupationDto detailProjectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
		BeanUtils.copyProperties(detailProjectEmployeeOccupationDto, crewTimecardDto);
		detailProjectEmployeeOccupationDto.setEffectiveDate(crewTimecardDto.getStartOfWeek());
		detailProjectEmployeeOccupationDto.setRateUnits(crewTimecardDto.getRateUnit());
		detailProjectEmployeeOccupationDto.setPayRate(crewTimecardDto.getNegotiationRate());
		detailProjectEmployeeOccupationDto.setDistantPayRate(crewTimecardDto.getDistantPayRate());
		detailProjectEmployeeOccupationDto.setOccupationId(crewTimecardDto.getOccupationId());
		detailProjectEmployeeOccupationDto = saveOrUpdateProjectemployeeOccupation(detailProjectEmployeeOccupationDto);

		crewTimecardDto.setOccupationId(detailProjectEmployeeOccupationDto.getOccupationId());
		
		projectOccupationMap.put(detailProjectEmployeeOccupationDto.getContractUnionScheduleOccupationId(), detailProjectEmployeeOccupationDto.getOccupationId());
		
		// Check for day level occupation if exists
		List<CrewTimecardDayDto> timecardDayList = crewTimecardDto.getTimecardDayList();
		
		for (CrewTimecardDayDto tcd : timecardDayList) {
			if (StringUtils.isNotBlank(tcd.getWorkStatus()) && StringUtils.isNotBlank(tcd.getOccupationCode()) && !tcd.getOccupationCode().equalsIgnoreCase(crewTimecardDto.getOccupationCode())) {
				if (projectOccupationMap != null && !projectOccupationMap.isEmpty() 
						&& projectOccupationMap.containsKey(tcd.getContractUnionScheduleOccupationId())) {
					tcd.setOccupationId(projectOccupationMap.get(tcd.getContractUnionScheduleOccupationId()));
				} else {
					ProjectEmployeeOccupationDto projectEmployeeOccupationDto = timecardDao.getOccupationDetail(crewTimecardDto.getProjectEmployeeId(), tcd.getContractUnionScheduleOccupationId());
					
					if (projectEmployeeOccupationDto != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0) {
						tcd.setContractUnionScheduleOccupationId(projectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
						tcd.setOccupationId(projectEmployeeOccupationDto.getOccupationId());
					}  
					//else {
						BeanUtils.copyProperties(detailProjectEmployeeOccupationDto, tcd);
						detailProjectEmployeeOccupationDto.setEffectiveDate(tcd.getStartOfWeek());
						detailProjectEmployeeOccupationDto.setRateUnits(crewTimecardDto.getRateUnit());
						if (tcd.getPayRate() != null && tcd.getPayRate().intValue() > 0) {
							detailProjectEmployeeOccupationDto.setPayRate(tcd.getPayRate());
						} else {
							detailProjectEmployeeOccupationDto.setPayRate(crewTimecardDto.getNegotiationRate());
						}
						detailProjectEmployeeOccupationDto.setDistantPayRate(crewTimecardDto.getDistantPayRate());
						detailProjectEmployeeOccupationDto = saveOrUpdateProjectemployeeOccupation(detailProjectEmployeeOccupationDto);
						tcd.setOccupationId(detailProjectEmployeeOccupationDto.getOccupationId());
						tcd.setContractUnionScheduleOccupationId(detailProjectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
					//}
					projectOccupationMap.put(tcd.getContractUnionScheduleOccupationId(), tcd.getOccupationId());
				}
			}
		}
	}

	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void verifyAndCreateProjectEmployee(CrewTimecardHeaderDto crewTimecardDto) throws Exception {
		ProjectEmployeeForTimecardDto projectEmployeeForTimecardDto = new ProjectEmployeeForTimecardDto();

		ProjectEmployee projectEmployee = new ProjectEmployee();
//		ProjectEmployeeOccupation projectEmployeeOccupation = new ProjectEmployeeOccupation();
		ProjectEmployeeOccupationDto detailProjectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
		projectEmployeeForTimecardDto = timecardDao.getExistingProjectEmployee(crewTimecardDto.getEmployeeId(), crewTimecardDto.getContractId(), crewTimecardDto.getContractUnionId(), crewTimecardDto.getScheduleId(), crewTimecardDto.getProjectId());

		Map<Integer, Integer> projectOccupationMap = new HashMap<Integer, Integer>();
		
		if (projectEmployeeForTimecardDto == null || crewTimecardDto.getIsPEDraft() == 1) {

			// No project employee for this project, contract and schedule. Then
			// create project employee and occupation
			// Create EmProjectEmployee
			projectEmployee.setIsActive(1);
			Integer isPEDraft = 0;
			if(crewTimecardDto.getIsPEDraft() == 1) {
				crewTimecardDto.setProjectEmployeeId(crewTimecardDto.getProjectEmployeeId());
				crewTimecardDto.setIsPEDraft(0);
				isPEDraft = 1;
			}else {
				crewTimecardDto.setProjectEmployeeId(0);
			}
			
			BeanUtils.copyProperties(projectEmployee, crewTimecardDto);
			if(isPEDraft == 1) {
				projectEmployee.setNotes(ApplicationConstants.EMPTY_STRING);
			}
			projectEmployee.setDeleted(0);
			projectEmployee.setClientEmployeeId(crewTimecardDto.getEmployeeId());
			projectEmployee.setContractUnionScheduleId(crewTimecardDto.getScheduleId());

			if (projectEmployee.getHireLocationId() == null || projectEmployee.getHireLocationId() == 0) {
				projectEmployee.setHireLocationId(null);
			}
			if (projectEmployee.getDepartmentId() == null || projectEmployee.getDepartmentId() == 0) {
				projectEmployee.setDepartmentId(null);
			}
			projectEmployee.setSource(ApplicationConstants.CREW);
			projectEmployee.setUpdateDatetime(new Date());
			projectEmployee = timecardDao.saveOrUpdateProjectEmployee(projectEmployee);
			crewTimecardDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());
			Map<String, Object> input = new HashMap<String, Object>();
			input.put("proj_employee_id", projectEmployee.getProjectEmployeeId().longValue());
			input.put("userId", projectEmployee.getUpdateUser());
			input.put("action", "Update");
			CompletableFuture.runAsync(() -> {
				try {
					payrollModificationsNotifierDao.payrollModificationsNotifier(input);
				} catch (Exception e) {
					logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				}
			});
			BeanUtils.copyProperties(detailProjectEmployeeOccupationDto, crewTimecardDto);
			detailProjectEmployeeOccupationDto.setEffectiveDate(crewTimecardDto.getStartOfWeek());
			detailProjectEmployeeOccupationDto.setRateUnits(crewTimecardDto.getRateUnit());
			detailProjectEmployeeOccupationDto.setPayRate(crewTimecardDto.getNegotiationRate());
			detailProjectEmployeeOccupationDto.setDistantPayRate(crewTimecardDto.getDistantPayRate());
			detailProjectEmployeeOccupationDto = saveOrUpdateProjectemployeeOccupation(detailProjectEmployeeOccupationDto);
			crewTimecardDto.setOccupationId(detailProjectEmployeeOccupationDto.getOccupationId());
			crewTimecardDto.setContractUnionScheduleOccupationId(detailProjectEmployeeOccupationDto.getContractUnionScheduleOccupationId());

			projectOccupationMap.put(crewTimecardDto.getContractUnionScheduleOccupationId(), crewTimecardDto.getOccupationId());
		} else if (projectEmployeeForTimecardDto.getProjectEmployeeId() != null) {

			// Project employee exists, check for occupation

			crewTimecardDto.setProjectEmployeeId(projectEmployeeForTimecardDto.getProjectEmployeeId());

			ProjectEmployeeOccupationDto projectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
			// Check for existing project occupation
			projectEmployeeOccupationDto = timecardDao.getOccupationDetail(projectEmployeeForTimecardDto.getProjectEmployeeId(), crewTimecardDto.getContractUnionScheduleOccupationId());

			if (projectEmployeeOccupationDto != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0) {
				crewTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
				crewTimecardDto.setHourlyPayRate(projectEmployeeOccupationDto.getHourlyPayRate());
				crewTimecardDto.setOccupationId(projectEmployeeOccupationDto.getOccupationId());
			} 
			
			BeanUtils.copyProperties(detailProjectEmployeeOccupationDto, crewTimecardDto);
			detailProjectEmployeeOccupationDto.setEffectiveDate(crewTimecardDto.getStartOfWeek());
			detailProjectEmployeeOccupationDto.setPayRate(crewTimecardDto.getNegotiationRate());
			detailProjectEmployeeOccupationDto.setRateUnits(crewTimecardDto.getRateUnit());
			detailProjectEmployeeOccupationDto.setDistantPayRate(crewTimecardDto.getDistantPayRate());
			
			// Update prod fee details
			if (projectEmployeeOccupationDto != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0) {
				detailProjectEmployeeOccupationDto.setProductionFee(projectEmployeeOccupationDto.getProductionFee());
				detailProjectEmployeeOccupationDto.setProductionFeeCap(projectEmployeeOccupationDto.getProductionFeeCap());
				detailProjectEmployeeOccupationDto.setProductionFeeUnits(projectEmployeeOccupationDto.getProductionFeeUnits());
			}
			
			detailProjectEmployeeOccupationDto = saveOrUpdateProjectemployeeOccupation(detailProjectEmployeeOccupationDto);
			crewTimecardDto.setOccupationId(detailProjectEmployeeOccupationDto.getOccupationId());
			crewTimecardDto.setContractUnionScheduleOccupationId(detailProjectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
			
			projectOccupationMap.put(crewTimecardDto.getContractUnionScheduleOccupationId(), crewTimecardDto.getOccupationId());
		}
		
		// Check for day level occupation if exists
		List<CrewTimecardDayDto> timecardDayList = crewTimecardDto.getTimecardDayList();
		
		for (CrewTimecardDayDto tcd : timecardDayList) {
			if (StringUtils.isNotBlank(tcd.getWorkStatus()) && StringUtils.isNotBlank(tcd.getOccupationCode()) && !tcd.getOccupationCode().equalsIgnoreCase(crewTimecardDto.getOccupationCode())) {
				if (projectOccupationMap != null && !projectOccupationMap.isEmpty() 
						&& projectOccupationMap.containsKey(tcd.getContractUnionScheduleOccupationId())) {
					tcd.setOccupationId(projectOccupationMap.get(tcd.getContractUnionScheduleOccupationId()));
				}  else {
					ProjectEmployeeOccupationDto projectEmployeeOccupationDto = timecardDao.getOccupationDetail(crewTimecardDto.getProjectEmployeeId(), tcd.getContractUnionScheduleOccupationId());
					
					if (projectEmployeeOccupationDto != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0 ) {
						tcd.setContractUnionScheduleOccupationId(projectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
						tcd.setOccupationId(projectEmployeeOccupationDto.getOccupationId());
					}   
					//else {
						// Create/Update EmOccupation
						detailProjectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
						BeanUtils.copyProperties(detailProjectEmployeeOccupationDto, tcd);
						
						detailProjectEmployeeOccupationDto.setEffectiveDate(tcd.getStartOfWeek());
						
						detailProjectEmployeeOccupationDto.setProjectEmployeeId(crewTimecardDto.getProjectEmployeeId());
						detailProjectEmployeeOccupationDto.setRateUnits(crewTimecardDto.getRateUnit());
						if (tcd.getPayRate() != null && tcd.getPayRate().intValue() > 0) {
							detailProjectEmployeeOccupationDto.setPayRate(tcd.getPayRate());
						} else {
							detailProjectEmployeeOccupationDto.setPayRate(crewTimecardDto.getNegotiationRate());
						}
						detailProjectEmployeeOccupationDto.setDistantPayRate(crewTimecardDto.getDistantPayRate());
						
						// Update prod fee details
						if (projectEmployeeOccupationDto != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0) {
							detailProjectEmployeeOccupationDto.setProductionFee(projectEmployeeOccupationDto.getProductionFee());
							detailProjectEmployeeOccupationDto.setProductionFeeCap(projectEmployeeOccupationDto.getProductionFeeCap());
							detailProjectEmployeeOccupationDto.setProductionFeeUnits(projectEmployeeOccupationDto.getProductionFeeUnits());
						}
						
						detailProjectEmployeeOccupationDto = saveOrUpdateProjectemployeeOccupation(detailProjectEmployeeOccupationDto);
						tcd.setOccupationId(detailProjectEmployeeOccupationDto.getOccupationId());
						tcd.setContractUnionScheduleOccupationId(detailProjectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
						
					//}
					
					projectOccupationMap.put(tcd.getContractUnionScheduleOccupationId(), tcd.getOccupationId());
				}
			}
		}
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void saveOrUpdateTimecardNotes(NoteDto noteDto) throws Exception {
		logger.info("TimecardIoServiceImpl -> saveOrUpdateTimecardNotes");
		Note note = new Note();
		BeanUtils.copyProperties(note, noteDto);
		
		if (note.getTextId() == null || note.getTextId() < 1) {
			note.setTextId(null);
			note.setUpdateCount(0);
		} else {
			note.setUpdateCount(noteDto.getUpdateCount() + 1);
		}
		note.setUpdateDatetime(new Date());
		note.setParentTable("TCH");
		timecardDao.saveOrUpdateTimecardNotes(note);
	}
	
	private ProjectEmployeeOccupationDto saveOrUpdateProjectemployeeOccupation(ProjectEmployeeOccupationDto projectEmployeeOccupationDto) throws Exception {
		
		ProjectEmployeeOccupation projectEmployeeOccupation = new ProjectEmployeeOccupation();
		try {
			// BeanUtils.copyProperties(projectEmployeeOccupation, projectEmployeeOccupationDto);
			
			if (projectEmployeeOccupationDto.getOccupationId() == null || projectEmployeeOccupationDto.getOccupationId() < 1) {
				projectEmployeeOccupation.setOccupationId(null);
				projectEmployeeOccupation.setUpdateCount(0);
			} else {
				projectEmployeeOccupation = getEntityById(ProjectEmployeeOccupation.class, projectEmployeeOccupationDto.getOccupationId());
				projectEmployeeOccupation.setUpdateCount(projectEmployeeOccupationDto.getUpdateCount() + 1);
			}
			projectEmployeeOccupation.setUpdateDatetime(new Date());
			
			projectEmployeeOccupation.setContractUnionScheduleOccupationId(projectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
			projectEmployeeOccupation.setDistantGuaranteeDays(projectEmployeeOccupationDto.getDistantGuaranteeDays());
			projectEmployeeOccupation.setDistantGuaranteeHours(projectEmployeeOccupationDto.getDistantGuaranteeHours());
			projectEmployeeOccupation.setDistantHourlyOTRate(projectEmployeeOccupationDto.getDistantHourlyOTRate());
			projectEmployeeOccupation.setDistantHourlyPayRate(projectEmployeeOccupationDto.getDistantHourlyPayRate());
			projectEmployeeOccupation.setDistantPayPremiumOTBasedOn(projectEmployeeOccupationDto.getDistantPayPremiumOTBasedOn());
			projectEmployeeOccupation.setDistantPayRate(projectEmployeeOccupationDto.getDistantPayRate());
			projectEmployeeOccupation.setDistantProductionFee(projectEmployeeOccupationDto.getDistantProductionFee());
			projectEmployeeOccupation.setDistantProductionFeeCap(projectEmployeeOccupationDto.getDistantProductionFeeCap());
			projectEmployeeOccupation.setGuaranteeDays(projectEmployeeOccupationDto.getGuaranteeDays());
			projectEmployeeOccupation.setGuaranteeHours(projectEmployeeOccupationDto.getGuaranteeHours());
			projectEmployeeOccupation.setHourlyOTRate(projectEmployeeOccupationDto.getHourlyOTRate());
			projectEmployeeOccupation.setHourlyPayRate(projectEmployeeOccupationDto.getHourlyPayRate());
			projectEmployeeOccupation.setIsPayPremiumOT(projectEmployeeOccupationDto.getIsPayPremiumOT());
			projectEmployeeOccupation.setMinimumCallHours(projectEmployeeOccupationDto.getMinimumCallHours());
			projectEmployeeOccupation.setPayPremiumOTBasedOn(projectEmployeeOccupationDto.getPayPremiumOTBasedOn());
			projectEmployeeOccupation.setPayRate(projectEmployeeOccupationDto.getPayRate());
			projectEmployeeOccupation.setProductionFee(projectEmployeeOccupationDto.getProductionFee());
			projectEmployeeOccupation.setProductionFeeCap(projectEmployeeOccupationDto.getProductionFeeCap());
			projectEmployeeOccupation.setProductionFeeUnits(projectEmployeeOccupationDto.getProductionFeeUnits());
			
			projectEmployeeOccupation.setRateUnits(projectEmployeeOccupationDto.getRateUnits());
			projectEmployeeOccupation.setEffectiveDate(projectEmployeeOccupationDto.getEffectiveDate());
			projectEmployeeOccupation.setProjectEmployeeId(projectEmployeeOccupationDto.getProjectEmployeeId());
			projectEmployeeOccupation.setUpdateUser(projectEmployeeOccupationDto.getUpdateUser());
			projectEmployeeOccupation.setDeleted(0);

			projectEmployeeOccupation = timecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
			BeanUtils.copyProperties(projectEmployeeOccupationDto, projectEmployeeOccupation);
			return projectEmployeeOccupationDto;

		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}	

	@Override
	public List<ExpenseDto> checkExistingProjectEmployeeExpenses(CrewTimecardHeaderDto crewTimecardDto) throws Exception {
		logger.info("TimecardIoServiceImpl -> checkExistingProjectEmployeeExpenses");
		List<ProjectEmployeeExpenseDto> projEmpExpenseList = expenseDao.getExpenseListByProjEmp(crewTimecardDto.getProjectEmployeeId(), crewTimecardDto.getOccupationId(), crewTimecardDto.getTimecardHeaderId());
		
		List<Integer> expenseDefId = expenseDao.getExpenseDefIds(crewTimecardDto.getTimecardHeaderId());
		List<ExpenseDto> expenseList = new ArrayList<ExpenseDto>();
		String date = expenseDao.gettimecardWorkendDateDetails(crewTimecardDto.getTimecardHeaderId());
		if (!projEmpExpenseList.isEmpty() && projEmpExpenseList != null) {
			for (ProjectEmployeeExpenseDto projectEmployeeExpenseDto : projEmpExpenseList) {
				if(expenseDefId.contains(projectEmployeeExpenseDto.getExpenseDefinitionId().intValue())) {
					continue;
				}
				ExpenseDto expenseDto = new ExpenseDto();
				expenseDto.setExpenseDefinitionId(projectEmployeeExpenseDto.getExpenseDefinitionId());
				expenseDto.setTk1Value(projectEmployeeExpenseDto.getTk1Value());
				expenseDto.setTk2Value(projectEmployeeExpenseDto.getTk2Value());
				expenseDto.setTk3Value(projectEmployeeExpenseDto.getTk3Value());
				expenseDto.setTk4Value(projectEmployeeExpenseDto.getTk4Value());
				expenseDto.setTk5Value(projectEmployeeExpenseDto.getTk5Value());
				expenseDto.setTk6Value(projectEmployeeExpenseDto.getTk6Value());
				expenseDto.setTk7Value(projectEmployeeExpenseDto.getTk7Value());
				expenseDto.setTk8Value(projectEmployeeExpenseDto.getTk8Value());
				expenseDto.setTk9Value(projectEmployeeExpenseDto.getTk9Value());
				expenseDto.setTk10Value(projectEmployeeExpenseDto.getTk10Value());
				expenseDto.setExpenseRate(projectEmployeeExpenseDto.getExpenseRate());
				expenseDto.setExpenseQuantity(projectEmployeeExpenseDto.getExpenseQuantity());
				expenseDto.setExpenseTaxable(projectEmployeeExpenseDto.getExpenseTaxable());	
				if(date != null) {
					expenseDto.setExpenseDate(date);
				}  else {
					expenseDto.setExpenseDate(crewTimecardDto.getTimecardDayList().get(0).getGridDate());
				}
				expenseDto.setLocationId(crewTimecardDto.getLocationId());
				expenseDto.setProjectLocationId(crewTimecardDto.getProjectLocationId());
				expenseDto.setExpenseCode(projectEmployeeExpenseDto.getExpenseCode());
				expenseDto.setExpenseName(projectEmployeeExpenseDto.getExpenseName());
				expenseDto.setProjectEmployeeExpenseId(projectEmployeeExpenseDto.getProjectEmployeeExpenseId());
				expenseList.add(expenseDto);
			}
		}
		if(expenseList.isEmpty()) {
			List<ExpenseDto> projectEmpExpences =  expenseDao.getTimecardExpenseList(crewTimecardDto.getTimecardHeaderId(), null);
			for (ExpenseDto expenseDto : projectEmpExpences) {
				if(expenseDto.getProjectEmployeeExpenseId() != null && expenseDto.getProjectEmployeeExpenseId() > 0) {
					expenseDto.setExpenseDate(date);
					expenseList.add(expenseDto);
				}
			}
		}
				
		return expenseList;
	}

	@Override
	public void insertTimecardMessage(Long batchId, String  ssn,Long timecardHeaderId, Integer updateUser) throws Exception {
		List<TimeCardMessageDto> timecardMessageList = new ArrayList<TimeCardMessageDto>();
		TimeCardMessageDto timecardMessage = new TimeCardMessageDto();
		timecardMessage.setBatchId(batchId);
		timecardMessage.setComputeMessage(ApplicationConstants.HOME_PLAN_CONTRACT);
		timecardMessage.setTimecardHeaderId(timecardHeaderId);
		timecardMessage.setSeverity("W");
		timecardMessage.setUpdateUser(updateUser);
		timecardMessage.setDeleted(0);
		timecardMessage.setProcessType("HTG");	
		timecardMessage.setSSN(ssn);
		timecardMessage.setCreatedOn(DateUtil.getFullDate());			
		timecardMessageList.add(timecardMessage);
		timecardService.insertHtgMessages(timecardMessageList);
		
	}

	@Override
	public void saveTimecard(CrewTimecardHeaderDto crewTimecardDto) throws Exception {
		{
			logger.info("TimecardIoServiceImpl -> saveTimecard");
			TimecardHeader timecardHeader = new TimecardHeader();
			NoteDto noteDto = new NoteDto();
			noteDto.setNote(crewTimecardDto.getNotes());
			TimecardHeaderTrackingKeys timecardHeaderTrackingKeys = new TimecardHeaderTrackingKeys();
			BigDecimal totalExpenses = BigDecimal.ZERO;
			boolean isNewTimeCard = true;
			int numberOfTimeCards = 0;
			if (crewTimecardDto.getTimecardHeaderId() != null && crewTimecardDto.getTimecardHeaderId() > 0) {
				// Load stored time card header
				timecardHeader = getEntityById(TimecardHeader.class, crewTimecardDto.getTimecardHeaderId());
				// checkConcurrencyControl(crewTimecardDto.getUpdateCount(),
				// timecardHeader.getUpdateCount());
				crewTimecardDto.setSource(timecardHeader.getSource());
				crewTimecardDto.setUpdateCount(crewTimecardDto.getUpdateCount() + 1);
				if(timecardHeader != null && timecardHeader.getTotalExpenses() != null) {
					totalExpenses = timecardHeader.getTotalExpenses();
				}
				isNewTimeCard = false;
				if (totalExpenses == null) {
					totalExpenses = BigDecimal.ZERO;
				}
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
				// Set weekOfStartOfweek as maximum number of weeks in current year
				if(weekOfStartOfweek == 1 && dayOftheYear > 300) {
					weekOfStartOfweek = cal.getWeeksInWeekYear();
				}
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

			BeanUtils.copyProperties(crewTimecardDto, timecardHeader);
			crewTimecardDto.setIsCalcError(timecardHeader.getCalcError());

			BigDecimal totalEmployeeGross = BigDecimal.ZERO;

			timecardHeader.setCalcError(crewTimecardDto.getIsCalcError());

			BigDecimal hourlyRate =  BigDecimal.ZERO;

			if (crewTimecardDto.getGuaranteeDays() != 0) {
				hourlyRate =  crewTimecardDto.getGuaranteeHours().divide(new BigDecimal(crewTimecardDto.getGuaranteeDays()), 6, RoundingMode.HALF_UP);
			}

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
			timecardHeader.setTotalWeeklyMps(crewTimecardDto.getTotalWeeklyMps());
			timecardHeader = timecardDao.saveOrUpdateTimecardHeader(timecardHeader);


			crewTimecardDto.setTimecardHeaderId(timecardHeader.getTimecardHeaderId());
			crewTimecardDto.setOccupationId(timecardHeader.getOccupationId());

			if (StringUtils.isNotBlank(crewTimecardDto.getTk1Value())) {

				timecardHeaderTrackingKeys.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());

				timecardHeaderTrackingKeys.setTk1Value(StringUtils.isBlank(crewTimecardDto.getTk1Value()) ? null : crewTimecardDto.getTk1Value().toUpperCase());
				timecardHeaderTrackingKeys.setTk2Value(StringUtils.isBlank(crewTimecardDto.getTk2Value()) ? null : crewTimecardDto.getTk2Value().toUpperCase());
				timecardHeaderTrackingKeys.setTk3Value(StringUtils.isBlank(crewTimecardDto.getTk3Value()) ? null : crewTimecardDto.getTk3Value().toUpperCase());
				timecardHeaderTrackingKeys.setTk4Value(StringUtils.isBlank(crewTimecardDto.getTk4Value()) ? null : crewTimecardDto.getTk4Value().toUpperCase());
				timecardHeaderTrackingKeys.setTk5Value(StringUtils.isBlank(crewTimecardDto.getTk5Value()) ? null : crewTimecardDto.getTk5Value().toUpperCase());
				timecardHeaderTrackingKeys.setTk6Value(StringUtils.isBlank(crewTimecardDto.getTk6Value()) ? null : crewTimecardDto.getTk6Value().toUpperCase());
				timecardHeaderTrackingKeys.setTk7Value(StringUtils.isBlank(crewTimecardDto.getTk7Value()) ? null : crewTimecardDto.getTk7Value().toUpperCase());
				timecardHeaderTrackingKeys.setTk8Value(StringUtils.isBlank(crewTimecardDto.getTk8Value()) ? null : crewTimecardDto.getTk8Value().toUpperCase());
				timecardHeaderTrackingKeys.setTk9Value(StringUtils.isBlank(crewTimecardDto.getTk9Value()) ? null : crewTimecardDto.getTk9Value().toUpperCase());
				timecardHeaderTrackingKeys.setTk10Value(StringUtils.isBlank(crewTimecardDto.getTk10Value()) ? null : crewTimecardDto.getTk10Value().toUpperCase());

				timecardHeaderTrackingKeys.setUpdateDatetime(DateUtil.getFullDate());
				timecardHeaderTrackingKeys.setUpdateUser(crewTimecardDto.getUpdateUser());
				timecardHeaderTrackingKeys.setDeleted(0);
				timecardHeaderTrackingKeys.setUpdateCount(0);
				timecardHeaderTrackingKeys.setUpdateUser(crewTimecardDto.getUpdateUser());

				if (timecardHeaderTrackingKeys.getTimecardHeaderTkId() == null || timecardHeaderTrackingKeys.getTimecardHeaderTkId() == 0) {
					timecardHeaderTrackingKeys.setTimecardHeaderTkId(null);
				}
				timecardHeaderTrackingKeys = timecardDao.saveOrUpdateTimecardHeaderTrackingkeys(timecardHeaderTrackingKeys);
			}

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

					if (timecardDayDto.getLocationId() == null || timecardDayDto.getLocationId() == 0) {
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

					if (timecardDayDto.getContractUnionScheduleOccupationId() == 0 || timecardDayDto.getContractUnionScheduleOccupationId() == crewTimecardDto.getContractUnionScheduleOccupationId()) {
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
					if (timecardDayDto.getTimecardDayId() == null || timecardDayDto.getTimecardDayId() == 0) {
						timecardDay.setTimecardDayId(null);
					} else {
						timecardDay.setTimecardDayId(timecardDayDto.getTimecardDayId());
					}

					if (StringUtils.isBlank(timecardDay.getTk1Value())) {
						timecardDay.setTk1Value(null);
					}else {
						timecardDay.setTk1Value(timecardDay.getTk1Value().toUpperCase());
					}
					if (StringUtils.isBlank(timecardDay.getTk2Value())) {
						timecardDay.setTk2Value(null);
					}else {
						timecardDay.setTk2Value(timecardDay.getTk2Value().toUpperCase());
					}
					if (StringUtils.isBlank(timecardDay.getTk3Value())) {
						timecardDay.setTk3Value(null);
					}else {
						timecardDay.setTk3Value(timecardDay.getTk3Value().toUpperCase());
					}
					if (StringUtils.isBlank(timecardDay.getTk4Value())) {
						timecardDay.setTk4Value(null);
					}else {
						timecardDay.setTk4Value(timecardDay.getTk4Value().toUpperCase());
					}
					if (StringUtils.isBlank(timecardDay.getTk5Value())) {
						timecardDay.setTk5Value(null);
					}else {
						timecardDay.setTk5Value(timecardDay.getTk5Value().toUpperCase());
					}
					if (StringUtils.isBlank(timecardDay.getTk6Value())) {
						timecardDay.setTk6Value(null);
					}else {
						timecardDay.setTk6Value(timecardDay.getTk6Value().toUpperCase());
					}
					if (StringUtils.isBlank(timecardDay.getTk7Value())) {
						timecardDay.setTk7Value(null);
					}else {
						timecardDay.setTk7Value(timecardDay.getTk7Value().toUpperCase());
					}
					if (StringUtils.isBlank(timecardDay.getTk8Value())) {
						timecardDay.setTk8Value(null);
					}else {
						timecardDay.setTk8Value(timecardDay.getTk8Value().toUpperCase());
					}
					if (StringUtils.isBlank(timecardDay.getTk9Value())) {
						timecardDay.setTk9Value(null);
					}else {
						timecardDay.setTk9Value(timecardDay.getTk9Value().toUpperCase());
					}
					if (StringUtils.isBlank(timecardDay.getTk10Value())) {
						timecardDay.setTk10Value(null);
					}else {
						timecardDay.setTk10Value(timecardDay.getTk10Value().toUpperCase());
					}

					timecardDay.setDeleted(timecardDayDto.getDeleted());

					if (!crewTimecardDto.getRateUnit().equals("W")) {
						if (crewTimecardDto.getNegotiationRate().compareTo(timecardDay.getPayRate()) == 0) {
							timecardDay.setPayRate(BigDecimal.ZERO);
						}
					}

					if (timecardDay.getClientProductionJobNumberId() == null
							|| timecardDay.getClientProductionJobNumberId() == 0) {
						timecardDay.setClientProductionJobNumberId(null);
					}

					timecardDay.setActualUnPaidTravelHours(timecardDayDto.getActualUnPaidTravelHours());


					if (timecardDay.getClientProductionJobNumberId() == null || timecardDay.getClientProductionJobNumberId() == 0) {
						timecardDay.setClientProductionJobNumberId(null);
					}
					if (timecardDay.getCodRuleId() == null || timecardDay.getCodRuleId() == 0) {
						timecardDay.setCodRuleId(null);
					}
					if (timecardDay.getCdRuleId() == null || timecardDay.getCdRuleId() == 0) {
						timecardDay.setCdRuleId(null);
					}
					if (timecardDay.getRvRuleId() == null || timecardDay.getRvRuleId() == 0) {
						timecardDay.setRvRuleId(null);
					}
					if (timecardDay.getMpRuleId() == null || timecardDay.getMpRuleId() == 0) {
						timecardDay.setMpRuleId(null);
					}
					if (timecardDay.getNpRuleId() == null || timecardDay.getNpRuleId() == 0) {
						timecardDay.setNpRuleId(null);
					}
					if (timecardDay.getOtRuleId() == null || timecardDay.getOtRuleId() == 0) {
						timecardDay.setOtRuleId(null);
					}
					if (timecardDay.getProjectLocationId() == null || timecardDay.getProjectLocationId() == 0) {
						timecardDay.setProjectLocationId(null);
					}
					if (timecardDay.getContractUnionScheduleOccupationId() == null || timecardDay.getContractUnionScheduleOccupationId() == 0) {
						timecardDay.setContractUnionScheduleOccupationId(null);
					}
					if (timecardDay.getSohRuleId() == null || timecardDay.getSohRuleId() == 0) {
						timecardDay.setSohRuleId(null);
					}
					if (timecardDayDto.getIsCodRuleChangeDay() == 1) {
						timecardDay.setWorkStatus(EMPTY_STRING);
						timecardDay.setWorkStatus(EMPTY_STRING);
						timecardDayDto.setWorkStatus(EMPTY_STRING);
						timecardDayDto.setWorkStatus(EMPTY_STRING);
						timecardDay.setDeleted(0);
						timecardDayDto.setDeleted(0);
					}
					if (timecardDayDto.getLocationCode() != null && timecardDayDto.getLocationCode().equals(HOMESTATE) && crewTimecardDto.getHomeStateLocationId() != null && timecardDay.getLocationId() != null) {
						timecardDay.setLocationId(crewTimecardDto.getHomeStateLocationId());
						timecardDay.setProjectLocationId(crewTimecardDto.getHomeStateProjectLocationId());
					}


					timecardDay = timecardDao.saveOrUpdateTimecardDay(timecardDay);
					numberOfTimeCards = numberOfTimeCards + 1;
					timecardDayDto.setTimecardDayId(timecardDay.getTimecardDayId());

				} else if (timecardDayDto.getTimecardDayId() != null && timecardDayDto.getTimecardDayId() > 0) {
					// Delete time card day
					// Load stored time card header
					TimecardDay timecardDay = getEntityById(TimecardDay.class, timecardDayDto.getTimecardDayId());
					timecardDay.setDeleted(1);
					timecardDay.setUpdateUser(timecardDayDto.getUpdatedBy());
					timecardDao.saveOrUpdateTimecardDay(timecardDay);
				}
			}

			List<ExpenseDto> expenseList = checkExistingProjectEmployeeExpenses(crewTimecardDto);


			if (crewTimecardDto.getExpenseList() != null) {
				crewTimecardDto.getExpenseList().addAll(expenseList);
			} else {
				crewTimecardDto.setExpenseList(expenseList);
			}

			//save expense List<ProjectEmployeeExpenseDto>
			if (crewTimecardDto.getExpenseList() != null) {
				Expense expense = new Expense();
				HomeStateDto homeStateDto = new HomeStateDto();
				for (ExpenseDto expenseDto : crewTimecardDto.getExpenseList()) {
					expense = new Expense();
					if (expenseDto.getProjectLocationId() != null) {
						expenseDto.setLocationId(expenseDao.getLocationId(expenseDto.getProjectLocationId()));
					}
					// Save/Update/Delete

					expenseDto.setExpenseTaxable(expenseDto.getExpenseTaxable().setScale(2,  RoundingMode.UP));

					if (expenseDto.getIsHomeState() == 1) {

						HomeStateDto homeState = new HomeStateDto();
						homeState.setBatchId(expenseDto.getBatchId());
						homeState.setProjectId(expenseDto.getProjectId());
						homeState.setEorEmployeeId(expenseDto.getEorEmployeeId());
						homeState.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
						homeState.setUpdateUser(expenseDto.getUpdateUser());
						homeState.setProcessType(HTG);
						homeStateDto = hourTimecardService.validateHomeState(homeState);
						if (homeStateDto != null && homeStateDto.getProjectLocationId() != null) {
							expenseDto.setLocationId(homeStateDto.getLocationId());
							expenseDto.setProjectLocationId(homeStateDto.getProjectLocationId());
						} else if (homeStateDto != null && homeStateDto.getProjectLocationId() == null) {
							crewTimecardDto.getMessageList().add(new MessageDto(1, "Expenses - " + homeStateDto.getErrorMessage()));
						}
					}

					BeanUtils.copyProperties(expense, expenseDto);
					if (expense.getTimecardHeaderId() == null || expense.getTimecardHeaderId() == 0) {
						expense.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
						expenseDto.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
					}
					if (expense.getTimecardExpenseId() == null || expense.getTimecardExpenseId() <= 0) {
						expense.setTimecardExpenseId(null);
						expense.setUpdateCount(0);
					} else {
						expense.setUpdateCount(expenseDto.getUpdateCount() + 1);
					}
					expense.setUpdateDatetime(new Date());
					expense.setUpdateUser(crewTimecardDto.getUpdateUser());

					if (expense.getClientProdJobNumberId() == null || expense.getClientProdJobNumberId() == 0) {
						expense.setClientProdJobNumberId(null);
					}
					if (expense.getLocationId() == null || expense.getLocationId() == 0) {
						expense.setLocationId(null);
					}
					if (expense.getProjectLocationId() == null || expense.getProjectLocationId() == 0) {
						expense.setProjectLocationId(null);
					}
					if (expense.getPayTypeId() == null || expense.getProjectLocationId() == 0) {
						expense.setPayTypeId(null);
					}
					expense = expenseDao.saveOrUpdateExpense(expense);
					expenseDto.setTimecardExpenseId(expense.getTimecardExpenseId());
					if(isNewTimeCard) {
						totalExpenses = totalExpenses.add(expense.getExpenseTaxable());
					}
				}
			}
			// insert notes
			if (StringUtils.isNotBlank(crewTimecardDto.getNotes()) || (crewTimecardDto.getTextId() != null && crewTimecardDto.getTextId() > 0)) {
				BeanUtils.copyProperties(noteDto, crewTimecardDto);
				noteDto.setParentKey(crewTimecardDto.getTimecardHeaderId());
				noteDto.setUpdateCount(timecardHeader.getUpdateCount());
				noteDto.setUpdateUser(crewTimecardDto.getUpdateUser());
				noteDto.setDeleted(timecardHeader.getDeleted());
				saveOrUpdateTimecardNotes(noteDto);
			}
		}
	}
}
