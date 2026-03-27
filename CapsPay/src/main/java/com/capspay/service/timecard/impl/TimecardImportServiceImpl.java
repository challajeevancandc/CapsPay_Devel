package com.capspay.service.timecard.impl;

import com.capspay.Kafka.mapper.EorEmployeeMappingErrorsEventMapper;
import com.capspay.Kafka.mapper.utils.EorEmployeeMappingErrorsAuditMapper;
import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.EorEmployeeMappingAuditService;
import com.capspay.Kafka.service.EorEmployeeMappingErrorsEventProducerProxy;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.eor.EorEmployeeMappingErrorsAuditDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dao.timecard.PayTypeDao;
import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.client.ClientProdJobNumberDto;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.eor.*;
import com.capspay.dto.projects.ProjectLocationDto;
import com.capspay.dto.setup.DeductionTypeDto;
import com.capspay.dto.system.LocationDto;
import com.capspay.dto.system.TrackingKeySetDto;
import com.capspay.dto.timecard.HomeStateForBDDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.HourTimecardGrossDto;
import com.capspay.dto.timecard.ImportTimecardDeductionDto;
import com.capspay.dto.timecard.ImportTimecardDto;
import com.capspay.dto.timecard.ImportTimecardMessageDto;
import com.capspay.dto.timecard.PayTypeDto;
import com.capspay.mapper.HourTimecardMapper;
import com.capspay.model.eor.EorEmployeeMappingErrorsAudit;
import com.capspay.model.setup.DeductionType;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.service.batch.BatchDeductionService;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.projects.ProjectLocationService;
import com.capspay.service.setup.ContractUnionScheduleOccupationService;
import com.capspay.service.system.LocationService;
import com.capspay.service.system.TrackingKeySetService;
import com.capspay.service.timecard.DeductionService;
import com.capspay.service.timecard.FringeService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.service.timecard.TimecardImportService;
import com.capspay.service.timecard.TimecardIoService;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;
import com.capspay.utils.SourceUtil;
import com.capspay.utils.States;
import org.apache.commons.lang.exception.ExceptionUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.util.CollectionUtils;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.GtnConstants.FLAT_CALCULATION;

@Service

public class TimecardImportServiceImpl implements TimecardImportService {

    private final HourTimecardMapper hourTimecardMapper;
    private final HourTimecardService hourTimecardService;
    private final ContractUnionScheduleOccupationService contractUnionScheduleOccupationService;
    private final ProjectDao projectDao;
    private final EorEmployeeDao eorEmployeeDao;
    private final PayTypeDao payTypeDao;
    private final ProjectLocationService projectLocationService;
    private final CommonDao commonDao;
    private final HourTimecardDao hourTimecardDao;
    private final TrackingKeySetService trackingKeySetService;
    private final HtgDeductionService htgDeductionService;
    private final FringeService fringeService;
    private final TimecardIoService timecardIoService;
    private final TimecardService timecardService;
    private final EorEmployeeService eorEmployeeService;
    private final DeductionService deductionService;
    private final BatchDeductionService batchDeductionService;
    private final LocationService locationService;
    private final EorEmployeeMappingErrorsEventProducerProxy eorEmployeeMappingErrorsEventProducerProxy;
    private final EorEmployeeMappingErrorsAuditDao eorEmployeeMappingErrorsAuditDao;
    private final EorEmployeeMappingAuditService eorEmployeeMappingAuditService;

    @Autowired
    StudioPlusOrganizationService studioPlusOrganizationService;

    public TimecardImportServiceImpl(
            HourTimecardMapper hourTimecardMapper,
            HourTimecardService hourTimecardService,
            ContractUnionScheduleOccupationService contractUnionScheduleOccupationService,
            ProjectDao projectDao,
            EorEmployeeDao eorEmployeeDao,
            PayTypeDao payTypeDao,
            ProjectLocationService projectLocationService,
            CommonDao commonDao,
            HourTimecardDao hourTimecardDao,
            TrackingKeySetService trackingKeySetService,
            HtgDeductionService htgDeductionService,
            FringeService fringeService,
            TimecardIoService timecardIoService,
            TimecardService timecardService,
            EorEmployeeService eorEmployeeService,
            DeductionService deductionService,
            BatchDeductionService batchDeductionService,
            LocationService locationService, EorEmployeeMappingErrorsEventProducerProxy eorEmployeeMappingErrorsEventProducerProxy, EorEmployeeMappingErrorsAuditDao eorEmployeeMappingErrorsAuditDao,
            EorEmployeeMappingAuditService eorEmployeeMappingAuditService
    ) {
        this.hourTimecardMapper = hourTimecardMapper;
        this.hourTimecardService = hourTimecardService;
        this.contractUnionScheduleOccupationService = contractUnionScheduleOccupationService;
        this.projectDao = projectDao;
        this.eorEmployeeDao = eorEmployeeDao;
        this.payTypeDao = payTypeDao;
        this.projectLocationService = projectLocationService;
        this.commonDao = commonDao;
        this.hourTimecardDao = hourTimecardDao;
        this.trackingKeySetService = trackingKeySetService;
        this.htgDeductionService = htgDeductionService;
        this.fringeService = fringeService;
        this.timecardIoService = timecardIoService;
        this.timecardService = timecardService;
        this.eorEmployeeService = eorEmployeeService;
        this.deductionService = deductionService;
        this.batchDeductionService = batchDeductionService;
        this.locationService = locationService;
        this.eorEmployeeMappingErrorsEventProducerProxy = eorEmployeeMappingErrorsEventProducerProxy;
        this.eorEmployeeMappingErrorsAuditDao = eorEmployeeMappingErrorsAuditDao;
        this.eorEmployeeMappingAuditService = eorEmployeeMappingAuditService;
    }

    @Override
    public HourTimecardDto saveHourTimecard(ImportTimecardDto importTimecardDto) throws Exception {
        try {
            HourTimecardDto hourTimecardDto = hourTimecardMapper.mapToHourTimecardDto(importTimecardDto);
            Boolean isSkip = false;
            if (hourTimecardDto.getHourTimecardGrossList() == null || hourTimecardDto.getHourTimecardGrossList().isEmpty()) {
                HourTimecardGrossDto emptyGrossDto = new HourTimecardGrossDto();
                emptyGrossDto.setSkipDayTC(true);
                emptyGrossDto.setDeleted(1);
                isSkip = true;
                hourTimecardDto.setHourTimecardGrossList(new ArrayList<>(Arrays.asList(emptyGrossDto)));
                hourTimecardDto.getMessageList().add(new MessageDto(1, "No Timecard Gross data received. Creating an empty timecard."));
            }


            //Defaults
            this.setDefaultValues(hourTimecardDto, importTimecardDto);
            // field Validation
            fieldValidation(hourTimecardDto);
            hourTimecardDto.setExternalReferenceId(importTimecardDto.getExternalReferenceId());
            if(CommonUtil.nullCheck(hourTimecardDto.getEorEmployeeId())==0) {
                hourTimecardDto.setTaxId(importTimecardDto.getTaxId());
            }
            // Save timecard
            hourTimecardDto = hourTimecardService.saveOrUpdateHourTimecard(hourTimecardDto);

            // Update import file status if all timecards are created for the batch
            if(hourTimecardDao.hasCreatedCountMetEstimatedCount(hourTimecardDto.getBatchId(), hourTimecardDto.getProjectId())){
              int statusCode =  studioPlusOrganizationService.updateImportFleStatus(hourTimecardDto.getImportFileReference());
              if (statusCode == 200){
                  commonDao.saveAPILog("updateImportFleStatus", "Completed", "Excel import file status in Studio+ has been updated with Completed  for the Batch : "+ hourTimecardDto.getBatchId()+", File Reference Id : "+hourTimecardDto.getImportFileReference(), "");
                }
              else{
                  hourTimecardDto.getMessageList().add(new MessageDto(0, "Failed to update excel import file status in Studio+ for File Reference: " + hourTimecardDto.getImportFileReference()));
              }
            }

            //save deductions
            this.saveDeductions(hourTimecardDto);
            //Calculate Fringes and deductions
            if(!isSkip){
                this.calculateFringesAndDeductions(hourTimecardDto);
            }

            Integer messagesCount = 0;
            List<ImportTimecardMessageDto> importTimecardMessageDataList = hourTimecardDao.getHourTimecardIssues(hourTimecardDto.getTimecardHeaderId());
            if (importTimecardMessageDataList != null && !importTimecardMessageDataList.isEmpty()) {
                for (ImportTimecardMessageDto importTimecardMessageDto : importTimecardMessageDataList) {
                    if (importTimecardMessageDto.getSeverity() != null && importTimecardMessageDto.getSeverity().equalsIgnoreCase("E") && importTimecardMessageDto.getIsResolved() == 0) {
                        if (messagesCount < 1)
                            messagesCount++;
                    }
                }
            }
            if (messagesCount == 0) {
                TimecardHeader timecardHeader = commonDao.getEntityById(TimecardHeader.class, hourTimecardDto.getTimecardHeaderId());
                if (timecardHeader != null && CommonUtil.nullCheck(timecardHeader.getCalcError()) != 0) {
                    timecardHeader.setCalcError(0);
                    hourTimecardService.saveOrUpdateTimecardHeader(timecardHeader);
                }
            }
            return hourTimecardDto;
        } catch (Exception ex) {
            throw new Exception("Error saving hour timecard: " + ex.getMessage(), ex);
        }
    }


    public void setDefaultValues(HourTimecardDto hourTimecardDto, ImportTimecardDto importTimecardDto) {
        try {
            // get project client details
            if (CommonUtil.nullCheck(hourTimecardDto.getBatchId()) != 0) {
                Map<String, Object> details = projectDao.getProjectDetailsByBatchId(hourTimecardDto.getBatchId());
                if (details != null) {
                    if ("".equalsIgnoreCase(CommonUtil.nullCheck(details.get("batchStatus").toString()))) {
                        hourTimecardDto.getMessageList().add(new MessageDto(1, "Batch is not OPEN status batch ID: " + hourTimecardDto.getBatchId()));
                    }
                    hourTimecardDto.setClientId((Integer) details.get("clientId"));
                    hourTimecardDto.setProjectId((Integer) details.get("projectId"));
                    hourTimecardDto.setEorId((Integer) details.get("eorId"));
                    hourTimecardDto.setContractType((String) details.get("contractType"));
                    hourTimecardDto.setBatchStatus((String) details.get("batchStatus"));
                    hourTimecardDto.setWorkStartWeek((String) details.get("workStartDate"));
                    hourTimecardDto.setDueDate((String) details.get("dueDate"));
                    hourTimecardDto.setTrackingKeySetId((Integer) details.get("trackingKeySetId"));
                    if (details.get("isSickTimeAccrual") != null) {
                        Boolean isSickTimeAccrual = Boolean.parseBoolean(details.get("isSickTimeAccrual").toString());
                        hourTimecardDto.setIsSickTimeAccrualForProject(isSickTimeAccrual ? 1 : 0);
                    }
                    for (HourTimecardGrossDto hourTimecardGross : hourTimecardDto.getHourTimecardGrossList()) {
                        hourTimecardGross.setContractType((String) details.get("contractType"));
                    }
                    hourTimecardDto.setUpdateUser((Integer) details.get("updateUser"));
                    hourTimecardDto.setPayPeriodSOW( (String) details.get("payPeriodSOW"));
                    if (details.get("hasPayPeriod") != null) {
                        Boolean hasPayPeriod = Boolean.parseBoolean(details.get("hasPayPeriod").toString());
                        hourTimecardDto.setHasPayPeriod(hasPayPeriod ? 1 : 0);
                    }
                    if (hourTimecardDto.getPayFrequency() == null) {
                        if (details.get("taxFrequency") != null) {
                            hourTimecardDto.setPayFrequency(details.get("taxFrequency").toString());
                        }
                    }
                } else {
                    hourTimecardDto.getMessageList().add(new MessageDto(1, "Project & Client details not found for batch ID: " + hourTimecardDto.getBatchId()));
                }
            }

            if (CommonUtil.nullCheck(hourTimecardDto.getEorEmployeeId()) == 0) {
                this.checkForEorEmployeeId(hourTimecardDto);
            }

            // get employee details
            if (CommonUtil.nullCheck(hourTimecardDto.getEorEmployeeId()) != 0 || CommonUtil.nullCheck(hourTimecardDto.getClientEmployeeAlternateID()) != 0) {
                List<Map<String, Object>> employeeDetails = eorEmployeeDao.getEmployeeDetailsByEorEmployeeId(hourTimecardDto.getEorEmployeeId(),
                        hourTimecardDto.getClientId(), hourTimecardDto.getClientEmployeeAlternateID(), hourTimecardDto.getEorId());
                if (employeeDetails != null && !employeeDetails.isEmpty()) {
                    hourTimecardDto.setSsn(employeeDetails.get(0).get("ssn") == null ? null : employeeDetails.get(0).get("ssn").toString());
                    hourTimecardDto.setLastName(employeeDetails.get(0).get("lastName") == null ? null : employeeDetails.get(0).get("lastName").toString());
                    hourTimecardDto.setFirstName(employeeDetails.get(0).get("firstName") == null ? null : employeeDetails.get(0).get("firstName").toString());
                    hourTimecardDto.setClientEmployeeAlternateID(employeeDetails.get(0).get("clientEmployeeAlternateId") == null ? null : Integer.parseInt(employeeDetails.get(0).get("clientEmployeeAlternateId").toString()));
                    hourTimecardDto.setEmployeeTypeId(employeeDetails.get(0).get("employeeTypeId") == null ? null : Integer.parseInt(employeeDetails.get(0).get("employeeTypeId").toString()));
                    hourTimecardDto.setClientEmployeeId(employeeDetails.get(0).get("clientEmployeeId") == null ? null : Integer.parseInt(employeeDetails.get(0).get("clientEmployeeId").toString()));
                    hourTimecardDto.setCountry(employeeDetails.get(0).get("country") == null ? null : employeeDetails.get(0).get("country").toString());
                } else {
                    StringBuilder errorMessage = new StringBuilder();
                    String fieldname = EMPTY_STRING;
                    if (hourTimecardDto.getEorEmployeeId() != null && hourTimecardDto.getClientEmployeeAlternateID() != null) {
                        errorMessage.append("Employee not found for EOR Employee ID: ").append(hourTimecardDto.getEorEmployeeId()).append("and Client Alternate ID").append(hourTimecardDto.getClientEmployeeAlternateID());
                        fieldname = "eorEmployeeId & clientAlternateID";
                        eorEmployeeMappingAuditService.processAndPersist(importTimecardDto, hourTimecardDto, errorMessage.toString());
                    } else if (hourTimecardDto.getEorEmployeeId() != null) {
                        errorMessage.append("Employee not found for EOR Employee ID: ").append(hourTimecardDto.getEorEmployeeId());
                        fieldname = "eorEmployeeId";
                        EorEmployeeMappingErrorsEventDto eorEmployeeMappingErrorsEventDto = EorEmployeeMappingErrorsEventMapper.toEventDto(importTimecardDto, UUID.randomUUID().toString(), errorMessage.toString());
                        eorEmployeeMappingErrorsEventProducerProxy.sendEvent(eorEmployeeMappingErrorsEventDto, ActionType.UNKNOWN);
                    } else if (hourTimecardDto.getClientEmployeeAlternateID() != null) {
                        errorMessage.append("Employee not found for Client Alternate ID: ").append(hourTimecardDto.getClientEmployeeAlternateID());
                        fieldname = "clientAlternateID";
                        EorEmployeeMappingErrorsEventDto eorEmployeeMappingErrorsEventDto = EorEmployeeMappingErrorsEventMapper.toEventDto(importTimecardDto, UUID.randomUUID().toString(), errorMessage.toString());
                        eorEmployeeMappingErrorsEventProducerProxy.sendEvent(eorEmployeeMappingErrorsEventDto, ActionType.UNKNOWN);
                    }
                    errorMessage.append(" created new client employee with given information SSN, First Name, Last Name");
                    hourTimecardDto.getMessageList().add(new MessageDto(0, errorMessage.toString()));

                    hourTimecardDto.setIsPEDraft(1);
                    hourTimecardDto.setIsCEDraft(1);
                    hourTimecardDto.setEorEmployeeId(CommonUtil.nullCheck(hourTimecardDto.getEorEmployeeId()) > 0 ? hourTimecardDto.getEorEmployeeId() : null);
                    hourTimecardDto.setClientEmployeeAlternateID(CommonUtil.nullCheck(hourTimecardDto.getClientEmployeeAlternateID()) > 0 ? hourTimecardDto.getClientEmployeeAlternateID() : null);
                    hourTimecardDto.setSsn(EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getSsn())) ? "" : hourTimecardDto.getSsn());
                    hourTimecardDto.setLastName(EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getLastName())) ? "" : hourTimecardDto.getLastName());
                    hourTimecardDto.setFirstName(EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getFirstName())) ? "" : hourTimecardDto.getFirstName());
                    hourTimecardDto.setEmployeeTypeId(1);
                    if(EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getSsn())) && !EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getLast4Ssn()))) {
                        hourTimecardDto.setSsn(CommonUtil.nullCheck(hourTimecardDto.getLast4Ssn()));
                    }
                }
            } else {
                hourTimecardDto.getMessageList().add(new MessageDto(0, "Neither EOR Employee ID nor Client Alternate ID is provided"));
                hourTimecardDto.setIsPEDraft(1);
                hourTimecardDto.setIsCEDraft(1);
                hourTimecardDto.setEorEmployeeId(CommonUtil.nullCheck(hourTimecardDto.getEorEmployeeId()) > 0 ? hourTimecardDto.getEorEmployeeId() : null);
                hourTimecardDto.setClientEmployeeAlternateID(CommonUtil.nullCheck(hourTimecardDto.getClientEmployeeAlternateID()) > 0 ? hourTimecardDto.getClientEmployeeAlternateID() : null);
                hourTimecardDto.setSsn(EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getSsn())) ? "" : hourTimecardDto.getSsn());
                hourTimecardDto.setLastName(EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getLastName())) ? "" : hourTimecardDto.getLastName());
                hourTimecardDto.setFirstName(EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getFirstName())) ? "" : hourTimecardDto.getFirstName());
                hourTimecardDto.setEmployeeTypeId(1);
                if(EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getSsn())) && !EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getLast4Ssn()))) {
                    hourTimecardDto.setSsn(CommonUtil.nullCheck(hourTimecardDto.getLast4Ssn()));
                }
            }

            BigDecimal totalGross = BigDecimal.ZERO;
            for (HourTimecardGrossDto hourTimecardGross : hourTimecardDto.getHourTimecardGrossList()) {
                if (!hourTimecardGross.isSkipDayTC() && !"".equals(CommonUtil.nullCheck(hourTimecardGross.getLocationCode()))) {
                    if ("Home State".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardGross.getLocationCode())) || "Home".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardGross.getLocationCode()))) {
                        if (CommonUtil.nullCheck(hourTimecardDto.getEorEmployeeId()) != 0 && !"US".equalsIgnoreCase(hourTimecardDto.getCountry())) {
                            hourTimecardGross.setIsForeignLocation(1);
                        }
                    } else if (!"US".equalsIgnoreCase(locationService.getCountryByLocationCode(hourTimecardGross.getLocationCode()))) {
                        hourTimecardGross.setIsForeignLocation(1);
                    }
                }
            }

            // get contract union schedule occupation details
            for (HourTimecardGrossDto hourTimecardGross : hourTimecardDto.getHourTimecardGrossList()) {
                if(!hourTimecardGross.isSkipDayTC()){
                    String workStartDate = CommonUtil.nullCheck(hourTimecardGross.getWorkStartDate());
                    if (!EMPTY_STRING.equals(workStartDate)) {
                        workStartDate = workStartDate + " - ";
                    }
                    if (CommonUtil.nullCheck(hourTimecardGross.getContractUnionScheduleOccupationId()) != 0) {
                        List<Map<String, Object>> defaultValues = contractUnionScheduleOccupationService.getContractUnionScheduleByScheduleOccupationId(hourTimecardGross.getContractUnionScheduleOccupationId());
                        if (defaultValues != null && !defaultValues.isEmpty()) {
                            Map<String, Object> defaultValue = defaultValues.get(0);
                            hourTimecardGross.setContractId(Integer.parseInt(defaultValue.get("contractId").toString()));
                            hourTimecardGross.setContractName(defaultValue.get("contractName").toString());
                            hourTimecardGross.setContractUnionScheduleId(Integer.parseInt(defaultValue.get("contractUnionscheduleId").toString()));
                            hourTimecardGross.setContractUnionId(Integer.parseInt(defaultValue.get("contractUnionId").toString()));
                            hourTimecardGross.setUnionId(defaultValue.get("unionId").toString());
                            hourTimecardGross.setUnionLocalId(Integer.parseInt(defaultValue.get("unionLocalId").toString()));
                            if (defaultValue.get("isSickTimeAccrual") != null) {
                                Boolean isSickTimeAccrual = Boolean.parseBoolean(defaultValue.get("isSickTimeAccrual").toString());
                                hourTimecardGross.setIsSickTimeAccrual(isSickTimeAccrual ? 1 : 0);
                            }
                            hourTimecardGross.setOccupationCode(defaultValue.get("occupationCode").toString());
                            if(!isNoCoverageGroup(hourTimecardGross.getContractName()) && hourTimecardGross.getIsForeignLocation() ==1 && !defaultValue.get("occupationDescription").toString().toLowerCase().contains("foreign")){
                                List<Map<String, Object>> occupationList = contractUnionScheduleOccupationService.getContractUnionScheduleByScheduleOccupationCode(hourTimecardGross.getContractUnionScheduleId(), defaultValue.get("occupationCode").toString() + "-F");
                                if (occupationList != null && !occupationList.isEmpty()) {
                                    Map<String, Object> occupationDetails = occupationList.get(0);
                                    hourTimecardGross.setContractUnionScheduleOccupationId(Integer.parseInt(occupationDetails.get("scheduleOccupationId").toString()));
                                    hourTimecardGross.setOccupationDescription(occupationDetails.get("occupationDescription").toString());
                                    hourTimecardGross.setOccupationCode(occupationDetails.get("occupationCode").toString());
                                }else {
                                    hourTimecardDto.getMessageList().add(new MessageDto(1, workStartDate + "Contract union schedule occupation not found for Occupation Code: " + defaultValue.get("occupationCode").toString() + "-F"));
                                    hourTimecardGross.setContractUnionScheduleOccupationId(0);
                                    hourTimecardGross.setContractId(0);
                                    hourTimecardGross.setContractUnionScheduleId(0);
                                    hourTimecardGross.setContractUnionId(0);
                                    hourTimecardGross.setUnionId("");
                                    hourTimecardGross.setUnionLocalId(0);
                                    hourTimecardGross.setIsSickTimeAccrual(0);
                                    hourTimecardGross.setOccupationDescription("");
                                    hourTimecardGross.setOccupationCode("");
                                    hourTimecardGross.setOccupationDescription("");
                                }
                            }else {
                                hourTimecardGross.setOccupationDescription(defaultValue.get("occupationDescription").toString());
                            }  //Removed CPY-1756 to unblock existing flow
                        } else {
                            hourTimecardDto.getMessageList().add(new MessageDto(1, workStartDate + "Contract union schedule occupation not found for ID: " + hourTimecardGross.getContractUnionScheduleOccupationId()));
                            hourTimecardGross.setContractId(0);
                            hourTimecardGross.setContractUnionScheduleId(0);
                            hourTimecardGross.setContractUnionId(0);
                            hourTimecardGross.setUnionId("");
                            hourTimecardGross.setUnionLocalId(0);
                            hourTimecardGross.setIsSickTimeAccrual(0);
                            hourTimecardGross.setOccupationDescription("");
                        }
                    } else {
                        hourTimecardGross.setContractId(0);
                        hourTimecardGross.setContractUnionScheduleId(0);
                        hourTimecardGross.setContractUnionId(0);
                        hourTimecardGross.setUnionId("");
                        hourTimecardGross.setUnionLocalId(0);
                        hourTimecardGross.setIsSickTimeAccrual(0);
                        hourTimecardGross.setOccupationDescription("");
                    }
                }

            }
            HourTimecardGrossDto hourTimecardGrossDto = null;

            List<HourTimecardGrossDto> grossList = hourTimecardDto.getHourTimecardGrossList();

            if (grossList != null && !grossList.isEmpty()) {
                if (grossList.size() > 1) {
                    hourTimecardGrossDto = grossList.stream()
                            .filter(gross -> gross.getContractUnionScheduleOccupationId() != null &&
                                    gross.getContractUnionScheduleOccupationId() > 0)
                            .findFirst()
                            .orElse(grossList.get(0));
                } else {
                    hourTimecardGrossDto = grossList.get(0);
                }
            }

            if (hourTimecardGrossDto != null && !hourTimecardGrossDto.isSkipDayTC()) {
                hourTimecardDto.setContractId(hourTimecardGrossDto.getContractId() != null ? hourTimecardGrossDto.getContractId() : 0);
                hourTimecardDto.setContractUnionScheduleId(hourTimecardGrossDto.getContractUnionScheduleId() != null ? hourTimecardGrossDto.getContractUnionScheduleId() : 0);
                hourTimecardDto.setContractUnionId(hourTimecardGrossDto.getContractUnionId() != null ? hourTimecardGrossDto.getContractUnionId() : 0);
                hourTimecardDto.setUnionId(hourTimecardGrossDto.getUnionId() != null ? hourTimecardGrossDto.getUnionId() : "");
                hourTimecardDto.setUnionLocalId(hourTimecardGrossDto.getUnionLocalId() != null ? hourTimecardGrossDto.getUnionLocalId() : 0);
                hourTimecardDto.setOccupationCode(hourTimecardGrossDto.getOccupationCode() != null ? hourTimecardGrossDto.getOccupationCode() : "");
                hourTimecardDto.setOccupationDescription(hourTimecardGrossDto.getOccupationDescription() != null ? hourTimecardGrossDto.getOccupationDescription() : "");
                hourTimecardDto.setIsSickTimeAccrual(hourTimecardGrossDto.getIsSickTimeAccrual() != null ? hourTimecardGrossDto.getIsSickTimeAccrual() : 0);
                hourTimecardDto.setContractUnionScheduleOccupationId(hourTimecardGrossDto.getContractUnionScheduleOccupationId() != null ? hourTimecardGrossDto.getContractUnionScheduleOccupationId() : 0);
            }

            // get pay type details from pay type Id
            for (HourTimecardGrossDto hourTimecardGross : hourTimecardDto.getHourTimecardGrossList()) {
                if(!hourTimecardGross.isSkipDayTC()){
                    String workStartDate = CommonUtil.nullCheck(hourTimecardGross.getWorkStartDate());
                    if (!EMPTY_STRING.equals(workStartDate)) {
                        workStartDate = workStartDate + " - ";
                    }
                    BigDecimal payAmmount = BigDecimal.ZERO;
                    payAmmount = CommonUtil.nullCheck(hourTimecardGross.getPayRate()).multiply(CommonUtil.nullCheck(hourTimecardGross.getPayUnits()));
                    if (!EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardGross.getPayType()))) {
                        List<PayTypeDto> payTypeDetailsList = payTypeDao.getPayTypeDetailByPayType(hourTimecardGross.getPayType());
                        if (!payTypeDetailsList.isEmpty()) {
                            hourTimecardMapper.mapPayTypeDetails(hourTimecardGross, payTypeDetailsList.get(0));

                            hourTimecardGross.setMultiplier(CommonUtil.nullCheck(payTypeDetailsList.get(0).getScale()).multiply(new BigDecimal(100)));

                            payAmmount = payAmmount.multiply(CommonUtil.nullCheck(payTypeDetailsList.get(0).getScale()));

                            hourTimecardGross.setPayAmount(CommonUtil.nullCheck(payAmmount));

                            if (hourTimecardGross.getIsFringeable() == 1) {
                                hourTimecardGross.setPensionHours(CommonUtil.nullCheck(hourTimecardGross.getPayUnits()));
                            } else {
                                hourTimecardGross.setPensionHours(new BigDecimal(0.00));
                            }

                        if (hourTimecardGross.getIsHoliday() == 1 || hourTimecardGross.getIsVacation() == 1) {
                            hourTimecardGross.setPayTypeCode("FR-");
                            hourTimecardGross.setPayTypeCodeDescription(hourTimecardGross.getPayType() + " - " + payTypeDetailsList.get(0).getDescription());
                        } else {
                            hourTimecardGross.setPayTypeCode(payTypeDetailsList.get(0).getDescription());
                            hourTimecardGross.setPayTypeCodeDescription(hourTimecardGross.getPayType() + " - " + payTypeDetailsList.get(0).getDescription());
                        }
                        hourTimecardGross.setPayTypeId(payTypeDetailsList.get(0).getPayTypeId());

                        } else {
                            hourTimecardDto.getMessageList().add(new MessageDto(1, workStartDate + "Pay type details not found for pay type: " + hourTimecardGross.getPayType()));
                        }
                    }
                    if (CommonUtil.nullCheck(hourTimecardGross.getMultiplier()) == BigDecimal.ZERO.setScale(2)) {
                        hourTimecardGross.setMultiplier(new BigDecimal(100));
                    }
                    if (CommonUtil.nullCheck(hourTimecardGross.getScale()) == BigDecimal.ZERO.setScale(2)) {
                        hourTimecardGross.setScale(new BigDecimal(1.00));
                    }
                    hourTimecardGross.setPayAmount(CommonUtil.nullCheck(payAmmount));
                    hourTimecardGross.setHourlyPayRate(hourTimecardGross.getPayRate());
                    totalGross = totalGross.add(CommonUtil.nullCheck(payAmmount).setScale(2, RoundingMode.HALF_UP));
                }
            }
            hourTimecardDto.setTotalGross(CommonUtil.nullCheck(totalGross));
            hourTimecardDto.setEstimatedGross(hourTimecardDto.getEstimatedGross() != null ? hourTimecardDto.getEstimatedGross().setScale(2,0) : BigDecimal.ZERO.setScale(2));

            // get sick time hours
            for (HourTimecardGrossDto hourTimecardGross : hourTimecardDto.getHourTimecardGrossList()) {
                if(!hourTimecardGross.isSkipDayTC()){
                    if (hourTimecardGross.getIsSickTimeAccrual() != null && hourTimecardGross.getIsSickTimeAccrual() == 0 && hourTimecardGross.getSickTimeHours() == null) {

                        hourTimecardGross.setSickTimeHours(new BigDecimal(0.00));
                    } else {
                        hourTimecardGross.setSickTimeHours(hourTimecardService.calculateSickTimeHours(
                                CommonUtil.nullCheck(hourTimecardGross.getWorkStartDate()), hourTimecardGross.getWorkEndDate(),
                                hourTimecardGross.getOccupationDescription(), hourTimecardGross.getPayUnits(), hourTimecardDto.getEorId()));
                    }
                }
            }

            // get Location details
            for (HourTimecardGrossDto hourTimecardGross : hourTimecardDto.getHourTimecardGrossList()) {
                if(!hourTimecardGross.isSkipDayTC()){
                    String workStartDate = CommonUtil.nullCheck(hourTimecardGross.getWorkStartDate());
                    if (!EMPTY_STRING.equals(workStartDate)) {
                        workStartDate = workStartDate + " - ";
                    }
                    boolean isHomeStateRequired = true;
                    boolean isLocationFound = false;
                    if (hourTimecardGross.getProjectLocationId() != null
                            || !EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardGross.getLocationZipCode()))
                            || (!EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardGross.getLocationCode()))
                            && !EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardGross.getLocationZipCode())))) {
                        ProjectLocationDto projectLocation = new ProjectLocationDto();
                        projectLocation = projectLocationService.getProjectLocationByProjectLocationId(hourTimecardGross.getProjectLocationId(), hourTimecardDto.getProjectId(),
                                hourTimecardGross.getLocationCode(), hourTimecardGross.getLocationZipCode());
                        if (projectLocation != null && projectLocation.getProjectLocationId() > 0) {
                            hourTimecardGross.setLocationId(projectLocation.getLocationId());
                            hourTimecardGross.setLocationZipCode(projectLocation.getZip());
                            hourTimecardGross.setLocationCode(projectLocation.getLocationCode());
                            hourTimecardGross.setProjectLocationId(projectLocation.getProjectLocationId());
                            hourTimecardGross.setGeoCode(projectLocation.getGeocode());
                            hourTimecardGross.setWorkLocation(projectLocation.getLocationCode());
                            hourTimecardGross.setWorkState(projectLocation.getState());
                            hourTimecardGross.setWorkCountry(projectLocation.getCountry());
                            isLocationFound = true;
                            isHomeStateRequired = false;
                        }
                    }

                    if(!isLocationFound && !"Home State".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardGross.getLocationCode()))) {
                        if (!EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardGross.getZipCode())) && !"Home".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardGross.getZipCode()))) {
                            List<ProjectLocationDto> locationDtos = projectLocationService.getProjectLocationByParams(hourTimecardDto.getProjectId(), hourTimecardGross.getZipCode(), null, null);
                            if (locationDtos != null && !locationDtos.isEmpty()) {
                                hourTimecardGross.setLocationId(locationDtos.get(0).getLocationId());
                                hourTimecardGross.setLocationZipCode(locationDtos.get(0).getZip());
                                hourTimecardGross.setLocationCode(locationDtos.get(0).getLocationCode());
                                hourTimecardGross.setGeoCode(locationDtos.get(0).getGeocode());
                                hourTimecardGross.setProjectLocationId(locationDtos.get(0).getProjectLocationId());
                                hourTimecardGross.setWorkLocation(locationDtos.get(0).getLocationCode());
                                hourTimecardGross.setWorkState(locationDtos.get(0).getState());
                                hourTimecardGross.setWorkCountry(locationDtos.get(0).getCountry());
                                isHomeStateRequired = false;
                                isLocationFound = true;
                            } else {
                                ProjectLocationDto locationZipDetailsDto = projectLocationService.getLocationDetailsByZipAndContractId(hourTimecardGross.getZipCode(), hourTimecardGross.getContractId());
                                if (locationZipDetailsDto != null && locationZipDetailsDto.getLocationId() != null) {
                                    ProjectLocationDto projectLocationDto = new ProjectLocationDto();
                                    projectLocationDto.setState(locationZipDetailsDto.getState());
                                    projectLocationDto.setCity(hourTimecardGross.getCity());
                                    projectLocationDto.setLocationId(locationZipDetailsDto.getLocationId());
                                    projectLocationDto.setCountry(locationZipDetailsDto.getCountry());
                                    projectLocationDto.setZip(locationZipDetailsDto.getZip());
                                    projectLocationDto.setProjectId(hourTimecardDto.getProjectId());
                                    projectLocationDto.setUpdateUser(hourTimecardDto.getUpdateUser());
                                    projectLocationDto.setSource(SourceUtil.getSourceByValue(13));
                                    projectLocationDto.setDeleted(0);
                                    projectLocationDto = projectLocationService.saveOrUpdateProjectLocation(projectLocationDto);
                                    if (!CommonUtil.nullCheck(projectLocationDto.getMessage()).isEmpty()) {
                                        hourTimecardDto.getMessageList().add(new MessageDto(1, workStartDate + " " + projectLocationDto.getMessage()));
                                        break;
                                    } else {
                                        hourTimecardGross.setLocationId(projectLocationDto.getLocationId());
                                        hourTimecardGross.setLocationZipCode(projectLocationDto.getZip());
                                        hourTimecardGross.setLocationCode(projectLocationDto.getLocationCode());
                                        hourTimecardGross.setProjectLocationId(projectLocationDto.getProjectLocationId());
                                        hourTimecardGross.setGeoCode(projectLocationDto.getGeocode());
                                        hourTimecardGross.setWorkLocation(projectLocationDto.getLocationCode());
                                        hourTimecardGross.setWorkState(projectLocationDto.getState());
                                        hourTimecardGross.setWorkCountry(projectLocationDto.getCountry());
                                        isHomeStateRequired = false;
                                        isLocationFound = true;
                                    }
                                } else if (EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardGross.getCity())) && EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardGross.getWorkState()))) {
                                    hourTimecardDto.getMessageList().add(new MessageDto(1, workStartDate + "No location found for the given Zip Code : '" + hourTimecardGross.getZipCode() + "'"));
                                    break;
                                }
                            }
                        }

                        if (!isLocationFound && !EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardGross.getCity()))
                                && !EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardGross.getWorkState()))
                                && !"Home".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardGross.getCity()))
                                && !"Home".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardGross.getWorkState()))) {

                            List<ProjectLocationDto> locationDtos = projectLocationService.getProjectLocationByParams(hourTimecardDto.getProjectId(), null, hourTimecardGross.getCity(), hourTimecardGross.getWorkState());
                            if (locationDtos != null && !locationDtos.isEmpty()) {
                                hourTimecardGross.setLocationId(locationDtos.get(0).getLocationId());
                                hourTimecardGross.setLocationZipCode(locationDtos.get(0).getZip());
                                hourTimecardGross.setLocationCode(locationDtos.get(0).getLocationCode());
                                hourTimecardGross.setGeoCode(locationDtos.get(0).getGeocode());
                                hourTimecardGross.setProjectLocationId(locationDtos.get(0).getProjectLocationId());
                                hourTimecardGross.setWorkLocation(locationDtos.get(0).getLocationCode());
                                hourTimecardGross.setWorkState(locationDtos.get(0).getState());
                                hourTimecardGross.setWorkCountry(locationDtos.get(0).getCountry());
                                isHomeStateRequired = false;
                                isLocationFound = true;
                            } else {
                                if(!"".equals(CommonUtil.nullCheck(hourTimecardGross.getWorkState())) && hourTimecardGross.getWorkState().length()>2){
                                    String workState = States.getStateCode(hourTimecardGross.getWorkState());
                                    if(!"".equals(CommonUtil.nullCheck(workState))){
                                        hourTimecardGross.setWorkState(workState);
                                    } else {
                                        workState = States.getShortCodeFuzzy(hourTimecardGross.getWorkState());
                                        if(!"".equals(CommonUtil.nullCheck(workState))){
                                            hourTimecardGross.setWorkState(workState);
                                        } else {
                                            hourTimecardDto.getMessageList().add(new MessageDto(1, workStartDate + "Invalid Location State : '" + hourTimecardGross.getWorkState() + "'"));
                                            break;
                                        }
                                    }
                                }
                                List<Map<String, Object>> result = projectLocationService.getZipAndLocationByCityAndState(hourTimecardGross.getCity(), hourTimecardGross.getWorkState());
                                if (result != null && !result.isEmpty()) {
                                    for (Map<String, Object> map : result) {
                                        if (!EMPTY_STRING.equals(CommonUtil.nullCheck(map.get("zipCode").toString())) && CommonUtil.nullCheck(Integer.parseInt(result.get(0).get("locationId").toString())) > 0) {
                                            hourTimecardGross.setLocationZipCode(map.get("zipCode").toString());
                                            hourTimecardGross.setLocationId(Integer.parseInt(result.get(0).get("locationId").toString()));
                                            break;
                                        }
                                    }
                                    if (!(CommonUtil.nullCheck(hourTimecardGross.getLocationId()) > 0)) {
                                        hourTimecardDto.getMessageList().add(new MessageDto(1, workStartDate + "No location/zip code found for the given City : '" + hourTimecardGross.getCity() + "' and state : '" + hourTimecardGross.getWorkState() + "'"));
                                        break;
                                    }
                                }else{
                                    hourTimecardDto.getMessageList().add(new MessageDto(1, workStartDate + "No location/zip code found for the given City : '" + hourTimecardGross.getCity() + "' and state : '" + hourTimecardGross.getWorkState() + "'"));
                                    break;
                                }
                            }

                            if (!isLocationFound) {
                                StringBuilder errorMessage = new StringBuilder();
                                errorMessage.append("");
                                hourTimecardDto.getMessageList().add(new MessageDto(0, workStartDate + "Project location not found for the given city, state and zip code adding new project locations"));

                                // Checking if location exists in contract work location
                                Map<String, Object> isLocationExistsInContractWorkLocation = hourTimecardDao.isLocationExistsInContractWorkLocation(hourTimecardDto.getProjectId(), hourTimecardGross.getContractId(), hourTimecardGross.getLocationId());
                                if (isLocationExistsInContractWorkLocation != null && !isLocationExistsInContractWorkLocation.isEmpty()) {
                                    Integer setupExists = (Integer) isLocationExistsInContractWorkLocation.get("setupExists");
                                    String locationCode = (String) isLocationExistsInContractWorkLocation.get("locationCode");
                                    String country = (String) isLocationExistsInContractWorkLocation.get("country");
                                    if (setupExists == 0) {
                                        hourTimecardGross.setWorkState(null);
                                        hourTimecardGross.setLocationId(0);
                                        hourTimecardGross.setLocationCode(null);
                                        hourTimecardGross.setLocationZipCode(null);
                                        hourTimecardDto.getMessageList().add(new MessageDto(1, workStartDate + " This Location '" + hourTimecardGross.getCity() + "' is not part of Contract Work Location"));
                                        break;
                                    } else {
                                        ProjectLocationDto projectLocationDto = new ProjectLocationDto();
                                        projectLocationDto.setState(hourTimecardGross.getWorkState());
                                        projectLocationDto.setCity(hourTimecardGross.getCity());
                                        projectLocationDto.setLocationId(hourTimecardGross.getLocationId());
                                        projectLocationDto.setCountry(country);
                                        projectLocationDto.setZip(hourTimecardGross.getZipCode());
                                        projectLocationDto.setProjectId(hourTimecardDto.getProjectId());
                                        projectLocationDto.setUpdateUser(hourTimecardDto.getUpdateUser());
                                        projectLocationDto.setSource(SourceUtil.getSourceByValue(13));
                                        projectLocationDto.setDeleted(0);
                                        projectLocationDto = projectLocationService.saveOrUpdateProjectLocation(projectLocationDto);
                                        if (!CommonUtil.nullCheck(projectLocationDto.getMessage()).isEmpty()) {
                                            hourTimecardDto.getMessageList().add(new MessageDto(1, workStartDate + " " + projectLocationDto.getMessage()));
                                            break;
                                        } else {
                                            hourTimecardGross.setLocationId(projectLocationDto.getLocationId());
                                            hourTimecardGross.setLocationZipCode(projectLocationDto.getZip());
                                            hourTimecardGross.setLocationCode(locationCode);
                                            hourTimecardGross.setProjectLocationId(projectLocationDto.getProjectLocationId());
                                            hourTimecardGross.setGeoCode(projectLocationDto.getGeocode());
                                            hourTimecardGross.setWorkLocation(locationCode);
                                            hourTimecardGross.setWorkState(projectLocationDto.getState());
                                            hourTimecardGross.setWorkCountry(projectLocationDto.getCountry());
                                            isHomeStateRequired = false;
                                        }
                                    }
                                } else {
                                    hourTimecardDto.getMessageList().add(new MessageDto(1, workStartDate + " No Contract Work Location found for this project"));
                                    break;
                                }
                            }
                        }
                    }
                    if ("Home".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardGross.getLocationCode()))
                        || "Home".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardGross.getLocationZipCode()))
                        || "Home".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardGross.getZipCode()))
                        || "Home".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardGross.getCity()))
                        || "Home".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardGross.getWorkState()))) {
                        hourTimecardGross.setLocationCode("Home State");
                    }
                    if(isHomeStateRequired && CommonUtil.nullCheck(hourTimecardDto.getEorEmployeeId()) == 0 && "Home State".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardGross.getLocationCode()))) {
                        hourTimecardDto.getMessageList().add(new MessageDto(1, workStartDate + "Please add the Employee to CAPS and then select their Home State for this timecard"));
                        isHomeStateRequired = false;
                    }
                    if (isHomeStateRequired && "Home State".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardGross.getLocationCode()))) {
                        HomeStateForBDDto homeStateDto = new HomeStateForBDDto();
                        homeStateDto.setProjectId(hourTimecardDto.getProjectId());
                        homeStateDto.setZip(hourTimecardGross.getLocationZipCode());
                        homeStateDto.setLocationCode(hourTimecardGross.getLocationCode());
                        homeStateDto.setEorEmployeeId(hourTimecardDto.getEorEmployeeId());
                        homeStateDto.setEorId(hourTimecardDto.getEorId());
                        homeStateDto.setContractId(hourTimecardGross.getContractId());
                        homeStateDto.setUpdateUser(CommonUtil.nullCheck(hourTimecardDto.getUpdateUser()));
                        homeStateDto = this.validateHomeStateForBatchDefault(homeStateDto);

                        if (homeStateDto.getIsError() == 1) {
                            hourTimecardDto.getMessageList().add(new MessageDto(1, workStartDate + homeStateDto.getErrorMessage()));
                        } else {
                            hourTimecardGross.setLocationId(homeStateDto.getLocationId());
                            hourTimecardGross.setLocationZipCode(homeStateDto.getZip());
                            hourTimecardGross.setLocationCode(homeStateDto.getEmployeeLocation());
                            hourTimecardGross.setProjectLocationId(homeStateDto.getProjectLocationId());
                            hourTimecardGross.setGeoCode(homeStateDto.getGeoCode());
                            hourTimecardGross.setWorkLocation(homeStateDto.getEmployeeLocation());
                            hourTimecardGross.setWorkState(homeStateDto.getState());
                            hourTimecardGross.setWorkCountry(homeStateDto.getCountry());
                        }
                    }
                }
            }
            if(hourTimecardDto.getHourTimecardGrossList() != null && !hourTimecardDto.getHourTimecardGrossList().isEmpty()) {
                if(!hourTimecardDto.getHourTimecardGrossList().get(0).isSkipDayTC()) {
                    hourTimecardDto.setLocationId(hourTimecardDto.getHourTimecardGrossList().get(0).getLocationId());
                    hourTimecardDto.setResidentGeoCode(hourTimecardDto.getHourTimecardGrossList().get(0).getGeoCode());
                    hourTimecardDto.setProjectLocationId(hourTimecardDto.getHourTimecardGrossList().get(0).getProjectLocationId());
                }
            }



            for (HourTimecardGrossDto hourTimecardGross : hourTimecardDto.getHourTimecardGrossList()) {
                if (!hourTimecardGross.isSkipDayTC()) {
                    String workStartDate = CommonUtil.nullCheck(hourTimecardGross.getWorkStartDate());
                    if (!EMPTY_STRING.equals(workStartDate)) {
                        workStartDate = workStartDate + " - ";
                    }
                    StringBuilder notes = new StringBuilder();
                    if (hourTimecardGross.getPayTypeId() == null
                            && CommonUtil.nullCheck(hourTimecardGross.getPayRate()).compareTo(BigDecimal.ZERO.setScale(2)) <= 0
                            && CommonUtil.nullCheck(hourTimecardGross.getPayUnits()).compareTo(BigDecimal.ZERO.setScale(2)) <= 0) {

                        if (!EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardGross.getNotes()))) {

                            notes.append(workStartDate).append(hourTimecardGross.getNotes());
                            hourTimecardDto.getNoteList().add(notes.toString());
                        }

                        if (hourTimecardGross.getGrossWarnings() != null && !hourTimecardGross.getGrossWarnings().isEmpty()) {
                            for (ImportTimecardMessageDto warning : hourTimecardGross.getGrossWarnings()) {
                                if (warning.getMessage() != null && !EMPTY_STRING.equals(CommonUtil.nullCheck(warning.getMessage()))) {
                                    hourTimecardDto.getMessageList().add(new MessageDto(0, workStartDate + warning.getMessage()));
                                }
                            }
                        }

                        if (hourTimecardGross.getGrossErrors() != null && !hourTimecardGross.getGrossErrors().isEmpty()) {
                            for (ImportTimecardMessageDto error : hourTimecardGross.getGrossErrors()) {
                                if (error.getMessage() != null && !EMPTY_STRING.equals(CommonUtil.nullCheck(error.getMessage()))) {
                                    hourTimecardDto.getMessageList().add(new MessageDto(1, workStartDate + error.getMessage()));
                                }
                            }
                        }

                        hourTimecardGross.setSkipDayTC(true);
                    }
                    String cpjn =   CommonUtil.nullCheck(hourTimecardGross.getCpjn());
                    if (!EMPTY_STRING.equals(cpjn)) {
                        ClientProdJobNumberDto clientProdJobNumberDto = hourTimecardDao.getCpjnDetails(hourTimecardDto.getClientId(), cpjn);
                        if (clientProdJobNumberDto != null && clientProdJobNumberDto.getClientProductionJobNumberId()!= null) {
                            hourTimecardGross.setClientProductionJobNumberId(clientProdJobNumberDto.getClientProductionJobNumberId());
                            hourTimecardGross.setProductionJobNumberDescription(clientProdJobNumberDto.getProductionJobNumberDescription());
                        } else {
                            hourTimecardDto.getMessageList().add(new MessageDto(1, workStartDate + " Excel CPJN " + cpjn + " value  does not exists in CapsPay"));
                        }
                    }
                }
            }
            if (!EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getNotes()))) {
                hourTimecardDto.getNoteList().add(hourTimecardDto.getNotes());
            }
        } catch (Exception ex) {
            throw new RuntimeException("Error setting default values: " + ex.getMessage(), ex);
        }
    }

    public void fieldValidation(HourTimecardDto hourTimecardDto) {
        try {
            DateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");

            List<TrackingKeySetDto> currentTrackingKeySetDtos = trackingKeySetService.getCurrentTrackingKeySetDetailByTrackingKeySetId(hourTimecardDto.getTrackingKeySetId());
            TrackingKeySetDto trackingKeySetDto = null;
            if (currentTrackingKeySetDtos != null && !currentTrackingKeySetDtos.isEmpty()) {
                trackingKeySetDto = currentTrackingKeySetDtos.get(0);
            }

            if (hourTimecardDto.getBatchId() == null) {
                hourTimecardDto.getMessageList().add(new MessageDto(1, "Batch ID is required."));
            }

            if (hourTimecardDto.getSource() == null || hourTimecardDto.getSource().isEmpty()) {
                hourTimecardDto.getMessageList().add(new MessageDto(1, "Source is required."));
            }

            if (hourTimecardDto.getUpdateUser() == null) {
                hourTimecardDto.getMessageList().add(new MessageDto(1, "Update user is required."));
            }

            for (HourTimecardGrossDto hourTimecardGross : hourTimecardDto.getHourTimecardGrossList()) {
                if (!hourTimecardGross.isSkipDayTC()) {
                    String workStartDate = "";
                    if (EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardGross.getWorkStartDate()))) {
                        hourTimecardGross.setWorkStartDate("");
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto("Work start date is required.", 0, 1));
                    } else {
                        workStartDate = hourTimecardGross.getWorkStartDate() + " - ";
                    }

                    if (EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardGross.getWorkEndDate()))) {
                        hourTimecardGross.setWorkEndDate("");
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Work end date is required.", 0, 1));
                    }
                    if (hourTimecardGross.getProjectLocationId() == null && hourTimecardGross.getLocationZipCode() == null && hourTimecardGross.getLocationCode() == null) {
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Project location detail is required.", 0, 1));
                    }
                    if (hourTimecardGross.getContractUnionScheduleOccupationId() == null) {
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Contract is required.", 0, 1));
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Union is required.", 0, 1));
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Schedule is required.", 0, 1));
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Occupation is required.", 0, 1));
                    }
                    if (hourTimecardGross.getPayType() == null) {
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Pay type is required.", 0, 1));
                    }

                    if (CommonUtil.nullCheck(hourTimecardGross.getPayRate()).compareTo(BigDecimal.ZERO.setScale(2)) <= 0) {
                        hourTimecardGross.setPayRate(BigDecimal.ZERO);
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Pay rate must be greater than zero.", 0, 1));
                    }

                    if (CommonUtil.nullCheck(hourTimecardGross.getPayUnits()).compareTo(BigDecimal.ZERO.setScale(2)) <= 0) {
                        hourTimecardGross.setPayUnits(BigDecimal.ZERO);
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Pay units must be greater than zero.", 0, 1));
                    }
                }

            }

            // js validations
            Set<Integer> contractIds = new HashSet<>();
            if( hourTimecardDto.getHourTimecardGrossList() != null && !hourTimecardDto.getHourTimecardGrossList().isEmpty()) {
                hourTimecardDto.getHourTimecardGrossList().stream()
                        .filter(item -> CommonUtil.nullCheck(item.getContractId()) != 0 && !item.isSkipDayTC())
                        .forEach(item -> contractIds.add(item.getContractId()));
            }
            if (contractIds.size() > 1) {
                hourTimecardDto.getMessageList().add(new MessageDto(0, "There is more than one contract within this hourcard. Please key only one contract per hourcard."));
            }

            if(EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getSsn()))) {
                hourTimecardDto.getMessageList().add(new MessageDto(1, "SSN cannot be blank"));
            }

            if (EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getFirstName()))) {
                hourTimecardDto.getMessageList().add(new MessageDto(1, "First Name cannot be blank"));
            }

            if (EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardDto.getLastName()))) {
                hourTimecardDto.getMessageList().add(new MessageDto(1, "Last Name cannot be blank"));
            }

            for (HourTimecardGrossDto hourTimecardGross : hourTimecardDto.getHourTimecardGrossList()) {
                if(!hourTimecardGross.isSkipDayTC()) {
                    String workStartDate = "";
                    if (!EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardGross.getWorkStartDate())) && !EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardGross.getWorkEndDate()))) {
                        Date start = null;
                        Date end = null;
                        LocalDate sixMonthsFuture = LocalDate.now().plusMonths(6);
                        LocalDate sixMonthsPast = LocalDate.now().minusMonths(6);

                        try {
                            start = formatter.parse(CommonUtil.nullCheck(hourTimecardGross.getWorkStartDate()));
                            end = formatter.parse(hourTimecardGross.getWorkEndDate());
                        } catch (Exception e) {
                            hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto("Work Start/End Date must be Valid!", 0, 1));
                        }
                        workStartDate = hourTimecardGross.getWorkStartDate() + " - ";

                        if (start != null && end != null && start.after(end)) {
                            hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Work End Date must be after Work Start Date!", 0, 1));
                        }
                        if (start != null && end != null) {
                            LocalDate startDate = start.toInstant().atZone(ZoneId.systemDefault()).toLocalDate();
                            LocalDate endDate = end.toInstant().atZone(ZoneId.systemDefault()).toLocalDate();

                            if (startDate.isBefore(sixMonthsPast) || startDate.isAfter(sixMonthsFuture)) {
                                hourTimecardGross.getGrossWarnings().add(new ImportTimecardMessageDto(workStartDate + "Work Start Date is 6 months before/after the current date.", 0, 1));
                            }
                            if (endDate.isAfter(sixMonthsFuture)) {
                                hourTimecardGross.getGrossWarnings().add(new ImportTimecardMessageDto(workStartDate + "Work End Date is 6 months after the current date.", 0, 1));
                            }
                        }

                    }
                    if (trackingKeySetDto != null) {
                        for (int i = 1; i <= 10; i++) {
                            String tkValue = getTkValue(hourTimecardGross, i);
                            String tkName = getTkName(trackingKeySetDto, i);

                            if (isTrackingKeySetRequired(trackingKeySetDto, i) && EMPTY_STRING.equals(CommonUtil.nullCheck(tkValue))) {
                                hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + tkName + " is required", 0, 1));
                            }

                            if (isTrackingKeySetNotAllowed(trackingKeySetDto, i) && !EMPTY_STRING.equals(CommonUtil.nullCheck(tkValue))) {
                                hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + tkValue + " is not allowed", 0, 1));
                            }
                        }
                    }

                    if (hourTimecardDto.getEmployeeTypeId() != 1 && hourTimecardDto.getEmployeeTypeId() != 2 && hourTimecardDto.getEorId() == 1) {
                        if (!"US".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardGross.getWorkCountry()))) {
                            hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "NRA Employees with Foreign Location is not allowed.", 0, 1));
                        }
                        if (CommonUtil.nullCheck(hourTimecardGross.getOccupationDescription()).contains("FOREIGN")) {
                            hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "NRA Employees with Foreign Title is not allowed.", 0, 1));
                        }
                    }

                    if (hourTimecardGross.getGrossErrors() != null && !hourTimecardGross.getGrossErrors().isEmpty()) {
                        hourTimecardDto.setCalcError(1);
                    }
                }

            }

            if(CommonUtil.nullCheck(hourTimecardDto.getHasPayPeriod()) == 1 && "Semi-Monthly".equalsIgnoreCase(CommonUtil.nullCheck(hourTimecardDto.getPayPeriodSOW()))) {
                if(hourTimecardDto.getHourTimecardGrossList() != null && !hourTimecardDto.getHourTimecardGrossList().isEmpty()) {
                    Map<String, Object> defaultValue = validateTimecardDates(hourTimecardDto.getHourTimecardGrossList());
                    if (defaultValue != null && !defaultValue.isEmpty()) {
                        if (defaultValue.get("isValid") != null && !(Boolean) defaultValue.get("isValid")) {
                            hourTimecardDto.getMessageList().add(new MessageDto(1, defaultValue.get("error").toString()));
                            hourTimecardDto.setCalcError(1);
                        }
                    }
                }
            }

            // Field length validation

            if (hourTimecardDto.getSsn() != null ){
                if(!hourTimecardDto.getSsn().matches("\\d+")){
                    hourTimecardDto.setSsn(hourTimecardDto.getSsn().replaceAll("[^0-9]", "").trim());
                }

                if (hourTimecardDto.getSsn().length() > 9) {
                    hourTimecardDto.getMessageList().add(new MessageDto(1, "Recevied SSN is longer than 9 digits, truncated to first 9 digits."));
                    hourTimecardDto.setSsn(hourTimecardDto.getSsn().substring(0, 9));
                }
            }

            if (hourTimecardDto.getLastName() != null && hourTimecardDto.getLastName().length() > 45) {
                hourTimecardDto.getMessageList().add(new MessageDto(1, "Recevied Last Name is longer than 45 characters, truncated to first 45 characters."));
                hourTimecardDto.setLastName(hourTimecardDto.getLastName().substring(0, 45));
            }

            if(hourTimecardDto.getFirstName() != null && hourTimecardDto.getFirstName().length() > 45) {
                hourTimecardDto.getMessageList().add(new MessageDto(1, "Recevied First Name is longer than 45 characters, truncated to first 45 characters."));
                hourTimecardDto.setFirstName(hourTimecardDto.getFirstName().substring(0, 45));
            }

            if(hourTimecardDto.getEmployeeTypeName() != null && hourTimecardDto.getEmployeeTypeName().length() > 5) {
                hourTimecardDto.getMessageList().add(new MessageDto(1, "Recevied Employee Type Name is longer than 5 characters, truncated to first 5 characters."));
                hourTimecardDto.setEmployeeTypeName(hourTimecardDto.getEmployeeTypeName().substring(0, 5));
            }

            if(hourTimecardDto.getPayFrequency() != null && hourTimecardDto.getPayFrequency().length() > 10) {
                hourTimecardDto.getMessageList().add(new MessageDto(1, "Recevied Pay Frequency is longer than 10 characters, truncated to first 10 characters."));
                hourTimecardDto.setPayFrequency(hourTimecardDto.getPayFrequency().substring(0, 10));
            }


            for (HourTimecardGrossDto hourTimecardGross : hourTimecardDto.getHourTimecardGrossList()) {
                if(!hourTimecardGross.isSkipDayTC()){
                    String workStartDate = "";
                    if (!EMPTY_STRING.equals(CommonUtil.nullCheck(hourTimecardGross.getWorkStartDate()))) {
                        workStartDate = hourTimecardGross.getWorkStartDate() + " - ";
                    }

                    if (hourTimecardGross.getOccupationCode() != null && hourTimecardGross.getOccupationCode().length() > 20) {
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Recevied Occupation Code is longer than 20 characters, truncated to first 20 characters.", 0, 1));
                        hourTimecardGross.setOccupationCode(hourTimecardGross.getOccupationCode().substring(0, 20));
                    }

                    if (hourTimecardGross.getOccupationDescription() != null && hourTimecardGross.getOccupationDescription().length() > 255) {
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Recevied Occupation Description is longer than 255 characters, truncated to first 255 characters.", 0, 1));
                        hourTimecardGross.setOccupationDescription(hourTimecardGross.getOccupationDescription().substring(0, 255));
                    }

                    if (hourTimecardGross.getLocationZipCode() != null && hourTimecardGross.getLocationZipCode().length() > 10) {
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Recevied Location Zip Code is longer than 10 characters, truncated to first 10 characters.", 0, 1));
                        hourTimecardGross.setLocationZipCode(hourTimecardGross.getLocationZipCode().substring(0, 10));
                    }

                    if (hourTimecardGross.getLocationCode() != null && hourTimecardGross.getLocationCode().length() > 15) {
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Recevied Location Code is longer than 15 characters, truncated to first 15 characters.", 0, 1));
                        hourTimecardGross.setLocationCode(hourTimecardGross.getLocationCode().substring(0, 15));
                    }

                    if (hourTimecardGross.getPayType() != null && hourTimecardGross.getPayType().length() > 20) {
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Recevied Pay Type is longer than 20 characters, truncated to first 20 characters.", 0, 1));
                        hourTimecardGross.setPayType(hourTimecardGross.getPayType().substring(0, 20));
                    }

                    if(hourTimecardGross.getPayTypeCode() != null && hourTimecardGross.getPayTypeCode().length() > 50) {
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Recevied Pay Type Code is longer than 50 characters, truncated to first 50 characters.", 0, 1));
                        hourTimecardGross.setPayTypeCode(hourTimecardGross.getPayTypeCode().substring(0, 50));
                    }

                    /*if(hourTimecardGross.getPayTypeCodeDescription() != null && hourTimecardGross.getPayTypeCodeDescription().length() > 40) {
                        hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(workStartDate + "Recevied Pay Type Code Description is longer than 40 characters, truncated to first 40 characters.", 0, 1));
                        hourTimecardGross.setPayTypeCodeDescription(hourTimecardGross.getPayTypeCodeDescription().substring(0, 40));
                    }*/

                    for (int i = 1; i <= 10; i++) {
                        String value = getTkValue(hourTimecardGross, i);
                        if (value != null && value.length() > 20) {
                            String message = workStartDate + "Recevied tracking key " + i + " value is longer than 20 characters, truncated to first 20 characters.";
                            hourTimecardGross.getGrossErrors().add(new ImportTimecardMessageDto(message, 0, 1));
                            setTkValue(hourTimecardGross, i, value.substring(0, 20));
                        }
                    }
                }
            }

            if (hourTimecardDto.getMessageList() != null && !hourTimecardDto.getMessageList().isEmpty()
                    && hourTimecardDto.getMessageList().stream().anyMatch(message -> message.getIsError() == 1)) {
                hourTimecardDto.setCalcError(1);
            }

            if (hourTimecardDto.getHeaderErrors() != null && !hourTimecardDto.getHeaderErrors().isEmpty()) {
                hourTimecardDto.setCalcError(1);
            }

        } catch (Exception ex) {
            throw new RuntimeException("Error in field validation: " + ex.getMessage(), ex);
        }
    }

    public HomeStateForBDDto validateHomeStateForBatchDefault(HomeStateForBDDto homeState) throws Exception {
        commonDao.saveAPILog("validateHomeStateForBatchDefault", "Validate HomeState", "Method Started "+ homeState.getEorEmployeeId(), homeState.getUpdateUser().toString());
        HomeStateForBDDto homeStateDto = new HomeStateForBDDto();
        Integer projectLocationValueExists = 0;
        Integer isProjectLocationCreated = 0;
        ProjectLocationDto projectLocationCreatedDto = new ProjectLocationDto();
        try {
            if (CommonUtil.nullCheck(homeState.getEorEmployeeId()) > 0) {
                homeStateDto = hourTimecardDao.getHomeStateLocationIdforBD(homeState.getProjectId(), homeState.getEorEmployeeId(), homeState.getZip(), homeState.getLocationCode());
                if (homeStateDto != null && homeStateDto.getEmployeeLocation() != null) {
                    homeState.setEmployeeLocation(homeStateDto.getEmployeeLocation());
                }
                if (homeStateDto != null && homeStateDto.getProjectLocationId() != null) {
                    homeState.setProjectLocationId(homeStateDto.getProjectLocationId());
                    homeState.setLocationId(homeStateDto.getLocationId());
                    homeState.setState(homeStateDto.getState());
                    homeState.setGeoCode(homeStateDto.getGeoCode());
                    homeState.setCountry(homeStateDto.getCountry());
                    homeState.setZip(homeStateDto.getZip());
                    homeState.setIsError(0);
                } else {
                    List<EorEmployeeDataDto> eorEmployeeDataDtos = eorEmployeeDao.getEorEmployeeDataDetails(homeState.getEorId(), homeState.getEorEmployeeId(), null);
                    if (!eorEmployeeDataDtos.isEmpty() && isProjectLocationCreated == 0) {
                        EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
                        if (!CommonUtil.nullCheck(eorEmployeeData.getpCountry()).equalsIgnoreCase("US")) {
                            if (!CommonUtil.nullCheck(eorEmployeeData.getCurrentW4FederalSuiState()).isEmpty()) {
                                List<LocationDto> locationDto = hourTimecardDao.getLocationDetailsByState(eorEmployeeData.getCurrentW4FederalSuiState());
                                if (!locationDto.isEmpty() && locationDto.size() == 1) {
                                    List<ProjectLocationDto> projectLocationDto = hourTimecardDao.getProjectLocationIdByZipCode(homeState.getProjectId(), locationDto.get(0).getZip());
                                    if (!projectLocationDto.isEmpty()) {
                                        if (projectLocationDto.size() == 0) {
                                            homeState.setState(locationDto.get(0).getLocationState());
                                            homeState.setCity(locationDto.get(0).getCity());
                                            homeState.setCountry(locationDto.get(0).getCountry());
                                            homeState.setZip(locationDto.get(0).getZip());
                                            homeState.setGeoCode(locationDto.get(0).getGeocode());
                                            homeState.setLocationId(locationDto.get(0).getLocationId());
                                            homeState.setIsError(0);
                                        } else if (projectLocationDto.size() == 1) {
                                            homeState.setLocationId(projectLocationDto.get(0).getLocationId());
                                            homeState.setProjectLocationId(projectLocationDto.get(0).getProjectLocationId());
                                            homeState.setCity(projectLocationDto.get(0).getCity());
                                            homeState.setState(projectLocationDto.get(0).getState());
                                            homeState.setGeoCode(projectLocationDto.get(0).getGeocode());
                                            homeState.setCountry(projectLocationDto.get(0).getCountry());
                                            homeState.setZip(projectLocationDto.get(0).getZip());
                                            homeState.setIsError(0);
                                            projectLocationValueExists = 1;
                                        } else {
                                            homeState.setIsError(1);
                                            homeState.setErrorMessage("There are multiple project locations for this zip : " + locationDto.get(0).getZip());
                                        }
                                    } else {
                                        homeState.setState(locationDto.get(0).getLocationState());
                                        homeState.setCity(locationDto.get(0).getCity());
                                        homeState.setCountry(locationDto.get(0).getCountry());
                                        homeState.setZip(locationDto.get(0).getZip());
                                        homeState.setGeoCode(locationDto.get(0).getGeocode());
                                        homeState.setLocationId(locationDto.get(0).getLocationId());
                                        homeState.setIsError(0);
                                    }
                                } else {
                                    String errMsg = locationDto.isEmpty() || locationDto.size() == 0 ? "No location data found for this state " + eorEmployeeData.getCurrentW4FederalSuiState() : "Multiple state data found for Sui State : " + eorEmployeeData.getCurrentW4FederalSuiState();
                                    homeState.setIsError(1);
                                    homeState.setErrorMessage(errMsg);
                                }
                            } else {
                                homeState.setIsError(1);
                                homeState.setErrorMessage("No Sui State found for this Eor Employee : " + homeState.getEorEmployeeId());
                            }
                        } else {
                            homeState.setState(eorEmployeeData.getpState());
                            homeState.setCity(eorEmployeeData.getpCity());
                            homeState.setCountry(eorEmployeeData.getpCountry());
                            homeState.setZip(eorEmployeeData.getpZip().substring(0, 5));
                            homeState.setGeoCode(eorEmployeeData.getpAddressGeocode());
                            homeState.setIsError(0);
                        }
                        if (CommonUtil.nullCheck(homeState.getIsError()) == 0 && projectLocationValueExists == 0) {
                            List<Integer> locationId = new ArrayList<>();
                            if (CommonUtil.nullCheck(homeState.getLocationId()) > 0) {
                                locationId.add(homeState.getLocationId());
                            } else {
                                locationId = hourTimecardDao.getLocationIdByZipCode(homeState.getZip());
                            }
                            // Saving Project Location
                            if (!locationId.isEmpty()) {
                                if (locationId.size() == 1) {
                                    // Checking if location exists in contract work location
                                    Map<String, Object> isLocationExistsInContractWorkLocation = hourTimecardDao.isLocationExistsInContractWorkLocation(homeState.getProjectId(), homeState.getContractId(), locationId.get(0));
                                    if (isLocationExistsInContractWorkLocation != null && !isLocationExistsInContractWorkLocation.isEmpty()) {
                                        Integer setupExists = (Integer) isLocationExistsInContractWorkLocation.get("setupExists");
                                        String locationCode = (String) isLocationExistsInContractWorkLocation.get("locationCode");
                                        if (setupExists == 0) {
                                            homeState.setIsError(1);
                                            homeState.setErrorMessage("This Location '"+locationCode+"' is not part of Contract Work Location");
                                        } else {
                                            ProjectLocationDto projectLocationDto = new ProjectLocationDto();
                                            projectLocationDto.setState(homeState.getState());
                                            projectLocationDto.setCity(homeState.getCity());
                                            projectLocationDto.setLocationId(locationId.get(0));
                                            projectLocationDto.setCountry(homeState.getCountry());
                                            projectLocationDto.setZip(homeState.getZip());
                                            projectLocationDto.setProjectId(homeState.getProjectId());
                                            projectLocationDto.setUpdateUser(homeState.getUpdateUser());
                                            projectLocationDto.setSource(SourceUtil.getSourceByValue(11));
                                            projectLocationDto.setDeleted(0);
                                            projectLocationDto = projectLocationService.saveOrUpdateProjectLocation(projectLocationDto);
                                            projectLocationCreatedDto = projectLocationDto;
                                            commonDao.saveAPILog("validateHomeStateForBatchDefault", "Validate HomeState", "Project location created "+ projectLocationDto.getProjectLocationId(), homeState.getUpdateUser().toString());
                                            if (!CommonUtil.nullCheck(projectLocationDto.getMessage()).isEmpty()) {
                                                homeState.setIsError(1);
                                                homeState.setErrorMessage(projectLocationDto.getMessage());
                                            } else {
                                                homeState.setLocationId(projectLocationDto.getLocationId());
                                                homeState.setProjectLocationId(projectLocationDto.getProjectLocationId());
                                                homeState.setState(projectLocationDto.getState());
                                                homeState.setGeoCode(projectLocationDto.getGeocode());
                                                homeState.setCountry(projectLocationDto.getCountry());
                                                homeState.setZip(projectLocationDto.getZip());
                                                homeState.setIsError(0);
                                                isProjectLocationCreated = 1;
                                            }
                                        }
                                    } else {
                                        homeState.setIsError(1);
                                        homeState.setErrorMessage("No Contract Work Location found for this project : " + homeState.getProjectId());
                                    }
                                } else {
                                    homeState.setIsError(1);
                                    homeState.setErrorMessage("There are multiple location Ids for this zip : " + homeState.getZip());
                                }
                            } else {
                                homeState.setIsError(1);
                                homeState.setErrorMessage("No location data found for this zip code " + homeState.getZip());
                            }
                        }
                    } else if (isProjectLocationCreated == 0) {
                        homeState.setIsError(1);
                        homeState.setErrorMessage("No Eor Employee record found for this eorEmployeeId : " + homeState.getEorEmployeeId());
                    } else if (isProjectLocationCreated == 1 && projectLocationCreatedDto != null) {
                        homeState.setLocationId(projectLocationCreatedDto.getLocationId());
                        homeState.setProjectLocationId(projectLocationCreatedDto.getProjectLocationId());
                        homeState.setState(projectLocationCreatedDto.getState());
                        homeState.setGeoCode(projectLocationCreatedDto.getGeocode());
                        homeState.setCountry(projectLocationCreatedDto.getCountry());
                        homeState.setZip(projectLocationCreatedDto.getZip());
                        homeState.setIsError(0);
                    }
                }
            } else {
                homeState.setIsError(1);
                homeState.setErrorMessage("No Eor Employee record exist to match Home state location.");
            }
        } catch (Exception e) {
            commonDao.saveAPILog("validateHomeStateForBatchDefault", "Validate HomeState", "Exception in Class : "+ ExceptionUtils.getStackTrace(e), homeState.getUpdateUser().toString());
            homeState.setIsError(1);
            homeState.setErrorMessage(e.getMessage());
        }
        return homeState;
    }

    @Override
    public Map<String, Object> validateTimecardDates(List<HourTimecardGrossDto> hourTimecardGrossList) throws Exception{
        Map<String, Object> result = new HashMap<>();
        try{
            if (hourTimecardGrossList != null && !hourTimecardGrossList.isEmpty()) {

                HourTimecardGrossDto firstDto = hourTimecardGrossList.stream()
                        .filter(dto -> dto.getWorkStartDate() != null && !dto.getWorkStartDate().isEmpty())
                        .findFirst()
                        .orElse(null);

                if (firstDto != null) {
                    String firstPeriod = getPayPeriod(firstDto.getWorkStartDate());
                    Date firstDate = new SimpleDateFormat("yyyy-MM-dd").parse(firstDto.getWorkStartDate());
                    int firstMonth = firstDate.getMonth();
                    int firstYear = firstDate.getYear();

                    for (HourTimecardGrossDto dto : hourTimecardGrossList) {
                        Date startDate = new SimpleDateFormat("yyyy-MM-dd").parse(dto.getWorkStartDate());
                        Date endDate = new SimpleDateFormat("yyyy-MM-dd").parse(dto.getWorkEndDate());

                        String startPeriod = getPayPeriod(dto.getWorkStartDate());
                        String endPeriod = getPayPeriod(dto.getWorkEndDate());

                        if (startDate.getMonth() != endDate.getMonth() ||
                                startDate.getYear() != endDate.getYear() ||
                                startPeriod == null || !startPeriod.equals(firstPeriod) ||
                                endPeriod == null || !endPeriod.equals(firstPeriod) ||
                                startDate.getMonth() != firstMonth ||
                                startDate.getYear() != firstYear) {

                            result.put("isValid", false);
                            result.put("error", "Work dates must be within the same semi-monthly pay period (1–15 or 16–EOM).");
                            return result;
                        }
                    }
                }
            }
        }catch (Exception e) {
            commonDao.saveAPILog("validateTimecardDates", "Exception", "Exception in Class : "+ ExceptionUtils.getStackTrace(e), "");
        }
        result.put("isValid", true);
        return result;
    }

    private String getPayPeriod(String dateStr) throws Exception {
        try{
            if (dateStr != null && !dateStr.isEmpty()) {
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                Date date = sdf.parse(dateStr);
                int day = date.getDate();
                return day <= 15 ? "1-15" : "16-EOM";
            }

        } catch (Exception e) {
            commonDao.saveAPILog("getPayPeriod", "Exception", "Exception in Class : "+ ExceptionUtils.getStackTrace(e), "");
        }
        return EMPTY_STRING;
    }

    private void calculateFringesAndDeductions(HourTimecardDto hourTimecardDto) {
        try {
            Integer result = 1;// 1-success, 0- Has Warnings, -1-Errored
            hourTimecardService.updateTimecardDay(hourTimecardDto.getTimecardHeaderId());
            hourTimecardService.updateTimecardDayOccupation(hourTimecardDto.getTimecardHeaderId());

            if (hourTimecardDto != null) {

                Integer isHomePlanContract = timecardService.isHomePlanContract(hourTimecardDto.getContractId());
                if (isHomePlanContract != null && isHomePlanContract == 0) {
                    Integer isHomePlanPaid = timecardService.getHomePlanContract(hourTimecardDto.getUnionLocalId(),
                            hourTimecardDto.getEorEmployeeId());
                    if (isHomePlanPaid != null && isHomePlanPaid == 1) {
                        timecardIoService.insertTimecardMessage(hourTimecardDto.getBatchId(), hourTimecardDto.getSsn(), hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser());
                    }
                }

                //Calculating Fringes
                result = fringeService.calculateTimeCardFringes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getUpdateUser(), true, true);

                if (result >= 0) {
                    timecardIoService.updatePayCodes(hourTimecardDto.getTimecardHeaderId(), hourTimecardDto.getBatchId());
                }
                // Calculating Deductions
                String error = htgDeductionService.calculateHtgDeductions(hourTimecardDto);

                if ((error != null && !error.isEmpty())) {
                    hourTimecardDto.setMessage(error);
                }
            }
            if (hourTimecardDto.getMessage() != null && !hourTimecardDto.getMessage().isEmpty()) {
                TimeCardMessageDto timecardMessage = new TimeCardMessageDto();
                timecardMessage.setBatchId(hourTimecardDto.getBatchId());
                timecardMessage.setComputeMessage(hourTimecardDto.getMessage());
                timecardMessage.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
                timecardMessage.setSeverity("E");
                timecardMessage.setUpdateUser(hourTimecardDto.getUpdateUser());
                timecardMessage.setDeleted(0);
                timecardMessage.setCreatedOn(DateUtil.getFullDate());
                timecardService.insertHtgMessages(Arrays.asList(timecardMessage));
            }
        } catch (Exception e) {
            throw new RuntimeException("Error in calculating fringes and deductions: " + e.getMessage(), e);
        }

    }

    public boolean isNoCoverageGroup(String s) {
        if (s == null) return false;
        Pattern NO_COVERAGE_PATTERN = Pattern.compile("no[-\\s\\w/]*coverage", Pattern.CASE_INSENSITIVE);
        Matcher matcher = NO_COVERAGE_PATTERN.matcher(s);
        return matcher.find();
    }

    public void saveDeductions(HourTimecardDto hourTimecardDto) {
        try {
            if (hourTimecardDto.getImportTimecardDeduction() != null && !hourTimecardDto.getImportTimecardDeduction().isEmpty()) {
                HourTimecardDto messageDto = new HourTimecardDto();
                List<DeductionTypeDto> deductionList = new ArrayList<>();
                List<EorEmployeeDeductionDto> eorEmployeeDeductionList = new ArrayList<>();
                List<EorEmployeeDeductionDto> employeeDeduction = new ArrayList<>();

                messageDto.setBatchId(hourTimecardDto.getBatchId());
                messageDto.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
                messageDto.setSsn(hourTimecardDto.getSsn());
                messageDto.setUpdateUser(hourTimecardDto.getUpdateUser());

                if (CommonUtil.nullCheck(hourTimecardDto.getEorEmployeeId()) != 0) {
                    eorEmployeeDeductionList = eorEmployeeService.getEorEmployeeDeductionByEorEmployeeId(hourTimecardDto.getEorEmployeeId());

                    deductionList = batchDeductionService.getDeductionTypeComboList(null, 0, null, null, null);

                    for (ImportTimecardDeductionDto deduction : hourTimecardDto.getImportTimecardDeduction()) {
                        DeductionType deductionType;
                        List<DeductionTypeDto> allowedDeduction = new ArrayList<>();
                        String calcBy;
                        if (CommonUtil.nullCheck(deduction.getDeductionTypeId()) == 0) {
                            messageDto.getMessageList().add(
                                    new MessageDto(1, "The " +  deduction.getDeductionType()
                                            + " received in Excel with '" + deduction.getRate() + "' is not Mapped, please verify")
                            );
                            continue;
                        } else {
                            deductionType = commonDao.getEntityById(DeductionType.class, deduction.getDeductionTypeId());
                            if (deductionType == null || CommonUtil.nullCheck(deductionType.getDeleted()) == 1) {
                                messageDto.getMessageList().add(
                                        new MessageDto(1, deduction.getDeductionType()+ "is not mapped, Please update the Deduction.")
                                );
                                continue;
                            }
                        }

                        if (deductionList != null || !deductionList.isEmpty()) {
                            allowedDeduction = deductionList.stream()
                                    .filter(eorDeduction -> eorDeduction.getDeductionTypeId().equals(deduction.getDeductionTypeId()))
                                    .collect(Collectors.toList());

                            if (allowedDeduction.isEmpty()) {
                                messageDto.getMessageList().add(
                                        new MessageDto(1, ("".equals(CommonUtil.nullCheck(deduction.getDeductionType())) ? "Deduction Type ID " + deduction.getDeductionTypeId() : "Deduction Type " + deduction.getDeductionType())
                                                + " is not set for EOR")
                                );
                                continue;
                            }
                        }

                        employeeDeduction = eorEmployeeDeductionList.stream()
                                .filter(eorDeduction -> eorDeduction.getDeductionTypeId().equals(deduction.getDeductionTypeId()))
                                .collect(Collectors.toList());

                        if (employeeDeduction.isEmpty()) {
                            messageDto.getMessageList().add(
                                    new MessageDto(0, deduction.getDeductionType() + " is not in the EOR")
                            );
                        } else {
                            calcBy = CommonUtil.nullCheck(employeeDeduction.get(0).getCalculateBy());

                            String finalCalcBy = calcBy;
                            boolean matchFound = eorEmployeeDeductionList.stream().anyMatch(eorDeduction ->
                                    CommonUtil.nullCheck(eorDeduction.getDeductionTypeId()).equals(deduction.getDeductionTypeId()) &&
                                            CommonUtil.nullCheck(eorDeduction.getCalculateRate()).compareTo(CommonUtil.nullCheck(deduction.getRate())) == 0 &&
                                            CommonUtil.nullCheck(eorDeduction.getCalculateBy()).equalsIgnoreCase(finalCalcBy)
                            );

                            if (matchFound) {
                                continue;
                            }

                            boolean mismatchFound = eorEmployeeDeductionList.stream().anyMatch(eorDeduction ->
                                    CommonUtil.nullCheck(eorDeduction.getDeductionTypeId()).equals(deduction.getDeductionTypeId()) &&
                                            (CommonUtil.nullCheck(eorDeduction.getCalculateRate()).compareTo(CommonUtil.nullCheck(deduction.getRate())) != 0 ||
                                                    !CommonUtil.nullCheck(eorDeduction.getCalculateBy()).equalsIgnoreCase(calcBy))
                            );

                            if (mismatchFound) {
                                messageDto.getMessageList().add(
                                        new MessageDto(0, "The '" + deduction.getDeductionType() + "' received in Excel is " + deduction.getRate() + ", please verify")
                                );
                                continue;
                            }
                        }

                        if (CommonUtil.nullCheck(deductionType.getIsAllowForTc()) == 0) {
                            messageDto.getMessageList().add(
                                    new MessageDto(1, "The " + deduction.getDeductionType()+ " is specified to not Allowed for TC")
                            );
                            continue;
                        }

                        TimecardDeductionDto timecardDeductionDto = new TimecardDeductionDto();
                        timecardDeductionDto.setDeductionTypeId(deduction.getDeductionTypeId());
                        timecardDeductionDto.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
                        timecardDeductionDto.setCalculateRate(CommonUtil.nullCheck(deduction.getRate()));
                        timecardDeductionDto.setCalculateBy(CommonUtil.nullCheck(deduction.getCalcBy()));
                        timecardDeductionDto.setCalculatedOn(deductionType.getCalculateOn());
                        timecardDeductionDto.setDeductionType(deductionType.getDeductionType());
                        timecardDeductionDto.setDescription(deductionType.getDescription());
                        timecardDeductionDto.setDeleted(0);
                        timecardDeductionDto.setIsNotTaken(0);
                        timecardDeductionDto.setIsZeroNetCheck(0);
                        timecardDeductionDto.setUpdateUser(hourTimecardDto.getUpdateUser());
                        timecardDeductionDto.setUpdateCount(0);

                        deductionService.saveOrUpdateTimecardDeduction(timecardDeductionDto);

                    }
                } else {

                    deductionList = batchDeductionService.getDeductionTypeComboList(null, 0, null, null, null);

                    for (ImportTimecardDeductionDto deduction : hourTimecardDto.getImportTimecardDeduction()) {

                        Integer deductionTypeId = deduction.getDeductionTypeId();
                        String deductionTypeName = deduction.getDeductionType();

                        if (CommonUtil.nullCheck(deductionTypeId) == 0) {
                            messageDto.getMessageList().add(
                                    new MessageDto(1,
                                            "The " + deductionTypeName +
                                                    " received in Excel with '" + deduction.getRate() +
                                                    "' is not Mapped, please verify")
                            );
                            continue;
                        }

                        DeductionType deductionType =
                                commonDao.getEntityById(DeductionType.class, deductionTypeId);

                        if (deductionType == null || CommonUtil.nullCheck(deductionType.getDeleted()) == 1) {
                            messageDto.getMessageList().add(
                                    new MessageDto(1,
                                            deductionTypeName + " is not mapped, Please update the Deduction.")
                            );
                            continue;
                        }

                        if (!CollectionUtils.isEmpty(deductionList)) {
                            boolean allowed = deductionList.stream()
                                    .anyMatch(d -> Objects.equals(d.getDeductionTypeId(), deduction.getDeductionTypeId()));

                            if (!allowed) {
                                String label = CommonUtil.nullCheck(deduction.getDeductionType()).isEmpty()
                                        ? "Deduction Type ID " + deduction.getDeductionTypeId()
                                        : "Deduction Type " + deduction.getDeductionType();

                                messageDto.getMessageList()
                                        .add(new MessageDto(1, label + " is not allowed for Timecard"));
                                continue;
                            }
                        }

                        if (CommonUtil.nullCheck(deductionType.getIsAllowForTc()) == 0) {
                            messageDto.getMessageList().add(
                                    new MessageDto(1,
                                            "The " + deduction.getDeductionType() + " is specified to not Allowed for TC")
                            );
                            continue;
                        }

                        TimecardDeductionDto timecardDeductionDto = new TimecardDeductionDto();
                        timecardDeductionDto.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
                        timecardDeductionDto.setDeductionTypeId(deduction.getDeductionTypeId());
                        timecardDeductionDto.setCalculateRate(CommonUtil.nullCheck(deduction.getRate()));
                        timecardDeductionDto.setDeductionType(deductionType.getDeductionType());
                        timecardDeductionDto.setDescription(deductionType.getDescription());
                        timecardDeductionDto.setAmountCalculatedOn(BigDecimal.ZERO);
                        timecardDeductionDto.setCalculateBy(FLAT_CALCULATION);
                        timecardDeductionDto.setCalculatedOn(FLAT_CALCULATION);
                        timecardDeductionDto.setIsNotTaken(0);
                        timecardDeductionDto.setIsOneTimeDeduction(1);
                        timecardDeductionDto.setIsZeroNetCheck(0);
                        timecardDeductionDto.setDeleted(0);
                        timecardDeductionDto.setUpdateCount(0);
                        timecardDeductionDto.setCreateDatetime(DateUtil.getFullDate());
                        timecardDeductionDto.setUpdateUser(hourTimecardDto.getUpdateUser());
                        deductionService.saveOrUpdateTimecardDeduction(timecardDeductionDto);
                    }
                }

                if (CommonUtil.nullCheck(messageDto.getTimecardHeaderId()) != 0 && messageDto.getMessageList() != null && !messageDto.getMessageList().isEmpty()) {
                    hourTimecardService.savetimecardMessage(messageDto);
                }
            }
        } catch (Exception ex) {
            commonDao.saveAPILog("saveDeductions", "Exception", "Exception in Class : " + ExceptionUtils.getStackTrace(ex), "");
        }
    }

    private String getTkValue(HourTimecardGrossDto dto, int index) {
        switch (index) {
            case 1: return dto.getTk1Value();
            case 2: return dto.getTk2Value();
            case 3: return dto.getTk3Value();
            case 4: return dto.getTk4Value();
            case 5: return dto.getTk5Value();
            case 6: return dto.getTk6Value();
            case 7: return dto.getTk7Value();
            case 8: return dto.getTk8Value();
            case 9: return dto.getTk9Value();
            case 10: return dto.getTk10Value();
            default: return null;
        }
    }

    private void setTkValue(HourTimecardGrossDto dto, int index, String value) {
        switch (index) {
            case 1: dto.setTk1Value(value); break;
            case 2: dto.setTk2Value(value); break;
            case 3: dto.setTk3Value(value); break;
            case 4: dto.setTk4Value(value); break;
            case 5: dto.setTk5Value(value); break;
            case 6: dto.setTk6Value(value); break;
            case 7: dto.setTk7Value(value); break;
            case 8: dto.setTk8Value(value); break;
            case 9: dto.setTk9Value(value); break;
            case 10: dto.setTk10Value(value); break;
        }
    }

    private String getTkName(TrackingKeySetDto dto, int index) {
        switch (index) {
            case 1: return dto.getTk1Name();
            case 2: return dto.getTk2Name();
            case 3: return dto.getTk3Name();
            case 4: return dto.getTk4Name();
            case 5: return dto.getTk5Name();
            case 6: return dto.getTk6Name();
            case 7: return dto.getTk7Name();
            case 8: return dto.getTk8Name();
            case 9: return dto.getTk9Name();
            case 10: return dto.getTk10Name();
            default: return null;
        }
    }

    private boolean isTrackingKeySetRequired(TrackingKeySetDto dto, int index) {
        switch (index) {
            case 1: return CommonUtil.nullCheck(dto.getTk1Req()) == 1;
            case 2: return CommonUtil.nullCheck(dto.getTk2Req()) == 1;
            case 3: return CommonUtil.nullCheck(dto.getTk3Req()) == 1;
            case 4: return CommonUtil.nullCheck(dto.getTk4Req()) == 1;
            case 5: return CommonUtil.nullCheck(dto.getTk5Req()) == 1;
            case 6: return CommonUtil.nullCheck(dto.getTk6Req()) == 1;
            case 7: return CommonUtil.nullCheck(dto.getTk7Req()) == 1;
            case 8: return CommonUtil.nullCheck(dto.getTk8Req()) == 1;
            case 9: return CommonUtil.nullCheck(dto.getTk9Req()) == 1;
            case 10: return CommonUtil.nullCheck(dto.getTk10Req()) == 1;
            default: return false;
        }
    }

    private boolean isTrackingKeySetNotAllowed(TrackingKeySetDto dto, int index) {
        switch (index) {
            case 1: return CommonUtil.nullCheck(dto.getTk1Allow()) == 0;
            case 2: return CommonUtil.nullCheck(dto.getTk2Allow()) == 0;
            case 3: return CommonUtil.nullCheck(dto.getTk3Allow()) == 0;
            case 4: return CommonUtil.nullCheck(dto.getTk4Allow()) == 0;
            case 5: return CommonUtil.nullCheck(dto.getTk5Allow()) == 0;
            case 6: return CommonUtil.nullCheck(dto.getTk6Allow()) == 0;
            case 7: return CommonUtil.nullCheck(dto.getTk7Allow()) == 0;
            case 8: return CommonUtil.nullCheck(dto.getTk8Allow()) == 0;
            case 9: return CommonUtil.nullCheck(dto.getTk9Allow()) == 0;
            case 10: return CommonUtil.nullCheck(dto.getTk10Allow()) == 0;
            default: return false;
        }
    }

    public void checkForEorEmployeeId(HourTimecardDto hourTimecardDto) {
        String firstName = CommonUtil.nullCheck(hourTimecardDto.getFirstName()), lastName = CommonUtil.nullCheck(hourTimecardDto.getLastName()), sscn = CommonUtil.nullCheck(hourTimecardDto.getSsn()), taxId=hourTimecardDto.getTaxId();
        Integer alternateEmployeeId = hourTimecardDto.getClientEmployeeAlternateID(), eorId = hourTimecardDto.getEorId();
        List<EorEmployeeDto> eorMappingEmpList = this.eorEmployeeService.getEorEmployeeMatchList(firstName, lastName, sscn, eorId, alternateEmployeeId,taxId);
        if (eorMappingEmpList.size() == 1) {
            hourTimecardDto.setEorEmployeeId(eorMappingEmpList.get(0).getEorEmployeeId());
            hourTimecardDto.setCountry(eorMappingEmpList.get(0).getCountry());
        }
    }
}
