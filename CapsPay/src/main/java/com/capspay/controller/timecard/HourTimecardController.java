package com.capspay.controller.timecard;

import static com.capspay.utils.HtgConstants.HTG;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Map.Entry;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.setup.InvoiceDataVO;
import com.capspay.dto.timecard.*;
import com.capspay.model.eor.EorEmployeeDeduction;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.TimecardHeaderStatusUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.json.simple.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Lazy;
import org.springframework.core.env.Environment;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.model.common.TcHtgLog;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.service.timecard.FringeService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.service.timecard.TimecardIoService;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@RestController
public class HourTimecardController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(HourTimecardController.class);

	@Autowired
	HourTimecardService hourTimecardService;
	
	@Autowired
	HtgDeductionService htgDeductionService;
	
	@Autowired
	FringeService fringeService;
	
	@Autowired
	private TimecardIoService timecardIoService;
	
	@Autowired
	private TimecardService timecardService;
	
	@Autowired
	private CrewTimecardDao crewTimecardDao;

	@Autowired
	CrewTimecardService crewTimecardService;

	@Autowired
	Environment environment;

	@Autowired
	CommonDao commonDao;

	@Autowired
	@Lazy
	@Qualifier("snsSendMessage")
	CommonProducer gtnProducer;
	
	@RequestMapping(value = "/hourTimecardController/getHourTimecardHeaderDetail", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	TimecardHeaderDto getHourTimecardHeaderDetail(@RequestParam Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardController -> getHourTimecardHeaderDetail");
		TimecardHeaderDto timecardHeaderDto = new TimecardHeaderDto();
		try {
			timecardHeaderDto = hourTimecardService.getHourTimecardHeaderDetail(timecardHeaderId, false);
			return timecardHeaderDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/hourTimecardController/getHourTimecardHeaderOverrideDetail", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	TimecardHeaderDto getHourTimecardHeaderOverrideDetail(@RequestParam Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardController -> getHourTimecardHeaderOverrideDetail");
		TimecardHeaderDto timecardHeaderDto = new TimecardHeaderDto();
		HourTimecardDto hourTimecardDto = new HourTimecardDto();
		try {
			timecardHeaderDto = hourTimecardService.getHourTimecardHeaderDetail(timecardHeaderId, true);
			if (timecardHeaderDto != null) {
				// Re-Calculate Deductions  
				BeanUtils.copyProperties(timecardHeaderDto, hourTimecardDto);
				this.htgDeductionService.calculateHtgDeductions(hourTimecardDto,null);
			}
			return timecardHeaderDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/hourTimecardController/saveOrUpdateHourTimecard", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	HourTimecardDto saveOrUpdateHourTimecard(@RequestBody HourTimecardDto hourTimecardDto) throws Exception {
		Map<String,TcHtgLog> htgLog=new LinkedHashMap<String, TcHtgLog>();
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
        commonDao.saveAPILog(methodName, "saveOrUpdateHourTimecard", "saveOrUpdateHourTimecard for the Timecard Header Id " + hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser().toString());
		TcHtgLog logsHtg=new TcHtgLog();
		logsHtg.setBatchId(hourTimecardDto.getBatchId());
		logsHtg.setFirstName(CommonUtil.nullCheck(hourTimecardDto.getFirstName()));
		logsHtg.setHeaderId(hourTimecardDto.getTimecardHeaderId());
		logsHtg.setLast4Ssn(CommonUtil.nullCheck(hourTimecardDto.getSsn().substring(hourTimecardDto.getSsn().length()-4,hourTimecardDto.getSsn().length())));
		logsHtg.setLastName(CommonUtil.nullCheck(hourTimecardDto.getLastName()));
		logsHtg.setMessage("HTG-HC starts");
		logsHtg.setCreatedBy(Long.valueOf(hourTimecardDto.getUpdateUser()));
		logsHtg.setStep(methodName+"-HTG-HC starts");
		logsHtg.setCreatedOn(new Date());
		htgLog.put(logsHtg.getStep(),logsHtg);
		Integer result = 1;// 1-success, 0- Has Warnings, -1-Errored
		HomeStateDto homeStateDto = new HomeStateDto();
		Map<String, Object> params = new HashMap<String, Object>();
		try {
			hourTimecardDto = encodeClass(HourTimecardDto.class, hourTimecardDto);
			if (hourTimecardDto.getTimecardHeaderId() != null  && hourTimecardDto.getTimecardHeaderId() != 0) {
				// Delete all error or warning message
				params = new HashMap<String, Object>();
				params.put("timecardHeaderId", hourTimecardDto.getTimecardHeaderId());
				params.put("updateUser", hourTimecardDto.getUpdateUser());
				hourTimecardService.deleteTimecardMessages(params);	
			}
			
			if (hourTimecardDto.getIsOverride() == 1) {
				timecardService.deleteTimecards(hourTimecardDto.getUpdateUser(), hourTimecardDto.getTimecardHeaderOverridenFromId().toString(), hourTimecardDto.getIsOverride());
			}
			//set latest occupation to Timecard Header on gross delete
			List<Long> dltdGrossIds = new ArrayList<Long>();
			if (!hourTimecardDto.getHourTimecardGrossList().isEmpty()) {
				for (HourTimecardGrossDto htgDto : hourTimecardDto.getHourTimecardGrossList()) {
					if (htgDto !=null && htgDto.getDeleted() == 1
							&& hourTimecardDto.getContractUnionScheduleOccupationId() != htgDto.getContractUnionScheduleOccupationId()) {
						dltdGrossIds.add(htgDto.getTimecardGrossId());
					}
				}
			}

			// #6580 Changes
			if (hourTimecardDto.getIsHomeState() == 1) {
				HomeStateDto homeState = new HomeStateDto();
				homeState.setBatchId(hourTimecardDto.getBatchId());
				homeState.setProjectId(hourTimecardDto.getProjectId());
				homeState.setEorEmployeeId(hourTimecardDto.getEorEmployeeId());
				homeState.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
				homeState.setUpdateUser(hourTimecardDto.getUpdateUser());
				homeState.setProcessType(HTG);
				
				homeStateDto = hourTimecardService.validateHomeState(homeState);

				if (homeStateDto != null && homeStateDto.getIsError() == 0) {
					hourTimecardDto.setHomeStateLocationId(homeStateDto.getLocationId());
					hourTimecardDto.setHomeStateProjectLocationId(homeStateDto.getProjectLocationId());
					hourTimecardDto.setHomeStateWorkLocation(homeStateDto.getState());
				} else if (homeStateDto != null && homeStateDto.getIsError() == 1) {
					hourTimecardDto.setCalcError(1);
				}
			}

			Map<String, Object> paramsObj = new HashMap<String, Object>();
			paramsObj = new HashMap<String, Object>();
			paramsObj.put("timecardHeaderId", hourTimecardDto.getTimecardHeaderId());
			hourTimecardService.deleteTimecardMessages(paramsObj);

			hourTimecardDto = hourTimecardService.saveOrUpdateHourTimecard(hourTimecardDto, htgLog);
			hourTimecardService.updateTimecardDay(hourTimecardDto.getTimecardHeaderId());
			hourTimecardService.updateTimecardDayOccupation(hourTimecardDto.getTimecardHeaderId());
			if(!dltdGrossIds.isEmpty()){
				Integer occupationId = timecardService.getGrossOccupationId(hourTimecardDto.getTimecardHeaderId(), dltdGrossIds);
				if (CommonUtil.nullCheck(occupationId) > 0) {
					hourTimecardDto.setOccupationId(occupationId);
					timecardService.updateTchOccupation(hourTimecardDto.getTimecardHeaderId(),occupationId);
				}
			}
			if (homeStateDto != null && homeStateDto.getErrorMessage() != null) {
				List<TimeCardMessageDto> timecardMessageList = new ArrayList<TimeCardMessageDto>();
				TimeCardMessageDto timecardMessage = new TimeCardMessageDto();
				timecardMessage.setBatchId(hourTimecardDto.getBatchId());
				timecardMessage.setComputeMessage(homeStateDto.getErrorMessage());
				timecardMessage.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
				timecardMessage.setSeverity("E");
				timecardMessage.setUpdateUser(homeStateDto.getUpdateUser());
				timecardMessage.setDeleted(0);
				timecardMessage.setCreatedOn(DateUtil.getFullDate());
				
				timecardMessageList.add(timecardMessage);
				timecardService.insertHtgMessages(timecardMessageList);
			}
			
			if (hourTimecardDto != null) {
				
				Integer isHomePlanContract = timecardService.isHomePlanContract(hourTimecardDto.getContractId());
				if (isHomePlanContract !=null && isHomePlanContract == 0) {
					Integer isHomePlanPaid = timecardService.getHomePlanContract(hourTimecardDto.getUnionLocalId(),
							hourTimecardDto.getEorEmployeeId());
					if (isHomePlanPaid !=null && isHomePlanPaid == 1) {
						timecardIoService.insertTimecardMessage(hourTimecardDto.getBatchId(),hourTimecardDto.getSsn(),hourTimecardDto.getTimecardHeaderId(),hourTimecardDto.getUpdateUser());
						hourTimecardDto.setMessage("(W)Employee was paid under home plan contract before for this union, please verify the contract");
					}
				}
				//Updating the Employee Gross value with Rounded Gross
				if(hourTimecardDto.getTimecardHeaderId() != null) {
					crewTimecardDao.updateEmployeeGrossWithRoundingValue(hourTimecardDto.getTimecardHeaderId());
				}
				 //calculateEmployeeFringes = true;
				 Boolean calculateEmployeeFringes = hourTimecardDto.getIsEnableFringes() == 1 ? false : true;
				//Calculating Fringes
				if ("ACCR-PAYOUT".equalsIgnoreCase(hourTimecardDto.getBatchType())) {
					result = fringeService.calculateTimeCardFringes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), calculateEmployeeFringes, false,htgLog);
					if (result < 0) {
						hourTimecardDto.setFringeStatus("fringeError");
					} else if (result == 0) {
						hourTimecardDto.setFringeStatus("fringeWarnings");
					}
				} else {
					result = fringeService.calculateTimeCardFringes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), calculateEmployeeFringes, true,htgLog);
					if (result < 0) {
						hourTimecardDto.setFringeStatus("fringeError");
					} else if (result == 0) {
						hourTimecardDto.setFringeStatus("fringeWarnings");
					}
				}
				
				if (result >= 0) {
					timecardIoService.updatePayCodes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getBatchId());
				}
				// update sick time hours for previous tc, if 1 pay unit on same date
				/*timecardIoService.updateSickTimeHours(hourTimecardDto.getTimecardHeaderId());*/
				// Calculating Deductions
				String error = htgDeductionService.calculateHtgDeductions(hourTimecardDto,htgLog);
				// get call for employee 401K deductions rate
				if (!"ACCR-PAYOUT".equalsIgnoreCase(hourTimecardDto.getBatchType())) {
					result = fringeService.calculateTimeCardFringes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), calculateEmployeeFringes, true,htgLog);
					if (result < 0) {
						hourTimecardDto.setFringeStatus("fringeError");
					} else {
						hourTimecardDto.setFringeStatus(result == 0 ? "fringeWarnings" : hourTimecardDto.getFringeStatus());
						timecardIoService.updatePayCodes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getBatchId());
					}
				}
				if ((error != null && !error.isEmpty())) {
					hourTimecardDto.setMessage(error);
				} else if (homeStateDto != null && homeStateDto.getErrorMessage() != null) {
					hourTimecardDto.setMessage(homeStateDto.getErrorMessage());
				}
			}
			TcHtgLog logsHtgE=new TcHtgLog();
			logsHtgE.setBatchId(hourTimecardDto.getBatchId());
			logsHtgE.setFirstName(CommonUtil.nullCheck(hourTimecardDto.getFirstName()));
			logsHtgE.setHeaderId(hourTimecardDto.getTimecardHeaderId());
			logsHtgE.setLast4Ssn(CommonUtil.nullCheck(hourTimecardDto.getSsn().substring(hourTimecardDto.getSsn().length()-4,hourTimecardDto.getSsn().length())));
			logsHtgE.setLastName(CommonUtil.nullCheck(hourTimecardDto.getLastName()));
			logsHtgE.setMessage("HTG-HC ends");
			logsHtgE.setCreatedBy(Long.valueOf(hourTimecardDto.getUpdateUser()));
			logsHtgE.setStep(methodName+"-HTG-HC ends");
			logsHtgE.setCreatedOn(new Date());
			htgLog.put(logsHtgE.getStep(),logsHtgE);
			Long headerId=null;
			headerId=hourTimecardDto.getTimecardHeaderId();
			for (Entry<String, TcHtgLog> entry : htgLog.entrySet()) {
				TcHtgLog log=entry.getValue();
				log.setHeaderId(headerId);
				this.crewTimecardDao.saveHtgLog(log);
			}

			return hourTimecardDto;
		} catch (Exception e) {
			TimecardPaidGrossHeaderDto timecardPaidGrossHeaderDto = new TimecardPaidGrossHeaderDto();
			timecardPaidGrossHeaderDto.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
			timecardPaidGrossHeaderDto.setUpdateUser(hourTimecardDto.getUpdateUser());
			timecardService.updateTimeCardStatus(timecardPaidGrossHeaderDto, TimecardHeaderStatusUtils.getStatusValue("ERRORED"));
			commonDao.saveAPILog(methodName, "UpdateHourtimecard", "Exception occurred for Timecard :"+hourTimecardDto.getTimecardHeaderId()+ " " +ExceptionUtils.getStackTrace(e), hourTimecardDto.getUpdateUser() + "");

			TcHtgLog logsE=new TcHtgLog();
			logsE.setBatchId(hourTimecardDto.getBatchId());
			logsE.setFirstName(CommonUtil.nullCheck(hourTimecardDto.getFirstName()));
			logsE.setHeaderId(hourTimecardDto.getTimecardHeaderId());
			logsE.setLast4Ssn(CommonUtil.nullCheck(hourTimecardDto.getSsn().substring(hourTimecardDto.getSsn().length()-4,hourTimecardDto.getSsn().length())));
			logsE.setLastName(CommonUtil.nullCheck(hourTimecardDto.getLastName()));
			logsE.setMessage("HTG-HC Ends with Exception :"+ ExceptionUtils.getStackTrace(e));
			logsE.setCreatedBy(Long.valueOf(hourTimecardDto.getUpdateUser()));
			logsE.setStep(methodName+" HTG-HC ends");
			logsE.setCreatedOn(new Date());
			htgLog.put(logsE.getStep(),logsE);
			
			Long headerId=null;
			if(CommonUtil.nullCheck(hourTimecardDto.getTimecardHeaderId())==0) {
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
				headerId=hourTimecardDto.getTimecardHeaderId();	
			}		
				for (Entry<String, TcHtgLog> entry : htgLog.entrySet()) {
					TcHtgLog log=entry.getValue();
					log.setHeaderId(headerId);
					this.crewTimecardDao.saveHtgLog(log);
				}

			throw e;
		}
	}
	
	@RequestMapping(value = "/hourTimecardController/recalculateFringes", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	Integer recalculateFringes(Integer batchId, Integer timecardHeaderId, Integer userId , boolean calculateAccruals) throws Exception {
		logger.info("HourTimecardController -> recalculateFringes");
		try {
			Integer result = 1;
			long tchId = 0L;
			result = fringeService.calculateTimeCardFringes(timecardHeaderId, userId, true, calculateAccruals,null);
			if (result >= 0) {
				// update TCH  calc Error to 0
				tchId = (long) timecardHeaderId;
				fringeService.updateTimecardHeaderErrorFlag(tchId, false);
				timecardIoService.updatePayCodes(Long.valueOf(timecardHeaderId),  Long.valueOf(batchId));
			}
			return result;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/hourTimecardController/getEmployeeDetailsBySSN", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	HourTimecardDto getEmployeeDetailsBySSN(Integer eorId, Integer clientId, Integer projectId, Long batchId, String sscn, Integer eorEmployeeId, Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardController -> getEmployeeDetailsBySSN");
		sscn = escapeHtml(sscn);
		HourTimecardDto hourTimecard = new HourTimecardDto();
		try {
			hourTimecard = this.hourTimecardService.getEmployeeDetailsBySSN(eorId, clientId, projectId, batchId, sscn, eorEmployeeId, timecardHeaderId);
			return hourTimecard;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/hourTimecardController/getFringeErrorsList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<TimeCardMessageDto> getFringeErrorsList(Integer timecardHeaderId) throws Exception {
		logger.info("HourTimecardController -> getFringeErrorsList");
		
		try {
			return this.fringeService.getTimecardMessagesList(timecardHeaderId);
		} catch (Exception e) {
			throw e;
		}
	}

	public void setHourTimecardService(HourTimecardService hourTimecardService) {
		this.hourTimecardService = hourTimecardService;
	}
	
	@RequestMapping(value = "/hourTimecardController/saveModifiedTkValues", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	JSONObject saveModifiedTkValues(@RequestBody String params) throws Exception {
		logger.info("hourTimecardController -> saveModifiedTkValues");
		JSONObject jsonVo = new JSONObject();
		String result = "";
		try {
			result = hourTimecardService.saveModifiedTkValues(params);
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
	@RequestMapping(value = "hourTimecardController/getTaxTypeList", method = RequestMethod.POST, headers = "Accept=application/json")
	 public @ResponseBody List<TaxOverrideDto> getTaxTypeList(Long timecardHeaderId)throws Exception{
		List<TaxOverrideDto>  taxOverrideDto = new ArrayList<TaxOverrideDto>();
		taxOverrideDto = hourTimecardService.getTaxTypeList(timecardHeaderId);
		return taxOverrideDto;
	}
	@RequestMapping(value = "hourTimecardController/saveOrUpdateTaxOverrideAmount", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody List<TaxOverrideDto> saveOrUpdateTaxOverrideAmount(@RequestBody List<TaxOverrideDto> taxOverrideDto ) throws Exception{	
		return hourTimecardService.saveOrUpdateTaxOverrideAmount(taxOverrideDto);
	}

	@RequestMapping(value = "hourTimecardController/updateTimeCardPaidGrosses", method = RequestMethod.POST, headers = "Accept=application/json")
	public HourTimecardDto updateTimeCardPaidGrosses(@RequestBody TimecardPaidGrossHeaderDto timecardHeaderDto,boolean fromProjecEmployee) throws Exception {
		HourTimecardDto hourTimecardDto = new HourTimecardDto();
		timecardHeaderDto = encodeClass(TimecardPaidGrossHeaderDto.class, timecardHeaderDto);
		if(!fromProjecEmployee)
			updateTimeCardStatusFirst(timecardHeaderDto, 1);
		logger.info("Before Send To Queue TimeCard Id: " +timecardHeaderDto.getTimecardHeaderId());
		boolean status = gtnProducer.sendToQueue(CommonUtil.convertObjectToStr(timecardHeaderDto), ApplicationConstants.QUEUE_TYPE_PAIDGROSS, Priority.HIGH, null, String.valueOf(timecardHeaderDto.getTimecardHeaderId()));
		logger.info("After Send To Queue TimeCard Id: " +timecardHeaderDto.getTimecardHeaderId() +" Status :"+status);
		return hourTimecardDto;
	}

	private void updateTimeCardStatusFirst(TimecardPaidGrossHeaderDto timecardHeaderDto, Integer queueStatus) throws Exception {
		timecardService.updateTimeCardStatusFirst(timecardHeaderDto, queueStatus);
	}

	@RequestMapping(value = "hourTimecardController/getTimeCardHeaderStatusData", method = RequestMethod.GET, headers = "Accept=application/json")
	public List<TimecardHeaderStatusDto> getTimeCardHeaderStatusData(String timecardHeaderIds, HttpServletResponse response, HttpServletRequest request) throws Exception {
		timecardHeaderIds = escapeHtml(timecardHeaderIds);
		timecardHeaderIds = unescapeHtml(timecardHeaderIds);
		List<TimecardHeaderStatusDto> timecardHeaderDto = hourTimecardService.getTimeCardHeaderStatusData(timecardHeaderIds);
		return timecardHeaderDto;
	}
}
