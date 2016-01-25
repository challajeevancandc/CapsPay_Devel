package com.capspay.dao.timecard.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.timecard.DeductionDao;
import com.capspay.dto.timecard.DeductionDto;

@Repository
public class DeductionDaoImpl implements DeductionDao {
	
	private static final Logger logger = LoggerFactory.getLogger(DeductionDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<DeductionDto> getTimecardDeductionList(Long timecardHeaderId) {
		logger.info("DeductionDaoImpl -> getTimecardDeductionList");
		List<DeductionDto> deductionList = new ArrayList<DeductionDto>();
		deductionList = sessionTemplate.selectList("deductionSqlMap.getTimecardDeductionList", timecardHeaderId);
		return deductionList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
