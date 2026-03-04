package com.capspay.dao.reports.impl;

import java.text.ParseException;
import java.time.Duration;
import java.time.Instant;
import java.util.*;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dto.reports.HotBudgetDto;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.lang3.StringUtils;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.dto.reports.DynamicQueries;
import com.capspay.dto.reports.ParamsComboDto;
import com.capspay.dto.reports.PointZeroDto;
import com.capspay.dto.reports.ReportAuditDto;
import com.capspay.dto.reports.ReportParamsDto;
import com.capspay.dto.reports.SubmitReportAuditDto;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.model.reports.SubmitReportAudit;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;

@Repository
public class SubmitReportDaoImpl extends ConcurrencyControllServiceUtility implements SubmitReportDao {

	public static final Logger logger = LoggerFactory.getLogger(SubmitReportDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Autowired
	private SqlSessionTemplate rptSessionTemplate;

    @Autowired
    private SqlSessionTemplate submitRptSessionTemplate;
	
	@Autowired
	CommonDao commonDao;
	

	@Override
	public List<ReportComboDto> getSubmitReportComboList() {
		logger.info("SubmitReportDaoImpl -> getSubmitReportComboList");
		List<ReportComboDto> reportComboList = new ArrayList<ReportComboDto>();
		reportComboList = sessionTemplate.selectList("reportSqlMap.getSubmitReportComboList");
		return reportComboList;
	}

	@Override
	public List<ReportParamsDto> getSubmitReportParams(String reportCode) {
		logger.info("SubmitReportDaoImpl -> getSubmitReportParams");
		List<ReportParamsDto> reportParamsList = new ArrayList<ReportParamsDto>();
		try {
			reportParamsList = sessionTemplate.selectList("reportSqlMap.getSubmitReportParams", reportCode);
			
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
		return reportParamsList;
	}

	@Override
	public List<ParamsComboDto> populateReportParamCombo(String sourceTable, String sourceDisplayValue, String sourceReportValue, String reportCode, String filter, String searchValue, String parameterId, Integer eorId) throws Exception {
		List<ParamsComboDto> paramsComboDtos = new ArrayList<ParamsComboDto>();
		List<ParamsComboDto> detailParamsComboDtos = new ArrayList<ParamsComboDto>();
		String defaultValue = null; 
		try {
			Map<String,Object> prm=new HashMap<String,Object>();
			prm.put("reportCode",reportCode);
			prm.put("prmID",parameterId);

			String sourceSql=null;
			String defaultSql=null;
			
			List<DynamicQueries> sql=rptSessionTemplate.selectList("reportSqlMap.getSqlQuery", prm);
		
			if(sql.get(0)== null)
			{
				sourceSql = ApplicationConstants.EMPTY_STRING;
				defaultSql= ApplicationConstants.EMPTY_STRING;
			}
			else
			{
				sourceSql=CommonUtil.nullCheck(sql.get(0).getSourceSql());
				defaultSql=CommonUtil.nullCheck(sql.get(0).getDefaultSql());
			}
			
			if (StringUtils.isBlank(sourceSql)) {
				List<ReportParamsDto> reportParamsDtos = this.getSubmitReportParams(reportCode);
				for(ReportParamsDto reportParamsDto: reportParamsDtos) {
				 if(reportParamsDto.getSourceTable()!=null && reportParamsDto.getSourceTable().equalsIgnoreCase(sourceTable) && reportParamsDto.getSourceReportValue()!=null && reportParamsDto.getSourceReportValue().equalsIgnoreCase(sourceReportValue) && 
								reportParamsDto.getSourceDisplayValue()!=null && reportParamsDto.getSourceDisplayValue().equalsIgnoreCase(sourceDisplayValue)) {
				String[] displayCols = sourceDisplayValue.split(",");
				StringBuffer sourceDisplayValueParam = new StringBuffer(" COALESCE(t1.").append(displayCols[0]).append(",'') ");
				StringBuffer searchValueParam = new StringBuffer("AND ( t1.").append(displayCols[0]).append(" LIKE '%").append(searchValue).append("%' ");
				StringBuffer orderBy = new StringBuffer(" t1.").append(displayCols[0]);

				if (displayCols.length > 1) {
					sourceDisplayValueParam.insert(0, "CONCAT(");
					for (int i = 1; i < displayCols.length; i++) {
						sourceDisplayValueParam.append(", ' - ', COALESCE(t1.").append(displayCols[i]).append(",'') ");
						searchValueParam.append(" OR t1.").append(displayCols[i]).append(" LIKE '%").append(searchValue).append("%' ");
						orderBy.append(", t1.").append(displayCols[i]);
					}
					sourceDisplayValueParam.append(" ) ");
				}
				searchValueParam.append(" ) ");
				
				// For Office Parameter
				if (sourceTable != null && sourceTable.equals("ax_office") && sourceDisplayValueParam != null && sourceDisplayValueParam.toString().contains("Process_Center_Name")) {
					sourceDisplayValueParam = new StringBuffer("CONCAT(COALESCE(t1.Office_abrev, '')," + "' - '," + " COALESCE(t1.Process_Center_Name,''))");
				}
				
				//For State Parameter
				if (sourceTable != null && sourceTable.equals("su_location") && sourceDisplayValueParam != null && sourceDisplayValueParam.toString().contains("loc_state")) {
					searchValueParam.append("AND loc_state != '' ");
				}
				//For Vendor Parameter
				if (sourceTable != null && sourceTable.equals("pr_vendor") && sourceDisplayValueParam != null && sourceDisplayValueParam.toString().contains("am_vendor_no")) {
					searchValueParam = new StringBuffer("AND ( t1.").append(displayCols[0]).append(" LIKE '").append(searchValue).append("%' ) ");
				}
				
				Map<String, Object> params = new HashMap<String, Object>();
				params.put("sourceReportValue", sourceReportValue);
				params.put("sourceDisplayValue", sourceDisplayValueParam);
				params.put("searchValue", searchValueParam);
				params.put("orderBy", sourceDisplayValueParam);
				params.put("sourceTable", "CapsPay." + sourceTable);
				params.put("eorId", eorId);
				
				if (StringUtils.isBlank(searchValue)) {
					if (sourceTable.equals("pr_vendor")) {
						paramsComboDtos = sessionTemplate.selectList("reportSqlMap.getSqlDataLimit", params);
					} else {
						paramsComboDtos = sessionTemplate.selectList("reportSqlMap.getSqlData", params);
					}
				} else {
					if (sourceTable.equals("pr_vendor")) {
						paramsComboDtos = sessionTemplate.selectList("reportSqlMap.getSqlDataLimit", params);
					} else {
						searchValueParam = new StringBuffer("AND cl.client_id").append(" IN (").append(searchValue).append(") ");
						params.put("searchValue", searchValueParam);
						paramsComboDtos = sessionTemplate.selectList("reportSqlMap.getProjectDataBasedOnClient", params);
					}
				}
			 break;	
			}
		    }
			} else {
			//	ReportParamsDto params = new ReportParamsDto();
			//	params.setSourceSql(sourceSql);
				Map<String,Object> sourceParam=new HashMap<String,Object>();
				sourceParam.put("reportCode",reportCode);
				sourceParam.put("prmID",parameterId);
				sourceParam.put("resultType",ApplicationConstants.Source);
				paramsComboDtos = sessionTemplate.selectList("reportSqlMap.getSourceParamValues", sourceParam);
				
				if (StringUtils.isNotBlank(defaultSql)) {
					ParamsComboDto paramsCombo = new ParamsComboDto();
					for (ParamsComboDto paramsComboDto : paramsComboDtos) {
						paramsCombo = new ParamsComboDto();
						BeanUtils.copyProperties(paramsCombo, paramsComboDto);
					//	ReportParamsDto defaultParam = new ReportParamsDto();
					//	defaultParam.setDefaultSql(defaultSql);
						Map<String,Object> defaultParam=new HashMap<String,Object>();
						defaultParam.put("reportCode",reportCode);
						defaultParam.put("prmID",parameterId);
						defaultParam.put("resultType",ApplicationConstants.Default);
						defaultValue = sessionTemplate.selectOne("reportSqlMap.getDefaultParamValues", defaultParam);
						paramsCombo.setDefaultValue(defaultValue);
						detailParamsComboDtos.add(paramsCombo);
					}
					paramsComboDtos.removeAll(paramsComboDtos);
					paramsComboDtos.addAll(detailParamsComboDtos);
				}
				
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

		return paramsComboDtos;
	}
	@Override
	public List<ParamsComboDto> populateReportParam(Integer reportId, String searchValue, Integer parameterId, Integer eorId) throws Exception {
		List<ParamsComboDto> paramsComboDtos = new ArrayList<ParamsComboDto>();
		List<ParamsComboDto> detailParamsComboDtos = new ArrayList<ParamsComboDto>();
		String defaultValue = null; 
		try {
			Map<String,Object> prm=new HashMap<String,Object>();
			prm.put("reportId",reportId);
			prm.put("parameterId",parameterId);

			String sourceSql=null;
			String defaultSql=null;
			
			List<DynamicQueries> sql=rptSessionTemplate.selectList("reportSqlMap.getSqlQuery", prm);
		
			if(sql.get(0)== null)
			{
				sourceSql = ApplicationConstants.EMPTY_STRING;
				defaultSql= ApplicationConstants.EMPTY_STRING;
			}
			else
			{
				sourceSql=CommonUtil.nullCheck(sql.get(0).getSourceSql());
				defaultSql=CommonUtil.nullCheck(sql.get(0).getDefaultSql());
			}
			if (StringUtils.isBlank(sourceSql)) {
				if (searchValue.matches("[0-9',]*")) {
					Map<String, Object> params = new HashMap<String, Object>();
			           params.put("reportId", reportId);
			           params.put("searchValue", searchValue);
			           params.put("parameterId", parameterId);
			           params.put("eorId", eorId);
			           paramsComboDtos = sessionTemplate.selectList("reportSqlMap.getReportParamCombo", params);
				}else {
					throw new Exception(ApplicationConstants.INTERNAL_ERROR);
				}
		           
			} else {
					Map<String,Object> sourceParam=new HashMap<String,Object>();
					sourceParam.put("reportId",reportId);
					sourceParam.put("parameterId",parameterId);
					sourceParam.put("resultType",ApplicationConstants.Source);
					paramsComboDtos = sessionTemplate.selectList("reportSqlMap.getSourceParamValues", sourceParam);
					
					if (StringUtils.isNotBlank(defaultSql)) {
						ParamsComboDto paramsCombo = new ParamsComboDto();
						for (ParamsComboDto paramsComboDto : paramsComboDtos) {
							paramsCombo = new ParamsComboDto();
							BeanUtils.copyProperties(paramsCombo, paramsComboDto);
							Map<String,Object> defaultParam=new HashMap<String,Object>();
							defaultParam.put("reportId",reportId);
							defaultParam.put("parameterId",parameterId);
							defaultParam.put("resultType",ApplicationConstants.Default);
							defaultValue = sessionTemplate.selectOne("reportSqlMap.getDefaultParamValues", defaultParam);
							paramsCombo.setDefaultValue(defaultValue);
							detailParamsComboDtos.add(paramsCombo);
						}
						paramsComboDtos.removeAll(paramsComboDtos);
						paramsComboDtos.addAll(detailParamsComboDtos);
					}
					
				}
	} catch (Exception e) {
		logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		throw e;
	}
		return paramsComboDtos;
	}

	@Override
	public ReportComboDto getReportById(int reportId) {
		logger.info("SubmitReportDaoImpl -> getReportById");
		return (ReportComboDto) sessionTemplate.selectOne("reportSqlMap.getReportById", reportId);
	}
	
	@Override
	public ReportComboDto getReportByDiskFormat(String diskFormat) {
		logger.info("SubmitReportDaoImpl -> getReportByDiskFormat");
		return (ReportComboDto) sessionTemplate.selectOne("reportSqlMap.getReportByDiskFormat", diskFormat);
	}

	@Override
	public ReportComboDto getChildReportById(int reportId) {
		logger.info("SubmitReportDaoImpl -> getChildReportById");
		return sessionTemplate.selectOne("reportSqlMap.getChildReportById", reportId);

	}

	@Override
	public ReportComboDto getClientDiskReport(String invoiceNumber, String eorId) {
		logger.info("SubmitReportDaoImpl -> getClientDiskReport");
		ReportComboDto report = new ReportComboDto();
		try {
			Map<String, String> parameters = new HashMap<String, String>();
			parameters.put("invoiceNum", invoiceNumber);
			parameters.put("eorId", eorId);

			List<Object> selectList = sessionTemplate.selectList("reportSqlMap.getClientDiskReport", parameters);
			if (selectList.size() > 0) {
				report = (ReportComboDto) selectList.get(0);
			} else {
				report = null;
			}

		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return report;

	}

	@Override
	public SubmitReportAuditDto getSubmitAuditRowById(Integer auditReportId) {
		logger.info("SubmitReportDaoImpl -> getAuditRowById");
		return sessionTemplate.selectOne("reportAuditSqlMap.getSubmitAuditRowById", auditReportId);
	}
	
	@Override
	public SubmitReportAuditDto getAuditRowById(Integer auditReportId) {
		logger.info("SubmitReportDaoImpl -> getAuditRowById");
		return sessionTemplate.selectOne("reportAuditSqlMap.getAuditRowById", auditReportId);
	}
	
	
	@Override
	public SubmitReportAudit getAuditRowByIdForSubmitReports(Integer auditReportId) {
		logger.info("SubmitReportDaoImpl -> getAuditRowById");
		SubmitReportAudit auditRow = null;
		try {
			List<Object> selectList = sessionTemplate.selectList("reportAuditSqlMap.getAuditRowByIdForSubmitReports", auditReportId);
			if (selectList.size() > 0) {
				auditRow = (SubmitReportAudit) selectList.get(0);
			}
		} catch (Exception ex) {
			logger.error(ex.getLocalizedMessage());
			logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
			throw ex;
		}
		return auditRow;
	}

	@Override
	public void removeAuditRowById(Map<String, String> deleteParams) {
		logger.info("SubmitReportDaoImpl -> getAuditRowById");
		try {
			sessionTemplate.update("reportAuditSqlMap.deleteRowById", deleteParams);
		} catch (Exception ex) {
			logger.info(ex.getLocalizedMessage());
			logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
			throw ex;
		}

	}
	@Override
	public Integer setInvoiceStatus(Long invoiceGroupId, String status) {
		logger.info("SubmitReportDaoImpl -> setInvoiceStatus");
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("invoiceGroupId", invoiceGroupId);
		parameters.put("status", status);
		return sessionTemplate.update("preInvoiceAuditSqlMap.setInvoiceStatus", parameters);
		
	}
	@Override
	public Integer getReportAuditIdByFuzzyName(String fuzzyName){
		logger.info("SubmitReportDaoImpl -> getReportAuditIdByFuzzyName");
		Integer abc = sessionTemplate.selectOne("preInvoiceAuditSqlMap.getAuditRowByFuzzyName", fuzzyName);
		return abc;
	}
	
	@Override
	public ReportAuditDto getReportAuditDataByFuzzyName(String fuzzyName){
		logger.info("SubmitReportDaoImpl -> getReportAuditDataByFuzzyName");
		ReportAuditDto abc = sessionTemplate.selectOne("preInvoiceAuditSqlMap.getAuditDataByFuzzyName", fuzzyName);
		return abc;
	}

	@Override
	public ReportGroupAutomationDetailDto getAutomatedReportByName(String automatedReportName) {
		ReportGroupAutomationDetailDto automatedReport = null;
		try {
			automatedReport = sessionTemplate.selectOne("reportSqlMap.getReportGroupAutomationDetailByName", automatedReportName);
		} catch (Exception e){
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getLocalizedMessage());
			throw e;
		}
		return automatedReport;
	}

	@Override
	public Integer getBatchEntryAuditRowByFuzzyName(String fuzzyName) {
		logger.info("SubmitReportDaoImpl -> getBatchEntryAuditRowByFuzzyName");
		Integer batchEntryAuditId = sessionTemplate.selectOne("preInvoiceAuditSqlMap.getBatchEntryAuditRowByFuzzyName", fuzzyName);
		return batchEntryAuditId;
	}

	@Override
	public List<PointZeroDto> getPointZeroData(int batchId) {
		logger.info("SubmitReportDaoImpl -> getPointZeroData");
		return sessionTemplate.selectList("reportSqlMap.getPointZeroData", batchId);
	}
	
	@Override
	public Integer getCheckStubReportId (Long checkNumber) {
		logger.info("SubmitReportDaoImpl -> getCheckStubReportId");
		return sessionTemplate.selectOne("reportSqlMap.getCheckStubReportId", checkNumber);
	}
	
	@Override
	public Integer getReportId (String reportCode) {
		logger.info("SubmitReportDaoImpl -> getReportId");
		return sessionTemplate.selectOne("reportSqlMap.getReportId", reportCode);
	}
	
	@Override
	public String getBatchEntryAuditReportName (Integer projectId) {
		logger.info("SubmitReportDaoImpl -> getBatchEntryAuditReportName");
		return sessionTemplate.selectOne("reportSqlMap.getBatchEntryAuditReportName", projectId);
	}
	
	@Override
	public List<String> getInvoiceNumberByIg(Long invoiceGroupId) {
		logger.info("SubmitReportDaoImpl -> getInvoiceNumberByIg" + " Invoice Group Id " + invoiceGroupId);
		return sessionTemplate.selectList("reportSqlMap.getInvoiceNumberByIg", invoiceGroupId);
	}
	
	@Override
	public void updateBatchInvoiceOffice(Long invoiceGroupId) {
		//logger.info("SubmitReportDaoImpl -> updateBatchInvoiceOffice" + " Invoice Group Id " +invoiceGroupId);
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "Invoice Group Id "+invoiceGroupId,  null);
		try {
			sessionTemplate.update("reportSqlMap.updateBatchInvoiceOffice", invoiceGroupId);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), null);
			throw e;
		}
		
	}
	
	//@Transactional(propagation = Propagation.REQUIRES_NEW)
	@Override
	public void updateDDEffectiveDate(Long invoiceGroupId) throws ParseException {
		InvoiceGroup invcGrp=commonDao.getEntityById(InvoiceGroup.class, invoiceGroupId);		
		invcGrp.setDdEffectiveDate(DateUtil.parseDate(DateUtil.getNextDayDateString()));
		invcGrp.setUpdatedOn(DateUtil.getFullDate());
		commonDao.saveAPILog("updateDDEffectiveDate", "GTN", "Invoice Group Id "+invoiceGroupId+" DDEffectiveDate is : "+DateUtil.parseDate(DateUtil.getNextDayDateString()),  null);
		entityManager.merge(invcGrp);
		}
	
	@Override
	public List<Object[]> adjestmentConsolidatedReportInfo(Long invoiceGroupId) {
		//logger.info("SubmitReportDaoImpl -> adjestmentConsolidatedReportInfo" + " Invoice Group Id " + invoiceGroupId);

		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", " Invoice Group Id "+invoiceGroupId ,null);

		Map<String, Object> map = new HashMap<String, Object>();
		map.put("invoiceGroupId", invoiceGroupId);
		try {
		return rptSessionTemplate.selectList("reportSqlMap.adjestmentConsolidatedReportInfo", invoiceGroupId);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), null);
			throw e;
		}
	}
	
	@Override
	public String fetchFileReferenceIdByCheckNumber(String checkNumber, Integer eorEmployeeId) {
		logger.info("Entry into fetchFileReferenceIdByCheckNumber ");
		Map<String, Object> map = new HashMap<String, Object>();
		map.put("checkNumber", checkNumber);
		map.put("eorEmployeeId", eorEmployeeId);
		return sessionTemplate.selectOne("eorSqlMap.fetchFileRefByCheck", map);
	}
	
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	@Override
	public void updateBatchInvoiceOfficeDDEffectiveDate(List<Long> invoiceGroups) {
		logger.info("SubmitReportDaoImpl -> updateBatchInvoiceOfficeDDEffectiveDate");
		sessionTemplate.update("reportSqlMap.updateBatchInvoiceOfficeDDEffectiveDate", invoiceGroups);
	}
	
	@Override
	public Map<String, String> fetchFileReferenceIdByCheckNum(String checkNumber) {
		logger.info("Entry into fetchFileReferenceIdByCheckNum ");
		Map<String, Object> map = new HashMap<String, Object>();
		map.put("checkNumber", checkNumber);		
		return sessionTemplate.selectOne("eorSqlMap.fetchFileRefByOnlyCheck", map);
	}

	@Override
	public List<Map<String, String>> getBatchesForBatchCoverSheetByInvoiceGroupId(Long invoiceGroupId) {
		logger.info("SubmitReportDaoImpl -> getBatchesForBatchCoverSheet ");
		return sessionTemplate.selectList("reportSqlMap.getBatchesForBatchCoverSheetByInvoiceGroupId", invoiceGroupId);
	}

	@Override
	public List<Map<String, String>> getCheckNumbersBasedOnParams(String sscn, String startDate, String endDate) throws Exception {
		Map<String,Object> params=new HashMap<>();
		List<Map<String, String>> checkDetails=null;
		params.put("sscn", sscn);
		params.put("startDate", startDate);
		params.put("endDate", endDate);
		checkDetails = sessionTemplate.selectList("reportSqlMap.getCheckNumbersBasedOnParams", params);
		return checkDetails;
	}

	public Map<String, Object> isDiskFormatAvailable(final Integer clientId,final Integer projectId) throws Exception {
		logger.info("SubmitReportDaoImpl -> isDiskFormatAvailable clientId : "+clientId+" projectId : "+projectId);
		Map<String,Object> params=new HashMap<>();
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		List<Map<String, Object>> selectMapList = new ArrayList<Map<String, Object>>();
		selectMapList = sessionTemplate.selectList("reportSqlMap.isDiskFormatAvailable", params);
		if (selectMapList.size() > 1) {
			throw new Exception("Multiple Disk Formats found for the clientId : "+clientId+" and projectId : "+projectId);
		} else {
			if (selectMapList.isEmpty()) {
				return null;
			} else {
				return selectMapList.get(0);
			}
		}
	}

	@Override
	public List<HotBudgetDto> getHotBudgetData(Long batchId, Long invoiceGroupId){
		logger.info("SubmitReportDaoImpl -> getHotBudgetData");
		Map<String,Object> params=new HashMap<>();
		params.put("batchId", CommonUtil.nullCheck(batchId) == 0 ? null : batchId);
		params.put("invoiceGroupId", CommonUtil.nullCheck(invoiceGroupId) == 0 ? null : invoiceGroupId);
		return sessionTemplate.selectList("reportSqlMap.getHotBudgetData", params);
	}

    @Override
    public String inprogressSubmitReportRequest(Integer securityUserId, Integer reportId, String reportParams) {
        Map<String, Object> params = new HashMap<>();
        params.put("securityUserId", securityUserId);
        params.put("reportId", reportId);
        params.put("reportParams", reportParams);

        Date createdOn = submitRptSessionTemplate.selectOne("reportSqlMap.inprogressSubmitReportRequest", params);
        if (createdOn != null) {
            Duration duration = Duration.between(createdOn.toInstant(), Instant.now());
            long minutes = duration.toMinutes();
            long seconds = duration.minusMinutes(minutes).getSeconds();

            return "A similar report request is already in progress since " + minutes + " minutes and " + seconds + " seconds. Please wait for it to complete.";
        } else {
            return null;
        }
    }
}
