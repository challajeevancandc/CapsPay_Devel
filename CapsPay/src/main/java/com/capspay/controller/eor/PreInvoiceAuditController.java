package com.capspay.controller.eor;

import java.io.File;
import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.List;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.capspay.service.reports.SubmitReportService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.FileSystemResource;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.setup.InvoiceDataVO;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.utils.ResponseList;
import com.fasterxml.jackson.core.type.TypeReference;

@RestController
public class PreInvoiceAuditController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(PreInvoiceAuditController.class);
	
	@Autowired
	PreInvoiceAuditService preInvoiceAuditService; 
	
	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;

	@Autowired
	SubmitReportService submitReportService;
	
	@RequestMapping(value = "/preInvoiceAuditController/getPreInvoiceAuditList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public ResponseList<List<PreInvoiceAuditDto>>  getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer showAutoMode, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer startIndex, Integer pageSize, String batchType, String status) throws Exception {
		logger.info("PreInvoiceAuditController -> getPreInvoiceAuditList");
		status = escapeHtml(status);
		batchType = escapeHtml(batchType);
		searchEndDate = escapeHtml(searchEndDate);
		searchStartDate = escapeHtml(searchStartDate);
		List<PreInvoiceAuditDto> preInvoiceAuditDtoList = preInvoiceAuditService.getPreInvoiceAuditList(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, showAutoMode, clientId, projectId, loginUserId, searchStartDate, searchEndDate, startIndex, pageSize, batchType, status);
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
		logger.info("PreInvoiceAuditController -> unconsolidateInvoiceGroup " + invoiceGroupId);
		process = escapeHtml(process);
		return preInvoiceAuditService.unconsolidateInvoiceGroup(invoiceGroupId, updateUser, procedureReturnCode, process, isAdmin);
	}
	
	@RequestMapping(value = "/preInvoiceAuditController/getMessagesOrWarnings", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditController -> getMessagesOrWarnings");
		return preInvoiceAuditService.getMessagesOrWarnings(invoiceGroupId);
	}
	
	@RequestMapping(value = "/preInvoiceAuditController/getInvoiceNotes", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<NoteDto> getInvoiceNotes(Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditController -> getInvoiceNotes");
		return preInvoiceAuditService.getInvoiceNotes(invoiceGroupId);
	}
	
	public void setPreInvoiceAuditService(PreInvoiceAuditService preInvoiceAuditService) {
		this.preInvoiceAuditService = preInvoiceAuditService;
	}
	
	
	@RequestMapping(value = "/preInvoiceAuditController/getOfficeId", method = RequestMethod.GET, headers = "Accept=application/json")
	@ResponseBody
	public Integer getOfficeId(String officeId, String eorId, String invoiceGroupId, HttpServletResponse response, HttpServletRequest request) throws Exception {
		officeId = escapeHtml(officeId);
		eorId = escapeHtml(eorId);
		Integer bankId = preInvoiceAuditDao.getBankIdForOfficeLoc(Integer.parseInt(officeId), Integer.parseInt(eorId), Long.parseLong(invoiceGroupId));
		return bankId;
	}
	
	@RequestMapping(value = "/preInvoiceAuditController/getInvoiceGroupFinalizeStatus", method = RequestMethod.GET, headers = "Accept=application/json")
	@ResponseBody
	public Integer getInvoiceGroupFinalizeStatus(String invoiceGroupId, HttpServletResponse response, HttpServletRequest request) throws Exception {
		Integer isFinalized = preInvoiceAuditDao.getInvoiceGroupFinalizeStatus(invoiceGroupId);
		return isFinalized; 
	}

	@RequestMapping(value = "/preInvoiceAuditController/getInvoiceGroupFinalizeStatusByBatchId", method = RequestMethod.GET, headers = "Accept=application/json")
	@ResponseBody
	public Integer getInvoiceGroupFinalizeStatusByBatchId(Long batchId) throws Exception {
		Integer isFinalized = preInvoiceAuditDao.getInvoiceGroupFinalizeStatusByBatchId(batchId);
		return isFinalized;
	}

	@RequestMapping(produces = "application/xls", value = "/preInvoiceAuditController/hotBudgetReport", method = RequestMethod.GET)
	@ResponseBody
	public FileSystemResource hotBudgetReport(Long batchId, Long invoiceGroupId,Long invoiceNumber, Integer isTcRequest, HttpServletResponse response) throws Exception {
		logger.info("preInvoiceAuditController -> hotBudgetReport");
		File report = submitReportService.hotBudgetReport(batchId,invoiceGroupId,invoiceNumber, isTcRequest, response);
		if(report == null) {
			return null;
		}
		FileSystemResource fileSystemResource = new FileSystemResource(report);
		response.setHeader("Content-Disposition", "attachment;filename=\"" + report.getName() + "\";");
		return fileSystemResource;
	}
}
