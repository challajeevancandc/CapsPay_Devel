package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.CostGroupDao;
import com.capspay.dto.combo.CostGroupComboDto;
import com.capspay.dto.setup.CostGroupDto;
import com.capspay.model.setup.CostGroup;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.CostGroupService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;

/**
 * 
 * @author svangara
 * 
 */
@Service(value = "costGroupService")
@Transactional
public class CostGroupServiceImpl extends ConcurrencyControllServiceUtility implements CostGroupService {
	private static final Logger logger = LoggerFactory.getLogger(CostGroupServiceImpl.class);

	@Autowired
	CostGroupDao costGroupDao;

	@Override
	public List<CostGroupDto> getCostGroupList(Integer eorId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) throws Exception {
		logger.info("CostGroupServiceImpl -> getCostGroupList");
		try {
			if (sortColumn == null || sortDirection.isEmpty()) {
				sortColumn = "t1.description";
			}
			
			if (sortDirection == null || sortDirection.isEmpty()) {
				sortDirection = "ASC";
			}
			
			StringBuilder sortParams = new StringBuilder();
			
			if ("description".equalsIgnoreCase(sortColumn)) {
				sortParams.append("t1.description " + sortDirection + ", t1.cost_group");
			} else {
				if ("costGroup".equalsIgnoreCase(sortColumn)) {
					sortParams.append("t1.cost_group " + sortDirection + ", t1.description");
				} else if ("accountType".equalsIgnoreCase(sortColumn)) {
					sortParams.append("t1.acct_type " + sortDirection + ", t1.cost_group");
				}
				else {
					sortParams.append("t1.cost_group");
				}
			}
			StringBuilder filterParams = getFilterParams(filter);
			return costGroupDao.getCostGroupList(eorId, page, startIndex, pageSize, sortParams.toString(), filterParams.toString());
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public Integer getTotalCostGroup(Integer eorId, String filter) throws Exception {
		logger.info("CostGroupServiceImpl -> getTotalCostGroup");
		try {
			StringBuilder filterParams = getFilterParams(filter);
			return costGroupDao.getTotalCostGroup(eorId, filterParams.toString());
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	private StringBuilder getFilterParams(String filterParam) {
		StringBuilder filterParams = new StringBuilder();
		
		if (filterParam != null && !filterParam.isEmpty()) {
			
			List<Filter> filterList  = JsonUtil.getJsonFilterObject(filterParam);
			
			for (Filter filter : filterList) {
				if ("costGroup".equals(filter.getProperty())) {
					filterParams.append(" AND t1.cost_group LIKE '%").append(filter.getValue()).append("%'");
				} else if ("description".equals(filter.getProperty())) {
					filterParams.append(" AND t1.description LIKE '%").append(filter.getValue()).append( "%'");
				} else if ("accountType".equals(filter.getProperty())) {
					filterParams.append(" AND t1.acct_type LIKE '%").append(filter.getValue()).append("%'");
				}
			}
		} else {
			filterParams.append(" AND 1 = 1 ");	
		}
		
		return filterParams;
	}
	
	@Override
	public CostGroupDto saveOrUpdateCostGroup(CostGroupDto costGroupDto) throws Exception {
		logger.info("CostGroupServiceImpl -> saveOrUpdateCostGroup");
		try {
			CostGroup costGroup = new CostGroup();
			//Concurrency control
			if (costGroupDto.getCostGroupId() != null && costGroupDto.getCostGroupId() > 0) {
				costGroup = getEntityById(CostGroup.class, costGroupDto.getCostGroupId());
				checkConcurrencyControl(costGroup.getUpdateCount(), costGroupDto.getUpdateCount());
			}
			BeanUtils.copyProperties(costGroupDto, costGroup);
			
			//Save/Update/Delete CostGroup
			if (costGroup.getCostGroupId() == null || costGroup.getCostGroupId() <= 0) {
				costGroup.setCostGroupId(null);
				costGroup.setUpdateCount(0);
			} else {
				costGroup.setUpdateCount(costGroupDto.getUpdateCount() + 1);
			}
			if (costGroup.getEorId() == null || costGroup.getEorId() <= 0) {
				costGroup.setEorId(null);
			}
			costGroup.setUpdateDatetime(new Date());
			costGroup = this.costGroupDao.saveOrUpdateCostGroup(costGroup);
			
			//Copy COst Group 
			if (costGroupDto.getIsCopyCostGroup() == 1) {
				this.costGroupDao.copyCostGroup(costGroupDto.getOldCostGroupId(), costGroup.getCostGroupId(), costGroupDto.getUpdateUser());
			}

			BeanUtils.copyProperties(costGroup, costGroupDto);
			return costGroupDto;
		} catch (BeansException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<CostGroupComboDto> getCostGroupComboList(Integer eorId, String costGroup, Integer costGroupId) throws Exception {
		logger.info("CostGroupServiceImpl -> getCostGroupComboList");
		try {
			if (costGroup == null) {
				costGroup = ApplicationConstants.EMPTY_STRING;
			} else {
				costGroup = costGroup.trim();
			}
			if (costGroupId == null) {
				costGroupId = 0;
			}
			List<CostGroupComboDto> costGroupComboDtoList = this.costGroupDao.getCostGroupComboList(eorId, costGroup, costGroupId);
			return costGroupComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setCostGroupDao(CostGroupDao costGroupDao) {
		this.costGroupDao = costGroupDao;
	}

}
