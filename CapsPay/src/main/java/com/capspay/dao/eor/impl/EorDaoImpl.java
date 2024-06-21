package com.capspay.dao.eor.impl;

import java.util.*;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dto.eor.*;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.EorDao;
import com.capspay.model.eor.Eor;
import com.capspay.model.eor.SystemStatus;

@Repository
public class EorDaoImpl implements EorDao {

	private static final Logger logger = LoggerFactory.getLogger(EorDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<CheckstubFmsDto> fetchCheckstubEmpDetails(String checkNumber) {
		logger.info("EorDaoImpl -> fetchCheckstubEmpDetails");
		final List<CheckstubFmsDto> eor = sessionTemplate.selectList("eorSqlMap.fetchCheckstubEmpDetails", checkNumber);
		return eor;
	}

	@Override
	public List<CheckstubFmsDto> fetchCheckstubEmpDetailsByCheck(String checkNumber) {
		logger.info("EorDaoImpl -> fetchCheckstubEmpDetailsByCheck");
		final List<CheckstubFmsDto> eor = sessionTemplate.selectList("eorSqlMap.fetchCheckstubEmpDetailsByCheck",
				checkNumber);
		return eor;
	}

	@Override
	public int fetchScheduleJobIntervalDetails(String interval, String scheduleJob) {
		logger.info("EorDaoImpl -> fetchScheduleJobIntervalDetails for " + scheduleJob);
		final Map<String, Object> map = new HashMap<String, Object>();
		map.put("interval", interval);
		map.put("scheduleJob", scheduleJob);
		final Integer flag = sessionTemplate.selectOne("eorSqlMap.fetchScheduleJobIntervalDetails", map);
		if (flag != null && flag == 1) {
			return flag;
		}
		return 0;
	}

	@Override
	public Eor getEorById(int eorId) {
		logger.info("EorDaoImpl -> getExportDirectoryForEor");
		final Eor eor = entityManager.find(Eor.class, eorId);
		return eor;
	}

	/**
	 * This is common code to get the list of values of EOR table for combo field
	 * based upon some filter criteria
	 *
	 * @author svangara
	 */
	@Override
	public List<EorDto> getEorComboList(String filterParam) {
		logger.info("EorDaoImpl -> getEorComboList");
		return sessionTemplate.selectList("eorSqlMap.getEorComboList");
	}

	@Override
	public List<EorDto> getEorList() {
		logger.info("EorDaoImpl -> getEorList");
		List<EorDto> eorList = new ArrayList<EorDto>();
		eorList = sessionTemplate.selectList("eorSqlMap.getEorList");
		return eorList;
	}

	@Override
	public List<EorStatusDto> getEorStatusList(Integer eorId) {
		logger.info("EorDaoImpl -> getEorStatusList");
		return sessionTemplate.selectList("eorSqlMap.getEorStatusList", eorId);
	}

	@Override
	public String getExportDirectoryForEor(int eorId) {
		logger.info("EorDaoImpl -> getExportDirectoryForEor");
		final String exportDirectory = sessionTemplate.selectOne("eorSqlMap.getEportDirectoryForEor", eorId);
		return exportDirectory;
	}

	@Override
	public SystemStatus getSystemStatus() {
		logger.info("EorDaoImpl -> getSystemStatus");
		final SystemStatus systemStatus = entityManager.find(SystemStatus.class, 1);
		return systemStatus;
	}

	/**
	 * saving or update Eor data to database .
	 */

	@Override
	public Eor saveOrUpdateEor(Eor eor) {
		logger.info("EorDaoImpl -> saveOrUpdateEor");
		eor = entityManager.merge(eor);
		return eor;
	}

	@Override
	public SystemStatus saveSystemStatus(SystemStatus systemStatus) {
		logger.info("EorDaoImpl -> saveSystemStatus");
		systemStatus = entityManager.merge(systemStatus);
		return systemStatus;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public void updateW2PeriodLastWorkDate(EorDto eorDto) {
		logger.info("EorDaoImpl -> updateW2PeriodLastWorkDate");
		sessionTemplate.update("eorSqlMap.updateW2PeriodLastWorkDate", eorDto);
	}

	@Override
	public List<Map<String, Object>> exportExperianGeneratedFiles(ExperianExportRequestDto experianExportRequestDto) {
		List<Map<String, Object>> expEmployeeTypeResponseDto = new ArrayList<Map<String, Object>>();
		expEmployeeTypeResponseDto =  sessionTemplate.selectList("eorSqlMap.getExperiantDataWeekly", experianExportRequestDto);
		return expEmployeeTypeResponseDto;
	}
}
