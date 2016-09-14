package com.capspay.service.printer;

import java.io.File;
import java.io.FileNotFoundException;

import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.utils.reports.InvalidPrinterException;

public interface PrinterService {

	void printJob(PrintJobDto printJob, File file) throws InvalidPrinterException, FileNotFoundException;

}
