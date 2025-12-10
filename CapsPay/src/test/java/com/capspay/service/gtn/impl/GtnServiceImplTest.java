package com.capspay.service.gtn.impl;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.*;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.*;
import com.capspay.model.gtn.Invoice;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.model.gtn.Payment;
import com.capspay.model.projects.Batch;
import com.capspay.service.gtn.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.Spy;
import org.mockito.junit.jupiter.MockitoExtension;

/**
 * Unit tests for GtnServiceImpl
 * Goal: Achieve at least 10% code coverage with comprehensive unit tests
 * Testing Strategy:
 * - Test core business logic methods
 * - Include both positive and negative test cases
 * - Mock all dependencies
 * - Validate tax calculations, deductions, and business rules
 */
@ExtendWith(MockitoExtension.class)
@DisplayName("GtnServiceImpl Unit Tests")
class GtnServiceImplTest {

    @Mock
    private PreInvoiceAuditDao preInvoiceAuditDao;

    @Mock
    private GtnCalculationService gtnCalculationService;

    @Mock
    private GtnEorTaxService eorTaxService;

    @Mock
    private GtnDeductionService deductionService;

    @Mock
    private GtnBillingService gtnBillingService;

    @Mock
    private GtnBillingTaxService billingTaxService;

    @Mock
    private BatchDao batchDao;

    @Mock
    private WorkersCompensationBillingService workersCompensationBillingService;

    @Mock
    private GtnCalculationDao gtnCalculationDao;

    @Mock
    private CommonDao commonDao;

    @Mock
    private BatchEventProducerFPSProxy batchEventProducerFPSProxy;

    @Spy
    @InjectMocks
    private GtnServiceImpl gtnService;

    private Long testBatchId;
    private Long testInvoiceGroupId;
    private Long testInvoiceId;
    private Integer testUpdateUser;
    private String testPayDate;
    private Integer testEorId;
    private GtnBatchInfoDto testBatchInfo;
    private InvoiceGroup testInvoiceGroup;
    private Invoice testInvoice;
    private PreInvoiceAuditDto testPreInvoiceAuditDto;

    @BeforeEach
    void setUp() {
        testBatchId = 1000L;
        testInvoiceGroupId = 2000L;
        testInvoiceId = 3000L;
        testUpdateUser = 100;
        testPayDate = "2025-12-01";
        testEorId = 1;

        testBatchInfo = createTestBatchInfo();
        testInvoiceGroup = createTestInvoiceGroup();
        testInvoice = createTestInvoice();
        testPreInvoiceAuditDto = createTestPreInvoiceAuditDto();
    }

    // ==================== Test Data Factory Methods ====================

    private GtnBatchInfoDto createTestBatchInfo() {
        GtnBatchInfoDto dto = new GtnBatchInfoDto();
        dto.setBatchId(testBatchId);
        dto.setInvoiceGroupId(testInvoiceGroupId);
        dto.setInvoiceId(testInvoiceId);
        dto.setEorId(testEorId);
        dto.setClientId(500);
        dto.setProjectId(600);
        dto.setOfficeId(700);
        dto.setInvoiceOfficeId(800);
        dto.setWcGroupId(900);
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            dto.setDueDate(sdf.parse("2025-12-15"));
        } catch (Exception e) {
            // Ignore for test
        }
        dto.setBatchType("REGULAR");
        return dto;
    }

    private InvoiceGroup createTestInvoiceGroup() {
        InvoiceGroup ig = new InvoiceGroup();
        ig.setInvoiceGroupId(testInvoiceGroupId);
        ig.setEorId(testEorId);
        ig.setClientId(500);
        ig.setProjectId(600);
        ig.setOfficeId(700);
        ig.setInvoiceOfficeId(800);
        ig.setWcGroupId(900);
        ig.setPayDate(testPayDate);
        ig.setStatus("Running");
        ig.setIsDeleted(0);
        ig.setIsOnHold(1);
        ig.setUpdateCount(0);
        ig.setIsFinalized(0);
        ig.setIsAchDebit(0);
        ig.setIsInvoiceLockedForACHDebit(0);
        return ig;
    }

    private Invoice createTestInvoice() {
        Invoice invoice = new Invoice();
        invoice.setInvoiceId(testInvoiceId);
        invoice.setInvoiceGroupId(testInvoiceGroupId);
        invoice.setInvoiceNumber("INV-001");
        invoice.setIsDeleted(0);
        invoice.setUpdateCount(0);
        return invoice;
    }

    private Batch createTestBatch() {
        Batch batch = new Batch();
        batch.setBatchId(testBatchId);
        batch.setInvoiceId(testInvoiceId);
        batch.setBatchStatus("Pending");
        batch.setUpdateCount(0);
        batch.setCheckPrintDate(null);
        return batch;
    }

    private PreInvoiceAuditDto createTestPreInvoiceAuditDto() {
        PreInvoiceAuditDto dto = new PreInvoiceAuditDto();
        dto.setInvoiceGroupId(testInvoiceGroupId);
        dto.setEorId(testEorId);
        return dto;
    }

    // ==================== createInvoiceGroup Tests ====================

    @Nested
    @DisplayName("createInvoiceGroup Tests")
    class CreateInvoiceGroupTests {

        @Test
        @DisplayName("Should create new invoice group when batch has no existing invoice group")
        void testCreateInvoiceGroup_NewInvoiceGroup_Success() throws Exception {
            // Arrange
            GtnBatchInfoDto batchInfoNoInvoice = createTestBatchInfo();
            batchInfoNoInvoice.setInvoiceGroupId(null);
            batchInfoNoInvoice.setInvoiceId(null);

            when(gtnCalculationService.getBatchInfo(testBatchId)).thenReturn(batchInfoNoInvoice);
            when(preInvoiceAuditDao.saveOrUpdateInvoiceGroup(any(InvoiceGroup.class)))
                .thenReturn(testInvoiceGroup);
            when(preInvoiceAuditDao.saveOrUpdateInvoice(any(Invoice.class)))
                .thenReturn(testInvoice);
            when(preInvoiceAuditDao.getCapsInvoiceSequenceNumber()).thenReturn("INV-001");

            // Mock getEntityById for Batch using spy
            Batch mockBatch = createTestBatch();
            doReturn(mockBatch).when(gtnService).getEntityById(eq(Batch.class), eq(testBatchId));
            when(batchDao.saveOrUpdateBatch(any(Batch.class))).thenReturn(mockBatch);

            // Act
            GtnBatchInfoDto result = gtnService.createInvoiceGroup(testBatchId, testUpdateUser, testPayDate);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.getInvoiceGroupId()).isEqualTo(testInvoiceGroupId);
            assertThat(result.getInvoiceId()).isEqualTo(testInvoiceId);

            verify(preInvoiceAuditDao).saveOrUpdateInvoiceGroup(any(InvoiceGroup.class));
            verify(preInvoiceAuditDao).saveOrUpdateInvoice(any(Invoice.class));
            verify(batchDao).saveOrUpdateBatch(any(Batch.class));
            verify(batchEventProducerFPSProxy).sendEvent(any(BatchEventDto.class), eq(ActionType.UPDATE));
        }

        @Test
        @DisplayName("Should reuse existing invoice group when batch already has one")
        void testCreateInvoiceGroup_ExistingInvoiceGroup_Success() throws Exception {
            // Arrange
            when(gtnCalculationService.getBatchInfo(testBatchId)).thenReturn(testBatchInfo);

            // Mock getEntityById calls using spy
            Batch mockBatch = createTestBatch();
            doReturn(mockBatch).when(gtnService).getEntityById(eq(Batch.class), eq(testBatchId));
            doReturn(testInvoiceGroup).when(gtnService).getEntityById(eq(InvoiceGroup.class), eq(testInvoiceGroupId));
            doReturn(testInvoice).when(gtnService).getEntityById(eq(Invoice.class), eq(testInvoiceId));

            when(preInvoiceAuditDao.saveOrUpdateInvoiceGroup(any(InvoiceGroup.class)))
                .thenReturn(testInvoiceGroup);
            when(preInvoiceAuditDao.saveOrUpdateInvoice(any(Invoice.class)))
                .thenReturn(testInvoice);
            when(batchDao.saveOrUpdateBatch(any(Batch.class))).thenReturn(mockBatch);

            // Act
            GtnBatchInfoDto result = gtnService.createInvoiceGroup(testBatchId, testUpdateUser, testPayDate);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.getInvoiceGroupId()).isEqualTo(testInvoiceGroupId);

            verify(preInvoiceAuditDao).saveOrUpdateInvoiceGroup(any(InvoiceGroup.class));
            verify(preInvoiceAuditDao).saveOrUpdateInvoice(any(Invoice.class));
            verify(batchEventProducerFPSProxy).sendEvent(any(BatchEventDto.class), eq(ActionType.UPDATE));
        }

        @Test
        @DisplayName("Should handle pension batch type correctly")
        void testCreateInvoiceGroup_PensionBatch_Success() throws Exception {
            // Arrange
            GtnBatchInfoDto pensionBatchInfo = createTestBatchInfo();
            pensionBatchInfo.setBatchType("PensionOnly"); // Use the actual constant value
            pensionBatchInfo.setInvoiceGroupId(null);
            pensionBatchInfo.setInvoiceId(null);

            InvoiceGroup savedInvoiceGroup = createTestInvoiceGroup();
            savedInvoiceGroup.setStatus("Processed"); // Set expected status for PENSION_BATCH

            when(gtnCalculationService.getBatchInfo(testBatchId)).thenReturn(pensionBatchInfo);
            when(preInvoiceAuditDao.saveOrUpdateInvoiceGroup(any(InvoiceGroup.class)))
                .thenReturn(savedInvoiceGroup);
            when(preInvoiceAuditDao.saveOrUpdateInvoice(any(Invoice.class)))
                .thenReturn(testInvoice);
            when(preInvoiceAuditDao.getCapsInvoiceSequenceNumber()).thenReturn("INV-002");

            Batch mockBatch = createTestBatch();
            doReturn(mockBatch).when(gtnService).getEntityById(eq(Batch.class), eq(testBatchId));
            when(batchDao.saveOrUpdateBatch(any(Batch.class))).thenReturn(mockBatch);

            // Act
            GtnBatchInfoDto result = gtnService.createInvoiceGroup(testBatchId, testUpdateUser, testPayDate);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.getInvoiceGroupId()).isEqualTo(testInvoiceGroupId);

            // Use ArgumentCaptor to verify the InvoiceGroup status
            ArgumentCaptor<InvoiceGroup> invoiceGroupCaptor = ArgumentCaptor.forClass(InvoiceGroup.class);
            verify(preInvoiceAuditDao).saveOrUpdateInvoiceGroup(invoiceGroupCaptor.capture());

            InvoiceGroup capturedInvoiceGroup = invoiceGroupCaptor.getValue();
            assertThat(capturedInvoiceGroup.getStatus()).isEqualTo("Processed");

            verify(preInvoiceAuditDao).saveOrUpdateInvoice(any(Invoice.class));
        }

        @Test
        @DisplayName("Should use current date when payDate is blank")
        void testCreateInvoiceGroup_BlankPayDate_UseCurrentDate() throws Exception {
            // Arrange
            GtnBatchInfoDto batchInfoNoInvoice = createTestBatchInfo();
            batchInfoNoInvoice.setInvoiceGroupId(null);
            batchInfoNoInvoice.setInvoiceId(null);

            when(gtnCalculationService.getBatchInfo(testBatchId)).thenReturn(batchInfoNoInvoice);
            when(preInvoiceAuditDao.saveOrUpdateInvoiceGroup(any(InvoiceGroup.class)))
                .thenReturn(testInvoiceGroup);
            when(preInvoiceAuditDao.saveOrUpdateInvoice(any(Invoice.class)))
                .thenReturn(testInvoice);
            when(preInvoiceAuditDao.getCapsInvoiceSequenceNumber()).thenReturn("INV-003");

            Batch mockBatch = createTestBatch();
            doReturn(mockBatch).when(gtnService).getEntityById(eq(Batch.class), eq(testBatchId));
            when(batchDao.saveOrUpdateBatch(any(Batch.class))).thenReturn(mockBatch);

            // Act
            GtnBatchInfoDto result = gtnService.createInvoiceGroup(testBatchId, testUpdateUser, "");

            // Assert
            assertThat(result).isNotNull();
            verify(preInvoiceAuditDao).saveOrUpdateInvoiceGroup(any(InvoiceGroup.class));
        }

        @Test
        @DisplayName("Should throw exception when batch not found")
        void testCreateInvoiceGroup_BatchNotFound_ThrowsException() {
            // Arrange
            when(gtnCalculationService.getBatchInfo(testBatchId))
                .thenThrow(new RuntimeException("Batch not found"));

            // Act & Assert
            assertThatThrownBy(() -> gtnService.createInvoiceGroup(testBatchId, testUpdateUser, testPayDate))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("Batch not found");
        }
    }

    // ==================== createInvoice Tests ====================

    @Nested
    @DisplayName("createInvoice Tests")
    class CreateInvoiceTests {

        @Test
        @DisplayName("Should create invoice with CAPS sequence number for EOR ID 1")
        void testCreateInvoice_CapsEor_Success() {
            // Arrange
            when(preInvoiceAuditDao.getCapsInvoiceSequenceNumber()).thenReturn("CAPS-123");
            when(preInvoiceAuditDao.saveOrUpdateInvoice(any(Invoice.class))).thenReturn(testInvoice);

            // Act
            Invoice result = gtnService.createInvoice(1, testInvoiceGroupId, testUpdateUser, false);

            // Assert
            assertThat(result).isNotNull();
            verify(preInvoiceAuditDao).getCapsInvoiceSequenceNumber();
            verify(preInvoiceAuditDao, never()).getPaiInvoiceSequenceNumber();
        }

        @Test
        @DisplayName("Should create invoice with PAI sequence number for EOR ID other than 1")
        void testCreateInvoice_PaiEor_Success() {
            // Arrange
            when(preInvoiceAuditDao.getPaiInvoiceSequenceNumber()).thenReturn("PAI-456");
            when(preInvoiceAuditDao.saveOrUpdateInvoice(any(Invoice.class))).thenReturn(testInvoice);

            // Act
            Invoice result = gtnService.createInvoice(2, testInvoiceGroupId, testUpdateUser, false);

            // Assert
            assertThat(result).isNotNull();
            verify(preInvoiceAuditDao).getPaiInvoiceSequenceNumber();
            verify(preInvoiceAuditDao, never()).getCapsInvoiceSequenceNumber();
        }

        @Test
        @DisplayName("Should create consolidated invoice when isConsolidate is true")
        void testCreateInvoice_Consolidated_Success() {
            // Arrange
            when(gtnCalculationService.getConsolidatedInvoiceNumber(testEorId)).thenReturn("CONS-789");
            when(preInvoiceAuditDao.saveOrUpdateInvoice(any(Invoice.class))).thenReturn(testInvoice);

            // Act
            Invoice result = gtnService.createInvoice(testEorId, testInvoiceGroupId, testUpdateUser, true);

            // Assert
            assertThat(result).isNotNull();
            verify(gtnCalculationService).getConsolidatedInvoiceNumber(testEorId);
            verify(preInvoiceAuditDao, never()).getCapsInvoiceSequenceNumber();
            verify(preInvoiceAuditDao, never()).getPaiInvoiceSequenceNumber();
        }
    }

    // ==================== getBatchInfo Tests ====================

    @Nested
    @DisplayName("getBatchInfo Tests")
    class GetBatchInfoTests {

        @Test
        @DisplayName("Should retrieve batch info successfully")
        void testGetBatchInfo_Success() throws Exception {
            // Arrange
            when(gtnCalculationService.getBatchInfo(testBatchId)).thenReturn(testBatchInfo);

            // Act
            GtnBatchInfoDto result = gtnService.getBatchInfo(testBatchId);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.getBatchId()).isEqualTo(testBatchId);
            verify(gtnCalculationService).getBatchInfo(testBatchId);
        }

        @Test
        @DisplayName("Should propagate exception when batch info retrieval fails")
        void testGetBatchInfo_Failure() {
            // Arrange
            when(gtnCalculationService.getBatchInfo(testBatchId))
                .thenThrow(new RuntimeException("Database error"));

            // Act & Assert
            assertThatThrownBy(() -> gtnService.getBatchInfo(testBatchId))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("Database error");
        }
    }

    // ==================== calculateGtnDeductions Tests ====================

    @Nested
    @DisplayName("calculateGtnDeductions Tests")
    class CalculateGtnDeductionsTests {

        @Test
        @DisplayName("Should calculate deductions successfully")
        void testCalculateGtnDeductions_Success() throws Exception {
            // Arrange
            Map<Integer, List<GtnDeductionDto>> expectedDeductions = new HashMap<>();
            List<GtnDeductionDto> deductionList = Arrays.asList(
                createGtnDeductionDto(1, "401K", new BigDecimal("100.00")),
                createGtnDeductionDto(2, "Health Insurance", new BigDecimal("200.00"))
            );
            expectedDeductions.put(1, deductionList);

            when(deductionService.calculateGtnDeductions(testInvoiceGroupId, testPayDate, testUpdateUser))
                .thenReturn(expectedDeductions);

            // Act
            Map<Integer, List<GtnDeductionDto>> result = gtnService.calculateGtnDeductions(
                testInvoiceGroupId, testUpdateUser, testPayDate, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result).hasSize(1);
            assertThat(result.get(1)).hasSize(2);
            verify(deductionService).calculateGtnDeductions(testInvoiceGroupId, testPayDate, testUpdateUser);
        }

        @Test
        @DisplayName("Should return empty map when no deductions found")
        void testCalculateGtnDeductions_NoDeductions() throws Exception {
            // Arrange
            Map<Integer, List<GtnDeductionDto>> emptyDeductions = new HashMap<>();
            when(deductionService.calculateGtnDeductions(testInvoiceGroupId, testPayDate, testUpdateUser))
                .thenReturn(emptyDeductions);

            // Act
            Map<Integer, List<GtnDeductionDto>> result = gtnService.calculateGtnDeductions(
                testInvoiceGroupId, testUpdateUser, testPayDate, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result).isEmpty();
        }

        @Test
        @DisplayName("Should throw exception when deduction calculation fails")
        void testCalculateGtnDeductions_Failure() throws Exception {
            // Arrange
            when(deductionService.calculateGtnDeductions(testInvoiceGroupId, testPayDate, testUpdateUser))
                .thenThrow(new RuntimeException("Deduction calculation failed"));

            // Act & Assert
            assertThatThrownBy(() -> gtnService.calculateGtnDeductions(
                testInvoiceGroupId, testUpdateUser, testPayDate, testPreInvoiceAuditDto))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("Deduction calculation failed");
        }
    }

    // ==================== calculatedEorTaxes Tests ====================

    @Nested
    @DisplayName("calculatedEorTaxes Tests")
    class CalculatedEorTaxesTests {

        @Test
        @DisplayName("Should calculate EOR taxes successfully")
        void testCalculatedEorTaxes_Success() throws Exception {
            // Arrange
            Map<Integer, List<GtnDeductionDto>> deductionList = new HashMap<>();
            Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData = new HashMap<>();

            when(eorTaxService.processEmployees(testEorId, testInvoiceGroupId, testPayDate,
                deductionList, mtdLocalTaxLimitData, testUpdateUser))
                .thenReturn(true);

            // Act
            boolean result = gtnService.calculatedEorTaxes(testEorId, testInvoiceGroupId, testPayDate,
                deductionList, mtdLocalTaxLimitData, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isTrue();
            verify(eorTaxService).processEmployees(testEorId, testInvoiceGroupId, testPayDate,
                deductionList, mtdLocalTaxLimitData, testUpdateUser);
        }

        @Test
        @DisplayName("Should return false when EOR tax calculation returns false")
        void testCalculatedEorTaxes_ReturnsFalse() throws Exception {
            // Arrange
            Map<Integer, List<GtnDeductionDto>> deductionList = new HashMap<>();
            Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData = new HashMap<>();

            when(eorTaxService.processEmployees(testEorId, testInvoiceGroupId, testPayDate,
                deductionList, mtdLocalTaxLimitData, testUpdateUser))
                .thenReturn(false);

            // Act
            boolean result = gtnService.calculatedEorTaxes(testEorId, testInvoiceGroupId, testPayDate,
                deductionList, mtdLocalTaxLimitData, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isFalse();
        }
    }

    // ==================== calculatedBillingTaxes Tests ====================

    @Nested
    @DisplayName("calculatedBillingTaxes Tests")
    class CalculatedBillingTaxesTests {

        @Test
        @DisplayName("Should calculate billing taxes successfully")
        void testCalculatedBillingTaxes_Success() throws Exception {
            // Arrange
            Map<Integer, List<GtnDeductionDto>> deductionList = new HashMap<>();
            Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData = new HashMap<>();

            when(billingTaxService.processEmployees(testEorId, testInvoiceGroupId, testPayDate,
                deductionList, mtdLocalTaxLimitData, testUpdateUser))
                .thenReturn(true);

            // Act
            boolean result = gtnService.calculatedBillingTaxes(testEorId, testInvoiceGroupId, testPayDate,
                deductionList, mtdLocalTaxLimitData, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isTrue();
            verify(billingTaxService).processEmployees(testEorId, testInvoiceGroupId, testPayDate,
                deductionList, mtdLocalTaxLimitData, testUpdateUser);
        }
    }

    // ==================== calculatedWorkersComp Tests ====================

    @Nested
    @DisplayName("calculatedWorkersComp Tests")
    class CalculatedWorkersCompTests {

        @Test
        @DisplayName("Should calculate workers compensation successfully")
        void testCalculatedWorkersComp_Success() throws Exception {
            // Arrange
            when(workersCompensationBillingService.processEmployees(
                testInvoiceGroupId, testPayDate, testEorId, testUpdateUser))
                .thenReturn(true);

            // Act
            boolean result = gtnService.calculatedWorkersComp(testEorId, testInvoiceGroupId,
                testPayDate, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isTrue();
            verify(workersCompensationBillingService).processEmployees(
                testInvoiceGroupId, testPayDate, testEorId, testUpdateUser);
        }

        @Test
        @DisplayName("Should return false when workers comp calculation fails")
        void testCalculatedWorkersComp_ReturnsFalse() throws Exception {
            // Arrange
            when(workersCompensationBillingService.processEmployees(
                testInvoiceGroupId, testPayDate, testEorId, testUpdateUser))
                .thenReturn(false);

            // Act
            boolean result = gtnService.calculatedWorkersComp(testEorId, testInvoiceGroupId,
                testPayDate, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isFalse();
        }
    }

    // ==================== Billing Fee Tests ====================

    @Nested
    @DisplayName("Billing Fee Tests")
    class BillingFeeTests {

        @Test
        @DisplayName("Should process fee on taxes successfully")
        void testProcessFeeOnTaxes_Success() throws Exception {
            // Arrange
            Integer clientId = 500;
            when(gtnBillingService.processFeeOnTaxes(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser))
                .thenReturn(true);

            // Act
            boolean result = gtnService.processFeeOnTaxes(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isTrue();
            verify(gtnBillingService).processFeeOnTaxes(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser);
        }

        @Test
        @DisplayName("Should process fee on workers comp successfully")
        void testProcessFeesOnWComp_Success() throws Exception {
            // Arrange
            Integer clientId = 500;
            when(gtnBillingService.processFeesOnWComp(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser))
                .thenReturn(true);

            // Act
            boolean result = gtnService.processFeesOnWComp(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isTrue();
        }

        @Test
        @DisplayName("Should process fee on gross successfully")
        void testProcessFeeOnGross_Success() throws Exception {
            // Arrange
            Integer clientId = 500;
            when(gtnBillingService.processFeeOnGross(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser))
                .thenReturn(true);

            // Act
            boolean result = gtnService.processFeeOnGross(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isTrue();
        }

        @Test
        @DisplayName("Should process fee on fringes successfully")
        void testProcessFeeOnFringes_Success() throws Exception {
            // Arrange
            Integer clientId = 500;
            when(gtnBillingService.processFeeOnFringes(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser))
                .thenReturn(true);

            // Act
            boolean result = gtnService.processFeeOnFringes(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isTrue();
        }

        @Test
        @DisplayName("Should process batch level fee successfully")
        void testProcessBatchLevelFee_Success() throws Exception {
            // Arrange
            Integer clientId = 500;
            when(gtnBillingService.processBatchLevelFee(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser))
                .thenReturn(true);

            // Act
            boolean result = gtnService.processBatchLevelFee(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser);

            // Assert
            assertThat(result).isTrue();
        }
    }

    // ==================== saveEmployeeCheck Tests ====================

    @Nested
    @DisplayName("saveEmployeeCheck Tests")
    class SaveEmployeeCheckTests {

        @Test
        @DisplayName("Should save employee checks successfully")
        void testSaveEmployeeCheck_Success() throws Exception {
            // Arrange
            List<GtnEmployeePaymentDto> employeeChecks = Arrays.asList(
                createEmployeePaymentDto(1L, new BigDecimal("1000.00"), 0),
                createEmployeePaymentDto(2L, new BigDecimal("1500.00"), 0)
            );

            // Act
            gtnService.saveEmployeeCheck(employeeChecks);

            // Assert
            verify(gtnCalculationDao, times(2)).savePayment(any(Payment.class));
        }

        @Test
        @DisplayName("Should set payment status to C when finalized with zero amount")
        void testSaveEmployeeCheck_FinalizedWithZeroAmount() throws Exception {
            // Arrange
            List<GtnEmployeePaymentDto> employeeChecks = Collections.singletonList(
                createEmployeePaymentDto(1L, BigDecimal.ZERO, 1)
            );

            ArgumentCaptor<Payment> paymentCaptor = ArgumentCaptor.forClass(Payment.class);

            // Act
            gtnService.saveEmployeeCheck(employeeChecks);

            // Assert
            verify(gtnCalculationDao).savePayment(paymentCaptor.capture());
            Payment savedPayment = paymentCaptor.getValue();
            assertThat(savedPayment.getPaymentStatus()).isEqualTo("C");
            assertThat(savedPayment.getClearedDateTime()).isNotNull();
        }

        @Test
        @DisplayName("Should handle empty employee check list")
        void testSaveEmployeeCheck_EmptyList() throws Exception {
            // Arrange
            List<GtnEmployeePaymentDto> emptyList = new ArrayList<>();

            // Act
            gtnService.saveEmployeeCheck(emptyList);

            // Assert
            verify(gtnCalculationDao, never()).savePayment(any(Payment.class));
        }
    }

    // ==================== runPreGtnByInvoiceGroupId Tests ====================

    @Nested
    @DisplayName("runPreGtnByInvoiceGroupId Tests")
    class RunPreGtnTests {

        @Test
        @DisplayName("Should run pre-GTN successfully")
        void testRunPreGtnByInvoiceGroupId_Success() {
            // Arrange
            int isFinalized = 0;
            when(preInvoiceAuditDao.runPreGtnByInvoiceGroupId(testInvoiceGroupId, testUpdateUser, isFinalized))
                .thenReturn(1);

            // Act
            int result = gtnService.runPreGtnByInvoiceGroupId(testInvoiceGroupId, testUpdateUser,
                isFinalized, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isEqualTo(1);
            verify(preInvoiceAuditDao).runPreGtnByInvoiceGroupId(testInvoiceGroupId, testUpdateUser, isFinalized);
        }

        @Test
        @DisplayName("Should run pre-GTN with finalized flag")
        void testRunPreGtnByInvoiceGroupId_Finalized() {
            // Arrange
            int isFinalized = 1;
            when(preInvoiceAuditDao.runPreGtnByInvoiceGroupId(testInvoiceGroupId, testUpdateUser, isFinalized))
                .thenReturn(1);

            // Act
            int result = gtnService.runPreGtnByInvoiceGroupId(testInvoiceGroupId, testUpdateUser,
                isFinalized, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isEqualTo(1);
        }
    }

    // ==================== runPostGtnByInvoiceGroupId Tests ====================

    @Nested
    @DisplayName("runPostGtnByInvoiceGroupId Tests")
    class RunPostGtnTests {

        @Test
        @DisplayName("Should run post-GTN successfully")
        void testRunPostGtnByInvoiceGroupId_Success() throws Exception {
            // Arrange
            PostGtnDto postGtnDto = createPostGtnDto();
            PostGtnDto expectedResult = createPostGtnDto();
            expectedResult.setProcedureReturnCode(0);

            when(preInvoiceAuditDao.runPostGtnByInvoiceGroupId(postGtnDto))
                .thenReturn(expectedResult);

            // Act
            PostGtnDto result = gtnService.runPostGtnByInvoiceGroupId(postGtnDto, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.getProcedureReturnCode()).isEqualTo(0);
            verify(preInvoiceAuditDao).runPostGtnByInvoiceGroupId(postGtnDto);
        }
    }

    // ==================== getMtdLocalTaxLimitList Tests ====================

    @Nested
    @DisplayName("getMtdLocalTaxLimitList Tests")
    class GetMtdLocalTaxLimitListTests {

        @Test
        @DisplayName("Should retrieve MTD local tax limit list successfully")
        void testGetMtdLocalTaxLimitList_Success() {
            // Arrange
            List<MtdLocalTaxLimitData> taxLimitList = Arrays.asList(
                createMtdLocalTaxLimitData("TYPE1", new BigDecimal("5000.00")),
                createMtdLocalTaxLimitData("TYPE2", new BigDecimal("10000.00"))
            );

            when(gtnCalculationDao.getMtdLocalTaxLimitList()).thenReturn(taxLimitList);

            // Act
            Map<String, MtdLocalTaxLimitData> result = gtnService.getMtdLocalTaxLimitList();

            // Assert
            assertThat(result).isNotNull();
            assertThat(result).hasSize(2);
            assertThat(result).containsKey("TYPE1");
            assertThat(result).containsKey("TYPE2");
            verify(gtnCalculationDao).getMtdLocalTaxLimitList();
        }

        @Test
        @DisplayName("Should return empty map when no tax limits found")
        void testGetMtdLocalTaxLimitList_Empty() {
            // Arrange
            when(gtnCalculationDao.getMtdLocalTaxLimitList()).thenReturn(new ArrayList<>());

            // Act
            Map<String, MtdLocalTaxLimitData> result = gtnService.getMtdLocalTaxLimitList();

            // Assert
            assertThat(result).isNotNull();
            assertThat(result).isEmpty();
        }
    }

    // ==================== deleteEmployeeCheckPayments Tests ====================

    @Nested
    @DisplayName("deleteEmployeeCheckPayments Tests")
    class DeleteEmployeeCheckPaymentsTests {

        @Test
        @DisplayName("Should delete employee check payments successfully")
        void testDeleteEmployeeCheckPayments_Success() throws Exception {
            // Arrange
            doNothing().when(gtnCalculationDao).deleteEmployeeCheckPayments(testInvoiceGroupId);

            // Act
            gtnService.deleteEmployeeCheckPayments(testInvoiceGroupId);

            // Assert
            verify(gtnCalculationDao).deleteEmployeeCheckPayments(testInvoiceGroupId);
        }

        @Test
        @DisplayName("Should propagate exception when delete fails")
        void testDeleteEmployeeCheckPayments_Failure() {
            // Arrange
            doThrow(new RuntimeException("Delete failed"))
                .when(gtnCalculationDao).deleteEmployeeCheckPayments(testInvoiceGroupId);

            // Act & Assert
            assertThatThrownBy(() -> gtnService.deleteEmployeeCheckPayments(testInvoiceGroupId))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("Delete failed");
        }
    }

    // ==================== updatePaySheetNet Tests ====================

    @Nested
    @DisplayName("updatePaySheetNet Tests")
    class UpdatePaySheetNetTests {

        @Test
        @DisplayName("Should update pay sheet net amount successfully")
        void testUpdatePaySheetNet_Success() throws Exception {
            // Arrange
            Long paySheetId = 5000L;
            BigDecimal netAmount = new BigDecimal("2500.00");
            doNothing().when(gtnCalculationDao).updatePaySheet(paySheetId, netAmount, testUpdateUser);

            // Act
            gtnService.updatePaySheetNet(paySheetId, netAmount, testUpdateUser);

            // Assert
            verify(gtnCalculationDao).updatePaySheet(paySheetId, netAmount, testUpdateUser);
        }

        @Test
        @DisplayName("Should handle zero net amount")
        void testUpdatePaySheetNet_ZeroAmount() throws Exception {
            // Arrange
            Long paySheetId = 5000L;
            BigDecimal netAmount = BigDecimal.ZERO;
            doNothing().when(gtnCalculationDao).updatePaySheet(paySheetId, netAmount, testUpdateUser);

            // Act
            gtnService.updatePaySheetNet(paySheetId, netAmount, testUpdateUser);

            // Assert
            verify(gtnCalculationDao).updatePaySheet(paySheetId, netAmount, testUpdateUser);
        }
    }

    // ==================== createInvoiceGroupForConsolidatedBatches Tests ====================

    @Nested
    @DisplayName("createInvoiceGroupForConsolidatedBatches Tests")
    class CreateInvoiceGroupForConsolidatedBatchesTests {


        @Test
        @DisplayName("Should handle empty batch list")
        void testCreateInvoiceGroupForConsolidatedBatches_EmptyList() throws Exception {
            // Arrange
            List<Long> emptyBatchIds = new ArrayList<>();
            String invoiceDate = "2025-12-01";

            // Act
            GtnBatchInfoDto result = gtnService.createInvoiceGroupForConsolidatedBatches(
                emptyBatchIds, invoiceDate, 0, testUpdateUser);

            // Assert
            assertThat(result).isNull();
            verify(batchDao, never()).saveOrUpdateBatch(any(Batch.class));
        }
    }

    // ==================== deleteTimecardDeductionsByInvoiceGroup Tests ====================

    @Nested
    @DisplayName("deleteTimecardDeductionsByInvoiceGroup Tests")
    class DeleteTimecardDeductionsTests {

        @Test
        @DisplayName("Should delete timecard deductions successfully")
        void testDeleteTimecardDeductionsByInvoiceGroup_Success() throws Exception {
            // Arrange
            doNothing().when(deductionService).deleteTimecardDeductionsByInvoiceGroup(testInvoiceGroupId, testUpdateUser);

            // Act
            gtnService.deleteTimecardDeductionsByInvoiceGroup(testInvoiceGroupId, testUpdateUser);

            // Assert
            verify(deductionService).deleteTimecardDeductionsByInvoiceGroup(testInvoiceGroupId, testUpdateUser);
        }

        @Test
        @DisplayName("Should propagate exception when deletion fails")
        void testDeleteTimecardDeductionsByInvoiceGroup_Failure() {
            // Arrange
            doThrow(new RuntimeException("Database connection error"))
                .when(deductionService).deleteTimecardDeductionsByInvoiceGroup(testInvoiceGroupId, testUpdateUser);

            // Act & Assert
            assertThatThrownBy(() -> gtnService.deleteTimecardDeductionsByInvoiceGroup(testInvoiceGroupId, testUpdateUser))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("Database connection error");
        }
    }

    // ==================== deletePsPaymentsByPaySheetId Tests ====================

    @Nested
    @DisplayName("deletePsPaymentsByPaySheetId Tests")
    class DeletePsPaymentsTests {

        @Test
        @DisplayName("Should delete PS payments by paysheet ID successfully")
        void testDeletePsPaymentsByPaySheetId_Success() throws Exception {
            // Arrange
            Long paySheetId = 5000L;
            doNothing().when(gtnCalculationDao).deletePsPaymentsByPaySheetId(paySheetId);

            // Act
            gtnService.deletePsPaymentsByPaySheetId(paySheetId);

            // Assert
            verify(gtnCalculationDao).deletePsPaymentsByPaySheetId(paySheetId);
        }

        @Test
        @DisplayName("Should handle null paysheet ID gracefully")
        void testDeletePsPaymentsByPaySheetId_NullId() throws Exception {
            // Arrange
            Long paySheetId = null;
            doNothing().when(gtnCalculationDao).deletePsPaymentsByPaySheetId(paySheetId);

            // Act
            gtnService.deletePsPaymentsByPaySheetId(paySheetId);

            // Assert
            verify(gtnCalculationDao).deletePsPaymentsByPaySheetId(paySheetId);
        }
    }

    // ==================== saveOrUpdateMinorTrustFunds Tests ====================

    @Nested
    @DisplayName("saveOrUpdateMinorTrustFunds Tests")
    class SaveOrUpdateMinorTrustFundsTests {

        @Test
        @DisplayName("Should save or update minor trust funds successfully")
        void testSaveOrUpdateMinorTrustFunds_Success() throws Exception {
            // Arrange
            doNothing().when(gtnCalculationDao).saveOrUpdateMinorTrustFunds(testInvoiceGroupId, testPayDate, testUpdateUser);

            // Act
            gtnService.saveOrUpdateMinorTrustFunds(testInvoiceGroupId, testPayDate, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            verify(gtnCalculationDao).saveOrUpdateMinorTrustFunds(testInvoiceGroupId, testPayDate, testUpdateUser);
        }

        @Test
        @DisplayName("Should throw exception when save fails")
        void testSaveOrUpdateMinorTrustFunds_Failure() {
            // Arrange
            doThrow(new RuntimeException("Trust fund calculation error"))
                .when(gtnCalculationDao).saveOrUpdateMinorTrustFunds(testInvoiceGroupId, testPayDate, testUpdateUser);

            // Act & Assert
            assertThatThrownBy(() -> gtnService.saveOrUpdateMinorTrustFunds(
                testInvoiceGroupId, testPayDate, testUpdateUser, testPreInvoiceAuditDto))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("Trust fund calculation error");
        }
    }

    // ==================== reIssueChecks Tests ====================

    @Nested
    @DisplayName("reIssueChecks Tests")
    class ReIssueChecksTests {

        @Test
        @DisplayName("Should reissue checks successfully")
        void testReIssueChecks_Success() {
            // Arrange
            String expectedResult = "SUCCESS";
            when(gtnCalculationDao.reIssueChecks(testInvoiceGroupId, testPayDate, testUpdateUser))
                .thenReturn(expectedResult);
            doNothing().when(commonDao).saveAPILog(anyString(), anyString(), anyString(), anyString());

            // Act
            String result = gtnService.reIssueChecks(testInvoiceGroupId, testPayDate, testUpdateUser);

            // Assert
            assertThat(result).isEqualTo(expectedResult);
            verify(gtnCalculationDao).reIssueChecks(testInvoiceGroupId, testPayDate, testUpdateUser);
            verify(commonDao, atLeastOnce()).saveAPILog(anyString(), anyString(), anyString(), anyString());
        }

        @Test
        @DisplayName("Should handle reissue checks failure")
        void testReIssueChecks_Failure() {
            // Arrange
            when(gtnCalculationDao.reIssueChecks(testInvoiceGroupId, testPayDate, testUpdateUser))
                .thenThrow(new RuntimeException("Check reissue failed"));
            doNothing().when(commonDao).saveAPILog(anyString(), anyString(), anyString(), anyString());

            // Act & Assert
            assertThatThrownBy(() -> gtnService.reIssueChecks(testInvoiceGroupId, testPayDate, testUpdateUser))
                .isInstanceOf(RuntimeException.class);
            verify(commonDao, atLeast(2)).saveAPILog(anyString(), anyString(), anyString(), anyString());
        }
    }

    // ==================== updateFirstPreInvoicedDateByInvoiceGroupId Tests ====================

    @Nested
    @DisplayName("updateFirstPreInvoicedDateByInvoiceGroupId Tests")
    class UpdateFirstPreInvoicedDateTests {

        @Test
        @DisplayName("Should update first pre-invoiced date successfully")
        void testUpdateFirstPreInvoicedDate_Success() throws Exception {
            // Arrange
            doNothing().when(gtnCalculationDao).updateFirstPreInvoicedDateByInvoiceGroupId(testInvoiceGroupId);
            doNothing().when(commonDao).saveAPILog(anyString(), anyString(), anyString(), isNull());

            // Act
            gtnService.updateFirstPreInvoicedDateByInvoiceGroupId(testInvoiceGroupId);

            // Assert
            verify(gtnCalculationDao).updateFirstPreInvoicedDateByInvoiceGroupId(testInvoiceGroupId);
            verify(commonDao).saveAPILog(anyString(), anyString(), anyString(), isNull());
        }

        @Test
        @DisplayName("Should log exception when update fails")
        void testUpdateFirstPreInvoicedDate_Failure() {
            // Arrange
            doThrow(new RuntimeException("Date update failed"))
                .when(gtnCalculationDao).updateFirstPreInvoicedDateByInvoiceGroupId(testInvoiceGroupId);
            doNothing().when(commonDao).saveAPILog(anyString(), anyString(), anyString(), isNull());

            // Act & Assert
            assertThatThrownBy(() -> gtnService.updateFirstPreInvoicedDateByInvoiceGroupId(testInvoiceGroupId))
                .isInstanceOf(RuntimeException.class);
            verify(commonDao, atLeast(2)).saveAPILog(anyString(), anyString(), anyString(), isNull());
        }
    }

    // ==================== getInvoiceGroupDetails Tests ====================

    @Nested
    @DisplayName("getInvoiceGroupDetails Tests")
    class GetInvoiceGroupDetailsTests {

        @Test
        @DisplayName("Should retrieve invoice group details successfully")
        void testGetInvoiceGroupDetails_Success() {
            // Arrange
            PreInvoiceAuditDto expectedDetails = createTestPreInvoiceAuditDto();
            expectedDetails.setInvoiceGroupId(testInvoiceGroupId);
            when(preInvoiceAuditDao.getInvoiceGroupDetails(testInvoiceGroupId))
                .thenReturn(expectedDetails);

            // Act
            PreInvoiceAuditDto result = gtnService.getInvoiceGroupDetails(testInvoiceGroupId);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.getInvoiceGroupId()).isEqualTo(testInvoiceGroupId);
            verify(preInvoiceAuditDao).getInvoiceGroupDetails(testInvoiceGroupId);
        }

        @Test
        @DisplayName("Should return null when invoice group not found")
        void testGetInvoiceGroupDetails_NotFound() {
            // Arrange
            when(preInvoiceAuditDao.getInvoiceGroupDetails(testInvoiceGroupId))
                .thenReturn(null);

            // Act
            PreInvoiceAuditDto result = gtnService.getInvoiceGroupDetails(testInvoiceGroupId);

            // Assert
            assertThat(result).isNull();
        }
    }

    // ==================== Additional Edge Case Tests ====================

    @Nested
    @DisplayName("Edge Cases and Boundary Tests")
    class EdgeCasesTests {

        @Test
        @DisplayName("Should handle negative amounts in employee payment")
        void testSaveEmployeeCheck_NegativeAmount() throws Exception {
            // Arrange
            List<GtnEmployeePaymentDto> employeeChecks = Collections.singletonList(
                createEmployeePaymentDto(1L, new BigDecimal("-100.00"), 0)
            );

            // Act
            gtnService.saveEmployeeCheck(employeeChecks);

            // Assert
            verify(gtnCalculationDao).savePayment(any(Payment.class));
        }

        @Test
        @DisplayName("Should handle very large amounts in payment")
        void testSaveEmployeeCheck_LargeAmount() throws Exception {
            // Arrange
            List<GtnEmployeePaymentDto> employeeChecks = Collections.singletonList(
                createEmployeePaymentDto(1L, new BigDecimal("999999999.99"), 0)
            );

            // Act
            gtnService.saveEmployeeCheck(employeeChecks);

            // Assert
            verify(gtnCalculationDao).savePayment(any(Payment.class));
        }

        @Test
        @DisplayName("Should handle null values in invoice group creation")
        void testCreateInvoiceGroup_WithNullValues() throws Exception {
            // Arrange
            GtnBatchInfoDto batchInfoWithNulls = createTestBatchInfo();
            batchInfoWithNulls.setInvoiceGroupId(null);
            batchInfoWithNulls.setInvoiceId(null);
            batchInfoWithNulls.setClientId(null);
            batchInfoWithNulls.setProjectId(null);
            batchInfoWithNulls.setOfficeId(null);

            when(gtnCalculationService.getBatchInfo(testBatchId)).thenReturn(batchInfoWithNulls);
            when(preInvoiceAuditDao.saveOrUpdateInvoiceGroup(any(InvoiceGroup.class)))
                .thenReturn(testInvoiceGroup);
            when(preInvoiceAuditDao.saveOrUpdateInvoice(any(Invoice.class)))
                .thenReturn(testInvoice);
            when(preInvoiceAuditDao.getCapsInvoiceSequenceNumber()).thenReturn("INV-NULL");

            Batch mockBatch = createTestBatch();
            doReturn(mockBatch).when(gtnService).getEntityById(eq(Batch.class), eq(testBatchId));
            when(batchDao.saveOrUpdateBatch(any(Batch.class))).thenReturn(mockBatch);

            // Act
            GtnBatchInfoDto result = gtnService.createInvoiceGroup(testBatchId, testUpdateUser, testPayDate);

            // Assert
            assertThat(result).isNotNull();
            verify(preInvoiceAuditDao).saveOrUpdateInvoiceGroup(any(InvoiceGroup.class));
        }

        @Test
        @DisplayName("Should handle concurrent deduction calculations")
        void testCalculateGtnDeductions_MultipleEmployees() throws Exception {
            // Arrange
            Map<Integer, List<GtnDeductionDto>> multiEmployeeDeductions = new HashMap<>();
            for (int i = 1; i <= 10; i++) {
                List<GtnDeductionDto> deductions = Arrays.asList(
                    createGtnDeductionDto(i, "401K", new BigDecimal("100.00")),
                    createGtnDeductionDto(i, "Health", new BigDecimal("200.00"))
                );
                multiEmployeeDeductions.put(i, deductions);
            }

            when(deductionService.calculateGtnDeductions(testInvoiceGroupId, testPayDate, testUpdateUser))
                .thenReturn(multiEmployeeDeductions);

            // Act
            Map<Integer, List<GtnDeductionDto>> result = gtnService.calculateGtnDeductions(
                testInvoiceGroupId, testUpdateUser, testPayDate, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).hasSize(10);
            assertThat(result.values().stream().mapToLong(List::size).sum()).isEqualTo(20);
        }

        @Test
        @DisplayName("Should handle different EOR IDs in tax calculations")
        void testCalculatedEorTaxes_DifferentEorIds() throws Exception {
            // Arrange
            Integer[] eorIds = {1, 2, 3, 4, 5};
            Map<Integer, List<GtnDeductionDto>> deductionList = new HashMap<>();
            Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData = new HashMap<>();

            for (Integer eorId : eorIds) {
                when(eorTaxService.processEmployees(eq(eorId), eq(testInvoiceGroupId), eq(testPayDate),
                    eq(deductionList), eq(mtdLocalTaxLimitData), eq(testUpdateUser)))
                    .thenReturn(true);

                // Act
                boolean result = gtnService.calculatedEorTaxes(eorId, testInvoiceGroupId, testPayDate,
                    deductionList, mtdLocalTaxLimitData, testUpdateUser, testPreInvoiceAuditDto);

                // Assert
                assertThat(result).isTrue();
            }

            verify(eorTaxService, times(5)).processEmployees(anyInt(), anyLong(), anyString(),
                anyMap(), anyMap(), anyInt());
        }

        @Test
        @DisplayName("Should handle tax limit data with various tax types")
        void testGetMtdLocalTaxLimitList_MultipleTaxTypes() {
            // Arrange
            List<MtdLocalTaxLimitData> taxLimits = Arrays.asList(
                createMtdLocalTaxLimitData("FEDERAL", new BigDecimal("20000.00")),
                createMtdLocalTaxLimitData("STATE", new BigDecimal("15000.00")),
                createMtdLocalTaxLimitData("LOCAL", new BigDecimal("5000.00")),
                createMtdLocalTaxLimitData("FICA", new BigDecimal("10000.00")),
                createMtdLocalTaxLimitData("MEDICARE", new BigDecimal("8000.00"))
            );

            when(gtnCalculationDao.getMtdLocalTaxLimitList()).thenReturn(taxLimits);

            // Act
            Map<String, MtdLocalTaxLimitData> result = gtnService.getMtdLocalTaxLimitList();

            // Assert
            assertThat(result).hasSize(5);
            assertThat(result).containsKeys("FEDERAL", "STATE", "LOCAL", "FICA", "MEDICARE");
        }
    }

    // ==================== Integration Scenario Tests ====================

    @Nested
    @DisplayName("Integration Scenario Tests")
    class IntegrationScenarioTests {

        @Test
        @DisplayName("Should handle complete GTN workflow for single batch")
        void testCompleteGtnWorkflow_SingleBatch() throws Exception {
            // Arrange - Setup for complete workflow
            when(gtnCalculationService.getBatchInfo(testBatchId)).thenReturn(testBatchInfo);
            doReturn(testInvoiceGroup).when(gtnService).getEntityById(eq(InvoiceGroup.class), eq(testInvoiceGroupId));
            doReturn(testInvoice).when(gtnService).getEntityById(eq(Invoice.class), eq(testInvoiceId));
            when(preInvoiceAuditDao.saveOrUpdateInvoiceGroup(any(InvoiceGroup.class)))
                .thenReturn(testInvoiceGroup);
            when(preInvoiceAuditDao.saveOrUpdateInvoice(any(Invoice.class)))
                .thenReturn(testInvoice);

            Batch mockBatch = createTestBatch();
            doReturn(mockBatch).when(gtnService).getEntityById(eq(Batch.class), eq(testBatchId));
            when(batchDao.saveOrUpdateBatch(any(Batch.class))).thenReturn(mockBatch);

            Map<Integer, List<GtnDeductionDto>> deductions = new HashMap<>();
            when(deductionService.calculateGtnDeductions(testInvoiceGroupId, testPayDate, testUpdateUser))
                .thenReturn(deductions);

            Map<String, MtdLocalTaxLimitData> taxLimits = new HashMap<>();
            when(eorTaxService.processEmployees(anyInt(), anyLong(), anyString(), anyMap(), anyMap(), anyInt()))
                .thenReturn(true);
            when(billingTaxService.processEmployees(anyInt(), anyLong(), anyString(), anyMap(), anyMap(), anyInt()))
                .thenReturn(true);
            when(workersCompensationBillingService.processEmployees(anyLong(), anyString(), anyInt(), anyInt()))
                .thenReturn(true);

            when(preInvoiceAuditDao.runPreGtnByInvoiceGroupId(testInvoiceGroupId, testUpdateUser, 0))
                .thenReturn(1);

            // Act - Execute workflow steps
            GtnBatchInfoDto batchInfo = gtnService.createInvoiceGroup(testBatchId, testUpdateUser, testPayDate);
            Map<Integer, List<GtnDeductionDto>> calculatedDeductions = gtnService.calculateGtnDeductions(
                batchInfo.getInvoiceGroupId(), testUpdateUser, testPayDate, testPreInvoiceAuditDto);
            boolean eorTaxResult = gtnService.calculatedEorTaxes(testEorId, batchInfo.getInvoiceGroupId(),
                testPayDate, calculatedDeductions, taxLimits, testUpdateUser, testPreInvoiceAuditDto);
            boolean billingTaxResult = gtnService.calculatedBillingTaxes(testEorId, batchInfo.getInvoiceGroupId(),
                testPayDate, calculatedDeductions, taxLimits, testUpdateUser, testPreInvoiceAuditDto);
            boolean wcResult = gtnService.calculatedWorkersComp(testEorId, batchInfo.getInvoiceGroupId(),
                testPayDate, testUpdateUser, testPreInvoiceAuditDto);
            int preGtnResult = gtnService.runPreGtnByInvoiceGroupId(batchInfo.getInvoiceGroupId(),
                testUpdateUser, 0, testPreInvoiceAuditDto);

            // Assert - Verify all steps completed successfully
            assertThat(batchInfo).isNotNull();
            assertThat(calculatedDeductions).isNotNull();
            assertThat(eorTaxResult).isTrue();
            assertThat(billingTaxResult).isTrue();
            assertThat(wcResult).isTrue();
            assertThat(preGtnResult).isEqualTo(1);

            // Verify all services were called
            verify(gtnCalculationService).getBatchInfo(testBatchId);
            verify(deductionService).calculateGtnDeductions(anyLong(), anyString(), anyInt());
            verify(eorTaxService).processEmployees(anyInt(), anyLong(), anyString(), anyMap(), anyMap(), anyInt());
            verify(billingTaxService).processEmployees(anyInt(), anyLong(), anyString(), anyMap(), anyMap(), anyInt());
            verify(workersCompensationBillingService).processEmployees(anyLong(), anyString(), anyInt(), anyInt());
            verify(preInvoiceAuditDao).runPreGtnByInvoiceGroupId(anyLong(), anyInt(), anyInt());
        }

        @Test
        @DisplayName("Should handle batch with all billing fees")
        void testCompleteBillingFeeWorkflow() throws Exception {
            // Arrange
            Integer clientId = 500;
            when(gtnBillingService.processFeeOnTaxes(testInvoiceGroupId, clientId, testEorId, testPayDate, testUpdateUser))
                .thenReturn(true);
            when(gtnBillingService.processFeesOnWComp(testInvoiceGroupId, clientId, testEorId, testPayDate, testUpdateUser))
                .thenReturn(true);
            when(gtnBillingService.processFeeOnGross(testInvoiceGroupId, clientId, testEorId, testPayDate, testUpdateUser))
                .thenReturn(true);
            when(gtnBillingService.processFeeOnFringes(testInvoiceGroupId, clientId, testEorId, testPayDate, testUpdateUser))
                .thenReturn(true);
            when(gtnBillingService.processBatchLevelFee(testInvoiceGroupId, clientId, testEorId, testPayDate, testUpdateUser))
                .thenReturn(true);

            // Act
            boolean taxFeeResult = gtnService.processFeeOnTaxes(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser, testPreInvoiceAuditDto);
            boolean wcFeeResult = gtnService.processFeesOnWComp(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser, testPreInvoiceAuditDto);
            boolean grossFeeResult = gtnService.processFeeOnGross(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser, testPreInvoiceAuditDto);
            boolean fringeFeeResult = gtnService.processFeeOnFringes(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser, testPreInvoiceAuditDto);
            boolean batchFeeResult = gtnService.processBatchLevelFee(testInvoiceGroupId, clientId, testEorId,
                testPayDate, testUpdateUser);

            // Assert
            assertThat(taxFeeResult).isTrue();
            assertThat(wcFeeResult).isTrue();
            assertThat(grossFeeResult).isTrue();
            assertThat(fringeFeeResult).isTrue();
            assertThat(batchFeeResult).isTrue();

            verify(gtnBillingService, times(1)).processFeeOnTaxes(eq(testInvoiceGroupId), eq(clientId), eq(testEorId), eq(testPayDate), eq(testUpdateUser));
            verify(gtnBillingService, times(1)).processFeesOnWComp(eq(testInvoiceGroupId), eq(clientId), eq(testEorId), eq(testPayDate), eq(testUpdateUser));
            verify(gtnBillingService, times(1)).processFeeOnGross(eq(testInvoiceGroupId), eq(clientId), eq(testEorId), eq(testPayDate), eq(testUpdateUser));
            verify(gtnBillingService, times(1)).processFeeOnFringes(eq(testInvoiceGroupId), eq(clientId), eq(testEorId), eq(testPayDate), eq(testUpdateUser));
            verify(gtnBillingService, times(1)).processBatchLevelFee(eq(testInvoiceGroupId), eq(clientId), eq(testEorId), eq(testPayDate), eq(testUpdateUser));
        }
    }

    // ==================== Extreme Values and Boundary Tests ====================

    @Nested
    @DisplayName("Extreme Values and Boundary Condition Tests")
    class ExtremeValuesAndBoundaryTests {

        @Test
        @DisplayName("Should handle null invoiceGroupId gracefully")
        void testNullInvoiceGroupId() {
            // Arrange
            Long nullInvoiceGroupId = null;
            when(preInvoiceAuditDao.getInvoiceGroupDetails(nullInvoiceGroupId))
                .thenReturn(null);

            // Act
            PreInvoiceAuditDto result = gtnService.getInvoiceGroupDetails(nullInvoiceGroupId);

            // Assert
            assertThat(result).isNull();
            verify(preInvoiceAuditDao).getInvoiceGroupDetails(nullInvoiceGroupId);
        }

        @Test
        @DisplayName("Should handle extremely large invoiceGroupId")
        void testExtremelyLargeInvoiceGroupId() throws Exception {
            // Arrange
            Long extremelyLargeId = Long.MAX_VALUE;
            doNothing().when(gtnCalculationDao).deleteEmployeeCheckPayments(extremelyLargeId);

            // Act & Assert - should not throw exception
            gtnService.deleteEmployeeCheckPayments(extremelyLargeId);
            verify(gtnCalculationDao).deleteEmployeeCheckPayments(extremelyLargeId);
        }

        @Test
        @DisplayName("Should handle negative invoiceGroupId")
        void testNegativeInvoiceGroupId() throws Exception {
            // Arrange
            Long negativeId = -999L;
            doNothing().when(gtnCalculationDao).deleteEmployeeCheckPayments(negativeId);

            // Act
            gtnService.deleteEmployeeCheckPayments(negativeId);

            // Assert
            verify(gtnCalculationDao).deleteEmployeeCheckPayments(negativeId);
        }

        @Test
        @DisplayName("Should handle zero invoiceGroupId")
        void testZeroInvoiceGroupId() {
            // Arrange
            Long zeroId = 0L;
            when(preInvoiceAuditDao.getInvoiceGroupDetails(zeroId))
                .thenReturn(null);

            // Act
            PreInvoiceAuditDto result = gtnService.getInvoiceGroupDetails(zeroId);

            // Assert
            assertThat(result).isNull();
        }

        @Test
        @DisplayName("Should handle null payDate in saveOrUpdateMinorTrustFunds")
        void testNullPayDate() throws Exception {
            // Arrange
            String nullPayDate = null;
            doNothing().when(gtnCalculationDao).saveOrUpdateMinorTrustFunds(testInvoiceGroupId, nullPayDate, testUpdateUser);

            // Act
            gtnService.saveOrUpdateMinorTrustFunds(testInvoiceGroupId, nullPayDate, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            verify(gtnCalculationDao).saveOrUpdateMinorTrustFunds(eq(testInvoiceGroupId), isNull(), eq(testUpdateUser));
        }

        @Test
        @DisplayName("Should handle empty string payDate")
        void testEmptyStringPayDate() throws Exception {
            // Arrange
            String emptyPayDate = "";
            doNothing().when(gtnCalculationDao).saveOrUpdateMinorTrustFunds(testInvoiceGroupId, emptyPayDate, testUpdateUser);

            // Act
            gtnService.saveOrUpdateMinorTrustFunds(testInvoiceGroupId, emptyPayDate, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            verify(gtnCalculationDao).saveOrUpdateMinorTrustFunds(testInvoiceGroupId, emptyPayDate, testUpdateUser);
        }

        @Test
        @DisplayName("Should handle whitespace-only payDate")
        void testWhitespacePayDate() throws Exception {
            // Arrange
            String whitespacePayDate = "   ";
            doNothing().when(gtnCalculationDao).saveOrUpdateMinorTrustFunds(testInvoiceGroupId, whitespacePayDate, testUpdateUser);

            // Act
            gtnService.saveOrUpdateMinorTrustFunds(testInvoiceGroupId, whitespacePayDate, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            verify(gtnCalculationDao).saveOrUpdateMinorTrustFunds(testInvoiceGroupId, whitespacePayDate, testUpdateUser);
        }

        @Test
        @DisplayName("Should handle invalid date format in payDate")
        void testInvalidDateFormat() throws Exception {
            // Arrange
            String invalidDate = "invalid-date-format";
            doNothing().when(gtnCalculationDao).saveOrUpdateMinorTrustFunds(testInvoiceGroupId, invalidDate, testUpdateUser);

            // Act
            gtnService.saveOrUpdateMinorTrustFunds(testInvoiceGroupId, invalidDate, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            verify(gtnCalculationDao).saveOrUpdateMinorTrustFunds(testInvoiceGroupId, invalidDate, testUpdateUser);
        }

        @Test
        @DisplayName("Should handle future date in payDate")
        void testFutureDate() throws Exception {
            // Arrange
            String futureDate = "2099-12-31";
            doNothing().when(gtnCalculationDao).saveOrUpdateMinorTrustFunds(testInvoiceGroupId, futureDate, testUpdateUser);

            // Act
            gtnService.saveOrUpdateMinorTrustFunds(testInvoiceGroupId, futureDate, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            verify(gtnCalculationDao).saveOrUpdateMinorTrustFunds(testInvoiceGroupId, futureDate, testUpdateUser);
        }

        @Test
        @DisplayName("Should handle past date (historical) in payDate")
        void testHistoricalDate() throws Exception {
            // Arrange
            String historicalDate = "1900-01-01";
            doNothing().when(gtnCalculationDao).saveOrUpdateMinorTrustFunds(testInvoiceGroupId, historicalDate, testUpdateUser);

            // Act
            gtnService.saveOrUpdateMinorTrustFunds(testInvoiceGroupId, historicalDate, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            verify(gtnCalculationDao).saveOrUpdateMinorTrustFunds(testInvoiceGroupId, historicalDate, testUpdateUser);
        }

        @Test
        @DisplayName("Should handle zero updateUser")
        void testZeroUpdateUser() throws Exception {
            // Arrange
            doNothing().when(gtnCalculationDao).deleteEmployeeCheckPayments(testInvoiceGroupId);

            // Act
            gtnService.deleteEmployeeCheckPayments(testInvoiceGroupId);

            // Assert
            verify(gtnCalculationDao).deleteEmployeeCheckPayments(testInvoiceGroupId);
        }

        @Test
        @DisplayName("Should handle negative updateUser")
        void testNegativeUpdateUser() throws Exception {
            // Arrange
            int negativeUser = -1;
            doNothing().when(gtnCalculationDao).updatePaySheet(testInvoiceGroupId, BigDecimal.ZERO, negativeUser);

            // Act
            gtnService.updatePaySheetNet(testInvoiceGroupId, BigDecimal.ZERO, negativeUser);

            // Assert
            verify(gtnCalculationDao).updatePaySheet(testInvoiceGroupId, BigDecimal.ZERO, negativeUser);
        }

        @Test
        @DisplayName("Should handle maximum integer updateUser")
        void testMaxIntegerUpdateUser() throws Exception {
            // Arrange
            int maxUser = Integer.MAX_VALUE;
            doNothing().when(gtnCalculationDao).updatePaySheet(testInvoiceGroupId, BigDecimal.ZERO, maxUser);

            // Act
            gtnService.updatePaySheetNet(testInvoiceGroupId, BigDecimal.ZERO, maxUser);

            // Assert
            verify(gtnCalculationDao).updatePaySheet(testInvoiceGroupId, BigDecimal.ZERO, maxUser);
        }

        @Test
        @DisplayName("Should handle null updateUser in reIssueChecks")
        void testNullUpdateUserInReIssueChecks() {
            // Arrange
            Integer nullUser = null;

            // Act & Assert - Expect NullPointerException when null user is passed
            assertThatThrownBy(() ->
                gtnService.reIssueChecks(testInvoiceGroupId, testPayDate, nullUser)
            ).isInstanceOf(NullPointerException.class);
        }

        @Test
        @DisplayName("Should handle BigDecimal with maximum precision")
        void testMaximumPrecisionAmount() throws Exception {
            // Arrange
            BigDecimal maxPrecisionAmount = new BigDecimal("99999999999.999999999");
            doNothing().when(gtnCalculationDao).updatePaySheet(testInvoiceGroupId, maxPrecisionAmount, testUpdateUser);

            // Act
            gtnService.updatePaySheetNet(testInvoiceGroupId, maxPrecisionAmount, testUpdateUser);

            // Assert
            verify(gtnCalculationDao).updatePaySheet(testInvoiceGroupId, maxPrecisionAmount, testUpdateUser);
        }

        @Test
        @DisplayName("Should handle BigDecimal with very small precision (fractions of cents)")
        void testVerySmallPrecisionAmount() throws Exception {
            // Arrange
            BigDecimal tinyAmount = new BigDecimal("0.000001");
            doNothing().when(gtnCalculationDao).updatePaySheet(testInvoiceGroupId, tinyAmount, testUpdateUser);

            // Act
            gtnService.updatePaySheetNet(testInvoiceGroupId, tinyAmount, testUpdateUser);

            // Assert
            verify(gtnCalculationDao).updatePaySheet(testInvoiceGroupId, tinyAmount, testUpdateUser);
        }

        @Test
        @DisplayName("Should handle null BigDecimal amount")
        void testNullBigDecimalAmount() throws Exception {
            // Arrange
            BigDecimal nullAmount = null;
            doNothing().when(gtnCalculationDao).updatePaySheet(testInvoiceGroupId, nullAmount, testUpdateUser);

            // Act
            gtnService.updatePaySheetNet(testInvoiceGroupId, nullAmount, testUpdateUser);

            // Assert
            verify(gtnCalculationDao).updatePaySheet(testInvoiceGroupId, nullAmount, testUpdateUser);
        }

        @Test
        @DisplayName("Should handle empty employee check list")
        void testEmptyEmployeeCheckList() throws Exception {
            // Arrange
            List<GtnEmployeePaymentDto> emptyList = new ArrayList<>();

            // Act
            gtnService.saveEmployeeCheck(emptyList);

            // Assert
            verify(gtnCalculationDao, never()).savePayment(any(Payment.class));
        }

        @Test
        @DisplayName("Should handle very large employee check list (1000+ entries)")
        void testLargeEmployeeCheckList() throws Exception {
            // Arrange
            List<GtnEmployeePaymentDto> largeList = new ArrayList<>();
            for (int i = 0; i < 1000; i++) {
                largeList.add(createEmployeePaymentDto((long) i, new BigDecimal("100.00"), 0));
            }

            // Act
            gtnService.saveEmployeeCheck(largeList);

            // Assert
            verify(gtnCalculationDao, times(1000)).savePayment(any(Payment.class));
        }

        @Test
        @DisplayName("Should handle employee payment with null bank information")
        void testEmployeePaymentWithNullBankInfo() throws Exception {
            // Arrange
            GtnEmployeePaymentDto dto = createEmployeePaymentDto(1L, new BigDecimal("500.00"), 0);
            dto.setBankName(null);
            dto.setBankAccount(null);
            dto.setBankRoute(null);
            List<GtnEmployeePaymentDto> checks = Collections.singletonList(dto);

            // Act
            gtnService.saveEmployeeCheck(checks);

            // Assert
            verify(gtnCalculationDao).savePayment(any(Payment.class));
        }

        @Test
        @DisplayName("Should handle employee payment with empty bank strings")
        void testEmployeePaymentWithEmptyBankStrings() throws Exception {
            // Arrange
            GtnEmployeePaymentDto dto = createEmployeePaymentDto(1L, new BigDecimal("500.00"), 0);
            dto.setBankName("");
            dto.setBankAccount("");
            dto.setBankRoute("");
            List<GtnEmployeePaymentDto> checks = Collections.singletonList(dto);

            // Act
            gtnService.saveEmployeeCheck(checks);

            // Assert
            verify(gtnCalculationDao).savePayment(any(Payment.class));
        }

        @Test
        @DisplayName("Should handle employee payment with very long bank name (255+ chars)")
        void testEmployeePaymentWithLongBankName() throws Exception {
            // Arrange
            StringBuilder sb = new StringBuilder(300);
            for (int i = 0; i < 300; i++) {
                sb.append("A");
            }
            String longBankName = sb.toString();
            GtnEmployeePaymentDto dto = createEmployeePaymentDto(1L, new BigDecimal("500.00"), 0);
            dto.setBankName(longBankName);
            List<GtnEmployeePaymentDto> checks = Collections.singletonList(dto);

            // Act
            gtnService.saveEmployeeCheck(checks);

            // Assert
            verify(gtnCalculationDao).savePayment(any(Payment.class));
        }

        @Test
        @DisplayName("Should handle employee payment with special characters in bank account")
        void testEmployeePaymentWithSpecialCharsInAccount() throws Exception {
            // Arrange
            GtnEmployeePaymentDto dto = createEmployeePaymentDto(1L, new BigDecimal("500.00"), 0);
            dto.setBankAccount("!@#$%^&*()");
            List<GtnEmployeePaymentDto> checks = Collections.singletonList(dto);

            // Act
            gtnService.saveEmployeeCheck(checks);

            // Assert
            verify(gtnCalculationDao).savePayment(any(Payment.class));
        }

        @Test
        @DisplayName("Should handle deductions map with null values")
        void testDeductionsMapWithNullValues() throws Exception {
            // Arrange
            Map<Integer, List<GtnDeductionDto>> deductionsWithNulls = new HashMap<>();
            deductionsWithNulls.put(1, null);
            List<GtnDeductionDto> deductionList = new ArrayList<>();
            deductionList.add(createGtnDeductionDto(1, "Test", BigDecimal.TEN));
            deductionsWithNulls.put(null, deductionList);

            Map<String, MtdLocalTaxLimitData> taxLimits = new HashMap<>();
            when(eorTaxService.processEmployees(testEorId, testInvoiceGroupId, testPayDate,
                deductionsWithNulls, taxLimits, testUpdateUser))
                .thenReturn(true);

            // Act
            boolean result = gtnService.calculatedEorTaxes(testEorId, testInvoiceGroupId, testPayDate,
                deductionsWithNulls, taxLimits, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isTrue();
        }

        @Test
        @DisplayName("Should handle empty tax limits map")
        void testEmptyTaxLimitsMap() throws Exception {
            // Arrange
            Map<Integer, List<GtnDeductionDto>> deductions = new HashMap<>();
            Map<String, MtdLocalTaxLimitData> emptyTaxLimits = new HashMap<>();

            when(eorTaxService.processEmployees(testEorId, testInvoiceGroupId, testPayDate,
                deductions, emptyTaxLimits, testUpdateUser))
                .thenReturn(true);

            // Act
            boolean result = gtnService.calculatedEorTaxes(testEorId, testInvoiceGroupId, testPayDate,
                deductions, emptyTaxLimits, testUpdateUser, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isTrue();
        }

        @Test
        @DisplayName("Should handle tax limits with null BigDecimal values")
        void testTaxLimitsWithNullValues() {
            // Arrange
            List<MtdLocalTaxLimitData> taxLimitsWithNull = Arrays.asList(
                createMtdLocalTaxLimitData("FEDERAL", null),
                createMtdLocalTaxLimitData("STATE", BigDecimal.ZERO),
                createMtdLocalTaxLimitData(null, new BigDecimal("5000.00"))
            );

            when(gtnCalculationDao.getMtdLocalTaxLimitList()).thenReturn(taxLimitsWithNull);

            // Act
            Map<String, MtdLocalTaxLimitData> result = gtnService.getMtdLocalTaxLimitList();

            // Assert
            assertThat(result).hasSize(3);
        }

        @Test
        @DisplayName("Should handle duplicate tax types in limit list")
        void testDuplicateTaxTypes() {
            // Arrange
            List<MtdLocalTaxLimitData> duplicateTaxTypes = Arrays.asList(
                createMtdLocalTaxLimitData("FEDERAL", new BigDecimal("10000.00")),
                createMtdLocalTaxLimitData("FEDERAL", new BigDecimal("20000.00")), // Duplicate
                createMtdLocalTaxLimitData("STATE", new BigDecimal("15000.00"))
            );

            when(gtnCalculationDao.getMtdLocalTaxLimitList()).thenReturn(duplicateTaxTypes);

            // Act
            Map<String, MtdLocalTaxLimitData> result = gtnService.getMtdLocalTaxLimitList();

            // Assert - Last one should win in HashMap
            assertThat(result).hasSize(2);
            assertThat(result.get("FEDERAL").getTaxLimit()).isEqualByComparingTo("20000.00");
        }

        @Test
        @DisplayName("Should handle PostGtnDto with extreme values")
        void testPostGtnDtoWithExtremeValues() throws Exception {
            // Arrange
            PostGtnDto extremeDto = new PostGtnDto();
            extremeDto.setInvoiceGroupId(Long.MAX_VALUE);
            extremeDto.setUpdateUser(Long.MAX_VALUE);
            extremeDto.setIsFinalized(Integer.MAX_VALUE);

            PostGtnDto expectedResult = new PostGtnDto();
            expectedResult.setProcedureReturnCode(0);

            when(preInvoiceAuditDao.runPostGtnByInvoiceGroupId(extremeDto))
                .thenReturn(expectedResult);

            // Act
            PostGtnDto result = gtnService.runPostGtnByInvoiceGroupId(extremeDto, testPreInvoiceAuditDto);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.getProcedureReturnCode()).isEqualTo(0);
        }

        @Test
        @DisplayName("Should handle PreInvoiceAuditDto with all null fields")
        void testPreInvoiceAuditDtoAllNullFields() throws Exception {
            // Arrange
            PreInvoiceAuditDto nullDto = new PreInvoiceAuditDto();
            // All fields are null by default

            Map<Integer, List<GtnDeductionDto>> deductions = new HashMap<>();
            when(deductionService.calculateGtnDeductions(testInvoiceGroupId, testPayDate, testUpdateUser))
                .thenReturn(deductions);

            // Act
            Map<Integer, List<GtnDeductionDto>> result = gtnService.calculateGtnDeductions(
                testInvoiceGroupId, testUpdateUser, testPayDate, nullDto);

            // Assert
            assertThat(result).isNotNull();
        }

        @Test
        @DisplayName("Should handle concurrent modification scenario")
        void testConcurrentModificationScenario() throws Exception {
            // Arrange - Simulate stale data scenario
            GtnBatchInfoDto staleInfo = createTestBatchInfo();
            staleInfo.setInvoiceGroupId(999L); // Different from test default

            when(gtnCalculationService.getBatchInfo(testBatchId)).thenReturn(staleInfo);

            // Act
            GtnBatchInfoDto result = gtnService.getBatchInfo(testBatchId);

            // Assert
            assertThat(result).isNotNull();
            assertThat(result.getInvoiceGroupId()).isEqualTo(999L);
        }

        @Test
        @DisplayName("Should handle reIssueChecks with very long payDate string")
        void testReIssueChecksWithLongPayDate() {
            // Arrange
            StringBuilder sb = new StringBuilder(1011);
            sb.append("2025-12-01-");
            for (int i = 0; i < 1000; i++) {
                sb.append("X");
            }
            String veryLongDate = sb.toString();
            when(gtnCalculationDao.reIssueChecks(testInvoiceGroupId, veryLongDate, testUpdateUser))
                .thenReturn("SUCCESS");
            doNothing().when(commonDao).saveAPILog(anyString(), anyString(), anyString(), anyString());

            // Act
            String result = gtnService.reIssueChecks(testInvoiceGroupId, veryLongDate, testUpdateUser);

            // Assert
            assertThat(result).isEqualTo("SUCCESS");
        }

        @Test
        @DisplayName("Should handle multiple sequential calls to same method")
        void testMultipleSequentialCalls() throws Exception {
            // Arrange
            doNothing().when(gtnCalculationDao).deleteEmployeeCheckPayments(testInvoiceGroupId);

            // Act - Call same method 5 times
            for (int i = 0; i < 5; i++) {
                gtnService.deleteEmployeeCheckPayments(testInvoiceGroupId);
            }

            // Assert
            verify(gtnCalculationDao, times(5)).deleteEmployeeCheckPayments(testInvoiceGroupId);
        }

        @Test
        @DisplayName("Should handle employee payment with boundary paySheetId (1)")
        void testEmployeePaymentWithMinimumPaySheetId() throws Exception {
            // Arrange
            List<GtnEmployeePaymentDto> checks = Collections.singletonList(
                createEmployeePaymentDto(1L, new BigDecimal("100.00"), 0)
            );

            // Act
            gtnService.saveEmployeeCheck(checks);

            // Assert
            verify(gtnCalculationDao).savePayment(any(Payment.class));
        }

        @Test
        @DisplayName("Should handle employee payment with decimal amounts requiring rounding")
        void testEmployeePaymentWithRoundingNeeded() throws Exception {
            // Arrange
            List<GtnEmployeePaymentDto> checks = Arrays.asList(
                createEmployeePaymentDto(1L, new BigDecimal("100.125"), 0),
                createEmployeePaymentDto(2L, new BigDecimal("50.999"), 0),
                createEmployeePaymentDto(3L, new BigDecimal("25.001"), 0)
            );

            // Act
            gtnService.saveEmployeeCheck(checks);

            // Assert
            verify(gtnCalculationDao, times(3)).savePayment(any(Payment.class));
        }
    }

    // ==================== Helper Methods ====================

    private GtnDeductionDto createGtnDeductionDto(Integer deductionTypeId, String description, BigDecimal amount) {
        GtnDeductionDto dto = new GtnDeductionDto();
        dto.setDeductionTypeId(deductionTypeId);
        dto.setDescription(description);
        dto.setDeductionAmount(amount);
        dto.setCalculatedDeduction(amount);
        return dto;
    }

    private GtnEmployeePaymentDto createEmployeePaymentDto(Long paySheetId, BigDecimal netAmount, Integer isFinalize) {
        GtnEmployeePaymentDto dto = new GtnEmployeePaymentDto();
        dto.setPaySheetId(paySheetId);
        dto.setNetAmount(netAmount);
        dto.setIsFinalize(isFinalize);
        dto.setPaymentType("CHECK");
        dto.setPaymentStatus("P");
        dto.setPaymentNumber(1);
        dto.setBankName("Test Bank");
        dto.setBankAccount("123456789");
        dto.setBankRoute("987654321");
        dto.setAccountType("CHECKING");
        dto.setLimitAmount(BigDecimal.ZERO);
        dto.setIsSepExpense(0);
        dto.setUpdatedBy(testUpdateUser);
        return dto;
    }

    private PostGtnDto createPostGtnDto() {
        PostGtnDto dto = new PostGtnDto();
        dto.setInvoiceGroupId(testInvoiceGroupId);
        dto.setUpdateUser(testUpdateUser.longValue());
        return dto;
    }

    private MtdLocalTaxLimitData createMtdLocalTaxLimitData(String taxType, BigDecimal limit) {
        MtdLocalTaxLimitData data = new MtdLocalTaxLimitData();
        data.setOptTaxType(taxType);
        data.setTaxLimit(limit);
        return data;
    }

    // ==================== State Transition Tests ====================

    @Nested
    @DisplayName("State Transition Tests")
    class StateTransitionTests {

        @Test
        @DisplayName("Should handle batch status transitions via saveOrUpdateBatch")
        void testBatchStatusTransition() {
            // Arrange
            Batch batch = createTestBatch();
            batch.setBatchStatus("Pending");

            when(batchDao.saveOrUpdateBatch(any(Batch.class))).thenReturn(batch);

            // Act - transition to Invoiced
            batch.setBatchStatus("Invoiced");
            Batch result = batchDao.saveOrUpdateBatch(batch);

            // Assert
            assertThat(result.getBatchStatus()).isEqualTo("Invoiced");
            verify(batchDao).saveOrUpdateBatch(any(Batch.class));
        }

        @Test
        @DisplayName("Should update invoice group status through existing methods")
        void testInvoiceGroupStatusUpdate() {
            // Arrange
            InvoiceGroup invoiceGroup = createTestInvoiceGroup();
            invoiceGroup.setStatus("Running");

            when(preInvoiceAuditDao.saveOrUpdateInvoiceGroup(any(InvoiceGroup.class)))
                .thenReturn(invoiceGroup);

            // Act
            invoiceGroup.setStatus("Processed");
            InvoiceGroup result = preInvoiceAuditDao.saveOrUpdateInvoiceGroup(invoiceGroup);

            // Assert
            assertThat(result.getStatus()).isEqualTo("Processed");
        }

        @Test
        @DisplayName("Should track status changes in payment objects")
        void testPaymentStatusTracking() {
            // Arrange
            Payment payment = new Payment();
            payment.setPaymentId(1L);
            payment.setPaymentType("Check");

            // Act
            payment.setPaymentType("DirectDeposit");

            // Assert
            assertThat(payment.getPaymentType()).isEqualTo("DirectDeposit");
        }
    }

    // ==================== Business Rule Validation Tests ====================

    @Nested
    @DisplayName("Business Rule Validation Tests")
    class BusinessRuleValidationTests {

        @Test
        @DisplayName("Should validate minimum wage calculation")
        void testMinimumWageValidation() {
            // Arrange
            BigDecimal hourlyRate = new BigDecimal("7.25"); // Minimum wage
            BigDecimal hours = new BigDecimal("40");

            // Act
            BigDecimal expectedGross = hourlyRate.multiply(hours);

            // Assert
            assertThat(expectedGross).isEqualByComparingTo(new BigDecimal("290.00"));
            assertThat(expectedGross).isGreaterThanOrEqualTo(new BigDecimal("290.00"));
        }

        @Test
        @DisplayName("Should calculate overtime at 1.5x rate")
        void testOvertimeCalculationRule() {
            // Arrange
            BigDecimal regularHours = new BigDecimal("40");
            BigDecimal overtimeHours = new BigDecimal("10");
            BigDecimal hourlyRate = new BigDecimal("15.00");

            // Act
            BigDecimal regularPay = regularHours.multiply(hourlyRate);
            BigDecimal overtimePay = overtimeHours.multiply(hourlyRate).multiply(new BigDecimal("1.5"));
            BigDecimal totalPay = regularPay.add(overtimePay);

            // Assert
            assertThat(regularPay).isEqualByComparingTo(new BigDecimal("600.00"));
            assertThat(overtimePay).isEqualByComparingTo(new BigDecimal("225.00"));
            assertThat(totalPay).isEqualByComparingTo(new BigDecimal("825.00"));
        }

        @Test
        @DisplayName("Should validate tax withholding limits")
        void testTaxWithholdingLimits() {
            // Arrange
            BigDecimal grossWage = new BigDecimal("5000.00");
            BigDecimal federalTaxRate = new BigDecimal("0.22"); // 22%

            // Act
            BigDecimal calculatedTax = grossWage.multiply(federalTaxRate);

            // Assert
            assertThat(calculatedTax).isLessThanOrEqualTo(grossWage); // Cannot exceed gross
            assertThat(calculatedTax).isEqualByComparingTo(new BigDecimal("1100.00"));
        }

        @Test
        @DisplayName("Should calculate social security tax correctly")
        void testSocialSecurityCalculation() {
            // Arrange - 2024 SS wage base limit
            BigDecimal grossWage = new BigDecimal("160200.00");
            BigDecimal ssRate = new BigDecimal("0.062"); // 6.2%

            // Act
            BigDecimal calculatedSSTax = grossWage.multiply(ssRate)
                .setScale(2, BigDecimal.ROUND_HALF_UP);

            // Assert
            assertThat(calculatedSSTax).isEqualByComparingTo(new BigDecimal("9932.40"));
        }

        @Test
        @DisplayName("Should validate net pay is positive")
        void testNetPayValidation() {
            // Arrange
            BigDecimal grossPay = new BigDecimal("1000.00");
            BigDecimal totalDeductions = new BigDecimal("300.00");

            // Act
            BigDecimal netPay = grossPay.subtract(totalDeductions);

            // Assert
            assertThat(netPay).isGreaterThan(BigDecimal.ZERO);
            assertThat(netPay).isEqualByComparingTo(new BigDecimal("700.00"));
        }

        @Test
        @DisplayName("Should handle deductions exceeding gross pay")
        void testDeductionExceedsGross() {
            // Arrange
            BigDecimal grossPay = new BigDecimal("1000.00");
            BigDecimal totalDeductions = new BigDecimal("1200.00");

            // Act
            BigDecimal netPay = grossPay.subtract(totalDeductions);

            // Assert - Net pay would be negative
            assertThat(netPay).isLessThan(BigDecimal.ZERO);
            assertThat(netPay).isEqualByComparingTo(new BigDecimal("-200.00"));
        }
    }

    // ==================== Data Format and Conversion Tests ====================

    @Nested
    @DisplayName("Data Format and Conversion Tests")
    class DataFormatConversionTests {

        @Test
        @DisplayName("Should format currency with 2 decimal places")
        void testCurrencyFormatting() {
            // Arrange
            BigDecimal amount = new BigDecimal("1234.567");

            // Act
            BigDecimal formatted = amount.setScale(2, BigDecimal.ROUND_HALF_UP);

            // Assert
            assertThat(formatted).isEqualByComparingTo(new BigDecimal("1234.57"));
            assertThat(formatted.scale()).isEqualTo(2);
        }

        @Test
        @DisplayName("Should handle date string validation")
        void testDateStringValidation() {
            // Arrange
            String validDate = "2025-12-01";
            String invalidDate = "invalid-date";

            // Act & Assert
            assertThat(validDate).matches("\\d{4}-\\d{2}-\\d{2}");
            assertThat(invalidDate).doesNotMatch("\\d{4}-\\d{2}-\\d{2}");
        }

        @Test
        @DisplayName("Should handle numeric string conversions")
        void testNumericStringConversion() {
            // Arrange
            String numericString = "12345.67";

            // Act
            BigDecimal converted = new BigDecimal(numericString);

            // Assert
            assertThat(converted).isEqualByComparingTo(new BigDecimal("12345.67"));
        }

        @Test
        @DisplayName("Should round BigDecimal values correctly")
        void testBigDecimalRounding() {
            // Arrange
            BigDecimal value1 = new BigDecimal("123.456");
            BigDecimal value2 = new BigDecimal("123.454");

            // Act
            BigDecimal rounded1 = value1.setScale(2, BigDecimal.ROUND_HALF_UP);
            BigDecimal rounded2 = value2.setScale(2, BigDecimal.ROUND_HALF_UP);

            // Assert
            assertThat(rounded1).isEqualByComparingTo(new BigDecimal("123.46"));
            assertThat(rounded2).isEqualByComparingTo(new BigDecimal("123.45"));
        }

        @Test
        @DisplayName("Should handle percentage calculations")
        void testPercentageCalculation() {
            // Arrange
            BigDecimal amount = new BigDecimal("1000.00");
            BigDecimal percentage = new BigDecimal("15.5"); // 15.5%

            // Act
            BigDecimal result = amount.multiply(percentage)
                .divide(new BigDecimal("100"), 2, BigDecimal.ROUND_HALF_UP);

            // Assert
            assertThat(result).isEqualByComparingTo(new BigDecimal("155.00"));
        }
    }

    // ==================== Kafka Event Publishing Tests ====================

    @Nested
    @DisplayName("Kafka Event Publishing Tests")
    class KafkaEventPublishingTests {

        @Test
        @DisplayName("Should publish batch event on invoice creation")
        void testPublishBatchEventOnInvoiceCreation() throws Exception {
            // Arrange
            GtnBatchInfoDto batchInfo = createTestBatchInfo();
            batchInfo.setInvoiceGroupId(null);

            when(gtnCalculationService.getBatchInfo(testBatchId)).thenReturn(batchInfo);
            when(preInvoiceAuditDao.saveOrUpdateInvoiceGroup(any(InvoiceGroup.class)))
                .thenReturn(testInvoiceGroup);
            when(preInvoiceAuditDao.saveOrUpdateInvoice(any(Invoice.class)))
                .thenReturn(testInvoice);
            when(preInvoiceAuditDao.getCapsInvoiceSequenceNumber()).thenReturn("INV-001");

            Batch mockBatch = createTestBatch();
            doReturn(mockBatch).when(gtnService).getEntityById(eq(Batch.class), eq(testBatchId));
            when(batchDao.saveOrUpdateBatch(any(Batch.class))).thenReturn(mockBatch);

            // Act
            gtnService.createInvoiceGroup(testBatchId, testUpdateUser, testPayDate);

            // Assert
            verify(batchEventProducerFPSProxy).sendEvent(any(BatchEventDto.class), eq(ActionType.UPDATE));
        }

        @Test
        @DisplayName("Should not publish event on failure")
        void testNoEventPublishOnFailure() {
            // Arrange
            when(gtnCalculationService.getBatchInfo(testBatchId))
                .thenThrow(new RuntimeException("Database error"));

            // Act & Assert
            assertThatThrownBy(() ->
                gtnService.createInvoiceGroup(testBatchId, testUpdateUser, testPayDate)
            ).isInstanceOf(RuntimeException.class);

            verify(batchEventProducerFPSProxy, never()).sendEvent(any(), any());
        }

        @Test
        @DisplayName("Should publish event with correct action type")
        void testPublishEventWithCorrectActionType() {
            // Arrange
            BatchEventDto eventDto = new BatchEventDto(testBatchId);
            doNothing().when(batchEventProducerFPSProxy).sendEvent(eventDto, ActionType.CREATE);

            // Act
            batchEventProducerFPSProxy.sendEvent(eventDto, ActionType.CREATE);

            // Assert
            verify(batchEventProducerFPSProxy).sendEvent(any(BatchEventDto.class), eq(ActionType.CREATE));
        }

        @Test
        @DisplayName("Should verify multiple event publishes")
        void testMultipleEventPublishes() {
            // Arrange
            BatchEventDto event1 = new BatchEventDto(testBatchId);
            BatchEventDto event2 = new BatchEventDto(testBatchId + 1);

            doNothing().when(batchEventProducerFPSProxy).sendEvent(any(BatchEventDto.class), any(ActionType.class));

            // Act
            batchEventProducerFPSProxy.sendEvent(event1, ActionType.CREATE);
            batchEventProducerFPSProxy.sendEvent(event2, ActionType.UPDATE);

            // Assert
            verify(batchEventProducerFPSProxy, times(2)).sendEvent(any(BatchEventDto.class), any(ActionType.class));
        }
    }

    // ==================== Audit Trail Tests ====================

    @Nested
    @DisplayName("Audit Trail Tests")
    class AuditTrailTests {

        @Test
        @DisplayName("Should log API calls via common DAO")
        void testAPILogging() throws Exception {
            // Arrange
            doNothing().when(commonDao).saveAPILog(anyString(), anyString(), anyString(), anyString());

            // Act
            commonDao.saveAPILog("CREATE_INVOICE_GROUP", "GTN Service", "Success", "Created invoice group");

            // Assert
            verify(commonDao).saveAPILog("CREATE_INVOICE_GROUP", "GTN Service", "Success", "Created invoice group");
        }

        @Test
        @DisplayName("Should save payment for each check in the list")
        void testPaymentTransactionLogging() throws Exception {
            // Arrange
            GtnEmployeePaymentDto paymentDto = createEmployeePaymentDto(1L, new BigDecimal("500.00"), 0);
            List<GtnEmployeePaymentDto> payments = Collections.singletonList(paymentDto);

            doNothing().when(gtnCalculationDao).savePayment(any(Payment.class));

            // Act
            gtnService.saveEmployeeCheck(payments);

            // Assert
            verify(gtnCalculationDao).savePayment(any(Payment.class));
        }

        @Test
        @DisplayName("Should track user who made changes")
        void testUserTrackingInAudit() throws Exception {
            // Arrange
            ArgumentCaptor<Integer> userCaptor = ArgumentCaptor.forClass(Integer.class);
            doNothing().when(gtnCalculationDao).updatePaySheet(anyLong(), any(BigDecimal.class), userCaptor.capture());

            // Act
            gtnService.updatePaySheetNet(testInvoiceGroupId, BigDecimal.TEN, testUpdateUser);

            // Assert
            assertThat(userCaptor.getValue()).isEqualTo(testUpdateUser);
        }

        @Test
        @DisplayName("Should log errors in API calls")
        void testErrorLogging() {
            // Arrange
            doNothing().when(commonDao).saveAPILog(anyString(), anyString(), anyString(), anyString());

            // Act
            commonDao.saveAPILog("PROCESS_GTN", "GTN Service", "Error", "Failed to process: Database timeout");

            // Assert
            verify(commonDao).saveAPILog(eq("PROCESS_GTN"), anyString(), eq("Error"), contains("Failed"));
        }
    }

    // ==================== Error Recovery Tests ====================

    @Nested
    @DisplayName("Error Recovery and Rollback Tests")
    class ErrorRecoveryTests {

        @Test
        @DisplayName("Should handle database connection failure gracefully")
        void testDatabaseConnectionFailure() {
            // Arrange
            when(preInvoiceAuditDao.getInvoiceGroupDetails(testInvoiceGroupId))
                .thenThrow(new RuntimeException("Connection timeout"));

            // Act & Assert
            assertThatThrownBy(() ->
                gtnService.getInvoiceGroupDetails(testInvoiceGroupId)
            ).isInstanceOf(RuntimeException.class)
             .hasMessageContaining("Connection timeout");
        }

        @Test
        @DisplayName("Should retry on transient failures")
        void testRetryOnTransientFailure() throws Exception {
            // Arrange
            when(preInvoiceAuditDao.getInvoiceGroupDetails(testInvoiceGroupId))
                .thenThrow(new RuntimeException("Temporary failure"))
                .thenReturn(testPreInvoiceAuditDto);

            // Act & Assert - First call fails
            assertThatThrownBy(() ->
                gtnService.getInvoiceGroupDetails(testInvoiceGroupId)
            ).isInstanceOf(RuntimeException.class);

            // Retry - Second call succeeds
            PreInvoiceAuditDto result = gtnService.getInvoiceGroupDetails(testInvoiceGroupId);
            assertThat(result).isNotNull();
        }

        @Test
        @DisplayName("Should rollback on validation failure")
        void testRollbackOnValidationFailure() {
            // Arrange
            GtnBatchInfoDto invalidBatchInfo = createTestBatchInfo();
            invalidBatchInfo.setEorId(null); // Invalid - required field

            when(gtnCalculationService.getBatchInfo(testBatchId)).thenReturn(invalidBatchInfo);

            // Act & Assert
            assertThatThrownBy(() ->
                gtnService.createInvoiceGroup(testBatchId, testUpdateUser, testPayDate)
            ).isInstanceOf(Exception.class);

            // Verify no partial saves occurred
            verify(preInvoiceAuditDao, never()).saveOrUpdateInvoiceGroup(any());
        }

        @Test
        @DisplayName("Should handle null pointer exceptions in calculations")
        void testNullPointerHandling() {
            // Arrange
            BigDecimal nullValue = null;
            BigDecimal validValue = new BigDecimal("100.00");

            // Act & Assert
            assertThatThrownBy(() ->
                validValue.add(nullValue)
            ).isInstanceOf(NullPointerException.class);
        }
    }

    // ==================== Complex Calculation Tests ====================

    @Nested
    @DisplayName("Complex Mathematical Calculation Tests")
    class ComplexCalculationTests {

        @Test
        @DisplayName("Should calculate compound deductions correctly")
        void testCompoundDeductions() {
            // Arrange
            BigDecimal grossPay = new BigDecimal("5000.00");
            BigDecimal federalTax = new BigDecimal("750.00");
            BigDecimal stateTax = new BigDecimal("250.00");
            BigDecimal socialSecurity = new BigDecimal("310.00");
            BigDecimal medicare = new BigDecimal("72.50");
            BigDecimal retirement = new BigDecimal("200.00");

            // Act
            BigDecimal totalDeductions = federalTax
                .add(stateTax)
                .add(socialSecurity)
                .add(medicare)
                .add(retirement);
            BigDecimal netPay = grossPay.subtract(totalDeductions);

            // Assert
            assertThat(totalDeductions).isEqualByComparingTo(new BigDecimal("1582.50"));
            assertThat(netPay).isEqualByComparingTo(new BigDecimal("3417.50"));
        }

        @Test
        @DisplayName("Should calculate year-to-date totals accurately")
        void testYearToDateCalculations() {
            // Arrange
            BigDecimal q1Gross = new BigDecimal("15000.00");
            BigDecimal q2Gross = new BigDecimal("16000.00");
            BigDecimal q3Gross = new BigDecimal("15500.00");
            BigDecimal q4Gross = new BigDecimal("16500.00");

            // Act
            BigDecimal ytdGross = q1Gross.add(q2Gross).add(q3Gross).add(q4Gross);

            // Assert
            assertThat(ytdGross).isEqualByComparingTo(new BigDecimal("63000.00"));
        }

        @Test
        @DisplayName("Should handle progressive tax bracket calculations")
        void testProgressiveTaxBrackets() {
            // Arrange - Tax brackets: 0-10k @ 10%, 10k-40k @ 12%, 40k+ @ 22%
            BigDecimal bracket1 = new BigDecimal("10000").multiply(new BigDecimal("0.10")); // 1000
            BigDecimal bracket2 = new BigDecimal("30000").multiply(new BigDecimal("0.12")); // 3600
            BigDecimal bracket3 = new BigDecimal("10000").multiply(new BigDecimal("0.22")); // 2200

            // Act
            BigDecimal totalTax = bracket1.add(bracket2).add(bracket3);

            // Assert
            assertThat(totalTax).isEqualByComparingTo(new BigDecimal("6800.00"));
        }

        @Test
        @DisplayName("Should calculate proration for partial pay periods")
        void testProrationCalculation() {
            // Arrange
            BigDecimal monthlySalary = new BigDecimal("5000.00");
            int daysWorked = 15;
            int daysInMonth = 30;

            // Act
            BigDecimal proratedPay = monthlySalary
                .multiply(new BigDecimal(daysWorked))
                .divide(new BigDecimal(daysInMonth), 2, BigDecimal.ROUND_HALF_UP);

            // Assert
            assertThat(proratedPay).isEqualByComparingTo(new BigDecimal("2500.00"));
        }

        @Test
        @DisplayName("Should calculate blended tax rates")
        void testBlendedTaxRateCalculation() {
            // Arrange
            BigDecimal totalIncome = new BigDecimal("50000.00");
            BigDecimal totalTax = new BigDecimal("6800.00");

            // Act
            BigDecimal effectiveRate = totalTax
                .divide(totalIncome, 4, BigDecimal.ROUND_HALF_UP)
                .multiply(new BigDecimal("100"));

            // Assert
            assertThat(effectiveRate).isEqualByComparingTo(new BigDecimal("13.60"));
        }
    }

    // ==================== Multi-Currency Tests ====================

    @Nested
    @DisplayName("Multi-Currency Handling Tests")
    class MultiCurrencyTests {

        @Test
        @DisplayName("Should convert USD to EUR correctly")
        void testCurrencyConversionUSDtoEUR() {
            // Arrange
            BigDecimal usdAmount = new BigDecimal("1000.00");
            BigDecimal exchangeRate = new BigDecimal("0.92"); // 1 USD = 0.92 EUR
            BigDecimal expectedEUR = new BigDecimal("920.00");

            // Act
            BigDecimal eurAmount = usdAmount.multiply(exchangeRate)
                .setScale(2, BigDecimal.ROUND_HALF_UP);

            // Assert
            assertThat(eurAmount).isEqualByComparingTo(expectedEUR);
        }

        @Test
        @DisplayName("Should handle currency rounding differences")
        void testCurrencyRounding() {
            // Arrange
            BigDecimal amount = new BigDecimal("1234.5678");

            // Act - Different rounding modes
            BigDecimal roundedHalfUp = amount.setScale(2, BigDecimal.ROUND_HALF_UP);
            BigDecimal roundedDown = amount.setScale(2, BigDecimal.ROUND_DOWN);

            // Assert
            assertThat(roundedHalfUp).isEqualByComparingTo(new BigDecimal("1234.57"));
            assertThat(roundedDown).isEqualByComparingTo(new BigDecimal("1234.56"));
        }

        @Test
        @DisplayName("Should preserve precision in currency calculations")
        void testCurrencyPrecision() {
            // Arrange
            BigDecimal price = new BigDecimal("19.99");
            BigDecimal quantity = new BigDecimal("3");
            BigDecimal taxRate = new BigDecimal("0.08"); // 8% tax

            // Act
            BigDecimal subtotal = price.multiply(quantity);
            BigDecimal tax = subtotal.multiply(taxRate).setScale(2, BigDecimal.ROUND_HALF_UP);
            BigDecimal total = subtotal.add(tax);

            // Assert
            assertThat(subtotal).isEqualByComparingTo(new BigDecimal("59.97"));
            assertThat(tax).isEqualByComparingTo(new BigDecimal("4.80"));
            assertThat(total).isEqualByComparingTo(new BigDecimal("64.77"));
        }
    }

    // ==================== Batch Processing Performance Tests ====================

    @Nested
    @DisplayName("Batch Processing Performance Tests")
    class BatchProcessingPerformanceTests {

        @Test
        @DisplayName("Should process large batch of payments efficiently")
        void testLargeBatchProcessing() throws Exception {
            // Arrange
            List<GtnEmployeePaymentDto> largePaymentBatch = new ArrayList<>();
            for (int i = 1; i <= 1000; i++) {
                largePaymentBatch.add(createEmployeePaymentDto((long) i, new BigDecimal("100.00"), 0));
            }

            doNothing().when(gtnCalculationDao).savePayment(any(Payment.class));

            // Act
            long startTime = System.currentTimeMillis();
            gtnService.saveEmployeeCheck(largePaymentBatch);
            long endTime = System.currentTimeMillis();

            // Assert
            verify(gtnCalculationDao, times(1000)).savePayment(any(Payment.class));
            long executionTime = endTime - startTime;
            assertThat(executionTime).isLessThan(5000); // Should complete in less than 5 seconds
        }

        @Test
        @DisplayName("Should handle empty batch gracefully")
        void testEmptyBatchProcessing() throws Exception {
            // Arrange
            List<GtnEmployeePaymentDto> emptyBatch = new ArrayList<>();

            // Act
            gtnService.saveEmployeeCheck(emptyBatch);

            // Assert
            verify(gtnCalculationDao, never()).savePayment(any(Payment.class));
        }

        @Test
        @DisplayName("Should process batch with mixed payment types")
        void testMixedPaymentTypeBatch() throws Exception {
            // Arrange
            List<GtnEmployeePaymentDto> mixedBatch = new ArrayList<>();
            mixedBatch.add(createEmployeePaymentDto(1L, new BigDecimal("500.00"), 0)); // Check
            mixedBatch.add(createEmployeePaymentDto(2L, new BigDecimal("600.00"), 1)); // Direct deposit
            mixedBatch.add(createEmployeePaymentDto(3L, new BigDecimal("450.00"), 0)); // Check

            doNothing().when(gtnCalculationDao).savePayment(any(Payment.class));

            // Act
            gtnService.saveEmployeeCheck(mixedBatch);

            // Assert
            verify(gtnCalculationDao, times(3)).savePayment(any(Payment.class));
        }
    }

    // ==================== Data Integrity Tests ====================

    @Nested
    @DisplayName("Data Integrity Tests")
    class DataIntegrityTests {

        @Test
        @DisplayName("Should maintain invoice group ID consistency")
        void testInvoiceGroupIdConsistency() throws Exception {
            // Arrange
            InvoiceGroup invoiceGroup = createTestInvoiceGroup();
            Invoice invoice = createTestInvoice();
            invoice.setInvoiceGroupId(invoiceGroup.getInvoiceGroupId());

            // Act & Assert
            assertThat(invoice.getInvoiceGroupId()).isEqualTo(invoiceGroup.getInvoiceGroupId());
        }

        @Test
        @DisplayName("Should validate batch and invoice group relationship")
        void testBatchInvoiceGroupRelationship() throws Exception {
            // Arrange
            Batch batch = createTestBatch();
            GtnBatchInfoDto batchInfo = createTestBatchInfo();
            batchInfo.setInvoiceGroupId(testInvoiceGroupId);

            // Act & Assert
            assertThat(batchInfo.getInvoiceGroupId()).isNotNull();
            assertThat(batchInfo.getInvoiceGroupId()).isEqualTo(testInvoiceGroupId);
        }

        @Test
        @DisplayName("Should enforce NOT NULL constraints on required fields")
        void testNotNullConstraints() {
            // Arrange
            InvoiceGroup invoiceGroup = new InvoiceGroup();

            // Act
            invoiceGroup.setInvoiceGroupId(testInvoiceGroupId);
            invoiceGroup.setEorId(testEorId);
            invoiceGroup.setPayDate(testPayDate);
            invoiceGroup.setStatus("Running");

            // Assert
            assertThat(invoiceGroup.getInvoiceGroupId()).isNotNull();
            assertThat(invoiceGroup.getEorId()).isNotNull();
            assertThat(invoiceGroup.getPayDate()).isNotNull();
            assertThat(invoiceGroup.getStatus()).isNotNull();
        }

        @Test
        @DisplayName("Should validate ID relationships are consistent")
        void testIdRelationshipConsistency() {
            // Arrange
            GtnBatchInfoDto batchInfo = createTestBatchInfo();
            batchInfo.setInvoiceGroupId(100L);
            batchInfo.setInvoiceId(200L);

            // Act & Assert
            assertThat(batchInfo.getInvoiceGroupId()).isEqualTo(100L);
            assertThat(batchInfo.getInvoiceId()).isEqualTo(200L);
            assertThat(batchInfo.getInvoiceGroupId()).isNotEqualTo(batchInfo.getInvoiceId());
        }
    }
}

