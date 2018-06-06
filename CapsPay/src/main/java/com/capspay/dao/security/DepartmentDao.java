package com.capspay.dao.security;

import java.util.List;

import com.capspay.dto.combo.SupervisorComboDto;
import com.capspay.dto.combo.TitleComboDto;
import com.capspay.dto.combo.UserNameComboDto;
import com.capspay.dto.security.DepartmentDto;
import com.capspay.model.security.Department;

/**
 * @author svangara
 *
 */
public interface DepartmentDao {

	List<DepartmentDto> getDepartmentList();
	
	Department saveOrUpdateDepartment(Department department);

	List<UserNameComboDto> getUserNameList();
	
	List<SupervisorComboDto> getSupervisorList(Integer securityUserId);
	
	List<TitleComboDto> getTitleList();
	
	Integer checkSecurityUserInUse(Integer securityUserId);
}
