package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractUnionBenefitDao;
import com.capspay.model.setup.ContractUnionBenefit;
import com.capspay.model.setup.BenefitGroup;

@Repository
public class ContractUnionBenefitDaoImpl implements ContractUnionBenefitDao{
	
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionBenefitDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	/**
	 * Get Contract Union Benefit list 
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<ContractUnionBenefit> getContractUnionBenefitList(final Long contractUnionId) {
		logger.info("ContractUnionBenefitDaoIpml -> getContractUnionBenefitList");
		List<ContractUnionBenefit> contractUnionBenefitList = new ArrayList<ContractUnionBenefit>();
		try {
			Query resultQuery = entityManager.createNamedQuery(ContractUnionBenefit.GET_CONTRACT_UNION_BENEFIT_LIST);
			resultQuery.setParameter("contractUnionId", contractUnionId);
			contractUnionBenefitList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionBenefitList;
		
	}
	
	/**
	 * Save or update Contract Union Benefit
	 */
	
	@Override
	public ContractUnionBenefit saveOrUpdateContractUnionBenefit(ContractUnionBenefit contractUnionBenefit){
		logger.info("ContractUnionBenefitDaoImpl -> saveOrUpdateContractUnionBenefit");
		try {
			contractUnionBenefit = entityManager.merge(contractUnionBenefit);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionBenefit;
	}
	
	/**
	 * Get benefit group information based upon benefitGroupId
	 */
	
	@Override
	public BenefitGroup getBenefitGroupById(final Long getBenefitGroupById){
		logger.info("ContractUnionBenefitDaoImpl -> getBenefitGroupById");
		BenefitGroup benefitGroup = new BenefitGroup();
		try {
			 benefitGroup = (BenefitGroup)entityManager.find(BenefitGroup.class, getBenefitGroupById);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return benefitGroup;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
