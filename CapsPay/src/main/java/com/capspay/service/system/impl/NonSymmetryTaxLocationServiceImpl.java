/**
 * 
 */
package com.capspay.service.system.impl;

import java.math.BigInteger;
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
		List<Object[]> resultList = nonSymmetryTaxLocationDao.getNonSymmetryTaxLocationList();
		List<NonSymmetryTaxLocationDto> nonSymmetryTaxLocationDtoList= new ArrayList<NonSymmetryTaxLocationDto>();
		
		for(Object[] object : resultList){
			NonSymmetryTaxLocationDto nonSymmetryTaxLocationDto = new NonSymmetryTaxLocationDto();
			nonSymmetryTaxLocationDto.setNonSymmetryTaxLocationId((BigInteger) object[0]);
			nonSymmetryTaxLocationDto.setNonSymmetryTaxId((BigInteger) object[1]);
			nonSymmetryTaxLocationDto.setLocationId((BigInteger) object[2]);
			nonSymmetryTaxLocationDto.setLocationLevel((Integer) object[3]);
			nonSymmetryTaxLocationDto.setDescription((String) object[4]);
			nonSymmetryTaxLocationDto.setLocationCode((String) object[5]);
			nonSymmetryTaxLocationDto.setLocationName((String) object[6]);
			nonSymmetryTaxLocationDto.setLocationState((String) object[7]);
			nonSymmetryTaxLocationDto.setDeleted((Short) object[8]);
			nonSymmetryTaxLocationDto.setUpdateCount((Integer) object[9]);
			nonSymmetryTaxLocationDto.setUpdateDatetime((Date) object[10]);
			nonSymmetryTaxLocationDto.setUpdateUser((BigInteger) object[11]);
			nonSymmetryTaxLocationDto.setUpdateUserId((String) object[12]);
			nonSymmetryTaxLocationDtoList.add(nonSymmetryTaxLocationDto);
			
		}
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
			nonSymmetryTaxLocation.setUpdateCount(nonSymmetryTaxLocationDto.getUpdateCount()+1);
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
