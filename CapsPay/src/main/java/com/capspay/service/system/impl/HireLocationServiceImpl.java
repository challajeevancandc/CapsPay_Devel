package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.HireLocationDao;
import com.capspay.dto.combo.HireLocationComboDto;
import com.capspay.dto.system.HireLocationDto;
import com.capspay.model.system.HireLocation;
import com.capspay.service.system.HireLocationService;

/**
 * This service class performs CRUD operation for the su_union_jurisdiction(hire
 * location) table
 * 
 * @author kshahu
 * 
 */

@Service(value = "hireLocationService")
@Transactional
public class HireLocationServiceImpl implements HireLocationService {
	
	private static final Logger logger = LoggerFactory.getLogger(HireLocationServiceImpl.class);

	@Autowired
	HireLocationDao hireLocationDao;

	/**
	 * get all Hire Location values from database and assign it to list of hire
	 * location dtos.
	 */
	@Override
	public List<HireLocationDto> getAllHireLocationsDetails() {
		List<HireLocation> hireLocationList = hireLocationDao.getAllHireLocationsDetails();
		logger.info("HireLocationServiceImpl -> getAllHireLocationsDetails");
		List<HireLocationDto> result = new ArrayList<HireLocationDto>();
		for (HireLocation hireLocation : hireLocationList) {
			HireLocationDto hireLocationDto = new HireLocationDto();
			BeanUtils.copyProperties(hireLocation, hireLocationDto);
			result.add(hireLocationDto);
		}
		return result;
	}

	/**
	 * adding/updating hirelocation values to database.
	 */
	@Override
	public HireLocationDto saveOrUpdateHireLocation(HireLocationDto hireLocationDto) {
		HireLocation hireLocation = new HireLocation();
		BeanUtils.copyProperties(hireLocationDto, hireLocation);
		if(hireLocation.getHireLocationId() <= 0){
			hireLocation.setHireLocationId(null);
		}
		hireLocation = this.hireLocationDao.saveOrUpdateHireLocation(hireLocation);
		logger.info("HireLocationServiceImpl -> saveOrUpdateHireLocation");
		BeanUtils.copyProperties(hireLocation, hireLocationDto);
		return hireLocationDto;

	}
	
	@Override
	public List<HireLocationComboDto> getHireLocationComboList(String filterParam) {
		List<HireLocation> hireLocationList = hireLocationDao.getHireLocationComboList(filterParam);
		logger.info("HireLocationServiceImpl -> getHireLocationComboList");
		List<HireLocationComboDto> hireLocationComboDtoList = new ArrayList<HireLocationComboDto>();
		for (HireLocation hireLocation : hireLocationList) {
			HireLocationComboDto hireLocationComboDto = new HireLocationComboDto();
			hireLocationComboDto.setHireLocationId(hireLocation.getHireLocationId());
			hireLocationComboDto.setHireLocationCode(hireLocation.getHireLocationCode());
			hireLocationComboDto.setHireLocationName(hireLocation.getHireLocationName());
			hireLocationComboDtoList.add(hireLocationComboDto);
		}
		return hireLocationComboDtoList;
	}

	public void setHireLocationDao(HireLocationDao hireLocationDao) {
		this.hireLocationDao = hireLocationDao;
	}

}
