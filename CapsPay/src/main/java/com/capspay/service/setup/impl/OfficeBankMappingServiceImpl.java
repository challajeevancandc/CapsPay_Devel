package com.capspay.service.setup.impl;

import java.util.Date;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.OfficeBankMappingDao;
import com.capspay.dto.setup.OfficeBankMappingDto;
import com.capspay.model.setup.OfficeBankMapping;
import com.capspay.service.setup.OfficeBankMappingService;
import org.springframework.beans.BeanUtils;

import com.capspay.service.common.ConcurrencyControllServiceUtility;

@Service(value = "OfficeBankMappingService")
@Transactional
public class OfficeBankMappingServiceImpl extends ConcurrencyControllServiceUtility implements OfficeBankMappingService{
	
	private static final Logger logger = LoggerFactory.getLogger(OfficeServiceImpl.class);
	
	@Autowired
	OfficeBankMappingDao officeBankMappingDao;

	@Override
	public OfficeBankMappingDto saveOrUpdateOfficeBankMapping(OfficeBankMappingDto officeBankMappingDto) throws Exception {
		logger.info("OfficeServiceImpl -> saveOrUpdateOfficeBankMapping");
		try {
			OfficeBankMapping officeBankMapping = new OfficeBankMapping();
			
			/*if (officeBankMappingDto.getOfficeId() != null && officeBankMappingDto.getOfficeId() > 0) {
				officeBankMapping = getEntityById(OfficeBankMapping.class, officeBankMappingDto.getOfficeId());
			} */
			BeanUtils.copyProperties(officeBankMappingDto, officeBankMapping);

			//Save/Update/Delete OfficeBankMapping
			if (officeBankMapping.getOfficeId() == null || officeBankMapping.getOfficeId() <= 0) {
				officeBankMapping.setOfficeId(null);
				officeBankMapping.setUpdateCount(0);
			} else {
				officeBankMapping.setUpdateCount(officeBankMapping.getUpdateCount() + 1);
			}
			
			officeBankMapping.setUpdatedOn(new Date());
			officeBankMapping = this.officeBankMappingDao.saveOrUpdateOfficeBankMapping(officeBankMapping);
			BeanUtils.copyProperties(officeBankMapping, officeBankMappingDto);
			return officeBankMappingDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	}
