package com.capspay.controller.fms;

import com.amazonaws.services.s3.model.ObjectMetadata;
import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.Kafka.service.ProjectEventProducerFPSProxy;
import com.capspay.Kafka.service.ProjectLocationEventProducerFPSProxy;
import com.capspay.Kafka.service.TimecardEventProducerFPSProxy;
import com.capspay.controller.ErrorHandlingController;
import com.capspay.controller.client.ClientCoordinatorController;
import com.capspay.controller.client.ProjectController;
import com.capspay.controller.timecard.CrewTimecardController;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dao.projects.ProjectLocationDao;
import com.capspay.dao.security.UserDao;
import com.capspay.dao.setup.ContractUnionScheduleOccupationDao;
import com.capspay.dao.setup.UnionDao;
import com.capspay.dao.timecard.ExpenseDao;
import com.capspay.dto.batch.ApproveBatchDto;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.dto.batch.TimecardEventDto;
import com.capspay.dto.batch.UpdateBatchDto;
import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.ProjectsSubDto;
import com.capspay.dto.combo.ArrivalMethodDto;
import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.combo.ContractTypeComboDto;
import com.capspay.dto.combo.ContractUnionComboDto;
import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;
import com.capspay.dto.combo.EorClientEmployeeDto;
import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.combo.TCWorkStatusComboDto;
import com.capspay.dto.combo.TkOneSearchDto;
import com.capspay.dto.combo.TrackingKey;
import com.capspay.dto.combo.TrackingkeysDto;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.common.ApiResponse;
import com.capspay.dto.common.BatchResponse;
import com.capspay.dto.common.DeleteTimecardResponseDto;
import com.capspay.dto.common.ExternalRequestDto;
import com.capspay.dto.common.FileNotesErrorsWarningsDto;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.common.MoveTimecardResponseDto;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.common.PaginationDto;
import com.capspay.dto.common.ProjectCoordinatorResponse;
import com.capspay.dto.common.ProjectLocationResponse;
import com.capspay.dto.common.ProjectResponse;
import com.capspay.dto.common.ProjectSettingResponseDto;
import com.capspay.dto.common.TimecardCreationDto;
import com.capspay.dto.eor.EmployeeFormDataDto;
import com.capspay.dto.eor.EorEmployeeCorporationDto;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.dto.eor.EorEmployeeDeductionDto;
import com.capspay.dto.eor.EorEmployeeDetailedDataDto;
import com.capspay.dto.eor.EorEmployeeDirectDepositDto;
import com.capspay.dto.eor.EorEmployeeDto;
import com.capspay.dto.eor.EorEmployeeMappingDataDto;
import com.capspay.dto.eor.EorEmployeeMinorTrustFundDto;
import com.capspay.dto.eor.EorEmployeeSearchDto;
import com.capspay.dto.eor.EorEmployeeW4StateParamDto;
import com.capspay.dto.eor.EorRecordDto;
import com.capspay.dto.eor.EorSearchRequestDto;
import com.capspay.dto.eor.ExternalDirectDepositDto;
import com.capspay.dto.eor.FMSW4StateParamDto;
import com.capspay.dto.eor.I9FormDto;
import com.capspay.dto.eor.OnboardingEmployeeDirectDepositFormDto;
import com.capspay.dto.eor.PackageTrackingDetailsDto;
import com.capspay.dto.eor.PaperlessW2Dto;
import com.capspay.dto.eor.PerformGtnNewBatchDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.SearchEmployeeDetailsDto;
import com.capspay.dto.eor.SearchProjectEmployeeDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.eor.W4FormDto;
import com.capspay.dto.eor.W9FormDto;
import com.capspay.dto.gtn.GtnInvoiceGroupTotalsDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.dto.projects.CoordinatorDto;
import com.capspay.dto.projects.LocationDto;
import com.capspay.dto.projects.ProjectCoordinatorDataDto;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEventDto;
import com.capspay.dto.projects.ProjectLocationDataDto;
import com.capspay.dto.projects.ProjectLocationDto;
import com.capspay.dto.projects.ProjectLocationEventDto;
import com.capspay.dto.security.SecurityUserDto;
import com.capspay.dto.setup.ContractUnionScheduleDto;
import com.capspay.dto.setup.UnionOccupationDetailsComboDto;
import com.capspay.dto.symmetry.TaxIDListRequestWrapper;
import com.capspay.dto.system.WorkZoneDto;
import com.capspay.dto.timecard.AutomationInput;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.ImportTimecardDto;
import com.capspay.dto.timecard.PayrollInputDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;
import com.capspay.model.batch.FileInput;
import com.capspay.model.common.Country;
import com.capspay.model.eor.EorEmployeeClientRehire;
import com.capspay.model.eor.EorEmployeeCorporation;
import com.capspay.model.gtn.InvoiceGroupTotals;
import com.capspay.model.projects.PayrollInput;
import com.capspay.model.projects.ProjectLocation;
import com.capspay.model.security.User;
import com.capspay.quartz.schedule.UploadAPIService;
import com.capspay.quartz.schedule.UploadFileDetailsDto;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.service.awsS3.S3Service;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.client.ClientContractService;
import com.capspay.service.client.ClientEmployeeService;
import com.capspay.service.client.ClientService;
import com.capspay.service.client.ProjectService;
import com.capspay.service.common.FileNotesErrorsWarningsService;
import com.capspay.service.common.NoteService;
import com.capspay.service.eor.EmployeeOnboardingService;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.eor.impl.EmployeeType;
import com.capspay.service.eor.impl.EorEmployeeDataFacade;
import com.capspay.service.gtn.GtnService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.projects.ProjectEmployeeService;
import com.capspay.service.projects.ProjectLocationService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.service.security.UserService;
import com.capspay.service.setup.ContractService;
import com.capspay.service.setup.ContractUnionScheduleOccupationScaleService;
import com.capspay.service.setup.ContractUnionScheduleOccupationService;
import com.capspay.service.setup.ContractUnionScheduleService;
import com.capspay.service.setup.ContractUnionService;
import com.capspay.service.setup.PaymentTypeService;
import com.capspay.service.setup.UnionService;
import com.capspay.service.symmetry.TaxIdListService;
import com.capspay.service.system.LocationService;
import com.capspay.service.system.WorkStatusService;
import com.capspay.service.system.WorkZoneService;
import com.capspay.service.timecard.AutomationTimecardService;
import com.capspay.service.timecard.CrewTimecardService;
import com.capspay.service.timecard.DeductionService;
import com.capspay.service.timecard.ExpenseService;
import com.capspay.service.timecard.FringeService;
import com.capspay.service.timecard.TimecardImportService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.BatchStatus;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;
import com.capspay.utils.FileStatusEnum;
import com.capspay.utils.ParamsEnum;
import com.capspay.utils.ParamsEnum.AddAllLocationAsProjectLocation;
import com.capspay.utils.ParamsEnum.CalculateTimecardParams;
import com.capspay.utils.ParamsEnum.ClientCoordinatorOnBoardToStudioParams;
import com.capspay.utils.ParamsEnum.ClientParams;
import com.capspay.utils.ParamsEnum.ContractTypeParams;
import com.capspay.utils.ParamsEnum.CostCodeParams;
import com.capspay.utils.ParamsEnum.CostCodeWithoutProjectParams;
import com.capspay.utils.ParamsEnum.DeductionParams;
import com.capspay.utils.ParamsEnum.DeleteBatchParams;
import com.capspay.utils.ParamsEnum.DeleteTimecardsParams;
import com.capspay.utils.ParamsEnum.GetAllLocationsByParams;
import com.capspay.utils.ParamsEnum.GetAllUnionsByParams;
import com.capspay.utils.ParamsEnum.GetArrivalMethodDetails;
import com.capspay.utils.ParamsEnum.GetBatchDetailsByBatchIdsParams;
import com.capspay.utils.ParamsEnum.GetClientDetailsByClientIdParams;
import com.capspay.utils.ParamsEnum.GetContractByProjectId;
import com.capspay.utils.ParamsEnum.GetContractUnionListByContractId;
import com.capspay.utils.ParamsEnum.GetContractUnionScheduleListByContractUnion;
import com.capspay.utils.ParamsEnum.GetContractUnionScheduleOccupationListByScheduleId;
import com.capspay.utils.ParamsEnum.GetContractWorkLocationListByPrams;
import com.capspay.utils.ParamsEnum.GetEmployeeDataByParams;
import com.capspay.utils.ParamsEnum.GetEorIdByClientId;
import com.capspay.utils.ParamsEnum.GetHireLocationsParams;
import com.capspay.utils.ParamsEnum.GetOccupationListByClientParentId;
import com.capspay.utils.ParamsEnum.GetOccupationListByParams;
import com.capspay.utils.ParamsEnum.GetProjectCoordinatorListParams;
import com.capspay.utils.ParamsEnum.GetProjectDetailsByParams;
import com.capspay.utils.ParamsEnum.GetProjectDetailsByProjectIdParams;
import com.capspay.utils.ParamsEnum.GetReimbursementParams;
import com.capspay.utils.ParamsEnum.GetTimecardDetailsByBatchIdParams;
import com.capspay.utils.ParamsEnum.GetTimecardDetailsParams;
import com.capspay.utils.ParamsEnum.GetWorkZoneWorkStatusParams;
import com.capspay.utils.ParamsEnum.GetlocationlistByParams;
import com.capspay.utils.ParamsEnum.HotBudgetExportParams;
import com.capspay.utils.ParamsEnum.MoveTimecardsParams;
import com.capspay.utils.ParamsEnum.ParentClientParams;
import com.capspay.utils.ParamsEnum.PaymentTypeParams;
import com.capspay.utils.ParamsEnum.ProjectParams;
import com.capspay.utils.ParamsEnum.ReOpenBatchParams;
import com.capspay.utils.ParamsEnum.UnconsolidateParams;
import com.capspay.utils.ParamsEnum.UserParams;
import com.capspay.utils.ParamsEnum.getContractAndScheduleInformationParams;
import com.capspay.utils.ParamsEnum.getContractExpenseScaleRate;
import com.capspay.utils.ParamsEnum.getReportsParams;
import com.capspay.utils.ParamsEnum.pointZerovalidParams;
import com.capspay.utils.ParamsEnum.tcrFileValidParams;
import com.capspay.utils.ResponseList;
import com.capspay.utils.SourceContext;
import com.capspay.utils.SourceUtil;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.SerializationFeature;
import com.google.gson.Gson;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;
import org.apache.commons.lang3.StringEscapeUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Lazy;
import org.springframework.core.env.Environment;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.context.request.RequestAttributes;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;
import org.springframework.web.util.HtmlUtils;

import javax.annotation.Nullable;
import javax.servlet.http.HttpServletResponse;
import java.io.File;
import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Collections;
import java.util.Date;
import java.util.HashMap;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.LinkedList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.Executors;
import java.util.stream.Collectors;

import static com.capspay.utils.ApplicationConstants.*;

@RestController
@Api(tags = "External Integrations", description = "External API's for FPS , FMS and OTHER Integrations")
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
    Environment environment;

    @Autowired
    CommonDao commonDao;

    @Autowired
    ProjectLocationService projectLocationService;

    @Autowired
    ProjectDao projectDao;

    @Autowired
    ContractService contractService;

    @Autowired
    ProjectLocationDao projectLocationDao;

    @Autowired
    CrewTimecardService crewTimecardService;

    @Autowired
    FringeService fringeService;

    @Autowired
    ClientDao clientDao;

    @Autowired
    PreInvoiceAuditService preInvoiceAuditService;

    @Autowired
    GtnService gtnService;

    @Autowired
    ContractUnionScheduleOccupationDao contractUnionScheduleOccupationDao;

    @Autowired
    ContractUnionScheduleOccupationScaleService contractUnionScheduleOccupationScaleService;

    @Autowired
    BatchDao batchDao;

    @Autowired
    UserService userService;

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
    UnionDao unionDao;

    @Autowired
    ExpenseService expenseService;

    @Autowired
    TaxIdListService taxIdListService;

    @Autowired
    ProjectController projectContoller;

    @Autowired
    UserDao userDao;

    @Autowired
    private ClientEmployeeService clientEmployeeService;

    @Autowired
    private ProjectEmployeeService projectEmployeeService;

    @Autowired
    private LocationService  locationService;

    @Autowired
    private UnionService unionService;

    @Autowired
    @Lazy
    @Qualifier("snsSendMessage")
    CommonProducer gtnProducer;

    @Autowired
    private ClientCoordinatorController clientCoordinatorController;

    @Autowired
    EmployeeOnboardingService employeeOnboardingService;

    @Autowired
    ContractUnionService contractUnionService;

    @Autowired
    ContractUnionScheduleService contractUnionScheduleService;

    @Autowired
    ContractUnionScheduleOccupationService contractUnionScheduleOccupationService;

    @Autowired
    BatchEventProducerFPSProxy batchEventProducerFPSProxy;

    @Autowired
    ProjectEventProducerFPSProxy projectEventProducerFPSProxy;

    @Autowired
    ProjectLocationEventProducerFPSProxy projectLocationEventProducerFPSProxy;

    @Autowired
    TimecardEventProducerFPSProxy timecardEventProducerFPSProxy;

    @Autowired
    private DeductionService deductionService;

    @Autowired
    private PaymentTypeService paymentTypeService;

    @Autowired
    private ClientContractService clientContractService;

 	@Autowired
    private TimecardImportService timecardImportService;

    @Autowired
    FileNotesErrorsWarningsService fileNotesErrorsWarningsService;

    @Autowired
    EorEmployeeDataFacade eorEmployeeDataFacade;


    @RequestMapping(value = "/fmsController/saveEorEmployeeDraftData", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    EorEmployeeDataDto saveEorEmployeeDraftData(@RequestBody EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
        logger.info("ExternalController -> saveEorEmployeeDraftData"+CommonUtil.nullCheck(eorEmployeeDataDto.getUpdateUser()));
        String source = CommonUtil.nullCheck(eorEmployeeDataDto.getSource());
        if (source.isEmpty()) {
            source = CommonUtil.nullCheck(eorEmployeeDataDto.getUpdateUser())+"";
        }

        ObjectMapper mapper = new ObjectMapper();
        PayrollInput payrollInput = new PayrollInput();
        payrollInput.setPayrollInput(mapper.writeValueAsString(eorEmployeeDataDto));
        payrollInput.setPayrollInputSource(source);
        payrollInput.setPayrollInputType("DraftData");
        payrollInput.setIsErrored(0);
        payrollInput.setIsProcessed(0);
        try {
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDataDto.getUpdateUser());
            if (CommonUtil.nullCheck(eorEmployeeDataDto.getSource()).isEmpty()) {
                throw new Exception(ApplicationConstants.EmptySource);
            }

            eorEmployeeDataDto.setFirstName(eorEmployeeDataDto.getFirstName().toUpperCase());
            eorEmployeeDataDto.setLastName(eorEmployeeDataDto.getLastName().toUpperCase());
            eorEmployeeDataDto.setLastPayrollInputId(payrollInput.getPayrollInputId());
            eorEmployeeDataDto = encodeClass(EorEmployeeDataDto.class, eorEmployeeDataDto);
            eorEmployeeDataDto = this.eorEmployeeService.saveEorEmployeeDraftData(eorEmployeeDataDto);
            payrollInput.setIsProcessed(1);
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDataDto.getUpdateUser());
            return eorEmployeeDataDto;
        } catch (Exception e) {
            payrollInput.setIsErrored(1);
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
            logger.info("FMS DD Payload   FMS DD Payload  FMS DD Payload \n" + mapper.writeValueAsString(externalDirectDepositDto));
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
            String message = "";
            String ssn = eorEmployeeDirectDepositDto.get(0).getSsn();
            if (CommonUtil.nullCheck(externalDirectDepositDto.getIsDirectDepositActive()) == 0) {
                eorEmployeeDirectDepositDto.get(0).setIsDirectDeposit(0);
                eorEmployeeDirectDepositDto.get(0).setUpdateUser(externalDirectDepositDto.getDirectDeposits().get(0).getUpdateUser());
                eorEmployeeDao.updatingIsDirectDepositFlag(ssn, eorEmployeeDirectDepositDto.get(0).getEmployeeTypeId(), payrollInput.getPayrollInputId(), externalDirectDepositDto.getIsDirectDepositActive(), null, eorEmployeeDirectDepositDto.get(0).getUpdateUser());
                return message = ApplicationConstants.Inactivating_DD;
            }

            if (StringUtils.isEmpty(message)) {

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
                        for(EorEmployeeDirectDepositDto fmsEorDirectDepositList:fmsEorEmployeeDirectDepositList){
							if(fmsEorDirectDepositList.getIsDirectDeposit() == 1
							   && CommonUtil.nullCheck(externalDirectDepositDto.getIsDirectDepositActive()) !=0
							   && CommonUtil.nullCheck(fmsEorDirectDepositList.getDeleted())==0){
								eorEmployeeDao.updatingIsDirectDepositFlag(ssn, fmsEorDirectDepositList.getEmployeeTypeId(), fmsEorDirectDepositList.getLastPayrollInputId(), externalDirectDepositDto.getIsDirectDepositActive(), null, fmsEorDirectDepositList.getUpdateUser());
								break;
							}
						}

                        message = "Direct Deposit information updated successfully";
                    } else {
                        throw new Exception("Fail, Employee with SSN " + ssn.replace(ssn.substring(0, 5), "XXX-XX-") + " not found");
                    }
                } else {
                    message = "Direct Deposit information updated successfully";
                }
                payrollInput.setIsProcessed(1);
                payrollInput.setPayrollInputSent(message);
                payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDirectDepositDto.get(0).getUpdateUser());
            return message;
            }
            payrollInput.setIsProcessed(1);
            payrollInput.setPayrollInputSent(message);
            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, eorEmployeeDirectDepositDto.get(0).getUpdateUser());
            return message;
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
        Integer employeeTypeId = null;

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
                    eorEmployeeCorporationDto.setSource(eorEmployeeDataDto.getSource());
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

            if(!"".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEmployeeType()))){
                employeeTypeId = EmployeeType.getEmployeeTypeId(eorEmployeeDataDto.getEmployeeType());

                if (CommonUtil.nullCheck(eorEmployeeDataDto.getEmployeeTypeId()) != CommonUtil.nullCheck(employeeTypeId)) {
                    throw new Exception("'EmployeeType' is not matching");
                }
            }

            if (eorEmployeeDataDto.getSource().equalsIgnoreCase("MYCNC")) {
                eorEmployeeDataDto.setPermanentAddressIsLatest(1);
                if(!"".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingZip()))
                        || !"".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingState()))
                        || !"".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingCity()))
                        || !"".equals(CommonUtil.nullCheck(eorEmployeeDataDto.getMailingAddressLine1()))){
                    eorEmployeeDataDto.setMailingAddressIsLatest(1);
                }else{
                    eorEmployeeDataDto.setMailingAddressIsLatest(0);
                }
                eorEmployeeDataDto.setW4FederalIsLatest(0);
                eorEmployeeDataDto.setCurrentW4FederalIsLatest(0);
                eorEmployeeDataDto.setIsCompletedI9Received(0);
                if (eorEmployeeDataDto.getEorEmployeeCorporationDto() != null) {
                    eorEmployeeDataDto.getEorEmployeeCorporationDto().setDeleted(0);
                    eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(1);
                }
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
                    if (eorEmployeeDataDto.getEorEmployeeCorporationDto() != null) {
                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setEorId(eorEmployeeDataDto.getEorId());
                    }
                    if (eorEmployeeDataDto.getEorId() != null && eorEmployeeDataDto.getEorId() != 0) {
                        eorEmployeeSsnDetails = eorEmployeeService.getEorEmployeeSearchByParams(eorEmployeeDataDto.getEorId(), "SSN", eorEmployeeDataDto.getSsn(), 1, 0, 100, "lastName", null,eorEmployeeDataDto.getClientId());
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
                                if (eorEmployeeDataDto.getEorEmployeeCorporationDto() != null) {
                                    eorEmployeeDataDto.getEorEmployeeCorporationDto().setDeleted(0);
                                }
                                eorEmployeeDataDto.setDeleted(0);
                                eorEmployeeDataDto.setUpdateCount(eorEmployeeData.getUpdateCount());
                            } else if (eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP") || eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP(I)") || eorEmployeeDto.getEmployeeType().equalsIgnoreCase("CORP(P)")) {
                                //grab state corp id for existing employee
                                EorEmployeeCorporationDto eorCorporationDto = eorEmployeeDataDto.getEorEmployeeCorporationDto();
                                List<EorEmployeeCorporationDto> corporationDtoList = eorEmployeeService.getEorEmployeeCorporationById(eorEmployeeDto.getEorLoanOutCorpId());
                                EorEmployeeCorporationDto corporationDto = eorEmployeeService.fetchEorEmployeeCorpDataByFEIN(eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId());
                                eorCorporationDto.setIsLOIReceived(corporationDtoList.get(0).getIsLOIReceived());
                                eorCorporationDto.setIsLOIReceivedDate(corporationDtoList.get(0).getIsLOIReceivedDate());
                                eorCorporationDto.setIsLOIExpiryDate(corporationDtoList.get(0).getIsLOIExpiryDate());
                                eorCorporationDto.setLoiUpdateDatetime(corporationDtoList.get(0).getLoiUpdateDatetime());
                                eorCorporationDto.setLoiUpdatedBy(corporationDtoList.get(0).getLoiUpdatedBy());
                                eorCorporationDto.setIsW9Received(corporationDtoList.get(0).getIsW9Received());
                                eorCorporationDto.setLastW9VerifiedDate(corporationDtoList.get(0).getLastW9VerifiedDate());
                                eorCorporationDto.setLoanOutSubmittedDate(corporationDtoList.get(0).getLoanOutSubmittedDate());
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
                                        eorEmployeeService.verifyAndUpdateCorpStateDetails(eorEmployeeDataDto, 0);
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
                                    eorEmployeeService.verifyAndUpdateCorpStateDetails(eorEmployeeDataDto, 0);
                                    eorEmployeeDataDto.setEorEmployeeCorporationId(corporationDtoList.get(0).getEorEmployeeCorporationId());
                                    eorEmployeeDataDto.getEorEmployeeCorporationDto().setEorEmployeeCorporationId(corporationDtoList.get(0).getEorEmployeeCorporationId());
                                    eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(1);
                                    eorEmployeeDataDto.getEorEmployeeCorporationDto().setUpdateCount(1);
                                    eorEmployeeDataDto.setUpdateCount(eorEmployeeData.getUpdateCount());
                                    eorEmployeeDataDto.setSource(eorEmployeeData.getSource());
                                    eorEmployeeDataDto.setDeleted(0);
                                }
                            }
                        }
                        inactivateExistCorp = 0;
                    }

                    //save corp employee
                    if (eorEmployeeDataDto.getIsW9VerificationSuccess() == 1) {
                        SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd");
                        //
                        if ("C".equalsIgnoreCase(eorEmployeeDataDto.getCitizenStatus()) || "G".equalsIgnoreCase(eorEmployeeDataDto.getCitizenStatus())) {
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsW9Received(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getIsW9Received()) == 0 ? 1 : eorEmployeeDataDto.getEorEmployeeCorporationDto().getIsW9Received());
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setLastW9VerifiedDate(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getLastW9VerifiedDate())) ? format.format(new Date()) : eorEmployeeDataDto.getEorEmployeeCorporationDto().getLastW9VerifiedDate());
                        }
                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setCorpType(eorEmployeeDataDto.getCorpType());
                        eorEmployeeService.verifyAndUpdateCorpStateDetails(eorEmployeeDataDto, 0);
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
                eorEmployeeDataDto.setIsCompletedI9Received(CommonUtil.nullCheck(eorEmployeeDataDto.getIsCompletedI9Received()));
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
                SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd");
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
                        if (CommonUtil.nullCheck(eorEmpMappingDto.getEmployeeStatus()).equalsIgnoreCase("A") && (eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("P") || eorEmployeeDataDto.getEmployeeStatus().equalsIgnoreCase("D"))) {
                            throw new Exception(ApplicationConstants.EMPLOYEE_STATUS_CHECK);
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
                            List<EorEmployeeCorporationDto> corporationDtoList = eorEmployeeService.getEorEmployeeCorporationById(eorEmpMappingDto.getEorEmployeeCorporationId());
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setDeleted(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getDeleted()));
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsActive(eorEmployeeDataDto.getEorEmployeeCorporationDto().getIsActive() == null ? 1 : eorEmployeeDataDto.getEorEmployeeCorporationDto().getIsActive());
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsLOIReceived(corporationDtoList.get(0).getIsLOIReceived());
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsLOIReceivedDate(corporationDtoList.get(0).getIsLOIReceivedDate());
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsLOIExpiryDate(corporationDtoList.get(0).getIsLOIExpiryDate());
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setLoiUpdateDatetime(corporationDtoList.get(0).getLoiUpdateDatetime());
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setLoiUpdatedBy(corporationDtoList.get(0).getLoiUpdatedBy());
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setLoanOutSubmittedDate(corporationDtoList.get(0).getLoanOutSubmittedDate());
                            if ("C".equalsIgnoreCase(eorEmployeeDataDto.getCitizenStatus()) || "G".equalsIgnoreCase(eorEmployeeDataDto.getCitizenStatus())) {
                                eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsW9Received(CommonUtil.nullCheck(corporationDtoList.get(0).getIsW9Received()) == 0 ? 1 : corporationDtoList.get(0).getIsW9Received());
                                eorEmployeeDataDto.getEorEmployeeCorporationDto().setLastW9VerifiedDate(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(corporationDtoList.get(0).getLastW9VerifiedDate())) ? format.format(new Date()) : corporationDtoList.get(0).getLastW9VerifiedDate());
                            } else if (CommonUtil.nullCheck(corporationDtoList.get(0).getIsW9Received()) == 1 && ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(corporationDtoList.get(0).getLastW9VerifiedDate()))) {
                                eorEmployeeDataDto.getEorEmployeeCorporationDto().setLastW9VerifiedDate(format.format(new Date()));
                            }
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setCorpType(eorEmployeeDataDto.getCorpType());
                            eorEmployeeService.verifyAndUpdateCorpStateDetails(eorEmployeeDataDto, 0);
                            if (CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationDto().getUpdateCount()) == 0) {
                                EorEmployeeCorporation eorEmployeeCorporation = commonDao.getEntityById(EorEmployeeCorporation.class, eorEmpMappingDto.getEorEmployeeCorporationId());
                                if (eorEmployeeCorporation != null) {
                                    //eorEmployeeDataDto.getEorEmployeeCorporationDto().setEorEmployeeCorporationId(eorEmployeeCorporation.getEorEmployeeCorporationId());
                                    eorEmployeeDataDto.getEorEmployeeCorporationDto().setUpdateCount(eorEmployeeCorporation.getUpdateCount());
                                }
                            }
                        }
                        if(!"".equals(eorEmpMappingDto.getSource())){
                            eorEmployeeDataDto.setSource(eorEmpMappingDto.getSource());
                        }
                        // Checking Id's are not null or 0
                        if (CommonUtil.nullCheck(eorEmpMappingDto.getEorEmployeeId()).equals(CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeId()))) {
                            // Permanent Address Id
                            if (CommonUtil.nullCheck(eorEmployeeDataDto.getpEorEmployeeAddressId()) == 0) {
                                eorEmployeeDataDto.setpEorEmployeeAddressId(eorEmpMappingDto.getpEorEmployeeAddressId());
                            }
                            // Mailing Address Id
                            if (CommonUtil.nullCheck(eorEmployeeDataDto.getMailingEorEmployeeAddressId()) == 0) {
                                eorEmployeeDataDto.setMailingEorEmployeeAddressId(eorEmpMappingDto.getMailingEorEmployeeAddressId());
                            }
                            //W4 Federal Id
                            if (CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCurrentW4FederalId()) == 0) {
                                eorEmployeeDataDto.setEorEmployeeCurrentW4FederalId((eorEmpMappingDto.getEorEmployeeW4FederalId()));
                            }
                            // Corporation Id
                            if (CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationId()) == 0) {
                                eorEmployeeDataDto.setEorEmployeeCorporationId(eorEmpMappingDto.getEorEmployeeCorporationId());
                            }
                            //Emergency Contact Id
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
                        if ("C".equalsIgnoreCase(eorEmployeeDataDto.getCitizenStatus()) || "G".equalsIgnoreCase(eorEmployeeDataDto.getCitizenStatus())) {
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsW9Received(1);
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setLastW9VerifiedDate(format.format(new Date()));
                        } else {
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setIsW9Received(eorEmployeeDataDto.getIsW9Received());
                            eorEmployeeDataDto.getEorEmployeeCorporationDto().setLastW9VerifiedDate(eorEmployeeDataDto.getLastW9VerifiedDate());
                        }
                        eorEmployeeDataDto.getEorEmployeeCorporationDto().setCorpType(eorEmployeeDataDto.getCorpType());
                        eorEmployeeService.verifyAndUpdateCorpStateDetails(eorEmployeeDataDto, 0);
                    }
                }

            }
            eorEmployeeDataDto = encodeClass(EorEmployeeDataDto.class, eorEmployeeDataDto);
            eorEmployeeService.validateEorEmployeeData(eorEmployeeDataDto);

            if (eorEmployeeDataDto.getEorEmployeeCorporationDto() != null && eorEmployeeDataDto.getEorEmployeeCorporationDto().getFedId() != null && CommonUtil.nullCheck(eorEmployeeDataDto.getEorEmployeeCorporationId()) == 0) {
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
            eorEmployeeDataDto.setMessage("Success");
        } catch (Exception e) {
            //	payrollInput.setException(e.getLocalizedMessage());
            String errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + e.getMessage();
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInput.setIsErrored(1);
            eorEmployeeDataDto.setMessage(errorMessage);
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
    ResponseList<List<EorEmployeeSearchDto>> getEorEmployeeSearchByParams(Integer eorId, String searchType, String searchBy, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection,Integer clientId) throws Exception {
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
            employeeSearchList = eorEmployeeService.getEorEmployeeSearchByParams(eorId, searchType, searchBy, page, startIndex, pageSize, sortColumn, sortDirection,clientId);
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
            JSONObject jsonObj = new JSONObject(input.getPayrollInputStr());
            Long batchId=Long.parseLong(jsonObj.getString("capspayTrackingId"));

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
            BatchEventDto batchEventDto = new BatchEventDto(batchId);
            batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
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
            JSONObject jsonObj = new JSONObject(input.getPayrollInputStr());
            Long batchId=Long.parseLong(jsonObj.getString("capspayTrackingId"));
            payrollInputId = automationTimecardService.updateReviewedPayload(input);
            BatchEventDto batchEventDto = new BatchEventDto(batchId);
            batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
        } catch (Exception e) {
            logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
            commonDao.saveAPILog(methodName,"processReviewTimecards", "Exception in Class : " + ExceptionUtils.getStackTrace(e), CommonUtil.nullCheck(input.getIpcpUser()).toString());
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


    @RequestMapping(value = "/fmsController/updateBatchStatus", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody String updateBatchStatus(@RequestBody UpdateBatchDto updateBatchDto) throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        if (updateBatchDto != null) {
            Long batchId = updateBatchDto.getBatchId();
            String batchStatus = updateBatchDto.getBatchStatus();
            String userId = CommonUtil.nullCheck(updateBatchDto.getUserId());
            String rtnStatus = ApplicationConstants.EMPTY_STRING;
            Integer clientId = 0;
            String source = CommonUtil.nullCheck(updateBatchDto.getSource()).isEmpty() ? ApplicationConstants.EMPTY_STRING : updateBatchDto.getSource();
            PayrollInput payrollInputData = new PayrollInput();
            String packageTrackingId = updateBatchDto.getPackageTrackingId();
            ObjectMapper mapper = new ObjectMapper();

            payrollInputData.setPayrollInput(mapper.writeValueAsString(updateBatchDto));
            payrollInputData.setPayrollInputSource(source);
            payrollInputData.setPayrollInputType("updateBatchStatus");
            payrollInputData.setPackageTrackingId(packageTrackingId);
            payrollInputData.setBatchId(batchId);
            payrollInputData.setIsErrored(0);
            payrollInputData.setIsProcessed(0);
            payrollInputData = payrollInputDao.saveOrUpdatePayrollInput(payrollInputData, Integer.parseInt(userId));
            String errorMessage = "";
            try {
                if (batchId != null && (batchStatus != null && !batchStatus.isEmpty()) && !userId.isEmpty()) {
                    Integer batchCount = timecardService.validateBatch(batchId);
                    if (CommonUtil.nullCheck(batchCount) == 0) {
                        return ApplicationConstants.BatchING_Not_Exist;
                    }
                    try {
                        String currentBatchStatus = batchService.getBatchStatusByBatchId(batchId);
                        String errMsg = null;
                        if(!currentBatchStatus.isEmpty() && (currentBatchStatus.equalsIgnoreCase("Submitted-ING") || currentBatchStatus.equalsIgnoreCase("In Progress-ING") || currentBatchStatus.equalsIgnoreCase("Completed-ING"))) {
                            String status = batchStatus.equalsIgnoreCase("Completed-ING") ? FileStatusEnum.Completed.getStatus() : FileStatusEnum.In_Progress.getStatus();
                            if (currentBatchStatus.equalsIgnoreCase("In Progress-ING") && batchStatus.equalsIgnoreCase("Completed-ING")) {
                                this.organizeDataForAutomationQueue(payrollInputData.getPayrollInputId(), packageTrackingId, batchId, userId);
                                timecardService.updateBatchStatus(batchId, Integer.valueOf(userId), batchStatus);
                                if (!CapsPayOneSource.equalsIgnoreCase(source)) {
                                    BatchEventDto batchEventDto = new BatchEventDto(batchId);
                                    batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
                                }
                                automationTimecardService.updatedReviewLogForBatchFiles(batchId, status, Integer.valueOf(userId));
                                Map<String, Object> clientIdDetails = projectDao.getProjectDetailsByBatchId(batchId);
                                if (clientIdDetails != null && clientIdDetails.size() > 0) {
                                    clientId = (Integer) clientIdDetails.get("clientId");
                                }
                                batchService.updatingIsReviewedAndIsProcessedFlags(batchId, Integer.valueOf(userId));
                                // Updating Is_Master_Filed and Is_Checked_Keyed to 1 for Completed-ING Batches(In Worklist Screen)
                                batchService.updatingIsMasterFiledAndIsCheckKeyedFlags(batchId, Integer.valueOf(userId));
                                // Sending email to coordinator
                                if (clientId != null && clientId > 0) {
                                    List<ClientCoordinatorDto> coordinatorList = clientCoordinatorDao.getClientCoordinatorListForClient(clientId);
                                    if (coordinatorList != null && !coordinatorList.isEmpty()) {
                                        StringBuilder msg = new StringBuilder();
                                        for ( ClientCoordinatorDto coordinator : coordinatorList ) {
                                            String subject = "File review completed for batch - " + batchId;
                                            msg.append("Hi ").append(coordinator.getClientCoordinatorName()).append(",\n\nReview of timecards for batch ").append(batchId).append(" is completed.");
                                            msg.append(" Please perform the needful updates.").append("\n");
                                            msg.append("\n\nThanks,\nCapsPay Team");
                                            automationTimecardService.sendEmail(coordinator.getEmail(), subject, msg.toString());
                                            msg.setLength(0);
                                        }
                                    }
                                }
                                rtnStatus = ApplicationConstants.BatchING_Success_Status;
                            } else if(currentBatchStatus.equalsIgnoreCase("Submitted-ING") && batchStatus.equalsIgnoreCase("In Progress-ING")) {
                                commonDao.saveAPILog(methodName, "Updating Batch Status", "Entering into 'updateBatchStatus' method: " + batchId, userId);
                                timecardService.updateBatchStatus(batchId, Integer.valueOf(userId), batchStatus);
                                if (!CapsPayOneSource.equalsIgnoreCase(source)) {
                                    BatchEventDto batchEventDto = new BatchEventDto(batchId);
                                    batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
                                }
                                automationTimecardService.updatedReviewLogForBatchFiles(batchId, status, Integer.parseInt(userId.trim()));
                                rtnStatus = ApplicationConstants.BatchING_Success_Status;
                            } else {
                                errMsg =  "Batch is in "+currentBatchStatus+" status cannot update to "+batchStatus;
                                return HtmlUtils.htmlEscape(errMsg);
                            }
                        } else {
                            errMsg ="Batch is in "+currentBatchStatus+" status cannot update to "+batchStatus;
                            return HtmlUtils.htmlEscape(errMsg);
                        }
                    } catch (Exception e) {
                        commonDao.saveAPILog(methodName, "Updating Batch Status : " + batchId, "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage(), null);
                        // logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
                        throw e;
                    }
                } else if (!CommonUtil.nullCheck(packageTrackingId).isEmpty()) {
                    this.organizeDataForAutomationQueue(payrollInputData.getPayrollInputId(), packageTrackingId, batchId, userId);
                    rtnStatus = ApplicationConstants.BatchING_Success_Status;
                } else {
                    rtnStatus = ApplicationConstants.BatchING_Params_NULL;
                }
                payrollInputData.setIsProcessed(1);
                payrollInputDao.saveOrUpdatePayrollInput(payrollInputData, Integer.parseInt(userId.trim()));
                return rtnStatus;
            } catch (Exception e) {
                errorMessage = "Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method :" + e.getStackTrace()[1].getMethodName() + ":" + ExceptionUtils.getStackTrace(e);
                payrollInputData.setException(errorMessage);
                payrollInputData.setIsErrored(1);
                payrollInputData = payrollInputDao.saveOrUpdatePayrollInput(payrollInputData, Integer.parseInt(userId.trim()));
                throw e;
            }
        } else {
            return "Invalid Parameters";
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
        Boolean isProjectNameChanged = false;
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
 			Integer projectId = projectDto.getProjectId();
            if (CommonUtil.nullCheck(projectDto.getDeleted()) == 1) {
                String isDeletd = ApplicationConstants.EMPTY_STRING;
                isDeletd = projectService.deleteProject(projectId, projectDto.getUpdateUser(), source);
                responseListVo.setProjectId(projectId);
                if ("Deleted".equals(isDeletd)) {
                    userService.deleteProjectUser(projectId, projectDto.getUpdateUser());
                    responseListVo.setIsSuccess(1);
                    responseListVo.setMessage("Project deleted Successfully");
                    payrollInput.setPayrollInputSent(new Gson().toJson(responseListVo));
                    try{
                        projectContoller.createOrUpdateProjectFMSOrg(projectId);
                    }catch (Exception ex){
                        commonDao.saveAPILog("saveOrUpdateProject",step,ExceptionUtils.getStackTrace(ex),projectDto.getUpdateUser()+"");
                    }
                } else {
                    throw new Exception(isDeletd);
                }
                if(!isDataMigration){
                    payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, projectDto.getUpdateUser());
                }
                if (!CapsPayOneSource.equalsIgnoreCase(source)) {
                    if (projectId != null && projectId > 0) {
                        ProjectEventDto projectEventDto = new ProjectEventDto(projectId);
                        projectEventProducerFPSProxy.sendEvent(projectEventDto, ActionType.DELETE);
                    }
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
             isProjectNameChanged = projectDto.getIsUpdateFMSOrg();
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
            String response = projectService.saveOrUpdateProject(projectDto, projectUser2, projectLocationList, CapsPayOneSource);
            responseListVo = mapper.readValue(response, ProjectResponse.class);
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(1);
        } catch (Exception e) {
            commonDao.saveAPILog("saveOrUpdateProject", "Exception", "Exception Message : " + ExceptionUtils.getStackTrace(e), projectDto.getUpdateUser()!=null?projectDto.getUpdateUser()+"":null);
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
            if ("CreateProject".equalsIgnoreCase(step) || isProjectNameChanged) {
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
        String source = "", payrollInputType = "", packageTrackingId = "", childPackageTrackingId = "", batchId = "", fileKeys = "", ssn = "";
        Integer user = 0, projectId = null, clientId = null;
        if (i9FormData != null || w4FormData != null) {
            source = i9FormData != null ? i9FormData.getSource() : w4FormData.getSource();
            user = i9FormData != null ? i9FormData.getUpdateUser() : w4FormData.getUpdateUser();
            payrollInputType = i9FormData != null ? "CREATE_I9_EMPLOYEE" : "CREATE_W4_EMPLOYEE";
            ssn = i9FormData != null ? i9FormData.getSsn() : w4FormData.getSsn();
        } else if (w9FormData != null) {
            source = w9FormData.getSource();
            user = w9FormData.getUpdateUser();
            payrollInputType = "CREATE_W9_EMPLOYEE";
            ssn = w9FormData.getSsn();
        }
        if(ddFormDto != null) {
            eorEmpMappingDto.setExceptionMessage("Direct Deposit cannot be sent in Create Request");
            return eorEmpMappingDto;
        }
        if (trackingDetailsData != null) {
            packageTrackingId = trackingDetailsData.getPackageTrackingId();
            childPackageTrackingId = trackingDetailsData.getChildPackageTrackingId();
            batchId = trackingDetailsData.getCapspayTrackingId();
            fileKeys = trackingDetailsData.getFileKeys();
            projectId = trackingDetailsData.getProjectId();
            clientId = trackingDetailsData.getClientId();
        }
        // convert your data to json
        Gson gson = new Gson();
        String employeeFormDataList = gson.toJson(employeeFormDataDto);
        payrollInput.setPayrollInput(employeeFormDataList);
        payrollInput.setPackageTrackingId(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(packageTrackingId)) ? null : packageTrackingId);
        payrollInput.setChildPackageTrackingId(ApplicationConstants.EMPTY_STRING.equals(childPackageTrackingId) ? null : childPackageTrackingId);
        payrollInput.setPayrollInputSource(source);
        payrollInput.setPayrollInputType(payrollInputType);
        payrollInput.setIsErrored(0);
        payrollInput.setIsProcessed(0);
        payrollInput.setClientId(clientId);
        payrollInput.setProjectId(projectId);
        payrollInput.setBatchId(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(batchId)) ? null : Long.valueOf(batchId));
        payrollInput.setSsn(CommonUtil.nullCheck(ssn).isEmpty() ? null : ssn.length() > 9 ? ssn.substring(0, 9) : ssn);

        // Saving to Payroll_Input Table
        payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
        if ("IPCP".equalsIgnoreCase(source)) {
            if (CommonUtil.nullCheck(batchId).isEmpty() && !CommonUtil.nullCheck(fileKeys).isEmpty()) {
                Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(fileKeys, TIMECARD_REVIEW);
                FileInput fileInput = new FileInput();
                if (CommonUtil.nullCheck(fileInputId) > 0) {
                    fileInput = commonDao.getEntityById(FileInput.class, Long.valueOf(fileInputId));
                    fileInput.setPackageTrackingId(packageTrackingId);
                    fileInput.setProjectId(projectId);
                    fileInput.setUpdatedBy(user);
                    fileInput.setUpdatedOn(new Date());
                    commonDao.saveFileInputData(fileInput);
                } else {
                    fileInput.setUploadFileName(trackingDetailsData != null ? trackingDetailsData.getFileName() : null);
                    fileInput.setFileReferenceId(fileKeys);
                    fileInput.setIsReviewed(0);
                    fileInput.setFileType(ApplicationConstants.TIMECARD_REVIEW);
                    fileInput.setFileInputReceived(employeeFormDataList);
                    fileInput.setIsFileUploadInProgress(0);
                    fileInput.setIsReceivedEmptyInput(0);
                    fileInput.setProjectId(projectId);
                    fileInput.setPackageTrackingId(packageTrackingId);
                    fileInput.setCreatedBy(user);
                    fileInput.setCreatedOn(new Date());
                    fileInput.setIsDeleted(0);
                    commonDao.saveFileInputData(fileInput);
                }
            }
            return eorEmpMappingDto;
        } else {
            if (i9FormData != null && w4FormData != null) {
                // Process I9 Form
                W4FormDto w4EmployeeFormData = w4FormData;
                employeeFormDataDto.setW4FormDto(null);
                eorEmpMappingDto = employeeOnboardingService.createEmployee(employeeFormDataDto, payrollInput, ApplicationConstants.EMPTY_STRING);
                if (eorEmpMappingDto != null && eorEmpMappingDto.getExceptionMessage() != null && !eorEmpMappingDto.getExceptionMessage().isEmpty()) {
                    payrollInput.setIsErrored(1);
                    payrollInput.setPayrollInputSent(gson.toJson(eorEmpMappingDto));
                    payrollInput.setException(eorEmpMappingDto.getExceptionMessage());
                    payrollInput.setIsProcessed(0);
                    payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                    return eorEmpMappingDto;
                }
                // Process W4 Form
                employeeFormDataDto.setI9FormDto(null);
                employeeFormDataDto.setW4FormDto(w4EmployeeFormData);
                if (ssn != null && !ssn.isEmpty() && ssn.equalsIgnoreCase(w4EmployeeFormData.getSsn())) {
                    eorEmpMappingDto = employeeOnboardingService.updateEmployee(employeeFormDataDto, payrollInput);
                } else {
                    eorEmpMappingDto = employeeOnboardingService.createEmployee(employeeFormDataDto, payrollInput, ApplicationConstants.EMPTY_STRING);
                }
                if (eorEmpMappingDto != null && eorEmpMappingDto.getExceptionMessage() != null && !eorEmpMappingDto.getExceptionMessage().isEmpty()) {
                    payrollInput.setIsErrored(1);
                    payrollInput.setPayrollInputSent(gson.toJson(eorEmpMappingDto));
                    payrollInput.setException(eorEmpMappingDto.getExceptionMessage());
                    payrollInput.setIsProcessed(0);
                } else if (eorEmpMappingDto != null){
                    payrollInput.setIsProcessed(1);
                    payrollInput.setIsErrored(0);
                    payrollInput.setPayrollInputSent(gson.toJson(eorEmpMappingDto));
                }
                payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                return eorEmpMappingDto;
            } else {
                eorEmpMappingDto = employeeOnboardingService.createEmployee(employeeFormDataDto, payrollInput, ApplicationConstants.EMPTY_STRING);
            }
            if (eorEmpMappingDto != null && eorEmpMappingDto.getExceptionMessage() != null && !eorEmpMappingDto.getExceptionMessage().isEmpty()) {
                payrollInput.setIsErrored(1);
                payrollInput.setPayrollInputSent(gson.toJson(eorEmpMappingDto));
                payrollInput.setException(eorEmpMappingDto.getExceptionMessage());
                payrollInput.setIsProcessed(0);
            } else if (eorEmpMappingDto != null){
                payrollInput.setIsProcessed(1);
                payrollInput.setIsErrored(0);
                payrollInput.setPayrollInputSent(gson.toJson(eorEmpMappingDto));
            }
            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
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
        String source = "", payrollInputType = "", packageTrackingId = "", childPackageTrackingId = "", batchId = "", fileKeys = "", ssn = "";
        Integer user = 0, projectId = null, clientId = null, eorEmployeeId = null, eorEmployeeMasterId = null;
        if (i9FormData != null || w4FormData != null) {
            source = i9FormData != null ? i9FormData.getSource() : w4FormData.getSource();
            user = i9FormData != null ? i9FormData.getUpdateUser() : w4FormData.getUpdateUser();
            payrollInputType = i9FormData != null ? "UPDATE_I9_EMPLOYEE" : "UPDATE_W4_EMPLOYEE";
            ssn = i9FormData != null ? i9FormData.getSsn() : w4FormData.getSsn();
            eorEmployeeId = i9FormData != null ? i9FormData.getEorEmployeeId() : w4FormData.getEorEmployeeId();
            eorEmployeeMasterId = i9FormData != null ? i9FormData.getEorEmployeeMasterId() : w4FormData.getEorEmployeeMasterId();
        } else if (w9FormData != null) {
            source = w9FormData.getSource();
            user = w9FormData.getUpdateUser();
            payrollInputType = "UPDATE_W9_EMPLOYEE";
            ssn = w9FormData.getSsn();
            eorEmployeeId = w9FormData.getEorEmployeeId();
            eorEmployeeMasterId = w9FormData.getEorEmployeeMasterId();
        } else if (ddFormDto != null) {
            source = CommonUtil.nullCheck(ddFormDto.getSource()).isEmpty() ? CommonUtil.nullCheck(ddFormDto.getUserId()): CommonUtil.nullCheck(ddFormDto.getSource());
            user = ddFormDto.getUpdateUser();
            payrollInputType = "DD_BY_FORM";
            ssn = ddFormDto.getSsn();
        }
        eorEmployeeDataDto.setUpdateUser(user);
        if (trackingDetailsData != null) {
            packageTrackingId = trackingDetailsData.getPackageTrackingId();
            childPackageTrackingId = trackingDetailsData.getChildPackageTrackingId();
            batchId = trackingDetailsData.getCapspayTrackingId();
            fileKeys = trackingDetailsData.getFileKeys();
            projectId = trackingDetailsData.getProjectId();
            clientId = trackingDetailsData.getClientId();
        }
//		 Gson gson = new Gson();
        // convert your data to json
        //String employeeFormDataList = gson.toJson(employeeFormDataDto);
        String employeeFormDataList = mapper.writeValueAsString(employeeFormDataDto);
        payrollInput.setPayrollInput(employeeFormDataList);
        payrollInput.setPackageTrackingId(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(packageTrackingId)) ? null : packageTrackingId);
        payrollInput.setChildPackageTrackingId(ApplicationConstants.EMPTY_STRING.equals(childPackageTrackingId) ? null : childPackageTrackingId);
        payrollInput.setPayrollInputSource(source);
        payrollInput.setPayrollInputType(payrollInputType);
        payrollInput.setIsErrored(0);
        payrollInput.setIsProcessed(0);
        payrollInput.setClientId(clientId);
        payrollInput.setProjectId(projectId);
        payrollInput.setBatchId(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(batchId)) ? null : Long.valueOf(batchId));
        payrollInput.setSsn(CommonUtil.nullCheck(ssn).isEmpty() ? null : ssn.length() > 9 ? ssn.substring(0, 9) : ssn);
        payrollInput.setEorEmployeeId(eorEmployeeId);
        payrollInput.setEorEmployeeMasterId(eorEmployeeMasterId);
        // Saving to Payroll_Input Table
        payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
        if ("IPCP".equalsIgnoreCase(source) || "DD_BY_FORM".equalsIgnoreCase(payrollInputType)) {
            if (CommonUtil.nullCheck(batchId).isEmpty() && !CommonUtil.nullCheck(fileKeys).isEmpty()) {
                Integer fileInputId = batchDao.getFileInputIdByFileReferenceId(fileKeys, TIMECARD_REVIEW);
                FileInput fileInput = new FileInput();
                if (CommonUtil.nullCheck(fileInputId) > 0) {
                    fileInput = commonDao.getEntityById(FileInput.class, Long.valueOf(fileInputId));
                    fileInput.setPackageTrackingId(packageTrackingId);
                    fileInput.setProjectId(projectId);
                    fileInput.setUpdatedBy(user);
                    fileInput.setUpdatedOn(new Date());
                    commonDao.saveFileInputData(fileInput);
                } else {
                    fileInput.setUploadFileName(trackingDetailsData != null ? trackingDetailsData.getFileName() : null);
                    fileInput.setFileReferenceId(fileKeys);
                    fileInput.setIsReviewed(0);
                    fileInput.setFileType(ApplicationConstants.TIMECARD_REVIEW);
                    fileInput.setFileInputReceived(employeeFormDataList);
                    fileInput.setIsFileUploadInProgress(0);
                    fileInput.setIsReceivedEmptyInput(0);
                    fileInput.setProjectId(projectId);
                    fileInput.setPackageTrackingId(packageTrackingId);
                    fileInput.setCreatedBy(user);
                    fileInput.setCreatedOn(new Date());
                    fileInput.setIsDeleted(0);
                    commonDao.saveFileInputData(fileInput);
                }
            }
            return eorEmpMappingDto;
        } else {
            // Updating Employee apart from source IPCP
            if (i9FormData != null && w4FormData != null) {
                // Process I9 Form
                W4FormDto w4EmployeeFormData = w4FormData;
                employeeFormDataDto.setW4FormDto(null);
                eorEmpMappingDto = employeeOnboardingService.updateEmployee(employeeFormDataDto, payrollInput);
                if (eorEmpMappingDto != null && eorEmpMappingDto.getExceptionMessage() != null && !eorEmpMappingDto.getExceptionMessage().isEmpty()) {
                    payrollInput.setIsErrored(1);
                    payrollInput.setPayrollInputSent(mapper.writeValueAsString(eorEmpMappingDto));
                    payrollInput.setException(eorEmpMappingDto.getExceptionMessage());
                    payrollInput.setIsProcessed(0);
                    payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                    return eorEmpMappingDto;
                }
                // Process W4 Form
                employeeFormDataDto.setI9FormDto(null);
                employeeFormDataDto.setW4FormDto(w4EmployeeFormData);
                eorEmpMappingDto = employeeOnboardingService.updateEmployee(employeeFormDataDto, payrollInput);
                if (eorEmpMappingDto != null && eorEmpMappingDto.getExceptionMessage() != null && !eorEmpMappingDto.getExceptionMessage().isEmpty()) {
                    payrollInput.setIsErrored(1);
                    payrollInput.setPayrollInputSent(mapper.writeValueAsString(eorEmpMappingDto));
                    payrollInput.setException(eorEmpMappingDto.getExceptionMessage());
                    payrollInput.setIsProcessed(0);
                } else if (eorEmpMappingDto != null) {
                    payrollInput.setIsProcessed(1);
                    payrollInput.setIsErrored(0);
                    payrollInput.setPayrollInputSent(mapper.writeValueAsString(eorEmpMappingDto));
                }
                payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
                return eorEmpMappingDto;
            } else {
                eorEmpMappingDto = employeeOnboardingService.updateEmployee(employeeFormDataDto, payrollInput);
            }
            if (eorEmpMappingDto != null && eorEmpMappingDto.getExceptionMessage() != null && !eorEmpMappingDto.getExceptionMessage().isEmpty()) {
                payrollInput.setIsErrored(1);
                payrollInput.setPayrollInputSent(mapper.writeValueAsString(eorEmpMappingDto));
                payrollInput.setException(eorEmpMappingDto.getExceptionMessage());
                payrollInput.setIsProcessed(0);
            } else if (eorEmpMappingDto != null){
                payrollInput.setIsProcessed(1);
                payrollInput.setIsErrored(0);
                payrollInput.setPayrollInputSent(mapper.writeValueAsString(eorEmpMappingDto));
            }
            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, user);
            return eorEmpMappingDto;
        }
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
    List<EorEmployeeDetailedDataDto> getSearchEmployeeDetailsByParams(@RequestBody SearchEmployeeDetailsDto searchEmployeeDetailsDto) throws Exception {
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
	    List<EorEmployeeDetailedDataDto> eorEmployeeDataDtos = null;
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
	            eorEmployeeDataDtos = eorEmployeeDataFacade.getEorEmployeeDetailedData(searchEmployeeDetailsDto.getEorId(), eorEmployeeId);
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
        payrollInput.setPayrollInputSent(new Gson().toJson(projectUserList));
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
                    }else{
                        if (CommonUtil.nullCheck(projectLocationDao.isProjectLocationAvaliable(pld.getProjectId(), pld.getProjectLocationId())) == 0) {
                            throw new Exception("Invalid Project Location");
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
                        pld.setSource(source);
                    }
                    Integer projectLocationId2 = CommonUtil.nullCheck(pld.getProjectLocationId());

                    if (CommonUtil.nullCheck(projectLocationId) > 0 && pld.getDeleted() != 1) {
                        commonDao.saveAPILog(methodName, step, "Duplicate Zip found" + pld.getLocationId(), pld.getUpdateUser().toString());
                        throw new Exception("Location already exists");
                    } else if (pld.getDeleted() == 1) {
                        if(!"CapsPayOne".equalsIgnoreCase(source)){
                            throw new Exception("This work location is associated with a project created by FPS, it can be deleted via FPS or contact system support");
                        }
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
                    } else if(CommonUtil.nullCheck(pld.getProjectLocationId()) == 0){
                        List<ProjectLocationDto> activeProjectLocations = projectLocationService.getProjectWorkLocationComboList(projectLocationDtoList.getProjectId(), projectLocationDtoList.getIsExternalUser());
                        if (activeProjectLocations.size() == 4) {
                            throw new Exception("Maximum 4 active Project Locations are allowed for a project.");
                        }
                    }
                    pld = this.projectLocationService.saveOrUpdateProjectLocation(pld);
                    projectLocationId = pld.getProjectLocationId();
                    if (!CapsPayOneSource.equalsIgnoreCase(source)) {
                        if (projectLocationId != null && projectLocationId > 0) {
                            String action = update ? pld.getDeleted() == 1 ? "Delete" : "Update" : "Add";
                            ProjectLocationEventDto projectLocationEventDto = new ProjectLocationEventDto(projectLocationId);
                            projectLocationEventProducerFPSProxy.sendEvent(projectLocationEventDto, ActionType.resolve(action));
                        }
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
                exceptionMsg.append(response.getMessage() + "\n");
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
    @ApiOperation(value = "Save or Update Batch details", notes = "Save or Update Batch details")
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
        String importsErrors = null;
        String importsWarnings = null;
        FileNotesErrorsWarningsDto fileNotesErrorsWarningsDto = new FileNotesErrorsWarningsDto();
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
            payrollInput.setProjectId(batchDto.getProjectId());
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, batchDto.getUpdateUser());
            batchDto.setPayrollInputId(payrollInput.getPayrollInputId());

            if (!EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getErrorMessage()))) {
                importsErrors = batchDto.getErrorMessage();
                batchDto.setErrorMessage(null);
            }

            if (!EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getWarnings()))) {
                importsWarnings = batchDto.getWarnings();
                batchDto.setWarnings(null);
            }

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
                if (!ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(batchDto.getWarnings()))) {
                    warnings = "with warning - " + batchDto.getWarnings();
                }
                String msg = CommonUtil.nullCheck(batchDto.getUpdateCount()) == 0 ? "Batch Created " : "Batch Updated ";
                response.setIsSuccess(1);
                response.setMessage(msg + (ApplicationConstants.EMPTY_STRING.equals(warnings) ? "Successfully" : warnings));
                response.setBatchId(batchDto.getBatchId());
                if (!EMPTY_STRING.equals(CommonUtil.nullCheck(importsErrors))) {
                    batchDto.setErrorMessage(importsErrors);
                }
                if (!EMPTY_STRING.equals(CommonUtil.nullCheck(importsWarnings))) {
                    batchDto.setWarnings(importsWarnings);
                }
                //Saving File Input, Notes, Errors & Warnings.
                fileNotesErrorsWarningsDto.setFileName(batchDto.getFileName());
                fileNotesErrorsWarningsDto.setFileReferenceId(batchDto.getFileReferenceId());
                fileNotesErrorsWarningsDto.setBatchId(batchDto.getBatchId());
                fileNotesErrorsWarningsDto.setProjectId(batchDto.getProjectId());
                fileNotesErrorsWarningsDto.setUpdateUser(batchDto.getUpdateUser());
                fileNotesErrorsWarningsDto.setFileType(FILE_TYPE_EXCEL_IMPORTS);
                fileNotesErrorsWarningsDto.setSourceType("BATCH");
                fileNotesErrorsWarningsDto.setSourceId(batchDto.getBatchId());
                fileNotesErrorsWarningsDto.setParentTable("BAT");
                fileNotesErrorsWarningsDto.getNotes().add(batchDto.getNotes());
                fileNotesErrorsWarningsDto.setErrors(batchDto.getErrorMessage());
                fileNotesErrorsWarningsDto.setWarnings(batchDto.getWarnings());
                fileNotesErrorsWarningsDto.setWorkSheetName(batchDto.getWorkSheetName());
                fileNotesErrorsWarningsDto.setFileFormat(batchDto.getFileFormat());
                fileNotesErrorsWarningsService.saveFileNotesErrorsWarnings(fileNotesErrorsWarningsDto);

            }
            payrollInput.setPayrollInputSent(mapper.writeValueAsString(response));
            payrollInput.setIsProcessed(1);
            payrollInput.setIsErrored(0);
            payrollInput.setBatchId(response.getBatchId());
        } catch (Exception e) {
            response.setIsSuccess(0);
            response.setMessage(e.getMessage() != null && !e.getMessage().toString().contains("exception") ? e.getMessage() : ApplicationConstants.INTERNAL_ERROR);
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);
            payrollInput.setPayrollInputSent(mapper.writeValueAsString(response));
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInput.setBatchId(response.getBatchId());
        }
        payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, batchDto.getUpdateUser());
        if (!CapsPayOneSource.equalsIgnoreCase(source)) {
            if (response.getIsSuccess() == 1) {
                String action = step.equals("CreateBatch") ? "Add" : "Update";
                BatchEventDto batchEventDto = new BatchEventDto(batchDto.getBatchId());
                batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.resolve(action));
            }
        }
        return response;
    }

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
            Map<String, Integer> inputParams = this.projectDao.getProjectInput(projectId, projectLocationId, unionLocalId);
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
        String source = CommonUtil.nullCheck(timecardCreationDto.getSource()).isEmpty() ? ApplicationConstants.EMPTY_STRING : timecardCreationDto.getSource();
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
            timecardResponse.put("message", "Timecard creation failed.");
            responses.add(timecardResponse);
            payrollInput.setPayrollInputSent(mapper.writeValueAsString(responses));
            if("".equalsIgnoreCase(timecardCreationDto.getSpExceptionErrors())){
                payrollInput.setException(ExceptionUtils.getStackTrace(e));
            }else{
                payrollInput.setException(timecardCreationDto.getSpExceptionErrors());
            }
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);
        }
        payrollInputDao.saveOrUpdatePayrollInput(payrollInput, timecardCreationDto.getUpdateUser());
        boolean hasOneIsSuccess = false;
        if (!CapsPayOneSource.equalsIgnoreCase(source)) {
            for (Map<String, Object> response : responses) {
                if (response.get("isSuccess").equals(1)) {
                    hasOneIsSuccess = true;
                    TimecardEventDto timecardEventDto = new TimecardEventDto((Long) response.get("timecardHeaderId"));
                    timecardEventProducerFPSProxy.sendEvent(timecardEventDto, ActionType.CREATE);
                }
            }
            if (hasOneIsSuccess) {
                BatchEventDto batchEventDto = new BatchEventDto(timecardCreationDto.getBatchId());
                batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
            }
        }
        return responses;
    }

    @RequestMapping(value = "/fmsController/updateTimecard", method = RequestMethod.POST, headers = "Accept=application/json")

    @ResponseBody
    public List<Map<String, Object>> updateTimecard(@RequestBody TimecardCreationDto timecardCreationDto)
            throws Exception {
        timecardCreationDto = encodeClass(TimecardCreationDto.class, timecardCreationDto);
        String source = CommonUtil.nullCheck(timecardCreationDto.getSource()).isEmpty() ? ApplicationConstants.EMPTY_STRING : timecardCreationDto.getSource();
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
            payrollInput.setPayrollInputSent(mapper.writeValueAsString(responses));
            if("".equalsIgnoreCase(timecardCreationDto.getSpExceptionErrors())){
                payrollInput.setException(ExceptionUtils.getStackTrace(e));
            }else{
                payrollInput.setException(timecardCreationDto.getSpExceptionErrors());
            }
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);

        }
        payrollInputDao.saveOrUpdatePayrollInput(payrollInput, timecardCreationDto.getUpdateUser());
        boolean hasOneIsSuccess = false;
        if (!CapsPayOneSource.equalsIgnoreCase(source)) {
            for(Map<String, Object> response: responses) {
                if (response.get("isSuccess").equals(1)) {
                    hasOneIsSuccess = true;
                    TimecardEventDto timecardEventDto = new TimecardEventDto((Long) response.get("timecardHeaderId"));
                    timecardEventProducerFPSProxy.sendEvent(timecardEventDto, ActionType.UPDATE);
                }
            }
            if (hasOneIsSuccess) {
                BatchEventDto batchEventDto = new BatchEventDto(timecardCreationDto.getBatchId());
                batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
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
                timecards.append(i == 0 ? timecardHeaderIds.get(i) : ", " + timecardHeaderIds.get(i));
            }

            String validation = timecardService.validateMoveTimecards(targetBatchId, sourceBatchId, timecardHeaderIds);
            if (!"".equals(CommonUtil.nullCheck(validation))) {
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
        if (!CapsPayOneSource.equalsIgnoreCase(source)) {
            if (moveTimecardResponseDto != null && moveTimecardResponseDto.getIsSuccess() == 1) {
                for (int i = 0; i < timecardHeaderIds.size(); i++) {
                    TimecardEventDto timecardEventDto = new TimecardEventDto(timecardHeaderIds.get(i));
                    timecardEventProducerFPSProxy.sendEvent(timecardEventDto, ActionType.UPDATE);
                }
                BatchEventDto sourceBatchEventDto = new BatchEventDto(sourceBatchId);
                batchEventProducerFPSProxy.sendEvent(sourceBatchEventDto, ActionType.UPDATE);
                BatchEventDto targetBatchEventDto = new BatchEventDto(targetBatchId);
                batchEventProducerFPSProxy.sendEvent(targetBatchEventDto, ActionType.UPDATE);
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
                commonDao.saveAPILog(methodName, "INGTNPROCESS", "Have InvoiceTotals Mismatch, updated Invoicetotals table" + invoiceGroupId, userId + ApplicationConstants.EMPTY_STRING);
            }
        } else {
            commonDao.saveAPILog(methodName, "INGTNPROCESS", "No InvoiceTotals Mismatch" + invoiceGroupId, userId + ApplicationConstants.EMPTY_STRING);
        }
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
                timecards.append(i == 0 ? timecardHeaderIds.get(i) : ", " + timecardHeaderIds.get(i));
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
                response = timecardService.deleteTimecards(updateUser, timecards.toString(), 0, source);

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
            Long timecardHeaderId = null;
            String source = null;
            Integer updateUser = null;

            try {
                timecardHeaderId = ((Integer) getTimecardDetailsParams.get(GetTimecardDetailsParams.timecardHeaderId.toString())).longValue();
                updateUser = (Integer) getTimecardDetailsParams.get(GetTimecardDetailsParams.updateUser.toString());
                source = getTimecardDetailsParams.get(GetTimecardDetailsParams.source.toString()).toString();
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if ("".equals(CommonUtil.nullCheck(source))
                    || CommonUtil.nullCheck(updateUser) == 0) {
                throw CommonUtil.invalidParams;
            }

            if (userService.isExternalUser(updateUser, null, null) != 1) {
                throw new Exception("Invalid User");
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            String details = null;

            details = timecardService.getTimcardDetails(timecardHeaderId);
            if (details==null || details.isEmpty()) {
                throw new Exception("No Timecard Details found for this combination");
            }
            timecardDetailsResponseDto.put("isSuccess", 1);
            timecardDetailsResponseDto.put("timecardDetails", details);
            List <String> fpsWarningsList = timecardService.getFpsTimecardWarningMessages(timecardHeaderId.intValue());
            String fpsWarningsString = joinWarnings(fpsWarningsList, "\n");
            if(StringUtils.isNotEmpty(fpsWarningsString)){
                timecardDetailsResponseDto.put("warnings", fpsWarningsString);
            }
            List<TimeCardMessageDto> fringeErrorList = fringeService.getTimecardMessagesList(timecardHeaderId.intValue());
            String errors = getFringeErrorMessage(fringeErrorList);
            if(StringUtils.isNotEmpty(errors)){
                timecardDetailsResponseDto.put("errors",errors);
            }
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
                        commonDao.saveAPILog("unconsolidate", "UNCONSOLIDATE", "Exception in Class : " + ExceptionUtils.getStackTrace(e), updateUser.toString());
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
                    BatchEventDto batchEventDto = new BatchEventDto((long) batchId);
                    batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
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
            tch.setStartOfWeek(workStartDate);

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
            workStatusComboList = workStatusService.getWorkStatusComboListByUnionId(contractType, CommonUtil.nullCheck(unionId), 0);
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
            tch.setStartOfWeek(workStartDate);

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
            if(e.getMessage().toLowerCase().contains("exception")){
                commonDao.saveAPILog("getContractAndScheduleInformationByParams", "Exception", e.getMessage(), updateUser.toString());
            }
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

            if(CapsPayOneSource.equalsIgnoreCase(source) && (!BatchStatus.Submitted.getStatus().equalsIgnoreCase(batchStatus)  &&  !BatchStatus.Completed.getStatus().equalsIgnoreCase(batchStatus) && !BatchStatus.Open.getStatus().equalsIgnoreCase(batchStatus))){
                throw new Exception("Invalid Batch Status. Please use either Submitted, Completed or Open");
            }
            if(BatchStatus.Submitted.toString().equalsIgnoreCase(batchStatus)){
                action = "Submit";
            }else if (BatchStatus.Completed.toString().equalsIgnoreCase(batchStatus)) {
                action = "Complete";
            }else if(BatchStatus.Open.toString().equalsIgnoreCase(batchStatus)) {
                action = "ReOpen";
            }
            validation = CommonUtil.nullCheck(batchService.updateBatchValidation(batchId,action));
            if (!EMPTY_STRING.equals(validation)) {
                throw new Exception(validation);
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

        if (!CapsPayOneSource.equalsIgnoreCase(source)) {
            if (updateBatchresponse.get("isSuccess").equals(1)) {
                BatchEventDto batchEventDto = new BatchEventDto(batchId);
                batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.UPDATE);
            }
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
            SourceContext.setSource(source);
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
                    timecardHeaderDto.setUpdateUser(updateUser);
                    timecardHeaderDto = crewTimecardController.saveOrUpdateCrewTimecard(timecardHeaderDto, source);
                    timecardResponse = new HashMap<String, Object>();
                    Long tchId = timecardHeaderDto.getTimecardHeaderId() != null ? (long) timecardHeaderDto.getTimecardHeaderId() : 0;
                    String errorMessages = timecardHeaderDto.getErrorMessage() != null ? timecardHeaderDto.getErrorMessage().toString() : null;
                    Boolean isSuccess = true;

                    if(CommonUtil.nullCheck(timecardHeaderDto.getIsSucces()) == 0 || CommonUtil.nullCheck(timecardHeaderDto.getIsCalcError())  == 1){
                        isSuccess = false;
                    }
                    if (!timecardHeaderDto.getMessageList().isEmpty()) {
                        for (MessageDto messages : timecardHeaderDto.getMessageList()) {
                            String warningMessage = messages.getMessage();
                            htgWarningMessageList.add(warningMessage);
                        }
                    }
                    if (CommonUtil.nullCheck(timecardHeaderDto.getIsMinWageError()) != 0 && CommonUtil.nullCheck(timecardHeaderDto.getIsMinWageError()) == 1) {
                        String minWageMessage = "MINIMUM WAGE RATES MAY NOT MEET GUIDELINES (SUCH RATES DIFFER BASED ON EMPLOYER SIZE AND SPECIFIC WORK LOCATION). IT IS THE COMMON LAW EMPLOYERS RESPONSIBILITY TO ENSURE APPROPRIATE MINIMUM WAGE RATES ARE PAID." + "\n" +
                                "PLEASE CONTACT CAPS DIRECTLY SHOULD YOU NEED ANY MODIFICATIONS. PROCEEDING WITH THE DEFAULT RATE ASSUMES THE COMMON LAW EMPLOYERS ACKNOWLEDGEMENT AND LIABILITY.";
                        htgWarningMessageList.add(minWageMessage);
                    }
                     if (CommonUtil.nullCheck(timecardHeaderDto.getIsExemptWageError()) != 0 && CommonUtil.nullCheck(timecardHeaderDto.getIsExemptWageError()) == 1) {
                        String exemptWageMessage = "THE PROVIDED RATE MAY NOT MEET REQUIREMENTS FOR EXEMPT POSITIONS (SUCH MINIMUMS DIFFER BASED ON EMPLOYER WORK LOCATION AND OTHER FACTORS). IT IS THE COMMON LAW EMPLOYERS RESPONSIBILITY TO ENSURE APPROPRIATE MINIMUM RATES ARE PAID FOR EXEMPT POSITIONS." + "\n" +
                                "PLEASE CONTACT CAPS DIRECTLY SHOULD YOU NEED ANY MODIFICATIONS. PROCEEDING WITH THE PROVIDED RATE ASSUMES THE COMMON LAW EMPLOYERS ACKNOWLEDGEMENT AND LIABILITY.";
                        htgWarningMessageList.add(exemptWageMessage);
                    }

                    timecardResponse.put("isSuccess", isSuccess ? 1 : 0);
                    timecardResponse.put("timecardHeaderId", tchId == 0 ? null : tchId);
                    timecardResponse.put("message", isSuccess ? "Timecard computed successfully." : "Timecard calculation failed.");

                    List <String> fpsWarningsList = timecardService.getFpsTimecardWarningMessages(timecardHeaderId.intValue());
                    if (fpsWarningsList != null) {
                        htgWarningMessageList.addAll(fpsWarningsList);
                    }
                    String fpsWarningsString = joinWarnings(htgWarningMessageList, "\n");
                    if(StringUtils.isNotEmpty(fpsWarningsString)){
                        timecardResponse.put("warnings", fpsWarningsString);
                    }

                    List<TimeCardMessageDto> fringeErrorList = fringeService.getTimecardMessagesList(timecardHeaderId.intValue());
                    String errors = getFringeErrorMessage(fringeErrorList);
                    if(StringUtils.isNotEmpty(errors)){
                        timecardResponse.put("errors",errors);
                    }

                    timecardResponses.add(timecardResponse);
                    payrollInput.setPayrollInputSent(mapper.writeValueAsString(timecardResponses));
                    payrollInput.setIsProcessed(1);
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
            if("You must enter a Crew Call Time on the Batch screen if there is NDB".equalsIgnoreCase(e.getMessage())){
                timecardResponse.put("message", e.getMessage());
            }else{
                timecardResponse.put("message", "Timecard calculation failed because " + (e.getMessage().toLowerCase().contains("exception") ? "of Internal Server Error" : e.getMessage()));
            }
            timecardResponses.add(timecardResponse);
            payrollInput.setIsErrored(1);
            payrollInput.setIsProcessed(0);
            payrollInput.setException(e.getMessage());
        }
        if(CommonUtil.nullCheck(payrollInput.getPayrollInputId())!=0) {
            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);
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
            PrintJobDto printJobDto = new PrintJobDto();
            File report = submitReportService.displayReport(results.get("reportName"), updateUser,null,null,null, responses, EMPTY_STRING, printJobDto, false);
            path = report.getPath();
            reportName = report.getName();
            ObjectMetadata metadata = new ObjectMetadata();
            metadata.setContentType("application/pdf"); // Set Content-Type
            metadata.addUserMetadata("fileName", reportName);
            metadata.addUserMetadata("description", "Batch Entry Audit Report");
            metadata.addUserMetadata("batchId", batchId.toString());
            ResponseEntity<Map<String, String>> s3ResponseMap = s3Service.sendtoS3(path, reportName,metadata);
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
            PrintJobDto printJobDto = new PrintJobDto();
            File report = submitReportService.displayReport(results.get("reportName"), updateUser,null,null,null, responses, EMPTY_STRING, printJobDto, false);
            path = report.getPath();
            reportName = report.getName();
            ObjectMetadata metadata = new ObjectMetadata();
            metadata.setContentType("application/pdf"); // Set Content-Type
            metadata.addUserMetadata("fileName", reportName);
            metadata.addUserMetadata("description", "Timecard Report");
            metadata.addUserMetadata("batchId",batchId.toString());
            ResponseEntity<Map<String, String>> s3ResponseMap = s3Service.sendtoS3(path, reportName, metadata);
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
            Long batchId= null;
            String timecardHeaderId;
            String source;
            Integer userId;
            Map<String, String> requestParams = new LinkedHashMap<>();

            RequestAttributes requestAttributes = RequestContextHolder.getRequestAttributes();
            HttpServletResponse responses = ((ServletRequestAttributes) requestAttributes).getResponse();

            // Serialize the params map to a JSON string
            try {
                if(params.get(tcrFileValidParams.timecardHeaderId.toString()) != null && params.get(tcrFileValidParams.timecardHeaderId.toString())!="") {
                    timecardHeaderId = params.get(tcrFileValidParams.timecardHeaderId.toString()).toString();
                }else{
                    timecardHeaderId = null;
                }
                userId = (Integer) params.get(tcrFileValidParams.userId.toString());
                source = params.get(tcrFileValidParams.source.toString()).toString();
                batchId = Long.valueOf(params.get(tcrFileValidParams.batchId.toString()).toString());
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if ( CommonUtil.nullCheck(userId) == 0
                    || "".equals(CommonUtil.nullCheck(source))) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }
            if (userService.isExternalUser(userId, null, null) == 0) {
                throw new Exception("Invalid User");
            }
            List<Integer> timecardHeaderIds = timecardService.getTimecardHeaderIdByBatchId(batchId);
            if(timecardHeaderIds==null || timecardHeaderIds.isEmpty()){
                throw new Exception(CommonUtil.invalidParams.getMessage());
            }else {
                if(timecardHeaderId==null || timecardHeaderIds.contains(Integer.valueOf(timecardHeaderId))){
                    requestParams.put("batch_key",params.get("batchId").toString());
                    requestParams.put("header_key", timecardHeaderId);
                    requestParams.put("only_flagged", "0");
                    requestParams.put("only_having_notes", "0");
                    requestParams.put("reportName", ApplicationConstants.tcReportName);
                    Map<String, String> results = timecardService.generateTcReport(requestParams);
                    PrintJobDto printJobDto = new PrintJobDto();
                    File report = submitReportService.displayReport(results.get("reportName"), userId, null,null,null,responses, EMPTY_STRING, printJobDto, false);
                    if (report != null){
                        path = report.getPath();
                        reportName = report.getName();
                        ObjectMetadata metadata = new ObjectMetadata();
                        metadata.setContentType("application/pdf"); // Set Content-Type
                        metadata.addUserMetadata("fileName", reportName);
                        metadata.addUserMetadata("description", "Timecard Report");
                        if(timecardHeaderId==null){
                            metadata.addUserMetadata("batchId",  batchId.toString());
                        }else{
                            metadata.addUserMetadata("timecardHeaderId", timecardHeaderId);
                        }
                        ResponseEntity<Map<String, String>> s3ResponseMap = s3Service.sendtoS3(path, reportName, metadata);
                        if (s3ResponseMap != null) {
                            Map<String, String> s3Response = s3ResponseMap.getBody();
                            if (s3Response != null) {
                                if ("".equals(s3Response.get("errorMessage"))) {
                                    response.put("isSuccess", 1);
                                    response.put("preSignedURL", s3Response.get("preSignedURL"));
                                    response.put("expTimeSeconds", s3Response.get("expTimeSeconds"));
                                } else {
                                    response.put("isSuccess", 0);
                                    response.put("message", INTERNAL_ERROR);
                                }
                            }
                        }
                    }else{
                        response.put("isSuccess", 0);
                        response.put("message", "Report is not available");
                    }
                }else{
                    throw new Exception(CommonUtil.invalidParams.getMessage());
                }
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


    @RequestMapping(value = "/externalController/getBatchDetailsByBatchId", method = RequestMethod.POST, headers = "Accept=application/json")
    public Map<String, Object> getBatchDetailsByBatchId(@RequestBody Map<String, Object> batchInput) throws Exception {
        GetBatchDetailsByBatchIdsParams[] validParams = GetBatchDetailsByBatchIdsParams.values();
        validateInputParams(batchInput, validParams);
        Long batchId = null;
        Map<String, Object> responseParams = new HashMap<String, Object>();
        Map<String, Object> response = new HashMap<String, Object>();

        try {
            try{
                batchId = Long.valueOf(batchInput.get(GetBatchDetailsByBatchIdsParams.batchId.toString()).toString());
            }catch (Exception e){
                throw CommonUtil.invalidParams;
            }
            if(CommonUtil.nullCheck(batchId) == 0){
                throw CommonUtil.invalidParams;
            }

            response = batchService.getBatchDetailsByBatchId(batchId);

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
            Long timecardHeaderId;
            String source;
            Integer updateUser;
            try {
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
            String responses = timecardService.getTimecardDetailsByBatchId(timecardHeaderId);

            if (responses == null || responses.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "Timecard Detail not found this combination");
                responseParams.put("timecardDetails", null);
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Timecard details retrieved successfully");
                responseParams.put("timecardDetails", responses);

                List <String> fpsWarningsList = timecardService.getFpsTimecardWarningMessages(timecardHeaderId.intValue());
                String fpsWarningsString = joinWarnings(fpsWarningsList, "\n");
                if(StringUtils.isNotEmpty(fpsWarningsString)){
                    responseParams.put("warnings", fpsWarningsString);
                }

                List<TimeCardMessageDto> fringeErrorList = fringeService.getTimecardMessagesList(timecardHeaderId.intValue());
                String errors = getFringeErrorMessage(fringeErrorList);
                if(StringUtils.isNotEmpty(errors)){
                    responseParams.put("errors",errors);
                }
            }
        } catch (Exception e) {
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "Timecard details not found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
            responseParams.put("timecardDetails", null);
        }
        return responseParams;
    }

    private String joinWarnings(List<String> errorList, String delimiter) {
        return Optional.ofNullable(errorList)
                .filter(list -> !list.isEmpty())
                .map(list -> list.stream().collect(Collectors.joining(delimiter)))
                .orElse("");
    }

    private String getFringeErrorMessage(List<TimeCardMessageDto> fringeErrorList) {
        StringBuilder fringeErrorMessage = new StringBuilder();
        for (TimeCardMessageDto fringeError : fringeErrorList) {
            if (fringeError.getProcessType().equalsIgnoreCase("FRINGE") && fringeError.getComputeMessage() != null && !fringeError.getComputeMessage().isEmpty()) {
                fringeErrorMessage.append(fringeError.getComputeMessage()).append("\n");
            }
        }
        return fringeErrorMessage.toString();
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
                ObjectMetadata metadata = new ObjectMetadata();
                metadata.setContentType("text/csv"); // Set Content-Type
                metadata.addUserMetadata("fileName", reportName);
                metadata.addUserMetadata("description", "Point Zero Report");
                metadata.addUserMetadata("batchId", batchId.toString());
                ResponseEntity<Map<String, String>> s3ResponseMap = s3Service.sendtoS3(path, reportName, metadata);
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
            }else {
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
        if (!CapsPayOneSource.equalsIgnoreCase(source)) {
            if ((Integer) deleteBatchResponse.get("isSuccess") == 1) {
                BatchEventDto batchEventDto = new BatchEventDto(batchId);
                batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.DELETE);
            }
        }
        return deleteBatchResponse;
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
        String sanitizedResponse = StringEscapeUtils.escapeHtml4(returnMessage);
        return ResponseEntity.ok(sanitizedResponse);
    }

	@RequestMapping(value = "/externalController/getBatchStatus", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody String getBatchStatus(@RequestBody Long batchId) throws Exception {
        logger.info("getBatchStatus started for the batch : " + batchId);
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
            projectLocationService.addAllLocationAsProjectLocation(projectId, updateUser, source);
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
            Integer totalCount = (Integer) resultLocations.get(0).get("totalCount");
            for (Map<String, Object> location : resultLocations) {
                if(location.containsKey("totalCount")) {
                    location.remove("totalCount");
                }
            }
            locationResponse.put("isSuccess", 1);
            locationResponse.put("Locations", resultLocations);
            locationResponse.put("totalCount",totalCount);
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
            Integer totalCount = (Integer) resultUnions.get(0).get("totalCount");
            for (Map<String, Object> union : resultUnions) {
                if(union.containsKey("totalCount")) {
                    union.remove("totalCount");
                }
            }
            unionResponse.put("isSuccess", 1);
            unionResponse.put("Unions", resultUnions);
            unionResponse.put("totalCount", totalCount);
            unionResponse.put("message", "Union list retrieved successfully ");
        } catch (Exception e) {
            unionResponse.put("isSuccess", 0);
            unionResponse.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return unionResponse;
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

    public void organizeDataForAutomationQueue (Long payrollInputId, String packageTrackingId, Long batchId, String updateUser) throws Exception {
        List<ExternalRequestDto> validSsnRecords = new ArrayList<>();
        List<ExternalRequestDto> invalidSsnRecords = new ArrayList<>();
        List<ExternalRequestDto> payrollInputInfo = new ArrayList<>();
        try {
            payrollInputInfo = employeeOnboardingService.getPayrollInputInformationByTrackingId(batchId, packageTrackingId);
            if (payrollInputInfo != null && !payrollInputInfo.isEmpty()) {
                // Separate valid SSN records and invalid SSN records
                for (ExternalRequestDto dto : payrollInputInfo) {
                    String ssn = dto.getSsn();
                    if (!CommonUtil.nullCheck(ssn).isEmpty()) {
                        validSsnRecords.add(dto);  // Valid SSN
                    } else {
                        invalidSsnRecords.add(dto);  // Invalid or empty SSN
                    }
                }
                if (validSsnRecords != null && !validSsnRecords.isEmpty()) {
                    // Group valid SSN records by the last 4 digits of SSN
                    Map<String, List<ExternalRequestDto>> ssnGroupMap = validSsnRecords.stream()
                            .collect(Collectors.groupingBy(dto -> {
                                String ssn = dto.getSsn();
                                int length = ssn.length();
                                return length >= 4 ? ssn.substring(length - 4) : ssn;
                            }));
                    // Loop through grouped SSN records and process
                    for ( Map.Entry<String, List<ExternalRequestDto>> entry : ssnGroupMap.entrySet() ) {
                        String last4SSN = entry.getKey();
                        List<ExternalRequestDto> ssnGroup = entry.getValue();
                        for (ExternalRequestDto dto:ssnGroup) {
                            dto.setUpdatePayrollInputId(payrollInputId);
                            dto.setUpdateUser(Integer.valueOf(updateUser));
                            dto.setBatchId(batchId);
                        }
                        // Create payload for valid SSN data
                        String payloadString = CommonUtil.convertObjectToStr(ssnGroup);
                        boolean queueStatus = gtnProducer.sendToQueue(
                                payloadString,
                                ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST,
                                Priority.HIGH, null, null);
                        if (!queueStatus) {
                            commonDao.saveAPILog("sendToQUEUEForAutomation", "Valid SSN","Failed to send data to the queue for SSN : " + last4SSN, updateUser);
                        }
                    }
                }
                if (invalidSsnRecords != null && !invalidSsnRecords.isEmpty()) {
                    for (ExternalRequestDto dto:invalidSsnRecords) {
                        dto.setUpdatePayrollInputId(payrollInputId);
                        dto.setUpdateUser(Integer.valueOf(updateUser));
                        dto.setBatchId(batchId);
                    }
                    // Create payload for Invalid SSN data
                    String payloadString = CommonUtil.convertObjectToStr(invalidSsnRecords);
                    boolean queueStatus = gtnProducer.sendToQueue(
                            payloadString,
                            ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST,
                            Priority.HIGH, null, null);
                    if (!queueStatus) {
                        commonDao.saveAPILog("sendToQUEUEForAutomation", "InValid SSN","Failed to send data to the queue", updateUser);
                    }
                }
            } else {
                commonDao.saveAPILog("sendToQUEUEForAutomation", "InValid SSN","No valid SSN records found for the given batchId and packageTrackingId", updateUser);
            }
        } catch (Exception e) {
            throw new Exception("An error occurred while processing payroll data");
        }
    }

    @RequestMapping(value = "/externalController/clientCoordinatorOnBoardToStudio", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    Map<String, Object> saveOrUpdateClientCoordinator(@RequestBody List<Map<String, Object>> request) throws Exception {
        ObjectMapper mapper = new ObjectMapper();
        Boolean isDataMigration = false;
        PayrollInput payrollInput = new PayrollInput();
        Map<String, Object> response = new HashMap<>();
        List<Map<String, Object>> responseList = new LinkedList<>();
        Integer clientId = null;
        String source = null;
        Integer updateUser = null;

        try{
            isDataMigration = request.stream().anyMatch(e -> (Boolean) e.get("isDataMigration"));
            updateUser = request.stream()
                    .map(map -> (Integer) map.get(ClientCoordinatorOnBoardToStudioParams.updateUser.toString()))
                    .findFirst()
                    .orElse(null);


            source = request.stream()
                    .map(map -> map.get(ClientCoordinatorOnBoardToStudioParams.source.toString())
                    .toString())
                    .findFirst()
                    .orElse(null);


            if(!isDataMigration){
                payrollInput.setPayrollInput(mapper.writeValueAsString(request));
                payrollInput.setPayrollInputSource(source);
                payrollInput.setPayrollInputType("clientCoordOnBoard");
                payrollInput.setIsErrored(0);
                payrollInput.setIsProcessed(0);
                payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);
            }

            if ("".equals(CommonUtil.nullCheck(source))  || CommonUtil.nullCheck(updateUser) == 0) {
                throw new Exception("Invalid request parameters");
            }
            if (userService.isExternalUser(updateUser, null, null) == 0) {
                if(!TTCO_USER.equalsIgnoreCase(userService.getUserNameByUserId(updateUser))) {
                    throw new Exception("Invalid User");
                }
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }
            String clientIds = request.stream()
                    .map(map -> String.valueOf(map.get("clientId")))
                    .collect(Collectors.joining(","));

            List<Map<String, Object>> coordDetails = clientCoordinatorDao.getClientCoordDetails(clientIds);
            try{
                for(Map<String, Object> coordDetail : coordDetails) {
                    Map<String, Object> coordResponse = new LinkedHashMap<>();
                    ClientCoordinatorDto clientCoordinatorDto = new ClientCoordinatorDto();
                    clientCoordinatorDto.setClientName(coordDetail.get("clientName").toString());
                    clientCoordinatorDto.setClientId((Integer) coordDetail.get("clientId"));
                    clientCoordinatorDto.setSecurityUserId((Integer) coordDetail.get("securityUserId"));
                    clientCoordinatorDto.setUpdateUser(updateUser);
                    clientCoordinatorDto.setDeleted(0);
                    clientCoordinatorDto.setIsAddCoordToStudioPlus(1);

                    clientCoordinatorDto = clientCoordinatorController.saveOrUpdateClientCoordinator(clientCoordinatorDto);

                    coordResponse.put("clientId", clientCoordinatorDto.getClientId());
                    responseList.add(coordResponse);
                }
            } catch(Exception ex){
                throw ex;
            }
            response.put("isSuccess",1);
            response.put("message","Client Coordinator Added Successfully");
            response.put("coordinatorList",responseList);

            if(!isDataMigration){
                payrollInput.setPayrollInputSent(mapper.writeValueAsString(response));
                payrollInput.setIsProcessed(1);
                payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);
            }

        }catch(Exception e){
            response.put("isSuccess",0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error": e.getMessage());
            if(!isDataMigration){
                payrollInput.setPayrollInputSent(mapper.writeValueAsString(response));
                payrollInput.setException(e.getMessage());
                payrollInput.setIsErrored(1);
                payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, updateUser);
            }
        }
        return response;
	}

    @RequestMapping(value = "/externalController/getHotBudgetExportReport", method = RequestMethod.POST, headers = "Accept=application/json")
    @ResponseBody
    public Map<String, Object> getHotBudgetExportReport(@RequestBody Map<String, Object> params) throws Exception {
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            // Validate input parameters
            HotBudgetExportParams[] validParams = HotBudgetExportParams.values();
            validateInputParams(params, validParams);

            String reportName = "";
            String batchId;
            String invoiceNumber;
            String invoiceGroupId;
            String reportFormat = (String) params.get("reportFormat");
            String source;
            String userId;
            try {
                userId = params.get(HotBudgetExportParams.userId.toString()).toString();
                source = params.get(HotBudgetExportParams.source.toString()).toString();
                if(params.get(HotBudgetExportParams.batchId.toString()) != null) {
                    batchId = params.get(HotBudgetExportParams.batchId.toString()).toString();
                }else{
                    batchId = null;
                }
                if(params.get(HotBudgetExportParams.invoiceNumber.toString()) != null) {
                    invoiceNumber = params.get(HotBudgetExportParams.invoiceNumber.toString()).toString();
                }else{
                    invoiceNumber = null;
                }
                if(params.get(HotBudgetExportParams.invoiceGroupId.toString()) != null) {
                    invoiceGroupId = params.get(HotBudgetExportParams.invoiceGroupId.toString()).toString();
                }else{
                    invoiceGroupId = null;
                }

            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if ("".equals(CommonUtil.nullCheck(userId))
                    || "".equals(CommonUtil.nullCheck(source))) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }
            if (userService.isExternalUser(Integer.valueOf(userId), null, null) == 0) {
                throw new Exception("Invalid User");
            }

            if ("".equalsIgnoreCase(CommonUtil.nullCheck(batchId)) && "".equalsIgnoreCase(CommonUtil.nullCheck(invoiceGroupId))
                    && "".equalsIgnoreCase(CommonUtil.nullCheck(invoiceNumber))) {
                throw CommonUtil.invalidParams;
            }

            RequestAttributes requestAttributes = RequestContextHolder.getRequestAttributes();
            HttpServletResponse responses = ((ServletRequestAttributes) requestAttributes).getResponse();

            LinkedHashMap<String, String> parameterMap = new LinkedHashMap<>();
            parameterMap.put("p_Batch", batchId);
            parameterMap.put("pInvoice", invoiceNumber);
            parameterMap.put("pInvoice_Group", invoiceGroupId);
            parameterMap.put("pRptFmt", reportFormat);
            parameterMap.put("pUserId", userId);
            parameterMap.put("reportId", String.valueOf(1139));
            parameterMap.put("exportDirectory" , "/var/export_dir");
            parameterMap.put("isAutomated", "true");
            Map<String, String> result = submitReportService.buildReport(parameterMap);
            if (result !=null) {
                reportName = result.get("reportName");
                String fileName = reportName;
                String filePath = environment.getProperty("FILESERVER_TMPPATH")+fileName;
                ObjectMetadata metadata = new ObjectMetadata();
                metadata.setContentType("text/csv"); // Set Content-Type
                metadata.addUserMetadata("fileName", reportName);
                metadata.addUserMetadata("description", "Hot Budget Export Report");
                ResponseEntity<Map<String, String>> s3ResponseMap = s3Service.sendtoS3(filePath, fileName, metadata);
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
                response.put("message", "No data available");
            }

        } catch (Exception e) {
            response.put("isSuccess", 0);
            response.put("Message", e.getMessage() == null ? "Reference Id not found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

	@RequestMapping(value = "/externalController/getContractUnionListByContractId", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getContractUnionListByContractId(@RequestBody Map<String, Object> contractUnionParams) throws Exception {
        Map<String, Object> contractUnionResponse = new LinkedHashMap<String, Object>();
        List<ContractUnionComboDto> contractUnionList = new ArrayList<>();
        List<Map<String, Object>> response = new LinkedList<>();
        GetContractUnionListByContractId[] valEnums = GetContractUnionListByContractId.values();
        String source = null;
        Integer contractId = null;
        Integer userId = null;

        try {
            validateInputParams(contractUnionParams, valEnums);

            try {
                source = contractUnionParams.get(GetContractUnionListByContractId.source.toString()).toString();
                contractId = ((Integer) contractUnionParams.get(GetContractUnionListByContractId.contractId.toString()));
                userId = ((Integer) contractUnionParams.get(GetContractUnionListByContractId.userId.toString()));
            } catch (Exception e) {
                throw new Exception("Invalid request parameters");
            }
            if ("".equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(contractId) == 0 || CommonUtil.nullCheck(userId) == 0) {
                throw new Exception("Invalid request parameters");
            }

            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid source");
            }

            if (userService.isExternalUser(userId, null, null) == 1) {
                throw new Exception("Invalid user");
            }

            contractUnionList = contractUnionService.getContractUnionComboListByContractId(contractId);

            if (contractUnionList != null && contractUnionList.size() > 0) {
                contractUnionList.stream().forEach(
                        contractunion -> {
                            Map<String, Object> unionMap = new LinkedHashMap<String, Object>();
                            unionMap.put("contractUnionId", contractunion.getContractUnionId());
                            unionMap.put("unionId", contractunion.getUnionId());
                            unionMap.put("description", contractunion.getDescription());
                            unionMap.put("unionLocalId", contractunion.getUnionLocalId());
                            response.add(unionMap);
                        }
                );
                contractUnionResponse.put("isSuccess", 1);
                contractUnionResponse.put("contractUnions", response);
                contractUnionResponse.put("message", "Contract union list retrieved successfully ");
            } else {
                throw new Exception("No Contract union found for this combination");
            }
        } catch (Exception e) {
            contractUnionResponse.put("isSuccess", 0);
            contractUnionResponse.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return contractUnionResponse;
    }

    @RequestMapping(value = "/externalController/getContractUnionScheduleListByContractUnionId", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getContractUnionScheduleListByContractUnionId(@RequestBody Map<String, Object> contractUnionScheduleParams) throws Exception {
        Map<String, Object> contractUnionScheduleResponse = new LinkedHashMap<String, Object>();
        List<ContractUnionScheduleDto> contractUnionScheduleList = new ArrayList<ContractUnionScheduleDto>();
        List<Map<String, Object>> response = new LinkedList<>();
        GetContractUnionScheduleListByContractUnion[] valEnums = GetContractUnionScheduleListByContractUnion.values();
        String source = null;
        Integer contractUnionId = null;
        Integer userId = null;

        try {
            validateInputParams(contractUnionScheduleParams, valEnums);

            try {
                source = contractUnionScheduleParams.get(GetContractUnionScheduleListByContractUnion.source.toString()).toString();
                contractUnionId = ((Integer) contractUnionScheduleParams.get(GetContractUnionScheduleListByContractUnion.contractUnionId.toString()));
                userId = ((Integer) contractUnionScheduleParams.get(GetContractUnionScheduleListByContractUnion.userId.toString()));
            } catch (Exception e) {
                throw new Exception("Invalid request parameters");
            }
            if ("".equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(contractUnionId) == 0 || CommonUtil.nullCheck(userId) == 0) {
                throw new Exception("Invalid request parameters");
            }

            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid source");
            }

            if (userService.isExternalUser(userId, null, null) == 1) {
                throw new Exception("Invalid user");
            }

            contractUnionScheduleList = contractUnionScheduleService.getContractUnionScheduleList(contractUnionId);

            if (contractUnionScheduleList != null && contractUnionScheduleList.size() > 0) {
                contractUnionScheduleList.stream().forEach(
                        contractunionSchedule -> {
                            Map<String, Object> scheduleMap = new LinkedHashMap<String, Object>();
                            scheduleMap.put("scheduleId", contractunionSchedule.getContractUnionScheduleId());
                            scheduleMap.put("scheduleCode", contractunionSchedule.getScheduleCode());
                            scheduleMap.put("description", contractunionSchedule.getDescription());
                            response.add(scheduleMap);
                        }
                );
                contractUnionScheduleResponse.put("isSuccess", 1);
                contractUnionScheduleResponse.put("schedules", response);
                contractUnionScheduleResponse.put("message", "Contract union schedule list retrieved successfully ");
            } else {
                throw new Exception("No Contract union schedule found for this combination");
            }
        } catch (Exception e) {
            contractUnionScheduleResponse.put("isSuccess", 0);
            contractUnionScheduleResponse.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return contractUnionScheduleResponse;
    }


    @RequestMapping(value = "/externalController/getContractUnionScheduleOccupationListByScheduleId", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getContractUnionScheduleOccupationListByScheduleId(@RequestBody Map<String, Object> contractUnionScheduleOccupationParams) throws Exception {
        Map<String, Object> contractUnionScheduleOccupationResponse = new LinkedHashMap<String, Object>();
        List<ContractUnionScheduleOccupationComboDto> contractUnionScheduleOccupationList = new ArrayList<>();
        List<Map<String, Object>> response = new LinkedList<>();
        GetContractUnionScheduleOccupationListByScheduleId[] valEnums = GetContractUnionScheduleOccupationListByScheduleId.values();
        String source = null;
        Integer scheduleId = null;
        String occupationCode = null;
        Integer userId = null;

        try {
            validateInputParams(contractUnionScheduleOccupationParams, valEnums);

            try {
                if(contractUnionScheduleOccupationParams.get(GetContractUnionScheduleOccupationListByScheduleId.occupationCode.toString()) != null){
                    occupationCode = contractUnionScheduleOccupationParams.get(GetContractUnionScheduleOccupationListByScheduleId.occupationCode.toString()).toString();
                    occupationCode = escapeHtml(occupationCode);
                }
                source = contractUnionScheduleOccupationParams.get(GetContractUnionScheduleOccupationListByScheduleId.source.toString()).toString();
                scheduleId = ((Integer) contractUnionScheduleOccupationParams.get(GetContractUnionScheduleOccupationListByScheduleId.scheduleId.toString()));
                userId = ((Integer) contractUnionScheduleOccupationParams.get(GetContractUnionScheduleOccupationListByScheduleId.userId.toString()));
            } catch (Exception e) {
                throw new Exception("Invalid request parameters");
            }
            if ("".equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(scheduleId) == 0 || CommonUtil.nullCheck(userId) == 0) {
                throw new Exception("Invalid request parameters");
            }

            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid source");
            }

            if (userService.isExternalUser(userId, null, null) == 1) {
                throw new Exception("Invalid user");
            }

            contractUnionScheduleOccupationList = contractUnionScheduleOccupationService.getContractUnionScheduleOccupationListByScheduleId(scheduleId, occupationCode);

            if (contractUnionScheduleOccupationList != null && contractUnionScheduleOccupationList.size() > 0) {
                contractUnionScheduleOccupationList.stream().forEach(
                        contractunionScheduleOccupation -> {
                            Map<String, Object> occupationMap = new LinkedHashMap<String, Object>();
                            occupationMap.put("contractUnionScheduleOccupationId", contractunionScheduleOccupation.getContractUnionScheduleOccupationId());
                            occupationMap.put("occupationCode", contractunionScheduleOccupation.getOccupationCode());
                            occupationMap.put("description", contractunionScheduleOccupation.getDescription());
                            response.add(occupationMap);
                        }
                );
                contractUnionScheduleOccupationResponse.put("isSuccess", 1);
                contractUnionScheduleOccupationResponse.put("occupations", response);
                contractUnionScheduleOccupationResponse.put("message", "Contract union schedule occupation list retrieved successfully ");
            } else {
                throw new Exception("No Contract union schedule occupation found for this combination");
            }
        } catch (Exception e) {
            contractUnionScheduleOccupationResponse.put("isSuccess", 0);
            contractUnionScheduleOccupationResponse.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return contractUnionScheduleOccupationResponse;
    }

    @PostMapping(value = "/externalController/getClientDetails", headers = "Accept=application/json")
    public Map<String, Object> getAllClients(@RequestBody Map<String, Object> requestParams) {
        logger.info("getAllClients started" + requestParams);
        Map<String, Object> responseParams = new LinkedHashMap<>();
        try {
            //validate the input params
            ClientParams[] validParams = ClientParams.values();
            validateInputParams(requestParams, validParams);
            String source = null,searchString = null;
            Integer updateUser = null,eorId = null,clientId = null,parentClientId = null;
            try {
                eorId = Integer.valueOf(requestParams.get(ClientParams.eorId.toString()).toString());
                clientId = CommonUtil.handleNull(requestParams.get(ClientParams.clientId.toString()),Integer.class);
                parentClientId = CommonUtil.handleNull(requestParams.get(ClientParams.parentClientId.toString()),Integer.class);
                searchString = CommonUtil.handleNull(requestParams.get(ClientParams.searchString.toString()),String.class);
                source = requestParams.get(ClientParams.source.toString()).toString();
                updateUser = Integer.valueOf(requestParams.get(ClientParams.userId.toString()).toString());
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(eorId)==0 || CommonUtil.nullCheck(updateUser) == 0 || CommonUtil.nullCheck(source).isEmpty()){
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            if (userService.isExternalUser(updateUser, null, null) == 1) {
                throw new Exception("Invalid User");
            }
            //get Client details
            List<Map<String, Object>> responseList = clientService.getAllClients(eorId,clientId,parentClientId,searchString);
            if (responseList == null || responseList.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "No Clients found");
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Clients retrieved successfully");
                responseParams.put("clientList", responseList);
            }
        } catch (Exception e) {
            commonDao.saveAPILog("getAllClients", "Exception", ExceptionUtils.getStackTrace(e), null);
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "No Clients found" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return responseParams;
    }

    @RequestMapping(value = "/externalController/getContractListByProjectId", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getContractListByProjectId(@RequestBody Map<String, Object> contractParams) throws Exception {
        Map<String, Object> contractResponse = new LinkedHashMap<String, Object>();
        List<ContractComboDto> contractList = new ArrayList<>();
        List<Map<String, Object>> response = new LinkedList<>();
        GetContractByProjectId[] valEnums = GetContractByProjectId.values();

        Map<String, Object> clientDetails = new HashMap<String, Object>();
        Integer clientId = null;
        String contractType = null;
        String source = null;
        Integer projectId = null;
        Integer userId = null;

        try {
            validateInputParams(contractParams, valEnums);

            try {
                source = contractParams.get(GetContractByProjectId.source.toString()).toString();
                projectId = ((Integer) contractParams.get(GetContractByProjectId.projectId.toString()));
                userId = ((Integer) contractParams.get(GetContractByProjectId.userId.toString()));
            } catch (Exception e) {
                throw new Exception("Invalid request parameters");
            }
            if ("".equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(projectId) == 0 || CommonUtil.nullCheck(userId) == 0) {
                throw new Exception("Invalid request parameters");
            }

            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid source");
            }

            if (userService.isExternalUser(userId, null, null) == 1) {
                throw new Exception("Invalid user");
            }

            clientDetails = projectDao.getClientDetailsByProjectId(projectId);
            if (clientDetails != null && clientDetails.size() > 0) {
                clientId = (Integer) clientDetails.get("clientId");
            }

            contractType = projectDao.getContractTypeByProjectId(projectId);

            contractList = contractService.getContractComboListForHourcard(clientId, contractType, projectId);
            if (contractList != null && contractList.size() > 0) {
                contractList.stream().forEach(
                        contract -> {
                            Map<String, Object> contractMap = new LinkedHashMap<String, Object>();
                            contractMap.put("contractId", contract.getContractId());
                            contractMap.put("contractName", contract.getContractName());
                            contractMap.put("description", contract.getDescription());
                            response.add(contractMap);
                        }
                );
                contractResponse.put("isSuccess", 1);
                contractResponse.put("contracts", response);
                contractResponse.put("message", "Contract list retrieved successfully ");
            } else {
                throw new Exception("No Contract found for this combination");
            }
        } catch (Exception e) {
            contractResponse.put("isSuccess", 0);
            contractResponse.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return contractResponse;
    }


    @PostMapping(value = "/externalController/getProjectDetails", headers = "Accept=application/json")
    public Map<String, Object> getAllProjects(@RequestBody Map<String, Object> requestParams) {
        logger.info("getAllProjects started" + requestParams);
        Map<String, Object> responseParams = new LinkedHashMap<>();
        try {
            //validate the input params
            ProjectParams[] validParams = ProjectParams.values();
            validateInputParams(requestParams, validParams);
            String source = null,producerNumber= null,prodCoNumber = null;
            Integer updateUser = null,clientId = null;
            try {
                clientId = requestParams.get(ProjectParams.clientId.toString())==null?null:Integer.valueOf(requestParams.get(ProjectParams.clientId.toString()).toString());
                prodCoNumber =requestParams.get(ProjectParams.prodCoNumber.toString())==null?null: requestParams.get(ProjectParams.prodCoNumber.toString()).toString();
                producerNumber =requestParams.get(ProjectParams.producerNumber.toString())==null?null: requestParams.get(ProjectParams.producerNumber.toString()).toString();
                source = requestParams.get(ParamsEnum.PaymentTypeParams.source.toString()).toString();
                updateUser = Integer.valueOf(requestParams.get(ParamsEnum.PaymentTypeParams.userId.toString()).toString());
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if ((CommonUtil.nullCheck(clientId) == 0 && (prodCoNumber==null || prodCoNumber.isEmpty()) && (producerNumber==null || producerNumber.isEmpty())) || CommonUtil.nullCheck(updateUser) == 0 || (source == null || source.isEmpty())) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            if (userService.isExternalUser(updateUser, null, null) == 1) {
                throw new Exception("Invalid User");
            }
            //get All payment types
            List<Map<String, Object>> responseList = projectService.getAllProjects(clientId,producerNumber,prodCoNumber);
            if (responseList == null || responseList.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "No Project found");
                responseParams.put("projectList", null);
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Project retrieved successfully");
                responseParams.put("projectList", responseList);
            }
        } catch (Exception e) {
            commonDao.saveAPILog("getAllProjects", "Exception", ExceptionUtils.getStackTrace(e), requestParams.get("userId") + "");
            Map<String, Object> response = new HashMap<>();
            response.put("isSuccess", 0);
            response.put("message", e.getMessage() == null ? "No Project found" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
            responseParams.put("projectList", null);
            return response;
        }
        return responseParams;
    }



    @RequestMapping(value = "/externalController/v2/getSearchEmployeeDetailsByParams", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    Map<String, Object> getSearchEmployeeDetailsByParams2(@RequestBody SearchEmployeeDetailsDto searchEmployeeDetailsDto) throws Exception {
        logger.info("External controller->getSearchEmployeeDetailsByParams2");
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<EorEmployeeDetailedDataDto> results =
                    Optional.ofNullable(getSearchEmployeeDetailsByParams(searchEmployeeDetailsDto))
                            .orElse(Collections.emptyList());

            if (results.isEmpty()) {
                response.put("isSuccess", 0);
                response.put("message", "No Eor Employee Data found for this combination");
                return response;
            }

            // Short-circuits as soon as a second distinct id is seen
            boolean multipleEmployeeIds =
                    results.stream()
                            .map(EorEmployeeDetailedDataDto::getEorEmployeeId)
                            .distinct()
                            .limit(2)
                            .count() > 1;

            if (multipleEmployeeIds) {
                response.put("isSuccess", 0);
                response.put("message", "Multiple Eor Employee Data found for this combination");
            }else{
                // Exactly one logical employee (even if multiple identical records)
                response.put("isSuccess", 1);
                response.put("message", "Eor Employee Data retrieved successfully");
                response.put("eorEmployeeData", results.get(0));
            }
        } catch (Exception e) {
            commonDao.saveAPILog("getSearchEmployeeDetailsByParams2", "Exception", ExceptionUtils.getStackTrace(e), null);
            response.put("isSuccess", 0);
            response.put("message", e.getMessage()==null? "No Eor Employee Data found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage() );
        }
        return response;
    }

    @RequestMapping(value = "/externalController/v2/getW4StateParamsList", method = RequestMethod.GET, headers = "Accept=application/json")
    @ResponseBody
    public Map<String, Object> getW4StateParamsList2(String state, String effectiveDate, Integer eorEmployeeId, Integer userId) throws Exception {
        logger.info("ExternalController -> getW4StateParamsList2"+userId+""+eorEmployeeId);
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<FMSW4StateParamDto> w4StateParamsList=getW4StateParamsList(state, effectiveDate, eorEmployeeId, userId);
            if(w4StateParamsList != null && w4StateParamsList.size() > 0) {
                response.put("isSuccess", 1);
                response.put("message", "W4 State Params retrieved successfully");
                response.put("w4StateParamsList", w4StateParamsList);
            } else {
                response.put("isSuccess", 0);
                response.put("message", "No W4 State Params found for this combination");
            }
        } catch (Exception e) {
            commonDao.saveAPILog("getW4StateParamsList2", "Exception", ExceptionUtils.getStackTrace(e), userId + "");
            response.put("isSuccess", 0);
            response.put("message", e.getMessage()==null? "No W4 State Params found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }


    @RequestMapping(value = "/externalController/v2/saveOrUpdateEorEmployeeData", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    Map<String, Object> saveOrUpdateEorEmployeeData2(@RequestBody EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
          logger.info("External Controller -> saveOrUpdateEorEmployeeData2"+eorEmployeeDataDto.getUserId()+""+eorEmployeeDataDto.getEorEmployeeId());
          Map<String, Object> response = new LinkedHashMap<>();
        try{
            EorEmployeeDataDto employeeDto= saveOrUpdateEorEmployeeData(eorEmployeeDataDto);
            if(employeeDto != null && "success".equalsIgnoreCase(employeeDto.getMessage())) {
                response.put("isSuccess", 1);
                response.put("message", "Eor Employee Data saved successfully");
                response.put("eorEmployeeData", employeeDto);
            } else {
                response.put("isSuccess", 0);
                response.put("message", "Unable to save Eor Employee Data");
            }
        }catch (Exception e) {
            commonDao.saveAPILog("saveOrUpdateEorEmployeeData2", "Exception", ExceptionUtils.getStackTrace(e), eorEmployeeDataDto.getUserId() + "");
            response.put("isSuccess", 0);
            response.put("message", e.getMessage()==null? "Unable to save Eor Employee Data" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/externalController/v2/updateEmployeeDataByForm", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    Map<String,Object> updateEmployeeDataByForm2(@RequestBody EmployeeFormDataDto employeeFormDataDto) throws Exception {
        logger.info("External Controller -> updateEmployeeDataByForm");
        EorEmployeeMappingDataDto employeeMappingDto = null;
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            employeeMappingDto = updateEmployeeDataByForm(employeeFormDataDto);
            if (employeeMappingDto != null && (employeeMappingDto.getExceptionMessage()==null || (employeeMappingDto.getExceptionMessage() != null && employeeMappingDto.getExceptionMessage().isEmpty()))) {
                response.put("isSuccess", 1);
                response.put("message", "Employee Data updated successfully");
                response.put("employeeData", employeeMappingDto);
            } else {
                response.put("isSuccess", 0);
                response.put("message", employeeMappingDto.getExceptionMessage());
            }
        } catch (Exception e) {
            commonDao.saveAPILog("updateEmployeeDataByForm", "Exception", ExceptionUtils.getStackTrace(e), null);
            response.put("isSuccess", 0);
            response.put("message", e.getMessage() == null ? employeeMappingDto.getExceptionMessage(): e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/externalController/v2/saveOrUpdateEorEmployeeW4State", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String,Object> saveOrUpdateEorEmployeeW4State2(@RequestBody List<EorEmployeeW4StateParamDto> eorEmployeeW4StateList) throws Exception {
        logger.info("External Controller -> saveOrUpdateEorEmployeeW4State2");
        Map<String, Object> response = new LinkedHashMap<>();
        try {
            List<EorEmployeeW4StateParamDto> employeeW4StateList = saveOrUpdateEorEmployeeW4State(eorEmployeeW4StateList);
            if (employeeW4StateList != null && employeeW4StateList.size() > 0 && employeeW4StateList.stream().allMatch(data->data.getEorEmployeeW4StateId()!=null)) {
                response.put("isSuccess", 1);
                response.put("message", "Eor Employee W4 State Params saved successfully");
                response.put("eorEmployeeW4StateList", employeeW4StateList);
            } else {
                response.put("isSuccess", 0);
                response.put("message", "Unable to save Eor Employee W4 State Params");
            }
        } catch (Exception e) {
            commonDao.saveAPILog("saveOrUpdateEorEmployeeW4State", "Exception", ExceptionUtils.getStackTrace(e), eorEmployeeW4StateList.get(0).getUserId() + "");
            response.put("isSuccess", 0);
            response.put("message", e.getMessage() == null ? "Unable to save Eor Employee W4 State Params" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/externalController/v2/saveOrUpdateEorEmployeeDD", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String,Object> saveOrUpdateEorEmployeeDD2(@RequestBody List<EorEmployeeDirectDepositDto> eorEmployeeDirectDepositDto) throws Exception {
        logger.info("External Controller -> saveOrUpdateEorEmployeeDD2");
        Map<String, Object> response = new LinkedHashMap<>();
        String errorMessage = null;
        try {
             errorMessage = saveOrUpdateEorEmployeeDD(eorEmployeeDirectDepositDto);
            if (errorMessage != null && !errorMessage.isEmpty() && "Direct Deposit information updated successfully".equalsIgnoreCase(errorMessage)) {
                response.put("isSuccess", 1);
                response.put("message", errorMessage);
            } else {
                response.put("isSuccess", 0);
                response.put("message", errorMessage);
            }
        } catch (Exception e) {
            commonDao.saveAPILog("saveOrUpdateEorEmployeeDD", "Exception", ExceptionUtils.getStackTrace(e), eorEmployeeDirectDepositDto.get(0).getUserId() + "");
            response.put("isSuccess", 0);
            response.put("message", e.getMessage() == null ? "Unable to save Direct Deposit information" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }

    @RequestMapping(value = "/externalController/v2/getEorIdByClientId", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getEorIdByClientId2(@RequestBody Map<String, Object> eorParams) throws Exception {
        Map<String, Object> eorResponse = new LinkedHashMap<String, Object>();
        GetEorIdByClientId[] valEnums = GetEorIdByClientId.values();

        Integer clientId = null;
        String source = null;
        Integer userId = null;
        Integer eorId = null;

        try {
            validateInputParams(eorParams, valEnums);

            try {
                source = eorParams.get(GetEorIdByClientId.source.toString()).toString();
                clientId = ((Integer) eorParams.get(GetEorIdByClientId.clientId.toString()));
                userId = ((Integer) eorParams.get(GetEorIdByClientId.userId.toString()));
            } catch (Exception e) {
                throw new Exception("Invalid request parameters");
            }
            if ("".equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(clientId) == 0 || CommonUtil.nullCheck(userId) == 0) {
                throw new Exception("Invalid request parameters");
            }

            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid source");
            }

            if (userService.isExternalUser(userId, null, null) == 1) {
                throw new Exception("Invalid user");
            }

            eorId = clientService.getEorIdByClientId(clientId);

            if( CommonUtil.nullCheck(eorId) != 0){
                eorResponse.put("isSuccess", 1);
                eorResponse.put("eorId", eorId);
                eorResponse.put("message", "Eor id retrieved successfully ");
            } else {
                throw new Exception("No EOR found for this client");
            }
        } catch (Exception e) {
            eorResponse.put("isSuccess", 0);
            eorResponse.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return eorResponse;
      }

    @PostMapping(value = "/externalController/getUserDetails", headers = "Accept=application/json")
    public Map<String, Object> getUserDetails(@RequestBody Map<String, Object> requestParams) {
        logger.info("getUserDetails started" + requestParams);
        Map<String, Object> responseParams = new LinkedHashMap<>();
        try {
            //validate the input params
            UserParams[] validParams = UserParams.values();
            validateInputParams(requestParams, validParams);
            String source = null,email=null;
            Integer updateUser = null,clientId = null;
            try {
                clientId = requestParams.get(UserParams.clientId.toString())!=null?Integer.valueOf(requestParams.get(UserParams.clientId.toString()).toString()):null;
                email = requestParams.get(UserParams.email.toString()).toString();
                source = requestParams.get(UserParams.source.toString()).toString();
                updateUser = Integer.valueOf(requestParams.get(UserParams.userId.toString()).toString());
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(email).isEmpty() || CommonUtil.nullCheck(updateUser) == 0 || CommonUtil.nullCheck(source).isEmpty()) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            if (userService.isExternalUser(updateUser, null, null) == 1) {
                throw new Exception("Invalid User");
            }
            //get All users
            List<Map<String, Object>> responseList = userService.getUserDetails(clientId,email);
            if (responseList == null || responseList.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "No Users found");
                responseParams.put("usersList", null);
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Users retrieved successfully");
                responseParams.put("usersList", responseList);
            }
        } catch (Exception e) {
            commonDao.saveAPILog("getUserDetails", "Exception", ExceptionUtils.getStackTrace(e), requestParams.get("userId") + "");
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "No Users found" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
            responseParams.put("usersList", null);
        }
        return responseParams;
    }

    @PostMapping(value = "/externalController/getDeductionsTypes", headers = "Accept=application/json")
    public Map<String, Object> getDeductionsTypes(@RequestBody Map<String,Object> requestParams) {
        Map<String, Object> responseParams = new LinkedHashMap<>();
        try {
            //validate the input params
            DeductionParams[] validParams = DeductionParams.values();
            validateInputParams(requestParams, validParams);
            String source = null,deduction=null,calcBy=null;
            Integer updateUser = null;
            try {
                deduction = CommonUtil.handleNull(requestParams.get(DeductionParams.deduction.toString()),String.class);
                calcBy=CommonUtil.handleNull(requestParams.get(DeductionParams.calcBy.toString()),String.class);
                source = requestParams.get(DeductionParams.source.toString()).toString();
                updateUser = Integer.valueOf(requestParams.get(DeductionParams.userId.toString()).toString());
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(updateUser) == 0 || CommonUtil.nullCheck(source).isEmpty()) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            if (userService.isExternalUser(updateUser, null, null) == 1) {
                throw new Exception("Invalid User");
            }
            List<Map<String, Object>> responseList = deductionService.getDeductionsTypes(deduction,calcBy);
            if (responseList == null || responseList.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "No Deductions Types found");
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Deductions Types retrieved successfully");
                responseParams.put("deductionsTypes", responseList);
            }
        } catch (Exception e) {
            commonDao.saveAPILog("getDeductionsTypes", "Exception", ExceptionUtils.getStackTrace(e), null);
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "No Deductions Types found" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return responseParams;
    }

    @PostMapping(value = "/externalController/getAllPaymentTypes", headers = "Accept=application/json")
    public Map<String, Object> getAllPaymentTypes(@RequestBody Map<String, Object> requestParams) {
        logger.info("getAllPaymentTypes started" + requestParams);
        Map<String, Object> responseParams = new LinkedHashMap<>();
        try {
            //validate the input params
            PaymentTypeParams[] validParams = PaymentTypeParams.values();
            validateInputParams(requestParams, validParams);
            String paymentTypeCode = CommonUtil.handleNull(requestParams.get(PaymentTypeParams.paymentTypeCode.toString()),String.class);
            String paymentTypeDescription = CommonUtil.handleNull(requestParams.get(PaymentTypeParams.paymentTypeDescription.toString()),String.class);
            String source = null;
            Integer updateUser = null;
            try {
                source = requestParams.get(PaymentTypeParams.source.toString()).toString();
                updateUser = Integer.valueOf(requestParams.get(PaymentTypeParams.userId.toString()).toString());
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(updateUser) == 0 || CommonUtil.nullCheck(source).isEmpty()) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            if (userService.isExternalUser(updateUser, null, null) == 1) {
                throw new Exception("Invalid User");
            }

            //get All payment types
            List<Map<String, Object>> responseList = paymentTypeService.getPaymentTypes(paymentTypeCode,paymentTypeDescription);
            if (responseList == null || responseList.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "No Payment Types found");
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Payment Types retrieved successfully");
                responseParams.put("paymentTypes", responseList);
            }
        } catch (Exception e) {
            commonDao.saveAPILog("getAllPaymentTypes", "Exception", ExceptionUtils.getStackTrace(e), requestParams.get("userId") + "");
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "No Payment Types found" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return responseParams;
    }
    @RequestMapping(value = "/externalController/getProjectDetailsByParams", method = RequestMethod.POST, headers = "Accept=application/json")
    public Map<String, Object> getProjectDetailsByParams(@RequestBody Map<String, Object> params) throws Exception {
        Map<String, Object> responseParams = new LinkedHashMap<String, Object>();
        try {
            GetProjectDetailsByParams[] valEnums = GetProjectDetailsByParams.values();
            validateInputParams(params, valEnums);
            Integer clientId;
            String searchString;
            String source;
            Integer userId;
            try {
                clientId = params.get(GetProjectDetailsByParams.clientId.toString()) == null ? null
                        : (Integer) params.get(GetProjectDetailsByParams.clientId.toString());

                userId = (Integer) params.get(GetProjectDetailsByParams.userId.toString());
                source = params.get(GetProjectDetailsByParams.source.toString()).toString();

                searchString = params.get(GetProjectDetailsByParams.searchString.toString()) == null ? null
                        : params.get(GetProjectDetailsByParams.searchString.toString()).toString();
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(clientId) == 0 || CommonUtil.nullCheck(userId) == 0 || "".equals(CommonUtil.nullCheck(source))) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }
            if (userService.isExternalUser(userId, null, null) != 0) {
                throw new Exception("Invalid User");
            }
            List<Map<String, Object>> responses = projectService.getProjectDetailsByParams(clientId, searchString);

            if (responses == null || responses.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "Project details not found for this combination.");
                responseParams.put("projectDetails", null);
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Project details retrieved successfully");
                responseParams.put("projectDetails", responses);
            }
        } catch (Exception e) {
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "Project details not found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
            responseParams.put("projectDetails", null);
        }
        return responseParams;
    }

    @PostMapping(value = "/externalController/getEmployeeDataByParams", headers = "Accept=application/json")
    public Map<String, Object> getEmployeeDataByParams(@RequestBody Map<String, Object> requestParams) {
        logger.info("getAllClients started" + requestParams);
        Map<String, Object> responseParams = new LinkedHashMap<>();
        try {
            //validate the input params
            GetEmployeeDataByParams[] validParams = GetEmployeeDataByParams.values();
            validateInputParams(requestParams, validParams);
            String source = null,
                    ssn = null,
                    lastName = null,
                    lastFourSsn;
            Integer userId = null,
                    eorId = null,
                    clientId = null,
                    clientAlternateId = null;
            try {
                eorId = CommonUtil.handleNull(requestParams.get(GetEmployeeDataByParams.eorId.toString()),Integer.class);
                clientId = CommonUtil.handleNull(requestParams.get(GetEmployeeDataByParams.clientId.toString()),Integer.class);
                clientAlternateId = CommonUtil.handleNull(requestParams.get(GetEmployeeDataByParams.clientAlternateId.toString()),Integer.class);
                userId = CommonUtil.handleNull(requestParams.get(GetEmployeeDataByParams.userId.toString()),Integer.class);
                source = CommonUtil.handleNull(requestParams.get(GetEmployeeDataByParams.source.toString()),String.class);
                ssn = CommonUtil.handleNull(requestParams.get(GetEmployeeDataByParams.ssn.toString()),String.class);
                lastFourSsn = CommonUtil.handleNull(requestParams.get(GetEmployeeDataByParams.lastFourSsn.toString()),String.class);
                lastName = CommonUtil.handleNull(requestParams.get(GetEmployeeDataByParams.lastName.toString()),String.class);
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(userId) == 0 || CommonUtil.nullCheck(source).isEmpty() || CommonUtil.nullCheck(eorId) == 0){
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            if (userService.isExternalUser(userId, null, null) == 1) {
                throw new Exception("Invalid User");
            }
            if (CommonUtil.nullCheck(ssn).isEmpty() && CommonUtil.nullCheck(lastFourSsn).isEmpty() && CommonUtil.nullCheck(lastName).isEmpty() && CommonUtil.nullCheck(clientAlternateId) == 0
                    && CommonUtil.nullCheck(clientId) == 0) {
                throw CommonUtil.invalidParams;
            }
            if((CommonUtil.nullCheck(clientId) != 0 && CommonUtil.nullCheck(clientAlternateId) == 0)
                    ||(CommonUtil.nullCheck(clientId) == 0 && CommonUtil.nullCheck(clientAlternateId) != 0)){
                throw CommonUtil.invalidParams;
            }

            if((!CommonUtil.nullCheck(lastName).isEmpty() && CommonUtil.nullCheck(lastFourSsn).isEmpty())
                    ||(CommonUtil.nullCheck(lastName).isEmpty() && !CommonUtil.nullCheck(lastFourSsn).isEmpty())){
                throw CommonUtil.invalidParams;
            }


            List<Map<String, Object>> responseList = eorEmployeeService.getEmployeeDataByParams(eorId, ssn, lastFourSsn, clientId, lastName, clientAlternateId);
            if (responseList == null || responseList.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "No Employee Data found for this combination");
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Employee Data retrieved successfully");
                responseParams.put("employeeList", responseList);
            }
        } catch (Exception e) {
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "No Employee Data found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());

            if(e.getMessage().toLowerCase().contains("exception")){
                commonDao.saveAPILog("getEmployeeDataByParams", "Exception", e.getMessage(), null);
            }
        }
        return responseParams;
    }

    @RequestMapping(value = "/externalController/getlocationlistByParams", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getlocationlistByParams(@RequestBody Map<String, Object> locationParams) throws Exception {
        Map<String, Object> locationResponse = new HashMap<String, Object>();
        List<Map<String, Object>> resultLocations = new ArrayList<Map<String, Object>>();
        GetlocationlistByParams[] valEnums = GetlocationlistByParams.values();
        String searchString = null, source = null;
        Integer eorId = null, userId = null;

        try {
            validateInputParams(locationParams, valEnums);

            try {
                eorId = CommonUtil.handleNull(locationParams.get(GetlocationlistByParams.eorId.toString()),Integer.class);
                userId = CommonUtil.handleNull(locationParams.get(GetlocationlistByParams.userId.toString()),Integer.class);
                source = CommonUtil.handleNull(locationParams.get(GetlocationlistByParams.source.toString()),String.class);
                searchString = CommonUtil.handleNull(locationParams.get(GetlocationlistByParams.searchString.toString()),String.class);
            } catch (Exception e) {
                throw new Exception("Invalid request parameters");
            }
            if ((CommonUtil.nullCheck(eorId) == 0 && CommonUtil.nullCheck(searchString).isEmpty()) || CommonUtil.nullCheck(userId) == 0 || CommonUtil.nullCheck(source).isEmpty()) {
                throw new Exception("Invalid request parameters");
            }

            resultLocations = locationService.getlocationlistByParams(searchString, eorId);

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

    @RequestMapping(value = "/externalController/getOccupationListByParams", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getOccupationListByParams(@RequestBody Map<String, Object> contractParams) throws Exception {
        Map<String, Object> occupationResponse = new HashMap<String, Object>();
        List<Map<String, Object>> resultOccupation = new ArrayList<Map<String, Object>>();
        GetOccupationListByParams[] valEnums = GetOccupationListByParams.values();
        String searchString = null, source = null;
        Integer eorId = null, userId = null, projectId = null;

        try {
            validateInputParams(contractParams, valEnums);

            try {
                eorId = CommonUtil.handleNull(contractParams.get(GetOccupationListByParams.eorId.toString()),Integer.class);
                userId = CommonUtil.handleNull(contractParams.get(GetOccupationListByParams.userId.toString()),Integer.class);
                projectId = CommonUtil.handleNull(contractParams.get(GetOccupationListByParams.projectId.toString()),Integer.class);
                source = CommonUtil.handleNull(contractParams.get(GetOccupationListByParams.source.toString()),String.class);
                searchString = CommonUtil.handleNull(contractParams.get(GetOccupationListByParams.searchString.toString()),String.class);
            } catch (Exception e) {
                throw new Exception("Invalid request parameters");
            }
            if ((CommonUtil.nullCheck(projectId) == 0 && CommonUtil.nullCheck(searchString).isEmpty() && CommonUtil.nullCheck(eorId) == 0)
                    || CommonUtil.nullCheck(userId) == 0 || CommonUtil.nullCheck(source).isEmpty()) {
                throw new Exception("Invalid request parameters");
            }
            if ((CommonUtil.nullCheck(projectId) != 0 && CommonUtil.nullCheck(searchString).isEmpty())
                    || (CommonUtil.nullCheck(projectId) == 0 && !CommonUtil.nullCheck(searchString).isEmpty())) {
                throw new Exception("Invalid request parameters");
            }

            resultOccupation = contractUnionScheduleOccupationService.getOccupationListByParams(eorId, projectId, searchString);

            if (resultOccupation.isEmpty()) {
                throw new Exception("No Occupation found for this combination");
            }

            occupationResponse.put("isSuccess", 1);
            occupationResponse.put("occupationList", resultOccupation);
            occupationResponse.put("message", "Occupation list retrieved successfully ");
        } catch (Exception e) {
            occupationResponse.put("isSuccess", 0);
            occupationResponse.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return occupationResponse;
    }

    @PostMapping(value = "/externalController/getCostCodes", headers = "Accept=application/json")
    public Map<String, Object> getCostCodes(@RequestBody Map<String,Object> requestParams) {
        logger.info("getCostCodes started" + requestParams);
        Map<String, Object> responseParams = new LinkedHashMap<>();
        try {
            //validate the input params
            CostCodeWithoutProjectParams[] validParams = CostCodeWithoutProjectParams.values();
            validateInputParams(requestParams, validParams);
            String source = null, costCode = null,costCodeDescription = null;
            Integer updateUser = null,eorId = null;
            try {
                eorId=CommonUtil.handleNull(requestParams.get(CostCodeWithoutProjectParams.eorId.toString()),Integer.class);
                costCode=CommonUtil.handleNull(requestParams.get(CostCodeWithoutProjectParams.costCode.toString()),String.class);
                costCodeDescription=CommonUtil.handleNull(requestParams.get(CostCodeWithoutProjectParams.costCodeDescription.toString()),String.class);
                source = requestParams.get(CostCodeWithoutProjectParams.source.toString()).toString();
                updateUser = Integer.valueOf(requestParams.get(CostCodeWithoutProjectParams.userId.toString()).toString());
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(updateUser) == 0 || CommonUtil.nullCheck(source).isEmpty()) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            if (userService.isExternalUser(updateUser, null, null) == 1) {
                throw new Exception("Invalid User");
            }
            //get All cost codes
            List<Map<String, Object>> responseList=projectService.getCostCodesByEOR(eorId,costCode,costCodeDescription);
            if (responseList == null || responseList.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "No Cost Codes found");
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Cost Codes retrieved successfully");
                responseParams.put("costCodes", responseList);
            }
        } catch (Exception e) {
            commonDao.saveAPILog("getCostCodes", "Exception", ExceptionUtils.getStackTrace(e), requestParams.get("userId") + "");
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "No Cost Codes found" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return responseParams;
    }


    @PostMapping(value = "/externalController/getCostCodesByParams", headers = "Accept=application/json")
    public Map<String, Object> getCostCodesByParams(@RequestBody Map<String,Object> requestParams) {
        logger.info("getCostCodesByParams started" + requestParams);
        Map<String, Object> responseParams = new LinkedHashMap<>();
        try {
            //validate the input params
            CostCodeParams[] validParams = CostCodeParams.values();
            validateInputParams(requestParams, validParams);
            String source = null, costCode = null,costCodeDescription = null;
            Integer updateUser = null,projectId = null;
            try {
                projectId=Integer.valueOf(requestParams.get(CostCodeParams.projectId.toString()).toString());
                costCode=CommonUtil.handleNull(requestParams.get(CostCodeParams.costCode.toString()),String.class);
                costCodeDescription=CommonUtil.handleNull(requestParams.get(CostCodeParams.costCodeDescription.toString()),String.class);
                source = requestParams.get(CostCodeParams.source.toString()).toString();
                updateUser = Integer.valueOf(requestParams.get(CostCodeParams.userId.toString()).toString());
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(projectId)==0 || CommonUtil.nullCheck(updateUser) == 0 || CommonUtil.nullCheck(source).isEmpty()) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            if (userService.isExternalUser(updateUser, null, null) == 1) {
                throw new Exception("Invalid User");
            }

            //get All cost codes
            List<Map<String, Object>> responseList=projectService.getCostCodes(projectId,costCode,costCodeDescription);
            if (responseList == null || responseList.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "No Cost Codes found");
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Cost Codes retrieved successfully");
                responseParams.put("costCodes", responseList);
            }
        } catch (Exception e) {
            commonDao.saveAPILog("getCostCodes", "Exception", ExceptionUtils.getStackTrace(e), requestParams.get("userId") + "");
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "No Cost Codes found" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return responseParams;
    }

    @RequestMapping(value = "/externalController/getOccupationListByClientParentId", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getOccupationListByClientParentId(@RequestBody Map<String, Object> contractParams) throws Exception {
        Map<String, Object> occupationResponse = new HashMap<String, Object>();
        List<Map<String, Object>> resultOccupation = new ArrayList<Map<String, Object>>();
        GetOccupationListByClientParentId[] valEnums = GetOccupationListByClientParentId.values();
        String searchString = null,
                source = null;
        Integer eorId = null,
                clientParentId = null,
                clientId = null,
                userId = null,
                projectId = null;

        try {
            validateInputParams(contractParams, valEnums);

            try {
                eorId = CommonUtil.handleNull(contractParams.get(GetOccupationListByClientParentId.eorId.toString()),Integer.class);
                clientParentId = CommonUtil.handleNull(contractParams.get(GetOccupationListByClientParentId.clientParentId.toString()),Integer.class);
                clientId = CommonUtil.handleNull(contractParams.get(GetOccupationListByClientParentId.clientId.toString()),Integer.class);
                userId = CommonUtil.handleNull(contractParams.get(GetOccupationListByClientParentId.userId.toString()),Integer.class);
                projectId = CommonUtil.handleNull(contractParams.get(GetOccupationListByClientParentId.projectId.toString()),Integer.class);
                source = CommonUtil.handleNull(contractParams.get(GetOccupationListByClientParentId.source.toString()),String.class);
                searchString = CommonUtil.handleNull(contractParams.get(GetOccupationListByClientParentId.searchString.toString()),String.class);
            } catch (Exception e) {
                throw new Exception("Invalid request parameters");
            }
            if (CommonUtil.nullCheck(eorId) == 0 || CommonUtil.nullCheck(userId) == 0 || CommonUtil.nullCheck(source).isEmpty()) {
                throw new Exception("Invalid request parameters");
            }

            resultOccupation = contractUnionScheduleOccupationService.getOccupationListByClientParentId(eorId, clientParentId, clientId, projectId, searchString);

            if (resultOccupation.isEmpty()) {
                throw new Exception("No Occupation found for this combination");
            }

            occupationResponse.put("isSuccess", 1);
            occupationResponse.put("occupationList", resultOccupation);
            occupationResponse.put("message", "Occupation list retrieved successfully ");
        } catch (Exception e) {
            occupationResponse.put("isSuccess", 0);
            occupationResponse.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return occupationResponse;
    }


  /*
    @RequestMapping(value = "/externalController/saveOrUpdateDirectDepositMultipleProfiles", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
    String saveOrUpdateDirectDepositMultipleProfiles(@RequestBody ExternalDirectDepositDto externalDirectDepositDto) throws Exception {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        StringJoiner multiResponse = new StringJoiner(",");
        String finalResponse = "";
        List<EorEmployeeDirectDepositDto> mpDDDto = externalDirectDepositDto.getDirectDeposits();
        Integer updatedUser = mpDDDto.get(0).getUpdateUser();
        try {
            Set<Integer> empTypeIds = new HashSet<>();
            mpDDDto.forEach(mpDD -> empTypeIds.add(mpDD.getEmployeeTypeId()));
            Map<Integer, List<EorEmployeeDirectDepositDto>> ddMap = new HashMap<>();

            empTypeIds.forEach ( id->{
                        List<EorEmployeeDirectDepositDto> ddLst = new ArrayList<>();
                        mpDDDto.forEach(mpDD->{if(mpDD.getEmployeeTypeId().equals(id)){ ddLst.add(mpDD);
                            ddMap.put(id, ddLst);
                        }});
                    }
            );

            for (Map.Entry<Integer, List<EorEmployeeDirectDepositDto>> dd : ddMap.entrySet()) {
                String response = "";
                try {
                    List<EorEmployeeDirectDepositDto> singleEmpTypeDD = dd.getValue();
                    ExternalDirectDepositDto extDD = new ExternalDirectDepositDto();
                     response = "Employee with SSN (" + singleEmpTypeDD.get(0).getSsn().replace(singleEmpTypeDD.get(0).getSsn().substring(0, 5), "XXX-XX-") + ") and employeeType (" + singleEmpTypeDD.get(0).getEmployeeTypeId() + ") - ";
                    extDD.setIsDirectDepositActive(externalDirectDepositDto.getIsDirectDepositActive());
                    extDD.setDirectDeposits(singleEmpTypeDD);
                    response += this.saveOrUpdateEorEmployeeDirectDeposit(extDD);
                    multiResponse.add(response);
                }
                catch(Exception e){
                    commonDao.saveAPILog(methodName,"Exception", "Exception in mpDD : "+ExceptionUtils.getStackTrace(e),updatedUser+"");
                    multiResponse.add(e.getMessage());
                }
            }

            finalResponse = multiResponse.toString();
            return finalResponse;
        }
        catch(Exception e){
            commonDao.saveAPILog(methodName,"Exception", "Exception in mpDD : "+ExceptionUtils.getStackTrace(e),updatedUser+"");
            multiResponse.add(e.getMessage());
            finalResponse = multiResponse.toString();
            return finalResponse;
        }

    }*/


    @PostMapping(value = "/externalController/getParentClients", headers = "Accept=application/json")
    public Map<String, Object> getParentClients(@RequestBody Map<String, Object> requestParams) {
        logger.info("getParentClients started" + requestParams);
        Map<String, Object> responseParams = new LinkedHashMap<>();
        try {
            //validate the input params
            ParentClientParams[] validParams = ParentClientParams.values();
            validateInputParams(requestParams, validParams);
            String source = null,searchString = null;
            Integer updateUser = null,eorId = null;
            try {
                eorId = Integer.valueOf(requestParams.get(ParentClientParams.eorId.toString()).toString());
                searchString = CommonUtil.handleNull(requestParams.get(ParentClientParams.searchString.toString()),String.class);
                source = requestParams.get(ClientParams.source.toString()).toString();
                updateUser = Integer.valueOf(requestParams.get(ClientParams.userId.toString()).toString());
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(eorId)==0 || CommonUtil.nullCheck(updateUser) == 0 || CommonUtil.nullCheck(source).isEmpty()){
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            if (userService.isExternalUser(updateUser, null, null) == 1) {
                throw new Exception("Invalid User");
            }
            //get Client details
            List<Map<String, Object>> responseList = clientService.getParentClients(eorId,searchString);
            if (responseList == null || responseList.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "No Clients found");
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Clients retrieved successfully");
                responseParams.put("clientList", responseList);
            }
        } catch (Exception e) {
            commonDao.saveAPILog("getParentClients", "Exception", ExceptionUtils.getStackTrace(e), null);
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "No Clients found" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return responseParams;
    }

    @RequestMapping(value = "/externalController/getContractUnionScheduleOccupationListByPrams", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getContractUnionScheduleOccupationListByPrams(@RequestBody Map<String, Object> contractParams) throws Exception {
        Map<String, Object> response = new LinkedHashMap<>();
        List<Map<String, Object>> result = new ArrayList<Map<String, Object>>();
        List<Map<String, Object>> responseList = new ArrayList<Map<String, Object>>();
        ParamsEnum.GetContractUnionScheduleOccupationListByPrams[] valEnums = ParamsEnum.GetContractUnionScheduleOccupationListByPrams.values();
        String source = null, occupationCode = null, occupationDescription = null, locationCode = null, zipCode = null;
        Integer userId = null, projectId = null, eorEmployeeId = null;

        try {
            validateInputParams(contractParams, valEnums);

            try {
                occupationCode = CommonUtil.handleNull(contractParams.get(ParamsEnum.GetContractUnionScheduleOccupationListByPrams.occupationCode.toString()), String.class);
                occupationDescription = CommonUtil.handleNull(contractParams.get(ParamsEnum.GetContractUnionScheduleOccupationListByPrams.occupationDescription.toString()), String.class);
                userId = CommonUtil.handleNull(contractParams.get(ParamsEnum.GetContractUnionScheduleOccupationListByPrams.userId.toString()), Integer.class);
                projectId = CommonUtil.handleNull(contractParams.get(ParamsEnum.GetContractUnionScheduleOccupationListByPrams.projectId.toString()), Integer.class);
                source = CommonUtil.handleNull(contractParams.get(ParamsEnum.GetContractUnionScheduleOccupationListByPrams.source.toString()), String.class);
                locationCode = CommonUtil.handleNull(contractParams.get(ParamsEnum.GetContractUnionScheduleOccupationListByPrams.locationCode.toString()), String.class);
                zipCode = CommonUtil.handleNull(contractParams.get(ParamsEnum.GetContractUnionScheduleOccupationListByPrams.zipCode.toString()), String.class);
                eorEmployeeId = CommonUtil.handleNull(contractParams.get(ParamsEnum.GetContractUnionScheduleOccupationListByPrams.eorEmployeeId.toString()), Integer.class);
            } catch (Exception e) {
                throw new Exception("Invalid request parameters");
            }
            if ((CommonUtil.nullCheck(occupationCode).isEmpty() && CommonUtil.nullCheck(occupationDescription).isEmpty() ) || CommonUtil.nullCheck(projectId) == 0 || CommonUtil.nullCheck(userId) == 0 || CommonUtil.nullCheck(source).isEmpty()) {
                throw new Exception("Invalid request parameters");
            }

            result = contractUnionScheduleOccupationService.getContractUnionScheduleOccupationListByPrams(occupationCode,occupationDescription, projectId, locationCode, zipCode, eorEmployeeId);

            if (result.isEmpty()) {
                throw new Exception("No detail found for this combination");
            }
            response.put("isSuccess", 1);
            response.put("message", "Contract Union Schedule Occupation details retrieved successfully ");
            result.forEach(data->{
                Map<String, Object> map = new LinkedHashMap<>();
                Map<String, Object> occupation = new LinkedHashMap<>();
                occupation.put("contractUnionScheduleOccupationId", data.get("contractUnionScheduleOccupationId"));
                occupation.put("occupationCode", data.get("occupationCode"));
                occupation.put("occupationDescription", data.get("occupationDescription"));
                map.put("occupation", occupation);
                responseList.add(map);
            });
            response.put("contractUnionScheduleOccupationList", responseList);
        } catch (Exception e) {
            commonDao.saveAPILog("getContractUnionScheduleOccupationListByPrams", "Exception", ExceptionUtils.getStackTrace(e), userId + "");
            response.put("isSuccess", 0);
            response.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return response;
    }


    @PostMapping(value = "/externalController/getContractWorkLocations", headers = "Accept=application/json")
    public Map<String, Object> getContractWorkLocations(@RequestBody Map<String, Object> requestParams) {
        logger.info("getContractWorkLocations started" + requestParams);
        Map<String, Object> responseParams = new LinkedHashMap<>();
        try {
            //validate the input params
            ParamsEnum.GetContractWorkLocationListByPrams[] validParams = ParamsEnum.GetContractWorkLocationListByPrams.values();
            validateInputParams(requestParams, validParams);
            String source = null,searchString=null;
            Integer updateUser = null,clientParentId = null,clientId=null, eorId = null;
            try {
                eorId = CommonUtil.handleNull(requestParams.get(GetContractWorkLocationListByPrams.eorId.toString()),Integer.class);
                clientParentId = CommonUtil.handleNull(requestParams.get(GetContractWorkLocationListByPrams.clientParentId.toString()),Integer.class);
                clientId = CommonUtil.handleNull(requestParams.get(GetContractWorkLocationListByPrams.clientId.toString()),Integer.class);
                searchString = CommonUtil.handleNull(requestParams.get(GetContractWorkLocationListByPrams.searchString.toString()),String.class);

                source = requestParams.get(ClientParams.source.toString()).toString();
                updateUser = Integer.valueOf(requestParams.get(ClientParams.userId.toString()).toString());
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(eorId)==0 || CommonUtil.nullCheck(updateUser) == 0 || CommonUtil.nullCheck(source).isEmpty()){
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            if (userService.isExternalUser(updateUser, null, null) == 1) {
                throw new Exception("Invalid User");
            }
            //get Contract Work Locations
            List<String> responseList = clientContractService.getContractWorkLocatList(eorId, clientParentId,clientId,searchString);
            if (responseList == null || responseList.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "No Contract Work Locations found");
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Contract Work Locations retrieved successfully");
                responseParams.put("contractWorkLocations", responseList);
            }
        } catch (Exception e) {
            commonDao.saveAPILog("getContractWorkLocations", "Exception", ExceptionUtils.getStackTrace(e), null);
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "No Contract Work Locations found" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return responseParams;
    }

    @PostMapping(value = "/externalController/getProjectLocationsByParams", headers = "Accept=application/json")
    public Map<String, Object> getProjectLocationsByParams(@RequestBody Map<String,Object> requestParams) {
        logger.info("getProjectLocationsByParams started" + requestParams);
        Map<String, Object> responseParams = new LinkedHashMap<>();
        try {
            //validate the input params
            ParamsEnum.ProjectLocationParams[] validParams = ParamsEnum.ProjectLocationParams.values();
            validateInputParams(requestParams, validParams);
            String source = null,searchString = null;
            Integer updateUser = null,projectId = null;
            try {
                projectId=Integer.valueOf(requestParams.get(ParamsEnum.ProjectLocationParams.projectId.toString()).toString());
                searchString=CommonUtil.handleNull(requestParams.get(ParamsEnum.ProjectLocationParams.searchString.toString()),String.class);
                source = requestParams.get(ParamsEnum.ProjectLocationParams.source.toString()).toString();
                updateUser = Integer.valueOf(requestParams.get(ParamsEnum.ProjectLocationParams.userId.toString()).toString());
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(updateUser) == 0 || CommonUtil.nullCheck(source).isEmpty()) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            if (userService.isExternalUser(updateUser, null, null) == 1) {
                throw new Exception("Invalid User");
            }
            //get All Project Locations
            List<Map<String, Object>> responseList=projectLocationService.getProjectLocationsByParams(projectId,searchString);
            if (responseList == null || responseList.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "No Project Locations found");
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Project Locations retrieved successfully");
                responseParams.put("projectLocations", responseList);
            }
        } catch (Exception e) {
            commonDao.saveAPILog("getProjectLocationsByParams", "Exception", ExceptionUtils.getStackTrace(e), requestParams.get("userId") + "");
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "No Project Locations found" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return responseParams;
    }

    @PostMapping(value = "/externalController/getPaymentTypeList", headers = "Accept=application/json")
    public Map<String, Object> getPaymentTypeList(@RequestBody Map<String, Object> requestParams) {
        logger.info("getPaymentTypeList started" + requestParams);
        Map<String, Object> responseParams = new LinkedHashMap<>();
        try {
            //validate the input params
            ParamsEnum.GetPaymentTypeList[] validParams = ParamsEnum.GetPaymentTypeList.values();
            validateInputParams(requestParams, validParams);
            String source = null,searchString=null;
            Integer updateUser = null;
            try {
                searchString = CommonUtil.handleNull(requestParams.get(ParamsEnum.GetPaymentTypeList.searchString.toString()),String.class);
                source = requestParams.get(ParamsEnum.GetPaymentTypeList.source.toString()).toString();
                updateUser = Integer.valueOf(requestParams.get(ParamsEnum.GetPaymentTypeList.userId.toString()).toString());
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(updateUser) == 0 || CommonUtil.nullCheck(source).isEmpty()) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            if (userService.isExternalUser(updateUser, null, null) == 1) {
                throw new Exception("Invalid User");
            }

            //get All payment types
            List<Map<String, Object>> responseList = paymentTypeService.getPaymentTypesList(searchString);
            if (responseList == null || responseList.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "No Payment Types found");
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Payment Types retrieved successfully");
                responseParams.put("paymentTypes", responseList);
            }
        } catch (Exception e) {
            commonDao.saveAPILog("getAllPaymentTypes", "Exception", ExceptionUtils.getStackTrace(e), requestParams.get("userId") + "");
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "No Payment Types found" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return responseParams;
    }

    @RequestMapping(value = "/externalController/getEorEmployeeDeductionByEorEmployeeId", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getEorEmployeeDeductionByEorEmployeeId(@RequestBody Map<String, Object> eorEmployeeParams) throws Exception {
        Map<String, Object> eorEmployeeResponse = new LinkedHashMap<String, Object>();
        List<Map<String, Object>> eorEmployeeDeductionList = new ArrayList<>();
        ParamsEnum.getEmployeeDeductionByEorEmployeeId[] valEnums = ParamsEnum.getEmployeeDeductionByEorEmployeeId.values();

        Integer eorEmployeeId = null;
        String source = null;
        Integer userId = null;

        try {
            validateInputParams(eorEmployeeParams, valEnums);

            try {
                source = eorEmployeeParams.get(ParamsEnum.getEmployeeDeductionByEorEmployeeId.source.toString()).toString();
                eorEmployeeId = ((Integer) eorEmployeeParams.get(ParamsEnum.getEmployeeDeductionByEorEmployeeId.eorEmployeeId.toString()));
                userId = ((Integer) eorEmployeeParams.get(ParamsEnum.getEmployeeDeductionByEorEmployeeId.userId.toString()));
            } catch (Exception e) {
                throw new Exception("Invalid request parameters");
            }
            if ("".equals(CommonUtil.nullCheck(source)) || CommonUtil.nullCheck(eorEmployeeId) == 0 || CommonUtil.nullCheck(userId) == 0) {
                throw new Exception("Invalid request parameters");
            }

            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid source");
            }

            if (userService.isExternalUser(userId, null, null) == 1) {
                throw new Exception("Invalid user");
            }

            eorEmployeeDeductionList = eorEmployeeService.getEmployeeDeductionByEorEmployeeId(eorEmployeeId);

            if(eorEmployeeDeductionList.size() > 0) {
                eorEmployeeResponse.put("isSuccess", 1);
                eorEmployeeResponse.put("eorEmployeeDeductions", eorEmployeeDeductionList);
                eorEmployeeResponse.put("message", "Employee Deductions retrieved successfully ");
            } else {
                throw new Exception("No Employee Deduction found for this Employee");
            }
        } catch (Exception e) {
            eorEmployeeResponse.put("isSuccess", 0);
            eorEmployeeResponse.put("message", e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return eorEmployeeResponse;
    }

    @PostMapping(value = "/externalController/saveImportTimecard", headers = "Accept=application/json")
    public void saveImportTimecard(@RequestBody ImportTimecardDto importTimecardDto) {
        ObjectMapper mapper = new ObjectMapper();
        PayrollInput payrollInput = new PayrollInput();
        try{
            payrollInput.setPayrollInput(mapper.writeValueAsString(importTimecardDto));
            payrollInput.setPayrollInputSource(importTimecardDto.getSource());
            payrollInput.setPayrollInputType("ImportHourTimecardAPI");
            payrollInput.setIsErrored(0);
            payrollInput.setIsProcessed(0);
            payrollInput.setPackageTrackingId(importTimecardDto.getPackageTrackingId());
            payrollInput.setBatchId(Long.valueOf(importTimecardDto.getBatchId()));
            payrollInput.setEorEmployeeId(importTimecardDto.getEorEmployeeId());
            payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, importTimecardDto.getUpdateUser());
            HourTimecardDto hourTimecard = timecardImportService.saveHourTimecard(importTimecardDto);
            payrollInput.setIsProcessed(1);
            payrollInput.setPayrollInputSent(mapper.writeValueAsString(hourTimecard));
        }catch (Exception e){
            commonDao.saveAPILog("saveImportTimecard", "Exception", ExceptionUtils.getStackTrace(e), importTimecardDto.getUpdateUser() == null ? "" : importTimecardDto.getUpdateUser() + "");
            payrollInput.setIsErrored(1);
            payrollInput.setException(e.getMessage());
            payrollInput.setPayrollInputSent(ExceptionUtils.getStackTrace(e));
        }
        if(payrollInput.getPayrollInputId() != null) {
            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, importTimecardDto.getUpdateUser());
        }
    }

    @PostMapping(value = "/externalController/getArrivalMethodDetails", headers = "Accept=application/json")
    public Map<String, Object> getArrivalMethodDetails(@RequestBody Map<String, Object> requestParams) {
        Map<String, Object> responseParams = new LinkedHashMap<>();
        try {
            //validate the input params
            GetArrivalMethodDetails[] validParams = GetArrivalMethodDetails.values();
            validateInputParams(requestParams, validParams);
            String source = null;
            Integer updateUser = null;
            try {
                source = requestParams.get(GetArrivalMethodDetails.source.toString()).toString();
                updateUser = Integer.valueOf(requestParams.get(GetArrivalMethodDetails.userId.toString()).toString());
            } catch (Exception e) {
                throw CommonUtil.invalidParams;
            }
            if (CommonUtil.nullCheck(updateUser) == 0 || CommonUtil.nullCheck(source).isEmpty()) {
                throw CommonUtil.invalidParams;
            }
            if (!SourceUtil.checkSource(source)) {
                throw new Exception("Invalid Source");
            }

            List<ArrivalMethodDto> responseList = batchService.getArrivalMethodComboList();
            if (responseList == null || responseList.isEmpty()) {
                responseParams.put("isSuccess", 0);
                responseParams.put("message", "No Arrival Method Details found");
            } else {
                responseParams.put("isSuccess", 1);
                responseParams.put("message", "Arrival Method Details retrieved successfully");
                responseParams.put("paymentTypes", responseList);
            }
        } catch (Exception e) {
            commonDao.saveAPILog("getAllPaymentTypes", "Exception", ExceptionUtils.getStackTrace(e), requestParams.get("userId") + "");
            responseParams.put("isSuccess", 0);
            responseParams.put("message", e.getMessage() == null ? "No Arrival Method Details found" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage());
        }
        return responseParams;
    }

    @GetMapping(value = "/externalController/getEorRecordList", produces = "application/json")
    @ApiOperation(value = "Get EOR Record List", notes = "Fetches a paginated list of EOR records based on search criteria")
    public ApiResponse getEorRecordList(
            @ApiParam(value = "Client ID (Required)", required = true)
            @RequestParam(name = "clientId") Integer clientId,

            @ApiParam(value = "Project ID (Optional)")
            @RequestParam(name = "projectId", required = false) Integer projectId,

            @ApiParam(value = "Search (Optional)")
            @RequestParam(name = "search", required = false) String search,

            @ApiParam(value = "Page number (Optional, defaults to 1)")
            @RequestParam(name = "page", required = false, defaultValue = "1") Integer page,

            @ApiParam(value = "Page size (Optional, defaults to 25)")
            @RequestParam(name = "pageSize", required = false, defaultValue = "25") Integer pageSize
    ) {
        ApiResponse<List<EorRecordDto>> response = new ApiResponse<>();

        try {
            // Validate clientId
            if (CommonUtil.nullCheck(clientId) == 0) {
                throw CommonUtil.invalidParams;
            }

            // Pagination defaults
            int currentPage = (page == null || page < 1) ? 1 : page;
            int currentPageSize = (pageSize == null || pageSize < 1) ? 25 : pageSize;
            int offset = (currentPage - 1) * currentPageSize;

            // Build request DTO
            EorSearchRequestDto request = new EorSearchRequestDto();
            request.setClientId(clientId);
            request.setProjectId(projectId);
            request.setSearch(search);
            request.setPage(currentPage);
            request.setRows(currentPageSize);
            request.setOffset(offset);

            List<EorRecordDto> records = projectService.getEorRecordList(request);

            int totalRecords = (records == null || records.isEmpty()) ? 0 : records.get(0).getTotalRecords();
            int totalPages = (int) Math.ceil((double) totalRecords / currentPageSize);

            PaginationDto pagination = new PaginationDto();
            pagination.setTotalRecords(totalRecords);
            pagination.setTotalPages(totalPages);
            pagination.setPage(currentPage);
            pagination.setPageSize(currentPageSize);

            response.setData(records);
            response.setPagination(pagination);
            response.setMessage((records == null || records.isEmpty()) ? "No EOR Records found for this combination." : "EOR Records retrieved successfully");
            response.setSuccess(true);
        } catch (Exception e) {
            response.setSuccess(false);
            response.setMessage(e.getMessage().toLowerCase().contains("exception")
                    ? "Internal Server Error"
                    : e.getMessage());
            response.setData(null);
        }
        return response;
    }

    @GetMapping(value = "/externalController/getEorRecord", produces = "application/json")
    @ApiOperation(value = "Get EOR Record", notes = "Fetches an EOR record based on search criteria")
    public ApiResponse<EorEmployeeDetailedDataDto> getEorRecord(
            @ApiParam(value = "EOR ID (Required)", required = true)
            @RequestParam(name = "eorId") Integer eorId,
            @ApiParam(value = "EOR Employee ID (Required)", required = true)
            @RequestParam(name = "eorEmployeeId") Integer eorEmployeeId
    ) throws Exception {
        ApiResponse<EorEmployeeDetailedDataDto> response = new ApiResponse<>();

        // Validate eorId and eorEmployeeId
        if (CommonUtil.nullCheck(eorId) == 0 || CommonUtil.nullCheck(eorEmployeeId) == 0) {
            throw CommonUtil.invalidParams;
        }

        try {
            List<EorEmployeeDetailedDataDto> results =
                    Optional.ofNullable(eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId))
                            .orElse(Collections.emptyList());

            if (results.isEmpty()) {
                response.setSuccess(false);
                response.setMessage("No Eor Employee Data found for this combination");
                return response;
            }

            boolean multipleEmployeeIds =
                    results.stream()
                            .map(EorEmployeeDetailedDataDto::getEorEmployeeId)
                            .distinct()
                            .limit(2)
                            .count() > 1;

            if (multipleEmployeeIds) {
                response.setSuccess(false);
                response.setMessage("Multiple Eor Employee Data found for this combination");
            }else{
                // Exactly one logical employee (even if multiple identical records)
                response.setSuccess(true);
                response.setMessage("Eor Employee Data retrieved successfully");
                response.setData(results.get(0));
            }
        } catch (Exception e) {
            commonDao.saveAPILog("getEorRecord", "Exception", ExceptionUtils.getStackTrace(e), null);
            response.setSuccess(false);
            response.setMessage(e.getMessage()==null? "No Eor Employee Data found for this combination" : e.getMessage().toLowerCase().contains("exception") ? "Internal Server Error" : e.getMessage() );
        }
        return response;
    }

    @RequestMapping(value = "/externalController/getEmployeeMappingListByPrams", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody Map<String, Object> getEmployeeMappingListByPrams(@RequestBody Map<String, Object> employeeMappingParams) throws Exception {
        Map<String, Object> response = new LinkedHashMap<>();
        List<Map<String, Object>> result = new ArrayList<Map<String, Object>>();
        String firstName =employeeMappingParams.get("firstName")+"";
        String lastName = employeeMappingParams.get("lastName")+"";
        String sscn = employeeMappingParams.get("ssn")+"";
        Integer alternateEmployeeId = null, eorId = null;

        if(StringUtils.isNotBlank(employeeMappingParams.get("eorId")+"")) {
            eorId = Integer.valueOf(employeeMappingParams.get("eorId") + "");
        }
        if(StringUtils.isNotBlank(employeeMappingParams.get("alternateEmployeeId")+"")) {
            alternateEmployeeId = Integer.valueOf(employeeMappingParams.get("alternateEmployeeId") + "");
        }

        List<EorEmployeeDto> eorMappingEmpList = eorEmployeeService.getEorEmployeeMatchList(firstName,lastName,sscn,eorId,alternateEmployeeId);
        if(eorMappingEmpList.isEmpty()){
            response.put("Error", "There is no record found for the Employee : " + lastName + ", " + firstName + ", " + sscn+" from the project employee list");
            return response;
        }
        if(eorMappingEmpList.size()==1){
            response.put("available Employee mapping list",eorMappingEmpList);
            return response;
           //match employee with emptype available
        }
        else if(eorMappingEmpList.size()>1){
            String ssnStr = eorMappingEmpList.get(0).getSsn();
            String empType = eorMappingEmpList.get(0).getEmployeeType();
           for(EorEmployeeDto eem:eorMappingEmpList){
               if(eem!=null) {
                   if (!ssnStr.equals(eem.getSsn())) {
                       response.put("Error", "There are multiple EOR’s for the Employee : " + lastName + ", " + firstName + ", " + sscn);
                   }
                   else if(!empType.equals(eem.getEmployeeType())){
                       response.put("Warning", "The Employee " + lastName + ", " + firstName + ", " + sscn +"  is assigned to multiple Employee Type’s, please confirm  the Employee Type");

                   }
               }
           }
            response.put("available Employee mapping list",eorMappingEmpList);
            return response;
            //match employee with emptype available

        }

        return response;
    }
}