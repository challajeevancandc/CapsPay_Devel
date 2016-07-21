package com.capspay.controller.venueInterface;

import java.io.IOException;
import java.io.StringReader;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.io.IOUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.client.ClientDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.venueInterface.VenueInterfaceAuditDto;
import com.capspay.dto.venueInterface.VenueInterfaceBatchDto;
import com.capspay.dto.venueInterface.VenueInterfaceEmployeeDto;
import com.capspay.dto.venueInterface.VenueInterfaceJobDto;
import com.capspay.dto.venueInterface.VenueInterfaceTimecardDto;
import com.capspay.service.client.ClientService;
import com.capspay.service.venueInterface.VenueInterfaceAuditService;
import com.capspay.service.venueInterface.VenueInterfaceBatchService;
import com.capspay.service.venueInterface.VenueInterfaceEmployeeService;
import com.capspay.service.venueInterface.VenueInterfaceTimecardService;
import com.capspay.service.venueInterface.impl.VenueInterfaceEmployeeUtil;
import com.capspay.service.venueInterface.impl.VenueInterfaceTimecardUtil;
import com.capspay.service.venueInterface.impl.VenueInterfaceUtil;
import com.capspay.utils.VenueInterfaceStatusEnum;

@RestController
public class VenueInterfaceController extends HttpServlet {

	private static final long serialVersionUID = 689317670011370734L;

	private static final Logger logger = LoggerFactory.getLogger(VenueInterfaceController.class);
	
	public static enum ReturnStatus {
		SUCCESSFUL_SUBMISSION, FAIL_SUBMISSION;
	}
	
	@Autowired
	private VenueInterfaceBatchService VenueInterfaceBatchService;
	
	@Autowired
	private VenueInterfaceAuditService venueInterfaceAuditService;
	
	@Autowired
	private VenueInterfaceEmployeeService venueInterfaceEmployeeService;
	
	@Autowired
	private VenueInterfaceTimecardService venueInterfaceTimecardService;
	
	@Autowired
	private ClientService clientService;
	
	private static final String LS = System.getProperty("line.separator");
	
	public void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException {
		doPost(req,res);
	}
	
	public void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException {
		
		VenueInterfaceAuditDto venueInterfaceAuditDto = null;

		VenueInterfaceBatchDto venueInterfaceBatchDto = null;

		VenueInterfaceUtil venueInterfaceUtil = new VenueInterfaceUtil();

		Long interfaceBatchId = Long.valueOf(req.getParameter("interfaceBatchId"));
		
		try {
			venueInterfaceBatchDto = VenueInterfaceBatchService.getVenueInterfaceBatch(interfaceBatchId);
		} catch (Exception e) {
			// This an exception not intentionally thrown!
			venueInterfaceAuditDto = new VenueInterfaceAuditDto();
			venueInterfaceAuditDto.setStatus(ReturnStatus.FAIL_SUBMISSION.name());
			venueInterfaceAuditDto.setMessage("Venue Batch -" + interfaceBatchId + "- cannot be processed. Please check to make sure all parameters are correct.");
			if (!res.isCommitted())
				returnResponse(venueInterfaceAuditDto, res);
			return;
		}
		
		if (venueInterfaceBatchDto == null) {
			venueInterfaceAuditDto = new VenueInterfaceAuditDto();
			venueInterfaceAuditDto.setInterfaceBatchId(interfaceBatchId);
			venueInterfaceAuditDto.setStatus(VenueInterfaceStatusEnum.ERRORED.name());
			venueInterfaceAuditDto.setMessage("Batch " + interfaceBatchId + " is not in the database. Batch aborted.");
			venueInterfaceAuditService.saveOrUpdateVenueInterfaceAudit(venueInterfaceAuditDto);
			returnResponse(venueInterfaceAuditDto, res);
		}
		
		//here delete code		
		venueInterfaceTimecardService.deleteTimecards(venueInterfaceBatchDto.getUpdateUser(), interfaceBatchId);
		
		//Null out any idBatch that may have been previously saved.
		venueInterfaceBatchDto.setBatchId(null);
		venueInterfaceBatchDto.setMessage(null);
		venueInterfaceBatchDto.setStatus(null);
		
		ClientHeaderComboDto clientHeaderComboDto = null;
		ClientDto clientDto = null;
		try {
			clientHeaderComboDto = clientService.getCurrentClientDetailByClientId(venueInterfaceBatchDto.getClientId()).get(0);
			BeanUtils.copyProperties(clientDto, clientHeaderComboDto);
		} catch (Exception e1) {
			// TODO Auto-generated catch block
			e1.printStackTrace();
		}
		// projectcheck
		// Retrieve and initially validate the employees
		List<VenueInterfaceEmployeeDto> viEmpList = null;
		try {
			viEmpList = venueInterfaceEmployeeService.getVenueInterfaceEmployee(interfaceBatchId);
		} catch (Exception e) {

			// This an exception not intentionally thrown!
			venueInterfaceAuditDto = new VenueInterfaceAuditDto();
			venueInterfaceAuditDto.setStatus(ReturnStatus.FAIL_SUBMISSION.name());
			venueInterfaceAuditDto.setMessage("Employees for interface_batch " + venueInterfaceBatchDto.getInterfaceBatchId() + " cannot be processed. Please check to make sure all parameters are correct.");
			if (!res.isCommitted())
				returnResponse(venueInterfaceAuditDto, res);
			return;
		}
		
		if (viEmpList.size() > 0) {

			Map<VenueInterfaceEmployeeDto, String> invalidatedViEmpList = VenueInterfaceEmployeeUtil.validateViEmpList(viEmpList);
			if (!invalidatedViEmpList.isEmpty()) {
				// Put together a list of invalid employees and the reason they were rejected
				StringBuffer reasons = new StringBuffer();
				reasons.append(invalidatedViEmpList.size()+ " Employees have been invalidated.").append(LS);
				for (VenueInterfaceEmployeeDto empRow : invalidatedViEmpList.keySet()) {
					reasons.append(empRow.getSsn()).append(" ")
							.append(empRow.getLastName()).append(",")
							.append(empRow.getFirstName()).append(" - ")
							.append(invalidatedViEmpList.get(empRow))
							.append(LS);
				}
				venueInterfaceAuditDto = new VenueInterfaceAuditDto();
				venueInterfaceAuditDto.setInterfaceBatchId(interfaceBatchId);
				venueInterfaceAuditDto.setStatus(VenueInterfaceStatusEnum.ERRORED.name());
				venueInterfaceAuditDto.setMessage(reasons.toString());

				// Return the response first so the message is not truncated
				returnResponse(venueInterfaceAuditDto, res);

				venueInterfaceAuditService.saveOrUpdateVenueInterfaceAudit(venueInterfaceAuditDto);
			}
		}
		
		//Retrieve and initially validate the timecards
		List<VenueInterfaceTimecardDto> venueInterfaceTimecardsList = null;
		try {
			venueInterfaceTimecardsList = venueInterfaceTimecardService.getVenueInterfaceTimecardListForBatch(interfaceBatchId);
		} catch (Exception e) {
			// This an exception not intentionally thrown!
			venueInterfaceAuditDto = new VenueInterfaceAuditDto();
			venueInterfaceAuditDto.setStatus(ReturnStatus.FAIL_SUBMISSION.name());
			venueInterfaceAuditDto.setMessage("Timecards for interface_batch " + venueInterfaceBatchDto.getInterfaceBatchId() + " cannot be processed. Please check to make sure all parameters are correct.");
			if (!res.isCommitted())
				returnResponse(venueInterfaceAuditDto, res);
			return;
		}
		if (venueInterfaceTimecardsList.size() > 0) {
			Map<VenueInterfaceTimecardDto, String> invalidatedViTcList = VenueInterfaceTimecardUtil.validateViTcList(venueInterfaceTimecardsList, clientDto.getClientId());
			if (!invalidatedViTcList.isEmpty()) {
				// Put together a list of invalid employees and the reason they were rejected
				StringBuffer reasons = new StringBuffer();
				reasons.append(invalidatedViTcList.size() + " Timecards have been invalidated.").append(LS);
				for (VenueInterfaceTimecardDto tcRow : invalidatedViTcList.keySet()) {
					reasons.append(tcRow.getSsn()).append(" ")
							.append(tcRow.getInterfaceTimecardId())
							.append(" - ")
							.append(invalidatedViTcList.get(tcRow)).append(LS);
				}
				venueInterfaceAuditDto = new VenueInterfaceAuditDto();
				venueInterfaceAuditDto.setInterfaceBatchId(interfaceBatchId);
				venueInterfaceAuditDto.setStatus(VenueInterfaceStatusEnum.ERRORED.name());
				venueInterfaceAuditDto.setMessage(reasons.toString());

				// Return the response first so the message is not truncated
				returnResponse(venueInterfaceAuditDto, res);
				venueInterfaceAuditService.saveOrUpdateVenueInterfaceAudit(venueInterfaceAuditDto);
			}
		}
		venueInterfaceAuditDto = new VenueInterfaceAuditDto();
		venueInterfaceAuditDto.setInterfaceBatchId(interfaceBatchId);
		venueInterfaceAuditDto.setStatus(VenueInterfaceStatusEnum.VALIDATED.name());
		returnResponse(venueInterfaceAuditDto, res);
		venueInterfaceAuditService.saveOrUpdateVenueInterfaceAudit(venueInterfaceAuditDto);
		
		VenueInterfaceJobDto job = new VenueInterfaceJobDto();
		job.setVenueBatch(venueInterfaceBatchDto);
		job.setVenueTimecardList(venueInterfaceTimecardsList);
		job.setVenueEmployeeList(viEmpList);
		job.setClientRow(clientDto);
		// job.setProjectRow(projRow);
		try {
			venueInterfaceUtil.processVenueInterfaceJob(job);
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		
	}
	
	private void returnResponse(VenueInterfaceAuditDto venueInterfaceAuditDto, HttpServletResponse res) throws ServletException {
		try {
			if (venueInterfaceAuditDto == null) {
				String msg = ReturnStatus.FAIL_SUBMISSION.name() + "=unknown:MSG=An unknown error has occurred and processing has been aborted.";
				IOUtils.copy(new StringReader(msg), res.getOutputStream());
			} else if (VenueInterfaceStatusEnum.VALIDATED.name().equals(venueInterfaceAuditDto.getStatus())) {
				String msg = ReturnStatus.SUCCESSFUL_SUBMISSION.name() + "=" + venueInterfaceAuditDto.getInterfaceBatchId();
				venueInterfaceAuditDto.setMessage(msg);
				IOUtils.copy(new StringReader(msg), res.getOutputStream());
			} else {
				String msg = ReturnStatus.FAIL_SUBMISSION.name() + "=" + venueInterfaceAuditDto.getInterfaceBatchId() + ":MSG=" + venueInterfaceAuditDto.getMessage();
				IOUtils.copy(new StringReader(msg), res.getOutputStream());
			}
		} catch (IOException ioe) {
			logger.error(ioe.toString(), ioe);
		}
	}
	
}
