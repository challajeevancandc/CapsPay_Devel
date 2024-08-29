package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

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

	@Override
	public List<ContractUnionScheduleDto> getContractUnionScheduleList(final Integer contractUnionId) {
		logger.info("ContractUnionScheduleDaoImpl -> getContractUnionScheduleList");
		List<ContractUnionScheduleDto> contractUnionScheduleDtoList = new ArrayList<ContractUnionScheduleDto>();
		contractUnionScheduleDtoList = sessionTemplate.selectList("contractUnionSheduleSqlMap.getContractUnionScheduleList", contractUnionId);
		return contractUnionScheduleDtoList;
	}

	@Override
	public ContractUnionSchedule saveOrUpdateContractUnionSchedule(ContractUnionSchedule contractUnionSchedule) {
		logger.info("ContractUnionScheduleDaoImpl -> saveOrUpdateContractUnionSchedule");
		contractUnionSchedule = entityManager.merge(contractUnionSchedule);
		return contractUnionSchedule;
	}

	@Override
	public List<ContractUnionScheduleComboDto> getContractUnionScheduleComboListByUnionId(Integer contractUnionId) {
		logger.info("ContractUnionScheduleDaoImpl -> getContractUnionScheduleComboListByUnionId");
		List<ContractUnionScheduleComboDto> contractUnionScheduleComboListByUnionId = new ArrayList<ContractUnionScheduleComboDto>();
		contractUnionScheduleComboListByUnionId = sessionTemplate.selectList("contractUnionSheduleSqlMap.getContractUnionScheduleComboListByContractUnionId", contractUnionId);
		return contractUnionScheduleComboListByUnionId;
	}

	@Override
	public Integer checkContractUnionScheduleIsInUseOrNot(final Integer contractUnionScheduleId) {
		logger.info("ContractUnionScheduleDaoImpl -> checkContractUnionScheduleIsInUseOrNot");
		Integer cnt = 0;
		cnt = sessionTemplate.selectOne("contractUnionSheduleSqlMap.checkContractUnionScheduleIsInUseOrNot", contractUnionScheduleId);
//		if (cnt != null)
//			cnt = cnt.longValue();
		return cnt;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public Map<String,Object> getContractDetailsByScheduleId(Integer contractUnionScheduleId) {
		return sessionTemplate.selectOne("contractUnionSheduleSqlMap.getContractDetailsByScheduleId",contractUnionScheduleId);
	}

}
