package com.capspay.dao.client.impl;

import com.capspay.dto.eor.EorRecordDto;
import com.capspay.dto.eor.EorSearchRequestDto;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mybatis.spring.SqlSessionTemplate;

import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;

/**
 * Unit tests for ProjectDaoImpl#getEorRecordList(EorSearchRequestDto)
 * JUnit 4 + Mockito, Java 8 compatible.
 */
@ExtendWith(MockitoExtension.class)
public class ProjectDaoImplTest {

    @InjectMocks
    private ProjectDaoImpl projectDao;

    @Mock private SqlSessionTemplate externalRSessionTemplate;

    private EorSearchRequestDto request;

    @BeforeEach
    public void setUp() {
        request = new EorSearchRequestDto();
        request.setClientId(8286);
        request.setSearch("alex smith");
        request.setOffset(20);
        request.setRows(10);
    }

    @Test
    public void getEorRecordList_returnsList_andPassesCorrectParams() throws Exception {
        // Arrange
        EorRecordDto r1 = new EorRecordDto();
        r1.setClientId(1234);
        r1.setEmail("alex.smith@gmail.com");
        EorRecordDto r2 = new EorRecordDto();
        r2.setClientId(1234);
        r2.setEmail("smith.alex@gmail.com");

        ArgumentCaptor<Map> mapCaptor = ArgumentCaptor.forClass(Map.class);

        when(externalRSessionTemplate.selectList(eq("projectSqlMap.getEorRecordList"), anyMap()))
                .thenReturn(Arrays.asList(r1, r2));

        // Act
        List<EorRecordDto> actual = projectDao.getEorRecordList(request);

        // Assert: statement id called once
        verify(externalRSessionTemplate, times(1))
                .selectList(eq("projectSqlMap.getEorRecordList"), mapCaptor.capture());

        // Assert: parameters correctness
        Map<String, Object> sent = mapCaptor.getValue();
        assertEquals(Integer.valueOf(8286), sent.get("clientId"));
        assertEquals("alex smith", sent.get("search"));
        assertEquals(Integer.valueOf(20), sent.get("offset"));
        assertEquals(Integer.valueOf(10), sent.get("rows"));

        // Assert: returned list propagated
        assertNotNull(actual);
        assertEquals(2, actual.size());
    }

    @Test
    public void getEorRecordList_returnsEmptyList() throws Exception {
        // Arrange
        when(externalRSessionTemplate.selectList(eq("projectSqlMap.getEorRecordList"), anyMap()))
                .thenReturn(Collections.emptyList());

        // Act
        List<EorRecordDto> actual = projectDao.getEorRecordList(request);

        // Assert
        assertNotNull(actual);
        assertTrue(actual.isEmpty());
        verify(externalRSessionTemplate, times(1))
                .selectList(eq("projectSqlMap.getEorRecordList"), anyMap());
    }

    @Test
    public void getEorRecordList_allowsNullSearch_inParams() throws Exception {
        // Arrange: null search
        request.setSearch(null);

        ArgumentCaptor<Map> mapCaptor = ArgumentCaptor.forClass(Map.class);
        when(externalRSessionTemplate.selectList(eq("projectSqlMap.getEorRecordList"), anyMap()))
                .thenReturn(Collections.emptyList());

        // Act
        List<EorRecordDto> actual = projectDao.getEorRecordList(request);

        // Assert
        assertNotNull(actual);
        verify(externalRSessionTemplate).selectList(eq("projectSqlMap.getEorRecordList"), mapCaptor.capture());
        Map<String, Object> sent = mapCaptor.getValue();
        assertTrue(sent.containsKey("search"));
        assertNull(sent.get("search"));
    }
}