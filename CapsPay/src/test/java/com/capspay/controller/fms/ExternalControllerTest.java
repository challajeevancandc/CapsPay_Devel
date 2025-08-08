package com.capspay.controller.fms;

import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.Kafka.service.ProjectEventProducerFPSProxy;
import com.capspay.Kafka.service.ProjectLocationEventProducerFPSProxy;
import com.capspay.Kafka.service.TimecardEventProducerFPSProxy;
import com.capspay.controller.batch.TimecardController;
import com.capspay.controller.client.ClientCoordinatorController;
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
import com.capspay.dao.security.UserDao;
import com.capspay.dao.setup.ContractUnionScheduleOccupationDao;
import com.capspay.dao.setup.UnionDao;
import com.capspay.dao.system.HireLocationDao;
import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dao.timecard.ExpenseDao;
import com.capspay.dto.combo.ArrivalMethodDto;
import com.capspay.dto.projects.LocationDto;
import com.capspay.dto.projects.ProjectLocationDataDto;
import com.capspay.dto.projects.ProjectLocationDto;
import com.capspay.model.projects.PayrollInput;
import com.capspay.quartz.schedule.CreateOrgServiceV2;
import com.capspay.quartz.schedule.UploadAPIService;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.rabbit.ConsumerProcessService;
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
import com.capspay.service.eor.impl.EorEmployeeDataFacade;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.projects.ProjectEmployeeService;
import com.capspay.service.projects.ProjectLocationService;
import com.capspay.service.redis.RedisService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.service.security.UserService;
import com.capspay.service.setup.*;
import com.capspay.service.symmetry.PayCalcService;
import com.capspay.service.symmetry.SymmetryAddressVerificationService;
import com.capspay.service.symmetry.TaxIdListService;
import com.capspay.service.system.LocationService;
import com.capspay.service.system.WorkStatusService;
import com.capspay.service.system.WorkZoneService;
import com.capspay.service.timecard.*;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.EmailService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.env.Environment;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import java.util.*;
import java.util.stream.Collectors;
import java.util.stream.IntStream;

import static org.hamcrest.Matchers.hasSize;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@ExtendWith(MockitoExtension.class)
class ExternalControllerTest {

    MockMvc mockMvc;
    ObjectMapper objectMapper;

    @Mock
    AutomationTimecardService automationTimecardService;
    @Mock
    UploadAPIService uploadAPIService;
    @Mock
    TimecardService timecardService;
    @Mock
    EorEmployeeDao eorEmployeeDao;
    @Mock
    PayrollInputDao payrollInputDao;
    @Mock
    TimecardDao timecardDao;
    @Mock
    NoteDao noteDao;
    @Mock
    Environment environment;
    @Mock
    EmailService emailService;
    @Mock
    CommonDao commonDao;
    @Mock
    SymmetryAddressVerificationService addressVerificationService;
    @Mock
    ProjectLocationService projectLocationService;
    @Mock
    ProjectDao projectDao;
    @Mock
    ContractService contractService;
    @Mock
    ProjectLocationDao projectLocationDao;
    @Mock
    HourTimecardService hourTimecardService;
    @Mock
    CrewTimecardService crewTimecardService;
    @Mock
    CrewTimecardDao crewTimecardDao;
    @Mock
    FringeService fringeService;
    @Mock
    TimecardIoService timecardIoService;
    @Mock
    HtgDeductionService htgDeductionService;
    @Mock
    ClientDao clientDao;
    @Mock
    GtnCalculationService gtnCalculationService;
    @Mock
    PreInvoiceAuditService preInvoiceAuditService;
    @Mock
    ConsumerProcessService consumerProcessService;
    @Mock
    GtnService gtnService;
    @Mock
    ContractUnionScheduleOccupationDao contractUnionScheduleOccupationDao;
    @Mock
    ProjectDao projectdao;
    @Mock
    ContractUnionScheduleOccupationScaleService contractUnionScheduleOccupationScaleService;
    @Mock
    BatchDao batchDao;
    @Mock
    GtnCalculationDao gtnCalculationDao;
    @Mock
    UserService userService;
    @Mock
    HireLocationDao hireLocationDao;
    @Mock
    ExpenseDao expenseDao;
    @Mock
    WorkZoneService workZoneService;
    @Mock
    WorkStatusService workStatusService;
    @Mock
    ClientCoordinatorDao clientCoordinatorDao;
    @Mock
    ClientEmployeeDao clientEmployeeDao;
    @Mock
    CrewTimecardController crewTimecardController;
    @Mock
    SubmitReportService submitReportService;
    @Mock
    S3Service s3Service;
    @Mock
    TimecardController timecardController;
    @Mock
    UnionDao unionDao;
    @Mock
    ExpenseService expenseService;
    @Mock
    PayrollModificationsNotifierDao payrollModificationsNotifierDao;
    @Mock
    PayCalcService payCalcService;
    @Mock
    TaxIdListService taxIdListService;
    @Mock
    CreateOrgServiceV2 createOrgServiceV2;
    @Mock
    CommonController commonController;
    @Mock
    ProjectController projectContoller;
    @Mock
    UserDao userDao;
    @Mock
    ClientCoordinatorDao coordinatorDao;
    @Mock
    CommonProducer gtnProducer;
    @Mock
    EmployeeOnboardingService employeeOnboardingService;
    @Mock
    RedisService redisService;
    @Mock
    ContractUnionService contractUnionService;
    @Mock
    ContractUnionScheduleService contractUnionScheduleService;
    @Mock
    ContractUnionScheduleOccupationService contractUnionScheduleOccupationService;
    @Mock
    BatchEventProducerFPSProxy batchEventProducerFPSProxy;
    @Mock
    ProjectEventProducerFPSProxy projectEventProducerFPSProxy;
    @Mock
    ProjectLocationEventProducerFPSProxy projectLocationEventProducerFPSProxy;
    @Mock
    TimecardEventProducerFPSProxy timecardEventProducerFPSProxy;
    @Mock
    FileNotesErrorsWarningsService fileNotesErrorsWarningsService;
    @Mock
    EorEmployeeDataFacade eorEmployeeDataFacade;
    @Mock
    EorEmployeeService eorEmployeeService;
    @Mock
    BatchService batchService;
    @Mock
    ProjectService projectService;
    @Mock
    NoteService noteService;
    @Mock
    ClientService clientService;
    @Mock
    ClientEmployeeService clientEmployeeService;
    @Mock
    ProjectEmployeeService projectEmployeeService;
    @Mock
    LocationService locationService;
    @Mock
    UnionService unionService;
    @Mock
    ClientCoordinatorController clientCoordinatorController;
    @Mock
    DeductionService deductionService;
    @Mock
    PaymentTypeService paymentTypeService;
    @Mock
    ClientContractService clientContractService;
    @Mock
    TimecardImportService timecardImportService;

    @InjectMocks
    ExternalController externalController;

    @BeforeEach
    void setUp() {
        objectMapper = new ObjectMapper();
        mockMvc = MockMvcBuilders.standaloneSetup(externalController).build();
    }

    @Test
    void saveOrUpdateProjectLocation() throws Exception {
        when(payrollInputDao.saveOrUpdatePayrollInput(any(), anyInt())).thenReturn(new PayrollInput());
        when(projectLocationService.getProjectWorkLocationComboList(anyInt(), anyInt())).thenReturn(new ArrayList<>());
        when(projectLocationDao.isLocationAvailable(anyInt(), anyInt(), anyInt())).thenReturn(1);
        when(projectLocationService.projectLocationValidations(any(), anyInt())).thenReturn(ApplicationConstants.EMPTY_STRING);
        when(projectLocationDao.getProjectLocationId(anyInt(), anyString(), anyInt())).thenReturn(null);
        when(projectLocationDao.IsProjectLocationInUse(any(), anyInt())).thenReturn(0);
        when(projectLocationService.saveOrUpdateProjectLocation(any())).thenReturn(new ProjectLocationDto());

        ProjectLocationDataDto projectLocationDataDto = getProjectLocationDataDto(1, null, null);
        mockMvc.perform(post("/fmsController/saveOrUpdateProjectLocation")
                        .content(objectMapper.writeValueAsBytes(projectLocationDataDto))
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].message").value("Project Location Added Successfully."));
    }

    @Test
    void saveOrUpdateProjectLocation_addingLocationToProjectWithMaxAmountOfLocations() throws Exception {
        int initialId = 1000;
        int limit = 4;
        List<ProjectLocationDto> projectLocationDtoList = IntStream
                .range(initialId, initialId + limit)
                .mapToObj(i -> {
                    ProjectLocationDto projectLocationDto = new ProjectLocationDto();
                    projectLocationDto.setProjectLocationId(i * 1000);
                    return projectLocationDto;
                })
                .collect(Collectors.toList());

        when(payrollInputDao.saveOrUpdatePayrollInput(any(), anyInt())).thenReturn(new PayrollInput());
        when(projectLocationService.getProjectWorkLocationComboList(anyInt(), anyInt())).thenReturn(projectLocationDtoList);
        when(projectLocationDao.isLocationAvailable(anyInt(), anyInt(), anyInt())).thenReturn(1);
        when(projectLocationService.projectLocationValidations(any(), anyInt())).thenReturn(ApplicationConstants.EMPTY_STRING);
        when(projectLocationDao.getProjectLocationId(anyInt(), anyString(), anyInt())).thenReturn(null);

        ProjectLocationDataDto projectLocationDataDto = getProjectLocationDataDto(1, null, null);
        mockMvc.perform(post("/fmsController/saveOrUpdateProjectLocation")
                        .content(objectMapper.writeValueAsBytes(projectLocationDataDto))
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].message").value("Maximum 4 active Project Locations are allowed for a project."));

        verify(projectLocationService, never()).saveOrUpdateProjectLocation(any());
    }

    @Test
    void saveOrUpdateProjectLocation_deletingLocationToProjectWithMaxAmountOfLocations() throws Exception {
        int initialId = 1000;
        int limit = 4;
        List<ProjectLocationDto> projectLocationDtoList = IntStream
                .range(initialId, initialId + limit)
                .mapToObj(i -> {
                    ProjectLocationDto projectLocationDto = new ProjectLocationDto();
                    projectLocationDto.setProjectLocationId(i * 1000);
                    return projectLocationDto;
                })
                .collect(Collectors.toList());

        when(payrollInputDao.saveOrUpdatePayrollInput(any(), anyInt())).thenReturn(new PayrollInput());
        when(projectLocationDao.isProjectLocationAvaliable(anyInt(), anyInt())).thenReturn(1);
        when(projectLocationDao.IsProjectLocationInUse(anyInt(), anyInt())).thenReturn(0);

        ProjectLocationDataDto projectLocationDataDto = getProjectLocationDataDto(null, projectLocationDtoList.get(0).getProjectLocationId(), 1);
        mockMvc.perform(post("/fmsController/saveOrUpdateProjectLocation")
                        .content(objectMapper.writeValueAsBytes(projectLocationDataDto))
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].message").value("Project Location Deleted Succesfully"));

        verify(projectLocationService, never()).saveOrUpdateProjectLocation(any());
    }


    @Test
    void getArrivalMethodDetails_validParams_returnsSuccessResponse() throws Exception {
        Map<String, Object> requestParams = new HashMap<>();
        requestParams.put("source", "CAPSPAY");
        requestParams.put("userId", 123);

        List<ArrivalMethodDto> arrivalMethods = Arrays.asList(new ArrivalMethodDto(), new ArrivalMethodDto());
        when(batchService.getArrivalMethodComboList()).thenReturn(arrivalMethods);



        mockMvc.perform(post("/externalController/getArrivalMethodDetails")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(requestParams)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.isSuccess").value(1))
                .andExpect(jsonPath("$.message").value("Arrival Method Details retrieved successfully"))
                .andExpect(jsonPath("$.paymentTypes", hasSize(2)));
    }



    @Test
    void getArrivalMethodDetails_invalidSource_returnsErrorResponse() throws Exception {
        Map<String, Object> requestParams = new HashMap<>();
        requestParams.put("source", "invalidSource");
        requestParams.put("userId", 123);

        mockMvc.perform(post("/externalController/getArrivalMethodDetails")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(requestParams)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.isSuccess").value(0))
                .andExpect(jsonPath("$.message").value("Invalid Source"));
    }

    //fixing this one
    @Test
    void getArrivalMethodDetails_noArrivalMethods_returnsEmptyResponse() throws Exception {
        Map<String, Object> requestParams = new HashMap<>();
        requestParams.put("source", "CAPSPAY");
        requestParams.put("userId", 123);

        when(batchService.getArrivalMethodComboList()).thenReturn(Collections.emptyList());

        mockMvc.perform(post("/externalController/getArrivalMethodDetails")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(requestParams)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.isSuccess").value(0))
                .andExpect(jsonPath("$.message").value("No Arrival Method Details found"));
    }

    @Test
    void getArrivalMethodDetails_exceptionDuringProcessing_returnsErrorResponse() throws Exception {
        Map<String, Object> requestParams = new HashMap<>();
        requestParams.put("source", "CAPSPAY");
        requestParams.put("userId", 123);

        when(batchService.getArrivalMethodComboList()).thenThrow(new RuntimeException("exception Unexpected error"));

        mockMvc.perform(post("/externalController/getArrivalMethodDetails")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(requestParams)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.isSuccess").value(0))
                .andExpect(jsonPath("$.message").value("Internal Server Error"));

        verify(commonDao).saveAPILog(eq("getAllPaymentTypes"), eq("Exception"), anyString(), eq("123"));
    }

    private static ProjectLocationDataDto getProjectLocationDataDto(Integer locationId, Integer projectLocationId, Integer isDeleted) {
        List<LocationDto> locationDtoList = new ArrayList<>();
        LocationDto locationDto = getLocationDto(locationId, projectLocationId, isDeleted);
        locationDtoList.add(locationDto);

        ProjectLocationDataDto projectLocationDataDto = new ProjectLocationDataDto();
        projectLocationDataDto.setSource("CapsPayOne");
        projectLocationDataDto.setProjectId(1);
        projectLocationDataDto.setUpdateUser(999);
        projectLocationDataDto.setLocationList(locationDtoList);
        return projectLocationDataDto;
    }

    private static LocationDto getLocationDto(Integer locationId, Integer projectLocationId, Integer isDeleted) {
        LocationDto locationDto = new LocationDto();
        locationDto.setLocationId(locationId);
        locationDto.setCountry("US");
        locationDto.setZip("92069");
        locationDto.setProjectLocationId(projectLocationId);
        locationDto.setDeleted(isDeleted);
        return locationDto;
    }

}