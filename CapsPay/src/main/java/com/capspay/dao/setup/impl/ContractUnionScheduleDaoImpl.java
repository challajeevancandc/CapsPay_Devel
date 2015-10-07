package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractUnionScheduleDao;
import com.capspay.dto.combo.ContractUnionScheduleComboDto;
import com.capspay.dto.setup.ContractUnionScheduleDto;
import com.capspay.model.setup.ContractUnionSchedule;

/**
 * @author apuppala
 *
 */
@Repository
public class ContractUnionScheduleDaoImpl implements ContractUnionScheduleDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleDaoImpl.class);
	
	@PersistenceContext	
	EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * get all Contract Union Schedule list of Setup section(admin)
	 * 
	 * @return
	 */
	@Override
	public List<ContractUnionScheduleDto> getContractUnionScheduleList(final Long contractUnionId) {
		logger.info("ContractUnionScheduleDaoImpl -> getContractUnionScheduleList");
		List<ContractUnionScheduleDto> contractUnionScheduleDtoList = new ArrayList<ContractUnionScheduleDto>();
		try {
			contractUnionScheduleDtoList = sessionTemplate.selectList("contractUnionSheduleSqlMap.getContractUnionScheduleList", contractUnionId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionScheduleDtoList;
	}

	/**
	 * For adding/Updating/Deleting Contract Union Schedule
	 * 
	 */
	@Override
	public ContractUnionSchedule saveOrUpdateContractUnionSchedule(ContractUnionSchedule contractUnionSchedule) {
		logger.info("ContractUnionScheduleDaoImpl -> saveOrUpdateContractUnionSchedule");
		try {
			contractUnionSchedule = entityManager.merge(contractUnionSchedule);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionSchedule;
	}
	
	/**
	 * to get the all Contract Union Schedule combo list by contractUnionId
	 * 
	 * @author svangara
	 */

	@Override
	public List<ContractUnionScheduleComboDto> getContractUnionScheduleComboListByUnionId(Long contractUnionId) {
		logger.info("ContractUnionScheduleDaoImpl -> getContractUnionScheduleComboListByUnionId");
		List<ContractUnionScheduleComboDto> contractUnionScheduleComboListByUnionId = new ArrayList<ContractUnionScheduleComboDto>();
		try {
			contractUnionScheduleComboListByUnionId = sessionTemplate.selectList("contractUnionSheduleSqlMap.getContractUnionScheduleComboListByContractUnionId", contractUnionId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionScheduleComboListByUnionId;
	}
	
	/**
	 * To check contract union schedule is in use or not
	 */
	
	@Override
	public Long checkContractUnionScheduleIsInUseOrNot(final Long contractUnionScheduleId) {
		logger.info( "ContractUnionScheduleDaoImpl -> checkContractUnionScheduleIsInUseOrNot");
		Long cnt = 0L;
		try {
			cnt = sessionTemplate.selectOne("contractUnionSheduleSqlMap.checkContractUnionScheduleIsInUseOrNot", contractUnionScheduleId);
			if(cnt != null)
			cnt = cnt.longValue();
			
		} catch (Exception e) {
			e.printStackTrace();
		}
		return cnt;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	

}
