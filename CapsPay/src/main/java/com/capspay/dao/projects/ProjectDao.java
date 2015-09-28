package com.capspay.dao.projects;

import java.util.List;

public interface ProjectDao {
 
	List<Object[]> getAllProjectList(final Long clientId, final Long projectId);
	
	List<Object[]> getRecentProjectListByClientId(final Long clientId);
}
