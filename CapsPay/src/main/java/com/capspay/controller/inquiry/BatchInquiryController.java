package com.capspay.controller.inquiry;

import java.io.File;
import java.util.ArrayList;
import java.util.List;

import javax.servlet.http.HttpServletResponse;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.FileSystemResource;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.inquiry.BatchInquiryDto;
import com.capspay.service.inquiry.BatchInquiryService;
import com.capspay.utils.ExcelColumnDataTypeEnum;
import com.capspay.utils.ExcelExportService;
import com.capspay.utils.ExcelStyleTypeEnum;
import com.capspay.utils.ResponseList;
import com.capspay.utils.reports.ExcelColumnData;
import com.capspay.utils.reports.ExcelColumnHeader;
import com.capspay.utils.reports.ExcelRowData;

import net.sf.jasperreports.components.headertoolbar.actions.EditColumnValuesAction;

@RestController
public class BatchInquiryController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(BatchInquiryController.class);

	@Autowired
	BatchInquiryService batchInquiryService;

	@Autowired
	ExcelExportService excelExportService;

	@RequestMapping(value = "/batchInquiryController/getBatchInquiryList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<BatchInquiryDto> getBatchInquiryList(Integer batchId, Integer clientId, Integer projectId, String batchStatus, String invoiceNumber, Integer officeId, Integer allInvoice, String invoiceDateFrom, String invoiceDateTo, Integer allDue, String dueDateFrom, String dueDateTo, Integer allTrans, String transactionDateFrom, String transactionDateTo, String sortColumn, String sortDirection, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("BatchInquiryController -> getBatchInquiryList");
		Integer total = 0;
		transactionDateFrom = escapeHtml(transactionDateFrom);
		transactionDateTo = escapeHtml(transactionDateTo);
		sortColumn = escapeHtml(sortColumn);
		sortDirection = escapeHtml(sortDirection);
		transactionDateTo = escapeHtml(transactionDateTo);
		transactionDateFrom = escapeHtml(transactionDateFrom);
		dueDateFrom = escapeHtml(dueDateFrom);
		dueDateTo = escapeHtml(dueDateTo);
		invoiceDateFrom = escapeHtml(invoiceDateFrom);
		invoiceDateTo = escapeHtml(invoiceDateTo);
		invoiceNumber = escapeHtml(invoiceNumber);
		batchStatus = escapeHtml(batchStatus);
		List<BatchInquiryDto> batchInquiryDtoList = batchInquiryService.getBatchInquiryList(batchId, clientId, projectId, batchStatus, invoiceNumber, officeId, allInvoice, invoiceDateFrom, invoiceDateTo, allDue, dueDateFrom, dueDateTo, allTrans, transactionDateFrom, transactionDateTo, sortColumn, sortDirection, startIndex, pageSize);
		BatchInquiryDto batchInquiryDto = new BatchInquiryDto();
		if (batchInquiryDtoList.size() > 0) {
			batchInquiryDto = batchInquiryDtoList.get(batchInquiryDtoList.size() - 1);
			batchInquiryDtoList.remove(batchInquiryDtoList.size() - 1);
		}
		total = batchInquiryDto.getOffsetRecordsCount();
		ResponseList<BatchInquiryDto> response = new ResponseList<BatchInquiryDto>(batchInquiryDtoList, total, batchInquiryDto, true);
		return response;
	}

	@RequestMapping(value = "/batchInquiryController/getProjectComboListByClientId", method = RequestMethod.GET)
	public @ResponseBody
	List<ProjectHeaderComboDto> getProjectComboListByClientId(Integer clientId) throws Exception {
		logger.info("BatchInquiryController -> getProjectComboListByClientId");
		List<ProjectHeaderComboDto> projectHeaderComboDtoList = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectHeaderComboDtoList = this.batchInquiryService.getProjectComboListByClientId(clientId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
		return projectHeaderComboDtoList;
	}

	@RequestMapping(value = "/batchInquiryController/getBatchInquiryListCsv", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody
	FileSystemResource getBatchInquiryListCsv(Integer batchId, Integer clientId, Integer projectId, String batchStatus, String invoiceNumber, Integer officeId, Integer allInvoice, String invoiceDateFrom, String invoiceDateTo, Integer allDue, String dueDateFrom, String dueDateTo, Integer allTrans, String transactionDateFrom, String transactionDateTo, String sortColumn, String sortDirection, Integer startIndex, Integer pageSize, HttpServletResponse response) throws Exception {
		logger.info("BatchInquiryController -> getBatchInquiryListCsv");

		
		sortColumn = escapeHtml(sortColumn);
		sortDirection = escapeHtml(sortDirection);
		transactionDateFrom = escapeHtml(transactionDateFrom);
		transactionDateTo = escapeHtml(transactionDateTo);
		dueDateFrom = escapeHtml(dueDateFrom);
		dueDateTo = escapeHtml(dueDateTo);
		invoiceDateFrom = escapeHtml(invoiceDateFrom);
		invoiceDateTo = escapeHtml(invoiceDateTo);
		invoiceNumber = escapeHtml(invoiceNumber);
		batchStatus = escapeHtml(batchStatus);
		List<BatchInquiryDto> batchInquiryDtoList = batchInquiryService.getBatchInquiryList(batchId, clientId, projectId, batchStatus, invoiceNumber, officeId, allInvoice, invoiceDateFrom, invoiceDateTo, allDue, dueDateFrom, dueDateTo, allTrans, transactionDateFrom, transactionDateTo, sortColumn, sortDirection, startIndex, pageSize);
		
		if (batchInquiryDtoList != null && !batchInquiryDtoList.isEmpty()) {
			batchInquiryDtoList.remove(batchInquiryDtoList.size() - 1);
			
			// Create column header
			List<ExcelColumnHeader> columnHeaderList = new ArrayList<ExcelColumnHeader>();
			
			ExcelColumnHeader columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Project");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Batch");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Batch Status");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Batch Created");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Invoice Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Due Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Customer Number");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Invoice Number");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("P/R Total");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Invoice total");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Amount Paid");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Client Name");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Job Product");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Signatory");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Taxable Wages");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Non-Taxable Wages");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Corporate Wages");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("First work Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Last Work Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			List<ExcelRowData> rowList = new ArrayList<ExcelRowData>();
			// Create respective rows
			for (BatchInquiryDto batchInquiryDto : batchInquiryDtoList) {
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getProjectName());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getBatchId() == null ? null : batchInquiryDto.getBatchId().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getBatchStatus());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getBatchCreatedDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getInvoiceDateFrom());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getDueDateFrom());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getCustomerNumber());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(batchInquiryDto.getInvoiceNumber());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(batchInquiryDto.getPrTotal() == null ? null : batchInquiryDto.getPrTotal().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getInvoiceTotal() == null ? null : batchInquiryDto.getInvoiceTotal().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(batchInquiryDto.getPayAmount() == null ? "0" : batchInquiryDto.getPayAmount());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getClientName());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getJobProduct());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getSignatory());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(batchInquiryDto.getTaxableWages());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(batchInquiryDto.getNonTaxableWages());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(batchInquiryDto.getCorporateWages());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getFirstWorkDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(batchInquiryDto.getLastWorkDate());
				columnDataList.add(columnData);
				
				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
			}
			
			File excelFile = excelExportService.exportToExcel("BatchInquiry_", "Batch Inquiry", columnHeaderList, rowList, 0, response);
			return new FileSystemResource(excelFile);
		}
		throw new Exception ("Not able to generate file");
	}

}
