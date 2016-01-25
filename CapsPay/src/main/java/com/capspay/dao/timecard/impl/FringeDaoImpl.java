package com.capspay.dao.timecard.impl;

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

import com.capspay.dao.timecard.FringeDao;
import com.capspay.dto.timecard.FringeDto;

@Repository
public class FringeDaoImpl implements FringeDao {
	
private static final Logger logger = LoggerFactory.getLogger(FringeDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	
	@Override
	public List<FringeDto> getTimecardFringeList(Long timecardHeaderId, Integer isShowFringesByDay, Integer isShowEmployeeFringes) {
		logger.info("FringeDaoImpl -> getTimecardFringeList");
		List<FringeDto> fringeList = new ArrayList<FringeDto>();
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("isShowEmployeeFringes", isShowEmployeeFringes);
		if(isShowFringesByDay.equals(1)) {
			fringeList = sessionTemplate.selectList("fringeSqlMap.getTimecardFringeList", params);
		} else {
			fringeList = sessionTemplate.selectList("fringeSqlMap.getTimecardFringeSummedList", params);
		}
		return fringeList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
}
