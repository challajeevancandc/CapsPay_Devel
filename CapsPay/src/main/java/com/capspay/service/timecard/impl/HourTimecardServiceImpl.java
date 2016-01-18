package com.capspay.service.timecard.impl;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dto.projects.BatchDefaultsDto;
import com.capspay.dto.timecard.HourTimecardDto;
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
			
			//Reading Employee details that match with SSN
			employeeDetails = this.hourTimecardDao.getEmployeeDetailsBySSN(eorId, clientId, projectId, batchId, ssn, eorEmployeeId, timecardHeaderId);
			Collections.reverse(employeeDetails);
			
			for (HourTimecardDto hourTimecardDtoObj : employeeDetails) {
//			for (Iterator<HourTimecardDto> itr = employeeDetails.iterator(); itr.hasNext();) {
//				HourTimecardDto hourTimecardDtoObj = new  HourTimecardDto();
				hourTimecardDto.setFirstName(hourTimecardDtoObj.getFirstName());
				hourTimecardDto.setLastName(hourTimecardDtoObj.getLastName());
				hourTimecardDto.setEorEmployeeId(hourTimecardDtoObj.getEorEmployeeId());
				hourTimecardDto.setHomeDivision(hourTimecardDtoObj.getHomeDivision());
				hourTimecardDto.setFullAddress(hourTimecardDtoObj.getFullAddress());
				hourTimecardDto.setCorporationName(hourTimecardDtoObj.getCorporationName());
				
				if (clientId == hourTimecardDtoObj.getClientId()) {
					hourTimecardDto.setEmployeeId(hourTimecardDtoObj.getEmployeeId());
					hourTimecardDto.setIsCorp(hourTimecardDtoObj.getIsCorp());
				}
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
					hourTimecardDto.setHourlyPayRate(hourTimecardDtoObj.getHourlyPayRate());
					hourTimecardDto.setRateUnits(hourTimecardDtoObj.getRateUnits());
				}
				
				if (projectId == hourTimecardDtoObj.getProjectId()) {
					hourTimecardDto.setProjectEmployeeId(hourTimecardDtoObj.getProjectEmployeeId());
					hourTimecardDto.setPayRate(hourTimecardDtoObj.getPayRate());
					hourTimecardDto.setProjectName(hourTimecardDtoObj.getProjectName());
				}
				
				if (batchId == hourTimecardDtoObj.getBatchId()) {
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
			hourTimecardDto.setIsSickTimeAccrual(batchDefaultsDto.getIsSickTimeAccrual());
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
	public HourTimecardDto fetchHourTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek,String type) throws Exception {
		logger.info("HourTimecardServiceImpl -> fetchHourTimecardFromBatch");
		try {
			HourTimecardDto hourTimecardDto = new HourTimecardDto();
			hourTimecardDto = this.hourTimecardDao.fetchHourTimecardFromBatch(batchId, timecardHeaderId, lastName, firstName, ssn, startOfWeek, type);
			
			if(hourTimecardDto.getHourTimecardGrossList().size() > 0) {
				/*if (hourTimecardDto != null) {
					
				}*/
				hourTimecardDto.setMessage("");
			} else {
				hourTimecardDto.setMessage("No more rows in the batch.");
			}
			return hourTimecardDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e; 
		}
	}

	public void setHourTimecardDao(HourTimecardDao hourTimecardDao) {
		this.hourTimecardDao = hourTimecardDao;
	}


}
