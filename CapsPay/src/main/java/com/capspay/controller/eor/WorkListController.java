package com.capspay.controller.eor;

import com.capspay.dao.common.CommonDao;
import java.io.File;
import java.text.DecimalFormat;
import java.util.ArrayList;
import java.util.List;

import javax.servlet.http.HttpServletResponse;

import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.FileSystemResource;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.eor.BatchCoverSheetDto;
import com.capspay.dto.eor.WorkListDto;
import com.capspay.service.eor.WorkListService;
import com.capspay.utils.ExcelColumnDataTypeEnum;
import com.capspay.utils.ExcelExportService;
import com.capspay.utils.ExcelStyleTypeEnum;
import com.capspay.utils.ResponseList;
import com.capspay.utils.reports.ExcelColumnData;
import com.capspay.utils.reports.ExcelColumnHeader;
import com.capspay.utils.reports.ExcelRowData;
import com.fasterxml.jackson.core.type.TypeReference;

@RestController
public class WorkListController extends ErrorHandlingController {

    private static final Logger logger = LoggerFactory.getLogger(WorkListController.class);
    
    @Autowired
    WorkListService workListService;
    
    @Autowired
	ExcelExportService excelExportService;
	@Autowired
	private CommonDao commonDao;
    
    @RequestMapping(value = "/workListController/getWorkListDetails", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public ResponseList<WorkListDto> getWorkListDetails(Integer eorId, Integer clientId, Integer projectId, Long batchId, Integer clientTypeId,
			Integer projectTypeId, Integer officeId, Integer coordinatorUserId, String batchStatus, String fromDueDate, String toDueDate, Integer updatedBy, Integer clientParentId, String checkPrintDate,Integer isToIncludeAdditional) throws Exception {
		logger.info("WorkListController -> getWorkList");
		batchStatus = escapeHtml(batchStatus);
		fromDueDate = escapeHtml(fromDueDate);
		toDueDate = escapeHtml(toDueDate);
		List<WorkListDto> workListDto = new ArrayList<WorkListDto>();
		workListDto = this.workListService.getWorkListDetails(eorId, clientId, projectId, batchId, clientTypeId, projectTypeId, officeId, coordinatorUserId, batchStatus, fromDueDate, toDueDate, updatedBy, clientParentId, checkPrintDate,isToIncludeAdditional);
		WorkListDto worklist = new WorkListDto();
		worklist = workListDto.get(workListDto.size() - 1);
		workListDto.remove(workListDto.size() - 1);
		ResponseList<WorkListDto> response = new ResponseList<WorkListDto>(workListDto, worklist.getTotalBatches(), worklist, true);
		return response;
	}
    
    @RequestMapping(value = "/workListController/updateWorkListDetailsInBatch", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
	public List<WorkListDto> updateWorkListDetailsInBatch(@RequestBody List<WorkListDto> workListDto) throws Exception {
		logger.info("WorkListController -> updateWorkListDetailsInBatch");
		workListDto = encodeClassList(new TypeReference<List<WorkListDto>>() {}, workListDto);
		workListDto = this.workListService.updateWorkListDetailsInBatch(workListDto);
		return workListDto;
	}
    
    @RequestMapping(value = "/workListController/getWorkListExportExcel", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody FileSystemResource getWorkListExportExcel(Integer eorId, Integer clientId, Integer projectId, Long batchId, Integer clientTypeId,
			Integer projectTypeId, Integer officeId, Integer coordinatorUserId, String batchStatus, String fromDueDate, String toDueDate, Integer updatedBy, Integer clientParentId, String checkPrintDate,Integer isToIncludeAdditional, HttpServletResponse response) throws Exception {
		logger.info("WorkListController -> getWorkListExportExcel");
		toDueDate = escapeHtml(toDueDate);
		fromDueDate = escapeHtml(fromDueDate);
		batchStatus = escapeHtml(batchStatus);
		List<WorkListDto> workListDto = workListService.getWorkListDetails(eorId, clientId, projectId, batchId, clientTypeId, projectTypeId, officeId, coordinatorUserId, batchStatus, fromDueDate, toDueDate, updatedBy, clientParentId, checkPrintDate,isToIncludeAdditional);
		workListDto.remove(workListDto.size() - 1);
	    DecimalFormat df = new DecimalFormat("#.##");
	    
		if (workListDto != null && !workListDto.isEmpty()) {
			List<ExcelColumnHeader> columnHeaderList = new ArrayList<ExcelColumnHeader>();
			
			ExcelColumnHeader columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Office");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Batch Status");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Batch Arrival Time");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Batch");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Batch Description");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Batch Source");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Coordinator");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			if (isToIncludeAdditional != null && isToIncludeAdditional == 1) {
				columnHeader = new ExcelColumnHeader();
				columnHeader.setHeaderName("Additional Coordinator");
				columnHeader.setIsHidden(0);
				columnHeaderList.add(columnHeader);
			}

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Client Number");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Project");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Due Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Check Print Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Client Req Deposit Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Work Start Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("# of TC");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Notes");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Client");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Total Gross");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Last Updated By");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Masterfiled");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Masterfiled Updated By");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Checked/Keyed");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Checked/Keyed Updated By");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("QC/QA");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("QC/QA Updated By");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Audit Sent");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Audit Sent On");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Audit Sent Time");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Followed Up");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Followed Up On");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Client Approved");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Client Approved On");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Approval Status");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			List<ExcelRowData> rowList = new ArrayList<ExcelRowData>();
			
			// Create respective rows
			for (WorkListDto workList : workListDto) {
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getOfficeName());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getBatchStatus());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getBatchArrivalDate());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getBatchId().toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getBatchDescription());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getBatchSource());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getCoordinatorName());
				columnDataList.add(columnData);

				if (isToIncludeAdditional != null && isToIncludeAdditional == 1) {
					columnData = new ExcelColumnData();
					columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
					columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
					columnData.setColumnValue(workList.getAdditionalCoordinatorName());
					columnDataList.add(columnData);
				}

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getAmCustomerNum());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getProjectName());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getDueDate());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getCheckPrintDate());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getClientReqCheckDate());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getWorkStartDate());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.INTEGER);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(workList.getNumberOfTimecards().toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getNotes());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getClientName());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(df.format(workList.getBatchTotalGross()));
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getUserId());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getIsMasterfiled() == 1 ? "YES" : "NO");
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getMasterfiledUpdatedUser());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getIsKeyed() == 1 ? "YES" : "NO");
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getKeyedUpdatedUser());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getIsQCQA() == 1 ? "YES" : "NO");
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getQcqaUpdatedUser());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getIsAuditSent() == 1 ? "YES" : "NO");
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getAuditSent());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getAuditSentTime());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getIsFollowedUp() == 1 ? "YES" : "NO");
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getFollowedUp());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getIsClientApproved() == 1 ? "YES" : "NO");
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getClientApprovedOn());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(workList.getApprovalStatus());
				columnDataList.add(columnData);

				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
			}
			
			File excelFile = excelExportService.exportToExcel("WorkList_", "Work List", columnHeaderList, rowList, 1, response);
			return new FileSystemResource(excelFile);
		}
		throw new Exception ("Not able to generate file");
	}
    
    @RequestMapping(value = "/workListController/getProjectComboListByClientId", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ProjectHeaderComboDto> getProjectComboListByClientId(Integer clientId) throws Exception {
		logger.info("WorkListController -> getProjectComboListByClientId");
		List<ProjectHeaderComboDto> projectHeaderComboDtoList = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectHeaderComboDtoList = this.workListService.getProjectComboListByClientId(clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return projectHeaderComboDtoList;
	}
    
    @RequestMapping(value = "/workListController/getBatchCoverSheetDataByBatchId", method = RequestMethod.GET,headers = "Accept=application/json")
    @ResponseBody
	public List<BatchCoverSheetDto> getBatchCoverSheetDataByBatchId(Integer batchId, Integer updatedBy) throws Exception {
		logger.info("workListController -> getBatchCoverSheetDataByBatchId");
		List<BatchCoverSheetDto> batchCoverSheetList = workListService.getBatchCoverSheetDataByBatchId(batchId,updatedBy);
		return batchCoverSheetList;
	}

    @RequestMapping(value = "/workListController/updateBatchCoverSheetDetails", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
	public BatchCoverSheetDto updateBatchCoverSheet(@RequestBody BatchCoverSheetDto coverSheetDto) throws Exception {
		logger.info("WorkListController -> updateBatchCoverSheet");
		coverSheetDto = encodeClass(BatchCoverSheetDto.class, coverSheetDto);
		coverSheetDto = this.workListService.updateBatchCoverSheet(coverSheetDto);
		return coverSheetDto;
	}

	@GetMapping(value = "/workListController/isPayrollCoordinator", headers = "Accept=application/json")
	public String isPayrollCoordinator(@RequestParam Integer securityUserId) throws Exception {
		logger.info("WorkListController -> isPayrollCoordinator securityUserId: " + securityUserId);
		try {
			return workListService.isPayrollCoordinator(securityUserId);
		} catch (Exception e) {
			commonDao.saveAPILog("isPayrollCoordinator", "Exception", ExceptionUtils.getStackTrace(e), null);
			throw e;
		}

	}
    
	public void setWorkListService(WorkListService workListService) {
		this.workListService = workListService;
	}    
}