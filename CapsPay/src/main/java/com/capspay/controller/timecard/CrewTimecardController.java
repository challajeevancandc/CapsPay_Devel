package com.capspay.controller.timecard;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.timecard.*;
import com.capspay.model.eor.EorEmployeeDeduction;
import com.capspay.service.security.UserService;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Map.Entry;
import java.util.concurrent.CompletableFuture;

import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.json.simple.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.model.common.TcHtgLog;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.htg.HtgService;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.service.timecard.FringeService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.service.timecard.TimecardIoService;
import com.capspay.utils.CommonUtil;

@RestController
public class CrewTimecardController extends ErrorHandlingController  {

	private static final Logger logger = LoggerFactory.getLogger(CrewTimecardController.class);

	@Autowired
	CrewTimecardService crewTimecardService;
	
	@Autowired
	FringeService fringeService;
	
	@Autowired
	HtgDeductionService htgDeductionService;
	
	@Autowired
	private TimecardIoService timecardIoService;
	
	@Autowired
	TimecardService timecardService;
	
	@Autowired
	HourTimecardService hourTimecardService;
	
	@Autowired
	HtgService htgService;
	
	@Autowired
	private CrewTimecardDao crewTimecardDao;

	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;


	@Autowired
	private UserService userService;

	@Autowired
	private CommonDao commonDao;

	@RequestMapping(value = "/crewTimecardController/getCrewTimecardHeaderDetail", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	CrewTimecardHeaderDto getCrewTimecardHeaderDetail(@RequestParam Long timecardHeaderId, String timecardType) throws Exception {
		logger.info("CrewTimecardController -> getCrewTimecardHeaderDetail");
		timecardType = escapeHtml(timecardType);
		CrewTimecardHeaderDto timecardHeaderDto = new CrewTimecardHeaderDto();
//		HourTimecardDto hourTimecardDto = new HourTimecardDto();
		try {
			timecardHeaderDto = crewTimecardService.getCrewTimecardHeaderDetail(timecardHeaderId, timecardType, false);
			/*if (timecardHeaderDto != null && timecardHeaderDto.getBatchStatus().equalsIgnoreCase(ApplicationConstants.STATUS_OPEN)) {
				// Re-Calculate Deductions  
				BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
				BeanUtils.copyProperties(hourTimecardDto, timecardHeaderDto);
				hourTimecardDto.setTotalGross(timecardHeaderDto.getTotalEmployeeGross());
				htgDeductionService.calculateHtgDeductions(hourTimecardDto);
			}*/
			
			if (timecardHeaderDto == null) {
				throw new Exception("Invalid timecard. please contact capspay system support");
			} else {
				timecardHeaderDto.setTotalList(crewTimecardService.getTotalWindowData(timecardHeaderId));
			}
			return timecardHeaderDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/crewTimecardController/saveOrUpdateCrewTimecard", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	CrewTimecardHeaderDto saveOrUpdateCrewTimecard(@RequestBody CrewTimecardHeaderDto crewTimecardHeaderDto) throws Exception {
		Map<String,TcHtgLog> htgLog=new LinkedHashMap<String, TcHtgLog>();
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		ObjectMapper mapper = new ObjectMapper();
		if(crewTimecardHeaderDto != null) {
			if(crewTimecardHeaderDto.getTimecardHeaderId()!=null && crewTimecardHeaderDto.getUpdateDatetime()!=null){
				int isTimecardModifed = crewTimecardDao.checkTimecardModified(CommonUtil.nullCheck(crewTimecardHeaderDto.getTimecardHeaderId()),CommonUtil.nullCheck(crewTimecardHeaderDto.getUpdateDatetime()));
				if(isTimecardModifed>0){
					throw new Exception("Timecard has been modified by another user. Please refresh the page and try again.");
				}
			}
		}
		HourTimecardDto hourTimecardDto = new HourTimecardDto();
		boolean isFirstCompute = false;
		boolean isFringeError = false;
		int isMinWageError = 0;
		int isExemptWageError = 0;
		Map<String, Object> params = new HashMap<String, Object>();
		//htg log starts here
		TcHtgLog logHtg=new TcHtgLog();
		try {
		String ssn=CommonUtil.nullCheck(crewTimecardHeaderDto.getSsn());
		if(!"".equals(ssn)) {
		logHtg.setLast4Ssn(CommonUtil.nullCheck(crewTimecardHeaderDto.getSsn().substring(crewTimecardHeaderDto.getSsn().length()-4,crewTimecardHeaderDto.getSsn().length())));
				}
		logHtg.setBatchId(crewTimecardHeaderDto.getBatchId());
		logHtg.setFirstName(CommonUtil.nullCheck(crewTimecardHeaderDto.getFirstName()));
		logHtg.setHeaderId(crewTimecardHeaderDto.getTimecardHeaderId());
		logHtg.setLastName(CommonUtil.nullCheck(crewTimecardHeaderDto.getLastName()));
		logHtg.setMessage("HTG starts");
		logHtg.setCreatedBy(crewTimecardHeaderDto.getUpdateUser()!=null?Long.valueOf(crewTimecardHeaderDto.getUpdateUser()):null);
		logHtg.setStep(methodName+"-HTG-starts");
		logHtg.setCreatedOn(new Date());
		htgLog.put(logHtg.getStep(),logHtg);
		
		
			crewTimecardHeaderDto = encodeClass(CrewTimecardHeaderDto.class, crewTimecardHeaderDto);
			if (crewTimecardHeaderDto.getTimecardHeaderId() == null || crewTimecardHeaderDto.getTimecardHeaderId() < 1) {
				isFirstCompute = true;
			} else {
				// Delete all error or warning message
				params = new HashMap<String, Object>();
				params.put("timecardHeaderId", crewTimecardHeaderDto.getTimecardHeaderId());
				params.put("updateUser", crewTimecardHeaderDto.getUpdateUser());
				hourTimecardService.deleteTimecardMessages(params);	
			}
			commonDao.saveAPILog(methodName, "Print CrewTimecard", "CrewTimecard payload- " + mapper.writeValueAsString(crewTimecardHeaderDto),crewTimecardHeaderDto.getUpdateUser().toString());
			crewTimecardHeaderDto = crewTimecardService.saveOrUpdateCrewTimecard(crewTimecardHeaderDto,htgLog);
			if(crewTimecardHeaderDto!=null && crewTimecardHeaderDto.getMessageList()!=null) {
				if(!crewTimecardHeaderDto.getMessageList().isEmpty()) {
				MessageDto MessageList=	crewTimecardHeaderDto.getMessageList().get(0);
					if (MessageList!=null && ("PLEASE ENTER IN/OUT TIMES FOR NON EXEMPT EMPLOYEES").equalsIgnoreCase(MessageList.getMessage())) {
						return crewTimecardHeaderDto;
					}
				}
			}
			Map<String, Object> input = new HashMap<String, Object>();
			input.put("timecardHeaderId", crewTimecardHeaderDto.getTimecardHeaderId());
			input.put("action", isFirstCompute ? "Add" : "Update");
			CompletableFuture.runAsync(() -> {
				try {
					payrollModificationsNotifierDao.payrollModificationsNotifier(input);
				} catch (Exception e) {
					logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				}
			});

			isMinWageError = crewTimecardHeaderDto.getIsMinWageError();
			isExemptWageError = crewTimecardHeaderDto.getIsExemptWageError();
			// Updating Employee Gross Value Rounding Gross
			if(crewTimecardHeaderDto.getTimecardHeaderId() != null) {
			   crewTimecardDao.updateEmployeeGrossWithRoundingValue(crewTimecardHeaderDto.getTimecardHeaderId());
			}
			crewTimecardService.crewcardCalculationWithPresumedSalary(crewTimecardHeaderDto.getTimecardHeaderId());
			Integer result = -1;
			timecardIoService.updatePayCodes(crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getBatchId());
			//Calculating Non-Discretionary Gross for MP
			crewTimecardService.calculateNonDiscretionaryGross(crewTimecardHeaderDto.getTimecardHeaderId(),crewTimecardHeaderDto.getUpdateUser());

			//Calculating Non-Discretionary Gross for OT
			crewTimecardService.calculateNonDiscretionaryGrossforOverTime(crewTimecardHeaderDto.getTimecardHeaderId(),crewTimecardHeaderDto.getUpdateUser());
			//Calculating Fringes
			if (crewTimecardHeaderDto.getTimecardHeaderId() != null && crewTimecardHeaderDto.getIsSucces() == 1) {
				if (crewTimecardHeaderDto.getBatchType().equals("ACCR-PAYOUT")) {
					result = fringeService.calculateTimeCardFringes(crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getUpdateUser(), true, false,htgLog);
					if (result < 0) {
						isFringeError = true;
					}
				} else {
					result = fringeService.calculateTimeCardFringes(crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getUpdateUser(), true, true,htgLog);
					if (result < 0) {
						isFringeError = true;
					}
				}

				if (result >= 0) {
					timecardIoService.updatePayCodes(crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getBatchId());
				}
				int isSuccess = crewTimecardHeaderDto.getIsSucces();
				
				List<MessageDto> messages = crewTimecardHeaderDto.getMessageList();
				if (crewTimecardHeaderDto.getIsSucces() == 1) {
					crewTimecardHeaderDto = crewTimecardService.getCrewTimecardHeaderDetail(crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getTimecardType(), isFirstCompute);
					crewTimecardHeaderDto.setIsSucces(isSuccess);
					if (isFringeError) {
						crewTimecardHeaderDto.setFringeStatus("fringeError");
					}
					if (messages != null && !messages.isEmpty()) {
						if (crewTimecardHeaderDto.getMessageList() != null) {
							crewTimecardHeaderDto.getMessageList().addAll(messages);	
						} else {
							crewTimecardHeaderDto.setMessageList(messages);
						}
					}
					crewTimecardHeaderDto.setTotalList(crewTimecardService.getTotalWindowData(crewTimecardHeaderDto.getTimecardHeaderId()));
				}
				
				if (crewTimecardHeaderDto.getTimecardHeaderId() != null) {
					BeanUtils.copyProperties(hourTimecardDto, crewTimecardHeaderDto);
					hourTimecardDto.setCalcError(crewTimecardHeaderDto.getIsCalcError());
					hourTimecardDto.setTotalGross(crewTimecardHeaderDto.getTotalEmployeeGross());
					hourTimecardDto.setContractUnionScheduleOccupationId(crewTimecardHeaderDto.getContractUnionScheduleOccupationId());
					htgDeductionService.calculateHtgDeductions(hourTimecardDto,htgLog);
				}
				// get call for employee 401K deductions rate
				if (!crewTimecardHeaderDto.getBatchType().equals("ACCR-PAYOUT")) {
					this.recalculateFringes(crewTimecardHeaderDto.getBatchId().intValue(), crewTimecardHeaderDto.getTimecardHeaderId().intValue(), crewTimecardHeaderDto.getUpdateUser(), true);
				}
			}
			crewTimecardHeaderDto.setIsMinWageError(isMinWageError);
			crewTimecardHeaderDto.setIsExemptWageError(isExemptWageError);
			TcHtgLog logHtgE=new TcHtgLog();
			String ssnen=CommonUtil.nullCheck(crewTimecardHeaderDto.getSsn());
			if(!"".equals(ssnen)) {
				logHtg.setLast4Ssn(CommonUtil.nullCheck(crewTimecardHeaderDto.getSsn().substring(crewTimecardHeaderDto.getSsn().length()-4,crewTimecardHeaderDto.getSsn().length())));
				}
			logHtgE.setBatchId(crewTimecardHeaderDto.getBatchId());
			logHtgE.setFirstName(CommonUtil.nullCheck(crewTimecardHeaderDto.getFirstName()));
			logHtgE.setHeaderId(crewTimecardHeaderDto.getTimecardHeaderId());
			logHtgE.setLastName(CommonUtil.nullCheck(crewTimecardHeaderDto.getLastName()));
			//logHtgE.setLast4Ssn(ssnen);
			logHtgE.setMessage("HTG ends");
			logHtgE.setCreatedBy(Long.valueOf(crewTimecardHeaderDto.getUpdateUser()));
			logHtgE.setStep(methodName+"-HTG-ends");
			logHtgE.setCreatedOn(new Date());
			htgLog.put(logHtgE.getStep(),logHtgE);
			Long headerId=null;
			headerId=crewTimecardHeaderDto.getTimecardHeaderId();	
			
			for (Entry<String, TcHtgLog> entry : htgLog.entrySet()) {
				TcHtgLog log=entry.getValue();
				log.setHeaderId(headerId);
				if(log.getCreatedOn()==null){
					log.setCreatedOn(new Date());
				}
				this.crewTimecardDao.saveHtgLog(log);
			}
			return crewTimecardHeaderDto;
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "saveOrUpdateCrewTimecard - "+crewTimecardHeaderDto.getTimecardHeaderId(), "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + ExceptionUtils.getStackTrace(e), CommonUtil.nullCheck(crewTimecardHeaderDto.getUpdateUser()).toString());
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getMessage());
				TcHtgLog logs=new TcHtgLog();
				String ssnE=CommonUtil.nullCheck(crewTimecardHeaderDto.getSsn());
				if(!"".equals(ssnE)) {
				logHtg.setLast4Ssn(CommonUtil.nullCheck(crewTimecardHeaderDto.getSsn().substring(crewTimecardHeaderDto.getSsn().length()-4,crewTimecardHeaderDto.getSsn().length())));
					}
				logs.setBatchId(crewTimecardHeaderDto.getBatchId());
				logs.setFirstName(CommonUtil.nullCheck(crewTimecardHeaderDto.getFirstName()));
				logs.setHeaderId(crewTimecardHeaderDto.getTimecardHeaderId());
				logs.setLastName(CommonUtil.nullCheck(crewTimecardHeaderDto.getLastName()));
				logs.setMessage("HTG Ends With Exception - "+ ExceptionUtils.getStackTrace(e));
				logs.setCreatedBy(Long.valueOf(crewTimecardHeaderDto.getUpdateUser()));
				logs.setStep(methodName+"HTG-ends");
				logs.setCreatedOn(new Date());
				htgLog.put(logs.getStep(),logs);
				
			Long headerId=null;
			if(CommonUtil.nullCheck(crewTimecardHeaderDto.getTimecardHeaderId())==0) {
			for (Entry<String, TcHtgLog> entry : htgLog.entrySet()) {
				TcHtgLog log=entry.getValue();
				headerId=log.getHeaderId();
				if(CommonUtil.nullCheck(headerId)!=0)
					break;
				else
					continue;
			}
			}
			else {
				headerId=crewTimecardHeaderDto.getTimecardHeaderId();	
			}		
				for (Entry<String, TcHtgLog> entry : htgLog.entrySet()) {
					TcHtgLog log=entry.getValue();
					log.setHeaderId(headerId);
					if(log.getCreatedOn()==null){
						log.setCreatedOn(new Date());
					}
					this.crewTimecardDao.saveHtgLog(log);
				}
			
			throw e;
		}
	}
	
		
	@RequestMapping(value = "/crewTimecardController/recalculateFringes", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	RecalcFringeDto recalculateFringes(Integer batchId, Integer timecardHeaderId, Integer userId , boolean calculateAccruals) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "recalculateFringes - "+ timecardHeaderId, "Recalculating Fringes for the timecardHeaderId - "+timecardHeaderId, CommonUtil.nullCheck(userId).toString());
		RecalcFringeDto recalcFringeDto = new RecalcFringeDto();
		Long tchId = 0L;
		Integer isErrored =  0;
		Map<String,TcHtgLog> htgLog=new HashMap<String, TcHtgLog>();
		TcHtgLog logHtg=new TcHtgLog();
		try {
			logHtg.setBatchId(Long.valueOf(batchId));
			logHtg.setHeaderId(Long.valueOf(timecardHeaderId));
			logHtg.setLast4Ssn(null);
			logHtg.setLastName(null);
			logHtg.setMessage("recalculateFringes starts");
			logHtg.setCreatedBy(userId!=null?Long.valueOf(userId):null);
			logHtg.setStep(methodName);
			logHtg.setCreatedOn(new Date());
			htgLog.put(logHtg.getStep(),logHtg);
			if (CommonUtil.nullCheck(timecardHeaderId) > 0) {
				tchId = Long.valueOf(timecardHeaderId);
				isErrored =  fringeService.checkTimecardIsErrored(tchId);
				if (isErrored == 1) {
					//recalcFringeDto.setFringeSuccess(false);
					recalcFringeDto.setErrorMessage("Timecard has errored before. Please compute it again.");
				} else {
					recalcFringeDto.setFringeSuccess(fringeService.calculateTimeCardFringes(timecardHeaderId, userId, calculateAccruals, calculateAccruals,htgLog) >= 0 ? true : false);
					timecardIoService.updatePayCodes(Long.valueOf(timecardHeaderId), Long.valueOf(batchId));

					if (recalcFringeDto.isFringeSuccess()) {
						recalcFringeDto.setTotalList(crewTimecardService.getTotalWindowData(tchId));
					}
				}
				return recalcFringeDto;
			} else {
				throw new Exception("Timecard Header Id is required for calculating fringes");
			}
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "recalculateFringes - "+timecardHeaderId, "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + ExceptionUtils.getStackTrace(e), CommonUtil.nullCheck(userId).toString());
			TcHtgLog logs=new TcHtgLog();
			TcHtgLog logsE=new TcHtgLog();
			logs.setBatchId(Long.valueOf(batchId));
			logs.setFirstName(null);
			logs.setHeaderId(Long.valueOf(timecardHeaderId));
			logs.setLast4Ssn(null);
			logs.setLastName(null);
			logs.setMessage(methodName+"ends with Exception - "+ExceptionUtils.getStackTrace(e));
			logs.setCreatedBy(Long.valueOf(userId));
			logs.setStep(e.getStackTrace()[0].getMethodName());
			logs.setCreatedOn(new Date());
			htgLog.put(logs.getStep(),logs);
			for (Entry<String, TcHtgLog> entry : htgLog.entrySet()) {
				TcHtgLog log=entry.getValue();
				log.setHeaderId(Long.valueOf(timecardHeaderId));
				this.crewTimecardDao.saveHtgLog(log);
			}
			throw e;
		}
	}
	
	@RequestMapping(value = "/crewTimecardController/getCrewTimecardDefaultsSettingByBatchId", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	CrewTimecardHeaderDto getCrewTimecardDefaultsSettingByBatchId(Long batchId) throws Exception {
		logger.info("CrewTimecardController -> getCrewTimecardDefaultsSettingByBatchId");
		CrewTimecardHeaderDto crewTimecardDto = new CrewTimecardHeaderDto();
		try {
			crewTimecardDto = this.crewTimecardService.getCrewTimecardDefaultsSettingByBatchId(batchId);
			return crewTimecardDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/crewTimecardController/getCrewTimecardDefaultsSettingBySsn", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	CrewTimecardHeaderDto getCrewTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String sscn, Integer eorEmployeeId, Long timecardHeaderId, String timecardType) throws Exception {
		logger.info("CrewTimecardController -> getCrewTimecardDefaultsSettingBySsn");
		sscn = escapeHtml(sscn);
		timecardType = escapeHtml(timecardType);
		CrewTimecardHeaderDto crewTimecardHeaderDto = new CrewTimecardHeaderDto();
		try {
			crewTimecardHeaderDto = this.crewTimecardService.getCrewTimecardDefaultsSettingBySsn(eorId, clientId, projectId, batchId, sscn, eorEmployeeId, timecardHeaderId, timecardType);
			return crewTimecardHeaderDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/crewTimecardController/getTimecardDetails", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<TimecardDetailDto> getTimecardDetails(Long timecardHeaderId, Integer isClientUser) throws Exception {
		logger.info("CrewTimecardController -> getTimecardDetails");
		List<TimecardDetailDto> timecardDetailDtos = new ArrayList<TimecardDetailDto>();
		try {
			timecardDetailDtos = this.crewTimecardService.getTimecardDetails(timecardHeaderId, isClientUser);
			return timecardDetailDtos;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/crewTimecardController/getTimecardGrossList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<GrossDto> getTimecardGrossList(Long timecardHeaderId) throws Exception {
		logger.info("CrewTimecardController -> getTimecardGrossList");
		List<GrossDto> timecardGrossDtos = new ArrayList<GrossDto>();
		try {
			timecardGrossDtos = this.crewTimecardService.getTimecardGrossList(timecardHeaderId);
			return timecardGrossDtos;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/crewTimecardController/getProjectEmployeeOccupationComboListForTimecard", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<TimecardOccupationComboDto> getProjectEmployeeOccupationComboListForTimecard(Long projectEmployeeId) throws Exception {
		logger.info("CrewTimecardController -> getProjectEmployeeOccupationComboListForTimecard");
		List<TimecardOccupationComboDto> occupationDtos = new ArrayList<TimecardOccupationComboDto>();
		try {
			occupationDtos = this.crewTimecardService.getProjectEmployeeOccupationComboListForTimecard(projectEmployeeId);
			return occupationDtos;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/crewTimecardController/getHolidayList", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	List<HolidayDateDto> getHolidayList(String clientType, String timecardType, 
			Integer contractId, String unionId, String startOfWeek, String endOfWeek,
			Long timecardHeaderId, Integer projectEmployeeId)
	{
		logger.info("CrewTimecardController -> getHolidayList");
		try {
			clientType = escapeHtml(clientType);
			timecardType = escapeHtml(timecardType);
			unionId = escapeHtml(unionId);
			startOfWeek = escapeHtml(startOfWeek);
			endOfWeek = escapeHtml(endOfWeek);
			return this.crewTimecardService.getHolidayDateList(clientType, timecardType, contractId, unionId, startOfWeek, endOfWeek, timecardHeaderId, projectEmployeeId);
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/crewTimecardController/getBatchDefaultList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchDefaultDto> getBatchDefaultList(Long batchId, Integer occupationId) throws Exception {
		logger.info("CrewTimecardController -> getBatchDefaultList");
		try {
			return crewTimecardService.getBatchDefaultList(batchId, occupationId);
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/crewTimecardController/unDeleteTimecards", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	TimecardDto unDeleteTimecards(Integer updateUser, String timecardHeaderId, String timecardHeaderOverridenFromId) throws Exception {
		logger.info("TimecardController -> unDeleteTimecards");
		try {
			timecardHeaderId = escapeHtml(timecardHeaderId);
			crewTimecardService.unDeleteTimecards(updateUser, timecardHeaderOverridenFromId, timecardHeaderId);
			return timecardService.deleteTimecards(updateUser, timecardHeaderId, 0);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setCrewTimecardService(CrewTimecardService crewTimecardService) {
		this.crewTimecardService = crewTimecardService;
	}
	
	@RequestMapping(value = "/crewTimecardController/saveModifiedTkValues", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	JSONObject saveModifiedTkValues(@RequestBody String params) throws Exception {
		logger.info("CrewTimecardController -> saveModifiedTkValues");
		JSONObject jsonVo = new JSONObject();
		String result = "";
		try {
			result = crewTimecardService.saveModifiedTkValues(params);
			if(result.equalsIgnoreCase("Success")) {
				jsonVo.put("status", "Success" );
				jsonVo.put("msg", "Cost Codes tracking keys updated Successfully");
			}else {
				jsonVo.put("status", "Fail" );
				jsonVo.put("msg", "Cost Codes tracking keys failed to updated");
			}
			
		}catch (Exception e) {
			jsonVo.put("status", "Fail" );
			jsonVo.put("msg", "Failed to update Cost codes tracking keys");
		}
		
		return jsonVo;
	}
}
