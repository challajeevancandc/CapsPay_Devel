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
import com.capspay.dto.reports.ReportParamsDto;
import com.capspay.model.reports.ReportAudit;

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
		} catch (Exception e) {
			e.printStackTrace();
		}
		return reportParamsList;
	}
	
	@Override
	public ReportComboDto getReportById(int reportId) {
		logger.info("SubmitReportDaoImpl -> getReportById");
		ReportComboDto report = new ReportComboDto();
		try {
			report = (ReportComboDto) sessionTemplate.selectList("reportSqlMap.getReportById").get(0);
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
			report = (ReportComboDto) sessionTemplate.selectList("reportSqlMap.getChildReportById").get(0);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return report;
		
	}
	
	@Override
	public ReportComboDto getClientDiskReport(int reportId, String invoiceNum,
			String eorId) {
		logger.info("SubmitReportDaoImpl -> getClientDiskReport");
		ReportComboDto report = new ReportComboDto();
		try {
			Map<String,String> params = new HashMap<String,String>();
			params.put("reportId",""+reportId);
			params.put("invoiceNum",invoiceNum);
			params.put("eorId",eorId);

			report = (ReportComboDto) sessionTemplate.selectList("reportSqlMap.getClientDiskReport", params).get(0);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return report;
		
	}
	
	@Override
	public ReportAudit insertReportAuditRow(ReportAudit auditRow) {
		try {
			Integer auditRowId = (Integer) sessionTemplate.selectOne("ReportAuditSqlMap.getAuditRowIdByName", auditRow);
			if (auditRowId != null && auditRowId != 0) {
				auditRow.setReportAuditId(auditRowId);
				System.out.println(auditRow.getRemoveDatetime());
				// row.setRemoveDatetime(null);
			}
			
			auditRow = entityManager.merge(auditRow);
			
			/*System.out.println(row.getFileExt() + "-- " + row.getFileName());
			Integer idAuditRow = (Integer)sqlMapper.insert("ReportAuditSqlMap.insertReportAuditRow", row);*/
		}
		catch (Exception ex) {
			logger.error(ex.getLocalizedMessage());
			ex.printStackTrace();
		}

		return auditRow;
	}
	
	@Override
	public ReportAudit updateReportAuditRow(ReportAudit auditRow) {
		try {
			
			auditRow = entityManager.merge(auditRow);
			
			/*System.out.println(row.getFileExt() + "-- " + row.getFileName());
			Integer idAuditRow = (Integer)sqlMapper.insert("ReportAuditSqlMap.insertReportAuditRow", row);*/
		}
		catch (Exception ex) {
			logger.error(ex.getLocalizedMessage());
			ex.printStackTrace();
		}

		return auditRow;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
