package com.capspay.controller.redis;

import com.capspay.dto.setup.UnionDto;
import com.capspay.service.redis.RedisService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class RedisControllerTest {

    @Mock
    private RedisService redisService;

    @InjectMocks
    private RedisController controller;

    @BeforeEach
    void setUp() {
    }

    @Test
    void addEntityInCacheSuccess() throws Exception {
        Map<Integer, UnionDto> unionMap = createMockUnionMap();
        doNothing().when(redisService).addEntityInCache(anyString(), anyMap());

        assertDoesNotThrow(() -> controller.addEntityInCache("entityKey", unionMap));
        verify(redisService, times(1)).addEntityInCache(anyString(), anyMap());
    }

    @Test
    void addEntityInCacheThrowsException() throws Exception {
        Map<Integer, UnionDto> unionMap = createMockUnionMap();
        doThrow(new RuntimeException("Cache error")).when(redisService).addEntityInCache(anyString(), anyMap());

        assertThrows(RuntimeException.class, () -> controller.addEntityInCache("entityKey", unionMap));
    }

    @Test
    void getCachedEntitySuccess() throws IOException {
        Map<Integer, UnionDto> mockMap = createMockUnionMap();
        when(redisService.getCachedEntity(anyString(), eq(UnionDto.class)))
                .thenReturn(mockMap);

        Map<Integer, UnionDto> result = controller.getCachedEntity("entityKey");

        assertNotNull(result);
        assertEquals(2, result.size());
        verify(redisService, times(1)).getCachedEntity(anyString(), eq(UnionDto.class));
    }

    @Test
    void getCachedEntityReturnsNull() throws IOException {
        when(redisService.getCachedEntity(anyString(), eq(UnionDto.class)))
                .thenReturn(null);

        Map<Integer, UnionDto> result = controller.getCachedEntity("entityKey");

        assertNull(result);
    }

    @Test
    void getCachedEntityThrowsException() throws IOException {
        when(redisService.getCachedEntity(anyString(), eq(UnionDto.class)))
                .thenThrow(new RuntimeException("Cache error"));

        assertThrows(RuntimeException.class, () -> controller.getCachedEntity("entityKey"));
    }

    //...existing code...

    @Test
    void getCachedKeyThrowsException() throws IOException {
        when(redisService.getCachedKey(anyString(), anyInt(), eq(UnionDto.class)))
                .thenThrow(new RuntimeException("Cache error"));

        assertThrows(RuntimeException.class, () -> controller.getCachedKey(1, "entityKey"));
    }

    //...existing code...

    @Test
    void deleteCachedKeyThrowsException() throws IOException {
        doThrow(new RuntimeException("Cache error")).when(redisService).deleteCachedKey(anyString(), anyInt());

        assertThrows(RuntimeException.class, () -> controller.deleteCachedKey("entityKey", 1));
    }

    //...existing code...

    @Test
    void deleteEntityThrowsException() throws IOException {
        doThrow(new RuntimeException("Cache error")).when(redisService).deleteEntity(anyString());

        assertThrows(RuntimeException.class, () -> controller.deleteEntity("entityKey"));
    }

    @Test
    void addKeyInCacheWithNullDto() throws Exception {
        assertThrows(NullPointerException.class, () -> controller.addKeyInCache(null, "entityKey"));
    }

    @Test
    void updateCachedKeyWithNullDto() throws Exception {
        assertThrows(NullPointerException.class, () -> controller.updateCachedKey(null, "entityKey"));
    }

    private Map<Integer, UnionDto> createMockUnionMap() {
        Map<Integer, UnionDto> map = new HashMap<>();
        UnionDto dto1 = new UnionDto();
        dto1.setUnionLocalId(1);
        map.put(1, dto1);

        UnionDto dto2 = new UnionDto();
        dto2.setUnionLocalId(2);
        map.put(2, dto2);

        return map;
    }

    private UnionDto createMockUnionDto() {
        UnionDto dto = new UnionDto();
        return dto;
    }
}
