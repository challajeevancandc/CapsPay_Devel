package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.NightPremiumDetailDao;
import com.capspay.dto.rules.NightPremiumDetailDto;
import com.capspay.model.rules.NightPremiumDetail;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.NightPremiumDetailService;

/**
 * This service class performs CRUD operation for the
 * hg_night_premium_detail(NightPremiumDetail) table
 * 
 * @author svangara
 * 
 */

@Service(value = "nightPremiumDetailService")
@Transactional
public class NightPremiumDetailServiceImpl extends ConcurrencyControllServiceUtility implements NightPremiumDetailService {
	
	private static final Logger logger = LoggerFactory.getLogger(NightPremiumDetailServiceImpl.class);

	@Autowired
	NightPremiumDetailDao nightPremiumDetailDao;

	/**
	 * get all NightPremiumDetail values from database and assign it to list of
	 * NightPremiumDetail dtos.
	 */
	@Override
	public List<NightPremiumDetailDto> getNightPremiumDetailList(Integer nightPremiumId)  throws Exception {
		logger.info("NightPremiumDetailServiceImpl -> getNightPremiumDetailList");
		List<NightPremiumDetail> nightPremiumDetailList = nightPremiumDetailDao.getNightPremiumDetailList(nightPremiumId);
		try {
			List<NightPremiumDetailDto> result = new ArrayList<NightPremiumDetailDto>();
			for (NightPremiumDetail nightPremiumDetail : nightPremiumDetailList) {
				NightPremiumDetailDto nightPremiumDetailDto = new NightPremiumDetailDto();
				BeanUtils.copyProperties(nightPremiumDetail, nightPremiumDetailDto);
				result.add(nightPremiumDetailDto);
			}
			return result;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * adding/updating setup NightPremiumDetail values to database.
	 */

	@Override
	public NightPremiumDetailDto saveOrUpdateNightPremiumDetail(NightPremiumDetailDto nightPremiumDetailDto) throws Exception {
		logger.info("NightPremiumDetailServiceImpl -> saveOrUpdateNightPremiumDetail");
		NightPremiumDetail nightPremiumDetail = new NightPremiumDetail();
		try {
			if (nightPremiumDetailDto.getNightPremiumDetailId() != null && nightPremiumDetailDto.getNightPremiumDetailId() > 0) {
				nightPremiumDetail = getEntityById(NightPremiumDetail.class, nightPremiumDetailDto.getNightPremiumDetailId());
				checkConcurrencyControl(nightPremiumDetail.getUpdateCount(), nightPremiumDetailDto.getUpdateCount());
			}
			BeanUtils.copyProperties(nightPremiumDetailDto, nightPremiumDetail);
			if (nightPremiumDetail.getNightPremiumDetailId() == null || nightPremiumDetail.getNightPremiumDetailId() <= 0) {
				nightPremiumDetail.setNightPremiumDetailId(null);
				nightPremiumDetail.setUpdateCount(0);
			} else {
				nightPremiumDetail.setUpdateCount(nightPremiumDetailDto.getUpdateCount() + 1);
			}
			nightPremiumDetail.setUpdateDatetime(new Date());
			nightPremiumDetail = this.nightPremiumDetailDao.saveOrUpdateNightPremiumDetail(nightPremiumDetail);
			BeanUtils.copyProperties(nightPremiumDetail, nightPremiumDetailDto);
			return nightPremiumDetailDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setNightPremiumDetailDao(NightPremiumDetailDao nightPremiumDetailDao) {
		this.nightPremiumDetailDao = nightPremiumDetailDao;
	}

}
