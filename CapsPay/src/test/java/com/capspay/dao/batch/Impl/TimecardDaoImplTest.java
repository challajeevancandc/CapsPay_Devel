package com.capspay.dao.batch.Impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.model.timecard.TimecardHeader;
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
import static org.mockito.Mockito.verify;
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

    @Test
    void cloneTimecards_success() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        TimecardHeader clonedTimecard2 = new TimecardHeader();
        clonedTimecard2.setTimecardHeaderId(12092385L);

        List<TimecardHeader> expectedClonedTimecards = new ArrayList<>();
        expectedClonedTimecards.add(clonedTimecard1);
        expectedClonedTimecards.add(clonedTimecard2);

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap())).thenReturn(expectedClonedTimecards);

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(2);
        assertThat(result.get(0).getTimecardHeaderId()).isEqualTo(12092384L);
        assertThat(result.get(1).getTimecardHeaderId()).isEqualTo(12092385L);
    }

    @Test
    void cloneTimecards_emptyList() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap())).thenReturn(Collections.emptyList());

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_exceptionThrown() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenThrow(new RuntimeException("Error cloning timecards"));

        //WHEN-THEN
        assertThatThrownBy(() -> timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("Error cloning timecards");
    }

    // Negative test cases
    @Test
    void cloneTimecards_nullTimecardHeaderId() {
        //GIVEN
        Long timecardHeaderId = null;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenReturn(Collections.emptyList());

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_invalidTimecardHeaderId() {
        //GIVEN
        Long timecardHeaderId = -1L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenReturn(Collections.emptyList());

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_zeroTimecardHeaderId() {
        //GIVEN
        Long timecardHeaderId = 0L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenReturn(Collections.emptyList());

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_nullEorEmployeeIds() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = null;
        Integer updateUser = 100;

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenReturn(Collections.emptyList());

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_emptyEorEmployeeIds() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "";
        Integer updateUser = 100;

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenReturn(Collections.emptyList());

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_nullUpdateUser() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = null;

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenReturn(Collections.emptyList());

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_databaseError() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenThrow(new RuntimeException("Database connection failed"));

        //WHEN-THEN
        assertThatThrownBy(() -> timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("Database connection failed");
    }

    @Test
    void cloneTimecards_sqlException() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenThrow(new RuntimeException("SQL syntax error in stored procedure"));

        //WHEN-THEN
        assertThatThrownBy(() -> timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("SQL syntax error");
    }

    @Test
    void cloneTimecards_timecardNotFound() {
        //GIVEN
        Long timecardHeaderId = 99999999L; // Non-existent ID
        String eorEmployeeIds = "1,2,3";
        Integer updateUser = 100;

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenReturn(Collections.emptyList());

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    // Additional test cases
    @Test
    void cloneTimecards_multipleTimecards_success() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3,4,5";
        Integer updateUser = 100;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        TimecardHeader clonedTimecard2 = new TimecardHeader();
        clonedTimecard2.setTimecardHeaderId(12092385L);

        TimecardHeader clonedTimecard3 = new TimecardHeader();
        clonedTimecard3.setTimecardHeaderId(12092386L);

        TimecardHeader clonedTimecard4 = new TimecardHeader();
        clonedTimecard4.setTimecardHeaderId(12092387L);

        TimecardHeader clonedTimecard5 = new TimecardHeader();
        clonedTimecard5.setTimecardHeaderId(12092388L);

        List<TimecardHeader> expectedClonedTimecards = new ArrayList<>();
        expectedClonedTimecards.add(clonedTimecard1);
        expectedClonedTimecards.add(clonedTimecard2);
        expectedClonedTimecards.add(clonedTimecard3);
        expectedClonedTimecards.add(clonedTimecard4);
        expectedClonedTimecards.add(clonedTimecard5);

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenReturn(expectedClonedTimecards);

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(5);
        assertThat(result.get(0).getTimecardHeaderId()).isEqualTo(12092384L);
        assertThat(result.get(4).getTimecardHeaderId()).isEqualTo(12092388L);
    }

    @Test
    void cloneTimecards_singleTimecard_success() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1";
        Integer updateUser = 100;

        TimecardHeader clonedTimecard = new TimecardHeader();
        clonedTimecard.setTimecardHeaderId(12092384L);

        List<TimecardHeader> expectedClonedTimecards = new ArrayList<>();
        expectedClonedTimecards.add(clonedTimecard);

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenReturn(expectedClonedTimecards);

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(1);
        assertThat(result.get(0).getTimecardHeaderId()).isEqualTo(12092384L);
    }

    @Test
    void cloneTimecards_largeNumberOfEmployees() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20";
        Integer updateUser = 100;

        List<TimecardHeader> expectedClonedTimecards = new ArrayList<>();
        for (int i = 0; i < 20; i++) {
            TimecardHeader tc = new TimecardHeader();
            tc.setTimecardHeaderId(12092384L + i);
            expectedClonedTimecards.add(tc);
        }

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenReturn(expectedClonedTimecards);

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(20);
    }

    @Test
    void cloneTimecards_specialCharactersInEmployeeIds() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,3;4";
        Integer updateUser = 100;

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenReturn(Collections.emptyList());

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void cloneTimecards_duplicateEmployeeIds() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "1,2,2,3,3,3";
        Integer updateUser = 100;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        TimecardHeader clonedTimecard2 = new TimecardHeader();
        clonedTimecard2.setTimecardHeaderId(12092385L);

        TimecardHeader clonedTimecard3 = new TimecardHeader();
        clonedTimecard3.setTimecardHeaderId(12092386L);

        List<TimecardHeader> expectedClonedTimecards = new ArrayList<>();
        expectedClonedTimecards.add(clonedTimecard1);
        expectedClonedTimecards.add(clonedTimecard2);
        expectedClonedTimecards.add(clonedTimecard3);

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenReturn(expectedClonedTimecards);

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(3);
    }

    @Test
    void cloneTimecards_whitespaceInEmployeeIds() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = " 1 , 2 , 3 ";
        Integer updateUser = 100;

        TimecardHeader clonedTimecard1 = new TimecardHeader();
        clonedTimecard1.setTimecardHeaderId(12092384L);

        List<TimecardHeader> expectedClonedTimecards = new ArrayList<>();
        expectedClonedTimecards.add(clonedTimecard1);

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenReturn(expectedClonedTimecards);

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isNotEmpty();
    }

    @Test
    void cloneTimecards_singleEmployeeId() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "12345";
        Integer updateUser = 100;

        TimecardHeader clonedTimecard = new TimecardHeader();
        clonedTimecard.setTimecardHeaderId(12092384L);

        List<TimecardHeader> expectedClonedTimecards = new ArrayList<>();
        expectedClonedTimecards.add(clonedTimecard);

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenReturn(expectedClonedTimecards);

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).hasSize(1);
        assertThat(result.get(0).getTimecardHeaderId()).isEqualTo(12092384L);
    }

    @Test
    void cloneTimecards_invalidEmployeeIdFormat() {
        //GIVEN
        Long timecardHeaderId = 12092383L;
        String eorEmployeeIds = "abc,def,123";
        Integer updateUser = 100;

        when(sessionTemplate.<TimecardHeader>selectList(eq("timecardSqlMap.cloneTimecards"), anyMap()))
                .thenReturn(Collections.emptyList());

        //WHEN
        List<TimecardHeader> result = timecardDao.cloneTimecards(timecardHeaderId, eorEmployeeIds, updateUser);

        //THEN
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();
    }

    @Test
    void updateHomestateLocationAfterMatch_callsAllThreeSqlStatements() {
        //GIVEN
        Long timecardHeaderId = 12345L;
        Integer locationId = 27;
        Integer projectLocationId = 5;
        String workState = "WA";
        Integer updateUser = 100;

        //WHEN
        timecardDao.updateHomestateLocationAfterMatch(timecardHeaderId, locationId, projectLocationId, workState, updateUser);

        //THEN
        verify(sessionTemplate).update(eq("timecardSqlMap.updateHomestateLocationForTimecardHeader"), anyMap());
        verify(sessionTemplate).update(eq("timecardSqlMap.updateHomestateLocationForTimecardDay"), anyMap());
        verify(sessionTemplate).update(eq("timecardSqlMap.updateHomestateLocationForTimecardGross"), anyMap());
    }

    @Test
    void updateHomestateLocationAfterMatch_propagatesExceptionFromSessionTemplate() {
        //GIVEN
        Long timecardHeaderId = 12345L;
        Integer locationId = 27;
        Integer projectLocationId = 5;
        String workState = "WA";
        Integer updateUser = 100;

        when(sessionTemplate.update(eq("timecardSqlMap.updateHomestateLocationForTimecardHeader"), anyMap()))
                .thenThrow(new RuntimeException("Database error updating homestate"));

        //WHEN-THEN
        assertThatThrownBy(() -> timecardDao.updateHomestateLocationAfterMatch(timecardHeaderId, locationId, projectLocationId, workState, updateUser))
                .isInstanceOf(RuntimeException.class)
                .hasMessageContaining("Database error updating homestate");
    }

}