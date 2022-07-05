package com.capspay.service.common.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.common.VendorDao;
import com.capspay.dto.common.VendorDto;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.common.VendorService;

@Service (value = "vendorService")
public class VendorServiceImpl extends ConcurrencyControllServiceUtility implements VendorService {

	private static final Logger logger = LoggerFactory.getLogger(VendorServiceImpl.class);
	
	@Autowired
	VendorDao vendorDao;
	
	@Override
	public List<VendorDto> getVendorList(String vendorName, String vendorNumber, Integer eorId) throws Exception {
		logger.info("VendorServiceImpl -> getVendorList");
		try {
			if( vendorName == null){
				vendorName = "%";
			}else{
				vendorName = "%"+vendorName+"%";
			}
			if( vendorNumber == null){
				vendorNumber = "%";
			}else{
				vendorNumber = vendorNumber+"%";
			}
			return vendorDao.getVendorList(vendorName, vendorNumber, eorId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setVendorDao(VendorDao vendorDao) {
		this.vendorDao = vendorDao;
	}

}
