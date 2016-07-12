package com.capspay.dao.reports.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.dto.reports.ParamsComboDto;
import com.capspay.dto.reports.PointZeroDto;
import com.capspay.dto.reports.ReportParamsDto;
import com.capspay.model.reports.ReportAudit;
import com.capspay.model.reports.SubmitReportAudit;

@Repository
public class SubmitReportDaoImpl implements SubmitReportDao {

	public static final Logger logger = LoggerFactory.getLogger(SubmitReportDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * Get report list combo for submit reports page
	 * 
	 * @author kshahu
	 */

	@Override
	public List<ReportComboDto> getSubmitReportComboList() {
		logger.info("SubmitReportDaoImpl -> getSubmitReportComboList");
		List<ReportComboDto> reportComboList = new ArrayList<ReportComboDto>();
		try {
			reportComboList = sessionTemplate.selectList("reportSqlMap.getSubmitReportComboList");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return reportComboList;
	}

	/**
	 * Get report params list based upon reportCode
	 * 
	 * @author kshahu
	 */

	@Override
	public List<ReportParamsDto> getSubmitReportParams(String reportCode) {
		logger.info("SubmitReportDaoImpl -> getSubmitReportParams");
		List<ReportParamsDto> reportParamsList = new ArrayList<ReportParamsDto>();
		try {
			reportParamsList = sessionTemplate.selectList("reportSqlMap.getSubmitReportParams", reportCode);
			for (ReportParamsDto reportParamDto : reportParamsList) {
				if (reportParamDto.getDefaultSql() != null && !reportParamDto.getDefaultSql().trim().isEmpty()) {
					String defaultValue = sessionTemplate.selectOne("reportSqlMap.getParamDefaultSqlData", reportParamDto.getDefaultSql());
					reportParamDto.setDefaultValue(defaultValue);
				}
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return reportParamsList;
	}

	@Override
	public List<ParamsComboDto> populateReportParamCombo(String sourceTable, String sourceDisplayValue, String sourceReportValue, String sourceSql, String filter, String searchValue) {
		List<ParamsComboDto> paramsComboDtos = new ArrayList<ParamsComboDto>();
		if (sourceSql == null || sourceSql.trim().isEmpty()) {
			String[] displayCols = sourceDisplayValue.split(",");
			StringBuffer sourceDisplayValueParam = new StringBuffer(" coalesce(t1.").append(displayCols[0]).append(",'') ");
			StringBuffer searchValueParam = new StringBuffer("AND ( t1.").append(displayCols[0]).append(" LIKE '%").append(searchValue).append("%' ");
			StringBuffer orderBy = new StringBuffer(" t1.").append(displayCols[0]);

			if (displayCols.length > 1) {
				sourceDisplayValueParam.insert(0, "CONCAT(");
				for (int i = 1; i < displayCols.length; i++) {
					sourceDisplayValueParam.append(", ' - ', coalesce(t1.").append(displayCols[i]).append(",'') ");
					searchValueParam.append(" OR t1.").append(displayCols[i]).append(" LIKE '%").append(searchValue).append("%' ");
					orderBy.append(", t1.").append(displayCols[i]);
				}
				sourceDisplayValueParam.append(" ) ");
			}
			searchValueParam.append(" ) ");
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("sourceReportValue", sourceReportValue);
			params.put("sourceDisplayValue", sourceDisplayValueParam);
			params.put("searchValue", searchValueParam);
			params.put("orderBy", sourceDisplayValueParam);
			params.put("sourceTable", "CapsPay." + sourceTable);
			if (searchValue == null || searchValue.trim().isEmpty()) {
				paramsComboDtos = sessionTemplate.selectList("reportSqlMap.getSqlData", params);
			} else {
//				AND cl.Am_Customer_Num IN ('SMUG01')
				searchValueParam = new StringBuffer("AND cl.am_customer_num").append(" IN (").append(searchValue).append(") ");
				params.put("searchValue", searchValueParam);
				paramsComboDtos = sessionTemplate.selectList("reportSqlMap.getProjectDataBasedOnClient", params);
			}
			
		} else {
			ReportParamsDto params = new ReportParamsDto();
			params.setSourceSql(sourceSql);
			paramsComboDtos = sessionTemplate.selectList("reportSqlMap.getSourceSqlData", params);
		}

		return paramsComboDtos;
	}

	@Override
	public ReportComboDto getReportById(int reportId) {
		logger.info("SubmitReportDaoImpl -> getReportById");
		ReportComboDto report = new ReportComboDto();
		try {
			List<Object> selectList = sessionTemplate.selectList("reportSqlMap.getReportById", reportId);
			if (selectList.size() > 0) {
				report = (ReportComboDto) selectList.get(0);
			} else {
				report = null;
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return report;

	}

	@Override
	public ReportComboDto getChildReportById(int reportId) {
		logger.info("SubmitReportDaoImpl -> getChildReportById");
		ReportComboDto report = new ReportComboDto();
		try {
			List<Object> selectList = sessionTemplate.selectList("reportSqlMap.getChildReportById", reportId);
			if (selectList.size() > 0) {
				report = (ReportComboDto) selectList.get(0);
			} else {
				report = null;
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return report;

	}

	@Override
	public ReportComboDto getClientDiskReport(int reportId, String invoiceNumber, String eorId) {
		logger.info("SubmitReportDaoImpl -> getClientDiskReport");
		ReportComboDto report = new ReportComboDto();
		try {
			Map<String, String> parameters = new HashMap<String, String>();
			parameters.put("reportId", "" + reportId);
			parameters.put("invoiceNum", invoiceNumber);
			parameters.put("eorId", eorId);

			List<Object> selectList = sessionTemplate.selectList("reportSqlMap.getClientDiskReport", parameters);
			if (selectList.size() > 0) {
				report = (ReportComboDto) selectList.get(0);
			} else {
				report = null;
			}

		} catch (Exception e) {
			e.printStackTrace();
		}
		return report;

	}

	@Override
	public ReportAudit insertReportAuditRow(ReportAudit auditRow) {
		logger.info("SubmitReportDaoImpl -> insertReportAuditRow");
		try {
			Integer auditRowId = (Integer) sessionTemplate.selectOne("reportAuditSqlMap.getAuditRowIdByName", auditRow);
			if (auditRowId != null && auditRowId != 0) {
				auditRow.setReportAuditId(auditRowId);
			}

			auditRow = entityManager.merge(auditRow);
		} catch (Exception ex) {
			logger.error(ex.getLocalizedMessage());
			ex.printStackTrace();
		}

		return auditRow;
	}

	@Override
	public SubmitReportAudit insertSubmitReportAuditRow(SubmitReportAudit auditRow) {
		logger.info("SubmitReportDaoImpl -> insertReportAuditRow");
		try {
			Integer auditRowId = (Integer) sessionTemplate.selectOne("reportAuditSqlMap.getSubmitReportAuditRowIdByName", auditRow);
			if (auditRowId != null && auditRowId != 0) {
				auditRow.setReportAuditId(auditRowId);
			}

			auditRow = entityManager.merge(auditRow);
		} catch (Exception ex) {
			logger.error(ex.getLocalizedMessage());
			ex.printStackTrace();
		}
		return auditRow;
	}

	@Override
	public ReportAudit updateReportAuditRow(ReportAudit auditRow) {
		logger.info("SubmitReportDaoImpl -> updateReportAuditRow");
		try {
			auditRow = entityManager.merge(auditRow);
		} catch (Exception ex) {
			logger.error(ex.getLocalizedMessage());
			ex.printStackTrace();
		}

		return auditRow;
	}

	@Override
	public SubmitReportAudit saveSubmitReportAuditRow(SubmitReportAudit auditRow) {
		logger.info("SubmitReportDaoImpl -> updateReportAuditRow");
		try {
			auditRow = entityManager.merge(auditRow);
			entityManager.flush();
			return auditRow;
		} catch (Exception ex) {
			logger.error(ex.getLocalizedMessage());
			ex.printStackTrace();
		}

		return auditRow;
	}
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	@Override
	public ReportAudit getAuditRowById(Integer auditReportId) {
		logger.info("SubmitReportDaoImpl -> getAuditRowById");
		ReportAudit auditRow = null;
		try {
			List<Object> selectList = sessionTemplate.selectList("reportAuditSqlMap.getAuditRowById", auditReportId);
			if (selectList.size() > 0) {
				auditRow = (ReportAudit) selectList.get(0);
			}
		} catch (Exception ex) {
			logger.error(ex.getLocalizedMessage());
			ex.printStackTrace();
		}
		return auditRow;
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
			ex.printStackTrace();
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
			ex.printStackTrace();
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
	public ReportGroupAutomationDetailDto getAutomatedReportByName(String automatedReportName) {
		ReportGroupAutomationDetailDto automatedReport = null;
		try {
			automatedReport = sessionTemplate.selectOne("reportSqlMap.getReportGroupAutomationDetailByName", automatedReportName);
		} catch (Exception e){
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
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
	public Integer getCheckStubReportId (Integer clientId) {
		logger.info("SubmitReportDaoImpl -> getCheckStubReportId");
		return sessionTemplate.selectOne("reportSqlMap.getCheckStubReportId", clientId);
	}
	
}
