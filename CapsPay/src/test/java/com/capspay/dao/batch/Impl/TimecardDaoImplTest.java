package com.capspay.dao.batch.Impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.utils.ApplicationConstants;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.core.env.Environment;

import javax.persistence.EntityManager;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class TimecardDaoImplTest {

    @Mock
    private EntityManager entityManager;

    @Mock
    private SqlSessionTemplate sessionTemplate;

    @Mock
    private Environment environment;

    @Mock
    private CommonDao commonDao;

    @Mock
    private SqlSessionTemplate externalRSessionTemplate;


    @InjectMocks
    private TimecardDaoImpl timecardDao;

    @Test
    void getTimecardsList() {
        //GIVEN
        Long batchId = 1L;
        String lastName = "Doe";
        Integer isShowFlagged = 1;
        Integer isShowErrored = 1;
        Integer isShowNotes = 1;
        Integer startIndex = 1;
        String sortColumn = null;
        String sortOrder = null;
        Integer isClientUser = 1;
        Integer pageSize = 0;
        String filterParams = ApplicationConstants.EMPTY_STRING;
        List<TimecardDto> tcList = new ArrayList<>();
        when(sessionTemplate.selectList(eq("timecardSqlMap.getTimecardsList"), anyMap())).thenReturn(Collections.singletonList(new TimecardDto()));

        //WHEN
        List<TimecardDto> timecardsList = timecardDao.getTimecardsList(batchId, lastName, isShowFlagged, isShowErrored, isShowNotes, startIndex, sortColumn, sortOrder, isClientUser, pageSize, filterParams);
        //THEN
        assertThat(timecardsList).isNotNull().containsAll(tcList);
    }

    @Test
    void getTimecardsList_exceptionThrown() {
        //GIVEN
        Long batchId = 1L;
        String lastName = "Doe";
        Integer isShowFlagged = 1;
        Integer isShowErrored = 1;
        Integer isShowNotes = 1;
        Integer startIndex = 1;
        String sortColumn = null;
        String sortOrder = null;
        Integer isClientUser = 1;
        Integer pageSize = 0;
        String filterParams = ApplicationConstants.EMPTY_STRING;
        when(sessionTemplate.selectList(eq("timecardSqlMap.getTimecardsList"), anyMap())).thenThrow(new RuntimeException("error occurred while fetching timecards"));

        //WHEN-THEN
        assertThatThrownBy(() -> timecardDao.getTimecardsList(batchId, lastName, isShowFlagged, isShowErrored, isShowNotes, startIndex, sortColumn, sortOrder, isClientUser, pageSize, filterParams))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("error occurred while fetching timecards");
    }


}