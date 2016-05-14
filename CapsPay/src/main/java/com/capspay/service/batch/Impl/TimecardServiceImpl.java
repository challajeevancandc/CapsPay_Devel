package com.capspay.service.batch.Impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Map;

import org.apache.commons.beanutils.BeanUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.projects.ProjectEmployeeDao;
import com.capspay.dto.batch.OccupationcodeComboDto;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.dto.batch.TimecardHeaderDetailsDto;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.service.timecard.HourTimecardService;

@Service("timecardService")
@Transactional
public class TimecardServiceImpl extends TimecardReportServiceImpl implements TimecardService {
	
	private static final Logger logger = LoggerFactory.getLogger(TimecardServiceImpl.class);
	
	@Autowired
	TimecardDao timecardDao;
	
	@Autowired
	private ProjectEmployeeDao projectEmployeeDao;
	
	@Autowired
	private ClientEmployeeDao clientEmployeeDao;
	
	@Autowired
	private CrewTimecardService crewTimecardService;
	
	@Autowired
	private HourTimecardService hourTimecardService;
	
	@Autowired
	private EorEmployeeDao eorEmployeeDao;
		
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
	public TimecardDto matchEorEmployeeToTimecard(int eorId, Long timecardHeaderId, Integer newEorEmployeeId, Integer updateUser) throws Exception {
		logger.info("TimecardServiceImpl -> matchEorEmployeeToTimecard");
		TimecardDto timecardDto = null;
		try {
			TimecardHeader timecardHeader = timecardDao.getTimecardHeaderById(timecardHeaderId);
			Integer oldProjectEmployeeId = timecardHeader.getProjectEmployeeId();
			Integer oldEorEmployeeId = timecardHeader.getEorEmployeeId();
			ProjectEmployeeDto oldProjectEmployeeDto = null;
			Integer oldClientEmployeeId = null;
			Integer projectId = null;
			Integer clientId = null;
			Integer newProjectEmployeeId = null;
			Integer newClientEmployeeId = null;
			ClientEmployeeDto newClientEmployeeDto = null;
			EorEmployeeDataDto newEorEmployeeDto = null;
			if (newEorEmployeeId != null && !oldEorEmployeeId.equals(newEorEmployeeId)) {
				oldProjectEmployeeDto = projectEmployeeDao.getProjectEmployeeById(oldProjectEmployeeId);
				oldClientEmployeeId = oldProjectEmployeeDto.getClientEmployeeId();
				projectId = oldProjectEmployeeDto.getProjectId();
				clientId = oldProjectEmployeeDto.getClientId();
				newClientEmployeeDto = clientEmployeeDao.getClientEmployeeByClientIdAndEorEmployeeId(clientId, newEorEmployeeId);
				if(newClientEmployeeDto == null) {
					newEorEmployeeDto = eorEmployeeDao.getEorEmployeeDataDetails(eorId, newEorEmployeeId).get(0);
					newClientEmployeeDto = new ClientEmployeeDto();
					newClientEmployeeDto.setAmEmployeeNumber(newEorEmployeeDto.getSsn());
					newClientEmployeeDto.setClientId(clientId);
					newClientEmployeeDto.setDeleted(0);
					newClientEmployeeDto.setEmail(newEorEmployeeDto.getEmail());
					newClientEmployeeDto.setEorEmployeeId(newEorEmployeeId);
					newClientEmployeeDto.setFirstName(newEorEmployeeDto.getFirstName());
					newClientEmployeeDto.setIsCorpInd(newEorEmployeeDto.getEorEmployeeCorporationId() != null ? 1 : 0);
					newClientEmployeeDto.setLastName(newEorEmployeeDto.getLastName());
					newClientEmployeeDto.setSsn(newEorEmployeeDto.getSsn());
					newClientEmployeeDto.setSutaState(newEorEmployeeDto.getW4FederalSuiState());
					newClientEmployeeDto.setUpdateCount(0);
					newClientEmployeeDto.setUpdateDatetime(new Date());
					newClientEmployeeDto.setUpdateUser(updateUser);
					newClientEmployeeDto.setUserId(updateUser.toString());
					ClientEmployee newClientEmployee = new ClientEmployee();
					BeanUtils.copyProperties(newClientEmployee, newEorEmployeeDto);
					newClientEmployee = clientEmployeeDao.saveOrUpdateClientEmployee(newClientEmployee);
					newClientEmployeeId = newClientEmployee.getClientEmployeeId();
					newClientEmployeeDto.setClientEmployeeId(newClientEmployeeId);
				}
				newProjectEmployeeId = createProjectEmployeeBasedOnClientEmployeeId(timecardHeader, newEorEmployeeDto, newClientEmployeeDto);
				checkAndRemoveUnusedClientAndProjectEmployee(updateUser, oldProjectEmployeeId, oldClientEmployeeId);
			}
		} catch (Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
			throw e;
		}
		return timecardDto;
	}

	public void checkAndRemoveUnusedClientAndProjectEmployee(Integer updateUser, Integer oldProjectEmployeeId, Integer oldClientEmployeeId) {
		String projectEmployeeBatches = projectEmployeeDao.checkEmployeeInUse(oldProjectEmployeeId);
		if(projectEmployeeBatches.trim().isEmpty()){
			projectEmployeeDao.deleteEmProjectEmployeeByPrimaryKey(oldProjectEmployeeId, updateUser);
			if(!clientEmployeeDao.checkClientEmployeeInUse(oldClientEmployeeId)) {
				clientEmployeeDao.deleteClientEmployeeById(oldClientEmployeeId);
			}
		}
	}

	private Integer createProjectEmployeeBasedOnClientEmployeeId(TimecardHeader timecardHeader, EorEmployeeDataDto eorEmployeeDto, ClientEmployeeDto clientEmployee) {
		int timecardType = timecardHeader.getTimecardTypeId();
		if(timecardType == 3) {
			try {
				CrewTimecardHeaderDto timecardHeaderDto = crewTimecardService.getCrewTimecardHeaderDetail(timecardHeader.getTimecardHeaderId(), "");
				timecardHeaderDto.setEmployeeId(clientEmployee.getClientEmployeeId());
				timecardHeaderDto.setLastName(clientEmployee.getLastName());
				timecardHeaderDto.setFirstName(clientEmployee.getFirstName());
				timecardHeaderDto.setSsn(clientEmployee.getSsn());
				timecardHeaderDto.setEorEmployeeId(clientEmployee.getEorEmployeeId());
				timecardHeaderDto.setEmployeeTypeName(eorEmployeeDto.getEmployeeType());
				timecardHeaderDto.setErrorMessage(null);
				timecardHeaderDto.setFullAddress(eorEmployeeDto.getpAddressLine1() + " " + eorEmployeeDto.getpAddressLine2() + " " + eorEmployeeDto.getpCity() + " " + eorEmployeeDto.getpState() + " " + eorEmployeeDto.getpZip());
				timecardHeaderDto.setProjectEmployeeId(0);
				timecardHeaderDto = crewTimecardService.saveOrUpdateCrewTimecard(timecardHeaderDto);
				return timecardHeaderDto.getProjectEmployeeId();
			} catch (Exception e) {
				e.printStackTrace();
			}
		} else if (timecardType == 5) {
			try {
				TimecardHeaderDto timecardHeaderDetail = hourTimecardService.getHourTimecardHeaderDetail(timecardHeader.getTimecardHeaderId(), false);
				HourTimecardDto hourTimecardHeaderDto = new HourTimecardDto();
				BeanUtils.copyProperties(hourTimecardHeaderDto, timecardHeaderDetail);
				hourTimecardHeaderDto.setClientEmployeeId(clientEmployee.getClientEmployeeId());
				hourTimecardHeaderDto.setLastName(clientEmployee.getLastName());
				hourTimecardHeaderDto.setFirstName(clientEmployee.getFirstName());
				hourTimecardHeaderDto.setSsn(clientEmployee.getSsn());
				hourTimecardHeaderDto.setEorEmployeeId(clientEmployee.getEorEmployeeId());
				hourTimecardHeaderDto.setEmployeeTypeName(eorEmployeeDto.getEmployeeType());
				hourTimecardHeaderDto.setFullAddress(eorEmployeeDto.getpAddressLine1() + " " + eorEmployeeDto.getpAddressLine2() + " " + eorEmployeeDto.getpCity() + " " + eorEmployeeDto.getpState() + " " + eorEmployeeDto.getpZip());
				hourTimecardHeaderDto.setProjectEmployeeId(null);
				hourTimecardHeaderDto = hourTimecardService.saveOrUpdateHourTimecard(hourTimecardHeaderDto);
				return hourTimecardHeaderDto.getProjectEmployeeId();
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
		return null;
	}
}
