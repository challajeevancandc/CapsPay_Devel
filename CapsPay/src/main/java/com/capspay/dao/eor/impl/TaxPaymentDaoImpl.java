package com.capspay.dao.eor.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.TaxPaymentDao;
import com.capspay.dto.eor.TaxPaymentDto;
import com.capspay.model.eor.TaxPayment;

@Repository (value = "taxPaymentDao")
public class TaxPaymentDaoImpl implements TaxPaymentDao {


	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@SuppressWarnings({ "rawtypes", "unchecked" })
	@Override
	public List<TaxPaymentDto> getTaxPaymentList(Long eorId, String state,
			Integer taxYear, Integer taxQuarter) {
		List<TaxPaymentDto> resultList = new ArrayList<TaxPaymentDto>();
		try {
			Map parameterMap = new HashMap();
			parameterMap.put("eorId", eorId);
			parameterMap.put("state", state);
			parameterMap.put("taxYear", taxYear);
			parameterMap.put("taxQuarter", taxQuarter);
			
			resultList = sessionTemplate.selectList("taxPaymentSqlMap.getTaxPaymentList", parameterMap);
		} catch (Exception e) {
			e.printStackTrace();
		}

		return resultList;
	}

	@Override
	public TaxPayment saveOrUpdateTaxPayment(TaxPayment taxPayment) {
		taxPayment = entityManager.merge(taxPayment);
		return taxPayment;
	}

}
