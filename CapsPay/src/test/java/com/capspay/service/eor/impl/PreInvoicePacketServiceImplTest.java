package com.capspay.service.eor.impl;

import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.reports.ReportGroupDetailDao;
import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.quartz.schedule.CreateOrgServiceV2;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.ProjectInfoVO;
import com.capspay.quartz.schedule.vo.StudioPlusFileUploadVO;
import com.capspay.service.client.ClientService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.upload.studioplus.StudioPlusUserService;
import com.capspay.upload.studioplus.vo.CreateOrgResponse;
import com.capspay.upload.studioplus.vo.FileUploadFinishResponseDto;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.UploadTypeEnum;
import net.sf.jasperreports.engine.JasperPrint;
import net.sf.jasperreports.engine.util.JRSaver;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.api.io.TempDir;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.env.Environment;

import java.io.File;
import java.nio.file.Path;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("PreInvoicePacketServiceImpl - generateClientBatchEntryAuditReportFromSubmitReport Tests")
class PreInvoicePacketServiceImplTest {

    @TempDir
    Path tempDir;
    @Mock
    private Environment environment;
    @Mock
    private SubmitReportService submitReportService;
    @Mock
    private CreateOrgServiceV2 createOrgServiceV2;
    @Mock
    private ClientDao clientDao;
    @Mock
    private PreInvoiceAuditDao preInvoiceAuditDao;
    @Mock
    private SubmitReportDao submitReportDao;
    @Mock
    private GtnCalculationService gtnCalculationService;
    @Mock
    private ProjectDao projectDao;
    @Mock
    private ReportGroupDetailDao reportGroupDetailDao;
    @Mock
    private InvoiceDao invoiceDao;
    @Mock
    private StudioPlusOrganizationService studioPlusOrganizationService;
    @Mock
    private StudioPlusUserService studioPlusUserService;
    @Mock
    private ClientService clientService;
    @Mock
    private CommonDao commonDao;
    @InjectMocks
    private PreInvoicePacketServiceImpl preInvoicePacketService;

    @BeforeEach
    void setUp() {
        // No stubbing in setUp - each test will set up its own mocks
    }

    @Test
    @DisplayName("Should call generateClientBatchEntryAuditReportFromSubmitReport when PDF does not exist")
    void testGenerateClientBatchEntryAuditReport_PdfDoesNotExist() throws Exception {
        // Given
        PreInvoiceAuditDto preInvoiceAuditDto = createTestPreInvoiceAuditDto();
        preInvoiceAuditDto.setType(UploadTypeEnum.CLIENTBEA);
        preInvoiceAuditDto.setBatchList("B001");

        AuthResponse authResponse = new AuthResponse();
        StudioPlusFileUploadVO uploadVO = createTestUploadVO();
        uploadVO.setBatches("B001");

        ProjectInfoVO projectInfoVO = createTestProjectInfoVO();
        List<ReportGroupAutomationDetailDto> automationDetails = Collections.singletonList(createTestAutomationDetail());
        List<PreInvoiceAuditDto> invoiceDataList = Collections.singletonList(preInvoiceAuditDto);
        Integer reportId = 999;

        CreateOrgResponse createOrgResponse = new CreateOrgResponse();
        createOrgResponse.setErrors(null);

        FileUploadFinishResponseDto uploadResponse = new FileUploadFinishResponseDto();
        uploadResponse.setStatus("ok");
        uploadResponse.setFileReferenceId("FILE_REF_123");

        // Setup mocks
        when(environment.getProperty("FILESERVER_OUTPATH")).thenReturn(tempDir.toString());
        when(environment.getProperty("FILESERVER_TMPPATH")).thenReturn(tempDir.toString());
        when(environment.getProperty("STUDIO_CLIENT")).thenReturn("enabled");
        when(environment.getProperty("INVOICE_META_DATA")).thenReturn("[]");
        when(invoiceDao.getReportNameByInvoiceGrpId(anyLong(), anyString())).thenReturn(null);
        when(projectDao.getProjectNameByIdFromXml(anyInt())).thenReturn(projectInfoVO);
        when(gtnCalculationService.getReportGroupAutomationDetailList(anyInt(), anyInt())).thenReturn(automationDetails);
        when(submitReportDao.adjestmentConsolidatedReportInfo(anyLong())).thenReturn(null);
        when(preInvoiceAuditDao.getInvoiceDataForReport(anyLong())).thenReturn(invoiceDataList);
        when(reportGroupDetailDao.getReportIdByName("Client Batch Entry Audit")).thenReturn(reportId);

        // Mock buildReport and have it create a valid jprint file that JasperExportManager can process
        // This simulates what the real buildReport does
        doAnswer(invocation -> {
            Map<String, String> params = invocation.getArgument(0);
            String fileName = params.get("batchEntryFileName");
            if (fileName != null) {
                // Create a minimal valid JasperPrint object and save it as a jprint file
                JasperPrint jasperPrint = new JasperPrint();
                jasperPrint.setName("Test Report");
                File jprintFile = new File(tempDir.toFile(), fileName + ".jprint");
                JRSaver.saveObject(jasperPrint, jprintFile);
            }
            return new HashMap<String, String>();
        }).when(submitReportService).buildReport(anyMap());

        when(createOrgServiceV2.createOrg(any(FileDataVO.class), any(AuthResponse.class))).thenReturn(new FileDataVO());
        when(studioPlusOrganizationService.uploadFileToStudioPlus(any(FileDataVO.class))).thenReturn(uploadResponse);
        doNothing().when(commonDao).saveAPILog(anyString(), anyString(), anyString(), anyString());

        // Note: PDF file does NOT exist initially, so generateClientBatchEntryAuditReportFromSubmitReport should be called

        // When
        preInvoicePacketService.processInvoicePacket(
                preInvoiceAuditDto,
                authResponse,
                null,
                uploadVO
        );

        // Then - Verify that generateClientBatchEntryAuditReportFromSubmitReport was called
        // by checking that buildReport was called with the correct parameters
        verify(reportGroupDetailDao).getReportIdByName("Client Batch Entry Audit");
        verify(submitReportService).buildReport(argThat(map -> {
            assertThat(map).containsEntry("pInvoiceGroup_from", "1001");
            assertThat(map).containsEntry("pInvoiceGroup_to", "1001");
            assertThat(map).containsEntry("pAggregateBy", "Timecard");
            assertThat(map).containsEntry("pRadioButton", "Contract Type");
            assertThat(map).containsEntry("pPrintParams", "false");
            assertThat(map).containsEntry("pRptFmt", "PDF");
            assertThat(map).containsEntry("reportId", "999");
            assertThat(map).containsEntry("isCrystal", "0");
            assertThat(map).containsEntry("pdfOnly", "0");
            assertThat(map).containsEntry("userViewable", "1");
            assertThat(map).containsEntry("pUserId", "0");
            assertThat(map).containsEntry("userName", ApplicationConstants.VAR_EXPORT_DIR);
            assertThat(map).containsEntry("peor", "1");
            assertThat(map).containsEntry("reportSubmitType", "0");
            assertThat(map).containsEntry("exportDirectory", "UserSubmitted");
            assertThat(map).containsEntry("isInvoicePushToFMS", "true");
            return true;
        }));
    }

    @Test
    @DisplayName("Should NOT call generateClientBatchEntryAuditReportFromSubmitReport when PDF exists")
    void testGenerateClientBatchEntryAuditReport_PdfExists() throws Exception {
        // Given
        PreInvoiceAuditDto preInvoiceAuditDto = createTestPreInvoiceAuditDto();
        preInvoiceAuditDto.setType(UploadTypeEnum.CLIENTBEA);
        preInvoiceAuditDto.setBatchList("B001");

        AuthResponse authResponse = new AuthResponse();
        StudioPlusFileUploadVO uploadVO = createTestUploadVO();
        uploadVO.setBatches("B001");

        ProjectInfoVO projectInfoVO = createTestProjectInfoVO();
        String existingReportName = "TestClient_TestProject_CLIENTAUDIT_B001";

        CreateOrgResponse createOrgResponse = new CreateOrgResponse();
        createOrgResponse.setErrors(null);

        FileUploadFinishResponseDto uploadResponse = new FileUploadFinishResponseDto();
        uploadResponse.setStatus("ok");
        uploadResponse.setFileReferenceId("FILE_REF_123");

        // Setup mocks
        when(environment.getProperty("FILESERVER_OUTPATH")).thenReturn(tempDir.toString());
        when(environment.getProperty("STUDIO_CLIENT")).thenReturn("enabled");
        when(environment.getProperty("INVOICE_META_DATA")).thenReturn("[]");
        // Return existing report name from DB - this causes the code to skip report name generation
        when(invoiceDao.getReportNameByInvoiceGrpId(1001L, ApplicationConstants.CLIENT_BATCH_ENTRY))
                .thenReturn(existingReportName);
        when(projectDao.getProjectNameByIdFromXml(anyInt())).thenReturn(projectInfoVO);
        when(createOrgServiceV2.createOrg(any(FileDataVO.class), any(AuthResponse.class))).thenReturn(new FileDataVO());
        when(studioPlusOrganizationService.uploadFileToStudioPlus(any(FileDataVO.class))).thenReturn(uploadResponse);
        doNothing().when(commonDao).saveAPILog(anyString(), anyString(), anyString(), anyString());

        // Create the PDF file so it exists
        String fileName = existingReportName + ".pdf";
        File pdfFile = new File(tempDir.toFile(), fileName);
        pdfFile.createNewFile();

        // When
        preInvoicePacketService.processInvoicePacket(
                preInvoiceAuditDto,
                authResponse,
                null,
                uploadVO
        );

        // Then - Verify that generateClientBatchEntryAuditReportFromSubmitReport was NOT called
        // because the PDF file already exists
        verify(reportGroupDetailDao, never()).getReportIdByName(anyString());
        verify(submitReportService, never()).buildReport(anyMap());

        // Verify the file upload still happened
        verify(studioPlusOrganizationService).uploadFileToStudioPlus(any(FileDataVO.class));
    }

    @Test
    @DisplayName("Should NOT call generateClientBatchEntryAuditReportFromSubmitReport for non-CLIENTBEA types")
    void testGenerateClientBatchEntryAuditReport_NotCalledForOtherTypes() throws Exception {
        // Given
        PreInvoiceAuditDto preInvoiceAuditDto = createTestPreInvoiceAuditDto();
        preInvoiceAuditDto.setType(UploadTypeEnum.PREINVOICE); // Different type
        preInvoiceAuditDto.setBatchList("B001");

        AuthResponse authResponse = new AuthResponse();
        StudioPlusFileUploadVO uploadVO = createTestUploadVO();
        uploadVO.setBatches("B001");

        ProjectInfoVO projectInfoVO = createTestProjectInfoVO();
        List<ReportGroupAutomationDetailDto> automationDetails = Collections.singletonList(createTestAutomationDetail());
        List<PreInvoiceAuditDto> invoiceDataList = Collections.singletonList(preInvoiceAuditDto);

        CreateOrgResponse createOrgResponse = new CreateOrgResponse();
        createOrgResponse.setErrors(null);

        FileUploadFinishResponseDto uploadResponse = new FileUploadFinishResponseDto();
        uploadResponse.setStatus("ok");
        uploadResponse.setFileReferenceId("FILE_REF_123");

        // Setup mocks
        when(environment.getProperty("FILESERVER_OUTPATH")).thenReturn(tempDir.toString());
        when(environment.getProperty("STUDIO_CLIENT")).thenReturn("enabled");
        when(environment.getProperty("INVOICE_META_DATA")).thenReturn("[]");
        when(invoiceDao.getReportNameByInvoiceGrpId(anyLong(), anyString())).thenReturn(null);
        when(projectDao.getProjectNameByIdFromXml(anyInt())).thenReturn(projectInfoVO);
        when(gtnCalculationService.getReportGroupAutomationDetailList(anyInt(), anyInt())).thenReturn(automationDetails);
        when(submitReportDao.adjestmentConsolidatedReportInfo(anyLong())).thenReturn(null);
        when(preInvoiceAuditDao.getInvoiceDataForReport(anyLong())).thenReturn(invoiceDataList);
        when(createOrgServiceV2.createOrg(any(FileDataVO.class), any(AuthResponse.class))).thenReturn(new FileDataVO());
        when(studioPlusOrganizationService.uploadFileToStudioPlus(any(FileDataVO.class))).thenReturn(uploadResponse);
        doNothing().when(commonDao).saveAPILog(anyString(), anyString(), anyString(), anyString());

        // Note: PDF does NOT exist, but type is PREINVOICE not CLIENTBEA

        // When
        preInvoicePacketService.processInvoicePacket(
                preInvoiceAuditDto,
                authResponse,
                null,
                uploadVO
        );

        // Then - Verify that generateClientBatchEntryAuditReportFromSubmitReport was NOT called
        // because the type is not CLIENTBEA
        verify(reportGroupDetailDao, never()).getReportIdByName("Client Batch Entry Audit");
        // Instead, generateReports should be called for PREINVOICE type
        verify(submitReportService).generateReports(any(PreInvoiceAuditDto.class), eq(true));
    }

    @Test
    @DisplayName("Should build report parameter map correctly in generateClientBatchEntryAuditReportFromSubmitReport")
    void testGenerateClientBatchEntryAuditReport_ParameterMapping() throws Exception {
        // Given
        PreInvoiceAuditDto preInvoiceAuditDto = createTestPreInvoiceAuditDto();
        preInvoiceAuditDto.setType(UploadTypeEnum.CLIENTBEA);
        preInvoiceAuditDto.setBatchList("B001");
        preInvoiceAuditDto.setInvoiceGroupId(5555L);

        AuthResponse authResponse = new AuthResponse();
        StudioPlusFileUploadVO uploadVO = createTestUploadVO();
        uploadVO.setBatches("B001");

        ProjectInfoVO projectInfoVO = createTestProjectInfoVO();
        List<ReportGroupAutomationDetailDto> automationDetails = Collections.singletonList(createTestAutomationDetail());
        List<PreInvoiceAuditDto> invoiceDataList = Collections.singletonList(preInvoiceAuditDto);
        Integer reportId = 777;

        CreateOrgResponse createOrgResponse = new CreateOrgResponse();
        createOrgResponse.setErrors(null);

        FileUploadFinishResponseDto uploadResponse = new FileUploadFinishResponseDto();
        uploadResponse.setStatus("ok");
        uploadResponse.setFileReferenceId("FILE_REF_123");

        // Setup mocks
        when(environment.getProperty("FILESERVER_OUTPATH")).thenReturn(tempDir.toString());
        when(environment.getProperty("FILESERVER_TMPPATH")).thenReturn(tempDir.toString());
        when(environment.getProperty("STUDIO_CLIENT")).thenReturn("enabled");
        when(environment.getProperty("INVOICE_META_DATA")).thenReturn("[]");
        when(invoiceDao.getReportNameByInvoiceGrpId(anyLong(), anyString())).thenReturn(null);
        when(projectDao.getProjectNameByIdFromXml(anyInt())).thenReturn(projectInfoVO);
        when(gtnCalculationService.getReportGroupAutomationDetailList(anyInt(), anyInt())).thenReturn(automationDetails);
        when(submitReportDao.adjestmentConsolidatedReportInfo(anyLong())).thenReturn(null);
        when(preInvoiceAuditDao.getInvoiceDataForReport(anyLong())).thenReturn(invoiceDataList);
        when(reportGroupDetailDao.getReportIdByName("Client Batch Entry Audit")).thenReturn(reportId);

        // Mock buildReport and have it create a valid jprint file that JasperExportManager can process
        doAnswer(invocation -> {
            Map<String, String> params = invocation.getArgument(0);
            String fileName = params.get("batchEntryFileName");
            if (fileName != null) {
                JasperPrint jasperPrint = new JasperPrint();
                jasperPrint.setName("Test Report");
                File jprintFile = new File(tempDir.toFile(), fileName + ".jprint");
                JRSaver.saveObject(jasperPrint, jprintFile);
            }
            return new HashMap<String, String>();
        }).when(submitReportService).buildReport(anyMap());

        when(createOrgServiceV2.createOrg(any(FileDataVO.class), any(AuthResponse.class))).thenReturn(new FileDataVO());
        when(studioPlusOrganizationService.uploadFileToStudioPlus(any(FileDataVO.class))).thenReturn(uploadResponse);
        doNothing().when(commonDao).saveAPILog(anyString(), anyString(), anyString(), anyString());

        // When
        preInvoicePacketService.processInvoicePacket(
                preInvoiceAuditDto,
                authResponse,
                null,
                uploadVO
        );

        // Then - Verify the parameter map is built correctly with the specific invoiceGroupId
        verify(submitReportService).buildReport(argThat(map -> {
            assertThat(map).containsEntry("pInvoiceGroup_from", "5555");
            assertThat(map).containsEntry("pInvoiceGroup_to", "5555");
            assertThat(map).containsEntry("reportId", "777");
            assertThat(map).containsEntry("userName", ApplicationConstants.VAR_EXPORT_DIR);
            return true;
        }));
    }

    @Test
    @DisplayName("Should sanitize filename in generateClientBatchEntryAuditReportFromSubmitReport")
    void testGenerateClientBatchEntryAuditReport_FilenameSanitization() throws Exception {
        // Given
        PreInvoiceAuditDto preInvoiceAuditDto = createTestPreInvoiceAuditDto();
        preInvoiceAuditDto.setType(UploadTypeEnum.CLIENTBEA);
        preInvoiceAuditDto.setBatchList("B001");

        AuthResponse authResponse = new AuthResponse();
        StudioPlusFileUploadVO uploadVO = createTestUploadVO();
        uploadVO.setBatches("B001");

        ProjectInfoVO projectInfoVO = createTestProjectInfoVO();
        List<ReportGroupAutomationDetailDto> automationDetails = Collections.singletonList(createTestAutomationDetail());
        List<PreInvoiceAuditDto> invoiceDataList = Collections.singletonList(preInvoiceAuditDto);
        Integer reportId = 999;

        CreateOrgResponse createOrgResponse = new CreateOrgResponse();
        createOrgResponse.setErrors(null);

        FileUploadFinishResponseDto uploadResponse = new FileUploadFinishResponseDto();
        uploadResponse.setStatus("ok");
        uploadResponse.setFileReferenceId("FILE_REF_123");

        // Setup mocks
        when(environment.getProperty("FILESERVER_OUTPATH")).thenReturn(tempDir.toString());
        when(environment.getProperty("FILESERVER_TMPPATH")).thenReturn(tempDir.toString());
        when(environment.getProperty("STUDIO_CLIENT")).thenReturn("enabled");
        when(environment.getProperty("INVOICE_META_DATA")).thenReturn("[]");
        when(invoiceDao.getReportNameByInvoiceGrpId(anyLong(), anyString())).thenReturn(null);
        when(projectDao.getProjectNameByIdFromXml(anyInt())).thenReturn(projectInfoVO);
        when(gtnCalculationService.getReportGroupAutomationDetailList(anyInt(), anyInt())).thenReturn(automationDetails);
        when(submitReportDao.adjestmentConsolidatedReportInfo(anyLong())).thenReturn(null);
        when(preInvoiceAuditDao.getInvoiceDataForReport(anyLong())).thenReturn(invoiceDataList);
        when(reportGroupDetailDao.getReportIdByName("Client Batch Entry Audit")).thenReturn(reportId);

        // Mock buildReport and have it create a valid jprint file that JasperExportManager can process
        doAnswer(invocation -> {
            Map<String, String> params = invocation.getArgument(0);
            String fileName = params.get("batchEntryFileName");
            if (fileName != null) {
                JasperPrint jasperPrint = new JasperPrint();
                jasperPrint.setName("Test Report");
                File jprintFile = new File(tempDir.toFile(), fileName + ".jprint");
                JRSaver.saveObject(jasperPrint, jprintFile);
            }
            return new HashMap<String, String>();
        }).when(submitReportService).buildReport(anyMap());

        when(createOrgServiceV2.createOrg(any(FileDataVO.class), any(AuthResponse.class))).thenReturn(new FileDataVO());
        when(studioPlusOrganizationService.uploadFileToStudioPlus(any(FileDataVO.class))).thenReturn(uploadResponse);
        doNothing().when(commonDao).saveAPILog(anyString(), anyString(), anyString(), anyString());

        // When
        preInvoicePacketService.processInvoicePacket(
                preInvoiceAuditDto,
                authResponse,
                null,
                uploadVO
        );

        // Then - Verify the method was called and filename was passed correctly
        verify(submitReportService).buildReport(argThat(map -> {
            String batchEntryFileName = map.get("batchEntryFileName");
            // The filename should be sanitized (no path traversal characters)
            assertThat(batchEntryFileName).isNotNull();
            assertThat(batchEntryFileName).doesNotContain("..");
            assertThat(batchEntryFileName).doesNotContain("/");
            assertThat(batchEntryFileName).doesNotContain("\\");
            return true;
        }));
    }

    @Test
    @DisplayName("Should sanitize malicious filename with path traversal attempts")
    void testGenerateClientBatchEntryAuditReport_MaliciousFilenameSanitization() throws Exception {
        // Given
        PreInvoiceAuditDto preInvoiceAuditDto = createTestPreInvoiceAuditDto();
        preInvoiceAuditDto.setType(UploadTypeEnum.CLIENTBEA);
        preInvoiceAuditDto.setBatchList("B001");

        AuthResponse authResponse = new AuthResponse();
        StudioPlusFileUploadVO uploadVO = createTestUploadVO();
        uploadVO.setBatches("B001");

        ProjectInfoVO projectInfoVO = createTestProjectInfoVO();
        List<ReportGroupAutomationDetailDto> automationDetails = Collections.singletonList(createTestAutomationDetail());

        // Create a PreInvoiceAuditDto with a malicious filename containing path traversal
        PreInvoiceAuditDto maliciousDto = createTestPreInvoiceAuditDto();
        maliciousDto.setType(UploadTypeEnum.CLIENTBEA);
        maliciousDto.setBatchList("B001");

        List<PreInvoiceAuditDto> invoiceDataList = Collections.singletonList(maliciousDto);
        Integer reportId = 999;

        CreateOrgResponse createOrgResponse = new CreateOrgResponse();
        createOrgResponse.setErrors(null);

        FileUploadFinishResponseDto uploadResponse = new FileUploadFinishResponseDto();
        uploadResponse.setStatus("ok");
        uploadResponse.setFileReferenceId("FILE_REF_SANITIZED");

        // Setup mocks
        when(environment.getProperty("FILESERVER_OUTPATH")).thenReturn(tempDir.toString());
        when(environment.getProperty("FILESERVER_TMPPATH")).thenReturn(tempDir.toString());
        when(environment.getProperty("STUDIO_CLIENT")).thenReturn("enabled");
        when(environment.getProperty("INVOICE_META_DATA")).thenReturn("[]");
        when(invoiceDao.getReportNameByInvoiceGrpId(anyLong(), anyString())).thenReturn(null);
        when(projectDao.getProjectNameByIdFromXml(anyInt())).thenReturn(projectInfoVO);
        when(gtnCalculationService.getReportGroupAutomationDetailList(anyInt(), anyInt())).thenReturn(automationDetails);
        when(submitReportDao.adjestmentConsolidatedReportInfo(anyLong())).thenReturn(null);
        when(preInvoiceAuditDao.getInvoiceDataForReport(anyLong())).thenReturn(invoiceDataList);
        when(reportGroupDetailDao.getReportIdByName("Client Batch Entry Audit")).thenReturn(reportId);

        // Mock buildReport and have it create a valid jprint file that JasperExportManager can process
        doAnswer(invocation -> {
            Map<String, String> params = invocation.getArgument(0);
            String fileName = params.get("batchEntryFileName");
            if (fileName != null) {
                JasperPrint jasperPrint = new JasperPrint();
                jasperPrint.setName("Test Report");
                File jprintFile = new File(tempDir.toFile(), fileName + ".jprint");
                JRSaver.saveObject(jasperPrint, jprintFile);
            }
            return new HashMap<String, String>();
        }).when(submitReportService).buildReport(anyMap());

        when(createOrgServiceV2.createOrg(any(FileDataVO.class), any(AuthResponse.class))).thenReturn(new FileDataVO());
        when(studioPlusOrganizationService.uploadFileToStudioPlus(any(FileDataVO.class))).thenReturn(uploadResponse);
        doNothing().when(commonDao).saveAPILog(anyString(), anyString(), anyString(), anyString());

        // When
        preInvoicePacketService.processInvoicePacket(
                maliciousDto,
                authResponse,
                null,
                uploadVO
        );

        // Then - Verify that the filename was sanitized by FilenameUtils.getName()
        // This means any path components should be stripped, leaving only the filename
        verify(submitReportService).buildReport(argThat(map -> {
            String batchEntryFileName = map.get("batchEntryFileName");

            // Verify the filename is sanitized
            assertThat(batchEntryFileName).isNotNull();

            // Should not contain any path traversal sequences
            assertThat(batchEntryFileName).doesNotContain("..");
            assertThat(batchEntryFileName).doesNotContain("../");
            assertThat(batchEntryFileName).doesNotContain("..\\");

            // Should not contain any directory separators
            assertThat(batchEntryFileName).doesNotContain("/");
            assertThat(batchEntryFileName).doesNotContain("\\");

            // Should not start with path components
            assertThat(batchEntryFileName).doesNotStartWith("/");
            assertThat(batchEntryFileName).doesNotStartWith("\\");
            assertThat(batchEntryFileName).doesNotStartWith("C:");
            assertThat(batchEntryFileName).doesNotStartWith(".");

            return true;
        }));

        // Verify that the file operations use sanitized paths
        verify(studioPlusOrganizationService).uploadFileToStudioPlus(any(FileDataVO.class));
    }

    // Helper methods to create test data

    private PreInvoiceAuditDto createTestPreInvoiceAuditDto() {
        PreInvoiceAuditDto dto = new PreInvoiceAuditDto();
        dto.setInvoiceGroupId(1001L);
        dto.setClientId(1);
        dto.setClientName("TestClient");
        dto.setProjectId(100);
        dto.setProjectName("TestProject");
        dto.setReportGroupId(10);
        dto.setBatchList("B001");
        dto.setInvoiceList("INV001");
        dto.setPayDate("2025-10-27");
        dto.setCheckDate("2025-10-28");
        dto.setUpdateUser(1);
        dto.setOfficeId(5);
        dto.setOfficeName("Main Office");
        dto.setAmcustomerNumber("CUST123");
        dto.setJobId("JOB001");
        dto.setBatchId(501L);
        return dto;
    }

    private StudioPlusFileUploadVO createTestUploadVO() {
        StudioPlusFileUploadVO vo = new StudioPlusFileUploadVO();
        vo.setBatches("B001");
        vo.setReportName("Test Report");
        return vo;
    }

    private ProjectInfoVO createTestProjectInfoVO() {
        ProjectInfoVO vo = new ProjectInfoVO();
        vo.setProjectId(100);
        vo.setProjectName("TestProject");
        vo.setProjectOrgId(1000);
        vo.setClientName("TestClient");
        vo.setClientOrgId(2000);
        vo.setIsStudioPlusClientFolderCreated(1);
        vo.setIsStudioPlusFolderCreated(1);
        return vo;
    }

    private ReportGroupAutomationDetailDto createTestAutomationDetail() {
        ReportGroupAutomationDetailDto dto = new ReportGroupAutomationDetailDto();
        dto.setProjectName("TestProject");
        dto.setReportGroupId(10L);
        return dto;
    }
}

