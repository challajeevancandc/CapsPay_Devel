package com.capspay.service.gtn.impl;

import static com.capspay.utils.GtnConstants.DEFAULT_LOC_CODE;
import static com.capspay.utils.GtnConstants.STR_FICA;
import static com.capspay.utils.GtnConstants.STR_MEDI;
import static com.capspay.utils.GtnConstants.STR_ZERO;
import static com.capspay.utils.GtnConstants.TAX_CODE_FICA;
import static com.capspay.utils.GtnConstants.TAX_CODE_FIT;
import static com.capspay.utils.GtnConstants.TAX_CODE_FUTA;
import static com.capspay.utils.GtnConstants.TAX_CODE_MEDICARE;
import static com.capspay.utils.GtnConstants.TAX_CODE_SIT;
import static com.capspay.utils.GtnConstants.PAY_TYPE_REG;
import static com.capspay.utils.GtnConstants.PAY_TYPE_SUP;
import static com.capspay.utils.GtnConstants.PERCENTAGE_CALCULATION;

import java.math.BigDecimal;
import java.util.*;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.dto.gtn.*;
import com.capspay.model.gtn.HomePlanContractPaidEmployees;
import com.capspay.service.invoicegroup.InvoiceGroupService;
import com.capspay.utils.*;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.gtn.CheckPrintDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dao.gtn.InvoiceMessageDao;
import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dto.eor.EorEmployeePermanentAddressDto;
import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.dto.reports.ReportAuditDto;
import com.capspay.dto.reports.SubmitReportAuditDto;
import com.capspay.dto.setup.InvoiceDataVO;
import com.capspay.dto.timecard.DeductionDto;
import com.capspay.model.batch.TaxOverride;
import com.capspay.model.eor.BillingTax;
import com.capspay.model.eor.EorTax;
import com.capspay.model.gtn.GtnInvoiceLog;
import com.capspay.model.gtn.InvoiceMessage;
import com.capspay.model.projects.PayrollInput;
import com.capspay.model.reports.ReportAudit;
import com.capspay.model.reports.SubmitReportAudit;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.symmetry.SymmetryAddressVerificationService;
import com.capspay.service.symmetry.impl.AddressVerificationData;
import com.symmetry.ste.FederalFilingStatus;
import com.capspay.dao.common.CommonDao;
import com.capspay.model.gtn.HomePlanContractPaidEmployees;

@Transactional(readOnly = true, propagation = Propagation.REQUIRED)
@Service class GtnCalculationServiceImpl extends ConcurrencyControllServiceUtility implements GtnCalculationService {
	
	private static final Logger logger = LoggerFactory.getLogger(GtnCalculationServiceImpl.class);
	
	@Autowired
	GtnCalculationDao gtnCalculationDao;
	
	@Autowired
	InvoiceMessageDao invoiceMessageDao;
	
	@Autowired
	SymmetryAddressVerificationService addressVerificationService;
	
	@Autowired
	EorEmployeeDao eorEmployeeDao;
	
	@Autowired
	InvoiceDao invoiceDao;
	
	@Autowired
	SubmitReportDao submitReportDao;
	
	@Autowired
	CheckPrintDao checkPrintingDao;
	
	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;
	
	@Autowired
	CommonDao commonDao;

	@Autowired
	HourTimecardDao hourTimecardDao;

	@Autowired
	InvoiceGroupService invoiceGroupService;
	
	@Override
	public GtnBatchInfoDto getBatchInfo(Long batchId) {
		logger.info("GtnCalculationServiceImpl -> getBatchInfo");
		return gtnCalculationDao.getBatchInfo(batchId);
	}
	
	@Override
	public GtnBatchInfoDto getBatchInfoByBatchIds(List<Long> batchIds) {
		logger.info("GtnCalculationServiceImpl -> getBatchInfo");
		return gtnCalculationDao.getBatchInfoByBatchIds(batchIds);
	}
	
	@Override
	public List<TaxableGrossDto> getTaxableGrossList(final Long invoiceGroupId, final String type) {
		logger.info("GtnCalculationServiceImpl -> getTaxableGrossList");
		return gtnCalculationDao.getTaxableGrossList(invoiceGroupId, type);
	}
	
	@Override
	public void loadEmployeeAddress(GtnGrossData gtnData, final Integer eorEmployeeId, final String effectiveDate) throws Exception {
		logger.info("loadEmployeeAddress - Started");
		String originalPayDate = effectiveDate;
		
		// During adjustment implementation, get original batch pay date
		if (gtnData.getIsAdjustOrigGeocode() == 1) {
			//Loading Employee Address rows based on Original Pay Date
			originalPayDate = gtnData.getOrigW4PayDate();
			
		} else {
			//Loading Employee Address rows based on current Pay Date
			originalPayDate = gtnData.getPayDate();
			gtnData.setOrigAddressPayDate(originalPayDate);
		}
		
		gtnData.setResStateCode("99");
		gtnData.setResState("XX");
		gtnData.setResLocationCode("99-999-999999"); 
		gtnData.setEorEmployeeAddressMailingId(null);
		gtnData.setEorEmployeeAddressResidentId(null);
		
		List<GtnAddressDto> addressList = gtnCalculationDao.getEmployeeAddress(eorEmployeeId, originalPayDate);
		
		if ((addressList == null || addressList.isEmpty()) && !originalPayDate.equals(gtnData.getPayDate())) {
			// try to get current address  by pay dates
			addressList = gtnCalculationDao.getEmployeeAddress(eorEmployeeId, gtnData.getPayDate());
		}
		
		boolean permanentAddressFound = false;
		boolean mailingAddressFound = false;
		GtnAddressDto addressDto = null;
		if (addressList != null && !addressList.isEmpty()) {
			
			for (int i = 0; i < addressList.size(); i++) {
				addressDto = addressList.get(i);
				if (addressDto.getAddressType().equalsIgnoreCase("P") && !permanentAddressFound) {
					gtnData.setResAddress1(addressDto.getAddress1());
					gtnData.setResCity(addressDto.getCity());
					gtnData.setResState(addressDto.getState());
					gtnData.setResCountry(addressDto.getCountry());
					gtnData.setResLocationCode(addressDto.getAddressGeocode());
					gtnData.setResMunicipalityCode(addressDto.getAddressMunicipalitycode());
					gtnData.setResSchoolDistrictCode(addressDto.getAddressSchoolDistrictcode());
					gtnData.setResTransitDistrictCode(addressDto.getAddressTransitDistrictcode());
					gtnData.setResZip(addressDto.getZip());
					
					permanentAddressFound = true;
					
					if (addressDto.getCountry().equals("US")) {
						//checkEmployeeAddressSpecialSTECodes
						boolean employeeAddressUpdateRequired = false;
						
						if (gtnData.getResLocationCode() != null && !gtnData.getResLocationCode().equals(ApplicationConstants.EMPTY_SPACE) && !gtnData.getResLocationCode().equals(DEFAULT_LOC_CODE)) {
							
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
						
						if (employeeAddressUpdateRequired) {
							// TODO :  verify Code
							AddressVerificationData avd = new AddressVerificationData();
							
							EorEmployeePermanentAddressDto employeePermanentAddressDto = new EorEmployeePermanentAddressDto();
							AddressVerificationData address = new AddressVerificationData();
							avd.setOriginalAddress1(gtnData.getResAddress1());
							avd.setOriginalCity(gtnData.getResCity());
							avd.setOriginalState(gtnData.getResState());
							avd.setOriginalZip(gtnData.getResZip());
							avd.setCountry("US");
							
							address = addressVerificationService.geoCodeAddressNew(avd);
							
							if (avd.getAddressPrecision() > 5) {
								
								gtnData.setResLocationCode(employeePermanentAddressDto.getpAddressGeocode());
								
								employeePermanentAddressDto.setpAddressLine1(address.getOriginalAddress1());
								employeePermanentAddressDto.setpCity(address.getOriginalCity());
								employeePermanentAddressDto.setpState(address.getOriginalState());
								employeePermanentAddressDto.setpZip(address.getOriginalZip());
								employeePermanentAddressDto.setpAddressGeocode(address.getAddressGeocode());
								employeePermanentAddressDto.setpMunicipalityCode(address.getMunicipalityCode());
								employeePermanentAddressDto.setpSchoolDistrictCode(address.getSchoolDistrictCode());
								employeePermanentAddressDto.setpTransitDistrictCode(address.getTransitDistrictCode());
								employeePermanentAddressDto.setpUpdateUser(gtnData.getUpdateUser());
								
								gtnCalculationDao.updateEorEmployeePermanentAddress(employeePermanentAddressDto);
							}
						}
						
						//END - checkEmployeeAddressSpecialSTECodes
						
						if (gtnData.getResLocationCode() != null && gtnData.getResLocationCode().length() > 2) {
							gtnData.setResStateCode(addressDto.getAddressGeocode().substring(0,2));
						} else {
							gtnData.setResStateCode(ApplicationConstants.EMPTY_STRING);
						}
					} 
				} else if (addressDto.getAddressType().equalsIgnoreCase("M") && !mailingAddressFound) {
					mailingAddressFound = true;
					gtnData.setEorEmployeeAddressMailingId(addressDto.getEorEmployeeAddressId());
				}
			}
			
			if (gtnData.getResStateCode().equals(ApplicationConstants.EMPTY_SPACE) || gtnData.getResState().equals("XX")) {
				
				if (addressDto != null && !addressDto.getCountry().equals("US") && !gtnData.getEmployeeType().equalsIgnoreCase("CORP")) {
					saveInvoiceMessage(gtnData.getInvoiceGroupId(), "GTN-EORTAX", ApplicationConstants.ERROR,  gtnData.getUpdateUser(), "Employee - " + gtnData.getSsn() + " - " + gtnData.getLastName() + ApplicationConstants.STR_COMMA_SPACE + gtnData.getFirstName() + " - Non Corp Employees must have a valid US Address ");
				} 
				
				if (gtnData.getResLocationCode().equals(DEFAULT_LOC_CODE)) {
					saveInvoiceMessage(gtnData.getInvoiceGroupId(), "GTN-EORTAX", ApplicationConstants.ERROR, gtnData.getUpdateUser(), "Employee - " + gtnData.getSsn() + " - " + gtnData.getLastName() + ApplicationConstants.STR_COMMA_SPACE + gtnData.getFirstName() + " - Invalid Resident Location ");
				}
			}
		} else {
			saveInvoiceMessage(gtnData.getInvoiceGroupId(), "GTN-EORTAX", ApplicationConstants.ERROR, gtnData.getUpdateUser(), "No address found for eor employee Id " + eorEmployeeId+ " SSN : " + gtnData.getSsn().replace(gtnData.getSsn().substring(0,5), "XXX-XX-")+ " - " + gtnData.getLastName() + ApplicationConstants.STR_COMMA_SPACE + gtnData.getFirstName());
			throw new Exception("No address found for eor employee Id " + eorEmployeeId);
		}
		logger.info("loadEmployeeAddress Completed");
	}
	
	@Override
	public void loadEorEmployeeYtdGross(GtnGrossData gtnData, List<GtnYtdTaxGrossDto> empYtdGrossList) {
		//logger.info("loadEorEmployeeYtdGross Started");
		if (empYtdGrossList != null && !empYtdGrossList.isEmpty()) {
			for (GtnYtdTaxGrossDto empYtdGross : empYtdGrossList) {
				if (!(empYtdGross.getIsSupplemental() == 1 && !empYtdGross.getTaxType().equals(TAX_CODE_FIT) && !empYtdGross.getTaxType().contains(TAX_CODE_SIT))) {
					GtnServiceHelper.addYtdGrossForEmployee(gtnData, empYtdGross);
				}
			}
		}
		//logger.info("loadEorEmployeeYtdGross Completed");
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> loadEmployeesYtdGross(GtnGrossData gtnData, boolean isAdjustment) {
		logger.info("loadEorEmployeesYtdGross Started");
		List<GtnYtdTaxGrossDto> ytdGrossList = null;
		if (isAdjustment) {
			ytdGrossList = gtnCalculationDao.getEorEmployeeYtdForAdjustmentList(gtnData.getEorId(), gtnData.getInvoiceGroupId(), gtnData.getEorEmployeeId(), gtnData.getPayDate());
		} else {
			ytdGrossList = gtnCalculationDao.getEorEmployeeYtdList(gtnData.getEorId(), gtnData.getInvoiceGroupId(), gtnData.getEorEmployeeId(), gtnData.getPayDate());
		}
		
		logger.info("loadEorEmployeesYtdGross Completed");
		return ytdGrossList;
		
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> loadEmployeesQtdGross(GtnGrossData gtnData) {
		logger.info("loadEorEmployeeQtdGross Started");
		List<GtnYtdTaxGrossDto> qtdGrossList = gtnCalculationDao.getEorEmployeeQtdList(gtnData.getEorId(), gtnData.getInvoiceGroupId(), gtnData.getEorEmployeeId(), gtnData.getPayDate());
		logger.info("loadEorEmployeeQtdGross Completed");
		return qtdGrossList;
	}
	
	@Override
	public void loadEorEmployeeQtdGross(GtnGrossData gtnData, List<GtnYtdTaxGrossDto> qtdGrossList){
		if (qtdGrossList != null && !qtdGrossList.isEmpty()) {
			addQtdGrossForEmployee(gtnData, qtdGrossList);
		}	
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> loadEmployeesMtdGross(GtnGrossData gtnData) {
		logger.info("loadEorEmployeeMtdGross Started");
		List<GtnYtdTaxGrossDto> mtdGrossList = gtnCalculationDao.getEorEmployeeMtdList(gtnData.getEorId(), gtnData.getInvoiceGroupId(), gtnData.getEorEmployeeId(), gtnData.getPayDate());
		logger.info("loadEorEmployeeMtdGross Completed");
		return mtdGrossList;
	}
	
	@Override
	public void loadEorEmployeeMtdGross(GtnGrossData gtnData, List<GtnYtdTaxGrossDto> empMtdGrossList) {
		if (empMtdGrossList != null && empMtdGrossList.isEmpty()) {
			addMtdGrossForEmployee(gtnData, empMtdGrossList);
		}
	}
	
	@Override
	public void loadEorEmployeeCurrentPeriodList(GtnGrossData gtnData) {
		List<GtnYtdTaxGrossDto> currentPeriodGrossList = gtnCalculationDao.getEorEmployeeCurrentPeriodList(gtnData.getEorId(), gtnData.getInvoiceGroupId(), gtnData.getEorEmployeeId(), gtnData.getPayDate(), gtnData.getPayFrequncey(), gtnData.getWorkPeriod());
		
		if (currentPeriodGrossList != null && !currentPeriodGrossList.isEmpty()) {
			for (GtnYtdTaxGrossDto currentPeriodGross : currentPeriodGrossList) {
				if (currentPeriodGross.getTaxType() != null && currentPeriodGross.getTaxType().length() >= 2 
						&& !(currentPeriodGross.getIsSupplemental() == 1 && !currentPeriodGross.getTaxType().equals(TAX_CODE_FIT)
						&& !currentPeriodGross.getTaxType().contains(TAX_CODE_SIT))) {
					
					addCurrentPeriodGrossForEmployee(gtnData, currentPeriodGross);
					
				}
			}
		}
	}
	
	@Override
	public void loadStateW4Info(GtnGrossData gtnData, final String stateCode, final String state, List<GtnStateW4Dto> empStateW4List) throws Exception {
		logger.info("loadStateW4Info - Started");
		int year = 0;
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		if (stateHasSwt(stateCode)) {
			List<GtnStateW4Dto> stateW4List = empStateW4List;
			
			if (gtnData.getIsAdjustOrigFedStateW4() == 1 && StringUtils.isNotBlank(gtnData.getOrigW4PayDate())) {
				//stateW4List = gtnCalculationDao.getStateW4Info(gtnData.getEorEmployeeId(), state, gtnData.getOrigW4PayDate());
				year = DateUtil.getYear(gtnData.getOrigW4PayDate());
			} else {
				//stateW4List = gtnCalculationDao.getStateW4Info(gtnData.getEorEmployeeId(), state, gtnData.getPayDate());
				year = DateUtil.getYear(gtnData.getPayDate());
			}
			//Add 2020_W4 param with default value FALSE for ND state when Pay date is 2019
			if (!stateW4List.isEmpty() && state.equals("ND") && year >= 2020) {
				boolean nd2020W4 = true;
				for (GtnStateW4Dto stateW4Dto : stateW4List) {
					if (stateW4Dto.getInternalParmName().equalsIgnoreCase("2020_W4")) {
						nd2020W4 = false;
						break;
					}
				}
				if ((stateW4List.get(0).getW4Source().equals("EOR FEDERAL") || stateW4List.get(0).getW4Source().equals("EOR STATE")) && nd2020W4) {
					GtnStateW4Dto ndStateW4Dto = new GtnStateW4Dto();
					ndStateW4Dto.setState("ND");
					ndStateW4Dto.setStateNum("38");
					ndStateW4Dto.setInternalParmName("2020_W4");
					ndStateW4Dto.setParmValue("FALSE");
					ndStateW4Dto.setStateW4EffectiveDate("2020-01-01 00:00:00.000");
					if (stateW4List.get(0).getW4Source().equals("EOR FEDERAL") && nd2020W4) {
						ndStateW4Dto.setW4Source("EOR FEDERAL");
					} else {
						ndStateW4Dto.setW4Source("EOR STATE");
					}
					stateW4List.add(ndStateW4Dto);
				}
			}
			
			//setting total exempts for Detroit Local Tax, Michigan
			if (!stateW4List.isEmpty() && state.equals("MI")) {
				boolean isDetroitCity = false;
				for (GtnStateW4Dto stateW4Dto : stateW4List) {
					if (stateW4Dto.getInternalParmName().equalsIgnoreCase("PREDOMINANT_CITY") && stateW4Dto.getParmValue().equalsIgnoreCase("1617959")) {
						isDetroitCity = true;
					}
				}
				if (isDetroitCity) {
					int totalExempt = gtnCalculationDao.getTotalExemptFromStateW4(gtnData.getEorEmployeeId(), state, gtnData.getPayDate());
					gtnData.setTotalExemptForDetroit(totalExempt);
				}
			}	
			
			for (GtnStateW4Dto gtnStateW4Dto : stateW4List) {
				if (("EXEMPT".equalsIgnoreCase(gtnStateW4Dto.getInternalParmName())
						|| "NONRESCERTIFICATE".equalsIgnoreCase(gtnStateW4Dto.getInternalParmName()))
						&& "TRUE".equalsIgnoreCase(gtnStateW4Dto.getParmValue())) {
					if ("NONRESCERTIFICATE".equalsIgnoreCase(gtnStateW4Dto.getInternalParmName())
							&& "TRUE".equalsIgnoreCase(gtnStateW4Dto.getParmValue())) {
				commonDao.saveAPILog(methodName," NONRESCERTIFICATE CA state exempt"," Parmname  ,"+gtnStateW4Dto.getInternalParmName()+" Parmvalue ,"+gtnStateW4Dto.getParmValue()+" Invoice Group Id "+gtnData.getInvoiceGroupId()+"",gtnData.getUpdateUser()+"");				
						gtnData.getStateNonResCertificate().put(gtnStateW4Dto.getStateNum(), true);
					}
				// gtnData.getExemptW4Swt().put(gtnStateW4Dto.getStateNum(), true);
					if("NY".equalsIgnoreCase(gtnStateW4Dto.getState()) && "EOR STATE".equalsIgnoreCase(gtnStateW4Dto.getW4Source())) {
						commonDao.saveAPILog(methodName," if NY state exempt"," Parmname  ,"+gtnStateW4Dto.getInternalParmName()+" Parmvalue ,"+gtnStateW4Dto.getParmValue()+" Invoice Group Id "+gtnData.getInvoiceGroupId()+"",gtnData.getUpdateUser()+"");
						gtnData.getExemptW4Swt().put(gtnStateW4Dto.getStateNum(), true);
						}
					if("CA".equalsIgnoreCase(gtnStateW4Dto.getState()) && "EOR STATE".equalsIgnoreCase(gtnStateW4Dto.getW4Source())) {
					commonDao.saveAPILog(methodName," if CA state exempt"," Parmname  ,"+gtnStateW4Dto.getInternalParmName()+" Parmvalue ,"+gtnStateW4Dto.getParmValue()+" Invoice Group Id "+gtnData.getInvoiceGroupId()+"",gtnData.getUpdateUser()+"");		
	                      gtnData.getExemptW4Swt().put(gtnStateW4Dto.getStateNum(), true);
				    	 }else if(!("CA".equalsIgnoreCase(gtnStateW4Dto.getState()))&&!("NY".equalsIgnoreCase(gtnStateW4Dto.getState()))){
				    commonDao.saveAPILog(methodName," else if CA or NY state exempt"," Parmname  ,"+gtnStateW4Dto.getInternalParmName()+" Parmvalue ,"+gtnStateW4Dto.getParmValue()+" Invoice Group Id "+gtnData.getInvoiceGroupId()+"",gtnData.getUpdateUser()+"");		 
				    	  gtnData.getExemptW4Swt().put(gtnStateW4Dto.getStateNum(), true);
				    	    }
				} else if ("LOCALEX".equalsIgnoreCase(gtnStateW4Dto.getInternalParmName())
						&& "TRUE".equalsIgnoreCase(gtnStateW4Dto.getParmValue())) {
					commonDao.saveAPILog(methodName," getExemptW4Local CA state exempt"," Parmname  ,"+gtnStateW4Dto.getInternalParmName()+" Parmvalue ,"+gtnStateW4Dto.getParmValue()+" Invoice Group Id "+gtnData.getInvoiceGroupId()+"",gtnData.getUpdateUser()+"");
					gtnData.getExemptW4Local().put(gtnStateW4Dto.getStateNum(), true);
				} else if ("LOCALEXER".equalsIgnoreCase(gtnStateW4Dto.getInternalParmName())
						&& "TRUE".equalsIgnoreCase(gtnStateW4Dto.getParmValue())) {
					commonDao.saveAPILog(methodName," LOCALEXER getInternal Parmname"," Parmname  ,"+gtnStateW4Dto.getInternalParmName()+" Parmvalue ,"+gtnStateW4Dto.getParmValue()+" Invoice Group Id "+gtnData.getInvoiceGroupId()+"",gtnData.getUpdateUser()+"");	
					gtnData.getExemptW4LocalEr().put(gtnStateW4Dto.getStateNum(), true);
				} else if ("ADDITIONALWITHHOLDING".equalsIgnoreCase(gtnStateW4Dto.getInternalParmName())
						&&  BigDecimal.ZERO.compareTo(getBigDecimalValue(gtnStateW4Dto.getParmValue())) != 0) {
					commonDao.saveAPILog(methodName," ADDITIONALWITHHOLDING"," Parmname  ,"+gtnStateW4Dto.getInternalParmName()+" Parmvalue ,"+gtnStateW4Dto.getParmValue()+" Invoice Group Id "+gtnData.getInvoiceGroupId()+"",gtnData.getUpdateUser()+"");		
					gtnData.getAdditionalSwtWh().put(gtnStateW4Dto.getStateNum(), new BigDecimal(gtnStateW4Dto.getParmValue()));
				}
			}
			gtnData.getStateW4InfoList().put(stateCode, stateW4List);
		}
		logger.info("loadStateW4Info - Completed");
	}
	
	@Override
	public boolean loadEmployeeInfo(GtnGrossData gtnData,List<GtnFederalWhCertificateDto> certificateList, boolean isBilling, List<GtnStateW4Dto> empStateW4List) throws Exception {
		logger.info("loadEmployeeInfo - Started");
		
		if (gtnData.getIsAdjustOrigFedStateW4() == 1) {
			
			if (gtnData.getOrigW4PayDate().compareTo(ApplicationConstants.EMPTY_SPACE) <= 0) {
				String originalPayDate = gtnCalculationDao.getOriginalPayDate(gtnData.getInvoiceGroupId());
				gtnData.setEffectiveDate(originalPayDate);
			}
		} 
		String effectiveAddressDate = StringUtils.isNotBlank(gtnData.getOrigAddressPayDate()) ? gtnData.getOrigAddressPayDate() : gtnData.getPayDate();
		//certificateList = gtnCalculationDao.getFedW4Info(gtnData.getEorEmployeeId(), gtnData.getPayDate(), gtnData.getInvoiceGroupId(), effectiveAddressDate);
		
		if (certificateList != null && !certificateList.isEmpty()) {
			
			for (GtnFederalWhCertificateDto federalWhCertificateDto : certificateList) {
				
				gtnData.setEorEmployeeW4FedId(federalWhCertificateDto.getEorEmployeeW4FedId());
				gtnData.setIsExemptW4Fwt(federalWhCertificateDto.getIsFwtExempt());
				gtnData.setIsExemptW4FwtExpired(federalWhCertificateDto.getIsFwtExemptExpired());
				
				//gtnData.setExemptW4FwtExpiry(federalWhCertificateDto.getExemptExpiry());
				gtnData.setIsRoundFwt(0);
				
				gtnData.setFilingStatus(gtnData.getIsSymmetryNra() == 1 ? FederalFilingStatus.NONRESIDENT_ALIEN : FederalFilingStatus.matchEnumVal(federalWhCertificateDto.getFilingStatus()));
				
				gtnData.setNumberExemptions(federalWhCertificateDto.getNumOfAllowances());
				gtnData.setAdditionalWh(federalWhCertificateDto.getAdditionalWh());
				gtnData.setSutaStateCode(GtnConstants.STR_ZERO);
				gtnData.setIsSuiResState(federalWhCertificateDto.getIsSuiResState());
				gtnData.setIsSpecifySuiState(federalWhCertificateDto.getIsSpecifySuiState());
				gtnData.setIsCurrentW4Federal(federalWhCertificateDto.getIsCurrentW4Federal());
				
				if (gtnData.getIsExemptW4FwtExpired() == 1 && !isBilling) {
					saveInvoiceMessage(gtnData.getInvoiceGroupId(), "LoadEmp", ApplicationConstants.WARNING, gtnData.getUpdateUser(), "Employee - " + gtnData.getSsn() + " - " + gtnData.getLastName() + ", " + gtnData.getFirstName() + " - Federal W4 Exempt Status has expired - taxing @ Single / 0");
					gtnData.setFilingStatus(FederalFilingStatus.SINGLE);
					gtnData.setNumberExemptions(0);
					gtnData.setIsExemptW4Fwt(0);
				} 
				
				if (gtnData.getIsSpecifySuiState() == 1) {
					//Override with Specified State
					gtnData.setSutaStateCode(federalWhCertificateDto.getSuiState()); 
				} else if (gtnData.getIsForceSuiOnRes() == 1 || gtnData.getIsSuiResState() == 1) {
					//Overriding with Resident State
					gtnData.setSutaStateCode(federalWhCertificateDto.getResState());
				}
			}
		} else {
			// No Federal W-4, set defaults
			gtnData.setEorEmployeeW4FedId(null);
			gtnData.setIsExemptFwt(0);
			gtnData.setIsExemptW4FwtExpired(0);
			gtnData.setIsRoundFwt(0);
			gtnData.setFilingStatus(FederalFilingStatus.SINGLE);					
			gtnData.setNumberExemptions(0);
			gtnData.setAdditionalWh(BigDecimal.ZERO);
			gtnData.setSutaStateCode(GtnConstants.STR_ZERO);
			gtnData.setIsSuiResState(0);
			gtnData.setIsSpecifySuiState(0);
			gtnData.setIsCurrentW4Federal(0);
		}
		
		//get Current 2020 w4 federal data
		if (gtnData.getIsCurrentW4Federal() == 1) {
			List<GtnStateW4Dto> currentFedW4List = null;
			logger.info("loadCurrentFederalW4Info - Started");
			currentFedW4List = gtnCalculationDao.getCurrentFedW4Info(gtnData.getEorEmployeeId(), gtnData.getPayDate());
			gtnData.getStateW4InfoList().put("00", currentFedW4List);
			logger.info("loadCurrentFederalW4Info - Completed");
		}
		loadStateW4Info(gtnData, gtnData.getResLocationCode().substring(0, 2), gtnData.getResState(), empStateW4List); // can be moved out of loop
		logger.info("loadEmployeeInfo - Completed");
		return true;
	}
	
	private void addQtdGrossForEmployee(GtnGrossData gtnData, List<GtnYtdTaxGrossDto> qtdGrossList) {
		for (GtnYtdTaxGrossDto qtdGross : qtdGrossList) {
			GtnGrossYtdData  grossQtdData = new  GtnGrossYtdData();
			grossQtdData.setTaxable(qtdGross.getTaxable());
			grossQtdData.setCalculatedOn(qtdGross.getCalculatedOn());
			grossQtdData.setTaxes(qtdGross.getAmount());
			grossQtdData.setTaxCode(qtdGross.getTaxType());
			
			gtnData.getQtdStateTaxGross().put(qtdGross.getTaxType(), grossQtdData);
		}
	}
	
	private void addMtdGrossForEmployee(GtnGrossData gtnData, List<GtnYtdTaxGrossDto> mtdGrossList) {
		
		for (GtnYtdTaxGrossDto mtdGross : mtdGrossList) {
			
			GtnGrossYtdData  grossMtdData = new  GtnGrossYtdData();
			grossMtdData.setTaxable(mtdGross.getTaxable());
			grossMtdData.setCalculatedOn(mtdGross.getCalculatedOn());
			grossMtdData.setTaxes(mtdGross.getAmount());
			grossMtdData.setTaxCode(mtdGross.getTaxType());
			gtnData.getMtdStateTaxGross().put(mtdGross.getTaxType(), grossMtdData);
		}
	}
	
	private void addCurrentPeriodGrossForEmployee(GtnGrossData gtnData, GtnYtdTaxGrossDto ytdGross) {
		logger.info("addCurrentPeriodGrossForEmployee - Started");
		if (ytdGross.getTaxType().substring(0, 2).equals(STR_ZERO)) {
			// FED TAX
			
			if (TAX_CODE_FIT.equals(ytdGross.getTaxType())) {
				
				gtnData.setCpFitTaxes(ytdGross.getAmount());
				gtnData.setCpFitWages(ytdGross.getTaxable());
				
			} else if (TAX_CODE_FUTA.equals(ytdGross.getTaxType())) {
				
				gtnData.setCpErFutaTaxes(ytdGross.getAmount());
				gtnData.setCpErFutaWages(ytdGross.getTaxable());
				gtnData.setCpErFutaCalculatedOn(ytdGross.getCalculatedOn());
				
			} else if (ytdGross.getTaxType().contains(STR_FICA)) {
				
				if (TAX_CODE_FICA.equals(ytdGross.getTaxType())) {
					gtnData.setCpFicaTaxes(ytdGross.getAmount());
					gtnData.setCpFicaWages(ytdGross.getTaxable());
					gtnData.setCpFicaCalculatedOn(ytdGross.getCalculatedOn());
				} else {
					gtnData.setCpErFicaTaxes(ytdGross.getAmount());
					gtnData.setCpErFicaWages(ytdGross.getTaxable());
					gtnData.setCpErFicaCalculatedOn(ytdGross.getCalculatedOn());
				}
				
			} else if (ytdGross.getTaxType().contains(STR_MEDI)) {
				
				if (TAX_CODE_MEDICARE.equals(ytdGross.getTaxType())) {
					gtnData.setCpMediTaxes(ytdGross.getAmount());
					gtnData.setCpMediWages(ytdGross.getTaxable());
					gtnData.setCpMediCalculatedOn(ytdGross.getCalculatedOn());
				} else {
					gtnData.setCpErMediTaxes(ytdGross.getAmount());
					gtnData.setCpErMediWages(ytdGross.getTaxable());
					gtnData.setCpErMediCalculatedOn(ytdGross.getCalculatedOn());
				}
			} 
		} else {
			// STATE TAx
			GtnGrossYtdData  grossYtdData = new  GtnGrossYtdData();
			grossYtdData.setTaxable(ytdGross.getTaxable());
			grossYtdData.setCalculatedOn(ytdGross.getCalculatedOn());
			grossYtdData.setTaxes(ytdGross.getAmount());
			grossYtdData.setTaxCode(ytdGross.getTaxType());
			
			if (ytdGross.getIsSupplemental() == 1) {
				grossYtdData.setTaxableSupplemental(ytdGross.getTaxable());
			}
			gtnData.getCurrentPayGrossList().put(ytdGross.getTaxType(), grossYtdData);
		}
		logger.info("addCurrentPeriodGrossForEmployee - Completed");
	}

	// Check whther state has withholding
	private boolean stateHasSwt(String stateCode) {
		boolean rc = true;
		if ((stateCode.equals("02")) // Alaska
				|| (stateCode.equals("12")) // Florida
				|| (stateCode.equals("32")) // Nevada
				|| (stateCode.equals("33")) // New Hampshire
				|| (stateCode.equals("46")) // South Dakota
				|| (stateCode.equals("47")) // Tennessee
				|| (stateCode.equals("48")) // Texas
				|| (stateCode.equals("53")) // Washington
				|| (stateCode.equals("56"))) { // Wyoming
			rc = false;
		}
		return rc;
	}
	
	private BigDecimal getBigDecimalValue(String value) {
		BigDecimal bdValue = BigDecimal.ZERO;
		
		try {
			bdValue = new BigDecimal(value);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
		return bdValue;	
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> loadEmployeesBillingYtdGross(GtnGrossData gtnData, boolean isAdjustment) {
		logger.info("loadEorEmployeeBillingYtdGross - Started");
		List<GtnYtdTaxGrossDto> billingYtdGrossList = null;
		if (isAdjustment) {
			billingYtdGrossList = gtnCalculationDao.getEorEmployeeBillingYtdForAdjustmentList(gtnData.getEorId(), gtnData.getInvoiceGroupId(), gtnData.getEorEmployeeId(), gtnData.getPayDate());
		} else {
			billingYtdGrossList = gtnCalculationDao.getEorEmployeeBillingYtdList(gtnData.getEorId(), gtnData.getInvoiceGroupId(), gtnData.getEorEmployeeId(), gtnData.getPayDate());
		}
		logger.info("loadEorEmployeeBillingYtdGross - Completed");
		return billingYtdGrossList;
	}

	@Override
	public void loadEorEmployeeBillingYtdGross(GtnGrossData gtnData, List<GtnYtdTaxGrossDto> billingYtdGrossList) {
		if (billingYtdGrossList != null && !billingYtdGrossList.isEmpty()) {
			for (GtnYtdTaxGrossDto billingYtdGross : billingYtdGrossList) {
				if (!(billingYtdGross.getIsSupplemental() == 1 && !billingYtdGross.getTaxType().equals(TAX_CODE_FIT) && !billingYtdGross.getTaxType().contains(TAX_CODE_SIT))) {
					GtnServiceHelper.addYtdGrossForEmployee(gtnData, billingYtdGross);
				}
			}
		}
		
	}
		
	 @Override
	public List<GtnYtdTaxGrossDto> loadEmployeesBillingQtdGross(GtnGrossData gtnData){
		 logger.info("loadEorEmployeeBillingQtdGross - Started");
		 List<GtnYtdTaxGrossDto> billingQtdGrossList = gtnCalculationDao.getEorEmployeeBillingQtdList(gtnData.getEorId(), gtnData.getInvoiceGroupId(), gtnData.getEorEmployeeId(), gtnData.getPayDate());
		 logger.info("loadEorEmployeeBillingQtdGross - Completed");
		 return billingQtdGrossList;
	}
	 @Override
	public void loadEorEmployeeBillingQtdGross(GtnGrossData gtnData,  List<GtnYtdTaxGrossDto> billingQtdGrossList) {
		 if (billingQtdGrossList != null && !billingQtdGrossList.isEmpty()) {
				addQtdGrossForEmployee(gtnData, billingQtdGrossList);
		 }
	
	}

	@Override 
	public List<GtnYtdTaxGrossDto> loadEmployeesBillingMtdGross(GtnGrossData gtnData){
		logger.info("loadEorEmployeeBillingMtdGross - Started");
		List<GtnYtdTaxGrossDto> billingMtdGrossList = gtnCalculationDao.getEorEmployeeBillingMtdList(gtnData.getEorId(), gtnData.getInvoiceGroupId(), gtnData.getEorEmployeeId(), gtnData.getPayDate());
		logger.info("loadEorEmployeeBillingMtdGross - Completed");
		return billingMtdGrossList;
	}
	
	public void loadEorEmployeeBillingMtdGross(GtnGrossData gtnData, List<GtnYtdTaxGrossDto> billingMtdGrossList) {
		if (billingMtdGrossList != null && !billingMtdGrossList.isEmpty()) {
			addMtdGrossForEmployee(gtnData, billingMtdGrossList);
		}
		
	}

	@Override
	public void loadBillingEmployeeCurrentPeriodList(GtnGrossData gtnData) {
		logger.info("loadBillingEmployeeCurrentPeriodList - Started");

		List<GtnYtdTaxGrossDto> billingCurrentPeriodGrossList = gtnCalculationDao.getBillingEmployeeCurrentPeriodList(gtnData.getEorId(), gtnData.getInvoiceGroupId(), gtnData.getEorEmployeeId(), gtnData.getPayDate(), gtnData.getPayFrequncey(), gtnData.getPayPeriod());
		
		if (billingCurrentPeriodGrossList != null && !billingCurrentPeriodGrossList.isEmpty()) {
			for (GtnYtdTaxGrossDto currentPeriodGross : billingCurrentPeriodGrossList) {
				if (currentPeriodGross.getTaxType() != null && currentPeriodGross.getTaxType().length() >= 2 
						&& !(currentPeriodGross.getIsSupplemental() == 1 && !currentPeriodGross.getTaxType().equals(TAX_CODE_FIT)
						&& !currentPeriodGross.getTaxType().contains(TAX_CODE_SIT))) {
					
					addCurrentPeriodGrossForEmployee(gtnData, currentPeriodGross);
				}
			}
		}
		logger.info("loadBillingEmployeeCurrentPeriodList - Completed");
	}

	@Override
	public Map<String, BigDecimal> getEorStateUnemploymentRates(Integer eorId, Long invoiceGroupId, String effectiveDate) {
		logger.info("getEorStateUnemploymentRates - Started");
		
		List<GtnSutaRateDto> eorSutaRateList = gtnCalculationDao.getEorStateUnemploymentList(eorId, invoiceGroupId, effectiveDate);
		Map<String, BigDecimal> eorSutaRates = new HashMap<String, BigDecimal>();
		if (eorSutaRateList != null && !eorSutaRateList.isEmpty()) {
			for (GtnSutaRateDto eorSutaRateDto : eorSutaRateList) {
				eorSutaRates.put(eorSutaRateDto.getStateNum(), eorSutaRateDto.getRate());
			}
		}
		logger.info("getEorStateUnemploymentRates - Completed");
		return eorSutaRates;
	}

	@Override
	public Map<String, BigDecimal> getBillingStateUnemploymentRates(Integer eorId, Integer clientId, Long invoiceGroupId, String effectiveDate) {
		logger.info("getBillingStateUnemploymentRates - Started");
		
		List<GtnSutaRateDto> billingSutaRateList = gtnCalculationDao.getBillingStateUnemploymentList(eorId, clientId, invoiceGroupId, effectiveDate);
		Map<String, BigDecimal> billingSutaRates = new HashMap<String, BigDecimal>();
		if (billingSutaRateList != null && !billingSutaRateList.isEmpty()) {
			for (GtnSutaRateDto billingSutaRate : billingSutaRateList) {
				billingSutaRates.put(billingSutaRate.getStateNum(), billingSutaRate.getRate());
			}
		}
		logger.info("getBillingStateUnemploymentRates - Completed");
		return billingSutaRates;
	}
	
	@Override
	public Map<String, String> getBillingTaxes() {
		logger.info("getBillingTaxes - Started");
		Map<String, String> billingTaxes = new HashMap<String, String>();
		
		List<GtnTaxTypeDto> taxList = gtnCalculationDao.getBillingTaxList();
		
		for (GtnTaxTypeDto tax : taxList) {
			billingTaxes.put(tax.getTaxType(), tax.getDescription());
		}
		logger.info("getBillingTaxes - Completed");
		return billingTaxes;
	}
	
	@Override
	public Map<String, String> getEorTaxes() {
		logger.info("getEorTaxes - Started");
		Map<String, String> eorTaxes = new HashMap<String, String>();
		List<GtnTaxTypeDto> taxList = gtnCalculationDao.getEorTaxList();
		
		for (GtnTaxTypeDto tax : taxList) {
			eorTaxes.put(tax.getTaxType(), tax.getDescription());
		}
		logger.info("getEorTaxes - Completed");
		return eorTaxes;
	}
	
	@Override
	public List<GtnNonSymmetryTaxDataDto> getNonSymmetryTaxList(Long invoiceGroupId, String payDate, String type) {
		logger.info("getNonSymmetryTaxList - Started");
		if (GtnConstants.EOR.equals(type)) {
			return gtnCalculationDao.getEorNonSymmetryTaxList(invoiceGroupId, payDate);
		} 
		return gtnCalculationDao.getBillingNonSymmetryTaxList(invoiceGroupId, payDate);
	}
	
	@Override
	public List<CompableGrossDto> getCompableGrossList(Long invoiceGroupId) {
		logger.info("getCompableGrossList - Started");
		return gtnCalculationDao.getCompableGrossList(invoiceGroupId);
	}
	
	
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	@Override
	public void saveInvoiceMessage(Long invoiceGroupId, String messageType,  String severity, Integer updateUser, String message) {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN-CHECK", "saveInvoiceMessage", null);
		try {
		InvoiceMessage invoiceMessage = new InvoiceMessage();
		invoiceMessage.setInvoiceGroupId(invoiceGroupId);
		invoiceMessage.setMessageType(messageType);
		invoiceMessage.setCreatedUser(updateUser);
		invoiceMessage.setCreatedDatetime(new Date());
		invoiceMessage.setDeleted(0);
		invoiceMessage.setSeverity(severity);
		invoiceMessage.setMessage(message);
		if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
			invoiceMessage.setInvoiceGroupId(null);
		}
		if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
			invoiceMessage.setInvoiceSheetId(null);
		}
		invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN-CHECK", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
		}
	}
	
	@Override
	public List<GtnFcrData> getEorFcrList(String payDate) {
		logger.info("getEorFcrList - Started");
		return gtnCalculationDao.getEorFcrList(payDate);
	}
	
	@Override
	public List<GtnFcrData> getBillingFcrList(Long invoiceGroupId, String payDate) {
		logger.info("getBillingFcrList - Started");
		return gtnCalculationDao.getBillingFcrList(invoiceGroupId, payDate);
	}
	@Override
	public List<GtnOhioJeddDto> getJeddInfo() {
		logger.info("getJeddInfo - Started");
		return gtnCalculationDao.getJeddInfo();
	}
	
	@Override
	public List<GtnEmployeePaymentDto> getEorEmployeePaymentList(final Long invoiceGroupId, final Integer eorEmployeeId) {
		logger.info("getEorEmployeePaymentList");
		return gtnCalculationDao.getEorEmployeePaymentList(invoiceGroupId, eorEmployeeId);
	}
	
	@Override
	public List<GtnReissuePaymentDto> getReissueEmployeeDetails(final Long invoiceGroupId) {
		//logger.info("getReissueEmployeeDetails");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "getReissueEmployeeDetails", null);
			return gtnCalculationDao.getReissueEmployeeDetails(invoiceGroupId);
		}catch(Exception e){
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), null);
			throw e;
		}
		
	}
	
	@Override
	public List<GtnPaymentDto> getPaymentList(final Long invoiceGroupId) {
		logger.info("getEorEmployeePaymentList");
		return gtnCalculationDao.getPaymentList(invoiceGroupId);
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void saveEorTax(GtnGrossData gtnData) {
		logger.info("saveEorTax - Started");
		List<GtnCalculatedTaxData> eorTaxList = gtnData.getCalculatedTaxList();
        List<String> NonSymEmpRecords = gtnCalculationDao.getNonSymmetryIsEmployerRecords();
        eorTaxList.removeIf(taxData ->
                NonSymEmpRecords.contains(taxData.getTaxId()) &&
                        taxData.getTaxGrossSubjectWages() != null &&
                        taxData.getTaxGrossSubjectWages().compareTo(BigDecimal.ZERO) == 0
        );
        if (eorTaxList != null && !eorTaxList.isEmpty() && gtnData.getNumberOfNonWhStates() > 0) {
			for (GtnGrossDataDetail	locationGrossDetail : gtnData.getLocationGrossDetails()) {
				if (!GtnServiceHelper.stateHasSwt(locationGrossDetail.getLocationCode().substring(0, 2))) {
					String locationCode = locationGrossDetail.getLocationCode().substring(0, 2);
					for (GtnCalculatedTaxData eorTax : eorTaxList) {
						if (eorTax.getTaxId().contains("-SIT-") && (locationCode.equals(eorTax.getTaxGeoCode().substring(0, 2)))) {
							continue;
						}
						
						GtnCalculatedTaxData taxData = new GtnCalculatedTaxData();
						taxData.setTaxId(locationCode + TAX_CODE_SIT);
						taxData.setTaxGeoCode(locationGrossDetail.getLocationCode());
						taxData.setTaxGrossWages(locationGrossDetail.getWages());
						taxData.setTaxGrossSubjectWages(locationGrossDetail.getWages());
						taxData.setTaxSubjectWages(locationGrossDetail.getWages());
						taxData.setTaxAmount(BigDecimal.ZERO);
						commonDao.saveAPILog("saveEorTax", "taxData.getTaxGrossWages()-saveEorTax-857 " + taxData.getTaxGrossWages() +"", " eorTax.getTaxId() " +eorTax.getTaxId() +
								"taxData.getTaxGrossSubjectWages()" + taxData.getTaxGrossSubjectWages() + " and taxData. taxData.getTaxSubjectWages()() :" + taxData.getTaxSubjectWages() + "taxData.getTimecardHeaderId() " + taxData.getTimecardHeaderId(),"");
						taxData.setTaxDescription(gtnData.getApplicableTaxList().get(taxData.getTaxId()));
						if (locationGrossDetail.getIsSupplementalPay() == 0) {
							taxData.setTaxPayType(PAY_TYPE_REG);
						} else {
							taxData.setTaxPayType(PAY_TYPE_SUP);
						}
						taxData.setTaxPercentage(BigDecimal.ZERO);
						taxData.setCalcBy(PERCENTAGE_CALCULATION);
						taxData.setTimecardHeaderId(gtnData.getTimecardHeaderId());
						if (locationCode.equals(gtnData.getResStateCode())) {
							taxData.setIsCourtesyTax(1);
						} else {
							taxData.setIsCourtesyTax(0);
						}
						eorTaxList.add(taxData);
						break;
					}
				}
			}
		}
		
		if (eorTaxList != null && !eorTaxList.isEmpty()) {
			for (GtnCalculatedTaxData eorTax : eorTaxList) {
				int isOptOut = 0;
				
				if (eorTax.getCalcBy().equals(GtnConstants.PAY_RATE_FLAT)) {
					GtnFlatTaxDto gtnFlatTaxDto = gtnCalculationDao.getFlatTaxLimit(eorTax.getTimecardHeaderId(), gtnData.getEorEmployeeId(), eorTax.getTaxTypeId(), GtnConstants.EOR);
					if (gtnFlatTaxDto != null) {
						eorTax.setTaxAmount(gtnFlatTaxDto.getTaxAmount());
					}
				}
				
				isOptOut = gtnCalculationDao.isOptOUtTax(eorTax.getTimecardHeaderId(), eorTax.getTaxId());
				
				if (eorTax.getIsHeadTax() == 1 && eorTax.getWageBaseWeek().compareTo(BigDecimal.ZERO) != 0) {
					BigDecimal validtaxAmount = BigDecimal.ZERO;
					validtaxAmount = gtnCalculationDao.validTax(gtnData.getInvoiceGroupId(), eorTax.getTimecardHeaderId(), gtnData.getEorEmployeeId(), eorTax.getTaxTypeId());
					if (validtaxAmount == null) {
						validtaxAmount = BigDecimal.ZERO;
					}
						eorTax.setTaxAmount(validtaxAmount);					
				}
				if ((eorTax.getTaxAmount().compareTo(BigDecimal.ZERO) == 0
						&& eorTax.getTaxGrossSubjectWages().compareTo(BigDecimal.ZERO) == 0
						&& eorTax.getTaxSubjectWages().compareTo(BigDecimal.ZERO) == 0) || isOptOut == 1
						|| (eorTax.getTaxAmount().compareTo(BigDecimal.ZERO) == 0 && eorTax.getTaxId().contains("-SIT-")
								&& !GtnServiceHelper.stateHasSwt(eorTax.getTaxGeoCode().substring(0, 2)))) {
					// Exclude Non-withholding state taxes (SIT)
					if (isOptOut == 1) {
						continue;
					}
				}
				
				if (eorTax.getTaxAmount().compareTo(BigDecimal.ZERO) != 0 
						|| eorTax.getTaxGrossWages().compareTo(BigDecimal.ZERO) != 0
						|| eorTax.getTaxId().substring(3, 11).equals("000-0000")) {
					EorTax tax = new EorTax();
					
					if (tax.getTaxTypeId() == null || tax.getTaxTypeId() == 0) {
						tax.setTaxTypeId(null);
					}
					if (tax.getTimecardHeaderVoidId() == null || tax.getTimecardHeaderVoidId() == 0) {
						tax.setTimecardHeaderVoidId(null);
					}
					
					tax.setTimecardHeaderId(eorTax.getTimecardHeaderId());
					tax.setAmount(eorTax.getTaxAmount());
					tax.setTaxableAmount(eorTax.getTaxGrossSubjectWages());
					tax.setAmountCalculatedOn(eorTax.getTaxSubjectWages());
					commonDao.saveAPILog("saveEorTax", "eorTax.getTaxGrossWages()-saveEorTax-928" + eorTax.getTaxGrossWages() +"", " eorTax.getTaxId() " +eorTax.getTaxId() +
							"eorTax.getTaxGrossSubjectWages()" + eorTax.getTaxGrossSubjectWages() + " and eorTax. eorTax.getTaxSubjectWages()() :" + eorTax.getTaxSubjectWages()+ "eorTax.getTimecardHeaderId() " + eorTax.getTimecardHeaderId(),  "");
					if (eorTax.getTaxId().contains("-SIT-") && (eorTax.getIsCourtesyTax() != null && eorTax.getIsCourtesyTax() == 1)) {
						tax.setAmountCalculatedOn(eorTax.getTaxId().contains("34") ?eorTax.getTaxGrossWages(): eorTax.getTaxGrossSubjectWages());
						commonDao.saveAPILog("saveEorTax", "TaxId().contains(-SIT-) &&-saveEorTax-932" + eorTax.getTaxGrossWages() +"", " eorTax.getTaxId() " +eorTax.getTaxId() +
								"eorTax.getTaxGrossSubjectWages()" + eorTax.getTaxGrossSubjectWages() + " and eorTax. taxData.getTaxSubjectWages()() :" + eorTax.getTaxSubjectWages()+ "eorTax.getTimecardHeaderId() " + eorTax.getTimecardHeaderId(),  "");
					}

					if (eorTax.getTaxAmount().compareTo(BigDecimal.ZERO) == 0 && eorTax.getTaxGrossSubjectWages().compareTo(BigDecimal.ZERO) == 0 && eorTax.getTaxId().contains("-SIT-")) {
						tax.setTaxableAmount(eorTax.getTaxGrossWages());
						tax.setAmountCalculatedOn(eorTax.getTaxGrossWages());
						commonDao.saveAPILog("saveEorTax", "TaxId().contains(-SIT-) &&-saveEorTax-939" + tax.getTaxableAmount() +"", " eorTax.getTaxId() " +eorTax.getTaxId()  +
								"tax.getAmountCalculatedOn()" + tax.getAmountCalculatedOn() + " and eorTax. eorTax.getTaxSubjectWages()() :" + eorTax.getTaxSubjectWages()+ "eorTax.getTimecardHeaderId() " + eorTax.getTimecardHeaderId(),  "");
					}
					
					if (eorTax.getTaxId().endsWith("-000-0000-ER_FUTA-SUP")) {
						tax.setTaxType("00-000-0000-ER_FUTA-SUP");
					} else if (eorTax.getTaxId().endsWith("-000-0000-ER_FUTA-SUP-BCR")) {
						tax.setTaxType("00-000-0000-ER_FUTA-SUP-BCR");
					} else {
						tax.setTaxType(eorTax.getTaxId());
					}
					
					tax.setGeoCode(eorTax.getTaxGeoCode());
					
					tax.setIsEmployeeTax(eorTax.getTaxId().contains("-ER_") ? 0 : 1);
					NonSymEmpRecords.forEach(a -> {
						if (a.equals(eorTax.getTaxId())) {
							tax.setIsEmployeeTax(0);
						}
					});
					tax.setIsSupplementalPay(((eorTax.getTaxId().contains("-FIT-") || eorTax.getTaxId().contains("-SIT-")) && "SUPPLEMENTAL".equals(eorTax.getTaxPayType())) ? 1 : 0);
					
					if (!eorTax.getTaxId().startsWith("99-000-0000-")) {
						tax.setCountry("US");
					} else {
						//Picks up Country Code from Tax Id
						tax.setCountry(eorTax.getTaxId().substring(12, 14));
					}
					
					
					if (eorTax.getTaxPercentage().compareTo(BigDecimal.ZERO) > 0) {
						tax.setTaxRate(eorTax.getTaxPercentage());
					} else {
						tax.setTaxRate(GtnServiceHelper.getTaxRateIfAny(gtnData, eorTax.getTaxId(), eorTax.getTaxPayType()));
					}
					
					tax.setUpdateCount(0);
					tax.setDeleted(0);
					tax.setUpdateUser(gtnData.getUpdateUser());
					tax.setUpdateDatetime(DateUtil.getFullDate());
					tax.setCreateDatetime(DateUtil.getFullDate());
					tax.setIsPending(0);
					tax.setIsCourtesyTax(eorTax.getIsCourtesyTax());
					
					if (eorTax.getTaxPercentage().compareTo(BigDecimal.ZERO) > 0) {
						tax.setTaxRate(eorTax.getTaxPercentage());
					} else {
						// TODO:
						tax.setTaxRate(eorTax.getTaxPercentage());
					}
					
					tax.setState(GtnServiceHelper.getStateByCode(eorTax.getTaxGeoCode().substring(0, 2)));
					gtnCalculationDao.saveOrUpdateEorTaxes(tax);
				}
			}
		}
		logger.info("saveEorTax - Completed");
	}
	
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void saveBillingTax(GtnGrossData gtnData) {
		logger.info("saveBillingTax - Started");
		List<GtnCalculatedTaxData> billingTaxList = gtnData.getCalculatedTaxList();
		
		if (billingTaxList != null && !billingTaxList.isEmpty()) {
			for (GtnCalculatedTaxData billingTax : billingTaxList) {
				int isOptOut = 0;
				isOptOut = gtnCalculationDao.isOptOUtTax(billingTax.getTimecardHeaderId(), billingTax.getTaxId());
				
				if (billingTax.getCalcBy().equals(GtnConstants.PAY_RATE_FLAT)) {
					GtnFlatTaxDto gtnFlatTaxDto = gtnCalculationDao.getFlatTaxLimit(billingTax.getTimecardHeaderId(), gtnData.getEorEmployeeId(), billingTax.getTaxTypeId(), GtnConstants.BILLING);
					if (gtnFlatTaxDto != null) {
						billingTax.setTaxAmount(gtnFlatTaxDto.getTaxAmount());
					}
				}

				if (billingTax.getIsHeadTax() == 1 && billingTax.getWageBaseWeek().compareTo(BigDecimal.ZERO) !=0) {
					BigDecimal validtaxAmount = BigDecimal.ZERO;
					validtaxAmount = gtnCalculationDao.validTax(gtnData.getInvoiceGroupId(), billingTax.getTimecardHeaderId(), gtnData.getEorEmployeeId(), billingTax.getTaxTypeId());
					if (validtaxAmount == null) {
						billingTax.setTaxAmount(BigDecimal.ZERO);
					} else {
						billingTax.setTaxAmount(validtaxAmount);
					}
				}
				if (isOptOut == 1) {
					continue;
				}
				if (billingTax.getTaxAmount().compareTo(BigDecimal.ZERO) != 0 || billingTax.getTaxGrossWages().compareTo(BigDecimal.ZERO) != 0) {
					BillingTax tax = new BillingTax();
					
					tax.setTimecardHeaderId(billingTax.getTimecardHeaderId());
					tax.setAmount(billingTax.getTaxAmount());
					tax.setTaxableAmount(billingTax.getTaxGrossWages());
					tax.setAmountBilledOn(billingTax.getTaxSubjectWages());
					
					if (billingTax.getTaxId().endsWith("-000-0000-ER_FUTA-SUP")) {
						tax.setWorkState(GtnServiceHelper.getStateByCode(billingTax.getTaxId().substring(0, 2)));
						tax.setTaxType("00-000-0000-ER_FUTA-SUP");
					} else if (billingTax.getTaxId().endsWith("-000-0000-ER_FUTA-SUP-BCR")) {
						tax.setWorkState(GtnServiceHelper.getStateByCode(billingTax.getTaxId().substring(0, 2)));
						tax.setTaxType("00-000-0000-ER_FUTA-SUP-BCR");
					} else {
						tax.setTaxType(billingTax.getTaxId());
						tax.setWorkState(GtnServiceHelper.getStateByCode(billingTax.getTaxGeoCode().substring(0, 2)));
					}
					
					if (!billingTax.getTaxId().startsWith("99-000-0000-")) {
						tax.setCountry(GtnConstants.CNTRY_US);
					} else {
						//Picks up Country Code from Tax Id
						tax.setCountry(billingTax.getTaxId().substring(12, 14));
					}
					
					tax.setUpdateCount(0);
					tax.setDeleted(0);
					tax.setUpdateUser(gtnData.getUpdateUser());
					tax.setUpdateDatetime(DateUtil.getFullDate());
					tax.setCreateDatetime(DateUtil.getFullDate());
					
					if (billingTax.getTaxDescription().length() > 50) {
						tax.setDescription(billingTax.getTaxDescription().substring(0, 50));
					} else {
						tax.setDescription(billingTax.getTaxDescription());
					}
					
					if (billingTax.getTaxPercentage().compareTo(BigDecimal.ZERO) > 0) {
						tax.setTaxRate(billingTax.getTaxPercentage());
					} else {
						tax.setTaxRate(GtnServiceHelper.getTaxRateIfAny(gtnData, billingTax.getTaxId(), billingTax.getTaxPayType()));
					}
					String taxId = billingTax.getTaxId();
					billingTaxList.stream().filter(t -> t.getTaxId().equals("40-000-0000-ER_SUTA_SC-057")).forEach(t -> {
						if(taxId.equals("40-000-0000-ER_SUTA-000")){
							BigDecimal taxAmount =billingTax.getTaxAmount().subtract(billingTax.getTaxAmount().multiply(new BigDecimal(0.05)));
							tax.setAmount(taxAmount);
						}
					});
					tax.setState(gtnData.getResState());
					
					if (tax.getClientProductionJobNumberId() == null || tax.getClientProductionJobNumberId() == 0) {
						tax.setClientProductionJobNumberId(null);
					}
					if (tax.getContractUnionScheduleOccupationId() == null || tax.getContractUnionScheduleOccupationId() == 0) {
						tax.setContractUnionScheduleOccupationId(null);
					}
					if (tax.getTimecardHeaderId() == null || tax.getTimecardHeaderId() == 0) {
						tax.setTimecardHeaderId(null);
					}
					if (tax.getTaxTypeId() == null || tax.getTaxTypeId() == 0) {
						tax.setTaxTypeId(tax.getTaxTypeId() == null || tax.getTaxTypeId() == 0 ? null : tax.getTaxTypeId());
					}

					tax.setCalculateBy(billingTax.getCalcBy());

					gtnCalculationDao.saveOrUpdateBillingTaxes(tax);
				}
			}
		}
		logger.info("saveBillingTax - Completed");
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void updateAdjustedBillingTaxes(List<AdjustmentDto> billingTaxes) {
		logger.info("saveAdjustedBillingTaxes");
		gtnCalculationDao.updateAdjustedBillingTaxes(billingTaxes);
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void updateAdjustedErTaxes(List<AdjustmentDto> erTaxes) {
		logger.info("saveAdjustedErTaxes");
		gtnCalculationDao.updateAdjustedEorTaxes(erTaxes);
	}
	
	@Override
	public InvoiceGroupDto getInvoiceGroupById(final Long invoiceGroupId) {
		//logger.info("getInvoiceGroupById - invoiceGroupId : " + invoiceGroupId);
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "invoiceGroupId :"+invoiceGroupId, null);
		try {
			return invoiceDao.getInvoiceGroupById(invoiceGroupId);
			}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message"+e.getStackTrace(), null);
			throw e;
		}
	}
	
	@Override
	public List<Integer> getReportGroupByInvoiceGroupId(Long invoiceGroupId) {
		logger.info("getReportGroupByInvoiceGroupId - invoiceGroupId : " + invoiceGroupId);
		return invoiceDao.getReportGroupByInvoiceGroupId(invoiceGroupId);
	}
	
	@Override
	public List<ReportGroupAutomationDetailDto> getReportGroupAutomationDetailList(final Integer projectId, final Integer reportGroupId) {
		logger.info("getReportGroupAutomationDetailList" + " Project Id " + projectId + " Report Group Id " + reportGroupId);
		return gtnCalculationDao.getReportGroupAutomationDetailList(projectId, reportGroupId);
	}
	
	@Override
	public List<String> fetchCpjnRowsForInvoiceGroup(final Long invoiceGroupId) {
		logger.info("fetchCPJNRowsForInvoiceGroup" + " Invoice Group Id " + invoiceGroupId);
		return gtnCalculationDao.fetchCpjnRowsForInvoiceGroup(invoiceGroupId);
	}
	
	@Override
	public ReportGroupAutomationDetailDto getAutomatedReportByName(final String automatedReportName) {
		logger.info("getAutomatedReportByName");
		return gtnCalculationDao.getAutomatedReportByName(automatedReportName);
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public ReportAuditDto saveReportAuditRow(ReportAuditDto auditRowDto) throws Exception {
		ReportAudit reportAudit = new ReportAudit();
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
	try {
		BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
		BeanUtils.copyProperties(reportAudit, auditRowDto);
		logger.info("reportAudit.getReportAuditId() : " + reportAudit.getReportAuditId());

		commonDao.saveAPILog(methodName,"ReportAuditRow", "ReportAuditRow Group Id "+auditRowDto.getReportAuditId()+"and ReportId is"+auditRowDto.getReportId(),null);
		if (reportAudit.getBatchId() == null || reportAudit.getBatchId() == 0) {
			reportAudit.setBatchId(null);
		}
		if (reportAudit.getEorId() == null || reportAudit.getEorId() == 0) {
			reportAudit.setEorId(null);
		}
		if (reportAudit.getInvoiceGroupId() == null || reportAudit.getInvoiceGroupId() == 0) {
			reportAudit.setInvoiceGroupId(null);
		}
		if (reportAudit.getProjectId() == null || reportAudit.getProjectId() == 0) {
			reportAudit.setProjectId(null);
		}
		if (reportAudit.getReportGroupId() == null || reportAudit.getReportGroupId() == 0) {
			reportAudit.setReportGroupId(null);
		}
		if (reportAudit.getReportId() == null || reportAudit.getReportId() == 0) {
			reportAudit.setReportId(null);
		}
		if (reportAudit.getSecurityUserId() == null || reportAudit.getSecurityUserId() == 0) {
			reportAudit.setSecurityUserId(null);
		}
		if (reportAudit.getViewerId() == null || reportAudit.getViewerId() == 0) {
			reportAudit.setViewerId(null);
		}
		reportAudit = gtnCalculationDao.insertReportAuditRow(reportAudit);
		auditRowDto.setReportAuditId(reportAudit.getReportAuditId());
	}catch(Exception e) {
		logger.info("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		commonDao.saveAPILog(methodName, "Reports fails due to ReportGroupId is"+auditRowDto.getReportGroupId()+" "+" and ReportId is "+auditRowDto.getReportId(), "Exception Message : "+ ExceptionUtils.getStackTrace(e), null);
		throw e;
	}
		return auditRowDto;
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public SubmitReportAuditDto saveSubmitReportAuditRow(SubmitReportAuditDto auditRowDto) throws Exception {
		logger.info("GtnCalculationServiceImpl -> saveSubmitReportAuditRow"+auditRowDto.getReportAuditId());
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		SubmitReportAudit reportAudit = new SubmitReportAudit();
		BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
		BeanUtils.copyProperties(reportAudit, auditRowDto);
		try {
		if (reportAudit.getInvoiceGroupId() == null || reportAudit.getInvoiceGroupId() == 0) {
			reportAudit.setInvoiceGroupId(null);
		}
		if (reportAudit.getBatchId() == null || reportAudit.getBatchId() == 0) {
			reportAudit.setBatchId(null);
		}
		if (reportAudit.getEorId() == null || reportAudit.getEorId() == 0) {
			reportAudit.setEorId(null);
		}
		if (reportAudit.getProjectId() == null || reportAudit.getProjectId() == 0) {
			reportAudit.setProjectId(null);
		}
		if (reportAudit.getReportId() == null || reportAudit.getReportId() == 0) {
			reportAudit.setReportId(null);
		}
		if (reportAudit.getSecurityUserId() == null || reportAudit.getSecurityUserId() == 0) {
			reportAudit.setSecurityUserId(null);
		}
		if (reportAudit.getViewerId() == null || reportAudit.getViewerId() == 0) {
			reportAudit.setViewerId(null);
		}
		if (reportAudit.getReportGroupId() == null || reportAudit.getReportGroupId() == 0) {
			reportAudit.setReportGroupId(null);
		}
		logger.info("report is going to save submit ");
        commonDao.saveAPILog(methodName,"SubmitReportAuditRow", "report is going to save submit SubmitReportAuditRow "+auditRowDto.getReportAuditId(),null);
		reportAudit = gtnCalculationDao.saveSubmitReportAuditRow(reportAudit);
		commonDao.saveAPILog(methodName,"GtnCalculationServiceImpl -> saveSubmitReportAuditRow", "report is save after SubmitReportAuditRow for that ReportAuditId is "+reportAudit.getReportAuditId()+" and ReportId is "+reportAudit.getReportId() , "");
		auditRowDto.setReportAuditId(reportAudit.getReportAuditId());
		logger.info("report is going to set the value ");
		}
		catch (Exception e) {
			logger.info("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			commonDao.saveAPILog(methodName, "Reports fails due to "+auditRowDto.getReportGroupId(), "Exception Message : "+ ExceptionUtils.getStackTrace(e), null);
		}
		return auditRowDto;
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updateInvoiceGroupStatus(final Long invoiceGroupId, final String status) throws Exception {
		//logger.info("GtnCalculationServiceImpl -> updateInvoiceGroupStatus" + " Invoice Group Id " + invoiceGroupId + " Status " + status);
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName,"updateInvoiceStatus", "Update Invoice Group Id "+invoiceGroupId+" with Status"+status,null);
		try {
			gtnCalculationDao.updateInvoiceGroupStatus(invoiceGroupId, status);
		}catch(Exception e) {
			  commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
			  throw e;
		}
		invoiceGroupService.sendEventOnInvoiceGroupStatusChange(invoiceGroupId, status);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public int updateInvoiceGroupPayDate(final Long invoiceGroupId, final String payDate, Integer updateUser) throws Exception {
		logger.info("GtnCalculationServiceImpl -> updateInvoiceGroupPayDate");
		return gtnCalculationDao.updateInvoiceGroupPayDate(invoiceGroupId, payDate, updateUser);
	}
	
	@Override
	@Transactional
	public void updateInvoiceGroupStatuses(List<GtnCheckPrintingDto> invoiceGroups) throws Exception {
		logger.info("GtnCalculationServiceImpl -> updateInvoiceGroupStatuses");
	}
	
	@Override
	public List<GtnGarnishmentDto> getGarnishmentList(final Long invoiceGroupId, final String payDate) throws Exception {
		logger.info("GtnCalculationServiceImpl -> getGarnishmentList");
		return gtnCalculationDao.getGarnishmentList(invoiceGroupId, payDate);
	}
	
	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void removeAuditRowById(Map<String, String> deleteParams) throws Exception {
		logger.info("GtnCalculationServiceImpl -> removeAuditRowById");
		submitReportDao.removeAuditRowById(deleteParams);
	}
	
	@Override
	public List<GtnGarnishmentWorkPeriod> getGarnishmentWorkPeriodList(final Long invoiceGroupId, final Integer eorEmployeeId, final Integer eorEmployeeGarnishmentId) {
		logger.info("GtnCalculationServiceImpl -> getGarnishmentWorkPeriodList");
		return gtnCalculationDao.getGarnishmentWorkPeriodList(invoiceGroupId, eorEmployeeId, eorEmployeeGarnishmentId);
	}
	
	@Override
	public List<DeductionDto> getOffsettingDeductionsByPaySheetId(Long paySheetId) {
		logger.info("GtnCalculationServiceImpl -> getOffsettingDeductionsByPaySheetId");
		return gtnCalculationDao.getOffsettingDeductionsByPaySheetId(paySheetId);
	}
	
	@Override
	public List<GtnGarnishmentRecoupDto> getGarnishmentPeriodRecoupAndNetAmountByPaySheetId(final Long paySheetId, Integer workPeriod) {
		logger.info("GtnCalculationServiceImpl -> getGarnishmentPeriodRecoupAndNetAmountByPaySheetId");
		return gtnCalculationDao.getGarnishmentPeriodRecoupAndNetAmountByPaySheetId(paySheetId, workPeriod);
	}
	
	
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updateInvoiceGroupsForCheck(List<GtnCheckPrintingDto> checkPrintingDtos) throws Exception {
		logger.info("GtnCalculationServiceImpl -> updateInvoiceGroupsForCheck");
		checkPrintingDao.updateInvoiceGroupsForCheck(checkPrintingDtos);
		for (GtnCheckPrintingDto checkPrintingDto : checkPrintingDtos) {
			invoiceGroupService.sendEventOnInvoiceGroupStatusChange(checkPrintingDto.getInvoiceGroupId(), checkPrintingDto.getStatus());
		}
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public int setChecksPrinted(final Long invoiceGroupId) {
		//logger.info("GtnCalculationServiceImpl -> setChecksPrinted");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "CHECKPRINT", "setChecksPrinted"+invoiceGroupId, null);
		try {
			int printed = gtnCalculationDao.setChecksPrinted(invoiceGroupId);
			invoiceGroupService.sendEventOnInvoiceGroupChange(invoiceGroupId);
			return printed;
		}catch(Exception e) {
			  commonDao.saveAPILog(methodName, "CHECKPRINT", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
			  throw e;
		}
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public int setAutoChecksPrinted(final Long invoiceGroupId) {
		logger.info("GtnCalculationServiceImpl -> setChecksPrinted");
		int autoChecksPrinted = gtnCalculationDao.setAutoChecksPrinted(invoiceGroupId);
		invoiceGroupService.sendEventOnInvoiceGroupChange(invoiceGroupId);
		return autoChecksPrinted;
	}
	
	@Override
	public int updatetFlagsForSkipAutoChecksPrint(final Long invoiceGroupId) {
		logger.info("GtnCalculationServiceImpl -> updatetFlagsForSkipAutoChecksPrint");
		int skipAutoChecksPrint = gtnCalculationDao.updatetFlagsForSkipAutoChecksPrint(invoiceGroupId);
		invoiceGroupService.sendEventOnInvoiceGroupChange(invoiceGroupId);
		return skipAutoChecksPrint;
	}
	
	@Override
	public GtnCheckPrintingDto getInvoiceGroupDetailsById(Long invoiceGroupId) {
		logger.info("GtnCalculationServiceImpl -> getInvoiceGroupDetailsById");
		return checkPrintingDao.getInvoiceGroupDetailsById(invoiceGroupId);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public String getConsolidatedInvoiceNumber(Integer eorId) {
		if (eorId == 1) {
			return preInvoiceAuditDao.getCapsInvoiceSequenceNumber();
		}
		return preInvoiceAuditDao.getPaiInvoiceSequenceNumber();
	}

	@Override
	public void saveInvoiceLog(Long invoiceGroupId, Integer updateUser, String processType) {
		logger.info("GtnCalculationServiceImpl -> saveInvoiceLog" + " Invoice Group Id " + invoiceGroupId);
		GtnInvoiceLog invoiceLog = new GtnInvoiceLog();
		invoiceLog.setInvoiceGroupId(invoiceGroupId);
		invoiceLog.setInvoiceLogId(null);
		invoiceLog.setProcessStartTime(DateUtil.getFullDate());
		invoiceLog.setProcessType(processType);
		invoiceLog.setUpdateUser(updateUser);
		gtnCalculationDao.saveInvoiceLog(invoiceLog);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updatePayDateInPaySheet(List<GtnCheckPrintingDto> checkPrintingDtos) throws Exception {
		logger.info("GtnCalculationServiceImpl -> updatePayDateInPaySheet");
		checkPrintingDao.updatePayDateInPaySheet(checkPrintingDtos);
	}

	@Override
	public BigDecimal getEorEmployeeCheckAmount(Long invoiceGroupId,Integer eorEmployeeId,Long paySheetId) {
		logger.info("getEorEmployeeCheckAmount invoiceGroupId : "+invoiceGroupId+" eorEmployeeId : "+eorEmployeeId+" paySheetId : "+paySheetId);
		return gtnCalculationDao.getEorEmployeeCheckAmount(invoiceGroupId,eorEmployeeId,paySheetId);
	}

	@Override
	public void updateEorEmployeeCheckAmount(Long invoiceGroupId, Integer eorEmployeeId, BigDecimal diffAmount) {
		gtnCalculationDao.updateEorEmployeeCheckAmount(invoiceGroupId,eorEmployeeId,diffAmount);
		
	}

	@Override
	public boolean getBatchLiveChecksOnlyStatus(Long invoiceGroupId)throws Exception {
		return invoiceDao.getBatchLiveChecksOnlyStatus(invoiceGroupId);
	}

	
	@Override
	public List<InvoiceDataVO> getInvoiceDataByInvoiceNumber(String invoiceIds) throws Exception {
		return invoiceDao.getInvoiceDataByInvoiceNumber(invoiceIds);
	}

	@Override
	public void updateInvoiceProcesStatus(Long invoiceGroupId, int status) {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "updateInvoiceProcesStatus" ,null);
		try {
			gtnCalculationDao.updateInvoiceProcesStatus(invoiceGroupId, status);
		}catch(Exception e){
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace() ,null);
			throw e;
			
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updateInvoiceGroupsForCheckAndPayDateInPaysheet(List<GtnCheckPrintingDto> checkPrintingDtos)
			throws Exception {
		logger.info("GtnCalculationServiceImpl -> updateInvoiceGroupsForCheckAndPayDateInPaysheet");
		//checkPrintingDao.updateInvoiceGroupsForCheckAndPayDateInPaysheet(checkPrintingDtos);
		for (GtnCheckPrintingDto dto : checkPrintingDtos) {
			checkPrintingDao.updateInvoiceGroupForCheckPrint(dto);
			checkPrintingDao.updatePaySheetForCheckPrint(dto);
			invoiceGroupService.sendEventOnInvoiceGroupStatusChange(dto.getInvoiceGroupId(), dto.getStatus());
		}
	}

	@Override
	public List<ReportGroupAutomationDetailDto> getReportGroupDetailsByInvGrp(long invoiceGroupId) throws Exception {
		logger.info("GtnCalculationServiceImpl -> getReportGroupDetailsByInvGrp");
		return checkPrintingDao.getReportGroupDetailsByInvGrp(invoiceGroupId);
	}

	@Override
	public List<String> getInvoiceGroupsStatus(String invoiceGroupIds) throws Exception {
		logger.info("getInvoiceGroupsStatus - invoiceGroupIds : " + invoiceGroupIds);
		return invoiceDao.getInvoiceGroupsStatus(invoiceGroupIds);	
	}

	@Override
	public void updateInvoiceGroupsStatus(List<Long> invoiceGroupIds) throws Exception {
		logger.info("GtnCalculationServiceImpl -> updateInvoiceGroupsStatus");
		gtnCalculationDao.updateInvoiceGroupStatus(invoiceGroupIds);
	}

	@Override
	public List<Long> getInvoiceGroupIdsByProcessStatus(List<Long> invoiceGroupIds){
		logger.info("GtnCalculationServiceImpl -> getInvoiceGroupIdsByProcessStatus");
		invoiceGroupIds = gtnCalculationDao.getInvoiceGroupIdsByProcessStatus(invoiceGroupIds);
		return invoiceGroupIds;	
		
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public int setIsReadyToPrint(Long invoiceGroupId, Integer bankId) {
		int readyToPrint = gtnCalculationDao.setIsReadyToPrint(invoiceGroupId, bankId);
		invoiceGroupService.sendEventOnInvoiceGroupChange(invoiceGroupId);
		return readyToPrint;
	}
	
	@Override
	public List<TaxOverrideAmountDto> getTaxOverrideAmountList(Long invoiceGroupId) {
		return gtnCalculationDao.getTaxOverrideAmountList(invoiceGroupId);
	}
	
	@Override
	public List<GtnCalculatedTaxData> taxOverrideChanges (GtnGrossData gtnData, Long invoiceGroupId) {		
		List<GtnCalculatedTaxData> calculatedTaxes = gtnData.getCalculatedTaxList();
		List<TaxOverrideAmountDto> taxOverrideList = gtnData.getTaxOverrideAmountList();
		for (GtnCalculatedTaxData eorTaxList : calculatedTaxes) {
			for(TaxOverrideAmountDto taxOverrideAmount : taxOverrideList) {
				if(CommonUtil.nullCheck(eorTaxList.getTaxId()).equals(taxOverrideAmount.getTaxType()) && CommonUtil.nullCheck(taxOverrideAmount.getTaxOverrideAmount()) != BigDecimal.ZERO.setScale(2)) {
					if(CommonUtil.nullCheck(taxOverrideAmount.getTcTaxOverrideId()) != 0) {
						TaxOverride taxOverrideTable = null;
						taxOverrideTable = commonDao.getEntityById(TaxOverride.class, taxOverrideAmount.getTcTaxOverrideId());
						taxOverrideTable.setGtnTaxAmount(eorTaxList.getTaxAmount()); 
						try {
							hourTimecardDao.saveOrUpdateTaxOverrideAmount(taxOverrideTable);
						} catch (Exception e) {
							// TODO Auto-generated catch block
							commonDao.saveAPILog("GtnCalculationServiceImpl", "GTN", "Exception Message : "+ ExceptionUtils.getStackTrace(e), null);
						}
					}					
					if(CommonUtil.nullCheck(eorTaxList.getTaxId()).equals("42-000-0000-SIT-000")) {
						if(taxOverrideAmount.getTaxOverrideAmount().compareTo(eorTaxList.getTaxAmount()) >= 0) {
							eorTaxList.setTaxAmount(taxOverrideAmount.getTaxOverrideAmount());
						}else {
							eorTaxList.setTaxAmount(eorTaxList.getTaxAmount());
							this.saveInvoiceMessage(invoiceGroupId, "GTN-EORTAX", ApplicationConstants.WARNING, gtnData.getUpdateUser(), "Employee - " + gtnData.getLastName() +","+ gtnData.getFirstName()+" | "+"SSN: " + gtnData.getSsn().replace(gtnData.getSsn().substring(0, 5), "XXX-XX-") + " - Pennsylvania State Tax was not overriden");
						}
					} else if(CommonUtil.nullCheck(eorTaxList.getTaxId()).equals("36-000-975772-CITY-000")) {
						if(taxOverrideAmount.getTaxOverrideAmount().compareTo(eorTaxList.getTaxAmount()) >= 0) {
							eorTaxList.setTaxAmount(taxOverrideAmount.getTaxOverrideAmount());
						}else {
							eorTaxList.setTaxAmount(eorTaxList.getTaxAmount());
							this.saveInvoiceMessage(invoiceGroupId, "GTN-EORTAX", ApplicationConstants.WARNING, gtnData.getUpdateUser(), "Employee - " + gtnData.getLastName() +","+ gtnData.getFirstName()+" | "+"SSN: " + gtnData.getSsn().replace(gtnData.getSsn().substring(0, 5), "XXX-XX-") + " - New York City Tax was not overriden");
						}
					} else {
						eorTaxList.setTaxAmount(taxOverrideAmount.getTaxOverrideAmount());
					}					
				}				
			}			
		}
		return calculatedTaxes;
	}

	public void saveHomePlanContractPaidEmployees(HomePlanContractPaidEmployees homePlanContractPaidEmployees) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		logger.info("GtnCalculationServiceImpl -> saveHomePlanContractPaidEmployees eor employee id "+homePlanContractPaidEmployees.getEorEmployeeId()+" union local id "+homePlanContractPaidEmployees.getUnionLocalId());
		try {
			gtnCalculationDao.saveHomePlanContractPaidEmployees(homePlanContractPaidEmployees);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName,"catch block"," Parmname  : eor employee id "+homePlanContractPaidEmployees.getEorEmployeeId()+" union local id "+homePlanContractPaidEmployees.getUnionLocalId()+"Exception Message : "+ ExceptionUtils.getStackTrace(e),homePlanContractPaidEmployees.getCreatedBy()+"");
			throw e;
		}
	}

	public List<HomePlanContractPaidEmployeesDto> getHomePlanContractPaidEmployeesByInvoiceGroupId(String invoiceGroupIds) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		logger.info("GtnCalculationServiceImpl -> getHomePlanContractPaidEmployeesByInvoiceGroupId " + invoiceGroupIds);
		try{
			return gtnCalculationDao.getHomePlanContractPaidEmployeesByInvoiceGroupId(invoiceGroupIds);
			}catch(Exception e) {
			commonDao.saveAPILog(methodName,"catch block"," Parmname  : invoice group ids "+invoiceGroupIds+"Exception Message : "+ ExceptionUtils.getStackTrace(e),"");
			throw e;
		}
	}

	@Override
	public boolean isCustomException(Long invoiceGroupId) throws Exception {
		logger.info("isCustomException - Started"+" invoiceGroupId : " + invoiceGroupId);
		return gtnCalculationDao.isCustomException(invoiceGroupId);
	}

	@Override
	public List<GtnFcrBCRData> getBillingFcrBCRList(Long invoiceGroupId, String payDate) {
		logger.info("getBillingFcrBCRList - Started");
		return gtnCalculationDao.getBillingFcrBCRList(invoiceGroupId, payDate);
	}


}
