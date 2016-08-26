package com.capspay.dao.eor.impl;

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

import com.capspay.dao.eor.AdjustBillingDao;
import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.AdjustBillingTypeComboDto;
import com.capspay.dto.eor.BillingDto;
import com.capspay.model.eor.BillingDeduction;
import com.capspay.model.eor.BillingFee;
import com.capspay.model.eor.BillingTax;
import com.capspay.model.eor.BillingWorkersComp;

@Repository
public class AdjustBillingDaoImpl implements AdjustBillingDao {
	
	private static final Logger logger = LoggerFactory.getLogger(AdjustBillingDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<BillingDto> getAdjustBillingList(Long invoiceGroupId, Integer eorEmployeeId, String billingType, Integer billingTypeId) {
		logger.info("AdjustBillingDaoImpl -> getAdjustBillingList");
		List<BillingDto> timecardBillingTaxList = new ArrayList<BillingDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("billingType", billingType);
		params.put("billingTypeId", billingTypeId);
		timecardBillingTaxList = sessionTemplate.selectList("adjustBillingSqlMap.getAdjustBillingList", params);
		return timecardBillingTaxList;
	}
	
	@Override
	public List<AdjustBillingEmployeeComboDto> getEorEmployeeListByInvoiceGroupId(Long invoiceGroupId) {
		logger.info("AdjustBillingDaoImpl -> getEorEmployeeListByInvoiceGroupId");
		List<AdjustBillingEmployeeComboDto> employeeComboList = new ArrayList<AdjustBillingEmployeeComboDto>();
		employeeComboList = sessionTemplate.selectList("adjustBillingSqlMap.getEorEmployeeListByInvoiceGroupId", invoiceGroupId);
		return employeeComboList;
	}
	
	@Override
	public List<AdjustBillingTypeComboDto> getBillingTypListByInvoiceGroupId(Long invoiceGroupId) {
		logger.info("AdjustBillingDaoImpl -> getEorEmployeeListByInvoiceGroupId");
		List<AdjustBillingTypeComboDto> billingTypeComboList = new ArrayList<AdjustBillingTypeComboDto>();
		billingTypeComboList = sessionTemplate.selectList("adjustBillingSqlMap.getBillingTypeListByInvoiceGroupId", invoiceGroupId);
		return billingTypeComboList;
	}

	@Override
	public BillingTax saveOrUpdateBillingTax(BillingTax billingTax) {
		logger.info("AdjustBillingDaoImpl -> saveOrUpdateBillingTax");
		billingTax = entityManager.merge(billingTax);
		 entityManager.flush();
		 return billingTax;
	}
	
	@Override
	public BillingDeduction saveOrUpdateBillingDeduction(BillingDeduction billingDeduction) {
		logger.info("AdjustBillingDaoImpl -> saveOrUpdateBillingDeduction");
		billingDeduction = entityManager.merge(billingDeduction);
		entityManager.flush();
		return billingDeduction;
	}

	@Override
	public BillingFee saveOrUpdateBillingFee(BillingFee billingFee) {
		logger.info("AdjustBillingDaoImpl -> saveOrUpdateBillingFee");
		billingFee =  entityManager.merge(billingFee);
		entityManager.flush();
		return billingFee;
	}

	/*@Override
	public BillingFringe saveOrUpdateBillingFringe(BillingFringe billingFringe) {
		logger.info("AdjustBillingDaoImpl -> saveOrUpdateBillingFringe");
		return entityManager.merge(billingFringe);
	}*/

	@Override
	public BillingWorkersComp saveOrUpdateBillingWorkersComp(BillingWorkersComp billingWorkersComp) {
		logger.info("AdjustBillingDaoImpl -> saveOrUpdateBillingWorkersComp");
		billingWorkersComp = entityManager.merge(billingWorkersComp);
		entityManager.flush();
		return billingWorkersComp;
	}
	
	@Override
	public BillingDto getTimecardBillingTaxDetailsById(Long billingTaxId) {
		logger.info("AdjustBillingDaoImpl -> getTimecardBillingTaxDetailsById");
		return sessionTemplate.selectOne("adjustBillingSqlMap.getTimecardBillingTaxDetailsById", billingTaxId);
	}

	@Override
	public BillingDto getTimecardDeductionDetailsById(Long billingDeductionId) {
		logger.info("AdjustBillingDaoImpl -> getTimecardDeductionDetailsById");
		return sessionTemplate.selectOne("adjustBillingSqlMap.getTimecardDeductionDetailsById", billingDeductionId);
	}

	@Override
	public BillingDto getTimecardFeeDetailsById(Long billingFeeId) {
		logger.info("AdjustBillingDaoImpl -> getTimecardFeeDetailsById");
		return sessionTemplate.selectOne("adjustBillingSqlMap.getTimecardFeeDetailsById", billingFeeId);
	}

	@Override
	public BillingDto getTimecardFringeDetailsById(Long billingFringeId) {
		logger.info("AdjustBillingDaoImpl -> getTimecardFringeDetailsById");
		return sessionTemplate.selectOne("adjustBillingSqlMap.getTimecardFringeDetailsById", billingFringeId);
	}

	@Override
	public BillingDto getTimecardWCompDetailsById(Long billingWorkersCompId) {
		logger.info("AdjustBillingDaoImpl -> getTimecardWCompDetailsById");
		return sessionTemplate.selectOne("adjustBillingSqlMap.getTimecardWCompDetailsById", billingWorkersCompId);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
}
