package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractDao;
import com.capspay.model.setup.Contract;

/**
 * DB layer for hg_contract(contracts) table
 * 
 * @author pdevi
 * 
 */
@Repository
public class ContractDaoImpl implements ContractDao {
	private static final Logger logger = LoggerFactory.getLogger(ContractDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<Contract> getContractList(Integer page, Integer startIndex,Integer pageSize, String sortColumn, String sortDirection,String filter) {
		logger.info("ContractDaoImpl -> getContractList");
		return (List<Contract>) entityManager.createNamedQuery(Contract.GET_CONTRACT_LIST).getResultList();
	}

	public Long getTotalContracts(String filter) {
		/*
		 * Session session = this.sessionFactory.getCurrentSession(); Criteria
		 * criteria = session.createCriteria(Contract.class);
		 * criteria.add(Restrictions.ne("deleted", 1)); if (filter != null) {
		 * JsonElement root = new JsonParser().parse(filter); JsonArray
		 * jsonArray = root.getAsJsonArray(); JsonObject jsonObject =
		 * jsonArray.get(0).getAsJsonObject(); String operator =
		 * jsonObject.get("operator").getAsString(); String value =
		 * jsonObject.get("value").getAsString(); String property =
		 * jsonObject.get("property").getAsString();
		 * 
		 * if (operator.equalsIgnoreCase("like")) {
		 * criteria.add(Restrictions.like(property, value, MatchMode.ANYWHERE));
		 * } } logger.info("ContractDaoImpl -> getTotalContracts"); Long
		 * totalResult = ((Long) criteria.setProjection(
		 * Projections.rowCount()).uniqueResult()).longValue();
		 */
		return null;

	}

	/**
	 * saving or update contract data to database .
	 */
	@Override
	public Contract saveOrUpdateContract(Contract contract) {

		logger.info("ContractDaoImpl -> saveOrUpdateContract");
		if (contract.getDeleted() == 1) {
			Long cnt = checkContractIsInUseOrNot(contract.getContractId());
			if (cnt > 0) {
				contract.setUpdateCount(-2);
			} else {
				contract = entityManager.merge(contract);
			}
		} else {
			contract = entityManager.merge(contract);
		}
		return contract;
	}
	

	/**
	 * Method to check contract is in use or not before delete
	 * @param contractId
	 * @return
	 */
	
	public Long checkContractIsInUseOrNot(final Long contractId )
	{
		logger.info("ContractDaoImpl -> checkContractIsInUseOrNot");
		Long cnt = 0L;
		Query query = entityManager.createNativeQuery("SELECT MAX(epe.idContract) as inUse "
						+ "FROM hg_contract t1 INNER JOIN em_project_employee epe  ON t1.idcontract = epe.idContract "
						+ "WHERE t1.idContract = :contractId AND t1.Deleted = 0");
		query.setParameter("contractId", contractId);
		Number count = (Number) query.getSingleResult();
		if (count != null)
			cnt = count.longValue();
		return cnt;
	}

	/**
	 * to get the all Contract Combo list
	 * 
	 * @author kshahu
	 */

	@SuppressWarnings("unchecked")
	@Override
	public List<Contract> getContractComboList(String filterByParam, String orderByParam1, String orderByParam2) {
		logger.info("ContractDaoImpl -> getContractComboList");
		return (List<Contract>) entityManager.createNamedQuery(Contract.GET_CONTRACT_COMBO_LIST).getResultList();
	}

	@Override
	public void copyContract(Long fromContractId, Long toContractId, Long updateUser) {
		logger.info("ContractDaoImpl -> getContractComboList");
		Query query = entityManager.createNativeQuery("EXEC usp_copy_contract :fromContractId, :toContractId, :updateUser");
		query.setParameter("fromContractId", fromContractId);
		query.setParameter("toContractId", toContractId);
		query.setParameter("updateUser", updateUser);
		query.executeUpdate();
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
