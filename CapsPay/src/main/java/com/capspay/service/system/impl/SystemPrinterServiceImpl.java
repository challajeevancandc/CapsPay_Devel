package com.capspay.service.system.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.SystemPrinterDao;
import com.capspay.dto.system.SystemPrinterDto;
import com.capspay.model.setup.Office;
import com.capspay.model.system.SystemPrinter;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.SystemPrinterService;

@Service(value = "systemPrinterService")
@Transactional
public class SystemPrinterServiceImpl extends ConcurrencyControllServiceUtility implements SystemPrinterService {

	private static final Logger logger = LoggerFactory.getLogger(SystemPrinterServiceImpl.class);

	@Autowired
	SystemPrinterDao systemPrinterDao;

	@Override
	@Transactional(readOnly = true)
	public List<SystemPrinterDto> getAllSystemPrintersList() throws Exception {
		logger.info("SystemPrinterServiceImpl -> getAllSystemPrintersList");
		try {
			//List<SystemPrinter> systemPrinterList = systemPrinterDao.getAllSystemPrintersList();

			List<SystemPrinterDto> systemPrinterDtoList = systemPrinterDao.getAllSystemPrintersList();
			/*for (SystemPrinter systemPrinter : systemPrinterList) {
				SystemPrinterDto systemPrinterDto = new SystemPrinterDto();
				BeanUtils.copyProperties(systemPrinter, systemPrinterDto);

				Office office = systemPrinter.getOfficeObj();
				systemPrinterDto.setOfficeId(office.getOfficeId());
				systemPrinterDto.setOfficeName(office.getOfficeName());
				systemPrinterDtoList.add(systemPrinterDto);
			}*/
			return systemPrinterDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public SystemPrinterDto saveOrUpateSystemPrinters(SystemPrinterDto systemPrinterDto) throws Exception {
		logger.info("SystemPrinterServiceImpl -> getAllSystemPrintersList");
		try {
			SystemPrinter systemPrinter = new SystemPrinter();

			if (systemPrinterDto.getPrinterId() != null && systemPrinterDto.getPrinterId() > 0) {
				systemPrinter = getEntityById(SystemPrinter.class, systemPrinterDto.getPrinterId());
				checkConcurrencyControl(systemPrinter.getUpdateCount(), systemPrinterDto.getUpdateCount());
			}
			BeanUtils.copyProperties(systemPrinterDto, systemPrinter);

			if (systemPrinter.getPrinterId() == null || systemPrinter.getPrinterId() <= 0) {
				systemPrinter.setPrinterId(null);
				systemPrinter.setUpdateCount(0);
				systemPrinter.setCreateDatetime(new Date());
			} else {
				systemPrinter.setUpdateCount(systemPrinterDto.getUpdateCount() + 1);
			}
			systemPrinter.setUpdateDatetime(new Date());
			if (systemPrinter.getOfficeId() == null) {
				systemPrinter.setOfficeId(0);
			}
			systemPrinter = this.systemPrinterDao.saveOrUpateSystemPrinters(systemPrinter);
			BeanUtils.copyProperties(systemPrinter, systemPrinterDto);
			if (systemPrinterDto.getDeleted() != 1) {
				Office office = this.systemPrinterDao.getOfficeById(systemPrinter.getOfficeId());
				systemPrinterDto.setOfficeId(office.getOfficeId());
				systemPrinterDto.setOfficeName(office.getOfficeName());
			}
			return systemPrinterDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(readOnly = true)
	public List<SystemPrinterDto> getCheckPrinterList(int officeId, String printerType) throws Exception {
		logger.info("SystemPrinterServiceImpl -> getCheckPrinterList");
		List<SystemPrinterDto> checkPrinterList = null;
		try {
			checkPrinterList = systemPrinterDao.getCheckPrinterListByOfficeId(officeId, printerType);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return checkPrinterList;
	}

}
