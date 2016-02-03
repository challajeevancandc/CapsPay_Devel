package com.capspay.service.timecard.impl;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.HourTimecardDao;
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
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "hourTimecardService")
@Transactional
public class HourTimecardServiceImpl implements HourTimecardService {

	private static final Logger logger = LoggerFactory.getLogger(HourTimecardServiceImpl.class);

	@Autowired
	private HourTimecardDao hourTimecardDao;

	@Override
	public HourTimecardDto getEmployeeDetailsBySSN(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardServiceImpl -> getEmployeeDetailsBySSN");
		try {
			HourTimecardDto hourTimecardDto = new HourTimecardDto();
			BatchDefaultsDto batchDefaultsDto = new BatchDefaultsDto();
			List<HourTimecardDto> employeeDetails = new ArrayList<HourTimecardDto>();
			
			// Reading Employee details that match with SSN
			employeeDetails = this.hourTimecardDao.getEmployeeDetailsBySSN(eorId, clientId, projectId, batchId, ssn, eorEmployeeId, timecardHeaderId);
			Collections.reverse(employeeDetails);
			for (HourTimecardDto hourTimecardDtoObj : employeeDetails) {
				hourTimecardDto.setFirstName(hourTimecardDtoObj.getFirstName());
				hourTimecardDto.setLastName(hourTimecardDtoObj.getLastName());
				hourTimecardDto.setEorEmployeeId(hourTimecardDtoObj.getEorEmployeeId());
				hourTimecardDto.setHomeDivision(hourTimecardDtoObj.getHomeDivision());
				hourTimecardDto.setFullAddress(hourTimecardDtoObj.getFullAddress());
				hourTimecardDto.setCorporationName(hourTimecardDtoObj.getCorporationName());

				if (clientId.equals(hourTimecardDtoObj.getClientId())) {
					hourTimecardDto.setEmployeeId(hourTimecardDtoObj.getEmployeeId());
					hourTimecardDto.setIsCorp(hourTimecardDtoObj.getIsCorp());
				}
				//Check for a valid contract
				if (hourTimecardDtoObj.getContractName() != null) {
					hourTimecardDto.setUnionId(hourTimecardDtoObj.getUnionId());
					hourTimecardDto.setContractUnionId(hourTimecardDtoObj.getContractUnionId());
					hourTimecardDto.setContractId(hourTimecardDtoObj.getContractId());
					hourTimecardDto.setContractName(hourTimecardDtoObj.getContractName());
					hourTimecardDto.setContractUnionScheduleId(hourTimecardDtoObj.getContractUnionScheduleId());
					hourTimecardDto.setOccupationCode(hourTimecardDtoObj.getOccupationCode());
					hourTimecardDto.setOccupationDescription(hourTimecardDtoObj.getOccupationDescription());
					hourTimecardDto.setContractUnionScheduleOccupationId(hourTimecardDtoObj.getContractUnionScheduleOccupationId());
					hourTimecardDto.setContractUnionScheduleOccupationId(hourTimecardDtoObj.getContractUnionScheduleOccupationId());
					hourTimecardDto.setHourlyPayRate(hourTimecardDtoObj.getPayRate());
					hourTimecardDto.setRateUnits(hourTimecardDtoObj.getRateUnits());
				}
				//Same Project - OK to use rate info
				if (projectId.equals(hourTimecardDtoObj.getProjectId())) {
					hourTimecardDto.setProjectEmployeeId(hourTimecardDtoObj.getProjectEmployeeId());
					hourTimecardDto.setPayRate(hourTimecardDtoObj.getPayRate());
					hourTimecardDto.setProjectName(hourTimecardDtoObj.getProjectName());
				}
				
				if (batchId.equals(hourTimecardDtoObj.getBatchId())) {
					hourTimecardDto.setLocationId(hourTimecardDtoObj.getLocationId());
					hourTimecardDto.setWorkStartWeek(hourTimecardDtoObj.getWorkStartWeek());
					hourTimecardDto.setClientProductionJobNumberId(hourTimecardDtoObj.getClientProductionJobNumberId());
					hourTimecardDto.setBatchStatus(hourTimecardDtoObj.getBatchStatus());
				}
			}

			// reading Batch defaults
			batchDefaultsDto = this.hourTimecardDao.getBatchDefaultsByBatchId(batchId);
			hourTimecardDto.setBatchStatus(batchDefaultsDto.getBatchStatus());
			hourTimecardDto.setDueDate(batchDefaultsDto.getDueDate());
			hourTimecardDto.setIsCwftExempt(batchDefaultsDto.getIsCfwtExempt());
			hourTimecardDto.setIsCfwtExemptForBatch(batchDefaultsDto.getIsCfwtExempt());
			hourTimecardDto.setIsSickTimeAccrual(batchDefaultsDto.getIsSickTimeAccrual());
			hourTimecardDto.setIsSickTimeAccrualForProject(batchDefaultsDto.getIsSickTimeAccrual());
			hourTimecardDto.setLocationId(batchDefaultsDto.getLocationId());
			hourTimecardDto.setProjectName(batchDefaultsDto.getProjectName());
			hourTimecardDto.setWorkStartWeek(batchDefaultsDto.getWorkStartDate());

			return hourTimecardDto;

		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public TimecardHeaderDto getHourTimecardFromBatch(Integer batchId,Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek, String type) throws Exception {
		logger.info("HourTimecardServiceImpl -> getHourTimecardFromBatch");
		try {
			HourTimecardDto hourTimecardDto = new HourTimecardDto();
			TimecardHeaderDto timecardHeaderDto = new TimecardHeaderDto();
			hourTimecardDto = this.hourTimecardDao.getHourTimecardFromBatch(batchId, timecardHeaderId, lastName, firstName, ssn, startOfWeek, type);

			if(hourTimecardDto != null) {
				timecardHeaderDto = getTimecardHeaderDetail(hourTimecardDto.getTimecardHeaderId());
				timecardHeaderDto.setMessage(ApplicationConstants.EMPTY_STRING);
			} else {
				timecardHeaderDto.setMessage("No more rows in the batch.");
			}
			return timecardHeaderDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public HourTimecardDto saveOrUpdateHourTimecard(HourTimecardDto hourTimecardDto) throws Exception {
		logger.info("HourTimecardServiceImpl -> saveOrUpdateHourTimecard");
		Integer employeeId = hourTimecardDto.getEmployeeId();
		TimecardHeader timecardHeader = new TimecardHeader();
		TimecardDay timecardDay = new TimecardDay();
		ClientEmployee clientEmployee = new ClientEmployee();
		ProjectEmployeeDto projectEmployeeDto = new ProjectEmployeeDto();
		if (hourTimecardDto.getEmployeeId() == null) {
			// Update or create the ideor_employee in the em_employee regardless of being new or existing.
			BeanUtils.copyProperties(hourTimecardDto, clientEmployee);
			clientEmployee = hourTimecardDao.saveOrUpdateEmployee(clientEmployee);
			employeeId = clientEmployee.getClientEmployeeId();
		}
		if (employeeId == null || employeeId == 0) {
			throw new RuntimeException("EmEmployee failed to be created!");
		}
		hourTimecardDto.setEmployeeId(employeeId);

		// Check if an appropriate project employee already exists
		// EmProjectEmployeeSqlServiceImpl.selectEmProjectEmployeeRowByParam(params);
		
		projectEmployeeDto = hourTimecardDao.getProjectEmployeeDetail(hourTimecardDto.getEmployeeId(), hourTimecardDto.getProjectId(), hourTimecardDto.getContractUnionId(), hourTimecardDto.getContractUnionScheduleId());

		// If EmProjectEmployee exists update the paycard and check if an
		// appropriate EmOccupation exists
		// if not create one.
		ProjectEmployeeOccupationDto occupationDto;
		
		if (projectEmployeeDto != null) {
			hourTimecardDto.setProjectEmployeeId(projectEmployeeDto.getProjectEmployeeId());
			hourTimecardDto.setContractId(projectEmployeeDto.getContractId());
			hourTimecardDto.setContractUnionId(projectEmployeeDto.getContractUnionId());
			hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeDto.getContractUnionScheduleOccupationId());
			hourTimecardDto.setUnionId(projectEmployeeDto.getHireLocationId().toString());
			occupationDto = hourTimecardDao.getOccupationDetail(projectEmployeeDto.getProjectEmployeeId(), projectEmployeeDto.getContractUnionScheduleOccupationId());
			if (occupationDto == null) {
				occupationDto = hourTimecardDao.createNewOccupation(hourTimecardDto.getHourTimecardGrossList().get(0), projectEmployeeDto);
			}
		} else {
			// Create both EmProjectEmployee and EmOccupation
			projectEmployeeDto = new ProjectEmployeeDto();
			projectEmployeeDto.setProjectId(hourTimecardDto.getProjectId());
			projectEmployeeDto.setEmployeeId(hourTimecardDto.getEmployeeId());
			projectEmployeeDto.setContractId(hourTimecardDto.getContractId());
			projectEmployeeDto.setContractUnionId(hourTimecardDto.getContractUnionId());
			projectEmployeeDto.setContractUnionScheduleId(hourTimecardDto.getContractUnionScheduleId());
			projectEmployeeDto.setHireLocationId(hourTimecardDto.getContractUnionId());
			projectEmployeeDto.setWorkersCompensationType(hourTimecardDto.getWcompTypeCode());
			projectEmployeeDto = hourTimecardDao.saveOrUpdateProjectEmployee(projectEmployeeDto);
			if (projectEmployeeDto.getProjectEmployeeId() == null || projectEmployeeDto.getProjectEmployeeId() == 0) {
				throw new RuntimeException("EmProjectEmployee failed to be created!");
			}
			// update paycard will throw NPE if insert failed
			hourTimecardDto.setProjectEmployeeId(projectEmployeeDto.getProjectEmployeeId());

			HourTimecardGrossDto hourTimecardGrossDto = hourTimecardDto.getHourTimecardGrossList().get(0);
			occupationDto = new ProjectEmployeeOccupationDto();
			occupationDto.setProjectEmployeeId(hourTimecardDto.getProjectEmployeeId());
			occupationDto.setContractUnionScheduleOccupationId(hourTimecardDto.getContractUnionScheduleOccupationId());
			occupationDto.setRateUnits(hourTimecardDto.getRateUnits());
			occupationDto.setPayRate(hourTimecardGrossDto.getPayRate());
			occupationDto.setHourlyPayRate(hourTimecardGrossDto.getHourlyPayRate());
			occupationDto.setEffectiveDate(hourTimecardDto.getWorkStartWeek());
			occupationDto = hourTimecardDao.saveOrUpdateOccupation(occupationDto);
			// Results need to be checked for null unlike EmProjectEmployee
			// which
			// will throw a NPE when the
			if (occupationDto.getContractUnionScheduleOccupationId() != null || occupationDto.getContractUnionScheduleOccupationId() == 0) {
				throw new RuntimeException("Failed to create EmOccupationRow!");
			}
		}

		hourTimecardDto.setContractUnionScheduleOccupationId(occupationDto.getContractUnionScheduleOccupationId());
		hourTimecardDto.setPayRate(occupationDto.getPayRate());
		hourTimecardDto.setRateUnits(occupationDto.getRateUnits());
		hourTimecardDto.setHourlyPayRate(occupationDto.getHourlyPayRate());
		// Update the TcTimecardHeader
		TimecardHeaderDto timecardHeaderDto = new TimecardHeaderDto();
		TimecardGross timecardGross = new TimecardGross();
		
		if (hourTimecardDto.getTimecardHeaderId() == null) {
			// Create the TcTimecardHeader
			timecardHeaderDto.setTimecardTypeId(5); // 5-HRC
			timecardHeaderDto.setLocationId(hourTimecardDto.getLocationId());
			timecardHeaderDto.setProjectLocationId(hourTimecardDto.getProjectLocationId());
			timecardHeaderDto.setWorkStartWeek(hourTimecardDto.getWorkStartWeek());
			timecardHeaderDto.setContractId(hourTimecardDto.getContractId());
			timecardHeaderDto.setUnionLocalId(hourTimecardDto.getContractUnionId());
			timecardHeaderDto.setOccupationId(hourTimecardDto.getContractUnionScheduleOccupationId());
			timecardHeaderDto.setPayRate(hourTimecardDto.getPayRate());
			timecardHeaderDto.setRateUnit(hourTimecardDto.getRateUnits());
			timecardHeaderDto.setClientProductionJobNumberId(hourTimecardDto.getClientProductionJobNumberId());
			timecardHeaderDto.setCreatedBy(hourTimecardDto.getUpdateUser());
			timecardHeaderDto.setUpdatedBy(hourTimecardDto.getUpdateUser());
			
			BeanUtils.copyProperties(timecardHeaderDto, timecardHeader);
			timecardHeader = hourTimecardDao.saveOrUpdateTimecardHeader(timecardHeader);
			BeanUtils.copyProperties(timecardHeader, timecardHeaderDto);
			// Check for success
			if (timecardHeaderDto == null || timecardHeaderDto.getTimecardHeaderId() == 0) {
				throw new RuntimeException("TcTimecardHeader failed to be created!");
			}
			// update paycard will throw NPE if insert failed
			hourTimecardDto.setTimecardHeaderId(timecardHeaderDto.getTimecardHeaderId());
			// Update the tctimecardGross rows
			for (HourTimecardGrossDto row : hourTimecardDto.getHourTimecardGrossList())
				row.setTimecardHeaderId(timecardHeaderDto.getTimecardHeaderId());

		} else {
			timecardHeaderDto = hourTimecardDao.getTimecardHeaderDetail(hourTimecardDto.getTimecardHeaderId());
			timecardHeaderDto.setUpdatedOn(new Date());
			timecardHeaderDto.setUpdatedBy(hourTimecardDto.getUpdateUser());
			timecardHeaderDto.setUpdateCount(hourTimecardDto.getUpdateCount());
			timecardHeaderDto.setLocationId(hourTimecardDto.getLocationId());
			timecardHeaderDto.setProjectLocationId(hourTimecardDto.getProjectLocationId());
			
			BeanUtils.copyProperties(timecardHeaderDto, timecardHeader);
			timecardHeader = hourTimecardDao.saveOrUpdateTimecardHeader(timecardHeader);
			BeanUtils.copyProperties(timecardHeader, timecardHeaderDto);
		}

		// add timecard day information
		for (HourTimecardGrossDto row : hourTimecardDto.getHourTimecardGrossList()) {
			BeanUtils.copyProperties(row, timecardDay);
			hourTimecardDao.saveOrUpdateTimecardDay(timecardDay);
			BeanUtils.copyProperties(row, timecardGross);
			hourTimecardDao.saveOrUpdateTimecardGross(timecardGross);
		}

		if (hourTimecardDto != null) {
			// CODE FOR FRINGE CALCULATION
			/*
			 * boolean rcf = recalcFringes(paycard.getIdBatch(),
			 * tchRow.getIdTimecardHeader(),
			 * paycard.getUpdateUser().intValue(),calcEmployeeFringes
			 * ,calcAccruals); //Ticket #2004 if(!rcf)
			 * dto.setStatus(BWDto.Status.FRINGE_ERROR);
			 */
			// Calculate Deductions
			// calculateGTNDeductions(paycard);

			// Ggl. #471 When saving an hourcard, set deleted=1 on timecard-day
			// rows if g_holiday = 0
			// and there are no associated pay-card-gross rows
			// hourTimecardDao.cleanupTcTimecardDayRowsForHourCardTCH(hourTimecardDto.getTimecardHeaderId(),
			// hourTimecardDto.getUpdateUser());

			// Ggl. #471 When saving an hourcard, set g_pension_hours = 0 for
			// existing and new tc_timecard_day
			// hourTimecardDao.zeroOutTcTimecardDayPensionHoursForTCH(paycard.getIdTimecardHeader(),
			// paycard.getUpdateUser());
			List<HourTimecardGrossDto> hourTimecardGross = hourTimecardDao.getHourTimecardGrossList(hourTimecardDto.getTimecardHeaderId());
			hourTimecardDto.setHourTimecardGrossList(hourTimecardGross);
		}
		return hourTimecardDto;
	}

	@Override
	public TimecardHeaderDto getTimecardHeaderDetail(Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardServiceImpl -> getTimecardHeaderDetail");
		try {
			TimecardHeaderDto timecardHeaderDto = new TimecardHeaderDto();
			timecardHeaderDto = this.hourTimecardDao.getTimecardHeaderDetail(timecardHeaderId);
			timecardHeaderDto.setHourTimecardGrossList(hourTimecardDao.getHourTimecardGrossList(timecardHeaderId));
			return timecardHeaderDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<HourTimecardGrossDto> getHourTimecardGrossList(Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardServiceImpl -> getHourTimecardGrossList");
		try {
			return this.hourTimecardDao.getHourTimecardGrossList(timecardHeaderId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setHourTimecardDao(HourTimecardDao hourTimecardDao) {
		this.hourTimecardDao = hourTimecardDao;
	}

}
