package com.capspay.dao.timecard.impl;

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

import com.capspay.dao.timecard.PayTypeDao;
import com.capspay.dto.timecard.PayTypeDto;
import com.capspay.utils.ApplicationConstants;

@Repository
public class PayTypeDaoImpl implements PayTypeDao {
	
	private static final Logger logger = LoggerFactory.getLogger(PayTypeDaoImpl.class);
	
	@PersistenceContext
	EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<PayTypeDto> getPayTypeSearchList(String searchByColumn, String searchByValue, Integer isFringeable) {
		logger.info("PayTypeDaoImpl -> getPayTypeSearchList");
		Map<String, Object> params = new HashMap<String, Object>();
		String column = ApplicationConstants.EMPTY_STRING;
		column = "t1."+ searchByColumn;
		StringBuilder whereClause = new StringBuilder(" AND ").append(column).append(" LIKE '").append(searchByValue).append("%' ");
		if(isFringeable != null && isFringeable == 1){
			whereClause.append(" AND (t1.is_vacation = 1 OR t1.is_holiday = 1) AND t1.status = 'A' ");
		}
		else if(isFringeable != null && isFringeable != 1){
			whereClause.append(" AND t1.is_vacation = 0 AND t1.is_holiday = 0 AND t1.status = 'A'");
		}
		params.put("whereClause", whereClause.toString());
		params.put("column", column);
		return sessionTemplate.selectList("payTypeSqlMap.getPayTypeListBySearch", params);
	}

	@Override
	public List<PayTypeDto> getPayTypeDetailByPayType(String payType)  {
		logger.info("PayTypeDaoImpl -> getPayTypeDetailByPayType");
		return sessionTemplate.selectList("payTypeSqlMap.getPayTypeDetailByPayType", payType);
	}

	@Override
	public List<PayTypeDto> getPayTypeDetailByPayTypeId(Integer payTypeId) {
		logger.info("PayTypeDaoImpl -> getPayTypeDetailByPayTypeId");
		return sessionTemplate.selectList("payTypeSqlMap.getPayTypeDetailByPayTypeId", payTypeId);
	}

	@Override
	public BigDecimal getScaleByPayType(String payType){
		return sessionTemplate.selectOne("payTypeSqlMap.getScaleByPayType", payType);
	}

}
