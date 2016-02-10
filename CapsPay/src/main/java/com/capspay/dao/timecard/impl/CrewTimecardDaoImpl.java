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

import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.timecard.CrewTimecardDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.TimecardDayDto;

@Repository
public class CrewTimecardDaoImpl implements CrewTimecardDao {

	private static final Logger logger = LoggerFactory.getLogger(CrewTimecardDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<CrewTimecardHeaderDto> getCrewTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId) {
		logger.info("CrewTimecardDaoImpl -> getCrewTimecardDefaultsSettingBySsn");
		List<CrewTimecardHeaderDto> crewTimecardList = new ArrayList<CrewTimecardHeaderDto>();
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("batchId", batchId);
		params.put("ssn", ssn);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("timecardHeaderId", timecardHeaderId);
		crewTimecardList = sessionTemplate.selectList("crewTimecardSqlMap.getCrewTimecardDefaultsSettingBySsn", params);
		return crewTimecardList;
	}

	@Override
	public CrewTimecardDto getCrewTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek, String type) {
		logger.info("CrewTimecardDaoImpl -> getCrewTimecardFromBatch");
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
		return sessionTemplate.selectOne("crewTimecardSqlMap.getCrewTimecardFromBatch", params);
	}

	@Override
	public CrewTimecardDto saveOrUpdateCrewTimecard( CrewTimecardDto crewTimecardDto) {
		logger.info("CrewTimecardDaoImpl -> saveOrUpdateCrewTimecard");
		return entityManager.merge(crewTimecardDto);
	}

	@Override
	public CrewTimecardDto getCrewTimecardHeaderDetail(Long timecardHeaderId) {
		logger.info("CrewTimecardDaoImpl -> getTimecardHeaderDetail");
		return sessionTemplate.selectOne("crewTimecardSqlMap.getCrewTimecardHeaderDetail", timecardHeaderId);
	}

	@Override
	public List<TimecardDayDto> getCrewTimecardDayList(Long timecardHeaderId) {
		logger.info("CrewTimecardDaoImpl -> getCrewTimecardDayList");
		return sessionTemplate.selectList("crewTimecardSqlMap.getCrewTimecardDayList", timecardHeaderId);
	}
	
	@Override
	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingByBatchId(Long batchId) {
		logger.info("CrewTimecardDaoImpl -> getCrewTimecardDefaultsSettingByBatchId");
		return sessionTemplate.selectOne("crewTimecardSqlMap.getCrewTimecardDefaultsSettingByBatchId", batchId);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	

}
