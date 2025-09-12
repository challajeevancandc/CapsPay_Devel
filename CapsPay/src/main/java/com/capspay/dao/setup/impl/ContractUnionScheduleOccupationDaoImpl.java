package com.capspay.dao.setup.impl;

import java.util.*;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dao.common.CommonDao;
import com.capspay.utils.CommonUtil;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractUnionScheduleOccupationDao;
import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;
import com.capspay.dto.setup.ContractUnionScheduleOccupationDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;
import com.capspay.model.setup.ContractUnionScheduleOccupation;

/**
 * @author svangara
 * 
 */
@Repository
public class ContractUnionScheduleOccupationDaoImpl implements ContractUnionScheduleOccupationDao {

	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleOccupationDaoImpl.class);

	@PersistenceContext
	EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Autowired
	private SqlSessionTemplate externalRSessionTemplate;

	@Autowired
	CommonDao commonDao;

	@Override
	public List<TimecardOccupationComboDto> getOccupationComboListForTimecard(Integer clientId, Integer projectId, String unionId, Integer locationId, String contractType, Integer isHRCSchedules) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> getOccupationComboListForTimecard");
		List<TimecardOccupationComboDto> contractUnionScheduleOccupationComboList = new ArrayList<TimecardOccupationComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("unionId", unionId);
		params.put("locationId", locationId);
		params.put("contractType", contractType);
		params.put("isHRCSchedules", isHRCSchedules);
		contractUnionScheduleOccupationComboList = sessionTemplate.selectList("contractUnionSheduleOccupationSqlMap.getOccupationComboListForTimecard", params);
		for (int i=0; i<contractUnionScheduleOccupationComboList.size(); i++) {
			contractUnionScheduleOccupationComboList.get(i).setJobTitle(CommonUtil.nullCheck(contractUnionScheduleOccupationComboList.get(i).getDescription()));
		}
		return contractUnionScheduleOccupationComboList;
	}
	
	@Override
	public List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(Integer contractUnionScheduleId) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> getContractUnionScheduleOccupationComboListByScheduleId");
		List<ContractUnionScheduleOccupationComboDto> contractUnionScheduleOccupationComboList = new ArrayList<ContractUnionScheduleOccupationComboDto>();
		contractUnionScheduleOccupationComboList = sessionTemplate.selectList("contractUnionSheduleOccupationSqlMap.getContractUnionScheduleOccupationComboListByScheduleId", contractUnionScheduleId);
		return contractUnionScheduleOccupationComboList;
	}

	@Override
	public List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationList(final Integer contractUnionScheduleId, final int isActive) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> getContractUnionScheduleOccupationList");
		List<ContractUnionScheduleOccupationDto> contractUnionScheduleOccupationList = new ArrayList<ContractUnionScheduleOccupationDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractUnionScheduleId", contractUnionScheduleId);
		params.put("isActive", isActive);
		contractUnionScheduleOccupationList = sessionTemplate.selectList("contractUnionSheduleOccupationSqlMap.getContractUnionScheduleOccupationList", params);
		return contractUnionScheduleOccupationList;
	}

	@Override
	public ContractUnionScheduleOccupation saveOrUpdateContractUnionScheduleOccupation(ContractUnionScheduleOccupation contractUnionScheduleOccupation) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> saveOrUpdateContractUnionScheduleOccupation");
		contractUnionScheduleOccupation = entityManager.merge(contractUnionScheduleOccupation);
		return contractUnionScheduleOccupation;
	}

	@Override
	public Long checkScheduleOccupationInUseInPayCard(final Integer contractUnionScheduleOccupationId) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> checkScheduleOccupationInUseInPayCard");
		return sessionTemplate.selectOne("contractUnionSheduleOccupationSqlMap.checkScheduleOccupationInUseInPayCard", contractUnionScheduleOccupationId);
	}

	@Override
	public Long checkScheduleOccupationInUseOnDay(final Integer contractUnionScheduleOccupationId) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> checkScheduleOccupationInUseOnDay");
		return sessionTemplate.selectOne("contractUnionSheduleOccupationSqlMap.checkScheduleOccupationInUseOnDay", contractUnionScheduleOccupationId);
	}

	@Override
	public List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationListByColumns(String occupationCode, String occupationType) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> getContractUnionScheduleOccupationListByColumns");
		List<ContractUnionScheduleOccupationDto> contractUnionScheduleOccupationListByColumns = new ArrayList<ContractUnionScheduleOccupationDto>();
		StringBuilder buf = new StringBuilder();
		buf.append(" AND t1.").append(occupationType).append(" LIKE '").append(occupationCode).append("%'");
		Map<String, String> params = new HashMap<String, String>();
		params.put("whereClause", buf.toString());
		contractUnionScheduleOccupationListByColumns = sessionTemplate.selectList("contractUnionSheduleOccupationSqlMap.getContractUnionScheduleOccupationListByColumns", params);
		return contractUnionScheduleOccupationListByColumns;
	}
	@Override
	public void deleteContractUnionScheduleOccupation(List<ContractUnionScheduleOccupationDto> contractUnionScheduleOccupationDto)throws Exception {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> deleteContractUnionScheduleOccupation");
		String msg="",methodName = new Throwable().getStackTrace()[0].getMethodName(),step="DeleteOccupation";
		for(ContractUnionScheduleOccupationDto cusoList: contractUnionScheduleOccupationDto){
			Integer scheduleOccId = cusoList.getContractUnionScheduleOccupationId();
			ContractUnionScheduleOccupation csu = entityManager.find(ContractUnionScheduleOccupation.class, scheduleOccId);
			CommonUtil.checkConcurrencyControl(cusoList.getUpdateCount(), csu.getUpdateCount());
		}
		for(ContractUnionScheduleOccupationDto cusoList:contractUnionScheduleOccupationDto) {
			Integer inUse = null, scheduleOccId = cusoList.getContractUnionScheduleOccupationId();
			ContractUnionScheduleOccupation csu = entityManager.find(ContractUnionScheduleOccupation.class, scheduleOccId);
			CommonUtil.checkConcurrencyControl(cusoList.getUpdateCount(), csu.getUpdateCount());
			inUse = sessionTemplate.selectOne("contractUnionSheduleOccupationSqlMap.isContractUnionScheduleOccupationInUse", scheduleOccId);
			if (CommonUtil.nullCheck(inUse) == 0) {
				csu.setDeleted(1);
				csu.setUpdateCount(cusoList.getUpdateCount() + 1);
				csu.setUpdateUser(cusoList.getUpdateUser());
				csu.setUpdateDatetime(new Date());
				entityManager.merge(csu);
				commonDao.saveAPILog(methodName,step,"Deleting Occupation :"+csu.getContractUnionScheduleOccupationId() +" - "+csu.getDescription(),csu.getUpdateUser()+"");
				//sessionTemplate.update("contractUnionSheduleOccupationSqlMap.deleteContractUnionScheduleOccupation", contractUnionScheduleOccupationDto);
			} else {
				msg+="'"+csu.getDescription()+"' ";
			}
				}
		if(!"".equals(msg)){
			throw new Exception("Occupations "+msg+" cannot be deleted when they are in use");
		}
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public List<TimecardOccupationComboDto> getJobTitlesByParams(Integer clientId, Integer projectId, String unionId, Integer locationId, String contractType, Integer isHRCSchedules) {
		List<TimecardOccupationComboDto> contractUnionScheduleOccupationComboList = new ArrayList<TimecardOccupationComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("unionId", unionId);
		params.put("locationId", locationId);
		params.put("contractType", contractType);
		params.put("isHRCSchedules", isHRCSchedules);
		contractUnionScheduleOccupationComboList = sessionTemplate.selectList("contractUnionSheduleOccupationSqlMap.getJobTitlesByParams", params);
		return contractUnionScheduleOccupationComboList;
	}

	@Override
	public List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationListByScheduleId(Integer contractUnionScheduleId, String occupationCode) throws Exception{
		List<ContractUnionScheduleOccupationComboDto> contractUnionScheduleOccupationComboList = new ArrayList<ContractUnionScheduleOccupationComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractUnionScheduleId", contractUnionScheduleId);
		params.put("occupationCode", occupationCode);
		contractUnionScheduleOccupationComboList = sessionTemplate.selectList("contractUnionSheduleOccupationSqlMap.getContractUnionScheduleOccupationListByScheduleId", params);
		return contractUnionScheduleOccupationComboList;
	}

	public List<Map<String,Object>> getOccupationListByParams(Integer eorId, Integer projectId, String searchString) throws Exception{
		List<Map<String,Object>> occupationList = new ArrayList<Map<String,Object>>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("projectId", projectId);
		params.put("searchString", searchString);
		occupationList = externalRSessionTemplate.selectList("contractUnionSheduleOccupationSqlMap.getOccupationListByParams", params);
		return occupationList;
	}

	@Override
	public List<Map<String,Object>> getOccupationListByClientParentId(Integer eorId, Integer clientParentId, Integer clientId, Integer projectId, String searchString) throws Exception{
		List<Map<String,Object>> occupationList = new ArrayList<Map<String,Object>>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientParentId", clientParentId);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("searchString", searchString);
		occupationList = externalRSessionTemplate.selectList("contractUnionSheduleOccupationSqlMap.getOccupationListByClientParentId", params);
		return occupationList;
	}


	@Override
	public List<Map<String,Object>> getContractUnionScheduleOccupationListByPrams(String occCode, String occDesc,Integer projectId,String locationCode,String zipCode,Integer eorEmployeeId) throws Exception{
		List<Map<String,Object>> occupationList = new ArrayList<Map<String,Object>>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("occCode", occCode);
		params.put("occDesc", occDesc);
		params.put("projectId", projectId);
		params.put("locationCode", locationCode);
		params.put("zipCode", zipCode);
		params.put("eorEmployeeId", eorEmployeeId);
		occupationList = externalRSessionTemplate.selectList("contractUnionSheduleOccupationSqlMap.getContractUnionScheduleOccupationListByPrams", params);
		return occupationList;
	}

	@Override
	public List<Map<String,Object>> getContractUnionScheduleByScheduleOccupationId(Integer scheduleOccupationId) throws Exception{
		List<Map<String,Object>> occupationList = new ArrayList<Map<String,Object>>();
		occupationList = externalRSessionTemplate.selectList("contractUnionSheduleOccupationSqlMap.getContractUnionScheduleByScheduleOccupationId", scheduleOccupationId);
		return occupationList;
	}

	@Override
	public List<Map<String,Object>> getContractUnionScheduleByScheduleOccupationDescription(Integer scheduleId, String occDesc) throws Exception{
		List<Map<String,Object>> occupationList = new ArrayList<Map<String,Object>>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("scheduleId", scheduleId);
		params.put("occDesc", occDesc);
		occupationList = externalRSessionTemplate.selectList("contractUnionSheduleOccupationSqlMap.getContractUnionScheduleByScheduleOccupationDescription", params);
		return occupationList;
	}

}
