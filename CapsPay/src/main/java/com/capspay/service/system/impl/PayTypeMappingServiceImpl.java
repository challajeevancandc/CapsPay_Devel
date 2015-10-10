package com.capspay.service.system.impl;

import java.util.Date;
import java.util.List;
import javax.transaction.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.capspay.dao.system.PayTypeMappingDao;
import com.capspay.dto.system.PayTypeMappingDto;
import com.capspay.model.system.PayTypeMapping;
import com.capspay.service.system.PayTypeMappingService;

@Service(value = "payTypeMappingService")
@Transactional
public class PayTypeMappingServiceImpl implements PayTypeMappingService {
	private static final Logger logger = LoggerFactory.getLogger(PayTypeMappingServiceImpl.class);

	@Autowired
	PayTypeMappingDao payTypeMappingDao;

	/**
	 * get all PayType Mapping values from database and assign it to list of
	 * PayType Mapping dtos.
	 */

	@Override
	public List<PayTypeMappingDto> getPayTypeMappingList() {
		logger.info("PayTypeMappingServiceImpl -> getPayTypeMappingList");
		List<PayTypeMappingDto> payTypeMappingList = payTypeMappingDao.getPayTypeMappingList();
		return payTypeMappingList;

	}

	/**
	 * adding PayType Mapping values to database.
	 */
	@Override
	public PayTypeMappingDto saveOrUpdatePayTypeMapping(PayTypeMappingDto payTypeMappingDto) {

		PayTypeMapping payTypeMapping = new PayTypeMapping();
		BeanUtils.copyProperties(payTypeMappingDto, payTypeMapping);
		if (payTypeMapping.getGrossMappingId() == null|| payTypeMapping.getGrossMappingId() < 1) {
			payTypeMapping.setGrossMappingId(null);
			payTypeMapping.setUpdateCount(0);
		} else {
			payTypeMapping.setUpdateCount(payTypeMappingDto.getUpdateCount() + 1);
		}
		payTypeMapping.setUpdateDatetime(new Date());
		if (payTypeMapping.getMealPenalty() == null) {
			payTypeMapping.setMealPenalty(0);
		}
		if (payTypeMapping.getActualWork() ==  null) {
			payTypeMapping.setActualWork(0);
		}
		if (payTypeMapping.getPensionable() == null) {
			payTypeMapping.setPensionable(0);
		}
		if (payTypeMapping.getCompable() == null) {
			payTypeMapping.setCompable(0);
		}
		if (payTypeMapping.getBillable() == null) {
			payTypeMapping.setBillable(0);
		}
		if (payTypeMapping.getHolidayable() == null) {
			payTypeMapping.setHolidayable(0);
		}
		if (payTypeMapping.getVacationable() == null) {
			payTypeMapping.setVacationable(0);
		}
		if (payTypeMapping.getTaxable() == null) {
			payTypeMapping.setTaxable(0);
		}
		if (payTypeMapping.getNotNullCount() == null) {
			payTypeMapping.setNotNullCount(0);
		}
		payTypeMapping = this.payTypeMappingDao.saveOrUpdatePayTypeMapping(payTypeMapping);
		logger.info("PayTypeMappingServiceImpl -> saveOrUpdatePayTypeMapping");
		BeanUtils.copyProperties(payTypeMapping, payTypeMappingDto);
		return payTypeMappingDto;

	}

	public void setPayTypeMappingDao(PayTypeMappingDao payTypeMappingDao) {
		this.payTypeMappingDao = payTypeMappingDao;
	}

}
