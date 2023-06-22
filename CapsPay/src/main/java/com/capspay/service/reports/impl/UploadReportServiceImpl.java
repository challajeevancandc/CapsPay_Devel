package com.capspay.service.reports.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.reports.UploadReportDao;
import com.capspay.dto.combo.ReportsComboDto;
import com.capspay.dto.reports.ReportGroupDetailDto;
import com.capspay.dto.reports.UploadReportDto;
import com.capspay.model.reports.ReportGroupDetail;
import com.capspay.model.reports.UploadReport;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.reports.UploadReportService;

@Service(value = "uploadReportService")
@Transactional
public class UploadReportServiceImpl extends ConcurrencyControllServiceUtility implements UploadReportService {
	public static final Logger logger = LoggerFactory.getLogger(ReportGroupDetailServiceImpl.class);

	@Autowired
	private UploadReportDao uploadReportDao;

	@Override
	public UploadReportDto saveOrUpateUploadReport(UploadReportDto uploadReportDto) throws Exception {
		logger.info("UploadReportServiceImpl -> saveOrUpateReportGroupDetail");
		try {
			UploadReport uploadReport = new UploadReport();

			BeanUtils.copyProperties(uploadReportDto, uploadReport);

			// Save/Update/Delete

			if (uploadReport.getUploadReportsId() == null || uploadReport.getUploadReportsId() <= 0) {
				uploadReport.setCreatedOn(new Date());
				uploadReport.setCreatedBy(uploadReport.getUpdateUser());
				uploadReport.setUpdateUser(null);
			} 
			uploadReport.setUpdateDatetime(new Date());
			uploadReport.setCreatedOn(new Date());
			//uploadReport.setIsUploadToFMS(uploadReport.getIsUploadToFMS());
			uploadReport = uploadReportDao.saveOrUpateUploadReport(uploadReport);
			BeanUtils.copyProperties(uploadReport, uploadReportDto);
			return uploadReportDto;
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : "
					+ e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			throw e;
		}
	}

	@Override
	public List<UploadReportDto> getUploadReportList() throws Exception {
		return uploadReportDao.getUploadReportList();
	}
	
	@Override
	public List<ReportsComboDto> getReportComboList() throws Exception {
		logger.info("UploadReportServiceImpl -> getReportComboList");
		try {
			List<ReportsComboDto> resultList = new ArrayList<ReportsComboDto>();
			resultList = uploadReportDao.getReportComboList();
            return resultList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setUploadReportDao(UploadReportDao uploadReportDao) {
		this.uploadReportDao = uploadReportDao;
	}

}
