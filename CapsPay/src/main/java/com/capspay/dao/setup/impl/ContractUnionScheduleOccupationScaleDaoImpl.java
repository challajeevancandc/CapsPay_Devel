package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractUnionScheduleOccupationScaleDao;
import com.capspay.model.setup.ContractUnionScheduleOccupationScale;
/**
 * DB layer for hg_scale_rate(ContractUnionScheduleOccupationScale) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ContractUnionScheduleOccupationScaleDaoImpl implements ContractUnionScheduleOccupationScaleDao {

	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleOccupationScaleDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	
	@Override
	@SuppressWarnings("unchecked")
	public List<ContractUnionScheduleOccupationScale> getContractUnionScheduleOccupationScaleList(
			Long contractUnionScheduleOccupationId) {
		logger.info("ContractUnionScheduleOccupationScaleDaoImpl -> getContractUnionScheduleOccupationScaleList");
		List<ContractUnionScheduleOccupationScale> occupationScaleList = new ArrayList<ContractUnionScheduleOccupationScale>();
		try {
			Query resultQuery = entityManager.createNamedQuery(ContractUnionScheduleOccupationScale.GET_CONTRACT_UNION_SCHEDULE_OCCUPATION_SCALE_LIST);
			resultQuery.setParameter("contractUnionScheduleOccupationId", contractUnionScheduleOccupationId);
			occupationScaleList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return occupationScaleList;
	}

	/**
	 * saving or update ContractUnionScheduleOccupationScale data to database .
	 */
	@Override
	public ContractUnionScheduleOccupationScale saveOrUpdateContractUnionScheduleOccupationScale(
			ContractUnionScheduleOccupationScale occupationScale) {
		logger.info("ContractUnionScheduleOccupationScaleDaoImpl -> saveOrUpdateContractUnionScheduleOccupationScale");
		try {
			occupationScale = entityManager.merge(occupationScale);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return occupationScale;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
