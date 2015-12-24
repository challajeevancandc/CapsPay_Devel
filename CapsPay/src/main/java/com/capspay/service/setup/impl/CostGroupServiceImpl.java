package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.CostGroupDao;
import com.capspay.dto.combo.CostGroupComboDto;
import com.capspay.dto.setup.CostGroupDto;
import com.capspay.model.setup.CostGroup;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.CostGroupService;
import com.capspay.utils.ApplicationConstants;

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
			System.out.println(sortParams.toString());
//			StringBuilder filterParams = getFilterParams(filterParam);
			return costGroupDao.getCostGroupList(eorId, page, startIndex, pageSize, sortParams.toString(), filter);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public Integer getTotalCostGroup(Integer eorId) throws Exception {
		logger.info("CostGroupServiceImpl -> getTotalCostGroup");
		try {
			return costGroupDao.getTotalCostGroup(eorId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public CostGroupDto saveOrUpdateCostGroup(CostGroupDto costGroupDto) throws Exception {
		logger.info("CostGroupServiceImpl -> saveOrUpdateCostGroup");
		Integer oldCostGroupId = costGroupDto.getCostGroupId();
		try {
			CostGroup costGroup = new CostGroup();
			//Concurrency control
			if (costGroupDto.getCostGroupId() != null && costGroupDto.getCostGroupId() > 0) {
				costGroup = getEntityById(CostGroup.class, costGroupDto.getCostGroupId());
				checkConcurrencyControl(costGroup.getUpdateCount(), costGroupDto.getUpdateCount());
			}
			BeanUtils.copyProperties(costGroupDto, costGroup);
			
			//Save/Update/Delete CostGroup
			if (costGroupDto.isCopyCostGroup() || costGroup.getCostGroupId() == null || costGroup.getCostGroupId() <= 0) {
				costGroup.setCostGroupId(null);
				costGroup.setUpdateCount(0);
				// If copy 
				if (costGroupDto.isCopyCostGroup()) {
					costGroup.setDescription(costGroupDto.getDescription()	+ ApplicationConstants.COPY);
					costGroup.setCostGroup(costGroupDto.getCostGroup()+ ApplicationConstants.COPY);
				}
			} else {
				costGroup.setUpdateCount(costGroupDto.getUpdateCount() + 1);
			}
			costGroup.setUpdateDatetime(new Date());
			costGroup = this.costGroupDao.saveOrUpdateCostGroup(costGroup);
			
			//Copy COst Group 
			if (costGroupDto.isCopyCostGroup()) {
				this.costGroupDao.copyCostGroup(costGroup.getCostGroupId(), oldCostGroupId, costGroup.getUpdateUser());
			}

			BeanUtils.copyProperties(costGroup, costGroupDto);
			return costGroupDto;
		} catch (BeansException e) {
			e.printStackTrace();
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
				costGroup.trim();
			}
			if (costGroupId == null) {
				costGroupId = 0;
			}
			List<CostGroupComboDto> costGroupComboDtoList = this.costGroupDao.getCostGroupComboList(eorId, costGroup, costGroupId);
			return costGroupComboDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setCostGroupDao(CostGroupDao costGroupDao) {
		this.costGroupDao = costGroupDao;
	}

}
