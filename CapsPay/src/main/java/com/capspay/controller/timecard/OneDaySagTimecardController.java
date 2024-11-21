package com.capspay.controller.timecard;

import com.capspay.dto.eor.EorEmployeeGarnishmentDto;
import com.capspay.service.eor.EorEmployeeService;
import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Map.Entry;

import java.util.Optional;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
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
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.combo.TCWorkStatusComboDto;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.OneDaySagHeaderDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;
import com.capspay.model.common.TcHtgLog;
import com.capspay.model.eor.TimecardMessage;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.htg.HtgService;
import com.capspay.service.setup.ContractUnionScheduleOccupationService;
import com.capspay.service.setup.UnionService;
import com.capspay.service.system.WorkStatusService;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.service.timecard.FringeService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.service.timecard.OneDaySagTimecardService;
import com.capspay.service.timecard.TimecardIoService;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;

@RestController
public class OneDaySagTimecardController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(OneDaySagTimecardController.class);

	@Autowired
	OneDaySagTimecardService oneDaySagTimecardService;
	
	@Autowired
	private WorkStatusService workStatusService;
	
	@Autowired
	private UnionService unionService;
	
	@Autowired
	HtgDeductionService htgDeductionService;
	
	@Autowired
	private TimecardIoService timecardIoService;
	
	@Autowired
	FringeService fringeService;
	
	@Autowired
	ContractUnionScheduleOccupationService contractUnionScheduleOccupationService;
	
	@Autowired
	TimecardService timecardService;
	
	@Autowired
	HtgService htgService;
	
	@Autowired
	private CrewTimecardDao crewTimecardDao;
	
	@Autowired
	CommonDao commonDao;
	
	@Autowired
	TimecardMessageDao timecardMsgeDao;
	
	@Autowired
	CrewTimecardService crewTimecardService;

	@Autowired
	private EorEmployeeService eorEmployeeService;

	@RequestMapping(value = "/oneDaySagTimecardController/getTimecardDefaultsSettingBySsn", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	OneDaySagHeaderDto getTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String sscn, Integer eorEmployeeId, Long timecardHeaderId, String timecardType, Integer isInternalUser) throws Exception {
		logger.info("OneDaySagTimecardController -> getTimecardDefaultsSettingBySsn");
		sscn = escapeHtml(sscn);
		timecardType = escapeHtml(timecardType);
		OneDaySagHeaderDto oneDaySagHeaderDto = new OneDaySagHeaderDto();
		List<TCWorkStatusComboDto> workStatusComboDtoList = new ArrayList<TCWorkStatusComboDto>();
		List<UnionComboDto> unionComboDtoList = new ArrayList<UnionComboDto>();
		List<TimecardOccupationComboDto> occupationList = new ArrayList<TimecardOccupationComboDto>();
		try {
			oneDaySagHeaderDto = this.oneDaySagTimecardService.getTimecardDefaultsSettingBySsn(eorId, clientId, projectId, batchId, sscn, eorEmployeeId, timecardHeaderId, timecardType);
			workStatusComboDtoList = workStatusService.getWorkStatusComboListByUnionId(oneDaySagHeaderDto.getContractType(), EMPTY_STRING, isInternalUser);
			oneDaySagHeaderDto.setWorkStatusList(workStatusComboDtoList);
			unionComboDtoList = this.unionService.getUnionLocalComboListForTimecard(clientId, projectId, oneDaySagHeaderDto.getLocationId(), oneDaySagHeaderDto.getContractType(), 0);
			oneDaySagHeaderDto.setUnionLocalList(unionComboDtoList);
			occupationList = this.contractUnionScheduleOccupationService.getOccupationComboListForTimecard(clientId, projectId, oneDaySagHeaderDto.getUnionId(), oneDaySagHeaderDto.getLocationId(), oneDaySagHeaderDto.getContractType(), 0);
			oneDaySagHeaderDto.setOccupationList(occupationList);
			oneDaySagHeaderDto.setGarnishmentExists(eorEmployeeService.getEorEmployeeGarnishmentListByEorEmployeeId(eorEmployeeId).stream().anyMatch(data-> Optional.ofNullable(data.getIsActive()).isPresent() && data.getIsActive().compareTo(1)==0));
			return oneDaySagHeaderDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/oneDaySagTimecardController/saveOrUpdateOneDaySagTimecard", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	OneDaySagHeaderDto saveOrUpdateOneDaySagTimecard(@RequestBody OneDaySagHeaderDto oneDaySagHeaderDto) throws Exception {
		Map<String,TcHtgLog> htgLog=new HashMap<String, TcHtgLog>();
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		HourTimecardDto hourTimecardDto = new HourTimecardDto();
		boolean isFringeError = false;
		//htg log starts here
		TcHtgLog logHtg=new TcHtgLog();
		try {
		String ssn=CommonUtil.nullCheck(oneDaySagHeaderDto.getSsn());
		if(!"".equals(ssn)) {
			logHtg.setLast4Ssn(CommonUtil.nullCheck(oneDaySagHeaderDto.getSsn().substring(oneDaySagHeaderDto.getSsn().length()-4,oneDaySagHeaderDto.getSsn().length())));
				}
		logHtg.setBatchId(oneDaySagHeaderDto.getBatchId());
		logHtg.setFirstName(CommonUtil.nullCheck(oneDaySagHeaderDto.getFirstName()));
		logHtg.setHeaderId(oneDaySagHeaderDto.getTimecardHeaderId());
		logHtg.setLastName(CommonUtil.nullCheck(oneDaySagHeaderDto.getLastName()));
		logHtg.setMessage("HTG OneDaySag starts");
		logHtg.setCreatedBy(oneDaySagHeaderDto.getUpdateUser()!=null?Long.valueOf(oneDaySagHeaderDto.getUpdateUser()):null);
		logHtg.setStep(methodName+"-starts");
		logHtg.setCreatedOn(new Date());
		htgLog.put(logHtg.getStep(),logHtg);
		
			oneDaySagHeaderDto = encodeClass(OneDaySagHeaderDto.class, oneDaySagHeaderDto);
			oneDaySagHeaderDto = oneDaySagTimecardService.saveOrUpdateOneDaySagTimecard(oneDaySagHeaderDto,htgLog);
			
			if (oneDaySagHeaderDto != null) {
				String updatedUser = oneDaySagHeaderDto.getUpdateUser()+"";
				try {
					Map<String,String> result = new HashMap<String,String>();
					result = crewTimecardDao.getClientCOIErrorMessage(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getBatchId());
					
					if(result != null) {
						String coiWarningMsg = CommonUtil.nullCheck(result.get("coiWarningMsg").toString());
						Integer coiEmailSentOn = Integer.valueOf(CommonUtil.nullCheck(String.valueOf(result.get("coiExpireEmailSent"))));
						String amCustomerNumb = CommonUtil.nullCheck(result.get("amCustomerNum").toString());
						if(!"".equalsIgnoreCase(coiWarningMsg)) {
							commonDao.saveAPILog(methodName, "Computing OneDaySag", "Client COI expired for TCHeaderId : -" +oneDaySagHeaderDto.getTimecardHeaderId(),updatedUser);
							if(CommonUtil.nullCheck(oneDaySagHeaderDto.getIsClientUser())!=1) {
								oneDaySagHeaderDto.getMessageList().add(new MessageDto(0, coiWarningMsg));
							}
							if(0==coiEmailSentOn){
								commonDao.saveAPILog(methodName, "Computing OneDaySag", "Sending COI expire email will sent on TCHeaderId" +oneDaySagHeaderDto.getTimecardHeaderId(),updatedUser);
								String emailStatus=crewTimecardService.sendCOIErrorEmail(oneDaySagHeaderDto.getClientId(), oneDaySagHeaderDto.getBatchId(),amCustomerNumb, oneDaySagHeaderDto.getTimecardHeaderId());
								if(emailStatus.contains("successfully")) {
									crewTimecardDao.updateCOIExpireMailSentOn(oneDaySagHeaderDto.getTimecardHeaderId());
									commonDao.saveAPILog(methodName, "Computing OneDaySag", "mail sent and TCHeader table updated fro TCHeaderId" +oneDaySagHeaderDto.getTimecardHeaderId(),updatedUser);
								}
								
							}
							
							List<TimeCardMessageDto> timecardMessageList = new ArrayList<TimeCardMessageDto>();
							TimeCardMessageDto timecardMessage = new TimeCardMessageDto();
							timecardMessage.setBatchId(oneDaySagHeaderDto.getBatchId());
							timecardMessage.setComputeMessage(coiWarningMsg);
							timecardMessage.setTimecardHeaderId(oneDaySagHeaderDto.getTimecardHeaderId());
							timecardMessage.setSeverity("W");
							timecardMessage.setUpdateUser(oneDaySagHeaderDto.getUpdateUser());
							timecardMessage.setDeleted(0);
							timecardMessage.setCreatedOn(DateUtil.getFullDate());
							timecardMessage.setProcessType("HTG");
							timecardMessageList.add(timecardMessage);
							timecardService.insertHtgMessages(timecardMessageList);
						}
					}
				}catch (Exception e) {
					commonDao.saveAPILog(methodName, "Computing OneDaySag", "Exception - "+e.getMessage()+" for TCHeaderId - " +oneDaySagHeaderDto.getTimecardHeaderId(),updatedUser);
				}
				// Updating Employee Gross Value Rounding Gross
				if(oneDaySagHeaderDto.getTimecardHeaderId() != null) {
					crewTimecardDao.updateEmployeeGrossWithRoundingValue(oneDaySagHeaderDto.getTimecardHeaderId());
				}
				timecardIoService.updatePayCodes(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getBatchId());

				//Calculating Non-Discretionary Gross
				crewTimecardService.calculateNonDiscretionaryGross(oneDaySagHeaderDto.getTimecardHeaderId(),oneDaySagHeaderDto.getUpdateUser());

				//Calculating Non-Discretionary Gross for OT
				crewTimecardService.calculateNonDiscretionaryGrossforOverTime(oneDaySagHeaderDto.getTimecardHeaderId(),oneDaySagHeaderDto.getUpdateUser());
				// update sick time hours for previous tc, if 1 pay unit on same date
				/*timecardIoService.updateSickTimeHours(oneDaySagHeaderDto.getTimecardHeaderId());*/
				Integer result = -1;
				if (oneDaySagHeaderDto.getTimecardHeaderId() != null && oneDaySagHeaderDto.getTimecardHeaderId() > 0) {
					// Calculate Fringes
					if ("ACCR-PAYOUT".equalsIgnoreCase(oneDaySagHeaderDto.getBatchType())) {
						result = fringeService.calculateTimeCardFringes(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getUpdateUser(), true, false,htgLog);
						if (result < 0) {
							isFringeError = true;
						}
					} else {
						result = fringeService.calculateTimeCardFringes(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getUpdateUser(), true, true,htgLog);
						if (result < 0) {
							isFringeError = true;
						}
					}
					
					if (result >= 0) {
						timecardIoService.updatePayCodes(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getBatchId());
					}
					
					// Calculate Deductions
					BeanUtils.copyProperties(hourTimecardDto, oneDaySagHeaderDto);
					hourTimecardDto.setTotalGross(oneDaySagHeaderDto.getTotalEmployeeGross());
					htgDeductionService.calculateHtgDeductions(hourTimecardDto,htgLog);
					// get call for employee 401K deductions rate
					if (!oneDaySagHeaderDto.getBatchType().equals("ACCR-PAYOUT")) {
						result = fringeService.calculateTimeCardFringes(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getUpdateUser(), true, true,htgLog);
						if (result >= 0) {
							timecardIoService.updatePayCodes(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getBatchId());
						}else {
							isFringeError = true;
						}
					}
					if (isFringeError) {
						oneDaySagHeaderDto.setFringeStatus("fringeError");
					}
					oneDaySagHeaderDto.setTotalList(oneDaySagTimecardService.getPayDetails(oneDaySagHeaderDto.getTimecardHeaderId()));
				}
			}
			TcHtgLog logHtgE=new TcHtgLog();
			if(!"".equals(ssn)) {
				logHtg.setLast4Ssn(CommonUtil.nullCheck(oneDaySagHeaderDto.getSsn().substring(oneDaySagHeaderDto.getSsn().length()-4,oneDaySagHeaderDto.getSsn().length())));
			}
			logHtgE.setBatchId(oneDaySagHeaderDto.getBatchId());
			logHtgE.setFirstName(CommonUtil.nullCheck(oneDaySagHeaderDto.getFirstName()));
			logHtgE.setHeaderId(oneDaySagHeaderDto.getTimecardHeaderId());
			logHtgE.setLastName(CommonUtil.nullCheck(oneDaySagHeaderDto.getLastName()));
			logHtgE.setMessage("HTG OneDaySag Ends");
			logHtgE.setCreatedBy(Long.valueOf(oneDaySagHeaderDto.getUpdateUser()));
			logHtgE.setStep(methodName+"-ends");
			logHtgE.setCreatedOn(new Date());
			htgLog.put(logHtgE.getStep(),logHtgE);
			Long headerId=null;
			headerId=oneDaySagHeaderDto.getTimecardHeaderId();
			for (Entry<String, TcHtgLog> entry : htgLog.entrySet()) {
				TcHtgLog log=entry.getValue();
				log.setHeaderId(headerId);
				this.crewTimecardDao.saveHtgLog(log);
			}
			return oneDaySagHeaderDto;
		} catch (Exception e) {
			TcHtgLog logs=new TcHtgLog();
			TcHtgLog logsE=new TcHtgLog();
			String ssnE=CommonUtil.nullCheck(oneDaySagHeaderDto.getSsn());
			if(!"".equals(ssnE)) {
				logs.setLast4Ssn(CommonUtil.nullCheck(oneDaySagHeaderDto.getSsn().substring(oneDaySagHeaderDto.getSsn().length()-4,oneDaySagHeaderDto.getSsn().length())));
				}
			logs.setBatchId(oneDaySagHeaderDto.getBatchId());
			logs.setFirstName(CommonUtil.nullCheck(oneDaySagHeaderDto.getFirstName()));
			logs.setHeaderId(oneDaySagHeaderDto.getTimecardHeaderId());
			logs.setLastName(CommonUtil.nullCheck(oneDaySagHeaderDto.getLastName()));
			logs.setMessage("HTG OneDaySag Ends With Exception - "+ ExceptionUtils.getStackTrace(e));
			logs.setCreatedBy(Long.valueOf(oneDaySagHeaderDto.getUpdateUser()));
			logs.setStep(methodName+"-ends");
			logs.setCreatedOn(new Date());
			htgLog.put(logs.getStep(),logs);
			
		Long headerId=null;
		if(CommonUtil.nullCheck(oneDaySagHeaderDto.getTimecardHeaderId())==0) {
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
			headerId=oneDaySagHeaderDto.getTimecardHeaderId();	
		}		
			for (Entry<String, TcHtgLog> entry : htgLog.entrySet()) {
				TcHtgLog log=entry.getValue();
				log.setHeaderId(headerId);
				this.crewTimecardDao.saveHtgLog(log);
			}

			throw e;
		}
	}
	
	@RequestMapping(value = "/oneDaySagTimecardController/getTimecardHeaderDetail", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	OneDaySagHeaderDto getTimecardHeaderDetail(@RequestParam Long timecardHeaderId, String timecardType, Integer isInternalUser) throws Exception {
		logger.info("OneDaySagTimecardController -> getTimecardHeaderDetail");
		timecardType = escapeHtml(timecardType);
		OneDaySagHeaderDto oneDaySagHeaderDto = new OneDaySagHeaderDto();
		List<TCWorkStatusComboDto> workStatusComboDtoList = new ArrayList<TCWorkStatusComboDto>();
		List<UnionComboDto> unionComboDtoList = new ArrayList<UnionComboDto>();
		List<TimecardOccupationComboDto> occupationList = new ArrayList<TimecardOccupationComboDto>();
		try {
			oneDaySagHeaderDto = oneDaySagTimecardService.getTimecardHeaderDetail(timecardHeaderId, timecardType);
			if (oneDaySagHeaderDto != null) {
				workStatusComboDtoList = workStatusService.getWorkStatusComboListByUnionId(oneDaySagHeaderDto.getContractType(), EMPTY_STRING, isInternalUser);
				oneDaySagHeaderDto.setWorkStatusList(workStatusComboDtoList);
				unionComboDtoList = this.unionService.getUnionLocalComboListForTimecard(oneDaySagHeaderDto.getClientId(), oneDaySagHeaderDto.getProjectId(), oneDaySagHeaderDto.getLocationId(), oneDaySagHeaderDto.getContractType(), 0);
				oneDaySagHeaderDto.setUnionLocalList(unionComboDtoList);
				occupationList = this.contractUnionScheduleOccupationService.getOccupationComboListForTimecard(oneDaySagHeaderDto.getClientId(), oneDaySagHeaderDto.getProjectId(), oneDaySagHeaderDto.getUnionId(), oneDaySagHeaderDto.getLocationId(), oneDaySagHeaderDto.getContractType(), 0);
				oneDaySagHeaderDto.setOccupationList(occupationList);
				oneDaySagHeaderDto.setTotalList(oneDaySagTimecardService.getPayDetails(timecardHeaderId));
			}
			return oneDaySagHeaderDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setOneDaySagTimecardService(OneDaySagTimecardService oneDaySagTimecardService) {
		this.oneDaySagTimecardService = oneDaySagTimecardService;
	}
}
