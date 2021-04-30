/**
 * 
 */
package com.capspay.quartz.schedule;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileNotFoundException;
import java.io.FileReader;
import java.io.FileWriter;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dto.eor.ARInvoiceDto;
import com.capspay.utils.DateUtil;

/**
 * @author ktonduru
 *
 */
@Component("automateFundsReceivedInvoicesService")
public class AutomateFundsReceivedInvoicesService {
	private static final Logger logger = LoggerFactory.getLogger(AutomateFundsReceivedInvoicesService.class);
	
	@Autowired
	Environment environment;
	
	@Autowired
	InvoiceDao invoiceDao; 
	

	public String processFundsReceivedInvoicesAutomation() {
		try {
			String scheduleStatus = environment.getProperty("FUNDS_REC_INV_JOB");
			logger.info("Entry into processFundsReceivedInvoicesAutomation  scheduleStatus : " + scheduleStatus);
				if(scheduleStatus != null && scheduleStatus.equals("true")) {
					logger.info("Started process for processFundsReceivedInvoicesAutomation " + new Date().toString());
					final File folder = new File("/mnt/capswin/FundsReceivedInvoices");
					List<String> files = listFilesForFolder(folder);
					for(String file: files) {				
					List<ARInvoiceDto> arInvoiceList = readData(new File("/mnt/capswin/FundsReceivedInvoices"+"/"+file));
					List<Long> achInvoiceList = new ArrayList<Long>();
					for (ARInvoiceDto l : arInvoiceList) {
						achInvoiceList.add(Long.parseLong(l.getInvoiceGroup()));
				      }	
					List<ARInvoiceDto> invoiceAmounts = invoiceDao.getInvoiceAmounts(achInvoiceList);
					
					List<ARInvoiceDto> matchedList = new ArrayList<ARInvoiceDto>();
			            for (ARInvoiceDto invoiceAmountsdata : invoiceAmounts) {
			                for (ARInvoiceDto arInvoiceListdata : arInvoiceList) {
			                    if (arInvoiceListdata.getInvoiceGroup().equals(invoiceAmountsdata.getInvoiceGroup())
			                            && arInvoiceListdata.getAmount().equals(invoiceAmountsdata.getAmount())) {
			                       matchedList.add(arInvoiceListdata);
			                    }
			                }
			            }
			        System.out.println("matchedList"+matchedList);
			        
			        List<ARInvoiceDto> list = new ArrayList<> (arInvoiceList);
			        list.removeAll(matchedList); 
			        List<ARInvoiceDto> unMatchedList = new ArrayList<> (matchedList);
			        unMatchedList.removeAll(arInvoiceList); 
			        unMatchedList.addAll(list); 
			        
			        System.out.println("UnmatchedList"+unMatchedList);
			        
			        String filename = "arInvoiceUnmatchedList"+DateUtil.getCurrentDateByFormat("yyyy_MM_dd_hh_mm_ss")+".csv" ;
			        
			        FileWriter csvWriter = new FileWriter("/mnt/capswin/FundsReceivedInvoices"+"/"+filename);
			        csvWriter.append("InvoiceGroup");
			        csvWriter.append(",");
			        csvWriter.append("Amount");
			        csvWriter.append("\n");

			        for (ARInvoiceDto rowData : unMatchedList) {
			            csvWriter.append(rowData.getInvoiceGroup()+","+rowData.getAmount());
			            csvWriter.append("\n");
			        }

			        csvWriter.flush();
			        csvWriter.close();
					
				
				}
				}
			
		} catch (Exception e) {
			logger.error("Error occurred processFundsReceivedInvoicesAutomation");
			e.printStackTrace();
		}
		return null;
	}
	
	
	

	private static List<ARInvoiceDto> readData(File file) throws IOException { 
		List<ARInvoiceDto> list = new ArrayList<ARInvoiceDto>();
		try(BufferedReader br = new BufferedReader(new FileReader(file))) {
			String line = "";
			int count = 0;
			while ((line = br.readLine()) != null) {
				if(count !=0) {
					String[] data = line.split(",");
					ARInvoiceDto invoiceGroupCsvDto = new ARInvoiceDto();
					invoiceGroupCsvDto.setInvoiceGroup(data[0]);
					invoiceGroupCsvDto.setAmount(data[1]);
					list.add(invoiceGroupCsvDto);
				}
				count++;
			}
		} catch (FileNotFoundException e) {
			e.printStackTrace();
		}
		return list;
	}
	
	public static List<String> listFilesForFolder(final File folder) {
		List<String> fileList = new ArrayList<String>();
	    for (final File fileEntry : folder.listFiles()) {
	    	if(fileEntry.getName().endsWith("csv")){
	    		fileList.add(fileEntry.getName());
	    	}
	    }
	    return fileList;
	}

	

	

	}
