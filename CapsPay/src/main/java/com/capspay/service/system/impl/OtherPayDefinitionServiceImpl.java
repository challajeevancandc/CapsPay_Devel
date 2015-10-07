package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.OtherPayDefinitionDao;
import com.capspay.dto.system.OtherPayDefinitionComboDto;
import com.capspay.dto.system.OtherPayDefinitionDto;
import com.capspay.dto.system.OtherPayScaleRateDto;
import com.capspay.model.system.OtherPayDefinition;
import com.capspay.model.system.OtherPayScaleRate;
import com.capspay.service.system.OtherPayDefinitionService;

@Service(value = "OtherPayDefinitionService")
@Transactional
public class OtherPayDefinitionServiceImpl implements OtherPayDefinitionService {

	private static final Logger logger = LoggerFactory.getLogger(OtherPayDefinitionServiceImpl.class);
	
	@Autowired
	OtherPayDefinitionDao otherPayDefinitionDao;
	
	@Override
	public List<OtherPayDefinitionDto> getOtherPayDefinitionList() {
		List<OtherPayDefinition> otherPayDefinitionList = otherPayDefinitionDao.getOtherPayDefinitionList();
		logger.info("OtherPayDefinitionServiceImpl -> getOtherPayDefinitionList");
		
		List<OtherPayDefinitionDto> result = new ArrayList<OtherPayDefinitionDto>();
		for (OtherPayDefinition otherPayDefinition : otherPayDefinitionList) {
			OtherPayDefinitionDto otherPayDefinitionDto = new OtherPayDefinitionDto();
			BeanUtils.copyProperties(otherPayDefinition, otherPayDefinitionDto);
			
			List<OtherPayScaleRate> OtherPayScaleRatesList = otherPayDefinition.getOtherPayScaleRates();
			List<OtherPayScaleRateDto> otherPayScaleRatesDtoList = new ArrayList<OtherPayScaleRateDto>();
			if (OtherPayScaleRatesList != null && !OtherPayScaleRatesList.isEmpty()) {
				for (OtherPayScaleRate otherPayScaleRate : OtherPayScaleRatesList) {
					OtherPayScaleRateDto otherPayScaleRateDto = new OtherPayScaleRateDto(); 
					BeanUtils.copyProperties(otherPayScaleRate, otherPayScaleRateDto);
					otherPayScaleRatesDtoList.add(otherPayScaleRateDto);
				}
			}
			otherPayDefinitionDto.setOtherPayScaleRateList(otherPayScaleRatesDtoList);
			
			result.add(otherPayDefinitionDto);
		}
		return result;
	}

	@Override
	public OtherPayDefinitionDto saveOrUpdateOtherPayDefinition(OtherPayDefinitionDto hireLocationDto) {
		return null;
	}
	
	/**
	 * To Get OtherPayDefinition Combo List
	 * @return
	 */
	@Override
	public List<OtherPayDefinitionComboDto> getOtherPayDefinitionComboList() {
		logger.info("OtherPayDefinitionServiceImpl -> getOtherPayDefinitionComboList");
		List<OtherPayDefinitionComboDto> otherPayDefinitionDtoList = new ArrayList<OtherPayDefinitionComboDto>();
		try {
			otherPayDefinitionDtoList = otherPayDefinitionDao.getOtherPayDefinitionComboList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return otherPayDefinitionDtoList;
	}

	public void setOtherPayDefinitionDao(OtherPayDefinitionDao otherPayDefinitionDao) {
		this.otherPayDefinitionDao = otherPayDefinitionDao;
	}
	

}
