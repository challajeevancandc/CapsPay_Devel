package com.capspay.service.gtn.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dto.gtn.GtnAddressDto;
import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.dto.gtn.GtnGrossData;
import com.capspay.dto.gtn.TaxableGrossDto;
import com.capspay.service.gtn.GtnCalculationService;

@Transactional(readOnly = true)
@Service
public class GtnCalculationServiceImpl implements GtnCalculationService {
	
	private static final Logger logger = LoggerFactory.getLogger(GtnCalculationServiceImpl.class);
	
	@Autowired
	GtnCalculationDao gtnCalculationDao;
	
	@Override
	public GtnBatchInfoDto getBatchInfo(Long batchId) {
		logger.info("GtnCalculationServiceImpl -> getBatchInfo");
		return gtnCalculationDao.getBatchInfo(batchId);
	}
	
	@Override
	public List<TaxableGrossDto> getTaxableGrossList(final Long invoiceGroupId, final String type) {
		logger.info("GtnCalculationServiceImpl -> getTaxableGrossList");
		return gtnCalculationDao.getTaxableGrossList(invoiceGroupId, type);
	}
	
	@Override
	public void getEmployeeAddress(GtnGrossData gtnData, final Integer eorEmployeeId, final String effectiveDate) throws Exception {
		logger.info("GtnCalculationServiceImpl -> getEmployeeAddress");
		
		// TODO: During adjustment implementation, get original batch pay date
		
		GtnAddressDto addressDto = gtnCalculationDao.getEmployeeAddress(eorEmployeeId, effectiveDate);
		
		if (addressDto != null) {
			gtnData.setResAddress1(addressDto.getAddress1());
			gtnData.setResState(addressDto.getState());
			gtnData.setResCity(addressDto.getCity());
			gtnData.setResState(addressDto.getState());
			gtnData.setResCountry(addressDto.getCountry());
			gtnData.setResLocationCode(addressDto.getAddressGeocode());
			gtnData.setResMunicipalityCode(addressDto.getAddressMunicipalitycode());
			gtnData.setResSchoolDistrictCode(addressDto.getAddressSchoolDistrictcode());
			gtnData.setResStateCode(addressDto.getAddressTransitDistrictcode());
			gtnData.setResZip(addressDto.getZip());
		} else {
			throw new Exception("No address found for eor employee Id " + eorEmployeeId);
		}
	}
}
