package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractUnionDao;
import com.capspay.model.setup.ContractUnions;

@Repository
public class ContractUnionDaoImpl implements ContractUnionDao{
	
	private static final Logger logger = LoggerFactory.getLogger(CostGroupDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@SuppressWarnings("unchecked")
	@Override
	public List<ContractUnions> getContractUnionList(Long contractId) {
		logger.info("ContractUnionDaoImpl -> getContractUnionList");
		Query query = entityManager.createNamedQuery(ContractUnions.GET_CONTRACT_UNION_LIST);
		query.setParameter("contractId", contractId);
		return (List<ContractUnions>) query.getResultList();
	}

	@Override
	public ContractUnions saveOrUpdateContractUnion(ContractUnions contractUnions) {
		logger.info("ContractUnionDaoImpl -> getContractUnionList");
		contractUnions = entityManager.merge(contractUnions);
		return contractUnions;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
