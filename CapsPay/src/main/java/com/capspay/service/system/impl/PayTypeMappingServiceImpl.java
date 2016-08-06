package com.capspay.service.system.impl;

import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.system.PayTypeMappingDao;
import com.capspay.dto.system.PayTypeMappingDto;
import com.capspay.model.system.PayTypeMapping;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.PayTypeMappingService;

@Service(value = "payTypeMappingService")
@Transactional
public class PayTypeMappingServiceImpl extends ConcurrencyControllServiceUtility implements PayTypeMappingService {
	
	private static final Logger logger = LoggerFactory.getLogger(PayTypeMappingServiceImpl.class);

	@Autowired
	PayTypeMappingDao payTypeMappingDao;

	@Override
	@Transactional(readOnly = true)
	public List<PayTypeMappingDto> getPayTypeMappingList() throws Exception {
		logger.info("PayTypeMappingServiceImpl -> getPayTypeMappingList");
		try {
			List<PayTypeMappingDto> payTypeMappingList = payTypeMappingDao.getPayTypeMappingList();
			return payTypeMappingList;
		} catch (Exception e) {
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public PayTypeMappingDto saveOrUpdatePayTypeMapping(PayTypeMappingDto payTypeMappingDto) throws Exception {
		logger.info("PayTypeMappingServiceImpl -> saveOrUpdatePayTypeMapping");
		try {
			PayTypeMapping payTypeMapping = new PayTypeMapping();

			if (payTypeMappingDto.getGrossMappingId() != null && payTypeMappingDto.getGrossMappingId() > 0) {
				payTypeMapping = getEntityById(PayTypeMapping.class, payTypeMappingDto.getGrossMappingId());
				checkConcurrencyControl(payTypeMapping.getUpdateCount(), payTypeMappingDto.getUpdateCount());
			}

			BeanUtils.copyProperties(payTypeMappingDto, payTypeMapping);
			if (payTypeMapping.getGrossMappingId() == null || payTypeMapping.getGrossMappingId() < 1) {
				payTypeMapping.setGrossMappingId(null);
				payTypeMapping.setUpdateCount(0);
			} else {
				payTypeMapping.setUpdateCount(payTypeMappingDto.getUpdateCount() + 1);
			}
			payTypeMapping.setUpdateDatetime(new Date());
			if (payTypeMapping.getContractId() == null || payTypeMapping.getContractId() == 0) {
				payTypeMapping.setContractId(null);
			}
			if (payTypeMapping.getContractUnionScheduleId() == null || payTypeMapping.getContractUnionScheduleId() == 0) {
				payTypeMapping.setContractUnionScheduleId(null);
			}
			if (payTypeMapping.getContractUnionScheduleOccupationId() == null || payTypeMapping.getContractUnionScheduleOccupationId() == 0) {
				payTypeMapping.setContractUnionScheduleOccupationId(null);
			}
			if (payTypeMapping.getContractUnionId() == null || payTypeMapping.getContractUnionId() == 0) {
				payTypeMapping.setContractUnionId(null);
			}
			if (payTypeMapping.getMealPenalty() == null) {
				payTypeMapping.setMealPenalty(0);
			}
			/*if (payTypeMapping.getActualWork() == null) {
				payTypeMapping.setActualWork(0);
			}
			if (payTypeMapping.getPensionable() == null) {
				payTypeMapping.setPensionable(0);
			}*/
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
			BeanUtils.copyProperties(payTypeMapping, payTypeMappingDto);
			return payTypeMappingDto;
		} catch (Exception e) {
			throw e;
		}

	}

	public void setPayTypeMappingDao(PayTypeMappingDao payTypeMappingDao) {
		this.payTypeMappingDao = payTypeMappingDao;
	}

}
