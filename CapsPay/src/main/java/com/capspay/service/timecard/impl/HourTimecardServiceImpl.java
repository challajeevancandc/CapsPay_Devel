package com.capspay.service.timecard.impl;

import java.math.BigDecimal;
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
import com.capspay.dto.timecard.TimecardDayDto;
import com.capspay.dto.timecard.TimecardGrossDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.projects.ProjectEmployeeOccupation;
import com.capspay.model.timecard.TimecardDay;
import com.capspay.model.timecard.TimecardGross;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.service.timecard.HourTimecardService;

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
					hourTimecardDto.setClientEmployeeId(hourTimecardDtoObj.getClientEmployeeId());
					hourTimecardDto.setIsCorp(hourTimecardDtoObj.getIsCorp());
				}
				// Check for a valid contract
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
				// Same Project - OK to use rate info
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

	/*@Override
	public TimecardHeaderDto getHourTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek, String type) throws Exception {
		logger.info("HourTimecardServiceImpl -> getHourTimecardFromBatch");
		try {
			HourTimecardDto hourTimecardDto = new HourTimecardDto();
			TimecardHeaderDto timecardHeaderDto = new TimecardHeaderDto();
			hourTimecardDto = this.hourTimecardDao.getHourTimecardFromBatch(batchId, timecardHeaderId, lastName, firstName, ssn, startOfWeek, type);

			if (hourTimecardDto != null) {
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
	}*/

	@Override
	public HourTimecardDto saveOrUpdateHourTimecard(HourTimecardDto hourTimecardDto) throws Exception {
		logger.info("HourTimecardServiceImpl -> saveOrUpdateHourTimecard");
		
		HourTimecardDto hourTimecardParamDto = new HourTimecardDto();
		TimecardHeader timecardHeader = new TimecardHeader();
		TimecardHeaderDto timecardHeaderDto = new TimecardHeaderDto();
		TimecardDayDto timecardDayDto = new TimecardDayDto();
		TimecardDay timecardDay = new TimecardDay();
		TimecardGrossDto timecardGrossDto = new TimecardGrossDto();
		TimecardGross timecardGross = new TimecardGross();
		hourTimecardDto.setUpdateDatetime(new Date());
		Integer clientEmployeeId = hourTimecardDto.getClientEmployeeId();
		ClientEmployee clientEmployee = new ClientEmployee();
		ProjectEmployeeDto projectEmployeeDto = new ProjectEmployeeDto();
		ProjectEmployeeOccupationDto projectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
		ProjectEmployee projectEmployee = new ProjectEmployee();
		ProjectEmployeeOccupation projectEmployeeOccupation = new ProjectEmployeeOccupation();
		HourTimecardGrossDto hourTimecardGrossDto = new HourTimecardGrossDto();
		Long timecardDayId = 0L;
		BigDecimal decimalValue = new BigDecimal(0);
		
		try {
			if (hourTimecardDto.getHourTimecardGrossList() != null && hourTimecardDto.getHourTimecardGrossList().size() > 0) {
				hourTimecardGrossDto = hourTimecardDto.getHourTimecardGrossList().get(0);
				hourTimecardDto.setDeleted(hourTimecardGrossDto.getDeleted());
				hourTimecardDto.setUpdateCount(hourTimecardGrossDto.getUpdateCount());
				
				// Insert Or Update ClientEmployee - Assign clientEmployeeId
				if (hourTimecardDto.getClientEmployeeId() == null) {
					BeanUtils.copyProperties(hourTimecardDto, clientEmployee);
					clientEmployee = hourTimecardDao.saveOrUpdateClientEmployee(clientEmployee);
					clientEmployeeId = clientEmployee.getClientEmployeeId();
				}
				if (clientEmployeeId == null/* || clientEmployeeId == 0*/) {
					throw new RuntimeException("EmEmployee failed to be created!");
				}

				hourTimecardDto.setClientEmployeeId(clientEmployeeId);
				projectEmployeeDto = hourTimecardDao.getProjectEmployeeDetail(hourTimecardDto.getClientEmployeeId(), hourTimecardDto.getProjectId(), hourTimecardDto.getContractUnionId(), hourTimecardDto.getContractUnionScheduleId());

				// Assigning Project Employee Id
				if (projectEmployeeDto != null) {
					hourTimecardDto.setProjectEmployeeId(projectEmployeeDto.getProjectEmployeeId());
					hourTimecardDto.setContractId(projectEmployeeDto.getContractId());
					hourTimecardDto.setContractUnionId(projectEmployeeDto.getContractUnionId());
					hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeDto.getContractUnionScheduleOccupationId());
					hourTimecardDto.setUnionId(projectEmployeeDto.getHireLocationId().toString());
					// read Occupation details
					projectEmployeeOccupationDto = hourTimecardDao.getOccupationDetail(projectEmployeeDto.getProjectEmployeeId(), projectEmployeeDto.getContractUnionScheduleOccupationId());
					if (projectEmployeeOccupationDto == null) {
						projectEmployeeOccupationDto = hourTimecardDao.createNewOccupation(hourTimecardDto.getHourTimecardGrossList().get(0), projectEmployeeDto);
					}
				} else {
					// Create both EmProjectEmployee and EmOccupation
					BeanUtils.copyProperties(hourTimecardDto, projectEmployee);
					projectEmployee.setProjectId(hourTimecardDto.getProjectId());
					projectEmployee.setClientEmployeeId(hourTimecardDto.getClientEmployeeId());
					projectEmployee.setContractId(hourTimecardDto.getContractId());
					projectEmployee.setContractUnionId(hourTimecardDto.getContractUnionId());
					projectEmployee.setContractUnionScheduleId(hourTimecardDto.getContractUnionScheduleId());
					projectEmployee.setHireLocationId(105);// hourTimecardDto.getContractUnionId());
					projectEmployee.setWorkersCompensationType(hourTimecardDto.getWcompTypeCode());
					// BeanUtils.copyProperties(projectEmployeeDto, projectEmployee);
					if (projectEmployee.getClientEmployeeId() == null || projectEmployee.getClientEmployeeId() == 0 ) {
						projectEmployee.setClientEmployeeId(null);
					}
					if (projectEmployee.getContractUnionScheduleId() == null || projectEmployee.getContractUnionScheduleId() == 0 ) {
						projectEmployee.setContractUnionScheduleId(null);
					}
					if (projectEmployee.getContractUnionId() == null || projectEmployee.getContractUnionId() == 0 ) {
						projectEmployee.setContractUnionId(null);
					}
					projectEmployee = hourTimecardDao.saveOrUpdateProjectEmployee(projectEmployee);

					if (projectEmployee.getProjectEmployeeId() == null || projectEmployee.getProjectEmployeeId() == 0) {
						throw new RuntimeException("EmProjectEmployee failed to be created!");
					}

					// Save Project Employee Occupation
					hourTimecardDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());
					projectEmployeeOccupationDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());
//					projectEmployeeOccupationDto.setContractUnionScheduleOccupationId(hourTimecardDto.getContractUnionScheduleOccupationId());
					projectEmployeeOccupationDto.setRateUnits(hourTimecardDto.getRateUnits());
					projectEmployeeOccupationDto.setEffectiveDate(hourTimecardDto.getWorkStartWeek());
					
					BeanUtils.copyProperties(projectEmployeeOccupationDto, projectEmployeeOccupation);
					projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);

					if (projectEmployeeOccupation.getProjectEmployeeOccupationId() == null || projectEmployeeOccupation.getProjectEmployeeOccupationId() == 0) {
						throw new RuntimeException("Failed to create EmOccupationRow!");
					}
					BeanUtils.copyProperties(projectEmployeeOccupation, projectEmployeeOccupationDto);
				}

				if (projectEmployeeOccupation != null) {
					hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
					// hourTimecardDto.setPayRate(projectEmployeeOccupation.getPayRate());
					// hourTimecardDto.setRateUnits(projectEmployeeOccupation.getRateUnits());
					// hourTimecardDto.setHourlyPayRate(projectEmployeeOccupation.getHourlyPayRate());
				}

				// Save new or Update existing TcTimecardHeader
				BeanUtils.copyProperties(hourTimecardDto, timecardHeaderDto);
				if (timecardHeaderDto.getTimecardHeaderId() == null || timecardHeaderDto.getTimecardHeaderId() < 1) {
					timecardHeaderDto.setTimecardHeaderId(null);
//					timecardHeaderDto.setUpdateCount(0);
//					timecardHeaderDto.setDeleted(0);// hard code in UI and remove this line
					timecardHeaderDto.setTimecardTypeId(5); // 5-HRC
					timecardHeaderDto.setProjectEmployeeOccupationId(hourTimecardDto.getContractUnionScheduleOccupationId());
					timecardHeaderDto.setStartOfWeek(hourTimecardDto.getWorkStartWeek());
					timecardHeaderDto.setUnionLocalId(hourTimecardDto.getContractUnionId());
					timecardHeaderDto.setRateUnit(hourTimecardDto.getRateUnits());
					timecardHeaderDto.setCreatedBy(hourTimecardDto.getUpdateUser());
				} else {
					timecardHeaderDto.setUpdateCount(hourTimecardDto.getUpdateCount() + 1);
				}
				// Setting defaults as these are for CREW TC
				timecardHeaderDto.setPayRate(hourTimecardGrossDto.getPayRate());
				timecardHeaderDto.setGuaranteeDays(0);
				timecardHeaderDto.setGuaranteeHours(decimalValue);
				timecardHeaderDto.setIsPayPremiumOT(0);
				timecardHeaderDto.setHourlyOTRate(decimalValue);
				timecardHeaderDto.setPriorPeriodWorkDays(0);
				timecardHeaderDto.setIsOverrideConsecDays(0);
				timecardHeaderDto.setMinCallHours(decimalValue);
				timecardHeaderDto.setIsPayoutHoliday(0);
				timecardHeaderDto.setIsPayoutOtOnly(0);
				timecardHeaderDto.setIsPayoutVacation(0);
				timecardHeaderDto.setIsPayoutStOnly(0);
				timecardHeaderDto.setTotalOtherPay(decimalValue);
				timecardHeaderDto.setVoucherNumber(hourTimecardGrossDto.getVoucherNumber());
				timecardHeaderDto.setTotalGross(hourTimecardGrossDto.getPayAmount());
				timecardHeaderDto.setIsNoPension(0);
				timecardHeaderDto.setResidentGeoCode(hourTimecardGrossDto.getGeoCode());
				timecardHeaderDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());

				BeanUtils.copyProperties(timecardHeaderDto, timecardHeader);
				timecardHeader = hourTimecardDao.saveOrUpdateTimecardHeader(timecardHeader);
				if (timecardHeader == null || timecardHeader.getTimecardHeaderId() < 1) {
					throw new RuntimeException("TcTimecardHeader failed to be created!");
				}
				BeanUtils.copyProperties(timecardHeader, timecardHeaderDto);
				BeanUtils.copyProperties(timecardHeader, hourTimecardDto);

				if (timecardHeader != null) {
					for (int i = 0; i < hourTimecardDto.getHourTimecardGrossList().size(); i++) {
						//Check Existing time card day record with same start date/ contractId/ occupation Id/ projectLocationId/ unionId/ schedule/ Occupation
						timecardDayId = hourTimecardDao.getTimecardDayId(timecardHeader.getTimecardHeaderId(), hourTimecardGrossDto.getWorkStartDate(), hourTimecardGrossDto.getContractId(),
										hourTimecardGrossDto.getContractUnionScheduleOccupationId(), hourTimecardGrossDto.getProjectLocationId(), hourTimecardGrossDto.getContractUnionId(), hourTimecardGrossDto.getContractUnionScheduleId());
					
						// Save/update Time Card day details
						BeanUtils.copyProperties(hourTimecardDto, timecardDayDto);
						timecardDayDto.setTimecardDayId(timecardDayId);
						if (timecardDayDto.getTimecardDayId() == null || timecardDayDto.getTimecardDayId() < 1) {
							timecardDayDto.setTimecardDayId(null);
							timecardDayDto.setUpdateCount(0);
						} else {
							timecardDayDto.setUpdateCount(timecardDayDto.getUpdateCount() + 1);
						}
						BeanUtils.copyProperties(timecardDayDto, timecardDay);
						
						timecardDay.setTimecardHeaderId(timecardHeader.getTimecardHeaderId());
						timecardDay.setContractId(timecardHeader.getContractId());
						timecardDay.setGridDate(hourTimecardGrossDto.getWorkStartDate());
						timecardDay.setOccupationId(hourTimecardGrossDto.getContractUnionScheduleOccupationId()); // change
						timecardDay.setScheduleOccupationId(hourTimecardDto.getContractUnionScheduleOccupationId()); // change
						timecardDay.setPayRate(hourTimecardGrossDto.getCalculateRate());
						timecardDay.setHourlyOTRate(hourTimecardGrossDto.getHourlyOTRate());
						timecardDay.setGuaranteeHours(decimalValue);
						timecardDay.setIsWaiveMp1(0);
						timecardDay.setIsWaiveMp2(0);
						timecardDay.setIsApplyGracePeriod1(0);
						timecardDay.setIsApplyGracePeriod2(0);
						timecardDay.setIsApplyWrapPeriod(0);
						timecardDay.setIsWork(0);
						timecardDay.setIsOnProd(0); // check
						timecardDay.setIsIdle(0);
						timecardDay.setIsHoliday(0);
						timecardDay.setIsTravel(0);
						timecardDay.setTravelFromLeave(decimalValue);
						timecardDay.setSagMakeUpWardFromIn(decimalValue);
						timecardDay.setSagMakeUpWardFromOut(decimalValue);
						timecardDay.setTimeIn(decimalValue);
						timecardDay.setIsNdb(0);
						timecardDay.setNdbTimeIn(decimalValue);
						timecardDay.setNdbTimeOut(decimalValue);
						timecardDay.setMeal1TimeIn(decimalValue);
						timecardDay.setMeal1TimeOut(decimalValue);
						timecardDay.setIsWalkingMeal1(0);
						timecardDay.setIsWalkingMeal2(0);
						timecardDay.setMeal2TimeIn(decimalValue);
						timecardDay.setMeal2TimeOut(decimalValue);
						timecardDay.setTimeOut(decimalValue);
						timecardDay.setSagMakeUpWardToIn(decimalValue);
						timecardDay.setSagMakeUpWardToOut(decimalValue);
						timecardDay.setTravelFromLeave(decimalValue);
						timecardDay.setTravelFromArrive(decimalValue);
						timecardDay.setSagWardrobe(decimalValue);
						timecardDay.setSagStuntAdjustment(decimalValue);
						timecardDay.setSagSmokePay(decimalValue);
						timecardDay.setSagWetPay(decimalValue);
						timecardDay.setSagNudePay(decimalValue);
						timecardDay.setTravelToArrive(decimalValue);

						// Change null to zero
						
						timecardDay.setUnionId(hourTimecardGrossDto.getUnionId());
						timecardDay.setWorkStartDate(hourTimecardGrossDto.getWorkStartDate());
						timecardDay.setWorkEndDate(hourTimecardGrossDto.getWorkEndDate());
						timecardDay = hourTimecardDao.saveOrUpdateTimecardDay(timecardDay);
						
						// Save/update Time Card Gross details
						if (timecardDay != null && timecardGrossDto != null) {
							BeanUtils.copyProperties(hourTimecardDto.getHourTimecardGrossList().get(i), timecardGrossDto);
							if (timecardGrossDto.getTimecardGrossId() == null || timecardGrossDto.getTimecardGrossId() < 1) {
								timecardGrossDto.setTimecardGrossId(null);
								timecardGrossDto.setUpdateCount(0);
							} else {
								timecardGrossDto.setUpdateCount(timecardGrossDto.getUpdateCount() + 1);
							}
							timecardGrossDto.setTimecardHeaderId(timecardHeader.getTimecardHeaderId());
							timecardGrossDto.setTimecardDayId(timecardDay.getTimecardDayId());
							timecardGrossDto.setBenefitHourlyScaleRate(new BigDecimal(0));
							timecardGrossDto.setHourlyScaleRate(new BigDecimal(0));
							timecardGrossDto.setSortOrder(0);
							BeanUtils.copyProperties(timecardGrossDto, timecardGross);
							this.hourTimecardDao.saveOrUpdateTimecardGross(timecardGross);
//							BeanUtils.copyProperties(timecardGross, timecardGrossDto);
						}
					}
				}
			}
			return hourTimecardParamDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public TimecardHeaderDto getTimecardHeaderDetail(Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardServiceImpl -> getTimecardHeaderDetail");
		try {
			TimecardHeaderDto timecardHeaderDto = new TimecardHeaderDto();
			timecardHeaderDto = this.hourTimecardDao.getTimecardHeaderDetail(timecardHeaderId);
			List<HourTimecardGrossDto> grossList = new ArrayList<HourTimecardGrossDto>();
			grossList = hourTimecardDao.getHourTimecardGrossList(timecardHeaderId);
			if (grossList != null) {
				timecardHeaderDto.setHourTimecardGrossList(grossList);
			}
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
