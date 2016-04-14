package com.capspay.service.gtn.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.service.gtn.GtnCheckPrintService;

@Service(value = "gtnCheckPrintService")
@Transactional
public class GtnCheckPrintServiceImpl implements GtnCheckPrintService {

	private static final Logger logger = LoggerFactory.getLogger(GtnCheckPrintServiceImpl.class);
	@Override
	public List<PrintJobDto> printJobs(List<PrintJobDto> jobs) {
		// TODO Auto-generated method stub
		return null;
	}

}
