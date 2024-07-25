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
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.combo.ContractTypeComboDto;
import com.capspay.dto.setup.ContractDto;
import com.capspay.model.setup.Contract;

/**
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
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<ContractDto> getContractList() {
		logger.info("ContractDaoImpl -> getContractList");
		return sessionTemplate.selectList("contractSqlMap.getContractList");
	}

	@Override
	public Contract saveOrUpdateContract(Contract contract) {
		logger.info("ContractDaoImpl -> saveOrUpdateContract -> contractId: " + contract.getContractId());
		return entityManager.merge(contract);
	}

	@Override
	public Integer isContractInUse(final Integer contractId) {
		logger.info("ContractDaoImpl -> isContractInUse -> contractId: " + contractId);
		return sessionTemplate.selectOne("contractSqlMap.getContractInUse", contractId);
	}
	
	@Override
	public List<ContractComboDto> getContractComboList() {
		logger.info("ContractDaoImpl -> getContractComboList");
		return sessionTemplate.selectList("contractSqlMap.getContractComboList");
	}
	
	@Override
	public List<ContractComboDto> getContractListByContractType(String contractType) {
		logger.info("ContractDaoImpl -> getContractListByContractType");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("contractType", contractType);
		return sessionTemplate.selectList("contractSqlMap.getContractComboList", parameterMap);
	}


	@Override
	public void copyContract(Integer fromContractId, Integer toContractId, Integer updateUser) {
		logger.info("ContractDaoImpl -> copyContract -> fromContractId: " + fromContractId + ", toContractId: " + toContractId + ", updateUser: " + updateUser);
		Query query = entityManager.createNativeQuery("EXEC capspay.usp_copy_contract :fromContractId, :toContractId, :updateUser");
		query.setParameter("fromContractId", fromContractId);
		query.setParameter("toContractId", toContractId);
		query.setParameter("updateUser", updateUser);
		query.executeUpdate();
	}

	@Override
	public List<ContractComboDto> getContractComboListForClient(Integer clientId, String contractType, Integer projectId) {
		logger.info("ContractDaoImpl -> getContractComboListForClient -> clientId: " + clientId + ", contractType: " + contractType + ", projectId: " + projectId);
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("clientId", clientId);
		parameterMap.put("contractType", contractType);
		parameterMap.put("projectId", projectId);
		return sessionTemplate.selectList("contractSqlMap.getContractComboListForClient", parameterMap);
	}
	
	@Override
	public List<ContractComboDto> getContractComboListForHourcard(Integer clientId, String contractType, Integer projectId) {
		logger.info("ContractDaoImpl -> getContractComboListForHourcard -> clientId: " + clientId + ", contractType: " + contractType + ", projectId: " + projectId);
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("clientId", clientId);
		parameterMap.put("contractType", contractType);
		parameterMap.put("projectId", projectId);
		return sessionTemplate.selectList("contractSqlMap.getContractComboListForHourcard", parameterMap);
	}
	
	@Override
	public List<ContractTypeComboDto> getContractTypeComboList(Integer clientId, Integer projectId) {
		logger.info("ContractDaoImpl -> getContractTypeComboList -> clientId: " + clientId + ", projectId: " + projectId);
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("clientId", clientId);
		parameterMap.put("projectId", projectId);
		return sessionTemplate.selectList("contractSqlMap.getContractTypeComboList", parameterMap);
	}
	
	@Override
	public Boolean isSOHAppliesForContract(Integer contractId) {
		logger.info("ContractDaoImpl -> getContractTypeComboList -> contractId: " + contractId);
		contractId = sessionTemplate.selectOne("contractSqlMap.isSOHAppliesForContract", contractId);
		if(contractId == null) {
			return false;
		}
		return true;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	@Override
	public Integer validateContractTypeId(Integer clientId,Integer contractTypeId,Integer projectId) {
		logger.info("ContractDaoImpl -> getContractComboList -> clientId: " + clientId + ", contractTypeId: " + contractTypeId + ", projectId: " + projectId);
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("clientId", clientId);
		parameterMap.put("contractTypeId", contractTypeId);
		parameterMap.put("projectId", projectId);
		
		
		return sessionTemplate.selectOne("contractSqlMap.validateContractTypeId",parameterMap);
	}
}
