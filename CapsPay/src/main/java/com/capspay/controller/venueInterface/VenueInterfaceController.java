package com.capspay.controller.venueInterface;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.controller.ErrorHandlingController;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.dto.client.ClientDto;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.venueInterface.*;
import com.capspay.model.projects.PayrollInput;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.client.ClientService;
import com.capspay.service.client.ProjectService;
import com.capspay.service.venueInterface.*;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.VenueInterfaceStatusEnum;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@RestController
public class VenueInterfaceController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(VenueInterfaceController.class);

	public  enum ReturnStatus {
		SUCCESSFUL_SUBMISSION, FAIL_SUBMISSION
	}
	@Autowired
	private VenueInterfaceBatchService VenueInterfaceBatchService;
	
	@Autowired
	private VenueInterfaceAuditService venueInterfaceAuditService;
	
	@Autowired
	private VenueInterfaceEmployeeService venueInterfaceEmployeeService;
	
	@Autowired
	private VenueInterfaceTimecardService venueInterfaceTimecardService;
	
	@Autowired 
	private VenueInterfaceUtilService venueInterfaceUtilService;
	
	@Autowired
	private ClientService clientService;
	
	@Autowired
	private ProjectService projectService;
	
    @Autowired
    private VenueInterfaceEmployeeUtilService venueInterfaceEmployeeUtilService;
    
    @Autowired
	TimecardService timecardService;

	@Autowired
	private CommonDao commonDao;

	@Autowired
	private PayrollInputDao payrollInputDao;

	@Autowired
	private BatchEventProducerFPSProxy batchEventProducerFPSProxy;

	@SuppressWarnings("unused")
	@RequestMapping(value = "/venueInterfaceController/venueInterfaceProcess", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public String venueInterfaceProcess(@RequestBody String batchId) {
		logger.info("venueInterfaceController -> venueInterfaceProcess " + batchId);
		VenueInterfaceBatchDto venueInterfaceBatchDto = new VenueInterfaceBatchDto();
		PayrollInput payrollInput = new PayrollInput();
		payrollInput.setPayrollInput("Interface Batch Id : " + batchId);
		payrollInput.setPayrollInputSource("VENUEINTERFACE");
		payrollInput.setPayrollInputType("VENUEINTERFACE");
		payrollInput.setIsErrored(0);
		payrollInput.setIsProcessed(0);
		Long interfaceBatchId = Long.valueOf(batchId.trim());
		venueInterfaceBatchDto = VenueInterfaceBatchService.getVenueInterfaceBatch(interfaceBatchId);
		payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, CommonUtil.nullCheck(venueInterfaceBatchDto.getUpdateUser()));
		if(venueInterfaceBatchDto!=null){
			commonDao.saveAPILog("venueInterfaceProcess", "getVenueInterfaceBatch", "getVenueInterfaceBatch clientId: " + venueInterfaceBatchDto.getClientId() + "Interface Batch Id : " + interfaceBatchId, venueInterfaceBatchDto.getUserId());
		}
		List<VenueInterfaceTimecardDto> venueInterfaceTimecardsList = null;
		try {
			batchId = encodeClass(String.class, batchId);
			VenueInterfaceAuditDto venueInterfaceAuditDto = null;
			ClientDto clientDto = null;
			ClientHeaderComboDto clientHeaderComboDto = null;
			ProjectHeaderComboDto projectHeaderComboDto = new ProjectHeaderComboDto();
			ProjectDto projectDto = null;

			if (batchId.isEmpty()) {
				return "Error - Batch Id is null";
			}
			try {
				venueInterfaceTimecardsList = venueInterfaceTimecardService.getVenueInterfaceTimecardListForBatch(interfaceBatchId);
				if (venueInterfaceTimecardsList == null || venueInterfaceTimecardsList.isEmpty()) {
					throw new Exception("Timecards for interfaceBatch " + interfaceBatchId + " cannot be processed because no timecards were found in the staging tables. Please verify that all parameters are correct.");
				}
			} catch (Exception e) {
				// This an exception not intentionally thrown!
				venueInterfaceAuditDto = new VenueInterfaceAuditDto();
				venueInterfaceAuditDto.setStatus(ReturnStatus.FAIL_SUBMISSION.name());
				venueInterfaceAuditDto.setMessage("Timecards for interfaceBatch " + interfaceBatchId + " cannot be processed because no timecards were found in the staging tables. Please verify that all parameters are correct.");
				commonDao.saveAPILog("venueInterfaceProcess", "getVenueInterfaceTimecardListForBatch in Exception Block", "Timecards for interfaceBatch " + interfaceBatchId + " cannot be processed because no timecards were found in the staging tables. Please verify that all parameters are correct." + ExceptionUtils.getStackTrace(e), venueInterfaceBatchDto.getUserId());
				payrollInput.setException(ExceptionUtils.getStackTrace(e));
				payrollInput.setIsErrored(1);
				payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, CommonUtil.nullCheck(venueInterfaceBatchDto.getUpdateUser()));
				return e.getMessage();
			}
			try {
				if(CommonUtil.nullCheck(venueInterfaceBatchDto.getUpdateUser())==0){
					throw new Exception("UserId is null or zero");
				}
			} catch (Exception e) {
				venueInterfaceAuditDto = new VenueInterfaceAuditDto();
				venueInterfaceAuditDto.setStatus(ReturnStatus.FAIL_SUBMISSION.name());
				venueInterfaceAuditDto.setMessage("Venue Batch -" + interfaceBatchId + "- cannot be processed. Please check to make sure all parameters are correct.");
				commonDao.saveAPILog("venueInterfaceProcess", "getVenueInterfaceBatch in Exception Block ", "Venue Batch -" + interfaceBatchId + "- cannot be processed. Please check to make sure all parameters are correct."+" Reason :"+ExceptionUtils.getStackTrace(e), venueInterfaceBatchDto.getUserId());
				payrollInput.setException(ExceptionUtils.getStackTrace(e));
				payrollInput.setIsErrored(1);
				payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, CommonUtil.nullCheck(venueInterfaceBatchDto.getUpdateUser()));
				return "Venue Batch -" + interfaceBatchId + "- cannot be processed. Please check to make sure all parameters are correct. Reason : "+ ExceptionUtils.getStackTrace(e);
			}

			if (venueInterfaceBatchDto == null) {
				venueInterfaceAuditDto = new VenueInterfaceAuditDto();
				venueInterfaceAuditDto.setInterfaceBatchId(interfaceBatchId);
				venueInterfaceAuditDto.setStatus(VenueInterfaceStatusEnum.ERRORED.name());
				venueInterfaceAuditDto.setMessage("Batch " + interfaceBatchId + " is not in the database. Batch aborted.");
				if(venueInterfaceBatchDto!=null){
					commonDao.saveAPILog("venueInterfaceProcess", "venueInterfaceBatchDto is null", "Batch " + interfaceBatchId + " is not in the database. Batch aborted.", venueInterfaceBatchDto.getUserId());
				}
				venueInterfaceAuditService.saveOrUpdateVenueInterfaceAudit(venueInterfaceAuditDto);
			}

			//here delete code
			venueInterfaceTimecardService.deleteTimecards(venueInterfaceBatchDto.getUpdateUser(), interfaceBatchId);
			BatchEventDto batchEventDto = new BatchEventDto(interfaceBatchId);
			batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.DELETE);

			venueInterfaceBatchDto.setBatchId(null);
			venueInterfaceBatchDto.setMessage(null);
			venueInterfaceBatchDto.setStatus(null);

			try {
				clientDto = new ClientDto();
				List<ClientHeaderComboDto> headerComboDtoList = clientService.getCurrentClientDetailByClientId(venueInterfaceBatchDto.getClientId(), venueInterfaceBatchDto.getUpdateUser());
				if(headerComboDtoList==null || headerComboDtoList.isEmpty()){
					throw new Exception("User is not associated with the given client "+venueInterfaceBatchDto.getClientName());
				}
				clientHeaderComboDto= headerComboDtoList.get(0);
				if(clientHeaderComboDto!=null){
					commonDao.saveAPILog("venueInterfaceProcess", "getCurrentClientDetailByClientId", "getCurrentClientDetailByClientId :" + clientHeaderComboDto.getClientId() + "Interface Batch Id : " + interfaceBatchId, venueInterfaceBatchDto.getUserId());
					BeanUtils.copyProperties(clientDto, clientHeaderComboDto);
				}else{
					throw new Exception("User is not associated with the given client "+venueInterfaceBatchDto.getClientName());
				}
			} catch (Exception e) {
				logger.error("Exception in Class : "  + ExceptionUtils.getStackTrace(e));
				payrollInput.setException(ExceptionUtils.getStackTrace(e));
				payrollInput.setIsErrored(1);
				payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, CommonUtil.nullCheck(venueInterfaceBatchDto.getUpdateUser()));
				return "User is not associated with the given client " + venueInterfaceBatchDto.getClientName();
			}

			try {
				projectDto = new ProjectDto();
				List<ProjectHeaderComboDto> projectHeaderComboDtoList = projectService.getCurrentProjectDetailByProjectId(venueInterfaceBatchDto.getProjectId());
				projectHeaderComboDto=(projectHeaderComboDtoList != null && !projectHeaderComboDtoList.isEmpty())? projectHeaderComboDtoList.get(0) : new ProjectHeaderComboDto();
				commonDao.saveAPILog("venueInterfaceProcess", "getCurrentProjectDetailByProjectId", "getCurrentProjectDetailByProjectId clientId:" + projectHeaderComboDto.getClientId() + "Interface Batch Id : " + interfaceBatchId, venueInterfaceBatchDto.getUserId());
				if (projectHeaderComboDto.getIsCFWTExempt() == null) {
					projectHeaderComboDto.setIsCFWTExempt(0);
				}
				if (projectHeaderComboDto.getIsZipReports() == null) {
					projectHeaderComboDto.setIsZipReports(0);
				}
				BeanUtils.copyProperties(projectDto, projectHeaderComboDto);
			} catch (Exception e) {
				commonDao.saveAPILog("venueInterfaceProcess", "getCurrentProjectDetailByProjectId in Exception Block", "getCurrentProjectDetailByProjectId clientId:" + projectHeaderComboDto.getClientId() + "Interface Batch Id : " + interfaceBatchId, venueInterfaceBatchDto.getUserId());
				payrollInput.setException(ExceptionUtils.getStackTrace(e));
				payrollInput.setIsErrored(1);
				payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, CommonUtil.nullCheck(venueInterfaceBatchDto.getUpdateUser()));
			}
			// Retrieve and initially validate the employees
			List<VenueInterfaceEmployeeDto> viEmpList = null;
			try {
				viEmpList = venueInterfaceEmployeeService.getVenueInterfaceEmployee(interfaceBatchId);
			} catch (Exception e) {
				venueInterfaceAuditDto = new VenueInterfaceAuditDto();
				venueInterfaceAuditDto.setInterfaceBatchId(interfaceBatchId);
				venueInterfaceAuditDto.setStatus(ReturnStatus.FAIL_SUBMISSION.name());
				venueInterfaceAuditDto.setMessage("Employees for interface_batch " + venueInterfaceBatchDto.getInterfaceBatchId() + " cannot be processed. Please check to make sure all parameters are correct.");
				commonDao.saveAPILog("venueInterfaceProcess", "getVenueInterfaceEmployee in Exception Block", "Employees for interface_batch " + venueInterfaceBatchDto.getInterfaceBatchId() + " cannot be processed. Please check to make sure all parameters are correct."+ExceptionUtils.getStackTrace(e), venueInterfaceBatchDto.getUserId());
				payrollInput.setException(ExceptionUtils.getStackTrace(e));
				payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, CommonUtil.nullCheck(venueInterfaceBatchDto.getUpdateUser()));
				return "Employees for interface_batch " + venueInterfaceBatchDto.getInterfaceBatchId() + " cannot be processed. Please check to make sure all parameters are correct.";
			}

			if (viEmpList != null && !viEmpList.isEmpty()) {
				Map<VenueInterfaceEmployeeDto, String> invalidatedViEmpList = venueInterfaceEmployeeUtilService.validateEmployeeList(viEmpList);
				if (!invalidatedViEmpList.isEmpty()) {
					// Put together a list of invalid employees and the reason they were rejected

					StringBuilder reasons = new StringBuilder();
					reasons.append(invalidatedViEmpList.size()).append(" Employees have been invalidated.");
					for (Map.Entry<VenueInterfaceEmployeeDto, String> empRow : invalidatedViEmpList.entrySet()) {
						reasons.append(empRow.getKey().getSsn()).append(" ").append(empRow.getKey().getLastName()).append(",").append(empRow.getKey().getFirstName()).append(" - ").append(invalidatedViEmpList.get(empRow));

					}
					venueInterfaceAuditDto = new VenueInterfaceAuditDto();
					venueInterfaceAuditDto.setInterfaceBatchId(interfaceBatchId);
					venueInterfaceAuditDto.setStatus(VenueInterfaceStatusEnum.ERRORED.name());
					venueInterfaceAuditDto.setMessage(reasons.toString());

					venueInterfaceAuditService.saveOrUpdateVenueInterfaceAudit(venueInterfaceAuditDto);
				}
			}

			//Retrieve and initially validate the timecards
			try {
				for (VenueInterfaceTimecardDto venueInterfaceTimecardDto : venueInterfaceTimecardsList) {
					if (CommonUtil.nullCheck(venueInterfaceTimecardDto.getCostCode()) != null) {
						venueInterfaceTimecardDto.setCostCode(venueInterfaceTimecardDto.getCostCode().toUpperCase());
					}
				}
			} catch (Exception e) {
				// This an exception not intentionally thrown!
				venueInterfaceAuditDto = new VenueInterfaceAuditDto();
				venueInterfaceAuditDto.setStatus(ReturnStatus.FAIL_SUBMISSION.name());
				venueInterfaceAuditDto.setMessage("Timecards for interfaceBatch " + venueInterfaceBatchDto.getInterfaceBatchId() + " cannot be processed. Please check to make sure all parameters are correct.");
				commonDao.saveAPILog("venueInterfaceProcess", "getVenueInterfaceTimecardListForBatch in Exception Block", "Timecards for interfaceBatch " + venueInterfaceBatchDto.getInterfaceBatchId() + " cannot be processed. Please check to make sure all parameters are correct."+ExceptionUtils.getStackTrace(e), venueInterfaceBatchDto.getUserId());
				payrollInput.setException(ExceptionUtils.getStackTrace(e));
				payrollInput.setIsErrored(1);
				payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, CommonUtil.nullCheck(venueInterfaceBatchDto.getUpdateUser()));
				return "Timecards for interfaceBatch " + venueInterfaceBatchDto.getInterfaceBatchId() + " cannot be processed. Please check to make sure all parameters are correct.";
			}

			venueInterfaceAuditDto = new VenueInterfaceAuditDto();
			venueInterfaceAuditDto.setInterfaceBatchId(interfaceBatchId);
			venueInterfaceAuditDto.setStatus(VenueInterfaceStatusEnum.VALIDATED.name());

			VenueInterfaceJobDto job = new VenueInterfaceJobDto();
			job.setVenueBatch(venueInterfaceBatchDto);
			job.setVenueTimecardList(venueInterfaceTimecardsList);
			job.setVenueEmployeeList(viEmpList);
			job.setClientRow(clientDto);
			job.setProjectRow(projectDto);
			try {
				List<TimeCardMessageDto> timecardMessageList = new ArrayList<TimeCardMessageDto>();
				String successMessage;

				commonDao.saveAPILog("venueInterfaceProcess", "processVenueInterfaceJob", "Entering into processVenueInterfaceJob :" + job.getClientRow().getClientId() + "Interface Batch Id : " + interfaceBatchId, venueInterfaceBatchDto.getUserId());

				if (job.getVenueEmployeeList() != null && job.getVenueEmployeeList().size() > 0) {
					venueInterfaceUtilService.processVenueEmployees(job);
				}

				if (job.getVenueTimecardList() != null && job.getVenueTimecardList().size() > 0) {
					timecardMessageList = venueInterfaceUtilService.processVenueTimecards(job);
				}
				venueInterfaceUtilService.updateBatchStatus(job.getVenueBatch());

				successMessage = "Timecards Imported Successfully in batch # " + job.getVenueBatch().getBatchId();

				if (timecardMessageList != null && !timecardMessageList.isEmpty()) {
					timecardService.insertHtgMessages(timecardMessageList);
					for (TimeCardMessageDto timeCardMessageDto : timecardMessageList) {
						successMessage = successMessage.concat("\n" + timeCardMessageDto.getComputeMessage());
					}
				}
				payrollInput.setPayrollInputSent(successMessage);
				payrollInput.setIsProcessed(1);
				payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, CommonUtil.nullCheck(venueInterfaceBatchDto.getUpdateUser()));
				commonDao.saveAPILog("venueInterfaceProcess", "processVenueInterfaceJob", "Timecards Imported Successfully in batch # " + job.getVenueBatch().getBatchId(), venueInterfaceBatchDto.getUserId());
				return successMessage;
			} catch (Exception e) {
				logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + ExceptionUtils.getStackTrace(e));
				commonDao.saveAPILog("venueInterfaceProcess", "processVenueInterfaceJob in Exception Block", "Timecards not imported because of Exceptions " +  ExceptionUtils.getStackTrace(e), venueInterfaceBatchDto.getUserId());
				payrollInput.setException(ExceptionUtils.getStackTrace(e));
				payrollInput.setIsErrored(1);
				payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, CommonUtil.nullCheck(venueInterfaceBatchDto.getUpdateUser()));
				return "Timecards not imported because of Exceptions";
			}

		} catch (Exception e) {
			logger.error("Exception in Class : "  + ExceptionUtils.getStackTrace(e));
			commonDao.saveAPILog("venueInterfaceProcess", "processVenueInterfaceJob in Exception Block", "Timecards not imported because of Exceptions : "  + ExceptionUtils.getStackTrace(e), venueInterfaceBatchDto.getUserId());
			payrollInput.setException(ExceptionUtils.getStackTrace(e));
			payrollInput.setIsErrored(1);
			payrollInputDao.saveOrUpdatePayrollInput(payrollInput, CommonUtil.nullCheck(venueInterfaceBatchDto.getUpdateUser()));
			return "Timecards not imported because of Exceptions";
		}
	}
	
}
