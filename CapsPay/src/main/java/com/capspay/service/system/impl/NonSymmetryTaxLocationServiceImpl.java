/**
 * 
 */
package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.NonSymmetryTaxLocationDao;
import com.capspay.dto.system.NonSymmetryTaxLocationDto;
import com.capspay.model.system.NonSymmetryTaxLocation;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.NonSymmetryTaxLocationService;

/**
 * @author apuppala
 * 
 */
@Service(value = "nonSymmetryTaxLocationService")
@Transactional
public class NonSymmetryTaxLocationServiceImpl extends ConcurrencyControllServiceUtility implements NonSymmetryTaxLocationService {

	private static final Logger logger = LoggerFactory.getLogger(NonSymmetryTaxLocationServiceImpl.class);

	@Autowired
	NonSymmetryTaxLocationDao nonSymmetryTaxLocationDao;

	@Override
	@Transactional(readOnly = true)
	public List<NonSymmetryTaxLocationDto> getNonSymmetryTaxLocationList() throws Exception {
		logger.info("NonSymmetryTaxLocationServiceImpl -> getNonSymmetryTaxLocationList");
		try {
			List<NonSymmetryTaxLocationDto> nonSymmetryTaxLocationDtoList = new ArrayList<NonSymmetryTaxLocationDto>();
			nonSymmetryTaxLocationDtoList = this.nonSymmetryTaxLocationDao.getNonSymmetryTaxLocationList();
			return nonSymmetryTaxLocationDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public NonSymmetryTaxLocationDto saveOrUpdateNonSymmetryTaxLocation(NonSymmetryTaxLocationDto nonSymmetryTaxLocationDto) throws Exception {
		logger.info("NonSymmetryTaxLocationServiceImpl -> saveOrUpdateNonSymmetryTaxLocation");
		try {
			NonSymmetryTaxLocation nonSymmetryTaxLocation = new NonSymmetryTaxLocation();
			if (nonSymmetryTaxLocationDto.getNonSymmetryTaxLocationId() != null && nonSymmetryTaxLocationDto.getNonSymmetryTaxLocationId() > 0) {
				nonSymmetryTaxLocation = (NonSymmetryTaxLocation) getEntityById(NonSymmetryTaxLocation.class, nonSymmetryTaxLocationDto.getNonSymmetryTaxLocationId());
				checkConcurrencyControl(nonSymmetryTaxLocation.getUpdateCount(), nonSymmetryTaxLocationDto.getUpdateCount());
			}
			BeanUtils.copyProperties(nonSymmetryTaxLocationDto, nonSymmetryTaxLocation);
			if (nonSymmetryTaxLocation.getNonSymmetryTaxLocationId() == null || nonSymmetryTaxLocation.getNonSymmetryTaxLocationId() <= 0) {
				nonSymmetryTaxLocation.setNonSymmetryTaxLocationId(null);
				nonSymmetryTaxLocation.setUpdateCount(0);
			} else {
				nonSymmetryTaxLocation.setUpdateCount(nonSymmetryTaxLocationDto.getUpdateCount() + 1);
			}
			nonSymmetryTaxLocation.setUpdateDatetime(new Date());
			nonSymmetryTaxLocation = this.nonSymmetryTaxLocationDao.saveOrUpdateNonSymmetryTaxLocation(nonSymmetryTaxLocation);
			BeanUtils.copyProperties(nonSymmetryTaxLocation,nonSymmetryTaxLocationDto);
			return nonSymmetryTaxLocationDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setNonSymmetryTaxLocationDao(NonSymmetryTaxLocationDao nonSymmetryTaxLocationDao) {
		this.nonSymmetryTaxLocationDao = nonSymmetryTaxLocationDao;
	}

}
