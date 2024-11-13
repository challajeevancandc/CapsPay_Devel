package com.capspay.controller.fms;

import com.amazonaws.HttpMethod;
import com.amazonaws.auth.AWSSessionCredentials;
import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.AmazonS3ClientBuilder;
import com.amazonaws.services.s3.model.*;
import com.amazonaws.services.s3.model.lifecycle.LifecycleFilter;
import com.amazonaws.services.s3.model.lifecycle.LifecyclePrefixPredicate;
import com.capspay.controller.ErrorHandlingController;
import com.capspay.controller.batch.TimecardController;
import com.capspay.controller.client.ProjectController;
import com.capspay.controller.common.CommonController;
import com.capspay.controller.timecard.CrewTimecardController;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.common.NoteDao;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dao.projects.ProjectLocationDao;
import com.capspay.dao.security.RedisDAO;
import com.capspay.dao.security.UserDao;
import com.capspay.dao.setup.ContractUnionScheduleOccupationDao;
import com.capspay.dao.setup.UnionDao;
import com.capspay.dao.system.HireLocationDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.ExpenseDao;
import com.capspay.dto.batch.ApproveBatchDto;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.dto.batch.UpdateBatchDto;
import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.ProjectsSubDto;
import com.capspay.dto.combo.*;
import com.capspay.dto.common.*;
import com.capspay.dto.eor.*;
import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.dto.gtn.GtnInvoiceGroupTotalsDto;
import com.capspay.dto.gtn.TestConsumerInputDto;
import com.capspay.dto.htgmediaweb.BankDTO;
import com.capspay.dto.projects.*;
import com.capspay.dto.security.SecurityUserDto;
import com.capspay.dto.setup.UnionOccupationDetailsComboDto;
import com.capspay.dto.symmetry.PayCalcRequestWrapper;
import com.capspay.dto.symmetry.PayCalcResponseDto;
import com.capspay.dto.symmetry.TaxIDListRequestWrapper;
import com.capspay.dto.system.WorkZoneDto;
import com.capspay.dto.timecard.*;
import com.capspay.model.common.Country;
import com.capspay.model.eor.EorEmployeeClientRehire;
import com.capspay.model.eor.EorEmployeeMailingAddress;
import com.capspay.model.gtn.InvoiceGroupTotals;
import com.capspay.model.projects.PayrollInput;
import com.capspay.model.projects.ProjectLocation;
import com.capspay.model.security.User;
import com.capspay.quartz.schedule.CreateOrgServiceV2;
import com.capspay.quartz.schedule.UploadAPIService;
import com.capspay.quartz.schedule.UploadFileDetailsDto;
import com.capspay.queue.rabbit.ConsumerProcessService;
import com.capspay.service.awsS3.S3Service;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.client.ClientEmployeeService;
import com.capspay.service.client.ClientService;
import com.capspay.service.client.ProjectService;
import com.capspay.service.common.NoteService;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.eor.impl.EmployeeType;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.projects.ProjectEmployeeService;
import com.capspay.service.projects.ProjectLocationService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.service.security.UserService;
import com.capspay.service.setup.ContractService;
import com.capspay.service.setup.ContractUnionScheduleOccupationScaleService;
import com.capspay.service.setup.UnionService;
import com.capspay.service.symmetry.PayCalcService;
import com.capspay.service.symmetry.SymmetryAddressVerificationService;
import com.capspay.service.symmetry.TaxIdListService;
import com.capspay.service.symmetry.impl.AddressVerificationData;
import com.capspay.service.system.LocationService;
import com.capspay.service.system.WorkStatusService;
import com.capspay.service.system.WorkZoneService;
import com.capspay.service.timecard.*;
import com.capspay.utils.*;
import com.capspay.utils.ResponseList;
import com.capspay.utils.ParamsEnum.*;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import com.google.gson.Gson;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.commons.io.FileUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.pdfbox.multipdf.PDFMergerUtility;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.context.request.RequestAttributes;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import javax.annotation.Nullable;
import javax.servlet.http.HttpServletResponse;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.math.BigDecimal;
import java.net.URL;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.Map.Entry;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.Executors;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

import org.springframework.web.util.HtmlUtils;
import redis.clients.jedis.Jedis;
import com.amazonaws.auth.DefaultAWSCredentialsProviderChain;

import static com.capspay.utils.ApplicationConstants.*;
import org.apache.commons.lang3.exception.ExceptionUtils;

@RestController
public class ExternalController extends ErrorHandlingController {
    
    private static final Logger logger = LoggerFactory.getLogger(ExternalController.class);

	private Integer cpProjectId=null;

    @Autowired
    private EorEmployeeService eorEmployeeService;

    @Autowired
    AutomationTimecardService automationTimecardService;

    @Autowired
    private BatchService batchService;

    @Autowired
    private ProjectService projectService;

    @Autowired
    UploadAPIService uploadAPIService;

    @Autowired
    TimecardService timecardService;

    @Autowired
    EorEmployeeDao eorEmployeeDao;

    @Autowired
    private NoteService noteService;

    @Autowired
    private ClientService clientService;

    @Autowired
    PayrollInputDao payrollInputDao;

    @Autowired
    TimecardDao timecardDao;

    @Autowired
    NoteDao noteDao;

    @Autowired
    Environment environment;

    @Autowired
    EmailService emailService;

    @Autowired
    CommonDao commonDao;

    @Autowired
    SymmetryAddressVerificationService addressVerificationService;

    @Autowired
    ProjectLocationService projectLocationService;

    @Autowired
    ProjectDao projectDao;

    @Autowired
    ContractService contractService;

    @Autowired
    ProjectLocationDao projectLocationDao;

    @Autowired
    HourTimecardService hourTimecardService;

    @Autowired
    CrewTimecardService crewTimecardService;

    @Autowired
    CrewTimecardDao crewTimecardDao;

    @Autowired
    FringeService fringeService;

    @Autowired
    TimecardIoService timecardIoService;

    @Autowired
    HtgDeductionService htgDeductionService;

    @Autowired
    ClientDao clientDao;

    @Autowired
    GtnCalculationService gtnCalculationService;

    @Autowired
    PreInvoiceAuditService preInvoiceAuditService;

    @Autowired
    ConsumerProcessService consumerProcessService;

    @Autowired
    GtnService gtnService;

    @Autowired
    ContractUnionScheduleOccupationDao contractUnionScheduleOccupationDao;

    @Autowired
    ProjectDao projectdao;

    @Autowired
    ContractUnionScheduleOccupationScaleService contractUnionScheduleOccupationScaleService;

    @Autowired
    BatchDao batchDao;

    @Autowired
    GtnCalculationDao gtnCalculationDao;

    @Autowired
    UserService userService;

    @Autowired
    HireLocationDao hireLocationDao;

    @Autowired
    ExpenseDao expenseDao;

    @Autowired
    WorkZoneService workZoneService;

    @Autowired
    WorkStatusService workStatusService;

    @Autowired
    ClientCoordinatorDao clientCoordinatorDao;

    @Autowired
    ClientEmployeeDao clientEmployeeDao;

    @Autowired
    CrewTimecardController crewTimecardController;

    @Autowired
    SubmitReportService submitReportService;

    @Autowired
    S3Service s3Service;

    @Autowired
    TimecardController timecardController;

    @Autowired
    UnionDao unionDao;

    @Autowired
    ExpenseService expenseService;

    @Autowired(required=true)
    CreateOrgServiceV2 createOrgServiceV2;

    @Autowired
    CommonController commonController;

    @Autowired
    ProjectController projectContoller;

    @Autowired
    UserDao userDao;

    @Autowired
    PayrollModificationsNotifierDao payrollModificationsNotifierDao;

    @Autowired
    private PayCalcService payCalcService;

    @Autowired
    TaxIdListService taxIdListService;

    @Autowired
    ClientCoordinatorDao coordinatorDao;

    @Autowired
    private ClientEmployeeService clientEmployeeService;

    @Autowired
    private ProjectEmployeeService projectEmployeeService;

    @Autowired
    private LocationService  locationService;

    @Autowired
    private UnionService unionService;

    @RequestMapping(value = "/fmsController/saveEorEmployeeDraftData", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    EorEmployeeDataDto saveEorEmployeeDraftData(@RequestBody EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
        logger.info("ExternalController -> saveEorEmployeeDraftData"+CommonUtil.nullCheck(eorEmployeeDataDto.getUpdateUser()));
        String source = CommonUtil.nullCheck(eorEmployeeDataDto.getSource());
        if(source.isEmpty()){
            source = CommonUtil.nullCheck(eorEmployeeDataDto.getUserId());
            if(source.isEmpty()){
                throw new Exception(EMPTY_STRING);
            }
        }
        ObjectMapper mapper = new ObjectMapper();
        PayrollInput payrollInput = new PayrollInput();
        payrollInput.setPayrollInput(mapper.writeValueAsString(eorEmployeeDataDto));
        payrollInput.setPayrollInputSource(source);
        payrollInput.setPayrollInputType("DraftData");
        try {
            eorEmployeeDataDto.setFirstName(eorEmployeeDataDto.getFirstName().toUpperCase());
            eorEmployeeDataDto.setLastName(eorEmployeeDataDto.getLastName().toUpperCase());
            eorEmployeeDataDto.setLastPayrollInputId(payrollInput.getPayrollInputId());
            eorEmployeeDataDto = encodeClass(EorEmployeeDataDto.class, eorEmployeeDataDto);
            eorEmployeeDataDto = this.eorEmployeeService.saveEorEmployeeDraftData(eorEmployeeDataDto);
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDataDto.getUpdateUser());
            return eorEmployeeDataDto;
        } catch (Exception e) {
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInput=payrollInputDao.saveOrUpdatePayrollInput(payrollInput, CommonUtil.nullCheck(eorEmployeeDataDto.getUpdateUser()));
            throw e;
        }
    }

    @RequestMapping(value = "/fmsController/updatePaperlessW2OptIn", method = RequestMethod.POST, headers = "Accept=appliction/json")
    public @ResponseBody
    String updatePaperlessW2OptIn(@RequestBody PaperlessW2Dto paperlessW2) throws Exception {
        logger.info("ExternalController -> updatePaperlessW2OptIn");
        String status = "";
        paperlessW2 = encodeClass(PaperlessW2Dto.class, paperlessW2);
        Integer ssnCount = 0;
        ObjectMapper mapper = new ObjectMapper();
        PayrollInput payrollInput = new PayrollInput();
        payrollInput.setPayrollInput(mapper.writeValueAsString(paperlessW2));
        payrollInput.setPayrollInputSource(paperlessW2.getUserId()+"");
        payrollInput.setPayrollInputType("PaperlessW2OptIn");
      try {
        if (!"".equals(CommonUtil.nullCheck(paperlessW2.getPID()))) {
            ssnCount = this.eorEmployeeDao.isSSNValid(paperlessW2.getPID());
        }
        if ("".equals(CommonUtil.nullCheck(paperlessW2.getPID()))) {
            return ApplicationConstants.Empty_SSN;
        }
        if (ssnCount < 1) {
            return ApplicationConstants.Invalid_SSN;
        }
        if (paperlessW2.getW2PaperlessOptIn() > 1 || paperlessW2.getW2PaperlessOptIn() < 0) {
            return ApplicationConstants.Invalid_Input_For_W2Paperless;
        }
        if (paperlessW2.getUserId() == null) {
            return ApplicationConstants.Empty_UserId;
        }
        if(status.isEmpty()){
            this.eorEmployeeDao.updatePaperlessW2OptIn(paperlessW2);
            status = ApplicationConstants.UPDATE_MSG;
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
            payrollInput.setPayrollInputSent(status);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, CommonUtil.nullCheck(paperlessW2.getUserId()));
        }
      }catch (Exception e) {
        payrollInput.setIsErrored(1);
        payrollInput.setIsProcessed(0);
        payrollInput.setException(ExceptionUtils.getStackTrace(e));
        payrollInput=payrollInputDao.saveOrUpdatePayrollInput(payrollInput, CommonUtil.nullCheck(paperlessW2.getUserId()));
        throw e;
      }
      return status;
    }


    @RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeDirectDeposit", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    String saveOrUpdateEorEmployeeDirectDeposit(@RequestBody ExternalDirectDepositDto externalDirectDepositDto) throws Exception {
        logger.info("ExternalController -> saveOrUpdateEorEmployeeDirectDeposit");
        try {
            ObjectMapper mapper = new ObjectMapper();
            List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositDto = externalDirectDepositDto.getDirectDeposits();

            //capture payload into payrollInput
            PayrollInput payrollInput = new PayrollInput();
            payrollInput.setPayrollInput(mapper.writeValueAsString(externalDirectDepositDto));
            payrollInput.setPayrollInputSource(externalDirectDepositDto.getDirectDeposits().get(0).getUserId());
            payrollInput.setPayrollInputType("DD");
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(0);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDirectDepositDto.get(0).getUpdateUser());
            for (EorEmployeeDirectDepositDto eorEmpdd : eorEmployeeDirectDepositDto) {
                if (!eorEmpdd.getBankAccount().matches("[0-9]+")) {
                    throw new Exception(ApplicationConstants.Invalid_Bank_Account_Number);
                }
            }
            String errorMessage = "";
            String ssn = eorEmployeeDirectDepositDto.get(0).getSsn();
            if (CommonUtil.nullCheck(externalDirectDepositDto.getIsDirectDepositActive()) == 0) {
                logger.info("Entering updateIsDirectDepositFlag");
                eorEmployeeDirectDepositDto.get(0).setIsDirectDeposit(0);
                eorEmployeeDirectDepositDto.get(0).setUpdateUser(externalDirectDepositDto.getDirectDeposits().get(0).getUpdateUser());
                eorEmployeeDao.updatingIsDirectDepositFlag(ssn, eorEmployeeDirectDepositDto.get(0).getEmployeeTypeId(), payrollInput.getPayrollInputId(), externalDirectDepositDto.getIsDirectDepositActive(), null, eorEmployeeDirectDepositDto.get(0).getUpdateUser());
                return errorMessage = ApplicationConstants.Inactivating_DD;
            }
            //errorMessage = this.eorEmployeeService.validateEorEmployeeDirectDepositData(eorEmployeeDirectDepositDto);

            if (StringUtils.isEmpty(errorMessage)) {

                List<EorEmployeeDirectDepositDto> sortEorEmployeeDirectDepositList = new ArrayList<EorEmployeeDirectDepositDto>();
                for (EorEmployeeDirectDepositDto ddSortDto : eorEmployeeDirectDepositDto) {
                    if (ddSortDto.getDeleted() == 0) {
                        sortEorEmployeeDirectDepositList.add(ddSortDto);
                    }
                    if (ddSortDto.getBankName() != null && ddSortDto.getBankName().length() > 78) {
                        throw new Exception(ApplicationConstants.DD_BANK_NAME_RANGE);
                    }
                }

                //deleting all the DD records
                eorEmployeeService.deleteEorEmployeeDirectDepositData(ssn, eorEmployeeDirectDepositDto.get(0).getEmployeeTypeId(), eorEmployeeDirectDepositDto.get(0).getUpdateUser(), eorEmployeeDirectDepositDto.get(0).getIsDirectDeposit(), payrollInput.getPayrollInputId());

                if (!sortEorEmployeeDirectDepositList.isEmpty()) {
                    if (sortEorEmployeeDirectDepositList.size() > 3) {
                        throw new Exception(ApplicationConstants.DD_ORDER_OF_PAYMENTS);
                    }

                    List<EorEmployeeDirectDepositDto> eorEmployeeDDDetails = eorEmployeeService.getEorEmployeeDDDetailsBySSN(eorEmployeeDirectDepositDto.get(0));

                    if (!eorEmployeeDDDetails.isEmpty()) {
                        Map<Integer, List<Integer>> eorEmployeePaymentMap = new HashMap<Integer, List<Integer>>();
                        List<Integer> payId = null;
                        for (EorEmployeeDirectDepositDto directDepositDto : eorEmployeeDDDetails) {
                            if (eorEmployeePaymentMap.containsKey(directDepositDto.getEorEmployeeId())) {
                                payId = eorEmployeePaymentMap.get(directDepositDto.getEorEmployeeId());
                            } else {
                                payId = new ArrayList<Integer>();
                            }
                            payId.add(directDepositDto.getEorEmployeePaymentId());
                            eorEmployeePaymentMap.put(directDepositDto.getEorEmployeeId(), payId);
                        }

                        List<EorEmployeeDirectDepositDto> fmsEorEmployeeDirectDepositList = new ArrayList<EorEmployeeDirectDepositDto>();

                        Iterator<Map.Entry<Integer, List<Integer>>> itr = eorEmployeePaymentMap.entrySet().iterator();
                        while (itr.hasNext()) {
                            Map.Entry<Integer, List<Integer>> entry = itr.next();
                            List<Integer> eorEmployeePaymentIds = entry.getValue();
                            Integer totalPercent = 0;
                            String splitBy = null;
                            for (int i = 0; i < sortEorEmployeeDirectDepositList.size(); i++) {
                                EorEmployeeDirectDepositDto eorEmployeeDirectDeposit = new EorEmployeeDirectDepositDto();
                                BeanUtils.copyProperties(sortEorEmployeeDirectDepositList.get(i), eorEmployeeDirectDeposit);
                                if (sortEorEmployeeDirectDepositList.size() == 1 && eorEmployeeDirectDeposit.getSplitBy().equals("P") && eorEmployeeDirectDeposit.getPercentAmount() == 0) {
                                    eorEmployeeDirectDeposit.setPercentAmount(100);
                                }
                                eorEmployeeDirectDeposit.setEorEmployeeId(entry.getKey());
                                if (eorEmployeePaymentIds.size() == 3) {
                                    eorEmployeeDirectDeposit.setEorEmployeePaymentId(eorEmployeePaymentIds.get(i));
                                } else if (eorEmployeePaymentIds.size() == 2) {
                                    if (i >= 2) {
                                        eorEmployeeDirectDeposit.setEorEmployeePaymentId(null);
                                    } else {
                                        eorEmployeeDirectDeposit.setEorEmployeePaymentId(eorEmployeePaymentIds.get(i));
                                    }
                                } else if (eorEmployeePaymentIds.size() == 1) {
                                    if (i >= 1) {
                                        eorEmployeeDirectDeposit.setEorEmployeePaymentId(null);
                                    } else {
                                        eorEmployeeDirectDeposit.setEorEmployeePaymentId(eorEmployeePaymentIds.get(i));
                                    }
                                }
                                if (eorEmployeeDirectDeposit.getSplitBy().equals("P")) {
                                    splitBy = eorEmployeeDirectDeposit.getSplitBy();
                                    totalPercent = totalPercent + eorEmployeeDirectDeposit.getPercentAmount();
                                }
                                eorEmployeeDirectDeposit.setIsFMSRequest(1);
                                eorEmployeeDirectDeposit.setLastPayrollInputId(payrollInput.getPayrollInputId());
                                fmsEorEmployeeDirectDepositList.add(eorEmployeeDirectDeposit);
                            }
                            if (splitBy != null && splitBy.equals("P") && totalPercent != 100) {
                                throw new Exception("Fail, Check your percentages. Please make sure the percentage amounts add up to 100%");
                            }
                        }
                        eorEmployeeService.saveOrUpdateEorEmployeeDirectDeposit(fmsEorEmployeeDirectDepositList);
                        for (EorEmployeeDirectDepositDto fmsEorDirectDepositList : fmsEorEmployeeDirectDepositList) {
                            if (fmsEorDirectDepositList.getIsDirectDeposit() == 1
                                    && CommonUtil.nullCheck(externalDirectDepositDto.getIsDirectDepositActive()) != 0
                                    && CommonUtil.nullCheck(fmsEorDirectDepositList.getDeleted()) == 0) {
                                eorEmployeeDao.updatingIsDirectDepositFlag(ssn, fmsEorDirectDepositList.getEmployeeTypeId(), fmsEorDirectDepositList.getLastPayrollInputId(), externalDirectDepositDto.getIsDirectDepositActive(), null, fmsEorDirectDepositList.getUpdateUser());
                                break;
                            }
                        }
                        errorMessage = "Direct Deposit information updated successfully";
                    } else {
                        throw new Exception("Fail, Employee with SSN " + ssn.replace(ssn.substring(0, 5), "XXX-XX-") + " not found");
                    }
                } else {
                    errorMessage = "Direct Deposit information updated successfully";
                }
            }
            return errorMessage;
        } catch (Exception e) {
            throw e;
        }
    }

    @RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeData", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    EorEmployeeDataDto saveOrUpdateEorEmployeeData(@RequestBody EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
        logger.info("FMSController -> saveOrUpdateEorEmployeeData");
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        PayrollInput payrollInput = new PayrollInput();
        ObjectMapper mapper = new ObjectMapper();
        Long lastPayrollInputId = null;
        Boolean isDataMigration = eorEmployeeDataDto.getIsDataMigration();

        payrollInput.setPayrollInput(mapper.writeValueAsString(eorEmployeeDataDto));
        payrollInput.setPayrollInputSource(eorEmployeeDataDto.getSource());
        payrollInput.setPayrollInputType("EorEmployeeData");
        payrollInput.setIsErrored(0);
        payrollInput.setIsProcessed(0);
        try {
            if(!isDataMigration){
                payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDataDto.getUpdateUser());
                lastPayrollInputId = payrollInput.getPayrollInputId();
                eorEmployeeDataDto.setLastPayrollInputId(lastPayrollInputId);
            }

            eorEmployeeDataDto.setFirstName(eorEmployeeDataDto.getFirstName().toUpperCase());
            eorEmployeeDataDto.setLastName(eorEmployeeDataDto.getLastName().toUpperCase());
            eorEmployeeDataDto.setIsFMSRequest(1);
            if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getSource()))) {
                throw new Exception(ApplicationConstants.EmptySource);
            }
            if ("CORP".equalsIgnoreCase(eorEmployeeDataDto.getEmployeeType())) {
                if (eorEmployeeDataDto.getEorEmployeeCorporationDto() != null) {
                    EorEmployeeCorporationDto eorEmployeeCorporationDto = eorEmployeeDataDto.getEorEmployeeCorporationDto();
                    eorEmployeeCorporationDto.setFedId(eorEmployeeCorporationDto.getFedId().trim());
                    eorEmployeeService.validateEorEmployeeCorpData(eorEmployeeCorporationDto);
                } else {
                    throw new Exception(ApplicationConstants.EmptyCorpDetails);
                }
            }            /*
             * logger.info("Printing eorEmployeeDataDto obeject values"); ObjectMapper
             * objectMapper = new ObjectMapper();
             * objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
             * logger.info(objectMapper.writeValueAsString(eorEmployeeDataDto));
             */

            if (StringUtils.isBlank(eorEmployeeDataDto.getSource())) {
                throw new Exception("Source can not be null");
            }
            Integer employeeTypeId = EmployeeType.getEmployeeTypeId(eorEmployeeDataDto.getEmployeeType());
            if (!(CommonUtil.nullCheck(eorEmployeeDataDto.getEmployeeTypeId()) == CommonUtil.nullCheck(employeeTypeId))) {
                throw new Exception("'EmployeeType' is not matching");
            }
            if (eorEmployeeDataDto.getSource().equals("MYCNC")) {
                eorEmployeeDataDto.setPermanentAddressIsLatest(1);
                eorEmployeeDataDto.setMailingAddressIsLatest(0);
                eorEmployeeDataDto.setW4FederalIsLatest(0);
                eorEmployeeDataDto.setCurrentW4FederalIsLatest(0);
                eorEmployeeDataDto.setIsCompletedI9Received(0);
                eorEmployeeDataDto.getEorEmployeeCorporationDto().setDeleted(0);
                eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(1);
                eorEmployeeDataDto.setDeleted(0);
                eorEmployeeDataDto.setPayFrequency("W");
                eorEmployeeDataDto.setCitizenStatus("C");
                if (!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getIsLOIReceivedDate()))) {
                    Calendar cal = Calendar.getInstance();
                    cal.setTime(DateUtil.parseDate(eorEmployeeDataDto.getIsLOIReceivedDate()));
                    cal.add(Calendar.YEAR, 1);
                    if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getIsLOIExpiryDate()))) {
                        eorEmployeeDataDto.setIsLOIExpiryDate(new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime()));
                    }
                }
                LocalDateTime ldt = LocalDateTime.now();
                if (StringUtils.isBlank(eorEmployeeDataDto.getEorHireDate())) {
                    eorEmployeeDataDto.setEorHireDate(DateTimeFormatter.ofPattern("yyyy-MM-dd", Locale.ENGLISH).format(ldt));
                }
                if (eorEmployeeDataDto.getIsEmployeeNewRegistration() == null || eorEmployeeDataDto.getIsW9VerificationSuccess() == null || eorEmployeeDataDto.getIsEmployeeExistInETC() == null) {
                    throw new Exception("isEmployeeNewRegistration, isW9VerificationSuccess and isEmployeeExistInETC flags can not be null");
                }
                if (StringUtils.isBlank(eorEmployeeDataDto.getSsn())) {
                    throw new Exception("SSN can not be null");
                }
                List<Integer> eorIdList = new ArrayList<Integer>();
                if (eorEmployeeDataDto.getEorId() == null && eorEmployeeDataDto.getProjectId() != null && eorEmployeeDataDto.getProjectId() > 0) {
                    Integer eorId = eorEmployeeService.getEorId(eorEmployeeDataDto.getProjectId());
                    if (eorId != null) {
                        eorEmployeeDataDto.setEorId(eorId);
                        eorIdList.add(eorId);
                    } else {
                        throw new Exception("Project Id " + eorEmployeeDataDto.getProjectId() + " does not exist in capspay, with out that eor id can not be retrieved ");
                    }
                }

                if (eorEmployeeDataDto.getEorId() == null && !(StringUtils.isBlank(eorEmployeeDataDto.getSsn()))) {
                    eorIdList = eorEmployeeService.getEorIdBySsn(eorEmployeeDataDto.getSsn());
                }
                List<EorEmployeeSearchDto> eorEmployeeSsnDetails = null;
                List<EorEmployeeSearchDto> eorEmployeeDataDetails = new ArrayList<EorEmployeeSearchDto>();
                Integer isW2RecordExist = 0;
                Integer createW2Draft = 0;
                Integer inactivateExistCorp = 0;
                if (eorIdList.isEmpty()) {
                    eorEmployeeDataDto.setEorId(1);
                    eorIdList.add(eorEmployeeDataDto.getEorId());
                }
                Integer prevEorId = null;
                EorEmployeeDataDto prevEorEmployeeData = eorEmployeeDataDto;
                for (Integer list : eorIdList) {
                    if (prevEorId != null && eorEmployeeDataDto.getEorId() != list.intValue()) {
                        eorEmployeeDataDto.setEorEmployeeId(null);
                        BeanUtils.copyProperties(prevEorEmployeeData, eorEmployeeDataDto);
                    }
                    eorEmployeeDataDto.setEorId(list.intValue());
                    eorEmployeeDataDto.getEorEmployeeCorporationDto().setEorId(eorEmployeeDataDto.getEorId());
                    if (eorEmployeeDataDto.getEorId() != null && eorEmployeeDataDto.getEorId() != 0) {
                        eorEmployeeSsnDetails = eorEmployeeService.getEorEmployeeSearchByParams(eorEmployeeDataDto.getEorId(), "SSN", eorEmployeeDataDto.getSsn(), 1, 0, 100, "lastName", null, null);
                    }
                    Integer existingInactiveeorEmployeeId = null;
                    for (EorEmployeeSearchDto eorEmployeeDto : eorEmployeeSsnDetails) {
                        if (eorEmployeeDto != null && eorEmployeeDto.getSsn().equalsIgnoreCase(eorEmployeeDataDto.getSsn())) {
                            eorEmployeeDataDetails.add(eorEmployeeDto);
                            if (eorEmployeeDto.getEmployeeType().equalsIgnoreCase("W2") || eorEmployeeDto.getEmployeeType().equalsIgnoreCase("W2(D)")) {
                                isW2RecordExist = 1;
                                createW2Draft = 0;
                                eorEmployeeDataDto.setW2EmployeeId(eorEmployeeDto.getEorEmployeeId());
                                List<EorEmployeeDataDto> eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(eorEmployeeDataDto.getEorId(), eorEmployeeDto.getEorEmployeeId());
                                EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
                                eorEmployeeDataDto.setEorEmployeeMasterId(eorEmployeeData.getEorEmployeeMasterId());
                                // Setting Existing source without changing the source CPAY - 1575
                                eorEmployeeDataDto.setSource(eorEmployeeData.getSource());
                                eorEmployeeDataDto.getEorEmployeeCorporationDto().setDeleted(0);
                                eorEmployeeDataDto.setDeleted(0);
                                eorEmployeeDataDto.setUpdateCount(eorEmployeeData.getUpdateCount());
                            } else if (eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP") || eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP(I)") || eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP(P)")) {
                                //grab state corp id for existing employee
                                EorEmployeeCorporationDto eorCorporationDto = eorEmployeeDataDto.getEorEmployeeCorporationDto();
                                List<EorEmployeeCorporationDto> corporationDtoList = eorEmployeeService.getEorEmployeeCorporationById(eorEmployeeDto.getEorLoanOutCorpId());
                                EorEmployeeCorporationDto corporationDto = eorEmployeeService.fetchEorEmployeeCorpDataByFEIN(eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId());
                                if (eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP(I)") && (corporationDtoList.get(0).getFedId().equalsIgnoreCase(eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId()) && eorEmployeeDataDto.getIsW9VerificationSuccess() == 1)) {
                                    existingInactiveeorEmployeeId = eorEmployeeDto.getEorEmployeeId();
                                }
                                if ((eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP") || eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP(P)")) && ((!(corporationDtoList.get(0).getFedId().equalsIgnoreCase(eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId())) && eorEmployeeDataDto.getIsW9VerificationSuccess() == 1) || eorEmployeeDataDto.getIsW9VerificationSuccess() == 0)) {
                                    inactivateExistCorp = 1;
                                }
                                if (eorEmployeeDataDto.getIsW9VerificationSuccess() == 0 && isW2RecordExist == 0 && (eorEmployeeDataDto.getIsEmployeeNewRegistration() == 1 || eorEmployeeDataDto.getIsEmployeeExistInETC() == 1)) {
                                    createW2Draft = 1;
                                }
                                if (inactivateExistCorp == 1 && eorEmployeeDto.getEorLoanOutCorpId() != null) {
                                    // if existing corp has to be inactivated, call save or update here
                                    List<EorEmployeeDataDto> eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(eorEmployeeDataDto.getEorId(), eorEmployeeDto.getEorEmployeeId());
                                    EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
                                    eorEmployeeData.setUpdateUser(eorEmployeeDataDto.getUpdateUser());
                                    // Setting Existing source without changing the source CPAY - 1575
                                    eorEmployeeDataDto.setSource(eorEmployeeData.getSource());
                                    eorEmployeeData.setLoiUserId(eorEmployeeDataDto.getUpdateUser().toString());
                                    eorEmployeeData.setLastPayrollInputId(lastPayrollInputId);
                                    EorEmployeeDataDto inActiveEorEmployeeDataDto = new EorEmployeeDataDto();
//									eorEmployeeDataDto.setIsDirectDeposit(eorEmployeeData.getIsDirectDeposit());
                                    BeanUtils.copyProperties(eorEmployeeData, inActiveEorEmployeeDataDto);
                                    inActiveEorEmployeeDataDto.setDeleted(0);
                                    inActiveEorEmployeeDataDto.setEmployeeStatus("I");
                                    inActiveEorEmployeeDataDto.setIsW9Received(eorEmployeeDataDto.getIsW9Received());
                                    this.eorEmployeeService.saveOrUpdateEorEmployeeData(inActiveEorEmployeeDataDto);
                                    if (corporationDto == null) {
                                        eorEmployeeDataDto.setEorEmployeeCorporationDto(eorCorporationDto);
                                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(1);
                                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setUpdateCount(1);
                                        eorEmployeeDataDto.setEorEmployeeId(null);
                                    } else {
                                        eorEmployeeDataDto.setEorEmployeeCorporationDto(eorCorporationDto);
                                        verifyAndUpdateCorpStateDetails(eorEmployeeDataDto);
                                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(1);
                                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setUpdateCount(1);
                                        eorEmployeeDataDto.setEorEmployeeId(null);
                                    }

                                } else if (inactivateExistCorp == 0 && (eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP") || eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP(P)")) && eorEmployeeDto.getEorLoanOutCorpId() != null) {
                                    List<EorEmployeeDataDto> eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(eorEmployeeDataDto.getEorId(), eorEmployeeDto.getEorEmployeeId());
                                    EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
                                    eorEmployeeDataDto.setEorEmployeeId(eorEmployeeData.getEorEmployeeId());
                                    eorEmployeeDataDto.setEorEmployeeMasterId(eorEmployeeData.getEorEmployeeMasterId());
                                    eorEmployeeDataDto.setpEorEmployeeAddressId(eorEmployeeData.getpEorEmployeeAddressId());
                                    eorEmployeeDataDto.setEorEmployeeCorporationDto(eorCorporationDto);
                                    eorEmployeeDataDto.setIsDirectDeposit(eorEmployeeData.getIsDirectDeposit());
                                    verifyAndUpdateCorpStateDetails(eorEmployeeDataDto);
                                    eorEmployeeDataDto.setEorEmployeeCorporationId(corporationDtoList.get(0).getEorEmployeeCorporationId());
                                    eorEmployeeDataDto.getEorEmployeeCorporationDto().setEorEmployeeCorporationId(corporationDtoList.get(0).getEorEmployeeCorporationId());
                                    eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(1);
                                    eorEmployeeDataDto.getEorEmployeeCorporationDto().setUpdateCount(1);
                                    eorEmployeeDataDto.setUpdateCount(eorEmployeeData.getUpdateCount());
                                    eorEmployeeDataDto.setSource(eorEmployeeData.getSource());
                                    eorEmployeeDataDto.setLoiUserId(eorEmployeeDataDto.getUpdateUser().toString());
                                    eorEmployeeDataDto.setDeleted(0);
                                }

                            }
                        }
                        inactivateExistCorp = 0;
                    }

                    //save corp employee
                    if (eorEmployeeDataDto.getIsW9VerificationSuccess() == 1) {
                        SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd");

                        if (CommonUtil.nullCheck(eorEmployeeDataDto.getIsW9Received()) == 1 && ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getLastW9VerifiedDate()))) {
                            eorEmployeeDataDto.setLastW9VerifiedDate(format.format(new Date()));
                        } else if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getLastW9VerifiedDate()))) {
                            eorEmployeeDataDto.setLastW9VerifiedDate(null);
                        }
                        //eorEmployeeDataDto.setIsW9Received(1);
                        if (eorEmployeeDataDto.getIsLOIReceived() == null) {
                            eorEmployeeDataDto.setIsLOIReceived(1);
                            eorEmployeeDataDto.setIsLOIReceivedDate(format.format(new Date()));
                            Calendar cal = Calendar.getInstance();
                            cal.setTime(DateUtil.parseDate(eorEmployeeDataDto.getIsLOIReceivedDate()));
                            cal.add(Calendar.YEAR, 1);
                            eorEmployeeDataDto.setIsLOIExpiryDate(new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime()));
                            if (eorEmployeeDataDto.getLoiUserId() == null) {
                                eorEmployeeDataDto.setLoiUserId(eorEmployeeDataDto.getUpdateUser().toString());
                            }
                            eorEmployeeDataDto.setLoiUpdateDatetime(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date()).toString());
                        }
                        if (eorEmployeeDataDto.getIsLOIReceived() == 1 && ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getIsLOIReceivedDate()))) {
                            throw new Exception(ApplicationConstants.LOI_Recieved_NULL);
                        } else if (CommonUtil.nullCheck(eorEmployeeDataDto.getIsLOIReceived()) == 0) {
                            eorEmployeeDataDto.setIsLOIReceivedDate(null);
                            eorEmployeeDataDto.setIsLOIExpiryDate(null);
                        }

                        verifyAndUpdateCorpStateDetails(eorEmployeeDataDto);
                        if (existingInactiveeorEmployeeId != null) {
                            eorEmployeeDataDto.setEorEmployeeId(existingInactiveeorEmployeeId);
                            List<EorEmployeeDataDto> eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEorEmployeeId());
                            EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
                            eorEmployeeDataDto.setIsDirectDeposit(eorEmployeeData.getIsDirectDeposit());
                            eorEmployeeDataDto.setEorEmployeeMasterId(eorEmployeeData.getEorEmployeeMasterId());
                            eorEmployeeDataDto.setEorEmployeeCorporationId(eorEmployeeData.getEorEmployeeCorporationId());
                            eorEmployeeDataDto.setpEorEmployeeAddressId(eorEmployeeData.getpEorEmployeeAddressId());
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setEorEmployeeCorporationId(eorEmployeeData.getEorEmployeeCorporationId());
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(1);
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setUpdateCount(1);
                            eorEmployeeDataDto.setUpdateCount(eorEmployeeData.getUpdateCount());
                            eorEmployeeDataDto.setSource(eorEmployeeData.getSource());
                        }
                        eorEmployeeService.validateEorEmployeeData(eorEmployeeDataDto);
                        eorEmployeeDataDto = this.eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
                    }
                    if (createW2Draft == 1 || ((eorEmployeeDataDetails == null || eorEmployeeDataDetails.isEmpty()) && (eorEmployeeDataDto.getIsEmployeeNewRegistration() == 1 || eorEmployeeDataDto.getIsEmployeeExistInETC() == 1)
                            && eorEmployeeDataDto.getIsW9VerificationSuccess() == 0)) {
                        //save draft employee
                        eorEmployeeDataDto = encodeClass(EorEmployeeDataDto.class, eorEmployeeDataDto);
                        eorEmployeeDataDto.setEmployeeType("W2");
                        eorEmployeeDataDto.setEmployeeTypeId(1);
                        eorEmployeeDataDto.setEmployeeStatus("D");
                        eorEmployeeDataDto.setCitizenStatus("");
                        if (StringUtils.isBlank(eorEmployeeDataDto.getSsn())) {
                            throw new Exception("SSN cannot be empty");
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getFirstName()) || StringUtils.isBlank(eorEmployeeDataDto.getLastName())) {
                            throw new Exception("Last Name and First name cannot be empty");
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getBirthDate())) {
                            throw new Exception("DOB cannot be empty");
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getGender())) {
                            throw new Exception("Gender cannot be empty");
                        }
                        if (eorEmployeeDataDto.getAlternateEmployeeID() == null) {
                            eorEmployeeDataDto.setAlternateEmployeeID("");
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getNraExpiryDate())) {
                            eorEmployeeDataDto.setNraExpiryDate(null);
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getTermDate())) {
                            eorEmployeeDataDto.setTermDate(null);
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getEthnicity())) {
                            eorEmployeeDataDto.setEthnicity(null);
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getEmployeeStatus())) {
                            eorEmployeeDataDto.setEmployeeStatus(null);
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getCheckMemo())) {
                            eorEmployeeDataDto.setCheckMemo(null);
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getWarningMessage())) {
                            eorEmployeeDataDto.setWarningMessage(null);
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getMiddleInitial())) {
                            eorEmployeeDataDto.setMiddleInitial(null);
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getHomeDepartment())) {
                            eorEmployeeDataDto.setHomeDepartment(null);
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getHomeDivision())) {
                            eorEmployeeDataDto.setHomeDivision(null);
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getHomeVenue())) {
                            eorEmployeeDataDto.setHomeVenue(null);
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getEmail())) {
                            eorEmployeeDataDto.setEmail(null);
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getPhone1())) {
                            eorEmployeeDataDto.setPhone1(null);
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getPhone2())) {
                            eorEmployeeDataDto.setPhone2(null);
                        }
                        if (StringUtils.isBlank(eorEmployeeDataDto.getAlternateEmployeeID())) {
                            eorEmployeeDataDto.setAlternateEmployeeID(null);
                        }
                        if (eorEmployeeDataDto.getEorHireDate() == null || StringUtils.isBlank(eorEmployeeDataDto.getEorHireDate())) {
                            eorEmployeeDataDto.setEorHireDate("1900-01-01");
                        }
                        eorEmployeeDataDto.setIsCompletedI9Received(0);
                        eorEmployeeDataDto.setDeleted(0);
                        eorEmployeeDataDto.setEmployeeDeleted(0);
                        eorEmployeeDataDto.setIsSsnVerified(0);
                        eorEmployeeDataDto.setEorEmployeeId(null);
                        eorEmployeeDataDto.setEorEmployeeCorporationDto(null);
                        eorEmployeeDataDto.setEorEmployeeCorporationId(null);
                        eorEmployeeDataDto = this.eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
                        eorEmployeeDataDto.setW2EmployeeId(eorEmployeeDataDto.getEorEmployeeId());
                    }
                    prevEorId = eorEmployeeDataDto.getEorId();
                }
                if (StringUtils.isBlank(eorEmployeeDataDto.getMessage())) {
                    eorEmployeeDataDto.setMessage("Success");
                }
                payrollInput.setPayrollInputSent(new Gson().toJson(eorEmployeeDataDto));
                payrollInput.setIsProcessed(1);
                if(!isDataMigration){
                    payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDataDto.getUpdateUser());
                }
                return eorEmployeeDataDto;
            } else {
                if (eorEmployeeDataDto.getEorId() == null && eorEmployeeDataDto.getProjectId() != null && eorEmployeeDataDto.getProjectId() > 0) {
                    Integer eorId = eorEmployeeService.getEorId(eorEmployeeDataDto.getProjectId());
                    if (eorId != null) {
                        eorEmployeeDataDto.setEorId(eorId);
                    } else {
                        throw new Exception("Project Id " + eorEmployeeDataDto.getProjectId() + " does not exist in capspay, with out that eor id can not be retrieved ");
                    }
                }
                if (CommonUtil.nullCheck(eorEmployeeDataDto.getEorId()) == 0) {
                    throw new Exception(ApplicationConstants.Empty_EorId);
                } else if (CommonUtil.nullCheck(eorEmployeeDataDto.getEmployeeTypeId()) == 0) {
                    throw new Exception(ApplicationConstants.Empty_EmployeeTypeID);
                }
                Integer ssnCount = 0;
                ssnCount = this.eorEmployeeDao.isSSNValid(eorEmployeeDataDto.getSsn());
                //check whether new/existing EOR
                if (CommonUtil.nullCheck(ssnCount) != 0) {
                    EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
                    eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEmployeeTypeId());
                    if (eorEmpMappingDto != null) {

                        if ((CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeMasterId()) != 0 && CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeMasterId()) != 0)
                                && (!(CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeMasterId()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeMasterId()))))) {
                            throw new Exception(ApplicationConstants.EOR_MASTERID_NOTMATCHING);
                        }
                        if ((CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeId()) != 0 && CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId()) != 0)
                                && (!(CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeId()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId()))))) {
                            throw new Exception(ApplicationConstants.EOR_EMPLOYEEID_NOTMATCHING);
                        }
                        if (CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeMasterId()) == 0
                                //&&(CommonUtil.nullCheck(eorEmpMappingDto.getEorId()).equals( CommonUtil.nullCheck(eorEmployeeDataDto.getEorId())))
                                && (CommonUtil.nullCheck(eorEmpMappingDto.getSsn()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getSsn())))) {
                            eorEmployeeDataDto.setEorEmployeeMasterId(eorEmpMappingDto.getEorEmployeeMasterId());
                        }

                        /*eor employe id mapping*/
                        if (CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId()) == 0
                                && (CommonUtil.nullCheck(eorEmpMappingDto.getEorId()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEorId())))
                                && (CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeMasterId()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeMasterId())))
                                && (CommonUtil.nullCheck(eorEmpMappingDto.getEmployeeTypeId()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEmployeeTypeId())))) {
                            eorEmployeeDataDto.setEorEmployeeId(eorEmpMappingDto.getEorEmployeeId());
                        }
                        /* isActive & isDeleted */
                        if (eorEmployeeDataDto.getEorEmployeeCorporationDto() != null) {
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setDeleted(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getDeleted()));
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(eorEmployeeDataDto.getEorEmployeeCorporationDto().getIsActive() == null ? 1 : eorEmployeeDataDto.getEorEmployeeCorporationDto().getIsActive());
                            verifyAndUpdateCorpStateDetails(eorEmployeeDataDto);

                        }
                        eorEmployeeDataDto.setSource(eorEmpMappingDto.getSource());
                        /*addressId mapping*/
                        if (CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeId()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId()))) {
                            if (CommonUtil.nullCheck(eorEmployeeDataDto.getpEorEmployeeAddressId()) == 0) {
                                eorEmployeeDataDto.setpEorEmployeeAddressId(eorEmpMappingDto.getpEorEmployeeAddressId());
                            }
                            if (CommonUtil.nullCheck(eorEmployeeDataDto.getMailingEorEmployeeAddressId()) == 0) {
                                eorEmployeeDataDto.setMailingEorEmployeeAddressId(eorEmpMappingDto.getMailingEorEmployeeAddressId());
                            }

                            //for fedid
                            if (CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCurrentW4FederalId()) == 0) {
                                eorEmployeeDataDto.setEorEmployeeCurrentW4FederalId((eorEmpMappingDto.getEorEmployeeW4FederalId()));
                            }
                            //for emegency contact
                            if (eorEmployeeDataDto.getEorEmployeeEmergencyContactDto() != null) {
                                if (CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().getEorEmployeeEmergencyContactId()) == 0) {
                                    eorEmployeeDataDto.getEorEmployeeEmergencyContactDto().setEorEmployeeEmergencyContactId(eorEmpMappingDto.getEorEmployeeEmergencyContactId());
                                }
                            }
                        }
                    }

                } else {
                    /*for new employee*/
                    if (eorEmployeeDataDto.getEorEmployeeCorporationDto() != null) {
                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setDeleted(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getDeleted()));
                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(eorEmployeeDataDto.getEorEmployeeCorporationDto().getIsActive() == null ? 1 : eorEmployeeDataDto.getEorEmployeeCorporationDto().getIsActive());
                        verifyAndUpdateCorpStateDetails(eorEmployeeDataDto);
                    }
                }

            }
            eorEmployeeDataDto = encodeClass(EorEmployeeDataDto.class, eorEmployeeDataDto);
            eorEmployeeService.validateEorEmployeeData(eorEmployeeDataDto);

            if (eorEmployeeDataDto.getEorEmployeeCorporationDto() != null && eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId() != null && (eorEmployeeDataDto.getEorEmployeeCorporationId() == null || eorEmployeeDataDto.getEorEmployeeCorporationId() == 0)) {
                EorEmployeeCorporationDto corporationDto = eorEmployeeService.fetchEorEmployeeCorpDataByFEIN(eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId());
                if (corporationDto != null && corporationDto.getMessage() != null) {
                    throw new Exception(corporationDto.getMessage());
                }
            }
            if (eorEmployeeDataDto.getEorEmployeeMasterId() == null || eorEmployeeDataDto.getEorEmployeeMasterId() < 1) {
                eorEmployeeService.deleteEorEmployeeData(eorEmployeeDataDto.getEorEmployeeId(), eorEmployeeDataDto.getUpdateCount(), eorEmployeeDataDto.getUpdateUser());
            }
            if (eorEmployeeDataDto.getUpdateCount() == null) {
                eorEmployeeDataDto.setUpdateCount(0);
            }

            eorEmployeeDataDto = this.eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
            payrollInput.setPayrollInputSent(new Gson().toJson(eorEmployeeDataDto));
            payrollInput.setIsProcessed(1);
        } catch (Exception e) {
            //	payrollInput.setException(e.getLocalizedMessage());
            String errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + e.getMessage();
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInput.setIsErrored(1);
            if(!isDataMigration){
                payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDataDto.getUpdateUser());
            }
            //	commonDao.saveAPILog(methodName,"Exception", "Exception Message : "+e.getMessage()+" eorEmployeeDataDto User ID", eorEmployeeDataDto.getUpdateUser().toString());
            throw e;
        }
        if(!isDataMigration){
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDataDto.getUpdateUser());
        }
        return eorEmployeeDataDto;
    }

    private EorEmployeeCorporationDto verifyAndUpdateCorpStateDetails(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {

        EorEmployeeCorporationDto corporationDto = eorEmployeeService.fetchEorEmployeeCorpDataByFEIN(eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId());
        List<EorEmployeeCorporationStateDto> corporationStateDetails = new ArrayList<EorEmployeeCorporationStateDto>();
        Map<String, EorEmployeeCorporationStateDto> eorEmpCorpFinalList = new HashMap<String, EorEmployeeCorporationStateDto>();
        if (corporationDto != null && corporationDto.getMessage() != null) {
            throw new Exception(corporationDto.getMessage());
        } else if (corporationDto != null && StringUtils.isBlank(corporationDto.getMessage())) {
            List<EorEmployeeCorporationStateDto> eorEmployeeCorporationStateDtoList = corporationDto.getEorEmployeeCorporationStateDtoList();
            for (EorEmployeeCorporationStateDto EorEmpCorpdtls : eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
                int stateCount = 0;
                for (EorEmployeeCorporationStateDto EorEmpCorpDuplicatedtls : eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
                    if (EorEmpCorpdtls.getState().equalsIgnoreCase(EorEmpCorpDuplicatedtls.getState())) {
                        stateCount++;
                    }
                }
                if (stateCount > 1) {
                    throw new Exception(EorEmpCorpdtls.getState() + " : " + ApplicationConstants.CORPSTATEID_DUPLICATE);
                }
            }
            for (EorEmployeeCorporationStateDto EorEmpData : eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
                for (EorEmployeeCorporationStateDto EorEmpCorp : eorEmployeeCorporationStateDtoList) {
                    if (EorEmpData.getState().equals(EorEmpCorp.getState())) {
                        EorEmpData.setEorEmployeeCorporationStateId(EorEmpCorp.getEorEmployeeCorporationStateId());
                        EorEmpData.setDeleted(EorEmpData.getDeleted());
                        EorEmpData.setEorEmployeeCorporationId(EorEmpData.getEorEmployeeCorporationId());
                        EorEmpData.setState(EorEmpCorp.getState());
                        EorEmpData.setStateRegistrationId(EorEmpData.getStateRegistrationId());
                        EorEmpData.setStatus(EorEmpData.getStatus());
                        EorEmpData.setUpdateCount(EorEmpCorp.getUpdateCount());
                        EorEmpData.setUpdateUser(EorEmpData.getUpdateUser());
                        EorEmpData.setUpdateDatetime(EorEmpData.getUpdateDatetime());
                    }

                }
            }
            for (EorEmployeeCorporationStateDto existCorpStateDto : eorEmployeeCorporationStateDtoList) {
                eorEmpCorpFinalList.put(existCorpStateDto.getState(), existCorpStateDto);
            }
            for (EorEmployeeCorporationStateDto corporationStateDto : eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
                eorEmpCorpFinalList.put(corporationStateDto.getState(), corporationStateDto);
            }
            for (Map.Entry<String, EorEmployeeCorporationStateDto> entry : eorEmpCorpFinalList.entrySet()) {
                corporationStateDetails.add(entry.getValue());
            }
        } else {
            /*new state list details*/
            for (EorEmployeeCorporationStateDto EorEmpCorpdtls : eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
                int stateCount = 0;
                for (EorEmployeeCorporationStateDto EorEmpCorpDuplicatedtls : eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
                    if (EorEmpCorpdtls.getState().equalsIgnoreCase(EorEmpCorpDuplicatedtls.getState())) {
                        stateCount++;
                    }
                }
                if (stateCount > 1) {
                    throw new Exception(EorEmpCorpdtls.getState() + " : " + ApplicationConstants.CORPSTATEID_DUPLICATE);
                }
            }
            for (EorEmployeeCorporationStateDto corporationStateDto : eorEmployeeDataDto.getEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList()) {
                eorEmpCorpFinalList.put(corporationStateDto.getState(), corporationStateDto);
            }
            for (Map.Entry<String, EorEmployeeCorporationStateDto> entry : eorEmpCorpFinalList.entrySet()) {
                corporationStateDetails.add(entry.getValue());
            }
        }
        eorEmployeeDataDto.getEorEmployeeCorporationDto().setEorEmployeeCorporationStateDtoList(corporationStateDetails);
        return eorEmployeeDataDto.getEorEmployeeCorporationDto();

    }

    @RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeW4State", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    List<EorEmployeeW4StateParamDto> saveOrUpdateEorEmployeeW4State(@RequestBody List<EorEmployeeW4StateParamDto> eorEmployeeW4StateList) throws Exception {
        logger.info("FMSController -> saveOrUpdateEorEmployeeW4State");
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        PayrollInput payrollInput = new PayrollInput();
        ObjectMapper mapper = new ObjectMapper();
        Boolean isDataMigration = false;

        eorEmployeeW4StateList = encodeClassList(new TypeReference<List<EorEmployeeW4StateParamDto>>() {}, eorEmployeeW4StateList);

        payrollInput.setPayrollInput(mapper.writeValueAsString(eorEmployeeW4StateList));
        payrollInput.setPayrollInputSource(eorEmployeeW4StateList.get(0).getUpdateUser() + "");
        payrollInput.setPayrollInputType("EorEmployeeW4State");
        payrollInput.setIsErrored(0);
        payrollInput.setIsProcessed(0);
        try {
            isDataMigration = eorEmployeeW4StateList.stream().anyMatch(e -> e.getIsDataMigration());
            if(!isDataMigration){
                payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeW4StateList.get(0).getUpdateUser());
                Long lastPayrollInputId = payrollInput.getPayrollInputId();
                eorEmployeeW4StateList.forEach(lastPayrollInput -> lastPayrollInput.setLastPayrollInputId(lastPayrollInputId));
            }
            eorEmployeeW4StateList = this.eorEmployeeService.saveOrUpdateEorEmployeeW4State(eorEmployeeW4StateList);
            if (eorEmployeeW4StateList != null && !eorEmployeeW4StateList.isEmpty()) {
                boolean currentW4 = false;
                int eorEmployeeId = 0;
                String state = ApplicationConstants.EMPTY_STRING;
                for (EorEmployeeW4StateParamDto stateW4Dto : eorEmployeeW4StateList) {
                    if ((stateW4Dto.getInternalParamName() != null && stateW4Dto.getInternalParamName().equals("2020_W4"))) {
                        if ((stateW4Dto.getParamValue() != null && stateW4Dto.getParamValue().equals("true"))) {
                            currentW4 = true;
                        }
                        state = stateW4Dto.getState();
                        eorEmployeeId = stateW4Dto.getEorEmployeeId();
                        break;
                    }
                }
                if (eorEmployeeId > 0 && !state.isEmpty()) {
                    this.eorEmployeeService.deleteEorEmployeeCurrentStateW4InternalParams(eorEmployeeId, state, currentW4);
                }
            }
            payrollInput.setPayrollInputSent(new Gson().toJson(eorEmployeeW4StateList));
            payrollInput.setIsProcessed(1);
        } catch (Exception e) {
            //payrollInput.setException(e.getLocalizedMessage());
            String errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + e.getMessage();
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInput.setIsErrored(1);
            if(!isDataMigration){
                payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeW4StateList.get(0).getUpdateUser());
            }
            //commonDao.saveAPILog(methodName,"Exception", "Exception Message : "+e.getMessage()+" eorEmployeeDataDto User ID", eorEmployeeW4StateList.get(0).getUpdateUser()+"");
            throw e;
        }
        if(!isDataMigration){
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeW4StateList.get(0).getUpdateUser());
        }
        return eorEmployeeW4StateList;
    }

    @RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeDeduction", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    String saveOrUpdateEorEmployeeDeduction(@RequestBody EorEmployeeDeductionDto eorEmployeeDeductionDto) throws Exception {
        logger.info("FMSController -> saveOrUpdateEorEmployeeDeduction");
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        ObjectMapper mapper = new ObjectMapper();
        PayrollInput payrollInput = new PayrollInput();
        payrollInput.setPayrollInput(mapper.writeValueAsString(eorEmployeeDeductionDto));
        payrollInput.setPayrollInputSource(eorEmployeeDeductionDto.getUpdateUser() + "");
        payrollInput.setPayrollInputType("EorEmployeeDeduction");
        try {
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDeductionDto.getUpdateUser());
            String errorMessage = null;
            this.eorEmployeeService.validateEorEmployeeDeductions(eorEmployeeDeductionDto);
            eorEmployeeDeductionDto = encodeClass(EorEmployeeDeductionDto.class, eorEmployeeDeductionDto);
            if (eorEmployeeDeductionDto.getEorEmployeeDeductionId() == null || eorEmployeeDeductionDto.getEorEmployeeDeductionId() < 1) {
                eorEmployeeService.deleteEorEmployeeDeductionDataByEorEmployeeId(eorEmployeeDeductionDto.getEorEmployeeId(), eorEmployeeDeductionDto.getUpdateUser());
            }
            eorEmployeeDeductionDto.setIsFMSRequest(1);
            eorEmployeeDeductionDto.setLastPayrollInputId(payrollInput.getPayrollInputId());
            eorEmployeeDeductionDto = this.eorEmployeeService.saveOrUpdateEorEmployeeDeduction(eorEmployeeDeductionDto);
            payrollInput.setPayrollInputSent(new Gson().toJson(eorEmployeeDeductionDto));
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDeductionDto.getUpdateUser());
            errorMessage = "Deduction Information Updated Successfully!";
            return errorMessage;
        } catch (Exception e) {
            //	payrollInput.setException(e.getLocalizedMessage());
            String errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + e.getMessage();
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDeductionDto.getUpdateUser());
            //	commonDao.saveAPILog(methodName,"Exception", "Exception Message : "+e.getMessage()+" eorEmployeeDataDto User ID", eorEmployeeDeductionDto.getUpdateUser().toString());
            throw e;
        }
    }

    @RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeDD", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    String saveOrUpdateEorEmployeeDD(@RequestBody List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositDto) throws Exception {
        logger.info("ExternalController -> saveOrUpdateEorEmployeeDD");
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        PayrollInput payrollInput = new PayrollInput();
        ObjectMapper mapper = new ObjectMapper();
        Long lastPayrollInputId = null;
        String errorMessage = "";
        Boolean isDataMigration = false;

        eorEmployeeDirectDepositDto = encodeClassList(new TypeReference<List<EorEmployeeDirectDepositDto>>() {}, eorEmployeeDirectDepositDto);

        payrollInput.setPayrollInput(mapper.writeValueAsString(eorEmployeeDirectDepositDto));
        payrollInput.setPayrollInputSource(eorEmployeeDirectDepositDto.get(0).getUpdateUser() + "");
        payrollInput.setPayrollInputType("EorEmployeeDD");
        payrollInput.setIsErrored(0);
        payrollInput.setIsProcessed(0);
        try {
            isDataMigration = eorEmployeeDirectDepositDto.stream().anyMatch(e -> e.getIsDataMigration());
            if(!isDataMigration){
                payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDirectDepositDto.get(0).getUpdateUser());
                lastPayrollInputId = payrollInput.getPayrollInputId();
            }
            errorMessage = this.eorEmployeeService.validateEorEmployeeDirectDepositData(eorEmployeeDirectDepositDto);
            if (StringUtils.isEmpty(errorMessage)) {
                if (eorEmployeeDirectDepositDto.get(0).getEorEmployeePaymentId() == null || eorEmployeeDirectDepositDto.get(0).getEorEmployeePaymentId() < 1) {
                    eorEmployeeService.deleteEorEmployeeDirectDepositDataByEorEmployeeId(eorEmployeeDirectDepositDto.get(0).getEorEmployeeId(), eorEmployeeDirectDepositDto.get(0).getUpdateUser());
                }

                for (EorEmployeeDirectDepositDto ddFlagDto : eorEmployeeDirectDepositDto) {
                    if (ddFlagDto.getIsDirectDeposit() == 1) {
                        eorEmployeeDao.updatingIsDirectDepositFlag(ddFlagDto.getSsn(), ddFlagDto.getEmployeeTypeId(), lastPayrollInputId, ddFlagDto.getIsDirectDeposit(), null, ddFlagDto.getUpdateUser());
                        break;
                    }
                }
                Long finalLastPayrollInputId = lastPayrollInputId;
                eorEmployeeDirectDepositDto.forEach(lastPayrollInput -> lastPayrollInput.setLastPayrollInputId(finalLastPayrollInputId));
                eorEmployeeService.saveOrUpdateEorEmployeeDirectDeposit(eorEmployeeDirectDepositDto);
                payrollInput.setPayrollInputSent(new Gson().toJson(eorEmployeeDirectDepositDto));
                payrollInput.setIsProcessed(1);
                errorMessage = "Direct Deposit information updated successfully";
            }
        } catch (Exception e) {
            //payrollInput.setException(e.getLocalizedMessage());
            errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + e.getMessage();
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInput.setIsErrored(1);
            if(!isDataMigration) {
                payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDirectDepositDto.get(0).getUpdateUser());
            }
            //	commonDao.saveAPILog(methodName,"Exception", "Exception Message : "+e.getMessage()+" eorEmployeeDataDto User ID", eorEmployeeDirectDepositDto.get(0).getUpdateUser().toString());
            throw e;
        }
        if(!isDataMigration) {
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDirectDepositDto.get(0).getUpdateUser());
        }
        return escapeHtml(errorMessage);
    }

    @RequestMapping(value = "/fmsController/getEorEmployeeSearchByParams", method = RequestMethod.GET, headers = "Accept=application/json")
    public @ResponseBody
    ResponseList<List<EorEmployeeSearchDto>> getEorEmployeeSearchByParams(Integer eorId, String searchType, String searchBy, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, Integer clientId) throws Exception {
        logger.info("FMS Controller -> getEorEmployeeSearchByParams");
        Integer totalRecords = 0;
        try {
            searchType = escapeHtml(searchType);
            searchBy = escapeHtml(searchBy);
            searchBy = escapeSQL(searchBy);
            sortDirection = escapeHtml(sortDirection);
            sortColumn = escapeHtml(sortColumn);
            List<EorEmployeeSearchDto> employeeSearchList = new ArrayList<EorEmployeeSearchDto>();
            EorEmployeeSearchDto eorEmployeeSearchDto = new EorEmployeeSearchDto();
            employeeSearchList = eorEmployeeService.getEorEmployeeSearchByParams(eorId, searchType, searchBy, page, startIndex, pageSize, sortColumn, sortDirection, clientId);
            eorEmployeeSearchDto = employeeSearchList.get(employeeSearchList.size() - 1);
            employeeSearchList.remove(employeeSearchList.size() - 1);
            totalRecords = eorEmployeeSearchDto.getTotalCount();
            ResponseList<List<EorEmployeeSearchDto>> responseEorEmployeeList = new ResponseList<List<EorEmployeeSearchDto>>(employeeSearchList, totalRecords, null);
            return responseEorEmployeeList;
        } catch (Exception e) {
            logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
            return new ResponseList<List<EorEmployeeSearchDto>>(null, 0, null);
        }
    }

    @RequestMapping(value = "/fmsController/saveOrUpdateEorEmployeeMinorTrustFund", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    EorEmployeeMinorTrustFundDto saveOrUpdateEorEmployeeMinorTrustFund(@RequestBody EorEmployeeMinorTrustFundDto eorEmployeeMinorTrustFundDto)
            throws Exception {
        logger.info("FMS Controller -> saveOrUpdateEorEmployeeMinorTrustFund"+CommonUtil.nullCheck(eorEmployeeMinorTrustFundDto.getUpdateUser()));
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        PayrollInput payrollInput = new PayrollInput();
        ObjectMapper mapper = new ObjectMapper();
        payrollInput.setPayrollInput(mapper.writeValueAsString(eorEmployeeMinorTrustFundDto));
        payrollInput.setPayrollInputSource(eorEmployeeMinorTrustFundDto.getUpdateUser() + "");
        payrollInput.setPayrollInputType("EorEmployeeMinorTrustFund");
        try {
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeMinorTrustFundDto.getUpdateUser());
            eorEmployeeMinorTrustFundDto = encodeClass(EorEmployeeMinorTrustFundDto.class, eorEmployeeMinorTrustFundDto);
            eorEmployeeService.validateEorEmployeeMinorTrustFund(eorEmployeeMinorTrustFundDto);
            if (eorEmployeeMinorTrustFundDto.getEorEmployeeMinorTrustFundId() == null || eorEmployeeMinorTrustFundDto.getEorEmployeeMinorTrustFundId() < 1) {
                eorEmployeeService.deleteEorEmployeeMTFDataByEorEmployeeId(eorEmployeeMinorTrustFundDto.getEorEmployeeId(), eorEmployeeMinorTrustFundDto.getUpdateUser());
            }
            eorEmployeeMinorTrustFundDto.setIsFMSRequest(1);
            eorEmployeeMinorTrustFundDto.setLastPayrollInputId(payrollInput.getPayrollInputId());
            eorEmployeeMinorTrustFundDto = this.eorEmployeeService.saveOrUpdateEorEmployeeMinorTrustFund(eorEmployeeMinorTrustFundDto);
            payrollInput.setPayrollInputSent(new Gson().toJson(eorEmployeeMinorTrustFundDto));
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeMinorTrustFundDto.getUpdateUser());
            return eorEmployeeMinorTrustFundDto;
        } catch (Exception e) {
            //	payrollInput.setException(e.getLocalizedMessage());
            String errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + e.getMessage();
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeMinorTrustFundDto.getUpdateUser());
            //	commonDao.saveAPILog(methodName,"Exception", "Exception Message : "+e.getMessage()+" eorEmployeeDataDto User ID", eorEmployeeMinorTrustFundDto.getUpdateUser().toString());
            throw e;
        }
    }

    @RequestMapping(value = "/fmsController/getW4StateParamsList", method = RequestMethod.GET, headers = "Accept=application/json")
    @ResponseBody
    public List<FMSW4StateParamDto> getW4StateParamsList(String state, String effectiveDate, Integer eorEmployeeId, Integer userId) throws Exception {
        logger.info("FMS Controller -> getW4StateParamsList"+userId+""+eorEmployeeId);
        try {
            state = escapeHtml(state);
            effectiveDate = escapeHtml(effectiveDate);
            List<FMSW4StateParamDto> stateW4ParamList = eorEmployeeService.getFmsW4StateParamsList(state, effectiveDate, eorEmployeeId, userId);
            return stateW4ParamList;
        } catch (Exception e) {
            throw e;
        }
    }


    @RequestMapping(value = "/fmsController/processAutomationTimecards", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public Integer processAutomationPayload(@RequestBody AutomationInput inputJson) {

        logger.debug("Porcess start for TC creation");
        logger.info("fmsController -> processIpcpPayload");
        AutomationInput input = null;
        ObjectMapper mapper = new ObjectMapper();
        Long payrollInputId = 0L;

        try {
            input = encodeClass(AutomationInput.class, inputJson);
            //System.out.println(inputJson.getPayrollInputStr());
            //System.out.println(inputJson.getPayrollInputStr().length());
            //mapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
            PayrollInputDto payrollInput = mapper.readValue(input.getPayrollInputStr(), PayrollInputDto.class);

            switch (inputJson.getPayrollInputType()) {
                case 1:
                    //Create Timecard
                    payrollInputId = automationTimecardService.saveAutomationPayload(input, 0, null);

                    break;

                case 2:
                    //Review Timecard
                    payrollInputId = automationTimecardService.updateReviewedPayload(input);

                    break;
                default:
                    break;
            }
        } catch (Exception e) {
            if(input!=null && input.getPayrollInputType()!=null) {
                if (input.getPayrollInputType().equals(1)) {
                    automationTimecardService.createDefaultBatch(input, payrollInputId);
                }
            }
            logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
        } finally {
            return payrollInputId > 0 ? 1 : 0;
        }
    }

    @RequestMapping(value = "/fmsController/updateAutomationTimecards", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public Integer updateAutomationTimecards(@RequestBody AutomationInput inputJson) {
        logger.debug("fmsController -> updateAutomationTimecards");
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        AutomationInput input = null;
        ObjectMapper mapper = new ObjectMapper();
        Long payrollInputId = 0L;

        try {
            input = encodeClass(AutomationInput.class, inputJson);
            logger.info(inputJson.getPayrollInputStr());
            logger.info(inputJson.getPayrollInputStr().length() + "");
            payrollInputId = automationTimecardService.updateReviewedPayload(input);

        } catch (Exception e) {
            logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
            commonDao.saveAPILog(methodName,"processReviewTimecards", "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + ExceptionUtils.getStackTrace(e), CommonUtil.nullCheck(input.getIpcpUser()).toString());
        } finally {
            return payrollInputId > 0 ? 1 : 0;
        }
    }

    @RequestMapping(value = "/fmsController/uploadFileScanStatus", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    String uploadFileScanStatus(@RequestBody UploadFileDetailsDto uploadFileDetailsDto) throws Exception {
        logger.info("InvoiceController -> uploadFileScanStatus"+uploadFileDetailsDto.getUpdatedBy());
        PayrollInput payrollInput = new PayrollInput();
        ObjectMapper mapper = new ObjectMapper();
        payrollInput.setPayrollInput(mapper.writeValueAsString(uploadFileDetailsDto));
        payrollInput.setPayrollInputSource(uploadFileDetailsDto.getUpdatedBy()+"");
        payrollInput.setPayrollInputType("uploadFileScanStatus");
        try {
            uploadAPIService.updateUploadFileScanStaus(uploadFileDetailsDto);
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, uploadFileDetailsDto.getUpdatedBy());
        } catch (Exception e) {
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, uploadFileDetailsDto.getUpdatedBy());
            throw e;
        }
        return "Success";
    }


    @RequestMapping(value = "/fmsController/updateBatchStatus", method = RequestMethod.POST, headers = "Accept=application/json;charset=UTF-8")
    public @ResponseBody String updateBatchStatus(@RequestBody UpdateBatchDto updateBatchDto) throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        Long batchId = updateBatchDto.getBatchId();
        String batchStatus = updateBatchDto.getBatchStatus();
        String userId = updateBatchDto.getUserId();
        String rtnStatus = ApplicationConstants.EMPTY_STRING;
        Integer clientId = 0;
        String source = CommonUtil.nullCheck(updateBatchDto.getSource()).isEmpty() ? ApplicationConstants.EMPTY_STRING : updateBatchDto.getSource();
        PayrollInput payrollInputData = new PayrollInput();
        ObjectMapper mapper = new ObjectMapper();

        payrollInputData.setPayrollInput(mapper.writeValueAsString(updateBatchDto));
        payrollInputData.setPayrollInputSource(source);
        payrollInputData.setPayrollInputType("updateBatchStatus");
        payrollInputData.setIsErrored(0);
        payrollInputData.setIsProcessed(0);
        payrollInputData = payrollInputDao.saveOrUpdatePayrollInput(payrollInputData, Integer.parseInt(userId.trim()));
        String errorMessage = "";

        try {
            if (batchId != null && (batchStatus != null && !batchStatus.isEmpty()) && (userId != null && !userId.isEmpty())) {
                Boolean isExisting = false;
                BatchStatus[] ingStatus = BatchStatus.values();
                for (BatchStatus ibs : ingStatus) {
                    if (ibs.getStatus().equalsIgnoreCase(batchStatus)) isExisting = true;

                }
                Integer batchCount = timecardService.validateBatch(batchId);

                batchCount = CommonUtil.nullCheck(batchCount);

                if (batchCount == 0) {
                    return ApplicationConstants.BatchING_Not_Exist;
                }
                if (isExisting) {
                    try {
                        String currentBatchStatus = batchService.getBatchStatusByBatchId(batchId);
                        String errMsg = null;
                        if(!currentBatchStatus.isEmpty() && (currentBatchStatus.equalsIgnoreCase("Submitted-ING") || currentBatchStatus.equalsIgnoreCase("In Progress-ING") || currentBatchStatus.equalsIgnoreCase("Completed-ING"))) {
                            String status = batchStatus.equalsIgnoreCase("Completed-ING") ? FileStatusEnum.Completed.getStatus() : FileStatusEnum.In_Progress.getStatus();
                            if (currentBatchStatus.equalsIgnoreCase("In Progress-ING") && batchStatus.equalsIgnoreCase("Completed-ING")) {
                                // DD Data
                                List<PayrollInputDataDto> employeeFormDDData = batchDao.getDDPayrollInputDataByBatchId(batchId);
                                // Create Request Data
                                List<PayrollInputDataDto> i9EmployeeCreateData = batchDao.getI9DataForCreateRequest(batchId);
                                List<PayrollInputDataDto> w4EmployeeCreateData = batchDao.getW4DataForCreateRequest(batchId);
                                List<PayrollInputDataDto> w9EmployeeCreateData = batchDao.getW9DataForCreateRequest(batchId);
                                // Update Request Data
                                List<PayrollInputDataDto> i9EmployeeUpdateData = batchDao.getI9DataForUpdateRequest(batchId);
                                List<PayrollInputDataDto> w4EmployeeUpdateData = batchDao.getW4DataForUpdateRequest(batchId);
                                List<PayrollInputDataDto> w9EmployeeUpdateData = batchDao.getW9DataForUpdateRequest(batchId);

                                Set<String> ssnList = new HashSet<String>();
                                Set<String> w9SSNList = new HashSet<String>();
                                Set<String> i9CreatedList = new HashSet<String>();
                                // W9 Create and I9 Create
                                if (!w9EmployeeCreateData.isEmpty() && !i9EmployeeCreateData.isEmpty()) {
                                    for (PayrollInputDataDto i9CreateFormList : i9EmployeeCreateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        I9FormDto i9FormData = new I9FormDto();
                                        PayrollInput payrollInputI9 = new PayrollInput();
                                        onBoardingEmployeeDataDto = mapper.readValue(i9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        payrollInputI9 = commonDao.getEntityById(PayrollInput.class, i9CreateFormList.getPayrollInputId());
                                        i9FormData = onBoardingEmployeeDataDto.getI9FormDto();
                                        if (i9FormData.getSsn().length() == 9) {
                                            for (PayrollInputDataDto w9CreateFormList : w9EmployeeCreateData) {
                                                EmployeeFormDataDto onBoardingEmployeeDataDto1 = null;
                                                PayrollInput payrollInputW9 = new PayrollInput();
                                                PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
                                                W9FormDto w9FormData = new W9FormDto();
                                                payrollInputW9 = commonDao.getEntityById(PayrollInput.class, w9CreateFormList.getPayrollInputId());
                                                onBoardingEmployeeDataDto1 = mapper.readValue(w9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                                w9FormData = onBoardingEmployeeDataDto1.getW9FormDto();
                                                packageTrackingDetailsDto = onBoardingEmployeeDataDto1.getPackageTrackingDetailsDto();
                                                Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys(), batchId);
                                                String ssnI9Length = CommonUtil.nullCheck(i9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(i9FormData.getSsn()) : i9FormData.getSsn().substring(5, 9);
                                                if (CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9) {
                                                    if (ssnI9Length.equalsIgnoreCase(w9FormData.getSsn()) && CommonUtil.nullCheck(i9FormData.getFirstName()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getFirstName())) && CommonUtil.nullCheck(i9FormData.getLastName()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getLastName()))) {
                                                        w9FormData.setSsn(i9FormData.getSsn());
                                                    }
                                                }
                                                if (i9FormData.getSsn().equals(w9FormData.getSsn())) {
                                                    ssnList.add(i9FormData.getSsn());
                                                    w9SSNList.add(i9FormData.getSsn().substring(5, 9));
                                                    String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
                                                    if (w9SSNCheck.isEmpty()) {
                                                        if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
                                                            batchDao.saveFileReviewLog(fileInputId, "W9 Create Comments :" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                        }
                                                        if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0 && !CommonUtil.nullCheck(w9FormData.getCorpTypeCombined()).equals(ApplicationConstants.EMPTY_STRING)) {
                                                            this.createW9Employee(w9FormData, onBoardingEmployeeDataDto, fileInputId, batchId, payrollInputW9, payrollInputI9);
                                                        } else {
                                                            // Update in TC Review Log
                                                            batchDao.saveFileReviewLog(fileInputId, "W9 Create Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                        }
                                                    } else {
                                                        String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
                                                        batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                    }
                                                }
                                            }
                                        }
                                    }
                                    // Checking CORP mismatch employee
                                    for (PayrollInputDataDto w9CreateFormList : w9EmployeeCreateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto1 = null;
                                        PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
                                        W9FormDto w9FormData = new W9FormDto();
                                        onBoardingEmployeeDataDto1 = mapper.readValue(w9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        w9FormData = onBoardingEmployeeDataDto1.getW9FormDto();
                                        packageTrackingDetailsDto = onBoardingEmployeeDataDto1.getPackageTrackingDetailsDto();
                                        Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys(), batchId);
                                        String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
                                        if (!w9SSNList.contains(ssnW9Length)) {
                                            if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
                                                batchDao.saveFileReviewLog(fileInputId, "W9 Create Comments :" + w9FormData.getComments() + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                            }
                                            batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation : SSN is mismatch" + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                        }
                                    }
                                    // Creating I9 Employee
                                    for (PayrollInputDataDto i9CreateFormList : i9EmployeeCreateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        I9FormDto i9FormData = new I9FormDto();
                                        PayrollInput payrollInput = new PayrollInput();
                                        onBoardingEmployeeDataDto = mapper.readValue(i9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        payrollInput = commonDao.getEntityById(PayrollInput.class, i9CreateFormList.getPayrollInputId());
                                        i9FormData = onBoardingEmployeeDataDto.getI9FormDto();
                                        if (!ssnList.contains(i9FormData.getSsn())) {
                                            i9CreatedList.add(i9FormData.getSsn());
                                            this.createEmployee(onBoardingEmployeeDataDto, payrollInput, ApplicationConstants.EMPTY_STRING);
                                        }
                                    }
                                }
                                // W9 Create and I9 Update
                                if (!w9EmployeeCreateData.isEmpty() && !i9EmployeeUpdateData.isEmpty()) {
                                    Set<String> w9CreateUpdateList = new HashSet<String>();
                                    for (PayrollInputDataDto i9UpdateFormList : i9EmployeeUpdateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        I9FormDto i9FormData = new I9FormDto();
                                        PayrollInput payrollInputI9 = new PayrollInput();
                                        onBoardingEmployeeDataDto = mapper.readValue(i9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        payrollInputI9 = commonDao.getEntityById(PayrollInput.class, i9UpdateFormList.getPayrollInputId());
                                        i9FormData = onBoardingEmployeeDataDto.getI9FormDto();
                                        if (i9FormData.getSsn().length() == 9) {
                                            for (PayrollInputDataDto w9CreateFormList : w9EmployeeCreateData) {
                                                EmployeeFormDataDto onBoardingEmployeeDataDto1 = null;
                                                PayrollInput payrollInputW9 = new PayrollInput();
                                                PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
                                                W9FormDto w9FormData = new W9FormDto();
                                                payrollInputW9 = commonDao.getEntityById(PayrollInput.class, w9CreateFormList.getPayrollInputId());
                                                onBoardingEmployeeDataDto1 = mapper.readValue(w9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                                w9FormData = onBoardingEmployeeDataDto1.getW9FormDto();
                                                packageTrackingDetailsDto = onBoardingEmployeeDataDto1.getPackageTrackingDetailsDto();
                                                Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys(), batchId);
                                                String ssnI9Length = CommonUtil.nullCheck(i9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(i9FormData.getSsn()) : i9FormData.getSsn().substring(5, 9);
                                                if (CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9) {
                                                    if (ssnI9Length.equalsIgnoreCase(w9FormData.getSsn()) && CommonUtil.nullCheck(i9FormData.getFirstName()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getFirstName())) && CommonUtil.nullCheck(i9FormData.getLastName()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getLastName()))) {
                                                        w9FormData.setSsn(i9FormData.getSsn());
                                                    }
                                                }
                                                if (i9FormData.getSsn().equals(w9FormData.getSsn())) {
                                                    w9CreateUpdateList.add(i9FormData.getSsn());
                                                    String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
                                                    if (w9SSNCheck.isEmpty()) {
                                                        if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
                                                            batchDao.saveFileReviewLog(fileInputId, "W9 Create Comments :" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                        }
                                                        if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0 && !CommonUtil.nullCheck(w9FormData.getCorpTypeCombined()).equals(ApplicationConstants.EMPTY_STRING)) {
                                                            this.createW9Employee(w9FormData, onBoardingEmployeeDataDto, fileInputId, batchId, payrollInputW9, payrollInputI9);
                                                        } else {
                                                            // Update in TC Review Log
                                                            batchDao.saveFileReviewLog(fileInputId, "W9 Create Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                        }
                                                    } else {
                                                        String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
                                                        batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                    }
                                                }
                                            }
                                        }
                                    }
                                    for (PayrollInputDataDto i9UpdateFormList : i9EmployeeUpdateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        PayrollInput payrollInputI9 = new PayrollInput();
                                        I9FormDto i9FormData = new I9FormDto();
                                        onBoardingEmployeeDataDto = mapper.readValue(i9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        payrollInputI9 = commonDao.getEntityById(PayrollInput.class, i9UpdateFormList.getPayrollInputId());
                                        i9FormData = onBoardingEmployeeDataDto.getI9FormDto();
                                        if (!w9CreateUpdateList.contains(i9FormData.getSsn())) {
                                            this.updateEmployee(onBoardingEmployeeDataDto, payrollInputI9);
                                        }
                                    }
                                }
                                // Only W9 Create
                                if (!w9EmployeeCreateData.isEmpty() && i9EmployeeCreateData.isEmpty() && i9EmployeeUpdateData.isEmpty()) {
                                    for (PayrollInputDataDto w9FormList : w9EmployeeCreateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
                                        W9FormDto w9FormData = new W9FormDto();
                                        onBoardingEmployeeDataDto = mapper.readValue(w9FormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        w9FormData = onBoardingEmployeeDataDto.getW9FormDto();
                                        packageTrackingDetailsDto = onBoardingEmployeeDataDto.getPackageTrackingDetailsDto();
                                        Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys(), batchId);
                                        String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
                                        if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
                                            batchDao.saveFileReviewLog(fileInputId, "W9 Create Comments :" + w9FormData.getComments() + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                        } else {
                                            batchDao.saveFileReviewLog(fileInputId, "W9 Create Comments : Corp creation is skipped due to no I9 information provided" + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                        }
                                    }
                                }
                                // W9 Update and I9 Create
                                if (!w9EmployeeUpdateData.isEmpty() && !i9EmployeeCreateData.isEmpty()) {
                                    Set<String> w9UpdateSSNList = new HashSet<String>();
                                    for (PayrollInputDataDto i9CreateFormList : i9EmployeeCreateData) {
                                        EmployeeFormDataDto onBoardingI9EmployeeDataDto = null;
                                        I9FormDto i9FormData = new I9FormDto();
                                        onBoardingI9EmployeeDataDto = mapper.readValue(i9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        i9FormData = onBoardingI9EmployeeDataDto.getI9FormDto();
                                        for (PayrollInputDataDto w9UpdateFormList : w9EmployeeUpdateData) {
                                            EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                            PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
                                            W9FormDto w9FormData = new W9FormDto();
                                            PayrollInput w9PayrollInput = new PayrollInput();
                                            onBoardingEmployeeDataDto = mapper.readValue(w9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                            w9PayrollInput = commonDao.getEntityById(PayrollInput.class, w9UpdateFormList.getPayrollInputId());
                                            w9FormData = onBoardingEmployeeDataDto.getW9FormDto();
                                            packageTrackingDetailsDto = onBoardingEmployeeDataDto.getPackageTrackingDetailsDto();
                                            Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys(), batchId);
                                            if (w9FormData.getSsn().equals(i9FormData.getSsn())) {
                                                w9UpdateSSNList.add(w9FormData.getSsn());
                                                String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
                                                if (w9SSNCheck.isEmpty()) {
                                                    if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
                                                        batchDao.saveFileReviewLog(fileInputId, "W9 Update Comments:" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                    }
                                                    if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0) {
                                                        this.updateW9Employee(w9FormData, fileInputId, batchId, w9PayrollInput, i9FormData);
                                                    } else {
                                                        batchDao.saveFileReviewLog(fileInputId, "W9 Update Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                    }
                                                } else {
                                                    String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
                                                    batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                }
                                            }
                                        }
                                    }
                                    // Only I9 Create
                                    for (PayrollInputDataDto i9CreateFormList : i9EmployeeCreateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        I9FormDto i9FormData = new I9FormDto();
                                        PayrollInput payrollInput = new PayrollInput();
                                        onBoardingEmployeeDataDto = mapper.readValue(i9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        payrollInput = commonDao.getEntityById(PayrollInput.class, i9CreateFormList.getPayrollInputId());
                                        i9FormData = onBoardingEmployeeDataDto.getI9FormDto();
                                        if (!ssnList.isEmpty()) {
                                            if (!ssnList.contains(i9FormData.getSsn())) {
                                                if (w9UpdateSSNList.isEmpty()) {
                                                    i9CreatedList.add(i9FormData.getSsn());
                                                    this.createEmployee(onBoardingEmployeeDataDto, payrollInput, ApplicationConstants.EMPTY_STRING);
                                                } else {
                                                    if (!w9UpdateSSNList.contains(i9FormData.getSsn())) {
                                                        i9CreatedList.add(i9FormData.getSsn());
                                                        this.createEmployee(onBoardingEmployeeDataDto, payrollInput, ApplicationConstants.EMPTY_STRING);
                                                    }
                                                }
                                            }
                                        } else {
                                            if (w9UpdateSSNList.isEmpty()) {
                                                i9CreatedList.add(i9FormData.getSsn());
                                                this.createEmployee(onBoardingEmployeeDataDto, payrollInput, ApplicationConstants.EMPTY_STRING);
                                            } else {
                                                if (!w9UpdateSSNList.contains(i9FormData.getSsn())) {
                                                    i9CreatedList.add(i9FormData.getSsn());
                                                    this.createEmployee(onBoardingEmployeeDataDto, payrollInput, ApplicationConstants.EMPTY_STRING);
                                                }
                                            }
                                        }
                                    }
                                    // Only W9 Update
                                    for (PayrollInputDataDto w9UpdateFormList : w9EmployeeUpdateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
                                        W9FormDto w9FormData = new W9FormDto();
                                        PayrollInput w9PayrollInput = new PayrollInput();
                                        onBoardingEmployeeDataDto = mapper.readValue(w9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        w9PayrollInput = commonDao.getEntityById(PayrollInput.class, w9UpdateFormList.getPayrollInputId());
                                        w9FormData = onBoardingEmployeeDataDto.getW9FormDto();
                                        packageTrackingDetailsDto = onBoardingEmployeeDataDto.getPackageTrackingDetailsDto();
                                        Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys(), batchId);
                                        if (w9UpdateSSNList.isEmpty()) {
                                            String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
                                            if (w9SSNCheck.isEmpty()) {
                                                if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
                                                    batchDao.saveFileReviewLog(fileInputId, "W9 Update Comments:" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                }
                                                if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0) {
                                                    this.updateW9Employee(w9FormData, fileInputId, batchId, w9PayrollInput, null);
                                                } else {
                                                    batchDao.saveFileReviewLog(fileInputId, "W9 Update Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                }
                                            } else {
                                                String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
                                                batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                            }
                                        } else {
                                            if (!w9UpdateSSNList.contains(w9FormData.getSsn())) {
                                                String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
                                                if (w9SSNCheck.isEmpty()) {
                                                    if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
                                                        batchDao.saveFileReviewLog(fileInputId, "W9 Update Comments:" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                    }
                                                    if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0) {
                                                        this.updateW9Employee(w9FormData, fileInputId, batchId, w9PayrollInput, null);
                                                    } else {
                                                        batchDao.saveFileReviewLog(fileInputId, "W9 Update Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                    }
                                                } else {
                                                    String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
                                                    batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                }
                                            }
                                        }
                                    }
                                }
                                // W9 Update and I9 Update
                                if (!w9EmployeeUpdateData.isEmpty() && !i9EmployeeUpdateData.isEmpty()) {
                                    Set<String> w9UpdateEmployeeList = new HashSet<String>();
                                    for (PayrollInputDataDto i9UpdateFormList : i9EmployeeUpdateData) {
                                        EmployeeFormDataDto onBoardingI9EmployeeDataDto = null;
                                        I9FormDto i9UpdateFormData = new I9FormDto();
                                        onBoardingI9EmployeeDataDto = mapper.readValue(i9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        i9UpdateFormData = onBoardingI9EmployeeDataDto.getI9FormDto();
                                        for (PayrollInputDataDto w9UpdateFormList : w9EmployeeUpdateData) {
                                            EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                            PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
                                            W9FormDto w9UpdateFormData = new W9FormDto();
                                            PayrollInput w9PayrollInput = new PayrollInput();
                                            onBoardingEmployeeDataDto = mapper.readValue(w9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                            w9PayrollInput = commonDao.getEntityById(PayrollInput.class, w9UpdateFormList.getPayrollInputId());
                                            w9UpdateFormData = onBoardingEmployeeDataDto.getW9FormDto();
                                            packageTrackingDetailsDto = onBoardingEmployeeDataDto.getPackageTrackingDetailsDto();
                                            Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys(), batchId);
                                            if (w9UpdateFormData.getSsn().equals(i9UpdateFormData.getSsn())) {
                                                w9UpdateEmployeeList.add(w9UpdateFormData.getSsn());
                                                String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9UpdateFormData.getSsn());
                                                if (w9SSNCheck.isEmpty()) {
                                                    if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9UpdateFormData.getComments()))) {
                                                        batchDao.saveFileReviewLog(fileInputId, "W9 Update Comments:" + w9UpdateFormData.getComments() + " | " + "SSN : " + w9UpdateFormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9UpdateFormData.getLastName() + " | " + "FirstName : " + w9UpdateFormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9UpdateFormData.getUpdateUser());
                                                    }
                                                    if (CommonUtil.nullCheck(w9UpdateFormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9UpdateFormData.getIsReviewRequired()) == 0) {
                                                        this.updateW9Employee(w9UpdateFormData, fileInputId, batchId, w9PayrollInput, i9UpdateFormData);
                                                    } else {
                                                        batchDao.saveFileReviewLog(fileInputId, "W9 Update Skipped:" + " | " + "SSN : " + w9UpdateFormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9UpdateFormData.getLastName() + " | " + "FirstName : " + w9UpdateFormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9UpdateFormData.getUpdateUser());
                                                    }
                                                } else {
                                                    String ssnW9Length = CommonUtil.nullCheck(w9UpdateFormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9UpdateFormData.getSsn()) : w9UpdateFormData.getSsn().substring(5, 9);
                                                    batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9UpdateFormData.getLastName() + " | " + "FirstName : " + w9UpdateFormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9UpdateFormData.getUpdateUser());
                                                }
                                            }
                                        }
                                    }
                                    // Only I9 Update
                                    for (PayrollInputDataDto i9UpdateFormList : i9EmployeeUpdateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        PayrollInput payrollInputI9 = new PayrollInput();
                                        I9FormDto i9FormData = new I9FormDto();
                                        onBoardingEmployeeDataDto = mapper.readValue(i9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        payrollInputI9 = commonDao.getEntityById(PayrollInput.class, i9UpdateFormList.getPayrollInputId());
                                        i9FormData = onBoardingEmployeeDataDto.getI9FormDto();
                                        this.updateEmployee(onBoardingEmployeeDataDto, payrollInputI9);
                                    }
                                    // Only W9 Update
                                    for (PayrollInputDataDto w9UpdateFormList : w9EmployeeUpdateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
                                        W9FormDto w9FormData = new W9FormDto();
                                        PayrollInput w9PayrollInput = new PayrollInput();
                                        onBoardingEmployeeDataDto = mapper.readValue(w9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        w9PayrollInput = commonDao.getEntityById(PayrollInput.class, w9UpdateFormList.getPayrollInputId());
                                        w9FormData = onBoardingEmployeeDataDto.getW9FormDto();
                                        packageTrackingDetailsDto = onBoardingEmployeeDataDto.getPackageTrackingDetailsDto();
                                        Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys(), batchId);
                                        if (w9UpdateEmployeeList.isEmpty()) {
                                            String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
                                            if (w9SSNCheck.isEmpty()) {
                                                if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
                                                    batchDao.saveFileReviewLog(fileInputId, "W9 Update Comments:" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                }
                                                if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0) {
                                                    this.updateW9Employee(w9FormData, fileInputId, batchId, w9PayrollInput, null);
                                                } else {
                                                    batchDao.saveFileReviewLog(fileInputId, "W9 Update Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                }
                                            } else {
                                                String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
                                                batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                            }
                                        } else {
                                            if (!w9UpdateEmployeeList.contains(w9FormData.getSsn())) {
                                                String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
                                                if (w9SSNCheck.isEmpty()) {
                                                    if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
                                                        batchDao.saveFileReviewLog(fileInputId, "W9 Update Comments:" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                    }
                                                    if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0) {
                                                        this.updateW9Employee(w9FormData, fileInputId, batchId, w9PayrollInput, null);
                                                    } else {
                                                        batchDao.saveFileReviewLog(fileInputId, "W9 Update Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                    }
                                                } else {
                                                    String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
                                                    batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                                }
                                            }
                                        }
                                    }
                                }
                                // Only W9 Update
                                if (!w9EmployeeUpdateData.isEmpty() && i9EmployeeCreateData.isEmpty() && i9EmployeeUpdateData.isEmpty()) {
                                    for (PayrollInputDataDto w9UpdateFormList : w9EmployeeUpdateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
                                        W9FormDto w9FormData = new W9FormDto();
                                        PayrollInput w9PayrollInput = new PayrollInput();
                                        onBoardingEmployeeDataDto = mapper.readValue(w9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        w9PayrollInput = commonDao.getEntityById(PayrollInput.class, w9UpdateFormList.getPayrollInputId());
                                        w9FormData = onBoardingEmployeeDataDto.getW9FormDto();
                                        packageTrackingDetailsDto = onBoardingEmployeeDataDto.getPackageTrackingDetailsDto();
                                        Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys(), batchId);
                                        String w9SSNCheck = CommonUtil.checkSSNIsValidOrNot(w9FormData.getSsn());
                                        if (w9SSNCheck.isEmpty()) {
                                            if (!ApplicationConstants.EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getComments()))) {
                                                batchDao.saveFileReviewLog(fileInputId, "W9 Update Comments:" + w9FormData.getComments() + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                            }
                                            if (CommonUtil.nullCheck(w9FormData.getIsSkipped()) == 0 && CommonUtil.nullCheck(w9FormData.getIsReviewRequired()) == 0) {
                                                this.updateW9Employee(w9FormData, fileInputId, batchId, w9PayrollInput, null);
                                            } else {
                                                batchDao.saveFileReviewLog(fileInputId, "W9 Update Skipped:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                            }
                                        } else {
                                            String ssnW9Length = CommonUtil.nullCheck(w9FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w9FormData.getSsn()) : w9FormData.getSsn().substring(5, 9);
                                            batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : " + w9SSNCheck + " | " + "SSN : " + ssnW9Length + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                                        }
                                    }
                                }
                                // I9 Create and W4 Create
                                if (!i9EmployeeCreateData.isEmpty() && !w4EmployeeCreateData.isEmpty()) {
                                    Set<String> ssnCreateI9List = new HashSet<String>();
                                    Set<String> i9ListToBeCreated = new HashSet<String>();
                                    for (PayrollInputDataDto i9CreateFormList : i9EmployeeCreateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        PackageTrackingDetailsDto packageTrackingDetailsDto = new PackageTrackingDetailsDto();
                                        I9FormDto createI9Data = new I9FormDto();
                                        PayrollInput payrollInputI9 = new PayrollInput();
                                        onBoardingEmployeeDataDto = mapper.readValue(i9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        createI9Data = onBoardingEmployeeDataDto.getI9FormDto();
                                        packageTrackingDetailsDto = onBoardingEmployeeDataDto.getPackageTrackingDetailsDto();
                                        Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys(), batchId);
                                        payrollInputI9 = commonDao.getEntityById(PayrollInput.class, i9CreateFormList.getPayrollInputId());
                                        String ssnI9Length = CommonUtil.nullCheck(createI9Data.getSsn()).length() < 9 ? CommonUtil.nullCheck(createI9Data.getSsn()) : createI9Data.getSsn().substring(5, 9);
                                        if (CommonUtil.nullCheck(createI9Data.getIsSkipped()) == 1) {
                                            batchDao.saveFileReviewLog(fileInputId, "Create I9 Employee : isSkipped" + " | " + "SSN : " + ssnI9Length + " | " + "LastName : " + createI9Data.getLastName() + " | " + "FirstName : " + createI9Data.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), createI9Data.getUpdateUser());
                                        } else {
                                            if(!i9EmployeeCreateData.isEmpty() && !w4EmployeeCreateData.isEmpty() && !w9EmployeeCreateData.isEmpty()) {
                                                for (PayrollInputDataDto w4CreateFormList : w4EmployeeCreateData) {
                                                    EmployeeFormDataDto w4OnboardingEmployeeDataDto = null;
                                                    W4FormDto createW4Data = new W4FormDto();
                                                    w4OnboardingEmployeeDataDto = mapper.readValue(w4CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                                    createW4Data = w4OnboardingEmployeeDataDto.getW4FormDto();
                                                    if (createW4Data.getSsn().equals(createI9Data.getSsn())) {
                                                        i9ListToBeCreated.add(createI9Data.getSsn());
                                                    }
                                                }
                                                if(!i9ListToBeCreated.isEmpty()){
                                                    if(i9ListToBeCreated.contains(createI9Data.getSsn())){
                                                        if(!i9CreatedList.isEmpty()){
                                                            if(!i9CreatedList.contains(createI9Data.getSsn())){
                                                                ssnCreateI9List.add(createI9Data.getSsn());
                                                                this.createEmployee(onBoardingEmployeeDataDto, payrollInputI9, ApplicationConstants.EMPTY_STRING);
                                                            }
                                                        }else{
                                                            ssnCreateI9List.add(createI9Data.getSsn());
                                                            this.createEmployee(onBoardingEmployeeDataDto, payrollInputI9, ApplicationConstants.EMPTY_STRING);
                                                        }
                                                    }
                                                }
                                            }else{
                                                ssnCreateI9List.add(createI9Data.getSsn());
                                                this.createEmployee(onBoardingEmployeeDataDto, payrollInputI9, ApplicationConstants.EMPTY_STRING);
                                            }
                                        }
                                    }
                                    for (PayrollInputDataDto w4CreateFormList : w4EmployeeCreateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        PayrollInput payrollInputW4 = new PayrollInput();
                                        W4FormDto createW4Data = new W4FormDto();
                                        onBoardingEmployeeDataDto = mapper.readValue(w4CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        createW4Data = onBoardingEmployeeDataDto.getW4FormDto();
                                        payrollInputW4 = commonDao.getEntityById(PayrollInput.class, w4CreateFormList.getPayrollInputId());
                                        if (!ssnCreateI9List.isEmpty() && ssnCreateI9List.contains(createW4Data.getSsn())) {
                                            Thread.sleep(1000); //This is regarding for Effective Date for Fed W4
                                            this.updateEmployee(onBoardingEmployeeDataDto, payrollInputW4);
                                        } else if(ssnCreateI9List.isEmpty() && !i9CreatedList.isEmpty() && i9CreatedList.contains(createW4Data.getSsn())){
                                            Thread.sleep(1000); //This is regarding for Effective Date for Fed W4
                                            this.updateEmployee(onBoardingEmployeeDataDto, payrollInputW4);
                                        }else {
                                            this.createEmployee(onBoardingEmployeeDataDto, payrollInputW4, ApplicationConstants.EMPTY_STRING);
                                        }
                                    }
                                } else if (!w4EmployeeCreateData.isEmpty()) {// Only W4 Create
                                    for (PayrollInputDataDto w4CreateFormList : w4EmployeeCreateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        PayrollInput payrollInputW4 = new PayrollInput();
                                        onBoardingEmployeeDataDto = mapper.readValue(w4CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        payrollInputW4 = commonDao.getEntityById(PayrollInput.class, w4CreateFormList.getPayrollInputId());
                                        this.createEmployee(onBoardingEmployeeDataDto, payrollInputW4, ApplicationConstants.EMPTY_STRING);
                                    }
                                }
                                // Only I9 Create
                                if (!i9EmployeeCreateData.isEmpty() && w4EmployeeCreateData.isEmpty() && w9EmployeeCreateData.isEmpty() && w9EmployeeUpdateData.isEmpty()) {
                                    for (PayrollInputDataDto i9CreateFormList : i9EmployeeCreateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        PayrollInput payrollInputI9 = new PayrollInput();
                                        onBoardingEmployeeDataDto = mapper.readValue(i9CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        payrollInputI9 = commonDao.getEntityById(PayrollInput.class, i9CreateFormList.getPayrollInputId());
                                        this.createEmployee(onBoardingEmployeeDataDto, payrollInputI9, ApplicationConstants.EMPTY_STRING);
                                    }
                                }
                                // Only I9 Update
                                if (!i9EmployeeUpdateData.isEmpty() && w9EmployeeCreateData.isEmpty() && w9EmployeeUpdateData.isEmpty()) {
                                    for (PayrollInputDataDto i9UpdateFormList : i9EmployeeUpdateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        PayrollInput payrollInputI9 = new PayrollInput();
                                        onBoardingEmployeeDataDto = mapper.readValue(i9UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        payrollInputI9 = commonDao.getEntityById(PayrollInput.class, i9UpdateFormList.getPayrollInputId());
                                        this.updateEmployee(onBoardingEmployeeDataDto, payrollInputI9);
                                    }
                                }
                                // Only W4 Create
                                if (!w4EmployeeCreateData.isEmpty() && i9EmployeeCreateData.isEmpty()) {
                                    for (PayrollInputDataDto w4CreateFormList : w4EmployeeCreateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        PayrollInput payrollInputW4 = new PayrollInput();
                                        onBoardingEmployeeDataDto = mapper.readValue(w4CreateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        payrollInputW4 = commonDao.getEntityById(PayrollInput.class, w4CreateFormList.getPayrollInputId());
                                        this.createEmployee(onBoardingEmployeeDataDto, payrollInputW4, ApplicationConstants.EMPTY_STRING);
                                    }
                                }
                                // Only W4 Update
                                if (!w4EmployeeUpdateData.isEmpty()) {
                                    for (PayrollInputDataDto w4UpdateFormList : w4EmployeeUpdateData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto = null;
                                        PayrollInput payrollInputW4 = new PayrollInput();
                                        onBoardingEmployeeDataDto = mapper.readValue(w4UpdateFormList.getPayrollInput(), EmployeeFormDataDto.class);
                                        payrollInputW4 = commonDao.getEntityById(PayrollInput.class, w4UpdateFormList.getPayrollInputId());
                                        Thread.sleep(1000); //This is regarding for Effective Date for Fed W4
                                        this.updateEmployee(onBoardingEmployeeDataDto, payrollInputW4);
                                    }
                                }
                                if (!employeeFormDDData.isEmpty()) {
                                    Map<String, List<OnboardingDirectDepositDetailsDto>> eorEmployeePayrollMap = new HashMap<String, List<OnboardingDirectDepositDetailsDto>>();
                                    Map<String, OnboardingEmployeeDirectDepositFormDto> ddFormDtoMap = new HashMap<String, OnboardingEmployeeDirectDepositFormDto>();
                                    Map<String, List<OnboardingEmployeeDirectDepositFormDto>> ddFormDtoMap2 = new HashMap<String, List<OnboardingEmployeeDirectDepositFormDto>>();
                                    List<OnboardingDirectDepositDetailsDto> detailsDtoList = new ArrayList<OnboardingDirectDepositDetailsDto>();
                                    PayrollInput payrollInput = null;
                                    Set<String> testSSN = new HashSet<String>();
                                    for (PayrollInputDataDto ddList2 : employeeFormDDData) {
                                        EmployeeFormDataDto onBoardingEmployeeDataDto2 = null;
                                        onBoardingEmployeeDataDto2 = mapper.readValue(ddList2.getPayrollInput(), EmployeeFormDataDto.class);
                                        OnboardingEmployeeDirectDepositFormDto onBoardingDDDataDto3 = null;
                                        PackageTrackingDetailsDto packageTrackingDetailsDto = null;
                                        packageTrackingDetailsDto = onBoardingEmployeeDataDto2.getPackageTrackingDetailsDto();
                                        onBoardingDDDataDto3 = onBoardingEmployeeDataDto2.getDdFormDto();
                                        onBoardingDDDataDto3.setPayrollInputId(ddList2.getPayrollInputId());
                                        onBoardingDDDataDto3.setFileReferenceId(packageTrackingDetailsDto.getFileKeys());
                                        Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(packageTrackingDetailsDto.getFileKeys(), onBoardingDDDataDto3.getBatchId());
                                        Integer corpSSN = 0, eorId = 0;
                                        List<String> checkSsn = new ArrayList<String>();
                                        if(CommonUtil.nullCheck(onBoardingDDDataDto3.getSsn()).isEmpty() && onBoardingDDDataDto3.getFedId() != null && CommonUtil.nullCheck(onBoardingDDDataDto3.getFedId()).length() > 0){
                                            eorId = this.getEorIdByClientId(packageTrackingDetailsDto.getClientId());
                                            checkSsn = eorEmployeeService.getEmployeeSSNByDetails(null, onBoardingDDDataDto3.getFirstName(), onBoardingDDDataDto3.getLastName(), onBoardingDDDataDto3.getEmployeeTypeId(), eorId, onBoardingDDDataDto3.getFedId());
                                            if (checkSsn == null || checkSsn.size() == 0) {
                                                corpSSN = 1;
                                                batchDao.saveFileReviewLog(fileInputId, "DD Validation : No CORP employee found | FedId : " +onBoardingDDDataDto3.getFedId() + "| LastName : " + onBoardingDDDataDto3.getLastName() + " | " + "FirstName : " + onBoardingDDDataDto3.getFirstName(), onBoardingDDDataDto3.getBatchId(), FileStatusEnum.Batch.getStatus(), onBoardingDDDataDto3.getUpdateUser());
                                            }else {
                                                onBoardingDDDataDto3.setSsn(checkSsn.get(0));
                                                onBoardingDDDataDto3.setIsDDSkipped(0);
                                            }
                                        } else if (!CommonUtil.nullCheck(onBoardingDDDataDto3.getSsn()).isEmpty() && CommonUtil.nullCheck(onBoardingDDDataDto3.getSsn()).length() >= 4 && CommonUtil.nullCheck(onBoardingDDDataDto3.getSsn()).length() < 9) {
                                            eorId = this.getEorIdByClientId(packageTrackingDetailsDto.getClientId());
                                            String ddSSN = onBoardingDDDataDto3.getSsn().length() == 4 ? onBoardingDDDataDto3.getSsn() : onBoardingDDDataDto3.getSsn().substring(onBoardingDDDataDto3.getSsn().length()-4);
                                            checkSsn = eorEmployeeService.getEmployeeSSNByDetails(ddSSN, onBoardingDDDataDto3.getFirstName(), onBoardingDDDataDto3.getLastName(), onBoardingDDDataDto3.getEmployeeTypeId(), eorId, null);
                                            if (checkSsn == null || checkSsn.size() == 0) {
                                                corpSSN = 1;
                                                batchDao.saveFileReviewLog(fileInputId, "DD Validation : No employee found for | SSN : "+ ddSSN + "| LastName : " + onBoardingDDDataDto3.getLastName() + "| FirstName : " + onBoardingDDDataDto3.getFirstName(), onBoardingDDDataDto3.getBatchId(), FileStatusEnum.Batch.getStatus(), onBoardingDDDataDto3.getUpdateUser());
                                            }else {
                                                onBoardingDDDataDto3.setSsn(checkSsn.get(0));
                                                onBoardingDDDataDto3.setIsDDSkipped(0);
                                            }
                                        }
                                        String ssnErrorMsg = CommonUtil.checkSSNIsValidOrNot(onBoardingDDDataDto3.getSsn());
                                        if (ssnErrorMsg.isEmpty() && corpSSN == 0) {
                                            if (!ddFormDtoMap2.containsKey(onBoardingDDDataDto3.getSsn() + onBoardingDDDataDto3.getEmployeeTypeId())) {
                                                List<OnboardingEmployeeDirectDepositFormDto> onBoardingDDDtoList = new ArrayList<OnboardingEmployeeDirectDepositFormDto>();
                                                onBoardingDDDtoList.add(onBoardingDDDataDto3);
                                                ddFormDtoMap2.put(onBoardingDDDataDto3.getSsn() + onBoardingDDDataDto3.getEmployeeTypeId(), onBoardingDDDtoList);
                                            } else {
                                                List<OnboardingEmployeeDirectDepositFormDto> onBoardingDDDtoList = new ArrayList<OnboardingEmployeeDirectDepositFormDto>();
                                                onBoardingDDDtoList.add(onBoardingDDDataDto3);
                                                ddFormDtoMap2.get(onBoardingDDDataDto3.getSsn() + onBoardingDDDataDto3.getEmployeeTypeId()).addAll(onBoardingDDDtoList);
                                            }
                                            if (onBoardingDDDataDto3.getIsDDSkipped() == 1) {
                                                testSSN.add(onBoardingDDDataDto3.getSsn() + onBoardingDDDataDto3.getEmployeeTypeId());
                                                batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.DD_Skipped.getStatus() + ":" + " | " + "SSN : " + onBoardingDDDataDto3.getSsn().substring(5, 9) + " | " + "LastName : " + onBoardingDDDataDto3.getLastName() + " | " + "FirstName : " + onBoardingDDDataDto3.getFirstName(), onBoardingDDDataDto3.getBatchId(), FileStatusEnum.Batch.getStatus(), onBoardingDDDataDto3.getUpdateUser());
                                            } else if (onBoardingDDDataDto3.getIsDDReviewRequired() == 1 && onBoardingDDDataDto3.getIsDDSkipped() == 0) {
                                                batchDao.saveFileReviewLog(fileInputId, "DD Review Required :" + " | " + "SSN : " + onBoardingDDDataDto3.getSsn().substring(5, 9) + " | " + "LastName : " + onBoardingDDDataDto3.getLastName() + " | " + "FirstName : " + onBoardingDDDataDto3.getFirstName(), onBoardingDDDataDto3.getBatchId(), FileStatusEnum.Batch.getStatus(), onBoardingDDDataDto3.getUpdateUser());
                                            }
                                            for (OnboardingDirectDepositDetailsDto ddDetailsList : onBoardingDDDataDto3.getDirectDeposits()) {
                                                if (!ddDetailsList.getComments().isEmpty()) {
                                                    batchDao.saveFileReviewLog(fileInputId, "DD Comments : " + ddDetailsList.getComments() + " | " + "SSN : " + onBoardingDDDataDto3.getSsn().substring(5, 9) + " | " + "LastName : " + onBoardingDDDataDto3.getLastName() + " | " + "FirstName : " + onBoardingDDDataDto3.getFirstName(), onBoardingDDDataDto3.getBatchId(), FileStatusEnum.Batch.getStatus(), onBoardingDDDataDto3.getUpdateUser());
                                                }
                                                if (CommonUtil.nullCheck(ddDetailsList.getIsDDTermination()) == 1) {
                                                    onBoardingDDDataDto3.setIsDirectDepositActive(0);
                                                }
                                            }
                                        } else if (corpSSN == 0){
                                            String chkLengthSSN = CommonUtil.nullCheck(onBoardingDDDataDto3.getSsn()).length() < 9 ? onBoardingDDDataDto3.getSsn() : onBoardingDDDataDto3.getSsn().substring(5, 9);
                                            batchDao.saveFileReviewLog(fileInputId, "DD Validation : " + ssnErrorMsg + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + onBoardingDDDataDto3.getLastName() + " | " + "FirstName : " + onBoardingDDDataDto3.getFirstName(), onBoardingDDDataDto3.getBatchId(), FileStatusEnum.Batch.getStatus(), onBoardingDDDataDto3.getUpdateUser());
                                            for (OnboardingDirectDepositDetailsDto ddDetailsList : onBoardingDDDataDto3.getDirectDeposits()) {
                                                if (!ddDetailsList.getComments().isEmpty()) {
                                                    batchDao.saveFileReviewLog(fileInputId, "DD Comments : " + ddDetailsList.getComments() + " | " + "SSN : " + onBoardingDDDataDto3.getSsn() + " | " + "LastName : " + onBoardingDDDataDto3.getLastName() + " | " + "FirstName : " + onBoardingDDDataDto3.getFirstName(), onBoardingDDDataDto3.getBatchId(), FileStatusEnum.Batch.getStatus(), onBoardingDDDataDto3.getUpdateUser());
                                                }
                                            }
                                        }
                                    }
                                    for (String s : testSSN) {
                                        ddFormDtoMap2.remove(s);
                                    }

                                    for (Entry<String, List<OnboardingEmployeeDirectDepositFormDto>> ddNewPayload : ddFormDtoMap2.entrySet()) {
                                        List<OnboardingEmployeeDirectDepositFormDto> onBoardingDDDataDto = ddNewPayload.getValue();
                                        for (OnboardingEmployeeDirectDepositFormDto dd : onBoardingDDDataDto) {
                                            OnboardingEmployeeDirectDepositFormDto onBoardingDDDataDto2 = new OnboardingEmployeeDirectDepositFormDto();
                                            BeanUtils.copyProperties(dd, onBoardingDDDataDto2);
                                            onBoardingDDDataDto2.setDirectDeposits(null);
                                            detailsDtoList = dd.getDirectDeposits();
                                            ddFormDtoMap.put(dd.getSsn() + dd.getEmployeeTypeId(), onBoardingDDDataDto2);
                                            if (!eorEmployeePayrollMap.containsKey(dd.getSsn() + dd.getEmployeeTypeId())) {
                                                List<OnboardingDirectDepositDetailsDto> detailsDtoList2 = new ArrayList<OnboardingDirectDepositDetailsDto>();
                                                detailsDtoList2.addAll(detailsDtoList);
                                                eorEmployeePayrollMap.put(dd.getSsn() + dd.getEmployeeTypeId(), detailsDtoList2);
                                            } else {
                                                List<OnboardingDirectDepositDetailsDto> detailsDtoList2 = new ArrayList<OnboardingDirectDepositDetailsDto>();
                                                detailsDtoList2.addAll(detailsDtoList);
                                                eorEmployeePayrollMap.get(dd.getSsn() + dd.getEmployeeTypeId()).addAll(detailsDtoList2);
                                            }
                                        }
                                    }

                                    for (Entry<String, OnboardingEmployeeDirectDepositFormDto> entry : ddFormDtoMap.entrySet()) {
                                        for (Entry<String, List<OnboardingDirectDepositDetailsDto>> entry1 : eorEmployeePayrollMap.entrySet()) {
                                            if (entry1.getKey().equals(entry.getKey())) {
                                                entry.getValue().setDirectDeposits(entry1.getValue());
                                                payrollInput = commonDao.getEntityById(PayrollInput.class, entry.getValue().getPayrollInputId());
                                                this.saveOrUpdateDDByForm(entry.getValue(), payrollInput);
                                            }
                                        }
                                    }
                                }
                                commonDao.saveAPILog(methodName, "Updating Batch Status", "Entering into 'updateBatchStatus' method: " + batchId, userId);
                                timecardService.updateBatchStatus(batchId, Integer.valueOf(userId), batchStatus);
                                automationTimecardService.updatedReviewLogForBatchFiles(batchId, status, Integer.parseInt(userId.trim()));
                                if (status.equalsIgnoreCase(FileStatusEnum.Completed.getStatus())) {
                                    Map<String, Object> clientIdDetails = projectDao.getProjectDetailsByBatchId(batchId);
                                    if (clientIdDetails != null && clientIdDetails.size() > 0) {
                                        clientId = (Integer) clientIdDetails.get("clientId");
                                    }
                                    batchService.updatingIsReviewedAndIsProcessedFlags(batchId, Integer.parseInt(userId.trim()));
                                    // Updating Is_Master_Filed and Is_Checked_Keyed to 1 for Completed-ING Batches(In Worklist Screen)
                                    batchService.updatingIsMasterFiledAndIsCheckKeyedFlags(batchId, Integer.parseInt(userId.trim()));
                                    // Sending email to coordinator
                                    if (clientId != null && clientId > 0) {
                                        List<ClientCoordinatorDto> coordinatorList = coordinatorDao.getClientCoordinatorListForClient(clientId);
                                        if (coordinatorList != null && !coordinatorList.isEmpty()) {
                                            StringBuilder msg = new StringBuilder();
                                            for(ClientCoordinatorDto coordinator : coordinatorList) {
                                                String subject = "File review completed for batch - "+batchId;
                                                msg.append("Hi ").append(coordinator.getClientCoordinatorName()).append(",\n\nReview of timecards for batch ").append(batchId).append(" is completed.");
                                                msg.append(" Please perform the needful updates.").append("\n" );
                                                msg.append("\n\nThanks,\nCapsPay Team");
                                                automationTimecardService.sendEmail(coordinator.getEmail(), subject, msg.toString());
                                                msg.setLength(0);
                                            }
                                        }
                                    }
                                }
                                rtnStatus = ApplicationConstants.BatchING_Success_Status;
                            } else if(currentBatchStatus.equalsIgnoreCase("Submitted-ING") && batchStatus.equalsIgnoreCase("In Progress-ING")) {
                                commonDao.saveAPILog(methodName, "Updating Batch Status", "Entering into 'updateBatchStatus' method: " + batchId, userId);
                                timecardService.updateBatchStatus(batchId, Integer.valueOf(userId), batchStatus);
                                automationTimecardService.updatedReviewLogForBatchFiles(batchId, status, Integer.parseInt(userId.trim()));
                                rtnStatus = ApplicationConstants.BatchING_Success_Status;
                            }else {
                                errMsg =  "Batch is in "+currentBatchStatus+" status cannot update to "+batchStatus;
                                return HtmlUtils.htmlEscape(errMsg);
                            }
                        }else {
                            errMsg ="Batch is in "+currentBatchStatus+" status cannot update to "+batchStatus;
                            return HtmlUtils.htmlEscape(errMsg);
                        }
                    } catch (Exception e) {
                        commonDao.saveAPILog(methodName, "Updating Batch Status : " + batchId, "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage(), null);
                        // logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
                        throw e;
                    }
                    if (!rtnStatus.equals("")) {
                        Map<String, Object> input = new HashMap<String, Object>();
                        input.put("batchId", batchId);
                        input.put("action", "Update");
                        CompletableFuture.runAsync(() -> {
                            try {
                                payrollModificationsNotifierDao.payrollModificationsNotifier(input);
                            } catch (Exception e) {
                                logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
                            }
                        });
                    }
                } else
                    return ApplicationConstants.BatchING_Status_Error;

            } else {
                return ApplicationConstants.BatchING_Params_NULL;
            }
            return rtnStatus;
        } catch (Exception e) {
            errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + ExceptionUtils.getStackTrace(e);
            payrollInputData.setException(errorMessage);
            payrollInputData = payrollInputDao.saveOrUpdatePayrollInput(payrollInputData, Integer.parseInt(userId.trim()));
            throw e;
        }
    }

    @RequestMapping(value = "/fmsController/saveOrUpdateProject", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody ProjectResponse saveOrUpdateProject(@RequestBody ProjectDto projectDto) throws Exception {
        projectDto = encodeClass(ProjectDto.class, projectDto);
        ProjectResponse responseListVo = new ProjectResponse();
        ProjectCoordinatorResponse responseVo = new ProjectCoordinatorResponse();
        List<ProjectCoordinatorResponse> responseList = new ArrayList<ProjectCoordinatorResponse>();
        PayrollInput payrollInput = new PayrollInput();
        ObjectMapper mapper = new ObjectMapper();
        String step = "CreateProject";
        Integer isNewProject = 0;
        Boolean isDataMigration = projectDto.getIsDataMigration();
        try {
            if (CommonUtil.nullCheck(projectDto.getDeleted()) == 1) {
                step = "DeleteProject";
            } else if (CommonUtil.nullCheck(projectDto.getProjectId()) > 0) {
                step = "UpdateProject";
            }
            String source = projectDto.getSource(),
                    updateUser = projectDto.getUpdateUser() + "";

            Gson gson = new Gson();

            String projectPayload = gson.toJson(projectDto);
            if(!isDataMigration){
                payrollInput.setPayrollInput(projectPayload);
                payrollInput.setPackageTrackingId(null);
                payrollInput.setChildPackageTrackingId(null);
                payrollInput.setPayrollInputSource(source);
                payrollInput.setPayrollInputType(step);
                payrollInput.setIsErrored(0);
                payrollInput.setIsProcessed(0);
                payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, projectDto.getUpdateUser());
            }

            if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(source))
                    || CommonUtil.nullCheck(projectDto.getUpdateUser()) == 0
                    || (CommonUtil.nullCheck(projectDto.getProjectId()) == 0 && CommonUtil.nullCheck(projectDto.getDeleted()) == 1)) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }
            if (userService.isExternalUser(projectDto.getUpdateUser(), projectDto.getClientId(), null) == 0) {
                throw new Exception("Invalid User");
            }
            //Delete Project
            if (CommonUtil.nullCheck(projectDto.getDeleted()) == 1) {
                String isDeletd = ApplicationConstants.EMPTY_STRING;
                isDeletd = projectService.deleteProject(projectDto.getProjectId(), projectDto.getUpdateUser());
                responseListVo.setProjectId(projectDto.getProjectId());
                if ("Deleted".equals(isDeletd)) {
                    userService.deleteProjectUser(projectDto.getProjectId(), projectDto.getUpdateUser());
                    responseListVo.setIsSuccess(1);
                    responseListVo.setMessage("Project deleted Successfully");
                    payrollInput.setPayrollInputSent(new Gson().toJson(responseListVo));
                } else {
                    throw new Exception(isDeletd);
                }
                if(!isDataMigration){
                    payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, projectDto.getUpdateUser());
                }

                Integer projectId = projectDto.getProjectId();
                if (projectId != null && projectId > 0) {
                    Map<String, Object> input = new HashMap<String, Object>();
                    input.put("project_id", projectId);
                    input.put("action", "Delete");
                    input.put("userId", projectDto.getUpdateUser());
                    input.put("externalReferenceId", projectDto.getTenantId());
                    CompletableFuture.runAsync(() -> {
                        try {
                            payrollModificationsNotifierDao.payrollModificationsNotifier(input);
                        } catch (Exception e) {
                            logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
                        }
                    });
                }
                return responseListVo;
            }
            projectDto.setIsFMSRequest(1);
            Integer projectID = projectDto.getProjectId();

            if (CommonUtil.nullCheck(projectDto.getProjectId()) == 0) {
                projectID = 0;
            }
            List<SecurityUserDto> projectUser = new ArrayList<SecurityUserDto>();
            List<LocationDto> projectLocationList = projectDto.getProjectLocationList();

            projectDto.setLastPayrollInputId(payrollInput.getPayrollInputId());

            // Setting Project Defaults Values
            projectDto = projectService.setProjectDefaultValues(projectDto);

            // project Validation
            if (CommonUtil.nullCheck(projectDto.getDeleted()) == 0) {
                String validationMessage = projectService.projectValidations(projectDto);
                if ("Deactivated".equalsIgnoreCase(validationMessage)) {
                    responseListVo.setIsSuccess(1);
                    responseListVo.setMessage("Project Deactivated Successfully");
                    return responseListVo;
                }
                if ("Reactivated".equalsIgnoreCase(validationMessage)) {
                    responseListVo.setIsSuccess(1);
                    responseListVo.setMessage("Project Reactivated Successfully");
                    return responseListVo;
                }
                if (!ApplicationConstants.EMPTY_STRING.equals(validationMessage)) {
                    throw new Exception(validationMessage);
                }
            }
            if (CommonUtil.nullCheck(projectDto.getProjectId()) == 0) {
                isNewProject = 1;
            }

            if (projectLocationList != null) {
                if (projectLocationList.size() < 5) {
                    List<ProjectLocationResponse> locationResponseList = new ArrayList<ProjectLocationResponse>();
                    for (LocationDto location : projectLocationList) {
                        ProjectLocationResponse response = new ProjectLocationResponse();
                        String msg = "";
                        if (CommonUtil.nullCheck(location.getDeleted()) != 1) {
                            ProjectLocationDto projectLocation = new ProjectLocationDto();
                            BeanUtils.copyProperties(location, projectLocation);
                            projectLocation.setSource(source);
                            projectLocation.setUpdateUser(Integer.parseInt(updateUser));
                            msg = projectLocationService.projectLocationValidations(projectLocation, projectDto.getIsExternalUser());
                            if (!EMPTY_STRING.equals(msg)) {
                                BeanUtils.copyProperties(location, response);
                                response.setIsSuccess(0);
                                response.setMessage(msg);
                                locationResponseList.add(response);
                            } else {
                                continue;
                            }
                        }
                    }
                    if (!locationResponseList.isEmpty()) {
                        responseListVo.setProjectLocationResponseList(locationResponseList);
                        throw new Exception("An error occurred. Please see details.");
                    }
                }
            }
            List<SecurityUserDto> projectUser2 = new ArrayList<SecurityUserDto>();
            List<CoordinatorDto> projectCoordinatorList = projectDto.getProjectCoordinatorList();

            if(!projectDto.getIsDataMigration()){
                if (projectDto.getProjectCoordinatorList() != null && CommonUtil.nullCheck(projectDto.getIsExternalUser()) == 1) {
                    if (!projectDto.getProjectCoordinatorList().isEmpty()) {
                        if ("".equals(CommonUtil.nullCheck(projectCoordinatorList.get(0).getEmail()))) {

                            responseVo.setIsSuccess(0);
                            responseVo.setMessage(CommonUtil.invalidParams.getMessage());
                            responseVo.setEmail(projectCoordinatorList.get(0).getEmail());
                            responseList.add(responseVo);
                            responseListVo.setProjectCoordinatorResponseList(responseList);
                            throw new Exception("An error occurred. Please see details.");
                        }
                        if (projectCoordinatorList.size() == 2) {
                            if (projectCoordinatorList.get(0).getEmail().equalsIgnoreCase(projectCoordinatorList.get(1).getEmail())) {
                                responseVo.setIsSuccess(0);
                                responseVo.setMessage("Email cannot be duplicated.");
                                responseVo.setEmail(projectCoordinatorList.get(0).getEmail());
                                responseList.add(responseVo);
                                responseListVo.setProjectCoordinatorResponseList(responseList);
                                throw new Exception("An error occurred. Please see details.");

                            }
                        }
                        if (projectCoordinatorList.size() > 2) {
                            if (projectCoordinatorList.get(0).getEmail().equalsIgnoreCase(projectCoordinatorList.get(1).getEmail())) {
                                responseVo.setIsSuccess(0);
                                responseVo.setMessage("Only 2 Project Coordinators are allowed.");
                                responseVo.setEmail(projectCoordinatorList.get(0).getEmail());
                                responseList.add(responseVo);
                                responseListVo.setProjectCoordinatorResponseList(responseList);
                                throw new Exception("An error occurred. Please see details.");
                            }
                        }
                        for (CoordinatorDto list : projectDto.getProjectCoordinatorList()) {
                            SecurityUserDto user = new SecurityUserDto();
                            BeanUtils.copyProperties(list, user);
                            projectUser.add(user);
                        }
                        // project Coordinator validation
                        for (SecurityUserDto user : projectUser) {
                            user.setDeleted(CommonUtil.nullCheck(user.getDeleted()));
                            if ("".equals(CommonUtil.nullCheck(user.getIsActive() + ""))) {
                                user.setIsActive(1);
                            }
                            user.setUpdateUser(projectDto.getUpdateUser());
                            user.setProjectId(projectDto.getProjectId());
                            user.setSource(projectDto.getSource());
                            ProjectCoordinatorResponse response = new ProjectCoordinatorResponse();
                            String projectCoordinatorValidations = ApplicationConstants.EMPTY_STRING;
                            projectCoordinatorValidations = projectService.projectCoordinatorValidations(user);
                            if (!ApplicationConstants.EMPTY_STRING.equals(projectCoordinatorValidations)) {
                                response.setIsSuccess(0);
                                response.setMessage(projectCoordinatorValidations);
                                response.setEmail(user.getEmail());
                                responseList.add(response);
                                responseListVo.setProjectCoordinatorResponseList(responseList);
                                throw new Exception("An error occurred. Please see details.");
                            } else {
                                projectUser2.add(user);
                            }
                        }
                    }
                }
            }
            // Saving project
            String response = projectService.saveOrUpdateProject(projectDto, projectUser2, projectLocationList);
            responseListVo = mapper.readValue(response, ProjectResponse.class);
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
        } catch (Exception e) {
            try {
                responseListVo = mapper.readValue(e.getMessage(), ProjectResponse.class);
            } catch (Exception ex) {
                responseListVo.setIsSuccess(0);
                payrollInput.setIsProcessed(0);
                payrollInput.setIsErrored(1);
                responseListVo.setMessage(e.getMessage());
            } finally {
                payrollInput.setException(new Gson().toJson(responseListVo));
            }
        }
        if(!isDataMigration){
            payrollInput.setPayrollInputSent(new Gson().toJson(responseListVo));
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, projectDto.getUpdateUser());
        }
            if (responseListVo.getIsSuccess() == 1) {
            final Integer newProject = isNewProject;
            final ProjectDto stdioProjectDto = projectDto;
            CompletableFuture.runAsync(() -> {
                try {
                    projectService.onboardProjectToStudioPlus(stdioProjectDto, newProject);
                } catch (Exception e) {
                    logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
                }
            });

            cpProjectId = projectDto.getProjectId();
            if (projectDto.getIsUpdateFMSOrg()) {
                Executors.newSingleThreadExecutor().execute(new Runnable() {
                    @Override
                    public void run() {
                        try {
                            projectContoller.createOrUpdateProjectFMSOrg(cpProjectId);
                        } catch (Exception e) {
                            //  throw new RuntimeException(e);
                        }
                    }
                });
            }
        }
        return responseListVo;
    }


    @RequestMapping(value = "/fmsController/saveOrUpdateNote", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    NoteDto saveOrUpdateNote(@RequestBody NoteDto noteDto) throws Exception {
        String eorData = ApplicationConstants.EMPTY_STRING;
        NoteDto eorDataObj = noteDto;
        ObjectMapper mapper = new ObjectMapper();
        eorData = mapper.writeValueAsString(eorDataObj);
        PayrollInput payrollInput = new PayrollInput();
        payrollInput.setPayrollInput(mapper.writeValueAsString(noteDto));
        payrollInput.setPayrollInputSource(noteDto.getUserId()+"");
        payrollInput.setPayrollInputType("CREATE_NOTE");
        if (CommonUtil.nullCheck(noteDto.getUpdateUser()) != 0) {
            Integer isValidUser = this.eorEmployeeService.getValidUserAccess(eorData, ApplicationConstants.NOTE_TAB);
            if (isValidUser == 0) {
                throw new Exception(ApplicationConstants.INVALIDUSERACCESS);
            }
        }
        try {
            noteDto = encodeClass(NoteDto.class, noteDto);
            noteDto = noteService.saveOrUpdateNote(noteDto);
            payrollInput.setIsProcessed(1);
            payrollInput.setIsErrored(0);
            payrollInput.setPayrollInputSent(new Gson().toJson(noteDto));
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, noteDto.getUpdateUser());
        } catch (Exception e) {
            payrollInput.setIsErrored(1);
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInput.setIsProcessed(0);
            payrollInput=payrollInputDao.saveOrUpdatePayrollInput(payrollInput, noteDto.getUpdateUser());
            throw e;
        }
        return noteDto;
    }


    /*
	 @Autowired
	 private SqlSessionTemplate sessionTemplate;
	 @Autowired
	 BatchDao batchDao;
	 @RequestMapping(value = "/fmsController/testApis", method = RequestMethod.POST, headers = "Accept=application/json")
		@ResponseBody
		public void uploadBatchFilesToStudioPlus() throws Exception {

		}*/
    @RequestMapping(value = "/fmsController/getEorIdByClientId", method = RequestMethod.GET, headers = "Accept=application/json")
    public @ResponseBody
    Integer getEorIdByClientId(@RequestParam Integer clientId) throws Exception {
        logger.info("fmsController -> getEorIdByClientId");
        try {

            Integer eorId = clientService.getEorIdByClientId(clientId);
            return eorId;
        } catch (Exception e) {
            throw e;
        }
    }

    /* #15359 - get EOR employee details API */
    @RequestMapping(value = "/fmsController/getFindEmployeeDetailsByParams", method = RequestMethod.GET, headers = "Accept=application/json")
    public @ResponseBody
    List<EorEmployeeDataDto> getFindEmployeeDetailsByParams(@RequestParam Integer eorId, @RequestParam String ssn, @RequestParam Integer employeeTypeId) throws Exception {
        logger.info("FMS Controller -> getFindEmployeeDetailsByParams");
        ssn = ssn.trim();
        ssn = escapeHtml(ssn);
        ssn = unescapeHtml(ssn);
        int eorEmployeeId = 0;
        List<EorEmployeeDataDto> eorEmployeeDataDtos = null;
        EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
        if (ssn != null && !ssn.isEmpty()) {
            eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(ssn, eorId, employeeTypeId);
            if (eorEmpMappingDto != null) {
                eorEmployeeId = eorEmpMappingDto.getEorEmployeeId();
                eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(eorId, eorEmployeeId);
            } else {
                throw new Exception(ApplicationConstants.Invalid_SSN);
            }
        } else {
            throw new Exception(ApplicationConstants.Empty_SSN);
        }
        return eorEmployeeDataDtos;
    }

    @RequestMapping(value = "/fmsController/createEmployeeDataByForm", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    EorEmployeeMappingDataDto createEmployeeDataByForm(@RequestBody EmployeeFormDataDto employeeFormDataDto) throws Exception {
        logger.info("fmsController -> createEmployeeDataByForm");
        I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
        W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
        W9FormDto w9FormData = employeeFormDataDto.getW9FormDto();
        OnboardingEmployeeDirectDepositFormDto ddFormDto = employeeFormDataDto.getDdFormDto();
        PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
        EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
        PayrollInput payrollInput = new PayrollInput();
        String source = "", payrollInputType = "";
        Integer user = 0;
        if (i9FormData != null || w4FormData != null) {
            source = i9FormData != null ? i9FormData.getSource() : w4FormData.getSource();
            user = i9FormData != null ? i9FormData.getUpdateUser() : w4FormData.getUpdateUser();
            payrollInputType = i9FormData != null ? "CREATE_I9_EMPLOYEE" : "CREATE_W4_EMPLOYEE";
        } else if (w9FormData != null) {
            source = w9FormData.getSource();
            user = w9FormData.getUpdateUser();
            payrollInputType = "CREATE_W9_EMPLOYEE";
        }
        if (ddFormDto != null) {
            eorEmpMappingDto.setExceptionMessage("Direct Deposit cannot be sent in Create Request");
            return eorEmpMappingDto;
        }
        String packageTrackingId = trackingDetailsData != null ? trackingDetailsData.getPackageTrackingId() : ApplicationConstants.EMPTY_STRING;
        String childPackageTrackingId = trackingDetailsData != null ? trackingDetailsData.getChildPackageTrackingId() : ApplicationConstants.EMPTY_STRING;
        // convert your data to json
        Gson gson = new Gson();
        String employeeFormDataList = gson.toJson(employeeFormDataDto);
        payrollInput.setPayrollInput(employeeFormDataList);
        payrollInput.setPackageTrackingId(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(packageTrackingId)) ? "" : packageTrackingId);
        payrollInput.setChildPackageTrackingId(ApplicationConstants.EMPTY_STRING.equals(childPackageTrackingId) ? "" : childPackageTrackingId);
        payrollInput.setPayrollInputSource(source);
        payrollInput.setPayrollInputType(payrollInputType);
        payrollInput.setIsErrored(0);
        payrollInput.setIsProcessed(0);
        // Saving to Payroll_Input Table
        if (source.equalsIgnoreCase("IPCP")) {
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
            return eorEmpMappingDto;
        } else {
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
            eorEmpMappingDto = this.createEmployee(employeeFormDataDto, payrollInput, ApplicationConstants.EMPTY_STRING);
            return eorEmpMappingDto;
        }
    }

    @RequestMapping(value = "/fmsController/updateEmployeeDataByForm", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    EorEmployeeMappingDataDto updateEmployeeDataByForm(@RequestBody EmployeeFormDataDto employeeFormDataDto) throws Exception {
        logger.info("fmsController -> updateEmployeeDataByForm");
        EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
        W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
        W9FormDto w9FormData = employeeFormDataDto.getW9FormDto();
        OnboardingEmployeeDirectDepositFormDto ddFormDto = employeeFormDataDto.getDdFormDto();
        PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
        EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
        PayrollInput payrollInput = new PayrollInput();
        NoteDto noteDto = new NoteDto();
        ObjectMapper mapper = new ObjectMapper();
        String source = "", payrollInputType = "";
        Integer user = 0;
        if (i9FormData != null || w4FormData != null) {
            source = i9FormData != null ? i9FormData.getSource() : w4FormData.getSource();
            user = i9FormData != null ? i9FormData.getUpdateUser() : w4FormData.getUpdateUser();
            payrollInputType = i9FormData != null ? "UPDATE_I9_EMPLOYEE" : "UPDATE_W4_EMPLOYEE";
        } else if (w9FormData != null) {
            source = w9FormData.getSource();
            user = w9FormData.getUpdateUser();
            payrollInputType = "UPDATE_W9_EMPLOYEE";
        } else if (ddFormDto != null) {
            source = CommonUtil.nullCheck(ddFormDto.getSource()).isEmpty() ? CommonUtil.nullCheck(ddFormDto.getUserId()): CommonUtil.nullCheck(ddFormDto.getSource());
            user = ddFormDto.getUpdateUser();
            payrollInputType = "DD_BY_FORM";
        }
        eorEmployeeDataDto.setUpdateUser(user);
        String packageTrackingId = trackingDetailsData != null ? trackingDetailsData.getPackageTrackingId() : ApplicationConstants.EMPTY_STRING;
        String childPackageTrackingId = trackingDetailsData != null ? trackingDetailsData.getChildPackageTrackingId() : ApplicationConstants.EMPTY_STRING;
//		 Gson gson = new Gson();
        // convert your data to json
        //String employeeFormDataList = gson.toJson(employeeFormDataDto);
        String employeeFormDataList = mapper.writeValueAsString(employeeFormDataDto);
        payrollInput.setPayrollInput(employeeFormDataList);
        payrollInput.setPackageTrackingId(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(packageTrackingId)) ? "" : packageTrackingId);
        payrollInput.setChildPackageTrackingId(ApplicationConstants.EMPTY_STRING.equals(childPackageTrackingId) ? "" : childPackageTrackingId);
        payrollInput.setPayrollInputSource(source);
        payrollInput.setPayrollInputType(payrollInputType);
        payrollInput.setIsErrored(0);
        payrollInput.setIsProcessed(0);
        // Saving to Payroll_Input Table
        if (source.equalsIgnoreCase("IPCP") || payrollInputType.equalsIgnoreCase("DD_BY_FORM")) {
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
            return eorEmpMappingDto;
        } else {
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
            // Updating Employee apart from source IPCP
            eorEmpMappingDto = this.updateEmployee(employeeFormDataDto, payrollInput);
            return eorEmpMappingDto;
        }
    }

    public void createW9Employee(W9FormDto w9FormData, EmployeeFormDataDto employeeFormDataDto, Integer fileInputId, Long batchId, PayrollInput w9PayrollInput, PayrollInput i9PayrollInput) throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        batchDao.saveFileReviewLog(fileInputId, "W9 Create Started:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
        DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
        // Get the date today using Calendar object.
        Date today = Calendar.getInstance().getTime();
        String effectiveDate = df.format(today), emptyString = ApplicationConstants.EMPTY_STRING;
        I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
        EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
        List<Map<String, Object>> eorEmployeeDetails = eorEmployeeService.getEorEmployeeDetailsForAutomation(w9FormData.getEorId(), w9FormData.getLastName().toUpperCase(), w9FormData.getFirstName().toUpperCase(), w9FormData.getSsn(), w9FormData.getEmployeeTypeId(), null, null, null, null, null);
        if(eorEmployeeDetails != null && eorEmployeeDetails.size() > 0) {
          // Corp employee already exists.
            for ( Map<String, Object> eorEmployeeData : eorEmployeeDetails ) {
                if(eorEmployeeData.get("Status").equals("A") && w9FormData.getEmployeeStatus().equals("A")){ //Active Employee
                    this.updateW9Employee(w9FormData, fileInputId, batchId, w9PayrollInput, i9FormData);
                    return;
                }
            }
            batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation : Possible duplicate to be verified" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
            return;
        }else {
            // Create CORP Employee
            eorEmployeeDataDto.setEmployeeStatus(emptyString.equals(CommonUtil.nullCheck(w9FormData.getEmployeeStatus())) ? "" : w9FormData.getEmployeeStatus());
            eorEmployeeDataDto.setCorpType(emptyString.equals(CommonUtil.nullCheck(w9FormData.getCorpTypeCombined())) ? "" : w9FormData.getCorpTypeCombined());
            if ((eorEmployeeDataDto.getCorpType().equalsIgnoreCase("C") || eorEmployeeDataDto.getCorpType().equalsIgnoreCase("S") || eorEmployeeDataDto.getCorpType().equalsIgnoreCase("I")) && CommonUtil.nullCheck(w9FormData.getCorpTypeW9()).equalsIgnoreCase("I")) {
                if (CommonUtil.nullCheck(w9FormData.getIsIRSReceived()) == 1) {
                    eorEmployeeDataDto.setEmployeeStatus("P");
                    if (eorEmployeeDataDto.getCorpType().equalsIgnoreCase("I") && CommonUtil.nullCheck(w9FormData.getCorpTypeW9()).equalsIgnoreCase("I")) {
                        eorEmployeeDataDto.setCorpType(null);
                    }
                } else if (CommonUtil.nullCheck(w9FormData.getIsIRSReceived()) == 0) {
                    batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: Creating W2 draft employee, no IRS form received." + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                    String isDraft = "D";
//		    			 i9FormData.setEmployeeStatus("D");
//			    		 employeeFormDataDto.setI9FormDto(i9FormData);
                    this.createEmployee(employeeFormDataDto, i9PayrollInput, isDraft);
                    return;
                }
            } else if (w9FormData.getCorpTypeCombined().equalsIgnoreCase("P") || w9FormData.getCorpTypeCombined().equalsIgnoreCase("K")) {
                if (w9FormData.getIs1065TRFReceived() == 1) {
                    eorEmployeeDataDto.setEmployeeStatus("P");
                } else if (w9FormData.getIs1065TRFReceived() == 0) {
                    batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: Creating W2 draft employee, no 1065TRF form received " + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                    String isDraft = "D";
//		    			 i9FormData.setEmployeeStatus("D");
//			    		 employeeFormDataDto.setI9FormDto(i9FormData);
                    this.createEmployee(employeeFormDataDto, i9PayrollInput, isDraft);
                    return;
                }
            } else if (!Pattern.matches("C|S|L|K|P", w9FormData.getCorpTypeCombined())) {
                batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: Invalid Corp Type" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                return;
            }
            eorEmployeeDataDto.setIsFMSRequest(1);
            eorEmployeeDataDto.setSsn(w9FormData.getSsn());
            eorEmployeeDataDto.setEorId(w9FormData.getEorId());
            eorEmployeeDataDto.setCitizenStatus(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCitizenStatus())) ? "" : i9FormData.getCitizenStatus());
            eorEmployeeDataDto.setBirthDate(emptyString.equals(CommonUtil.nullCheck(i9FormData.getBirthDate())) ? "" : i9FormData.getBirthDate());
            eorEmployeeDataDto.setEmail(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEmail())) ? "" : i9FormData.getEmail());
            eorEmployeeDataDto.setPhone1(emptyString.equals(CommonUtil.nullCheck(i9FormData.getPhone1())) ? "" : i9FormData.getPhone1());
            eorEmployeeDataDto.setPhone2(emptyString.equals(CommonUtil.nullCheck(i9FormData.getPhone2())) ? "" : i9FormData.getPhone2());
            eorEmployeeDataDto.setEmployeeType(emptyString.equals(CommonUtil.nullCheck(w9FormData.getEmployeeType())) ? "CORP" : w9FormData.getEmployeeType());
            eorEmployeeDataDto.setEmployeeTypeId(CommonUtil.nullCheck(w9FormData.getEmployeeTypeId()) == 0 ? 2 : w9FormData.getEmployeeTypeId());
            eorEmployeeDataDto.setEorHireDate(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEorHireDate())) ? effectiveDate : i9FormData.getEorHireDate());
            eorEmployeeDataDto.setFirstName(w9FormData.getFirstName().toUpperCase());
            eorEmployeeDataDto.setMiddleInitial(w9FormData.getMiddleInitial().toUpperCase());
            eorEmployeeDataDto.setLastName(w9FormData.getLastName().toUpperCase());
            eorEmployeeDataDto.setGender(emptyString.equals(CommonUtil.nullCheck(i9FormData.getGender())) ? "N" : i9FormData.getGender());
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
            if (CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).length() > 2) {
                String iso = eorEmployeeDao.getIsoByCountry(eorEmployeeDataDto.getpCountry());
                if (iso != null) {
                    eorEmployeeDataDto.setpCountry(iso);
                }
            }
            if (emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine1())) ||
                    emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getpCity())) ||
                    emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getpState())) ||
                    emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry())) ||
                    emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getpZip()))) {
                eorEmployeeDataDto.setEmployeeStatus("P");
                batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: CORP employee status changed to pending due to incomplete I9 address" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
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
                        List<Map<String, Object>> eorEmployeeAddressDetails = eorEmployeeService.getEorEmployeeDetailsForAutomation(eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getLastName(), eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEmployeeTypeId(), eorEmployeeDataDto.getpAddressLine1(), eorEmployeeDataDto.getpCity(), eorEmployeeDataDto.getpState(), eorEmployeeDataDto.getpZip(), eorEmployeeDataDto.getpCountry());
                        if(eorEmployeeAddressDetails != null && eorEmployeeAddressDetails.size() > 0) {
                           batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: Possible duplicate to be verified (same address)" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                           return;
                        }
                    } else if (!avd.isGeoCoded()) {
                        eorEmployeeDataDto.setEmployeeStatus("P");
                    }
                }else{
                    List<Map<String, Object>> eorEmployeeAddressDetails = eorEmployeeService.getEorEmployeeDetailsForAutomation(eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getLastName(), eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEmployeeTypeId(), eorEmployeeDataDto.getpAddressLine1(), eorEmployeeDataDto.getpCity(), eorEmployeeDataDto.getpState(), eorEmployeeDataDto.getpZip(), eorEmployeeDataDto.getpCountry());
                    if(eorEmployeeAddressDetails != null && eorEmployeeAddressDetails.size() > 0) {
                        batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: Possible duplicate to be verified " + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                        return;
                    }
                }
            } catch (Exception e) {
                // TODO: handle exception
                eorEmployeeDataDto.setEmployeeStatus("P");
            }
            eorEmployeeDataDto.setIsW9Received(1);
            eorEmployeeDataDto.setLastW9VerifiedDate(effectiveDate);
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
                eorEmployeeCorporationDto.setAddress1(emptyString.equals(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress1())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress1());
                eorEmployeeCorporationDto.setAddress2(emptyString.equals(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress2())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress2());
                eorEmployeeCorporationDto.setCity(emptyString.equals(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getCity())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getCity());
                eorEmployeeCorporationDto.setState(emptyString.equals(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getState())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getState());
                eorEmployeeCorporationDto.setCountry(w9FormData.getOnboardingEorEmployeeCorporationDto().getCountry());
                eorEmployeeCorporationDto.setZip(emptyString.equals(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getZip())) ? "" : w9FormData.getOnboardingEorEmployeeCorporationDto().getZip());
                if (emptyString.equalsIgnoreCase(eorEmployeeCorporationDto.getAddress1())
                        || emptyString.equalsIgnoreCase(eorEmployeeCorporationDto.getState())
                        || emptyString.equalsIgnoreCase(eorEmployeeCorporationDto.getCity())
                        || emptyString.equalsIgnoreCase(eorEmployeeCorporationDto.getZip())) {
                    eorEmployeeDataDto.setEmployeeStatus("P");
                    batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: W9 employee status changed to pending due to incomplete CORP address" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                }
                eorEmployeeCorporationDto.setEorEmployeeCorporationStateDtoList(w9FormData.getOnboardingEorEmployeeCorporationDto().getEorEmployeeCorporationStateDtoList());
                eorEmployeeCorporationDto.setUpdateUser(w9FormData.getUpdateUser());
                eorEmployeeCorporationDto.setIsSameAsMailingAddress(0);
                eorEmployeeCorporationDto.setIsSameAsPermanentAddress(0);
                eorEmployeeDataDto.setEorEmployeeCorporationDto(eorEmployeeCorporationDto);
            } else {
                batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: CORP employee is skipped due to, there was no CORP information provided" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                return;
            }
            if (w9FormData.getIsLOIReceived() == 1) {
                Calendar cal = Calendar.getInstance();
                eorEmployeeDataDto.setLoiUpdateDatetime(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(cal.getTime()));
                eorEmployeeDataDto.setIsLOIReceivedDate(new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime()));
                cal.add(Calendar.YEAR, 1);
                eorEmployeeDataDto.setIsLOIExpiryDate(new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime()));
                eorEmployeeDataDto.setIsLOIReceived(1);
                eorEmployeeDataDto.setIsW9Received(1);
                eorEmployeeDataDto.setLastW9VerifiedDate(effectiveDate);
                eorEmployeeDataDto.setLoiUserId(w9FormData.getUpdateUser().toString());
            }
            try {
                String errorMessage = eorEmployeeService.w9EmployeeValidation(eorEmployeeDataDto);
                if (!emptyString.equals(errorMessage)) {
                    batchDao.saveFileReviewLog(fileInputId, "W9 Create Validation: |" + errorMessage + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                    eorEmployeeDataDto.setEmployeeStatus("P");
                }
                eorEmployeeDataDto.setLastPayrollInputId(w9PayrollInput.getPayrollInputId());
                eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
                batchDao.saveFileReviewLog(fileInputId, "W9 Create Completed:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), "EOR created from Batch - "+batchId);
            } catch (Exception e) {
                // TODO: handle exception
                String errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage();
                w9PayrollInput.setException(errorMessage);
                payrollInputDao.saveOrUpdatePayrollInput(w9PayrollInput, w9FormData.getUpdateUser());
                commonDao.saveAPILog(methodName, "Create W9 Employee", "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage(), w9FormData.getUpdateUser().toString());
            }
        }
    }



    public EorEmployeeDataDto validateCitizenStatus(EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
        logger.info("fmsController -> validateCitizenStatus");
        String citizenStatus = eorEmployeeDao.getCitizenStatusByMasterId(eorEmployeeDataDto.getEorEmployeeMasterId());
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

    public EorEmployeeDataDto i9EmployeeDataMapping(EmployeeFormDataDto employeeFormDataDto, Integer fileInputId) throws Exception {
        logger.info("fmsController -> i9EmployeeDataMapping");
        I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
        //W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
        PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
        String capspayTrackingId = trackingDetailsData == null ? ApplicationConstants.EMPTY_STRING : trackingDetailsData.getCapspayTrackingId() == null ? ApplicationConstants.EMPTY_STRING : trackingDetailsData.getCapspayTrackingId();
        NoteDto noteDto = new NoteDto();
        EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
        DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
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
                eorEmployeeDataDto.setEmail(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEmail())) ? "" : i9FormData.getEmail());
            } else {
                eorEmployeeDataDto.setEmail(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEmail())) ? eorEmployeeDataDto.getEmail() : i9FormData.getEmail());
            }
            if (eorEmployeeDataDtos.isEmpty()) {
                eorEmployeeDataDto.setPhone1(emptyString.equals(CommonUtil.nullCheck(i9FormData.getPhone1())) ? "" : i9FormData.getPhone1());
            } else {
                eorEmployeeDataDto.setPhone1(emptyString.equals(CommonUtil.nullCheck(i9FormData.getPhone1())) ? eorEmployeeDataDto.getPhone1() : i9FormData.getPhone1());
            }
            eorEmployeeDataDto.setCitizenStatus(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCitizenStatus())) ? "" : i9FormData.getCitizenStatus());
            eorEmployeeDataDto.setEmployeeStatus(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEmployeeStatus())) ? "" : i9FormData.getEmployeeStatus());
            eorEmployeeDataDto.setEmployeeType(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEmployeeType())) ? "" : i9FormData.getEmployeeType());
            eorEmployeeDataDto.setEmployeeTypeId(i9FormData.getEmployeeTypeId());
            eorEmployeeDataDto.setEorId(i9FormData.getEorId());
            eorEmployeeDataDto.setGender(emptyString.equals(CommonUtil.nullCheck(i9FormData.getGender())) ? "N" : i9FormData.getGender());
            eorEmployeeDataDto.setIsCompletedI9Received(CommonUtil.nullCheck(i9FormData.getIsCompletedI9Received()) == 0 ? 0 : i9FormData.getIsCompletedI9Received());
            eorEmployeeDataDto.setNraExpiryDate(emptyString.equals(CommonUtil.nullCheck(i9FormData.getNraExpiryDate())) ? "" : i9FormData.getNraExpiryDate());
            eorEmployeeDataDto.setpEffectiveDate(effectiveDate);
            eorEmployeeDataDto.setPhone2(i9FormData.getPhone2());

            eorEmployeeDataDto.setSsn(i9FormData.getSsn());
            eorEmployeeDataDto.setUpdateUser(i9FormData.getUpdateUser());
            eorEmployeeDataDto.setDeleted(0);
            //Checking Country, if Country length is greater than 2
            if (CommonUtil.nullCheck(i9FormData.getCountry()).length() > 2) {
                String iso = eorEmployeeDao.getIsoByCountry(i9FormData.getCountry());
                if (iso != null) {
                    i9FormData.setCountry(iso);
                }
            }
            //default fed w4 setup
            if (eorEmployeeDataDtos.isEmpty()) {
                eorEmployeeDataDto.setFirstName(emptyString.equals(CommonUtil.nullCheck(i9FormData.getFirstName())) ? "" : i9FormData.getFirstName().toUpperCase());
                eorEmployeeDataDto.setMiddleInitial(emptyString.equals(CommonUtil.nullCheck(i9FormData.getMiddleInitial())) ? "" : i9FormData.getMiddleInitial().toUpperCase());
                eorEmployeeDataDto.setLastName(emptyString.equals(CommonUtil.nullCheck(i9FormData.getLastName())) ? "" : i9FormData.getLastName().toUpperCase());
                eorEmployeeDataDto.setBirthDate(emptyString.equals(CommonUtil.nullCheck(i9FormData.getBirthDate())) ? "" : i9FormData.getBirthDate());
                eorEmployeeDataDto.setEorHireDate(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEorHireDate())) ? effectiveDate : i9FormData.getEorHireDate());
                eorEmployeeDataDto.setPayFrequency(emptyString.equals(CommonUtil.nullCheck(i9FormData.getPayFrequency())) ? "W" : i9FormData.getPayFrequency());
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
                eorEmployeeDataDto.setSource(emptyString.equals(CommonUtil.nullCheck(i9FormData.getSource())) ? "" : i9FormData.getSource());
                if (!emptyString.equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getAddressLine1())) ||
                        !emptyString.equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getCity())) ||
                        !emptyString.equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getState())) ||
                        !emptyString.equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getCountry())) ||
                        !emptyString.equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getZip()))) {
                    eorEmployeeDataDto.setpAddressLine1(emptyString.equals(CommonUtil.nullCheck(i9FormData.getAddressLine1())) ? "" : i9FormData.getAddressLine1());
                    eorEmployeeDataDto.setpAddressLine2(emptyString.equals(CommonUtil.nullCheck(i9FormData.getAddressLine2())) ? "" : i9FormData.getAddressLine2());
                    eorEmployeeDataDto.setpAddressType("P");
                    eorEmployeeDataDto.setpCity(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCity())) ? "" : i9FormData.getCity());
                    eorEmployeeDataDto.setpCountry(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCountry())) ? "" : i9FormData.getCountry());
                    eorEmployeeDataDto.setpState(emptyString.equals(CommonUtil.nullCheck(i9FormData.getState())) ? "" : i9FormData.getState());
                    eorEmployeeDataDto.setpZip(emptyString.equals(CommonUtil.nullCheck(i9FormData.getZip())) ? "" : i9FormData.getZip());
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
                    errMsg = eorEmployeeService.i9EmployeeValidation(eorEmployeeDataDto);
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
                            List<Map<String, Object>> eorEmployeeDetails = eorEmployeeService.getEorEmployeeDetailsForAutomation(eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getLastName(), eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEmployeeTypeId(), eorEmployeeDataDto.getpAddressLine1(), eorEmployeeDataDto.getpCity(), eorEmployeeDataDto.getpState(), eorEmployeeDataDto.getpZip(), eorEmployeeDataDto.getpCountry());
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
                        List<Map<String, Object>> eorEmployeeDetails = eorEmployeeService.getEorEmployeeDetailsForAutomation(eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getLastName(), eorEmployeeDataDto.getFirstName(), eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEmployeeTypeId(), eorEmployeeDataDto.getpAddressLine1(), eorEmployeeDataDto.getpCity(), eorEmployeeDataDto.getpState(), eorEmployeeDataDto.getpZip(), eorEmployeeDataDto.getpCountry());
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
                String existingSource = eorEmployeeDataDto.getSource();
                eorEmployeeDataDto.setSource(emptyString.equals(CommonUtil.nullCheck(i9FormData.getSource())) ? "" : i9FormData.getSource());
                eorEmployeeDataDto.setPayFrequency(emptyString.equals(CommonUtil.nullCheck(i9FormData.getPayFrequency())) ? eorEmployeeDataDto.getPayFrequency() : i9FormData.getPayFrequency());
                if (!eorEmployeeDataDto.getSource().equals("TTCO")) {
                    eorEmployeeDataDto.setEorHireDate(emptyString.equals(CommonUtil.nullCheck(i9FormData.getEorHireDate())) ? effectiveDate : i9FormData.getEorHireDate());
                }
                if (!eorEmployeeDataDto.getSource().equals("IPCP")) {
                    eorEmployeeDataDto.setFirstName(emptyString.equals(CommonUtil.nullCheck(i9FormData.getFirstName())) ? "" : i9FormData.getFirstName().toUpperCase());
                    eorEmployeeDataDto.setMiddleInitial(emptyString.equals(CommonUtil.nullCheck(i9FormData.getMiddleInitial())) ? "" : i9FormData.getMiddleInitial().toUpperCase());
                    eorEmployeeDataDto.setLastName(emptyString.equals(CommonUtil.nullCheck(i9FormData.getLastName())) ? "" : i9FormData.getLastName().toUpperCase());
                    eorEmployeeDataDto.setBirthDate(emptyString.equals(CommonUtil.nullCheck(i9FormData.getBirthDate())) ? eorEmployeeDataDto.getBirthDate() : i9FormData.getBirthDate());
                } else if (eorEmployeeDataDto.getSource().equals("IPCP")) {
                    if (!CommonUtil.nullCheck(eorEmployeeDataDto.getFirstName()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getFirstName()))) {
                        errorMessage += "From I9 in Batch " + capspayTrackingId + " | 'First Name' field is not matching";
                    }
                    if (!CommonUtil.nullCheck(eorEmployeeDataDto.getMiddleInitial()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getMiddleInitial()))) {
                        errorMessage += errorMessage.length() > 0 ? " | 'Middle Initial' field is not matching'" : "From I9 in Batch " + capspayTrackingId + " | 'Middle Initial' field is not matching";
                    }
                    if (!CommonUtil.nullCheck(eorEmployeeDataDto.getLastName()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getLastName()))) {
                        errorMessage += errorMessage.length() > 0 ? " | 'Last Name' field is not matching" : "From I9 in Batch " + capspayTrackingId + " | 'Last Name' field is not matching";
                    }
                    if (!eorEmployeeDataDto.getBirthDate().equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getBirthDate()))) {
                        errorMessage += errorMessage.length() > 0 ? " | 'Birth Date' field is not matching" : "From I9 in Batch " + capspayTrackingId + " | 'Birth Date' field is not matching";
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
                if (CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine1()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getAddressLine1()))
                        && CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine2()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getAddressLine2()))
                        && CommonUtil.nullCheck(eorEmployeeDataDto.getpCity()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getCity()))
                        && CommonUtil.nullCheck(eorEmployeeDataDto.getpState()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getState()))
                        && CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getCountry()))) {
                    if (CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase("US")) {
                        if ((CommonUtil.nullCheck(eorEmployeeDataDto.getpZip()).substring(0, 5)).equals(CommonUtil.nullCheck(i9FormData.getZip()))) {
                            eorEmployeeDataDto.setPermanentAddressIsLatest(0);
                        }
                    } else if (CommonUtil.nullCheck(eorEmployeeDataDto.getpZip()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getZip()))) {
                        eorEmployeeDataDto.setPermanentAddressIsLatest(0);
                    }
                } else {
                    eorEmployeeDataDto.setpAddressLine1(emptyString.equals(CommonUtil.nullCheck(i9FormData.getAddressLine1())) ? "" : i9FormData.getAddressLine1());
                    eorEmployeeDataDto.setpAddressLine2(emptyString.equals(CommonUtil.nullCheck(i9FormData.getAddressLine2())) ? "" : i9FormData.getAddressLine2());
                    eorEmployeeDataDto.setpAddressType("P");
                    eorEmployeeDataDto.setpCity(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCity())) ? "" : i9FormData.getCity());
                    eorEmployeeDataDto.setpCountry(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCountry())) ? "" : i9FormData.getCountry());
                    eorEmployeeDataDto.setpState(emptyString.equals(CommonUtil.nullCheck(i9FormData.getState())) ? "" : i9FormData.getState());
                    eorEmployeeDataDto.setpZip(emptyString.equals(CommonUtil.nullCheck(i9FormData.getZip())) ? "" : i9FormData.getZip());
                    eorEmployeeDataDto.setPermanentAddressIsLatest(1);
                    checkAddressFlag = 1;
                }
                //Checking I9 Employee Validation
                if (i9FormData != null) {
                    errMsg = eorEmployeeService.i9EmployeeValidation(eorEmployeeDataDto);
                }
                if (!emptyString.equals(errMsg.trim())) {
                    if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D")) {
                        eorEmployeeDataDto.setIsCompletedI9Received(0);
                        eorEmployeeDataDto.setMessage(errMsg);
                    } else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A")) {
                        //throw new Exception("Validation Failed : " + errMsg + " | " + capspayTrackingId + " | I9-A");
                        eorEmployeeDataDto.setMessage(errMsg);
                    }
                }
                if(emptyString.equals(errMsg.trim()) && checkAddressFlag == 1){
                    String noteMsg = CommonUtil.nullCheck(i9FormData.getSource()).equalsIgnoreCase("IPCP") ? "The Address has been modified by " +i9FormData.getSource()+" in the batch : " + capspayTrackingId : "The Address has been modified by " +i9FormData.getSource();
                    this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), noteMsg);
                }
                if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D")) {
                    eorEmployeeDataDto.setIsCompletedI9Received(0);
                } else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A")) {
                    eorEmployeeDataDto.setIsCompletedI9Received(1);
                }
            }
        }
        return eorEmployeeDataDto;
    }

    public EorEmployeeDataDto w4EmployeeDataMapping(EmployeeFormDataDto employeeFormDataDto, Integer fileInputId, String employeeFormType, Long payrollInputId) throws Exception {
        logger.info("fmsController -> w4EmployeeDataMapping");
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
        W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
        EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
        NoteDto noteDto = new NoteDto();
        PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
        String capspayTrackingId = trackingDetailsData == null ? ApplicationConstants.EMPTY_STRING : trackingDetailsData.getCapspayTrackingId() == null ? ApplicationConstants.EMPTY_STRING : trackingDetailsData.getCapspayTrackingId();
        DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
        // Get the date today using Calendar object.
        Date today = Calendar.getInstance().getTime();
        String effectiveDate = df.format(today);
        String errMsg = ApplicationConstants.EMPTY_STRING, emptyString = ApplicationConstants.EMPTY_STRING;
        String chkLengthSSN = CommonUtil.nullCheck(w4FormData.getSsn()).length() < 9 ? CommonUtil.nullCheck(w4FormData.getSsn()) : w4FormData.getSsn().substring(5, 9);
        errMsg = CommonUtil.checkSSNIsValidOrNot(w4FormData.getSsn());
        if (!emptyString.equals(errMsg.trim())) {
            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : " + errMsg + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + w4FormData.getLastName() + " | " + "FirstName : " + w4FormData.getFirstName(), Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), w4FormData.getUpdateUser());
            }
            commonDao.saveAPILog(methodName, "W4_Employee", errMsg + w4FormData.getEorEmployeeId(), w4FormData.getUpdateUser().toString());
            throw new Exception(errMsg);
        }
        if (i9FormData != null && w4FormData != null) {
            if (!CommonUtil.nullCheck(i9FormData.getSsn()).equals(CommonUtil.nullCheck(w4FormData.getSsn()))) {
                commonDao.saveAPILog(methodName, "W4_Employee", "I9 & W4 SSN Not Matched: " + i9FormData.getEorEmployeeId(), i9FormData.getUpdateUser().toString());
                throw new Exception("I9 & W4 SSN Not Matched");
            }
        }
        // Checking Country from Sys_Iso_Country table
        if (CommonUtil.nullCheck(w4FormData.getCountry()).length() > 2) {
            String iso = eorEmployeeDao.getIsoByCountry(w4FormData.getCountry());
            if (iso != null) {
                w4FormData.setCountry(iso);
            }
        }
        try {
            List<EorEmployeeDataDto> eorEmployeeDataDtos = getFindEmployeeDetailsByParams(w4FormData.getEorId(), w4FormData.getSsn(), w4FormData.getEmployeeTypeId());
            if (!eorEmployeeDataDtos.isEmpty()) {
                EorEmployeeDataDto eorEmployeeData = eorEmployeeDataDtos.get(0);
                BeanUtils.copyProperties(eorEmployeeData, eorEmployeeDataDto);
            }

            if (!eorEmployeeDataDtos.isEmpty()) {
                // Checking IsSameAsPermanentAddress for Mailing Address
                // Checking IsSameAsPermanentAddress for Mailing Address
                commonDao.saveAPILog(methodName, "Update_W4_Employee", "Updating mailing address :"+CommonUtil.nullCheck(w4FormData.getIsSameAsPermanentAddress())+" &&&& "+eorEmployeeDataDto.getMailingEorEmployeeAddressId() , CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
                if (CommonUtil.nullCheck(w4FormData.getIsSameAsPermanentAddress()) == 1) {
                    if (eorEmployeeDataDto.getMailingEorEmployeeAddressId() != null) {
                        EorEmployeeMailingAddress mailingAdd = new EorEmployeeMailingAddress();
                        EorEmployeeMailingAddress mailingSameAsPermanentAdd = new EorEmployeeMailingAddress();
                        try {
                                mailingAdd = commonDao.getEntityById(EorEmployeeMailingAddress.class, eorEmployeeDataDto.getMailingEorEmployeeAddressId());
                                mailingAdd.setMailingUpdateDatetime(today);
                                mailingAdd.setMailingUpdateUser(w4FormData.getUpdateUser());
                                mailingAdd.setMailingUpdateCount(CommonUtil.nullCheck(mailingAdd.getMailingUpdateCount()) + 1);
                                mailingAdd.setMailingIsLatest(0);
                                mailingAdd.setLastPayrollInputId(payrollInputId);
                                eorEmployeeService.saveOrUpdateEorEmployeeMailingAddressByAutomation(mailingAdd);
                                commonDao.saveAPILog(methodName, "Update_W4_Employee", "Updating is latest zero to current mailing address :"+CommonUtil.nullCheck(w4FormData.getIsSameAsPermanentAddress())+" &&&& "+eorEmployeeDataDto.getMailingEorEmployeeAddressId()+" &&& **** last payroll inp: "+payrollInputId , CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
                                // creating an inactive mailing address row when  mailing address is Same as permanent address
                                mailingSameAsPermanentAdd.setMailingEorEmployeeId(w4FormData.getEorEmployeeId());
                                mailingSameAsPermanentAdd.setMailingCreateDatetime(today);
                                mailingSameAsPermanentAdd.setMailingAddressLine1(w4FormData.getAddressLine1());
                                mailingSameAsPermanentAdd.setMailingAddressLine2(w4FormData.getAddressLine2());
                                mailingSameAsPermanentAdd.setMailingCity(w4FormData.getCity());
                                mailingSameAsPermanentAdd.setMailingState(w4FormData.getState());
                                mailingSameAsPermanentAdd.setMailingCountry(w4FormData.getCountry());
                                mailingSameAsPermanentAdd.setMailingZip(w4FormData.getZip());
                                mailingSameAsPermanentAdd.setMailingUpdateUser(w4FormData.getUpdateUser());
                                mailingSameAsPermanentAdd.setMailingIsLatest(0);
                                mailingSameAsPermanentAdd.setMailingEffectiveDate(effectiveDate);
                                mailingSameAsPermanentAdd.setMailingDeleted(0);
                                mailingSameAsPermanentAdd.setMailingUpdateDatetime(today);
                                mailingSameAsPermanentAdd.setMailingUpdateCount(1);
                                mailingSameAsPermanentAdd.setMailingAddressType("M");
                                mailingSameAsPermanentAdd.setMailingIsMailingActive(1);
                                mailingSameAsPermanentAdd.setLastPayrollInputId(payrollInputId);
                                eorEmployeeService.saveOrUpdateEorEmployeeMailingAddressByAutomation(mailingSameAsPermanentAdd);
                                commonDao.saveAPILog(methodName, "Update_W4_Employee", "adding new row as mailing address with perminant :"+CommonUtil.nullCheck(w4FormData.getIsSameAsPermanentAddress())+" &&&& "+eorEmployeeDataDto.getMailingEorEmployeeAddressId()+" &&& **** last payroll inp: "+payrollInputId , CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
                            } catch (Exception e) {
                                eorEmployeeDataDto.setMailingAddressIsLatest(0);
                                commonDao.saveAPILog(methodName, "Update_W4_Employee", "Updating mailing address 'is_latest' column | "+e.getMessage() +" | "+ w4FormData.getFirstName() +" | " + w4FormData.getLastName(), CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
                            }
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
                    if (CommonUtil.nullCheck(eorEmployeeDataDto.getMailingAddressLine1()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getAddressLine1()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getMailingAddressLine2()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getAddressLine2()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getMailingCity()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getCity()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getMailingState()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getState()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getMailingCountry()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getCountry()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getMailingZip()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getZip()))) {
                        eorEmployeeDataDto.setMailingAddressIsLatest(0);
                    } else {
                        if (emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingAddressLine1()))
                                && emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingCity()))
                                && emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingState()))
                                && emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingCountry()))
                                && emptyString.equalsIgnoreCase(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingZip()))) {
                            if (CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase("US")) {
                                if (!(CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine1()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getAddressLine1())) &&
                                        CommonUtil.nullCheck(eorEmployeeDataDto.getpCity()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getCity())) &&
                                        CommonUtil.nullCheck(eorEmployeeDataDto.getpState()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getState())) &&
                                        CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getCountry())) &&
                                        CommonUtil.nullCheck(eorEmployeeDataDto.getpZip()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getZip())))) {
                                    eorEmployeeDataDto.setMailingAddressLine1(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine1())) ? "" : w4FormData.getAddressLine1());
                                    eorEmployeeDataDto.setMailingAddressLine2(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine2())) ? "" : w4FormData.getAddressLine2());
                                    eorEmployeeDataDto.setMailingAddressType("M");
                                    eorEmployeeDataDto.setMailingCity(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCity())) ? "" : w4FormData.getCity());
                                    eorEmployeeDataDto.setMailingCountry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCountry())) ? "" : w4FormData.getCountry());
                                    eorEmployeeDataDto.setMailingState(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getState())) ? "" : w4FormData.getState());
                                    eorEmployeeDataDto.setMailingZip(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getZip())) ? "" : w4FormData.getZip());
                                    eorEmployeeDataDto.setMailingIsMailingActive(1);
                                    eorEmployeeDataDto.setMailingAddressIsLatest(1);
                                }
                            } else if (!CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase("US")) {
                                if (!(CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine1()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getAddressLine1())) &&
                                        CommonUtil.nullCheck(eorEmployeeDataDto.getpCity()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getCity())) &&
                                        CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getCountry())) &&
                                        CommonUtil.nullCheck(eorEmployeeDataDto.getpZip()).equalsIgnoreCase(CommonUtil.nullCheck(w4FormData.getZip())))) {
                                    eorEmployeeDataDto.setMailingAddressLine1(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine1())) ? "" : w4FormData.getAddressLine1());
                                    eorEmployeeDataDto.setMailingAddressLine2(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine2())) ? "" : w4FormData.getAddressLine2());
                                    eorEmployeeDataDto.setMailingAddressType("M");
                                    eorEmployeeDataDto.setMailingCity(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCity())) ? "" : w4FormData.getCity());
                                    eorEmployeeDataDto.setMailingCountry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCountry())) ? "" : w4FormData.getCountry());
                                    eorEmployeeDataDto.setMailingState(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getState())) ? "" : w4FormData.getState());
                                    eorEmployeeDataDto.setMailingZip(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getZip())) ? "" : w4FormData.getZip());
                                    eorEmployeeDataDto.setMailingIsMailingActive(1);
                                    eorEmployeeDataDto.setMailingAddressIsLatest(1);
                                }
                            }
                        } else {
                            eorEmployeeDataDto.setMailingAddressLine1(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine1())) ? "" : w4FormData.getAddressLine1());
                            eorEmployeeDataDto.setMailingAddressLine2(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine2())) ? "" : w4FormData.getAddressLine2());
                            eorEmployeeDataDto.setMailingAddressType("M");
                            eorEmployeeDataDto.setMailingCity(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCity())) ? "" : w4FormData.getCity());
                            eorEmployeeDataDto.setMailingCountry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCountry())) ? "" : w4FormData.getCountry());
                            eorEmployeeDataDto.setMailingState(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getState())) ? "" : w4FormData.getState());
                            eorEmployeeDataDto.setMailingZip(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getZip())) ? "" : w4FormData.getZip());
                            eorEmployeeDataDto.setMailingIsMailingActive(1);
                            eorEmployeeDataDto.setMailingAddressIsLatest(1);
                        }
                    }
                }
                // Checking IRS Lock for updating W4 Fed
                if (CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalIsIrsStatusLock()) != 1) {
                    // Comparing Existing With Payload Values For W4Federal
                    if (CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalFilingStatus()).equals(CommonUtil.nullCheck(w4FormData.getFilingStatus()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalExtraWithholding()).equals(CommonUtil.nullCheck(w4FormData.getExtraWithholding()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalIsMultipleJobs()).equals(CommonUtil.nullCheck(w4FormData.getIsMultipleJobs()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalDependentAmounts()).equals(CommonUtil.nullCheck(w4FormData.getDependentAmounts()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalOtherIncome()).equals(CommonUtil.nullCheck(w4FormData.getOtherIncome()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalDeductions()).equals(CommonUtil.nullCheck(w4FormData.getDeductions()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalIsFwtExempt()).equals(CommonUtil.nullCheck(w4FormData.getIsFwtExempt()))
                            && CommonUtil.nullCheck(eorEmployeeDataDto.getCurrentW4FederalExemptExpiry()).equals(CommonUtil.nullCheck(w4FormData.getExemptExpiry()))) {
                        eorEmployeeDataDto.setCurrentW4FederalIsLatest(0);
                    } else {
                        eorEmployeeDataDto.setCurrentW4FederalFilingStatus(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getFilingStatus())) ? eorEmployeeDataDto.getCurrentW4FederalFilingStatus() : w4FormData.getFilingStatus());
                        if (w4FormData.getEmployeeTypeId().equals(3)) {
                            eorEmployeeDataDto.setCurrentW4FederalFilingStatus("4");
                        }
                        eorEmployeeDataDto.setCurrentW4FederalExtraWithholding(CommonUtil.nullCheck(w4FormData.getExtraWithholding()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getExtraWithholding());
                        eorEmployeeDataDto.setCurrentW4FederalIsMultipleJobs(CommonUtil.nullCheck(w4FormData.getIsMultipleJobs()) == 0 ? 0 : w4FormData.getIsMultipleJobs());
                        eorEmployeeDataDto.setCurrentW4FederalDependentAmounts(CommonUtil.nullCheck(w4FormData.getDependentAmounts()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getDependentAmounts());
                        eorEmployeeDataDto.setCurrentW4FederalOtherIncome(CommonUtil.nullCheck(w4FormData.getOtherIncome()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getOtherIncome());
                        eorEmployeeDataDto.setCurrentW4FederalDeductions(CommonUtil.nullCheck(w4FormData.getDeductions()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getDeductions());
                        eorEmployeeDataDto.setCurrentW4FederalIsFwtExempt(CommonUtil.nullCheck(w4FormData.getIsFwtExempt()) == 0 ? 0 : w4FormData.getIsFwtExempt());
                        eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getExemptExpiry())) ? "" : w4FormData.getExemptExpiry());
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
                    String noteMsg = "Received Fed W4 update through onboarding automation batch : |'" + capspayTrackingId + "'|- Not updated due to Locked IRS status.";
                    this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, w4FormData.getUpdateUser(), noteMsg);
                }
                // Setting Existing source without changing the source CPAY - 1575
                eorEmployeeDataDto.setSource(eorEmployeeDataDto.getSource());
                eorEmployeeDataDto.setUpdateUser(CommonUtil.nullCheck(w4FormData.getUpdateUser()));
                //W4 Employee Validation
                errMsg = eorEmployeeService.w4EmployeeValidation(eorEmployeeDataDto);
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
            // TODO: handle exception
            if (e.getMessage().contains("SSN")) {
                commonDao.saveAPILog(methodName, "Create_W4_Employee", e.getMessage() + w4FormData.getFirstName() + w4FormData.getLastName(), CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
                if (w4FormData.getEmployeeTypeId().equals(3)) {
                    eorEmployeeDataDto.setCurrentW4FederalFilingStatus("4");
                }
                if (w4FormData != null) {
                    eorEmployeeDataDto.setIsFMSRequest(1);
                    eorEmployeeDataDto.setSsn(w4FormData.getSsn());
                    eorEmployeeDataDto.setEmployeeStatus("D");
                    eorEmployeeDataDto.setPayFrequency("W");
                    eorEmployeeDataDto.setEmployeeType(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getEmployeeType())) ? "" : w4FormData.getEmployeeType());
                    eorEmployeeDataDto.setEmployeeTypeId(w4FormData.getEmployeeTypeId());
                    eorEmployeeDataDto.setEorId(w4FormData.getEorId());
                    eorEmployeeDataDto.setFirstName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getFirstName())) ? "" : w4FormData.getFirstName().toUpperCase());
                    eorEmployeeDataDto.setMiddleInitial(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getMiddleInitial())) ? "" : w4FormData.getMiddleInitial().toUpperCase());
                    eorEmployeeDataDto.setLastName(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getLastName())) ? "" : w4FormData.getLastName().toUpperCase());
                    eorEmployeeDataDto.setIsCompletedI9Received(0);
                    if (CommonUtil.nullCheck(w4FormData.getIsSameAsPermanentAddress()) == 0) {
                        eorEmployeeDataDto.setMailingAddressLine1(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine1())) ? "" : w4FormData.getAddressLine1());
                        eorEmployeeDataDto.setMailingAddressLine2(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getAddressLine2())) ? "" : w4FormData.getAddressLine2());
                        eorEmployeeDataDto.setMailingAddressType("M");
                        eorEmployeeDataDto.setMailingCity(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCity())) ? "" : w4FormData.getCity());
                        eorEmployeeDataDto.setMailingCountry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getCountry())) ? "" : w4FormData.getCountry());
                        eorEmployeeDataDto.setMailingZip(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getZip())) ? "" : w4FormData.getZip());
                        eorEmployeeDataDto.setMailingState(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getState())) ? "" : w4FormData.getState());
                        eorEmployeeDataDto.setMailingIsMailingActive(1);
                        eorEmployeeDataDto.setMailingAddressIsLatest(1);
                    } else {
                        eorEmployeeDataDto.setMailingAddressIsLatest(0);
                    }
                    eorEmployeeDataDto.setSource(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getSource())) ? "" : w4FormData.getSource());
                    eorEmployeeDataDto.setUpdateUser(w4FormData.getUpdateUser());
                    eorEmployeeDataDto.setDeleted(0);
                    eorEmployeeDataDto.setCurrentW4FederalFilingStatus(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getFilingStatus())) ? "" : w4FormData.getFilingStatus());
                    eorEmployeeDataDto.setCurrentW4FederalExtraWithholding(CommonUtil.nullCheck(w4FormData.getExtraWithholding()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getExtraWithholding());
                    eorEmployeeDataDto.setCurrentW4FederalIsMultipleJobs(CommonUtil.nullCheck(w4FormData.getIsMultipleJobs()) == 0 ? 0 : w4FormData.getIsMultipleJobs());
                    eorEmployeeDataDto.setCurrentW4FederalDependentAmounts(CommonUtil.nullCheck(w4FormData.getDependentAmounts()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getDependentAmounts());
                    eorEmployeeDataDto.setCurrentW4FederalOtherIncome(CommonUtil.nullCheck(w4FormData.getOtherIncome()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getOtherIncome());
                    eorEmployeeDataDto.setCurrentW4FederalDeductions(CommonUtil.nullCheck(w4FormData.getDeductions()) == BigDecimal.ZERO ? BigDecimal.ZERO : w4FormData.getDeductions());
                    eorEmployeeDataDto.setCurrentW4FederalIsFwtExempt(CommonUtil.nullCheck(w4FormData.getIsFwtExempt()) == 0 ? 0 : w4FormData.getIsFwtExempt());
                    eorEmployeeDataDto.setCurrentW4FederalExemptExpiry(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getExemptExpiry())) ? "" : w4FormData.getExemptExpiry());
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
                    errMsg = eorEmployeeService.w4EmployeeValidation(eorEmployeeDataDto);
                    if (!ApplicationConstants.EMPTY_STRING.equals(errMsg.trim())) {
                        eorEmployeeDataDto.setIsCompletedI9Received(0);
                        eorEmployeeDataDto.setMessage(errMsg);
                    }
                }
            } else if (e.getMessage().contains("Not able to geocode address for W4")) {
                commonDao.saveAPILog(methodName, "Update_W4_Employee", e.getMessage() +" | "+ w4FormData.getEorEmployeeId(), CommonUtil.nullCheck(w4FormData.getUpdateUser()).toString());
                throw new Exception(e.getMessage());
            }
        }
        return eorEmployeeDataDto;
    }

    @RequestMapping(value = "/fmsController/getCountryList", method = RequestMethod.GET, headers = "Accept=application/json")
    public @ResponseBody List<Country> getCountryList(@RequestParam String country) {
        List<Country> countryList = new ArrayList<Country>();
        try {
            countryList = commonDao.getCountryListByName(CommonUtil.nullCheck(country));
        } catch (Exception e) {
            logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
            throw e;
        }
        return countryList;
    }

    /* #16325 - POST API to get EOR details by params
     * #16341 - accept JSON request
     */
    @RequestMapping(value = "/fmsController/getSearchEmployeeDetailsByParams", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    List<EorEmployeeDataDto> getSearchEmployeeDetailsByParams(@RequestBody SearchEmployeeDetailsDto searchEmployeeDetailsDto) throws Exception {
    	logger.info("FMS Controller -> getSearchEmployeeDetailsByParams");
	    String ssn = searchEmployeeDetailsDto.getSsn();
	    String firstName = searchEmployeeDetailsDto.getFirstName();
	    String lastName = searchEmployeeDetailsDto.getLastName();
	    String last4SSN = searchEmployeeDetailsDto.getLast4SSN();
	    ssn = escapeHtml(ssn);
	    ssn = unescapeHtml(ssn);
	    firstName = escapeHtml(firstName);
	    lastName = escapeHtml(lastName);
	    last4SSN = escapeHtml(last4SSN);
	    Integer eorEmployeeId = 0;
	    List<EorEmployeeDataDto> eorEmployeeDataDtos = null;
	    EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
	    if (CommonUtil.nullCheck(searchEmployeeDetailsDto.getEorId()) == 0) {
	        throw new Exception("'eorId' is a required field");
	    }else if(CommonUtil.nullCheck(searchEmployeeDetailsDto.getEmployeeTypeId()) == 0) {
	        throw new Exception("'employeeTypeId' is a required field");
	    }else if(!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(searchEmployeeDetailsDto.getfEIN())) && searchEmployeeDetailsDto.getEmployeeTypeId() == 1) {
	        throw new Exception("'employeeTypeId' does not match for FEIN");
	    }
	    if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(ssn))) {
	        List<String> checkSsn = new ArrayList<String>();
	        checkSsn = eorEmployeeService.getEmployeeSSNByDetails(last4SSN, firstName, lastName, searchEmployeeDetailsDto.getEmployeeTypeId(), searchEmployeeDetailsDto.getEorId(), searchEmployeeDetailsDto.getfEIN());
	        if (checkSsn == null || checkSsn.size() == 0) {
	            throw new Exception("No employee data was found with the given details.");
	        }else if(checkSsn.size() > 1) {
	        	throw new Exception("There are more than one employee with the same details.");
	        }
	        else {
	            ssn = checkSsn.get(0);
	        }
	    }
	    if (!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(ssn))) {
	        eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(ssn, searchEmployeeDetailsDto.getEorId(), searchEmployeeDetailsDto.getEmployeeTypeId());
	        if (eorEmpMappingDto != null) {
	            eorEmployeeId = eorEmpMappingDto.getEorEmployeeId();
	            eorEmployeeDataDtos = eorEmployeeService.getEorEmployeeDataDetails(searchEmployeeDetailsDto.getEorId(), eorEmployeeId);
	        } else {
	            throw new Exception(ApplicationConstants.Invalid_SSN);
	        }
	    } else {
	        throw new Exception(ApplicationConstants.Empty_SSN);
	    }
	    return eorEmployeeDataDtos;
   }

    @RequestMapping(value = "/fmsController/getProjectWorkLocationList", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    Map<String, Object> getProjectWorkLocationList(Integer clientId, Integer contractTypeId, Integer isExternalUser) throws Exception {
        Map<String, Object> response = new LinkedHashMap<String, Object>();
        try {
            if (CommonUtil.nullCheck(clientId) == 0)
                throw CommonUtil.invalidParams;
            List<LocationComboDto> locationComboDtoList = new ArrayList<LocationComboDto>();
            isExternalUser = CommonUtil.nullCheck(isExternalUser) == 0 ? 0 : 1;
            locationComboDtoList = this.projectLocationService.getClientWorkLocationList(clientId, contractTypeId, isExternalUser);
            if (locationComboDtoList.isEmpty()) {
                throw new Exception("No Project Work Location found.");
            }
            response.put("isSuccess", 1);
            response.put("projectWorkLocationList", locationComboDtoList);
            response.put("message", "Project Work Location List retrieved successfully.");
        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/fmsController/saveOrUpdateProjectCoordinator", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    List<ProjectCoordinatorResponse> saveOrUpdateProjectCoordinator(@RequestBody ProjectCoordinatorDataDto projectUserList) throws Exception {
        projectUserList = encodeClass(ProjectCoordinatorDataDto.class, projectUserList);
        List<ProjectCoordinatorResponse> responseListVo = new ArrayList<ProjectCoordinatorResponse>();
        ProjectCoordinatorResponse responseVo = new ProjectCoordinatorResponse();
        String methodName = new Throwable().getStackTrace()[0].getMethodName(), source = projectUserList.getSource();
        StringBuilder exceptionErr = new StringBuilder();
        PayrollInput payrollInput = new PayrollInput();
        Gson gson = new Gson();
        String projectUserPayload = gson.toJson(projectUserList);
        payrollInput.setPayrollInput(projectUserPayload);
        payrollInput.setPackageTrackingId(null);
        payrollInput.setChildPackageTrackingId(null);
        payrollInput.setPayrollInputSource(source);
        payrollInput.setPayrollInputType("ProjectCoordinator");
        try {
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, projectUserList.getUpdateUser());

            if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(source))) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid source");
            }
            if (CommonUtil.nullCheck(projectUserList.getProjectId()) == 0) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(projectUserList.getUpdateUser()) == 0) {
                throw CommonUtil.invalidParams;
            }
            if (userService.isExternalUser(projectUserList.getUpdateUser(), null, projectUserList.getProjectId()) == 0) {
                throw new Exception("Invalid User");
            }
            List<SecurityUserDto> projectUser = new ArrayList<SecurityUserDto>();
            for (CoordinatorDto list : projectUserList.getCoordinatorList()) {
                SecurityUserDto user = new SecurityUserDto();
                user.setUpdateUser(projectUserList.getUpdateUser());
                user.setProjectId(projectUserList.getProjectId());
                user.setSource(projectUserList.getSource());
                if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(list.getIsActive() + ""))) {
                    user.setIsActive(1);
                }
                BeanUtils.copyProperties(list, user);
                projectUser.add(user);
            }
            if (projectUser != null && projectUser.size() > 0) {
                if (projectUser.size() > 2) {
                    throw new Exception("Only 2 Project Coordinators are allowed.");
                }
                //Save or Update Project Coordinator
                responseListVo = projectService.saveOrUpdateProjectUser(projectUser);
            } else {
                throw new Exception("Found empty Project Coordinator request.");
            }
        } catch (Exception e) {
            responseVo.setIsSuccess(0);
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);
            responseListVo.add(responseVo);
            responseListVo.get(0).setMessage(e.getLocalizedMessage() != null && !e.getMessage().toString().contains("exception") ? e.getMessage() : ApplicationConstants.INTERNAL_ERROR);
        }
        payrollInput.setPayrollInputSent(new Gson().toJson(responseListVo));
        payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, projectUserList.getUpdateUser());
        return responseListVo;
    }

    @RequestMapping(value = "/fmsController/saveOrUpdateProjectLocation", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    List<ProjectLocationResponse> saveOrUpdateProjectLocation(@RequestBody ProjectLocationDataDto projectLocationDtoList) throws Exception {
        projectLocationDtoList = encodeClass(ProjectLocationDataDto.class, projectLocationDtoList);
        String methodName = new Throwable().getStackTrace()[0].getMethodName(), source = projectLocationDtoList.getSource();
        List<ProjectLocationResponse> responseListVo = new ArrayList<ProjectLocationResponse>();
        PayrollInput payrollInput = new PayrollInput();
        Gson gson = new Gson();
        String step = "CreateProjectLocation";
        StringBuilder exceptionMsg = new StringBuilder();

        String projectLocationPayload = gson.toJson(projectLocationDtoList);
        payrollInput.setPayrollInput(projectLocationPayload);
        payrollInput.setPackageTrackingId(ApplicationConstants.EMPTY_STRING);
        payrollInput.setChildPackageTrackingId(ApplicationConstants.EMPTY_STRING);
        payrollInput.setPayrollInputSource(source);
        payrollInput.setPayrollInputType(step);
        payrollInput.setIsErrored(0);
        payrollInput.setIsProcessed(0);

        payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, projectLocationDtoList.getUpdateUser());

        if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(projectLocationDtoList.getProjectId()) == 0) {
            ProjectLocationResponse responseVo = new ProjectLocationResponse();
            String msg = "";
            if (CommonUtil.nullCheck(projectLocationDtoList.getProjectId()) == 0) {
                msg = CommonUtil.invalidParams.getMessage();
            } else {
                Map<String, Object> projectDetails = new HashMap<String, Object>();
                Integer isActive = null;

                projectDetails = projectDao.checkProjectId(projectLocationDtoList.getProjectId());
                if(projectDetails!=null) {
                    isActive = (Integer) projectDetails.get("isActive");
                }
                if (CommonUtil.nullCheck(isActive) == 0) {
                    msg += msg.length() > 0 ? " | " : "" + "Invalid Project";
                }
            }
            if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(source))) {
                msg += msg.length() > 0 ? " | " : "" + CommonUtil.invalidParams.getMessage();
            }
            if (!SourceUtil.checkSource(source)) {
                msg += msg.length() > 0 ? " | " : "" + "Invalid Source";
            }
            if (userService.isExternalUser(projectLocationDtoList.getUpdateUser(), null, projectLocationDtoList.getProjectId()) == 0) {
                msg += msg.length() > 0 ? " | " : "" + "Invalid User";
            }
            payrollInput.setException(msg);
            responseVo.setIsSuccess(0);
            responseVo.setMessage(msg);
            responseListVo.add(responseVo);
            payrollInput.setPayrollInputSent(new Gson().toJson(responseListVo));
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, projectLocationDtoList.getUpdateUser());
            return responseListVo;
        }
        if ("CapsPayOne".equalsIgnoreCase(CommonUtil.nullCheck(source))) {
            projectLocationDtoList.setIsExternalUser(1);
        }

        if (projectLocationDtoList != null && projectLocationDtoList.getLocationList().size() > 0 && projectLocationDtoList.getLocationList().size() < 5) {
            List<LocationDto> locationList = projectLocationDtoList.getLocationList();
            Map<String, List<LocationDto>> groupedByAttributes = locationList.stream()
                    .collect(Collectors.groupingBy(dto -> dto.getLocationId() + ":" + dto.getZip()));

            Boolean isDuplicateFound = groupedByAttributes.values().stream().anyMatch(list -> list.size() > 1);

            if (isDuplicateFound) {
                ProjectLocationResponse responseVo = new ProjectLocationResponse();
                responseVo.setIsSuccess(0);
                responseVo.setMessage("Duplicate Location found");
                responseListVo.add(responseVo);
                payrollInput.setPayrollInputSent(new Gson().toJson(responseListVo));
                payrollInput.setIsErrored(1);
                payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, projectLocationDtoList.getUpdateUser());
                return responseListVo;
            }
            for (LocationDto projLocationDto : projectLocationDtoList.getLocationList()) {
                ProjectLocationResponse responseVo = new ProjectLocationResponse();
                Integer projectLocationId = 0;
                Integer updateCount = 0;
                Boolean update = false;
                try {
                    ProjectLocationDto pld = new ProjectLocationDto();
                    pld.setIsFMSRequest(1);

                    BeanUtils.copyProperties(projLocationDto, pld);

                    pld.setUpdateUser(projectLocationDtoList.getUpdateUser());
                    pld.setProjectId(projectLocationDtoList.getProjectId());
                    pld.setProjectLocationId(CommonUtil.nullCheck(pld.getProjectLocationId()));
                    pld.setDeleted(CommonUtil.nullCheck(pld.getDeleted()));
                    if (pld.getDeleted() != 1) {
                        Integer isLocationAvailable = projectLocationDao.isLocationAvailable(pld.getProjectId(), pld.getLocationId(), CommonUtil.nullCheck(projectLocationDtoList.getIsExternalUser()));
                        if (CommonUtil.nullCheck(isLocationAvailable) == 0) {
                            throw new Exception("Invalid Location");
                        }
                        String projectCoordinatorValidations = ApplicationConstants.EMPTY_STRING;
                        projectCoordinatorValidations = projectLocationService.projectLocationValidations(pld, CommonUtil.nullCheck(projectLocationDtoList.getIsExternalUser()));
                        if (!ApplicationConstants.EMPTY_STRING.equals(projectCoordinatorValidations)) {
                            throw new Exception(projectCoordinatorValidations);
                        }
                    }
                    if (CommonUtil.nullCheck(pld.getProjectLocationId()) == 0) {
                        Map<String, String> result = projectLocationDao.getProjectLocationId(pld.getProjectId(), pld.getZip(), pld.getLocationId());
                        if (result != null) {
                            projectLocationId = Integer.parseInt(String.valueOf(result.get("projectLocationId")));
                            updateCount = Integer.parseInt(String.valueOf(result.get("updateCount")));
                            pld.setProjectLocationId(projectLocationId);
                            pld.setUpdateCount(updateCount);
                            update = true;
                        }
                    }
                    Integer projectLocationId2 = CommonUtil.nullCheck(pld.getProjectLocationId());

                    if (CommonUtil.nullCheck(projectLocationId) > 0 && pld.getDeleted() != 1) {
                        commonDao.saveAPILog(methodName, step, "Duplicate Zip found" + pld.getLocationId(), pld.getUpdateUser().toString());
                        throw new Exception("Location already exists");
                    } else if (pld.getDeleted() == 1) {
                        if (CommonUtil.nullCheck(pld.getProjectLocationId()) > 0) {
                            Integer isProjectLocationInUse = projectLocationDao.IsProjectLocationInUse(pld.getProjectLocationId(), projectLocationDtoList.getIsExternalUser());
                            if (CommonUtil.nullCheck(isProjectLocationInUse) == 1) {
                                responseVo.setIsInUse(CommonUtil.nullCheck(isProjectLocationInUse));
                                throw new Exception("Location is used in batch");
                            } else {
                                projectLocationDao.deleteProjectLocationDetails(pld.getProjectLocationId(), pld.getDeleted(), pld.getUpdateUser());
                                responseVo.setIsSuccess(1);
                                responseVo.setMessage("Project Location Deleted Succesfully");
                                responseVo.setLocationId(pld.getLocationId());
                                responseVo.setZip(pld.getZip());
                                responseListVo.add(responseVo);
                                continue;
                            }
                        } else {
                            throw new Exception("Location not avaliable");
                        }
                    } else if (CommonUtil.nullCheck(pld.getProjectLocationId()) > 0 && pld.getDeleted() == 0) {
                        Integer isProjectLocationInUse = projectLocationDao.IsProjectLocationInUse(pld.getProjectLocationId(), projectLocationDtoList.getIsExternalUser());
                        ProjectLocation existingProjectLocation = commonDao.getEntityById(ProjectLocation.class, pld.getProjectLocationId());
                        if (CommonUtil.nullCheck(isProjectLocationInUse) == 1 && ((!existingProjectLocation.getCountry().equalsIgnoreCase(pld.getCountry()))
                                || (!CommonUtil.nullCheck(existingProjectLocation.getState()).equalsIgnoreCase(CommonUtil.nullCheck(pld.getState())))
                                || (!CommonUtil.nullCheck(existingProjectLocation.getZip()).equalsIgnoreCase(CommonUtil.nullCheck(pld.getZip())))
                                || (!CommonUtil.nullCheck((existingProjectLocation.getLocationId() + "")).equalsIgnoreCase(CommonUtil.nullCheck(pld.getLocationId() + ""))))) {
                            responseVo.setIsInUse(CommonUtil.nullCheck(isProjectLocationInUse));
                            throw new Exception("Location is used in batch");
                        }
                    }
                    pld = this.projectLocationService.saveOrUpdateProjectLocation(pld);
                    projectLocationId = pld.getProjectLocationId();
                    if (projectLocationId != null && projectLocationId > 0) {
                        Map<String, Object> input = new HashMap<String, Object>();
                        input.put("Project_location_id", projectLocationId);
                        input.put("action", update ? pld.getDeleted() == 1 ? "Delete" : "Update" : "Add");
                        input.put("userId", pld.getUpdateUser());
                        CompletableFuture.runAsync(() -> {
                            try {
                                payrollModificationsNotifierDao.payrollModificationsNotifier(input);
                            } catch (Exception e) {
                                logger.error("Notifications exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
                            }
                        });
                    }
                    payrollInput.setPayrollInputSent(new Gson().toJson(projectLocationDtoList));
                    payrollInput.setIsProcessed(1);
                    payrollInput.setIsErrored(0);
                    payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, projectLocationDtoList.getUpdateUser());
                    if (!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(pld.getMessage()))) {
                        throw new Exception(pld.getMessage());
                    } else {
                        Integer isProjectLocationInUse = projectLocationDao.IsProjectLocationInUse(pld.getProjectLocationId(), projectLocationDtoList.getIsExternalUser());
                        responseVo.setMessage(projectLocationId2 > 0 ? "Project Location Updated Successfully." : "Project Location Added Successfully.");
                        commonDao.saveAPILog(methodName, step, responseVo.getMessage(), projectLocationDtoList.getUpdateUser().toString());
                        responseVo.setIsSuccess(1);
                        responseVo.setLocationId(pld.getLocationId());
                        responseVo.setProjectLocationId(pld.getProjectLocationId());
                        responseVo.setIsInUse(CommonUtil.nullCheck(isProjectLocationInUse));
                        responseVo.setAddress1(pld.getAddress1());
                        responseVo.setCity(pld.getCity());
                        responseVo.setCountry(pld.getCountry());
                        responseVo.setLocationName(pld.getLocationName());
                        responseVo.setLocationCode(pld.getLocationCode());
                        responseVo.setState(pld.getState());
                        responseVo.setZip(pld.getZip());
                        responseListVo.add(responseVo);
                    }
                } catch (Exception e) {
                    payrollInput.setException(ExceptionUtils.getStackTrace(e));
                    payrollInput.setIsErrored(1);
                    payrollInput.setIsProcessed(0);
                    payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, projectLocationDtoList.getUpdateUser());
                    //commonDao.saveAPILog(methodName,source,"Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(), projectLocationDtoList.getUpdateUser().toString());
                    responseVo.setIsSuccess(0);
                    responseVo.setMessage(e.getMessage());
                    responseVo.setLocationId(projLocationDto.getLocationId());
                    responseVo.setZip(projLocationDto.getZip());
                    responseListVo.add(responseVo);
                }
            }
        } else {
            String errMsg = projectLocationDtoList == null ? "Received Empty Payload" : projectLocationDtoList.getLocationList().size() == 0 ? "Received Empty Payload" : "More than 4 locations are not allowed";
            ProjectLocationResponse responseVo = new ProjectLocationResponse();
            payrollInput.setException(errMsg);
            responseVo.setIsSuccess(0);
            responseVo.setMessage(errMsg);
            responseListVo.add(responseVo);
        }
        for (ProjectLocationResponse response : responseListVo) {
            if (response.getIsSuccess() == 0) {
                exceptionMsg.append(response.getMessage()).append( "\n");
            }
        }
        if (exceptionMsg.length() > 0) {
            payrollInput.setException(exceptionMsg.toString());
        }
        payrollInput.setPayrollInputSent(new Gson().toJson(responseListVo));
        payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, projectLocationDtoList.getUpdateUser());
        return responseListVo;
    }

    @RequestMapping(value = "/fmsController/getContractTypeList", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    Map<String, Object> getContractTypeList(@RequestBody Map<String, Object> contractType) throws Exception {
        Map<String, Object> response = new LinkedHashMap<String, Object>();
        List<ContractTypeComboDto> getContractTypeComboList = null;
        ContractTypeParams[] valEnums = ContractTypeParams.values();
        Integer clientId = null;
        Integer projectId = null;

        try {
            validateInputParams(contractType, valEnums);
            try {
                clientId = ((Integer) contractType.get(ContractTypeParams.clientId.toString()));
                if (contractType.containsKey(ContractTypeParams.projectId.toString()) && contractType.get(ContractTypeParams.projectId.toString()) != null){
                    projectId = (Integer) contractType.get(ContractTypeParams.projectId.toString());
                }

            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }

            if (CommonUtil.nullCheck(clientId) == 0) {
                throw CommonUtil.invalidParams;
            }

            getContractTypeComboList = this.contractService.getContractTypeComboList(clientId, projectId);
            if (getContractTypeComboList.isEmpty()) {
                throw new Exception("No Contract Type found.");
            }

            response.put("isSuccess", 1);
            response.put("contractTypeList", getContractTypeComboList);
            response.put("message", "Contract Type List retrieved successfully.");

        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/fmsController/saveOrUpdateBatch", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    BatchResponse saveOrUpdateBatch(@RequestBody BatchDto batchDto) throws Exception {
        batchDto = encodeClass(BatchDto.class, batchDto);
        //logger.info("fmsController -> saveOrUpdateBatch");
        String updateUser = CommonUtil.nullCheck(batchDto.getUpdateUser()) == 0 ? null : batchDto.getUpdateUser().toString();
        ObjectMapper mapper = new ObjectMapper();
        BatchResponse response = new BatchResponse();
        String methodName = new Throwable().getStackTrace()[0].getMethodName(), source = batchDto.getSource();
        String step = "CreateBatch";
        PayrollInput payrollInput = new PayrollInput();
        try {
            if (CommonUtil.nullCheck(batchDto.getBatchId()) > 0) {
                step = "UpdateBatch";
            }
            Gson gson = new Gson();
            String projectLocationPayload = gson.toJson(batchDto);
            payrollInput.setPayrollInput(projectLocationPayload);
            payrollInput.setPackageTrackingId(ApplicationConstants.EMPTY_STRING);
            payrollInput.setChildPackageTrackingId(ApplicationConstants.EMPTY_STRING);
            payrollInput.setPayrollInputSource(source);
            payrollInput.setPayrollInputType(step);
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(0);

            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, batchDto.getUpdateUser());
            batchDto.setPayrollInputId(payrollInput.getPayrollInputId());

            //Batch Validations
            String validationMessage = batchService.batchServiceValidations(batchDto, step);
            if (!ApplicationConstants.EMPTY_STRING.equals(validationMessage)) {
                throw new Exception(validationMessage);
            }
            //Setting Batch Default
            batchDto = batchService.SetBatchDefaults(batchDto, step);
            if (CommonUtil.nullCheck(batchDto.getIsErrored()) == 1) {
                commonDao.saveAPILog(methodName, step, batchDto.getErrorMessage(), updateUser);
                if ("Unclaimed batch already exists for this project".equalsIgnoreCase(batchDto.getErrorMessage())) {
                    response.setIsSuccess(1);
                    response.setMessage(batchDto.getErrorMessage());
                    response.setBatchId(batchDto.getBatchId());
                    payrollInput.setPayrollInputSent(mapper.writeValueAsString(response));
                    payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, batchDto.getUpdateUser());
                    return response;
                }
                throw new Exception(batchDto.getErrorMessage());
            }
            //Save or Update Batch
            batchDto = batchService.saveOrUpdateBatch(batchDto);

            if (batchDto.getMessage() != null) {
                throw new Exception(batchDto.getMessage());
            } else {
                String warnings = ApplicationConstants.EMPTY_STRING;
                if(!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getWarnings()))){
                    warnings = "with warning - "+batchDto.getWarnings();
                }
                String msg = CommonUtil.nullCheck(batchDto.getUpdateCount()) == 0 ? "Batch Created " : "Batch Updated ";
                response.setIsSuccess(1);
                response.setMessage(msg + (ApplicationConstants.EMPTY_STRING.equals(warnings) ? "Successfully" : warnings));
                response.setBatchId(batchDto.getBatchId());
            }
            payrollInput.setPayrollInputSent(mapper.writeValueAsString(response));
            payrollInput.setIsProcessed(1);
            payrollInput.setIsErrored(0);
        } catch (Exception e) {
            response.setIsSuccess(0);
            response.setMessage(e.getMessage() != null && !e.getMessage().toString().contains("exception") ? e.getMessage() : ApplicationConstants.INTERNAL_ERROR);
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);
            payrollInput.setPayrollInputSent(mapper.writeValueAsString(response));
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
        }
        payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, batchDto.getUpdateUser());
        if (response.getIsSuccess() == 1) {
            Map<String, Object> input = new HashMap<String, Object>();
            input.put("batchId", batchDto.getBatchId());
            input.put("action", step.equals("CreateBatch") ? "Add" : "Update");
            CompletableFuture.runAsync(() -> {
                try {
                    payrollModificationsNotifierDao.payrollModificationsNotifier(input);
                } catch (Exception e) {
                    logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
                }
            });
        }
        return response;
    }


    /*
     * @Autowired GtnEorTaxService eorTaxService;
     *
     * @RequestMapping(value = "/fmsController/symmetryTestAPI", method =
     * RequestMethod.POST, headers = "Accept=application/json")
     *
     * @ResponseBody public void uploadBatchFilesToStudioPlus() throws Exception {
     *
     * Boolean vlaue = eorTaxService.symmetryMockTest(); }
     */
    @RequestMapping(value = "/fmsController/getProjectLocationList", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    Map<String, Object> getProjectLocationList(Integer projectId, Integer isExternalUser, String source, Integer projectLocationId) throws Exception {
        Map<String, Object> response = new LinkedHashMap<String, Object>();
        try {
            if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(projectId) == 0) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid source");
            }
            if (SourceUtil.getSourceByValue(7).equalsIgnoreCase(source)) {
                isExternalUser = 1;
            } else {
                isExternalUser = CommonUtil.nullCheck(isExternalUser) == 0 ? 0 : 1;
            }
            if (CommonUtil.nullCheck(projectLocationId) == 0) {
                projectLocationId = null;
            }
            List<ProjectLocationDto> projectLocationDtoList = new ArrayList<ProjectLocationDto>();
            projectLocationDtoList = this.projectLocationDao.getProjectLocationList(projectId, projectLocationId, isExternalUser);
            if (projectLocationDtoList.isEmpty()) {
                throw new Exception("No Project Locations found");
            }
            response.put("isSuccess", 1);
            response.put("projectLocationList", projectLocationDtoList);
            response.put("message", "Project Location List retrieved successfully");
        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/fmsController/getProjectList", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    Map<String, Object> getProjectList(@RequestParam Integer clientId, @RequestParam @Nullable Integer projectId, @RequestParam Integer isExternalUser, String source) throws Exception {
        Map<String, Object> response = new LinkedHashMap<String, Object>();
        try {
            if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(clientId) == 0) {
                throw CommonUtil.invalidParams;
            }
            if ("CapsPayOne".equalsIgnoreCase(source)) {
                isExternalUser = 1;
            } else {
                isExternalUser = CommonUtil.nullCheck(isExternalUser) == 0 ? 0 : 1;
            }
            List<ProjectsSubDto> projectList = null;
            projectList = this.projectDao.projectDtoList(clientId, projectId, isExternalUser);
            if (projectList.isEmpty()) {
                throw new Exception("No Project found");
            }
            response.put("isSuccess", 1);
            response.put("projectList", projectList);
            response.put("message", "Project List retrieved successfully");
        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @SuppressWarnings("unchecked")
    @RequestMapping(value = "/fmsController/testMediaweb", method = RequestMethod.GET, headers = "Accept=application/json")
    @ResponseBody
    public List<BankDTO> getMediawebBankList() throws Exception {
        logger.info("/fmsController/testMediaweb -> getMediaweb");


        //	 List<String> bankdatalist=null;
        List<BankDTO> bandetails = null;
        HttpHeaders headers = new HttpHeaders();

        try {
            //call mediplus authentication
            String cookievalue = mwsAuthentication();

            //call mediplus url by adding cookie
            headers.set("Accept", "*/*");
            headers.set("Cookie", cookievalue);
            HttpEntity<String> entity1 = new HttpEntity<>(headers);
            //   ResponseEntity<List<BankDTO>> response2 = restTemplate.exchange(environment.getProperty("MW_BASE_URL")+URLConstants.MW_Bank_URL,HttpMethod.GET,entity1,new ParameterizedTypeReference<List<BankDTO>>(){});
            //	 bandetails = response2.getBody();

        } catch (Exception e) {
            ExceptionUtils.getStackTrace(e);
        }
        //get result into mediplus dto and return
        return bandetails;
    }

    private String mwsAuthentication() {
        // TODO Auto-generated method stub


        ResponseEntity<String> response1 = null;
        String element2 = null;
        HttpHeaders headers = new HttpHeaders();
        try {
            headers.set("Content-Type", MediaType.APPLICATION_JSON_VALUE);
            headers.set("Accept", MediaType.APPLICATION_JSON_VALUE);
            String input = "{\"username\":\"" + environment.getProperty("MW_USER_NAME") + "\", \"password\":\"" + environment.getProperty("MW_USER_PWD") + "\"}";
            HttpEntity<String> entity = new HttpEntity<>(input, headers);
            // ResponseEntity <String> response1 = restTemplate.exchange(environment.getProperty("MW_BASE_URL")+URLConstants.MW_LOGIN_URL, HttpMethod.POST, entity, String.class);
            Map<String, List<String>> headers1 = response1.getHeaders();
            String cookieheader = "Set-Cookie";
            String cookieheader1 = ".MW_ASPXAUTH";
            List<String> value = null;
            if (headers1.containsKey(cookieheader)) {
                value = headers1.get(cookieheader);
            }
            for (String element : value) {
                if (element.contains(cookieheader1)) {
                    element2 = element;
                    System.out.println(element);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return element2;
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

    @RequestMapping(value = "/fmsController/testConsumerService", method = RequestMethod.POST, headers = "Accept=application/json")
    public void processConsumerByType(@RequestBody TestConsumerInputDto testConsumerInputDto) throws Exception {
        Long invoiceGroupId = null;
        GtnBatchInfoDto batchInfo = new GtnBatchInfoDto();
        PreInvoiceAuditDto preInvoiceAudit = new PreInvoiceAuditDto();
        PreInvoiceBatchDataVO preInvoiceBatchDataVO = new PreInvoiceBatchDataVO();
        //	testConsumerInputDto = gtnService.getDetailsToConsumer(1045355L);
        batchInfo.setInvoiceGroupId(testConsumerInputDto.getInvoiceGroupId());
        batchInfo.setBatchId(testConsumerInputDto.getBatchId());
        batchInfo.setBatchType(testConsumerInputDto.getBatchType());
        batchInfo.setAdjustmentType(testConsumerInputDto.getAdjustmentType());
        batchInfo.setClientId(testConsumerInputDto.getClientId());
        batchInfo.setVoidType(testConsumerInputDto.getVoidType());
        batchInfo.setIsNetReturned(0);
        batchInfo.setEorId(testConsumerInputDto.getEorId());
        preInvoiceAudit.setPensionAdjustment(false);
        preInvoiceAudit.setInvoiceGroupId(testConsumerInputDto.getInvoiceGroupId());
        preInvoiceAudit.setPayDate(testConsumerInputDto.getPayDate());
        preInvoiceAudit.setUpdateUser(0);
        preInvoiceAudit.setStatus(testConsumerInputDto.getStatus());
        preInvoiceBatchDataVO.setBatchInfo(batchInfo);
        preInvoiceBatchDataVO.setIsPensionAdjustment(0);
        preInvoiceBatchDataVO.setUpdatedUser(0);
        preInvoiceBatchDataVO.setResult(preInvoiceAudit);
        String type = testConsumerInputDto.getQueueType();
        if (type.equals(ApplicationConstants.QUEUE_TYPE_GTN)) {
            invoiceGroupId = preInvoiceBatchDataVO.getResult().getInvoiceGroupId();
            gtnCalculationService.updateInvoiceProcesStatus(invoiceGroupId, ProcessTypeEnum.getPrcessTypeStatusByType(ApplicationConstants.QUEUE_TYPE_GTN));
            int isPensionAdjustment = preInvoiceBatchDataVO.getIsPensionAdjustment();
            preInvoiceAuditService.runAfterGtnProcessFromConsumer(preInvoiceBatchDataVO.getBatchInfo(), preInvoiceBatchDataVO.getResult(), preInvoiceBatchDataVO.getUpdatedUser());
            //	consumerProcessService.runInvoice(preInvoiceBatchDataVO.getBatchInfo().getBatchId(), preInvoiceBatchDataVO.getResult(), isPensionAdjustment);
        }
    }

    // @RequestMapping(value = "/fmsController/saveOrUpdateDDByForm", method = RequestMethod.POST, headers = "Accept=application/json")
    public String saveOrUpdateDDByForm(OnboardingEmployeeDirectDepositFormDto onBoardingDirectDepositDto, PayrollInput payrollInput) throws Exception {
        Gson gson = new Gson();
        String errorMessage = "";
        Long batchId = onBoardingDirectDepositDto.getBatchId();
        String ssn = onBoardingDirectDepositDto.getSsn();
        List<OnboardingDirectDepositDetailsDto> onboardingEmployeeDirectDepositDto = onBoardingDirectDepositDto.getDirectDeposits();
        Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(onBoardingDirectDepositDto.getFileReferenceId(), onBoardingDirectDepositDto.getBatchId());

        try {
            //Updating into File Review Log table
            String consolidatedDDPayload = gson.toJson(onBoardingDirectDepositDto);
            payrollInput.setPayrollInputSent(consolidatedDDPayload);
            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, onBoardingDirectDepositDto.getUpdateUser());
            batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.DD_Started.getStatus() + " | " + "SSN : " + ssn.substring(5, 9) + " | " + "LastName : " + onBoardingDirectDepositDto.getLastName() + " | " + "FirstName : " + onBoardingDirectDepositDto.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), onBoardingDirectDepositDto.getUpdateUser());
            if (CommonUtil.nullCheck(onBoardingDirectDepositDto.getIsDirectDepositActive()) == 0) {
                eorEmployeeDao.updatingIsDirectDepositFlag(ssn, onBoardingDirectDepositDto.getEmployeeTypeId(), payrollInput.getPayrollInputId(), onBoardingDirectDepositDto.getIsDirectDepositActive(), onBoardingDirectDepositDto.getSource(), onBoardingDirectDepositDto.getUpdateUser());
                batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.Terminating_DD.getStatus() + " | " + "SSN : " + ssn.substring(5, 9) + " | " + "LastName : " + onBoardingDirectDepositDto.getLastName() + " | " + "FirstName : " + onBoardingDirectDepositDto.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), onBoardingDirectDepositDto.getUpdateUser());
                batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.DD_Completed.getStatus() + " | " + "SSN : " + ssn.substring(5, 9) + " | " + "LastName : " + onBoardingDirectDepositDto.getLastName() + " | " + "FirstName : " + onBoardingDirectDepositDto.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), onBoardingDirectDepositDto.getUpdateUser());
                return errorMessage = ApplicationConstants.Inactivating_DD;
            }
            errorMessage = this.eorEmployeeService.validateOnboardingEorEmployeeDirectDepositData(onBoardingDirectDepositDto);
            if (!ApplicationConstants.EMPTY_STRING.equals(errorMessage)) {
                onBoardingDirectDepositDto.setIsDDSkipped(1);
                String employeeDDDataList = gson.toJson(onBoardingDirectDepositDto);
                payrollInput.setPayrollInputSent(employeeDDDataList);
                payrollInput.setException(errorMessage);
                payrollInputDao.saveOrUpdatePayrollInput(payrollInput, onBoardingDirectDepositDto.getUpdateUser());
                batchDao.saveFileReviewLog(fileInputId, "DD Validation : " + FileStatusEnum.DD_Errored.getStatus() + " due to validation errors : " + errorMessage + " | SSN : " + ssn.substring(5, 9) + " | " + " LastName : " + onBoardingDirectDepositDto.getLastName() + " | " + "FirstName : " + onBoardingDirectDepositDto.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), onBoardingDirectDepositDto.getUpdateUser());
                return errorMessage;
            } else {
                List<OnboardingDirectDepositDetailsDto> sortEorEmployeeDirectDepositList = new ArrayList<OnboardingDirectDepositDetailsDto>();
                for (OnboardingDirectDepositDetailsDto ddSortDto : onboardingEmployeeDirectDepositDto) {
                    sortEorEmployeeDirectDepositList.add(ddSortDto);
                }
                //deleting all the DD records
                eorEmployeeService.deleteEorEmployeeDirectDepositData(ssn, onBoardingDirectDepositDto.getEmployeeTypeId(), onBoardingDirectDepositDto.getUpdateUser(), 0, payrollInput.getPayrollInputId());
                List<OnboardingDirectDepositDetailsDto> eorEmployeeDDDetails = eorEmployeeService.getOnboardingEmployeeDDDetailsBySSN(ssn, onBoardingDirectDepositDto.getEmployeeTypeId());
                if (!eorEmployeeDDDetails.isEmpty()) {
                    List<OnboardingDirectDepositDetailsDto> fmsEorEmployeeDirectDepositList = new ArrayList<OnboardingDirectDepositDetailsDto>();
                    for (int i = 0; i < sortEorEmployeeDirectDepositList.size(); i++) {
                        OnboardingDirectDepositDetailsDto eorEmployeeDirectDeposit = new OnboardingDirectDepositDetailsDto();
                        BeanUtils.copyProperties(sortEorEmployeeDirectDepositList.get(i), eorEmployeeDirectDeposit);
                        eorEmployeeDirectDeposit.setIsFMSRequest(1);
                        eorEmployeeDirectDeposit.setLastPayrollInputId(payrollInput.getPayrollInputId());
                        fmsEorEmployeeDirectDepositList.add(eorEmployeeDirectDeposit);
                    }
                    List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositList = new ArrayList<EorEmployeeDirectDepositDto>();
                    for (OnboardingDirectDepositDetailsDto empId : eorEmployeeDDDetails) {
                        for (OnboardingDirectDepositDetailsDto onboardingDtoList : fmsEorEmployeeDirectDepositList) {
                            EorEmployeeDirectDepositDto eorEmployeeDirectDepositDto = new EorEmployeeDirectDepositDto();
                            onboardingDtoList.setEorEmployeeId(empId.getEorEmployeeId());
                            BeanUtils.copyProperties(onboardingDtoList, eorEmployeeDirectDepositDto);
                            eorEmployeeDirectDepositDto.setUpdateUser(onBoardingDirectDepositDto.getUpdateUser());
                            eorEmployeeDirectDepositList.add(eorEmployeeDirectDepositDto);
                        }
                    }
                    eorEmployeeService.saveOrUpdateEorEmployeeDirectDeposit(eorEmployeeDirectDepositList);
                    eorEmployeeDao.updatingIsDirectDepositFlag(ssn, onBoardingDirectDepositDto.getEmployeeTypeId(), payrollInput.getPayrollInputId(), onBoardingDirectDepositDto.getIsDirectDepositActive(), onBoardingDirectDepositDto.getSource(), onBoardingDirectDepositDto.getUpdateUser());
                    errorMessage = "Direct Deposit information updated successfully";
                    batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.DD_Completed.getStatus() + " | " + "SSN : " + onBoardingDirectDepositDto.getSsn().substring(5, 9) + " | " + "LastName : " + onBoardingDirectDepositDto.getLastName() + " | " + "FirstName : " + onBoardingDirectDepositDto.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), onBoardingDirectDepositDto.getUpdateUser());
                    return errorMessage;
                } else {
                    throw new Exception("Fail, Employee with SSN " + ssn.replace(ssn.substring(0, 5), "XXX-XX-") + " not found");
                }
            }
        } catch (Exception e) {
            errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage();
            batchDao.saveFileReviewLog(fileInputId, FileStatusEnum.DD_Errored.getStatus(), batchId, FileStatusEnum.Batch.getStatus(), onBoardingDirectDepositDto.getUpdateUser());
            payrollInput.setException(errorMessage);
            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, onBoardingDirectDepositDto.getUpdateUser());
            return errorMessage = "Direct Deposit information is unsuccessful";
        }
    }

    @RequestMapping(value = "/fmsController/getTrackingKeyDetailsByParam", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    Map<String, Object> getTrackingKeyDetailsByParam(Integer projectId) throws Exception {
        Map<String, Object> response = new LinkedHashMap<String, Object>();
        TrackingkeysDto trackingKeyDetails = new TrackingkeysDto();
        List<TrackingKey> tklist = new ArrayList<TrackingKey>();
        try {
            if (CommonUtil.nullCheck(projectId) == 0) {
                throw CommonUtil.invalidParams;
            }
            trackingKeyDetails = projectDao.getTrackingKeyDetailsByParam(projectId);
            if (trackingKeyDetails == null) {
                throw new Exception("No Tracking Key Details found for this combination.");
            }
            if (!"".equals(trackingKeyDetails.getTk1().getHeader())) {
                tklist.add(trackingKeyDetails.getTk1());
            }
            if (!"".equals(trackingKeyDetails.getTk2().getHeader())) {
                tklist.add(trackingKeyDetails.getTk2());
            }
            if (!"".equals(trackingKeyDetails.getTk3().getHeader())) {
                tklist.add(trackingKeyDetails.getTk3());
            }
            if (!"".equals(trackingKeyDetails.getTk4().getHeader())) {
                tklist.add(trackingKeyDetails.getTk4());
            }
            if (!"".equals(trackingKeyDetails.getTk5().getHeader())) {
                tklist.add(trackingKeyDetails.getTk5());
            }
            if (!"".equals(trackingKeyDetails.getTk6().getHeader())) {
                tklist.add(trackingKeyDetails.getTk6());
            }
            if (!"".equals(trackingKeyDetails.getTk7().getHeader())) {
                tklist.add(trackingKeyDetails.getTk7());
            }
            if (!"".equals(trackingKeyDetails.getTk8().getHeader())) {
                tklist.add(trackingKeyDetails.getTk8());
            }
            if (!"".equals(trackingKeyDetails.getTk9().getHeader())) {
                tklist.add(trackingKeyDetails.getTk9());
            }
            if (!"".equals(trackingKeyDetails.getTk10().getHeader())) {
                tklist.add(trackingKeyDetails.getTk10());
            }
            response.put("isSuccess", 1);
            response.put("trackingKeyDetails", tklist);
            response.put("message", "Tracking Key Details retrieved successfully ");
        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/fmsController/getProjectEmpolyeeList", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public Map<String, Object> getProjectEmpolyeeList(@RequestBody SearchProjectEmployeeDto searchProjectEmployeeDto) throws Exception {
        Map<String, Object> response = new LinkedHashMap<String, Object>();
        try {
            searchProjectEmployeeDto = encodeClass(SearchProjectEmployeeDto.class, searchProjectEmployeeDto);
            if (CommonUtil.nullCheck(searchProjectEmployeeDto.getClientId()) == 0 || "".equals(CommonUtil.nullCheck(searchProjectEmployeeDto.getSsn()))) {
                throw CommonUtil.invalidParams;
            }
            if (searchProjectEmployeeDto.getSsn().length() != 4 && searchProjectEmployeeDto.getSsn().length() !=9) {
                throw new Exception("Invalid ssn");
            }
            if (CommonUtil.nullCheck(searchProjectEmployeeDto.getProjectId()) == 0) {
                searchProjectEmployeeDto.setProjectId(null);
            }
            List<Map<String, Object>> projectEmpolyeeSerach = projectDao.getProjectEmpolyeeList(searchProjectEmployeeDto);
            if (projectEmpolyeeSerach.isEmpty()) {
                throw new Exception("No Employee found for this combination.");
            }
            response.put("isSuccess", 1);
            response.put("projectEmpolyeeList", projectEmpolyeeSerach);
            response.put("message", "Empolyee List retrieved successfully ");

        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/fmsController/getUnionLocalComboListByParams", method = RequestMethod.POST, headers = "Accept=application/json")
    Map<String, Object> getUnionLocalComboListByParams(final Integer projectId, final Integer projectLocationId) throws Exception {
        Map<String, Object> unionResponseList = new LinkedHashMap<>();
        Integer clientId = null;
        String contractType = null;
        Integer locationId = null;
        try {
            if (CommonUtil.nullCheck(projectId) == 0 || CommonUtil.nullCheck(projectLocationId) == 0) {
                throw new Exception("Invalid request parameters");
            }
            Map<String, Integer> inputParams = this.projectDao.getProjectInput(projectId, projectLocationId, null);
            if(inputParams != null && !inputParams.isEmpty()){
                clientId = inputParams.get("clientId");
                contractType = inputParams.get("contractType") + "";
                locationId = inputParams.get("locationId");
            } else {
                throw new Exception("No Union found for this combination");
            }
            List<Map<String, Object>> response = new ArrayList<Map<String, Object>>();
            List<UnionComboDto> unionComboDtoList = new ArrayList<UnionComboDto>();
            unionComboDtoList = this.unionDao.getUnionLocalComboListByParams(clientId, projectId, locationId, contractType, 0);
            if (unionComboDtoList != null && unionComboDtoList.size() > 0) {
                unionComboDtoList.stream().forEach(
                        unionComboDto -> {
                            Map<String, Object> unionMap = new HashMap<String, Object>();
                            unionMap.put("unionId", unionComboDto.getUnionId());
                            unionMap.put("unionDescription", unionComboDto.getDescription());
                            unionMap.put("unionLocalId", unionComboDto.getUnionLocalId());
                            unionMap.put("isAllowOtPremium", unionComboDto.getIsAllowOtPremium());
                            response.add(unionMap);
                        }
                );
                unionResponseList.put("isSuccess", 1);
                unionResponseList.put("unionLocal", response);
                unionResponseList.put("message", "Union Local retrieved successfully ");
            } else {
                throw new Exception("No Union found for this combination");
            }
        } catch (Exception e) {
            unionResponseList.put("isSuccess", 0);
            unionResponseList.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return unionResponseList;
    }

    @RequestMapping(value = "/fmsController/getJobTitlesByParams", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    Map<String, Object> getJobTitlesByParams(Integer projectId, Integer projectLocationId, Integer unionLocalId) throws Exception {
        Map<String, Object> response = new LinkedHashMap<String, Object>();
        try {
            if (CommonUtil.nullCheck(projectId) == 0 || CommonUtil.nullCheck(projectLocationId) == 0 || CommonUtil.nullCheck(unionLocalId) == 0) {
                throw CommonUtil.invalidParams;
            }
            List<Map<String, Object>> getJobTitlesResponses = new ArrayList<Map<String, Object>>();
            Map<String, Integer> inputParams = this.projectdao.getProjectInput(projectId, projectLocationId, unionLocalId);
            if (CommonUtil.isNullOrEmpty(inputParams)) {
                throw new Exception("No Job Titles found for this combination");
            }
            Integer clientId = inputParams.get("clientId");
            Integer locationId = inputParams.get("locationId");
            String contractType = inputParams.get("contractType") + "";
            String unionId = inputParams.get("unionId") + "";
            List<TimecardOccupationComboDto> timecardOccupationComboDto = new ArrayList<TimecardOccupationComboDto>();
            timecardOccupationComboDto = this.contractUnionScheduleOccupationDao.getJobTitlesByParams(clientId, projectId, unionId, locationId, contractType, 0);
            if (timecardOccupationComboDto != null && timecardOccupationComboDto.size() > 0) {
                timecardOccupationComboDto.stream().forEach(
                        timecardOccupationComboDto1 -> {
                            Map<String, Object> jobTitleMap = new HashMap<String, Object>();
                            jobTitleMap.put("occDesc", timecardOccupationComboDto1.getDescription());
                            jobTitleMap.put("occCode", timecardOccupationComboDto1.getOccupationCode());
                            getJobTitlesResponses.add(jobTitleMap);
                        }
                );
            }
            if (getJobTitlesResponses.isEmpty()) {
                throw new Exception("No Job Titles found for this combination");
            }
            response.put("isSuccess", 1);
            response.put("jobTitles", getJobTitlesResponses);
            response.put("message", "Job Titles retrieved successfully ");
        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/fmsController/saveEorEmployeeAsDraftData", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    Map<String, String> saveEorEmployeeAsDraftData(@RequestBody EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
        eorEmployeeDataDto = encodeClass(EorEmployeeDataDto.class, eorEmployeeDataDto);
        Map<String, String> draftEmployeeResponse = new LinkedHashMap<String, String>();
        PayrollInput payrollInput = new PayrollInput();
        ObjectMapper mapper = new ObjectMapper();
        //capture payload into payrollInput
        payrollInput.setPayrollInput(mapper.writeValueAsString(eorEmployeeDataDto));
        payrollInput.setPayrollInputSource(eorEmployeeDataDto.getSource());
        payrollInput.setPayrollInputType("DraftEmployee");
        payrollInput.setIsErrored(0);
        payrollInput.setIsProcessed(0);
        try {
            String ssn = eorEmployeeDataDto.getSsn();
            eorEmployeeDataDto.setSsn("".equals(CommonUtil.nullCheck(ssn)) ? null : ssn.length() < 9 ? ssn : eorEmployeeDataDto.getSsn().substring(5, 9));

            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDataDto.getUpdateUser());

            eorEmployeeDataDto.setSsn(ssn);
            eorEmployeeDataDto.setLastPayrollInputId(payrollInput.getPayrollInputId());

            eorEmployeeDataDto = this.eorEmployeeService.saveEorEmployeeAsDraftData(eorEmployeeDataDto);
            draftEmployeeResponse.put("isSuccess", "1");
            draftEmployeeResponse.put("message", "".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getMessage())) ? "Draft Employee Created Successfully" : eorEmployeeDataDto.getMessage());
            draftEmployeeResponse.put("eorId", eorEmployeeDataDto.getEorId() != null ? eorEmployeeDataDto.getEorId().toString() : null);
            draftEmployeeResponse.put("eorEmployeeId", eorEmployeeDataDto.getEorEmployeeId() != null ? eorEmployeeDataDto.getEorEmployeeId().toString() : null);
            draftEmployeeResponse.put("clientEmployeeId", eorEmployeeDataDto.getClientEmployeeId() != null ? eorEmployeeDataDto.getClientEmployeeId().toString() : null);
            payrollInput.setPayrollInputSent(mapper.writeValueAsString(draftEmployeeResponse));
            payrollInput.setIsProcessed(1);
            payrollInput.setIsErrored(0);
        } catch (Exception e) {
            draftEmployeeResponse.put("isSuccess", "0");
            draftEmployeeResponse.put("message", e.getMessage());
            draftEmployeeResponse.put("eorId", null);
            draftEmployeeResponse.put("eorEmployeeId", null);
            draftEmployeeResponse.put("clientEmployeeId", null);
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);
        }
        payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDataDto.getUpdateUser());
        return draftEmployeeResponse;
    }

    @RequestMapping(value = "/fmsController/getCostCodeByParam", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public Map<String, Object> getCostCodeByParam(Integer projectId, String tk1Value, String searchString) throws Exception {
        Map<String, Object> response = new LinkedHashMap<String, Object>();
        try {
            tk1Value = escapeHtml(tk1Value);
            searchString = escapeHtml(searchString);
            if (CommonUtil.nullCheck(projectId) == 0) {
                throw CommonUtil.invalidParams;
            }
            List<TkOneSearchDto> tkOneSearchDto = projectDao.getCostCodeByParam(projectId, CommonUtil.nullCheck(tk1Value), CommonUtil.nullCheck(searchString));
            if (tkOneSearchDto.isEmpty()) {
                throw new Exception("No Cost Code found.");
            }
            response.put("isSuccess", 1);
            response.put("costCode", tkOneSearchDto);
            response.put("message", "Cost Code retrieved successfully ");

        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/fmsController/getScaleRatebyDates", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    Map<String, Object> getScaleRatebyDates(@RequestBody UnionOccupationDetailsComboDto unionOccupationDetailsComboDto) throws Exception {
        Map<String, Object> response = new LinkedHashMap<String, Object>();
        try {
            unionOccupationDetailsComboDto = encodeClass(UnionOccupationDetailsComboDto.class, unionOccupationDetailsComboDto);
            if (CommonUtil.nullCheck(unionOccupationDetailsComboDto.getProjectId()) == 0
                    || "".equals(CommonUtil.nullCheck(unionOccupationDetailsComboDto.getOccupationCode()))
                    || CommonUtil.nullCheck(unionOccupationDetailsComboDto.getUnionLocalId()) == 0
                    || unionOccupationDetailsComboDto.getWorkDates() == null
                    || unionOccupationDetailsComboDto.getWorkDates().isEmpty()
                    || CommonUtil.nullCheck(unionOccupationDetailsComboDto.getContractId()) == 0
                    || CommonUtil.nullCheck(unionOccupationDetailsComboDto.getScheduleId()) == 0) {
                throw CommonUtil.invalidParams;
            } else if (unionOccupationDetailsComboDto.getWorkDates().size() > 7) {
                throw new Exception("work Date cannot be more than 7");
            } else {
                for (Map<String, Object> map : unionOccupationDetailsComboDto.getWorkDates()) {
                    if (map.containsKey(null)
                            || !map.containsKey("workDate")
                            || map.containsValue(null)
                            || "".equals(map.get("workDate"))) {
                        throw CommonUtil.invalidParams;
                    }
                }
            }
            List<Map<String, Object>> unionOccupationDetailsCombo = contractUnionScheduleOccupationScaleService.getScaleRatebyDates(unionOccupationDetailsComboDto);
            if (unionOccupationDetailsCombo.isEmpty()) {
                throw new Exception("No Scale Rate details found for this combination");
            }
            response.put("isSuccess", 1);
            response.put("scaleRate", unionOccupationDetailsCombo);
            response.put("message", "Scale Rate retrieved successfully ");
        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/fmsController/getProjectSettingByProjectId", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getProjectSettingByProjectId(Integer projectId) throws Exception {
        Map<String, Object> response = new LinkedHashMap<String, Object>();
        try {
            if (CommonUtil.nullCheck(projectId) == 0) {
                throw CommonUtil.invalidParams;
            }
            ProjectSettingResponseDto projectSettingResponseDto = new ProjectSettingResponseDto();
            projectSettingResponseDto = projectService.getProjectSettingByProjectId(projectId);
            if (projectSettingResponseDto == null) {
                throw new Exception("No Project Setting found.");
            }
            response.put("isSuccess", 1);
            response.put("projectSetting", projectSettingResponseDto);
            response.put("message", "Project Settings retrieved successfully ");

        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }


    @RequestMapping(value = "/fmsController/saveTimecard", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public List<Map<String, Object>> saveTimecard(@RequestBody TimecardCreationDto timecardCreationDto) throws Exception {
        timecardCreationDto = encodeClass(TimecardCreationDto.class, timecardCreationDto);
        PayrollInput payrollInput = new PayrollInput();
        List<Map<String, Object>> responses = new ArrayList<Map<String, Object>>();
        ObjectMapper mapper = new ObjectMapper();
        try {
            payrollInput.setPayrollInput(mapper.writeValueAsString(timecardCreationDto));
            payrollInput.setPayrollInputSource(timecardCreationDto.getSource());
            payrollInput.setPackageTrackingId(timecardCreationDto.getPackageTrackingId());
            payrollInput.setPayrollInputType("SaveTimecard");
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(0);
            if (!SourceUtil.checkSource(timecardCreationDto.getSource())) {
                throw new Exception("Given source is not valid");

            }
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, timecardCreationDto.getUpdateUser());
            timecardCreationDto.setPayrollInputId(payrollInput.getPayrollInputId());

            responses = crewTimecardService.saveOrUpdateCrewTimecardFromPayrollInput(timecardCreationDto, 0);

            payrollInput.setPayrollInputSent(mapper.writeValueAsString(responses));
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
        } catch (Exception e) {
            Map<String, Object> timecardResponse = new HashMap<String, Object>();
            timecardResponse.put("isSuccess", 0);
            timecardResponse.put("message", "Timecard creation failed due to " + e.getMessage());
            responses.add(timecardResponse);
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);
        }
        payrollInputDao.saveOrUpdatePayrollInput(payrollInput, timecardCreationDto.getUpdateUser());
        for(Map<String, Object> response: responses) {
            if (response.get("isSuccess").equals(1)) {
                Map<String, Object> input = new HashMap<String, Object>();
                input.put("timecardHeaderId", response.get("timecardHeaderId"));
                input.put("action", "Add");
                CompletableFuture.runAsync(() -> {
                    try {
                        payrollModificationsNotifierDao.payrollModificationsNotifier(input);
                    } catch (Exception e) {
                        logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
                    }
                });
            }
        }
        return responses;
    }

    @RequestMapping(value = "/fmsController/updateTimecard", method = RequestMethod.POST, headers = "Accept=application/json")

    @ResponseBody
    public List<Map<String, Object>> updateTimecard(@RequestBody TimecardCreationDto timecardCreationDto)
            throws Exception {
        timecardCreationDto = encodeClass(TimecardCreationDto.class, timecardCreationDto);
        PayrollInput payrollInput = new PayrollInput();
        List<Map<String, Object>> responses = new ArrayList<Map<String, Object>>();
        ObjectMapper mapper = new ObjectMapper();
        try {
            payrollInput.setPayrollInput(mapper.writeValueAsString(timecardCreationDto));
            payrollInput.setPayrollInputSource(timecardCreationDto.getSource());
            payrollInput.setPackageTrackingId(timecardCreationDto.getPackageTrackingId());
            payrollInput.setPayrollInputType("updateTimecard");
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(0);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, timecardCreationDto.getUpdateUser());
            timecardCreationDto.setPayrollInputId(payrollInput.getPayrollInputId());


            responses = crewTimecardService.saveOrUpdateCrewTimecardFromPayrollInput(timecardCreationDto, 1);

            payrollInput.setPayrollInputSent(mapper.writeValueAsString(responses));
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
        } catch (Exception e) {
            Map<String, Object> timecardResponse = new HashMap<String, Object>();
            timecardResponse.put("isSuccess", 0);
            timecardResponse.put("message", "Timecard update failed");
            responses.add(timecardResponse);
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);

        }
        payrollInputDao.saveOrUpdatePayrollInput(payrollInput, timecardCreationDto.getUpdateUser());

        for(Map<String, Object> response: responses) {
            if (response.get("isSuccess").equals(1)) {
                Map<String, Object> input = new HashMap<String, Object>();
                input.put("timecardHeaderId", response.get("timecardHeaderId"));
                input.put("action", "Update");
                CompletableFuture.runAsync(() -> {
                    try {
                        payrollModificationsNotifierDao.payrollModificationsNotifier(input);
                    } catch (Exception e) {
                        logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
                    }
                });
            }
        }
        return responses;
    }

    @RequestMapping(value = "/fmsController/moveTimecards", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody MoveTimecardResponseDto moveTimecards(@RequestBody Map<String, Object> moveTimecards) throws Exception {
        MoveTimecardResponseDto moveTimecardResponseDto = new MoveTimecardResponseDto();
        String errorMessage = null;
        MoveTimecardsParams[] valEnums = MoveTimecardsParams.values();
        Set<String> vals = moveTimecards.keySet();
        for (String val : vals) {
            Boolean match = false;
            for (MoveTimecardsParams valEnum : valEnums) {
                if (valEnum.toString().equals(val)) {
                    match = true;
                    break;
                }
            }
            if (!match) {
                errorMessage = "Incorrect Parameter entered";
                break;
            }
        }
        StringBuilder timecards = new StringBuilder();
        StringBuilder msg = new StringBuilder();
        PayrollInput payrollInput = new PayrollInput();
        ObjectMapper mapper = new ObjectMapper();
        List<Long> timecardHeaderIds = new ArrayList<>();
        Long sourceBatchId = null;
        Long targetBatchId = null;
        String source = null;
        Integer updateUser = null;

        if (errorMessage == null) {
            try {
                timecardHeaderIds = ((List<Integer>) moveTimecards.get(MoveTimecardsParams.timecardHeaderIds.toString()))
                        .stream()
                        .map(Integer::longValue)
                        .collect(Collectors.toList());
                sourceBatchId = ((Integer) moveTimecards.get(MoveTimecardsParams.sourceBatchId.toString())).longValue();
                targetBatchId = ((Integer) moveTimecards.get(MoveTimecardsParams.targetBatchId.toString())).longValue();
                updateUser = (Integer) moveTimecards.get(MoveTimecardsParams.updateUser.toString());
                source = moveTimecards.get(MoveTimecardsParams.source.toString()).toString();
            } catch (Exception e) {
                errorMessage = "Invalid request parameters";
            }
        }
        try {
            payrollInput.setPayrollInput(mapper.writeValueAsString(moveTimecards));
            payrollInput.setPayrollInputSource(source);
            payrollInput.setPayrollInputType("MoveTimecard");
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(0);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);

            if (errorMessage != null) {
                throw new Exception(errorMessage);
            }
            if (timecardHeaderIds == null || timecardHeaderIds.size() <= 0
                    || "".equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(sourceBatchId) == 0
                    || CommonUtil.nullCheck(targetBatchId) == 0 || CommonUtil.nullCheck(updateUser) == 0) {

                throw new Exception("Invalid request parameters");

            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }
            if (userService.isExternalUser(updateUser, null, null) == 0) {
                throw new Exception("Invalid User");
            }

            for (int i = 0; i < timecardHeaderIds.size(); i++) {
                timecards.append(i == 0 ? timecardHeaderIds.get(i) : ", ").append(timecardHeaderIds.get(i));
            }

            String validation = timecardService.validateMoveTimecards(targetBatchId, sourceBatchId, timecardHeaderIds);
            if (!"".equalsIgnoreCase(CommonUtil.nullCheck(validation))) {
                throw new Exception(validation);
            }
            timecardDao.moveTimecardsToOtherBatch(timecards.toString(), targetBatchId, updateUser);
            moveTimecardResponseDto.setIsSuccess(1);
            moveTimecardResponseDto.setMessage("Timecard moved successfully");
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
            payrollInput.setPayrollInputSent(mapper.writeValueAsString(moveTimecardResponseDto));

        } catch (Exception e) {
            moveTimecardResponseDto.setIsSuccess(0);
            payrollInput.setException(e.getMessage());
            moveTimecardResponseDto.setMessage(e.getMessage().toLowerCase().contains("exception") ? INTERNAL_ERROR : e.getMessage());
            payrollInput.setPayrollInputSent(mapper.writeValueAsString(moveTimecardResponseDto));
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);
        }
        payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);

        if (moveTimecardResponseDto != null && moveTimecardResponseDto.getIsSuccess() == 1) {
            for (int i = 0; i < timecardHeaderIds.size(); i++) {
                Map<String, Object> input = new HashMap<String, Object>();
                input.put("timecardHeaderId", timecardHeaderIds.get(i));
                input.put("action", "Update");
                CompletableFuture.runAsync(() -> {
                    try {
                        payrollModificationsNotifierDao.payrollModificationsNotifier(input);
                    } catch (Exception e) {
                        logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
                    }
                });
            }
        }
        return moveTimecardResponseDto;
    }

    @RequestMapping(value = "/fmsController/getInvoiceGroupTotalsByReport", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    List<InvoiceGroupTotals> getInvoiceGroupTotalsByReport(@RequestParam long invoiceGroupId, Integer userId) throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        List<GtnInvoiceGroupTotalsDto> invoiceGroupTotals = new ArrayList<GtnInvoiceGroupTotalsDto>();
        List<InvoiceGroupTotals> results = new ArrayList<InvoiceGroupTotals>();
        invoiceGroupTotals = gtnService.getInvoiceGroupTotalsByReport(invoiceGroupId, userId);
        if (invoiceGroupTotals != null && !invoiceGroupTotals.isEmpty()) {
            results = gtnService.saveInvoiceGroupTotalsService(invoiceGroupTotals);
            if (results != null && !results.isEmpty()) {
                commonDao.saveAPILog(methodName, "INGTNPROCESS", "Invoice Total results saved successfully " + invoiceGroupId, userId + ApplicationConstants.EMPTY_STRING);
            }
        } else {
            commonDao.saveAPILog(methodName, "INGTNPROCESS", "Invoice Total results are empty " + invoiceGroupId, userId + ApplicationConstants.EMPTY_STRING);
        }
        gtnCalculationDao.getInvoiceTotalCompare(invoiceGroupId, userId);

        return results;
    }

    @RequestMapping(value = "/fmsController/performApprovePreinvoice", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public Map<Long, String> performApprovePreinvoice(@RequestBody PerformGtnNewBatchDto gtnInputData)
            throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        List<Long> batchList = gtnInputData.getBatchList();

        PreInvoiceAuditDto preInvoice = null;

        List<ApproveBatchDto> errorList = new ArrayList<ApproveBatchDto>();

        String errorMessage = new String();

        int errorCount = 0;

        preInvoice = new PreInvoiceAuditDto();
        HashMap results = new HashMap();

        Integer updateUser = gtnInputData.getUpdateUser();
        for (int i = 0; i < batchList.size(); i++) {
            String batchStatus = timecardService.getBatchStatus(batchList.get(i));
            if (!CommonUtil.nullCheck(batchStatus).isEmpty()) {
                if (!CommonUtil.nullCheck(batchStatus).isEmpty() || !batchStatus.equalsIgnoreCase("Approved")) {

                    errorList = timecardService.approveBatch(batchList.get(i), updateUser);
                    for (int j = 0; j < errorList.size(); j++) {
                        errorCount = errorCount + 1;
                        results.put(batchList.get(i), "Error:" + errorList.get(j).getError_message());

                        commonDao.saveAPILog(methodName, "approveBatch Errors", batchList.get(i) + " - " + errorList.get(j).getError_message(), updateUser.toString());
                    }
                    if (errorCount == 0) {
                        int isPensionAdjustment = 0;
                        try {
                            preInvoice = preInvoiceAuditService.performGtnProcessToQueue(batchList.get(i), updateUser, isPensionAdjustment);

                            if (preInvoice != null) {
                                if (preInvoice.getErrorList() != null) {
                                    results.put(preInvoice.getBatchId(), "Error:" + preInvoice.getErrorList());
                                }

                            }
                        } catch (Exception e) {

                            results.put(batchList.get(i), "Error:" + e.getMessage());

                            commonDao.saveAPILog(methodName, "GTNFORNEW",
                                    "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : "
                                            + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage(),
                                    updateUser.toString());
                        }
                    }
                } else if (!batchStatus.equalsIgnoreCase("Open")) {
                    errorCount = errorCount + 1;
                    errorMessage = "Batch Status is neither Open nor Approved " + batchList.get(i);
                    results.put(batchList.get(i), "Error:" + errorMessage);
                    commonDao.saveAPILog(methodName, "batchStatus", batchList.get(i) + " - " + errorMessage, updateUser.toString());
                }
            } else {
                errorCount = errorCount + 1;
                errorMessage = "Batch Status is empty or null for batch id " + batchList.get(i);
                results.put(batchList.get(i), "Error:" + errorMessage);
                commonDao.saveAPILog(methodName, "batchStatus", batchList.get(i) + " - " + errorMessage, updateUser.toString());
            }
            errorMessage = "";
            errorCount = 0;
        }
        return results;
    }

    @RequestMapping(value = "/fmsController/deleteTimecards", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody DeleteTimecardResponseDto deleteTimecards(@RequestBody Map<String, Object> deleteTimecards) throws Exception {
        DeleteTimecardResponseDto deleteTimecardResponse = new DeleteTimecardResponseDto();
        String errorMessage = null;
        DeleteTimecardsParams[] valEnums = DeleteTimecardsParams.values();
        Set<String> vals = deleteTimecards.keySet();
        for (String val : vals) {
            Boolean match = false;
            for (DeleteTimecardsParams valEnum : valEnums) {
                if (valEnum.toString().equals(val)) {
                    match = true;
                    break;
                }
            }
            if (!match) {
                errorMessage = "Incorrect Parameter entered";
                break;
            }
        }

        StringBuilder timecards = new StringBuilder();
        StringBuilder msg = new StringBuilder();
        PayrollInput payrollInput = new PayrollInput();
        ObjectMapper mapper = new ObjectMapper();
        String batchStatus = null;
        List<Long> timecardHeaderIds = null;
        Long batchId = null;
        String source = null;
        Integer updateUser = null;

        if (errorMessage == null) {
            try {
                timecardHeaderIds = (List<Long>) deleteTimecards.get(DeleteTimecardsParams.timecardHeaderIds.toString());
                batchId = ((Integer) deleteTimecards.get(DeleteTimecardsParams.batchId.toString())).longValue();
                updateUser = (Integer) deleteTimecards.get(DeleteTimecardsParams.updateUser.toString());
                source = deleteTimecards.get(DeleteTimecardsParams.source.toString()).toString();
            } catch (Exception e) {
                errorMessage = "Invalid request parameters";
            }
        }
        try {
            payrollInput.setPayrollInput(mapper.writeValueAsString(deleteTimecards));
            payrollInput.setPayrollInputSource(source);
            payrollInput.setPayrollInputType("DeleteTimecard");
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(0);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);

            if (errorMessage != null) {
                throw new Exception(errorMessage);
            }

            if (timecardHeaderIds == null || timecardHeaderIds.size() <= 0 || "".equals(CommonUtil.nullCheck(source))
                    || CommonUtil.nullCheck(batchId) == 0 || CommonUtil.nullCheck(updateUser) == 0) {
                throw new Exception("Invalid request parameters");
            }

            for (int i = 0; i < timecardHeaderIds.size(); i++) {
                timecards.append(i == 0 ? timecardHeaderIds.get(i) : ", ").append(timecardHeaderIds.get(i));
            }
            if (userService.isExternalUser(updateUser, null, null) != 1) {
                throw new Exception("Invalid User");
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            batchStatus = batchService.validateDeleteTimecard(batchId, timecardHeaderIds);
            if (batchStatus != null && batchStatus.contains("not matching")) {
                throw new Exception(batchStatus);
            } else if (!"Open".equalsIgnoreCase(batchStatus) && !"Unclaimed".equalsIgnoreCase(batchStatus)) {
                throw new Exception("Timecards cannot be deleted as the batch is not in Open or Unclaimed status");
            } else {
                TimecardDto response = new TimecardDto();
                response = timecardService.deleteTimecards(updateUser, timecards.toString(), 0);

                deleteTimecardResponse.setIsSuccess(
                        "deleted".equalsIgnoreCase(CommonUtil.nullCheck(response.getErrorMessage())) ? 0 : 1);
                deleteTimecardResponse
                        .setMessage(deleteTimecardResponse.getIsSuccess() == 0 ? "Timecards cannot be deleted"
                                : "Timecards deleted successfully");
            }

            payrollInput.setPayrollInputSent(mapper.writeValueAsString(deleteTimecardResponse));

        } catch (Exception e) {
            deleteTimecardResponse.setIsSuccess(0);
            deleteTimecardResponse.setMessage(e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
            payrollInput.setException(e.getMessage());
            payrollInput.setPayrollInputSent(mapper.writeValueAsString(deleteTimecardResponse));

        }
        payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);
        return deleteTimecardResponse;
    }

    @RequestMapping(value = "/fmsController/getTimecardDetails", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getTimecardDetails(@RequestBody Map<String, Object> getTimecardDetailsParams) throws Exception {
        Map<String, Object> timecardDetailsResponseDto = new LinkedHashMap<String, Object>();
        try {
            GetTimecardDetailsParams[] valEnums = GetTimecardDetailsParams.values();
            this.validateInputParams(getTimecardDetailsParams, valEnums);
            StringBuilder msg = new StringBuilder();
            ObjectMapper mapper = new ObjectMapper();
            Long timecardHeaderId = null;
            Long batchId = null;
            String source = null;
            Integer updateUser = null;

            try {
                timecardHeaderId = ((Integer) getTimecardDetailsParams.get(GetTimecardDetailsParams.timecardHeaderId.toString())).longValue();
                batchId = ((Integer) getTimecardDetailsParams.get(GetTimecardDetailsParams.batchId.toString())).longValue();
                updateUser = (Integer) getTimecardDetailsParams.get(GetTimecardDetailsParams.updateUser.toString());
                source = getTimecardDetailsParams.get(GetTimecardDetailsParams.source.toString()).toString();
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if ("".equals(CommonUtil.nullCheck(source))
                    || CommonUtil.nullCheck(updateUser) == 0 || CommonUtil.nullCheck(batchId) == 0) {
                throw CommonUtil.invalidParams;
            }

            if (userService.isExternalUser(updateUser, null, null) != 1) {
                throw new Exception("Invalid User");
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            String details = null;
            details = timecardService.getTimcardDetails(batchId, timecardHeaderId);
            if (details.isEmpty()) {
                throw new Exception("No Timecard Details found for this combination");
            }
            timecardDetailsResponseDto.put("isSuccess", 1);
            timecardDetailsResponseDto.put("timecardDetails", details);
            timecardDetailsResponseDto.put("message", "Timecard Details retrieved successfully");

        } catch (Exception e) {
            timecardDetailsResponseDto.put("isSuccess", 0);
            timecardDetailsResponseDto.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return timecardDetailsResponseDto;
    }

    @RequestMapping(value = "/fmsController/unconsolidate", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody List<Map<String, String>> unconsolidate(@RequestBody Map<String, Object> reqParameters) throws Exception {

        Map<String, String> resultsMap = new HashMap<String, String>();
        List<Map<String, String>> results = new ArrayList<>();

        try {
            UnconsolidateParams[] valEnums = UnconsolidateParams.values();
            Set<String> vals = reqParameters.keySet();
            for (String val : vals) {
                Boolean match = false;
                for (UnconsolidateParams valEnum : valEnums) {
                    if (valEnum.toString().equals(val)) {
                        match = true;
                        break;
                    }
                }
                if (!match) {
//					results.put("Error", "Invalid Parameters");
                    resultsMap.put("Error", "Invalid Parameters");
                    results.add(resultsMap);
                }
            }

            List<Integer> igList = new ArrayList();
            igList = (List<Integer>) reqParameters.get(UnconsolidateParams.invoiceGroupIds.toString());

            Integer updateUser = (Integer) reqParameters.get("updateUser");

            try {
                for (Integer ig : igList) {
                    try {
                        preInvoiceAuditService.unconsolidateInvoiceGroup(ig.longValue(), updateUser, 0, "unConsolidate", true);
                    } catch (Exception e) {
                        ExceptionUtils.getStackTrace(e);
                        resultsMap.put("Error", e.getLocalizedMessage());
                        results.add(resultsMap);
                    }
                }

            } catch (Exception e) {
                resultsMap.put("Error", e.getLocalizedMessage());
                results.add(resultsMap);
            }

        } catch (Exception e) {
            resultsMap.put("Error", e.getLocalizedMessage());
            results.add(resultsMap);
        }
        return results;
    }

    @RequestMapping(value = "/fmsController/reOpenBatch", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody List<Map<String, String>> reOpenBatch(@RequestBody Map<String, Object> reqParameters) throws Exception {

        Map<String, String> resultsMap = new HashMap<String, String>();
        List<Map<String, String>> results = new ArrayList<>();

        try {
            ReOpenBatchParams[] valEnums = ReOpenBatchParams.values();
            Set<String> vals = reqParameters.keySet();
            for (String val : vals) {
                Boolean match = false;
                for (ReOpenBatchParams valEnum : valEnums) {
                    if (valEnum.toString().equals(val)) {
                        match = true;
                        break;
                    }
                }
                if (!match) {
//					results.put("Error", "Invalid Parameters");
                    resultsMap.put("Error", "Invalid Parameters");
                    results.add(resultsMap);
                }
            }
            List<Integer> batchList = new ArrayList();
            batchList = (List<Integer>) reqParameters.get(ReOpenBatchParams.batchIds.toString());

            Integer updateUser = (Integer) reqParameters.get("updateUser");

            try {

                for (int i = 0; i < batchList.size(); i++) {
                    int batchId = batchList.get(i);
                    timecardService.updateBatch((long) batchId, updateUser, "Invoiced", 0, 1, 1, 0, "ReOpen", "reopen batch from external api");
                }

            } catch (Exception e) {
                resultsMap.put("Error", e.getLocalizedMessage());
                results.add(resultsMap);
            }

        } catch (Exception e) {
            resultsMap.put("Error", e.getLocalizedMessage());
            results.add(resultsMap);
        }
        return results;
    }

    public void updateW9Employee(W9FormDto w9FormData, Integer fileInputId, Long batchId, PayrollInput w9PayrollInput, I9FormDto i9FormData) throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        String emptyString = ApplicationConstants.EMPTY_STRING;
        batchDao.saveFileReviewLog(fileInputId, "W9 Update Started:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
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
                eorEmployeeDataDto.setEorEmployeeCorporationDto(employeeCorporationDto);
                if ((eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A") || eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("P")) && corporationDtoList.get(0).getIsActive() == 1 && corporationDtoList.get(0).getFedId().equals(w9FormData.getOnboardingEorEmployeeCorporationDto().getFedId())) {
                    // Comparing Existing Values With Payload Values For CORP Address
                    if (!CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getAddress1()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress1()))
                            || !CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getCity()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getCity()))
                            || !CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getState()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getState()))
                            || !CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getZip()).equalsIgnoreCase(CommonUtil.nullCheck(w9FormData.getOnboardingEorEmployeeCorporationDto().getZip()))) {
                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setAddress1(w9FormData.getOnboardingEorEmployeeCorporationDto().getAddress1());
                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setCity(w9FormData.getOnboardingEorEmployeeCorporationDto().getCity());
                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setState(w9FormData.getOnboardingEorEmployeeCorporationDto().getState());
                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setZip(w9FormData.getOnboardingEorEmployeeCorporationDto().getZip());
                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setUpdateUser(w9FormData.getUpdateUser());
                        eorEmployeeDataDto.setUpdateUser(w9FormData.getUpdateUser());
                    }
                    if (eorEmployeeDataDto.getIsLOIReceived() == 1 && w9FormData.getIsLOIReceived() == 1) {
                        Calendar cal = Calendar.getInstance();
                        eorEmployeeDataDto.setLoiUpdateDatetime(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(cal.getTime()));
                        eorEmployeeDataDto.setIsLOIReceivedDate(new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime()));
                        cal.add(Calendar.YEAR, 1);
                        eorEmployeeDataDto.setIsLOIExpiryDate(new SimpleDateFormat("yyyy-MM-dd").format(cal.getTime()));
                        eorEmployeeDataDto.setLoiUserId(w9FormData.getUpdateUser().toString());
                    }
                    if (i9FormData != null) {
                        if (CommonUtil.nullCheck(i9FormData.getCountry()).length() > 2) {
                            String iso = eorEmployeeDao.getIsoByCountry(i9FormData.getCountry());
                            if (iso != null) {
                                i9FormData.setCountry(iso);
                            }
                        }
                        eorEmployeeDataDto.setEmail(!CommonUtil.nullCheck(eorEmployeeDataDto.getEmail()).equals(CommonUtil.nullCheck(i9FormData.getEmail())) ? CommonUtil.nullCheck(i9FormData.getEmail()) : eorEmployeeDataDto.getEmail());
                        eorEmployeeDataDto.setPhone1(!CommonUtil.nullCheck(eorEmployeeDataDto.getPhone1()).equals(CommonUtil.nullCheck(i9FormData.getPhone1())) ? CommonUtil.nullCheck(i9FormData.getPhone1()) : eorEmployeeDataDto.getPhone1());
                        eorEmployeeDataDto.setPhone2(!CommonUtil.nullCheck(eorEmployeeDataDto.getPhone2()).equals(CommonUtil.nullCheck(i9FormData.getPhone2())) ? CommonUtil.nullCheck(i9FormData.getPhone2()) : eorEmployeeDataDto.getPhone2());
                        if (CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine1()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getAddressLine1()))
                                && CommonUtil.nullCheck(eorEmployeeDataDto.getpAddressLine2()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getAddressLine2()))
                                && CommonUtil.nullCheck(eorEmployeeDataDto.getpCity()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getCity()))
                                && CommonUtil.nullCheck(eorEmployeeDataDto.getpState()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getState()))
                                && CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getCountry()))) {
                            if (CommonUtil.nullCheck(eorEmployeeDataDto.getpCountry()).equalsIgnoreCase("US")) {
                                if ((CommonUtil.nullCheck(eorEmployeeDataDto.getpZip()).substring(0, 5)).equals(CommonUtil.nullCheck(i9FormData.getZip()))) {
                                    eorEmployeeDataDto.setPermanentAddressIsLatest(0);
                                }
                            } else if (CommonUtil.nullCheck(eorEmployeeDataDto.getpZip()).equalsIgnoreCase(CommonUtil.nullCheck(i9FormData.getZip()))) {
                                eorEmployeeDataDto.setPermanentAddressIsLatest(0);
                            }
                        } else {
                            eorEmployeeDataDto.setpAddressLine1(emptyString.equals(CommonUtil.nullCheck(i9FormData.getAddressLine1())) ? "" : i9FormData.getAddressLine1());
                            eorEmployeeDataDto.setpAddressLine2(emptyString.equals(CommonUtil.nullCheck(i9FormData.getAddressLine2())) ? "" : i9FormData.getAddressLine2());
                            eorEmployeeDataDto.setpAddressType("P");
                            eorEmployeeDataDto.setpCity(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCity())) ? "" : i9FormData.getCity());
                            eorEmployeeDataDto.setpCountry(emptyString.equals(CommonUtil.nullCheck(i9FormData.getCountry())) ? "" : i9FormData.getCountry());
                            eorEmployeeDataDto.setpState(emptyString.equals(CommonUtil.nullCheck(i9FormData.getState())) ? "" : i9FormData.getState());
                            eorEmployeeDataDto.setpZip(emptyString.equals(CommonUtil.nullCheck(i9FormData.getZip())) ? "" : i9FormData.getZip());
                            eorEmployeeDataDto.setPermanentAddressIsLatest(1);
                        }
                    }
                    try {
                        String errorMessage = eorEmployeeService.w9EmployeeValidation(eorEmployeeDataDto);
                        if (!emptyString.equals(errorMessage)) {
                            batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation:| " + errorMessage + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                        }
                        eorEmployeeDataDto.setLastPayrollInputId(w9PayrollInput.getPayrollInputId());
                        eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
                        batchDao.saveFileReviewLog(fileInputId, "W9 Update Completed:" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
                    } catch (Exception e) {
                        // TODO: handle exception
                        String errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage();
                        w9PayrollInput.setException(errorMessage);
                        payrollInputDao.saveOrUpdatePayrollInput(w9PayrollInput, w9FormData.getUpdateUser());
                        commonDao.saveAPILog(methodName, "Update W9 Employee", "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage(), w9FormData.getUpdateUser().toString());
                    }
                }
            } else {
                batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : CORP employee doesn't exist" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
            }

        } else if (w9EmpMappingDto == null) {
            batchDao.saveFileReviewLog(fileInputId, "W9 Update Validation : No CORP employee found" + " | " + "SSN : " + w9FormData.getSsn().substring(5, 9) + " | " + "LastName : " + w9FormData.getLastName() + " | " + "FirstName : " + w9FormData.getFirstName(), batchId, FileStatusEnum.Batch.getStatus(), w9FormData.getUpdateUser());
        }
    }

    public EorEmployeeMappingDataDto createEmployee(EmployeeFormDataDto employeeFormDataDto, PayrollInput payrollInput, String isDraft) throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
        W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
        PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
        EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
        EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
        NoteDto noteDto = new NoteDto();
        DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
        // Get the date today using Calendar object.
        Date today = Calendar.getInstance().getTime();
        String effectiveDate = df.format(today);
        String source = "", ssnCheck = "", employeeType = "", firstName = "", lastName = "", employeeFormType = "", errMsg = "", employeeStatus = "";
        Integer user = 0, eorId = 0, employeeTypeId = 0, fileInputId = 0, ssnCount = 0;
        Boolean isEmployeeExists = true;
        if (i9FormData != null || w4FormData != null) {
            source = i9FormData != null ? i9FormData.getSource() : w4FormData.getSource();
            ssnCheck = i9FormData != null ? i9FormData.getSsn() : w4FormData.getSsn();
            employeeType = i9FormData != null ? i9FormData.getEmployeeType() : w4FormData.getEmployeeType();
            eorId = i9FormData != null ? i9FormData.getEorId() : w4FormData.getEorId();
            user = i9FormData != null ? i9FormData.getUpdateUser() : w4FormData.getUpdateUser();
            employeeTypeId = i9FormData != null ? i9FormData.getEmployeeTypeId() : w4FormData.getEmployeeTypeId();
            employeeStatus = i9FormData != null ? CommonUtil.nullCheck(i9FormData.getEmployeeStatus()) : "";
            if (i9FormData != null) {
                firstName = ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getFirstName())) ? "" : i9FormData.getFirstName().toUpperCase();
                lastName = ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getLastName())) ? "" : i9FormData.getLastName().toUpperCase();
                employeeFormType = "Create I9 Employee";
            } else {
                firstName = ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getFirstName())) ? "" : w4FormData.getFirstName().toUpperCase();
                lastName = ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(w4FormData.getLastName())) ? "" : w4FormData.getLastName().toUpperCase();
                employeeFormType = "Create W4 Employee";
            }
        }
        String capspayTrackingId = trackingDetailsData != null ? trackingDetailsData.getCapspayTrackingId() : ApplicationConstants.EMPTY_STRING;
        String fileKeys = trackingDetailsData == null ? ApplicationConstants.EMPTY_STRING : trackingDetailsData.getFileKeys() == null ? ApplicationConstants.EMPTY_STRING : trackingDetailsData.getFileKeys();
        // convert your data to json
        if (!ApplicationConstants.EMPTY_STRING.equals(fileKeys)) {
            fileInputId = batchDao.getFileInputIdByFileReferenceId(fileKeys, Long.valueOf(capspayTrackingId));
        }
        String chkLengthSSN = CommonUtil.nullCheck(ssnCheck).length() < 9 ? CommonUtil.nullCheck(ssnCheck) : ssnCheck.substring(5, 9);
        errMsg = CommonUtil.checkSSNIsValidOrNot(ssnCheck);
        if (!ApplicationConstants.EMPTY_STRING.equals(errMsg.trim())) {
            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                batchDao.saveFileReviewLog(fileInputId, employeeFormType + ": " + errMsg + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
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
                batchDao.saveFileReviewLog(fileInputId, employeeFormType + ": " + errMsg + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
            }
            eorEmpMappingDto.setExceptionMessage(errMsg);
            commonDao.saveAPILog(methodName, "CREATE_EMPLOYEE", errMsg + firstName + lastName, user.toString());
            return eorEmpMappingDto;
        }
        //check whether new/existing EOR
        EorEmployeeMappingDataDto eorEmpMappingDto1 = new EorEmployeeMappingDataDto();
        if (CommonUtil.nullCheck(source).equals("IPCP")) {
            List<Map<String, Object>> eorEmployeeDetails = eorEmployeeService.getEorEmployeeDetailsForAutomation(eorId, lastName, firstName, ssnCheck, employeeTypeId, null, null, null, null, null);
            if(eorEmployeeDetails != null && eorEmployeeDetails.size() > 0) {
                for ( Map<String, Object> eorEmployeeData : eorEmployeeDetails ) {
                    if(eorEmployeeData.get("Status").equals("A") && employeeStatus.equals("A")){ //Active Employee
                        isEmployeeExists = true;
                        eorEmpMappingDto1 = this.updateEmployee(employeeFormDataDto, payrollInput);
                        return eorEmpMappingDto1;
                    }else{
                        isEmployeeExists = false;
                    }
                }
                if(!isEmployeeExists){
                    if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                        batchDao.saveFileReviewLog(fileInputId, employeeFormType + ": Possible duplicate to be verified " + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                    }
                    eorEmpMappingDto1.setExceptionMessage("Employee Already Exists");
                    commonDao.saveAPILog(methodName, "CREATE_EMPLOYEE", "Employee Already Exists | SSN : "+ chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, user.toString());
                    return eorEmpMappingDto1;
                }
            }
        }else {
            ssnCount = this.eorEmployeeDao.isSSNValid(ssnCheck);
            eorEmpMappingDto1 = eorEmployeeService.getEorEmployeeMappingData(ssnCheck, eorId, employeeTypeId);
            if (CommonUtil.nullCheck(ssnCount) == 1 && eorEmpMappingDto1 != null) {
                isEmployeeExists = false;
                if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                    batchDao.saveFileReviewLog(fileInputId, employeeFormType + ": Employee Already Exists" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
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
                            batchDao.saveFileReviewLog(fileInputId, "I9 Create Started" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                        }
                        eorEmployeeDataDto = i9EmployeeDataMapping(employeeFormDataDto, fileInputId);
                        if (CommonUtil.nullCheck(source).equals("IPCP") && !CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty()) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, "I9 Create Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                            }
                            commonDao.saveAPILog(methodName, "I9 Create Validation | " + capspayTrackingId, eorEmployeeDataDto.getMessage(), user.toString());
                        } else if (!CommonUtil.nullCheck(source).equals("IPCP") && !CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty()) {
                            eorEmpMappingDto.setExceptionMessage("I9 Create Validation : " + eorEmployeeDataDto.getMessage());
                            commonDao.saveAPILog(methodName, "I9 Create Validation", eorEmployeeDataDto.getMessage(), user.toString());
                            payrollInput.setIsErrored(0);
                            payrollInput.setIsProcessed(1);
                            payrollInput.setUpdatedOn(new Date());
                            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                            return eorEmpMappingDto;
                        }
                        if (CommonUtil.nullCheck(source).equals("IPCP") && eorEmployeeDataDto.getMessage() != null && eorEmployeeDataDto.getMessage().contains("has the same name and address")) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, "I9 Create Validation : Possible duplicate to be verified (same address) " + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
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
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, "I9 Create Completed" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                        }
                        if (CommonUtil.nullCheck(source).equals("IPCP")) {
                            this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), "EOR created from Batch - "+capspayTrackingId);
                        }
                        if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getBirthDate()))) {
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
                    } else {
                        //tc review log when isSkipped 1
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : isSkipped" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), i9FormData.getUpdateUser());
                        }
                        eorEmpMappingDto.setExceptionMessage("I9_Create : isSkipped");
                        return eorEmpMappingDto;
                    }
                }
            } catch (Exception e) {
                String errorDuringI9Create = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + org.apache.commons.lang.exception.ExceptionUtils.getStackTrace(e);
                if (e.getMessage() == null || e.getMessage().isEmpty()) {
                    eorEmpMappingDto.setExceptionMessage(e.getMessage());
                    if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                        batchDao.saveFileReviewLog(fileInputId, "I9 Create Failed" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                    }
                    commonDao.saveAPILog(methodName, "Create I9 Employee | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, errorDuringI9Create, user.toString());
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
                        batchDao.saveFileReviewLog(fileInputId, "I9 Create Validation : Error in Permanent Address" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                    }
                    if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getBirthDate()))) {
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
                    eorEmployeeService.insertPermanentAddress(eorEmployeeDataDto);
                    eorEmployeeService.insertW4Fed(eorEmployeeDataDto);
                } else if (eorEmployeeDataDto.getAddressMessage().contains("Error in Mailing Address")) {
                    if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                        batchDao.saveFileReviewLog(fileInputId, "I9 Create Validation : Error in Mailing Address" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                    }
                    if (ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(i9FormData.getBirthDate()))) {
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
                    eorEmployeeService.insertMailingAddress(eorEmployeeDataDto);
                    eorEmployeeService.insertW4Fed(eorEmployeeDataDto);
                }
                if (e.getMessage().contains("Symmetry")) {
                    eorEmployeeService.insertPermanentAddress(eorEmployeeDataDto);
                    eorEmployeeService.insertW4Fed(eorEmployeeDataDto);
                    eorEmployeeDataDto.setMessage(addMsg + " | " + e.getMessage());
                } else {
                    eorEmpMappingDto.setExceptionMessage(e.getMessage());
                    commonDao.saveAPILog(methodName, "Create I9 Employee | " + capspayTrackingId, "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage()+ ExceptionUtils.getStackTrace(e), user.toString());
                    return eorEmpMappingDto;
                }
            }
            try {
                if (w4FormData != null) {
                    if (CommonUtil.nullCheck(w4FormData.getIsSkipped()) == 0) {
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, "W4 Create Started" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                        }
                        eorEmployeeDataDto = w4EmployeeDataMapping(employeeFormDataDto, fileInputId, employeeFormType, payrollInput.getPayrollInputId());
                        if (CommonUtil.nullCheck(source).equals("IPCP") && !CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty()) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, "W4 Create Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                            }
                            commonDao.saveAPILog(methodName, "W4 Create Validation | " + capspayTrackingId, eorEmployeeDataDto.getMessage(), user.toString());
                        } else if (!CommonUtil.nullCheck(source).equals("IPCP") && !CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty()) {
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
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, "W4 Create Completed" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                        }
                        if (CommonUtil.nullCheck(source).equals("IPCP")) {
                            this.insertingMessageIntoNotes(eorEmployeeDataDto.getEorEmployeeId().longValue(), "EOREM", effectiveDate, eorEmployeeDataDto.getUpdateUser(), "EOR created from Batch - "+capspayTrackingId);
                        }
                    } else {
                        //tc review log when isSkipped 1
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : isSkipped" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), w4FormData.getUpdateUser());
                        }
                        eorEmpMappingDto.setExceptionMessage("W4_Create : isSkipped");
                        return eorEmpMappingDto;
                    }
                }
            } catch (Exception e) {
                String errorDuringW4Create = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + org.apache.commons.lang.exception.ExceptionUtils.getStackTrace(e);
                EorEmployeeMappingDataDto exceptionMappingDto = new EorEmployeeMappingDataDto();
                if (e.getMessage() == null || e.getMessage().isEmpty()) {
                    exceptionMappingDto.setExceptionMessage(e.getMessage());
                    commonDao.saveAPILog(methodName, "Create W4 Employee | SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, errorDuringW4Create, user.toString());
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
                        batchDao.saveFileReviewLog(fileInputId, "W4 Create Validation : Error in Permanent Address" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                    }
                    eorEmployeeService.insertPermanentAddress(eorEmployeeDataDto);
                } else if (eorEmployeeDataDto.getAddressMessage().contains("Error in Mailing Address")) {
                    if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                        batchDao.saveFileReviewLog(fileInputId, "W4 Create Validation : Error in Mailing Address" + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                    }
                    eorEmployeeService.insertMailingAddress(eorEmployeeDataDto);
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
                    eorEmployeeService.insertW4Fed(eorEmployeeDataDto);
                } else {
                    exceptionMappingDto.setExceptionMessage(e.getMessage());
                    commonDao.saveAPILog(methodName, employeeFormType, e.getMessage() + "", user.toString());
                    return exceptionMappingDto;
                }
            }
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
            payrollInput.setUpdatedOn(new Date());
            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
            eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEmployeeTypeId());
            eorEmpMappingDto.setExceptionMessage(eorEmployeeDataDto.getMessage());
            return eorEmpMappingDto;
        }
        return eorEmpMappingDto;
    }

    public EorEmployeeMappingDataDto updateEmployee(EmployeeFormDataDto employeeFormDataDto, PayrollInput payrollInput) throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        EorEmployeeDataDto eorEmployeeDataDto = new EorEmployeeDataDto();
        I9FormDto i9FormData = employeeFormDataDto.getI9FormDto();
        W4FormDto w4FormData = employeeFormDataDto.getW4FormDto();
        PackageTrackingDetailsDto trackingDetailsData = employeeFormDataDto.getPackageTrackingDetailsDto();
        EorEmployeeMappingDataDto eorEmpMappingDto = new EorEmployeeMappingDataDto();
        NoteDto noteDto = new NoteDto();
        String source = "", ssn = "", employeeFormType = "", firstName = "", lastName = "";
        Integer user = 0, eorId = 0, employeeTypeId = 0, eorEmployeeId = 0, fileInputId = 0;
        if (i9FormData != null || w4FormData != null) {
            source = i9FormData != null ? i9FormData.getSource() : w4FormData.getSource();
            ssn = i9FormData != null ? i9FormData.getSsn() : w4FormData.getSsn();
            eorId = i9FormData != null ? i9FormData.getEorId() : w4FormData.getEorId();
            firstName = i9FormData != null ? i9FormData.getFirstName().toUpperCase() : w4FormData.getFirstName().toUpperCase();
            lastName = i9FormData != null ? i9FormData.getLastName().toUpperCase() : w4FormData.getLastName().toUpperCase();
            user = i9FormData != null ? i9FormData.getUpdateUser() : w4FormData.getUpdateUser();
            employeeTypeId = i9FormData != null ? i9FormData.getEmployeeTypeId() : w4FormData.getEmployeeTypeId();
            eorEmployeeId = i9FormData != null ? i9FormData.getEorEmployeeId() : w4FormData.getEorEmployeeId();
            employeeFormType = i9FormData != null ? "Update I9 Employee" : "Update W4 Employee";
        }
        eorEmployeeDataDto.setUpdateUser(user);
        String capspayTrackingId = trackingDetailsData != null ? trackingDetailsData.getCapspayTrackingId() : ApplicationConstants.EMPTY_STRING;
        String fileKeys = trackingDetailsData == null ? ApplicationConstants.EMPTY_STRING : trackingDetailsData.getFileKeys() == null ? ApplicationConstants.EMPTY_STRING : trackingDetailsData.getFileKeys();
        if (!ApplicationConstants.EMPTY_STRING.equals(fileKeys)) {
            fileInputId = batchDao.getFileInputIdByFileReferenceId(fileKeys, Long.valueOf(capspayTrackingId));
        }
        String chkLengthSSN = CommonUtil.nullCheck(ssn).length() < 9 ? CommonUtil.nullCheck(ssn) : ssn.substring(5, 9);
        String ssnValidation = CommonUtil.checkSSNIsValidOrNot(ssn);
        if (!ApplicationConstants.EMPTY_STRING.equals(ssnValidation)) {
            eorEmpMappingDto.setExceptionMessage(ssnValidation);
            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : " + ssnValidation + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
            }
            commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE", ssnValidation + " | " + eorEmployeeId, user.toString());
            return eorEmpMappingDto;
        }
        EorEmployeeMappingDataDto employeeMappingDto = new EorEmployeeMappingDataDto();
        employeeMappingDto = eorEmployeeService.getEorEmployeeMappingData(ssn, eorId, employeeTypeId);
        if (employeeMappingDto != null && CommonUtil.nullCheck(employeeMappingDto.getEorEmployeeMasterId()) == 0) {
            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : " + ApplicationConstants.EOR_MASTERID_NOTMATCHING + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
            }
            employeeMappingDto.setExceptionMessage(ApplicationConstants.EOR_MASTERID_NOTMATCHING);
            commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE", ApplicationConstants.EOR_MASTERID_NOTMATCHING, user.toString());
            return employeeMappingDto;
        }
        DateFormat df = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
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
                                batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : 'employeeStatus' is a required field | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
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
                                batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : Employee with 'Active' status cannot be updated with 'Draft' | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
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
                            batchDao.saveFileReviewLog(fileInputId, "I9 Update Started : | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                        }
                        eorEmployeeDataDto = i9EmployeeDataMapping(employeeFormDataDto, fileInputId);
                        if (!CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty() && eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A")) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, "I9 Update Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                            }
                            this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, eorEmployeeDataDto.getMessage());
                            commonDao.saveAPILog(methodName, "I9 Update Validation", eorEmployeeDataDto.getMessage(), user.toString());
                            eorEmpMappingDto.setExceptionMessage("I9 Update Validation : " + eorEmployeeDataDto.getMessage());
                            payrollInput.setIsErrored(0);
                            payrollInput.setIsProcessed(1);
                            payrollInput.setUpdatedOn(new Date());
                            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                            return eorEmpMappingDto;
                        } else if (!CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty() && eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D")) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, "I9 Update Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                            }
                            this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, eorEmployeeDataDto.getMessage());
                            commonDao.saveAPILog(methodName, "I9 Update Validation" , eorEmployeeDataDto.getMessage(), user.toString());
                        }
                        eorEmployeeDataDto.setLastPayrollInputId(payrollInput.getPayrollInputId());
                        eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, "I9 Update Completed : | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                        }
                    } else {
                        //tc review log when isSkipped 1
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : isSkipped | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                        }
                        eorEmpMappingDto.setExceptionMessage("I9_Update : isSkipped");
                        return eorEmpMappingDto;
                    }
                }

            } catch (Exception e) {
                String noteMsg = "";
                String errorDuringI9Update = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + org.apache.commons.lang.exception.ExceptionUtils.getStackTrace(e);
                if (e.getMessage() == null || e.getMessage().isEmpty()) {
                    payrollInput.setIsErrored(1);
                    payrollInput.setIsProcessed(0);
                    payrollInput.setUpdatedOn(new Date());
                    payrollInput.setException(errorDuringI9Update);
                    payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                    eorEmpMappingDto.setExceptionMessage(e.getMessage());
                    commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE_I9 | SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, errorDuringI9Update, user.toString());
                    return eorEmpMappingDto;
                }
                if (e.getMessage().contains("Symmetry")) {
                    noteMsg = e.getMessage();
                }
                if (eorEmployeeDataDto.getAddressMessage().contains("Error in Permanent Address")) {
                    noteMsg = "Not able to geocode address. Please verify for this permanent address |" + eorEmployeeDataDto.getpAddressLine1() + "|" + eorEmployeeDataDto.getpCity() + "|" + eorEmployeeDataDto.getpState() + "|" + eorEmployeeDataDto.getpCountry() + "|" + eorEmployeeDataDto.getpZip() + "|";
                    if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getpEorEmployeeAddressId() == null) {
                        eorEmployeeService.insertPermanentAddress(eorEmployeeDataDto);
                    } else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getpEorEmployeeAddressId() != null) {
                        this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeDataDto.getEorEmployeeId(), "P");
                        eorEmployeeDataDto.setpEorEmployeeAddressId(null);
                        eorEmployeeService.insertPermanentAddress(eorEmployeeDataDto);
                    }
                }
                if (eorEmployeeDataDto.getAddressMessage().contains("Error in Mailing Address")) {
                    noteMsg = "Not able to geocode address. Please verify for this mailing address |" + eorEmployeeDataDto.getMailingAddressLine1() + "|" + eorEmployeeDataDto.getMailingCity() + "|" + eorEmployeeDataDto.getMailingState() + "|" + eorEmployeeDataDto.getMailingCountry() + "|" + eorEmployeeDataDto.getMailingZip() + "|";
                    if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getMailingEorEmployeeAddressId() == null) {
                        eorEmployeeService.insertMailingAddress(eorEmployeeDataDto);
                    } else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getpEorEmployeeAddressId() != null) {
                        this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeDataDto.getEorEmployeeId(), "M");
                        eorEmployeeDataDto.setMailingEorEmployeeAddressId(null);
                        eorEmployeeService.insertMailingAddress(eorEmployeeDataDto);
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
                            batchDao.saveFileReviewLog(fileInputId, "W4 Update Started : | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                        }
                        eorEmployeeDataDto = w4EmployeeDataMapping(employeeFormDataDto, fileInputId, employeeFormType, payrollInput.getPayrollInputId());
                        if (!CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty() && eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("A")) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, "W4 Update Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                            }
                            this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, eorEmployeeDataDto.getMessage());
                            commonDao.saveAPILog(methodName, "W4 Update Validation", eorEmployeeDataDto.getMessage(), user.toString());
                            eorEmpMappingDto.setExceptionMessage("W4 Update Validation : " + eorEmployeeDataDto.getMessage());
                            payrollInput.setIsErrored(0);
                            payrollInput.setIsProcessed(1);
                            payrollInput.setUpdatedOn(new Date());
                            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                            return eorEmpMappingDto;
                        } else if (!CommonUtil.nullCheck(eorEmployeeDataDto.getMessage()).isEmpty() && eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D")) {
                            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                                batchDao.saveFileReviewLog(fileInputId, "W4 Update Validation : | "+ eorEmployeeDataDto.getMessage() + " | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                            }
                            this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, eorEmployeeDataDto.getMessage());
                            commonDao.saveAPILog(methodName, "W4 Update Validation " , eorEmployeeDataDto.getMessage(), user.toString());
                        }
                        eorEmployeeDataDto.setLastPayrollInputId(payrollInput.getPayrollInputId());
                        eorEmployeeService.saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, "W4 Update Completed : | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                        }
                    } else {
                        //tc review log when isSkipped 1
                        if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                            batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : isSkipped | " + "SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
                        }
                        eorEmpMappingDto.setExceptionMessage("W4_Update : isSkipped");
                        return eorEmpMappingDto;
                    }
                }
            } catch (Exception e) {
                String noteMsg = "";
                String errorDuringW4Update = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + org.apache.commons.lang.exception.ExceptionUtils.getStackTrace(e);
                if (e.getMessage() == null || e.getMessage().isEmpty()) {
                    commonDao.saveAPILog(methodName, "UPDATE_EMPLOYEE_W4 | SSN : " + chkLengthSSN + " | " + "LastName : " + lastName + " | " + "FirstName : " + firstName, errorDuringW4Update, w4FormData.getUpdateUser().toString());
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
                        eorEmployeeService.insertPermanentAddress(eorEmployeeDataDto);
                    } else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getpEorEmployeeAddressId() != null) {
                        this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeDataDto.getEorEmployeeId(), "P");
                        eorEmployeeDataDto.setpEorEmployeeAddressId(null);
                        eorEmployeeService.insertPermanentAddress(eorEmployeeDataDto);
                    }
                }
                if (eorEmployeeDataDto.getAddressMessage().contains("Error in Mailing Address")) {
                    noteMsg = "Not able to geocode address. Please verify for this mailing address |" + eorEmployeeDataDto.getMailingAddressLine1() + "|" + eorEmployeeDataDto.getMailingCity() + "|" + eorEmployeeDataDto.getMailingState() + "|" + eorEmployeeDataDto.getMailingCountry() + "|" + eorEmployeeDataDto.getMailingZip() + "|";
                    if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getMailingEorEmployeeAddressId() == null) {
                        eorEmployeeService.insertMailingAddress(eorEmployeeDataDto);
                    } else if (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D") && eorEmployeeDataDto.getMailingEorEmployeeAddressId() != null) {
                        this.eorEmployeeDao.updateEorEmployeeAddress(eorEmployeeDataDto.getEorEmployeeId(), "M");
                        eorEmployeeDataDto.setMailingEorEmployeeAddressId(null);
                        eorEmployeeService.insertMailingAddress(eorEmployeeDataDto);
                    }
                }
                if (e.getMessage().contains("SSN")) {
                    eorEmpMappingDto.setExceptionMessage(e.getMessage());
                    return eorEmpMappingDto;
                } else if (e.getMessage().contains("Not able to geocode address for W4")) {
                    eorEmpMappingDto.setExceptionMessage(e.getMessage());
                    return eorEmpMappingDto;
                }
                this.insertingMessageIntoNotes(eorEmployeeId.longValue(), "EOREM", effectiveDate, user, noteMsg);
                eorEmployeeDataDto.setMessage(" Not able to geocode address. Please verify");
                if (eorEmployeeDataDto.getEorEmployeeCurrentW4FederalId() != null) {
                    this.eorEmployeeDao.updateEorEmployeeCurrentW4Federal(eorEmployeeDataDto.getEorEmployeeId());
                    eorEmployeeDataDto.setEorEmployeeCurrentW4FederalId(null);
                    eorEmployeeService.insertW4Fed(eorEmployeeDataDto);
                }
            }
            Integer errCount = 0;
            if (i9FormData != null) {
                if (i9FormData.getIsReviewRequired() != 0 || i9FormData.getIsSkipped() != 0) {
                    if (!ApplicationConstants.EMPTY_STRING.equals(capspayTrackingId)) {
                        Long batchId = Long.parseLong(capspayTrackingId + "");
                        timecardDao.updatingIsCalcError(eorEmployeeDataDto.getSsn(), batchId, user, fileKeys);
                        errCount++;
                    }
                }
            }
            if (w4FormData != null) {
                if (w4FormData.getIsReviewRequired() != 0 || w4FormData.getIsSkipped() != 0) {
                    if (errCount < 1) {
                        if (!ApplicationConstants.EMPTY_STRING.equals(capspayTrackingId)) {
                            Long batchId = Long.parseLong(capspayTrackingId + "");
                            timecardDao.updatingIsCalcError(eorEmployeeDataDto.getSsn(), batchId, user, fileKeys);
                        }
                    }
                }
            }
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
            payrollInput.setUpdatedOn(new Date());
            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
            eorEmpMappingDto = eorEmployeeService.getEorEmployeeMappingData(eorEmployeeDataDto.getSsn(), eorEmployeeDataDto.getEorId(), eorEmployeeDataDto.getEmployeeTypeId());
            eorEmpMappingDto.setExceptionMessage(eorEmployeeDataDto.getMessage());
            return eorEmpMappingDto;
        } else {
            if (!CommonUtil.nullCheck(fileInputId).equals(0)) {
                batchDao.saveFileReviewLog(fileInputId, employeeFormType + " : Employee Doesn't Exist", Long.valueOf(capspayTrackingId), FileStatusEnum.Batch.getStatus(), user);
            }
            EorEmployeeMappingDataDto eorEmpMappingDataDto = new EorEmployeeMappingDataDto();
            eorEmpMappingDataDto.setExceptionMessage("Employee Doesn't Exist");
            return eorEmpMappingDataDto;
        }
    }

    @RequestMapping(value = "/externalController/getHireLocation", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getHireLocation(@RequestBody Map<String, Object> hireLocation) throws Exception {
        Map<String, Object> response = new LinkedHashMap<String, Object>();
        String errorMessage = null;
        GetHireLocationsParams[] valEnums = GetHireLocationsParams.values();
        Set<String> vals = hireLocation.keySet();
        for (String val : vals) {
            Boolean match = false;
            for (GetHireLocationsParams valEnum : valEnums) {
                if (valEnum.toString().equals(val)) {
                    match = true;
                    break;
                }
            }
            if (!match) {
                errorMessage = CommonUtil.invalidParams.getMessage();
                break;
            }
        }
        StringBuilder errorMsg = new StringBuilder();
        CrewTimeCardHtgDetails crewTimeCardHtgDetails = new CrewTimeCardHtgDetails();
        CrewTimecardHeaderDto tch = new CrewTimecardHeaderDto();
        Map<String, Object> clientDetails = new HashMap<String, Object>();
        Boolean isListAvaliable = false;
        Integer projectId = null;
        Integer clientId = null;
        String scheduleOccCode = null;
        Integer projectLocationId = null;
        String unionId = null;
        String source = null;
        Integer updateUser = null;
        String contractType = null;
        String clientType = null;
        Integer unionLocalId = null;
        String workStartDate = null;
        if (errorMessage == null) {
            try {
                scheduleOccCode = escapeHtml(hireLocation.get(GetHireLocationsParams.scheduleOccCode.toString()).toString());
                projectLocationId = (Integer) hireLocation.get(GetHireLocationsParams.projectLocationId.toString());
                projectId = (Integer) hireLocation.get(GetHireLocationsParams.projectId.toString());
                if (hireLocation.get(GetHireLocationsParams.unionId.toString()) != null) {
                    unionId = escapeHtml(hireLocation.get(GetHireLocationsParams.unionId.toString()).toString());
                }
                updateUser = (Integer) hireLocation.get(GetHireLocationsParams.updateUser.toString());
                source = hireLocation.get(GetHireLocationsParams.source.toString()).toString();
                unionLocalId = (Integer) hireLocation.get(GetHireLocationsParams.unionLocalId.toString());
                workStartDate = hireLocation.get(GetHireLocationsParams.workStartDate.toString()).toString();
            } catch (Exception e) {
                errorMessage = CommonUtil.invalidParams.getMessage();
            }
        }
        try {
            if (errorMessage != null) {
                throw new Exception(errorMessage);
            }
            if ("".equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(projectId) == 0 || CommonUtil.nullCheck(unionLocalId) == 0
                    || "".equals(CommonUtil.nullCheck(scheduleOccCode)) || CommonUtil.nullCheck(projectLocationId) == 0
                    || CommonUtil.nullCheck(updateUser) == 0 || "".equals(CommonUtil.nullCheck(workStartDate))) {
                throw CommonUtil.invalidParams;
            }

            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid source");
            }
            clientDetails = projectDao.getClientDetailsByProjectId(projectId);
            if (clientDetails != null && clientDetails.size() > 0) {
                clientType = (String) clientDetails.get("clientType");
                clientId = (Integer) clientDetails.get("clientId");
            }
            if (userService.isExternalUser(updateUser, clientId, projectId) != 1) {
                throw new Exception("Invalid user");
            }
            contractType = projectDao.getContractTypeByProjectId(projectId);

            tch.setProjectId(projectId);
            tch.setClientId(clientId);
            tch.setUnionId("".equals(unionId) ? null : unionId);
            tch.setContractType(contractType);
            tch.setClientType(clientType);
            tch.setOccupationCode(scheduleOccCode);
            tch.setProjectLocationId(projectLocationId);
            tch.setUnionLocalId(unionLocalId);
            tch.setWorkStartDate(workStartDate);
            tch.setUpdateUser(updateUser);

            crewTimeCardHtgDetails = crewTimecardService.getContractAndScheduleInformation(tch, true);
            List<Map<String, Object>> responseHireLocations = new ArrayList<Map<String, Object>>();
            if (!tch.getHireLocationList().isEmpty()) {
                isListAvaliable = true;
                tch.getHireLocationList().stream().forEach(o -> {
                    Map<String, Object> responseHireLocation = new LinkedHashMap<String, Object>();
                    responseHireLocation.put("hireLocationId", o.getHireLocationId());
                    responseHireLocation.put("hireLocationCode", o.getHireLocationCode());
                    responseHireLocation.put("hireLocationName", o.getHireLocationName());
                    responseHireLocations.add(responseHireLocation);
                });
            }
            response.put("isSuccess", isListAvaliable ? 1 : 0);
            response.put("message", isListAvaliable ? "Hire Location retrieved successfully" : "No Hire Location found for this combination");
            response.put("hireLocationList", isListAvaliable ? responseHireLocations : null);
        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;

    }

    @RequestMapping(value = "/externalController/getReimbursementsList", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getReimbursementsList(@RequestBody Map<String, Object> reimbursements) throws Exception {
        Map<String, Object> response = new LinkedHashMap<>();
        String errorMessage = null;
        GetReimbursementParams[] valEnums = GetReimbursementParams.values();
        Set<String> vals = reimbursements.keySet();
        for (String val : vals) {
            Boolean match = false;
            for (GetReimbursementParams valEnum : valEnums) {
                if (valEnum.toString().equals(val)) {
                    match = true;
                    break;
                }
            }
            if (!match) {
                errorMessage = "Incorrect Parameter entered";
                break;
            }
        }
        ObjectMapper mapper = new ObjectMapper();
        String searchParam = null;
        String source = null;
        Integer updateUser = null;

        if (errorMessage == null) {
            try {
                if (reimbursements.get(GetReimbursementParams.searchParam.toString()) != null) {
                    searchParam = reimbursements.get(GetReimbursementParams.searchParam.toString()).toString();
                }
                updateUser = (Integer) reimbursements.get(GetReimbursementParams.updateUser.toString());
                source = reimbursements.get(GetReimbursementParams.source.toString()).toString();
            } catch (Exception e) {
                errorMessage = "Invalid request parameter";
            }
        }
        try {
            if (errorMessage != null) {
                throw new Exception(errorMessage);
            }
            if ("".equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(updateUser) == 0) {
                throw new Exception("Invalid request parameter");
            }
            User user = clientCoordinatorDao.getUserById(updateUser);
            if (user == null || user.getDeleted() == 1 || user.getIsActive() == 0) {
                throw new Exception(INVALID_USER);
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Not valid source");
            }
            List<Map<String, Object>> responseReimbursementsList = expenseDao.getReimbursementsList(searchParam);
            if (responseReimbursementsList.isEmpty()) {
                throw new Exception("No Reimbursements found");
            }
            response.put("isSuccess", 1);
            response.put("reimbursementsList", responseReimbursementsList);
            response.put("message", "Reimbursements List retrieved successfully");
        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/externalController/getWorkStatusByParams", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getWorkStatusByParams(@RequestBody Map<String, Object> workStatus) throws Exception {
        Map<String, Object> responseWorkStatusList = new LinkedHashMap<>();
        String errorMessage = null;
        GetWorkZoneWorkStatusParams[] valEnums = GetWorkZoneWorkStatusParams.values();
        Set<String> vals = workStatus.keySet();
        for (String val : vals) {
            Boolean match = false;
            for (GetWorkZoneWorkStatusParams valEnum : valEnums) {
                if (valEnum.toString().equals(val)) {
                    match = true;
                    break;
                }
            }
            if (!match) {
                errorMessage = CommonUtil.invalidParams.getMessage();
                break;
            }
        }
        Integer projectId = null;
        String unionId = null;
        String source = null;
        Integer updateUser = null;
        String contractType = null;
        List<TCWorkStatusComboDto> workStatusComboList = new ArrayList<TCWorkStatusComboDto>();
        List<Map<String, Object>> workStatuses = new ArrayList<>();
        Map<String, Object> projectDetails = new HashMap<String, Object>();
        Integer isActive = null;
        if (errorMessage == null) {
            try {
                projectId = (Integer) workStatus.get(GetWorkZoneWorkStatusParams.projectId.toString());
                if (workStatus.get(GetWorkZoneWorkStatusParams.unionId.toString()) != null) {
                    unionId = escapeHtml(workStatus.get(GetWorkZoneWorkStatusParams.unionId.toString()).toString());
                }
                updateUser = (Integer) workStatus.get(GetReimbursementParams.updateUser.toString());
                source = workStatus.get(GetReimbursementParams.source.toString()).toString();
            } catch (Exception e) {
                errorMessage = CommonUtil.invalidParams.getMessage();
            }
        }
        try {
            if (errorMessage != null) {
                throw new Exception(errorMessage);
            }
            if ("".equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(projectId) == 0 || CommonUtil.nullCheck(updateUser) == 0) {

                throw CommonUtil.invalidParams;
            }
            projectDetails = projectDao.checkProjectId(projectId);
            if(projectDetails!=null) {
                isActive = (Integer) projectDetails.get("isActive");
            }
            if (CommonUtil.nullCheck(isActive) == 0) {
                throw new Exception("Invalid project");
            }
            if (userService.isExternalUser(updateUser, null, projectId) != 1) {
                throw new Exception("Invalid user");
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid source");
            }
            contractType = projectDao.getContractTypeByProjectId(projectId);
            workStatusComboList = workStatusService.getWorkStatusComboListByUnionId(contractType, CommonUtil.nullCheck(unionId), 1);
            if (workStatusComboList != null && workStatusComboList.size() > 0) {
                //workStatuses = workStatusComboList.stream().map(p -> p.getWorkStatusDescription()).collect(Collectors.toList());
                workStatusComboList.stream().forEach(p -> {
                    Map<String, Object> responseWorkStatus = new LinkedHashMap<String, Object>();
                    responseWorkStatus.put("workStatusId", p.getWorkStatusId());
                    responseWorkStatus.put("workStatus",p.getWorkStatusDescription());
                    workStatuses.add(responseWorkStatus);
                });
                responseWorkStatusList.put("isSuccess", 1);
                responseWorkStatusList.put("workStatuses", workStatuses);
                responseWorkStatusList.put("message", "Work Status retrieved successfully");
            } else {
                throw new Exception("No Work Status found for this combination");
            }
        } catch (Exception e) {
            responseWorkStatusList.put("isSuccess", 0);
            responseWorkStatusList.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return responseWorkStatusList;
    }

    @RequestMapping(value = "/externalController/getContractAndScheduleInformationByParams", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getContractAndScheduleInformationByParams(@RequestBody Map<String, Object> ContractAndScheduleInformation) throws Exception {
        Map<String, Object> response = new LinkedHashMap<String, Object>();
        String errorMessage = null;
        getContractAndScheduleInformationParams[] valEnums = getContractAndScheduleInformationParams.values();
        Set<String> vals = ContractAndScheduleInformation.keySet();
        for (String val : vals) {
            Boolean match = false;
            for (getContractAndScheduleInformationParams valEnum : valEnums) {
                if (valEnum.toString().equals(val)) {
                    match = true;
                    break;
                }
            }
            if (!match) {
                errorMessage = CommonUtil.invalidParams.getMessage();
                break;
            }
        }
        StringBuilder errorMsg = new StringBuilder();
        CrewTimeCardHtgDetails crewTimeCardHtgDetails = new CrewTimeCardHtgDetails();
        CrewTimecardHeaderDto tch = new CrewTimecardHeaderDto();
        Map<String, Object> clientDetails = new HashMap<String, Object>();
        Integer projectId = null;
        Integer clientId = null;
        String scheduleOccCode = null;
        Integer projectLocationId = null;
        String unionId = null;
        String source = null;
        Integer updateUser = null;
        String contractType = null;
        Integer hireLocationId = null;
        String clientType = null;
        Integer unionLocalId = null;
        String workStartDate = null;

        if (errorMessage == null) {
            try {
                if (ContractAndScheduleInformation.get(getContractAndScheduleInformationParams.hireLocationId.toString()) != null) {
                    hireLocationId = (Integer) ContractAndScheduleInformation.get(getContractAndScheduleInformationParams.hireLocationId.toString());
                }
                scheduleOccCode = escapeHtml(ContractAndScheduleInformation.get(getContractAndScheduleInformationParams.scheduleOccCode.toString()).toString());
                projectLocationId = (Integer) ContractAndScheduleInformation.get(getContractAndScheduleInformationParams.projectLocationId.toString());
                projectId = (Integer) ContractAndScheduleInformation.get(getContractAndScheduleInformationParams.projectId.toString());
                if (ContractAndScheduleInformation.get(getContractAndScheduleInformationParams.unionId.toString()) != null) {
                    unionId = escapeHtml(ContractAndScheduleInformation.get(getContractAndScheduleInformationParams.unionId.toString()).toString());
                }
                updateUser = (Integer) ContractAndScheduleInformation.get(getContractAndScheduleInformationParams.updateUser.toString());
                source = ContractAndScheduleInformation.get(getContractAndScheduleInformationParams.source.toString()).toString();
                unionLocalId = (Integer) ContractAndScheduleInformation.get(getContractAndScheduleInformationParams.unionLocalId.toString());
                workStartDate = ContractAndScheduleInformation.get(getContractAndScheduleInformationParams.workStartDate.toString()).toString();
            } catch (Exception e) {
                errorMessage = CommonUtil.invalidParams.getMessage();
            }
        }
        try {
            if (errorMessage != null) {
                throw new Exception(errorMessage);
            }
            if ("".equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(projectId) == 0 || CommonUtil.nullCheck(unionLocalId) == 0
                    || "".equals(CommonUtil.nullCheck(scheduleOccCode)) || CommonUtil.nullCheck(projectLocationId) == 0
                    || CommonUtil.nullCheck(updateUser) == 0 || "".equals(CommonUtil.nullCheck(workStartDate))) {
                throw CommonUtil.invalidParams;
            }

            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid source");
            }
            clientDetails = projectDao.getClientDetailsByProjectId(projectId);
            if (clientDetails != null && clientDetails.size() > 0) {
                clientType = (String) clientDetails.get("clientType");
                clientId = (Integer) clientDetails.get("clientId");
            }
            if (userService.isExternalUser(updateUser, clientId, projectId) != 1) {
                throw new Exception("Invalid user");
            }
            contractType = projectDao.getContractTypeByProjectId(projectId);

            tch.setProjectId(projectId);
            tch.setClientId(clientId);
            tch.setUnionId("".equals(unionId) ? null : unionId);
            tch.setContractType(contractType);
            tch.setClientType(clientType);
            tch.setOccupationCode(scheduleOccCode);
            tch.setProjectLocationId(projectLocationId);
            tch.setUnionLocalId(unionLocalId);
            tch.setWorkStartDate(workStartDate);
            tch.setUpdateUser(updateUser);
            tch.setHireLocationId(hireLocationId);

            crewTimeCardHtgDetails = crewTimecardService.getContractAndScheduleInformation(tch, false);
            if (tch.getMessageList() != null && tch.getMessageList().size() > 0) {
                throw new Exception(tch.getMessageList().get(0).getMessage());
            }
            response.put("isSuccess", 1);
            response.put("isHireLocationRequired", CommonUtil.nullCheck(tch.getIsRequiredHireLocation()));
            response.put("contractAndScheduleInformation", crewTimeCardHtgDetails);
            response.put("message", "Contract And Schedule Information retrievd successfully");
        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("isHireLocationRequired", CommonUtil.nullCheck(tch.getIsRequiredHireLocation()) == 1 ? 1 : 0);
            response.put("contractAndScheduleInformation", null);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/externalController/getEmployeeByEorEmployeeId", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getEmployeeByEorEmployeeId(@RequestBody Map<String, Object> eorEmpInput) throws Exception {
        Map<String, Object> response = new LinkedHashMap<String, Object>();
        try {
            Integer clientId = null;
            Integer eorEmployeeId = null;
            String last4Ofssn = eorEmpInput.get("last4ssn") + "";

            if (!"".equals(CommonUtil.nullCheck(eorEmpInput.get("clientId") + ""))) {
                clientId = Integer.valueOf(eorEmpInput.get("clientId") + "");
            } else {
                throw CommonUtil.invalidParams;
            }

            if (!"".equals(CommonUtil.nullCheck(eorEmpInput.get("eorEmployeeId") + ""))) {
                eorEmployeeId = Integer.valueOf(eorEmpInput.get("eorEmployeeId") + "");
            } else {
                throw CommonUtil.invalidParams;
            }
            if (!"".equals(CommonUtil.nullCheck(last4Ofssn))) {
                if (last4Ofssn.length() < 4) {
                    throw CommonUtil.invalidParams;
                }
                last4Ofssn = last4Ofssn.trim();
            } else {
                last4Ofssn = null;
            }

            Map<String, Object> clientEmployeeResult = clientEmployeeDao.getClientEmployeeByEorEmployeeId(clientId, eorEmployeeId, last4Ofssn);
            if (CommonUtil.isNullOrEmpty(clientEmployeeResult)) {
                throw new Exception("No client Employee for this combination");
            }
            response.put("isSuccess", 1);
            response.put("employee", clientEmployeeResult);
            response.put("message", "Employee retrieved successfully");

        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;

    }

    @RequestMapping(value = "/externalController/updateBatchStatusByBatchId", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> updateBatchStatusByBatchId(@RequestBody UpdateBatchDto updateBatchDto) throws Exception {
        updateBatchDto = encodeClass(UpdateBatchDto.class, updateBatchDto);
        Long batchId = updateBatchDto.getBatchId();
        String batchStatus = updateBatchDto.getBatchStatus();
        String userId = updateBatchDto.getUserId();
        String source = CommonUtil.nullCheck(updateBatchDto.getSource()).isEmpty() ? ApplicationConstants.EMPTY_STRING : updateBatchDto.getSource();
        PayrollInput payrollInputData = new PayrollInput();
        ObjectMapper mapper = new ObjectMapper();
        Map<String, Object> updateBatchresponse = new LinkedHashMap<String, Object>();
        String action = "";
        String validation = "";

        payrollInputData.setPayrollInput(mapper.writeValueAsString(updateBatchDto));
        payrollInputData.setPayrollInputSource(source);
        payrollInputData.setPayrollInputType("updateBatchStatusByBatchId");
        payrollInputData.setIsErrored(0);
        payrollInputData.setIsProcessed(1);
        payrollInputData = payrollInputDao.saveOrUpdatePayrollInput(payrollInputData, "".equals(CommonUtil.nullCheck(userId)) ? null : Integer.parseInt(userId.trim()));
        try {
            if (CommonUtil.nullCheck(batchId) == 0 || "".equals(CommonUtil.nullCheck(batchStatus)) || "".equals(CommonUtil.nullCheck(userId)) || "".equals(CommonUtil.nullCheck(source))) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid source");
            }
            if (userService.isExternalUser(Integer.valueOf(userId.trim()), null, null) != 1) {
                throw new Exception("Invalid user");
            }
            Boolean isExisting = false;
            BatchStatus[] ingStatus = BatchStatus.values();
            for (BatchStatus ibs : ingStatus) {
                if (ibs.getStatus().equalsIgnoreCase(batchStatus)) isExisting = true;
            }
            if (!isExisting) {
                throw new Exception("Invalid Batch Status");
            }
            if(CapsPayOneSource.equalsIgnoreCase(source) && !BatchStatus.Submitted.getStatus().equalsIgnoreCase(batchStatus)){
                throw new Exception("Only batch submission is allowed");
            }
            validation = CommonUtil.nullCheck(batchService.updateBatchValidation(batchId));
            if (!EMPTY_STRING.equals(validation)) {
                throw new Exception(validation);
            }
            if(BatchStatus.Submitted.toString().equalsIgnoreCase(batchStatus)){
                action = "Submit";
            }
            timecardService.updateBatch(batchId, Integer.valueOf(userId), batchStatus, 0, 0, 1, 0, action, null);

            updateBatchresponse.put("isSuccess", 1);
            updateBatchresponse.put("message", "Batch Status Updated Successfully");
            payrollInputData.setPayrollInputSent(mapper.writeValueAsString(updateBatchresponse));
            payrollInputData.setIsProcessed(1);
            payrollInputData.setIsErrored(0);
        } catch (Exception e) {
            updateBatchresponse.put("isSuccess", 0);
            updateBatchresponse.put("message", e.getMessage() != null && !e.getMessage().toString().contains("exception") ? e.getMessage() : ApplicationConstants.INTERNAL_ERROR);
            payrollInputData.setIsErrored(1);
            payrollInputData.setIsProcessed(0);
            payrollInputData.setException(ExceptionUtils.getStackTrace(e));
        }
        payrollInputData = payrollInputDao.saveOrUpdatePayrollInput(payrollInputData, "".equals(CommonUtil.nullCheck(userId)) ? null : Integer.parseInt(userId.trim()));
        if (updateBatchresponse.get("isSuccess").equals(1)) {
            Map<String, Object> input = new HashMap<String, Object>();
            input.put("batchId", batchId);
            input.put("action", "Update");
            CompletableFuture.runAsync(() -> {
                try {
                    payrollModificationsNotifierDao.payrollModificationsNotifier(input);
                } catch (Exception e) {
                    logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
                }
            });
        }
        return updateBatchresponse;
    }

    @RequestMapping(value = "/externalController/calculateTimecard", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    Map<String, Object> calculateTimecard(@RequestBody Map<String, Object> crewTimeCardInput) throws Exception {
        CrewTimecardHeaderDto timecardHeaderDto = new CrewTimecardHeaderDto();
        List<Map<String, Object>> timecardResponses = new ArrayList<Map<String, Object>>();
        List<String> htgErrorMessageList = new ArrayList<String>();
        List<String> htgWarningMessageList = new ArrayList<String>();
        ObjectMapper mapper = new ObjectMapper();
        PayrollInput payrollInput = new PayrollInput();
        Map<String, Object> timecardResponse;
        TimecardPaidGrossHeaderDto timecardPaidGrossHeaderDto = new TimecardPaidGrossHeaderDto();
        boolean isErrored = false;
        List<TimeCardMessageDto> messageList = new ArrayList<TimeCardMessageDto>();
        List<MessageDto> htgMessageList = new ArrayList<MessageDto>();

        Long timecardHeaderId = null;
        String source = null;
        Integer updateUser = null;

        try {
            CalculateTimecardParams[] valEnums = CalculateTimecardParams.values();
            validateInputParams(crewTimeCardInput, valEnums);

            try {
                timecardHeaderId = Long.parseLong(crewTimeCardInput.get(CalculateTimecardParams.timecardHeaderId.toString()).toString());
                updateUser = Integer.parseInt(crewTimeCardInput.get(CalculateTimecardParams.updateUser.toString().toString()).toString());
                source = crewTimeCardInput.get(CalculateTimecardParams.source.toString()).toString();
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if ("".equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(timecardHeaderId) == 0 || CommonUtil.nullCheck(updateUser) == 0) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("invalid source");
            }
            if (userService.isExternalUser(updateUser, null, null) != 1) {
                throw new Exception("invalid user");
            }
            Integer isTimecardExists = timecardDao.validateTimecardHeaderId(timecardHeaderId);
            if (isTimecardExists != 0) {
                timecardHeaderDto = crewTimecardService.getCrewTimecardHeaderDetail(timecardHeaderId, "3", false);
                if (timecardHeaderDto != null && timecardHeaderDto.getMessageList().isEmpty()) {
                    payrollInput.setPayrollInput(mapper.writeValueAsString(timecardHeaderDto));
                    payrollInput.setPayrollInputSource(source);
                    payrollInput.setPayrollInputType("ComputeTimecard");
                    payrollInput.setIsErrored(0);
                    payrollInput.setIsProcessed(1);
                    payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);

                    if(!CapsPayOneSource.equalsIgnoreCase(source)){
                        timecardPaidGrossHeaderDto.setTimecardHeaderId(timecardHeaderId);
                        timecardPaidGrossHeaderDto.setUpdateUser(updateUser);
                        timecardService.updateTimeCardStatus(timecardPaidGrossHeaderDto, TimecardHeaderStatusUtils.getStatusValue("RUNNING"));
                    }

                    timecardHeaderDto = crewTimecardController.saveOrUpdateCrewTimecard(timecardHeaderDto);

                    timecardResponse = new HashMap<String, Object>();
                    Long tchId = timecardHeaderDto.getTimecardHeaderId() != null ? (long) timecardHeaderDto.getTimecardHeaderId() : 0;
                    String errorMessages = timecardHeaderDto.getErrorMessage() != null ? timecardHeaderDto.getErrorMessage().toString() : null;
                    //fringeErrorList = fringeService.getTimecardMessagesList(Math.toIntExact(tchId));
                    Boolean isSuccess = CommonUtil.nullCheck(timecardHeaderDto.getIsSucces()) == 0 ? false : true;
                    if (!timecardHeaderDto.getMessageList().isEmpty()) {
                        for (MessageDto messages : timecardHeaderDto.getMessageList()) {
                            String warningMessage = messages.getMessage();
                            htgWarningMessageList.add(warningMessage);
                        }
                    }
                    if (CommonUtil.nullCheck(timecardHeaderDto.getIsMinWageError()) != 0 && timecardHeaderDto.getIsMinWageError() == 1) {
                        String minWageMessage = "MINIMUM WAGE RATES MAY NOT MEET GUIDELINES (SUCH RATES DIFFER BASED ON EMPLOYER SIZE AND SPECIFIC WORK LOCATION). IT IS THE COMMON LAW EMPLOYERS RESPONSIBILITY TO ENSURE APPROPRIATE MINIMUM WAGE RATES ARE PAID." + "\n" +
                                "PLEASE CONTACT CAPS DIRECTLY SHOULD YOU NEED ANY MODIFICATIONS. PROCEEDING WITH THE DEFAULT RATE ASSUMES THE COMMON LAW EMPLOYERS ACKNOWLEDGEMENT AND LIABILITY.";
                        htgWarningMessageList.add(minWageMessage);
                    }
                    if (CommonUtil.nullCheck(timecardHeaderDto.getIsExemptWageError()) != 0 && timecardHeaderDto.getIsExemptWageError() == 1) {
                        String exemptWageMessage = "THE PROVIDED RATE MAY NOT MEET REQUIREMENTS FOR EXEMPT POSITIONS (SUCH MINIMUMS DIFFER BASED ON EMPLOYER WORK LOCATION AND OTHER FACTORS). IT IS THE COMMON LAW EMPLOYERS RESPONSIBILITY TO ENSURE APPROPRIATE MINIMUM RATES ARE PAID FOR EXEMPT POSITIONS." + "\n" +
                                "PLEASE CONTACT CAPS DIRECTLY SHOULD YOU NEED ANY MODIFICATIONS. PROCEEDING WITH THE PROVIDED RATE ASSUMES THE COMMON LAW EMPLOYERS ACKNOWLEDGEMENT AND LIABILITY.";
                        htgWarningMessageList.add(exemptWageMessage);
                    }
                    /*if (fringeErrorList != null && !fringeErrorList.isEmpty()) {
                        for (TimeCardMessageDto fringeError : fringeErrorList) {
                            htgWarningMessageList.add(fringeError.getComputeMessage());
                        }
                    }*/

                    timecardResponse.put("isSuccess", isSuccess ? 1 : 0);
                    timecardResponse.put("message", isSuccess ? "Timecard computed successfully." : "Error in saving timecards. Please contact capspay support!");
                    timecardResponse.put("timecardHeaderId", tchId == 0 ? null : tchId);
                    String newline = System.getProperty("line.separator");
                    if (!CollectionUtils.isEmpty(htgWarningMessageList)) {
                        String warning = "";
                        for (String warnMessage : htgWarningMessageList) {
                            warning += warnMessage + newline;
                            timecardResponse.put("warning", warning);
                        }
                    }
                    timecardResponses.add(timecardResponse);
                    payrollInput.setPayrollInputSent(mapper.writeValueAsString(timecardResponses));
                    payrollInput.setIsProcessed(1);
                    if( !CapsPayOneSource.equalsIgnoreCase(source)){
                        if (timecardHeaderDto.getMessageList() != null && !timecardHeaderDto.getMessageList().isEmpty()) {
                            // read HTG messages
                            htgMessageList = timecardHeaderDto.getMessageList();
                            TimeCardMessageDto htgDto;
                            for (MessageDto htgMessage : htgMessageList) {
                                if(htgMessage.getMessage().contains("Client COI is expired")) {
                                    continue;
                                }
                                htgDto = new TimeCardMessageDto();
                                htgDto.setBatchId(timecardHeaderDto.getBatchId());
                                htgDto.setTimecardHeaderId(timecardHeaderId);
                                htgDto.setSSN(timecardHeaderDto.getSsn());
                                htgDto.setCreatedOn(new Date());
                                htgDto.setProcessType("HTG");
                                if (htgMessage.getIsError() == 1 || timecardHeaderDto.getIsSucces() == 0) {
                                    htgDto.setSeverity("E");
                                    isErrored = true;
                                } else {
                                    htgDto.setSeverity("W");
                                }
                                if(htgMessage.getMessage().contains("is expired. Please select another job title")) {
                                    continue;
                                }else {
                                    htgDto.setComputeMessage(timecardHeaderDto.getFirstName() + " " + timecardHeaderDto.getLastName() + " FOR " + timecardHeaderDto.getStartOfWeek() + " - " + htgMessage.getMessage());
                                }
                                htgDto.setDeleted(0);
                                htgDto.setUpdateUser(updateUser);
                                if(!(htgMessage.getMessage().equalsIgnoreCase(ApplicationConstants.HOME_PLAN_CONTRACT))) {
                                    messageList.add(htgDto);
                                }
                            }
                            timecardService.insertHtgMessages(messageList);
                        }
                        if(isSuccess){
                            timecardService.updateTimeCardStatus(timecardPaidGrossHeaderDto, TimecardHeaderStatusUtils.getStatusValue("PROCESSED"));
                        }else{
                            timecardService.updateTimeCardStatus(timecardPaidGrossHeaderDto, TimecardHeaderStatusUtils.getStatusValue("ERRORED"));
                        }
                    }
                } else {
                    if (timecardHeaderDto != null && !timecardHeaderDto.getMessageList().isEmpty()) {
                        for (MessageDto messages : timecardHeaderDto.getMessageList()) {
                            htgErrorMessageList.add(messages.getMessage());
                        }
                        throw new Exception(htgErrorMessageList.toString());
                    } else {
                        throw new Exception("get timecard details result is empty");
                    }
                }
            } else {
                throw new Exception("given timecard is not available in Capspay");
            }
        } catch (Exception e) {
            timecardResponse = new HashMap<String, Object>();
            timecardResponse.put("isSuccess", 0);
            timecardResponse.put("message", "Timecard calculation failed because " + (e.getMessage().toLowerCase().contains("exception") ? "of Internal Server Error" : e.getMessage()));
            timecardResponses.add(timecardResponse);
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);
            payrollInput.setException(e.getMessage());

            if(!CapsPayOneSource.equalsIgnoreCase(source)){
                timecardService.updateTimeCardStatus(timecardPaidGrossHeaderDto, TimecardHeaderStatusUtils.getStatusValue("ERRORED"));
            }
        }
        if(CommonUtil.nullCheck(payrollInput.getPayrollInputId())!=0) {
            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);
        }
        if (timecardResponse.get("isSuccess").equals(1)) {
            Map<String, Object> input = new HashMap<String, Object>();
            input.put("timecardHeaderId", timecardHeaderId);
            input.put("action", "Update");
            CompletableFuture.runAsync(() -> {
                try {
                    payrollModificationsNotifierDao.payrollModificationsNotifier(input);
                } catch (Exception e) {
                    logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
                }
            });
        }
        return timecardResponse;
    }

    @RequestMapping(value = "/externalController/getWorkZoneByParams", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getWorkZoneByParams(@RequestBody Map<String, Object> workZone) throws Exception {
        Map<String, Object> responseWorkZoneList = new LinkedHashMap<>();
        String errorMessage = null;
        GetWorkZoneWorkStatusParams[] valEnums = GetWorkZoneWorkStatusParams.values();
        Set<String> vals = workZone.keySet();
        for (String val : vals) {
            Boolean match = false;
            for (GetWorkZoneWorkStatusParams valEnum : valEnums) {
                if (valEnum.toString().equals(val)) {
                    match = true;
                    break;
                }
            }
            if (!match) {
                errorMessage = CommonUtil.invalidParams.getMessage();
                break;
            }
        }
        Integer projectId = null;
        String unionId = null;
        String source = null;
        Integer updateUser = null;
        String contractType = null;
        List<WorkZoneDto> workZoneList = new ArrayList<WorkZoneDto>();
        List<Map<String, Object>> workZones = new ArrayList<>();
        Map<String, Object> projectDetails = new HashMap<String, Object>();
        Integer isActive = null;

        if (errorMessage == null) {
            try {
                projectId = (Integer) workZone.get(GetWorkZoneWorkStatusParams.projectId.toString());
                if (workZone.get(GetWorkZoneWorkStatusParams.unionId.toString()) != null) {
                    unionId = escapeHtml(workZone.get(GetWorkZoneWorkStatusParams.unionId.toString()).toString());
                }
                updateUser = (Integer) workZone.get(GetReimbursementParams.updateUser.toString());
                source = workZone.get(GetReimbursementParams.source.toString()).toString();
            } catch (Exception e) {
                errorMessage = CommonUtil.invalidParams.getMessage();
            }
        }
        try {
            if (errorMessage != null) {
                throw new Exception(errorMessage);
            }
            if ("".equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(projectId) == 0 || CommonUtil.nullCheck(updateUser) == 0) {
                throw CommonUtil.invalidParams;
            }

            projectDetails = projectDao.checkProjectId(projectId);
            if(projectDetails!=null) {
                isActive = (Integer) projectDetails.get("isActive");
            }
            if (CommonUtil.nullCheck(isActive) == 0) {
                throw new Exception("Invalid project");
            }
            if (userService.isExternalUser(updateUser, null, projectId) != 1) {
                throw new Exception("Invalid user");
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid source");
            }
            contractType = projectDao.getContractTypeByProjectId(projectId);
            workZoneList = workZoneService.getWorkZoneComboListByUnionId(contractType, CommonUtil.nullCheck(unionId));
            if (workZoneList != null && workZoneList.size() > 0) {
                //workZones = workZoneList.stream().map(p -> p.getWorkZone()).collect(Collectors.toList());
                workZoneList.stream().forEach(p -> {
                    Map<String, Object> responseWorkZone = new LinkedHashMap<>();
                    responseWorkZone.put("workZoneId", p.getWorkZoneId());
                    responseWorkZone.put("workZone", p.getWorkZone());
                    workZones.add(responseWorkZone);
                });
                responseWorkZoneList.put("isSuccess", 1);
                responseWorkZoneList.put("workZone", workZones);
                responseWorkZoneList.put("message", "Work Zone retrievd successfully");
            } else {
                throw new Exception("No Work Zone found for this combination");
            }
        } catch (Exception e) {
            responseWorkZoneList.put("isSuccess", 0);
            responseWorkZoneList.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return responseWorkZoneList;
    }

    @RequestMapping(value = "/externalController/getBEARFileRefId", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public Map<String, Object> getBEARFileRefId(@RequestBody Map<String, Object> params) throws Exception {
        Map<String, Object> response = new HashMap<String, Object>();
        try {
            getReportsParams[] valEnums = getReportsParams.values();
            Set<String> vals = params.keySet();
            for (String val : vals) {
                Boolean match = false;
                for (getReportsParams valEnum : valEnums) {
                    if (valEnum.toString().equals(val)) {
                        match = true;
                        break;
                    }
                }
                if (!match) {
                    throw CommonUtil.invalidParams;
                }
            }
            String path = "";
            String reportName = "";
            Long batchId = 0l;
            String source = "";
            Integer updateUser = 0;
            Integer projectId = 0;
            Integer eorId = 0;
            try {
                batchId = Long.valueOf(params.get(getReportsParams.batchId.toString()).toString());
                updateUser = (Integer) params.get(getReportsParams.updateUser.toString());
                source = params.get(getReportsParams.source.toString()).toString();
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            Map<String, Object> requestParams = new LinkedHashMap<>();

            if (CommonUtil.nullCheck(batchId) == 0) {
                throw CommonUtil.invalidParams;
            }
            Map<String, Object> projectDetails = projectDao.getProjectDetailsByBatchId(batchId);
            if (projectDetails != null && projectDetails.size() > 0) {
                projectId = (Integer) projectDetails.get("projectId");
                eorId = (Integer) projectDetails.get("eorId");
            }
            RequestAttributes requestAttributes = RequestContextHolder.getRequestAttributes();
            HttpServletResponse responses = ((ServletRequestAttributes) requestAttributes).getResponse();

            String rptName = submitReportService.getBatchEntryAuditReportName(projectId);
            Map<String, Object> parameters = new HashMap<String, Object>();
            parameters.put("pBatch_from", batchId.toString());
            parameters.put("pBatch_to", batchId.toString());
            parameters.put("pUserId", Long.valueOf(updateUser).longValue());
            parameters.put("pAggregateBy", "Timecard");
            parameters.put("pRadioButton", "Contract Type");
            parameters.put("peor", Long.valueOf(eorId.toString()).longValue());
            parameters.put("pReportId", 1);
            parameters.put("reportName", rptName);
            logger.info(" Parameters : " + parameters);
            Map<String, String> results = timecardService.generateBatchEntryAuditReport(parameters);

            File report = submitReportService.displayReport(results.get("reportName"), updateUser, responses);
            path = report.getPath();
            reportName = report.getName();
            ResponseEntity<Map<String, String>> s3ResponseMap = s3Service.sendtoS3(path, reportName);
            if (s3ResponseMap != null) {
                Map<String, String> s3Response = s3ResponseMap.getBody();
                if (s3Response != null) {
                    if ("".equals(s3Response.get("errorMessage"))) {
                        response.put("isSuccess", 1);
                        response.put("preSignedURL", s3Response.get("preSignedURL"));
                        response.put("expTimeSeconds", s3Response.get("expTimeSeconds"));
                    } else {
                        response.put("isSuccess", 0);
                        response.put("message", "Internal Server Error");
                    }
                }
            }

        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("Message", e.getMessage() == null ? "Reference Id not found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/externalController/getTCRFileRefId", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public Map<String, Object> getTCRFileRefId(@RequestBody Map<String, Object> params) throws Exception {
        Map<String, Object> response = new LinkedHashMap<String, Object>();
        try {
            getReportsParams[] valEnums = getReportsParams.values();
            Set<String> vals = params.keySet();
            for (String val : vals) {
                Boolean match = false;
                for (getReportsParams valEnum : valEnums) {
                    if (valEnum.toString().equals(val)) {
                        match = true;
                        break;
                    }
                }
                if (!match) {
                    throw CommonUtil.invalidParams;
                }
            }
            String path = "";
            String reportName = "";
            Long batchId;
            List<Long> timecardHeaderIds = new ArrayList<Long>();
            String source;
            Integer updateUser;
            try {
                if (params.get(getReportsParams.timecardHeaderIds.toString()) != null) {
                    timecardHeaderIds = (List<Long>) params.get(getReportsParams.timecardHeaderIds.toString());
                }
                batchId = Long.valueOf(params.get(getReportsParams.batchId.toString()).toString());
                updateUser = (Integer) params.get(getReportsParams.updateUser.toString());
                source = params.get(getReportsParams.source.toString()).toString();
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            Map<String, String> requestParams = new LinkedHashMap<>();

            if (CommonUtil.nullCheck(batchId) == 0) {
                throw CommonUtil.invalidParams;
            }

            RequestAttributes requestAttributes = RequestContextHolder.getRequestAttributes();
            HttpServletResponse responses = ((ServletRequestAttributes) requestAttributes).getResponse();

            requestParams.put("batch_key", batchId.toString());
            requestParams.put("header_key", timecardHeaderIds.isEmpty() ? null : timecardHeaderIds.toString());
            requestParams.put("only_flagged", "0");
            requestParams.put("only_having_notes", "0");
            requestParams.put("reportName", ApplicationConstants.tcReportName);
            Map<String, String> results = timecardService.generateTcReport(requestParams);
            File report = submitReportService.displayReport(results.get("reportName"), updateUser, responses);
            path = report.getPath();
            reportName = report.getName();
            ResponseEntity<Map<String, String>> s3ResponseMap = s3Service.sendtoS3(path, reportName);
            if (s3ResponseMap != null) {
                Map<String, String> s3Response = s3ResponseMap.getBody();
                if (s3Response != null) {
                    if ("".equals(s3Response.get("errorMessage"))) {
                        response.put("isSuccess", 1);
                        response.put("preSignedURL", s3Response.get("preSignedURL"));
                        response.put("expTimeSeconds", s3Response.get("expTimeSeconds"));
                    } else {
                        response.put("isSuccess", 0);
                        response.put("message", "Internal Server Error");
                    }
                }
            }
        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("Message", e.getMessage() == null ? "Reference Id not found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/externalController/getTCRFileURL", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public Map<String, Object> getTCRFileURL(@RequestBody Map<String, Object> params) throws Exception {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            // Validate input parameters
            tcrFileValidParams[] validParams = tcrFileValidParams.values();
            validateInputParams(params, validParams);

            String path = "";
            String reportName = "";

            String source = params.get("source").toString();
            Integer updateUser = Integer.parseInt(params.get("updateUser").toString());

            Map<String, String> requestParams = new LinkedHashMap<>();

            RequestAttributes requestAttributes = RequestContextHolder.getRequestAttributes();
            HttpServletResponse responses = ((ServletRequestAttributes) requestAttributes).getResponse();

            // Serialize the params map to a JSON string
            ObjectMapper objectMapper = new ObjectMapper();
            String jsonParams = objectMapper.writeValueAsString(params);

            requestParams.put("tcJson", jsonParams);
            requestParams.put("only_flagged", "0");
            requestParams.put("only_having_notes", "0");
            requestParams.put("reportName", ApplicationConstants.TC_MULTIPLE_BATCHES_REPORTNAME);
            Map<String, String> results = timecardService.generateTcReport(requestParams);
            File report = submitReportService.displayReport(results.get("reportName"), updateUser, responses);
            if (report != null){
            path = report.getPath();
            reportName = report.getName();
            ResponseEntity<Map<String, String>> s3ResponseMap = s3Service.sendtoS3(path, reportName);
            if (s3ResponseMap != null) {
                Map<String, String> s3Response = s3ResponseMap.getBody();
                if (s3Response != null) {
                    if ("".equals(s3Response.get("errorMessage"))) {
                        response.put("isSuccess", 1);
                        response.put("preSignedURL", s3Response.get("preSignedURL"));
                        response.put("expTimeSeconds", s3Response.get("expTimeSeconds"));
                    } else {
                        response.put("isSuccess", 0);
                        response.put("message", "Internal Server Error");
                    }
                }
            }
            }else{
                response.put("isSuccess", 0);
                response.put("message", "No data available for this batch");
            }

        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("Message", e.getMessage() == null ? "Reference Id not found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    private void validateInputParams(Map<String, Object> params, Enum[] validParams) throws Exception {
        // Validate the required fields in the input JSON
        for (Enum validParam : validParams) {
            if (!params.containsKey(validParam.toString())) {
                throw new Exception("Missing Valid parameter");
            }
        }
        // Validate that params do not contain any other keys
        for (String key : params.keySet()) {
            boolean isValidKey = false;
            for (Enum validParam : validParams) {
                if (key.equals(validParam.toString())) {
                    isValidKey = true;
                    break;
                }
            }

            if (!isValidKey) {
                throw new Exception("Invalid parameter: " + key);
            }
        }
    }

    @RequestMapping(value = "/externalController/updateProjectLocations", method = RequestMethod.POST, headers = "Accept=application/json")
    public List<Map<String, Object>> updateProjectLocations(@RequestBody Map<String, Object> params) throws Exception {
        logger.info("ProjectLocationServiceImpl -> updateProjectLocations");
        List<Map<String, Object>> responseList = new ArrayList<>();
        Map<String, Object> response;
        // Validate input parameters
        FetchProjectLocationParams[] validParams = FetchProjectLocationParams.values();
        validateInputParams(params, validParams);
        List<ProjectLocationDto> projectLocations = projectLocationDao.fetchProjectLocations(params.get("clientId") != null ? Integer.valueOf(params.get("clientId").toString()) : null, params.get("projectId") != null ? Integer.valueOf(params.get("projectId").toString()) : null, params.get("state") != null ? params.get("state").toString() : null);
        if (projectLocations != null && projectLocations.isEmpty()) {
            response = new HashMap<>();
            response.put("isSuccess", 0);
            response.put("message", "No Project Locations found for this combination");
            responseList.add(response);
        }
        for (ProjectLocationDto projectLocationDto : projectLocations) {
            try {
                projectLocationService.saveOrUpdateProjectLocation(projectLocationDto);
                commonDao.saveAPILog("updateProjectLocations", "ProjectLocations", projectLocationDto.getProjectLocationId() + " Project Location saved successfully ", null);
                response = new HashMap<>();
                response.put("isSuccess", 1);
                response.put("message", projectLocationDto.getProjectLocationId() + " Project Location saved successfully");
                responseList.add(response);
            } catch (Exception e) {
                logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
                commonDao.saveAPILog("updateProjectLocations", "ProjectLocations", projectLocationDto.getProjectLocationId() + " Exception Message : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + e.getMessage(), null);
                response = new HashMap<>();
                response.put("isSuccess", 0);
                response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error": e.getMessage());
                responseList.add(response);
            }
        }
        return responseList;
    }

    @RequestMapping(value = "/externalController/getBatchDetailsByBatchId", method = RequestMethod.POST, headers = "Accept=application/json")
    public Map<String, Object> getBatchDetailsByBatchId(@RequestBody Map<String, Object> batchInput) throws Exception {
        GetBatchDetailsByBatchIdsParams[] validParams = GetBatchDetailsByBatchIdsParams.values();
        validateInputParams(batchInput, validParams);
        Long batchId = null;
        Long projectId = null;
        Map<String, Object> responseParams = new HashMap<String, Object>();
        Map<String, Object> response = new HashMap<String, Object>();

        try {
            try{
                batchId = Long.valueOf(batchInput.get(GetBatchDetailsByBatchIdsParams.batchId.toString()).toString());
                projectId = Long.valueOf(batchInput.get(GetBatchDetailsByBatchIdsParams.projectId.toString()).toString());
            }catch (Exception e){
                throw CommonUtil.invalidParams;
            }
            if(CommonUtil.nullCheck(batchId) == 0 || CommonUtil.nullCheck(projectId) == 0){
                throw CommonUtil.invalidParams;
            }

            response = batchService.getBatchDetailsByBatchId(batchId, projectId);

            if (response == null) {
                responseParams = new HashMap<String, Object>();
                responseParams.put("isSuccess", 0);
                responseParams.put("Message", "Batch details not found for this combination");
                responseParams.put("batchDetails", null);
            } else {
                response.put("isDeleted", response.get("isDeleted") == null ? 0 : response.get("isDeleted").equals(true) ? 1 : 0);
                responseParams.put("isSuccess", 1);
                responseParams.put("Message", "Batch details retrieved successfully");
                responseParams.put("batchDetails", response);
            }
        } catch (Exception e) {
            responseParams.put("isSuccess", 0);
            responseParams.put("Message", e.getMessage() == null ? "Batch details not found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
            responseParams.put("batchDetails", null);
        }
        return responseParams;
    }

    @RequestMapping(value = "/externalController/getTimecardDetailsByBatchId", method = RequestMethod.POST, headers = "Accept=application/json")
    public Map<String, Object> getTimecardDetailsByBatchId(@RequestBody Map<String, Object> params) throws Exception {
        Map<String, Object> responseParams = new LinkedHashMap<String, Object>();
        try {
            GetTimecardDetailsByBatchIdParams[] valEnums = GetTimecardDetailsByBatchIdParams.values();
            this.validateInputParams(params, valEnums);
            Long batchId= null;
            Long timecardHeaderId;
            String source;
            Integer updateUser;
            try {
                if(params.get(GetTimecardDetailsByBatchIdParams.batchId.toString()) != null){
                    batchId = Long.valueOf(params.get(GetTimecardDetailsByBatchIdParams.batchId.toString()).toString());
                }
                timecardHeaderId = Long.valueOf(params.get(GetTimecardDetailsByBatchIdParams.timecardHeaderId.toString()).toString());
                updateUser = (Integer) params.get(GetTimecardDetailsByBatchIdParams.updateUser.toString());
                source = params.get(GetTimecardDetailsByBatchIdParams.source.toString()).toString();
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if ( CommonUtil.nullCheck(timecardHeaderId) == 0
                    || CommonUtil.nullCheck(updateUser) == 0
                    || "".equals(CommonUtil.nullCheck(source))) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }
            if (userService.isExternalUser(updateUser, null, null) == 0) {
                throw new Exception("Invalid User");
            }
            String responses = timecardService.getTimecardDetailsByBatchId(batchId, timecardHeaderId);

            if (responses == null || responses.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "Timecard Detail not found this combination");
                responseParams.put("timecardDetails", null);
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Batch details retrieved successfully");
                responseParams.put("timecardDetails", responses);
            }
        } catch (Exception e) {
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "Batch details not found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
            responseParams.put("timecardDetails", null);
        }
        return responseParams;
    }

    @RequestMapping(value = "/externalController/getPointZeroFileURL", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public Map<String, Object> getPointZeroFileURL(@RequestBody Map<String, Object> params) throws Exception {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            // Validate input parameters
            pointZerovalidParams[] validParams = pointZerovalidParams.values();
            validateInputParams(params, validParams);

            String path = "";
            String reportName = "";

            Integer batchId = (Integer) params.get("batchId");

            if (CommonUtil.nullCheck(batchId) == 0) {
                throw CommonUtil.invalidParams;
            }

            RequestAttributes requestAttributes = RequestContextHolder.getRequestAttributes();
            HttpServletResponse responses = ((ServletRequestAttributes) requestAttributes).getResponse();

            File report = submitReportService.pointZeroReport(batchId, responses);
           if (report !=null) {
               path = report.getPath();
               reportName = report.getName();
               ResponseEntity<Map<String, String>> s3ResponseMap = s3Service.sendtoS3(path, reportName);
               if (s3ResponseMap != null) {
                   Map<String, String> s3Response = s3ResponseMap.getBody();
                   if (s3Response != null) {
                       if ("".equals(s3Response.get("errorMessage"))) {
                           response.put("isSuccess", 1);
                           response.put("preSignedURL", s3Response.get("preSignedURL"));
                           response.put("expTimeSeconds", s3Response.get("expTimeSeconds"));
                       } else {
                           response.put("isSuccess", 0);
                           response.put("message", "Internal Server Error");
                       }
                   }
               }
           } else {
               response.put("isSuccess", 0);
               response.put("message", "No data available for this batch");
           }

        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("Message", e.getMessage() == null ? "Reference Id not found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/externalController/getProjectDetailsByProjectId", method = RequestMethod.POST, headers = "Accept=application/json")
    public Map<String, Object> getProjectDetailsByProjectId(@RequestBody Map<String, Object> params) throws Exception {
        Map<String, Object> responseParams = new LinkedHashMap<String, Object>();
        try {
            GetProjectDetailsByProjectIdParams[] valEnums = GetProjectDetailsByProjectIdParams.values();
            validateInputParams(params, valEnums);
            Integer projectId;
            Long timecardHeaderId;
            String source;
            Integer updateUser;
            try {
                projectId = (Integer) params.get(GetProjectDetailsByProjectIdParams.projectId.toString());
                updateUser = (Integer) params.get(GetProjectDetailsByProjectIdParams.updateUser.toString());
                source = params.get(GetProjectDetailsByProjectIdParams.source.toString()).toString();
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(projectId) == 0
                    || CommonUtil.nullCheck(updateUser) == 0
                    || "".equals(CommonUtil.nullCheck(source))) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }
            if (userService.isExternalUser(updateUser, null, null) == 0) {
                throw new Exception("Invalid User");
            }
            Map<String, Object> responses = projectDao.getProjectDetailsByProjectId(projectId);

            if (responses == null || responses.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "Project details not found.");
                responseParams.put("projectDetails", null);
            } else {
                responses.put("isTaxIncentiveProject", responses.get("isTaxIncentiveProject") == null ? 0 : responses.get("isTaxIncentiveProject").equals(true) ? 1 : 0);
                responses.put("isDeleted", responses.get("isDeleted") == null ? 0 : responses.get("isDeleted").equals(true) ? 1 : 0);
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Project details retrieved successfully");
                responseParams.put("projectDetails", responses);
            }
        } catch (Exception e) {
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "Batch details not found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
            responseParams.put("projectDetails", null);
        }
        return responseParams;
    }

    @RequestMapping(value = "/externalController/getClientDetailsByClientId", method = RequestMethod.POST, headers = "Accept=application/json")
    public Map<String, Object> getClientDetailsByClientId(@RequestBody Map<String, Object> params) throws Exception {
        Map<String, Object> responseParams = new LinkedHashMap<String, Object>();
        try {
            GetClientDetailsByClientIdParams[] valEnums = GetClientDetailsByClientIdParams.values();
            validateInputParams(params, valEnums);

            Integer clientId;
            Long timecardHeaderId;
            String source;
            Integer updateUser;
            try {
                clientId = (Integer) params.get(GetClientDetailsByClientIdParams.clientId.toString());
                updateUser = (Integer) params.get(GetClientDetailsByClientIdParams.updateUser.toString());
                source = params.get(GetClientDetailsByClientIdParams.source.toString()).toString();
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(clientId) == 0
                    || CommonUtil.nullCheck(updateUser) == 0
                    || "".equals(CommonUtil.nullCheck(source))) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }
            if (userService.isExternalUser(updateUser, null, null) == 0) {
                throw new Exception("Invalid User");
            }
            List<Map<String, Object>> dbResponses = clientDao.getclientDetailsByclientId(clientId);
            if (dbResponses == null || dbResponses.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "Client details not found.");
                responseParams.put("clientDetails", null);
            } else {
                Map<String, Object> parentClient = new LinkedHashMap<String, Object>();
                List<Map<String, Object>> childClients = new ArrayList<Map<String, Object>>();
                dbResponses.stream().forEach(o -> {
                    Integer responseClientId = (Integer) o.get("clientId");
                    o.put("isDeleted", o.get("isDeleted") == null ? 0 : o.get("isDeleted").equals(true) ? 1 : 0);
                    if (!clientId.equals(responseClientId)) {
                        childClients.add(o);
                    } else {
                        parentClient.putAll(o);
                        if (o.get("clientParentId") == null) {
                            parentClient.put("clientParentId", null);
                        } else {
                            parentClient.put("clientParentId", o.get("clientParentId"));
                        }
                    }
                });
                parentClient.put("childClients", childClients);
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Client details retrieved successfully");
                responseParams.put("clientDetails", parentClient);
            }
        } catch (Exception e) {
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "Client details not found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
            responseParams.put("clientDetails", null);
        }
        return responseParams;
    }

    @Autowired
    RedisDAO redisDAO;
    @RequestMapping (value = "/externalController/redisTest", method = RequestMethod.POST, headers = "Accept=application/json")
    public void redisTest() {
        Jedis jedis = null;
        try {
            Map<String, String> headers = new HashMap<String, String>();
            String token = "Wxtgg6ool1dUkTVetFtvblwaSR89YPgG/+PwRpB4sm6tv8W688VL0j7X4r9yi0kOitBjIrueph2QTDDqwGMQfcTPbYOQUdLqW6+LIHQvQA6pcBY1sDTRSUM7d+uvSXKQ==";
            String key = "FMS_TOKEN";

            // AWS Redis configuration
            String redisHost = environment.getProperty("REDIS_IP");
            int redisPort = 6379;
            // Create Jedis instance
            jedis = new Jedis(redisHost, redisPort);

            try{
                redisDAO.setValueByKey(key, token);
                commonDao.saveAPILog("redisDAO", "redisTest setValueByKey", "redisDAO.setValueByKey ", "Redis");
                String redisDaoToken =    redisDAO.getValueByKey(key);
                commonDao.saveAPILog("redisDAO", "redisTest getValueByKey", "redisDaoToken = "+redisDaoToken, "Redis");

            }catch(Exception redisExc){
                commonDao.saveAPILog("redisDAO", "redisTest ", "RedisDAO Exception in Class : " + redisExc.getStackTrace()[1].getClassName() + " and Method : " + redisExc.getStackTrace()[1].getMethodName() + " : " + redisExc.getMessage(), null);
            }

            // Use DefaultAWSCredentialsProviderChain to automatically pick up credentials
            DefaultAWSCredentialsProviderChain credentialsProvider = new DefaultAWSCredentialsProviderChain();
            // Authenticate with AWS credentials
            String accessKeyId = credentialsProvider.getCredentials().getAWSAccessKeyId();
            String secretAccessKey = credentialsProvider.getCredentials().getAWSSecretKey();
            // Retrieve the session token if available
            String sessionToken = null;
            if (credentialsProvider.getCredentials() instanceof AWSSessionCredentials) {
                sessionToken = ((AWSSessionCredentials) credentialsProvider.getCredentials()).getSessionToken();
            }

            // Build the authentication string
            String authString = accessKeyId + ":" + secretAccessKey;
            if (sessionToken != null) {
                authString += ":" + sessionToken;
            }
            commonDao.saveAPILog("Jedis", "redisTest Authentication", "authString = "+authString, "Redis");
            jedis.auth(authString);
            commonDao.saveAPILog("Jedis", "redisTest After Authentication", "authString", "Redis");
            jedis.set(key, token);
            commonDao.saveAPILog("Jedis", "redisTest After Jedis set ", "authString", "Redis");
            String RedisToken = jedis.get(key);
            commonDao.saveAPILog("Jedis", "redisTest After Jedis get ", "RedisToken from jedis = "+RedisToken, "Redis");
            logger.info("Retrieved RedisToken: " + RedisToken);

        } catch (Exception e) {
            logger.info("Exception in Redis = "+e.getMessage());
            commonDao.saveAPILog("Jedis Exception", "redisTest Jedis Exception", "Jedis Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage(), null);
        }
        finally{
            jedis.close();
        }
    }

    @RequestMapping (value = "/externalController/s3LifeCycleConfigTestSet", method = RequestMethod.POST, headers = "Accept=application/json")
    public Map<String, Object> s3LifeCycleConfigTestSet(@RequestBody Map<String, Object> params) {
        Map<String, Object> response = new LinkedHashMap<>();
        AmazonS3 amazonS3Client = null;
        try {

            String sourcePath = "";
            String fileName = "";
            String targetPath = "";

            Integer batchId = (Integer) params.get("batchId");

            RequestAttributes requestAttributes = RequestContextHolder.getRequestAttributes();
            HttpServletResponse responses = ((ServletRequestAttributes) requestAttributes).getResponse();

            File report = submitReportService.pointZeroReport(batchId, responses);
            if (report !=null) {
                sourcePath = report.getPath();
                fileName = report.getName();

                logger.info("sendtoS3 - Started");

                String bucketName = environment.getProperty("S3_BUCKET_NAME");
                if (sourcePath != null && !sourcePath.isEmpty()) {
                    targetPath = "30_Days_Expiry/" + fileName;
                    Path sourceFilePath = Paths.get(sourcePath);
                    logger.info("targetPath: " + targetPath);
                    amazonS3Client = AmazonS3ClientBuilder.standard()
                            .withRegion(environment.getProperty("AWS_REGION"))
                            .withCredentials(new DefaultAWSCredentialsProviderChain())
                            .build();
                    // Upload the file to S3
                    PutObjectRequest request = new PutObjectRequest(bucketName, targetPath, sourceFilePath.toFile());
                    PutObjectResult result = amazonS3Client.putObject(request);

                    commonDao.saveAPILog("sendtoS3", "S3 Before SetLifeCycleConfig", "bucketName : " + bucketName + ", targetPath : " + targetPath, "");

                    BucketLifecycleConfiguration currentConfig = amazonS3Client.getBucketLifecycleConfiguration(bucketName);
                    // If there's no existing configuration, create a new one
                    if (currentConfig == null) {
                        currentConfig = new BucketLifecycleConfiguration();
                    }
                    BucketLifecycleConfiguration.Rule expirationRule = new BucketLifecycleConfiguration.Rule()
                            .withId("ExpireRule_" + targetPath)
                            .withFilter(new LifecycleFilter(new LifecyclePrefixPredicate(targetPath)))
                            .withStatus(BucketLifecycleConfiguration.ENABLED)
                            .withExpirationInDays(1);

                    currentConfig.getRules().add(expirationRule);
                    // Set the updated configuration back to the bucket
                    amazonS3Client.setBucketLifecycleConfiguration(bucketName, currentConfig);

                    commonDao.saveAPILog("sendtoS3", "S3 After SetLifeCycleConfig", "bucketName : " + bucketName + ", targetPath : " + targetPath, "");
                    int expirationTimeInMinutes = 10;
                    Date expiration = new Date();
                    long expTimeMillis = expiration.getTime();
                    expTimeMillis += expirationTimeInMinutes * 60 * 1000; // Set expiration time in milliseconds
                    expiration.setTime(expTimeMillis);

                    // Generate the pre-signed URL
                    GeneratePresignedUrlRequest generatePresignedUrlRequest =
                            new GeneratePresignedUrlRequest(bucketName, targetPath)
                                    .withMethod(HttpMethod.GET)
                                    .withExpiration(expiration);

                    URL presignedURL = amazonS3Client.generatePresignedUrl(generatePresignedUrlRequest);

                    response.put("isSuccess", 1);
                    response.put("preSignedURL", presignedURL.toString());
                    response.put("expTimeSeconds", String.valueOf(expTimeMillis / 1000));


                    Files.delete(sourceFilePath);
                } else {
                    response.put("isSuccess", 0);
                    response.put("errorMessage", "NO Data");
                }
            } else {
                response.put("errorMessage", "No data available for this batch");
            }

        } catch (AmazonS3Exception s3Exception) {
            logger.error("S3 Exception in Class : " + s3Exception.getStackTrace()[1].getClassName() + " and Method : " + s3Exception.getStackTrace()[1].getMethodName() + " : " + s3Exception.getMessage());
            commonDao.saveAPILog(s3Exception.getStackTrace()[1].getMethodName(), "S3 Exception", "Exception Message : " + s3Exception.getStackTrace()[1].getClassName() + ":" + s3Exception.getMessage(), "");
            response.put("errorMessage", "Error uploading file: " + s3Exception.getMessage());
        } catch (Exception e) {
            logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
            commonDao.saveAPILog(e.getStackTrace()[1].getMethodName(), "S3ServiceImpl", "Exception Message : " + e.getStackTrace()[1].getClassName() + ":" + e.getMessage(), "");
           response.put("isSuccess", 0);
            response.put("Message", e.getMessage() == null ? "Reference Id not found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }finally {
            // Close S3 client
            if (amazonS3Client != null) {
                amazonS3Client.shutdown();
            }
        }
        return response;
    }
    @RequestMapping (value = "/externalController/s3LifeCycleConfigTestWith", method = RequestMethod.POST, headers = "Accept=application/json")
    public Map<String, Object> s3LifeCycleConfigTestWith(@RequestBody Map<String, Object> params) {
        Map<String, Object> response = new LinkedHashMap<>();
        AmazonS3 amazonS3Client = null;
        try {

            String sourcePath = "";
            String fileName = "";
            String targetFileName = "";
            String targetPath = "";

            Integer batchId = (Integer) params.get("batchId");

            RequestAttributes requestAttributes = RequestContextHolder.getRequestAttributes();
            HttpServletResponse responses = ((ServletRequestAttributes) requestAttributes).getResponse();

            File report = submitReportService.pointZeroReport(batchId, responses);
            if (report !=null) {
                sourcePath = report.getPath();
                fileName = report.getName();

                logger.info("sendtoS3 - Started");

                String bucketName = environment.getProperty("S3_BUCKET_NAME");
                if (sourcePath != null && !sourcePath.isEmpty()) {
                    targetPath = Paths.get(targetPath, (targetFileName != null && !targetFileName.isEmpty()) ? targetFileName : fileName).toString();
                    Path sourceFilePath = Paths.get(sourcePath);
                    logger.info("targetPath: " + targetPath);
                    amazonS3Client = AmazonS3ClientBuilder.standard()
                            .withRegion(environment.getProperty("AWS_REGION"))
                            .withCredentials(new DefaultAWSCredentialsProviderChain())
                            .build();
                    // Upload the file to S3
                    PutObjectRequest request = new PutObjectRequest(bucketName, targetPath, sourceFilePath.toFile());
                    PutObjectResult result = amazonS3Client.putObject(request);

                    commonDao.saveAPILog("sendtoS3", "S3 Before WithLifeCycleConfig", "bucketName : " + bucketName + ", targetPath : " + targetPath, "");

                    BucketLifecycleConfiguration currentConfig = amazonS3Client.getBucketLifecycleConfiguration(bucketName);
                    // If there's no existing configuration, create a new one
                    if (currentConfig == null) {
                        currentConfig = new BucketLifecycleConfiguration();
                    }
                    BucketLifecycleConfiguration.Rule expirationRule = new BucketLifecycleConfiguration.Rule()
                            .withId("ExpireRule_" + targetPath)
                            .withFilter(new LifecycleFilter(new LifecyclePrefixPredicate(targetPath)))
                            .withStatus(BucketLifecycleConfiguration.ENABLED)
                            .withExpiredObjectDeleteMarker(true)
                            .withExpirationInDays(1);

                    currentConfig.getRules().add(expirationRule);
                    // Set the updated configuration back to the bucket
                    amazonS3Client.setBucketLifecycleConfiguration(bucketName, currentConfig);

                    commonDao.saveAPILog("sendtoS3", "S3 After WithLifeCycleConfig", "bucketName : " + bucketName + ", targetPath : " + targetPath, "");
                    int expirationTimeInMinutes = 10;
                    Date expiration = new Date();
                    long expTimeMillis = expiration.getTime();
                    expTimeMillis += expirationTimeInMinutes * 60 * 1000; // Set expiration time in milliseconds
                    expiration.setTime(expTimeMillis);

                    // Generate the pre-signed URL
                    GeneratePresignedUrlRequest generatePresignedUrlRequest =
                            new GeneratePresignedUrlRequest(bucketName, targetPath)
                                    .withMethod(HttpMethod.GET)
                                    .withExpiration(expiration);

                    URL presignedURL = amazonS3Client.generatePresignedUrl(generatePresignedUrlRequest);

                    response.put("isSuccess", 1);
                    response.put("preSignedURL", presignedURL.toString());
                    response.put("expTimeSeconds", String.valueOf(expTimeMillis / 1000));


                    Files.delete(sourceFilePath);
                } else {
                    response.put("isSuccess", 0);
                    response.put("errorMessage", "NO Data");
                }
            } else {
                response.put("errorMessage", "No data available for this batch");
            }

        } catch (AmazonS3Exception s3Exception) {
            logger.error("S3 Exception in Class : " + s3Exception.getStackTrace()[1].getClassName() + " and Method : " + s3Exception.getStackTrace()[1].getMethodName() + " : " + s3Exception.getMessage());
            commonDao.saveAPILog(s3Exception.getStackTrace()[1].getMethodName(), "S3 Exception", "Exception Message : " + s3Exception.getStackTrace()[1].getClassName() + ":" + s3Exception.getMessage(), "");
            response.put("errorMessage", "Error uploading file: " + s3Exception.getMessage());
        } catch (Exception e) {
            logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
            commonDao.saveAPILog(e.getStackTrace()[1].getMethodName(), "S3ServiceImpl", "Exception Message : " + e.getStackTrace()[1].getClassName() + ":" + e.getMessage(), "");
            response.put("isSuccess", 0);
            response.put("Message", e.getMessage() == null ? "Reference Id not found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }finally {
            // Close S3 client
            if (amazonS3Client != null) {
                amazonS3Client.shutdown();
            }
        }
        return response;
    }

    @RequestMapping(value = "/externalController/getContractExpenseScaleRate", method = RequestMethod.POST, headers = "Accept=application/json")
    public Map<String, Object> getContractExpenseScaleRate(@RequestBody Map<String, Object> params) throws Exception {
        Map<String, Object> responseParams = new LinkedHashMap<String, Object>();
        try {
            getContractExpenseScaleRate[] valEnums = getContractExpenseScaleRate.values();
            this.validateInputParams(params, valEnums);
            Integer contractId;
            Integer expenseDefinitionId;
            Integer projectId;
            String source;
            Integer updateUser;
            try {
                projectId = (Integer) params.get(getContractExpenseScaleRate.projectId.toString());
                contractId = (Integer) params.get(getContractExpenseScaleRate.contractId.toString());
                expenseDefinitionId = (Integer) params.get(getContractExpenseScaleRate.expenseDefinitionId.toString());
                updateUser = (Integer) params.get(getContractExpenseScaleRate.updateUser.toString());
                source = params.get(getContractExpenseScaleRate.source.toString()).toString();
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(projectId) == 0
                    ||CommonUtil.nullCheck(contractId) == 0
                    || CommonUtil.nullCheck(expenseDefinitionId) == 0
                    || CommonUtil.nullCheck(updateUser) == 0
                    || "".equals(CommonUtil.nullCheck(source))) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }
            if (userService.isExternalUser(updateUser, null, null) == 0) {
                throw new Exception("Invalid User");
            }
            if (CommonUtil.nullCheck(expenseService.isValidContract(contractId, projectId)) == 0) {
                throw new Exception("Contract not found under the given project");
            }
            BigDecimal responses = expenseService.getContractExpenseScaleRate(contractId, expenseDefinitionId);

            if (BigDecimal.ZERO.setScale(2).equals(CommonUtil.nullCheck(responses))) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "Contract Expense Scale Rate not found for this combination");
                responseParams.put("rate", null);
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Contract Expense Scale Rate retrieved successfully");
                responseParams.put("rate", responses);
            }
        } catch (Exception e) {
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "Contract Expense Scale Rate not found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
            responseParams.put("rate", null);
        }
        return responseParams;
    }

    @RequestMapping (value = "/externalController/sendtoNotifierApiTest", method = RequestMethod.POST, headers = "Accept=application/json")
    public Map<String, Object>  sendtoNotifierApiTest(@RequestBody Map<String, Object> payrolModifyDetails)throws Exception {
        Map<String, Object> apiResponse = new LinkedHashMap<>();
        String response = "";
        try {
            logger.info("callNotifierApi - Started");
            String apiUrl = environment.getProperty("PMN_API_URL");
            String apiKey = environment.getProperty("PMN_API_KEY");
            // Build requestBody
            String requestBody = "{\"PayrollId\":\"" + payrolModifyDetails.get("payrollId") + "\", \"ExternalReferenceId\":\"" + payrolModifyDetails.get("externalReferenceId") + "\", \"PayrollUserId\":\"" + payrolModifyDetails.get("payrollUserId") + "\"}";

            // Build apiUrlWithParams
            String apiUrlWithParams = apiUrl + "?Entity=" + payrolModifyDetails.get("entity") +
                    "&Action=" + payrolModifyDetails.get("action") +
                    "&TenantId=" + payrolModifyDetails.get("tenantId");
            commonDao.saveAPILog("sendtoNotifierApi ", "PayrollModificationsNotifierImplTest", "requestBody =" + requestBody, "");
            commonDao.saveAPILog("sendtoNotifierApi ", "PayrollModificationsNotifierImplTest", "apiUrlWithParams =" + apiUrlWithParams, "");

            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            headers.set("x-api-key", apiKey);

            HttpEntity<String> requestEntity = new HttpEntity<>(requestBody, headers);

            RestTemplate restTemplate = new RestTemplate();
            response = restTemplate.exchange(apiUrlWithParams, org.springframework.http.HttpMethod.POST, requestEntity, String.class).getBody();
            logger.info("callNotifierApi - response : " + response);
            apiResponse.put("isSuccess", 1);
            apiResponse.put("Message", "Notification sent successfully");
            commonDao.saveAPILog("sendtoNotifierApi ", "PayrollModificationsNotifierImplTest", "response =" + response, "");
            //save API LOg
            ObjectMapper objectMapper = new ObjectMapper();
            String requestDetails = objectMapper.writeValueAsString(payrolModifyDetails);
            commonDao.saveAPILog("sendtoNotifierApi", "PayrollModificationsNotifierImplTest", "Request : " + requestDetails + ", Response :" + response, "");

        } catch (Exception e) {
            ExceptionUtils.getStackTrace(e);
            logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
            commonDao.saveAPILog(e.getStackTrace()[1].getMethodName(), "PayrollModificationsNotifierImplTest", "Exception Message : " + e.getStackTrace()[1].getClassName() + ":" + e.getMessage(), "");
            apiResponse.put("isSuccess", 0);
            apiResponse.put("Message", e.getMessage());
        }
        return apiResponse;
    }

    @RequestMapping(value = "/externalController/deleteBatch", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> deleteBatch(@RequestBody Map<String, Object> deleteBatch) throws Exception {
        PayrollInput payrollInput = new PayrollInput();
        ObjectMapper mapper = new ObjectMapper();

        Map<String, Object> deleteBatchResponse = new LinkedHashMap<>();
        Long batchId = null;
        String source = null;
        Integer updateUser = null;

        try {
            String errorMessage = null;
            DeleteBatchParams[] valEnums = DeleteBatchParams.values();
            validateInputParams(deleteBatch, valEnums);

            try {
                batchId = ((Integer) deleteBatch.get(DeleteTimecardsParams.batchId.toString())).longValue();
                updateUser = (Integer) deleteBatch.get(DeleteTimecardsParams.updateUser.toString());
                source = deleteBatch.get(DeleteTimecardsParams.source.toString()).toString();
            } catch (Exception e) {
                errorMessage = "Invalid request parameters";
            }

            payrollInput.setPayrollInput(mapper.writeValueAsString(deleteBatch));
            payrollInput.setPayrollInputSource(source);
            payrollInput.setPayrollInputType("DeleteBatch");
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);

            if (errorMessage != null) {
                throw new Exception(errorMessage);
            }

            if ("".equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(batchId) == 0 || CommonUtil.nullCheck(updateUser) == 0) {
                throw new Exception("Invalid request parameters");
            }

            if (userService.isExternalUser(updateUser, null, null) != 1) {
                throw new Exception("Invalid User");
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            String response = batchService.deleteBatch(batchId, updateUser);
            if (!response.equalsIgnoreCase("Success")) {
                throw new Exception(response);
            }

            deleteBatchResponse.put("isSuccess", 1);
            deleteBatchResponse.put("message", "Batch Deleted Successfully");

            payrollInput.setPayrollInputSent(mapper.writeValueAsString(deleteBatchResponse));

        } catch (Exception e) {
            deleteBatchResponse.put("isSuccess", 0);
            deleteBatchResponse.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);
            payrollInput.setPayrollInputSent(mapper.writeValueAsString(deleteBatchResponse));
        }
        payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);
        if ((Integer) deleteBatchResponse.get("isSuccess") == 1) {
            Map<String, Object> input = new HashMap<String, Object>();
            input.put("batchId", batchId);
            input.put("action", "Delete");
            CompletableFuture.runAsync(() -> {
                try {
                    payrollModificationsNotifierDao.payrollModificationsNotifier(input);
                } catch (Exception e) {
                    logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
                }
            });
        }
        return deleteBatchResponse;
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


    @RequestMapping(value = "/externalController/getProjectCoordinatorListByParams", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getProjectCoordinatorListByParams(@RequestBody Map<String, Object> projectCoordinator) throws Exception {
        Map<String, Object> projectCoordinatorResponse = new HashMap<String, Object>();
        String errorMessage = null;
        GetProjectCoordinatorListParams[] valEnums = GetProjectCoordinatorListParams.values();
        String email = null;
        Integer projectId = null;
        String source = null;
        Integer updateUser = null;
        List<User> users = null;
        List<Map<String, Object>> resultUsers = new ArrayList<>();
        try {
            validateInputParams(projectCoordinator, valEnums);
            if (errorMessage == null) {
                try {
                    email = projectCoordinator.get(GetProjectCoordinatorListParams.email.toString()).toString();
                    projectId = ((Integer) projectCoordinator.get(GetProjectCoordinatorListParams.projectId.toString()));
                    updateUser = (Integer) projectCoordinator.get(GetProjectCoordinatorListParams.updateUser.toString());
                    source = projectCoordinator.get(GetProjectCoordinatorListParams.source.toString()).toString();
                } catch (Exception e) {
                    errorMessage = "Invalid request parameters";
                }
            }

            if (errorMessage != null) {
                throw new Exception(errorMessage);
            }

            if ("".equals(CommonUtil.nullCheck(email)) || "".equals(CommonUtil.nullCheck(source))
                    || CommonUtil.nullCheck(projectId) == 0 || CommonUtil.nullCheck(updateUser) == 0) {
                throw new Exception("Invalid request parameters");
            }

            if (userService.isExternalUser(updateUser, null, null) != 1) {
                throw new Exception("Invalid User");
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }
            users = userDao.getSysSecurityUserDetails(email, projectId);

            if (users != null && !users.isEmpty()) {
                users.stream().forEach(user -> {
                    Map<String, Object> result = new HashMap<>();
                    result.put("firstName", user.getFirstName());
                    result.put("lastName", user.getLastName());
                    result.put("isActive", user.getIsActive());
                    result.put("email", user.getEmail());
                    result.put("userId", user.getUserId());
                    resultUsers.add(result);
                });
            }
            if (resultUsers.isEmpty()) {
                throw new Exception("No project Coordinator found for this combination");
            }
            projectCoordinatorResponse.put("isSuccess", 1);
            projectCoordinatorResponse.put("projectCoordinator", resultUsers);
            projectCoordinatorResponse.put("message", "Project Coordinator list retrieved successfully ");
        } catch (Exception e) {
            projectCoordinatorResponse.put("isSuccess", 0);
            projectCoordinatorResponse.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return projectCoordinatorResponse;
    }
    @RequestMapping(value = "/externalController/payCalc", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody String generatePayCalc(@RequestBody PayCalcRequestWrapper payCalcRequestWrapper) {
        ResponseEntity<String> response = null;
        String jsonString = "";
        try {
            String apiUrl = environment.getProperty("STE_ENDPOINT_URL");
            String apiKey = environment.getProperty("STE_API_KEY");
            if (apiUrl == null || apiUrl.isEmpty() || apiKey == null || apiKey.isEmpty()) {
                throw new Exception("STE_ENDPOINT_URL or STE_API_KEY is not set in login.properties");
            }
            apiUrl = apiUrl + "payCalc";
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            headers.set("Authorization", apiKey);

            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.configure(SerializationFeature.WRAP_ROOT_VALUE, true);

            jsonString = objectMapper.writeValueAsString(payCalcRequestWrapper);
            System.out.println("JSOn Request String == " + jsonString);

            HttpEntity<PayCalcRequestWrapper> payCalcrequest = new HttpEntity<>(payCalcRequestWrapper, headers);
            RestTemplate restTemplate = new RestTemplate();
            response = restTemplate.exchange(apiUrl, org.springframework.http.HttpMethod.POST, payCalcrequest, String.class);
            logger.info("STE PayCalc Response : " + response.getBody());
            PayCalcResponseDto payCalcResponseDto = new PayCalcResponseDto();
            payCalcResponseDto = objectMapper.readValue(response.getBody(), PayCalcResponseDto.class);
            //payCalcService.processPayCalcResponse(payCalcResponseDto);
        } catch (Exception e) {
            logger.info("Exception in getPayCalc : " + e.getMessage());
            commonDao.saveAPILog("ExternalController --> generatePayCalc", "Exception at generatePayCalc", "Exception occurred at generatePayCalc: " + e.getStackTrace(), "");
        }
        return response.getBody();
    }
    @RequestMapping(value = "/externalController/saveTaxIdList", method = RequestMethod.POST, headers = "Accept=application/json")
    public ResponseEntity<String> saveTaxItems(@RequestBody String taxIDListRequest) {
        ResponseEntity<String> response = null;
        String jsonString = "";
        String returnMessage = "";
        try {
            if (taxIDListRequest == null) {
                throw new IllegalArgumentException("Received null object in request body");
            }
            String apiUrl = environment.getProperty("STE_ENDPOINT_URLV2");
            String apiKey = environment.getProperty("STE_API_KEY");
            if (apiUrl == null || apiUrl.isEmpty() || apiKey == null || apiKey.isEmpty()) {
                throw new Exception("STE_ENDPOINT_URL or STE_API_KEY is not set in login.properties");
            }
            apiUrl = apiUrl + "taxIdList";
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            headers.set("Authorization", apiKey);

            ObjectMapper objectMapper = new ObjectMapper();
            objectMapper.configure(SerializationFeature.WRAP_ROOT_VALUE, true);

            jsonString = objectMapper.writeValueAsString(taxIDListRequest);
            System.out.println("JSOn Request String == " + jsonString);

            HttpEntity<String> taxIdrequest = new HttpEntity<>(taxIDListRequest, headers);
            RestTemplate restTemplate = new RestTemplate();
            response = restTemplate.exchange(apiUrl, org.springframework.http.HttpMethod.POST, taxIdrequest, String.class);
            logger.info("STE TaxId Response : " + response.getBody());

            TaxIDListRequestWrapper taxIDListResponse = new TaxIDListRequestWrapper();
            taxIDListResponse = objectMapper.readValue(response.getBody(), TaxIDListRequestWrapper.class);
            if (taxIDListResponse != null && taxIDListResponse.getTaxIDListResponse() != null) {

                if (taxIDListResponse.getTaxIDListResponse().getTaxItem() != null && taxIDListResponse.getTaxIDListResponse().getTaxItem().size() > 0) {
                    if (taxIdListService.saveTaxItems(taxIDListResponse.getTaxIDListResponse())) {
                        returnMessage = "Tax items saved successfully";
                    } else {
                        returnMessage = "Tax items has issue not saved to the table";
                    }

                } else {
                    logger.info("No Tax Items found in the response");
                    commonDao.saveAPILog("saveTaxItems", "No Tax items found in the response", "Response Error message is = " + taxIDListResponse.getTaxIDListResponse().getErrorStatus().getErrorMessage(), "");
                    returnMessage = "Response Error message is = " + taxIDListResponse.getTaxIDListResponse().getErrorStatus().getErrorMessage();
                }
            } else {
                logger.info("Invalid response received.");
                commonDao.saveAPILog("saveTaxItems", "Invalid response received.", "The Response of the saveTaxItems is invalid.", "");
                returnMessage = "Invalid response received.";
            }

        } catch (Exception e) {
            logger.info("Exception in saveTaxIdList : " + e.getMessage());
            commonDao.saveAPILog("saveTaxItems", "Exception at saveTaxItems", "Exception occurred at saveTaxItems: " + e.getStackTrace(), "");
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(e.getMessage());
        }
        return ResponseEntity.ok(returnMessage);
    }

    @RequestMapping(value = "/externalController/computeBatch", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    List<Map<String, Object>>  computeBatch(Long batchId, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, Integer isClientUser, Integer pageSize, Integer userId, Boolean onlyFlaggedTc, String batchStatus) throws Exception {
        List<Map<String, Object>> response = new ArrayList<>();
        try {
            response = timecardController.computeBatchNotifier(batchId, isShowFlagged, isShowErrored, isShowNotes, startIndex, isClientUser, pageSize,
                    userId, onlyFlaggedTc, batchStatus);
        } catch (Exception e) {
            throw e;
        }
        return response;
    }

    @RequestMapping(value = "/externalController/saveOrUpdateProjectEmployee", method = RequestMethod.POST, headers = "Accept=application/json")
    public List<Map<String, Object>> saveOrUpdateProjectEmployee(@RequestBody List<ProjectEmployeeDto> projectEmployeeDtoList) throws Exception {
        List<Map<String, Object>> response = new ArrayList<>();
        Map<String, Object> responseParams = null;
        if (projectEmployeeDtoList == null || projectEmployeeDtoList.isEmpty()) {
            responseParams = new LinkedHashMap<String, Object>();
            responseParams.put("isSuccess", 0);
            responseParams.put("message", "No input data found to create project employee");
            response.add(responseParams);
            return response;
        } else {
            for ( ProjectEmployeeDto projectEmployeeDto : projectEmployeeDtoList) {
                projectEmployeeDto = encodeClass(ProjectEmployeeDto.class, projectEmployeeDto);
                responseParams = new LinkedHashMap<String, Object>();
                PayrollInput payrollInputData = new PayrollInput();
                ObjectMapper mapper = new ObjectMapper();
                payrollInputData.setPayrollInputSource(CommonUtil.nullCheck(projectEmployeeDto.getSource()));
                payrollInputData.setPayrollInputType("saveOrUpdateProjectEmployee");
                payrollInputData.setIsErrored(0);
                payrollInputData.setIsProcessed(0);
                try {
                    if(!projectEmployeeDto.getIsDataMigration()){
                        payrollInputData.setPayrollInput(mapper.writeValueAsString(projectEmployeeDto));
                        payrollInputData = payrollInputDao.saveOrUpdatePayrollInput(payrollInputData, CommonUtil.nullCheck(projectEmployeeDto.getUpdateUser()));
                    }

                    if (CommonUtil.nullCheck(projectEmployeeDto.getEorEmployeeId()) != 0) {
                        if (CommonUtil.nullCheck(projectEmployeeDto.getClientId()) == 0) {
                            throw new Exception("ClientId is required");
                        }
                        EorClientEmployeeDto getEorEmployeeTypeDetails = clientEmployeeService.getEorEmployeeTypeDetails(projectEmployeeDto.getEorEmployeeId(), projectEmployeeDto.getClientId());
                        if (getEorEmployeeTypeDetails != null) {
                            projectEmployeeDto.setEorId(getEorEmployeeTypeDetails.getEorId());
                            projectEmployeeDto.setLastName(getEorEmployeeTypeDetails.getLastName());
                            projectEmployeeDto.setFirstName(getEorEmployeeTypeDetails.getFirstName());
                            projectEmployeeDto.setSsn(getEorEmployeeTypeDetails.getSscn());
                            projectEmployeeDto.setEmployeeType(getEorEmployeeTypeDetails.getEmployeeType());
                            projectEmployeeDto.setEmployeeTypeId(getEorEmployeeTypeDetails.getEmployeeTypeId());
                            projectEmployeeDto.setClientEmployeeId(CommonUtil.nullCheck(getEorEmployeeTypeDetails.getClientEmployeeId()) != 0 ? getEorEmployeeTypeDetails.getClientEmployeeId() : projectEmployeeDto.getClientEmployeeId());
                        } else {
                            throw new Exception("No Employee details found for this 'eorEmployeeId' : | "+ projectEmployeeDto.getEorEmployeeId().toString());
                        }
                    } else if (CommonUtil.nullCheck(projectEmployeeDto.getEorEmployeeId()) == 0) {
                        String errMsg = ApplicationConstants.EMPTY_STRING;
                        String lastName = escapeHtml(projectEmployeeDto.getLastName());
                        String firstName = escapeHtml(projectEmployeeDto.getFirstName());
                        String ssn = escapeHtml(projectEmployeeDto.getSsn());
                        errMsg = CommonUtil.checkSSNIsValidOrNot(ssn);
                        if (!errMsg.isEmpty()) {
                            throw new Exception(errMsg);
                        }
                        List<EorClientEmployeeDto> clientEmployeeSearchList = clientEmployeeService.getClientEmployeeSearchList(projectEmployeeDto.getClientId(), projectEmployeeDto.getProjectId(), lastName, firstName, ssn, projectEmployeeDto.getEorId());
                        if (!clientEmployeeSearchList.isEmpty() && clientEmployeeSearchList.size() > 0) {
                            projectEmployeeDto.setClientEmployeeId(clientEmployeeSearchList.get(0).getClientEmployeeId());
                            projectEmployeeDto.setEorEmployeeId(clientEmployeeSearchList.get(0).getEorEmployeeId());
                            projectEmployeeDto.setEmployeeType(clientEmployeeSearchList.get(0).getEmployeeType());
                            projectEmployeeDto.setEmployeeTypeId(clientEmployeeSearchList.get(0).getEmployeeTypeId());
                        }
                    }
                    projectEmployeeDto.setDeleted(0);
                    projectEmployeeDto.setIsActive(1);
                    // Validation Check For Project Employee
                    projectEmployeeService.validateProjectEmployeeDetails(projectEmployeeDto);
                    projectEmployeeDto = projectEmployeeService.saveOrUpdateProjectEmployee(projectEmployeeDto, 1);
                    if (!CommonUtil.nullCheck(projectEmployeeDto.getMessage()).isEmpty()) {
                        responseParams.put("isSuccess", 0);
                        responseParams.put("message", "The project employee was not saved due to the following error: | " + projectEmployeeDto.getMessage());
                        response.add(responseParams);
                        payrollInputData.setIsErrored(1);
                        payrollInputData.setException(projectEmployeeDto.getMessage());
                    } else {
                        responseParams.put("isSuccess", 1);
                        responseParams.put("message", "Project Employee created successfully, with projectEmployeeId : | "+projectEmployeeDto.getProjectEmployeeId().toString());
                        response.add(responseParams);
                        payrollInputData.setIsProcessed(1);
                    }
                } catch (Exception e) {
                    responseParams.put("isSuccess", 0);
                    responseParams.put("message","Project Employee creation failed due to : "+ e.getMessage());
                    response.add(responseParams);
                    payrollInputData.setIsErrored(1);
                    payrollInputData.setException(e.getMessage());
                }
                if(!projectEmployeeDto.getIsDataMigration()){
                    payrollInputData.setPayrollInputSent(mapper.writeValueAsString(responseParams));
                    payrollInputDao.saveOrUpdatePayrollInput(payrollInputData, CommonUtil.nullCheck(projectEmployeeDto.getUpdateUser()));
                }
            }
        }
        return response;
    }

    @RequestMapping(value = "/externalController/addAllLocationAsProjectLocation", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> addAllLocationAsProjectLocation(@RequestBody Map<String, Object> projectLocationRequest) throws Exception {
        PayrollInput payrollInput = new PayrollInput();
        ObjectMapper mapper = new ObjectMapper();
        String errorMessage = null;
        AddAllLocationAsProjectLocation[] valEnums = AddAllLocationAsProjectLocation.values();

        Map<String, Object> response = new HashMap<>();
        Integer projectId = null;
        String source = null;
        Integer updateUser = null;
        Boolean isDataMigration = false;
        Map<String, Object> projectDetails = new HashMap<String, Object>();

        try {
            validateInputParams(projectLocationRequest, valEnums);
            if (errorMessage == null) {
                try {
                    projectId = ((Integer) projectLocationRequest.get(AddAllLocationAsProjectLocation.projectId.toString()));
                    updateUser = (Integer) projectLocationRequest.get(AddAllLocationAsProjectLocation.updateUser.toString());
                    source = projectLocationRequest.get(AddAllLocationAsProjectLocation.source.toString()).toString();
                    if(projectLocationRequest.containsKey(AddAllLocationAsProjectLocation.isDataMigration.toString()) && projectLocationRequest.get(AddAllLocationAsProjectLocation.isDataMigration.toString()) != null) {
                        isDataMigration = (Boolean) projectLocationRequest.get(AddAllLocationAsProjectLocation.isDataMigration.toString());
                    }
                } catch (Exception e) {
                    errorMessage = "Invalid request parameters";
                }
            }

            if(!isDataMigration){
                payrollInput.setPayrollInput(mapper.writeValueAsString(projectLocationRequest));
                payrollInput.setPayrollInputSource(source);
                payrollInput.setPayrollInputType("AddAllLocation");
                payrollInput.setIsErrored(0);
                payrollInput.setIsProcessed(0);
                payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);
            }

            if (errorMessage != null) {
                throw new Exception(errorMessage);
            }

            if ("".equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(projectId) == 0 || CommonUtil.nullCheck(updateUser) == 0) {
                throw new Exception("Invalid request parameters");
            }
            if (userService.isExternalUser(updateUser, null, null) == 1) {
                if(!TTCO_USER.equalsIgnoreCase(userService.getUserNameByUserId(updateUser))) {
                    throw new Exception("Invalid User");
                }
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }
            projectDetails = projectDao.checkProjectId(projectId);
            if (projectDetails == null || ((Integer) projectDetails.get("isActive") == 0)) {
                throw new Exception("Invalid Project");
            }
            projectLocationService.addAllLocationAsProjectLocation(projectId, updateUser);
            response.put("isSuccess", 1);
            response.put("message", "Locations added successfully ");
            payrollInput.setIsProcessed(1);
            payrollInput.setPayrollInputSent(mapper.writeValueAsString(response));
        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
            payrollInput.setIsErrored(1);
            payrollInput.setPayrollInputSent(mapper.writeValueAsString(response));
        }
        if(!isDataMigration){
            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);
        }
        return response;
    }

    @RequestMapping(value = "/externalController/downloadCheckStub", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public String downloadCheckStub(@RequestBody Map<String,Object> request) throws Exception {

        String fileName = request.get("checkNumber")+"",
                outPath=environment.getProperty("FILESERVER_OUTPATH"),//"\\var\\chk",
                mountPath=environment.getProperty("MOUNT_PATH"),//"/var/capspay/",
                checkPath=environment.getProperty("FILESERVER_CHK_OUTPATH");// "/var/tmp";
        Boolean isCheck=(Boolean)request.get("isCheck");

        if(!"".equals(CommonUtil.nullCheck(fileName)))
        {
            fileName = request.get("checkNumber")+"";
        }
        else  {
            return "File Name can not be empty";
               }
        File resultFile=null;
        if(isCheck) {
            resultFile = new File(checkPath,
                    fileName + ".pdf").getAbsoluteFile();
        }
        if(!isCheck) {
            resultFile = new File(outPath,
                    fileName + ".pdf").getAbsoluteFile();
        }
       // Files.copy(resultFile.toPath(), new File(mountPath,
         //       fileName + ".pdf").toPath());
        if(resultFile.exists() && resultFile.getCanonicalPath().startsWith(new File(outPath).getCanonicalPath())) {
            FileUtils.copyFile(resultFile, new File(mountPath,
                    fileName + ".pdf"));
            return "File has been downloaded.";
        }
        else{
            return "File does not exist";
        }
    }

    @RequestMapping(value = "/externalController/getBatchStatus", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody String getBatchStatus(@RequestBody Long batchId) throws Exception {
        logger.info("updateBatchStatus started for the batch : " + batchId);
        commonDao.saveAPILog("getBatchStatus", "getBatchStatus", "getBatchStatus started for the batch : " + batchId, "");
        String currentBatchStatus = ApplicationConstants.EMPTY_STRING;
        try {
            currentBatchStatus = batchService.getBatchStatusByBatchId(batchId);
            if (currentBatchStatus.isEmpty()) {
                throw new Exception("No batch status found for this batchId : " + batchId);
            }
            return currentBatchStatus;
        } catch (Exception e) {
            commonDao.saveAPILog("getBatchStatus", "getBatchStatus", ExceptionUtils.getStackTrace(e), "");
            throw e;
        }
    }

    @RequestMapping(value = "/externalController/saveOrUpdateEorEmployeeClientRehire", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    EorEmployeeClientRehire saveOrUpdateEorEmployeeClientRehire(@RequestBody Map<String, Object> input) throws Exception {
        EorEmployeeClientRehire eorEmployeeClientRehire = new EorEmployeeClientRehire();
        PayrollInput payrollInputData = new PayrollInput();
        Map<String, Object> response = new HashMap<>();
        ObjectMapper mapper = new ObjectMapper();
        try {
            if("".equals(CommonUtil.nullCheck((String) input.get("source"))) || input.get("clientId")==null || input.get("eorEmployeeId")==null || input.get("terminationDate")==null || input.get("updateUser")==null){
                throw new Exception("Invalid request parameters");
            }else {
                if (!SourceUtil.checkSource((String) input.get("source"))) {
                    throw new Exception("Invalid Source");
                }
                eorEmployeeClientRehire = eorEmployeeService.getEorEmployeeClientRehireData((Integer) input.get("clientId"), (Integer) input.get("eorEmployeeId"));
                payrollInputData.setPayrollInputSource(CommonUtil.nullCheck(eorEmployeeClientRehire.getSource()));
                payrollInputData.setPayrollInputType("saveOrUpdateEorEmployeeClientRehire");
                payrollInputData.setIsErrored(0);
                payrollInputData.setIsProcessed(0);

                if (eorEmployeeClientRehire.getEorEmployeeClientRehireId() != null){
                    if (eorEmployeeClientRehire.getClientTermDate1() == null) {
                        eorEmployeeClientRehire.setClientTermDate1((String) input.get("terminationDate"));
                    } else if (eorEmployeeClientRehire.getClientTermDate2() == null) {
                        eorEmployeeClientRehire.setClientTermDate2((String) input.get("terminationDate"));
                    }
                } else {
                    eorEmployeeClientRehire.setClientId((Integer) input.get("clientId"));
                    eorEmployeeClientRehire.setEorEmployeeId((Integer) input.get("eorEmployeeId"));
                    eorEmployeeClientRehire.setClientTermDate1((String) input.get("terminationDate"));
                }
                if(!"".equals(CommonUtil.nullCheck((String) input.get("rehireDate")))){
                    eorEmployeeClientRehire.setRehireDate((String) input.get("rehireDate"));
                }
                if(!"".equals(CommonUtil.nullCheck((String) input.get("clientHireDate")))){
                    eorEmployeeClientRehire.setClientHireDate((String) input.get("clientHireDate"));
                }
                eorEmployeeClientRehire.setUpdateDatetime(new Date());
                eorEmployeeClientRehire.setDeleted(0);
                eorEmployeeClientRehire.setSource((String) input.get("source"));
                eorEmployeeClientRehire.setUpdateUser((Integer) input.get("updateUser"));
                payrollInputData.setPayrollInput(mapper.writeValueAsString(eorEmployeeClientRehire));
                payrollInputData.setPayrollInputSource(CommonUtil.nullCheck(eorEmployeeClientRehire.getSource()));
                payrollInputData = payrollInputDao.saveOrUpdatePayrollInput(payrollInputData, CommonUtil.nullCheck(eorEmployeeClientRehire.getUpdateUser()));
                eorEmployeeClientRehire = eorEmployeeDao.saveOrUpdateEorEmployeeClientRehire(eorEmployeeClientRehire);
                response.put("isSuccess", 1);
                response.put("message", "Eor Employee Client Rehire data successfully ");
                payrollInputData.setIsProcessed(1);
                payrollInputData.setPayrollInputSent(mapper.writeValueAsString(response));
                payrollInputDao.saveOrUpdatePayrollInput(payrollInputData, (Integer) input.get("updateUser"));
                return eorEmployeeClientRehire;
            }
        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
            payrollInputData.setIsErrored(1);
            payrollInputData.setPayrollInputSent(mapper.writeValueAsString(response));
            payrollInputDao.saveOrUpdatePayrollInput(payrollInputData, (Integer) input.get("updateUser"));
            throw e;
        }
    }

    @RequestMapping(value = "/externalController/getAllLocationsByParams", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getAllLocationsByParams(@RequestBody Map<String, Object> locationParams) throws Exception {
        Map<String, Object> locationResponse = new HashMap<String, Object>();
        List<Map<String, Object>> resultLocations = new ArrayList<Map<String, Object>>();
        GetAllLocationsByParams[] valEnums = GetAllLocationsByParams.values();
        String filter = null;
        Integer rowCount = null;
        Integer startIndex = null;

        try {
            validateInputParams(locationParams, valEnums);

                try {
                    if(locationParams.get(GetAllLocationsByParams.filter.toString()) != null){
                        filter = locationParams.get(GetAllLocationsByParams.filter.toString()).toString();
                    }
                    if(locationParams.get(GetAllLocationsByParams.rowCount.toString()) != null){
                        rowCount = ((Integer) locationParams.get(GetAllLocationsByParams.rowCount.toString()));
                    }
                    if(locationParams.get(GetAllLocationsByParams.startIndex.toString()) != null){
                        startIndex = ((Integer) locationParams.get(GetAllLocationsByParams.startIndex.toString()));
                    }
                } catch (Exception e) {
                    throw new Exception("Invalid request parameters");
                }


            if (CommonUtil.nullCheck(rowCount) < 0 || CommonUtil.nullCheck(startIndex) < 0) {
                throw new Exception("negative numbers are not allowed");
            }

            resultLocations = locationService.getAllLocationsByParams(filter, rowCount, startIndex);

            if (resultLocations.isEmpty()) {
                throw new Exception("No Location found for this combination");
            }
            locationResponse.put("isSuccess", 1);
            locationResponse.put("Locations", resultLocations);
            locationResponse.put("message", "Location list retrieved successfully ");
        } catch (Exception e) {
            locationResponse.put("isSuccess", 0);
            locationResponse.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return locationResponse;
    }

    @RequestMapping(value = "/externalController/getAllUnionsByParams", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getAllUnionsByParams(@RequestBody Map<String, Object> unionParams) throws Exception {
        Map<String, Object> unionResponse = new HashMap<String, Object>();
        List<Map<String, Object>> resultUnions = new ArrayList<Map<String, Object>>();
        GetAllUnionsByParams[] valEnums = GetAllUnionsByParams.values();
        String filter = null;
        Integer rowCount = null;
        Integer startIndex = null;

        try {
            validateInputParams(unionParams, valEnums);

            try {
                if(unionParams.get(GetAllUnionsByParams.filter.toString()) != null){
                    filter = unionParams.get(GetAllUnionsByParams.filter.toString()).toString();
                }
                if(unionParams.get(GetAllUnionsByParams.rowCount.toString()) != null){
                    rowCount = ((Integer) unionParams.get(GetAllUnionsByParams.rowCount.toString()));
                }
                if(unionParams.get(GetAllUnionsByParams.startIndex.toString()) != null){
                    startIndex = ((Integer) unionParams.get(GetAllUnionsByParams.startIndex.toString()));
                }
            } catch (Exception e) {
                throw new Exception("Invalid request parameters");
            }


            if (CommonUtil.nullCheck(rowCount) < 0 || CommonUtil.nullCheck(startIndex) < 0) {
                throw new Exception("negative numbers are not allowed");
            }

            resultUnions = unionService.getAllUnionsByParams(filter, rowCount, startIndex);

            if (resultUnions.isEmpty()) {
                throw new Exception("No Union found for this combination");
            }
            unionResponse.put("isSuccess", 1);
            unionResponse.put("Unions", resultUnions);
            unionResponse.put("message", "Union list retrieved successfully ");
        } catch (Exception e) {
            unionResponse.put("isSuccess", 0);
            unionResponse.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return unionResponse;
    }

    @RequestMapping(value = "/externalController/saveOrUpdateCrewTimecard", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody CrewTimecardHeaderDto saveOrUpdateCrewTimecard(@RequestBody CrewTimecardHeaderDto crewTimecardHeaderDto) throws Exception {
        return crewTimecardController.saveOrUpdateCrewTimecard(crewTimecardHeaderDto);
    }


}