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
	
	/**
	 * check  contract union exists or not
	 */
	@Override
	public Long checkContractUnionExistsOrNot(final Long unionLocalId ,final Long contractId)
	{
		logger.info( "UnionDaoImpl -> checkUnionIsInUseOrNot");
		Long cnt = 0L;
		try {
			Query query = entityManager.createNativeQuery("SELECT COUNT(*) AS count FROM hg_union_contract  WHERE Deleted = 0 "+
												          "AND IDCONTRACT = :contractId "+
												          "AND IDUNIONLOCAL = :unionLocalId");
			query.setParameter("contractId", contractId);
			query.setParameter("unionLocalId", unionLocalId);
			Number count = (Number)query.getSingleResult();
			if(count != null)
			cnt = count.longValue();
			
		} catch (Exception e) {
			e.printStackTrace();
		}
		return cnt;
	}
	
	/**
	 * check  contract union is in use or not before delete
	 */
	@Override
	public Long checkContractUnionIsInUseOrNot(final Long unionLocalId )
	{
		logger.info( "UnionDaoImpl -> checkUnionIsInUseOrNot");
		Long cnt = 0L;
		try {
			Query query = entityManager.createNativeQuery(" SELECT MAX(t1.idUnionLocal) FROM ax_union_local t1 "
					+ "INNER JOIN hg_union_contract t2 ON t2.idUnionLocal = t1.idUnionLocal "
					+ "INNER JOIN em_project_employee t3 ON t3.idContract = t2.idContract "
					+ "WHERE t1.idUnionLocal = :unionLocalId");
			query.setParameter("unionLocalId", unionLocalId);
			Number count = (Number)query.getSingleResult();
			if(count != null)
			cnt = count.longValue();
			
		} catch (Exception e) {
			e.printStackTrace();
		}
		return cnt;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	

}
