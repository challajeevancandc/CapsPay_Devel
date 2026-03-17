package com.capspay.controller.timecard;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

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

import com.fasterxml.jackson.core.type.TypeReference;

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
import com.capspay.dto.timecard.TotalTrackingKeysUpdateDto;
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
			return oneDaySagHeaderDto;
		} catch (Exception e) {
			commonDao.saveAPILog("getTimecardDefaultsSettingBySsn", "In Catch Block", "Exception - "+ ExceptionUtils.getStackTrace(e) +" for TCHeaderId - " +timecardHeaderId,oneDaySagHeaderDto.getUpdateUser()+"");
			throw e;
		}
	}
	
	@RequestMapping(value = "/oneDaySagTimecardController/saveOrUpdateOneDaySagTimecard", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	OneDaySagHeaderDto saveOrUpdateOneDaySagTimecard(@RequestBody OneDaySagHeaderDto oneDaySagHeaderDto) throws Exception {
		logger.info("OneDaySagTimecardController -> saveOrUpdateOneDaySagTimecard");
		HourTimecardDto hourTimecardDto = new HourTimecardDto();
		boolean isFringeError = false;
		try {
			oneDaySagHeaderDto = encodeClass(OneDaySagHeaderDto.class, oneDaySagHeaderDto);
			oneDaySagHeaderDto = oneDaySagTimecardService.saveOrUpdateOneDaySagTimecard(oneDaySagHeaderDto);
			
			if (oneDaySagHeaderDto != null) {
				String methodName = new Throwable().getStackTrace()[0].getMethodName();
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
				if(CommonUtil.nullCheck(oneDaySagHeaderDto.getTimecardHeaderId()) > 0) {
					crewTimecardDao.updateEmployeeGrossWithRoundingValue(oneDaySagHeaderDto.getTimecardHeaderId());
				}
				timecardIoService.updatePayCodes(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getBatchId());
				//Calculating Non-Discretionary Gross for OT
				crewTimecardService.calculateNonDiscretionaryGrossOT(oneDaySagHeaderDto.getTimecardHeaderId(),oneDaySagHeaderDto.getUpdateUser());
				//Calculating Non-Discretionary Gross
				crewTimecardService.calculateNonDiscretionaryGrossMP(oneDaySagHeaderDto.getTimecardHeaderId(),oneDaySagHeaderDto.getUpdateUser());
				// update sick time hours for previous tc, if 1 pay unit on same date
				/*timecardIoService.updateSickTimeHours(oneDaySagHeaderDto.getTimecardHeaderId());*/
				Integer result = -1;
				if (oneDaySagHeaderDto.getTimecardHeaderId() != null && oneDaySagHeaderDto.getTimecardHeaderId() > 0) {
					// Calculate Fringes

					if ("ACCR-PAYOUT".equalsIgnoreCase(oneDaySagHeaderDto.getBatchType())) {
						result = fringeService.calculateTimeCardFringes(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getUpdateUser(), true, false);

						if (result < 0) {
							isFringeError = true;
						}
					} else {
						result = fringeService.calculateTimeCardFringes(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getUpdateUser(), true, true);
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
					htgDeductionService.calculateHtgDeductions(hourTimecardDto);
					// get call for employee 401K deductions rate
					if (!oneDaySagHeaderDto.getBatchType().equals("ACCR-PAYOUT")) {
						result = fringeService.calculateTimeCardFringes(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getUpdateUser(), true, true);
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
			return oneDaySagHeaderDto;
		} catch (Exception e) {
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

	@RequestMapping(value = "/oneDaySagTimecardController/getIsStandardTimeData", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Integer getIsStandardTimeData(@RequestParam Long batchId) throws Exception {
		logger.info("projectController -> getIsStandardTimeData");
		try {
			return oneDaySagTimecardService.getIsStandardTimeDataFromBatch(batchId);
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/oneDaySagTimecardController/updateBulkTotalTrackingKeys", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Map<String, Object> updateBulkTotalTrackingKeys(@RequestBody List<TotalTrackingKeysUpdateDto> updateDtoList) throws Exception {
		logger.info("OneDaySagTimecardController -> updateBulkTotalTrackingKeys");
		Map<String, Object> response = new HashMap<String, Object>();
		try {
			updateDtoList = encodeClassList(new TypeReference<List<TotalTrackingKeysUpdateDto>>(){}, updateDtoList);
			Integer result = oneDaySagTimecardService.updateBulkTotalTrackingKeys(updateDtoList);

			if (result > 0) {
				response.put("success", true);
				response.put("message", "Tracking keys updated successfully");
			} else {
				response.put("success", false);
				response.put("message", "No records were updated");
			}
			return response;
		} catch (Exception e) {
			logger.error("Error updating tracking keys: " + e.getMessage(), e);
			response.put("success", false);
			response.put("message", "Error updating tracking keys: " + e.getMessage());
			return response;
		}
	}

	public void setOneDaySagTimecardService(OneDaySagTimecardService oneDaySagTimecardService) {
		this.oneDaySagTimecardService = oneDaySagTimecardService;
	}
}
