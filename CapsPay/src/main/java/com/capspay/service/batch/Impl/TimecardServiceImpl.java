package com.capspay.service.batch.Impl;

import java.lang.reflect.InvocationTargetException;
import java.text.ParseException;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.apache.commons.beanutils.converters.DateConverter;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dao.common.NoteDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.ProjectEmployeeDao;
import com.capspay.dao.projects.ProjectLocationDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dto.batch.LookupEmployeeData;
import com.capspay.dto.batch.OccupationcodeComboDto;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.dto.batch.TimecardHeaderDetailsDto;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.combo.BatchComboDto;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.combo.SagTypeDto;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.OneDaySagHeaderDto;
import com.capspay.dto.timecard.ProjectEmployeeForTimecardDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.common.Note;
import com.capspay.model.projects.Batch;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.projects.ProjectEmployeeOccupation;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.service.timecard.OneDaySagTimecardService;
import com.capspay.utils.ApplicationConstants;

@Service("timecardService")
@Transactional
public class TimecardServiceImpl extends TimecardReportServiceImpl implements TimecardService {

	private static final Logger logger = LoggerFactory.getLogger(TimecardServiceImpl.class);

	@Autowired
	TimecardDao timecardDao;

	@Autowired
	HourTimecardDao hourTimecardDao;

	@Autowired
	private ProjectEmployeeDao projectEmployeeDao;

	@Autowired
	private ClientEmployeeDao clientEmployeeDao;

	@Autowired
	private CrewTimecardService crewTimecardService;

	@Autowired
	private HourTimecardService hourTimecardService;
	
	@Autowired
	private OneDaySagTimecardService oneDaySagTimecardService;

	@Autowired
	private EorEmployeeDao eorEmployeeDao;

	@Autowired
	private BatchDao batchDao;

	@Autowired
	private CrewTimecardDao crewTimecardDao;
	
	@Autowired
	NoteDao noteDao;
	
	@Autowired
	ProjectLocationDao projectLocationDao;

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
	public TimecardDto getTimecardHeaderDetails(Long batchId, Integer isClientUser) throws Exception {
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
				timecardDto.setBatchAdjustedFrom(timecardHeaderDetailsDto.getBatchAdjustedFrom());
				timecardDto.setBatchAdjustedTo(timecardHeaderDetailsDto.getBatchAdjustedTo());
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
	public TimecardDto updateBatch(Long batchId, Integer updateUser, String batchStatus, Integer isFlagged, Integer isErrored, Integer isContainTimecards, Integer isZeroGross, String action, String text) throws Exception {
		logger.info("TimecardServiceImpl -> updateBatch");
		TimecardDto timecardDto = new TimecardDto();
		Note note = new Note();
		Long isContainZeroGross;
		Integer isContainNullEorEmployee;
//		Long isFlaggedBatch;
//		Long isErroredBatch;
		
		try {
			Batch batch = getEntityById(Batch.class, batchId);
			// Approve Batch
			if (action.equalsIgnoreCase("Approve") || action.equalsIgnoreCase("approveF")) {
				//check timecards which have ZERO gross
				isContainZeroGross = timecardDao.isZeroGross(batchId);
				
				// check timecards/ Client employees that has eor Employee as null
				isContainNullEorEmployee = timecardDao.getTimecardsWithNullEorEmployee(batchId);
				
				if (isErrored == 1) {
					timecardDto.setErrorMessage("Cannot approve batch - there are cards with errors ");
					timecardDto.setUpdateCount(-1);
				} else if (isContainZeroGross != null && isContainZeroGross > 0) {
					timecardDto.setErrorMessage("Cannot approve batch - there are cards with zero gross ");
					timecardDto.setUpdateCount(-1);
				} else if (isContainNullEorEmployee != null && isContainNullEorEmployee > 0) {
					timecardDto.setErrorMessage("Cannot approve batch - there are cards with null Eor Employee. Please Match and try again");
				} else {
					timecardDao.approveBatch(batchId, updateUser);
				}
			} else if (action.equalsIgnoreCase("submit") || action.equalsIgnoreCase("submitF") || action.equalsIgnoreCase("submitC")) {
				// Submit to CAPS (Received by CAPS)
				timecardDao.submitBatch(batchId, updateUser);
				// TODO : send email

				/*
				 * if (isErrored == 1) { timecardDto.setErrorMessage(
				 * "Cannot submit batch - there are cards with errors ");
				 * timecardDto.setUpdateCount(-1); } else if (isZeroGross == 1)
				 * { timecardDto.setErrorMessage(
				 * "Cannot submit batch - there are cards with zero gross ");
				 * timecardDto.setUpdateCount(-1); } else {
				 * this.timecardDao.submitBatch(batchId, updateUser); }
				 */
			} else if (action.equalsIgnoreCase("reviewBatch")) {
				timecardDao.reviewBatch(batchId, updateUser);
			} else if (action.equalsIgnoreCase("ReOpen")) {
				// Reopen Approved Batch
				timecardDao.reOpenBatch(batchId, updateUser);
			} else if (action.equalsIgnoreCase("reject")) {
				if (batch.getIsEtcBatch() == 1) {
					timecardDao.rejectEtcBatch(batchId, updateUser);
					timecardDto.setBatchStatus("Submitted");
				} else {
					timecardDao.rejectBatch(batchId, updateUser);
					timecardDto.setBatchStatus("Open");
				}
				note.setDeleted(0);
				note.setNote(text);
				note.setParentTable("BAT");
				note.setUpdateCount(0);
				note.setUpdateUser(updateUser);
				note.setUpdateDatetime(new Date());
				note.setParentKey(batchId);
				note.setIsShowOnInvoice(0);
				noteDao.saveOrUpdateNote(note);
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
			/*TimecardHeader timecardHeader = new TimecardHeader();
			timecardHeader.setBatchId(batchId);
			timecardHeader.setProjectEmployeeId(projectEmployeeId);
			timecardHeader.setOccupationId(occupationId);
			timecardHeader.setTimecardHeaderId(timecardHeaderId);
			timecardHeader.setCheckMemo(checkMemo);
			timecardHeader.setUpdateUser(updateUser);
			timecardHeader.setUpdateDatetime(new Date());
			timecardHeader.setIsFlagged(0);*/ 
			timecardDao.updateTchOccupation(occupationId, updateUser, timecardHeaderId);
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
			// Long batchId = (Long) parameters.get("batch_key");
			// Long timecardHeaderId = (Long) parameters.get("header_key");
			return buildJasperReport(report, parameters);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	@Transactional(readOnly = true)
	public Map<String, String> auditReport(int batchId, int isOnlyFlagged) throws Exception {
		logger.info("TimecardServiceImpl -> auditReport");
		try {
			Map<String, String> parameters = new HashMap<String, String>();
			ReportComboDto report = new ReportComboDto();
			report.setReportName("caps_batch_audit");
			report.setFileName(report.getReportName());
			parameters.put("batch_key", String.valueOf(batchId));
			parameters.put("only_flagged", String.valueOf(isOnlyFlagged));
			return buildJasperReport(report, parameters);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public TimecardDto matchEorEmployeeToTimecard(int eorId, Long timecardHeaderId, Integer newEorEmployeeId, Integer updateUser) throws Exception {
		logger.info("TimecardServiceImpl -> matchEorEmployeeToTimecard");
		TimecardDto timecardDto = new TimecardDto();
		try {
			TimecardHeaderDto timecardHeader = hourTimecardDao.getTimecardHeaderDetail(timecardHeaderId);
			Integer oldProjectEmployeeId = timecardHeader.getProjectEmployeeId();
			Integer oldEorEmployeeId = timecardHeader.getEorEmployeeId();
			ProjectEmployeeDto oldProjectEmployeeDto = null;
			Integer oldClientEmployeeId = null;
			Integer projectId = null;
			Integer clientId = null;
			//Integer newProjectEmployeeId = null;
			Integer newClientEmployeeId = null;
			ClientEmployeeDto newClientEmployeeDto = null;
			EorEmployeeDataDto newEorEmployeeDto = null;
			if (newEorEmployeeId != null && (oldEorEmployeeId == null || !oldEorEmployeeId.equals(newEorEmployeeId))) {
				oldProjectEmployeeDto = projectEmployeeDao.getProjectEmployeeById(oldProjectEmployeeId);
				oldClientEmployeeId = oldProjectEmployeeDto.getClientEmployeeId();
				projectId = oldProjectEmployeeDto.getProjectId();
				clientId = oldProjectEmployeeDto.getClientId();
				newEorEmployeeDto = eorEmployeeDao.getEorEmployeeDataDetails(eorId, newEorEmployeeId).get(0);
				newClientEmployeeDto = clientEmployeeDao.getClientEmployeeByClientIdAndEorEmployeeId(clientId, newEorEmployeeId);
				if (newClientEmployeeDto == null) {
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
					newClientEmployeeDto.setClientEmployeeId(null);
					ClientEmployee newClientEmployee = new ClientEmployee();
					BeanUtils.copyProperties(newClientEmployee, newClientEmployeeDto);
					newClientEmployee.setClientEmployeeId(null);
					newClientEmployee = clientEmployeeDao.saveOrUpdateClientEmployee(newClientEmployee);
					newClientEmployeeId = newClientEmployee.getClientEmployeeId();
					newClientEmployeeDto.setClientEmployeeId(newClientEmployeeId);
				}
				createProjectEmployeeBasedOnClientEmployeeId(timecardHeader, newEorEmployeeDto, newClientEmployeeDto, updateUser);
				checkAndRemoveUnusedClientAndProjectEmployee(updateUser, oldProjectEmployeeId, oldClientEmployeeId);
				DateConverter dateConverter = new DateConverter();
				dateConverter.setPattern("yyyy-MM-dd");
				BeanUtilsBean.getInstance().getConvertUtils().register(dateConverter, Date.class);
				BeanUtilsBean.getInstance().getConvertUtils().register(false, true, 0);
				BeanUtils.copyProperties(timecardDto, timecardHeader);
			}
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
			throw e;
		}
		return timecardDto;
	}

	public void checkAndRemoveUnusedClientAndProjectEmployee(Integer updateUser, Integer oldProjectEmployeeId, Integer oldClientEmployeeId) {
		String projectEmployeeBatches = projectEmployeeDao.checkEmployeeInUse(oldProjectEmployeeId);
		if (projectEmployeeBatches.trim().isEmpty()) {
			projectEmployeeDao.deleteEmProjectEmployeeByPrimaryKey(oldProjectEmployeeId, updateUser);
			if (!clientEmployeeDao.checkClientEmployeeInUse(oldClientEmployeeId)) {
				clientEmployeeDao.deleteClientEmployeeById(oldClientEmployeeId);
			}
		}
	}

	private void createProjectEmployeeBasedOnClientEmployeeId(TimecardHeaderDto timecardHeaderDto, EorEmployeeDataDto eorEmployeeDto, ClientEmployeeDto clientEmployee, int updateUser) {
		int timecardType = timecardHeaderDto.getTimecardTypeId();
		if (timecardType == 3) {
			try {
				CrewTimecardHeaderDto crewTimecardHeaderDto = crewTimecardService.getCrewTimecardHeaderDetail(timecardHeaderDto.getTimecardHeaderId(), "", false);
				crewTimecardHeaderDto.setEmployeeId(clientEmployee.getClientEmployeeId());
				crewTimecardHeaderDto.setLastName(clientEmployee.getLastName());
				crewTimecardHeaderDto.setFirstName(clientEmployee.getFirstName());
				crewTimecardHeaderDto.setSsn(clientEmployee.getSsn());
				crewTimecardHeaderDto.setEorEmployeeId(clientEmployee.getEorEmployeeId());
				crewTimecardHeaderDto.setEmployeeTypeName(eorEmployeeDto.getEmployeeType());
				crewTimecardHeaderDto.setErrorMessage(null);
				crewTimecardHeaderDto.setFullAddress(eorEmployeeDto.getpAddressLine1() + " " + eorEmployeeDto.getpAddressLine2() + " " + eorEmployeeDto.getpCity() + " " + eorEmployeeDto.getpState() + " " + eorEmployeeDto.getpZip());
				crewTimecardHeaderDto.setProjectEmployeeId(0);
				verifyAndCreateProjectEmployeeForCrew(crewTimecardHeaderDto);
				timecardDao.updateTimecardHeaderProjectEmployeeId(crewTimecardHeaderDto.getTimecardHeaderId(), crewTimecardHeaderDto.getProjectEmployeeId(), eorEmployeeDto.getEorEmployeeId(), updateUser);
				BeanUtils.copyProperties(timecardHeaderDto, crewTimecardHeaderDto);
			} catch (Exception e) {
				e.printStackTrace();
			}
		} else if (timecardType == 5) {
			try {
				TimecardHeaderDto timecardHeaderDetail = hourTimecardService.getHourTimecardHeaderDetail(timecardHeaderDto.getTimecardHeaderId(), false);
				HourTimecardDto hourTimecardHeaderDto = new HourTimecardDto();
				BeanUtilsBean.getInstance().getConvertUtils().register(false, true, 0);
				BeanUtils.copyProperties(hourTimecardHeaderDto, timecardHeaderDetail);
				hourTimecardHeaderDto.setClientEmployeeId(clientEmployee.getClientEmployeeId());
				hourTimecardHeaderDto.setLastName(clientEmployee.getLastName());
				hourTimecardHeaderDto.setFirstName(clientEmployee.getFirstName());
				hourTimecardHeaderDto.setSsn(clientEmployee.getSsn());
				hourTimecardHeaderDto.setEorEmployeeId(clientEmployee.getEorEmployeeId());
				hourTimecardHeaderDto.setEmployeeTypeName(eorEmployeeDto.getEmployeeType());
				hourTimecardHeaderDto.setFullAddress(eorEmployeeDto.getpAddressLine1() + " " + eorEmployeeDto.getpAddressLine2() + " " + eorEmployeeDto.getpCity() + " " + eorEmployeeDto.getpState() + " " + eorEmployeeDto.getpZip());
				hourTimecardHeaderDto.setProjectEmployeeId(null);
				verifyAndCreateProjectEmployeeForHour(hourTimecardHeaderDto);
				timecardDao.updateTimecardHeaderProjectEmployeeId(hourTimecardHeaderDto.getTimecardHeaderId(), hourTimecardHeaderDto.getProjectEmployeeId(), eorEmployeeDto.getEorEmployeeId(), updateUser);
				BeanUtils.copyProperties(timecardHeaderDto, hourTimecardHeaderDto);
			} catch (Exception e) {
				e.printStackTrace();
			}
		} else if (timecardType == 1) {
			try {
				OneDaySagHeaderDto oneDaySagHeaderDto = oneDaySagTimecardService.getTimecardHeaderDetail(timecardHeaderDto.getTimecardHeaderId(), "");
				oneDaySagHeaderDto.setEmployeeId(clientEmployee.getClientEmployeeId());
				oneDaySagHeaderDto.setLastName(clientEmployee.getLastName());
				oneDaySagHeaderDto.setFirstName(clientEmployee.getFirstName());
				oneDaySagHeaderDto.setSsn(clientEmployee.getSsn());
				oneDaySagHeaderDto.setEorEmployeeId(clientEmployee.getEorEmployeeId());
				oneDaySagHeaderDto.setProjectEmployeeId(null);
				verifyAndCreateProjectEmployeeForOneDaySag(oneDaySagHeaderDto);
				timecardDao.updateTimecardHeaderProjectEmployeeId(oneDaySagHeaderDto.getTimecardHeaderId(), oneDaySagHeaderDto.getProjectEmployeeId(), eorEmployeeDto.getEorEmployeeId(), updateUser);
				BeanUtilsBean.getInstance().getConvertUtils().register(false, true, 0);
				BeanUtils.copyProperties(timecardHeaderDto, oneDaySagHeaderDto);
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
	}

	private void verifyAndCreateProjectEmployeeForOneDaySag(OneDaySagHeaderDto oneDaySagHeaderDto) {
		ProjectEmployee projectEmployee = new ProjectEmployee();
		ProjectEmployeeOccupation projectEmployeeOccupation = new ProjectEmployeeOccupation();
		ProjectEmployeeOccupationDto projectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
		ProjectEmployeeForTimecardDto projectEmployeeForTimecardDto = null;
		try {
			projectEmployeeForTimecardDto = hourTimecardDao.getExistingProjectEmployee(oneDaySagHeaderDto.getEmployeeId(), oneDaySagHeaderDto.getContractId(), oneDaySagHeaderDto.getContractUnionId(), oneDaySagHeaderDto.getContractUnionScheduleId(), oneDaySagHeaderDto.getProjectId());
			if (projectEmployeeForTimecardDto == null) {
				// Create Em Project Employee
				projectEmployee.setIsActive(1);
				oneDaySagHeaderDto.setProjectEmployeeId(null);
				BeanUtils.copyProperties(projectEmployee, oneDaySagHeaderDto);
				projectEmployee.setDeleted(0);
				projectEmployee.setUpdateDatetime(new Date());
				projectEmployee.setClientEmployeeId(oneDaySagHeaderDto.getEmployeeId());
				projectEmployee.setDepartmentId(projectEmployee.getDepartmentId() == null || projectEmployee.getDepartmentId() == 0 ? null : projectEmployee.getDepartmentId());
				projectEmployee = hourTimecardDao.saveOrUpdateProjectEmployee(projectEmployee);
				oneDaySagHeaderDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());

				// Create EmOccupation
				BeanUtils.copyProperties(projectEmployeeOccupation, oneDaySagHeaderDto);
				projectEmployeeOccupation.setOccupationId(null);
				projectEmployeeOccupation.setRateUnits(oneDaySagHeaderDto.getRateUnit());
				projectEmployeeOccupation.setPayRate(oneDaySagHeaderDto.getPayRate());
				projectEmployeeOccupation.setHourlyPayRate(oneDaySagHeaderDto.getHourlyPayRate());
				projectEmployeeOccupation.setEffectiveDate(oneDaySagHeaderDto.getStartOfWeek());
				projectEmployeeOccupation.setUpdateDatetime(new Date());
				projectEmployeeOccupation.setDeleted(0);
				projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
				oneDaySagHeaderDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
				oneDaySagHeaderDto.setOccupationId(projectEmployeeOccupation.getOccupationId());
				oneDaySagHeaderDto.setHourlyPayRate(projectEmployeeOccupation.getHourlyPayRate());
			} else if (projectEmployeeForTimecardDto.getProjectEmployeeId() != null) {

				oneDaySagHeaderDto.setProjectEmployeeId(projectEmployeeForTimecardDto.getProjectEmployeeId());
				projectEmployeeOccupationDto = hourTimecardDao.getOccupationDetail(projectEmployeeForTimecardDto.getProjectEmployeeId(), oneDaySagHeaderDto.getContractUnionScheduleOccupationId());

				if (projectEmployeeOccupationDto != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0) {
					oneDaySagHeaderDto.setContractUnionScheduleOccupationId(projectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
					oneDaySagHeaderDto.setHourlyPayRate(projectEmployeeOccupationDto.getHourlyPayRate());
					oneDaySagHeaderDto.setOccupationId(projectEmployeeOccupationDto.getOccupationId());
					oneDaySagHeaderDto.setPayRate(projectEmployeeOccupation.getPayRate());
				} else {
					// Create EmOccupation
					oneDaySagHeaderDto.setOccupationId(null);
					BeanUtils.copyProperties(projectEmployeeOccupation, oneDaySagHeaderDto);
					if (projectEmployeeOccupation.getOccupationId() == null || projectEmployeeOccupation.getOccupationId() < 1) {
						projectEmployeeOccupation.setOccupationId(null);
						projectEmployeeOccupation.setUpdateCount(0);
					} else {
						projectEmployeeOccupation.setUpdateCount(oneDaySagHeaderDto.getUpdateCount() + 1);
					}
					projectEmployeeOccupation.setUpdateDatetime(new Date());
					projectEmployeeOccupation.setRateUnits(oneDaySagHeaderDto.getRateUnit());
					projectEmployeeOccupation.setPayRate(oneDaySagHeaderDto.getPayRate());
					projectEmployeeOccupation.setHourlyPayRate(oneDaySagHeaderDto.getHourlyPayRate());
					projectEmployeeOccupation.setEffectiveDate(oneDaySagHeaderDto.getStartOfWeek());
					projectEmployeeOccupation.setDeleted(0);

					projectEmployeeOccupation.setUpdateDatetime(new Date());
					projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
					oneDaySagHeaderDto.setOccupationId(projectEmployeeOccupation.getOccupationId());
					oneDaySagHeaderDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
					oneDaySagHeaderDto.setHourlyPayRate(projectEmployeeOccupation.getHourlyPayRate());
				}
			}
		} catch (IllegalAccessException e) {
			e.printStackTrace();
		} catch (InvocationTargetException e) {
			e.printStackTrace();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}

	private void verifyAndCreateProjectEmployeeForCrew(CrewTimecardHeaderDto crewTimecardDto) {

		try {
			ProjectEmployeeForTimecardDto projectEmployeeForTimecardDto = new ProjectEmployeeForTimecardDto();

			ProjectEmployee projectEmployee = new ProjectEmployee();
			ProjectEmployeeOccupation projectEmployeeOccupation = new ProjectEmployeeOccupation();

			projectEmployeeForTimecardDto = hourTimecardDao.getExistingProjectEmployee(crewTimecardDto.getEmployeeId(), crewTimecardDto.getContractId(), crewTimecardDto.getContractUnionId(), crewTimecardDto.getScheduleId(), crewTimecardDto.getProjectId());

			if (projectEmployeeForTimecardDto == null) {

				// No project employee for this project, contract and schedule.
				// Then
				// create project employee and occupation
				// Create EmProjectEmployee
				projectEmployee.setIsActive(1);
				crewTimecardDto.setProjectEmployeeId(0);
				BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
				BeanUtils.copyProperties(projectEmployee, crewTimecardDto);
				projectEmployee.setDeleted(0);
				projectEmployee.setClientEmployeeId(crewTimecardDto.getEmployeeId());
				projectEmployee.setContractUnionScheduleId(crewTimecardDto.getScheduleId());

				if (crewTimecardDto.getHireLocationId() == null || crewTimecardDto.getHireLocationId() == 0) {
					projectEmployee.setHireLocationId(null);
				}
				projectEmployee.setDepartmentId(projectEmployee.getDepartmentId() == null || projectEmployee.getDepartmentId() == 0 ? null : projectEmployee.getDepartmentId());
				projectEmployee = hourTimecardDao.saveOrUpdateProjectEmployee(projectEmployee);
				crewTimecardDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());

				// Create EmOccupation
				BeanUtils.copyProperties(projectEmployeeOccupation, crewTimecardDto);
				projectEmployeeOccupation.setOccupationId(null);
				projectEmployeeOccupation.setRateUnits(crewTimecardDto.getRateUnit());
				projectEmployeeOccupation.setPayRate(crewTimecardDto.getPayRate());
				projectEmployeeOccupation.setHourlyPayRate(crewTimecardDto.getHourlyPayRate());
				projectEmployeeOccupation.setEffectiveDate(crewTimecardDto.getStartOfWeek());
				projectEmployeeOccupation.setProjectEmployeeId(crewTimecardDto.getProjectEmployeeId());
				projectEmployeeOccupation.setContractUnionScheduleOccupationId(crewTimecardDto.getContractUnionScheduleOccupationId());
				projectEmployeeOccupation.setDeleted(0);

				projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);

				crewTimecardDto.setOccupationId(projectEmployeeOccupation.getOccupationId());

			} else if (projectEmployeeForTimecardDto.getProjectEmployeeId() != null) {

				// Project employee exists, check for occupation

				crewTimecardDto.setProjectEmployeeId(projectEmployeeForTimecardDto.getProjectEmployeeId());

				ProjectEmployeeOccupationDto projectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
				// Check for existing project occupation
				projectEmployeeOccupationDto = hourTimecardDao.getOccupationDetail(projectEmployeeForTimecardDto.getProjectEmployeeId(), crewTimecardDto.getContractUnionScheduleOccupationId());

				if (projectEmployeeOccupationDto != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0) {
					crewTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
					crewTimecardDto.setHourlyPayRate(projectEmployeeOccupationDto.getHourlyPayRate());
					crewTimecardDto.setOccupationId(projectEmployeeOccupationDto.getOccupationId());
				} else {
					// Create EmOccupation
					BeanUtils.copyProperties(projectEmployeeOccupation, crewTimecardDto);
					if (projectEmployeeOccupation.getOccupationId() == null || projectEmployeeOccupation.getOccupationId() < 1) {
						projectEmployeeOccupation.setOccupationId(null);
						projectEmployeeOccupation.setUpdateCount(0);
					} else {
						projectEmployeeOccupation.setUpdateCount(crewTimecardDto.getUpdateCount() + 1);
					}
					projectEmployeeOccupation.setUpdateDatetime(new Date());
					projectEmployeeOccupation.setRateUnits(crewTimecardDto.getRateUnit());
					projectEmployeeOccupation.setPayRate(crewTimecardDto.getPayRate());
					projectEmployeeOccupation.setHourlyPayRate(crewTimecardDto.getHourlyPayRate());
					projectEmployeeOccupation.setEffectiveDate(crewTimecardDto.getStartOfWeek());
					projectEmployeeOccupation.setDeleted(0);
					projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
					crewTimecardDto.setOccupationId(projectEmployeeOccupation.getOccupationId());
					crewTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
					crewTimecardDto.setHourlyPayRate(projectEmployeeOccupation.getHourlyPayRate());
				}
			}
		} catch (IllegalAccessException e) {
			e.printStackTrace();
		} catch (InvocationTargetException e) {
			e.printStackTrace();
		} catch (Exception e) {
			e.printStackTrace();
		}

	}

	private void verifyAndCreateProjectEmployeeForHour(HourTimecardDto hourTimecardDto) {
		ProjectEmployeeForTimecardDto projectEmployeeForTimecardDto = hourTimecardDao.getExistingProjectEmployee(hourTimecardDto.getClientEmployeeId(), hourTimecardDto.getContractId(), hourTimecardDto.getContractUnionId(), hourTimecardDto.getContractUnionScheduleId(), hourTimecardDto.getProjectId());
		ProjectEmployee projectEmployee = new ProjectEmployee();
		ProjectEmployeeOccupation projectEmployeeOccupation = new ProjectEmployeeOccupation();
		ProjectEmployeeOccupationDto projectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
		try {
			if (projectEmployeeForTimecardDto == null) {
				// Create EmProjectEmployee
				projectEmployee.setIsActive(1);
				hourTimecardDto.setProjectEmployeeId(null);
				BeanUtils.copyProperties(projectEmployee, hourTimecardDto);
				projectEmployee.setDeleted(0);
				projectEmployee.setDepartmentId(projectEmployee.getDepartmentId() == null || projectEmployee.getDepartmentId() == 0 ? null : projectEmployee.getDepartmentId());
				projectEmployee = hourTimecardDao.saveOrUpdateProjectEmployee(projectEmployee);
				hourTimecardDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());

				// Create EmOccupation
				BeanUtils.copyProperties(projectEmployeeOccupation, hourTimecardDto);
				projectEmployeeOccupation.setOccupationId(null);
				projectEmployeeOccupation.setRateUnits(hourTimecardDto.getRateUnit());
				projectEmployeeOccupation.setPayRate(hourTimecardDto.getPayRate());
				projectEmployeeOccupation.setHourlyPayRate(hourTimecardDto.getHourlyPayRate());
				projectEmployeeOccupation.setEffectiveDate(hourTimecardDto.getWorkStartWeek());
				projectEmployeeOccupation.setDeleted(0);
				projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
				hourTimecardDto.setOccupationId(projectEmployeeOccupation.getOccupationId());
				hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
			} else {
				if (projectEmployeeForTimecardDto.getProjectEmployeeId() != null) {
					hourTimecardDto.setProjectEmployeeId(projectEmployeeForTimecardDto.getProjectEmployeeId());
					projectEmployeeOccupationDto = hourTimecardDao.getOccupationDetail(projectEmployeeForTimecardDto.getProjectEmployeeId(), hourTimecardDto.getHourTimecardGrossList().get(0).getContractUnionScheduleOccupationId());

					if (projectEmployeeOccupationDto != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0) {
						hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
						hourTimecardDto.setHourlyPayRate(projectEmployeeOccupationDto.getHourlyPayRate());
						hourTimecardDto.setOccupationId(projectEmployeeOccupationDto.getOccupationId());
					} else {
						// Create EmOccupation
						hourTimecardDto.setOccupationId(null);
						BeanUtils.copyProperties(projectEmployeeOccupation, hourTimecardDto);
						if (projectEmployeeOccupation.getOccupationId() == null || projectEmployeeOccupation.getOccupationId() < 1) {
							projectEmployeeOccupation.setOccupationId(null);
							projectEmployeeOccupation.setUpdateCount(0);
						} else {
							projectEmployeeOccupation.setUpdateCount(hourTimecardDto.getUpdateCount() + 1);
						}
						projectEmployeeOccupation.setUpdateDatetime(new Date());
						projectEmployeeOccupation.setRateUnits(hourTimecardDto.getRateUnit());
						projectEmployeeOccupation.setPayRate(hourTimecardDto.getPayRate());
						projectEmployeeOccupation.setHourlyPayRate(hourTimecardDto.getHourlyPayRate());
						projectEmployeeOccupation.setEffectiveDate(hourTimecardDto.getWorkStartWeek());
						projectEmployeeOccupation.setDeleted(0);
						projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
						hourTimecardDto.setOccupationId(projectEmployeeOccupation.getOccupationId());
						hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
						hourTimecardDto.setHourlyPayRate(projectEmployeeOccupation.getHourlyPayRate());
					}
				}
			}
		} catch (IllegalAccessException e) {
			e.printStackTrace();
		} catch (InvocationTargetException e) {
			e.printStackTrace();
		} catch (Exception exception) {
			exception.printStackTrace();
		}
	}

	@Override
	public String moveTimecardsToOtherBatch(String timecardHeaderIds, Long sourceBatchId, Long targetBatchId, Integer updateUser) throws Exception {
		logger.info("TimecardServiceImpl -> moveTimecardsToOtherBatch");
		SagTypeDto sagType = new SagTypeDto();
		String message = ApplicationConstants.EMPTY_STRING;

		try {
			// Checking whether SAG or not - Cannot copy SAG to CREW or vice
			// virsa
			sagType = timecardDao.checkHavingSagTimecards(targetBatchId, sourceBatchId);

			if (sagType.getIsSourceSag() != sagType.getIsTargetSag()) {
				String cards = (sagType.getIsSourceSag() == 1) ? "SAG" : "CREW";
				String batch = (sagType.getIsTargetSag() == 1) ? "SAG" : "CREW";
				message = "You cannot move " + cards + " cards to a " + batch + " batch.";
			} else {
				timecardDao.moveTimecardsToOtherBatch(timecardHeaderIds, targetBatchId, updateUser);
			}
			return message;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<BatchComboDto> getTargetBatchList(Integer projectId, Integer lockedClientId, String batchType, Long batchId) throws Exception {
		logger.info("TimecardServiceImpl -> getTargetBatchList");
		return timecardDao.getTargetBatchList(projectId, lockedClientId, batchType, batchId);
	}

	@Override
	public void changeLocation(String timecardHeaderIds, Integer targetLocationId, Integer targetProjectLocationId, Integer updateUser) throws Exception {
		logger.info("TimecardServiceImpl -> changeLocation");
		timecardDao.changeLocation(timecardHeaderIds, targetLocationId, targetProjectLocationId, updateUser);
	}

	@Override
	public List<LookupEmployeeData> getLookupEmployeeSearchList(final String ssn, String lastName, String firstName, final Integer projectId, int isVenue) throws Exception {
		logger.info("TimecardServiceImpl -> getLookupEmployeeSearchList");
		try {
			List<LookupEmployeeData> lookupEmployeeList = new ArrayList<LookupEmployeeData>();
			List<LookupEmployeeData> resultLookupEmployeeList = new ArrayList<LookupEmployeeData>();
			int returnedRows = 0;
			firstName = firstName + ApplicationConstants.PERCENT;
			lastName = lastName + ApplicationConstants.PERCENT;
			lookupEmployeeList = timecardDao.getLookupEmployeeSearchList(ssn, lastName, firstName, projectId, isVenue);

			if (lookupEmployeeList != null) {
				for (LookupEmployeeData lookupEmployeeDto : lookupEmployeeList) {
					if (returnedRows > 0 && !projectId.equals(lookupEmployeeDto.getProjectId()) && lookupEmployeeDto.getIsDifferentProject() == 0) {
						break;
					}
					if (!projectId.equals(lookupEmployeeDto.getProjectId()) && returnedRows == 0) {
						lookupEmployeeDto.setIsDifferentProject(1);
					}
					resultLookupEmployeeList.add(lookupEmployeeDto);
					returnedRows++;
				}
			}
			return resultLookupEmployeeList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public void saveOrUpdateLookupEmployeeDetails(Long batchId, Integer projectEmployeeId, Integer occupationId, Long timecardHeaderId, String checkMemo, Integer updateUser, Integer contractId, Integer unionLocalId, Integer eorEmployeeId, Integer timecardTypeId) throws Exception {
		logger.info("TimecardServiceImpl -> saveOrUpdateLookupEmployeeDetails");

		TimecardHeader timecardHeader = new TimecardHeader();
		
		Batch batchDefaults = new Batch();
		batchDefaults = getEntityById(Batch.class, batchId);
		
		ProjectEmployeeOccupation occupation = new ProjectEmployeeOccupation();
		occupation = getEntityById(ProjectEmployeeOccupation.class, occupationId);
		
		// Batch defaults
		timecardHeader.setBatchId(batchId);
		timecardHeader.setStartOfWeek(batchDefaults.getWorkStartDate());
		timecardHeader.setIsCfwtExempt(batchDefaults.getIsCfwtExempt());
		timecardHeader.setCheckMemo(null);
		timecardHeader.setProjectLocationId(batchDefaults.getProjectLocationId());
		timecardHeader.setLocationId(batchDefaults.getLocationId());
		timecardHeader.setTimecardTypeId(timecardTypeId);
		timecardHeader.setPayRate(occupation.getPayRate());
		timecardHeader.setGuaranteeDays(occupation.getGuaranteeDays());
		timecardHeader.setRateUnit(occupation.getRateUnits());
		timecardHeader.setHourlyPayRate(occupation.getHourlyPayRate());
		timecardHeader.setHourlyOTRate(occupation.getHourlyOTRate());
		timecardHeader.setIsPayPremiumOT(occupation.getIsPayPremiumOT());
		timecardHeader.setOtPremiumBasedOn(occupation.getPayPremiumOTBasedOn());
		timecardHeader.setGuaranteeHours(occupation.getGuaranteeHours());
		
		timecardHeader.setProjectEmployeeId(projectEmployeeId);
		timecardHeader.setOccupationId(occupationId);
		timecardHeader.setCheckMemo(checkMemo);
		timecardHeader.setUpdateUser(updateUser);
		timecardHeader.setUpdateDatetime(new Date());
		timecardHeader.setIsFlagged(0);
		timecardHeader.setDeleted(0);
		timecardHeader.setUpdateCount(0);
		timecardHeader.setCreatedBy(updateUser);
		timecardHeader.setContractId(contractId);
		timecardHeader.setUnionLocalId(unionLocalId);
		timecardHeader.setEorEmployeeId(eorEmployeeId);
		timecardHeader.setCalcError(0);
		timecardHeader.setIsNoPension(0);
		
		timecardHeader.setTimecardHeaderId(timecardHeader.getTimecardHeaderId() == null || timecardHeader.getTimecardHeaderId() == 0 ? null : timecardHeader.getTimecardHeaderId());
    	timecardHeader.setClientProductionJobNumberId(timecardHeader.getClientProductionJobNumberId() == null || timecardHeader.getClientProductionJobNumberId() == 0 ? null : timecardHeader.getClientProductionJobNumberId());
    	timecardHeader.setContractId(timecardHeader.getContractId() == null || timecardHeader.getContractId() == 0 ? null : timecardHeader.getContractId());
    	timecardHeader.setLocationId(timecardHeader.getLocationId() == null || timecardHeader.getLocationId() == 0 ? null : timecardHeader.getLocationId());
    	timecardHeader.setOccupationId(timecardHeader.getOccupationId() == null || timecardHeader.getOccupationId() == 0 ? null : timecardHeader.getOccupationId());
    	timecardHeader.setProjectEmployeeId(timecardHeader.getProjectEmployeeId() == null || timecardHeader.getProjectEmployeeId() == 0 ? null : timecardHeader.getProjectEmployeeId());
    	timecardHeader.setProjectLocationId(timecardHeader.getProjectLocationId() == null || timecardHeader.getProjectLocationId() == 0 ? null : timecardHeader.getProjectLocationId());
    	timecardHeader.setUnionLocalId(timecardHeader.getUnionLocalId() == null || timecardHeader.getUnionLocalId() == 0 ? null : timecardHeader.getUnionLocalId());
    	timecardHeader.setBatchId(timecardHeader.getBatchId() == null || timecardHeader.getBatchId() == 0 ? null : timecardHeader.getBatchId());
    	timecardHeader.setEorEmployeeId(timecardHeader.getEorEmployeeId() == null || timecardHeader.getEorEmployeeId() == 0 ? null : timecardHeader.getEorEmployeeId());
    	timecardHeader.setPrevTypeCardTypeId(timecardHeader.getPrevTypeCardTypeId() == null || timecardHeader.getPrevTypeCardTypeId() == 0 ? null : timecardHeader.getPrevTypeCardTypeId());
    	timecardHeader.setTimecardHeaderAdjustedFromId(timecardHeader.getTimecardHeaderAdjustedFromId() == null || timecardHeader.getTimecardHeaderAdjustedFromId() == 0 ? null : timecardHeader.getTimecardHeaderAdjustedFromId());
    	timecardHeader.setTimecardTypeId(timecardHeader.getTimecardTypeId() == null || timecardHeader.getTimecardTypeId() == 0 ? null : timecardHeader.getTimecardTypeId());
    	
		timecardDao.saveOrUpdateTimecardHeader(timecardHeader);
	}

	/*
	 * (non-Javadoc)
	 * 
	 * @see
	 * com.capspay.service.batch.TimecardService#computeBatch(java.lang.Long,
	 * java.lang.Integer, java.lang.Boolean)
	 */

	@Override
	public List<CrewTimecardHeaderDto> getCrewTimecardDtoList(Long batchId, Integer userId, Boolean onlyFlaggedTc) throws Exception {
		List<CrewTimecardHeaderDto> crewTimecardDtoList = new ArrayList<CrewTimecardHeaderDto>();
		try {
			String batchStatus = batchDao.getBatchStatus(batchId);
			if (!batchStatus.equalsIgnoreCase("open")) {
				logger.error("Error: Can not compute batch which is not open");
				throw new Exception("Can not compute batch which is not open");
			}
			return crewTimecardDao.getCrewTimecardHeaderDetailListByBatch(batchId);
			
		} catch (Exception e) {
			e.printStackTrace();
		}
		return crewTimecardDtoList;
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void processCrewTimecard(Integer userId, CrewTimecardHeaderDto crewTimecardDto) throws Exception, ParseException, IllegalAccessException, InvocationTargetException {
		crewTimecardDto.setUpdateUser(userId);
		crewTimecardDto = crewTimecardService.processCrewTimecardHeaderDetail(crewTimecardDto.getTimecardHeaderId(), "CREW", crewTimecardDto, false);
		if ((crewTimecardDto.getProjectLocationId() != null && crewTimecardDto.getProjectLocationId() > 0) && (crewTimecardDto.getGeocode() == null || crewTimecardDto.getGeocode().trim().isEmpty())) {
			String geocode = projectLocationDao.getGeoCodeByProjectLocationId(crewTimecardDto.getProjectLocationId());
			crewTimecardDto.setGeocode(geocode);
		}
		for (CrewTimecardDayDto crewTimecardDayDto : crewTimecardDto.getTimecardDayList()) {
			if (crewTimecardDayDto.getProjectLocationId() > 0 && (crewTimecardDayDto.getGeocode() == null || crewTimecardDayDto.getGeocode().trim().isEmpty())) {
				String geocode = projectLocationDao.getGeoCodeByProjectLocationId(crewTimecardDayDto.getProjectLocationId());
				crewTimecardDayDto.setGeocode(geocode);
			}
		}
	}

	@Override
	public void updateBatchStatus(Long batchId, Integer updateUserId, String batchStatus) {
		logger.info("TimecardServiceImpl -> updateBatchStatus");
		try {
			batchDao.updateBatchStatus(batchId, batchStatus, updateUserId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId) throws Exception {
		logger.info("TimecardServiceImpl -> getMessagesOrWarnings");
		try {
			return this.timecardDao.getMessagesOrWarnings(invoiceGroupId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
}
