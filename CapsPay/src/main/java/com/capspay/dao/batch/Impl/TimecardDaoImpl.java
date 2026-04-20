package com.capspay.dao.batch.Impl;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dto.batch.*;
import com.capspay.dto.timecard.TimecardHeaderDto;
import org.apache.commons.lang.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.apache.ibatis.reflection.ExceptionUtil;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Repository;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dto.combo.BatchComboDto;
import com.capspay.dto.combo.SagTypeDto;
import com.capspay.dto.eor.EorEmployeeCloneSSNListDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.projects.ETCProjectAdminDataDto;
import com.capspay.dto.security.ClientUserEmailDto;
import com.capspay.dto.timecard.AutomationInput;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.FileInputDto;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.utils.ApplicationConstants;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Repository
public class TimecardDaoImpl implements TimecardDao {
	
	private static final Logger logger = LoggerFactory.getLogger(TimecardDaoImpl.class);
	
	@PersistenceContext
	EntityManager entityManager;
	
	@Autowired
	SqlSessionTemplate sessionTemplate;
	
	@Autowired
	Environment environment;
	
	@Autowired
	CommonDao commonDao;

	@Autowired
	private SqlSessionTemplate externalRSessionTemplate;

	@Override
	public List<TimecardDto> getTimecardsList(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser, Integer pageSize, String filterParams) {
		logger.info("TimecardDaoImpl -> getTimecardsList");
		
		List<TimecardDto> tcList = new ArrayList<TimecardDto>();
		String orderCols = ApplicationConstants.EMPTY_STRING;
		Map<String, Object> params = new HashMap<String, Object>();
		
		if ((sortColumn == null) || (sortColumn.length() < 1)) {
			sortColumn = " lastName";
		}
		if ((sortOrder == null) || (sortOrder.length() < 1)) {
			sortOrder = " ASC";
		}
		
		if ("firstName".equalsIgnoreCase(sortColumn)) {
			orderCols = "firstName "+ sortOrder +", lastName, ssn, startOfWeek"; 
		} 
		if ("lastName".equalsIgnoreCase(sortColumn)) {
			orderCols = "lastName "+ sortOrder +", firstName, ssn, startOfWeek";
		}
		if ("ssn".equalsIgnoreCase(sortColumn)) {
			orderCols = "ssn "+sortOrder+", lastName, firstName, startOfWeek";
		}
		if ("unions".equalsIgnoreCase(sortColumn)) {
			orderCols = "unions "+sortOrder+", lastName, firstName, ssn, startOfWeek";
		}
		if ("occupationCode".equalsIgnoreCase(sortColumn)) {
			orderCols = "occupationCode "+sortOrder+", lastName, firstName, ssn, startOfWeek";
		}
		if ("jobTitle".equalsIgnoreCase(sortColumn)) {
			orderCols = "jobTitle "+sortOrder+", lastName, firstName, ssn, startOfWeek";
		}
		if ("totalgross".equalsIgnoreCase(sortColumn)) {
			orderCols = "totalgross "+sortOrder+", lastName, firstName, ssn, startOfWeek";
		}
		if ("timecardHeaderId".equalsIgnoreCase(sortColumn)) {
			orderCols = "timecardHeaderId "+ sortOrder +",firstName, lastName, ssn, startOfWeek";
		}
        if ("errorsCount".equalsIgnoreCase(sortColumn)) {
            orderCols = "errorsCount "+sortOrder+", lastName, firstName, ssn, startOfWeek";
        }
        if ("warningsCount".equalsIgnoreCase(sortColumn)) {
            orderCols = "warningsCount "+sortOrder+", lastName, firstName, ssn, startOfWeek";
        }
		if (orderCols.isEmpty()) {
			orderCols = "lastName "+sortOrder+", firstName, ssn, startOfWeek";
		}
		
		if (lastName == null) {
		    lastName = "%";
		} else {
		    lastName = lastName + "%";
		}
		
		params.put("batchId", batchId);
		params.put("lastName", lastName);
		params.put("isShowFlagged", isShowFlagged);
		params.put("isShowErrored", isShowErrored);
		params.put("isShowNotes", isShowNotes);
		params.put("startIndex", startIndex);
		params.put("sortColumn", sortColumn);
		params.put("sortOrder", sortOrder);
		params.put("orderCols", orderCols);
		params.put("pageSize", pageSize);
		params.put("isClientUser", isClientUser);
		params.put("filterParams", filterParams);
		
		tcList = sessionTemplate.selectList("timecardSqlMap.getTimecardsList", params);
		return tcList;
	}



	@Override
	public TimecardHeaderDetailsDto getTimecardStatus(Long batchId, Integer isClientUser) {
		logger.info("TimecardDaoImpl -> getTimecardStatus batchId : "+batchId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("isClientUser ", isClientUser);
		return sessionTemplate.selectOne("timecardSqlMap.getTimecardStatus", params);
	}

	@Override
	public Integer approveBatch(Long batchId, Integer updateUser) {
		logger.info("TimecardDaoImpl -> approveBatch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("timecardSqlMap.approveBatch", params);
	}

	@Override
	public Integer reOpenBatch(Long batchId, Integer updateUser) {
		logger.info("TimecardDaoImpl -> reOpenBatch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("timecardSqlMap.reOpenBatch", params);
	}

	@Override
	public Integer submitBatch(Long batchId, Integer updateUser) {
		logger.info("TimecardDaoImpl -> submitBatch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("timecardSqlMap.submitBatch", params);
	}
	
	@Override
	public Integer submitInternalBatch(Long batchId, Integer updateUser) {
		logger.info("TimecardDaoImpl -> submitInternalBatch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("timecardSqlMap.submitInternalBatch", params);
	}
	
	@Override
	public Integer completeBatch(Long batchId, Integer updateUser) {
		logger.info("TimecardDaoImpl -> completeBatch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("timecardSqlMap.completeBatch", params);
	}
	
	@Override
	public Integer reviewBatch(Long batchId, Integer updateUser) {
		logger.info("TimecardDaoImpl -> reviewBatch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("timecardSqlMap.reviewBatch", params);
	}

	@Override
	public Integer deleteTimecards(Integer updateUser, String timecardHeaderIds, Integer isOverriden) {
		logger.info("TimecardDaoImpl -> deleteTimecards");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderIds", timecardHeaderIds);
		params.put("updateUser", updateUser);
		params.put("return", 0);
		params.put("isOverriden", isOverriden);
		return sessionTemplate.update("timecardSqlMap.deleteTimecards", params);
	}

	@Override
	public List<OccupationcodeComboDto> getOccupationCodeList(Integer projectEmployeeId) {
		logger.info("TimecardDaoImpl -> getOccupationCodeList");
		return sessionTemplate.selectList("timecardSqlMap.getOccupationCodeList", projectEmployeeId);
	}

	@Override
	public TimecardHeader saveOrUpdateTimecardHeader(TimecardHeader timecardHeader) {
		logger.info("TimecardDaoImpl -> saveOrUpdateTimecardHeader");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "TIMECARD", "saveOrUpdateTimecardHeader",timecardHeader.getUpdateUser().toString());
		try {
			TimecardHeader timecardHeader1 = entityManager.merge(timecardHeader);
			entityManager.flush();
			return timecardHeader1;
		}
		catch(Exception e) {
			 commonDao.saveAPILog(methodName, "TIMECARD", "Exception Message : "+ ExceptionUtils.getStackTrace(e), timecardHeader.getUpdateUser().toString());
			 throw e;
		}
	}

	@Override
	public TimecardHeader getTimecardHeaderById(Long timecardHeaderId) {
		logger.info("TimecardDaoImpl -> getTimecardHeaderById");
		return entityManager.find(TimecardHeader.class, timecardHeaderId);
	}

	@Override
	public void updateTimecardHeaderProjectEmployeeId(Long timecardHeaderId, int projectEmployeeId, int eorEmployeeId, int updateUser) {
		logger.info("TimecardDaoImpl -> updateTimecardHeaderProjectEmployeeId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("projectEmployeeId", projectEmployeeId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("updateUser", updateUser);
		sessionTemplate.update("timecardSqlMap.updateTimecardHeaderProjectEmployeeId", params);
		return;
	}

	@Override
	public Integer moveTimecardsToOtherBatch(String timecardHeaderIds, Long targetBatchId, Integer updateUser) {
		logger.info("TimecardDaoImpl -> moveTimecardsToOtherBatch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderIds", timecardHeaderIds);
		params.put("targetBatchId", targetBatchId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("timecardSqlMap.moveTimecardsToOtherBatch", params);
	}

	@Override
	public List<BatchComboDto> getTargetBatchList(Integer isClientUser,Integer projectId, String batchType, Long batchId) {
		logger.info("TimecardDaoImpl -> getTargetBatchList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("isClientUser", isClientUser);
		params.put("projectId", projectId);
		params.put("batchType", batchType);
		params.put("batchId", batchId);
		return sessionTemplate.selectList("timecardSqlMap.getTargetBatchList", params);
	}

	@Override
	public SagTypeDto checkHavingSagTimecards(Long targetBatchId, Long sourceBatchId) {
		logger.info("TimecardDaoImpl -> checkHavingSagTimecards");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("targetBatchId", targetBatchId);
		params.put("sourceBatchId", sourceBatchId);
		return sessionTemplate.selectOne("timecardSqlMap.checkHavingSagTimecards", params);
	}

	@Override
	public void changeLocation(String timecardHeaderIds, Integer targetLocationId , Integer targetProjectLocationId, String targetWorkState, Integer updateUser) {
		logger.info("TimecardDaoImpl -> changeLocation");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderIds", timecardHeaderIds);
		params.put("targetLocationId", targetLocationId);
		params.put("targetProjectLocationId", targetProjectLocationId);
		params.put("updateUser", updateUser);
		params.put("targetWorkState", targetWorkState);
		sessionTemplate.update("timecardSqlMap.changeLocationForTimecardHeader", params);
		sessionTemplate.update("timecardSqlMap.changeLocationForTimecardDay", params);
		sessionTemplate.update("timecardSqlMap.changeLocationForTimecardGross", params);
	}

	@Override
	public void updateHomestateLocationAfterMatch(Long timecardHeaderId, Integer locationId, Integer projectLocationId, String workState, Integer updateUser) {
		logger.info("TimecardDaoImpl -> updateHomestateLocationAfterMatch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("locationId", locationId);
		params.put("projectLocationId", projectLocationId);
		params.put("workState", workState);
		params.put("updateUser", updateUser);
		sessionTemplate.update("timecardSqlMap.updateHomestateLocationForTimecardHeader", params);
		sessionTemplate.update("timecardSqlMap.updateHomestateLocationForTimecardDay", params);
		sessionTemplate.update("timecardSqlMap.updateHomestateLocationForTimecardGross", params);
	}

	@Override
	public List<LookupEmployeeData> getLookupEmployeeSearchList(final String sscn, final String lastName, final String firstName, final Integer projectId, final int isVenue) {
		logger.info("TimecardDaoImpl -> getLookupEmployeeSearchList");
		List<LookupEmployeeData> employeeSearchList = new ArrayList<LookupEmployeeData>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("lastName", lastName);
		params.put("firstName", firstName);
		params.put("projectId", projectId);
		
		if (isVenue == 1) {
			params.put("ssn", sscn + ApplicationConstants.PERCENT);
			employeeSearchList = sessionTemplate.selectList("timecardSqlMap.getLookupEmployeeSearchListForVenue", params);
		} else {
			params.put("ssn", sscn);
			employeeSearchList = sessionTemplate.selectList("timecardSqlMap.getLookupEmployeeSearchList", params);
		}
		return employeeSearchList;
	}
	
	@Override
	public List<TimecardDto> getBatchStatus(Long batchId) {
		logger.info("TimecardDaoImpl -> getBatchStatus");
		List<TimecardDto> batchStatusList = new ArrayList<TimecardDto>();
		batchStatusList = sessionTemplate.selectList("timecardSqlMap.getBatchStatus", batchId);
		return batchStatusList;
	}

	@Override
	public Integer rejectBatch(Long batchId, Integer updateUser) {
		logger.info("TimecardDaoImpl -> reviewBatch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("timecardSqlMap.rejectBatch", params);
	}

	@Override
	public List<ETCProjectAdminDataDto> rejectEtcBatch(Long batchId, Integer updateUser) throws Exception {
		logger.info("TimecardDaoImpl -> rejectEtcBatch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		sessionTemplate.update("timecardSqlMap.rejectEtcBatch", params);
		return getProjectAdminDataDtoList(batchId);
	}
	
	private List<ETCProjectAdminDataDto> getProjectAdminDataDtoList(Long batchId) throws Exception {
		List<ETCProjectAdminDataDto> projectdto = new ArrayList<ETCProjectAdminDataDto>();
		Connection con = getEtcDBConnection();
		Statement stmt = null;
		CallableStatement cstmt = null;
		ResultSet resultSet = null;
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String environmentName = resource.getString("serverEnvironment");
		try {
			//update ETC Batch Status
			stmt = con.createStatement();
			StringBuilder sbldr = new StringBuilder(); 
			sbldr.append( " UPDATE Batch " );
			sbldr.append( " SET BatchStatus = 'Open' " ); 
			sbldr.append( " WHERE CapsPayBatchID = "+batchId); 
			stmt.executeUpdate(sbldr.toString());
			//get project admin and timecard approver emails 
			StringBuilder strBuild = new  StringBuilder();
			strBuild.append("select BatchId from Batch where CapsPayBatchID = ").append(batchId);
			String nonProdRejectEtcBatchEmail = environment.getProperty("NON_PROD_REJECT_ETC_BATCH_EMAIL");
			if (nonProdRejectEtcBatchEmail != null
					|| StringUtils.isNotBlank(nonProdRejectEtcBatchEmail)) {
				ETCProjectAdminDataDto etcProjectAdminDataDto = new ETCProjectAdminDataDto();
				etcProjectAdminDataDto.setProjectadminemail(nonProdRejectEtcBatchEmail);
				 resultSet =stmt.executeQuery(strBuild.toString());
				while(resultSet.next()) {
					etcProjectAdminDataDto.setEtcBatchId(resultSet.getLong("BatchId"));
				}
				projectdto.add(etcProjectAdminDataDto);
			} else {
				String sql = "{call dbo.usp_getBatchWorkFlowApprovers (?)}"; 
				  cstmt = con.prepareCall(sql);
				 			cstmt.setLong(1, batchId);
				 resultSet =cstmt.executeQuery();
				while (resultSet.next()) {
					ETCProjectAdminDataDto etcProjectAdminDataDto = new ETCProjectAdminDataDto();
					etcProjectAdminDataDto.setProjectadminemail(resultSet.getString("ApproverEmail"));
					etcProjectAdminDataDto.setEtcBatchId(resultSet.getLong("BatchID"));
					projectdto.add(etcProjectAdminDataDto);
				}
			}
			
			if(!(projectdto.isEmpty())) {
				if(environmentName != null && (environmentName.equalsIgnoreCase("TEST") || 
						environmentName.equalsIgnoreCase("DEV")||
						environmentName.equalsIgnoreCase("STAGE")||
						environmentName.equalsIgnoreCase("INT-UAT"))){
					projectdto.get(0).setSubject("in " +environmentName);
				}else {
					projectdto.get(0).setSubject("");
				}
			}	
		} catch (SQLException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}finally {
			try {
				if(resultSet != null) {
					resultSet.close();
				}
				if(stmt != null) {
					stmt.close();
				}
				if(cstmt != null) {
					cstmt.close();
				}
				if(con != null) {
					con.close();
				}
			} catch (SQLException e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
		}
		return projectdto;
	}

	private  Connection getEtcDBConnection() throws Exception {
		Connection conn = null;
		try {
			String dburl = "jdbc:jtds:sqlserver://"+environment.getProperty("ETC_DB_URL");
			Class.forName(environment.getProperty("JDBC_DRIVER"));
			conn = DriverManager.getConnection(dburl, environment.getProperty("ETC_USER"),
					environment.getProperty("ETC_PASS"));
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw new Exception(ApplicationConstants.ETC_DB_ERROR);
		}
		return conn;
	}
	@Override
	public Integer getTimecardsWithNullEorEmployee(Long batchId) {
		logger.info("TimecardDaoImpl -> getTimecardsWithNullEorEmployee");
		return sessionTemplate.selectOne("timecardSqlMap.getTimecardsWithNullEorEmployee", batchId);
	}

	@Override
	public void updateTchOccupation(Integer occupationId, Integer updateUser, Long timecardHeaderId) {
		logger.info("TimecardDaoImpl -> updateTchOccupation");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("occupationId", occupationId);
		params.put("updateUser", updateUser);
		params.put("timecardHeaderId", timecardHeaderId);
		sessionTemplate.update("timecardSqlMap.updateTchOccupation", params);
	}
	
	@Override
	public List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId, Long batchId) {
		logger.info("TimecardDaoImpl -> getMessagesOrWarnings");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("invoiceGroupId", invoiceGroupId);
		return sessionTemplate.selectList("timecardSqlMap.getMessagesOrWarnings", params);
	}
	
	@Override
	public List<TimeCardMessageDto> getErrorsListForBatch(Long batchId) {
		logger.info("TimecardDaoImpl -> getErrorsListForBatch");
		return sessionTemplate.selectList("timecardSqlMap.getErrorsListForBatch", batchId);
	}
	
	@Override
	public List<TimeCardMessageDto> getWarningListForBatch(Long batchId) {
		logger.info("TimecardDaoImpl -> getWarningListForBatch");
		return sessionTemplate.selectList("timecardSqlMap.getWarningListForBatch", batchId);
	}
	
	@Override
	public ClientUserEmailDto getBatchDetails(Long batchId) {
		logger.info("TimecardDaoImpl -> getBatchDetails");
		return sessionTemplate.selectOne("timecardSqlMap.getBatchDetails", batchId);
	}
	
	@Override
	public List<ApproveBatchDto> getBatchErrors(Long batchId) {
		logger.info("TimecardDaoImpl -> getBatchErrors");
		List<ApproveBatchDto> errorList = new ArrayList<ApproveBatchDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		errorList = sessionTemplate.selectList("timecardSqlMap.getBatchErrors", params);
		return errorList;
	}
	
	@Override
	public void updateSubmittedDateInBatch(Long batchId) {
		logger.info("TimecardDaoImpl -> updateSubmittedDateInBatch");
		sessionTemplate.update("timecardSqlMap.updateSubmittedDateInBatch", batchId);
	}

	@Override
	public List<EorEmployeeCloneSSNListDto> getSSNListForCloneTimecards(String sscn, Integer eorId) {
		logger.info("TimecardDaoImpl -> getSSNListForCloneTimecards");
		List<EorEmployeeCloneSSNListDto> eorEmployeeCloneSSNList = new ArrayList<EorEmployeeCloneSSNListDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("ssn", sscn);
		params.put("eorId", eorId);
		eorEmployeeCloneSSNList = sessionTemplate.selectList("timecardSqlMap.getSSNListForCloneTimecards", params);
		return eorEmployeeCloneSSNList;
	}

	@Override
	public List<TimecardHeader> cloneTimecards(Long timecardHeaderId, String eorEmployeeIds, Integer updateUser) {
		logger.info("TimecardDaoImpl -> cloneTimecards");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("eorEmployeeIds", eorEmployeeIds);
		params.put("updateUser", updateUser);
		params.put("errorMsg", "");
		
		List<TimecardHeader> clonedTimecards = sessionTemplate.selectList("timecardSqlMap.cloneTimecards", params);
		return clonedTimecards;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	public Integer getHomePlanContract(Integer unionlocalId, Integer eorEmployeeId) {
		logger.info("TimecardDaoImpl -> getHomePlanContract");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("unionlocalId", unionlocalId);
		params.put("eorEmployeeId", eorEmployeeId);
		return sessionTemplate.selectOne("timecardSqlMap.getHomePlanContract", params);
	}

	public Integer isHomePlanContract(Integer contractId) {
		logger.info("TimecardDaoImpl -> isHomePlanContract");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractId", contractId);
		return sessionTemplate.selectOne("timecardSqlMap.isHomePlanContract", params);
	}
	
	@Override
	public String  checkBatchIsAdjustment(Long batchId) {
		logger.info("TimecardDaoImpl -> checkBatchIsAdjustment");
		return sessionTemplate.selectOne("timecardSqlMap.checkBatchIsAdjustment", batchId);
	}
	
	@Override
	public void updatePayrollSourceForETCBatch(Long batchId) {
		logger.info("TimecardDaoImpl -> updatePayrollSourceForETCBatch");
		sessionTemplate.update("timecardSqlMap.updatePayrollSourceForETCBatch", batchId);
	}

	@Override
	public String getPayrollSourcePackageId(Long batchId) {
		logger.info("TimecardDaoImpl -> getPayrollSourcePackageId");
		return sessionTemplate.selectOne("timecardSqlMap.getPayrollSourcePackageId", batchId);
	}
	
	@Override
	public List<AutomationInput> getUnprocessedPayrollIds() {
		logger.info("TimecardDaoImpl -> getUnprocessedPayrollIds");
		return sessionTemplate.selectList("timecardSqlMap.getUnprocessedPayrollIds");
	}
	
	@Override
	public Integer uploadReviewTimecardFile(String newFileName, Long batchId, Integer createdBy, String fileType, String sourceType, String processType,String exceptionMessage) {		
		logger.info("TimecardDaoImpl -> uploadReviewTimecardFile" + batchId);
		Integer fileInputId;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("newFileName", newFileName);
		params.put("batchId", batchId);
		params.put("createdBy", createdBy);
		params.put("fileType", fileType);
		params.put("sourceType", sourceType);
		params.put("processType", processType);
		params.put("exceptionMessage", exceptionMessage);
		//TO DO handle Exception
		fileInputId = sessionTemplate.selectOne("timecardSqlMap.uploadReviewTimecardFile", params);
		return fileInputId;
	}
	
	@Override
	public Integer reOpenCancelledBatch(Long batchId, Integer updateUser) {
		logger.info("TimecardDaoImpl -> reOpenCancelledBatch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("timecardSqlMap.reOpenCancelledBatch", params);
	}

	@Override
	public List<FileInputDto> getTcReviewBatchFileReferenceId(Long batchId) {
		logger.info("TimecardDaoImpl -> getTcReviewBatchFileReferenceId");
		return sessionTemplate.selectList("timecardSqlMap.getTcReviewBatchFileReferenceId", batchId);
	}

	public void updatingIsCalcError(String ssn, Long batchId, Integer updateUser, String fileKeys) {
		logger.info("TimecardDaoImpl -> updatingIsCalcError");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("ssn", ssn);
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		params.put("fileKeys", fileKeys);
		sessionTemplate.selectOne("timecardSqlMap.updatingIsCalcError", params);
	}
	
	@Override
	public List<CrewTimecardHeaderDto> checkJobTitleExpiry(Long timecardHeaderId) {
		return sessionTemplate.selectList("timecardSqlMap.checkJobTitleExpiry", timecardHeaderId);
	}
	
	@Override
	public List<CrewTimecardHeaderDto> checkJobTitleExpiryForHourCard(Long timecardHeaderId) {
		return sessionTemplate.selectList("timecardSqlMap.checkJobTitleExpiryForHourCard", timecardHeaderId);
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRED)
	public void updateIsCalcError(Long timecardHeaderId) {
		sessionTemplate.update("timecardSqlMap.updateIsCalcError", timecardHeaderId);
	}
	
	@Override
	public Map<String, Integer> isBatchesValid(Long targetBatchId, Long sourceBatchId, String timecardHeaderIds) {
		Map<String, Object> params = new HashMap<String, Object>();
		Map<String, Integer> result = new HashMap<String, Integer>();
		params.put("targetBatchId", targetBatchId);
		params.put("sourceBatchId", sourceBatchId);
		params.put("timecardHeaderIds", timecardHeaderIds);
		result = sessionTemplate.selectOne("timecardSqlMap.isValidTargetBatch", params);
		return result;
	}
	
	@Override
	public List<Map<String, Object>> getTimcardDetails( Long timecardHeaderId,Integer outputId) {
		Map<String, Object> params = new HashMap<String, Object>();
		List<Map<String, Object>> tcDetails = new ArrayList<Map<String, Object>>();
		params.put("timecardHeaderId",timecardHeaderId);
		params.put("outputId",outputId);
		tcDetails = sessionTemplate.selectList("timecardSqlMap.getTimcardDetails", params);
		return tcDetails;
	}

	@Override
	public Integer getTimecardCountByTimecardHeaderId(Long batchId, String timecardHedaerIds) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("timecardHedaerIds",timecardHedaerIds);
		return sessionTemplate.selectOne("timecardSqlMap.getTimecardCountByTimecardHeaderId", params);

	}

	@Override
	public Integer validateTimecardHeaderId(Long timecardHeaderId){
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("timecardHeaderId",timecardHeaderId);
		return sessionTemplate.selectOne("timecardSqlMap.validateTimecardHeaderId", param);

	}

	@Override
	public List<Map<String, Object>> getTimecardDetailsByBatchId(Long timecardHeaderId,Integer outputId) {
		List<Map<String, Object>> tcDetails = new ArrayList<Map<String, Object>>();
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("timecardHeaderId",timecardHeaderId);
		param.put("outputId",outputId);
		tcDetails = externalRSessionTemplate.selectList("timecardSqlMap.getTimecardDetailsByBatchId", param);
		return tcDetails;
	}
	
	@Override
	public ClientUserEmailDto getBatchDetailsForClientAdmin(Long batchId, Integer userId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("userId", userId);
		return sessionTemplate.selectOne("timecardSqlMap.getBatchDetailsForClientAdmin", params);
	}

	@Override
	public Integer isFileUploaded(Long batchId) {
		return sessionTemplate.selectOne("timecardSqlMap.isFileUploaded", batchId);

	}

	@Override
	public Integer getFileInputIdByFileName(String fileName) throws Exception {
		logger.info("TimecardDaoImpl -> getFileInputIdByFileName" + fileName);
		return sessionTemplate.selectOne("timecardSqlMap.getFileInputIdByFileName", fileName);
	}
	public void saveTimecardHeader(TimecardHeader timecardHeader) {
		entityManager.merge(timecardHeader);
	}

	@Override
	public Integer getGrossOccupationId(Long timecardHeaderId) {
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("timecardHeaderId", timecardHeaderId);
		Integer occupationId = sessionTemplate.selectOne("timecardSqlMap.getGrossOccupationId", param);
		return occupationId;
	}
	@Override
	public void updateTchOccupationId(Long timecardHeaderId, Integer occupationId) {
		TimecardHeader timecardHeader = entityManager.find(TimecardHeader.class, timecardHeaderId);
		timecardHeader.setOccupationId(occupationId);
		entityManager.merge(timecardHeader);
	}

	@Override
	public List<Integer> getTimecardHeaderIdByBatchId(Long batchId){
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("batchId",batchId);
		return sessionTemplate.selectList("timecardSqlMap.getTimecardHeaderIdByBatchId", param);

	}

	@Override
	public void updateExistingMessagesForTimecard(Long timecardHeaderId) {
		sessionTemplate.selectOne("timecardSqlMap.updateExistingMessagesForTimecard", timecardHeaderId);
	}

	@Override
	public InheritMpApprovedStatusDto getInheritMpApprovedStatus(Integer batchId) {
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("batchId",batchId);
		return sessionTemplate.selectOne("timecardSqlMap.getInheritMpApprovedStatus", batchId);
	}

	@Override
	public Integer getis111MpValue(Long timecardHeaderId) {
		return sessionTemplate.selectOne("timecardSqlMap.getis111MpValue", timecardHeaderId);
	}

	@Override
	public Integer getisContractMPRuleIs111MpApproved(Integer contractId) {
		return sessionTemplate.selectOne("timecardSqlMap.getisContractMPRuleIs111MpApproved", contractId);
	}

	@Override
	public String getExternalReferenceIdByTimecardHeaderId(Long timecardHeaderId){
		Map<String, Object> param = new HashMap<String, Object>();
		param.put("timecardHeaderId",timecardHeaderId);
		return sessionTemplate.selectOne("timecardSqlMap.getExternalReferenceIdByTimecardHeaderId", param);
	}
}