package com.capspay.dao.rules.impl;

import com.capspay.dao.rules.VacationAccrualDao;
import com.capspay.dto.rules.VacationAccrualDto;
import com.capspay.model.rules.VacationAccrual;
import com.capspay.model.rules.VacationAccrualEmployee;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.ArrayList;
import java.util.List;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import java.util.HashMap;
import java.util.Map;

@Repository
public class VacationAccrualDaoImpl implements VacationAccrualDao {
	
	private static final Logger logger = LoggerFactory.getLogger(VacationAccrualDaoImpl.class);

	@PersistenceContext
	@Autowired
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public VacationAccrual saveVacationAccrual(VacationAccrual vacationAccrual) {
		logger.info("VacationAccrualDaoImpl -> updateInvoiceBalance");
		VacationAccrual accrual=fetchVacationAccrual(vacationAccrual.getClientId());
		if(accrual!=null){
			vacationAccrual.setVacationAccrualId(accrual.getVacationAccrualId());
			return entityManager.merge(vacationAccrual);
		}else{
			return entityManager.merge(vacationAccrual);
		}
	}

	@Override
	public VacationAccrual fetchVacationAccrual(Integer clientId) {
		logger.info("VacationAccrualDaoImpl -> fetchVacationAccrual "+clientId);
		Map<String,Integer> params=new HashMap<>();
		params.put("clientId",clientId);
		return sessionTemplate.selectOne("vacationAccrualSqlMap.fetchVacationAccrual",params);
	}

	@Override
	public VacationAccrualEmployee getDateOfJoining(Integer clientId, Integer eorEmployeeId) {
		logger.info("VacationAccrualDaoImpl -> getVacationAccrualDate "+clientId);
		Map<String,Integer> params=new HashMap<>();
		params.put("clientId",clientId);
		params.put("eorEmployeeId",eorEmployeeId);
		return sessionTemplate.selectOne("vacationAccrualSqlMap.getDateOfJoining",params);
	}

	@Override
	public VacationAccrualEmployee saveVacationAccrualEmployee(VacationAccrualEmployee vacationAccrualEmployee) {
		logger.info("VacationAccrualDaoImpl -> saveVacationAccrualEmployee clientId:" + vacationAccrualEmployee.getClientId());
		VacationAccrualEmployee emp=getDateOfJoining(vacationAccrualEmployee.getClientId(),vacationAccrualEmployee.getEorEmployeeId());
		if(emp!=null){
			emp.setHireDate(vacationAccrualEmployee.getHireDate());
			emp.setIsExcludeFromCalculation(vacationAccrualEmployee.getIsExcludeFromCalculation());
			return entityManager.merge(emp);
		}else{
			return entityManager.merge(vacationAccrualEmployee);
		}
	}

	@Override
	public List<VacationAccrualDto> getVacationEmployeeDetails(Integer clientId,Integer eorEmployeeId) {
		logger.info("VacationAccrualDaoImpl -> getVacationEmployeeDetails "+clientId);
		Map<String,Integer> params=new HashMap<>();
		params.put("clientId",clientId);
		params.put("eorEmployeeId",eorEmployeeId);
		List<VacationAccrualDto> vacationAccrualDto = sessionTemplate.selectList("vacationAccrualSqlMap.getVacationEmployeeDetails",params);
		return vacationAccrualDto;
	}

}