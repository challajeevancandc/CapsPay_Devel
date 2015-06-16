package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.OfficeDao;
import com.capspay.dto.setup.OfficeDto;
import com.capspay.model.setup.Office;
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
public class OfficeServiceImpl implements OfficeService {

	@Autowired
	OfficeDao officeDao;

	@Override
	public List<OfficeDto> getOfficesList() {
		List<Office> officeList = officeDao.getOfficeList();
		List<OfficeDto> result = new ArrayList<OfficeDto>();
		for (Office office : officeList) {
			OfficeDto officeDto = new OfficeDto();
			BeanUtils.copyProperties(office, officeDto);
			result.add(officeDto);
		}
		return result;
	}

	@Override
	public OfficeDto saveOrUpdateOffice(OfficeDto officeDto) {
		officeDto.setUpdateUser(8264L);
		Office office = new Office();
		BeanUtils.copyProperties(officeDto, office);
		office = this.officeDao.saveOrUpdateOffice(office);
		BeanUtils.copyProperties(office, officeDto);
		return officeDto;

	}

	public void setOfficeDao(OfficeDao officeDao) {
		this.officeDao = officeDao;
	}

}
