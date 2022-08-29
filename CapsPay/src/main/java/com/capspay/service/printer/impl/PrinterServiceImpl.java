package com.capspay.service.printer.impl;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.util.HashMap;
import java.util.Map;

import javax.print.DocFlavor;
import javax.print.DocPrintJob;
import javax.print.PrintException;
import javax.print.PrintService;
import javax.print.PrintServiceLookup;
import javax.print.SimpleDoc;
import javax.print.attribute.Attribute;
import javax.print.attribute.AttributeSet;
import javax.print.attribute.DocAttributeSet;
import javax.print.attribute.HashAttributeSet;
import javax.print.attribute.HashPrintRequestAttributeSet;
import javax.print.attribute.PrintRequestAttributeSet;
import javax.print.attribute.PrintServiceAttributeSet;
import javax.print.attribute.standard.Copies;
import javax.print.attribute.standard.MultipleDocumentHandling;
import javax.print.attribute.standard.PrinterIsAcceptingJobs;
import javax.print.attribute.standard.PrinterName;
import javax.print.attribute.standard.SheetCollate;

import org.apache.commons.io.FileUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.service.printer.PrinterService;
import com.capspay.utils.PrintStatus;
import com.capspay.utils.PrintType;
import com.capspay.utils.reports.InvalidPrinterException;

@Service
//@Transactional (readOnly = true)
public class PrinterServiceImpl implements PrinterService {

	private static final Logger logger = LoggerFactory.getLogger(PrinterServiceImpl.class);

	
	@Override
	public void printJob(PrintJobDto printJob, File file) throws InvalidPrinterException, FileNotFoundException {
		try {
			logger.info("PrinterServiceImpl -> printJob - "+printJob.getInvoiceGroupId());
			
			Map<String, PrintService> printServices = new HashMap<String, PrintService>();
			PrintService[] cupsPrinters = PrintServiceLookup.lookupPrintServices(null, null);
			for (PrintService ps : cupsPrinters) {
				logger.info("PrintService - "+ps.getName());
				printServices.put(ps.getName(), ps);
			}
			
			String printerName = printJob.getPrinter().getPrinterName();
			logger.debug("printerName " + printerName +" - "+ printJob.getInvoiceGroupId());
			int copies = Math.max(1, printJob.getCopies());
			PrintService printService = null;

			AttributeSet attributeSet = new HashAttributeSet();
			attributeSet.add(new PrinterName(printerName, null));
			attributeSet.add(new Copies(copies));

			DocFlavor docFlavor = DocFlavor.INPUT_STREAM.PDF;
			PrintService[] services = PrintServiceLookup.lookupPrintServices(docFlavor, attributeSet);
			if (services.length > 0) {
				printService = services[0];
			} else {
				printService = printServices.get(printerName);
				docFlavor = DocFlavor.INPUT_STREAM.AUTOSENSE;
			}

			if (printService == null) {
				String errorMessage = "Printer '" + printerName + "' does not exist in the list of printers for this server.";
				printJob.setErrorMessage(errorMessage);
				printJob.setPrintStatus(PrintStatus.ERRORED);
				logger.error("PrinterServiceImpl -> printJob - "+printJob.getInvoiceGroupId()+"| "+errorMessage);
				throw new InvalidPrinterException(errorMessage);
			}
			logger.info(file.getName()+"| file.exists() : "+file.exists()+"|"+" file.canRead() : "+file.canRead());
			if (!file.exists() || !file.canRead()) {
				String errorMessage = "File '" + printJob.getFileName() + "' cannot be found or read on the server.  Please 'Regenerate' the reports and retry.";
				printJob.setErrorMessage(errorMessage);
				printJob.setPrintStatus(PrintStatus.ERRORED);
				logger.error("PrinterServiceImpl -> printJob - "+printJob.getInvoiceGroupId()+"| "+errorMessage);
				throw new FileNotFoundException(errorMessage);
			}
			PrintServiceAttributeSet printServiceAttributes = printService.getAttributes();
			Attribute isReady = printServiceAttributes.get(PrinterIsAcceptingJobs.class);
			if (isReady == null || isReady.equals(PrinterIsAcceptingJobs.NOT_ACCEPTING_JOBS)) {
				printJob.setErrorMessage("Printer " + printService.getName() + " is not currently accepting print jobs.");
				printJob.setPrintStatus(PrintStatus.REFUSED);
				logger.error(printJob.getInvoiceGroupId()+"| "+"Printer " + printService.getName() + " is not currently accepting print jobs.");
				return;
			}

			PrintRequestAttributeSet printRequestAttributes = null;
			DocAttributeSet docAttributes = null;

			printRequestAttributes = new HashPrintRequestAttributeSet();
			printRequestAttributes.add(SheetCollate.COLLATED);
			printRequestAttributes.add(MultipleDocumentHandling.SEPARATE_DOCUMENTS_COLLATED_COPIES);

			try {

				for (int n = 1; n <= copies; n++) {
					DocPrintJob dpJob = printService.createPrintJob();
					dpJob.print(new SimpleDoc(new FileInputStream(file), docFlavor, docAttributes), printRequestAttributes);
				}

				printJob.setPrintStatus(PrintStatus.PRINTING);

			} catch (PrintException e) {
				printJob.setErrorMessage(e.toString());
				printJob.setPrintStatus(PrintStatus.ERRORED);
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
			
			logger.debug("printerName " + printerName);
		} catch (Exception e) {
			printJob.setErrorMessage(e.toString());
			printJob.setPrintStatus(PrintStatus.ERRORED);
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		} finally {
			//if (printJob.getPrintType().equals(PrintType.CHECK))
				//FileUtils.deleteQuietly(file);
		}
	}
}
