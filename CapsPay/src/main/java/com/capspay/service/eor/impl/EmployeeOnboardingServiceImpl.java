package com.capspay.service.eor.impl;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EmployeeOnboardingDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.ExternalRequestDto;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.*;
import com.capspay.model.eor.EorEmployeeCurrentW4Federal;
import com.capspay.model.eor.EorEmployeeMailingAddress;
import com.capspay.model.eor.EorEmployeeMaster;
import com.capspay.model.eor.EorEmployeePermanentAddress;
import com.capspay.model.projects.PayrollInput;
import com.capspay.service.client.ClientService;
import com.capspay.service.common.CommonService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.common.NoteService;
import com.capspay.service.eor.EmployeeOnboardingService;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.symmetry.SymmetryAddressVerificationService;
import com.capspay.service.symmetry.impl.AddressVerificationData;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.FileStatusEnum;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.util.*;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

import static com.capspay.utils.ApplicationConstants.TIMECARD_REVIEW;

@Service(value = "employeeOnboardingService")
@Transactional
public class EmployeeOnboardingServiceImpl extends ConcurrencyControllServiceUtility implements EmployeeOnboardingService {

    @Autowired
    EorEmployeeDao eorEmployeeDao;

    @Autowired
    EmployeeOnboardingDao employeeOnboardingDao;

    @Autowired
    SymmetryAddressVerificationService addressVerificationService;

    @Autowired
    CommonService commonService;

    @Autowired
    EorEmployeeService eorEmployeeService;

    @Autowired
    CommonDao commonDao;

    @Autowired
    BatchDao batchDao;

    @Autowired
    PayrollInputDao payrollInputDao;

    @Autowired
    TimecardDao timecardDao;

    @Autowired
    NoteService noteService;

    @Autowired
    ClientService clientService;

    public void insertPermanentAddress(EorEmployeeDataDto eorEmployeeDataDto) {

        EorEmployeePermanentAddress eorEmployeePermanentAddress = new EorEmployeePermanentAddress();
        eorEmployeePermanentAddress.setpEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
        eorEmployeePermanentAddress.setpAddressLine1(eorEmployeeDataDto.getpAddressLine1());
        eorEmployeePermanentAddress.setpAddressLine2(eorEmployeeDataDto.getpAddressLine2());
        eorEmployeePermanentAddress.setpEffectiveDate(eorEmployeeDataDto.getpEffectiveDate());
        eorEmployeePermanentAddress.setpAddressType(eorEmployeeDataDto.getpAddressType());
        eorEmployeePermanentAddress.setpCity(eorEmployeeDataDto.getpCity());
        eorEmployeePermanentAddress.setpState(eorEmployeeDataDto.getpState());
        eorEmployeePermanentAddress.setpCountry(eorEmployeeDataDto.getpCountry());
        eorEmployeePermanentAddress.setpZip(eorEmployeeDataDto.getpZip());
        eorEmployeePermanentAddress.setpIsLatest(1);
        eorEmployeePermanentAddress.setpUpdateUser(eorEmployeeDataDto.getUpdateUser());
        eorEmployeePermanentAddress.setpUpdateDatetime(new Date());
        eorEmployeePermanentAddress.setpDeleted(0);
        this.eorEmployeeDao.saveOrUpdateEorEmployeePermanentAddress(eorEmployeePermanentAddress);
    }

    public void insertMailingAddress(EorEmployeeDataDto eorEmployeeDataDto) {

        EorEmployeeMailingAddress eorEmployeeMailingAddress = new EorEmployeeMailingAddress();
        eorEmployeeMailingAddress.setMailingEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
        eorEmployeeMailingAddress.setMailingAddressLine1(eorEmployeeDataDto.getMailingAddressLine1());
        eorEmployeeMailingAddress.setMailingAddressLine2(eorEmployeeDataDto.getMailingAddressLine2());
        eorEmployeeMailingAddress.setMailingAddressType(eorEmployeeDataDto.getMailingAddressType());
        eorEmployeeMailingAddress.setMailingEffectiveDate(eorEmployeeDataDto.getMailingEffectiveDate());
        eorEmployeeMailingAddress.setMailingCity(eorEmployeeDataDto.getMailingCity());
        eorEmployeeMailingAddress.setMailingState(eorEmployeeDataDto.getMailingState());
        eorEmployeeMailingAddress.setMailingCountry(eorEmployeeDataDto.getMailingCountry());
        eorEmployeeMailingAddress.setMailingZip(eorEmployeeDataDto.getMailingZip());
        eorEmployeeMailingAddress.setMailingIsLatest(1);
        eorEmployeeMailingAddress.setMailingUpdateUser(eorEmployeeDataDto.getUpdateUser());
        eorEmployeeMailingAddress.setMailingUpdateDatetime(new Date());
        eorEmployeeMailingAddress.setMailingIsMailingActive(1);
        eorEmployeeMailingAddress.setMailingDeleted(0);
        this.eorEmployeeDao.saveOrUpdateEorEmployeeMailingAddress(eorEmployeeMailingAddress);
    }

    public void insertW4Fed(EorEmployeeDataDto eorEmployeeDataDto) {
        DateFormat df = new SimpleDateFormat(ApplicationConstants.HOUR_TIME_SECOUND_FORMATE);
        Date today = Calendar.getInstance().getTime();
        String effectiveDate = df.format(today);
        EorEmployeeCurrentW4Federal eorEmployeeCurrentW4Federal = new EorEmployeeCurrentW4Federal();
        eorEmployeeCurrentW4Federal.setCurrentW4FedEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
        eorEmployeeCurrentW4Federal.setCurrentW4FederalFilingStatus(eorEmployeeDataDto.getCurrentW4FederalFilingStatus());
        eorEmployeeCurrentW4Federal.setCurrentW4FederalEffectiveDate(effectiveDate);
        eorEmployeeCurrentW4Federal.setCurrentW4FederalExtraWithholding(eorEmployeeDataDto.getCurrentW4FederalExtraWithholding());
        eorEmployeeCurrentW4Federal.setCurrentW4FederalIsFwtExempt(eorEmployeeDataDto.getCurrentW4FederalIsFwtExempt());
        eorEmployeeCurrentW4Federal.setCurrentW4FederalExemptExpiry(eorEmployeeDataDto.getCurrentW4FederalExemptExpiry());
        eorEmployeeCurrentW4Federal.setCurrentW4FederalIsSuiResState(0);
        eorEmployeeCurrentW4Federal.setCurrentW4FederalIsSpecifySuiState(0);
        eorEmployeeCurrentW4Federal.setCurrentW4FederalSuiState(eorEmployeeDataDto.getCurrentW4FederalSuiState());
        eorEmployeeCurrentW4Federal.setCurrentW4FederalIsIrsStatusLock(0);
        eorEmployeeCurrentW4Federal.setCurrentW4FederalUpdateDatetime(new Date());
        eorEmployeeCurrentW4Federal.setCurrentW4FederalCreateDatetime(new Date());
        eorEmployeeCurrentW4Federal.setCurrentW4FederalUpdateCount(0);
        eorEmployeeCurrentW4Federal.setCurrentW4FederalUpdateUser(eorEmployeeDataDto.getUpdateUser());
        eorEmployeeCurrentW4Federal.setCurrentW4FederalDeleted(0);
        eorEmployeeCurrentW4Federal.setCurrentW4FederalIsLatest(1);
        eorEmployeeCurrentW4Federal.setIsCurrentW4Federal(1);
        eorEmployeeCurrentW4Federal.setCurrentW4FederalNumAllowances(null);
        eorEmployeeCurrentW4Federal.setCurrentW4FederalIsMultipleJobs(eorEmployeeDataDto.getCurrentW4FederalIsMultipleJobs());
        eorEmployeeCurrentW4Federal.setCurrentW4FederalDependentAmounts(eorEmployeeDataDto.getCurrentW4FederalDependentAmounts());
        eorEmployeeCurrentW4Federal.setCurrentW4FederalOtherIncome(eorEmployeeDataDto.getCurrentW4FederalOtherIncome());
        eorEmployeeCurrentW4Federal.setCurrentW4FederalDeductions(eorEmployeeDataDto.getCurrentW4FederalDeductions());
        this.eorEmployeeDao.saveOrUpdateEorEmployeeCurrentW4Federal(eorEmployeeCurrentW4Federal);
    }
    public String i9EmployeeValidation(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
        String errorMsg = "";
        Boolean dobCheck = eorEmployeeDataDto.getEorEmployeeId() == null ? true : "IPCP".equalsIgnoreCase(eorEmployeeDataDto.getSource()) ? false  : true;

        errorMsg = CommonUtil.checkSSNIsValidOrNot(eorEmployeeDataDto.getSsn());

        if(StringUtils.isBlank(eorEmployeeDataDto.getFirstName())) {
            errorMsg += errorMsg.length()>0 ? " | 'firstName' is a required field" : "'firstName' is a required field" ;
        }else if (!Pattern.matches("^[-_a-zA-Z.\\-']+(\\s+[-_a-zA-Z.\\-']+)*$", eorEmployeeDataDto.getFirstName().trim())) {
            errorMsg += errorMsg.length()>0 ? " | 'firstName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" : "'firstName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" ;
        }

        if(StringUtils.isBlank(eorEmployeeDataDto.getLastName())){
            errorMsg += errorMsg.length()>0 ? " | 'lastName' is a required field" : "'lastName' is a required field" ;
        }else if (!Pattern.matches("^[-_a-zA-Z.\\-\']+(\\s+[-_a-zA-Z.\\-\']+)*$", eorEmployeeDataDto.getLastName().trim())) {
            errorMsg += errorMsg.length()>0 ? " | 'lastName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" : "'lastName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" ;
        }

        if(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMiddleInitial()).length()>2){
            errorMsg += errorMsg.length()>0 ? " | 'Middle Initial' shouldn't exceed two characters" : "'Middle Initial' shouldn't exceed two characters" ;
            eorEmployeeDataDto.setMiddleInitial(eorEmployeeDataDto.getMiddleInitial().substring(0, 2));
        }
        if(!CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMiddleInitial()).isEmpty()){
            if(!Pattern.matches("^[-_a-zA-Z.\\-\']+(\\s+[-_a-zA-Z.\\-\']+)*$", CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMiddleInitial()))) {
                errorMsg += errorMsg.length()>0 ? " | 'Middle Initial' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" : "'Middle Initial' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" ;
            }
        }

        if(StringUtils.isBlank(eorEmployeeDataDto.getGender())) {
            errorMsg += errorMsg.length()>0 ? " | 'Gender' is a required field" : "'Gender' is a required field" ;
        }else if (!Pattern.matches("[M|F|N]", eorEmployeeDataDto.getGender().trim())) {
            errorMsg += errorMsg.length()>0 ? " | 'Gender' can accept only M or F or N" : "Gender' can accept only M or F or N" ;
        }

        if(StringUtils.isBlank(eorEmployeeDataDto.getCitizenStatus())) {
            errorMsg += errorMsg.length()>0 ? " | 'citizenStatus' is a required field" : "'citizenStatus' is a required field" ;
        }else {
            if (!Pattern.matches("C|G|A|N", eorEmployeeDataDto.getCitizenStatus())) {
                errorMsg += errorMsg.length()>0 ? " | 'Invalid 'citizenStatus'" : "Invalid 'citizenStatus'" ;
            }else if ((eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C") || eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("G"))
                    && eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("W2") && eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP")) {
                errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp" : "The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp";
            }else if(eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("A") && !eorEmployeeDataDto.getEmployeeType().startsWith("NRA")) {
                errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Non-Res Alien start with 'NRA...'" : "The only valid Employee Types for a Non-Res Alien start with 'NRA...'";
            }
        }
        if(StringUtils.isBlank(eorEmployeeDataDto.getEmployeeStatus())) {
            errorMsg += errorMsg.length()>0 ? " | 'employeeStatus' is a required field" : "'employeeStatus' is a required field" ;
        }else if (!Pattern.matches("A|N|I|T|D|P", eorEmployeeDataDto.getEmployeeStatus().trim())) {
            errorMsg += errorMsg.length()>0 ? " | Invalid 'employeeStatus' " : "Invalid 'employeeStatus'" ;
        }else if(Pattern.matches("T", eorEmployeeDataDto.getEmployeeStatus().trim()) && StringUtils.isBlank(eorEmployeeDataDto.getTermDate())){
            errorMsg += errorMsg.length()>0 ? " | You must have a valid 'Term Date' if Employee Status is Terminated" : "You must have a valid 'Term Date' if Employee Status is Terminated" ;
        }
        if(StringUtils.isBlank(eorEmployeeDataDto.getEmployeeType())) {
            errorMsg += errorMsg.length()>0 ? " | 'employeeType' is a required field" : "'employeeType' is a required field" ;
        }else {
            List<EmployeeTypeComboDto> lstEmpType = commonService.getEmployeeTypeComboList();
            if(lstEmpType.stream().filter(emp -> emp.getEmployeeType().equals(eorEmployeeDataDto.getEmployeeType()))
                    .collect(Collectors.toList()).size() == 0 ) {
                errorMsg += errorMsg.length()>0 ? " | Invalid 'employeeStatus'" : "Invalid 'employeeStatus'" ;
            }else {
                if(!StringUtils.isBlank(eorEmployeeDataDto.getSsn()) && !StringUtils.isBlank(eorEmployeeDataDto.getCitizenStatus())){
                    if (eorEmployeeDataDto.getEmployeeType().startsWith("NRA") && StringUtils.isBlank(eorEmployeeDataDto.getNraExpiryDate())) {
                        errorMsg += errorMsg.length()>0 ? " | 'NRA Expiry Date should be specified for NRA Employees" : "NRA Expiry Date should be specified for NRA Employees" ;
                    }else if((eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C") || eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("G"))
                            && !(eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("W2") || eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP"))){
                        errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp'" : "The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp'";
                    }
                    else if (eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("N") && !(eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP")
                            || eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("FOR"))) {
                        errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Non-Citizen is 'Corp' or 'Foreigner'" : "The only valid Employee Types for a Non-Citizen is 'Corp' or 'Foreigner'";
                    }
                    else if (eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("A") && !eorEmployeeDataDto.getEmployeeType().startsWith("NRA")) {
                        errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Non-Res Alien start with 'NRA..." : "The only valid Employee Types for a Non-Res Alien start with 'NRA...";
                    }
                }

            }
        }

        if(StringUtils.isBlank(eorEmployeeDataDto.getpAddressLine1())) {
            errorMsg += errorMsg.length()>0 ? " | 'AddressLine1' is a required field" : "'AddressLine1' is a required field" ;
        }else if(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpAddressLine1()).length()>50) {
            if(eorEmployeeDataDto.getEorEmployeeId() != null) {
                errorMsg += errorMsg.length()>0 ? " | 'AddressLine1' shouldn't exceed fifty characters" : "'AddressLine1' shouldn't exceed fifty characters" ;
            }
            eorEmployeeDataDto.setpAddressLine1(eorEmployeeDataDto.getpAddressLine1().substring(0, 50));
        }

        if(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpAddressLine2()).length()>50) {
            if(eorEmployeeDataDto.getEorEmployeeId() != null) {
                errorMsg += errorMsg.length()>0 ? " | 'AddressLine2' shouldn't exceed fifty characters" : "'AddressLine2' shouldn't exceed fifty characters" ;
            }
            eorEmployeeDataDto.setpAddressLine2(eorEmployeeDataDto.getpAddressLine2().substring(0, 50));
        }

        if(StringUtils.isBlank(eorEmployeeDataDto.getpCity())) {
            errorMsg += errorMsg.length()>0 ? " | 'City' is a required field" : "'City' is a required field" ;
        }else if(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCity()).length()>50) {
            if(eorEmployeeDataDto.getEorEmployeeId() != null) {
                errorMsg += errorMsg.length()>0 ? " | 'City' shouldn't exceed fifty characters" : "'City' shouldn't exceed fifty characters" ;
            }
            eorEmployeeDataDto.setpCity(eorEmployeeDataDto.getpCity().substring(0, 50));
        }

        if(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpState()).length()>2){
            if(eorEmployeeDataDto.getEorEmployeeId() != null) {
                errorMsg += errorMsg.length()>0 ? " | 'State' shouldn't exceed two characters" : "'State' shouldn't exceed two characters" ;
            }
            String iso = employeeOnboardingDao.getIsoByCountry(eorEmployeeDataDto.getpState());
            if(iso != null && !iso.equalsIgnoreCase("US")) {
                eorEmployeeDataDto.setpCountry(iso);
                eorEmployeeDataDto.setpState("");
            }else {
                eorEmployeeDataDto.setpState(eorEmployeeDataDto.getpState().substring(0, 2));
            }
        }

        if(StringUtils.isBlank(eorEmployeeDataDto.getpCountry())) {
            errorMsg += errorMsg.length()>0 ? " | 'Country' is a required field" : "'Country' is a required field" ;
        }else if(eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US") && StringUtils.isBlank(eorEmployeeDataDto.getpState())){
            errorMsg += errorMsg.length()>0 ? " | 'State' is a required field" : "'State' is a required field" ;
        }else if(eorEmployeeDataDto.getpCountry().length()>2) {
            String iso = employeeOnboardingDao.getIsoByCountry(eorEmployeeDataDto.getpCountry());
            if(iso != null) {
                eorEmployeeDataDto.setpCountry(iso);
            }else {
                eorEmployeeDataDto.setpCountry("");
            }
        }

        if(StringUtils.isBlank(eorEmployeeDataDto.getpZip())) {
            errorMsg += errorMsg.length()>0 ? " | 'Zip' is a required field" : "'Zip' is a required field" ;		//2
        }else if(eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US")&&(eorEmployeeDataDto.getpZip().length() < 5 || (eorEmployeeDataDto.getpZip().contains("-") ? !Pattern.matches("^\\d{5}$", eorEmployeeDataDto.getpZip().split("-")[0]) : !Pattern.matches("^\\d{5,}$", eorEmployeeDataDto.getpZip())))){
            errorMsg += errorMsg.length()>0 ? " | Zip code should be at least of 5 digits" : "Zip code should be at least of 5 digits";
        }
        if(!StringUtils.isBlank(eorEmployeeDataDto.getpCountry())
                && (eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US") || eorEmployeeDataDto.getpCountry().equalsIgnoreCase("USA"))
                && (eorEmployeeDataDto.getpZip().contains("-") ? !Pattern.matches("^\\d{5}-\\d{4}$", eorEmployeeDataDto.getpZip()) :
                !Pattern.matches("^\\d{5,}$", eorEmployeeDataDto.getpZip()))){
            //&& (!Pattern.matches("^\\d{5}$", eorEmployeeDataDto.getpZip()) || !Pattern.matches("^\\d{5}-\\d{4}$", eorEmployeeDataDto.getpZip()))) {
            errorMsg += errorMsg.length()>0 ? " | Zip is not valid for "+eorEmployeeDataDto.getpCountry() : "Zip is not valid for "+eorEmployeeDataDto.getpCountry();
        }

        if(StringUtils.isBlank(eorEmployeeDataDto.getBirthDate())) {
            //errorMsg += errorMsg.length()>0 ? " | 'birthDate' is a required field" : "'birthDate' is a required field" ;
            Calendar cal = Calendar.getInstance();
            SimpleDateFormat sdf = new SimpleDateFormat(ApplicationConstants.DATE_FORMAT);
            cal.add(Calendar.YEAR, -99); // to get previous year add -1
            cal.set(Calendar.MONTH, 0);
            cal.set(Calendar.DATE, 1);
            Date nextYear = cal.getTime();
            String strDate = sdf.format(nextYear);
            eorEmployeeDataDto.setBirthDate(strDate);
        }else if(dobCheck) {
            boolean invalidBirthDate = CommonUtil.birthDateCheckForHundredYears(eorEmployeeDataDto.getBirthDate());
            if(invalidBirthDate) {
                errorMsg += errorMsg.length()>0 ? " | Please enter a valid 'birthDate'" : "Please enter a valid 'birthDate'" ;
            }
        }

        if(CommonUtil.nullCheck(eorEmployeeDataDto.getEmployeeTypeId())==0){
            errorMsg += errorMsg.length()>0 ? "|" +ApplicationConstants.Empty_EmployeeTypeID : ApplicationConstants.Empty_EmployeeTypeID ;
        }else {
            String employeeType = EmployeeType.getEmployeeType(eorEmployeeDataDto.getEmployeeTypeId());
            if(!CommonUtil.emptyIfNullOrLiteralNull(employeeType).equalsIgnoreCase(eorEmployeeDataDto.getEmployeeType())) {
                errorMsg += errorMsg.length()>0 ? " | 'employeeType' is not matching" : "'employeeType' is not matching" ;
            }
        }

        if(CommonUtil.nullCheck(eorEmployeeDataDto.getUpdateUser()) == 0) {
            errorMsg += errorMsg.length()>0 ? " | 'updateUser' is a required field, please update with relavant user ID" : "'updateUser' is a required field, please update with relavant user ID";
        }
        if(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getSource()).isEmpty()) {
            errorMsg += errorMsg.length()>0 ? " | 'Source' cannot be null/empty" : "'Source' cannot be null/empty" ;
        }
        //Validation for corp
        if(!StringUtils.isBlank(eorEmployeeDataDto.getEmployeeType()) && eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP") && eorEmployeeDataDto.getEorEmployeeCorporationDto()!=null) {
            EorEmployeeCorporationDto eorEmployeeCorporationDto= eorEmployeeDataDto.getEorEmployeeCorporationDto();
            eorEmployeeCorporationDto.setSource(eorEmployeeDataDto.getSource());
            eorEmployeeService.validateEorEmployeeCorpData(eorEmployeeCorporationDto);
        }
        return errorMsg;
    }

    public String w4EmployeeValidation(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
        String errorMsg = "";

        errorMsg = CommonUtil.checkSSNIsValidOrNot(eorEmployeeDataDto.getSsn());

        if(!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getFirstName()))) {
            if (!Pattern.matches("^[-_a-zA-Z.\\-']+(\\s+[-_a-zA-Z.\\-']+)*$", eorEmployeeDataDto.getFirstName().trim())) {
                errorMsg += errorMsg.length()>0 ? " | 'firstName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" : "'firstName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" ;
            }
        }
        if(!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getLastName()))) {
            if (!Pattern.matches("^[-_a-zA-Z.\\-\']+(\\s+[-_a-zA-Z.\\-\']+)*$", eorEmployeeDataDto.getLastName().trim())) {
                errorMsg += errorMsg.length()>0 ? " | 'lastName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" : "'lastName' can accept only characters A-Z , '-' , '.' and ' '  '''  '\"'" ;
            }
        }
        if (!Pattern.matches("A|N|I|T|D|P", eorEmployeeDataDto.getEmployeeStatus().trim())) {
            errorMsg += errorMsg.length()>0 ? " | Invalid 'employeeStatus' " : "Invalid 'employeeStatus'" ;
        }else if(Pattern.matches("T", eorEmployeeDataDto.getEmployeeStatus().trim()) && StringUtils.isBlank(eorEmployeeDataDto.getTermDate())){
            errorMsg += errorMsg.length()>0 ? " | You must have a valid 'Term Date' if Employee Status is Terminated" : "You must have a valid 'Term Date' if Employee Status is Terminated" ;
        }
        if(StringUtils.isBlank(eorEmployeeDataDto.getEmployeeType())) {
            errorMsg += errorMsg.length()>0 ? " | 'employeeType' is a required field" : "'employeeType' is a required field" ;
        }else {
            List<EmployeeTypeComboDto> lstEmpType = commonService.getEmployeeTypeComboList();
            if(lstEmpType.stream().filter(emp -> emp.getEmployeeType().equals(eorEmployeeDataDto.getEmployeeType()))
                    .collect(Collectors.toList()).size() == 0 ) {
                errorMsg += errorMsg.length()>0 ? " | Invalid 'employeeStatus'" : "Invalid 'employeeStatus'" ;
            }else {
                if(!StringUtils.isBlank(eorEmployeeDataDto.getSsn()) && !StringUtils.isBlank(eorEmployeeDataDto.getCitizenStatus())){
                    if (eorEmployeeDataDto.getEmployeeType().startsWith("NRA") && StringUtils.isBlank(eorEmployeeDataDto.getNraExpiryDate())) {
                        errorMsg += errorMsg.length()>0 ? " | 'NRA Expiry Date should be specified for NRA Employees" : "NRA Expiry Date should be specified for NRA Employees" ;
                    }else if((eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C") || eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("G"))
                            && !(eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("W2") || eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP"))){
                        errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp'" : "The only valid Employee Types for a Citizen or Green Card are 'W2' or 'Corp'";
                    }
                    else if (eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("N") && !(eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("CORP")
                            || eorEmployeeDataDto.getEmployeeType().equalsIgnoreCase("FOR"))) {
                        errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Non-Citizen is 'Corp' or 'Foreigner'" : "The only valid Employee Types for a Non-Citizen is 'Corp' or 'Foreigner'";
                    }
                    else if (eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("A") && !eorEmployeeDataDto.getEmployeeType().startsWith("NRA")) {
                        errorMsg += errorMsg.length()>0 ? " | The only valid Employee Types for a Non-Res Alien start with 'NRA..." : "The only valid Employee Types for a Non-Res Alien start with 'NRA...";
                    }
                }

            }
        }

        if(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingAddressLine1()).length()>50) {
            eorEmployeeDataDto.setMailingAddressLine1(eorEmployeeDataDto.getMailingAddressLine1().substring(0, 50));
        }

        if(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingAddressLine2()).length()>50) {
            eorEmployeeDataDto.setMailingAddressLine2(eorEmployeeDataDto.getMailingAddressLine2().substring(0, 50));
        }

        if(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingCity()).length()>50) {
            eorEmployeeDataDto.setMailingCity(eorEmployeeDataDto.getMailingCity().substring(0, 50));
        }
        if(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingState()).length()>2) {
            eorEmployeeDataDto.setMailingState(eorEmployeeDataDto.getMailingState().substring(0, 2));
        }
        if(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingZip()).length()>10) {
            eorEmployeeDataDto.setMailingZip(eorEmployeeDataDto.getMailingZip().substring(0, 10));
        }
        if(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingCountry()).length()>2) {
            String iso = employeeOnboardingDao.getIsoByCountry(eorEmployeeDataDto.getMailingCountry());
            if(iso != null) {
                eorEmployeeDataDto.setMailingCountry(iso);
            }else {
                eorEmployeeDataDto.setMailingCountry("");
            }
        }

        if(StringUtils.isBlank(eorEmployeeDataDto.getBirthDate())) {
            Calendar cal = Calendar.getInstance();
            SimpleDateFormat sdf = new SimpleDateFormat(ApplicationConstants.DATE_FORMAT);
            cal.add(Calendar.YEAR, -99); // to get previous year add -1
            cal.set(Calendar.MONTH, 0);
            cal.set(Calendar.DATE, 1);
            Date nextYear = cal.getTime();
            String strDate = sdf.format(nextYear);
            eorEmployeeDataDto.setBirthDate(strDate);
        }

        if(CommonUtil.nullCheck(eorEmployeeDataDto.getEmployeeTypeId())==0){
            errorMsg+= ApplicationConstants.Empty_EmployeeTypeID;
        }
        if(CommonUtil.nullCheck(eorEmployeeDataDto.getUpdateUser()) == 0) {
            errorMsg += errorMsg.length()>0 ? " | 'updateUser' is a required field, please update with relavant user ID" : "'updateUser' is a required field, please update with relavant user ID";
        }
        if(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getSource()).isEmpty()) {
            errorMsg += errorMsg.length()>0 ? " | 'Source' cannot be null/empty" : "'Source' cannot be null/empty" ;
        }
        return errorMsg;
    }

    public String w9EmployeeValidation(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
        String errorMsg = "";
        errorMsg = i9EmployeeValidation(eorEmployeeDataDto);
        EorEmployeeCorporationDto eorEmployeeCorporationDto = eorEmployeeDataDto.getEorEmployeeCorporationDto();

        if(eorEmployeeCorporationDto!=null) {
            if(StringUtils.isBlank(eorEmployeeCorporationDto.getFedId())) {
                errorMsg += errorMsg.length()>0 ? " | 'fedId' is a required field" : "'fedId' is a required field";
            }else {
                if(!Pattern.matches("^\\d{9}$", eorEmployeeCorporationDto.getFedId())) {
                    errorMsg += errorMsg.length()>0 ? " | The Federal Registration Id must be nine(9) digits" : "The Federal Registration Id must be nine(9) digits";
                }
            }
            if(!"".equals(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeCorporationDto.getPhone1())) && eorEmployeeCorporationDto.getPhone1().length() > 20) {
                errorMsg += errorMsg.length() > 0 ? " | Corporate Phone1 must not exceed 20 characters" : "Corporate Phone1 must not exceed 20 characters";
            }

            if(StringUtils.isBlank(eorEmployeeCorporationDto.getCorpName())) {
                errorMsg += errorMsg.length()>0 ? " | 'corpName' is a required field" : "'corpName' is a required field";
            }

            if(!StringUtils.isBlank(eorEmployeeCorporationDto.getCountry())
                    && eorEmployeeCorporationDto.getCountry().equalsIgnoreCase("US") ) {

                if(!StringUtils.isBlank(eorEmployeeCorporationDto.getZip()) &&
                        (eorEmployeeCorporationDto.getZip().length() < 5
                                || (eorEmployeeCorporationDto.getZip().contains("-") ?
                                !Pattern.matches("^\\d{5}$", eorEmployeeCorporationDto.getZip().split("-")[0]) :
                                !Pattern.matches("^\\d{5,}$", eorEmployeeCorporationDto.getZip())))){
                    errorMsg += errorMsg.length()>0 ? " |  Corporation  Zip code should be at least of 5 digits" : " Corporation  Zip code should be at least of 5 digits";
                }

                if(eorEmployeeCorporationDto.getCountry().equalsIgnoreCase("CA")
                        && StringUtils.isBlank(eorEmployeeCorporationDto.getState())) {
                    errorMsg += errorMsg.length()>0 ? " | Corporate state must not be blank" : "Corporate state must not be blank";
                }
            }

        }else {
            errorMsg += errorMsg.length()>0 ? " | Corporation data required when employee type is corp":"Corporation data required when employee type is corp";
        }

        if(eorEmployeeCorporationDto.getIsSameAsMailingAddress() != null && eorEmployeeCorporationDto.getIsSameAsMailingAddress()==1
                && eorEmployeeCorporationDto.getIsActive() != null && eorEmployeeCorporationDto.getIsActive() == 0){

            errorMsg += errorMsg.length()>0 ? "Mailing Address cannot be inactivated when Corp tab is using 'Same as Mailing Address'" : "Mailing Address cannot be inactivated when Corp tab is using 'Same as Mailing Address'";
        }
        return errorMsg;
    }

    @Override
    public EorEmployeeMappingDataDto createEmployee(EmployeeFormDataDto employeeFormDataDto, PayrollInput payrollInput, String isDraft) throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
        W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
        PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
        EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
        EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
        NoteDto noteDto = new NoteDto();
        DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss.SSS");
        // Get the date today using Calendar object.
        Date today = Calendar.getInstance().getTime();
        String effectiveDate = df.format(today);
        String source = "", ssnCheck = "", employeeType = "", firstName = "", lastName = "", employeeFormType = "", errMsg = "", employeeStatus = "", fileKeys = "", sourceValue = "", capspayTrackingId = "", fileNameAndPageNo = "";
        Integer user = 0, eorId = 0, employeeTypeId = 0, fileInputId = 0;
        Boolean isEmployeeExists = true;
        if (i9FormData != null || w4FormData != null) {
            source = i9FormData != null ? i9FormData.getSource() : w4FormData.getSource();
            ssnCheck = i9FormData != null ? i9FormData.getSsn() : w4FormData.getSsn();
            employeeType = i9FormData != null ? i9FormData.getEmployeeType() : w4FormData.getEmployeeType();
            eorId = i9FormData != null ? i9FormData.getEorId() : w4FormData.getEorId();
            user = i9FormData != null ? CommonUtil.nullCheck(i9FormData.getUpdateUser()) : CommonUtil.nullCheck(w4FormData.getUpdateUser());
            employeeTypeId = i9FormData != null ? i9FormData.getEmployeeTypeId() : w4FormData.getEmployeeTypeId();
            employeeStatus = i9FormData != null ? CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getEmployeeStatus()) : "";
            if (i9FormData != null) {
                firstName = ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getFirstName())) ? "" : i9FormData.getFirstName().toUpperCase();
                lastName = ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getLastName())) ? "" : i9FormData.getLastName().toUpperCase();
                employeeFormType = "Create I9 Employee";
            } else {
                firstName = ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getFirstName())) ? "" : w4FormData.getFirstName().toUpperCase();
                lastName = ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getLastName())) ? "" : w4FormData.getLastName().toUpperCase();
                employeeFormType = "Create W4 Employee";
            }
        }
        if (trackingDetailsData != null) {
            capspayTrackingId = trackingDetailsData.getCapspayTrackingId() != null ? trackingDetailsData.getCapspayTrackingId() : trackingDetailsData.getPackageTrackingId();
            sourceValue = trackingDetailsData.getCapspayTrackingId() != null ? FileStatusEnum.Batch.getStatus() : "Package Tracking Id";
            fileKeys = trackingDetailsData.getFileKeys() == null ? ApplicationConstants.EMPTY_STRING : trackingDetailsData.getFileKeys();
            fileNameAndPageNo = trackingDetailsData.getFileName() + " " + trackingDetailsData.getDocumentPageNumbers();
        }
        // convert your data to json
        if (!ApplicationConstants.EMPTY_STRING.equals(fileKeys)) {
            fileInputId = batchDao.getFileInputIdByFileReferenceId(fileKeys, TIMECARD_REVIEW);
        }
        String chkLengthSSN = CommonUtil.emptyIfNullOrLiteralNull(ssnCheck).length() < 9 ? CommonUtil.emptyIfNullOrLiteralNull(ssnCheck) : ssnCheck.substring(5, 9);
        errMsg = CommonUtil.checkSSNIsValidOrNot(ssnCheck);
        if (!ApplicationConstants.EMPTY_STRING.equals(errMsg.trim())) {
            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                batchDao.saveFileReviewLog(fileInputId, employeeFormType + ": " + errMsg + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
            }
            commonDao.saveAPILog(methodName, "CREATE_EMPLOYEE", errMsg + firstName + lastName, user.toString());
            eorEmpMappingDto.setExceptionMessage(errMsg);
            return eorEmpMappingDto;
        }
        if (StringUtils.isBlank(employeeType)) {
            errMsg += errMsg.length() > 0 ? " | 'employeeType' is a required field" : "'employeeType' is a required field";
        }
        if (CommonUtil.nullCheck(employeeTypeId) == 0) {
            errMsg += errMsg.length() > 0 ? " | 'employeeTypeId' is a required field" : "'employeeTypeId' is a required field";
        }
        if (CommonUtil.nullCheck(user) == 0) {
            errMsg += errMsg.length() > 0 ? " | 'updateUser' is a required field, please update with relavant user ID" : "'updateUser' is a required field, please update with relavant user ID";
        }
        if (!ApplicationConstants.EMPTY_STRING.equals(errMsg.trim())) {
            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                batchDao.saveFileReviewLog(fileInputId, employeeFormType + ": " + errMsg + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
            }
            eorEmpMappingDto.setExceptionMessage(errMsg);
            commonDao.saveAPILog(methodName, "CREATE_EMPLOYEE", errMsg + firstName + lastName, user.toString());
            return eorEmpMappingDto;
        }
        //check whether new/existing EOR
        EorEmployeeMappingDataDto eorEmpMappingDto1 = new EorEmployeeMappingDataDto();
        if (CommonUtil.emptyIfNullOrLiteralNull(source).equals("IPCP")) {
            List<Map<String, Object>> eorEmployeeDetails = employeeOnboardingDao.getEorEmployeeDetailsForAutomation(eorId, lastName, firstName, ssnCheck, employeeTypeId, null, null, null, null, null);
            if(eorEmployeeDetails != null && eorEmployeeDetails.size() > 0) {
                for ( Map<String, Object> eorEmployeeData : eorEmployeeDetails ) {
                    if("A".equals(eorEmployeeData.get("Status")) && "A".equalsIgnoreCase(employeeStatus)){ //Active Employee
                        isEmployeeExists = true;
                        eorEmpMappingDto1 = this.updateEmployee(employeeFormDataDto, payrollInput);
                        return eorEmpMappingDto1;
                    }else{
                        isEmployeeExists = false;
                    }
                }
                if(!isEmployeeExists){
                    if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                        batchDao.saveFileReviewLog(fileInputId, employeeFormType + ": Possible duplicate to be verified " + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                    }
                    eorEmpMappingDto1.setExceptionMessage("Employee Already Exists");
                    commonDao.saveAPILog(methodName, "CREATE_EMPLOYEE", "Employee Already Exists | SSN : "+ chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, user.toString());
                    return eorEmpMappingDto1;
                }
            }
        }else {
            eorEmpMappingDto1 = eorEmployeeService.getEorEmployeeMappingData(ssnCheck, eorId, employeeTypeId);
            if (eorEmpMappingDto1 != null) {
                isEmployeeExists = false;
                if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                    batchDao.saveFileReviewLog(fileInputId, employeeFormType + ": Employee Already Exists" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                }
                eorEmpMappingDto1.setExceptionMessage("Employee Already Exists");
                commonDao.saveAPILog(methodName, "CREATE_EMPLOYEE", "Employee Already Exists " + firstName + lastName, user.toString());
                return eorEmpMappingDto1;
            }
        }
        if(isEmployeeExists){
            try {
                if (i9FormData != null) {
                    if (CommonUtil.nullCheck(i9FormData.getIsSkipped()) == 0) {
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, "I9 Create Started" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                        }
                        eorEmployeeDataDto = i9EmployeeDataMapping(employeeFormDataDto, fileInputId);
                        if (CommonUtil.emptyIfNullOrLiteralNull(source).equals("IPCP") && !CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMessage()).isEmpty()) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, "I9 Create Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                            }
                            commonDao.saveAPILog(methodName, "I9 Create Validation | " + capspayTrackingId, eorEmployeeDataDto.getMessage(), user.toString());
                        } else if (!CommonUtil.emptyIfNullOrLiteralNull(source).equals("IPCP") && !CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMessage()).isEmpty()) {
                            eorEmpMappingDto.setExceptionMessage("I9 Create Validation : " + eorEmployeeDataDto.getMessage());
                            commonDao.saveAPILog(methodName, "I9 Create Validation", eorEmployeeDataDto.getMessage(), user.toString());
                            payrollInput.setIsErrored(0);
                            payrollInput.setIsProcessed(1);
                            payrollInput.setUpdatedOn(new Date());
                            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                            return eorEmpMappingDto;
                        }
                        if (CommonUtil.emptyIfNullOrLiteralNull(source).equals("IPCP") && eorEmployeeDataDto.getMessage() != null && eorEmployeeDataDto.getMessage().contains("has the same name and address")) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, "I9 Create Validation : Possible duplicate to be verified (same address) " + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                            }
                            eorEmpMappingDto.setExceptionMessage("I9 Create : has the same name and address with other ssn.");
                            payrollInput.setIsErrored(0);
                            payrollInput.setIsProcessed(1);
                            payrollInput.setUpdatedOn(new Date());
                            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                            return eorEmpMappingDto;
                        }
                        if (!ApplicationConstants.EMPTY_STRING.equals(isDraft)) {
                            eorEmployeeDataDto.setEmployeeStatus("D");
                        }
                        eorEmployeeDataDto.setLastPayrollInputId(payrollInput.getPayrollInputId());
                        eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
                        payrollInput.setIsErrored(0);
                        payrollInput.setIsProcessed(1);
                        payrollInput.setEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
                        payrollInput.setEorEmployeeMasterId(eorEmployeeDataDto.getEorEmployeeMasterId());
                        payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, "I9 Create Completed" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                        }
                        if (CommonUtil.emptyIfNullOrLiteralNull(source).equals("IPCP")) {
                            this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), "EOR created from " +(trackingDetailsData.getCapspayTrackingId() != null ? "Batch "+trackingDetailsData.getCapspayTrackingId() : "File "+ fileNameAndPageNo));
                            if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getBirthDate()))) {
                                String msg = "DOB invalid or not provided in" +(trackingDetailsData.getCapspayTrackingId() != null ? "Batch "+trackingDetailsData.getCapspayTrackingId() : "File "+ fileNameAndPageNo);
                                this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
                            } else {
                                boolean valid = CommonUtil.dateCheck(i9FormData.getBirthDate());
                                if (!valid) {
                                    String msg = "DOB invalid or not provided in "+(trackingDetailsData.getCapspayTrackingId() != null ? "Batch "+trackingDetailsData.getCapspayTrackingId() : "File "+ fileNameAndPageNo);
                                    this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
                                }
                            }
                            if (CommonUtil.nullCheck(i9FormData.getIsValidSignature()) == 0) {
                                String msg = "I9 employer signature not provided in "+(trackingDetailsData.getCapspayTrackingId() != null ? "Batch "+trackingDetailsData.getCapspayTrackingId() : "File "+ fileNameAndPageNo);
                                this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
                            }
                        }
                    } else {
                        //tc review log when isSkipped 1
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : isSkipped" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, i9FormData.getUpdateUser());
                        }
                        eorEmpMappingDto.setExceptionMessage("I9_Create : isSkipped");
                        return eorEmpMappingDto;
                    }
                }
            } catch (Exception e) {
                String errorDuringI9Create = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage() + ":" + ExceptionUtils.getStackTrace(e);
                if (e.getMessage() == null || e.getMessage().isEmpty()) {
                    eorEmpMappingDto.setExceptionMessage(e.getMessage());
                    if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                        batchDao.saveFileReviewLog(fileInputId, "I9 Create Failed" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                    }
                    commonDao.saveAPILog(methodName, "Create I9 Employee | SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName +" | batchId : " + capspayTrackingId, errorDuringI9Create, user.toString());
                    payrollInput.setIsErrored(1);
                    payrollInput.setIsProcessed(0);
                    payrollInput.setUpdatedOn(new Date());
                    payrollInput.setException(errorDuringI9Create);
                    payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                    return eorEmpMappingDto;
                }
                String addMsg = eorEmployeeDataDto.getMessage();
                if (eorEmployeeDataDto.getAddressMessage().contains("Error in Permanent Address")) {
                    if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                        batchDao.saveFileReviewLog(fileInputId, "I9 Create Validation : Error in Permanent Address" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                    }
                    if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getBirthDate()))) {
                        String msg = "DOB invalid or not provided in Batch:" + capspayTrackingId;
                        this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
                    } else {
                        boolean valid = CommonUtil.dateCheck(i9FormData.getBirthDate());
                        if (!valid) {
                            String msg = "DOB invalid or not provided in Batch:" + capspayTrackingId;
                            this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
                        }
                    }
                    if (CommonUtil.nullCheck(i9FormData.getIsValidSignature()) == 0) {
                        String msg = "I9 employer signature not provided in Batch:" + capspayTrackingId;
                        this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
                    }
                    this.insertPermanentAddress(eorEmployeeDataDto);
                    this.insertW4Fed(eorEmployeeDataDto);
                } else if (eorEmployeeDataDto.getAddressMessage().contains("Error in Mailing Address")) {
                    if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                        batchDao.saveFileReviewLog(fileInputId, "I9 Create Validation : Error in Mailing Address" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                    }
                    if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getBirthDate()))) {
                        String msg = "DOB invalid or not provided in Batch:" + capspayTrackingId;
                        this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
                    } else {
                        boolean valid = CommonUtil.dateCheck(i9FormData.getBirthDate());
                        if (!valid) {
                            String msg = "DOB invalid or not provided in Batch:" + capspayTrackingId;
                            this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
                        }
                    }
                    if (CommonUtil.nullCheck(i9FormData.getIsValidSignature()) == 0) {
                        String msg = "I9 employer signature not provided in Batch:" + capspayTrackingId;
                        this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), msg);
                    }
                    this.insertMailingAddress(eorEmployeeDataDto);
                    this.insertW4Fed(eorEmployeeDataDto);
                }
                if (e.getMessage().contains("Symmetry")) {
                    this.insertPermanentAddress(eorEmployeeDataDto);
                    this.insertW4Fed(eorEmployeeDataDto);
                    eorEmployeeDataDto.setMessage(addMsg + " | " + e.getMessage());
                } else {
                    eorEmpMappingDto.setExceptionMessage(e.getMessage());
                    commonDao.saveAPILog(methodName, "Create I9 Employee | " + capspayTrackingId, errorDuringI9Create, user.toString());
                    return eorEmpMappingDto;
                }
            }
            try {
                if (w4FormData != null) {
                    if (CommonUtil.nullCheck(w4FormData.getIsSkipped()) == 0) {
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, "W4 Create Started" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                        }
                        eorEmployeeDataDto = w4EmployeeDataMapping(employeeFormDataDto, fileInputId, employeeFormType, payrollInput.getPayrollInputId());
                        if (CommonUtil.emptyIfNullOrLiteralNull(source).equals("IPCP") && !CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMessage()).isEmpty()) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, "W4 Create Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                            }
                            commonDao.saveAPILog(methodName, "W4 Create Validation | " + capspayTrackingId, eorEmployeeDataDto.getMessage(), user.toString());
                        } else if (!CommonUtil.emptyIfNullOrLiteralNull(source).equals("IPCP") && !CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMessage()).isEmpty()) {
                            eorEmpMappingDto.setExceptionMessage("W4 Create Validation : " + eorEmployeeDataDto.getMessage());
                            commonDao.saveAPILog(methodName, "W4 Create Validation", eorEmployeeDataDto.getMessage(), user.toString());
                            payrollInput.setIsErrored(0);
                            payrollInput.setIsProcessed(1);
                            payrollInput.setUpdatedOn(new Date());
                            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                            return eorEmpMappingDto;
                        }
                        eorEmployeeDataDto.setLastPayrollInputId(payrollInput.getPayrollInputId());
                        eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
                        payrollInput.setIsErrored(0);
                        payrollInput.setIsProcessed(1);
                        payrollInput.setEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
                        payrollInput.setEorEmployeeMasterId(eorEmployeeDataDto.getEorEmployeeMasterId());
                        payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, "W4 Create Completed" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                        }
                        if (CommonUtil.emptyIfNullOrLiteralNull(source).equals("IPCP")) {
                            this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), "EOR created from "+(trackingDetailsData.getCapspayTrackingId() != null ? "Batch "+trackingDetailsData.getCapspayTrackingId() : "File "+ fileNameAndPageNo));
                        }
                    } else {
                        //tc review log when isSkipped 1
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : isSkipped" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, w4FormData.getUpdateUser());
                        }
                        eorEmpMappingDto.setExceptionMessage("W4_Create : isSkipped");
                        return eorEmpMappingDto;
                    }
                }
            } catch (Exception e) {
                String errorDuringW4Create = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage() + ":" + ExceptionUtils.getStackTrace(e);
                EorEmployeeMappingDataDto exceptionMappingDto = new EorEmployeeMappingDataDto();
                if (e.getMessage() == null || e.getMessage().isEmpty()) {
                    exceptionMappingDto.setExceptionMessage(e.getMessage());
                    commonDao.saveAPILog(methodName, "Create W4 Employee | SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName +" | batchId : " + capspayTrackingId, errorDuringW4Create, user.toString());
                    payrollInput.setIsErrored(1);
                    payrollInput.setIsProcessed(0);
                    payrollInput.setException(errorDuringW4Create);
                    payrollInput.setUpdatedOn(new Date());
                    payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                    return exceptionMappingDto;
                }
                String addMsg = eorEmployeeDataDto.getMessage();
                if (eorEmployeeDataDto.getAddressMessage().contains("Error in Permanent Address")) {
                    if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                        batchDao.saveFileReviewLog(fileInputId, "W4 Create Validation : Error in Permanent Address" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                    }
                    this.insertPermanentAddress(eorEmployeeDataDto);
                } else if (eorEmployeeDataDto.getAddressMessage().contains("Error in Mailing Address")) {
                    if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                        batchDao.saveFileReviewLog(fileInputId, "W4 Create Validation : Error in Mailing Address" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                    }
                    this.insertMailingAddress(eorEmployeeDataDto);
                }
                if (e.getMessage().contains("I9 & W4 SSN Not Matched")) {
                    commonDao.saveAPILog(methodName, employeeFormType, "I9 & W4 SSN Not Matched", user.toString());
                    exceptionMappingDto.setExceptionMessage(e.getMessage());
                    return exceptionMappingDto;
                } else if (e.getMessage().contains("SSN")) {
                    commonDao.saveAPILog(methodName, employeeFormType, e.getMessage() + "", user.toString());
                    exceptionMappingDto.setExceptionMessage(e.getMessage());
                    return exceptionMappingDto;
                }
                if (!e.getMessage().contains("SSN")) {
                    eorEmployeeDataDto.setMessage(addMsg + " | Not able to geocode address. Please verify");
                    this.insertW4Fed(eorEmployeeDataDto);
                } else {
                    exceptionMappingDto.setExceptionMessage(e.getMessage());
                    commonDao.saveAPILog(methodName, employeeFormType, errorDuringW4Create, user.toString());
                    return exceptionMappingDto;
                }
            }
            eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEmployeeTypeId());
            if (eorEmpMappingDto != null) {
                eorEmpMappingDto.setExceptionMessage(eorEmployeeDataDto.getMessage());
            }
            return eorEmpMappingDto;
        }
        return eorEmpMappingDto;
    }

    @Override
    public EorEmployeeMappingDataDto updateEmployee(EmployeeFormDataDto employeeFormDataDto, PayrollInput payrollInput) throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
        I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
        W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
        PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
        EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
        NoteDto noteDto = new NoteDto();
        String source = "", ssn = "", employeeFormType = "", firstName = "", lastName = "", fileKeys = "", sourceValue = "";
        Integer user = 0, eorId = 0, employeeTypeId = 0, eorEmployeeId = 0, fileInputId = 0;
        if (i9FormData != null || w4FormData != null) {
            source = i9FormData != null ? i9FormData.getSource() : w4FormData.getSource();
            ssn = i9FormData != null ? i9FormData.getSsn() : w4FormData.getSsn();
            eorId = i9FormData != null ? i9FormData.getEorId() : w4FormData.getEorId();
            firstName = i9FormData != null ? CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getFirstName()).toUpperCase() : CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getFirstName()).toUpperCase();
            lastName = i9FormData != null ? CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getLastName()).toUpperCase() : CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getLastName()).toUpperCase();
            user = i9FormData != null ? CommonUtil.nullCheck(i9FormData.getUpdateUser()) : CommonUtil.nullCheck(w4FormData.getUpdateUser());
            employeeTypeId = i9FormData != null ? i9FormData.getEmployeeTypeId() : w4FormData.getEmployeeTypeId();
            eorEmployeeId = i9FormData != null ? i9FormData.getEorEmployeeId() : w4FormData.getEorEmployeeId();
            employeeFormType = i9FormData != null ? "Update I9 Employee" : "Update W4 Employee";
        }
        eorEmployeeDataDto.setUpdateUser(user);
        String capspayTrackingId = trackingDetailsData == null ? null : trackingDetailsData.getCapspayTrackingId() != null ? trackingDetailsData.getCapspayTrackingId() : trackingDetailsData.getPackageTrackingId();
        sourceValue = trackingDetailsData == null ? null : trackingDetailsData.getCapspayTrackingId() != null ? FileStatusEnum.Batch.getStatus() : "Package Tracking Id";
        fileKeys = trackingDetailsData == null ? ApplicationConstants.EMPTY_STRING : trackingDetailsData.getFileKeys() == null ? ApplicationConstants.EMPTY_STRING : trackingDetailsData.getFileKeys();
        if (!ApplicationConstants.EMPTY_STRING.equals(fileKeys)) {
            fileInputId = batchDao.getFileInputIdByFileReferenceId(fileKeys, TIMECARD_REVIEW);
        }
        String chkLengthSSN = CommonUtil.emptyIfNullOrLiteralNull(ssn).length() < 9 ? CommonUtil.emptyIfNullOrLiteralNull(ssn) : ssn.substring(5, 9);
        String ssnValidation = CommonUtil.checkSSNIsValidOrNot(ssn);
        if (!ApplicationConstants.EMPTY_STRING.equals(ssnValidation)) {
            eorEmpMappingDto.setExceptionMessage(ssnValidation);
            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : " + ssnValidation + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
            }
            commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE", ssnValidation + " | " + eorEmployeeId, user.toString());
            return eorEmpMappingDto;
        }
        EorEmployeeMappingDataDto employeeMappingDto = new EorEmployeeMappingDataDto();
        employeeMappingDto = eorEmployeeService.getEorEmployeeMappingData(ssn, eorId, employeeTypeId);
        if (employeeMappingDto != null && CommonUtil.nullCheck(employeeMappingDto.getEorEmployeeMasterId()) == 0) {
            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : " + ApplicationConstants.EOR_MASTERID_NOTMATCHING + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
            }
            employeeMappingDto.setExceptionMessage(ApplicationConstants.EOR_MASTERID_NOTMATCHING);
            commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE", ApplicationConstants.EOR_MASTERID_NOTMATCHING, user.toString());
            return employeeMappingDto;
        }
        DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss.SSS");
        // Get the date today using Calendar object.
        Date today = Calendar.getInstance().getTime();
        String effectiveDate = df.format(today);
        // when eorEmpMappingDto is not null
        if (employeeMappingDto != null) {
            // when I9 is not null
            eorEmployeeId = eorEmployeeId != null ? eorEmployeeId : CommonUtil.nullCheck(employeeMappingDto.getEorEmployeeId());
            List<EorEmployeeDataDto> eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(eorId, eorEmployeeId);
            EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
            BeanUtils.copyProperties(eorEmployeeData, eorEmployeeDataDto);
            try {
                if (i9FormData != null) {
                    i9FormData.setEorEmployeeId(eorEmployeeId);
                    if (CommonUtil.nullCheck(i9FormData.getIsSkipped()) == 0) {
                        if (i9FormData.getEmployeeStatus() == null) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : 'employeeStatus' is a required field | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                            }
                            eorEmpMappingDto.setExceptionMessage("'employeeStatus' is a required field");
                            commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE_I9", "'employeeStatus' is a required field" + eorEmployeeId, user.toString());
                            payrollInput.setIsErrored(0);
                            payrollInput.setIsProcessed(1);
                            payrollInput.setUpdatedOn(new Date());
                            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                            return eorEmpMappingDto;
                        } else if (eorEmployeeData.getEmployeeStatus().equalsIgnoreCase("A") && i9FormData.getEmployeeStatus().equalsIgnoreCase("D")) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : Employee with 'Active' status cannot be updated with 'Draft' | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                            }
                            eorEmpMappingDto.setExceptionMessage("Employee with 'Active' status cannot be updated with 'Draft'");
                            commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE_I9", "Employee with 'Active' status cannot be updated with 'Draft'" + eorEmployeeId, user.toString());
                            payrollInput.setIsErrored(0);
                            payrollInput.setIsProcessed(1);
                            payrollInput.setUpdatedOn(new Date());
                            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                            return eorEmpMappingDto;
                        }
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, "I9 Update Started : | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                        }
                        eorEmployeeDataDto = i9EmployeeDataMapping(employeeFormDataDto, fileInputId);
                        if (!CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMessage()).isEmpty() && eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A")) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, "I9 Update Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                            }
                            this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, eorEmployeeDataDto.getMessage());
                            commonDao.saveAPILog(methodName, "I9 Update Validation", eorEmployeeDataDto.getMessage(), user.toString());
                            eorEmpMappingDto.setExceptionMessage("I9 Update Validation : " + eorEmployeeDataDto.getMessage());
                            payrollInput.setIsErrored(0);
                            payrollInput.setIsProcessed(1);
                            payrollInput.setUpdatedOn(new Date());
                            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                            return eorEmpMappingDto;
                        } else if (!CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMessage()).isEmpty() && eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D")) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, "I9 Update Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                            }
                            this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, eorEmployeeDataDto.getMessage());
                            commonDao.saveAPILog(methodName, "I9 Update Validation" , eorEmployeeDataDto.getMessage(), user.toString());
                        }
                        eorEmployeeDataDto.setLastPayrollInputId(payrollInput.getPayrollInputId());
                        eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
                        payrollInput.setIsErrored(0);
                        payrollInput.setIsProcessed(1);
                        payrollInput.setEorEmployeeMasterId(eorEmployeeDataDto.getEorEmployeeMasterId());
                        payrollInput.setEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
                        payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, "I9 Update Completed : | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                        }
                    } else {
                        //tc review log when isSkipped 1
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : isSkipped | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                        }
                        eorEmpMappingDto.setExceptionMessage("I9_Update : isSkipped");
                        return eorEmpMappingDto;
                    }
                }

            } catch (Exception e) {
                String noteMsg = "";
                String errorDuringI9Update = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage() + ":" + ExceptionUtils.getStackTrace(e);
                if (e.getMessage() == null || e.getMessage().isEmpty()) {
                    commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE_I9 | SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName + " | batchId :" + capspayTrackingId, errorDuringI9Update, user.toString());
                    payrollInput.setIsErrored(1);
                    payrollInput.setIsProcessed(0);
                    payrollInput.setUpdatedOn(new Date());
                    payrollInput.setException(errorDuringI9Update);
                    payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                    eorEmpMappingDto.setExceptionMessage(e.getMessage());
                    return eorEmpMappingDto;
                }
                if (e.getMessage().contains("Symmetry")) {
                    noteMsg = e.getMessage();
                }
                if (eorEmployeeDataDto.getAddressMessage().contains("Error in Permanent Address")) {
                    noteMsg = "Not able to geocode address. Please verify for this permanent address |" + eorEmployeeDataDto.getpAddressLine1() + "|" + eorEmployeeDataDto.getpCity() + "|" + eorEmployeeDataDto.getpState() + "|" + eorEmployeeDataDto.getpCountry() + "|" + eorEmployeeDataDto.getpZip() + "|";
                    if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getpEorEmployeeAddressId() == null) {
                        this.insertPermanentAddress(eorEmployeeDataDto);
                    } else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getpEorEmployeeAddressId() != null) {
                        this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeDataDto.getEorEmployeeId(), "P");
                        eorEmployeeDataDto.setpEorEmployeeAddressId(null);
                        this.insertPermanentAddress(eorEmployeeDataDto);
                    }
                }
                if (eorEmployeeDataDto.getAddressMessage().contains("Error in Mailing Address")) {
                    noteMsg = "Not able to geocode address. Please verify for this mailing address |" + eorEmployeeDataDto.getMailingAddressLine1() + "|" + eorEmployeeDataDto.getMailingCity() + "|" + eorEmployeeDataDto.getMailingState() + "|" + eorEmployeeDataDto.getMailingCountry() + "|" + eorEmployeeDataDto.getMailingZip() + "|";
                    if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getMailingEorEmployeeAddressId() == null) {
                        this.insertMailingAddress(eorEmployeeDataDto);
                    } else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getMailingEorEmployeeAddressId() != null) {
                        this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeDataDto.getEorEmployeeId(), "M");
                        eorEmployeeDataDto.setMailingEorEmployeeAddressId(null);
                        this.insertMailingAddress(eorEmployeeDataDto);
                    }
                }
                noteMsg = noteMsg.isEmpty() ? e.getMessage() : noteMsg;
                this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, noteMsg);
                eorEmpMappingDto.setExceptionMessage(e.getMessage());
                return eorEmpMappingDto;
            }

            try {
                if (w4FormData != null) {
                    if (CommonUtil.nullCheck(w4FormData.getIsSkipped()) == 0) {
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, "W4 Update Started : | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                        }
                        eorEmployeeDataDto = w4EmployeeDataMapping(employeeFormDataDto, fileInputId, employeeFormType, payrollInput.getPayrollInputId());
                        if (!CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMessage()).isEmpty() && eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A")) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, "W4 Update Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                            }
                            this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, eorEmployeeDataDto.getMessage());
                            commonDao.saveAPILog(methodName, "W4 Update Validation", eorEmployeeDataDto.getMessage(), user.toString());
                            eorEmpMappingDto.setExceptionMessage("W4 Update Validation : " + eorEmployeeDataDto.getMessage());
                            payrollInput.setIsErrored(0);
                            payrollInput.setIsProcessed(1);
                            payrollInput.setUpdatedOn(new Date());
                            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                            return eorEmpMappingDto;
                        } else if (!CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMessage()).isEmpty() && eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D")) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, "W4 Update Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                            }
                            this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, eorEmployeeDataDto.getMessage());
                            commonDao.saveAPILog(methodName, "W4 Update Validation " , eorEmployeeDataDto.getMessage(), user.toString());
                        }
                        eorEmployeeDataDto.setLastPayrollInputId(payrollInput.getPayrollInputId());
                        eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
                        payrollInput.setIsErrored(0);
                        payrollInput.setIsProcessed(1);
                        payrollInput.setEorEmployeeMasterId(eorEmployeeDataDto.getEorEmployeeMasterId());
                        payrollInput.setEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
                        payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, "W4 Update Completed : | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                        }
                    } else {
                        //tc review log when isSkipped 1
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : isSkipped | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, capspayTrackingId, sourceValue, user);
                        }
                        eorEmpMappingDto.setExceptionMessage("W4_Update : isSkipped");
                        return eorEmpMappingDto;
                    }
                }
            } catch (Exception e) {
                String noteMsg = "";
                String errorDuringW4Update = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage() + ":" + ExceptionUtils.getStackTrace(e);
                if (e.getMessage() == null || e.getMessage().isEmpty()) {
                    commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE_W4 | SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName + " | batchId :" + capspayTrackingId, errorDuringW4Update, user.toString());
                    payrollInput.setIsErrored(1);
                    payrollInput.setIsProcessed(0);
                    payrollInput.setException(errorDuringW4Update);
                    payrollInput.setUpdatedOn(new Date());
                    payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                    eorEmpMappingDto.setExceptionMessage(e.getMessage());
                    return eorEmpMappingDto;
                }
                if (e.getMessage().contains("Symmetry")) {
                    noteMsg = e.getMessage();
                }
                if (eorEmployeeDataDto.getAddressMessage().contains("Error in Permanent Address")) {
                    noteMsg = "Not able to geocode address. Please verify for this permanent address |" + eorEmployeeDataDto.getpAddressLine1() + "|" + eorEmployeeDataDto.getpCity() + "|" + eorEmployeeDataDto.getpState() + "|" + eorEmployeeDataDto.getpCountry() + "|" + eorEmployeeDataDto.getpZip() + "|";
                    if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getpEorEmployeeAddressId() == null) {
                        this.insertPermanentAddress(eorEmployeeDataDto);
                    } else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getpEorEmployeeAddressId() != null) {
                        this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeDataDto.getEorEmployeeId(), "P");
                        eorEmployeeDataDto.setpEorEmployeeAddressId(null);
                        this.insertPermanentAddress(eorEmployeeDataDto);
                    }
                }
                if (eorEmployeeDataDto.getAddressMessage().contains("Error in Mailing Address")) {
                    noteMsg = "Not able to geocode address. Please verify for this mailing address |" + eorEmployeeDataDto.getMailingAddressLine1() + "|" + eorEmployeeDataDto.getMailingCity() + "|" + eorEmployeeDataDto.getMailingState() + "|" + eorEmployeeDataDto.getMailingCountry() + "|" + eorEmployeeDataDto.getMailingZip() + "|";
                    if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getMailingEorEmployeeAddressId() == null) {
                        this.insertMailingAddress(eorEmployeeDataDto);
                    } else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getMailingEorEmployeeAddressId() != null) {
                        this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeDataDto.getEorEmployeeId(), "M");
                        eorEmployeeDataDto.setMailingEorEmployeeAddressId(null);
                        this.insertMailingAddress(eorEmployeeDataDto);
                    }
                }
                if (e.getMessage().contains("SSN")) {
                    eorEmpMappingDto.setExceptionMessage(e.getMessage());
                    return eorEmpMappingDto;
                } else if (e.getMessage().contains("Not able to geocode address for W4")) {
                    eorEmpMappingDto.setExceptionMessage(e.getMessage());
                    return eorEmpMappingDto;
                } else {
                    noteMsg = noteMsg.isEmpty() ? e.getMessage() : noteMsg;
                }
                this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, noteMsg);
                eorEmployeeDataDto.setMessage(noteMsg);
                if (eorEmployeeDataDto.getEorEmployeeCurrentW4FederalId() != null) {
                    this.eorEmployeeDao.updateEorEmployeeCurrentW4Federal(eorEmployeeDataDto.getEorEmployeeId());
                    eorEmployeeDataDto.setEorEmployeeCurrentW4FederalId(null);
                    this.insertW4Fed(eorEmployeeDataDto);
                }
            }
            Integer errCount = 0;
            if (i9FormData != null) {
                if (i9FormData.getIsReviewRequired() != 0 || i9FormData.getIsSkipped() != 0) {
                    if (trackingDetailsData != null && trackingDetailsData.getCapspayTrackingId() != null) {
                        Long batchId = Long.parseLong(trackingDetailsData.getCapspayTrackingId());
                        timecardDao.updatingIsCalcError(eorEmployeeDataDto.getSsn(), batchId, user, fileKeys);
                        errCount++;
                    }
                }
            }
            if (w4FormData != null) {
                if (w4FormData.getIsReviewRequired() != 0 || w4FormData.getIsSkipped() != 0) {
                    if (errCount < 1) {
                        if (trackingDetailsData != null && trackingDetailsData.getCapspayTrackingId() != null) {
                            Long batchId = Long.parseLong(trackingDetailsData.getCapspayTrackingId());
                            timecardDao.updatingIsCalcError(eorEmployeeDataDto.getSsn(), batchId, user, fileKeys);
                        }
                    }
                }
            }
            eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEmployeeTypeId());
            if (eorEmpMappingDto != null) {
                eorEmpMappingDto.setExceptionMessage(eorEmployeeDataDto.getMessage());
            }
            return eorEmpMappingDto;
        } else {
            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : Employee Doesn't Exist", capspayTrackingId, sourceValue, user);
            }
            EorEmployeeMappingDataDto eorEmpMappingDataDto = new EorEmployeeMappingDataDto();
            eorEmpMappingDataDto.setExceptionMessage("Employee Doesn't Exist");
            return eorEmpMappingDataDto;
        }
    }

    public EorEmployeeDataDto i9EmployeeDataMapping(EmployeeFormDataDto employeeFormDataDto, Integer fileInputId) throws Exception {
        I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
        //W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
        PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
        String capspayTrackingId = trackingDetailsData == null ? null : trackingDetailsData.getCapspayTrackingId() != null ? trackingDetailsData.getCapspayTrackingId() : trackingDetailsData.getPackageTrackingId();
        String fileNameAndPageNo = trackingDetailsData == null ? null : trackingDetailsData.getFileName() + " " + trackingDetailsData.getDocumentPageNumbers();
        NoteDto noteDto = new NoteDto();
        EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
        DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss.SSS");
        // Get the date today using Calendar object.
        Date today = Calendar.getInstance().getTime();
        String effectiveDate = df.format(today);
        Integer checkAddressFlag = 0;
        String errMsg = ApplicationConstants.EMPTY_STRING, emptyString = ApplicationConstants.EMPTY_STRING, errorMessage = ApplicationConstants.EMPTY_STRING;
        List<EorEmployeeDataDto> eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(i9FormData.getEorId(), i9FormData.getEorEmployeeId());
        if (!eorEmployeeDataDtos.isEmpty()) {
            EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
            BeanUtils.copyProperties(eorEmployeeData, eorEmployeeDataDto);
        }
        if (i9FormData != null) {
            eorEmployeeDataDto.setIsFMSRequest(1);
            if (eorEmployeeDataDtos.isEmpty()) {
                eorEmployeeDataDto.setEmail(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getEmail())) ? "" : i9FormData.getEmail());
            } else {
                eorEmployeeDataDto.setEmail(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getEmail())) ? eorEmployeeDataDto.getEmail() : i9FormData.getEmail());
            }
            if (eorEmployeeDataDtos.isEmpty()) {
                eorEmployeeDataDto.setPhone1(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getPhone1())) ? "" : i9FormData.getPhone1());
            } else {
                eorEmployeeDataDto.setPhone1(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getPhone1())) ? eorEmployeeDataDto.getPhone1() : i9FormData.getPhone1());
            }
            eorEmployeeDataDto.setCitizenStatus(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCitizenStatus())) ? "" : i9FormData.getCitizenStatus());
            eorEmployeeDataDto.setEmployeeStatus(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getEmployeeStatus())) ? "" : i9FormData.getEmployeeStatus());
            eorEmployeeDataDto.setEmployeeType(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getEmployeeType())) ? "" : i9FormData.getEmployeeType());
            eorEmployeeDataDto.setEmployeeTypeId(i9FormData.getEmployeeTypeId());
            eorEmployeeDataDto.setEorId(i9FormData.getEorId());
            eorEmployeeDataDto.setGender(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getGender())) ? "N" : i9FormData.getGender());
            eorEmployeeDataDto.setIsCompletedI9Received(CommonUtil.nullCheck(i9FormData.getIsCompletedI9Received()) == 0 ? 0 : i9FormData.getIsCompletedI9Received());
            eorEmployeeDataDto.setNraExpiryDate(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getNraExpiryDate())) ? "" : i9FormData.getNraExpiryDate());
            eorEmployeeDataDto.setpEffectiveDate(effectiveDate);
            eorEmployeeDataDto.setPhone2(i9FormData.getPhone2());

            eorEmployeeDataDto.setSsn(i9FormData.getSsn());
            eorEmployeeDataDto.setUpdateUser(i9FormData.getUpdateUser());
            eorEmployeeDataDto.setDeleted(0);
            //Checking Country, if Country length is greater than 2
            if (CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCountry()).length() > 2) {
                String iso = employeeOnboardingDao.getIsoByCountry(i9FormData.getCountry());
                if (iso != null) {
                    i9FormData.setCountry(iso);
                }
            }
            //default fed w4 setup
            if (eorEmployeeDataDtos.isEmpty()) {
                eorEmployeeDataDto.setFirstName(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getFirstName())) ? "" : i9FormData.getFirstName().toUpperCase());
                eorEmployeeDataDto.setMiddleInitial(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getMiddleInitial())) ? "" : i9FormData.getMiddleInitial().toUpperCase());
                eorEmployeeDataDto.setLastName(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getLastName())) ? "" : i9FormData.getLastName().toUpperCase());
                eorEmployeeDataDto.setBirthDate(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getBirthDate())) ? "" : i9FormData.getBirthDate());
                eorEmployeeDataDto.setEorHireDate(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getEorHireDate())) ? effectiveDate : i9FormData.getEorHireDate());
                eorEmployeeDataDto.setPayFrequency(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getPayFrequency())) ? "W" : i9FormData.getPayFrequency());
                eorEmployeeDataDto.setCurrentW4FederalFilingStatus("5");
                eorEmployeeDataDto.setCurrentW4FederalExtraWithholding(BigDecimal.ZERO);
                eorEmployeeDataDto.setCurrentW4FederalIsMultipleJobs(0);
                eorEmployeeDataDto.setCurrentW4FederalDependentAmounts(BigDecimal.ZERO);
                eorEmployeeDataDto.setCurrentW4FederalOtherIncome(BigDecimal.ZERO);
                eorEmployeeDataDto.setCurrentW4FederalDeductions(BigDecimal.ZERO);
                eorEmployeeDataDto.setCurrentW4FederalIsFwtExempt(0);
                eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(null);
                eorEmployeeDataDto.setCurrentW4FederalIsLatest(1);
                eorEmployeeDataDto.setCurrentW4FederalEffectiveDate(null);
                eorEmployeeDataDto.setSource(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getSource())) ? "" : i9FormData.getSource());
                if (!emptyString.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getAddressLine1())) ||
                        !emptyString.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCity())) ||
                        !emptyString.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getState())) ||
                        !emptyString.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCountry())) ||
                        !emptyString.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getZip()))) {
                    eorEmployeeDataDto.setpAddressLine1(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getAddressLine1())) ? "" : i9FormData.getAddressLine1());
                    eorEmployeeDataDto.setpAddressLine2(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getAddressLine2())) ? "" : i9FormData.getAddressLine2());
                    eorEmployeeDataDto.setpAddressType("P");
                    eorEmployeeDataDto.setpCity(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCity())) ? "" : i9FormData.getCity());
                    eorEmployeeDataDto.setpCountry(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCountry())) ? "" : i9FormData.getCountry());
                    eorEmployeeDataDto.setpState(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getState())) ? "" : i9FormData.getState());
                    eorEmployeeDataDto.setpZip(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getZip())) ? "" : i9FormData.getZip());
                    eorEmployeeDataDto.setPermanentAddressIsLatest(1);
                }

                if (ApplicationConstants.EMPTY_STRING.equals(eorEmployeeDataDto.getBirthDate())) {
                    eorEmployeeDataDto.setEmployeeStatus("A");
                } else {
                    boolean valid = CommonUtil.dateCheck(eorEmployeeDataDto.getBirthDate());
                    if (!valid) {
                        eorEmployeeDataDto.setEmployeeStatus("A");
                        eorEmployeeDataDto.setBirthDate(ApplicationConstants.EMPTY_STRING);
                    }
                }
                //Checking I9 Employee Validation
                if (i9FormData != null) {
                    errMsg = this.i9EmployeeValidation(eorEmployeeDataDto);
                }
                if (!emptyString.equals(errMsg.trim())) {
                    eorEmployeeDataDto.setEmployeeStatus("D");
                    eorEmployeeDataDto.setIsCompletedI9Received(0);
                    eorEmployeeDataDto.setMessage(errMsg);
                } else if (CommonUtil.nullCheck(i9FormData.getIsValidSignature()) == 0) {
                    eorEmployeeDataDto.setEmployeeStatus("A");
                    eorEmployeeDataDto.setIsCompletedI9Received(0);
                } else if (CommonUtil.nullCheck(i9FormData.getIsValidSignature()) == 1) {
                    eorEmployeeDataDto.setEmployeeStatus("A");
                    eorEmployeeDataDto.setIsCompletedI9Received(1);
                }
                if (i9FormData != null) {
                    if ((eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C") || eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("G")) && eorEmployeeDataDto.getIsCompletedI9Received() == 1) {
                        eorEmployeeDataDto.setEmployeeStatus("A");
                    } else if (eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("A") || eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("N")) {
                        eorEmployeeDataDto.setEmployeeStatus("D");
                        eorEmployeeDataDto.setIsCompletedI9Received(0);
                    }
                }
                try {
                    if (eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US")) {
                        AddressVerificationData avd = getAddressVerificationData(eorEmployeeDataDto);
                        avd = addressVerificationService.geoCodeAddressNew(avd);
                        if (avd.isGeoCoded()) {
                            eorEmployeeDataDto.setpAddressLine1(avd.getNormalizedAddress1());
                            eorEmployeeDataDto.setpCity(avd.getNormalizedCity());
                            eorEmployeeDataDto.setpState(avd.getNormalizedState());
                            eorEmployeeDataDto.setpZip(avd.getNormalizedZip());
                            List<Map<String, Object>> eorEmployeeDetails = this.getEorEmployeeDetailsForAutomation(eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getLastName(), eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEmployeeTypeId(), eorEmployeeDataDto.getpAddressLine1(), eorEmployeeDataDto.getpCity(), eorEmployeeDataDto.getpState(), eorEmployeeDataDto.getpZip(), eorEmployeeDataDto.getpCountry());
                            if(eorEmployeeDetails != null && eorEmployeeDetails.size() > 0) {
                                if(eorEmployeeDataDto.getSource().equals("IPCP")){
                                    eorEmployeeDataDto.setMessage("SSN " + eorEmployeeDetails.get(0).get("SSN") + "has the same name and address - please check this.");
                                    return eorEmployeeDataDto;
                                }
                            }
                        } else if (!avd.isGeoCoded()) {
                            eorEmployeeDataDto.setEmployeeStatus("D");
                            eorEmployeeDataDto.setIsCompletedI9Received(0);
                        }
                    }else{
                        List<Map<String, Object>> eorEmployeeDetails = this.getEorEmployeeDetailsForAutomation(eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getLastName(), eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEmployeeTypeId(), eorEmployeeDataDto.getpAddressLine1(), eorEmployeeDataDto.getpCity(), eorEmployeeDataDto.getpState(), eorEmployeeDataDto.getpZip(), eorEmployeeDataDto.getpCountry());
                        if(eorEmployeeDetails != null && eorEmployeeDetails.size() > 0) {
                            if(eorEmployeeDataDto.getSource().equals("IPCP")){
                                eorEmployeeDataDto.setMessage("SSN " + eorEmployeeDetails.get(0).get("SSN") + "has the same name and address - please check this.");
                                return eorEmployeeDataDto;
                            }
                        }
                    }
                } catch (Exception e) {
                    // TODO: handle exception
                    eorEmployeeDataDto.setEmployeeStatus("D");
                    eorEmployeeDataDto.setIsCompletedI9Received(0);
                }

            } else if (!eorEmployeeDataDtos.isEmpty()) {
                String existingSource = emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getSource())) ? i9FormData.getSource() : eorEmployeeDataDto.getSource();
                eorEmployeeDataDto.setSource(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getSource())) ? "" : i9FormData.getSource());
                eorEmployeeDataDto.setPayFrequency(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getPayFrequency())) ? eorEmployeeDataDto.getPayFrequency() : i9FormData.getPayFrequency());
                if (!"TTCO".equals(eorEmployeeDataDto.getSource())) {
                    eorEmployeeDataDto.setEorHireDate(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getEorHireDate())) ? effectiveDate : i9FormData.getEorHireDate());
                }
                if (!"IPCP".equals(eorEmployeeDataDto.getSource())) {
                    eorEmployeeDataDto.setFirstName(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getFirstName())) ? "" : i9FormData.getFirstName().toUpperCase());
                    eorEmployeeDataDto.setMiddleInitial(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getMiddleInitial())) ? "" : i9FormData.getMiddleInitial().toUpperCase());
                    eorEmployeeDataDto.setLastName(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getLastName())) ? "" : i9FormData.getLastName().toUpperCase());
                    eorEmployeeDataDto.setBirthDate(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getBirthDate())) ? eorEmployeeDataDto.getBirthDate() : i9FormData.getBirthDate());
                } else if ("IPCP".equals(eorEmployeeDataDto.getSource())) {
                    if (!CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getFirstName()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getFirstName()))) {
                        errorMessage += "From I9 in " + (trackingDetailsData.getCapspayTrackingId() != null ? "Batch "+trackingDetailsData.getCapspayTrackingId() : "File "+ fileNameAndPageNo) + " | 'First Name' field is not matching";
                    }
                    if (!CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMiddleInitial()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getMiddleInitial()))) {
                        errorMessage += errorMessage.length() > 0 ? " | 'Middle Initial' field is not matching'" : "From I9 in " + (trackingDetailsData.getCapspayTrackingId() != null ? "Batch "+trackingDetailsData.getCapspayTrackingId() : "File "+ fileNameAndPageNo) + " | 'Middle Initial' field is not matching";
                    }
                    if (!CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getLastName()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getLastName()))) {
                        errorMessage += errorMessage.length() > 0 ? " | 'Last Name' field is not matching" : "From I9 in " + (trackingDetailsData.getCapspayTrackingId() != null ? "Batch "+trackingDetailsData.getCapspayTrackingId() : "File "+ fileNameAndPageNo) + " | 'Last Name' field is not matching";
                    }
                    if (!CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getBirthDate()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getBirthDate()))) {
                        errorMessage += errorMessage.length() > 0 ? " | 'Birth Date' field is not matching" : "From I9 in " + (trackingDetailsData.getCapspayTrackingId() != null ? "Batch "+trackingDetailsData.getCapspayTrackingId() : "File "+ fileNameAndPageNo) + " | 'Birth Date' field is not matching";
                    }
                    if (!errorMessage.isEmpty()) {
                        this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), errorMessage);
                    }
                }
                // Setting Existing source without changing the source CPAY - 1575
                eorEmployeeDataDto.setSource(existingSource);
                // Validating Citizen Status
                if (!eorEmployeeDataDto.getCitizenStatus().isEmpty()) {
                    eorEmployeeDataDto = validateCitizenStatus(eorEmployeeDataDto);
                }
                // Comparing Existing With Payload Values For Permanent Address
                if (CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpAddressLine1()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getAddressLine1()))
                        && CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpAddressLine2()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getAddressLine2()))
                        && CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCity()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCity()))
                        && CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpState()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getState()))
                        && CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCountry()))) {
                    if (CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase("US")) {
                        if ((CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpZip()).substring(0, 5)).equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getZip()))) {
                            eorEmployeeDataDto.setPermanentAddressIsLatest(0);
                        }
                    } else if (CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpZip()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getZip()))) {
                        eorEmployeeDataDto.setPermanentAddressIsLatest(0);
                    }
                } else {
                    eorEmployeeDataDto.setpAddressLine1(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getAddressLine1())) ? "" : i9FormData.getAddressLine1());
                    eorEmployeeDataDto.setpAddressLine2(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getAddressLine2())) ? "" : i9FormData.getAddressLine2());
                    eorEmployeeDataDto.setpAddressType("P");
                    eorEmployeeDataDto.setpCity(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCity())) ? "" : i9FormData.getCity());
                    eorEmployeeDataDto.setpCountry(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCountry())) ? "" : i9FormData.getCountry());
                    eorEmployeeDataDto.setpState(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getState())) ? "" : i9FormData.getState());
                    eorEmployeeDataDto.setpZip(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getZip())) ? "" : i9FormData.getZip());
                    eorEmployeeDataDto.setPermanentAddressIsLatest(1);
                    checkAddressFlag = 1;
                }
                //Checking I9 Employee Validation
                if (i9FormData != null) {
                    errMsg = this.i9EmployeeValidation(eorEmployeeDataDto);
                }
                if (!emptyString.equals(errMsg.trim())) {
                    if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D")) {
                        eorEmployeeDataDto.setIsCompletedI9Received(0);
                        eorEmployeeDataDto.setMessage(errMsg);
                    } else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A")) {
                        //throw new Exception("Validation Failed : " + errMsg + " | " + capspayTrackingId + " | I9-A");
                        eorEmployeeDataDto.setMessage(errMsg);
                    }
                } else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D")) {
                    eorEmployeeDataDto.setEmployeeStatus("A");
                    eorEmployeeDataDto.setIsCompletedI9Received(1);
                } else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A")) {
                    eorEmployeeDataDto.setIsCompletedI9Received(1);
                }
                if(emptyString.equals(errMsg.trim()) && checkAddressFlag == 1){
                    String noteMsg = CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getSource()).equalsIgnoreCase("IPCP") ? "The Address has been modified by " +i9FormData.getSource()+" in the " + (trackingDetailsData.getCapspayTrackingId() != null ? "Batch "+trackingDetailsData.getCapspayTrackingId() : "File "+ fileNameAndPageNo) : "The Address has been modified by " +i9FormData.getSource();
                    this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), noteMsg);
                }
            }
        }
        return eorEmployeeDataDto;
    }

    public EorEmployeeDataDto w4EmployeeDataMapping(EmployeeFormDataDto employeeFormDataDto, Integer fileInputId, String employeeFormType, Long payrollInputId) throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
        W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
        EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
        NoteDto noteDto = new NoteDto();
        PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
        String capspayTrackingId = trackingDetailsData == null ? null : trackingDetailsData.getCapspayTrackingId() != null ? trackingDetailsData.getCapspayTrackingId() : trackingDetailsData.getPackageTrackingId();
        String sourceValue = trackingDetailsData == null ? null : trackingDetailsData.getCapspayTrackingId() != null ? FileStatusEnum.Batch.getStatus() : "Package Tracking Id";
        String fileNameAndPageNo = trackingDetailsData == null ? null : trackingDetailsData.getFileName() + " " + trackingDetailsData.getDocumentPageNumbers();
        DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss.SSS");
        // Get the date today using Calendar object.
        Date today = Calendar.getInstance().getTime();
        String effectiveDate = df.format(today);
        String errMsg = ApplicationConstants.EMPTY_STRING, emptyString = ApplicationConstants.EMPTY_STRING;
        String chkLengthSSN = CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getSsn()).length() < 9 ? CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getSsn()) : w4FormData.getSsn().substring(5, 9);
        errMsg = CommonUtil.checkSSNIsValidOrNot(w4FormData.getSsn());
        if (!emptyString.equals(errMsg.trim())) {
            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : " + errMsg + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + w4FormData.getLastName() + " | " + "FirstName : " + w4FormData.getFirstName(), capspayTrackingId, sourceValue, w4FormData.getUpdateUser());
            }
            commonDao.saveAPILog(methodName, "W4_Employee", errMsg + w4FormData.getEorEmployeeId(), w4FormData.getUpdateUser().toString());
            throw new Exception(errMsg);
        }
        if (i9FormData != null && w4FormData != null) {
            if (!CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getSsn()).equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getSsn()))) {
                commonDao.saveAPILog(methodName, "W4_Employee", "I9 & W4 SSN Not Matched: " + i9FormData.getEorEmployeeId(), i9FormData.getUpdateUser().toString());
                throw new Exception("I9 & W4 SSN Not Matched");
            }
        }
        // Checking Country from Sys_Iso_Country table
        if (CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getCountry()).length() > 2) {
            String iso = employeeOnboardingDao.getIsoByCountry(w4FormData.getCountry());
            if (iso != null) {
                w4FormData.setCountry(iso);
            }
        }
        try {
            List<EorEmployeeDataDto> eorEmployeeW4DataDtos = new ArrayList<>();
            EorEmployeeMappingDataDto eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(w4FormData.getSsn(), w4FormData.getEorId(), w4FormData.getEmployeeTypeId());
            if (eorEmpMappingDto != null && CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeId()) > 0) {
                eorEmployeeW4DataDtos = eorEmployeeService.getEorEmployeeDataDetails(w4FormData.getEorId(), eorEmpMappingDto.getEorEmployeeId());
            }
            if (eorEmployeeW4DataDtos.isEmpty()) {
                if (w4FormData.getEmployeeTypeId().equals(3)) {
                    eorEmployeeDataDto.setCurrentW4FederalFilingStatus("4");
                }
                eorEmployeeDataDto.setIsFMSRequest(1);
                eorEmployeeDataDto.setSsn(w4FormData.getSsn());
                eorEmployeeDataDto.setEmployeeStatus("D");
                eorEmployeeDataDto.setPayFrequency("W");
                eorEmployeeDataDto.setEmployeeType(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getEmployeeType())) ? "" : w4FormData.getEmployeeType());
                eorEmployeeDataDto.setEmployeeTypeId(w4FormData.getEmployeeTypeId());
                eorEmployeeDataDto.setEorId(w4FormData.getEorId());
                eorEmployeeDataDto.setFirstName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getFirstName())) ? "" : w4FormData.getFirstName().toUpperCase());
                eorEmployeeDataDto.setMiddleInitial(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getMiddleInitial())) ? "" : w4FormData.getMiddleInitial().toUpperCase());
                eorEmployeeDataDto.setLastName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getLastName())) ? "" : w4FormData.getLastName().toUpperCase());
                eorEmployeeDataDto.setIsCompletedI9Received(0);
                if (CommonUtil.nullCheck(w4FormData.getIsSameAsPermanentAddress()) == 0) {
                    eorEmployeeDataDto.setMailingAddressLine1(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getAddressLine1())) ? "" : w4FormData.getAddressLine1());
                    eorEmployeeDataDto.setMailingAddressLine2(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getAddressLine2())) ? "" : w4FormData.getAddressLine2());
                    eorEmployeeDataDto.setMailingAddressType("M");
                    eorEmployeeDataDto.setMailingCity(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getCity())) ? "" : w4FormData.getCity());
                    eorEmployeeDataDto.setMailingCountry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getCountry())) ? "" : w4FormData.getCountry());
                    eorEmployeeDataDto.setMailingZip(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getZip())) ? "" : w4FormData.getZip());
                    eorEmployeeDataDto.setMailingState(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getState())) ? "" : w4FormData.getState());
                    eorEmployeeDataDto.setMailingIsMailingActive(1);
                    eorEmployeeDataDto.setMailingAddressIsLatest(1);
                } else {
                    eorEmployeeDataDto.setMailingAddressIsLatest(0);
                }
                eorEmployeeDataDto.setSource(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getSource())) ? "" : w4FormData.getSource());
                eorEmployeeDataDto.setUpdateUser(w4FormData.getUpdateUser());
                eorEmployeeDataDto.setDeleted(0);
                eorEmployeeDataDto.setCurrentW4FederalFilingStatus(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getFilingStatus())) ? "" : w4FormData.getFilingStatus());
                eorEmployeeDataDto.setCurrentW4FederalExtraWithholding(CommonUtil.nullCheck(w4FormData.getExtraWithholding()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getExtraWithholding());
                eorEmployeeDataDto.setCurrentW4FederalIsMultipleJobs(CommonUtil.nullCheck(w4FormData.getIsMultipleJobs()) == 0 ? 0 : w4FormData.getIsMultipleJobs());
                eorEmployeeDataDto.setCurrentW4FederalDependentAmounts(CommonUtil.nullCheck(w4FormData.getDependentAmounts()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getDependentAmounts());
                eorEmployeeDataDto.setCurrentW4FederalOtherIncome(CommonUtil.nullCheck(w4FormData.getOtherIncome()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getOtherIncome());
                eorEmployeeDataDto.setCurrentW4FederalDeductions(CommonUtil.nullCheck(w4FormData.getDeductions()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getDeductions());
                eorEmployeeDataDto.setCurrentW4FederalIsFwtExempt(CommonUtil.nullCheck(w4FormData.getIsFwtExempt()) == 0 ? 0 : w4FormData.getIsFwtExempt());
                eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getExemptExpiry())) ? "" : w4FormData.getExemptExpiry());
                eorEmployeeDataDto.setCurrentW4FederalIsLatest(1);
                eorEmployeeDataDto.setCurrentW4FederalEffectiveDate(effectiveDate);
                eorEmployeeDataDto.setpUpdateDatetime(null);
                if (eorEmployeeDataDto.getCurrentW4FederalIsFwtExempt() == 1 && eorEmployeeDataDto.getCurrentW4FederalExemptExpiry().isEmpty()) {
                    Calendar cal = Calendar.getInstance();
                    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                    cal.add(Calendar.YEAR, +1); // to get previous year add -1
                    cal.set(Calendar.MONTH, 1);
                    cal.set(Calendar.DATE, 15);
                    Date nextYearDate = cal.getTime();
                    String strDate = sdf.format(nextYearDate);
                    eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(strDate);
                }
                //New W4 Employee Validation
                errMsg = this.w4EmployeeValidation(eorEmployeeDataDto);
                if (!ApplicationConstants.EMPTY_STRING.equals(errMsg.trim())) {
                    eorEmployeeDataDto.setIsCompletedI9Received(0);
                    eorEmployeeDataDto.setMessage(errMsg);
                }
            } else if (!eorEmployeeW4DataDtos.isEmpty()) {
                EorEmployeeDataDto eorEmployeeData = eorEmployeeW4DataDtos.get(0);
                BeanUtils.copyProperties(eorEmployeeData, eorEmployeeDataDto);
                eorEmployeeDataDto.setIsFMSRequest(1);
                // Checking IsSameAsPermanentAddress for Mailing Address
                commonDao.saveAPILog(methodName, "Update_W4_Employee", "Updating mailing address :"+CommonUtil.nullCheck(w4FormData.getIsSameAsPermanentAddress())+" &&&& "+eorEmployeeDataDto.getMailingEorEmployeeAddressId() , CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
                if (CommonUtil.nullCheck(w4FormData.getIsSameAsPermanentAddress()) == 1) {
                    EorEmployeeMailingAddress mailingAdd = new EorEmployeeMailingAddress();
                    EorEmployeeMailingAddress mailingSameAsPermanentAdd = new EorEmployeeMailingAddress();
                    try {
                        if (eorEmployeeDataDto.getMailingEorEmployeeAddressId() != null) {
                            mailingAdd = commonDao.getEntityById(EorEmployeeMailingAddress.class, eorEmployeeDataDto.getMailingEorEmployeeAddressId());
                            mailingAdd.setMailingUpdateDatetime(today);
                            mailingAdd.setMailingUpdateUser(w4FormData.getUpdateUser());
                            mailingAdd.setMailingUpdateCount(CommonUtil.nullCheck(mailingAdd.getMailingUpdateCount()) + 1);
                            mailingAdd.setMailingIsLatest(0);
                            //mailingAdd.setLastPayrollInputId(payrollInputId);
                            this.saveOrUpdateEorEmployeeMailingAddressByAutomation(mailingAdd);
                            commonDao.saveAPILog(methodName, "Update_W4_Employee", "Updating is latest zero to current mailing address :" + CommonUtil.nullCheck(w4FormData.getIsSameAsPermanentAddress()) + " &&&& " + eorEmployeeDataDto.getMailingEorEmployeeAddressId() + " &&& **** last payroll inp: " + payrollInputId, CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
                        }
                        // creating an inactive mailing address row when  mailing address is Same as permanent address
                        mailingSameAsPermanentAdd.setMailingEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
                        mailingSameAsPermanentAdd.setMailingCreateDatetime(today);
                        mailingSameAsPermanentAdd.setMailingAddressLine1(eorEmployeeDataDto.getpAddressLine1());
                        mailingSameAsPermanentAdd.setMailingAddressLine2(eorEmployeeDataDto.getpAddressLine2());
                        mailingSameAsPermanentAdd.setMailingCity(eorEmployeeDataDto.getpCity());
                        mailingSameAsPermanentAdd.setMailingState(eorEmployeeDataDto.getpState());
                        mailingSameAsPermanentAdd.setMailingCountry(eorEmployeeDataDto.getpCountry());
                        mailingSameAsPermanentAdd.setMailingZip(eorEmployeeDataDto.getpZip());
                        mailingSameAsPermanentAdd.setMailingUpdateUser(w4FormData.getUpdateUser());
                        mailingSameAsPermanentAdd.setMailingIsLatest(1);
                        mailingSameAsPermanentAdd.setMailingEffectiveDate(effectiveDate);
                        mailingSameAsPermanentAdd.setMailingDeleted(0);
                        mailingSameAsPermanentAdd.setMailingUpdateDatetime(today);
                        mailingSameAsPermanentAdd.setMailingUpdateCount(1);
                        mailingSameAsPermanentAdd.setMailingAddressType("M");
                        mailingSameAsPermanentAdd.setMailingIsMailingActive(1);
                        mailingSameAsPermanentAdd.setLastPayrollInputId(payrollInputId);
                        this.saveOrUpdateEorEmployeeMailingAddressByAutomation(mailingSameAsPermanentAdd);
                        commonDao.saveAPILog(methodName, "Update_W4_Employee", "adding new row as mailing address with perminant :"+CommonUtil.nullCheck(w4FormData.getIsSameAsPermanentAddress())+" &&&& "+eorEmployeeDataDto.getMailingEorEmployeeAddressId()+" &&& **** last payroll inp: "+payrollInputId , CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
                    } catch (Exception e) {
                        eorEmployeeDataDto.setMailingAddressIsLatest(0);
                        commonDao.saveAPILog(methodName, "Update_W4_Employee", "Updating mailing address 'is_latest' column | "+ExceptionUtils.getStackTrace(e)+" | "+ w4FormData.getFirstName() +" | " + w4FormData.getLastName(), CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
                    }
                    eorEmployeeDataDto.setMailingAddressIsLatest(0);
                } else {
                    AddressVerificationData avd = new AddressVerificationData();
                    avd.setOriginalAddress1(w4FormData.getAddressLine1());
                    avd.setOriginalAddress2(ApplicationConstants.EMPTY_STRING);
                    avd.setOriginalCity(w4FormData.getCity());
                    avd.setOriginalState(w4FormData.getState());
                    avd.setOriginalZip(w4FormData.getZip());
                    avd.setOriginalAddress(w4FormData.getAddressLine1()
                            + ApplicationConstants.STR_COMMA_SPACE + ApplicationConstants.EMPTY_STRING
                            + ApplicationConstants.STR_COMMA_SPACE + w4FormData.getCity()
                            + ApplicationConstants.STR_COMMA_SPACE + w4FormData.getState()
                            + ApplicationConstants.STR_COMMA_SPACE + w4FormData.getZip());

                    avd = addressVerificationService.geoCodeAddressNew(avd);
                    if (avd.isGeoCoded()) {
                        w4FormData.setAddressLine1(avd.getNormalizedAddress1());
                        w4FormData.setCity(avd.getNormalizedCity());
                        w4FormData.setState(avd.getNormalizedState());
                        w4FormData.setZip(avd.getNormalizedZip());
                    } else {
                        String noteMsg = "Not able to geocode address. While W4 mailing address |" + w4FormData.getAddressLine1() + "|" + w4FormData.getCity() + "|" + w4FormData.getState() + "|" + eorEmployeeDataDto.getMailingCountry() + "|" + w4FormData.getZip() + "|";
                        this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), noteMsg);
                        throw new Exception("Not able to geocode address for W4. Please verify");
                    }
                    // Comparing Existing With Payload Values For Mailing Address
                    if (CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingAddressLine1()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getAddressLine1()))
                            && CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingAddressLine2()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getAddressLine2()))
                            && CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingCity()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getCity()))
                            && CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingState()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getState()))
                            && CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingCountry()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getCountry()))
                            && CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingZip()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getZip()))) {
                        eorEmployeeDataDto.setMailingAddressIsLatest(0);
                    } else {
                        if (emptyString.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingAddressLine1()))
                                && emptyString.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingCity()))
                                && emptyString.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingState()))
                                && emptyString.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingCountry()))
                                && emptyString.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getMailingZip()))) {
                            if (CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase("US")) {
                                if (!(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpAddressLine1()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getAddressLine1())) &&
                                        CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCity()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getCity())) &&
                                        CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpState()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getState())) &&
                                        CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getCountry())) &&
                                        CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpZip()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getZip())))) {
                                    eorEmployeeDataDto.setMailingAddressLine1(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getAddressLine1())) ? "" : w4FormData.getAddressLine1());
                                    eorEmployeeDataDto.setMailingAddressLine2(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getAddressLine2())) ? "" : w4FormData.getAddressLine2());
                                    eorEmployeeDataDto.setMailingAddressType("M");
                                    eorEmployeeDataDto.setMailingCity(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getCity())) ? "" : w4FormData.getCity());
                                    eorEmployeeDataDto.setMailingCountry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getCountry())) ? "" : w4FormData.getCountry());
                                    eorEmployeeDataDto.setMailingState(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getState())) ? "" : w4FormData.getState());
                                    eorEmployeeDataDto.setMailingZip(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getZip())) ? "" : w4FormData.getZip());
                                    eorEmployeeDataDto.setMailingIsMailingActive(1);
                                    eorEmployeeDataDto.setMailingAddressIsLatest(1);
                                }
                            } else if (!CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase("US")) {
                                if (!(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpAddressLine1()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getAddressLine1())) &&
                                        CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCity()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getCity())) &&
                                        CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getCountry())) &&
                                        CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpZip()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getZip())))) {
                                    eorEmployeeDataDto.setMailingAddressLine1(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getAddressLine1())) ? "" : w4FormData.getAddressLine1());
                                    eorEmployeeDataDto.setMailingAddressLine2(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getAddressLine2())) ? "" : w4FormData.getAddressLine2());
                                    eorEmployeeDataDto.setMailingAddressType("M");
                                    eorEmployeeDataDto.setMailingCity(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getCity())) ? "" : w4FormData.getCity());
                                    eorEmployeeDataDto.setMailingCountry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getCountry())) ? "" : w4FormData.getCountry());
                                    eorEmployeeDataDto.setMailingState(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getState())) ? "" : w4FormData.getState());
                                    eorEmployeeDataDto.setMailingZip(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getZip())) ? "" : w4FormData.getZip());
                                    eorEmployeeDataDto.setMailingIsMailingActive(1);
                                    eorEmployeeDataDto.setMailingAddressIsLatest(1);
                                }
                            }
                        } else {
                            eorEmployeeDataDto.setMailingAddressLine1(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getAddressLine1())) ? "" : w4FormData.getAddressLine1());
                            eorEmployeeDataDto.setMailingAddressLine2(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getAddressLine2())) ? "" : w4FormData.getAddressLine2());
                            eorEmployeeDataDto.setMailingAddressType("M");
                            eorEmployeeDataDto.setMailingCity(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getCity())) ? "" : w4FormData.getCity());
                            eorEmployeeDataDto.setMailingCountry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getCountry())) ? "" : w4FormData.getCountry());
                            eorEmployeeDataDto.setMailingState(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getState())) ? "" : w4FormData.getState());
                            eorEmployeeDataDto.setMailingZip(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getZip())) ? "" : w4FormData.getZip());
                            eorEmployeeDataDto.setMailingIsMailingActive(1);
                            eorEmployeeDataDto.setMailingAddressIsLatest(1);
                        }
                    }
                }
                // Checking IRS Lock for updating W4 Fed
                if (CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalIsIrsStatusLock()) != 1) {
                    // Comparing Existing With Payload Values For W4Federal
                    if (CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getCurrentW4FederalFilingStatus()).equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getFilingStatus()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalExtraWithholding()).equals(CommonUtil.nullCheck(w4FormData.getExtraWithholding()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalIsMultipleJobs()).equals(CommonUtil.nullCheck(w4FormData.getIsMultipleJobs()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalDependentAmounts()).equals(CommonUtil.nullCheck(w4FormData.getDependentAmounts()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalOtherIncome()).equals(CommonUtil.nullCheck(w4FormData.getOtherIncome()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalDeductions()).equals(CommonUtil.nullCheck(w4FormData.getDeductions()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalIsFwtExempt()).equals(CommonUtil.nullCheck(w4FormData.getIsFwtExempt()))
                            && CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getCurrentW4FederalExemptExpiry()).equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getExemptExpiry()))) {
                        eorEmployeeDataDto.setCurrentW4FederalIsLatest(0);
                    } else {
                        eorEmployeeDataDto.setCurrentW4FederalFilingStatus(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getFilingStatus())) ? eorEmployeeDataDto.getCurrentW4FederalFilingStatus() : w4FormData.getFilingStatus());
                        if (w4FormData.getEmployeeTypeId().equals(3)) {
                            eorEmployeeDataDto.setCurrentW4FederalFilingStatus("4");
                        }
                        eorEmployeeDataDto.setCurrentW4FederalExtraWithholding(CommonUtil.nullCheck(w4FormData.getExtraWithholding()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getExtraWithholding());
                        eorEmployeeDataDto.setCurrentW4FederalIsMultipleJobs(CommonUtil.nullCheck(w4FormData.getIsMultipleJobs()) == 0 ? 0 : w4FormData.getIsMultipleJobs());
                        eorEmployeeDataDto.setCurrentW4FederalDependentAmounts(CommonUtil.nullCheck(w4FormData.getDependentAmounts()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getDependentAmounts());
                        eorEmployeeDataDto.setCurrentW4FederalOtherIncome(CommonUtil.nullCheck(w4FormData.getOtherIncome()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getOtherIncome());
                        eorEmployeeDataDto.setCurrentW4FederalDeductions(CommonUtil.nullCheck(w4FormData.getDeductions()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getDeductions());
                        eorEmployeeDataDto.setCurrentW4FederalIsFwtExempt(CommonUtil.nullCheck(w4FormData.getIsFwtExempt()) == 0 ? 0 : w4FormData.getIsFwtExempt());
                        eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(w4FormData.getExemptExpiry())) ? "" : w4FormData.getExemptExpiry());
                        eorEmployeeDataDto.setCurrentW4FederalIsLatest(1);
                        eorEmployeeDataDto.setCurrentW4FederalEffectiveDate(effectiveDate);
                        if (eorEmployeeDataDto.getCurrentW4FederalIsFwtExempt() == 1 && eorEmployeeDataDto.getCurrentW4FederalExemptExpiry().isEmpty()) {
                            Calendar cal = Calendar.getInstance();
                            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                            cal.add(Calendar.YEAR, +1); // to get previous year add -1
                            cal.set(Calendar.MONTH, 1);
                            cal.set(Calendar.DATE, 15);
                            Date nextYearDate = cal.getTime();
                            String strDate = sdf.format(nextYearDate);
                            eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(strDate);
                        }
                    }
                } else {
                    String noteMsg = trackingDetailsData != null ? "Fed W4 update received through onboarding automation " + (trackingDetailsData.getCapspayTrackingId() != null ? "Batch "+trackingDetailsData.getCapspayTrackingId() : "File "+ fileNameAndPageNo) + "'|- but not updated due to locked IRS status." : "Fed W4 update received, but not updated due to locked IRS status.";
                    this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, w4FormData.getUpdateUser(), noteMsg);
                }
                // Setting Existing source without changing the source CPAY - 1575
                eorEmployeeDataDto.setSource(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getSource())) ? w4FormData.getSource() : eorEmployeeDataDto.getSource());
                eorEmployeeDataDto.setUpdateUser(CommonUtil.nullCheck(w4FormData.getUpdateUser()));
                //W4 Employee Validation
                errMsg = this.w4EmployeeValidation(eorEmployeeDataDto);
                if (!ApplicationConstants.EMPTY_STRING.equals(errMsg.trim())) {
                    if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D")) {
                        eorEmployeeDataDto.setIsCompletedI9Received(0);
                        eorEmployeeDataDto.setMessage(errMsg);
                    } else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A")) {
                        //throw new Exception("Validation Failed : " + errMsg + " | " + capspayTrackingId + " | W4-A");
                        eorEmployeeDataDto.setMessage(errMsg);
                    }
                }
            }
        } catch (Exception e) {
            commonDao.saveAPILog(methodName, "Update_W4_Employee", e.getMessage() +" | "+ w4FormData.getEorEmployeeId(), CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
            throw new Exception(e.getMessage());
        }
        return eorEmployeeDataDto;
    }

    @Override
    public void createW9Employee(W9FormDto w9FormData, EmployeeFormDataDto employeeFormDataDto, Integer fileInputId, Long batchId, PayrollInput w9PayrollInput, PayrollInput i9PayrollInput, String packageTrackingId, String fileNameAndPageNo) throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss.SSS");
        // Get the date today using Calendar object.
        Date today = Calendar.getInstance().getTime();
        String effectiveDate = df.format(today), emptyString = ApplicationConstants.EMPTY_STRING;
        I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
        String trackingId = batchId == null ? packageTrackingId : String.valueOf(batchId);
        String sourceValue = batchId == null ? "Package Tracking Id" : FileStatusEnum.Batch.getStatus();
        fileInputId = CommonUtil.nullCheck(fileInputId);
        try {
            String firstName = w9FormData.getFirstName() != null ? w9FormData.getFirstName() : i9FormData.getFirstName();
            String lastName = w9FormData.getLastName() != null ? w9FormData.getLastName() : i9FormData.getLastName();
            String middleName = w9FormData.getMiddleInitial() != null ? w9FormData.getMiddleInitial() : i9FormData.getMiddleInitial();
            if (CommonUtil.emptyIfNullOrLiteralNull(firstName).isEmpty() || CommonUtil.emptyIfNullOrLiteralNull(lastName).isEmpty()) {
                // get call for employee name details
                EorEmployeeMaster employeeNameDetails = this.getEmployeeNameDetailsBySsn(w9FormData.getSsn());
                if (employeeNameDetails != null) {
                    firstName = employeeNameDetails.getFirstName();
                    lastName = employeeNameDetails.getLastName();
                    middleName = employeeNameDetails.getMiddleInitial();
                }
            }
            batchDao.saveFileReviewLog(fileInputId, "W9 Create Started:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
            EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
            List<Map<String, Object>> eorEmployeeDetails = this.getEorEmployeeDetailsForAutomation(w9FormData.getEorId(), lastName, firstName, w9FormData.getSsn(), w9FormData.getEmployeeTypeId(), null, null, null, null, null);
            if(eorEmployeeDetails != null && eorEmployeeDetails.size() > 0) {
                // Corp employee already exists.
                for ( Map<String, Object> eorEmployeeData : eorEmployeeDetails ) {
                    if("A".equals(eorEmployeeData.get("Status")) && "A".equalsIgnoreCase(w9FormData.getEmployeeStatus())){ //Active Employee
                        this.updateW9Employee(w9FormData, fileInputId, batchId, w9PayrollInput, i9FormData, packageTrackingId);
                        return;
                    }
                }
                batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation : Possible duplicate to be verified" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
                return;
            } else {
                // Create CORP Employee
                eorEmployeeDataDto.setEmployeeStatus(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getEmployeeStatus())) ? "P" : w9FormData.getEmployeeStatus());
                eorEmployeeDataDto.setCorpType(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getCorpTypeCombined())) ? "" : w9FormData.getCorpTypeCombined());
                if ((eorEmployeeDataDto.getCorpType().equalsIgnoreCase("C") || eorEmployeeDataDto.getCorpType().equalsIgnoreCase("S") || eorEmployeeDataDto.getCorpType().equalsIgnoreCase("I")) && CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getCorpTypeW9()).equalsIgnoreCase("I")) {
                    if (CommonUtil.nullCheck(w9FormData.getIsIRSReceived()) == 1) {
                        eorEmployeeDataDto.setEmployeeStatus("P");
                        if (eorEmployeeDataDto.getCorpType().equalsIgnoreCase("I") && CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getCorpTypeW9()).equalsIgnoreCase("I")) {
                            eorEmployeeDataDto.setCorpType(null);
                        }
                    } else if (CommonUtil.nullCheck(w9FormData.getIsIRSReceived()) == 0) {
                        batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: Creating W2 draft employee, no IRS form received." + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
                        String isDraft = "D";
                        this.createEmployee(employeeFormDataDto, i9PayrollInput, isDraft);
                        return;
                    }
                } else if (w9FormData.getCorpTypeCombined().equalsIgnoreCase("P") || w9FormData.getCorpTypeCombined().equalsIgnoreCase("K")) {
                    if (w9FormData.getIs1065TRFReceived() == 1) {
                        eorEmployeeDataDto.setEmployeeStatus("P");
                    } else if (w9FormData.getIs1065TRFReceived() == 0) {
                        batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: Creating W2 draft employee, no 1065TRF form received " + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
                        String isDraft = "D";
                        this.createEmployee(employeeFormDataDto, i9PayrollInput, isDraft);
                        return;
                    }
                } else if (!Pattern.matches("C|S|L|K|P|Y|Z", w9FormData.getCorpTypeCombined())) {
                    batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: Invalid Corp Type" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
                    return;
                }
                eorEmployeeDataDto.setIsFMSRequest(1);
                eorEmployeeDataDto.setSsn(w9FormData.getSsn());
                eorEmployeeDataDto.setEorId(w9FormData.getEorId());
                eorEmployeeDataDto.setCitizenStatus(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCitizenStatus())) ? "" : i9FormData.getCitizenStatus());
                eorEmployeeDataDto.setBirthDate(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getBirthDate())) ? "" : i9FormData.getBirthDate());
                eorEmployeeDataDto.setEmail(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getEmail())) ? "" : i9FormData.getEmail());
                eorEmployeeDataDto.setPhone1(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getPhone1())) ? "" : i9FormData.getPhone1());
                eorEmployeeDataDto.setPhone2(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getPhone2())) ? "" : i9FormData.getPhone2());
                eorEmployeeDataDto.setEmployeeType(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getEmployeeType())) ? "CORP" : w9FormData.getEmployeeType());
                eorEmployeeDataDto.setEmployeeTypeId(CommonUtil.nullCheck(w9FormData.getEmployeeTypeId()) == 0 ? 2 : w9FormData.getEmployeeTypeId());
                eorEmployeeDataDto.setEorHireDate(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getEorHireDate())) ? effectiveDate : i9FormData.getEorHireDate());
                eorEmployeeDataDto.setFirstName(CommonUtil.emptyIfNullOrLiteralNull(firstName).toUpperCase());
                eorEmployeeDataDto.setMiddleInitial(CommonUtil.emptyIfNullOrLiteralNull(middleName).toUpperCase());
                eorEmployeeDataDto.setLastName(CommonUtil.emptyIfNullOrLiteralNull(lastName).toUpperCase());
                eorEmployeeDataDto.setGender(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getGender())) ? "N" : i9FormData.getGender());
                eorEmployeeDataDto.setPayFrequency("W");
                eorEmployeeDataDto.setpAddressLine1(i9FormData.getAddressLine1());
                eorEmployeeDataDto.setpAddressLine2(i9FormData.getAddressLine2());
                eorEmployeeDataDto.setpCity(i9FormData.getCity());
                eorEmployeeDataDto.setpState(i9FormData.getState());
                eorEmployeeDataDto.setpCountry(i9FormData.getCountry());
                eorEmployeeDataDto.setpZip(i9FormData.getZip());
                eorEmployeeDataDto.setpAddressType("P");
                eorEmployeeDataDto.setPermanentAddressIsLatest(1);
                // Checking country if it is more than 2 characters
                if (CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCountry()).length() > 2) {
                    String iso = employeeOnboardingDao.getIsoByCountry(eorEmployeeDataDto.getpCountry());
                    if (iso != null) {
                        eorEmployeeDataDto.setpCountry(iso);
                    }
                }
                if (emptyString.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpAddressLine1())) ||
                        emptyString.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCity())) ||
                        emptyString.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpState())) ||
                        emptyString.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCountry())) ||
                        emptyString.equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpZip()))) {
                    eorEmployeeDataDto.setEmployeeStatus("P");
                    batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: CORP employee status changed to pending due to incomplete I9 address" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
                }
                try {
                    if (eorEmployeeDataDto.getpCountry().equalsIgnoreCase("US")) {
                        AddressVerificationData avd = getAddressVerificationData(eorEmployeeDataDto);
                        avd = addressVerificationService.geoCodeAddressNew(avd);
                        if (avd.isGeoCoded()) {
                            eorEmployeeDataDto.setpAddressLine1(avd.getNormalizedAddress1());
                            eorEmployeeDataDto.setpCity(avd.getNormalizedCity());
                            eorEmployeeDataDto.setpState(avd.getNormalizedState());
                            eorEmployeeDataDto.setpZip(avd.getNormalizedZip());
                            List<Map<String, Object>> eorEmployeeAddressDetails = this.getEorEmployeeDetailsForAutomation(eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getLastName(), eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEmployeeTypeId(), eorEmployeeDataDto.getpAddressLine1(), eorEmployeeDataDto.getpCity(), eorEmployeeDataDto.getpState(), eorEmployeeDataDto.getpZip(), eorEmployeeDataDto.getpCountry());
                            if (eorEmployeeAddressDetails != null && eorEmployeeAddressDetails.size() > 0) {
                                batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: Possible duplicate to be verified (same address)" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
                                return;
                            }
                        } else if (!avd.isGeoCoded()) {
                            eorEmployeeDataDto.setEmployeeStatus("P");
                        }
                    } else {
                        List<Map<String, Object>> eorEmployeeAddressDetails = this.getEorEmployeeDetailsForAutomation(eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getLastName(), eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEmployeeTypeId(), eorEmployeeDataDto.getpAddressLine1(), eorEmployeeDataDto.getpCity(), eorEmployeeDataDto.getpState(), eorEmployeeDataDto.getpZip(), eorEmployeeDataDto.getpCountry());
                        if (eorEmployeeAddressDetails != null && eorEmployeeAddressDetails.size() > 0) {
                            batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: Possible duplicate to be verified " + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
                            return;
                        }
                    }
                } catch (Exception e) {
                    // TODO: handle exception
                    eorEmployeeDataDto.setEmployeeStatus("P");
                }
                eorEmployeeDataDto.setIsCompletedI9Received(i9FormData.getIsCompletedI9Received());
                eorEmployeeDataDto.setDeleted(0);
                eorEmployeeDataDto.setUpdateUser(w9FormData.getUpdateUser());
                eorEmployeeDataDto.setSource(w9FormData.getSource());
                if (w9FormData.getOnboardingEorEmployeeCorporationDto() != null) {
                    EorEmployeeCorporationDto eorEmployeeCorporationDto = new EorEmployeeCorporationDto();
                    eorEmployeeCorporationDto.setIsActive(1);
                    eorEmployeeCorporationDto.setDeleted(0);
                    eorEmployeeCorporationDto.setFedId(w9FormData.getOnboardingEorEmployeeCorporationDto().getFedId());
                    eorEmployeeCorporationDto.setCorpName(w9FormData.getOnboardingEorEmployeeCorporationDto().getCorpName());
                    eorEmployeeCorporationDto.setAddress1(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress1())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress1());
                    eorEmployeeCorporationDto.setAddress2(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress2())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress2());
                    eorEmployeeCorporationDto.setCity(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getOnboardingEorEmployeeCorporationDto().getCity())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getCity());
                    eorEmployeeCorporationDto.setState(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getOnboardingEorEmployeeCorporationDto().getState())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getState());
                    eorEmployeeCorporationDto.setCountry(w9FormData.getOnboardingEorEmployeeCorporationDto().getCountry());
                    eorEmployeeCorporationDto.setZip(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getOnboardingEorEmployeeCorporationDto().getZip())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getZip());
                    eorEmployeeCorporationDto.setPhone1(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getOnboardingEorEmployeeCorporationDto().getPhone1())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getPhone1());
                    eorEmployeeCorporationDto.setIsW9Received(1);
                    eorEmployeeCorporationDto.setLastW9VerifiedDate(effectiveDate);
                    eorEmployeeCorporationDto.setCorpType(eorEmployeeDataDto.getCorpType());
                    eorEmployeeCorporationDto.setLoanOutSubmittedDate(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getOnboardingEorEmployeeCorporationDto().getLoanOutSubmittedDate())) ? null : w9FormData.getOnboardingEorEmployeeCorporationDto().getLoanOutSubmittedDate());
                    if (emptyString.equalsIgnoreCase(eorEmployeeCorporationDto.getAddress1())
                            || emptyString.equalsIgnoreCase(eorEmployeeCorporationDto.getState())
                            || emptyString.equalsIgnoreCase(eorEmployeeCorporationDto.getCity())
                            || emptyString.equalsIgnoreCase(eorEmployeeCorporationDto.getZip())) {
                        eorEmployeeDataDto.setEmployeeStatus("P");
                        batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: W9 employee status changed to pending due to incomplete CORP address" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
                    }
                    if (w9FormData.getOnboardingEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList() != null && !w9FormData.getOnboardingEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList().isEmpty()) {
                        for (EorEmployeeCorporationStateDto eorEmployeeCorporationStateDto : w9FormData.getOnboardingEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
                            eorEmployeeCorporationStateDto.setState("CA");
                            eorEmployeeCorporationStateDto.setDeleted(0);
                        }
                        eorEmployeeCorporationDto.setEorEmployeeCorporationStateDtoList(w9FormData.getOnboardingEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList());
                    } else {
                        eorEmployeeCorporationDto.setEorEmployeeCorporationStateDtoList(null);
                    }
                    eorEmployeeCorporationDto.setUpdateUser(w9FormData.getUpdateUser());
                    eorEmployeeCorporationDto.setIsSameAsMailingAddress(0);
                    eorEmployeeCorporationDto.setIsSameAsPermanentAddress(0);
                    eorEmployeeDataDto.setEorEmployeeCorporationDto(eorEmployeeCorporationDto);
                    if (eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList() != null && !eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList().isEmpty()) {
                        eorEmployeeService.verifyAndUpdateCorpStateDetails(eorEmployeeDataDto, 1);
                        if (eorEmployeeDataDto.getEorEmployeeCorporationDto().getMessage() != null && !eorEmployeeDataDto.getEorEmployeeCorporationDto().getMessage().isEmpty()) {
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setEorEmployeeCorporationStateDtoList(null);
                            batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: " + eorEmployeeDataDto.getEorEmployeeCorporationDto().getMessage() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
                        }
                    }
                } else {
                    batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: CORP employee is skipped due to, there was no CORP information provided" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
                    return;
                }
                String errorMessage = this.w9EmployeeValidation(eorEmployeeDataDto);
                if (!emptyString.equals(errorMessage)) {
                    batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: |" + errorMessage + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
                    eorEmployeeDataDto.setEmployeeStatus("P");
                }
                eorEmployeeDataDto.setLastPayrollInputId(w9PayrollInput.getPayrollInputId());
                eorEmployeeDataDto.setCorpType(null);
                eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
                batchDao.saveFileReviewLog(fileInputId, "W9 Create Completed:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, trackingId, sourceValue, w9FormData.getUpdateUser());
                w9PayrollInput.setIsErrored(0);
                w9PayrollInput.setIsProcessed(1);
                w9PayrollInput.setEorEmployeeId(eorEmployeeDataDto.getEorEmployeeId());
                w9PayrollInput.setEorEmployeeMasterId(eorEmployeeDataDto.getEorEmployeeMasterId());
                payrollInputDao.saveOrUpdatePayrollInput(w9PayrollInput, eorEmployeeDataDto.getUpdateUser());
                this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), "EOR created from " + (batchId != null ? "Batch "+batchId : "File "+ fileNameAndPageNo));
            }
        } catch (Exception e) {
            // TODO: handle exception
            String errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage()+ ":" + ExceptionUtils.getStackTrace(e);
            w9PayrollInput.setException(errorMessage);
            w9PayrollInput.setIsErrored(1);
            w9PayrollInput.setIsProcessed(0);
            payrollInputDao.saveOrUpdatePayrollInput(w9PayrollInput, w9FormData.getUpdateUser());
            commonDao.saveAPILog(methodName, "Create W9 Employee", "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage() + ":" + ExceptionUtils.getStackTrace(e), w9FormData.getUpdateUser().toString());
        }
    }

    @Override
    public void updateW9Employee(W9FormDto w9FormData, Integer fileInputId, Long batchId, PayrollInput w9PayrollInput, I9FormDto i9FormData, String packageTrackingId) throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        String emptyString = ApplicationConstants.EMPTY_STRING;
        String trackingId = batchId == null ? packageTrackingId : String.valueOf(batchId);
        String sourceValue = batchId == null ? "Package Tracking Id" : FileStatusEnum.Batch.getStatus();
        fileInputId = CommonUtil.nullCheck(fileInputId);
        try {
            batchDao.saveFileReviewLog(fileInputId, "W9 Update Started:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
            EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
            EorEmployeeMappingDataDto w9EmpMappingDto = new EorEmployeeMappingDataDto();
            w9EmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(w9FormData.getSsn(), w9FormData.getEorId(), w9FormData.getEmployeeTypeId());
            if (w9EmpMappingDto != null) {
                List<EorEmployeeDataDto> eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(w9FormData.getEorId(), w9EmpMappingDto.getEorEmployeeId());
                EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
                BeanUtils.copyProperties(eorEmployeeData, eorEmployeeDataDto);
                List<EorEmployeeCorporationDto> corporationDtoList = eorEmployeeService.getEorEmployeeCorporationById(eorEmployeeDataDto.getEorEmployeeCorporationId());
                if (!corporationDtoList.isEmpty()) {
                    EorEmployeeCorporationDto employeeCorporationDto = corporationDtoList.get(0);
                    // Checking Corp State Id's
                    if (w9FormData.getOnboardingEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList() != null && !w9FormData.getOnboardingEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList().isEmpty()) {
                        for (EorEmployeeCorporationStateDto eorEmployeeCorporationStateDto : w9FormData.getOnboardingEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
                            eorEmployeeCorporationStateDto.setState("CA");
                            eorEmployeeCorporationStateDto.setDeleted(0);
                        }
                        employeeCorporationDto.setEorEmployeeCorporationStateDtoList(w9FormData.getOnboardingEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList());
                    } else {
                        employeeCorporationDto.setEorEmployeeCorporationStateDtoList(null);
                    }
                    eorEmployeeDataDto.setEorEmployeeCorporationDto(employeeCorporationDto);
                    if (eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList() != null && !eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList().isEmpty()) {
                        eorEmployeeService.verifyAndUpdateCorpStateDetails(eorEmployeeDataDto, 1);
                        if (eorEmployeeDataDto.getEorEmployeeCorporationDto().getMessage() != null && !eorEmployeeDataDto.getEorEmployeeCorporationDto().getMessage().isEmpty()) {
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setEorEmployeeCorporationStateDtoList(null);
                            batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation: " + eorEmployeeDataDto.getEorEmployeeCorporationDto().getMessage() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
                        }
                    }
                    if (("A".equalsIgnoreCase(eorEmployeeDataDto.getEmployeeStatus()) || "P".equalsIgnoreCase(eorEmployeeDataDto.getEmployeeStatus())) && employeeCorporationDto.getIsActive() == 1 && CommonUtil.emptyIfNullOrLiteralNull(employeeCorporationDto.getFedId()).equals(w9FormData.getOnboardingEorEmployeeCorporationDto().getFedId())) {
                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setPhone1(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getOnboardingEorEmployeeCorporationDto().getPhone1())) ? eorEmployeeDataDto.getEorEmployeeCorporationDto().getPhone1() : w9FormData.getOnboardingEorEmployeeCorporationDto().getPhone1());
                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setLoanOutSubmittedDate(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getOnboardingEorEmployeeCorporationDto().getLoanOutSubmittedDate())) ? eorEmployeeDataDto.getEorEmployeeCorporationDto().getLoanOutSubmittedDate() : w9FormData.getOnboardingEorEmployeeCorporationDto().getLoanOutSubmittedDate());
                        // Comparing Existing Values With Payload Values For CORP Address
                        if (!CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getEorEmployeeCorporationDto().getAddress1()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress1()))
                                || !CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getEorEmployeeCorporationDto().getCity()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getOnboardingEorEmployeeCorporationDto().getCity()))
                                || !CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getEorEmployeeCorporationDto().getState()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getOnboardingEorEmployeeCorporationDto().getState()))
                                || !CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getEorEmployeeCorporationDto().getZip()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(w9FormData.getOnboardingEorEmployeeCorporationDto().getZip()))) {
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setAddress1(w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress1());
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setCity(w9FormData.getOnboardingEorEmployeeCorporationDto().getCity());
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setState(w9FormData.getOnboardingEorEmployeeCorporationDto().getState());
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setZip(w9FormData.getOnboardingEorEmployeeCorporationDto().getZip());
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setUpdateUser(w9FormData.getUpdateUser());
                            eorEmployeeDataDto.setUpdateUser(w9FormData.getUpdateUser());
                        }
                        if (i9FormData != null) {
                            if (CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCountry()).length() > 2) {
                                String iso = employeeOnboardingDao.getIsoByCountry(i9FormData.getCountry());
                                if (iso != null) {
                                    i9FormData.setCountry(iso);
                                }
                            }
                            eorEmployeeDataDto.setEmail(!CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getEmail()).equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getEmail())) ? CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getEmail()) : eorEmployeeDataDto.getEmail());
                            eorEmployeeDataDto.setPhone1(!CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getPhone1()).equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getPhone1())) ? CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getPhone1()) : eorEmployeeDataDto.getPhone1());
                            eorEmployeeDataDto.setPhone2(!CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getPhone2()).equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getPhone2())) ? CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getPhone2()) : eorEmployeeDataDto.getPhone2());
                            if (CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpAddressLine1()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getAddressLine1()))
                                    && CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpAddressLine2()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getAddressLine2()))
                                    && CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCity()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCity()))
                                    && CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpState()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getState()))
                                    && CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCountry()))) {
                                if (CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase("US")) {
                                    if ((CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpZip()).substring(0, 5)).equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getZip()))) {
                                        eorEmployeeDataDto.setPermanentAddressIsLatest(0);
                                    }
                                } else if (CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getpZip()).equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getZip()))) {
                                    eorEmployeeDataDto.setPermanentAddressIsLatest(0);
                                }
                            } else {
                                eorEmployeeDataDto.setpAddressLine1(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getAddressLine1())) ? "" : i9FormData.getAddressLine1());
                                eorEmployeeDataDto.setpAddressLine2(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getAddressLine2())) ? "" : i9FormData.getAddressLine2());
                                eorEmployeeDataDto.setpAddressType("P");
                                eorEmployeeDataDto.setpCity(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCity())) ? "" : i9FormData.getCity());
                                eorEmployeeDataDto.setpCountry(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getCountry())) ? "" : i9FormData.getCountry());
                                eorEmployeeDataDto.setpState(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getState())) ? "" : i9FormData.getState());
                                eorEmployeeDataDto.setpZip(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(i9FormData.getZip())) ? "" : i9FormData.getZip());
                                eorEmployeeDataDto.setPermanentAddressIsLatest(1);
                            }
                        }
                        eorEmployeeDataDto.setSource(emptyString.equals(CommonUtil.emptyIfNullOrLiteralNull(eorEmployeeDataDto.getSource())) ? w9FormData.getSource() : eorEmployeeDataDto.getSource());
                        String errorMessage = this.w9EmployeeValidation(eorEmployeeDataDto);
                        if (!emptyString.equals(errorMessage)) {
                            batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation:| " + errorMessage + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
                        }
                        eorEmployeeDataDto.setLastPayrollInputId(w9PayrollInput.getPayrollInputId());
                        eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
                        batchDao.saveFileReviewLog(fileInputId, "W9 Update Completed:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
                        w9PayrollInput.setIsErrored(0);
                        w9PayrollInput.setIsProcessed(1);
                        payrollInputDao.saveOrUpdatePayrollInput(w9PayrollInput, eorEmployeeDataDto.getUpdateUser());
                    }
                } else {
                    batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : CORP employee doesn't exist" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
                }
            } else if (w9EmpMappingDto == null) {
                batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : No CORP employee found" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), trackingId, sourceValue, w9FormData.getUpdateUser());
            }
        } catch (Exception e) {
            // TODO: handle exception
            String errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage();
            w9PayrollInput.setException(errorMessage);
            w9PayrollInput.setIsErrored(1);
            w9PayrollInput.setIsProcessed(0);
            payrollInputDao.saveOrUpdatePayrollInput(w9PayrollInput, w9FormData.getUpdateUser());
            commonDao.saveAPILog(methodName, "Update W9 Employee", "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage() + ":" + ExceptionUtils.getStackTrace(e), w9FormData.getUpdateUser().toString());
        }
    }

    public EorEmployeeDataDto validateCitizenStatus(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
        String citizenStatus = employeeOnboardingDao.getCitizenStatusByMasterId(eorEmployeeDataDto.getEorEmployeeMasterId());
        if (citizenStatus == null) return eorEmployeeDataDto;
        if (citizenStatus.equalsIgnoreCase("C")) {
            eorEmployeeDataDto.setCitizenStatus(citizenStatus);
            return eorEmployeeDataDto;
        } else if (citizenStatus.equalsIgnoreCase("G") && eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C")) {
            return eorEmployeeDataDto;
        } else if (citizenStatus.equalsIgnoreCase("G") && !eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("C")) {
            eorEmployeeDataDto.setCitizenStatus(citizenStatus);
            return eorEmployeeDataDto;
        } else if (citizenStatus.equalsIgnoreCase("A") && eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("N")) {
            eorEmployeeDataDto.setCitizenStatus(citizenStatus);
            return eorEmployeeDataDto;
        } else if (citizenStatus.equalsIgnoreCase("A") && !eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("N")) {
            return eorEmployeeDataDto;
        } else if (citizenStatus.equalsIgnoreCase("N")) {
            if (eorEmployeeDataDto.getCitizenStatus().equalsIgnoreCase("A")) {
                eorEmployeeDataDto.setEmployeeStatus("D");
                eorEmployeeDataDto.setEmployeeType("NRAWV");
                eorEmployeeDataDto.setEmployeeTypeId(3);
                return eorEmployeeDataDto;
            }
            return eorEmployeeDataDto;
        } else {
            return eorEmployeeDataDto;
        }
    }

    @Override
    public List<Map<String, Object>> getEorEmployeeDetailsForAutomation(Integer eorId, String lastName, String firstName, String ssn, Integer employeeTypeId, String addressLine1, String city, String state, String zip, String country) throws Exception {
        try {
            List<Map<String, Object>> eorEmployeeDetails = employeeOnboardingDao.getEorEmployeeDetailsForAutomation(eorId, lastName, firstName, ssn, employeeTypeId, addressLine1, city, state, zip, country);
            return eorEmployeeDetails;
        } catch (Exception e) {
            throw e;
        }
    }

    public void insertingMessageIntoNotes(Long eorEmployeeId, String parentTable, String effectiveDate, Integer updateUser, String message) throws Exception {
        NoteDto noteDto = new NoteDto();
        noteDto.setParentTable(parentTable);
        noteDto.setParentKey(eorEmployeeId);
        noteDto.setNote(message);
        noteDto.setUpdateDatetime(effectiveDate);
        noteDto.setUpdateUser(updateUser);
        noteDto.setDeleted(0);
        noteService.saveOrUpdateNote(noteDto);
    }

    private static AddressVerificationData getAddressVerificationData(EorEmployeeDataDto eorEmployeeDataDto) {
        AddressVerificationData avd = new AddressVerificationData();
        avd.setOriginalAddress1(eorEmployeeDataDto.getpAddressLine1());
        avd.setOriginalAddress2(ApplicationConstants.EMPTY_STRING);
        avd.setOriginalCity(eorEmployeeDataDto.getpCity());
        avd.setOriginalState(eorEmployeeDataDto.getpState());
        avd.setOriginalZip(eorEmployeeDataDto.getpZip());
        avd.setOriginalAddress(eorEmployeeDataDto.getpAddressLine1()
                + ApplicationConstants.STR_COMMA_SPACE + ApplicationConstants.EMPTY_STRING
                + ApplicationConstants.STR_COMMA_SPACE + eorEmployeeDataDto.getpCity()
                + ApplicationConstants.STR_COMMA_SPACE + eorEmployeeDataDto.getpState()
                + ApplicationConstants.STR_COMMA_SPACE + eorEmployeeDataDto.getpZip());
        return avd;
    }

    @Override
    public EorEmployeeMailingAddress saveOrUpdateEorEmployeeMailingAddressByAutomation (EorEmployeeMailingAddress eorEmployeeMailingAddress) throws Exception {
        eorEmployeeMailingAddress = eorEmployeeDao.saveOrUpdateEorEmployeeMailingAddress(eorEmployeeMailingAddress);
        return eorEmployeeMailingAddress;
    }

    public String validateOnboardingEorEmployeeDirectDepositData(OnboardingEmployeeDirectDepositFormDto onBoardingDirectDepositDto) throws Exception {
        String errorMessage = "";
        List<OnboardingDirectDepositDetailsDto> eorEmployeeDDDetails = null;
        String ssn = null;
        if(onBoardingDirectDepositDto.getDirectDeposits().isEmpty()|| onBoardingDirectDepositDto.getDirectDeposits().size() == 0) {
            errorMessage="At Least one order of payment must be added to save Direct Deposit ";
            return errorMessage;
        }
        if (onBoardingDirectDepositDto.getDirectDeposits().size() > 3) {
            errorMessage = ApplicationConstants.DD_ORDER_OF_PAYMENTS;
            return errorMessage;
        }
        ssn = onBoardingDirectDepositDto.getSsn();
        eorEmployeeDDDetails  = eorEmployeeService.getOnboardingEmployeeDDDetailsBySSN(ssn, onBoardingDirectDepositDto.getEmployeeTypeId());

        String splitBy = onBoardingDirectDepositDto.getDirectDeposits().get(0).getSplitBy();
        String bankName = onBoardingDirectDepositDto.getDirectDeposits().get(0).getBankName();
        String bankRouteNum = onBoardingDirectDepositDto.getDirectDeposits().get(0).getBankRoute();
        String bankAccount = onBoardingDirectDepositDto.getDirectDeposits().get(0).getBankAccount();
        Integer totalPercent = 0;
        if (!eorEmployeeDDDetails.isEmpty()) {
            for (OnboardingDirectDepositDetailsDto ddSortDto : onBoardingDirectDepositDto.getDirectDeposits()) {
                String sscn = eorEmployeeService.checkDirectDepositBankAccountExistOrNot(ddSortDto.getEorEmployeePaymentId(), ddSortDto.getBankAccount(), onBoardingDirectDepositDto.getSsn());
                if (!StringUtils.isEmpty(sscn)) {
                    errorMessage="Bank Account is already used with another SSN"+sscn.replace(sscn.substring(0, 51), "XXX-XX-");
                    return errorMessage;
                }
                if(!(splitBy.equalsIgnoreCase(ddSortDto.getSplitBy()))) {
                    errorMessage = "Only one method can be used to divide payments. Please select all Flat or all Percentage splits";
                    return errorMessage;
                }
                if (onBoardingDirectDepositDto.getDirectDeposits().size() == 1 && ddSortDto.getSplitBy().equals("P") && ddSortDto.getPercentAmount() == 0) {
                    ddSortDto.setPercentAmount(100);
                }
                if (ddSortDto.getSplitBy().equals("P")) {
                    totalPercent = totalPercent + ddSortDto.getPercentAmount();
                    ddSortDto.setLimitAmount(BigDecimal.ZERO);
                }
                ddSortDto.setIsFMSRequest(1);
                if(StringUtils.isBlank(ddSortDto.getBankName())) {
                    errorMessage = "'Bank Name' is a required field";
                }else if(ddSortDto.getBankName().length() > 78) {
                    errorMessage = ApplicationConstants.DD_BANK_NAME_RANGE;
                }

                if(StringUtils.isBlank(ddSortDto.getBankAccount())) {
                    errorMessage += errorMessage.length() > 0 ? " | 'Bank Account' is a required field" : " 'Bank Account' is a required field";
                }
                else if(ddSortDto.getBankAccount().length() > 17) {
                    errorMessage += errorMessage.length() > 0 ? " | 'Bank Account' should not exceed 17 digits " : "'Bank Account' should not exceed 17 digits";
                }
                else if(!ddSortDto.getBankAccount().matches("[0-9]+")){
                    errorMessage += errorMessage.length() > 0 ? " | "+ ApplicationConstants.Invalid_Bank_Account_Number : ApplicationConstants.Invalid_Bank_Account_Number;
                }

                if(StringUtils.isBlank(ddSortDto.getBankRoute())) {
                    errorMessage += errorMessage.length() > 0 ? " | 'Bank Route' is a required field" : " 'Bank Route' is a required field" ;
                }else {
                    if(Pattern.matches("4|5|9", ddSortDto.getBankRoute().substring(0, 1))) {
                        errorMessage += errorMessage.length() > 0 ? " | Invalid bank routing number" : "Invalid bank routing number";
                    }else if(ddSortDto.getBankRoute().length() < 9) {
                        errorMessage += errorMessage.length() > 0 ? " | Invalid bank routing number" : "Invalid bank routing number";
                    }else {
                        boolean validation = CommonUtil.validateBankRoutingNumber(ddSortDto.getBankRoute().trim());
                        if(!validation) {
                            errorMessage += errorMessage.length() > 0 ? " | Invalid bank routing number" : "Invalid bank routing number";
                        }
                    }
                }
                if(StringUtils.isBlank(ddSortDto.getSplitBy())) {
                    errorMessage += errorMessage.length() > 0 ? " | splitBy is a required field": "splitBy is a required field";
                } else {
//                    if(ddSortDto.getSplitBy().equals("P") && (!(eorEmployeeService.isValidNumber(ddSortDto.getPercentAmount(), false))
//                            || ddSortDto.getPercentAmount()==0)) {
//                        errorMessage += errorMessage.length() > 0 ? " | Percentage Amount should be greater than 0":"Percentage Amount should be greater than 0";
//                    }
                }
                if(!errorMessage.isEmpty()) {
                    return errorMessage;
                }
            }
            if (splitBy != null && splitBy.equals("P") && totalPercent != 100) {
                errorMessage = "Fail, Check your percentages. Please make sure the percentage amounts add up to 100%";
                return errorMessage;
            }
            if((onBoardingDirectDepositDto.getDirectDeposits().size() == 2 && (bankName.equalsIgnoreCase(onBoardingDirectDepositDto.getDirectDeposits().get(1).getBankName()) && bankRouteNum.equalsIgnoreCase(onBoardingDirectDepositDto.getDirectDeposits().get(1).getBankRoute()) && bankAccount.equalsIgnoreCase(onBoardingDirectDepositDto.getDirectDeposits().get(1).getBankAccount())))
                    ||(onBoardingDirectDepositDto.getDirectDeposits().size() == 3 && (bankName.equalsIgnoreCase(onBoardingDirectDepositDto.getDirectDeposits().get(2).getBankName()) && bankRouteNum.equalsIgnoreCase(onBoardingDirectDepositDto.getDirectDeposits().get(2).getBankRoute()) && bankAccount.equalsIgnoreCase(onBoardingDirectDepositDto.getDirectDeposits().get(2).getBankAccount())))){
                errorMessage = "Payment with same Bank Name, Bank Route and Bank Account cannot be duplicated";
                return errorMessage;
            }
            if(splitBy.equals("F")) {
                if ((onBoardingDirectDepositDto.getDirectDeposits().size() == 1 && onBoardingDirectDepositDto.getDirectDeposits().get(0).getLimitAmount().compareTo(BigDecimal.ZERO) != 0)
                        ||(onBoardingDirectDepositDto.getDirectDeposits().size() == 2 && onBoardingDirectDepositDto.getDirectDeposits().get(1).getLimitAmount().compareTo(BigDecimal.ZERO) != 0)
                        ||(onBoardingDirectDepositDto.getDirectDeposits().size() == 3 && onBoardingDirectDepositDto.getDirectDeposits().get(2).getLimitAmount().compareTo(BigDecimal.ZERO) != 0)) {
                    errorMessage = "Payment Error, The last payment must accept the available balance. Please indicate $0.00 amount for the last payment.";
                    return errorMessage;
                }
            }
        } else {
            errorMessage = "Fail, Employee with SSN "+ssn.replace(ssn.substring(0, 5), "XXX-XX-")+" not found";
        }
        return errorMessage;
    }

    @Override
    public EorEmployeeMaster getEmployeeNameDetailsBySsn(String ssn) throws Exception {
        EorEmployeeMaster employeeNameDetails = new EorEmployeeMaster();
        employeeNameDetails = employeeOnboardingDao.getEmployeeNameDetailsBySsn(ssn);
        return employeeNameDetails;
    }

    @Override
    public List<ExternalRequestDto> getPayrollInputInformationByTrackingId (Long batchId, String packageTrackingId) {
        List<ExternalRequestDto> payrollInputInfo = new ArrayList<>();
        payrollInputInfo = employeeOnboardingDao.getPayrollInputInformationByTrackingId(batchId, packageTrackingId);
        return payrollInputInfo;
    }
}
