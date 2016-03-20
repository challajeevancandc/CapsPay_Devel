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
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.HourTimecardGrossDto;
import com.capspay.dto.timecard.ProjectEmployeeForTimecardDto;
import com.capspay.dto.timecard.TimecardDayDto;
import com.capspay.dto.timecard.TimecardGrossDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.projects.ProjectEmployeeOccupation;
import com.capspay.model.timecard.TimecardDay;
import com.capspay.model.timecard.TimecardGross;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.utils.ApplicationConstants;
//import com.capspay.utils.DateUtil;

@Service(value = "hourTimecardService")
@Transactional
public class HourTimecardServiceImpl extends ConcurrencyControllServiceUtility implements HourTimecardService {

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
					hourTimecardDto.setUnionLocalId(hourTimecardDtoObj.getUnionLocalId());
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

	@Override
	public HourTimecardDto saveOrUpdateHourTimecard(HourTimecardDto hourTimecardDto) throws Exception {
		logger.info("HourTimecardServiceImpl -> saveOrUpdateHourTimecard");
		
//		HourTimecardDto hourTimecardParamDto = new HourTimecardDto();
		TimecardHeader timecardHeader = new TimecardHeader();
		TimecardHeaderDto timecardHeaderDto = new TimecardHeaderDto();
		TimecardDayDto timecardDayDto = new TimecardDayDto();
		TimecardGrossDto timecardGrossDto = new TimecardGrossDto();
		TimecardGross timecardGross = new TimecardGross();
		hourTimecardDto.setUpdateDatetime(new Date());
		ClientEmployee clientEmployee = new ClientEmployee();
		ProjectEmployeeOccupationDto projectEmployeeOccupationDto = new ProjectEmployeeOccupationDto();
		ProjectEmployee projectEmployee = new ProjectEmployee();
		ProjectEmployeeOccupation projectEmployeeOccupation = new ProjectEmployeeOccupation();
		HourTimecardGrossDto hourTimecardGrossDto = new HourTimecardGrossDto();
		BigDecimal decimalValue = new BigDecimal(0);
		Integer contractId = hourTimecardDto.getContractId();
		ProjectEmployeeForTimecardDto projectEmployeeForTimecardDto = new ProjectEmployeeForTimecardDto();
		
		//Integer existingProjectEmployeeId = null; 
		
		try {
			
			if (hourTimecardDto.getHourTimecardGrossList() != null && hourTimecardDto.getHourTimecardGrossList().size() > 0) {
				
				hourTimecardGrossDto = hourTimecardDto.getHourTimecardGrossList().get(0);
				hourTimecardGrossDto.setBatchId(hourTimecardDto.getBatchId());
				hourTimecardGrossDto.setBatchType(hourTimecardDto.getBatchType());
				
				if (hourTimecardGrossDto.getDeleted() != 1) {
					BeanUtils.copyProperties(hourTimecardGrossDto, hourTimecardDto);
				}
				
				// Insert Or Update ClientEmployee - Assign clientEmployeeId
				if ((hourTimecardDto.getClientEmployeeId() == null || hourTimecardDto.getClientEmployeeId() < 1)) {
					BeanUtils.copyProperties(hourTimecardDto, clientEmployee);
					clientEmployee = hourTimecardDao.saveOrUpdateClientEmployee(clientEmployee);
					hourTimecardDto.setClientEmployeeId(clientEmployee.getClientEmployeeId());
				}
				
				projectEmployeeForTimecardDto = hourTimecardDao.getExistingProjectEmployee(hourTimecardDto.getClientEmployeeId(), hourTimecardDto.getContractId(), hourTimecardDto.getContractUnionId(), hourTimecardDto.getContractUnionScheduleId());
				if (projectEmployeeForTimecardDto == null) {
					// Create EmProjectEmployee 
					projectEmployee.setIsActive(1);
					hourTimecardDto.setProjectEmployeeId(null);
					BeanUtils.copyProperties(hourTimecardDto, projectEmployee);
					projectEmployee = hourTimecardDao.saveOrUpdateProjectEmployee(projectEmployee);
					hourTimecardDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());
					
					// Create EmOccupation
					BeanUtils.copyProperties(hourTimecardDto, projectEmployeeOccupation);
					projectEmployeeOccupation.setOccupationId(null);
					projectEmployeeOccupation.setRateUnits(hourTimecardDto.getRateUnit());
					projectEmployeeOccupation.setPayRate(hourTimecardDto.getPayRate());
					projectEmployeeOccupation.setHourlyPayRate(hourTimecardDto.getHourlyPayRate());
					projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
					hourTimecardDto.setOccupationId(projectEmployeeOccupation.getOccupationId());
					hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
				} else {
					if (projectEmployeeForTimecardDto.getProjectEmployeeId() != null) {
						hourTimecardDto.setProjectEmployeeId(projectEmployeeForTimecardDto.getProjectEmployeeId());
						projectEmployeeOccupationDto = hourTimecardDao.getOccupationDetail(projectEmployeeForTimecardDto.getProjectEmployeeId(), hourTimecardDto.getHourTimecardGrossList().get(0).getContractUnionScheduleOccupationId());
						
						if (projectEmployeeOccupationDto != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() != null && projectEmployeeOccupationDto.getContractUnionScheduleOccupationId() > 0) {
							hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupationDto.getContractUnionScheduleOccupationId());
						} else {
							// Create EmOccupation
							BeanUtils.copyProperties(hourTimecardDto, projectEmployeeOccupation);
							projectEmployeeOccupation.setOccupationId(null);
							projectEmployeeOccupation.setRateUnits(hourTimecardDto.getRateUnit());
							projectEmployeeOccupation.setPayRate(hourTimecardDto.getPayRate());
							projectEmployeeOccupation.setHourlyPayRate(hourTimecardDto.getHourlyPayRate());
							projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
							hourTimecardDto.setOccupationId(projectEmployeeOccupation.getOccupationId());
							hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
						}
					}
				}
				
				
				/*// Assigning Project Employee Id
				if (hourTimecardDto.getProjectEmployeeId() != null && hourTimecardDto.getProjectEmployeeId() != 0) {
					
					projectEmployeeDto = hourTimecardDao.getProjectEmployeeDetail(hourTimecardDto.getProjectEmployeeId());
					BeanUtils.copyProperties(projectEmployeeDto, hourTimecardDto);
					// read Occupation details
					projectEmployeeOccupationDto = hourTimecardDao.getOccupationDetail(projectEmployeeDto.getProjectEmployeeId(), hourTimecardDto.getHourTimecardGrossList().get(0).getContractUnionScheduleOccupationId());
					if (projectEmployeeOccupationDto == null) {
						BeanUtils.copyProperties(hourTimecardDto.getHourTimecardGrossList().get(0), projectEmployeeOccupation);
						projectEmployeeOccupation.setProjectEmployeeId(projectEmployeeDto.getProjectEmployeeId());
						projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
					} else {
						hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
					}
				} else {
					// Create both EmProjectEmployee and EmOccupation
					BeanUtils.copyProperties(hourTimecardDto, projectEmployee); // check hire location Id here
					projectEmployee = hourTimecardDao.saveOrUpdateProjectEmployee(projectEmployee);
					
					// Save Project Employee Occupation
					hourTimecardDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());
					//BeanUtils.copyProperties(hourTimecardDto, projectEmployeeOccupation);
					projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);

					BeanUtils.copyProperties(projectEmployeeOccupation, projectEmployeeOccupationDto);
				}*/

				// Save new or Update existing TcTimecardHeader
				BeanUtils.copyProperties(hourTimecardDto, timecardHeaderDto);
				/*if (timecardHeaderDto.getTimecardHeaderId() != null && timecardHeaderDto.getTimecardHeaderId() > 0) {
					timecardHeader = getEntityById(TimecardHeader.class, timecardHeaderDto.getTimecardHeaderId());
					checkConcurrencyControl(timecardHeader.getUpdateCount(), timecardHeaderDto.getUpdateCount());
				}*/
				if (timecardHeaderDto.getTimecardHeaderId() == null || timecardHeaderDto.getTimecardHeaderId() < 1) {
					timecardHeaderDto.setTimecardHeaderId(null);
					timecardHeaderDto.setCreatedBy(hourTimecardDto.getUpdateUser());
				} else {
					timecardHeaderDto.setUpdateCount(hourTimecardDto.getUpdateCount() + 1);
				}
				
				//timecardHeaderDto.setUnionLocalId(hourTimecardDto.getContractUnionId());//
				timecardHeaderDto.setRateUnit(hourTimecardDto.getRateUnits());
				timecardHeaderDto.setPayRate(hourTimecardGrossDto.getPayRate());
				timecardHeaderDto.setStartOfWeek(hourTimecardDto.getWorkStartWeek());
				timecardHeaderDto.setTimecardTypeId(5); // 5-HRC
				timecardHeaderDto.setVoucherNumber(hourTimecardGrossDto.getVoucherNumber() == null || hourTimecardGrossDto.getVoucherNumber() == ApplicationConstants.EMPTY_STRING  ? null : hourTimecardGrossDto.getVoucherNumber());
				timecardHeaderDto.setClientProductionJobNumberId(hourTimecardGrossDto.getClientProductionJobNumberId());
				timecardHeaderDto.setResidentGeoCode(hourTimecardGrossDto.getGeoCode());
//				timecardHeaderDto.setOccupationId(hourTimecardDto.getHourTimecardGrossList().get(0).getContractUnionScheduleOccupationId());
				timecardHeaderDto.setUnionLocalId(hourTimecardDto.getHourTimecardGrossList().get(0).getUnionLocalId());
				timecardHeaderDto.setProjectLocationId(hourTimecardDto.getHourTimecardGrossList().get(0).getProjectLocationId());
				timecardHeaderDto.setContractId(contractId);
				timecardHeaderDto.setLocationId(hourTimecardDto.getHourTimecardGrossList().get(0).getLocationId());
				
				// Setting defaults - as these are required for CREW TC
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
				//timecardHeaderDto.setIsNoPension(0);
				timecardHeaderDto.setWorkPeriodA(0);
				timecardHeaderDto.setWorkPeriodBW(0);
				timecardHeaderDto.setWorkPeriodD(0);
				timecardHeaderDto.setWorkPeriodM(0);
				timecardHeaderDto.setWorkPeriodQ(0);
				timecardHeaderDto.setWorkPeriodSA(0);
				timecardHeaderDto.setWorkPeriodSM(0);
				timecardHeaderDto.setWorkPeriodW(0);
				timecardHeaderDto.setHourlyPayRate(decimalValue);
				timecardHeaderDto.setOtPremiumBasedOn(decimalValue);
				timecardHeaderDto.setTotalExpenses(decimalValue);
				timecardHeaderDto.setIsDeductionCalculated(0);
				timecardHeaderDto.setIsFringesCalculated(0);
				timecardHeaderDto.setCalcError(0);
				timecardHeaderDto.setRateUnit("H");
				timecardHeaderDto.setPayFrequency("W");
				timecardHeaderDto.setIsAllowPartialWorkWeek(0);
				timecardHeaderDto.setIsNewCommercial(0);
				timecardHeaderDto.setIsSickTimeAccrual(hourTimecardDto.getHourTimecardGrossList().get(0).getIsSickTimeAccrual());
				timecardHeaderDto.setIsCfwtExempt(hourTimecardDto.getHourTimecardGrossList().get(0).getIsCwftExempt());
				timecardHeaderDto.setIsFlagged(0);
				BeanUtils.copyProperties(timecardHeaderDto, timecardHeader);
				timecardHeader = hourTimecardDao.saveOrUpdateTimecardHeader(timecardHeader);
				BeanUtils.copyProperties(timecardHeader, timecardHeaderDto);
				BeanUtils.copyProperties(timecardHeader, hourTimecardDto);

				if (timecardHeader != null) {
					
					for (int i = 0; i < hourTimecardDto.getHourTimecardGrossList().size(); i++) {
						
						TimecardDayDto existingRecord = new TimecardDayDto();
						HourTimecardGrossDto hourTimecardGross = new HourTimecardGrossDto();
						
						hourTimecardGross = hourTimecardDto.getHourTimecardGrossList().get(i);
						
						// Check Existing time card day record with same work start date
						existingRecord = hourTimecardDao.getExistingTimecardDetails(timecardHeader.getTimecardHeaderId(), hourTimecardGrossDto.getWorkStartDate()/*, hourTimecardGrossDto.getContractId(),
										hourTimecardGrossDto.getContractUnionScheduleOccupationId(), hourTimecardGrossDto.getProjectLocationId(), hourTimecardGrossDto.getUnionLocalId(), 
										hourTimecardGrossDto.getContractUnionScheduleId()*/);
						
						
						if (existingRecord != null) {
							BeanUtils.copyProperties(existingRecord, timecardDayDto);
						} else {
							BeanUtils.copyProperties(hourTimecardDto, timecardDayDto);
						}
						
						// Save/update Time Card day details
						if (timecardDayDto.getTimecardDayId() == null || timecardDayDto.getTimecardDayId() < 1) {
							timecardDayDto.setTimecardDayId(null);
							timecardDayDto.setUpdateCount(0);
						} else {
							timecardDayDto.setUpdateCount(timecardDayDto.getUpdateCount() + 1);
						}
						
						TimecardDay timecardDay = new TimecardDay();
						
						BeanUtils.copyProperties(timecardDayDto, timecardDay);
						timecardDay.setTimecardHeaderId(timecardHeader.getTimecardHeaderId());
//						timecardDay.setContractId(hourTimecardGross.getContractId());
						timecardDay.setGridDate(hourTimecardGrossDto.getWorkStartDate());
						timecardDay.setOccupationId(timecardHeader.getOccupationId()); 
						timecardDay.setContractUnionScheduleOccupationId(hourTimecardDto.getContractUnionScheduleOccupationId());
						timecardDay.setPayRate(hourTimecardGrossDto.getCalculateRate());
						timecardDay.setHourlyOTRate(hourTimecardGrossDto.getHourlyOTRate());
						timecardDay.setWorkStatus(hourTimecardGrossDto.getWorkStatus());
						timecardDay.setWorkZone(hourTimecardGrossDto.getWorkZone());
						timecardDay.setIsHoliday(hourTimecardGross.getIsHoliday());
						timecardDay.setContractUnionScheduleOccupationId(hourTimecardGross.getContractUnionScheduleOccupationId());
						timecardDay.setSickOrVacationHours(hourTimecardGross.getSickTimeHours()); 
						timecardDay.setProjectLocationId(hourTimecardGross.getProjectLocationId());
						timecardDay.setUpdateDatetime(timecardHeader.getUpdateDatetime());
						timecardDay.setUpdateUser(timecardHeader.getUpdateUser());
//						timecardDay.setUnionId(hourTimecardGrossDto.getUnionId());
						
						// Additional Fields
						timecardDay.setIsProduction(hourTimecardGross.getIsProduction());
						timecardDay.setWorkStatus(hourTimecardGross.getWorkStatus());
						timecardDay.setIsProduction(hourTimecardGross.getIsProduction());
						timecardDay.setClientProductionJobNumberId(hourTimecardGross.getClientProductionJobNumberId());
						timecardDay.setGridDayNumber(hourTimecardGrossDto.getDay());
						timecardDay.setGridDayOfWeek(1);
						
						// Setting defaults - as these are required for CREW TC
						timecardDay.setGuaranteeHours(decimalValue);
						timecardDay.setIsApplyGracePeriod1(0);
						timecardDay.setIsApplyGracePeriod2(0);
						timecardDay.setIsApplyWrapPeriod(0);
						timecardDay.setIsWork(0);
						timecardDay.setIsIdle(0);
						timecardDay.setIsTravel(0);
						timecardDay.setTravelToLeave(decimalValue);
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
						timecardDay.setUnPaidTravelHoursTo(decimalValue);
						timecardDay.setUnPaidTravelHoursFrom(decimalValue);
						timecardDay.setTimeSetDismissal(decimalValue);
						timecardDay.setIsWet(0);
						timecardDay.setIsSmoke(0);
						timecardDay.setIsDust(0);
						timecardDay.setIsSnow(0);
						timecardDay.setIsWig(0);
						timecardDay.setIsAdditionalSpot(0);
						timecardDay.setIsPhotoDouble(0);
						timecardDay.setIsIntegration(0);
						timecardDay.setIsForeignUse(0);
						timecardDay.setBump(decimalValue);
						timecardDay.setAllowance(decimalValue);
						timecardDay.setIsHalfDay(0);
						
						//timecardDay.setDeleted(hourTimecardGross.getDeleted());
						timecardDay = hourTimecardDao.saveOrUpdateTimecardDay(timecardDay);
						timecardDayDto.setTimecardDayId(timecardDay.getTimecardDayId());
						
						// Save/update Time card Gross details
						if (timecardGrossDto != null) {
							BeanUtils.copyProperties(hourTimecardGross, timecardGrossDto);
							
							// Check Existing Project Employee with same contractId and unionId and scheduleId
							
							if (hourTimecardDto.getContractId().equals(hourTimecardGross.getContractId()) &&  hourTimecardDto.getContractUnionId().equals(hourTimecardGross.getContractUnionId()) && 
									hourTimecardDto.getContractUnionScheduleId().equals(hourTimecardGross.getContractUnionScheduleId())) {
								
								timecardGrossDto.setProjectEmployeeId(timecardHeader.getProjectEmployeeId());
//								timecardGrossDto.setContractId(hourTimecardDto.getContractId());
//								timecardGrossDto.setContractUnionId(hourTimecardGross.getContractUnionId());
							} else {
								projectEmployeeForTimecardDto = hourTimecardDao.getExistingProjectEmployee(hourTimecardDto.getClientEmployeeId(), 
										hourTimecardGross.getContractId(), hourTimecardGross.getContractUnionId(), hourTimecardGross.getContractUnionScheduleId());
								
								if (projectEmployeeForTimecardDto == null) {
									ProjectEmployee detailPrjEmployee = new ProjectEmployee();
									BeanUtils.copyProperties(hourTimecardGross, detailPrjEmployee);
									detailPrjEmployee.setProjectEmployeeId(null);
									detailPrjEmployee.setClientEmployeeId(hourTimecardDto.getClientEmployeeId());
									detailPrjEmployee.setHireLocationId(hourTimecardDto.getHireLocationId());
									detailPrjEmployee.setIsActive(1);
									detailPrjEmployee.setUpdateUser(hourTimecardDto.getUpdateUser());
									detailPrjEmployee.setUpdateDatetime(new Date());
									detailPrjEmployee.setUpdateCount(0);
									detailPrjEmployee.setProjectId(hourTimecardDto.getProjectId());
									detailPrjEmployee = hourTimecardDao.saveOrUpdateProjectEmployee(detailPrjEmployee);
									BeanUtils.copyProperties(detailPrjEmployee, timecardGrossDto);
//									// Create EmOccupation
//									BeanUtils.copyProperties(hourTimecardDto, projectEmployeeOccupation);
//									projectEmployeeOccupation.setOccupationId(null);
//									projectEmployeeOccupation.setRateUnits(hourTimecardDto.getRateUnit());
//									projectEmployeeOccupation.setPayRate(hourTimecardDto.getPayRate());
//									projectEmployeeOccupation.setHourlyPayRate(hourTimecardDto.getHourlyPayRate());
//									projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
//									hourTimecardDto.setOccupationId(projectEmployeeOccupation.getOccupationId());
//									hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
								} else {
									BeanUtils.copyProperties(projectEmployeeForTimecardDto, timecardGrossDto);
								}
							}
							
							/*if (projectEmployeeForTimecardDto == null) {
								BeanUtils.copyProperties(hourTimecardGross, projectEmployee);
								projectEmployee.setClientEmployeeId(hourTimecardDto.getClientEmployeeId());
								projectEmployee.setHireLocationId(hourTimecardDto.getHireLocationId());
								projectEmployee.setIsActive(1);
								projectEmployee.setUpdateUser(hourTimecardDto.getUpdateUser());
								projectEmployee.setUpdateDatetime(new Date());
								projectEmployee.setUpdateCount(0);
								projectEmployee.setProjectId(hourTimecardDto.getProjectId());
								projectEmployee = hourTimecardDao.saveOrUpdateProjectEmployee(projectEmployee);
								BeanUtils.copyProperties(projectEmployee, timecardGrossDto);
//								// Create EmOccupation
//								BeanUtils.copyProperties(hourTimecardDto, projectEmployeeOccupation);
//								projectEmployeeOccupation.setOccupationId(null);
//								projectEmployeeOccupation.setRateUnits(hourTimecardDto.getRateUnit());
//								projectEmployeeOccupation.setPayRate(hourTimecardDto.getPayRate());
//								projectEmployeeOccupation.setHourlyPayRate(hourTimecardDto.getHourlyPayRate());
//								projectEmployeeOccupation = hourTimecardDao.saveOrUpdateProjectEmployeeOccupation(projectEmployeeOccupation);
//								hourTimecardDto.setOccupationId(projectEmployeeOccupation.getOccupationId());
//								hourTimecardDto.setContractUnionScheduleOccupationId(projectEmployeeOccupation.getContractUnionScheduleOccupationId());
							}  else {
								BeanUtils.copyProperties(projectEmployeeForTimecardDto, timecardGrossDto);
							}*/
//							projectEmployeeForTimecardDto.setProjectEmployeeId(projectEmployee.getProjectEmployeeId());
//							projectEmployeeForTimecardDto.setContractId(contractId);

							if (timecardGrossDto.getTimecardGrossId() == null || timecardGrossDto.getTimecardGrossId() < 1) {
								timecardGrossDto.setTimecardGrossId(null);
								timecardGrossDto.setUpdateCount(0);
							} else {
								timecardGrossDto.setUpdateCount(timecardGrossDto.getUpdateCount() + 1);
							}
							
							timecardGrossDto.setTimecardHeaderId(timecardHeader.getTimecardHeaderId());
							timecardGrossDto.setTimecardDayId(timecardDayDto.getTimecardDayId());
							timecardGrossDto.setCalcPayRate(hourTimecardGross.getPayRate());
							timecardGrossDto.setHours(hourTimecardGross.getPayUnits());
							timecardGrossDto.setWorkState(hourTimecardGross.getWorkState());
							timecardGrossDto.setGross(hourTimecardGross.getPayAmount());
							timecardGrossDto.setUpdateDatetime(timecardHeader.getUpdateDatetime());
							timecardGrossDto.setUpdateUser(timecardHeader.getUpdateUser());
							timecardGrossDto.setIsOtherPay(hourTimecardGross.getIsSession());
							timecardGrossDto.setTk1Value(timecardGrossDto.getTk1Value() == null || timecardGrossDto.getTk1Value() == ApplicationConstants.EMPTY_STRING ? null : timecardGrossDto.getTk1Value());
							timecardGrossDto.setTk2Value(timecardGrossDto.getTk2Value() == null || timecardGrossDto.getTk2Value() == ApplicationConstants.EMPTY_STRING ? null : timecardGrossDto.getTk2Value());
							timecardGrossDto.setTk3Value(timecardGrossDto.getTk3Value() == null || timecardGrossDto.getTk3Value() == ApplicationConstants.EMPTY_STRING ? null : timecardGrossDto.getTk3Value());
							timecardGrossDto.setTk4Value(timecardGrossDto.getTk4Value() == null || timecardGrossDto.getTk4Value() == ApplicationConstants.EMPTY_STRING ? null : timecardGrossDto.getTk4Value());
							timecardGrossDto.setTk5Value(timecardGrossDto.getTk5Value() == null || timecardGrossDto.getTk5Value() == ApplicationConstants.EMPTY_STRING ? null : timecardGrossDto.getTk5Value());
							timecardGrossDto.setTk6Value(timecardGrossDto.getTk6Value() == null || timecardGrossDto.getTk6Value() == ApplicationConstants.EMPTY_STRING ? null : timecardGrossDto.getTk6Value());
							timecardGrossDto.setTk7Value(timecardGrossDto.getTk7Value() == null || timecardGrossDto.getTk7Value() == ApplicationConstants.EMPTY_STRING ? null : timecardGrossDto.getTk7Value());
							timecardGrossDto.setTk8Value(timecardGrossDto.getTk8Value() == null || timecardGrossDto.getTk8Value() == ApplicationConstants.EMPTY_STRING ? null : timecardGrossDto.getTk8Value());
							timecardGrossDto.setTk9Value(timecardGrossDto.getTk9Value() == null || timecardGrossDto.getTk9Value() == ApplicationConstants.EMPTY_STRING ? null : timecardGrossDto.getTk9Value());
							timecardGrossDto.setTk10Value(timecardGrossDto.getTk10Value() == null || timecardGrossDto.getTk10Value() == ApplicationConstants.EMPTY_STRING ? null : timecardGrossDto.getTk10Value());
							
							// Setting defaults - as these are required for CREW TC
							timecardGrossDto.setBenefitHourlyScaleRate(new BigDecimal(0)); // change
							timecardGrossDto.setHourlyScaleRate(new BigDecimal(0)); // change
							timecardGrossDto.setMp1Units(0);
							timecardGrossDto.setMp2Units(0);
							timecardGrossDto.setIsForce(0);
							timecardGrossDto.setMultiplier(hourTimecardGross.getMultiplier());
							timecardGrossDto.setIsFringeable(hourTimecardGross.getIsFringeable());
							timecardGrossDto.setIsFromCalculation(0);
							timecardGrossDto.setIsProduction(hourTimecardGross.getIsProduction());
							timecardGrossDto.setDayNumber(hourTimecardGross.getDay());
							
							BeanUtils.copyProperties(timecardGrossDto, timecardGross);
							this.hourTimecardDao.saveOrUpdateTimecardGross(timecardGross);
						}
					}
				}
				timecardHeaderDto = this.getHourTimecardHeaderDetail(timecardHeader.getTimecardHeaderId());
				if (timecardHeaderDto != null) {
					BeanUtils.copyProperties(timecardHeaderDto, hourTimecardDto);
				}
				//BeanUtils.copyProperties(timecardHeaderDto, hourTimecardDto);
			}
			return hourTimecardDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public TimecardHeaderDto getHourTimecardHeaderDetail(Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardServiceImpl -> getHourTimecardHeaderDetail");
		try {
			TimecardHeaderDto timecardHeaderDto = new TimecardHeaderDto();
			timecardHeaderDto = this.hourTimecardDao.getTimecardHeaderDetail(timecardHeaderId);
			List<HourTimecardGrossDto> grossList = new ArrayList<HourTimecardGrossDto>();
			grossList = hourTimecardDao.getHourTimecardHeaderDetail(timecardHeaderId);
			
			if (timecardHeaderDto != null && grossList != null) {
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
			return this.hourTimecardDao.getHourTimecardHeaderDetail(timecardHeaderId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setHourTimecardDao(HourTimecardDao hourTimecardDao) {
		this.hourTimecardDao = hourTimecardDao;
	}

}
