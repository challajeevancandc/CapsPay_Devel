package com.capspay.service.projects;

import java.util.List;

import com.capspay.dto.projects.ProjectAccruedDto;

public interface ProjectAccruedService {

	public List<ProjectAccruedDto> getProjectProjectAccruedList(Integer projectId, String startOfWeekFrom, String startOfWeekTo, Integer fringeTypeId, String showPendingBatches, String filter, String sortParam, String sortDirection, Integer pageOffset, Integer pageLimit) throws Exception;
	public Integer payOutBatch(Integer batchId, Integer userId, Integer projectId, String fromDate, String toDate, Integer fringeTypeId) throws Exception;
}
