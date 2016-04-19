package com.capspay.dao.gtn.impl;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dto.gtn.GtnBatchInfoDto;

@Repository
public class GtnCalculationDaoImpl implements GtnCalculationDao {
	
	private static final Logger logger = LoggerFactory.getLogger(GtnCalculationDaoImpl.class);

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public GtnBatchInfoDto getBatchInfo(Long batchId) {
		logger.info("GtnCalculationDaoImpl -> getBatchInfo");
		return sessionTemplate.selectOne("gtnCalculationSqlMap.getBatchInfo", batchId);
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
}
