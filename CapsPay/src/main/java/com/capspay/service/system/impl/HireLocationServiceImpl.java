package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.HireLocationDao;
import com.capspay.dto.system.HireLocationDto;
import com.capspay.model.system.HireLocation;
import com.capspay.service.system.HireLocationService;

/**
 * This service class performs CRUD operation for the su_union_jurisdiction(hire location) table
 * @author kshahu
 *
 */

@Service(value="hireLocationService")
@Transactional
public class HireLocationServiceImpl implements HireLocationService {

	@Autowired
	HireLocationDao hireLocationDao;
	
	/**
	 * get all Hire Location values from database and assign it to list of hire location dtos.
	 */
	@Override
	public List<HireLocationDto> getAllHireLocationsDetails() {
		List<HireLocation> hireLocationList = hireLocationDao.getAllHireLocationsDetails();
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
	public void saveOrUpdateHireLocation(HireLocationDto hireLocationDto) {
		int updateCount=0;
		updateCount=(hireLocationDto.getId() != null)?(hireLocationDto.getUpdateCount()+1):0;
		hireLocationDto.setUpdateCount(updateCount);
		hireLocationDto.setUpdateUser(8264L);
		Date today = new Date();
		hireLocationDto.setUpdateDateTime(today);
		HireLocation hireLocation = new HireLocation();
		BeanUtils.copyProperties(hireLocationDto, hireLocation);
		this.hireLocationDao.saveOrUpdateHireLocation(hireLocation);

	}
	
	public void setHireLocationDao(HireLocationDao hireLocationDao) {
		this.hireLocationDao = hireLocationDao;
	}

}
