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

import com.capspay.dao.system.OtherPayDefinitionDao;
import com.capspay.dto.system.OtherPayDefinitionComboDto;
import com.capspay.dto.system.OtherPayDefinitionDto;
import com.capspay.dto.system.OtherPayScaleRateDto;
import com.capspay.model.security.User;
import com.capspay.model.system.OtherPayDefinition;
import com.capspay.model.system.OtherPayScaleRate;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.OtherPayDefinitionService;

@Service(value = "OtherPayDefinitionService")
@Transactional
public class OtherPayDefinitionServiceImpl extends ConcurrencyControllServiceUtility implements OtherPayDefinitionService {

	private static final Logger logger = LoggerFactory.getLogger(OtherPayDefinitionServiceImpl.class);

	@Autowired
	OtherPayDefinitionDao otherPayDefinitionDao;

	@Override
	@Transactional(readOnly = true)
	public List<OtherPayDefinitionDto> getOtherPayDefinitionList() throws Exception {
		List<OtherPayDefinition> otherPayDefinitionList = otherPayDefinitionDao.getOtherPayDefinitionList();
		logger.info("OtherPayDefinitionServiceImpl -> getOtherPayDefinitionList");
		User user = new User();
		try {
			List<OtherPayDefinitionDto> result = new ArrayList<OtherPayDefinitionDto>();
			for (OtherPayDefinition otherPayDefinition : otherPayDefinitionList) {
				OtherPayDefinitionDto otherPayDefinitionDto = new OtherPayDefinitionDto();
				BeanUtils.copyProperties(otherPayDefinition, otherPayDefinitionDto);
				
				List<OtherPayScaleRate> OtherPayScaleRatesList = otherPayDefinition.getOtherPayScaleRates();
				List<OtherPayScaleRateDto> otherPayScaleRatesDtoList = new ArrayList<OtherPayScaleRateDto>();
				if (OtherPayScaleRatesList != null && !OtherPayScaleRatesList.isEmpty()) {
					for (OtherPayScaleRate otherPayScaleRate : OtherPayScaleRatesList) {
						OtherPayScaleRateDto otherPayScaleRateDto = new OtherPayScaleRateDto();
						BeanUtils.copyProperties(otherPayScaleRate,otherPayScaleRateDto);
						otherPayScaleRatesDtoList.add(otherPayScaleRateDto);
					}
				}
				if (otherPayDefinition.getUpdateUser() != null) {
					user = getEntityById(User.class, otherPayDefinition.getUpdateUser());
					if (user != null) {
						otherPayDefinitionDto.setUserId(user.getUserId());
					}
				}				
				otherPayDefinitionDto.setOtherPayScaleRateList(otherPayScaleRatesDtoList);
				result.add(otherPayDefinitionDto);
			}
			return result;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public OtherPayDefinitionDto saveOrUpdateOtherPayDefinition(OtherPayDefinitionDto otherPayDefinitionDto) throws Exception {
		try {
			logger.info("OtherPayDefinitionServiceImpl -> saveOrUpdateOtherPayDefinition");

			OtherPayDefinition otherPayDefinition = new OtherPayDefinition();
			if (otherPayDefinitionDto.getOtherPayDefinitionId() != null && otherPayDefinitionDto.getOtherPayDefinitionId() > 0) {
				otherPayDefinition = (OtherPayDefinition) getEntityById(OtherPayDefinition.class, otherPayDefinitionDto.getOtherPayDefinitionId());
				checkConcurrencyControl(otherPayDefinition.getUpdateCount(), otherPayDefinitionDto.getUpdateCount());
			}

			BeanUtils.copyProperties(otherPayDefinitionDto, otherPayDefinition);

			if (otherPayDefinition.getOtherPayDefinitionId() == null || otherPayDefinition.getOtherPayDefinitionId() <= 0) {
				otherPayDefinition.setOtherPayDefinitionId(null);
				otherPayDefinition.setUpdateCount(0);
			} else {
				otherPayDefinition.setUpdateCount(otherPayDefinitionDto.getUpdateCount() + 1);
			}
			otherPayDefinition.setUpdateDatetime(new Date());
			otherPayDefinition = this.otherPayDefinitionDao.saveOrUpdateOtherPayDefinition(otherPayDefinition);

			if (otherPayDefinitionDto.getOtherPayScaleRateList() != null && !otherPayDefinitionDto.getOtherPayScaleRateList().isEmpty()) {
				OtherPayScaleRate otherPayScaleRate = new OtherPayScaleRate();
				BeanUtils.copyProperties(otherPayDefinitionDto.getOtherPayScaleRateList().get(0), otherPayScaleRate);
				otherPayScaleRate.setUpdateDatetime(new Date());
				otherPayScaleRate.setOtherPayDefinitionId(otherPayDefinition.getOtherPayDefinitionId());
				otherPayScaleRate = otherPayDefinitionDao.saveOrUpdateOtherPayScaleRate(otherPayScaleRate);
				BeanUtils.copyProperties(otherPayScaleRate,otherPayDefinitionDto.getOtherPayScaleRateList().get(0));
			}
			BeanUtils.copyProperties(otherPayDefinition, otherPayDefinitionDto);
			return otherPayDefinitionDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(readOnly = true)
	public List<OtherPayDefinitionComboDto> getOtherPayDefinitionComboList() throws Exception {
		logger.info("OtherPayDefinitionServiceImpl -> getOtherPayDefinitionComboList");
		try {
			return otherPayDefinitionDao.getOtherPayDefinitionComboList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setOtherPayDefinitionDao(OtherPayDefinitionDao otherPayDefinitionDao) {
		this.otherPayDefinitionDao = otherPayDefinitionDao;
	}

}
