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
import com.capspay.dto.eor.*;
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
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.Mockito;
import org.mockito.Spy;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.env.Environment;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import java.text.SimpleDateFormat;
import java.util.*;
import java.util.stream.Collectors;
import java.util.stream.IntStream;

import static org.hamcrest.Matchers.hasSize;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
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

    @Spy
    private CommonUtil commonUtil;

    private static final String GET_EOR_RECORD_LIST_ENDPOINT = "/externalController/getEorRecordList";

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

    @Test
    public void testGetEorRecordList_validRequest_withData() throws Exception {
        EorRecordDto record = new EorRecordDto();
        record.setTotalRecords(100);
        List<EorRecordDto> mockList = Collections.singletonList(record);

        Mockito.when(projectService.getEorRecordList(Mockito.any(EorSearchRequestDto.class)))
                .thenReturn(mockList);

        mockMvc.perform(get(GET_EOR_RECORD_LIST_ENDPOINT)
                        .param("clientId", "1")
                        .param("projectId", "2")
                        .param("search", "test@example.com")
                        .param("page", "2")
                        .param("pageSize", "10"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("EOR Records retrieved successfully"))
                .andExpect(jsonPath("$.data").isArray())
                .andExpect(jsonPath("$.pagination.totalRecords").value(100))
                .andExpect(jsonPath("$.pagination.page").value(2))
                .andExpect(jsonPath("$.pagination.pageSize").value(10))
                .andExpect(jsonPath("$.pagination.totalPages").value(10));
    }

    @Test
    public void testGetEorRecordList_validRequest_noData() throws Exception {
        Mockito.when(projectService.getEorRecordList(Mockito.any(EorSearchRequestDto.class)))
                .thenReturn(Collections.emptyList());

        mockMvc.perform(get(GET_EOR_RECORD_LIST_ENDPOINT)
                        .param("clientId", "1")
                        .param("projectId", "")
                        .param("search", "")
                        .param("page", "1")
                        .param("pageSize", "25"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("No EOR Records found for this combination."))
                .andExpect(jsonPath("$.data").isEmpty());
    }

    @Test
    public void testGetEorRecordList_invalidClientId() throws Exception {
        mockMvc.perform(get(GET_EOR_RECORD_LIST_ENDPOINT)
                        .param("clientId", "0"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("Invalid request parameters"));
    }

    @Test
    public void testGetEorRecordList_serviceThrowsException() throws Exception {
        Mockito.when(projectService.getEorRecordList(Mockito.any(EorSearchRequestDto.class)))
                .thenThrow(new RuntimeException("Database connection failed"));

        mockMvc.perform(get(GET_EOR_RECORD_LIST_ENDPOINT)
                        .param("clientId", "1")
                        .param("page", "1")
                        .param("pageSize", "25"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("Database connection failed"));
    }

    @Test
    public void testGetSearchEmployeeDetailsByParams2_successSingleEmployee() throws Exception {
        SearchEmployeeDetailsDto searchDto = new SearchEmployeeDetailsDto();
        searchDto.setSsn("123456789");
        searchDto.setEorId(1);
        searchDto.setEmployeeTypeId(1);

        EorEmployeeDetailedDataDto employeeDto = new EorEmployeeDetailedDataDto();
        employeeDto.setEorId(1);
        employeeDto.setEorEmployeeId(100);
        employeeDto.setFirstName("John");
        employeeDto.setLastName("Doe");
        String expectedUpdateDateTimeString = "2025-08-21 10:30:45";
        SimpleDateFormat simpleDateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
        simpleDateFormat.setTimeZone(TimeZone.getTimeZone("UTC"));
        employeeDto.setUpdateDatetime(simpleDateFormat.parse(expectedUpdateDateTimeString));

        List<EorEmployeeDetailedDataDto> employeeList = Collections.singletonList(employeeDto);

        EorEmployeeMappingDataDto eorEmployeeMappingDataDto = new EorEmployeeMappingDataDto();
        eorEmployeeMappingDataDto.setEorEmployeeId(1);

        when(eorEmployeeService.getEorEmployeeMappingData(anyString(), anyInt(), anyInt())).thenReturn(eorEmployeeMappingDataDto);
        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(anyInt(), anyInt()))
                .thenReturn(employeeList);

        mockMvc.perform(post("/externalController/v2/getSearchEmployeeDetailsByParams")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(searchDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.isSuccess").value(1))
                .andExpect(jsonPath("$.message").value("Eor Employee Data retrieved successfully"))
                .andExpect(jsonPath("$.eorEmployeeData.eorId").value(1))
                .andExpect(jsonPath("$.eorEmployeeData.eorEmployeeId").value(100))
                .andExpect(jsonPath("$.eorEmployeeData.updateDatetime").value(expectedUpdateDateTimeString));
    }

    @Test
    public void testGetSearchEmployeeDetailsByParams2_successMultipleRecordsSameEmployee() throws Exception {
        int eorEmployeeId = 100;
        SearchEmployeeDetailsDto searchDto = new SearchEmployeeDetailsDto();
        searchDto.setSsn("123456789");
        searchDto.setEorId(1);
        searchDto.setEmployeeTypeId(1);

        EorEmployeeDetailedDataDto employeeDto1 = new EorEmployeeDetailedDataDto();
        employeeDto1.setEorEmployeeId(eorEmployeeId);
        EorEmployeeDetailedDataDto employeeDto2 = new EorEmployeeDetailedDataDto();
        employeeDto2.setEorEmployeeId(eorEmployeeId);

        List<EorEmployeeDetailedDataDto> employeeList = Arrays.asList(employeeDto1, employeeDto2);

        EorEmployeeMappingDataDto eorEmployeeMappingDataDto = new EorEmployeeMappingDataDto();
        eorEmployeeMappingDataDto.setEorEmployeeId(1);

        when(eorEmployeeService.getEorEmployeeMappingData(anyString(), anyInt(), anyInt())).thenReturn(eorEmployeeMappingDataDto);
        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(anyInt(), anyInt()))
                .thenReturn(employeeList);

        mockMvc.perform(post("/externalController/v2/getSearchEmployeeDetailsByParams")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(searchDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.isSuccess").value(1))
                .andExpect(jsonPath("$.message").value("Eor Employee Data retrieved successfully"));
    }

    @Test
    public void testGetSearchEmployeeDetailsByParams2_multipleDifferentEmployees() throws Exception {
        SearchEmployeeDetailsDto searchDto = new SearchEmployeeDetailsDto();
        searchDto.setSsn("123456789");
        searchDto.setEorId(1);
        searchDto.setEmployeeTypeId(1);

        EorEmployeeDetailedDataDto employeeDto1 = new EorEmployeeDetailedDataDto();
        employeeDto1.setEorEmployeeId(100);
        EorEmployeeDetailedDataDto employeeDto2 = new EorEmployeeDetailedDataDto();
        employeeDto2.setEorEmployeeId(200);

        List<EorEmployeeDetailedDataDto> employeeList = Arrays.asList(employeeDto1, employeeDto2);

        EorEmployeeMappingDataDto eorEmployeeMappingDataDto = new EorEmployeeMappingDataDto();
        eorEmployeeMappingDataDto.setEorEmployeeId(1);

        when(eorEmployeeService.getEorEmployeeMappingData(anyString(), anyInt(), anyInt())).thenReturn(eorEmployeeMappingDataDto);
        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(anyInt(), anyInt()))
                .thenReturn(employeeList);

        mockMvc.perform(post("/externalController/v2/getSearchEmployeeDetailsByParams")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(searchDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.isSuccess").value(0))
                .andExpect(jsonPath("$.message").value("Multiple Eor Employee Data found for this combination"));
    }

    @Test
    public void testGetSearchEmployeeDetailsByParams2_noDataFound() throws Exception {
        SearchEmployeeDetailsDto searchDto = new SearchEmployeeDetailsDto();
        searchDto.setSsn("123456789");
        searchDto.setEorId(1);
        searchDto.setEmployeeTypeId(1);

        EorEmployeeMappingDataDto eorEmployeeMappingDataDto = new EorEmployeeMappingDataDto();
        eorEmployeeMappingDataDto.setEorEmployeeId(1);

        when(eorEmployeeService.getEorEmployeeMappingData(anyString(), anyInt(), anyInt())).thenReturn(eorEmployeeMappingDataDto);
        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(anyInt(), anyInt()))
                .thenReturn(Collections.emptyList());

        mockMvc.perform(post("/externalController/v2/getSearchEmployeeDetailsByParams")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(searchDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.isSuccess").value(0))
                .andExpect(jsonPath("$.message").value("No Eor Employee Data found for this combination"));
    }

    @Test
    public void testGetSearchEmployeeDetailsByParams2_nullDataReturned() throws Exception {
        SearchEmployeeDetailsDto searchDto = new SearchEmployeeDetailsDto();
        searchDto.setSsn("123456789");
        searchDto.setEorId(1);
        searchDto.setEmployeeTypeId(1);

        EorEmployeeMappingDataDto eorEmployeeMappingDataDto = new EorEmployeeMappingDataDto();
        eorEmployeeMappingDataDto.setEorEmployeeId(1);

        when(eorEmployeeService.getEorEmployeeMappingData(anyString(), anyInt(), anyInt())).thenReturn(eorEmployeeMappingDataDto);
        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(anyInt(), anyInt()))
                .thenReturn(null);

        mockMvc.perform(post("/externalController/v2/getSearchEmployeeDetailsByParams")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(searchDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.isSuccess").value(0))
                .andExpect(jsonPath("$.message").value("No Eor Employee Data found for this combination"));
    }

    @Test
    public void testGetSearchEmployeeDetailsByParams2_serviceThrowsException() throws Exception {
        SearchEmployeeDetailsDto searchDto = new SearchEmployeeDetailsDto();
        searchDto.setSsn("123456789");
        searchDto.setEorId(1);
        searchDto.setEmployeeTypeId(1);

        EorEmployeeMappingDataDto eorEmployeeMappingDataDto = new EorEmployeeMappingDataDto();
        eorEmployeeMappingDataDto.setEorEmployeeId(1);

        when(eorEmployeeService.getEorEmployeeMappingData(anyString(), anyInt(), anyInt())).thenReturn(eorEmployeeMappingDataDto);
        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("Database error"));

        mockMvc.perform(post("/externalController/v2/getSearchEmployeeDetailsByParams")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(searchDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.isSuccess").value(0))
                .andExpect(jsonPath("$.message").value("Database error"));
    }

    @Test
    public void testGetSearchEmployeeDetailsByParams2_serviceThrowsExceptionWithNullMessage() throws Exception {
        SearchEmployeeDetailsDto searchDto = new SearchEmployeeDetailsDto();
        searchDto.setSsn("123456789");
        searchDto.setEorId(1);
        searchDto.setEmployeeTypeId(1);

        EorEmployeeMappingDataDto eorEmployeeMappingDataDto = new EorEmployeeMappingDataDto();
        eorEmployeeMappingDataDto.setEorEmployeeId(1);

        when(eorEmployeeService.getEorEmployeeMappingData(anyString(), anyInt(), anyInt())).thenReturn(eorEmployeeMappingDataDto);
        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(anyInt(), anyInt()))
                .thenThrow(new RuntimeException());

        mockMvc.perform(post("/externalController/v2/getSearchEmployeeDetailsByParams")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(searchDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.isSuccess").value(0))
                .andExpect(jsonPath("$.message").value("No Eor Employee Data found for this combination"));
    }

    @Test
    public void testGetSearchEmployeeDetailsByParams2_serviceThrowsExceptionContainingException() throws Exception {
        SearchEmployeeDetailsDto searchDto = new SearchEmployeeDetailsDto();
        searchDto.setSsn("123456789");
        searchDto.setEorId(1);
        searchDto.setEmployeeTypeId(1);

        EorEmployeeMappingDataDto eorEmployeeMappingDataDto = new EorEmployeeMappingDataDto();
        eorEmployeeMappingDataDto.setEorEmployeeId(1);

        when(eorEmployeeService.getEorEmployeeMappingData(anyString(), anyInt(), anyInt())).thenReturn(eorEmployeeMappingDataDto);
        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(anyInt(), anyInt()))
                .thenThrow(new RuntimeException("SQL Exception occurred"));

        mockMvc.perform(post("/externalController/v2/getSearchEmployeeDetailsByParams")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(searchDto)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.isSuccess").value(0))
                .andExpect(jsonPath("$.message").value("Internal Server Error"));
    }


    @Test
    public void testGetEorRecord_Success() throws Exception {
        // Arrange
        Integer eorId = 1;
        Integer eorEmployeeId = 123;

        EorEmployeeDetailedDataDto mockEmployeeData = new EorEmployeeDetailedDataDto();
        mockEmployeeData.setEorEmployeeId(eorEmployeeId);
        mockEmployeeData.setFirstName("John");
        mockEmployeeData.setLastName("Doe");

        List<EorEmployeeDetailedDataDto> mockResults = Collections.singletonList(mockEmployeeData);

        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId))
                .thenReturn(mockResults);

        // Act & Assert
        mockMvc.perform(get("/externalController/getEorRecord")
                        .param("eorId", eorId.toString())
                        .param("eorEmployeeId", eorEmployeeId.toString())
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Eor Employee Data retrieved successfully"))
                .andExpect(jsonPath("$.data.eorEmployeeId").value(eorEmployeeId))
                .andExpect(jsonPath("$.data.firstName").value("John"))
                .andExpect(jsonPath("$.data.lastName").value("Doe"));

        verify(eorEmployeeDataFacade).getEorEmployeeDetailedData(eorId, eorEmployeeId);
    }

    @Test
    public void testGetEorRecord_NoDataFound() throws Exception {
        // Arrange
        Integer eorId = 1;
        Integer eorEmployeeId = 123;

        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId))
                .thenReturn(Collections.emptyList());

        // Act & Assert
        mockMvc.perform(get("/externalController/getEorRecord")
                        .param("eorId", eorId.toString())
                        .param("eorEmployeeId", eorEmployeeId.toString())
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("No Eor Employee Data found for this combination"))
                .andExpect(jsonPath("$.data").doesNotExist());

        verify(eorEmployeeDataFacade).getEorEmployeeDetailedData(eorId, eorEmployeeId);
    }

    @Test
    public void testGetEorRecord_NullDataReturned() throws Exception {
        // Arrange
        Integer eorId = 1;
        Integer eorEmployeeId = 123;

        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId))
                .thenReturn(null);

        // Act & Assert
        mockMvc.perform(get("/externalController/getEorRecord")
                        .param("eorId", eorId.toString())
                        .param("eorEmployeeId", eorEmployeeId.toString())
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("No Eor Employee Data found for this combination"))
                .andExpect(jsonPath("$.data").doesNotExist());

        verify(eorEmployeeDataFacade).getEorEmployeeDetailedData(eorId, eorEmployeeId);
    }

    @Test
    public void testGetEorRecord_MultipleEmployeeIds() throws Exception {
        // Arrange
        Integer eorId = 1;
        Integer eorEmployeeId1 = 123;
        Integer eorEmployeeId2 = 456;

        EorEmployeeDetailedDataDto mockEmployeeData1 = new EorEmployeeDetailedDataDto();
        mockEmployeeData1.setEorEmployeeId(eorEmployeeId1);
        mockEmployeeData1.setFirstName("John");

        EorEmployeeDetailedDataDto mockEmployeeData2 = new EorEmployeeDetailedDataDto();
        mockEmployeeData2.setEorEmployeeId(eorEmployeeId2);
        mockEmployeeData2.setFirstName("Jane");

        List<EorEmployeeDetailedDataDto> mockResults = Arrays.asList(mockEmployeeData1, mockEmployeeData2);

        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId1))
                .thenReturn(mockResults);

        // Act & Assert
        mockMvc.perform(get("/externalController/getEorRecord")
                        .param("eorId", eorId.toString())
                        .param("eorEmployeeId", eorEmployeeId1.toString())
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("Multiple Eor Employee Data found for this combination"))
                .andExpect(jsonPath("$.data").doesNotExist());

        verify(eorEmployeeDataFacade).getEorEmployeeDetailedData(eorId, eorEmployeeId1);
    }

    @Test
    public void testGetEorRecord_SingleEmployeeIdMultipleRecords() throws Exception {
        // Arrange
        Integer eorId = 1;
        Integer eorEmployeeId = 123;

        EorEmployeeDetailedDataDto mockEmployeeData1 = new EorEmployeeDetailedDataDto();
        mockEmployeeData1.setEorEmployeeId(eorEmployeeId);
        mockEmployeeData1.setFirstName("John");

        EorEmployeeDetailedDataDto mockEmployeeData2 = new EorEmployeeDetailedDataDto();
        mockEmployeeData2.setEorEmployeeId(eorEmployeeId);
        mockEmployeeData2.setFirstName("John");

        List<EorEmployeeDetailedDataDto> mockResults = Arrays.asList(mockEmployeeData1, mockEmployeeData2);

        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId))
                .thenReturn(mockResults);

        // Act & Assert
        mockMvc.perform(get("/externalController/getEorRecord")
                        .param("eorId", eorId.toString())
                        .param("eorEmployeeId", eorEmployeeId.toString())
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.message").value("Eor Employee Data retrieved successfully"))
                .andExpect(jsonPath("$.data.eorEmployeeId").value(eorEmployeeId))
                .andExpect(jsonPath("$.data.firstName").value("John"));

        verify(eorEmployeeDataFacade).getEorEmployeeDetailedData(eorId, eorEmployeeId);
    }

    @Test
    public void testGetEorRecord_MissingEorId() throws Exception {
        // Act & Assert
        mockMvc.perform(get("/externalController/getEorRecord")
                        .param("eorEmployeeId", "123")
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isBadRequest());

        verifyNoInteractions(eorEmployeeDataFacade);
    }

    @Test
    public void testGetEorRecord_MissingEorEmployeeId() throws Exception {
        // Act & Assert
        mockMvc.perform(get("/externalController/getEorRecord")
                        .param("eorId", "1")
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isBadRequest());

        verifyNoInteractions(eorEmployeeDataFacade);
    }

    @Test
    public void testGetEorRecord_BothParametersMissing() throws Exception {
        // Act & Assert
        mockMvc.perform(get("/externalController/getEorRecord")
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isBadRequest());

        verifyNoInteractions(eorEmployeeDataFacade);
    }

    @Test
    public void testGetEorRecord_InvalidEorId_Zero() throws Exception {
        // Act & Assert
        mockMvc.perform(get("/externalController/getEorRecord")
                        .param("eorId", "0")
                        .param("eorEmployeeId", "123")
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$").value("Invalid request parameters"));

        verifyNoInteractions(eorEmployeeDataFacade);
    }

    @Test
    public void testGetEorRecord_InvalidEorEmployeeId_Zero() throws Exception {
        // Act & Assert
        mockMvc.perform(get("/externalController/getEorRecord")
                        .param("eorId", "1")
                        .param("eorEmployeeId", "0")
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$").value("Invalid request parameters"));

        verifyNoInteractions(eorEmployeeDataFacade);
    }

    @Test
    public void testGetEorRecord_ServiceException() throws Exception {
        // Arrange
        Integer eorId = 1;
        Integer eorEmployeeId = 123;

        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId))
                .thenThrow(new RuntimeException("Database connection failed"));

        // Act & Assert
        mockMvc.perform(get("/externalController/getEorRecord")
                        .param("eorId", eorId.toString())
                        .param("eorEmployeeId", eorEmployeeId.toString())
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("Database connection failed"));

        verify(eorEmployeeDataFacade).getEorEmployeeDetailedData(eorId, eorEmployeeId);
        verify(commonDao).saveAPILog(eq("getEorRecord"), eq("Exception"), anyString(), isNull());
    }

    @Test
    public void testGetEorRecord_ServiceExceptionWithNullMessage() throws Exception {
        // Arrange
        Integer eorId = 1;
        Integer eorEmployeeId = 123;

        RuntimeException exception = new RuntimeException();
        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId))
                .thenThrow(exception);

        // Act & Assert
        mockMvc.perform(get("/externalController/getEorRecord")
                        .param("eorId", eorId.toString())
                        .param("eorEmployeeId", eorEmployeeId.toString())
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("No Eor Employee Data found for this combination"));

        verify(eorEmployeeDataFacade).getEorEmployeeDetailedData(eorId, eorEmployeeId);
        verify(commonDao).saveAPILog(eq("getEorRecord"), eq("Exception"), anyString(), isNull());
    }

    @Test
    public void testGetEorRecord_ServiceExceptionContainingExceptionKeyword() throws Exception {
        // Arrange
        Integer eorId = 1;
        Integer eorEmployeeId = 123;

        when(eorEmployeeDataFacade.getEorEmployeeDetailedData(eorId, eorEmployeeId))
                .thenThrow(new RuntimeException("SQL Exception occurred"));

        // Act & Assert
        mockMvc.perform(get("/externalController/getEorRecord")
                        .param("eorId", eorId.toString())
                        .param("eorEmployeeId", eorEmployeeId.toString())
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message").value("Internal Server Error"));

        verify(eorEmployeeDataFacade).getEorEmployeeDetailedData(eorId, eorEmployeeId);
        verify(commonDao).saveAPILog(eq("getEorRecord"), eq("Exception"), anyString(), isNull());
    }

    @Test
    public void testGetEorRecord_InvalidParameterFormat() throws Exception {
        // Act & Assert
        mockMvc.perform(get("/externalController/getEorRecord")
                        .param("eorId", "invalid")
                        .param("eorEmployeeId", "123")
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isBadRequest());

        verifyNoInteractions(eorEmployeeDataFacade);
    }
}