package com.capspay.service.setup;

import java.util.List;
import java.util.Map;

import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;
import com.capspay.dto.setup.ContractUnionScheduleOccupationDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;

public interface ContractUnionScheduleOccupationService {

	List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(final Integer contractUnionScheduleId) throws Exception;

	List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationList(final Integer contractUnionScheduleId, final int isActive)	throws Exception;

	ContractUnionScheduleOccupationDto saveOrUpdateContractUnionScheduleOccupation(ContractUnionScheduleOccupationDto contractUnionScheduleOccupationDto) throws Exception;

	List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationListByColumns(String occupationCode, String occupationType)	throws Exception;
	
	List<TimecardOccupationComboDto> getOccupationComboListForTimecard(Integer clientId, Integer projectId, String unionId, Integer locationId, String contractType, Integer isHRCSchedules) throws Exception;

	String deleteContractUnionScheduleOccupation(List<ContractUnionScheduleOccupationDto> contractUnionScheduleOccupationDto) throws Exception;

	List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationListByScheduleId(Integer contractUnionScheduleId, String occupationCode) throws Exception;

	List<Map<String,Object>> getOccupationListByParams(Integer eorId, Integer projectId, String searchString) throws Exception;

	List<Map<String,Object>> getOccupationListByClientParentId(Integer eorId, Integer clientParentId, Integer clientId, Integer projectId, String searchString) throws Exception;


	List<Map<String,Object>> getContractUnionScheduleOccupationListByPrams(String occCode, String occDesc, Integer projectId,String locationCode,String zipCode,Integer eorEmployeeId) throws Exception;

	List<Map<String,Object>> getContractUnionScheduleByScheduleOccupationId(Integer scheduleOccupationId) throws Exception;

	List<Map<String,Object>> getContractUnionScheduleByScheduleOccupationDescription(Integer scheduleId, String occDesc) throws Exception;
}
