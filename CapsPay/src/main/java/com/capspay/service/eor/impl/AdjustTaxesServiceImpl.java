package com.capspay.service.eor.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.AdjustTaxesDao;
import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.EorNetRecoupDto;
import com.capspay.dto.eor.EorTaxDto;
import com.capspay.dto.eor.PaySheetDto;
import com.capspay.model.eor.EorTax;
import com.capspay.service.eor.AdjustTaxesService;

@Service(value = "adjustTaxesService")
@Transactional
public class AdjustTaxesServiceImpl implements AdjustTaxesService {

    private static final Logger logger = LoggerFactory.getLogger(AdjustBillingServiceImpl.class);

    @Autowired
    AdjustTaxesDao adjustTaxesDao;

    @Override
    public List<AdjustBillingEmployeeComboDto> getAdjustEorEmployeeList(Long invoiceGroupId) throws Exception {
	logger.info("AdjustBillingServiceImpl -> getAdjustEorEmployeeList");
	List<AdjustBillingEmployeeComboDto> eorTaxEmployeeList = new ArrayList<AdjustBillingEmployeeComboDto>();
	try {
	    eorTaxEmployeeList = this.adjustTaxesDao.getAdjustEorEmployeeList(invoiceGroupId);
	    return eorTaxEmployeeList;
	} catch (Exception e) {
	    e.printStackTrace();
	    throw e;
	}
    }

    @Override
    public List<EorTaxDto> getAdjustEorTaxList(Long invoiceGroupId, Long eorEmployeeId) throws Exception {
	logger.info("AdjustBillingServiceImpl -> getAdjustBillingList");
	List<EorTaxDto> eorTaxResultList = new ArrayList<EorTaxDto>();
	try {
	    eorTaxResultList = this.adjustTaxesDao.getAdjustEorTaxList(invoiceGroupId, eorEmployeeId);
	    return eorTaxResultList;
	} catch (Exception e) {
	    e.printStackTrace();
	    throw e;
	}
    }

    @Override
    public List<EorTaxDto> updateEorTaxes(List<EorTaxDto> eorTaxList) throws Exception {
	logger.info("AdjustBillingServiceImpl -> updateEorTaxes");

	BigDecimal deltaAmount = BigDecimal.ZERO;
	BigDecimal netAmount = BigDecimal.ZERO;
	BigDecimal deltaRecoup = BigDecimal.ZERO;
	BigDecimal recoupAmount = BigDecimal.ZERO;
	BigDecimal startingRecoupAmount = BigDecimal.ZERO;

	try {
	    EorTax eorTax = new EorTax();
	    List<EorTaxDto> eorTaxResultList = new ArrayList<EorTaxDto>();
	    EorTaxDto eorTaxResultDto = new EorTaxDto();
	    PaySheetDto paySheetDto = new PaySheetDto();
	    EorNetRecoupDto eorNetRecoupDto = new EorNetRecoupDto();
	    if (eorTaxList != null && !eorTaxList.isEmpty()) {
		for (EorTaxDto eorTaxDto : eorTaxList) {
		    if (eorTaxDto.getPaySheetId() != null && eorTaxDto.getPaySheetId() > 0) {
			paySheetDto = this.adjustTaxesDao.getPaysheetDetailsById(eorTaxDto.getPaySheetId());

			if (paySheetDto != null) {
			    eorNetRecoupDto = this.adjustTaxesDao.getEorNetRecoupDetails(paySheetDto.getInvoiceGroupId(), paySheetDto.getPaySheetId());
			    // paySheetNetRecoup.getNetAmount().compareTo(paySheet.getNetAmount())
			    // != 0
			    if (eorNetRecoupDto != null && eorNetRecoupDto.getNetAmount().compareTo(paySheetDto.getNetAmount()) == 0) {
				// check these
				netAmount = paySheetDto.getNetAmount().add(BigDecimal.ZERO);
				recoupAmount = eorNetRecoupDto.getRecoupAmount().add(BigDecimal.ZERO);
				startingRecoupAmount = eorNetRecoupDto.getRecoupAmount().add(BigDecimal.ZERO);
			    }
			}
		    }

		    BeanUtils.copyProperties(eorTaxDto, eorTax);
		    eorTax = adjustTaxesDao.updateEorTaxes(eorTax);
		    BeanUtils.copyProperties(eorTax, eorTaxResultDto);
		    eorTaxResultList.add(eorTaxResultDto);
		}
	    }
	    return eorTaxResultList;
	} catch (BeansException e) {
	    e.printStackTrace();
	    throw e;
	}
    }

    public void setAdjustTaxesDao(AdjustTaxesDao adjustTaxesDao) {
        this.adjustTaxesDao = adjustTaxesDao;
    }

    
}
