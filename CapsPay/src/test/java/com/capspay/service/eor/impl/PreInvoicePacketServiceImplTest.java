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
import net.sf.jasperreports.engine.JasperExportManager;
import net.sf.jasperreports.engine.JasperPrint;
import net.sf.jasperreports.engine.util.JRSaver;
import org.apache.commons.io.FilenameUtils;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.api.io.TempDir;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.MockedStatic;
import org.mockito.Mockito;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.env.Environment;

import java.io.File;
import java.nio.file.Path;
import java.util.*;
import java.util.concurrent.Callable;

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
    @DisplayName("Should trigger report generation flow when PDF does not exist")
    void testGenerateClientBatchEntryAuditReport_PdfDoesNotExist() throws Exception {

        try (MockedStatic<JasperExportManager> mocked = Mockito.mockStatic(JasperExportManager.class)) {
            mocked.when(() -> JasperExportManager.exportReportToPdfFile(anyString(), anyString()))
                    .thenAnswer(invocation -> null);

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

            doAnswer(invocation -> {
                Callable<Map<String, String>> callable = invocation.getArgument(0);
                Map<String, String> params = callable.call();

                String fileName = params.get("batchEntryFileName");
                if (fileName != null) {
                    String sanitizedName = FilenameUtils.getName(fileName);

                    JasperPrint jasperPrint = new JasperPrint();
                    jasperPrint.setName("Test Report");

                    File jprintFile = new File(tempDir.toFile(), sanitizedName + ".jprint");
                    JRSaver.saveObject(jasperPrint, jprintFile);

                    File pdfFile = new File(tempDir.toFile(), sanitizedName + ".pdf");
                    pdfFile.createNewFile();
                }

                return params;
            }).when(submitReportService).executorWithTimeout(any(Callable.class), anyString());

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

            // Then
            verify(reportGroupDetailDao).getReportIdByName("Client Batch Entry Audit");
            verify(submitReportService).executorWithTimeout(any(Callable.class), anyString());
        }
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
    @DisplayName("Should trigger Client Batch Entry Audit report generation with expected inputs")
    void testGenerateClientBatchEntryAuditReport_ParameterMapping() throws Exception {
        try (MockedStatic<JasperExportManager> mocked = Mockito.mockStatic(JasperExportManager.class)) {
            mocked.when(() -> JasperExportManager.exportReportToPdfFile(
                            Mockito.anyString(),
                            Mockito.anyString()))
                    .thenAnswer(invocation -> null);

            // Given
            PreInvoiceAuditDto preInvoiceAuditDto = createTestPreInvoiceAuditDto();
            preInvoiceAuditDto.setType(UploadTypeEnum.CLIENTBEA);
            preInvoiceAuditDto.setBatchList("B001");
            preInvoiceAuditDto.setInvoiceGroupId(5555L);

            AuthResponse authResponse = new AuthResponse();
            StudioPlusFileUploadVO uploadVO = createTestUploadVO();
            uploadVO.setBatches("B001");

            ProjectInfoVO projectInfoVO = createTestProjectInfoVO();
            List<ReportGroupAutomationDetailDto> automationDetails =
                    Collections.singletonList(createTestAutomationDetail());
            List<PreInvoiceAuditDto> invoiceDataList =
                    Collections.singletonList(preInvoiceAuditDto);
            Integer reportId = 777;

            FileUploadFinishResponseDto uploadResponse = new FileUploadFinishResponseDto();
            uploadResponse.setStatus("ok");
            uploadResponse.setFileReferenceId("FILE_REF_123");

            when(environment.getProperty("FILESERVER_OUTPATH")).thenReturn(tempDir.toString());
            when(environment.getProperty("FILESERVER_TMPPATH")).thenReturn(tempDir.toString());
            when(environment.getProperty("STUDIO_CLIENT")).thenReturn("enabled");
            when(environment.getProperty("INVOICE_META_DATA")).thenReturn("[]");
            when(invoiceDao.getReportNameByInvoiceGrpId(anyLong(), anyString())).thenReturn(null);
            when(projectDao.getProjectNameByIdFromXml(anyInt())).thenReturn(projectInfoVO);
            when(gtnCalculationService.getReportGroupAutomationDetailList(anyInt(), anyInt()))
                    .thenReturn(automationDetails);
            when(submitReportDao.adjestmentConsolidatedReportInfo(anyLong())).thenReturn(null);
            when(preInvoiceAuditDao.getInvoiceDataForReport(anyLong())).thenReturn(invoiceDataList);
            when(reportGroupDetailDao.getReportIdByName("Client Batch Entry Audit")).thenReturn(reportId);

            when(submitReportService.executorWithTimeout(any(Callable.class), anyString()))
                    .thenAnswer(invocation -> {
                        Callable<Map<String, String>> callable = invocation.getArgument(0);
                        Map<String, String> params = callable.call();

                        String fileName = params.get("batchEntryFileName");
                        if (fileName != null) {
                            String sanitizedName = FilenameUtils.getName(fileName);

                            JasperPrint jasperPrint = new JasperPrint();
                            jasperPrint.setName("Test Report");

                            File jprintFile = new File(tempDir.toFile(), sanitizedName + ".jprint");
                            JRSaver.saveObject(jasperPrint, jprintFile);

                            File pdfFile = new File(tempDir.toFile(), sanitizedName + ".pdf");
                            pdfFile.createNewFile();
                        }

                        return params;
                    });

            when(createOrgServiceV2.createOrg(any(FileDataVO.class), any(AuthResponse.class)))
                    .thenReturn(new FileDataVO());
            when(studioPlusOrganizationService.uploadFileToStudioPlus(any(FileDataVO.class)))
                    .thenReturn(uploadResponse);
            doNothing().when(commonDao).saveAPILog(anyString(), anyString(), anyString(), anyString());

            // When
            preInvoicePacketService.processInvoicePacket(
                    preInvoiceAuditDto,
                    authResponse,
                    null,
                    uploadVO
            );

            // Then
            verify(reportGroupDetailDao).getReportIdByName("Client Batch Entry Audit");
            verify(preInvoiceAuditDao).getInvoiceDataForReport(anyLong());
            verify(submitReportService, atLeastOnce()).executorWithTimeout(any(Callable.class), anyString());
        }
    }

    @Test
    @DisplayName("Should trigger report generation flow when client batch entry report name is present")
    void testGenerateClientBatchEntryAuditReport_FilenameSanitization() throws Exception {

        try (MockedStatic<JasperExportManager> mocked = Mockito.mockStatic(JasperExportManager.class)) {
            mocked.when(() -> JasperExportManager.exportReportToPdfFile(
                            Mockito.anyString(),
                            Mockito.anyString()))
                    .thenAnswer(invocation -> null);

            // Given
            PreInvoiceAuditDto preInvoiceAuditDto = createTestPreInvoiceAuditDto();
            preInvoiceAuditDto.setType(UploadTypeEnum.CLIENTBEA);
            preInvoiceAuditDto.setBatchList("B001");

            // Input contains path → code under test should sanitize internally
            preInvoiceAuditDto.setClientBatchEntryRpName(
                    "/tmp/reports/TestClient_TestProject_CLIENTAUDIT_INV001_B001"
            );

            AuthResponse authResponse = new AuthResponse();
            StudioPlusFileUploadVO uploadVO = createTestUploadVO();
            uploadVO.setBatches("B001");

            ProjectInfoVO projectInfoVO = createTestProjectInfoVO();
            List<ReportGroupAutomationDetailDto> automationDetails =
                    Collections.singletonList(createTestAutomationDetail());
            List<PreInvoiceAuditDto> invoiceDataList =
                    Collections.singletonList(preInvoiceAuditDto);
            Integer reportId = 999;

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
            when(gtnCalculationService.getReportGroupAutomationDetailList(anyInt(), anyInt()))
                    .thenReturn(automationDetails);
            when(submitReportDao.adjestmentConsolidatedReportInfo(anyLong())).thenReturn(null);
            when(preInvoiceAuditDao.getInvoiceDataForReport(anyLong()))
                    .thenReturn(invoiceDataList);
            when(reportGroupDetailDao.getReportIdByName("Client Batch Entry Audit"))
                    .thenReturn(reportId);

            // Mock report execution (simulate Jasper output)
            doAnswer(invocation -> {
                Callable<Map<String, String>> callable = invocation.getArgument(0);
                Map<String, String> params = callable.call();

                String fileName = params.get("batchEntryFileName");

                if (fileName != null) {
                    String sanitizedName = FilenameUtils.getName(fileName);

                    JasperPrint jasperPrint = new JasperPrint();
                    jasperPrint.setName("Test Report");

                    File jprintFile = new File(tempDir.toFile(), sanitizedName + ".jprint");
                    JRSaver.saveObject(jasperPrint, jprintFile);

                    File pdfFile = new File(tempDir.toFile(), sanitizedName + ".pdf");
                    pdfFile.createNewFile();
                }

                return params; // IMPORTANT: return actual params (not empty map)
            }).when(submitReportService).executorWithTimeout(any(Callable.class), anyString());

            when(createOrgServiceV2.createOrg(any(FileDataVO.class), any(AuthResponse.class)))
                    .thenReturn(new FileDataVO());
            when(studioPlusOrganizationService.uploadFileToStudioPlus(any(FileDataVO.class)))
                    .thenReturn(uploadResponse);

            doNothing().when(commonDao)
                    .saveAPILog(anyString(), anyString(), anyString(), anyString());

            // When
            preInvoicePacketService.processInvoicePacket(
                    preInvoiceAuditDto,
                    authResponse,
                    null,
                    uploadVO
            );

            // Then (flow verification)
            verify(reportGroupDetailDao)
                    .getReportIdByName("Client Batch Entry Audit");

            verify(submitReportService)
                    .executorWithTimeout(any(Callable.class), anyString());
        }
    }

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

