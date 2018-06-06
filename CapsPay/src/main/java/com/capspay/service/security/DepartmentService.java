package com.capspay.service.security;

import java.util.List;

import com.capspay.dto.combo.SupervisorComboDto;
import com.capspay.dto.combo.TitleComboDto;
import com.capspay.dto.combo.UserNameComboDto;
import com.capspay.dto.security.DepartmentDto;

public interface DepartmentService {
	
	List<DepartmentDto> getDepartmentList() throws Exception;
	
	DepartmentDto saveOrUpdateDepartment(DepartmentDto departmentDto) throws Exception;

	List<UserNameComboDto> getUserNameList() throws Exception;
	
	List<SupervisorComboDto> getSupervisorList(Integer securityUserId) throws Exception;
	
	List<TitleComboDto> getTitleList() throws Exception;
}
