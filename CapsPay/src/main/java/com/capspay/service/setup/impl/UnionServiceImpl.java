package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.UnionDao;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.setup.UnionDto;
import com.capspay.model.setup.Union;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.UnionService;

/**
 * 
 * @author svangara
 * 
 */
@Service(value = "unionService")
@Transactional
public class UnionServiceImpl extends ConcurrencyControllServiceUtility implements UnionService {

	private static final Logger logger = LoggerFactory.getLogger(UnionServiceImpl.class);

	@Autowired
	UnionDao unionDao;

	@Override
	public List<UnionDto> getUnionList() throws Exception {
		logger.info("UnionServiceImpl -> getUnionList");
		try {
			return this.unionDao.getUnionList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public UnionDto saveOrUpdateUnion(UnionDto unionDto) throws Exception {
		logger.info("UnionServiceImpl -> saveOrUpdateUnion");
		Integer rowInUse = 0;
		try {
			Union union = new Union();
			if (unionDto.getDeleted() == 1) {
				rowInUse = this.unionDao.checkUnionIsInUseOrNot(unionDto.getUnionLocalId());
			}
			if (rowInUse > 0) {
				unionDto.setUpdateCount(-2);
				unionDto.setDeleted(0);
				union.setDeleted(0);
			} else {
				//Concurrency Control
				if (unionDto.getUnionLocalId() != null && unionDto.getUnionLocalId() > 0) {
					union = getEntityById(Union.class, unionDto.getUnionLocalId());
					checkConcurrencyControl(union.getUpdateCount(), unionDto.getUpdateCount());
				}
				BeanUtils.copyProperties(unionDto, union);
				
				//save/Update/Delete Union
				if (union.getUnionLocalId() == null || union.getUnionLocalId() < 1) {
					union.setUnionLocalId(null);
					union.setUpdateCount(0);
				} else {
					union.setUpdateCount(unionDto.getUpdateCount() + 1);
				}
				union.setUpdateDatetime(new Date());
				union = this.unionDao.saveOrUpdateUnion(union);
				BeanUtils.copyProperties(union, unionDto);
			}
			return unionDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<UnionComboDto> getUnionComboList(String filterParam) throws Exception {
		logger.info("UnionServiceImpl -> getUnionComboList");
		try {
			List<UnionComboDto> unionComboList = unionDao.getUnionComboList(filterParam);
			return unionComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<UnionComboDto> getUnionComboListByContractType(String contractType) throws Exception {
		logger.info("UnionServiceImpl -> getUnionComboListByContractType");
		try {
			List<UnionComboDto> unionComboListByContractType = unionDao.getUnionComboListByContractType(contractType);
			return unionComboListByContractType;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<UnionComboDto> getUnionComboListForDeductions(String unionId) throws Exception {
		logger.info("UnionServiceImpl -> getUnionComboListForDeductions");
		try {
			List<UnionComboDto> unionComboList = unionDao.getUnionComboListForDeductions(unionId);
			return unionComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	@Override
	public List<UnionComboDto> getUnionLocalComboListForTimecard( Integer clientId, Integer projectId, Integer locationId, String contractType, Integer isHRCSchedules) throws Exception {
		logger.info("UnionServiceImpl -> getUnionLocalComboListForTimecard");
		try {
			List<UnionComboDto> unionLocalComboList = unionDao.getUnionLocalComboListForTimecard(clientId, projectId, locationId, contractType, isHRCSchedules);
			return unionLocalComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	

	public void setUnionDao(UnionDao unionDao) {
		this.unionDao = unionDao;
	}
	@Override
	public List<UnionComboDto> getUnionLocalComboList( Integer clientId, Integer projectId, Integer locationId) throws Exception {
		logger.info("UnionServiceImpl -> getUnionLocalComboList");
		try {
			List<UnionComboDto> unionLocalComboList = unionDao.getUnionLocalComboList(clientId, projectId, locationId);
			return unionLocalComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

}
