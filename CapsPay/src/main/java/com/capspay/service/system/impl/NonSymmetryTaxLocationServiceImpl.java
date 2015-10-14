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
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.NonSymmetryTaxLocationDao;
import com.capspay.dto.system.NonSymmetryTaxLocationDto;
import com.capspay.model.system.NonSymmetryTaxLocation;
import com.capspay.service.system.NonSymmetryTaxLocationService;

/**
 * @author apuppala
 *
 */
@Service(value = "nonSymmetryTaxLocationService")
@Transactional
public class NonSymmetryTaxLocationServiceImpl implements NonSymmetryTaxLocationService {
	
	private static final Logger logger = LoggerFactory.getLogger(NonSymmetryTaxLocationServiceImpl.class);

	@Autowired
	NonSymmetryTaxLocationDao nonSymmetryTaxLocationDao; 
	/**
	 * get all Non-Symmetry Tax Location list of system section(admin)
	 * 
	 * @return NonSymmetryTaxLocationDto
	 */
	@Override
	public List<NonSymmetryTaxLocationDto> getNonSymmetryTaxLocationList() {
		logger.info("NonSymmetryTaxLocationServiceImpl -> getNonSymmetryTaxLocationList");
		List<NonSymmetryTaxLocationDto> nonSymmetryTaxLocationDtoList= new ArrayList<NonSymmetryTaxLocationDto>();
		nonSymmetryTaxLocationDtoList = this.nonSymmetryTaxLocationDao.getNonSymmetryTaxLocationList();
		return nonSymmetryTaxLocationDtoList;
	}

	/**
	 * For adding/Updating/Deleting Non-Symmetry Tax Location
	 * 
	 */
	@Override
	public NonSymmetryTaxLocationDto saveOrUpdateNonSymmetryTaxLocation(NonSymmetryTaxLocationDto nonSymmetryTaxLocationDto) {
		logger.info("NonSymmetryTaxLocationServiceImpl -> getNonSymmetryTaxLocationList");
		NonSymmetryTaxLocation nonSymmetryTaxLocation = new NonSymmetryTaxLocation();
		BeanUtils.copyProperties(nonSymmetryTaxLocationDto, nonSymmetryTaxLocation);
		if(nonSymmetryTaxLocation.getNonSymmetryTaxLocationId() == null || nonSymmetryTaxLocation.getNonSymmetryTaxLocationId() <=0){
			nonSymmetryTaxLocation.setNonSymmetryTaxLocationId(null);
			nonSymmetryTaxLocation.setUpdateCount(0);
		}else{
			nonSymmetryTaxLocation.setUpdateCount(nonSymmetryTaxLocationDto.getUpdateCount() + 1);
		}
		nonSymmetryTaxLocation.setUpdateDatetime(new Date());
		nonSymmetryTaxLocation = this.nonSymmetryTaxLocationDao.saveOrUpdateNonSymmetryTaxLocation(nonSymmetryTaxLocation);
		BeanUtils.copyProperties(nonSymmetryTaxLocation, nonSymmetryTaxLocationDto);
		return nonSymmetryTaxLocationDto;
	}

	public void setNonSymmetryTaxLocationDao(NonSymmetryTaxLocationDao nonSymmetryTaxLocationDao) {
		this.nonSymmetryTaxLocationDao = nonSymmetryTaxLocationDao;
	}

	
}
