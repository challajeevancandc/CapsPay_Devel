package com.capspay.dao.eor.impl;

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

import com.capspay.dao.eor.AdjustTaxesDao;
import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.EorNetRecoupDto;
import com.capspay.dto.eor.EorTaxDto;
import com.capspay.dto.eor.PaySheetDto;
import com.capspay.model.eor.EorTax;

@Repository
public class AdjustTaxesDaoImpl implements AdjustTaxesDao {

    private static final Logger logger = LoggerFactory.getLogger(AdjustTaxesDaoImpl.class);

    @PersistenceContext
    private EntityManager entityManager;

    @Autowired
    private SqlSessionTemplate sessionTemplate;

    @Override
    public List<AdjustBillingEmployeeComboDto> getAdjustEorEmployeeList(Long invoiceGroupId) {
	logger.info("AdjustTaxesDaoImpl -> getAdjustEorEmployeeList");
	return sessionTemplate.selectList("adjustTaxesSqlMap.getAdjustEorEmployeeList", invoiceGroupId);
    }
    
    @Override
    public List<EorTaxDto> getAdjustEorTaxList(Long invoiceGroupId, Long eorEmployeeId) {
	logger.info("AdjustTaxesDaoImpl -> getAdjustEorTaxList");
	Map<String, Object> params = new HashMap<String, Object>();
	params.put("invoiceGroupId", invoiceGroupId);
	params.put("eorEmployeeId", eorEmployeeId);
	return sessionTemplate.selectList("adjustTaxesSqlMap.getAdjustEorTaxList", params);
    }

    @Override
    public EorTax updateEorTaxes(EorTax eorTax) {
	logger.info("AdjustTaxesDaoImpl -> updateEorTaxes");
	return entityManager.merge(eorTax);
    }

    @Override
    public PaySheetDto getPaysheetDetailsById(Long paySheetId) {
	logger.info("AdjustTaxesDaoImpl -> getPaysheetDetailsById");
	return sessionTemplate.selectOne("adjustTaxesSqlMap.getPaysheetDetailsById", paySheetId);
    }

    @Override
    public EorNetRecoupDto getEorNetRecoupDetails(Long invoiceGroupId, Long paySheetId) {
	logger.info("AdjustTaxesDaoImpl -> getEorNetRecoupDetails");
	Map<String, Object> params = new HashMap<String, Object>();
	params.put("invoiceGroupId", invoiceGroupId);
	params.put("paySheetId", paySheetId);
	return sessionTemplate.selectOne("adjustTaxesSqlMap.getPaysheetDetailsById", params);
    }

}
