package com.capspay.controller.batch;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.Kafka.service.TimecardEventProducerFPSProxy;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.dto.batch.TimecardEventDto;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.service.batch.TimecardService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.ArrayList;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class TimecardControllerTest {

    @Mock
    private TimecardService timecardService;

    @Mock
    private TimecardDao timecardDao;

    @Mock
    private TimecardEventProducerFPSProxy timecardEventProducerFPSProxy;

    @Mock
    private BatchEventProducerFPSProxy batchEventProducerFPSProxy;

    @InjectMocks
    private TimecardController timecardController;

    // Positive test cases for cloneTimecards
    @Test
    void cloneTimecards_success_sendsKafkaEventsWithCreateAction() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;
        Long batchId = 5000L;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        TimecardHeader clonedTimecard2 = new TimecardHeader();
        clonedTimecard2.setTimecardHeaderId(12092385L);

        List<TimecardHeader> clonedTimecards = new ArrayList<>();
        clonedTimecards.add(clonedTimecard1);
        clonedTimecards.add(clonedTimecard2);

        TimecardHeader originalTimecard = new TimecardHeader();
        originalTimecard.setTimecardHeaderId(timecardHeaderId);
        originalTimecard.setBatchId(batchId);

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(clonedTimecards);
        when(timecardDao.getTimecardHeaderById(timecardHeaderId)).thenReturn(originalTimecard);

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(2);
        assertThat(result.get(0).getTimecardHeaderId()).isEqualTo(12092384L);
        assertThat(result.get(1).getTimecardHeaderId()).isEqualTo(12092385L);

        // Verify Kafka CREATE events were sent for each cloned timecard
        verify(timecardEventProducerFPSProxy, times(2)).sendEvent(any(TimecardEventDto.class), eq(ActionType.CREATE));

        // Verify Kafka UPDATE event was sent for the batch
        verify(batchEventProducerFPSProxy, times(1)).sendEvent(any(BatchEventDto.class), eq(ActionType.UPDATE));
    }

    @Test
    void cloneTimecards_emptyList_noKafkaEvents() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        // Verify no Kafka events were sent
        verify(timecardEventProducerFPSProxy, never()).sendEvent(any(TimecardEventDto.class), any(ActionType.class));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

    @Test
    void cloneTimecards_nullList_noKafkaEvents() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(null);

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNull();

        // Verify no Kafka events were sent
        verify(timecardEventProducerFPSProxy, never()).sendEvent(any(TimecardEventDto.class), any(ActionType.class));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

    @Test
    void cloneTimecards_kafkaEventFails_continuesProcessing() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;
        Long batchId = 5000L;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        List<TimecardHeader> clonedTimecards = new ArrayList<>();
        clonedTimecards.add(clonedTimecard1);

        TimecardHeader originalTimecard = new TimecardHeader();
        originalTimecard.setTimecardHeaderId(timecardHeaderId);
        originalTimecard.setBatchId(batchId);

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(clonedTimecards);
        when(timecardDao.getTimecardHeaderById(timecardHeaderId)).thenReturn(originalTimecard);
        doThrow(new RuntimeException("Kafka service unavailable")).when(timecardEventProducerFPSProxy)
                .sendEvent(any(TimecardEventDto.class), eq(ActionType.CREATE));

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN - Should still return the cloned timecards even if Kafka fails
        assertThat(result).isNotNull();
        assertThat(result).hasSize(1);
        assertThat(result.get(0).getTimecardHeaderId()).isEqualTo(12092384L);

        // Verify Kafka event was attempted
        verify(timecardEventProducerFPSProxy, times(1)).sendEvent(any(TimecardEventDto.class), eq(ActionType.CREATE));
    }

    @Test
    void cloneTimecards_originalTimecardNotFound_noKafkaEvents() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        List<TimecardHeader> clonedTimecards = new ArrayList<>();
        clonedTimecards.add(clonedTimecard1);

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(clonedTimecards);
        when(timecardDao.getTimecardHeaderById(timecardHeaderId)).thenReturn(null);

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(1);

        // Verify CREATE events were sent but no batch UPDATE event
        verify(timecardEventProducerFPSProxy, times(1)).sendEvent(any(TimecardEventDto.class), eq(ActionType.CREATE));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

    @Test
    void cloneTimecards_originalTimecardNoBatchId_noBatchKafkaEvent() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        List<TimecardHeader> clonedTimecards = new ArrayList<>();
        clonedTimecards.add(clonedTimecard1);

        TimecardHeader originalTimecard = new TimecardHeader();
        originalTimecard.setTimecardHeaderId(timecardHeaderId);
        originalTimecard.setBatchId(null); // No batch ID

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(clonedTimecards);
        when(timecardDao.getTimecardHeaderById(timecardHeaderId)).thenReturn(originalTimecard);

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(1);

        // Verify CREATE events were sent but no batch UPDATE event
        verify(timecardEventProducerFPSProxy, times(1)).sendEvent(any(TimecardEventDto.class), eq(ActionType.CREATE));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

    @Test
    void cloneTimecards_exceptionThrown() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser))
                .thenThrow(new RuntimeException("Error cloning timecards"));

        //WHEN-THEN
        assertThatThrownBy(() -> timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("Error cloning timecards");

        // Verify no Kafka events were sent
        verify(timecardEventProducerFPSProxy, never()).sendEvent(any(TimecardEventDto.class), any(ActionType.class));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

    // Negative test cases for cloneTimecards
    @Test
    void cloneTimecards_nullTimecardHeaderId() throws Exception {
        //GIVEN
        Long timecardHeaderId = null;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        // Verify no Kafka events were sent
        verify(timecardEventProducerFPSProxy, never()).sendEvent(any(TimecardEventDto.class), any(ActionType.class));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

    @Test
    void cloneTimecards_invalidTimecardHeaderId() throws Exception {
        //GIVEN
        Long timecardHeaderId = -1L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        // Verify no Kafka events were sent
        verify(timecardEventProducerFPSProxy, never()).sendEvent(any(TimecardEventDto.class), any(ActionType.class));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

    @Test
    void cloneTimecards_zeroTimecardHeaderId() throws Exception {
        //GIVEN
        Long timecardHeaderId = 0L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        // Verify no Kafka events were sent
        verify(timecardEventProducerFPSProxy, never()).sendEvent(any(TimecardEventDto.class), any(ActionType.class));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

    @Test
    void cloneTimecards_nullEorEmployeeIds() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = null;
        Integer updateUser = 100;

        when(timecardService.cloneTimecards(eq(timecardHeaderId), isNull(), eq(updateUser))).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        // Verify no Kafka events were sent
        verify(timecardEventProducerFPSProxy, never()).sendEvent(any(TimecardEventDto.class), any(ActionType.class));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

    @Test
    void cloneTimecards_emptyEorEmployeeIds() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "";
        Integer updateUser = 100;

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        // Verify no Kafka events were sent
        verify(timecardEventProducerFPSProxy, never()).sendEvent(any(TimecardEventDto.class), any(ActionType.class));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

    @Test
    void cloneTimecards_nullUpdateUser() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = null;

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        // Verify no Kafka events were sent
        verify(timecardEventProducerFPSProxy, never()).sendEvent(any(TimecardEventDto.class), any(ActionType.class));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

    @Test
    void cloneTimecards_databaseError() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser))
                .thenThrow(new RuntimeException("Database connection failed"));

        //WHEN-THEN
        assertThatThrownBy(() -> timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("Database connection failed");

        // Verify no Kafka events were sent
        verify(timecardEventProducerFPSProxy, never()).sendEvent(any(TimecardEventDto.class), any(ActionType.class));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

    @Test
    void cloneTimecards_sqlException() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser))
                .thenThrow(new RuntimeException("SQL syntax error in stored procedure"));

        //WHEN-THEN
        assertThatThrownBy(() -> timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("SQL syntax error");

        // Verify no Kafka events were sent
        verify(timecardEventProducerFPSProxy, never()).sendEvent(any(TimecardEventDto.class), any(ActionType.class));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

    @Test
    void cloneTimecards_timecardNotFound() throws Exception {
        //GIVEN
        Long timecardHeaderId = 99999999L; // Non-existent ID
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        // Verify no Kafka events were sent
        verify(timecardEventProducerFPSProxy, never()).sendEvent(any(TimecardEventDto.class), any(ActionType.class));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

    @Test
    void cloneTimecards_batchKafkaEventFails_continuesProcessing() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;
        Long batchId = 5000L;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        List<TimecardHeader> clonedTimecards = new ArrayList<>();
        clonedTimecards.add(clonedTimecard1);

        TimecardHeader originalTimecard = new TimecardHeader();
        originalTimecard.setTimecardHeaderId(timecardHeaderId);
        originalTimecard.setBatchId(batchId);

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(clonedTimecards);
        when(timecardDao.getTimecardHeaderById(timecardHeaderId)).thenReturn(originalTimecard);
        doThrow(new RuntimeException("Kafka batch event failed")).when(batchEventProducerFPSProxy)
                .sendEvent(any(BatchEventDto.class), eq(ActionType.UPDATE));

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN - Should still return the cloned timecards even if batch Kafka fails
        assertThat(result).isNotNull();
        assertThat(result).hasSize(1);
        assertThat(result.get(0).getTimecardHeaderId()).isEqualTo(12092384L);

        // Verify both Kafka events were attempted
        verify(timecardEventProducerFPSProxy, times(1)).sendEvent(any(TimecardEventDto.class), eq(ActionType.CREATE));
        verify(batchEventProducerFPSProxy, times(1)).sendEvent(any(BatchEventDto.class), eq(ActionType.UPDATE));
    }

    @Test
    void cloneTimecards_verifiesCorrectKafkaActionTypes() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;
        Long batchId = 5000L;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        List<TimecardHeader> clonedTimecards = new ArrayList<>();
        clonedTimecards.add(clonedTimecard1);

        TimecardHeader originalTimecard = new TimecardHeader();
        originalTimecard.setTimecardHeaderId(timecardHeaderId);
        originalTimecard.setBatchId(batchId);

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(clonedTimecards);
        when(timecardDao.getTimecardHeaderById(timecardHeaderId)).thenReturn(originalTimecard);

        //WHEN
        timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN - Verify that CREATE action is used for timecards (not UPDATE)
        verify(timecardEventProducerFPSProxy, times(1)).sendEvent(any(TimecardEventDto.class), eq(ActionType.CREATE));
        verify(timecardEventProducerFPSProxy, never()).sendEvent(any(TimecardEventDto.class), eq(ActionType.UPDATE));

        // Verify that UPDATE action is used for batch (not CREATE)
        verify(batchEventProducerFPSProxy, times(1)).sendEvent(any(BatchEventDto.class), eq(ActionType.UPDATE));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), eq(ActionType.CREATE));
    }

    // Additional test cases
    @Test
    void cloneTimecards_multipleTimecards_sendsMultipleKafkaEvents() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3,4,5";
        Integer updateUser = 100;
        Long batchId = 5000L;

        List<TimecardHeader> clonedTimecards = new ArrayList<>();
        for (int i = 0; i < 5; i++) {
            TimecardHeader tc = new TimecardHeader();
            tc.setTimecardHeaderId(12092384L + i);
            clonedTimecards.add(tc);
        }

        TimecardHeader originalTimecard = new TimecardHeader();
        originalTimecard.setTimecardHeaderId(timecardHeaderId);
        originalTimecard.setBatchId(batchId);

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(clonedTimecards);
        when(timecardDao.getTimecardHeaderById(timecardHeaderId)).thenReturn(originalTimecard);

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(5);
        assertThat(result.get(0).getTimecardHeaderId()).isEqualTo(12092384L);
        assertThat(result.get(4).getTimecardHeaderId()).isEqualTo(12092388L);

        // Verify 5 CREATE events were sent for each cloned timecard
        verify(timecardEventProducerFPSProxy, times(5)).sendEvent(any(TimecardEventDto.class), eq(ActionType.CREATE));

        // Verify 1 batch UPDATE event was sent
        verify(batchEventProducerFPSProxy, times(1)).sendEvent(any(BatchEventDto.class), eq(ActionType.UPDATE));
    }

    @Test
    void cloneTimecards_singleTimecard_sendsSingleKafkaEvent() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1";
        Integer updateUser = 100;
        Long batchId = 5000L;

        TimecardHeader clonedTimecard = new TimecardHeader();
        clonedTimecard.setTimecardHeaderId(12092384L);

        List<TimecardHeader> clonedTimecards = new ArrayList<>();
        clonedTimecards.add(clonedTimecard);

        TimecardHeader originalTimecard = new TimecardHeader();
        originalTimecard.setTimecardHeaderId(timecardHeaderId);
        originalTimecard.setBatchId(batchId);

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(clonedTimecards);
        when(timecardDao.getTimecardHeaderById(timecardHeaderId)).thenReturn(originalTimecard);

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(1);
        assertThat(result.get(0).getTimecardHeaderId()).isEqualTo(12092384L);

        // Verify 1 CREATE event was sent
        verify(timecardEventProducerFPSProxy, times(1)).sendEvent(any(TimecardEventDto.class), eq(ActionType.CREATE));

        // Verify 1 batch UPDATE event was sent
        verify(batchEventProducerFPSProxy, times(1)).sendEvent(any(BatchEventDto.class), eq(ActionType.UPDATE));
    }

    @Test
    void cloneTimecards_largeNumberOfEmployees_sendsAllKafkaEvents() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20";
        Integer updateUser = 100;
        Long batchId = 5000L;

        List<TimecardHeader> clonedTimecards = new ArrayList<>();
        for (int i = 0; i < 20; i++) {
            TimecardHeader tc = new TimecardHeader();
            tc.setTimecardHeaderId(12092384L + i);
            clonedTimecards.add(tc);
        }

        TimecardHeader originalTimecard = new TimecardHeader();
        originalTimecard.setTimecardHeaderId(timecardHeaderId);
        originalTimecard.setBatchId(batchId);

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(clonedTimecards);
        when(timecardDao.getTimecardHeaderById(timecardHeaderId)).thenReturn(originalTimecard);

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(20);

        // Verify 20 CREATE events were sent
        verify(timecardEventProducerFPSProxy, times(20)).sendEvent(any(TimecardEventDto.class), eq(ActionType.CREATE));

        // Verify 1 batch UPDATE event was sent
        verify(batchEventProducerFPSProxy, times(1)).sendEvent(any(BatchEventDto.class), eq(ActionType.UPDATE));
    }

    @Test
    void cloneTimecards_specialCharactersInEmployeeIds_noKafkaEvents() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3;4";
        Integer updateUser = 100;

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        // Verify no Kafka events were sent
        verify(timecardEventProducerFPSProxy, never()).sendEvent(any(TimecardEventDto.class), any(ActionType.class));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

    @Test
    void cloneTimecards_duplicateEmployeeIds_sendsCorrectNumberOfKafkaEvents() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,2,3,3,3";
        Integer updateUser = 100;
        Long batchId = 5000L;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        TimecardHeader clonedTimecard2 = new TimecardHeader();
        clonedTimecard2.setTimecardHeaderId(12092385L);

        TimecardHeader clonedTimecard3 = new TimecardHeader();
        clonedTimecard3.setTimecardHeaderId(12092386L);

        List<TimecardHeader> clonedTimecards = new ArrayList<>();
        clonedTimecards.add(clonedTimecard1);
        clonedTimecards.add(clonedTimecard2);
        clonedTimecards.add(clonedTimecard3);

        TimecardHeader originalTimecard = new TimecardHeader();
        originalTimecard.setTimecardHeaderId(timecardHeaderId);
        originalTimecard.setBatchId(batchId);

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(clonedTimecards);
        when(timecardDao.getTimecardHeaderById(timecardHeaderId)).thenReturn(originalTimecard);

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(3);

        // Verify 3 CREATE events were sent (one per unique timecard, not per duplicate ID)
        verify(timecardEventProducerFPSProxy, times(3)).sendEvent(any(TimecardEventDto.class), eq(ActionType.CREATE));

        // Verify 1 batch UPDATE event was sent
        verify(batchEventProducerFPSProxy, times(1)).sendEvent(any(BatchEventDto.class), eq(ActionType.UPDATE));
    }

    @Test
    void cloneTimecards_whitespaceInEmployeeIds_sendsKafkaEvents() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = " 1 , 2 , 3 ";
        Integer updateUser = 100;
        Long batchId = 5000L;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        List<TimecardHeader> clonedTimecards = new ArrayList<>();
        clonedTimecards.add(clonedTimecard1);

        TimecardHeader originalTimecard = new TimecardHeader();
        originalTimecard.setTimecardHeaderId(timecardHeaderId);
        originalTimecard.setBatchId(batchId);

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(clonedTimecards);
        when(timecardDao.getTimecardHeaderById(timecardHeaderId)).thenReturn(originalTimecard);

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isNotEmpty();

        // Verify Kafka events were sent despite whitespace
        verify(timecardEventProducerFPSProxy, times(1)).sendEvent(any(TimecardEventDto.class), eq(ActionType.CREATE));
        verify(batchEventProducerFPSProxy, times(1)).sendEvent(any(BatchEventDto.class), eq(ActionType.UPDATE));
    }

    @Test
    void cloneTimecards_singleEmployeeId_sendsKafkaEvents() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "12345";
        Integer updateUser = 100;
        Long batchId = 5000L;

        TimecardHeader clonedTimecard = new TimecardHeader();
        clonedTimecard.setTimecardHeaderId(12092384L);

        List<TimecardHeader> clonedTimecards = new ArrayList<>();
        clonedTimecards.add(clonedTimecard);

        TimecardHeader originalTimecard = new TimecardHeader();
        originalTimecard.setTimecardHeaderId(timecardHeaderId);
        originalTimecard.setBatchId(batchId);

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(clonedTimecards);
        when(timecardDao.getTimecardHeaderById(timecardHeaderId)).thenReturn(originalTimecard);

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(1);
        assertThat(result.get(0).getTimecardHeaderId()).isEqualTo(12092384L);

        // Verify Kafka events were sent
        verify(timecardEventProducerFPSProxy, times(1)).sendEvent(any(TimecardEventDto.class), eq(ActionType.CREATE));
        verify(batchEventProducerFPSProxy, times(1)).sendEvent(any(BatchEventDto.class), eq(ActionType.UPDATE));
    }

    @Test
    void cloneTimecards_invalidEmployeeIdFormat_noKafkaEvents() throws Exception {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "abc,def,123";
        Integer updateUser = 100;

        when(timecardService.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser)).thenReturn(new ArrayList<>());

        //WHEN
        List<TimecardHeader> result = timecardController.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        // Verify no Kafka events were sent
        verify(timecardEventProducerFPSProxy, never()).sendEvent(any(TimecardEventDto.class), any(ActionType.class));
        verify(batchEventProducerFPSProxy, never()).sendEvent(any(BatchEventDto.class), any(ActionType.class));
    }

}

