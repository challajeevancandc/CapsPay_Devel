package com.capspay.service.eor.impl;

import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dto.batch.PreInvoiceAuditUploadResponseDto;
import com.capspay.dto.batch.PreInvoiceAuditUploadRequestDto;
import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.capspay.quartz.schedule.vo.StudioPlusFileUploadVO;
import com.capspay.service.eor.PreInvoicePacketService;
import com.capspay.utils.UploadTypeEnum;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Collections;
import java.util.HashMap;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("PreInvoiceAuditServiceImpl Tests")
class PreInvoiceAuditServiceImplTest {

    @Mock
    PreInvoiceAuditDao preInvoiceAuditDao;
    @Mock
    private InvoiceDao invoiceDao;
    @Mock
    private PreInvoicePacketService preInvoicePacketService;

    @InjectMocks
    private PreInvoiceAuditServiceImpl preInvoiceAuditService;

    private PreInvoiceAuditUploadRequestDto requestDto;
    private InvoiceGroupDto invoiceGroupDto;
    private PreInvoiceAuditDto preInvoiceAuditDto;
    private Map<String, FMSDataVO> responseMap;
    private FMSDataVO fmsDataVO;

    @BeforeEach
    void setUp() {
        requestDto = new PreInvoiceAuditUploadRequestDto();
        requestDto.setEorId(123);
        requestDto.setBatchId(456L);

        invoiceGroupDto = new InvoiceGroupDto();
        invoiceGroupDto.setInvoiceGroupId(789L);

        preInvoiceAuditDto = new PreInvoiceAuditDto();

        fmsDataVO = new FMSDataVO();
        fmsDataVO.setFileRefId("test-file-ref-id");

        responseMap = new HashMap<>();
        responseMap.put("FMS-DATA", fmsDataVO);
    }

    @Test
    @DisplayName("Should successfully upload document when all conditions are met")
    void shouldSuccessfullyUploadDocument() throws Exception {
        // Given
        when(invoiceDao.getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId())).thenReturn(invoiceGroupDto);
        when(preInvoiceAuditDao.getPreInvoiceAuditList(
                eq(requestDto.getEorId()),
                eq(invoiceGroupDto.getInvoiceGroupId()),
                isNull(), isNull(), isNull(), eq(0), isNull(), isNull(),
                isNull(), isNull(), isNull(), eq(0), eq(1), eq(""), eq("")))
                .thenReturn(Collections.singletonList(preInvoiceAuditDto));
        when(preInvoicePacketService.processInvoicePacket(
                any(PreInvoiceAuditDto.class), isNull(), isNull(), any(StudioPlusFileUploadVO.class)))
                .thenReturn(responseMap);

        // When
        PreInvoiceAuditUploadResponseDto result = preInvoiceAuditService.uploadPreInvoiceAuditDocument(requestDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getDocumentId()).isEqualTo("test-file-ref-id");

        verify(invoiceDao).getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId());
        verify(preInvoicePacketService).processInvoicePacket(
                any(PreInvoiceAuditDto.class), isNull(), isNull(), any(StudioPlusFileUploadVO.class));

        // Verify that the audit item type is set correctly
        assertThat(preInvoiceAuditDto.getType()).isEqualTo(UploadTypeEnum.PREINVOICE);
    }

    @Test
    @DisplayName("Should return null file reference when invoice group is null")
    void shouldReturnNullWhenInvoiceGroupIsNull() throws Exception {
        // Given
        when(invoiceDao.getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId())).thenReturn(null);

        // When
        PreInvoiceAuditUploadResponseDto result = preInvoiceAuditService.uploadPreInvoiceAuditDocument(requestDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getDocumentId()).isNull();

        verify(invoiceDao).getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId());
        verify(preInvoicePacketService, never()).processInvoicePacket(any(), any(), any(), any());
    }

    @Test
    @DisplayName("Should return null file reference when invoice group ID is null")
    void shouldReturnNullWhenInvoiceGroupIdIsNull() throws Exception {
        // Given
        invoiceGroupDto.setInvoiceGroupId(null);
        when(invoiceDao.getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId())).thenReturn(invoiceGroupDto);

        // When
        PreInvoiceAuditUploadResponseDto result = preInvoiceAuditService.uploadPreInvoiceAuditDocument(requestDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getDocumentId()).isNull();

        verify(invoiceDao).getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId());
        verify(preInvoicePacketService, never()).processInvoicePacket(any(), any(), any(), any());
    }

    @Test
    @DisplayName("Should return null file reference when pre-invoice audit list is empty")
    void shouldReturnNullWhenPreInvoiceAuditListIsEmpty() throws Exception {
        // Given
        when(invoiceDao.getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId())).thenReturn(invoiceGroupDto);
        when(preInvoiceAuditDao.getPreInvoiceAuditList(
                eq(requestDto.getEorId()),
                eq(invoiceGroupDto.getInvoiceGroupId()),
                isNull(), isNull(), isNull(), eq(0), isNull(), isNull(),
                isNull(), isNull(), isNull(), eq(0), eq(1), eq(""), eq("")))
                .thenReturn(Collections.emptyList());

        // When
        PreInvoiceAuditUploadResponseDto result = preInvoiceAuditService.uploadPreInvoiceAuditDocument(requestDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getDocumentId()).isNull();

        verify(invoiceDao).getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId());
        verify(preInvoicePacketService, never()).processInvoicePacket(any(), any(), any(), any());
    }

    @Test
    @DisplayName("Should return null file reference when pre-invoice audit list is null")
    void shouldReturnNullWhenPreInvoiceAuditListIsNull() throws Exception {
        // Given
        when(invoiceDao.getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId())).thenReturn(invoiceGroupDto);
        when(preInvoiceAuditDao.getPreInvoiceAuditList(
                eq(requestDto.getEorId()),
                eq(invoiceGroupDto.getInvoiceGroupId()),
                isNull(), isNull(), isNull(), eq(0), isNull(), isNull(),
                isNull(), isNull(), isNull(), eq(0), eq(1), eq(""), eq("")))
                .thenReturn(null);

        // When
        PreInvoiceAuditUploadResponseDto result = preInvoiceAuditService.uploadPreInvoiceAuditDocument(requestDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getDocumentId()).isNull();

        verify(invoiceDao).getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId());
        verify(preInvoicePacketService, never()).processInvoicePacket(any(), any(), any(), any());
    }

    @Test
    @DisplayName("Should return null file reference when response map is null")
    void shouldReturnNullWhenResponseMapIsNull() throws Exception {
        // Given
        when(invoiceDao.getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId())).thenReturn(invoiceGroupDto);
        when(preInvoiceAuditDao.getPreInvoiceAuditList(
                eq(requestDto.getEorId()),
                eq(invoiceGroupDto.getInvoiceGroupId()),
                isNull(), isNull(), isNull(), eq(0), isNull(), isNull(),
                isNull(), isNull(), isNull(), eq(0), eq(1), eq(""), eq("")))
                .thenReturn(Collections.singletonList(preInvoiceAuditDto));
        when(preInvoicePacketService.processInvoicePacket(
                any(PreInvoiceAuditDto.class), isNull(), isNull(), any(StudioPlusFileUploadVO.class)))
                .thenReturn(null);

        // When
        PreInvoiceAuditUploadResponseDto result = preInvoiceAuditService.uploadPreInvoiceAuditDocument(requestDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getDocumentId()).isNull();

        verify(invoiceDao).getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId());
        verify(preInvoicePacketService).processInvoicePacket(
                any(PreInvoiceAuditDto.class), isNull(), isNull(), any(StudioPlusFileUploadVO.class));
    }

    @Test
    @DisplayName("Should return null file reference when response map does not contain FMS-DATA key")
    void shouldReturnNullWhenResponseMapDoesNotContainFmsDataKey() throws Exception {
        // Given
        Map<String, FMSDataVO> emptyResponseMap = new HashMap<>();
        emptyResponseMap.put("OTHER-KEY", fmsDataVO);

        when(invoiceDao.getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId())).thenReturn(invoiceGroupDto);
        when(preInvoiceAuditDao.getPreInvoiceAuditList(
                eq(requestDto.getEorId()),
                eq(invoiceGroupDto.getInvoiceGroupId()),
                isNull(), isNull(), isNull(), eq(0), isNull(), isNull(),
                isNull(), isNull(), isNull(), eq(0), eq(1), eq(""), eq("")))
                .thenReturn(Collections.singletonList(preInvoiceAuditDto));
        when(preInvoicePacketService.processInvoicePacket(
                any(PreInvoiceAuditDto.class), isNull(), isNull(), any(StudioPlusFileUploadVO.class)))
                .thenReturn(emptyResponseMap);

        // When
        PreInvoiceAuditUploadResponseDto result = preInvoiceAuditService.uploadPreInvoiceAuditDocument(requestDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getDocumentId()).isNull();

        verify(invoiceDao).getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId());
        verify(preInvoicePacketService).processInvoicePacket(
                any(PreInvoiceAuditDto.class), isNull(), isNull(), any(StudioPlusFileUploadVO.class));
    }

    @Test
    @DisplayName("Should return null file reference when FMS-DATA value is null")
    void shouldReturnNullWhenFmsDataValueIsNull() throws Exception {
        // Given
        Map<String, FMSDataVO> responseMapWithNullFmsData = new HashMap<>();
        responseMapWithNullFmsData.put("FMS-DATA", null);

        when(invoiceDao.getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId())).thenReturn(invoiceGroupDto);
        when(preInvoiceAuditDao.getPreInvoiceAuditList(
                eq(requestDto.getEorId()),
                eq(invoiceGroupDto.getInvoiceGroupId()),
                isNull(), isNull(), isNull(), eq(0), isNull(), isNull(),
                isNull(), isNull(), isNull(), eq(0), eq(1), eq(""), eq("")))
                .thenReturn(Collections.singletonList(preInvoiceAuditDto));
        when(preInvoicePacketService.processInvoicePacket(
                any(PreInvoiceAuditDto.class), isNull(), isNull(), any(StudioPlusFileUploadVO.class)))
                .thenReturn(responseMapWithNullFmsData);

        // When
        PreInvoiceAuditUploadResponseDto result = preInvoiceAuditService.uploadPreInvoiceAuditDocument(requestDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getDocumentId()).isNull();

        verify(invoiceDao).getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId());
        verify(preInvoicePacketService).processInvoicePacket(
                any(PreInvoiceAuditDto.class), isNull(), isNull(), any(StudioPlusFileUploadVO.class));
    }

    @Test
    @DisplayName("Should return null file reference when FMS-DATA file reference ID is null")
    void shouldReturnNullWhenFmsDataFileRefIdIsNull() throws Exception {
        // Given
        fmsDataVO.setFileRefId(null);

        when(invoiceDao.getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId())).thenReturn(invoiceGroupDto);
        when(preInvoiceAuditDao.getPreInvoiceAuditList(
                eq(requestDto.getEorId()),
                eq(invoiceGroupDto.getInvoiceGroupId()),
                isNull(), isNull(), isNull(), eq(0), isNull(), isNull(),
                isNull(), isNull(), isNull(), eq(0), eq(1), eq(""), eq("")))
                .thenReturn(Collections.singletonList(preInvoiceAuditDto));
        when(preInvoicePacketService.processInvoicePacket(
                any(PreInvoiceAuditDto.class), isNull(), isNull(), any(StudioPlusFileUploadVO.class)))
                .thenReturn(responseMap);

        // When
        PreInvoiceAuditUploadResponseDto result = preInvoiceAuditService.uploadPreInvoiceAuditDocument(requestDto);

        // Then
        assertThat(result).isNotNull();
        assertThat(result.getDocumentId()).isNull();

        verify(invoiceDao).getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId());
        verify(preInvoicePacketService).processInvoicePacket(
                any(PreInvoiceAuditDto.class), isNull(), isNull(), any(StudioPlusFileUploadVO.class));
    }

    @Test
    @DisplayName("Should throw exception when invoiceDao throws exception")
    void shouldThrowExceptionWhenInvoiceDaoThrowsException() throws Exception {
        // Given
        Exception expectedException = new RuntimeException("Database connection error");
        when(invoiceDao.getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId())).thenThrow(expectedException);

        // When & Then
        assertThatThrownBy(() -> preInvoiceAuditService.uploadPreInvoiceAuditDocument(requestDto))
                .isEqualTo(expectedException)
                .hasMessage("Database connection error");

        verify(invoiceDao).getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId());
        verify(preInvoicePacketService, never()).processInvoicePacket(any(), any(), any(), any());
    }

    @Test
    @DisplayName("Should throw exception when getPreInvoiceAuditList throws exception")
    void shouldThrowExceptionWhenGetPreInvoiceAuditListThrowsException() throws Exception {
        // Given
        Exception expectedException = new RuntimeException("Service error");
        when(invoiceDao.getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId())).thenReturn(invoiceGroupDto);
        doThrow(expectedException).when(preInvoiceAuditDao).getPreInvoiceAuditList(
                eq(requestDto.getEorId()),
                eq(invoiceGroupDto.getInvoiceGroupId()),
                isNull(), isNull(), isNull(), eq(0), isNull(), isNull(),
                isNull(), isNull(), isNull(), eq(0), eq(1), eq(""), eq(""));

        // When & Then
        assertThatThrownBy(() -> preInvoiceAuditService.uploadPreInvoiceAuditDocument(requestDto))
                .isEqualTo(expectedException)
                .hasMessage("Service error");

        verify(invoiceDao).getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId());
        verify(preInvoicePacketService, never()).processInvoicePacket(any(), any(), any(), any());
    }

    @Test
    @DisplayName("Should throw exception when preInvoicePacketService throws exception")
    void shouldThrowExceptionWhenPreInvoicePacketServiceThrowsException() throws Exception {
        // Given
        Exception expectedException = new RuntimeException("Packet processing error");
        when(invoiceDao.getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId())).thenReturn(invoiceGroupDto);
        when(preInvoiceAuditDao.getPreInvoiceAuditList(
                eq(requestDto.getEorId()),
                eq(invoiceGroupDto.getInvoiceGroupId()),
                isNull(), isNull(), isNull(), eq(0), isNull(), isNull(),
                isNull(), isNull(), isNull(), eq(0), eq(1), eq(""), eq("")))
                .thenReturn(Collections.singletonList(preInvoiceAuditDto));
        when(preInvoicePacketService.processInvoicePacket(
                any(PreInvoiceAuditDto.class), isNull(), isNull(), any(StudioPlusFileUploadVO.class)))
                .thenThrow(expectedException);

        // When & Then
        assertThatThrownBy(() -> preInvoiceAuditService.uploadPreInvoiceAuditDocument(requestDto))
                .isEqualTo(expectedException)
                .hasMessage("Packet processing error");

        verify(invoiceDao).getUnfinalizedProcessedInvoiceGroupByBatchId(requestDto.getBatchId());
        verify(preInvoicePacketService).processInvoicePacket(
                any(PreInvoiceAuditDto.class), isNull(), isNull(), any(StudioPlusFileUploadVO.class));
    }
}
