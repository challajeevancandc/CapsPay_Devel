package com.capspay.dao.setup.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractDao;
import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.setup.ContractDto;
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
	
	@Autowired
	private SqlSessionTemplate sessiontemplate;

	@Override
	public List<ContractDto> getContractList() {
		logger.info("ContractDaoImpl -> getContractList");
		return sessiontemplate.selectList("contractSqlMap.getContractList");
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
		return entityManager.merge(contract);
	}
	

	/**
	 * Method to check contract is in use or not before delete
	 * @param contractId
	 * @return
	 */
	@Override
	public Integer isContractInUse(final Long contractId) {
		logger.info("ContractDaoImpl -> isContractInUse");
		return sessiontemplate.selectOne("contractSqlMap.isContractInUse", contractId);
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
		logger.info("ContractDaoImpl -> copyContract");
		Query query = entityManager.createNativeQuery("EXEC usp_copy_contract :fromContractId, :toContractId, :updateUser");
		query.setParameter("fromContractId", fromContractId);
		query.setParameter("toContractId", toContractId);
		query.setParameter("updateUser", updateUser);
		query.executeUpdate();
	}
	
	@Override
	public List<ContractComboDto> getContractComboListForClient(Long clientId, String contractType, Long projectId) {
		logger.info("ContractDaoImpl -> getContractComboListForClient");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("clientId", clientId);
		parameterMap.put("contractType", contractType);
		parameterMap.put("projectId", projectId);
		return sessiontemplate.selectList("contractSqlMap.getContractComboListForClient", parameterMap);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	

}
