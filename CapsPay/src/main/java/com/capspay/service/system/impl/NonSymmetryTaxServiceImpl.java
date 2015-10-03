package com.capspay.service.system.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.NonSymmetryTaxDao;
import com.capspay.dto.system.NonSymmetryTaxDto;
import com.capspay.service.system.NonSymmetryTaxService;

/**
 * @author apuppala
 *
 */
@Service(value = "nonSymmetryTaxService")
@Transactional
public class NonSymmetryTaxServiceImpl implements NonSymmetryTaxService {
	
	private static final Logger logger = LoggerFactory.getLogger(NonSymmetryTaxServiceImpl.class);
	
	@Autowired
	NonSymmetryTaxDao nonSymmetryTaxDao;

	/**
	 * get all Non-Symmetry Tax list of System Module
	 * 
	 * @return NonSymmetryTaxDto
	 */
	@Override
	public List<NonSymmetryTaxDto> getNonSymmetryTaxComboList() {
		logger.info("NonSymmetryTaxServiceImpl -> getNonSymmetryTaxComboList");
		List<NonSymmetryTaxDto> nonSymmetryTaxDtoList = this.nonSymmetryTaxDao.getNonSymmetryTaxComboList();
		return nonSymmetryTaxDtoList;
	}

}
