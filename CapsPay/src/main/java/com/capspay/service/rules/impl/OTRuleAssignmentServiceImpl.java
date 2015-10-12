package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.OTRuleAssignmentDao;
import com.capspay.dto.rules.OTRuleAssignmentDto;
import com.capspay.service.rules.OTRuleAssignmentService;

/**
 * @author apuppala
 *
 */
@Service(value = "otRuleAssignmentService")
@Transactional
public class OTRuleAssignmentServiceImpl implements OTRuleAssignmentService {
	
	private static final Logger logger = LoggerFactory.getLogger(OTRuleAssignmentServiceImpl.class);
	
	@Autowired
	OTRuleAssignmentDao otRuleAssignmentDao;

	@Override
	public List<OTRuleAssignmentDto> getOTRuleAssignmentList(Long contractId) throws Exception {
		logger.info("OTRuleAssignmentServiceImpl -> getOTRuleAssignmentList");
		List<OTRuleAssignmentDto> otRuleAssignmentDtoList = new ArrayList<OTRuleAssignmentDto>(); 
		otRuleAssignmentDtoList = this.otRuleAssignmentDao.getOTRuleAssignmentList(contractId);
		return otRuleAssignmentDtoList;
	}
}
