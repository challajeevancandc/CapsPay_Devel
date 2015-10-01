package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.UnionDao;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.setup.UnionDto;
import com.capspay.model.setup.Union;
import com.capspay.service.setup.UnionService;

/**
 * This service class performs CRUD operation for the ax_union_local(setup
 * Unions) table
 * 
 * @author svangara
 * 
 */
@Service(value = "unionService")
@Transactional
public class UnionServiceImpl implements UnionService {
	
	private static final Logger logger = LoggerFactory.getLogger(UnionServiceImpl.class);

	@Autowired
	UnionDao unionDao;

	/**
	 * get all Unions values from database and assign it to list of Unions dtos.
	 */
	@Override
	public List<UnionDto> getUnionList() {
		List<Union> unionList = unionDao.getUnionList();
		logger.info("UnionServiceImpl -> getUnionList");
		List<UnionDto> result = new ArrayList<UnionDto>();
		for (Union union : unionList) {
			UnionDto unionDto = new UnionDto();
			BeanUtils.copyProperties(union, unionDto);
			result.add(unionDto);
		}
		return result;
	}

	/**
	 * adding/updating setup Unions values to database.
	 */

	@Override
	public UnionDto saveOrUpdateUnion(UnionDto unionDto) {
		Union union = new Union();
		BeanUtils.copyProperties(unionDto, union);
		if(union.getUnionLocalId() == null || union.getUnionLocalId() < 1){
			union.setUnionLocalId(null);
			union.setUpdateCount(0);
		}
		else{
			union.setUpdateCount(unionDto.getUpdateCount() + 1);
		}
		union.setUpdateDatetime(new Date());
		union = this.unionDao.saveOrUpdateUnion(union);
		logger.info("UnionServiceImpl -> saveOrUpdateUnion");
		BeanUtils.copyProperties(union, unionDto);
		return unionDto;
	}
	
	/**
	 * to get the all Union combo list
	 * 
	 * @author svangara
	 */

	@Override
	public List<UnionComboDto> getUnionComboList(String filterParam) {
		logger.info("UnionServiceImpl -> getUnionComboList");
		List<UnionComboDto> unionComboList = unionDao.getUnionComboList(filterParam);
		/*List<UnionComboDto> unionComboDtoList = new ArrayList<UnionComboDto>();
		for (Union union : unionList) {
			UnionComboDto unionComboDto = new UnionComboDto();
			unionComboDto.setUnionLocalId(union.getUnionLocalId());
			unionComboDto.setUnionId(union.getUnionId());
			unionComboDto.setDescription(union.getDescription());
			unionComboDto.setParentUnion(union.getParentUnion());
			unionComboDtoList.add(unionComboDto);
		}
		return unionComboDtoList;*/
		return unionComboList;
	}
	
	/**
	 * to get the all Union combo list by Contact Type
	 * 
	 * @author svangara
	 */

	@Override
	public List<UnionComboDto> getUnionComboListByContractType(String contractType) {
		logger.info("UnionServiceImpl -> getUnionComboListByContractType");
		List<UnionComboDto> unionComboListByContractType = unionDao.getUnionComboListByContractType(contractType);
		return unionComboListByContractType;
	}
	
	/*@Override
	public List<UnionComboDto> getUnionComboList(String filterParam) {
		List<Union> unionList = unionDao.getUnionComboList(filterParam);
		logger.info("UnionServiceImpl -> getUnionComboList");
		List<UnionComboDto> unionComboDtoList = new ArrayList<UnionComboDto>();
		for (Union union : unionList) {
			UnionComboDto unionComboDto = new UnionComboDto();
			unionComboDto.setUnionLocalId(union.getUnionLocalId());
			unionComboDto.setUnionId(union.getUnionId());
			unionComboDto.setDescription(union.getDescription());
			unionComboDto.setParentUnion(union.getParentUnion());
			unionComboDtoList.add(unionComboDto);
		}
		return unionComboDtoList;
	}*/

	public void setUnionDao(UnionDao unionDao) {
		this.unionDao = unionDao;
	}

}
