package com.capspay.controller.eor;

import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.List;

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
		status = escapeHtml(status);
		batchType = escapeHtml(batchType);
		searchEndDate = escapeHtml(searchEndDate);
		searchStartDate = escapeHtml(searchStartDate);
		List<PreInvoiceAuditDto> preInvoiceAuditDtoList = preInvoiceAuditService.getPreInvoiceAuditList(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, loginUserId, searchStartDate, searchEndDate, startIndex, pageSize, batchType, status);
		int totalRecords = 0;
		if (preInvoiceAuditDtoList != null && !preInvoiceAuditDtoList.isEmpty()) {
				totalRecords = preInvoiceAuditDtoList.get(0).getTotalCount(); 			
		}
		ResponseList<List<PreInvoiceAuditDto>> response = new ResponseList<List<PreInvoiceAuditDto>>(preInvoiceAuditDtoList, totalRecords, true);
		return response;
	}
	
	@RequestMapping(value = "/preInvoiceAuditController/updateDueDateOfInvoiceGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Integer updateDueDateOfInvoiceGroup(String payDate, Integer updateUser, Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditController -> updateDueDateOfInvoiceGroup");
		payDate = escapeHtml(payDate);
		return preInvoiceAuditService.updateDueDateOfInvoiceGroup(payDate, updateUser, invoiceGroupId);
	}
	
	@RequestMapping(value = "/preInvoiceAuditController/unconsolidateInvoiceGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	PreInvoiceAuditDto unconsolidateInvoiceGroup(Long invoiceGroupId, Integer updateUser,Integer procedureReturnCode, String process, boolean isAdmin) throws Exception {
		logger.info("PreInvoiceAuditController -> unconsolidateInvoiceGroup");
		process = escapeHtml(process);
		return preInvoiceAuditService.unconsolidateInvoiceGroup(invoiceGroupId, updateUser, procedureReturnCode, process, isAdmin);
	}
	
	@RequestMapping(value = "/preInvoiceAuditController/getMessagesOrWarnings", method = RequestMethod.GET)
	@ResponseBody
	public List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditController -> getMessagesOrWarnings");
		return preInvoiceAuditService.getMessagesOrWarnings(invoiceGroupId);
	}
	@RequestMapping(value = "/preInvoiceAuditController/saveAutoFields", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	String saveAutoFields(@RequestParam("checkPrintDate") String checkPrintDate, @RequestParam("approvalStatus") String approvalStatus,  @RequestParam("invoiceGroups") String invoiceGroupIds, @RequestParam("userId") Integer userId, @RequestParam("isAutoMode") Boolean isAutoMode, @RequestBody PreInvoiceAuditDto invoiceGroupDto ) throws Exception {
		logger.info("preInvoiceAuditController -> saveAutoFields");
		invoiceGroupDto = encodeClass(PreInvoiceAuditDto.class, invoiceGroupDto);
		if (invoiceGroupIds == null && checkPrintDate == null && approvalStatus == null) {
			throw new Exception("Invoice group or Check Print Date or approval Status is required");
		}

		DateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
		Date chkPrintDate = null;
		if(checkPrintDate != null && checkPrintDate != "") {
		chkPrintDate = formatter.parse(checkPrintDate);
		this.validateDate(chkPrintDate);
		}
		preInvoiceAuditService.updateInvoiceGroup(invoiceGroupIds, chkPrintDate, approvalStatus, userId, isAutoMode);
		invoiceGroupDto = preInvoiceAuditService.finalizeInvoiceGroup(invoiceGroupDto.getClientId(), invoiceGroupDto.getInvoiceGroupId(), invoiceGroupDto.getEorId(), invoiceGroupDto.getUpdateUser(), invoiceGroupDto.getDate());
		return "Success";
	}
	private void validateDate(Date date) throws Exception {
		Date currentDate = new Date();
		currentDate = removeTime(currentDate);
		if(date.getTime() < currentDate.getTime()) {
			throw new Exception("Selected date could not be less than current date");
		}
	}
	public static Date removeTime(Date date) {    
        Calendar cal = Calendar.getInstance();  
        cal.setTime(date);  
        cal.set(Calendar.HOUR_OF_DAY, 0);  
        cal.set(Calendar.MINUTE, 0);  
        cal.set(Calendar.SECOND, 0);  
        cal.set(Calendar.MILLISECOND, 0);  
        return cal.getTime(); 
    }
	@RequestMapping(value = "/preInvoiceAuditController/getInvoiceNotes", method = RequestMethod.GET)
	@ResponseBody
	public List<NoteDto> getInvoiceNotes(Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditController -> getInvoiceNotes");
		return preInvoiceAuditService.getInvoiceNotes(invoiceGroupId);
	}
	
	public void setPreInvoiceAuditService(PreInvoiceAuditService preInvoiceAuditService) {
		this.preInvoiceAuditService = preInvoiceAuditService;
	}
}
