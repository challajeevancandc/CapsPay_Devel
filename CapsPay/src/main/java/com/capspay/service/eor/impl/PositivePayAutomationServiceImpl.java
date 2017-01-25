package com.capspay.service.eor.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_SPACE;
import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.UNDER_SCORE;

import java.io.BufferedWriter;
import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;

import org.apache.commons.io.IOUtils;
import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.PositivePayAutomationDao;
import com.capspay.dto.eor.PositivePayAutomationFileDto;
import com.capspay.service.eor.PositivePayAutomationService;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;

@Transactional
@Service(value = "positivePayAutomationService")
public class PositivePayAutomationServiceImpl implements PositivePayAutomationService {
	
private static final Logger logger = LoggerFactory.getLogger(PositivePayAutomationServiceImpl.class);
	
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd_HH_mm_ss");
	SimpleDateFormat checkDateFormat = new SimpleDateFormat("MM/dd/yyyy");

	@Autowired
	PositivePayAutomationDao positivePayAutomationDao;
	
	@Autowired
	Environment environment;

	@Override
	public List<PositivePayAutomationFileDto> getPositivePayAutomationDataList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit, String filter, Integer eorId) throws Exception {

		try {
			StringBuilder filterParams = getFilterParams(filter);
			List<PositivePayAutomationFileDto> positivePayAutomationList = positivePayAutomationDao.getPositivePayAutomationList(bankId, pageOffset, sortColumn, sortOrder, pageLimit, filterParams.toString(), eorId);
			return positivePayAutomationList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	private StringBuilder getFilterParams(String filterParam) {

		StringBuilder filterParams = new StringBuilder();

		if (filterParam != null && !filterParam.isEmpty()) {

			List<Filter> filterList = JsonUtil.getJsonFilterObject(filterParam);

			for (Filter filter : filterList) {
				if ("checkNumber".equals(filter.getProperty())) {
					filterParams.append(" AND checkNumber LIKE '%" + filter.getValue() + "%'");
				} else if ("employeeName".equals(filter.getProperty())) {
					filterParams.append(" AND employeeName LIKE '%" + filter.getValue() + "%'");
				} else if ("ssn".equals(filter.getProperty())) {
					filterParams.append(" AND ssn LIKE '%" + filter.getValue() + "%'");
				} else if ("invoiceGroupId".equals(filter.getProperty())) {
					filterParams.append(" AND invoiceGroupId LIKE '%" + filter.getValue() + "%'");
				} else if ("checkAmount".equals(filter.getProperty())) {
					filterParams.append(" AND checkAmount LIKE '%" + filter.getValue() + "%'");
				}
			}
		} else {
			filterParams.append(EMPTY_STRING);
		}
		return filterParams;
	}
	
	@Override
	public PositivePayAutomationFileDto generatePositivePayFile(List<PositivePayAutomationFileDto> positivePayFileData) throws Exception {
		logger.info("PositivePayAutomationServiceImpl -> generatePositivePayFile");
		
		PositivePayAutomationFileDto positivePayFileDto = new PositivePayAutomationFileDto();
		if (positivePayFileData != null) {
			String uniqueFileName = positivePayFileData.get(0).getBankName().replace(EMPTY_SPACE, UNDER_SCORE) + UNDER_SCORE + sdf.format(new Date()) + ".txt";
			String directoryName = environment.getProperty("PP_FILESERVER_OUTPATH");
			BufferedWriter bfw = null;
			BigDecimal totalChecksAmount = BigDecimal.ZERO;
			
			try {
				bfw = new BufferedWriter(new FileWriter(new File(directoryName, uniqueFileName)));
				for (PositivePayAutomationFileDto positivePayAutomationDto : positivePayFileData) {
					String positivePayFileRecord = StringUtils.rightPad(positivePayAutomationDto.getEmployeeBankAccountNumber(), 18, EMPTY_STRING) 
							+ StringUtils.rightPad(positivePayAutomationDto.getEmployeeBankRouteNumber(), 17, EMPTY_STRING)
							+ StringUtils.rightPad(StringUtils.leftPad(positivePayAutomationDto.getCheckNumber().toString(), 10, "0"), 18, EMPTY_STRING) 
							+ StringUtils.rightPad(positivePayAutomationDto.getCheckAmount().toString(), 8, "") 
							+ StringUtils.rightPad(checkDateFormat.format(positivePayAutomationDto.getCheckDate()), 18, EMPTY_STRING) 
							+ StringUtils.rightPad(positivePayAutomationDto.getPaymentTypeIndication(), 9, EMPTY_STRING)
							+ "\"" + positivePayAutomationDto.getPayee() + "\"";
					bfw.write(positivePayFileRecord);
					bfw.write("\r\n");
					totalChecksAmount = totalChecksAmount.add(positivePayAutomationDto.getCheckAmount());
					positivePayFileDto.getCheckNumbers().add(positivePayAutomationDto.getCheckNumber());
				}
			} catch (IOException e) {
				e.printStackTrace();
			} finally {
				IOUtils.closeQuietly(bfw);
			}
			positivePayFileDto.setTotalChecksAmount(totalChecksAmount);
			positivePayFileDto.setGeneratedFileName(uniqueFileName);
			positivePayFileDto.setCheckCount(positivePayFileData.size());
		}
		
		return positivePayFileDto;
	}

}
