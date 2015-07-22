package com.capspay.dao.system;

import java.util.List;

/**
 * DB layer to access the all system WorkStatus list
 * 
 * @author svangara
 * 
 */
public interface WorkStatusDao {

	List<Object[]> getWorkStatusComboListByDistinctStatus(String filterParam);
}
