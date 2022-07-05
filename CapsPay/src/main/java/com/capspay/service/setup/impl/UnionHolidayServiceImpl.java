package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.UnionHolidayDao;
import com.capspay.dto.setup.UnionHolidayDto;
import com.capspay.model.setup.UnionHoliday;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.UnionHolidayService;

/**
 * @author apuppala
 * 
 */
@Service(value = "unionHolidayService")
@Transactional
public class UnionHolidayServiceImpl extends ConcurrencyControllServiceUtility implements UnionHolidayService {

	private static final Logger logger = LoggerFactory.getLogger(UnionHolidayServiceImpl.class);

	@Autowired
	UnionHolidayDao unionHolidayDao;

	@Override
	public List<UnionHolidayDto> getUnionHolidayList(final Integer contractId, final Integer unionLocalId) throws Exception {
		logger.info("UnionHolidayServiceImpl -> getUnionHolidayList");
		List<UnionHolidayDto> unionHolidayDtoList = new ArrayList<UnionHolidayDto>();
		try {
			unionHolidayDtoList = unionHolidayDao.getUnionHolidayList(contractId, unionLocalId);
			return unionHolidayDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public UnionHolidayDto saveOrUpdateUnionHoliday(UnionHolidayDto unionHolidayDto) throws Exception {
		logger.info("UnionHolidayServiceImpl -> saveOrUpdateUnionHoliday");
		try {
			UnionHoliday unionHoliday = new UnionHoliday();
			//Concurrency Control
			if (unionHolidayDto.getUnionHolidayId() != null && unionHolidayDto.getUnionHolidayId() > 0) {
				unionHoliday = getEntityById(UnionHoliday.class, unionHolidayDto.getUnionHolidayId());
				checkConcurrencyControl(unionHoliday.getUpdateCount(), unionHolidayDto.getUpdateCount());
			}
			BeanUtils.copyProperties(unionHolidayDto, unionHoliday);
			
			//Save/Update/Delete union holiday
			if (unionHoliday.getUnionHolidayId() == null || unionHoliday.getUnionHolidayId() <= 0) {
				unionHoliday.setUnionHolidayId(null);
				unionHoliday.setUpdateCount(0);
			} else {
				unionHoliday.setUpdateCount(unionHolidayDto.getUpdateCount() + 1);
			}
			
			unionHoliday.setUnionLocalId(unionHolidayDto.getUnionLocalId() == null || unionHolidayDto.getUnionLocalId() == 0 ? null : unionHolidayDto.getUnionLocalId());
			unionHoliday.setUpdateDatetime(new Date());
			unionHoliday = unionHolidayDao.saveOrUpdateUnionHoliday(unionHoliday);
			
			//Reading UnionHoliday By Id
			if (unionHolidayDto.getDeleted() != 1) {
				unionHoliday = getEntityById(UnionHoliday.class, unionHoliday.getUnionHolidayId());
				BeanUtils.copyProperties(unionHoliday, unionHolidayDto);
			}
			return unionHolidayDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public void addHolidayGroup(Integer contractId, Integer unionLocalId, Integer holidayGroup) throws Exception {
		logger.info("UnionHolidayServiceImpl -> addHolidayGroup");
		try {
			if (holidayGroup > 0) {
				unionHolidayDao.addHolidayGroup(contractId, unionLocalId, holidayGroup);
			} else {
				getUnionHolidayList(contractId, unionLocalId);
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<UnionHolidayDto> getUnionHolidayCombo(final Integer contractId, final Integer unionLocalId) throws Exception {
		logger.info("UnionHolidayServiceImpl -> getUnionHolidayCombo");
		List<UnionHolidayDto> unionHolidayDtoList = new ArrayList<UnionHolidayDto>();
		try {
			unionHolidayDtoList = unionHolidayDao.getUnionHolidayCombo(contractId, unionLocalId);
			return unionHolidayDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
}
