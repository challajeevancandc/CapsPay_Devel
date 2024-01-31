package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.system.NonSymmetryTaxCitizenStatusDto;
import com.capspay.model.system.NonSymmetryTaxCitizenStatus;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.NonSymmetryTaxDao;
import com.capspay.dto.combo.HeadTaxComboDto;
import com.capspay.dto.system.NonSymmetryTaxClientDto;
import com.capspay.dto.system.NonSymmetryTaxDto;
import com.capspay.dto.system.NonSymmetryTaxEmployeeTypeDto;
import com.capspay.model.system.NonSymmetryTax;
import com.capspay.model.system.NonSymmetryTaxClient;
import com.capspay.model.system.NonSymmetryTaxEmployeeType;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.NonSymmetryTaxService;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

/**
 * @author apuppala
 * 
 */
@Service(value = "nonSymmetryTaxService")
@Transactional
public class NonSymmetryTaxServiceImpl extends ConcurrencyControllServiceUtility implements NonSymmetryTaxService {

	private static final Logger logger = LoggerFactory.getLogger(NonSymmetryTaxServiceImpl.class);

	@Autowired
	NonSymmetryTaxDao nonSymmetryTaxDao;

	@PersistenceContext
	private EntityManager entityManager;
	@Override
	@Transactional(readOnly = true)
	public List<NonSymmetryTaxDto> getNonSymmetryTaxList() throws Exception {
		logger.info("NonSymmetryTaxServiceImpl -> getNonSymmetryTaxList");
		try {
			return nonSymmetryTaxDao.getNonSymmetryTaxList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(readOnly = true)
	public List<NonSymmetryTaxClientDto> getNonSymmetryTaxClientListForTax(Integer nonSymmetryTaxId) throws Exception {
		logger.info("NonSymmetryTaxServiceImpl -> getNonSymmetryTaxClientListForTax");
		try {
			return nonSymmetryTaxDao.getNonSymmetryTaxClientListForTax(nonSymmetryTaxId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public NonSymmetryTaxDto saveOrUpdateNonSymmetryTax(NonSymmetryTaxDto nonSymmetryTaxDto) throws Exception {
		logger.info("NonSymmetryTaxServiceImpl -> saveOrUpdateNonSymmetryTax");
		try {
			NonSymmetryTax nonSymmetryTax = new NonSymmetryTax();
			if (nonSymmetryTaxDto.getNonSymmetryTaxId() != null && nonSymmetryTaxDto.getNonSymmetryTaxId() > 0) {
				nonSymmetryTax = getEntityById(NonSymmetryTax.class, nonSymmetryTaxDto.getNonSymmetryTaxId());
				checkConcurrencyControl(nonSymmetryTax.getUpdateCount(), nonSymmetryTaxDto.getUpdateCount());
			}
			BeanUtils.copyProperties(nonSymmetryTaxDto, nonSymmetryTax);
			if (nonSymmetryTax.getNonSymmetryTaxId() == null || nonSymmetryTax.getNonSymmetryTaxId() < 1) {
				nonSymmetryTax.setNonSymmetryTaxId(null);
				nonSymmetryTax.setUpdateCount(0);
			} else {
				nonSymmetryTax.setUpdateCount(nonSymmetryTaxDto.getUpdateCount() + 1);
				nonSymmetryTaxDao.deleteNonSymmetryTaxEmployeeTypeListForTax(nonSymmetryTaxDto.getNonSymmetryTaxId(), nonSymmetryTaxDto.getUpdateUser());
				nonSymmetryTaxDao.deleteNonSymmetryTaxClientListForTax(nonSymmetryTaxDto.getNonSymmetryTaxId(), nonSymmetryTaxDto.getUpdateUser());
				List<NonSymmetryTaxCitizenStatus> results = nonSymmetryTaxDao.getNonSymmCitizenList(nonSymmetryTaxDto.getNonSymmetryTaxId());
				for (NonSymmetryTaxCitizenStatus nonSymmetryTaxCitizenStatusObj : results) {
					nonSymmetryTaxCitizenStatusObj.setDeleted(1);
					nonSymmetryTaxCitizenStatusObj.setUpdateCount(nonSymmetryTaxCitizenStatusObj.getUpdateCount() + 1);
					nonSymmetryTaxCitizenStatusObj.setUpdateUser(nonSymmetryTaxDto.getUpdateUser());
					logger.info("NonSymmetryTaxDaoImpl -> saveNonSymmetryTaxCitizenStatus for TaxId: " + nonSymmetryTaxDto.getNonSymmetryTaxId());
					nonSymmetryTaxDao.saveNonSymmetryTaxCitizenStatus(nonSymmetryTaxCitizenStatusObj);
				}
			}
			if (nonSymmetryTax.getEorId() == null || nonSymmetryTax.getEorId() == 0) {
				nonSymmetryTax.setEorId(null);
			}
			if (nonSymmetryTax.getTaxTypeId() == null || nonSymmetryTax.getTaxTypeId() == 0) {
				nonSymmetryTax.setTaxTypeId(null);
			}
			if (nonSymmetryTax.getTaxTypeToReplaceId() == null || nonSymmetryTax.getTaxTypeToReplaceId() == 0) {
				nonSymmetryTax.setTaxTypeToReplaceId(null);
			}
			nonSymmetryTax.setUpdateDatetime(new Date());
			nonSymmetryTax.setIsFlat(0);
			nonSymmetryTax = this.nonSymmetryTaxDao.saveOrUpdateNonSymmetryTax(nonSymmetryTax);

			BeanUtils.copyProperties(nonSymmetryTax, nonSymmetryTaxDto);

			if (nonSymmetryTaxDto.getNonSymmetryTaxEmployeeTypeDtoList() != null && !nonSymmetryTaxDto.getNonSymmetryTaxEmployeeTypeDtoList().isEmpty()) {
				List<NonSymmetryTaxEmployeeTypeDto> nonSymmetryTaxEmployeeTypeDtoList = new ArrayList<NonSymmetryTaxEmployeeTypeDto>();
				for (NonSymmetryTaxEmployeeTypeDto nonSymmetryTaxEmployeeTypeDto : nonSymmetryTaxDto.getNonSymmetryTaxEmployeeTypeDtoList()) {
					NonSymmetryTaxEmployeeType nonSymmetryTaxEmployeeType = new NonSymmetryTaxEmployeeType();
					if (nonSymmetryTaxEmployeeTypeDto.getNonSymmetryTaxId() == null || nonSymmetryTaxEmployeeTypeDto.getNonSymmetryTaxId() < 1) {
						nonSymmetryTaxEmployeeTypeDto.setNonSymmetryTaxId(nonSymmetryTax.getNonSymmetryTaxId());
					}
					BeanUtils.copyProperties(nonSymmetryTaxEmployeeTypeDto, nonSymmetryTaxEmployeeType);
					nonSymmetryTaxEmployeeType.setUpdateCount(0);
					nonSymmetryTaxEmployeeType.setUpdateDatetime(new Date());
					nonSymmetryTaxEmployeeType.setDeleted(0);
					nonSymmetryTaxEmployeeType.setUpdateUser(nonSymmetryTaxDto.getUpdateUser());
					nonSymmetryTaxEmployeeType = nonSymmetryTaxDao.saveNonSymmetryTaxEmployeeType(nonSymmetryTaxEmployeeType);
					BeanUtils.copyProperties(nonSymmetryTaxEmployeeType, nonSymmetryTaxEmployeeTypeDto);
					nonSymmetryTaxEmployeeTypeDtoList.add(nonSymmetryTaxEmployeeTypeDto);
				}
				nonSymmetryTaxDto.setNonSymmetryTaxEmployeeTypeDtoList(nonSymmetryTaxEmployeeTypeDtoList);
			}

			if (nonSymmetryTaxDto.getNonSymmetryTaxClientDtoList() != null && !nonSymmetryTaxDto.getNonSymmetryTaxClientDtoList().isEmpty()) {
				List<NonSymmetryTaxClientDto> nonSymmetryTaxClientDtoList = new ArrayList<NonSymmetryTaxClientDto>();
				for (NonSymmetryTaxClientDto nonSymmetryTaxClientDto : nonSymmetryTaxDto.getNonSymmetryTaxClientDtoList()) {
					NonSymmetryTaxClient nonSymmetryTaxClient = new NonSymmetryTaxClient();
					if (nonSymmetryTaxClientDto.getNonSymmetryTaxId() == null || nonSymmetryTaxClientDto.getNonSymmetryTaxId() < 1) {
						nonSymmetryTaxClientDto.setNonSymmetryTaxId(nonSymmetryTax.getNonSymmetryTaxId());
					}
					BeanUtils.copyProperties(nonSymmetryTaxClientDto, nonSymmetryTaxClient);
					nonSymmetryTaxClient.setUpdateCount(0);
					nonSymmetryTaxClient.setUpdateDatetime(new Date());
					nonSymmetryTaxClient.setDeleted(0);
					nonSymmetryTaxClient.setUpdateUser(nonSymmetryTaxDto.getUpdateUser());
					nonSymmetryTaxClient = nonSymmetryTaxDao.saveNonSymmetryTaxClient(nonSymmetryTaxClient);
					BeanUtils.copyProperties(nonSymmetryTaxClient, nonSymmetryTaxClientDto);
					nonSymmetryTaxClientDtoList.add(nonSymmetryTaxClientDto);
				}
				nonSymmetryTaxDto.setNonSymmetryTaxClientDtoList(nonSymmetryTaxClientDtoList);
			}

			if (nonSymmetryTaxDto.getNonSymmetryTaxCitizenStatusDtoList() != null && !nonSymmetryTaxDto.getNonSymmetryTaxCitizenStatusDtoList().isEmpty()) {
				List<NonSymmetryTaxCitizenStatusDto> nonSymmetryTaxCitizenStatusDtoList = new ArrayList<NonSymmetryTaxCitizenStatusDto>();
				for (NonSymmetryTaxCitizenStatusDto nonSymmetryTaxCitizenStatusDto : nonSymmetryTaxDto.getNonSymmetryTaxCitizenStatusDtoList()) {
					NonSymmetryTaxCitizenStatus nonSymmetryTaxCitizenStatus = new NonSymmetryTaxCitizenStatus();
					if (nonSymmetryTaxCitizenStatusDto.getNonSymmetryTaxId() == null || nonSymmetryTaxCitizenStatusDto.getNonSymmetryTaxId() < 1) {
						nonSymmetryTaxCitizenStatusDto.setNonSymmetryTaxId(nonSymmetryTax.getNonSymmetryTaxId());
					}
					BeanUtils.copyProperties(nonSymmetryTaxCitizenStatusDto, nonSymmetryTaxCitizenStatus);
					nonSymmetryTaxCitizenStatus.setUpdateCount(0);
					nonSymmetryTaxCitizenStatus.setUpdateDatetime(new Date());
					nonSymmetryTaxCitizenStatus.setDeleted(0);
					nonSymmetryTaxCitizenStatus.setUpdateUser(nonSymmetryTaxDto.getUpdateUser());
					nonSymmetryTaxCitizenStatus = nonSymmetryTaxDao.saveNonSymmetryTaxCitizenStatus(nonSymmetryTaxCitizenStatus);
					BeanUtils.copyProperties(nonSymmetryTaxCitizenStatus, nonSymmetryTaxCitizenStatusDto);
					nonSymmetryTaxCitizenStatusDtoList.add(nonSymmetryTaxCitizenStatusDto);
				}
				nonSymmetryTaxDto.setNonSymmetryTaxCitizenStatusDtoList(nonSymmetryTaxCitizenStatusDtoList);
			}

			return nonSymmetryTaxDto;
		} catch (BeansException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

	}

	@Override
	public List<HeadTaxComboDto> getHeadTaxComboList() throws Exception {
		logger.info("NonSymmetryTaxServiceImpl -> getHeadTaxComboList");
		try {
			return nonSymmetryTaxDao.getHeadTaxComboList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	public void setNonSymmetryTaxDao(NonSymmetryTaxDao nonSymmetryTaxDao) {
		this.nonSymmetryTaxDao = nonSymmetryTaxDao;
	}

}
