package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractUnionDao;
import com.capspay.model.setup.ContractUnion;
import com.capspay.model.setup.Union;

@Repository
public class ContractUnionDaoImpl implements ContractUnionDao{
	
	private static final Logger logger = LoggerFactory.getLogger(CostGroupDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * get contract union list based upon contract id
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<ContractUnion> getContractUnionList(final Long contractId) {
		logger.info("ContractUnionDaoImpl -> getContractUnionList");
		Query query = entityManager.createNamedQuery(ContractUnion.GET_CONTRACT_UNION_LIST);
		query.setParameter("contractId", contractId);
		return (List<ContractUnion>) query.getResultList();
	}

	/**
	 * save or update contract union
	 */
	@Override
	public ContractUnion saveOrUpdateContractUnion(ContractUnion contractUnion) {
		logger.info("ContractUnionDaoImpl -> saveOrUpdateContractUnion");
		contractUnion = entityManager.merge(contractUnion);
		return contractUnion;
	}

	/**
	 * get union information based upon union local id
	 */
	@Override
	public Union getUnionByUnionLocalId(final Long unionLocalId) {
		logger.info("ContractUnionDaoImpl -> getUnionByUnionLocalId");
		Union union = new Union();
		try {
			union = entityManager.find(Union.class, unionLocalId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return union;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	

}
