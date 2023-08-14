package com.capspay.service.projects.impl;

import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import com.capspay.dao.projects.ProjectBatchFeeDao;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.projects.ProjectBatchFeeDto;
import com.capspay.model.projects.ProjectBatchFee;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.projects.ProjectBatchFeeService;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;

@Transactional
@Service(value = "projectBatchFeeService")
public class ProjectBatchFeeServiceImpl extends ConcurrencyControllServiceUtility implements ProjectBatchFeeService {

	private static final Logger logger = LoggerFactory.getLogger(ProjectBatchFeeServiceImpl.class);

	@Autowired
	private ProjectBatchFeeDao projectBatchFeeDao;

	@Override
	public List<ProjectBatchFeeDto> getProjectBatchFeeList(final Integer projectId) throws Exception {
		logger.info("ProjectBatchFeeServiceImpl -> getProjectBatchFeeList");
		try {
			return this.projectBatchFeeDao.getProjectBatchFeeList(projectId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ProjectBatchFeeDto saveOrUpdateProjectBatchFee(ProjectBatchFeeDto projectBatchFeeDto) throws Exception {
		logger.info("ProjectBatchFeeServiceImpl -> saveOrUpdateProjectBatchFee");
		try {
			ProjectBatchFee projectBatchFee = new ProjectBatchFee();
			// Concurrency Control
			if (projectBatchFeeDto.getProjectBatchFeeId() != null && projectBatchFeeDto.getProjectBatchFeeId() > 0) {
				projectBatchFee = getEntityById(ProjectBatchFee.class, projectBatchFeeDto.getProjectBatchFeeId());
				checkConcurrencyControl(projectBatchFee.getUpdateCount(), projectBatchFeeDto.getUpdateCount());
			}
			// Save/Update/Delete
			BeanUtils.copyProperties(projectBatchFeeDto, projectBatchFee);
			if (projectBatchFeeDto.getProjectBatchFeeId() == null || projectBatchFeeDto.getProjectBatchFeeId() < 1) {
				projectBatchFee.setProjectBatchFeeId(null);
				projectBatchFee.setUpdateCount(0);
				projectBatchFee.setCreateDatetime(new Date());
			} else {
				projectBatchFee.setUpdateCount(projectBatchFeeDto.getUpdateCount() + 1);
			}
			if (projectBatchFeeDto.getUnionLocalId() == null || projectBatchFeeDto.getUnionLocalId() == 0) {
				projectBatchFee.setUnionLocalId(null);
			}
			if (projectBatchFeeDto.getContractId() == null || projectBatchFeeDto.getContractId() == 0) {
				projectBatchFee.setContractId(null);
			}
			
			if(CommonUtil.nullCheck(projectBatchFee.getExpiryDate()).isEmpty()) {
				projectBatchFee.setExpiryDate(null);
			}
			ProjectBatchFeeDto projectBatchFee1Dto = projectBatchFeeDao.getProjBatchExistingEffectiveDate(projectBatchFee.getFeeTypeId(), projectBatchFee.getEffectiveDate());
			
			if(projectBatchFee1Dto!=null && (!CommonUtil.nullCheck(projectBatchFee1Dto.getEffectiveDate()).isEmpty())&& (CommonUtil.nullCheck(projectBatchFee1Dto.getExpiryDate()).isEmpty())) {
				Date date1=new SimpleDateFormat("yyyy-MM-dd").parse(projectBatchFee.getEffectiveDate());
				Calendar calendar = Calendar.getInstance();
				calendar.setTime(date1);
				calendar.add(Calendar.DATE, -1);
				Date expDate = calendar.getTime();
				SimpleDateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
				String expiryDate = formatter.format(expDate);
				projectBatchFeeDao.updateExistingExpDate(projectBatchFee.getFeeTypeId(), projectBatchFee1Dto.getEffectiveDate(), expiryDate);
			}
			
			projectBatchFee.setUpdateDatetime(new Date());
			projectBatchFee = this.projectBatchFeeDao.saveOrUpdateProjectBatchFee(projectBatchFee);
			BeanUtils.copyProperties(projectBatchFee, projectBatchFeeDto);
			return projectBatchFeeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public ProjectBatchFeeDto getProjBatchDetails(final Integer feeTypeId, String effectiveDate) throws Exception {
		logger.info("ProjectBatchFeeServiceImpl -> getProjBatchDetails");
		try {
			Date dbEffectiveDate = null;
			if (!StringUtils.isEmpty(effectiveDate)) {
				dbEffectiveDate = DateUtil.parseDate(effectiveDate);
			} else {
				dbEffectiveDate = new Date();
			}
			return projectBatchFeeDao.getProjBatchDetails(feeTypeId, dbEffectiveDate);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	} 
	
	
	@Override
	public List<RulesEffectiveDateComboDto> getProjectBatchEffectiveDateList(final Integer feeTypeId) throws Exception {
		try {
			logger.info("ProjectBatchFeeServiceImpl -> getProjectBatchEffectiveDateList");
			return projectBatchFeeDao.getProjBatchEffectiveDateList(feeTypeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}	

}
