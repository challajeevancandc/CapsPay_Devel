package com.capspay.controller.timecard;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.ArrayList;
import java.util.List;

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
import com.capspay.dto.combo.TCWorkStatusComboDto;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.OneDaySagHeaderDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.setup.ContractUnionScheduleOccupationService;
import com.capspay.service.setup.UnionService;
import com.capspay.service.system.WorkStatusService;
import com.capspay.service.timecard.FringeService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.service.timecard.OneDaySagTimecardService;
import com.capspay.service.timecard.TimecardIoService;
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

	@RequestMapping(value = "/oneDaySagTimecardController/getTimecardDefaultsSettingBySsn", method = RequestMethod.GET)
	public @ResponseBody
	OneDaySagHeaderDto getTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId, String timecardType, Integer isInternalUser) throws Exception {
		logger.info("OneDaySagTimecardController -> getTimecardDefaultsSettingBySsn");
		OneDaySagHeaderDto oneDaySagHeaderDto = new OneDaySagHeaderDto();
		List<TCWorkStatusComboDto> workStatusComboDtoList = new ArrayList<TCWorkStatusComboDto>();
		List<UnionComboDto> unionComboDtoList = new ArrayList<UnionComboDto>();
		List<TimecardOccupationComboDto> occupationList = new ArrayList<TimecardOccupationComboDto>();
		try {
			oneDaySagHeaderDto = this.oneDaySagTimecardService.getTimecardDefaultsSettingBySsn(eorId, clientId, projectId, batchId, ssn, eorEmployeeId, timecardHeaderId, timecardType);
			workStatusComboDtoList = workStatusService.getWorkStatusComboListByUnionId(oneDaySagHeaderDto.getContractType(), EMPTY_STRING, isInternalUser);
			oneDaySagHeaderDto.setWorkStatusList(workStatusComboDtoList);
			unionComboDtoList = this.unionService.getUnionLocalComboListForTimecard(clientId, projectId, oneDaySagHeaderDto.getLocationId(), oneDaySagHeaderDto.getContractType(), 0);
			oneDaySagHeaderDto.setUnionLocalList(unionComboDtoList);
			occupationList = this.contractUnionScheduleOccupationService.getOccupationComboListForTimecard(clientId, projectId, oneDaySagHeaderDto.getUnionId(), oneDaySagHeaderDto.getLocationId(), oneDaySagHeaderDto.getContractType(), 0);
			oneDaySagHeaderDto.setOccupationList(occupationList);
			return oneDaySagHeaderDto;
		} catch (Exception e) {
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
			oneDaySagHeaderDto = this.encodeClass(OneDaySagHeaderDto.class, oneDaySagHeaderDto);
			oneDaySagHeaderDto = oneDaySagTimecardService.saveOrUpdateOneDaySagTimecard(oneDaySagHeaderDto);
			
			if (oneDaySagHeaderDto != null) {
				timecardIoService.updatePayCodes(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getBatchId());
				// update sick time hours for previous tc, if 1 pay unit on same date
				/*timecardIoService.updateSickTimeHours(oneDaySagHeaderDto.getTimecardHeaderId());*/
				Integer result = -1;
				if (oneDaySagHeaderDto.getTimecardHeaderId() != null && oneDaySagHeaderDto.getTimecardHeaderId() > 0) {
					// Calculate Fringes
					if (oneDaySagHeaderDto.getBatchType() == "ACCR-PAYOUT") {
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
					if (isFringeError) {
						oneDaySagHeaderDto.setFringeStatus("fringeError");
					}
					oneDaySagHeaderDto.setTotalList(oneDaySagTimecardService.getPayDetails(oneDaySagHeaderDto.getTimecardHeaderId()));
				}

				int isHomePlanContract = timecardService.isHomePlanContract(oneDaySagHeaderDto.getContractId());
				if (isHomePlanContract == 0) {
					Integer isHomePlanPaid = timecardService.getHomePlanContract(oneDaySagHeaderDto.getUnionLocalId(),
							oneDaySagHeaderDto.getEorEmployeeId());
					if (isHomePlanPaid != null && isHomePlanPaid == 1) {
						oneDaySagHeaderDto.setIsHomePlan(isHomePlanPaid);
						List<TimeCardMessageDto> timecardMessageList = new ArrayList<TimeCardMessageDto>();
						TimeCardMessageDto timecardMessage = new TimeCardMessageDto();
						timecardMessage.setBatchId(hourTimecardDto.getBatchId());
						timecardMessage.setComputeMessage("Employee was paid under home plan contract before for this union, please verify the contract.");
						timecardMessage.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
						timecardMessage.setSeverity("E");
						timecardMessage.setUpdateUser(hourTimecardDto.getUpdateUser());
						timecardMessage.setDeleted(0);
						timecardMessage.setCreatedOn(DateUtil.getFullDate());			
						timecardMessageList.add(timecardMessage);
						timecardService.insertHtgMessages(timecardMessageList);
					}
				}
			
			}
			return oneDaySagHeaderDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/oneDaySagTimecardController/getTimecardHeaderDetail", method = RequestMethod.GET)
	public @ResponseBody
	OneDaySagHeaderDto getTimecardHeaderDetail(@RequestParam Long timecardHeaderId, String timecardType, Integer isInternalUser) throws Exception {
		logger.info("OneDaySagTimecardController -> getTimecardHeaderDetail");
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
