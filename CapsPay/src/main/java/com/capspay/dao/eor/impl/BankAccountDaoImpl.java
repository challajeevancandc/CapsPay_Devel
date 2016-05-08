package com.capspay.dao.eor.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.BankAccountDao;
import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.eor.BankAccountDto;

/**
 * DB layer for aa_bank table
 * 
 * @author pdevi
 * 
 */
@Repository
public class BankAccountDaoImpl implements BankAccountDao {
	
	private static final Logger logger = LoggerFactory.getLogger(BankAccountDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<BankAccountDto> getBankAccountList(Integer eorId) {
		logger.info("BankAccountDaoImpl -> getBankAccountList");
		List<BankAccountDto> bankAccountList = new ArrayList<BankAccountDto>();
		BankAccountDto bankAccount = new BankAccountDto();
		bankAccount.setEorId(eorId);
		bankAccountList = sessionTemplate.selectList("bankAccountSqlMap.getBankAccountsList", bankAccount);
		return bankAccountList;
	}
	
	@Override
	public List<BankAccountComboDto> getBankAccountComboListAP(Integer eorId, String bankNumber) {
		logger.info("BankAccountDaoImpl -> getBankAccountComboListAP");
		List<BankAccountComboDto> bankAccountList = new ArrayList<BankAccountComboDto>();
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("eorId", eorId);
		parameterMap.put("bankNumber", bankNumber);
		bankAccountList = sessionTemplate.selectList("bankAccountSqlMap.getBankAccountComboListAP", parameterMap);
		return bankAccountList;
	}
	
	@Override
	public List<BankAccountComboDto> getBankAccountComboList(Integer eorId, String bankNumber) {
		logger.info("BankAccountDaoImpl -> getBankAccountComboList");
		List<BankAccountComboDto> bankAccountList = new ArrayList<BankAccountComboDto>();
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("eorId", eorId);
		parameterMap.put("bankNumber", bankNumber);
		bankAccountList = sessionTemplate.selectList("bankAccountSqlMap.getBankAccountComboList", parameterMap);
		return bankAccountList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
