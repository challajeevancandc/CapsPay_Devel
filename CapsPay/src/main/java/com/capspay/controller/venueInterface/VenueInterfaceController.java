package com.capspay.controller.venueInterface;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.lang.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.client.ClientDto;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.venueInterface.VenueInterfaceAuditDto;
import com.capspay.dto.venueInterface.VenueInterfaceBatchDto;
import com.capspay.dto.venueInterface.VenueInterfaceEmployeeDto;
import com.capspay.dto.venueInterface.VenueInterfaceJobDto;
import com.capspay.dto.venueInterface.VenueInterfaceTimecardDto;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.client.ClientService;
import com.capspay.service.client.ProjectService;
import com.capspay.service.venueInterface.VenueInterfaceAuditService;
import com.capspay.service.venueInterface.VenueInterfaceBatchService;
import com.capspay.service.venueInterface.VenueInterfaceEmployeeService;
import com.capspay.service.venueInterface.VenueInterfaceEmployeeUtilService;
import com.capspay.service.venueInterface.VenueInterfaceTimecardService;
import com.capspay.service.venueInterface.VenueInterfaceUtilService;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.VenueInterfaceStatusEnum;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

@RestController
public class VenueInterfaceController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(VenueInterfaceController.class);

	public static enum ReturnStatus {
		SUCCESSFUL_SUBMISSION, FAIL_SUBMISSION;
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

	
	@SuppressWarnings("unused")
	@RequestMapping(value = "/venueInterfaceController/venueInterfaceProcess", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public String venueInterfaceProcess(@RequestBody String batchId) throws Exception {
		batchId=encodeClass(String.class,batchId);
		logger.info("venueInterfaceController -> venueInterfaceProcess "+batchId);
		VenueInterfaceAuditDto venueInterfaceAuditDto = null;
		VenueInterfaceBatchDto venueInterfaceBatchDto = null;
		ClientDto clientDto = null;
		ClientHeaderComboDto clientHeaderComboDto = null;
		ProjectHeaderComboDto projectHeaderComboDto = null;		
		ProjectDto projectDto = null;

		if (StringUtils.isBlank(batchId)) {
			return "Error - Batch Id is null";
		} 
		Long interfaceBatchId = new Long(batchId.trim());
		
		try {
			venueInterfaceBatchDto = VenueInterfaceBatchService.getVenueInterfaceBatch(interfaceBatchId);
			logger.info("getVenueInterfaceBatch : "+venueInterfaceBatchDto.getClientId() +" Batch Id : "+venueInterfaceBatchDto.getBatchId());
		} catch (Exception e) {
			venueInterfaceAuditDto = new VenueInterfaceAuditDto();
			venueInterfaceAuditDto.setStatus(ReturnStatus.FAIL_SUBMISSION.name());
			venueInterfaceAuditDto.setMessage("Venue Batch -" + interfaceBatchId + "- cannot be processed. Please check to make sure all parameters are correct.");
			return "Venue Batch -" + interfaceBatchId + "- cannot be processed. Please check to make sure all parameters are correct.";
		}
		
		if (venueInterfaceBatchDto == null) {
			venueInterfaceAuditDto = new VenueInterfaceAuditDto();
			venueInterfaceAuditDto.setInterfaceBatchId(interfaceBatchId);
			venueInterfaceAuditDto.setStatus(VenueInterfaceStatusEnum.ERRORED.name());
			venueInterfaceAuditDto.setMessage("Batch " + interfaceBatchId + " is not in the database. Batch aborted.");
			venueInterfaceAuditService.saveOrUpdateVenueInterfaceAudit(venueInterfaceAuditDto);
		}
		
		//here delete code		
		venueInterfaceTimecardService.deleteTimecards(venueInterfaceBatchDto.getUpdateUser(), interfaceBatchId);
		
		venueInterfaceBatchDto.setBatchId(null);
		venueInterfaceBatchDto.setMessage(null);
		venueInterfaceBatchDto.setStatus(null);
		
		try {
			clientDto = new ClientDto();
			clientHeaderComboDto = clientService.getCurrentClientDetailByClientId(venueInterfaceBatchDto.getClientId(),venueInterfaceBatchDto.getUpdateUser()).get(0);
			logger.info("getCurrentClientDetailByClientId :"+ clientHeaderComboDto.getClientId()+" Batch Id : "+venueInterfaceBatchDto.getBatchId());
			BeanUtils.copyProperties(clientDto, clientHeaderComboDto);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
		
		try {
			projectDto = new ProjectDto();
			projectHeaderComboDto = projectService.getCurrentProjectDetailByProjectId(venueInterfaceBatchDto.getProjectId()).get(0);
			logger.info("getCurrentProjectDetailByProjectId :"+ projectHeaderComboDto.getClientId()+" Batch Id : "+venueInterfaceBatchDto.getBatchId());
			if(projectHeaderComboDto.getIsCFWTExempt() == null) {
				projectHeaderComboDto.setIsCFWTExempt(0);
			}
			if(projectHeaderComboDto.getIsZipReports() == null) {
				projectHeaderComboDto.setIsZipReports(0);
			}
			BeanUtils.copyProperties(projectDto, projectHeaderComboDto);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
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
			return "Employees for interface_batch " + venueInterfaceBatchDto.getInterfaceBatchId() + " cannot be processed. Please check to make sure all parameters are correct.";
		}
		
		if (viEmpList.size() > 0) {
			Map<VenueInterfaceEmployeeDto, String> invalidatedViEmpList = venueInterfaceEmployeeUtilService.validateEmployeeList(viEmpList);
			if (!invalidatedViEmpList.isEmpty()) {
				// Put together a list of invalid employees and the reason they were rejected
				StringBuffer reasons = new StringBuffer();
				reasons.append(invalidatedViEmpList.size()+ " Employees have been invalidated.");
				for (VenueInterfaceEmployeeDto empRow : invalidatedViEmpList.keySet()) {
					reasons.append(empRow.getSsn()).append(" ").append(empRow.getLastName()).append(",") .append(empRow.getFirstName()).append(" - ").append(invalidatedViEmpList.get(empRow));
				}
				venueInterfaceAuditDto = new VenueInterfaceAuditDto();
				venueInterfaceAuditDto.setInterfaceBatchId(interfaceBatchId);
				venueInterfaceAuditDto.setStatus(VenueInterfaceStatusEnum.ERRORED.name());
				venueInterfaceAuditDto.setMessage(reasons.toString());

				venueInterfaceAuditService.saveOrUpdateVenueInterfaceAudit(venueInterfaceAuditDto);
			}
		}
		
		//Retrieve and initially validate the timecards
		List<VenueInterfaceTimecardDto> venueInterfaceTimecardsList = null;
		try {
			venueInterfaceTimecardsList = venueInterfaceTimecardService.getVenueInterfaceTimecardListForBatch(interfaceBatchId);
			for (VenueInterfaceTimecardDto venueInterfaceTimecardDto : venueInterfaceTimecardsList) {
				if(CommonUtil.nullCheck(venueInterfaceTimecardDto.getCostCode())!=null) {
					venueInterfaceTimecardDto.setCostCode(venueInterfaceTimecardDto.getCostCode().toUpperCase());
				}
			}
		} catch (Exception e) {
			// This an exception not intentionally thrown!
			venueInterfaceAuditDto = new VenueInterfaceAuditDto();
			venueInterfaceAuditDto.setStatus(ReturnStatus.FAIL_SUBMISSION.name());
			venueInterfaceAuditDto.setMessage("Timecards for interfaceBatch " + venueInterfaceBatchDto.getInterfaceBatchId() + " cannot be processed. Please check to make sure all parameters are correct.");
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
			String successMessage = null;
			logger.info("Entering into processVenueInterfaceJob :"+ job.getClientRow().getClientId()+" Batch Id : "+job.getVenueBatch().getBatchId());
			timecardMessageList = venueInterfaceUtilService.processVenueInterfaceJob(job);
			
			successMessage = "Timecards Imported Successfully in batch # " + job.getVenueBatch().getBatchId();
			
			if (timecardMessageList != null && !timecardMessageList.isEmpty()) {
				timecardService.insertHtgMessages(timecardMessageList);
				for (TimeCardMessageDto timeCardMessageDto : timecardMessageList) {
					successMessage = successMessage.concat("\n" + timeCardMessageDto.getComputeMessage());
				}
			}
			return successMessage;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return "Timecards not imported because of Exceptions";
		}
		
	}
	
}
