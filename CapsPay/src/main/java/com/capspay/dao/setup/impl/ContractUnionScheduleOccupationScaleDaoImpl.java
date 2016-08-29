package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractUnionScheduleOccupationScaleDao;
import com.capspay.dto.setup.ContractUnionScheduleOccupationScaleDto;
import com.capspay.model.setup.ContractUnionScheduleOccupationScale;

/**
 * 
 * @author svangara
 * 
 */
@Repository
public class ContractUnionScheduleOccupationScaleDaoImpl implements ContractUnionScheduleOccupationScaleDao {

	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleOccupationScaleDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	@SuppressWarnings("unchecked")
	public List<ContractUnionScheduleOccupationScale> getContractUnionScheduleOccupationScaleList(Integer contractUnionScheduleOccupationId) {
		logger.info("ContractUnionScheduleOccupationScaleDaoImpl -> getContractUnionScheduleOccupationScaleList");
		List<ContractUnionScheduleOccupationScale> occupationScaleList = new ArrayList<ContractUnionScheduleOccupationScale>();
		Query resultQuery = entityManager.createNamedQuery(ContractUnionScheduleOccupationScale.GET_CONTRACT_UNION_SCHEDULE_OCCUPATION_SCALE_LIST);
		resultQuery.setParameter("contractUnionScheduleOccupationId", contractUnionScheduleOccupationId);
		occupationScaleList = resultQuery.getResultList();
		return occupationScaleList;
	}

	@Override
	public ContractUnionScheduleOccupationScale saveOrUpdateContractUnionScheduleOccupationScale(ContractUnionScheduleOccupationScale occupationScale) {
		logger.info("ContractUnionScheduleOccupationScaleDaoImpl -> saveOrUpdateContractUnionScheduleOccupationScale");
		occupationScale = entityManager.merge(occupationScale);
		return occupationScale;
	}
	
	@Override
	public List<ContractUnionScheduleOccupationScaleDto> getContractScheduleRateByContractId(Integer contractId) {
		return sessionTemplate.selectList("contractSqlMap.getContractScheduleRateByContractId", contractId);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
