package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.UnionHolidayDao;
import com.capspay.dto.setup.UnionHolidayDto;
import com.capspay.model.setup.UnionHoliday;
import com.capspay.service.setup.UnionHolidayService;

/**
 * @author apuppala
 *
 */
@Service(value = "unionHolidayService")
@Transactional
public class UnionHolidayServiceImpl implements UnionHolidayService {
	
	private static final Logger logger = LoggerFactory.getLogger(UnionHolidayServiceImpl.class);
	
	@Autowired
	UnionHolidayDao unionHolidayDao;

	@Override
	public List<UnionHolidayDto> getUnionHolidayList(final Long contractId,final Long unionLocalId) {
		logger.info("UnionHolidayServiceImpl -> getUnionHolidayList");
		List<UnionHolidayDto> unionHolidayDtoList = new ArrayList<UnionHolidayDto>();
		try {
			unionHolidayDtoList = unionHolidayDao.getUnionHolidayList(contractId, unionLocalId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return unionHolidayDtoList;
	}

	@Override
	public UnionHolidayDto saveOrUpdateUnionHoliday(UnionHolidayDto unionHolidayDto) {
		logger.info("UnionHolidayServiceImpl -> getUnionHolidayList");
		UnionHoliday unionHoliday = new UnionHoliday();
		BeanUtils.copyProperties(unionHolidayDto, unionHoliday);
		if(unionHoliday.getUnionHolidayId() <=0){
			unionHoliday.setUnionHolidayId(null);
			unionHoliday.setUpdateCount(0);
		}else{
			unionHoliday.setUpdateCount(unionHolidayDto.getUpdateCount()+1);
		}
		unionHoliday.setUpdateDatetime(new Date());
		unionHoliday = unionHolidayDao.saveOrUpdateUnionHoliday(unionHoliday);
		BeanUtils.copyProperties(unionHoliday, unionHolidayDto);
		if(unionHolidayDto.getDeleted() != 1){
			unionHolidayDto = unionHolidayDao.getUnionHolidayListById(unionHolidayDto.getUnionHolidayId());
		}
		return unionHolidayDto;
	}

}
