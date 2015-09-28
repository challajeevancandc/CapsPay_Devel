package com.capspay.service.projects;

import java.util.List;


public interface ProjectService {
	
	List<Object[]> getAllProjectList(final Long clientId, final Long projectId);
	
	List<Object[]> getRecentProjectListByClientId(final Long clientId);
}
