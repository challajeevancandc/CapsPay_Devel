package com.capspay.dao.setup.impl;

import java.util.ArrayList;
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

import com.capspay.dao.setup.ContractUnionDao;
import com.capspay.dto.combo.ContractUnionComboDto;
import com.capspay.dto.setup.ContractUnionDto;
import com.capspay.model.setup.ContractUnion;
import com.capspay.model.setup.Union;

@Repository
public class ContractUnionDaoImpl implements ContractUnionDao {

	private static final Logger logger = LoggerFactory.getLogger(CostGroupDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Autowired
	 private SqlSessionTemplate rptSessionTemplate;

	@Override
	public List<ContractUnionDto> getContractUnionList(final Integer contractId) {
		logger.info("ContractUnionDaoImpl -> getContractUnionList");
		return sessionTemplate.selectList("contractUnionComboSqlMap.getContractUnionList", contractId);
	}

	@Override
	public ContractUnion saveOrUpdateContractUnion(ContractUnion contractUnion) {
		logger.info("ContractUnionDaoImpl -> saveOrUpdateContractUnion");
		contractUnion = entityManager.merge(contractUnion);
		return contractUnion;
	}

	@Override
	public Union getUnionByUnionLocalId(final Integer unionLocalId) {
		logger.info("ContractUnionDaoImpl -> getUnionByUnionLocalId");
		Union union = new Union();
		union = entityManager.find(Union.class, unionLocalId);
		return union;
	}

	@Override
	public Integer checkContractUnionExistsOrNot(final Integer unionLocalId, final Integer contractId) {
		logger.info("ContractUnionDaoImpl -> checkContractUnionExistsOrNot");
		Query query = entityManager
				.createNativeQuery("SELECT COUNT(*) AS count FROM capspay.hg_union_contract  WHERE is_deleted = 0 "
						+ "AND contract_id = :contractId "
						+ "AND union_local_id = :unionLocalId");
		query.setParameter("contractId", contractId);
		query.setParameter("unionLocalId", unionLocalId);
		Integer count = (Integer) query.getSingleResult();
		/*if (count != null)
			cnt = count.longValue();*/
		return count;
	}

	@Override
	public Integer checkContractUnionIsInUseOrNot(final Integer unionLocalId, final Integer contractId) {
		logger.info("ContractUnionDaoImpl -> checkContractUnionIsInUseOrNot");
		Query query = entityManager
				.createNativeQuery("SELECT MAX(t1.union_local_id) "
						+ "FROM capspay.ax_union_local t1 "
						+ "INNER JOIN capspay.hg_union_contract t2 ON t2.union_local_id=t1.union_local_id AND t2.is_deleted=0 "
						+ "INNER JOIN capspay.em_project_employee t3 ON t3.contract_id=t2.contract_id AND t3.union_contract_id=t2.union_contract_id "
						+ "AND t3.is_deleted=0 "
						+ "WHERE t1.union_local_id = :unionLocalId "
						+ "AND t2.contract_id = :contractId "
						+ "AND t1.is_deleted=0");
		query.setParameter("unionLocalId", unionLocalId);
		query.setParameter("contractId", contractId);
		Integer count =  (Integer) query.getSingleResult();
		/*if (count != null)
			cnt = count.longValue();*/
		return count;
	}

	@Override
	public List<ContractUnionComboDto> getMissingContractUnionComboListByContractId(final Integer contractId) {
		logger.info("ContractUnionDaoImpl -> getMissingContractUnionComboList");
		return sessionTemplate.selectList("contractUnionComboSqlMap.getContractUnionComboListByContractId", contractId);
	}

	@Override
	public ContractUnion copyUnion(Integer contractId, Integer unionLocalId,Integer contractIdTo, Integer unionLocalIdTo, Integer updateUser) {
		logger.info("ContractUnionDaoImpl -> copyUnion");
		ContractUnion contractUnion = new ContractUnion();
		Query query = entityManager.createNativeQuery("EXEC capspay.usp_copy_union :contractId, :unionLocalId, :contractIdTo, :unionLocalIdTo, :updateUser");
		query.setParameter("contractId", contractId);
		query.setParameter("unionLocalId", unionLocalId);
		query.setParameter("contractIdTo", contractIdTo);
		query.setParameter("unionLocalIdTo", unionLocalIdTo);
		query.setParameter("updateUser", updateUser);
		query.executeUpdate();
		return contractUnion;
	}

	@Override
	public List<ContractUnionComboDto> getContractUnionComboListByContractId(Integer contractId) {
		logger.info("ContractUnionDaoImpl -> getContractUnionComboListByContractId");
		List<ContractUnionComboDto> contractUnionComboListByContractId = new ArrayList<ContractUnionComboDto>();
		contractUnionComboListByContractId = sessionTemplate.selectList("contractUnionComboSqlMap.getContractUnionComboListByContractId", contractId);
		return contractUnionComboListByContractId;
	}
	@Override
	public void deleteContractUnion(List<ContractUnionDto> contractUnionDto) {		
		logger.info("ContractUnionDaoImpl -> deleteContractUnion");
		sessionTemplate.update("contractUnionComboSqlMap.deleteContractUnion", contractUnionDto);
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	@Override
	public Map<String,String> checkContractUnionInUse(Integer contractUnionId) throws Exception {
		Map<String, String> errorList = new HashMap<String, String>();
		errorList = rptSessionTemplate.selectOne("contractUnionComboSqlMap.checkContractInUse",contractUnionId);
		return errorList;
	}

}
