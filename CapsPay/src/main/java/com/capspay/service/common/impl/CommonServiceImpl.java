package com.capspay.service.common.impl;

import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dto.eor.InvoiceNumberSageExportDto;
import com.capspay.model.gtn.Invoice;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.utils.DateUtil;
import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.combo.DeductionClassComboDto;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.CountryDto;
import com.capspay.dto.common.FileFormatTypeDto;
import com.capspay.dto.common.StateDto;
import com.capspay.dto.eor.OriginalCheckFMSDto;
import com.capspay.dto.eor.UploadBatchFMSDto;
import com.capspay.model.common.Country;
import com.capspay.model.common.DeductionClass;
import com.capspay.service.common.CommonService;

/**
 * common service implementation to pupulate the combos
 * 
 * @author kshahu
 * 
 */

@Service(value = "commonService")
@Transactional
public class CommonServiceImpl extends ConcurrencyControllServiceUtility implements CommonService {
	
	private static final Logger logger = LoggerFactory.getLogger(CommonServiceImpl.class);

	@Autowired
	CommonDao commonDao;

	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;

	@Override
	public List<CountryDto> getCountryList(String filterParam) {
		List<Country> countryList = commonDao.getCountryList(filterParam);
		List<CountryDto> countryDtoList = new ArrayList<CountryDto>();
		for (Country country : countryList) {
			CountryDto countryDto = new CountryDto();
			countryDto.setId(country.getId());
			countryDto.setIso(country.getIso());
			countryDto.setName(country.getName());
			countryDtoList.add(countryDto);
		}
		return countryDtoList;
	}

	@Override
	public List<StateDto> getStateList(Integer isEorGarnishment) {
		List<StateDto> stateList = commonDao.getStateList(isEorGarnishment);
		return stateList;
	}

	@Override
	public List<DeductionClassComboDto> getDeductionClassComboList(String filterParam) {
		List<DeductionClass> deductionClassList = commonDao.getDeductionClassComboList(filterParam);
		List<DeductionClassComboDto> deductionClassComboDtoList = new ArrayList<DeductionClassComboDto>();
		for (DeductionClass deductionClass : deductionClassList) {
			DeductionClassComboDto deductionClassComboDto = new DeductionClassComboDto();
			deductionClassComboDto.setDeductionClassId(deductionClass.getDeductionClassId());
			deductionClassComboDto.setSymmetryTaxId(deductionClass.getSymmetryTaxId());
			deductionClassComboDto.setDescription(deductionClass.getDescription());
			deductionClassComboDtoList.add(deductionClassComboDto);
		}
		return deductionClassComboDtoList;
	}

	@Override
	public List<EmployeeTypeComboDto> getEmployeeTypeComboList() throws Exception {
		logger.info("CommonServiceImpl -> getEmployeeTypeComboList");
		try {
			List<EmployeeTypeComboDto> employeeTypeComboList = this.commonDao.getEmployeeTypeComboList();
			return employeeTypeComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setCommonDao(CommonDao commonDao) {
		this.commonDao = commonDao;
	}

	public List<OriginalCheckFMSDto> getInvoiceGroupList() {
		
		return commonDao.getInvoiceGroupList();
		
				}
	public void updateFileReference(Long invoiceGrpId,String referenceId) {
		commonDao.updateFileReference(invoiceGrpId,referenceId);
	}
	
	public UploadBatchFMSDto getBatchFileMetaData(Long batch) {
		UploadBatchFMSDto uploadBatchFMSDto =commonDao.getBatchFileMetaData(batch);
		return uploadBatchFMSDto;
	}
	@Override
	public List<String> getFileFormatTypeList(String category) throws Exception {
		logger.info("CommonServiceImpl -> getFileFormatTypeList");
		try {
			List<String> fileTypeComboList = commonDao.getFileFormatTypeList(category);
			return fileTypeComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<InvoiceNumberSageExportDto> getInvoiceNumbersForSageExport() {
		return commonDao.getInvoiceNumbersForSageExport();
	}

	@Override
	public void updateInvoiceNumberTImestamp(Long invoiceId) throws Exception {
		Invoice inv = getEntityById(Invoice.class, invoiceId);
		inv.setSageExportedOn(DateUtil.getFullDate());
		inv.setIsDeleted(0);
		inv = preInvoiceAuditDao.saveOrUpdateInvoice(inv);
	}

}
