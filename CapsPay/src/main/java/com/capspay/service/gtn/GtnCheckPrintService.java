package com.capspay.service.gtn;

import java.util.List;

import com.capspay.dto.gtn.PrintJobDto;

public interface GtnCheckPrintService {
	public List<PrintJobDto> printJobs(List<PrintJobDto> jobs);
}
