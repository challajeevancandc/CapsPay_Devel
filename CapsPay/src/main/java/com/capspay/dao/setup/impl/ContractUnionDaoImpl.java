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

import com.capspay.dao.setup.ContractUnionDao;
import com.capspay.dto.combo.ContractUnionComboDto;
import com.capspay.model.setup.ContractUnion;
import com.capspay.model.setup.Union;

@Repository
public class ContractUnionDaoImpl implements ContractUnionDao{
	
	private static final Logger logger = LoggerFactory.getLogger(CostGroupDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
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
		logger.info( "ContractUnionDaoImpl -> checkContractUnionExistsOrNot");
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
		logger.info( "ContractUnionDaoImpl -> checkContractUnionIsInUseOrNot");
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
	
	
	/**
	 * get missing contract union combo list
	 */
	
	@SuppressWarnings("unchecked")
	@Override
	public List<Object[]> getMissingContractUnionComboListByContractId(final Long contractId) {
		logger.info("ContractUnionDaoImpl -> getMissingContractUnionComboList");
		List<Object[]> missingContractUnionComboList = new ArrayList<Object[]>();
		try {
			Query query = entityManager.createNativeQuery("SELECT 0 AS idunioncontract ,t2.UNION_ID AS unionId "
					+ ",t2.DESCRIPTION AS description, t2.idUnionLocal AS idunionlocal FROM ax_union_local t2"
					+ " LEFT OUTER JOIN hg_union_contract t1"
					+ " ON t1.idUnionLocal = t2.idUnionLocal AND t1.Deleted = 0 AND t1.idContract = :contractId" 
					+ " WHERE t2.Deleted = 0 AND t1.idUnionLocal IS NULL ORDER BY t2.UNION_ID, t2.DESCRIPTION ");
			query.setParameter("contractId", contractId);
			missingContractUnionComboList = query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return missingContractUnionComboList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	@Override
	public ContractUnion copyUnion(Long contractId,Long unionLocalId,Long contractIdTo,Long unionLocalIdTo,Long updateUser) {
		logger.info( "ContractUnionDaoImpl -> copyUnion");
		ContractUnion contractUnion = new ContractUnion();
		try {
			Query query = entityManager.createNativeQuery("EXEC usp_copy_union :contractId, :unionLocalId, :contractIdTo, :unionLocalIdTo, :updateUser");
			query.setParameter("contractId", contractId);
			query.setParameter("unionLocalId", unionLocalId);
			query.setParameter("contractIdTo", contractIdTo);
			query.setParameter("unionLocalIdTo", unionLocalIdTo);
			query.setParameter("updateUser", updateUser);
			query.executeUpdate();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnion;
	}

	/**
	 * to get the all Contract Union combo list by Contract Id
	 * 
	 * @author pdevi
	 */

	@Override
	public List<ContractUnionComboDto> getContractUnionComboListByContractId(Long contractId) {
		logger.info("ContractUnionDaoImpl -> getContractUnionComboListByContractId");
		List<ContractUnionComboDto> contractUnionComboListByContractId = new ArrayList<ContractUnionComboDto>();
		try {
			contractUnionComboListByContractId = sessionTemplate.selectList("contractUnionComboSqlMap.getContractUnionComboListByContractId", contractId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionComboListByContractId;
	}
	
	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}	
	
}
