package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.ChangeOfDayAssignmentDto;
import com.capspay.model.rules.ChangeOfDayAssignment;

public interface ChangeOfDayAssignmentDao {

	List<ChangeOfDayAssignmentDto> getChangeOfDayAssignmentList(Long contractId);

	ChangeOfDayAssignment saveOrUpdateChangeOfDayAssignment(ChangeOfDayAssignment  changeOfDayAssignment);
}
