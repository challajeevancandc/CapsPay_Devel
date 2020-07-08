package com.capspay.controller.timecard;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.beanutils.BeanUtils;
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
import com.capspay.dto.batch.TimecardDto;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.GrossDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.RecalcFringeDto;
import com.capspay.dto.timecard.TimecardDetailDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.htg.HtgService;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.service.timecard.FringeService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.service.timecard.TimecardIoService;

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
	
	@RequestMapping(value = "/crewTimecardController/getCrewTimecardHeaderDetail", method = RequestMethod.GET)
	public @ResponseBody
	CrewTimecardHeaderDto getCrewTimecardHeaderDetail(@RequestParam Long timecardHeaderId, String timecardType) throws Exception {
		logger.info("CrewTimecardController -> getCrewTimecardHeaderDetail");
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
		logger.info("CrewTimecardController -> saveOrUpdateCrewTimecard");
		
		HourTimecardDto hourTimecardDto = new HourTimecardDto();
		boolean isFirstCompute = false;
		boolean isFringeError = false;
		int isMinWageError = 0;
		Map<String, Object> params = new HashMap<String, Object>();
		try {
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
			crewTimecardHeaderDto = crewTimecardService.saveOrUpdateCrewTimecard(crewTimecardHeaderDto);
			isMinWageError = crewTimecardHeaderDto.getIsMinWageError();
			
			if(crewTimecardHeaderDto != null && crewTimecardHeaderDto.getTimecardTypeId() != 2) {
				Integer isHomePlanContract = timecardService.isHomePlanContract(crewTimecardHeaderDto.getContractId());
				if (isHomePlanContract !=null && isHomePlanContract == 0) {
					Integer isHomePlanPaid = timecardService.getHomePlanContract(crewTimecardHeaderDto.getUnionLocalId(),
							crewTimecardHeaderDto.getEorEmployeeId());
					if (isHomePlanPaid != null && isHomePlanPaid == 1) {
						timecardIoService.insertTimecardMessage(crewTimecardHeaderDto.getBatchId(),crewTimecardHeaderDto.getTimecardHeaderId(),crewTimecardHeaderDto.getUpdateUser());
						crewTimecardHeaderDto.getMessageList().add(new MessageDto(1, "Employee was paid under home plan contract before for this union, please verify the contract. "));
					}
				}
			}
			
			Integer result = -1;
			//Calculating Fringes
			if (crewTimecardHeaderDto.getTimecardHeaderId() != null && crewTimecardHeaderDto.getIsSucces() == 1) {
				if (crewTimecardHeaderDto.getBatchType() == "ACCR-PAYOUT") {
					htgService.saveHtgLog(crewTimecardHeaderDto.getBatchId(), crewTimecardHeaderDto.getTimecardHeaderId(), Integer.valueOf(crewTimecardHeaderDto.getUpdateUser()), "Calculating Fringes ACCR-PAYOUT");
					result = fringeService.calculateTimeCardFringes(crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getUpdateUser(), true, false);
					if (result < 0) {
						isFringeError = true;
					}
				} else {
					htgService.saveHtgLog(crewTimecardHeaderDto.getBatchId(), crewTimecardHeaderDto.getTimecardHeaderId(), Integer.valueOf(crewTimecardHeaderDto.getUpdateUser()), "Calculating Fringes");
					result = fringeService.calculateTimeCardFringes(crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getUpdateUser(), true, true);
					if (result < 0) {
						isFringeError = true;
					}
				}
				
				if (result >= 0) {
					htgService.saveHtgLog(crewTimecardHeaderDto.getBatchId(), crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getUpdateUser(), "Update Fringe Paycodes");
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
					htgService.saveHtgLog(crewTimecardHeaderDto.getBatchId(), crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getUpdateUser(), "Calculating HTG Deductions");
					htgDeductionService.calculateHtgDeductions(hourTimecardDto);
				}
				htgService.saveHtgLog(crewTimecardHeaderDto.getBatchId(), crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getUpdateUser(), "Update TimecardHeader in Logs");
			}
			crewTimecardHeaderDto.setIsMinWageError(isMinWageError);	
			
			return crewTimecardHeaderDto;
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getMessage());
			throw e;
		}
	}
	
		
	@RequestMapping(value = "/crewTimecardController/recalculateFringes", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	RecalcFringeDto recalculateFringes(Integer batchId, Integer timecardHeaderId, Integer userId , boolean calculateAccruals) throws Exception {
		logger.info("CrewTimecardController -> recalculateFringes");
		RecalcFringeDto recalcFringeDto = new RecalcFringeDto();
		Long tchId = 0L;
		Integer isErrored =  0;
		tchId = Long.valueOf(timecardHeaderId.longValue());
		try {
			isErrored =  fringeService.checkTimecardIsErrored(tchId);
			if (isErrored == 1) {
				//recalcFringeDto.setFringeSuccess(false);
				recalcFringeDto.setErrorMessage("Timecard has errored before. Please compute it again.");
			} else {
				recalcFringeDto.setFringeSuccess(fringeService.calculateTimeCardFringes(timecardHeaderId, userId, calculateAccruals, calculateAccruals) >= 0 ? true : false);
				
				timecardIoService.updatePayCodes(new Long(timecardHeaderId), new Long(batchId));
				
				if (recalcFringeDto.isFringeSuccess()) {
					recalcFringeDto.setTotalList(crewTimecardService.getTotalWindowData(tchId));
				}
			}
			return recalcFringeDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/crewTimecardController/getCrewTimecardDefaultsSettingByBatchId", method = RequestMethod.GET)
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
	
	@RequestMapping(value = "/crewTimecardController/getCrewTimecardDefaultsSettingBySsn", method = RequestMethod.GET)
	public @ResponseBody
	CrewTimecardHeaderDto getCrewTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId, String timecardType) throws Exception {
		logger.info("CrewTimecardController -> getCrewTimecardDefaultsSettingBySsn");
		CrewTimecardHeaderDto crewTimecardHeaderDto = new CrewTimecardHeaderDto();
		try {
			crewTimecardHeaderDto = this.crewTimecardService.getCrewTimecardDefaultsSettingBySsn(eorId, clientId, projectId, batchId, ssn, eorEmployeeId, timecardHeaderId, timecardType);
			return crewTimecardHeaderDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/crewTimecardController/getTimecardDetails", method = RequestMethod.GET)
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
	
	@RequestMapping(value = "/crewTimecardController/getTimecardGrossList", method = RequestMethod.GET)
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
	
	@RequestMapping(value = "/crewTimecardController/getProjectEmployeeOccupationComboListForTimecard", method = RequestMethod.GET)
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
	
	@RequestMapping(value = "/crewTimecardController/getHolidayList", method = RequestMethod.POST)
	public @ResponseBody
	List<HolidayDateDto> getHolidayList(String clientType, String timecardType, 
			Integer contractId, String unionId, String startOfWeek, String endOfWeek,
			Long timecardHeaderId, Integer projectEmployeeId)
	{
		logger.info("CrewTimecardController -> getHolidayList");
		try {
			return this.crewTimecardService.getHolidayDateList(clientType, timecardType, contractId, unionId, startOfWeek, endOfWeek, timecardHeaderId, projectEmployeeId);
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/crewTimecardController/getBatchDefaultList", method = RequestMethod.GET)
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
			crewTimecardService.unDeleteTimecards(updateUser, timecardHeaderOverridenFromId, timecardHeaderId);
			return timecardService.deleteTimecards(updateUser, timecardHeaderId, 0);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setCrewTimecardService(CrewTimecardService crewTimecardService) {
		this.crewTimecardService = crewTimecardService;
	}
}
