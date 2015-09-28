package com.capspay.service.projects;

import java.util.List;


public interface ProjectService {
	
	List<Object[]> getAllProjectComboList(final Long clientId, final Long projectId);
	
	List<Object[]> getRecentProjectComboListByClientId(final Long clientId);
	
	List<Object[]> getCurrentProjectDetailByProjectId(final Long projectId);
	
	
}
