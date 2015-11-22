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

import com.capspay.dao.setup.OfficeDao;
import com.capspay.dto.combo.OfficeComboDto;
import com.capspay.dto.setup.OfficeDto;
import com.capspay.model.setup.Office;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.OfficeService;

/**
 * This service class performs CRUD operation for the ax_office(setup offices)
 * table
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

	@Override
	public List<OfficeDto> getOfficesList() throws Exception {
		logger.info("OfficeServiceImpl -> getOfficesList");
		try {
			List<Office> officeList = officeDao.getOfficeList();
			List<OfficeDto> result = new ArrayList<OfficeDto>();
			for (Office office : officeList) {
				OfficeDto officeDto = new OfficeDto();
				BeanUtils.copyProperties(office, officeDto);
				result.add(officeDto);
			}
			return result;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public OfficeDto saveOrUpdateOffice(OfficeDto officeDto) throws Exception {
		logger.info("OfficeServiceImpl -> saveOrUpdateOffice");
		try {
			Office office = new Office();
			if(officeDto.getOfficeId() != null && officeDto.getOfficeId() > 0 ) {
				office = getEntityById(Office.class, officeDto.getOfficeId());
				checkConcurrencyControl(office.getUpdateCount(), officeDto.getUpdateCount());
			}
			BeanUtils.copyProperties(officeDto, office);
			
			if(office.getOfficeId() == null || office.getOfficeId() <= 0) {
				office.setOfficeId(null);
				office.setUpdateCount(0);
			}else{
				office.setUpdateCount(officeDto.getUpdateCount() + 1);
			}
			office.setUpdateDatetime(new Date());
			office = this.officeDao.saveOrUpdateOffice(office);
			BeanUtils.copyProperties(office, officeDto);
			return officeDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<OfficeComboDto> getOfficeComboList(Integer isVirtualOffice) throws Exception {
		logger.info("OfficeServiceImpl -> getOfficeComboList");
		try {
			List<Office> officeList = officeDao.getOfficeComboList(isVirtualOffice);
			List<OfficeComboDto> officeComboDtoList = new ArrayList<OfficeComboDto>();
			for (Office office : officeList) {
				OfficeComboDto officeComboDto = new OfficeComboDto();
				officeComboDto.setOfficeId(office.getOfficeId());
				officeComboDto.setOfficeAbbreviation(office.getOfficeAbbreviation());
				officeComboDto.setOfficeName(office.getOfficeName());
				officeComboDto.setIsVirtualOffice(office.getIsVirtualOffice());
				officeComboDtoList.add(officeComboDto);
			}
			return officeComboDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setOfficeDao(OfficeDao officeDao) {
		this.officeDao = officeDao;
	}

}
