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

import com.capspay.dao.system.HireLocationDao;
import com.capspay.dto.combo.HireLocationComboDto;
import com.capspay.dto.system.HireLocationDto;
import com.capspay.model.system.HireLocation;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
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
public class HireLocationServiceImpl extends ConcurrencyControllServiceUtility implements HireLocationService {

	private static final Logger logger = LoggerFactory.getLogger(HireLocationServiceImpl.class);

	@Autowired
	HireLocationDao hireLocationDao;

	@Override
	@Transactional(readOnly = true)
	public List<HireLocationDto> getAllHireLocationsDetails() throws Exception {
		logger.info("HireLocationServiceImpl -> getAllHireLocationsDetails");
		try {
			List<HireLocationDto> hireLocationList = hireLocationDao.getAllHireLocationsDetails();
			return hireLocationList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public HireLocationDto saveOrUpdateHireLocation(HireLocationDto hireLocationDto) throws Exception {
		logger.info("HireLocationServiceImpl -> saveOrUpdateHireLocation");
		try {
			HireLocation hireLocation = new HireLocation();
			if (hireLocationDto.getHireLocationId() != null && hireLocationDto.getHireLocationId() > 0) {
				hireLocation = getEntityById(HireLocation.class, hireLocationDto.getHireLocationId());
				checkConcurrencyControl(hireLocation.getUpdateCount(), hireLocationDto.getUpdateCount());
			}
			BeanUtils.copyProperties(hireLocationDto, hireLocation);
			if (hireLocation.getHireLocationId() == null || hireLocation.getHireLocationId() <= 0) {
				hireLocation.setHireLocationId(null);
				hireLocation.setUpdateCount(0);
			} else {
				hireLocation.setUpdateCount(hireLocationDto.getUpdateCount() + 1);
			}
			hireLocation.setUpdateDatetime(new Date());
			hireLocation = this.hireLocationDao.saveOrUpdateHireLocation(hireLocation);
			BeanUtils.copyProperties(hireLocation, hireLocationDto);
			return hireLocationDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(readOnly = true)
	public List<HireLocationComboDto> getHireLocationComboList(String filterParam) throws Exception {
		logger.info("HireLocationServiceImpl -> getHireLocationComboList");
		try {
			List<HireLocation> hireLocationList = hireLocationDao.getHireLocationComboList(filterParam);
			List<HireLocationComboDto> hireLocationComboDtoList = new ArrayList<HireLocationComboDto>();
			for (HireLocation hireLocation : hireLocationList) {
				HireLocationComboDto hireLocationComboDto = new HireLocationComboDto();
				hireLocationComboDto.setHireLocationId(hireLocation.getHireLocationId());
				hireLocationComboDto.setHireLocationCode(hireLocation.getHireLocationCode());
				hireLocationComboDto.setHireLocationName(hireLocation.getHireLocationName());
				hireLocationComboDtoList.add(hireLocationComboDto);
			}
			return hireLocationComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	@Transactional(readOnly = true)
	public List<HireLocationComboDto> getHireLocationComboListForTimecard(Integer clientId, Integer projectId, Integer locationId, String unionId) throws Exception {
		logger.info("HireLocationServiceImpl -> getHireLocationComboListForTimecard");
		try {
			List<HireLocationComboDto> hireLocationComboDtoList = new ArrayList<HireLocationComboDto>();
			hireLocationComboDtoList = hireLocationDao.getHireLocationComboListForTimecard(clientId, projectId, locationId, unionId);
			return hireLocationComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setHireLocationDao(HireLocationDao hireLocationDao) {
		this.hireLocationDao = hireLocationDao;
	}

}
