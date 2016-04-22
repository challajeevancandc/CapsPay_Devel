package com.capspay.dao.gtn.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dto.gtn.GtnAddressDto;
import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.dto.gtn.GtnYtdTaxGrossDto;
import com.capspay.dto.gtn.TaxableGrossDto;

@Repository
public class GtnCalculationDaoImpl implements GtnCalculationDao {
	
	private static final Logger logger = LoggerFactory.getLogger(GtnCalculationDaoImpl.class);

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public GtnBatchInfoDto getBatchInfo(final Long batchId) {
		logger.info("GtnCalculationDaoImpl -> getBatchInfo");
		return sessionTemplate.selectOne("gtnCalculationSqlMap.getBatchInfo", batchId);
	}

	@Override
	public List<TaxableGrossDto> getTaxableGrossList(final Long invoiceGroupId, final String type) {
		logger.info("GtnCalculationDaoImpl -> getTaxableGrossList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("type", type);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getTaxableGrossList", params);
	}
	
	@Override
	public GtnAddressDto getEmployeeAddress(final Integer eorEmployeeId, final String effectiveDate) {
		logger.info("GtnCalculationDaoImpl -> getEmployeeAddress");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("effectiveDate", effectiveDate);
		params.put("eorEmployeeId", eorEmployeeId);
		return sessionTemplate.selectOne("gtnCalculationSqlMap.getEmployeeAddress", params);
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> getEorEmployeeYtdList(final Integer eorId, final Long invoiceGroupId, final Integer eorEmployeeId, final String payDate) {
		logger.info("GtnCalculationDaoImpl -> getEorEmployeeYtdList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorEmployeeYtdList", params);
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> getEorEmployeeMtdList(final Integer eorId, final Long invoiceGroupId, final Integer eorEmployeeId, final String payDate) {
		logger.info("GtnCalculationDaoImpl -> getEorEmployeeMtdList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorEmployeeMtdList", params);
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> getEorEmployeeQtdList(final Integer eorId, final Long invoiceGroupId, final Integer eorEmployeeId, final String payDate) {
		logger.info("GtnCalculationDaoImpl -> getEorEmployeeQtdList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorEmployeeQtdList", params);
	}
	
	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
}
