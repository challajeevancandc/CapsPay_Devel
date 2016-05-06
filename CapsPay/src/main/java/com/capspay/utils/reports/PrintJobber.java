package com.capspay.utils.reports;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.Serializable;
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
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;

import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.utils.PrintStatus;
import com.capspay.utils.PrintType;

@PropertySource("file:///var/capspay/login.properties")
public final class PrintJobber implements Serializable {

	private static final long serialVersionUID = 3346818175251230771L;

	@Autowired
	private static Environment environment;

	private PrintJobber() {
	}

	private static PrintJobber INSTANCE = new PrintJobber();
	private static transient Map<String, PrintService> printServices;

	public static final PrintJobber getInstance() {
		printServices = new HashMap<String, PrintService>();
		PrintService[] cupsPrinters = PrintServiceLookup.lookupPrintServices(null, null);
		for (PrintService ps : cupsPrinters) {
			printServices.put(ps.getName(), ps);
		}
		return INSTANCE;
	}

	/***
	 * Prints checks and reports. If the job is a BWPrintType.CHECK the File is
	 * deleted after being sent to the printer.
	 * 
	 * @param printJob
	 * @param file
	 * @throws InvalidPrinterException
	 * @throws FileNotFoundException
	 */
	public void printJob(PrintJobDto printJob, File file) throws InvalidPrinterException, FileNotFoundException {
		try {
			String printerName = printJob.getPrinter().getPrinterName();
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
				throw new InvalidPrinterException(errorMessage);
			}
			if (!file.exists() || !file.canRead()) {
				String errorMessage = "File '" + printJob.getFileName() + "' cannot be found or read on the server.  Please 'Regenerate' the reports and retry.";
				printJob.setErrorMessage(errorMessage);
				printJob.setPrintStatus(PrintStatus.ERRORED);
				throw new FileNotFoundException(errorMessage);
			}
			PrintServiceAttributeSet printServiceAttributes = printService.getAttributes();
			Attribute isReady = printServiceAttributes.get(PrinterIsAcceptingJobs.class);
			if (isReady == null || isReady.equals(PrinterIsAcceptingJobs.NOT_ACCEPTING_JOBS)) {
				printJob.setErrorMessage("Printer " + printService.getName() + " is not currently accepting print jobs.");
				printJob.setPrintStatus(PrintStatus.REFUSED);
				return;
			}

			PrintRequestAttributeSet printRequestAttributes = null;
			DocAttributeSet docAttributes = null;

			printRequestAttributes = new HashPrintRequestAttributeSet();
			printRequestAttributes.add(SheetCollate.COLLATED);
			printRequestAttributes.add(MultipleDocumentHandling.SEPARATE_DOCUMENTS_COLLATED_COPIES);

			String usePrintCopies = environment.getProperty("USE_PRINT_COPIES");
			if ((usePrintCopies != null) && (usePrintCopies.equalsIgnoreCase("Y"))) {
				printRequestAttributes.add(new Copies(copies));
				copies = 1;
			}
			try {

				for (int n = 1; n <= copies; n++) {
					DocPrintJob dpJob = printService.createPrintJob();
					dpJob.print(new SimpleDoc(new FileInputStream(file), docFlavor, docAttributes), printRequestAttributes);
				}

				printJob.setPrintStatus(PrintStatus.PRINTING);

			} catch (PrintException e) {
				printJob.setErrorMessage(e.toString());
				printJob.setPrintStatus(PrintStatus.ERRORED);
				e.printStackTrace();
			}
		} catch (Exception e) {
			printJob.setErrorMessage(e.toString());
			printJob.setPrintStatus(PrintStatus.ERRORED);
			e.printStackTrace();
		} finally {
			if (printJob.getPrintType().equals(PrintType.CHECK))
				FileUtils.deleteQuietly(file);
		}
	}

	public boolean isPrinterAvailable(String printerName) {
		PrintService printService = printServices.get(printerName);
		if (printService == null)
			return false;
		return true;
	}

}