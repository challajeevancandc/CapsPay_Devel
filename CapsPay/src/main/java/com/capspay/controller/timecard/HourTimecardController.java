package com.capspay.controller.timecard;

import static com.capspay.utils.HtgConstants.HTG;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.timecard.HomeStateDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.timecard.HtgTimecardLog;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.htg.HtgService;
import com.capspay.service.timecard.FringeService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.service.timecard.TimecardIoService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.DateUtil;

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
	private HtgService htgService;
 
	@RequestMapping(value = "/hourTimecardController/getHourTimecardHeaderDetail", method = RequestMethod.GET)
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
	
	@RequestMapping(value = "/hourTimecardController/getHourTimecardHeaderOverrideDetail", method = RequestMethod.GET)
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
				this.htgDeductionService.calculateHtgDeductions(hourTimecardDto);
			}
			return timecardHeaderDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/hourTimecardController/saveOrUpdateHourTimecard", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	HourTimecardDto saveOrUpdateHourTimecard(@RequestBody HourTimecardDto hourTimecardDto) throws Exception {
		logger.info("HourTimecardController -> saveOrUpdateHourTimecard");
		Integer result = 1;// 1-success, 0- Has Warnings, -1-Errored
		HomeStateDto homeStateDto = new HomeStateDto();
		List<HtgTimecardLog> htgLogList = new ArrayList<HtgTimecardLog>();
		Map<String, Object> params = new HashMap<String, Object>();
		try {
			hourTimecardDto = this.encodeClass(HourTimecardDto.class, hourTimecardDto);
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
			
			hourTimecardDto = hourTimecardService.saveOrUpdateHourTimecard(hourTimecardDto);
			htgLogList.add(prepareSaveHtgLog(hourTimecardDto.getBatchId(), hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), "Update Timecard Day"));
			hourTimecardService.updateTimecardDay(hourTimecardDto.getTimecardHeaderId());
			htgLogList.add(prepareSaveHtgLog(hourTimecardDto.getBatchId(), hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), "Update Timecard Day Occupation"));
			hourTimecardService.updateTimecardDayOccupation(hourTimecardDto.getTimecardHeaderId());
			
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
				 //calculateEmployeeFringes = true;
				 Boolean calculateEmployeeFringes = hourTimecardDto.getIsEnableFringes() == 1 ? false : true;
				//Calculating Fringes
				if (hourTimecardDto.getBatchType() == "ACCR-PAYOUT") {
					htgLogList.add(prepareSaveHtgLog(hourTimecardDto.getBatchId(), hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), "Accur Payout Fringes"));
					result = fringeService.calculateTimeCardFringes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), calculateEmployeeFringes, false);
					if (result < 0) {
						hourTimecardDto.setFringeStatus("fringeError");
					} else if (result == 0) {
						hourTimecardDto.setFringeStatus("fringeWarnings");
					}
				} else {
					htgLogList.add(prepareSaveHtgLog(hourTimecardDto.getBatchId(), hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), "Calculate Timecard Fringes"));
					result = fringeService.calculateTimeCardFringes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), calculateEmployeeFringes, true);
					if (result < 0) {
						hourTimecardDto.setFringeStatus("fringeError");
					} else if (result == 0) {
						hourTimecardDto.setFringeStatus("fringeWarnings");
					}
				}
				
				if (result >= 0) {
					htgLogList.add(prepareSaveHtgLog(hourTimecardDto.getBatchId(), hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), "Update PayCodes"));
					timecardIoService.updatePayCodes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getBatchId());
				}
				// update sick time hours for previous tc, if 1 pay unit on same date
				/*timecardIoService.updateSickTimeHours(hourTimecardDto.getTimecardHeaderId());*/
				// Calculating Deductions
				htgLogList.add(prepareSaveHtgLog(hourTimecardDto.getBatchId(), hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), "Calculating Htg Deductions"));
				String error = htgDeductionService.calculateHtgDeductions(hourTimecardDto);
				htgService.insertHtgLogs(htgLogList,hourTimecardDto.getBatchId(), hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser());
				if ((error != null && !error.isEmpty())) {
					hourTimecardDto.setMessage(error);
				} else if (homeStateDto != null && homeStateDto.getErrorMessage() != null) {
					hourTimecardDto.setMessage(homeStateDto.getErrorMessage());
				}
			}
			return hourTimecardDto;
		} catch (Exception e) {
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
			result = fringeService.calculateTimeCardFringes(timecardHeaderId, userId, true, calculateAccruals);
			if (result >= 0) {
				// update TCH  calc Error to 0
				tchId = (long) timecardHeaderId;
				fringeService.updateTimecardHeaderErrorFlag(tchId, false);
				timecardIoService.updatePayCodes(new Long(timecardHeaderId), new Long(batchId));
			}
			return result;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/hourTimecardController/getEmployeeDetailsBySSN", method = RequestMethod.GET)
	public @ResponseBody
	HourTimecardDto getEmployeeDetailsBySSN(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardController -> getEmployeeDetailsBySSN");
		HourTimecardDto hourTimecard = new HourTimecardDto();
		try {
			hourTimecard = this.hourTimecardService.getEmployeeDetailsBySSN(eorId, clientId, projectId, batchId, ssn, eorEmployeeId, timecardHeaderId);
			return hourTimecard;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/hourTimecardController/getFringeErrorsList", method = RequestMethod.GET)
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
	
	private HtgTimecardLog prepareSaveHtgLog(Long batchId, Long timeCardId, Integer createUser, String processType) {
		HtgTimecardLog htgLog = new HtgTimecardLog();
		htgLog.setBatchId(batchId);
		htgLog.setTimecardHeaderId(timeCardId);
		htgLog.setProcessStartTime(DateUtil.getFullDate());
		htgLog.setProcessType(processType);
		htgLog.setCreatedBy(createUser);
		return htgLog;		
	}

}
