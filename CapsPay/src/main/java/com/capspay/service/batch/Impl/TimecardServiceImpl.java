package com.capspay.service.batch.Impl;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dao.projects.ProjectEmployeeDao;
import com.capspay.dto.batch.OccupationcodeComboDto;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.dto.batch.TimecardHeaderDetailsDto;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.reports.SubmitReportService;

@Service("timecardService")
@Transactional
public class TimecardServiceImpl extends TimecardReportServiceImpl implements TimecardService {
	
	private static final Logger logger = LoggerFactory.getLogger(TimecardServiceImpl.class);
	
	@Autowired
	TimecardDao timecardDao;

	@Autowired
	private SubmitReportService submitReportService;
	
	@Autowired
	private ProjectEmployeeDao projectEmployeeDao;
	
	@Autowired
	private ClientEmployeeDao clientEmployeeDao;
		
	@Override
	public List<TimecardDto> getTimecardsList(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser, Integer pageSize) throws Exception {
		logger.info("TimecardServiceImpl -> getTimecardsList");
		try {
			List<TimecardDto> tcList = new ArrayList<TimecardDto>();
			tcList = timecardDao.getTimecardsList(batchId, lastName, isShowFlagged, isShowErrored, isShowNotes, startIndex, sortColumn, sortOrder, isClientUser, pageSize);
			return tcList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public TimecardDto getTimecardHeaderDetails(Long batchId,  Integer isClientUser) throws Exception {
		logger.info("TimecardServiceImpl -> getTimecardHeaderDetails");
		try {
			TimecardDto timecardDto = new TimecardDto(); 
			TimecardHeaderDetailsDto timecardHeaderDetailsDto = new TimecardHeaderDetailsDto();
			// To get Batch Status
			timecardHeaderDetailsDto = timecardDao.getTimecardStatus(batchId, isClientUser);
			if (timecardHeaderDetailsDto != null) {
				timecardDto.setBatchId(batchId);
				timecardDto.setBatchStatus(timecardHeaderDetailsDto.getBatchStatus());
				timecardDto.setProcessStatus(timecardHeaderDetailsDto.getProcessStatus());
				timecardDto.setDueDate(timecardHeaderDetailsDto.getDueDate());
				timecardDto.setCreatedDate(timecardHeaderDetailsDto.getCreatedDate());
				timecardDto.setBatchType(timecardHeaderDetailsDto.getBatchType());
				timecardDto.setIsChecksPrinted(timecardHeaderDetailsDto.getIsChecksPrinted());
				if (timecardHeaderDetailsDto.getReportAuditId() != null) {
					timecardDto.setReportAuditId(timecardHeaderDetailsDto.getReportAuditId());
				}
				timecardDto.setOfficeId(timecardHeaderDetailsDto.getOfficeId());
				timecardDto.setOfficeInvoiceId(timecardHeaderDetailsDto.getOfficeInvoiceId());
				timecardDto.setIsEtcBatch(timecardHeaderDetailsDto.getIsEtcBatch());
				timecardDto.setIsReviewed(timecardHeaderDetailsDto.getIsReviewed());
				timecardDto.setInvoiceGroupId(timecardHeaderDetailsDto.getInvoiceGroupId());
				
			}
			// To get Batch totals
			timecardHeaderDetailsDto = timecardDao.getBatchTotals(batchId);
			if (timecardHeaderDetailsDto != null) {
				timecardDto.setTimecardCount(timecardHeaderDetailsDto.getTimecardCount());
				timecardDto.setBatchTotalGross(timecardHeaderDetailsDto.getBatchTotalGross());
				timecardDto.setBatchTotalEstimatedGross(timecardHeaderDetailsDto.getBatchTotalEstimatedGross());
			}
			
			 // to get Count of Flags and Errors
			timecardHeaderDetailsDto = timecardDao.getTimecardFlagsAndErrorCount(batchId);
			if (timecardHeaderDetailsDto != null) {
				timecardDto.setBatchFlaggedCount(timecardHeaderDetailsDto.getBatchFlaggedCount());
				timecardDto.setBatchErrorCount(timecardHeaderDetailsDto.getBatchErrorCount());
			}
			return timecardDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public TimecardDto updateBatch(Long batchId, Integer updateUser, String batchStatus, Integer isFlagged, Integer isErrored, Integer isContainTimecards, Integer isZeroGross, String action) throws Exception {
		logger.info("TimecardServiceImpl -> updateBatch");
		TimecardDto timecardDto = new TimecardDto();
		try {
			// Approve Batch
			if (action.equalsIgnoreCase("Approve")) {
				if (isErrored == 1) {
					timecardDto.setErrorMessage("Cannot approve batch - there are cards with errors ");
					timecardDto.setUpdateCount(-1);
				} else if (isZeroGross == 1) {
					timecardDto.setErrorMessage("Cannot approve batch - there are cards with zero gross ");
					timecardDto.setUpdateCount(-1);
				} else {
					this.timecardDao.approveBatch(batchId, updateUser);
				}
			}
			
			// Submit to CAPS (Received by CAPS)
			if (action.equalsIgnoreCase("SubmitToCaps")) {
				if (isErrored == 1) {
					timecardDto.setErrorMessage("Cannot submit batch - there are cards with errors ");
					timecardDto.setUpdateCount(-1);
				} else if (isZeroGross == 1) {
					timecardDto.setErrorMessage("Cannot submit batch - there are cards with zero gross ");
					timecardDto.setUpdateCount(-1);
				} else {
					this.timecardDao.approveBatch(batchId, updateUser);
				}
			}
			if (action.equalsIgnoreCase("reviewBatch")) {
				this.timecardDao.reviewBatch(batchId, updateUser);
			}
			
			//Reopen Approved Batch
			if (action.equalsIgnoreCase("ReOpen")) {
				this.timecardDao.reOpenBatch(batchId, updateUser);
			}
			
			return timecardDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public TimecardDto deleteTimecards(Integer updateUser, String timecardHeaderIds) throws Exception {
		logger.info("TimecardServiceImpl -> deleteTimecards");
		TimecardDto timecardDto = new TimecardDto();
		Integer isDeleted = 0;
		isDeleted = this.timecardDao.deleteTimecards(updateUser, timecardHeaderIds);
		if (isDeleted != null && isDeleted == 1) {
			timecardDto.setErrorMessage("deleted");
		} else {
			timecardDto.setErrorMessage("Cannot be deleted");
		}
		return timecardDto;
	}

	@Override
	public List<OccupationcodeComboDto> getOccupationCodeList(Integer projectEmployeeId) throws Exception {
		logger.info("TimecardServiceImpl -> getOccupationCodeList");
		return this.timecardDao.getOccupationCodeList(projectEmployeeId);
	}

	@Override
	public void saveOrUpdateProjectEmployeeDetails(Long batchId, Integer projectEmployeeId, Integer occupationId, Long timecardHeaderId, String checkMemo, Integer updateUser) throws Exception {
		logger.info("TimecardServiceImpl -> saveOrUpdateProjectEmployeeDetails");
		try {
			TimecardHeader timecardHeader = new TimecardHeader();
			timecardHeader.setBatchId(batchId);
			timecardHeader.setProjectEmployeeId(projectEmployeeId);
			timecardHeader.setOccupationId(occupationId);
			timecardHeader.setTimecardHeaderId(timecardHeaderId);
			timecardHeader.setCheckMemo(checkMemo);
			timecardHeader.setUpdateUser(updateUser);
			this.timecardDao.saveOrUpdateTimecardHeader(timecardHeader);
		} catch (Exception e) {
			e.printStackTrace();
		}
	}

	@Override
	public Map<String, String> generateTcReport(Map<String, String> parameters) throws Exception {
		logger.info("TimecardServiceImpl -> generateTcReport");
		try {
			ReportComboDto report = new ReportComboDto();
			report.setReportName((String) parameters.get("reportName"));
			report.setFileName(report.getReportName());
			report.setIsTcReport(1);
			report.setIsCrystal(0);
			report.setIsKodakReport(0);
//			Long batchId = (Long) parameters.get("batch_key");
//			Long timecardHeaderId =  (Long) parameters.get("header_key");
			return buildJasperReport(report, parameters);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public TimecardDto matchEorEmployeeToTimecard(Long timecardHeaderId, Integer newEorEmployeeID, Integer updateUser) {
		logger.info("TimecardServiceImpl -> matchEorEmployeeToTimecard");
		TimecardDto timecardDto = null;
		try {
			TimecardHeader timecardHeader = timecardDao.getTimecardHeaderById(timecardHeaderId);
			Integer oldProjectEmployeeId = timecardHeader.getProjectEmployeeId();
			Integer oldEorEmployeeId = timecardHeader.getEorEmployeeId();
			Integer projectId = null;
			Integer clientId = null;
			Integer newProjectEmployeeId = null;
			Integer oldClientEmployeeId = null;
			Integer newClientEmployeeId = null;
			ProjectEmployeeDto oldProjectEmployee = null;
			ProjectEmployeeDto newProjectEmployee = null;
			ClientEmployeeDto newClientEmployee = null;
			if (newEorEmployeeID != null && !oldEorEmployeeId.equals(newEorEmployeeID)) {
				oldProjectEmployee = projectEmployeeDao.getProjectEmployeeById(oldProjectEmployeeId);
				oldClientEmployeeId = oldProjectEmployee.getClientEmployeeId();
				projectId = oldProjectEmployee.getProjectId();
				clientId = oldProjectEmployee.getClientId();
				newProjectEmployee = projectEmployeeDao.getProjectEmployeeByProjectIdAndEorEmployeeId(projectId, newEorEmployeeID);
				if(newProjectEmployee != null) {
					newProjectEmployeeId = newProjectEmployee.getProjectEmployeeId();
					newClientEmployeeId = newProjectEmployee.getClientEmployeeId();				
				} else {
					newClientEmployee = clientEmployeeDao.getClientEmployeeByClientIdAndEorEmployeeId(clientId, newEorEmployeeID);
					if(newClientEmployee != null) {
						newClientEmployeeId = newClientEmployee.getClientEmployeeId();
						//Create Project Employee
					} else {
						//Create Client Employee
						//Create Project Employee
					}
				}
				timecardHeader.setProjectEmployeeId(newProjectEmployeeId);
				timecardDao.saveOrUpdateTimecardHeader(timecardHeader);	
				String projectEmployeeBatches = projectEmployeeDao.checkEmployeeInUse(oldProjectEmployeeId);
				if(projectEmployeeBatches.trim().isEmpty()){
					projectEmployeeDao.deleteEmProjectEmployeeByPrimaryKey(oldProjectEmployeeId, updateUser);
					if(!clientEmployeeDao.checkClientEmployeeInUse(oldClientEmployeeId)) {
						clientEmployeeDao.deleteClientEmployeeById(oldClientEmployeeId);
					}
				}
			}
		} catch (Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
			throw e;
		}
		return timecardDto;
	}
}
