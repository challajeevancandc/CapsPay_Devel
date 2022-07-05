package com.capspay.service.reports.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.STR_NONE;

import java.sql.ResultSet;

import javax.xml.parsers.DocumentBuilder;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.transform.OutputKeys;
import javax.xml.transform.Transformer;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.stream.StreamResult;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.w3c.dom.Document;
import org.w3c.dom.Element;

import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.service.reports.SagEcFileService;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
@Service(value = "sagEcFileService")
@Transactional
public class SagEcFileServiceImpl implements SagEcFileService {
	private static final Logger logger = LoggerFactory.getLogger(SagEcFileServiceImpl.class);
	@Autowired
	SubmitReportDao submitReportDao;

	@Override
	public void generateSAGPPHPElectronicFile(ResultSet rs, String rptName) {
		
		DocumentBuilderFactory docFactory = DocumentBuilderFactory.newInstance();
		
		//String prevContract = STR_NONE;
		String prevEmployeeNumber = STR_NONE;
		String prevPaymentType = STR_NONE;
		String prevProductCode = STR_NONE;
		String prevSignatory = STR_NONE;
		String prevUnion = STR_NONE;
		int i = 0;
		
		try {
			DocumentBuilder docBuilder = docFactory.newDocumentBuilder();

			// root element
			Document doc = docBuilder.newDocument();
			Element rootElement = doc.createElement("Contribution_Report");
			doc.appendChild(rootElement);
			
			Element contractInfo = doc.createElement("Contract_Information");
			Element productInfo = doc.createElement("Product_Information");
			Element performanceInfo = doc.createElement("Performer_Information");
			Element paymentInfo = doc.createElement("Payment_Information");
			
			while (rs.next()) {
				if (!prevUnion.equals(rs.getString("union") == null ? EMPTY_STRING : rs.getString("union"))) {
					// union element
					Element union = doc.createElement("Union");
					union.appendChild(doc.createTextNode(rs.getString("union") == null ? EMPTY_STRING : rs.getString("union")));
					rootElement.appendChild(union);
					
					// fileDate element
					Element fileDate = doc.createElement("File_Date");
					fileDate.appendChild(doc.createTextNode(rs.getString("fileDate") == null ? EMPTY_STRING : rs.getString("fileDate")));
					rootElement.appendChild(fileDate);
					
					// Payor Name element
					Element payorName = doc.createElement("Payor_Name");
					payorName.appendChild(doc.createTextNode(rs.getString("payorName") == null ? EMPTY_STRING : rs.getString("payorName")));
					rootElement.appendChild(payorName);
					
					// payor Id element
					Element payorId = doc.createElement("Payor_ID");
					payorId.appendChild(doc.createTextNode(rs.getString("payorId") == null ? EMPTY_STRING : rs.getString("payorId")));
					rootElement.appendChild(payorId);
				}
				prevUnion = rs.getString("union") == null ? EMPTY_STRING : rs.getString("union");
				
				
				if (!prevSignatory.equals(rs.getString("signatoryName") == null ? EMPTY_STRING : rs.getString("signatoryName"))) {
					contractInfo = doc.createElement("Contract_Information");
					rootElement.appendChild(contractInfo);
					
					//Sub elemnents of Contract Info 
					Element signatoryName = doc.createElement("Signatory_Name");
					signatoryName.appendChild(doc.createTextNode(rs.getString("signatoryName") == null ? EMPTY_STRING : rs.getString("signatoryName")));
					contractInfo.appendChild(signatoryName);
					
					Element signatoryId = doc.createElement("Signatory_ID");
					signatoryId.appendChild(doc.createTextNode(rs.getString("signatoryId") == null ? EMPTY_STRING : rs.getString("signatoryId")));
					contractInfo.appendChild(signatoryId);
					
					Element signatoryEmployerType = doc.createElement("Signatory_Employer_Type");
					signatoryEmployerType.appendChild(doc.createTextNode(rs.getString("signatoryEmployerType") == null ? EMPTY_STRING : rs.getString("signatoryEmployerType")));
					contractInfo.appendChild(signatoryEmployerType);
					
					Element contract = doc.createElement("Contract");
					contract.appendChild(doc.createTextNode(rs.getString("contract") == null ? EMPTY_STRING : rs.getString("contract")));
					contractInfo.appendChild(contract);
					
					Element subContract = doc.createElement("Subcontract");
					subContract.appendChild(doc.createTextNode(rs.getString("subContract") == null ? EMPTY_STRING : rs.getString("subContract")));
					contractInfo.appendChild(subContract);
					
					Element contractYear = doc.createElement("Contract_Year");
					contractYear.appendChild(doc.createTextNode(rs.getString("contractYear") == null ? EMPTY_STRING : rs.getString("contractYear")));
					contractInfo.appendChild(contractYear);
					prevProductCode = STR_NONE;
				}
				//prevContract = rs.getString("contract") == null ? EMPTY_STRING : rs.getString("contract");
				prevSignatory = rs.getString("signatoryName") == null ? EMPTY_STRING : rs.getString("signatoryName");
				
				if (prevSignatory.equals(rs.getString("signatoryName") == null ? EMPTY_STRING : rs.getString("signatoryName"))  && !prevProductCode.equals(rs.getString("productCode") == null ? "4568" : rs.getString("productCode"))) { // TODO : change hardcoded ProductCode
					// Product Info
					productInfo = doc.createElement("Product_Information");
					contractInfo.appendChild(productInfo);
					
					Element productNumber = doc.createElement("Product_Number");
					productNumber.appendChild(doc.createTextNode(rs.getString("productNumber") == null ? EMPTY_STRING : rs.getString("productNumber")));
					productInfo.appendChild(productNumber);
					
					Element ISAN = doc.createElement("ISAN");
					ISAN.appendChild(doc.createTextNode(rs.getString("ISAN") == null ? EMPTY_STRING : rs.getString("ISAN")));
					productInfo.appendChild(ISAN);
					
					Element EIDR = doc.createElement("EIDR");
					EIDR.appendChild(doc.createTextNode(rs.getString("EIDR") == null ? EMPTY_STRING : rs.getString("EIDR")));
					productInfo.appendChild(EIDR);
					
					Element SagId = doc.createElement("SAG_ID");
					SagId.appendChild(doc.createTextNode(rs.getString("SagId") == null ? EMPTY_STRING : rs.getString("SagId")));
					productInfo.appendChild(SagId);
					
					Element title = doc.createElement("Title");
					title.appendChild(doc.createTextNode(rs.getString("title") == null ? EMPTY_STRING : rs.getString("title")));
					productInfo.appendChild(title);
					
					Element episodeNumber = doc.createElement("Episode_Number");
					episodeNumber.appendChild(doc.createTextNode(rs.getString("episodeNumber") == null ? EMPTY_STRING : rs.getString("episodeNumber")));
					productInfo.appendChild(episodeNumber);
					
					Element episodeTitle = doc.createElement("Episode_Title");
					episodeTitle.appendChild(doc.createTextNode(rs.getString("episodeTitle") == null ? EMPTY_STRING : rs.getString("episodeTitle")));
					productInfo.appendChild(episodeTitle);
					
					Element episodeSeason = doc.createElement("Episode_Season");
					episodeSeason.appendChild(doc.createTextNode(rs.getString("episodeSeason") == null ? EMPTY_STRING : rs.getString("episodeSeason")));
					productInfo.appendChild(episodeSeason);
					
					Element pilot = doc.createElement("Pilot");
					pilot.appendChild(doc.createTextNode(rs.getString("pilotPresentationStatus") == null ? EMPTY_STRING : rs.getString("pilotPresentationStatus"))); // TODO: Pilot
					productInfo.appendChild(pilot);
					
					Element tvType = doc.createElement("TV_Type");
					tvType.appendChild(doc.createTextNode(rs.getString("tvType") == null ? EMPTY_STRING : rs.getString("tvType")));
					productInfo.appendChild(tvType);
					
					Element principalPhotoDate = doc.createElement("Principal_Photo_Date");
					principalPhotoDate.appendChild(doc.createTextNode(rs.getString("principalPhotoDate") == null ? EMPTY_STRING : rs.getString("principalPhotoDate")));
					productInfo.appendChild(principalPhotoDate);
					
					Element madeFor = doc.createElement("Made_For");
					madeFor.appendChild(doc.createTextNode(rs.getString("madeFor") == null ? EMPTY_STRING : rs.getString("madeFor")));
					productInfo.appendChild(madeFor);
					
					Element length = doc.createElement("Length");
					length.appendChild(doc.createTextNode(rs.getString("length") == null ? EMPTY_STRING : rs.getString("length")));
					productInfo.appendChild(length);
					
					Element PPE = doc.createElement("PPE");
					PPE.appendChild(doc.createTextNode(rs.getString("PPE") == null ? EMPTY_STRING : rs.getString("PPE")));
					productInfo.appendChild(PPE);
					
					Element sessionDateTV = doc.createElement("Session_Date_TV");
					sessionDateTV.appendChild(doc.createTextNode(rs.getString("sessionDateTV") == null ? EMPTY_STRING : rs.getString("sessionDateTV")));
					productInfo.appendChild(sessionDateTV);
					
					Element reuseDateTV = doc.createElement("Reuse_Date_TV");
					reuseDateTV.appendChild(doc.createTextNode(rs.getString("reuseDateTV") == null ? EMPTY_STRING : rs.getString("reuseDateTV")));
					productInfo.appendChild(reuseDateTV);
					
					Element marketPaid = doc.createElement("Market_Paid");
					marketPaid.appendChild(doc.createTextNode(rs.getString("marketPaid") == null ? EMPTY_STRING : rs.getString("marketPaid")));
					productInfo.appendChild(marketPaid);
					
					Element payTvInitialExhibition = doc.createElement("PayTV_Initial_Exhibition");
					payTvInitialExhibition.appendChild(doc.createTextNode(rs.getString("payTVInitialExhibition") == null ? EMPTY_STRING : rs.getString("payTVInitialExhibition")));
					productInfo.appendChild(payTvInitialExhibition);
					
					Element payTvPaymentTriggerDate = doc.createElement("PayTV_Payment_Trigger_Date");
					payTvPaymentTriggerDate.appendChild(doc.createTextNode(rs.getString("payTVPaymentTriggerDate") == null ? EMPTY_STRING : rs.getString("payTVPaymentTriggerDate")));
					productInfo.appendChild(payTvPaymentTriggerDate);
					
					Element sideLetter = doc.createElement("Side_Letter");
					sideLetter.appendChild(doc.createTextNode(rs.getString("sideLetter") == null ? EMPTY_STRING : rs.getString("sideLetter")));
					productInfo.appendChild(sideLetter);
					prevEmployeeNumber = STR_NONE;
				}
				prevProductCode = rs.getString("productCode") == null ? "4568" : rs.getString("productCode"); // TODO : change hardcoded ProductCode
				
				if (prevSignatory.equals(rs.getString("signatoryName") == null ? EMPTY_STRING : rs.getString("signatoryName")) && prevProductCode.equals(rs.getString("productCode") == null ? "4568" : rs.getString("productCode")) // TODO : change hardcoded ProductCode
						&& !prevEmployeeNumber.equals(rs.getString("employeeNumber") == null ? EMPTY_STRING : rs.getString("employeeNumber"))) {
					
					performanceInfo = doc.createElement("Performer_Information");
					productInfo.appendChild(performanceInfo);
					
					Element employeeNumber = doc.createElement("Employee_Number");
					employeeNumber.appendChild(doc.createTextNode(rs.getString("employeeNumber") == null ? EMPTY_STRING : rs.getString("employeeNumber")));
					performanceInfo.appendChild(employeeNumber);
					
					Element ssn = doc.createElement("SSN");
					ssn.appendChild(doc.createTextNode(rs.getString("ssn") == null ? EMPTY_STRING : rs.getString("ssn")));
					performanceInfo.appendChild(ssn);
					
					Element firstName = doc.createElement("First_Name");
					firstName.appendChild(doc.createTextNode(rs.getString("firstname") == null ? EMPTY_STRING : rs.getString("firstname")));
					performanceInfo.appendChild(firstName);
					
					Element lastName = doc.createElement("Last_Name");
					lastName.appendChild(doc.createTextNode(rs.getString("lastName") == null ? EMPTY_STRING : rs.getString("lastName")));
					performanceInfo.appendChild(lastName);
					
					Element loanOutNumber = doc.createElement("Loan_Out_Number");
					loanOutNumber.appendChild(doc.createTextNode(rs.getString("loanOutNumber") == null ? EMPTY_STRING : rs.getString("loanOutNumber")));
					performanceInfo.appendChild(loanOutNumber);
					
					Element loanOutName = doc.createElement("Loan_Out_Name");
					loanOutName.appendChild(doc.createTextNode(rs.getString("loanOutName") == null ? EMPTY_STRING : rs.getString("loanOutName")));
					performanceInfo.appendChild(loanOutName);
					
					Element performerType = doc.createElement("Performer_Type");
					performerType.appendChild(doc.createTextNode(rs.getString("performerType") == null ? EMPTY_STRING : rs.getString("performerType")));
					performanceInfo.appendChild(performerType);
					
					Element performerCategory = doc.createElement("Performer_Category");
					performerCategory.appendChild(doc.createTextNode(rs.getString("performerCategory") == null ? EMPTY_STRING : rs.getString("performerCategory")));
					performanceInfo.appendChild(performerCategory);
					
					Element cameraCode = doc.createElement("Camera_Code");
					cameraCode.appendChild(doc.createTextNode(rs.getString("cameraCode") == null ? EMPTY_STRING : rs.getString("cameraCode")));
					performanceInfo.appendChild(cameraCode);
					
					Element beneficiaryName = doc.createElement("Beneficiary_Name");
					beneficiaryName.appendChild(doc.createTextNode(rs.getString("beneficiaryName") == null ? EMPTY_STRING : rs.getString("beneficiaryName")));
					performanceInfo.appendChild(beneficiaryName);
					
					Element beneficiaryId = doc.createElement("Beneficiary_ID");
					beneficiaryId.appendChild(doc.createTextNode(rs.getString("beneficiaryID") == null ? EMPTY_STRING : rs.getString("beneficiaryID")));
					performanceInfo.appendChild(beneficiaryId);
					
					Element beneficiaryEntityName = doc.createElement("Beneficiary_Entity_Name");
					beneficiaryEntityName.appendChild(doc.createTextNode(rs.getString("beneficiaryEntityName") == null ? EMPTY_STRING : rs.getString("beneficiaryEntityName")));
					performanceInfo.appendChild(beneficiaryEntityName);
					
					Element beneficiaryEntityNumber = doc.createElement("Beneficiary_Entity_Number");
					beneficiaryEntityNumber.appendChild(doc.createTextNode(rs.getString("beneficiaryEntityNumber") == null ? EMPTY_STRING : rs.getString("beneficiaryEntityNumber")));
					performanceInfo.appendChild(beneficiaryEntityNumber);
					prevPaymentType = STR_NONE;
				}
				prevEmployeeNumber = rs.getString("employeeNumber") == null ? EMPTY_STRING : rs.getString("employeeNumber");
				prevPaymentType = rs.getString("paymentType") == null ? EMPTY_STRING : rs.getString("paymentType");
				
				if (prevSignatory.equals(rs.getString("signatoryName") == null ? EMPTY_STRING : rs.getString("signatoryName")) && prevProductCode.equals(rs.getString("productCode") == null ? "4568" : rs.getString("productCode")) 
						&& prevEmployeeNumber.equals(rs.getString("employeeNumber") == null ? EMPTY_STRING : rs.getString("employeeNumber")) && prevPaymentType.equals(rs.getString("paymentType") == null ? EMPTY_STRING : rs.getString("paymentType"))) {
					
					paymentInfo = doc.createElement("Payment_Information");
					performanceInfo.appendChild(paymentInfo);
					
					Element invoiceNumber = doc.createElement("Invoice_Number");
					invoiceNumber.appendChild(doc.createTextNode(rs.getString("invoiceNumber") == null ? EMPTY_STRING : rs.getString("invoiceNumber")));
					paymentInfo.appendChild(invoiceNumber);
					
					Element hoursWorked = doc.createElement("Hours_Worked");
					hoursWorked.appendChild(doc.createTextNode(rs.getString("hoursWorked") == null ? EMPTY_STRING : rs.getString("hoursWorked")));
					paymentInfo.appendChild(hoursWorked);
					
					Element daysWorked = doc.createElement("Days_Worked");
					daysWorked.appendChild(doc.createTextNode(rs.getString("daysWorked") == null ? EMPTY_STRING : rs.getString("daysWorked")));
					paymentInfo.appendChild(daysWorked);
					
					Element paymentType = doc.createElement("Payment_Type");
					paymentType.appendChild(doc.createTextNode(rs.getString("paymentType") == null ? EMPTY_STRING : rs.getString("paymentType")));
					paymentInfo.appendChild(paymentType);
					
					Element activityCode = doc.createElement("Activity_Code");
					activityCode.appendChild(doc.createTextNode(rs.getString("activityCode") == null ? EMPTY_STRING : rs.getString("activityCode")));
					paymentInfo.appendChild(activityCode);
					
					Element wages = doc.createElement("Wages");
					wages.appendChild(doc.createTextNode(rs.getString("wages") == null ? EMPTY_STRING : rs.getString("wages")));
					paymentInfo.appendChild(wages);
					
					Element subjectToPH = doc.createElement("Subject_to_PH");
					subjectToPH.appendChild(doc.createTextNode(rs.getString("subjecttoPH") == null ? EMPTY_STRING : rs.getString("subjecttoPH")));
					paymentInfo.appendChild(subjectToPH);
					
					Element phContrib = doc.createElement("PH_Contrib");
					phContrib.appendChild(doc.createTextNode(rs.getString("pHContrib") == null ? EMPTY_STRING : rs.getString("pHContrib")));
					paymentInfo.appendChild(phContrib);
					
					Element contribPercent = doc.createElement("Contrib_Percent");
					contribPercent.appendChild(doc.createTextNode(rs.getString("contribPercent") == null ? EMPTY_STRING : rs.getString("contribPercent")));
					paymentInfo.appendChild(contribPercent);
					
					Element pensionContrib = doc.createElement("Pension_Contrib");
					pensionContrib.appendChild(doc.createTextNode(rs.getString("pensionContrib") == null ? EMPTY_STRING : rs.getString("pensionContrib")));
					paymentInfo.appendChild(pensionContrib);
					
					Element pensionPercent = doc.createElement("Pension_Percent");
					pensionPercent.appendChild(doc.createTextNode(rs.getString("pensionPercent") == null ? EMPTY_STRING : rs.getString("pensionPercent")));
					paymentInfo.appendChild(pensionPercent);
					
					Element healthContrib = doc.createElement("Health_Contrib");
					healthContrib.appendChild(doc.createTextNode(rs.getString("healthContrib") == null ? EMPTY_STRING : rs.getString("healthContrib")));
					paymentInfo.appendChild(healthContrib);
					
					Element healthPercent = doc.createElement("Health_Percent");
					healthPercent.appendChild(doc.createTextNode(rs.getString("healthPercent") == null ? EMPTY_STRING : rs.getString("healthPercent")));
					paymentInfo.appendChild(healthPercent);
					
					Element iacContrib = doc.createElement("IAC_Contrib");
					iacContrib.appendChild(doc.createTextNode(rs.getString("iacContrib") == null ? EMPTY_STRING : rs.getString("iacContrib")));
					paymentInfo.appendChild(iacContrib);
					
					Element iacPercent = doc.createElement("IAC_Percent");
					iacPercent.appendChild(doc.createTextNode(rs.getString("iacPercent") == null ? EMPTY_STRING : rs.getString("iacPercent")));
					paymentInfo.appendChild(iacPercent);
					
					Element amfContrib = doc.createElement("AMF_Contrib");
					amfContrib.appendChild(doc.createTextNode(rs.getString("amfContrib") == null ? EMPTY_STRING : rs.getString("amfContrib")));
					paymentInfo.appendChild(amfContrib);
					
					Element amfPercent = doc.createElement("AMF_Percent");
					amfPercent.appendChild(doc.createTextNode(rs.getString("amfPercent") == null ? EMPTY_STRING : rs.getString("amfPercent")));
					paymentInfo.appendChild(amfPercent);
					
					Element ldPercent = doc.createElement("LD_Percent");
					ldPercent.appendChild(doc.createTextNode(rs.getString("ldPercent") == null ? EMPTY_STRING : rs.getString("ldPercent")));
					paymentInfo.appendChild(ldPercent);
					
					Element ldAmount = doc.createElement("LD_Amount");
					ldAmount.appendChild(doc.createTextNode(rs.getString("ldAmount") == null ? EMPTY_STRING : rs.getString("ldAmount")));
					paymentInfo.appendChild(ldAmount);
				}				
				
				if (rs.isLast()) {
					Element hashTotals = doc.createElement("Hash_Totals");
					rootElement.appendChild(hashTotals);
					
					Element totalSignatories = doc.createElement("Total_Signatories");
					totalSignatories.appendChild(doc.createTextNode(rs.getString("totalSignatories") == null ? EMPTY_STRING : rs.getString("totalSignatories")));
					hashTotals.appendChild(totalSignatories);
					
					Element totalProjects = doc.createElement("Total_Projects");
					totalProjects.appendChild(doc.createTextNode(rs.getString("totalProjects") == null ? EMPTY_STRING : rs.getString("totalProjects")));
					hashTotals.appendChild(totalProjects);
					
					Element totalPerformers = doc.createElement("Total_Performers");
					totalPerformers.appendChild(doc.createTextNode(rs.getString("totalPerformers") == null ? EMPTY_STRING : rs.getString("totalPerformers")));
					hashTotals.appendChild(totalPerformers);
					
					Element totalNumberPayments = doc.createElement("Total_Number_Payments");
					totalNumberPayments.appendChild(doc.createTextNode(rs.getString("totalNumberPayments") == null ? EMPTY_STRING : rs.getString("totalNumberPayments")));
					hashTotals.appendChild(totalNumberPayments);
					
					Element totalChecks = doc.createElement("Total_Checks");
					totalChecks.appendChild(doc.createTextNode(rs.getString("totalChecks") == null ? EMPTY_STRING : rs.getString("totalChecks")));
					hashTotals.appendChild(totalChecks);
					
					Element grossSubject = doc.createElement("Gross_Subject");
					grossSubject.appendChild(doc.createTextNode(rs.getString("grossSubject") == null ? EMPTY_STRING : rs.getString("grossSubject")));
					hashTotals.appendChild(grossSubject);
					
					Element grossAmountPaid = doc.createElement("Gross_Amount_Paid");
					grossAmountPaid.appendChild(doc.createTextNode(rs.getString("grossAmountPaid") == null ? EMPTY_STRING : rs.getString("grossAmountPaid")));
					hashTotals.appendChild(grossAmountPaid);
				}
				i++;
			}
			
			TransformerFactory transformerFactory = TransformerFactory.newInstance();
			Transformer transformer = transformerFactory.newTransformer();
			DOMSource source = new DOMSource(doc);
			StreamResult result = new StreamResult(rptName);
			transformer.setOutputProperty(OutputKeys.INDENT, "yes");
			transformer.setOutputProperty("{http://xml.apache.org/xslt}indent-amount", "4");
			transformer.transform(source, result);
			
			System.out.println("File saved Successfully!");
			
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
	}

	/*@Override
	public List<SagPPHPFileDto> getSagPPHPFileData(Map<String, String> parametersCopy) {
		return submitReportDao.getSagPPHPFileData(parametersCopy);
	}*/
}
