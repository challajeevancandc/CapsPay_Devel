package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.BenefitGroupDao;
import com.capspay.dto.combo.BenefitGroupComboDto;
import com.capspay.dto.setup.BenefitGroupDto;
import com.capspay.model.setup.BenefitGroup;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.BenefitGroupService;

/**
 * This service class performs CRUD operation for the cc_benefit_group(setup
 * BenefitGroup) table
 * 
 * @author svangara
 * 
 */
@Service(value = "benefitGroupService")
@Transactional
public class BenefitGroupServiceImpl extends ConcurrencyControllServiceUtility implements BenefitGroupService {
	private static final Logger logger = LoggerFactory.getLogger(BenefitGroupServiceImpl.class);

	@Autowired
	BenefitGroupDao benefitGroupDao;

	/**
	 * get all BenefitGroup values from database and assign it to list of
	 * BenefitGroup dtos.
	 */
	@Override
	public List<BenefitGroupDto> getBenefitGroupList() throws Exception {
		logger.info("BenefitGroupServiceImpl -> getBenefitGroupList");
		try {
			List<BenefitGroup> benefitGroupList = benefitGroupDao.getBenefitGroupList();
			List<BenefitGroupDto> result = new ArrayList<BenefitGroupDto>();
			for (BenefitGroup benefitGroup : benefitGroupList) {
				BenefitGroupDto benefitGroupDto = new BenefitGroupDto();
				BeanUtils.copyProperties(benefitGroup, benefitGroupDto);
				result.add(benefitGroupDto);
			}
			return result;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * adding/updating setup BenefitGroup values to database.
	 */

	@Override
	public BenefitGroupDto saveOrUpdateBenefitGroup(BenefitGroupDto benefitGroupDto) throws Exception {
		logger.info("BenefitGroupServiceImpl -> saveOrUpdateBenefitGroup");
		try {
			BenefitGroup benefitGroup = new BenefitGroup();
			if (benefitGroupDto.getBenefitGroupId() != null && benefitGroupDto.getBenefitGroupId() > 0) {
				benefitGroup = getEntityById(BenefitGroup.class,benefitGroupDto.getBenefitGroupId());
				checkConcurrencyControl(benefitGroup.getUpdateCount(),benefitGroupDto.getUpdateCount());
			}
			BeanUtils.copyProperties(benefitGroupDto, benefitGroup);
			if(benefitGroup.getBenefitGroupId()<=0){
				benefitGroup.setBenefitGroupId(null);
			}
			benefitGroup = this.benefitGroupDao.saveOrUpdateBenefitGroup(benefitGroup);
			BeanUtils.copyProperties(benefitGroup, benefitGroupDto);
			return benefitGroupDto;
		} catch (Exception e) {
			throw e;
		}
	}

	/**S
	 * to get the all BenefitGroup combo
	 * 
	 * @author svangara
	 */

	@Override
	public List<BenefitGroupComboDto> getBenefitGroupComboList(String filterParam) throws Exception {
		logger.info("BenefitGroupServiceImpl -> getBenefitGroupComboList");
		try {
			List<BenefitGroup> benefitGroupList = benefitGroupDao.getBenefitGroupComboList(filterParam);
			List<BenefitGroupComboDto> benefitGroupComboDtoList = new ArrayList<BenefitGroupComboDto>();
			for (BenefitGroup benefitGroup : benefitGroupList) {
				BenefitGroupComboDto benefitGroupComboDto = new BenefitGroupComboDto();
				benefitGroupComboDto.setBenefitGroupId(benefitGroup.getBenefitGroupId());
				benefitGroupComboDto.setBenefitGroup(benefitGroup.getBenefitGroup());
				benefitGroupComboDto.setDescription(benefitGroup.getDescription());
				benefitGroupComboDtoList.add(benefitGroupComboDto);
			}
			return benefitGroupComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setBenefitGroupDao(BenefitGroupDao benefitGroupDao) {
		this.benefitGroupDao = benefitGroupDao;
	}

}
