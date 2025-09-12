package com.capspay.dao.setup;

import java.util.List;
import java.util.Map;

import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;
import com.capspay.dto.setup.ContractUnionScheduleOccupationDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;
import com.capspay.model.setup.ContractUnionScheduleOccupation;

public interface ContractUnionScheduleOccupationDao {

	List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(Integer contractUnionScheduleId);

	List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationList(final Integer contractUnionScheduleId, final int isActive);

	ContractUnionScheduleOccupation saveOrUpdateContractUnionScheduleOccupation(ContractUnionScheduleOccupation contractUnionScheduleOccupation);

	Long checkScheduleOccupationInUseInPayCard(final Integer contractUnionScheduleOccupationId);

	Long checkScheduleOccupationInUseOnDay(final Integer contractUnionScheduleOccupationId);

	List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationListByColumns(String occupationCode, String occupationType);
	
	List<TimecardOccupationComboDto> getOccupationComboListForTimecard(Integer clientId, Integer projectId, String unionId, Integer locationId, String contractType, Integer isHRCSchedules);

	void deleteContractUnionScheduleOccupation(List<ContractUnionScheduleOccupationDto> contractUnionScheduleOccupationDto) throws Exception;

	List<TimecardOccupationComboDto> getJobTitlesByParams(Integer clientId, Integer projectId, String unionId, Integer locationId, String contractType, Integer isHRCSchedules);

	List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationListByScheduleId(Integer contractUnionScheduleId, String occupationCode) throws Exception;

	List<Map<String,Object>> getOccupationListByParams(Integer eorId, Integer projectId, String searchString) throws Exception;

	List<Map<String,Object>> getOccupationListByClientParentId(Integer eorId, Integer clientParentId, Integer clientId, Integer projectId, String searchString) throws Exception;

	List<Map<String,Object>> getContractUnionScheduleOccupationListByPrams(String occCode, String occDesc, Integer projectId,String locationCode,String zipCode,Integer eorEmployeeId) throws Exception;

	List<Map<String,Object>> getContractUnionScheduleByScheduleOccupationId(Integer scheduleOccupationId) throws Exception;

	List<Map<String,Object>> getContractUnionScheduleByScheduleOccupationDescription(Integer scheduleId, String occDesc) throws Exception;
}
