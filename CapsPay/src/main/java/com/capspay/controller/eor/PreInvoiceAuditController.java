package com.capspay.controller.eor;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.utils.ResponseList;

@RestController
public class PreInvoiceAuditController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(PreInvoiceAuditController.class);
	
	@Autowired
	PreInvoiceAuditService preInvoiceAuditService; 
	
	@RequestMapping(value = "/preInvoiceAuditController/getPreInvoiceAuditList", method = RequestMethod.GET)
	@ResponseBody
	public ResponseList<List<PreInvoiceAuditDto>>  getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer startIndex, Integer pageSize, String batchType, String status) throws Exception {
		logger.info("PreInvoiceAuditController -> getPreInvoiceAuditList");
		List<PreInvoiceAuditDto> preInvoiceAuditDtoList = preInvoiceAuditService.getPreInvoiceAuditList(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, loginUserId, searchStartDate, searchEndDate, startIndex, pageSize, batchType, status);
		Integer totalRecords = this.preInvoiceAuditService.getPreInvoiceAuditListCount(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, loginUserId, searchStartDate, searchEndDate, startIndex, pageSize, batchType, status);
		ResponseList<List<PreInvoiceAuditDto>> response = new ResponseList<List<PreInvoiceAuditDto>>(preInvoiceAuditDtoList, totalRecords, true);
		return response;
	}
	
	@RequestMapping(value = "/preInvoiceAuditController/updateDueDateOfInvoiceGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Integer updateDueDateOfInvoiceGroup(String payDate, Integer updateUser, Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditController -> updateDueDateOfInvoiceGroup");
		return preInvoiceAuditService.updateDueDateOfInvoiceGroup(payDate, updateUser, invoiceGroupId);
	}
	
	@RequestMapping(value = "/preInvoiceAuditController/unconsolidateInvoiceGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	PreInvoiceAuditDto unconsolidateInvoiceGroup(Long invoiceGroupId, Integer updateUser,Integer procedureReturnCode, String process) throws Exception {
		logger.info("PreInvoiceAuditController -> unconsolidateInvoiceGroup");
		return preInvoiceAuditService.unconsolidateInvoiceGroup(invoiceGroupId, updateUser, procedureReturnCode, process);
	}
	
	@RequestMapping(value = "/preInvoiceAuditController/getMessagesOrWarnings", method = RequestMethod.GET)
	@ResponseBody
	public List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditController -> getMessagesOrWarnings");
		return preInvoiceAuditService.getMessagesOrWarnings(invoiceGroupId);
	}
	
	@RequestMapping(value = "/preInvoiceAuditController/getInvoiceNotes", method = RequestMethod.GET)
	@ResponseBody
	public List<NoteDto> getInvoiceNotes(Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditController -> getInvoiceNotes");
		return preInvoiceAuditService.getInvoiceNotes(invoiceGroupId);
	}
	
	@RequestMapping(value = "/preInvoiceAuditController/rerunInvoiceGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public PreInvoiceAuditDto rerunInvoiceGroup(@RequestBody PreInvoiceAuditDto invoiceGroupDto) throws Exception {
		
		invoiceGroupDto = preInvoiceAuditService.performRerunGtnProcess(invoiceGroupDto.getClientId(), invoiceGroupDto.getInvoiceGroupId(), invoiceGroupDto.getEorId(), invoiceGroupDto.getUpdateUser(), invoiceGroupDto.getDate());
		return invoiceGroupDto;
	}
	
	@RequestMapping(value = "/preInvoiceAuditController/performPreInvoice", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public PreInvoiceAuditDto performPreInvoice(Long batchId, Integer updateUser) throws Exception {
		preInvoiceAuditService.updateTimecardGrossDefaults(batchId); 
		return preInvoiceAuditService.performGtnProcess(batchId, updateUser);
	}
	
	@RequestMapping(value = "/preInvoiceAuditController/performConsolidateGtnProcess", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	PreInvoiceAuditDto performConsolidateGtnProcess(String batchIds, String invoiceDate, Integer isOneInvoicePerBatch, Integer updateUser) throws Exception {
		logger.info("PreInvoiceAuditController -> performConsolidateGtnProcess");
		PreInvoiceAuditDto preInvoiceDto = new PreInvoiceAuditDto();
		preInvoiceDto = preInvoiceAuditService.performConsolidateGtnProcess(batchIds, invoiceDate, isOneInvoicePerBatch, updateUser);
		preInvoiceDto.setBatchList(batchIds);
		return preInvoiceDto;
	}
	
	@RequestMapping(value = "/preInvoiceAuditController/finalizeInvoiceGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	PreInvoiceAuditDto finalizeInvoiceGroup(@RequestBody PreInvoiceAuditDto invoiceGroupDto) throws Exception {
		logger.info("PreInvoiceAuditController -> finalizeInvoiceGroup");
		invoiceGroupDto = preInvoiceAuditService.finalizeInvoiceGroup(invoiceGroupDto.getClientId(), invoiceGroupDto.getInvoiceGroupId(), invoiceGroupDto.getEorId(), invoiceGroupDto.getUpdateUser(), invoiceGroupDto.getDate());
		return invoiceGroupDto;
	}
	
	public void setPreInvoiceAuditService(PreInvoiceAuditService preInvoiceAuditService) {
		this.preInvoiceAuditService = preInvoiceAuditService;
	}
}
