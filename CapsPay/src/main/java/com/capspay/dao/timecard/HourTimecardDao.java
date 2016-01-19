package com.capspay.dao.timecard;

import java.util.List;

import com.capspay.dto.projects.BatchDefaultsDto;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.HourTimecardGrossDto;
import com.capspay.dto.timecard.TimecardHeaderDto;

public interface HourTimecardDao {
	
	public List<HourTimecardDto> getEmployeeDetailsBySSN(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId);
	
	public BatchDefaultsDto getBatchDefaultsByBatchId(Long batchId);
	
	public HourTimecardDto fetchHourTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek,String type);
	
	public Integer getEmployeeInfoByEmployeeId(Integer employeeId);
	
	public Integer addUpdateEmployee(Integer clientId, Integer eorEmployeeId, String lastName, String firstName, String ssn, String updateUser, String wcompTypeCode);
	
	public ProjectEmployeeDto getProjectEmployeeDetail(Integer employeeId, Integer projectId, Integer contractUnionId, Integer contractUnionScheduleId);
	
	public ProjectEmployeeOccupationDto getOccupationDetail(Integer projectEmployeeId, Integer contractUnionScheduleOccupationId);
	
	public ProjectEmployeeOccupationDto createNewOccupation(HourTimecardGrossDto hourTimecardGrossDto, ProjectEmployeeDto projectEmployeeDto);
	
	public ProjectEmployeeDto addUpdateProjectEmployee(ProjectEmployeeDto projectEmployeeDto);
	
	public ProjectEmployeeOccupationDto addUpdateOccupation(ProjectEmployeeOccupationDto occupationDto);
	
	public TimecardHeaderDto addUpdateTimecardHeader(TimecardHeaderDto timecardHeaderDto);
	
	public TimecardHeaderDto getTimecardHeaderDetail(Long timecardHeaderId);
	
	public void addUpdateTimecardDay(HourTimecardGrossDto hourTimecardGross);
	
	public void addUpdateTimecardGross(HourTimecardGrossDto hourTimecardGross);
	
	public List<HourTimecardGrossDto> getHourTimecardGrossList(Long timecardHeaderId);
}
 