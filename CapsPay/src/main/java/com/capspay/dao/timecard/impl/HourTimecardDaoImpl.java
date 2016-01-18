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

import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dto.projects.BatchDefaultsDto;
import com.capspay.dto.timecard.HourTimecardDto;

@Repository
public class HourTimecardDaoImpl implements HourTimecardDao {

	private static final Logger logger = LoggerFactory.getLogger(HourTimecardDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<HourTimecardDto> getEmployeeDetailsBySSN(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId) {
		logger.info("HourTimecardDaoImpl -> getEmployeeDetailsBySSN");
		List<HourTimecardDto> employeeList = new ArrayList<HourTimecardDto>();
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("batchId", batchId);
		params.put("ssn", ssn);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("timecardHeaderId", timecardHeaderId);
		employeeList = sessionTemplate.selectOne("hourTimecardSqlMap.getBatchDefaultsByBatchId", params);
		return employeeList;
	}
	
	@Override
	public BatchDefaultsDto getBatchDefaultsByBatchId(Long batchId) {
		logger.info("HourTimecardDaoImpl -> getBatchDefaultsByBatchId");
		return sessionTemplate.selectOne("hourTimecardSqlMap.getBatchDefaultsByBatchId", batchId);
	}
	
	@Override
	public HourTimecardDto fetchHourTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek, String type) {
		logger.info("HourTimecardDaoImpl -> fetchHourTimecardFromBatch");
		Map<String, Object> params  = new HashMap<String, Object>();
		
		
		//Type is either first, prev, next, last
		String sign = ">"; //Default for next
		String orderBy = "ASC"; //Default for next
		if("prev".equals(type)) {
			sign = "<";
			orderBy = "DESC";
		}
		else if("first".equals(type)) {
			sign = "<";
		}
		else if("last".equals(type)) {
			sign = ">";
			orderBy = "DESC";
		}
		
		params.put("batchId",batchId);
		params.put("timecardHeaderId",timecardHeaderId);
		params.put("lastName",lastName);
		params.put("firstName",firstName);
		params.put("ssn",ssn);
		params.put("startOfWeek",startOfWeek);
		params.put("sign",sign);
		params.put("orderBy",orderBy);
		
		
		
		
		
		
		
		
		
		
		params.put("batchId", batchId);
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("lastName", lastName);
		params.put("firstName", firstName);
		params.put("ssn", ssn);
		params.put("startOfWeek", startOfWeek);
		params.put("type", type);
		return sessionTemplate.selectOne("hourTimecardSqlMap.fetchHourTimecardFromBatch", params);
	}
	
	/*@Override
	public String getProjectNameById(Integer projectId) {
		logger.info("HourTimecardDaoImpl -> getBatchDefaultsByBatchId");
		return sessionTemplate.selectOne("hourTimecardSqlMap.getProjectNameById", projectId);
	}

	@Override
	public Integer checkIsCfwtExcempt(Long batchId) {
		logger.info("HourTimecardDaoImpl -> checkIsCfwtExcempt");
		return sessionTemplate.selectOne("hourTimecardSqlMap.checkIsCfwtExcempt", batchId);
	}

	@Override
	public Integer checkIsSickTimeAccrual(Long batchId) {
		logger.info("HourTimecardDaoImpl -> checkIsSickTimeAccrual");
		return sessionTemplate.selectOne("hourTimecardSqlMap.checkIsSickTimeAccrual", batchId);
	}*/
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
