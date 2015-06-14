package com.capspay.service.setup.impl;



import java.util.List;
import javax.transaction.Transactional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.OfficeDao;
import com.capspay.model.setup.Office;
import com.capspay.service.setup.OfficeService;

/**
 * This service class performs CRUD operation for the ax_office(setup offices) table
 * @author kshahu
 *
 */
@Service(value = "officeService")
@Transactional
public class OfficeServiceImpl implements OfficeService {
	
	@Autowired
	OfficeDao officeDao;

	@Override
	public List<Office> getOfficesList() {
		List<Office> officeList = officeDao.getOfficeList();
		return officeList;
	}

	@Override
	public void saveOrUpdateOffice(Office office) {
		office.setUpdateUser(8264L);	
		this.officeDao.saveOrUpdateOffice(office);

	}
	
	public void setOfficeDao(OfficeDao officeDao) {
		this.officeDao = officeDao;
	}

}
