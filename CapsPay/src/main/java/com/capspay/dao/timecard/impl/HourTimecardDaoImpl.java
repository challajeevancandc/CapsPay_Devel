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
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.HourTimecardGrossDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.projects.ProjectEmployeeOccupation;
import com.capspay.model.timecard.TimecardDay;
import com.capspay.model.timecard.TimecardGross;
import com.capspay.model.timecard.TimecardHeader;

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
		employeeList = sessionTemplate.selectList("hourTimecardSqlMap.getEmployeeDetailsBySSN", params);
		return employeeList;
	}
	
	@Override
	public BatchDefaultsDto getBatchDefaultsByBatchId(Long batchId) {
		logger.info("HourTimecardDaoImpl -> getBatchDefaultsByBatchId");
		return sessionTemplate.selectOne("hourTimecardSqlMap.getBatchDefaultsByBatchId", batchId);
	}
	
	/*@Override
	public HourTimecardDto getHourTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek, String type) {
		logger.info("HourTimecardDaoImpl -> getHourTimecardFromBatch");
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
		return sessionTemplate.selectOne("hourTimecardSqlMap.getHourTimecardFromBatch", params);
	}*/
	
	@Override
	public ProjectEmployeeDto getProjectEmployeeDetail(Integer clientEmployeeId, Integer projectId, Integer contractUnionId, Integer contractUnionScheduleId) {
		logger.info("HourTimecardDaoImpl -> getProjectEmployeeDetail");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("clientEmployeeId",clientEmployeeId);
		params.put("projectId",projectId);
		params.put("contractUnionId",contractUnionId);
		params.put("contractUnionScheduleId",contractUnionScheduleId);
		return sessionTemplate.selectOne("hourTimecardSqlMap.getProjectEmployeeDetail", params);
	}

	@Override
	public ProjectEmployeeOccupationDto getOccupationDetail(Integer projectEmployeeId, Integer contractUnionScheduleOccupationId) {
		logger.info("HourTimecardDaoImpl -> getOccupationDetail");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("projectEmployeeId",projectEmployeeId);
		params.put("contractUnionScheduleOccupationId",contractUnionScheduleOccupationId);
		return sessionTemplate.selectOne("hourTimecardSqlMap.getProjectEmployeeDetail", params);
	}

	@Override
	public ProjectEmployeeOccupationDto createNewOccupation(HourTimecardGrossDto HourTimecardGrossDto, ProjectEmployeeDto projectEmployeeDto) {
//		ProjectEmployeeOccupation projectEmployeeOccupation = new ProjectEmployeeOccupation();
//		entityManager.merge(projectEmployeeOccupation);
		return null;
	}
	
	@Override
	public ClientEmployee saveOrUpdateClientEmployee(ClientEmployee clientEmployee) {
		logger.info("HourTimecardDaoImpl -> saveOrUpdateClientEmployee");
		return entityManager.merge(clientEmployee);
	}
	
	@Override
	public TimecardHeaderDto getTimecardHeaderDetail(Long timecardHeaderId) {
		logger.info("HourTimecardDaoImpl -> getOccupationDetail");
		return sessionTemplate.selectOne("hourTimecardSqlMap.getTimecardHeaderDetail", timecardHeaderId);
	}
	
	@Override
	public List<HourTimecardGrossDto> getHourTimecardGrossList(Long timecardHeaderId) {
		logger.info("HourTimecardDaoImpl -> getHourTimecardGrossList");
		return sessionTemplate.selectList("hourTimecardSqlMap.getHourTimecardGrossList", timecardHeaderId);
	}

	@Override
	public ProjectEmployee saveOrUpdateProjectEmployee(ProjectEmployee projectEmployee) {
		logger.info("HourTimecardDaoImpl -> saveOrUpdateProjectEmployee");
		return entityManager.merge(projectEmployee);
	}

	@Override
	public ProjectEmployeeOccupation saveOrUpdateProjectEmployeeOccupation(ProjectEmployeeOccupation projectEmployeeOccupation) {
		logger.info("HourTimecardDaoImpl -> saveOrUpdateProjectEmployeeOccupation");
		return entityManager.merge(projectEmployeeOccupation);
	}

	@Override
	public TimecardHeader saveOrUpdateTimecardHeader(TimecardHeader timecardHeader) {
		logger.info("HourTimecardDaoImpl -> saveOrUpdateTimecardHeader");
		timecardHeader = entityManager.merge(timecardHeader);
		return timecardHeader;
	}

	@Override
	public TimecardDay saveOrUpdateTimecardDay(TimecardDay timecardDay) {
		logger.info("HourTimecardDaoImpl -> saveOrUpdateTimecardDay");
		return entityManager.merge(timecardDay);
	}

	@Override
	public TimecardGross saveOrUpdateTimecardGross(TimecardGross timecardGross) {
		logger.info("HourTimecardDaoImpl -> saveOrUpdateTimecardGross");
		return entityManager.merge(timecardGross);
	}
	
	@Override
	public Long getTimecardDayId(Long timecardHeaderId, String workStartDate, Integer contractId, Integer occupationId, Integer projectLocationId, Integer unionLocalId, Integer contractUnionScheduleId) {
		logger.info("HourTimecardDaoImpl -> getTimecardDayId");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("workStartDate", workStartDate);
		params.put("contractId", contractId);
		params.put("occupationId", occupationId);
		params.put("projectLocationId", projectLocationId);
		params.put("unionLocalId", unionLocalId);
		params.put("contractUnionScheduleId", contractUnionScheduleId);
		Long timecardDayId = sessionTemplate.selectOne("hourTimecardSqlMap.getTimecardDayId", params);
		return timecardDayId;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
