package com.capspay.dao.timecard;

import java.util.List;

import com.capspay.dto.projects.BatchDefaultsDto;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.HourTimecardGrossDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.timecard.TimecardDay;
import com.capspay.model.timecard.TimecardGross;
import com.capspay.model.timecard.TimecardHeader;

public interface HourTimecardDao {
	
	public List<HourTimecardDto> getEmployeeDetailsBySSN(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId);
	
	public BatchDefaultsDto getBatchDefaultsByBatchId(Long batchId);
	
	public HourTimecardDto fetchHourTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek,String type);
	
	public ProjectEmployeeDto getProjectEmployeeDetail(Integer employeeId, Integer projectId, Integer contractUnionId, Integer contractUnionScheduleId);
	
	public ProjectEmployeeOccupationDto getOccupationDetail(Integer projectEmployeeId, Integer contractUnionScheduleOccupationId);
	
	public ProjectEmployeeOccupationDto createNewOccupation(HourTimecardGrossDto hourTimecardGrossDto, ProjectEmployeeDto projectEmployeeDto);
	
	public ProjectEmployeeDto saveOrUpdateProjectEmployee(ProjectEmployeeDto projectEmployeeDto);
	
	public ProjectEmployeeOccupationDto saveOrUpdateOccupation(ProjectEmployeeOccupationDto occupationDto);
	
	public TimecardHeader saveOrUpdateTimecardHeader(TimecardHeader timecardHeader);
	
	public TimecardHeaderDto getTimecardHeaderDetail(Long timecardHeaderId);
	
	public TimecardDay saveOrUpdateTimecardDay(TimecardDay timecardDay);
	
	public void saveOrUpdateTimecardGross(TimecardGross timecardGross);
	
	public List<HourTimecardGrossDto> getHourTimecardGrossList(Long timecardHeaderId);

	ClientEmployee saveOrUpdateEmployee(ClientEmployee clientEmployee);
}
 