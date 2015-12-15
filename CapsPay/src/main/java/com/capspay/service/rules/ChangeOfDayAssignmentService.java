package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.ChangeOfDayAssignmentDto;

public interface ChangeOfDayAssignmentService {

	List<ChangeOfDayAssignmentDto> getChangeOfDayAssignmentList(Integer contractId) throws Exception;

	ChangeOfDayAssignmentDto saveOrUpdateChangeOfDayAssignment(ChangeOfDayAssignmentDto changeOfDayAssignmentDto) throws Exception;
}
