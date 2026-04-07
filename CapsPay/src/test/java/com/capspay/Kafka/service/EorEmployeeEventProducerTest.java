package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dao.common.CommonDao;
import com.capspay.dto.eor.EorEmployeeEventDto;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.env.Environment;

import java.util.HashMap;
import java.util.Map;

import static com.capspay.Kafka.TopicConstants.CAPSPAY_FPS_EOREMPLOYEE_TOPIC_ENV_VAR;
import static org.assertj.core.api.Assertions.assertThatNoException;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("EorEmployeeEventProducer Tests")
class EorEmployeeEventProducerTest {

    private static final String TEST_TOPIC = "test-eor-employee-topic";
    private static final String TEST_EVENT_KEY = "test-event-key";
    private static final String TEST_SERIALIZED_EVENT = "{\"eventData\":\"test\"}";

    @Mock
    private EventKeyBuilder<EorEmployeeEventDto> eventKeyBuilder;
    @Mock
    private EventMapper<EorEmployeeEventDto> eventMapper;
    @Mock
    private ObjectMapper objectMapper;
    @Mock
    private DataSyncProducer dataSyncProducer;
    @Mock
    private Environment environment;
    @Mock
    private CommonDao commonDao;

    private EorEmployeeEventProducer eorEmployeeEventProducer;
    private EorEmployeeEventDto testDto;

    @BeforeEach
    void setUp() {
        // Setup environment mock before creating the producer
        when(environment.getProperty(CAPSPAY_FPS_EOREMPLOYEE_TOPIC_ENV_VAR))
                .thenReturn(TEST_TOPIC);

        // Create the producer after setting up the environment mock
        eorEmployeeEventProducer = new EorEmployeeEventProducer(
                eventKeyBuilder,
                eventMapper,
                objectMapper,
                dataSyncProducer,
                environment,
                commonDao
        );

        testDto = new EorEmployeeEventDto(123);
    }

    @DisplayName("Should send event successfully for given action")
    @ParameterizedTest
    @EnumSource(ActionType.class)
    void shouldSendEventSuccessfullyForGivenAction(ActionType actionType) throws Exception {
        // Given
        Map<String, Object> eventMap = createTestEventMap();
        when(eventMapper.buildEventMap(testDto, actionType)).thenReturn(eventMap);
        when(eventKeyBuilder.buildEventKey(testDto)).thenReturn(TEST_EVENT_KEY);
        when(objectMapper.writeValueAsString(eventMap)).thenReturn(TEST_SERIALIZED_EVENT);

        // When
        assertThatNoException().isThrownBy(() ->
                eorEmployeeEventProducer.sendEvent(testDto, actionType)
        );

        // Then
        verify(eventMapper).buildEventMap(testDto, actionType);
        verify(eventKeyBuilder).buildEventKey(testDto);
        verify(objectMapper).writeValueAsString(eventMap);
        verify(dataSyncProducer).sendMessage(TEST_EVENT_KEY, TEST_SERIALIZED_EVENT, TEST_TOPIC);
    }

    @Test
    @DisplayName("Should handle JsonProcessingException gracefully during event serialization")
    void shouldHandleJsonProcessingExceptionGracefully() throws Exception {
        // Given
        Map<String, Object> eventMap = createTestEventMap();
        when(eventMapper.buildEventMap(testDto, ActionType.CREATE)).thenReturn(eventMap);
        when(eventKeyBuilder.buildEventKey(testDto)).thenReturn(TEST_EVENT_KEY);
        when(objectMapper.writeValueAsString(eventMap)).thenThrow(new JsonProcessingException("Serialization failed") {
        });

        // When
        assertThatNoException().isThrownBy(() ->
                eorEmployeeEventProducer.sendEvent(testDto, ActionType.CREATE)
        );

        // Then
        verify(eventMapper).buildEventMap(testDto, ActionType.CREATE);
        verify(eventKeyBuilder).buildEventKey(testDto);
        verify(objectMapper).writeValueAsString(eventMap);
        verify(dataSyncProducer, never()).sendMessage(anyString(), anyString(), anyString());
    }

    @Test
    @DisplayName("Should handle RuntimeException from producer gracefully")
    void shouldHandleProducerRuntimeExceptionGracefully() throws Exception {
        // Given
        Map<String, Object> eventMap = createTestEventMap();
        when(eventMapper.buildEventMap(testDto, ActionType.CREATE)).thenReturn(eventMap);
        when(eventKeyBuilder.buildEventKey(testDto)).thenReturn(TEST_EVENT_KEY);
        when(objectMapper.writeValueAsString(eventMap)).thenReturn(TEST_SERIALIZED_EVENT);
        doThrow(new RuntimeException("Producer failed")).when(dataSyncProducer)
                .sendMessage(TEST_EVENT_KEY, TEST_SERIALIZED_EVENT, TEST_TOPIC);

        // When
        assertThatNoException().isThrownBy(() ->
                eorEmployeeEventProducer.sendEvent(testDto, ActionType.CREATE)
        );

        // Then
        verify(eventMapper).buildEventMap(testDto, ActionType.CREATE);
        verify(eventKeyBuilder).buildEventKey(testDto);
        verify(objectMapper).writeValueAsString(eventMap);
        verify(dataSyncProducer).sendMessage(TEST_EVENT_KEY, TEST_SERIALIZED_EVENT, TEST_TOPIC);
    }

    @Test
    @DisplayName("Should handle exception from eventMapper not gracefully")
    void shouldHandleEventMapperExceptionNotGracefully() {
        // Given
        when(eventMapper.buildEventMap(testDto, ActionType.CREATE))
                .thenThrow(new RuntimeException("EventMapper failed"));

        // When & Then - Exception should NOT be caught gracefully since it's outside try-catch
        try {
            eorEmployeeEventProducer.sendEvent(testDto, ActionType.CREATE);
            // If we reach here, the test should fail
            throw new AssertionError("Expected RuntimeException was not thrown");
        } catch (RuntimeException e) {
            // Expected exception
            assertEquals("EventMapper failed", e.getMessage());
        }

        // Verify interactions up to the point of failure
        verify(eventMapper).buildEventMap(testDto, ActionType.CREATE);
        verifyNoInteractions(eventKeyBuilder);
        verifyNoInteractions(objectMapper);
        verifyNoInteractions(dataSyncProducer);
    }

    @Test
    @DisplayName("Should handle exception from eventKeyBuilder not gracefully")
    void shouldHandleEventKeyBuilderExceptionNotGracefully() {
        // Given
        Map<String, Object> eventMap = createTestEventMap();
        when(eventMapper.buildEventMap(testDto, ActionType.CREATE)).thenReturn(eventMap);
        when(eventKeyBuilder.buildEventKey(testDto))
                .thenThrow(new RuntimeException("EventKeyBuilder failed"));

        // When & Then - Exception should NOT be caught gracefully since it's outside try-catch
        try {
            eorEmployeeEventProducer.sendEvent(testDto, ActionType.CREATE);
            // If we reach here, the test should fail
            throw new AssertionError("Expected RuntimeException was not thrown");
        } catch (RuntimeException e) {
            // Expected exception
            assertEquals("EventKeyBuilder failed", e.getMessage());
        }

        // Verify interactions up to the point of failure
        verify(eventMapper).buildEventMap(testDto, ActionType.CREATE);
        verify(eventKeyBuilder).buildEventKey(testDto);
        verifyNoInteractions(objectMapper);
        verifyNoInteractions(dataSyncProducer);
    }

    private Map<String, Object> createTestEventMap() {
        Map<String, Object> eventMap = new HashMap<>();
        eventMap.put("eorEmployeeId", 123);
        eventMap.put("action", "CREATE");
        eventMap.put("timestamp", System.currentTimeMillis());
        return eventMap;
    }
}
