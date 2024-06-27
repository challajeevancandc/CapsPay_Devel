package com.capspay.service.projects.impl;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.security.UserDao;
import com.capspay.dto.combo.BatchComboDto;
import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.dto.combo.PayrollSourceDto;
import com.capspay.dto.combo.ProjectLocationComboDto;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.dto.projects.BatchLastUpdatedByDto;
import com.capspay.model.projects.Batch;
import com.capspay.model.projects.BatchDefault;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.projects.BatchService;
import com.capspay.service.projects.ProjectLocationService;
import com.capspay.service.security.UserService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.BatchStatus;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.SourceUtil;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.text.DateFormat;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.util.*;
import java.util.stream.Collectors;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

@Service(value = "batchService")
@Transactional
public class BatchServiceImpl extends ConcurrencyControllServiceUtility implements BatchService {

	private static final Logger logger = LoggerFactory.getLogger(BatchServiceImpl.class);

	@Autowired
	BatchDao batchDao;
	
	@Autowired
	CommonDao commonDao;
	
	@Autowired
	TimecardDao timecardDao;

	@Autowired
	ProjectDao projectDao;

	@Autowired
	UserDao userDao;
	
	@Autowired
	ProjectLocationService projectLocationService;

	@Autowired
	UserService  userService;

	@Override
	public List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, final String batchStatus, final String batchType, final Integer isClientUser, final Integer userId) throws Exception {
		logger.info("BatchServiceImpl -> getBatchHeaderComboList");
		try {
			List<BatchHeaderComboDto> batchDefaultsComboDtoList = batchDao.getBatchHeaderComboList(projectId, batchStatus, batchType, isClientUser, userId);
			return batchDefaultsComboDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Long batchId, final Integer eorId, final Integer clientId) throws Exception {
		logger.info("BatchServiceImpl -> getBatchHeaderComboByBatchNumber");
		try {
			List<BatchHeaderComboDto> batchDefaultsComboDtoList = batchDao.getBatchHeaderComboByBatchNumber(batchId, eorId, clientId);
			return batchDefaultsComboDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<BatchHeaderComboDto> getCurrentBatchDetailByBatchId(final Integer batchId) throws Exception {
		logger.info("BatchServiceImpl -> getCurrentBatchDetailByBatchId");
		try {
			return batchDao.getCurrentBatchDetailByBatchId(batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<BatchDto> getBatchList(Integer clientId, Integer projectId, String batchStatus, Integer clientUser) throws Exception {
		logger.info("BatchServiceImpl -> getBatchList");
		try {
			if (batchStatus.equals(EMPTY_STRING) || batchStatus.equals("All")) {
				batchStatus = null;
			}
			List<BatchDto> batchDtoList = batchDao.getBatchList(clientId, projectId, batchStatus, clientUser);
			return batchDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<BatchDefaultDto> getBatchDefaultList(Long batchId) throws Exception {
		logger.info("BatchServiceImpl -> getBatchDefaultList");
		try {
			List<BatchDefaultDto> batchDefaultDtoList = batchDao.getBatchDefaultList(batchId);
			return batchDefaultDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public BatchDto saveOrUpdateBatch(BatchDto batchDto) throws Exception {
		logger.info("BatchServiceImpl -> saveOrUpdateBatch");
		try {
			Batch batch = new Batch();
			
			String comboDesc = EMPTY_STRING;
			boolean batchCreated = false;
			
			if (batchDto.getIsCopyCommand()) {
				String status = (String) this.batchDao.getBatchStatus(batchDto.getBatchIdTo());
				if ((status == null) || (status.isEmpty())) {
					status = EMPTY_STRING;
				}
				
				if (status.equalsIgnoreCase("open")) {
					//new batch row was inserted, now copy details
					this.batchDao.copyBatch(batchDto.getBatchId(), batchDto.getBatchIdTo(), batchDto.getUpdateUser());
				} else {
					batchDto.setUpdateCount(-1);
					batchDto.setMessage("Error: You cannot copy timecards into a batch that is not Open");
					return batchDto;
				}
			} else {
				if (batchDto.getBatchId() != null && batchDto.getBatchId() > 0) {
					batch = getEntityById(Batch.class, batchDto.getBatchId());
					checkConcurrencyControl(batch.getUpdateCount(), batchDto.getUpdateCount());
				}
				
				if (batchDto.getOfficeId() == null || batchDto.getOfficeId() < 1) {
					batchDto.setOfficeId(6);
				}
				
				// processing office is same as invoice office.
				if (batchDto.getOfficeInvoiceId() == null || batchDto.getOfficeInvoiceId() == 0) {
					batchDto.setOfficeInvoiceId(batchDto.getOfficeId());
				}
				
				if (batchDto.getClientProductionJobNumberId() == null || batchDto.getClientProductionJobNumberId() == 0) {
					batchDto.setClientProductionJobNumberId(null);
				}
				if (batchDto.getProjectLocationId() == null || batchDto.getProjectLocationId() == 0) {
					batchDto.setProjectLocationId(null);
				}
				if (batchDto.getProjectSpecialRuleId() == null || batchDto.getProjectSpecialRuleId() == 0) {
					batchDto.setProjectSpecialRuleId(null);
				}
				if (batchDto.getPayrollSourceId() == null || batchDto.getPayrollSourceId() == 0) {
					batchDto.setPayrollSourceId(null);
				}
				if (batchDto.getPayrollInputId() == null || batchDto.getPayrollInputId() == 0) {
					batchDto.setPayrollInputId(null);
				}
				
				if (StringUtils.isBlank(batchDto.getDueDate())) {
					batchDto.setDueDate(null);
				}
				
				if (StringUtils.isBlank(batchDto.getWorkStartDate())) {
					batchDto.setWorkStartDate(null);
				}
				if (StringUtils.isBlank(batchDto.geteCAD())) {
					batchDto.seteCAD(null);
				}
				if (StringUtils.isBlank(batchDto.getFrenchHoursDay1())) {
					batchDto.setFrenchHoursDay1(null);
				}
				if (StringUtils.isBlank(batchDto.getFrenchHoursDay2())) {
					batchDto.setFrenchHoursDay2(null);
				}
				if (StringUtils.isBlank(batchDto.getFrenchHoursDay3())) {
					batchDto.setFrenchHoursDay3(null);
				}
				if (StringUtils.isBlank(batchDto.getFrenchHoursDay4())) {
					batchDto.setFrenchHoursDay4(null);
				}
				if (StringUtils.isBlank(batchDto.getFrenchHoursDay5())) {
					batchDto.setFrenchHoursDay5(null);
				}
				if (StringUtils.isBlank(batchDto.getFrenchHoursDay6())) {
					batchDto.setFrenchHoursDay6(null);
				}
				if (StringUtils.isBlank(batchDto.getFrenchHoursDay7())) {
					batchDto.setFrenchHoursDay7(null);
				}
				
				if (batchDto.getIsEtcBatch() == null) {
					batchDto.setIsEtcBatch(0);
				}
				
				if (batchDto.getInvoiceId() == null || batchDto.getInvoiceId() == 0) {
					batchDto.setInvoiceId(null);
				}
				if (StringUtils.isBlank(batchDto.getSubmittedDate())) {
					batchDto.setSubmittedDate(null);
				}
				if (StringUtils.isBlank(batchDto.getArrivalDate())) {
					batchDto.setArrivalDate(null);
				}
				if (batchDto.getArrivalTime() != null && StringUtils.isBlank(batchDto.getArrivalTime())) {
					batchDto.setArrivalTime(null);
				}
				BeanUtils.copyProperties(batchDto, batch);
				
				if (batch.getBatchId() == null || batch.getBatchId() <= 0) {
					// create new batch 
					batch.setBatchId(null);
					Date todaysDate = new Date();
				    DateFormat df = new SimpleDateFormat("yyyy-MM-dd");
				    String payDate = df.format(todaysDate);
					batch.setPayDate(payDate);
					if(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(batch.getSource()))) {
						batch.setSource("CapsPay");
					}
					batch.setUpdateCount(0);
					batch.setDeleted(0);
					batch.setUpdateDatetime(new Date());
					batch.setCreateDatetime(new Date());
					batch.setCreatedUser(batchDto.getCreatedUser());
					batch.setisDoNotDisplayChecks(0);
					batch = batchDao.saveOrUpdateBatch(batch);
					batchDao.updateBatchArrivalDate(batch.getBatchId(), batch.getArrivalDate(), batch.getArrivalTime());
					
					if (batch.getBatchId() > 0) {
						BeanUtils.copyProperties(batch, batchDto);
						batchCreated = true;
						comboDesc = EMPTY_STRING + batchDto.getBatchId();
						try {
							comboDesc = comboDesc + " - " + batchDto.getWorkStartDate() + " - " + leftStr(batchDto.getBatchDescription(), 10);
						} catch (Exception e) {
							logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
						}
						batchDto.setComboDesc(comboDesc);
					}
				} else {
					// update or delete row
					boolean okToUpdate = true;
					if (batchDto.getDeleted() == 1) {
						String inUse = (String) this.batchDao.checkRowInUse(batchDto.getBatchId());
						if ((inUse == null) || (inUse.length() == 0)) {
							okToUpdate = true;
						} else {
							batchDto.setUpdateCount(-2);
							batchDto.setMessage("Cannot delete batch - it has timecards");
							batchDto.setDeleted(0);
							batch.setDeleted(0);
							okToUpdate = false;
							return batchDto;
						}
						if ((batchDto.getIsEtcBatch() == 1 && batchDto.getBatchDescription().toUpperCase().contains("UNCLAIMED")) ||
								("CapsPayOne".equalsIgnoreCase(batchDto.getSource()) && "Unclaimed".equalsIgnoreCase(batchDto.getBatchStatus()))) {
							batchDto.setUpdateCount(-2);
							batchDto.setMessage("Cannot delete unclaimed batch");
							batchDto.setDeleted(0);
							batch.setDeleted(0);
							okToUpdate = false;
							return batchDto;
						}
					}
					
					if (okToUpdate) {
						if (StringUtils.isBlank(batchDto.getBatchStatus())) {
							batch.setBatchStatus("Open");
						}

						if (ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(batch.getSource())) && (batch.getIsEtcBatch() == null || batch.getIsEtcBatch() == 0)) {
							batch.setSource("CapsPay");
						}
						batch.setUpdateCount(batchDto.getUpdateCount() + 1);
						batch.setUpdateDatetime(new Date());
						batch = batchDao.saveOrUpdateBatch(batch);
						batchDao.updateBatchArrivalDate(batchDto.getBatchId(), batchDto.getArrivalDate(), batchDto.getArrivalTime());
						BeanUtils.copyProperties(batch, batchDto);
					}
				}
				
				//if batch inserted or updated, insert/update defaults
				if (batchDto.getBatchDefaultDtoList() != null && !batchDto.getBatchDefaultDtoList().isEmpty()) {
					for (BatchDefaultDto defaultDto : batchDto.getBatchDefaultDtoList()) {
						BatchDefault batchDefault = new BatchDefault();
						BeanUtils.copyProperties(defaultDto, batchDefault);
						if (batchDefault.getBatchDefaultId() == null || batchDefault.getBatchDefaultId() <= 0) {
							// create batch defaults
							batchDefault.setBatchDefaultId(null);
							batchDefault.setDeleted(0);
							
						}
						if (batchDefault.getProjectLocationId() == null || batchDefault.getProjectLocationId() == 0) {
							batchDefault.setProjectLocationId(null);
						}
						batchDefault.setBatchId(batchDto.getBatchId());
						batchDefault.setUpdateCount(batchDto.getUpdateCount());
						batchDefault.setUpdateDatetime(new Date());
						batchDefault.setUpdateUser(batchDto.getUpdateUser());
						batchDefault = this.batchDao.saveOrUpdateBatchDefault(batchDefault);
						BeanUtils.copyProperties(batchDefault, defaultDto);
					}
					
				}
				
				this.batchDao.deleteOldPaBatchDefaults(batchDto.getBatchId(), batchDto.getUpdateCount(),batchDto.getUpdateUser());
				
				if (batchCreated) {
					this.batchDao.newBatchProc(batchDto.getBatchId(), batchDto.getUpdateUser());
				}
			}
			return batchDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<BatchComboDto> getBatchComboList(Long batchId, Boolean isOpenDiffProject) throws Exception {
		logger.info("BatchServiceImpl -> getBatchComboList");
		try {
			List<BatchComboDto> batchComboDtoList = batchDao.getBatchComboList(batchId, isOpenDiffProject);
			return batchComboDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	private String leftStr(String s, int n) {
		String tempStr = EMPTY_STRING;
		if (s != null) {
			if (s.length() < n) {
				tempStr = s;
			} else {
				try {
					tempStr = s.substring(0, n);
				} catch (Exception e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}
		} 
		return tempStr;
	}
	
	@Override
	public List<PayrollSourceDto> getPayrollSourceComboList() throws Exception {
		logger.info("BatchServiceImpl -> getPayrollSourceComboList");
		try {
			List<PayrollSourceDto> payrollSourceDtoList = batchDao.getPayrollSourceComboList();
			return payrollSourceDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<BatchHeaderComboDto> getWorkListBatchComboList(final Integer projectId) throws Exception {
		logger.info("BatchServiceImpl -> getWorkListBatchComboList");
		try {
			List<BatchHeaderComboDto> batchDefaultsComboDtoList = batchDao.getWorkListBatchComboList(projectId);
			return batchDefaultsComboDtoList;
		} catch(Exception e) {
			throw e;
		}
	}
	
	@Override
	public List<BatchLastUpdatedByDto> getBatchesLastUpdatedByComboList(String updatedBy) throws Exception {
		logger.info("BatchServiceImpl -> getBatchesLastUpdatedByComboList");
		try {
			List<BatchLastUpdatedByDto> userComboDtoList = batchDao.getBatchesLastUpdatedByComboList(updatedBy);
			return userComboDtoList;
		} catch(Exception e) {
			throw e;
		}
	}
	
	public void setBatchDao(final BatchDao batchDao) {
		this.batchDao = batchDao;
	}
	
	@Override
	public Long automateSaveOrUpdateBatch(Long payrollId, Integer userId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "Save/Update Batch", "BatchServiceImpl -> automateSaveOrUpdateBatch "+payrollId ,userId.toString());
		BatchDto batchDto = batchDao.getAutomateBatchDetails(payrollId, userId);
		Calendar cal = Calendar.getInstance();
		SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
		int arraivalTime = Integer.parseInt(batchDto.getArrivalTime().split(":")[0]);
		try {
			cal.setTime(sdf.parse(batchDto.getArrivalDate()));
		} catch (java.text.ParseException e) {
			commonDao.saveAPILog(methodName, "Save/Update Batch", "Parse error : "+batchDto.getBatchId() ,userId.toString());
		}
		int days;
		if(cal.get(Calendar.DAY_OF_WEEK)==Calendar.SATURDAY || cal.get(Calendar.DAY_OF_WEEK)==Calendar.SUNDAY){
			days = cal.get(Calendar.DAY_OF_WEEK)==Calendar.SATURDAY ? 3 : 2;
		}else {
			if(arraivalTime>=16) {
				if(cal.get(Calendar.DAY_OF_WEEK)==Calendar.THURSDAY || cal.get(Calendar.DAY_OF_WEEK)==Calendar.FRIDAY) {
					days = 4;
				}else {
					days = 2;
				}
				
			}else {
				days = cal.get(Calendar.DAY_OF_WEEK)==Calendar.FRIDAY ? 3 : 1;			
			}
		}
		cal.add(Calendar.DATE, days);
		batchDto.setDueDate(sdf.format(cal.getTime()));
		commonDao.saveAPILog(methodName, "Save/Update Batch", "getAutomateBatchDetails : "+batchDto.getBatchId() ,userId.toString());
		if(StringUtils.isEmpty(batchDto.getErrorMessage())) {
			batchDto.setLiveChecksOnly(0);
			batchDto.setBatchStatus(ApplicationConstants.STATUS_OPEN);
			batchDto=saveOrUpdateBatch(batchDto);
		}else {
			throw new Exception("Error while creating Automation batch");
		}		
		return batchDto.getBatchId();
	}
	
	@Override
	public Integer getClientActiveStatus(Integer projectId, Integer clientId) {
		return batchDao.getClientActiveStatus(projectId, clientId);
	}
	
	@Override
	public void saveFileReviewLog(Integer fileInputId, String processType, Long sourceId, String source, Integer updateUser) {
		batchDao.saveFileReviewLog(fileInputId, processType, sourceId, source, updateUser);
	}

	@Override
	public void updateFileRefIdByFileInputId(Integer fileInputId, String fileRefId) {
		batchDao.updateFileRefIdByFileInputId(fileInputId , fileRefId);
	}
	
	@Override
	public void updatingIsReviewedAndIsProcessedFlags(Long batchId,Integer userId) {
		batchDao.updatingIsReviewedAndIsProcessedFlags(batchId,userId);
	}
	
	@Override
	public void updatingIsMasterFiledAndIsCheckKeyedFlags(Long batchId, Integer userId) {
		batchDao.updatingIsMasterFiledAndIsCheckKeyedFlags(batchId, userId);
	}

	@Override
	public String validateDeleteTimecard(Long batchId, List<Long> timecardHeaderIds) throws Exception {
		StringBuilder timecards = new StringBuilder();

		for (int i = 0; i < timecardHeaderIds.size(); i++) {
			timecards.append(i == 0 ? timecardHeaderIds.get(i) : ", " + timecardHeaderIds.get(i));
		}
		Integer count = timecardDao.getTimecardCountByTimecardHeaderId(batchId, timecards.toString());
		if (count != timecardHeaderIds.size()) {
			return "No's of timecard is not matching";
		}
		String batchStatus = null;
		batchStatus = batchDao.getBatchStatus(batchId);
		return "".equalsIgnoreCase(CommonUtil.nullCheck(batchStatus)) ? "Batch not found" : batchStatus;
	}
	
	@Override
	public String batchServiceValidations(BatchDto batchDto, String step) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		Map<String, Object> clientDetails = new HashMap<String, Object>();
		Boolean isExisting = false;
		BatchStatus[] batchstatus = BatchStatus.values();
		for (BatchStatus bStatus : batchstatus) {
			if (bStatus.getStatus().equalsIgnoreCase("".equalsIgnoreCase(CommonUtil.nullCheck(batchDto.getBatchStatus())) ? "Open" : batchDto.getBatchStatus())) {
				isExisting = true;
				break;
			}
		}
		if (!isExisting) {
			return "Invalid Batch Status";
		}
		if (CommonUtil.nullCheck(batchDto.getProjectId()) == 0
				|| CommonUtil.nullCheck(batchDto.getUpdateUser()) == 0
				|| (StringUtils.isBlank(CommonUtil.nullCheck(batchDto.getBatchDescription())) && !BatchStatus.Unclaimed.getStatus().equalsIgnoreCase(CommonUtil.nullCheck(batchDto.getBatchStatus())))
				|| StringUtils.isBlank(CommonUtil.nullCheck(batchDto.getWorkStartDate()))
				|| CommonUtil.nullCheck(batchDto.getProjectLocationId()) == 0
				|| ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getSource()))) {
			return CommonUtil.invalidParams.getMessage();
		}
		Map<String, Object> projectDetails = new HashMap<String, Object>();
		Integer isActive = null;
		String sow = null;
		projectDetails = projectDao.checkProjectId(batchDto.getProjectId());
		if(projectDetails!=null) {
			isActive = (Integer) projectDetails.get("isActive");
			sow = (String) projectDetails.get("timecardSow");
		}
		if(CommonUtil.nullCheck(isActive) == 0) {
			return "Invalid Project";
		}
		Integer isExternalUser = CommonUtil.nullCheck(userService.isExternalUser(batchDto.getUpdateUser(), batchDto.getClientId(), batchDto.getProjectId()));
		if (isExternalUser == 0) {
			return "Invalid User";
		}
		if (!SourceUtil.checkSource(batchDto.getSource())) {
			return "Invalid Source";
		}
		if (CommonUtil.nullCheck(batchDto.getBatchId()) != 0) {
			Batch batch = commonDao.getEntityById(Batch.class, batchDto.getBatchId());
			if (batch == null) {
				return "Batch not found";
			}
		}

		if (CommonUtil.nullCheck(batchDto.getBatchDescription()).length() > 255) {
			return "Description can accept up to 255 characters";
		}
		List<ProjectLocationComboDto> projectLocationComboDto = projectLocationService.getProjectLocationComboList(batchDto.getProjectId(), batchDto.getIsExternalUser()).stream()
				.filter(e -> e.getProjectLocationId().equals(batchDto.getProjectLocationId())).collect(Collectors.toList());

		if (projectLocationComboDto.isEmpty()) {
			return "Invalid Project Location ";
		} else {
			Integer locationId = projectLocationComboDto.get(0).getLocationId();
			batchDto.setLocationId(locationId);
		}
		if (batchDto.getWorkStartDate() != null && batchDto.getWorkStartDate() != ApplicationConstants.EMPTY_STRING) {
			Date workStartDate = null;
			String inputDateWorkStartDate = CommonUtil.nullCheck(batchDto.getWorkStartDate());
			try {
				DateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
				formatter.setLenient(false);
				workStartDate = formatter.parse(inputDateWorkStartDate);
			} catch (ParseException e) {
				return "Invalid Work Start Date";
			}

			if(("SUNONLY").equals(CommonUtil.nullCheck(sow)) && workStartDate.getDay()!=0){
				return "Work Start Date should only be on SUNDAY";
			}else if (("MONONLY").equals(CommonUtil.nullCheck(sow)) && workStartDate.getDay()!=1){
				return "Work Start Date should only be on MONDAY";
			}
		}

		if (CommonUtil.nullCheck(batchDto.getWorkStartDate()).length() == 10) {
			LocalDate currentDate = LocalDate.now();
			LocalDate currentDateMinus6Months = currentDate.minusMonths(6);
			LocalDate currentDateMaxus6Months = currentDate.minusMonths(-6);
			LocalDate date1 = LocalDate.parse(batchDto.getWorkStartDate());
			if (date1.isBefore(currentDateMinus6Months) || date1.isAfter(currentDateMaxus6Months)) {
				batchDto.setWarnings(" Work Start Date is 6 months before/after the current date. Please verify.");
			}
		}
		List<BatchDefaultDto> batchDefaultDtoList = batchDto.getBatchDefaultDtoList();
		if (batchDefaultDtoList != null) {
			if (batchDefaultDtoList.size() > 10) {
				return "Only 10 Shoot days are allowed";
			} else if (!batchDefaultDtoList.isEmpty()) {
				for (BatchDefaultDto defaults : batchDefaultDtoList) {
					if (StringUtils.isBlank(CommonUtil.nullCheck(defaults.getShootDate()))) {
						return "You must select a Shoot Date for each shoot day";
					}
					Date date = null;
					String inputDate = CommonUtil.nullCheck(defaults.getShootDate());
					try {
						DateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
						formatter.setLenient(false);
						date = formatter.parse(inputDate);
					} catch (ParseException e) {
						return "Invalid Shoot Date";
					}
					if (StringUtils.isBlank(CommonUtil.nullCheck(defaults.getWorkZone()))) {
						return "You must select a Work Zone for each shoot days";
					}
					List<String> WorkZoneList = batchDao.validateContractType(batchDto.getProjectId()).stream()
							.filter(e -> e.equalsIgnoreCase(defaults.getWorkZone())).collect(Collectors.toList());
					if (WorkZoneList != null && WorkZoneList.isEmpty()) {
						return "Invalid work zone.";
					}
					if ((CommonUtil.nullCheck(defaults.getIsNdbFlag()) == 1 && CommonUtil.nullCheck(defaults.getCrewCallTime()).floatValue() <= 0.0)) {
						return "You must enter a Crew Call Time if there is an NDB on a shoot day";
					}
				}
			}
		}
		return ApplicationConstants.EMPTY_STRING;
	}
	
	@Override
	public BatchDto SetBatchDefaults(BatchDto batchDto, String step) throws Exception {
		List<BatchDto> detailsList = userDao.getExternalUserDetails(batchDto.getUpdateUser(), batchDto.getProjectId());
		BatchDto details=null;
		if(CollectionUtils.isEmpty(detailsList)){
			batchDto.setIsErrored(1);
			batchDto.setErrorMessage("Invalid User");
			return batchDto;
		}
		else {
			details=detailsList.get(0);
		}
		Integer isClientActive = CommonUtil.nullCheck(this.getClientActiveStatus(batchDto.getProjectId(), details.getClientId()));
		if(isClientActive == null || isClientActive == 0 ) {
			batchDto.setIsErrored(1);
			batchDto.setErrorMessage("Client is Inactive.");
			return batchDto;
		}
		if("CapsPayOne".equalsIgnoreCase(batchDto.getSource())) {
			batchDto.setIsExternalUser(1);
		}else {
			batchDto.setIsExternalUser(CommonUtil.nullCheck(batchDto.getIsExternalUser()));
		}

		if (ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(batchDto.getBatchStatus()))) {
			batchDto.setBatchStatus("Open");
		} else if(!BatchStatus.Open.getStatus().equalsIgnoreCase(batchDto.getBatchStatus())) {
			if (!BatchStatus.Unclaimed.getStatus().equalsIgnoreCase(batchDto.getBatchStatus())
					&& !BatchStatus.Open.getStatus().equalsIgnoreCase(batchDto.getBatchStatus())) {
				batchDto.setIsErrored(1);
				batchDto.setErrorMessage("Invalid Batch Status to create batch.");
				return batchDto;
			} else if (BatchStatus.Unclaimed.getStatus().equalsIgnoreCase(batchDto.getBatchStatus()) ) {
				Long batchId = batchDao.isUnclaimedBatchExist(batchDto.getProjectId(), details.getProjectName());
				if (batchId == 0 || "UpdateBatch".equalsIgnoreCase(step) ) {
					batchDto.setBatchStatus(BatchStatus.Unclaimed.getStatus());
					batchDto.setBatchDescription("Unclaimed batch for " + details.getProjectName());
				} else {
					batchDto.setBatchId(batchId);
					batchDto.setIsErrored(1);
					batchDto.setErrorMessage("Unclaimed batch already exists for this project");
					return batchDto;
				}
			}
		}
		if(ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(batchDto.getBatchType()))) {
			batchDto.setBatchType("Crew");
		}
		if(CommonUtil.nullCheck(details.getClientId())>0 && (!"COMMERCIAL".equalsIgnoreCase(details.getClientType())&& CommonUtil.nullCheck(details.getDefaultWorkZone())!=null)) {
			batchDto.setDefaultWorkZone(details.getDefaultWorkZone());
		}
		if("COMMERCIAL".equalsIgnoreCase(details.getClientType())){
			batchDto.setIsWaiveMp(0);
		}else {
			if(details.getIsWaiveMp()!=null) {
				batchDto.setIsWaiveMp(details.getIsWaiveMp());
			}
		}
		if(details.getIsIgnorePremiumOT()==1) {
			batchDto.setIsIgnorePremiumOT(1);
		}
		batchDto.setIsAllowWalkingMeals(details.getIsAllowWalkingMeals());
		batchDto.setIsUseFrenchHours(details.getIsUseFrenchHours());
		batchDto.setProjectSpecialRuleId(details.getProjectSpecialRuleId());
		batchDto.setIsTravelAtOTPremRate(details.getIsTravelAtOTPremRate());
		batchDto.setIsDefaultOnProd(details.getIsDefaultOnProd());
		batchDto.setSignatoryNumber(details.getSignatoryNumber());
		batchDto.setIsCfwtExempt(details.getIsCfwtExempt());
		batchDto.setLiveChecksOnly(CommonUtil.nullCheck(batchDto.getLiveChecksOnly()));
		batchDto.setisDoNotDisplayChecks(CommonUtil.nullCheck(batchDto.getisDoNotDisplayChecks()));
		batchDto.setDeleted(CommonUtil.nullCheck(batchDto.getDeleted()));
		if(details.getOfficeId()!=null && details.getOfficeId()>0) {
			batchDto.setOfficeId(details.getOfficeId());
			batchDto.setOfficeInvoiceId(details.getOfficeId());
		}else {
			batchDto.setOfficeId(1);
			batchDto.setOfficeInvoiceId(1);
		}
		if(details.getClientId()==null && details.getClientId()>0) {
			batchDto.setIsInternalUse(1);
		}else {
			batchDto.setIsInternalUse(0);
		}
		if(batchDto.getBatchId() != null) {
			batchDto.setUpdateCount(CommonUtil.nullCheck(batchDao.getBatchUpdateCount(batchDto.getBatchId())));
		}
		if(batchDto.getCreatedUser() == null) {
			batchDto.setCreatedUser(batchDto.getUpdateUser());
		}
		if(CommonUtil.nullCheck(batchDto.getPayrollSourceId())==0) {
			batchDto.setPayrollSourceId(1);
		}
		List<BatchDefaultDto> batchDefaultDtoList = batchDto.getBatchDefaultDtoList();
		if(batchDefaultDtoList != null) {
			for(BatchDefaultDto defaults :batchDefaultDtoList) {
				defaults.setCrewCallTime(CommonUtil.nullCheck(defaults.getCrewCallTime()));
				defaults.setIsNdbFlag(CommonUtil.nullCheck(defaults.getIsNdbFlag()));
				defaults.setIsWalkingMeal(CommonUtil.nullCheck(defaults.getIsWalkingMeal()));
				defaults.setIsGraceMeal1(CommonUtil.nullCheck(defaults.getIsGraceMeal1()));
				defaults.setIsGraceMeal2(CommonUtil.nullCheck(defaults.getIsGraceMeal2()));
				defaults.setIsGraceWrap(CommonUtil.nullCheck(defaults.getIsGraceWrap()));
			}
		}
		return batchDto;
	}

	@Override
	public String getBatchStatusByBatchId(Long batchId){
		String batchStatus = batchDao.getBatchStatus(batchId);
		return CommonUtil.nullCheck(batchStatus);
	}

	@Override
	public String updateBatchValidation(Long batchId) {
		List<Map<String, Object>> details = new ArrayList<>();
		details = batchDao.updateBatchValidation(batchId);
		if(!details.isEmpty()){
			for(Map<String, Object> detail : details){
				if(!CommonUtil.isNullOrEmpty(detail)){
					String status = (String) detail.get("batchStatus");
					BigDecimal totalGross = (BigDecimal) detail.get("totalGross");
					Long timecardHedaerId = (Long) detail.get("timecardHeaderId");
					if(CommonUtil.nullCheck(timecardHedaerId)==0){
						return "No timecard found under this batch, please save and compute timecard before submit to CAPS.";
					}else if(BigDecimal.ZERO.setScale(2).equals(CommonUtil.nullCheck(totalGross))){
						return "There are timecards with zero gross, please compute before submit batch to CAPS.";
					}else if(!"Open".equalsIgnoreCase(CommonUtil.nullCheck(status))){
						return "Batch is not in open status.";
					}
				}
			}
		}else{
			return ApplicationConstants.BatchING_Not_Exist;
		}
		return "";
	}

	@Override
	public String deleteBatch(Long batchId, Integer updateUser) throws Exception {
		Map<String,Object> updateBatchValidation  = new HashMap<>();
		updateBatchValidation = batchDao.deleteBatchValidation(batchId);


	@Override
	public List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Long batchId, final Integer eorId, final Integer clientId) throws Exception {
		logger.info("BatchServiceImpl -> getBatchHeaderComboByBatchNumber");
		try {
			List<BatchHeaderComboDto> batchDefaultsComboDtoList = batchDao.getBatchHeaderComboByBatchNumber(batchId, eorId, clientId);
			return batchDefaultsComboDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<BatchHeaderComboDto> getCurrentBatchDetailByBatchId(final Integer batchId) throws Exception {
		logger.info("BatchServiceImpl -> getCurrentBatchDetailByBatchId");
		try {
			return batchDao.getCurrentBatchDetailByBatchId(batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<BatchDto> getBatchList(Integer clientId, Integer projectId, String batchStatus, Integer clientUser) throws Exception {
		logger.info("BatchServiceImpl -> getBatchList");
		try {
			if (batchStatus.equals(EMPTY_STRING) || batchStatus.equals("All")) {
				batchStatus = null;
			}
			List<BatchDto> batchDtoList = batchDao.getBatchList(clientId, projectId, batchStatus, clientUser);
			return batchDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<BatchDefaultDto> getBatchDefaultList(Long batchId) throws Exception {
		logger.info("BatchServiceImpl -> getBatchDefaultList");
		try {
			List<BatchDefaultDto> batchDefaultDtoList = batchDao.getBatchDefaultList(batchId);
			return batchDefaultDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public BatchDto saveOrUpdateBatch(BatchDto batchDto) throws Exception {
		logger.info("BatchServiceImpl -> saveOrUpdateBatch");
		try {
			Batch batch = new Batch();
			
			String comboDesc = EMPTY_STRING;
			boolean batchCreated = false;
			
			if (batchDto.getIsCopyCommand()) {
				String status = (String) this.batchDao.getBatchStatus(batchDto.getBatchIdTo());
				if ((status == null) || (status.isEmpty())) {
					status = EMPTY_STRING;
				}
				
				if (status.equalsIgnoreCase("open")) {
					//new batch row was inserted, now copy details
					this.batchDao.copyBatch(batchDto.getBatchId(), batchDto.getBatchIdTo(), batchDto.getUpdateUser());
				} else {
					batchDto.setUpdateCount(-1);
					batchDto.setMessage("Error: You cannot copy timecards into a batch that is not Open");
					return batchDto;
				}
			} else {
				if (batchDto.getBatchId() != null && batchDto.getBatchId() > 0) {
					batch = getEntityById(Batch.class, batchDto.getBatchId());
					checkConcurrencyControl(batch.getUpdateCount(), batchDto.getUpdateCount());
				}
				if(CommonUtil.nullCheck(batchDto.getReportGroupId())==0){
					batchDto.setUpdateCount(-1);
					batchDto.setMessage("Error: You must select a report group for the batch");
					return batchDto;
				}
				
				if (batchDto.getOfficeId() == null || batchDto.getOfficeId() < 1) {
					batchDto.setOfficeId(6);
				}
				
				// processing office is same as invoice office.
				if (batchDto.getOfficeInvoiceId() == null || batchDto.getOfficeInvoiceId() == 0) {
					batchDto.setOfficeInvoiceId(batchDto.getOfficeId());
				}
				
				if (batchDto.getClientProductionJobNumberId() == null || batchDto.getClientProductionJobNumberId() == 0) {
					batchDto.setClientProductionJobNumberId(null);
				}
				if (batchDto.getProjectLocationId() == null || batchDto.getProjectLocationId() == 0) {
					batchDto.setProjectLocationId(null);
				}
				if (batchDto.getProjectSpecialRuleId() == null || batchDto.getProjectSpecialRuleId() == 0) {
					batchDto.setProjectSpecialRuleId(null);
				}
				if (batchDto.getPayrollSourceId() == null || batchDto.getPayrollSourceId() == 0) {
					batchDto.setPayrollSourceId(null);
				}
				if (batchDto.getPayrollInputId() == null || batchDto.getPayrollInputId() == 0) {
					batchDto.setPayrollInputId(null);
				}
				
				if (StringUtils.isBlank(batchDto.getDueDate())) {
					batchDto.setDueDate(null);
				}
				
				if (StringUtils.isBlank(batchDto.getWorkStartDate())) {
					batchDto.setWorkStartDate(null);
				}
				if (StringUtils.isBlank(batchDto.geteCAD())) {
					batchDto.seteCAD(null);
				}
				if (StringUtils.isBlank(batchDto.getFrenchHoursDay1())) {
					batchDto.setFrenchHoursDay1(null);
				}
				if (StringUtils.isBlank(batchDto.getFrenchHoursDay2())) {
					batchDto.setFrenchHoursDay2(null);
				}
				if (StringUtils.isBlank(batchDto.getFrenchHoursDay3())) {
					batchDto.setFrenchHoursDay3(null);
				}
				if (StringUtils.isBlank(batchDto.getFrenchHoursDay4())) {
					batchDto.setFrenchHoursDay4(null);
				}
				if (StringUtils.isBlank(batchDto.getFrenchHoursDay5())) {
					batchDto.setFrenchHoursDay5(null);
				}
				if (StringUtils.isBlank(batchDto.getFrenchHoursDay6())) {
					batchDto.setFrenchHoursDay6(null);
				}
				if (StringUtils.isBlank(batchDto.getFrenchHoursDay7())) {
					batchDto.setFrenchHoursDay7(null);
				}
				
				if (batchDto.getIsEtcBatch() == null) {
					batchDto.setIsEtcBatch(0);
				}
				
				if (batchDto.getInvoiceId() == null || batchDto.getInvoiceId() == 0) {
					batchDto.setInvoiceId(null);
				}
				if (StringUtils.isBlank(batchDto.getSubmittedDate())) {
					batchDto.setSubmittedDate(null);
				}
				if (StringUtils.isBlank(batchDto.getArrivalDate())) {
					batchDto.setArrivalDate(null);
				}
				if (batchDto.getArrivalTime() != null && StringUtils.isBlank(batchDto.getArrivalTime())) {
					batchDto.setArrivalTime(null);
				}
				BeanUtils.copyProperties(batchDto, batch);
				
				if (batch.getBatchId() == null || batch.getBatchId() <= 0) {
					// create new batch 
					batch.setBatchId(null);
					Date todaysDate = new Date();
				    DateFormat df = new SimpleDateFormat("yyyy-MM-dd");
				    String payDate = df.format(todaysDate);
					batch.setPayDate(payDate);
					if(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(batch.getSource()))) {
						batch.setSource("CapsPay");
					}
					batch.setUpdateCount(0);
					batch.setDeleted(0);
					batch.setUpdateDatetime(new Date());
					batch.setCreateDatetime(new Date());
					batch.setCreatedUser(batchDto.getCreatedUser());
					batch.setisDoNotDisplayChecks(0);
					batch = batchDao.saveOrUpdateBatch(batch);
					batchDao.updateBatchArrivalDate(batch.getBatchId(), batch.getArrivalDate(), batch.getArrivalTime());
					
					if (batch.getBatchId() > 0) {
						BeanUtils.copyProperties(batch, batchDto);
						batchCreated = true;
						comboDesc = EMPTY_STRING + batchDto.getBatchId();
						try {
							comboDesc = comboDesc + " - " + batchDto.getWorkStartDate() + " - " + leftStr(batchDto.getBatchDescription(), 10);
						} catch (Exception e) {
							logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
						}
						batchDto.setComboDesc(comboDesc);
					}
				} else {
					// update or delete row
					boolean okToUpdate = true;
					if (batchDto.getDeleted() == 1) {
						String inUse = (String) this.batchDao.checkRowInUse(batchDto.getBatchId());
						if ((inUse == null) || (inUse.length() == 0)) {
							okToUpdate = true;
						} else {
							batchDto.setUpdateCount(-2);
							batchDto.setMessage("Cannot delete batch - it has timecards");
							batchDto.setDeleted(0);
							batch.setDeleted(0);
							okToUpdate = false;
							return batchDto;
						}
						if ((batchDto.getIsEtcBatch() == 1 && batchDto.getBatchDescription().toUpperCase().contains("UNCLAIMED")) ||
								("CapsPayOne".equalsIgnoreCase(batchDto.getSource()) && "Unclaimed".equalsIgnoreCase(batchDto.getBatchStatus()))) {
							batchDto.setUpdateCount(-2);
							batchDto.setMessage("Cannot delete unclaimed batch");
							batchDto.setDeleted(0);
							batch.setDeleted(0);
							okToUpdate = false;
							return batchDto;
						}
					}
					
					if (okToUpdate) {
						if (StringUtils.isBlank(batchDto.getBatchStatus())) {
							batch.setBatchStatus("Open");
						}
						if (ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(batch.getSource())) && (batch.getIsEtcBatch() == null || batch.getIsEtcBatch() == 0)) {
							batch.setSource("CapsPay");
						}
						batch.setUpdateCount(batchDto.getUpdateCount() + 1);
						batch.setUpdateDatetime(new Date());
						batch = batchDao.saveOrUpdateBatch(batch);
						batchDao.updateBatchArrivalDate(batchDto.getBatchId(), batchDto.getArrivalDate(), batchDto.getArrivalTime());
						BeanUtils.copyProperties(batch, batchDto);
					}
				}
				
				//if batch inserted or updated, insert/update defaults
				if (batchDto.getBatchDefaultDtoList() != null && !batchDto.getBatchDefaultDtoList().isEmpty()) {
					for (BatchDefaultDto defaultDto : batchDto.getBatchDefaultDtoList()) {
						BatchDefault batchDefault = new BatchDefault();
						BeanUtils.copyProperties(defaultDto, batchDefault);
						if (batchDefault.getBatchDefaultId() == null || batchDefault.getBatchDefaultId() <= 0) {
							// create batch defaults
							batchDefault.setBatchDefaultId(null);
							batchDefault.setDeleted(0);
							
						}
						if (batchDefault.getProjectLocationId() == null || batchDefault.getProjectLocationId() == 0) {
							batchDefault.setProjectLocationId(null);
						}
						batchDefault.setBatchId(batchDto.getBatchId());
						batchDefault.setUpdateCount(batchDto.getUpdateCount());
						batchDefault.setUpdateDatetime(new Date());
						batchDefault.setUpdateUser(batchDto.getUpdateUser());
						batchDefault = this.batchDao.saveOrUpdateBatchDefault(batchDefault);
						BeanUtils.copyProperties(batchDefault, defaultDto);
					}
					
				}
				
				this.batchDao.deleteOldPaBatchDefaults(batchDto.getBatchId(), batchDto.getUpdateCount());
				
				if (batchCreated) {
					this.batchDao.newBatchProc(batchDto.getBatchId(), batchDto.getUpdateUser());
				}
			}
			return batchDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<BatchComboDto> getBatchComboList(Long batchId, Boolean isOpenDiffProject) throws Exception {
		logger.info("BatchServiceImpl -> getBatchComboList");
		try {
			List<BatchComboDto> batchComboDtoList = batchDao.getBatchComboList(batchId, isOpenDiffProject);
			return batchComboDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	private String leftStr(String s, int n) {
		String tempStr = EMPTY_STRING;
		if (s != null) {
			if (s.length() < n) {
				tempStr = s;
			} else {
				try {
					tempStr = s.substring(0, n);
				} catch (Exception e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}
		} 
		return tempStr;
	}
	
	@Override
	public List<PayrollSourceDto> getPayrollSourceComboList() throws Exception {
		logger.info("BatchServiceImpl -> getPayrollSourceComboList");
		try {
			List<PayrollSourceDto> payrollSourceDtoList = batchDao.getPayrollSourceComboList();
			return payrollSourceDtoList;
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<BatchHeaderComboDto> getWorkListBatchComboList(final Integer projectId) throws Exception {
		logger.info("BatchServiceImpl -> getWorkListBatchComboList");
		try {
			List<BatchHeaderComboDto> batchDefaultsComboDtoList = batchDao.getWorkListBatchComboList(projectId);
			return batchDefaultsComboDtoList;
		} catch(Exception e) {
			throw e;
		}
	}
	
	@Override
	public List<BatchLastUpdatedByDto> getBatchesLastUpdatedByComboList(String updatedBy) throws Exception {
		logger.info("BatchServiceImpl -> getBatchesLastUpdatedByComboList");
		try {
			List<BatchLastUpdatedByDto> userComboDtoList = batchDao.getBatchesLastUpdatedByComboList(updatedBy);
			return userComboDtoList;
		} catch(Exception e) {
			throw e;
		}
	}
	
	public void setBatchDao(final BatchDao batchDao) {
		this.batchDao = batchDao;
	}
	
	@Override
	public Long automateSaveOrUpdateBatch(Long payrollId, Integer userId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "Save/Update Batch", "BatchServiceImpl -> automateSaveOrUpdateBatch "+payrollId ,userId.toString());
		BatchDto batchDto = batchDao.getAutomateBatchDetails(payrollId, userId);
		Calendar cal = Calendar.getInstance();
		SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
		int arraivalTime = Integer.parseInt(batchDto.getArrivalTime().split(":")[0]);
		try {
			cal.setTime(sdf.parse(batchDto.getArrivalDate()));
		} catch (java.text.ParseException e) {
			commonDao.saveAPILog(methodName, "Save/Update Batch", "Parse error : "+batchDto.getBatchId() ,userId.toString());
		}
		int days;
		if(cal.get(Calendar.DAY_OF_WEEK)==Calendar.SATURDAY || cal.get(Calendar.DAY_OF_WEEK)==Calendar.SUNDAY){
			days = cal.get(Calendar.DAY_OF_WEEK)==Calendar.SATURDAY ? 3 : 2;
		}else {
			if(arraivalTime>=16) {
				if(cal.get(Calendar.DAY_OF_WEEK)==Calendar.THURSDAY || cal.get(Calendar.DAY_OF_WEEK)==Calendar.FRIDAY) {
					days = 4;
				}else {
					days = 2;
				}
				
			}else {
				days = cal.get(Calendar.DAY_OF_WEEK)==Calendar.FRIDAY ? 3 : 1;			
			}
		}
		cal.add(Calendar.DATE, days);
		batchDto.setDueDate(sdf.format(cal.getTime()));
		commonDao.saveAPILog(methodName, "Save/Update Batch", "getAutomateBatchDetails : "+batchDto.getBatchId() ,userId.toString());
		if(StringUtils.isEmpty(batchDto.getErrorMessage())) {
			batchDto.setLiveChecksOnly(0);
			batchDto.setBatchStatus(ApplicationConstants.STATUS_OPEN);
			batchDto=saveOrUpdateBatch(batchDto);
		}else {
			throw new Exception("Error while creating Automation batch");
		}		
		return batchDto.getBatchId();
	}
	
	@Override
	public Integer getClientActiveStatus(Integer projectId, Integer clientId) {
		return batchDao.getClientActiveStatus(projectId, clientId);
	}
	
	@Override
	public void saveFileReviewLog(Integer fileInputId, String processType, Long sourceId, String source, Integer updateUser) {
		batchDao.saveFileReviewLog(fileInputId, processType, sourceId, source, updateUser);
	}
	@Override
	public void updateFileRefIdByFileInputId(Integer fileInputId, String fileRefId,Integer updateUser) {

		batchDao.updateFileRefIdByFileInputId(fileInputId , fileRefId, updateUser);
	}
	
	@Override
	public void updatingIsReviewedAndIsProcessedFlags(Long batchId) {
		batchDao.updatingIsReviewedAndIsProcessedFlags(batchId);
	}
	
	@Override
	public void updatingIsMasterFiledAndIsCheckKeyedFlags(Long batchId, Integer userId) {
		batchDao.updatingIsMasterFiledAndIsCheckKeyedFlags(batchId, userId);
	}

	@Override
	public BatchDto SetBatchDefaults(BatchDto batchDto, String step) throws Exception {
		List<BatchDto> detailsList = userDao.getExternalUserDetails(batchDto.getUpdateUser(), batchDto.getProjectId());
		BatchDto details=null;
		 if(CollectionUtils.isEmpty(detailsList)){
			 batchDto.setIsErrored(1);
			 batchDto.setErrorMessage("Invalid User");
			 return batchDto;
		 }
		 else {
			 details=detailsList.get(0);
		 }
		Integer isClientActive = CommonUtil.nullCheck(this.getClientActiveStatus(batchDto.getProjectId(), details.getClientId()));
		if(isClientActive == null || isClientActive == 0 ) {
			batchDto.setIsErrored(1);
			batchDto.setErrorMessage("Client is Inactive.");
			return batchDto;
		}
		 if("CapsPayOne".equalsIgnoreCase(batchDto.getSource())) {
        	 batchDto.setIsExternalUser(1);
         }else {
        	 batchDto.setIsExternalUser(CommonUtil.nullCheck(batchDto.getIsExternalUser()));
         }
		 
		if (ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(batchDto.getBatchStatus()))) {
			batchDto.setBatchStatus("Open");
		} else if(!BatchStatus.Open.getStatus().equalsIgnoreCase(batchDto.getBatchStatus())) {
			if (!BatchStatus.Unclaimed.getStatus().equalsIgnoreCase(batchDto.getBatchStatus())
					&& !BatchStatus.Open.getStatus().equalsIgnoreCase(batchDto.getBatchStatus())) {
				batchDto.setIsErrored(1);
				batchDto.setErrorMessage("Invalid Batch Status to create batch.");
				return batchDto;
			} else if (BatchStatus.Unclaimed.getStatus().equalsIgnoreCase(batchDto.getBatchStatus()) ) {
				Long batchId = batchDao.isUnclaimedBatchExist(batchDto.getProjectId(), details.getProjectName());
				if (batchId == 0 || "UpdateBatch".equalsIgnoreCase(step) ) {
					batchDto.setBatchStatus(BatchStatus.Unclaimed.getStatus());
					batchDto.setBatchDescription("Unclaimed batch for " + details.getProjectName());
				} else {
					batchDto.setBatchId(batchId);
					batchDto.setIsErrored(1);
					batchDto.setErrorMessage("Unclaimed batch already exists for this project");
					return batchDto;
				}
			}
		}
		if(ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(batchDto.getBatchType()))) { 
			batchDto.setBatchType("Crew"); 
		}
		 if(CommonUtil.nullCheck(details.getClientId())>0 && (!"COMMERCIAL".equalsIgnoreCase(details.getClientType())&& CommonUtil.nullCheck(details.getDefaultWorkZone())!=null)) {
			 batchDto.setDefaultWorkZone(details.getDefaultWorkZone());
		 }
		 if("COMMERCIAL".equalsIgnoreCase(details.getClientType())){
			 batchDto.setIsWaiveMp(0);
		 }else {
			 if(details.getIsWaiveMp()!=null) {
				 batchDto.setIsWaiveMp(details.getIsWaiveMp());
			 }
		 }
		 if(details.getIsIgnorePremiumOT()==1) {
			 batchDto.setIsIgnorePremiumOT(1);
		 }
		 batchDto.setIsAllowWalkingMeals(details.getIsAllowWalkingMeals());
		 batchDto.setIsUseFrenchHours(details.getIsUseFrenchHours());
		 batchDto.setProjectSpecialRuleId(details.getProjectSpecialRuleId());
		 batchDto.setIsTravelAtOTPremRate(details.getIsTravelAtOTPremRate());
		 batchDto.setIsDefaultOnProd(details.getIsDefaultOnProd());
		 batchDto.setSignatoryNumber(details.getSignatoryNumber());
		 batchDto.setIsCfwtExempt(details.getIsCfwtExempt());
		 batchDto.setLiveChecksOnly(CommonUtil.nullCheck(batchDto.getLiveChecksOnly()));
		 batchDto.setisDoNotDisplayChecks(CommonUtil.nullCheck(batchDto.getisDoNotDisplayChecks()));
		 batchDto.setDeleted(CommonUtil.nullCheck(batchDto.getDeleted()));
		 batchDto.setReportGroupId(CommonUtil.nullCheck(details.getReportGroupId()));
		 if(details.getOfficeId()!=null && details.getOfficeId()>0) {
			 batchDto.setOfficeId(details.getOfficeId());
			 batchDto.setOfficeInvoiceId(details.getOfficeId());
		 }else {
			 batchDto.setOfficeId(1);
			 batchDto.setOfficeInvoiceId(1); 
		 }
		 if(details.getClientId()==null && details.getClientId()>0) {
			 batchDto.setIsInternalUse(1);
		 }else {
			 batchDto.setIsInternalUse(0);
		 }
		 if(batchDto.getBatchId() != null) {
			 batchDto.setUpdateCount(CommonUtil.nullCheck(batchDao.getBatchUpdateCount(batchDto.getBatchId())));
		 }
		 if(batchDto.getCreatedUser() == null) {
			 batchDto.setCreatedUser(batchDto.getUpdateUser());
		 }
		 if(CommonUtil.nullCheck(batchDto.getPayrollSourceId())==0) {
			 batchDto.setPayrollSourceId(1);
		 }
		 List<BatchDefaultDto> batchDefaultDtoList = batchDto.getBatchDefaultDtoList();
         if(batchDefaultDtoList != null) {
            for(BatchDefaultDto defaults :batchDefaultDtoList) {
                defaults.setCrewCallTime(CommonUtil.nullCheck(defaults.getCrewCallTime()));
                defaults.setIsNdbFlag(CommonUtil.nullCheck(defaults.getIsNdbFlag()));
                defaults.setIsWalkingMeal(CommonUtil.nullCheck(defaults.getIsWalkingMeal()));
                defaults.setIsGraceMeal1(CommonUtil.nullCheck(defaults.getIsGraceMeal1()));
                defaults.setIsGraceMeal2(CommonUtil.nullCheck(defaults.getIsGraceMeal2()));
                defaults.setIsGraceWrap(CommonUtil.nullCheck(defaults.getIsGraceWrap()));
            }
        }
		return batchDto;
	}
	@Override
	public String batchServiceValidations(BatchDto batchDto, String step) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		Map<String, Object> clientDetails = new HashMap<String, Object>();
		Boolean isExisting = false;
		BatchStatus[] batchstatus = BatchStatus.values();
		for (BatchStatus bStatus : batchstatus) {
			if (bStatus.getStatus().equalsIgnoreCase("".equalsIgnoreCase(CommonUtil.nullCheck(batchDto.getBatchStatus())) ? "Open" : batchDto.getBatchStatus())) {
				isExisting = true;
				break;
			}
		}
		if (!isExisting) {
			return "Invalid Batch Status";
		}
		commonDao.saveAPILog(methodName, step, "Batch Screen Validations ", CommonUtil.nullCheck(batchDto.getUpdateUser()) == 0 ? null : batchDto.getUpdateUser().toString());
		if (CommonUtil.nullCheck(batchDto.getProjectId()) == 0
				|| CommonUtil.nullCheck(batchDto.getUpdateUser()) == 0
				|| (StringUtils.isBlank(CommonUtil.nullCheck(batchDto.getBatchDescription())) && !BatchStatus.Unclaimed.getStatus().equalsIgnoreCase(CommonUtil.nullCheck(batchDto.getBatchStatus())))
				|| StringUtils.isBlank(CommonUtil.nullCheck(batchDto.getWorkStartDate()))
				|| CommonUtil.nullCheck(batchDto.getProjectLocationId()) == 0
				|| ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getSource()))) {
			return CommonUtil.invalidParams.getMessage();
		}
		Map<String, Object> projectDetails = new HashMap<String, Object>();
		Integer isActive = null;
		String sow = null;
		projectDetails = projectDao.checkProjectId(batchDto.getProjectId());
		if(projectDetails!=null) {
			isActive = (Integer) projectDetails.get("isActive");
			sow = (String) projectDetails.get("timecardSow");
		}
		if(CommonUtil.nullCheck(isActive) == 0) {
			return "Invalid Project";
		}
		Integer isExternalUser = CommonUtil.nullCheck(userService.isExternalUser(batchDto.getUpdateUser(), batchDto.getClientId(), batchDto.getProjectId()));
		if (isExternalUser == 0) {
			return "Invalid User";
		}
		if (!SourceUtil.checkSource(batchDto.getSource())) {
			return "Invalid Source";
		}
		if (CommonUtil.nullCheck(batchDto.getBatchId()) != 0) {
			Batch batch = commonDao.getEntityById(Batch.class, batchDto.getBatchId());
			if (batch == null) {
				return "Batch not found";
			}

		}

		String batchStaus = updateBatchValidation.get("batchStatus").toString();
		Long timecardHeaderId = updateBatchValidation.get("timecardHeaderId") == null ? null : Long.parseLong(updateBatchValidation.get("timecardHeaderId").toString());

		if (CommonUtil.nullCheck(timecardHeaderId) != 0) {
			return "Batch is in use";
		}

		if (!BatchStatus.Open.toString().equalsIgnoreCase(batchStaus)) {
			return "Batch is not in open status";
		}
		Batch batch = getEntityById(Batch.class, batchId);
		batch.setDeleted(1);
		batch.setUpdateCount(batch.getUpdateCount()+1);
		batch.setUpdateUser(updateUser);
		batch.setUpdateDatetime(new Date());

		batchDao.saveOrUpdateBatch(batch);
		return "Success";
	}

}