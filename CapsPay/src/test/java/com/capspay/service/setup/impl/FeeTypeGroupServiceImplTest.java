package com.capspay.service.setup.impl;

import com.capspay.dao.setup.FeeTypeGroupDao;
import com.capspay.dto.setup.FeeTypeGroupDto;
import com.capspay.dto.setup.SyncFeeTypeGroupsRequest;
import com.capspay.mapper.setup.FeeTypeGroupMapper;
import com.capspay.model.setup.FeeType;
import com.capspay.model.setup.FeeTypeGroup;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Arrays;
import java.util.Collections;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * Unit tests for FeeTypeGroupServiceImpl
 * Tests all business logic operations including list retrieval and synchronization
 *
 * @author CAPSPay
 */
@ExtendWith(MockitoExtension.class)
public class FeeTypeGroupServiceImplTest {

    @Mock
    private FeeTypeGroupDao feeTypeGroupDao;

    @Mock
    private FeeTypeGroupMapper feeTypeGroupMapper;

    @InjectMocks
    private FeeTypeGroupServiceImpl feeTypeGroupService;

    private FeeTypeGroup feeTypeGroup1;
    private FeeTypeGroup feeTypeGroup2;
    private FeeTypeGroupDto feeTypeGroupDto1;
    private FeeTypeGroupDto feeTypeGroupDto2;
    private FeeType feeType1;
    private FeeType feeType2;

    @BeforeEach
    public void setUp() {
        // Setup FeeType entities
        feeType1 = new FeeType();
        feeType1.setFeeTypeId(1);
        feeType1.setFeeType("Type1");
        feeType1.setDescription("Description 1");

        feeType2 = new FeeType();
        feeType2.setFeeTypeId(2);
        feeType2.setFeeType("Type2");
        feeType2.setDescription("Description 2");

        // Setup FeeTypeGroup entities
        feeTypeGroup1 = new FeeTypeGroup();
        feeTypeGroup1.setFeeTypeGroupId(1);
        feeTypeGroup1.setFeeTypeId(1);
        feeTypeGroup1.setDeleted(0);
        feeTypeGroup1.setUpdateCount(0);

        feeTypeGroup2 = new FeeTypeGroup();
        feeTypeGroup2.setFeeTypeGroupId(2);
        feeTypeGroup2.setFeeTypeId(2);
        feeTypeGroup2.setDeleted(0);
        feeTypeGroup2.setUpdateCount(0);

        // Setup FeeTypeGroupDto
        feeTypeGroupDto1 = new FeeTypeGroupDto();
        feeTypeGroupDto1.setFeeTypeGroupId(1);
        feeTypeGroupDto1.setFeeTypeId(1);
        feeTypeGroupDto1.setFeeType("Type1");
        feeTypeGroupDto1.setDescription("Description 1");
        feeTypeGroupDto1.setDeleted(0);

        feeTypeGroupDto2 = new FeeTypeGroupDto();
        feeTypeGroupDto2.setFeeTypeGroupId(2);
        feeTypeGroupDto2.setFeeTypeId(2);
        feeTypeGroupDto2.setFeeType("Type2");
        feeTypeGroupDto2.setDescription("Description 2");
        feeTypeGroupDto2.setDeleted(0);
    }

    // ==================== GET FEE TYPE GROUP LIST TESTS ====================

    @Test
    public void testGetFeeTypeGroupList_Success() {
        // Arrange
        List<FeeTypeGroup> feeTypeGroups = Arrays.asList(feeTypeGroup1, feeTypeGroup2);
        List<FeeType> feeTypes = Arrays.asList(feeType1, feeType2);

        // Create DTOs without feeType and description (as mapper would)
        FeeTypeGroupDto dtoFromMapper1 = new FeeTypeGroupDto();
        dtoFromMapper1.setFeeTypeGroupId(1);
        dtoFromMapper1.setFeeTypeId(1);
        dtoFromMapper1.setDeleted(0);

        FeeTypeGroupDto dtoFromMapper2 = new FeeTypeGroupDto();
        dtoFromMapper2.setFeeTypeGroupId(2);
        dtoFromMapper2.setFeeTypeId(2);
        dtoFromMapper2.setDeleted(0);

        when(feeTypeGroupDao.findAllFeeTypeGroups()).thenReturn(feeTypeGroups);
        when(feeTypeGroupDao.findFeeTypesByIds(Arrays.asList(1, 2))).thenReturn(feeTypes);
        when(feeTypeGroupMapper.toDto(feeTypeGroup1)).thenReturn(dtoFromMapper1);
        when(feeTypeGroupMapper.toDto(feeTypeGroup2)).thenReturn(dtoFromMapper2);

        // Act
        List<FeeTypeGroupDto> result = feeTypeGroupService.getFeeTypeGroupList();

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).hasSize(2);
        assertThat(result.get(0).getFeeTypeGroupId()).isEqualTo(1);
        assertThat(result.get(0).getFeeType()).isEqualTo("Type1");
        assertThat(result.get(0).getDescription()).isEqualTo("Description 1");
        assertThat(result.get(1).getFeeTypeGroupId()).isEqualTo(2);
        assertThat(result.get(1).getFeeType()).isEqualTo("Type2");
        assertThat(result.get(1).getDescription()).isEqualTo("Description 2");

        verify(feeTypeGroupDao).findAllFeeTypeGroups();
        verify(feeTypeGroupDao).findFeeTypesByIds(anyList());
        verify(feeTypeGroupMapper, times(2)).toDto(any(FeeTypeGroup.class));
    }

    @Test
    public void testGetFeeTypeGroupList_EmptyList() {
        // Arrange
        when(feeTypeGroupDao.findAllFeeTypeGroups()).thenReturn(Collections.emptyList());

        // Act
        List<FeeTypeGroupDto> result = feeTypeGroupService.getFeeTypeGroupList();

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        verify(feeTypeGroupDao).findAllFeeTypeGroups();
        verify(feeTypeGroupMapper, never()).toDto(any());
    }

    // ==================== GET FEES NOT ASSOCIATED TESTS ====================

    @Test
    public void testGetFeesNotAssociatedToFeeTypeGroup_Success() {
        // Arrange
        List<FeeType> unassociatedFeeTypes = Arrays.asList(feeType1, feeType2);

        // Create DTOs with fee type information (as mapper would)
        FeeTypeGroupDto dtoFromMapper1 = new FeeTypeGroupDto();
        dtoFromMapper1.setFeeTypeId(1);
        dtoFromMapper1.setFeeType("Type1");
        dtoFromMapper1.setDescription("Description 1");
        dtoFromMapper1.setDeleted(0);

        FeeTypeGroupDto dtoFromMapper2 = new FeeTypeGroupDto();
        dtoFromMapper2.setFeeTypeId(2);
        dtoFromMapper2.setFeeType("Type2");
        dtoFromMapper2.setDescription("Description 2");
        dtoFromMapper2.setDeleted(0);

        when(feeTypeGroupDao.findFeeTypesNotInGroup(null)).thenReturn(unassociatedFeeTypes);
        when(feeTypeGroupMapper.feeTypeToDtoForUnassociated(feeType1)).thenReturn(dtoFromMapper1);
        when(feeTypeGroupMapper.feeTypeToDtoForUnassociated(feeType2)).thenReturn(dtoFromMapper2);

        // Act
        List<FeeTypeGroupDto> result = feeTypeGroupService.getFeesNotAssociatedToFeeTypeGroup(null);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).hasSize(2);
        assertThat(result.get(0).getFeeTypeId()).isEqualTo(1);
        assertThat(result.get(0).getFeeType()).isEqualTo("Type1");
        assertThat(result.get(0).getDescription()).isEqualTo("Description 1");
        assertThat(result.get(0).getDeleted()).isEqualTo(0);
        assertThat(result.get(1).getFeeTypeId()).isEqualTo(2);
        assertThat(result.get(1).getFeeType()).isEqualTo("Type2");
        assertThat(result.get(1).getDescription()).isEqualTo("Description 2");
        assertThat(result.get(1).getDeleted()).isEqualTo(0);

        verify(feeTypeGroupDao).findFeeTypesNotInGroup(null);
        verify(feeTypeGroupMapper).feeTypeToDtoForUnassociated(feeType1);
        verify(feeTypeGroupMapper).feeTypeToDtoForUnassociated(feeType2);
    }

    @Test
    public void testGetFeesNotAssociatedToFeeTypeGroup_EmptyList() {
        // Arrange
        when(feeTypeGroupDao.findFeeTypesNotInGroup(null)).thenReturn(Collections.emptyList());

        // Act
        List<FeeTypeGroupDto> result = feeTypeGroupService.getFeesNotAssociatedToFeeTypeGroup(null);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        verify(feeTypeGroupDao).findFeeTypesNotInGroup(null);
    }

    // ==================== SYNC FEE TYPE GROUPS TESTS ====================

    @Test
    public void testSyncFeeTypeGroups_CreateNewGroups() {
        // Arrange
        List<Integer> feeTypeIds = Arrays.asList(1, 2);
        List<FeeType> feeTypes = Arrays.asList(feeType1, feeType2);

        when(feeTypeGroupDao.findExistingFeeTypeIds(anyList())).thenReturn(feeTypeIds);
        when(feeTypeGroupDao.findByFeeTypeIds(anyList())).thenReturn(Collections.emptyList());
        when(feeTypeGroupDao.findAllActive()).thenReturn(Collections.emptyList());
        when(feeTypeGroupDao.findFeeTypesByIds(anyList())).thenReturn(feeTypes);

        FeeTypeGroup savedGroup1 = new FeeTypeGroup();
        savedGroup1.setFeeTypeGroupId(1);
        savedGroup1.setFeeTypeId(1);
        savedGroup1.setDeleted(0);

        FeeTypeGroup savedGroup2 = new FeeTypeGroup();
        savedGroup2.setFeeTypeGroupId(2);
        savedGroup2.setFeeTypeId(2);
        savedGroup2.setDeleted(0);

        // Create DTOs without feeType/description (as mapper would)
        FeeTypeGroupDto dtoFromMapper1 = new FeeTypeGroupDto();
        dtoFromMapper1.setFeeTypeGroupId(1);
        dtoFromMapper1.setFeeTypeId(1);
        dtoFromMapper1.setDeleted(0);

        FeeTypeGroupDto dtoFromMapper2 = new FeeTypeGroupDto();
        dtoFromMapper2.setFeeTypeGroupId(2);
        dtoFromMapper2.setFeeTypeId(2);
        dtoFromMapper2.setDeleted(0);

        when(feeTypeGroupDao.saveOrUpdateFeeTypeGroup(any(FeeTypeGroup.class)))
            .thenReturn(savedGroup1, savedGroup2);
        when(feeTypeGroupMapper.toDto(any(FeeTypeGroup.class)))
            .thenReturn(dtoFromMapper1, dtoFromMapper2);

        // Act
        Integer userId = 1;
        SyncFeeTypeGroupsRequest request = new SyncFeeTypeGroupsRequest(feeTypeIds, userId);
        List<FeeTypeGroupDto> result = feeTypeGroupService.syncFeeTypeGroups(request);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).hasSize(2);
        // Verify enrichment populated feeType and description
        assertThat(result.get(0).getFeeType()).isEqualTo("Type1");
        assertThat(result.get(0).getDescription()).isEqualTo("Description 1");
        assertThat(result.get(1).getFeeType()).isEqualTo("Type2");
        assertThat(result.get(1).getDescription()).isEqualTo("Description 2");

        verify(feeTypeGroupDao).findExistingFeeTypeIds(anyList());
        verify(feeTypeGroupDao).findByFeeTypeIds(anyList());
        verify(feeTypeGroupDao).findFeeTypesByIds(anyList());
        verify(feeTypeGroupDao, times(2)).saveOrUpdateFeeTypeGroup(any(FeeTypeGroup.class));
        verify(feeTypeGroupMapper, times(2)).toDto(any(FeeTypeGroup.class));
    }

    @Test
    public void testSyncFeeTypeGroups_RestoreSoftDeletedGroups() {
        // Arrange
        List<Integer> feeTypeIds = Arrays.asList(1, 2);

        FeeTypeGroup deletedGroup1 = new FeeTypeGroup();
        deletedGroup1.setFeeTypeGroupId(1);
        deletedGroup1.setFeeTypeId(1);
        deletedGroup1.setDeleted(1);

        FeeTypeGroup deletedGroup2 = new FeeTypeGroup();
        deletedGroup2.setFeeTypeGroupId(2);
        deletedGroup2.setFeeTypeId(2);
        deletedGroup2.setDeleted(1);

        when(feeTypeGroupDao.findExistingFeeTypeIds(anyList())).thenReturn(feeTypeIds);
        when(feeTypeGroupDao.findByFeeTypeIds(anyList())).thenReturn(Arrays.asList(deletedGroup1, deletedGroup2));
        when(feeTypeGroupDao.findAllActive()).thenReturn(Collections.emptyList());

        FeeTypeGroup restoredGroup1 = new FeeTypeGroup();
        restoredGroup1.setFeeTypeGroupId(1);
        restoredGroup1.setFeeTypeId(1);
        restoredGroup1.setDeleted(0);

        FeeTypeGroup restoredGroup2 = new FeeTypeGroup();
        restoredGroup2.setFeeTypeGroupId(2);
        restoredGroup2.setFeeTypeId(2);
        restoredGroup2.setDeleted(0);

        when(feeTypeGroupDao.saveOrUpdateFeeTypeGroup(any(FeeTypeGroup.class)))
            .thenReturn(restoredGroup1, restoredGroup2);
        when(feeTypeGroupMapper.toDto(any(FeeTypeGroup.class)))
            .thenReturn(feeTypeGroupDto1, feeTypeGroupDto2);

        // Act
        Integer userId = 1;
        SyncFeeTypeGroupsRequest request = new SyncFeeTypeGroupsRequest(feeTypeIds, userId);
        List<FeeTypeGroupDto> result = feeTypeGroupService.syncFeeTypeGroups(request);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).hasSize(2);

        // Verify deleted flag was set to 0
        ArgumentCaptor<FeeTypeGroup> captor = ArgumentCaptor.forClass(FeeTypeGroup.class);
        verify(feeTypeGroupDao, times(2)).saveOrUpdateFeeTypeGroup(captor.capture());
        List<FeeTypeGroup> capturedGroups = captor.getAllValues();
        assertThat(capturedGroups.get(0).getDeleted()).isEqualTo(0);
        assertThat(capturedGroups.get(1).getDeleted()).isEqualTo(0);
    }

    @Test
    public void testSyncFeeTypeGroups_KeepActiveGroups() {
        // Arrange
        List<Integer> feeTypeIds = Arrays.asList(1, 2);


        FeeTypeGroup activeGroup1 = new FeeTypeGroup();
        activeGroup1.setFeeTypeGroupId(1);
        activeGroup1.setFeeTypeId(1);
        activeGroup1.setDeleted(0);

        FeeTypeGroup activeGroup2 = new FeeTypeGroup();
        activeGroup2.setFeeTypeGroupId(2);
        activeGroup2.setFeeTypeId(2);
        activeGroup2.setDeleted(0);

        when(feeTypeGroupDao.findExistingFeeTypeIds(anyList())).thenReturn(feeTypeIds);
        when(feeTypeGroupDao.findByFeeTypeIds(anyList())).thenReturn(Arrays.asList(activeGroup1, activeGroup2));
        when(feeTypeGroupDao.findAllActive()).thenReturn(Arrays.asList(activeGroup1, activeGroup2));
        when(feeTypeGroupMapper.toDto(activeGroup1)).thenReturn(feeTypeGroupDto1);
        when(feeTypeGroupMapper.toDto(activeGroup2)).thenReturn(feeTypeGroupDto2);

        // Act
        Integer userId = 1;
        SyncFeeTypeGroupsRequest request = new SyncFeeTypeGroupsRequest(feeTypeIds, userId);
        List<FeeTypeGroupDto> result = feeTypeGroupService.syncFeeTypeGroups(request);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).hasSize(2);

        // Verify no save operations (groups already active, no deletes needed)
        verify(feeTypeGroupDao, never()).saveOrUpdateFeeTypeGroup(any(FeeTypeGroup.class));
        verify(feeTypeGroupDao, never()).bulkSoftDelete(anyList(), anyInt());
    }

    @Test
    @SuppressWarnings("unchecked")
    public void testSyncFeeTypeGroups_SoftDeleteGroupsNotInRequest() {
        // Arrange
        List<Integer> feeTypeIds = Collections.singletonList(1);

        FeeTypeGroup activeGroup1 = new FeeTypeGroup();
        activeGroup1.setFeeTypeGroupId(1);
        activeGroup1.setFeeTypeId(1);
        activeGroup1.setDeleted(0);

        FeeTypeGroup activeGroup2 = new FeeTypeGroup();
        activeGroup2.setFeeTypeGroupId(2);
        activeGroup2.setFeeTypeId(2);
        activeGroup2.setDeleted(0);

        when(feeTypeGroupDao.findExistingFeeTypeIds(anyList())).thenReturn(feeTypeIds);
        when(feeTypeGroupDao.findByFeeTypeIds(anyList())).thenReturn(Collections.singletonList(activeGroup1));
        when(feeTypeGroupDao.findAllActive()).thenReturn(Arrays.asList(activeGroup1, activeGroup2));
        when(feeTypeGroupDao.bulkSoftDelete(anyList(), anyInt())).thenReturn(1);
        when(feeTypeGroupMapper.toDto(activeGroup1)).thenReturn(feeTypeGroupDto1);

        // Act
        Integer userId = 1;
        SyncFeeTypeGroupsRequest request = new SyncFeeTypeGroupsRequest(feeTypeIds, userId);
        List<FeeTypeGroupDto> result = feeTypeGroupService.syncFeeTypeGroups(request);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).hasSize(1);

        // Verify group 2 was soft-deleted via bulkSoftDelete with userId
        ArgumentCaptor<List<Integer>> idsCaptor = ArgumentCaptor.forClass(List.class);
        ArgumentCaptor<Integer> userIdCaptor = ArgumentCaptor.forClass(Integer.class);
        verify(feeTypeGroupDao).bulkSoftDelete(idsCaptor.capture(), userIdCaptor.capture());
        List<Integer> deletedIds = idsCaptor.getValue();
        assertThat(deletedIds).contains(2);
        assertThat(userIdCaptor.getValue()).isEqualTo(userId);
    }

    @Test
    public void testSyncFeeTypeGroups_EmptyInput() {
        // Arrange
        List<Integer> feeTypeIds = Collections.emptyList();

        FeeTypeGroup activeGroup = new FeeTypeGroup();
        activeGroup.setFeeTypeGroupId(1);
        activeGroup.setFeeTypeId(1);
        activeGroup.setDeleted(0);

        when(feeTypeGroupDao.findExistingFeeTypeIds(anyList())).thenReturn(Collections.emptyList());
        when(feeTypeGroupDao.findByFeeTypeIds(anyList())).thenReturn(Collections.emptyList());
        when(feeTypeGroupDao.findAllActive()).thenReturn(Collections.singletonList(activeGroup));
        when(feeTypeGroupDao.bulkSoftDelete(anyList(), anyInt())).thenReturn(1);

        // Act
        Integer userId = 1;
        SyncFeeTypeGroupsRequest request = new SyncFeeTypeGroupsRequest(feeTypeIds, userId);
        List<FeeTypeGroupDto> result = feeTypeGroupService.syncFeeTypeGroups(request);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        // Verify all active groups are soft-deleted with userId
        verify(feeTypeGroupDao).bulkSoftDelete(anyList(), eq(userId));
    }

    @Test
    public void testSyncFeeTypeGroups_NullInput() {
        // Arrange
        when(feeTypeGroupDao.findExistingFeeTypeIds(anyList())).thenReturn(Collections.emptyList());
        when(feeTypeGroupDao.findByFeeTypeIds(anyList())).thenReturn(Collections.emptyList());
        when(feeTypeGroupDao.findAllActive()).thenReturn(Collections.emptyList());

        // Act
        Integer userId = 1;
        SyncFeeTypeGroupsRequest request = new SyncFeeTypeGroupsRequest(null, userId);
        List<FeeTypeGroupDto> result = feeTypeGroupService.syncFeeTypeGroups(request);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).isEmpty();

        verify(feeTypeGroupDao).findExistingFeeTypeIds(anyList());
    }

    @Test
    public void testSyncFeeTypeGroups_FilterInvalidFeeTypeIds() {
        // Arrange
        List<Integer> feeTypeIds = Arrays.asList(1, 2, 3);
        List<Integer> validFeeTypeIds = Arrays.asList(1, 2); // Only 1 and 2 exist

        FeeTypeGroup group1 = new FeeTypeGroup();
        group1.setFeeTypeGroupId(1);
        group1.setFeeTypeId(1);
        group1.setDeleted(0);

        FeeTypeGroup group2 = new FeeTypeGroup();
        group2.setFeeTypeGroupId(2);
        group2.setFeeTypeId(2);
        group2.setDeleted(0);

        when(feeTypeGroupDao.findExistingFeeTypeIds(anyList())).thenReturn(validFeeTypeIds);
        when(feeTypeGroupDao.findByFeeTypeIds(anyList())).thenReturn(Arrays.asList(group1, group2));
        when(feeTypeGroupDao.findAllActive()).thenReturn(Arrays.asList(group1, group2));
        when(feeTypeGroupMapper.toDto(group1)).thenReturn(feeTypeGroupDto1);
        when(feeTypeGroupMapper.toDto(group2)).thenReturn(feeTypeGroupDto2);

        // Act
        Integer userId = 1;
        SyncFeeTypeGroupsRequest request = new SyncFeeTypeGroupsRequest(feeTypeIds, userId);
        List<FeeTypeGroupDto> result = feeTypeGroupService.syncFeeTypeGroups(request);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).hasSize(2);
        assertThat(result).extracting(FeeTypeGroupDto::getFeeTypeId).containsExactlyInAnyOrder(1, 2);

        verify(feeTypeGroupDao).findExistingFeeTypeIds(anyList());
    }

    @Test
    public void testSyncFeeTypeGroups_RemoveDuplicateIds() {
        // Arrange
        List<Integer> feeTypeIds = Arrays.asList(1, 1, 2, 2); // Duplicates
        List<Integer> uniqueFeeTypeIds = Arrays.asList(1, 2);

        when(feeTypeGroupDao.findExistingFeeTypeIds(anyList())).thenReturn(uniqueFeeTypeIds);
        when(feeTypeGroupDao.findByFeeTypeIds(anyList())).thenReturn(Collections.emptyList());
        when(feeTypeGroupDao.findAllActive()).thenReturn(Collections.emptyList());

        FeeTypeGroup savedGroup1 = new FeeTypeGroup();
        savedGroup1.setFeeTypeGroupId(1);
        savedGroup1.setFeeTypeId(1);

        FeeTypeGroup savedGroup2 = new FeeTypeGroup();
        savedGroup2.setFeeTypeGroupId(2);
        savedGroup2.setFeeTypeId(2);

        when(feeTypeGroupDao.saveOrUpdateFeeTypeGroup(any(FeeTypeGroup.class)))
            .thenReturn(savedGroup1, savedGroup2);
        when(feeTypeGroupMapper.toDto(any(FeeTypeGroup.class)))
            .thenReturn(feeTypeGroupDto1, feeTypeGroupDto2);

        // Act
        Integer userId = 1;
        SyncFeeTypeGroupsRequest request = new SyncFeeTypeGroupsRequest(feeTypeIds, userId);
        List<FeeTypeGroupDto> result = feeTypeGroupService.syncFeeTypeGroups(request);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).hasSize(2);

        // Verify only 2 groups created (no duplicates)
        verify(feeTypeGroupDao, times(2)).saveOrUpdateFeeTypeGroup(any(FeeTypeGroup.class));
    }

    @Test
    @SuppressWarnings("unchecked")
    public void testSyncFeeTypeGroups_FilterNullAndInvalidIds() {
        // Arrange
        List<Integer> feeTypeIds = Arrays.asList(null, 0, -1, 1, 2);
        List<Integer> validFeeTypeIds = Arrays.asList(1, 2);

        when(feeTypeGroupDao.findExistingFeeTypeIds(anyList())).thenReturn(validFeeTypeIds);
        when(feeTypeGroupDao.findByFeeTypeIds(anyList())).thenReturn(Collections.emptyList());
        when(feeTypeGroupDao.findAllActive()).thenReturn(Collections.emptyList());

        FeeTypeGroup savedGroup1 = new FeeTypeGroup();
        savedGroup1.setFeeTypeGroupId(1);
        savedGroup1.setFeeTypeId(1);

        FeeTypeGroup savedGroup2 = new FeeTypeGroup();
        savedGroup2.setFeeTypeGroupId(2);
        savedGroup2.setFeeTypeId(2);

        when(feeTypeGroupDao.saveOrUpdateFeeTypeGroup(any(FeeTypeGroup.class)))
            .thenReturn(savedGroup1, savedGroup2);
        when(feeTypeGroupMapper.toDto(any(FeeTypeGroup.class)))
            .thenReturn(feeTypeGroupDto1, feeTypeGroupDto2);

        // Act
        Integer userId = 1;
        SyncFeeTypeGroupsRequest request = new SyncFeeTypeGroupsRequest(feeTypeIds, userId);
        List<FeeTypeGroupDto> result = feeTypeGroupService.syncFeeTypeGroups(request);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).hasSize(2);

        // Verify null, 0, and negative IDs were filtered out
        ArgumentCaptor<List<Integer>> captor = ArgumentCaptor.forClass(List.class);
        verify(feeTypeGroupDao).findExistingFeeTypeIds(captor.capture());
        List<Integer> sentIds = captor.getValue();
        assertThat(sentIds).containsExactlyInAnyOrder(1, 2);
        assertThat(sentIds).doesNotContain(null, 0, -1);
    }

    @Test
    public void testSyncFeeTypeGroups_MixedScenario() {
        // Arrange - Mix of new groups, active groups, and soft-deleted groups
        List<Integer> feeTypeIds = Arrays.asList(1, 2, 3);

        FeeTypeGroup activeGroup1 = new FeeTypeGroup();
        activeGroup1.setFeeTypeGroupId(1);
        activeGroup1.setFeeTypeId(1);
        activeGroup1.setDeleted(0);

        FeeTypeGroup deletedGroup2 = new FeeTypeGroup();
        deletedGroup2.setFeeTypeGroupId(2);
        deletedGroup2.setFeeTypeId(2);
        deletedGroup2.setDeleted(1);

        // Group 3 doesn't exist yet

        FeeTypeGroup activeGroup4 = new FeeTypeGroup();
        activeGroup4.setFeeTypeGroupId(4);
        activeGroup4.setFeeTypeId(4);
        activeGroup4.setDeleted(0);

        when(feeTypeGroupDao.findExistingFeeTypeIds(anyList())).thenReturn(feeTypeIds);
        when(feeTypeGroupDao.findByFeeTypeIds(anyList())).thenReturn(Arrays.asList(activeGroup1, deletedGroup2));
        when(feeTypeGroupDao.findAllActive()).thenReturn(Arrays.asList(activeGroup1, activeGroup4));
        when(feeTypeGroupDao.bulkSoftDelete(anyList(), anyInt())).thenReturn(1);

        FeeTypeGroup restoredGroup2 = new FeeTypeGroup();
        restoredGroup2.setFeeTypeGroupId(2);
        restoredGroup2.setFeeTypeId(2);
        restoredGroup2.setDeleted(0);

        FeeTypeGroup newGroup3 = new FeeTypeGroup();
        newGroup3.setFeeTypeGroupId(3);
        newGroup3.setFeeTypeId(3);
        newGroup3.setDeleted(0);

        when(feeTypeGroupDao.saveOrUpdateFeeTypeGroup(any(FeeTypeGroup.class)))
            .thenReturn(restoredGroup2, newGroup3);

        FeeTypeGroupDto dto1 = new FeeTypeGroupDto();
        dto1.setFeeTypeId(1);
        FeeTypeGroupDto dto2 = new FeeTypeGroupDto();
        dto2.setFeeTypeId(2);
        FeeTypeGroupDto dto3 = new FeeTypeGroupDto();
        dto3.setFeeTypeId(3);

        when(feeTypeGroupMapper.toDto(activeGroup1)).thenReturn(dto1);
        when(feeTypeGroupMapper.toDto(restoredGroup2)).thenReturn(dto2);
        when(feeTypeGroupMapper.toDto(newGroup3)).thenReturn(dto3);

        // Act
        Integer userId = 1;
        SyncFeeTypeGroupsRequest request = new SyncFeeTypeGroupsRequest(feeTypeIds, userId);
        List<FeeTypeGroupDto> result = feeTypeGroupService.syncFeeTypeGroups(request);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).hasSize(3);
        assertThat(result).extracting(FeeTypeGroupDto::getFeeTypeId).containsExactlyInAnyOrder(1, 2, 3);

        // Verify group 2 was restored and group 3 was created
        verify(feeTypeGroupDao, times(2)).saveOrUpdateFeeTypeGroup(any(FeeTypeGroup.class));

        // Verify group 4 was soft-deleted via bulkSoftDelete with userId
        verify(feeTypeGroupDao).bulkSoftDelete(anyList(), eq(1));
    }

    @Test
    public void testSyncFeeTypeGroups_NoGroupsToDelete() {
        // Arrange
        List<Integer> feeTypeIds = Arrays.asList(1, 2);

        FeeTypeGroup activeGroup1 = new FeeTypeGroup();
        activeGroup1.setFeeTypeGroupId(1);
        activeGroup1.setFeeTypeId(1);
        activeGroup1.setDeleted(0);

        FeeTypeGroup activeGroup2 = new FeeTypeGroup();
        activeGroup2.setFeeTypeGroupId(2);
        activeGroup2.setFeeTypeId(2);
        activeGroup2.setDeleted(0);

        when(feeTypeGroupDao.findExistingFeeTypeIds(anyList())).thenReturn(feeTypeIds);
        when(feeTypeGroupDao.findByFeeTypeIds(anyList())).thenReturn(Arrays.asList(activeGroup1, activeGroup2));
        when(feeTypeGroupDao.findAllActive()).thenReturn(Arrays.asList(activeGroup1, activeGroup2));
        when(feeTypeGroupMapper.toDto(activeGroup1)).thenReturn(feeTypeGroupDto1);
        when(feeTypeGroupMapper.toDto(activeGroup2)).thenReturn(feeTypeGroupDto2);

        // Act
        Integer userId = 1;
        SyncFeeTypeGroupsRequest request = new SyncFeeTypeGroupsRequest(feeTypeIds, userId);
        List<FeeTypeGroupDto> result = feeTypeGroupService.syncFeeTypeGroups(request);

        // Assert
        assertThat(result).isNotNull();
        assertThat(result).hasSize(2);

        // Verify no groups were deleted (all groups in request are already active)
        verify(feeTypeGroupDao, never()).saveOrUpdateFeeTypeGroup(any(FeeTypeGroup.class));
        verify(feeTypeGroupDao, never()).bulkSoftDelete(anyList(), anyInt());
    }
}

