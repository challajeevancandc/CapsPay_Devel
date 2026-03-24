package com.capspay.service.timecard.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.HtgConstants.MULTIPLIER_100X;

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
import java.util.stream.Collectors;

import com.capspay.dao.projects.BatchDao;
import org.apache.commons.lang3.StringUtils;
import org.springframework.util.CollectionUtils;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.ExpenseDao;
import com.capspay.dao.timecard.FringeDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dao.timecard.HtgCalculationDao;
import com.capspay.dao.timecard.OneDaySagTimecardDao;
import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.timecard.OneDaySagTotalDto;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.htg.HtgDayPunchData;
import com.capspay.dto.htg.HtgNpRuleDetail;
import com.capspay.dto.htg.HtgOtRule;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.ExpenseDefDto;
import com.capspay.dto.timecard.ExpenseDto;
import com.capspay.dto.timecard.ExpenseScaleRateData;
import com.capspay.dto.timecard.OneDayPayAssignmentDto;
import com.capspay.dto.timecard.OneDaySagHeaderDto;
import com.capspay.dto.timecard.OtherPayScaleRateData;
import com.capspay.dto.timecard.ProjectEmployeeForTimecardDto;
import com.capspay.dto.timecard.SagExpenseDataDto;
import com.capspay.dto.timecard.TimecardDayDto;
import com.capspay.dto.timecard.TimecardGrossDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.dto.timecard.TimecardOtherPayDto;
import com.capspay.dto.timecard.TotalTrackingKeysUpdateDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.eor.TimecardMessage;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.projects.ProjectEmployeeOccupation;
import com.capspay.model.timecard.Expense;
import com.capspay.model.timecard.TimecardDay;
import com.capspay.model.timecard.TimecardGross;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.model.timecard.TimecardOtherPay;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.service.timecard.DeductionService;
import com.capspay.service.timecard.OneDaySagTimecardService;
import com.capspay.service.timecard.TimecardIoService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;
import com.capspay.utils.HtgServiceHelper;

@Service(value = "oneDaySagTimecardService")
@Transactional
public class OneDaySagTimecardServiceImpl extends ConcurrencyControllServiceUtility implements OneDaySagTimecardService {
	
	private static final Logger logger = LoggerFactory.getLogger(OneDaySagTimecardServiceImpl.class);
	
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
	
	@Autowired
	private OneDaySagTimecardDao oneDaySagTimecardDao;
	
	@Autowired
	private HourTimecardDao timecardDao;
	
	@Autowired
	CrewTimecardService crewTimecardService;

	@Autowired
	TimecardIoService timecardIoService;
	
	@Autowired
	DeductionService deductionService;
	
	@Autowired
	private ExpenseDao expenseDao;
	
	@Autowired
	private HtgCalculationDao htgCalculationDao;
	
	@Autowired
	FringeDao fringeDao;
	
	@Autowired
	TimecardDao timecardsDao;
	
	@Autowired
	CommonDao commonDao;
	
	@Autowired
	private CrewTimecardDao crewTimecardDao;
	
	@Autowired
	TimecardMessageDao timecardMsgeDao;

	@Autowired
	BatchDao batchDao;
	
	@Override
	public OneDaySagHeaderDto getTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId, String timecardType) throws Exception {
		logger.info("OneDaySagTimecardServiceImpl -> getTimecardDefaultsSettingBySsn");
		OneDaySagHeaderDto oneDaySagHeaderDto = new OneDaySagHeaderDto();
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
		//update holiday
		oneDaySagHeaderDto = updateHolidays(oneDaySagHeaderDto);

		Integer getIsStandardTimeSelection = crewTimecardDao.getIsStandardTimeSelection(clientId, projectId, batchId, 0L);
		oneDaySagHeaderDto.setIsStandardTime(getIsStandardTimeSelection);
		// Reading Employee timecard details that match with SSN
		timecardList = this.oneDaySagTimecardDao.getTimecardDefaultsSettingBySsn(eorId, clientId, projectId, batchId, ssn, eorEmployeeId, timecardHeaderId);
		
		boolean isEmployeeTimecardExist = false;
		for(OneDaySagHeaderDto oneDaySagHeaderDto1 : timecardList) {
			isEmployeeTimecardExist = true;
			oneDaySagHeaderDto.setSsn(oneDaySagHeaderDto1.getSsn());
			oneDaySagHeaderDto.setFirstName(oneDaySagHeaderDto1.getFirstName());
			oneDaySagHeaderDto.setLastName(oneDaySagHeaderDto1.getLastName());
			oneDaySagHeaderDto.setEorEmployeeId(oneDaySagHeaderDto1.getEorEmployeeId());
			oneDaySagHeaderDto.setEmployeeId(oneDaySagHeaderDto1.getEmployeeId());
			oneDaySagHeaderDto.setEmployeeTypeName(oneDaySagHeaderDto1.getEmployeeTypeName());
			oneDaySagHeaderDto.setUnionId(oneDaySagHeaderDto1.getUnionId());
			oneDaySagHeaderDto.setContractUnionId(oneDaySagHeaderDto1.getContractUnionId());
			oneDaySagHeaderDto.setOccupationCode(oneDaySagHeaderDto1.getOccupationCode());
			oneDaySagHeaderDto.setJobTitle(oneDaySagHeaderDto1.getJobTitle());
			oneDaySagHeaderDto.setIsGarnishmentExists(oneDaySagHeaderDto1.getIsGarnishmentExists());
			//Same Project - OK to use rate info
			if (projectId.equals(oneDaySagHeaderDto1.getProjectId())) {
				oneDaySagHeaderDto.setProjectEmployeeId(oneDaySagHeaderDto1.getProjectEmployeeId());
				oneDaySagHeaderDto.setNegotiationRate(oneDaySagHeaderDto1.getPayRate());
				oneDaySagHeaderDto.setHourlyPayRate(oneDaySagHeaderDto1.getHourlyPayRate());
				oneDaySagHeaderDto.setRateUnit(oneDaySagHeaderDto1.getRateUnit());
				oneDaySagHeaderDto.setPayPremiumOTBasedOn(oneDaySagHeaderDto1.getPayPremiumOTBasedOn());
				oneDaySagHeaderDto.setGuaranteeHours(oneDaySagHeaderDto1.getGuaranteeHours());
				oneDaySagHeaderDto.setIsAllowPartialWorkWeek(oneDaySagHeaderDto1.getIsAllowPartialWorkWeek());
			} else {
				oneDaySagHeaderDto.setProjectEmployeeId(0);
				oneDaySagHeaderDto.setNegotiationRate(BigDecimal.ZERO); 
				oneDaySagHeaderDto.setHourlyPayRate(BigDecimal.ZERO);
				oneDaySagHeaderDto.setRateUnit(EMPTY_STRING);
				oneDaySagHeaderDto.setPayPremiumOTBasedOn(BigDecimal.ZERO);
				oneDaySagHeaderDto.setGuaranteeHours(BigDecimal.ZERO);
				oneDaySagHeaderDto.setIsAllowPartialWorkWeek(0);
			}
		}
		
		if(!isEmployeeTimecardExist) {
			oneDaySagHeaderDto.setUnionId(EMPTY_STRING);
			oneDaySagHeaderDto.setEmployeeId(0);
			oneDaySagHeaderDto.setContractUnionId(0);
			oneDaySagHeaderDto.setProjectEmployeeId(0);
			oneDaySagHeaderDto.setContractUnionScheduleOccupationId(0);
			oneDaySagHeaderDto.setNegotiationRate(BigDecimal.ZERO); 
			oneDaySagHeaderDto.setHourlyPayRate(BigDecimal.ZERO);
			oneDaySagHeaderDto.setRateUnit(EMPTY_STRING);
			oneDaySagHeaderDto.setPayPremiumOTBasedOn(BigDecimal.ZERO);
			oneDaySagHeaderDto.setGuaranteeHours(BigDecimal.ZERO);
			oneDaySagHeaderDto.setIsAllowPartialWorkWeek(0);
		}
		
		return oneDaySagHeaderDto;
	}

	@Override
	public OneDaySagHeaderDto saveOrUpdateOneDaySagTimecard(OneDaySagHeaderDto oneDaySagHeaderDto) throws Exception {
		
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		String updatedUser = oneDaySagHeaderDto.getUpdateUser()+"";
		commonDao.saveAPILog(methodName, "Computing CrewTimecard", "OneDaySagTimecardServiceImpl -> saveOrUpdateOneDaySagTimecard for TCHeaderId - " +oneDaySagHeaderDto.getTimecardHeaderId(),updatedUser);
		logger.info("OneDaySagTimecardServiceImpl -> saveOrUpdateOneDaySagTimecard");
		
		List<CrewTimecardDayDto> timecardDayList = new ArrayList<CrewTimecardDayDto>();
		CrewTimecardHeaderDto crewTimecardDto = new CrewTimecardHeaderDto();
		
		CrewTimeCardHtgDetails htgResultDetails = new CrewTimeCardHtgDetails();
		
		ClientEmployee clientEmployee = new ClientEmployee();
		
		ProjectEmployeeForTimecardDto projectEmployeeForTimecardDto = new ProjectEmployeeForTimecardDto();
		
		ProjectEmployee projectEmployee = new ProjectEmployee();
		
		ProjectEmployeeOccupationDto projectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();

		ProjectEmployeeOccupation projectEmployeeOccupation = new ProjectEmployeeOccupation();
		
		TimecardHeaderDto timecardHeaderDto = new TimecardHeaderDto();
		TimecardHeader timecardHeader = new TimecardHeader();
		
		TimecardDayDto timecardDayDto = new TimecardDayDto();
		TimecardDay timecardDay = new TimecardDay();
		
		TimecardOtherPayDto timecardOtherPayDto = new TimecardOtherPayDto();
		TimecardOtherPay timecardOtherPay = new TimecardOtherPay();
		
		TimecardGross timecardGross = new TimecardGross();
		
		OtherPayScaleRateData otherPayScaleRateData = new OtherPayScaleRateData();
		CrewTimecardDayDto dayDto = new CrewTimecardDayDto();
		
		oneDaySagHeaderDto.setRateUnit("D");
		oneDaySagHeaderDto.setTimecardTypeId(1);
		oneDaySagHeaderDto.setTimecardType(ApplicationConstants.ONEDAYSAG);
		oneDaySagHeaderDto.setIsSuccess(1);
		
		if (StringUtils.isBlank(oneDaySagHeaderDto.getWorkStatus())) {
			oneDaySagHeaderDto.setWorkStatus("WORK");
			oneDaySagHeaderDto.setWorkStatusDescription("WORK");
		}
		
		BeanUtils.copyProperties(oneDaySagHeaderDto, crewTimecardDto);
		crewTimecardDto.setIsSucces(oneDaySagHeaderDto.getIsSuccess());
		crewTimecardDto.setUpdateUser(oneDaySagHeaderDto.getUpdateUser());
		BeanUtils.copyProperties(oneDaySagHeaderDto, dayDto);
		dayDto.setPayRate(oneDaySagHeaderDto.getNegotiationRate());
		dayDto.setGridDate(oneDaySagHeaderDto.getStartOfWeek());
		dayDto.setIsNdb(oneDaySagHeaderDto.getIsNdb());
		dayDto.setNdbTimeOut(oneDaySagHeaderDto.getNdbStart());
		dayDto.setNdbTimeIn(oneDaySagHeaderDto.getNdbEnd());
		
		dayDto.setTimeIn(oneDaySagHeaderDto.getWorkStartingTime());
		dayDto.setTimeOut(oneDaySagHeaderDto.getWorkEndTime());
		
		dayDto.setTravelToLeave(oneDaySagHeaderDto.getTravelStartBeforeWork());
		dayDto.setTravelToArrive(oneDaySagHeaderDto.getTravelFinishBeforeWork());
		
		dayDto.setTravelFromLeave(oneDaySagHeaderDto.getTravelStartAfterWork());
		dayDto.setTravelFromArrive(oneDaySagHeaderDto.getTravelFinishAfterWork());
		
		dayDto.setMeal1TimeOut(oneDaySagHeaderDto.getMeal1Start());
		dayDto.setMeal1TimeIn(oneDaySagHeaderDto.getMeal1Finish());
		if(oneDaySagHeaderDto.getMeal1Grace() != null) {
			dayDto.setIsApplyGracePeriod1(oneDaySagHeaderDto.getMeal1Grace());
		} else {
			dayDto.setIsApplyGracePeriod1(0);
		}
		if(oneDaySagHeaderDto.getMeal2Wrap() != null) {
			dayDto.setIsApplyWrapPeriod(oneDaySagHeaderDto.getMeal2Wrap());
		} else {
			dayDto.setIsApplyWrapPeriod(0);
		}
		
		dayDto.setMeal2TimeOut(oneDaySagHeaderDto.getMeal2Start());
		dayDto.setMeal2TimeIn(oneDaySagHeaderDto.getMeal2Finish());
		dayDto.setIsHoliday(oneDaySagHeaderDto.getIsHoliday() == 1 ? 1 : 0);
		timecardDayList.add(dayDto);
		if(oneDaySagHeaderDto.getIsHtgCaluculate()!=null && oneDaySagHeaderDto.getIsHtgCaluculate()==1){
			timecardDayList.get(0).setTimecardGrossList(oneDaySagHeaderDto.getTimecardDayList().get(0).getTimecardGrossList());
		}
		crewTimecardDto.setTimecardDayList(timecardDayList);
		crewTimecardDto.setIsHomeState(0);
		List<MessageDto> messageList = new ArrayList<MessageDto>();
//		crewTimecardDto.setIsHolidayFound(oneDaySagHeaderDto.getIsHoliday());
		String isAdjustmentBatch = timecardsDao.checkBatchIsAdjustment(crewTimecardDto.getBatchId());  
		String inActiveExpenses = null;
		if (oneDaySagHeaderDto.getExpenseList() != null && isAdjustmentBatch == null) {
			for (ExpenseDto expenseDto : oneDaySagHeaderDto.getExpenseList()) {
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
		} else if (crewTimecardDto.getTimecardHeaderId() != null && isAdjustmentBatch == null){
			inActiveExpenses = htgCalculationDao.checkExpensesActiveorNot(crewTimecardDto.getTimecardHeaderId());
		}
		if(inActiveExpenses != null) {
			crewTimecardDto.setIsCalcError(1);
			crewTimecardDto.getMessageList().add(new MessageDto(1, "Expenses " + inActiveExpenses + " is inactive."));
		}
		List<MessageDto> errMsg = new ArrayList<>(),warnMsg=new ArrayList<>();
		htgResultDetails = crewTimecardService.computeTimecard(crewTimecardDto);
		if (htgResultDetails != null) {
			
			messageList = crewTimecardDto.getMessageList();
	
			messageList.forEach(a->{if(CommonUtil.nullCheck(a.getIsError())==1){errMsg.add(a);} else if(CommonUtil.nullCheck(a.getIsError())==0) {warnMsg.add(a);}});
			if (errMsg != null && !errMsg.isEmpty()) {
				oneDaySagHeaderDto.setMessageList(errMsg);
				oneDaySagHeaderDto.setIsCalcError(1);
				oneDaySagHeaderDto.setIsMinWageError(crewTimecardDto.getIsMinWageError());
				oneDaySagHeaderDto.setIsExemptWageError(crewTimecardDto.getIsExemptWageError());
			}
			
			oneDaySagHeaderDto.setUpdateDatetime(new Date());
			oneDaySagHeaderDto.setContractId(crewTimecardDto.getContractId());
			oneDaySagHeaderDto.setContractUnionId(crewTimecardDto.getContractUnionId());
			oneDaySagHeaderDto.setContractUnionScheduleId(crewTimecardDto.getScheduleId());
			oneDaySagHeaderDto.setContractUnionScheduleOccupationId(crewTimecardDto.getContractUnionScheduleOccupationId());
			oneDaySagHeaderDto.setIsNdb(crewTimecardDto.getTimecardDayList().get(0).getIsNdb());
			oneDaySagHeaderDto.setNdbStart(crewTimecardDto.getTimecardDayList().get(0).getNdbTimeOut());
			oneDaySagHeaderDto.setNdbEnd(crewTimecardDto.getTimecardDayList().get(0).getNdbTimeIn());
			
			CrewTimecardDayDto tcd = crewTimecardDto.getTimecardDayList().get(0);
			BeanUtils.copyProperties(tcd, timecardDayDto);
			
			if (oneDaySagHeaderDto.getEmployeeId() == null || oneDaySagHeaderDto.getEmployeeId() < 1) {
				// create new Client Employee 
				BeanUtils.copyProperties(oneDaySagHeaderDto, clientEmployee);
				clientEmployee.setSscn(oneDaySagHeaderDto.getSsn());
				clientEmployee.setClientEmployeeId(null);
				clientEmployee.setDeleted(0);
				clientEmployee.setUpdateCount(0);
				clientEmployee.setUpdateDatetime(new Date());
				clientEmployee.setAmEmployeeNumber(oneDaySagHeaderDto.getSsn());
				clientEmployee.setIsCorpInd(0);
				clientEmployee.setSource(ApplicationConstants.ONEDAYSAG);
				clientEmployee = timecardDao.saveOrUpdateClientEmployee(clientEmployee);
				oneDaySagHeaderDto.setEmployeeId(clientEmployee.getClientEmployeeId());
			}
			
			projectEmployeeForTimecardDto = timecardDao.getExistingProjectEmployee(oneDaySagHeaderDto.getEmployeeId(), oneDaySagHeaderDto.getContractId(), oneDaySagHeaderDto.getContractUnionId(), oneDaySagHeaderDto.getContractUnionScheduleId(), oneDaySagHeaderDto.getProjectId());
			
			if (projectEmployeeForTimecardDto == null) {
				// Create Em Project Employee 
				projectEmployee.setIsActive(1);
				oneDaySagHeaderDto.setProjectEmployeeId(null);
				BeanUtils.copyProperties(oneDaySagHeaderDto, projectEmployee);
				projectEmployee.setDeleted(0);
				projectEmployee.setUpdateDatetime(new Date());
				projectEmployee.setClientEmployeeId(oneDaySagHeaderDto.getEmployeeId());
				if (projectEmployee.getHireLocationId() == null || projectEmployee.getHireLocationId() == 0) {
					projectEmployee.setHireLocationId(null);
				}
				if (projectEmployee.getDepartmentId() == null || projectEmployee.getDepartmentId() == 0) {
					projectEmployee.setDepartmentId(null);
				}
				projectEmployee.setSource(ApplicationConstants.ONEDAYSAG);
				projectEmployee = timecardDao.saveOrUpdateProjectEmployee(projectEmployee);
				oneDaySagHeaderDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());
				// Create EmOccupation
				BeanUtils.copyProperties(oneDaySagHeaderDto, projectEmployeeOccupation);
				projectEmployeeOccupation.setOccupationId(null);
				projectEmployeeOccupation.setRateUnits(oneDaySagHeaderDto.getRateUnit());
				projectEmployeeOccupation.setPayRate(oneDaySagHeaderDto.getNegotiationRate());				projectEmployeeOccupation.setHourlyPayRate(oneDaySagHeaderDto.getNegotiationRate().divide(oneDaySagHeaderDto.getGuaranteeHours(), 6, RoundingMode.HALF_UP).setScale(6, RoundingMode.HALF_UP));
				projectEmployeeOccupation.setEffectiveDate(oneDaySagHeaderDto.getStartOfWeek());
				projectEmployeeOccupation.setUpdateDatetime(new Date());
				projectEmployeeOccupation.setDeleted(0);
				projectEmployeeOccupation = timecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
				oneDaySagHeaderDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
				oneDaySagHeaderDto.setOccupationId(projectEmployeeOccupation.getOccupationId());
				oneDaySagHeaderDto.setHourlyPayRate(projectEmployeeOccupation.getHourlyPayRate());
			} else if (projectEmployeeForTimecardDto.getProjectEmployeeId() != null) {
				
				oneDaySagHeaderDto.setProjectEmployeeId(projectEmployeeForTimecardDto.getProjectEmployeeId());
				projectEmployeeOccupationDto = timecardDao.getOccupationDetail(projectEmployeeForTimecardDto.getProjectEmployeeId(), oneDaySagHeaderDto.getContractUnionScheduleOccupationId());
				
				if (projectEmployeeOccupationDto != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0) {
					oneDaySagHeaderDto.setContractUnionScheduleOccupationId(projectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
					oneDaySagHeaderDto.setHourlyPayRate(projectEmployeeOccupationDto.getHourlyPayRate());
					oneDaySagHeaderDto.setOccupationId(projectEmployeeOccupationDto.getOccupationId());
					oneDaySagHeaderDto.setPayRate(projectEmployeeOccupation.getPayRate());
					projectEmployeeOccupation = getEntityById(ProjectEmployeeOccupation.class, projectEmployeeOccupationDto.getOccupationId());
					if(projectEmployeeOccupation != null) {
						projectEmployeeOccupation.setUpdateCount(projectEmployeeOccupation.getUpdateCount() + 1);
						projectEmployeeOccupation.setPayRate(oneDaySagHeaderDto.getNegotiationRate());
						projectEmployeeOccupation.setHourlyPayRate(oneDaySagHeaderDto.getNegotiationRate().divide(oneDaySagHeaderDto.getGuaranteeHours(), 6, RoundingMode.HALF_UP).setScale(6, RoundingMode.HALF_UP));
						 timecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
					}
				} else {
					// Create EmOccupation
					oneDaySagHeaderDto.setOccupationId(null);
					BeanUtils.copyProperties(oneDaySagHeaderDto, projectEmployeeOccupation);
					if (projectEmployeeOccupation.getOccupationId() == null || projectEmployeeOccupation.getOccupationId() < 1) {
						projectEmployeeOccupation.setOccupationId(null);
						projectEmployeeOccupation.setUpdateCount(0);
					} else {
						projectEmployeeOccupation.setUpdateCount(oneDaySagHeaderDto.getUpdateCount() + 1);
					}
					projectEmployeeOccupation.setUpdateDatetime(new Date());
					projectEmployeeOccupation.setRateUnits(oneDaySagHeaderDto.getRateUnit());
					projectEmployeeOccupation.setPayRate(oneDaySagHeaderDto.getNegotiationRate());
					projectEmployeeOccupation.setHourlyPayRate(oneDaySagHeaderDto.getNegotiationRate().divide(oneDaySagHeaderDto.getGuaranteeHours(), 6, RoundingMode.HALF_UP).setScale(6, RoundingMode.HALF_UP));
					projectEmployeeOccupation.setEffectiveDate(oneDaySagHeaderDto.getStartOfWeek());
					projectEmployeeOccupation.setDeleted(0);
					
					projectEmployeeOccupation.setUpdateDatetime(new Date());
					projectEmployeeOccupation = timecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
					oneDaySagHeaderDto.setOccupationId(projectEmployeeOccupation.getOccupationId());
					oneDaySagHeaderDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
					oneDaySagHeaderDto.setHourlyPayRate(projectEmployeeOccupation.getHourlyPayRate());
				}
			}
			
			BeanUtils.copyProperties(oneDaySagHeaderDto, timecardHeaderDto);
			if (oneDaySagHeaderDto.getIsSickTimeAccrual() == 1) {
				timecardHeaderDto.setIsSickTimeAccrual(1);
			} else {
				timecardHeaderDto.setIsSickTimeAccrual(0);
			}
			
			//Concurrency Check
			if (timecardHeaderDto.getTimecardHeaderId() != null && timecardHeaderDto.getTimecardHeaderId() > 0) {
				
				timecardHeader = getEntityById(TimecardHeader.class, timecardHeaderDto.getTimecardHeaderId());
				checkConcurrencyControl(timecardHeader.getUpdateCount(), timecardHeaderDto.getUpdateCount());
			}
			
			List<String> otherPayCodeList = new ArrayList<String>();
			
			// Set up Other Pay details
			if (oneDaySagHeaderDto.getIsWet() == 1) {
				otherPayCodeList.add(ApplicationConstants.WET);
				timecardDayDto.setIsWet(1);
			} else {
				timecardDayDto.setIsWet(0);
			}
			if (oneDaySagHeaderDto.getIsDust() == 1) {
				otherPayCodeList.add(ApplicationConstants.DUST);
				timecardDayDto.setIsDust(1);
			} else {
				timecardDayDto.setIsDust(0);
			}
			if (oneDaySagHeaderDto.getIsSmoke() == 1) {
				otherPayCodeList.add(ApplicationConstants.SMOKE);
				timecardDayDto.setIsSmoke(1);
			} else {
				timecardDayDto.setIsSmoke(0);
			}
			if (oneDaySagHeaderDto.getIsSnow() == 1) {
				otherPayCodeList.add(ApplicationConstants.SNOW);
				timecardDayDto.setIsSnow(1);
			} else {
				timecardDayDto.setIsSnow(0);
			}
			if (oneDaySagHeaderDto.getIsWig() == 1) {
				otherPayCodeList.add(ApplicationConstants.WIG);
				timecardDayDto.setIsWig(1);
			} else {
				timecardDayDto.setIsWig(0);
			}
			if (oneDaySagHeaderDto.getIsMakeUp() == 1) {
				otherPayCodeList.add(ApplicationConstants.MAKEUP);
				timecardDayDto.setIsMakeup(1);
			} else {
				timecardDayDto.setIsMakeup(0);
			}
			if (oneDaySagHeaderDto.getIsPhotoDouble() == 1) {
				otherPayCodeList.add(ApplicationConstants.PHOTODBL);
				timecardDayDto.setIsPhotoDouble(1);
			}else {
				timecardDayDto.setIsPhotoDouble(0);
			}
			if (oneDaySagHeaderDto.getBump() != null && oneDaySagHeaderDto.getBump().compareTo(BigDecimal.ZERO) > 0) {
				otherPayCodeList.add(ApplicationConstants.BUMP);
			}
			if (oneDaySagHeaderDto.getAllowance() != null && oneDaySagHeaderDto.getAllowance().compareTo(BigDecimal.ZERO) > 0) {
				otherPayCodeList.add(ApplicationConstants.ALLOW);
			}
			if (oneDaySagHeaderDto.getAdjustment() != null && oneDaySagHeaderDto.getAdjustment().compareTo(BigDecimal.ZERO) > 0) {
				otherPayCodeList.add(ApplicationConstants.ADJUST);
			}
			if (oneDaySagHeaderDto.getAdditionalSpot() != null && oneDaySagHeaderDto.getAdditionalSpot().compareTo(BigDecimal.ZERO) > 0) {
				otherPayCodeList.add(ApplicationConstants.ADDSPOT);
			}
			if (oneDaySagHeaderDto.getIntegrationFee() != null && oneDaySagHeaderDto.getIntegrationFee().compareTo(BigDecimal.ZERO) > 0) {
				otherPayCodeList.add(ApplicationConstants.INTEG);
			}
			if (oneDaySagHeaderDto.getForeignUse() != null && oneDaySagHeaderDto.getForeignUse().compareTo(BigDecimal.ZERO) > 0) {
				otherPayCodeList.add(ApplicationConstants.FOREIGN);
			}
			
			List<TimecardOtherPayDto> timecardOtherPayList = new ArrayList<TimecardOtherPayDto>();
			BigDecimal totalOtBump = BigDecimal.ZERO;
			BigDecimal otherPayNp = BigDecimal.ZERO;
			if (otherPayCodeList != null) {
				
				for (String otherPayCode : otherPayCodeList) {
					timecardOtherPayDto = new TimecardOtherPayDto();
					otherPayScaleRateData = new OtherPayScaleRateData();
					
					otherPayScaleRateData = oneDaySagTimecardDao.getBatchOtherPayDefAndAssignment(otherPayCode, oneDaySagHeaderDto.getLocationId(), oneDaySagHeaderDto.getContractUnionScheduleOccupationId(), oneDaySagHeaderDto.getContractUnionId(),
							oneDaySagHeaderDto.getClientId(), oneDaySagHeaderDto.getContractId(), oneDaySagHeaderDto.getContractUnionScheduleId(), oneDaySagHeaderDto.getContractType(), oneDaySagHeaderDto.getBatchId());
					
					if (otherPayScaleRateData != null) {
						BeanUtils.copyProperties(otherPayScaleRateData, timecardOtherPayDto);
												
						if (otherPayCode == ApplicationConstants.BUMP) {
							timecardOtherPayDto.setOtherPayQuantity(BigDecimal.ZERO);
							timecardOtherPayDto.setOtherPayTotalGross(oneDaySagHeaderDto.getBump());
							timecardDayDto.setBump(oneDaySagHeaderDto.getBump());
						} else if (otherPayCode == ApplicationConstants.ALLOW) {
							timecardOtherPayDto.setOtherPayQuantity(BigDecimal.ZERO);
							timecardOtherPayDto.setOtherPayTotalGross(oneDaySagHeaderDto.getAllowance());
							timecardDayDto.setAllowance(oneDaySagHeaderDto.getAllowance());
						} else if (otherPayCode == ApplicationConstants.ADJUST) {
							timecardOtherPayDto.setOtherPayQuantity(BigDecimal.ZERO);
							timecardOtherPayDto.setOtherPayTotalGross(oneDaySagHeaderDto.getAdjustment());
							timecardDayDto.setOtherAdjustment(oneDaySagHeaderDto.getAdjustment());
						} else {
							if (otherPayCode == ApplicationConstants.ADDSPOT) {
								timecardOtherPayDto.setOtherPayQuantity(oneDaySagHeaderDto.getAdditionalSpot());
								timecardDayDto.setIsAdditionalSpot(oneDaySagHeaderDto.getAdditionalSpot().intValueExact());
							} else if (otherPayCode == ApplicationConstants.INTEG) {
								timecardOtherPayDto.setOtherPayQuantity(oneDaySagHeaderDto.getIntegrationFee());
								timecardDayDto.setIsIntegration(oneDaySagHeaderDto.getIntegrationFee().intValueExact());
							} else if (otherPayCode == ApplicationConstants.FOREIGN) {
								timecardOtherPayDto.setOtherPayQuantity(oneDaySagHeaderDto.getForeignUse());
								timecardDayDto.setIsForeignUse(oneDaySagHeaderDto.getForeignUse().intValueExact());
							} else {
								timecardOtherPayDto.setOtherPayQuantity(BigDecimal.ONE);
							}
							if (otherPayScaleRateData.getIsPayUsingOccScaleRate() == 1) {
								//if the units are 'number of daily rates', mult by that
								if (otherPayScaleRateData.getContractScaleRate().compareTo(BigDecimal.ZERO) <= 0) {
									otherPayScaleRateData.setContractScaleRate(BigDecimal.ONE);
								}
								timecardOtherPayDto.setOtherPayTotalGross(oneDaySagHeaderDto.getNegotiationRate().multiply(timecardOtherPayDto.getOtherPayQuantity()).multiply(otherPayScaleRateData.getContractScaleRate()));// change
							} else {
								//otherwise, mult units * other-pay scale rate
								timecardOtherPayDto.setOtherPayTotalGross(otherPayScaleRateData.getContractScaleRate().multiply(timecardOtherPayDto.getOtherPayQuantity()));// change
							}
						}
						
						//if this otherpay affects the OT rate, add it to totalBumps
						if (totalOtBump.compareTo(BigDecimal.ZERO) <= 0  && otherPayScaleRateData.getIsAffectsOtRate() == 1) {
							totalOtBump = totalOtBump.add(timecardDayDto.getBump().add(otherPayScaleRateData.getContractScaleRate())); 
						}
						if (otherPayNp.compareTo(BigDecimal.ZERO)  <= 0 && otherPayScaleRateData.getIsAffectsNightPremiumForContract() == 1 || otherPayScaleRateData.getIsAffectsNightPremium() == 1) {
							otherPayNp = otherPayNp.add(timecardDayDto.getBump().add(otherPayScaleRateData.getContractScaleRate()));
						}
						timecardOtherPayDto.setOtherPayRate(otherPayScaleRateData.getContractScaleRate());
						timecardHeaderDto.setTotalOtherPay(timecardHeaderDto.getTotalOtherPay().add(timecardOtherPayDto.getOtherPayQuantity()));// change
						timecardOtherPayDto.setIsSession(otherPayScaleRateData.getIsOtherPay());
						
						timecardOtherPayList.add(timecardOtherPayDto);
					}
				}
			}
			if (totalOtBump.compareTo(BigDecimal.ZERO) > 0 || otherPayNp.compareTo(BigDecimal.ZERO) > 0) {
				// change the ot rate for each line
				CrewTimecardDayDto timecadDay = crewTimecardDto.getTimecardDayList().get(0);
				HtgOtRule otRule = 	htgResultDetails.getOtRules().get(timecadDay.getGridDate());
				BigDecimal hours = oneDaySagHeaderDto.getGuaranteeHours();
				
				if (otRule != null) {
					hours = HtgServiceHelper.calculateHours(otRule, "D", hours);	
				}

				BigDecimal newRate = oneDaySagHeaderDto.getNegotiationRate().add(totalOtBump).divide(oneDaySagHeaderDto.getGuaranteeHours(), 6, RoundingMode.HALF_UP).setScale(6, RoundingMode.HALF_UP);
				
				CrewTimecardDayDto tcdDto = new CrewTimecardDayDto();
				tcdDto = crewTimecardDto.getTimecardDayList().get(0);
				if (tcdDto != null) {
					for (TimecardGrossDto tcg : tcdDto.getTimecardGrossList()) {
						if (tcg.getMultiplier().compareTo(new BigDecimal(100)) > 0 && ((tcg.getPayTypeCode().equalsIgnoreCase("REG") && htgResultDetails.getIsSundayDay7() == 0) || tcg.getPayTypeCode().equalsIgnoreCase("OREG")) 
								&& !(tcdDto.getIsHoliday() == 1 && tcg.getPayTypeCode().equalsIgnoreCase("REG")) && totalOtBump.compareTo(BigDecimal.ZERO) > 0) {
							tcg.setHourlyOtRate(newRate);
							tcg.setHourlyPayRate(newRate);
							crewTimecardDto.setTotalGross(crewTimecardDto.getTotalGross().subtract(tcg.getGross()));
							tcg.setGross((tcg.getMultiplier().divide(new BigDecimal(100), 2)).multiply(newRate.multiply(tcg.getHours()).setScale(2, RoundingMode.HALF_UP)));
							crewTimecardDto.setTotalGross(crewTimecardDto.getTotalGross().add(tcg.getGross()));
						}
						if (tcg.getPayTypeCode().equalsIgnoreCase("NP") && otherPayNp != null && otherPayNp.compareTo(BigDecimal.ZERO) > 0) {
							// Get NP details
							List<HtgNpRuleDetail> npRuleDetails = new ArrayList<HtgNpRuleDetail>();
							npRuleDetails = htgCalculationDao.getNpRuleDetails(tcdDto.getNpRuleId());
							BigDecimal hourlyPayRate = tcd.getPayRate().add(otherPayNp).divide(tcd.getGuaranteeHours(), 4, RoundingMode.HALF_UP);
							BigDecimal tempGross = BigDecimal.ZERO;
							for (HtgNpRuleDetail npDetail : npRuleDetails) {
								
								if (tcd.getNpDetails().containsKey(npDetail.getNightPremiumDetailId())) {
									
									List<HtgDayPunchData> calculatedPunchList = tcd.getNpDetails().get(npDetail.getNightPremiumDetailId());
									if(calculatedPunchList != null && !calculatedPunchList.isEmpty()) {
										for (HtgDayPunchData punchData : calculatedPunchList) {
											if (punchData != null) {

												BigDecimal start = BigDecimal.ZERO;
												BigDecimal end = BigDecimal.ZERO;
												BigDecimal percentage = npDetail.getPremiumPercentage().add(MULTIPLIER_100X);
												BigDecimal temp = BigDecimal.ZERO;
												BigDecimal diff = BigDecimal.ZERO;

												if (punchData.getStartTime().compareTo(npDetail.getWorkDayStartBegin()) >= 0) {
													start = punchData.getStartTime();
												} else {
													start = npDetail.getWorkDayStartBegin();
												}

												if (punchData.getEndTime().compareTo(npDetail.getWorkDayStartEnd()) >= 0) {
													end = npDetail.getWorkDayStartEnd();
												} else {
													end = punchData.getEndTime();
												}

												temp = end.subtract(start);

												if (temp.compareTo(BigDecimal.ZERO) > 0) {
													if (npDetail.getIsPayAt1xOnly() == 0) {
														temp = temp.multiply(punchData.getMultiplier());
														temp = temp.divide(MULTIPLIER_100X, 4, RoundingMode.HALF_UP);
													}
												}

												temp = temp.multiply(hourlyPayRate);

												diff = temp.multiply(percentage).divide(MULTIPLIER_100X, 4, RoundingMode.HALF_UP);
												diff = diff.subtract(temp);
												tempGross = tempGross.add(diff);

												if (punchData.getMultiplier().compareTo(MULTIPLIER_100X) == 0) {
													tcd.setNp1xAmount(tcd.getNp1xAmount().add(diff));
												}
											}
										}
									}
								}
							}
							tcg.setGross(tempGross);
							tcd.setNpAmount(tempGross);
							tcg.setPayRate(hourlyPayRate);
						}
					}
				}
			}
			// Set up Expense Details 
			List<ExpenseDefDto> expenseCodeList = new ArrayList<ExpenseDefDto>();
			ExpenseDefDto expenseDef = new ExpenseDefDto();
			
			if ((oneDaySagHeaderDto.getMiles() != null && oneDaySagHeaderDto.getMiles().compareTo(BigDecimal.ZERO) > 0) || (oneDaySagHeaderDto.getMileage() != null && oneDaySagHeaderDto.getMileage().compareTo(BigDecimal.ZERO) > 0)) {
				expenseDef.setExpenseCode("MIL");
				expenseDef.setUnits(oneDaySagHeaderDto.getMiles());
				expenseDef.setValue(oneDaySagHeaderDto.getMileage());
				expenseCodeList.add(expenseDef);
			}
			if ((oneDaySagHeaderDto.getIsAuto() != null && oneDaySagHeaderDto.getIsAuto() == 1) || (oneDaySagHeaderDto.getAuto() != null && oneDaySagHeaderDto.getAuto().compareTo(BigDecimal.ZERO) > 0)) {
				expenseDef = new ExpenseDefDto();
				expenseDef.setExpenseCode("CAR");
				expenseDef.setUnits(new BigDecimal(oneDaySagHeaderDto.getIsAuto()));
				expenseDef.setValue(oneDaySagHeaderDto.getAuto());
				expenseCodeList.add(expenseDef);
			}
			if (oneDaySagHeaderDto.getWardrobe() != null && oneDaySagHeaderDto.getWardrobe().compareTo(BigDecimal.ZERO) > 0) {
				expenseDef = new ExpenseDefDto();
				expenseDef.setExpenseCode("WARD");
				expenseDef.setUnits(BigDecimal.ZERO);
				expenseDef.setValue(oneDaySagHeaderDto.getWardrobe());
				expenseCodeList.add(expenseDef);
			}
			if (oneDaySagHeaderDto.getProps()!=null && oneDaySagHeaderDto.getProps().compareTo(BigDecimal.ZERO) > 0) {
				expenseDef = new ExpenseDefDto();
				expenseDef.setExpenseCode("PROP");
				expenseDef.setUnits(BigDecimal.ZERO);
				expenseDef.setValue(oneDaySagHeaderDto.getProps());
				expenseCodeList.add(expenseDef);
			}
			List<ExpenseDto> expenseList = new ArrayList<ExpenseDto>();
			ExpenseScaleRateData expenseDefinitions = new ExpenseScaleRateData();
			if (expenseCodeList != null && !expenseCodeList.isEmpty()) {
				
				ExpenseDto expenseDefinitionDto = new ExpenseDto();
				
				for (ExpenseDefDto expenseCode : expenseCodeList) {
					
					expenseDefinitions = oneDaySagTimecardDao.getExpenseDefAndAssignmentList(oneDaySagHeaderDto.getClientId(), expenseCode.getExpenseCode(), null, 
							oneDaySagHeaderDto.getContractUnionScheduleOccupationId(), oneDaySagHeaderDto.getContractUnionId(), oneDaySagHeaderDto.getContractId(), oneDaySagHeaderDto.getBatchId(), crewTimecardDto.getScheduleId(), oneDaySagHeaderDto.getContractType());
					
					if (expenseDefinitions != null) {
						
						if(expenseDefinitions.getIsActive() != null && expenseDefinitions.getIsActive() == 0 && isAdjustmentBatch == null) {
							crewTimecardDto.setIsCalcError(1);
							crewTimecardDto.getMessageList().add(new MessageDto(0, "Expenses " + expenseCode.getExpenseCode() + " is inactive. it will not save into system"));
							continue;
						}
						
						expenseDefinitionDto = new ExpenseDto();
						BeanUtils.copyProperties(expenseDefinitions, expenseDefinitionDto);
						
						expenseDefinitionDto.setDeleted(0);
						expenseDefinitionDto.setUpdateCount(oneDaySagHeaderDto.getUpdateCount());
						expenseDefinitionDto.setUpdateUser(oneDaySagHeaderDto.getUpdateUser());
						expenseDefinitionDto.setExpenseCode(expenseCode.getExpenseCode());
						expenseDefinitionDto.setExpenseQuantity(expenseCode.getUnits());
						if (expenseCode.getExpenseCode().equals("MIL")) {
							if (CommonUtil.nullCheck(oneDaySagHeaderDto.getTimecardHeaderId()) != 0) {
								if (expenseDao.getMileageDetails(oneDaySagHeaderDto.getTimecardHeaderId())) {
									continue;
								}
							}
							if (oneDaySagHeaderDto.getMiles() == null) {
								expenseDefinitionDto.setExpenseTaxable(oneDaySagHeaderDto.getMileage());
							} else {
									expenseDefinitionDto.setExpenseTaxable(oneDaySagHeaderDto.getMiles().multiply(expenseDefinitions.getScaleRate()));
							}
						} else if (expenseCode.getExpenseCode().equals("CAR") && oneDaySagHeaderDto.getIsAuto() == 1 && (oneDaySagHeaderDto.getAuto() == null || oneDaySagHeaderDto.getAuto().compareTo(BigDecimal.ZERO) == 0)) {
							expenseDefinitionDto.setExpenseTaxable(expenseDefinitions.getScaleRate());
							expenseDefinitionDto.setExpenseRate(expenseDefinitions.getScaleRate());
						} else {
							expenseDefinitionDto.setExpenseTaxable(expenseCode.getValue());
							expenseDefinitionDto.setExpenseRate(expenseCode.getValue());
							BigDecimal rate = expenseCode.getValue().setScale(6,  RoundingMode.UP);
							if (oneDaySagHeaderDto.getIsAuto() == 1 && expenseDefinitions.getScaleRate().compareTo(rate) > 0) {
								messageList.add(new MessageDto(1, "Rate ("+ rate +") cannot be less than Contract Scale Rate ("+ expenseDefinitions.getScaleRate() +")"));
								oneDaySagHeaderDto.setMessageList(messageList);
								oneDaySagHeaderDto.setIsCalcError(1);
							}
						}
						
						if (!expenseCode.getExpenseCode().equals("CAR")) {
								expenseDefinitionDto.setExpenseRate(expenseDefinitions.getScaleRate());
							
						}
						expenseDefinitionDto.setExpenseDate(timecardHeaderDto.getStartOfWeek());
						expenseDefinitionDto.setLocationId(oneDaySagHeaderDto.getLocationId());
						expenseDefinitionDto.setProjectLocationId(oneDaySagHeaderDto.getProjectLocationId());
						expenseDefinitionDto.setTk1Allow(1);
						expenseDefinitionDto.setTk2Allow(1);
						expenseDefinitionDto.setTk3Allow(1);
						expenseDefinitionDto.setTk4Allow(1);
						expenseDefinitionDto.setTk5Allow(1);
						expenseDefinitionDto.setTk6Allow(1);
						expenseDefinitionDto.setTk7Allow(1);
						expenseDefinitionDto.setTk8Allow(1);
						expenseDefinitionDto.setTk9Allow(1);
						expenseDefinitionDto.setTk10Allow(1);
						
						expenseDefinitionDto.setTk1Value(StringUtils.isBlank(expenseDefinitions.getTk1Value()) ? null : expenseDefinitions.getTk1Value());
						expenseDefinitionDto.setTk2Value(StringUtils.isBlank(expenseDefinitions.getTk2Value()) ? null : expenseDefinitions.getTk2Value());
						expenseDefinitionDto.setTk3Value(StringUtils.isBlank(expenseDefinitions.getTk3Value()) ? null : expenseDefinitions.getTk3Value());
						expenseDefinitionDto.setTk4Value(StringUtils.isBlank(expenseDefinitions.getTk4Value()) ? null : expenseDefinitions.getTk4Value());
						expenseDefinitionDto.setTk5Value(StringUtils.isBlank(expenseDefinitions.getTk5Value()) ? null : expenseDefinitions.getTk5Value());
						expenseDefinitionDto.setTk6Value(StringUtils.isBlank(expenseDefinitions.getTk6Value()) ? null : expenseDefinitions.getTk6Value());
						expenseDefinitionDto.setTk7Value(StringUtils.isBlank(expenseDefinitions.getTk7Value()) ? null : expenseDefinitions.getTk7Value());
						expenseDefinitionDto.setTk8Value(StringUtils.isBlank(expenseDefinitions.getTk8Value()) ? null : expenseDefinitions.getTk8Value());
						expenseDefinitionDto.setTk9Value(StringUtils.isBlank(expenseDefinitions.getTk9Value()) ? null : expenseDefinitions.getTk9Value());
						expenseDefinitionDto.setTk10Value(StringUtils.isBlank(expenseDefinitions.getTk10Value()) ? null : expenseDefinitions.getTk10Value());
						
						expenseDefinitionDto.setTimecardHeaderId(oneDaySagHeaderDto.getTimecardHeaderId());
						expenseDefinitionDto.setBatchId(oneDaySagHeaderDto.getBatchId());
						expenseDefinitionDto.setExpenseDefinitionId(expenseDefinitions.getExpenseDefinitionId());
						
						expenseList.add(expenseDefinitionDto);
					}
				}
			}
			
			if (timecardHeaderDto.getStartOfWeek() != null) {
				Date startOfWeek = DateUtil.parseDate(timecardHeaderDto.getStartOfWeek());
				
				Calendar cal = Calendar.getInstance();
				cal.setTime(startOfWeek);
			    Integer dayOftheYear = cal.get(Calendar.DAY_OF_YEAR); // Dy
			    Integer weekOfStartOfweek = cal.get(Calendar.WEEK_OF_YEAR); //Wk
			    Integer yearOfStartOfweek = cal.get(Calendar.YEAR);
				Integer monthOfStartOfweek = cal.get(Calendar.MONTH) + 1;
				Integer dayOfStartOfweek = cal.get(Calendar.DAY_OF_MONTH);
				Integer quarterOfStartOfweek = ((monthOfStartOfweek-1)/3) + 1;
			    
				timecardHeaderDto.setWorkPeriodD(yearOfStartOfweek * 1000 + dayOftheYear);
				timecardHeaderDto.setWorkPeriodW(yearOfStartOfweek * 100 + weekOfStartOfweek);
				timecardHeaderDto.setWorkPeriodBW((int) (yearOfStartOfweek * 100 + java.lang.Math.floor(weekOfStartOfweek / 2)));
				timecardHeaderDto.setWorkPeriodSM(yearOfStartOfweek * 100 + (dayOfStartOfweek <= 15 ? (monthOfStartOfweek * 2) - 1 : monthOfStartOfweek * 2));
				timecardHeaderDto.setWorkPeriodM(yearOfStartOfweek * 100 + monthOfStartOfweek);
				timecardHeaderDto.setWorkPeriodQ(yearOfStartOfweek * 100 + quarterOfStartOfweek);
				timecardHeaderDto.setWorkPeriodSA(yearOfStartOfweek * 100 + (monthOfStartOfweek < 7 ? 1 : 2));
				timecardHeaderDto.setWorkPeriodA(yearOfStartOfweek);
			}
			BeanUtils.copyProperties(timecardHeaderDto, timecardHeader);
			
			//create new/update TCH
			if (timecardHeaderDto.getTimecardHeaderId() == null || timecardHeaderDto.getTimecardHeaderId() < 1) {
				timecardHeader.setTimecardHeaderId(null);
				timecardHeader.setUpdateCount(0);
				timecardHeader.setCreatedBy(timecardHeaderDto.getUpdateUser());
				timecardHeader.setCreateDatetime(new Date());
			} else {
				timecardHeader.setUpdateCount(timecardHeaderDto.getUpdateCount() + 1);
			}
			timecardHeader.setPayRate(oneDaySagHeaderDto.getNegotiationRate());
			timecardHeader.setGuaranteeDays(0);
			timecardHeader.setUpdateDatetime(new Date());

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
			if (oneDaySagHeaderDto.getTaxFrequency() != null && !oneDaySagHeaderDto.getTaxFrequency().equals(ApplicationConstants.EMPTY_STRING)) {
				timecardHeader.setPayFrequency(oneDaySagHeaderDto.getTaxFrequency());
			}
			timecardHeader.setIsAuto(oneDaySagHeaderDto.getIsAuto());
			timecardHeader.setHourlyPayRate(timecardHeader.getPayRate().divide(tcd.getGuaranteeHours(), 6, RoundingMode.HALF_UP));
			timecardHeader = timecardDao.saveOrUpdateTimecardHeader(timecardHeader);
			oneDaySagHeaderDto.setTimecardHeaderId(timecardHeader.getTimecardHeaderId());
			BeanUtils.copyProperties(timecardHeader, oneDaySagHeaderDto);
			
			//create new/update TCD
			if (timecardHeader != null) {
				
				// Delete Previous Day details
				timecardDao.updateTimecardDay(timecardHeader.getTimecardHeaderId());
				
				BeanUtils.copyProperties(oneDaySagHeaderDto, timecardDayDto);
				
				if (crewTimecardDto.getIsHolidayFound() == 1) {
					timecardDayDto.setIsHoliday(tcd.getIsHoliday() == 1 ? 1 : 0);
					timecardDayDto.setIsContractUnionHoliday(tcd.getIsContractUnionHoliday() == 1 ? 1 : 0);
				} else {
					timecardDayDto.setIsHoliday(0);
				}
				
				timecardDayDto.setPayRate(oneDaySagHeaderDto.getNegotiationRate());
				timecardDayDto.setIsApplyGracePeriod1(oneDaySagHeaderDto.getMeal1Grace());
				timecardDayDto.setIsApplyGracePeriod2(oneDaySagHeaderDto.getMeal1Grace());
				timecardDayDto.setIsApplyWrapPeriod(oneDaySagHeaderDto.getMeal2Wrap());
				BeanUtils.copyProperties(timecardDayDto, timecardDay);
				
				timecardDay.setUpdateUser(oneDaySagHeaderDto.getUpdateUser());
				timecardDay.setGridDate(oneDaySagHeaderDto.getStartOfWeek());
				//timecardDay.setWorkStatus(StringUtils.isBlank(oneDaySagHeaderDto.getWorkStatus()) ? "Work" : oneDaySagHeaderDto.getWorkStatusDescription());
				timecardDay.setGridIndex(0);
				
				timecardDay.setNdbTimeOut(oneDaySagHeaderDto.getNdbStart());
				timecardDay.setNdbTimeIn(oneDaySagHeaderDto.getNdbEnd());
				
				timecardDay.setTimeIn(oneDaySagHeaderDto.getWorkStartingTime());
				timecardDay.setTimeOut(oneDaySagHeaderDto.getWorkEndTime());
				
				timecardDay.setTravelToLeave(oneDaySagHeaderDto.getTravelStartBeforeWork());
				timecardDay.setTravelToArrive(oneDaySagHeaderDto.getTravelFinishBeforeWork());
				
				timecardDay.setTravelFromLeave(oneDaySagHeaderDto.getTravelStartAfterWork());
				timecardDay.setTravelFromArrive(oneDaySagHeaderDto.getTravelFinishAfterWork());
				
				timecardDay.setMeal1TimeOut(oneDaySagHeaderDto.getMeal1Start());
				timecardDay.setMeal1TimeIn(oneDaySagHeaderDto.getMeal1Finish());
				
				timecardDay.setMeal2TimeOut(oneDaySagHeaderDto.getMeal2Start());
				timecardDay.setMeal2TimeIn(oneDaySagHeaderDto.getMeal2Finish());
				timecardDay.setOtherAdjustment(oneDaySagHeaderDto.getAdjustment());
				timecardDay.setGridWorkDayNumber(tcd.getGridConsecutiveDay());
				timecardDay.setGridDayOfWeek(tcd.getGridDayNumber());
				timecardDay.setIsPhotoDouble(oneDaySagHeaderDto.getIsPhotoDouble());
				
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


				if(tcd.getSohRuleId() != null && tcd.getSohRuleId() > 0) {
					timecardDay.setSohRuleId(tcd.getSohRuleId());
					timecardDay.setSohRuleName(tcd.getSohRuleName());
				}

				timecardDay.setHourlyPayRate(oneDaySagHeaderDto.getNegotiationRate().divide(tcd.getGuaranteeHours(), 6, RoundingMode.HALF_UP));
				timecardDay = timecardDao.saveOrUpdateTimecardDay(timecardDay);
			}
			
			if (oneDaySagHeaderDto.getTimecardHeaderId() != null && oneDaySagHeaderDto.getTimecardHeaderId() > 0) {
				//delete Existing 
				oneDaySagTimecardDao.deletePreviousOtherPay(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getUpdateUser(), timecardDay.getTimecardDayId());
			}
			
			// Save Other pay details
			if (timecardOtherPayList != null && !timecardOtherPayList.isEmpty()) {
				
				for (TimecardOtherPayDto otherPayDto : timecardOtherPayList) {
					
					timecardOtherPay = new TimecardOtherPay();
					BeanUtils.copyProperties(otherPayDto, timecardOtherPay);
					
					timecardOtherPay.setOtherPayDate(oneDaySagHeaderDto.getStartOfWeek());
					timecardOtherPay.setTimecardHeaderId(oneDaySagHeaderDto.getTimecardHeaderId());
					timecardOtherPay.setTimecardOtherPayId(null);
					timecardOtherPay.setUpdateCount(0);
					timecardOtherPay.setDeleted(0);
					timecardOtherPay.setTimecardDayId(null);
					timecardOtherPay.setTk1Value(StringUtils.isBlank(timecardOtherPay.getTk1Value()) ? null : timecardOtherPay.getTk1Value());
					timecardOtherPay.setTk2Value(StringUtils.isBlank(timecardOtherPay.getTk2Value()) ? null : timecardOtherPay.getTk2Value());
					timecardOtherPay.setTk3Value(StringUtils.isBlank(timecardOtherPay.getTk3Value()) ? null : timecardOtherPay.getTk3Value());
					timecardOtherPay.setTk4Value(StringUtils.isBlank(timecardOtherPay.getTk4Value()) ? null : timecardOtherPay.getTk4Value());
					timecardOtherPay.setTk5Value(StringUtils.isBlank(timecardOtherPay.getTk5Value()) ? null : timecardOtherPay.getTk5Value());
					timecardOtherPay.setTk6Value(StringUtils.isBlank(timecardOtherPay.getTk6Value()) ? null : timecardOtherPay.getTk6Value());
					timecardOtherPay.setTk7Value(StringUtils.isBlank(timecardOtherPay.getTk7Value()) ? null : timecardOtherPay.getTk7Value());
					timecardOtherPay.setTk8Value(StringUtils.isBlank(timecardOtherPay.getTk8Value()) ? null : timecardOtherPay.getTk8Value());
					timecardOtherPay.setTk9Value(StringUtils.isBlank(timecardOtherPay.getTk9Value()) ? null : timecardOtherPay.getTk9Value());
					timecardOtherPay.setTk10Value(StringUtils.isBlank(timecardOtherPay.getTk10Value()) ? null : timecardOtherPay.getTk10Value());
					
					if (timecardOtherPay.getPaymentTypeId() == null || timecardOtherPay.getPaymentTypeId() == 0) {
						timecardOtherPay.setPaymentTypeId(null);
					}
					if (timecardOtherPay.getTimecardDayId() == null || timecardOtherPay.getTimecardDayId() == 0) {
						timecardOtherPay.setTimecardDayId(null);
					}
					oneDaySagTimecardDao.saveOrUpdateTimecardOtherPay(timecardOtherPay); 
				}
			}
			// delete TCG
			timecardIoService.deleteTimecardGross(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getUpdateUser());
			
			if (crewTimecardDto.getTimecardDayList().get(0).getTimecardGrossList() != null && !crewTimecardDto.getTimecardDayList().get(0).getTimecardGrossList().isEmpty()) {
				List<TimecardGrossDto> grossList = crewTimecardDto.getTimecardDayList().get(0).getTimecardGrossList();
			   // Insert new TCG
				
				for (TimecardGrossDto grossDto : grossList) {
					
					timecardGross = new TimecardGross();
					OneDayPayAssignmentDto oneDayPayAssignmentDto = new OneDayPayAssignmentDto();
					OneDayPayAssignmentDto oneDayAssignmentDto = new OneDayPayAssignmentDto();
					grossDto.setTimecardHeaderId(oneDaySagHeaderDto.getTimecardHeaderId());
					grossDto.setTimecardDayId(timecardDay.getTimecardDayId());
					grossDto.setContractId(oneDaySagHeaderDto.getContractId());
					grossDto.setUnionId(oneDaySagHeaderDto.getUnionId());
					grossDto.setUnionLocalId(oneDaySagHeaderDto.getUnionLocalId());
					grossDto.setProjectEmployeeId(oneDaySagHeaderDto.getProjectEmployeeId());
					grossDto.setProjectLocationId(oneDaySagHeaderDto.getProjectLocationId());
					grossDto.setContractUnionScheduleOccupationId(oneDaySagHeaderDto.getContractUnionScheduleOccupationId());
					grossDto.setOccupationId(oneDaySagHeaderDto.getOccupationId());
					grossDto.setWorkState(oneDaySagHeaderDto.getWorkState());
					grossDto.setLocationId(oneDaySagHeaderDto.getLocationId());
					
					if (oneDaySagHeaderDto.getLocationId() == null || oneDaySagHeaderDto.getLocationId() == 0) {
						grossDto.setLocationId(null);
					}
					
					grossDto.setIsHoliday(oneDaySagHeaderDto.getIsHoliday() == 1 ? 1 : 0);
					grossDto.setIsHideRate(grossDto.getIsHideRate() == null ? 0 : 1);
					grossDto.setIsMultiple(grossDto.getIsMultiple() == null ? 0 : 1);
					grossDto.setIsMisc(grossDto.getIsMisc() == null ? 0 : 1);
					grossDto.setIsExpense(grossDto.getIsExpense() == null ? 0 : 1);
					grossDto.setIsOtherPay(grossDto.getIsOtherPay() == null ? 0 : 1);
					grossDto.setIsOverrideSickTimeHours(grossDto.getIsOverrideSickTimeHours() == null ? 0 : 1);
					grossDto.setIsOverridePayAmount(grossDto.getIsOverridePayAmount() == null ? 0 : 1);
					grossDto.setIsUsage(grossDto.getIsUsage() == null ? 0 : 1);
					grossDto.setIsBillable(grossDto.getIsBillable() == null ? 0 : 1);
					grossDto.setIsCommissionable(grossDto.getIsCommissionable() == null ? 0 : 1);
					grossDto.setSortOrder(grossDto.getSortOrder() == null ? 0 : 1);
					grossDto.setDeleted(0);
					grossDto.setUpdateCount(0);
					grossDto.setUpdateDatetime(new Date());
					grossDto.setUpdateUser(oneDaySagHeaderDto.getUpdateUser());
					grossDto.setWorkStartDate(timecardDay.getGridDate());
					grossDto.setWorkEndDate(timecardDay.getGridDate());
					
					if (grossDto.getMultiplier().compareTo(new BigDecimal(1000)) < 0) {
						grossDto.setScale(grossDto.getMultiplier().divide(new BigDecimal(100), 4, RoundingMode.HALF_UP));
					} else {
						grossDto.setScale(BigDecimal.ONE);
					}
					
					// read Gross TK Values
					oneDayPayAssignmentDto.setPayCode(grossDto.getPayTypeCode());
					oneDayPayAssignmentDto.setContractId(grossDto.getContractId());
					oneDayPayAssignmentDto.setBatchId(oneDaySagHeaderDto.getBatchId());
					oneDayPayAssignmentDto.setMultiplier(grossDto.getMultiplier());
					oneDayPayAssignmentDto.setDayNumber(grossDto.getDayNumber());
					oneDayPayAssignmentDto.setUnionContractId(oneDaySagHeaderDto.getContractUnionId());
					oneDayPayAssignmentDto.setScheduleId(oneDaySagHeaderDto.getContractUnionScheduleId());
					oneDayPayAssignmentDto.setScheduleOccupationId(oneDaySagHeaderDto.getContractUnionScheduleOccupationId());
					oneDayPayAssignmentDto.setClientId(oneDaySagHeaderDto.getClientId());
					
					oneDayAssignmentDto = fringeDao.fetchOneDayPayAssignmentData(oneDayPayAssignmentDto);
					
					if (oneDayAssignmentDto != null) {
						grossDto.setTk1Value(StringUtils.isBlank(oneDayAssignmentDto.getTk1Value()) ? null : oneDayAssignmentDto.getTk1Value());
						grossDto.setTk2Value(StringUtils.isBlank(oneDayAssignmentDto.getTk2Value()) ? null : oneDayAssignmentDto.getTk2Value());
						grossDto.setTk3Value(StringUtils.isBlank(oneDayAssignmentDto.getTk3Value()) ? null : oneDayAssignmentDto.getTk3Value());
						grossDto.setTk4Value(StringUtils.isBlank(oneDayAssignmentDto.getTk4Value()) ? null : oneDayAssignmentDto.getTk4Value());
						grossDto.setTk5Value(StringUtils.isBlank(oneDayAssignmentDto.getTk5Value()) ? null : oneDayAssignmentDto.getTk5Value());
						grossDto.setTk6Value(StringUtils.isBlank(oneDayAssignmentDto.getTk6Value()) ? null : oneDayAssignmentDto.getTk6Value());
						grossDto.setTk7Value(StringUtils.isBlank(oneDayAssignmentDto.getTk7Value()) ? null : oneDayAssignmentDto.getTk7Value());
						grossDto.setTk8Value(StringUtils.isBlank(oneDayAssignmentDto.getTk8Value()) ? null : oneDayAssignmentDto.getTk8Value());
						grossDto.setTk9Value(StringUtils.isBlank(oneDayAssignmentDto.getTk9Value()) ? null : oneDayAssignmentDto.getTk9Value());
						grossDto.setTk10Value(StringUtils.isBlank(oneDayAssignmentDto.getTk10Value()) ? null : oneDayAssignmentDto.getTk10Value());
					}
					
					BeanUtils.copyProperties(grossDto, timecardGross);
					
					timecardGross.setGross(grossDto.getGross().setScale(2, RoundingMode.HALF_UP));
					
					if (timecardGross.getProjectLocationId() == null || timecardGross.getProjectLocationId() == 0) {
						timecardGross.setProjectLocationId(null);
					}
					if (timecardGross.getContractUnionScheduleOccupationId() == null || timecardGross.getContractUnionScheduleOccupationId() == 0) {
						timecardGross.setContractUnionScheduleOccupationId(null);
					}
					if (timecardGross.getTimecardHeaderId() == null || timecardGross.getTimecardHeaderId() == 0) {
						timecardGross.setTimecardHeaderId(null);
					}
			    	if (timecardGross.getTimecardDayId() == null || timecardGross.getTimecardDayId() == 0) {
			    		timecardGross.setTimecardDayId(null);
			    	}
			    	if (timecardGross.getClientProductionJobNumberId() == null || timecardGross.getClientProductionJobNumberId() == 0) {
			    		timecardGross.setClientProductionJobNumberId(null);
			    	}
			    	if (timecardGross.getContractId() == null || timecardGross.getContractId() == 0) {
			    		timecardGross.setContractId(null);
			    	}
			    	if (timecardGross.getLocationId() == null || timecardGross.getLocationId() == 0) {
			    		timecardGross.setLocationId(null);
			    	}
			    	if (timecardGross.getOccupationId() == null || timecardGross.getOccupationId() == 0) {
			    		timecardGross.setOccupationId(null);
			    	}
			    	if (timecardGross.getPayTypeId() == null || timecardGross.getPayTypeId() == 0) {
			    		timecardGross.setPayTypeId(null);
			    	}
			    	if (timecardGross.getProjectEmployeeId() == null || timecardGross.getProjectEmployeeId() == 0) {
			    		timecardGross.setProjectEmployeeId(null);
			    	}
			    	if (timecardGross.getTimecardDayHnwPayoutId() == null || timecardGross.getTimecardDayHnwPayoutId() == 0) {
			    		timecardGross.setTimecardDayHnwPayoutId(null);
			    	}
			    	if (timecardGross.getUnionLocalId() == null || timecardGross.getUnionLocalId() == 0) {
			    		timecardGross.setUnionLocalId(null);
			    	}
			    	if (timecardGross.getTcFringePayoutId() == null || timecardGross.getTcFringePayoutId() == 0) {
			    		timecardGross.setTcFringePayoutId(null);
			    	}
			    	
			    	if (timecardGross.getHourlyOtRate() != null && timecardGross.getHourlyOtRate().compareTo(BigDecimal.ZERO) != 0) {
			    		timecardGross.setCalcPayRate(timecardGross.getHourlyOtRate());
			    	}
					timecardGross.setPayRate(oneDaySagHeaderDto.getNegotiationRate());
					timecardGross.setHourlyPayRate(timecardGross.getCalcPayRate());
					timecardDao.saveOrUpdateTimecardGross(timecardGross);
				}
			}
			
			// save One time deductions
			if (oneDaySagHeaderDto.getDeductions() != null && !oneDaySagHeaderDto.getDeductions().isEmpty()) {
				for (TimecardDeductionDto timecardDeductionDto : oneDaySagHeaderDto.getDeductions()) {
					
					if (timecardDeductionDto.getTimecardHeaderId() == null || timecardDeductionDto.getTimecardHeaderId() == 0) {
						timecardDeductionDto.setTimecardHeaderId(oneDaySagHeaderDto.getTimecardHeaderId());
					}
					deductionService.saveOrUpdateTimecardDeduction(timecardDeductionDto);
				}
			}
			

			if (expenseList != null) {
				oneDaySagHeaderDto.setExpenseList(expenseList);
				// delete Expenses
				if(expenseList.size()>0) {
					StringBuilder expCode = new StringBuilder();
					for(ExpenseDto exp : expenseList) {
						expCode.append(expCode.length() > 0 ? ", "+exp.getExpenseCode() : exp.getExpenseCode());
					}
					deleteAllExpenseForTimecard(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getUpdateUser(), expCode.toString());
				}	
				
			}
			
			crewTimecardDto.setOccupationId(oneDaySagHeaderDto.getOccupationId());
			List<ExpenseDto> projEmpExpenseList = timecardIoService.checkExistingProjectEmployeeExpenses(crewTimecardDto);
			
			if (oneDaySagHeaderDto.getExpenseList() != null) {
				oneDaySagHeaderDto.getExpenseList().addAll(projEmpExpenseList);
			} else {
				oneDaySagHeaderDto.setExpenseList(projEmpExpenseList);
			}
			
			//save expense 
			if (oneDaySagHeaderDto.getExpenseList() != null) {
				Expense expense = new Expense();
				for (ExpenseDto expenseDto : oneDaySagHeaderDto.getExpenseList()) {
					expense = new Expense();
					if (expenseDto.getProjectLocationId() != null) {
						expenseDto.setLocationId(expenseDao.getLocationId(expenseDto.getProjectLocationId()));
					}
					// Save/Update/Delete
					expenseDto.setExpenseTaxable(expenseDto.getExpenseTaxable().setScale(2,  RoundingMode.UP));
					
					BeanUtils.copyProperties(expenseDto, expense);
					if (expense.getTimecardHeaderId() == null || expense.getTimecardHeaderId() == 0) {
						expense.setTimecardHeaderId(oneDaySagHeaderDto.getTimecardHeaderId());
					}
					if (expense.getTimecardExpenseId() == null || expense.getTimecardExpenseId() <= 0) {
						expense.setTimecardExpenseId(null);
						expense.setUpdateCount(0);
					} else {
						expense.setUpdateCount(expenseDto.getUpdateCount() + 1);
					}
					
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
					
					expense.setUpdateDatetime(new Date());
					expense.setUpdateUser(oneDaySagHeaderDto.getUpdateUser());
					expense.setDeleted(0);
					expenseDao.saveOrUpdateExpense(expense);
				}
			}
			
			// Insert notes
			NoteDto noteDto = new NoteDto(); 
			noteDto.setNote(crewTimecardDto.getNotes());
			
			if (StringUtils.isNotBlank(noteDto.getNote())) {
				
				BeanUtils.copyProperties(oneDaySagHeaderDto, noteDto);
				
				if (noteDto.getTextId() == null || oneDaySagHeaderDto.getTextId() < 0) {
					noteDto.setTextId(null);
				} else {
					noteDto.setTextId(oneDaySagHeaderDto.getTextId());
				}
				noteDto.setParentKey(oneDaySagHeaderDto.getTimecardHeaderId()); 
				noteDto.setUpdateCount(oneDaySagHeaderDto.getUpdateCount());
				noteDto.setUpdateUser(oneDaySagHeaderDto.getUpdateUser());
				noteDto.setDeleted(0);
				timecardIoService.saveOrUpdateTimecardNotes(noteDto);
			}
			
			/*if (oneDaySagHeaderDto.getTimecardHeaderId() != null) {
				oneDaySagHeaderDto = getTimecardHeaderDetail(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getTimecardType());
			}*/
		} else {
			messageList = crewTimecardDto.getMessageList();
			if (messageList != null && !messageList.isEmpty()) {
				oneDaySagHeaderDto.setIsSuccess(0);
				oneDaySagHeaderDto.setMessageList(messageList);
			}
		}

		/*expiry date warning*/
		List<CrewTimecardHeaderDto> crewTimecardDtoList = timecardsDao.checkJobTitleExpiry(oneDaySagHeaderDto.getTimecardHeaderId());
		if(crewTimecardDtoList!=null && !crewTimecardDtoList.isEmpty()) {
		for(CrewTimecardHeaderDto crewTimecardHeaderDto: crewTimecardDtoList) {
		if(crewTimecardHeaderDto.getJobTitle()!=null && crewTimecardHeaderDto.getWorkStartDate()!=null) {
			String message = "Job title "+ crewTimecardHeaderDto.getJobTitle()+" on "+crewTimecardHeaderDto.getWorkStartDate()+" is expired. Please select another job title";
			oneDaySagHeaderDto.getMessageList().add(new MessageDto(1, message));
			message = oneDaySagHeaderDto.getFirstName()+" "+oneDaySagHeaderDto.getLastName()+" - "+message;
			TimecardMessage timecardMessage = new TimecardMessage();
			timecardMessage.setBatchId(oneDaySagHeaderDto.getBatchId());
			timecardMessage.setComputeMessage(message);
			timecardMessage.setTimecardHeaderId(oneDaySagHeaderDto.getTimecardHeaderId());
			timecardMessage.setSeverity("E");
			timecardMessage.setUpdateUser(oneDaySagHeaderDto.getUpdateUser());
			timecardMessage.setIsDeleted(0);
			timecardMessage.setCreatedOn(DateUtil.getFullDate());
			timecardMessage.setProcessType("HTG");

			timecardMsgeDao.insertTimecardMessageData(timecardMessage);
		}
		}
		timecardsDao.updateIsCalcError(oneDaySagHeaderDto.getTimecardHeaderId());
		}
		//insert warnings
		if (warnMsg != null && !warnMsg.isEmpty()){
				warnMsg.forEach(msg-> {
							TimecardMessage timecardMessage = new TimecardMessage();
							timecardMessage.setBatchId(oneDaySagHeaderDto.getBatchId());
							timecardMessage.setComputeMessage(msg.getMessage());
							timecardMessage.setTimecardHeaderId(oneDaySagHeaderDto.getTimecardHeaderId());
							timecardMessage.setSSN(oneDaySagHeaderDto.getSsn());
							timecardMessage.setSeverity("W");
							timecardMessage.setUpdateUser(oneDaySagHeaderDto.getUpdateUser());
							timecardMessage.setIsDeleted(0);
							timecardMessage.setCreatedOn(DateUtil.getFullDate());
							timecardMessage.setProcessType("HTG");
							timecardMsgeDao.insertTimecardMessageData(timecardMessage);
						}
				);
			}
		return oneDaySagHeaderDto;
	}

	@Transactional (propagation = Propagation.REQUIRES_NEW)
	private void deleteAllExpenseForTimecard(Long timecardHeaderId, Integer updateUser, String expCode) {
		expenseDao.deleteAllExpenseForTimecard(timecardHeaderId, updateUser, expCode);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public OneDaySagHeaderDto getTimecardHeaderDetail(Long timecardHeaderId, String timecardType) throws Exception {

		logger.info("OneDaySagTimecardServiceImpl -> getTimecardHeaderDetail");
		try {
			OneDaySagHeaderDto oneDaySagDto = new OneDaySagHeaderDto();
			List<CrewTimecardDayDto> timecardDayList = new ArrayList<CrewTimecardDayDto>();
			//Get header detail
			oneDaySagDto = oneDaySagTimecardDao.getTimecardHeaderDetail(timecardHeaderId);

			if (oneDaySagDto != null) {

				SagExpenseDataDto sagExpenseDataDto = new SagExpenseDataDto();
				// read Expenses
				sagExpenseDataDto = oneDaySagTimecardDao.getSagExpenseDetails(timecardHeaderId);
				if (sagExpenseDataDto != null) {
					oneDaySagDto.setAuto(sagExpenseDataDto.getAuto());
//					oneDaySagDto.setIsAuto(sagExpenseDataDto.getIsAuto() == null || sagExpenseDataDto.getIsAuto() == 0 ? 0 : sagExpenseDataDto.getIsAuto());
					oneDaySagDto.setMileage(sagExpenseDataDto.getMileage());
					oneDaySagDto.setMiles(sagExpenseDataDto.getMiles());
					oneDaySagDto.setProps(sagExpenseDataDto.getProps());
					oneDaySagDto.setWardrobe(sagExpenseDataDto.getWardrobe());
				}

				SagExpenseDataDto otherPayDataDto = new SagExpenseDataDto();

				// read Other Pay
				otherPayDataDto = oneDaySagTimecardDao.getOtherPayDetails(timecardHeaderId);

				if (otherPayDataDto != null) {
//					oneDaySagDto.setBump(otherPayDataDto.getBump());
					oneDaySagDto.setAdditionalSpot(otherPayDataDto.getAdditionalSpot());
					oneDaySagDto.setAdjustment(otherPayDataDto.getAdjustment());
					oneDaySagDto.setForeignUse(otherPayDataDto.getForeignUse());
					oneDaySagDto.setIntegrationFee(otherPayDataDto.getIntegrationFee());
					oneDaySagDto.setAllowance(otherPayDataDto.getAllowance());
				}

				if(oneDaySagDto.getClientType().equals("COMMERCIAL") && oneDaySagDto.getIsForcePremOtBased10() == 1) {
					oneDaySagDto.setIsPayPremiumOt(1);
					oneDaySagDto.setPayPremiumOTBasedOn(BigDecimal.TEN); //Always 10 hours
					oneDaySagDto.setIsIgnorePremiumOT(0);
					oneDaySagDto.setPayPremiumOtType(2); //New OT Premium Type (Multiplier)
				}

				// for total gross
				BigDecimal total;
				total = oneDaySagDto.getTotalGross() != null ? oneDaySagDto.getTotalGross() : BigDecimal.ZERO;
				if(oneDaySagDto.getTotalExpenses() == null) {
					oneDaySagDto.setTotalExpenses(BigDecimal.ZERO);
				}
				total = total.add(oneDaySagDto.getTotalExpenses());
				if(oneDaySagDto.getClientType().equals("COMMERCIAL")) {
					if(oneDaySagDto.getTotalOtherPay() == null) {
						oneDaySagDto.setTotalOtherPay(BigDecimal.ZERO);
					}
					total = total.add(oneDaySagDto.getTotalOtherPay());
				}
				oneDaySagDto.setTotalEmployeeGross(total);
				if(oneDaySagDto.getIsPayAtScaleRate() == 1) {
					oneDaySagDto.setNegotiationRate(oneDaySagDto.getScaleRate());
					if(oneDaySagDto.getScaleRateUnit().compareTo(ApplicationConstants.EMPTY_SPACE) <= 0) {
						oneDaySagDto.setRateUnit("H");
					} else {
						oneDaySagDto.setRateUnit(oneDaySagDto.getScaleRateUnit());
					}
					oneDaySagDto.setHourlyPayRate(oneDaySagDto.getHourlyScaleRate());
				} else {
					oneDaySagDto.setNegotiationRate(oneDaySagDto.getPayRate());
					if(oneDaySagDto.getRateUnit().compareTo(ApplicationConstants.EMPTY_SPACE) <= 0) {
						oneDaySagDto.setRateUnit("H");
					} else {
						oneDaySagDto.setRateUnit(oneDaySagDto.getRateUnit());
					}
					oneDaySagDto.setHourlyPayRate(oneDaySagDto.getHourlyPayRate());
				}
				if(oneDaySagDto.getHourlyScaleRate().compareTo(BigDecimal.ZERO) == 0 && oneDaySagDto.getScaleRateUnit().equalsIgnoreCase("H")) {
					oneDaySagDto.setHourlyScaleRate(oneDaySagDto.getScaleRate());
				}

				if(oneDaySagDto.getIsForceToZeroScale() == 1) {
					oneDaySagDto.setScaleRate(BigDecimal.ZERO);
					oneDaySagDto.setHourlyScaleRate(BigDecimal.ZERO);
				}

				if(oneDaySagDto.getClientType().equals("COMMERCIAL")) {
					//getPreviousJobDetails(tcd);
				}

				//Get timecard day list
				timecardDayList = oneDaySagTimecardDao.getTimecardDayList(timecardHeaderId);

				if (timecardDayList != null && !timecardDayList.isEmpty()) {
					CrewTimecardDayDto timecardDay = new CrewTimecardDayDto();

					if (timecardDayList.size() > 1) {
						timecardDay = timecardDayList.get(1);
					} else {
						timecardDay = timecardDayList.get(0);
					}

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
					oneDaySagDto.setIsHoliday(timecardDay.getIsHoliday() == 1 ? 1 : 0);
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
					oneDaySagDto.setIsPhotoDouble(timecardDay.getIsPhotoDouble());

					oneDaySagDto.setTimecardDayId(timecardDayList.get(0).getTimecardDayId());
					oneDaySagDto.setTimecardDayList(timecardDayList);
				}
				//update holidays
				oneDaySagDto = updateHolidays(oneDaySagDto);
			}

			return oneDaySagDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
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

	@Override
	public CrewTimecardHeaderDto saveOrUpdateOneDaySagTc(CrewTimecardHeaderDto crewTimecardDto) throws Exception {
		logger.info("OneDaySagTimecardServiceImpl -> saveOrUpdateOneDaySagTc");
		// For Computing Batch
		OneDaySagHeaderDto oneDaySagHeaderDto = new OneDaySagHeaderDto();

		BeanUtils.copyProperties(crewTimecardDto.getTimecardDayList().get(0), oneDaySagHeaderDto);

		SagExpenseDataDto sagExpenseDataDto = new SagExpenseDataDto();
		// read Expenses
		sagExpenseDataDto = oneDaySagTimecardDao.getSagExpenseDetails(oneDaySagHeaderDto.getTimecardHeaderId());
		if (sagExpenseDataDto != null) {
			oneDaySagHeaderDto.setAuto(sagExpenseDataDto.getAuto());
			oneDaySagHeaderDto.setMileage(sagExpenseDataDto.getMileage());
			oneDaySagHeaderDto.setMiles(sagExpenseDataDto.getMiles());
			oneDaySagHeaderDto.setProps(sagExpenseDataDto.getProps());
			oneDaySagHeaderDto.setWardrobe(sagExpenseDataDto.getWardrobe());
		}

		SagExpenseDataDto otherPayDataDto = new SagExpenseDataDto();
		// read Other Pay
		otherPayDataDto = oneDaySagTimecardDao.getOtherPayDetails(oneDaySagHeaderDto.getTimecardHeaderId());
		if (otherPayDataDto != null) {
			oneDaySagHeaderDto.setAdditionalSpot(otherPayDataDto.getAdditionalSpot());
			oneDaySagHeaderDto.setAdjustment(otherPayDataDto.getAdjustment());
			oneDaySagHeaderDto.setForeignUse(otherPayDataDto.getForeignUse());
			oneDaySagHeaderDto.setIntegrationFee(otherPayDataDto.getIntegrationFee());
			oneDaySagHeaderDto.setAllowance(otherPayDataDto.getAllowance());
		}

		CrewTimecardDayDto timecardDay = crewTimecardDto.getTimecardDayList().get(0);
		oneDaySagHeaderDto.setNegotiationRate(timecardDay.getPayRate());
		oneDaySagHeaderDto.setStartOfWeek(timecardDay.getGridDate());
		oneDaySagHeaderDto.setNdbStart(timecardDay.getNdbTimeOut());
		oneDaySagHeaderDto.setNdbEnd(timecardDay.getNdbTimeIn());
		oneDaySagHeaderDto.setIsNdb(timecardDay.getIsNdb());

		oneDaySagHeaderDto.setWorkStartingTime(timecardDay.getTimeIn());
		oneDaySagHeaderDto.setWorkEndTime(timecardDay.getTimeOut());

		oneDaySagHeaderDto.setTravelStartBeforeWork(timecardDay.getTravelToLeave());
		oneDaySagHeaderDto.setTravelFinishBeforeWork(timecardDay.getTravelToArrive());

		oneDaySagHeaderDto.setTravelStartAfterWork(timecardDay.getTravelFromLeave());
		oneDaySagHeaderDto.setTravelFinishAfterWork(timecardDay.getTravelFromArrive());

		oneDaySagHeaderDto.setMeal1Start(timecardDay.getMeal1TimeOut());
		oneDaySagHeaderDto.setMeal1Finish(timecardDay.getMeal1TimeIn());
		oneDaySagHeaderDto.setMeal1Grace(timecardDay.getIsApplyGracePeriod1());

		oneDaySagHeaderDto.setMeal2Start(timecardDay.getMeal2TimeOut());
		oneDaySagHeaderDto.setMeal2Finish(timecardDay.getMeal2TimeIn());

		oneDaySagHeaderDto.setUpdateCount(crewTimecardDto.getUpdateCount());
		oneDaySagHeaderDto.setBatchStatus(crewTimecardDto.getBatchStatus());

		oneDaySagHeaderDto.setFirstName(crewTimecardDto.getFirstName());
		oneDaySagHeaderDto.setLastName(crewTimecardDto.getLastName());
		oneDaySagHeaderDto.setBatchId(crewTimecardDto.getBatchId());
		oneDaySagHeaderDto.setBatchStatus(crewTimecardDto.getBatchStatus());
		oneDaySagHeaderDto.setBatchType(crewTimecardDto.getBatchType());
		oneDaySagHeaderDto.setContractId(crewTimecardDto.getContractId());
		oneDaySagHeaderDto.setContractType(crewTimecardDto.getContractType());
		oneDaySagHeaderDto.setClientId(crewTimecardDto.getClientId());
		oneDaySagHeaderDto.setClientProductionJobNumberId(crewTimecardDto.getClientProductionJobNumberId());
		oneDaySagHeaderDto.setClientType(crewTimecardDto.getClientType());
		oneDaySagHeaderDto.setContractUnionId(crewTimecardDto.getContractUnionId());
		oneDaySagHeaderDto.setContractUnionScheduleOccupationId(crewTimecardDto.getContractUnionScheduleOccupationId());
		oneDaySagHeaderDto.setContractUnionScheduleId(crewTimecardDto.getScheduleId());
		oneDaySagHeaderDto.setEmployeeId(crewTimecardDto.getEmployeeId());
		oneDaySagHeaderDto.setEorEmployeeId(crewTimecardDto.getEorEmployeeId());
		oneDaySagHeaderDto.setProjectId(crewTimecardDto.getProjectId());
		oneDaySagHeaderDto.setProjectLocationId(crewTimecardDto.getProjectLocationId());
		oneDaySagHeaderDto.setOccupationId(crewTimecardDto.getOccupationId());
		oneDaySagHeaderDto.setUnionId(crewTimecardDto.getUnionId());
		oneDaySagHeaderDto.setUnionLocalId(crewTimecardDto.getUnionLocalId());
		oneDaySagHeaderDto.setSsn(crewTimecardDto.getSsn());
		oneDaySagHeaderDto.setProjectEmployeeId(crewTimecardDto.getProjectEmployeeId());
		oneDaySagHeaderDto.setGuaranteeHours(crewTimecardDto.getGuaranteeHours());
		oneDaySagHeaderDto.setIsAuto(crewTimecardDto.getIsAuto());
		oneDaySagHeaderDto.setUpdateUser(crewTimecardDto.getUpdateUser());
		oneDaySagHeaderDto.setAdjustment(timecardDay.getOtherAdjustment());
		oneDaySagHeaderDto.setAllowance(timecardDay.getAllowance());
		oneDaySagHeaderDto.setIsMakeUp(timecardDay.getIsMakeup());
		oneDaySagHeaderDto.setIsPhotoDouble(timecardDay.getIsPhotoDouble());
		oneDaySagHeaderDto.setEstimatedGross(crewTimecardDto.getEstimatedGross());
		oneDaySagHeaderDto.setIsFlagged(crewTimecardDto.getIsFlagged());
		oneDaySagHeaderDto.setVoucherNumber(crewTimecardDto.getVoucherNumber());
		oneDaySagHeaderDto.setTaxFrequency(crewTimecardDto.getTaxFrequency());

		oneDaySagHeaderDto.setMeal2Wrap(timecardDay.getIsApplyWrapPeriod());


		oneDaySagHeaderDto = saveOrUpdateOneDaySagTimecard(oneDaySagHeaderDto);

		BeanUtils.copyProperties(oneDaySagHeaderDto, crewTimecardDto);
		if (oneDaySagHeaderDto.getMessageList() == null || oneDaySagHeaderDto.getMessageList().isEmpty()) {
			crewTimecardDto.setIsSucces(1);
		}
		return crewTimecardDto;
	}

	@Override
	public List<OneDaySagTotalDto> getPayDetails(Long timecardHeaderId) {
		return oneDaySagTimecardDao.getPayDetails(timecardHeaderId);
	}

	public void setOneDaySagTimecardDao(OneDaySagTimecardDao oneDaySagTimecardDao) {
		this.oneDaySagTimecardDao = oneDaySagTimecardDao;
	}

	@Override
	public CrewTimecardHeaderDto coiWarningMessage(CrewTimecardHeaderDto crewTimecardDto)throws Exception{
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		String updatedUser = crewTimecardDto.getUpdateUser()+"";
		try {
			Map<String,String> result = new HashMap<String,String>();
			result = crewTimecardDao.getClientCOIErrorMessage(crewTimecardDto.getTimecardHeaderId(), crewTimecardDto.getBatchId());

			if(result != null) {
				String coiWarningMsg = CommonUtil.nullCheck(result.get("coiWarningMsg").toString());
				Integer coiEmailSentOn = Integer.valueOf(CommonUtil.nullCheck(String.valueOf(result.get("coiExpireEmailSent"))));
				String amCustomerNumb = CommonUtil.nullCheck(result.get("amCustomerNum").toString());
				if(!"".equalsIgnoreCase(coiWarningMsg)) {
					commonDao.saveAPILog(methodName, "Computing OneDaySag", "Client COI expired for TCHeaderId : -" +crewTimecardDto.getTimecardHeaderId(),updatedUser);
					if(CommonUtil.nullCheck(crewTimecardDto.getIsClientUser())!=1) {
						crewTimecardDto.getMessageList().add(new MessageDto(0, coiWarningMsg));
					}
					if(0==coiEmailSentOn){
						commonDao.saveAPILog(methodName, "Computing OneDaySag", "Sending COI expire email will sent on TCHeaderId" +crewTimecardDto.getTimecardHeaderId(),updatedUser);
						String emailStatus=crewTimecardService.sendCOIErrorEmail(crewTimecardDto.getClientId(), crewTimecardDto.getBatchId(),amCustomerNumb, crewTimecardDto.getTimecardHeaderId());
						if(emailStatus.contains("successfully")) {
							crewTimecardDao.updateCOIExpireMailSentOn(crewTimecardDto.getTimecardHeaderId());
							commonDao.saveAPILog(methodName, "Computing OneDaySag", "mail sent and TCHeader table updated fro TCHeaderId" +crewTimecardDto.getTimecardHeaderId(),updatedUser);
						}
						
					}
					
					TimecardMessage timecardMessage = new TimecardMessage();
					timecardMessage.setBatchId(crewTimecardDto.getBatchId());
					timecardMessage.setComputeMessage(coiWarningMsg);
					timecardMessage.setTimecardHeaderId(crewTimecardDto.getTimecardHeaderId());
					timecardMessage.setSeverity("W");
					timecardMessage.setUpdateUser(crewTimecardDto.getUpdateUser());
					timecardMessage.setIsDeleted(0);
					timecardMessage.setCreatedOn(DateUtil.getFullDate());
					timecardMessage.setProcessType("HTG");
					
					timecardMsgeDao.insertTimecardMessageData(timecardMessage);
				}
			}
		}catch (Exception e) {
			commonDao.saveAPILog(methodName, "Computing OneDaySag", "Exception - "+e.getMessage()+" for TCHeaderId - " +crewTimecardDto.getTimecardHeaderId(),updatedUser);
		}
		return crewTimecardDto;
	}

	@Override
	public Integer getIsStandardTimeDataFromBatch(Long batchId) {
		return batchDao.getIsStandardTimeDataFromBatch(batchId);
	}

	@Override
	@Transactional(propagation = Propagation.REQUIRED)
	public Integer updateBulkTotalTrackingKeys(List<TotalTrackingKeysUpdateDto> updateDtoList) throws Exception {
		logger.info("OneDaySagTimecardServiceImpl -> updateBulkTotalTrackingKeys");

		if (CollectionUtils.isEmpty(updateDtoList)) {
			throw new IllegalArgumentException("Update list cannot be null or empty");
		}

		// Validate TK1 (Account) values against Cost Group Details
		Long timecardHeaderId = updateDtoList.get(0).getTimecardHeaderId();
		Integer costGroupId = oneDaySagTimecardDao.getEffectiveCostGroupId(timecardHeaderId);

		if (costGroupId != null && costGroupId > 0) {
			List<String> invalidTk1Values = updateDtoList.stream()
				.map(TotalTrackingKeysUpdateDto::getTk1Val)
				.filter(StringUtils::isNotBlank)
				.map(String::trim)
				.distinct()
				.filter(tk1Val -> {
					Integer count = oneDaySagTimecardDao.validateTk1InCostGroup(tk1Val, costGroupId);
					return count == null || count == 0;
				})
				.collect(Collectors.toList());

			if (!invalidTk1Values.isEmpty()) {
				throw new IllegalArgumentException("Account value(s) not found in Cost Group Details: " + StringUtils.join(invalidTk1Values, ", "));
			}
		}

		int totalResult = 0;
		for (TotalTrackingKeysUpdateDto updateDto : updateDtoList) {
			if (updateDto == null || updateDto.getTimecardHeaderId() == null) {
				throw new IllegalArgumentException("Update DTO and Timecard Header ID cannot be null");
			}

			if (CollectionUtils.isEmpty(updateDto.getSourceIds())) {
				throw new IllegalArgumentException("Source IDs cannot be null or empty");
			}

			String sourceType = updateDto.getSourceType();
			if (StringUtils.isBlank(sourceType)) {
				throw new IllegalArgumentException("Source Type cannot be null or empty");
			}

			Integer result;
			switch (sourceType.trim().toUpperCase()) {
				case "GROSS":
					result = oneDaySagTimecardDao.updateGrossTrackingKeys(updateDto);
					break;
				case "EXPENSE":
					result = oneDaySagTimecardDao.updateExpenseTrackingKeys(updateDto);
					break;
				case "OTHER_PAY":
					result = oneDaySagTimecardDao.updateOtherPayTrackingKeys(updateDto);
					break;
				default:
					throw new IllegalArgumentException("Invalid source type: " + sourceType);
			}

			logger.info("Updated {} records for sourceType: {} on timecardHeaderId: {}",
				result, sourceType, updateDto.getTimecardHeaderId());
			totalResult += (result != null ? result : 0);
		}

		return totalResult;
	}

}
