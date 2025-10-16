package com.capspay.service.common.impl;

import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dto.eor.EorEmployeeDto;
import com.capspay.dto.eor.InvoiceNumberSageExportDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.model.eor.TimecardMessage;
import com.capspay.model.gtn.Invoice;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Map;

import org.apache.commons.lang.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.combo.DeductionClassComboDto;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.CountryDto;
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

    @Autowired
    EorEmployeeService eorEmployeeService;

    @Autowired
    TimecardService timecardService;

    @Autowired
    TimecardMessageDao timecardMsgeDao;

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

    @Override
    public void mapImportTimeCardEmployee(HourTimecardDto hourTimecard){
        List<Map<String, Object>> result = new ArrayList<Map<String, Object>>();
        String firstName = CommonUtil.nullCheck(hourTimecard.getFirstName()),lastName = CommonUtil.nullCheck(hourTimecard.getLastName()),sscn = CommonUtil.nullCheck(hourTimecard.getSsn()),taxId=hourTimecard.getTaxId(),last4Ssn = "";
        Integer alternateEmployeeId = hourTimecard.getClientEmployeeAlternateID(), eorId = hourTimecard.getEorId(), projEmpId = hourTimecard.getProjectEmployeeId(),clEmpId = hourTimecard.getClientEmployeeId(), updatedUserId = hourTimecard.getUpdateUser(), clntId = hourTimecard.getClientId();
        Long batchId =hourTimecard.getBatchId(),timecardHeaderId = hourTimecard.getTimecardHeaderId();
        if(sscn.length()>3)
        { last4Ssn = sscn.substring(sscn.length()-4);}
        // default message
        TimecardMessage tmsg = new TimecardMessage();
        tmsg.setBatchId(batchId);
        tmsg.setProcessType("EmployeeMapping");
        tmsg.setTimecardHeaderId(timecardHeaderId);
        tmsg.setUpdateUser(updatedUserId);
        tmsg.setSSN(sscn);
        tmsg.setCreatedOn(new Date());
        tmsg.setIsDeleted(0);
        try{
            List<EorEmployeeDto> eorMappingEmpList = this.eorEmployeeService.getEorEmployeeMatchList(firstName, lastName, sscn, eorId, alternateEmployeeId,taxId);

            if (eorMappingEmpList.size() == 1) {
                String resp = timecardService.matchEorEmployeeToTimecard(eorId,batchId ,timecardHeaderId, projEmpId,clEmpId , eorMappingEmpList.get(0).getEorEmployeeId(), updatedUserId,clntId);
                if (!"SUCCESS".equalsIgnoreCase(resp)) {
                    tmsg.setSeverity("E");
                    tmsg.setComputeMessage("The EOR Excel:<<" + lastName + ", " + firstName + ">>  Unable to map the employee");
                }
                else{
                    hourTimecard.setEorEmployeeId(eorMappingEmpList.get(0).getEorEmployeeId());
                    this.timecardMsgeDao.removeErrorMessage(timecardHeaderId);
                }
            } else if (eorMappingEmpList.size() > 1) {
                String ssnStr = eorMappingEmpList.get(0).getSsn();
                String empType = eorMappingEmpList.get(0).getEmployeeType();
                for (EorEmployeeDto eem : eorMappingEmpList) {
                    if (eem != null) {
                        if (!ssnStr.equals(eem.getSsn())) {
                            tmsg.setSeverity("E");
                            tmsg.setComputeMessage("There are multiple EOR’s for the Excel:<<" + lastName + ", " + firstName + ">> Record");
                        } else if (!empType.equals(eem.getEmployeeType())) {
                            Integer eorEmpId = this.eorEmployeeService.getLatestEorEmployeeIdByPaySheet(eorId,ssnStr);
                            if(CommonUtil.nullCheck(eorEmpId)==0){
                                tmsg.setSeverity("E");
                                tmsg.setComputeMessage("The EOR Excel:<<" + lastName + ", " + firstName + ">> is assigned to multiple Employee Type’s, Please select the appropriate value");
                                break;
                            }
                            if((eorMappingEmpList.get(0).getEorEmployeeId()+"").equals(CommonUtil.nullCheck(eorEmpId+""))
                                    || (eorMappingEmpList.get(1).getEorEmployeeId()+"").equals(CommonUtil.nullCheck(eorEmpId+""))){
                                String resp = timecardService.matchEorEmployeeToTimecard(eorId, batchId, timecardHeaderId, projEmpId,clEmpId, eorEmpId,updatedUserId, clntId);
                                if (!"SUCCESS".equalsIgnoreCase(resp)) {
                                    tmsg.setSeverity("E");
                                    tmsg.setComputeMessage("The EOR Excel:<<" + lastName + ", " + firstName + ">>  Unable to map the employee");
                                    break;
                                }
                                else{
                                    hourTimecard.setEorEmployeeId(eorEmpId);
                                    this.timecardMsgeDao.removeErrorMessage(timecardHeaderId);
                                    tmsg.setSeverity("W");
                                    tmsg.setComputeMessage("The EOR Excel:<< "+ lastName + ", " + firstName + ">> is assigned to multiple Employee Type’s, please confirm the Employee Type");
                                    break;
                                }
                            }
                        }
                    }
                }
            }
            else if(eorMappingEmpList.size()  == 0){
                tmsg.setSeverity("E");
                tmsg.setComputeMessage("Employee record not available with <<"+ lastName + ", " + firstName + ", " + last4Ssn+">>");
            }
            if(!"".equals(CommonUtil.nullCheck(tmsg.getComputeMessage()))) {
                this.timecardMsgeDao.saveTimecardMessage(tmsg);
            }
        }catch(Exception e){
            commonDao.saveAPILog("saveImportTimecardEmpMapping", "Exception", ExceptionUtils.getStackTrace(e), hourTimecard.getUpdateUser() == null ? "" : hourTimecard.getUpdateUser() + "");
        }

    }
}
