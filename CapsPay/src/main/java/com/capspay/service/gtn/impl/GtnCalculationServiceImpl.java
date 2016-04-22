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
import com.capspay.dto.gtn.GtnYtdTaxGrossDto;
import com.capspay.dto.gtn.TaxableGrossDto;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.utils.ApplicationConstants;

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
		
		String originalPayDate = effectiveDate;
		
		// During adjustment implementation, get original batch pay date
		if (gtnData.getIsAdjustOrigGeocode() == 1) {
			
			//Loading Employee Address rows based on Original Pay Date
			originalPayDate = gtnCalculationDao.getOriginalPayDate(gtnData.getInvoiceGroupId());
			
		} else {
			
			//Loading Employee Address rows based on current Pay Date
			originalPayDate = gtnData.getPayDate();
			gtnData.setOrigAddressPayDate(originalPayDate);
		}
		
		GtnAddressDto addressDto = gtnCalculationDao.getEmployeeAddress(eorEmployeeId, originalPayDate);
		
		if (addressDto != null) {
			if (addressDto.getAddressType().equalsIgnoreCase("P")) {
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
				
				if (addressDto.getCountry().equals("US")) {
					
					////checkEmployeeAddressSpecialSTECodes
					
					boolean employeeAddressUpdateRequired = false;
					
					if (gtnData.getResLocationCode() != null && !gtnData.getResLocationCode().equals(ApplicationConstants.EMPTY_SPACE) && !gtnData.getResLocationCode().equals("99-999-999999")) {
						
						if (gtnData.getResLocationCode().substring(0,2).equals("39") && gtnData.getResSchoolDistrictCode() == null) { // <-- Ohio
							employeeAddressUpdateRequired = true;
							
						} else if (gtnData.getResLocationCode().substring(0,2).equals("41") && gtnData.getResTransitDistrictCode() == null) { // <-- Oregon
							employeeAddressUpdateRequired = true;
							
						} else if (gtnData.getResLocationCode().substring(0,2).equals("42") && (gtnData.getResSchoolDistrictCode() == null || gtnData.getResMunicipalityCode() == null)) { // <-- Pennsylvania
							employeeAddressUpdateRequired = true;
							
						} else {
							employeeAddressUpdateRequired = false;
						}
					}
					//TODO : Update Permanant address
					
				} else if (gtnData.getResLocationCode() != null && gtnData.getResLocationCode().length() > 2) {
					gtnData.setResStateCode(addressDto.getAddressGeocode().substring(0,2));
				} else {
					gtnData.setResStateCode(ApplicationConstants.EMPTY_STRING);
				}
			} else if (addressDto.getAddressType().equalsIgnoreCase("M")) {
				gtnData.setEorEmployeeAddressMailingId(addressDto.getEorEmployeeAddressId());
			}
			
			
			if (gtnData.getResStateCode().equals(ApplicationConstants.EMPTY_SPACE) || gtnData.getResState().equals("XX")) {
				
				if (!addressDto.getCountry().equals("US") && !gtnData.getEmployeeType().equalsIgnoreCase("CORP")) {
					// Insert this Message with severity "E"
					System.out.println("Employee - " + gtnData.getSsn() + " - " + gtnData.getLastName() + ", " + gtnData.getFirstName() + " - Non Corp Employees must have a valid US Address ");
				} 
				
				if (gtnData.getResLocationCode().equals("99-999-999999")) {
					// Insert this Message with severity "E"
					System.out.println("Employee - " + gtnData.getSsn() + " - " + gtnData.getLastName() + ", " + gtnData.getFirstName() + " - Invalid Resident Location ");
				}
				
			}
			
		} else {
			throw new Exception("No address found for eor employee Id " + eorEmployeeId + " SSN : " + gtnData.getSsn());
		}
	}
	//pcd - gtnData
	//sqlRow - addressDto	
	@Override
	public void loadEorEmployeeYtdGross(GtnGrossData gtnData) {
		
		// TODO: Add adjustment logic during implementation.
		List<GtnYtdTaxGrossDto> ytdGrossList = gtnCalculationDao.getEorEmployeeYtdList(gtnData.getEorId(), gtnData.getInvoiceGroupId(), gtnData.getEorEmployeeId(), gtnData.getPayDate());
		
		if (ytdGrossList != null && !ytdGrossList.isEmpty()) {
			for (GtnYtdTaxGrossDto ytdGross : ytdGrossList) {
				if (!(ytdGross.getIsSupplemental() == 1 && !ytdGross.getTaxType().equals("00-000-0000-FIT-000")
					  && !ytdGross.getTaxType().contains("000-0000-SIT-000"))) {
					addYtdGrossForEmployee(gtnData, ytdGross);
					
				}
			}
		}
	}
	
	@Override
	public void loadEorEmployeeQtdGross(GtnGrossData gtnData) {
		List<GtnYtdTaxGrossDto> qtdGrossList = gtnCalculationDao.getEorEmployeeQtdList(gtnData.getEorId(), gtnData.getInvoiceGroupId(), gtnData.getEorEmployeeId(), gtnData.getPayDate());
	}
	
	@Override
	public void loadEorEmployeeMtdGross(GtnGrossData gtnData) {
		List<GtnYtdTaxGrossDto> mtdGrossList = gtnCalculationDao.getEorEmployeeMtdList(gtnData.getEorId(), gtnData.getInvoiceGroupId(), gtnData.getEorEmployeeId(), gtnData.getPayDate());
	}
	
	private void addYtdGrossForEmployee(GtnGrossData gtnData, GtnYtdTaxGrossDto ytdGross) {
		
		if (ytdGross.getTaxType().substring(0, 2).equals("00")) {
			// FED TAX
			
			if ("00-000-0000-FIT-000".equals(ytdGross.getTaxType())) {
				
				if (ytdGross.getIsSupplemental() == 1) {
					gtnData.setYtdFitSupplementalWages(ytdGross.getTaxable());
				}
				else {
					gtnData.setYtdFitTaxes(ytdGross.getAmount());
					gtnData.setYtdFitWages(ytdGross.getTaxable());
					gtnData.setYtdFitCalculatedOn(ytdGross.getTaxable());
				}
				
			} else if ("00-000-0000-FIT-000".equals(ytdGross.getTaxType())) {
				
				gtnData.setYtdErFutaTaxes(ytdGross.getAmount());
				gtnData.setYtdErFutaWages(ytdGross.getTaxable());
				gtnData.setYtdErFutaCalculatedOn(ytdGross.getCalculatedOn());
				
			} else if ("00-000-0000-ER_FUTA-000".equals(ytdGross.getTaxType())) {
				
				gtnData.setYtdErFutaTaxes(ytdGross.getAmount());
				gtnData.setYtdErFutaWages(ytdGross.getTaxable());
				gtnData.setYtdErFutaCalculatedOn(ytdGross.getCalculatedOn());
				
			} else if ("00-000-0000-ER_FUTA-SUP".equals(ytdGross.getTaxType())) {
				
				gtnData.setYtdErFutaSupTaxes(ytdGross.getAmount());
				gtnData.setYtdErFutaSupWages(ytdGross.getTaxable());
				gtnData.setYtdErFutaSupCalculatedOn(ytdGross.getCalculatedOn());
				
			} else if (ytdGross.getTaxType().contains("FICA-")) {
				
				if ("00-000-0000-FICA-000".equals(ytdGross.getTaxType())) {
					gtnData.setYtdFicaTaxes(ytdGross.getAmount());
					gtnData.setYtdFicaWages(ytdGross.getTaxable());
					gtnData.setYtdFicaCalculatedOn(ytdGross.getCalculatedOn());
				} else {
					gtnData.setYtdErFicaTaxes(ytdGross.getAmount());
					gtnData.setYtdErFicaWages(ytdGross.getTaxable());
					gtnData.setYtdErFicaCalculatedOn(ytdGross.getCalculatedOn());
				}
				
			} else if (ytdGross.getTaxType().contains("MEDI-")) {
				
				if ("00-000-0000-MEDI-000".equals(ytdGross.getTaxType())) {
					gtnData.setYtdMediTaxes(ytdGross.getAmount());
					gtnData.setYtdMediWages(ytdGross.getTaxable());
					gtnData.setYtdMediCalculatedOn(ytdGross.getCalculatedOn());
				} else if ("00-000-0000-MEDI2-000".equals(ytdGross.getTaxType())) {
					gtnData.setYtdMedi2Taxes(ytdGross.getAmount());
					gtnData.setYtdMedi2Wages(ytdGross.getTaxable());
					gtnData.setYtdMedi2CalculatedOn(ytdGross.getCalculatedOn());
				} else {
					gtnData.setYtdErMediTaxes(ytdGross.getAmount());
					gtnData.setYtdErMediWages(ytdGross.getTaxable());
					gtnData.setYtdErMediCalculatedOn(ytdGross.getCalculatedOn());
				}
			} 
		} else {
			// STATE TAx
			
		}
	}
}
