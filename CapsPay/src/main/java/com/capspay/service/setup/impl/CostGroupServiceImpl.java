package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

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
	private static final Logger logger = LoggerFactory
			.getLogger(CostGroupServiceImpl.class);

	@Autowired
	CostGroupDao costGroupDao;

	/**
	 * get all CostGroup values from database and assign it to list of CostGroup
	 * dtos.
	 */
	@Override
	public List<CostGroupDto> getCostGroupList(Long eorId) throws Exception {
		logger.info("CostGroupServiceImpl -> getCostGroupList");
		try {
			List<CostGroup> costGroupList = costGroupDao.getCostGroupList(eorId);
			List<CostGroupDto> result = new ArrayList<CostGroupDto>();
			for (CostGroup costGroup : costGroupList) {
				CostGroupDto costGroupDto = new CostGroupDto();
				BeanUtils.copyProperties(costGroup, costGroupDto);
				result.add(costGroupDto);
			}
			return result;
		} catch (BeansException e) {
			throw e;
		}
	}

	/**
	 * adding/updating setup costGroup values to database.
	 */

	@Override
	public CostGroupDto saveOrUpdateCostGroup(CostGroupDto costGroupDto) throws Exception {
		logger.info("CostGroupServiceImpl -> saveOrUpdateCostGroup");
		try {
			CostGroup costGroup = new CostGroup();
			if (costGroupDto.getCostGroupId() != null && costGroupDto.getCostGroupId() > 0) {
				costGroup = getEntityById(CostGroup.class,costGroupDto.getCostGroupId());
				checkConcurrencyControl(costGroup.getUpdateCount(),costGroupDto.getUpdateCount());
			}
			BeanUtils.copyProperties(costGroupDto, costGroup);
			if (costGroup.getCostGroupId() <= 0) {
				costGroup.setCostGroupId(null);
			}
			costGroup = this.costGroupDao.saveOrUpdateCostGroup(costGroup);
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
	public List<CostGroupComboDto> getCostGroupComboList(Long eorId, String costGroup, Long costGroupid) throws Exception {
		logger.info("CostGroupServiceImpl -> getCostGroupComboList");
		try {
			if (costGroup == null) {
				costGroup = "";
			} else {
				costGroup.trim();
			}
			if (costGroupid == null) {
				costGroupid = 0L;
			}
			List<CostGroupComboDto> costGroupComboDtoList = this.costGroupDao.getCostGroupComboList(eorId, costGroup, costGroupid);
			return costGroupComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}	

	public void setCostGroupDao(CostGroupDao costGroupDao) {
		this.costGroupDao = costGroupDao;
	}

}
