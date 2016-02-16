package com.capspay.dao.projects;

import java.util.List;

import com.capspay.dto.projects.ProjectAccruedDto;

public interface ProjectAccruedDao {
	public List<ProjectAccruedDto> getProjectProjectAccruedList(Integer projectId, String startOfWeekFrom, String startOfWeekTo, Integer fringeTypeId, String showPendingBatches, String filter, String sortParam, String sortDirection, Integer pageOffset, Integer pageLimit);
	public Integer payOutBatch(Integer batchId, Integer userId, Integer projectId, String fromDate, String toDate, Integer fringeTypeId);
}
