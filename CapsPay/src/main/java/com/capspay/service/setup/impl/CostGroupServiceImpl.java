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

/**
 * This service class performs CRUD operation for the cc_cost_group(setup
 * CostGroup) table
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

	/**
	 * get all CostGroup values from database and assign it to list of CostGroup
	 * dtos.
	 */
	@Override
	public List<CostGroupDto> getCostGroupList(Long eorId, Integer page,Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) throws Exception {
		logger.info("CostGroupServiceImpl -> getCostGroupList");
		try {
			return costGroupDao.getCostGroupList(eorId, page, startIndex, pageSize, sortColumn, sortDirection, filter);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public Long getTotalCostGroup(Long eorId) throws Exception {
		logger.info("CostGroupServiceImpl -> getTotalCostGroup");
		try {
			return costGroupDao.getTotalCostGroup(eorId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	/**
	 * adding/updating setup costGroup values to database.
	 */

	@Override
	public CostGroupDto saveOrUpdateCostGroup(CostGroupDto costGroupDto) throws Exception {
		logger.info("CostGroupServiceImpl -> saveOrUpdateCostGroup");
		Long oldCostGroupId = costGroupDto.getCostGroupId();
		System.out.println(oldCostGroupId);
		try {
			CostGroup costGroup = new CostGroup();
			if (costGroupDto.getCostGroupId() != null && costGroupDto.getCostGroupId() > 0) {
				costGroup = getEntityById(CostGroup.class,costGroupDto.getCostGroupId());
				checkConcurrencyControl(costGroup.getUpdateCount(),costGroupDto.getUpdateCount());
			}
			BeanUtils.copyProperties(costGroupDto, costGroup);
			
			if (costGroupDto.isCopyCostGroup() || costGroup.getCostGroupId() == null || costGroup.getCostGroupId() <= 0) {
				costGroup.setCostGroupId(null);
				costGroup.setUpdateCount(0);
				
				if (costGroupDto.isCopyCostGroup()) {
					costGroup.setDescription(costGroupDto.getDescription() + "-Copy");
					costGroup.setCostGroup(costGroupDto.getCostGroup() + "-Copy");
				}
				
			} else {
				costGroup.setUpdateCount(costGroupDto.getUpdateCount() + 1);
			}
			
			costGroup.setUpdateDatetime(new Date());
			costGroup = this.costGroupDao.saveOrUpdateCostGroup(costGroup);
			System.out.println(costGroup.getCostGroupId());
			
			if(costGroupDto.isCopyCostGroup()) {
				
				this.costGroupDao.copyCostGroup(costGroup.getCostGroupId(), oldCostGroupId, costGroup.getUpdateUser());
			}
			
			BeanUtils.copyProperties(costGroup, costGroupDto);
			return costGroupDto;
		} catch (BeansException e) {
			throw e;
		}
	}

	/**
	 * to get the all CostGroup combo list based on eorid
	 * 
	 * @author svangara
	 */
	@Override
	public List<CostGroupComboDto> getCostGroupComboList(Long eorId, String costGroup, Long costGroupId) throws Exception {
		logger.info("CostGroupServiceImpl -> getCostGroupComboList");
		try {
			if (costGroup == null) {
				costGroup = "";
			} else {
				costGroup.trim();
			}
			if (costGroupId == null) {
				costGroupId = 0L;
			}
			List<CostGroupComboDto> costGroupComboDtoList = this.costGroupDao.getCostGroupComboList(eorId, costGroup, costGroupId);
			return costGroupComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}	
	
	public void setCostGroupDao(CostGroupDao costGroupDao) {
		this.costGroupDao = costGroupDao;
	}


}
