package com.capspay.dao.gtn.impl;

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

import com.capspay.dao.gtn.WorkersCompensationBillingDao;
import com.capspay.dao.timecard.impl.FringeDaoImpl;
import com.capspay.dto.gtn.CompableGrossDto;
import com.capspay.dto.gtn.WorkCompensationDto;
import com.capspay.model.eor.BillingWorkersComp;
import com.capspay.model.eor.EorTax;

@Repository
public class WorkersCompensationBillingDaoImpl implements WorkersCompensationBillingDao {
	private static final Logger logger = LoggerFactory.getLogger(FringeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	public List<CompableGrossDto> getCompableGrossList(Long invoiceGroupId) {
		logger.info("WorkersCompensationBillingDaoImpl -> getCompableGrossList");
		List<CompableGrossDto> compableGrossList = new ArrayList<CompableGrossDto>();
		compableGrossList = sessionTemplate.selectList("wcMappingSqlMap.getCompableGrossList", invoiceGroupId);
		return compableGrossList;
	}
	
	public List<WorkCompensationDto> getBillingWorkersCompensationYTDList(Long invoiceGroupId, Integer eorEmployeeId, Integer eorId, Integer payYear, String payDate) {
		logger.info("WorkersCompensationBillingDaoImpl -> getBillingWorkersCompensationYTDList");
		List<WorkCompensationDto> workCompensationList = new ArrayList<WorkCompensationDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("eorId", eorId);
		params.put("payYear", payYear);
		params.put("payDate", payDate);
		workCompensationList = sessionTemplate.selectList("wcMappingSqlMap.getBillingWCompensationYTDList", params);
		return workCompensationList;
	}
	
	public Boolean saveBillingWorkersCompensation(BillingWorkersComp billingWorkersComp) {
		Boolean result = true;
		entityManager.merge(billingWorkersComp);
		return result;
	}
	public Boolean saveEorTax(EorTax eorTax) {
		Boolean result = true;
		entityManager.merge(eorTax);
		return result;
	}
}
