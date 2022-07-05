package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.OfficeBankMappingDao;
import com.capspay.dao.setup.OfficeDao;
import com.capspay.dto.combo.OfficeComboDto;
import com.capspay.dto.setup.OfficeBankMappingDto;
import com.capspay.dto.setup.OfficeDto;
import com.capspay.model.setup.Office;
import com.capspay.model.setup.OfficeBankMapping;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.OfficeService;

/**
 * 
 * @author kshahu
 * 
 */
@Service(value = "officeService")
@Transactional
public class OfficeServiceImpl extends ConcurrencyControllServiceUtility implements OfficeService {

	private static final Logger logger = LoggerFactory.getLogger(OfficeServiceImpl.class);

	@Autowired
	OfficeDao officeDao;
	
	@Autowired
	OfficeBankMappingDao officeBankMappingDao;

	@Override
	public List<OfficeDto> getOfficesList(Integer eorId) throws Exception {
		logger.info("OfficeServiceImpl -> getOfficesList");
		try {
			List<OfficeDto> officeList = officeDao.getOfficeList(eorId);
			return officeList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public OfficeDto saveOrUpdateOffice(OfficeDto officeDto) throws Exception {
		logger.info("OfficeServiceImpl -> saveOrUpdateOffice");
		try {
			Office office = new Office();
			
			//Concurrency Control
			if (officeDto.getOfficeId() != null && officeDto.getOfficeId() > 0) {
				office = getEntityById(Office.class, officeDto.getOfficeId());
				checkConcurrencyControl(office.getUpdateCount(), officeDto.getUpdateCount());
			}
			BeanUtils.copyProperties(officeDto, office);

			//Save/Update/Delete Office
			if (office.getOfficeId() == null || office.getOfficeId() <= 0) {
				office.setOfficeId(null);
				office.setUpdateCount(0);
			} else {
				office.setUpdateCount(officeDto.getUpdateCount() + 1);
			}
			office.setUpdateDatetime(new Date());
			office = this.officeDao.saveOrUpdateOffice(office);
			BeanUtils.copyProperties(office, officeDto);
			return officeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	
	@Override
	public OfficeBankMappingDto saveOrUpdateOfficeBankMapping(OfficeBankMappingDto officeBankMappingDto) throws Exception {
		logger.info("OfficeServiceImpl -> saveOrUpdateOfficeBankMapping");
		try {
			OfficeBankMapping officeBankMapping=null;
			officeBankMapping  = officeBankMappingDao.getOfficeBankMapping(
					officeBankMappingDto.getEorId(), officeBankMappingDto.getOfficeId(), officeBankMappingDto.getBankId());
			
			if(officeBankMapping==null) {
				officeBankMapping = new OfficeBankMapping();
			}else if(officeBankMappingDto.getBankId() == null || officeBankMappingDto.getBankId() == 0 ) {
				officeBankMapping.setDeleted(1);
				officeBankMapping.setUpdateUser(officeBankMappingDto.getUpdateUser());
			}else {
				officeBankMappingDto.setOfficeBankMappingId(officeBankMapping.getOfficeBankMappingId());
			}
			if(!(officeBankMappingDto.getBankId() == null || officeBankMappingDto.getBankId() == 0 )) {
				BeanUtils.copyProperties(officeBankMappingDto, officeBankMapping);
			}
			if(officeBankMapping.getCreatedOn() == null) {
				officeBankMapping.setCreatedOn(new Date());
				officeBankMapping.setCreatedBy(officeBankMappingDto.getUpdateUser());
			}
			officeBankMapping.setUpdatedOn(new Date());
			
			officeBankMapping = this.officeBankMappingDao.saveOrUpdateOfficeBankMapping(officeBankMapping);
			BeanUtils.copyProperties(officeBankMapping, officeBankMappingDto);
			return officeBankMappingDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<OfficeComboDto> getOfficeComboList(Integer isVirtualOffice) throws Exception {
		logger.info("OfficeServiceImpl -> getOfficeComboList");
		try {
			return officeDao.getOfficeComboList(isVirtualOffice);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setOfficeDao(OfficeDao officeDao) {
		this.officeDao = officeDao;
	}

}
