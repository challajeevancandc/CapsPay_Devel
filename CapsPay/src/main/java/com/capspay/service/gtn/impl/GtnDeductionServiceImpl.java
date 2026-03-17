package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.Date;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;
import java.util.stream.Collectors;

import com.capspay.dao.common.CommonDao;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.gtn.GtnDeductionDao;
import com.capspay.dao.gtn.InvoiceMessageDao;
import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.setup.ContractUnionScheduleOccupationDto;
import com.capspay.dto.timecard.DeductionDto;
import com.capspay.dto.timecard.HtgCurrentPeriodDeductionDto;
import com.capspay.dto.timecard.HtgDeductionDto;
import com.capspay.dto.timecard.VacationHolidayGross;
import com.capspay.model.gtn.InvoiceMessage;
import com.capspay.service.gtn.GtnDeductionService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.symmetry.ste.BenefitType;

@Service(value = "gtnDeductionService")
@Transactional
public class GtnDeductionServiceImpl extends DeductionHelperService implements GtnDeductionService {

    private static final Logger logger = LoggerFactory.getLogger(GtnDeductionServiceImpl.class);

    @Autowired
    GtnDeductionDao gtnDeductionDao;

    @Autowired
    HtgDeductionService htgDeductionService;

    @Autowired
    InvoiceMessageDao invoiceMessageDao;

    @Autowired
    CommonDao commonDao;

    @Override
    @Transactional (propagation = Propagation.REQUIRES_NEW)
    public Map<Integer, List<GtnDeductionDto>> calculateGtnDeductions(Long invoiceGroupId, String payDate, Integer updateUser) {

        logger.info("GtnDeductionServiceImpl -> calculateGtnDeductions");
        DeductionDto deductionDto = new DeductionDto();
        deductionDto.preTaxDeductions = new TreeMap<String, DeductionDto>();
        deductionDto.postTaxDeductions = new TreeMap<String, DeductionDto>();

        Map<Integer, List<GtnDeductionDto>> employeeDeductions = new HashMap<Integer, List<GtnDeductionDto>>();
        BenefitType nqdc = new BenefitType("NQDC", 101);
        try {
            // get All deductions for the Invoice
            List<HtgDeductionDto> gtnDeductionList = gtnDeductionDao.getGtnDeductionList(invoiceGroupId, payDate);
            HtgDeductionDto gtnDeductionDto = new HtgDeductionDto();
            DeductionDto detailDeduction = new DeductionDto();

            if (gtnDeductionList != null && !gtnDeductionList.isEmpty()) {
                if (gtnDeductionList.get(0).getErrorMessage() != null) {
                    List<GtnDeductionDto> erroredList = new ArrayList<GtnDeductionDto>();
                    GtnDeductionDto errorDto = new GtnDeductionDto();
                    errorDto.setErrorMessage(gtnDeductionList.get(0).getErrorMessage());
                    erroredList.add(errorDto);
                    employeeDeductions.put(-1, erroredList);
                } else {
                    Integer previousEorEmployeeId = -1;
                    Long previousTimecardHeaderId = -1L;
                    Integer previousWorkPeriod = -1;
                    String previousUnionId = ApplicationConstants.EMPTY_STRING;
                    BigDecimal priorRecordDedAmt = BigDecimal.ZERO;

                    Integer preTaxSequence = 1;
                    Integer postTaxSequence = 1;

                    Map<Integer, List<HtgDeductionDto>> groupedByEorEmployeeId = gtnDeductionList.stream()
                            .filter(dto -> "EOR".equals(dto.getDeductionType()))
                            .collect(Collectors.groupingBy(HtgDeductionDto::getEorEmployeeId));

                    gtnDeductionList.removeIf(dto -> "EOR".equals(dto.getDeductionType()));
                    groupedByEorEmployeeId.forEach((eorId, deductions) -> {

                        Map<String, Map<Integer, Long>> typeTimecardByPeriod = new HashMap<>();
                        List<HtgDeductionDto> filteredList = new ArrayList<>();

                        deductions.sort(Comparator.comparing(HtgDeductionDto::getTimecardHeaderId));

                        for (HtgDeductionDto dto : deductions) {
                            int typeId = dto.getDeductionTypeId();
                            Long timecardHeaderId = dto.getTimecardHeaderId();
                            String startOfWeek = dto.getStartOfWeek();
                            if ("AP".equals(dto.getPayCycle())) {
                                if ("F".equalsIgnoreCase(CommonUtil.nullCheck(dto.getCalculateBy()))) {
                                    Map<String, Object> payPeriodMap = gtnDeductionDao.getPayPeriodAndPayPeriodDate(dto.getEorEmployeeDeductionId(), dto.getEorEmployeeId(), dto.getClientId());
                                    if (!CommonUtil.isNullOrEmpty(payPeriodMap)) {
                                        String payPeriodType;
                                        String anchorDate;
                                        Integer clientId = "".equals(CommonUtil.nullCheck(payPeriodMap.get("clientId").toString())) ? 0 : Integer.parseInt(payPeriodMap.get("clientId").toString());
                                        String payPeriod = "".equals(CommonUtil.nullCheck(payPeriodMap.get("payPeriod").toString())) ? ApplicationConstants.EMPTY_STRING : payPeriodMap.get("payPeriod").toString();
                                        Object restrictToClientParentObj = payPeriodMap.get("isRestrictToClientParent");
                                        Object hasPayPeriodObj = payPeriodMap.get("hasPayPeriod");
                                        Integer hasPayPeriod = 0;
                                        if (hasPayPeriodObj != null) {
                                            if (hasPayPeriodObj instanceof Boolean) {
                                                hasPayPeriod = (Boolean) hasPayPeriodObj ? 1 : 0;
                                            } else {
                                                String value = hasPayPeriodObj.toString().trim();
                                                if ("true".equalsIgnoreCase(value)) {
                                                    hasPayPeriod = 1;
                                                } else if ("false".equalsIgnoreCase(value)) {
                                                    hasPayPeriod = 0;
                                                } else if (!value.isEmpty()) {
                                                    hasPayPeriod = Integer.parseInt(value);
                                                }
                                            }
                                        }
                                        if (hasPayPeriod == 1) {
                                            // Use client configured pay period
                                            payPeriodType = payPeriod;
                                            // Anchor date from client configuration
                                            anchorDate = payPeriodMap.get("payPeriodDate") != null ? payPeriodMap.get("payPeriodDate").toString() : ApplicationConstants.EMPTY_STRING;
                                        } else {
                                            // Default behavior when no pay period configured
                                            payPeriodType = "Weekly";
                                            // Force Sun–Sat pattern
                                            // We will derive Sunday from timecard StartOfWeek
                                            anchorDate = startOfWeek;
                                        }
                                        Integer isRestrictToClientParent = 0;
                                        if (restrictToClientParentObj != null) {
                                            if (restrictToClientParentObj instanceof Boolean) {
                                                isRestrictToClientParent = (Boolean) restrictToClientParentObj ? 1 : 0;
                                            } else {
                                                String value = restrictToClientParentObj.toString().trim();
                                                if ("true".equalsIgnoreCase(value)) {
                                                    isRestrictToClientParent = 1;
                                                } else if ("false".equalsIgnoreCase(value)) {
                                                    isRestrictToClientParent = 0;
                                                } else if (!value.isEmpty()) {
                                                    isRestrictToClientParent = Integer.parseInt(value);
                                                }
                                            }
                                        }
                                        Map<String, String> dates = null;
                                        try {
                                            dates = this.calculateRollingPayPeriod(payPeriodType, anchorDate, startOfWeek, hasPayPeriod, timecardHeaderId);
                                        } catch (Exception e) {
                                            throw new RuntimeException(e);
                                        }
                                        if (!dates.isEmpty()) {
                                            //Map<String, Object> workPeriods = getWorkPeriodKey(startOfWeek, "Work_Period_W");
                                            String workPeriodKey = dates.get("workPeriodKey");
                                            String startPayPeriodDate = dates.get("startPayPeriodDate");
                                            String endPayPeriodDate = dates.get("endPayPeriodDate");
                                            //List<String> dates = workPeriods.get("dates") == null ? new ArrayList<>() : (List<String>) workPeriods.get("dates");

                                            //dto.setDates(dates);
                                            dto.setWorkPeriodKey(workPeriodKey);
                                            dto.setStartPayPeriodDate(startPayPeriodDate);
                                            dto.setEndPayPeriodDate(endPayPeriodDate);
                                            dto.setClientId(clientId);
                                            dto.setIsRestrictToClientParent(isRestrictToClientParent);
                                            typeTimecardByPeriod.putIfAbsent(workPeriodKey, new HashMap<>());
                                            Map<Integer, Long> typeMap = typeTimecardByPeriod.get(workPeriodKey);
                                            if (!typeMap.containsKey(typeId)) {
                                                // First occurrence of this type in this work period
                                                typeMap.put(typeId, timecardHeaderId);
                                                dto.setIsNotTaken(0);

                                            } else {
                                                Long storedTimecardId = typeMap.get(typeId);
                                                if (storedTimecardId.equals(timecardHeaderId)) {
                                                    // Same timecard → allow duplicate
                                                    dto.setIsNotTaken(0);
                                                } else {
                                                    // Same employee + same period + different timecard → block
                                                    dto.setIsNotTaken(1);
                                                    dto.setIsNotTakenForEorDeduction(1);
                                                }
                                            }
                                        }
                                    }
                                } else if ("P".equalsIgnoreCase(CommonUtil.nullCheck(dto.getCalculateBy()))) {
                                    dto.setIsNotTaken(0);
                                }
                            }
                            filteredList.add(dto);
                            groupedByEorEmployeeId.put(eorId, filteredList);
                        }
                    });
                    groupedByEorEmployeeId.values().forEach(gtnDeductionList::addAll);

                    Iterator<HtgDeductionDto> listIterator = gtnDeductionList.iterator();

                    if (listIterator.hasNext()) {
                        gtnDeductionDto = listIterator.next();
                    } else {
                        gtnDeductionDto = null;
                    }

                    while (gtnDeductionDto != null) {

                        if (!gtnDeductionDto.getEorEmployeeId().equals(previousEorEmployeeId)) {
                            preTaxSequence = 1;
                            postTaxSequence = 1;
                            //gtnSavedDeduction = new ArrayList<GtnDeductionDto>();
                        }
                        Integer previousContractUnionId = -1;
                        previousEorEmployeeId = gtnDeductionDto.getEorEmployeeId();
                        previousTimecardHeaderId = gtnDeductionDto.getTimecardHeaderId();
                        previousUnionId = gtnDeductionDto.getUnionId();
                        previousWorkPeriod = gtnDeductionDto.getWorkPeriod();

                        BeanUtils.copyProperties(gtnDeductionDto, deductionDto);
                        deductionDto.setDeductionTypes(gtnDeductionDto.getDeductionType());
                        deductionDto.setInvoiceGroupId(invoiceGroupId);
                        deductionDto.setPayDate(payDate);
                        deductionDto.setUpdateUser(updateUser);

                        while (gtnDeductionDto != null && gtnDeductionDto.getEorEmployeeId().equals(previousEorEmployeeId)
                                && gtnDeductionDto.getTimecardHeaderId().equals(previousTimecardHeaderId)
                                && gtnDeductionDto.getWorkPeriod().equals(previousWorkPeriod)
                                && gtnDeductionDto.getUnionId().equalsIgnoreCase(previousUnionId)) {

                            BeanUtils.copyProperties(gtnDeductionDto, deductionDto);

                            deductionDto.setPayDate(payDate);
                            deductionDto.setDeductionTypes(gtnDeductionDto.getDeductionType());

                            if (!gtnDeductionDto.getContractUnionId().equals(previousContractUnionId)) {

                                //Change of Contract - get updated totals
                                getEmployeeTotalsForPeriod(deductionDto);        // sp in loop
                                if (deductionDto.getContractUnionDeductionId() == null || deductionDto.getContractUnionDeductionId() <= 0) {
                                    previousContractUnionId = gtnDeductionDto.getContractUnionId();
                                }
                            }

                            switch (gtnDeductionDto.getSymmetryTaxId()) {
                                case 1:
                                    deductionDto.setDeductionType(BenefitType._125);
                                    break;
                                case 2:
                                    deductionDto.setDeductionType(BenefitType._401K);
                                    break;
                                case 3:
                                    deductionDto.setDeductionType(BenefitType._403B);
                                    break;
                                case 4:
                                    deductionDto.setDeductionType(BenefitType._457);
                                    break;
                                case 0:
                                    if ("Roth 401K".equalsIgnoreCase(gtnDeductionDto.getDeductionClass())) {
                                        deductionDto.setDeductionType(BenefitType._Roth401K);
                                    } else {
                                        deductionDto.setDeductionType(null);
                                    }
                                    break;
                                case 7:
                                    deductionDto.setDeductionType(BenefitType._Roth403B);
                                    break;
                                case 8:
                                    deductionDto.setDeductionType(BenefitType._FSA);
                                    break;
                                case 9:
                                    deductionDto.setDeductionType(BenefitType._HSA);
                                    break;
                                case 10:
                                    deductionDto.setDeductionType(BenefitType._SimpleIRA);
                                    break;
                                case 100:
                                    deductionDto.setDeductionType(BenefitType._Custom);
                                    break;
                                case 101:
                                    deductionDto.setDeductionType(nqdc);
                                    break;
                                default:
                                    deductionDto.setDeductionType(null);
                            }

                            deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
                            deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
                            //deductionDto.setCalculatedDeduction(gtnDeductionDto.getCalculateRate());
                            gtnDeductionDto = this.calculateEorPayPeriodDeductions(gtnDeductionDto, invoiceGroupId, deductionDto);
                            if (gtnDeductionDto.getIsNotTaken() == 0) {

                                // Calculating Deductions
                                calculateDeductions(deductionDto);

                                if (deductionDto.getIsActive() == 1) {

                                    if (deductionDto.getPayCycle().equals("AP") && deductionDto.getAmountCalculatedOn().compareTo(BigDecimal.ZERO) > 0) {

                                        //Current Period Limit or Flat
                                        if (deductionDto.getCapWorkPeriodAmount().compareTo(BigDecimal.ZERO) > 0 || (deductionDto.getCalcOn().equals("F") && deductionDto.getCalculateRate().compareTo(BigDecimal.ZERO) > 0)) {
                                            if (!(
                                                    BenefitType._401K.equals(deductionDto.getDeductionType()) ||
                                                            BenefitType._Roth401K.equals(deductionDto.getDeductionType()) ||
                                                            BenefitType._403B.equals(deductionDto.getDeductionType()) ||
                                                            BenefitType._Roth403B.equals(deductionDto.getDeductionType())
                                            )) {
                                                if (deductionDto.getCapWorkPeriodAmount().compareTo(BigDecimal.ZERO) == 0 || deductionDto.getCalculateRate().compareTo(deductionDto.getCapWorkPeriodAmount()) < 0) {
                                                    deductionDto.setCapWorkPeriodAmount(deductionDto.getCalculateRate());
                                                }
                                            }
                                            checkWorkPeriodLimit(deductionDto);
                                        }
                                    }

                                    if ((deductionDto.getPayCycle().equals("AP") || deductionDto.getPayCycle().equals("PC") || deductionDto.getPayCycle().equals("OT") || deductionDto.getPayCycle().equals("BD"))
                                            && (deductionDto.getCalculatedDeduction().compareTo(BigDecimal.ZERO) > 0)) {

                                        // if CAP Monthly limit Amount is specified check MTD
                                        if ((deductionDto.getCapMonthAmount().compareTo(BigDecimal.ZERO) > 0)) {
                                            checkMonthLimit(deductionDto);
                                        }

                                        //if CAP Annual limit Amount is specified check YTD
                                        if ((deductionDto.getCapYtdAmount().compareTo(BigDecimal.ZERO) > 0)) {
                                            checkYtdLimit(deductionDto, priorRecordDedAmt);
                                        }

                                        //if CAP Life time limit Amount is specified check LTD
                                        if (deductionDto.getCapLifetimeAmount().compareTo(BigDecimal.ZERO) > 0) {
                                            checkLtdLimit(deductionDto);
                                        }
                                    }
                                }

                            } else if (deductionDto.getIsNotTakenForEorDeduction() == 1) {
                                deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
                                deductionDto.setIsNotTaken(0);
                                gtnDeductionDto.setIsNotTaken(0);
                            } else {
                                deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
                                deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
                            }

                            detailDeduction = new DeductionDto();
                            BeanUtils.copyProperties(deductionDto, detailDeduction);
                            if (gtnDeductionDto.getIsPreTax() == 1) {
                                // Pre Tax Deductions
                                detailDeduction.setSequence(preTaxSequence);
                                deductionDto.preTaxDeductions.put(gtnDeductionDto.getEorEmployeeId() + "-" + preTaxSequence, detailDeduction);
                                preTaxSequence++;

                            } else {
                                //Post Tax deductions
                                detailDeduction.setSequence(postTaxSequence);
                                deductionDto.postTaxDeductions.put(gtnDeductionDto.getEorEmployeeId() + "-" + postTaxSequence, detailDeduction);
                                postTaxSequence++;
                            }
                            if (listIterator.hasNext()) {
                                gtnDeductionDto = listIterator.next();
                                if (gtnDeductionDto.getEorEmployeeId().equals(previousEorEmployeeId) && (deductionDto.getDeductionType() != null) && (BenefitType._401K.equals(deductionDto.getDeductionType()) ||
                                        BenefitType._Roth401K.equals(deductionDto.getDeductionType()) ||
                                        BenefitType._403B.equals(deductionDto.getDeductionType()) ||
                                        BenefitType._Roth403B.equals(deductionDto.getDeductionType()))) {
                                    priorRecordDedAmt = priorRecordDedAmt.add(deductionDto.getCalculatedDeduction());
                                } else {
                                    priorRecordDedAmt = BigDecimal.ZERO;
                                }
                            } else {
                                gtnDeductionDto = null;
                                priorRecordDedAmt = BigDecimal.ZERO;
                            }
                        }
                        if ((gtnDeductionDto == null && previousEorEmployeeId > 0) || !gtnDeductionDto.getEorEmployeeId().equals(previousEorEmployeeId)) {
                            // Save calculated Deductions
                            deductionDto.setIsGTN(true);
                            deductionDto.setDeductionDate(payDate);
                            deductionDto.setUpdateUser(updateUser);
                            List<GtnDeductionDto> deductionList = saveOrUpdateTimecardDeductions(deductionDto);    //sp
                            if (deductionList != null && !deductionList.isEmpty()) {
                                employeeDeductions.put(deductionDto.getEorEmployeeId(), deductionList);
                            }
                        }
                    }
                }
            }
        } catch (Exception e) {
            commonDao.saveAPILog("calculateGtnDeductions","Exception", "Exception Occured due to : "+ ExceptionUtils.getStackTrace(e),null);
        }
        return employeeDeductions;
    }

    private void checkLtdLimit(DeductionDto deductionDto) {

        HtgCurrentPeriodDeductionDto htgCurrentPeriodDeductionDto = new HtgCurrentPeriodDeductionDto();
        InvoiceMessage invoiceMessage = new InvoiceMessage();

        // get Previous Deduction amount if it has LTD
        BigDecimal periodDeduction = getPreviousDeductionAmount(deductionDto, "LTD");

        htgCurrentPeriodDeductionDto = gtnDeductionDao.getSumOfDeductionYtd(deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getEorEmployeeDeductionId(), deductionDto.getPayDate(), deductionDto.getDeductionTypeId(), deductionDto.getContractUnionDeductionId());

        if (htgCurrentPeriodDeductionDto != null) {
            periodDeduction = periodDeduction.add(htgCurrentPeriodDeductionDto.getDeductionAmount());
            if (!(deductionDto.getCapLifetimeAmount().compareTo(BigDecimal.ZERO) == 0) && periodDeduction.compareTo(deductionDto.getCapLifetimeAmount()) >= 0) {
                deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
                invoiceMessage.setSeverity(ApplicationConstants.WARNING);
                invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " already Capped for Life Time Amount in Batch " + deductionDto.getBatchId());
                invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
                invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
                if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
                    invoiceMessage.setInvoiceGroupId(null);
                }
                if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
                    invoiceMessage.setInvoiceSheetId(null);
                }
                invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
            } else {
                if (periodDeduction.compareTo(BigDecimal.ZERO) > 0) {
                    if (periodDeduction.compareTo(deductionDto.getCapLifetimeAmount()) < 0) {
                        if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(deductionDto.getCapLifetimeAmount()) > 0) {
                            deductionDto.setCalculatedDeduction(deductionDto.getCapLifetimeAmount().subtract(periodDeduction));
                            invoiceMessage.setSeverity(ApplicationConstants.WARNING);
                            invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for Life Time Amount in Batch " + deductionDto.getBatchId());
                            invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
                            invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());

                            if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
                                invoiceMessage.setInvoiceGroupId(null);
                            }
                            if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
                                invoiceMessage.setInvoiceSheetId(null);
                            }
                            invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
                        }
                    } else if (deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapLifetimeAmount()) > 0) {
                        deductionDto.setCalculatedDeduction(deductionDto.getCapLifetimeAmount());
                        invoiceMessage.setSeverity(ApplicationConstants.WARNING);
                        invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for Life Time Amount in Batch " + deductionDto.getBatchId());
                        invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
                        invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
                        if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
                            invoiceMessage.setInvoiceGroupId(null);
                        }
                        if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
                            invoiceMessage.setInvoiceSheetId(null);
                        }
                        invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
                    }
                }
            }
        }
    }

    private void checkYtdLimit(DeductionDto deductionDto, BigDecimal priorRecordDedAmt) {

        HtgCurrentPeriodDeductionDto htgCurrentPeriodDeductionDto = new HtgCurrentPeriodDeductionDto();

        InvoiceMessage invoiceMessage = new InvoiceMessage();

        BigDecimal capYtd = deductionDto.getCapYtdAmount().add(deductionDto.getTopUpLimit());

        if (deductionDto.getTopUpLimit().compareTo(deductionDto.getCapYtdAmount()) > 0) {
            // Top up includes original YTD Cap
            capYtd = deductionDto.getTopUpLimit();
        }
        // get Previous Deduction amount if it has YTD
        BigDecimal periodDeduction = getPreviousDeductionAmount(deductionDto, "YTD");


        if ((deductionDto.getDeductionType() != null) && (BenefitType._401K.equals(deductionDto.getDeductionType()) ||
                BenefitType._Roth401K.equals(deductionDto.getDeductionType()) ||
                BenefitType._403B.equals(deductionDto.getDeductionType()) ||
                BenefitType._Roth403B.equals(deductionDto.getDeductionType()))) {
            // For 401K
            htgCurrentPeriodDeductionDto = gtnDeductionDao.getSumOf401KDeductionYtd(deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getSymmetryTaxId(), deductionDto.getPayDate(), deductionDto.getDeductionTypeId());
        } else {
            htgCurrentPeriodDeductionDto = gtnDeductionDao.getSumOfDeductionYtd(deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getEorEmployeeDeductionId(), deductionDto.getPayDate(), deductionDto.getDeductionTypeId(), deductionDto.getContractUnionDeductionId());
        }
        if (htgCurrentPeriodDeductionDto != null) {
            periodDeduction = periodDeduction.add(htgCurrentPeriodDeductionDto.getDeductionAmount().add(priorRecordDedAmt));

            if (!(capYtd.compareTo(BigDecimal.ZERO) == 0) && periodDeduction.compareTo(capYtd) >= 0) {
                // Nothing to do deduction already processed for this Work Period
                deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
                invoiceMessage.setSeverity(ApplicationConstants.WARNING);
                invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Already Capped for YTD in Batch " + deductionDto.getBatchId());
                invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
                invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
                if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
                    invoiceMessage.setInvoiceGroupId(null);
                }
                if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
                    invoiceMessage.setInvoiceSheetId(null);
                }
                invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
            } else {
                if (periodDeduction.compareTo(BigDecimal.ZERO) > 0) {

                    if (periodDeduction.compareTo(capYtd) < 0) {
                        if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(capYtd) > 0) {
                            // Adjust Deduction for
                            // Month Limit
                            deductionDto.setCalculatedDeduction(capYtd.subtract(periodDeduction));
                            invoiceMessage.setSeverity(ApplicationConstants.WARNING);
                            invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for YTD in Batch " + deductionDto.getBatchId());
                            invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
                            invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
                            if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
                                invoiceMessage.setInvoiceGroupId(null);
                            }
                            if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
                                invoiceMessage.setInvoiceSheetId(null);
                            }
                            invoiceMessageDao.saveInvoiceMessage(invoiceMessage);

                            BigDecimal totalAfterCurrentPeriod =
                                    periodDeduction.add(deductionDto.getCalculatedDeduction());

                            if (Integer.valueOf(1).equals(deductionDto.getIsHighlyCompensated())
                                    && Integer.valueOf(1).equals(deductionDto.getIsAllow401KCatchUp())
                                    && (BenefitType._401K.equals(deductionDto.getDeductionType())
                                    || BenefitType._403B.equals(deductionDto.getDeductionType()))
                                    && BigDecimal.ZERO.compareTo(deductionDto.getTopUpLimit()) == 0
                                    && totalAfterCurrentPeriod.compareTo(deductionDto.getCapYtdAmount()) >= 0) {

                                invoiceMessage.setMessageType("GTN Deductions");
                                invoiceMessage.setSeverity(ApplicationConstants.WARNING);

                                invoiceMessage.setMessage(
                                        "For Highly Compensated employees "
                                                + deductionDto.getFirstName() + " "
                                                + deductionDto.getLastName()
                                                + ", catch-up and super catch-up contributions must be Roth."
                                );

                                invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
                                invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
                                invoiceMessage.setDeleted(0);
                                invoiceMessage.setCreatedDatetime(new Date());

                                if (invoiceMessage.getInvoiceGroupId() == null
                                        || invoiceMessage.getInvoiceGroupId() == 0) {
                                    invoiceMessage.setInvoiceGroupId(null);
                                }

                                invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
                            }
                        }
                    }
                } else if (deductionDto.getCalculatedDeduction().compareTo(capYtd) > 0 && capYtd.compareTo(BigDecimal.ZERO) > 0) {
                    deductionDto.setCalculatedDeduction(capYtd);
                    invoiceMessage.setSeverity(ApplicationConstants.WARNING);
                    invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for YTD in Batch " + deductionDto.getBatchId());
                    invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
                    invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
                    if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
                        invoiceMessage.setInvoiceGroupId(null);
                    }
                    if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
                        invoiceMessage.setInvoiceSheetId(null);
                    }
                    invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
                    if (Integer.valueOf(1).equals(deductionDto.getIsHighlyCompensated())
                            && Integer.valueOf(1).equals(deductionDto.getIsAllow401KCatchUp())
                            && (BenefitType._401K.equals(deductionDto.getDeductionType())
                            || BenefitType._403B.equals(deductionDto.getDeductionType()))
                            && BigDecimal.ZERO.compareTo(deductionDto.getTopUpLimit()) == 0
                            && capYtd.compareTo(deductionDto.getCapYtdAmount()) >= 0) {

                        invoiceMessage.setMessageType("GTN Deductions");
                        invoiceMessage.setSeverity(ApplicationConstants.WARNING);

                        invoiceMessage.setMessage(
                                "For Highly Compensated employees "
                                        + deductionDto.getFirstName() + " "
                                        + deductionDto.getLastName()
                                        + ", catch-up and super catch-up contributions must be Roth."
                        );

                        invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
                        invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
                        invoiceMessage.setDeleted(0);
                        invoiceMessage.setCreatedDatetime(new Date());

                        if (invoiceMessage.getInvoiceGroupId() == null
                                || invoiceMessage.getInvoiceGroupId() == 0) {
                            invoiceMessage.setInvoiceGroupId(null);
                        }

                        invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
                    }
                }
            }
        }
    }

    private void checkMonthLimit(DeductionDto deductionDto) {

        HtgCurrentPeriodDeductionDto htgCurrentPeriodDeductionDto = new HtgCurrentPeriodDeductionDto();
        InvoiceMessage invoiceMessage = new InvoiceMessage();

        // get Previous Deduction amount if it has MTD
        BigDecimal periodDeduction = getPreviousDeductionAmount(deductionDto, "MTD");

        // get MTD sum deduction amount
        htgCurrentPeriodDeductionDto = gtnDeductionDao.getSumOfDeductionMtd(deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getEorEmployeeDeductionId(), deductionDto.getContractUnionDeductionId(), deductionDto.getPayDate());

        if (htgCurrentPeriodDeductionDto != null) {
            periodDeduction = periodDeduction.add(htgCurrentPeriodDeductionDto.getDeductionAmount());

            if (!(deductionDto.getCapMonthAmount().compareTo(BigDecimal.ZERO) == 0) && periodDeduction.compareTo(deductionDto.getCapMonthAmount()) >= 0) {
                // Nothing to do deduction already processed for this Work Period
                deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
                invoiceMessage.setSeverity(ApplicationConstants.WARNING);
                invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Already Capped for MTD");
                invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
                invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
                if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
                    invoiceMessage.setInvoiceGroupId(null);
                }
                if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
                    invoiceMessage.setInvoiceSheetId(null);
                }
                invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
            } else {
                if (periodDeduction.compareTo(BigDecimal.ZERO) > 0) {
                    if (periodDeduction.compareTo(deductionDto.getCapMonthAmount()) < 0) {
                        if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(deductionDto.getCapMonthAmount()) > 0) {
                            // Adjust Deduction for Month Limit
                            deductionDto.setCalculatedDeduction(deductionDto.getCapMonthAmount().subtract(periodDeduction));
                            invoiceMessage.setSeverity(ApplicationConstants.WARNING);
                            invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for MTD");
                            invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
                            invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
                            if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
                                invoiceMessage.setInvoiceGroupId(null);
                            }
                            if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
                                invoiceMessage.setInvoiceSheetId(null);
                            }
                            invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
                        }
                    }
                } else if (deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapMonthAmount()) > 0 && deductionDto.getCapMonthAmount().compareTo(BigDecimal.ZERO) > 0) {
                    deductionDto.setCalculatedDeduction(deductionDto.getCapMonthAmount());
                    invoiceMessage.setSeverity(ApplicationConstants.WARNING);
                    invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for MTD");
                    invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
                    invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
                    if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
                        invoiceMessage.setInvoiceGroupId(null);
                    }
                    if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
                        invoiceMessage.setInvoiceSheetId(null);
                    }
                    invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
                }
            }
        }
    }

    private void checkWorkPeriodLimit(DeductionDto deductionDto) {

        HtgCurrentPeriodDeductionDto htgCurrentPeriodDeductionDto = new HtgCurrentPeriodDeductionDto();
        InvoiceMessage invoiceMessage = new InvoiceMessage();

        // get Previous Deduction amount
        BigDecimal periodDeduction = getPreviousDeductionAmount(deductionDto, "PERIOD");

        // Get Curreent period Deduction Amount
        htgCurrentPeriodDeductionDto = gtnDeductionDao.getSumOfDeductionForCurrentPeriod(deductionDto.getInvoiceGroupId(), deductionDto.getEorEmployeeId(), deductionDto.getEorEmployeeDeductionId(), deductionDto.getContractUnionDeductionId(), deductionDto.getWorkPeriod(), deductionDto.getPayDate());

        if (htgCurrentPeriodDeductionDto != null) {

            periodDeduction = periodDeduction.add(htgCurrentPeriodDeductionDto.getDeductionAmount());

            if (!(deductionDto.getCapWorkPeriodAmount().compareTo(BigDecimal.ZERO) == 0) && periodDeduction.compareTo(deductionDto.getCapWorkPeriodAmount()) >= 0) {
                deductionDto.setCalculatedDeduction(BigDecimal.ZERO);
                //Already at Period Limit
                invoiceMessage.setSeverity(ApplicationConstants.WARNING);
                invoiceMessage.setMessage("Employee - " + deductionDto.getSsn().substring(deductionDto.getSsn().length() - 4) + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Already Capped for Work Period");
                invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
                invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
                invoiceMessage.setDeleted(0);
                invoiceMessage.setMessageType("GTN Deductions");
                invoiceMessage.setCreatedDatetime(new Date());
                if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
                    invoiceMessage.setInvoiceGroupId(null);
                }
                if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
                    invoiceMessage.setInvoiceSheetId(null);
                }
                invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
            } else {
                if (periodDeduction.compareTo(BigDecimal.ZERO) > 0) {
                    if (periodDeduction.compareTo(deductionDto.getCapWorkPeriodAmount()) < 0) {
                        if (periodDeduction.add(deductionDto.getCalculatedDeduction()).compareTo(deductionDto.getCapWorkPeriodAmount()) > 0) {
                            // Adjust Deduction for Period Limit
                            deductionDto.setCalculatedDeduction(deductionDto.getCapWorkPeriodAmount().subtract(periodDeduction));
                            invoiceMessage.setSeverity(ApplicationConstants.WARNING);
                            invoiceMessage.setMessage("Employee - " + deductionDto.getSsn().substring(deductionDto.getSsn().length() - 4) + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for Work Period");
                            invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
                            invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
                            if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
                                invoiceMessage.setInvoiceGroupId(null);
                            }
                            if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
                                invoiceMessage.setInvoiceSheetId(null);
                            }
                            invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
                        }
                    }
                } else if (deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapWorkPeriodAmount()) > 0 && deductionDto.getCapWorkPeriodAmount().compareTo(BigDecimal.ZERO) > 0) {
                    // Adjust Deduction for Period Limit
                    deductionDto.setCalculatedDeduction(deductionDto.getCapWorkPeriodAmount());
                    invoiceMessage.setSeverity(ApplicationConstants.WARNING);
                    invoiceMessage.setMessage("Employee - " + deductionDto.getSsn().substring(deductionDto.getSsn().length() - 4) + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Deduction " + deductionDto.getDescription() + " Capped for Work Period");
                    invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
                    invoiceMessage.setDeleted(0);
                    invoiceMessage.setMessageType("GTN Deductions");
                    invoiceMessage.setCreatedDatetime(new Date());
                    invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
                    if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
                        invoiceMessage.setInvoiceGroupId(null);
                    }
                    if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
                        invoiceMessage.setInvoiceSheetId(null);
                    }
                    invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
                }
            }
        }
    }

    private void calculateDeductions(DeductionDto deductionDto) {
        logger.info("GtnDeductionServiceImpl -> calculateDeductions");

        InvoiceMessage invoiceMessage = new InvoiceMessage();

        if (deductionDto.getTimecardHeaderId() != null && deductionDto.getTimecardHeaderId() > 0) {
            // if it is Vacation or Holiday get Vacation Holiday Gross
            VacationHolidayGross vacationHolidayGross = gtnDeductionDao.getVacationHolidayGross(deductionDto.getTimecardHeaderId());

            if (vacationHolidayGross != null) {
                deductionDto.setPeriodVac(vacationHolidayGross.getVacationGross());
                deductionDto.setPeriodHol(vacationHolidayGross.getHolidayGross());
            }
        }

        if (deductionDto.getIsActive() == null || deductionDto.getIsActive() != 1) {
            deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
            deductionDto.setCalculateRate(BigDecimal.ZERO);
        } else {
            if (deductionDto.getCalcOn().equalsIgnoreCase("F") || deductionDto.getCalcOn().equalsIgnoreCase("G")) {	// FLAT or Gross
                deductionDto.setAmountCalculatedOn(deductionDto.getPeriodGross());

            } else if (deductionDto.getCalcOn().equalsIgnoreCase("TG")) {  // Taxable Gross
                deductionDto.setAmountCalculatedOn(deductionDto.getPeriodTaxableGross());

            } else if (deductionDto.getCalcOn().equalsIgnoreCase("PG")) { // Pensionable Gross
                deductionDto.setAmountCalculatedOn(deductionDto.getPeriodPensionableGross());

            } else if (deductionDto.getCalcOn().equalsIgnoreCase("SG")) {  // Scale Gross
                deductionDto.setAmountCalculatedOn(deductionDto.getPeriodScaleGross());

            } else if (deductionDto.getCalcOn().equalsIgnoreCase("STG") && deductionDto.getPeriod1XGross() != null) { // 1X gross
                deductionDto.setAmountCalculatedOn(deductionDto.getPeriod1XGross());

            } else if (deductionDto.getCalcOn().equalsIgnoreCase("H")) {   //Hours
                deductionDto.setAmountCalculatedOn(deductionDto.getPeriodHours());

            } else if (deductionDto.getCalcOn().equalsIgnoreCase("STH")) {
                deductionDto.setAmountCalculatedOn(deductionDto.getPeriod1xHours());

            } else if (deductionDto.getCalcOn().equalsIgnoreCase("D")) {
                deductionDto.setAmountCalculatedOn(deductionDto.getPeriodDays());
            } else {
                invoiceMessage.setSeverity(ApplicationConstants.ERROR);
                invoiceMessage.setMessage("Employee - " + deductionDto.getSsn() + ApplicationConstants.HYPHEN + deductionDto.getLastName() + ApplicationConstants.STR_COMMA_SPACE + deductionDto.getFirstName() + " - Unknown Deduction Calc By " + deductionDto.getCalculateBy() + " in Batch " + deductionDto.getBatchId());
                invoiceMessage.setCreatedUser(deductionDto.getUpdateUser());
                invoiceMessage.setInvoiceGroupId(deductionDto.getInvoiceGroupId());
                if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
                    invoiceMessage.setInvoiceGroupId(null);
                }
                if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
                    invoiceMessage.setInvoiceSheetId(null);
                }
                invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
            }

            BigDecimal actualGross = deductionDto.getPeriodPensionableGross().subtract(deductionDto.getPeriodVac()).subtract(deductionDto.getPeriodHol());

            //Reduce CalculatedOnAmount by Employee Fringes (vacation)
            if (!deductionDto.getCalcOn().equalsIgnoreCase("SG") && deductionDto.getIsExcludeVacation() == 1 && deductionDto.getPeriodVac().compareTo(BigDecimal.ZERO) > 0 && CommonUtil.nullCheck(deductionDto.getIsCalculatedOnPresumedSalary())==0) {

                if (deductionDto.getPeriodVac().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
                    deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().subtract(deductionDto.getPeriodVac()));
                } else {
                    deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
                }
            } else if (deductionDto.getCalcOn().equalsIgnoreCase("SG") && deductionDto.getIsExcludeVacation() == 0 && deductionDto.getPeriodVac().compareTo(BigDecimal.ZERO) > 0 && CommonUtil.nullCheck(deductionDto.getIsCalculatedOnPresumedSalary())==0) {
                BigDecimal actualHolidayAmount = deductionDto.getPeriodScaleGross().multiply(deductionDto.getPeriodVac().divide(actualGross, 6, BigDecimal.ROUND_HALF_UP)).setScale(2, BigDecimal.ROUND_HALF_UP);
                if (deductionDto.getPeriodVac().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
                    deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().add(actualHolidayAmount));
                } else {
                    deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
                }
            }

            if (!deductionDto.getCalcOn().equalsIgnoreCase("SG") && deductionDto.getIsExcludeHoliday() == 1 && deductionDto.getPeriodHol().compareTo(BigDecimal.ZERO) > 0 && CommonUtil.nullCheck(deductionDto.getIsCalculatedOnPresumedSalary())==0) {

                if (deductionDto.getPeriodHol().compareTo(deductionDto.getAmountCalculatedOn()) <= 0) {
                    deductionDto.setAmountCalculatedOn(deductionDto.getAmountCalculatedOn().subtract(deductionDto.getPeriodHol()));
                } else {
                    deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
                }
            } else if (deductionDto.getCalcOn().equalsIgnoreCase("SG") && deductionDto.getIsExcludeHoliday() == 0 && deductionDto.getPeriodHol().compareTo(BigDecimal.ZERO) > 0 && CommonUtil.nullCheck(deductionDto.getIsCalculatedOnPresumedSalary())==0) {
                BigDecimal actualHolidayAmount = deductionDto.getPeriodScaleGross().multiply(deductionDto.getPeriodHol().divide(actualGross, 6, BigDecimal.ROUND_HALF_UP)).setScale(2, BigDecimal.ROUND_HALF_UP);
                if (deductionDto.getPeriodHol().compareTo(CommonUtil.nullCheck(deductionDto.getAmountCalculatedOn())) <= 0) {
                    deductionDto.setAmountCalculatedOn(CommonUtil.nullCheck(deductionDto.getAmountCalculatedOn().add(actualHolidayAmount)));
                } else {
                    deductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
                }
            }

            //Calculate By

            if (deductionDto.getCalculateBy().equalsIgnoreCase("F")) {
                // Flat
                if (deductionDto.getCalcOn().equalsIgnoreCase("F")) {
                    deductionDto.setCalculatedDeduction(deductionDto.getCalculateRate());
                } else {
                    //Flat Amount per Hour or Day
                    deductionDto.setCalculatedDeduction(CommonUtil.nullCheck(deductionDto.getAmountCalculatedOn()).multiply(deductionDto.getCalculateRate().setScale(2, RoundingMode.HALF_UP)));
                }
            } else if (deductionDto.getCalculateBy().equalsIgnoreCase("P")) {
                // Percent
                deductionDto.setCalculatedDeduction(CommonUtil.nullCheck(deductionDto.getAmountCalculatedOn()).multiply(deductionDto.getCalculateRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
            }
            //apply limit
            if(deductionDto.getCapYtdAmount().compareTo(BigDecimal.ZERO) > 0 && BigDecimal.ZERO.compareTo(deductionDto.getTopUpLimit()) == 0 && deductionDto.getCalculatedDeduction().compareTo(deductionDto.getCapYtdAmount()) >= 0) {
                deductionDto.setCalculatedDeduction(deductionDto.getCapYtdAmount());
            }
        }
    }

    @Override
    public void deleteTimecardDeductionsByInvoiceGroup(Long invoiceGroupId, Integer updateUser) {
        gtnDeductionDao.deleteTimecardDeductionsByInvoiceGroup(invoiceGroupId, updateUser);
    }

    private BigDecimal getPreviousDeductionAmount(DeductionDto deductionDto, String interval) {

        BigDecimal periodDeduction = BigDecimal.ZERO;
        int j = 1;
        DeductionDto deduction;
        // Check whether deducted already based on Limits in previous Timecards
        if (deductionDto.getIsPreTax() == 1) {
            deduction = deductionDto.preTaxDeductions.get(ApplicationConstants.EMPTY_STRING + deductionDto.getEorEmployeeId() + "-" + j);
        } else {
            deduction = deductionDto.postTaxDeductions.get(ApplicationConstants.EMPTY_STRING + deductionDto.getEorEmployeeId() + "-" + j);
        }

        while (deduction != null) {
            if (((deductionDto.getDeductionTypeId().equals(deduction.getDeductionTypeId()) && deductionDto.getDescription().equals(deduction.getDescription()))
                    && (deductionDto.getSymmetryTaxId().equals(deduction.getSymmetryTaxId())
                    || (deductionDto.getSymmetryTaxId() == 2 && deduction.getSymmetryTaxId() == 6)
                    || (deductionDto.getSymmetryTaxId() == 6 && deduction.getSymmetryTaxId() == 6)))
                    && (interval.equals("LTD")
                    || (interval.equals("YTD") && ((deductionDto.getWorkPeriod() / 100) == (deduction.getWorkPeriod() / 100)))
                    || (interval.equals("MTD") && (deduction.getWorkMonth().equals(deductionDto.getWorkMonth())))
                    || ((interval.equals("PERIOD")) && (deductionDto.getWorkPeriod().equals(deduction.getWorkPeriod()))))) {

                periodDeduction = periodDeduction.add(deduction.getCalculatedDeduction());
            }
            j++;

            if (deductionDto.getIsPreTax() == 1) {
                deduction = deductionDto.preTaxDeductions.get(ApplicationConstants.EMPTY_STRING + deductionDto.getEorEmployeeId() + "-" + j);
            } else {
                deduction = deductionDto.postTaxDeductions.get(ApplicationConstants.EMPTY_STRING + deductionDto.getEorEmployeeId() + "-" + j);
            }
        }
        return periodDeduction;
    }

    public HtgDeductionDto calculateEorPayPeriodDeductions (HtgDeductionDto gtnDeductionDto, Long invoiceGroupId, DeductionDto deductionDto) throws Exception {
        try {
            if (CommonUtil.nullCheck(gtnDeductionDto.getIsNotTaken()) == 0
                    && "EOR".equalsIgnoreCase(CommonUtil.nullCheck(gtnDeductionDto.getDeductionType()))
                    && "F".equalsIgnoreCase(CommonUtil.nullCheck(gtnDeductionDto.getCalculateBy()))
                    && "AP".equals(gtnDeductionDto.getPayCycle())) {
                BigDecimal deductedAmount = gtnDeductionDao.getEmployeeFlatDeductedAmount(invoiceGroupId, gtnDeductionDto.getEorEmployeeId(), gtnDeductionDto.getEorEmployeeDeductionId(),
                        gtnDeductionDto.getStartPayPeriodDate(), gtnDeductionDto.getEndPayPeriodDate(), gtnDeductionDto.getClientId(), gtnDeductionDto.getIsRestrictToClientParent());
                if (gtnDeductionDto.getCalculateRate().compareTo(CommonUtil.nullCheck(deductedAmount)) <= 0) {
                    gtnDeductionDto.setIsNotTaken(1);
                    deductionDto.setIsNotTaken(1);
                    deductionDto.setIsNotTakenForEorDeduction(1);
                    gtnDeductionDto.setIsNotTakenForEorDeduction(1);
                }
            }
        } catch (Exception e) {
            commonDao.saveAPILog("calculateGtnDeductions", "Check For EOR Deductions", "Error in calculateEorPayPeriodDeductions for EOR Employee Deduction Id : " + gtnDeductionDto.getEorEmployeeDeductionId() + " | Error : " + e.getMessage(), null);
        }
        return gtnDeductionDto;
    }

    private Map<String, String> calculateRollingPayPeriod(String payPeriod, String anchorDateStr, String timecardDateStr, Integer hasPayPeriod, Long timecardHeaderId) throws Exception {
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
        if ("".equals(CommonUtil.nullCheck(timecardDateStr)) || "".equals(CommonUtil.nullCheck(payPeriod))) {
            return Collections.emptyMap();
        }
        try {
            LocalDate timecardDate = LocalDate.parse(timecardDateStr, formatter);
            LocalDate startPayPeriodDate;
            LocalDate endPayPeriodDate;
            // Fetch actual pay dates
            List<String> payDates = gtnDeductionDao.getPayDatesForTimecardHeader(timecardHeaderId);
            if (payDates == null || payDates.isEmpty()) {
                return Collections.emptyMap();
            }

            List<LocalDate> localPayDates = payDates.stream()
                    .map(d -> LocalDate.parse(d, formatter))
                    .sorted()
                    .collect(Collectors.toList());

            LocalDate firstDate = localPayDates.get(0);
            switch (payPeriod.toLowerCase()) {
                case "weekly":
                    if (hasPayPeriod == 1 && !"".equals(CommonUtil.nullCheck(anchorDateStr))) {
                        LocalDate anchorDate = LocalDate.parse(anchorDateStr, formatter);
                        long daysBetween = ChronoUnit.DAYS.between(anchorDate, timecardDate);
                        long weeksOffset = Math.floorDiv(daysBetween, 7L);
                        startPayPeriodDate = anchorDate.plusWeeks(weeksOffset);
                        endPayPeriodDate = startPayPeriodDate.plusDays(6);

                    } else {
                        // Default Sun-Sat week containing worked date
                        startPayPeriodDate = firstDate.minusDays(firstDate.getDayOfWeek().getValue() % 7);
                        endPayPeriodDate = startPayPeriodDate.plusDays(6);
                    }
                    break;

                case "biweekly":
                    if (hasPayPeriod == 1 && !"".equals(CommonUtil.nullCheck(anchorDateStr))) {
                        LocalDate anchorDate = LocalDate.parse(anchorDateStr, formatter);
                        long daysBetween = ChronoUnit.DAYS.between(anchorDate, timecardDate);
                        long biWeekOffset = Math.floorDiv(daysBetween, 14L);
                        startPayPeriodDate = anchorDate.plusWeeks(biWeekOffset * 2);
                        endPayPeriodDate = startPayPeriodDate.plusDays(13);
                    } else {
                        // Default: treat as weekly x2 starting Sunday
                        startPayPeriodDate = firstDate.minusDays(firstDate.getDayOfWeek().getValue() % 7);
                        endPayPeriodDate = startPayPeriodDate.plusDays(13);
                    }
                    break;

                case "semi-monthly":
                    if (firstDate.getDayOfMonth() <= 15) {
                        startPayPeriodDate = firstDate.withDayOfMonth(1);
                        endPayPeriodDate = firstDate.withDayOfMonth(15);
                    } else {
                        startPayPeriodDate = firstDate.withDayOfMonth(16);
                        endPayPeriodDate = firstDate.with(TemporalAdjusters.lastDayOfMonth());
                    }
                    break;

                case "monthly":
                    if (hasPayPeriod == 1 && !"".equals(CommonUtil.nullCheck(anchorDateStr))) {
                        LocalDate anchorDate = LocalDate.parse(anchorDateStr, formatter);
                        long monthsBetween = ChronoUnit.MONTHS.between(anchorDate, firstDate);
                        LocalDate adjusted = anchorDate.plusMonths(monthsBetween);
                        if (firstDate.isBefore(adjusted)) {
                            monthsBetween--;
                        }
                        long monthOffset = monthsBetween;
                        startPayPeriodDate = anchorDate.plusMonths(monthOffset);
                        endPayPeriodDate = startPayPeriodDate.plusMonths(1).minusDays(1);
                    } else {
                        startPayPeriodDate = firstDate.withDayOfMonth(1);
                        endPayPeriodDate = firstDate.with(TemporalAdjusters.lastDayOfMonth());
                    }
                    break;

                case "quarterly":
                    if (hasPayPeriod == 1 && !"".equals(CommonUtil.nullCheck(anchorDateStr))) {
                        LocalDate anchorDate = LocalDate.parse(anchorDateStr, formatter);
                        long monthsBetween = ChronoUnit.MONTHS.between(anchorDate, firstDate);
                        LocalDate adjusted = anchorDate.plusMonths(monthsBetween);
                        if (firstDate.isBefore(adjusted)) {
                            monthsBetween--;
                        }
                        long quarterOffset = Math.floorDiv(monthsBetween, 3);
                        startPayPeriodDate = anchorDate.plusMonths(quarterOffset * 3);
                        endPayPeriodDate = startPayPeriodDate.plusMonths(3).minusDays(1);
                    } else {
                        int currentMonth = firstDate.getMonthValue();
                        int startMonth = ((currentMonth - 1) / 3) * 3 + 1;
                        startPayPeriodDate = LocalDate.of(firstDate.getYear(), startMonth, 1);
                        endPayPeriodDate = startPayPeriodDate.plusMonths(2).with(TemporalAdjusters.lastDayOfMonth());
                    }
                    break;

                case "annually":
                    if (hasPayPeriod == 1 && !"".equals(CommonUtil.nullCheck(anchorDateStr))) {
                        LocalDate anchorDate = LocalDate.parse(anchorDateStr, formatter);
                        long yearsBetween = ChronoUnit.YEARS.between(anchorDate, firstDate);
                        LocalDate adjusted = anchorDate.plusYears(yearsBetween);
                        if (firstDate.isBefore(adjusted)) {
                            yearsBetween--;
                        }
                        startPayPeriodDate = anchorDate.plusYears(yearsBetween);
                        endPayPeriodDate = startPayPeriodDate.plusYears(1).minusDays(1);
                    } else {
                        startPayPeriodDate = LocalDate.of(firstDate.getYear(), 1, 1);
                        endPayPeriodDate = LocalDate.of(firstDate.getYear(), 12, 31);
                    }
                    break;

                default:
                    return Collections.emptyMap();
            }
            Map<String, String> period = new HashMap<>();
            period.put("startPayPeriodDate", startPayPeriodDate.format(formatter));
            period.put("endPayPeriodDate", endPayPeriodDate.format(formatter));
            period.put("workPeriodKey", startPayPeriodDate.format(formatter) + "_to_" + endPayPeriodDate.format(formatter));
            return period;
        } catch (Exception e) {
            logger.error("Error in calculating rolling pay period: " + e.getMessage());
            commonDao.saveAPILog("calculateRollingPayPeriod", "Error in calculating rolling pay period", ExceptionUtils.getStackTrace(e), null);
        }
        return Collections.emptyMap();
    }
}