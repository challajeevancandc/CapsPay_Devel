package com.capspay.service.rules.impl;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.OTRuleAssignmentDao;
import com.capspay.dto.rules.OTRuleAssignmentDto;
import com.capspay.model.rules.OtRuleAssignment;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.OTRuleAssignmentService;
import com.capspay.utils.ApplicationConstants;

/**
 * @author apuppala
 *
 */
@Service(value = "otRuleAssignmentService")
@Transactional
public class OTRuleAssignmentServiceImpl extends ConcurrencyControllServiceUtility implements OTRuleAssignmentService {
	
	private static final Logger logger = LoggerFactory.getLogger(OTRuleAssignmentServiceImpl.class);
	
	@Autowired
	OTRuleAssignmentDao otRuleAssignmentDao;
	
	SimpleDateFormat simpleDateFormat = new SimpleDateFormat("yyyy-M-dd");

	@Override
	public List<OTRuleAssignmentDto> getOTRuleAssignmentList(Integer contractId) throws Exception {
		logger.info("OTRuleAssignmentServiceImpl -> getOTRuleAssignmentList");
		try {
			List<OTRuleAssignmentDto> otRuleAssignmentDtoList = new ArrayList<OTRuleAssignmentDto>(); 
			otRuleAssignmentDtoList = this.otRuleAssignmentDao.getOTRuleAssignmentList(contractId);
			return otRuleAssignmentDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	@Override
	public OTRuleAssignmentDto saveOrUpdateOTRuleAssignment(OTRuleAssignmentDto otRuleAssignmentDto) throws Exception {
		logger.info("OTRuleAssignmentServiceImpl -> saveOrUpdateOTRuleAssignment");
		Date effectiveDate = simpleDateFormat.parse("2008-01-01");
		try {
			OtRuleAssignment otRuleAssignment = new OtRuleAssignment();
			if(otRuleAssignment.getOtRuleAssignmentId() != null && otRuleAssignment.getOtRuleAssignmentId() > 0){
				otRuleAssignment = getEntityById(OtRuleAssignment.class, otRuleAssignmentDto.getOtRuleAssignmentId());
				checkConcurrencyControl(otRuleAssignment.getUpdateCount(),otRuleAssignmentDto.getUpdateCount());
			}
			BeanUtils.copyProperties(otRuleAssignmentDto, otRuleAssignment);
			if(otRuleAssignment.getOtRuleAssignmentId() == null || otRuleAssignment.getOtRuleAssignmentId() <= 0){
				otRuleAssignment.setOtRuleAssignmentId(null);
				otRuleAssignment.setUpdateCount(0);
			}else{
				otRuleAssignment.setUpdateCount(otRuleAssignmentDto.getUpdateCount() + 1);
			}
			if (otRuleAssignment.getContractUnionId() == null || otRuleAssignment.getContractUnionId() == 0) {
				otRuleAssignment.setContractUnionId(null);
			}
			if(otRuleAssignment.getContractUnionScheduleOccupationId() == null || otRuleAssignment.getContractUnionScheduleOccupationId() <= 0 ) {
				otRuleAssignment.setContractUnionScheduleOccupationId(null);
			}
			if(otRuleAssignment.getContractUnionScheduleId() == null || otRuleAssignment.getContractUnionScheduleId() <= 0 ) {
				otRuleAssignment.setContractUnionScheduleId(null);
			}
			if (otRuleAssignment.getBudgetTypeId() == null || otRuleAssignment.getBudgetTypeId() == 0) {
				otRuleAssignment.setBudgetTypeId(null);
			}
			if (otRuleAssignment.getContractTypeId() == null || otRuleAssignment.getContractTypeId() == 0) {
				otRuleAssignment.setContractTypeId(null);
			}
			if (otRuleAssignment.getProjectCategoryId() == null || otRuleAssignment.getProjectCategoryId() == 0) {
				otRuleAssignment.setProjectCategoryId(null);
			}
			if (otRuleAssignment.getProjectSpecialRuleId() == null || otRuleAssignment.getProjectSpecialRuleId() == 0) {
				otRuleAssignment.setProjectSpecialRuleId(null);
			}
			if (otRuleAssignment.getOtRuleId() == null || otRuleAssignment.getOtRuleId() == 0) {
				otRuleAssignment.setOtRuleId(null);
			}
			
			otRuleAssignment.setUpdateDatetime(new Date());
			otRuleAssignment.setEffectiveDate(effectiveDate);
			otRuleAssignment = this.otRuleAssignmentDao.saveOrUpdateOTRuleAssignment(otRuleAssignment);
			BeanUtils.copyProperties(otRuleAssignment, otRuleAssignmentDto);
			return otRuleAssignmentDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setOtRuleAssignmentDao(OTRuleAssignmentDao otRuleAssignmentDao) {
		this.otRuleAssignmentDao = otRuleAssignmentDao;
	}
	public String deleteOTRuleAssignment(List<OTRuleAssignmentDto> otRuleAssignmentDto) {
		logger.info("OTRuleAssignmentServiceImpl -> deleteOTRuleAssignment");
		try {
		this.otRuleAssignmentDao.deleteOTRuleAssignment(otRuleAssignmentDto);
		return ApplicationConstants.RECORDS_DELETED;
		}
		catch(Exception e) {
			throw e;
		}
	}
}
