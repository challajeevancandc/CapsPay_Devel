package com.capspay.dao.eor.impl;

import java.math.BigDecimal;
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

import com.capspay.dao.eor.AdjustDeductionsDao;
import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.AdjustDeductionTaxDto;
import com.capspay.model.batch.TimecardDeduction;

@Repository
public class AdjustDeductionsDaoImpl implements AdjustDeductionsDao {

    private static final Logger logger = LoggerFactory.getLogger(AdjustDeductionsDaoImpl.class);

    @PersistenceContext
    private EntityManager entityManager;

    @Autowired
    private SqlSessionTemplate sessionTemplate;

    @Override
	public List<AdjustBillingEmployeeComboDto> getAdjustEorEmployeeList(Long invoiceGroupId) {
		logger.info("AdjustDeductionsDaoImpl -> getAdjustEorEmployeeList");
		return sessionTemplate.selectList("adjustDeductionsSqlMap.getAdjustEorEmployeeList", invoiceGroupId);
	}
    
    @Override
	public List<AdjustDeductionTaxDto> getAdjustPostTaxDeductionList(Long invoiceGroupId, Long eorEmployeeId) {
		logger.info("AdjustDeductionsDaoImpl -> getAdjustPostTaxDeductionList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("eorEmployeeId", eorEmployeeId);
		return sessionTemplate.selectList("adjustDeductionsSqlMap.getAdjustPostTaxDeductionList", params);
	}
    
    @Override
	public TimecardDeduction updatePostTaxDeductions(TimecardDeduction timecardDeduction) {
		logger.info("AdjustDeductionsDaoImpl -> updatePostTaxDeductions");
		timecardDeduction = entityManager.merge(timecardDeduction);
		return timecardDeduction;
	}
    
    @Override
	public void updatePostTaxAdjustBillingDeductions(Integer deductionTypeId, Long timecardHeaderId, BigDecimal amount, Integer updatedUser) {
		logger.info("AdjustDeductionsDaoImpl -> updatePostTaxAdjustBillingDeductions");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("deductionTypeId", deductionTypeId);
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("amount", amount);
		params.put("updatedUser", updatedUser);
		sessionTemplate.update("adjustDeductionsSqlMap.updatePostTaxAdjustBillingDeductions", params);
	}
}